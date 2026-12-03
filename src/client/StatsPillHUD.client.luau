local players = game:GetService("Players")
local tweenService = game:GetService("TweenService")

local player = players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("StatsPillHUD")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "StatsPillHUD"
gui.ResetOnSpawn = false
gui.DisplayOrder = 15
gui.Parent = playerGui

local container = Instance.new("Frame")
container.Name = "RightStatsColumn"
container.Size = UDim2.new(0, 224, 0, 185)
container.Position = UDim2.new(1, -236, 0, 54)
container.BackgroundTransparency = 1
container.Parent = gui

local layout = Instance.new("UIListLayout", container)
layout.Padding = UDim.new(0, 12)
layout.HorizontalAlignment = Enum.HorizontalAlignment.Right

local function addGlossAndGradient(frame, c1, c2, rot)
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new(c1, c2)
	grad.Rotation = rot or 90
	grad.Parent = frame
end

local function makeRichPill(iconText, badgeC1, badgeC2, strokeColor, subTitleText, textColor, initialText)
	-- Внешняя теневая подложка
	local pill = Instance.new("Frame")
	pill.Size = UDim2.new(0, 218, 0, 46)
	pill.BackgroundColor3 = Color3.fromRGB(18, 22, 36)
	pill.BackgroundTransparency = 0.05
	pill.Parent = container
	Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)
	addGlossAndGradient(pill, Color3.fromRGB(32, 38, 60), Color3.fromRGB(14, 17, 28), 90)

	local stroke = Instance.new("UIStroke", pill)
	stroke.Color = strokeColor
	stroke.Thickness = 2
	stroke.Transparency = 0.25

	-- Внутренняя светлая рамка-блик
	local innerRim = Instance.new("Frame")
	innerRim.Size = UDim2.new(1, -4, 1, -4)
	innerRim.Position = UDim2.new(0, 2, 0, 2)
	innerRim.BackgroundTransparency = 1
	innerRim.Parent = pill
	Instance.new("UICorner", innerRim).CornerRadius = UDim.new(1, 0)

	local innerStroke = Instance.new("UIStroke", innerRim)
	innerStroke.Color = Color3.fromRGB(255, 255, 255)
	innerStroke.Thickness = 1
	innerStroke.Transparency = 0.86

	-- Объёмный круглый медальон слева с градиентом и бликом
	local badge = Instance.new("Frame")
	badge.Size = UDim2.new(0, 40, 0, 40)
	badge.Position = UDim2.new(0, 3, 0.5, -20)
	badge.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	badge.Parent = pill
	Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0)
	addGlossAndGradient(badge, badgeC1, badgeC2, 45)

	local bStroke = Instance.new("UIStroke", badge)
	bStroke.Color = Color3.fromRGB(255, 255, 255)
	bStroke.Thickness = 1.8
	bStroke.Transparency = 0.2

	-- Верхний глянцевый блик на кружке
	local gloss = Instance.new("Frame")
	gloss.Size = UDim2.new(0.75, 0, 0.4, 0)
	gloss.Position = UDim2.new(0.125, 0, 0.06, 0)
	gloss.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	gloss.BackgroundTransparency = 0.72
	gloss.BorderSizePixel = 0
	gloss.Parent = badge
	Instance.new("UICorner", gloss).CornerRadius = UDim.new(1, 0)

	local icon = Instance.new("TextLabel")
	icon.Size = UDim2.new(0.84, 0, 0.84, 0)
	icon.Position = UDim2.new(0.08, 0, 0.08, 0)
	icon.BackgroundTransparency = 1
	icon.TextScaled = true
	icon.Font = Enum.Font.GothamBlack
	icon.TextColor3 = Color3.fromRGB(255, 255, 255)
	icon.Text = iconText
	icon.ZIndex = 2
	icon.Parent = badge

	-- Мелкий заголовок категории сверху справа от иконки
	local catLbl = Instance.new("TextLabel")
	catLbl.Size = UDim2.new(1, -56, 0, 13)
	catLbl.Position = UDim2.new(0, 50, 0, 4)
	catLbl.BackgroundTransparency = 1
	catLbl.TextXAlignment = Enum.TextXAlignment.Left
	catLbl.Font = Enum.Font.GothamBold
	catLbl.TextSize = 10
	catLbl.TextColor3 = Color3.fromRGB(165, 180, 210)
	catLbl.Text = subTitleText
	catLbl.Parent = pill

	-- Основное крупное число
	local valLbl = Instance.new("TextLabel")
	valLbl.Size = UDim2.new(1, -56, 0, 24)
	valLbl.Position = UDim2.new(0, 50, 0, 17)
	valLbl.BackgroundTransparency = 1
	valLbl.TextXAlignment = Enum.TextXAlignment.Left
	valLbl.Font = Enum.Font.GothamBlack
	valLbl.TextSize = 17
	valLbl.TextColor3 = textColor
	valLbl.TextStrokeTransparency = 0.25
	valLbl.Text = initialText
	valLbl.Parent = pill

	return pill, valLbl, badge
