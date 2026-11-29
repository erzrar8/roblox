-- Builds voxel models exported by the lihfolk-stud-voxel skill (src/shared/Models/<Name>Data.luau).
-- Clients animate anything tagged "VoxelModel" (see client/VoxelAnimations).
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Models = Shared:WaitForChild("Models")
local ModelBuild = require(Shared:WaitForChild("Voxel"):WaitForChild("ModelBuild"))

local VoxelModels = {}

function VoxelModels.spawn(kind: string, place: CFrame, clip: string?): Model
	local model = ModelBuild(require(Models:WaitForChild(kind .. "Data")), place, kind)
	local outline = Instance.new("Highlight")
	outline.FillTransparency = 1
	outline.OutlineColor = Color3.new(0, 0, 0)
	outline.Parent = model
	model:SetAttribute("Kind", kind)
	model:SetAttribute("Clip", clip or "Idle")
	CollectionService:AddTag(model, "VoxelModel")
	model.Parent = workspace
	return model
end

return VoxelModels
