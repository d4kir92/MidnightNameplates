local _, MidnightNameplates = ...
local mn_settings = nil
local whatsNew = nil
local whatsNewPending = false
local DEFAULT_WIDTH = 660
local DEFAULT_HEIGHT = 520
local MIN_WIDTH = 560
local MIN_HEIGHT = 300

local function TryShowWhatsNew()
    if whatsNew == nil then return end
    if InCombatLockdown and MidnightNameplates:CanAccessValue(InCombatLockdown()) and InCombatLockdown() == true then
        whatsNewPending = true
        return
    end

    whatsNewPending = false
    whatsNew:ShowIfNew()
end

local MNNPSetup = CreateFrame("FRAME", "MNNPSetup")
MidnightNameplates:RegisterEvent(MNNPSetup, "PLAYER_LOGIN")
MNNPSetup:RegisterEvent("PLAYER_REGEN_ENABLED")
MNNPSetup:SetScript("OnEvent", function(self, event, ...)
    if event == "PLAYER_REGEN_ENABLED" then
        if whatsNewPending then TryShowWhatsNew() end
        return
    end

    if event == "PLAYER_LOGIN" then
        MNNP = MNNP or {}
        MidnightNameplates:SetVersion()
        MidnightNameplates:SetAddonOutput()
        MidnightNameplates:AddSlash("mina", MidnightNameplates.ToggleSettings)
        MidnightNameplates:AddSlash("mnnp", MidnightNameplates.ToggleSettings)
        MidnightNameplates:AddSlash("MidnightNameplates", MidnightNameplates.ToggleSettings)
        MidnightNameplates:CreateMinimapButton({
            ["name"] = "MidnightNameplates",
            ["icon"] = MidnightNameplates:GetAddonIcon(),
            ["dbtab"] = MNNP,
            ["vTT"] = {{format("|T%s:16:16:0:0|t MidnightNameplates", MidnightNameplates:GetAddonIcon()),"v" .. MidnightNameplates:GetVersion()}, {MidnightNameplates:Trans("LID_LEFTCLICK"), MidnightNameplates:Trans("LID_OPENSETTINGS")}, {MidnightNameplates:Trans("LID_RIGHTCLICK"), MidnightNameplates:Trans("LID_OPENSETTINGS")}, {MidnightNameplates:Trans("LID_SHIFTRIGHTCLICK"), MidnightNameplates:Trans("LID_HIDEMINIMAPBUTTON")}},
            ["funcL"] = function() MidnightNameplates:ToggleSettings() end,
            ["funcR"] = function() MidnightNameplates:ToggleSettings() end,
            ["funcSR"] = function()
                MidnightNameplates:SV(MNNP, "SHOWMINIMAPBUTTON", false)
                MidnightNameplates:HideMMBtn("MidnightNameplates")
                MidnightNameplates:MSG("Minimap Button is now hidden.")
            end,
            ["addoncompEnabled"] = MidnightNameplates:GV(MNNP, "ADDONCOMPARTMENT", true),
            ["dbkey"] = "SHOWMINIMAPBUTTON"
        })

        MidnightNameplates:InitSettings()
        C_Timer.After(2, TryShowWhatsNew)
    end
end)

function MidnightNameplates:ToggleSettings()
    if mn_settings == nil then return end
    mn_settings:Toggle()
end

local function GetCollapsed(key)
    if key == nil then return nil end
    if type(MNNP) ~= "table" then return nil end
    if type(MNNP["COLLAPSED"]) ~= "table" then return nil end
    return MNNP["COLLAPSED"][key]
end

local function SetCollapsed(key, collapsed)
    if key == nil then return end
    if type(MNNP) ~= "table" then return end
    if type(MNNP["COLLAPSED"]) ~= "table" then MNNP["COLLAPSED"] = {} end
    if collapsed then
        MNNP["COLLAPSED"][key] = true
    else
        MNNP["COLLAPSED"][key] = nil
    end
end

