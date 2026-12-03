local players = game:GetService("Players")
local runService = game:GetService("RunService")
local repStorage = game:GetService("ReplicatedStorage")

local heliEvent = repStorage:FindFirstChild("HeliAltitudeEvent") or Instance.new("RemoteEvent")
heliEvent.Name = "HeliAltitudeEvent"
heliEvent.Parent = repStorage

local activeHelis = {}
local playerLift = {}

heliEvent.OnServerEvent:Connect(function(player, dir)
	if dir == 1 or dir == -1 or dir == 0 then
		playerLift[player] = dir
	end
end)

local function makePart(parent, name, size, cf, color, mat, trans)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic
	p.Transparency = trans or 0
	p.CanCollide = (p.Transparency < 1)
	p.Anchored = false
	p.Parent = parent
	return p
end

local function buildHelicopter(owner, spawnCF)
	local heli = Instance.new("Model")
	heli.Name = "Heli_" .. owner.Name

	local body = makePart(heli, "Body", Vector3.new(6, 4.5, 11), spawnCF, Color3.fromRGB(35, 42, 60), Enum.Material.SmoothPlastic)
	makePart(heli, "Stripe", Vector3.new(6.1, 0.7, 11.1), spawnCF * CFrame.new(0, -0.5, 0), Color3.fromRGB(235, 185, 45), Enum.Material.Metal)
	makePart(heli, "Cockpit", Vector3.new(5.6, 3.8, 4.5), spawnCF * CFrame.new(0, 0.2, -6.5), Color3.fromRGB(130, 210, 245), Enum.Material.Glass, 0.35)

	makePart(heli, "TailBoom", Vector3.new(1.6, 1.8, 11), spawnCF * CFrame.new(0, 0.8, 10.5), Color3.fromRGB(35, 42, 60), Enum.Material.SmoothPlastic)
	makePart(heli, "TailFin", Vector3.new(0.5, 4, 2.5), spawnCF * CFrame.new(0, 2.2, 15.5), Color3.fromRGB(235, 185, 45), Enum.Material.Metal)

	for side = -1, 1, 2 do
		makePart(heli, "Skid_" .. side, Vector3.new(0.5, 0.5, 11), spawnCF * CFrame.new(side * 2.8, -3.2, -1), Color3.fromRGB(50, 55, 65), Enum.Material.Metal)
		makePart(heli, "StrutF_" .. side, Vector3.new(0.4, 1.5, 0.4), spawnCF * CFrame.new(side * 2.5, -2.5, -3.5), Color3.fromRGB(50, 55, 65), Enum.Material.Metal)
		makePart(heli, "StrutB_" .. side, Vector3.new(0.4, 1.5, 0.4), spawnCF * CFrame.new(side * 2.5, -2.5, 2), Color3.fromRGB(50, 55, 65), Enum.Material.Metal)
	end

	local seat = Instance.new("VehicleSeat")
	seat.Name = "PilotSeat"
	seat.Size = Vector3.new(2, 1, 2)
	seat.CFrame = spawnCF * CFrame.new(-1.3, -1, -5.2)
	seat.Color = Color3.fromRGB(45, 45, 50)
	seat.HeadsUpDisplay = false
	seat.Anchored = false
	seat.Parent = heli

	local passSeat = Instance.new("Seat")
	passSeat.Name = "PassengerSeat"
	passSeat.Size = Vector3.new(2, 1, 2)
	passSeat.CFrame = spawnCF * CFrame.new(1.3, -1, -5.2)
	passSeat.Color = Color3.fromRGB(55, 125, 200)
	passSeat.Anchored = false
	passSeat.Parent = heli

	makePart(heli, "RotorMast", Vector3.new(0.8, 1.8, 0.8), spawnCF * CFrame.new(0, 3, -0.5), Color3.fromRGB(60, 65, 75), Enum.Material.Metal)
	local blade1 = makePart(heli, "Blade1", Vector3.new(22, 0.2, 1.1), spawnCF * CFrame.new(0, 3.8, -0.5), Color3.fromRGB(25, 28, 35), Enum.Material.Metal)
	local blade2 = makePart(heli, "Blade2", Vector3.new(1.1, 0.2, 22), spawnCF * CFrame.new(0, 3.8, -0.5), Color3.fromRGB(25, 28, 35), Enum.Material.Metal)
	blade1.CanCollide = false
	blade2.CanCollide = false
	for _, p in ipairs(heli:GetChildren()) do
		if p:IsA("BasePart") and p ~= body then
			p.Massless = true
			if p.Name ~= "Blade1" and p.Name ~= "Blade2" then
				local w = Instance.new("WeldConstraint")
				w.Part0 = body
				w.Part1 = p
				w.Parent = body
			end
		end
	end

	local bladeWeld = Instance.new("WeldConstraint")
	bladeWeld.Part0 = blade1
	bladeWeld.Part1 = blade2
	bladeWeld.Parent = blade1

	local rotorMotor = Instance.new("Motor6D")
	rotorMotor.Part0 = body
	rotorMotor.Part1 = blade1
	rotorMotor.C0 = CFrame.new(0, 3.8, -0.5)
	rotorMotor.Parent = body

	local bv = Instance.new("BodyVelocity")
	bv.MaxForce = Vector3.new(250000, 250000, 250000)
	bv.Velocity = Vector3.zero
	bv.Parent = body

	local bg = Instance.new("BodyGyro")
	bg.MaxTorque = Vector3.new(500000, 500000, 500000)
	bg.P = 4000
	bg.CFrame = body.CFrame
	bg.Parent = body

	local yaw = math.atan2(-body.CFrame.LookVector.X, -body.CFrame.LookVector.Z)
	local rotorAngle = 0
	local rotorSpeed = 0

	local conn
	conn = runService.Heartbeat:Connect(function(dt)
		if not body.Parent then
			conn:Disconnect()
			return
		end

		local pilot = seat.Occupant and players:GetPlayerFromCharacter(seat.Occupant.Parent)
		if pilot then
			rotorSpeed = math.min(28, rotorSpeed + 18 * dt)
			local throttle = seat.ThrottleFloat
			local steer = seat.SteerFloat
			local lift = playerLift[pilot] or 0

			-- Потолок высоты: не выше 170 стадов над уровнем воды!
			if body.Position.Y > 170 and lift > 0 then
				lift = 0
			end

			yaw -= steer * 2.2 * dt
			local pitch = -throttle * math.rad(12)
			bg.CFrame = CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0)

			local flatLook = Vector3.new(body.CFrame.LookVector.X, 0, body.CFrame.LookVector.Z)
			if flatLook.Magnitude > 0.01 then flatLook = flatLook.Unit end

			local moveVel = flatLook * (throttle * 85) + Vector3.new(0, lift * 45, 0)

			-- Граница карты: если улетел дальше 950 стадов от центра — толкаем обратно к центру!
			local flatPos = Vector3.new(body.Position.X, 0, body.Position.Z)
			if flatPos.Magnitude > 950 then
				moveVel = -flatPos.Unit * 65 + Vector3.new(0, math.min(0, moveVel.Y), 0)
			end

			bv.Velocity = bv.Velocity:Lerp(moveVel, math.min(1, dt * 5))
		else
			rotorSpeed = math.max(0, rotorSpeed - 12 * dt)
			bv.Velocity = bv.Velocity:Lerp(Vector3.new(0, -4, 0), math.min(1, dt * 3))
		end

		if rotorSpeed > 0.05 then
			rotorAngle = (rotorAngle + rotorSpeed * dt) % (math.pi * 2)
			rotorMotor.C1 = CFrame.Angles(0, rotorAngle, 0)
		end
	end)

	heli.PrimaryPart = body
	return heli
