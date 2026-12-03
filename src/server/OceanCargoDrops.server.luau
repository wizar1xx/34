local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")
local debris = game:GetService("Debris")

local sharedFolder = repStorage:FindFirstChild("Shared")
local soundModule = sharedFolder and sharedFolder:FindFirstChild("SoundManager")
local SoundManager = soundModule and require(soundModule) or nil

local function playSfx(name, part)
	if SoundManager then
		SoundManager.Play(name, part)
	end
end

local hub = workspace:WaitForChild("CentralTreasureIsland", 15)
local sand = hub and hub:FindFirstChild("HubSand", 10)
local center = sand and sand.Position or Vector3.new(0, 0, 0)

local cargoFolder = Instance.new("Folder", workspace)
cargoFolder.Name = "OceanCargoDrops"

local function spawnCargoCrate()
	if #cargoFolder:GetChildren() >= 4 then return end

	local angle = math.rad(math.random(0, 359))
	local dist = math.random(165, 340)
	local pos = Vector3.new(center.X + math.cos(angle) * dist, center.Y + 1.2, center.Z + math.sin(angle) * dist)

	local model = Instance.new("Model")
	model.Name = "SeaTreasureCrate"

	local crate = Instance.new("Part")
	crate.Name = "CrateBox"
	crate.Size = Vector3.new(6, 5, 6)
	crate.CFrame = CFrame.new(pos) * CFrame.Angles(0, math.rad(math.random(0, 360)), 0)
	crate.Color = Color3.fromRGB(165, 105, 45)
	crate.Material = Enum.Material.WoodPlanks
	crate.Anchored = true
	crate.Parent = model

	local trim = Instance.new("Part")
	trim.Size = Vector3.new(6.3, 1.2, 6.3)
	trim.CFrame = crate.CFrame
	trim.Color = Color3.fromRGB(245, 195, 45)
	trim.Material = Enum.Material.Metal
	trim.Anchored = true
	trim.CanCollide = false
	trim.Parent = model

	-- Вертикальный сигнальный луч в небо, чтобы груз было видно издалека с лодки/вертолёта
	local beacon = Instance.new("Part")
	beacon.Size = Vector3.new(1.5, 95, 1.5)
	beacon.CFrame = CFrame.new(pos + Vector3.new(0, 48, 0))
	beacon.Color = Color3.fromRGB(255, 215, 65)
	beacon.Material = Enum.Material.Neon
	beacon.Transparency = 0.72
	beacon.Anchored = true
	beacon.CanCollide = false
	beacon.Parent = model

	local rewardBase = math.random(800, 2200)

	local gui = Instance.new("BillboardGui", crate)
	gui.Size = UDim2.new(0, 220, 0, 48)
	gui.StudsOffset = Vector3.new(0, 5.5, 0)
	gui.MaxDistance = 140
	gui.AlwaysOnTop = false

	local lbl = Instance.new("TextLabel", gui)
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true
	lbl.TextStrokeTransparency = 0.15
	lbl.TextColor3 = Color3.fromRGB(255, 225, 95)
	lbl.Text = string.format("📦 МОРСКОЙ ГРУЗ [E]\n(+%d 💎 × Rebirth)", rewardBase)

	local prompt = Instance.new("ProximityPrompt", crate)
	prompt.ActionText = "Открыть груз сокровищ"
	prompt.ObjectText = "Морской Груз"
	prompt.RequiresLineOfSight = false
	prompt.MaxActivationDistance = 18

	local opened = false
	prompt.Triggered:Connect(function(player)
		if opened then return end
		opened = true

		local ls = player:FindFirstChild("leaderstats")
		if ls and ls:FindFirstChild("Crystals") then
			local mult = 1 + ls.Rebirths.Value
			if player:GetAttribute("Has2x") then mult *= 2 end
			ls.Crystals.Value += rewardBase * mult
		end

		playSfx("Rebirth", crate)
		model:Destroy()
	end)

	model.Parent = cargoFolder
	debris:AddItem(model, 180)
end

task.spawn(function()
	task.wait(10)
	for _ = 1, 3 do
		spawnCargoCrate()
	end
	while task.wait(90) do
		spawnCargoCrate()
	end
end)
