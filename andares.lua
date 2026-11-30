-- =========================================================================
-- ANDARES.LUA — Gerador de Andares e Mapeamento
-- =========================================================================
local Entidade  = require("entidade")
local Bestiario = require("bestiario")
local NpcsLoja  = require("npcs_loja")

local statusItens, Itens = pcall(require, "itens")
if not statusItens then Itens = nil end

local Andares = {}
local TOTAL_ANDARES = 36

local BIOMAS = {
    [1] = { id = "floresta", nome = "Ruínas de Pedra", cor = { 1.0, 1.0, 1.0 } },
    [2] = { id = "lodo",     nome = "Esgotos de Lodo",  cor = { 0.5, 0.9, 0.4 } },
    [3] = { id = "lava",     nome = "Forja de Lava",    cor = { 1.0, 0.4, 0.2 } },
    [4] = { id = "cripta",   nome = "Cripta Gélida",    cor = { 0.5, 0.8, 1.0 } },
    [5] = { id = "hightech", nome = "Setor High-Tech",  cor = { 0.3, 0.9, 0.9 } },
    [6] = { id = "abismo",   nome = "Núcleo do Abismo", cor = { 0.8, 0.3, 0.9 } },
}

-- Gera a matriz sem NENHUM valor nil
local function gerarMapa(largura, altura, pisoBase, pisoEstrada, temEscada)
    pisoBase = pisoBase or 1
    pisoEstrada = pisoEstrada or 2

    local mapa = {}
    for y = 1, altura do
        mapa[y] = {}
        for x = 1, largura do
            if x == 1 or y == 1 or x == largura or y == altura then
                mapa[y][x] = 3 -- Parede externa
            else
                mapa[y][x] = pisoBase -- Chão sólido garantido (Tile 1)
            end
        end
    end

    -- Pilares internos
    for y = 3, altura - 2 do
        for x = 3, largura - 2 do
            if (x > 4 or y > 4) and (x < largura - 3 or y < altura - 3) then
                if math.random() < 0.14 then
                    mapa[y][x] = 3
                end
            end
        end
    end

    -- Trilha garantida do spawn (2, 2) até a saída (Tile 2)
    local cx, cy = 2, 2
    mapa[cy][cx] = pisoEstrada
    while cx < largura - 1 or cy < altura - 1 do
        if cx < largura - 1 and (cy == altura - 1 or math.random() < 0.55) then
            cx = cx + 1
        else
            cy = cy + 1
        end
        mapa[cy][cx] = pisoEstrada
    end

    if temEscada then
        mapa[altura - 1][largura - 1] = 4
    end

    return mapa
end

-- Encontra célula livre real no chão
local function acharPosicaoLivre(mapa, ocupados, minX, minY)
    local altura = #mapa
    local largura = #mapa[1]

    for _ = 1, 200 do
        local x = math.random(minX or 2, math.max(2, largura - 1))
        local y = math.random(minY or 2, math.max(2, altura - 1))
        local chave = x .. "," .. y
        local t = mapa[y] and mapa[y][x]
        if t and t ~= 3 and t ~= 4 and not ocupados[chave] then
            ocupados[chave] = true
            return x, y
        end
    end

    -- Varredura de segurança caso o random colida
    for y = 2, altura - 1 do
        for x = 2, largura - 1 do
            local chave = x .. "," .. y
            local t = mapa[y] and mapa[y][x]
            if t and t ~= 3 and t ~= 4 and not ocupados[chave] then
                ocupados[chave] = true
                return x, y
            end
        end
    end

    return 2, 2
end

