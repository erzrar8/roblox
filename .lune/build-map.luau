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

-- Physics/render budget (vault: "roblox-performance-audit"): nothing in the map uses Touched, so no part needs
-- CanTouch; small decoration skips shadows. Tagged gameplay parts keep CanQuery for clicks and prompts.
local SMALL_SHADOW = 8 -- studs^3; below this a part casts no shadow
for _, d in root:GetDescendants() do
	if d:IsA("BasePart") then
		d.CanTouch = false
		local size = d.Size
		if size.X * size.Y * size.Z < SMALL_SHADOW then
			d.CastShadow = false
		end
		if not d.CanCollide and #d:GetTags() == 0 then
			d.CanQuery = false
		end
	end
end

fs.writeFile(OUTPUT, roblox.serializeModel({ root }))

local parts = 0
for _, d in root:GetDescendants() do
	if d:IsA("BasePart") then
		parts += 1
	end
end
print(`Built {OUTPUT} ({parts} parts)`)
