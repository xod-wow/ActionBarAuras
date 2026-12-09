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

    local buff = p.buff.color
    self.BuffColor.Color:SetVertexColor(buff.r, buff.g, buff.b, buff.a)
    self.BuffColor.Text:SetTextColor(buff.r, buff.g, buff.b)
    self.BuffColor:SetScript('OnClick', function () self:OpenColorPicker(buff) end)

    local debuff = p.debuff.color
    self.DebuffColor.Color:SetVertexColor(debuff.r, debuff.g, debuff.b, debuff.a)
    self.DebuffColor.Text:SetTextColor(debuff.r, debuff.g, debuff.b)
    self.DebuffColor:SetScript('OnClick', function () self:OpenColorPicker(debuff) end)

--@debug@
    local purge = p.purge.color
    self.PurgeColor.Color:SetVertexColor(purge.r, purge.g, purge.b, purge.a)
    self.PurgeColor.Text:SetTextColor(purge.r, purge.g, purge.b)
    self.PurgeColor:SetScript('OnClick', function () self:OpenColorPicker(purge) end)

    local soothe = p.soothe.color
    self.SootheColor.Color:SetVertexColor(soothe.r, soothe.g, soothe.b, soothe.a)
    self.SootheColor.Text:SetTextColor(soothe.r, soothe.g, soothe.b)
    self.SootheColor:SetScript('OnClick', function () self:OpenColorPicker(soothe) end)
--@end-debug@
end

function addon.CorePanelMixin:UpdateDemo()
    self.DemoBuff.Overlay:Style()
    self.DemoDebuff.Overlay:Style()
--@debug@
    self.DemoPurge.Overlay:Style()
    self.DemoSoothe.Overlay:Style()
--@end-debug@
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

    self.DemoBuff:SetNormalTexture(135992)
    self.DemoBuff.Overlay:InitializeDemo(self.DemoBuff)

    self.DemoDebuff:SetNormalTexture(136118)
    self.DemoDebuff.Overlay:InitializeDemo(self.DemoDebuff)

--@debug@
    self.DemoPurge:SetNormalTexture(135729)
    self.DemoPurge.Overlay:InitializeDemo(self.DemoPurge)

    self.DemoSoothe:SetNormalTexture(132163)
    self.DemoSoothe.Overlay:InitializeDemo(self.DemoSoothe)
--@end-debug@

    _G["SLASH_"..addonName.."1"] = "/aba"
end

function addon.CorePanelMixin:OnShow()
    self:Setup()
end
