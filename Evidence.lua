local _, ns = ...
local L = ns.L

-- Database of damage checks: which creatures got the bonus of an effect that
-- hits a species group harder.
--
-- Both ns.db.evidence (your own checks) and ns.db.importedEvidence (received
-- from others) map NPC ID -> effect spell ID -> record:
--   species  species key, or nil if the model is unknown
--   bonus    number of checks where the bonus applied
--   normal   number of checks where it didn't
--   damage   damage per hit in the last check
local FORMAT = "AZBIO1"
local UNKNOWN = "-"
local MAX_COUNT = 999

local function GetRecord(records, npcID, spellID)
    records[npcID] = records[npcID] or {}
    records[npcID][spellID] = records[npcID][spellID] or { bonus = 0, normal = 0 }
    return records[npcID][spellID]
end

function ns.AddEvidence(npcID, name, species, spellID, hasBonus, damage)
    npcID = tonumber(npcID)
    local record = GetRecord(ns.db.evidence, npcID, spellID)
    local key = hasBonus and "bonus" or "normal"
    record[key] = math.min(record[key] + 1, MAX_COUNT)
    record.species = species or record.species
    record.damage = damage
    ns.db.npcNames[npcID] = name
end

-- Returns true or false when the checks agree on a side, else nil. A rare heavily
-- resisted hit can hide a bonus, so the majority decides.
local function Decide(bonus, normal)
    if bonus ~= normal then return bonus > normal end
end

local function HasGroup(effect, group)
    for _, effectGroup in ipairs(effect.groups) do
        if effectGroup == group then return true end
    end
    return false
end

-- The third value lists the groups the bonus could also come from. It is nil if
-- an effect for this group alone had the bonus.
local function CountChecks(effects, group)
    local bonus, normal = 0, 0
    local alternatives, isExact
    for spellID, record in pairs(effects) do
        local effect = ns.groupEffects[spellID]
        if effect and HasGroup(effect, group) then
            bonus = bonus + record.bonus
            normal = normal + record.normal
            if record.bonus > 0 then
                if effect.groups[2] then
                    alternatives = effect.groups
                else
                    isExact = true
                end
            end
        end
    end
    return bonus, normal, not isExact and alternatives or nil
end

-- Returns the verdict and, if other groups could explain the bonus, a list of all
-- groups that could.
function ns.GetNpcVerdict(records, npcID, group)
    local bonus, normal, alternatives = CountChecks(records[npcID] or {}, group)
    return Decide(bonus, normal), alternatives
end

function ns.GetSpeciesVerdict(records, species, group)
    local bonus, normal = 0, 0
    local alternatives, isExact
    for _, effects in pairs(records) do
        local sameSpecies = {}
        for spellID, record in pairs(effects) do
            if record.species == species then sameSpecies[spellID] = record end
        end
        local npcBonus, npcNormal, npcAlternatives = CountChecks(sameSpecies, group)
        bonus = bonus + npcBonus
        normal = normal + npcNormal
        alternatives = alternatives or npcAlternatives
        if npcBonus > 0 and not npcAlternatives then isExact = true end
    end
    return Decide(bonus, normal), not isExact and alternatives or nil
end

-- Taking the higher count instead of adding up keeps a check from being counted
-- again when it comes back through someone else's export.
local function Merge(records, npcID, spellID, incoming)
    local record = GetRecord(records, npcID, spellID)
    record.bonus = math.max(record.bonus, incoming.bonus)
    record.normal = math.max(record.normal, incoming.normal)
    record.species = record.species or incoming.species
    record.damage = record.damage or incoming.damage
end

local function GetAllEvidence()
    local all = {}
    for _, records in ipairs({ ns.db.evidence, ns.db.importedEvidence }) do
        for npcID, effects in pairs(records) do
            for spellID, record in pairs(effects) do
                Merge(all, npcID, spellID, record)
            end
        end
    end
    return all
end

