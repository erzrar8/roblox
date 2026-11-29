--!nonstrict
-- Reusable low-poly voxel props: stepped pines, candy canes, lanterns, string lights, presents, snowmen, fences...
local roblox = require("@lune/roblox")
local Util = require("./Util")

local Instance = roblox.Instance
local Vector3 = roblox.Vector3
local CFrame = roblox.CFrame
local Color3 = roblox.Color3
local UDim2 = roblox.UDim2
local Enum = roblox.Enum

local C = Util.C
local container = Util.container

local Props = {}

local function round05(n: number)
	return math.floor(n * 2 + 0.5) / 2
end

-- Stepped pine: trunk + square tiers that shrink by 3 studs, each topped with a snow slab.
function Props.pine(parent, x: number, z: number, s: number, r, y0: number?)
	y0 = y0 or 0
	local m = container("Model", "Pine", parent)
	local f = Util.frame(m, CFrame.new(x, y0, z))
	local levels = s >= 1.1 and 4 or 3
	if r and s > 0.9 and r.chance(0.35) then
		levels += 1
	end
	local w0 = round05(4 + levels * 3 * s)
	local trunk = f.base(0, 0, 0, 2, 3, 2, C.woodDark)
	trunk.Name = "Trunk"
	local y = 2.5
	local green = r and r.pick({ C.pine, C.pineMid, C.pineDark }) or C.pine
	for k = 1, levels do
		local w = math.max(3, w0 - 3 * (k - 1) * s * 0.9)
		w = round05(w)
		local col = Util.shade(green, 0.92 + 0.08 * (k % 2))
		f.base(0, y, 0, w, 2.5, w, col, { collide = false, name = "Tier" })
		f.base(0, y + 2.5, 0, round05(w - 1), 0.5, round05(w - 1), C.snow, { collide = false, name = "Snow", studs = true })
		y += 3
	end
	f.base(0, y - 0.5, 0, 2, 2.5, 2, Util.shade(green, 1.1), { collide = false, name = "Tip" })
	f.base(0, y + 2, 0, 1.5, 0.5, 1.5, C.snow, { collide = false, name = "Snow" })
	return m
end

-- Candy cane (striped shaft + hook toward local +X).
function Props.candyCane(parent, x: number, z: number, h: number, deg: number?)
	local m = container("Model", "CandyCane", parent)
	local f = Util.frame(m, Util.yaw(x, 0, z, deg or 0))
	local segs = math.floor(h / 2)
	for i = 0, segs - 1 do
		f.base(0, i * 2, 0, 1.2, 2, 1.2, i % 2 == 0 and C.red or C.white, { name = "Shaft" })
	end
	local top = segs * 2
	f.base(0, top, 0, 1.2, 1.2, 1.2, C.white, { name = "Hook" })
	f.base(1.2, top, 0, 1.2, 1.2, 1.2, C.red, { name = "Hook" })
	f.base(2.4, top, 0, 1.2, 1.2, 1.2, C.white, { name = "Hook" })
	f.base(2.4, top - 2.4, 0, 1.2, 2.4, 1.2, C.red, { name = "Hook" })
	return m
end

-- Lantern: dark base plate, four corner posts, glowing core, cap and snow. Returns nothing; y is the bottom.
function Props.lantern(parent, x: number, y: number, z: number, light: boolean?)
	local m = container("Model", "Lantern", parent)
	local f = Util.frame(m, CFrame.new(x, y, z))
	f.base(0, 0, 0, 2.4, 0.4, 2.4, C.dark, { name = "Plate" })
	for _, dx in { -1, 1 } do
		for _, dz in { -1, 1 } do
			f.base(dx * 1.0, 0.4, dz * 1.0, 0.4, 1.8, 0.4, C.dark, { name = "Frame", collide = false })
		end
	end
	local core = f.base(0, 0.5, 0, 1.6, 1.6, 1.6, C.glow, { neon = true, name = "Glow", collide = false })
	f.base(0, 2.2, 0, 2.8, 0.4, 2.8, C.dark, { name = "Cap", collide = false })
	f.base(0, 2.6, 0, 1.4, 0.6, 1.4, C.dark, { name = "Peak", collide = false })
	f.base(0, 2.6, 0, 2.2, 0.3, 2.2, C.snow, { name = "Snow", collide = false })
	if light then
		local pl = Instance.new("PointLight")
		pl.Color = Color3.fromHex("#FFC866")
		pl.Range = 22
		pl.Brightness = 1.2
		pl.Parent = core
	end
	return m
