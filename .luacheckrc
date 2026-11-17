exclude_files = {
    ".luacheckrc",
    "Tests/",
    "Libs/",
}

-- https://luacheck.readthedocs.io/en/stable/warnings.html

ignore = {
    "11./BINDING_.*", -- Setting an undefined (Keybinding) global variable
    "212/self", -- Unused self
    "212/_.*", -- Unused arguments when prefixed on purpose
    "432/self", -- Shadowing a local variable
    "631", -- line too long
}

globals = {
    'ABA',
    'SlashCmdList',
}

read_globals = {
    'ActionButtonUtil',
    'AuraContainerSortDirection',
    'AuraContainerSortMethod',
    'ColorPickerFrame',
    'CreateColor',
    'CreateDataProvider',
    'CreateFont',
    'CreateFrame',
    'CreateFromMixins',
    'CreateObjectPool',
    'CreateScrollBoxListLinearView',
    'CreateScrollBoxListTreeListView',
    'CreateTreeDataProvider',
    'C_AddOns',
    'C_CooldownViewer',
    'C_CurveUtil',
    'C_Item',
    'C_RestrictedActions',
    'C_Spell',
    'C_SpellBook',
    'C_StringUtil',
    'Dominos',
    'Enum',
    'EventRegistry',
    'FrameUtil',
    'GameFontNormal',
    'GameFontWhite',
    'GameTooltip',
    'GameTooltip_Hide',
    'GetActionInfo',
    'GetActionText',
    'GetFlyoutInfo',
    'GetFlyoutSlotInfo',
    'GetKeysArray',
    'GetMacroItem',
    'GetPhysicalScreenSize',
    'GetValuesArray',
    'InCombatLockdown',
    'LibStub',
    'Mixin',
    'NumberFontNormal',
    'NUM_ACTIONBAR_BUTTONS',
    'PixelUtil',
    'PlayerUtil',
    'RunNextFrame',
    'ScrollBoxConstants',
    'ScrollUtil',
    'SelectionBehaviorMixin',
    'Settings',
    'SettingsPanel',
    'Spell',
    'UIParent',
    'UnitCanAssist',
}
