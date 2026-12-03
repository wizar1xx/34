local players = game:GetService("Players")
local tweenService = game:GetService("TweenService")

local player = players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local gui = Instance.new("ScreenGui")
gui.Name = "WelcomeGuideGui"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 100
gui.Parent = playerGui

-- Затемняющий фон на весь экран
local backdrop = Instance.new("Frame")
backdrop.Name = "Backdrop"
backdrop.Size = UDim2.new(1, 0, 1, 0)
backdrop.BackgroundColor3 = Color3.fromRGB(10, 14, 24)
backdrop.BackgroundTransparency = 0.25
backdrop.Parent = gui

-- Центральная карточка с инструкцией
local card = Instance.new("Frame")
card.Name = "GuideCard"
card.Size = UDim2.new(0.88, 0, 0.84, 0)
card.Position = UDim2.new(0.5, 0, 0.5, 0)
card.AnchorPoint = Vector2.new(0.5, 0.5)
card.BackgroundColor3 = Color3.fromRGB(22, 27, 42)
card.Parent = backdrop
Instance.new("UICorner", card).CornerRadius = UDim.new(0, 18)

local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MaxSize = Vector2.new(640, 520)
sizeConstraint.MinSize = Vector2.new(300, 280)
sizeConstraint.Parent = card

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(245, 195, 55)
stroke.Thickness = 2.5
stroke.Parent = card

-- Шапка окна
local header = Instance.new("TextLabel")
header.Size = UDim2.new(1, -30, 0, 48)
header.Position = UDim2.new(0, 15, 0, 10)
header.BackgroundTransparency = 1
header.Font = Enum.Font.GothamBlack
header.TextScaled = true
header.TextColor3 = Color3.fromRGB(255, 225, 95)
header.Text = "🏝️ ДОБРО ПОЖАЛОВАТЬ В ИМПЕРИЮ ОСТРОВОВ!"
header.Parent = card

local subHeader = Instance.new("TextLabel")
subHeader.Size = UDim2.new(1, -30, 0, 22)
subHeader.Position = UDim2.new(0, 15, 0, 58)
subHeader.BackgroundTransparency = 1
subHeader.Font = Enum.Font.GothamBold
subHeader.TextSize = 14
subHeader.TextColor3 = Color3.fromRGB(170, 190, 225)
subHeader.Text = "Краткая инструкция, как развиваться и стать самым богатым:"
subHeader.Parent = card

-- Прокручиваемый список шагов (адаптируется под телефоны и ПК)
local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -32, 1, -158)
scroll.Position = UDim2.new(0, 16, 0, 88)
scroll.BackgroundColor3 = Color3.fromRGB(16, 20, 32)
scroll.BackgroundTransparency = 0.35
scroll.BorderSizePixel = 0
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.ScrollBarThickness = 5
scroll.Parent = card
Instance.new("UICorner", scroll).CornerRadius = UDim.new(0, 12)

local sPad = Instance.new("UIPadding", scroll)
sPad.PaddingTop = UDim.new(0, 10)
sPad.PaddingBottom = UDim.new(0, 10)
sPad.PaddingLeft = UDim.new(0, 10)
sPad.PaddingRight = UDim.new(0, 10)

local listLayout = Instance.new("UIListLayout", scroll)
listLayout.Padding = UDim.new(0, 8)

