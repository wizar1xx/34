local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")

local teleportHomeEvent = repStorage:FindFirstChild("TeleportHomeEvent") or Instance.new("RemoteEvent")
teleportHomeEvent.Name = "TeleportHomeEvent"
teleportHomeEvent.Parent = repStorage

local sharedFolder = repStorage:FindFirstChild("Shared")
local soundModule = sharedFolder and sharedFolder:FindFirstChild("SoundManager")
local SoundManager = soundModule and require(soundModule) or nil

local function playSfx(name, part, color)
	if SoundManager then
		SoundManager.Play(name, part, color)
	end
end

teleportHomeEvent.OnServerEvent:Connect(function(player)
	local island = workspace:FindFirstChild("Island_" .. player.Name)
	local spawnPt = island and island:FindFirstChild("SpawnPoint")
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if spawnPt and root then
		root.AssemblyLinearVelocity = Vector3.zero
		root.CFrame = spawnPt.CFrame + Vector3.new(0, 3, 0)
		playSfx("BuyUpgrade", spawnPt)
	end
end)

local function makePart(parent, name, size, cf, color, mat, trans)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.Transparency = trans or 0
	p.CanCollide = (p.Transparency < 1)
	p.Parent = parent
	return p
end

local function setLabel(part, text, color, offsetY, maxDist)
	local gui = part:FindFirstChildOfClass("BillboardGui") or Instance.new("BillboardGui")
	gui.Size = UDim2.new(0, 220, 0, 46)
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

