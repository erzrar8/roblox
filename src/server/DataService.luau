--!strict
-- Player saves with a session lease (vault: "Session Locking and Profile Libraries", "Saved Inventory End to End").
-- Each record is { Data = profile, Session = { Token, JobId, ExpiresAt } }. A server owns a player's data only while its
-- token is in the record; every save checks the token inside UpdateAsync, so a server that lost ownership can never
-- overwrite newer data. A failed or locked load never saves. Studio uses separate keys so tests can't touch live data.
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local GameConfig = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("GameConfig"))

export type Profile = {
	coins: number,
	gifts: number,
	rebirths: number,
	delivered: number,
	lines: { [string]: number },
	upgrades: { [string]: number },
	lastSeen: number,
	version: number,
}
-- "offline": DataStores unavailable (Studio without API access): play, never save
export type LoadStatus = "ready" | "offline" | "locked" | "newer" | "failed"

type Session = { Token: string, JobId: string, ExpiresAt: number }
type Record = { Data: any, Session: Session? }
type Owner = { player: Player, key: string, token: string, data: Profile, state: "active" | "released" | "lost", saving: boolean }

local STORE_NAME = "SantasWorkshop"
local LEASE_SECONDS = 120
local AUTOSAVE_SECONDS = 60 -- every autosave renews the lease
local CLAIM_ATTEMPTS = 5
local SAVE_ATTEMPTS = 3
local MAX_NUMBER = 1e300

local DataService = {}

local store: DataStore? = nil
local owners: { [Player]: Owner } = {}
local offline: { [Player]: Profile } = {}
local pendingReleases = 0

local function blank(): Profile
	return { coins = 0, gifts = 0, rebirths = 0, delivered = 0, lines = {}, upgrades = {}, lastSeen = os.time(), version = GameConfig.SAVE_VERSION }
end

local function num(v: any): number
	return if type(v) == "number" and v == v then math.clamp(v, 0, MAX_NUMBER) else 0
end

-- Fills missing fields and clamps everything, so old, broken or hand-edited saves load (and save) safely.
local function sanitize(raw: any): Profile
	local p = blank()
	if type(raw) ~= "table" then
		return p
	end
	p.coins, p.gifts, p.delivered = num(raw.coins), num(raw.gifts), num(raw.delivered)
	p.rebirths = math.floor(num(raw.rebirths))
	p.lastSeen = if type(raw.lastSeen) == "number" and raw.lastSeen == raw.lastSeen then raw.lastSeen else os.time()
	for _, line in GameConfig.lines do
		p.lines[line.id] = math.floor(num(if type(raw.lines) == "table" then raw.lines[line.id] else 0))
	end
	for _, upgrade in GameConfig.upgrades do
		local level = math.floor(num(if type(raw.upgrades) == "table" then raw.upgrades[upgrade.id] else 0))
		p.upgrades[upgrade.id] = math.min(level, upgrade.maxLevel)
	end
	return p
end

-- Upgrades older saves in place. Add a step here whenever SAVE_VERSION goes up.
local function migrate(data: any): any
	return data
end

local function keyOf(player: Player): string
	if RunService:IsStudio() then
		local test = workspace:GetAttribute("TestProfileKey")
		return "STUDIO_" .. (if type(test) == "string" then test .. "_" else "") .. player.UserId
	end
	return "U_" .. player.UserId
end

local function claim(key: string, token: string): (string, any)
	local status: string, data = "failed", nil
	for attempt = 1, CLAIM_ATTEMPTS do
		local ok, err = pcall(function()
			(store :: DataStore):UpdateAsync(key, function(old: Record?): Record?
				local now = os.time()
				if old and old.Session and old.Session.Token ~= token and old.Session.ExpiresAt > now then
					status = "locked"
					return nil
				end
				if old and type(old.Data) == "table" and (tonumber(old.Data.version) or 0) > GameConfig.SAVE_VERSION then
					status = "newer"
					return nil
				end
				local record: Record = old or { Data = nil }
				record.Session = { Token = token, JobId = game.JobId, ExpiresAt = now + LEASE_SECONDS }
				status, data = "ready", record.Data
				return record
			end)
		end)
		if ok and status ~= "locked" then
			return status, data
		end
		if not ok then
			status = "failed"
			warn(string.format("[DataService] claim %s attempt %d failed: %s", key, attempt, tostring(err)))
		end
		if attempt < CLAIM_ATTEMPTS then
			task.wait(if status == "locked" then 5 else 2 ^ attempt)
		end
	end
	return status, data
