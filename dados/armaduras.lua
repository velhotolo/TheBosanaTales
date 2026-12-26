-- =========================================================================
-- DATA/ARMADURAS.LUA — Armor Catalog (Easy to edit and expand)
-- Fields: nome, defesa (and bonus), preco, raridade (optional), desc
-- =========================================================================
return {
    armadura_couro_cru      = { nome = "Jerkin",                 defesa = 1, preco = 25,  desc = "Light and cheap protection." },
    armadura_couro_batido   = { nome = "Studded Leather",        defesa = 1, preco = 40,  desc = "Boiled leather with bronze rivets." },
    armadura_escamas_bronze = { nome = "Bronze Scale Mail",      defesa = 2, preco = 75,  desc = "Sturdy overlapping scales." },
    cota_malha_ferro        = { nome = "Chain Mail",             defesa = 2, preco = 110, desc = "Interlocking iron rings." },
    peitoral_reforcado      = { nome = "Reinforced Breastplate", defesa = 3, preco = 150, desc = "Thick corrosion-resistant plating." },
    placas_aco              = { nome = "Plate Armor",            defesa = 3, preco = 180, desc = "Articulated knight's plates." },
    armadura_prata          = { nome = "Silver Breastplate",     defesa = 3, preco = 230, desc = "Sacred sheen against the undead." },
    armadura_titanio        = { nome = "Titanium Cuirass",       defesa = 4, preco = 350, desc = "Military-grade plating." },
    blindagem_titanio       = { nome = "Mecha Armor",            defesa = 5, preco = 450, raridade = "epica", desc = "Reinforced colossus chassis." },
    armadura_adamante       = { nome = "Adamantine Plates",      defesa = 4, preco = 420, desc = "Nearly impenetrable." },
    armadura_bosana         = { nome = "Bosano Mantle",          defesa = 6, preco = 1500, raridade = "bosana", desc = "The supreme defense of the Bosano System." },
}
