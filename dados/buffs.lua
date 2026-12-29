-- =========================================================================
-- DATA/BUFFS.LUA — Temporary Buff Consumables
-- Fields in `buff`:
--   tipo   = "podanza" | "hazanza" | "armanza" | "furia" | "regen"
--   valor  = bonus strength
--   turnos = duration in turns
-- =========================================================================
return {
    pocao_podanza = {
        nome = "PodanzaBuff", preco = 145, maxPilha = 6,
        buff = { tipo = "podanza", valor = 4, turnos = 3 },
        desc = "+4 Podanza for 3 turns."
    },
    pocao_armanza = {
        nome = "ArmanzaBuff", preco = 145, maxPilha = 6,
        buff = { tipo = "armanza", valor = 5, turnos = 3 },
        desc = "Absorbs 5 damage for 3 turns."
    },
    pocao_furia = {
        nome = "Fury", preco = 250, maxPilha = 6,
        buff = { tipo = "furia", valor = 1, turnos = 2 },
        desc = "+1d6 extra on attacks for 2 turns."
    },
    pedra_amolar = {
        nome = "Whetstone", preco = 100, maxPilha = 8,
        buff = { tipo = "podanza", valor = 2, turnos = 4 },
        desc = "Sharpens your weapon: +2 Podanza for 4 turns."
    },
    oleo_regeneracao = {
        nome = "Regenerator", preco = 80, maxPilha = 6,
        buff = { tipo = "regen", valor = 4, turnos = 4 },
        desc = "Recovers 4 HP per turn for 4 turns."
    },
    pocao_fada = {
        nome = "Drunk Fairies", preco = 750, maxPilha = 8,
        buff = { tipo = "hazanza", valor = 6, turnos = 3 },
        desc = "+6 Hazanza for 3 turns."
    },
}
