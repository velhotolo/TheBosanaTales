-- =========================================================================
-- ANDARES.LUA — Village of Peasantbulil (Floor 0) + 36 Dungeon Floors
-- Tiles:
--   1 = Chão do bioma (na vila: grama)
--   2 = Estrada / calçamento
--   3 = Parede / muro
--   4 = Escada / Portal para o próximo andar
--   5 = Fonte central da vila (interativa: cura 100%!)
--   6 = Escada de volta à Vila (no Andar 1, perto do spawn)
-- =========================================================================
local Bestiario = require("bestiario")
local Npcs      = require("dados.npcs")
local Itens     = require("itens")
local Pericias  = require("pericias")

local Andares = {}
Andares.TOTAL_ANDARES = 36

local BIOMAS = {
    [0] = { id = "vila",     nome = "Village of Peasantbulil", cor = { 1.0, 1.0, 1.0 } },
    [1] = { id = "floresta", nome = "Stone Ruins",      cor = { 0.95, 0.95, 0.92 } },
    [2] = { id = "lodo",     nome = "Sludge Sewers",      cor = { 0.52, 0.54, 0.44 } },
    [3] = { id = "lava",     nome = "Lava Forge",        cor = { 1.0, 0.55, 0.35 } },
    [4] = { id = "cripta",   nome = "Frozen Crypt",        cor = { 0.65, 0.82, 0.98 } },
    [5] = { id = "hightech", nome = "High-Tech Sector",      cor = { 0.45, 0.85, 0.92 } },
    [6] = { id = "abismo",   nome = "Abyss Core",     cor = { 0.78, 0.42, 0.92 } },
}

local function clonarTabelaSimples(orig)
    if type(orig) ~= "table" then return orig end
    local copia = {}
    for k, v in pairs(orig) do
        copia[k] = clonarTabelaSimples(v)
    end
    return copia
end

-- -------------------------------------------------------------------------
-- ANDAR 0: VILA DE PEASANTBULIL (3 Lojas, Fonte Central, Velhinho de Preto)
-- -------------------------------------------------------------------------
local function gerarVilaInicial()
    local larg, alt = 15, 12
    local mapa = {}
    for y = 1, alt do
        mapa[y] = {}
        for x = 1, larg do
            if x == 1 or y == 1 or x == larg or y == alt then
                mapa[y][x] = 3 -- Muro da vila
            else
                mapa[y][x] = 1 -- Grama da vila
            end
        end
    end

    -- Praça central pavimentada em volta da fonte (8, 6)
    for y = 4, 8 do
        for x = 6, 10 do
            mapa[y][x] = 2
        end
    end

    -- Caminhos ligando as 3 lojas à praça e à entrada das ruínas (14, 11)
    for x = 3, 12 do mapa[4][x] = 2 end -- Caminho norte (Armas <-> Armaduras)
    for y = 3, 9 do mapa[y][4] = 2 end  -- Caminho oeste (Armas <-> Poções)
    for x = 3, 8 do mapa[8][x] = 2 end  -- Caminho sul-oeste (Poções <-> Praça)
    for x = 8, 14 do mapa[6][x] = 2 end -- Estrada leste
    for y = 6, 11 do mapa[y][14] = 2 end -- Estrada até o portão das ruínas

    -- Pequenas fachadas decorativas atrás das 3 lojas (deixando a frente aberta)
    mapa[2][2] = 3; mapa[2][3] = 3; mapa[2][4] = 3   -- Loja de Armas (noroeste)
    mapa[2][11] = 3; mapa[2][12] = 3; mapa[2][13] = 3 -- Loja de Armaduras (nordeste)
    mapa[10][2] = 3; mapa[10][3] = 3; mapa[10][4] = 3 -- Loja de Poções (sudoeste)

    -- Fonte de pedra no centro exato da vila
    mapa[6][8] = 5

    -- Saída para o Andar 1 (Ruínas de Peasantbulil)
    mapa[11][14] = 4

    -- Copia NPCs da vila definidos em dados/npcs.lua
    local npcs = {}
    for _, n in ipairs(Npcs.vila) do
        table.insert(npcs, clonarTabelaSimples(n))
    end

    -- Baú de boas-vindas com poção inicial no jardim leste
    local baus = {
        {
            x = 13, y = 9, aberto = false, trancado = false,
            item = Itens.criar("pocao_cura_leve")
        }
    }

    return {
        numero     = 0,
        ehVila     = true,
        nome       = "Village of Peasantbulil",
        spawnX     = 6,
        spawnY     = 6,
        fonteX     = 8,
        fonteY     = 6,
        mapa       = mapa,
        npcs       = npcs,
        inimigos   = {},
        baus       = baus,
        itensChao  = {},
        tema       = "vila",
        corTema    = BIOMAS[0].cor,
    }
