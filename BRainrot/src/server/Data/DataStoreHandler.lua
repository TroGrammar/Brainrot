local DataStoreService = game:GetService("DataStoreService")

local dataFolder = assert(script.Parent, "DataStoreHandler must be parented under Data")
local playerDataModule = dataFolder:WaitForChild("PlayerData") :: ModuleScript
local PlayerData = require(playerDataModule)

local DataStoreHandler = {}
local PLAYER_DATASTORE = DataStoreService:GetDataStore("BrainrotPlayerData_v1")

-- Merge saved data with defaults to handle new fields
local function mergeWithDefaults(savedData, defaults)
	local result = {}
	for key, defaultValue in pairs(defaults) do
		if savedData[key] ~= nil then
			if type(defaultValue) == "table" and type(savedData[key]) == "table" then
				-- For tables, do a shallow merge (keep saved data)
				result[key] = savedData[key]
			else
				result[key] = savedData[key]
			end
		else
			-- New field not in saved data, use default
			if type(defaultValue) == "table" then
				result[key] = {}
				for k, v in pairs(defaultValue) do
					result[key][k] = v
				end
			else
				result[key] = defaultValue
			end
		end
	end
	return result
end

-- Fix string keys from JSON deserialization (JSON object keys are always strings)
local function sanitizeKeys(data)
	if data.ParcelSlots and type(data.ParcelSlots) == "table" then
		local fixed = {}
		for k, v in pairs(data.ParcelSlots) do
			local numKey = tonumber(k)
			if numKey and v then
				fixed[numKey] = v
			elseif type(k) == "number" and v then
				fixed[k] = v
			end
		end
		data.ParcelSlots = fixed
	end
	
	-- Ensure Brainrots slotIndex values are numbers
	if data.Brainrots and type(data.Brainrots) == "table" then
		for i, entry in ipairs(data.Brainrots) do
			if entry.slotIndex then
				entry.slotIndex = tonumber(entry.slotIndex) or i
			end
		end
	end
	
	return data
end

function DataStoreHandler:Load(player)
	local key = "Player_" .. player.UserId
	local success, data = pcall(function()
		return PLAYER_DATASTORE:GetAsync(key)
	end)

	if success and data ~= nil and type(data) == "table" then
		-- Merge with defaults to ensure new fields exist
		local merged = mergeWithDefaults(data, PlayerData.DefaultData)
		-- Fix string keys from JSON round-trip
		sanitizeKeys(merged)
		print("[DataStore] Loaded data for", player.Name, "- Brainrots:", merged.Brainrots and #merged.Brainrots or 0)
		return merged
	end

	return PlayerData:GetDefaultData()
end

function DataStoreHandler:Save(player, data)
	local key = "Player_" .. player.UserId
	local success, err = pcall(function()
		PLAYER_DATASTORE:SetAsync(key, data)
	end)
	if not success then
		warn("[DataStore] Failed to save data for", player.Name, ":", err)
	else
		print("[DataStore] Saved data for", player.Name, "- Brainrots:", data.Brainrots and #data.Brainrots or 0)
	end
end

return DataStoreHandler
