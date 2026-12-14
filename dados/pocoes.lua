-- =========================================================================
-- DADOS/POCOES.LUA — Poções de Cura e Mana (Consumíveis Empilháveis)
-- Campos:
--   cura     = quanto de HP restaura (ou curaTotal = true para 100%)
--   mana     = quanto de Mana restaura
--   feats    = quantos Feats restaura
--   preco    = valor em ouro
--   maxPilha = limite por slot (padrão 12)
-- =========================================================================
return {
    pocao_cura_leve       = { nome = "Poção de Cura Leve",     cura = 10,  preco = 15,   maxPilha = 10, desc = "Restaura 10 HP." },
    pocao_cura_moderada   = { nome = "Poção de Cura Moderada", cura = 15, preco = 25,  maxPilha = 8, desc = "Restaura 15 HP." },
    pocao_bosana          = { nome = "Poção Bosana",           cura = 50, preco = 150,  maxPilha = 4, desc = "Restaura 50 HP com a bênção Bosana." },
    pocao_vida            = { nome = "Poção de Vida",          cura = 30, preco = 70,  maxPilha = 6, desc = "Restaura 30 HP." },
    pocao_dalibosilbosana = { nome = "Poção DaliBosilBosana",  curaTotal = true, preco = 350, maxPilha = 3, desc = "Restaura 100% do HP máximo!" },

    pocao_hanzana         = { nome = "Poção Hanzana",          mana = 6,  preco = 15,  maxPilha = 10, desc = "Restaura 6 de Mana." },
    pocao_hanzanabil      = { nome = "Poção Hanzanabil",       mana = 12, preco = 35,  maxPilha = 8, desc = "Restaura 12 de Mana." },
    elixir_eter           = { nome = "Elixir de Éter",         mana = 16, preco = 50,  maxPilha = 6, desc = "Restaura 16 de Mana pura." },
    pocao_xibalahanzaril  = { nome = "Poção Xibalahanzaril",   mana = 24, preco = 95,  maxPilha = 6, desc = "Restaura 24 de Mana primordial." },
    tonico_proeza         = { nome = "Tônico de Proeza",       feats = 2, preco = 30,  maxPilha = 8,  desc = "Recupera +2 Feats imediatamente." },
}
