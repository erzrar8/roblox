--!strict
-- Loads and saves each player's profile in a DataStore. If loading fails (e.g. Studio without API access),
-- the player still plays, but that session is never saved so it cannot overwrite real data.
local DataStoreService = game:GetService("DataStoreService")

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

local AUTOSAVE_SECONDS = 60
local RETRIES = 3

local DataService = {}

local store: DataStore? = nil
local profiles: { [Player]: Profile } = {}
local saveable: { [Player]: boolean } = {}

local function blank(): Profile
	return { coins = 0, gifts = 0, rebirths = 0, delivered = 0, lines = {}, upgrades = {}, lastSeen = os.time(), version = GameConfig.SAVE_VERSION }
end

-- Fills missing fields and drops anything malformed, so old or hand-edited saves load safely.
local function sanitize(raw: any): Profile
	local p = blank()
	if type(raw) ~= "table" then
		return p
	end
	local function num(v: any): number
		return if type(v) == "number" and v == v and v >= 0 and v < math.huge then v else 0
	end
	p.coins, p.gifts, p.rebirths, p.delivered = num(raw.coins), num(raw.gifts), math.floor(num(raw.rebirths)), num(raw.delivered)
	p.lastSeen = if type(raw.lastSeen) == "number" then raw.lastSeen else os.time()
	if type(raw.lines) == "table" then
		for _, line in GameConfig.lines do
			p.lines[line.id] = math.floor(num(raw.lines[line.id]))
		end
	end
	if type(raw.upgrades) == "table" then
		for _, upgrade in GameConfig.upgrades do
			p.upgrades[upgrade.id] = math.clamp(math.floor(num(raw.upgrades[upgrade.id])), 0, upgrade.maxLevel)
		end
	end
	return p
end

local function key(player: Player): string
	return "player_" .. player.UserId
end

local function withRetries(fn: () -> ()): boolean
	for attempt = 1, RETRIES do
		local ok, err = pcall(fn :: any)
		if ok then
			return true
		end
		warn(string.format("[DataService] attempt %d failed: %s", attempt, tostring(err)))
		task.wait(attempt)
	end
	return false
end

function DataService.load(player: Player): Profile
	local raw = nil
	local ok = store ~= nil
		and withRetries(function()
			raw = (store :: DataStore):GetAsync(key(player))
		end)
	saveable[player] = ok
	if not ok then
		warn("[DataService] progress for " .. player.Name .. " will not be saved this session")
	end
	local profile = sanitize(raw)
	profiles[player] = profile
	return profile
end

function DataService.get(player: Player): Profile?
	return profiles[player]
end

function DataService.save(player: Player)
	local profile = profiles[player]
	if not profile or not saveable[player] or not store then
		return
	end
	profile.lastSeen = os.time()
	local copy = table.clone(profile)
	copy.lines = table.clone(profile.lines)
	copy.upgrades = table.clone(profile.upgrades)
	withRetries(function()
		(store :: DataStore):SetAsync(key(player), copy, { player.UserId })
	end)
end

function DataService.release(player: Player)
	DataService.save(player)
	profiles[player] = nil
	saveable[player] = nil
end

function DataService.start()
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore("SantasWorkshop_v" .. GameConfig.SAVE_VERSION)
	end)
	if ok then
		store = result
	else
		warn("[DataService] DataStores unavailable (enable Studio API access to test saving): " .. tostring(result))
	end

	task.spawn(function()
		while true do
			task.wait(AUTOSAVE_SECONDS)
			for player in profiles do
				task.spawn(DataService.save, player)
			end
		end
	end)

	game:BindToClose(function()
		local pending = 0
		for player in profiles do
			pending += 1
			task.spawn(function()
				DataService.save(player)
				pending -= 1
			end)
		end
		local started = os.clock()
		while pending > 0 and os.clock() - started < 25 do
			task.wait(0.1)
		end
	end)
end

return DataService
