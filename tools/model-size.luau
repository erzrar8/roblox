-- Prints the height and footprint (studs) of an exported voxel model: lune run tools/model-size.luau <Data.luau>
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local data = luau.load(fs.readFile(process.args[1]), { environment = setmetatable({ Vector3 = roblox.Vector3 }, { __index = _G }) })()

local minV, maxV = { math.huge, math.huge, math.huge }, { -math.huge, -math.huge, -math.huge }
for _, b in data.Boxes do
	local size, pos = b[3], b[4]
	for i, axis in { "X", "Y", "Z" } do
		minV[i] = math.min(minV[i], pos[axis] - size[axis] / 2)
		maxV[i] = math.max(maxV[i], pos[axis] + size[axis] / 2)
	end
end
print(string.format("height %.2f (y %.2f..%.2f)  width %.2f  depth %.2f  boxes %d", maxV[2] - minV[2], minV[2], maxV[2], maxV[1] - minV[1], maxV[3] - minV[3], #data.Boxes))

