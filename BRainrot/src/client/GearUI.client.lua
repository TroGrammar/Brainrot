local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Wait for modules
local sharedFolder = ReplicatedStorage:WaitForChild("Shared")
local eventsFolder = sharedFolder:WaitForChild("Events")
local configsFolder = sharedFolder:WaitForChild("Configs")

local GearEvent = require(eventsFolder:WaitForChild("GearEvent"))
local GearConfig = require(configsFolder:WaitForChild("GearConfig"))

print("[GearUI] Initializing...")

-- Local state
local equippedGear = {}
local gearStats = {}

-- Create test UI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "GearTestUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

-- Main frame
local mainFrame = Instance.new("Frame")
mainFrame.Name = "GearPanel"
mainFrame.Size = UDim2.new(0, 300, 0, 400)
mainFrame.Position = UDim2.new(0, 10, 0.5, -200)
mainFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

-- Title
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30)
title.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
title.BorderSizePixel = 0
title.Text = "GEAR TEST PANEL"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = mainFrame

-- Stats display
local statsLabel = Instance.new("TextLabel")
statsLabel.Name = "StatsLabel"
statsLabel.Size = UDim2.new(1, -10, 0, 60)
statsLabel.Position = UDim2.new(0, 5, 0, 35)
statsLabel.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
statsLabel.BorderSizePixel = 0
statsLabel.Text = "Speed: +0 | Carry: +0\nHeavy Res: 0% | Hazard Res: 0%"
statsLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
statsLabel.Font = Enum.Font.Gotham
statsLabel.TextSize = 12
statsLabel.TextWrapped = true
statsLabel.Parent = mainFrame

-- Equipped display
local equippedLabel = Instance.new("TextLabel")
equippedLabel.Name = "EquippedLabel"
equippedLabel.Size = UDim2.new(1, -10, 0, 45)
equippedLabel.Position = UDim2.new(0, 5, 0, 100)
equippedLabel.BackgroundColor3 = Color3.fromRGB(30, 50, 40)
equippedLabel.BorderSizePixel = 0
equippedLabel.Text = "Backpack: None\nShoes: None\nGloves: None"
equippedLabel.TextColor3 = Color3.fromRGB(150, 255, 150)
equippedLabel.Font = Enum.Font.Gotham
equippedLabel.TextSize = 11
equippedLabel.TextWrapped = true
equippedLabel.TextYAlignment = Enum.TextYAlignment.Top
equippedLabel.Parent = mainFrame

-- Scroll frame for gear buttons
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1, -10, 0, 230)
scrollFrame.Position = UDim2.new(0, 5, 0, 150)
scrollFrame.BackgroundTransparency = 1
scrollFrame.BorderSizePixel = 0
scrollFrame.ScrollBarThickness = 6
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
scrollFrame.Parent = mainFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 5)
listLayout.Parent = scrollFrame

-- Create gear buttons
local function createGearButton(gearName, gearData)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1, -10, 0, 35)
	button.BackgroundColor3 = Color3.fromRGB(60, 80, 100)
	button.BorderSizePixel = 0
	button.Text = string.format("[%s] %s", gearData.category, gearName)
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.Font = Enum.Font.GothamBold
	button.TextSize = 12
	button.Parent = scrollFrame
	
	-- Hover effect
	button.MouseEnter:Connect(function()
		button.BackgroundColor3 = Color3.fromRGB(80, 100, 130)
	end)
	
	button.MouseLeave:Connect(function()
		button.BackgroundColor3 = Color3.fromRGB(60, 80, 100)
	end)
	
	button.MouseButton1Click:Connect(function()
		print("[GearUI] Equipping:", gearName)
		GearEvent.FireServer(GearEvent.EventNames.EquipGear, gearName)
	end)
	
	return button
end

-- Create unequip buttons
local function createUnequipButton(category)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1, -10, 0, 25)
	button.BackgroundColor3 = Color3.fromRGB(100, 50, 50)
	button.BorderSizePixel = 0
	button.Text = "Unequip " .. category
	button.TextColor3 = Color3.fromRGB(255, 200, 200)
	button.Font = Enum.Font.Gotham
	button.TextSize = 11
	button.Parent = scrollFrame
	
	button.MouseEnter:Connect(function()
		button.BackgroundColor3 = Color3.fromRGB(130, 60, 60)
	end)
	
	button.MouseLeave:Connect(function()
		button.BackgroundColor3 = Color3.fromRGB(100, 50, 50)
	end)
	
	button.MouseButton1Click:Connect(function()
		print("[GearUI] Unequipping:", category)
		GearEvent.FireServer(GearEvent.EventNames.UnequipGear, category)
	end)
	
	return button
end

-- Add section headers and buttons
local function addSectionHeader(text)
	local header = Instance.new("TextLabel")
	header.Size = UDim2.new(1, -10, 0, 20)
	header.BackgroundTransparency = 1
	header.Text = "-- " .. text .. " --"
	header.TextColor3 = Color3.fromRGB(150, 150, 200)
	header.Font = Enum.Font.GothamBold
	header.TextSize = 11
	header.Parent = scrollFrame
end

-- Build UI for each category
for _, category in ipairs({"Backpack", "Shoes", "Gloves"}) do
	addSectionHeader(category:upper())
	
	local categoryGear = GearConfig.GetGearByCategory(category)
	for _, gearData in ipairs(categoryGear) do
		createGearButton(gearData.name, gearData)
	end
	
	createUnequipButton(category)
end

-- Update UI when gear changes
local function updateUI()
	-- Update stats display
	local speedBonus = gearStats.speedBonus or 0
	local carryBonus = gearStats.carryBonus or 0
	local heavyRes = math.floor((gearStats.heavyResistance or 0) * 100)
	local hazardRes = math.floor((gearStats.hazardResistance or 0) * 100)
	
	statsLabel.Text = string.format(
		"Speed: +%d | Carry: +%d\nHeavy Res: %d%% | Hazard Res: %d%%",
		speedBonus, carryBonus, heavyRes, hazardRes
	)
	
	-- Update equipped display
	local backpack = equippedGear.Backpack or "None"
	local shoes = equippedGear.Shoes or "None"
	local gloves = equippedGear.Gloves or "None"
	
	equippedLabel.Text = string.format(
		"Backpack: %s\nShoes: %s\nGloves: %s",
		backpack, shoes, gloves
	)
end

-- Listen for gear updates
GearEvent.Connect(GearEvent.EventNames.GearUpdate, function(data)
	print("[GearUI] Received gear update")
	equippedGear = data.equippedGear or {}
	gearStats = data.gearStats or {}
	updateUI()
end)

-- Toggle visibility with G key
local UserInputService = game:GetService("UserInputService")
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	
	if input.KeyCode == Enum.KeyCode.G then
		mainFrame.Visible = not mainFrame.Visible
	end
end)

-- Request initial gear data
task.delay(1, function()
	GearEvent.FireServer(GearEvent.EventNames.RequestGearData)
end)

print("[GearUI] Ready! Press G to toggle gear panel.")
