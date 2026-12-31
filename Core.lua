local addonName, ns = ...
local L = ns.L

function ns.Print(message)
    print("|cff66cc99Azerbiota|r: " .. message)
end

-- Secret values can't be compared, concatenated or used as table keys.
function ns.IsSecret(value)
    return issecretvalue ~= nil and issecretvalue(value)
end

-- Returns nil for players and a secret value when the GUID is secret.
function ns.GetNpcID(unit)
    local guid = UnitGUID(unit)
    if ns.IsSecret(guid) or not guid then return guid end
    local kind, _, _, _, _, npcID = strsplit("-", guid)
    if kind == "Creature" or kind == "Vehicle" or kind == "Pet" then
        return npcID
    end
end

local commands = {
    test = function() ns.RunProbe() end,
    damage = function() ns.ReportDamage() end,
    raid = function() ns.ToggleInstanceWindow("raid") end,
    dungeon = function() ns.ToggleInstanceWindow("dungeon") end,
    list = function() ns.ListEvidence() end,
    export = function() ns.OpenExport() end,
    import = function() ns.OpenImport() end,
    options = function() ns.OpenOptions() end,
    unlock = function() ns.SetBiomeLocked(false) end,
    lock = function() ns.SetBiomeLocked(true) end,
    reset = function() ns.ResetBiomePosition() end,
}

SLASH_AZERBIOTA1 = "/azbio"
SLASH_AZERBIOTA2 = "/azerbiota"
SlashCmdList.AZERBIOTA = function(input)
    local command = commands[strtrim(input):lower()]
    if command then
        command()
        return
    end
    for _, line in ipairs(L.HELP) do
        ns.Print(line)
    end
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:SetScript("OnEvent", function(self, _, name)
    if name ~= addonName then return end
    self:UnregisterEvent("ADDON_LOADED")
    AzerbiotaDB = AzerbiotaDB or {}
    ns.db = AzerbiotaDB
    ns.InitOptionValues()
    ns.InitEvidence()
    ns.InitBiome()
    ns.InitSpecies()
    ns.InitBonuses()
    ns.InitInstances()
    ns.InitDamage()
    ns.InitOptionsWindow()
end)
