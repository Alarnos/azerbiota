local addonName, ns = ...
local L = ns.L

function ns.Print(message)
    print("|cff66cc99Azerbiota|r: " .. message)
end

local commands = {
    test = function() ns.RunProbe() end,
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
    ns.InitBiome()
end)
