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

-- Initialize doesn't Style() so it can be used on OnLoad before db exists.
-- Caller must Style() at an appropriate point.

function addon.OverlayBaseMixin:Initialize(button)
    self:SetPoint("CENTER", button)
    RaiseFrameAboveOther(self, button)
    self:SizeToButton(button)
    self:SetDurationText(self.durationText, durationTextOptions)
    self:SetApplicationCount(self.stacksText)
    self:EnableMouse(false)
    PixelUtil.SetRoundLayoutToNearestPixelRecursively(self, true)
end

function addon.OverlayBaseMixin:InitializeDirect(button)
    self:SetPoint("CENTER", button)
    RaiseFrameAboveOther(self, button)
    self:SizeToButton(button)

    self.durationBinding = C_DurationUtil.CreateDurationTextBinding()
    self.durationBinding:SetFontString(self.durationText)
    self.durationBinding:SetTextColorCurve(AuraColorCurve, Enum.DurationTextBindingProperty.RemainingDuration)
    self.durationBinding:SetFormatter(AuraDurationFormatter)

    self:EnableMouse(false)
    PixelUtil.SetRoundLayoutToNearestPixelRecursively(self, true)
    self:HookScript('OnHide', self.OnHideDirect)
end

function addon.OverlayBaseMixin:InitializeDemo(button)
    self:InitializeDirect(button)

    local duration = C_DurationUtil.CreateDuration()
    self.durationBinding:SetDuration(duration)
    self.durationBinding:Enable()

    local function OnUpdate()
        if duration:HasExpired() then
            duration:SetTimeFromStart(GetTime(), 15)
        end
    end

    local function OnShow()
        self.stacksText:SetFormattedText("%d", math.random(4) + 1)
        self:SetScript('OnUpdate', OnUpdate)
    end

    local function OnHide()
        self:SetScript('OnUpdate', nil)
    end

    self:HookScript('OnShow', OnShow)
    self:HookScript('OnHide', OnHide)
end

function addon.OverlayBaseMixin:SizeToButton(button)
    self:SetSize(button:GetSize())
    local parentES = self:GetParent():GetEffectiveScale()
    local buttonES = button:GetEffectiveScale()
    self:SetScale(buttonES/parentES)
end

--- We're using a faux font flag for a fixed shadow setting
function addon.OverlayBaseMixin:StyleFontString(fontString, options)
    local flags = options.fontFlags
    if options.fontFlags:contains("SHADOW") then
        flags = flags:gsub(",?SHADOW", "")
        fontString:SetShadowColor(0, 0, 0, 0.8)
        fontString:SetShadowOffset(1.5, -1.5)
    else
        fontString:SetShadowColor(0, 0, 0, 0)
        fontString:SetShadowOffset(0, 0)
    end
    -- If the font you had chosen disappears FontString:SetFont() throws a lua
    -- exception instead of behaving nicely (weirdly, EditBox:SetFont() behaves
    -- nicely).
    pcall(fontString.SetFont, fontString, options.fontFile, options.fontSize, flags)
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

function addon.OverlayBaseMixin:SetAsDirect(endTime, stackCount)
    if endTime then
        local duration = C_DurationUtil.CreateDuration()
        duration:SetTimeSpan(GetTime(), endTime)
        self.durationBinding:SetDuration(duration)
        self.durationBinding:Enable()
    else
        self.durationBinding:Disable()
        self.durationText:SetText('')
    end
    if stackCount and stackCount > 0 then
        self.stacksText:SetText(stackCount)
    else
        self.stacksText:SetText('')
    end
end

function addon.OverlayBaseMixin:OnHideDirect()
    self.durationBinding:Disable()
    self.durationText:SetText('')
    self.stacksText:SetText('')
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
        local c = p[self.optionKey].color
        self.auraBorder:SetVertexColor(c.r, c.g, c.b, c.a)
        self.auraBorder:Show()
    else
        self.auraBorder:Hide()
    end
end


--[[--------------------------------------------------------------------------]]--

addon.OverlayHighlightMixin = CreateFromMixins(addon.OverlayBaseMixin)

function addon.OverlayHighlightMixin:Initialize(button)
    addon.OverlayBaseMixin.Initialize(self, button)
    self.ProcLoop.FlipAnim:SetTarget(self.ProcLoopFlipbook)
    self:AddAuraShownAnimation(self.ProcLoop)
end

function addon.OverlayHighlightMixin:InitializeDemo(button)
    addon.OverlayBaseMixin.InitializeDemo(self, button)
    self.ProcLoop.FlipAnim:SetTarget(self.ProcLoopFlipbook)
    self:HookScript('OnShow', function () self.ProcLoop:Play() end)
    self:HookScript('OnHide', function () self.ProcLoop:Stop() end)
end

function addon.OverlayHighlightMixin:Style()
    addon.OverlayBaseMixin.Style(self)
    local c = addon.db.profile[self.optionKey].color
    self.ProcLoopFlipbook:SetVertexColor(c.r, c.g, c.b, c.a)
end

function addon.OverlayHighlightMixin:SizeToButton(button)
    addon.OverlayBaseMixin.SizeToButton(self, button)

    -- The atlas has a bunch of empty space around the elements and needs to be
    -- scaled up to overlap the border of the button. I suspect it is one pixel
    -- offset too, but this looks good enough.
    local w, h = self:GetSize()
    self.ProcLoopFlipbook:SetSize(w * 1.5, h * 1.5)
end
