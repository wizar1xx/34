local players = game:GetService("Players")
local dataStoreService = game:GetService("DataStoreService")

local globalTopStore = dataStoreService:GetOrderedDataStore("IslandEmpire_GlobalTop_v1")

local hub = workspace:WaitForChild("CentralTreasureIsland", 15)
local plaza = hub and hub:FindFirstChild("HubPlaza", 10)
if not plaza then return end

for _, old in ipairs(workspace:GetChildren()) do
	if old.Name == "CentralLeaderboardBoards" then
		old:Destroy()
	end
end

local boardsModel = Instance.new("Model", workspace)
boardsModel.Name = "CentralLeaderboardBoards"

local function formatShort(n)
	if n >= 1e9 then return string.format("%.1fB", n / 1e9) end
	if n >= 1e6 then return string.format("%.1fM", n / 1e6) end
	if n >= 1e3 then return string.format("%.1fK", n / 1e3) end
	return tostring(n)
end

local function createBoardStand(name, cf, titleText, accentColor)
	local stand = Instance.new("Part")
	stand.Name = name .. "_Base"
	stand.Size = Vector3.new(13, 1.2, 3)
	stand.CFrame = cf * CFrame.new(0, 0.6, 0)
	stand.Color = Color3.fromRGB(45, 52, 68)
	stand.Material = Enum.Material.Marble
	stand.Anchored = true
	stand.Parent = boardsModel

	local screen = Instance.new("Part")
	screen.Name = name .. "_Screen"
	screen.Size = Vector3.new(12, 13.5, 1.2)
	screen.CFrame = cf * CFrame.new(0, 7.9, 0)
	screen.Color = Color3.fromRGB(22, 26, 38)
	screen.Material = Enum.Material.SmoothPlastic
	screen.Anchored = true
	screen.Parent = boardsModel

	local frameTop = Instance.new("Part")
	frameTop.Size = Vector3.new(12.8, 0.8, 1.6)
	frameTop.CFrame = cf * CFrame.new(0, 14.8, 0)
	frameTop.Color = accentColor
	frameTop.Material = Enum.Material.Metal
	frameTop.Anchored = true
	frameTop.Parent = boardsModel

	local sGui = Instance.new("SurfaceGui")
	sGui.Face = Enum.NormalId.Front
	sGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sGui.PixelsPerStud = 40
	sGui.Parent = screen

	local bg = Instance.new("Frame")
	bg.Size = UDim2.new(1, 0, 1, 0)
	bg.BackgroundColor3 = Color3.fromRGB(18, 22, 34)
	bg.BorderSizePixel = 0
	bg.Parent = sGui

	local header = Instance.new("TextLabel")
	header.Size = UDim2.new(1, -16, 0, 52)
	header.Position = UDim2.new(0, 8, 0, 8)
	header.BackgroundColor3 = accentColor
	header.TextColor3 = Color3.fromRGB(255, 255, 255)
	header.Font = Enum.Font.GothamBlack
	header.TextScaled = true
	header.Text = titleText
	header.Parent = bg
	Instance.new("UICorner", header).CornerRadius = UDim.new(0, 10)

	local listFrame = Instance.new("Frame")
	listFrame.Size = UDim2.new(1, -20, 1, -72)
	listFrame.Position = UDim2.new(0, 10, 0, 66)
	listFrame.BackgroundTransparency = 1
	listFrame.Parent = bg

	local layout = Instance.new("UIListLayout", listFrame)
	layout.Padding = UDim.new(0, 4)

	local rows = {}
	for i = 1, 10 do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 41)
		row.BackgroundColor3 = (i == 1) and Color3.fromRGB(65, 55, 25) or Color3.fromRGB(28, 35, 52)
		row.Parent = listFrame
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

		local rankLbl = Instance.new("TextLabel")
		rankLbl.Size = UDim2.new(0.16, 0, 1, 0)
		rankLbl.BackgroundTransparency = 1
		rankLbl.Font = Enum.Font.GothamBlack
		rankLbl.TextSize = 20
		rankLbl.TextColor3 = (i == 1 and Color3.fromRGB(255, 215, 55)) or (i == 2 and Color3.fromRGB(215, 225, 235)) or (i == 3 and Color3.fromRGB(215, 145, 85)) or Color3.fromRGB(160, 175, 200)
		rankLbl.Text = (i == 1 and "🥇") or (i == 2 and "🥈") or (i == 3 and "🥉") or ("#" .. i)
		rankLbl.Parent = row

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Size = UDim2.new(0.50, 0, 1, 0)
		nameLbl.Position = UDim2.new(0.16, 0, 0, 0)
		nameLbl.BackgroundTransparency = 1
		nameLbl.Font = Enum.Font.GothamBold
		nameLbl.TextSize = 19
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left
		nameLbl.TextColor3 = Color3.fromRGB(245, 248, 255)
		nameLbl.Text = "—"
		nameLbl.Parent = row

		local valLbl = Instance.new("TextLabel")
		valLbl.Size = UDim2.new(0.32, 0, 1, 0)
		valLbl.Position = UDim2.new(0.66, 0, 0, 0)
		valLbl.BackgroundTransparency = 1
		valLbl.Font = Enum.Font.GothamBlack
		valLbl.TextSize = 18
		valLbl.TextXAlignment = Enum.TextXAlignment.Right
		valLbl.TextColor3 = Color3.fromRGB(95, 235, 135)
		valLbl.Text = ""
		valLbl.Parent = row

		rows[i] = {Name = nameLbl, Val = valLbl}
	end

	return rows