local function ForEachPlate(func)
    if C_NamePlate == nil then return end
    if C_NamePlate.GetNamePlates == nil then return end
    for _, plate in ipairs(C_NamePlate.GetNamePlates()) do
        if plate and plate.MINA then
            local unit = plate.namePlateUnitToken
            if unit == nil and plate.MINA_CB then unit = plate.MINA_CB.unit end
            func(plate, unit)
        end
    end
end

local function UpdateNames()
    ForEachPlate(function(plate, unit) MidnightNameplates:SetName(plate, unit) end)
end

local function AddCategory(key, level, navIcon, navSection)
    mn_settings:AddCategory({
        ["label"] = "LID_" .. key,
        ["key"] = key,
        ["search"] = key,
        ["level"] = level,
        ["navIcon"] = navIcon,
        ["navSection"] = navSection
    })
end

local function AddCheckbox(key, default, func)
    mn_settings:AddCheckbox({
        ["label"] = "LID_" .. key,
        ["search"] = key,
        ["value"] = MidnightNameplates:GV(MNNP, key, default),
        ["func"] = function(value)
            MidnightNameplates:SV(MNNP, key, value)
            if func then func(value) end
        end
    })
end

local function AddSlider(key, default, min, max, step, decimals, func)
    mn_settings:AddSlider({
        ["label"] = "LID_" .. key,
        ["search"] = key,
        ["value"] = MidnightNameplates:GV(MNNP, key, default),
        ["min"] = min,
        ["max"] = max,
        ["step"] = step,
        ["decimals"] = decimals,
        ["func"] = function(value)
            MidnightNameplates:SV(MNNP, key, value)
            if func then func(value) end
        end
    })
end