local GUIDE_STEPS = {
	{
		Icon = "💎",
		Title = "1. Собирай и добывай кристаллы",
		Desc = "Наступай на коллектор на своём острове или плыви / прыгай в синий портал у пирса на Центральный Остров, чтобы бить кристаллы киркой!",
		Color = Color3.fromRGB(55, 195, 250)
	},
	{
		Icon = "🏗️",
		Title = "2. Строй и улучшай свой Особняк (24 этапа)",
		Desc = "Наступай на цветные плиты на своём острове — открывай новые комнаты, бассейн, яхту, батут на крышу и собственный вертолёт!",
		Color = Color3.fromRGB(80, 215, 115)
	},
	{
		Icon = "⛏️",
		Title = "3. Прокачивай кирку и скорость",
		Desc = "Улучшай силу удара — твоя кирка будет эволюционировать от каменной до Лазерной Кирки Императора, а при высоком беге появится неоновый след!",
		Color = Color3.fromRGB(255, 195, 65)
	},
	{
		Icon = "🐾",
		Title = "4. Выбивай питомцев и крути Колесо Фортуны",
		Desc = "Открывай яйца на пляже — питомцы дают постоянный бонус к доходу! А на Центральном Острове крути Колесо Фортуны и бей Босса-Метеорита!",
		Color = Color3.fromRGB(195, 110, 255)
	},
	{
		Icon = "♻️",
		Title = "5. Делай Rebirth и выполняй Задания",
		Desc = "Нажми «☰ МЕНЮ» в левом верхнем углу, чтобы забирать награды за задания, вводить промокоды (код START) и управлять питомцами!",
		Color = Color3.fromRGB(255, 115, 115)
	}
}

for _, item in ipairs(GUIDE_STEPS) do
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -6, 0, 68)
	row.BackgroundColor3 = Color3.fromRGB(28, 35, 54)
	row.Parent = scroll
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)

	local iconBox = Instance.new("TextLabel")
	iconBox.Size = UDim2.new(0, 44, 0, 44)
	iconBox.Position = UDim2.new(0, 10, 0.5, -22)
	iconBox.BackgroundColor3 = Color3.fromRGB(20, 25, 40)
	iconBox.Font = Enum.Font.GothamBlack
	iconBox.TextScaled = true
	iconBox.Text = item.Icon
	iconBox.Parent = row
	Instance.new("UICorner", iconBox).CornerRadius = UDim.new(0, 10)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(1, -68, 0, 22)
	titleLbl.Position = UDim2.new(0, 62, 0, 6)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Font = Enum.Font.GothamBlack
	titleLbl.TextSize = 14
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.TextColor3 = item.Color
	titleLbl.Text = item.Title
	titleLbl.Parent = row

	local descLbl = Instance.new("TextLabel")
	descLbl.Size = UDim2.new(1, -68, 0, 36)
	descLbl.Position = UDim2.new(0, 62, 0, 27)
	descLbl.BackgroundTransparency = 1
	descLbl.Font = Enum.Font.GothamMedium
	descLbl.TextSize = 12
	descLbl.TextWrapped = true
	descLbl.TextXAlignment = Enum.TextXAlignment.Left
	descLbl.TextYAlignment = Enum.TextYAlignment.Top
	descLbl.TextColor3 = Color3.fromRGB(225, 232, 245)
	descLbl.Text = item.Desc
	descLbl.Parent = row
end

-- Большая кнопка закрытия снизу
local playBtn = Instance.new("TextButton")
playBtn.Size = UDim2.new(0.75, 0, 0, 46)
playBtn.Position = UDim2.new(0.5, 0, 1, -14)
playBtn.AnchorPoint = Vector2.new(0.5, 1)
playBtn.BackgroundColor3 = Color3.fromRGB(45, 195, 95)
playBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
playBtn.Font = Enum.Font.GothamBlack
playBtn.TextSize = 18
playBtn.Text = "🚀 ПОНЯТНО, ИГРАТЬ!"
playBtn.Parent = card
Instance.new("UICorner", playBtn).CornerRadius = UDim.new(0, 12)

local btnStroke = Instance.new("UIStroke", playBtn)
btnStroke.Color = Color3.fromRGB(255, 255, 255)
btnStroke.Thickness = 1.5

-- Плавное появление карточки при входе
card.Size = UDim2.new(0.7, 0, 0.65, 0)
tweenService:Create(card, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
	Size = UDim2.new(0.88, 0, 0.84, 0)
}):Play()

playBtn.MouseButton1Click:Connect(function()
	gui:Destroy()
end)
