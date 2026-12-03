local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")

local ptEvent = repStorage:FindFirstChild("PlaytimeRewardEvent") or Instance.new("RemoteEvent")
ptEvent.Name = "PlaytimeRewardEvent"
ptEvent.Parent = repStorage

local sharedFolder = repStorage:FindFirstChild("Shared")
local soundModule = sharedFolder and sharedFolder:FindFirstChild("SoundManager")
local SoundManager = soundModule and require(soundModule) or nil

local function playSfx(name, part)
	if SoundManager then
		SoundManager.Play(name, part)
	end
end

local GIFTS = {
	{Id = 1, Seconds = 300,  Label = "5 мин",  Crystals = 400},
	{Id = 2, Seconds = 600,  Label = "10 мин", Crystals = 1000},
	{Id = 3, Seconds = 1200, Label = "20 мин", Crystals = 2500},
	{Id = 4, Seconds = 1800, Label = "30 мин", Crystals = 5000},
	{Id = 5, Seconds = 2700, Label = "45 мин", Crystals = 9000},
	{Id = 6, Seconds = 3600, Label = "60 мин", Crystals = 18000}
}

local sessionData = {} -- [userId] = { JoinTime = os.time(), Claimed = {} }

local function sendSync(player)
	local d = sessionData[player.UserId]
	if not d then return end
	local elapsed = os.time() - d.JoinTime
	ptEvent:FireClient(player, "Sync", {
		Elapsed = elapsed,
		Claimed = d.Claimed,
		Gifts = GIFTS,
		FriendBonus = player:GetAttribute("FriendBonus") or 0
	})
end

ptEvent.OnServerEvent:Connect(function(player, action, giftId)
	local d = sessionData[player.UserId]
	if not d then return end

	if action == "Request" then
		sendSync(player)
	elseif action == "Claim" and type(giftId) == "number" then
		local info = GIFTS[giftId]
		if not info or d.Claimed[giftId] then return end

		local elapsed = os.time() - d.JoinTime
		if elapsed < info.Seconds then return end

		d.Claimed[giftId] = true
		local ls = player:FindFirstChild("leaderstats")
		if ls and ls:FindFirstChild("Crystals") then
			local mult = 1 + ls.Rebirths.Value
			if player:GetAttribute("Has2x") then mult *= 2 end
			ls.Crystals.Value += info.Crystals * mult
		end

		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		playSfx("Rebirth", root)
		sendSync(player)
	end
end)

-- Подсчёт друзей на сервере (+15% за каждого друга, максимум +60%) и начисление бонуса
local function updateFriendBonuses()
	local all = players:GetPlayers()
	for _, p1 in ipairs(all) do
		local friendsOnline = 0
		for _, p2 in ipairs(all) do
			if p1 ~= p2 then
				local ok, isFriend = pcall(function()
					return p1:IsFriendsWith(p2.UserId)
				end)
				if ok and isFriend then
					friendsOnline += 1
				end
			end
		end
		local bonus = math.min(0.60, friendsOnline * 0.15)
		p1:SetAttribute("FriendBonus", bonus)
	end
end

players.PlayerAdded:Connect(function(player)
	sessionData[player.UserId] = {JoinTime = os.time(), Claimed = {}}
	task.wait(1.5)
	updateFriendBonuses()
	sendSync(player)
end)

for _, p in ipairs(players:GetPlayers()) do
	sessionData[p.UserId] = {JoinTime = os.time(), Claimed = {}}
end
updateFriendBonuses()

players.PlayerRemoving:Connect(function(player)
	sessionData[player.UserId] = nil
	task.delay(0.5, updateFriendBonuses)
end)

task.spawn(function()
	while task.wait(2) do
		for _, p in ipairs(players:GetPlayers()) do
			local fBonus = p:GetAttribute("FriendBonus") or 0
			if fBonus > 0 then
				local ls = p:FindFirstChild("leaderstats")
				if ls and ls:FindFirstChild("Crystals") then
					ls.Crystals.Value += math.max(1, math.floor((5 + ls.Rebirths.Value * 5) * fBonus))
				end
			end
		end
	end
end)
