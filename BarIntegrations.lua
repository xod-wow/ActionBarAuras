local _, addon = ...

local GetActionInfo = GetActionInfo

-- Generic ---------------------------------------------------------------------

local function GenericGetActionID(actionButton)
    return actionButton.action
end

local function GenericGetActionInfo(actionButton)
    return GetActionInfo(actionButton.action)
end

local function GenericInitButton(actionButton)
    local bm = addon.Controller:CreateButtonManager(actionButton)
    if not bm.isHooked then
        bm.GetActionID = GenericGetActionID
        bm.GetActionInfo = GenericGetActionInfo
        hooksecurefunc(actionButton, 'UpdateAction', function () bm:UpdateFilters() end)
        bm:UpdateFilters()
        bm.isHooked = true
    end
end


-- Blizzard --------------------------------------------------------------------

-- It is possible to only init visible bars and register for the proxy setting
-- to initialize later, but the performance increase is almost certainly not
-- worth bothering with.
--
-- local setting = "PROXY_SHOW_ACTIONBAR_"..i
-- isVisible = Settings.GetValue(setting)
-- Settings.SetOnValueChangedCallback(setting, function () end)

local BlizzardActionBars = {
    MainActionBar,
    MultiBarBottomLeft,
    MultiBarBottomRight,
    MultiBarRight,
    MultiBarLeft,
    MultiBar5,
    MultiBar6,
    MultiBar7,
}

local function InitializeBlizzard()
    for _, actionBar in ipairs(BlizzardActionBars) do
        for _, actionButton in ipairs(actionBar.actionButtons) do
            GenericInitButton(actionButton)
        end
    end
end


-- Dominos ---------------------------------------------------------------------

local function InitializeDominos()
    for actionButton in Dominos.ActionButtons:GetAll() do
        GenericInitButton(actionButton)
    end
    hooksecurefunc(Dominos.ActionButton, 'OnCreate', GenericInitButton)
end


-- LibActionButton-1.0 and derivatives -----------------------------------------
-- Covers ElvUI, Bartender. TukUI reuses the Blizzard buttons

local function LABGetActionID(actionButton)
    local actionType, action = actionButton:GetAction()
    if actionType == "action" then
        return action
    end
end

local function LABGetActionInfo(actionButton)
    local actionType, action = actionButton:GetAction()
    if actionType == "action" then
        return GetActionInfo(action)
    else
        return actionType, action
    end
end

local function LABInitButton(event, actionButton)
    local bm = addon.Controller:CreateButtonManager(actionButton)
    bm.GetActionID = LABGetActionID
    bm.GetActionInfo = LABGetActionInfo
    actionButton:HookScript('OnHide', function () bm:UpdateFilters() end)
    -- Only call for dynamically created buttons, at Initialize() time the
    -- UnitState hasn't be set up yet and will error due to missing units.
    if event ~= nil then bm:UpdateFilters() end
end

-- LAB doesn't fire OnButtonCreated until the end of CreateButton but
-- fires OnButtonUpdate in the middle, so we get Update before Create,
-- hence the "if".

local function LABUpdateButton(_event, actionButton)
    local bm = addon.Controller:GetButtonManager(actionButton)
    if bm then bm:UpdateFilters() end
end

local function LABInitAllButtons(lib)
    for actionButton in pairs(lib:GetAllButtons()) do
        LABInitButton(nil, actionButton)
    end
end

local function InitializeLAB(lib)
    LABInitAllButtons(lib)
    lib.RegisterCallback(addon, 'OnButtonCreated', LABInitButton)
    lib.RegisterCallback(addon, 'OnButtonUpdate', LABUpdateButton)
end


-- EUI and EUIStandaloneActionBars ---------------------------------------------

local function InitializeEUI()
    for i = 1, 180 do
        local actionButton = _G["EABButton"..i]
        if actionButton then
            GenericInitButton(actionButton)
        end
    end
end


-- Init ------------------------------------------------------------------------

function addon.InitializeBarIntegrations()

    -- Dominos
    if Dominos ~= nil then
        InitializeDominos()
        return
    end

    -- EllesmereUI and EUIStandAloneActionBars
    if _G.EABButton1 ~= nil then
        InitializeEUI()
        return
    end

    -- LibActionButton-1.0
    -- A few addons (most noteably ElvUI) use their own private version of
    -- LibActionButton with a suffix added to the name.
    for name, lib in LibStub:IterateLibraries() do
        if name:startswith('LibActionButton-1.0') then
            InitializeLAB(lib)
            -- The presence of LibActionButton does not necessarily mean that
            -- something else has taken over providing all the action bars.
            -- So we have to *not* return and also overlay the Blizzard bars.
        end
    end

    -- Default option if nothing else matched
    InitializeBlizzard()
end
