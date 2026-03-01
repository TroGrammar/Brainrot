local PlayerData = {}

-- Default data for new players
PlayerData.DefaultData = {
    -- Currencies
    Money = 100,
    Premium = 0,
    Tickets = 0,

    -- Upgrades
    BackpackLevel = 1,
    ShoesLevel = 1,

    -- Starter tools
    Tools = {
        ["basic bag"] = true,
        ["stick"] = true,
    },
    
    -- Parcel carrying state
    CarryingParcel = nil,
    
    -- Parcel storage slots (up to 10 slots on cyan rings)
    ParcelSlots = {
        [1] = nil,
        [2] = nil,
        [3] = nil,
        [4] = nil,
        [5] = nil,
        [6] = nil,
        [7] = nil,
        [8] = nil,
        [9] = nil,
        [10] = nil,
    },
    
    -- Unlocked brainrots
    Brainrots = {},
    
    -- Equipped gear (one per category)
    EquippedGear = {
        Backpack = nil,
        Shoes = nil,
        Gloves = nil,
    },
    
    -- Calculated gear stats (updated when gear changes)
    GearStats = {
        speedBonus = 0,
        carryBonus = 0,
        heavyResistance = 0,
        hazardResistance = 0,
        traitResistance = {},
    },
}

-- Deep copy utility
local function deepCopy(tbl)
    local copy = {}
    for k, v in pairs(tbl) do
        if type(v) == "table" then
            copy[k] = deepCopy(v)
        else
            copy[k] = v
        end
    end
    return copy
end

function PlayerData:GetDefaultData()
    return deepCopy(self.DefaultData)
end

return PlayerData
