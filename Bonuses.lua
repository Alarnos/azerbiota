local _, ns = ...
local L = ns.L

-- Works out which bonuses of your worn gear apply to a unit.
local KINDS = { "ATTACK_POWER", "SPELL_DAMAGE", "DAMAGE", "DAMAGE_PERCENT" }

-- Item stats such as ITEM_MOD_ATTACK_POWER_VS_UNDEAD_SHORT -> kind and creature type.
local versusStats = {}
for creatureType, name in pairs({
    [1] = "BEAST", [2] = "DRAGONKIN", [3] = "DEMON", [4] = "ELEMENTAL",
    [5] = "GIANT", [6] = "UNDEAD", [7] = "HUMANOID", [9] = "MECHANICAL",
}) do
    for _, kind in ipairs({ "ATTACK_POWER", "SPELL_DAMAGE" }) do
        versusStats[("ITEM_MOD_%s_VS_%s_SHORT"):format(kind, name)] =
            { kind = kind, against = creatureType }
    end
end

local gear -- cached until the gear changes: amounts by creature type and kind, multipliers

local function AddAmount(amounts, creatureType, kind, amount)
    amounts[creatureType] = amounts[creatureType] or {}
    amounts[creatureType][kind] = (amounts[creatureType][kind] or 0) + amount
end

local function AddBonuses(amounts, bonuses, setPieces)
    for _, bonus in ipairs(bonuses or {}) do
        if not bonus.pieces or setPieces >= bonus.pieces then
            AddAmount(amounts, bonus.against, bonus.kind, bonus.amount)
        end
    end
end

-- The second value is false if the game hasn't loaded an item yet.
local function ReadGear()
    local amounts, multipliers, setPieces = {}, {}, {}
    local isComplete = true
    for slot = INVSLOT_FIRST_EQUIPPED, INVSLOT_LAST_EQUIPPED do
        local link = GetInventoryItemLink("player", slot)
        if link then
            local itemID, enchantID = link:match("item:(%d+):(%d*)")
            itemID, enchantID = tonumber(itemID), tonumber(enchantID)
            local stats = C_Item.GetItemStats(link)
            if not stats then isComplete = false end
            for stat, amount in pairs(stats or {}) do
                local versus = versusStats[stat]
                if versus then AddAmount(amounts, versus.against, versus.kind, amount) end
            end
            AddBonuses(amounts, ns.itemBonuses[itemID])
            AddBonuses(amounts, ns.enchantBonuses[enchantID])
            multipliers[#multipliers + 1] = ns.itemMultipliers[itemID]
            local setID = select(16, C_Item.GetItemInfo(link))
            if setID then setPieces[setID] = (setPieces[setID] or 0) + 1 end
        end
    end
    for setID, pieces in pairs(setPieces) do
        AddBonuses(amounts, ns.setBonuses[setID], pieces)
    end
    return { amounts = amounts, multipliers = multipliers }, isComplete
end

local function GetGear()
    if gear then return gear end
    local current, isComplete = ReadGear()
    if isComplete then gear = current end
    return current
end

-- Returns a text such as "+30 Attack Power, x3 Rotcleaver", or nil if no bonus
-- applies. groups are its species groups, as returned by ns.GetGroups.
function ns.GetGearBonusText(creatureType, groups)
    local current = GetGear()
    local parts = {}
    local amounts = current.amounts[creatureType] or {}
    for _, kind in ipairs(KINDS) do
        if amounts[kind] then
            parts[#parts + 1] = L.bonuses[kind]:format(amounts[kind])
        end
    end
    for _, effect in ipairs(current.multipliers) do
        local isCertain = effect.types and effect.types[creatureType]
            or groups[effect.group or ""]
        if isCertain ~= nil then
            local text = L.MULTIPLIER:format(
                effect.multiplier, C_Spell.GetSpellName(effect.spell) or effect.spell)
            parts[#parts + 1] = isCertain and text or L.UNCONFIRMED:format(text)
        end
    end
    if parts[1] then return table.concat(parts, ", ") end
end

function ns.GetBonusText(unit, groups)
    local canAttack = UnitCanAttack("player", unit)
    if ns.IsSecret(canAttack) or not canAttack then return end
    local _, creatureType = UnitCreatureType(unit)
    if ns.IsSecret(creatureType) then return end
    return ns.GetGearBonusText(creatureType, groups)
end

function ns.InitBonuses()
    local frame = CreateFrame("Frame")
    frame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    frame:SetScript("OnEvent", function()
        gear = nil
        ns.UpdateTargetText()
        ns.UpdateInstanceWindow()
    end)
end
