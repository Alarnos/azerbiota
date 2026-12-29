local _, ns = ...

-- uiMapID -> biome. IDs come from the UiMap table of build 1.60.1.
ns.zoneBiomes = {
    -- Kalimdor
    [1411] = "BADLANDS",         -- Durotar
    [1412] = "GRASSLAND",        -- Mulgore
    [1413] = "SAVANNA",          -- The Barrens
    [1438] = "ENCHANTED_FOREST", -- Teldrassil
    [1439] = "COAST",            -- Darkshore
    [1440] = "ENCHANTED_FOREST", -- Ashenvale
    [1441] = "BADLANDS",         -- Thousand Needles
    [1442] = "MOUNTAINS",        -- Stonetalon Mountains
    [1443] = "BADLANDS",         -- Desolace
    [1444] = "JUNGLE",           -- Feralas
    [1445] = "SWAMP",            -- Dustwallow Marsh
    [1446] = "DESERT",           -- Tanaris
    [1447] = "COAST",            -- Azshara
    [1448] = "CORRUPTED_FOREST", -- Felwood
    [1449] = "JUNGLE",           -- Un'Goro Crater
    [1450] = "ENCHANTED_FOREST", -- Moonglade
    [1451] = "DESERT",           -- Silithus
    [1452] = "SNOWY_FOREST",     -- Winterspring
    [1454] = "CITY",             -- Orgrimmar
    [1456] = "CITY",             -- Thunder Bluff
    [1457] = "CITY",             -- Darnassus

    -- Eastern Kingdoms
    [1416] = "MOUNTAINS",        -- Alterac Mountains
    [1417] = "GRASSLAND",        -- Arathi Highlands
    [1418] = "BADLANDS",         -- Badlands
    [1419] = "BADLANDS",         -- Blasted Lands
    [1420] = "DARK_FOREST",      -- Tirisfal Glades
    [1421] = "DARK_FOREST",      -- Silverpine Forest
    [1422] = "PLAGUELANDS",      -- Western Plaguelands
    [1423] = "PLAGUELANDS",      -- Eastern Plaguelands
    [1424] = "GRASSLAND",        -- Hillsbrad Foothills
    [1425] = "FOREST",           -- The Hinterlands
    [1426] = "SNOWY_FOREST",     -- Dun Morogh
    [1427] = "VOLCANIC",         -- Searing Gorge
    [1428] = "VOLCANIC",         -- Burning Steppes
    [1429] = "FOREST",           -- Elwynn Forest
    [1430] = "MOUNTAINS",        -- Deadwind Pass
    [1431] = "DARK_FOREST",      -- Duskwood
    [1432] = "MOUNTAINS",        -- Loch Modan
    [1433] = "MOUNTAINS",        -- Redridge Mountains
    [1434] = "JUNGLE",           -- Stranglethorn Vale
    [1435] = "SWAMP",            -- Swamp of Sorrows
    [1436] = "FARMLAND",         -- Westfall
    [1437] = "SWAMP",            -- Wetlands
    [1453] = "CITY",             -- Stormwind City
    [1455] = "UNDERGROUND",      -- Ironforge
    [1458] = "UNDERGROUND",      -- Undercity

    -- Battlegrounds
    [1459] = "SNOWY_FOREST",     -- Alterac Valley
    [1460] = "FOREST",           -- Warsong Gulch
    [1461] = "GRASSLAND",        -- Arathi Basin

    -- TODO: new in Forever, to be classified in game:
    -- 2482 Mount Hyjal, 2521/2665 Zephras Isle, 2524 Darkspear Islands,
    -- 2548 Riverglades, 2652 Shen'dralas
}

-- AreaTable ID -> biome, for subzones that differ from their zone.
ns.areaBiomes = {
    [386] = "OASIS",        -- The Forgotten Pools (The Barrens)
    [387] = "OASIS",        -- Lushwater Oasis (The Barrens)
    [388] = "OASIS",        -- The Stagnant Oasis (The Barrens)
    [537] = "VOLCANIC",     -- Fire Plume Ridge (Un'Goro Crater)
    [543] = "HOT_SPRINGS",  -- Golakka Hot Springs (Un'Goro Crater)
    [1942] = "SWAMP",       -- The Marshlands (Un'Goro Crater)
    [2246] = "HOT_SPRINGS", -- Frostfire Hot Springs (Winterspring)
}

ns.biomeColors = {
    FOREST = { 0.40, 0.80, 0.35 },
    SNOWY_FOREST = { 0.65, 0.88, 1.00 },
    ENCHANTED_FOREST = { 0.70, 0.60, 1.00 },
    DARK_FOREST = { 0.55, 0.65, 0.60 },
    CORRUPTED_FOREST = { 0.65, 0.80, 0.20 },
    JUNGLE = { 0.15, 0.80, 0.40 },
    GRASSLAND = { 0.65, 0.85, 0.40 },
    FARMLAND = { 0.90, 0.80, 0.40 },
    SAVANNA = { 0.90, 0.70, 0.35 },
    DESERT = { 1.00, 0.85, 0.45 },
    OASIS = { 0.30, 0.85, 0.75 },
    BADLANDS = { 0.90, 0.55, 0.35 },
    SWAMP = { 0.50, 0.65, 0.35 },
    MOUNTAINS = { 0.75, 0.75, 0.75 },
    VOLCANIC = { 1.00, 0.40, 0.20 },
    HOT_SPRINGS = { 0.45, 0.85, 0.95 },
    PLAGUELANDS = { 0.80, 0.60, 0.25 },
    COAST = { 0.40, 0.70, 0.95 },
}
