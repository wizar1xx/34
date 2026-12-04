local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")
local lighting = game:GetService("Lighting")
local soundService = game:GetService("SoundService")

local player = players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

for _, old in ipairs(playerGui:GetChildren()) do
	if old.Name == "UnifiedMenuDock" then
		old:Destroy()
	end
end

local dockGui = Instance.new("ScreenGui")
dockGui.Name = "UnifiedMenuDock"
dockGui.ResetOnSpawn = false
dockGui.DisplayOrder = 999
dockGui.IgnoreGuiInset = true
dockGui.Parent = playerGui

local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "MenuToggleBtn"
toggleBtn.Size = UDim2.new(0, 114, 0, 36)
toggleBtn.Position = UDim2.new(0, 14, 0, 108)
toggleBtn.BackgroundColor3 = Color3.fromRGB(28, 34, 52)
toggleBtn.TextColor3 = Color3.fromRGB(255, 225, 95)
toggleBtn.Font = Enum.Font.GothamBlack
toggleBtn.TextSize = 14
toggleBtn.Text = "☰ МЕНЮ"
toggleBtn.ZIndex = 50
toggleBtn.Parent = dockGui
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 10)

local tStroke = Instance.new("UIStroke")
tStroke.Color = Color3.fromRGB(245, 195, 55)
tStroke.Thickness = 1.5
tStroke.Parent = toggleBtn

local gridPanel = Instance.new("Frame")
gridPanel.Name = "MenuGrid"
gridPanel.Size = UDim2.new(0, 250, 0, 274)
gridPanel.Position = UDim2.new(0, 14, 0, 150)
gridPanel.BackgroundColor3 = Color3.fromRGB(20, 24, 38)
gridPanel.BackgroundTransparency = 0.05
gridPanel.Visible = false
gridPanel.ZIndex = 49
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
grid.CellSize = UDim2.new(0, 113, 0, 31)
grid.CellPadding = UDim2.new(0, 8, 0, 6)
grid.SortOrder = Enum.SortOrder.LayoutOrder
grid.Parent = gridPanel

local toggleDebounce = false
local function onToggleMenu()
	if toggleDebounce then return end
	toggleDebounce = true
	gridPanel.Visible = not gridPanel.Visible
	toggleBtn.Text = gridPanel.Visible and "✖ ЗАКРЫТЬ" or "☰ МЕНЮ"
	task.delay(0.15, function()
		toggleDebounce = false
	end)
end

toggleBtn.Activated:Connect(onToggleMenu)
toggleBtn.MouseButton1Click:Connect(onToggleMenu)

local MODAL_GUIS = {
	"AdminScreenGui",
	"BoatShopGui",
	"DailyRewardsGui",
	"PlayerGiftGui",
	"RankTitlesGui",
	"PlaytimeRewardsGui",
	"PetInventoryGui",
	"QuestSystemGui",
	"PromoCodesGui",
	"ShopScreenGui"
}

local function closeAllModals()
	for _, g in ipairs(playerGui:GetChildren()) do
		if g:IsA("ScreenGui") and table.find(MODAL_GUIS, g.Name) then
			for _, child in ipairs(g:GetChildren()) do
				if child:IsA("Frame") and (child.Size.X.Offset >= 180 or child.Size.X.Scale >= 0.25) then
					child.Visible = false
				end
			end
		end
	end
end

local function openExactGui(targetGuiName, syncRemoteName, syncArg)
	closeAllModals()

	if syncRemoteName then
		local rem = repStorage:FindFirstChild(syncRemoteName)
		if rem and rem:IsA("RemoteEvent") then
			rem:FireServer(syncArg)
		end
	end

	local g = playerGui:FindFirstChild(targetGuiName)
	if g and g:IsA("ScreenGui") then
		g.Enabled = true
		for _, child in ipairs(g:GetChildren()) do
			if child:IsA("Frame") and (child.Size.X.Offset >= 180 or child.Size.X.Scale >= 0.25) then
				child.Visible = true
			end
		end
	end
