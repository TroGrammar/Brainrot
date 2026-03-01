local GearConfig = require(script.Parent.Parent:WaitForChild("Configs"):WaitForChild("GearConfig"))

local GearSystem = {}

-- Calculate combined stats from all equipped gear
function GearSystem.CalculateStats(equippedGear)
	local stats = {
		speedBonus = 0,
		carryBonus = 0,
		heavyResistance = 0,
		hazardResistance = 0,
		traitResistance = {},
	}
	
	for category, gearName in pairs(equippedGear) do
		if gearName then
			local gearData = GearConfig.GetGear(gearName)
			if gearData and gearData.stats then
				-- Add speed bonus
				if gearData.stats.speedBonus then
					stats.speedBonus = stats.speedBonus + gearData.stats.speedBonus
				end
				
				-- Add carry bonus
				if gearData.stats.carryBonus then
					stats.carryBonus = stats.carryBonus + gearData.stats.carryBonus
				end
				
				-- Add heavy resistance (capped at 1)
				if gearData.stats.heavyResistance then
					stats.heavyResistance = math.min(1, stats.heavyResistance + gearData.stats.heavyResistance)
				end
				
				-- Add hazard resistance (capped at 1)
				if gearData.stats.hazardResistance then
					stats.hazardResistance = math.min(1, stats.hazardResistance + gearData.stats.hazardResistance)
				end
				
				-- Merge trait resistances
				if gearData.stats.traitResistance then
					for traitName, resistance in pairs(gearData.stats.traitResistance) do
						local current = stats.traitResistance[traitName] or 0
						stats.traitResistance[traitName] = math.min(1, current + resistance)
					end
				end
			end
		end
	end
	
	return stats
end

-- Equip gear to a player's data
function GearSystem.EquipGear(playerData, gearName)
	if not playerData then return false, "No player data" end
	
	local gearData = GearConfig.GetGear(gearName)
	if not gearData then return false, "Gear not found: " .. tostring(gearName) end
	
	local category = gearData.category
	
	-- Initialize EquippedGear if needed
	if not playerData.EquippedGear then
		playerData.EquippedGear = {
			Backpack = nil,
			Shoes = nil,
			Gloves = nil,
		}
	end
	
	-- Equip the gear
	playerData.EquippedGear[category] = gearName
	
	-- Recalculate stats
	playerData.GearStats = GearSystem.CalculateStats(playerData.EquippedGear)
	
	return true, "Equipped " .. gearName
end

-- Unequip gear from a category
function GearSystem.UnequipGear(playerData, category)
	if not playerData then return false, "No player data" end
	
	if not playerData.EquippedGear then
		return false, "No gear equipped"
	end
	
	local previousGear = playerData.EquippedGear[category]
	if not previousGear then
		return false, "No gear in slot: " .. category
	end
	
	-- Unequip
	playerData.EquippedGear[category] = nil
	
	-- Recalculate stats
	playerData.GearStats = GearSystem.CalculateStats(playerData.EquippedGear)
	
	return true, "Unequipped " .. previousGear
end

-- Get current equipped stats
function GearSystem.GetEquippedStats(playerData)
	if not playerData then return nil end
	
	if not playerData.GearStats then
		if playerData.EquippedGear then
			playerData.GearStats = GearSystem.CalculateStats(playerData.EquippedGear)
		else
			playerData.GearStats = {
				speedBonus = 0,
				carryBonus = 0,
				heavyResistance = 0,
				hazardResistance = 0,
				traitResistance = {},
			}
		end
	end
	
	return playerData.GearStats
end

-- Get equipped gear table
function GearSystem.GetEquippedGear(playerData)
	if not playerData then return {} end
	return playerData.EquippedGear or {}
end

-- Apply speed bonus to humanoid
function GearSystem.ApplySpeedBonus(humanoid, gearStats, baseSpeed)
	if not humanoid or not gearStats then return end
	
	baseSpeed = baseSpeed or 16
	local newSpeed = baseSpeed + (gearStats.speedBonus or 0)
	humanoid.WalkSpeed = newSpeed
end

-- Calculate effective speed with gear and parcel penalties
function GearSystem.CalculateEffectiveSpeed(baseSpeed, gearStats, parcelPenalty, isHeavy)
	gearStats = gearStats or { speedBonus = 0, heavyResistance = 0 }
	
	local speedWithBonus = baseSpeed + (gearStats.speedBonus or 0)
	
	-- Apply parcel penalty, reduced by heavy resistance if parcel is heavy
	if parcelPenalty and parcelPenalty > 1 then
		local penalty = parcelPenalty
		if isHeavy and gearStats.heavyResistance then
			-- Reduce the penalty amount by heavy resistance
			local penaltyAmount = penalty - 1
			penaltyAmount = penaltyAmount * (1 - gearStats.heavyResistance)
			penalty = 1 + penaltyAmount
		end
		speedWithBonus = speedWithBonus / penalty
	end
	
	return math.max(speedWithBonus, 4) -- Minimum speed of 4
end

-- Get trait resistance value
function GearSystem.GetTraitResistance(gearStats, traitName)
	if not gearStats or not gearStats.traitResistance then
		return 0
	end
	return gearStats.traitResistance[traitName] or 0
end

return GearSystem
