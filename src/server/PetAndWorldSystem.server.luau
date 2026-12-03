local players = game:GetService("Players")
local lighting = game:GetService("Lighting")
local runService = game:GetService("RunService")
local dataStoreService = game:GetService("DataStoreService")
local repStorage = game:GetService("ReplicatedStorage")

local petStore = dataStoreService:GetDataStore("IslandEmpire_PetsInv_v3")

local petInvEvent = repStorage:FindFirstChild("PetInventoryEvent") or Instance.new("RemoteEvent")
petInvEvent.Name = "PetInventoryEvent"
petInvEvent.Parent = repStorage

local sharedFolder = repStorage:FindFirstChild("Shared")
local soundModule = sharedFolder and sharedFolder:FindFirstChild("SoundManager")
local SoundManager = soundModule and require(soundModule) or nil

local function playSfx(name, part)
	if SoundManager then
		SoundManager.Play(name, part)
	end
end

task.spawn(function()
	while task.wait(0.2) do
		lighting.ClockTime = (lighting.ClockTime + 0.015) % 24
	end
end)

local REALISTIC_COATS = {
	{Label = "Рыжий", Color = Color3.fromRGB(210, 125, 65)},
	{Label = "Белый", Color = Color3.fromRGB(240, 238, 234)},
	{Label = "Чёрный", Color = Color3.fromRGB(42, 44, 50)},
	{Label = "Дымчатый", Color = Color3.fromRGB(135, 140, 148)},
	{Label = "Кремовый", Color = Color3.fromRGB(232, 205, 165)},
	{Label = "Шоколадный", Color = Color3.fromRGB(115, 72, 46)}
}

local EGG_TYPES = {
	{
		Name = "Обычное Яйцо",
		Price = 250,
		Color = Color3.fromRGB(235, 235, 245),
		Offset = Vector3.new(-10, 0, 0),
		Pets = {
			{Name = "🐱 Домашний Котик", Bonus = 0.25},
			{Name = "🐶 Верный Щеня", Bonus = 0.30},
			{Name = "🦊 Лесной Лисёнок", Bonus = 0.40}
		}
	},
	{
		Name = "Золотое Яйцо",
		Price = 1500,
		Color = Color3.fromRGB(245, 195, 45),
		Offset = Vector3.new(0, 0, 0),
		Pets = {
			{Name = "🐱 Британский Кот", Bonus = 0.75},
			{Name = "🦁 Молодой Львёнок", Bonus = 0.90},
			{Name = "🐉 Янтарный Дракончик", Bonus = 1.10}
		}
	},
	{
		Name = "Мифическое Яйцо",
		Price = 6000,
		Color = Color3.fromRGB(165, 75, 245),
		Offset = Vector3.new(10, 0, 0),
		Pets = {
			{Name = "🐱 Мейн-Кун", Bonus = 1.50},
			{Name = "🐺 Полярный Волк", Bonus = 2.00},
			{Name = "👑 Императорский Кот", Bonus = 2.50, HasAura = true}
		}
	}
}

local playerPetData = {}
local activePetModels = {}

local function attachSpeedTrail(player, char)
	local root = char:WaitForChild("HumanoidRootPart", 5)
	if not root then return end

	local att0 = Instance.new("Attachment", root)
	att0.Position = Vector3.new(0, 1.5, 0)
	local att1 = Instance.new("Attachment", root)
	att1.Position = Vector3.new(0, -1.8, 0)

	local trail = Instance.new("Trail")
	trail.Name = "SpeedTrail"
	trail.Attachment0 = att0
	trail.Attachment1 = att1
	trail.Lifetime = 0.45
	trail.MinLength = 0.1
	trail.FaceCamera = true
	trail.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 225, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(120, 130, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 215, 75))
	})
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(1, 1)
	})
	trail.Enabled = false
	trail.Parent = root

	task.spawn(function()
		while char.Parent and trail.Parent do
			local st = player:FindFirstChild("Stats")
			local spdLvl = st and st:FindFirstChild("SpeedLevel") and st.SpeedLevel.Value or 1
			local isMoving = root.AssemblyLinearVelocity.Magnitude > 18
			trail.Enabled = (spdLvl >= 5 and isMoving)
			task.wait(0.25)
		end
	end)
end

