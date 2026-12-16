local _, addon = ...

local DeenrageSpells

if WOW_PROJECT_ID == 1 then

    DeenrageSpells = {
        [  2908] = true,                        -- Soothe (Druid)
        [ 19801] = true,                        -- Tranquilizing Shot (Hunter)
        [  5938] = true,                        -- Shiv (Rogue)
        [115078] = function ()                  -- Paralysis (Monk) with Pressure Points
            return C_SpellBook.IsSpellKnown(450432)
        end,
        [372048] = function ()                  -- Oppresing Roar (Evoker) with Overawe
            return C_SpellBook.IsSpellKnown(374346)
        end,
    }

elseif WOW_PROJECT_ID == 18 then

    DeenrageSpells = {
        [ 19801] = true,                        -- Tranquilizing Shot (Hunter)
    }

end

local DeenrageSpellsByName = {}
for spellID in pairs(DeenrageSpells) do
    local name = C_Spell.GetSpellName(spellID)
    if name then
        DeenrageSpellsByName[name] = true
    end
end

function addon.IsDeenrage(spellID)
    local name = C_Spell.GetSpellName(spellID)
    local v = DeenrageSpellsByName[name]
    if type(v) == 'function' then
        return v()
    else
        return v
    end
end
