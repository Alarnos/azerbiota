local _, ns = ...
local L = ns.L

local frame, text, background

-- Subzones are matched by their localized name, resolved from the area ID,
-- so the lookup works in every client language.
local function GetSubzoneBiome()
    local subzone = GetSubZoneText()
    if not subzone or subzone == "" then return end
    for areaID, biome in pairs(ns.areaBiomes) do
        if C_Map.GetAreaInfo(areaID) == subzone then
            return biome
        end
    end
end

local function GetZoneBiome()
    local mapID = C_Map.GetBestMapForUnit("player")
    -- Walk up from micro maps (caves, buildings) to the zone they belong to.
    while mapID and mapID > 0 do
        if ns.zoneBiomes[mapID] then
            return ns.zoneBiomes[mapID]
        end
        local info = C_Map.GetMapInfo(mapID)
        mapID = info and info.parentMapID
    end
end

function ns.GetBiome()
    return GetSubzoneBiome()
        or GetZoneBiome()
        or (IsInInstance() and "INSTANCE")
        or "UNKNOWN"
end

local function Update()
    local biome = ns.GetBiome()
    local color = ns.biomeColors[biome]
    text:SetText(L.biomes[biome])
    if color then
        text:SetTextColor(color[1], color[2], color[3])
    else
        text:SetTextColor(0.8, 0.8, 0.8)
    end
    frame:SetSize(math.max(text:GetStringWidth(), 40) + 12, 18)
end

local function ApplyPosition()
    frame:ClearAllPoints()
    local position = ns.db.position
    if position then
        frame:SetPoint(position.point, UIParent, position.relativePoint, position.x, position.y)
    else
        frame:SetPoint("TOP", Minimap, "BOTTOM", 0, -6)
    end
end

function ns.SetBiomeLocked(locked)
    frame:EnableMouse(not locked)
    background:SetShown(not locked)
    ns.Print(locked and L.LOCKED or L.UNLOCKED)
end

function ns.ResetBiomePosition()
    ns.db.position = nil
    ApplyPosition()
    ns.Print(L.RESET)
end

function ns.InitBiome()
    frame = CreateFrame("Frame", nil, UIParent)
    frame:SetSize(100, 18)
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:EnableMouse(false)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, relativePoint, x, y = self:GetPoint(1)
        ns.db.position = { point = point, relativePoint = relativePoint, x = x, y = y }
    end)

    background = frame:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints()
    background:SetColorTexture(0, 0, 0, 0.6)
    background:Hide()

    text = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    text:SetPoint("CENTER")

    ApplyPosition()

    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    frame:RegisterEvent("ZONE_CHANGED")
    frame:RegisterEvent("ZONE_CHANGED_INDOORS")
    frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    frame:SetScript("OnEvent", Update)
end