end

-- -------------------------------------------------------------------------
-- GERADOR DE ANDARES DA MASMORRA (1 a 36)
-- -------------------------------------------------------------------------
local function gerarMapa(largura, altura, temEscada)
    local mapa = {}
    for y = 1, altura do
        mapa[y] = {}
        for x = 1, largura do
            mapa[y][x] = (x == 1 or y == 1 or x == largura or y == altura) and 3 or 1
        end
    end

    -- Pilares internos (nunca invade a área inicial 2..5 x 2..4 nem o canto da escada)
    for y = 3, altura - 2 do
        for x = 3, largura - 2 do
            if (x > 5 or y > 4) and (x < largura - 3 or y < altura - 3) then
                if math.random() < 0.14 then mapa[y][x] = 3 end
            end
        end
    end

    -- Trilha garantida do ponto inicial (3, 3) até a escada de descida
    local cx, cy = 3, 3
    mapa[cy][cx] = 2
    while cx < largura - 1 or cy < altura - 1 do
        if cx < largura - 1 and (cy == altura - 1 or math.random() < 0.55) then
            cx = cx + 1
        else
            cy = cy + 1
        end
        mapa[cy][cx] = 2
    end

    -- Garante saguão inicial sempre livre ao redor do spawn (3, 3)
    for y = 2, 4 do
        for x = 2, 5 do
            if mapa[y][x] == 3 then mapa[y][x] = 1 end
        end
    end

    if temEscada then
        mapa[altura - 1][largura - 1] = 4
    end
    return mapa
end

local function acharPosicaoLivre(mapa, ocupados, minX, minY)
    local alt, larg = #mapa, #mapa[1]
    for _ = 1, 200 do
        local x = math.random(minX or 2, math.max(2, larg - 1))
        local y = math.random(minY or 2, math.max(2, alt - 1))
        local chave = x .. "," .. y
        local t = mapa[y] and mapa[y][x]
        if t and t ~= 3 and t ~= 4 and t ~= 5 and t ~= 6 and not ocupados[chave] then
            ocupados[chave] = true
            return x, y
        end
    end
    for y = 2, alt - 1 do
        for x = 2, larg - 1 do
            local chave = x .. "," .. y
            local t = mapa[y] and mapa[y][x]
            if t and t ~= 3 and t ~= 4 and t ~= 5 and t ~= 6 and not ocupados[chave] then
                ocupados[chave] = true
                return x, y
            end
        end
    end
    return 2, 2
end