local function attachFunFeatures(owner, island)
	if island:GetAttribute("FunAttached") then return end
	island:SetAttribute("FunAttached", true)

	local beach = island:WaitForChild("BeachBase", 5)
	if not beach then return end
	local baseCF = beach.CFrame * CFrame.new(0, 3.8, 0)

	-- 1. СУНДУК С СОКРОВИЩАМИ НА ПЛЯЖЕ (РАЗ В 3 МИНУТЫ)
	local chestCF = baseCF * CFrame.new(-42, 0, -96)
	local chestBase = makePart(island, "TreasureChest", Vector3.new(5.5, 2.8, 3.8), chestCF * CFrame.new(0, 1.4, 0), Color3.fromRGB(130, 75, 32), Enum.Material.WoodPlanks)
	local chestLid = makePart(island, "ChestLid", Vector3.new(5.7, 1.2, 4), chestCF * CFrame.new(0, 3.2, 0), Color3.fromRGB(150, 88, 38), Enum.Material.WoodPlanks)
	makePart(island, "ChestLock", Vector3.new(1, 1.4, 0.4), chestCF * CFrame.new(0, 2.5, -1.95), Color3.fromRGB(240, 195, 45), Enum.Material.Metal)
	setLabel(chestLid, "🎁 СУНДУК СОКРОВИЩ [E]", Color3.fromRGB(255, 225, 80), 2.8, 55)

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Открыть сундук"
	prompt.ObjectText = "Сундук сокровищ"
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = 14
	prompt.Parent = chestBase

	local cooldownUntil = 0
	prompt.Triggered:Connect(function(player)
		if player ~= owner then return end
		if os.time() < cooldownUntil then return end

		cooldownUntil = os.time() + 180
		prompt.Enabled = false

		local ls = owner:FindFirstChild("leaderstats")
		local st = owner:FindFirstChild("Stats")
		local mult = 1 + (ls and ls:FindFirstChild("Rebirths") and ls.Rebirths.Value or 0)
		local reward = 150 * mult
		if owner:GetAttribute("Has2x") then reward *= 2 end

		if ls and ls:FindFirstChild("Crystals") then
			ls.Crystals.Value += reward
		end
		if st and st:FindFirstChild("TotalCrystalsMined") then
			st.TotalCrystalsMined.Value += reward
		end

		playSfx("Rebirth", chestBase)
		chestLid.CFrame = chestCF * CFrame.new(0, 4.1, 1.2) * CFrame.Angles(math.rad(-45), 0, 0)

		task.spawn(function()
			while os.time() < cooldownUntil and island.Parent do
				local left = cooldownUntil - os.time()
				local m = math.floor(left / 60)
				local s = left % 60
				setLabel(chestLid, string.format("⏳ Сундук через %d:%02d", m, s), Color3.fromRGB(200, 200, 210), 2.8, 55)
				task.wait(1)
			end
			if island.Parent then
				chestLid.CFrame = chestCF * CFrame.new(0, 3.2, 0)
				setLabel(chestLid, "🎁 СУНДУК СОКРОВИЩ [E]", Color3.fromRGB(255, 225, 80), 2.8, 55)
				prompt.Enabled = true
			end
		end)
	end)
	-- 2. БАТУТ-КАТАПУЛЬТА НА КРЫШУ (ПОДОДВИНУТ БЛИЖЕ К ОСОБНЯКУ!)
	local trampCF = baseCF * CFrame.new(54, 0.5, -28)
	makePart(island, "TrampolineRim", Vector3.new(11, 1.2, 11), trampCF, Color3.fromRGB(45, 50, 62), Enum.Material.Metal)
	local trampPad = makePart(island, "TrampolinePad", Vector3.new(9, 1.4, 9), trampCF * CFrame.new(0, 0.1, 0), Color3.fromRGB(0, 210, 255), Enum.Material.Neon)
	setLabel(trampPad, "🚀 БАТУТ НА КРЫШУ", Color3.fromRGB(110, 235, 255), 3, 45)

	local bounceDebounce = {}
	trampPad.Touched:Connect(function(hit)
		local char = hit:FindFirstAncestorOfClass("Model")
		if char and not bounceDebounce[char] then
			bounceDebounce[char] = true
			playSfx("BuyUpgrade", trampPad)
			task.wait(0.6)
			bounceDebounce[char] = nil
		end
	end)

	-- 3. ДИСКО-ТАНЦПОЛ В ПАРКЕ ОТДЫХА
	local discoCF = baseCF * CFrame.new(-58, 0.5, -44)
	local tiles = {}
	local discoColors = {
		Color3.fromRGB(255, 65, 95),
		Color3.fromRGB(65, 215, 255),
		Color3.fromRGB(95, 255, 115),
		Color3.fromRGB(255, 210, 55),
		Color3.fromRGB(195, 85, 255)
	}
	for dx = -1, 1 do
		for dz = -1, 1 do
			local tile = makePart(island, "DiscoTile", Vector3.new(5.8, 0.6, 5.8), discoCF * CFrame.new(dx * 6, 0, dz * 6), discoColors[math.random(1, #discoColors)], Enum.Material.Neon)
			table.insert(tiles, tile)
		end
	end
	makePart(island, "DiscoPole", Vector3.new(0.6, 14, 0.6), discoCF * CFrame.new(10, 7, 10), Color3.fromRGB(50, 55, 65), Enum.Material.Metal)
	local discoBall = makePart(island, "DiscoBall", Vector3.new(3.5, 3.5, 3.5), discoCF * CFrame.new(10, 14.5, 10), Color3.fromRGB(240, 245, 255), Enum.Material.Glass)
	discoBall.Shape = Enum.PartType.Ball
	setLabel(discoBall, "💃 ДИСКО-ЗОНА", Color3.fromRGB(255, 150, 240), 3, 45)

	task.spawn(function()
		while island.Parent do
			for _, t in ipairs(tiles) do
				t.Color = discoColors[math.random(1, #discoColors)]
			end
			task.wait(0.8)
		end
	end)

	-- 4. УЛИЧНЫЕ ФОНАРИ ПО ВСЕЙ ТЕРРИТОРИИ БАЗЫ
	local function buildStreetLamp(cf)
		makePart(island, "LampPost", Vector3.new(0.65, 8.5, 0.65), cf * CFrame.new(0, 4.25, 0), Color3.fromRGB(40, 46, 58), Enum.Material.Metal)
		makePart(island, "LampBase", Vector3.new(1.5, 0.8, 1.5), cf * CFrame.new(0, 0.4, 0), Color3.fromRGB(55, 62, 75), Enum.Material.Metal)
		local lantern = makePart(island, "LampBulb", Vector3.new(1.4, 1.5, 1.4), cf * CFrame.new(0, 9.1, 0), Color3.fromRGB(255, 235, 175), Enum.Material.SmoothPlastic)
		makePart(island, "LampCap", Vector3.new(2, 0.45, 2), cf * CFrame.new(0, 10, 0), Color3.fromRGB(40, 46, 58), Enum.Material.Metal)

		local light = Instance.new("PointLight")
		light.Color = Color3.fromRGB(255, 225, 165)
		light.Brightness = 0.85
		light.Range = 28
		light.Parent = lantern
	end

	for side = -1, 1, 2 do
		for z = -124, -74, 24 do
			buildStreetLamp(baseCF * CFrame.new(side * 8.5, 0, z))
		end
	end

	for x = -80, 80, 26 do
		if math.abs(x) > 10 then
			buildStreetLamp(baseCF * CFrame.new(x, 0.6, -44))
		end
	end

	for z = -22, 86, 26 do
		buildStreetLamp(baseCF * CFrame.new(-11.5, 0.6, z))
		buildStreetLamp(baseCF * CFrame.new(-24.5, 0.6, z))
	end

	for x = -80, 80, 26 do
		if math.abs(x + 18) > 10 then
			buildStreetLamp(baseCF * CFrame.new(x, 0.6, 57))
		end
	end

	buildStreetLamp(baseCF * CFrame.new(-54, 0.6, -64))
	buildStreetLamp(baseCF * CFrame.new(72, 0.6, -14))
	buildStreetLamp(baseCF * CFrame.new(72, 0.6, 42))
end

task.spawn(function()
	while task.wait(1.5) do
		for _, p in ipairs(players:GetPlayers()) do
			local isl = workspace:FindFirstChild("Island_" .. p.Name)
			if isl then
				attachFunFeatures(p, isl)
			end
		end
	end
end)
