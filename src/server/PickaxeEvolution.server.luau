local players = game:GetService("Players")

local TIERS = {
	{
		MinPower = 12,
		Title = "⚡ Лазерная Кирка Императора",
		HandleColor = Color3.fromRGB(30, 35, 50),
		HandleMat = Enum.Material.Metal,
		HeadColor = Color3.fromRGB(0, 225, 255),
		HeadMat = Enum.Material.Neon,
		Sparkles = true,
		Trail = true
	},
	{
		MinPower = 8,
		Title = "💎 Алмазная Кирка",
		HandleColor = Color3.fromRGB(55, 65, 85),
		HandleMat = Enum.Material.Metal,
		HeadColor = Color3.fromRGB(55, 210, 245),
		HeadMat = Enum.Material.Glass,
		Sparkles = true,
		Trail = false
	},
	{
		MinPower = 5,
		Title = "👑 Золотая Кирка",
		HandleColor = Color3.fromRGB(115, 55, 35),
		HandleMat = Enum.Material.Wood,
		HeadColor = Color3.fromRGB(245, 195, 45),
		HeadMat = Enum.Material.Metal,
		Sparkles = false,
		Trail = false
	},
	{
		MinPower = 3,
		Title = "⚔️ Железная Кирка",
		HandleColor = Color3.fromRGB(105, 68, 38),
		HandleMat = Enum.Material.Wood,
		HeadColor = Color3.fromRGB(185, 192, 202),
		HeadMat = Enum.Material.Metal,
		Sparkles = false,
		Trail = false
	},
	{
		MinPower = 1,
		Title = "🪨 Каменная Кирка",
		HandleColor = Color3.fromRGB(125, 82, 46),
		HandleMat = Enum.Material.WoodPlanks,
		HeadColor = Color3.fromRGB(120, 125, 132),
		HeadMat = Enum.Material.Slate,
		Sparkles = false,
		Trail = false
	}
}

local function getTierForPower(power)
	for _, tier in ipairs(TIERS) do
		if power >= tier.MinPower then
			return tier
		end
	end
	return TIERS[#TIERS]
end

local function stylePickaxeTool(tool, power)
	if not tool or not tool:IsA("Tool") then return end
	local tier = getTierForPower(power)

	-- НЕ меняем tool.Name, чтобы скрипт добычи кристаллов всегда узнавал кирку!
	tool.ToolTip = string.format("%s [Уровень %d]", tier.Title, power)

	local handle = tool:FindFirstChild("Handle")
	if handle and handle:IsA("BasePart") then
		handle.Color = tier.HandleColor
		handle.Material = tier.HandleMat
	end

	local headParts = {}
	for _, part in ipairs(tool:GetDescendants()) do
		if part:IsA("BasePart") and part ~= handle then
			part.Color = tier.HeadColor
			part.Material = tier.HeadMat
			table.insert(headParts, part)
		end
	end

	local mainHead = headParts[1] or handle
	if not mainHead then return end

	local sp = mainHead:FindFirstChild("EvoSparkles")
	if tier.Sparkles then
		if not sp then
			sp = Instance.new("Sparkles")
			sp.Name = "EvoSparkles"
			sp.SparkleColor = tier.HeadColor
			sp.Parent = mainHead
		else
			sp.SparkleColor = tier.HeadColor
		end
	elseif sp then
		sp:Destroy()
	end

	local tr = mainHead:FindFirstChild("EvoTrail")
	if tier.Trail then
		if not tr then
			local a0 = Instance.new("Attachment", mainHead)
			a0.Position = Vector3.new(0, 0, -1.6)
			local a1 = Instance.new("Attachment", mainHead)
			a1.Position = Vector3.new(0, 0, 1.6)

			tr = Instance.new("Trail")
			tr.Name = "EvoTrail"
			tr.Attachment0 = a0
			tr.Attachment1 = a1
			tr.Lifetime = 0.35
			tr.Color = ColorSequence.new(Color3.fromRGB(0, 235, 255), Color3.fromRGB(195, 85, 255))
			tr.Transparency = NumberSequence.new(0.15, 1)
			tr.Parent = mainHead
		end
	elseif tr then
		tr:Destroy()
	end
end

local function updatePlayerPickaxes(player)
	local st = player:FindFirstChild("Stats")
	local powerVal = st and st:FindFirstChild("ToolPower")
	local power = powerVal and powerVal.Value or 1

	local bp = player:FindFirstChild("Backpack")
	if bp then
		for _, item in ipairs(bp:GetChildren()) do
			if item:IsA("Tool") then
				stylePickaxeTool(item, power)
			end
		end
	end

	if player.Character then
		for _, item in ipairs(player.Character:GetChildren()) do
			if item:IsA("Tool") then
				stylePickaxeTool(item, power)
			end
		end
	end
end

local function hookPlayer(player)
	local function watchContainer(container)
		if not container then return end
		container.ChildAdded:Connect(function(child)
			if child:IsA("Tool") then
				task.wait(0.05)
				updatePlayerPickaxes(player)
			end
		end)
	end

	watchContainer(player:WaitForChild("Backpack", 5))
	player.CharacterAdded:Connect(function(char)
		watchContainer(char)
		task.wait(0.2)
		updatePlayerPickaxes(player)
	end)
	if player.Character then
		watchContainer(player.Character)
	end

	task.spawn(function()
		local st = player:WaitForChild("Stats", 10)
		local powerVal = st and st:WaitForChild("ToolPower", 10)
		if powerVal then
			powerVal.Changed:Connect(function()
				updatePlayerPickaxes(player)
			end)
			updatePlayerPickaxes(player)
		end
	end)
end

players.PlayerAdded:Connect(hookPlayer)
for _, p in ipairs(players:GetPlayers()) do
	task.spawn(hookPlayer, p)
end
