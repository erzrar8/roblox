--!strict
-- Folk Stud menus, opened from the rail on the left: Toys (hire elves on toy lines), Upgrades and Rebirth.
-- Prices and states come from the server's attributes; every purchase is checked on the server.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Folk = require(Shared:WaitForChild("FolkStudUI")) :: any
local Format = require(Shared:WaitForChild("Format"))
local GameConfig = require(Shared:WaitForChild("GameConfig"))
local Icons = require(Shared:WaitForChild("Icons"))
local PlayerState = require(script.Parent.PlayerState)

local COLOR = Folk.COLOR

local Menus = {}

local function buyButton(gui: ScreenGui, rowName: string): GuiObject?
	local row = (gui :: any).Root.Stage.Window.Scroll.Content:FindFirstChild(rowName)
	return if row then row:FindFirstChild("Buy") else nil
end

-- Redraws a window only while it is open (and once as it opens); the sack's Gifts ticks are ignored.
local function liveRefresh(gui: ScreenGui, refresh: () -> ())
	PlayerState.onChange(function()
		if gui.Enabled then
			refresh()
		end
	end, function(name)
		return name ~= "Gifts"
	end)
	gui:GetPropertyChangedSignal("Enabled"):Connect(function()
		if gui.Enabled then
			refresh()
		end
	end)
end

------------------------------------------------------------------ toys: one row per toy line
local function lineState(state: GameConfig.State, line: GameConfig.Line)
	local owned = state.lines[line.id] or 0
	local cost = GameConfig.lineCost(line.id, owned)
	local nextAt, prevAt = GameConfig.milestoneSpan(owned)
	local rate = GameConfig.lineRate(state, line.id)
	local perElf = line.rate * GameConfig.milestoneMultiplier(owned) * GameConfig.upgradeValue(state, "cocoa")
	return {
		level = owned,
		max = math.huge,
		frac = if nextAt then (owned - prevAt) / (nextAt - prevAt) else 1,
		countText = if nextAt then string.format("%d / %d  x2 SPEED", owned, nextAt) else owned .. " ELVES",
		desc = string.format("%d elves  -  %s gifts/s", owned, Format.rate(rate)),
		nextLabel = "PER ELF",
		nextValue = "+" .. Format.rate(perElf) .. "/s",
		price = Format.short(cost),
		affordable = state.coins >= cost,
	}
end

local function buildToys(pg: Instance, remote: RemoteFunction): ScreenGui
	local state = PlayerState.get()
	local rows = {}
	for _, line in GameConfig.lines do
		table.insert(rows, { id = line.id, title = line.name, icon = Icons.get(line.icon), color = COLOR[line.color], state = lineState(state, line) })
	end
	local gui = Folk.upgrades(nil, {
		name = "FolkToys",
		title = "Toys",
		icon = Icons.get("gift"),
		sections = { { name = "Toy Lines", color = COLOR.lime, icon = Icons.get("teddy"), upgrades = rows } },
	})
	local function refresh(bumpId: string?)
		local s = PlayerState.get()
		for _, line in GameConfig.lines do
			Folk.setUpgrade(gui, line.id, lineState(s, line), line.id == bumpId)
		end
	end
	liveRefresh(gui, refresh)
	gui.Enabled = false
	gui.Parent = pg
	Folk.live(gui, {
		buy = function(id: string)
			local result = remote:InvokeServer(id)
			if typeof(result) == "table" and result.ok then
				refresh(id)
			else
				local b = buyButton(gui, "Upgrade" .. id)
				if b then
					Folk.shake(b)
				end
			end
		end,
	})
	return gui
end

------------------------------------------------------------------ upgrades
local function upgradeState(state: GameConfig.State, upgrade: GameConfig.Upgrade)
	local level = state.upgrades[upgrade.id] or 0
	local cost = GameConfig.upgradeCost(upgrade.id, level)
	return {
		level = level,
		max = upgrade.maxLevel,
		now = upgrade.describe(upgrade.value(level)),
		nextValue = upgrade.describe(upgrade.value(level + 1)),
		price = Format.short(cost),
		affordable = state.coins >= cost,
	}
