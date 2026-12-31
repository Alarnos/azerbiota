local _, ns = ...
local L = ns.L

-- Finds the species groups of a creature, such as Plant. Damage checks decide; a
-- creature nobody has checked gets a guess from its model or name.

local groupsByWord = {} -- creature type -> word in a name -> list of groups
for _, entry in ipairs(ns.nameGroups) do
    for _, creatureType in ipairs(entry.types) do
        groupsByWord[creatureType] = groupsByWord[creatureType] or {}
        local words = groupsByWord[creatureType]
        for word in entry.words:gmatch("%a+") do
            words[word] = words[word] or {}
            table.insert(words[word], entry.group)
        end
    end
end

local function GuessFromName(name, creatureType)
    local guessed = {}
    local byWord = groupsByWord[creatureType] or {}
    for word in name:lower():gmatch("%a+") do
        -- The second form is the singular of a plural.
        for _, group in ipairs(byWord[word] or byWord[word:gsub("s$", "")] or {}) do
            guessed[group] = true
        end
    end
    return guessed
end

local function GuessFromSpecies(species)
    local guessed = {}
    for _, group in ipairs(ns.speciesGroups[species] or {}) do
        guessed[group] = true
    end
    return guessed
end

-- Returns true or false if this very NPC was checked, else nil. The second value
-- lists the groups that could explain the bonus if there are several.
local function GetNpcVerdict(npcID, group)
    local verdict, alternatives = ns.GetNpcVerdict(ns.db.evidence, npcID, group)
    if verdict == nil then
        verdict, alternatives = ns.GetNpcVerdict(ns.db.importedEvidence, npcID, group)
    end
    if verdict == nil and ns.npcGroups[npcID] == group then return true end
    return verdict, alternatives
end

local function GetSpeciesVerdict(species, group)
    if not species then return end
    local verdict, alternatives = ns.GetSpeciesVerdict(ns.db.evidence, species, group)
    if verdict == nil then
        verdict, alternatives = ns.GetSpeciesVerdict(ns.db.importedEvidence, species, group)
    end
    return verdict, alternatives
end

-- An effect against Naga and Satyrs doesn't tell which of them the creature is. The
-- guess decides then: returns true if it names only this group, false if it names
-- another one, nil if it names none or several.
local function IsGuessedAmong(alternatives, group, guessed)
    local count = 0
    for _, alternative in ipairs(alternatives) do
        if guessed[alternative] then count = count + 1 end
    end
    if count == 1 then return guessed[group] == true end
end

-- Returns a table of group -> true if confirmed, false if only likely. A group is
-- confirmed when this very NPC was checked, because not every creature that shares
-- a model has to be in the same group. species is nil if the model is unknown.
function ns.GetGroups(npcID, species, name, creatureType)
    npcID = tonumber(npcID)
    local guessed = species and GuessFromSpecies(species)
        or GuessFromName(name or "", creatureType)
    local groups = {}
    for _, group in ipairs(ns.groupOrder) do
        local isChecked = true
        local verdict, alternatives = GetNpcVerdict(npcID, group)
        if verdict == nil then
            isChecked = false
            verdict, alternatives = GetSpeciesVerdict(species, group)
        end
        if verdict == nil then
            if guessed[group] then groups[group] = false end
        elseif verdict then
            local isThisOne = true
            if alternatives then isThisOne = IsGuessedAmong(alternatives, group, guessed) end
            if isThisOne ~= false then groups[group] = isChecked and isThisOne == true end
        end
    end
    return groups
end

local function Colorize(text, color)
    if not color or not ns.db.options.familyColors then return text end
    return "|cff" .. color .. text .. "|r"
end

function ns.GetGroupName(group)
    return Colorize(L.speciesGroups[group], ns.groupColors[group])
end

-- Returns a text such as "Elemental, Plant (?)". Confirmed groups get a check mark.
-- name is the creature type in the player's language, creatureType its ID.
function ns.GetTypeText(name, creatureType, groups)
    local parts = { Colorize(name, ns.creatureTypeColors[creatureType]) }
    for _, group in ipairs(ns.groupOrder) do
        if groups[group] ~= nil then
            local mark = groups[group] and L.CONFIRMED or L.UNCONFIRMED
            parts[#parts + 1] = mark:format(ns.GetGroupName(group))
        end
    end
    return table.concat(parts, ", ")
end
