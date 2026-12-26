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
}
