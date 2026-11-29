-- UI preview, part 1: builds the game's Folk Stud screens with Lune (no Roblox needed) using sample numbers,
-- and writes their instance trees to JSON. Part 2 (tools/ui_preview.py) draws them to PNG.
-- Run from the repo root: lune run tools/ui-preview/build.luau <out.json>
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local game = roblox.Instance.new("DataModel")
local env = {
	game = game,
	Instance = roblox.Instance,
	Enum = roblox.Enum,
	UDim = roblox.UDim,
	UDim2 = roblox.UDim2,
	Vector2 = roblox.Vector2,
	Color3 = roblox.Color3,
	ColorSequence = roblox.ColorSequence,
	ColorSequenceKeypoint = roblox.ColorSequenceKeypoint,
	Font = roblox.Font,
	TweenInfo = { new = function() return {} end },
	workspace = {},
}
setmetatable(env, { __index = _G })

local function load(path: string, ...): any
	local src = fs.readFile(path)
	return luau.load(src, { debugName = path, environment = env })(...)
end
local M = load("src/shared/FolkStudUI.luau")
local Format = load("src/shared/Format.luau")
env.require = function(x)
	return Format
end
local GameConfig = luau.load(string.gsub(fs.readFile("src/shared/GameConfig.luau"), "require%(script%.Parent%.Format%)", "..."), { debugName = "GameConfig" })(Format)

local function icon(name: string): string
	return "file:assets/icons/" .. name .. ".png"
end

-- sample player, mid game
local state = {
	coins = 48250,
	gifts = 3120,
	rebirths = 1,
	lines = { teddy = 42, train = 23, console = 7, rocket = 0, globe = 0 },
	upgrades = { hammer = 12, sack = 9, wrap = 4, cocoa = 3, reindeer = 2 },
}

local pg = roblox.Instance.new("Folder")
local hud = M.gameHud(pg, { coinIcon = icon("coin"), giftIcon = icon("gift"), calendarIcon = icon("calendar"), makeIcon = icon("hammer"), deliverIcon = icon("coin") })
local money, actions = hud.money.Root.Stage, hud.actions.Root.Stage
hud.top.Root.Stage.Timer.Text = "24D 05H"
hud.top.Root.Stage.TimerDrop.Text = "24D 05H"
money.Amount.Text = Format.short(state.coins)
money.AmountDrop.Text = Format.short(state.coins)
money.Rate.Label.Text = "+" .. Format.rate(GameConfig.giftRate(state)) .. "/s"
money.Multiplier.Visible = true
money.Multiplier.Text.Text = Format.multiplier(GameConfig.rebirthMultiplier(state.rebirths))
local cap = GameConfig.capacity(state)
M.setSack(hud.actions, state.gifts / cap, Format.short(state.gifts) .. " / " .. Format.short(cap))
actions.Make.Sub.Text = "+" .. Format.rate(GameConfig.clickPower(state))
actions.Deliver.Sub.Text = "+" .. Format.short(state.gifts * GameConfig.giftValue(state))

M.hud(pg, {
	buttons = {
		{ label = "Toys", icon = icon("gift"), color = M.COLOR.hudShop, opens = "FolkToys" },
		{ label = "Upgrades", icon = icon("upgrades"), color = M.COLOR.hudBlue, opens = "FolkUpgrades" },
		{ label = "Rebirth", icon = icon("rebirth"), color = M.COLOR.hudPurple, opens = "FolkRebirth" },
	},
})

-- same row states as client/Menus.luau
local rows = {}
for _, line in GameConfig.lines do
	local owned = state.lines[line.id] or 0
	local cost = GameConfig.lineCost(line.id, owned)
	local nextAt, prevAt = GameConfig.milestoneSpan(owned)
	local perElf = line.rate * GameConfig.milestoneMultiplier(owned) * GameConfig.upgradeValue(state, "cocoa")
	table.insert(rows, {
		id = line.id,
		title = line.name,
		icon = icon(line.icon),
		color = M.COLOR[line.color],
		state = {
			level = owned,
			max = math.huge,
			frac = if nextAt then (owned - prevAt) / (nextAt - prevAt) else 1,
			countText = if nextAt then string.format("%d / %d  x2 SPEED", owned, nextAt) else owned .. " ELVES",
			desc = string.format("%d elves  -  %s gifts/s", owned, Format.rate(GameConfig.lineRate(state, line.id))),
			nextLabel = "PER ELF",
			nextValue = "+" .. Format.rate(perElf) .. "/s",
			price = Format.short(cost),
			affordable = state.coins >= cost,
		},
	})
end
local toys = M.upgrades(pg, { name = "FolkToys", title = "Toys", icon = icon("gift"), sections = { { name = "Toy Lines", color = M.COLOR.lime, icon = icon("teddy"), upgrades = rows } } })

local ups = {}
for _, upgrade in GameConfig.upgrades do
	local level = state.upgrades[upgrade.id] or 0
	local cost = GameConfig.upgradeCost(upgrade.id, level)
	table.insert(ups, {
		id = upgrade.id,
		title = upgrade.name,
		icon = icon(upgrade.icon),
		color = M.COLOR[upgrade.color],
		state = { level = level, max = upgrade.maxLevel, now = upgrade.describe(upgrade.value(level)), nextValue = upgrade.describe(upgrade.value(level + 1)), price = Format.short(cost), affordable = state.coins >= cost },
	})
