--!nonstrict
-- Shared helpers for the Workshop map build: palette, anchored-part factory, local-frame builder, seeded RNG.
local roblox = require("@lune/roblox")

local Instance = roblox.Instance
local Vector3 = roblox.Vector3
local CFrame = roblox.CFrame
local Color3 = roblox.Color3
local Enum = roblox.Enum

local Util = {}
Util.count = 0

local function hex(h: string)
	return Color3.fromHex(h)
end

-- Bright, saturated winter palette (kit "Snow" zone + festive accents).
Util.C = {
	snow = hex("#F4F9FF"),
	snowShade = hex("#DCEBF7"),
	snowBlue = hex("#C9E3F5"),
	ice = hex("#8FD3F4"),
	iceDeep = hex("#4FB0E8"),
	pathA = hex("#7DB7E0"),
	pathB = hex("#6AA6D4"),
	pathEdge = hex("#4C86BA"),
	red = hex("#D62F2F"),
	redDark = hex("#A51F26"),
	white = hex("#FFFFFF"),
	cream = hex("#F8E9C6"),
	creamDark = hex("#E7D19E"),
	gold = hex("#FFC21A"),
	goldDark = hex("#D9961A"),
	pine = hex("#1F7A3C"),
	pineMid = hex("#2A9150"),
	pineLight = hex("#3DB35C"),
	pineDark = hex("#17612F"),
	wood = hex("#8D5A2B"),
	woodDark = hex("#5C3A1E"),
	woodLight = hex("#C98B4A"),
	plank = hex("#D9A15E"),
	plankDark = hex("#C48C4C"),
	rock = hex("#6F7C8E"),
	rockDark = hex("#56616F"),
	rockLight = hex("#8E9BAD"),
	ginger = hex("#B8692A"),
	gingerDark = hex("#8E4A1C"),
	candyPink = hex("#FF6FA8"),
	blue = hex("#2E8BEF"),
	blueDark = hex("#1D5FB4"),
	purple = hex("#8A4FD6"),
	orange = hex("#FF8A1F"),
	green = hex("#35B04A"),
	teal = hex("#1FC2B5"),
	yellow = hex("#FFE04A"),
	dark = hex("#2B2F3A"),
	darkGrey = hex("#454B57"),
	grey = hex("#8C95A3"),
	glow = hex("#FFD866"),
	black = hex("#1A1C22"),
}

Util.hex = hex

function Util.shade(c, f: number)
	return Color3.new(math.clamp(c.R * f, 0, 1), math.clamp(c.G * f, 0, 1), math.clamp(c.B * f, 0, 1))
end

function Util.mix(a, b, t: number)
	return Color3.new(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t)
end

-- Park-Miller RNG, deterministic per seed.
function Util.rng(seed: number)
	local state = seed % 2147483647
	if state <= 0 then
		state += 2147483646
	end
	local r = {}
	function r.next()
		state = (state * 16807) % 2147483647
		return state / 2147483647
	end
	function r.range(a: number, b: number)
		return a + (b - a) * r.next()
	end
	function r.int(a: number, b: number)
		return a + math.floor(r.next() * (b - a + 1))
	end
	function r.chance(p: number)
		return r.next() < p
	end
	function r.pick(t)
		return t[r.int(1, #t)]
	end
	r.next() -- first draw is correlated with small seeds
	return r
end

function Util.container(className: string, name: string, parent)
	local inst = Instance.new(className)
	inst.Name = name
	if parent then
		inst.Parent = parent
	end
	return inst
end

-- opts: name, material, trans, collide, studs, neon, tags, attrs
function Util.part(parent, name: string?, size, cf, color, opts)
	opts = opts or {}
	local p = Instance.new("Part")
	p.Name = name or "Block"
	p.Anchored = true
	p.Size = size
	p.CFrame = cf
	p.Color = color
	if opts.neon then
		p.Material = Enum.Material.Neon
	elseif opts.material then
		p.Material = opts.material
	elseif opts.studs then
		p.Material = Enum.Material.Plastic
	else
		p.Material = Enum.Material.SmoothPlastic
	end
	p.TopSurface = opts.studs and Enum.SurfaceType.Studs or Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if opts.trans then
		p.Transparency = opts.trans
	end
	if opts.collide == false then
		p.CanCollide = false
	end
	if opts.noShadow then
		p.CastShadow = false
	end
	if opts.tags then
		for _, t in opts.tags do
			p:AddTag(t)
		end
	end
	if opts.attrs then
		for k, v in opts.attrs do
			p:SetAttribute(k, v)
		end
	end
	p.Parent = parent
	Util.count += 1
	return p
end

-- World-space helpers. `box` is centred, `slab` takes min/max corners, `base` sits on y.
function Util.box(parent, cx, cy, cz, sx, sy, sz, color, opts)
	return Util.part(parent, opts and opts.name, Vector3.new(sx, sy, sz), CFrame.new(cx, cy, cz), color, opts)
end

function Util.slab(parent, x0, y0, z0, x1, y1, z1, color, opts)
	return Util.box(parent, (x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2, x1 - x0, y1 - y0, z1 - z0, color, opts)
end

function Util.base(parent, cx, y, cz, sx, sy, sz, color, opts)
	return Util.box(parent, cx, y + sy / 2, cz, sx, sy, sz, color, opts)
end

-- Local frame builder: coordinates are relative to `origin` (a CFrame; use 90-degree yaws to stay voxel-aligned).
function Util.frame(parent, origin)
	local F = { origin = origin, parent = parent }
	function F.box(cx, cy, cz, sx, sy, sz, color, opts)
		return Util.part(F.parent, opts and opts.name, Vector3.new(sx, sy, sz), origin * CFrame.new(cx, cy, cz), color, opts)
	end
	function F.slab(x0, y0, z0, x1, y1, z1, color, opts)
		return F.box((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2, x1 - x0, y1 - y0, z1 - z0, color, opts)
	end
	function F.base(cx, y, cz, sx, sy, sz, color, opts)
		return F.box(cx, y + sy / 2, cz, sx, sy, sz, color, opts)
	end
	function F.point(x, y, z)
		return origin * Vector3.new(x, y, z)
	end
	return F
end

function Util.yaw(x: number, y: number, z: number, deg: number)
	return CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(deg), 0)
end

return Util
