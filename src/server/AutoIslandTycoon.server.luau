local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")
local dataStoreService = game:GetService("DataStoreService")

local islandStore = dataStoreService:GetDataStore("IslandEmpire_Buildings_v1")

local sharedFolder = repStorage:FindFirstChild("Shared")
local soundModule = sharedFolder and sharedFolder:FindFirstChild("SoundManager")
local SoundManager = soundModule and require(soundModule) or nil

local function playSfx(name, part, color)
	if SoundManager then
		SoundManager.Play(name, part, color)
	end
end

local function detectWaterY(x, z)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = {workspace.Terrain}
	params.IgnoreWater = false

	local res = workspace:Raycast(Vector3.new(x or 450, 120, z or 450), Vector3.new(0, -280, 0), params)
	if res and res.Material == Enum.Material.Water then
		return res.Position.Y
	end
	return 0
end

local WATER_Y = detectWaterY(450, 450)

local SLOT_COORDS = {
	Vector3.new(520, WATER_Y, 0),
	Vector3.new(-520, WATER_Y, 0),
	Vector3.new(0, WATER_Y, 520),
	Vector3.new(0, WATER_Y, -520),
	Vector3.new(400, WATER_Y, 400),
	Vector3.new(-400, WATER_Y, -400)
}

local occupiedSlots = {}
local playerIslands = {}
local playerStageProgress = {}

local function makePart(parent, name, size, cframe, color, material, transparency)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.Transparency = transparency or 0
	p.CanCollide = (p.Transparency < 1)
	p.Parent = parent
	return p
end

local function setLabel(part, text, color, offsetY, maxDist)
	local gui = part:FindFirstChildOfClass("BillboardGui") or Instance.new("BillboardGui")
	gui.Size = UDim2.new(0, 220, 0, 48)
	gui.StudsOffset = Vector3.new(0, offsetY or 3.2, 0)
	gui.MaxDistance = maxDist or 55
	gui.AlwaysOnTop = true
	gui.Parent = part

	local lbl = gui:FindFirstChildOfClass("TextLabel") or Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.TextStrokeTransparency = 0.15
	lbl.TextColor3 = color or Color3.fromRGB(255, 255, 255)
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.Text = text
	lbl.Parent = gui
end

local function buildLushPalm(parent, baseCFrame)
	local curCF = baseCFrame
	for seg = 1, 5 do
		curCF = curCF * CFrame.new(0, 2.8, 0) * CFrame.Angles(math.rad(4), 0, math.rad(3))
		makePart(parent, "Trunk_" .. seg, Vector3.new(1.8 - seg * 0.1, 3.2, 1.8 - seg * 0.1), curCF, Color3.fromRGB(115, 72, 42), Enum.Material.Wood)
	end
	local topCF = curCF * CFrame.new(0, 1.5, 0)
	for leaf = 0, 5 do
		local ang = math.rad(leaf * 60)
		makePart(parent, "Leaf1_" .. leaf, Vector3.new(7, 0.4, 2.6), topCF * CFrame.Angles(0, ang, math.rad(18)) * CFrame.new(3.2, 0, 0), Color3.fromRGB(45, 165, 55), Enum.Material.Grass)
		makePart(parent, "Leaf2_" .. leaf, Vector3.new(6, 0.35, 2.2), topCF * CFrame.Angles(0, ang, math.rad(38)) * CFrame.new(8.5, -1.8, 0), Color3.fromRGB(60, 185, 65), Enum.Material.Grass)
	end
end

local function buildTree(parent, cf)
	makePart(parent, "TreeTrunk", Vector3.new(2, 9, 2), cf * CFrame.new(0, 4.5, 0), Color3.fromRGB(105, 68, 38), Enum.Material.Wood)
	makePart(parent, "CrownLow", Vector3.new(12, 4, 12), cf * CFrame.new(0, 9.5, 0), Color3.fromRGB(45, 150, 55), Enum.Material.Grass)
	makePart(parent, "CrownMid", Vector3.new(9, 4, 9), cf * CFrame.new(0, 12.5, 0), Color3.fromRGB(55, 170, 65), Enum.Material.Grass)
	makePart(parent, "CrownTop", Vector3.new(5, 3, 5), cf * CFrame.new(0, 15, 0), Color3.fromRGB(65, 185, 75), Enum.Material.Grass)
end

local function buildRock(parent, cf, size)
	return makePart(parent, "Rock", size, cf * CFrame.Angles(math.rad(12), math.rad(25), math.rad(-8)), Color3.fromRGB(115, 120, 128), Enum.Material.Slate)