end
local upgrades = M.upgrades(pg, { name = "FolkUpgrades", title = "Upgrades", icon = icon("upgrades"), sections = { { name = "Workshop", color = M.COLOR.gold, icon = icon("hammer"), upgrades = ups } } })

local rebirth = M.rebirth(pg, {
	name = "FolkRebirth",
	title = "New Christmas",
	icon = icon("rebirth"),
	gainIcon = icon("coin"),
	barIcon = icon("coin"),
	from = "Christmas 2",
	to = "Christmas 3",
	gainFrom = Format.multiplier(GameConfig.rebirthMultiplier(1)),
	gainTo = Format.multiplier(GameConfig.rebirthMultiplier(2)),
	warn = "Resets coins, elves and upgrades!",
	barText = Format.short(state.coins) .. " / " .. Format.short(GameConfig.rebirthCost(1)) .. " Coins",
	barFrac = state.coins / GameConfig.rebirthCost(1),
})

------------------------------------------------------------------ serialize
local function color(c)
	return { c.R, c.G, c.B }
end
local function udim2(u)
	return { u.X.Scale, u.X.Offset, u.Y.Scale, u.Y.Offset }
end
local DEFAULTS = {
	Enabled = true, IgnoreGuiInset = false, DisplayOrder = 0, Visible = true, Rotation = 0, ZIndex = 1, BackgroundTransparency = 0,
	BackgroundColor3 = roblox.Color3.fromRGB(163, 162, 165), ClipsDescendants = false, AutomaticSize = roblox.Enum.AutomaticSize.None,
	TextTransparency = 0, TextXAlignment = roblox.Enum.TextXAlignment.Center, ImageTransparency = 0, ImageColor3 = roblox.Color3.new(1, 1, 1),
	ScaleType = roblox.Enum.ScaleType.Stretch, AnchorPoint = roblox.Vector2.zero, Position = roblox.UDim2.new(), Size = roblox.UDim2.new(),
	Transparency = 0, Thickness = 1, Color = roblox.Color3.new(0, 0, 0), Scale = 1, Text = "", TextSize = 14, TextColor3 = roblox.Color3.new(0, 0, 0),
	Image = "", CanvasSize = roblox.UDim2.new(), CornerRadius = roblox.UDim.new(0, 0),
}
-- Lune throws on properties that were never set and have no default, so read through this
local function prop(o: any, name: string): any
	local ok, v = pcall(function()
		return o[name]
	end)
	if ok and v ~= nil then
		return v
	end
	return DEFAULTS[name]
end
local function node(o: any): any
	local n: any = { class = prop(o, "ClassName"), name = prop(o, "Name"), children = {} }
	if o:IsA("GuiObject") then
		n.pos, n.size = udim2(prop(o, "Position")), udim2(prop(o, "Size"))
		n.anchor = { prop(o, "AnchorPoint").X, prop(o, "AnchorPoint").Y }
		n.z, n.visible, n.rot = prop(o, "ZIndex"), prop(o, "Visible"), prop(o, "Rotation")
		n.bg, n.bgT = color(prop(o, "BackgroundColor3")), prop(o, "BackgroundTransparency")
		n.clip = prop(o, "ClipsDescendants")
		n.autoX = prop(o, "AutomaticSize") == roblox.Enum.AutomaticSize.X
		if o:IsA("TextLabel") or o:IsA("TextButton") then
			n.text, n.textSize, n.textColor = prop(o, "Text"), prop(o, "TextSize"), color(prop(o, "TextColor3"))
			n.textT = prop(o, "TextTransparency")
			n.align = prop(o, "TextXAlignment").Name
		end
		if o:IsA("ImageLabel") then
			n.image, n.imageT, n.imageColor = prop(o, "Image"), prop(o, "ImageTransparency"), color(prop(o, "ImageColor3"))
			n.tile = prop(o, "ScaleType") == roblox.Enum.ScaleType.Tile
		end
		if o:IsA("ScrollingFrame") then
			n.canvas = { prop(o, "CanvasSize").Y.Offset }
		end
	elseif o:IsA("ScreenGui") then
		n.enabled, n.ignoreInset, n.order = prop(o, "Enabled"), prop(o, "IgnoreGuiInset"), prop(o, "DisplayOrder")
	elseif o:IsA("UICorner") then
		n.radius = prop(o, "CornerRadius").Offset
	elseif o:IsA("UIStroke") then
		n.thickness, n.color, n.transparency = prop(o, "Thickness"), color(prop(o, "Color")), prop(o, "Transparency")
	elseif o:IsA("UIGradient") then
		local keys = {}
		for _, k in prop(o, "Color").Keypoints do
			table.insert(keys, { k.Time, color(k.Value) })
		end
		n.keys, n.rotation = keys, prop(o, "Rotation")
	elseif o:IsA("UIScale") then
		n.scale = prop(o, "Scale")
	end
	for _, c in o:GetChildren() do
		table.insert(n.children, node(c))
	end
	return n
end

local screens = {}
for _, g in { hud.top, hud.money, hud.actions, pg:FindFirstChild("FolkHud"), toys, upgrades, rebirth } do
	table.insert(screens, node(g))
end
fs.writeFile(process.args[1] or "/tmp/ui.json", require("@lune/serde").encode("json", screens))
print("UI_OK", #screens, "screens")
