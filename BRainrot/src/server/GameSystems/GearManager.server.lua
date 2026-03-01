local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Wait for modules
local sharedFolder = ReplicatedStorage:WaitForChild("Shared")
local eventsFolder = sharedFolder:WaitForChild("Events")
local modulesFolder = sharedFolder:WaitForChild("Modules")
local configsFolder = sharedFolder:WaitForChild("Configs")

local GearEvent = require(eventsFolder:WaitForChild("GearEvent"))
local GearSystem = require(modulesFolder:WaitForChild("GearSystem"))
local GearConfig = require(configsFolder:WaitForChild("GearConfig"))

-- Get PlayerManagerModule for player data
local serverFolder = script.Parent.Parent
local playersFolder = serverFolder:WaitForChild("Players")
local PlayerManagerModule = require(playersFolder:WaitForChild("PlayerManagerModule"))

print("[GearManager] Initializing...")

-- Handle equip gear request
GearEvent.Connect(GearEvent.EventNames.EquipGear, function(player, gearName)
	local allPlayerData = PlayerManagerModule.GetPlayerDataTable()
	local data = allPlayerData[player]
	
	if not data then
		warn("[GearManager] No data for player:", player.Name)
		return
	end
	
	-- Validate gear exists
	if not GearConfig.GearExists(gearName) then
		warn("[GearManager] Invalid gear:", gearName)
		return
	end
	
	local success, message = GearSystem.EquipGear(data, gearName)
	print("[GearManager]", player.Name, message)
	
	if success then
		-- Send updated gear data to client
		GearEvent.FireClient(GearEvent.EventNames.GearUpdate, player, {
			equippedGear = data.EquippedGear,
			gearStats = data.GearStats,
		})
		
		-- Apply speed bonus if player has character
		local character = player.Character
		if character then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				GearSystem.ApplySpeedBonus(humanoid, data.GearStats, 16)
			end
		end
	end
end)

-- Handle unequip gear request
GearEvent.Connect(GearEvent.EventNames.UnequipGear, function(player, category)
	local allPlayerData = PlayerManagerModule.GetPlayerDataTable()
	local data = allPlayerData[player]
	
	if not data then
		warn("[GearManager] No data for player:", player.Name)
		return
	end
	
	local success, message = GearSystem.UnequipGear(data, category)
	print("[GearManager]", player.Name, message)
	
	if success then
		-- Send updated gear data to client
		GearEvent.FireClient(GearEvent.EventNames.GearUpdate, player, {
			equippedGear = data.EquippedGear,
			gearStats = data.GearStats,
		})
		
		-- Reset speed if player has character
		local character = player.Character
		if character then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				GearSystem.ApplySpeedBonus(humanoid, data.GearStats, 16)
			end
		end
	end
end)

-- Handle gear data request
GearEvent.Connect(GearEvent.EventNames.RequestGearData, function(player)
	local allPlayerData = PlayerManagerModule.GetPlayerDataTable()
	local data = allPlayerData[player]
	
	if not data then
		warn("[GearManager] No data for player:", player.Name)
		return
	end
	
	-- Initialize gear data if needed
	if not data.EquippedGear then
		data.EquippedGear = {
			Backpack = nil,
			Shoes = nil,
			Gloves = nil,
		}
	end
	
	if not data.GearStats then
		data.GearStats = GearSystem.CalculateStats(data.EquippedGear)
	end
	
	-- Send gear data to client
	GearEvent.FireClient(GearEvent.EventNames.GearUpdate, player, {
		equippedGear = data.EquippedGear,
		gearStats = data.GearStats,
	})
end)

-- Apply gear stats when character spawns
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		local allPlayerData = PlayerManagerModule.GetPlayerDataTable()
		local data = allPlayerData[player]
		
		if data and data.GearStats then
			local humanoid = character:WaitForChild("Humanoid", 5)
			if humanoid then
				GearSystem.ApplySpeedBonus(humanoid, data.GearStats, 16)
			end
		end
	end)
end)

-- Handle existing players
for _, player in ipairs(Players:GetPlayers()) do
	if player.Character then
		local allPlayerData = PlayerManagerModule.GetPlayerDataTable()
		local data = allPlayerData[player]
		
		if data and data.GearStats then
			local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				GearSystem.ApplySpeedBonus(humanoid, data.GearStats, 16)
			end
		end
	end
	
	player.CharacterAdded:Connect(function(character)
		local allPlayerData = PlayerManagerModule.GetPlayerDataTable()
		local data = allPlayerData[player]
		
		if data and data.GearStats then
			local humanoid = character:WaitForChild("Humanoid", 5)
			if humanoid then
				GearSystem.ApplySpeedBonus(humanoid, data.GearStats, 16)
			end
		end
	end)
end

print("[GearManager] Ready!")
