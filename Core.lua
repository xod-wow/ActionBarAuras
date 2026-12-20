local _, addon = ...

--[[----------------------------------------------------------------------]]--

local BadRestrictions = {
    Enum.AddOnRestrictionType.Combat,
    Enum.AddOnRestrictionType.Encounter,
    Enum.AddOnRestrictionType.ChallengeMode,
    Enum.AddOnRestrictionType.PvPMatch,
}

function addon.IsModifyAllowed()
    for _, r in ipairs(BadRestrictions) do
        if C_RestrictedActions.IsAddOnRestrictionActive(r) then
            return false
        end
    end
    return true
end


--[[----------------------------------------------------------------------]]--

-- From CooldownViewerSettingsDataProvider.lua
local ScanLinkedSpellsEvents = {
    ['ACTIVE_COMBAT_CONFIG_CHANGED'] = true,
    ['ACTIVE_PLAYER_SPECIALIZATION_CHANGED'] = true,
    ['ACTIVE_TALENT_GROUP_CHANGED'] = true,
    ['COOLDOWN_VIEWER_TABLE_HOTFIXED'] = true,
    ['PLAYER_EQUIPMENT_CHANGED'] = true,
    ['PLAYER_PVP_TALENT_UPDATE'] = true,
    ['SPELLS_CHANGED'] = true,
    ['TRAIT_CONFIG_UPDATED'] = true,
}

addon.Core = CreateFrame('Frame')

function addon.Core:Initialize()
    addon.InitializeOptions()
    addon.ScanLinkedSpells()
    addon.Controller:Initialize()
    self:RegisterEvent('ADDON_RESTRICTION_STATE_CHANGED')
end

local needsStyle = false
local needsResize = false

function addon.Core:OnEvent(event)
    if event == 'PLAYER_LOGIN' then
        self:Initialize()
    elseif ScanLinkedSpellsEvents[event] then
        addon.ScanLinkedSpells()
        addon.Controller:UpdateFiltersAll()
    elseif event == 'ADDON_RESTRICTION_STATE_CHANGED' then
        -- local type, state = ...
        if addon.IsModifyAllowed() then
            if needsStyle then
                addon.Controller:StyleAll()
                needsStyle = false
            end
            if needsResize then
                addon.Controller:ResizeAll()
                needsResize = false
            end
        end
    end
end

function addon.QueueResizeAll()
    needsResize = true
end

function addon.OnOptionsChanged()
    if addon.IsModifyAllowed() then
        addon.Controller:StyleAll()
    else
        needsStyle = true
    end
    addon.Controller:UpdateFiltersAll()
    addon.Controller:UpdateWeaponEnchantOverlayAll()
end

do
    addon.Core:SetScript('OnEvent', addon.Core.OnEvent)
    addon.Core:RegisterEvent('PLAYER_LOGIN')
end

--@debug@
ABA = addon
--@end-debug@
