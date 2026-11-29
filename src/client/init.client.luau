local ElfStations = require(script.ElfStations)
local Hud = require(script.Hud)
local Menus = require(script.Menus)
local VoxelAnimations = require(script.VoxelAnimations)

task.spawn(VoxelAnimations.start)
task.spawn(Hud.start)
task.spawn(Menus.start)
task.spawn(ElfStations.start)
