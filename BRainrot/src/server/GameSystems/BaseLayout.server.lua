local Workspace = game:GetService("Workspace")

local BASE_COUNT = 8
local BASE_SPACING = 45
local START_X = -157
local BASE_Y = 1
local BASE_Z = 0

local BASE_WIDTH = 40
local BASE_LENGTH = 44

-- Colors (vibrant, saturated to match reference)
local COLOR_GRASS = Color3.fromRGB(0, 200, 0)
local COLOR_WALL = Color3.fromRGB(204, 132, 112)
local COLOR_WALL_DARK = Color3.fromRGB(180, 110, 92)
local COLOR_WALL_ACCENT = Color3.fromRGB(25, 80, 180)
local COLOR_WALL_ORANGE = Color3.fromRGB(230, 140, 60)
local COLOR_GREEN_TRIM = Color3.fromRGB(0, 180, 40)

-- Section colors for the strip (8 distinct colors)
local SECTION_COLORS = {
	Color3.fromRGB(0, 200, 0),      -- Green
	Color3.fromRGB(255, 200, 0),    -- Yellow
	Color3.fromRGB(255, 100, 0),    -- Orange
	Color3.fromRGB(255, 50, 50),    -- Red
	Color3.fromRGB(200, 0, 200),    -- Magenta
	Color3.fromRGB(100, 50, 200),   -- Purple
	Color3.fromRGB(0, 150, 255),    -- Blue
	Color3.fromRGB(0, 200, 200),    -- Cyan
}

-- Strip configuration
local SECTION_LENGTH = 250
local SAFE_ZONE_LENGTH = 15
local SECTION_COUNT = 8

