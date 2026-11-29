--!nonstrict
-- Sleigh landing east of the hall: wooden dock platform, the delivery pad (tag SleighDock), a big red sleigh
-- full of gifts and a four-reindeer team.
local roblox = require("@lune/roblox")
local Util = require("./Util")
local Props = require("./Props")

local Vector3 = roblox.Vector3
local CFrame = roblox.CFrame
local Enum = roblox.Enum

local C = Util.C
local container = Util.container

local Sleigh = {}

Sleigh.platform = { x0 = 66, x1 = 142, z0 = -62, z1 = -18, top = 1 }
Sleigh.center = Vector3.new(102, 1, -40)
Sleigh.dock = Vector3.new(80, 1.5, -40)

local function reindeer(F, x: number, z: number, lead: boolean)
	local brown, belly = Util.hex("#9A5F2E"), C.cream
	for _, lx in { -1, 1 } do
		for _, lz in { -1.6, 1.6 } do
			F.base(x + lx * 0.9, 0, z + lz, 0.9, 3, 0.9, C.woodDark, { name = "Leg" })
			F.base(x + lx * 0.9, 0, z + lz, 1.1, 0.6, 1.1, C.dark, { name = "Hoof", collide = false })
		end
	end
	F.base(x, 3, z, 3, 3, 5.4, brown, { name = "Body" })
	F.base(x, 3, z, 2.4, 0.8, 4.6, belly, { name = "Belly", collide = false })
	F.base(x, 5.4, z - 2.8, 1.6, 3.2, 1.6, brown, { name = "Neck" })
	F.base(x, 7.6, z - 3.6, 2.2, 2, 2.6, brown, { name = "Head" })
	F.base(x, 7.6, z - 5.4, 1.3, 1.3, 1.2, belly, { name = "Snout" })
	F.base(x, 8.0, z - 6.1, 0.9, 0.9, 0.5, lead and C.red or C.dark, { name = "Nose", neon = lead })
	for _, ex in { -1, 1 } do
		F.base(x + ex * 1.35, 8.9, z - 3.4, 0.5, 1.2, 0.9, brown, { name = "Ear", collide = false })
		F.base(x + ex * 0.6, 9.6, z - 3.4, 0.4, 1.8, 0.4, C.wood, { name = "Antler", collide = false })
		F.base(x + ex * 1.2, 10.6, z - 3.4, 0.4, 0.4, 0.4, C.wood, { name = "Antler", collide = false })
		F.base(x + ex * 1.2, 10.6, z - 3.4, 1.4 * 0.5, 0.4, 0.4, C.wood, { name = "Antler", collide = false })
		F.base(x + ex * 1.8, 11.0, z - 3.4, 0.4, 1.4, 0.4, C.wood, { name = "Antler", collide = false })
		F.base(x + ex * 1.2, 11.4, z - 4.3, 0.4, 0.4, 1.2, C.wood, { name = "Antler", collide = false })
		F.base(x + ex * 0.9, 8.7, z - 4.8, 0.4, 0.4, 0.2, C.black, { name = "Eye", collide = false })
	end
	F.base(x, 5.3, z + 2.9, 1.0, 1.4, 0.9, C.white, { name = "Tail", collide = false })
	-- harness collar + bell
	F.base(x, 5.0, z - 2.1, 2.0, 0.7, 2.0, C.red, { name = "Collar", collide = false })
	F.base(x, 4.2, z - 3.0, 0.8, 0.8, 0.5, C.gold, { name = "Bell", collide = false })
end

