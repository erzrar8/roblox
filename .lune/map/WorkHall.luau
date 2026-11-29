--!nonstrict
-- Santa's workshop: open-front work hall (workbenches + toy lines), stepped roof, clock tower.
-- Hall interior: X in [-60, 60], Z in [-80, -20] (front/south side open between candy columns).
local roblox = require("@lune/roblox")
local Util = require("./Util")
local Props = require("./Props")
local Toys = require("./Toys")

local Vector3 = roblox.Vector3
local CFrame = roblox.CFrame
local Enum = roblox.Enum

local C = Util.C
local container = Util.container

local WorkHall = {}

local X0, X1, Z0, Z1 = -60, 60, -80, -20
local FL = 0.5 -- floor top
local H = 18 -- ceiling underside
local DOOR_Z0, DOOR_Z1, DOOR_H = -55, -45, 12
local STATION_Z = -64
local STATION_X = { -44, -22, 0, 22, 44 }

WorkHall.bounds = { x0 = X0, x1 = X1, z0 = Z0, z1 = Z1 }

local function banded(parent, cx, cz, w, y0, y1, band, colA, colB, name)
	local y = y0
	local i = 0
	while y < y1 - 0.01 do
		local h = math.min(band, y1 - y)
		Util.base(parent, cx, y, cz, w, h, w, i % 2 == 0 and colA or colB, { name = name or "Column" })
		y += h
		i += 1
	end
end

local function windowOnX(parent, x: number, sign: number, zc: number, yc: number)
	-- window on a wall plane x, bulging toward `sign` (+1 east face, -1 west face)
	Util.box(parent, x + sign * 0.3, yc, zc, 0.6, 8, 8, C.white, { name = "WindowFrame" })
	Util.box(parent, x + sign * 0.55, yc, zc, 0.6, 6, 6, C.ice, { name = "WindowPane" })
	Util.box(parent, x + sign * 0.8, yc, zc, 0.5, 6, 0.6, C.white, { name = "WindowBar" })
	Util.box(parent, x + sign * 0.8, yc, zc, 0.5, 0.6, 6, C.white, { name = "WindowBar" })
	Util.box(parent, x + sign * 0.5, yc - 4.3, zc, 1.0, 0.6, 9, C.snow, { name = "WindowSill", collide = false })
end

