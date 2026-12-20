local _, addon = ...

local WeaponEnchantSpells

if WOW_PROJECT_ID == 1 then

    WeaponEnchantSpells = {
        -- Shaman
        [   5400] = C_Spell.GetSpellName(318038),   -- Flametongue Weapon
        [   5401] = C_Spell.GetSpellName(33757),    -- Windfury Weapon
        [   6498] = C_Spell.GetSpellName(382021),   -- Earthliving Weapon
        [   7528] = C_Spell.GetSpellName(457481),   -- Tidecaller's Guard
        [   7587] = C_Spell.GetSpellName(462757),   -- Thunderstrike Ward

        -- Paladin (Talents)
        [   7144] = C_Spell.GetSpellName(433583),   -- Rite of Adjuration
        [   7143] = C_Spell.GetSpellName(433568),   -- Rite of Sanctification
    }

elseif WOW_PROJECT_ID == 18 then

    WeaponEnchantSpells = {
        [      5] = C_Spell.GetSpellName(8024),     -- Flametongue Weapon (1)
        [      4] = C_Spell.GetSpellName(8024),     -- Flametongue Weapon (2)
        [      3] = C_Spell.GetSpellName(8024),     -- Flametongue Weapon (3)
        [    523] = C_Spell.GetSpellName(8024),     -- Flametongue Weapon (4)
        [   1665] = C_Spell.GetSpellName(8024),     -- Flametongue Weapon (5)
        [   7567] = C_Spell.GetSpellName(8024),     -- Flametongue Weapon (?)

        [     29] = C_Spell.GetSpellName(8017),     -- Rockbiter Weapon (1)
        [      6] = C_Spell.GetSpellName(8017),     -- Rockbiter Weapon (2)
        [      1] = C_Spell.GetSpellName(8017),     -- Rockbiter Weapon (3)
        [    503] = C_Spell.GetSpellName(8017),     -- Rockbiter Weapon (4)
        [   1663] = C_Spell.GetSpellName(8017),     -- Rockbiter Weapon (5)
        [    683] = C_Spell.GetSpellName(8017),     -- Rockbiter Weapon (6)
        [   1664] = C_Spell.GetSpellName(8017),     -- Rockbiter Weapon (7)
        [   7568] = C_Spell.GetSpellName(8017),     -- Rockbiter Weapon (?)

        [    283] = C_Spell.GetSpellName(8232),     -- Windfury Weapon (1)
        [    284] = C_Spell.GetSpellName(8232),     -- Windfury Weapon (2)
        [    525] = C_Spell.GetSpellName(8232),     -- Windfury Weapon (3)
        [   1669] = C_Spell.GetSpellName(8232),     -- Windfury Weapon (4)
        [   7569] = C_Spell.GetSpellName(8232),     -- Windfury Weapon (5)
        [   8293] = C_Spell.GetSpellName(8232),     -- Windfury Weapon (?)

        [      2] = C_Spell.GetSpellName(8033),     -- Frostbrand Weapon (1)
        [     12] = C_Spell.GetSpellName(8033),     -- Frostbrand Weapon (2)
        [    524] = C_Spell.GetSpellName(8033),     -- Frostbrand Weapon (3)
        [   1667] = C_Spell.GetSpellName(8033),     -- Frostbrand Weapon (4)
        [   1668] = C_Spell.GetSpellName(8033),     -- Frostbrand Weapon (5)
        [   7566] = C_Spell.GetSpellName(8033),     -- Frostbrand Weapon (?)
    }

end

function addon.GetWeaponEnchantName(enchantID)
    return WeaponEnchantSpells[enchantID]
end
