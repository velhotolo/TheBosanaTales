-- bestiario.lua
local Entidade = require("entidade")
local Bestiario = {}

local mob = {
    -- =========================================================================
    -- ATO I: RUÍNAS DE PEDRA (Andares 1 a 6)
    -- =========================================================================
    slime             = {
        id = 1,
        nome = "Slime",
        sprite = "slime",
        pod = 3,
        haz = 1,
        arm = 3,
        maxHp = 30,
        hp = 30,
        xp = 45,
        loot = { item = "pocao_vida", chance = 5 }
    },
    goblin            = {
        id = 2,
        nome = "Goblin Esquivo",
        sprite = "goblin",
        pod = 4,
        haz = 1,
        arm = 3,
        maxHp = 40,
        hp = 40,
        xp = 65,
        loot = nil
    },
    rato_lama         = {
        id = 3,
        nome = "Rato da Lama",
        sprite = "rato_lama",
        pod = 4,
        haz = 2,
        arm = 2,
        maxHp = 50,
        hp = 50,
        xp = 75,
        loot = nil
    },
    harpia            = {
        id = 4,
        nome = "Harpia Alada",
        sprite = "harpia",
        pod = 5,
        haz = 4,
        arm = 4,
        maxHp = 35,
        hp = 35,
        mana = 12,
        maxMana = 12,
        xp = 105,
        magias = {
            { nome = "Grito Sônico", custo = 7, tipo = "ataque_area", potencia = 12, chanceUso = 85 }
        },
        loot = nil
    },
    -- Boss F3
    boss_slime        = {
        id = 101,
        nome = "Rei Slime",
        sprite = "boss_slime",
        ehBoss = true,
        pod = 9,
        haz = 6,
        arm = 8,
        maxHp = 106,
        hp = 106,
        mana = 28,
        maxMana = 28,
        xp = 1200,
        magias = {
            { nome = "Divisão Ácida", custo = 10, tipo = "ataque_area", potencia = 25, chanceUso = 99 }
        },
        loot = { item = "anel_armanza", chance = 100 }
    },

    morcego           = {
        id = 5,
        nome = "Morcego Cavernoso",
        sprite = "morcego",
        pod = 2,
        haz = 5,
        arm = 2,
        maxHp = 25,
        hp = 25,
        mana = 15,
        maxMana = 15,
        xp = 15,
        magias = {
            { nome = "Grito Uabaroal", custo = 7, tipo = "ataque_area", potencia = 6, chanceUso = 85 }
        },
        loot = nil
    },

    diabretedechifres = {
        id = 6,
        nome = "Diabrete Chifruda",
        sprite = "diabretedechifres",
        pod = 7,
        haz = 4,
        arm = 4,
        maxHp = 55,
        hp = 55,
        mana = 12,
        maxMana = 12,
        xp = 255,
        magias = {
            { nome = "Exuberantes Bolas de Fogo Sebáceo", custo = 3, tipo = "ataque_area", potencia = 8, chanceUso = 85 } },
        loot = nil
    },

    -- Boss F6
    boss_goblin       = {
        id = 102,
        nome = "Chefe Goblin Mamadillies",
        sprite = "boss_goblin",
        ehBoss = true,
        pod = 8,
        haz = 1,
        arm = 6,
        maxHp = 170,
        hp = 170,
        xp = 2000,
        vantagens = { golpe_pesado = true },
        loot = { item = "machado_ferro", chance = 10 }
    },

    -- =========================================================================
    -- ATO II: ESGOTOS DE LODO (Andares 7 a 12)
    -- =========================================================================
    zumbi             = {
        id = 7,
        nome = "Zumbi Putrefato",
        sprite = "zumbi",
        pod = 6,
        haz = 1,
        arm = 1,
        maxHp = 64,
        hp = 64,
        xp = 90,
        vantagens = { resistencia = true },
        loot = { item = "pocao_vida", chance = 25 }
    },

    sapo_lodo         = {
        id = 7,
        nome = "Sapo Venenoso",
        sprite = "sapo_lodo",
        pod = 4,
        haz = 6,
        arm = 4,
        maxHp = 56,
        hp = 56,
        mana = 18,
        maxMana = 18,
        xp = 200,
        magias = {
            { nome = "Lodo Tóxico", custo = 6, tipo = "ataque_area", potencia = 12, chanceUso = 80 }
        },
        loot = nil
    },
    sahagin           = {
        id = 8,
        nome = "Guerreiro Sassichin",
        sprite = "sahagin",
        pod = 12,
        haz = 7,
        arm = 2,
        maxHp = 88,
        hp = 88,
        mana = 20,
        maxMana = 20,
        xp = 250,
        magias = {
            { nome = "Tridente d'Água", custo = 8, tipo = "ataque_area", potencia = 12, chanceUso = 35 }
        },
        loot = { item = "elixir_eter", chance = 30 }
    },
    -- Boss F9
    boss_bolor        = {
        id = 103,
        nome = "Lorde do Bolor",
        sprite = "boss_bolor",
        ehBoss = true,
        pod = 12,
        haz = 2,
        arm = 11,
        maxHp = 290,
        hp = 290,
        mana = 50,
        maxMana = 50,
        xp = 720,
        magias = {
            { nome = "Nuvem de Esporos",    custo = 12, tipo = "ataque_area", potencia = 14, chanceUso = 45 },
            { nome = "Regeneração Fúngica", custo = 10, tipo = "cura",        potencia = 20, chanceUso = 30 }
        },
        loot = { item = "pocao_furia", chance = 100 }
    },
    -- Boss F12
    boss_banha        = {
        id = 104,
        nome = "Imperador da Banha Cristalina e Mofada no Sebo",
        sprite = "boss_banha",
        ehBoss = true,
        pod = 14,
        haz = 1,
        arm = 14,
        maxHp = 320,
        hp = 320,
        mana = 0,
        maxMana = 0,
        xp = 1350,
        vantagens = { resistencia = true },
        loot = { item = "peitoral_reforcado", chance = 100 }
    },

    -- =========================================================================
    -- ATO III: FORJA DE LAVA (Andares 13 a 18)
    -- =========================================================================
    elemental_lava    = {
        id = 9,
        nome = "Elemental de Magma",
        sprite = "elemental_lava",
        pod = 6,
        haz = 3,
        arm = 3,
        maxHp = 35,
        hp = 35,
        mana = 25,
        maxMana = 25,
        xp = 85,
        magias = {
            { nome = "Erupção Ígnea", custo = 9, tipo = "ataque_area", potencia = 15, chanceUso = 50 }
        },
        loot = nil
    },
    golem_ferro       = {
        id = 10,
        nome = "Golem de Pedra",
        sprite = "golem_ferro",
        pod = 7,
        haz = 1,
        arm = 6,
        maxHp = 45,
        hp = 45,
        xp = 95,
        vantagens = { resistencia = true },
        loot = { item = "pedra_amolar", chance = 40 }
    },
    armadura_viva     = {
        id = 11,
        nome = "Armadura Arcana",
        sprite = "armadura_viva",
        pod = 6,
        haz = 3,
        arm = 5,
        maxHp = 38,
        hp = 38,
        xp = 100,
        loot = { item = "espada_aço", chance = 30 }
    },
    -- Boss F15
    boss_quimera      = {
        id = 105,
        nome = "Quimera de Magma",
        sprite = "boss_quimera",
        ehBoss = true,
        pod = 7,
        haz = 4,
        arm = 4,
        maxHp = 150,
        hp = 150,
        mana = 40,
        maxMana = 40,
        xp = 450,
        magias = {
            { nome = "Sopro Flamejante", custo = 12, tipo = "ataque_area", potencia = 18, chanceUso = 45 }
        },
        loot = { item = "elixir_eter", chance = 100 }
    },
    -- Boss F18
    boss_wyvern       = {
        id = 106,
        nome = "Wyvern de Fogo",
        sprite = "boss_wyvern",
        ehBoss = true,
        pod = 8,
        haz = 5,
        arm = 5,
        maxHp = 180,
        hp = 180,
        mana = 45,
        maxMana = 45,
        xp = 600,
        magias = {
            { nome = "Tempestade de Brasas", custo = 15, tipo = "ataque_area", potencia = 22, chanceUso = 50 }
        },
        loot = { item = "lanca_infernal", chance = 100 }
    },

    -- =========================================================================
    -- ATO IV: CRIPTA GÉLIDA (Andares 19 a 24)
    -- =========================================================================
    esqueleto         = {
        id = 12,
        nome = "Soldado Esqueleto",
        sprite = "esqueleto",
        pod = 6,
        haz = 4,
        arm = 3,
        maxHp = 32,
        hp = 32,
        xp = 80,
        loot = nil
    },
    fantasma          = {
        id = 13,
        nome = "Espectro Gélido",
        sprite = "fantasma",
        pod = 5,
        haz = 5,
        arm = 2,
        maxHp = 28,
        hp = 28,
        mana = 30,
        maxMana = 30,
        xp = 90,
        magias = {
            { nome = "Toque Congelante", custo = 10, tipo = "ataque_area", potencia = 17, chanceUso = 55 }
        },
        loot = nil
    },
    mumia             = {
        id = 14,
        nome = "Múmia Antiga",
        sprite = "mumia",
        pod = 7,
        haz = 2,
        arm = 5,
        maxHp = 42,
        hp = 42,
        xp = 110,
        loot = { item = "pocao_vida", chance = 30 }
    },
    gargula           = {
        id = 15,
        nome = "Gárgula Petrificada",
        sprite = "gargula",
        pod = 7,
        haz = 3,
        arm = 6,
        maxHp = 46,
        hp = 46,
        xp = 125,
        loot = nil
    },
    -- Boss F21
    boss_manticora    = {
        id = 107,
        nome = "Manticora Glacial",
        sprite = "boss_manticora",
        ehBoss = true,
        pod = 8,
        haz = 5,
        arm = 5,
        maxHp = 210,
        hp = 210,
        mana = 45,
        maxMana = 45,
        xp = 750,
        magias = {
            { nome = "Espinhos de Gelo", custo = 14, tipo = "ataque_area", potencia = 24, chanceUso = 50 }
        },
        loot = { item = "anel_armanza", chance = 100 }
    },
    -- Boss F24
    boss_gigante      = {
        id = 108,
        nome = "Gigante do Gelo",
        sprite = "boss_gigante",
        ehBoss = true,
        pod = 9,
        haz = 3,
        arm = 6,
        maxHp = 260,
        hp = 260,
        xp = 950,
        vantagens = { golpe_pesado = true },
        loot = { item = "martelo_gelo", chance = 100 }
    },

    -- =========================================================================
    -- ATO V: SETOR HIGH-TECH (Andares 25 a 30)
    -- =========================================================================
    robo_neon         = {
        id = 16,
        nome = "Drone High-Tech",
        sprite = "robo_neon",
        pod = 7,
        haz = 5,
        arm = 5,
        maxHp = 45,
        hp = 45,
        mana = 35,
        maxMana = 35,
        xp = 140,
        vantagens = { resistencia = true },
        magias = {
            { nome = "Injeção de Adrenalina", custo = 12, tipo = "cura",        potencia = 25, chanceUso = 30 },
            { nome = "Descarga Química",      custo = 15, tipo = "ataque_area", potencia = 20, chanceUso = 50 }
        },
        loot = nil
    },
    ciborgue          = {
        id = 17,
        nome = "Ciborgue Vigia",
        sprite = "ciborgue",
        pod = 8,
        haz = 5,
        arm = 5,
        maxHp = 50,
        hp = 50,
        xp = 160,
        loot = { item = "elixir_eter", chance = 35 }
    },
    torreta           = {
        id = 18,
        nome = "Torreta Plasma",
        sprite = "torreta",
        pod = 9,
        haz = 2,
        arm = 6,
        maxHp = 42,
        hp = 42,
        mana = 40,
        maxMana = 40,
        xp = 170,
        magias = {
            { nome = "Feixe Concentrado", custo = 10, tipo = "ataque_area", potencia = 22, chanceUso = 60 }
        },
        loot = nil
    },
    -- Boss F27
    boss_behemoth     = {
        id = 109,
        nome = "Mecha-Behemoth",
        sprite = "boss_behemoth",
        ehBoss = true,
        pod = 10,
        haz = 4,
        arm = 7,
        maxHp = 320,
        hp = 320,
        mana = 50,
        maxMana = 50,
        xp = 1200,
        magias = {
            { nome = "Sobrecarga Elétrica", custo = 16, tipo = "ataque_area", potencia = 28, chanceUso = 45 }
        },
        loot = { item = "blindagem_titanio", chance = 100 }
    },
    -- Boss F30: O Cientista Lutador
    boss_benzac       = {
        id = 110,
        nome = "Dr. Benzac Omandine",
        sprite = "benzac",
        ehBoss = true,
        pod = 11,
        haz = 6,
        arm = 6,
        maxHp = 380,
        hp = 380,
        mana = 60,
        maxMana = 60,
        xp = 1600,
        magias = {
            { nome = "Coquetel Bioquímico",   custo = 18, tipo = "cura",        potencia = 45, chanceUso = 35 },
            { nome = "Sequência de Cruzados", custo = 15, tipo = "ataque_area", potencia = 32, chanceUso = 50 }
        },
        loot = { item = "luvas_boxe_benzac", chance = 100 }
    },

    -- =========================================================================
    -- ATO VI: NÚCLEO DO ABISMO (Andares 31 a 36)
    -- =========================================================================
    abismal           = {
        id = 19,
        nome = "Guarda Abismal",
        sprite = "abismal",
        pod = 9,
        haz = 5,
        arm = 6,
        maxHp = 60,
        hp = 60,
        mana = 40,
        maxMana = 40,
        xp = 220,
        vantagens = { resistencia = true },
        magias = {
            { nome = "Pulso do Vazio", custo = 14, tipo = "ataque_area", potencia = 26, chanceUso = 50 }
        },
        loot = { item = "pocao_vida", chance = 40 }
    },
    devorador         = {
        id = 20,
        nome = "Devorador de Almas",
        sprite = "devorador",
        pod = 11,
        haz = 6,
        arm = 5,
        maxHp = 55,
        hp = 55,
        xp = 240,
        loot = nil
    },
    -- Boss F33
    boss_hidra        = {
        id = 111,
        nome = "Hidra do Caos",
        sprite = "boss_hidra",
        ehBoss = true,
        pod = 12,
        haz = 5,
        arm = 7,
        maxHp = 450,
        hp = 450,
        mana = 65,
        maxMana = 65,
        xp = 2200,
        magias = {
            { nome = "Triplo Sopro Abissal", custo = 20, tipo = "ataque_area", potencia = 35, chanceUso = 50 }
        },
        loot = { item = "coroa_abissal", chance = 100 }
    },
    -- Boss F36: Chefe Final
    boss_final_benzac = {
        id = 112,
        nome = "Benzac Primordial",
        sprite = "boss_final_benzac",
        ehBoss = true,
        pod = 14,
        haz = 7,
        arm = 8,
        maxHp = 600,
        hp = 600,
        mana = 80,
        maxMana = 80,
        xp = 5000,
        vantagens = { resistencia = true, furia = true },
        magias = {
            { nome = "Fusão Nuclear Orgânica",    custo = 25, tipo = "ataque_area", potencia = 42, chanceUso = 45 },
            { nome = "Regeneração Celular Total", custo = 25, tipo = "cura",        potencia = 65, chanceUso = 30 }
        },
        loot = { item = "trofeu_mestre_da_forja", chance = 100 }
    }
}

