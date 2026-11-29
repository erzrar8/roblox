--!nonstrict
-- Reads assets/map/Workshop.rbxm back and checks the gameplay contract. Run: `lune run check-map`
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local process = require("@lune/process")

local INPUT = "assets/map/Workshop.rbxm"
local roots = roblox.deserializeModel(fs.readFile(INPUT))
local failures = {}

local function fail(msg: string)
	table.insert(failures, msg)
	print("FAIL: " .. msg)
end

local function fmt(v)
	return string.format("(%.1f, %.1f, %.1f)", v.X, v.Y, v.Z)
end

local parts = {}
local tagged = {}
local seenNames = {}
for _, root in roots do
	seenNames[root.Name] = root.ClassName
	local list = root:GetDescendants()
	table.insert(list, root)
	for _, d in list do
		if d:IsA("BasePart") then
			table.insert(parts, d)
			for _, t in d:GetTags() do
				tagged[t] = tagged[t] or {}
				table.insert(tagged[t], d)
			end
		end
	end
end

print(`Roots: {#roots} (Workshop is {seenNames.Workshop or "MISSING"})`)
if not seenNames.Workshop then
	fail("root named Workshop missing")
end
print(`BaseParts: {#parts}`)

local minY, maxY, minX, maxX, minZ, maxZ = math.huge, -math.huge, math.huge, -math.huge, math.huge, -math.huge
local unanchored, nan, tiny = 0, 0, 0
for _, p in parts do
	if not p.Anchored then
		unanchored += 1
	end
	local s = p.Size
	if s.X ~= s.X or s.Y ~= s.Y or s.Z ~= s.Z or s.X <= 0 or s.Y <= 0 or s.Z <= 0 then
		nan += 1
	end
	local pos = p.CFrame.Position
	if pos.X ~= pos.X or pos.Y ~= pos.Y or pos.Z ~= pos.Z then
		nan += 1
	end
	minY, maxY = math.min(minY, pos.Y - s.Y / 2), math.max(maxY, pos.Y + s.Y / 2)
	if math.abs(pos.X) < 400 and math.abs(pos.Z) < 400 then
		minX, maxX = math.min(minX, pos.X), math.max(maxX, pos.X)
		minZ, maxZ = math.min(minZ, pos.Z), math.max(maxZ, pos.Z)
	end
end
if unanchored > 0 then
	fail(`{unanchored} unanchored parts`)
end
if nan > 0 then
	fail(`{nan} parts with NaN/non-positive size or position`)
end
print(`Unanchored: {unanchored}, bad size/pos: {nan}; part extent X[{math.floor(minX)}, {math.floor(maxX)}] Z[{math.floor(minZ)}, {math.floor(maxZ)}] Y[{math.floor(minY)}, {math.floor(maxY)}]`)

print("Parts per group:")
local function countParts(inst)
	local n = 0
	for _, d in inst:GetDescendants() do
		if d:IsA("BasePart") then
			n += 1
		end
	end
	return n
end
for _, root in roots do
	for _, child in root:GetChildren() do
		if child.Name == "Village" then
			for _, g in child:GetChildren() do
				print(`  Village/{g.Name}: {child:IsA("BasePart") and 1 or countParts(g) + (g:IsA("BasePart") and 1 or 0)}`)
			end
		else
			print(`  {child.Name}: {countParts(child) + (child:IsA("BasePart") and 1 or 0)}`)
		end
	end
end

print("Tags:")
for _, t in { "Workbench", "SleighDock", "ToyStation", "LeaderboardBoard" } do
	print(`  {t}: {tagged[t] and #tagged[t] or 0}`)
end

-- Workbench
local wb = tagged.Workbench or {}
if #wb < 6 or #wb > 10 then
	fail(`Workbench count {#wb} not in 6..10`)
end
for _, p in wb do
	print(`  Workbench {p.Name} size {fmt(p.Size)} at {fmt(p.CFrame.Position)}`)
end

-- SleighDock
local dock = tagged.SleighDock or {}
if #dock ~= 1 then
	fail(`SleighDock count {#dock} ~= 1`)
