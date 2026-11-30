-- Барьеры по краям карты: невидимые вертикальные стены,
-- через которые игрок физически не может выйти за границу.
-- Внизу тоже есть страховочный пол на случай падения с высоты.

local players = game:GetService("Players")
local workspace = game:GetService("Workspace")

-- Настройки под вашу карту
local MIN_X, MAX_X = -1024, 1024 -- точные границы всей карты 2048 по X
local MIN_Z, MAX_Z = -1024, 1024 -- точные границы всей карты 2048 по Z
local WALL_BOTTOM = -50          -- чуть ниже уровня воды/дна, чтобы не провалились
local WALL_TOP = 300             -- выше самой высокой точки (252)
local WALL_THICKNESS = 4       -- толщина стен

local walls = {}

local function makeWall(name, size, center)
	local wall = Instance.new("Part")
	wall.Name = name
	wall.Size = size
	wall.CFrame = CFrame.new(center)
	wall.Anchored = true
	wall.CanCollide = true
	wall.Transparency = 1 -- невидимая; для отладки поставьте 0.5
	wall.Parent = workspace
	table.insert(walls, wall)
	return wall
end

local width = MAX_X - MIN_X + WALL_THICKNESS * 2
local depth = MAX_Z - MIN_Z + WALL_THICKNESS * 2
local height = WALL_TOP - WALL_BOTTOM
local midY = (WALL_BOTTOM + WALL_TOP) / 2
local midX = (MIN_X + MAX_X) / 2
local midZ = (MIN_Z + MAX_Z) / 2

-- Четыре стены по периметру
makeWall("Barrier_North", Vector3.new(width, height, WALL_THICKNESS), Vector3.new(midX, midY, MAX_Z + WALL_THICKNESS / 2))
makeWall("Barrier_South", Vector3.new(width, height, WALL_THICKNESS), Vector3.new(midX, midY, MIN_Z - WALL_THICKNESS / 2))
makeWall("Barrier_East", Vector3.new(WALL_THICKNESS, height, depth), Vector3.new(MAX_X + WALL_THICKNESS / 2, midY, midZ))
makeWall("Barrier_West", Vector3.new(WALL_THICKNESS, height, depth), Vector3.new(MIN_X - WALL_THICKNESS / 2, midY, midZ))

-- Страховочный пол под картой: если игрок всё-таки упал с высоты,
-- возвращает его на спавн вместо вечного падения
local FLOOR_Y = WALL_BOTTOM - 50
local safetyFloor = Instance.new("Part")
safetyFloor.Name = "SafetyFloor"
safetyFloor.Size = Vector3.new(width, 10, depth)
safetyFloor.CFrame = CFrame.new(midX, FLOOR_Y, midZ)
safetyFloor.Anchored = true
safetyFloor.CanCollide = true
safetyFloor.Transparency = 1
safetyFloor.Parent = workspace

local function findSpawnPosition()
	local spawnLocation = workspace:FindFirstChildOfClass("SpawnLocation", true)
	if spawnLocation then
		return spawnLocation.CFrame + Vector3.new(0, 5, 0)
	end
	return CFrame.new(0, 100, 0)
end

safetyFloor.Touched:Connect(function(hit)
	local character = hit.Parent
	if not character then return end
	local player = players:GetPlayerFromCharacter(character)
	if player then
		character:PivotTo(findSpawnPosition())
		local root = character:FindFirstChild("HumanoidRootPart")
		if root then
			root.AssemblyLinearVelocity = Vector3.zero
		end
	end
end)

-- Чтобы детали не исчезали раньше времени, если стенам что-то упало ниже
workspace.FallenPartsDestroyHeight = FLOOR_Y - 100

print("MapBounds: вертикальные барьеры по краям карты активны")
