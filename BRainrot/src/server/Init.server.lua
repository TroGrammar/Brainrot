-- Server initialization script
-- This runs first to create RemoteEvents before clients need them

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Pre-create events on server startup
require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Events"):WaitForChild("ParcelEvent"))
require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Events"):WaitForChild("UIEvent"))

print("[Init] Server events initialized")
