local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HazardEvent = {}

-- Event names
HazardEvent.EventNames = {
	EnteredSection = "EnteredSection",
	LeftSection = "LeftSection",
	HazardEffect = "HazardEffect",
	CameraShake = "CameraShake",
	PlaySound = "PlayHazardSound",
}

-- Create or get RemoteEvents
if RunService:IsServer() then
	local eventsFolder = ReplicatedStorage:FindFirstChild("Events")
	if not eventsFolder then
		eventsFolder = Instance.new("Folder")
		eventsFolder.Name = "Events"
		eventsFolder.Parent = ReplicatedStorage
	end
	
	for _, eventName in pairs(HazardEvent.EventNames) do
		if not eventsFolder:FindFirstChild(eventName) then
			local remoteEvent = Instance.new("RemoteEvent")
			remoteEvent.Name = eventName
			remoteEvent.Parent = eventsFolder
		end
	end
end

-- Get event by name
function HazardEvent.GetEvent(eventName)
	local eventsFolder = ReplicatedStorage:WaitForChild("Events", 10)
	if eventsFolder then
		return eventsFolder:WaitForChild(eventName, 10)
	end
	return nil
end

-- Server: Fire to a specific player
function HazardEvent.FireClient(eventName, player, ...)
	local event = HazardEvent.GetEvent(eventName)
	if event then
		event:FireClient(player, ...)
	else
		warn("[HazardEvent] Event not found: " .. eventName)
	end
end

-- Server: Fire to all players
function HazardEvent.FireAllClients(eventName, ...)
	local event = HazardEvent.GetEvent(eventName)
	if event then
		event:FireAllClients(...)
	else
		warn("[HazardEvent] Event not found: " .. eventName)
	end
end

-- Client: Fire to server
function HazardEvent.FireServer(eventName, ...)
	local event = HazardEvent.GetEvent(eventName)
	if event then
		event:FireServer(...)
	else
		warn("[HazardEvent] Event not found: " .. eventName)
	end
end

-- Connect to an event
function HazardEvent.Connect(eventName, callback)
	local event = HazardEvent.GetEvent(eventName)
	if event then
		if RunService:IsServer() then
			return event.OnServerEvent:Connect(callback)
		else
			return event.OnClientEvent:Connect(callback)
		end
	else
		warn("[HazardEvent] Event not found: " .. eventName)
	end
	return nil
end

return HazardEvent