-- ---------------------------------------------------------------------------------------------
local function buildShell(root)
	local m = container("Model", "Shell", root)

	-- Floor: wooden planks in 4-stud strips along X, red rug down the middle aisle.
	local zf = -82
	local i = 0
	while zf < -14 do
		Util.slab(m, -62, 0, zf, 62, FL, zf + 4, i % 2 == 0 and C.plank or C.plankDark, { name = "Floor", studs = true })
		zf += 4
		i += 1
	end
	Util.slab(m, -4, FL, -58, 4, FL + 0.15, -14, C.red, { name = "Rug", collide = false })
	Util.slab(m, -4.8, FL, -58, -4, FL + 0.15, -14, C.gold, { name = "RugTrim", collide = false })
	Util.slab(m, 4, FL, -58, 4.8, FL + 0.15, -14, C.gold, { name = "RugTrim", collide = false })

	-- Back wall + side walls (cream) with red wainscot and gold chair rail on both faces.
	Util.slab(m, -62, 0, -82, 62, H, -80, C.cream, { name = "BackWall" })
	Util.slab(m, -62, FL, -80, 62, 4.5, -79.6, C.red, { name = "Wainscot", collide = false })
	Util.slab(m, -62, 4.5, -80, 62, 5.0, -79.6, C.gold, { name = "ChairRail", collide = false })
	Util.slab(m, -62, FL, -82.4, 62, 4.5, -82, C.redDark, { name = "Wainscot", collide = false })
	for _, side in { -1, 1 } do
		local xi, xo = side * 60, side * 62
		local function seg(za, zb)
			Util.slab(m, math.min(xi, xo), 0, za, math.max(xi, xo), H, zb, C.cream, { name = "SideWall" })
			local ia, ib = math.min(xi, xi - side * 0.4), math.max(xi, xi - side * 0.4)
			Util.slab(m, ia, FL, za, ib, 4.5, zb, C.red, { name = "Wainscot", collide = false })
			Util.slab(m, ia, 4.5, za, ib, 5.0, zb, C.gold, { name = "ChairRail", collide = false })
			local oa, ob = math.min(xo, xo + side * 0.4), math.max(xo, xo + side * 0.4)
			Util.slab(m, oa, 0, za, ob, 4.5, zb, C.redDark, { name = "Wainscot", collide = false })
		end
		seg(-82, DOOR_Z0)
		seg(DOOR_Z1, -20)
		Util.slab(m, math.min(xi, xo), DOOR_H, DOOR_Z0, math.max(xi, xo), H, DOOR_Z1, C.cream, { name = "Lintel" })
		-- doorway frame (10 wide x 12 tall, thick candy posts) + gold arch cap
		for _, dz in { DOOR_Z0 - 0.5, DOOR_Z1 + 0.5 } do
			Util.base(m, side * 61, 0, dz, 3, DOOR_H, 1.6, C.red, { name = "DoorPost" })
			Util.base(m, side * 61, 0, dz, 3.6, 1, 2.2, C.gold, { name = "DoorFoot" })
		end
		Util.base(m, side * 61, DOOR_H, -50, 3.4, 1.4, 12.6, C.gold, { name = "DoorLintel" })
		Util.base(m, side * 61, DOOR_H + 1.4, -50, 3, 1.2, 9.6, C.red, { name = "DoorCrest" })
		Util.base(m, side * 61, DOOR_H + 2.6, -50, 2.6, 1.2, 5.6, C.red, { name = "DoorCrest" })
		Util.base(m, side * 61, DOOR_H + 3.8, -50, 2.2, 1.0, 2.2, C.gold, { name = "DoorCrest" })
		-- windows
		for _, zc in { -72, -64, -32, -26 } do
			if zc < -70 or zc > -40 then
				windowOnX(m, xi, -side, zc, 10)
				windowOnX(m, xo, side, zc, 10)
			end
		end
		-- snow on door lintel
		Util.base(m, side * 61, DOOR_H + 5.0, -50, 1.8, 0.4, 1.8, C.snow, { name = "Snow", collide = false })
	end

	-- Corner columns at the back, and front columns (candy striped) + fascia.
	for _, side in { -1, 1 } do
		banded(m, side * 61, -81, 3, 0, H, 3, C.red, C.white, "CornerColumn")
		Util.base(m, side * 61, 0, -81, 4, 1, 4, C.gold, { name = "Plinth" })
		banded(m, side * 61, -21, 3, 0, H, 3, C.red, C.white, "FrontColumn")
		Util.base(m, side * 61, 0, -21, 4, 1, 4, C.gold, { name = "Plinth" })
	end
	for _, x in { -50, -30, -10, 10, 30, 50 } do
		banded(m, x, -21, 3, FL, H, 3, C.red, C.white, "FrontColumn")
		Util.base(m, x, FL, -21, 4, 1, 4, C.gold, { name = "Plinth" })
		Util.base(m, x, H - 1, -20.6, 4, 1, 4, C.gold, { name = "Capital" })
	end
	-- fascia beam with gold trim
	Util.slab(m, -63, 15, -23, 63, H + 1, -19, C.red, { name = "Fascia" })
	Util.slab(m, -63, 14.2, -23.2, 63, 15, -18.8, C.gold, { name = "FasciaTrim" })
	-- porch slab so the floor reads as a stage in front of the hall
	Util.slab(m, -62, 0, -20, 62, FL, -14, C.plank, { name = "Porch", studs = true })

	-- Ceiling, beams
	Util.slab(m, -62, H, -82, 62, H + 1, -18, C.creamDark, { name = "Ceiling" })
	for _, x in { -60, -40, -20, 0, 20, 40, 60 } do
		Util.slab(m, x - 0.9, H - 1.8, -80, x + 0.9, H, -20, C.woodDark, { name = "Beam" })
	end
	for _, z in { -30, -50, -70 } do
		Util.slab(m, -60, H - 1.8, z - 0.9, 60, H, z + 0.9, C.wood, { name = "CrossBeam" })
	end
	return m
end

