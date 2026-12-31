local _, ns = ...

-- Species groups used by item effects, such as "3 times as much damage to
-- Plants". The game data doesn't say which creatures belong to them, so only
-- damage can confirm a group. Everything but npcGroups is an educated guess.
local BEAST, DEMON, ELEMENTAL, GIANT, UNDEAD, HUMANOID = 1, 3, 4, 5, 6, 7

ns.groupOrder = {
    "PLANT", "AQUATIC", "WINGED", "SERPENTINE", "DINOSAUR", "SWINE", "WOLF",
    "EARTH_ELEMENTAL", "FIRE_ELEMENTAL", "MOUNTAIN_GIANT", "NAGA", "SATYR", "MURLOC",
    "FURBOLG", "WORGEN", "TROLL", "ORC", "OGRE", "DWARF", "ELF",
}

-- Light enough to read on the dark tooltip. Names are always shown too, so nothing
-- depends on telling the colors apart.
ns.groupColors = {
    PLANT = "4fe04f",
    AQUATIC = "4aa8ff",
    WINGED = "c8e6ff",
    SERPENTINE = "b5d63d",
    DINOSAUR = "e8923c",
    SWINE = "ff9ec4",
    WOLF = "c0c0c8",
    EARTH_ELEMENTAL = "c8935a",
    FIRE_ELEMENTAL = "ff7a2e",
    MOUNTAIN_GIANT = "bfae9c",
    NAGA = "2ed9c3",
    SATYR = "e070ff",
    MURLOC = "6fffd2",
    FURBOLG = "d99a70",
    WORGEN = "9aa7ff",
    TROLL = "45c8d8",
    ORC = "ff6a6a",
    OGRE = "f0c040",
    DWARF = "ffc890",
    ELF = "d0a0ff",
}

ns.creatureTypeColors = { -- by the ID returned by UnitCreatureType
    [1] = "e0a868", -- Beast
    [2] = "ff7f66", -- Dragonkin
    [3] = "c77dff", -- Demon
    [4] = "5cc8ff", -- Elemental
    [5] = "d0c090", -- Giant
    [6] = "9fd0b0", -- Undead
    [7] = "ffe08a", -- Humanoid
    [9] = "b8c4d0", -- Mechanical
}

-- Confirmed by logged damage: NPC ID -> group
ns.npcGroups = {
    [269175] = "PLANT", -- Carnivorous Weed
}

-- Guessed from the model: species -> groups
ns.speciesGroups = {
    LASHER = { "PLANT" },
    BOG_BEAST = { "PLANT" },
    CARNIVOROUS_PLANT = { "PLANT" },
    FUNGUS = { "PLANT" },
    TREANT = { "PLANT" },
    ANCIENT = { "PLANT" },

    WATER_ELEMENTAL = { "AQUATIC" },
    MAKRURA = { "AQUATIC" },
    CROCOLISK = { "AQUATIC" },
    TURTLE = { "AQUATIC" },
    CRAB = { "AQUATIC" },
    FISH = { "AQUATIC" },
    SHARK = { "AQUATIC" },
    ORCA = { "AQUATIC" },
    THRESHADON = { "AQUATIC" },
    MURLOC = { "MURLOC", "AQUATIC" },
    NAGA = { "NAGA", "AQUATIC" },

    HARPY = { "WINGED" },
    GARGOYLE = { "WINGED" },
    SUCCUBUS = { "WINGED" },
    INCUBUS = { "WINGED" },
    DOOMGUARD = { "WINGED" },
    DREADLORD = { "WINGED" },
    CHIMAERA = { "WINGED" },
    HIPPOGRYPH = { "WINGED" },
    GRYPHON = { "WINGED" },
    WYVERN = { "WINGED" },
    BAT = { "WINGED" },
    OWL = { "WINGED" },
    BIRD_OF_PREY = { "WINGED" },
    CARRION_BIRD = { "WINGED" },
    PARROT = { "WINGED" },
    WIND_SERPENT = { "WINGED", "SERPENTINE" },
    PTERRORDAX = { "WINGED", "DINOSAUR" },

    SNAKE = { "SERPENTINE" },
    HYDRA = { "SERPENTINE" },
    RAPTOR = { "DINOSAUR" },
    DEVILSAUR = { "DINOSAUR" },
    DIEMETRADON = { "DINOSAUR" },
    BOAR = { "SWINE" },
    PIG = { "SWINE" },
    QUILLBOAR = { "SWINE" },
    WOLF = { "WOLF" },

    EARTH_ELEMENTAL = { "EARTH_ELEMENTAL" },
    FIRE_ELEMENTAL = { "FIRE_ELEMENTAL" },
    GIANT = { "MOUNTAIN_GIANT" },

    SATYR = { "SATYR" },
    FURBOLG = { "FURBOLG" },
    WORGEN = { "WORGEN" },
    TROLL = { "TROLL" },
    ORC = { "ORC" },
    OGRE = { "OGRE" },
    DWARF = { "DWARF" },
    NIGHT_ELF = { "ELF" },
    HIGH_ELF = { "ELF" },
}