local function createSurroundings(parent)
	local mapModel = Instance.new("Model")
	mapModel.Name = "Surroundings"
	mapModel.Parent = parent

	local function makePart(name, size, position, color)
		local part = Instance.new("Part")
		part.Name = name
		part.Size = size
		part.Position = position
		part.Anchored = true
		part.Color = color
		part.Material = Enum.Material.Plastic
		part.TopSurface = Enum.SurfaceType.Studs
		part.BottomSurface = Enum.SurfaceType.Inlet
		part.Parent = mapModel
		return part
	end

	local function makeWall(name, size, position, color)
		local part = Instance.new("Part")
		part.Name = name
		part.Size = size
		part.Position = position
		part.Anchored = true
		part.Color = color
		part.Material = Enum.Material.Plastic
		part.TopSurface = Enum.SurfaceType.Studs
		part.BottomSurface = Enum.SurfaceType.Studs
		part.FrontSurface = Enum.SurfaceType.Studs
		part.BackSurface = Enum.SurfaceType.Studs
		part.LeftSurface = Enum.SurfaceType.Studs
		part.RightSurface = Enum.SurfaceType.Studs
		part.Parent = mapModel
		return part
	end

	-- Calculate bounds for base area (wide)
	local firstX = START_X - BASE_WIDTH / 2
	local lastX = START_X + (BASE_COUNT - 1) * BASE_SPACING + BASE_WIDTH / 2
	local baseMinX = firstX - 20
	local baseMaxX = lastX + 20
	local centerX = (baseMinX + baseMaxX) / 2
	local baseWidth = baseMaxX - baseMinX

	-- Strip corridor (wider now - 260 studs)
	local stripWidth = 260
	local stripMinX = centerX - stripWidth / 2
	local stripMaxX = centerX + stripWidth / 2

	local backZ = -35
	local frontZ = 110  -- where base area ends and strip begins

	local baseDepth = frontZ - backZ
	local baseCenterZ = (frontZ + backZ) / 2

	local wallHeight = 52  -- strip wall height
	local baseWallHeight = 70  -- taller for base area and front walls
	local wallThickness = 14

	-- Calculate strip dimensions
	local stripTotalLength = SECTION_COUNT * SECTION_LENGTH + (SECTION_COUNT - 1) * SAFE_ZONE_LENGTH
	local stripStartZ = frontZ
	local stripEndZ = frontZ + stripTotalLength
	local stripCenterZ = (stripStartZ + stripEndZ) / 2

	-- ========== BASE AREA ==========
	-- Green floor
	makePart("GreenFloor", Vector3.new(baseWidth, 1, baseDepth), Vector3.new(centerX, 0.5, baseCenterZ), COLOR_GRASS)

	-- Back wall (taller)
	makeWall("BackWall", Vector3.new(baseWidth + wallThickness * 2, baseWallHeight, wallThickness), Vector3.new(centerX, baseWallHeight / 2, backZ - wallThickness / 2), COLOR_WALL)
	makeWall("BackTopTrim", Vector3.new(baseWidth + wallThickness * 2, 3, wallThickness + 2), Vector3.new(centerX, baseWallHeight + 1.5, backZ - wallThickness / 2), COLOR_GREEN_TRIM)

	-- Base area side walls (taller, extended to connect with front walls)
	local baseSideWallDepth = baseDepth + wallThickness  -- extend to overlap with front wall
	local baseSideWallCenterZ = backZ + baseSideWallDepth / 2
	makeWall("BaseLeftWall", Vector3.new(wallThickness, baseWallHeight, baseSideWallDepth), Vector3.new(baseMinX - wallThickness / 2, baseWallHeight / 2, baseSideWallCenterZ), COLOR_WALL_ORANGE)
	makeWall("BaseRightWall", Vector3.new(wallThickness, baseWallHeight, baseSideWallDepth), Vector3.new(baseMaxX + wallThickness / 2, baseWallHeight / 2, baseSideWallCenterZ), COLOR_WALL_DARK)
	makeWall("BaseLeftTrim", Vector3.new(wallThickness + 2, 3, baseSideWallDepth), Vector3.new(baseMinX - wallThickness / 2, baseWallHeight + 1.5, baseSideWallCenterZ), COLOR_GREEN_TRIM)
	makeWall("BaseRightTrim", Vector3.new(wallThickness + 2, 3, baseSideWallDepth), Vector3.new(baseMaxX + wallThickness / 2, baseWallHeight + 1.5, baseSideWallCenterZ), COLOR_GREEN_TRIM)

	-- ========== TRANSITION WALLS (straight, connecting base to strip) ==========
	-- Front walls that go inward from base side walls to strip side walls (taller)
	local frontWallLeftWidth = stripMinX - baseMinX + wallThickness  -- overlap with strip wall
	local frontWallRightWidth = baseMaxX - stripMaxX + wallThickness

	-- Left front wall (connects base left wall to strip left wall)
	makeWall("FrontWallLeft", Vector3.new(frontWallLeftWidth, baseWallHeight, wallThickness), Vector3.new(baseMinX + frontWallLeftWidth / 2 - wallThickness / 2, baseWallHeight / 2, frontZ + wallThickness / 2), COLOR_WALL)
	makeWall("FrontWallLeftTrim", Vector3.new(frontWallLeftWidth, 3, wallThickness + 2), Vector3.new(baseMinX + frontWallLeftWidth / 2 - wallThickness / 2, baseWallHeight + 1.5, frontZ + wallThickness / 2), COLOR_GREEN_TRIM)

	-- Right front wall (connects base right wall to strip right wall)
	makeWall("FrontWallRight", Vector3.new(frontWallRightWidth, baseWallHeight, wallThickness), Vector3.new(baseMaxX - frontWallRightWidth / 2 + wallThickness / 2, baseWallHeight / 2, frontZ + wallThickness / 2), COLOR_WALL)
	makeWall("FrontWallRightTrim", Vector3.new(frontWallRightWidth, 3, wallThickness + 2), Vector3.new(baseMaxX - frontWallRightWidth / 2 + wallThickness / 2, baseWallHeight + 1.5, frontZ + wallThickness / 2), COLOR_GREEN_TRIM)

	-- ========== STRIP CORRIDOR ==========
	-- Strip side walls (connect properly to front walls)
	local stripWallStartZ = frontZ + wallThickness  -- start after front wall
	local stripWallLength = stripTotalLength - wallThickness
	local stripWallCenterZ = stripWallStartZ + stripWallLength / 2

	makeWall("StripLeftWall", Vector3.new(wallThickness, wallHeight, stripWallLength), Vector3.new(stripMinX - wallThickness / 2, wallHeight / 2, stripWallCenterZ), COLOR_WALL_ORANGE)
	makeWall("StripRightWall", Vector3.new(wallThickness, wallHeight, stripWallLength), Vector3.new(stripMaxX + wallThickness / 2, wallHeight / 2, stripWallCenterZ), COLOR_WALL_DARK)
	makeWall("StripLeftTrim", Vector3.new(wallThickness + 2, 3, stripWallLength), Vector3.new(stripMinX - wallThickness / 2, wallHeight + 1.5, stripWallCenterZ), COLOR_GREEN_TRIM)
	makeWall("StripRightTrim", Vector3.new(wallThickness + 2, 3, stripWallLength), Vector3.new(stripMaxX + wallThickness / 2, wallHeight + 1.5, stripWallCenterZ), COLOR_GREEN_TRIM)

	-- End wall
	makeWall("EndWall", Vector3.new(stripWidth + wallThickness * 2, wallHeight, wallThickness), Vector3.new(centerX, wallHeight / 2, stripEndZ + wallThickness / 2), COLOR_WALL)
	makeWall("EndTopTrim", Vector3.new(stripWidth + wallThickness * 2, 3, wallThickness + 2), Vector3.new(centerX, wallHeight + 1.5, stripEndZ + wallThickness / 2), COLOR_GREEN_TRIM)

	-- ========== CREATE 8 SECTIONS ==========
	-- Check if floors already exist (from Rojo model sync)
	local zonesFolder = workspace:FindFirstChild("Zones")
	local stripFloorsExist = zonesFolder and zonesFolder:FindFirstChild("StripFloors")
	
	local currentZ = stripStartZ

	for i = 1, SECTION_COUNT do
		local sectionColor = SECTION_COLORS[i]
		local sectionCenterZ = currentZ + SECTION_LENGTH / 2

		-- Section floor and markers (skip if already exists from Rojo)
		if not stripFloorsExist then
			makePart(
				"Section" .. i .. "_Floor",
				Vector3.new(stripWidth, 1, SECTION_LENGTH),
				Vector3.new(centerX, 0.5, sectionCenterZ),
				sectionColor
			)

			-- Section number marker
			local markerPart = makePart(
				"Section" .. i .. "_Marker",
				Vector3.new(20, 0.5, 20),
				Vector3.new(centerX, 1.25, sectionCenterZ),
				Color3.fromRGB(255, 255, 255)
			)
			markerPart.Material = Enum.Material.Neon
			markerPart.Transparency = 0.3
		end

		currentZ = currentZ + SECTION_LENGTH

		-- Safe zone trench between sections (skip if Rojo floors exist)
		if i < SECTION_COUNT and not stripFloorsExist then
			local trenchCenterZ = currentZ + SAFE_ZONE_LENGTH / 2
			local trenchDepth = 6

			local trenchFloor = makePart(
				"SafeZone" .. i .. "_Floor",
				Vector3.new(stripWidth, 1, SAFE_ZONE_LENGTH),
				Vector3.new(centerX, 0.5 - trenchDepth, trenchCenterZ),
				Color3.fromRGB(80, 80, 80)
			)
			trenchFloor.Material = Enum.Material.Concrete

			local trenchWallColor = Color3.fromRGB(60, 60, 60)
			makeWall(
				"SafeZone" .. i .. "_WallBack",
				Vector3.new(stripWidth, trenchDepth, 1),
				Vector3.new(centerX, 0.5 - trenchDepth / 2, currentZ + 0.5),
				trenchWallColor
			)
			makeWall(
				"SafeZone" .. i .. "_WallFront",
				Vector3.new(stripWidth, trenchDepth, 1),
				Vector3.new(centerX, 0.5 - trenchDepth / 2, currentZ + SAFE_ZONE_LENGTH - 0.5),
				trenchWallColor
			)

			currentZ = currentZ + SAFE_ZONE_LENGTH
		elseif i < SECTION_COUNT then
			-- Still need to advance currentZ even when skipping creation
			currentZ = currentZ + SAFE_ZONE_LENGTH
		end
	end

	return mapModel
