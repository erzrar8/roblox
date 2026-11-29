--!strict
-- Image ids for the game's icons (from the FOLK Icon Pack, files in assets/icons/).
-- `asphalt sync` uploads them and writes Shared.AssetIds; until then the Folk kit placeholders are used.
local Folk = require(script.Parent.FolkStudUI) :: any

local ok, uploaded = pcall(function()
	local module = script.Parent:FindFirstChild("AssetIds")
	return if module then require(module) :: any else nil
end)
local ids: { [string]: any } = if ok and type(uploaded) == "table" then uploaded else {}
-- nested codegen puts files under their folder name
if type(ids.icons) == "table" then
	ids = ids.icons
end

local ART = Folk.ART
local PLACEHOLDER: { [string]: string } = {
	coin = ART.star,
	gift = ART.gift,
	rebirth = ART.rebirth,
	upgrades = ART.arrow,
	calendar = ART.star,
	trophy = ART.star,
	star = ART.star,
	hammer = ART.arrow,
	sack = ART.gift,
	wrap = ART.gift,
	cocoa = ART.star,
	reindeer = ART.arrow,
	teddy = ART.gift,
	train = ART.gift,
	console = ART.gift,
	rocket = ART.star,
	globe = ART.star,
}

local Icons = {}

function Icons.get(name: string): string
	local id = ids[name]
	if typeof(id) == "Content" then
		return (id :: any).Uri
	end
	return if type(id) == "string" and id ~= "" then id else PLACEHOLDER[name] or ART.star
end

return Icons
