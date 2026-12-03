local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")
local dataStoreService = game:GetService("DataStoreService")

local islandStore = dataStoreService:GetDataStore("IslandEmpire_Buildings_v8")

local gateAccessEvent = repStorage:FindFirstChild("GateAccessEvent") or Instance.new("RemoteEvent")
gateAccessEvent.Name = "GateAccessEvent"
gateAccessEvent.Parent = repStorage

local rebirthConfirmEvent = repStorage:FindFirstChild("RebirthConfirmEvent") or Instance.new("RemoteEvent")
rebirthConfirmEvent.Name = "RebirthConfirmEvent"
rebirthConfirmEvent.Parent = repStorage

local islandAllowedGuests = {}

gateAccessEvent.OnServerEvent:Connect(function(owner, targetUserId, allowed)
	if type(targetUserId) ~= "number" then return end
	islandAllowedGuests[owner.UserId] = islandAllowedGuests[owner.UserId] or {}
	if allowed then
		islandAllowedGuests[owner.UserId][targetUserId] = true
	else
		islandAllowedGuests[owner.UserId][targetUserId] = nil
	end
end)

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

	local res = workspace:Raycast(Vector3.new(x or 500, 120, z or 500), Vector3.new(0, -280, 0), params)
	if res and res.Material == Enum.Material.Water then
		return res.Position.Y
	end
	return 0
end

local WATER_Y = detectWaterY(500, 500)

local SLOT_COORDS = {
	Vector3.new(680, WATER_Y, 0),
	Vector3.new(-680, WATER_Y, 0),
	Vector3.new(0, WATER_Y, 680),
	Vector3.new(0, WATER_Y, -680),
	Vector3.new(510, WATER_Y, 510),
	Vector3.new(-510, WATER_Y, -510)
}

local occupiedSlots = {}
local playerIslands = {}
local playerStageProgress = {}
local playerBuildFullFuncs = {}

local adminBuildFullEvent = repStorage:FindFirstChild("AdminBuildFullIsland") or Instance.new("BindableEvent")
adminBuildFullEvent.Name = "AdminBuildFullIsland"
adminBuildFullEvent.Parent = repStorage

adminBuildFullEvent.Event:Connect(function(targetPlayer)
	if targetPlayer and playerBuildFullFuncs[targetPlayer] then
		playerBuildFullFuncs[targetPlayer]()
	end
end)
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

local function addSoftLamp(parent, cf, size, color)
	local lamp = makePart(parent, "CeilingLamp", size or Vector3.new(4.5, 0.35, 4.5), cf, Color3.fromRGB(255, 242, 210), Enum.Material.SmoothPlastic)
	local pl = Instance.new("PointLight")
	pl.Color = color or Color3.fromRGB(255, 235, 195)
	pl.Brightness = 0.7
	pl.Range = 42
	pl.Parent = lamp
	return lamp
end

local function buildElegantStaircase(parent, startBottomCF, totalHeight, totalLength, width, stepCount)
	local stepH = totalHeight / stepCount
	local stepD = totalLength / stepCount

	for i = 1, stepCount do
		local yPos = (i - 0.5) * stepH
		local zPos = (i - 0.5) * stepD
		makePart(parent, "Tread_" .. i, Vector3.new(width, 0.45, stepD + 0.35), startBottomCF * CFrame.new(0, yPos, zPos), Color3.fromRGB(165, 112, 62), Enum.Material.WoodPlanks)

		if i % 2 == 1 or i == stepCount then
			for side = -1, 1, 2 do
				makePart(parent, "Baluster_" .. i, Vector3.new(0.25, 3.2, 0.25), startBottomCF * CFrame.new(side * (width / 2 - 0.3), yPos + 1.6, zPos), Color3.fromRGB(45, 50, 62), Enum.Material.Metal)
			end
		end
	end

	local slopeLen = math.sqrt(totalHeight * totalHeight + totalLength * totalLength)
	local slopeAngle = math.atan2(totalHeight, totalLength)
	local midCF = startBottomCF * CFrame.new(0, totalHeight / 2, totalLength / 2) * CFrame.Angles(-slopeAngle, 0, 0)

	makePart(parent, "Stringer", Vector3.new(width - 0.8, 0.7, slopeLen), midCF * CFrame.new(0, -0.45, 0), Color3.fromRGB(95, 62, 36), Enum.Material.Wood)
	for side = -1, 1, 2 do
		makePart(parent, "Handrail_" .. side, Vector3.new(0.45, 0.45, slopeLen + 0.8), midCF * CFrame.new(side * (width / 2 - 0.3), 3.1, 0), Color3.fromRGB(120, 75, 40), Enum.Material.Wood)
	end
end

local function setLabel(part, text, color, offsetY, maxDist)
	local gui = part:FindFirstChildOfClass("BillboardGui") or Instance.new("BillboardGui")
	gui.Size = UDim2.new(0, 220, 0, 46)
	gui.StudsOffset = Vector3.new(0, offsetY or 3.2, 0)
	gui.MaxDistance = maxDist or 50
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
	for seg = 1, 6 do
		curCF = curCF * CFrame.new(0, 2.5, 0) * CFrame.Angles(math.rad(2.5), 0, math.rad(2))
		makePart(parent, "Trunk_" .. seg, Vector3.new(1.7 - seg * 0.08, 2.9, 1.7 - seg * 0.08), curCF, Color3.fromRGB(115, 72, 42), Enum.Material.Wood)
	end
	local topCF = curCF * CFrame.new(0, 1.1, 0)
	for c = 0, 2 do
		makePart(parent, "Coconut_" .. c, Vector3.new(1, 1, 1), topCF * CFrame.Angles(0, math.rad(c * 120), 0) * CFrame.new(0.85, -0.45, 0), Color3.fromRGB(80, 48, 25), Enum.Material.Wood)
	end
	for leaf = 0, 6 do
		local ang = math.rad(leaf * 51)
		local seg1 = topCF * CFrame.Angles(0, ang, math.rad(-20)) * CFrame.new(3.1, 0, 0)
		makePart(parent, "Leaf1_" .. leaf, Vector3.new(6, 0.35, 2.3), seg1, Color3.fromRGB(48, 155, 52), Enum.Material.Grass)
		local seg2 = seg1 * CFrame.new(2.8, 0, 0) * CFrame.Angles(0, 0, math.rad(-28)) * CFrame.new(2.6, 0, 0)
		makePart(parent, "Leaf2_" .. leaf, Vector3.new(5.4, 0.3, 1.9), seg2, Color3.fromRGB(58, 175, 60), Enum.Material.Grass)
		local seg3 = seg2 * CFrame.new(2.5, 0, 0) * CFrame.Angles(0, 0, math.rad(-26)) * CFrame.new(1.8, 0, 0)
		makePart(parent, "Leaf3_" .. leaf, Vector3.new(3.6, 0.25, 1.4), seg3, Color3.fromRGB(70, 190, 68), Enum.Material.Grass)
	end
end
local function buildTree(parent, cf)
	makePart(parent, "TreeTrunk", Vector3.new(2.2, 10, 2.2), cf * CFrame.new(0, 5, 0), Color3.fromRGB(102, 65, 36), Enum.Material.Wood)
	makePart(parent, "CrownLow", Vector3.new(13, 4.2, 13), cf * CFrame.new(0, 10.5, 0), Color3.fromRGB(44, 142, 52), Enum.Material.Grass)
	makePart(parent, "CrownMid", Vector3.new(10, 4, 10), cf * CFrame.new(0, 13.5, 0), Color3.fromRGB(54, 162, 62), Enum.Material.Grass)
	makePart(parent, "CrownTop", Vector3.new(6, 3.2, 6), cf * CFrame.new(0, 16.2, 0), Color3.fromRGB(66, 180, 72), Enum.Material.Grass)
end

local function buildBush(parent, cf, flowerColor)
	makePart(parent, "BushBody", Vector3.new(4.2, 2.8, 4.2), cf * CFrame.new(0, 1.4, 0) * CFrame.Angles(0, math.rad(25), 0), Color3.fromRGB(46, 152, 54), Enum.Material.Grass)
	if flowerColor then
		makePart(parent, "Flower1", Vector3.new(0.9, 0.7, 0.9), cf * CFrame.new(1, 2.9, 0.7), flowerColor, Enum.Material.SmoothPlastic)
		makePart(parent, "Flower2", Vector3.new(0.9, 0.7, 0.9), cf * CFrame.new(-0.9, 2.9, -0.8), flowerColor, Enum.Material.SmoothPlastic)
	end
