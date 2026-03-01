local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local ParcelEvent = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Events"):WaitForChild("ParcelEvent"))

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local RARITY_COLORS = {
	Common = Color3.fromRGB(255, 255, 255),
	Uncommon = Color3.fromRGB(0, 255, 0),
	Rare = Color3.fromRGB(0, 150, 255),
	Epic = Color3.fromRGB(170, 0, 255),
	Legendary = Color3.fromRGB(255, 200, 0),
	Mythic = Color3.fromRGB(255, 50, 150),
	["Brainrot God"] = Color3.fromRGB(255, 0, 0),
	Secret = Color3.fromRGB(0, 255, 200),
	OG = Color3.fromRGB(50, 50, 50),
}

local function createNotificationGui()
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "DeliveryNotifications"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = PlayerGui
	return screenGui
end

local notificationGui = createNotificationGui()

local function showNotification(text, color, duration)
	duration = duration or 3
	
	local frame = Instance.new("Frame")
	frame.Name = "Notification"
	frame.Size = UDim2.new(0, 300, 0, 60)
	frame.Position = UDim2.new(0.5, -150, 0, -70)
	frame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	frame.BackgroundTransparency = 0.2
	frame.BorderSizePixel = 0
	frame.Parent = notificationGui
	
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = frame
	
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or Color3.fromRGB(255, 255, 255)
	stroke.Thickness = 2
	stroke.Parent = frame
	
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -20, 1, 0)
	label.Position = UDim2.new(0, 10, 0, 0)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = color or Color3.fromRGB(255, 255, 255)
	label.TextSize = 18
	label.Font = Enum.Font.GothamBold
	label.TextWrapped = true
	label.Parent = frame
	
	local slideIn = TweenService:Create(frame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, -150, 0, 20)
	})
	slideIn:Play()
	
	task.delay(duration, function()
		local slideOut = TweenService:Create(frame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
			Position = UDim2.new(0.5, -150, 0, -70)
		})
		slideOut:Play()
		slideOut.Completed:Wait()
		frame:Destroy()
	end)
end

local function showBrainrotUnlockEffect(brainrotData)
	local frame = Instance.new("Frame")
	frame.Name = "BrainrotUnlock"
	frame.Size = UDim2.new(0, 400, 0, 200)
	frame.Position = UDim2.new(0.5, -200, 0.5, -100)
	frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	frame.BackgroundTransparency = 0.1
	frame.BorderSizePixel = 0
	frame.Parent = notificationGui
	
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 15)
	corner.Parent = frame
	
	local rarityColor = RARITY_COLORS[brainrotData.rarity] or RARITY_COLORS.Common
	
	local stroke = Instance.new("UIStroke")
	stroke.Color = rarityColor
	stroke.Thickness = 3
	stroke.Parent = frame
	
	local titleLabel = Instance.new("TextLabel")
	titleLabel.Size = UDim2.new(1, 0, 0, 40)
	titleLabel.Position = UDim2.new(0, 0, 0, 20)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = "BRAINROT UNLOCKED!"
	titleLabel.TextColor3 = rarityColor
	titleLabel.TextSize = 24
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.Parent = frame
	
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(1, 0, 0, 50)
	nameLabel.Position = UDim2.new(0, 0, 0, 70)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = brainrotData.name
	nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	nameLabel.TextSize = 32
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.Parent = frame
	
	-- Build traits text
	local traitsText = "No Traits"
	if brainrotData.traits and #brainrotData.traits > 0 then
		traitsText = table.concat(brainrotData.traits, ", ")
	end
	
	local rarityLabel = Instance.new("TextLabel")
	rarityLabel.Size = UDim2.new(1, 0, 0, 30)
	rarityLabel.Position = UDim2.new(0, 0, 0, 120)
	rarityLabel.BackgroundTransparency = 1
	rarityLabel.Text = brainrotData.rarity .. " | " .. traitsText
	rarityLabel.TextColor3 = rarityColor
	rarityLabel.TextSize = 18
	rarityLabel.Font = Enum.Font.Gotham
	rarityLabel.Parent = frame
	
	frame.Size = UDim2.new(0, 0, 0, 0)
	frame.Position = UDim2.new(0.5, 0, 0.5, 0)
	
	local expandTween = TweenService:Create(frame, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.new(0, 400, 0, 200),
		Position = UDim2.new(0.5, -200, 0.5, -100)
	})
	expandTween:Play()
	
	task.delay(4, function()
		local shrinkTween = TweenService:Create(frame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
			Size = UDim2.new(0, 0, 0, 0),
			Position = UDim2.new(0.5, 0, 0.5, 0)
		})
		shrinkTween:Play()
		shrinkTween.Completed:Wait()
		frame:Destroy()
	end)
end

local function onParcelEvent(action, ...)
	if action == "ParcelStored" then
		local slotIndex = ...
		showNotification("Parcel stored in Slot " .. slotIndex .. "!", Color3.fromRGB(100, 255, 100), 3)
		
	elseif action == "BrainrotUnlocked" then
		local brainrotData = ...
		showBrainrotUnlockEffect(brainrotData)
		
	elseif action == "SlotsFull" then
		showNotification("All parcel slots are full!", Color3.fromRGB(255, 100, 100), 3)
		
	elseif action == "ParcelDelivered" then
		showNotification("Parcel delivered!", Color3.fromRGB(100, 200, 255), 2)
	end
end

ParcelEvent.OnClientEvent:Connect(onParcelEvent)
