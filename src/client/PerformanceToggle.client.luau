local players = game:GetService("Players")
local lighting = game:GetService("Lighting")

local player = players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local lowGraphics = false

local function toggleGraphics(enableLow)
	lighting.GlobalShadows = not enableLow
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") then
			if enableLow and obj.Material == Enum.Material.Glass then
				obj.Material = Enum.Material.SmoothPlastic
			end
		elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("PointLight") then
			obj.Enabled = not enableLow
		end
	end
end

task.spawn(function()
	local dock = playerGui:WaitForChild("UnifiedMenuDock", 15)
	local grid = dock and dock:FindFirstChild("MenuGrid")
	if not grid or grid:FindFirstChild("MenuCard_FPS") then return end

	local btn = Instance.new("TextButton")
	btn.Name = "MenuCard_FPS"
	btn.LayoutOrder = 13
	btn.BackgroundColor3 = Color3.fromRGB(55, 85, 75)
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Font = Enum.Font.GothamBlack
	btn.TextScaled = true
	btn.Text = "⚡ FPS: НОРМА"
	btn.Parent = grid
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

	local pad = Instance.new("UIPadding", btn)
	pad.PaddingLeft = UDim.new(0, 6)
	pad.PaddingRight = UDim.new(0, 6)
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingBottom = UDim.new(0, 4)

	btn.MouseButton1Click:Connect(function()
		lowGraphics = not lowGraphics
		toggleGraphics(lowGraphics)
		btn.Text = lowGraphics and "⚡ FPS: БУСТ" or "⚡ FPS: НОРМА"
		btn.BackgroundColor3 = lowGraphics and Color3.fromRGB(45, 165, 95) or Color3.fromRGB(55, 85, 75)
	end)
end)
