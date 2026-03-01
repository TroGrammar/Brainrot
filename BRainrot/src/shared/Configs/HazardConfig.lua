local HazardConfig = {}

-- Section definitions with hazard types and difficulties
HazardConfig.Sections = {
	Section1 = { hazardType = "Wind", difficulty = 1, displayName = "Wind Zone" },
	Section2 = { hazardType = "Ice", difficulty = 2, displayName = "Slippery Ice Zone" },
	Section3 = { hazardType = "FallingObjects", difficulty = 3, displayName = "Falling Objects Zone" },
	Section4 = { hazardType = "ExplosiveBarrels", difficulty = 4, displayName = "Explosive Barrels Zone" },
	Section5 = { hazardType = "Tornado", difficulty = 5, displayName = "Tornado Zone" },
	Section6 = { hazardType = "Earthquake", difficulty = 6, displayName = "Earthquake Zone" },
	Section7 = { hazardType = "Chaos", difficulty = 7, displayName = "Chaos Zone" },
	Section8 = { hazardType = "ExtremeChaos", difficulty = 8, displayName = "Extreme Chaos Zone" },
}

-- Base hazard settings (scaled by difficulty)
HazardConfig.HazardSettings = {
	Wind = {
		baseForce = 500,
		forcePerDifficulty = 100,
		heavyMultiplier = 1.5,
		interval = 0.1,
	},
	Ice = {
		baseFriction = 0.05,
		frictionPerDifficulty = -0.005,
		hyperactiveMultiplier = 1.3,
		slideForce = 200,
	},
	FallingObjects = {
		baseSpawnRate = 2,
		spawnRatePerDifficulty = 0.3,
		damage = 10,
		explosiveDamage = 30,
	},
	ExplosiveBarrels = {
		baseSpawnRate = 3,
		spawnRatePerDifficulty = 0.5,
		knockbackForce = 1000,
		explosionRadius = 15,
		chainReactDelay = 0.3,
	},
	Tornado = {
		basePullForce = 800,
		pullForcePerDifficulty = 150,
		heavyResistance = 0.3,
		rotationSpeed = 5,
	},
	Earthquake = {
		baseMagnitude = 3,
		magnitudePerDifficulty = 0.5,
		knockbackInterval = 2,
		heavyKnockbackMultiplier = 1.4,
		shakeIntensity = 0.5,
	},
	Chaos = {
		hazardChangeInterval = 4,
		possibleHazards = {"Wind", "Ice", "FallingObjects", "ExplosiveBarrels"},
	},
	ExtremeChaos = {
		hazardChangeInterval = 2,
		simultaneousHazards = 2,
		possibleHazards = {"Wind", "Ice", "FallingObjects", "ExplosiveBarrels", "Tornado", "Earthquake"},
	},
}

-- UI Colors for each hazard type (matching strip floor colors)
HazardConfig.HazardColors = {
	Wind = Color3.fromRGB(0, 200, 0),          -- Green
	Ice = Color3.fromRGB(255, 200, 0),         -- Yellow
	FallingObjects = Color3.fromRGB(255, 100, 0),   -- Orange
	ExplosiveBarrels = Color3.fromRGB(255, 50, 50), -- Red
	Tornado = Color3.fromRGB(200, 0, 200),     -- Magenta
	Earthquake = Color3.fromRGB(100, 50, 200), -- Purple
	Chaos = Color3.fromRGB(0, 150, 255),       -- Blue
	ExtremeChaos = Color3.fromRGB(0, 200, 200),-- Cyan
}

-- Get section config by name
function HazardConfig.GetSectionConfig(sectionName)
	return HazardConfig.Sections[sectionName]
end

-- Get hazard settings by type
function HazardConfig.GetHazardSettings(hazardType)
	return HazardConfig.HazardSettings[hazardType]
end

-- Get color for hazard
function HazardConfig.GetHazardColor(hazardType)
	return HazardConfig.HazardColors[hazardType] or Color3.fromRGB(255, 255, 255)
end

return HazardConfig
