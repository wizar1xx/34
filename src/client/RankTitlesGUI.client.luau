local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")

local player = players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local rankEvent = repStorage:WaitForChild("RankSystemEvent")

local gui = Instance.new("ScreenGui")
gui.Name = "RankTitlesGui"
gui.ResetOnSpawn = false
gui.DisplayOrder = 26
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0.88, 0, 0.8, 0)
frame.Position = UDim2.new(0.5, 0, 0.5, 0)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.BackgroundColor3 = Color3.fromRGB(20, 25, 40)
frame.Visible = false
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 16)

local sizeConstraint = Instance.new("UISizeConstraint", frame)
sizeConstraint.MaxSize = Vector2.new(460, 430)

local fStroke = Instance.new("UIStroke", frame)
fStroke.Color = Color3.fromRGB(245, 195, 55)
fStroke.Thickness = 2

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 0, 40)
title.Position = UDim2.new(0, 16, 0, 6)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(255, 220, 85)
title.Font = Enum.Font.GothamBlack
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "👑 ТИТУЛЫ И РАНГИ ИМПЕРИИ"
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

local progressLbl = Instance.new("TextLabel")
progressLbl.Size = UDim2.new(1, -32, 0, 24)
progressLbl.Position = UDim2.new(0, 16, 0, 48)
progressLbl.BackgroundTransparency = 1
progressLbl.TextColor3 = Color3.fromRGB(165, 215, 255)
progressLbl.Font = Enum.Font.GothamBold
progressLbl.TextSize = 13
progressLbl.TextXAlignment = Enum.TextXAlignment.Left
progressLbl.Text = "Очки ранга: 0"
progressLbl.Parent = frame

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -28, 1, -86)
scroll.Position = UDim2.new(0, 14, 0, 76)
scroll.BackgroundTransparency = 1
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.ScrollBarThickness = 5
scroll.Parent = frame

local layout = Instance.new("UIListLayout", scroll)
layout.Padding = UDim.new(0, 7)

rankEvent.OnClientEvent:Connect(function(kind, data)
	if kind ~= "Sync" or type(data) ~= "table" then return end

	if data.Next then
		progressLbl.Text = string.format("Очки ранга: %d / %d до «%s»", data.Score, data.Next.MinScore, data.Next.Title)
	else
		progressLbl.Text = string.format("Очки ранга: %d — МАКСИМАЛЬНЫЙ РАНГ ДОСТИГНУТ!", data.Score)
	end

	for _, ch in ipairs(scroll:GetChildren()) do
		if ch:IsA("Frame") then ch:Destroy() end
	end

	local all = data.AllRanks or {}
	for i = #all, 1, -1 do
		local r = all[i]
		local unlocked = (data.Score >= r.MinScore)

		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -8, 0, 44)
		row.BackgroundColor3 = unlocked and Color3.fromRGB(32, 46, 56) or Color3.fromRGB(28, 32, 46)
		row.Parent = scroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Size = UDim2.new(0.62, 0, 1, 0)
		nameLbl.Position = UDim2.new(0, 12, 0, 0)
		nameLbl.BackgroundTransparency = 1
		nameLbl.Font = Enum.Font.GothamBlack
		nameLbl.TextSize = 13
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left
		nameLbl.TextColor3 = r.Color
		nameLbl.Text = r.Title
		nameLbl.Parent = row

		local infoLbl = Instance.new("TextLabel")
		infoLbl.Size = UDim2.new(0.35, 0, 1, 0)
		infoLbl.Position = UDim2.new(0.63, 0, 0, 0)
		infoLbl.BackgroundTransparency = 1
		infoLbl.Font = Enum.Font.GothamBold
		infoLbl.TextSize = 12
		infoLbl.TextXAlignment = Enum.TextXAlignment.Right
		infoLbl.TextColor3 = unlocked and Color3.fromRGB(100, 245, 145) or Color3.fromRGB(165, 175, 195)
		local bonusTxt = r.Bonus > 0 and string.format("+%d%% 💎/s", math.floor(r.Bonus * 100)) or "Базовый"
		infoLbl.Text = unlocked and ("✅ " .. bonusTxt) or string.format("🔒 %d очк. (%s)", r.MinScore, bonusTxt)
		infoLbl.Parent = row
	end
end)

rankEvent:FireServer("Request")
