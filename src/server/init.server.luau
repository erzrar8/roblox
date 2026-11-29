local VoxelModels = require(script.VoxelModels)

print("[server] started")

-- Demo of the voxel pipeline: the sample penguin next to spawn.
VoxelModels.spawn("Penguin", CFrame.new(0, 0.5, -16) * CFrame.Angles(0, math.pi, 0), "Idle")
