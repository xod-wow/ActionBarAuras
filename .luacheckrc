exclude_files = {
    ".luacheckrc",
    ".release/",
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
    'ActionBarButtonEventsFrame',
    'ActionButtonUtil',
    'AuraContainerSortDirection',
    'AuraContainerSortMethod',
    'C_AddOns',
    'C_CooldownViewer',
    'C_CurveUtil',
    'C_DurationUtil',
    'C_Item',
    'C_PaperDollInfo',
    'C_RestrictedActions',
    'C_Spell',
    'C_SpellBook',
    'C_StringUtil',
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
    'GetTime',
    'GetValuesArray',
    'InCombatLockdown',
    'LibStub',
    'MainActionBar',
    'Mixin',
    'MultiBar5',
    'MultiBar6',
    'MultiBar7',
    'MultiBarBottomLeft',
    'MultiBarBottomRight',
    'MultiBarLeft',
    'MultiBarRight',
    'NUM_ACTIONBAR_BUTTONS',
    'NumberFontNormal',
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
    'hooksecurefunc',
    'WOW_PROJECT_ID',
}
