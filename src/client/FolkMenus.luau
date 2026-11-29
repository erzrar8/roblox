-- Folk Stud UI menus, built at runtime into PlayerGui (Rojo has no Edit-mode StarterGui build step).
-- Content is the kit's sample config: swap FolkStudConfig for the game's own data. Every window starts closed.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local M = require(Shared:WaitForChild("FolkStudUI"))
local Config = require(Shared:WaitForChild("FolkStudConfig"))

local FolkMenus = {}

function FolkMenus.start()
	local pg = Players.LocalPlayer:WaitForChild("PlayerGui")

	local screens = {
		FolkShop = M.shop(pg, Config.shop(M)),
		FolkQuests = M.quests(pg, Config.quests(M)),
		FolkRebirth = M.rebirth(pg, Config.rebirth()),
		FolkBackpack = M.backpack(pg, Config.backpack(M)),
		FolkIndex = M.index(pg, Config.index(M)),
		FolkSettings = M.settings(pg, Config.settings(M)),
	}
	for _, gui in screens do
		gui.Enabled = false
	end
	local hud = M.hud(pg, Config.hud(M))

	-- Handlers are template stubs: the server must check and grant everything.
	M.live(screens.FolkShop, { buy = function(offer) end, gift = function(offer) end })
	M.live(screens.FolkQuests, {
		go = function(id)
			M.show(screens.FolkQuests, false)
		end,
		claim = function(id)
			M.setQuest(screens.FolkQuests, id, nil, nil, "done")
		end,
	})
	M.live(screens.FolkRebirth, { rebirth = function() end, skip = function() end, gift = function() end })
	M.live(screens.FolkBackpack, {
		pick = function(id)
			M.selectItem(screens.FolkBackpack, id)
		end,
		use = function(id)
			M.equipItem(screens.FolkBackpack, id)
		end,
	})
	M.live(screens.FolkIndex, {
		pick = function(id)
			M.selectItem(screens.FolkIndex, id)
		end,
		claim = function() end,
	})
	M.settingsLive(screens.FolkSettings, { change = function(id, value) end, press = function(id) end })
	M.hudLive(hud, screens)
end

return FolkMenus
