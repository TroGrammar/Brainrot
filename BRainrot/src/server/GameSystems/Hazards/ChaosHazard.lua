local ReplicatedStorage = game:GetService("ReplicatedStorage")

local sharedFolder = ReplicatedStorage:WaitForChild("Shared")
local HazardConfig = require(sharedFolder:WaitForChild("Configs"):WaitForChild("HazardConfig"))
local HazardEvent = require(sharedFolder:WaitForChild("Events"):WaitForChild("HazardEvent"))

-- Require all other hazard modules
local hazardsFolder = script.Parent
local WindHazard = require(hazardsFolder:WaitForChild("WindHazard"))
local IceHazard = require(hazardsFolder:WaitForChild("IceHazard"))
local FallingObjectsHazard = require(hazardsFolder:WaitForChild("FallingObjectsHazard"))
local ExplosiveBarrelsHazard = require(hazardsFolder:WaitForChild("ExplosiveBarrelsHazard"))
local TornadoHazard = require(hazardsFolder:WaitForChild("TornadoHazard"))
local EarthquakeHazard = require(hazardsFolder:WaitForChild("EarthquakeHazard"))

local ChaosHazard = {}

local activeEffects = {}

local hazardModules = {
	Wind = WindHazard,
	Ice = IceHazard,
	FallingObjects = FallingObjectsHazard,
	ExplosiveBarrels = ExplosiveBarrelsHazard,
	Tornado = TornadoHazard,
	Earthquake = EarthquakeHazard,
}

local function getRandomHazard(possibleHazards)
	return possibleHazards[math.random(1, #possibleHazards)]
end

function ChaosHazard.Start(player, difficulty, traits, gearStats, isExtreme)
	ChaosHazard.Stop(player)
	
	local character = player.Character
	if not character then return end
	
	local settings
	if isExtreme then
		settings = HazardConfig.GetHazardSettings("ExtremeChaos")
	else
		settings = HazardConfig.GetHazardSettings("Chaos")
	end
	
	local possibleHazards = settings.possibleHazards
	local changeInterval = settings.hazardChangeInterval
	local simultaneousHazards = settings.simultaneousHazards or 1
	
	local currentHazards = {}
	
	local chaosLoop = task.spawn(function()
		while character and character.Parent do
			-- Stop current hazards
			for _, hazardType in ipairs(currentHazards) do
				local module = hazardModules[hazardType]
				if module then
					module.Stop(player)
				end
			end
			currentHazards = {}
			
			-- Pick new random hazards
			local usedHazards = {}
			for i = 1, simultaneousHazards do
				local attempts = 0
				local hazardType
				repeat
					hazardType = getRandomHazard(possibleHazards)
					attempts = attempts + 1
				until not usedHazards[hazardType] or attempts > 10
				
				usedHazards[hazardType] = true
				table.insert(currentHazards, hazardType)
				
				-- Start the hazard
				local module = hazardModules[hazardType]
				if module then
					module.Start(player, difficulty, traits, gearStats)
				end
			end
			
			-- Notify client of hazard change
			local hazardNames = table.concat(currentHazards, " + ")
			HazardEvent.FireClient(HazardEvent.EventNames.HazardEffect, player, "ChaosChange", hazardNames)
			
			task.wait(changeInterval)
		end
	end)
	
	activeEffects[player] = {
		loop = chaosLoop,
		currentHazards = currentHazards,
	}
end

function ChaosHazard.StartExtreme(player, difficulty, traits, gearStats)
	ChaosHazard.Start(player, difficulty, traits, gearStats, true)
end

function ChaosHazard.Stop(player)
	local effect = activeEffects[player]
	if effect then
		if effect.loop then
			task.cancel(effect.loop)
		end
		
		-- Stop all active hazards
		if effect.currentHazards then
			for _, hazardType in ipairs(effect.currentHazards) do
				local module = hazardModules[hazardType]
				if module then
					module.Stop(player)
				end
			end
		end
		
		activeEffects[player] = nil
	end
end

return ChaosHazard