local function buildRoof(root)
	local m = container("Model", "Roof", root)
	local cz = -50
	for i = 0, 7 do
		local hx, hz = 66 - 4 * i, 34 - 4 * i
		local y = H + 1 + 3 * i
		local col = i % 2 == 0 and C.red or C.redDark
		Util.slab(m, -hx, y, cz - hz, hx, y + 3, cz + hz, col, { name = "RoofLayer" })
		Util.slab(m, -hx + 0.4, y + 3, cz - hz + 0.4, hx - 0.4, y + 3.5, cz + hz - 0.4, C.snow, { name = "RoofSnow", studs = true })
	end
	-- gold eave trim on the lowest layer
	Util.slab(m, -66.4, H + 1, cz + 34, 66.4, H + 1.8, cz + 34.4, C.gold, { name = "EaveTrim", collide = false })

	-- billboard sign on the lowest roof layer
	local sy = H + 1 + 3 + 0.5
	local sign = Util.box(m, 0, sy + 3.5, -19.4, 44, 7, 1, C.blueDark, { name = "HallSign" })
	Props.textGui(sign, Enum.NormalId.Back, "SANTA'S WORKSHOP", C.white, Util.hex("#12305E"), 40)
	Util.slab(m, -22.8, sy, -19.9, 22.8, sy + 0.6, -18.9, C.gold, { name = "SignTrim" })
	Util.slab(m, -22.8, sy + 6.4, -19.9, 22.8, sy + 7.0, -18.9, C.gold, { name = "SignTrim" })
	Util.slab(m, -22.8, sy, -19.9, -22.0, sy + 7, -18.9, C.gold, { name = "SignTrim" })
	Util.slab(m, 22.0, sy, -19.9, 22.8, sy + 7, -18.9, C.gold, { name = "SignTrim" })
	Util.slab(m, -22, sy + 7, -19.9, 22, sy + 7.6, -18.9, C.snow, { name = "SignSnow", collide = false, studs = true })
	Util.slab(m, -22, sy + 3.4, -24, 22, sy + 7, -20, C.woodDark, { name = "SignBacking" })
	-- hanging string lights along the fascia
	for _, x0 in { -60, -40, -20, 0, 20, 40 } do
		Props.stringLights(m, Vector3.new(x0, 14.2, -17.5), Vector3.new(x0 + 20, 14.2, -17.5), 1.8, 4, math.floor(x0 / 20))
	end

	-- chimneys
	for _, cx in { -34, 36 } do
		local y0 = H + 1 + 9.5
		Util.base(m, cx, y0, -40, 6, 12, 6, C.redDark, { name = "Chimney" })
		for k = 0, 3 do
			Util.base(m, cx, y0 + 1 + k * 3, -40 + 3.05, 6.2, 0.5, 0.1, C.creamDark, { name = "Mortar", collide = false })
		end
		Util.base(m, cx, y0 + 12, -40, 7, 1, 7, C.dark, { name = "ChimneyCap" })
		Util.base(m, cx, y0 + 13, -40, 6, 0.5, 6, C.snow, { name = "ChimneySnow", collide = false })
		Util.base(m, cx + 1, y0 + 13.5, -40, 3, 3, 3, C.white, { name = "Smoke", collide = false })
		Util.base(m, cx + 2.5, y0 + 16.5, -40, 2.5, 2.5, 2.5, C.snowShade, { name = "Smoke", collide = false })
		Util.base(m, cx + 4, y0 + 19.2, -40, 2, 2, 2, C.snowShade, { name = "Smoke", collide = false })
	end
	return m
end

local function clockFace(F)
	F.box(0, 0, 0, 9, 9, 0.8, C.dark, { name = "ClockRim" })
	F.box(0, 0, 0.3, 8, 8, 0.6, C.white, { name = "ClockFace" })
	for _, p in { { 0, 3.3 }, { 0, -3.3 }, { 3.3, 0 }, { -3.3, 0 } } do
		F.box(p[1], p[2], 0.7, 0.6, 0.6, 0.3, C.dark, { name = "ClockTick", collide = false })
	end
	F.box(0, 0, 0.7, 0.8, 0.8, 0.3, C.red, { name = "ClockHub", collide = false })
	F.box(0, 1.2, 0.75, 0.5, 2.6, 0.25, C.dark, { name = "ClockHand", collide = false })
	F.box(1.0, 0, 0.75, 2.0, 0.5, 0.25, C.dark, { name = "ClockHand", collide = false })
end

