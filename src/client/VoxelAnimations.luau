-- Plays the voxel clips on every model built by VoxelModels (tagged "VoxelModel", attribute Kind = "<Name>").
-- Motor6D.Transform is client-side, so animation runs here.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Models = Shared:WaitForChild("Models")
local ModelAnimator = require(Shared:WaitForChild("Voxel"):WaitForChild("ModelAnimator"))

local VoxelAnimations = {}

local animators: { [Model]: any } = {}

local function attach(model: Model)
	local kind = model:GetAttribute("Kind")
	local data = Models:FindFirstChild(kind .. "Data")
	local clips = Models:FindFirstChild(kind .. "Clips")
	if not (data and clips) then
		return
	end
	local anim = ModelAnimator.new(model, require(data), require(clips))
	anim:Play(model:GetAttribute("Clip") or "Idle", true, 0)
	animators[model] = anim
end

function VoxelAnimations.start()
	CollectionService:GetInstanceAddedSignal("VoxelModel"):Connect(attach)
	CollectionService:GetInstanceRemovedSignal("VoxelModel"):Connect(function(model)
		animators[model] = nil
	end)
	for _, model in CollectionService:GetTagged("VoxelModel") do
		attach(model)
	end
	RunService.RenderStepped:Connect(function(dt)
		for _, anim in animators do
			anim:Step(dt)
		end
	end)
end

return VoxelAnimations
