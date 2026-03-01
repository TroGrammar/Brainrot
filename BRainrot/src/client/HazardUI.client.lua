local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local currentCamera = workspace.CurrentCamera

-- Wait for modules
local sharedFolder = ReplicatedStorage:WaitForChild("Shared")
local eventsFolder = sharedFolder:WaitForChild("Events")
local configsFolder = sharedFolder:WaitForChild("Configs")

local HazardEvent = require(eventsFolder:WaitForChild("HazardEvent"))
local HazardConfig = require(configsFolder:WaitForChild("HazardConfig"))

print("[HazardUI] Initializing...")

-- ========================================
-- SECTION POPUP UI
-- ========================================

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "HazardUI"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.Parent = playerGui

-- Section popup frame
local popupFrame = Instance.new("Frame")
popupFrame.Name = "SectionPopup"
popupFrame.Size = UDim2.new(0, 400, 0, 80)
popupFrame.Position = UDim2.new(0.5, -200, 0, -100)
popupFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
popupFrame.BackgroundTransparency = 0.2
popupFrame.BorderSizePixel = 0
popupFrame.Visible = false
popupFrame.Parent = screenGui

local popupCorner = Instance.new("UICorner")
popupCorner.CornerRadius = UDim.new(0, 12)
popupCorner.Parent = popupFrame

local popupStroke = Instance.new("UIStroke")
popupStroke.Color = Color3.fromRGB(255, 255, 255)
popupStroke.Thickness = 3
popupStroke.Transparency = 0.5
popupStroke.Parent = popupFrame

local popupTitle = Instance.new("TextLabel")
popupTitle.Name = "Title"
popupTitle.Size = UDim2.new(1, 0, 1, 0)
popupTitle.BackgroundTransparency = 1
popupTitle.Text = "ZONE NAME"
popupTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
popupTitle.Font = Enum.Font.GothamBold
popupTitle.TextSize = 32
popupTitle.Parent = popupFrame

-- Gradient effect
local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(200, 200, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
})
gradient.Rotation = 90
gradient.Parent = popupTitle

-- Show section popup
local function showSectionPopup(displayName, hazardType)
	local color = HazardConfig.GetHazardColor(hazardType)
	
	popupTitle.Text = displayName:upper()
	popupStroke.Color = color
	popupTitle.TextColor3 = color
	
	-- Reset position
	popupFrame.Position = UDim2.new(0.5, -200, 0, -100)
	popupFrame.Visible = true
	popupFrame.BackgroundTransparency = 0.2
	popupTitle.TextTransparency = 0
	
	-- Slide in
	local slideIn = TweenService:Create(popupFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, -200, 0, 30)
	})
	slideIn:Play()
	
	-- Hold
	task.wait(1.5)
	
	-- Fade out
	local fadeOut = TweenService:Create(popupFrame, TweenInfo.new(0.5), {
		BackgroundTransparency = 1,
	})
	local textFade = TweenService:Create(popupTitle, TweenInfo.new(0.5), {
		TextTransparency = 1,
	})
	fadeOut:Play()
	textFade:Play()
	
	fadeOut.Completed:Connect(function()
		popupFrame.Visible = false
	end)
end

-- ========================================
-- CAMERA SHAKE SYSTEM
-- ========================================

local shakeIntensity = 0
local shakeDuration = 0
local isShaking = false
local originalCFrame = nil

local function startCameraShake(intensity, duration)
	shakeIntensity = intensity
	shakeDuration = duration
	
	if not isShaking then
		isShaking = true
		originalCFrame = currentCamera.CFrame
		
		task.spawn(function()
			local elapsed = 0
			while isShaking do
				if shakeDuration > 0 then
					elapsed = elapsed + 0.03
					if elapsed >= shakeDuration then
						isShaking = false
						shakeIntensity = 0
						break
					end
				end
				
				if shakeIntensity > 0 then
					local offsetX = (math.random() - 0.5) * shakeIntensity
					local offsetY = (math.random() - 0.5) * shakeIntensity
					local offsetRoll = (math.random() - 0.5) * shakeIntensity * 0.1
					
					currentCamera.CFrame = currentCamera.CFrame * CFrame.new(offsetX, offsetY, 0) * 
						CFrame.Angles(0, 0, math.rad(offsetRoll))
				end
				
				task.wait(0.03)
			end
		end)
	end
end

local function stopCameraShake()
	isShaking = false
	shakeIntensity = 0
end

-- ========================================
-- VISUAL EFFECTS
-- ========================================

-- Screen flash effect
local flashFrame = Instance.new("Frame")
flashFrame.Name = "FlashEffect"
flashFrame.Size = UDim2.new(1, 0, 1, 0)
flashFrame.BackgroundColor3 = Color3.fromRGB(255, 200, 100)
flashFrame.BackgroundTransparency = 1
flashFrame.BorderSizePixel = 0
flashFrame.ZIndex = 100
flashFrame.Parent = screenGui

