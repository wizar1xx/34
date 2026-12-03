local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")

local player = players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldDock = playerGui:FindFirstChild("UnifiedMenuDock")
if oldDock then oldDock:Destroy() end

local dockGui = Instance.new("ScreenGui")
dockGui.Name = "UnifiedMenuDock"
dockGui.ResetOnSpawn = false
dockGui.DisplayOrder = 30
dockGui.Parent = playerGui

local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "MenuToggleBtn"
toggleBtn.Size = UDim2.new(0, 110, 0, 34)
toggleBtn.Position = UDim2.new(0, 12, 0, 54)
toggleBtn.BackgroundColor3 = Color3.fromRGB(28, 34, 52)
toggleBtn.TextColor3 = Color3.fromRGB(255, 225, 95)
toggleBtn.Font = Enum.Font.GothamBlack
toggleBtn.TextSize = 14
toggleBtn.Text = "☰ МЕНЮ"
toggleBtn.Parent = dockGui
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 10)

local tStroke = Instance.new("UIStroke")
tStroke.Color = Color3.fromRGB(245, 195, 55)
tStroke.Thickness = 1.5
tStroke.Parent = toggleBtn

local gridPanel = Instance.new("Frame")
gridPanel.Name = "MenuGrid"
gridPanel.Size = UDim2.new(0, 250, 0, 0)
gridPanel.AutomaticSize = Enum.AutomaticSize.Y
gridPanel.Position = UDim2.new(0, 12, 0, 94)
gridPanel.BackgroundColor3 = Color3.fromRGB(20, 24, 38)
gridPanel.BackgroundTransparency = 0.06
gridPanel.Visible = false
gridPanel.Parent = dockGui
Instance.new("UICorner", gridPanel).CornerRadius = UDim.new(0, 12)

local gStroke = Instance.new("UIStroke")
gStroke.Color = Color3.fromRGB(90, 110, 150)
gStroke.Thickness = 1.5
gStroke.Parent = gridPanel

local gPad = Instance.new("UIPadding", gridPanel)
gPad.PaddingTop = UDim.new(0, 8)
gPad.PaddingBottom = UDim.new(0, 8)
gPad.PaddingLeft = UDim.new(0, 8)
gPad.PaddingRight = UDim.new(0, 8)

local grid = Instance.new("UIGridLayout")
grid.CellSize = UDim2.new(0, 113, 0, 32)
grid.CellPadding = UDim2.new(0, 8, 0, 7)
grid.SortOrder = Enum.SortOrder.LayoutOrder
grid.Parent = gridPanel

toggleBtn.MouseButton1Click:Connect(function()
	gridPanel.Visible = not gridPanel.Visible
	toggleBtn.Text = gridPanel.Visible and "✖ ЗАКРЫТЬ" or "☰ МЕНЮ"
end)

local function getButtonFullText(btn)
	local txt = btn.Text or ""
	for _, ch in ipairs(btn:GetDescendants()) do
		if ch:IsA("TextLabel") and ch.Text ~= "" then
			txt = txt .. " " .. ch.Text
		end
	end
	return txt
end

local function isModalWindow(frame)
	if not frame or not frame:IsA("Frame") then return false end
	local w = math.max(frame.AbsoluteSize.X, frame.Size.X.Offset)
	local h = math.max(frame.AbsoluteSize.Y, frame.Size.Y.Offset)
	return (w >= 250 and h >= 200) or (frame.Size.X.Scale >= 0.35 and frame.Size.Y.Scale >= 0.35)
end

-- Открываем строго модальное окно нужного ScreenGui (и не трогаем мелкие контейнеры старых кнопок!)
local function openWindowByGuiKeywords(keywords, syncRemoteName, syncArg)
	if syncRemoteName then
		local rem = repStorage:FindFirstChild(syncRemoteName)
		if rem and rem:IsA("RemoteEvent") then
			rem:FireServer(syncArg)
		end
	end

	for _, g in ipairs(playerGui:GetChildren()) do
		if g:IsA("ScreenGui") and g ~= dockGui then
			local gName = string.upper(g.Name)
			local matched = false
			for _, kw in ipairs(keywords) do
				if string.find(gName, kw, 1, true) then
					matched = true
					break
				end
			end

			if matched then
				g.Enabled = true
				for _, desc in ipairs(g:GetDescendants()) do
					if isModalWindow(desc) then
						desc.Visible = true
					end
				end
			end
		end
	end
end

