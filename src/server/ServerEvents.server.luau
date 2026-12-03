local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")
local debris = game:GetService("Debris")

local eventRemote = repStorage:FindFirstChild("ServerDynamicEvent") or Instance.new("RemoteEvent")
eventRemote.Name = "ServerDynamicEvent"
eventRemote.Parent = repStorage

local sharedFolder = repStorage:FindFirstChild("Shared")
local soundModule = sharedFolder and sharedFolder:FindFirstChild("SoundManager")
local SoundManager = soundModule and require(soundModule) or nil

local function playSfx(name, part)
	if SoundManager then
		SoundManager.Play(name, part)
	end
end

local function getHubPosition()
	local hub = workspace:FindFirstChild("CentralTreasureIsland")
	local plaza = hub and hub:FindFirstChild("HubPlaza")
	if plaza then
		return plaza.Position + Vector3.new(0, 0.5, 0)
	end
	local zone = workspace:FindFirstChild("CrystalZone")
	return zone and (zone.Position + Vector3.new(0, 2, 0)) or Vector3.new(0, 6, 0)
end

local function makeCrystalDrop(pos, value, color, size, lifeTime)
	local cr = Instance.new("Part")
	cr.Name = "EventCrystal"
	cr.Size = size or Vector3.new(2.4, 4.0, 2.4)
	cr.CFrame = CFrame.new(pos) * CFrame.Angles(0, math.rad(math.random(0, 360)), 0)
	cr.Color = color
	cr.Material = Enum.Material.Glass
	cr.Transparency = 0.1
	cr.Anchored = true
	cr.Parent = workspace

	local shard = Instance.new("Part")
	shard.Size = Vector3.new(1.2, 2.5, 1.2)
	shard.CFrame = cr.CFrame * CFrame.new(1.2, -0.6, 0.3) * CFrame.Angles(0, 0, math.rad(-25))
	shard.Color = color
	shard.Material = Enum.Material.Glass
	shard.Transparency = 0.1
	shard.Anchored = true
	shard.CanCollide = false
	shard.Parent = cr

	local gui = Instance.new("BillboardGui", cr)
	gui.Size = UDim2.new(0, 160, 0, 38)
	gui.StudsOffset = Vector3.new(0, 3.2, 0)
	gui.AlwaysOnTop = true

	local lbl = Instance.new("TextLabel", gui)
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.TextStrokeTransparency = 0.2
	lbl.TextColor3 = color
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.Text = "+" .. value .. " 💎"

	local cd = Instance.new("ClickDetector", cr)
	cd.MaxActivationDistance = 24
	cd.MouseClick:Connect(function(miner)
		local ls = miner:FindFirstChild("leaderstats")
		if ls and ls:FindFirstChild("Crystals") then
			local mult = 1 + ls.Rebirths.Value
			if miner:GetAttribute("Has2x") then mult *= 2 end
			ls.Crystals.Value += value * mult
		end
		playSfx("MineHit", cr)
		cr:Destroy()
	end)

	debris:AddItem(cr, lifeTime or 20)
end

