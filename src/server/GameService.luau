--!strict
-- The economy, all on the server: making toys, the sack, delivering, hiring elves, upgrades, rebirth and
-- offline earnings. Clients only send requests through ReplicatedStorage.Remotes and read player attributes:
--   Coins, Gifts, Rebirths, Delivered, Line_<id> (elves on a toy line), Up_<id> (upgrade level), Loaded
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GameConfig = require(Shared:WaitForChild("GameConfig"))
local Format = require(Shared:WaitForChild("Format"))
local DataService = require(script.Parent.DataService)

type Profile = DataService.Profile
export type Result = { ok: boolean, reason: string?, gifts: number?, coins: number? }

local TICK = 0.25
local REQUEST_COOLDOWN = 0.12

local GameService = {}

local remotes: Folder
local notifyRemote: RemoteEvent
local deliveredRemote: RemoteEvent
local lastRequest: { [Player]: { [string]: number } } = {}
local clickBucket: { [Player]: { tokens: number, at: number } } = {}
local lastAuto: { [Player]: number } = {}

-- one cooldown per action, so buying an upgrade can't block a delivery
local function throttled(player: Player, action: string): boolean
	local now = os.clock()
	local times = lastRequest[player] or {}
	lastRequest[player] = times
	if now - (times[action] or 0) < REQUEST_COOLDOWN then
		return true
	end
	times[action] = now
	return false
end

-- token bucket: bursts up to MAX_CLICKS_PER_SECOND, refilled at that rate
local function takeClick(player: Player): boolean
	local now = os.clock()
	local max = GameConfig.MAX_CLICKS_PER_SECOND
	local bucket: { tokens: number, at: number } = clickBucket[player] or { tokens = max, at = now }
	clickBucket[player] = bucket
	bucket.tokens = math.min(max, bucket.tokens + (now - bucket.at) * max)
	bucket.at = now
	if bucket.tokens < 1 then
		return false
	end
	bucket.tokens -= 1
	return true
end

function GameService.notify(player: Player, text: string, kind: string?)
	notifyRemote:FireClient(player, text, kind or "info")
end

-- Writes the profile into attributes and leaderstats, which is all the client sees.
local function publish(player: Player, profile: Profile)
	player:SetAttribute("Coins", profile.coins)
	player:SetAttribute("Gifts", profile.gifts)
	player:SetAttribute("Rebirths", profile.rebirths)
	player:SetAttribute("Delivered", profile.delivered)
	for _, line in GameConfig.lines do
		player:SetAttribute("Line_" .. line.id, profile.lines[line.id] or 0)
	end
	for _, upgrade in GameConfig.upgrades do
		player:SetAttribute("Up_" .. upgrade.id, profile.upgrades[upgrade.id] or 0)
	end
	local stats = player:FindFirstChild("leaderstats")
	if stats then
		(stats:FindFirstChild("Delivered") :: NumberValue).Value = math.floor(profile.delivered);
		(stats:FindFirstChild("Rebirths") :: NumberValue).Value = profile.rebirths
	end
end

local function profileOf(player: Player): Profile?
	return DataService.get(player)
end

function GameService.make(player: Player)
	local profile = profileOf(player)
	if not profile then
		return
	end
	if not takeClick(player) then
		return
	end
	local cap = GameConfig.capacity(profile)
	profile.gifts = math.min(cap, profile.gifts + GameConfig.clickPower(profile))
	player:SetAttribute("Gifts", profile.gifts)
end

function GameService.deliver(player: Player, auto: boolean?): Result
	local profile = profileOf(player)
	if not profile then
		return { ok = false, reason = "loading" }
	end
	local gifts = math.floor(profile.gifts)
	if gifts < 1 then
		return { ok = false, reason = "empty" }
	end
	local coins = gifts * GameConfig.giftValue(profile)
	profile.gifts -= gifts
	profile.coins += coins
	profile.delivered += gifts
	publish(player, profile)
	deliveredRemote:FireClient(player, gifts, coins, auto == true)
	return { ok = true, gifts = gifts, coins = coins }
end

function GameService.buyLine(player: Player, id: unknown): Result
	local profile = profileOf(player)
	if not profile or throttled(player, "line") then
		return { ok = false, reason = "busy" }
	end
	if typeof(id) ~= "string" or not GameConfig.lineById[id] then
		return { ok = false, reason = "unknown" }
	end
	local owned = profile.lines[id] or 0
	local cost = GameConfig.lineCost(id, owned)
	if profile.coins < cost then
		return { ok = false, reason = "poor" }
	end
	profile.coins -= cost
	profile.lines[id] = owned + 1
	local before = GameConfig.milestoneMultiplier(owned)
	if GameConfig.milestoneMultiplier(owned + 1) > before then
		GameService.notify(player, GameConfig.lineById[id].name .. " are now twice as fast!", "good")
	end
	publish(player, profile)
	return { ok = true }
end

