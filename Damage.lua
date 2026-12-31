local _, ns = ...
local L = ns.L

-- Checks on its own whether a creature really is in a species group such as Plant,
-- by looking at whether an effect that hits the group harder did so. Addons can't read single hits, but
-- the built-in damage meter shows the total per spell once combat ends, and
-- UNIT_COMBAT tells how many hits there were.
--
-- Only solo fights against a single target are used: otherwise some hits would
-- be missed and normal damage could look like a bonus.
local CURRENT_SESSION = Enum.DamageMeterSessionType.Current
local DAMAGE_TAKEN = Enum.DamageMeterType.EnemyDamageTaken
local READ_DELAY = 1
local MAX_READ_ATTEMPTS = 5
-- Room for buffs and debuffs that raise damage, and for the strongest criticals.
local DAMAGE_MARGIN = 1.25
-- A bonus hit can lose part of its damage to resistance.
local RESISTED = 0.75
local CRITICAL_MULTIPLIER = 2

local fight
local lastReport = { L.NO_FIGHT }

local function StartFight()
    fight = { hits = {}, criticals = {} }
    local npcID = ns.GetNpcID("target")
    if ns.IsSecret(npcID) or not npcID then return end
    local _, creatureType = UnitCreatureType("target")
    if ns.IsSecret(creatureType) then return end
    fight.npcID = npcID
    fight.creatureType = creatureType
    local name = UnitName("target")
    if not ns.IsSecret(name) then fight.name = name end
end

local function CountHit(action, flag, school)
    if ns.IsSecret(action) or ns.IsSecret(flag) or ns.IsSecret(school) then
        fight.unreadable = true
        return
    end
    if action ~= "WOUND" then return end
    local counts = flag == "CRITICAL" and fight.criticals or fight.hits
    counts[school] = (counts[school] or 0) + 1
end

-- Returns true if the bonus applied, false if it didn't, nil if unclear.
local function HasBonus(effect, amount, overkill, hits, criticals)
    local count = hits + criticals
    if count == 0 then return end
    if effect.exclusive then return true end
    local highestNormal = effect.max * DAMAGE_MARGIN * (hits + criticals * CRITICAL_MULTIPLIER)
    if amount > highestNormal then return true end
    -- A killing blow may be cut down to the health that was left.
    if overkill > 0 or amount < effect.min then return end
    -- Other spells of the same school may be counted too, so with several hits a
    -- low average proves nothing, unless all of it is less than one bonus hit.
    if count == 1 or amount < effect.min * effect.multiplier * RESISTED then return false end
end

-- Returns the spells that hit the only enemy of the fight, or a reason why they
-- can't be used. The second value is true if it is worth trying again.
local function ReadSpells(npcID)
    local session = C_DamageMeter.GetCombatSessionFromType(CURRENT_SESSION, DAMAGE_TAKEN)
    if ns.IsSecret(session) then return nil, true end
    local enemies = session and session.combatSources
    if ns.IsSecret(enemies) then return nil, true end
    if not enemies or not enemies[1] then return nil, false, L.NO_DAMAGE_DATA end
    if #enemies > 1 then return nil, false, L.SEVERAL_ENEMIES end

    local enemy = enemies[1]
    if ns.IsSecret(enemy.sourceCreatureID) or ns.IsSecret(enemy.sourceGUID) then
        return nil, true
    end
    if enemy.sourceCreatureID ~= tonumber(npcID) then return nil, false, L.NO_DAMAGE_DATA end

    local source = C_DamageMeter.GetCombatSessionSourceFromType(
        CURRENT_SESSION, DAMAGE_TAKEN, enemy.sourceGUID, enemy.sourceCreatureID)
    if ns.IsSecret(source) then return nil, true end
    local spells = source and source.combatSpells
    if ns.IsSecret(spells) then return nil, true end
    if not spells then return nil, false, L.NO_DAMAGE_DATA end
    for _, spell in ipairs(spells) do
        if ns.IsSecret(spell.spellID) or ns.IsSecret(spell.totalAmount)
            or ns.IsSecret(spell.overkillAmount) then
            return nil, true
        end
    end
    return spells
