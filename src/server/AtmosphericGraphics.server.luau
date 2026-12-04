local lighting = game:GetService("Lighting")
local players = game:GetService("Players")

pcall(function()
	lighting.Technology = Enum.Technology.Future
end)

-- Заменяем всю траву в ландшафте Terrain на снег по всей карте и срезаем торчащий холм в центре!
pcall(function()
	local region = Region3.new(Vector3.new(-1024, -60, -1024), Vector3.new(1024, 180, 1024)):ExpandToGrid(4)
	workspace.Terrain:ReplaceMaterial(region, 4, Enum.Material.Grass, Enum.Material.Snow)
	workspace.Terrain:ReplaceMaterial(region, 4, Enum.Material.LeafyGrass, Enum.Material.Snow)
end)

-- Вычищаем лишний рельеф Terrain выше воды в радиусе Центрального Острова
pcall(function()
	local zone = workspace:FindFirstChild("CrystalZone")
	local cx = zone and zone.Position.X or 0
	local cz = zone and zone.Position.Z or 0
	workspace.Terrain:FillBlock(CFrame.new(cx, 60, cz), Vector3.new(320, 118, 320), Enum.Material.Air)
	workspace.Terrain:FillBlock(CFrame.new(cx, -12, cz), Vector3.new(320, 22, 320), Enum.Material.Water)
end)

lighting.ClockTime = 14.5
lighting.GeographicLatitude = 55
lighting.Brightness = 1.05
lighting.ExposureCompensation = -0.35
lighting.Ambient = Color3.fromRGB(78, 84, 96)
lighting.OutdoorAmbient = Color3.fromRGB(92, 98, 112)
lighting.ColorShift_Top = Color3.fromRGB(170, 182, 200)
lighting.ColorShift_Bottom = Color3.fromRGB(50, 56, 68)
lighting.GlobalShadows = true
lighting.ShadowSoftness = 0.4
lighting.EnvironmentDiffuseScale = 0.45
lighting.EnvironmentSpecularScale = 0.45

for _, child in ipairs(lighting:GetChildren()) do
	if child:IsA("Atmosphere") or child:IsA("Sky") or child:IsA("BloomEffect") or child:IsA("ColorCorrectionEffect") or child:IsA("DepthOfFieldEffect") or child:IsA("SunRaysEffect") then
		child:Destroy()
	end
end

local atmosphere = Instance.new("Atmosphere")
atmosphere.Density = 0.36
atmosphere.Offset = 0.15
atmosphere.Color = Color3.fromRGB(125, 134, 148)
atmosphere.Decay = Color3.fromRGB(80, 90, 105)
atmosphere.Glare = 0.05
atmosphere.Haze = 1.8
atmosphere.Parent = lighting

local sky = Instance.new("Sky")
sky.CelestialBodiesShown = false
sky.StarCount = 0
sky.SkyboxBk = "rbxassetid://600830446"
sky.SkyboxDn = "rbxassetid://600831635"
sky.SkyboxFt = "rbxassetid://600832720"
sky.SkyboxLf = "rbxassetid://600886090"
sky.SkyboxRt = "rbxassetid://600833862"
sky.SkyboxUp = "rbxassetid://600835177"
sky.Parent = lighting

local bloom = Instance.new("BloomEffect")
bloom.Intensity = 0.28
bloom.Size = 20
bloom.Threshold = 2.2
bloom.Parent = lighting

local cc = Instance.new("ColorCorrectionEffect")
cc.Brightness = -0.02
cc.Contrast = 0.14
cc.Saturation = -0.28
cc.TintColor = Color3.fromRGB(232, 240, 250)
cc.Parent = lighting

