local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")

local player = players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local giftEvent = repStorage:WaitForChild("PlayerGiftEvent")

local gui = Instance.new("ScreenGui")
gui.Name = "PlayerGiftGui"
gui.ResetOnSpawn = false
gui.DisplayOrder = 25
gui.Parent = playerGui

local notifyBanner = Instance.new("TextLabel")
notifyBanner.Size = UDim2.new(0, 420, 0, 42)
notifyBanner.Position = UDim2.new(0.5, -210, 0, 52)
notifyBanner.BackgroundColor3 = Color3.fromRGB(40, 175, 95)
notifyBanner.TextColor3 = Color3.fromRGB(255, 255, 255)
notifyBanner.Font = Enum.Font.GothamBlack
notifyBanner.TextSize = 15
notifyBanner.Text = ""
notifyBanner.Visible = false
notifyBanner.Parent = gui
Instance.new("UICorner", notifyBanner).CornerRadius = UDim.new(0, 12)

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0.88, 0, 0.78, 0)
frame.Position = UDim2.new(0.5, 0, 0.5, 0)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.BackgroundColor3 = Color3.fromRGB(22, 27, 42)
frame.Visible = false
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 16)

local sizeConstraint = Instance.new("UISizeConstraint", frame)
sizeConstraint.MaxSize = Vector2.new(400, 360)

local stroke = Instance.new("UIStroke", frame)
stroke.Color = Color3.fromRGB(85, 215, 130)
stroke.Thickness = 2

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 0, 40)
title.Position = UDim2.new(0, 16, 0, 6)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(110, 245, 150)
title.Font = Enum.Font.GothamBlack
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "🎁 ПОДАРИТЬ КРИСТАЛЛЫ ИГРОКУ"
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

local amountBox = Instance.new("TextBox")
amountBox.Size = UDim2.new(1, -32, 0, 38)
amountBox.Position = UDim2.new(0, 16, 0, 52)
amountBox.BackgroundColor3 = Color3.fromRGB(32, 40, 58)
amountBox.TextColor3 = Color3.fromRGB(255, 255, 255)
amountBox.PlaceholderText = "Сумма кристаллов (минимум 50)"
amountBox.Text = "500"
amountBox.Font = Enum.Font.GothamBold
amountBox.TextSize = 14
amountBox.Parent = frame
Instance.new("UICorner", amountBox).CornerRadius = UDim.new(0, 8)

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -32, 0, 22)
statusLbl.Position = UDim2.new(0, 16, 0, 94)
statusLbl.BackgroundTransparency = 1
statusLbl.TextColor3 = Color3.fromRGB(185, 200, 225)
statusLbl.Font = Enum.Font.GothamBold
statusLbl.TextSize = 12
statusLbl.Text = "Выбери игрока из списка ниже, чтобы отправить подарок:"
statusLbl.Parent = frame

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -28, 1, -130)
scroll.Position = UDim2.new(0, 14, 0, 120)
scroll.BackgroundTransparency = 1
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.ScrollBarThickness = 5
scroll.Parent = frame

local layout = Instance.new("UIListLayout", scroll)
layout.Padding = UDim.new(0, 6)

local function refreshPlayerList()
	for _, ch in ipairs(scroll:GetChildren()) do
		if ch:IsA("TextButton") then ch:Destroy() end
	end

	local count = 0
	for _, p in ipairs(players:GetPlayers()) do
		if p ~= player then
			count += 1
			local row = Instance.new("TextButton")
			row.Size = UDim2.new(1, -8, 0, 38)
			row.BackgroundColor3 = Color3.fromRGB(35, 45, 68)
			row.TextColor3 = Color3.fromRGB(255, 255, 255)
			row.Font = Enum.Font.GothamBlack
			row.TextSize = 14
			row.Text = "🎁 Отправить игроку: " .. p.Name
			row.Parent = scroll
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

			row.MouseButton1Click:Connect(function()
				local amt = tonumber(amountBox.Text) or 0
				giftEvent:FireServer(p.UserId, amt)
			end)
		end
	end

	if count == 0 then
		statusLbl.Text = "Сейчас на сервере нет других игроков (позови друзей!)."
	else
		statusLbl.Text = "Выбери игрока из списка ниже, чтобы отправить подарок:"
	end
end

frame:GetPropertyChangedSignal("Visible"):Connect(function()
	if frame.Visible then
		refreshPlayerList()
	end
end)

giftEvent.OnClientEvent:Connect(function(kind, arg1, arg2)
	if kind == "Feedback" then
		statusLbl.TextColor3 = arg1 and Color3.fromRGB(100, 245, 145) or Color3.fromRGB(255, 120, 120)
		statusLbl.Text = tostring(arg2)
	elseif kind == "Received" then
		notifyBanner.Text = string.format("🎁 Игрок %s подарил вам +%d 💎!", tostring(arg1), tonumber(arg2) or 0)
		notifyBanner.Visible = true
		task.delay(5, function()
			notifyBanner.Visible = false
		end)
	end
end)
