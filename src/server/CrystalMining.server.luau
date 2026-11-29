local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")

local crystalZone = workspace:FindFirstChild("CrystalZone")
if not crystalZone or not crystalZone:IsA("BasePart") then
	crystalZone = Instance.new("Part")
	crystalZone.Name = "CrystalZone"
	crystalZone.Size = Vector3.new(100, 1, 100)
	crystalZone.Position = Vector3.new(0, 10, 0)
	crystalZone.Transparency = 1
	crystalZone.Anchored = true
	crystalZone.CanCollide = false
	crystalZone.Parent = workspace
	warn("CrystalZone was missing; created a default 100x100 crystal zone")
end

local maxCrystals = 15 -- Сколько кристаллов одновременно на карте
local activeCrystals = 0
local activeCrystalData = {}
local lastHitAt = {}
local mineEvent = repStorage:FindFirstChild("MineCrystalEvent")
if not mineEvent then
	mineEvent = Instance.new("RemoteEvent")
	mineEvent.Name = "MineCrystalEvent"
	mineEvent.Parent = repStorage
elseif not mineEvent:IsA("RemoteEvent") then
	error("ReplicatedStorage.MineCrystalEvent must be a RemoteEvent")
end

-- Типы кристаллов: цвет, здоровье и награда
local crystalTypes = {
	{Name = "Обычный Кристалл", Color = Color3.fromRGB(0, 220, 255), HP = 3, Reward = 1},
	{Name = "Золотой Кристалл", Color = Color3.fromRGB(255, 200, 0), HP = 6, Reward = 3},
	{Name = "Радужный Метеорит", Color = Color3.fromRGB(255, 50, 200), HP = 12, Reward = 10}
}

local function applyHit(player, crystal)
	local data = activeCrystalData[crystal]
	if not data then return end
	local rootCrystal = data.Root or crystal

	local character = player.Character
	local pickaxe = character and character:FindFirstChild("Кирка")
	if not pickaxe or not pickaxe:IsA("Tool") then
		data.FeedbackLabel.Text = "Сначала возьми кирку"
		return
	end

	local clickDetector = crystal:FindFirstChildOfClass("ClickDetector")
		or rootCrystal:FindFirstChildOfClass("ClickDetector")
	local root = character:FindFirstChild("HumanoidRootPart")
	if not clickDetector or not root then return end
	if (root.Position - rootCrystal.Position).Magnitude > clickDetector.MaxActivationDistance then return end

	local now = os.clock()
	if lastHitAt[player] and now - lastHitAt[player] < 0.42 then return end

	local leaderstats = player:FindFirstChild("leaderstats")
	local stats = player:FindFirstChild("Stats")
	local toolPower = stats and stats:FindFirstChild("ToolPower")
	local crystals = leaderstats and leaderstats:FindFirstChild("Crystals")
	local rebirths = leaderstats and leaderstats:FindFirstChild("Rebirths")
	local totalMined = stats and stats:FindFirstChild("TotalCrystalsMined")
	if not toolPower or not crystals or not rebirths or not totalMined then
		data.FeedbackLabel.Text = "Ошибка: статы не загружены"
		warn("Cannot mine crystal: player stats are missing for " .. player.Name)
		return
	end

	lastHitAt[player] = now

	local power = math.max(1, toolPower.Value)
	data.HP -= power
	mineEvent:FireClient(player, "Hit")
	data.FeedbackLabel.Text = "Урон -" .. power .. " • HP " .. math.max(data.HP, 0) .. "/" .. data.Type.HP

	if data.HP <= 0 then
		local rebirthMult = 1 + rebirths.Value
		local gain = data.Type.Reward * rebirthMult
		if player:GetAttribute("Has2x") then gain *= 2 end

		crystals.Value += gain
		totalMined.Value += gain

		activeCrystals -= 1
		for instance in pairs(activeCrystalData) do
			if activeCrystalData[instance] == data then
				activeCrystalData[instance] = nil
			end
		end
		rootCrystal:Destroy()
	end
end

mineEvent.OnServerEvent:Connect(function(player, crystal)
	if typeof(crystal) == "Instance" and crystal:IsA("BasePart") then
		applyHit(player, crystal)
	end
end)

players.PlayerRemoving:Connect(function(player)
	lastHitAt[player] = nil
end)

