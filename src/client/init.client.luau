local FolkMenus = require(script.FolkMenus)
local VoxelAnimations = require(script.VoxelAnimations)

print("[client] started")
task.spawn(VoxelAnimations.start)
task.spawn(FolkMenus.start)
