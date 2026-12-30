-- =========================================================================
-- DATA/ANEIS.LUA — Equipable Rings Catalog (Passive Bonuses)
-- Supported fields:
--   bonusPod  = +Podanza while equipped
--   bonusHaz  = +Hazanza while equipped
--   bonusArm  = +Armanza while equipped
--   bonusHp   = +Max HP
--   bonusMana = +Max Mana
--   regenHp   = HP healed each battle turn
-- =========================================================================
return {
    anel_cobre = {
        nome = "Copper Ring", preco = 35,
        bonusHp = 4,
        desc = "+4 Max HP."
    },
    anel_podanza = {
        nome = "Podanza Ring", preco = 250,
        bonusPod = 1,
        desc = "+1 Podanza (attack)."
    },
    anel_hazanza = {
        nome = "Hazanza Ring", preco = 300,
        bonusHaz = 1,
        desc = "+1 Hazanza (escape)."
    },
    anel_armanza = {
        nome = "Armanza Ring", preco = 350,
        bonusArm = 1, bonusHp = 4,
        desc = "+1 Armanza and +4 Max HP."
    },
    anel_eter = {
        nome = "Aether Ring", preco = 150,
        bonusMana = 6,
        desc = "+6 Max Mana."
    },
    anel_vitalidade = {
        nome = "Regeneration Ring", preco = 500,
        bonusHp = 5, regenHp = 2,
        desc = "+5 Max HP and regenerates +2 HP/turn in combat."
    },
    coroa_abissal = {
        nome = "Crown Ring", preco = 950, raridade = "epica",
        bonusPod = 2, bonusArm = 2, bonusMana = 12,
        desc = "+2 Podanza, +2 Armanza, and +12 Mana."
    },
    trofeu_mestre_da_forja = {
        nome = "Master's Seal", preco = 1750, raridade = "bosana",
        bonusPod = 3, bonusHaz = 3, bonusArm = 3, regenHp = 3,
        desc = "Supreme relic: +3 to all attributes and +3 HP/turn."
    },
     anel_especialista = {
        nome = "Specialist Ring", preco = 1950, raridade = "bosana",
        bonusPod = 0, bonusHaz = 6, bonusArm = 4, regenHp = 0,
        desc = "The specialist's fearsome ring!"
    },
    anel_omandine = {
        nome = "Ring of the Omandine", preco = 7850, raridade = "bosana",
        bonusPod = 6, bonusHaz = 6, bonusArm = 6, regenHp = 10,
        desc = "The secret ring of the Omandine clan: +6 to all attributes and +10 HP/turn."
    },
}