local CONFIG_ANDARES = {
    -- ATO I: Ruínas de Pedra
    [1]  = { nome = "Andar 1: Ruínas Antigas",      piso = 1, estrada = 2, npc = true,  qtd = 3, mobs = { "slime", "goblin" } },
    [2]  = { nome = "Andar 2: Pátio Esquecido",     piso = 1, estrada = 2, npc = false, qtd = 4, mobs = { "slime", "goblin", "rato_lama" } },
    [3]  = { nome = "Andar 3: Trono do Lodo",       piso = 1, estrada = 2, npc = false, qtd = 2, mobs = { "slime" }, boss = "boss_slime" },
    [4]  = { nome = "Andar 4: Ninho das Harpias",   piso = 1, estrada = 2, npc = false, qtd = 4, mobs = { "goblin", "rato_lama", "harpia" } },
    [5]  = { nome = "Andar 5: Posto Avançado",      piso = 1, estrada = 2, npc = false, qtd = 5, mobs = { "goblin", "harpia" } },
    [6]  = { nome = "Andar 6: Salão do Chefe",      piso = 1, estrada = 2, npc = false, qtd = 2, mobs = { "goblin" }, boss = "boss_goblin" },

    -- ATO II: Esgotos de Lodo
    [7]  = { nome = "Andar 7: Entrada dos Esgotos", piso = 1, estrada = 2, npc = false, qtd = 4, mobs = { "zumbi", "morcego" } },
    [8]  = { nome = "Andar 8: Aqueduto Fétido",     piso = 1, estrada = 2, npc = false, qtd = 5, mobs = { "zumbi", "morcego", "sapo_lodo" } },
    [9]  = { nome = "Andar 9: Covil do Bolor",      piso = 1, estrada = 2, npc = false, qtd = 2, mobs = { "sapo_lodo" }, boss = "boss_bolor" },
    [10] = { nome = "Andar 10: Canal Subterrâneo",  piso = 1, estrada = 2, npc = false, qtd = 5, mobs = { "morcego", "sapo_lodo", "sahagin" } },
    [11] = { nome = "Andar 11: Reservatório",       piso = 1, estrada = 2, npc = true,  qtd = 6, mobs = { "zumbi", "sahagin" } },
    [12] = { nome = "Andar 12: Trono da Banha",     piso = 1, estrada = 2, npc = false, qtd = 2, mobs = { "sahagin" }, boss = "boss_banha" },

    -- ATO III: Forja de Lava
    [13] = { nome = "Andar 13: Garganta de Fogo",   piso = 1, estrada = 2, npc = false, qtd = 4, mobs = { "elemental_lava" } },
    [14] = { nome = "Andar 14: Fundição Antiga",    piso = 1, estrada = 2, npc = false, qtd = 4, mobs = { "elemental_lava", "golem_ferro" } },
    [15] = { nome = "Andar 15: Fornalha Quimérica", piso = 1, estrada = 2, npc = false, qtd = 2, mobs = { "elemental_lava" }, boss = "boss_quimera" },
    [16] = { nome = "Andar 16: Arsenal Ardente",    piso = 1, estrada = 2, npc = false, qtd = 5, mobs = { "golem_ferro", "armadura_viva" } },
    [17] = { nome = "Andar 17: Caldera Profunda",   piso = 1, estrada = 2, npc = false, qtd = 5, mobs = { "elemental_lava", "armadura_viva" } },
    [18] = { nome = "Andar 18: Ninho do Dragão",    piso = 1, estrada = 2, npc = false, qtd = 2, mobs = { "armadura_viva" }, boss = "boss_wyvern" },

    -- ATO IV: Cripta Gélida
    [19] = { nome = "Andar 19: Catacumbas Frias",   piso = 1, estrada = 2, npc = false, qtd = 5, mobs = { "esqueleto", "fantasma" } },
    [20] = { nome = "Andar 20: Tumba Esquecida",    piso = 1, estrada = 2, npc = false, qtd = 5, mobs = { "esqueleto", "fantasma", "mumia" } },
    [21] = { nome = "Andar 21: Câmara Espectral",   piso = 1, estrada = 2, npc = false, qtd = 2, mobs = { "fantasma" }, boss = "boss_manticora" },
    [22] = { nome = "Andar 22: Mausoléu de Pedra",  piso = 1, estrada = 2, npc = false, qtd = 5, mobs = { "mumia", "gargula" } },
    [23] = { nome = "Andar 23: Cripta Glacial",     piso = 1, estrada = 2, npc = false, qtd = 6, mobs = { "esqueleto", "gargula" } },
    [24] = { nome = "Andar 24: Trono Congelado",    piso = 1, estrada = 2, npc = false, qtd = 2, mobs = { "gargula" }, boss = "boss_gigante" },

    -- ATO V: Setor High-Tech
    [25] = { nome = "Andar 25: Corredor Neon",      piso = 1, estrada = 2, npc = false, qtd = 4, mobs = { "robo_neon" } },
    [26] = { nome = "Andar 26: Linha de Montagem",  piso = 1, estrada = 2, npc = false, qtd = 5, mobs = { "robo_neon", "ciborgue" } },
    [27] = { nome = "Andar 27: Hangar Mecanizado",  piso = 1, estrada = 2, npc = false, qtd = 2, mobs = { "robo_neon" }, boss = "boss_behemoth" },
    [28] = { nome = "Andar 28: Laboratório Alfa",   piso = 1, estrada = 2, npc = false, qtd = 5, mobs = { "ciborgue", "torreta" } },
    [29] = { nome = "Andar 29: Câmara Bioquímica",  piso = 1, estrada = 2, npc = false, qtd = 6, mobs = { "robo_neon", "torreta" } },
    [30] = { nome = "Andar 30: Ringue do Cientista",piso = 1, estrada = 2, npc = false, qtd = 1, mobs = { "torreta" }, boss = "boss_benzac" },

    -- ATO VI: Núcleo do Abismo
    [31] = { nome = "Andar 31: Borda do Vazio",     piso = 1, estrada = 2, npc = false, qtd = 4, mobs = { "abismal" } },
    [32] = { nome = "Andar 32: Fenda da Loucura",   piso = 1, estrada = 2, npc = false, qtd = 5, mobs = { "abismal", "devorador" } },
    [33] = { nome = "Andar 33: Ninho do Caos",      piso = 1, estrada = 2, npc = false, qtd = 2, mobs = { "abismal" }, boss = "boss_hidra" },
    [34] = { nome = "Andar 34: Abismo Absoluto",    piso = 1, estrada = 2, npc = false, qtd = 6, mobs = { "abismal", "devorador" } },
    [35] = { nome = "Andar 35: Antesala do Fim",    piso = 1, estrada = 2, npc = false, qtd = 6, mobs = { "devorador" } },
    [36] = { nome = "Andar 36: Trono Primordial",   piso = 1, estrada = 2, npc = false, qtd = 1, mobs = {}, boss = "boss_final_benzac" }
}

