local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")

local sharedFolder = repStorage:FindFirstChild("Shared")
local soundModule = sharedFolder and sharedFolder:FindFirstChild("SoundManager")
local SoundManager = soundModule and require(soundModule) or nil

local function playSfx(name, part, color)
	if SoundManager then
		SoundManager.Play(name, part, color)
	end
end

local function detectWaterY()
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = {workspace.Terrain}
	params.IgnoreWater = false

	local res = workspace:Raycast(Vector3.new(450, 100, 450), Vector3.new(0, -250, 0), params)
	if res and res.Material == Enum.Material.Water then
		return res.Position.Y
	end
	return 0
end

local WATER_Y = detectWaterY()

local SLOT_COORDS = {
	Vector3.new(500, WATER_Y, 0),
	Vector3.new(-500, WATER_Y, 0),
	Vector3.new(0, WATER_Y, 500),
	Vector3.new(0, WATER_Y, -500),
	Vector3.new(380, WATER_Y, 380),
	Vector3.new(-380, WATER_Y, -380)
}

local occupiedSlots = {}
local playerIslands = {}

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
	gui.Size = UDim2.new(0, 210, 0, 46)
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

local function buildRock(parent, cf, size)
	return makePart(parent, "Rock", size, cf * CFrame.Angles(math.rad(12), math.rad(25), math.rad(-8)), Color3.fromRGB(115, 120, 128), Enum.Material.Slate)
