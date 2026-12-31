local _, ns = ...

-- Official biomes, as used by item effects such as "doubled in Snowy areas".
-- They come from the area groups those effects require in build 1.60.1. The
-- game also has Volcanic items, but no area belongs to that biome yet.
ns.biomeOrder = {
    "FOREST", "SWAMP", "WASTELAND", "DESERT", "SNOWY",
    "MOUNTAINOUS", "HAUNTED", "UNDERGROUND", "CITY",
}

ns.biomeColors = {
    FOREST = "66cc59",
    SWAMP = "8fae5a",
    WASTELAND = "d98c59",
    DESERT = "ffd973",
    SNOWY = "a6e0ff",
    MOUNTAINOUS = "bfbfbf",
    HAUNTED = "b399ff",
    UNDERGROUND = "c49a6c",
    CITY = "ffb347",
}

-- AreaTable ID -> biomes, for zones and instances.
ns.zoneBiomes = {
    [3428] = { "DESERT", "CITY" }, -- Ahn'Qiraj
    [16620] = { "UNDERGROUND", "CITY" }, -- Alcaz Prison
    [36] = { "SNOWY", "MOUNTAINOUS" }, -- Alterac Mountains
    [2597] = { "FOREST", "SNOWY", "MOUNTAINOUS" }, -- Alterac Valley
    [3358] = { "FOREST", "MOUNTAINOUS" }, -- Arathi Basin
    [45] = { "FOREST", "MOUNTAINOUS" }, -- Arathi Highlands
    [16870] = { "FOREST", "MOUNTAINOUS" }, -- Archimonde's Fall
    [331] = { "FOREST" }, -- Ashenvale
    [16] = { "FOREST", "MOUNTAINOUS" }, -- Azshara
    [3] = { "WASTELAND", "DESERT", "MOUNTAINOUS" }, -- Badlands
    [719] = { "CITY" }, -- Blackfathom Deeps
    [16554] = { "FOREST", "MOUNTAINOUS", "UNDERGROUND", "CITY" }, -- Blackmaw Hold
    [1584] = { "UNDERGROUND", "CITY" }, -- Blackrock Depths
    [25] = { "MOUNTAINOUS", "CITY" }, -- Blackrock Mountain
    [1583] = { "UNDERGROUND", "CITY" }, -- Blackrock Spire
    [2677] = { "UNDERGROUND", "CITY" }, -- Blackwing Lair
    [4] = { "WASTELAND", "DESERT" }, -- Blasted Lands
    [46] = { "WASTELAND", "MOUNTAINOUS" }, -- Burning Steppes
    [16544] = { "CITY" }, -- City of Dalaran
    [16560] = { "CITY" }, -- City of Dalaran
    [148] = { "FOREST", "SWAMP" }, -- Darkshore
    [16606] = { "FOREST" }, -- Darkspear Islands
    [1657] = { "FOREST", "CITY" }, -- Darnassus
    [41] = { "WASTELAND", "MOUNTAINOUS", "HAUNTED" }, -- Deadwind Pass
    [405] = { "WASTELAND", "DESERT" }, -- Desolace
    [2557] = { "FOREST", "HAUNTED", "CITY" }, -- Dire Maul
    [1] = { "FOREST", "SNOWY", "MOUNTAINOUS" }, -- Dun Morogh
    [14] = { "WASTELAND", "DESERT" }, -- Durotar
    [10] = { "FOREST", "HAUNTED" }, -- Duskwood
    [15] = { "FOREST", "SWAMP" }, -- Dustwallow Marsh
    [139] = { "FOREST", "WASTELAND", "HAUNTED" }, -- Eastern Plaguelands
    [12] = { "FOREST" }, -- Elwynn Forest
    [16732] = { "FOREST", "SWAMP" }, -- Excavation Site: Wetlands
    [361] = { "FOREST", "WASTELAND", "HAUNTED" }, -- Felwood
    [357] = { "FOREST", "SWAMP" }, -- Feralas
    [3478] = { "DESERT", "CITY" }, -- Gates of Ahn'Qiraj
    [17065] = { "FOREST", "HAUNTED", "CITY" }, -- Gilneas
    [721] = { "UNDERGROUND", "CITY" }, -- Gnomeregan
    [267] = { "FOREST", "MOUNTAINOUS" }, -- Hillsbrad Foothills
    [16597] = { "FOREST", "MOUNTAINOUS" }, -- Hyjal Summit
    [1537] = { "UNDERGROUND", "CITY" }, -- Ironforge
    [16842] = { "FOREST", "MOUNTAINOUS", "CITY" }, -- Krol'dok Stronghold
    [38] = { "FOREST", "MOUNTAINOUS" }, -- Loch Modan
    [17191] = { "HAUNTED", "CITY" }, -- Manor Mistmantle
    [2100] = { "SWAMP", "HAUNTED", "UNDERGROUND" }, -- Maraudon
    [2717] = { "UNDERGROUND" }, -- Molten Core
    [493] = { "FOREST" }, -- Moonglade
    [616] = { "FOREST", "MOUNTAINOUS" }, -- Mount Hyjal
    [215] = { "FOREST", "MOUNTAINOUS" }, -- Mulgore
    [3456] = { "HAUNTED", "CITY" }, -- Naxxramas
    [16394] = { "HAUNTED", "CITY" }, -- Naxxramas
    [2159] = { "UNDERGROUND" }, -- Onyxia's Lair
    [1637] = { "WASTELAND", "DESERT", "CITY" }, -- Orgrimmar
    [2437] = { "UNDERGROUND" }, -- Ragefire Chasm
    [722] = { "WASTELAND", "HAUNTED", "CITY" }, -- Razorfen Downs
    [491] = { "WASTELAND", "CITY" }, -- Razorfen Kraul
    [44] = { "FOREST", "MOUNTAINOUS" }, -- Redridge Mountains
    [16591] = { "FOREST", "SWAMP" }, -- Riverglades
    [3429] = { "DESERT", "CITY" }, -- Ruins of Ahn'Qiraj
    [16756] = { "FOREST", "HAUNTED", "CITY" }, -- Ruins of Gilneas
    [16611] = { "WASTELAND", "HAUNTED", "CITY" }, -- Ruins of Lordaeron
    [796] = { "HAUNTED", "CITY" }, -- Scarlet Monastery
    [2057] = { "HAUNTED", "CITY" }, -- Scholomance
    [51] = { "WASTELAND", "MOUNTAINOUS" }, -- Searing Gorge
    [209] = { "FOREST", "HAUNTED", "CITY" }, -- Shadowfang Keep
    [16651] = { "FOREST", "WASTELAND", "HAUNTED" }, -- Shen'dralas
    [1377] = { "WASTELAND", "DESERT" }, -- Silithus
    [130] = { "FOREST", "WASTELAND", "HAUNTED" }, -- Silverpine Forest
    [406] = { "FOREST", "MOUNTAINOUS" }, -- Stonetalon Mountains
    [1519] = { "FOREST", "CITY" }, -- Stormwind City
    [33] = { "FOREST", "MOUNTAINOUS" }, -- Stranglethorn Vale
    [2017] = { "WASTELAND", "HAUNTED", "CITY" }, -- Stratholme
    [8] = { "FOREST", "SWAMP", "HAUNTED" }, -- Swamp of Sorrows
    [440] = { "WASTELAND", "DESERT" }, -- Tanaris
    [141] = { "FOREST" }, -- Teldrassil
    [16076] = { "DESERT", "CITY" }, -- Temple of Ahn'Qiraj
    [17] = { "WASTELAND", "DESERT", "MOUNTAINOUS" }, -- The Barrens
    [16871] = { "UNDERGROUND" }, -- The Barrow Deeps
    [1581] = { "UNDERGROUND", "CITY" }, -- The Deadmines
    [16550] = { "SWAMP", "HAUNTED", "CITY" }, -- The Drowned City
    [16919] = { "HAUNTED", "UNDERGROUND", "CITY" }, -- The Hall of Thanes
    [47] = { "FOREST", "MOUNTAINOUS" }, -- The Hinterlands
    [16667] = { "FOREST", "SWAMP" }, -- The Shaper's Terrace
    [717] = { "UNDERGROUND", "CITY" }, -- The Stockade
    [1477] = { "SWAMP", "HAUNTED", "CITY" }, -- The Temple of Atal'Hakkar
    [400] = { "DESERT", "MOUNTAINOUS" }, -- Thousand Needles
    [1638] = { "MOUNTAINOUS", "CITY" }, -- Thunder Bluff
    [85] = { "FOREST", "WASTELAND", "HAUNTED" }, -- Tirisfal Glades
    [1337] = { "DESERT", "UNDERGROUND", "CITY" }, -- Uldaman
    [490] = { "FOREST", "SWAMP" }, -- Un'Goro Crater
    [1497] = { "WASTELAND", "HAUNTED", "UNDERGROUND", "CITY" }, -- Undercity
    [718] = { "SWAMP", "UNDERGROUND" }, -- Wailing Caverns
    [3277] = { "FOREST", "CITY" }, -- Warsong Gulch
    [16603] = { "FOREST", "CITY" }, -- Warsong Gulch
    [28] = { "FOREST", "WASTELAND", "HAUNTED" }, -- Western Plaguelands
    [40] = { "FOREST", "WASTELAND" }, -- Westfall
    [11] = { "FOREST", "SWAMP" }, -- Wetlands
    [618] = { "FOREST", "SNOWY", "MOUNTAINOUS" }, -- Winterspring
    [16593] = { "FOREST", "MOUNTAINOUS" }, -- Zephras Isle
    [1176] = { "WASTELAND", "DESERT", "HAUNTED", "CITY" }, -- Zul'Farrak
    [1977] = { "FOREST", "HAUNTED", "CITY" }, -- Zul'Gurub
}