end

local function createBase(origin, parent, baseName)
	origin = origin or Vector3.new(0, 0, 0)

	local baseFolder = Instance.new("Model")
	baseFolder.Name = baseName or "PlayerBase"
	baseFolder.Parent = parent

	local function makePart(name, size, cframe, color, material, transparency)
		local part = Instance.new("Part")
		part.Name = name
		part.Size = size
		part.CFrame = cframe
		part.Anchored = true
		part.Color = color
		part.Material = material or Enum.Material.SmoothPlastic
		part.Transparency = transparency or 0
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Parent = baseFolder
		return part
	end

	local function makeStudPart(name, size, cframe, color, material, transparency)
		local part = Instance.new("Part")
		part.Name = name
		part.Size = size
		part.CFrame = cframe
		part.Anchored = true
		part.Color = color
		part.Material = material or Enum.Material.SmoothPlastic
		part.Transparency = transparency or 0
		part.TopSurface = Enum.SurfaceType.Studs
		part.BottomSurface = Enum.SurfaceType.Inlet
		part.FrontSurface = Enum.SurfaceType.Studs
		part.BackSurface = Enum.SurfaceType.Studs
		part.LeftSurface = Enum.SurfaceType.Studs
		part.RightSurface = Enum.SurfaceType.Studs
		part.Parent = baseFolder
		return part
	end

	local function makeCylinder(name, diameter, height, cframe, color, material, transparency)
		local part = Instance.new("Part")
		part.Name = name
		part.Shape = Enum.PartType.Cylinder
		part.Size = Vector3.new(height, diameter, diameter)
		part.CFrame = cframe * CFrame.Angles(0, 0, math.rad(90))
		part.Anchored = true
		part.Color = color
		part.Material = material or Enum.Material.SmoothPlastic
		part.Transparency = transparency or 0
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Parent = baseFolder
		return part
	end

	local colorBase = Color3.fromRGB(178, 102, 255)
	local colorPath = Color3.fromRGB(160, 160, 170)
	local colorGreen = Color3.fromRGB(0, 200, 50)
	local colorCyanOuter = Color3.fromRGB(0, 190, 220)
	local colorCyanInner = Color3.fromRGB(100, 230, 255)
	local colorGlow = Color3.fromRGB(200, 200, 255)

	local baseWidth = BASE_WIDTH
	local baseLength = BASE_LENGTH
	local baseHeight = 2.4

	makeStudPart(
		"Platform",
		Vector3.new(baseWidth, baseHeight, baseLength),
		CFrame.new(origin + Vector3.new(0, -baseHeight / 2 + 0.05, 0)),
		colorBase,
		Enum.Material.Plastic
	)

	local pathWidth = 7
	makeStudPart(
		"CentrePath",
		Vector3.new(pathWidth, 0.25, baseLength),
		CFrame.new(origin + Vector3.new(0, 0.12, 0)),
		colorPath,
		Enum.Material.SmoothPlastic
	)

	makePart(
		"PathGlow",
		Vector3.new(pathWidth + 1, 0.1, baseLength),
		CFrame.new(origin + Vector3.new(0, 0.3, 0)),
		colorGlow,
		Enum.Material.Neon,
		0.78
	)

	local greenPlateWidth = 5
	local greenPlateLength = 6.5
	local greenPlateHeight = 0.35

	local greenXOffsets = { -(pathWidth / 2 + greenPlateWidth / 2 + 1.5), (pathWidth / 2 + greenPlateWidth / 2 + 1.5) }
	local laneZOffsets = { -18, -9, 0, 9, 18 }

	for _, xOffset in ipairs(greenXOffsets) do
		for _, zOffset in ipairs(laneZOffsets) do
			local greenPlate = Instance.new("Part")
			greenPlate.Name = "GreenPlate"
			greenPlate.Size = Vector3.new(greenPlateWidth, greenPlateHeight, greenPlateLength)
			greenPlate.CFrame = CFrame.new(origin + Vector3.new(xOffset, greenPlateHeight / 2 + 0.02, zOffset))
			greenPlate.Anchored = true
			greenPlate.Color = colorGreen
			greenPlate.Material = Enum.Material.Neon
			greenPlate.Transparency = 0
			greenPlate.TopSurface = Enum.SurfaceType.Studs
			greenPlate.BottomSurface = Enum.SurfaceType.Smooth
			greenPlate.Parent = baseFolder

			local halo = Instance.new("Part")
			halo.Name = "GreenHalo"
			halo.Size = Vector3.new(greenPlateWidth + 1.5, 0.05, greenPlateLength + 1.5)
			halo.CFrame = CFrame.new(origin + Vector3.new(xOffset, 0.03, zOffset))
			halo.Anchored = true
			halo.Color = Color3.fromRGB(80, 255, 100)
			halo.Material = Enum.Material.Neon
			halo.Transparency = 0.6
			halo.TopSurface = Enum.SurfaceType.Smooth
			halo.BottomSurface = Enum.SurfaceType.Smooth
			halo.CanCollide = false
			halo.Parent = baseFolder
		end
	end

	local outerDiameter = 8.0
	local innerDiameter = 6.2
	local outerHeight = 0.5
	local innerHeight = 0.4

	local discXOffsets = { -(baseWidth / 2 - outerDiameter / 2 - 0.5), (baseWidth / 2 - outerDiameter / 2 - 0.5) }

	for _, xOffset in ipairs(discXOffsets) do
		for _, zOffset in ipairs(laneZOffsets) do
			local outerCf = CFrame.new(origin + Vector3.new(xOffset, outerHeight / 2 + 0.02, zOffset))
			makeCylinder("BrainrotRing", outerDiameter, outerHeight, outerCf, colorCyanOuter, Enum.Material.SmoothPlastic, 0)

			local innerCf = CFrame.new(origin + Vector3.new(xOffset, innerHeight / 2 + outerHeight + 0.02, zOffset))
			makeCylinder("BrainrotFill", innerDiameter, innerHeight, innerCf, colorCyanInner, Enum.Material.Neon, 0.1)
		end
	end

	local trimHeight = baseHeight + 0.1
	local trimThickness = 0.6
	local trimColor = Color3.fromRGB(150, 80, 220)

	for _, zSign in ipairs({ -1, 1 }) do
		makePart(
			"Trim_FB",
			Vector3.new(baseWidth + trimThickness * 2, trimHeight, trimThickness),
			CFrame.new(origin + Vector3.new(0, -baseHeight / 2, zSign * (baseLength / 2 + trimThickness / 2))),
			trimColor,
			Enum.Material.SmoothPlastic
		)
	end

	for _, xSign in ipairs({ -1, 1 }) do
		makePart(
			"Trim_LR",
			Vector3.new(trimThickness, trimHeight, baseLength),
			CFrame.new(origin + Vector3.new(xSign * (baseWidth / 2 + trimThickness / 2), -baseHeight / 2, 0)),
			trimColor,
			Enum.Material.SmoothPlastic
		)
	end

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Enabled = false
	spawn.Size = Vector3.new(6, 1, 6)
	spawn.Position = origin + Vector3.new(0, 0.6, -14)
	spawn.Transparency = 1
	spawn.Parent = baseFolder

	local slotsFolder = Instance.new("Folder")
	slotsFolder.Name = "Slots"
	slotsFolder.Parent = baseFolder

	-- Parcel slots on the cyan rings (same positions as BrainrotSlots)
	local slotPositions = {
		{x = -15.5, z = -18},
		{x = -15.5, z = -9},
		{x = -15.5, z = 0},
		{x = -15.5, z = 9},
		{x = -15.5, z = 18},
		{x = 15.5, z = -18},
		{x = 15.5, z = -9},
		{x = 15.5, z = 0},
		{x = 15.5, z = 9},
		{x = 15.5, z = 18},
	}
	local slotY = 1.5

	for i = 1, 10 do
		local slotPart = Instance.new("Part")
		slotPart.Name = "Slot" .. i
		slotPart.Size = Vector3.new(4, 0.5, 4)
		slotPart.Position = origin + Vector3.new(slotPositions[i].x, slotY, slotPositions[i].z)
		slotPart.Anchored = true
		slotPart.CanCollide = false
		slotPart.Transparency = 1
		slotPart.Parent = slotsFolder
	end
	
	-- Create BrainrotSlots folder for brainrot display positions (on the cyan rings)
	local brainrotSlotsFolder = Instance.new("Folder")
	brainrotSlotsFolder.Name = "BrainrotSlots"
	brainrotSlotsFolder.Parent = baseFolder
	
	-- Brainrot slots are on the outer cyan rings
	-- X positions: outer edges of the base (same as BrainrotRing)
	-- Z positions: -18, -9, 0, 9, 18 (5 per side = 10 total)
	local brainrotXOffsets = { -(baseWidth / 2 - outerDiameter / 2 - 0.5), (baseWidth / 2 - outerDiameter / 2 - 0.5) }
	local brainrotSlotIndex = 1
	
	for sideIndex, xOffset in ipairs(brainrotXOffsets) do
		for _, zOffset in ipairs(laneZOffsets) do
			local brainrotSlot = Instance.new("Part")
			brainrotSlot.Name = "BrainrotSlot" .. brainrotSlotIndex
			brainrotSlot.Size = Vector3.new(outerDiameter, 0.5, outerDiameter)
			brainrotSlot.Position = origin + Vector3.new(xOffset, outerHeight + 0.5, zOffset)
			brainrotSlot.Anchored = true
			brainrotSlot.CanCollide = false
			brainrotSlot.Transparency = 1
			brainrotSlot.Parent = brainrotSlotsFolder
			brainrotSlotIndex = brainrotSlotIndex + 1
		end
	end

	return baseFolder
