local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local PlayerManagerModule = require(ServerScriptService:WaitForChild("Server"):WaitForChild("Players"):WaitForChild("PlayerManagerModule"))
local BrainrotSystem = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Modules"):WaitForChild("BrainrotSystem"))
local ParcelMutation = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Modules"):WaitForChild("ParcelMutation"))

local ParcelEvent = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Events"):WaitForChild("ParcelEvent"))

local FALLBACK_SLOT_OFFSETS = {
	[1] = Vector3.new(-15.5, 1.5, -18),
	[2] = Vector3.new(-15.5, 1.5, -9),
	[3] = Vector3.new(-15.5, 1.5, 0),
	[4] = Vector3.new(-15.5, 1.5, 9),
	[5] = Vector3.new(-15.5, 1.5, 18),
	[6] = Vector3.new(15.5, 1.5, -18),
	[7] = Vector3.new(15.5, 1.5, -9),
	[8] = Vector3.new(15.5, 1.5, 0),
	[9] = Vector3.new(15.5, 1.5, 9),
	[10] = Vector3.new(15.5, 1.5, 18),
}

local RARITY_COLORS = {
	Common = Color3.fromRGB(255, 255, 255),
	Uncommon = Color3.fromRGB(0, 255, 0),
	Rare = Color3.fromRGB(0, 150, 255),
	Epic = Color3.fromRGB(255, 0, 255),
	Legendary = Color3.fromRGB(255, 200, 0),
}

local StoredParcels = {}
local PlayerBrainrotModels = {}

-- Get brainrot slot position from base
local function getBrainrotSlotPosition(base, slotIndex)
	local brainrotSlotsFolder = base:FindFirstChild("BrainrotSlots")
	if brainrotSlotsFolder then
		local slotPart = brainrotSlotsFolder:FindFirstChild("BrainrotSlot" .. slotIndex)
		if slotPart and slotPart:IsA("BasePart") then
			return slotPart.Position
		end
	end
	return nil
end

local function getPlayerData(player)
	local allData = PlayerManagerModule.GetPlayerDataTable()
	return allData[player]
end

local function getPlayerBase(player)
	local bases = workspace:FindFirstChild("PlayerBases")
	if not bases then return nil end
	return bases:FindFirstChild(player.Name)
end

local function getSlotPosition(base, slotIndex)
	local slotsFolder = base:FindFirstChild("Slots")
	if slotsFolder then
		local slotPart = slotsFolder:FindFirstChild("Slot" .. slotIndex)
		if slotPart and slotPart:IsA("BasePart") then
			return slotPart.Position
		end
	end
	
	local slotOffset = FALLBACK_SLOT_OFFSETS[slotIndex]
	if slotOffset then
		return base:GetPivot().Position + slotOffset
	end
	
	return nil
end

local function onParcelClicked(player, parcel, slotIndex)
	local data = getPlayerData(player)
	if not data then return end
	
	local slotData = data.ParcelSlots[slotIndex]
	if not slotData then return end
	
	-- Get traits from stored parcel data
	local traits = slotData.traits or {}
	
	-- Roll a brainrot based on parcel rarity
	local brainrotData = BrainrotSystem.RollBrainrot(slotData.rarity)
	
	-- Apply parcel traits to the brainrot
	BrainrotSystem.ApplyTraitsToBrainrot(brainrotData, traits)
	
	if not data.Brainrots then
		data.Brainrots = {}
	end
	
	-- Store brainrot entry with traits and slot position
	local brainrotEntry = {
		name = brainrotData.name,
		rarity = brainrotData.rarity,
		traits = brainrotData.traits or {},
		obtainedAt = brainrotData.obtainedAt or os.time(),
		slotIndex = slotIndex, -- Track which slot this brainrot occupies
	}
	
	table.insert(data.Brainrots, brainrotEntry)
	
	data.ParcelSlots[slotIndex] = nil
	
	if StoredParcels[player] and StoredParcels[player][slotIndex] then
		StoredParcels[player][slotIndex] = nil
	end
	
	parcel:Destroy()
	
	-- Create visual brainrot model at the SAME slot position where parcel was (cyan rings)
	local brainrotModel = BrainrotSystem.CreateBrainrotInstance(brainrotData)
	if brainrotModel then
		local base = getPlayerBase(player)
		if base then
			-- Use the same slot position - brainrot replaces parcel at same spot
			local slotPosition = getBrainrotSlotPosition(base, slotIndex)
			if slotPosition then
				BrainrotSystem.PositionBrainrot(brainrotModel, slotPosition)
				brainrotModel.Parent = base
				
				-- Track for cleanup and persistence
				if not PlayerBrainrotModels[player] then
					PlayerBrainrotModels[player] = {}
				end
				PlayerBrainrotModels[player][slotIndex] = brainrotModel
			end
		end
	end
	
	ParcelEvent:FireClient(player, "BrainrotUnlocked", brainrotData, slotIndex)
end