Bestiario.mob = mob

function Bestiario.criar(id, x, y, bonusNivel)
    local molde = mob[id] or mob["slime"]
    if not molde then
        -- Se nem o slime existir, cria uma tabela mínima de emergência
        molde = {
            nome = "Monstro",
            sprite = "slime",
            pod = 2,
            haz = 1,
            arm = 1,
            maxHp = 15,
            hp = 15,
            xp = 10,
            vantagens = {}
        }
    end

    local b = bonusNivel or 0
    local vCopy = {}
    for k, v in pairs(molde.vantagens or {}) do vCopy[k] = v end

    local hpCalculado = (molde.maxHp or 20) + (b * 6)

    -- OBRIGATÓRIO: A palavra 'return' precisa estar aqui
    return Entidade:new({
        nome         = molde.nome or "Monstro",
        sprite       = molde.sprite or "slime",
        x            = x or 2,
        y            = y or 2,
        vivo         = true,
        podanza      = (molde.pod or 2) + b,
        hazanza      = molde.haz or 1,
        armanza      = (molde.arm or 1) + b,
        hp           = hpCalculado,
        maxHp        = hpCalculado,
        mana         = molde.mana or 0,
        maxMana      = molde.maxMana or 0,
        magias       = molde.magias or {},
        pod          = (molde.pod or 2) + b,
        haz          = molde.haz or 1,
        arm          = (molde.arm or 1) + b,
        vantagens    = vCopy,
        xpRecompensa = (molde.xp or 20) + (b * 18),
        xp           = (molde.xp or 20) + (b * 18),
        loot         = molde.loot,
        ehBoss       = molde.ehBoss or false,
        arma         = { bonus = 0 }
    })
end

return Bestiario
