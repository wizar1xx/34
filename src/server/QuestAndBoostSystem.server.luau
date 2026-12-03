local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")
local dataStoreService = game:GetService("DataStoreService")

local questStore = dataStoreService:GetDataStore("IslandEmpire_Quests_v1")

local questEvent = repStorage:FindFirstChild("QuestSystemEvent") or Instance.new("RemoteEvent")
questEvent.Name = "QuestSystemEvent"
questEvent.Parent = repStorage

local sharedFolder = repStorage:FindFirstChild("Shared")
local soundModule = sharedFolder and sharedFolder:FindFirstChild("SoundManager")
local SoundManager = soundModule and require(soundModule) or nil

local function playSfx(name, part)
	if SoundManager then
		SoundManager.Play(name, part)
	end
end

local QUESTS = {
	{
		Id = "build_5",
		Title = "🏗️ Архитектор: Построй 5 этапов базы",
		Goal = 5,
		Reward = 600,
		GetProgress = function(p)
			local st = p:FindFirstChild("Stats")
			return st and st:FindFirstChild("BuiltCount") and st.BuiltCount.Value or 0
		end
	},
	{
		Id = "power_5",
		Title = "⛏️ Шахтёр: Прокачай кирку до 5 уровня",
		Goal = 5,
		Reward = 1500,
		GetProgress = function(p)
			local st = p:FindFirstChild("Stats")
			return st and st:FindFirstChild("ToolPower") and st.ToolPower.Value or 1
		end
	},
	{
		Id = "build_15",
		Title = "🏰 Магнат: Построй 15 этапов базы",
		Goal = 15,
		Reward = 6000,
		GetProgress = function(p)
			local st = p:FindFirstChild("Stats")
			return st and st:FindFirstChild("BuiltCount") and st.BuiltCount.Value or 0
		end
	},
	{
		Id = "rebirth_1",
		Title = "♻️ Перерождение: Сделай 1 Rebirth",
		Goal = 1,
		Reward = 4000,
		GetProgress = function(p)
			local ls = p:FindFirstChild("leaderstats")
			return ls and ls:FindFirstChild("Rebirths") and ls.Rebirths.Value or 0
		end
	},
	{
		Id = "build_24",
		Title = "👑 Император: Построй всю базу (24/24)",
		Goal = 24,
		Reward = 25000,
		GetProgress = function(p)
			local st = p:FindFirstChild("Stats")
			return st and st:FindFirstChild("BuiltCount") and st.BuiltCount.Value or 0
		end
	}
}

local claimedQuests = {} -- [userId] = { [questId] = true }

local function buildSyncPayload(player)
	local claimed = claimedQuests[player.UserId] or {}
	local list = {}
	for _, q in ipairs(QUESTS) do
		local cur = math.min(q.Goal, q.GetProgress(player))
		table.insert(list, {
			Id = q.Id,
			Title = q.Title,
			Current = cur,
			Goal = q.Goal,
			Reward = q.Reward,
			Claimed = claimed[q.Id] == true
		})
	end
	return list
end

questEvent.OnServerEvent:Connect(function(player, action, questId)
	if action == "Request" then
		questEvent:FireClient(player, "Sync", buildSyncPayload(player))
	elseif action == "Claim" and type(questId) == "string" then
		local claimed = claimedQuests[player.UserId]
		if not claimed or claimed[questId] then return end

		for _, q in ipairs(QUESTS) do
			if q.Id == questId then
				if q.GetProgress(player) >= q.Goal then
					claimed[questId] = true
					local ls = player:FindFirstChild("leaderstats")
					if ls and ls:FindFirstChild("Crystals") then
						ls.Crystals.Value += q.Reward
					end
					local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
					playSfx("Rebirth", root)

					questEvent:FireClient(player, "Sync", buildSyncPayload(player))
					task.spawn(function()
						pcall(function()
							questStore:SetAsync("Claimed_" .. player.UserId, claimed)
						end)
					end)
				end
				break
			end
		end
	end
end)

-- Периодически обновляем прогресс квестов у игроков
task.spawn(function()
	while task.wait(2) do
		for _, p in ipairs(players:GetPlayers()) do
			if claimedQuests[p.UserId] then
				questEvent:FireClient(p, "Sync", buildSyncPayload(p))
			end
		end
	end
end)

-- Серверный ивент «Золотая Лихорадка» (каждые 12 минут на 2 минуты)
task.spawn(function()
	while true do
		task.wait(720)
		workspace:SetAttribute("GoldRushActive", true)
		questEvent:FireAllClients("Rush", true, 120)

		-- Бонусные кристаллы всем онлайн-игрокам во время Золотой Лихорадки
		for sec = 1, 120 do
			for _, p in ipairs(players:GetPlayers()) do
				local ls = p:FindFirstChild("leaderstats")
				if ls and ls:FindFirstChild("Crystals") then
					ls.Crystals.Value += 5 * (1 + ls.Rebirths.Value)
				end
			end
			task.wait(1)
		end

		workspace:SetAttribute("GoldRushActive", false)
		questEvent:FireAllClients("Rush", false, 0)
	end
end)

local function loadPlayerQuests(player)
	local data = {}
	local ok, saved = pcall(function()
		return questStore:GetAsync("Claimed_" .. player.UserId)
	end)
	if ok and type(saved) == "table" then
		data = saved
	end
	claimedQuests[player.UserId] = data
	task.wait(1)
	questEvent:FireClient(player, "Sync", buildSyncPayload(player))
end

players.PlayerAdded:Connect(loadPlayerQuests)
for _, p in ipairs(players:GetPlayers()) do task.spawn(loadPlayerQuests, p) end
players.PlayerRemoving:Connect(function(p) claimedQuests[p.UserId] = nil end)
