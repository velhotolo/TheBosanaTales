-- =========================================================================
-- DATA/ARMADURAS.LUA — Armor Catalog (Easy to edit and expand)
-- Fields: nome, defesa (and bonus), preco, raridade (optional), desc
-- =========================================================================
return {
    armadura_couro_cru      = { nome = "Jerkin",                 defesa = 1, preco = 25,  desc = "Light and cheap protection.", categoria = "leve"  },
    armadura_couro_batido   = { nome = "Studded Leather",        defesa = 1, preco = 40,  desc = "Boiled leather with bronze rivets.", categoria = "leve" },
    armadura_johnny         = { nome = "Johnny Delgado's Cloak", defesa = 15, preco = 40000,  desc = "The enchanted mantle of the hero Johnny Delgado.", categoria = "leve" },
    armadura_escamas_bronze = { nome = "Bronze Scale Mail",      defesa = 2, preco = 75,  desc = "Sturdy overlapping scales.", categoria = "media" },
    cota_malha_ferro        = { nome = "Chain Mail",             defesa = 2, preco = 110, desc = "Interlocking iron rings.", categoria = "media"  },
    peitoral_reforcado      = { nome = "Reinforced Breastplate", defesa = 3, preco = 150, desc = "Thick corrosion-resistant plating.", categoria = "media" },
    placas_aco              = { nome = "Plate Armor",            defesa = 3, preco = 180, desc = "Articulated knight's plates.", categoria = "media" },
    armadura_prata          = { nome = "Silver Breastplate",     defesa = 3, preco = 230, desc = "Sacred sheen against the undead.", categoria = "media" },
    armadura_titanio        = { nome = "Titanium Cuirass",       defesa = 4, preco = 350, desc = "Military-grade plating.", categoria = "pesada" },
    blindagem_titanio       = { nome = "Mecha Armor",            defesa = 5, preco = 450, raridade = "epica", desc = "Reinforced colossus chassis.", categoria = "pesada" },
    armadura_adamante       = { nome = "Adamantine Plates",      defesa = 4, preco = 420, desc = "Nearly impenetrable.", categoria = "pesada" },
    armadura_bosana         = { nome = "Bosano Plate",          defesa = 6, preco = 1500, raridade = "bosana", desc = "The supreme defense of the Bosano System.", categoria = "pesada" },
    armadura_omandine       = { nome = "Omandine Plate",          defesa = 9, preco = 6500, raridade = "bosana", desc = "The fearsome defense of the Omandines.", categoria = "pesada" },
}
