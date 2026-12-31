local _, ns = ...
local L = ns.L

-- Window with the creature type and species groups of the enemies in raids and
-- dungeons, and the bonuses your worn gear has against them. A raid has one page
-- per boss and a last one for the other enemies, a dungeon a single one.
local WIDTH, PADDING, HEADER_HEIGHT = 300, 10, 38
local MAX_NEXT_BOSS_AGE = 3 * 60 * 60 -- seconds a saved next boss stays valid

local pages = {}
local bossPages = {} -- encounter ID -> index in pages
local firstPages = {} -- map ID, "raid" or "dungeon" -> index of its first page

local window, title, subtitle, body
local index = 1 -- the page shown in the window
local progress -- the page of the current boss, of the next one if known, or of the dungeon
local currentMapID -- the instance you are in, if it is a known one
local isBossFight = false
local fightName -- name of the current boss fight, as the game calls it

local function AddPage(kind, mapID, page)
    pages[#pages + 1] = page
    page.kind, page.mapID = kind, mapID
    firstPages[kind] = firstPages[kind] or #pages
    firstPages[mapID] = firstPages[mapID] or #pages
end

for _, mapID in ipairs(ns.raidOrder) do
    for _, boss in ipairs(ns.raids[mapID]) do
        AddPage("raid", mapID, { title = boss.name, enemies = boss.enemies, next = boss.next })
        bossPages[boss.id] = #pages
    end
    AddPage("raid", mapID, { title = L.OTHER_ENEMIES, enemyGroups = ns.raidTrash[mapID] })
end
for _, mapID in ipairs(ns.dungeonOrder) do
    AddPage("dungeon", mapID, { title = L.dungeons[mapID], enemyGroups = ns.dungeons[mapID] })
end

local function AddBonusLine(lines, creatureType, groups)
    local bonuses = ns.GetGearBonusText(creatureType, groups)
    if bonuses then lines[#lines + 1] = L.ENEMY_BONUSES:format(bonuses) end
end

local function AddRaidEnemy(lines, enemy)
    local name, creatureType, group = enemy[1], enemy[2], enemy[3]
    local groups = {}
    if group then groups[group] = true end
    if enemy.maybe then groups[enemy.maybe] = false end
    lines[#lines + 1] = L.RAID_ENEMY:format(
        name, ns.GetTypeText(L.creatureTypes[creatureType], creatureType, groups))
    AddBonusLine(lines, creatureType, groups)
end

local function AddDungeonEnemies(lines, entry)
    local creatureType, groups, names, unnamed = entry[1], entry[2], entry[3], entry[4]
    if unnamed then names = L.AND_MORE:format(names, unnamed) end
    lines[#lines + 1] = L.DUNGEON_ENEMIES:format(
        ns.GetTypeText(L.creatureTypes[creatureType], creatureType, groups), names)
    AddBonusLine(lines, creatureType, groups)
end

function ns.UpdateInstanceWindow()
    if not window:IsShown() then return end
    local page = pages[index]
    title:SetText(page.title)
    subtitle:SetText(page.kind == "raid" and L.raids[page.mapID] or L.DUNGEON)
    local lines = {}
    for _, enemy in ipairs(page.enemies or {}) do AddRaidEnemy(lines, enemy) end
    for _, entry in ipairs(page.enemyGroups or {}) do AddDungeonEnemies(lines, entry) end
    body:SetText(table.concat(lines, "\n"))
    window:SetHeight(HEADER_HEIGHT + body:GetStringHeight() + PADDING)
end

function ns.UpdateInstanceStyle()
    ns.SetTextStyle(body, ns.db.options.windowSize)
    ns.UpdateInstanceWindow()
end

-- Returns true or false, or nil if the game hides that too.
local function IsBoss(unit)
    local classification, level = UnitClassification(unit), UnitLevel(unit)
    if ns.IsSecret(classification) or ns.IsSecret(level) then return end
    return classification == "worldboss" or level == -1
end

-- Dungeon bosses often look like any other elite, so ask for the boss frame instead.
local function IsCurrentBoss(unit)
    local hasBoss = UnitExists("boss1")
    if ns.IsSecret(hasBoss) or not hasBoss then return end
    local isSame = UnitIsUnit(unit, "boss1")
    if not ns.IsSecret(isSame) then return isSame end
end

-- Most dungeon fights are named after their boss, so it can be looked up.
local function AddDungeonBoss(lines)
    if not fightName then return end
    for _, entry in ipairs(ns.dungeons[currentMapID] or {}) do
        if (", " .. entry[3] .. ", "):find(", " .. fightName .. ", ", 1, true) then
            AddDungeonEnemies(lines, { entry[1], entry[2], fightName })
            return
        end
    end
end

-- "Baelin Ashleaf (caster form)" and "Bandalar, Summit Guardian" -> the bare name
local function GetBareName(name)
    return (name:gsub(" %(.+%)$", ""):gsub(",.*$", ""))
end

local function AddNamedRaidEnemies(lines, page, name)
    for _, enemy in ipairs(page.enemies or {}) do
        if GetBareName(enemy[1]) == name then AddRaidEnemy(lines, enemy) end
    end
end

local function AddNamedGroups(lines, entries, name)
    for _, entry in ipairs(entries or {}) do
        for listed in entry[3]:gmatch("[^,]+") do
            listed = strtrim(listed)
            local start = listed:match("^(.+) %(all%)$")
            if GetBareName(listed) == name or start and name:sub(1, #start + 1) == start .. " " then
                AddDungeonEnemies(lines, { entry[1], entry[2], name })
                break
            end
        end
    end
end

-- Several bosses can have adds of the same name, so the current fight goes first.
local function AddEnemyByName(lines, name)
    name = GetBareName(name)
    AddNamedRaidEnemies(lines, pages[progress] or {}, name)
    if not lines[1] then
        AddNamedGroups(lines, ns.raidTrash[currentMapID] or ns.dungeons[currentMapID], name)
    end
    if lines[1] or isBossFight then return end
    for _, page in ipairs(pages) do
        if page.mapID == currentMapID then AddNamedRaidEnemies(lines, page, name) end
        if lines[1] then return end
    end
end

-- Tooltip lines about an enemy whose ID the game hides. If its name is hidden too,
-- only the boss, or the only kind of add in its fight, can be worked out.
function ns.GetEnemyLines(unit)
    local lines = {}
    if not currentMapID then return lines end
    local name = UnitName(unit)
    if not ns.IsSecret(name) and name then
        AddEnemyByName(lines, name)
        return lines
    end
    local page = pages[progress]
    if not page then return lines end
    if page.kind == "dungeon" then
        if IsCurrentBoss(unit) ~= false then AddDungeonBoss(lines) end
        return lines
    end

    local isBoss = IsBoss(unit)
    local bosses, adds = {}, {}
    for _, enemy in ipairs(page.enemies or {}) do
        table.insert(enemy.add and adds or bosses, enemy)
    end
    if isBoss ~= false then
        -- This may be any enemy on the way to the boss, so say who the lines are about.
        if isBoss == nil and not isBossFight then lines[1] = L.NEXT_BOSS end
        for _, enemy in ipairs(bosses) do AddRaidEnemy(lines, enemy) end
    end
    if not isBoss and isBossFight and #adds == 1 then AddRaidEnemy(lines, adds[1]) end
    return lines
end

-- Tooltip lines with every enemy it could be: the groups of this dungeon, or of the
-- current raid boss and, outside a boss fight, of the other enemies in the raid.
function ns.GetPossibleEnemies()
    local lines = {}
    if not currentMapID then return lines end
    local page = pages[progress] or {}
    for _, enemy in ipairs(page.enemies or {}) do AddRaidEnemy(lines, enemy) end
    local others = page.enemyGroups
    if not others and not isBossFight then others = ns.raidTrash[currentMapID] end
    for _, entry in ipairs(others or {}) do
        if next(entry[2]) then AddDungeonEnemies(lines, entry) end
    end
    return lines
end

local function ShowPage(newIndex)
    index = (newIndex - 1) % #pages + 1
    ns.UpdateInstanceWindow()
end

local function SetProgress(newIndex)
    progress = newIndex
    ShowPage(newIndex)
end

-- The next boss is saved, so a reload between two bosses doesn't forget it.
local function SaveNextBoss(encounterID)
    ns.db.nextBoss = encounterID and { id = encounterID, savedAt = time() } or nil
end

local function RestoreNextBoss(mapID)
    local saved = ns.db.nextBoss
    if not saved or time() - saved.savedAt > MAX_NEXT_BOSS_AGE then return end
    local bossPage = bossPages[saved.id]
    if bossPage and pages[bossPage].mapID == mapID then SetProgress(bossPage) end
end

-- kind is "raid" or "dungeon".
function ns.ToggleInstanceWindow(kind)
    local isOpen = window:IsShown() and pages[index].kind == kind
    window:SetShown(not isOpen)
    ShowPage(pages[index].kind == kind and index or firstPages[kind])
end

local function CreateArrow(direction, point, x)
    local button = CreateFrame("Button", nil, window)
    button:SetSize(24, 24)
    button:SetPoint(point, x, -6)
    local texture = "Interface\\Buttons\\UI-SpellbookIcon-" .. direction .. "Page-"
    button:SetNormalTexture(texture .. "Up")
    button:SetPushedTexture(texture .. "Down")
    button:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight", "ADD")
    return button
end

local function CreateWindow()
    window = CreateFrame("Frame", "AzerbiotaInstanceWindow", UIParent)
    window:SetSize(WIDTH, 100)
    window:SetMovable(true)
    window:SetClampedToScreen(true)
    window:EnableMouse(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", window.StartMoving)
    window:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, relativePoint, x, y = self:GetPoint(1)
        ns.db.windowPosition = { point = point, relativePoint = relativePoint, x = x, y = y }
    end)
    local position = ns.db.windowPosition
        or { point = "LEFT", relativePoint = "LEFT", x = 40, y = 100 }
    window:SetPoint(position.point, UIParent, position.relativePoint, position.x, position.y)

    local background = window:CreateTexture(nil, "BACKGROUND")
    background:SetAllPoints()
    background:SetColorTexture(0, 0, 0, 0.7)

    title = window:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOP", 0, -6)
    subtitle = window:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    subtitle:SetPoint("TOP", title, "BOTTOM", 0, -1)
    body = window:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    body:SetPoint("TOPLEFT", PADDING, -HEADER_HEIGHT)
    body:SetWidth(WIDTH - 2 * PADDING)
    body:SetJustifyH("LEFT")
    body:SetSpacing(2)
    ns.SetTextStyle(body, ns.db.options.windowSize)

    CreateArrow("Prev", "TOPLEFT", 6):SetScript("OnClick", function() ShowPage(index - 1) end)
    CreateArrow("Next", "TOPRIGHT", -30):SetScript("OnClick", function() ShowPage(index + 1) end)
    local close = CreateFrame("Button", nil, window, "UIPanelCloseButton")
    close:SetSize(24, 24)
    close:SetPoint("TOPRIGHT", -4, -6)
    close:SetScript("OnClick", function() window:Hide() end)
    window:Hide()
end

local handlers = {
    -- Also fires after a reload and when leaving the instance.
    PLAYER_ENTERING_WORLD = function()
        isBossFight, fightName = false, nil
        local mapID = select(8, GetInstanceInfo())
        if ns.IsSecret(mapID) or not firstPages[mapID] then mapID = nil end
        if mapID == currentMapID then return end
        currentMapID = mapID
        progress = nil
        if not mapID then return end
        ShowPage(firstPages[mapID])
        local raid = ns.raids[mapID]
        if not raid or #raid == 1 then
            progress = index
        else
            RestoreNextBoss(mapID)
        end
    end,
    ENCOUNTER_START = function(encounterID, name)
        isBossFight = true
        fightName = not ns.IsSecret(name) and name or nil
        if ns.IsSecret(encounterID) then return end
        if not bossPages[encounterID] then return end
        SaveNextBoss(encounterID)
        SetProgress(bossPages[encounterID])
    end,
    -- Moves on to the next boss if it is known, so there is time to change gear.
    ENCOUNTER_END = function(encounterID, _, _, _, success)
        isBossFight, fightName = false, nil
        if ns.IsSecret(encounterID) or ns.IsSecret(success) or success ~= 1 then return end
        local bossPage = pages[bossPages[encounterID]]
        if not bossPage then return end -- a dungeon boss
        progress = nil
        SaveNextBoss(bossPage.next)
        if bossPage.next then SetProgress(bossPages[bossPage.next]) end
    end,
}

function ns.InitInstances()
    CreateWindow()
    local frame = CreateFrame("Frame")
    for event in pairs(handlers) do frame:RegisterEvent(event) end
    frame:SetScript("OnEvent", function(_, event, ...) handlers[event](...) end)
end
