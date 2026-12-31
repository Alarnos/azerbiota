local _, ns = ...

-- Creature type and species group of the enemies in each raid boss fight, as
-- measured from combat logs by WoWSims contributors:
-- https://github.com/wowsims/forever/issues/1722 (as of 2026-12-30)
-- The game hides this data inside raids, so it can't be read from the target.
--
-- Raids are keyed by map ID, bosses by encounter ID in the game's own order. Raids
-- pick their own route, so next is only set where one boss follows another.
-- An enemy is { name, creature type, species group }. maybe is a group that is
-- likely but not proven. An enemy whose group changes with its form has one
-- entry per form. add marks everyone but the bosses. Enemies without a creature
-- type, such as totems, are left out.
local BEAST, DRAGONKIN, DEMON, ELEMENTAL, GIANT, UNDEAD, HUMANOID = 1, 2, 3, 4, 5, 6, 7

ns.raids = {
    [2981] = { -- Hyjal Summit
        { id = 3337, name = "Bandalar", enemies = {
            { "Bandalar", HUMANOID },
            { "Treant", ELEMENTAL, add = true },
        } },
        { id = 3338, next = 3345, name = "Old Gloomlurker", enemies = {
            { "Old Gloomlurker", ELEMENTAL, "PLANT" },
            { "Foglurker", HUMANOID, "PLANT", add = true },
            { "Mist-Forgotten Horror", ELEMENTAL, "PLANT", add = true },
        } },
        { id = 3339, next = 3340, name = "Time-Lost Battalion", enemies = {
            { "Vaelorian", HUMANOID, "ELF" },
            { "Vaelorian (Metamorphosis)", HUMANOID, "WINGED" },
            { "Basaltus", GIANT, maybe = "EARTH_ELEMENTAL" },
            { "Astraea", DRAGONKIN },
            { "Huntress", HUMANOID, "ELF", add = true },
            { "Archer", HUMANOID, "ELF", add = true },
            { "Dryad", HUMANOID, add = true },
            { "Druid of the Claw", HUMANOID, add = true },
            { "Treant Sapling", ELEMENTAL, "PLANT", add = true },
        } },
        { id = 3340, name = "Sylvestris and Stormwraith", enemies = {
            { "Sylvestris Dusksong", HUMANOID, "ELF" },
            { "Stormwraith", BEAST, "WINGED" },
        } },
        { id = 3341, next = 3342, name = "Priestess of the Eclipse", enemies = {
            { "Anara Chillwind", HUMANOID, "ELF" },
        } },
        { id = 3342, next = 3343, name = "The Restoration of Ala'ro", enemies = {
            { "Elder Minderel", HUMANOID, "ELF" },
            { "Huntress Aelandra", HUMANOID, "ELF" },
            { "Huntress Sylandris", HUMANOID, "ELF" },
            { "Druid of the Claw", BEAST, add = true },
            { "Druid of the Talon", HUMANOID, "ELF", add = true },
            { "Blackthorne Sentinel", HUMANOID, "ELF", add = true },
        } },
        { id = 3343, name = "Tracker Stillwind", enemies = {
            { "Tracker Stillwind", HUMANOID, "ELF" },
        } },
        { id = 3344, next = 3339, name = "Ancient of Decay", enemies = {
            { "Ancient of Decay", ELEMENTAL, "PLANT" },
        } },
        { id = 3345, next = 3346, name = "Gharalis the Abyssal", enemies = {
            { "Gharalis the Abyssal", UNDEAD, "DINOSAUR" },
            { "Kathris", UNDEAD },
            { "Underdusk Frenzy", BEAST, "AQUATIC", add = true },
        } },
        { id = 3346, name = "Kathris the Haunted", enemies = {
            { "Kathris the Haunted", UNDEAD },
            { "Fragmented Soul", UNDEAD, maybe = "ELF", add = true },
        } },
        { id = 3347, name = "Council of Thorns", enemies = {
            { "Mave Whisperwind", HUMANOID, "ELF" },
            { "Baelin Ashleaf (caster form)", HUMANOID, "ELF" },
            { "Baelin Ashleaf (other forms)", HUMANOID },
            { "Elder Sendariel", HUMANOID, "ELF" },
            { "Lady Starsong", HUMANOID, "ELF" },
            { "Treant", ELEMENTAL, "PLANT", add = true },
        } },
        { id = 3348, next = 3349, name = "Nythus the Dreambound", enemies = {
            { "Nythus the Dreambound", DRAGONKIN, "PLANT" },
        } },
        { id = 3349, name = "The Wild King", enemies = {
            { "The Wild King (caster form)", HUMANOID, "ELF" },
            { "The Wild King (Dread Raven)", HUMANOID, "WINGED" },
            { "The Wild King (other forms)", HUMANOID },
            { "Wild Spirit", ELEMENTAL, add = true },
        } },
    },
    [3052] = { -- Barrow Deeps
        { id = 3491, name = "Chillhowl", enemies = {
            { "Chillhowl", BEAST },
        } },
        { id = 3483, name = "Well of Sorrow", enemies = {
            { "Well of Sorrow", ELEMENTAL, "AQUATIC" },
            { "Corrupted Tear", ELEMENTAL, add = true },
        } },
        { id = 3484, name = "Amethrax", enemies = {
            { "Amethrax", GIANT, maybe = "EARTH_ELEMENTAL" },
            { "Crystal Revenant", ELEMENTAL, add = true },
        } },
        { id = 3489, name = "Khalith the Dreadspinner", enemies = {
            { "Khalith the Dreadspinner", BEAST },
            { "Broodweaver Arrax", BEAST, add = true },
        } },
        { id = 3486, name = "Elder Tangleclaw", enemies = {
            { "Elder Tangleclaw", HUMANOID, "FURBOLG" },
            { "Raging Rumbler", ELEMENTAL, maybe = "EARTH_ELEMENTAL", add = true },
        } },
        { id = 3485, name = "Torment of the Sayaad", enemies = {
            { "Ravus", DEMON, "WINGED" },
            { "Darlissa", DEMON, "WINGED" },
        } },
        { id = 3487, name = "Del'lynar Songwood", enemies = {
            { "Del'lynar Songwood", HUMANOID, "ELF" },
        } },
        { id = 3490, next = 3488, name = "Sonya Darkhallow", enemies = {
            { "Sonya Darkhallow", HUMANOID },
            { "Avatar of Vengeance", HUMANOID, add = true },
        } },
        { id = 3488, name = "Umbrinoth", enemies = {
            { "Umbrinoth", DEMON, "WINGED" },
            { "Fel Imp", DEMON, add = true },
            { "Felhunter", DEMON, add = true },
            { "Enraged Felguard", DEMON, add = true },
        } },
    },
    [249] = { -- Onyxia's Lair
        { id = 1084, name = "Onyxia", enemies = {
            { "Onyxia", DRAGONKIN },
            { "Onyxian Whelp", DRAGONKIN, add = true },
            { "Onyxian Lair Guard", DRAGONKIN, add = true },
        } },
    },
}

