local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local parcelEvent = ReplicatedStorage:FindFirstChild("ParcelEvent")

if not parcelEvent then
	if RunService:IsServer() then
		parcelEvent = Instance.new("RemoteEvent")
		parcelEvent.Name = "ParcelEvent"
		parcelEvent.Parent = ReplicatedStorage
	else
		parcelEvent = ReplicatedStorage:WaitForChild("ParcelEvent")
	end
end

return parcelEvent
