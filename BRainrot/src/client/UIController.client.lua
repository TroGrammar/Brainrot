local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local mainUI = playerGui:FindFirstChild("MainUI")
if not mainUI then
	mainUI = Instance.new("ScreenGui")
	mainUI.Name = "MainUI"
	mainUI.ResetOnSpawn = false
	mainUI.Parent = playerGui
end

local popup = mainUI:FindFirstChild("Popup")
if not popup then
	local misplacedPopup = playerGui:FindFirstChild("Popup")
	if misplacedPopup and misplacedPopup:IsA("TextLabel") then
		popup = misplacedPopup
		popup.Parent = mainUI
	else
		popup = Instance.new("TextLabel")
		popup.Name = "Popup"
		popup.AnchorPoint = Vector2.new(0.5, 0.5)
		popup.Position = UDim2.fromScale(0.5, 0.5)
		popup.Size = UDim2.fromOffset(520, 72)
		popup.BackgroundTransparency = 1
		popup.TextScaled = true
		popup.Font = Enum.Font.GothamBold
		popup.TextColor3 = Color3.fromRGB(255, 60, 60)
		popup.TextStrokeTransparency = 0.35
		popup.Visible = false
		popup.Parent = mainUI
	end
end

local errorSound = popup:FindFirstChild("ErrorSound") or mainUI:FindFirstChild("ErrorSound")
if not errorSound then
	errorSound = Instance.new("Sound")
	errorSound.Name = "ErrorSound"
	errorSound.SoundId = "rbxassetid://9118828562"
	errorSound.Volume = 0.8
	errorSound.Parent = popup
end

local UIEvent = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Events"):WaitForChild("UIEvent"))

local fadeInTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local fadeOutTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

local popupToken = 0

local function showPopup(message)
	popupToken += 1
	local token = popupToken

	popup.Text = tostring(message)
	popup.Visible = true
	popup.TextTransparency = 1

	if errorSound and errorSound:IsA("Sound") then
		errorSound:Play()
	end

	local fadeIn = TweenService:Create(popup, fadeInTweenInfo, {
		TextTransparency = 0,
	})
	fadeIn:Play()
	fadeIn.Completed:Wait()

	task.wait(1.5)
	if token ~= popupToken then
		return
	end

	local fadeOut = TweenService:Create(popup, fadeOutTweenInfo, {
		TextTransparency = 1,
	})
	fadeOut:Play()
	fadeOut.Completed:Wait()

	if token == popupToken then
		popup.Visible = false
	end
end

UIEvent.OnClientEvent:Connect(showPopup)