end
local function createFullIsland(owner, originPos, savedStage)
	local localWaterY = detectWaterY(originPos.X, originPos.Z)
	originPos = Vector3.new(originPos.X, localWaterY, originPos.Z)

	local island = Instance.new("Model")
	island.Name = "Island_" .. owner.Name
	island.Parent = workspace

	local lookAtCenter = CFrame.lookAt(originPos, Vector3.new(0, originPos.Y, 0))

	makePart(island, "BeachBase", Vector3.new(196, 3, 196), lookAtCenter * CFrame.new(0, 0.4, 0), Color3.fromRGB(238, 214, 145), Enum.Material.Sand)
	makePart(island, "BeachInner", Vector3.new(182, 2, 182), lookAtCenter * CFrame.new(0, 1.6, 0), Color3.fromRGB(242, 220, 155), Enum.Material.Sand)
	makePart(island, "GrassTier1", Vector3.new(166, 2, 166), lookAtCenter * CFrame.new(0, 2.8, 0), Color3.fromRGB(68, 178, 72), Enum.Material.Grass)
	makePart(island, "GrassTier2", Vector3.new(140, 1.5, 140), lookAtCenter * CFrame.new(0, 3.8, 10), Color3.fromRGB(58, 165, 65), Enum.Material.Grass)

	buildRock(island, lookAtCenter * CFrame.new(-82, 2, -76), Vector3.new(18, 12, 15))
	buildRock(island, lookAtCenter * CFrame.new(80, 2, -74), Vector3.new(16, 10, 18))
	buildRock(island, lookAtCenter * CFrame.new(-78, 2, 78), Vector3.new(20, 14, 16))
	buildRock(island, lookAtCenter * CFrame.new(82, 2, 76), Vector3.new(17, 11, 18))

	buildLushPalm(island, lookAtCenter * CFrame.new(-68, 3.5, -64))
	buildLushPalm(island, lookAtCenter * CFrame.new(68, 3.5, -64))
	buildLushPalm(island, lookAtCenter * CFrame.new(-70, 3.5, 66))
	buildLushPalm(island, lookAtCenter * CFrame.new(70, 3.5, 66))
	buildTree(island, lookAtCenter * CFrame.new(-64, 4.5, 10))
	buildTree(island, lookAtCenter * CFrame.new(66, 4.5, -18))
	buildTree(island, lookAtCenter * CFrame.new(64, 4.5, 42))

	-- Тропический пруд с мостиком в левой части парка
	local pondCF = lookAtCenter * CFrame.new(-48, 4.4, -46)
	makePart(island, "PondRim", Vector3.new(26, 0.8, 20), pondCF, Color3.fromRGB(130, 135, 142), Enum.Material.Cobblestone)
	makePart(island, "PondWater", Vector3.new(22, 0.9, 16), pondCF * CFrame.new(0, 0.1, 0), Color3.fromRGB(45, 165, 230), Enum.Material.Glass, 0.25)
	makePart(island, "PondBridge", Vector3.new(5, 0.6, 22), pondCF * CFrame.new(0, 0.7, 0), Color3.fromRGB(135, 88, 48), Enum.Material.WoodPlanks)

	-- Дорожки и аккуратные уличные фонари (без шариков)
	makePart(island, "MainPath", Vector3.new(11, 0.4, 62), lookAtCenter * CFrame.new(0, 3.9, -62), Color3.fromRGB(165, 155, 140), Enum.Material.Cobblestone)
	makePart(island, "SidePath", Vector3.new(82, 0.35, 8), lookAtCenter * CFrame.new(-8, 4.55, -34), Color3.fromRGB(165, 155, 140), Enum.Material.Cobblestone)
	for side = -1, 1, 2 do
		for zOff = -82, -40, 20 do
			makePart(island, "LampPost", Vector3.new(0.6, 6.5, 0.6), lookAtCenter * CFrame.new(side * 6.5, 7, zOff), Color3.fromRGB(45, 50, 60), Enum.Material.Metal)
			makePart(island, "LampCap", Vector3.new(1.8, 0.4, 1.8), lookAtCenter * CFrame.new(side * 6.5, 11.2, zOff), Color3.fromRGB(45, 50, 60), Enum.Material.Metal)
			makePart(island, "LampGlass", Vector3.new(1.3, 1.3, 1.3), lookAtCenter * CFrame.new(side * 6.5, 10.4, zOff), Color3.fromRGB(255, 225, 130), Enum.Material.Neon)
		end
	end

	-- Пирс и голубая кнопка спуска лодки
	makePart(island, "Pier", Vector3.new(12, 1, 34), lookAtCenter * CFrame.new(0, 2.8, -104), Color3.fromRGB(135, 88, 48), Enum.Material.WoodPlanks)
	local boatPad = makePart(island, "BoatSpawner", Vector3.new(8, 0.6, 8), lookAtCenter * CFrame.new(0, 3.5, -112), Color3.fromRGB(0, 185, 255), Enum.Material.Neon)
	setLabel(boatPad, "⛵ СПУСТИТЬ ЛОДКУ", Color3.fromRGB(120, 230, 255), 3.2, 65)

	-- Киоск Магазина Лодок
	local shopPos = lookAtCenter * CFrame.new(28, 3.8, -70)
	local counter = makePart(island, "ShopCounter", Vector3.new(13, 3.6, 5.5), shopPos * CFrame.new(0, 1.8, 0), Color3.fromRGB(145, 92, 48), Enum.Material.WoodPlanks)
	makePart(island, "ShopPillar1", Vector3.new(0.9, 8, 0.9), shopPos * CFrame.new(-6, 4, -2.2), Color3.fromRGB(110, 70, 35), Enum.Material.Wood)
	makePart(island, "ShopPillar2", Vector3.new(0.9, 8, 0.9), shopPos * CFrame.new(6, 4, -2.2), Color3.fromRGB(110, 70, 35), Enum.Material.Wood)
	local roof = makePart(island, "ShopRoof", Vector3.new(14.5, 1, 8), shopPos * CFrame.new(0, 8.2, 0) * CFrame.Angles(math.rad(12), 0, 0), Color3.fromRGB(35, 175, 95), Enum.Material.SmoothPlastic)
	setLabel(roof, "⛵ МАГАЗИН ЛОДОК [E]", Color3.fromRGB(110, 255, 170), 2.5, 50)

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "BoatShopPrompt"
	prompt.ActionText = "Открыть магазин"
	prompt.ObjectText = "Магазин лодок"
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = 15
	prompt.Parent = counter

	local sign = makePart(island, "OwnerSign", Vector3.new(18, 1.3, 1), lookAtCenter * CFrame.new(-28, 8.5, -70), Color3.fromRGB(255, 200, 0), Enum.Material.Neon)
	setLabel(sign, "🏝️ ИМПЕРИЯ: " .. owner.Name, Color3.fromRGB(255, 235, 110), 1.8, 70)
	local spawnPt = makePart(island, "SpawnPoint", Vector3.new(6, 1, 6), lookAtCenter * CFrame.new(0, 4.5, -66), Color3.fromRGB(255, 255, 255), Enum.Material.SmoothPlastic, 1)

	-- Плиты прокачки
	local stFolder = owner:FindFirstChild("Stats")
	local lsFolder = owner:FindFirstChild("leaderstats")
	local initPower = stFolder and stFolder:FindFirstChild("ToolPower") and stFolder.ToolPower.Value or 1
	local initSpeed = stFolder and stFolder:FindFirstChild("SpeedLevel") and stFolder.SpeedLevel.Value or 1
	local initRebirth = lsFolder and lsFolder:FindFirstChild("Rebirths") and lsFolder.Rebirths.Value or 0

	local powerPad = makePart(island, "UpgradePowerPad", Vector3.new(8, 0.6, 8), lookAtCenter * CFrame.new(-52, 4.6, -20), Color3.fromRGB(255, 75, 75), Enum.Material.Neon)
	local speedPad = makePart(island, "UpgradeSpeedPad", Vector3.new(8, 0.6, 8), lookAtCenter * CFrame.new(-52, 4.6, 4), Color3.fromRGB(75, 195, 255), Enum.Material.Neon)
	local rebirthPad = makePart(island, "RebirthPad", Vector3.new(9, 0.6, 9), lookAtCenter * CFrame.new(-52, 4.6, 28), Color3.fromRGB(255, 200, 0), Enum.Material.Neon)

	setLabel(powerPad, "СИЛА УДАРА (" .. (15 * initPower) .. " 💎)", Color3.fromRGB(255, 120, 120), 3.2, 42)
	setLabel(speedPad, "СКОРОСТЬ (" .. (15 * initSpeed) .. " 💎)", Color3.fromRGB(120, 220, 255), 3.2, 42)
	setLabel(rebirthPad, "REBIRTH (" .. (100 * (initRebirth + 1)) .. " 💎)", Color3.fromRGB(255, 220, 80), 3.2, 45)
	local baseCenter = lookAtCenter * CFrame.new(8, 4.6, 18)
	local stages = {}

	-- 1. Мраморный фундамент + бассейн с шезлонгами, столиком и зонтиком
	local s1 = Instance.new("Model", island)
	makePart(s1, "MarbleFloor", Vector3.new(46, 1.2, 46), baseCenter * CFrame.new(0, 0.6, 0), Color3.fromRGB(235, 238, 245), Enum.Material.Marble)
	makePart(s1, "PoolRim", Vector3.new(22, 1.4, 28), baseCenter * CFrame.new(36, 0.7, 4), Color3.fromRGB(220, 230, 240), Enum.Material.SmoothPlastic)
	makePart(s1, "PoolWater", Vector3.new(18, 1.5, 24), baseCenter * CFrame.new(36, 0.75, 4), Color3.fromRGB(50, 185, 240), Enum.Material.Glass, 0.25)
	makePart(s1, "Lounger1", Vector3.new(3, 0.8, 6.5), baseCenter * CFrame.new(30, 1.6, -13), Color3.fromRGB(255, 120, 50), Enum.Material.SmoothPlastic)
	makePart(s1, "Lounger2", Vector3.new(3, 0.8, 6.5), baseCenter * CFrame.new(38, 1.6, -13), Color3.fromRGB(255, 120, 50), Enum.Material.SmoothPlastic)
	makePart(s1, "PoolTable", Vector3.new(2.2, 1.2, 2.2), baseCenter * CFrame.new(34, 1.8, -13), Color3.fromRGB(245, 245, 245), Enum.Material.SmoothPlastic)
	makePart(s1, "UmbrellaPole", Vector3.new(0.4, 7, 0.4), baseCenter * CFrame.new(34, 4.5, -13), Color3.fromRGB(180, 180, 180), Enum.Material.Metal)
	makePart(s1, "UmbrellaTop", Vector3.new(7.5, 0.6, 7.5), baseCenter * CFrame.new(34, 8, -13), Color3.fromRGB(255, 220, 40), Enum.Material.SmoothPlastic)
	table.insert(stages, {Model = s1, Price = 100, Title = "1. Фундамент, бассейн и зона отдыха", Income = 0})

	-- 2. Стены 1-го этажа + панорамные окна + колонны
	local s2 = Instance.new("Model", island)
	makePart(s2, "BackW1", Vector3.new(46, 12, 1.5), baseCenter * CFrame.new(0, 7.2, 22.25), Color3.fromRGB(240, 242, 248), Enum.Material.SmoothPlastic)
	makePart(s2, "LeftW1", Vector3.new(1.5, 12, 43), baseCenter * CFrame.new(-22.25, 7.2, 0), Color3.fromRGB(240, 242, 248), Enum.Material.SmoothPlastic)
	makePart(s2, "GlassWall", Vector3.new(1, 10, 40), baseCenter * CFrame.new(22.25, 6.5, 0), Color3.fromRGB(140, 215, 250), Enum.Material.Glass, 0.45)
	makePart(s2, "FrontL1", Vector3.new(16, 12, 1.5), baseCenter * CFrame.new(-15, 7.2, -22.25), Color3.fromRGB(240, 242, 248), Enum.Material.SmoothPlastic)
	makePart(s2, "FrontR1", Vector3.new(16, 12, 1.5), baseCenter * CFrame.new(15, 7.2, -22.25), Color3.fromRGB(240, 242, 248), Enum.Material.SmoothPlastic)
	makePart(s2, "PillarL", Vector3.new(2, 12, 2), baseCenter * CFrame.new(-7, 7.2, -24), Color3.fromRGB(255, 210, 80), Enum.Material.Marble)
	makePart(s2, "PillarR", Vector3.new(2, 12, 2), baseCenter * CFrame.new(7, 7.2, -24), Color3.fromRGB(255, 210, 80), Enum.Material.Marble)
	table.insert(stages, {Model = s2, Price = 250, Title = "2. Панорамные стены и колонны", Income = 0})

	-- 3. Уютная гостиная: угловой диван с подушками, ковёр, журнальный стол, ТВ-тумба и книжный шкаф
	local s3 = Instance.new("Model", island)
	makePart(s3, "Carpet", Vector3.new(16, 0.2, 14), baseCenter * CFrame.new(-11, 1.3, -4), Color3.fromRGB(65, 110, 185), Enum.Material.Fabric)
	makePart(s3, "SofaMain", Vector3.new(11, 1.6, 4), baseCenter * CFrame.new(-11, 2, 1), Color3.fromRGB(55, 60, 72), Enum.Material.Fabric)
	makePart(s3, "SofaBack", Vector3.new(11, 2.4, 1), baseCenter * CFrame.new(-11, 3.4, 2.5), Color3.fromRGB(55, 60, 72), Enum.Material.Fabric)
	makePart(s3, "SofaSide", Vector3.new(4, 1.6, 6), baseCenter * CFrame.new(-14.5, 2, -3), Color3.fromRGB(55, 60, 72), Enum.Material.Fabric)
	makePart(s3, "Pillow1", Vector3.new(1.8, 1.5, 0.8), baseCenter * CFrame.new(-8, 3.2, 1.6), Color3.fromRGB(240, 180, 50), Enum.Material.Fabric)
	makePart(s3, "Pillow2", Vector3.new(1.8, 1.5, 0.8), baseCenter * CFrame.new(-13, 3.2, 1.6), Color3.fromRGB(70, 200, 230), Enum.Material.Fabric)
	makePart(s3, "CoffeeTable", Vector3.new(6, 1.3, 3), baseCenter * CFrame.new(-9.5, 1.85, -4.5), Color3.fromRGB(130, 85, 45), Enum.Material.WoodPlanks)
	makePart(s3, "TVStand", Vector3.new(10, 1.8, 2.2), baseCenter * CFrame.new(-11, 2.1, -11), Color3.fromRGB(40, 42, 48), Enum.Material.Wood)
	makePart(s3, "TVScreen", Vector3.new(9, 5, 0.4), baseCenter * CFrame.new(-11, 6, -11.2), Color3.fromRGB(35, 145, 220), Enum.Material.SmoothPlastic)
	makePart(s3, "Bookshelf", Vector3.new(2, 9, 6), baseCenter * CFrame.new(-20.5, 5.7, -8), Color3.fromRGB(115, 72, 38), Enum.Material.Wood)
	table.insert(stages, {Model = s3, Price = 400, Title = "3. Мебель гостиной", Income = 0})

	-- 4. Кухня и обеденная зона (стол, 4 стула, кухонный гарнитур, холодильник) + Кристальный сервер (+4/сек)
	local s4 = Instance.new("Model", island)
	makePart(s4, "DiningTable", Vector3.new(9, 2.2, 5), baseCenter * CFrame.new(10, 2.3, -6), Color3.fromRGB(145, 95, 52), Enum.Material.WoodPlanks)
	for chairIdx = -1, 1, 2 do
		makePart(s4, "ChairA_" .. chairIdx, Vector3.new(2.2, 1.5, 2.2), baseCenter * CFrame.new(10 + chairIdx * 2.5, 1.95, -9.5), Color3.fromRGB(75, 80, 92), Enum.Material.Fabric)
		makePart(s4, "ChairB_" .. chairIdx, Vector3.new(2.2, 1.5, 2.2), baseCenter * CFrame.new(10 + chairIdx * 2.5, 1.95, -2.5), Color3.fromRGB(75, 80, 92), Enum.Material.Fabric)
	end
	makePart(s4, "KitchenCounter", Vector3.new(14, 3.2, 3.2), baseCenter * CFrame.new(12, 2.8, 19.5), Color3.fromRGB(235, 238, 242), Enum.Material.Marble)
	makePart(s4, "Fridge", Vector3.new(3.5, 8, 3.5), baseCenter * CFrame.new(3, 5.2, 19.5), Color3.fromRGB(195, 202, 212), Enum.Material.Metal)
	-- Хай-тек стойка добычи кристаллов (кристалл-обелиск, не шар!)
	makePart(s4, "ServerRack", Vector3.new(6, 2, 6), baseCenter * CFrame.new(-14, 2.2, 15), Color3.fromRGB(45, 55, 70), Enum.Material.Metal)
	makePart(s4, "CrystalPrism", Vector3.new(2.6, 6.5, 2.6), baseCenter * CFrame.new(-14, 6.5, 15) * CFrame.Angles(0, math.rad(45), 0), Color3.fromRGB(0, 225, 255), Enum.Material.Neon)
	table.insert(stages, {Model = s4, Price = 650, Title = "4. Кухня, столовая и кристалло-бур (+4/сек)", Income = 4})

	-- 5. Лестница и пол 2-го этажа
	local s5 = Instance.new("Model", island)
	makePart(s5, "Floor2", Vector3.new(46, 1.2, 32), baseCenter * CFrame.new(0, 13.8, 7), Color3.fromRGB(145, 95, 55), Enum.Material.WoodPlanks)
	for step = 1, 10 do
		makePart(s5, "Stair_" .. step, Vector3.new(6, 1.3, 2.2), baseCenter * CFrame.new(16, 1.2 + step * 1.25, -19 + step * 1.1), Color3.fromRGB(165, 115, 65), Enum.Material.WoodPlanks)
	end
	table.insert(stages, {Model = s5, Price = 950, Title = "5. Лестница и 2-й этаж", Income = 0})

	-- 6. Стены 2-го этажа, балкон и мебель спальни + компьютерный стол
	local s6 = Instance.new("Model", island)
	makePart(s6, "BackW2", Vector3.new(46, 11, 1.5), baseCenter * CFrame.new(0, 19.8, 22.25), Color3.fromRGB(45, 55, 78), Enum.Material.SmoothPlastic)
	makePart(s6, "LeftW2", Vector3.new(1.5, 11, 31), baseCenter * CFrame.new(-22.25, 19.8, 7), Color3.fromRGB(45, 55, 78), Enum.Material.SmoothPlastic)
	makePart(s6, "RightW2", Vector3.new(1.5, 11, 31), baseCenter * CFrame.new(22.25, 19.8, 7), Color3.fromRGB(45, 55, 78), Enum.Material.SmoothPlastic)
	makePart(s6, "BalconyGlass", Vector3.new(46, 3.2, 0.6), baseCenter * CFrame.new(0, 16, -8.6), Color3.fromRGB(0, 225, 255), Enum.Material.Glass, 0.35)
	-- Двуспальная кровать с тумбочками
	makePart(s6, "BedFrame", Vector3.new(9, 1.6, 11), baseCenter * CFrame.new(11, 15.2, 14), Color3.fromRGB(115, 72, 42), Enum.Material.Wood)
	makePart(s6, "Mattress", Vector3.new(8.2, 1.2, 10.2), baseCenter * CFrame.new(11, 16.4, 14), Color3.fromRGB(240, 242, 248), Enum.Material.Fabric)
	makePart(s6, "Blanket", Vector3.new(8.4, 1.3, 6.5), baseCenter * CFrame.new(11, 16.45, 12.2), Color3.fromRGB(50, 135, 220), Enum.Material.Fabric)
	-- Игровой компьютерный стол с монитором и креслом
	makePart(s6, "PCDesk", Vector3.new(8, 2.5, 3.5), baseCenter * CFrame.new(-12, 15.65, -2), Color3.fromRGB(35, 38, 45), Enum.Material.SmoothPlastic)
	makePart(s6, "PCMonitor", Vector3.new(4.5, 2.6, 0.3), baseCenter * CFrame.new(-12, 18.2, -3), Color3.fromRGB(0, 220, 255), Enum.Material.Neon)
	makePart(s6, "PCChair", Vector3.new(2.6, 1.6, 2.6), baseCenter * CFrame.new(-12, 15.2, 1.2), Color3.fromRGB(220, 55, 65), Enum.Material.Fabric)
	table.insert(stages, {Model = s6, Price = 1400, Title = "6. Спальня, ПК-зона и балкон", Income = 0})

	-- 7. Золотой обелиск-реактор на 2-м этаже (+10/сек, без шариков!)
	local s7 = Instance.new("Model", island)
	makePart(s7, "ReactorBase", Vector3.new(9, 2.2, 9), baseCenter * CFrame.new(-10, 15.5, 13), Color3.fromRGB(255, 195, 0), Enum.Material.Metal)
	makePart(s7, "ReactorPillar", Vector3.new(3.5, 7, 3.5), baseCenter * CFrame.new(-10, 20.1, 13) * CFrame.Angles(0, math.rad(45), 0), Color3.fromRGB(255, 215, 0), Enum.Material.Neon)
	table.insert(stages, {Model = s7, Price = 2200, Title = "7. Золотой обелиск (+10/сек)", Income = 10})

	-- 8. Крыша, вертолётная площадка и шпиль-антенна (+20/сек, без шариков!)
	local s8 = Instance.new("Model", island)
	makePart(s8, "RoofMain", Vector3.new(49, 1.5, 49), baseCenter * CFrame.new(0, 26, 0), Color3.fromRGB(30, 38, 58), Enum.Material.SmoothPlastic)
	makePart(s8, "RoofNeon", Vector3.new(49.6, 0.6, 49.6), baseCenter * CFrame.new(0, 26.3, 0), Color3.fromRGB(0, 255, 185), Enum.Material.Neon)
	makePart(s8, "Helipad", Vector3.new(20, 0.5, 20), baseCenter * CFrame.new(12, 27, -10), Color3.fromRGB(50, 55, 65), Enum.Material.Slate)
	makePart(s8, "HeliH1", Vector3.new(2, 0.6, 10), baseCenter * CFrame.new(9, 27.1, -10), Color3.fromRGB(255, 215, 0), Enum.Material.Neon)
	makePart(s8, "HeliH2", Vector3.new(2, 0.6, 10), baseCenter * CFrame.new(15, 27.1, -10), Color3.fromRGB(255, 215, 0), Enum.Material.Neon)
	makePart(s8, "HeliH3", Vector3.new(6, 0.6, 2), baseCenter * CFrame.new(12, 27.1, -10), Color3.fromRGB(255, 215, 0), Enum.Material.Neon)
	makePart(s8, "SpireBase", Vector3.new(8, 5, 8), baseCenter * CFrame.new(-8, 29.2, 8), Color3.fromRGB(255, 200, 0), Enum.Material.Metal)
	makePart(s8, "SpireNeedle", Vector3.new(2.2, 16, 2.2), baseCenter * CFrame.new(-8, 39.7, 8) * CFrame.Angles(0, math.rad(45), 0), Color3.fromRGB(255, 50, 200), Enum.Material.Neon)
	table.insert(stages, {Model = s8, Price = 4500, Title = "8. Крыша, Вертолётная площадка и Шпиль (+20/сек)", Income = 20})
	local btnPositions = {
		baseCenter * CFrame.new(0, 0.4, -29),
		baseCenter * CFrame.new(0, 1.5, 0),
		baseCenter * CFrame.new(-6, 1.5, -8),
		baseCenter * CFrame.new(8, 1.5, -2),
		baseCenter * CFrame.new(6, 1.5, -12),
		baseCenter * CFrame.new(0, 14.7, 2),
		baseCenter * CFrame.new(-10, 14.7, 4),
		baseCenter * CFrame.new(0, 14.7, -4)
	}

	local buttons = {}
	local passiveIncome = 0
	local debounce = false

	local function setStageVisible(model, visible)
		for _, p in ipairs(model:GetChildren()) do
			if p:IsA("BasePart") then
				if p:GetAttribute("OrigT") == nil then p:SetAttribute("OrigT", p.Transparency) end
				p.Transparency = visible and p:GetAttribute("OrigT") or 1
				p.CanCollide = visible
			end
		end
	end

	local function setBtnActive(btn, active)
		btn.Transparency = active and 0.15 or 1
		btn:SetAttribute("Active", active)
		local g = btn:FindFirstChildOfClass("BillboardGui")
		if g then g.Enabled = active end
	end

	-- Восстанавливаем все уже купленные этапы игрока при входе!
	for idx, stInfo in ipairs(stages) do
		local isAlreadyBuilt = (idx <= savedStage)
		setStageVisible(stInfo.Model, isAlreadyBuilt)
		if isAlreadyBuilt then
			passiveIncome += stInfo.Income
		end

		local btn = makePart(island, "BuildBtn_" .. idx, Vector3.new(6, 0.5, 6), btnPositions[idx], Color3.fromRGB(60, 255, 110), Enum.Material.Neon)
		btn.CanCollide = false
		setLabel(btn, stInfo.Title .. " (" .. stInfo.Price .. " 💎)", Color3.fromRGB(100, 255, 130), 3, 55)
		setBtnActive(btn, idx == (savedStage + 1))
		buttons[idx] = btn

		btn.Touched:Connect(function(hit)
			if debounce or not btn:GetAttribute("Active") then return end
			local p = players:GetPlayerFromCharacter(hit:FindFirstAncestorOfClass("Model"))
			if p ~= owner then return end

			local ls = owner:FindFirstChild("leaderstats")
			local st = owner:FindFirstChild("Stats")
			if not ls or not st then return end

			if ls.Crystals.Value >= stInfo.Price then
				debounce = true
				ls.Crystals.Value -= stInfo.Price
				setStageVisible(stInfo.Model, true)
				setBtnActive(btn, false)
				st.BuiltCount.Value += 1
				passiveIncome += stInfo.Income
				playerStageProgress[owner.UserId] = idx
				playSfx("BuyUpgrade", btn)

				-- Сразу сохраняем прогресс стройки в облако!
				task.spawn(function()
					pcall(function()
						islandStore:SetAsync("Stage_" .. owner.UserId, idx)
					end)
				end)

				local nextButton = buttons[idx + 1]
				if nextButton then setBtnActive(nextButton, true) end
				task.wait(0.4)
				debounce = false
			end
		end)
	end

	task.spawn(function()
		while island.Parent do
			if passiveIncome > 0 then
				local ls = owner:FindFirstChild("leaderstats")
				if ls then ls.Crystals.Value += passiveIncome end
			end
			task.wait(1)
		end
	end)

	powerPad.Touched:Connect(function(hit)
		if debounce then return end
		local p = players:GetPlayerFromCharacter(hit:FindFirstAncestorOfClass("Model"))
		if p ~= owner then return end
		local ls, st = owner:FindFirstChild("leaderstats"), owner:FindFirstChild("Stats")
		if not ls or not st then return end
		local cost = 15 * st.ToolPower.Value
		if ls.Crystals.Value >= cost then
			debounce = true
			ls.Crystals.Value -= cost
			st.ToolPower.Value += 1
			setLabel(powerPad, "СИЛА УДАРА (" .. (15 * st.ToolPower.Value) .. " 💎)", Color3.fromRGB(255, 120, 120), 3.2, 42)
			playSfx("BuyUpgrade", powerPad)
			task.wait(0.5)
			debounce = false
		end
	end)

	speedPad.Touched:Connect(function(hit)
		if debounce then return end
		local p = players:GetPlayerFromCharacter(hit:FindFirstAncestorOfClass("Model"))
		if p ~= owner then return end
		local ls, st = owner:FindFirstChild("leaderstats"), owner:FindFirstChild("Stats")
		if not ls or not st then return end
		local cost = 15 * st.SpeedLevel.Value
		if ls.Crystals.Value >= cost then
			debounce = true
			ls.Crystals.Value -= cost
			st.SpeedLevel.Value += 1
			setLabel(speedPad, "СКОРОСТЬ (" .. (15 * st.SpeedLevel.Value) .. " 💎)", Color3.fromRGB(120, 220, 255), 3.2, 42)
			playSfx("BuyUpgrade", speedPad)
			task.wait(0.5)
			debounce = false
		end
	end)

	rebirthPad.Touched:Connect(function(hit)
		if debounce then return end
		local p = players:GetPlayerFromCharacter(hit:FindFirstAncestorOfClass("Model"))
		if p ~= owner then return end
		local ls, st = owner:FindFirstChild("leaderstats"), owner:FindFirstChild("Stats")
		if not ls or not st then return end
		local rebirthCost = 100 * (ls.Rebirths.Value + 1)
		if ls.Crystals.Value >= rebirthCost then
			debounce = true
			ls.Crystals.Value = 0
			st.ToolPower.Value = 1
			st.SpeedLevel.Value = 1
			ls.Rebirths.Value += 1
			passiveIncome = 0
			playerStageProgress[owner.UserId] = 0

			pcall(function()
				islandStore:SetAsync("Stage_" .. owner.UserId, 0)
			end)

			setLabel(powerPad, "СИЛА УДАРА (15 💎)", Color3.fromRGB(255, 120, 120), 3.2, 42)
			setLabel(speedPad, "СКОРОСТЬ (15 💎)", Color3.fromRGB(120, 220, 255), 3.2, 42)
			setLabel(rebirthPad, "REBIRTH (" .. (100 * (ls.Rebirths.Value + 1)) .. " 💎)", Color3.fromRGB(255, 220, 80), 3.2, 45)
			playSfx("Rebirth", rebirthPad)

			for idx, stInfo in ipairs(stages) do
				setStageVisible(stInfo.Model, false)
				setBtnActive(buttons[idx], idx == 1)
			end
			task.wait(1)
			debounce = false
		end
	end)

	return island, spawnPt
