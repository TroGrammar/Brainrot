local Players = game:GetService("Players")

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")

local mainUI = playerGui:FindFirstChild("MainUI")
if not mainUI then
    mainUI = Instance.new("ScreenGui")
    mainUI.Name = "MainUI"
    mainUI.ResetOnSpawn = false
    mainUI.IgnoreGuiInset = true
    mainUI.Parent = playerGui
end

local popup = mainUI:FindFirstChild("Popup")
if not popup then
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
    popup.Text = ""
    popup.Visible = false
    popup.Parent = mainUI
end

local errorSound = popup:FindFirstChild("ErrorSound")
if not errorSound then
    errorSound = Instance.new("Sound")
    errorSound.Name = "ErrorSound"
    errorSound.SoundId = "rbxassetid://9118828562"
    errorSound.Volume = 0.8
    errorSound.Parent = popup
end
