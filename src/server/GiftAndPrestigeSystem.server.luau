local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")

local giftEvent = repStorage:FindFirstChild("PlayerGiftEvent") or Instance.new("RemoteEvent")
giftEvent.Name = "PlayerGiftEvent"
giftEvent.Parent = repStorage

local sharedFolder = repStorage:FindFirstChild("Shared")
local soundModule = sharedFolder and sharedFolder:FindFirstChild("SoundManager")
local SoundManager = soundModule and require(soundModule) or nil

local function playSfx(name, part)
	if SoundManager then
		SoundManager.Play(name, part)
	end
end

local lastGiftTime = {}

giftEvent.OnServerEvent:Connect(function(sender, targetUserId, amount)
	if type(targetUserId) ~= "number" or type(amount) ~= "number" then return end
	amount = math.floor(amount)
	if amount < 50 or amount > 1000000 then return end

	local now = os.time()
	if (now - (lastGiftTime[sender.UserId] or 0)) < 3 then return end
	lastGiftTime[sender.UserId] = now

	local receiver = players:GetPlayerByUserId(targetUserId)
	if not receiver or receiver == sender then
		giftEvent:FireClient(sender, "Feedback", false, "❌ Игрок не найден на сервере!")
		return
	end

	local sLs = sender:FindFirstChild("leaderstats")
	local rLs = receiver:FindFirstChild("leaderstats")
	local sCr = sLs and sLs:FindFirstChild("Crystals")
	local rCr = rLs and rLs:FindFirstChild("Crystals")

	if not sCr or not rCr or sCr.Value < amount then
		giftEvent:FireClient(sender, "Feedback", false, "❌ Недостаточно кристаллов!")
		return
	end

	sCr.Value -= amount
	rCr.Value += amount

	local sRoot = sender.Character and sender.Character:FindFirstChild("HumanoidRootPart")
	local rRoot = receiver.Character and receiver.Character:FindFirstChild("HumanoidRootPart")
	playSfx("BuyUpgrade", sRoot)
	playSfx("Rebirth", rRoot)

	giftEvent:FireClient(sender, "Feedback", true, string.format("✅ Вы отправили %d 💎 игроку %s!", amount, receiver.Name))
	giftEvent:FireClient(receiver, "Received", sender.Name, amount)
end)

-- Привилегия за Rebirth (1+ Rebirth): Авто-Сбор накопленных кристаллов с коллектора базы!
task.spawn(function()
	while task.wait(3) do
		for _, p in ipairs(players:GetPlayers()) do
			local ls = p:FindFirstChild("leaderstats")
			local reb = ls and ls:FindFirstChild("Rebirths") and ls.Rebirths.Value or 0
			if reb >= 1 then
				local isl = workspace:FindFirstChild("Island_" .. p.Name)
				local col = isl and isl:FindFirstChild("CrystalCollector", true)
				if col and col:IsA("BasePart") then
					local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
					if root and firetouchinterest then
						firetouchinterest(root, col, 0)
						task.wait()
						firetouchinterest(root, col, 1)
					end
				end
			end
		end
	end
end)
