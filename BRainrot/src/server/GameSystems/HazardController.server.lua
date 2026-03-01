local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- Wait for modules
local sharedFolder = ReplicatedStorage:WaitForChild("Shared")
local eventsFolder = sharedFolder:WaitForChild("Events")
local configsFolder = sharedFolder:WaitForChild("Configs")

local HazardConfig = require(configsFolder:WaitForChild("HazardConfig"))
local HazardEvent = require(eventsFolder:WaitForChild("HazardEvent"))

-- Hazard modules
local hazardsFolder = script.Parent:WaitForChild("Hazards")
local WindHazard = require(hazardsFolder:WaitForChild("WindHazard"))
local IceHazard = require(hazardsFolder:WaitForChild("IceHazard"))
local FallingObjectsHazard = require(hazardsFolder:WaitForChild("FallingObjectsHazard"))
local ExplosiveBarrelsHazard = require(hazardsFolder:WaitForChild("ExplosiveBarrelsHazard"))
local TornadoHazard = require(hazardsFolder:WaitForChild("TornadoHazard"))
local EarthquakeHazard = require(hazardsFolder:WaitForChild("EarthquakeHazard"))
local ChaosHazard = require(hazardsFolder:WaitForChild("ChaosHazard"))

local hazardModules = {
	Wind = WindHazard,
	Ice = IceHazard,
	FallingObjects = FallingObjectsHazard,
	ExplosiveBarrels = ExplosiveBarrelsHazard,
	Tornado = TornadoHazard,
	Earthquake = EarthquakeHazard,
	Chaos = ChaosHazard,
	ExtremeChaos = ChaosHazard,
}

-- Get PlayerManagerModule for player data
local serverFolder = script.Parent.Parent
local playersFolder = serverFolder:WaitForChild("Players")
local PlayerManagerModule = require(playersFolder:WaitForChild("PlayerManagerModule"))

-- Player section tracking
local playerSections = {}
local sectionParts = {}

print("[HazardController] Initializing...")

-- Find or create HazardSections folder
local function setupSections()
	-- Check multiple possible locations for HazardSections
	local sectionsFolder = nil
	
	-- Check workspace.Zones.HazardSections (Rojo sync path)
	local zonesFolder = workspace:FindFirstChild("Zones")
	if zonesFolder then
		sectionsFolder = zonesFolder:FindFirstChild("HazardSections")
	end
	
	-- Fallback to workspace.HazardSections
	if not sectionsFolder then
		sectionsFolder = workspace:FindFirstChild("HazardSections")
	end
	
	if sectionsFolder then
		-- Load existing section parts
		print("[HazardController] Found HazardSections folder, loading sections...")
		for _, child in ipairs(sectionsFolder:GetChildren()) do
			if child:IsA("BasePart") then
				sectionParts[child.Name] = child
				print("[HazardController] Loaded section:", child.Name, "at", child.Position)
			end
		end
	else
		-- Create sections folder and default parts
		print("[HazardController] Creating HazardSections folder with defaults...")
		sectionsFolder = Instance.new("Folder")
		sectionsFolder.Name = "HazardSections"
		sectionsFolder.Parent = workspace
		
		-- Section colors matching strip floor colors from BaseLayout
		local sectionColors = {
			Section1 = Color3.fromRGB(0, 200, 0),      -- Wind - Green
			Section2 = Color3.fromRGB(255, 200, 0),    -- Ice - Yellow
			Section3 = Color3.fromRGB(255, 100, 0),    -- Falling Objects - Orange
			Section4 = Color3.fromRGB(255, 50, 50),    -- Explosive Barrels - Red
			Section5 = Color3.fromRGB(200, 0, 200),    -- Tornado - Magenta
			Section6 = Color3.fromRGB(100, 50, 200),   -- Earthquake - Purple
			Section7 = Color3.fromRGB(0, 150, 255),    -- Chaos - Blue
			Section8 = Color3.fromRGB(0, 200, 200),    -- Extreme Chaos - Cyan
		}
		
		-- Section Z positions matching BaseLayout strip sections
		-- Strip starts at Z=110, each section is 250 studs with 15 stud safe zones
		local sectionZPositions = {235, 500, 765, 1030, 1295, 1560, 1825, 2090}
		
		for i = 1, 8 do
			local sectionName = "Section" .. i
			
			local part = Instance.new("Part")
			part.Name = sectionName
			part.Size = Vector3.new(260, 50, 250)
			part.Position = Vector3.new(0.5, 25, sectionZPositions[i])
			part.Anchored = true
			part.CanCollide = false
			part.Transparency = 1  -- Invisible detection zones
			part.Material = Enum.Material.ForceField
			part.Color = sectionColors[sectionName]
			part.Parent = sectionsFolder
			
			sectionParts[sectionName] = part
		end
	end
	
	return sectionsFolder
