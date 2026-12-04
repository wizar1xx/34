if workspace:GetAttribute("CentralIslandLocked") then return end
workspace:SetAttribute("CentralIslandLocked", true)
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

local function detectWaterY(x, z)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = {workspace.Terrain}
	params.IgnoreWater = false
	local res = workspace:Raycast(Vector3.new(x or 0, 120, z or 0), Vector3.new(0, -280, 0), params)
	if res and res.Material == Enum.Material.Water then
		return res.Position.Y
	end
	return 0
end

local function makePart(parent, name, size, cf, color, mat, trans, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.Transparency = trans or 0
	if shape then p.Shape = shape end
	p.CanCollide = (p.Transparency < 1)
	p.Parent = parent
	return p
end

local function setLabel(part, text, color, offsetY, maxDist)
	local gui = part:FindFirstChildOfClass("BillboardGui") or Instance.new("BillboardGui")
	gui.Size = UDim2.new(0, 210, 0, 44)
	gui.StudsOffset = Vector3.new(0, offsetY or 3.5, 0)
	gui.MaxDistance = maxDist or 42
	gui.AlwaysOnTop = false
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

local function buildLushPalm(parent, cf)
	local cur = cf
	for s = 1, 6 do
		cur = cur * CFrame.new(0, 2.4, 0) * CFrame.Angles(math.rad(2.5), 0, math.rad(2))
		makePart(parent, "Trunk", Vector3.new(1.6 - s * 0.07, 2.8, 1.6 - s * 0.07), cur, Color3.fromRGB(115, 72, 42), Enum.Material.Wood)
	end
	local top = cur * CFrame.new(0, 1.1, 0)
	for c = 0, 2 do
		makePart(parent, "Coconut", Vector3.new(1, 1, 1), top * CFrame.Angles(0, math.rad(c * 120), 0) * CFrame.new(0.85, -0.45, 0), Color3.fromRGB(80, 48, 25), Enum.Material.Wood)
	end
	for l = 0, 6 do
		local ang = math.rad(l * 51)
		local seg1 = top * CFrame.Angles(0, ang, math.rad(-20)) * CFrame.new(3.1, 0, 0)
		makePart(parent, "Leaf1", Vector3.new(6, 0.35, 2.3), seg1, Color3.fromRGB(48, 155, 52), Enum.Material.Grass)
		local seg2 = seg1 * CFrame.new(2.8, 0, 0) * CFrame.Angles(0, 0, math.rad(-28)) * CFrame.new(2.6, 0, 0)
		makePart(parent, "Leaf2", Vector3.new(5.4, 0.3, 1.9), seg2, Color3.fromRGB(58, 175, 60), Enum.Material.Grass)
	end
end

local function buildTree(parent, cf)
	makePart(parent, "TreeTrunk", Vector3.new(2.2, 10, 2.2), cf * CFrame.new(0, 5, 0), Color3.fromRGB(102, 65, 36), Enum.Material.Wood)
	makePart(parent, "CrownLow", Vector3.new(13, 4.2, 13), cf * CFrame.new(0, 10.5, 0), Color3.fromRGB(44, 142, 52), Enum.Material.Grass)
	makePart(parent, "CrownMid", Vector3.new(10, 4, 10), cf * CFrame.new(0, 13.5, 0), Color3.fromRGB(54, 162, 62), Enum.Material.Grass)
	makePart(parent, "CrownTop", Vector3.new(6, 3.2, 6), cf * CFrame.new(0, 16.2, 0), Color3.fromRGB(66, 180, 72), Enum.Material.Grass)
end

local function buildBush(parent, cf, flowerColor)
	makePart(parent, "Bush", Vector3.new(4.2, 2.8, 4.2), cf * CFrame.new(0, 1.4, 0) * CFrame.Angles(0, math.rad(25), 0), Color3.fromRGB(46, 152, 54), Enum.Material.Grass)
	makePart(parent, "Flower1", Vector3.new(0.9, 0.7, 0.9), cf * CFrame.new(1, 2.9, 0.7), flowerColor, Enum.Material.SmoothPlastic)
	makePart(parent, "Flower2", Vector3.new(0.9, 0.7, 0.9), cf * CFrame.new(-0.9, 2.9, -0.8), flowerColor, Enum.Material.SmoothPlastic)
end

local function buildBench(parent, cf)
	makePart(parent, "Seat", Vector3.new(7, 0.6, 2.4), cf * CFrame.new(0, 1.6, 0), Color3.fromRGB(135, 88, 48), Enum.Material.WoodPlanks)
	makePart(parent, "Back", Vector3.new(7, 2.2, 0.5), cf * CFrame.new(0, 2.7, 1), Color3.fromRGB(135, 88, 48), Enum.Material.WoodPlanks)
	makePart(parent, "LegL", Vector3.new(0.6, 1.6, 2.2), cf * CFrame.new(-3, 0.8, 0), Color3.fromRGB(45, 50, 60), Enum.Material.Metal)
	makePart(parent, "LegR", Vector3.new(0.6, 1.6, 2.2), cf * CFrame.new(3, 0.8, 0), Color3.fromRGB(45, 50, 60), Enum.Material.Metal)
end

local function buildLamp(parent, cf)
	makePart(parent, "Base", Vector3.new(1.5, 0.8, 1.5), cf * CFrame.new(0, 0.4, 0), Color3.fromRGB(55, 62, 75), Enum.Material.Metal)
	makePart(parent, "Post", Vector3.new(0.6, 8.5, 0.6), cf * CFrame.new(0, 4.25, 0), Color3.fromRGB(40, 46, 58), Enum.Material.Metal)
	local bulb = makePart(parent, "Bulb", Vector3.new(1.4, 1.5, 1.4), cf * CFrame.new(0, 9.1, 0), Color3.fromRGB(240, 232, 205), Enum.Material.Neon)
	makePart(parent, "Cap", Vector3.new(2, 0.45, 2), cf * CFrame.new(0, 10, 0), Color3.fromRGB(40, 46, 58), Enum.Material.Metal)
	local pl = Instance.new("PointLight", bulb)
	pl.Color = Color3.fromRGB(255, 232, 185)
	pl.Brightness = 1.15
	pl.Range = 36
end

-- Удаляем любые старые копии острова, чтобы объекты НИКОГДА не двоились!
for _, old in ipairs(workspace:GetChildren()) do
	if old.Name == "CentralTreasureIsland" then
		old:Destroy()
	end
end

local zone = workspace:WaitForChild("CrystalZone", 10)
local hubX = zone and zone.Position.X or 0
local hubZ = zone and zone.Position.Z or 0
local waterY = detectWaterY(hubX + 250, hubZ + 250)

workspace.Terrain:FillBlock(CFrame.new(hubX, waterY - 8, hubZ), Vector3.new(400, 16, 400), Enum.Material.Water)
workspace.Terrain:FillBlock(CFrame.new(hubX, waterY + 95.5, hubZ), Vector3.new(400, 189, 400), Enum.Material.Air)

local hubModel = Instance.new("Model", workspace)
hubModel.Name = "CentralTreasureIsland"
hubModel.ModelStreamingMode = Enum.ModelStreamingMode.Persistent

local centerCF = CFrame.new(hubX, waterY, hubZ)
makePart(hubModel, "HubSand", Vector3.new(230, 3, 230), centerCF * CFrame.new(0, 0.5, 0), Color3.fromRGB(160, 168, 182), Enum.Material.Snow)
makePart(hubModel, "HubGrass1", Vector3.new(204, 2, 204), centerCF * CFrame.new(0, 2.2, 0), Color3.fromRGB(170, 178, 192), Enum.Material.Snow)
makePart(hubModel, "HubPlaza", Vector3.new(96, 0.6, 96), centerCF * CFrame.new(0, 3.4, 0), Color3.fromRGB(185, 192, 204), Enum.Material.Marble)
makePart(hubModel, "HubGoldRing", Vector3.new(100, 0.45, 100), centerCF * CFrame.new(0, 3.3, 0), Color3.fromRGB(215, 170, 45), Enum.Material.Metal)

if zone then
	zone.CFrame = centerCF * CFrame.new(0, 3.6, 0)
	zone.Size = Vector3.new(165, 1, 165)
	zone.Transparency = 1
	zone.CanCollide = false
end

local targetCrystalY = waterY + 4.8

local function styleSinglePart(part)
	if not part or not part:IsA("BasePart") then return end
	if part.Position.Y > targetCrystalY + 0.5 then
		part.Position = Vector3.new(part.Position.X, targetCrystalY, part.Position.Z)
	end
	if part:GetAttribute("CrystalStyled") then return end
	part:SetAttribute("CrystalStyled", true)

	part.Position = Vector3.new(part.Position.X, targetCrystalY, part.Position.Z)
	part.Size = Vector3.new(2.6, 4.4, 2.6)
	part.Material = Enum.Material.Glass
	part.Transparency = 0.15
	part.Orientation = Vector3.new(0, math.random(0, 360), 0)

	local tip1 = Instance.new("WedgePart")
	tip1.Size = Vector3.new(2.6, 1.8, 1.3)
	tip1.CFrame = part.CFrame * CFrame.new(0, 3.1, 0.65)
	tip1.Color = part.Color
	tip1.Material = Enum.Material.Glass
	tip1.Transparency = 0.15
	tip1.Anchored = true
	tip1.CanCollide = false
	tip1.Parent = part

	local tip2 = Instance.new("WedgePart")
	tip2.Size = Vector3.new(2.6, 1.8, 1.3)
	tip2.CFrame = part.CFrame * CFrame.new(0, 3.1, -0.65) * CFrame.Angles(0, math.rad(180), 0)
	tip2.Color = part.Color
	tip2.Material = Enum.Material.Glass
	tip2.Transparency = 0.15
	tip2.Anchored = true
	tip2.CanCollide = false
	tip2.Parent = part

	for side = -1, 1, 2 do
		local shard = Instance.new("Part")
		shard.Size = Vector3.new(1.3, 2.8, 1.3)
		shard.CFrame = part.CFrame * CFrame.new(side * 1.4, -0.7, 0.4 * side) * CFrame.Angles(math.rad(15 * side), math.rad(30), math.rad(-25 * side))
		shard.Color = part.Color
		shard.Material = Enum.Material.Glass
		shard.Transparency = 0.15
		shard.Anchored = true
		shard.CanCollide = false
		shard.Parent = part
	end
end

local function checkCrystalPart(part)
	if not part or not part:IsA("BasePart") or part == zone or part:IsDescendantOf(hubModel) then return end
	if part.Name == "EventCrystal" or string.find(part.Name, "Meteor") then return end
	local model = part:FindFirstAncestorOfClass("Model")
	if model and (players:GetPlayerFromCharacter(model) or model:FindFirstChildOfClass("Humanoid") or string.find(model.Name, "Island_") or string.find(model.Name, "Pet_") or string.find(model.Name, "Meteor")) then
		return
	end
	local dist2D = (Vector3.new(part.Position.X, 0, part.Position.Z) - Vector3.new(hubX, 0, hubZ)).Magnitude
	if dist2D <= 115 and part:FindFirstChildOfClass("ClickDetector") then
		styleSinglePart(part)
	end
end

workspace.DescendantAdded:Connect(function(desc)
	if desc:IsA("ClickDetector") and desc.Parent then
		task.defer(function()
			checkCrystalPart(desc.Parent)
			task.wait(0.2)
			checkCrystalPart(desc.Parent)
		end)
	end
end)

task.spawn(function()
	while task.wait(1.5) do
		for _, desc in ipairs(workspace:GetDescendants()) do
			if desc:IsA("ClickDetector") and desc.Parent then
				checkCrystalPart(desc.Parent)
			end
		end
	end
end)

-- Просторная площадь 96x96: фонтан отодвинут на юг (Z = +34), центр свободен!
local fCF = centerCF * CFrame.new(0, 3.7, 34)
makePart(hubModel, "FountainBowl", Vector3.new(15, 1.8, 15), fCF * CFrame.new(0, 0.9, 0), Color3.fromRGB(185, 192, 204), Enum.Material.Marble)
makePart(hubModel, "FountainWater", Vector3.new(12.5, 1.9, 12.5), fCF * CFrame.new(0, 1.0, 0), Color3.fromRGB(45, 175, 230), Enum.Material.Glass, 0.25)
makePart(hubModel, "FountainPillar", Vector3.new(2.8, 6.0, 2.8), fCF * CFrame.new(0, 3.9, 0), Color3.fromRGB(220, 175, 45), Enum.Material.Marble)
makePart(hubModel, "FountainTopBowl", Vector3.new(7, 1, 7), fCF * CFrame.new(0, 6.8, 0), Color3.fromRGB(185, 192, 204), Enum.Material.Marble)

local barCF = centerCF * CFrame.new(-46, 3.2, 88)
makePart(hubModel, "BarDeck", Vector3.new(24, 0.7, 18), barCF * CFrame.new(0, 0.35, 0), Color3.fromRGB(145, 95, 50), Enum.Material.WoodPlanks)
makePart(hubModel, "BarCounter", Vector3.new(14, 3.2, 3), barCF * CFrame.new(0, 2.3, 3), Color3.fromRGB(115, 72, 42), Enum.Material.Wood)
makePart(hubModel, "BarRoof", Vector3.new(25, 1.2, 19), barCF * CFrame.new(0, 10.5, 0), Color3.fromRGB(215, 165, 65), Enum.Material.Grass)
for px = -10, 10, 20 do
	for pz = -7, 7, 14 do
		makePart(hubModel, "BarPillar", Vector3.new(1, 10, 1), barCF * CFrame.new(px, 5.4, pz), Color3.fromRGB(105, 65, 35), Enum.Material.Wood)
	end
end
for s = -4, 4, 4 do
	makePart(hubModel, "BarStool", Vector3.new(1.8, 2.2, 1.8), barCF * CFrame.new(s, 1.8, 0), Color3.fromRGB(220, 75, 75), Enum.Material.SmoothPlastic)
end

for rot = 0, 270, 90 do
	local dirCF = centerCF * CFrame.Angles(0, math.rad(rot), 0)
	makePart(hubModel, "HubPier_" .. rot, Vector3.new(12, 1, 36), dirCF * CFrame.new(0, 2.5, -124), Color3.fromRGB(135, 88, 48), Enum.Material.WoodPlanks)
	makePart(hubModel, "HubRoad_" .. rot, Vector3.new(12, 0.4, 56), dirCF * CFrame.new(0, 3.35, -78), Color3.fromRGB(155, 150, 142), Enum.Material.Cobblestone)
	buildLamp(hubModel, dirCF * CFrame.new(-8, 3.2, -98))
	buildLamp(hubModel, dirCF * CFrame.new(8, 3.2, -98))
	buildLamp(hubModel, dirCF * CFrame.new(-8, 3.2, -56))
	buildLamp(hubModel, dirCF * CFrame.new(8, 3.2, -56))
	buildBench(hubModel, dirCF * CFrame.new(-10.5, 3.2, -76) * CFrame.Angles(0, math.rad(-90), 0))
	buildBench(hubModel, dirCF * CFrame.new(10.5, 3.2, -76) * CFrame.Angles(0, math.rad(90), 0))
	makePart(hubModel, "Lounger", Vector3.new(3.2, 0.7, 7), dirCF * CFrame.new(18, 2.3, -108), Color3.fromRGB(235, 115, 45), Enum.Material.SmoothPlastic)
	makePart(hubModel, "UmbPole", Vector3.new(0.4, 7, 0.4), dirCF * CFrame.new(22, 5.2, -108), Color3.fromRGB(165, 170, 180), Enum.Material.Metal)
	makePart(hubModel, "UmbTop", Vector3.new(8, 0.5, 8), dirCF * CFrame.new(22, 8.6, -108), Color3.fromRGB(245, 200, 45), Enum.Material.SmoothPlastic)
	makePart(hubModel, "YachtHull", Vector3.new(7, 2.2, 16), dirCF * CFrame.new(12, 0.6, -132), Color3.fromRGB(245, 245, 248), Enum.Material.SmoothPlastic)
	makePart(hubModel, "YachtMast", Vector3.new(0.4, 11, 0.4), dirCF * CFrame.new(12, 6.5, -132), Color3.fromRGB(160, 165, 175), Enum.Material.Metal)
	makePart(hubModel, "YachtSail", Vector3.new(0.2, 8.5, 6), dirCF * CFrame.new(12, 7.2, -129), Color3.fromRGB(255, 210, 75), Enum.Material.Fabric)
end

for side = -1, 1, 2 do
	local pondCF = centerCF * CFrame.new(side * 64, 3.2, -52)
	makePart(hubModel, "PondRim", Vector3.new(24, 0.8, 20), pondCF, Color3.fromRGB(130, 135, 142), Enum.Material.Cobblestone)
	makePart(hubModel, "PondWater", Vector3.new(20, 0.9, 16), pondCF * CFrame.new(0, 0.1, 0), Color3.fromRGB(45, 165, 230), Enum.Material.Glass, 0.25)
	makePart(hubModel, "PondBridge", Vector3.new(5, 0.6, 22), pondCF * CFrame.new(0, 0.7, 0), Color3.fromRGB(135, 88, 48), Enum.Material.WoodPlanks)
end

local flowerColors = {Color3.fromRGB(255, 90, 110), Color3.fromRGB(255, 215, 60), Color3.fromRGB(110, 185, 255)}
for sx = -1, 1, 2 do
	for sz = -1, 1, 2 do
		buildLushPalm(hubModel, centerCF * CFrame.new(sx * 92, 3.2, sz * 92))
		buildLushPalm(hubModel, centerCF * CFrame.new(sx * 68, 3.2, sz * 94))
		buildTree(hubModel, centerCF * CFrame.new(sx * 82, 3.2, sz * 70))
		buildBush(hubModel, centerCF * CFrame.new(sx * 54, 3.4, sz * 54), flowerColors[(sx + sz + 3) % 3 + 1])

		buildLamp(hubModel, centerCF * CFrame.new(sx * 45, 3.4, sz * 22))
		buildLamp(hubModel, centerCF * CFrame.new(sx * 22, 3.4, sz * 45))
	end
end
-- Ротонда с Колесом Фортуны отодвинута на северный край площади (Z = -34)
local wheelCF = centerCF * CFrame.new(0, 3.6, -34)

for c = 0, 5 do
	local ang = math.rad(c * 60 + 30)
	local colPos = wheelCF * CFrame.Angles(0, ang, 0) * CFrame.new(0, 8.5, 11.5)
	makePart(hubModel, "RotundaCol_" .. c, Vector3.new(1.8, 17, 1.8), colPos, Color3.fromRGB(190, 196, 208), Enum.Material.Marble)
end
makePart(hubModel, "RotundaRing", Vector3.new(2.2, 26, 26), wheelCF * CFrame.new(0, 17.5, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(190, 196, 208), Enum.Material.Marble, 0, Enum.PartType.Cylinder)
makePart(hubModel, "RotundaDome", Vector3.new(23, 8, 23), wheelCF * CFrame.new(0, 19.5, 0), Color3.fromRGB(220, 175, 45), Enum.Material.Metal, 0, Enum.PartType.Ball)

local rotundaLamp = makePart(hubModel, "RotundaLamp", Vector3.new(3, 0.5, 3), wheelCF * CFrame.new(0, 16.3, 0), Color3.fromRGB(240, 232, 205), Enum.Material.Neon)
local rLight = Instance.new("PointLight", rotundaLamp)
rLight.Color = Color3.fromRGB(255, 232, 185)
rLight.Brightness = 1.4
rLight.Range = 50

-- Дополнительные фонари по всему острову (внешнее кольцо и у бара)
for angDeg = 0, 315, 45 do
	local rad = math.rad(angDeg)
	buildLamp(hubModel, centerCF * CFrame.new(math.cos(rad) * 86, 3.2, math.sin(rad) * 86))
	buildLamp(hubModel, centerCF * CFrame.new(math.cos(rad + 0.35) * 62, 3.2, math.sin(rad + 0.35) * 62))
end

local wheelBase = makePart(hubModel, "FortuneStand", Vector3.new(12, 1.4, 8), wheelCF * CFrame.new(0, 0.7, 0), Color3.fromRGB(40, 46, 62), Enum.Material.Marble)
makePart(hubModel, "WheelPillar", Vector3.new(1.8, 8.5, 1.8), wheelCF * CFrame.new(0, 4.9, 1.4), Color3.fromRGB(55, 62, 78), Enum.Material.Metal)

local hubCenterCF = wheelCF * CFrame.new(0, 8.2, 0)
local wheelHub = makePart(hubModel, "WheelCenter", Vector3.new(1.6, 2.4, 2.4), hubCenterCF * CFrame.new(0, 0, -0.35) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(235, 185, 45), Enum.Material.Metal, 0, Enum.PartType.Cylinder)
setLabel(wheelHub, "🎡 КОЛЕСО ФОРТУНЫ [E]\n(Бесплатно раз в 5 мин)", Color3.fromRGB(255, 235, 110), 7.2, 36)

makePart(hubModel, "GoldRim", Vector3.new(0.8, 11.8, 11.8), hubCenterCF * CFrame.new(0, 0, 0.45) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(235, 185, 45), Enum.Material.Metal, 0, Enum.PartType.Cylinder)
makePart(hubModel, "BackDisk", Vector3.new(0.6, 10.6, 10.6), hubCenterCF * CFrame.new(0, 0, 0.2) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(30, 35, 48), Enum.Material.SmoothPlastic, 0, Enum.PartType.Cylinder)

local SECTOR_COLORS = {
	Color3.fromRGB(235, 65, 75),
	Color3.fromRGB(55, 175, 240),
	Color3.fromRGB(65, 200, 95),
	Color3.fromRGB(245, 185, 40),
	Color3.fromRGB(165, 85, 245),
	Color3.fromRGB(245, 115, 45),
	Color3.fromRGB(45, 210, 185),
	Color3.fromRGB(255, 85, 165)
}

local sectors = {}
for i = 1, 8 do
	local angle = math.rad((i - 1) * 45)
	local spoke = makePart(hubModel, "Sector_" .. i, Vector3.new(1.35, 4.4, 0.35), hubCenterCF * CFrame.Angles(0, 0, angle) * CFrame.new(0, 2.8, -0.15), SECTOR_COLORS[i], Enum.Material.SmoothPlastic)
	local peg = makePart(hubModel, "Peg_" .. i, Vector3.new(0.45, 0.45, 0.6), hubCenterCF * CFrame.Angles(0, 0, angle) * CFrame.new(0, 5.35, -0.25), Color3.fromRGB(255, 245, 180), Enum.Material.Neon)
	table.insert(sectors, {Part = spoke, Peg = peg, BaseAngle = angle})
end

local pointer = Instance.new("WedgePart")
pointer.Name = "WheelPointer"
pointer.Size = Vector3.new(0.8, 1.8, 1.4)
pointer.CFrame = hubCenterCF * CFrame.new(0, 6.2, -0.35) * CFrame.Angles(math.rad(180), 0, 0)
pointer.Color = Color3.fromRGB(245, 45, 55)
pointer.Material = Enum.Material.Neon
pointer.Anchored = true
pointer.CanCollide = false
pointer.Parent = hubModel

local wheelPrompt = Instance.new("ProximityPrompt")
wheelPrompt.ActionText = "Крутить Колесо Фортуны"
wheelPrompt.ObjectText = "Колесо Фортуны"
wheelPrompt.RequiresLineOfSight = false
wheelPrompt.MaxActivationDistance = 16
wheelPrompt.Parent = wheelBase

local wheelCooldowns = {}
local isSpinning = false
local PRIZES = {
	{Text = "+300 Кристаллов 💎", Crystals = 300},
	{Text = "+1 000 Кристаллов 💎", Crystals = 1000},
	{Text = "+3 500 Кристаллов 💎", Crystals = 3500},
	{Text = "🎉 ДЖЕКПОТ +10 000 💎!", Crystals = 10000},
	{Text = "⚡ Турбо-Скорость на 60 сек!", SpeedBoost = true}
}

wheelPrompt.Triggered:Connect(function(player)
	if isSpinning then return end
	local now = os.time()
	local nextTime = wheelCooldowns[player.UserId] or 0
	if now < nextTime then
		setLabel(wheelHub, string.format("⏳ Жди ещё %d сек!", nextTime - now), Color3.fromRGB(255, 130, 130), 7.2, 36)
		return
	end

	isSpinning = true
	wheelCooldowns[player.UserId] = now + 300
	setLabel(wheelHub, "🎡 КРУТИМ КОЛЕСО...", Color3.fromRGB(110, 235, 255), 7.2, 36)

	local spinAngle = 0
	local speed = 18
	for step = 1, 90 do
		spinAngle += speed * 0.03
		speed *= 0.965
		for _, s in ipairs(sectors) do
			local a = s.BaseAngle + spinAngle
			s.Part.CFrame = hubCenterCF * CFrame.Angles(0, 0, a) * CFrame.new(0, 2.8, -0.15)
			s.Peg.CFrame = hubCenterCF * CFrame.Angles(0, 0, a) * CFrame.new(0, 5.35, -0.25)
		end
		task.wait(0.03)
	end

	local prize = PRIZES[math.random(1, #PRIZES)]
	local ls = player:FindFirstChild("leaderstats")

	if prize.Crystals and ls and ls:FindFirstChild("Crystals") then
		ls.Crystals.Value += prize.Crystals
	elseif prize.SpeedBoost then
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			local oldSpd = hum.WalkSpeed
			hum.WalkSpeed = oldSpd + 35
			task.delay(60, function()
				if hum and hum.Parent then hum.WalkSpeed = oldSpd end
			end)
		end
	end

	playSfx("Rebirth", wheelHub)
	setLabel(wheelHub, "🎁 ВЫПАЛО: " .. prize.Text, Color3.fromRGB(110, 255, 140), 7.2, 36)
	isSpinning = false

	task.delay(4, function()
		if not isSpinning then
			setLabel(wheelHub, "🎡 КОЛЕСО ФОРТУНЫ [E]\n(Бесплатно раз в 5 мин)", Color3.fromRGB(255, 235, 110), 7.2, 36)
		end
	end)
end)

-- Отодвигаем любой метеорит подальше от центра и уменьшаем его надпись
workspace.DescendantAdded:Connect(function(obj)
	if obj:IsA("BasePart") and (obj.Name == "MeteorCore" or obj.Name == "MeteorCrater") then
		task.defer(function()
			local dist = (Vector3.new(obj.Position.X, 0, obj.Position.Z) - Vector3.new(hubX, 0, hubZ)).Magnitude
			if dist < 62 then
				local model = obj:FindFirstAncestorOfClass("Model")
				if model then
					model:PivotTo(model:GetPivot() + Vector3.new(65, 0, 65))
				else
					obj.Position += Vector3.new(65, 0, 65)
				end
			end
			local bg = obj:FindFirstChildOfClass("BillboardGui")
			if bg then
				bg.Size = UDim2.new(0, 145, 0, 30)
				bg.MaxDistance = 35
				bg.AlwaysOnTop = false
			end
		end)
	end
end)

task.spawn(function()
	while task.wait(2) do
		for _, p in ipairs(players:GetPlayers()) do
			local isl = workspace:FindFirstChild("Island_" .. p.Name)
			local beach = isl and isl:FindFirstChild("BeachBase")
			if beach and not isl:GetAttribute("HubPortalAdded") then
				isl:SetAttribute("HubPortalAdded", true)
				local pCF = beach.CFrame * CFrame.new(-16, 4.5, -118)
				makePart(isl, "PortalFrame", Vector3.new(9, 11, 1.5), pCF * CFrame.new(0, 5.5, 0), Color3.fromRGB(40, 48, 65), Enum.Material.Metal)
				local portal = makePart(isl, "HubPortal", Vector3.new(7, 9.5, 0.8), pCF * CFrame.new(0, 5.2, 0), Color3.fromRGB(0, 195, 255), Enum.Material.Neon, 0.25)
				portal.CanCollide = false
				setLabel(portal, "🌀 ПОРТАЛ: ОСТРОВ КРИСТАЛЛОВ", Color3.fromRGB(110, 235, 255), 6.2, 42)

				local tpCd = {}
				portal.Touched:Connect(function(hit)
					local char = hit:FindFirstAncestorOfClass("Model")
					local root = char and char:FindFirstChild("HumanoidRootPart")
					if root and not tpCd[char] then
						tpCd[char] = true
						root.CFrame = centerCF * CFrame.new(0, 6.5, 0)
						playSfx("BuyUpgrade", portal)
						task.wait(1.5)
						tpCd[char] = nil
					end
				end)
			end
		end
	end
end)