local function buildTower(root)
	local m = container("Model", "ClockTower", root)
	local cx, cz = 0, -50
	local y0 = 40
	-- shaft with corner pillars
	Util.base(m, cx, y0, cz, 16, 26, 16, C.cream, { name = "TowerShaft" })
	for _, dx in { -1, 1 } do
		for _, dz in { -1, 1 } do
			banded(m, cx + dx * 8, cz + dz * 8, 2, y0, y0 + 26, 3, C.red, C.white, "TowerPillar")
		end
	end
	Util.base(m, cx, y0 + 10, cz, 17.2, 1, 17.2, C.gold, { name = "TowerBand" })
	Util.base(m, cx, y0 + 25, cz, 18, 1.5, 18, C.red, { name = "TowerCornice" })
	for k, deg in { 0, 90, 180, 270 } do
		clockFace(Util.frame(m, Util.yaw(cx, y0 + 18, cz, deg) * CFrame.new(0, 0, 8.4)))
		-- arched belfry windows lower
		local W = Util.frame(m, Util.yaw(cx, y0 + 5, cz, deg) * CFrame.new(0, 0, 8.1))
		W.box(0, 0, 0, 4, 6, 0.5, C.dark, { name = "Belfry" })
		W.box(0, 3.4, 0, 3, 1, 0.5, C.dark, { name = "Belfry" })
	end
	-- stepped spire
	local cap = { 18, 14, 10, 6, 3 }
	for i, w in cap do
		Util.base(m, cx, y0 + 26.5 + (i - 1) * 3, cz, w, 3, w, (i % 2 == 1) and C.red or C.redDark, { name = "Spire" })
		Util.base(m, cx, y0 + 26.5 + i * 3, cz, w - 0.8, 0.4, w - 0.8, C.snow, { name = "SpireSnow", collide = false })
	end
	-- golden star (plus + diamond of cubes)
	local sy = y0 + 26.5 + 5 * 3 + 0.8
	Util.base(m, cx, sy, cz, 1.6, 6, 1.6, C.goldDark, { name = "StarPole" })
	Util.base(m, cx, sy + 6, cz, 4, 1.4, 1.4, C.gold, { name = "Star", neon = true })
	Util.base(m, cx, sy + 6, cz, 1.4, 1.4, 4, C.gold, { name = "Star", neon = true })
	Util.base(m, cx, sy + 7.4, cz, 1.4, 4, 1.4, C.gold, { name = "Star", neon = true })
	Util.base(m, cx, sy + 4.6, cz, 1.4, 1.4, 1.4, C.gold, { name = "Star", neon = true })
	Util.base(m, cx, sy + 6.4, cz, 2.4, 2.4, 2.4, C.yellow, { name = "StarCore", neon = true })
	return m
end

-- ---------------------------------------------------------------------------------------------
local function bench(parent, x: number, z: number, idx: number, r)
	local m = container("Model", "WorkBench" .. idx, parent)
	Util.part(m, "Bench" .. idx, Vector3.new(6, 3.5, 4), CFrame.new(x, FL + 1.75, z), C.wood, { tags = { "Workbench" }, studs = false })
	local top = FL + 3.5
	Util.slab(m, x - 3.3, top, z - 2.3, x + 3.3, top + 0.4, z + 2.3, C.woodLight, { name = "BenchTop", studs = true })
	Util.slab(m, x - 3.1, FL + 0.3, z + 2.0, x + 3.1, FL + 1.1, z + 2.3, C.red, { name = "KickStripe", collide = false })
	Util.slab(m, x - 3.1, FL + 1.1, z + 2.0, x + 3.1, FL + 1.5, z + 2.3, C.white, { name = "KickStripe", collide = false })
	Util.slab(m, x - 3.1, FL + 1.5, z + 2.0, x + 3.1, FL + 1.9, z + 2.3, C.red, { name = "KickStripe", collide = false })
	local F = Util.frame(m, CFrame.new(x, top + 0.4, z))
	local k = idx % 4
	if k == 0 then
		Toys.teddy(F, -1.6, 0, 0, 0.55, C.woodLight)
		F.base(1.8, 0, 0.3, 0.5, 0.5, 1.8, C.wood, { name = "Hammer", collide = false })
		F.base(1.8, 0, -0.7, 1.3, 0.8, 0.7, C.grey, { name = "HammerHead", collide = false })
	elseif k == 1 then
		Toys.train(F, -0.6, 0, 0, C.blue)
		F.base(2.4, 0, -1.2, 0.8, 0.8, 0.8, C.yellow, { name = "Block", collide = false })
	elseif k == 2 then
		Toys.console(F, -1.2, 0, 0, C.white)
		F.base(2.2, 0, 1.2, 0.9, 0.9, 0.9, C.red, { name = "Block", collide = false })
	else
		Toys.snowGlobe(F, -1.6, 0, 0, 0.55)
		Toys.rocket(F, 1.8, 0, 0, 3.4, C.orange)
	end
	-- desk lamp
	F.base(-2.6, 0, -1.4, 0.8, 0.3, 0.8, C.dark, { name = "LampBase", collide = false })
	F.base(-2.6, 0.3, -1.4, 0.3, 1.6, 0.3, C.dark, { name = "LampNeck", collide = false })
	F.base(-2.6, 1.9, -1.4, 1.1, 0.6, 1.1, C.gold, { name = "LampShade", collide = false })
	return m
end

local function benchRows(root)
	local m = container("Model", "Workbenches", root)
	local r = Util.rng(404)
	local idx = 0
	for _, z in { -32, -44 } do
		for _, x in { -27, -9, 9, 27 } do
			idx += 1
			bench(m, x, z, idx, r)
		end
	end
	return m
end