local function criarBauManual(opts)
    opts = opts or {}
    local andar = opts.andar or 1
    local trancado = true
    if opts.trancado ~= nil then
        trancado = opts.trancado
    end
    local cd = opts.cd or (Pericias and Pericias.cdPorAndar and Pericias.cdPorAndar(andar) or 12)

    local itemResolvido = opts.item
    if not itemResolvido and Itens and Itens.criar then
        itemResolvido = Itens.criar(opts.itemId or opts.icone)
        if itemResolvido and itemResolvido.empilhavel then
            itemResolvido.qtd = opts.quantidade or 1
        end
    end
    if not itemResolvido then
        itemResolvido = {
            id = opts.itemId or opts.icone or "item_manual",
            nome = opts.nomeItem or opts.icone or "Item",
            icone = opts.icone or "icone_padrao",
            quantidade = opts.quantidade or 1,
        }
    end

    return {
        tipo = "bau",
        andar = andar,
        trancado = trancado,
        aberto = false,
        icone = opts.icone or itemResolvido.icone or "icone_padrao",
        item = itemResolvido,
        conteudo = opts.conteudo or {
            icone = opts.icone or itemResolvido.icone or "icone_padrao",
            nome = opts.nomeItem or itemResolvido.nome or "Item",
            quantidade = opts.quantidade or 1,
        },
        teste = trancado and {
            pericia = opts.pericia or "arrombamento",
            cd = cd,
            andar = andar,
            resolvido = false,
        } or nil,
    }
end