local function spawnCrystal()
	if activeCrystals >= maxCrystals then return end
	activeCrystals += 1

	-- Выбираем случайную редкость
	local roll = math.random(1, 100)
	local cType = crystalTypes[1]
	if roll > 90 then
		cType = crystalTypes[3]
	elseif roll > 65 then
		cType = crystalTypes[2]
	end

	-- Случайная точка внутри CrystalZone
	local halfX = crystalZone.Size.X / 2
	local halfZ = crystalZone.Size.Z / 2
	local randX
	local randZ
	local rayResult

	for _ = 1, 40 do
		randX = crystalZone.Position.X + math.random(-halfX, halfX)
		randZ = crystalZone.Position.Z + math.random(-halfZ, halfZ)

		local excluded = {crystalZone}
		for _, data in pairs(activeCrystalData) do
			if data.Root and data.Root.Parent then
				table.insert(excluded, data.Root)
			end
		end

		local rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		rayParams.FilterDescendantsInstances = excluded
		rayParams.IgnoreWater = true

		local rayOrigin = Vector3.new(randX, 1000, randZ)
		rayResult = workspace:Raycast(rayOrigin, Vector3.new(0, -2000, 0), rayParams)

		if rayResult and rayResult.Normal.Y >= 0.45 then
			local tooClose = false
			for _, data in pairs(activeCrystalData) do
				if data.Root and data.Root.Parent
					and (data.Root.Position - rayResult.Position).Magnitude < 12 then
					tooClose = true
					break
				end
			end
			if not tooClose then break end
			rayResult = nil
		else
			rayResult = nil
		end
	end

	if not rayResult then
		activeCrystals -= 1
		return
	end

	local crystal = Instance.new("Part")
	crystal.Name = cType.Name
	crystal.Shape = Enum.PartType.Block
	crystal.Transparency = 1
	crystal.Size = Vector3.new(4, 1, 4)
	local tangent = math.abs(rayResult.Normal:Dot(Vector3.new(1, 0, 0))) < 0.9
		and Vector3.new(1, 0, 0)
		or Vector3.new(0, 0, 1)
	local surfaceCFrame = CFrame.lookAt(
		rayResult.Position + rayResult.Normal * 0.05,
		rayResult.Position + rayResult.Normal * 0.05 + tangent,
		rayResult.Normal
	)
	crystal.CFrame = surfaceCFrame
	crystal.Anchored = true
	crystal.CanCollide = true
	crystal.Parent = workspace

	local function createPrism(name, position, height, diameter, tiltX, tiltZ)
		local shardCFrame = surfaceCFrame
			* CFrame.new(position)
			* CFrame.Angles(0, math.rad(math.random(-18, 18)), 0)
			* CFrame.Angles(math.rad(math.clamp(tiltX, -12, 12)), 0, math.rad(math.clamp(tiltZ, -12, 12)))

		local shaft = Instance.new("Part")
		shaft.Name = name
		shaft.Material = Enum.Material.Glass
		shaft.Color = cType.Color
		shaft.Transparency = 0.18
		shaft.Reflectance = 0.28
		shaft.Size = Vector3.new(diameter, height * 0.72, diameter)
		shaft.CFrame = shardCFrame * CFrame.new(0, height * 0.36, 0)
		shaft.Anchored = true
		shaft.CanCollide = false
		shaft.Parent = crystal

		local tip = Instance.new("WedgePart")
		tip.Name = name .. "Tip"
		tip.Material = Enum.Material.Glass
		tip.Color = cType.Color
		tip.Transparency = 0.12
		tip.Reflectance = 0.28
		tip.Size = Vector3.new(diameter, height * 0.28, diameter)
		tip.CFrame = shardCFrame
			* CFrame.new(0, height * 0.72 + height * 0.14, 0)
			* CFrame.Angles(0, math.rad(180), 0)
		tip.Anchored = true
		tip.CanCollide = false
		tip.Parent = crystal
	end

	createPrism("ГлавныйКристалл", Vector3.new(0, 1.4, 0), 5.4, 2.2, 2, 0)
	createPrism("ЛевыйКристалл", Vector3.new(-1.7, 0.9, 0.4), 3.4, 1.5, -8, 8)
	createPrism("ПравыйКристалл", Vector3.new(1.7, 0.8, -0.3), 3.2, 1.5, 8, -8)
	createPrism("ПереднийКристалл", Vector3.new(-0.5, 0.7, 1.6), 2.8, 1.3, 8, 4)

	-- Клик мышкой или тап на телефоне по кристаллу
	local clickDetector = Instance.new("ClickDetector")
	clickDetector.MaxActivationDistance = 18
	clickDetector.Parent = crystal

	local feedbackGui = Instance.new("BillboardGui")
	feedbackGui.Size = UDim2.fromOffset(170, 34)
	feedbackGui.StudsOffset = Vector3.new(0, 3, 0)
	feedbackGui.MaxDistance = clickDetector.MaxActivationDistance
	feedbackGui.AlwaysOnTop = true
	feedbackGui.Parent = crystal

	local feedbackLabel = Instance.new("TextLabel")
	feedbackLabel.Size = UDim2.fromScale(1, 1)
	feedbackLabel.BackgroundColor3 = Color3.fromRGB(20, 25, 38)
	feedbackLabel.BackgroundTransparency = 0.15
	feedbackLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	feedbackLabel.TextStrokeTransparency = 0.5
	feedbackLabel.Font = Enum.Font.GothamBold
	feedbackLabel.TextScaled = true
	feedbackLabel.Text = "КЛИК / ТАП • HP " .. cType.HP .. "/" .. cType.HP
	feedbackLabel.Parent = feedbackGui

	local feedbackCorner = Instance.new("UICorner")
	feedbackCorner.CornerRadius = UDim.new(0, 8)
	feedbackCorner.Parent = feedbackLabel

	local crystalData = {
		HP = cType.HP,
		Type = cType,
		FeedbackLabel = feedbackLabel,
		Root = crystal,
	}

	activeCrystalData[crystal] = crystalData
	clickDetector.MouseClick:Connect(function(player)
		applyHit(player, crystal)
	end)

	for _, part in ipairs(crystal:GetDescendants()) do
		if part:IsA("BasePart") then
			activeCrystalData[part] = crystalData

			local partClickDetector = part:FindFirstChildOfClass("ClickDetector")
			if not partClickDetector then
				partClickDetector = Instance.new("ClickDetector")
				partClickDetector.MaxActivationDistance = 18
				partClickDetector.Parent = part
			end
			partClickDetector.MouseClick:Connect(function(player)
				applyHit(player, part)
			end)
		end
	end
end

-- Сразу заполняем сцену до лимита
while activeCrystals < maxCrystals do
	spawnCrystal()
end

-- Бесконечный спавн кристаллов каждые 0.5 секунды
while true do
	spawnCrystal()
	task.wait(0.5)
end
