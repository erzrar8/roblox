--!strict
local Format = {}

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx" }

-- 950 -> "950", 1234 -> "1.23K", 45600 -> "45.6K", 7890000 -> "7.89M". Rounds down, never up.
function Format.short(value: number): string
	local n = math.max(0, value)
	if n < 1000 then
		return tostring(math.floor(n))
	end
	local index = 1
	while n >= 1000 and index < #SUFFIXES do
		n /= 1000
		index += 1
	end
	local text
	if n >= 100 then
		text = tostring(math.floor(n))
	elseif n >= 10 then
		text = string.format("%.1f", math.floor(n * 10) / 10)
	else
		text = string.format("%.2f", math.floor(n * 100) / 100)
	end
	if string.find(text, ".", 1, true) then
		text = string.gsub(text, "%.?0+$", "")
	end
	return text .. SUFFIXES[index]
end

-- Like short, but keeps one decimal below 10 so small rates don't read as 0: 0.5 -> "0.5", 42 -> "42"
function Format.rate(value: number): string
	if value > 0 and value < 10 then
		local text = string.format("%.1f", math.floor(value * 10) / 10)
		return (string.gsub(text, "%.0$", ""))
	end
	return Format.short(value)
end

-- 3725 -> "1H 02M", 95 -> "1M 35S", 4 days -> "4D 03H"
function Format.duration(seconds: number): string
	local s = math.max(0, math.floor(seconds))
	local d, h, m = s // 86400, (s // 3600) % 24, (s // 60) % 60
	if d > 0 then
		return string.format("%dD %02dH", d, h)
	elseif h > 0 then
		return string.format("%dH %02dM", h, m)
	end
	return string.format("%dM %02dS", m, s % 60)
end

-- 1.25 -> "x1.25", 1.5 -> "x1.5", 2 -> "x2"
function Format.multiplier(value: number): string
	local text = string.format("%.2f", math.floor(value * 100 + 0.5) / 100)
	text = string.gsub(text, "%.?0+$", "")
	return "x" .. text
end

return Format