end

-- 1. КАПСУЛА КРИСТАЛЛОВ + БЕЙДЖ ДОХОДА В СЕКУНДУ
local crystalPill, crystalLbl, crystalBadge = makeRichPill(
	"💎",
	Color3.fromRGB(65, 215, 255),
	Color3.fromRGB(25, 120, 220),
	Color3.fromRGB(55, 195, 250),
	"БАЛАНС КРИСТАЛЛОВ",
	Color3.fromRGB(100, 245, 135),
	"0 💎"
)

-- Аккуратный мини-бейдж прироста в секунду в правом верхнем углу капсулы
local rateBadge = Instance.new("Frame")
rateBadge.Size = UDim2.new(0, 86, 0, 18)
rateBadge.Position = UDim2.new(1, -92, 0, -7)
rateBadge.BackgroundColor3 = Color3.fromRGB(28, 145, 75)
rateBadge.Parent = crystalPill
Instance.new("UICorner", rateBadge).CornerRadius = UDim.new(1, 0)

local rStroke = Instance.new("UIStroke", rateBadge)
rStroke.Color = Color3.fromRGB(120, 255, 165)
rStroke.Thickness = 1.2

local rateLbl = Instance.new("TextLabel")
rateLbl.Size = UDim2.new(1, -6, 1, 0)
rateLbl.Position = UDim2.new(0, 3, 0, 0)
rateLbl.BackgroundTransparency = 1
rateLbl.Font = Enum.Font.GothamBlack
rateLbl.TextScaled = true
rateLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
rateLbl.Text = "+0 💎/s"
rateLbl.Parent = rateBadge

-- 2. КАПСУЛА СИЛЫ КИРКИ + МНОЖИТЕЛЬ
local powerPill, powerLbl = makeRichPill(
	"⛏️",
	Color3.fromRGB(255, 105, 85),
	Color3.fromRGB(185, 35, 50),
	Color3.fromRGB(245, 95, 95),
	"СИЛА ДОБЫЧИ",
	Color3.fromRGB(255, 210, 75),
	"1 Power"
)

local multChip = Instance.new("TextLabel")
multChip.Size = UDim2.new(0, 56, 0, 18)
multChip.Position = UDim2.new(1, -64, 0.5, -9)
multChip.BackgroundColor3 = Color3.fromRGB(45, 35, 65)
multChip.Font = Enum.Font.GothamBlack
multChip.TextSize = 11
multChip.TextColor3 = Color3.fromRGB(235, 175, 255)
multChip.Text = "1.0x"
multChip.Parent = powerPill
Instance.new("UICorner", multChip).CornerRadius = UDim.new(1, 0)

-- 3. ДЕТАЛИЗИРОВАННАЯ ШКАЛА УРОВНЯ И XP С ЗВЕЗДОЙ
local xpContainer = Instance.new("Frame")
xpContainer.Size = UDim2.new(0, 218, 0, 32)
xpContainer.BackgroundColor3 = Color3.fromRGB(16, 20, 32)
xpContainer.Parent = container
Instance.new("UICorner", xpContainer).CornerRadius = UDim.new(1, 0)

local xpStroke = Instance.new("UIStroke", xpContainer)
xpStroke.Color = Color3.fromRGB(75, 210, 110)
xpStroke.Thickness = 2
xpStroke.Transparency = 0.25