end

local basesFolder = Workspace:FindFirstChild("Bases")
if not basesFolder then
	basesFolder = Instance.new("Folder")
	basesFolder.Name = "Bases"
	basesFolder.Parent = Workspace
end

local mapFolder = Workspace:FindFirstChild("Map")
if not mapFolder then
	mapFolder = Instance.new("Folder")
	mapFolder.Name = "Map"
	mapFolder.Parent = Workspace
end

-- Remove static studio preview (synced by Rojo) so we don't double-up
local studioPreview = Workspace:FindFirstChild("MapSurroundings")
if studioPreview then
	studioPreview:Destroy()
end

for _, child in ipairs(basesFolder:GetChildren()) do
	child:Destroy()
end

for _, child in ipairs(mapFolder:GetChildren()) do
	child:Destroy()
end

-- Create surrounding walls and floor
createSurroundings(mapFolder)

-- Create bases
for index = 1, BASE_COUNT do
	local x = START_X + (index - 1) * BASE_SPACING
	local origin = Vector3.new(x, BASE_Y, BASE_Z)
	createBase(origin, basesFolder, string.format("Base%02d", index))
end

-- Create default spawn for new players (before base assignment)
local defaultSpawn = Instance.new("SpawnLocation")
defaultSpawn.Name = "DefaultSpawn"
defaultSpawn.Anchored = true
defaultSpawn.Neutral = true
defaultSpawn.Enabled = true
defaultSpawn.Size = Vector3.new(8, 1, 8)
defaultSpawn.Position = Vector3.new(0, 1, 50)
defaultSpawn.Transparency = 1
defaultSpawn.Parent = mapFolder