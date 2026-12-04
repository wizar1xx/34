local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")

local sharedFolder = repStorage:FindFirstChild("Shared")
local soundModule = sharedFolder and sharedFolder:FindFirstChild("SoundManager")
local SoundManager = soundModule and require(soundModule) or nil

local function playSfx(name, part)
	if SoundManager then
		SoundManager.Play(name, part)
	end
end

local hub = workspace:WaitForChild("CentralTreasureIsland", 15)
local plaza = hub and hub:FindFirstChild("HubPlaza", 10)
if not plaza then return end

for _, old in ipairs(workspace:GetChildren()) do
	if old.Name == "CenterNewYearTree" then
		old:Destroy()
	end
end

local treeModel = Instance.new("Model", workspace)
treeModel.Name = "CenterNewYearTree"

local baseCF = plaza.CFrame * CFrame.new(0, 0.3, 0)

local function makePart(name, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.Anchored = true
	p.Parent = treeModel
	return p
end

local function makeWedge(name, size, cf, color, mat)
	local w = Instance.new("WedgePart")
	w.Name = name
	w.Size = size
	w.CFrame = cf
	w.Color = color
	w.Material = mat or Enum.Material.SmoothPlastic
	w.Anchored = true
	w.Parent = treeModel
	return w
end

-- 1. Круглый мраморный подиум с золотым бортиком и ствол
makePart("TreePedestal1", Vector3.new(1.0, 21, 21), baseCF * CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(190, 196, 208), Enum.Material.Marble, Enum.PartType.Cylinder)
makePart("TreePedestal2", Vector3.new(0.8, 17, 17), baseCF * CFrame.new(0, 1.3, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(220, 175, 45), Enum.Material.Metal, Enum.PartType.Cylinder)
makePart("TreeTrunk", Vector3.new(25, 2.8, 2.8), baseCF * CFrame.new(0, 13.5, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(92, 56, 30), Enum.Material.Wood, Enum.PartType.Cylinder)

-- 2. Пышные ярусы раскидистых зелёных еловых лап со снегом сверху на каждой ветке
local ORNAMENT_COLORS = {
	Color3.fromRGB(255, 65, 85),
	Color3.fromRGB(55, 210, 255),
	Color3.fromRGB(255, 215, 55),
	Color3.fromRGB(195, 85, 255),
	Color3.fromRGB(85, 245, 125)
}

local bulbs = {}
local totalTiers = 9

for tier = 1, totalTiers do
	local progress = (tier - 1) / (totalTiers - 1)
	local tierY = 4.6 + (tier - 1) * 2.45
	local branchLen = 10.2 * (1 - progress * 0.78)
	local branchWidth = 3.2 * (1 - progress * 0.65)
	local branchCount = math.max(5, 12 - math.floor(tier * 0.7))

	local coreR = branchLen * 1.15
	makePart("PineCore_" .. tier, Vector3.new(2.6, coreR, coreR), baseCF * CFrame.new(0, tierY + 0.5, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(24, 78, 42), Enum.Material.Slate)

	for b = 1, branchCount do
		local ang = math.rad((b - 1) * (360 / branchCount) + tier * 19)
		local dirCF = baseCF * CFrame.new(0, tierY, 0) * CFrame.Angles(0, ang, 0)

		local branchCF = dirCF * CFrame.Angles(math.rad(-22), 0, 0) * CFrame.new(0, 0, branchLen * 0.52)
		local pineColor = (b % 2 == 0) and Color3.fromRGB(28, 92, 48) or Color3.fromRGB(36, 108, 56)
		makeWedge("PineBranch_" .. tier .. "_" .. b, Vector3.new(branchWidth, 1.45, branchLen), branchCF, pineColor, Enum.Material.Slate)

		local snowCF = branchCF * CFrame.new(0, 0.36, -0.15)
		makeWedge("BranchSnow_" .. tier .. "_" .. b, Vector3.new(branchWidth * 0.86, 0.85, branchLen * 0.88), snowCF, Color3.fromRGB(235, 240, 248), Enum.Material.Snow)

		if b % 2 == 1 or tier >= 6 then
			local tipPos = dirCF * CFrame.Angles(math.rad(-22), 0, 0) * CFrame.new(0, -0.35, branchLen * 0.94)
			local col = ORNAMENT_COLORS[(b + tier) % #ORNAMENT_COLORS + 1]
			local bulbSize = math.max(0.55, 0.95 - progress * 0.35)
			local bulb = makePart("TreeBulb", Vector3.new(bulbSize, bulbSize, bulbSize), tipPos, col, Enum.Material.Neon, Enum.PartType.Ball)
			bulb.CanCollide = false
			table.insert(bulbs, bulb)
		end
	end
end

local topConeCF = baseCF * CFrame.new(0, 26.2, 0)
for s = 0, 3 do
	makeWedge("TopSpire_" .. s, Vector3.new(1.8, 3.2, 1.8), topConeCF * CFrame.Angles(0, math.rad(s * 90), 0) * CFrame.new(0, 0, 0.6), Color3.fromRGB(28, 92, 48), Enum.Material.Slate)
end

-- 3. Объёмная многолучевая Золотая Звезда на макушке
local starCF = baseCF * CFrame.new(0, 28.6, 0)
local starParts = {}
for r = 0, 4 do
	local sp = makePart("StarRay_" .. r, Vector3.new(0.65, 3.4, 0.65), starCF * CFrame.Angles(0, 0, math.rad(r * 72)), Color3.fromRGB(255, 220, 65), Enum.Material.Neon)
	sp.CanCollide = false
	table.insert(starParts, {Part = sp, Angle = math.rad(r * 72)})
end
local starCenter = makePart("StarCore", Vector3.new(1.5, 1.5, 1.5), starCF, Color3.fromRGB(255, 235, 110), Enum.Material.Neon, Enum.PartType.Ball)
starCenter.CanCollide = false

local treeLight = Instance.new("PointLight", starCenter)
treeLight.Color = Color3.fromRGB(255, 225, 140)
treeLight.Brightness = 1.6
treeLight.Range = 55

-- 4. Подарки под ёлкой
local giftConfigs = {
	{Off = CFrame.new(-5.8, 2.7, -4.5) * CFrame.Angles(0, 0.4, 0), Size = Vector3.new(2.8, 2.2, 2.8), Box = Color3.fromRGB(215, 55, 70), Rib = Color3.fromRGB(245, 210, 65)},
	{Off = CFrame.new(6.0, 2.6, -4.2) * CFrame.Angles(0, -0.5, 0), Size = Vector3.new(2.5, 2.0, 2.5), Box = Color3.fromRGB(50, 155, 235), Rib = Color3.fromRGB(245, 245, 250)},
	{Off = CFrame.new(-5.4, 2.8, 5.2) * CFrame.Angles(0, 0.8, 0), Size = Vector3.new(3.0, 2.4, 3.0), Box = Color3.fromRGB(155, 75, 235), Rib = Color3.fromRGB(245, 210, 65)},
	{Off = CFrame.new(5.6, 2.5, 5.0) * CFrame.Angles(0, -0.3, 0), Size = Vector3.new(2.4, 1.8, 2.4), Box = Color3.fromRGB(55, 195, 95), Rib = Color3.fromRGB(235, 65, 80)},
	{Off = CFrame.new(0, 2.9, -6.8) * CFrame.Angles(0, 0.2, 0), Size = Vector3.new(3.4, 2.6, 3.0), Box = Color3.fromRGB(235, 180, 45), Rib = Color3.fromRGB(210, 45, 65)}
}

local mainGiftBox = nil
for i, g in ipairs(giftConfigs) do
	local box = makePart("GiftBox_" .. i, g.Size, baseCF * g.Off, g.Box, Enum.Material.SmoothPlastic)
	makePart("Ribbon1_" .. i, Vector3.new(g.Size.X + 0.12, g.Size.Y + 0.12, 0.45), baseCF * g.Off, g.Rib, Enum.Material.Neon)
	makePart("Ribbon2_" .. i, Vector3.new(0.45, g.Size.Y + 0.12, g.Size.Z + 0.12), baseCF * g.Off, g.Rib, Enum.Material.Neon)
	if i == 5 then
		mainGiftBox = box
	end
end

-- 5. Интерактивный Новогодний Подарок (раз в 5 минут)
if mainGiftBox then
	local gui = Instance.new("BillboardGui", mainGiftBox)
	gui.Size = UDim2.new(0, 165, 0, 32)
	gui.StudsOffset = Vector3.new(0, 3.2, 0)
	gui.MaxDistance = 35
	gui.AlwaysOnTop = false

	local lbl = Instance.new("TextLabel", gui)
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.TextStrokeTransparency = 0.15
	lbl.TextColor3 = Color3.fromRGB(255, 230, 95)
	lbl.Text = "🎄 НОВЫЙ ГОД [E]\n(+500 💎 × Rebirth)"

	local prompt = Instance.new("ProximityPrompt", mainGiftBox)
	prompt.ActionText = "Забрать новогодний подарок"
	prompt.ObjectText = "Новогодняя Ёлка"
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = 15

	local giftCd = {}
	prompt.Triggered:Connect(function(player)
		local now = os.time()
		local nextTime = giftCd[player.UserId] or 0
		if now < nextTime then
			lbl.Text = string.format("⏳ Подарок через %d сек", nextTime - now)
			task.delay(2.5, function()
				lbl.Text = "🎄 НОВЫЙ ГОД [E]\n(+500 💎 × Rebirth)"
			end)
			return
		end

		giftCd[player.UserId] = now + 300
		local ls = player:FindFirstChild("leaderstats")
		if ls and ls:FindFirstChild("Crystals") then
			local mult = 1 + ls.Rebirths.Value
			if player:GetAttribute("Has2x") then mult *= 2 end
			ls.Crystals.Value += 500 * mult
		end

		playSfx("Rebirth", mainGiftBox)
		lbl.Text = "🎉 С НОВЫМ ГОДОМ! (+💎)"
		task.delay(3, function()
			lbl.Text = "🎄 НОВЫЙ ГОД [E]\n(+500 💎 × Rebirth)"
		end)
	end)
end

-- 6. Безопасная высадка: если игрок телепортировался в центр ёлки — ставим его прямо перед ёлкой!
local safeArrivalCF = CFrame.lookAt((baseCF * CFrame.new(0, 4.0, -14.5)).Position, (baseCF * CFrame.new(0, 4.0, 0)).Position)

task.spawn(function()
	while treeModel.Parent do
		for _, p in ipairs(players:GetPlayers()) do
			local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if root then
				local flatDist = (Vector3.new(root.Position.X, 0, root.Position.Z) - Vector3.new(baseCF.Position.X, 0, baseCF.Position.Z)).Magnitude
				if flatDist < 10.5 and math.abs(root.Position.Y - baseCF.Position.Y) < 16 then
					root.CFrame = safeArrivalCF
				end
			end
		end
		task.wait(0.1)
	end
end)

-- 7. Вращение звезды и переливание гирлянд
task.spawn(function()
	local step = 0
	while treeModel.Parent do
		step += 1
		local spinY = math.rad(step * 3)
		for _, s in ipairs(starParts) do
			s.Part.CFrame = starCF * CFrame.Angles(0, spinY, s.Angle)
		end

		if step % 6 == 0 then
			for i, b in ipairs(bulbs) do
				b.Color = ORNAMENT_COLORS[(i + math.floor(step / 6)) % #ORNAMENT_COLORS + 1]
			end
		end
		task.wait(0.05)
	end
end)