-- ---------------------------------------------------------------------------------------------
local LINES = {
	{ line = "teddy", label = "TEDDY BEARS", color = Util.hex("#B5651D"), trim = C.candyPink },
	{ line = "train", label = "TOY TRAINS", color = Util.hex("#238A43"), trim = C.gold },
	{ line = "console", label = "GAME CONSOLES", color = C.blue, trim = C.white },
	{ line = "rocket", label = "ROCKETS", color = C.red, trim = C.gold },
	{ line = "globe", label = "SNOW GLOBES", color = Util.hex("#14A9A0"), trim = C.white },
}

local function conveyor(F, zc: number, color)
	F.base(0, FL, zc, 16, 2, 2.6, C.darkGrey, { name = "ConveyorBody" })
	F.base(0, FL + 2, zc, 15, 0.4, 2.2, C.black, { name = "ConveyorBelt" })
	for i = -3, 3 do
		F.base(i * 2.2, FL + 2.4, zc, 0.4, 0.15, 2.2, C.grey, { name = "BeltRib", collide = false })
	end
	for _, sx in { -8, 8 } do
		F.base(sx, FL, zc, 1, 3.4, 3, color, { name = "ConveyorEnd" })
	end
	for i = -3, 3 do
		F.base(i * 2.4 + 1.2, FL + 2.5, zc - 1.2, 1.2, 0.1, 0.4, i % 2 == 0 and C.yellow or C.black, { name = "Hazard", collide = false })
	end
end