end

local function buildBench(parent, cf)
	makePart(parent, "BenchSeat", Vector3.new(7, 0.6, 2.4), cf * CFrame.new(0, 1.6, 0), Color3.fromRGB(135, 88, 48), Enum.Material.WoodPlanks)
	makePart(parent, "BenchBack", Vector3.new(7, 2.2, 0.5), cf * CFrame.new(0, 2.7, 1), Color3.fromRGB(135, 88, 48), Enum.Material.WoodPlanks)
	makePart(parent, "BenchLegL", Vector3.new(0.6, 1.6, 2.2), cf * CFrame.new(-3, 0.8, 0), Color3.fromRGB(45, 50, 60), Enum.Material.Metal)
	makePart(parent, "BenchLegR", Vector3.new(0.6, 1.6, 2.2), cf * CFrame.new(3, 0.8, 0), Color3.fromRGB(45, 50, 60), Enum.Material.Metal)
end

local function buildRock(parent, cf, size)
	return makePart(parent, "Rock", size, cf * CFrame.Angles(math.rad(12), math.rad(25), math.rad(-8)), Color3.fromRGB(115, 120, 128), Enum.Material.Slate)
end

local function buildPersonalLeaderboard(parent, cf)
	local board = makePart(parent, "IslandLeaderboard", Vector3.new(16, 11, 1.2), cf * CFrame.new(0, 6.5, 0), Color3.fromRGB(30, 36, 50), Enum.Material.Metal)
	makePart(parent, "LBPostL", Vector3.new(1, 12, 1), cf * CFrame.new(-8.2, 6, 0), Color3.fromRGB(215, 175, 55), Enum.Material.Metal)
	makePart(parent, "LBPostR", Vector3.new(1, 12, 1), cf * CFrame.new(8.2, 6, 0), Color3.fromRGB(215, 175, 55), Enum.Material.Metal)

	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 35
	gui.Parent = board

	local bg = Instance.new("Frame")
	bg.Size = UDim2.new(1, 0, 1, 0)
	bg.BackgroundColor3 = Color3.fromRGB(20, 25, 38)
	bg.Parent = gui

	local header = Instance.new("TextLabel")
	header.Size = UDim2.new(1, 0, 0.18, 0)
	header.BackgroundColor3 = Color3.fromRGB(220, 170, 40)
	header.TextColor3 = Color3.fromRGB(20, 25, 35)
	header.Font = Enum.Font.GothamBlack
	header.TextScaled = true
	header.Text = "🏆 ТОП ИГРОКОВ СЕРВЕРА"
	header.Parent = bg

	local rows = {}
	for r = 1, 5 do
		local row = Instance.new("TextLabel")
		row.Size = UDim2.new(0.92, 0, 0.14, 0)
		row.Position = UDim2.new(0.04, 0, 0.2 + (r - 1) * 0.155, 0)
		row.BackgroundColor3 = Color3.fromRGB(32, 40, 58)
		row.TextColor3 = Color3.fromRGB(255, 255, 255)
		row.Font = Enum.Font.GothamBold
		row.TextScaled = true
		row.Text = "#" .. r .. " — Ожидание..."
		row.Parent = bg
		rows[r] = row
	end

	task.spawn(function()
		while board.Parent do
			local list = {}
			for _, pl in ipairs(players:GetPlayers()) do
				local ls = pl:FindFirstChild("leaderstats")
				local cr = ls and ls:FindFirstChild("Crystals") and ls.Crystals.Value or 0
				local rb = ls and ls:FindFirstChild("Rebirths") and ls.Rebirths.Value or 0
				table.insert(list, {Name = pl.Name, Crystals = cr, Rebirths = rb})
			end
			table.sort(list, function(a, b)
				if a.Rebirths ~= b.Rebirths then return a.Rebirths > b.Rebirths end
				return a.Crystals > b.Crystals
			end)
			for r = 1, 5 do
				local entry = list[r]
				if entry then
					rows[r].Text = string.format("#%d %s | ♻️%d | 💎%d", r, entry.Name, entry.Rebirths, entry.Crystals)
				else
					rows[r].Text = "#" .. r .. " — Свободно"
				end
			end
			task.wait(2)
		end
	end)
