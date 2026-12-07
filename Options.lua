--[[----------------------------------------------------------------------------

    ActionBarAuras
    Copyright 2026 Mike "Xodiv" Battersby

----------------------------------------------------------------------------]]--

local _, addon = ...

local fontFile, fontSize, fontFlags = NumberFontNormal:GetFont()
fontSize = math.floor(fontSize + 0.5)

local DefaultAbility = {
    enable = true,
    enableDefault = true,
    linkedSpellIDs = { },
}

addon.defaults = {
    profile = {
        color = {
            buff    = { r=0.00, g=0.70, b=0.00, a=0.50 },
            debuff  = { r=1.00, g=0.00, b=0.00, a=0.50 },
            purge   = { r=0.00, g=0.70, b=0.70, a=0.50 },
            soothe  = { r=0.70, g=0.70, b=0.00, a=0.50 },
        },
        overlay = {
            enable = true,
            texture = [[Interface\AddOns\ActionBarAuras\Textures\Overlay]],
        },
        duration = {
            enable = true,
            fontFile = fontFile,
            fontSize = fontSize,
            fontFlags = fontFlags,
            point="BOTTOMLEFT",
            x=3,
            y=3,
        },
        stacks = {
            enable = true,
            fontFile = fontFile,
            fontSize = fontSize,
            fontFlags = fontFlags,
            point="TOPLEFT",
            x=3,
            y=-3,
        },
        soothe = {
            enable = true,
        },
        purge = {
            enable = true,
        },
        abilities = {
            ['*'] = DefaultAbility,
        }
    },
}

function addon.InitializeOptions()
    addon.db = LibStub("AceDB-3.0"):New("ActionBarAurasDB", addon.defaults, true)
end