end

local function releaseUnused(key: string, token: string)
	pcall(function()
		(store :: DataStore):UpdateAsync(key, function(old: Record?): Record?
			if old and old.Session and old.Session.Token == token then
				old.Session = nil
				return old
			end
			return nil
		end)
	end)
end

-- One save at a time per player; a final save (release) clears the lease. Returns whether it was written.
local function saveOwner(owner: Owner, release: boolean): boolean
	while owner.saving do
		task.wait()
	end
	if owner.state ~= "active" then
		return false
	end
	owner.saving = true
	owner.data.lastSeen = os.time()
	local snapshot = sanitize(owner.data)
	local written, lost = false, false
	for attempt = 1, SAVE_ATTEMPTS do
		local ok, err = pcall(function()
			(store :: DataStore):UpdateAsync(owner.key, function(old: Record?): (Record?, { number }?)
				if not old or not old.Session or old.Session.Token ~= owner.token then
					lost = true
					return nil
				end
				old.Data = snapshot
				old.Session = if release then nil else { Token = owner.token, JobId = game.JobId, ExpiresAt = os.time() + LEASE_SECONDS }
				return old, { owner.player.UserId }
			end)
		end)
		if ok then
			written = not lost
			break
		end
		warn(string.format("[DataService] save %s attempt %d failed: %s", owner.key, attempt, tostring(err)))
		if attempt < SAVE_ATTEMPTS then
			task.wait(2 ^ attempt)
		end
	end
	owner.saving = false
	if lost then
		owner.state = "lost"
		if owner.player.Parent then
			owner.player:Kick("Your progress was opened on another server. Please rejoin.")
		end
	elseif written and release then
		owner.state = "released"
	end
	return written
end

-- Claims the player's save. Returns the status and, when the player may play, their profile.
function DataService.load(player: Player): (LoadStatus, Profile?)
	if not store then
		local profile = blank()
		offline[player] = profile
		return "offline", profile
	end
	local key, token = keyOf(player), HttpService:GenerateGUID(false)
	local status, raw = claim(key, token)
	if status ~= "ready" then
		return status :: LoadStatus, nil
	end
	if player.Parent ~= Players then
		releaseUnused(key, token) -- left while loading: give the lease back
		return "failed", nil
	end
	local owner: Owner = { player = player, key = key, token = token, data = sanitize(migrate(raw)), state = "active", saving = false }
	owners[player] = owner
	task.spawn(function()
		while owner.state == "active" do
			task.wait(AUTOSAVE_SECONDS)
			if owner.state == "active" and owners[player] == owner then
				saveOwner(owner, false)
			end
		end
	end)
	return "ready", owner.data
end

function DataService.get(player: Player): Profile?
	local owner = owners[player]
	return if owner and owner.state == "active" then owner.data else offline[player]
end

function DataService.save(player: Player): boolean
	local owner = owners[player]
	return if owner then saveOwner(owner, false) else false
end

-- Final save on leave. The player is removed from the map first, so nothing else saves them afterwards.
function DataService.release(player: Player)
	offline[player] = nil
	local owner = owners[player]
	if not owner then
		return
	end
	owners[player] = nil
	pendingReleases += 1
	saveOwner(owner, true)
	pendingReleases -= 1
end

function DataService.start()
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(STORE_NAME)
	end)
	if ok then
		store = result
	else
		warn("[DataService] DataStores unavailable, progress will not save (Studio: enable API access): " .. tostring(result))
	end

	game:BindToClose(function()
		for player in owners do
			task.spawn(DataService.release, player)
		end
		local deadline = os.clock() + 25 -- BindToClose gets about 30 s
		while pendingReleases > 0 and os.clock() < deadline do
			task.wait(0.1)
		end
	end)
end

return DataService
