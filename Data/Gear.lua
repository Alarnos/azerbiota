local _, ns = ...

-- Gear bonuses against creature types that the item stats don't include, from
-- build 1.60.1. Creature types are the IDs returned by UnitCreatureType.
local BEAST, DRAGONKIN, DEMON, ELEMENTAL, GIANT, UNDEAD, HUMANOID, MECHANICAL =
    1, 2, 3, 4, 5, 6, 7, 9

-- Item ID -> bonuses while worn
ns.itemBonuses = {
    [13209] = { { kind = "ATTACK_POWER", amount = 78, against = UNDEAD } },
    [18467] = { { kind = "SPELL_DAMAGE", amount = 18, against = DEMON } },
    [18471] = { { kind = "SPELL_DAMAGE", amount = 18, against = DEMON } },
    [18537] = { { kind = "ATTACK_POWER", amount = 30, against = MECHANICAL } },
    [19812] = { { kind = "SPELL_DAMAGE", amount = 46, against = UNDEAD } },
    [209678] = { { kind = "DAMAGE", amount = 4, against = BEAST } },
    [249397] = { { kind = "DAMAGE_PERCENT", amount = 1, against = UNDEAD } },
    [273817] = { { kind = "ATTACK_POWER", amount = 12, against = UNDEAD } },
}

-- Enchantment ID -> bonuses
ns.enchantBonuses = {
    [31] = { { kind = "DAMAGE", amount = 2, against = BEAST } },
    [188] = { { kind = "DAMAGE", amount = 2, against = BEAST } },
    [189] = { { kind = "DAMAGE", amount = 4, against = BEAST } },
    [190] = { { kind = "DAMAGE", amount = 6, against = BEAST } },
    [191] = { { kind = "DAMAGE", amount = 8, against = BEAST } },
    [192] = { { kind = "DAMAGE", amount = 10, against = BEAST } },
    [193] = { { kind = "DAMAGE", amount = 12, against = BEAST } },
    [194] = { { kind = "DAMAGE", amount = 14, against = BEAST } },
    [249] = { { kind = "DAMAGE", amount = 2, against = BEAST } },
    [853] = { { kind = "DAMAGE", amount = 6, against = BEAST } },
    [854] = { { kind = "DAMAGE", amount = 6, against = ELEMENTAL } },
    [2684] = { { kind = "ATTACK_POWER", amount = 99, against = UNDEAD } },
    [2685] = { { kind = "SPELL_DAMAGE", amount = 58, against = UNDEAD } },
    [7896] = { { kind = "ATTACK_POWER", amount = 198, against = UNDEAD } },
}

-- Item set ID -> bonuses that need a number of worn pieces
ns.setBonuses = {
    [161] = { { kind = "ATTACK_POWER", amount = 15, against = HUMANOID, pieces = 3 } },
    [163] = { { kind = "ATTACK_POWER", amount = 30, against = UNDEAD, pieces = 3 } },
    [241] = { { kind = "SPELL_DAMAGE", amount = 53, against = DRAGONKIN, pieces = 2 } },
    [261] = { { kind = "ATTACK_POWER", amount = 30, against = HUMANOID, pieces = 2 } },
    [533] = { { kind = "DAMAGE_PERCENT", amount = 2, against = UNDEAD, pieces = 3 } },
    [534] = { { kind = "DAMAGE_PERCENT", amount = 2, against = UNDEAD, pieces = 3 } },
    [535] = { { kind = "DAMAGE_PERCENT", amount = 2, against = UNDEAD, pieces = 3 } },
    [536] = { { kind = "DAMAGE_PERCENT", amount = 2, against = UNDEAD, pieces = 3 } },
    [2098] = { { kind = "SPELL_DAMAGE", amount = 21, against = ELEMENTAL, pieces = 4 } },
    [2099] = { { kind = "ATTACK_POWER", amount = 36, against = HUMANOID, pieces = 4 } },
    [2100] = { { kind = "SPELL_DAMAGE", amount = 21, against = DEMON, pieces = 4 } },
    [2101] = { { kind = "ATTACK_POWER", amount = 36, against = BEAST, pieces = 4 } },
    [2102] = { { kind = "ATTACK_POWER", amount = 36, against = HUMANOID, pieces = 4 } },
    [2105] = { { kind = "SPELL_DAMAGE", amount = 21, against = UNDEAD, pieces = 4 } },
    [2106] = { { kind = "ATTACK_POWER", amount = 36, against = UNDEAD, pieces = 4 } },
    [2110] = { { kind = "ATTACK_POWER", amount = 36, against = ELEMENTAL, pieces = 4 } },
    [2111] = { { kind = "SPELL_DAMAGE", amount = 21, against = ELEMENTAL, pieces = 4 } },
    [2114] = { { kind = "SPELL_DAMAGE", amount = 21, against = DEMON, pieces = 4 } },
    [2115] = { { kind = "ATTACK_POWER", amount = 36, against = DEMON, pieces = 4 } },
}