-- Preencha aqui os baús fixos por andar (andar, trancado, cd, icone, itemId / nomeItem, pericia)
local BAUS_MANUAIS = {
    [1] = criarBauManual({
        andar = 1,
        trancado = true,
        cd = 8,
        icone = "pocao_cura_leve",
        nomeItem = "Light Healing",
        quantidade = math.random(1, 6),
        pericia = "arrombamento",
    }),
    [2] = criarBauManual({
        andar = 2,
        trancado = false,
        cd = 0,
        icone = "cajado_carvalho_runico",
        nomeItem = "Light Healing",
        quantidade = 1,
        pericia = "",
    }),

    [3] = criarBauManual({
        andar = 3,
        trancado = true,
        cd = 12,
        icone = "pocao_vida",
        nomeItem = "Life Potion",
        quantidade = math.random(2, 4),
        pericia = "arrombamento",
    }),

    [5] = {
        criarBauManual({
            andar = 5,
            trancado = true,
            cd = 15,
            icone = "pocao_fada",
            nomeItem = "Drunk Fairies",
            quantidade = 1,
            pericia = "arrombamento",
        }),
        criarBauManual({
            andar = 5,
            trancado = false,
            cd = 0,
            icone = "peitoral_reforcado",
            nomeItem = "Reinforced Breastplate",
            quantidade = 1,
            pericia = "",
        }),
    },
    [6] = criarBauManual({
        andar = 6,
        trancado = false,
        cd = 0,
        icone = "placas_aco",
        nomeItem = "Plate Armor",
        quantidade = 1,
        pericia = "",
    }),
    [7] = criarBauManual({
        andar = 7,
        trancado = false,
        cd = 0,
        icone = "cetro_arcano_cristal",
        nomeItem = "Frost Scepter",
        quantidade = 1,
        pericia = "",
    }),
    [8] = criarBauManual({
        andar = 8,
        trancado = false,
        cd = 0,
        icone = "armadura_titanio",
        nomeItem = "Titanium Cuirass",
        quantidade = 1,
        pericia = "",
    }),
    [9] = {
        criarBauManual({
            andar = 9,
            trancado = true,
            cd = 18,
            icone = "sangue_berserker",
            nomeItem = "Berserker Blood",
            quantidade = math.max(1, 6),
            pericia = "arrombamento",
        }),
        criarBauManual({
            andar = 9,
            trancado = true,
            cd = 15,
            icone = "pele_pedra",
            nomeItem = "Stoneskin Tonic",
            quantidade = math.max(1, 6),
            pericia = "arrombamento",
        }),
    },

    [11] = criarBauManual({
        andar = 11,
        trancado = true,
        cd = 21,
        icone = "adaga_adamante",
        nomeItem = "Adamantine Stiletto",
        quantidade = 1,
        pericia = "arrombamento",
    }),

    [12] = criarBauManual({
        andar = 12,
        trancado = false,
        cd = 0,
        icone = "martelo_bosano",
        nomeItem = "Bosano Hammer",
        quantidade = 1,
        pericia = "",
    }),
    [14] = {
        criarBauManual({
            andar = 14,
            trancado = true,
            cd = 12,
            icone = "pedra_amolar",
            nomeItem = "Whetstone",
            quantidade = 2,
            pericia = "arrombamento",
        }),
        criarBauManual({
            andar = 14,
            trancado = false,
            cd = 0,
            icone = "cajado_vazio",
            nomeItem = "Voidweaver Staff",
            quantidade = 1,
            pericia = "",
        }),
    },

    [16] = criarBauManual({
        andar = 6,
        trancado = true,
        cd = 18,
        icone = "elixir_eter",
        nomeItem = "Aether Elixir",
        quantidade = 3,
        pericia = "arrombamento",
    }),


    [18] = criarBauManual({
        andar = 18,
        trancado = true,
        cd = 20,
        icone = "coroa_abissal",
        nomeItem = "Crown Ring",
        quantidade = 1,
        pericia = "arrombamento",
    }),

    [20] = {
        criarBauManual({
            andar = 20,
            trancado = true,
            cd = 21,
            icone = "armadura_prata",
            nomeItem = "Silver Breastplate",
            quantidade = 6,
            pericia = "arrombamento",
        }),
        criarBauManual({
            andar = 20,
            trancado = true,
            cd = 21,
            icone = "armadura_prata",
            nomeItem = "Silver Breastplate",
            quantidade = 6,
            pericia = "arrombamento",
        }),
    },

    [22] = criarBauManual({
        andar = 22,
        trancado = false,
        cd = 0,
        icone = "armadura_titanio",
        nomeItem = "Titanium Cuirass",
        quantidade = 1,
        pericia = "",
    }),

    [24] = {
        criarBauManual({
            andar = 24,
            trancado = true,
            cd = 22,
            icone = "trofeu_mestre_da_forja",
            nomeItem = "Master's Seal",
            quantidade = 1,
            pericia = "arrombamento",
        }),
        criarBauManual({
            andar = 24,
            trancado = false,
            cd = 0,
            icone = "lamina_solar",
            nomeItem = "Solaris Greatsword",
            quantidade = 1,
            pericia = "",
        }),
    },

    [26] = {
        criarBauManual({
            andar = 26,
            trancado = true,
            cd = 27,
            icone = "adaga_omandine",
            nomeItem = "Omandine Shadowblade",
            quantidade = 1,
            pericia = "arrombamento",
        }),
        criarBauManual({
            andar = 26,
            trancado = false,
            cd = 0,
            icone = "espada_bosana",
            nomeItem = "Bosano Blade",
            quantidade = 1,
            pericia = "",
        }),
    },

    [28] = criarBauManual({
        andar = 6,
        trancado = true,
        cd = 24,
        icone = "anel_especialista",
        nomeItem = "Specialist Ring",
        quantidade = 1,
        pericia = "arrombamento",
    }),

    [30] = criarBauManual({
        andar = 30,
        trancado = true,
        cd = 24,
        icone = "coroa_abissal",
        nomeItem = "Crown Ring",
        quantidade = 1,
        pericia = "arrombamento",
    }),
    [31] = criarBauManual({
        andar = 31,
        trancado = false,
        cd = 0,
        icone = "armadura_bosana",
        nomeItem = "Bosano Plate",
        quantidade = 1,
        pericia = "",
    }),

    [34] = criarBauManual({
        andar = 6,
        trancado = true,
        cd = 28,
        icone = "brutalismo",
        nomeItem = "Total Brutality",
        quantidade = 1,
        pericia = "arrombamento",
    }),
}

