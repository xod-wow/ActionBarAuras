local _, ns = ...

--[[----------------------------------------------------------------------]]--

local BadRestrictions = {
    Enum.AddOnRestrictionType.Combat,
    Enum.AddOnRestrictionType.Encounter,
    Enum.AddOnRestrictionType.ChallengeMode,
    Enum.AddOnRestrictionType.PvPMatch,
}

function ns.IsModifyAllowed()
    for _, r in ipairs(BadRestrictions) do
        if C_RestrictedActions.IsAddOnRestrictionActive(r) then
            return false
        end
    end
    return true
end


--[[----------------------------------------------------------------------]]--

ns.Core = CreateFrame('Frame')

function ns.Core:Initialize()
    ns.InitializeOptions()
    ns.LinkedSpells:Initialize()
    ns.Controller:Initialize()
    ns.InitializeBarIntegrations()
    self:RegisterEvent('ADDON_RESTRICTION_STATE_CHANGED')
end

local needsStyle = false
local needsResize = false

function ns.Core:OnEvent(event)
    if event == 'PLAYER_LOGIN' then
        self:Initialize()
    elseif event == 'ADDON_RESTRICTION_STATE_CHANGED' then
        -- local type, state = ...
        if ns.IsModifyAllowed() then
            if needsStyle then
                ns.Controller:StyleAll()
                needsStyle = false
            end
            if needsResize then
                ns.Controller:ResizeAll()
                needsResize = false
            end
        end
    end
end

function ns.QueueResizeAll()
    needsResize = true
end

function ns.OnOptionsChanged()
    if ns.IsModifyAllowed() then
        ns.Controller:StyleAll()
    else
        needsStyle = true
    end
    ns.Controller:UpdateFiltersAll()
    ns.Controller:UpdateWeaponEnchantOverlayAll()
end

do
    ns.Core:SetScript('OnEvent', ns.Core.OnEvent)
    ns.Core:RegisterEvent('PLAYER_LOGIN')
end

--@debug@
ABA = ns
--@end-debug@
