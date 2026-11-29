--!nonstrict
-- Small chunky toy models used on shelves, benches and the toy lines. All take a Util.frame `F`
-- and a base position (x, y, z) in that frame; none collide.
local Util = require("./Util")
local C = Util.C

local Toys = {}
local N = { collide = false }

local function o(name: string, extra)
	local t = { collide = false, name = name }
	if extra then
		for k, v in extra do
			t[k] = v
		end
	end
	return t
end

function Toys.teddy(F, x: number, y: number, z: number, s: number?, color)
	s = s or 1
	color = color or C.woodLight
	local light = Util.mix(color, C.white, 0.45)
	F.base(x, y + 0.6 * s, z, 2.2 * s, 2.2 * s, 1.8 * s, color, o("TeddyBody"))
	F.base(x, y + 2.8 * s, z, 2 * s, 1.8 * s, 1.8 * s, color, o("TeddyHead"))
	F.base(x - 0.8 * s, y + 4.6 * s, z, 0.7 * s, 0.7 * s, 0.7 * s, color, o("TeddyEar"))
	F.base(x + 0.8 * s, y + 4.6 * s, z, 0.7 * s, 0.7 * s, 0.7 * s, color, o("TeddyEar"))
	F.base(x, y + 3.1 * s, z + 1.05 * s, 0.9 * s, 0.7 * s, 0.5 * s, light, o("TeddySnout"))
	F.base(x, y + 3.5 * s, z + 1.35 * s, 0.35 * s, 0.3 * s, 0.2 * s, C.black, o("TeddyNose"))
	F.base(x - 0.5 * s, y + 3.9 * s, z + 0.92 * s, 0.3 * s, 0.3 * s, 0.2, C.black, o("TeddyEye"))
	F.base(x + 0.5 * s, y + 3.9 * s, z + 0.92 * s, 0.3 * s, 0.3 * s, 0.2, C.black, o("TeddyEye"))
	F.base(x - 1.5 * s, y + 1.0 * s, z, 0.8 * s, 1.6 * s, 0.9 * s, color, o("TeddyArm"))
	F.base(x + 1.5 * s, y + 1.0 * s, z, 0.8 * s, 1.6 * s, 0.9 * s, color, o("TeddyArm"))
	F.base(x - 0.6 * s, y, z + 0.2 * s, 1 * s, 0.7 * s, 1.3 * s, light, o("TeddyFoot"))
	F.base(x + 0.6 * s, y, z + 0.2 * s, 1 * s, 0.7 * s, 1.3 * s, light, o("TeddyFoot"))
	F.base(x, y + 1.4 * s, z + 0.95 * s, 1.6 * s, 0.4 * s, 0.2, C.red, o("TeddyBow"))
end

function Toys.train(F, x: number, y: number, z: number, color)
	color = color or C.red
	F.base(x, y + 0.8, z, 6, 2, 2.4, color, o("TrainBody"))
	F.base(x + 1.8, y + 2.8, z, 2.4, 2.2, 2.4, C.blueDark, o("TrainCab"))
	F.base(x + 1.8, y + 5.0, z, 3, 0.5, 3, C.dark, o("TrainRoof"))
	F.base(x - 1.8, y + 2.8, z, 1.1, 1.6, 1.1, C.dark, o("TrainStack"))
	F.base(x - 1.8, y + 4.4, z, 1.6, 0.4, 1.6, C.gold, o("TrainStackCap"))
	F.base(x - 3.6, y + 0.3, z, 1, 1.2, 2.4, C.gold, o("TrainBumper"))
	for _, wx in { -2, 0, 2 } do
		for _, wz in { -1.4, 1.4 } do
			F.base(x + wx, y, z + wz, 1.4, 1.4, 0.5, C.black, o("TrainWheel"))
		end
	end
end

function Toys.carriage(F, x: number, y: number, z: number, color)
	F.base(x, y + 0.8, z, 5, 2.6, 2.4, color, o("Carriage"))
	F.base(x, y + 3.4, z, 5.4, 0.4, 2.8, C.dark, o("CarriageRoof"))
	for _, wx in { -1.6, 1.6 } do
		for _, wz in { -1.4, 1.4 } do
			F.base(x + wx, y, z + wz, 1.2, 1.2, 0.5, C.black, o("TrainWheel"))
		end
	end
end

function Toys.console(F, x: number, y: number, z: number, color)
	color = color or C.white
	F.base(x, y, z, 3.4, 0.8, 2.4, color, o("Console"))
	F.base(x, y + 0.8, z + 0.3, 2.4, 0.2, 1.2, C.dark, o("ConsoleSlot"))
	F.base(x - 1.3, y + 0.8, z - 0.6, 0.5, 0.3, 0.5, C.green, o("ConsoleLED", { neon = true }))
	F.base(x + 2.4, y, z + 0.2, 2.2, 0.6, 1.2, C.dark, o("Controller"))
	F.base(x + 2.0, y + 0.6, z + 0.2, 0.4, 0.2, 0.4, C.red, o("Button"))
	F.base(x + 2.8, y + 0.6, z + 0.2, 0.4, 0.2, 0.4, C.blue, o("Button"))
