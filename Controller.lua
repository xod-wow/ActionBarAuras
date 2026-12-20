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

function addon.Controller:UpdateAll()
    for _, buttonManager in pairs(ButtonManagersByActionButton) do
        buttonManager:UpdateFilters()
    end
end

function addon.Controller:UpdateInsecureAuraAll()
    for _, buttonManager in pairs(ButtonManagersByActionButton) do
        buttonManager:UpdateInsecureAuraOverlay()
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
    self:RegisterEvent('PLAYER_TARGET_CHANGED')
    self:RegisterEvent('WEAPON_ENCHANT_CHANGED')
    self:RegisterEvent('WEAPON_SLOT_CHANGED')
    self:SetScript('OnEvent', self.OnEvent)
    addon.InitializeBarIntegrations()
end

function addon.Controller:ScheduleUpdate()
    self:SetScript('OnUpdate', self.UpdateAll)
    self:SetOnUpdateMode(Enum.OnUpdateMode.RunOnce)
end


function addon.Controller:OnEvent(event)
    if event == 'PLAYER_TARGET_CHANGED' then
        self:ScheduleUpdate()
    elseif event == 'WEAPON_ENCHANT_CHANGED' or event == 'WEAPON_SLOT_CHANGED' then
        self:UpdateInsecureAuraAll()
    end
end