ns.raidOrder = { 2981, 3052, 249 }

-- Enemies between the bosses, from public Warcraft Logs up to 2026-12-30 and with
-- creature types from Wowhead. Same format as Data/Dungeons.lua: a group is true
-- if its bonus damage was measured, false if only likely.
ns.raidTrash = {
    [2981] = { -- Hyjal Summit
        { ELEMENTAL, { PLANT = true }, "Seeping Wretch" },
        { GIANT, { PLANT = true }, "Ancient Protector" },
        { HUMANOID, { ELF = true }, "Blackthorne Sentinel, Blackthorne Huntress, Blackthorne Ranger, Druid of the Talon, Priestess of the Moon" },
        { BEAST, { ELF = true }, "Druid of the Talon (animal form)" },
        { ELEMENTAL, { PLANT = false }, "Arcane Bloom Stalker" },
        { HUMANOID, { ELF = false }, "Druid of the Claw, Blackthorne Outrunner" },
        { GIANT, { MOUNTAIN_GIANT = false }, "Mountain Giant" },
        { BEAST, {}, "Elder Shardtooth, Frostsaber, Elder Frostsaber, Elder Nightsaber, Howling Matriarch" },
        { DEMON, {}, "Giant Infernal" },
        { ELEMENTAL, {}, "Mistborn Ravager, Spectral Mauler, Steelbark Ancient, Sunless Atrocity" },
        { GIANT, {}, "Stone Giant, Snow Giant" },
        { UNDEAD, {}, "Abomination, Banshee, Crypt Fiend, Ghoul" },
        { HUMANOID, {}, "Rotting Keeper, Dryad" },
    },
    [3052] = { -- Barrow Deeps
        { DEMON, { SATYR = true }, "Legashi (all)" },
        { ELEMENTAL, { AQUATIC = true }, "Hoarfrost Revenant, Ice Elemental, Rime Elemental" },
        { ELEMENTAL, { PLANT = true }, "Fungal Abomination" },
        { UNDEAD, { ELF = true }, "Forlorn Sentinel" },
        { ELEMENTAL, { PLANT = false }, "Fungal Brute, Blistering Carbuncle" },
        { HUMANOID, { FURBOLG = false }, "Blackmaw (all)" },
        { HUMANOID, { ELF = true }, "Vor'danaar Huntress, Vor'danaar Jailer, Vor'danaar Priestess, Vor'danaar Sentinel, Vor'danaar Sentry" },
        { BEAST, {}, "Deathvenom (all), Deepfrost (all), Nightsaber" },
        { DRAGONKIN, {}, "Ze'flaera" },
        { DEMON, {}, "Enslaved Felhunter, Hungering Felhound" },
        { ELEMENTAL, {}, "Frost Elemental, Fel Pollutant" },
        { GIANT, {}, "Frost Giant, Stone Giant" },
        { UNDEAD, {}, "Doomed Naturalist, Phantom Druid, Spectral Wildkin" },
        { HUMANOID, {}, "Deepscar (all), Vor'danaar Wildkin, Oghma" },
    },
    [249] = { -- Onyxia's Lair
        { DRAGONKIN, {}, "Onyxian Warder" },
    },
}
