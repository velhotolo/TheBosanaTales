-- =========================================================================
-- DATA/ARMADURAS.LUA — Armor Catalog (Easy to edit and expand)
-- Fields: nome, defesa (and bonus), rd (damage reduction), preco, raridade (optional), desc
-- =========================================================================
return {
    -- LEVES
    armadura_couro_cru      = { nome = "Jerkin",                 defesa = 1,  rd = 0,  preco = 25,    desc = "Light and cheap protection.", categoria = "leve" },
    armadura_couro_batido   = { nome = "Studded Leather",        defesa = 1,  rd = 0,  preco = 40,    desc = "Boiled leather with bronze rivets.", categoria = "leve" },
    armadura_johnny         = { nome = "Johnny Delgado's Cloak", defesa = 36, rd = 20, preco = 40000, raridade = "bosana", desc = "The enchanted mantle of the hero Johnny Delgado. Supreme defense and RD.", categoria = "leve" },

    -- MEDIAS (cada uma com RD exclusiva e defesa reforcada)
    armadura_escamas_bronze = { nome = "Bronze Scale Mail",      defesa = 4,  rd = 1,  preco = 75,    desc = "Sturdy overlapping scales.", categoria = "media" },
    cota_malha_ferro        = { nome = "Chain Mail",             defesa = 5,  rd = 2,  preco = 110,   desc = "Interlocking iron rings.", categoria = "media" },
    peitoral_reforcado      = { nome = "Reinforced Breastplate", defesa = 6,  rd = 3,  preco = 150,   desc = "Thick corrosion-resistant plating.", categoria = "media" },
    placas_aco              = { nome = "Plate Armor",            defesa = 7,  rd = 4,  preco = 180,   desc = "Articulated knight's plates.", categoria = "media" },
    armadura_prata          = { nome = "Silver Breastplate",     defesa = 8,  rd = 5,  preco = 230,   desc = "Sacred sheen against the undead.", categoria = "media" },

    -- PESADAS (cada uma com RD exclusiva e alta protecao)
    armadura_titanio        = { nome = "Titanium Cuirass",       defesa = 10, rd = 6,  preco = 350,   desc = "Military-grade plating.", categoria = "pesada" },
    armadura_adamante       = { nome = "Adamantine Plates",      defesa = 12, rd = 7,  preco = 420,   desc = "Nearly impenetrable.", categoria = "pesada" },
    blindagem_titanio       = { nome = "Mecha Armor",            defesa = 14, rd = 8,  preco = 450,   raridade = "epica",  desc = "Reinforced colossus chassis.", categoria = "pesada" },
    armadura_bosana         = { nome = "Bosano Plate",           defesa = 17, rd = 10, preco = 1500,  raridade = "bosana", desc = "The supreme defense of the Bosano System.", categoria = "pesada" },
    armadura_omandine       = { nome = "Omandine Plate",         defesa = 22, rd = 12, preco = 6500,  raridade = "bosana", desc = "The fearsome defense of the Omandines.", categoria = "pesada" },
}
