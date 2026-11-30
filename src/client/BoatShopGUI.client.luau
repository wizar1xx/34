local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")

local player = players.LocalPlayer
local boatShopFunc = repStorage:WaitForChild("BoatShopFunc")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "BoatShopGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local openBoatBtn = Instance.new("TextButton")
openBoatBtn.Size = UDim2.new(0, 140, 0, 44)
openBoatBtn.Position = UDim2.new(0, 15, 0.5, 86)
openBoatBtn.BackgroundColor3 = Color3.fromRGB(30, 150, 220)
openBoatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
openBoatBtn.Font = Enum.Font.GothamBlack
openBoatBtn.TextSize = 17
openBoatBtn.Text = "⛵ ЛОДКИ"
openBoatBtn.Parent = screenGui
Instance.new("UICorner", openBoatBtn).CornerRadius = UDim.new(0, 12)

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 440, 0, 390)
mainFrame.Position = UDim2.new(0.5, -220, 0.5, -195)
mainFrame.BackgroundColor3 = Color3.fromRGB(22, 28, 42)
mainFrame.Visible = false
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 16)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 0, 45)
title.Position = UDim2.new(0, 15, 0, 5)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(90, 200, 255)
title.Font = Enum.Font.GothamBlack
title.TextSize = 21
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "⛵ МАГАЗИН ЛОДОК (2 МЕСТА)"
title.Parent = mainFrame

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 36, 0, 36)
closeBtn.Position = UDim2.new(1, -44, 0, 8)
closeBtn.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 18
closeBtn.Text = "X"
closeBtn.Parent = mainFrame
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)

local listFrame = Instance.new("Frame")
listFrame.Size = UDim2.new(1, -30, 0, 265)
listFrame.Position = UDim2.new(0, 15, 0, 55)
listFrame.BackgroundTransparency = 1
listFrame.Parent = mainFrame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.Parent = listFrame

local spawnBtn = Instance.new("TextButton")
spawnBtn.Size = UDim2.new(1, -30, 0, 48)
spawnBtn.Position = UDim2.new(0, 15, 1, -60)
spawnBtn.BackgroundColor3 = Color3.fromRGB(40, 185, 100)
spawnBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
spawnBtn.Font = Enum.Font.GothamBlack
spawnBtn.TextSize = 18
spawnBtn.Text = "🌊 СПУСТИТЬ ВЫБРАННУЮ ЛОДКУ НА ВОДУ"
spawnBtn.Parent = mainFrame
Instance.new("UICorner", spawnBtn).CornerRadius = UDim.new(0, 12)

local function refreshShop()
	local state = boatShopFunc:InvokeServer("GetState")
	if not state then return end

	for _, child in ipairs(listFrame:GetChildren()) do
		if child:IsA("Frame") then child:Destroy() end
	end

	for _, item in ipairs(state.Catalog) do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 60)
		row.BackgroundColor3 = Color3.fromRGB(34, 42, 62)
		row.Parent = listFrame
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Size = UDim2.new(0.62, 0, 0, 26)
		nameLbl.Position = UDim2.new(0, 12, 0, 6)
		nameLbl.BackgroundTransparency = 1
		nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		nameLbl.Font = Enum.Font.GothamBold
		nameLbl.TextSize = 16
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left
		nameLbl.Text = item.Name
		nameLbl.Parent = row

		local speedLbl = Instance.new("TextLabel")
		speedLbl.Size = UDim2.new(0.62, 0, 0, 20)
		speedLbl.Position = UDim2.new(0, 12, 0, 34)
		speedLbl.BackgroundTransparency = 1
		speedLbl.TextColor3 = Color3.fromRGB(160, 185, 220)
		speedLbl.Font = Enum.Font.Gotham
		speedLbl.TextSize = 13
		speedLbl.TextXAlignment = Enum.TextXAlignment.Left
		speedLbl.Text = "Скорость: " .. item.Speed .. " узлов"
		speedLbl.Parent = row

		local isOwned = state.Owned[item.Id] == true
		local isEquipped = (state.Equipped == item.Id)

		local actionBtn = Instance.new("TextButton")
		actionBtn.Size = UDim2.new(0.32, 0, 0, 40)
		actionBtn.Position = UDim2.new(0.65, 0, 0.5, -20)
		actionBtn.Font = Enum.Font.GothamBlack
		actionBtn.TextSize = 14
		actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		actionBtn.Parent = row
		Instance.new("UICorner", actionBtn).CornerRadius = UDim.new(0, 8)

		if isEquipped then
			actionBtn.BackgroundColor3 = Color3.fromRGB(70, 85, 110)
			actionBtn.Text = "✅ ВЫБРАНА"
		elseif isOwned then
			actionBtn.BackgroundColor3 = Color3.fromRGB(50, 140, 230)
			actionBtn.Text = "ВЫБРАТЬ"
		else
			actionBtn.BackgroundColor3 = Color3.fromRGB(230, 155, 20)
			actionBtn.Text = "💎 " .. item.Price
		end

		actionBtn.MouseButton1Click:Connect(function()
			local ok, msg = boatShopFunc:InvokeServer("BuyOrEquip", item.Id)
			if not ok and msg then
				actionBtn.Text = msg
				task.wait(1)
			end
			refreshShop()
		end)
	end
end

openBoatBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = not mainFrame.Visible
	if mainFrame.Visible then
		task.spawn(refreshShop)
	end
end)

spawnBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = false
	task.spawn(function()
		boatShopFunc:InvokeServer("Spawn")
	end)
end)

closeBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = false
end)

local function bindPrompt(obj)
	if obj:IsA("ProximityPrompt") and obj.Name == "BoatShopPrompt" then
		obj.Triggered:Connect(function(triggerPlayer)
			if triggerPlayer == player then
				mainFrame.Visible = true
				task.spawn(refreshShop)
			end
		end)
	end
end

for _, desc in ipairs(workspace:GetDescendants()) do
	bindPrompt(desc)
end
workspace.DescendantAdded:Connect(bindPrompt)