end

local function buildUpgrades(pg: Instance, remote: RemoteFunction): ScreenGui
	local state = PlayerState.get()
	local rows = {}
	for _, upgrade in GameConfig.upgrades do
		table.insert(rows, { id = upgrade.id, title = upgrade.name, icon = Icons.get(upgrade.icon), color = COLOR[upgrade.color], state = upgradeState(state, upgrade) })
	end
	local gui = Folk.upgrades(nil, {
		name = "FolkUpgrades",
		title = "Upgrades",
		icon = Icons.get("upgrades"),
		sections = { { name = "Workshop", color = COLOR.gold, icon = Icons.get("hammer"), upgrades = rows } },
	})
	local function refresh(bumpId: string?)
		local s = PlayerState.get()
		for _, upgrade in GameConfig.upgrades do
			Folk.setUpgrade(gui, upgrade.id, upgradeState(s, upgrade), upgrade.id == bumpId)
		end
	end
	liveRefresh(gui, refresh)
	gui.Enabled = false
	gui.Parent = pg
	Folk.live(gui, {
		buy = function(id: string)
			local result = remote:InvokeServer(id)
			if typeof(result) == "table" and result.ok then
				refresh(id)
			else
				local b = buyButton(gui, "Upgrade" .. id)
				if b then
					Folk.shake(b)
				end
			end
		end,
	})
	return gui
end

------------------------------------------------------------------ rebirth
local function buildRebirth(pg: Instance, remote: RemoteFunction): ScreenGui
	local gui = Folk.rebirth(nil, {
		name = "FolkRebirth",
		title = "New Christmas",
		icon = Icons.get("rebirth"),
		gainIcon = Icons.get("coin"),
		barIcon = Icons.get("coin"),
		from = "",
		to = "",
		gainFrom = "",
		gainTo = "",
		warn = "Resets coins, elves and upgrades!",
		barText = "",
		barFrac = 0,
	})
	local stage = (gui :: any).Root.Stage
	local function refresh()
		local s = PlayerState.get()
		local cost = GameConfig.rebirthCost(s.rebirths)
		stage.From.Text = "Christmas " .. (s.rebirths + 1)
		stage.To.Text = "Christmas " .. (s.rebirths + 2)
		stage.PlateFrom.Value.Text = Format.multiplier(GameConfig.rebirthMultiplier(s.rebirths))
		stage.PlateTo.Value.Text = Format.multiplier(GameConfig.rebirthMultiplier(s.rebirths + 1))
		stage.BarText.Text = Format.short(s.coins) .. " / " .. Format.short(cost) .. ""
		Folk.setBar(gui, s.coins / cost, 0.3)
	end
	liveRefresh(gui, refresh)
	refresh()
	gui.Enabled = false
	gui.Parent = pg
	Folk.live(gui, {
		rebirth = function()
			local result = remote:InvokeServer()
			if typeof(result) == "table" and result.ok then
				Folk.show(gui, false)
			else
				Folk.shake(stage.Rebirth)
			end
		end,
	})
	return gui
end

function Menus.start()
	local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	PlayerState.waitLoaded()

	local screens = {
		FolkToys = buildToys(pg, remotes:WaitForChild("BuyLine") :: RemoteFunction),
		FolkUpgrades = buildUpgrades(pg, remotes:WaitForChild("BuyUpgrade") :: RemoteFunction),
		FolkRebirth = buildRebirth(pg, remotes:WaitForChild("Rebirth") :: RemoteFunction),
	}
	local rail = Folk.hud(pg, {
		buttons = {
			{ label = "Toys", icon = Icons.get("gift"), color = COLOR.hudShop, opens = "FolkToys" },
			{ label = "Upgrades", icon = Icons.get("upgrades"), color = COLOR.hudBlue, opens = "FolkUpgrades" },
			{ label = "Rebirth", icon = Icons.get("rebirth"), color = COLOR.hudPurple, opens = "FolkRebirth" },
		},
	})
	Folk.hudLive(rail, screens)
end

return Menus