local CATEGORIES = {
	{
		Key = "HOME",
		Label = "🏠 НА ОСТРОВ",
		Color = Color3.fromRGB(35, 145, 225),
		BtnPatterns = {"ОСТРОВ", "Остров", "остров", "ДОМ"},
		OnClick = function()
			local tp = repStorage:FindFirstChild("TeleportHomeEvent")
			if tp and tp:IsA("RemoteEvent") then
				tp:FireServer()
			end
		end
	},
	{
		Key = "PETS",
		Label = "🐾 ПИТОМЦЫ",
		Color = Color3.fromRGB(45, 65, 95),
		BtnPatterns = {"ПИТОМ", "Питом", "%%", "Волк", "Кот", "Лис", "Щен", "Дракон", "Голем", "Феникс", "Грифон", "Льв"},
		OnClick = function()
			openWindowByGuiKeywords({"PET"}, "PetInventoryEvent", "RequestSync")
		end
	},
	{
		Key = "QUEST",
		Label = "🎯 ЗАДАНИЯ",
		Color = Color3.fromRGB(230, 155, 35),
		BtnPatterns = {"ЗАДАНИЯ", "Задания", "КВЕСТ"},
		OnClick = function()
			openWindowByGuiKeywords({"QUEST"}, "QuestSystemEvent", "Request")
		end
	},
	{
		Key = "RANKS",
		Label = "👑 ТИТУЛЫ",
		Color = Color3.fromRGB(220, 155, 30),
		BtnPatterns = {"ТИТУЛ", "Титул"},
		OnClick = function()
			openWindowByGuiKeywords({"RANK"}, "RankSystemEvent", "Request")
		end
	},
	{
		Key = "SHOP",
		Label = "💎 МАГАЗИН",
		Color = Color3.fromRGB(235, 185, 35),
		BtnPatterns = {"МАГАЗИН", "Магазин"},
		OnClick = function()
			openWindowByGuiKeywords({"SHOP", "GAMEPASS", "PASS"})
		end
	},
	{
		Key = "BOAT",
		Label = "⛵ ЛОДКИ",
		Color = Color3.fromRGB(45, 165, 220),
		BtnPatterns = {"ЛОДК", "Лодк"},
		OnClick = function()
			openWindowByGuiKeywords({"BOAT"})
		end
	},
	{
		Key = "DAILY",
		Label = "🎁 НАГРАДЫ",
		Color = Color3.fromRGB(145, 70, 230),
		BtnPatterns = {"НАГРАД", "Наград", "БОНУС", "Бонус"},
		OnClick = function()
			openWindowByGuiKeywords({"DAILY", "REWARD"})
		end
	},
	{
		Key = "CODES",
		Label = "🎟️ КОДЫ",
		Color = Color3.fromRGB(65, 135, 235),
		BtnPatterns = {"КОД", "Код"},
		OnClick = function()
			openWindowByGuiKeywords({"CODE", "PROMO"})
		end
	},
	{
		Key = "GIFT",
		Label = "🤝 ПОДАРИТЬ",
		Color = Color3.fromRGB(40, 175, 95),
		BtnPatterns = {"ПОДАРИТЬ", "Подарить"},
		OnClick = function()
			openWindowByGuiKeywords({"GIFT"})
		end
	},
	{
		Key = "ADMIN",
		Label = "🛡️ АДМИН",
		Color = Color3.fromRGB(200, 40, 50),
		BtnPatterns = {"АДМИН", "Админ"},
		OnClick = function()
			openWindowByGuiKeywords({"ADMIN"})
		end
	}
}

local menuCards = {}

for idx, cat in ipairs(CATEGORIES) do
	local card = Instance.new("TextButton")
	card.Name = "MenuCard_" .. cat.Key
	card.LayoutOrder = idx
	card.BackgroundColor3 = cat.Color
	card.TextColor3 = Color3.fromRGB(255, 255, 255)
	card.Font = Enum.Font.GothamBlack
	card.TextScaled = true
	card.Text = cat.Label
	card.Visible = true
	card.Parent = gridPanel
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

	local pad = Instance.new("UIPadding", card)
	pad.PaddingLeft = UDim.new(0, 6)
	pad.PaddingRight = UDim.new(0, 6)
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingBottom = UDim.new(0, 4)

	card.MouseButton1Click:Connect(function()
		gridPanel.Visible = false
		toggleBtn.Text = "☰ МЕНЮ"
		cat.OnClick()
	end)

	menuCards[cat.Key] = card
end

local function isInsideAnyModal(obj)
	local cur = obj.Parent
	while cur and cur ~= playerGui do
		if isModalWindow(cur) then
			return true
		end
		cur = cur.Parent
	end
	return false
end

local function hideOriginalOpenButtons()
	for _, g in ipairs(playerGui:GetChildren()) do
		if g:IsA("ScreenGui") and g ~= dockGui then
			for _, desc in ipairs(g:GetDescendants()) do
				if desc:IsA("TextButton") and desc.Visible and not isInsideAnyModal(desc) then
					local fullTxt = getButtonFullText(desc)
					for _, cat in ipairs(CATEGORIES) do
						for _, pat in ipairs(cat.BtnPatterns) do
							if string.find(fullTxt, pat, 1, true) then
								desc.Visible = false
								if desc.Parent and desc.Parent:IsA("Frame") and not isModalWindow(desc.Parent) then
									desc.Parent.Visible = false
								end
								break
							end
						end
					end
				end
			end
		end
	end
end

task.spawn(function()
	while task.wait(0.25) do
		hideOriginalOpenButtons()
		for k, c in pairs(menuCards) do
			if k == "ADMIN" then
				c.Visible = (player:GetAttribute("IsAdmin") == true)
			else
				c.Visible = true
			end
		end
	end
end)
