local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local module = {}
local initialized = false
local playerData = {}
local playerBases = {}
local availableBaseIndices = {}
local baseAssignedCallbacks = {}

local playersFolder = assert(script.Parent, "PlayerManagerModule must be parented under Players")
local serverFolder = assert(playersFolder.Parent, "Players folder must be parented under Server")
local dataFolder = serverFolder:WaitForChild("Data")
local dataStoreHandlerModule = dataFolder:WaitForChild("DataStoreHandler") :: ModuleScript
local playerDataModule = dataFolder:WaitForChild("PlayerData") :: ModuleScript

local DataStoreHandler = require(dataStoreHandlerModule)
local PlayerData = require(playerDataModule)

local function ensurePlayerBasesFolder()
    local folder = Workspace:FindFirstChild("PlayerBases")
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = "PlayerBases"
        folder.Parent = Workspace
    end
    return folder
end

local function assignBaseToPlayer(player)
    local basesFolder = Workspace:FindFirstChild("Bases")
    if not basesFolder then return nil end
    
    local playerBasesFolder = ensurePlayerBasesFolder()
    
    if #availableBaseIndices == 0 then
        for i = 1, 8 do
            local baseName = string.format("Base%02d", i)
            local base = basesFolder:FindFirstChild(baseName)
            if base then
                local alreadyUsed = false
                for _, info in pairs(playerBases) do
                    if info.baseIndex == i then
                        alreadyUsed = true
                        break
                    end
                end
                if not alreadyUsed then
                    table.insert(availableBaseIndices, i)
                end
            end
        end
    end
    
    if #availableBaseIndices == 0 then
        return nil
    end
    
    local baseIndex = table.remove(availableBaseIndices, 1)
    local baseName = string.format("Base%02d", baseIndex)
    local sourceBase = basesFolder:FindFirstChild(baseName)
    
    if not sourceBase then return nil end
    
    local playerBase = sourceBase:Clone()
    playerBase.Name = player.Name
    playerBase.Parent = playerBasesFolder
    
    local spawnLocation = playerBase:FindFirstChild("Spawn")
    if spawnLocation and spawnLocation:IsA("SpawnLocation") then
        spawnLocation.Neutral = true
        spawnLocation.Enabled = true
        spawnLocation.Transparency = 1
    end
    
    playerBases[player] = {
        base = playerBase,
        sourceBaseName = baseName,
        baseIndex = baseIndex,
    }
    
    local function teleportToBase(character)
        task.wait(0.1)
        local rootPart = character:WaitForChild("HumanoidRootPart", 5)
        if rootPart and playerBases[player] then
            local spawn = playerBases[player].base:FindFirstChild("Spawn")
            if spawn then
                rootPart.CFrame = spawn.CFrame + Vector3.new(0, 3, 0)
            end
        end
    end
    
    if player.Character then
        teleportToBase(player.Character)
    end
    
    player.CharacterAdded:Connect(teleportToBase)
    
    return playerBase
end

local function releasePlayerBase(player)
    local baseInfo = playerBases[player]
    if baseInfo then
        if baseInfo.base and baseInfo.base.Parent then
            baseInfo.base:Destroy()
        end
        table.insert(availableBaseIndices, baseInfo.baseIndex)
        playerBases[player] = nil
    end
end

local function grantStarterTools(player, data)
    local toolsFolder = ServerStorage:FindFirstChild("Tools")
    if not toolsFolder then
        warn("[PlayerManager] ServerStorage.Tools is missing. Create Tool instances named 'stick' and 'basic bag'.")
        return
    end

    for toolName, owned in pairs(data.Tools or {}) do
        if owned == true then
            local toolInstance = toolsFolder:FindFirstChild(toolName)
            if toolInstance and toolInstance:IsA("Tool") then
                local clone = toolInstance:Clone()
                clone.Parent = player:WaitForChild("Backpack")
            else
                warn(string.format("[PlayerManager] Missing Tool '%s' under ServerStorage.Tools", toolName))
            end
        end
    end
end

local function onPlayerAdded(player)
    local loadedData = DataStoreHandler:Load(player)
    if type(loadedData) ~= "table" then
        loadedData = PlayerData:GetDefaultData()
    end

    playerData[player] = loadedData
    grantStarterTools(player, loadedData)
    
    task.delay(1, function()
        local base = assignBaseToPlayer(player)
        if base then
            for _, callback in ipairs(baseAssignedCallbacks) do
                task.spawn(callback, player, loadedData, base)
            end
        end
    end)
end

local function onPlayerRemoving(player)
    local data = playerData[player]
    if data then
        data.CarryingParcel = nil
        DataStoreHandler:Save(player, data)
        playerData[player] = nil
    end
    
    releasePlayerBase(player)
end

-- Save all players (used for auto-save and BindToClose)
local function saveAllPlayers()
    for player, data in pairs(playerData) do
        if data then
            data.CarryingParcel = nil
            DataStoreHandler:Save(player, data)
        end
    end
end

function module.Init()
    if initialized then
        return
    end

    initialized = true

    Players.PlayerAdded:Connect(onPlayerAdded)
    Players.PlayerRemoving:Connect(onPlayerRemoving)

    -- Save all data when server shuts down (critical for Studio "Stop" button)
    game:BindToClose(function()
        saveAllPlayers()
    end)

    -- Auto-save every 60 seconds
    task.spawn(function()
        while true do
            task.wait(60)
            for player, data in pairs(playerData) do
                if data and player.Parent then
                    local dataCopy = data
                    task.spawn(function()
                        DataStoreHandler:Save(player, dataCopy)
                    end)
                end
            end
        end
    end)

    for _, player in ipairs(Players:GetPlayers()) do
        task.spawn(onPlayerAdded, player)
    end
end

function module.GetPlayerDataTable()
    return playerData
end

function module.GetPlayerBase(player)
    local baseInfo = playerBases[player]
    if baseInfo then
        return baseInfo.base
    end
    return nil
end

function module.OnBaseAssigned(callback)
    table.insert(baseAssignedCallbacks, callback)
end

return module