end

local function setupPlayerIsland(player)
	if playerIslands[player] then return end

	local slotIndex = nil
	for idx = 1, #SLOT_COORDS do
		if not occupiedSlots[idx] then
			slotIndex = idx
			break
		end
	end
	if not slotIndex then return end
	occupiedSlots[slotIndex] = player

	local savedStage = 0
	local ok, data = pcall(function()
		return islandStore:GetAsync("Stage_" .. player.UserId)
	end)
	if ok and type(data) == "number" then
		savedStage = data
	end
	playerStageProgress[player.UserId] = savedStage

	local island, spawnPt = createFullIsland(player, SLOT_COORDS[slotIndex], savedStage)
	playerIslands[player] = island

	if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
		player.Character.HumanoidRootPart.CFrame = spawnPt.CFrame + Vector3.new(0, 3, 0)
	end

	player.CharacterAdded:Connect(function(char)
		local root = char:WaitForChild("HumanoidRootPart")
		task.wait(0.1)
		root.CFrame = spawnPt.CFrame + Vector3.new(0, 3, 0)
	end)
end

players.PlayerAdded:Connect(setupPlayerIsland)
for _, p in ipairs(players:GetPlayers()) do
	task.spawn(setupPlayerIsland, p)
end

players.PlayerRemoving:Connect(function(player)
	local stage = playerStageProgress[player.UserId]
	if stage ~= nil then
		pcall(function()
			islandStore:SetAsync("Stage_" .. player.UserId, stage)
		end)
		playerStageProgress[player.UserId] = nil
	end

	if playerIslands[player] then
		playerIslands[player]:Destroy()
		playerIslands[player] = nil
	end
	for idx, owner in pairs(occupiedSlots) do
		if owner == player then
			occupiedSlots[idx] = nil
			break
		end
	end
end)
