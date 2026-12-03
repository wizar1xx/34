local players = game:GetService("Players")

local hub = workspace:WaitForChild("CentralTreasureIsland", 15)
local plaza = hub and hub:FindFirstChild("HubPlaza", 10)
if not plaza then return end

local oldThrone = workspace:FindFirstChild("ServerEmperorThrone")
if oldThrone then oldThrone:Destroy() end

local throneModel = Instance.new("Model", workspace)
throneModel.Name = "ServerEmperorThrone"

local baseCF = plaza.CFrame * CFrame.new(-22, 0.5, 0) * CFrame.Angles(0, math.rad(-90), 0)

local function makePart(name, size, cf, color, mat, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.Anchored = true
	p.Parent = throneModel
	return p
end

makePart("Step1", Vector3.new(14, 1, 14), baseCF * CFrame.new(0, 0.5, 0), Color3.fromRGB(235, 238, 245), Enum.Material.Marble)
makePart("Step2", Vector3.new(11, 1, 11), baseCF * CFrame.new(0, 1.5, 0.5), Color3.fromRGB(235, 238, 245), Enum.Material.Marble)
makePart("Carpet1", Vector3.new(4.5, 0.2, 13.5), baseCF * CFrame.new(0, 1.05, -0.2), Color3.fromRGB(190, 35, 50), Enum.Material.Fabric)
makePart("Carpet2", Vector3.new(4.5, 0.2, 10.5), baseCF * CFrame.new(0, 2.05, 0.4), Color3.fromRGB(190, 35, 50), Enum.Material.Fabric)

for side = -1, 1, 2 do
	makePart("Pillar", Vector3.new(1.4, 9, 1.4), baseCF * CFrame.new(side * 5.2, 5.5, 3.2), Color3.fromRGB(235, 238, 245), Enum.Material.Marble)
	makePart("PillarTop", Vector3.new(1.8, 0.8, 1.8), baseCF * CFrame.new(side * 5.2, 10.2, 3.2), Color3.fromRGB(235, 185, 45), Enum.Material.Metal)
	makePart("Orb", Vector3.new(1.5, 1.5, 1.5), baseCF * CFrame.new(side * 5.2, 11.4, 3.2), Color3.fromRGB(65, 200, 245), Enum.Material.Glass, Enum.PartType.Ball)
end

makePart("ThroneBase", Vector3.new(5.4, 1.8, 4.4), baseCF * CFrame.new(0, 2.9, 2.2), Color3.fromRGB(235, 185, 45), Enum.Material.Metal)
makePart("ThroneCushion", Vector3.new(4.4, 0.7, 3.8), baseCF * CFrame.new(0, 4.0, 2.1), Color3.fromRGB(190, 35, 50), Enum.Material.Fabric)
makePart("ThroneBack", Vector3.new(5.2, 7.5, 1.0), baseCF * CFrame.new(0, 6.2, 4.0), Color3.fromRGB(235, 185, 45), Enum.Material.Metal)
makePart("BackVelvet", Vector3.new(3.8, 5.8, 0.4), baseCF * CFrame.new(0, 6.4, 3.45), Color3.fromRGB(190, 35, 50), Enum.Material.Fabric)
makePart("CrownGem", Vector3.new(1.6, 1.6, 1.2), baseCF * CFrame.new(0, 10.6, 3.9) * CFrame.Angles(0, 0, math.rad(45)), Color3.fromRGB(65, 210, 255), Enum.Material.Glass)

for side = -1, 1, 2 do
	makePart("ArmRest", Vector3.new(0.9, 2.6, 4.2), baseCF * CFrame.new(side * 2.5, 3.6, 2.2), Color3.fromRGB(235, 185, 45), Enum.Material.Metal)
end

local signPart = makePart("ThroneSign", Vector3.new(1, 1, 1), baseCF * CFrame.new(0, 13.5, 2), Color3.new(1, 1, 1), Enum.Material.SmoothPlastic)
signPart.Transparency = 1
signPart.CanCollide = false

local gui = Instance.new("BillboardGui", signPart)
gui.Size = UDim2.new(0, 260, 0, 56)
gui.MaxDistance = 55
gui.AlwaysOnTop = false

local lbl = Instance.new("TextLabel", gui)
lbl.Size = UDim2.new(1, 0, 1, 0)
lbl.BackgroundTransparency = 1
lbl.Font = Enum.Font.GothamBlack
lbl.TextScaled = true
lbl.TextStrokeTransparency = 0.15
lbl.TextColor3 = Color3.fromRGB(255, 225, 85)
lbl.Text = "👑 ИМПЕРАТОР СЕРВЕРА:\nЗагрузка..."

local function applySittingPose(dummy)
	-- Ставим таз ровно на красную подушку трона (Y = 5.45)
	dummy:PivotTo(baseCF * CFrame.new(0, 5.45, 2.15))

	-- Сгибаем суставы Motor6D в позу сидения (бедра вперёд на 85°, колени вниз на 80°, руки на подлокотники)
	for _, m in ipairs(dummy:GetDescendants()) do
		if m:IsA("Motor6D") then
			if m.Name == "LeftHip" or m.Name == "RightHip" then
				m.Transform = CFrame.Angles(math.rad(85), 0, 0)
			elseif m.Name == "LeftKnee" or m.Name == "RightKnee" then
				m.Transform = CFrame.Angles(math.rad(-80), 0, 0)
			elseif m.Name == "LeftShoulder" then
				m.Transform = CFrame.Angles(math.rad(42), 0, math.rad(-14))
			elseif m.Name == "RightShoulder" then
				m.Transform = CFrame.Angles(math.rad(42), 0, math.rad(14))
			elseif m.Name == "LeftElbow" or m.Name == "RightElbow" then
				m.Transform = CFrame.Angles(math.rad(35), 0, 0)
			end
		end
	end

	task.wait(0.1)
	for _, pt in ipairs(dummy:GetDescendants()) do
		if pt:IsA("BasePart") then
			pt.Anchored = true
			pt.CanCollide = false
		end
	end
end

local currentEmperorId = 0

local function getTopPlayer()
	local bestPlayer = nil
	local bestScore = -1
	for _, p in ipairs(players:GetPlayers()) do
		local ls = p:FindFirstChild("leaderstats")
		local cr = ls and ls:FindFirstChild("Crystals") and ls.Crystals.Value or 0
		local rb = ls and ls:FindFirstChild("Rebirths") and ls.Rebirths.Value or 0
		local score = rb * 1000000000 + cr
		if score > bestScore then
			bestScore = score
			bestPlayer = p
		end
	end
	return bestPlayer
end

task.spawn(function()
	while task.wait(3) do
		local top = getTopPlayer()
		for _, p in ipairs(players:GetPlayers()) do
			p:SetAttribute("IsServerEmperor", p == top)
		end

		if top then
			lbl.Text = string.format("👑 ИМПЕРАТОР СЕРВЕРА:\n%s (+25%% 💎)", top.Name)

			local ls = top:FindFirstChild("leaderstats")
			if ls and ls:FindFirstChild("Crystals") then
				ls.Crystals.Value += math.max(5, (ls.Rebirths.Value + 1) * 8)
			end

			if currentEmperorId ~= top.UserId then
				currentEmperorId = top.UserId
				local oldDummy = throneModel:FindFirstChild("EmperorStatue")
				if oldDummy then oldDummy:Destroy() end

				pcall(function()
					local desc = players:GetHumanoidDescriptionFromUserId(math.max(1, top.UserId))
					local dummy = players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
					dummy.Name = "EmperorStatue"

					local hum = dummy:FindFirstChildOfClass("Humanoid")
					if hum then
						hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
					end

					for _, pt in ipairs(dummy:GetDescendants()) do
						if pt:IsA("BasePart") then
							pt.Anchored = false
							pt.CanCollide = false
						end
					end

					dummy.Parent = throneModel
					applySittingPose(dummy)
				end)
			end
		end
	end
end)
