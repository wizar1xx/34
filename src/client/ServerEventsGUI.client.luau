local players = game:GetService("Players")
local repStorage = game:GetService("ReplicatedStorage")

local player = players.LocalPlayer
local eventRemote = repStorage:WaitForChild("ServerDynamicEvent")

local gui = Instance.new("ScreenGui")
gui.Name = "ServerEventsGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local banner = Instance.new("Frame")
banner.Size = UDim2.new(0, 520, 0, 46)
banner.Position = UDim2.new(0.5, -260, 0, 56)
banner.BackgroundColor3 = Color3.fromRGB(28, 22, 48)
banner.Visible = false
banner.Parent = gui
Instance.new("UICorner", banner).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 90, 220)
stroke.Thickness = 2
stroke.Parent = banner

local lbl = Instance.new("TextLabel")
lbl.Size = UDim2.new(1, -20, 1, 0)
lbl.Position = UDim2.new(0, 10, 0, 0)
lbl.BackgroundTransparency = 1
lbl.TextColor3 = Color3.fromRGB(255, 235, 130)
lbl.Font = Enum.Font.GothamBlack
lbl.TextSize = 14
lbl.TextScaled = true
lbl.Text = ""
lbl.Parent = banner

local activeId = 0

eventRemote.OnClientEvent:Connect(function(kind, titleText, duration)
	if kind == "Start" then
		activeId += 1
		local myId = activeId
		banner.Visible = true
		local left = tonumber(duration) or 30

		task.spawn(function()
			while left > 0 and activeId == myId do
				lbl.Text = string.format("%s  [%dс]", tostring(titleText), left)
				task.wait(1)
				left -= 1
			end
			if activeId == myId then
				banner.Visible = false
			end
		end)
	elseif kind == "End" then
		activeId += 1
		banner.Visible = false
	end
end)
