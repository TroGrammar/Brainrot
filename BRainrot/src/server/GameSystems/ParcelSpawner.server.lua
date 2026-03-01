local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")

local ParcelConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Configs"):WaitForChild("ParcelConfig"))
local ParcelMutation = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Modules"):WaitForChild("ParcelMutation"))

local PARCEL_TAG = "Parcel"
local STRIP_START_Z = 110
local STRIP_WIDTH = 260
local STRIP_CENTER_X = 0

local function selectRandomRarity()
	local totalWeight = 0
	for _, data in pairs(ParcelConfig.Rarities) do
		totalWeight = totalWeight + data.spawnWeight
	end
	
	local roll = math.random() * totalWeight
	local cumulative = 0
	
	for _, rarityName in ipairs(ParcelConfig.RarityOrder) do
		local data = ParcelConfig.Rarities[rarityName]
		cumulative = cumulative + data.spawnWeight
		if roll <= cumulative then
			return rarityName, data
		end
	end
	
	return "Common", ParcelConfig.Rarities.Common
end

local function getSpawnPosition(rarityData)
	local minZ = STRIP_START_Z + rarityData.minDistance
	local maxZ = STRIP_START_Z + rarityData.maxDistance
	
	local spawnZ = math.random(minZ, maxZ)
	local halfWidth = (STRIP_WIDTH / 2) - 10
	local spawnX = STRIP_CENTER_X + math.random(-halfWidth, halfWidth)
	local spawnY = 3
	
	return Vector3.new(spawnX, spawnY, spawnZ)
end

local function createParcel(rarityName, rarityData, position)
	local parcel = Instance.new("Part")
	parcel.Name = "Parcel"
	parcel.Size = Vector3.new(2, 2, 2)
	parcel.Color = rarityData.color
	parcel.Material = Enum.Material.SmoothPlastic
	parcel.Anchored = true
	parcel.CanCollide = true
	parcel.CFrame = CFrame.new(position)
	
	local rarityValue = Instance.new("StringValue")
	rarityValue.Name = "Rarity"
	rarityValue.Value = rarityName
	rarityValue.Parent = parcel
	
	local multiplierValue = Instance.new("NumberValue")
	multiplierValue.Name = "ValueMultiplier"
	multiplierValue.Value = rarityData.valueMultiplier
	multiplierValue.Parent = parcel
	
	local spawnTimeValue = Instance.new("NumberValue")
	spawnTimeValue.Name = "SpawnTime"
	spawnTimeValue.Value = tick()
	spawnTimeValue.Parent = parcel
	
	-- Roll and apply traits to parcel
	local traits = ParcelMutation.RollTraits(rarityName)
	ParcelMutation.ApplyTraitsToParcelModel(parcel, traits)
	
	local highlight = Instance.new("Highlight")
	highlight.FillColor = rarityData.color
	highlight.FillTransparency = 0.5
	highlight.OutlineColor = rarityData.color
	highlight.OutlineTransparency = 0
	highlight.Parent = parcel
	
	CollectionService:AddTag(parcel, PARCEL_TAG)
	parcel.Parent = Workspace
	
	return parcel
end

local function countParcels()
	return #CollectionService:GetTagged(PARCEL_TAG)
end

local function cleanupExpiredParcels()
	local currentTime = tick()
	local parcels = CollectionService:GetTagged(PARCEL_TAG)
	
	for _, parcel in ipairs(parcels) do
		if parcel:IsA("BasePart") then
			local spawnTimeValue = parcel:FindFirstChild("SpawnTime")
			if spawnTimeValue then
				local age = currentTime - spawnTimeValue.Value
				if age >= ParcelConfig.DespawnTime then
					parcel:Destroy()
				end
			end
		end
	end
end

local function spawnParcel()
	if countParcels() >= ParcelConfig.MaxParcels then
		return
	end
	
	local rarityName, rarityData = selectRandomRarity()
	local position = getSpawnPosition(rarityData)
	
	createParcel(rarityName, rarityData, position)
end

task.spawn(function()
	while true do
		task.wait(ParcelConfig.SpawnInterval)
		spawnParcel()
	end
end)

task.spawn(function()
	while true do
		task.wait(5)
		cleanupExpiredParcels()
	end
end)

for _ = 1, math.min(10, ParcelConfig.MaxParcels) do
	spawnParcel()
end
