local _, ns = ...

-- Damage spells that hit species groups harder, from build 1.60.1. Their damage
-- is fixed (no spell or attack power scaling), so the amount alone shows whether
-- the bonus applied. Physical ones are left out because armor lowers them, and
-- so are those whose damage is split or changes from hit to hit.
-- groups: with several, a bonus only proves that the creature is in one of them.
-- min, max: damage of a normal hit, or of a tick
-- school: the spell's school mask
-- alsoBoosts: a creature type ID that gets the same bonus, so hits on it prove
--   nothing about the group
-- exclusive: only ever hits this group, so any damage proves it
local FIRE, HOLYFIRE, NATURE, HOLYSTORM, SHADOW, ARCANE = 4, 6, 8, 10, 32, 64
local HOLY = 2
local DRAGONKIN, UNDEAD = 2, 6

ns.groupEffects = {
    [1302354] = { groups = { "PLANT" }, min = 138, max = 212, multiplier = 3, school = FIRE }, -- Treant's Bane
    [1306622] = { groups = { "PLANT" }, min = 105, max = 147, multiplier = 3, school = NATURE, alsoBoosts = UNDEAD }, -- Wyr'raendor, the Rotcleaver
    [1293518] = { groups = { "PLANT" }, min = 50, max = 76, multiplier = 3, school = NATURE }, -- Brush Cutter, Deadhead Blade
    [1293568] = { groups = { "PLANT" }, min = 100, max = 152, multiplier = 3, school = NATURE }, -- Weed Whacker
    [1302344] = { groups = { "PLANT" }, min = 33, max = 51, multiplier = 3, school = ARCANE }, -- Hedgecutter
    [1300782] = { groups = { "PLANT" }, min = 60, max = 81, multiplier = 3, school = FIRE }, -- Kindling Stave
    [17283] = { groups = { "PLANT" }, min = 210, max = 210, multiplier = 2, school = FIRE }, -- Smokey's Lighter
    [12278] = { groups = { "PLANT" }, min = 75, max = 75, multiplier = 2, school = FIRE, alsoBoosts = UNDEAD }, -- Undead measured in logs, not in its tooltip; Thunderbrew's Boot Flask
    [23687] = { groups = { "AQUATIC" }, min = 200, max = 300, multiplier = 2, school = NATURE }, -- Lightning Strike
    [1302166] = { groups = { "AQUATIC" }, min = 70, max = 70, multiplier = 3, school = NATURE }, -- Waveslicer
    [1295744] = { groups = { "AQUATIC" }, min = 24, max = 24, multiplier = 2, school = NATURE }, -- Rot
    [1307696] = { groups = { "WINGED" }, min = 50, max = 72, multiplier = 3, school = NATURE, alsoBoosts = DRAGONKIN }, -- Skyshatter
    [1315996] = { groups = { "DINOSAUR" }, min = 60, max = 60, multiplier = 3, school = NATURE }, -- Grounded Electroshock
    [1293787] = { groups = { "SWINE" }, min = 33, max = 51, multiplier = 3, school = HOLY, alsoBoosts = UNDEAD }, -- Holy Cleaver
    [1282503] = { groups = { "WOLF", "WORGEN" }, min = 38, max = 60, multiplier = 3, school = HOLYSTORM }, -- Blazewind Blast
    [1322218] = { groups = { "EARTH_ELEMENTAL", "FIRE_ELEMENTAL" }, min = 38, max = 60, multiplier = 3, school = HOLYFIRE }, -- Holy Forgefire
    [1265634] = { groups = { "NAGA", "SATYR" }, min = 69, max = 81, multiplier = 2, school = ARCANE }, -- Ancient Power
    [1292675] = { groups = { "MURLOC" }, min = 2, max = 2, multiplier = 4, school = SHADOW }, -- Cursed Murloc Eye
    [1318324] = { groups = { "FURBOLG" }, min = 84, max = 126, school = NATURE, exclusive = true }, -- Scented Runewood Brooch
    [1300240] = { groups = { "TROLL" }, min = 140, max = 140, multiplier = 2, school = NATURE }, -- Cloud of Chained Essence
    [1294431] = { groups = { "TROLL" }, min = 159, max = 159, multiplier = 2, school = SHADOW }, -- Rage of Sul'thraze
    [27655] = { groups = { "ORC" }, min = 112, max = 168, multiplier = 3, school = FIRE }, -- Flame Lash
    [1308131] = { groups = { "ELF" }, min = 123, max = 185, multiplier = 3, school = NATURE }, -- Prism of Duality
    [1308132] = { groups = { "ELF" }, min = 123, max = 185, multiplier = 3, school = ARCANE }, -- Prism of Duality
}