local function stationTheme(F, spec, y)
	local line = spec.line
	local zb = -8 -- belt centre line (local), just behind the flat elf floor
	local belt = FL + 2.4
	if line == "teddy" then
		conveyor(F, zb, spec.color)
		for i = -2, 2, 2 do
			Toys.teddy(F, i * 2.6, belt, zb, 0.6, i == 0 and C.woodLight or C.candyPink)
		end
		-- stuffing machine: two drums with hopper funnels
		for _, mx in { -4.5, 4.5 } do
			F.base(mx, FL, -11.5, 5, 6.5, 4, C.candyPink, { name = "StuffMachine" })
			F.base(mx, FL + 6.5, -11.5, 5.6, 0.6, 4.6, C.white, { name = "MachineTop" })
			F.base(mx, FL + 7.1, -11.5, 3.6, 1.0, 3.2, C.grey, { name = "Funnel" })
			F.base(mx, FL + 8.1, -11.5, 2.4, 1.0, 2.2, C.grey, { name = "Funnel" })
			F.base(mx - 1.8, FL + 6.5 + 0.6, -11.5, 1.0, 1.0, 1.0, C.woodLight, { name = "Ear", collide = false })
			F.base(mx + 1.8, FL + 6.5 + 0.6, -11.5, 1.0, 1.0, 1.0, C.woodLight, { name = "Ear", collide = false })
			F.base(mx, FL + 2, -9.4, 3, 1.6, 0.3, C.dark, { name = "Chute", collide = false })
			F.base(mx, FL + 3.6, -9.4, 3.4, 0.5, 0.4, C.red, { name = "MachineStripe", collide = false })
		end
		-- stuffing pipes to the ceiling-height shelf
		F.base(0, FL, -12.2, 3, 3.2, 3, C.woodLight, { name = "CottonBale" })
		F.base(0, FL + 3.2, -12.2, 2.4, 2.4, 2.4, C.white, { name = "CottonBale" })
		Toys.teddy(F, 0, FL + 5.6, -12.2, 0.7, C.woodDark)
	elseif line == "train" then
		-- tracks along the back with a train running on them
		for _, rx in { -1, 1 } do
			F.base(0, FL, zb + rx * 0.9, 16, 0.3, 0.3, C.grey, { name = "Rail", collide = false })
		end
		for i = -7, 7 do
			F.base(i * 1.05, FL, zb, 0.6, 0.15, 2.6, C.woodDark, { name = "Sleeper", collide = false })
		end
		Toys.train(F, -3.8, FL + 0.3, zb, C.red)
		Toys.carriage(F, 2.2, FL + 0.3, zb, C.gold)
		Toys.carriage(F, 7.4, FL + 0.3, zb, C.blue)
		-- depot: little station house behind
		F.base(0, FL, -11.8, 12, 5.5, 4.4, spec.color, { name = "DepotWall" })
		F.base(0, FL + 5.5, -11.8, 13, 0.8, 5.2, C.red, { name = "DepotRoof" })
		F.base(0, FL + 6.3, -11.8, 10, 0.8, 4, C.redDark, { name = "DepotRoof" })
		F.base(0, FL + 7.1, -11.8, 7, 0.8, 3, C.red, { name = "DepotRoof" })
		F.base(0, FL + 7.9, -11.8, 4, 0.5, 2.4, C.snow, { name = "DepotSnow", collide = false })
		F.base(0, FL, -9.55, 3, 4, 0.3, C.woodDark, { name = "DepotDoor", collide = false })
		for _, wx in { -4, 4 } do
			F.base(wx, FL + 2, -9.55, 2.2, 2.2, 0.3, C.ice, { name = "DepotWindow", collide = false })
		end
		F.base(5, FL + 8, -11.8, 1.4, 1.8, 1.4, C.dark, { name = "DepotChimney" })
	elseif line == "console" then
		conveyor(F, zb, spec.color)
		Toys.console(F, -4.6, belt, zb, C.white)
		Toys.console(F, 0.8, belt, zb, C.dark)
		Toys.console(F, 5.0, belt, zb, C.white)
		-- TV wall: three screens on a rack
		F.base(0, FL, -12.6, 14, 2.2, 2.4, C.darkGrey, { name = "TVRack" })
		for i, tx in { -4.6, 0, 4.6 } do
			Toys.tv(F, tx, FL + 2.8, -12.6, 3.4, 2.6, ({ C.iceDeep, C.pineLight, C.candyPink })[i])
		end
		-- arcade cabinets at the sides
		for _, ax in { -7.4, 7.4 } do
			F.base(ax, FL, -11, 2.6, 6, 2.4, C.purple, { name = "Arcade" })
			F.base(ax, FL + 3.5, -9.75, 1.8, 1.4, 0.3, C.iceDeep, { name = "ArcadeScreen", neon = true, collide = false })
			F.base(ax, FL + 2.4, -9.7, 2.0, 0.5, 0.8, C.dark, { name = "ArcadeDeck", collide = false })
			F.base(ax, FL + 6, -11, 3, 0.8, 2.8, C.yellow, { name = "ArcadeTop", collide = false })
		end
	elseif line == "rocket" then
		-- belt carries small rockets, two big rockets stand behind on a launch deck
		conveyor(F, zb, spec.color)
		Toys.rocket(F, -3, belt, zb, 3, C.red)
		Toys.rocket(F, 3, belt, zb, 3, C.blue)
		F.base(0, FL, -12, 16, 0.8, 5.6, C.darkGrey, { name = "LaunchDeck" })
		F.base(0, FL + 0.8, -9.3, 16, 0.2, 0.3, C.yellow, { name = "DeckStripe", collide = false })
		Toys.rocket(F, -5, FL + 0.8, -12.4, 11, C.red)
		Toys.rocket(F, 5, FL + 0.8, -12.4, 8, C.orange)
		-- scaffold tower between them
		for _, gx in { -0.8, 0.8 } do
			F.base(gx, FL + 0.8, -12.4, 0.5, 11, 0.5, C.yellow, { name = "Gantry", collide = false })
		end
		for k = 1, 5 do
			F.base(0, FL + 0.8 + k * 2, -12.4, 2.1, 0.4, 0.5, C.yellow, { name = "GantryRung", collide = false })
		end
	elseif line == "globe" then
		conveyor(F, zb, spec.color)
		Toys.snowGlobe(F, -5, belt, zb, 0.6)
		Toys.snowGlobe(F, 0, belt, zb, 0.6)
		Toys.snowGlobe(F, 5, belt, zb, 0.6)
		-- big display pedestal with one huge globe
		F.base(0, FL, -12, 8, 2.4, 6, C.woodDark, { name = "Pedestal" })
		F.base(0, FL + 2.4, -12, 9, 0.6, 7, C.gold, { name = "PedestalTop" })
		Toys.snowGlobe(F, 0, FL + 3.0, -12, 1.7)
		for _, fx in { { -6, -10 }, { 6, -13 }, { -7.2, -13.4 }, { 7.2, -10.5 } } do
			F.base(fx[1], FL, fx[2], 1.2, 2.4 + (fx[1] > 0 and 1 or 0), 1.2, C.white, { name = "FlakeStack", collide = false })
		end
	end
end

