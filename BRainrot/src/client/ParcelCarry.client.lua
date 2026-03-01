local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ParcelEvent = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Events"):WaitForChild("ParcelEvent"))
local ParcelConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Configs"):WaitForChild("ParcelConfig"))
local GearEvent = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Events"):WaitForChild("GearEvent"))
local GearSystem = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Modules"):WaitForChild("GearSystem"))

local LocalPlayer = Players.LocalPlayer
local BASE_SPEED = 16

local carriedParcelModel = nil
local carriedParcelUI = nil
local currentGearStats = nil
local currentParcelData = nil

local function getRarityColor(rarityName)
	local rarityData = ParcelConfig.Rarities[rarityName]
	if rarityData then
		return rarityData.color
	end
	return Color3.fromRGB(255, 255, 255)
end

local function createCarriedParcel(parcelData)
	local character = LocalPlayer.Character
	if not character then return end
	
	local upperTorso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
	if not upperTorso then return end
	
	if carriedParcelModel then
		carriedParcelModel:Destroy()
	end
	
	local parcel = Instance.new("Part")
	parcel.Name = "CarriedParcel"
	parcel.Size = Vector3.new(2, 2, 2)
	parcel.Color = getRarityColor(parcelData.rarity)
	parcel.Material = Enum.Material.SmoothPlastic
	parcel.Anchored = false
	parcel.CanCollide = false
	parcel.Massless = true
	parcel.CFrame = upperTorso.CFrame * CFrame.new(0, 0, -1.5)
	parcel.Parent = character
	
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = upperTorso
	weld.Part1 = parcel
	weld.Parent = parcel
	
	local highlight = Instance.new("Highlight")
	highlight.FillColor = getRarityColor(parcelData.rarity)
	highlight.FillTransparency = 0.5
	highlight.OutlineColor = getRarityColor(parcelData.rarity)
	highlight.OutlineTransparency = 0
	highlight.Parent = parcel
	
	carriedParcelModel = parcel
end

local function createParcelUI(parcelData)
	if carriedParcelUI then
		carriedParcelUI:Destroy()
	end
	
	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "ParcelUI"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = playerGui
	
	local frame = Instance.new("Frame")
	frame.Name = "ParcelInfo"
	frame.Size = UDim2.new(0, 200, 0, 80)
	frame.Position = UDim2.new(0.5, -100, 0, 10)
	frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	frame.BackgroundTransparency = 0.3
	frame.BorderSizePixel = 0
	frame.Parent = screenGui
	
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = frame
	
	local rarityLabel = Instance.new("TextLabel")
	rarityLabel.Name = "RarityLabel"
	rarityLabel.Size = UDim2.new(1, 0, 0.5, 0)
	rarityLabel.Position = UDim2.new(0, 0, 0, 0)
	rarityLabel.BackgroundTransparency = 1
	rarityLabel.Text = parcelData.rarity .. " Parcel"
	rarityLabel.TextColor3 = getRarityColor(parcelData.rarity)
	rarityLabel.TextSize = 18
	rarityLabel.Font = Enum.Font.GothamBold
	rarityLabel.Parent = frame
	
	local distanceLabel = Instance.new("TextLabel")
	distanceLabel.Name = "DistanceLabel"
	distanceLabel.Size = UDim2.new(1, 0, 0.5, 0)
	distanceLabel.Position = UDim2.new(0, 0, 0.5, 0)
	distanceLabel.BackgroundTransparency = 1
	distanceLabel.Text = "Distance: " .. math.floor(parcelData.distance) .. " studs"
	distanceLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	distanceLabel.TextSize = 14
	distanceLabel.Font = Enum.Font.Gotham
	distanceLabel.Parent = frame
	
	carriedParcelUI = screenGui
end

local function applyMovementPenalty(parcelData)
	local character = LocalPlayer.Character
	if not character then return end
	
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end
	
	currentParcelData = parcelData
	
	-- Calculate base speed with gear bonus
	local baseWithGear = BASE_SPEED
	if currentGearStats and currentGearStats.speedBonus then
		baseWithGear = BASE_SPEED + currentGearStats.speedBonus
	end
	
	-- Apply parcel weight penalty (valueMultiplier)
	local newSpeed = baseWithGear / parcelData.valueMultiplier
	
	-- Apply heavy resistance if parcel is heavy (valueMultiplier >= 2)
	if parcelData.valueMultiplier >= 2 and currentGearStats and currentGearStats.heavyResistance then
		local penaltyReduction = (parcelData.valueMultiplier - 1) * currentGearStats.heavyResistance
		newSpeed = baseWithGear / (parcelData.valueMultiplier - penaltyReduction)
	end
	
	-- Apply trait-based speed multiplier if provided
	if parcelData.speedMultiplier then
		newSpeed = newSpeed * parcelData.speedMultiplier
	end
	
	humanoid.WalkSpeed = math.max(newSpeed, 4)
end

local function removeCarriedParcel()
	if carriedParcelModel then
		carriedParcelModel:Destroy()
		carriedParcelModel = nil
	end
	
	if carriedParcelUI then
		carriedParcelUI:Destroy()
		carriedParcelUI = nil
	end
	
	currentParcelData = nil
	
	local character = LocalPlayer.Character
	if character then
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			-- Restore speed with gear bonus
			local restoreSpeed = BASE_SPEED
			if currentGearStats and currentGearStats.speedBonus then
				restoreSpeed = BASE_SPEED + currentGearStats.speedBonus
			end
			humanoid.WalkSpeed = restoreSpeed
		end
	end
end

local function onParcelEvent(action, data)
	if action == "PickedUpParcel" then
		createCarriedParcel(data)
		createParcelUI(data)
		applyMovementPenalty(data)
	elseif action == "DeliveredParcel" or action == "ParcelDelivered" then
		removeCarriedParcel()
	end
end

ParcelEvent.OnClientEvent:Connect(onParcelEvent)

LocalPlayer.CharacterAdded:Connect(function(character)
	removeCarriedParcel()
end)

-- Listen for gear updates to recalculate speed
GearEvent.Connect(GearEvent.EventNames.GearUpdate, function(data)
	currentGearStats = data.gearStats or {}
	
	-- If currently carrying a parcel, recalculate speed
	if currentParcelData then
		applyMovementPenalty(currentParcelData)
	else
		-- Otherwise just apply gear speed bonus
		local character = LocalPlayer.Character
		if character then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				local newSpeed = BASE_SPEED + (currentGearStats.speedBonus or 0)
				humanoid.WalkSpeed = newSpeed
			end
		end
	end
end)
