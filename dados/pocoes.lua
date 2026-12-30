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
    pocao_cura_leve       = { nome = "Light Healing",    cura = 10,  preco = 15,   maxPilha = 10, desc = "Restores 10 HP." },
    pocao_cura_moderada   = { nome = "Moderate Healing", cura = 15,  preco = 25,   maxPilha = 8,  desc = "Restores 15 HP." },
    pocao_bosana          = { nome = "Bosana Potion",    cura = 50,  preco = 150,  maxPilha = 4,  desc = "Restores 50 HP." },
    pocao_vida            = { nome = "Life Potion",      cura = 30,  preco = 70,   maxPilha = 6,  desc = "Restores 30 HP." },
    pocao_dalibosilbosana = { nome = "DaliBosil Potion", curaTotal = true, preco = 350, maxPilha = 3, desc = "Restores 100% HP!" },
    pocao_hanzana         = { nome = "Hanzana Potion",   mana = 6,   preco = 15,   maxPilha = 10, desc = "Restores 6 Mana." },
    pocao_hanzanabil      = { nome = "Hanzanabil Potion",mana = 12,  preco = 35,   maxPilha = 8,  desc = "Restores 12 Mana." },
    elixir_eter           = { nome = "Aether Elixir",    mana = 16,  preco = 50,   maxPilha = 6,  desc = "Restores 16 Mana." },
    pocao_xibalahanzaril  = { nome = "Xibala Potion",    mana = 24,  preco = 95,   maxPilha = 6,  desc = "Restores 24 Mana." },
    tonico_proeza         = { nome = "Prowess Tonic",    feats = 2,  preco = 30,   maxPilha = 8,  desc = "Recovers 2 Feats." },
    pocao_cura_rapida = { nome = "Minor Salve", cura = 6, preco = 8, maxPilha = 12, desc = "Restores 6 HP." },
    pocao_cura_maior = { nome = "Greater Healing", cura = 80, preco = 240, maxPilha = 4, desc = "Restores 80 HP." },
    pocao_mana_total = { nome = "Aether Nova", manaTotal = true, preco = 500, maxPilha = 3, desc = "Restores 100% Mana!" },
    elixir_equilibrio = { nome = "Balance Elixir", cura = 20, mana = 10, preco = 90, maxPilha = 6, desc = "Restores 20 HP and 10 Mana." },
    elixir_heroi = { nome = "Hero's Elixir", cura = 45, mana = 20, preco = 210, maxPilha = 4, desc = "Restores 45 HP and 20 Mana." },
    bandagem_estancadora = { nome = "Hemostatic Bandage", cura = 8, limpaSangramento = true, preco = 22, maxPilha = 10, desc = "Stops Hemophilia bleeding and restores 8 HP." },
    antidoto_puro = { nome = "Pure Antidote", limpaStatus = true, preco = 35, maxPilha = 8, desc = "Cures poison and negative combat effects." },
    tonico_proeza_maior = { nome = "Master Prowess", feats = 4, preco = 75, maxPilha = 5, desc = "Recovers 4 Feats." },
    elixir_proeza_total = { nome = "Limit Breaker", featsTotal = true, preco = 900, maxPilha = 3, desc = "Recovers 100% Feats!" },
    ambrosia_bosana = { nome = "Bosano Ambrosia", curaTotal = true, manaTotal = true, featsTotal = true, preco = 1500, maxPilha = 2, desc = "Restores 100% HP, Mana, and Feats!" },
}
