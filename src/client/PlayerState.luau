--!strict
-- The local player's numbers, read from the attributes the server publishes (see server/GameService).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))

local player = Players.LocalPlayer
local PlayerState = {}

local function num(name: string): number
	local v = player:GetAttribute(name)
	return if type(v) == "number" then v else 0
end
PlayerState.num = num

function PlayerState.get(): GameConfig.State
	local lines, upgrades = {}, {}
	for _, line in GameConfig.lines do
		lines[line.id] = num("Line_" .. line.id)
	end
	for _, upgrade in GameConfig.upgrades do
		upgrades[upgrade.id] = num("Up_" .. upgrade.id)
	end
	return { coins = num("Coins"), gifts = num("Gifts"), rebirths = num("Rebirths"), lines = lines, upgrades = upgrades }
end

-- Calls fn whenever any game attribute changes, at most once per frame.
function PlayerState.onChange(fn: () -> ())
	local queued = false
	player.AttributeChanged:Connect(function()
		if queued then
			return
		end
		queued = true
		task.defer(function()
			queued = false
			fn()
		end)
	end)
end

function PlayerState.waitLoaded()
	while not player:GetAttribute("Loaded") do
		player:GetAttributeChangedSignal("Loaded"):Wait()
	end
end

return PlayerState
