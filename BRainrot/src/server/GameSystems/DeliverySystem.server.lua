local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local PlayerManagerModule = require(ServerScriptService:WaitForChild("Server"):WaitForChild("Players"):WaitForChild("PlayerManagerModule"))
PlayerManagerModule.Init()

local ParcelEvent = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Events"):WaitForChild("ParcelEvent"))
local ParcelSlotSystem = require(script.Parent:WaitForChild("ParcelSlotSystem"))

local DELIVERY_LINE_Z = 110

local PlayerLastZ = {}

local function getPlayerData(player)
	local allData = PlayerManagerModule.GetPlayerDataTable()
	return allData[player]
end

local function findEmptySlot(data)
	-- Build a set of occupied slots
	local occupiedSlots = {}
	
	-- Mark slots with brainrots as occupied (by their stored slotIndex, or array index for old data)
	if data.Brainrots then
		for i, brainrot in ipairs(data.Brainrots) do
			local slot = brainrot.slotIndex or i
			occupiedSlots[slot] = true
		end
	end
	
	-- Mark slots with parcels as occupied
	if data.ParcelSlots then
		for slotIndex, parcelData in pairs(data.ParcelSlots) do
			if parcelData then
				occupiedSlots[slotIndex] = true
			end
		end
	end
	
	-- Find first empty slot (10 total slots on cyan rings)
	for i = 1, 10 do
		if not occupiedSlots[i] then
			return i
		end
	end
	return nil
end

local function deliverParcel(player)
	local data = getPlayerData(player)
	if not data then return end
	
	if not data.CarryingParcel then return end
	
	local slotIndex = findEmptySlot(data)
	if not slotIndex then
		ParcelEvent:FireClient(player, "SlotsFull")
		return
	end
	
	local parcelData = data.CarryingParcel
	
	data.ParcelSlots[slotIndex] = {
		rarity = parcelData.rarity,
		valueMultiplier = parcelData.valueMultiplier,
		traits = parcelData.traits or {},
		distance = parcelData.distance,
	}
	
	data.CarryingParcel = nil
	
	ParcelSlotSystem.CreateStoredParcel(player, slotIndex, parcelData)
	
	ParcelEvent:FireClient(player, "ParcelDelivered")
	ParcelEvent:FireClient(player, "ParcelStored", slotIndex, parcelData)
end

local function checkPlayerPosition(player)
	local character = player.Character
	if not character then return end
	
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return end
	
	local currentZ = rootPart.Position.Z
	local lastZ = PlayerLastZ[player]
	
	if lastZ then
		local data = getPlayerData(player)
		if data and data.CarryingParcel then
			if lastZ > DELIVERY_LINE_Z and currentZ <= DELIVERY_LINE_Z then
				deliverParcel(player)
			end
		end
	end
	
	PlayerLastZ[player] = currentZ
end

RunService.Heartbeat:Connect(function()
	for _, player in ipairs(Players:GetPlayers()) do
		checkPlayerPosition(player)
	end
end)

local function onPlayerRemoving(player)
	PlayerLastZ[player] = nil
end

Players.PlayerRemoving:Connect(onPlayerRemoving)
