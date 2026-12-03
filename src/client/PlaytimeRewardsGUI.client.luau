local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")
local socialService = game:GetService("SocialService")

local player = players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local ptEvent = repStorage:WaitForChild("PlaytimeRewardEvent")

local gui = Instance.new("ScreenGui")
gui.Name = "PlaytimeRewardsGui"
gui.ResetOnSpawn = false
gui.DisplayOrder = 27
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0.88, 0, 0.82, 0)
frame.Position = UDim2.new(0.5, 0, 0.5, 0)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.BackgroundColor3 = Color3.fromRGB(20, 25, 40)
frame.Visible = false
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 16)

local sizeConstraint = Instance.new("UISizeConstraint", frame)
sizeConstraint.MaxSize = Vector2.new(470, 440)

local fStroke = Instance.new("UIStroke", frame)
fStroke.Color = Color3.fromRGB(75, 200, 250)
fStroke.Thickness = 2

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 0, 40)
title.Position = UDim2.new(0, 16, 0, 6)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(110, 230, 255)
title.Font = Enum.Font.GothamBlack
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "⏳ НАГРАДЫ ЗА ВРЕМЯ В ИГРЕ"
title.Parent = frame

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 32, 0, 32)
closeBtn.Position = UDim2.new(1, -40, 0, 10)
closeBtn.BackgroundColor3 = Color3.fromRGB(210, 60, 60)
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 15
closeBtn.Text = "X"
closeBtn.Parent = frame
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)
closeBtn.MouseButton1Click:Connect(function() frame.Visible = false end)

-- Кнопка приглашения друзей (+15% к доходу за каждого друга на сервере!)
local inviteBtn = Instance.new("TextButton")
inviteBtn.Size = UDim2.new(1, -32, 0, 36)
inviteBtn.Position = UDim2.new(0, 16, 0, 50)
inviteBtn.BackgroundColor3 = Color3.fromRGB(45, 175, 95)
inviteBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
inviteBtn.Font = Enum.Font.GothamBlack
inviteBtn.TextSize = 13
inviteBtn.Text = "👥 ПОЗВАТЬ ДРУЗЕЙ (+15% 💎 за друга | Сейчас: +0%)"
inviteBtn.Parent = frame
Instance.new("UICorner", inviteBtn).CornerRadius = UDim.new(0, 10)

inviteBtn.MouseButton1Click:Connect(function()
	pcall(function()
		socialService:PromptGameInvite(player)
	end)
end)

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -28, 1, -104)
scroll.Position = UDim2.new(0, 14, 0, 94)
scroll.BackgroundTransparency = 1
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.ScrollBarThickness = 5
scroll.Parent = frame

local grid = Instance.new("UIGridLayout", scroll)
grid.CellSize = UDim2.new(0.48, 0, 0, 92)
grid.CellPadding = UDim2.new(0.03, 0, 0, 10)

local lastSyncData = nil
local clientSyncTick = os.clock()

local function renderGifts()
	if not lastSyncData then return end
	local elapsed = (lastSyncData.Elapsed or 0) + math.floor(os.clock() - clientSyncTick)
	local fPct = math.floor((lastSyncData.FriendBonus or 0) * 100)
	inviteBtn.Text = string.format("👥 ПОЗВАТЬ ДРУЗЕЙ (+15%% 💎 за друга | Сейчас: +%d%%)", fPct)

	for _, ch in ipairs(scroll:GetChildren()) do
		if ch:IsA("Frame") then ch:Destroy() end
	end

	for _, g in ipairs(lastSyncData.Gifts or {}) do
		local claimed = lastSyncData.Claimed and lastSyncData.Claimed[g.Id]
		local ready = (elapsed >= g.Seconds) and not claimed

		local box = Instance.new("Frame")
		box.BackgroundColor3 = ready and Color3.fromRGB(35, 65, 50) or Color3.fromRGB(28, 34, 50)
		box.Parent = scroll
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 10)

		local topLbl = Instance.new("TextLabel")
		topLbl.Size = UDim2.new(1, -10, 0, 24)
		topLbl.Position = UDim2.new(0, 5, 0, 6)
		topLbl.BackgroundTransparency = 1
		topLbl.Font = Enum.Font.GothamBlack
		topLbl.TextSize = 14
		topLbl.TextColor3 = Color3.fromRGB(255, 225, 95)
		topLbl.Text = string.format("🎁 %s (+%d 💎)", g.Label, g.Crystals)
		topLbl.Parent = box

		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, -16, 0, 36)
		btn.Position = UDim2.new(0, 8, 1, -44)
		btn.Font = Enum.Font.GothamBlack
		btn.TextSize = 13
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		btn.Parent = box
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

		if claimed then
			btn.BackgroundColor3 = Color3.fromRGB(60, 70, 85)
			btn.Text = "✅ ПОЛУЧЕНО"
		elseif ready then
			btn.BackgroundColor3 = Color3.fromRGB(45, 195, 95)
			btn.Text = "🎁 ЗАБРАТЬ!"
			btn.MouseButton1Click:Connect(function()
				ptEvent:FireServer("Claim", g.Id)
			end)
		else
			local rem = math.max(0, g.Seconds - elapsed)
			btn.BackgroundColor3 = Color3.fromRGB(45, 55, 78)
			btn.Text = string.format("⏳ %02d:%02d", math.floor(rem / 60), rem % 60)
		end
	end
end

ptEvent.OnClientEvent:Connect(function(kind, data)
	if kind == "Sync" and type(data) == "table" then
		lastSyncData = data
		clientSyncTick = os.clock()
		renderGifts()
	end
end)

-- Встраиваем кнопку «⏳ ПРИЗЫ» в единую сетку ☰ МЕНЮ
task.spawn(function()
	local dock = playerGui:WaitForChild("UnifiedMenuDock", 15)
	local mGrid = dock and dock:FindFirstChild("MenuGrid")
	if mGrid and not mGrid:FindFirstChild("MenuCard_PLAYTIME") then
		local btn = Instance.new("TextButton")
		btn.Name = "MenuCard_PLAYTIME"
		btn.LayoutOrder = 12
		btn.BackgroundColor3 = Color3.fromRGB(45, 165, 215)
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		btn.Font = Enum.Font.GothamBlack
		btn.TextScaled = true
		btn.Text = "⏳ ПРИЗЫ"
		btn.Parent = mGrid
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

		local pad = Instance.new("UIPadding", btn)
		pad.PaddingLeft = UDim.new(0, 6)
		pad.PaddingRight = UDim.new(0, 6)
		pad.PaddingTop = UDim.new(0, 4)
		pad.PaddingBottom = UDim.new(0, 4)

		btn.MouseButton1Click:Connect(function()
			mGrid.Visible = false
			local tBtn = dock:FindFirstChild("MenuToggleBtn")
			if tBtn then tBtn.Text = "☰ МЕНЮ" end
			frame.Visible = true
			ptEvent:FireServer("Request")
		end)
	end
end)

task.spawn(function()
	while task.wait(1) do
		if frame.Visible then
			renderGifts()
		end
	end
end)

ptEvent:FireServer("Request")