local function gerarAndarIndividual(num)
    local cfg = CONFIG_ANDARES[num] or {
        nome = "Andar " .. num,
        piso = 1, estrada = 2,
        npc = false, qtd = 4,
        mobs = { "slime" }
    }

    local larg = (num % 3 == 0) and 13 or 14
    local alt  = (num % 3 == 0) and 10 or 11
    local bioma = BIOMAS[math.ceil(num / 6)] or BIOMAS[1]
    local mapa = gerarMapa(larg, alt, cfg.piso or 1, cfg.estrada or 2, num < TOTAL_ANDARES)

    local ocupados = { ["2,2"] = true }
    local npcs, inimigos, baus = {}, {}, {}

    -- NPC
   local dadosMercador = NpcsLoja.obterPorAndar(num)
    if dadosMercador then
        local nx, ny = 3, 2
        mapa[ny][nx] = cfg.estrada or 2
        ocupados[nx .. "," .. ny] = true
        table.insert(npcs, {
            nome      = dadosMercador.nome,
            titulo    = dadosMercador.titulo,
            fala      = dadosMercador.fala,
            itens     = dadosMercador.itens,
            ehLoja    = true,
            x         = nx,
            y         = ny
        })
    end
    if NpcsLoja and NpcsLoja.obterPorAndar then
        local dadosMercador = NpcsLoja.obterPorAndar(num)
        if dadosMercador then
            local nx, ny = 3, 2
            mapa[ny][nx] = cfg.estrada or 2
            ocupados[nx .. "," .. ny] = true
            table.insert(npcs, {
                nome      = dadosMercador.nome,
                titulo    = dadosMercador.titulo,
                fala      = dadosMercador.fala,
                itens     = dadosMercador.itens,
                ehLoja    = true,
                x         = nx,
                y         = ny
            })
        end
    end

  -- Inimigos comuns com checagem de retorno seguro
    local listaMobs = cfg.mobs or { "slime" }
    local qtdMobs = cfg.qtd or 3
    for _ = 1, qtdMobs do
        if #listaMobs > 0 then
            local ex, ey = acharPosicaoLivre(mapa, ocupados, 4, 3)
            local idSorteado = listaMobs[math.random(#listaMobs)]
            local novoMob = Bestiario.criar(idSorteado, ex, ey, 0)
            
            -- Só insere se a entidade for válida (evita passar 1 argumento ao table.insert)
            if novoMob then
                table.insert(inimigos, novoMob)
            end
        end
    end

    -- Boss com checagem de retorno seguro
    if cfg.boss then
        local bx, by = acharPosicaoLivre(mapa, ocupados, math.floor(larg / 2), math.floor(alt / 2))
        local chefe = Bestiario.criar(cfg.boss, bx, by, 0)
        if chefe then
            chefe.ehBoss = true
            chefe.ehBossFinal = (num == 36)
            table.insert(inimigos, chefe)
        end
    end

    -- Baú
    local px, py = acharPosicaoLivre(mapa, ocupados, 3, 2)
    local itemBau = nil
    if Itens and Itens.sortearItem then
        itemBau = Itens.sortearItem(num)
    else
        itemBau = { id = "pocao_vida", nome = "Poção de Vida", tipo = "pocao", cura = 20 }
    end
    table.insert(baus, { x = px, y = py, aberto = false, item = itemBau, conteudo = itemBau })

    return {
        nome = cfg.nome,
        spawnX = 2,
        spawnY = 2,
        mapa = mapa,
        npcs = npcs,
        inimigos = inimigos,
        baus = baus,
        tema = bioma.id,
        corTema = bioma.cor or { 1, 1, 1 },
    }
end

Andares.cache = {}

function Andares.criar(arg)
    local lista = {}
    for num = 1, TOTAL_ANDARES do
        lista[num] = gerarAndarIndividual(num)
    end
    Andares.cache = lista
    return lista
end

function Andares.obter(num)
    if not Andares.cache or not Andares.cache[1] then
        Andares.criar()
    end
    return Andares.cache[num or 1] or Andares.cache[1]
end

return Andares