-- Guessed from English names, only for creatures whose model is unknown. The
-- words count for these creature types only: a Blackmaw Wolf is no Furbolg.
ns.nameGroups = {
    { group = "PLANT", types = { ELEMENTAL, GIANT }, words = "treant lasher weed bramble thorn vine petal bloom fungal fungus mushroom spore sapling ancient flower root lash deeprot ironbark warpwood" },
    { group = "AQUATIC", types = { ELEMENTAL }, words = "water tide sea wave" },
    { group = "AQUATIC", types = { BEAST }, words = "crocolisk turtle crab crawler threshadon thresher shark frenzy" },
    { group = "WINGED", types = { BEAST }, words = "bat owl vulture buzzard eagle hawk condor hippogryph gryphon wyvern chimaera pterrordax" },
    { group = "WINGED", types = { HUMANOID }, words = "harpy witchwing bloodfeather northspring" },
    { group = "WINGED", types = { DEMON }, words = "succubus incubus sayaad doomguard dreadlord" },
    { group = "SERPENTINE", types = { BEAST }, words = "snake serpent cobra viper python asp adder hydra" },
    { group = "DINOSAUR", types = { BEAST }, words = "raptor devilsaur diemetradon pterrordax" },
    { group = "SWINE", types = { BEAST }, words = "boar hog sow pig swine agam agathelos" },
    { group = "SWINE", types = { HUMANOID, UNDEAD }, words = "quilboar quillboar razorfen razormane bristleback" },
    { group = "WOLF", types = { BEAST }, words = "wolf worg" },
    { group = "EARTH_ELEMENTAL", types = { ELEMENTAL }, words = "earth rock stone rumbler" },
    { group = "FIRE_ELEMENTAL", types = { ELEMENTAL }, words = "fire flame magma lava cinder ember" },
    { group = "NAGA", types = { HUMANOID }, words = "naga siren wrathtail daggerspine slitherblade strashaz" },
    { group = "SATYR", types = { DEMON, HUMANOID }, words = "satyr jadefire legashi haldarr bleakheart xavian" },
    { group = "MURLOC", types = { HUMANOID }, words = "murloc" },
    { group = "FURBOLG", types = { HUMANOID }, words = "furbolg blackmaw timbermaw thistlefur foulweald winterfall deadwood gnarlpine" },
    { group = "WORGEN", types = { HUMANOID }, words = "worgen" },
    { group = "TROLL", types = { HUMANOID, UNDEAD }, words = "troll bloodscalp skullsplitter witherbark vilebranch gurubashi sandfury hakkari mossflayer" },
    { group = "ORC", types = { HUMANOID }, words = "orc blackrock dragonmaw frostwolf" },
    { group = "OGRE", types = { HUMANOID }, words = "ogre dunemaul gordunni gordok boulderfist crushridge" },
    { group = "DWARF", types = { HUMANOID }, words = "dwarf wildhammer" },
    { group = "ELF", types = { HUMANOID }, words = "elf highborne sentinel" },
}
