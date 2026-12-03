local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")

local player = players.LocalPlayer
local gateAccessEvent = repStorage:WaitForChild("GateAccessEvent")
local allowedCache = {}

local gui = Instance.new("ScreenGui")
gui.Name = "GateAccessGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 360, 0, 340)
frame.Position = UDim2.new(0.5, -180, 0.5, -170)
frame.BackgroundColor3 = Color3.fromRGB(22, 28, 42)
frame.Visible = false
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -45, 0, 42)
title.Position = UDim2.new(0, 14, 0, 4)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(255, 210, 80)
title.Font = Enum.Font.GothamBlack
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "🔐 ДОСТУП ЧЕРЕЗ ЛАЗЕРНЫЕ ВОРОТА"
title.Parent = frame

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 32, 0, 32)
closeBtn.Position = UDim2.new(1, -38, 0, 7)
closeBtn.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 16
closeBtn.Text = "X"
closeBtn.Parent = frame
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)
closeBtn.MouseButton1Click:Connect(function() frame.Visible = false end)

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -24, 1, -56)
scroll.Position = UDim2.new(0, 12, 0, 48)
scroll.BackgroundTransparency = 1
scroll.ScrollBarThickness = 5
scroll.Parent = frame

local listLayout = Instance.new("UIListLayout", scroll)
listLayout.Padding = UDim.new(0, 6)

local function refreshPlayers()
	for _, ch in ipairs(scroll:GetChildren()) do
		if ch:IsA("Frame") then ch:Destroy() end
	end

	for _, other in ipairs(players:GetPlayers()) do
		if other ~= player then
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -8, 0, 42)
			row.BackgroundColor3 = Color3.fromRGB(34, 42, 62)
			row.Parent = scroll
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(0.6, 0, 1, 0)
			lbl.Position = UDim2.new(0, 10, 0, 0)
			lbl.BackgroundTransparency = 1
			lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
			lbl.Font = Enum.Font.GothamBold
			lbl.TextSize = 15
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Text = other.Name
			lbl.Parent = row

			local btn = Instance.new("TextButton")
			btn.Size = UDim2.new(0.35, 0, 0, 30)
			btn.Position = UDim2.new(0.62, 0, 0.5, -15)
			btn.Font = Enum.Font.GothamBlack
			btn.TextSize = 13
			btn.TextColor3 = Color3.fromRGB(255, 255, 255)
			btn.Parent = row
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

			local function updateBtn()
				if allowedCache[other.UserId] then
					btn.BackgroundColor3 = Color3.fromRGB(45, 185, 95)
					btn.Text = "✅ РАЗРЕШЁН"
				else
					btn.BackgroundColor3 = Color3.fromRGB(210, 65, 65)
					btn.Text = "⛔ ЗАПРЕЩЁН"
				end
			end
			updateBtn()

			btn.MouseButton1Click:Connect(function()
				allowedCache[other.UserId] = not allowedCache[other.UserId]
				gateAccessEvent:FireServer(other.UserId, allowedCache[other.UserId])
				updateBtn()
			end)
		end
	end
end

local function hookPrompt(obj)
	if obj:IsA("ProximityPrompt") and obj.Name == "GateAccessPrompt" then
		obj.Triggered:Connect(function(trigPlayer)
			if trigPlayer == player then
				local island = obj:FindFirstAncestor("Island_" .. player.Name)
				if island then
					refreshPlayers()
					frame.Visible = true
				end
			end
		end)
	end
end

for _, d in ipairs(workspace:GetDescendants()) do hookPrompt(d) end
workspace.DescendantAdded:Connect(hookPrompt)