local function toyStations(root)
	local m = container("Model", "ToyLines", root)
	for i, spec in LINES do
		local sx = STATION_X[i]
		local sm = container("Model", "ToyLine_" .. spec.line, m)
		local F = Util.frame(sm, CFrame.new(sx, 0, STATION_Z))
		-- platform: outer base + coloured inlay; keep the top perfectly flat for elves
		F.slab(-8, FL, -6, 8, FL + 0.5, 6, spec.color, { name = "StationBase", studs = true })
		F.slab(-7, FL + 0.5, -5, 7, FL + 0.6, 5, Util.mix(spec.color, C.white, 0.25), { name = "StationInlay" })
		F.slab(-7.6, FL + 0.5, 5.2, 7.6, FL + 0.6, 6, spec.trim, { name = "StationEdge", collide = false })
		local st = Util.part(sm, "ToyStation_" .. spec.line, Vector3.new(14, 1, 10), CFrame.new(sx, FL + 0.6 - 0.5, STATION_Z), spec.color, {
			trans = 1,
			collide = false,
			tags = { "ToyStation" },
			attrs = { Line = spec.line },
		})
		stationTheme(F, spec, FL)
		-- wall sign (text faces south)
		local sign = Util.box(sm, sx, 14.2, -79.6, 14, 3.4, 0.8, spec.color, { name = "Sign_" .. spec.line })
		Props.textGui(sign, Enum.NormalId.Back, spec.label, C.white, Util.shade(spec.color, 0.35), 50)
		Util.box(sm, sx, 12.2, -79.5, 14.8, 0.6, 1.0, spec.trim, { name = "SignTrim", collide = false })
		Util.box(sm, sx, 16.2, -79.5, 14.8, 0.6, 1.0, spec.trim, { name = "SignTrim", collide = false })
		Util.box(sm, sx - 7.1, 14.2, -79.5, 0.6, 4.4, 1.0, spec.trim, { name = "SignTrim", collide = false })
		Util.box(sm, sx + 7.1, 14.2, -79.5, 0.6, 4.4, 1.0, spec.trim, { name = "SignTrim", collide = false })
	end
	return m
end

-- ---------------------------------------------------------------------------------------------
local function toyBox(F, x, y, z, w, h, d, color, ribbon)
	F.base(x, y, z, w, h, d, color, { name = "ToyBox", collide = false })
	F.base(x, y, z, 0.5, h + 0.1, d + 0.1, ribbon, { name = "Ribbon", collide = false })
end

