--!nonstrict
-- Shared layout facts: play-area size, key coordinates and keep-out rectangles used by the scatter.
local Layout = {}

Layout.HALF = 140 -- play area is [-140, 140] on both axes (rim wall starts here)
Layout.SPAWN = { x = 0, y = 0.5, z = 118 }

-- Keep-out rectangles {x0, z0, x1, z1} for random scatter (pines, rocks, drifts).
Layout.keepOut = {}

function Layout.reserve(x0: number, z0: number, x1: number, z1: number)
	table.insert(Layout.keepOut, { math.min(x0, x1), math.min(z0, z1), math.max(x0, x1), math.max(z0, z1) })
end

function Layout.blocked(x: number, z: number, radius: number): boolean
	for _, r in Layout.keepOut do
		if x > r[1] - radius and x < r[3] + radius and z > r[2] - radius and z < r[4] + radius then
			return true
		end
	end
	return false
end

return Layout
