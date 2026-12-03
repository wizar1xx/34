local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")

local player = players.LocalPlayer
local petInvEvent = repStorage:WaitForChild("PetInventoryEvent")

local currentInv = {EquippedIndex = 0, Pets = {}}

local gui = Instance.new("ScreenGui")
gui.Name = "PetInventoryGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- Кнопка открытия инвентаря питомцев в левом нижнем углу
local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0, 220, 0, 44)
openBtn.Position = UDim2.new(0, 15, 1, -112)
openBtn.BackgroundColor3 = Color3.fromRGB(32, 38, 58)
openBtn.TextColor3 = Color3.fromRGB(255, 225, 95)
openBtn.Font = Enum.Font.GothamBlack
openBtn.TextSize = 14
openBtn.Text = "🐾 ПИТОМЦЫ (0/30)"
openBtn.Parent = gui
Instance.new("UICorner", openBtn).CornerRadius = UDim.new(0, 12)

local btnStroke = Instance.new("UIStroke")
btnStroke.Color = Color3.fromRGB(245, 195, 55)
btnStroke.Thickness = 1.5
btnStroke.Parent = openBtn

-- Окно Инвентаря Питомцев
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 440, 0, 380)
frame.Position = UDim2.new(0.5, -220, 0.5, -190)
frame.BackgroundColor3 = Color3.fromRGB(22, 26, 40)
frame.Visible = false
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 16)

local frameStroke = Instance.new("UIStroke")
frameStroke.Color = Color3.fromRGB(245, 195, 55)
frameStroke.Thickness = 2
frameStroke.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -55, 0, 44)
title.Position = UDim2.new(0, 16, 0, 6)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(255, 225, 95)
title.Font = Enum.Font.GothamBlack
title.TextSize = 19
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "🐾 ИНВЕНТАРЬ ПИТОМЦЕВ (0/30)"
title.Parent = frame

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 34, 0, 34)
closeBtn.Position = UDim2.new(1, -42, 0, 10)
closeBtn.BackgroundColor3 = Color3.fromRGB(210, 60, 60)
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 16
closeBtn.Text = "X"
closeBtn.Parent = frame
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)
closeBtn.MouseButton1Click:Connect(function() frame.Visible = false end)

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -28, 1, -64)
scroll.Position = UDim2.new(0, 14, 0, 54)
scroll.BackgroundTransparency = 1
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.ScrollBarThickness = 5
scroll.Parent = frame

local layout = Instance.new("UIListLayout", scroll)
layout.Padding = UDim.new(0, 8)

local function renderInventory()
	local count = #currentInv.Pets
	title.Text = string.format("🐾 ИНВЕНТАРЬ ПИТОМЦЕВ (%d/30)", count)

	local eqPet = currentInv.Pets[currentInv.EquippedIndex]
	if eqPet then
		openBtn.Text = string.format("🐾 %s (+%d%%)", eqPet.Name, math.floor(eqPet.Bonus * 100))
	else
		openBtn.Text = string.format("🐾 ПИТОМЦЫ (%d/30)", count)
	end

	for _, ch in ipairs(scroll:GetChildren()) do
		if ch:IsA("Frame") or ch:IsA("TextLabel") then
			ch:Destroy()
		end
	end

	if count == 0 then
		local empty = Instance.new("TextLabel")
		empty.Size = UDim2.new(1, 0, 0, 80)
		empty.BackgroundTransparency = 1
		empty.TextColor3 = Color3.fromRGB(185, 195, 215)
		empty.Font = Enum.Font.GothamMedium
		empty.TextSize = 15
		empty.Text = "У тебя пока нет питомцев.\nКупи яйцо на площади своего острова!"
		empty.Parent = scroll
		return
	end

	for idx, pet in ipairs(currentInv.Pets) do
		local isEquipped = (idx == currentInv.EquippedIndex)

		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -10, 0, 48)
		row.BackgroundColor3 = isEquipped and Color3.fromRGB(42, 68, 52) or Color3.fromRGB(32, 40, 58)
		row.Parent = scroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Size = UDim2.new(0.55, 0, 1, 0)
		nameLbl.Position = UDim2.new(0, 12, 0, 0)
		nameLbl.BackgroundTransparency = 1
		nameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		nameLbl.Font = Enum.Font.GothamBold
		nameLbl.TextSize = 14
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left
		nameLbl.Text = string.format("%s (+%d%% 💎)", pet.Name, math.floor(pet.Bonus * 100))
		nameLbl.Parent = row

		local actionBtn = Instance.new("TextButton")
		actionBtn.Size = UDim2.new(0.26, 0, 0, 32)
		actionBtn.Position = UDim2.new(0.57, 0, 0.5, -16)
		actionBtn.BackgroundColor3 = isEquipped and Color3.fromRGB(215, 145, 35) or Color3.fromRGB(45, 185, 95)
		actionBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		actionBtn.Font = Enum.Font.GothamBlack
		actionBtn.TextSize = 13
		actionBtn.Text = isEquipped and "СНЯТЬ" or "НАДЕТЬ"
		actionBtn.Parent = row
		Instance.new("UICorner", actionBtn).CornerRadius = UDim.new(0, 8)

		actionBtn.MouseButton1Click:Connect(function()
			if isEquipped then
				petInvEvent:FireServer("Unequip")
			else
				petInvEvent:FireServer("Equip", idx)
			end
		end)

		local delBtn = Instance.new("TextButton")
		delBtn.Size = UDim2.new(0.11, 0, 0, 32)
		delBtn.Position = UDim2.new(0.85, 0, 0.5, -16)
		delBtn.BackgroundColor3 = Color3.fromRGB(200, 55, 55)
		delBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		delBtn.Font = Enum.Font.GothamBlack
		delBtn.TextSize = 13
		delBtn.Text = "🗑️"
		delBtn.Parent = row
		Instance.new("UICorner", delBtn).CornerRadius = UDim.new(0, 8)

		delBtn.MouseButton1Click:Connect(function()
			petInvEvent:FireServer("Delete", idx)
		end)
	end
end

petInvEvent.OnClientEvent:Connect(function(action, data)
	if action == "Sync" and type(data) == "table" then
		currentInv = data
		renderInventory()
	end
end)

openBtn.MouseButton1Click:Connect(function()
	frame.Visible = not frame.Visible
	if frame.Visible then
		petInvEvent:FireServer("RequestSync")
		renderInventory()
	end
end)

petInvEvent:FireServer("RequestSync")
