local players = game:GetService("Players")
local runService = game:GetService("RunService")
local repStorage = game:GetService("ReplicatedStorage")
local dataStoreService = game:GetService("DataStoreService")

local boatStore = dataStoreService:GetDataStore("IslandEmpire_Boats_v1")

local boatShopFunc = repStorage:FindFirstChild("BoatShopFunc")
if not boatShopFunc then
	boatShopFunc = Instance.new("RemoteFunction")
	boatShopFunc.Name = "BoatShopFunc"
	boatShopFunc.Parent = repStorage
end

local BOATS_CATALOG = {
	{Id = "WoodRaft",    Name = "🛶 Деревянная лодка", Price = 0,    Speed = 45,  Color = Color3.fromRGB(139, 90, 43),  Material = Enum.Material.WoodPlanks},
	{Id = "SpeedBoat",   Name = "🚤 Скоростной катер", Price = 150,  Speed = 75,  Color = Color3.fromRGB(40, 150, 255), Material = Enum.Material.SmoothPlastic},
	{Id = "NeonYacht",   Name = "🛥️ Неоновая яхта",    Price = 500,  Speed = 105, Color = Color3.fromRGB(255, 50, 200), Material = Enum.Material.Neon},
	{Id = "GoldCruiser", Name = "👑 Золотой крейсер",  Price = 1500, Speed = 140, Color = Color3.fromRGB(255, 200, 0),  Material = Enum.Material.Neon}
}

local playerBoatsData = {}
local activeBoats = {}

local function getBoatConfig(boatId)
	for _, info in ipairs(BOATS_CATALOG) do
		if info.Id == boatId then return info end
	end
	return BOATS_CATALOG[1]
end

local function ensurePlayerBoats(player)
	if playerBoatsData[player.UserId] then
		return playerBoatsData[player.UserId]
	end

	local defaultData = {Owned = {WoodRaft = true}, Equipped = "WoodRaft"}
	playerBoatsData[player.UserId] = defaultData

	task.spawn(function()
		local ok, data = pcall(function()
			return boatStore:GetAsync("Boats_" .. player.UserId)
		end)
		if ok and data and type(data) == "table" then
			data.Owned = data.Owned or {WoodRaft = true}
			data.Owned["WoodRaft"] = true
			data.Equipped = data.Equipped or "WoodRaft"
			playerBoatsData[player.UserId] = data
		end
	end)

	return defaultData
end

players.PlayerAdded:Connect(ensurePlayerBoats)
for _, p in ipairs(players:GetPlayers()) do
	ensurePlayerBoats(p)
end

local function saveBoatsData(player)
	local data = playerBoatsData[player.UserId]
	if data then
		pcall(function()
			boatStore:SetAsync("Boats_" .. player.UserId, data)
		end)
	end
end

local function destroyBoat(player)
	local boat = activeBoats[player]
	if boat and typeof(boat) == "Instance" then
		activeBoats[player] = nil
		boat:Destroy()
	end
	local boatFolder = workspace:FindFirstChild("Boats")
	if boatFolder then
		for _, child in ipairs(boatFolder:GetChildren()) do
			if child.Name == "Boat_" .. player.Name then
				child:Destroy()
			end
		end
	end
end

local function detectWaterSurfaceY(spawnPos)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = {workspace.Terrain}
	params.IgnoreWater = false

	local result = workspace:Raycast(Vector3.new(spawnPos.X, spawnPos.Y + 50, spawnPos.Z), Vector3.new(0, -150, 0), params)
	if result and result.Material == Enum.Material.Water then
		return result.Position.Y
	end
	return spawnPos.Y - 1
end

local function buildBoat(player, spawnPos, waterY)
	local pData = ensurePlayerBoats(player)
	local cfg = getBoatConfig(pData.Equipped)

	local boat = Instance.new("Model")
	boat.Name = "Boat_" .. player.Name

	local hull = Instance.new("Part")
	hull.Name = "Hull"
	hull.Size = Vector3.new(8, 2, 15)
	hull.CFrame = CFrame.new(spawnPos.X, waterY + 0.6, spawnPos.Z)
	hull.Color = cfg.Color
	hull.Material = cfg.Material
	hull.Parent = boat

	local bow = Instance.new("WedgePart")
	bow.Name = "Bow"
	bow.Size = Vector3.new(8, 2, 4)
	bow.CFrame = hull.CFrame * CFrame.new(0, 0, -9.5) * CFrame.Angles(math.rad(180), math.rad(180), 0)
	bow.Color = cfg.Color
	bow.Material = cfg.Material
	bow.Parent = boat

	local cabin = Instance.new("Part")
	cabin.Name = "Cabin"
	cabin.Size = Vector3.new(7, 1.5, 4)
	cabin.CFrame = hull.CFrame * CFrame.new(0, 1.5, -2.5)
	cabin.BrickColor = BrickColor.new("White")
	cabin.Parent = boat

	local driveSeat = Instance.new("VehicleSeat")
	driveSeat.Name = "DriveSeat"
	driveSeat.Size = Vector3.new(2, 1, 2)
	driveSeat.CFrame = hull.CFrame * CFrame.new(-1.8, 1.5, 1.5)
	driveSeat.BrickColor = BrickColor.new("Dark stone grey")
	driveSeat.HeadsUpDisplay = false
	driveSeat.Parent = boat

	local passengerSeat = Instance.new("Seat")
	passengerSeat.Name = "PassengerSeat"
	passengerSeat.Size = Vector3.new(2, 1, 2)
	passengerSeat.CFrame = hull.CFrame * CFrame.new(1.8, 1.5, 1.5)
	passengerSeat.BrickColor = BrickColor.new("Bright blue")
	passengerSeat.Parent = boat

	local motor = Instance.new("Part")
	motor.Name = "Motor"
	motor.Size = Vector3.new(2, 3, 1.5)
	motor.CFrame = hull.CFrame * CFrame.new(0, 0.5, 7.5)
	motor.BrickColor = BrickColor.new("Medium stone grey")
	motor.Parent = boat

	for _, part in ipairs(boat:GetChildren()) do
		if part:IsA("BasePart") and part ~= hull then
			part.Massless = true
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = hull
			weld.Part1 = part
			weld.Parent = hull
		end
	end
	local bodyPos = Instance.new("BodyPosition")
	bodyPos.MaxForce = Vector3.new(0, 100000, 0)
	bodyPos.P = 5000
	bodyPos.D = 500
	bodyPos.Position = Vector3.new(0, waterY + 0.6, 0)
	bodyPos.Parent = hull

	local bodyVel = Instance.new("BodyVelocity")
	bodyVel.MaxForce = Vector3.new(60000, 0, 60000)
	bodyVel.Velocity = Vector3.zero
	bodyVel.Parent = hull

	local bodyGyro = Instance.new("BodyGyro")
	bodyGyro.MaxTorque = Vector3.new(400000, 400000, 400000)
	bodyGyro.P = 3000
	bodyGyro.CFrame = hull.CFrame
	bodyGyro.Parent = hull

	local currentYaw = 0
	local steerConn
	steerConn = runService.Heartbeat:Connect(function(dt)
		if not hull.Parent then
			steerConn:Disconnect()
			return
		end
		local throttle = driveSeat.ThrottleFloat
		local steer = driveSeat.SteerFloat
		currentYaw -= steer * 2.5 * dt
		bodyGyro.CFrame = CFrame.Angles(0, currentYaw, 0)
		bodyVel.Velocity = hull.CFrame.LookVector * (throttle * cfg.Speed)
	end)

	hull.Anchored = false
	boat.PrimaryPart = hull
	return boat
