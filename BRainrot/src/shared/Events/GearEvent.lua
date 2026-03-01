local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GearEvent = {}

-- Event names
GearEvent.EventNames = {
	EquipGear = "EquipGear",
	UnequipGear = "UnequipGear",
	GearUpdate = "GearUpdate",
	RequestGearData = "RequestGearData",
}

-- Create or get RemoteEvents
if RunService:IsServer() then
	local eventsFolder = ReplicatedStorage:FindFirstChild("Events")
	if not eventsFolder then
		eventsFolder = Instance.new("Folder")
		eventsFolder.Name = "Events"
		eventsFolder.Parent = ReplicatedStorage
	end
	
	for _, eventName in pairs(GearEvent.EventNames) do
		if not eventsFolder:FindFirstChild(eventName) then
			local remoteEvent = Instance.new("RemoteEvent")
			remoteEvent.Name = eventName
			remoteEvent.Parent = eventsFolder
		end
	end
end

-- Get event by name
function GearEvent.GetEvent(eventName)
	local eventsFolder = ReplicatedStorage:WaitForChild("Events", 10)
	if eventsFolder then
		return eventsFolder:WaitForChild(eventName, 10)
	end
	return nil
end

-- Server: Fire to a specific player
function GearEvent.FireClient(eventName, player, ...)
	local event = GearEvent.GetEvent(eventName)
	if event then
		event:FireClient(player, ...)
	else
		warn("[GearEvent] Event not found: " .. eventName)
	end
end

-- Server: Fire to all players
function GearEvent.FireAllClients(eventName, ...)
	local event = GearEvent.GetEvent(eventName)
	if event then
		event:FireAllClients(...)
	else
		warn("[GearEvent] Event not found: " .. eventName)
	end
end

-- Client: Fire to server
function GearEvent.FireServer(eventName, ...)
	local event = GearEvent.GetEvent(eventName)
	if event then
		event:FireServer(...)
	else
		warn("[GearEvent] Event not found: " .. eventName)
	end
end

-- Connect to an event
function GearEvent.Connect(eventName, callback)
	local event = GearEvent.GetEvent(eventName)
	if event then
		if RunService:IsServer() then
			return event.OnServerEvent:Connect(callback)
		else
			return event.OnClientEvent:Connect(callback)
		end
	else
		warn("[GearEvent] Event not found: " .. eventName)
	end
	return nil
end

return GearEvent
