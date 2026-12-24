local _, ns = ...

--[[--------------------------------------------------------------------------]]--

ns.Controller = CreateFrame('Frame')

local ButtonManagersByActionButton = {}

function ns.Controller:CreateButtonManager(button)
    if not ButtonManagersByActionButton[button] then
        local bm = CreateFromMixins(ns.ButtonManagerMixin)
        bm:Initialize(button)
        ButtonManagersByActionButton[button] = bm
    end
    return ButtonManagersByActionButton[button]
end

function ns.Controller:GetButtonManager(button)
    return ButtonManagersByActionButton[button]
end

function ns.Controller:UpdateFiltersAll()
    for _, buttonManager in pairs(ButtonManagersByActionButton) do
        buttonManager:UpdateFilters()
    end
end

function ns.Controller:UpdateWeaponEnchantOverlayAll()
    for _, buttonManager in pairs(ButtonManagersByActionButton) do
        buttonManager:UpdateWeaponEnchantOverlay()
    end
end

function ns.Controller:StyleAll()
    for _, buttonManager in pairs(ButtonManagersByActionButton) do
        buttonManager:Style()
    end
end

function ns.Controller:ResizeAll()
    for _, buttonManager in pairs(ButtonManagersByActionButton) do
        buttonManager:SizeToButton()
    end
end

function ns.Controller:Initialize()
    self:UpdateWeaponEnchantState()
    self:RegisterEvent('PLAYER_TARGET_CHANGED')
    self:RegisterEvent('WEAPON_ENCHANT_CHANGED')
    self:RegisterEvent('WEAPON_SLOT_CHANGED')
    self:SetScript('OnEvent', self.OnEvent)
    ns.LinkedSpells:RegisterCallback(function () self:UpdateFiltersAll() end)
end

-- This could be abstracted out to something akin to an AuraContainer that
-- manages its own state and updating, but it's not worth it for what is likely
-- to be the single case ever. This only works because the temp enchants are
-- not secret at all, which could change. If it did, to make it work it would
-- be necessary for AuraButton to support filtering by enchantID. Or for them
-- to redo it all and use spellIDs.

local AuraContainerItemEnchantmentToInventorySlot = AuraContainerItemEnchantmentToInventorySlot

function ns.Controller:UpdateWeaponEnchantState()
    ns.weaponEnchantState = {}
    for _, slot in pairs(AuraContainerItemEnchantmentToInventorySlot) do
        local info = C_PaperDollInfo.GetTemporaryEnchantmentInfo(slot)
        if info then
            local name = ns.GetWeaponEnchantName(info.enchantID)
            if name ~= nil then
                ns.weaponEnchantState[name] = info
            end
        end
    end
end

function ns.Controller:OnEvent(event)
    if event == 'PLAYER_TARGET_CHANGED' then
        self:UpdateFiltersAll()
    elseif event == 'WEAPON_ENCHANT_CHANGED' or event == 'WEAPON_SLOT_CHANGED' then
        self:UpdateWeaponEnchantState()
        self:UpdateWeaponEnchantOverlayAll()
    end
end
