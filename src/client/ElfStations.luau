--!strict
-- Your own elves at work: each "ToyStation" part in the map (attribute Line = toy line id) shows one voxel elf
-- per elf you hired on that line, up to MAX_PER_STATION. Built on the client, so every player sees their own factory.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ModelBuild = require(Shared:WaitForChild("Voxel"):WaitForChild("ModelBuild"))
local PlayerState = require(script.Parent.PlayerState)

local MAX_PER_STATION = 6
local PER_ROW = 3
local SPACING = 4.4 -- stations are 14 x 10 studs: two rows of three
-- voxel models face -Z; turn them to face +Z (south), toward players walking up to the toy lines
local FACING = CFrame.Angles(0, math.pi, 0)

local ElfStations = {}

local shown: { [BasePart]: { Model } } = {}

local function place(station: BasePart, index: number, count: number): CFrame
	local row = (index - 1) // PER_ROW
	local inRow = math.min(PER_ROW, count - row * PER_ROW)
	local x = ((index - 1) % PER_ROW - (inRow - 1) / 2) * SPACING
	local z = if count > PER_ROW then (row - 0.5) * SPACING else 0
	local top = station.CFrame * CFrame.new(x, station.Size.Y / 2, z)
	return CFrame.new(top.Position) * FACING
end

local function sync(data: any)
	local state = PlayerState.get()
	for _, station in CollectionService:GetTagged("ToyStation") do
		if station:IsA("BasePart") then
			local line = station:GetAttribute("Line")
			local want = math.min(if type(line) == "string" then state.lines[line] or 0 else 0, MAX_PER_STATION)
			local list: { Model } = shown[station] or {}
			shown[station] = list
			if #list ~= want then
				for _, model in list do
					model:Destroy()
				end
				table.clear(list)
				for i = 1, want do
					local model = ModelBuild(data, place(station, i, want), "Elf")
					model:SetAttribute("Kind", "Elf")
					model:SetAttribute("Clip", "Work")
					model:AddTag("VoxelModel")
					model.Parent = workspace
					table.insert(list, model)
				end
			end
		end
	end
end

function ElfStations.start()
	local module = Shared:WaitForChild("Models"):FindFirstChild("ElfData")
	if not module then
		return
	end
	local data = require(module) :: any
	PlayerState.waitLoaded()
	PlayerState.onChange(function()
		sync(data)
	end)
	CollectionService:GetInstanceAddedSignal("ToyStation"):Connect(function()
		sync(data)
	end)
	sync(data)
end

return ElfStations
