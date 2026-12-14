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

    -- If the font you had chosen disappears FontString:SetFont() throws a lua
    -- exception instead of behaving nicely (weirdly, EditBox:SetFont() behaves
    -- nicely). Check and replace the fonts with the default if they are no
    -- longer available.

    local tester = CreateFrame('Frame'):CreateFontString()
    for _, k in ipairs({ 'duration', 'stacks' }) do
        local o = addon.db.profile[k]
        local ok = pcall(tester.SetFontString, tester, o.fontFile, fontSize, fontFlags)
        if not ok then
            o.fontFile = fontFile
        end
    end
end
