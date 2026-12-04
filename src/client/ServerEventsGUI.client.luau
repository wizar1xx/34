local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")

local player = players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local eventRemote = repStorage:WaitForChild("ServerDynamicEvent")

-- Удаляем старые копии баннера ивентов, если в проекте остался дублирующий скрипт
for _, g in ipairs(playerGui:GetChildren()) do
	if g:IsA("ScreenGui") and (string.find(string.upper(g.Name), "EVENT") or g.Name == "ServerEventsGui") then
		g:Destroy()
	end
end

local gui = Instance.new("ScreenGui")
gui.Name = "ServerEventsGui"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local banner = Instance.new("Frame")
banner.Size = UDim2.new(0, 340, 0, 28)
banner.Position = UDim2.new(0.5, -170, 0, 44)
banner.BackgroundColor3 = Color3.fromRGB(24, 20, 42)
banner.BackgroundTransparency = 0.15
banner.Visible = false
banner.Parent = gui
Instance.new("UICorner", banner).CornerRadius = UDim.new(1, 0)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(235, 90, 200)
stroke.Thickness = 1.5
stroke.Parent = banner

local lbl = Instance.new("TextLabel")
lbl.Size = UDim2.new(1, -16, 1, 0)
lbl.Position = UDim2.new(0, 8, 0, 0)
lbl.BackgroundTransparency = 1
lbl.TextColor3 = Color3.fromRGB(255, 235, 140)
lbl.Font = Enum.Font.GothamBold
lbl.TextSize = 12
lbl.TextTruncate = Enum.TextTruncate.AtEnd
lbl.Text = ""
lbl.Parent = banner

local activeId = 0

eventRemote.OnClientEvent:Connect(function(kind, titleText, duration)
	-- На случай если старый скрипт создал свой баннер — прячем все крупные баннеры ивентов
	for _, g in ipairs(playerGui:GetChildren()) do
		if g:IsA("ScreenGui") and g ~= gui and string.find(string.upper(g.Name), "EVENT") then
			g.Enabled = false
		end
	end

	if kind == "Start" then
		activeId += 1
		local myId = activeId
		banner.Visible = true
		local left = tonumber(duration) or 30

		task.spawn(function()
			while left > 0 and activeId == myId do
				lbl.Text = string.format("%s [%dс]", tostring(titleText), left)
				task.wait(1)
				left -= 1
			end
			if activeId == myId then
				banner.Visible = false
			end
		end)
	elseif kind == "End" then
		activeId += 1
		banner.Visible = false
	end
end)
