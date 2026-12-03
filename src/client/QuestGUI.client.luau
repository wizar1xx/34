local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")

local player = players.LocalPlayer
local questEvent = repStorage:WaitForChild("QuestSystemEvent")

local gui = Instance.new("ScreenGui")
gui.Name = "QuestSystemGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- Баннер Золотой Лихорадки сверху
local rushBanner = Instance.new("TextLabel")
rushBanner.Size = UDim2.new(0, 420, 0, 38)
rushBanner.Position = UDim2.new(0.5, -210, 0, 12)
rushBanner.BackgroundColor3 = Color3.fromRGB(240, 180, 35)
rushBanner.TextColor3 = Color3.fromRGB(25, 25, 30)
rushBanner.Font = Enum.Font.GothamBlack
rushBanner.TextSize = 15
rushBanner.Text = "⚡ ЗОЛОТАЯ ЛИХОРАДКА! Бонусные кристаллы каждую секунду!"
rushBanner.Visible = false
rushBanner.Parent = gui
Instance.new("UICorner", rushBanner).CornerRadius = UDim.new(0, 10)

-- Кнопка открытия Заданий
local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0, 155, 0, 42)
openBtn.Position = UDim2.new(0, 180, 1, -60)
openBtn.BackgroundColor3 = Color3.fromRGB(230, 155, 35)
openBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
openBtn.Font = Enum.Font.GothamBlack
openBtn.TextSize = 15
openBtn.Text = "🎯 ЗАДАНИЯ"
openBtn.Parent = gui
Instance.new("UICorner", openBtn).CornerRadius = UDim.new(0, 12)

local btnStroke = Instance.new("UIStroke")
btnStroke.Color = Color3.fromRGB(255, 255, 255)
btnStroke.Thickness = 1.5
btnStroke.Parent = openBtn

-- Окно Заданий
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 430, 0, 360)
frame.Position = UDim2.new(0.5, -215, 0.5, -180)
frame.BackgroundColor3 = Color3.fromRGB(22, 26, 40)
frame.Visible = false
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 16)

local frameStroke = Instance.new("UIStroke")
frameStroke.Color = Color3.fromRGB(240, 175, 45)
frameStroke.Thickness = 2
frameStroke.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 0, 44)
title.Position = UDim2.new(0, 16, 0, 6)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(255, 215, 75)
title.Font = Enum.Font.GothamBlack
title.TextSize = 19
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "🎯 ЗАДАНИЯ И НАГРАДЫ"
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
scroll.Size = UDim2.new(1, -28, 1, -62)
scroll.Position = UDim2.new(0, 14, 0, 52)
scroll.BackgroundTransparency = 1
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.ScrollBarThickness = 5
scroll.Parent = frame

local layout = Instance.new("UIListLayout", scroll)
layout.Padding = UDim.new(0, 8)

local function renderQuests(list)
	local readyCount = 0
	for _, ch in ipairs(scroll:GetChildren()) do
		if ch:IsA("Frame") then ch:Destroy() end
	end

	for _, q in ipairs(list) do
		local isDone = (q.Current >= q.Goal)
		if isDone and not q.Claimed then
			readyCount += 1
		end

		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -8, 0, 54)
		row.BackgroundColor3 = q.Claimed and Color3.fromRGB(30, 48, 38) or Color3.fromRGB(32, 40, 58)
		row.Parent = scroll
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0.65, 0, 1, 0)
		lbl.Position = UDim2.new(0, 12, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 13
		lbl.TextWrapped = true
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Text = string.format("%s\nПрогресс: %d / %d", q.Title, q.Current, q.Goal)
		lbl.Parent = row

		local claimBtn = Instance.new("TextButton")
		claimBtn.Size = UDim2.new(0.3, 0, 0, 34)
		claimBtn.Position = UDim2.new(0.67, 0, 0.5, -17)
		claimBtn.Font = Enum.Font.GothamBlack
		claimBtn.TextSize = 12
		claimBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		claimBtn.Parent = row
		Instance.new("UICorner", claimBtn).CornerRadius = UDim.new(0, 8)

		if q.Claimed then
			claimBtn.BackgroundColor3 = Color3.fromRGB(70, 80, 95)
			claimBtn.Text = "✅ ПОЛУЧЕНО"
		elseif isDone then
			claimBtn.BackgroundColor3 = Color3.fromRGB(45, 195, 95)
			claimBtn.Text = "🎁 +" .. q.Reward .. " 💎"
			claimBtn.MouseButton1Click:Connect(function()
				questEvent:FireServer("Claim", q.Id)
			end)
		else
			claimBtn.BackgroundColor3 = Color3.fromRGB(55, 65, 85)
			claimBtn.Text = "+" .. q.Reward .. " 💎"
		end
	end

	openBtn.Text = readyCount > 0 and ("🎯 ЗАДАНИЯ (+" .. readyCount .. "!)") or "🎯 ЗАДАНИЯ"
end

questEvent.OnClientEvent:Connect(function(kind, arg1)
	if kind == "Sync" and type(arg1) == "table" then
		renderQuests(arg1)
	elseif kind == "Rush" then
		rushBanner.Visible = (arg1 == true)
	end
end)

openBtn.MouseButton1Click:Connect(function()
	frame.Visible = not frame.Visible
	if frame.Visible then
		questEvent:FireServer("Request")
	end
end)

questEvent:FireServer("Request")
