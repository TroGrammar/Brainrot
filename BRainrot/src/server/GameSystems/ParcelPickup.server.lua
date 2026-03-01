local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local ServerScriptService = game:GetService("ServerScriptService")

local PlayerManagerModule = require(ServerScriptService:WaitForChild("Server"):WaitForChild("Players"):WaitForChild("PlayerManagerModule"))
PlayerManagerModule.Init()

local ParcelMutation = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Modules"):WaitForChild("ParcelMutation"))
local ParcelEvent = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Events"):WaitForChild("ParcelEvent"))

local PARCEL_TAG = "Parcel"
local BASE_SPAWN_Z = 0

local function getPlayerFromPart(part)
	local character = part:FindFirstAncestorOfClass("Model")
	if not character then return nil end
	
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return nil end
	
	local player = Players:GetPlayerFromCharacter(character)
	return player
end

local function getPlayerData(player)
	local allData = PlayerManagerModule.GetPlayerDataTable()
	return allData[player]
end

local function calculateDistance(parcelPosition)
	local basePosition = Vector3.new(0, 0, BASE_SPAWN_Z)
	return (parcelPosition - basePosition).Magnitude
end

local function onParcelTouched(parcel, otherPart)
	local player = getPlayerFromPart(otherPart)
	if not player then return end
	
	local data = getPlayerData(player)
	if not data then return end
	
	if data.CarryingParcel then return end
	
	local rarityValue = parcel:FindFirstChild("Rarity")
	local multiplierValue = parcel:FindFirstChild("ValueMultiplier")
	
	if not rarityValue or not multiplierValue then return end
	
	local parcelPosition = parcel.Position
	local distance = calculateDistance(parcelPosition)
	
	-- Get traits from parcel
	local traits = ParcelMutation.GetTraitsFromModel(parcel)
	local speedMultiplier = ParcelMutation.GetSpeedMultiplier(traits)
	
	local parcelData = {
		rarity = rarityValue.Value,
		valueMultiplier = multiplierValue.Value,
		traits = traits,
		distance = distance,
		speedMultiplier = speedMultiplier,
	}
	
	data.CarryingParcel = parcelData
	
	CollectionService:RemoveTag(parcel, PARCEL_TAG)
	parcel:Destroy()
	
	ParcelEvent:FireClient(player, "PickedUpParcel", parcelData)
end

local function setupParcel(parcel)
	if not parcel:IsA("BasePart") then return end
	
	local connection
	connection = parcel.Touched:Connect(function(otherPart)
		onParcelTouched(parcel, otherPart)
	end)
	
	parcel.Destroying:Connect(function()
		if connection then
			connection:Disconnect()
		end
	end)
end

for _, parcel in ipairs(CollectionService:GetTagged(PARCEL_TAG)) do
	setupParcel(parcel)
end

CollectionService:GetInstanceAddedSignal(PARCEL_TAG):Connect(setupParcel)