end

local function spawnPlayerBoat(player, originPos)
	destroyBoat(player)

	local boatFolder = workspace:FindFirstChild("Boats") or Instance.new("Folder")
	boatFolder.Name = "Boats"
	boatFolder.Parent = workspace

	local waterY = detectWaterSurfaceY(originPos)
	local boat = buildBoat(player, originPos, waterY)
	boat.Parent = boatFolder
	activeBoats[player] = boat

	local driveSeat = boat:FindFirstChild("DriveSeat")
	local passengerSeat = boat:FindFirstChild("PassengerSeat")
	local function checkEmpty()
		if not driveSeat.Occupant and not passengerSeat.Occupant then
			task.delay(10, function()
				if activeBoats[player] == boat and not driveSeat.Occupant and not passengerSeat.Occupant then
					destroyBoat(player)
				end
			end)
		end
	end
	if driveSeat then driveSeat:GetPropertyChangedSignal("Occupant"):Connect(checkEmpty) end
	if passengerSeat then passengerSeat:GetPropertyChangedSignal("Occupant"):Connect(checkEmpty) end
end

local function getPierWaterPoint(padPart)
	local parentIsland = padPart:FindFirstAncestorOfClass("Model")
	local grass = parentIsland and parentIsland:FindFirstChild("GrassTier1")
	if grass then
		local outDir = Vector3.new(padPart.Position.X - grass.Position.X, 0, padPart.Position.Z - grass.Position.Z).Unit
		return padPart.Position + (outDir * 14)
	end
	return padPart.Position + (padPart.CFrame.LookVector * 12)
end

boatShopFunc.OnServerInvoke = function(player, action, boatId)
	local pData = ensurePlayerBoats(player)

	if action == "GetState" then
		return {Catalog = BOATS_CATALOG, Owned = pData.Owned, Equipped = pData.Equipped}

	elseif action == "BuyOrEquip" then
		local cfg = getBoatConfig(boatId)
		if not cfg then return false, "Лодка не найдена" end

		if pData.Owned[boatId] then
			pData.Equipped = boatId
			saveBoatsData(player)
			return true, "Выбрана: " .. cfg.Name
		else
			local ls = player:FindFirstChild("leaderstats")
			if not ls or ls.Crystals.Value < cfg.Price then
				return false, "Не хватает кристаллов!"
			end
			ls.Crystals.Value -= cfg.Price
			pData.Owned[boatId] = true
			pData.Equipped = boatId
			saveBoatsData(player)
			return true, "Куплено: " .. cfg.Name
		end

	elseif action == "Spawn" then
		local myIsland = workspace:FindFirstChild("Island_" .. player.Name)
		local myPad = myIsland and myIsland:FindFirstChild("BoatSpawner", true)
		if myPad then
			spawnPlayerBoat(player, getPierWaterPoint(myPad))
			return true, "Лодка у вашего пирса!"
		end

		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if root then
			spawnPlayerBoat(player, root.Position + (root.CFrame.LookVector * 14))
			return true, "Лодка спущена на воду!"
		end
	end
end

local debounce = {}
local function hookSpawnerPad(desc)
	if desc:IsA("BasePart") and desc.Name == "BoatSpawner" then
		desc.Touched:Connect(function(hit)
			local player = players:GetPlayerFromCharacter(hit:FindFirstAncestorOfClass("Model"))
			if player and not debounce[player] then
				debounce[player] = true
				spawnPlayerBoat(player, getPierWaterPoint(desc))
				task.wait(2)
				debounce[player] = nil
			end
		end)
	end
end

for _, desc in ipairs(workspace:GetDescendants()) do
	hookSpawnerPad(desc)
end
workspace.DescendantAdded:Connect(hookSpawnerPad)

players.PlayerRemoving:Connect(function(player)
	saveBoatsData(player)
	destroyBoat(player)
	playerBoatsData[player.UserId] = nil
end)
