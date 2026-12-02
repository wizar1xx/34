local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")
local userInput = game:GetService("UserInputService")

local player = players.LocalPlayer
local heliEvent = repStorage:WaitForChild("HeliAltitudeEvent")

local gui = Instance.new("ScreenGui")
gui.Name = "HeliControlsGui"
gui.ResetOnSpawn = false
gui.Enabled = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 150, 0, 130)
panel.Position = UDim2.new(1, -170, 0.5, -65)
panel.BackgroundColor3 = Color3.fromRGB(22, 28, 42)
panel.BackgroundTransparency = 0.2
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)

local upBtn = Instance.new("TextButton")
upBtn.Size = UDim2.new(1, -20, 0, 50)
upBtn.Position = UDim2.new(0, 10, 0, 10)
upBtn.BackgroundColor3 = Color3.fromRGB(45, 185, 100)
upBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
upBtn.Font = Enum.Font.GothamBlack
upBtn.TextSize = 16
upBtn.Text = "⬆️ ВВЕРХ [E]"
upBtn.Parent = panel
Instance.new("UICorner", upBtn).CornerRadius = UDim.new(0, 10)

local downBtn = Instance.new("TextButton")
downBtn.Size = UDim2.new(1, -20, 0, 50)
downBtn.Position = UDim2.new(0, 10, 0, 70)
downBtn.BackgroundColor3 = Color3.fromRGB(220, 130, 35)
downBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
downBtn.Font = Enum.Font.GothamBlack
downBtn.TextSize = 16
downBtn.Text = "⬇️ ВНИЗ [Q]"
downBtn.Parent = panel
Instance.new("UICorner", downBtn).CornerRadius = UDim.new(0, 10)

local isFlying = false
local currentLift = 0

local function setLift(dir)
	if currentLift ~= dir then
		currentLift = dir
		heliEvent:FireServer(dir)
	end
end

-- Кнопки на экране (для телефона и мышки)
upBtn.MouseButton1Down:Connect(function() if isFlying then setLift(1) end end)
upBtn.MouseButton1Up:Connect(function() setLift(0) end)
upBtn.MouseLeave:Connect(function() if currentLift == 1 then setLift(0) end end)

downBtn.MouseButton1Down:Connect(function() if isFlying then setLift(-1) end end)
downBtn.MouseButton1Up:Connect(function() setLift(0) end)
downBtn.MouseLeave:Connect(function() if currentLift == -1 then setLift(0) end end)

-- Клавиши E / Q на клавиатуре
userInput.InputBegan:Connect(function(input, gp)
	if gp or not isFlying then return end
	if input.KeyCode == Enum.KeyCode.E then
		setLift(1)
	elseif input.KeyCode == Enum.KeyCode.Q then
		setLift(-1)
	end
end)

userInput.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.E and currentLift == 1 then
		setLift(0)
	elseif input.KeyCode == Enum.KeyCode.Q and currentLift == -1 then
		setLift(0)
	end
end)

-- Показываем панель только когда игрок сидит за штурвалом вертолёта
local function watchCharacter(char)
	local hum = char:WaitForChild("Humanoid")
	hum.Seated:Connect(function(active, seat)
		if active and seat and seat.Name == "PilotSeat" then
			isFlying = true
			gui.Enabled = true
		else
			isFlying = false
			gui.Enabled = false
			setLift(0)
		end
	end)
end

if player.Character then watchCharacter(player.Character) end
player.CharacterAdded:Connect(watchCharacter)
