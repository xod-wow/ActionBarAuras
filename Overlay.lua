local _, addon = ...

-- AuraButton is not managing the border, it's fixed, since we don't need
-- the color to change depending on auraData.dispelName.


--[[--------------------------------------------------------------------------]]--

local AuraDurationFormatter = C_StringUtil.CreateSecondsFormatter()
AuraDurationFormatter:SetDefaultAbbreviation(Enum.SecondsFormatterAbbreviation.OneLetter)
AuraDurationFormatter:SetMinInterval(Enum.SecondsFormatterInterval.Seconds)
AuraDurationFormatter:SetDesiredUnitCount(1)
AuraDurationFormatter:SetMillisecondsThreshold(3)
AuraDurationFormatter:SetStripIntervalWhitespace(Enum.SecondsFormatterIntervalWhitespace.Strip)

local AuraColorCurve = C_CurveUtil.CreateColorCurve()
AuraColorCurve:SetType(Enum.LuaCurveType.Cosine)
AuraColorCurve:AddPoint(0.0, CreateColor(1, 0.5, 0.5))
AuraColorCurve:AddPoint(3.0, CreateColor(1, 1, 0.5))
AuraColorCurve:AddPoint(10.0, CreateColor(1, 1, 1))

local durationTextOptions = {
    textFormatter = AuraDurationFormatter,
    textColor = {
        curve = AuraColorCurve,
        property = Enum.DurationTextBindingProperty.RemainingDuration
    }
}

local function RaiseFrameAboveOther(frame, other)
    local level = other:GetFrameLevel()
    for _, child in ipairs({ other:GetChildren() }) do
        if child ~= frame then
            level = math.max(level, child:GetFrameLevel())
        end
    end
    frame:SetFrameLevel(level + 1)
end


--[[--------------------------------------------------------------------------]]--

addon.OverlayBaseMixin = {}

function addon.OverlayBaseMixin:Initialize(button, mixinSettings)
    if mixinSettings then
        Mixin(self, mixinSettings)
    end
    self:SetPoint("CENTER", button)
    RaiseFrameAboveOther(self, button)
    self:SizeToButton(button)
    self:SetDurationText(self.durationText, durationTextOptions)
    self:SetApplicationCount(self.stacksText)
    self:EnableMouse(false)
    PixelUtil.SetRoundLayoutToNearestPixelRecursively(self, true)
    self:Style()
end

function addon.OverlayBaseMixin:SizeToButton(button)
    self:SetSize(button:GetSize())
    local parentES = self:GetParent():GetEffectiveScale()
    local buttonES = button:GetEffectiveScale()
    self:SetScale(buttonES/parentES)
end

--- We're using a faux font flag for a fixed shadow setting
function addon.OverlayBaseMixin:StyleFontString(fontString, options)
    if options.fontFlags:contains("SHADOW") then
        local flags = options.fontFlags:gsub(",?SHADOW", "")
        fontString:SetShadowColor(0, 0, 0, 0.8)
        fontString:SetShadowOffset(1.5, -1.5)
        fontString:SetFont(options.fontFile, options.fontSize, flags)
    else
        fontString:SetShadowColor(0, 0, 0, 0)
        fontString:SetShadowOffset(0, 0)
        fontString:SetFont(options.fontFile, options.fontSize, options.fontFlags)
    end
    fontString:ClearAllPoints()
    fontString:SetPoint(options.point, self, options.point, options.x, options.y)
end

function addon.OverlayBaseMixin:Style()
    local p = addon.db.profile
    if p.duration.enable then
        self:StyleFontString(self.durationText, p.duration)
        self.durationText:Show()
    else
        self.durationText:Hide()
    end
    if p.stacks.enable then
        self:StyleFontString(self.stacksText, p.stacks)
        self.stacksText:Show()
    else
        self.stacksText:Hide()
    end
end


--[[--------------------------------------------------------------------------]]--

addon.OverlayAuraMixin = CreateFromMixins(addon.OverlayBaseMixin)

function addon.OverlayAuraMixin:Style()
    addon.OverlayBaseMixin.Style(self)

    local p = addon.db.profile
    if p.overlay.enable then
        if tonumber(p.overlay.texture) or p.overlay.texture:find('\\', nil, true) then
            self.auraBorder:SetTexture(p.overlay.texture)
        else
            self.auraBorder:SetAtlas(p.overlay.texture)
        end
        local c = p.color[self.colorKey]
        self.auraBorder:SetVertexColor(c.r, c.g, c.b, c.a)
        self.auraBorder:Show()
    else
        self.auraBorder:Hide()
    end
end


--[[--------------------------------------------------------------------------]]--

addon.OverlayHighlightMixin = CreateFromMixins(addon.OverlayBaseMixin)

function addon.OverlayHighlightMixin:Initialize(button, mixinSettings)
    addon.OverlayBaseMixin.Initialize(self, button, mixinSettings)
    self.ProcLoop.FlipAnim:SetTarget(self.ProcLoopFlipbook)
    self:AddAuraShownAnimation(self.ProcLoop)
end

function addon.OverlayHighlightMixin:Style()
    addon.OverlayBaseMixin.Style(self)
    local c = addon.db.profile.color[self.colorKey]
    self.ProcLoopFlipbook:SetVertexColor(c.r, c.g, c.b, c.a)
end

function addon.OverlayHighlightMixin:SizeToButton(button)
    addon.OverlayBaseMixin.SizeToButton(self, button)

    local w, h = self:GetSize()
    self.ProcLoopFlipbook:SetSize(w * 1.4, h * 1.4)
end