end

local function GetGroups(ended, species)
    return ns.GetGroups(ended.npcID, species, ended.name, ended.creatureType)
end

-- Tells the player only what the fight changed about the creature's family.
local function AnnounceChanges(ended, before, after)
    local name = ended.name or L.UNNAMED_NPC:format(ended.npcID)
    for _, group in ipairs(ns.groupOrder) do
        local text
        if after[group] and not before[group] then
            text = L.FAMILY_CONFIRMED
        elseif after[group] == false and before[group] == nil then
            text = L.FAMILY_LIKELY
        elseif after[group] == nil and before[group] ~= nil then
            text = L.FAMILY_WRONG
        end
        if text then ns.Print(text:format(name, ns.GetGroupName(group))) end
    end
end

local function Evaluate(ended, spells)
    local species = ns.GetKnownSpecies(ended.npcID)
    local before = GetGroups(ended, species)
    local report = {}
    for _, spell in ipairs(spells) do
        local effect = ns.groupEffects[spell.spellID]
        if effect and effect.alsoBoosts ~= ended.creatureType then
            local hits = ended.hits[effect.school] or 0
            local criticals = ended.criticals[effect.school] or 0
            local hasBonus = HasBonus(
                effect, spell.totalAmount, spell.overkillAmount, hits, criticals)
            local verdict = L.BONUS_UNCLEAR
            if hasBonus ~= nil then
                verdict = hasBonus and L.BONUS_FOUND or L.BONUS_MISSING
                ns.AddEvidence(ended.npcID, ended.name, species, spell.spellID, hasBonus,
                    math.floor(spell.totalAmount / (hits + criticals) + 0.5))
            end
            report[#report + 1] = L.DAMAGE_REPORT:format(
                C_Spell.GetSpellName(spell.spellID) or spell.spellID,
                species and L.species[species] or L.UNKNOWN_SPECIES,
                spell.totalAmount, hits + criticals, criticals,
                effect.min, effect.max,
                verdict:format(ns.GetEffectGroupsText(effect)))
        end
    end
    if not report[1] then
        lastReport = { L.NO_EFFECT }
        return
    end
    lastReport = report
    if ns.db.options.announce then
        AnnounceChanges(ended, before, GetGroups(ended, species))
    end
end

local function ReadFight(ended, attempt)
    C_Timer.After(READ_DELAY, function()
        -- A new fight replaces the session, so this one can't be read anymore.
        if InCombatLockdown() then
            lastReport = { L.NEXT_FIGHT_STARTED }
            return
        end
        local spells, retry, reason = ReadSpells(ended.npcID)
        if spells then
            Evaluate(ended, spells)
        elseif retry and attempt < MAX_READ_ATTEMPTS then
            ReadFight(ended, attempt + 1)
        else
            lastReport = { reason or L.DAMAGE_HIDDEN }
        end
    end)
end

local function EndFight()
    local ended = fight
    StartFight()
    if ended.unreadable then
        lastReport = { L.DAMAGE_HIDDEN }
    elseif ended.targetChanged then
        lastReport = { L.SEVERAL_TARGETS }
    elseif IsInGroup() then
        lastReport = { L.IN_GROUP }
    elseif not ended.npcID then
        lastReport = { L.NO_DAMAGE_DATA }
    else
        ReadFight(ended, 1)
    end
end

function ns.ReportDamage()
    for _, line in ipairs(lastReport) do
        ns.Print(line)
    end
end

function ns.InitDamage()
    StartFight()

    local frame = CreateFrame("Frame")
    frame:RegisterEvent("PLAYER_TARGET_CHANGED")
    frame:RegisterEvent("PLAYER_REGEN_ENABLED")
    frame:RegisterUnitEvent("UNIT_COMBAT", "target")
    frame:SetScript("OnEvent", function(_, event, _, ...)
        if event == "UNIT_COMBAT" then
            local action, flag, _, school = ...
            CountHit(action, flag, school)
        elseif event == "PLAYER_REGEN_ENABLED" then
            EndFight()
        elseif InCombatLockdown() then
            fight.targetChanged = true
        else
            StartFight()
        end
    end)
end
