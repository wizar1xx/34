local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")

local player = players.LocalPlayer
local rebirthConfirmEvent = repStorage:WaitForChild("RebirthConfirmEvent")

local gui = Instance.new("ScreenGui")
gui.Name = "RebirthConfirmGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 380, 0, 220)
frame.Position = UDim2.new(0.5, -190, 0.5, -110)
frame.BackgroundColor3 = Color3.fromRGB(24, 28, 42)
frame.Visible = false
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 16)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(240, 190, 45)
stroke.Thickness = 2
stroke.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 42)
title.Position = UDim2.new(0, 10, 0, 10)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(255, 215, 75)
title.Font = Enum.Font.GothamBlack
title.TextSize = 20
title.Text = "♻️ ПОДТВЕРЖДЕНИЕ REBIRTH"
title.Parent = frame

local desc = Instance.new("TextLabel")
desc.Size = UDim2.new(1, -30, 0, 85)
desc.Position = UDim2.new(0, 15, 0, 52)
desc.BackgroundTransparency = 1
desc.TextColor3 = Color3.fromRGB(230, 235, 245)
desc.Font = Enum.Font.GothamMedium
desc.TextSize = 15
desc.TextWrapped = true
desc.Text = "Точно ли вы хотите переродиться?"
desc.Parent = frame

local yesBtn = Instance.new("TextButton")
yesBtn.Size = UDim2.new(0.44, 0, 0, 44)
yesBtn.Position = UDim2.new(0.04, 0, 1, -56)
yesBtn.BackgroundColor3 = Color3.fromRGB(45, 185, 95)
yesBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
yesBtn.Font = Enum.Font.GothamBlack
yesBtn.TextSize = 15
yesBtn.Text = "✅ Да, переродиться"
yesBtn.Parent = frame
Instance.new("UICorner", yesBtn).CornerRadius = UDim.new(0, 10)

local noBtn = Instance.new("TextButton")
noBtn.Size = UDim2.new(0.44, 0, 0, 44)
noBtn.Position = UDim2.new(0.52, 0, 1, -56)
noBtn.BackgroundColor3 = Color3.fromRGB(210, 65, 65)
noBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
noBtn.Font = Enum.Font.GothamBlack
noBtn.TextSize = 15
noBtn.Text = "❌ Отмена"
noBtn.Parent = frame
Instance.new("UICorner", noBtn).CornerRadius = UDim.new(0, 10)

rebirthConfirmEvent.OnClientEvent:Connect(function(cost, nextLevel)
	desc.Text = string.format(
		"Точно ли вы хотите переродиться?\nСтоимость: %d 💎\nВсе постройки и кристаллы сбросятся, но ваш множитель станет x%d!",
		cost,
		nextLevel + 1
	)
	frame.Visible = true
end)

yesBtn.MouseButton1Click:Connect(function()
	frame.Visible = false
	rebirthConfirmEvent:FireServer()
end)

noBtn.MouseButton1Click:Connect(function()
	frame.Visible = false
end)
