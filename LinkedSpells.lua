local _, ns = ...

-- From CooldownViewerSettingsDataProvider.lua
local UpdateEvents = {
    ['ACTIVE_COMBAT_CONFIG_CHANGED'] = true,
    ['ACTIVE_PLAYER_SPECIALIZATION_CHANGED'] = true,
    ['ACTIVE_TALENT_GROUP_CHANGED'] = true,
    ['COOLDOWN_VIEWER_TABLE_HOTFIXED'] = true,
    ['PLAYER_EQUIPMENT_CHANGED'] = true,
    ['PLAYER_PVP_TALENT_UPDATE'] = true,
    ['SPELLS_CHANGED'] = true,
    ['TRAIT_CONFIG_UPDATED'] = true,
}

ns.LinkedSpells = CreateFrame('Frame')

-- These are per-spec but there's no point clearing them out I don't think.
-- [BarSpellName] = { [AuraSpellID] = true, ... }

function ns.LinkedSpells:AddLinkedSpellByName(spellName, linkedSpellID)
    self.linkedSpellsByName[spellName] = self.linkedSpellsByName[spellName] or {}
    self.linkedSpellsByName[spellName][linkedSpellID] = true
    self:QueueCallbacks()
end

function ns.LinkedSpells:AddLinkedSpellByID(spellID, linkedSpellID)
    local spell = Spell:CreateFromSpellID(spellID)
    if not spell:IsSpellEmpty() then
        spell:ContinueOnSpellLoad(
            function ()
                local spellName = spell:GetSpellName()
                self:AddLinkedSpellByName(spellName, linkedSpellID)
            end)
    end
end

-- TODO equipped items without spellID?
function ns.LinkedSpells:ScanLinkedSpells()
    for c = Enum.CooldownViewerCategoryMeta.MinValue, Enum.CooldownViewerCategoryMeta.MaxValue do
        for _, cooldownID in ipairs(C_CooldownViewer.GetCooldownViewerCategorySet(c, true)) do
            local info = C_CooldownViewer.GetCooldownViewerCooldownInfo(cooldownID)
            if info.spellID then
                self:AddLinkedSpellByID(info.spellID, info.spellID)
                for _, spellID in ipairs(info.linkedSpellIDs) do
                    self:AddLinkedSpellByID(info.spellID, spellID)
                    -- Also attach linked spells to anything with the same name.
                    -- E.g., the Whirlwind buff is attached to Improved Whirlwind
                    -- in the CDM but attach it to Whirlwind.
                    self:AddLinkedSpellByID(spellID, spellID)
                end
            end
        end
    end
    for _, info in ipairs(C_CooldownViewer.GetGroupBuffItems()) do
        self:AddLinkedSpellByID(info.spellID, info.spellID)
    end
end

function ns.LinkedSpells:GetLinkedSpellIDs(spellID)
    local spellIDs = { [spellID] = true }
    local name = C_Spell.GetSpellName(spellID)
    Mixin(spellIDs, self.linkedSpellsByName[name] or {})
    return spellIDs
end

function ns.LinkedSpells:GetRaidIncludeSpellIDs(spellID)
    local conf = ns.db.profile.abilities[spellID]
    local spellIDs = {}
    if conf.enableDefault then
        Mixin(spellIDs, ns.RaidBuffsBySpellID[spellID])
    end
    return spellIDs
end

function ns.LinkedSpells:GetIncludeSpellIDs(spellID)
    local conf = ns.db.profile.abilities[spellID]

    local spellIDs = {}

    if conf.enableDefault then
        Mixin(spellIDs, self:GetLinkedSpellIDs(spellID))

        -- Base spell if it's different
        local baseSpellID = C_Spell.GetBaseSpell(spellID)
        if baseSpellID ~= spellID then
            Mixin(spellIDs, self:GetLinkedSpellIDs(baseSpellID))
        end
    end

    Mixin(spellIDs, ns.db.profile.abilities[spellID].linkedSpellIDs)

    return spellIDs
end

function ns.LinkedSpells:OnEvent()
    self:ScanLinkedSpells()
end

function ns.LinkedSpells:Initialize()
    self.linkedSpellsByName = { }
    self.callbacks = {}
    self:SetScript('OnEvent', self.OnEvent)
    FrameUtil.RegisterFrameForEvents(self, GetKeysArray(UpdateEvents))
    self:ScanLinkedSpells()
end

function ns.LinkedSpells:RegisterCallback(cb)
    table.insert(self.callbacks, cb)
end

function ns.LinkedSpells:TriggerCallbacks()
    for _, cb in ipairs(self.callbacks) do
        cb()
    end
end

function ns.LinkedSpells:QueueCallbacks()
    self:SetScript('OnUpdate', self.TriggerCallbacks)
    self:SetOnUpdateMode(Enum.OnUpdateMode.RunOnce)
end
