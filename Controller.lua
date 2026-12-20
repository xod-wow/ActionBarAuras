local _, addon = ...

--[[--------------------------------------------------------------------------]]--

addon.Controller = CreateFrame('Frame')

local ButtonManagersByActionButton = {}

function addon.Controller:CreateButtonManager(button)
    if not ButtonManagersByActionButton[button] then
        local bm = CreateFromMixins(addon.ButtonManagerMixin)
        bm:Initialize(button)
        ButtonManagersByActionButton[button] = bm
    end
    return ButtonManagersByActionButton[button]
end

function addon.Controller:GetButtonManager(button)
    return ButtonManagersByActionButton[button]
end

function addon.Controller:UpdateFiltersAll()
    for _, buttonManager in pairs(ButtonManagersByActionButton) do
        buttonManager:UpdateFilters()
    end
end

function addon.Controller:UpdateWeaponEnchantOverlayAll()
    for _, buttonManager in pairs(ButtonManagersByActionButton) do
        buttonManager:UpdateWeaponEnchantOverlay()
    end
end

function addon.Controller:StyleAll()
    for _, buttonManager in pairs(ButtonManagersByActionButton) do
        buttonManager:Style()
    end
end

function addon.Controller:ResizeAll()
    for _, buttonManager in pairs(ButtonManagersByActionButton) do
        buttonManager:SizeToButton()
    end
end

function addon.Controller:Initialize()
    self:UpdateWeaponEnchantState()
    self:RegisterEvent('PLAYER_TARGET_CHANGED')
    self:RegisterEvent('WEAPON_ENCHANT_CHANGED')
    self:RegisterEvent('WEAPON_SLOT_CHANGED')
    self:SetScript('OnEvent', self.OnEvent)
    addon.InitializeBarIntegrations()
end

-- This could be abstracted out to something akin to an AuraContainer that
-- manages its own state and updating, but it's not worth it for what is
-- likely to be the single case ever.

local AuraContainerItemEnchantmentToInventorySlot = AuraContainerItemEnchantmentToInventorySlot

function addon.Controller:UpdateWeaponEnchantState()
    addon.weaponEnchantState = {}
    for _, slot in pairs(AuraContainerItemEnchantmentToInventorySlot) do
        local info = C_PaperDollInfo.GetTemporaryEnchantmentInfo(slot)
        if info then
            local name = addon.GetWeaponEnchantName(info.enchantID)
            if name ~= nil then
                addon.weaponEnchantState[name] = info
            end
        end
    end
end

function addon.Controller:OnEvent(event)
    if event == 'PLAYER_TARGET_CHANGED' then
        self:UpdateFiltersAll()
    elseif event == 'WEAPON_ENCHANT_CHANGED' or event == 'WEAPON_SLOT_CHANGED' then
        self:UpdateWeaponEnchantState()
        self:UpdateWeaponEnchantOverlayAll()
    end
end