end
local lowGraphics = false
local muted = false
local titlesHidden = false

local CATEGORIES = {
	{
		Key = "HOME",
		Label = "🏠 НА ОСТРОВ",
		Color = Color3.fromRGB(35, 145, 225),
		BtnPatterns = {"ОСТРОВ", "Остров", "ДОМ"},
		OnClick = function()
			closeAllModals()
			local tp = repStorage:FindFirstChild("TeleportHomeEvent")
			if tp and tp:IsA("RemoteEvent") then tp:FireServer() end
		end
	},
	{
		Key = "PETS",
		Label = "🐾 ПИТОМЦЫ",
		Color = Color3.fromRGB(45, 65, 95),
		BtnPatterns = {"ПИТОМ", "Питом"},
		OnClick = function() openExactGui("PetInventoryGui", "PetInventoryEvent", "RequestSync") end
	},
	{
		Key = "QUEST",
		Label = "🎯 ЗАДАНИЯ",
		Color = Color3.fromRGB(230, 155, 35),
		BtnPatterns = {"ЗАДАНИЯ", "Задания", "КВЕСТ"},
		OnClick = function() openExactGui("QuestSystemGui", "QuestSystemEvent", "Request") end
	},
	{
		Key = "RANKS",
		Label = "👑 ТИТУЛЫ",
		Color = Color3.fromRGB(220, 155, 30),
		BtnPatterns = {"ТИТУЛ", "Титул"},
		OnClick = function() openExactGui("RankTitlesGui", "RankSystemEvent", "Request") end
	},
	{
		Key = "SHOP",
		Label = "💎 МАГАЗИН",
		Color = Color3.fromRGB(235, 185, 35),
		BtnPatterns = {"МАГАЗИН", "Магазин"},
		OnClick = function() openExactGui("ShopScreenGui") end
	},
	{
		Key = "BOAT",
		Label = "⛵ ЛОДКИ",
		Color = Color3.fromRGB(45, 165, 220),
		BtnPatterns = {"ЛОДК", "Лодк"},
		OnClick = function() openExactGui("BoatShopGui") end
	},
	{
		Key = "DAILY",
		Label = "🎁 НАГРАДЫ",
		Color = Color3.fromRGB(145, 70, 230),
		BtnPatterns = {"НАГРАД", "Наград", "БОНУС", "Бонус"},
		OnClick = function() openExactGui("DailyRewardsGui") end
	},
	{
		Key = "PLAYTIME",
		Label = "⏳ ПРИЗЫ",
		Color = Color3.fromRGB(45, 165, 215),
		BtnPatterns = {"ПРИЗЫ", "Призы"},
		OnClick = function() openExactGui("PlaytimeRewardsGui", "PlaytimeRewardEvent", "Request") end
	},
	{
		Key = "CODES",
		Label = "🎟️ КОДЫ",
		Color = Color3.fromRGB(65, 135, 235),
		BtnPatterns = {"КОД", "Код"},
		OnClick = function() openExactGui("PromoCodesGui") end
	},
	{
		Key = "GIFT",
		Label = "🤝 ПОДАРИТЬ",
		Color = Color3.fromRGB(40, 175, 95),
		BtnPatterns = {"ПОДАРИТЬ", "Подарить"},
		OnClick = function() openExactGui("PlayerGiftGui") end
	},
	{
		Key = "FPS",
		Label = "⚡ FPS: НОРМА",
		Color = Color3.fromRGB(55, 85, 75),
		BtnPatterns = {},
		OnClick = function(btn)
			lowGraphics = not lowGraphics
			lighting.GlobalShadows = not lowGraphics
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
					obj.Enabled = not lowGraphics
				end
			end
			btn.Text = lowGraphics and "⚡ FPS: БУСТ" or "⚡ FPS: НОРМА"
			btn.BackgroundColor3 = lowGraphics and Color3.fromRGB(45, 165, 95) or Color3.fromRGB(55, 85, 75)
		end
	},
	{
		Key = "AUDIO",
		Label = "🔊 ЗВУК: ВКЛ",
		Color = Color3.fromRGB(60, 75, 105),
		BtnPatterns = {},
		OnClick = function(btn)
			muted = not muted
			for _, s in ipairs(soundService:GetDescendants()) do
				if s:IsA("Sound") then s.Volume = muted and 0 or 0.5 end
			end
			for _, s in ipairs(workspace:GetDescendants()) do
				if s:IsA("Sound") then s.Volume = muted and 0 or 0.5 end
			end
			btn.Text = muted and "🔇 ЗВУК: ВЫКЛ" or "🔊 ЗВУК: ВКЛ"
			btn.BackgroundColor3 = muted and Color3.fromRGB(140, 55, 65) or Color3.fromRGB(60, 75, 105)
		end
	},
	{
		Key = "TITLES_VIS",
		Label = "🏷️ НИКИ: ВКЛ",
		Color = Color3.fromRGB(70, 80, 110),
		BtnPatterns = {},
		OnClick = function(btn)
			titlesHidden = not titlesHidden
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("BillboardGui") and obj.Name == "RankTitleGui" then
					obj.Enabled = not titlesHidden
				end
			end
			btn.Text = titlesHidden and "🏷️ НИКИ: ВЫКЛ" or "🏷️ НИКИ: ВКЛ"
			btn.BackgroundColor3 = titlesHidden and Color3.fromRGB(145, 60, 70) or Color3.fromRGB(70, 80, 110)
		end
	},
	{
		Key = "ADMIN",
		Label = "🛡️ АДМИН",
		Color = Color3.fromRGB(200, 40, 50),
		BtnPatterns = {"АДМИН", "Админ"},
		OnClick = function() openExactGui("AdminScreenGui") end
	}
}