local function createStoredParcelModel(player, slotIndex, parcelData)
	local base = getPlayerBase(player)
	if not base then return nil end
	
	local parcelPosition = getSlotPosition(base, slotIndex)
	if not parcelPosition then return nil end
	
	local parcel = Instance.new("Part")
	parcel.Name = "StoredParcel_" .. slotIndex
	parcel.Size = Vector3.new(3, 3, 3)
	parcel.Color = RARITY_COLORS[parcelData.rarity] or RARITY_COLORS.Common
	parcel.Material = Enum.Material.SmoothPlastic
	parcel.Anchored = true
	parcel.CanCollide = true
	parcel.CFrame = CFrame.new(parcelPosition)
	parcel.Parent = base
	
	local highlight = Instance.new("Highlight")
	highlight.FillColor = parcel.Color
	highlight.FillTransparency = 0.5
	highlight.OutlineColor = parcel.Color
	highlight.OutlineTransparency = 0
	highlight.Parent = parcel
	
	local clickDetector = Instance.new("ClickDetector")
	clickDetector.MaxActivationDistance = 10
	clickDetector.Parent = parcel
	
	local slotValue = Instance.new("IntValue")
	slotValue.Name = "SlotIndex"
	slotValue.Value = slotIndex
	slotValue.Parent = parcel
	
	local ownerValue = Instance.new("ObjectValue")
	ownerValue.Name = "Owner"
	ownerValue.Value = player
	ownerValue.Parent = parcel
	
	clickDetector.MouseClick:Connect(function(clickingPlayer)
		if clickingPlayer ~= player then return end
		onParcelClicked(player, parcel, slotIndex)
	end)
	
	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Size = UDim2.new(4, 0, 1, 0)
	billboardGui.StudsOffset = Vector3.new(0, 2.5, 0)
	billboardGui.Adornee = parcel
	billboardGui.MaxDistance = 50
	billboardGui.Parent = parcel
	
	local textLabel = Instance.new("TextLabel")
	textLabel.Size = UDim2.new(1, 0, 1, 0)
	textLabel.BackgroundTransparency = 1
	textLabel.Text = "Click to Open!"
	textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	textLabel.TextStrokeTransparency = 0
	textLabel.TextScaled = true
	textLabel.Font = Enum.Font.GothamBold
	textLabel.Parent = billboardGui
	
	return parcel
end

local function onParcelStored(player, slotIndex, parcelData)
	if not StoredParcels[player] then
		StoredParcels[player] = {}
	end
	
	local parcelModel = createStoredParcelModel(player, slotIndex, parcelData)
	if parcelModel then
		StoredParcels[player][slotIndex] = parcelModel
	end
end

ParcelEvent.OnServerEvent:Connect(function(player, action, ...)
	if action == "RequestSlotOpen" then
		local slotIndex = ...
		local data = getPlayerData(player)
		if data and data.ParcelSlots[slotIndex] then
			local parcel = StoredParcels[player] and StoredParcels[player][slotIndex]
			if parcel then
				onParcelClicked(player, parcel, slotIndex)
			end
		end
	end
end)

local function onPlayerRemoving(player)
	if StoredParcels[player] then
		for _, parcel in pairs(StoredParcels[player]) do
			if parcel and parcel.Parent then
				parcel:Destroy()
			end
		end
		StoredParcels[player] = nil
	end
	
	-- Clean up brainrot models
	if PlayerBrainrotModels[player] then
		for _, model in pairs(PlayerBrainrotModels[player]) do
			if model and model.Parent then
				model:Destroy()
			end
		end
		PlayerBrainrotModels[player] = nil
	end
end

Players.PlayerRemoving:Connect(onPlayerRemoving)

local function recreateBrainrotModels(player, data, base)
	if not data or not data.Brainrots then return end
	
	-- Clean up any existing brainrot models
	if PlayerBrainrotModels[player] then
		for _, model in pairs(PlayerBrainrotModels[player]) do
			if model and model.Parent then
				model:Destroy()
			end
		end
	end
	PlayerBrainrotModels[player] = {}
	
	for i, brainrotEntry in ipairs(data.Brainrots) do
		-- Create brainrot data from saved entry
		local brainrotData = {
			name = brainrotEntry.name,
			rarity = brainrotEntry.rarity,
			traits = brainrotEntry.traits or {},
			obtainedAt = brainrotEntry.obtainedAt or 0,
			basePersonality = "",
		}
		
		local brainrotModel = BrainrotSystem.CreateBrainrotInstance(brainrotData)
		if brainrotModel then
			-- Use the stored slotIndex, or fallback to sequential index for old data
			local slotIdx = brainrotEntry.slotIndex or i
			local slotPosition = getBrainrotSlotPosition(base, slotIdx)
			if slotPosition then
				BrainrotSystem.PositionBrainrot(brainrotModel, slotPosition)
				brainrotModel.Parent = base
				PlayerBrainrotModels[player][slotIdx] = brainrotModel
			end
		end
	end
end

local function onBaseAssigned(player, data, base)
	if data and data.ParcelSlots then
		for slotIndex, parcelData in pairs(data.ParcelSlots) do
			if parcelData then
				onParcelStored(player, slotIndex, parcelData)
			end
		end
	end
	
	-- Recreate brainrot models from saved data
	recreateBrainrotModels(player, data, base)
end

PlayerManagerModule.OnBaseAssigned(onBaseAssigned)

return {
	CreateStoredParcel = onParcelStored,
	RecreateBrainrots = recreateBrainrotModels,
}
