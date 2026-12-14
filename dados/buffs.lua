-- =========================================================================
-- DADOS/BUFFS.LUA — Consumíveis de Buff Temporário
-- Campos em `buff`:
--   tipo   = "podanza" | "armanza" | "furia" | "regen"
--   valor  = intensidade do bônus
--   turnos = duração em turnos
-- =========================================================================
return {
    pocao_podanza = {
        nome = "Poção de Podanza", preco = 145, maxPilha = 6,
        buff = { tipo = "podanza", valor = 4, turnos = 3 },
        desc = "+4 Podanza por 3 turnos."
    },
    pocao_armanza = {
        nome = "Poção de Armanza", preco = 145, maxPilha = 6,
        buff = { tipo = "armanza", valor = 5, turnos = 3 },
        desc = "Absorve 5 de dano por 3 turnos."
    },
    pocao_furia = {
        nome = "Poção da Fúria", preco = 250, maxPilha = 6,
        buff = { tipo = "furia", valor = 1, turnos = 2 },
        desc = "+1d6 extra nos ataques por 2 turnos."
    },
    pedra_amolar = {
        nome = "Pedra de Amolar", preco = 100, maxPilha = 8,
        buff = { tipo = "podanza", valor = 2, turnos = 4 },
        desc = "Afia a arma: +2 Podanza por 4 turnos."
    },
    oleo_regeneracao = {
        nome = "Óleo de Regeneração", preco = 80, maxPilha = 6,
        buff = { tipo = "regen", valor = 4, turnos = 4 },
        desc = "Recupera 4 HP por turno durante 4 turnos."
    },
    pocao_fada = {
        nome = "Poção das Fadas Bêbadas", preco = 750, maxPilha = 8,
        buff = { tipo = "hanzanza", valor = 6, turnos = 3 },
        desc = "+6 Hanzanza por 3 turnos."
    },
}
