local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")

local rankEvent = repStorage:FindFirstChild("RankSystemEvent") or Instance.new("RemoteEvent")
rankEvent.Name = "RankSystemEvent"
rankEvent.Parent = repStorage

local RANKS = {
	{
		Id = "galaxy_god",
		MinScore = 250,
		Title = "🌌 БОГ ГАЛАКТИКИ",
		Bonus = 1.50,
		Color = Color3.fromRGB(255, 85, 225),
		GlowColor = Color3.fromRGB(145, 30, 180)
	},
	{
		Id = "emperor",
		MinScore = 150,
		Title = "👑 ИМПЕРАТОР ОСТРОВОВ",
		Bonus = 1.00,
		Color = Color3.fromRGB(255, 210, 55),
		GlowColor = Color3.fromRGB(160, 105, 10)
	},
	{
		Id = "tycoon_lord",
		MinScore = 90,
		Title = "🏰 ВЛАДЫКА ИМПЕРИИ",
		Bonus = 0.70,
		Color = Color3.fromRGB(255, 130, 55),
		GlowColor = Color3.fromRGB(140, 45, 15)
	},
	{
		Id = "crystal_magnate",
		MinScore = 50,
		Title = "💎 МАГНАТ КРИСТАЛЛОВ",
		Bonus = 0.45,
		Color = Color3.fromRGB(55, 215, 255),
		GlowColor = Color3.fromRGB(15, 95, 150)
	},
	{
		Id = "architect",
		MinScore = 24,
		Title = "🏛️ АРХИТЕКТОР ОСОБНЯКА",
		Bonus = 0.30,
		Color = Color3.fromRGB(130, 155, 255),
		GlowColor = Color3.fromRGB(45, 60, 145)
	},
	{
		Id = "miner",
		MinScore = 12,
		Title = "⛏️ МАСТЕР КИРКИ",
		Bonus = 0.20,
		Color = Color3.fromRGB(245, 195, 75),
		GlowColor = Color3.fromRGB(110, 80, 20)
	},
	{
		Id = "builder",
		MinScore = 5,
		Title = "🔨 СТРОИТЕЛЬ БАЗЫ",
		Bonus = 0.10,
		Color = Color3.fromRGB(85, 235, 125),
		GlowColor = Color3.fromRGB(25, 105, 45)
	},
	{
		Id = "newbie",
		MinScore = 0,
		Title = "🌱 НОВИЧОК ОСТРОВА",
		Bonus = 0.00,
		Color = Color3.fromRGB(215, 225, 240),
		GlowColor = Color3.fromRGB(40, 48, 65)
	}
}

local function computePlayerScore(player)
	local ls = player:FindFirstChild("leaderstats")
	local st = player:FindFirstChild("Stats")
	local reb = ls and ls:FindFirstChild("Rebirths") and ls.Rebirths.Value or 0
	local built = st and st:FindFirstChild("BuiltCount") and st.BuiltCount.Value or 0
	local pwr = st and st:FindFirstChild("ToolPower") and st.ToolPower.Value or 1
	return built + (pwr - 1) * 2 + reb * 30
end

local function getRankInfo(player)
	local score = computePlayerScore(player)
	local current = RANKS[#RANKS]
	local nextRank = nil

	for i, r in ipairs(RANKS) do
		if score >= r.MinScore then
			current = r
			nextRank = (i > 1) and RANKS[i - 1] or nil
			break
		end
	end
	return current, nextRank, score
end

local function updatePlayerTitle(player)
	local current, nextRank, score = getRankInfo(player)
	player:SetAttribute("RankTitle", current.Title)
	player:SetAttribute("RankBonus", current.Bonus)

	local char = player.Character
	local head = char and char:FindFirstChild("Head")
	if head then
		local gui = head:FindFirstChild("RankTitleGui")
		if not gui then
			gui = Instance.new("BillboardGui")
			gui.Name = "RankTitleGui"
			gui.Size = UDim2.new(0, 250, 0, 48)
			gui.StudsOffset = Vector3.new(0, 2.8, 0)
			gui.MaxDistance = 75
			gui.AlwaysOnTop = false
			gui.Parent = head

			local badge = Instance.new("TextLabel")
			badge.Name = "SpecialBadge"
			badge.Size = UDim2.new(1, 0, 0.42, 0)
			badge.Position = UDim2.new(0, 0, 0, 0)
			badge.BackgroundTransparency = 1
			badge.Font = Enum.Font.GothamBlack
			badge.TextScaled = true
			badge.TextStrokeTransparency = 0.15
			badge.Parent = gui

			local lbl = Instance.new("TextLabel")
			lbl.Name = "TitleLabel"
			lbl.Size = UDim2.new(1, 0, 0.58, 0)
			lbl.Position = UDim2.new(0, 0, 0.42, 0)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.GothamBlack
			lbl.TextScaled = true
			lbl.TextStrokeTransparency = 0.15
			lbl.Parent = gui
		end

		local badge = gui:FindFirstChild("SpecialBadge")
		if badge then
			if player:GetAttribute("IsAdmin") then
				badge.Text = "🛡️ СОЗДАТЕЛЬ / АДМИН"
				badge.TextColor3 = Color3.fromRGB(255, 85, 95)
			elseif player:GetAttribute("Has2x") then
				badge.Text = "⭐ VIP ИГРОК"
				badge.TextColor3 = Color3.fromRGB(255, 225, 80)
			else
				badge.Text = ""
			end
		end

		local lbl = gui:FindFirstChild("TitleLabel")
		if lbl then
			lbl.Text = current.Bonus > 0 and string.format("%s (+%d%%)", current.Title, math.floor(current.Bonus * 100)) or current.Title
			lbl.TextColor3 = current.Color
			lbl.TextStrokeColor3 = current.GlowColor
		end
	end

	rankEvent:FireClient(player, "Sync", {
		Current = current,
		Next = nextRank,
		Score = score,
		AllRanks = RANKS
	})
end

rankEvent.OnServerEvent:Connect(function(player, action)
	if action == "Request" then
		updatePlayerTitle(player)
	end
end)

-- Пассивный бонус от титула каждую секунду
task.spawn(function()
	while task.wait(1) do
		for _, p in ipairs(players:GetPlayers()) do
			local bonus = p:GetAttribute("RankBonus") or 0
			if bonus > 0 then
				local ls = p:FindFirstChild("leaderstats")
				if ls and ls:FindFirstChild("Crystals") then
					local gain = math.max(1, math.floor((4 + ls.Rebirths.Value * 4) * bonus))
					ls.Crystals.Value += gain
				end
			end
		end
	end
end)

local function hookPlayer(player)
	player.CharacterAdded:Connect(function()
		task.wait(0.5)
		updatePlayerTitle(player)
	end)
	task.spawn(function()
		task.wait(1)
		updatePlayerTitle(player)
	end)
end

players.PlayerAdded:Connect(hookPlayer)
for _, p in ipairs(players:GetPlayers()) do task.spawn(hookPlayer, p) end

task.spawn(function()
	while task.wait(2.5) do
		for _, p in ipairs(players:GetPlayers()) do
			updatePlayerTitle(p)
		end
	end
end)