end

function Toys.tv(F, x: number, y: number, z: number, w: number, h: number, screen)
	F.base(x, y, z, w + 1, h + 1, 1.2, C.dark, o("TVFrame"))
	F.base(x, y + 0.5, z + 0.65, w, h, 0.2, screen or C.iceDeep, o("TVScreen", { neon = true }))
	F.base(x, y - 0.4, z, w * 0.5, 0.4, 1.8, C.darkGrey, o("TVStand"))
end

function Toys.rocket(F, x: number, y: number, z: number, h: number, color)
	color = color or C.red
	local w = 3.6
	F.base(x, y, z, w, h * 0.55, w, C.white, o("RocketBody"))
	F.base(x, y + h * 0.55, z, w - 0.8, h * 0.2, w - 0.8, C.white, o("RocketBody"))
	F.base(x, y + h * 0.75, z, w - 1.6, h * 0.12, w - 1.6, color, o("RocketNose"))
	F.base(x, y + h * 0.87, z, w - 2.6, h * 0.1, w - 2.6, color, o("RocketNose"))
	F.base(x, y + h * 0.97, z, 0.6, h * 0.08, 0.6, C.gold, o("RocketTip"))
	F.base(x, y + h * 0.25, z + w / 2 + 0.05, 1.4, 1.4, 0.3, C.ice, o("RocketWindow"))
	F.base(x, y + h * 0.08, z, w + 0.3, 0.8, w + 0.3, color, o("RocketBand"))
	for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
		F.base(x + d[1] * (w / 2 + 0.5), y, z + d[2] * (w / 2 + 0.5), d[1] == 0 and 0.6 or 1.0, h * 0.2, d[2] == 0 and 0.6 or 1.0, color, o("RocketFin"))
		F.base(x + d[1] * (w / 2 + 1.1), y, z + d[2] * (w / 2 + 1.1), d[1] == 0 and 0.6 or 0.6, h * 0.1, d[2] == 0 and 0.6 or 0.6, color, o("RocketFin"))
	end
end

function Toys.snowGlobe(F, x: number, y: number, z: number, s: number?)
	s = s or 1
	F.base(x, y, z, 4 * s, 1 * s, 4 * s, C.woodDark, o("GlobeBase"))
	F.base(x, y + 1 * s, z, 3.4 * s, 0.5 * s, 3.4 * s, C.gold, o("GlobeRing"))
	F.base(x, y + 1.5 * s, z, 3.6 * s, 1.4 * s, 3.6 * s, C.snowBlue, o("GlobeGlass", { trans = 0.35 }))
	F.base(x, y + 2.9 * s, z, 2.8 * s, 1.0 * s, 2.8 * s, C.snowBlue, o("GlobeGlass", { trans = 0.35 }))
	F.base(x, y + 3.9 * s, z, 1.6 * s, 0.6 * s, 1.6 * s, C.snowBlue, o("GlobeGlass", { trans = 0.35 }))
	F.base(x, y + 1.5 * s, z, 3.0 * s, 0.4 * s, 3.0 * s, C.white, o("GlobeSnow"))
	F.base(x, y + 1.9 * s, z, 0.5 * s, 0.8 * s, 0.5 * s, C.woodDark, o("GlobeTrunk"))
	F.base(x, y + 2.2 * s, z, 1.5 * s, 0.8 * s, 1.5 * s, C.pine, o("GlobePine"))
	F.base(x, y + 3.0 * s, z, 0.9 * s, 0.8 * s, 0.9 * s, C.pineMid, o("GlobePine"))
	F.base(x, y + 3.7 * s, z, 0.4 * s, 0.4 * s, 0.4 * s, C.gold, o("GlobeStar"))
end

-- Garland-like wreath (square, voxel) facing local +Z at position (x, yCenter, z).
function Toys.wreath(F, x: number, yc: number, z: number, s: number?)
	s = s or 1
	local w = 4 * s
	F.box(x, yc + w / 2 - 0.5 * s, z, w, s, s * 0.9, C.pine, o("Wreath"))
	F.box(x, yc - w / 2 + 0.5 * s, z, w, s, s * 0.9, C.pine, o("Wreath"))
	F.box(x - w / 2 + 0.5 * s, yc, z, s, w - 2 * s, s * 0.9, C.pineMid, o("Wreath"))
	F.box(x + w / 2 - 0.5 * s, yc, z, s, w - 2 * s, s * 0.9, C.pineMid, o("Wreath"))
	F.box(x, yc - w / 2 + 0.2, z + 0.5, 1.4 * s, 1.2 * s, 0.6, C.red, o("WreathBow"))
	F.box(x - w / 2 + 0.7 * s, yc + w / 2 - 0.6 * s, z + 0.5, 0.6 * s, 0.6 * s, 0.4, C.red, o("Berry"))
	F.box(x + w / 2 - 0.7 * s, yc + w / 2 - 0.6 * s, z + 0.5, 0.6 * s, 0.6 * s, 0.4, C.red, o("Berry"))
end

return Toys
