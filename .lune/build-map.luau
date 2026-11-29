--!nonstrict
-- Regenerates the Workshop map model. Run from the repo root: `lune run build-map`
-- Writes assets/map/Workshop.rbxm (synced into Workspace by Rojo; see default.project.json).
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")

local Util = require("./map/Util")
local Terrain = require("./map/Terrain")
local WorkHall = require("./map/WorkHall")
local Sleigh = require("./map/Sleigh")
local Village = require("./map/Village")

local OUTPUT_DIR = "assets/map"
local OUTPUT = `{OUTPUT_DIR}/Workshop.rbxm`

if not fs.isDir(OUTPUT_DIR) then
	fs.writeDir(OUTPUT_DIR)
end

local root = Util.container("Model", "Workshop")
Terrain.ground(root)
Terrain.rim(root)
Terrain.mountains(root)
local hall = WorkHall.build(root)
local sleigh = Sleigh.build(root)
Village.build(root, hall, sleigh)

fs.writeFile(OUTPUT, roblox.serializeModel({ root }))

local parts = 0
for _, d in root:GetDescendants() do
	if d:IsA("BasePart") then
		parts += 1
	end
end
print(`Built {OUTPUT} ({parts} parts)`)
