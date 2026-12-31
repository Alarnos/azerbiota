local _, ns = ...
local L = ns.L

local COORDS_CVAR = "minimapShowPlayerCoords"
local UNLOCKED_BACKGROUND = 0.8

local frame, text, background

local zonesByName, subzonesByName

-- The game only tells us the localized name of the current area, so resolve
-- the names from the area IDs. This works in every client language.
local function IndexByName(biomesByArea)
    local byName = {}
    for areaID, biomes in pairs(biomesByArea) do
        local name = C_Map.GetAreaInfo(areaID)
        if name then byName[name] = biomes end
    end
    return byName
end

-- An area can have several biomes, and a subzone adds its own to the zone's.
-- Zones and subzones are kept apart because a dungeon and the subzone outside
-- its entrance often share a name.
function ns.GetBiomes()
    zonesByName = zonesByName or IndexByName(ns.zoneBiomes)
    subzonesByName = subzonesByName or IndexByName(ns.subzoneBiomes)
    local found = {}
    for _, biome in ipairs(zonesByName[GetRealZoneText()] or {}) do
        found[biome] = true
    end
    for _, biome in ipairs(subzonesByName[GetSubZoneText()] or {}) do
        found[biome] = true
    end
    local biomes = {}
    for _, biome in ipairs(ns.biomeOrder) do
        if found[biome] then
            table.insert(biomes, biome)
        end
    end
    return biomes
end

local function Update()
    local names = {}
    for _, biome in ipairs(ns.GetBiomes()) do
        local name = L.biomes[biome]
        if ns.db.options.biomeColors then
            name = "|cff" .. ns.biomeColors[biome] .. name .. "|r"
        end
        table.insert(names, name)
    end
    text:SetText(#names > 0 and table.concat(names, ", ") or L.NO_BIOME)
    frame:SetSize(math.max(text:GetStringWidth(), 40) + 12, text:GetStringHeight() + 6)
end

-- The game's own coordinates sit right under the minimap, so go below them
-- while they are turned on.
local function GetDefaultAnchor()
    local container = MinimapCluster and MinimapCluster.MinimapContainer
    local coords = container and container.PlayerCoords
    if coords and GetCVarBool(COORDS_CVAR) then
        return coords, -2
    end
    return Minimap, -6
end

local function ApplyPosition()
    frame:ClearAllPoints()
    local position = ns.db.position
    if position then
        frame:SetPoint(position.point, UIParent, position.relativePoint, position.x, position.y)
    else
        local anchor, offset = GetDefaultAnchor()
        frame:SetPoint("TOP", anchor, "BOTTOM", 0, offset)
    end
end

local function ApplyStyle()
    local options = ns.db.options
    ns.SetTextStyle(text, options.biomeSize)
    text:SetWidth(options.biomeWidth)
    -- While unlocked, show where to drag, even if the text is hidden.
    frame:EnableMouse(not options.biomeLocked)
    frame:SetShown(options.showBiome or not options.biomeLocked)
    background:SetColorTexture(0, 0, 0,
        options.biomeLocked and options.biomeBackground / 100 or UNLOCKED_BACKGROUND)
end

function ns.UpdateBiomeStyle()
    ApplyStyle()
    Update()
end

function ns.SetBiomeLocked(locked)
    ns.SetOption("biomeLocked", locked)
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
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, relativePoint, x, y = self:GetPoint(1)
        ns.db.position = { point = point, relativePoint = relativePoint, x = x, y = y }
    end)

    background = frame:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints()

    text = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    text:SetTextColor(1, 1, 1)
    text:SetPoint("CENTER")
    text:SetWordWrap(true)

    ApplyPosition()
    ApplyStyle()

    frame:RegisterEvent("PLAYER_ENTERING_WORLD")
    frame:RegisterEvent("ZONE_CHANGED")
    frame:RegisterEvent("ZONE_CHANGED_INDOORS")
    frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
    frame:RegisterEvent("CVAR_UPDATE")
    frame:SetScript("OnEvent", function(_, event, name)
        if event ~= "CVAR_UPDATE" then
            Update()
        elseif name == COORDS_CVAR then
            ApplyPosition()
        end
    end)
end
