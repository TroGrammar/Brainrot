local playersFolder = assert(script.Parent, "PlayerManager script must be under Players")
local playerManagerModule = playersFolder:WaitForChild("PlayerManagerModule") :: ModuleScript
local PlayerManager = require(playerManagerModule)

PlayerManager.Init()