-- Item ID -> effect that deals several times its damage to some creatures.
-- types are official creature types; group is a species group (Data/Groups.lua).
ns.itemMultipliers = {
    [744] = { spell = 12257, multiplier = 2, types = { [UNDEAD] = true }, group = "PLANT" }, -- Breath of Fire: Plants, and Undead as measured in logs
    [10727] = { spell = 13183, multiplier = 2, types = { [BEAST] = true } }, -- Goblin Dragon Gun: Beasts
    [10758] = { spell = 1293787, multiplier = 3, types = { [UNDEAD] = true }, group = "SWINE" }, -- Holy Cleaver: Undead and Swine
    [10805] = { spell = 1299869, multiplier = 3, types = { [UNDEAD] = true } }, -- Corpse Eater: Undead
    [11750] = { spell = 1300781, multiplier = 3, group = "PLANT" }, -- Ignition: Plants
    [11920] = { spell = 16414, multiplier = 2, types = { [UNDEAD] = true } }, -- Drain Life: Undead
    [12463] = { spell = 14118, multiplier = 2, types = { [DRAGONKIN] = true } }, -- Rend: Dragonkin
    [13171] = { spell = 17283, multiplier = 2, group = "PLANT" }, -- Smokey's Lighter: Plants
    [13382] = { spell = 6251, multiplier = 2, types = { [UNDEAD] = true } }, -- Summon Scarlet Cannon: Undead enemies
    [18498] = { spell = 1302344, multiplier = 3, group = "PLANT" }, -- Hedgecutter: Plants
    [18538] = { spell = 1302354, multiplier = 3, group = "PLANT" }, -- Treant Slayer: Plants
    [227941] = { spell = 16414, multiplier = 2, types = { [UNDEAD] = true } }, -- Drain Life: Undead
    [274265] = { spell = 1293518, multiplier = 3, group = "PLANT" }, -- Grass Killer: Plants
    [274270] = { spell = 1293568, multiplier = 3, group = "PLANT" }, -- Grass Killer: Plants
    [274271] = { spell = 1293518, multiplier = 3, group = "PLANT" }, -- Grass Killer: Plants
    [274609] = { spell = 1295039, multiplier = 2, types = { [BEAST] = true }, group = "SERPENTINE" }, -- Serpentbane: Beast and Serpentine targets
    [274759] = { spell = 1295270, multiplier = 2, group = "PLANT" }, -- Prototype Pathcarver: Plants
    [276419] = { spell = 1299631, multiplier = 2, types = { [UNDEAD] = true } }, -- Smite: Undead
    [278217] = { spell = 1306622, multiplier = 3, types = { [UNDEAD] = true }, group = "PLANT" }, -- Rotcleaver: Plants and Undead
    [278229] = { spell = 1307315, multiplier = 3, types = { [UNDEAD] = true } }, -- Soulrip: Undead
    [278461] = { spell = 1307696, multiplier = 3, types = { [DRAGONKIN] = true }, group = "WINGED" }, -- Skyshatter: Dragonkin and Winged enemies
    [280206] = { spell = 1307940, multiplier = 3, types = { [DEMON] = true, [UNDEAD] = true } }, -- Light in the Dark: Undead and Demons
}
