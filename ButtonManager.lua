local _, ns = ...

--[[--------------------------------------------------------------------------]]--

-- Notes about raid buffs.
--
-- Mostly they match 'HELPFUL|RAID' and canApplyAura=true.
--
-- But, Blessing of the Bronze is all over the place. It has a different spell ID
-- per class, doesn't match 'RAID' and has canApplyAura=false.
--
-- If it worked properly we could have a separate filter definition for raid buffs
-- and not have to manually maintain all the spell data. I.e., add '!RAID' to
-- PLAYERBUFF and have a separate 'RAIDBUFF' with 'HELPFUL|RAID' (don't need
-- canApplyAura to be right since we are matching the spell on the bar by ID).
--
-- Could probably have one for RAID and a specific one for BotB, but I'm really
-- not liking how many of these AuraButtons I'm making already, and don't want
-- to add more FilterDefinitions unless they can be pulled out of a pool and only
-- applied to specific buttons.
--
-- Then again maybe it's not a big deal to have thousands of them if they are
-- mostly disabled.

local FilterDefinitions = {
    PLAYERBUFF = {
        unit = 'player',
        templateNames = { 'ABAOverlayAuraTemplate' },
        optionKey = 'buff',
        GetEnabled =
            function (_spellID)
                if not ns.db.profile.buff.enable then
                    return false
                end
                local canAssist = UnitCanAssist('player', 'player', true, true)
                return canAssist == true
            end,
        GetFilters =
            function (spellID)
                local candidateFilters, filterString = { isHelpful = true }
                if ns.IsRaidBuff(spellID) then
                    -- Note no 'RAID' on purpose (see commentary above).
                    filterString = 'HELPFUL|INCLUDE_NAME_PLATE_ONLY'
                    candidateFilters.includeSpellIDs = ns.LinkedSpells:GetRaidIncludeSpellIDs(spellID)
                else
                    filterString = 'HELPFUL|INCLUDE_NAME_PLATE_ONLY|PLAYER'
                    candidateFilters.includeSpellIDs = ns.LinkedSpells:GetIncludeSpellIDs(spellID)
                end
                return filterString, candidateFilters
            end
    },
    TARGETDEBUFF = {
        unit = 'target',
        templateNames = { 'ABAOverlayAuraTemplate' },
        optionKey = 'debuff',
        GetEnabled =
            function (_spellID)
                if not ns.db.profile.debuff.enable then
                    return false
                end
                local canAssist = UnitCanAssist('player', 'target', true, true)
                return canAssist == false
            end,
        GetFilters =
            function (spellID)
                local candidateFilters = { isHarmful = true }
                candidateFilters.includeSpellIDs = ns.LinkedSpells:GetIncludeSpellIDs(spellID)
                return 'HARMFUL|PLAYER', candidateFilters
            end
    },
    TARGETPURGE = {
        unit = 'target',
        templateNames = { 'ABAOverlayHighlightTemplate' },
        optionKey = 'purge',
        GetEnabled =
            function (spellID)
                if not ns.db.profile.purge.enable then
                    return false
                end
                local canAssist = UnitCanAssist('player', 'target', true, true)
                return not canAssist and ns.IsHostileDispel(spellID)
            end,
        GetFilters =
            function (_spellID)
                local candidateFilters = { isHelpful = true, isStealable = true }
                return 'HELPFUL', candidateFilters
            end,
    },
    TARGETSOOTHE = {
        unit = 'target',
        templateNames = { 'ABAOverlayHighlightTemplate' },
        optionKey = 'soothe',
        GetEnabled =
            function (spellID)
                if not ns.db.profile.soothe.enable then
                    return false
                end
                local canAssist = UnitCanAssist('player', 'target', true, true)
                return not canAssist and ns.IsDeenrage(spellID)
            end,
        GetFilters =
            function (_spellID)
                local candidateFilters = {
                    isHelpful = true,
                    includeDispelTypes = { Enrage = true }
                }
                return 'HELPFUL', candidateFilters
            end,
    },
}


--[[--------------------------------------------------------------------------]]--

ns.ButtonManagerMixin = {}

function ns.ButtonManagerMixin:GetActionID()
    return self.GetActionID(self.button)
end

function ns.ButtonManagerMixin:GetActionSpellID()
    local actionID = self.GetActionID(self.button)
    local actionType, id, actionSubType = self.GetActionInfo(self.button)
    if (actionType =="spell" or actionSubType == "spell") and id then
        return id
    elseif actionType == "item" then
        local _, spellID = C_Item.GetItemSpell(id)
        return spellID
    elseif actionType == "macro" and actionSubType == "item" and actionID then
        local actionName = GetActionText(actionID)
        local _, link = GetMacroItem(actionName)
        if link then
            local _, spellID = C_Item.GetItemSpell(link)
            return spellID
        end
    end
