-- Balance check: a bot clicks 5/s, delivers when the sack is full, and buys the cheapest useful thing.
-- Run from the repo root: lune run tools/sim-balance.luau
local fs = require("@lune/fs")
local luau = require("@lune/luau")

local function load(path: string, env: { [string]: any })
	local src = fs.readFile(path)
	src = string.gsub(src, "local Format = require%(script%.Parent%.Format%)", "local Format = ...")
	return luau.load(src, { debugName = path })(env)
end
local Format = load("src/shared/Format.luau", {})
local C = load("src/shared/GameConfig.luau", Format)

local state = { coins = 0, gifts = 0, rebirths = 0, lines = {}, upgrades = {} }
local t, dt, sinceAuto = 0, 1, 0
local report = { 60, 300, 600, 1200, 1800, 2700, 3600, 5400, 7200 }
local nextReport = 1
while t < 4 * 3600 do
	t += dt
	local cap = C.capacity(state)
	state.gifts = math.min(cap, state.gifts + (C.giftRate(state) + 5 * C.clickPower(state)) * dt)
	local interval = C.upgradeValue(state, "reindeer")
	sinceAuto += dt
	if state.gifts >= cap or (interval > 0 and sinceAuto >= interval) then
		sinceAuto = 0
		state.coins += math.floor(state.gifts) * C.giftValue(state)
		state.gifts = 0
	end
	-- buy the cheapest affordable thing (lines and upgrades)
	while true do
		local bestCost, buy = math.huge, nil
		for _, line in C.lines do
			local cost = C.lineCost(line.id, state.lines[line.id] or 0)
			if cost < bestCost then
				bestCost, buy = cost, function()
					state.lines[line.id] = (state.lines[line.id] or 0) + 1
				end
			end
		end
		for _, up in C.upgrades do
			local level = state.upgrades[up.id] or 0
			local cost = C.upgradeCost(up.id, level)
			if level < up.maxLevel and cost < bestCost then
				bestCost, buy = cost, function()
					state.upgrades[up.id] = level + 1
				end
			end
		end
		if not buy or state.coins < bestCost then
			break
		end
		state.coins -= bestCost
		buy()
	end
	if report[nextReport] and t >= report[nextReport] then
		local lines = {}
		for _, line in C.lines do
			table.insert(lines, line.id .. "=" .. (state.lines[line.id] or 0))
		end
		local ups = {}
		for _, up in C.upgrades do
			table.insert(ups, up.id .. "=" .. (state.upgrades[up.id] or 0))
		end
		print(string.format("%5ds coins=%s rate=%s/s cap=%s | %s | %s", t, Format.short(state.coins), Format.rate(C.giftRate(state)), Format.short(C.capacity(state)), table.concat(lines, " "), table.concat(ups, " ")))
		nextReport += 1
	end
	if state.coins >= C.rebirthCost(0) then
		print(string.format("first rebirth affordable at %.1f min", t / 60))
		break
	end
end
