--!strict
-- Hooks the map (assets/map, built by .lune/build-map.luau) into gameplay through CollectionService tags:
--   Workbench        click to make toys (ClickDetector)
--   SleighDock       "Deliver Gifts" prompt
--   LeaderboardBoard top players on this server, drawn on its Front face
--   ReindeerSpot     a voxel reindeer stands here (optional)
-- Elves on "ToyStation" parts are drawn per player on the client (client/ElfStations).
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Format = require(Shared:WaitForChild("Format"))
local GameService = require(script.Parent.GameService)
local VoxelModels = require(script.Parent.VoxelModels)

local BOARD_ROWS = 8
local BOARD_REFRESH = 5

local MapHooks = {}

local function forTagged(tag: string, fn: (Instance) -> ())
	CollectionService:GetInstanceAddedSignal(tag):Connect(fn)
	for _, instance in CollectionService:GetTagged(tag) do
		task.spawn(fn, instance)
	end
end

local function hookWorkbench(bench: Instance)
	if not bench:IsA("BasePart") or bench:FindFirstChildOfClass("ClickDetector") then
		return
	end
	local detector = Instance.new("ClickDetector")
	detector.MaxActivationDistance = 32
	detector.MouseClick:Connect(function(player)
		GameService.make(player)
	end)
	detector.Parent = bench
end

local function hookSleigh(dock: Instance)
	if not dock:IsA("BasePart") or dock:FindFirstChildOfClass("ProximityPrompt") then
		return
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Deliver Gifts"
	prompt.ObjectText = "Santa's Sleigh"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 16
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(function(player)
		GameService.deliver(player)
	end)
	prompt.Parent = dock
end

local function label(parent: Instance, name: string, text: string, pos: UDim2, size: UDim2, color: Color3, align: Enum.TextXAlignment): TextLabel
	local l = Instance.new("TextLabel")
	l.Name = name
	l.BackgroundTransparency = 1
	l.Position, l.Size = pos, size
	l.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)
	l.Text = text
	l.TextScaled = true
	l.TextColor3 = color
	l.TextXAlignment = align
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.LineJoinMode = Enum.LineJoinMode.Bevel
	stroke.Parent = l
	l.Parent = parent
	return l
end

local function hookBoard(board: Instance)
	if not board:IsA("BasePart") then
		return
	end
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Leaderboard"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 50
	gui.LightInfluence = 0
	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = Color3.fromHex("0A2A5E")
	bg.BorderSizePixel = 0
	bg.Parent = gui
	label(bg, "Title", "TOP GIFT DELIVERERS", UDim2.fromScale(0.04, 0.02), UDim2.fromScale(0.92, 0.14), Color3.fromHex("FFE600"), Enum.TextXAlignment.Center)
	local rows = {}
	local rowH = 0.8 / BOARD_ROWS
	for i = 1, BOARD_ROWS do
		local y = 0.18 + (i - 1) * rowH
		local color = if i == 1 then Color3.fromHex("FFE600") elseif i <= 3 then Color3.fromHex("8CFF00") else Color3.new(1, 1, 1)
		rows[i] = {
			name = label(bg, "Name" .. i, "", UDim2.fromScale(0.05, y), UDim2.fromScale(0.6, rowH * 0.85), color, Enum.TextXAlignment.Left),
			value = label(bg, "Value" .. i, "", UDim2.fromScale(0.65, y), UDim2.fromScale(0.3, rowH * 0.85), color, Enum.TextXAlignment.Right),
		}
	end
	gui.Parent = board
	task.spawn(function()
		while gui.Parent do
			local list = Players:GetPlayers()
			table.sort(list, function(a, b)
				return (a:GetAttribute("Delivered") or 0) > (b:GetAttribute("Delivered") or 0)
			end)
			for i, row in rows do
				local player = list[i]
				row.name.Text = if player then i .. ". " .. player.DisplayName else ""
				row.value.Text = if player then Format.short((player:GetAttribute("Delivered") :: number?) or 0) else ""
			end
			task.wait(BOARD_REFRESH)
		end
	end)
end

local function hookReindeer(spot: Instance)
	if spot:IsA("BasePart") then
		local base = spot.CFrame * CFrame.new(0, -spot.Size.Y / 2, 0)
		VoxelModels.spawn("Reindeer", base, "Idle")
	end
end

function MapHooks.start()
	forTagged("Workbench", hookWorkbench)
	forTagged("SleighDock", hookSleigh)
	forTagged("LeaderboardBoard", hookBoard)
	if Shared:WaitForChild("Models"):FindFirstChild("ReindeerData") then
		forTagged("ReindeerSpot", hookReindeer)
	end
end

return MapHooks
