local addonName, addon = ...

local addonTitle = C_AddOns.GetAddOnTitle(addonName)

addon.CorePanelMixin = {}

function addon.CorePanelMixin:OpenColorPicker(colorTable)
    local info = {
        r = colorTable.r,
        g = colorTable.g,
        b = colorTable.b,
        opacity = colorTable.a,
        hasOpacity = true,
    }
    info.swatchFunc =
        function ()
            colorTable.r, colorTable.g, colorTable.b = ColorPickerFrame:GetColorRGB()
            colorTable.a = ColorPickerFrame:GetColorAlpha()
            self:Setup()
            addon.OnOptionsChanged()
        end
    info.cancelFunc =
        function ()
            colorTable.r, colorTable.g, colorTable.b, colorTable.a = ColorPickerFrame:GetPreviousValues()
            self:Setup()
            addon.OnOptionsChanged()
        end
    ColorPickerFrame:SetupColorPickerAndShow(info)
end

function addon.CorePanelMixin:Setup()
    local p = addon.db.profile

    self:UpdateDemo()

    local function SetStacksAnchor(point, x, y)
        p.stacks.point = point
        p.stacks.x = x
        p.stacks.y = y
        self:UpdateDemo()
        addon.OnOptionsChanged()
    end

    local function SetStacksFont(fontFile, fontSize, fontFlags)
        p.stacks.fontFile = fontFile
        p.stacks.fontSize = fontSize
        p.stacks.fontFlags = fontFlags
        self:UpdateDemo()
        addon.OnOptionsChanged()
    end

    self.StacksEnable:SetChecked(p.stacks.enable)
    self.StacksEnable:SetScript('OnClick',
        function (checkButton)
            p.stacks.enable = checkButton:GetChecked()
            self:UpdateDemo()
            addon.OnOptionsChanged()
        end)

    self.StacksFont:Setup(SetStacksFont, p.stacks.fontFile, p.stacks.fontSize, p.stacks.fontFlags)
    self.StacksAnchor:Setup(SetStacksAnchor, p.stacks.point, p.stacks.x, p.stacks.y)

    local function SetDurationAnchor(point, x, y)
        p.duration.point = point
        p.duration.x = x
        p.duration.y = y
        self:UpdateDemo()
        addon.OnOptionsChanged()
    end

    local function SetDurationFont(fontFile, fontSize, fontFlags)
        p.duration.fontFile = fontFile
        p.duration.fontSize = fontSize
        p.duration.fontFlags = fontFlags
        self:UpdateDemo()
        addon.OnOptionsChanged()
    end

    self.DurationEnable:SetChecked(p.duration.enable)
    self.DurationEnable:SetScript('OnClick',
        function (checkButton)
            p.duration.enable = checkButton:GetChecked()
            self:UpdateDemo()
            addon.OnOptionsChanged()
        end)

    self.DurationFont:Setup(SetDurationFont, p.duration.fontFile, p.duration.fontSize, p.duration.fontFlags)
    self.DurationAnchor:Setup(SetDurationAnchor, p.duration.point, p.duration.x, p.duration.y)

    self.OverlayEnable:SetChecked(p.overlay.enable)
    self.OverlayEnable:SetScript('OnClick',
        function (checkButton)
            p.overlay.enable = checkButton:GetChecked()
            self:UpdateDemo()
            addon.OnOptionsChanged()
        end)

    -- Possible textures?
    -- Round: talents-node-choiceflyout-circle-sheenmask

    self.OverlayTexture:SetText(p.overlay.texture)
    self.OverlayTexture:SetScript('OnEnterPressed',
        function (editBox)
            local tex = editBox:GetText()
            if tex == "" then
                tex = addon.defaults.profile.overlay.texture
                editBox:SetText(tex)
            end
            p.overlay.texture = tex
            self:UpdateDemo()
            addon.OnOptionsChanged()
        end)

    for _, b in ipairs(self.DemoButtons) do
        local key = b.optionKey
        b.Enable:SetChecked(p[key].enable)
        b.Enable:SetScript('OnClick',
            function (checkButton)
                p[key].enable = checkButton:GetChecked()
                self:UpdateDemo()
                addon.OnOptionsChanged()
            end)
        local c = p[key].color
        b.Color.Color:SetVertexColor(c.r, c.g, c.b, c.a)
        b.Color.Text:SetTextColor(c.r, c.g, c.b)
        b.Color:SetScript('OnClick', function () self:OpenColorPicker(c) end)
    end
end

function addon.CorePanelMixin:UpdateDemo()
    for _, b in ipairs(self.DemoButtons) do
        b.Overlay:Style()
    end
end

function addon.CorePanelMixin:OnLoad()

    self.Title:SetText(addonTitle)

    addon.category = Settings.RegisterCanvasLayoutCategory(self, addonTitle)
    Settings.RegisterAddOnCategory(addon.category)

    SlashCmdList[addonName] =
        function ()
            if not InCombatLockdown() then
                SettingsPanel:Open()
                SettingsPanel:SelectCategory(addon.category, true)
            end
            return true
        end

    _G["SLASH_"..addonName.."1"] = "/aba"

    self.DemoBuff:SetNormalTexture(135992)
    self.DemoBuff.Overlay:InitializeDemo(self.DemoBuff)

    self.DemoDebuff:SetNormalTexture(136118)
    self.DemoDebuff.Overlay:InitializeDemo(self.DemoDebuff)

    self.DemoPurge:SetNormalTexture(135729)
    self.DemoPurge.Overlay:InitializeDemo(self.DemoPurge)

    self.DemoSoothe:SetNormalTexture(132163)
    self.DemoSoothe.Overlay:InitializeDemo(self.DemoSoothe)
end

function addon.CorePanelMixin:OnShow()
    self:Setup()
end