end

-- Lamp post with arm and a hanging lantern. deg rotates the arm direction (0 = arm toward +X).
function Props.lampPost(parent, x: number, z: number, deg: number?, light: boolean?)
	local m = container("Model", "LampPost", parent)
	local f = Util.frame(m, Util.yaw(x, 0, z, deg or 0))
	f.base(0, 0, 0, 2.4, 0.8, 2.4, C.darkGrey, { name = "Foot" })
	f.base(0, 0.8, 0, 1.4, 0.6, 1.4, C.dark, { name = "Foot" })
	f.base(0, 1.4, 0, 0.9, 8.6, 0.9, C.dark, { name = "Post" })
	f.base(1.0, 9.4, 0, 3.0, 0.7, 0.7, C.dark, { name = "Arm" })
	f.base(1.8, 8.4, 0, 0.5, 1.0, 0.5, C.dark, { name = "Hook", collide = false })
	local p = f.point(2.5, 6.0, 0)
	Props.lantern(m, p.X, p.Y, p.Z, light)
	return m
end

-- Sagging string of lights between two world points: thin wire + socket + hanging bulb per spacing.
function Props.stringLights(parent, a, b, sag: number, spacing: number?, phase: number?)
	local m = container("Model", "StringLights", parent)
	local colors = { C.red, C.gold, C.green, C.blue, C.candyPink }
	local len = (b - a).Magnitude
	local n = math.max(2, math.ceil(len / (spacing or 3)))
	local pts = {}
	for i = 0, n do
		local t = i / n
		pts[i] = a:Lerp(b, t) - Vector3.new(0, sag * 4 * t * (1 - t), 0)
	end
	for i = 0, n - 1 do
		local p0, p1 = pts[i], pts[i + 1]
		local mid = (p0 + p1) / 2
		Util.part(m, "Wire", Vector3.new(0.3, 0.3, (p1 - p0).Magnitude + 0.1), CFrame.lookAt(mid, p1), C.dark, { collide = false, noShadow = true })
	end
	for i = 1, n - 1 do
		local p = pts[i]
		Util.box(m, p.X, p.Y - 0.3, p.Z, 0.5, 0.4, 0.5, C.dark, { name = "Socket", collide = false, noShadow = true })
		Util.box(m, p.X, p.Y - 1.0, p.Z, 0.8, 1.0, 0.8, colors[(i + (phase or 0)) % #colors + 1], { name = "Bulb", neon = true, collide = false, noShadow = true })
	end
	return m
end

-- Wrapped present: box, two ribbon bands, bow.
function Props.present(parent, x, y, z, w, h, d, color, ribbon, collide)
	local m = container("Model", "Present", parent)
	local f = Util.frame(m, CFrame.new(x, y, z))
	local c = collide ~= false
	f.base(0, 0, 0, w, h, d, color, { name = "Box", collide = c })
	f.base(0, 0, 0, 0.7, h + 0.1, d + 0.1, ribbon, { name = "Ribbon", collide = false })
	f.base(0, 0, 0, w + 0.1, h + 0.1, 0.7, ribbon, { name = "Ribbon", collide = false })
	f.base(-0.5, h + 0.1, 0, 0.9, 0.7, 0.9, ribbon, { name = "Bow", collide = false })
	f.base(0.5, h + 0.1, 0, 0.9, 0.7, 0.9, ribbon, { name = "Bow", collide = false })
	return m
end

local PRESENT_STYLES = {
	{ C.red, C.gold },
	{ C.blue, C.white },
	{ C.green, C.red },
	{ C.purple, C.yellow },
	{ C.orange, C.white },
	{ C.teal, C.red },
	{ C.candyPink, C.white },
	{ C.white, C.red },
}

function Props.presentPile(parent, cx: number, cz: number, radius: number, count: number, r, y0: number?)
	local m = container("Model", "PresentPile", parent)
	y0 = y0 or 0
	for i = 1, count do
		local st = r.pick(PRESENT_STYLES)
		local w, h, d = round05(r.range(2, 4)), round05(r.range(1.5, 3.5)), round05(r.range(2, 4))
		local a = r.range(0, math.pi * 2)
		local dist = r.range(0, radius)
		local px, pz = cx + math.cos(a) * dist, cz + math.sin(a) * dist
		Props.present(m, px, y0, pz, w, h, d, st[1], st[2])
		if r.chance(0.45) then
			local st2 = r.pick(PRESENT_STYLES)
			local w2, h2 = math.max(1.5, w - 1), round05(r.range(1.5, 2.5))
			Props.present(m, px + r.range(-0.4, 0.4), y0 + h, pz + r.range(-0.4, 0.4), w2, h2, math.max(1.5, d - 1), st2[1], st2[2], false)
		end
	end
	return m
end

function Props.snowman(parent, x: number, z: number, deg: number?, s: number?)
	s = s or 1
	local m = container("Model", "Snowman", parent)
	local f = Util.frame(m, Util.yaw(x, 0, z, deg or 0))
	f.base(0, 0, 0, 4.5 * s, 3.5 * s, 4.5 * s, C.white, { name = "Body", studs = true })
	f.base(0, 3.5 * s, 0, 3.5 * s, 3 * s, 3.5 * s, C.white, { name = "Body" })
	local hy = 6.5 * s
	f.base(0, hy, 0, 2.5 * s, 2.5 * s, 2.5 * s, C.white, { name = "Head" })
	local fz = 1.25 * s
	f.base(-0.6 * s, hy + 1.5 * s, fz + 0.05, 0.4, 0.4, 0.3, C.black, { name = "Eye", collide = false })
	f.base(0.6 * s, hy + 1.5 * s, fz + 0.05, 0.4, 0.4, 0.3, C.black, { name = "Eye", collide = false })
	f.base(0, hy + 0.8 * s, fz + 0.7, 0.5, 0.5, 1.4, C.orange, { name = "Carrot", collide = false })
	f.base(0, hy + 2.5 * s, 0, 3.2 * s, 0.4, 3.2 * s, C.dark, { name = "HatBrim", collide = false })
	f.base(0, hy + 2.9 * s, 0, 1.9 * s, 1.8 * s, 1.9 * s, C.dark, { name = "Hat", collide = false })
	f.base(0, hy + 2.9 * s, 0, 2.0 * s, 0.5, 2.0 * s, C.red, { name = "HatBand", collide = false })
	f.base(0, 6.0 * s, 0, 3.9 * s, 0.7, 3.9 * s, C.red, { name = "Scarf", collide = false })
	f.base(1.2 * s, 4.6 * s, 1.9 * s, 0.7, 1.6, 0.6, C.red, { name = "ScarfTail", collide = false })
	f.base(0, 4.8 * s, 1.8 * s, 0.4, 0.4, 0.3, C.black, { name = "Button", collide = false })
	f.base(0, 4.0 * s, 1.8 * s, 0.4, 0.4, 0.3, C.black, { name = "Button", collide = false })
	f.base(2.8 * s, 5.0 * s, 0, 3.0, 0.4, 0.4, C.wood, { name = "Arm", collide = false })
	f.base(-2.8 * s, 5.0 * s, 0, 3.0, 0.4, 0.4, C.wood, { name = "Arm", collide = false })
	return m
end

-- Straight candy-picket fence (axis aligned): posts every `step` studs, two rails.
function Props.fence(parent, x0, z0, x1, z1, h: number?, postColor, railColor, step: number?, name: string?)
	h = h or 4
	step = step or 4
	local m = container("Model", name or "Fence", parent)
	local len = math.max(math.abs(x1 - x0), math.abs(z1 - z0))
	local n = math.max(1, math.ceil(len / step))
	local alongX = math.abs(x1 - x0) >= math.abs(z1 - z0)
	for i = 0, n do
		local t = i / n
		local px, pz = x0 + (x1 - x0) * t, z0 + (z1 - z0) * t
		Util.base(m, px, 0, pz, 1.2, h, 1.2, postColor or C.red, { name = "Post" })
		Util.base(m, px, h, pz, 1.6, 0.4, 1.6, C.snow, { name = "PostSnow", collide = false })
	end
	local cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
	local sx, sz = alongX and len or 0.6, alongX and 0.6 or len
	Util.base(m, cx, h * 0.3, cz, sx, 0.6, sz, railColor or C.white, { name = "Rail", collide = false })
	Util.base(m, cx, h * 0.7, cz, sx, 0.6, sz, railColor or C.white, { name = "Rail", collide = false })
	return m
end

-- Flat-ish stepped snow drift (decor, keep off paths).
function Props.drift(parent, cx: number, cz: number, w: number, d: number, h: number)
	local m = container("Model", "Drift", parent)
	Util.base(m, cx, 0, cz, w, h * 0.5, d, C.snow, { studs = true, name = "DriftLow" })
	Util.base(m, cx, h * 0.5, cz, w * 0.66, h * 0.3, d * 0.66, C.snow, { studs = true, name = "DriftMid" })
	Util.base(m, cx, h * 0.8, cz, w * 0.33, h * 0.2, d * 0.33, C.snow, { studs = true, name = "DriftTop" })
	return m
end

-- Snowy rock outcrop made of offset boxes.
function Props.rockPile(parent, cx: number, cz: number, s: number, r)
	local m = container("Model", "Rocks", parent)
	local n = r.int(3, 5)
	for i = 1, n do
		local w, d = round05(r.range(3, 6) * s), round05(r.range(3, 6) * s)
		local h = round05(r.range(2, 5) * s)
		local px, pz = cx + r.range(-3, 3) * s, cz + r.range(-3, 3) * s
		local col = r.pick({ C.rock, C.rockDark, C.rockLight })
		Util.base(m, px, 0, pz, w, h, d, col, { name = "Rock" })
		Util.base(m, px, h, pz, w - 0.6, 0.5, d - 0.6, C.snow, { name = "Snow", studs = true, collide = false })
	end
	return m
end

-- Stepped voxel mountain: layers shrink toward the summit; rock below, grey-blue mid, snow above.
function Props.mountain(parent, cx: number, cz: number, wBase: number, dBase: number, height: number, r, solid: boolean?, stepH: number?)
	local m = container("Model", "Mountain", parent)
	local steps = math.max(4, math.ceil(height / (stepH or 6)))
	local sh = height / steps
	local ox, oz = 0, 0
	for i = 0, steps - 1 do
		local t = i / steps
		local shrink = 1 - t * 0.93
		local w, d = math.max(4, wBase * shrink), math.max(4, dBase * shrink)
		ox += r.range(-1.5, 1.5)
		oz += r.range(-1.5, 1.5)
		local col
		if t < 0.3 then
			col = r.chance(0.5) and C.rockDark or C.rock
		elseif t < 0.55 then
			col = r.chance(0.5) and C.rock or C.rockLight
		else
			col = C.snow
		end
		Util.base(m, cx + ox, i * sh, cz + oz, round05(w), sh + 0.05, round05(d), col, { name = "Layer", collide = solid == true, studs = t >= 0.55 })
		if solid and t < 0.55 and t > 0.1 and r.chance(0.5) then
			-- snow ledge on the layer top
			Util.base(m, cx + ox, i * sh + sh, cz + oz, round05(w) - 0.4, 0.4, round05(d) - 0.4, C.snow, { name = "Ledge", collide = false })
		end
	end
	return m
end

-- Text on a SurfaceGui (Face Back = local +Z side). Returns the TextLabel.
function Props.textGui(part, face, text: string, textColor, strokeColor, ppsStud: number?)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "SignGui"
	gui.Face = face or Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = ppsStud or 50
	gui.Parent = part
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.FontFace = roblox.Font.fromEnum(Enum.Font.FredokaOne)
	label.Text = text
	label.TextScaled = true
	label.TextColor3 = textColor or C.white
	label.TextStrokeTransparency = 0
	label.TextStrokeColor3 = strokeColor or Color3.fromRGB(20, 30, 60)
	label.Parent = gui
	return label
end

-- Wooden sign board standing on two posts, text on the +Z (south-facing) side.
function Props.signpost(parent, x: number, z: number, w: number, h: number, text: string, color, deg: number?, postH: number?)
	local m = container("Model", "Signpost", parent)
	local f = Util.frame(m, Util.yaw(x, 0, z, deg or 0))
	postH = postH or 4
	for _, dx in { -w / 2 + 0.8, w / 2 - 0.8 } do
		f.base(dx, 0, 0, 1, postH + h, 1, C.woodDark, { name = "Post" })
	end
	local board = f.base(0, postH, 0.7, w, h, 0.6, color or C.blueDark, { name = "Board" })
	f.base(0, postH + h, 0.7, w + 0.6, 0.4, 1.0, C.snow, { name = "SnowCap", collide = false })
	Props.textGui(board, Enum.NormalId.Back, text, C.white, nil, 50)
	return m
end

return Props
