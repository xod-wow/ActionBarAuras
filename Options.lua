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
        buff = {
            enable  = true,
            color   = { r=0.00, g=0.70, b=0.00, a=0.50 },
        },
        debuff = {
            enable  = true,
            color   = { r=1.00, g=0.00, b=0.00, a=0.50 },
        },
        purge = {
            enable  = true,
            color   = { r=0.00, g=1.00, b=1.00, a=1.00 },
        },
        soothe = {
            enable  = true,
            color   = { r=1.00, g=0.50, b=0.00, a=1.00 },
        },
        abilities = {
            ['*'] = DefaultAbility,
        }
    },
}

function addon.InitializeOptions()
    addon.db = LibStub("AceDB-3.0"):New("ActionBarAurasDB", addon.defaults, true)
end