end

-- Строго по двум углам площади, лицом к центру!
local leftCornerPos = plaza.Position + Vector3.new(-38, 0.5, -34)
local rightCornerPos = plaza.Position + Vector3.new(38, 0.5, -34)
local lookTarget = plaza.Position + Vector3.new(0, 0.5, 0)

local leftCornerCF = CFrame.lookAt(leftCornerPos, lookTarget) * CFrame.Angles(0, math.rad(180), 0)
local rightCornerCF = CFrame.lookAt(rightCornerPos, lookTarget) * CFrame.Angles(0, math.rad(180), 0)

local serverRows = createBoardStand("ServerTop", leftCornerCF, "🏆 ТОП СЕРВЕРА", Color3.fromRGB(45, 155, 235))
local worldRows = createBoardStand("WorldTop", rightCornerCF, "🌍 ТОП МИРА (ВСЕ ВРЕМЯ)", Color3.fromRGB(235, 170, 35))

local nameCache = {}
local function getNameFromId(userId)
	if userId <= 0 then return "Тест-Игрок" end
	if nameCache[userId] then return nameCache[userId] end
	local ok, res = pcall(function()
		return players:GetNameFromUserIdAsync(userId)
	end)
	if ok and res then
		nameCache[userId] = res
		return res
	end
	return "Игрок #" .. userId
end

task.spawn(function()
	while task.wait(4) do
		local list = {}
		for _, p in ipairs(players:GetPlayers()) do
			local ls = p:FindFirstChild("leaderstats")
			local cr = ls and ls:FindFirstChild("Crystals") and ls.Crystals.Value or 0
			local rb = ls and ls:FindFirstChild("Rebirths") and ls.Rebirths.Value or 0
			table.insert(list, {
				Name = p.Name,
				Rebirths = rb,
				Crystals = cr,
				Score = rb * 1000000000 + cr
			})
		end

		table.sort(list, function(a, b) return a.Score > b.Score end)

		for i = 1, 10 do
			local entry = list[i]
			if entry then
				serverRows[i].Name.Text = entry.Name
				serverRows[i].Val.Text = string.format("♻️%d | %s💎", entry.Rebirths, formatShort(entry.Crystals))
			else
				serverRows[i].Name.Text = "Свободно"
				serverRows[i].Val.Text = ""
			end
		end
	end
end)

local function refreshWorldLeaderboard()
	for _, p in ipairs(players:GetPlayers()) do
		if p.UserId > 0 then
			local ls = p:FindFirstChild("leaderstats")
			local cr = ls and ls:FindFirstChild("Crystals") and ls.Crystals.Value or 0
			local rb = ls and ls:FindFirstChild("Rebirths") and ls.Rebirths.Value or 0
			local score = rb * 1000000 + math.min(999999, math.floor(cr / 1000))
			if score > 0 then
				pcall(function()
					globalTopStore:SetAsync(tostring(p.UserId), score)
				end)
			end
		end
	end

	local ok, pages = pcall(function()
		return globalTopStore:GetSortedAsync(false, 10)
	end)
	if ok and pages then
		local topData = pages:GetCurrentPage()
		for i = 1, 10 do
			local item = topData[i]
			if item then
				local uid = tonumber(item.key) or 0
				local raw = tonumber(item.value) or 0
				local rb = math.floor(raw / 1000000)
				local crK = raw % 1000000
				worldRows[i].Name.Text = getNameFromId(uid)
				worldRows[i].Val.Text = string.format("♻️%d | %s💎", rb, formatShort(crK * 1000))
			else
				worldRows[i].Name.Text = "—"
				worldRows[i].Val.Text = ""
			end
		end
	end
end

task.spawn(function()
	task.wait(3)
	refreshWorldLeaderboard()
	while task.wait(25) do
		refreshWorldLeaderboard()
	end
end)