-- Returns a text such as "Plant" or "Naga or Satyr".
function ns.GetEffectGroupsText(effect)
    local names = {}
    for _, group in ipairs(effect.groups) do names[#names + 1] = L.speciesGroups[group] end
    return table.concat(names, L.OR)
end

-- Calls func(npcID, spellID, record) in a stable order.
local function ForEachRecord(records, func)
    local npcIDs = {}
    for npcID in pairs(records) do npcIDs[#npcIDs + 1] = npcID end
    table.sort(npcIDs)
    for _, npcID in ipairs(npcIDs) do
        local spellIDs = {}
        for spellID in pairs(records[npcID]) do spellIDs[#spellIDs + 1] = spellID end
        table.sort(spellIDs)
        for _, spellID in ipairs(spellIDs) do
            func(npcID, spellID, records[npcID][spellID])
        end
    end
end

-- AZBIO1:<number of records>:<npc>,<spell>,<species>,<bonus>,<normal>,<damage>;...
function ns.ExportEvidence()
    local entries = {}
    ForEachRecord(GetAllEvidence(), function(npcID, spellID, record)
        entries[#entries + 1] = table.concat({
            npcID, spellID, record.species or UNKNOWN,
            record.bonus, record.normal, record.damage,
        }, ",")
    end)
    if entries[1] then
        return ("%s:%d:%s"):format(FORMAT, #entries, table.concat(entries, ";"))
    end
end

local function ParseEntry(entry)
    local npcID, spellID, species, bonus, normal, damage =
        entry:match("^(%d+),(%d+),([%u_%-]+),(%d+),(%d+),(%d+)$")
    if not npcID then return end
    npcID, spellID = tonumber(npcID), tonumber(spellID)
    bonus, normal, damage = tonumber(bonus), tonumber(normal), tonumber(damage)
    if bonus > MAX_COUNT or normal > MAX_COUNT or bonus + normal == 0 then return end
    -- Species or effects this version doesn't know come from a newer one.
    if not ns.groupEffects[spellID] then return end
    if species ~= UNKNOWN and not L.species[species] then return end
    return npcID, spellID, {
        species = species ~= UNKNOWN and species or nil,
        bonus = bonus, normal = normal, damage = damage,
    }
end

-- Returns the number of imported and skipped records, or nil if the text is
-- incomplete or not an export.
function ns.ImportEvidence(text)
    -- Chat programs may add line breaks to a long text.
    local count, body = text:gsub("%s", ""):match("^" .. FORMAT .. ":(%d+):(.+)$")
    if not count then return end
    local entries = {}
    for entry in body:gmatch("[^;]+") do entries[#entries + 1] = entry end
    if #entries ~= tonumber(count) then return end

    local imported = 0
    for _, entry in ipairs(entries) do
        local npcID, spellID, record = ParseEntry(entry)
        if npcID then
            Merge(ns.db.importedEvidence, npcID, spellID, record)
            imported = imported + 1
        end
    end
    return imported, #entries - imported
end

function ns.ListEvidence()
    local isEmpty = true
    for _, source in ipairs({
        { ns.db.evidence, L.OWN_CHECK },
        { ns.db.importedEvidence, L.IMPORTED_CHECK },
    }) do
        ForEachRecord(source[1], function(npcID, spellID, record)
            local effect = ns.groupEffects[spellID]
            if not effect then return end
            isEmpty = false
            ns.Print(L.EVIDENCE_LINE:format(
                source[2],
                ns.db.npcNames[npcID] or L.UNNAMED_NPC:format(npcID),
                L.species[record.species] or L.UNKNOWN_SPECIES,
                C_Spell.GetSpellName(spellID) or spellID,
                ns.GetEffectGroupsText(effect),
                record.bonus, record.bonus + record.normal))
        end)
    end
    if isEmpty then ns.Print(L.NO_EVIDENCE) end
end

function ns.InitEvidence()
    for _, key in ipairs({ "evidence", "importedEvidence", "npcNames" }) do
        ns.db[key] = ns.db[key] or {}
    end
end