-- AreaTable ID -> biomes that a subzone adds to those of its zone.
ns.subzoneBiomes = {
    [17183] = { "FOREST", "SWAMP" }, -- Blackmaw Den (The Barrow Deeps)
    [35] = { "FOREST", "CITY" }, -- Booty Bay (Stranglethorn Vale)
    [16558] = { "CITY" }, -- Dalaran (City of Dalaran)
    [2255] = { "CITY" }, -- Everlook (Winterspring)
    [17185] = { "FOREST", "SWAMP" }, -- Fungi Forest (The Barrow Deeps)
    [976] = { "CITY" }, -- Gadgetzan (Tanaris)
    [17188] = { "FOREST", "SWAMP" }, -- Lair of the Seer (The Barrow Deeps)
    [17186] = { "SNOWY", "UNDERGROUND" }, -- Lucent Grotto (The Barrow Deeps)
    [17184] = { "SNOWY", "UNDERGROUND", "CITY" }, -- Seat of the Raven (The Barrow Deeps)
    [17179] = { "SNOWY", "UNDERGROUND" }, -- Shimmering Cavern (The Barrow Deeps)
    [17187] = { "SWAMP" }, -- Silken Hollow (The Barrow Deeps)
    [16587] = { "SNOWY" }, -- Southern Peaks (Hyjal Summit)
    [489] = { "FOREST" }, -- Thalanaar (Feralas)
    [17180] = { "HAUNTED", "UNDERGROUND" }, -- The Barrow Deeps (The Barrow Deeps)
    [16805] = { "SWAMP", "HAUNTED", "UNDERGROUND" }, -- The Undergrove (Hyjal Summit)
    [16638] = { "FOREST", "CITY" }, -- Valanaar (Zephras Isle)
    [17182] = { "WASTELAND", "UNDERGROUND", "CITY" }, -- Vault of Chains (The Barrow Deeps)
    [16590] = { "HAUNTED" }, -- Verdant Labyrinth (Hyjal Summit)
    [17181] = { "WASTELAND", "UNDERGROUND", "CITY" }, -- Vor'danar Prison (The Barrow Deeps)
}
