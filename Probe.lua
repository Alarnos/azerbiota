local _, ns = ...
local L = ns.L

-- Diagnostic for /azbio test: reports which target data addons may read.
local MODEL_LOAD_DELAY = 0.5

local model

local function Describe(ok, value)
    if not ok then return L.ERROR end
    if ns.IsSecret(value) then return L.SECRET end
    if value == nil then return L.NONE end
    return tostring(value)
end

local function Report(label, func, ...)
    ns.Print(label .. ": " .. Describe(pcall(func, ...)))
end

local function ReportModel()
    Report("Model file", model.GetModelFileID, model)
    Report("Display ID", model.GetDisplayInfo, model)
    model:Hide()
end

function ns.RunProbe()
    local exists = UnitExists("target")
    if not ns.IsSecret(exists) and not exists then
        ns.Print(L.NO_TARGET)
        return
    end

    Report("In combat", InCombatLockdown)
    Report("In instance", IsInInstance)
    Report("Map ID", C_Map.GetBestMapForUnit, "player")
    Report("Name", UnitName, "target")
    Report("Classification", UnitClassification, "target")
    Report("Level", UnitLevel, "target")
    Report("Can attack", UnitCanAttack, "player", "target")
    Report("Is player", UnitIsPlayer, "target")
    Report("Type", UnitCreatureType, "target")
    Report("Family", UnitCreatureFamily, "target")
    Report("Race", UnitRace, "target")
    Report("NPC ID", ns.GetNpcID, "target")

    if not model then
        -- Models only load while shown, so keep it shown but transparent.
        model = CreateFrame("PlayerModel", nil, UIParent)
        model:SetSize(1, 1)
        model:SetPoint("BOTTOMLEFT")
        model:SetAlpha(0)
        model:SetScript("OnEvent", function(self)
            self.targetChanged = true
        end)
        model:RegisterEvent("PLAYER_TARGET_CHANGED")
    end
    model.targetChanged = false
    model:Show()
    pcall(model.ClearModel, model)
    if not pcall(model.SetUnit, model, "target") then
        ns.Print("Model: " .. L.ERROR)
        model:Hide()
        return
    end
    C_Timer.After(MODEL_LOAD_DELAY, function()
        if model.targetChanged then
            ns.Print(L.TARGET_CHANGED)
            model:Hide()
            return
        end
        ReportModel()
    end)
end
