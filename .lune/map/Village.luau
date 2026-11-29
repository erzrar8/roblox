--!nonstrict
-- North Pole village around the workshop: spawn plaza, leaderboard, big tree, gingerbread huts, pond, cocoa stand,
-- gift mountain, lamp/candy-cane lines, pines.
local roblox = require("@lune/roblox")
local Util = require("./Util")
local Props = require("./Props")
local Terrain = require("./Terrain")
local Layout = require("./Layout")

local Vector3 = roblox.Vector3
local CFrame = roblox.CFrame
local Enum = roblox.Enum

local C = Util.C
local container = Util.container

local Village = {}
local HALF = Layout.HALF
local SP = Layout.SPAWN

-- ---------------------------------------------------------------------------------------------
local function gingerHut(parent, x, z, deg, wallColor, roofColor, name)
	local roofA, roofB = roofColor, Util.shade(roofColor, 0.78)
	local m = container("Model", name or "GingerbreadHut", parent)
	local F = Util.frame(m, Util.yaw(x, 0, z, deg))
	local h = 11
	F.slab(-10, 0, -8, 10, 0.6, 8, C.snowShade, { name = "Foundation", studs = true })
	F.base(0, 0.6, 0, 18, h, 14, wallColor, { name = "Walls" })
	for _, c in { { -9, -7 }, { 9, -7 }, { -9, 7 }, { 9, 7 } } do
		F.base(c[1], 0.6, c[2], 1.2, h, 1.2, C.white, { name = "CornerIcing" })
	end
	F.base(0, 6, 7.15, 18.4, 0.8, 0.4, C.white, { name = "IcingBand", collide = false })
	F.base(0, 6, -7.15, 18.4, 0.8, 0.4, C.white, { name = "IcingBand", collide = false })
	F.base(9.15, 6, 0, 0.4, 0.8, 14.4, C.white, { name = "IcingBand", collide = false })
	F.base(-9.15, 6, 0, 0.4, 0.8, 14.4, C.white, { name = "IcingBand", collide = false })
	-- door (front +Z), steps, candy frame
	F.base(0, 0.6, 7.2, 6.6, 8.6, 0.5, C.white, { name = "DoorFrame", collide = false })
	F.base(0, 0.6, 7.45, 5, 8, 0.4, C.gingerDark, { name = "Door", collide = false })
	F.base(0, 8.6, 7.4, 7.6, 1.2, 0.8, roofA, { name = "DoorCap", collide = false })
	F.base(1.6, 4, 7.8, 0.7, 0.7, 0.5, C.gold, { name = "Knob", collide = false })
	F.base(0, 0.6, 9, 8, 0.5, 2, C.creamDark, { name = "Step" })
	-- peppermint posts
	for _, px in { -4.2, 4.2 } do
		for k = 0, 3 do
			F.base(px, 0.6 + k * 2.2, 8.2, 1.2, 2.2, 1.2, k % 2 == 0 and C.red or C.white, { name = "Peppermint" })
		end
	end
	-- windows
	for _, wx in { -5.6, 5.6 } do
		F.base(wx, 4.6, 7.2, 3.8, 3.8, 0.5, C.white, { name = "WindowFrame", collide = false })
		F.base(wx, 5.0, 7.45, 3, 3, 0.4, C.ice, { name = "Window", collide = false })
		F.base(wx, 5.0, 7.7, 0.4, 3, 0.3, C.white, { name = "WindowBar", collide = false })
		F.base(wx, 6.4, 7.7, 3, 0.4, 0.3, C.white, { name = "WindowBar", collide = false })
		F.base(wx - 2.4, 4.6, 7.4, 0.9, 3.8, 0.4, roofA, { name = "Shutter", collide = false })
		F.base(wx + 2.4, 4.6, 7.4, 0.9, 3.8, 0.4, roofA, { name = "Shutter", collide = false })
	end
	for _, side in { -1, 1 } do
		F.base(side * 9.2, 4.6, 0, 0.5, 3.8, 3.8, C.white, { name = "WindowFrame", collide = false })
		F.base(side * 9.4, 5.0, 0, 0.4, 3, 3, C.ice, { name = "Window", collide = false })
	end
	-- stepped frosting roof
	local y = 0.6 + h
	for i = 0, 3 do
		local rw, rd = 22 - 4 * i, 18 - 4 * i
		if rd < 2 then
			rd = 2
		end
		F.base(0, y, 0, rw, 2.6, rd, i % 2 == 0 and roofA or roofB, { name = "RoofLayer" })
		F.base(0, y + 2.6, 0, rw - 0.6, 0.5, rd - 0.6, C.snow, { name = "RoofSnow", studs = true, collide = false })
		y += 3
	end
	-- gumdrops along the lowest eave
	local colors = { C.red, C.green, C.yellow, C.blue, C.orange, C.purple }
	for k = 0, 6 do
		F.base(-9 + k * 3, 0.6 + h + 3.1, 8, 1.4, 1.4, 1.4, colors[k % #colors + 1], { name = "Gumdrop", collide = false })
	end
	-- chimney
	F.base(5, 0.6 + h + 3, -2, 3, 6, 3, C.redDark, { name = "Chimney" })
	F.base(5, 0.6 + h + 9, -2, 3.8, 0.6, 3.8, C.dark, { name = "ChimneyCap", collide = false })
	F.base(5, 0.6 + h + 9.6, -2, 3, 0.4, 3, C.snow, { name = "ChimneySnow", collide = false })
	-- little lantern by the door
	local lp = F.point(-6.5, 0.6, 9.6)
	F.base(-6.5, 0.6, 9.6, 0.8, 3.4, 0.8, C.dark, { name = "LanternPost" })
	Props.lantern(m, lp.X, lp.Y + 3.4, lp.Z, false)
	return m
end

local function elfShed(parent, x, z, deg)
	-- smaller green workshop shed with a gold star
	local m = container("Model", "ElfShed", parent)
	local F = Util.frame(m, Util.yaw(x, 0, z, deg))
	F.base(0, 0, 0, 14, 9, 11, C.green, { name = "Walls" })
	F.base(0, 0, 5.6, 14.4, 1, 0.5, C.white, { name = "Skirting", collide = false })
	F.base(0, 0, 5.7, 5, 7.4, 0.4, C.woodDark, { name = "Door", collide = false })
	F.base(0, 7.4, 5.7, 6, 0.8, 0.6, C.white, { name = "DoorCap", collide = false })
	F.base(-4.6, 3.6, 5.7, 3, 3, 0.4, C.yellow, { name = "Window", collide = false })
	F.base(4.6, 3.6, 5.7, 3, 3, 0.4, C.yellow, { name = "Window", collide = false })
	for i = 0, 4 do
		local rw, rd = 16 - 3 * i, 13 - 3 * i
		F.base(0, 9 + i * 2.4, 0, rw, 2.4, math.max(rd, 2), i % 2 == 0 and C.red or C.redDark, { name = "RoofLayer" })
		F.base(0, 11.4 + i * 2.4, 0, rw - 0.6, 0.5, math.max(rd, 2) - 0.6, C.snow, { name = "RoofSnow", studs = true, collide = false })
	end
	F.base(0, 21.4, 0, 1.2, 2, 1.2, C.goldDark, { name = "StarPole" })
	F.base(0, 22.6, 0, 3, 1, 1, C.gold, { name = "Star", neon = true })
	F.base(0, 22.6, 0, 1, 3, 1, C.gold, { name = "Star", neon = true })
	return m
end

-- ---------------------------------------------------------------------------------------------
local function christmasTree(parent, cx, cz)
	local m = container("Model", "GiantChristmasTree", parent)
	Util.slab(m, cx - 14, 0, cz - 14, cx + 14, 1, cz + 14, C.white, { name = "Pedestal", studs = true })
	Util.slab(m, cx - 14.5, 0, cz - 14.5, cx + 14.5, 0.5, cz + 14.5, C.gold, { name = "PedestalTrim", collide = false })
	local F = Util.frame(m, CFrame.new(cx, 1, cz))
	F.base(0, 0, 0, 5, 6, 5, C.woodDark, { name = "Trunk" })
	local y, w = 4, 24
	local orn = { C.red, C.gold, C.blue, C.candyPink, C.white, C.orange }
	for k = 1, 5 do
		F.base(0, y, 0, w, 6, w, k % 2 == 0 and C.pineMid or C.pine, { name = "Tier", collide = k == 1 })
		F.base(0, y + 6, 0, w - 1.2, 0.6, w - 1.2, C.snow, { name = "Snow", studs = true, collide = false })
		-- baubles on the rim
		local o = w / 2
		for i = -2, 2 do
			for _, e in { { i * o / 2.2, o + 0.2 }, { i * o / 2.2, -o - 0.2 }, { o + 0.2, i * o / 2.2 }, { -o - 0.2, i * o / 2.2 } } do
				if (i + k) % 2 == 0 then
					F.base(e[1], y + 0.6 + ((i * 3 + k) % 3) * 1.2, e[2], 1.5, 1.5, 1.5, orn[(i + k * 2 + 12) % #orn + 1], { name = "Bauble", collide = false })
				end
			end
		end
		y += 6.6
		w -= 4.2
	end
	F.base(0, y - 0.6, 0, 3, 4, 3, C.pine, { name = "Tip", collide = false })
	F.base(0, y + 3.4, 0, 1.4, 4, 1.4, C.goldDark, { name = "StarPole", collide = false })
	F.base(0, y + 6, 0, 5, 1.6, 1.6, C.gold, { name = "Star", neon = true, collide = false })
	F.base(0, y + 6, 0, 1.6, 1.6, 5, C.gold, { name = "Star", neon = true, collide = false })
	F.base(0, y + 7.6, 0, 1.6, 4.6, 1.6, C.gold, { name = "Star", neon = true, collide = false })
	F.base(0, y + 4.6, 0, 1.6, 1.4, 1.6, C.gold, { name = "Star", neon = true, collide = false })
	-- string lights from the tip to the pedestal corners
	local top = Vector3.new(cx, y + 3, cz)
	for k, c in { { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } } do
		Props.stringLights(m, top, Vector3.new(cx + c[1] * 13, 6, cz + c[2] * 13), 0.5, 4, k)
	end
	return m
end

local function leaderboard(parent)
	local m = container("Model", "LeaderboardStand", parent)
	local pos = Vector3.new(-24, 0, 90)
	local origin = CFrame.lookAt(pos, Vector3.new(SP.x, 0, SP.z))
	local F = Util.frame(m, origin)
	-- the board's Front (-Z, LookVector) faces the spawn
	Util.part(m, "LeaderboardBoard", Vector3.new(14, 10, 1), origin * CFrame.new(0, 8, 0), Util.hex("#1B2B52"), { tags = { "LeaderboardBoard" } })
	F.box(0, 13.4, 0, 15.6, 0.8, 1.8, C.gold, { name = "FrameTop" })
	F.box(0, 2.6, 0, 15.6, 0.8, 1.8, C.gold, { name = "FrameBottom" })
	F.box(-7.4, 8, 0, 0.8, 10, 1.8, C.gold, { name = "FrameSide" })
	F.box(7.4, 8, 0, 0.8, 10, 1.8, C.gold, { name = "FrameSide" })
	for _, p in { { -7.4, 13.4 }, { 7.4, 13.4 }, { -7.4, 2.6 }, { 7.4, 2.6 } } do
		F.box(p[1], p[2], -0.8, 1.2, 1.2, 0.5, C.red, { name = "FrameStud", collide = false })
	end
	F.base(0, 13.8, 0, 16, 0.6, 2.2, C.snow, { name = "SnowCap", studs = true, collide = false })
	for _, px in { -5.5, 5.5 } do
		F.base(px, 0, 1.6, 1.8, 2.8, 1.8, C.woodDark, { name = "Leg" })
		F.base(px, 0, 1.6, 2.6, 0.6, 2.6, C.rockDark, { name = "Foot" })
	end
	F.base(0, 0.6, 1.6, 12, 1.2, 0.8, C.wood, { name = "Brace" })
	F.base(0, 0, -2.4, 9, 0.5, 2.4, C.red, { name = "Mat", collide = false })
	-- lanterns on the top corners, behind the frame plane
	for _, lx in { -7.4, 7.4 } do
		local p = F.point(lx, 14.4, 0.6)
		Props.lantern(m, p.X, p.Y, p.Z, false)
	end
	return m
end

local function pond(parent, cx, cz, w, d)
	local m = container("Model", "SkatingPond", parent)
	Util.slab(m, cx - w / 2 - 4, 0, cz - d / 2 - 4, cx + w / 2 + 4, 0.6, cz + d / 2 + 4, C.snow, { name = "PondRim", studs = true })
	Util.slab(m, cx - w / 2 - 2, 0, cz - d / 2 - 2, cx + w / 2 + 2, 0.9, cz + d / 2 + 2, C.snowBlue, { name = "PondRim2", studs = true })
	Util.slab(m, cx - w / 2, 0, cz - d / 2, cx + w / 2, 0.8, cz + d / 2, C.ice, { name = "Ice" })
	local r = Util.rng(808)
	for i = 1, 9 do
		local len = r.range(3, 8)
		local px, pz = cx + r.range(-w / 2 + 6, w / 2 - 6), cz + r.range(-d / 2 + 4, d / 2 - 4)
		local horiz = r.chance(0.5)
		Util.slab(m, px, 0.8, pz, px + (horiz and len or 0.4), 0.9, pz + (horiz and 0.4 or len), C.white, { name = "IceCrack", collide = false })
	end
	for k = 0, 7 do
		local px = cx - w / 2 + 3 + k * (w - 6) / 7
		Util.base(m, px, 0.9, cz - d / 2 - 3, 2.4, 1.6, 2, C.rock, { name = "Stone" })
		Util.base(m, px, 2.5, cz - d / 2 - 3, 2.0, 0.4, 1.6, C.snow, { name = "StoneSnow", collide = false })
	end
	for _, bx in { cx - 8, cx + 10 } do
		local F = Util.frame(m, CFrame.new(bx, 0.9, cz + d / 2 + 3.2))
		F.base(-2.6, 0, 0, 0.8, 1.6, 2, C.dark, { name = "BenchLeg" })
		F.base(2.6, 0, 0, 0.8, 1.6, 2, C.dark, { name = "BenchLeg" })
		F.base(0, 1.6, 0, 7, 0.6, 2.4, C.wood, { name = "BenchSeat" })
		F.base(0, 2.2, 0.9, 7, 1.8, 0.5, C.red, { name = "BenchBack" })
		F.base(0, 4.0, 0.9, 7.2, 0.4, 0.8, C.snow, { name = "BenchSnow", collide = false })
	end
	Props.signpost(m, cx, cz - d / 2 - 7, 14, 3.6, "SKATING POND", C.blueDark, 0, 3.6).Parent = m
	return m
end

local function cocoaStand(parent, x, z, deg)
	local m = container("Model", "CocoaStand", parent)
	local F = Util.frame(m, Util.yaw(x, 0, z, deg))
	F.base(0, 0, -2, 12, 8, 2, C.woodDark, { name = "BackWall" })
	F.base(0, 0, 1.5, 12, 3.6, 3, C.ginger, { name = "Counter" })
	F.base(0, 3.6, 1.5, 12.8, 0.5, 3.8, C.cream, { name = "CounterTop", studs = true })
	for _, px in { -5.6, 5.6 } do
		F.base(px, 0, 3.4, 0.9, 9, 0.9, C.woodDark, { name = "Post" })
		F.base(px, 0, -2, 0.9, 9, 0.9, C.woodDark, { name = "Post" })
	end
	F.base(0, 9, 0.8, 14, 0.7, 7.4, C.red, { name = "Awning", collide = false })
	for i = 0, 6 do
		F.base(-6 + i * 2, 8.0, 4.5, 2, 1.0, 0.5, i % 2 == 0 and C.red or C.white, { name = "AwningFringe", collide = false })
	end
	F.base(0, 9.7, 0.8, 12, 0.5, 5.8, C.snow, { name = "AwningSnow", collide = false, studs = true })
	local sign = F.box(0, 11.6, 3.0, 8, 2, 0.6, C.woodDark, { name = "CocoaSign", collide = false })
	F.base(0, 10.2, 3.0, 8.4, 0.4, 0.6, C.woodDark, { name = "SignBase", collide = false })
	Props.textGui(sign, Enum.NormalId.Back, "HOT COCOA", C.white, Util.hex("#4A2A12"), 50)
	for k = -2, 2, 2 do
		F.base(k * 1.2, 4.1, 1.5, 1.1, 1.3, 1.1, C.cream, { name = "Mug", collide = false })
		F.base(k * 1.2, 5.3, 1.5, 0.9, 0.1, 0.9, C.woodDark, { name = "Cocoa", collide = false })
	end
	F.base(4, 4.1, 1.5, 2.4, 2, 2, C.red, { name = "Pot", collide = false })
	return m
end

local function giftMountain(parent, cx, cz)
	local m = container("Model", "GiftMountain", parent)
	local r = Util.rng(99)
	local styles = {
		{ C.red, C.gold }, { C.blue, C.white }, { C.green, C.red }, { C.purple, C.yellow }, { C.orange, C.white }, { C.teal, C.red }, { C.candyPink, C.white },
	}
	local function box(x, y, z, w, h, d, st)
		Props.present(m, x, y, z, w, h, d, st[1], st[2])
	end
	local i = 0
	for gx = -1, 1 do
		for gz = -1, 1 do
			i += 1
			box(cx + gx * 9.2, 0, cz + gz * 9.2, 9, 8, 9, styles[(i - 1) % #styles + 1])
		end
	end
	for gx = -1, 0 do
		for gz = -1, 0 do
			i += 1
			box(cx + gx * 8.5 + 4.25, 8, cz + gz * 8.5 + 4.25, 8, 7, 8, styles[(i + 2) % #styles + 1])
		end
	end
	box(cx, 15, cz, 7, 6, 7, { C.gold, C.red })
	Util.base(m, cx - 2, 21.2, cz, 3.6, 2.4, 2, C.red, { name = "BigBow", collide = false })
	Util.base(m, cx + 2, 21.2, cz, 3.6, 2.4, 2, C.red, { name = "BigBow", collide = false })
	Util.base(m, cx, 21.2, cz, 2, 2.4, 2.4, C.redDark, { name = "BigBow", collide = false })
	Props.presentPile(m, cx - 14, cz + 14, 6, 6, r)
	Props.presentPile(m, cx + 15, cz + 12, 5, 5, r)
	return m
end

-- ---------------------------------------------------------------------------------------------
function Village.build(parent, hall, sleigh)
	local m = container("Model", "Village", parent)
	local R = Layout.reserve
	local r = Util.rng(1224)

	-- keep-outs for the random scatter
	R(-10, -18, 10, 146)
	R(-32, 90, 32, 146)
	R(-70, -94, 70, -8)
	R(60, -70, 148, -10)
	R(26, 92, 66, 132)
	R(-36, 80, -12, 100)

	-- ---- paving ----------------------------------------------------------------------------
	local paths = container("Model", "Paths", m)
	Terrain.path(paths, -7, -14, 7, 98, 0.3, "z", 7)
	do
		local pl = container("Model", "Plaza", paths)
		for ix = 0, 6 do
			for iz = 0, 5 do
				local x0, z0 = -28 + ix * 8, 96 + iz * 8
				Util.slab(pl, x0, 0, z0, math.min(x0 + 8, 28), 0.2, z0 + 8, (ix + iz) % 2 == 0 and C.pathA or C.pathB, { name = "PlazaTile" })
			end
		end
		Util.slab(pl, -28.6, 0, 95.4, 28.6, 0.35, 96, C.pathEdge, { name = "PlazaEdge", collide = false })
	end
	-- spawn rim (the SpawnLocation itself comes from the project file)
	Util.slab(m, SP.x - 7.5, 0, SP.z - 7.5, SP.x + 7.5, 0.9, SP.z + 7.5, C.gold, { name = "SpawnRim" })
	Util.slab(m, SP.x - 6.6, 0.9, SP.z - 6.6, SP.x + 6.6, 0.95, SP.z + 6.6, C.red, { name = "SpawnMat", collide = false })
	-- west avenue + door path, east connectors
	Terrain.path(paths, -100, -54, -62, -46, 0.25, "x", 6)
	Terrain.path(paths, -104, -54, -96, 48, 0.25, "z", 6)
	Terrain.path(paths, -104, 40, -7, 48, 0.25, "x", 6)
	Terrain.path(paths, 62, -54, 70, -46, 0.25, "x", 4)
	Terrain.path(paths, 7, 40, 78, 48, 0.25, "x", 6)
	Terrain.path(paths, 70, -18, 78, 48, 0.25, "z", 6)
	Terrain.path(paths, 62, -30, 70, -14, 0.25, "z", 6)
	Terrain.path(paths, 56, -22, 70, -14, 0.25, "x", 6)
	R(-106, -56, -60, -44)
	R(-106, -56, -94, 50)
	R(-106, 38, -5, 50)
	R(5, 38, 80, 50)
	R(68, -20, 80, 50)
	Terrain.path(paths, -96, -32, -88, -24, 0.25, "x", 4)
	Terrain.path(paths, -96, 2, -88, 10, 0.25, "x", 4)
	Terrain.path(paths, -116, -22, -104, -14, 0.25, "x", 4)
	Terrain.path(paths, -116, 10, -104, 18, 0.25, "x", 4)
	Terrain.path(paths, 78, 26, 95, 34, 0.25, "x", 4)
	Util.slab(m, -7, 0, -16, 7, 0.3, -14, C.pathA, { name = "PathToPorch" })

	-- ---- spawn plaza props ------------------------------------------------------------------
	leaderboard(m)
	christmasTree(m, 46, 112)
	for _, lx in { -26, 26 } do
		Props.lampPost(m, lx, 134, lx < 0 and 0 or 180, true)
		Props.lampPost(m, lx, 98, lx < 0 and 0 or 180, true)
	end
	-- welcome arch behind the spawn (text faces north)
	do
		local am = container("Model", "WelcomeArch", m)
		local F = Util.frame(am, Util.yaw(0, 0, 132, 180))
		for _, ax in { -12, 12 } do
			for k = 0, 8 do
				F.base(ax, k * 2, 0, 2.6, 2, 2.6, k % 2 == 0 and C.red or C.white, { name = "ArchPost" })
			end
			F.base(ax, 18, 0, 3.4, 1, 3.4, C.gold, { name = "ArchCap" })
		end
		local board = F.box(0, 20, 0, 26, 5, 1.2, C.blueDark, { name = "ArchSign" })
		Props.textGui(board, Enum.NormalId.Back, "NORTH POLE", C.white, Util.hex("#12305E"), 50)
		F.base(0, 22.5, 0, 27, 0.6, 1.8, C.snow, { name = "ArchSnow", studs = true, collide = false })
		F.base(0, 17.2, 0, 27, 0.6, 1.8, C.gold, { name = "ArchTrim", collide = false })
	end
	Props.presentPile(m, -18, 124, 5, 8, r)
	Props.presentPile(m, 18, 126, 5, 8, r)
	Props.snowman(m, -20, 108, 20, 1.1)
	Props.snowman(m, 22, 100, -30, 0.9)
	Props.fence(m, -28, 138, 28, 138, 4, C.red, C.white, 4, "PlazaFence")

	-- ---- main path dressing -------------------------------------------------------------------
	local line = container("Model", "PathDressing", m)
	local zs = { 82, 54, 26, 0 }
	for _, z in zs do
		Props.lampPost(line, -11.5, z, 0, true)
		Props.lampPost(line, 11.5, z, 180, true)
	end
	for i = 1, #zs - 1 do
		Props.stringLights(line, Vector3.new(-11.5, 9.6, zs[i]), Vector3.new(-11.5, 9.6, zs[i + 1]), 2.4, 5, i)
		Props.stringLights(line, Vector3.new(11.5, 9.6, zs[i]), Vector3.new(11.5, 9.6, zs[i + 1]), 2.4, 5, i + 2)
	end
	local z = 90
	while z > -8 do
		Props.candyCane(line, -8.8, z, 6 + (math.floor(z / 12) % 2) * 2, 0)
		Props.candyCane(line, 8.8, z, 6 + (math.floor(z / 12) % 2) * 2, 180)
		z -= 12
	end
	Props.snowman(line, -17, 66, 10, 1)
	Props.snowman(line, -14, 70, -10, 0.7)
	Props.snowman(line, 19, 30, -20, 1.2)
	Props.snowman(line, 14, 32, 10, 0.8)
	Props.candyCane(line, -15, -10, 14, 0)
	Props.candyCane(line, 15, -10, 14, 180)
	Props.signpost(line, -21, 53, 12, 3, "< ELF VILLAGE", C.blueDark, 0, 3).Parent = line
	Props.signpost(line, 21, 53, 12, 3, "SLEIGH DOCK >", C.red, 0, 3).Parent = line

	-- ---- west village -------------------------------------------------------------------------
	gingerHut(m, -80, -28, -90, C.ginger, C.candyPink, "GingerbreadHutA")
	gingerHut(m, -80, 6, -90, Util.hex("#C47A34"), C.red, "GingerbreadHutB")
	gingerHut(m, -122, -18, 90, C.ginger, Util.hex("#2FA84F"), "GingerbreadHutC")
	elfShed(m, -122, 14, 90)
	R(-92, -40, -68, -14)
	R(-92, -6, -68, 18)
	R(-134, -30, -110, -6)
	R(-132, 6, -112, 22)
	Props.presentPile(m, -96, -4, 4, 6, r)
	Props.snowman(m, -97, 22, -80, 1)
	cocoaStand(m, -40, 32, 0)
	R(-48, 24, -32, 38)
	pond(m, -70, 82, 40, 26)
	R(-96, 52, -40, 112)
	Props.lampPost(m, -94.6, 20, 180, true)
	Props.lampPost(m, -94.6, -30, 180, true)
	Props.lampPost(m, -94.6, 60, 180, true)
	for _, zz in { -20, 10, 36 } do
		Props.candyCane(m, -94.4, zz, 6, 180)
	end

	-- ---- east village -------------------------------------------------------------------------
	gingerHut(m, 104, 30, -90, Util.hex("#B3652B"), C.blue, "GingerbreadHutD")
	R(92, 18, 116, 44)
	giftMountain(m, 100, 92)
	R(80, 70, 124, 114)
	Props.lampPost(m, 82, 36, 0, true)
	Props.lampPost(m, 66, 52, 180, true)
	Props.lampPost(m, 30, 52, 180, true)
	Props.snowman(m, 70, 70, 30, 1)
	Props.snowman(m, 78, 66, 0, 0.8)

	-- ---- pines (first, so drifts and rocks fit around them) ---------------------------------------
	local trees = container("Model", "Trees", m)
	local function tryTree(x, z, s)
		if math.abs(x) > HALF - 6 or math.abs(z) > HALF - 6 then
			return false
		end
		if Layout.blocked(x, z, 3 + s * 2.5) then
			return false
		end
		Props.pine(trees, x, z, s, r)
		Layout.reserve(x - 3 * s, z - 3 * s, x + 3 * s, z + 3 * s)
		return true
	end
	for t = -HALF + 8, HALF - 8, 15 do
		for _, p in { { t, -HALF + 8 }, { t, HALF - 8 }, { -HALF + 8, t }, { HALF - 8, t } } do
			tryTree(p[1] + r.range(-3, 3), p[2] + r.range(-3, 3), r.range(1.2, 1.6))
		end
	end
	local clusters, ctries = 0, 0
	while clusters < 40 and ctries < 1500 do
		ctries += 1
		local cx, cz = r.range(-HALF + 16, HALF - 16), r.range(-HALF + 16, HALF - 16)
		if not Layout.blocked(cx, cz, 5) then
			local n = r.int(3, 5)
			local ok = 0
			for _ = 1, n do
				local a, dist = r.range(0, math.pi * 2), r.range(2, 10)
				if tryTree(cx + math.cos(a) * dist, cz + math.sin(a) * dist, r.range(0.8, 1.3)) then
					ok += 1
				end
			end
			if ok > 0 then
				clusters += 1
			end
		end
	end

	-- ---- snow drifts (low, off the paths) -----------------------------------------------------
	local drifts = container("Model", "Drifts", m)
	local placed, tries = 0, 0
	while placed < 22 and tries < 600 do
		tries += 1
		local dx, dz = r.range(-HALF + 14, HALF - 14), r.range(-HALF + 14, HALF - 14)
		local w, d, h = r.range(10, 20), r.range(8, 14), r.range(2.2, 4.2)
		if not Layout.blocked(dx, dz, math.max(w, d) / 2) then
			Props.drift(drifts, dx, dz, w, d, h)
			Layout.reserve(dx - w / 2, dz - d / 2, dx + w / 2, dz + d / 2)
			placed += 1
		end
	end

	-- ---- rocks ----------------------------------------------------------------------------------
	local rocks = container("Model", "Rocks", m)
	placed, tries = 0, 0
	while placed < 12 and tries < 600 do
		tries += 1
		local rx, rz = r.range(-HALF + 10, HALF - 10), r.range(-HALF + 10, HALF - 10)
		if not Layout.blocked(rx, rz, 5) then
			Props.rockPile(rocks, rx, rz, r.range(0.9, 1.5), r)
			Layout.reserve(rx - 4, rz - 4, rx + 4, rz + 4)
			placed += 1
		end
	end
	return m
end

return Village
