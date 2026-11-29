--!strict
-- Every number in the game. Shared by server (authoritative) and client (display only).
local Format = require(script.Parent.Format)

local GameConfig = {}

GameConfig.SAVE_VERSION = 1
GameConfig.MAX_CLICKS_PER_SECOND = 12
GameConfig.OFFLINE_CAP_SECONDS = 8 * 3600
GameConfig.OFFLINE_RATE = 0.5 -- share of production earned while away

-- Toy lines: each elf hired on a line makes `rate` gifts per second. Cost grows by `growth` per elf owned.
export type Line = { id: string, name: string, rate: number, cost: number, growth: number, icon: string, color: string }
GameConfig.lines = {
	{ id = "teddy", name = "Teddy Bears", rate = 0.5, cost = 15, growth = 1.15, icon = "teddy", color = "orange" },
	{ id = "train", name = "Toy Trains", rate = 4, cost = 150, growth = 1.15, icon = "train", color = "red" },
	{ id = "console", name = "Game Consoles", rate = 25, cost = 1800, growth = 1.15, icon = "console", color = "purple" },
	{ id = "rocket", name = "Rockets", rate = 160, cost = 22000, growth = 1.15, icon = "rocket", color = "blue" },
	{ id = "globe", name = "Snow Globes", rate = 1100, cost = 300000, growth = 1.15, icon = "globe", color = "lime" },
} :: { Line }
GameConfig.lineById = {} :: { [string]: Line }
for _, line in GameConfig.lines do
	GameConfig.lineById[line.id] = line
end

-- Owning this many elves on one line doubles that line's speed (each step stacks).
GameConfig.MILESTONES = { 10, 25, 50, 100, 150, 200, 300, 400, 500 }

function GameConfig.lineCost(id: string, owned: number): number
	local line = GameConfig.lineById[id]
	return math.floor(line.cost * line.growth ^ owned)
end

function GameConfig.milestoneMultiplier(owned: number): number
	local m = 1
	for _, at in GameConfig.MILESTONES do
		if owned >= at then
			m *= 2
		end
	end
	return m
end

-- Next milestone above `owned` (nil once all are reached) and the previous one (0 at the start).
function GameConfig.milestoneSpan(owned: number): (number?, number)
	local prev = 0
	for _, at in GameConfig.MILESTONES do
		if owned < at then
			return at, prev
		end
		prev = at
	end
	return nil, prev
end

-- Upgrades bought with coins. value(level) is what the upgrade does at that level.
export type Upgrade = {
	id: string,
	name: string,
	icon: string,
	color: string,
	maxLevel: number,
	cost: number,
	growth: number,
	value: (number) -> number,
	describe: (number) -> string,
}
local function pct(x: number): string
	return string.format("%d%%", math.floor(x * 100 + 0.5))
end
GameConfig.upgrades = {
	{
		id = "hammer",
		name = "Golden Hammer",
		icon = "hammer",
		color = "gold",
		maxLevel = 100,
		cost = 20,
		growth = 1.55,
		value = function(l)
			return 1 + l
		end,
		describe = function(v)
			return Format.short(v) .. " per click"
		end,
	},
	{
		id = "sack",
		name = "Bigger Sack",
		icon = "sack",
		color = "red",
		maxLevel = 60,
		cost = 40,
		growth = 1.9,
		value = function(l)
			return math.floor(50 * 1.6 ^ l)
		end,
		describe = function(v)
			return Format.short(v) .. " gifts"
		end,
	},
	{
		id = "wrap",
		name = "Shiny Wrapping",
		icon = "wrap",
		color = "pink",
		maxLevel = 60,
		cost = 100,
		growth = 2,
		value = function(l)
			return 1 + 0.25 * l
		end,
		describe = function(v)
			return Format.multiplier(v) .. " gift value"
		end,
	},
	{
		id = "cocoa",
		name = "Hot Cocoa",
		icon = "cocoa",
		color = "orange",
		maxLevel = 50,
		cost = 250,
		growth = 2.2,
		value = function(l)
			return 1 + 0.1 * l
		end,
		describe = function(v)
			return "+" .. pct(v - 1) .. " elf speed"
		end,
	},
	{
		id = "reindeer",
		name = "Reindeer Express",
		icon = "reindeer",
		color = "blue",
		maxLevel = 10,
		cost = 500,
		growth = 3,
		value = function(l)
			return if l == 0 then 0 else math.max(3, 33 - 3 * l)
		end,
		describe = function(v)
			return if v == 0 then "Off" else "Auto deliver every " .. v .. "s"
		end,
	},
} :: { Upgrade }
GameConfig.upgradeById = {} :: { [string]: Upgrade }
for _, upgrade in GameConfig.upgrades do
	GameConfig.upgradeById[upgrade.id] = upgrade
end

function GameConfig.upgradeCost(id: string, level: number): number
	local upgrade = GameConfig.upgradeById[id]
	return math.floor(upgrade.cost * upgrade.growth ^ level)
end

-- Rebirth ("New Christmas"): resets coins, gifts, elves and upgrades for a permanent multiplier.
function GameConfig.rebirthCost(rebirths: number): number
	return 1e6 * 8 ^ rebirths
end
function GameConfig.rebirthMultiplier(rebirths: number): number
	return 1 + 0.5 * rebirths
end

-- A player's numbers as the game reads them (server: from the profile, client: from attributes).
export type State = {
	coins: number,
	gifts: number,
	rebirths: number,
	lines: { [string]: number },
	upgrades: { [string]: number },
}

function GameConfig.upgradeValue(state: State, id: string): number
	return GameConfig.upgradeById[id].value(state.upgrades[id] or 0)
end

function GameConfig.lineRate(state: State, id: string): number
	local owned = state.lines[id] or 0
	return GameConfig.lineById[id].rate * owned * GameConfig.milestoneMultiplier(owned) * GameConfig.upgradeValue(state, "cocoa")
end

-- Gifts per second from all elves.
function GameConfig.giftRate(state: State): number
	local total = 0
	for _, line in GameConfig.lines do
		total += GameConfig.lineRate(state, line.id)
	end
	return total
end

function GameConfig.clickPower(state: State): number
	local level = state.upgrades.hammer or 0
	return GameConfig.upgradeValue(state, "hammer") + GameConfig.giftRate(state) * 0.01 * level
end

function GameConfig.capacity(state: State): number
	return GameConfig.upgradeValue(state, "sack")
end

-- Coins paid for each delivered gift.
function GameConfig.giftValue(state: State): number
	return GameConfig.upgradeValue(state, "wrap") * GameConfig.rebirthMultiplier(state.rebirths)
end

return GameConfig
