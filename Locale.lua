local _, ns = ...

-- Every user-facing string lives here so other languages can be added later.
ns.L = {
    biomes = {
        FOREST = "Forest",
        SNOWY_FOREST = "Snowy Forest",
        ENCHANTED_FOREST = "Enchanted Forest",
        DARK_FOREST = "Dark Forest",
        CORRUPTED_FOREST = "Corrupted Forest",
        JUNGLE = "Jungle",
        GRASSLAND = "Grassland",
        FARMLAND = "Farmland",
        SAVANNA = "Savanna",
        DESERT = "Desert",
        OASIS = "Oasis",
        BADLANDS = "Badlands",
        SWAMP = "Swamp",
        MOUNTAINS = "Mountains",
        VOLCANIC = "Volcanic",
        HOT_SPRINGS = "Hot Springs",
        PLAGUELANDS = "Plaguelands",
        COAST = "Coast",
        CITY = "City",
        UNDERGROUND = "Underground City",
        INSTANCE = "Instance",
        UNKNOWN = "Unknown Biome",
    },

    HELP = {
        "/azbio test - check which data about your target is readable",
        "/azbio unlock - drag the biome text to a new position",
        "/azbio lock - lock the biome text in place",
        "/azbio reset - move the biome text back under the minimap",
    },
    UNLOCKED = "Biome text unlocked. Drag it, then type /azbio lock.",
    LOCKED = "Biome text locked.",
    RESET = "Biome text moved back under the minimap.",
    NO_TARGET = "Select a target first.",
    TARGET_CHANGED = "The target changed during the test. Try again.",
    SECRET = "SECRET",
    NONE = "none",
    ERROR = "error",
}
