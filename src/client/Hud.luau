--!strict
-- The always-on HUD: Christmas countdown, coins and gifts per second, the sack bar, MAKE TOYS and DELIVER,
-- floating numbers and server messages. The server decides everything; this only shows it.
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Folk = require(Shared:WaitForChild("FolkStudUI")) :: any
local Christmas = require(Shared:WaitForChild("Christmas"))
local Format = require(Shared:WaitForChild("Format"))
local GameConfig = require(Shared:WaitForChild("GameConfig"))
local Icons = require(Shared:WaitForChild("Icons"))
local PlayerState = require(script.Parent.PlayerState)

local COLORS = {
	good = Color3.fromHex("FFE600"),
	bad = Color3.fromHex("FF1F2A"),
	info = Color3.new(1, 1, 1),
	gift = Color3.fromHex("8CFF00"),
}

local HOLD_DELAY = 0.3 -- seconds before a held MAKE TOYS starts repeating
local HOLD_RATE = 8 -- toys per second while held (the server allows 12)

local Hud = {}

function Hud.start()
	-- the stock player list would cover the coin counter; the in-world board shows the ranking
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	end)
	local player = Players.LocalPlayer
	local pg = player:WaitForChild("PlayerGui")
	local remotes = ReplicatedStorage:WaitForChild("Remotes")
	local makeRemote = remotes:WaitForChild("Make") :: RemoteEvent
	local deliverRemote = remotes:WaitForChild("Deliver") :: RemoteFunction

	local hud = Folk.gameHud(pg, {
		coinIcon = Icons.get("coin"),
		giftIcon = Icons.get("gift"),
		calendarIcon = Icons.get("calendar"),
		makeIcon = Icons.get("hammer"),
		deliverIcon = Icons.get("coin"),
	})
	local overlay = Folk.overlay(pg)
	local top, money, actions = hud.top.Root.Stage, hud.money.Root.Stage, hud.actions.Root.Stage
	local makeButton, deliverButton = actions.Make :: any, actions.Deliver :: any

	local function floatAt(guiObject: GuiObject, text: string, color: Color3, size: number?)
		local p = guiObject.AbsolutePosition + guiObject.AbsoluteSize / 2
		local inset = game:GetService("GuiService"):GetGuiInset()
		Folk.float(overlay, text, p.X + inset.X + math.random(-40, 40), p.Y + inset.Y - 30, color, size)
	end

	-- numbers
	local shownCoins = 0
	local coinTween: Tween? = nil
	local counter = Instance.new("NumberValue")
	counter.Changed:Connect(function(v)
		money.Amount.Text = Format.short(v)
	end)
	local function refresh()
		local state = PlayerState.get()
		if state.coins ~= shownCoins then
			if coinTween then
				coinTween:Cancel()
			end
			counter.Value = shownCoins
			coinTween = TweenService:Create(counter, TweenInfo.new(0.4, Enum.EasingStyle.Quad), { Value = state.coins })
			;(coinTween :: Tween):Play()
			shownCoins = state.coins
		end
		money.Rate.Label.Text = "+" .. Format.rate(GameConfig.giftRate(state)) .. "/s"
		money.Multiplier.Visible = state.rebirths > 0
		money.Multiplier.Text.Text = Format.multiplier(GameConfig.rebirthMultiplier(state.rebirths))
		local cap = GameConfig.capacity(state)
		local gifts = math.floor(state.gifts)
		Folk.setSack(hud.actions, gifts / cap, if gifts >= cap then "SACK FULL! DELIVER!" else Format.short(gifts) .. " / " .. Format.short(cap))
		makeButton.Sub.Text = "+" .. Format.rate(GameConfig.clickPower(state))
		deliverButton.Sub.Text = "+" .. Format.short(gifts * GameConfig.giftValue(state))
	end
	PlayerState.onChange(refresh)
	refresh()

	-- countdown
	task.spawn(function()
		while true do
			local left = Christmas.secondsLeft(workspace:GetServerTimeNow())
			top.Caption.Text = if left then "CHRISTMAS EVE IN" else "IT'S CHRISTMAS!"
			top.Timer.Text = if left then Format.duration(left) else "MERRY CHRISTMAS!"
			task.wait(1)
		end
	end)

	-- actions
	local lastFullWarning = 0
	local function make()
		local state = PlayerState.get()
		if state.gifts >= GameConfig.capacity(state) then
			if os.clock() - lastFullWarning > 0.6 then
				lastFullWarning = os.clock()
				Folk.shake(deliverButton)
				floatAt(actions.Bar, "SACK FULL!", COLORS.bad, 30)
			end
			return
		end
		makeRemote:FireServer()
		floatAt(makeButton, "+" .. Format.rate(GameConfig.clickPower(state)), COLORS.gift)
	end
	local function deliver()
		local result = deliverRemote:InvokeServer()
		if typeof(result) ~= "table" or not result.ok then
			Folk.shake(deliverButton)
			if typeof(result) == "table" and result.reason == "empty" then
				floatAt(deliverButton, "SACK IS EMPTY!", COLORS.bad, 28)
			end
		end
	end
	for _, gui in { hud.top, hud.money, hud.actions } do
		Folk.live(gui, { make = make, deliver = deliver })
	end

	-- holding MAKE TOYS (mouse, touch, E or R2) keeps making toys, below the server's click limit
	local holds: { [string]: number } = {}
	local function startHold(source: string)
		local turn = (holds[source] or 0) + 1
		holds[source] = turn
		task.delay(HOLD_DELAY, function()
			while holds[source] == turn do
				make()
				task.wait(1 / HOLD_RATE)
			end
		end)
	end
	local function stopHold(source: string)
		holds[source] = (holds[source] or 0) + 1
	end
	makeButton.MouseButton1Down:Connect(function()
		startHold("pointer")
	end)
	makeButton.MouseButton1Up:Connect(function()
		stopHold("pointer")
	end)
	makeButton.MouseLeave:Connect(function()
		stopHold("pointer")
	end)

	-- keyboard and gamepad: E / R2 make toys, F / X deliver (players can also click benches and use the sleigh)
	local MAKE_KEYS = { [Enum.KeyCode.E] = true, [Enum.KeyCode.ButtonR2] = true }
	local DELIVER_KEYS = { [Enum.KeyCode.F] = true, [Enum.KeyCode.ButtonX] = true }
	-- next to the sleigh its prompt (also F / X) delivers, so the keys must not deliver a second time
	local sleighPrompt = false
	ProximityPromptService.PromptShown:Connect(function(prompt)
		if prompt.Parent and prompt.Parent:HasTag("SleighDock") then
			sleighPrompt = true
		end
	end)
	ProximityPromptService.PromptHidden:Connect(function(prompt)
		if prompt.Parent and prompt.Parent:HasTag("SleighDock") then
			sleighPrompt = false
		end
	end)
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if MAKE_KEYS[input.KeyCode] then
			make()
			startHold(input.KeyCode.Name)
		elseif DELIVER_KEYS[input.KeyCode] and not sleighPrompt then
			deliver()
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if MAKE_KEYS[input.KeyCode] then
			stopHold(input.KeyCode.Name)
		end
	end)

	remotes:WaitForChild("Delivered").OnClientEvent:Connect(function(gifts: number, coins: number, auto: boolean)
		floatAt(money.Coins, "+" .. Format.short(coins), COLORS.good, 38)
		if not auto then
			Folk.toast(overlay, "Delivered " .. Format.short(gifts) .. " gifts!", COLORS.good)
		end
	end)
	remotes:WaitForChild("Notify").OnClientEvent:Connect(function(text: string, kind: string)
		Folk.toast(overlay, text, COLORS[kind] or COLORS.info)
	end)

end

return Hud