-- Todos os 36 andares populados
local CONFIG_ANDARES = {
    -- ATO I: Ruínas de Pedra
    [1]  = { nome = "Floor 1: Ancient Ruins",       qtd = 3, mobs = { "slime", "goblin", "kobold_saqueador" } },
    [2]  = { nome = "Floor 2: Forgotten Courtyard",      qtd = 4, mobs = { "slime", "goblin", "rato_lama", "aranha_musgo" } },
    [3]  = { nome = "Floor 3: Throne of Ooze",        qtd = 2, mobs = { "slime", "aranha_musgo" }, boss = "boss_slime" },
    [4]  = { nome = "Floor 4: Harpy Nest",    qtd = 4, mobs = { "goblin", "rato_lama", "harpia", "besouro_couraca" } },
    [5]  = { nome = "Floor 5: Outpost",       qtd = 5, mobs = { "goblin", "harpia", "bandido_ruinas", "diabretedechifres" } },
    [6]  = { nome = "Floor 6: Chief's Hall",       qtd = 2, mobs = { "goblin", "bandido_ruinas" }, boss = "boss_goblin" },

    -- ATO II: Esgotos de Lodo
    [7]  = { nome = "Floor 7: Sewer Entrance",  qtd = 4, mobs = { "zumbi", "morcego", "sanguessuga_gigante" } },
    [8]  = { nome = "Floor 8: Fetid Aqueduct",      qtd = 5, mobs = { "zumbi", "sapo_lodo", "verme_esgoto", "sanguessuga_gigante" } },
    [9]  = { nome = "Floor 9: Mold Lair",       qtd = 2, mobs = { "sapo_lodo", "cogumelo_toxico" }, boss = "boss_bolor" },
    [10] = { nome = "Floor 10: Underground Canal",   qtd = 5, mobs = { "morcego", "sapo_lodo", "sahagin", "cogumelo_toxico" } },
    [11] = { nome = "Floor 11: Reservoir",        qtd = 6, mobs = { "zumbi", "sahagin", "crocodilo_lodo", "verme_esgoto" } },
    [12] = { nome = "Floor 12: Throne of Grease",      qtd = 2, mobs = { "sahagin", "crocodilo_lodo" }, boss = "boss_banha" },

    -- ATO III: Forja de Lava
    [13] = { nome = "Floor 13: Fire Gorge",    qtd = 4, mobs = { "elemental_lava", "salamandra_ignea" } },
    [14] = { nome = "Floor 14: Ancient Foundry",     qtd = 4, mobs = { "elemental_lava", "golem_ferro", "cao_infernal" } },
    [15] = { nome = "Floor 15: Chimera Furnace",  qtd = 2, mobs = { "elemental_lava", "salamandra_ignea" }, boss = "boss_quimera" },
    [16] = { nome = "Floor 16: Blazing Armory",     qtd = 5, mobs = { "golem_ferro", "armadura_viva", "cao_infernal" } },
    [17] = { nome = "Floor 17: Deep Caldera",   qtd = 5, mobs = { "elemental_lava", "armadura_viva", "diabo_cinzas" } },
    [18] = { nome = "Floor 18: Dragon's Nest",     qtd = 2, mobs = { "armadura_viva", "diabo_cinzas" }, boss = "boss_wyvern" },

    -- ATO IV: Cripta Gélida
    [19] = { nome = "Floor 19: Cold Catacombs",    qtd = 5, mobs = { "esqueleto", "fantasma", "vampiro_menor" } },
    [20] = { nome = "Floor 20: Forgotten Tomb",     qtd = 5, mobs = { "esqueleto", "fantasma", "mumia", "banshee_gelida" } },
    [21] = { nome = "Floor 21: Spectral Chamber",    qtd = 2, mobs = { "fantasma", "banshee_gelida" }, boss = "boss_manticora" },
    [22] = { nome = "Floor 22: Stone Mausoleum",   qtd = 5, mobs = { "mumia", "gargula", "vampiro_menor" } },
    [23] = { nome = "Floor 23: Glacial Crypt",      qtd = 6, mobs = { "esqueleto", "gargula", "cavaleiro_morte" } },
    [24] = { nome = "Floor 24: Frozen Throne",     qtd = 2, mobs = { "gargula", "cavaleiro_morte" }, boss = "boss_gigante" },

    -- ATO V: Setor High-Tech
    [25] = { nome = "Floor 25: Neon Corridor",       qtd = 4, mobs = { "robo_neon", "sentinela_laser" } },
    [26] = { nome = "Floor 26: Assembly Line",   qtd = 5, mobs = { "robo_neon", "ciborgue", "drone_medico" } },
    [27] = { nome = "Floor 27: Mechanized Hangar",   qtd = 2, mobs = { "robo_neon", "drone_medico" }, boss = "boss_behemoth" },
    [28] = { nome = "Floor 28: Alpha Lab",    qtd = 5, mobs = { "ciborgue", "torreta", "mutante_quimico" } },
    [29] = { nome = "Floor 29: Biochemical Chamber",   qtd = 6, mobs = { "sentinela_laser", "torreta", "mutante_quimico", "drone_medico" } },
    [30] = { nome = "Floor 30: Scientist's Ring", qtd = 1, mobs = { "torreta", "drone_medico" }, boss = "boss_benzac" },

    -- ATO VI: Núcleo do Abismo
    [31] = { nome = "Floor 31: Edge of the Void",      qtd = 4, mobs = { "abismal", "olho_vazio" } },
    [32] = { nome = "Floor 32: Rift of Madness",    qtd = 5, mobs = { "abismal", "devorador", "arauto_caos" } },
    [33] = { nome = "Floor 33: Chaos Nest",       qtd = 2, mobs = { "abismal", "olho_vazio" }, boss = "boss_hidra" },
    [34] = { nome = "Floor 34: Absolute Abyss",     qtd = 6, mobs = { "abismal", "devorador", "arauto_caos", "titan_sombrio" } },
    [35] = { nome = "Floor 35: Antechamber of the End",    qtd = 6, mobs = { "devorador", "olho_vazio", "titan_sombrio" } },
    [36] = { nome = "Floor 36: Primordial Throne",    qtd = 1, mobs = { "arauto_caos" }, boss = "boss_final_benzac" }
}

