local _, addon = ...

--[[--------------------------------------------------------------------------]]--

local UpdateAllAurasEvents = {
    ['PLAYER_TARGET_CHANGED'] = true,
}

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

function addon.Controller:StyleAll()
    for _, buttonManager in pairs(ButtonManagersByActionButton) do
        buttonManager:Style()
    end
end

function addon.Controller:ResizeAll()
    for _, buttonManager in pairs(ButtonManagersByActionButton) do
        buttonManager:ResizeToButton()
    end
end

function addon.Controller:Initialize()
    self:SetScript('OnEvent', self.OnEvent)
    FrameUtil.RegisterFrameForEvents(self, GetKeysArray(UpdateAllAurasEvents))
    addon.InitializeBarIntegrations()
end

-- Events seem to be dispatched in order of registration, but we should
-- assume it's random. Give buttons a chance to do all their stuff
-- first in their event handlers and trigger next frame.

function addon.Controller:ScheduleUpdate()
    self:SetScript('OnUpdate', self.OnUpdateOneShot)
end

function addon.Controller:OnUpdateOneShot()
    self:UpdateOverlayFilters()
    self:SetScript('OnUpdate', nil)
end

function addon.Controller:OnEvent(event)
    if UpdateAllAurasEvents[event] then
        self:ScheduleUpdate()
    end
end
