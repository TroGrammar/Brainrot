local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local uiEvent = ReplicatedStorage:FindFirstChild("UIEvent")

if not uiEvent then
	if RunService:IsServer() then
		uiEvent = Instance.new("RemoteEvent")
		uiEvent.Name = "UIEvent"
		uiEvent.Parent = ReplicatedStorage
	else
		uiEvent = ReplicatedStorage:WaitForChild("UIEvent")
	end
end

return uiEvent