function GameService.buyUpgrade(player: Player, id: unknown): Result
	local profile = profileOf(player)
	if not profile or throttled(player, "upgrade") then
		return { ok = false, reason = "busy" }
	end
	if typeof(id) ~= "string" or not GameConfig.upgradeById[id] then
		return { ok = false, reason = "unknown" }
	end
	local level = profile.upgrades[id] or 0
	if level >= GameConfig.upgradeById[id].maxLevel then
		return { ok = false, reason = "maxed" }
	end
	local cost = GameConfig.upgradeCost(id, level)
	if profile.coins < cost then
		return { ok = false, reason = "poor" }
	end
	profile.coins -= cost
	profile.upgrades[id] = level + 1
	publish(player, profile)
	return { ok = true }
end

function GameService.rebirth(player: Player): Result
	local profile = profileOf(player)
	if not profile or throttled(player, "rebirth") then
		return { ok = false, reason = "busy" }
	end
	if profile.coins < GameConfig.rebirthCost(profile.rebirths) then
		return { ok = false, reason = "poor" }
	end
	profile.rebirths += 1
	profile.coins, profile.gifts = 0, 0
	profile.lines, profile.upgrades = {}, {}
	publish(player, profile)
	GameService.notify(player, "MERRY NEW CHRISTMAS! Everything is now " .. Format.multiplier(GameConfig.rebirthMultiplier(profile.rebirths)), "good")
	task.spawn(DataService.save, player)
	return { ok = true }
end

local function onPlayerAdded(player: Player)
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	for _, name in { "Delivered", "Rebirths" } do
		local value = Instance.new("NumberValue")
		value.Name = name
		value.Parent = stats
	end
	stats.Parent = player

	local status, profile = DataService.load(player)
	if not player.Parent then
		return
	end
	if not profile then
		player:Kick(if status == "locked"
			then "Your progress is still saving on another server. Please rejoin in a minute."
			elseif status == "newer" then "This server is out of date. Please rejoin to get a newer server."
			else "We could not load your progress. Nothing was changed. Please rejoin.")
		return
	end
	if status == "offline" then
		task.delay(3, function()
			if player.Parent then
				GameService.notify(player, "Saving is off on this server: progress will not be kept.", "bad")
			end
		end)
	end
	-- elves keep working while you're away, at a reduced rate, and the gifts go straight out as coins
	local away = math.clamp(os.time() - profile.lastSeen, 0, GameConfig.OFFLINE_CAP_SECONDS)
	local offlineCoins = 0
	if away >= GameConfig.OFFLINE_MIN_SECONDS then
		local gifts = math.floor(GameConfig.giftRate(profile) * away * GameConfig.OFFLINE_RATE)
		if gifts > 0 then
			offlineCoins = gifts * GameConfig.giftValue(profile)
			profile.coins += offlineCoins
		end
	end
	publish(player, profile)
	player:SetAttribute("Loaded", true)
	lastAuto[player] = os.clock()
	if offlineCoins > 0 then
		task.delay(3, function()
			if player.Parent then
				GameService.notify(player, "Your elves earned " .. Format.short(offlineCoins) .. " coins while you were away!", "good")
			end
		end)
	end
end

local function onPlayerRemoving(player: Player)
	DataService.release(player)
	lastRequest[player], clickBucket[player], lastAuto[player] = nil, nil, nil
end

-- elves fill the sack; Reindeer Express empties it on a timer
local function tick(dt: number)
	local now = os.clock()
	for _, player in Players:GetPlayers() do
		local profile = profileOf(player)
		if profile and player:GetAttribute("Loaded") then
			local rate = GameConfig.giftRate(profile)
			if rate > 0 then
				local cap = GameConfig.capacity(profile)
				local gifts = math.min(cap, profile.gifts + rate * dt)
				if gifts ~= profile.gifts then
					profile.gifts = gifts
					player:SetAttribute("Gifts", gifts)
				end
			end
			local interval = GameConfig.upgradeValue(profile, "reindeer")
			if interval > 0 and now - (lastAuto[player] or now) >= interval then
				lastAuto[player] = now
				GameService.deliver(player, true)
			end
		end
	end
end

local function remote(className: string, name: string): any
	local r = Instance.new(className)
	r.Name = name
	r.Parent = remotes
	return r
end

function GameService.start()
	remotes = Instance.new("Folder")
	remotes.Name = "Remotes"
	local make = remote("RemoteEvent", "Make") :: RemoteEvent
	make.OnServerEvent:Connect(function(player)
		GameService.make(player)
	end)
	remote("RemoteFunction", "Deliver").OnServerInvoke = function(player): Result
		if throttled(player, "deliver") then
			return { ok = false, reason = "busy" }
		end
		return GameService.deliver(player)
	end
	remote("RemoteFunction", "BuyLine").OnServerInvoke = GameService.buyLine
	remote("RemoteFunction", "BuyUpgrade").OnServerInvoke = GameService.buyUpgrade
	remote("RemoteFunction", "Rebirth").OnServerInvoke = GameService.rebirth
	notifyRemote = remote("RemoteEvent", "Notify")
	deliveredRemote = remote("RemoteEvent", "Delivered")
	remotes.Parent = ReplicatedStorage

	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end

	task.spawn(function()
		local last = os.clock()
		while true do
			task.wait(TICK)
			local now = os.clock()
			tick(now - last)
			last = now
		end
	end)
end

return GameService