else
	print(`  SleighDock size {fmt(dock[1].Size)} at {fmt(dock[1].CFrame.Position)}`)
end

-- ToyStation
local ts = tagged.ToyStation or {}
if #ts ~= 5 then
	fail(`ToyStation count {#ts} ~= 5`)
end
local want = { teddy = true, train = true, console = true, rocket = true, globe = true }
for _, p in ts do
	local line = p:GetAttribute("Line")
	print(`  ToyStation {p.Name} Line={line} size {fmt(p.Size)} top y={string.format("%.2f", p.CFrame.Position.Y + p.Size.Y / 2)} at {fmt(p.CFrame.Position)} transparency={p.Transparency} canCollide={p.CanCollide}`)
	if not want[line] then
		fail(`ToyStation {p.Name} has bad/duplicate Line {tostring(line)}`)
	end
	want[line] = nil
	if p.Transparency ~= 1 then
		fail(`ToyStation {p.Name} not transparent`)
	end
	if p.CanCollide then
		fail(`ToyStation {p.Name} collides`)
	end
end
for line in want do
	fail(`missing ToyStation line {line}`)
end

-- Elf floor: nothing may stand inside the volume 0.2..6 studs above each station top (axis-aligned bounds).
local function bounds(p)
	local c = { p.CFrame:GetComponents() }
	local s = p.Size
	local ex = (math.abs(c[4]) * s.X + math.abs(c[5]) * s.Y + math.abs(c[6]) * s.Z) / 2
	local ey = (math.abs(c[7]) * s.X + math.abs(c[8]) * s.Y + math.abs(c[9]) * s.Z) / 2
	local ez = (math.abs(c[10]) * s.X + math.abs(c[11]) * s.Y + math.abs(c[12]) * s.Z) / 2
	return c[1] - ex, c[1] + ex, c[2] - ey, c[2] + ey, c[3] - ez, c[3] + ez
end
for _, st in ts do
	local sp = st.CFrame.Position
	local top = sp.Y + st.Size.Y / 2
	local x0, x1, z0, z1 = sp.X - st.Size.X / 2, sp.X + st.Size.X / 2, sp.Z - st.Size.Z / 2, sp.Z + st.Size.Z / 2
	local blockers = 0
	for _, p in parts do
		if p ~= st then
			local ax0, ax1, ay0, ay1, az0, az1 = bounds(p)
			if ax1 > x0 and ax0 < x1 and az1 > z0 and az0 < z1 and ay1 > top + 0.2 and ay0 < top + 6 then
				blockers += 1
				print(`    blocker above {st.Name}: {p.Name} ({p.Parent.Name}) y {string.format("%.2f", ay0)}..{string.format("%.2f", ay1)}`)
			end
		end
	end
	if blockers > 0 then
		fail(`{st.Name}: {blockers} part(s) inside the elf floor volume`)
	end
end

-- LeaderboardBoard: Front face (-Z local = LookVector) should point at the spawn
local lb = tagged.LeaderboardBoard or {}
if #lb ~= 1 then
	fail(`LeaderboardBoard count {#lb} ~= 1`)
else
	local b = lb[1]
	local spawn = roblox.Vector3.new(0, b.CFrame.Position.Y, 118)
	local toSpawn = (spawn - b.CFrame.Position).Unit
	local dot = b.CFrame.LookVector:Dot(toSpawn)
	print(`  LeaderboardBoard size {fmt(b.Size)} at {fmt(b.CFrame.Position)} look {fmt(b.CFrame.LookVector)} dot(toSpawn)={string.format("%.3f", dot)}`)
	if dot < 0.95 then
		fail("LeaderboardBoard front does not face the spawn")
	end
end

-- Sign text labels
local labels = {}
for _, root in roots do
	for _, d in root:GetDescendants() do
		if d:IsA("TextLabel") then
			table.insert(labels, d.Text)
		end
	end
end
print(`SurfaceGui labels ({#labels}): {table.concat(labels, " | ")}`)

if #failures > 0 then
	print(`\n{#failures} check(s) failed`)
	process.exit(1)
end
print("\nAll map checks passed")
