--!nonstrict
-- Dumps every BasePart of assets/map/Workshop.rbxm to JSON for the Blender previewer (tools/map_preview.py).
-- Usage (repo root): lune run .lune/preview/export-parts [out.json]   (default /tmp/mapshots/parts.json)
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local serde = require("@lune/serde")
local process = require("@lune/process")

local input = "assets/map/Workshop.rbxm"
local output = process.args[1] or "/tmp/mapshots/parts.json"

local function round(n: number)
	return math.floor(n * 1000 + 0.5) / 1000
end

local roots = roblox.deserializeModel(fs.readFile(input))
local out = {}
local function walk(inst, path: string)
	for _, child in inst:GetChildren() do
		local p = path == "" and child.Name or (path .. "/" .. child.Name)
		if child:IsA("BasePart") then
			local comps = { child.CFrame:GetComponents() }
			local cf = {}
			for i, v in comps do
				cf[i] = round(v)
			end
			local tags = child:GetTags()
			table.insert(out, {
				name = child.Name,
				path = p,
				class = child.ClassName,
				shape = child:IsA("Part") and tostring(child.Shape) or "Block",
				size = { round(child.Size.X), round(child.Size.Y), round(child.Size.Z) },
				cf = cf,
				color = { round(child.Color.R), round(child.Color.G), round(child.Color.B) },
				transparency = child.Transparency,
				material = tostring(child.Material),
				tags = #tags > 0 and tags or nil,
			})
		end
		walk(child, p)
	end
end
for _, root in roots do
	walk(root, root.Name)
end

fs.writeFile(output, serde.encode("json", out))
print(`Exported {#out} parts to {output}`)