end
local function createFullIsland(owner, originPos)
	local island = Instance.new("Model")
	island.Name = "Island_" .. owner.Name
	island.Parent = workspace

	local lookAtCenter = CFrame.lookAt(originPos, Vector3.new(0, originPos.Y, 0))

	makePart(island, "BeachBase", Vector3.new(176, 3, 176), lookAtCenter * CFrame.new(0, 0.4, 0), Color3.fromRGB(238, 214, 145), Enum.Material.Sand)
	makePart(island, "BeachInner", Vector3.new(164, 2, 164), lookAtCenter * CFrame.new(0, 1.6, 0), Color3.fromRGB(242, 220, 155), Enum.Material.Sand)
	makePart(island, "GrassTier1", Vector3.new(148, 2, 148), lookAtCenter * CFrame.new(0, 2.8, 0), Color3.fromRGB(68, 178, 72), Enum.Material.Grass)
	makePart(island, "GrassTier2", Vector3.new(124, 1.5, 124), lookAtCenter * CFrame.new(0, 3.8, 8), Color3.fromRGB(58, 165, 65), Enum.Material.Grass)

	buildRock(island, lookAtCenter * CFrame.new(-74, 2, -68), Vector3.new(16, 10, 14))
	buildRock(island, lookAtCenter * CFrame.new(72, 2, -65), Vector3.new(14, 8, 18))
	buildRock(island, lookAtCenter * CFrame.new(-70, 2, 70), Vector3.new(18, 12, 15))
	buildRock(island, lookAtCenter * CFrame.new(74, 2, 68), Vector3.new(15, 9, 16))

	buildLushPalm(island, lookAtCenter * CFrame.new(-60, 3.5, -56))
	buildLushPalm(island, lookAtCenter * CFrame.new(60, 3.5, -56))
	buildLushPalm(island, lookAtCenter * CFrame.new(-62, 3.5, 58))
	buildLushPalm(island, lookAtCenter * CFrame.new(62, 3.5, 58))

	makePart(island, "MainPath", Vector3.new(10, 0.4, 52), lookAtCenter * CFrame.new(0, 3.9, -56), Color3.fromRGB(165, 155, 140), Enum.Material.Cobblestone)
	for side = -1, 1, 2 do
		for zOff = -72, -36, 18 do
			makePart(island, "LampPost", Vector3.new(0.6, 6, 0.6), lookAtCenter * CFrame.new(side * 6, 6.8, zOff), Color3.fromRGB(45, 50, 60), Enum.Material.Metal)
			local bulb = makePart(island, "LampBulb", Vector3.new(1.4, 1.4, 1.4), lookAtCenter * CFrame.new(side * 6, 10, zOff), Color3.fromRGB(255, 225, 120), Enum.Material.Neon)
			bulb.Shape = Enum.PartType.Ball
		end
	end

	makePart(island, "Pier", Vector3.new(12, 1, 32), lookAtCenter * CFrame.new(0, 2.8, -96), Color3.fromRGB(135, 88, 48), Enum.Material.WoodPlanks)
	local boatPad = makePart(island, "BoatSpawner", Vector3.new(8, 0.6, 8), lookAtCenter * CFrame.new(0, 3.5, -104), Color3.fromRGB(0, 185, 255), Enum.Material.Neon)
	setLabel(boatPad, "⛵ СПУСТИТЬ ЛОДКУ", Color3.fromRGB(120, 230, 255), 3.2, 65)

	local shopPos = lookAtCenter * CFrame.new(28, 3.8, -62)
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

	local sign = makePart(island, "OwnerSign", Vector3.new(16, 1.2, 1), lookAtCenter * CFrame.new(-28, 8, -62), Color3.fromRGB(255, 200, 0), Enum.Material.Neon)
	setLabel(sign, "🏝️ ИМПЕРИЯ: " .. owner.Name, Color3.fromRGB(255, 235, 110), 1.8, 70)
	local spawnPt = makePart(island, "SpawnPoint", Vector3.new(6, 1, 6), lookAtCenter * CFrame.new(0, 4.5, -58), Color3.fromRGB(255, 255, 255), Enum.Material.SmoothPlastic, 1)

	local powerPad = makePart(island, "UpgradePowerPad", Vector3.new(8, 0.6, 8), lookAtCenter * CFrame.new(-48, 4.6, -26), Color3.fromRGB(255, 75, 75), Enum.Material.Neon)
	local speedPad = makePart(island, "UpgradeSpeedPad", Vector3.new(8, 0.6, 8), lookAtCenter * CFrame.new(-48, 4.6, -2), Color3.fromRGB(75, 195, 255), Enum.Material.Neon)
	local rebirthPad = makePart(island, "RebirthPad", Vector3.new(9, 0.6, 9), lookAtCenter * CFrame.new(-48, 4.6, 24), Color3.fromRGB(255, 200, 0), Enum.Material.Neon)

	setLabel(powerPad, "СИЛА УДАРА (15 💎)", Color3.fromRGB(255, 120, 120), 3.2, 42)
	setLabel(speedPad, "СКОРОСТЬ (15 💎)", Color3.fromRGB(120, 220, 255), 3.2, 42)
	setLabel(rebirthPad, "REBIRTH (100+ 💎)", Color3.fromRGB(255, 220, 80), 3.2, 45)
	local baseCenter = lookAtCenter * CFrame.new(8, 4.6, 14)
	local stages = {}

	local s1 = Instance.new("Model", island)
	makePart(s1, "MarbleFloor", Vector3.new(44, 1.2, 44), baseCenter * CFrame.new(0, 0.6, 0), Color3.fromRGB(235, 238, 245), Enum.Material.Marble)
	makePart(s1, "PoolRim", Vector3.new(22, 1.4, 26), baseCenter * CFrame.new(35, 0.7, 4), Color3.fromRGB(220, 230, 240), Enum.Material.SmoothPlastic)
	makePart(s1, "PoolWater", Vector3.new(18, 1.5, 22), baseCenter * CFrame.new(35, 0.75, 4), Color3.fromRGB(0, 210, 255), Enum.Material.Neon, 0.25)
	table.insert(stages, {Model = s1, Price = 100, Title = "1. Мраморный фундамент и бассейн", Income = 0})

	local s2 = Instance.new("Model", island)
	makePart(s2, "BackW1", Vector3.new(44, 12, 1.5), baseCenter * CFrame.new(0, 7.2, 21.25), Color3.fromRGB(240, 242, 248), Enum.Material.SmoothPlastic)
	makePart(s2, "LeftW1", Vector3.new(1.5, 12, 41), baseCenter * CFrame.new(-21.25, 7.2, 0), Color3.fromRGB(240, 242, 248), Enum.Material.SmoothPlastic)
	makePart(s2, "GlassWall", Vector3.new(1, 10, 38), baseCenter * CFrame.new(21.25, 6.5, 0), Color3.fromRGB(130, 220, 255), Enum.Material.Glass, 0.45)
	makePart(s2, "FrontL1", Vector3.new(15, 12, 1.5), baseCenter * CFrame.new(-14.5, 7.2, -21.25), Color3.fromRGB(240, 242, 248), Enum.Material.SmoothPlastic)
	makePart(s2, "FrontR1", Vector3.new(15, 12, 1.5), baseCenter * CFrame.new(14.5, 7.2, -21.25), Color3.fromRGB(240, 242, 248), Enum.Material.SmoothPlastic)
	makePart(s2, "PillarL", Vector3.new(2, 12, 2), baseCenter * CFrame.new(-7, 7.2, -23), Color3.fromRGB(255, 210, 80), Enum.Material.Marble)
	makePart(s2, "PillarR", Vector3.new(2, 12, 2), baseCenter * CFrame.new(7, 7.2, -23), Color3.fromRGB(255, 210, 80), Enum.Material.Marble)
	table.insert(stages, {Model = s2, Price = 250, Title = "2. Панорамные стены и колонны", Income = 0})

	local s3 = Instance.new("Model", island)
	makePart(s3, "DrillBase", Vector3.new(8, 2, 8), baseCenter * CFrame.new(-12, 2.2, 10), Color3.fromRGB(45, 55, 70), Enum.Material.Metal)
	local drillGem = makePart(s3, "DrillGem", Vector3.new(4.5, 6.5, 4.5), baseCenter * CFrame.new(-12, 6.8, 10), Color3.fromRGB(0, 225, 255), Enum.Material.Neon)
	drillGem.Shape = Enum.PartType.Ball
	table.insert(stages, {Model = s3, Price = 450, Title = "3. Кристальный бур (+3/сек)", Income = 3})

	local s4 = Instance.new("Model", island)
	makePart(s4, "Floor2", Vector3.new(44, 1.2, 30), baseCenter * CFrame.new(0, 13.8, 7), Color3.fromRGB(145, 95, 55), Enum.Material.WoodPlanks)
	for step = 1, 10 do
		makePart(s4, "Stair_" .. step, Vector3.new(6, 1.3, 2.2), baseCenter * CFrame.new(15, 1.2 + step * 1.25, -18 + step * 1.1), Color3.fromRGB(165, 115, 65), Enum.Material.WoodPlanks)
	end
	table.insert(stages, {Model = s4, Price = 750, Title = "4. Лестница и 2-й этаж", Income = 0})

	local s5 = Instance.new("Model", island)
	makePart(s5, "BackW2", Vector3.new(44, 11, 1.5), baseCenter * CFrame.new(0, 19.8, 21.25), Color3.fromRGB(45, 55, 78), Enum.Material.SmoothPlastic)
	makePart(s5, "LeftW2", Vector3.new(1.5, 11, 29), baseCenter * CFrame.new(-21.25, 19.8, 7), Color3.fromRGB(45, 55, 78), Enum.Material.SmoothPlastic)
	makePart(s5, "RightW2", Vector3.new(1.5, 11, 29), baseCenter * CFrame.new(21.25, 19.8, 7), Color3.fromRGB(45, 55, 78), Enum.Material.SmoothPlastic)
	makePart(s5, "BalconyGlass", Vector3.new(44, 3.2, 0.6), baseCenter * CFrame.new(0, 16, -7.6), Color3.fromRGB(0, 225, 255), Enum.Material.Glass, 0.35)
	table.insert(stages, {Model = s5, Price = 1200, Title = "5. Пентхаус и стеклянный балкон", Income = 0})

	local s6 = Instance.new("Model", island)
	makePart(s6, "ReactorBase", Vector3.new(10, 2.5, 10), baseCenter * CFrame.new(-10, 15.6, 10), Color3.fromRGB(255, 195, 0), Enum.Material.Metal)
	local rCore = makePart(s6, "ReactorCore", Vector3.new(5.5, 6.5, 5.5), baseCenter * CFrame.new(-10, 20.8, 10), Color3.fromRGB(255, 215, 0), Enum.Material.Neon)
	rCore.Shape = Enum.PartType.Ball
	table.insert(stages, {Model = s6, Price = 2000, Title = "6. Золотой реактор (+8/сек)", Income = 8})

	local s7 = Instance.new("Model", island)
	makePart(s7, "RoofMain", Vector3.new(47, 1.5, 47), baseCenter * CFrame.new(0, 26, 0), Color3.fromRGB(30, 38, 58), Enum.Material.SmoothPlastic)
	makePart(s7, "RoofNeon", Vector3.new(47.6, 0.6, 47.6), baseCenter * CFrame.new(0, 26.3, 0), Color3.fromRGB(0, 255, 185), Enum.Material.Neon)
	table.insert(stages, {Model = s7, Price = 3200, Title = "7. Дизайнерская крыша", Income = 0})

	local s8 = Instance.new("Model", island)
	makePart(s8, "Spire1", Vector3.new(10, 6, 10), baseCenter * CFrame.new(0, 29.5, 0), Color3.fromRGB(255, 200, 0), Enum.Material.Metal)
	makePart(s8, "Spire2", Vector3.new(6, 6, 6), baseCenter * CFrame.new(0, 35.5, 0), Color3.fromRGB(45, 55, 80), Enum.Material.Metal)
	local megaGem = makePart(s8, "MegaBeacon", Vector3.new(8, 10, 8), baseCenter * CFrame.new(0, 44, 0), Color3.fromRGB(255, 50, 200), Enum.Material.Neon)
	megaGem.Shape = Enum.PartType.Ball
	table.insert(stages, {Model = s8, Price = 5000, Title = "8. Имперский Маяк (+15/сек)", Income = 15})
	local btnPositions = {
		baseCenter * CFrame.new(0, 0.4, -28),
		baseCenter * CFrame.new(0, 1.5, 0),
		baseCenter * CFrame.new(-12, 1.5, 0),
		baseCenter * CFrame.new(6, 1.5, -10),
		baseCenter * CFrame.new(0, 14.7, 2),
		baseCenter * CFrame.new(-10, 14.7, 0),
		baseCenter * CFrame.new(8, 14.7, 8),
		baseCenter * CFrame.new(0, 14.7, -3)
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

	for idx, stInfo in ipairs(stages) do
		setStageVisible(stInfo.Model, false)
		local btn = makePart(island, "BuildBtn_" .. idx, Vector3.new(6, 0.5, 6), btnPositions[idx], Color3.fromRGB(60, 255, 110), Enum.Material.Neon)
		btn.CanCollide = false
		setLabel(btn, stInfo.Title .. " (" .. stInfo.Price .. " 💎)", Color3.fromRGB(100, 255, 130), 3, 55)
		setBtnActive(btn, idx == 1)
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
				playSfx("BuyUpgrade", btn)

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

players.PlayerAdded:Connect(function(player)
	local slotIndex = nil
	for idx = 1, #SLOT_COORDS do
		if not occupiedSlots[idx] then
			slotIndex = idx
			break
		end
	end
	if not slotIndex then return end
	occupiedSlots[slotIndex] = player

	local island, spawnPt = createFullIsland(player, SLOT_COORDS[slotIndex])
	playerIslands[player] = island

	player.CharacterAdded:Connect(function(char)
		local root = char:WaitForChild("HumanoidRootPart")
		task.wait(0.1)
		root.CFrame = spawnPt.CFrame + Vector3.new(0, 3, 0)
	end)
end)

players.PlayerRemoving:Connect(function(player)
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