local function gerarAndarIndividual(num)
    local cd = Pericias and Pericias.cdPorAndar and Pericias.cdPorAndar(num) or 12
    local cfg = CONFIG_ANDARES[num] or { nome = "Floor " .. num, qtd = 4, mobs = { "slime" } }
    local larg = (num % 3 == 0) and 13 or 14
    local alt  = (num % 3 == 0) and 10 or 11
    local bioma = BIOMAS[math.ceil(num / 6)] or BIOMAS[1]
    local mapa = gerarMapa(larg, alt, num < Andares.TOTAL_ANDARES)

    -- Saguão seguro: herói nasce em (3, 3) com todas as 4 direções livres!
    local ocupados = {
        ["3,3"] = true, ["2,3"] = true, ["4,3"] = true, ["3,2"] = true, ["3,4"] = true
    }
    local npcs, inimigos, baus = {}, {}, {}

    -- No Andar 1, coloca saída de volta para a Vila no canto (2, 2), fora do caminho!
    if num == 1 then
        mapa[2][2] = 6
        ocupados["2,2"] = true
    end

    if Npcs.obterPorAndar then
        for idxNpc, nExtra in ipairs(Npcs.obterPorAndar(num)) do
            local nx = nExtra.x or (4 + idxNpc)
            local ny = nExtra.y or 2
            if not mapa[ny] or not mapa[ny][nx] or mapa[ny][nx] == 3 or mapa[ny][nx] == 4 or ocupados[nx .. "," .. ny] then
                nx, ny = acharPosicaoLivre(mapa, ocupados, 3, 2)
            else
                mapa[ny][nx] = 2
                ocupados[nx .. "," .. ny] = true
            end
            local copia = clonarTabelaSimples(nExtra)
            copia.x, copia.y = nx, ny
            table.insert(npcs, copia)
        end
    end

    -- Mercador do andar posicionado em (5, 2) ou casa livre se ocupada
    local mercador = Npcs.obterMercadorPorAndar(num)
    if mercador then
        local nx, ny = 5, 2
        if not mapa[ny] or not mapa[ny][nx] or mapa[ny][nx] == 3 or mapa[ny][nx] == 4 or ocupados[nx .. "," .. ny] then
            nx, ny = acharPosicaoLivre(mapa, ocupados, 3, 2)
        else
            mapa[ny][nx] = 2
            ocupados[nx .. "," .. ny] = true
        end
        table.insert(npcs, {
            nome   = mercador.nome,
            titulo = mercador.titulo,
            sprite = mercador.sprite or "npc",
            fala   = mercador.fala,
            itens  = mercador.itens,
            ehLoja = true,
            x      = nx,
            y      = ny
        })
    end

    -- Inimigos comuns
    local listaMobs = cfg.mobs or { "slime" }
    for _ = 1, (cfg.qtd or 3) do
        if #listaMobs > 0 then
            local ex, ey = acharPosicaoLivre(mapa, ocupados, 4, 3)
            local idMob = listaMobs[math.random(#listaMobs)]
            local mob = Bestiario.criar(idMob, ex, ey, 0)
            if mob then table.insert(inimigos, mob) end
        end
    end

    -- Chefe
    if cfg.boss then
        local bx, by = acharPosicaoLivre(mapa, ocupados, math.floor(larg / 2), math.floor(alt / 2))
        local chefe = Bestiario.criar(cfg.boss, bx, by, 0)
        if chefe then
            chefe.ehBoss = true
            chefe.ehBossFinal = (num == Andares.TOTAL_ANDARES)
            table.insert(inimigos, chefe)
        end
    end

    -- Baú comum do andar
    local px, py = acharPosicaoLivre(mapa, ocupados, 3, 2)
    local itemBau = Itens.sortearItem(num)
    table.insert(baus, {
        x = px,
        y = py,
        aberto = false,
        trancado = false,
        item = itemBau,
        teste = {
            pericia = "percepcao",
            cd = cd,
            andar = num,
            resolvido = false,
        }
    })

    -- Baú(s) manual(is) configurado(s) para este andar (suporta 1 baú ou lista de baús)
    local entradaBaus = BAUS_MANUAIS[num]
    if entradaBaus then
        local listaBaus = (entradaBaus.tipo == "bau") and { entradaBaus } or entradaBaus
        for _, moldeBau in ipairs(listaBaus) do
            local mx, my = acharPosicaoLivre(mapa, ocupados, 4, 3)
            local bauManual = clonarTabelaSimples(moldeBau)
            bauManual.x = mx
            bauManual.y = my
            bauManual.aberto = false
            table.insert(baus, bauManual)
        end
    end

    -- Baú trancado extra (45% de chance) — requer perícia Arrombamento
    if math.random(100) <= 45 then
        local tx, ty = acharPosicaoLivre(mapa, ocupados, 4, 3)
        local itemRaro = Itens.sortearItem(math.min(Andares.TOTAL_ANDARES, num + 3))
        table.insert(baus, {
            x = tx,
            y = ty,
            aberto = false,
            trancado = true,
            item = itemRaro,
            teste = {
                pericia = "arrombamento",
                cd = cd,
                andar = num,
                resolvido = false,
            }
        })
    end

    return {
        numero     = num,
        ehVila     = false,
        nome       = cfg.nome,
        spawnX     = 3,
        spawnY     = 3,
        mapa       = mapa,
        npcs       = npcs,
        inimigos   = inimigos,
        baus       = baus,
        itensChao  = {},
        mobsPool   = listaMobs,
        tema       = bioma.id,
        corTema    = bioma.cor,
    }
end

-- Confere se escada, baús, NPCs e inimigos são alcançáveis a partir do ponto inicial
local function andarTransitavel(andar)
    local mapa = andar.mapa
    local fixos = {}
    for _, b in ipairs(andar.baus) do fixos[b.x .. "," .. b.y] = true end
    for _, n in ipairs(andar.npcs) do fixos[n.x .. "," .. n.y] = true end

    local visto = { [andar.spawnX .. "," .. andar.spawnY] = true }
    local fila, i = { { andar.spawnX, andar.spawnY } }, 1
    local dirs = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
    while fila[i] do
        local x, y = fila[i][1], fila[i][2]
        i = i + 1
        for _, d in ipairs(dirs) do
            local nx, ny = x + d[1], y + d[2]
            local k = nx .. "," .. ny
            local t = mapa[ny] and mapa[ny][nx]
            if t and t ~= 3 and t ~= 4 and t ~= 6 and not fixos[k] and not visto[k] then
                visto[k] = true
                fila[#fila + 1] = { nx, ny }
            end
        end
    end

    local function encosta(x, y)
        for _, d in ipairs(dirs) do
            if visto[(x + d[1]) .. "," .. (y + d[2])] then return true end
        end
        return false
    end

    for y = 1, #mapa do
        for x = 1, #mapa[1] do
            if (mapa[y][x] == 4 or mapa[y][x] == 6) and not encosta(x, y) then return false end
        end
    end
    for _, b in ipairs(andar.baus) do if not encosta(b.x, b.y) then return false end end
    for _, n in ipairs(andar.npcs) do if not encosta(n.x, n.y) then return false end end
    for _, e in ipairs(andar.inimigos) do if not visto[e.x .. "," .. e.y] then return false end end
    return true
end

local function gerarAndarValido(num)
    local andar
    for _ = 1, 100 do
        andar = gerarAndarIndividual(num)
        if andarTransitavel(andar) then break end
    end
    return andar
end
Andares.transitavel = andarTransitavel

Andares.cache = {}

function Andares.criar()
    local lista = {}
    lista[0] = gerarVilaInicial()
    for num = 1, Andares.TOTAL_ANDARES do
        lista[num] = gerarAndarValido(num)
    end
    Andares.cache = lista
    return lista
end

function Andares.obter(num)
    if not Andares.cache or not Andares.cache[0] then
        Andares.criar()
    end
    return Andares.cache[num] or Andares.cache[0]
end

-- Garante que saves antigos recebam os novos NPCs de dungeon sem precisar reiniciar a campanha!
function Andares.sincronizarNpcs(listaAndares)
    if not listaAndares or not Npcs.obterPorAndar then return end
    for num = 1, Andares.TOTAL_ANDARES do
        local a = listaAndares[num]
        if a and a.mapa then
            a.npcs = a.npcs or {}
            local existentes = {}
            local ocupados = {
                ["3,3"] = true, ["2,3"] = true, ["4,3"] = true, ["3,2"] = true, ["3,4"] = true,
            }
            for _, n in ipairs(a.npcs) do
                if n.id then existentes[n.id] = true end
                if n.x and n.y then ocupados[n.x .. "," .. n.y] = true end
            end
            for _, b in ipairs(a.baus or {}) do
                if b.x and b.y then ocupados[b.x .. "," .. b.y] = true end
            end
            for _, e in ipairs(a.inimigos or {}) do
                if e.x and e.y then ocupados[e.x .. "," .. e.y] = true end
            end

            for idxNpc, nExtra in ipairs(Npcs.obterPorAndar(num)) do
                if nExtra.id and not existentes[nExtra.id] then
                    local nx = nExtra.x or (4 + idxNpc)
                    local ny = nExtra.y or 2
                    local mapa = a.mapa
                    if not mapa[ny] or not mapa[ny][nx] or mapa[ny][nx] == 3 or mapa[ny][nx] == 4 or ocupados[nx .. "," .. ny] then
                        nx, ny = acharPosicaoLivre(mapa, ocupados, 3, 2)
                    else
                        mapa[ny][nx] = 2
                        ocupados[nx .. "," .. ny] = true
                    end
                    local copia = clonarTabelaSimples(nExtra)
                    copia.x, copia.y = nx, ny
                    table.insert(a.npcs, copia)
                    existentes[nExtra.id] = true
                end
            end
        end
    end
end

return Andares