end

local function spawnHeliOnPad(owner, helipad)
	if activeHelis[owner] and activeHelis[owner].Parent then
		activeHelis[owner]:Destroy()
	end
	local heli = buildHelicopter(owner, helipad.CFrame * CFrame.new(0, 4.5, 0))
	heli.Parent = workspace
	activeHelis[owner] = heli
end

task.spawn(function()
	while task.wait(2) do
		for _, p in ipairs(players:GetPlayers()) do
			local island = workspace:FindFirstChild("Island_" .. p.Name)
			local helipad = island and island:FindFirstChild("Helipad", true)
			if helipad and helipad.Transparency < 0.5 then
				if not activeHelis[p] or not activeHelis[p].Parent then
					spawnHeliOnPad(p, helipad)
				end

				if not helipad:FindFirstChild("RespawnHeliPrompt") then
					local pr = Instance.new("ProximityPrompt")
					pr.Name = "RespawnHeliPrompt"
					pr.ActionText = "Вызвать вертолёт"
					pr.ObjectText = "Вертолётная площадка"
					pr.RequiresLineOfSight = false
					pr.MaxActivationDistance = 20
					pr.Parent = helipad
					pr.Triggered:Connect(function(trigPlayer)
						if trigPlayer == p then
							spawnHeliOnPad(p, helipad)
						end
					end)
				end
			end
		end
	end
end)

players.PlayerRemoving:Connect(function(p)
	if activeHelis[p] then
		activeHelis[p]:Destroy()
		activeHelis[p] = nil
	end
	playerLift[p] = nil
end)