local function addPetPart(model, rootPart, size, offsetCF, color, mat, trans)
	local p = Instance.new("Part")
	p.Size = size
	p.CFrame = rootPart.CFrame * offsetCF
	p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic
	p.Transparency = trans or 0
	p.CanCollide = false
	p.Massless = true
	p.Anchored = false
	p.Parent = model

	local w = Instance.new("WeldConstraint")
	w.Part0 = rootPart
	w.Part1 = p
	w.Parent = rootPart
	return p
end

local function addWedgeEar(model, rootPart, size, offsetCF, color)
	local wPart = Instance.new("WedgePart")
	wPart.Size = size
	wPart.CFrame = rootPart.CFrame * offsetCF
	wPart.Color = color
	wPart.Material = Enum.Material.SmoothPlastic
	wPart.CanCollide = false
	wPart.Massless = true
	wPart.Anchored = false
	wPart.Parent = model

	local w = Instance.new("WeldConstraint")
	w.Part0 = rootPart
	w.Part1 = wPart
	w.Parent = rootPart
	return wPart
end
local function equipPetVisual(player, petData)
	if activePetModels[player] then
		activePetModels[player]:Destroy()
		activePetModels[player] = nil
	end
	if not petData then
		player:SetAttribute("PetBonus", 0)
		player:SetAttribute("EquippedPetName", "")
		return
	end

	player:SetAttribute("PetBonus", petData.Bonus)
	player:SetAttribute("EquippedPetName", petData.Name)

	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end

	local petModel = Instance.new("Model")
	petModel.Name = "Pet_" .. player.Name

	local mainColor = Color3.fromHex(petData.HexColor or "D27D41")
	local isDog = string.find(petData.Name, "Щеня") ~= nil
	local isFox = string.find(petData.Name, "Лисёнок") ~= nil
	local isLion = string.find(petData.Name, "Львёнок") ~= nil
	local isWolf = string.find(petData.Name, "Волк") ~= nil
	local isDragon = string.find(petData.Name, "Дракон") ~= nil
	local isTopCat = petData.HasAura or string.find(petData.Name, "Императорский") ~= nil

	local body = Instance.new("Part")
	body.Name = "Body"
	body.Size = Vector3.new(2.2, 1.75, 2.2)
	body.Color = mainColor
	body.Material = Enum.Material.SmoothPlastic
	body.CanCollide = false
	body.Anchored = true
	body.CFrame = root.CFrame * CFrame.new(3, 2, 2)
	body.Parent = petModel

	for side = -1, 1, 2 do
		addPetPart(petModel, body, Vector3.new(0.45, 0.5, 0.2), CFrame.new(side * 0.55, 0.24, -1.06), Color3.fromRGB(255, 255, 255))
		addPetPart(petModel, body, Vector3.new(0.28, 0.36, 0.24), CFrame.new(side * 0.55, 0.22, -1.09), Color3.fromRGB(18, 20, 28))
		addPetPart(petModel, body, Vector3.new(0.12, 0.12, 0.26), CFrame.new(side * 0.48, 0.32, -1.1), Color3.fromRGB(255, 255, 255))
	end

	if isDog or isFox or isWolf then
		local snoutColor = isFox and Color3.fromRGB(245, 240, 235) or mainColor
		addPetPart(petModel, body, Vector3.new(1.05, 0.65, 0.75), CFrame.new(0, -0.25, -1.35), snoutColor)
		addPetPart(petModel, body, Vector3.new(0.38, 0.24, 0.25), CFrame.new(0, -0.05, -1.72), Color3.fromRGB(25, 25, 30))
	else
		addPetPart(petModel, body, Vector3.new(0.28, 0.18, 0.2), CFrame.new(0, -0.05, -1.12), isLion and Color3.fromRGB(55, 35, 30) or Color3.fromRGB(245, 135, 160))
	end

	if isDog then
		for side = -1, 1, 2 do
			addPetPart(petModel, body, Vector3.new(0.32, 1.15, 0.75), CFrame.new(side * 1.22, 0.15, -0.2) * CFrame.Angles(0, 0, math.rad(side * -14)), Color3.fromRGB(85, 52, 32))
		end
		addPetPart(petModel, body, Vector3.new(0.35, 0.85, 0.35), CFrame.new(0, 0.15, 1.35) * CFrame.Angles(math.rad(-28), 0, 0), mainColor)
	elseif isFox or isWolf then
		for side = -1, 1, 2 do
			addWedgeEar(petModel, body, Vector3.new(0.38, 0.9, 0.7), CFrame.new(side * 0.68, 1.28, -0.1) * CFrame.Angles(0, math.rad(side * 90), 0), isFox and Color3.fromRGB(35, 35, 40) or mainColor)
		end
		addPetPart(petModel, body, Vector3.new(0.65, 0.65, 1.2), CFrame.new(0, -0.15, 1.55) * CFrame.Angles(math.rad(20), 0, 0), mainColor)
		addPetPart(petModel, body, Vector3.new(0.55, 0.55, 0.6), CFrame.new(0, 0.05, 2.2) * CFrame.Angles(math.rad(20), 0, 0), Color3.fromRGB(245, 245, 245))
	elseif isLion then
		addPetPart(petModel, body, Vector3.new(2.85, 2.55, 0.95), CFrame.new(0, 0.15, -0.45), Color3.fromRGB(130, 68, 28))
		for side = -1, 1, 2 do
			addWedgeEar(petModel, body, Vector3.new(0.35, 0.65, 0.6), CFrame.new(side * 0.72, 1.3, -0.5) * CFrame.Angles(0, math.rad(side * 90), 0), mainColor)
		end
		addPetPart(petModel, body, Vector3.new(0.28, 0.28, 1.2), CFrame.new(0, -0.25, 1.5) * CFrame.Angles(math.rad(25), 0, 0), mainColor)
		addPetPart(petModel, body, Vector3.new(0.55, 0.55, 0.55), CFrame.new(0, 0.05, 2.15), Color3.fromRGB(130, 68, 28))
	elseif isDragon then
		for side = -1, 1, 2 do
			addPetPart(petModel, body, Vector3.new(0.32, 1.05, 0.32), CFrame.new(side * 0.65, 1.2, 0.1) * CFrame.Angles(math.rad(-25), 0, math.rad(side * -15)), Color3.fromRGB(245, 195, 45), Enum.Material.Metal)
			addPetPart(petModel, body, Vector3.new(1.5, 0.18, 1.0), CFrame.new(side * 1.65, 0.25, 0.1) * CFrame.Angles(0, 0, math.rad(side * 22)), Color3.fromRGB(255, 210, 75), Enum.Material.Neon)
		end
		addPetPart(petModel, body, Vector3.new(0.35, 0.35, 1.4), CFrame.new(0, -0.25, 1.6) * CFrame.Angles(math.rad(20), 0, 0), mainColor)
	else
		for side = -1, 1, 2 do
			addPetPart(petModel, body, Vector3.new(0.75, 0.05, 0.05), CFrame.new(side * 1.15, -0.02, -0.95) * CFrame.Angles(0, 0, math.rad(side * 8)), Color3.fromRGB(235, 235, 235))
			addPetPart(petModel, body, Vector3.new(0.75, 0.05, 0.05), CFrame.new(side * 1.15, -0.18, -0.95) * CFrame.Angles(0, 0, math.rad(side * -8)), Color3.fromRGB(235, 235, 235))
			addWedgeEar(petModel, body, Vector3.new(0.35, 0.75, 0.65), CFrame.new(side * 0.68, 1.2, -0.1) * CFrame.Angles(0, math.rad(side * 90), 0), mainColor)
			addWedgeEar(petModel, body, Vector3.new(0.38, 0.45, 0.4), CFrame.new(side * 0.68, 1.12, -0.15) * CFrame.Angles(0, math.rad(side * 90), 0), Color3.fromRGB(245, 165, 185))
		end
		addPetPart(petModel, body, Vector3.new(0.32, 0.32, 0.9), CFrame.new(0, -0.25, 1.35) * CFrame.Angles(math.rad(35), 0, 0), mainColor)
		addPetPart(petModel, body, Vector3.new(0.28, 0.75, 0.28), CFrame.new(0, 0.25, 1.72) * CFrame.Angles(math.rad(-15), 0, 0), mainColor)
	end
	if isTopCat then
		addPetPart(petModel, body, Vector3.new(0.95, 0.4, 0.95), CFrame.new(0, 1.05, 0), Color3.fromRGB(245, 195, 45), Enum.Material.Metal)
		local hl = Instance.new("Highlight")
		hl.Adornee = petModel
		hl.FillColor = Color3.fromRGB(255, 215, 75)
		hl.FillTransparency = 0.78
		hl.OutlineColor = Color3.fromRGB(255, 235, 120)
		hl.OutlineTransparency = 0.1
		hl.Parent = petModel

		local auraLight = Instance.new("PointLight")
		auraLight.Color = Color3.fromRGB(255, 215, 95)
		auraLight.Brightness = 0.9
		auraLight.Range = 14
		auraLight.Parent = body
	end

	for sx = -1, 1, 2 do
		for sz = -1, 1, 2 do
			addPetPart(petModel, body, Vector3.new(0.45, 0.45, 0.45), CFrame.new(sx * 0.62, -1.0, sz * 0.55), mainColor)
		end
	end

	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.new(0, 220, 0, 44)
	gui.StudsOffset = Vector3.new(0, 2.5, 0)
	gui.AlwaysOnTop = true
	gui.Parent = body

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.TextStrokeTransparency = 0.2
	lbl.TextColor3 = Color3.fromRGB(255, 240, 120)
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.Text = string.format("%s (+%d%%)", petData.Name, math.floor(petData.Bonus * 100))
	lbl.Parent = gui

	petModel.Parent = workspace
	activePetModels[player] = petModel

	local t = 0
	local conn
	conn = runService.Heartbeat:Connect(function(dt)
		if not body.Parent or not root.Parent then
			conn:Disconnect()
			return
		end
		t += dt * 3.5
		local targetCF = root.CFrame * CFrame.new(3.2, 2.2 + math.sin(t) * 0.45, 2.2)
		body.CFrame = body.CFrame:Lerp(targetCF, math.min(1, dt * 8))
	end)