local function createMeteorModel(startPos)
	local model = Instance.new("Model")
	model.Name = "MeteorBossModel"

	local core = Instance.new("Part")
	core.Name = "MeteorCore"
	core.Size = Vector3.new(11, 10, 11)
	core.CFrame = CFrame.new(startPos)
	core.Color = Color3.fromRGB(48, 42, 46)
	core.Material = Enum.Material.Basalt
	core.Anchored = true
	core.Parent = model

	local fire = Instance.new("Fire")
	fire.Size = 18
	fire.Heat = 12
	fire.Color = Color3.fromRGB(255, 115, 30)
	fire.SecondaryColor = Color3.fromRGB(255, 45, 25)
	fire.Parent = core

	local smoke = Instance.new("Smoke")
	smoke.Size = 14
	smoke.Opacity = 0.45
	smoke.RiseVelocity = 8
	smoke.Color = Color3.fromRGB(45, 42, 48)
	smoke.Parent = core

	local chunks = {
		{Size = Vector3.new(8, 7, 9), Off = CFrame.new(3.2, 1.5, -2.5) * CFrame.Angles(0.4, 0.7, 0.2), Col = Color3.fromRGB(58, 50, 54), Mat = Enum.Material.Rock},
		{Size = Vector3.new(7, 8, 7), Off = CFrame.new(-3.5, -1.2, 2.2) * CFrame.Angles(-0.5, 0.3, 0.6), Col = Color3.fromRGB(42, 38, 42), Mat = Enum.Material.Slate},
		{Size = Vector3.new(6.5, 6, 8), Off = CFrame.new(-2.2, 2.8, -2.8) * CFrame.Angles(0.2, -0.6, 0.4), Col = Color3.fromRGB(64, 56, 60), Mat = Enum.Material.Basalt},
		{Size = Vector3.new(9.5, 4.5, 9.5), Off = CFrame.new(0, -1.5, 0) * CFrame.Angles(0.2, 0.8, -0.2), Col = Color3.fromRGB(245, 85, 25), Mat = Enum.Material.CrackedLava},
		{Size = Vector3.new(3, 5.5, 3), Off = CFrame.new(3.8, 3.2, 2.5) * CFrame.Angles(0.4, 0.2, -0.4), Col = Color3.fromRGB(165, 65, 245), Mat = Enum.Material.Glass},
		{Size = Vector3.new(2.8, 5, 2.8), Off = CFrame.new(-3.6, 2.5, -3.2) * CFrame.Angles(-0.3, 0.5, 0.4), Col = Color3.fromRGB(45, 195, 250), Mat = Enum.Material.Glass}
	}

	local subParts = {}
	for i, ch in ipairs(chunks) do
		local p = Instance.new("Part")
		p.Name = "Chunk_" .. i
		p.Size = ch.Size
		p.CFrame = core.CFrame * ch.Off
		p.Color = ch.Col
		p.Material = ch.Mat
		p.Anchored = true
		p.Parent = model
		table.insert(subParts, {Part = p, Offset = ch.Off})
	end

	model.Parent = workspace
	return model, core, subParts
end