-- Полоса прогресса с градиентом
local xpFill = Instance.new("Frame")
xpFill.Size = UDim2.new(0.2, 0, 1, -4)
xpFill.Position = UDim2.new(0, 2, 0, 2)
xpFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
xpFill.Parent = xpContainer
Instance.new("UICorner", xpFill).CornerRadius = UDim.new(1, 0)
addGlossAndGradient(xpFill, Color3.fromRGB(95, 235, 120), Color3.fromRGB(35, 165, 75), 90)

-- Блик на полоске XP
local xpGloss = Instance.new("Frame")
xpGloss.Size = UDim2.new(1, -8, 0.4, 0)
xpGloss.Position = UDim2.new(0, 4, 0, 2)
xpGloss.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
xpGloss.BackgroundTransparency = 0.75
xpGloss.BorderSizePixel = 0
xpGloss.Parent = xpFill
Instance.new("UICorner", xpGloss).CornerRadius = UDim.new(1, 0)

local xpLbl = Instance.new("TextLabel")
xpLbl.Size = UDim2.new(1, -12, 1, 0)
xpLbl.Position = UDim2.new(0, 6, 0, 0)
xpLbl.BackgroundTransparency = 1
xpLbl.Font = Enum.Font.GothamBlack
xpLbl.TextSize = 13
xpLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
xpLbl.TextStrokeTransparency = 0.2
xpLbl.Text = "⭐ Lv 1  (0 / 15 XP)"
xpLbl.ZIndex = 3
xpLbl.Parent = xpContainer

local function formatShort(n)
	if n >= 1e9 then return string.format("%.2fB", n / 1e9) end
	if n >= 1e6 then return string.format("%.2fM", n / 1e6) end
	if n >= 1e3 then return string.format("%.1fK", n / 1e3) end
	return tostring(n)
end

local lastCrystals = 0
task.spawn(function()
	local ls = player:WaitForChild("leaderstats", 15)
	local st = player:WaitForChild("Stats", 15)
	if not ls then return end

	local crVal = ls:WaitForChild("Crystals", 10)
	local rbVal = ls:WaitForChild("Rebirths", 10)
	local pwVal = st and st:WaitForChild("ToolPower", 10)
	local blVal = st and st:WaitForChild("BuiltCount", 10)
	local spVal = st and st:WaitForChild("SpeedLevel", 10)

	lastCrystals = crVal and crVal.Value or 0

	while task.wait(1) do
		local curCr = crVal and crVal.Value or 0
		local diff = curCr - lastCrystals
		lastCrystals = curCr

		crystalLbl.Text = formatShort(curCr) .. " 💎"
		if diff > 0 then
			rateLbl.Text = "+" .. formatShort(diff) .. " 💎/s"
			rateBadge.BackgroundColor3 = Color3.fromRGB(28, 155, 80)
			-- Лёгкая пульсация иконки кристалла при доходе
			tweenService:Create(crystalBadge, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 44, 0, 44), Position = UDim2.new(0, 1, 0.5, -22)}):Play()
			task.delay(0.16, function()
				tweenService:Create(crystalBadge, TweenInfo.new(0.2), {Size = UDim2.new(0, 40, 0, 40), Position = UDim2.new(0, 3, 0.5, -20)}):Play()
			end)
		else
			rateLbl.Text = "+0 💎/s"
			rateBadge.BackgroundColor3 = Color3.fromRGB(45, 55, 75)
		end

		local pwr = pwVal and pwVal.Value or 1
		local reb = rbVal and rbVal.Value or 0
		powerLbl.Text = pwr .. " Power"

		-- Считаем общий множитель (Rebirth + Питомец + Титул + VIP)
		local petB = player:GetAttribute("PetBonus") or 0
		local rankB = player:GetAttribute("RankBonus") or 0
		local totalMult = (1 + reb) * (1 + petB + rankB) * (player:GetAttribute("Has2x") and 2 or 1)
		multChip.Text = string.format("%.1fx", totalMult)

		local built = blVal and blVal.Value or 0
		local spd = spVal and spVal.Value or 1
		local totalXp = built * 5 + (pwr - 1) * 3 + (spd - 1) * 2 + reb * 25

		local level = math.floor(totalXp / 15) + 1
		local curXp = totalXp % 15
		xpLbl.Text = string.format("⭐ Lv %d  (%d / 15 XP)", level, curXp)
		tweenService:Create(xpFill, TweenInfo.new(0.35), {Size = UDim2.new(math.max(0.08, curXp / 15), -4, 1, -4)}):Play()
	end
end)
