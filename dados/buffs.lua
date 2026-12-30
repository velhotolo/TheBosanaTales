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
    oleo_veneno = {
        nome = "Venom Oil", preco = 120, maxPilha = 6,
        buff = { tipo = "veneno", valor = 3, turnos = 3 },
        desc = "Adds +3 poison damage per hit for 3 turns."
    },
    elixir_reflexo = {
        nome = "Reflex Elixir", preco = 210, maxPilha = 6,
        buff = { tipo = "defesa_dado", valor = 1, turnos = 3 },
        desc = "+1d6 extra on defense rolls for 3 turns."
    },
    incenso_foco = {
        nome = "Focus Incense", preco = 160, maxPilha = 6,
        buff = { tipo = "mana_regen", valor = 3, turnos = 4 },
        desc = "Restores 3 Mana per turn for 4 turns."
    },
    pele_pedra = {
        nome = "Stoneskin Tonic", preco = 280, maxPilha = 5,
        buff = { tipo = "armanza", valor = 8, turnos = 2 },
        desc = "Absorbs 8 damage for 2 turns."
    },
    sangue_berserker = {
        nome = "Berserker Blood", preco = 750, maxPilha = 4,
        buff = { tipo = "podanza", valor = 7, turnos = 2 },
        desc = "+7 Podanza for 2 turns."
    },
    po_sorte = {
        nome = "Lucky Dust", preco = 300, maxPilha = 4,
        buff = { tipo = "luck", valor = 1, turnos = 2 },
        desc = "Guarantees one die rolls 6 for 2 turns."
    },
    aura_espinhos = {
        nome = "Thorn Oil", preco = 190, maxPilha = 6,
        buff = { tipo = "espinhos", valor = 4, turnos = 3 },
        desc = "Reflects 4 damage back to attackers for 3 turns."
    },
    tonico_vampirico = {
        nome = "Vampiric Draught", preco = 260, maxPilha = 5,
        buff = { tipo = "roubo_vida", valor = 3, turnos = 3 },
        desc = "Heals 3 HP on every successful hit for 3 turns."
    },
    essencia_arcana = {
        nome = "Arcane Surge", preco = 920, maxPilha = 4,
        buff = { tipo = "hazanza", valor = 4, turnos = 4 },
        desc = "+4 Hazanza for 4 turns."
    },
    bencao_bosana = {
        nome = "Bosano Blessing", preco = 1200, maxPilha = 3,
        buff = { tipo = "todos", valor = 3, turnos = 3 },
        desc = "+3 Podanza, Armanza, and Hazanza for 3 turns."
    },
}