local function runMeteorBossEvent()
	local hubPos = getHubPosition()
	local landPos = hubPos + Vector3.new(18, 4.5, 18)
	local skyPos = landPos + Vector3.new(-65, 220, -65)

	eventRemote:FireAllClients("Start", "☄️ МЕТЕОРИТ ПАДАЕТ НА ЦЕНТРАЛЬНЫЙ ОСТРОВ!", 65)

	local meteorModel, core, subParts = createMeteorModel(skyPos)

	local steps = 60
	for i = 1, steps do
		local alpha = i / steps
		local curPos = skyPos:Lerp(landPos, alpha * alpha)
		local rot = CFrame.Angles(alpha * 5, alpha * 4, alpha * 3)
		core.CFrame = CFrame.new(curPos) * rot
		for _, sp in ipairs(subParts) do
			sp.Part.CFrame = core.CFrame * sp.Offset
		end
		task.wait(0.035)
	end

	playSfx("Rebirth", core)
	local crater = Instance.new("Part")
	crater.Name = "MeteorCrater"
	crater.Shape = Enum.PartType.Cylinder
	crater.Size = Vector3.new(1.2, 22, 22)
	crater.CFrame = CFrame.new(landPos.X, hubPos.Y + 0.3, landPos.Z) * CFrame.Angles(0, 0, math.rad(90))
	crater.Color = Color3.fromRGB(45, 42, 46)
	crater.Material = Enum.Material.Basalt
	crater.Anchored = true
	crater.Parent = meteorModel

	local maxHp = 500
	local hp = maxHp

	local gui = Instance.new("BillboardGui", core)
	gui.Size = UDim2.new(0, 270, 0, 56)
	gui.StudsOffset = Vector3.new(0, 8.5, 0)
	gui.AlwaysOnTop = true

	local lbl = Instance.new("TextLabel", gui)
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.TextStrokeTransparency = 0.15
	lbl.TextColor3 = Color3.fromRGB(255, 195, 95)
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.Text = string.format("☄️ БОСС-МЕТЕОРИТ\nHP: %d / %d (Бей киркой!)", hp, maxHp)

	local defeated = false
	local function onHit(miner)
		if defeated or not core.Parent then return end
		local st = miner:FindFirstChild("Stats")
		local pwr = st and st:FindFirstChild("ToolPower") and st.ToolPower.Value or 1
		hp = math.max(0, hp - (10 + pwr * 8))

		local ls = miner:FindFirstChild("leaderstats")
		if ls and ls:FindFirstChild("Crystals") then
			ls.Crystals.Value += 15 * (1 + ls.Rebirths.Value)
		end

		playSfx("MineHit", core)
		lbl.Text = string.format("☄️ БОСС-МЕТЕОРИТ\nHP: %d / %d", hp, maxHp)

		if hp <= 0 then
			defeated = true
			playSfx("Rebirth", core)
			eventRemote:FireAllClients("Start", "🎉 МЕТЕОРИТ РАЗБИТ! Успей собрать награду за 20 сек!", 20)

			for i = 1, 16 do
				local angle = math.rad(i * (360 / 16))
				local dist = math.random(10, 32)
				local dropPos = landPos + Vector3.new(math.cos(angle) * dist, -2.5, math.sin(angle) * dist)
				makeCrystalDrop(dropPos, 120, Color3.fromRGB(255, 205, 55), Vector3.new(2.6, 4.4, 2.6), 20)
			end
			meteorModel:Destroy()
		end
	end

	local cdCore = Instance.new("ClickDetector", core)
	cdCore.MaxActivationDistance = 28
	cdCore.MouseClick:Connect(onHit)
	for _, sp in ipairs(subParts) do
		local cd = Instance.new("ClickDetector", sp.Part)
		cd.MaxActivationDistance = 28
		cd.MouseClick:Connect(onHit)
	end

	task.delay(60, function()
		if meteorModel and meteorModel.Parent then
			meteorModel:Destroy()
		end
		eventRemote:FireAllClients("End")
	end)
end

local function runTreasureRainEvent()
	local hubPos = getHubPosition()
	eventRemote:FireAllClients("Start", "🌈 ИВЕНТ: РАДУЖНЫЙ ДОЖДЬ СОКРОВИЩ НА ЦЕНТРАЛЬНОМ ОСТРОВЕ!", 40)

	local palette = {
		Color3.fromRGB(255, 75, 95),
		Color3.fromRGB(65, 205, 255),
		Color3.fromRGB(85, 245, 115),
		Color3.fromRGB(255, 210, 55),
		Color3.fromRGB(195, 85, 255)
	}

	task.spawn(function()
		for i = 1, 25 do
			local rx = math.random(-65, 65)
			local rz = math.random(-65, 65)
			local col = palette[math.random(1, #palette)]
			makeCrystalDrop(hubPos + Vector3.new(rx, 1.5, rz), 75, col, nil, 25)
			task.wait(1.4)
		end
		eventRemote:FireAllClients("End")
	end)
end

local function runCosmicEvent()
	eventRemote:FireAllClients("Start", "🚀 ИВЕНТ: КОСМИЧЕСКАЯ ГРАВИТАЦИЯ И ТУРБО-БЕГ НА 45 СЕК!", 45)
	workspace.Gravity = 65

	for _, p in ipairs(players:GetPlayers()) do
		local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed += 28 end
	end

	task.delay(45, function()
		workspace.Gravity = 196.2
		for _, p in ipairs(players:GetPlayers()) do
			local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
			if hum then hum.WalkSpeed = math.max(16, hum.WalkSpeed - 28) end
		end
		eventRemote:FireAllClients("End")
	end)
end

local EVENT_ROTATION = {runMeteorBossEvent, runTreasureRainEvent, runCosmicEvent}
local eventIdx = 1

task.spawn(function()
	task.wait(30)
	while true do
		local fn = EVENT_ROTATION[eventIdx]
		eventIdx = (eventIdx % #EVENT_ROTATION) + 1
		pcall(fn)
		task.wait(300)
	end
end)