function MidnightNameplates:InitSettings()
    MNNP = MNNP or {}
    if MNNP["SHOWMINIMAPBUTTON"] == nil then MNNP["SHOWMINIMAPBUTTON"] = MidnightNameplates:GetWoWBuild() ~= "RETAIL" end
    if MNNP["BARWIDTH"] == nil then MNNP["BARWIDTH"] = 140 end
    if MNNP["BARHEIGHT"] == nil then MNNP["BARHEIGHT"] = 9 end
    if MNNP["FONTSIZE"] == nil then MNNP["FONTSIZE"] = 2 end
    if MNNP["SHOWLEVEL"] == nil then MNNP["SHOWLEVEL"] = true end
    if MNNP["TARGETARROWS"] == nil then MNNP["TARGETARROWS"] = false end
    if MNNP["POWERBAR"] == nil then MNNP["POWERBAR"] = true end
    if MNNP["CASTBAR"] == nil then MNNP["CASTBAR"] = true end
    if MNNP["MAXDEBUFFS"] == nil then MNNP["MAXDEBUFFS"] = 5 end
    MidnightNameplates:InitLanguage({
        ["getDB"] = function() return MNNP end
    })
    local design = MidnightNameplates:InitAddonDesign({
        ["getDB"] = function() return MNNP end
    })
    local title = format("|T%s:16:16:0:0|t MidnightNameplates v%s", MidnightNameplates:GetAddonIcon(), MidnightNameplates:GetVersion())
    mn_settings = MidnightNameplates:CreateUIWindow({
        ["name"] = "MidnightNameplatesSettings",
        ["pTab"] = {"CENTER"},
        ["width"] = math.max(MIN_WIDTH, MidnightNameplates:GV(MNNP, "WINDOWWIDTH", DEFAULT_WIDTH)),
        ["height"] = math.max(MIN_HEIGHT, MidnightNameplates:GV(MNNP, "WINDOWHEIGHT", DEFAULT_HEIGHT)),
        ["minWidth"] = MIN_WIDTH,
        ["minHeight"] = MIN_HEIGHT,
        ["navigation"] = "pages",
        ["navWidth"] = 192,
        ["design"] = design,
        ["onResize"] = function(width, height)
            MidnightNameplates:SV(MNNP, "WINDOWWIDTH", width)
            MidnightNameplates:SV(MNNP, "WINDOWHEIGHT", height)
        end,
        ["getCollapsed"] = function(key) return GetCollapsed(key) end,
        ["setCollapsed"] = function(key, collapsed) SetCollapsed(key, collapsed) end,
        ["title"] = title
    })

    MNNP["WHATSNEW"] = MNNP["WHATSNEW"] or {}
    if MidnightNameplates.CreateUIWhatsNew then
        whatsNew = MidnightNameplates:CreateUIWhatsNew({
            ["name"] = "MidnightNameplatesWhatsNew",
            ["title"] = title,
            ["db"] = MNNP["WHATSNEW"],
            ["since"] = "2026-12-28",
            ["getSettings"] = function() return mn_settings end
        })
        MidnightNameplates.WhatsNew = whatsNew
    end

    mn_settings:SuspendLayout()
    mn_settings:AddSearch()
    mn_settings:AddDiscordFooter("https://discord.gg/QXqHq4GpJX")

    AddCategory("NAMEPLATE", 1, "Interface\\Icons\\Ability_Hunter_SniperShot", "LID_NAV_FRAMES")
    AddCategory("SIZE", 2)
    AddSlider("BARWIDTH", 140, 80, 240, 10, 0, function(value)
        for _, bar in ipairs(MidnightNameplates:WidthBars()) do
            bar:SetWidth(value)
        end

        UpdateNames()
    end)

    AddSlider("BARHEIGHT", 9, 3, 20, 1, 0, function(value)
        for _, bar in ipairs(MidnightNameplates:HeightBars()) do
            bar:SetHeight(value)
        end
    end)

    AddCategory("TEXT", 2)
    AddSlider("FONTSIZE", 2, 1, 10, 1, 0, function(value)
        MidnightNameplates:UpdateFontObjects(value)
        UpdateNames()
    end)

    AddCheckbox("SHOWLEVEL", true, function() UpdateNames() end)
    AddCategory("TARGET", 2)
    AddCheckbox("TARGETARROWS", false, function() ForEachPlate(function(plate) MidnightNameplates:UpdateArrows(plate) end) end)
    AddCategory("BARS", 1, "Interface\\Icons\\Spell_Holy_SealOfSacrifice", "LID_NAV_BARS")
    AddCheckbox("POWERBAR", true, function(value)
        ForEachPlate(function(plate, unit)
            if value then
                MidnightNameplates:ShowPowerBar(plate)
                if unit then MidnightNameplates:UpdatePower(plate, unit) end
            else
                MidnightNameplates:HidePowerBar(plate)
            end
        end)
    end)

    AddCheckbox("CASTBAR", true, function(value)
        ForEachPlate(function(plate)
            if value then
                MidnightNameplates:ShowCastBar(plate)
            else
                MidnightNameplates:HideCastBar(plate)
            end
        end)
    end)

    AddCategory("AURAS", 1, "Interface\\Icons\\Spell_Holy_WordFortitude", "LID_NAV_DISPLAY")
    AddSlider("MAXDEBUFFS", 5, 1, 9, 1, 0, function() ForEachPlate(function(plate, unit) if unit then MidnightNameplates:UpdateDebuffs(plate, unit) end end) end)

    AddCategory("GENERAL", 1, "Interface\\Icons\\Trade_Engineering", "LID_NAV_ADDON")
    mn_settings:AddAddonGeneralSettings({
        ["getDB"] = function() return MNNP end,
        ["designAdded"] = "2026-12-28",
        ["mmBtnName"] = "MidnightNameplates",
        ["mmBtnKey"] = "SHOWMINIMAPBUTTON",
        ["mmBtnDefault"] = MidnightNameplates:GetWoWBuild() ~= "RETAIL",
        ["compAdded"] = "2026-12-28",
        ["whatsNew"] = whatsNew,
        ["whatsNewAdded"] = "2026-12-28"
    })

    if MidnightNameplates.SetUIDesign then MidnightNameplates:SetUIDesign(design) end
    if mn_settings.ApplyDesign then mn_settings:ApplyDesign() end
    mn_settings:ResumeLayout()
end