end

local function syncAndSavePets(player)
	local data = playerPetData[player.UserId]
	if not data then return end
	petInvEvent:FireClient(player, "Sync", data)
	task.spawn(function()
		pcall(function()
			petStore:SetAsync("Inv_" .. player.UserId, data)
		end)
	end)
end

petInvEvent.OnServerEvent:Connect(function(player, action, index)
	local data = playerPetData[player.UserId]
	if not data then return end

	if action == "RequestSync" then
		petInvEvent:FireClient(player, "Sync", data)
	elseif action == "Equip" and type(index) == "number" and data.Pets[index] then
		data.EquippedIndex = index
		equipPetVisual(player, data.Pets[index])
		syncAndSavePets(player)
	elseif action == "Unequip" then
		data.EquippedIndex = 0
		equipPetVisual(player, nil)
		syncAndSavePets(player)
	elseif action == "Delete" and type(index) == "number" and data.Pets[index] then
		table.remove(data.Pets, index)
		if data.EquippedIndex == index then
			data.EquippedIndex = 0
			equipPetVisual(player, nil)
		elseif data.EquippedIndex > index then
			data.EquippedIndex -= 1
		end
		syncAndSavePets(player)
	end
end)

task.spawn(function()
	while task.wait(1) do
		for _, p in ipairs(players:GetPlayers()) do
			local bonus = p:GetAttribute("PetBonus") or 0
			if bonus > 0 then
				local ls = p:FindFirstChild("leaderstats")
				if ls and ls:FindFirstChild("Crystals") then
					local extra = math.max(1, math.floor((5 + ls.Rebirths.Value * 4) * bonus))
					ls.Crystals.Value += extra
				end
			end
		end
	end
end)

