--!nonstrict
-- Ground, rock rim, mountain ring and paving. Everything is plain Parts (Lune cannot write terrain voxels).
local Util = require("./Util")
local Props = require("./Props")
local Layout = require("./Layout")

local C = Util.C
local container = Util.container

local Terrain = {}
local HALF = Layout.HALF

function Terrain.ground(parent)
	local m = container("Model", "Ground", parent)
	-- play area: studded snow plastic; beyond the rim: one big smooth slab so the horizon is never void
	Util.slab(m, -HALF - 20, -4, -HALF - 20, HALF + 20, 0, HALF + 20, Util.hex("#E6F1FB"), { name = "PlayGround", studs = true })
	Util.slab(m, -700, -6, -700, 700, -0.2, 700, Util.hex("#DCEBF8"), { name = "FarGround", collide = false })
	return m
end

-- Solid rock rim around the play area (9 studs tall at the inner edge) so nobody can walk or jump out.
function Terrain.rim(parent)
	local m = container("Model", "Rim", parent)
	local r = Util.rng(5)
	local W = 34
	local function wall(x0, z0, x1, z1)
		Util.slab(m, x0, 0, z0, x1, 8.4, z1, C.rock, { name = "RimBase" })
		Util.slab(m, x0, 8.4, z0, x1, 9.4, z1, C.snow, { name = "RimSnow", studs = true })
	end
	wall(-HALF - W, -HALF - W, HALF + W, -HALF) -- north
	wall(-HALF - W, HALF, HALF + W, HALF + W) -- south
	wall(-HALF - W, -HALF, -HALF, HALF) -- west
	wall(HALF, -HALF, HALF + W, HALF) -- east
	-- rock blocks along the inner edge give the wall some rhythm
	local function lumps(ax, az, dx, dz, len, nx, nz)
		local t = 0
		while t < len do
			local w = r.range(10, 22)
			local h = r.range(4, 9)
			local d = r.range(3, 6)
			local px, pz = ax + dx * (t + w / 2), az + dz * (t + w / 2)
			local col = r.pick({ C.rock, C.rockDark, C.rockLight })
			local sx, sz = math.abs(dx) * w + math.abs(nx) * d, math.abs(dz) * w + math.abs(nz) * d
			Util.base(m, px + nx * d / 2, 9.4, pz + nz * d / 2, sx, h, sz, col, { name = "RimBlock" })
			Util.base(m, px + nx * d / 2, 9.4 + h, pz + nz * d / 2, sx - 0.6, 0.5, sz - 0.6, C.snow, { name = "RimBlockSnow", studs = true, collide = false })
			t += w + r.range(0, 8)
		end
	end
	lumps(-HALF, -HALF - 10, 1, 0, 2 * HALF, 0, -1)
	lumps(-HALF, HALF + 10, 1, 0, 2 * HALF, 0, 1)
	lumps(-HALF - 10, -HALF, 0, 1, 2 * HALF, -1, 0)
	lumps(HALF + 10, -HALF, 0, 1, 2 * HALF, 1, 0)
	return m
end

function Terrain.mountains(parent)
	local m = container("Model", "Mountains", parent)
	local r = Util.rng(1225)
	-- near ring: solid peaks sitting on the rim, with the tallest at the north behind the workshop
	local function ring(dist0, dist1, hmin, hmax, wmin, wmax, step, solid, stepH)
		for side = 1, 4 do
			local t = -HALF - 40
			while t < HALF + 40 do
				local dist = r.range(dist0, dist1)
				local h = r.range(hmin, hmax)
				if side == 1 then
					h *= 1.25 -- north: biggest backdrop
				end
				local w, d = r.range(wmin, wmax), r.range(wmin, wmax)
				local x, z
				if side == 1 then
					x, z = t, -dist
				elseif side == 2 then
					x, z = t, dist
				elseif side == 3 then
					x, z = -dist, t
				else
					x, z = dist, t
				end
				Props.mountain(m, x, z, w, d, h, r, solid, stepH)
				-- shoulder peaks break the symmetric pyramid silhouette
				if hmax < 140 then
					for _ = 1, r.int(1, 2) do
						local off = r.range(0.35, 0.55) * (side <= 2 and w or d) * (r.chance(0.5) and 1 or -1)
						local sx, sz = x, z
						if side <= 2 then
							sx += off
						else
							sz += off
						end
						Props.mountain(m, sx, sz, w * 0.55, d * 0.55, h * r.range(0.4, 0.65), r, solid, stepH)
					end
				end
				t += r.range(step * 0.6, step)
			end
		end
	end
	ring(168, 190, 34, 78, 46, 76, 70, true, 9)
	ring(215, 250, 70, 130, 80, 130, 120, false, 14)
	ring(300, 360, 110, 190, 120, 190, 140, false, 20)
	return m
end

-- Paving: alternating tile bands along the path's long axis + darker edge strips.
function Terrain.path(parent, x0, z0, x1, z1, top, along: string?, tile: number?)
	local m = container("Model", "Path", parent)
	x0, x1 = math.min(x0, x1), math.max(x0, x1)
	z0, z1 = math.min(z0, z1), math.max(z1, z0)
	tile = tile or 6
	along = along or ((z1 - z0) >= (x1 - x0) and "z" or "x")
	local i = 0
	if along == "z" then
		local z = z0
		while z < z1 do
			local zn = math.min(z + tile, z1)
			Util.slab(m, x0, 0, z, x1, top, zn, i % 2 == 0 and C.pathA or C.pathB, { name = "Pave" })
			z = zn
			i += 1
		end
		Util.slab(m, x0, 0, z0, x0 + 1, top + 0.1, z1, C.pathEdge, { name = "PathEdge", collide = false })
		Util.slab(m, x1 - 1, 0, z0, x1, top + 0.1, z1, C.pathEdge, { name = "PathEdge", collide = false })
	else
		local x = x0
		while x < x1 do
			local xn = math.min(x + tile, x1)
			Util.slab(m, x, 0, z0, xn, top, z1, i % 2 == 0 and C.pathA or C.pathB, { name = "Pave" })
			x = xn
			i += 1
		end
		Util.slab(m, x0, 0, z0, x1, top + 0.1, z0 + 1, C.pathEdge, { name = "PathEdge", collide = false })
		Util.slab(m, x0, 0, z1 - 1, x1, top + 0.1, z1, C.pathEdge, { name = "PathEdge", collide = false })
	end
	return m
end

return Terrain