local function interiorDecor(root)
	local m = container("Model", "HallDecor", root)
	local r = Util.rng(77)

	-- wreaths on the back wall between the toy line signs
	local wf = Util.frame(m, CFrame.new(0, 0, -79.55))
	for _, x in { -55, -33, -11, 11, 33, 55 } do
		Toys.wreath(wf, x, 13, 0, 1)
	end
	-- west wall: stone fireplace + Santa's armchair
	local fx = -60
	local FF = Util.frame(m, Util.yaw(fx, 0, -30, 90))
	FF.slab(-5, FL, 0, 5, 9, 2.2, C.rock, { name = "Hearth" })
	FF.slab(-3.2, FL, 2.2, 3.2, 5.4, 2.4, C.black, { name = "FireOpening", collide = false })
	FF.slab(-2.4, FL, 2.4, 2.4, 1.4, 2.8, C.orange, { name = "Fire", neon = true, collide = false })
	FF.slab(-1.2, FL + 1.4, 2.4, 1.2, 2.6, 2.8, C.yellow, { name = "Fire", neon = true, collide = false })
	FF.slab(-5.8, 9, -0.4, 5.8, 10, 3.2, C.woodDark, { name = "Mantel" })
	for k, sx in { -3.5, -1.2, 1.2, 3.5 } do
		FF.base(sx, 7.9 + 2.2, 1.5, 1.2, 2.4, 0.8, ({ C.red, C.green, C.white, C.red })[k], { name = "Stocking", collide = false })
	end
	FF.slab(-4.2, 10, 0.4, 4.2, 14, 1.2, C.rockDark, { name = "Chimney" })
	-- armchair facing east (+X) beside the fireplace
	local AF = Util.frame(m, Util.yaw(-50, 0, -38, -90))
	AF.base(0, FL, 0, 7, 2.2, 5, C.red, { name = "ChairSeat" })
	AF.base(0, FL + 2.2, -2, 7, 5.2, 1.4, C.redDark, { name = "ChairBack" })
	AF.base(-3.6, FL, 0, 1.6, 4, 5, C.redDark, { name = "ChairArm" })
	AF.base(3.6, FL, 0, 1.6, 4, 5, C.redDark, { name = "ChairArm" })
	AF.base(0, FL + 2.2, 0.4, 4.6, 0.6, 3.2, C.cream, { name = "ChairCushion" })
	AF.base(0, FL + 7.4, -2, 5, 0.6, 1.4, C.gold, { name = "ChairCrest" })
	Util.base(m, -52, FL, -31, 3, 1, 3, C.woodDark, { name = "Footstool" })

	-- east wall: toy shelving unit with colourful boxes + teddies
	local SF = Util.frame(m, Util.yaw(60, 0, -30, -90))
	for k = 0, 2 do
		SF.slab(-11, FL + 0.5 + k * 4.4, 0, 11, FL + 1.1 + k * 4.4, 3, C.woodDark, { name = "Shelf" })
	end
	for _, sx in { -11, -3, 3, 11 } do
		SF.slab(sx - 0.4, FL, 0, sx + 0.4, FL + 13.5, 3, C.woodDark, { name = "ShelfPost" })
	end
	for k = 0, 2 do
		local yb = FL + 1.1 + k * 4.4
		local x = -9.4
		while x < 9.4 do
			local pick = r.int(1, 5)
			if pick == 1 then
				Toys.teddy(SF, x + 1, yb, 1.5, 0.55, r.pick({ C.woodLight, C.candyPink, C.gold }))
				x += 3
			elseif pick == 2 then
				Toys.rocket(SF, x + 1, yb, 1.5, 3.2, r.pick({ C.red, C.blue, C.orange }))
				x += 3
			elseif pick == 3 then
				toyBox(SF, x + 1, yb, 1.5, 2, 2, 2, r.pick({ C.green, C.purple, C.orange }), C.white)
				x += 3
			elseif pick == 4 then
				Toys.snowGlobe(SF, x + 1.2, yb, 1.5, 0.5)
				x += 3
			else
				Toys.console(SF, x + 1.2, yb, 1.5, r.pick({ C.white, C.dark }))
				x += 4.4
			end
		end
	end
	-- wrapping corner: table with ribbon rolls and presents
	Util.base(m, 55.5, FL, -72, 8, 3.5, 4, C.woodLight, { name = "WrapTable" })
	Util.base(m, 55.5, FL + 3.5, -72, 8.6, 0.4, 4.6, C.cream, { name = "WrapTableTop", collide = false })
	for k, col in { C.red, C.green, C.blue } do
		Util.base(m, 53 + k * 2.4, FL + 3.9, -72, 1.4, 1.6, 1.4, col, { name = "RibbonRoll", collide = false })
	end
	Props.presentPile(m, 56, -62, 2.5, 6, r, FL)
	Props.presentPile(m, -56, -74, 2, 5, r, FL)
	Props.presentPile(m, -56, -62, 2, 5, r, FL)
	Props.presentPile(m, 52, -50, 2, 5, r, FL)

	-- hanging lanterns with chains + string lights between beams
	for _, p in { { -30, -26 }, { 30, -26 }, { -30, -50 }, { 30, -50 }, { 0, -40 }, { 0, -22 } } do
		Util.base(m, p[1], H - 4.4, p[2], 0.4, 4.4, 0.4, C.dark, { name = "Chain", collide = false })
		Props.lantern(m, p[1], H - 7.4, p[2], true)
	end
	for _, z in { -26, -46, -62 } do
		for x0 = -60, 40, 20 do
			Props.stringLights(m, Vector3.new(x0, H - 1.8, z), Vector3.new(x0 + 20, H - 1.8, z), 2.4, 6.7, math.floor(x0 / 20) + z)
		end
	end

	-- indoor Christmas trees flanking the main entrance, inside the hall
	local function indoorTree(x, z, s)
		local tf = Util.frame(m, CFrame.new(x, FL, z))
		tf.base(0, 0, 0, 3, 3, 3, C.woodDark, { name = "Pot" })
		local w, y = 9 * s, 3
		for k = 1, 4 do
			tf.base(0, y, 0, w, 2.6, w, k % 2 == 0 and C.pineMid or C.pine, { name = "Tier", collide = false })
			tf.base(0, y + 2.6, 0, w - 1, 0.4, w - 1, C.snow, { name = "Snow", collide = false })
			for _, o in { { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } } do
				tf.base(o[1] * (w / 2 - 0.6), y + 1, o[2] * (w / 2 - 0.6), 0.9, 0.9, 0.9, ({ C.red, C.gold, C.blue, C.candyPink })[(k + o[1] + o[2] + 4) % 4 + 1], { name = "Ornament", collide = false })
			end
			y += 3
			w -= 2
		end
		tf.base(0, y, 0, 2, 2.4, 2, C.pine, { name = "Tip", collide = false })
		tf.base(0, y + 2.4, 0, 1.6, 1.6, 1.6, C.gold, { name = "Star", neon = true, collide = false })
	end
	indoorTree(-24, -24.5, 1)
	indoorTree(24, -24.5, 1)
	return m
end

function WorkHall.build(parent)
	local m = container("Model", "WorkHall", parent)
	buildShell(m)
	buildRoof(m)
	buildTower(m)
	benchRows(m)
	toyStations(m)
	interiorDecor(m)
	return m
end

return WorkHall
