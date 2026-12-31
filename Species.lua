local _, ns = ...
local L = ns.L

local modelSpecies = {} -- model file ID -> species key
for species, files in pairs(ns.speciesModels) do
    for _, file in ipairs(files) do
        modelSpecies[file] = species
    end
end

local knownSpecies = {} -- NPC ID -> species key, filled in during the session

local function GetReadableNpcID(unit)
    local npcID = ns.GetNpcID(unit)
    if not ns.IsSecret(npcID) then return npcID end
end

function ns.GetKnownSpecies(npcID)
    return knownSpecies[npcID]
end

-- Models load asynchronously. onLoaded is also called if the model belongs to no
-- species we know.
local function CreateDetector(onLoaded)
    local pendingID
    -- Models only load while shown, so the frame is transparent, not hidden.
    local model = CreateFrame("PlayerModel", nil, UIParent)
    model:SetSize(1, 1)
    model:SetPoint("BOTTOMLEFT")
    model:SetAlpha(0)
    model:Hide()
    model:SetScript("OnModelLoaded", function(self)
        if not pendingID then return end
        local file = self:GetModelFileID()
        if ns.IsSecret(file) or not file then return end
        local npcID = pendingID
        pendingID = nil
        self:Hide()
        knownSpecies[npcID] = modelSpecies[file]
        onLoaded(npcID)
    end)

    return function(unit, npcID)
        pendingID = nil
        model:Show()
        model:ClearModel()
        pendingID = npcID
        if not pcall(model.SetUnit, model, unit) then
            pendingID = nil
            model:Hide()
        end
    end
end

-- Returns the groups of a unit whose NPC ID is readable.
local function GetUnitGroups(unit, npcID)
    local name = UnitName(unit)
    local _, creatureType = UnitCreatureType(unit)
    if ns.IsSecret(name) or ns.IsSecret(creatureType) then return {} end
    return ns.GetGroups(npcID, knownSpecies[npcID], name, creatureType)
end

local function InitTooltip()
    local waitingID -- NPC whose lines wait for its model

    local function AddLines(npcID)
        local groups = GetUnitGroups("mouseover", npcID)
        local typeName, creatureType = UnitCreatureType("mouseover")
        if ns.db.options.showFamily and not ns.IsSecret(typeName) and typeName then
            GameTooltip:AddLine(
                L.FAMILY:format(ns.GetTypeText(typeName, creatureType, groups)), 1, 1, 1)
        end
        local bonuses = ns.db.options.showBonuses and ns.GetBonusText("mouseover", groups)
        if bonuses then GameTooltip:AddLine(L.BONUSES:format(bonuses), 0.10, 1.00, 0.10) end
    end

    local detect = CreateDetector(function(npcID)
        if waitingID ~= npcID or not GameTooltip:IsShown() then return end
        if GetReadableNpcID("mouseover") ~= npcID then return end
        waitingID = nil
        AddLines(npcID)
        GameTooltip:Show() -- resize to fit the new lines
    end)

    GameTooltip:HookScript("OnTooltipCleared", function()
        waitingID = nil
    end)
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(tooltip)
        if tooltip ~= GameTooltip then return end
        local npcID = ns.GetNpcID("mouseover")
        if ns.IsSecret(npcID) then
            local canAttack = UnitCanAttack("player", "mouseover")
            if not ns.IsSecret(canAttack) and not canAttack then return end
            local lines = ns.db.options.listPossibleEnemies and ns.GetPossibleEnemies()
                or ns.GetEnemyLines("mouseover")
            for _, line in ipairs(lines) do
                GameTooltip:AddLine(line, 1, 1, 1, true)
            end
            return
        end
        if not npcID then return end -- a player
        if knownSpecies[npcID] then
            AddLines(npcID)
        else
            waitingID = npcID
            detect("mouseover", npcID)
        end
    end)
end

local function InitTargetText()
    local frame = CreateFrame("Frame", nil, TargetFrame)
    local content = TargetFrame.TargetFrameContent
    local main = content and content.TargetFrameContentMain
    local nameBar = main and main.ReputationColor

    local bonusText = frame:CreateFontString(nil, "OVERLAY", "GameFontGreenSmall")
    if nameBar then
        bonusText:SetPoint("BOTTOM", nameBar, "TOP", 0, 3)
    else
        bonusText:SetPoint("BOTTOM", TargetFrame, "TOP", 0, 0)
    end

    local detect = CreateDetector(function(npcID)
        if knownSpecies[npcID] and GetReadableNpcID("target") == npcID then ns.UpdateTargetText() end
    end)

    function ns.UpdateTargetText()
        local npcID = GetReadableNpcID("target")
        local groups = npcID and GetUnitGroups("target", npcID) or {}
        bonusText:SetText(ns.GetBonusText("target", groups) or "")
        -- Bonuses against species groups and damage checks need the species.
        if npcID and not knownSpecies[npcID] then detect("target", npcID) end
    end

    function ns.UpdateTargetStyle()
        ns.SetTextStyle(bonusText, ns.db.options.targetSize)
        frame:SetShown(ns.db.options.showTargetText)
    end
    ns.UpdateTargetStyle()

    frame:RegisterEvent("PLAYER_TARGET_CHANGED")
    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    frame:SetScript("OnEvent", ns.UpdateTargetText)
end

function ns.InitSpecies()
    InitTooltip()
    InitTargetText()
end
