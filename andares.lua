-- =========================================================================
-- ANDARES.LUA — Vila de Peasantbulil (Andar 0) + 36 Andares da Masmorra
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
    [0] = { id = "vila",     nome = "Vila de Peasantbulil", cor = { 1.0, 1.0, 1.0 } },
    [1] = { id = "floresta", nome = "Ruínas de Pedra",      cor = { 0.95, 0.95, 0.92 } },
    [2] = { id = "lodo",     nome = "Esgotos de Lodo",      cor = { 0.52, 0.54, 0.44 } },
    [3] = { id = "lava",     nome = "Forja de Lava",        cor = { 1.0, 0.55, 0.35 } },
    [4] = { id = "cripta",   nome = "Cripta Gélida",        cor = { 0.65, 0.82, 0.98 } },
    [5] = { id = "hightech", nome = "Setor High-Tech",      cor = { 0.45, 0.85, 0.92 } },
    [6] = { id = "abismo",   nome = "Núcleo do Abismo",     cor = { 0.78, 0.42, 0.92 } },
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
        nome       = "Vila de Peasantbulil",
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
    if not itemResolvido and opts.itemId and Itens and Itens.criar then
        itemResolvido = Itens.criar(opts.itemId)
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
    [6] = criarBauManual({
        andar = 6,
        trancado = true,
        cd = 14,
        icone = "machado_ferro",
        nomeItem = "Machado de Ferro",
        quantidade = 1,
        pericia = "arrombamento",
    }),

    [3] = criarBauManual({
        andar = 6,
        trancado = true,
        cd = 9,
        icone = "pocao_vida",
        nomeItem = "Poção de Vida",
        quantidade = 1,
        pericia = "arrombamento",
    }),

    [7] = criarBauManual({
        andar = 6,
        trancado = true,
        cd = 12,
        icone = "pocao_hanzanabil",
        nomeItem = "Poção Hanzaanabil",
        quantidade = 3,
        pericia = "arrombamento",
    }),

    [9] = criarBauManual({
        andar = 6,
        trancado = true,
        cd = 16,
        icone = "pocao_fada",
        nomeItem = "Fadas Bêbadas",
        quantidade = 1,
        pericia = "arrombamento",
    }),

    [11] = criarBauManual({
        andar = 6,
        trancado = true,
        cd = 14,
        icone = "pocao_armanza",
        nomeItem = "ArmanzaBuff",
        quantidade = 3,
        pericia = "arrombamento",
    }),

    [12] = criarBauManual({
        andar = 12,
        trancado = true,
        cd = 19,
        icone = "martelo_bosano",
        nomeItem = "Martelo Bosano",
        quantidade = 1,
        pericia = "arrombamento",
    }),
    [14] = criarBauManual({
        andar = 6,
        trancado = true,
        cd = 12,
        icone = "pedra_amolar",
        nomeItem = "Amoladora",
        quantidade = 2,
        pericia = "arrombamento",
    }),

    [16] = criarBauManual({
        andar = 6,
        trancado = true,
        cd = 18,
        icone = "elixir_eter",
        nomeItem = "Elixir do Éter",
        quantidade = 3,
        pericia = "arrombamento",
    }),


    [18] = criarBauManual({
        andar = 18,
        trancado = true,
        cd = 20,
        icone = "coroa_abissal",
        nomeItem = "Anel-Coroa",
        quantidade = 1,
        pericia = "arrombamento",
    }),

    [20] = criarBauManual({
        andar = 6,
        trancado = true,
        cd = 18,
        icone = "pocao_bosana",
        nomeItem = "Poção bosana",
        quantidade = 6,
        pericia = "arrombamento",
    }),

    [22] = criarBauManual({
        andar = 6,
        trancado = true,
        cd = 19,
        icone = "tonico_proeza",
        nomeItem = "Tônico de Proeza",
        quantidade = 4,
        pericia = "arrombamento",
    }),

    [24] = criarBauManual({
        andar = 24,
        trancado = true,
        cd = 22,
        icone = "trofeu_mestre_da_forja",
        nomeItem = "Selo do Mestre",
        quantidade = 1,
        pericia = "arrombamento",
    }),

    [26] = criarBauManual({
        andar = 6,
        trancado = true,
        cd = 20,
        icone = "pocao_dalibosilbosana",
        nomeItem = "Poção DaliBosil",
        quantidade = 3,
        pericia = "arrombamento",
    }),

    [28] = criarBauManual({
        andar = 6,
        trancado = true,
        cd = 19,
        icone = "oleo_regeneracao",
        nomeItem = "Regenerador",
        quantidade = 3,
        pericia = "arrombamento",
    }),

    [30] = criarBauManual({
        andar = 30,
        trancado = true,
        cd = 24,
        icone = "espada_omandine",
        nomeItem = "Lâmina Omandine",
        quantidade = 1,
        pericia = "arrombamento",
    }),

    [6] = criarBauManual({
        andar = 6,
        trancado = true,
        cd = 28,
        icone = "brutalismo",
        nomeItem = "Brutalidade Total",
        quantidade = 1,
        pericia = "arrombamento",
    }),
}