end


local function IsSpellDisabled(spellID)
    if not spellID then
        return true
    else
        return not ns.db.profile.abilities[spellID].enable
    end
end

function ns.ButtonManagerMixin:ShouldDisable(fd, spellID)
    if IsSpellDisabled(spellID) then
        return true
    elseif not fd.GetEnabled(spellID) then
        return true
    end
end


function ns.ButtonManagerMixin:CreateAuraSlotOverlay(fd)
    local options = {
        sortMethod = AuraContainerSortMethod.ExpirationOnly,
        sortDirection = AuraContainerSortDirection.Reverse,
        templateNames = fd.templateNames,
        initializeFrame =
            function (f)
                f.optionKey = fd.optionKey
                f:Initialize(self.button)
                f:Style()
            end
    }
    return fd.AuraContainer:AddAuraSlot(self.slotName, "", options)
end

function ns.ButtonManagerMixin:Initialize(button)
    self.button = button
    self.slotName = button:GetName()
    self.overlays = {}
    for name, fd in pairs(FilterDefinitions) do
        self.overlays[name] = self:CreateAuraSlotOverlay(fd)
    end
    self.overlays['WEAPONENCHANT'] = self:CreateWeaponEnchantOverlay()
    button:HookScript('OnSizeChanged', function () self:SizeToButton() end)
    button:HookScript('OnHide', function () self:UpdateAll() end)
end

function ns.ButtonManagerMixin:UpdateAll()
    self:UpdateFilters()
    self:UpdateWeaponEnchantOverlay()
end

function ns.ButtonManagerMixin:UpdateFilters()
    local isVisible = self.button:IsVisible()
    local spellID = self:GetActionSpellID()
    -- Not looping over .overlays because they are not all AuraButton
    for _, fd in pairs(FilterDefinitions) do
        if not isVisible or spellID == nil then
            fd.AuraContainer:SetAuraSlotEnabled(self.slotName, false)
        elseif self:ShouldDisable(fd, spellID) then
            fd.AuraContainer:SetAuraSlotEnabled(self.slotName, false)
        else
            local filterString, candidateFilters = fd.GetFilters(spellID)
            fd.AuraContainer:SetAuraSlotFilterString(self.slotName, filterString)
            fd.AuraContainer:SetAuraSlotCandidateFilters(self.slotName, candidateFilters)
            fd.AuraContainer:SetAuraSlotEnabled(self.slotName, true)
        end
    end
end

function ns.ButtonManagerMixin:CreateWeaponEnchantOverlay()
    local overlay = CreateFrame('Button', nil, UIParent, 'ABAOverlayAuraTemplate')
    overlay.optionKey = 'buff'
    overlay:InitializeDirect(self.button)
    overlay:Style()
    overlay:Hide()
    return overlay
end

function ns.ButtonManagerMixin:UpdateWeaponEnchantOverlay()
    local spellID = self:GetActionSpellID()
    local overlay = self.overlays.WEAPONENCHANT
    if spellID and ns.db.profile.buff.enable then
        local spellName = C_Spell.GetSpellName(spellID)
        local info = ns.weaponEnchantState[spellName]
        if info then
            local name = ns.GetWeaponEnchantName(info.enchantID)
            if name ~= nil and name == spellName then
                if info.hasExpirationTime then
                    local expireTime = GetTime() + (info.remainingTimeMs/1000)
                    overlay:SetAsDirect(expireTime, info.chargesRemaining)
                else
                    overlay:SetAsDirect(nil, info.chargesRemaining)
                end
                overlay:Show()
                return
            end
        end
    end
    overlay:Hide()
end

function ns.ButtonManagerMixin:Style()
    for _, overlay in pairs(self.overlays) do
        overlay:Style()
    end
end

function ns.ButtonManagerMixin:SizeToButton()
    if ns.IsModifyAllowed() then
        for _, overlay in pairs(self.overlays) do
            overlay:SizeToButton(self.button)
        end
    else
        ns.QueueResizeAll()
    end
end

-- Create the AuraContainers before PLAYER_LOGIN
do
    for _, fd in pairs(FilterDefinitions) do
        fd.AuraContainer = CreateFrame('AuraContainer', nil, nil, 'CustomAuraContainerTemplate')
        fd.AuraContainer:SetUnit(fd.unit)
    end
end