local function styleWorldPart(obj)
	if not obj or not obj:IsA("BasePart") then return end

	local hub = workspace:FindFirstChild("CentralTreasureIsland")
	if hub and obj:IsDescendantOf(hub) then
		if obj.Name == "Bush" or obj.Name == "Flower1" or obj.Name == "Flower2" then
			obj:Destroy()
			return
		end
	end

	if obj.Material == Enum.Material.Grass and obj.Name ~= "Leaf1" and obj.Name ~= "Leaf2" and not string.find(obj.Name, "Crown") then
		obj.Material = Enum.Material.Snow
		obj.Color = Color3.fromRGB(165, 174, 188)
	elseif obj.Material == Enum.Material.Sand then
		obj.Material = Enum.Material.Snow
		obj.Color = Color3.fromRGB(150, 160, 175)
	elseif obj.Material == Enum.Material.Marble then
		obj.Color = Color3.fromRGB(185, 192, 204)
	elseif string.find(obj.Name, "Crown") or obj.Name == "Leaf1" or obj.Name == "Leaf2" then
		obj.Color = Color3.fromRGB(54, 72, 62)
	end

	if (obj.Name == "Bulb" or obj.Name == "RotundaLamp") and not obj:GetAttribute("ConeAdded") then
		obj:SetAttribute("ConeAdded", true)
		obj.Material = Enum.Material.Neon
		obj.Color = Color3.fromRGB(240, 232, 205)

		local pl = obj:FindFirstChildOfClass("PointLight") or Instance.new("PointLight", obj)
		pl.Color = Color3.fromRGB(255, 232, 185)
		pl.Brightness = 1.15
		pl.Range = 36
		pl.Shadows = true

		local attTop = Instance.new("Attachment", obj)
		attTop.Position = Vector3.new(0, -0.4, 0)

		local attBottom = Instance.new("Attachment", obj)
		attBottom.Position = Vector3.new(0, -9.5, 0)

		local beam = Instance.new("Beam")
		beam.Attachment0 = attTop
		beam.Attachment1 = attBottom
		beam.Width0 = 1.0
		beam.Width1 = 8.5
		beam.FaceCamera = true
		beam.LightEmission = 0.5
		beam.LightInfluence = 0
		beam.Color = ColorSequence.new(Color3.fromRGB(235, 230, 210))
		beam.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.72),
			NumberSequenceKeypoint.new(0.6, 0.9),
			NumberSequenceKeypoint.new(1, 1)
		})
		beam.Parent = obj
	end
end

for _, obj in ipairs(workspace:GetDescendants()) do
	styleWorldPart(obj)
end

workspace.DescendantAdded:Connect(function(obj)
	if obj:IsA("BasePart") then
		task.defer(styleWorldPart, obj)
	end
end)

local function attachSnowToPlayer(player)
	local function setupChar(char)
		local root = char:WaitForChild("HumanoidRootPart", 10)
		if not root or char:FindFirstChild("PlayerSnowEmitter") then return end

		local snowBox = Instance.new("Part")
		snowBox.Name = "PlayerSnowEmitter"
		snowBox.Size = Vector3.new(90, 1, 90)
		snowBox.Transparency = 1
		snowBox.CanCollide = false
		snowBox.Anchored = false
		snowBox.Massless = true
		snowBox.CFrame = root.CFrame * CFrame.new(0, 28, 0)
		snowBox.Parent = char

		local weld = Instance.new("WeldConstraint")
		weld.Part0 = root
		weld.Part1 = snowBox
		weld.Parent = snowBox

		local emitter = Instance.new("ParticleEmitter")
		emitter.Texture = "rbxassetid://241685484"
		emitter.Rate = 50
		emitter.Lifetime = NumberRange.new(4, 6)
		emitter.Speed = NumberRange.new(5, 8)
		emitter.EmissionDirection = Enum.NormalId.Bottom
		emitter.SpreadAngle = Vector2.new(15, 15)
		emitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.16),
			NumberSequenceKeypoint.new(1, 0.11)
		})
		emitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.25),
			NumberSequenceKeypoint.new(0.85, 0.4),
			NumberSequenceKeypoint.new(1, 1)
		})
		emitter.LightEmission = 0.2
		emitter.Parent = snowBox
	end

	player.CharacterAdded:Connect(setupChar)
	if player.Character then
		task.spawn(setupChar, player.Character)
	end
end

players.PlayerAdded:Connect(attachSnowToPlayer)
for _, p in ipairs(players:GetPlayers()) do
	attachSnowToPlayer(p)
end

task.spawn(function()
	while task.wait(0.2) do
		local t = lighting.ClockTime
		if t >= 6 and t < 19.5 then
			lighting.ClockTime = (t + 0.003) % 24
			lighting.Brightness = 1.05
		else
			lighting.ClockTime = (t + 0.025) % 24
			lighting.Brightness = 0.75
		end
	end
end)
