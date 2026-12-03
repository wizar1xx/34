local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")

local player = players.LocalPlayer
local teleportHomeEvent = repStorage:WaitForChild("TeleportHomeEvent")

local gui = Instance.new("ScreenGui")
gui.Name = "HomeButtonGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local btn = Instance.new("TextButton")
btn.Size = UDim2.new(0, 155, 0, 42)
btn.Position = UDim2.new(0, 15, 1, -60)
btn.BackgroundColor3 = Color3.fromRGB(35, 145, 225)
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
btn.Font = Enum.Font.GothamBlack
btn.TextSize = 15
btn.Text = "🏠 НА СВОЙ ОСТРОВ"
btn.Parent = gui
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 255, 255)
stroke.Thickness = 1.5
stroke.Parent = btn

local cd = false
btn.MouseButton1Click:Connect(function()
	if cd then return end
	cd = true
	teleportHomeEvent:FireServer()
	btn.Text = "✅ ТЕЛЕПОРТ..."
	task.wait(2)
	btn.Text = "🏠 НА СВОЙ ОСТРОВ"
	cd = false
end)

-- Клиентская физика батута (срабатывает мгновенно и без лагов!)
local bounceCd = false
local function bindTrampoline(part)
	if part:IsA("BasePart") and part.Name == "TrampolinePad" then
		part.Touched:Connect(function(hit)
			if bounceCd then return end
			local char = player.Character
			if not char or not hit:IsDescendantOf(char) then return end
			local root = char:FindFirstChild("HumanoidRootPart")
			local hum = char:FindFirstChildOfClass("Humanoid")
			if root and hum then
				bounceCd = true
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
				-- Подбрасываем высоко вверх (145) + лёгкий толчок в сторону крыши особняка
				local pushDir = (part.CFrame.RightVector * -28)
				root.AssemblyLinearVelocity = Vector3.new(pushDir.X, 145, pushDir.Z)
				task.wait(0.6)
				bounceCd = false
			end
		end)
	end
end

for _, obj in ipairs(workspace:GetDescendants()) do
	bindTrampoline(obj)
end
workspace.DescendantAdded:Connect(bindTrampoline)
