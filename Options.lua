local _, ns = ...
local L = ns.L

-- Settings in the game's own options window, under AddOns. Every option takes
-- effect at once and is saved in ns.db.options.
local TEXT_SIZE = { min = 8, max = 24, step = 1 }

-- Options with an apply function redraw something when they change.
local sections = {
    {
        title = "BIOME",
        { key = "showBiome", default = true },
        { key = "biomeSize", default = 13, range = TEXT_SIZE },
        { key = "biomeWidth", default = 200, range = { min = 120, max = 400, step = 10 } },
        { key = "biomeBackground", default = 50, range = { min = 0, max = 100, step = 5 }, unit = "%d%%" },
        { key = "biomeColors", default = true },
        { key = "biomeLocked", default = true },
        apply = function() ns.UpdateBiomeStyle() end,
    },
    {
        title = "TARGET",
        { key = "showTargetText", default = true },
        { key = "targetSize", default = 12, range = TEXT_SIZE },
        apply = function() ns.UpdateTargetStyle() end,
    },
    {
        title = "ALL_TEXT",
        { key = "outline", default = "OUTLINE", choices = { "", "OUTLINE", "THICKOUTLINE" } },
        { key = "windowSize", default = 12, range = TEXT_SIZE },
        apply = function()
            ns.UpdateBiomeStyle()
            ns.UpdateTargetStyle()
            ns.UpdateInstanceStyle()
        end,
    },
    {
        title = "TOOLTIP",
        { key = "showFamily", default = true },
        { key = "familyColors", default = true },
        { key = "showBonuses", default = true },
        { key = "listPossibleEnemies", default = false },
        { key = "announce", default = true },
        apply = function() ns.UpdateInstanceWindow() end,
    },
}

local category
local settings = {} -- key -> the game's setting object
local typefaces = {} -- text -> its font file, read before it can hold a secret value

-- Changes the size and outline of a text but keeps its typeface.
function ns.SetTextStyle(text, size)
    typefaces[text] = typefaces[text] or text:GetFont()
    text:SetFont(typefaces[text], size, ns.db.options.outline)
end

-- Also updates the options window.
function ns.SetOption(key, value)
    settings[key]:SetValue(value)
end

local function CreateControl(option, setting, tooltip)
    if option.range then
        local range = option.range
        local options = Settings.CreateSliderOptions(range.min, range.max, range.step)
        options:SetLabelFormatter(MinimalSliderWithSteppersMixin.Label.Right, function(value)
            return (option.unit or "%d"):format(value)
        end)
        Settings.CreateSlider(category, setting, options, tooltip)
    elseif option.choices then
        Settings.CreateDropdown(category, setting, function()
            local container = Settings.CreateControlTextContainer()
            for _, choice in ipairs(option.choices) do
                container:Add(choice, L.outlines[choice])
            end
            return container:GetData()
        end, tooltip)
    else
        Settings.CreateCheckbox(category, setting, tooltip)
    end
end

local function AddOption(option, apply)
    local name, tooltip = unpack(L.options[option.key])
    local setting = Settings.RegisterAddOnSetting(category, "AZERBIOTA_" .. option.key:upper(),
        option.key, ns.db.options, type(option.default), name, option.default)
    if apply then setting:SetValueChangedCallback(apply) end
    settings[option.key] = setting
    CreateControl(option, setting, tooltip)
end

function ns.OpenOptions()
    -- The game doesn't let addons open its options window during combat.
    if InCombatLockdown() then
        ns.Print(L.OPTIONS_IN_COMBAT)
        return
    end
    Settings.OpenToCategory(category:GetID())
end

-- Runs before everything that reads an option.
function ns.InitOptionValues()
    ns.db.options = ns.db.options or {}
    for _, section in ipairs(sections) do
        for _, option in ipairs(section) do
            if ns.db.options[option.key] == nil then
                ns.db.options[option.key] = option.default
            end
        end
    end
end

-- Runs last, because changing an option redraws the other parts.
function ns.InitOptionsWindow()
    local layout
    category, layout = Settings.RegisterVerticalLayoutCategory("Azerbiota")
    for _, section in ipairs(sections) do
        layout:AddInitializer(
            CreateSettingsListSectionHeaderInitializer(L.optionSections[section.title]))
        for _, option in ipairs(section) do AddOption(option, section.apply) end
    end
    Settings.RegisterAddOnCategory(category)
end