local menuCards = {}
local validCardNames = {}
local clickLock = false

for idx, cat in ipairs(CATEGORIES) do
	local cardName = "MenuCard_" .. cat.Key
	validCardNames[cardName] = true

	local card = Instance.new("TextButton")
	card.Name = cardName
	card.LayoutOrder = idx
	card.BackgroundColor3 = cat.Color
	card.TextColor3 = Color3.fromRGB(255, 255, 255)
	card.Font = Enum.Font.GothamBlack
	card.TextScaled = true
	card.Text = cat.Label
	card.Visible = true
	card.ZIndex = 50
	card.Parent = gridPanel
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 8)

	local pad = Instance.new("UIPadding", card)
	pad.PaddingLeft = UDim.new(0, 6)
	pad.PaddingRight = UDim.new(0, 6)
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingBottom = UDim.new(0, 4)

	local function handleCardClick()
		if clickLock then return end
		clickLock = true
		cat.OnClick(card)
		task.delay(0.18, function()
			clickLock = false
		end)
	end

	card.Activated:Connect(handleCardClick)
	card.MouseButton1Click:Connect(handleCardClick)

	menuCards[cat.Key] = card
end

local function hideOriginalOpenButtons()
	for _, g in ipairs(playerGui:GetChildren()) do
		if g:IsA("ScreenGui") and g ~= dockGui then
			for _, child in ipairs(g:GetChildren()) do
				if child:IsA("TextButton") and child.Visible then
					for _, cat in ipairs(CATEGORIES) do
						for _, pat in ipairs(cat.BtnPatterns) do
							if string.find(child.Text, pat, 1, true) then
								child.Visible = false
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
	while task.wait(0.3) do
		hideOriginalOpenButtons()

		for _, ch in ipairs(gridPanel:GetChildren()) do
			if ch:IsA("TextButton") and not validCardNames[ch.Name] then
				ch:Destroy()
			end
		end

		for k, c in pairs(menuCards) do
			if k == "ADMIN" then
				c.Visible = (player:GetAttribute("IsAdmin") == true)
			else
				c.Visible = true
			end
		end

		if titlesHidden then
			for _, obj in ipairs(workspace:GetDescendants()) do
				if obj:IsA("BillboardGui") and obj.Name == "RankTitleGui" then
					obj.Enabled = false
				end
			end
		end
	end
end)