end
local function createFullIsland(owner, originPos, savedStage)
	local localWaterY = detectWaterY(originPos.X, originPos.Z)
	originPos = Vector3.new(originPos.X, localWaterY, originPos.Z)

	local island = Instance.new("Model")
	island.Name = "Island_" .. owner.Name
	island.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	island.Parent = workspace

	local lookAtCenter = CFrame.lookAt(originPos, Vector3.new(0, originPos.Y, 0))

	makePart(island, "BeachBase", Vector3.new(280, 3, 280), lookAtCenter * CFrame.new(0, 0.4, 0), Color3.fromRGB(238, 214, 145), Enum.Material.Sand)
	makePart(island, "BeachInner", Vector3.new(264, 2, 264), lookAtCenter * CFrame.new(0, 1.6, 0), Color3.fromRGB(242, 220, 155), Enum.Material.Sand)
	makePart(island, "GrassTier1", Vector3.new(246, 2, 246), lookAtCenter * CFrame.new(0, 2.8, 0), Color3.fromRGB(66, 172, 68), Enum.Material.Grass)
	makePart(island, "GrassTier2", Vector3.new(220, 1.5, 220), lookAtCenter * CFrame.new(0, 3.8, 10), Color3.fromRGB(56, 158, 62), Enum.Material.Grass)

	buildRock(island, lookAtCenter * CFrame.new(-120, 2, -112), Vector3.new(22, 15, 18))
	buildRock(island, lookAtCenter * CFrame.new(118, 2, -110), Vector3.new(20, 13, 22))
	buildRock(island, lookAtCenter * CFrame.new(-116, 2, 116), Vector3.new(24, 17, 20))
	buildRock(island, lookAtCenter * CFrame.new(120, 2, 114), Vector3.new(21, 14, 22))

	local palmSpots = {
		{-112, -106}, {112, -106}, {-112, 112}, {112, 112},
		{-48, -112}, {52, -112}, {-114, -40}, {114, -40},
		{-114, 42}, {114, 42}, {-54, 114}, {56, 114}
	}
	for _, pt in ipairs(palmSpots) do
		buildLushPalm(island, lookAtCenter * CFrame.new(pt[1], 3.5, pt[2]))
	end

	local treeSpots = {
		{-102, -18}, {104, -28}, {102, 62}, {-102, 66},
		{-22, 104}, {48, 104}, {-78, -82}, {78, -82},
		{-84, 24}, {98, 18}
	}
	for _, pt in ipairs(treeSpots) do
		buildTree(island, lookAtCenter * CFrame.new(pt[1], 4.5, pt[2]))
	end

	local flowerPalette = {Color3.fromRGB(255, 90, 110), Color3.fromRGB(255, 215, 60), Color3.fromRGB(110, 185, 255), Color3.fromRGB(255, 145, 50)}
	for bIdx = 1, 7 do
		local xOff = -88 + bIdx * 11
		buildBush(island, lookAtCenter * CFrame.new(xOff, 4.5, -80), flowerPalette[(bIdx % 4) + 1])
		buildBush(island, lookAtCenter * CFrame.new(-xOff, 4.5, -80), flowerPalette[((bIdx + 2) % 4) + 1])
	end

	buildBench(island, lookAtCenter * CFrame.new(-11, 3.8, -106) * CFrame.Angles(0, math.rad(90), 0))
	buildBench(island, lookAtCenter * CFrame.new(11, 3.8, -106) * CFrame.Angles(0, math.rad(-90), 0))
	buildBench(island, lookAtCenter * CFrame.new(-66, 4.5, -45))

	local pondCF = lookAtCenter * CFrame.new(-70, 4.4, -62)
	makePart(island, "PondRim", Vector3.new(28, 0.8, 22), pondCF, Color3.fromRGB(130, 135, 142), Enum.Material.Cobblestone)
	makePart(island, "PondWater", Vector3.new(24, 0.9, 18), pondCF * CFrame.new(0, 0.1, 0), Color3.fromRGB(45, 165, 230), Enum.Material.Glass, 0.25)
	makePart(island, "PondBridge", Vector3.new(5.5, 0.6, 24), pondCF * CFrame.new(0, 0.7, 0), Color3.fromRGB(135, 88, 48), Enum.Material.WoodPlanks)

	makePart(island, "MainRoad", Vector3.new(14, 0.4, 92), lookAtCenter * CFrame.new(0, 3.9, -80), Color3.fromRGB(155, 150, 142), Enum.Material.Cobblestone)
	makePart(island, "NorthAvenue", Vector3.new(172, 0.35, 10), lookAtCenter * CFrame.new(0, 4.55, -38), Color3.fromRGB(155, 150, 142), Enum.Material.Cobblestone)
	makePart(island, "CenterBoulevard", Vector3.new(10, 0.35, 138), lookAtCenter * CFrame.new(-18, 4.55, 30), Color3.fromRGB(155, 150, 142), Enum.Material.Cobblestone)
	makePart(island, "SouthAvenue", Vector3.new(164, 0.35, 10), lookAtCenter * CFrame.new(0, 4.55, 64), Color3.fromRGB(155, 150, 142), Enum.Material.Cobblestone)

	buildPersonalLeaderboard(island, lookAtCenter * CFrame.new(-32, 4.5, -72) * CFrame.Angles(0, math.rad(-25), 0))

	makePart(island, "Pier", Vector3.new(12, 1, 38), lookAtCenter * CFrame.new(0, 2.8, -142), Color3.fromRGB(135, 88, 48), Enum.Material.WoodPlanks)
	local boatPad = makePart(island, "BoatSpawner", Vector3.new(8, 0.6, 8), lookAtCenter * CFrame.new(0, 3.5, -150), Color3.fromRGB(30, 150, 230), Enum.Material.SmoothPlastic)
	setLabel(boatPad, "⛵ СПУСТИТЬ ЛОДКУ", Color3.fromRGB(120, 230, 255), 3.2, 65)

	local shopPos = lookAtCenter * CFrame.new(30, 3.8, -104)
	local counter = makePart(island, "ShopCounter", Vector3.new(13, 3.6, 5.5), shopPos * CFrame.new(0, 1.8, 0), Color3.fromRGB(145, 92, 48), Enum.Material.WoodPlanks)
	makePart(island, "ShopPillar1", Vector3.new(0.9, 8, 0.9), shopPos * CFrame.new(-6, 4, -2.2), Color3.fromRGB(110, 70, 35), Enum.Material.Wood)
	makePart(island, "ShopPillar2", Vector3.new(0.9, 8, 0.9), shopPos * CFrame.new(6, 4, -2.2), Color3.fromRGB(110, 70, 35), Enum.Material.Wood)
	local roof = makePart(island, "ShopRoof", Vector3.new(14.5, 1, 8), shopPos * CFrame.new(0, 8.2, 0) * CFrame.Angles(math.rad(12), 0, 0), Color3.fromRGB(35, 165, 90), Enum.Material.WoodPlanks)
	setLabel(roof, "⛵ МАГАЗИН ЛОДОК [E]", Color3.fromRGB(110, 255, 170), 2.5, 50)

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "BoatShopPrompt"
	prompt.ActionText = "Открыть магазин"
	prompt.ObjectText = "Магазин лодок"
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = 15
	prompt.Parent = counter

	local sign = makePart(island, "OwnerSign", Vector3.new(18, 1.3, 1), lookAtCenter * CFrame.new(-30, 8.5, -104), Color3.fromRGB(215, 165, 45), Enum.Material.Wood)
	setLabel(sign, "🏝️ ИМПЕРИЯ: " .. owner.Name, Color3.fromRGB(255, 235, 110), 1.8, 70)
	local spawnPt = makePart(island, "SpawnPoint", Vector3.new(6, 1, 6), lookAtCenter * CFrame.new(0, 4.5, -96), Color3.fromRGB(255, 255, 255), Enum.Material.SmoothPlastic, 1)

	local stFolder = owner:FindFirstChild("Stats")
	local lsFolder = owner:FindFirstChild("leaderstats")
	local initPower = stFolder and stFolder:FindFirstChild("ToolPower") and stFolder.ToolPower.Value or 1
	local initSpeed = stFolder and stFolder:FindFirstChild("SpeedLevel") and stFolder.SpeedLevel.Value or 1
	local initRebirth = lsFolder and lsFolder:FindFirstChild("Rebirths") and lsFolder.Rebirths.Value or 0

	-- Единая аккуратная мраморная платформа со всеми 3 плитами рядом!
	makePart(island, "UpgradePlatform", Vector3.new(34, 0.4, 12), lookAtCenter * CFrame.new(0, 4.45, -56), Color3.fromRGB(45, 52, 68), Enum.Material.Marble)
	local powerPad = makePart(island, "UpgradePowerPad", Vector3.new(8, 0.6, 8), lookAtCenter * CFrame.new(-11, 4.75, -56), Color3.fromRGB(220, 65, 65), Enum.Material.SmoothPlastic)
	local speedPad = makePart(island, "UpgradeSpeedPad", Vector3.new(8, 0.6, 8), lookAtCenter * CFrame.new(0, 4.75, -56), Color3.fromRGB(55, 165, 235), Enum.Material.SmoothPlastic)
	local rebirthPad = makePart(island, "RebirthPad", Vector3.new(8, 0.6, 8), lookAtCenter * CFrame.new(11, 4.75, -56), Color3.fromRGB(235, 185, 35), Enum.Material.SmoothPlastic)

	setLabel(powerPad, "СИЛА УДАРА (" .. (15 * initPower) .. " 💎)", Color3.fromRGB(255, 120, 120), 3.2, 42)
	setLabel(speedPad, "СКОРОСТЬ (" .. (15 * initSpeed) .. " 💎)", Color3.fromRGB(120, 220, 255), 3.2, 42)
	setLabel(rebirthPad, "REBIRTH (" .. (100 * (initRebirth + 1)) .. " 💎)", Color3.fromRGB(255, 220, 80), 3.2, 45)
	local baseCenter = lookAtCenter * CFrame.new(30, 4.6, 16)
	local stages = {}

	-- 1. Мраморный фундамент (74x74) + бассейн с шезлонгами и зонтиком (35 💎)
	local s1 = Instance.new("Model", island)
	makePart(s1, "MarbleFloor", Vector3.new(74, 1.2, 74), baseCenter * CFrame.new(0, 0.6, 0), Color3.fromRGB(235, 238, 245), Enum.Material.Marble)
	makePart(s1, "PorchSteps", Vector3.new(20, 0.6, 5), baseCenter * CFrame.new(0, 0.3, -39), Color3.fromRGB(215, 220, 228), Enum.Material.Marble)
	makePart(s1, "PoolRim", Vector3.new(26, 1.4, 38), baseCenter * CFrame.new(52, 0.7, 4), Color3.fromRGB(220, 230, 240), Enum.Material.SmoothPlastic)
	makePart(s1, "PoolWater", Vector3.new(22, 1.5, 34), baseCenter * CFrame.new(52, 0.75, 4), Color3.fromRGB(45, 175, 235), Enum.Material.Glass, 0.25)
	makePart(s1, "Lounger1", Vector3.new(3.4, 0.8, 7.5), baseCenter * CFrame.new(45, 1.6, -19), Color3.fromRGB(235, 115, 45), Enum.Material.SmoothPlastic)
	makePart(s1, "Lounger2", Vector3.new(3.4, 0.8, 7.5), baseCenter * CFrame.new(55, 1.6, -19), Color3.fromRGB(235, 115, 45), Enum.Material.SmoothPlastic)
	makePart(s1, "UmbrellaPole", Vector3.new(0.4, 7.5, 0.4), baseCenter * CFrame.new(50, 4.7, -19), Color3.fromRGB(160, 165, 175), Enum.Material.Metal)
	makePart(s1, "UmbrellaTop", Vector3.new(9, 0.6, 9), baseCenter * CFrame.new(50, 8.4, -19), Color3.fromRGB(245, 200, 45), Enum.Material.SmoothPlastic)
	table.insert(stages, {Model = s1, Price = 35, Title = "1. Фундамент Мега-Особняка и Бассейн", Income = 0})

	-- 2. Стены 1-го этажа + панорамные окна + колоннада (80 💎)
	local s2 = Instance.new("Model", island)
	makePart(s2, "BackW1", Vector3.new(74, 15, 1.6), baseCenter * CFrame.new(0, 8.7, 36.2), Color3.fromRGB(242, 240, 235), Enum.Material.SmoothPlastic)
	makePart(s2, "LeftW1", Vector3.new(1.6, 15, 71), baseCenter * CFrame.new(-36.2, 8.7, 0), Color3.fromRGB(242, 240, 235), Enum.Material.SmoothPlastic)
	makePart(s2, "GlassWall", Vector3.new(1, 15, 71), baseCenter * CFrame.new(36.2, 8.7, 0), Color3.fromRGB(150, 215, 245), Enum.Material.Glass, 0.45)
	makePart(s2, "FrontL1", Vector3.new(27, 15, 1.6), baseCenter * CFrame.new(-23.5, 8.7, -36.2), Color3.fromRGB(242, 240, 235), Enum.Material.SmoothPlastic)
	makePart(s2, "FrontR1", Vector3.new(27, 15, 1.6), baseCenter * CFrame.new(23.5, 8.7, -36.2), Color3.fromRGB(242, 240, 235), Enum.Material.SmoothPlastic)
	makePart(s2, "DoorArch", Vector3.new(20, 4, 1.6), baseCenter * CFrame.new(0, 14.2, -36.2), Color3.fromRGB(242, 240, 235), Enum.Material.SmoothPlastic)
	for _, px in ipairs({-11, -5, 5, 11}) do
		makePart(s2, "Pillar_" .. px, Vector3.new(2.2, 15, 2.2), baseCenter * CFrame.new(px, 8.7, -38.5), Color3.fromRGB(235, 225, 200), Enum.Material.Marble)
	end
	table.insert(stages, {Model = s2, Price = 80, Title = "2. Стены 1-го этажа и колоннада", Income = 0})

	-- 3. Роскошная гостиная: рояль, камин, угловой диван, ковёр, часы и библиотека (140 💎)
	local s3 = Instance.new("Model", island)
	makePart(s3, "Carpet", Vector3.new(22, 0.2, 20), baseCenter * CFrame.new(-18, 1.3, -8), Color3.fromRGB(135, 45, 55), Enum.Material.Fabric)
	makePart(s3, "SofaMain", Vector3.new(15, 1.8, 4.8), baseCenter * CFrame.new(-18, 2.1, -1), Color3.fromRGB(60, 65, 78), Enum.Material.Fabric)
	makePart(s3, "SofaBack", Vector3.new(15, 2.6, 1.1), baseCenter * CFrame.new(-18, 3.6, 1), Color3.fromRGB(60, 65, 78), Enum.Material.Fabric)
	makePart(s3, "SofaSide", Vector3.new(4.8, 1.8, 10), baseCenter * CFrame.new(-23.2, 2.1, -7), Color3.fromRGB(60, 65, 78), Enum.Material.Fabric)
	makePart(s3, "CoffeeTable", Vector3.new(8, 1.4, 4), baseCenter * CFrame.new(-16, 1.9, -8.5), Color3.fromRGB(125, 80, 42), Enum.Material.WoodPlanks)
	makePart(s3, "FireplaceBody", Vector3.new(3.2, 9, 9), baseCenter * CFrame.new(-34.2, 5.7, -8), Color3.fromRGB(150, 75, 65), Enum.Material.Brick)
	makePart(s3, "FireplaceHole", Vector3.new(1.2, 4, 5), baseCenter * CFrame.new(-33.1, 3.2, -8), Color3.fromRGB(25, 25, 28), Enum.Material.Slate)
	makePart(s3, "Bookshelf1", Vector3.new(2.4, 11, 8), baseCenter * CFrame.new(-34.2, 6.7, -20), Color3.fromRGB(110, 68, 36), Enum.Material.Wood)
	makePart(s3, "Bookshelf2", Vector3.new(2.4, 11, 8), baseCenter * CFrame.new(-34.2, 6.7, 4), Color3.fromRGB(110, 68, 36), Enum.Material.Wood)
	makePart(s3, "GrandPiano", Vector3.new(7.5, 3.4, 9), baseCenter * CFrame.new(-22, 2.9, 16), Color3.fromRGB(25, 26, 30), Enum.Material.SmoothPlastic)
	makePart(s3, "PianoKeys", Vector3.new(6.5, 0.4, 1.3), baseCenter * CFrame.new(-22, 3.7, 11), Color3.fromRGB(245, 245, 245), Enum.Material.SmoothPlastic)
	makePart(s3, "PianoBench", Vector3.new(4.5, 1.8, 2), baseCenter * CFrame.new(-22, 2.1, 9.2), Color3.fromRGB(35, 35, 40), Enum.Material.Fabric)
	makePart(s3, "ClockTower", Vector3.new(2.4, 10, 2.4), baseCenter * CFrame.new(-34, 6.2, 28), Color3.fromRGB(105, 65, 35), Enum.Material.Wood)
	makePart(s3, "TVStand", Vector3.new(13, 2, 2.6), baseCenter * CFrame.new(-18, 2.2, -19), Color3.fromRGB(45, 42, 40), Enum.Material.Wood)
	makePart(s3, "TVScreen", Vector3.new(12, 6, 0.4), baseCenter * CFrame.new(-18, 6.8, -19.2), Color3.fromRGB(30, 35, 45), Enum.Material.SmoothPlastic)
	table.insert(stages, {Model = s3, Price = 140, Title = "3. Рояль, камин, библиотека и гостиная", Income = 0})

	-- 4. Большая кухня, столовая на 8 персон и кристалло-бур (+4/сек) (220 💎)
	local s4 = Instance.new("Model", island)
	makePart(s4, "DiningTable", Vector3.new(14, 2.2, 6), baseCenter * CFrame.new(14, 2.3, -10), Color3.fromRGB(135, 88, 48), Enum.Material.WoodPlanks)
	for cIdx = -2, 2 do
		makePart(s4, "ChairN_" .. cIdx, Vector3.new(2.2, 1.6, 2.2), baseCenter * CFrame.new(14 + cIdx * 2.8, 2, -14), Color3.fromRGB(75, 80, 92), Enum.Material.Fabric)
		makePart(s4, "ChairS_" .. cIdx, Vector3.new(2.2, 1.6, 2.2), baseCenter * CFrame.new(14 + cIdx * 2.8, 2, -6), Color3.fromRGB(75, 80, 92), Enum.Material.Fabric)
	end
	makePart(s4, "KitchenMain", Vector3.new(24, 3.4, 3.8), baseCenter * CFrame.new(18, 2.9, 33.5), Color3.fromRGB(235, 238, 242), Enum.Material.Marble)
	makePart(s4, "KitchenIsland", Vector3.new(15, 3.2, 3.5), baseCenter * CFrame.new(18, 2.8, 24), Color3.fromRGB(60, 68, 82), Enum.Material.Marble)
	makePart(s4, "Fridge", Vector3.new(4.5, 9.5, 4.5), baseCenter * CFrame.new(3, 5.95, 33.5), Color3.fromRGB(190, 198, 208), Enum.Material.Metal)
	makePart(s4, "DrillBase", Vector3.new(7, 2, 7), baseCenter * CFrame.new(-10, 2.2, 28), Color3.fromRGB(55, 62, 75), Enum.Material.Metal)
	makePart(s4, "DrillCrystal", Vector3.new(2.8, 7, 2.8), baseCenter * CFrame.new(-10, 6.7, 28) * CFrame.Angles(0, math.rad(45), 0), Color3.fromRGB(45, 185, 240), Enum.Material.Glass)
	table.insert(stages, {Model = s4, Price = 220, Title = "4. Кухня, столовая на 8 персон и бур (+4/сек)", Income = 4})
	-- 5. Изящная парадная лестница с перилами и пол 2-го этажа (340 💎)
	local s5 = Instance.new("Model", island)
	makePart(s5, "Floor2", Vector3.new(74, 1.2, 52), baseCenter * CFrame.new(0, 16.8, 11), Color3.fromRGB(145, 95, 55), Enum.Material.WoodPlanks)
	buildElegantStaircase(s5, baseCenter * CFrame.new(27, 1.2, -31), 15.6, 16.2, 8.5, 16)
	table.insert(stages, {Model = s5, Price = 340, Title = "5. Парадная лестница и 2-й этаж", Income = 0})

	-- 6. Стены 2-го этажа, спальня, спортзал, бильярд и кабинет (500 💎)
	local s6 = Instance.new("Model", island)
	makePart(s6, "BackW2", Vector3.new(74, 13, 1.6), baseCenter * CFrame.new(0, 23.9, 36.2), Color3.fromRGB(235, 232, 225), Enum.Material.SmoothPlastic)
	makePart(s6, "LeftW2", Vector3.new(1.6, 13, 71), baseCenter * CFrame.new(-36.2, 23.9, 0), Color3.fromRGB(235, 232, 225), Enum.Material.SmoothPlastic)
	makePart(s6, "RightW2", Vector3.new(1.6, 13, 71), baseCenter * CFrame.new(36.2, 23.9, 0), Color3.fromRGB(235, 232, 225), Enum.Material.SmoothPlastic)
	makePart(s6, "FrontW2", Vector3.new(74, 13, 1.6), baseCenter * CFrame.new(0, 23.9, -36.2), Color3.fromRGB(235, 232, 225), Enum.Material.SmoothPlastic)
	makePart(s6, "BalconyGlass", Vector3.new(56, 3.6, 0.6), baseCenter * CFrame.new(-8, 19.2, -14.6), Color3.fromRGB(150, 215, 245), Enum.Material.Glass, 0.35)
	makePart(s6, "BedFrame", Vector3.new(12, 1.8, 14), baseCenter * CFrame.new(21, 18.3, 24), Color3.fromRGB(115, 72, 42), Enum.Material.Wood)
	makePart(s6, "Mattress", Vector3.new(11.2, 1.2, 13.2), baseCenter * CFrame.new(21, 19.6, 24), Color3.fromRGB(242, 244, 248), Enum.Material.Fabric)
	makePart(s6, "Blanket", Vector3.new(11.4, 1.3, 9), baseCenter * CFrame.new(21, 19.65, 22), Color3.fromRGB(55, 125, 200), Enum.Material.Fabric)
	makePart(s6, "Wardrobe", Vector3.new(3.2, 11, 14), baseCenter * CFrame.new(33.8, 22.9, 20), Color3.fromRGB(120, 76, 44), Enum.Material.Wood)
	makePart(s6, "TreadmillBase", Vector3.new(4, 1.2, 8), baseCenter * CFrame.new(28, 18, -2), Color3.fromRGB(40, 44, 52), Enum.Material.Metal)
	makePart(s6, "TreadmillPanel", Vector3.new(4, 4.5, 0.8), baseCenter * CFrame.new(28, 20.5, -5.6), Color3.fromRGB(40, 44, 52), Enum.Material.Metal)
	makePart(s6, "GymMat", Vector3.new(8, 0.3, 10), baseCenter * CFrame.new(18, 17.55, -2), Color3.fromRGB(55, 135, 210), Enum.Material.Fabric)
	makePart(s6, "PoolTableFrame", Vector3.new(11, 2.4, 6.5), baseCenter * CFrame.new(2, 18.6, 12), Color3.fromRGB(110, 68, 36), Enum.Material.Wood)
	makePart(s6, "PoolTableCloth", Vector3.new(9.8, 0.3, 5.3), baseCenter * CFrame.new(2, 19.9, 12), Color3.fromRGB(35, 145, 70), Enum.Material.Fabric)
	makePart(s6, "PCDesk", Vector3.new(12, 2.6, 4.5), baseCenter * CFrame.new(-16, 18.7, 2), Color3.fromRGB(55, 42, 35), Enum.Material.Wood)
	makePart(s6, "PCMonitor1", Vector3.new(4.5, 2.8, 0.3), baseCenter * CFrame.new(-18.5, 21.3, 0.6), Color3.fromRGB(30, 35, 45), Enum.Material.SmoothPlastic)
	makePart(s6, "PCMonitor2", Vector3.new(4.5, 2.8, 0.3), baseCenter * CFrame.new(-13.5, 21.3, 0.6), Color3.fromRGB(30, 35, 45), Enum.Material.SmoothPlastic)
	makePart(s6, "PCChair", Vector3.new(3, 1.8, 3), baseCenter * CFrame.new(-16, 18.3, 5.8), Color3.fromRGB(165, 45, 50), Enum.Material.Fabric)
	table.insert(stages, {Model = s6, Price = 500, Title = "6. Спальня, спортзал, бильярд и кабинет", Income = 0})

	-- 7. Золотой обелиск-генератор (+10/сек) (750 💎)
	local s7 = Instance.new("Model", island)
	makePart(s7, "ReactorBase", Vector3.new(9, 2.2, 9), baseCenter * CFrame.new(-16, 18.5, 26), Color3.fromRGB(60, 65, 78), Enum.Material.Metal)
	makePart(s7, "ReactorPillar", Vector3.new(3.5, 7.5, 3.5), baseCenter * CFrame.new(-16, 23.3, 26) * CFrame.Angles(0, math.rad(45), 0), Color3.fromRGB(235, 185, 40), Enum.Material.Metal)
	table.insert(stages, {Model = s7, Price = 750, Title = "7. Золотой генератор (+10/сек)", Income = 10})

	-- 8. Крыша с красивой лестницей, открытым люком, светом и вертолётной площадкой (+18/сек) (1 100 💎)
	local s8 = Instance.new("Model", island)
	makePart(s8, "RoofRight", Vector3.new(61, 1.6, 77), baseCenter * CFrame.new(7.5, 31.2, 0), Color3.fromRGB(55, 62, 75), Enum.Material.Slate)
	makePart(s8, "RoofLeftBack", Vector3.new(16, 1.6, 33), baseCenter * CFrame.new(-30, 31.2, 22), Color3.fromRGB(55, 62, 75), Enum.Material.Slate)
	makePart(s8, "RoofLeftFront", Vector3.new(16, 1.6, 25), baseCenter * CFrame.new(-30, 31.2, -26), Color3.fromRGB(55, 62, 75), Enum.Material.Slate)
	makePart(s8, "RoofEdgeStrip", Vector3.new(4, 1.6, 19), baseCenter * CFrame.new(-36, 31.2, -4), Color3.fromRGB(55, 62, 75), Enum.Material.Slate)
	buildElegantStaircase(s8, baseCenter * CFrame.new(-28.5, 17.4, 5) * CFrame.Angles(0, math.rad(180), 0), 14.6, 16.5, 7.5, 15)
	addSoftLamp(s8, baseCenter * CFrame.new(-16, 16, -8))
	addSoftLamp(s8, baseCenter * CFrame.new(16, 16, 10))
	addSoftLamp(s8, baseCenter * CFrame.new(-12, 30.1, 10))
	addSoftLamp(s8, baseCenter * CFrame.new(18, 30.1, 14))
	makePart(s8, "Helipad", Vector3.new(24, 0.5, 24), baseCenter * CFrame.new(16, 32.2, -14), Color3.fromRGB(45, 48, 55), Enum.Material.Slate)
	makePart(s8, "HeliH1", Vector3.new(2.2, 0.6, 12), baseCenter * CFrame.new(12, 32.3, -14), Color3.fromRGB(240, 195, 45), Enum.Material.SmoothPlastic)
	makePart(s8, "HeliH2", Vector3.new(2.2, 0.6, 12), baseCenter * CFrame.new(20, 32.3, -14), Color3.fromRGB(240, 195, 45), Enum.Material.SmoothPlastic)
	makePart(s8, "HeliH3", Vector3.new(8, 0.6, 2.2), baseCenter * CFrame.new(16, 32.3, -14), Color3.fromRGB(240, 195, 45), Enum.Material.SmoothPlastic)
	makePart(s8, "SpireBase", Vector3.new(8, 5, 8), baseCenter * CFrame.new(-10, 34.5, 18), Color3.fromRGB(65, 72, 85), Enum.Material.Metal)
	makePart(s8, "SpireNeedle", Vector3.new(2, 16, 2), baseCenter * CFrame.new(-10, 45, 18) * CFrame.Angles(0, math.rad(45), 0), Color3.fromRGB(235, 185, 45), Enum.Material.Metal)
	table.insert(stages, {Model = s8, Price = 1100, Title = "8. Крыша, Вертолётная площадка и Шпиль (+18/сек)", Income = 18})
	-- КОМПЛЕКС 2: НАУЧНАЯ ЛАБОРАТОРИЯ И КРИСТАЛЬНАЯ ШАХТА (СЛЕВА)
	local labCenter = lookAtCenter * CFrame.new(-58, 4.6, 16)

	local s9 = Instance.new("Model", island)
	makePart(s9, "LabFloor", Vector3.new(36, 1.2, 44), labCenter * CFrame.new(0, 0.6, 0), Color3.fromRGB(75, 82, 95), Enum.Material.Concrete)
	table.insert(stages, {Model = s9, Price = 1500, Title = "9. Фундамент Научной Лаборатории", Income = 0})

	local s10 = Instance.new("Model", island)
	makePart(s10, "LabBack", Vector3.new(36, 11, 1.5), labCenter * CFrame.new(0, 6.7, 21.25), Color3.fromRGB(225, 228, 232), Enum.Material.SmoothPlastic)
	makePart(s10, "LabLeft", Vector3.new(1.5, 11, 41), labCenter * CFrame.new(-17.25, 6.7, 0), Color3.fromRGB(225, 228, 232), Enum.Material.SmoothPlastic)
	makePart(s10, "LabGlass", Vector3.new(1, 10, 38), labCenter * CFrame.new(17.25, 6.2, 0), Color3.fromRGB(145, 215, 205), Enum.Material.Glass, 0.4)
	makePart(s10, "LabFrontL", Vector3.new(12, 11, 1.5), labCenter * CFrame.new(-12, 6.7, -21.25), Color3.fromRGB(225, 228, 232), Enum.Material.SmoothPlastic)
	makePart(s10, "LabFrontR", Vector3.new(12, 11, 1.5), labCenter * CFrame.new(12, 6.7, -21.25), Color3.fromRGB(225, 228, 232), Enum.Material.SmoothPlastic)
	table.insert(stages, {Model = s10, Price = 2000, Title = "10. Стеклянный корпус Лаборатории", Income = 0})

	local s11 = Instance.new("Model", island)
	makePart(s11, "SuperComp1", Vector3.new(4, 8, 5), labCenter * CFrame.new(-12, 5.2, 13), Color3.fromRGB(45, 50, 62), Enum.Material.Metal)
	makePart(s11, "LabDesk", Vector3.new(10, 2.4, 4), labCenter * CFrame.new(-6, 2.4, -4), Color3.fromRGB(230, 235, 240), Enum.Material.SmoothPlastic)
	makePart(s11, "BioBed", Vector3.new(8, 1.8, 14), labCenter * CFrame.new(10, 2.1, 6), Color3.fromRGB(105, 70, 42), Enum.Material.Wood)
	for gIdx = -4, 4, 4 do
		makePart(s11, "BioPlant_" .. gIdx, Vector3.new(2.2, 3, 2.2), labCenter * CFrame.new(10, 4.2, 6 + gIdx), Color3.fromRGB(55, 175, 75), Enum.Material.Grass)
	end
	table.insert(stages, {Model = s11, Price = 2600, Title = "11. Био-Оранжерея автофарма (+15/сек)", Income = 15})

	local s12 = Instance.new("Model", island)
	makePart(s12, "SynthBase", Vector3.new(8, 2, 8), labCenter * CFrame.new(0, 2.2, 13), Color3.fromRGB(55, 62, 75), Enum.Material.Metal)
	makePart(s12, "SynthCore", Vector3.new(3, 7, 3), labCenter * CFrame.new(0, 6.7, 13) * CFrame.Angles(0, math.rad(45), 0), Color3.fromRGB(60, 185, 235), Enum.Material.Glass)
	table.insert(stages, {Model = s12, Price = 3400, Title = "12. Синтезатор кристаллов (+25/сек)", Income = 25})

	local s13 = Instance.new("Model", island)
	makePart(s13, "LabRoof", Vector3.new(38, 1.4, 46), labCenter * CFrame.new(0, 12.8, 0), Color3.fromRGB(55, 62, 75), Enum.Material.Slate)
	addSoftLamp(s13, labCenter * CFrame.new(0, 11.9, 0), Vector3.new(5, 0.35, 5), Color3.fromRGB(220, 240, 255))
	makePart(s13, "QBase", Vector3.new(8, 4, 8), labCenter * CFrame.new(0, 15.5, 0), Color3.fromRGB(215, 175, 55), Enum.Material.Metal)
	makePart(s13, "QPrism", Vector3.new(3.2, 10, 3.2), labCenter * CFrame.new(0, 22.5, 0) * CFrame.Angles(0, math.rad(45), 0), Color3.fromRGB(150, 95, 220), Enum.Material.Glass)
	table.insert(stages, {Model = s13, Price = 4400, Title = "13. Крыша и Квантовый обелиск (+35/сек)", Income = 35})

	local mineCF = lookAtCenter * CFrame.new(-62, 4.6, 82)
	local s14 = Instance.new("Model", island)
	makePart(s14, "MinePad", Vector3.new(24, 1, 22), mineCF * CFrame.new(0, 0.5, 0), Color3.fromRGB(95, 100, 108), Enum.Material.Slate)
	makePart(s14, "MineFrame1", Vector3.new(2, 11, 2), mineCF * CFrame.new(-7, 6, -6), Color3.fromRGB(60, 65, 75), Enum.Material.Metal)
	makePart(s14, "MineFrame2", Vector3.new(2, 11, 2), mineCF * CFrame.new(7, 6, -6), Color3.fromRGB(60, 65, 75), Enum.Material.Metal)
	makePart(s14, "MineBeam", Vector3.new(18, 2, 3), mineCF * CFrame.new(0, 12, -6), Color3.fromRGB(220, 170, 45), Enum.Material.Metal)
	makePart(s14, "MineDrill", Vector3.new(2.5, 9, 2.5), mineCF * CFrame.new(0, 6.5, -6), Color3.fromRGB(140, 145, 155), Enum.Material.Metal)
	makePart(s14, "MineOre1", Vector3.new(4, 5, 4), mineCF * CFrame.new(-4, 3, 4) * CFrame.Angles(0, math.rad(25), 0), Color3.fromRGB(45, 185, 235), Enum.Material.Glass)
	makePart(s14, "MineOre2", Vector3.new(3.5, 4, 3.5), mineCF * CFrame.new(5, 2.5, 5) * CFrame.Angles(0, math.rad(-20), 0), Color3.fromRGB(235, 185, 45), Enum.Material.Metal)
	table.insert(stages, {Model = s14, Price = 5600, Title = "14. Кристальная Шахта автофарма (+50/сек)", Income = 50})

	-- КОМПЛЕКС 3: ЗОНА ОТДЫХА, МАЯК, ЭНЕРГО-ВЫШКА И ЗАЛ ТРОФЕЕВ (ЭТАПЫ 15–20)
	local parkCenter = lookAtCenter * CFrame.new(-58, 4.6, -24)

	local s15 = Instance.new("Model", island)
	makePart(s15, "DeckFloor", Vector3.new(26, 0.8, 22), parkCenter * CFrame.new(0, 0.4, 0), Color3.fromRGB(150, 100, 55), Enum.Material.WoodPlanks)
	makePart(s15, "BarCounter", Vector3.new(13, 3.2, 3), parkCenter * CFrame.new(0, 2.4, 5), Color3.fromRGB(115, 72, 42), Enum.Material.Wood)
	makePart(s15, "Grill", Vector3.new(4, 3, 2.5), parkCenter * CFrame.new(-8, 2.3, 5), Color3.fromRGB(40, 44, 50), Enum.Material.Metal)
	for sIdx = -4, 4, 4 do
		makePart(s15, "BarStool_" .. sIdx, Vector3.new(1.8, 2.2, 1.8), parkCenter * CFrame.new(sIdx, 1.9, 2), Color3.fromRGB(185, 65, 65), Enum.Material.SmoothPlastic)
	end
	table.insert(stages, {Model = s15, Price = 6800, Title = "15. Барбекю-терраса и бар", Income = 0})

	local s16 = Instance.new("Model", island)
	makePart(s16, "CinemaFrame", Vector3.new(18, 10, 1.2), parkCenter * CFrame.new(-16, 5.8, -6) * CFrame.Angles(0, math.rad(35), 0), Color3.fromRGB(35, 38, 48), Enum.Material.Metal)
	makePart(s16, "CinemaScreen", Vector3.new(16, 8.5, 0.4), parkCenter * CFrame.new(-16, 5.8, -5.5) * CFrame.Angles(0, math.rad(35), 0), Color3.fromRGB(55, 130, 200), Enum.Material.SmoothPlastic)
	makePart(s16, "Pouf1", Vector3.new(4.5, 1.4, 4.5), parkCenter * CFrame.new(-8, 1.5, -12), Color3.fromRGB(220, 145, 45), Enum.Material.Fabric)
	makePart(s16, "Pouf2", Vector3.new(4.5, 1.4, 4.5), parkCenter * CFrame.new(-13, 1.5, -15), Color3.fromRGB(55, 165, 105), Enum.Material.Fabric)
	table.insert(stages, {Model = s16, Price = 8200, Title = "16. Кинотеатр под открытым небом", Income = 0})

	local s17 = Instance.new("Model", island)
	makePart(s17, "FountainBowl", Vector3.new(15, 1.8, 15), lookAtCenter * CFrame.new(30, 5.5, -48), Color3.fromRGB(230, 235, 240), Enum.Material.Marble)
	makePart(s17, "FountainWater", Vector3.new(13, 1.9, 13), lookAtCenter * CFrame.new(30, 5.6, -48), Color3.fromRGB(50, 180, 235), Enum.Material.Glass, 0.25)
	makePart(s17, "FountainPillar", Vector3.new(3, 6.5, 3), lookAtCenter * CFrame.new(30, 8.7, -48), Color3.fromRGB(225, 185, 65), Enum.Material.Marble)
	table.insert(stages, {Model = s17, Price = 9800, Title = "17. Мраморный Фонтан (+45/сек)", Income = 45})

	local lighthouseCF = lookAtCenter * CFrame.new(82, 4.6, -60)
	local s18 = Instance.new("Model", island)
	makePart(s18, "LHBase", Vector3.new(13, 9, 13), lighthouseCF * CFrame.new(0, 4.5, 0), Color3.fromRGB(235, 238, 245), Enum.Material.Brick)
	makePart(s18, "LHMid", Vector3.new(11, 9, 11), lighthouseCF * CFrame.new(0, 13.5, 0), Color3.fromRGB(195, 60, 65), Enum.Material.Brick)
	makePart(s18, "LHTop", Vector3.new(9, 9, 9), lighthouseCF * CFrame.new(0, 22.5, 0), Color3.fromRGB(235, 238, 245), Enum.Material.Brick)
	makePart(s18, "LHBeam", Vector3.new(5.5, 5.5, 5.5), lighthouseCF * CFrame.new(0, 29.5, 0), Color3.fromRGB(255, 225, 120), Enum.Material.Neon)
	makePart(s18, "LHRoof", Vector3.new(11, 2.5, 11), lighthouseCF * CFrame.new(0, 33.5, 0), Color3.fromRGB(45, 55, 78), Enum.Material.Metal)
	table.insert(stages, {Model = s18, Price = 11500, Title = "18. Береговой Маяк (+65/сек)", Income = 65})

	local solarCF = lookAtCenter * CFrame.new(82, 4.6, 66)
	local s19 = Instance.new("Model", island)
	makePart(s19, "SolarBase", Vector3.new(20, 1.2, 20), solarCF * CFrame.new(0, 0.6, 0), Color3.fromRGB(65, 72, 85), Enum.Material.Concrete)
	makePart(s19, "SolarMast", Vector3.new(3, 16, 3), solarCF * CFrame.new(0, 8.6, 0), Color3.fromRGB(180, 185, 195), Enum.Material.Metal)
	makePart(s19, "SolarPanel1", Vector3.new(16, 0.5, 7), solarCF * CFrame.new(0, 17, -4) * CFrame.Angles(math.rad(25), 0, 0), Color3.fromRGB(30, 85, 175), Enum.Material.Glass)
	makePart(s19, "SolarPanel2", Vector3.new(16, 0.5, 7), solarCF * CFrame.new(0, 17, 4) * CFrame.Angles(math.rad(-25), 0, 0), Color3.fromRGB(30, 85, 175), Enum.Material.Glass)
	table.insert(stages, {Model = s19, Price = 13500, Title = "19. Солнечная Энерго-Вышка (+85/сек)", Income = 85})

	local hallCF = lookAtCenter * CFrame.new(30, 4.6, 82)
	local s20 = Instance.new("Model", island)
	makePart(s20, "HallFloor", Vector3.new(38, 1.2, 22), hallCF * CFrame.new(0, 0.6, 0), Color3.fromRGB(240, 242, 248), Enum.Material.Marble)
	makePart(s20, "HallBack", Vector3.new(38, 11, 1.6), hallCF * CFrame.new(0, 6.7, 10.2), Color3.fromRGB(65, 72, 88), Enum.Material.SmoothPlastic)
	makePart(s20, "HallRoof", Vector3.new(40, 1.4, 24), hallCF * CFrame.new(0, 12.8, 0), Color3.fromRGB(215, 175, 55), Enum.Material.Metal)
	addSoftLamp(s20, hallCF * CFrame.new(0, 11.9, 0))
	for tIdx = -1, 1 do
		makePart(s20, "Ped_" .. tIdx, Vector3.new(5.5, 2.8, 5.5), hallCF * CFrame.new(tIdx * 11, 2.6, 2), Color3.fromRGB(45, 50, 62), Enum.Material.Marble)
		makePart(s20, "Trophy_" .. tIdx, Vector3.new(2.5, 6, 2.5), hallCF * CFrame.new(tIdx * 11, 7, 2) * CFrame.Angles(0, math.rad(45), 0), Color3.fromRGB(235, 185, 45), Enum.Material.Metal)
	end
	table.insert(stages, {Model = s20, Price = 16000, Title = "20. Зал Трофеев (+100/сек)", Income = 100})
	-- КОМПЛЕКС 4: ВЫСОКИЙ ЗАБОР (22 СТАДА), ЛАЗЕРНЫЕ ВОРОТА И МОНУМЕНТ ИМПЕРИИ (ЭТАПЫ 21–24)

	local function buildTallFenceX(model, xPos, zStart, zEnd)
		local len = math.abs(zEnd - zStart)
		local zMid = (zStart + zEnd) / 2
		makePart(model, "WallSolid", Vector3.new(3, 14, len), lookAtCenter * CFrame.new(xPos, 10.8, zMid), Color3.fromRGB(228, 224, 216), Enum.Material.Brick)
		makePart(model, "RailTop", Vector3.new(1.5, 1, len), lookAtCenter * CFrame.new(xPos, 24.5, zMid), Color3.fromRGB(45, 50, 62), Enum.Material.Metal)
		for z = zStart, zEnd, 4 do
			makePart(model, "Bar", Vector3.new(0.7, 7, 0.7), lookAtCenter * CFrame.new(xPos, 21, z), Color3.fromRGB(45, 50, 62), Enum.Material.Metal)
			makePart(model, "Spike", Vector3.new(0.9, 1.4, 0.9), lookAtCenter * CFrame.new(xPos, 25.5, z), Color3.fromRGB(225, 180, 50), Enum.Material.Metal)
		end
	end

	local function buildTallFenceZ(model, zPos, xStart, xEnd)
		local len = math.abs(xEnd - xStart)
		local xMid = (xStart + xEnd) / 2
		makePart(model, "WallSolid", Vector3.new(len, 14, 3), lookAtCenter * CFrame.new(xMid, 10.8, zPos), Color3.fromRGB(228, 224, 216), Enum.Material.Brick)
		makePart(model, "RailTop", Vector3.new(len, 1, 1.5), lookAtCenter * CFrame.new(xMid, 24.5, zPos), Color3.fromRGB(45, 50, 62), Enum.Material.Metal)
		for x = xStart, xEnd, 4 do
			makePart(model, "Bar", Vector3.new(0.7, 7, 0.7), lookAtCenter * CFrame.new(x, 21, zPos), Color3.fromRGB(45, 50, 62), Enum.Material.Metal)
			makePart(model, "Spike", Vector3.new(0.9, 1.4, 0.9), lookAtCenter * CFrame.new(x, 25.5, zPos), Color3.fromRGB(225, 180, 50), Enum.Material.Metal)
		end
	end

	local s21 = Instance.new("Model", island)
	buildTallFenceX(s21, -104, -90, 112)
	buildTallFenceX(s21, 104, -90, 112)
	table.insert(stages, {Model = s21, Price = 18500, Title = "21. Высокие боковые стены Империи", Income = 0})

	local s22 = Instance.new("Model", island)
	buildTallFenceZ(s22, 112, -104, 104)
	buildTallFenceZ(s22, -90, -104, -14)
	buildTallFenceZ(s22, -90, 14, 104)
	makePart(s22, "GatePillarL", Vector3.new(5.5, 23, 5.5), lookAtCenter * CFrame.new(-11.5, 15.3, -90), Color3.fromRGB(238, 234, 226), Enum.Material.Marble)
	makePart(s22, "GatePillarR", Vector3.new(5.5, 23, 5.5), lookAtCenter * CFrame.new(11.5, 15.3, -90), Color3.fromRGB(238, 234, 226), Enum.Material.Marble)
	makePart(s22, "GateArch", Vector3.new(29, 3.5, 6), lookAtCenter * CFrame.new(0, 27.5, -90), Color3.fromRGB(45, 50, 62), Enum.Material.Metal)

	local laserDoor = makePart(s22, "LaserDoor", Vector3.new(18, 20, 0.8), lookAtCenter * CFrame.new(0, 14.5, -90), Color3.fromRGB(255, 45, 65), Enum.Material.Neon, 0.45)
	laserDoor.CanCollide = false
	laserDoor.Touched:Connect(function(hit)
		if laserDoor.Transparency > 0.9 then return end
		local char = hit:FindFirstAncestorOfClass("Model")
		local guest = char and players:GetPlayerFromCharacter(char)
		if not guest then return end
		local allowedMap = islandAllowedGuests[owner.UserId]
		if guest ~= owner and not (allowedMap and allowedMap[guest.UserId]) then
			local root = char:FindFirstChild("HumanoidRootPart")
			if root then
				root.CFrame = lookAtCenter * CFrame.new(0, 5.5, -98)
			end
		end
	end)

	local terminal = makePart(s22, "AccessTerminal", Vector3.new(2.2, 5.5, 2.2), lookAtCenter * CFrame.new(15.5, 6.5, -86), Color3.fromRGB(35, 42, 58), Enum.Material.Metal)
	setLabel(terminal, "🔐 ДОСТУП К ОСТРОВУ [E]", Color3.fromRGB(255, 120, 130), 3.6, 40)
	local gatePrompt = Instance.new("ProximityPrompt")
	gatePrompt.Name = "GateAccessPrompt"
	gatePrompt.ActionText = "Настроить доступ друзей"
	gatePrompt.ObjectText = "Лазерные ворота"
	gatePrompt.RequiresLineOfSight = false
	gatePrompt.MaxActivationDistance = 14
	gatePrompt.Parent = terminal
	table.insert(stages, {Model = s22, Price = 21500, Title = "22. Высокий забор и Лазерные Ворота", Income = 0})

	local s23 = Instance.new("Model", island)
	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			local zPos = (sz == -1) and -90 or 112
			makePart(s23, "CornerTower", Vector3.new(9.5, 24, 9.5), lookAtCenter * CFrame.new(sx * 104, 15.8, zPos), Color3.fromRGB(225, 220, 212), Enum.Material.Brick)
			makePart(s23, "TowerRoof", Vector3.new(11.5, 2.5, 11.5), lookAtCenter * CFrame.new(sx * 104, 29, zPos), Color3.fromRGB(220, 175, 55), Enum.Material.Metal)
		end
	end
	table.insert(stages, {Model = s23, Price = 25000, Title = "23. Угловые Сторожевые Башни", Income = 0})

	local s24 = Instance.new("Model", island)
	makePart(s24, "FinalBase", Vector3.new(18, 4, 18), lookAtCenter * CFrame.new(-18, 6.6, 88), Color3.fromRGB(235, 232, 225), Enum.Material.Marble)
	makePart(s24, "FinalRing", Vector3.new(20, 1.5, 20), lookAtCenter * CFrame.new(-18, 23, 88), Color3.fromRGB(215, 175, 55), Enum.Material.Metal)
	makePart(s24, "FinalSpire", Vector3.new(3.5, 30, 3.5), lookAtCenter * CFrame.new(-18, 25, 88) * CFrame.Angles(0, math.rad(45), 0), Color3.fromRGB(235, 195, 55), Enum.Material.Metal)
	table.insert(stages, {Model = s24, Price = 30000, Title = "24. МОНУМЕНТ ИМПЕРИИ (+150/сек)", Income = 150})
	local btnPositions = {
		baseCenter * CFrame.new(0, 0.4, -43),
		baseCenter * CFrame.new(0, 1.5, 0),
		baseCenter * CFrame.new(-10, 1.5, -12),
		baseCenter * CFrame.new(12, 1.5, -2),
		baseCenter * CFrame.new(10, 1.5, -18),
		baseCenter * CFrame.new(0, 17.7, 2),
		baseCenter * CFrame.new(-14, 17.7, 8),
		baseCenter * CFrame.new(0, 17.7, -6),
		labCenter * CFrame.new(0, 0.4, -26),
		labCenter * CFrame.new(0, 1.5, 0),
		labCenter * CFrame.new(-6, 1.5, 4),
		labCenter * CFrame.new(6, 1.5, 4),
		labCenter * CFrame.new(0, 1.5, -10),
		mineCF * CFrame.new(0, 0.4, -14),
		parkCenter * CFrame.new(0, 0.4, -15),
		parkCenter * CFrame.new(-10, 1.1, -2),
		lookAtCenter * CFrame.new(30, 4.9, -60),
		lighthouseCF * CFrame.new(0, 0.4, -11),
		solarCF * CFrame.new(0, 0.4, -13),
		hallCF * CFrame.new(0, 0.4, -14),
		lookAtCenter * CFrame.new(0, 4.9, -44),
		lookAtCenter * CFrame.new(0, 4.9, -76),
		lookAtCenter * CFrame.new(0, 4.9, -44),
		lookAtCenter * CFrame.new(-18, 4.9, 74)
	}

	local buttons = {}
	local passiveIncome = 0
	local debounce = false

	local function setStageVisible(model, visible)
		for _, p in ipairs(model:GetChildren()) do
			if p:IsA("BasePart") then
				if p:GetAttribute("OrigT") == nil then p:SetAttribute("OrigT", p.Transparency) end
				p.Transparency = visible and p:GetAttribute("OrigT") or 1
				if p.Name ~= "LaserDoor" then
					p.CanCollide = visible
				end
			end
		end
	end

	local function setBtnActive(btn, active)
		btn.Transparency = active and 0.15 or 1
		btn:SetAttribute("Active", active)
		local g = btn:FindFirstChildOfClass("BillboardGui")
		if g then g.Enabled = active end
	end

	for idx, stInfo in ipairs(stages) do
		local isAlreadyBuilt = (idx <= savedStage)
		setStageVisible(stInfo.Model, isAlreadyBuilt)
		if isAlreadyBuilt then
			passiveIncome += stInfo.Income
		end

		local btn = makePart(island, "BuildBtn_" .. idx, Vector3.new(6, 0.5, 6), btnPositions[idx], Color3.fromRGB(50, 200, 95), Enum.Material.SmoothPlastic)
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

	playerBuildFullFuncs[owner] = function()
		local totalIncome = 0
		for idx, stInfo in ipairs(stages) do
			setStageVisible(stInfo.Model, true)
			setBtnActive(buttons[idx], false)
			totalIncome += stInfo.Income
		end
		passiveIncome = totalIncome
		local total = #stages
		playerStageProgress[owner.UserId] = total

		local st = owner:FindFirstChild("Stats")
		if st and st:FindFirstChild("BuiltCount") then
			st.BuiltCount.Value = total
		end

		playSfx("Rebirth", spawnPt)
		task.spawn(function()
			pcall(function()
				islandStore:SetAsync("Stage_" .. owner.UserId, total)
			end)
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

	local function executeRebirth()
		local ls, st = owner:FindFirstChild("leaderstats"), owner:FindFirstChild("Stats")
		if not ls or not st then return end
		local rebirthCost = 100 * (ls.Rebirths.Value + 1)
		if ls.Crystals.Value < rebirthCost then return end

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
	end

	local rebirthConn
	rebirthConn = rebirthConfirmEvent.OnServerEvent:Connect(function(sender)
		if sender == owner and island.Parent then
			executeRebirth()
		end
	end)

	rebirthPad.Touched:Connect(function(hit)
		if debounce then return end
		local p = players:GetPlayerFromCharacter(hit:FindFirstAncestorOfClass("Model"))
		if p ~= owner then return end
		local ls = owner:FindFirstChild("leaderstats")
		if not ls then return end
		local rebirthCost = 100 * (ls.Rebirths.Value + 1)
		if ls.Crystals.Value >= rebirthCost then
			debounce = true
			rebirthConfirmEvent:FireClient(owner, rebirthCost, ls.Rebirths.Value + 1)
			task.wait(1.5)
			debounce = false
		end
	end)

	island.Destroying:Connect(function()
		if rebirthConn then rebirthConn:Disconnect() end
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

	playerBuildFullFuncs[player] = nil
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
