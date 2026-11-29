--!strict
-- Countdown to Christmas Eve (24 December, 00:00 UTC). From the 24th to the end of the 26th it is "Christmas".
local Christmas = {}

local function eveOf(year: number): number
	return os.time({ year = year, month = 12, day = 24, hour = 0, min = 0, sec = 0 })
end

-- Returns seconds left until Christmas Eve, or nil while it is Christmas.
function Christmas.secondsLeft(now: number): number?
	-- os.time() with a table reads it as local time; servers and the formula below both use UTC, so correct the offset.
	local offset = os.time(os.date("!*t", 0) :: any) - 0
	local year = (os.date("!*t", now) :: any).year
	local eve = eveOf(year) - offset
	if now >= eve and now < eve + 3 * 86400 then
		return nil
	end
	if now >= eve + 3 * 86400 then
		eve = eveOf(year + 1) - offset
	end
	return eve - now
end

return Christmas
