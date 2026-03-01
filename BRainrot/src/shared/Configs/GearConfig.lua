local GearConfig = {}

-- Gear Categories
GearConfig.Categories = {
	"Backpack",
	"Shoes",
	"Gloves",
}

-- All gear items
GearConfig.Gear = {
	------------------------------------------------------------
	-- BACKPACKS - Increase carry capacity, reduce Heavy penalty
	------------------------------------------------------------
	["Basic Backpack"] = {
		name = "Basic Backpack",
		category = "Backpack",
		stats = {
			carryBonus = 1,
			heavyResistance = 0.1,
		},
		description = "A simple backpack for carrying parcels.",
	},
	["Pro Backpack"] = {
		name = "Pro Backpack",
		category = "Backpack",
		stats = {
			carryBonus = 2,
			heavyResistance = 0.25,
		},
		description = "Professional-grade backpack with better support.",
	},

	------------------------------------------------------------
	-- SHOES - Increase speed, hazard resistance
	------------------------------------------------------------
	["Runner Shoes"] = {
		name = "Runner Shoes",
		category = "Shoes",
		stats = {
			speedBonus = 2,
			hazardResistance = 0.1,
		},
		description = "Lightweight shoes for faster delivery.",
	},
	["Pro Runner Shoes"] = {
		name = "Pro Runner Shoes",
		category = "Shoes",
		stats = {
			speedBonus = 4,
			hazardResistance = 0.25,
		},
		description = "High-performance shoes with grip enhancement.",
	},

	------------------------------------------------------------
	-- GLOVES - Reduce negative trait effects
	------------------------------------------------------------
	["Grip Gloves"] = {
		name = "Grip Gloves",
		category = "Gloves",
		stats = {
			traitResistance = {
				Screamer = 0.2,
				Hyperactive = 0.2,
				Explosive = 0.1,
			},
		},
		description = "Padded gloves that dampen parcel vibrations.",
	},
	["Pro Grip Gloves"] = {
		name = "Pro Grip Gloves",
		category = "Gloves",
		stats = {
			traitResistance = {
				Screamer = 0.4,
				Hyperactive = 0.4,
				Explosive = 0.25,
			},
		},
		description = "Advanced gloves with maximum vibration dampening.",
	},
}

-- Get gear by category
function GearConfig.GetGearByCategory(category)
	local result = {}
	for gearName, gearData in pairs(GearConfig.Gear) do
		if gearData.category == category then
			table.insert(result, gearData)
		end
	end
	return result
end

-- Get gear by name
function GearConfig.GetGear(gearName)
	return GearConfig.Gear[gearName]
end

-- Check if gear exists
function GearConfig.GearExists(gearName)
	return GearConfig.Gear[gearName] ~= nil
end

return GearConfig