local function playExplosionFlash()
	flashFrame.BackgroundTransparency = 0.3
	
	local tween = TweenService:Create(flashFrame, TweenInfo.new(0.5), {
		BackgroundTransparency = 1,
	})
	tween:Play()
end

-- Wind distortion effect (color overlay)
local windOverlay = Instance.new("Frame")
windOverlay.Name = "WindOverlay"
windOverlay.Size = UDim2.new(1, 0, 1, 0)
windOverlay.BackgroundColor3 = Color3.fromRGB(200, 220, 255)
windOverlay.BackgroundTransparency = 1
windOverlay.BorderSizePixel = 0
windOverlay.ZIndex = 50
windOverlay.Parent = screenGui

local function showWindEffect(active)
	local targetTransparency = active and 0.9 or 1
	local tween = TweenService:Create(windOverlay, TweenInfo.new(0.5), {
		BackgroundTransparency = targetTransparency,
	})
	tween:Play()
end

-- ========================================
-- SOUND EFFECTS
-- ========================================

local sounds = {
	Ice = "rbxassetid://9120906406",
	Earthquake = "rbxassetid://9120858997",
	Tornado = "rbxassetid://9120856879",
	Explosion = "rbxassetid://262562442",
	Scream = "rbxassetid://12222253",
}

local activeLoopSounds = {}

local function playSound(soundType)
	local soundId = sounds[soundType]
	if not soundId then return end
	
	local sound = Instance.new("Sound")
	sound.SoundId = soundId
	sound.Volume = 0.5
	sound.Parent = SoundService
	sound:Play()
	
	sound.Ended:Connect(function()
		sound:Destroy()
	end)
end

local function startLoopSound(soundType)
	if activeLoopSounds[soundType] then return end
	
	local soundId = sounds[soundType]
	if not soundId then return end
	
	local sound = Instance.new("Sound")
	sound.SoundId = soundId
	sound.Volume = 0.3
	sound.Looped = true
	sound.Parent = SoundService
	sound:Play()
	
	activeLoopSounds[soundType] = sound
end

local function stopLoopSound(soundType)
	local sound = activeLoopSounds[soundType]
	if sound then
		sound:Stop()
		sound:Destroy()
		activeLoopSounds[soundType] = nil
	end
end

local function stopAllLoopSounds()
	for soundType, sound in pairs(activeLoopSounds) do
		sound:Stop()
		sound:Destroy()
	end
	activeLoopSounds = {}
end

-- ========================================
-- EVENT HANDLERS
-- ========================================

-- Section entered
HazardEvent.Connect(HazardEvent.EventNames.EnteredSection, function(sectionName, displayName, hazardType)
	print("[HazardUI] Entered:", displayName)
	showSectionPopup(displayName, hazardType)
	
	-- Start hazard-specific effects
	if hazardType == "Wind" then
		showWindEffect(true)
	elseif hazardType == "Tornado" then
		startLoopSound("Tornado")
	elseif hazardType == "Earthquake" then
		startLoopSound("Earthquake")
	end
end)

-- Section left
HazardEvent.Connect(HazardEvent.EventNames.LeftSection, function(sectionName)
	print("[HazardUI] Left section:", sectionName)
	showWindEffect(false)
	stopAllLoopSounds()
	stopCameraShake()
end)

-- Hazard effect
HazardEvent.Connect(HazardEvent.EventNames.HazardEffect, function(effectType, data)
	if effectType == "Explosion" then
		playExplosionFlash()
		playSound("Explosion")
	elseif effectType == "ChaosChange" and data then
		-- Show mini popup for chaos hazard changes
		popupTitle.Text = "HAZARDS: " .. data:upper()
		popupFrame.Visible = true
		popupFrame.BackgroundTransparency = 0.4
		popupTitle.TextTransparency = 0
		
		task.delay(1, function()
			local fadeOut = TweenService:Create(popupFrame, TweenInfo.new(0.3), {
				BackgroundTransparency = 1,
			})
			local textFade = TweenService:Create(popupTitle, TweenInfo.new(0.3), {
				TextTransparency = 1,
			})
			fadeOut:Play()
			textFade:Play()
		end)
	end
end)

-- Camera shake
HazardEvent.Connect(HazardEvent.EventNames.CameraShake, function(intensity, duration)
	if intensity > 0 then
		startCameraShake(intensity, duration)
	else
		stopCameraShake()
	end
end)

-- Play sound
HazardEvent.Connect(HazardEvent.EventNames.PlaySound, function(soundType)
	playSound(soundType)
end)

-- Cleanup on character removal
player.CharacterRemoving:Connect(function()
	stopAllLoopSounds()
	stopCameraShake()
	showWindEffect(false)
end)

print("[HazardUI] Ready!")