local function setupEggStand(owner, island)
	if island:GetAttribute("EggsAttached") then return end
	island:SetAttribute("EggsAttached", true)

	local beach = island:WaitForChild("BeachBase", 5)
	if not beach then return end
	local standCF = beach.CFrame * CFrame.new(36, 4.5, -72)

	local base = Instance.new("Part")
	base.Name = "PetShopBase"
	base.Size = Vector3.new(28, 0.8, 9)
	base.CFrame = standCF
	base.Color = Color3.fromRGB(45, 52, 68)
	base.Material = Enum.Material.Marble
	base.Anchored = true
	base.Parent = island

	for _, eggInfo in ipairs(EGG_TYPES) do
		local egg = Instance.new("Part")
		egg.Name = eggInfo.Name
		egg.Size = Vector3.new(4.2, 5.4, 4.2)
		egg.Shape = Enum.PartType.Ball
		egg.CFrame = standCF * CFrame.new(eggInfo.Offset.X, 3, 0)
		egg.Color = eggInfo.Color
		egg.Material = Enum.Material.SmoothPlastic
		egg.Anchored = true
		egg.Parent = island

		local gui = Instance.new("BillboardGui")
		gui.Size = UDim2.new(0, 210, 0, 48)
		gui.StudsOffset = Vector3.new(0, 3.8, 0)
		gui.MaxDistance = 50
		gui.AlwaysOnTop = true
		gui.Parent = egg

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, 0, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.TextStrokeTransparency = 0.15
		lbl.TextColor3 = eggInfo.Color
		lbl.Font = Enum.Font.GothamBlack
		lbl.TextScaled = true
		lbl.Text = string.format("🥚 %s\n(%d 💎) [E]", eggInfo.Name, eggInfo.Price)
		lbl.Parent = gui

		local pr = Instance.new("ProximityPrompt")
		pr.ActionText = "Открыть яйцо (" .. eggInfo.Price .. " 💎)"
		pr.ObjectText = eggInfo.Name
		pr.RequiresLineOfSight = false
		pr.MaxActivationDistance = 14
		pr.Parent = egg

		local cd = false
		pr.Triggered:Connect(function(buyer)
			if buyer ~= owner or cd then return end
			local data = playerPetData[owner.UserId]
			if not data or #data.Pets >= 30 then return end

			local ls = owner:FindFirstChild("leaderstats")
			if not ls or ls.Crystals.Value < eggInfo.Price then return end

			cd = true
			ls.Crystals.Value -= eggInfo.Price
			local chosen = eggInfo.Pets[math.random(1, #eggInfo.Pets)]
			local coat = REALISTIC_COATS[math.random(1, #REALISTIC_COATS)]

			local newPet = {
				Name = string.format("%s (%s)", chosen.Name, coat.Label),
				Bonus = chosen.Bonus,
				HexColor = coat.Color:ToHex(),
				HasAura = chosen.HasAura == true
			}

			table.insert(data.Pets, newPet)
			local curPet = data.Pets[data.EquippedIndex]
			if not curPet or newPet.Bonus > curPet.Bonus then
				data.EquippedIndex = #data.Pets
				equipPetVisual(owner, newPet)
			end

			syncAndSavePets(owner)
			playSfx("Rebirth", egg)
			task.wait(0.8)
			cd = false
		end)
	end
end

local function loadPlayerPet(player)
	local defaultData = {EquippedIndex = 0, Pets = {}}
	local ok, saved = pcall(function()
		return petStore:GetAsync("Inv_" .. player.UserId)
	end)
	if ok and type(saved) == "table" and type(saved.Pets) == "table" then
		defaultData = saved
	end
	playerPetData[player.UserId] = defaultData

	player.CharacterAdded:Connect(function(char)
		attachSpeedTrail(player, char)
		task.wait(0.5)
		local d = playerPetData[player.UserId]
		if d and d.EquippedIndex > 0 and d.Pets[d.EquippedIndex] then
			equipPetVisual(player, d.Pets[d.EquippedIndex])
		end
	end)

	if player.Character then
		attachSpeedTrail(player, player.Character)
		if defaultData.EquippedIndex > 0 and defaultData.Pets[defaultData.EquippedIndex] then
			equipPetVisual(player, defaultData.Pets[defaultData.EquippedIndex])
		end
	end
	petInvEvent:FireClient(player, "Sync", defaultData)
end

players.PlayerAdded:Connect(loadPlayerPet)
for _, p in ipairs(players:GetPlayers()) do task.spawn(loadPlayerPet, p) end

players.PlayerRemoving:Connect(function(p)
	if activePetModels[p] then
		activePetModels[p]:Destroy()
		activePetModels[p] = nil
	end
	playerPetData[p.UserId] = nil
end)

task.spawn(function()
	while task.wait(1.5) do
		for _, p in ipairs(players:GetPlayers()) do
			local isl = workspace:FindFirstChild("Island_" .. p.Name)
			if isl then
				setupEggStand(p, isl)
			end
		end
	end
end)
