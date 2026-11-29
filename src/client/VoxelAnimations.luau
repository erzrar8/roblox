-- Plays the voxel clips on every model tagged "VoxelModel" (attribute Kind = "<Name>", Clip = clip name).
-- Motor6D.Transform is client-side, so animation runs here. Far models update less often (distance LOD), and
-- each model starts at a random point in its clip so a row of elves doesn't move in lockstep.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Models = Shared:WaitForChild("Models")
local ModelAnimator = require(Shared:WaitForChild("Voxel"):WaitForChild("ModelAnimator"))

-- { max distance in studs, update every Nth frame }; beyond the last band the model is not animated
local LOD = { { 60, 1 }, { 150, 2 }, { 300, 4 } }

local VoxelAnimations = {}

type Entry = { anim: any, root: BasePart?, pending: number, phase: number }
local entries: { [Model]: Entry } = {}
local frame = 0

local function attach(model: Model)
	local kind = model:GetAttribute("Kind")
	local data = Models:FindFirstChild(kind .. "Data")
	local clips = Models:FindFirstChild(kind .. "Clips")
	if not (data and clips) then
		return
	end
	local anim = ModelAnimator.new(model, require(data), require(clips))
	local length = anim:Play(model:GetAttribute("Clip") or "Idle", true, 0)
	anim:Step(math.random() * length)
	entries[model] = { anim = anim, root = model.PrimaryPart, pending = 0, phase = math.random(0, 3) }
end

function VoxelAnimations.start()
	CollectionService:GetInstanceAddedSignal("VoxelModel"):Connect(attach)
	CollectionService:GetInstanceRemovedSignal("VoxelModel"):Connect(function(model)
		entries[model] = nil
	end)
	for _, model in CollectionService:GetTagged("VoxelModel") do
		attach(model)
	end
	RunService.RenderStepped:Connect(function(dt)
		frame += 1
		local camera = workspace.CurrentCamera
		local eye = camera and camera.CFrame.Position or Vector3.zero
		for _, e in entries do
			e.pending += dt
			local distance = if e.root then (e.root.Position - eye).Magnitude else 0
			local every = nil
			for _, band in LOD do
				if distance <= band[1] then
					every = band[2]
					break
				end
			end
			if every and (frame + e.phase) % every == 0 then
				e.anim:Step(e.pending)
				e.pending = 0
			end
		end
	end)
end

return VoxelAnimations