end

-- Get player's current parcel traits
local function getPlayerTraits(player)
	local allPlayerData = PlayerManagerModule.GetPlayerDataTable()
	local data = allPlayerData[player]
	
	if data and data.CarryingParcel and data.CarryingParcel.traits then
		return data.CarryingParcel.traits
	end
	
	return {}
end

-- Get player's gear stats
local function getPlayerGearStats(player)
	local allPlayerData = PlayerManagerModule.GetPlayerDataTable()
	local data = allPlayerData[player]
	
	if data and data.GearStats then
		return data.GearStats
	end
	
	return {
		speedBonus = 0,
		carryBonus = 0,
		heavyResistance = 0,
		hazardResistance = 0,
		traitResistance = {},
	}
end

-- Check if point is inside a part
local function isPointInPart(point, part)
	local relativePoint = part.CFrame:PointToObjectSpace(point)
	local halfSize = part.Size / 2
	
	return math.abs(relativePoint.X) <= halfSize.X
		and math.abs(relativePoint.Y) <= halfSize.Y
		and math.abs(relativePoint.Z) <= halfSize.Z
end

-- Find which section a player is in
local function getPlayerSection(player)
	local character = player.Character
	if not character then return nil end
	
	local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then return nil end
	
	local position = humanoidRootPart.Position
	
	for sectionName, part in pairs(sectionParts) do
		if isPointInPart(position, part) then
			return sectionName
		end
	end
	
	return nil
end

-- Start hazard for a player in a section
local function startHazard(player, sectionName)
	local sectionConfig = HazardConfig.GetSectionConfig(sectionName)
	if not sectionConfig then return end
	
	local hazardType = sectionConfig.hazardType
	local difficulty = sectionConfig.difficulty
	local displayName = sectionConfig.displayName
	
	local hazardModule = hazardModules[hazardType]
	if not hazardModule then
		warn("[HazardController] Unknown hazard type:", hazardType)
		return
	end
	
	local traits = getPlayerTraits(player)
	local gearStats = getPlayerGearStats(player)
	
	-- Start the hazard
	if hazardType == "ExtremeChaos" then
		hazardModule.StartExtreme(player, difficulty, traits, gearStats)
	else
		hazardModule.Start(player, difficulty, traits, gearStats)
	end
	
	-- Notify client
	HazardEvent.FireClient(HazardEvent.EventNames.EnteredSection, player, sectionName, displayName, hazardType)
	
	print("[HazardController]", player.Name, "entered", sectionName, "-", displayName)
end

-- Stop all hazards for a player
local function stopAllHazards(player)
	for hazardType, module in pairs(hazardModules) do
		if module.Stop then
			module.Stop(player)
		end
	end
end

-- Process section change for a player
local function processSectionChange(player, newSection)
	local currentSection = playerSections[player]
	
	if currentSection == newSection then
		return
	end
	
	-- Stop current hazard
	if currentSection then
		local currentConfig = HazardConfig.GetSectionConfig(currentSection)
		if currentConfig then
			local module = hazardModules[currentConfig.hazardType]
			if module and module.Stop then
				module.Stop(player)
			end
		end
		
		HazardEvent.FireClient(HazardEvent.EventNames.LeftSection, player, currentSection)
	end
	
	-- Update tracking
	playerSections[player] = newSection
	
	-- Start new hazard
	if newSection then
		startHazard(player, newSection)
	end
end

-- Initialize sections
local sectionsFolder = setupSections()

-- Section detection loop
RunService.Heartbeat:Connect(function()
	for _, player in ipairs(Players:GetPlayers()) do
		local newSection = getPlayerSection(player)
		processSectionChange(player, newSection)
	end
end)

-- Player cleanup
Players.PlayerRemoving:Connect(function(player)
	stopAllHazards(player)
	playerSections[player] = nil
end)

-- Character cleanup
Players.PlayerAdded:Connect(function(player)
	player.CharacterRemoving:Connect(function()
		stopAllHazards(player)
		playerSections[player] = nil
	end)
end)

-- Handle existing players
for _, player in ipairs(Players:GetPlayers()) do
	player.CharacterRemoving:Connect(function()
		stopAllHazards(player)
		playerSections[player] = nil
	end)
end

-- Count sections
local sectionCount = 0
for _ in pairs(sectionParts) do
	sectionCount = sectionCount + 1
end

print("[HazardController] Ready! Sections loaded:", sectionCount)