function Sleigh.build(parent)
	local m = container("Model", "SleighLanding", parent)
	local p = Sleigh.platform
	local cx, cz = (p.x0 + p.x1) / 2, (p.z0 + p.z1) / 2

	-- Platform: planks in stripes + stone kerb + snow dusting
	local dockM = container("Model", "Dock", m)
	local x = p.x0
	local i = 0
	while x < p.x1 do
		Util.slab(dockM, x, 0, p.z0, math.min(x + 4, p.x1), p.top, p.z1, i % 2 == 0 and C.plank or C.plankDark, { name = "Planks", studs = true })
		x += 4
		i += 1
	end
	Util.slab(dockM, p.x0 - 0.6, 0, p.z0 - 0.6, p.x1 + 0.6, 0.5, p.z0, C.woodDark, { name = "Kerb" })
	Util.slab(dockM, p.x0 - 0.6, 0, p.z1, p.x1 + 0.6, 0.5, p.z1 + 0.6, C.woodDark, { name = "Kerb" })
	Util.slab(dockM, p.x1, 0, p.z0, p.x1 + 0.6, 0.5, p.z1, C.woodDark, { name = "Kerb" })
	-- edge bollards: candy-striped posts around the platform
	for z = p.z0 + 2, p.z1 - 2, 8 do
		Util.base(dockM, p.x1 - 0.8, p.top, z, 1.2, 3, 1.2, C.red, { name = "Bollard" })
		Util.base(dockM, p.x1 - 0.8, p.top + 3, z, 1.5, 0.5, 1.5, C.snow, { name = "BollardSnow", collide = false })
	end
	for xx = p.x0 + 6, p.x1 - 6, 8 do
		Util.base(dockM, xx, p.top, p.z0 + 0.8, 1.2, 3, 1.2, C.red, { name = "Bollard" })
		Util.base(dockM, xx, p.top, p.z1 - 0.8, 1.2, 3, 1.2, C.red, { name = "Bollard" })
	end

	-- Delivery pad (tag SleighDock): red carpet on a gold plinth
	local d = Sleigh.dock
	Util.slab(dockM, d.X - 6.2, p.top, d.Z - 6.2, d.X + 6.2, p.top + 0.8, d.Z + 6.2, C.gold, { name = "DockPlinth", studs = true })
	Util.part(dockM, "SleighDock", Vector3.new(10, 1, 10), CFrame.new(d.X, d.Y, d.Z), C.red, { tags = { "SleighDock" }, studs = true })
	for k = -1, 1 do
		Util.box(dockM, d.X + k * 3, d.Y + 0.55, d.Z, 0.8, 0.12, 8.4, C.white, { name = "DockStripe", collide = false })
	end
	-- arrow chevrons leading from the door to the pad (stepped arrow blocks on the planks)
	Util.slab(dockM, d.X - 14, p.top, d.Z - 0.8, d.X - 7, p.top + 0.15, d.Z + 0.8, C.yellow, { name = "ArrowShaft", collide = false })
	Util.slab(dockM, d.X - 8, p.top, d.Z - 2.4, d.X - 6.8, p.top + 0.15, d.Z + 2.4, C.yellow, { name = "ArrowHead", collide = false })
	-- signpost
	Props.signpost(dockM, d.X, d.Z - 9.5, 14, 4, "SLEIGH DOCK", C.red, 90, 3).Parent = dockM
	for _, dz in { -6.8, 6.8 } do
		Props.lampPost(dockM, d.X - 6.8, d.Z + dz, 0, true).Parent = dockM
	end

	-- The sleigh (front toward +X). Local: x lateral, z length (front = -Z), origin on the platform.
	local sm = container("Model", "Sleigh", m)
	local c = Sleigh.center
	local F = Util.frame(sm, Util.yaw(c.X, c.Y, c.Z, -90))
	local gold, red, redD = C.gold, C.red, C.redDark
	-- runners (stepped curl at the front)
	for _, rx in { -4.5, 4.5 } do
		F.base(rx, 0, 1, 1, 0.8, 24, C.goldDark, { name = "Runner" })
		F.base(rx, 0.8, -12, 1, 1.0, 2, C.goldDark, { name = "RunnerCurl" })
		F.base(rx, 1.8, -13.2, 1, 1.4, 1.6, C.goldDark, { name = "RunnerCurl" })
		F.base(rx, 3.2, -14, 1, 1.2, 1.2, gold, { name = "RunnerScroll" })
		F.base(rx, 0.8, 12, 1, 1.2, 1.2, C.goldDark, { name = "RunnerCurl" })
		for _, lz in { -8, 0, 8 } do
			F.base(rx, 0.8, lz, 1, 2.6, 1.2, C.goldDark, { name = "RunnerLeg" })
		end
	end
	F.base(0, 3.4, 0, 10, 1, 20, redD, { name = "Floor" })
	-- side walls (stepped upward toward the front)
	for _, sx in { -4.5, 4.5 } do
		F.base(sx, 4.4, 2, 1.2, 3, 16, red, { name = "Side" })
		F.base(sx, 4.4, -9, 1.2, 4, 6, red, { name = "SideFront" })
		F.base(sx, 4.4, -12.5, 1.2, 5, 2, red, { name = "SideFront" })
		F.base(sx, 8.4, -9, 1.4, 0.7, 6.4, gold, { name = "Trim" })
		F.base(sx, 7.4, 2, 1.4, 0.7, 16.4, gold, { name = "Trim" })
		F.base(sx, 9.4, -12.5, 1.4, 0.7, 2.4, gold, { name = "Trim" })
		F.base(sx, 4.6, 2, 1.4, 0.5, 16.4, C.white, { name = "SideStripe", collide = false })
	end
	F.base(0, 4.4, -13.1, 10, 5.2, 1.2, red, { name = "Dash" })
	F.base(0, 9.6, -13.1, 10.4, 0.7, 1.6, gold, { name = "DashTrim" })
	-- back rest: tall stepped
	F.base(0, 4.4, 11.4, 10, 7, 1.4, red, { name = "BackRest" })
	F.base(0, 11.4, 11.4, 8, 1.5, 1.4, red, { name = "BackRest" })
	F.base(0, 12.9, 11.4, 5, 1.2, 1.4, gold, { name = "BackCrest" })
	F.base(0, 11.4, 11.4, 10.4, 0.7, 1.8, gold, { name = "BackTrim" })
	-- seat + cushions
	F.base(0, 4.4, -2, 8, 1.8, 5, C.cream, { name = "Seat" })
	F.base(0, 6.2, -2, 8, 0.8, 5, C.red, { name = "Cushion" })
	F.base(0, 4.4, -8, 8, 0.1, 3, C.white, { name = "Blanket" })
	-- sack of gifts in the back
	local rr = Util.rng(31)
	F.base(0, 4.4, 6.2, 8, 3, 4.4, C.creamDark, { name = "Sack" })
	F.base(0, 7.4, 6.2, 7, 2.6, 3.8, C.cream, { name = "Sack" })
	F.base(0, 10, 6.2, 5, 1.8, 3, C.creamDark, { name = "Sack" })
	F.base(0, 11.8, 6.2, 3, 1, 2.2, C.cream, { name = "SackNeck" })
	F.base(0, 11.6, 6.2, 3.6, 0.6, 2.8, C.red, { name = "SackTie" })
	for k, st in { { C.green, C.red }, { C.blue, C.white }, { C.purple, C.yellow } } do
		local pt = F.point(-2 + k * 2, 10.4, 7.8)
		Props.present(sm, pt.X, pt.Y, pt.Z, 1.8, 1.8, 1.8, st[1], st[2], false)
	end
	-- harness bars forward to the reindeer
	F.base(-2.2, 2.6, -22, 0.5, 0.5, 20, C.goldDark, { name = "Harness", collide = false })
	F.base(2.2, 2.6, -22, 0.5, 0.5, 20, C.goldDark, { name = "Harness", collide = false })
	F.base(-2.2, 2.6, -14, 0.5, 0.5, 4, C.goldDark, { name = "Harness", collide = false })
	F.base(2.2, 2.6, -14, 0.5, 0.5, 4, C.goldDark, { name = "Harness", collide = false })

	-- reindeer team
	local tm = container("Model", "ReindeerTeam", m)
	local R = Util.frame(tm, Util.yaw(c.X, c.Y, c.Z, -90))
	for row, z in { -21, -30 } do
		for _, rx in { -3, 3 } do
			reindeer(R, rx, z, row == 2 and rx > 0)
		end
	end

	-- gifts stacked around the sleigh's tail and edge
	local pr = Util.rng(2024)
	Props.presentPile(m, 90, -55, 4, 9, pr, p.top)
	Props.presentPile(m, 90, -25, 4, 7, pr, p.top)
	Props.presentPile(m, 126, -56, 3, 6, pr, p.top)
	-- stack of wooden crates with the SLEIGH sign
	return m
end

return Sleigh
