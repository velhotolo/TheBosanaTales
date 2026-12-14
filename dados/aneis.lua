-- =========================================================================
-- DADOS/ANEIS.LUA — Catálogo de Anéis Equipáveis (Bônus Passivos)
-- Campos suportados:
--   bonusPod  = +Podanza enquanto equipado
--   bonusHaz  = +Hazanza enquanto equipado
--   bonusArm  = +Armanza enquanto equipado
--   bonusHp   = +HP Máximo
--   bonusMana = +Mana Máxima
--   regenHp   = HP curado a cada turno de batalha
-- =========================================================================
return {
    anel_cobre = {
        nome = "Anel de Cobre da Vila", preco = 35,
        bonusHp = 4,
        desc = "+4 HP máximo."
    },
    anel_podanza = {
        nome = "Anel de Podanza", preco = 250,
        bonusPod = 1,
        desc = "+1 Podanza (ataque)."
    },
    anel_hazanza = {
        nome = "Anel de Hazanza", preco = 300,
        bonusHaz = 1,
        desc = "+1 Hazanza (fuga)."
    },
    anel_armanza = {
        nome = "Anel de Armanza", preco = 350,
        bonusArm = 1, bonusHp = 4,
        desc = "+1 Armanza e +4 HP máximo."
    },
    anel_eter = {
        nome = "Anel do Éter Azul", preco = 150,
        bonusMana = 6,
        desc = "+6 Mana máxima."
    },
    anel_vitalidade = {
        nome = "Anel de Regeneração", preco = 500,
        bonusHp = 5, regenHp = 2,
        desc = "+5 HP máximo e regenera +2 HP/turno em combate."
    },
    coroa_abissal = {
        nome = "Anel-Coroa da Hidra", preco = 950, raridade = "epica",
        bonusPod = 2, bonusArm = 2, bonusMana = 12,
        desc = "+2 Podanza, +2 Armanza e +12 Mana."
    },
    trofeu_mestre_da_forja = {
        nome = "Selo do Mestre da Forja", preco = 1750, raridade = "bosana",
        bonusPod = 3, bonusHaz = 3, bonusArm = 3, regenHp = 3,
        desc = "Relíquia suprema: +3 em todos os atributos e +3 HP/turno."
    },
    anel_omandine = {
        nome = "Anel Secreto dos Omandine", preco = 7850, raridade = "bosana",
        bonusPod = 6, bonusHaz = 6, bonusArm = 6, regenHp = 10,
        desc = "O anel secreto do clã Omandine: +6 em todos os atributos e +10 HP/turno."
    },
}