-- Todos os 36 andares populados
local CONFIG_ANDARES = {
    -- ATO I: Ruínas de Pedra
    [1]  = { nome = "Andar 1: Ruínas Antigas",       qtd = 3, mobs = { "slime", "goblin", "kobold_saqueador" } },
    [2]  = { nome = "Andar 2: Pátio Esquecido",      qtd = 4, mobs = { "slime", "goblin", "rato_lama", "aranha_musgo" } },
    [3]  = { nome = "Andar 3: Trono do Lodo",        qtd = 2, mobs = { "slime", "aranha_musgo" }, boss = "boss_slime" },
    [4]  = { nome = "Andar 4: Ninho das Harpias",    qtd = 4, mobs = { "goblin", "rato_lama", "harpia", "besouro_couraca" } },
    [5]  = { nome = "Andar 5: Posto Avançado",       qtd = 5, mobs = { "goblin", "harpia", "bandido_ruinas", "diabretedechifres" } },
    [6]  = { nome = "Andar 6: Salão do Chefe",       qtd = 2, mobs = { "goblin", "bandido_ruinas" }, boss = "boss_goblin" },

    -- ATO II: Esgotos de Lodo
    [7]  = { nome = "Andar 7: Entrada dos Esgotos",  qtd = 4, mobs = { "zumbi", "morcego", "sanguessuga_gigante" } },
    [8]  = { nome = "Andar 8: Aqueduto Fétido",      qtd = 5, mobs = { "zumbi", "sapo_lodo", "verme_esgoto", "sanguessuga_gigante" } },
    [9]  = { nome = "Andar 9: Covil do Bolor",       qtd = 2, mobs = { "sapo_lodo", "cogumelo_toxico" }, boss = "boss_bolor" },
    [10] = { nome = "Andar 10: Canal Subterrâneo",   qtd = 5, mobs = { "morcego", "sapo_lodo", "sahagin", "cogumelo_toxico" } },
    [11] = { nome = "Andar 11: Reservatório",        qtd = 6, mobs = { "zumbi", "sahagin", "crocodilo_lodo", "verme_esgoto" } },
    [12] = { nome = "Andar 12: Trono da Banha",      qtd = 2, mobs = { "sahagin", "crocodilo_lodo" }, boss = "boss_banha" },

    -- ATO III: Forja de Lava
    [13] = { nome = "Andar 13: Garganta de Fogo",    qtd = 4, mobs = { "elemental_lava", "salamandra_ignea" } },
    [14] = { nome = "Andar 14: Fundição Antiga",     qtd = 4, mobs = { "elemental_lava", "golem_ferro", "cao_infernal" } },
    [15] = { nome = "Andar 15: Fornalha Quimérica",  qtd = 2, mobs = { "elemental_lava", "salamandra_ignea" }, boss = "boss_quimera" },
    [16] = { nome = "Andar 16: Arsenal Ardente",     qtd = 5, mobs = { "golem_ferro", "armadura_viva", "cao_infernal" } },
    [17] = { nome = "Andar 17: Caldeira Profunda",   qtd = 5, mobs = { "elemental_lava", "armadura_viva", "diabo_cinzas" } },
    [18] = { nome = "Andar 18: Ninho do Dragão",     qtd = 2, mobs = { "armadura_viva", "diabo_cinzas" }, boss = "boss_wyvern" },

    -- ATO IV: Cripta Gélida
    [19] = { nome = "Andar 19: Catacumbas Frias",    qtd = 5, mobs = { "esqueleto", "fantasma", "vampiro_menor" } },
    [20] = { nome = "Andar 20: Tumba Esquecida",     qtd = 5, mobs = { "esqueleto", "fantasma", "mumia", "banshee_gelida" } },
    [21] = { nome = "Andar 21: Câmara Espectral",    qtd = 2, mobs = { "fantasma", "banshee_gelida" }, boss = "boss_manticora" },
    [22] = { nome = "Andar 22: Mausoléu de Pedra",   qtd = 5, mobs = { "mumia", "gargula", "vampiro_menor" } },
    [23] = { nome = "Andar 23: Cripta Glacial",      qtd = 6, mobs = { "esqueleto", "gargula", "cavaleiro_morte" } },
    [24] = { nome = "Andar 24: Trono Congelado",     qtd = 2, mobs = { "gargula", "cavaleiro_morte" }, boss = "boss_gigante" },

    -- ATO V: Setor High-Tech
    [25] = { nome = "Andar 25: Corredor Neon",       qtd = 4, mobs = { "robo_neon", "sentinela_laser" } },
    [26] = { nome = "Andar 26: Linha de Montagem",   qtd = 5, mobs = { "robo_neon", "ciborgue", "drone_medico" } },
    [27] = { nome = "Andar 27: Hangar Mecanizado",   qtd = 2, mobs = { "robo_neon", "drone_medico" }, boss = "boss_behemoth" },
    [28] = { nome = "Andar 28: Laboratório Alfa",    qtd = 5, mobs = { "ciborgue", "torreta", "mutante_quimico" } },
    [29] = { nome = "Andar 29: Câmara Bioquímica",   qtd = 6, mobs = { "sentinela_laser", "torreta", "mutante_quimico", "drone_medico" } },
    [30] = { nome = "Andar 30: Ringue do Cientista", qtd = 1, mobs = { "torreta", "drone_medico" }, boss = "boss_benzac" },

    -- ATO VI: Núcleo do Abismo
    [31] = { nome = "Andar 31: Borda do Vazio",      qtd = 4, mobs = { "abismal", "olho_vazio" } },
    [32] = { nome = "Andar 32: Fenda da Loucura",    qtd = 5, mobs = { "abismal", "devorador", "arauto_caos" } },
    [33] = { nome = "Andar 33: Ninho do Caos",       qtd = 2, mobs = { "abismal", "olho_vazio" }, boss = "boss_hidra" },
    [34] = { nome = "Andar 34: Abismo Absoluto",     qtd = 6, mobs = { "abismal", "devorador", "arauto_caos", "titan_sombrio" } },
    [35] = { nome = "Andar 35: Antessala do Fim",    qtd = 6, mobs = { "devorador", "olho_vazio", "titan_sombrio" } },
    [36] = { nome = "Andar 36: Trono Primordial",    qtd = 1, mobs = { "arauto_caos" }, boss = "boss_final_benzac" }
}

local function gerarAndarIndividual(num)
    local cd = Pericias and Pericias.cdPorAndar and Pericias.cdPorAndar(num) or 12
    local cfg = CONFIG_ANDARES[num] or { nome = "Andar " .. num, qtd = 4, mobs = { "slime" } }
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

    -- Mercador do andar posicionado em (5, 2)
    local mercador = Npcs.obterMercadorPorAndar(num)
    if mercador then
        local nx, ny = 5, 2
        mapa[ny][nx] = 2
        ocupados[nx .. "," .. ny] = true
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

    -- Baú manual configurado para este andar
    if BAUS_MANUAIS[num] then
        local mx, my = acharPosicaoLivre(mapa, ocupados, 4, 3)
        local bauManual = clonarTabelaSimples(BAUS_MANUAIS[num])
        bauManual.x = mx
        bauManual.y = my
        bauManual.aberto = false
        table.insert(baus, bauManual)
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

Andares.cache = {}

function Andares.criar()
    local lista = {}
    lista[0] = gerarVilaInicial()
    for num = 1, Andares.TOTAL_ANDARES do
        lista[num] = gerarAndarIndividual(num)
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

return Andares
