-- =========================================================================
-- DATA/POCOES.LUA — Healing and Mana Potions (Stackable Consumables)
-- Fields:
--   cura     = how much HP it restores (or curaTotal = true for 100%)
--   mana     = how much Mana it restores
--   feats    = how many Feats it restores
--   preco    = gold value
--   maxPilha = limit per slot (default 12)
-- =========================================================================
return {
    pocao_cura_leve       = { nome = "Light Healing",    cura = 20,  preco = 15,   maxPilha = 10, desc = "Restores 20 HP." },
    pocao_cura_moderada   = { nome = "Moderate Healing", cura = 35,  preco = 25,   maxPilha = 8,  desc = "Restores 35 HP." },
    pocao_bosana          = { nome = "Bosana Potion",    cura = 50,  preco = 150,  maxPilha = 6,  desc = "Restores 50 HP." },
    pocao_vida            = { nome = "Life Potion",      cura = 80,  preco = 220,   maxPilha = 6,  desc = "Restores 80 HP." },
    pocao_dalibosilbosana = { nome = "DaliBosil Potion", curaTotal = true, preco = 500, maxPilha = 3, desc = "Restores 100% HP!" },
    pocao_hanzana         = { nome = "Hanzana Potion",   mana = 15,   preco = 30,  maxPilha = 10, desc = "Restores 15 Mana." },
    pocao_hanzanabil      = { nome = "Hanzanabil Potion",mana = 30,  preco = 60,   maxPilha = 8,  desc = "Restores 30 Mana." },
    elixir_eter           = { nome = "Aether Elixir",    mana = 45,  preco = 90,   maxPilha = 6,  desc = "Restores 45 Mana." },
    pocao_xibalahanzaril  = { nome = "Xibala Potion",    mana = 60,  preco = 200,  maxPilha = 6,  desc = "Restores 60 Mana." },
    tonico_proeza         = { nome = "Prowess Tonic",    feats = 2,  preco = 80,   maxPilha = 8,  desc = "Recovers 2 Feats." },
    pocao_cura_rapida     = { nome = "Minor Salve",      cura = 6,   preco = 8,    maxPilha = 12, desc = "Restores 6 HP." },
    pocao_cura_maior      = { nome = "Greater Healing",  cura = 150, preco = 440,  maxPilha = 4,  desc = "Restores 150 HP." },
    pocao_mana_total      = { nome = "Aether Nova",      manaTotal = true, preco = 900, maxPilha = 3, desc = "Restores 100% Mana!" },
    elixir_equilibrio     = { nome = "Balance Elixir",   cura = 20, mana = 10, preco = 90, maxPilha = 6, desc = "Restores 20 HP and 10 Mana." },
    elixir_heroi          = { nome = "Hero's Elixir",    cura = 45, mana = 30, preco = 250, maxPilha = 4, desc = "Restores 45 HP and 30 Mana." },
    bandagem_estancadora  = { nome = "Hemostatic Bandage", cura = 8, limpaSangramento = true, preco = 22, maxPilha = 10, desc = "Stops Hemophilia bleeding and restores 8 HP." },
    antidoto_puro         = { nome = "Pure Antidote", limpaStatus = true, preco = 45, maxPilha = 8, desc = "Cures poison and negative combat effects." },
    tonico_proeza_maior   = { nome = "Master Prowess", feats = 4, preco = 200, maxPilha = 5, desc = "Recovers 4 Feats." },
    elixir_proeza_total   = { nome = "Limit Breaker", featsTotal = true, preco = 900, maxPilha = 3, desc = "Recovers 100% Feats!" },
    ambrosia_bosana       = { nome = "Delgado's Ambrosia", curaTotal = true, manaTotal = true, featsTotal = true, preco = 1500, maxPilha = 2, desc = "Restores 100% HP, Mana, and Feats!" },
}
