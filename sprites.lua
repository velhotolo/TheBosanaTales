-- =========================================================================
-- SPRITES.LUA — 24x24 Pixel Art Generator with Shading, Lighting, and Outline
-- Supports automatic override via 24x24 PNGs in assets/<name>.png!
-- Updated with +12 Dungeon NPCs (2 themed per Act, usable across all dungeons)
-- =========================================================================
local Sprites = { imagens = {} }

-- Lista ordenada dos 12 novos NPCs de dungeon (facilita spawn/sorteio por Ato!)
Sprites.NPCS_DUNGEON = {
    { id = "npc_cartografo",       nome = "Cartografo Perdido",       ato = 1, piso = "chao_pedra" },
    { id = "npc_cavaleiro_ferido", nome = "Cavaleiro Ferido",         ato = 1, piso = "pedra" },
    { id = "npc_contrabandista",   nome = "Contrabandista do Esgoto", ato = 2, piso = "chao_lodo" },
    { id = "npc_alquimista_louco", nome = "Alquimista dos Becos",     ato = 2, piso = "estrada_lodo" },
    { id = "npc_ferreiro_anao",    nome = "Ferreiro Anao da Forja",   ato = 3, piso = "chao_lava" },
    { id = "npc_minerador",        nome = "Minerador Encurralado",    ato = 3, piso = "chao_lava" },
    { id = "npc_eremita_gelo",     nome = "Eremita da Geada",         ato = 4, piso = "chao_cripta" },
    { id = "npc_espirito_sabio",   nome = "Espectro Bibliotecario",   ato = 4, piso = "chao_cripta" },
    { id = "npc_hacker",           nome = "Hacker Clandestina",       ato = 5, piso = "chao_hightech" },
    { id = "npc_engenheiro",       nome = "Tecnico de Manutencao",    ato = 5, piso = "chao_hightech" },
    { id = "npc_oraculo_vazio",    nome = "Oraculo do Vazio",         ato = 6, piso = "chao_abismo" },
    { id = "npc_prisioneiro",      nome = "Prisioneiro Esquecido",    ato = 6, piso = "chao_abismo" },
}

-- -------------------------------------------------------------------------
-- 24x24 CANVAS BUILDER WITH DIRECTIONAL SHADING & AUTOMATIC OUTLINE
-- -------------------------------------------------------------------------
local function novoCanvas(w, h)
    local buf = {}
    for y = 1, h do
        buf[y] = {}
        for x = 1, w do buf[y][x] = false end
    end
    local c = { w = w, h = h, buf = buf }

    function c:px(x, y, col, tag)
        x, y = math.floor(x), math.floor(y)
        if x >= 1 and x <= self.w and y >= 1 and y <= self.h then
            self.buf[y][x] = col and { col[1], col[2], col[3], col[4] or 1, tag = tag } or false
        end
    end

    function c:rect(x, y, rw, rh, col, tag)
        for py = y, y + rh - 1 do
            for px = x, x + rw - 1 do self:px(px, py, col, tag) end
        end
    end

    function c:oval(cx, cy, rx, ry, col, tag)
        for py = math.floor(cy - ry), math.ceil(cy + ry) do
            for px = math.floor(cx - rx), math.ceil(cx + rx) do
                local dx = (px - cx) / math.max(0.5, rx)
                local dy = (py - cy) / math.max(0.5, ry)
                if dx * dx + dy * dy <= 1.0 then self:px(px, py, col, tag) end
            end
        end
    end

    function c:line(x1, y1, x2, y2, col, tag)
        local steps = math.max(1, math.max(math.abs(x2 - x1), math.abs(y2 - y1)))
        for i = 0, steps do
            local t = i / steps
            self:px(math.floor(x1 + (x2 - x1) * t + 0.5), math.floor(y1 + (y2 - y1) * t + 0.5), col, tag)
        end
    end

    -- Aplica luz (topo-esquerda), sombra (base-direita), dithering e contorno 1px
    function c:finalizar(comContorno, corContorno)
        local w, h, b = self.w, self.h, self.buf
        local out = {}
        local oc = corContorno or { 0.05, 0.05, 0.08, 1 }

        local function tem(x, y)
            return x >= 1 and x <= w and y >= 1 and y <= h and b[y][x] ~= false
        end
        local function mesmaCor(p, x, y)
            if not tem(x, y) then return false end
            local q = b[y][x]
            return math.abs(p[1] - q[1]) + math.abs(p[2] - q[2]) + math.abs(p[3] - q[3]) < 0.04
        end

        for y = 1, h do
            out[y] = {}
            for x = 1, w do
                local p = b[y][x]
                if p then
                    if p.tag == "raw" then
                        out[y][x] = { p[1], p[2], p[3], p[4] or 1 }
                    else
                        local f = 1.0
                        if (not mesmaCor(p, x + 1, y)) or (not mesmaCor(p, x, y + 1)) then
                            f = 0.68 -- sombra de borda direita/inferior
                        elseif (not mesmaCor(p, x - 1, y)) or (not mesmaCor(p, x, y - 1)) then
                            f = 1.18 -- luz de borda esquerda/superior
                        elseif (not mesmaCor(p, x + 2, y)) and ((x + y) % 2 == 0) then
                            f = 0.84 -- dithering sutil perto da sombra
                        end
                        out[y][x] = {
                            math.min(1, p[1] * f),
                            math.min(1, p[2] * f),
                            math.min(1, p[3] * f),
                            p[4] or 1
                        }
                    end
                elseif comContorno and (tem(x - 1, y) or tem(x + 1, y) or tem(x, y - 1) or tem(x, y + 1)) then
                    out[y][x] = oc
                else
                    out[y][x] = false
                end
            end
        end

        local data = love.image.newImageData(w, h)
        for y = 1, h do
            for x = 1, w do
                local px = out[y][x]
                if px then
                    data:setPixel(x - 1, y - 1, px[1], px[2], px[3], px[4] or 1)
                else
                    data:setPixel(x - 1, y - 1, 0, 0, 0, 0)
                end
            end
        end
        local img = love.graphics.newImage(data)
        img:setFilter("nearest", "nearest")
        return img
    end

    return c
end

-- -------------------------------------------------------------------------
-- ISOMETRIC TILE GENERATORS (24x12 FLOOR | 24x24 3D WALL)
-- -------------------------------------------------------------------------
local function dentroLosango(x, y)
    -- Centro (12.5, 6.5), semi-eixos 12 e 6
    return math.abs(x - 12.5) / 12 + math.abs(y - 6.5) / 6 <= 1.02
end

local function criarPisoIso(corBase, corDet1, corDet2, padrao)
    local c = novoCanvas(24, 12)
    for y = 1, 12 do
        for x = 1, 24 do
            if dentroLosango(x, y) then
                local col = corBase
                local h = (x * 37 + y * 73) % 19
                if padrao == "esgoto" then
                    -- Esgoto sujo, úmido e escuro (poças marrom-oliva + pedras molhadas)
                    if (x - 12)^2 * 0.25 + (y - 6)^2 <= 10 then
                        col = ((x + y) % 3 == 0) and corDet2 or corDet1
                    elseif h < 4 then
                        col = corDet1
                    elseif h == 11 then
                        col = corDet2
                    end
                elseif padrao == "estrada" then
                    if (x + y * 2) % 5 == 0 then col = corDet1
                    elseif h < 3 then col = corDet2 end
                elseif padrao == "lava" then
                    if (x - 12)^2 * 0.2 + (y - 6)^2 <= 8 then
                        col = ((x + y) % 2 == 0) and corDet2 or corDet1
                    elseif h < 3 then col = corDet1 end
                elseif padrao == "hightech" then
                    if x == 12 or y == 6 then col = corDet2
                    elseif (x + y) % 4 == 0 then col = corDet1 end
                else
                    if h < 4 then col = corDet1
                    elseif h == 12 then col = corDet2 end
                end
                -- Borda sutil do losango para legibilidade da grade
                local borda = math.abs(x - 12.5) / 12 + math.abs(y - 6.5) / 6 > 0.88
                if borda then
                    col = { col[1] * 0.78, col[2] * 0.78, col[3] * 0.78 }
                end
                c:px(x, y, col, "raw")
            end
        end
    end
    return c:finalizar(false)
end

local function criarParedeIso(corTopo, corEsq, corDir, corDetalhe, comEscorrido)
    local c = novoCanvas(24, 24)
    -- Topo do bloco (y = 1..12)
    for y = 1, 12 do
        for x = 1, 24 do
            if dentroLosango(x, y) then
                local h = (x * 17 + y * 31) % 13
                local col = (h < 2 and corDetalhe) or corTopo
                c:px(x, y, col, "raw")
            end
        end
    end
    -- Faces laterais extrudadas (12px de altura)
    for x = 1, 24 do
        -- Encontra a borda inferior do losango do topo na coluna x
        local yBase = math.floor(6.5 + (1 - math.abs(x - 12.5) / 12) * 6)
        if yBase >= 6 and yBase <= 12 then
            for dy = 1, 11 do
                local py = yBase + dy
                if py <= 24 then
                    local ehEsq = (x <= 12)
                    local col = ehEsq and corEsq or corDir
                    -- Linhas de tijolos/argamassa
                    if dy == 4 or dy == 8 or ((x + (dy > 4 and 3 or 0)) % 6 == 0) then
                        col = { col[1] * 0.65, col[2] * 0.65, col[3] * 0.65 }
                    elseif comEscorrido and corDetalhe and ((x * 7) % 11 == 0) and dy <= 7 then
                        col = corDetalhe
                    end
                    c:px(x, py, col, "raw")
                end
            end
        end
    end
    return c:finalizar(false)
end

local function criarEscadaIso()
    local c = novoCanvas(24, 12)
    for y = 1, 12 do
        for x = 1, 24 do
            if dentroLosango(x, y) then
                local col = { 0.14, 0.15, 0.20 }
                if y == 4 or y == 6 or y == 8 then col = { 0.42, 0.48, 0.56 }
                elseif y == 5 or y == 7 or y == 9 then col = { 0.22, 0.25, 0.32 } end
                if math.abs(x - 12.5) / 12 + math.abs(y - 6.5) / 6 > 0.85 then
                    col = { 0.18, 0.72, 0.82 } -- Brilho ciano discreto na moldura
                end
                c:px(x, y, col, "raw")
            end
        end
    end
    return c:finalizar(false)
end

local function criarFonte24()
    local c = novoCanvas(24, 24)
    local pedra   = { 0.60, 0.62, 0.68 }
    local pedraEsc= { 0.36, 0.39, 0.45 }
    local agua    = { 0.20, 0.64, 0.90 }
    local espuma  = { 0.78, 0.95, 1.00 }
    -- Base da bacia
    c:oval(12.5, 17, 10, 5, pedraEsc)
    c:oval(12.5, 15, 9.5, 4.5, pedra)
    c:oval(12.5, 14.5, 7.5, 3.2, agua)
    -- Coluna central & jato de água
    c:rect(11, 7, 3, 8, pedra)
    c:oval(12.5, 7, 3.5, 1.5, pedra)
    c:line(12, 3, 12, 7, espuma, "raw")
    c:line(13, 3, 13, 7, agua, "raw")
    c:line(10, 5, 8, 12, agua, "raw")
    c:line(15, 5, 17, 12, agua, "raw")
    c:px(12, 2, espuma, "raw"); c:px(13, 2, espuma, "raw")
    c:px(8, 13, espuma, "raw"); c:px(17, 13, espuma, "raw")
    c:px(10, 15, espuma, "raw"); c:px(14, 15, espuma, "raw")
    return c:finalizar(true)
end

local function criarBau24(aberto)
    local c = novoCanvas(24, 24)
    local mad  = { 0.54, 0.32, 0.16 }
    local ouro = { 0.94, 0.78, 0.24 }
    local esc  = { 0.10, 0.08, 0.12 }
    if aberto then
        c:rect(5, 7, 14, 5, mad)
        c:rect(6, 11, 12, 4, esc, "raw")
        c:rect(5, 14, 14, 7, mad)
        c:rect(5, 14, 14, 2, ouro)
        c:rect(11, 14, 2, 3, ouro)
    else
        c:rect(5, 10, 14, 11, mad)
        c:rect(5, 10, 14, 2, ouro)
        c:rect(5, 15, 14, 2, ouro)
        c:rect(11, 14, 2, 4, ouro)
        c:rect(6, 10, 2, 11, ouro)
        c:rect(16, 10, 2, 11, ouro)
    end
    return c:finalizar(true)
end

-- -------------------------------------------------------------------------
-- 24x24 ARCHETYPES FOR HEROES, NPCS (VILLAGE + 12 DUNGEON), AND 52 MONSTERS
-- -------------------------------------------------------------------------
local function criarHumanoide(opts)
    local c = novoCanvas(24, 24)
    local pele    = opts.pele    or { 0.88, 0.72, 0.58 }
    local cabelo  = opts.cabelo  or { 0.25, 0.16, 0.10 }
    local roupa   = opts.roupa   or { 0.24, 0.42, 0.72 }
    local detalhe = opts.detalhe or { 0.88, 0.74, 0.26 }
    local capa    = opts.capa
    local arma    = opts.arma
    local olho    = opts.olho    or { 0.06, 0.06, 0.08 }

    -- Mochila / Capa atrás
    if capa then
        c:rect(6, 9, 12, 11, capa)
    end
    if opts.mochila then
        c:rect(4, 10, 3, 7, opts.mochila)
    end

    -- Botas e pernas (ou barra flutuante se for espectro)
    if opts.espectro then
        c:rect(7, 17, 10, 3, roupa)
        c:px(8, 20, roupa); c:px(11, 21, roupa); c:px(13, 20, roupa); c:px(16, 21, roupa)
    else
        c:rect(8, 17, 3, 5, opts.bota or { 0.26, 0.18, 0.12 })
        c:rect(13, 17, 3, 5, opts.bota or { 0.26, 0.18, 0.12 })
    end

    -- Tronco / Armadura / Manto
    if opts.mantoLongo then
        c:rect(7, 10, 10, 11, roupa)
        c:rect(7, 14, 10, 2, detalhe) -- Cinto
    else
        c:rect(7, 10, 10, 8, roupa)
        c:rect(7, 15, 10, 2, detalhe) -- Cinto
        c:rect(11, 15, 2, 2, { 0.96, 0.84, 0.30 })
    end

    -- Avental de couro / faixa de ferimento / suspensório
    if opts.avental then
        c:rect(8, 11, 8, 9, opts.avental)
    end
    if opts.faixaFerida then
        c:line(8, 11, 15, 16, { 0.92, 0.90, 0.86 })
        c:px(11, 13, { 0.78, 0.14, 0.14 }, "raw")
        c:px(12, 14, { 0.78, 0.14, 0.14 }, "raw")
    end
    if opts.golaPele then
        c:rect(7, 9, 10, 2, opts.golaPele)
    end

    -- Braços
    c:rect(5, 11, 2, 5, opts.manga or roupa)
    c:rect(17, 11, 2, 5, opts.manga or roupa)
    c:rect(5, 16, 2, 2, pele)
    c:rect(17, 16, 2, 2, pele)

    -- Cabeça
    c:rect(8, 4, 8, 6, pele)

    -- Chapéu / Elmo / Capuz / Capacete / Cabelo
    if opts.chapeuMago then
        c:rect(6, 4, 12, 2, roupa)
        c:rect(8, 2, 8, 2, roupa)
        c:rect(10, 1, 4, 1, roupa)
        c:rect(7, 4, 10, 1, detalhe)
    elseif opts.chapeuExplorador then
        c:rect(5, 4, 14, 2, opts.chapeuExplorador)
        c:rect(8, 2, 8, 2, opts.chapeuExplorador)
        c:rect(8, 4, 8, 1, detalhe)
    elseif opts.capaceteMinerador then
        c:rect(7, 3, 10, 3, opts.capaceteMinerador)
        c:rect(8, 2, 8, 1, opts.capaceteMinerador)
        c:rect(11, 3, 2, 2, opts.luzCapacete or { 1.0, 0.94, 0.36 }, "raw")
    elseif opts.elmo then
        c:rect(7, 3, 10, 4, opts.elmo)
        c:rect(11, 2, 2, 2, detalhe) -- Penacho/crista
    elseif opts.capuz then
        c:rect(7, 3, 10, 6, roupa)
        c:rect(9, 5, 6, 4, pele)
    else
        c:rect(8, 3, 8, 2, cabelo)
        c:rect(7, 4, 2, 3, cabelo)
        c:rect(15, 4, 2, 3, cabelo)
    end

    -- Olhos / Visor / Óculos / Máscara
    if opts.visor then
        c:rect(9, 6, 6, 2, opts.visor, "raw")
    elseif opts.oculos then
        c:rect(9, 6, 2, 2, opts.oculos, "raw")
        c:rect(13, 6, 2, 2, opts.oculos, "raw")
        c:px(11, 7, { 0.32, 0.34, 0.38 }, "raw")
        c:px(12, 7, { 0.32, 0.34, 0.38 }, "raw")
    else
        c:px(10, 7, olho, "raw")
        c:px(14, 7, olho, "raw")
    end

    if opts.lenco then
        c:rect(9, 8, 6, 2, opts.lenco)
    end

    -- Barba (ex: Velhinho de Preto, Ferreiro Anão, Eremita!)
    if opts.barba then
        c:rect(9, 9, 6, 4, opts.barba)
        c:rect(10, 12, 4, 2, opts.barba)
    end

    -- Chifres / Coroa / Halo
    if opts.coroa then
        c:rect(8, 2, 8, 2, { 0.98, 0.84, 0.25 })
        c:px(9, 1, { 1, 0.92, 0.4 }, "raw"); c:px(12, 1, { 1, 0.92, 0.4 }, "raw"); c:px(15, 1, { 1, 0.92, 0.4 }, "raw")
    elseif opts.chifres then
        c:line(7, 4, 5, 2, opts.chifres); c:line(16, 4, 18, 2, opts.chifres)
    elseif opts.halo then
        c:rect(9, 2, 6, 1, opts.halo, "raw")
    end

    -- Arma ou acessório na mão direita/esquerda
    if arma == "espada" then
        c:line(19, 5, 19, 16, { 0.80, 0.84, 0.90 })
        c:rect(18, 14, 3, 1, detalhe)
        c:rect(3, 11, 3, 6, detalhe) -- Escudo na outra mão
    elseif arma == "espada_apoio" then
        -- Espada cravada no chão como muleta/apoio (Cavaleiro Ferido)
        c:line(19, 12, 19, 22, { 0.78, 0.82, 0.88 })
        c:rect(18, 13, 3, 1, detalhe)
    elseif arma == "adagas" then
        c:line(4, 12, 4, 17, { 0.82, 0.86, 0.92 })
        c:line(19, 12, 19, 17, { 0.82, 0.86, 0.92 })
    elseif arma == "cajado" then
        c:line(19, 4, 19, 21, { 0.56, 0.38, 0.20 })
        c:oval(19, 4, 2, 2, opts.gema or { 0.30, 0.88, 1.0 })
    elseif arma == "martelo" then
        c:line(19, 6, 19, 18, { 0.50, 0.32, 0.18 })
        c:rect(17, 5, 5, 3, { 0.62, 0.66, 0.72 })
    elseif arma == "martelo_brasa" then
        c:line(19, 6, 19, 19, { 0.46, 0.28, 0.16 })
        c:rect(17, 5, 5, 3, { 0.50, 0.52, 0.58 })
        c:px(17, 6, { 1.0, 0.48, 0.12 }, "raw")
        c:px(21, 5, { 1.0, 0.80, 0.24 }, "raw")
    elseif arma == "picareta" then
        c:line(19, 6, 19, 19, { 0.54, 0.34, 0.18 })
        c:line(16, 7, 19, 5, { 0.68, 0.72, 0.78 })
        c:line(19, 5, 22, 7, { 0.68, 0.72, 0.78 })
    elseif arma == "pocao" then
        c:oval(19, 15, 2, 2.5, opts.gema or { 0.25, 0.88, 0.45 })
        c:px(19, 12, { 0.85, 0.85, 0.92 }, "raw")
    elseif arma == "frasco_alquimico" then
        c:oval(19, 16, 2.2, 2.5, opts.gema or { 0.72, 0.28, 0.96 })
        c:px(19, 13, { 0.86, 0.90, 0.96 }, "raw")
        c:px(19, 11, { 0.42, 0.96, 0.68 }, "raw") -- Bolha subindo
        c:px(20, 10, { 0.42, 0.96, 0.68 }, "raw")
    elseif arma == "lanterna" then
        c:rect(19, 13, 3, 5, { 0.30, 0.26, 0.22 })
        c:rect(20, 14, 1, 3, { 1.0, 0.84, 0.28 }, "raw")
        c:px(20, 12, { 0.46, 0.42, 0.34 })
    elseif arma == "mapa" then
        c:rect(18, 12, 4, 6, { 0.92, 0.84, 0.64 })
        c:px(19, 14, { 0.78, 0.22, 0.18 }, "raw") -- X vermelho no mapa!
        c:px(20, 15, { 0.42, 0.32, 0.20 }, "raw")
    elseif arma == "grimorio" then
        c:rect(18, 12, 4, 5, { 0.36, 0.20, 0.56 })
        c:rect(19, 13, 2, 3, { 0.65, 0.94, 1.0 }, "raw") -- Paginas brilhantes
    elseif arma == "holopad" then
        c:rect(18, 13, 4, 4, { 0.18, 0.22, 0.28 })
        c:rect(19, 14, 2, 2, { 0.22, 0.96, 1.0 }, "raw")
        c:px(20, 12, { 0.95, 0.30, 0.85 }, "raw")
    elseif arma == "chave_inglesa" then
        c:line(19, 8, 19, 18, { 0.74, 0.78, 0.84 })
        c:rect(18, 7, 3, 2, { 0.74, 0.78, 0.84 })
        c:px(19, 7, { 0.20, 0.24, 0.30 })
    elseif arma == "orbe" then
        c:oval(19, 11, 2.2, 2.2, opts.gema or { 0.78, 0.32, 1.0 })
        c:px(19, 10, { 1.0, 0.94, 1.0 }, "raw")
    elseif arma == "correntes" then
        local ferro = { 0.52, 0.56, 0.62 }
        c:rect(4, 16, 3, 2, ferro)
        c:rect(17, 16, 3, 2, ferro)
        c:px(4, 19, ferro); c:px(3, 21, ferro)
        c:px(20, 19, ferro); c:px(21, 21, ferro)
    elseif arma == "machado" then
        c:line(19, 6, 19, 19, { 0.50, 0.30, 0.16 })
        c:rect(17, 6, 4, 4, { 0.74, 0.78, 0.84 })
    elseif arma == "luvas" then
        c:oval(5, 16, 2.5, 2.5, { 0.88, 0.16, 0.20 })
        c:oval(19, 16, 2.5, 2.5, { 0.88, 0.16, 0.20 })
    end

    return c:finalizar(true, opts.corContorno)
end

local function criarGosma(corCorpo, corOlho, corBrilho, coroa)
    local c = novoCanvas(24, 24)
    c:oval(12, 16, 8, 5, corCorpo)
    c:oval(12, 13, 6.5, 5, corCorpo)
    c:rect(5, 16, 14, 4, corCorpo)
    c:px(9, 13, corOlho, "raw"); c:px(10, 13, corOlho, "raw")
    c:px(14, 13, corOlho, "raw"); c:px(15, 13, corOlho, "raw")
    c:rect(8, 10, 3, 2, corBrilho, "raw")
    if coroa then
        c:rect(8, 6, 8, 3, { 0.98, 0.82, 0.24 })
        c:px(9, 5, { 1, 0.95, 0.45 }, "raw"); c:px(12, 5, { 1, 0.95, 0.45 }, "raw"); c:px(15, 5, { 1, 0.95, 0.45 }, "raw")
    end
    return c:finalizar(true)
end

local function criarFera(opts)
    local c = novoCanvas(24, 24)
    local corpo = opts.corpo
    local barriga = opts.barriga or { corpo[1]*0.75, corpo[2]*0.75, corpo[3]*0.75 }
    local olho = opts.olho or { 0.98, 0.22, 0.22 }
    -- Corpo horizontal / quadrúpede
    c:oval(12, 14, 7, 4.5, corpo)
    c:oval(12, 15, 5, 2.5, barriga)
    -- Cabeça
    c:oval(6.5, 11, 3.8, 3.2, corpo)
    -- Pernas
    c:rect(7, 17, 2, 4, barriga); c:rect(11, 17, 2, 4, barriga); c:rect(15, 17, 2, 4, barriga)
    -- Cauda
    c:line(18, 13, 22, opts.caudaAlta and 9 or 16, corpo)
    if opts.asas then
        c:oval(13, 8, 6, 3.5, opts.asas)
    end
    if opts.espinhos then
        for sx = 8, 16, 3 do c:px(sx, 9, opts.espinhos, "raw") end
    end
    c:px(5, 10, olho, "raw"); c:px(7, 10, olho, "raw")
    return c:finalizar(true)
end

local function criarAracnideo(corCorpo, corDet, corOlho)
    local c = novoCanvas(24, 24)
    -- 8 patas articuladas
    for i = -1, 1, 2 do
        c:line(12, 13, 12 + i*8, 8,  corDet)
        c:line(12, 14, 12 + i*9, 13, corDet)
        c:line(12, 15, 12 + i*8, 18, corDet)
        c:line(12, 16, 12 + i*6, 21, corDet)
    end
    c:oval(12, 11, 4.5, 4, corCorpo)
    c:oval(12, 16, 5.5, 4.5, corCorpo)
    c:oval(12, 16, 2.5, 2, corDet)
    c:px(10, 9, corOlho, "raw"); c:px(12, 9, corOlho, "raw"); c:px(14, 9, corOlho, "raw")
    return c:finalizar(true)
end

local function criarAlado(corCorpo, corAsa, corOlho, grande)
    local c = novoCanvas(24, 24)
    local r = grande and 1 or 0
    -- Asas abertas
    c:line(11, 11, 3, 6, corAsa); c:line(11, 12, 2, 9, corAsa); c:line(11, 13, 4, 13, corAsa)
    c:line(13, 11, 21, 6, corAsa); c:line(13, 12, 22, 9, corAsa); c:line(13, 13, 20, 13, corAsa)
    c:oval(7, 10, 4, 2.5, corAsa); c:oval(17, 10, 4, 2.5, corAsa)
    -- Corpo central
    c:oval(12, 13, 3.8 + r, 5 + r, corCorpo)
    c:oval(12, 7, 3 + r, 2.8, corCorpo)
    c:px(11, 7, corOlho, "raw"); c:px(13, 7, corOlho, "raw")
    return c:finalizar(true)
end

local function criarMecanico(corMetal, corLuz, tipo)
    local c = novoCanvas(24, 24)
    local esc = { corMetal[1]*0.6, corMetal[2]*0.6, corMetal[3]*0.6 }
    if tipo == "torreta" then
        c:rect(6, 17, 12, 4, esc)
        c:rect(9, 12, 6, 5, corMetal)
        c:oval(12, 9, 5, 4, corMetal)
        c:rect(15, 8, 6, 3, esc)
        c:rect(10, 8, 4, 2, corLuz, "raw")
    elseif tipo == "drone" then
        c:oval(12, 11, 6.5, 5.5, corMetal)
        c:oval(12, 11, 3, 3, esc)
        c:oval(12, 11, 1.5, 1.5, corLuz, "raw")
        c:rect(4, 10, 2, 4, esc); c:rect(18, 10, 2, 4, esc)
        c:line(10, 17, 10, 20, corLuz, "raw"); c:line(14, 17, 14, 20, corLuz, "raw")
    else -- Behemoth / Robô
        c:rect(6, 16, 4, 6, esc); c:rect(14, 16, 4, 6, esc)
        c:rect(5, 7, 14, 10, corMetal)
        c:rect(8, 4, 8, 4, corMetal)
        c:rect(9, 5, 6, 2, corLuz, "raw")
        c:rect(3, 9, 3, 7, esc); c:rect(18, 9, 3, 7, esc)
        c:rect(10, 11, 4, 3, corLuz, "raw")
    end
    return c:finalizar(true)
end

local function criarAbissal(corCorpo, corOlho, tentaculos)
    local c = novoCanvas(24, 24)
    local esc = { corCorpo[1]*0.55, corCorpo[2]*0.55, corCorpo[3]*0.55 }
    if tentaculos then
        for i = 6, 18, 3 do
            c:line(i, 15, i + ((i % 2 == 0) and -2 or 2), 22, esc)
        end
    end
    c:oval(12, 11, 7, 6.5, corCorpo)
    c:oval(12, 11, 4, 3.8, { 0.94, 0.94, 0.96 })
    c:oval(12, 11, 2, 2, corOlho, "raw")
    c:px(11, 10, { 1, 1, 1 }, "raw")
    return c:finalizar(true)
end

-- -------------------------------------------------------------------------
-- REGISTRATION OF ALL SPRITES (TILES + HEROES + NPCS + 12 DUNGEON NPCS + 52 MONSTERS)
-- -------------------------------------------------------------------------
function Sprites.carregar()
    local S = {}

    -- 1. TILES DOS 7 BIOMAS (24x12 PISO | 24x24 PAREDE 3D)
    -- Vila Inicial (Peasantbulil)
    S.chao_vila     = criarPisoIso({ 0.24, 0.48, 0.24 }, { 0.19, 0.40, 0.20 }, { 0.34, 0.58, 0.28 }, "normal")
    S.estrada_vila  = criarPisoIso({ 0.54, 0.46, 0.34 }, { 0.42, 0.35, 0.25 }, { 0.64, 0.56, 0.42 }, "estrada")
    S.parede_vila   = criarParedeIso({ 0.62, 0.44, 0.28 }, { 0.54, 0.52, 0.48 }, { 0.38, 0.36, 0.34 }, { 0.34, 0.22, 0.12 }, false)

    -- Ato I: Ruínas de Pedra
    S.chao_pedra    = criarPisoIso({ 0.36, 0.38, 0.40 }, { 0.28, 0.30, 0.33 }, { 0.26, 0.38, 0.25 }, "normal")
    S.pedra         = criarPisoIso({ 0.44, 0.44, 0.46 }, { 0.34, 0.34, 0.38 }, { 0.52, 0.52, 0.54 }, "estrada")
    S.parede_pedra  = criarParedeIso({ 0.52, 0.54, 0.58 }, { 0.40, 0.42, 0.46 }, { 0.28, 0.30, 0.34 }, { 0.24, 0.36, 0.22 }, true)

    -- Ato II: Esgotos de Lodo — SUJO, ÚMIDO E ESCURO (ZERO verde-limão radioativo!)
    S.chao_lodo     = criarPisoIso({ 0.20, 0.21, 0.17 }, { 0.15, 0.17, 0.10 }, { 0.25, 0.24, 0.14 }, "esgoto")
    S.estrada_lodo  = criarPisoIso({ 0.24, 0.23, 0.19 }, { 0.17, 0.18, 0.12 }, { 0.29, 0.24, 0.16 }, "estrada")
    S.parede_lodo   = criarParedeIso({ 0.24, 0.25, 0.21 }, { 0.18, 0.19, 0.15 }, { 0.12, 0.13, 0.10 }, { 0.19, 0.23, 0.11 }, true)

    -- Ato III: Forja de Lava
    S.chao_lava     = criarPisoIso({ 0.22, 0.16, 0.15 }, { 0.72, 0.24, 0.08 }, { 0.96, 0.62, 0.14 }, "lava")
    S.parede_lava   = criarParedeIso({ 0.34, 0.22, 0.20 }, { 0.25, 0.15, 0.14 }, { 0.16, 0.09, 0.09 }, { 0.85, 0.30, 0.10 }, true)

    -- Ato IV: Cripta Gélida
    S.chao_cripta   = criarPisoIso({ 0.26, 0.34, 0.44 }, { 0.20, 0.28, 0.38 }, { 0.52, 0.68, 0.82 }, "estrada")
    S.parede_cripta = criarParedeIso({ 0.42, 0.54, 0.68 }, { 0.28, 0.38, 0.52 }, { 0.18, 0.26, 0.38 }, { 0.68, 0.84, 0.96 }, true)

    -- Ato V: Setor High-Tech
    S.chao_hightech   = criarPisoIso({ 0.16, 0.20, 0.26 }, { 0.12, 0.15, 0.20 }, { 0.20, 0.62, 0.72 }, "hightech")
    S.parede_hightech = criarParedeIso({ 0.30, 0.35, 0.42 }, { 0.20, 0.24, 0.32 }, { 0.13, 0.16, 0.22 }, { 0.18, 0.78, 0.88 }, true)

    -- Ato VI: Núcleo do Abismo
    S.chao_abismo   = criarPisoIso({ 0.16, 0.10, 0.22 }, { 0.28, 0.12, 0.38 }, { 0.56, 0.22, 0.72 }, "lava")
    S.parede_abismo = criarParedeIso({ 0.28, 0.16, 0.38 }, { 0.20, 0.10, 0.28 }, { 0.12, 0.06, 0.18 }, { 0.68, 0.24, 0.82 }, true)

    -- Estruturas especiais
    S.escada      = criarEscadaIso()
    S.fonte       = criarFonte24()
    S.bau_fechado = criarBau24(false)
    S.bau_aberto  = criarBau24(true)

    -- 2. HERÓIS (6 VISUAIS 24x24 — ZERO RÓTULOS ÉTNICOS)
    S.guerreiro_1 = criarHumanoide({ pele = { 0.92, 0.76, 0.62 }, elmo = { 0.68, 0.72, 0.78 }, roupa = { 0.22, 0.42, 0.76 }, detalhe = { 0.92, 0.78, 0.26 }, capa = { 0.72, 0.18, 0.22 }, arma = "espada" })
    S.guerreiro_2 = criarHumanoide({ pele = { 0.48, 0.30, 0.18 }, elmo = { 0.72, 0.64, 0.36 }, roupa = { 0.68, 0.20, 0.22 }, detalhe = { 0.88, 0.76, 0.30 }, capa = { 0.22, 0.26, 0.36 }, arma = "machado" })
    S.ladino_1    = criarHumanoide({ pele = { 0.90, 0.74, 0.60 }, capuz = true, roupa = { 0.20, 0.44, 0.26 }, detalhe = { 0.64, 0.44, 0.22 }, capa = { 0.14, 0.28, 0.18 }, arma = "adagas" })
    S.ladino_2    = criarHumanoide({ pele = { 0.46, 0.28, 0.18 }, capuz = true, roupa = { 0.24, 0.22, 0.34 }, detalhe = { 0.86, 0.66, 0.22 }, capa = { 0.14, 0.12, 0.20 }, arma = "adagas" })
    S.mago_1      = criarHumanoide({ pele = { 0.92, 0.78, 0.64 }, chapeuMago = true, mantoLongo = true, roupa = { 0.26, 0.32, 0.78 }, detalhe = { 0.95, 0.82, 0.28 }, arma = "cajado", gema = { 0.35, 0.90, 1.0 } })
    S.mago_2      = criarHumanoide({ pele = { 0.48, 0.30, 0.20 }, chapeuMago = true, mantoLongo = true, roupa = { 0.48, 0.18, 0.68 }, detalhe = { 0.96, 0.76, 0.24 }, arma = "cajado", gema = { 1.0, 0.42, 0.20 } })
    S.heroi       = S.guerreiro_1

    -- 3. NPCS DA VILA & MERCADORES (24x24)
    S.velhinho_preto     = criarHumanoide({ pele = { 0.90, 0.76, 0.64 }, capuz = true, mantoLongo = true, roupa = { 0.11, 0.11, 0.14 }, detalhe = { 0.42, 0.42, 0.48 }, barba = { 0.90, 0.90, 0.94 }, arma = "cajado", gema = { 0.78, 0.78, 0.85 } })
    S.mercador_armas     = criarHumanoide({ pele = { 0.86, 0.68, 0.54 }, cabelo = { 0.38, 0.22, 0.12 }, roupa = { 0.46, 0.26, 0.18 }, detalhe = { 0.72, 0.74, 0.78 }, barba = { 0.40, 0.24, 0.14 }, arma = "martelo" })
    S.mercador_armaduras = criarHumanoide({ pele = { 0.58, 0.38, 0.24 }, elmo = { 0.60, 0.64, 0.72 }, roupa = { 0.32, 0.38, 0.52 }, detalhe = { 0.92, 0.78, 0.26 }, arma = "espada" })
    S.mercador_pocoes    = criarHumanoide({ pele = { 0.90, 0.74, 0.62 }, capuz = true, mantoLongo = true, roupa = { 0.18, 0.46, 0.40 }, detalhe = { 0.92, 0.80, 0.30 }, arma = "pocao" })
    S.npc                = S.mercador_pocoes

    -- 3B. +12 NPCS DE DUNGEON (24x24 — 2 POR ATO, USÁVEIS EM QUALQUER SALA!)
    -- Ato I (Ruínas): Cartógrafo Perdido & Cavaleiro Ferido
    S.npc_cartografo = criarHumanoide({
        pele = { 0.90, 0.74, 0.58 },
        chapeuExplorador = { 0.54, 0.36, 0.20 },
        roupa = { 0.66, 0.56, 0.36 },
        detalhe = { 0.38, 0.24, 0.14 },
        mochila = { 0.46, 0.30, 0.16 },
        bota = { 0.32, 0.20, 0.12 },
        arma = "mapa",
    })
    S.npc_cavaleiro_ferido = criarHumanoide({
        pele = { 0.86, 0.70, 0.58 },
        cabelo = { 0.46, 0.32, 0.20 },
        roupa = { 0.58, 0.62, 0.70 },
        detalhe = { 0.76, 0.64, 0.26 },
        capa = { 0.64, 0.16, 0.18 },
        faixaFerida = true,
        arma = "espada_apoio",
    })

    -- Ato II (Esgotos): Contrabandista & Alquimista dos Becos
    S.npc_contrabandista = criarHumanoide({
        pele = { 0.76, 0.58, 0.44 },
        capuz = true,
        lenco = { 0.22, 0.24, 0.18 },
        roupa = { 0.30, 0.32, 0.24 },
        detalhe = { 0.74, 0.58, 0.22 },
        capa = { 0.20, 0.22, 0.16 },
        arma = "lanterna",
    })
    S.npc_alquimista_louco = criarHumanoide({
        pele = { 0.88, 0.76, 0.62 },
        cabelo = { 0.84, 0.84, 0.88 },
        oculos = { 0.38, 0.94, 0.72 },
        mantoLongo = true,
        roupa = { 0.24, 0.38, 0.30 },
        detalhe = { 0.64, 0.46, 0.24 },
        arma = "frasco_alquimico",
        gema = { 0.74, 0.26, 0.96 },
    })

    -- Ato III (Forja): Ferreiro Anão & Minerador Encurralado
    S.npc_ferreiro_anao = criarHumanoide({
        pele = { 0.86, 0.66, 0.52 },
        cabelo = { 0.76, 0.30, 0.12 },
        barba = { 0.78, 0.32, 0.12 },
        roupa = { 0.42, 0.22, 0.16 },
        avental = { 0.30, 0.18, 0.12 },
        detalhe = { 0.82, 0.52, 0.18 },
        arma = "martelo_brasa",
    })
    S.npc_minerador = criarHumanoide({
        pele = { 0.62, 0.44, 0.30 },
        capaceteMinerador = { 0.86, 0.64, 0.18 },
        luzCapacete = { 1.0, 0.96, 0.45 },
        roupa = { 0.52, 0.40, 0.26 },
        detalhe = { 0.32, 0.24, 0.18 },
        arma = "picareta",
    })

    -- Ato IV (Cripta Gélida): Eremita da Geada & Espectro Bibliotecário
    S.npc_eremita_gelo = criarHumanoide({
        pele = { 0.88, 0.78, 0.72 },
        capuz = true,
        mantoLongo = true,
        roupa = { 0.74, 0.82, 0.90 },
        golaPele = { 0.94, 0.96, 0.99 },
        barba = { 0.92, 0.95, 0.98 },
        detalhe = { 0.36, 0.62, 0.84 },
        arma = "cajado",
        gema = { 0.52, 0.92, 1.0 },
    })
    S.npc_espirito_sabio = criarHumanoide({
        pele = { 0.66, 0.88, 0.98, 0.85 },
        capuz = true,
        espectro = true,
        roupa = { 0.32, 0.64, 0.86, 0.82 },
        detalhe = { 0.76, 0.94, 1.0, 0.90 },
        olho = { 1.0, 0.98, 0.72 },
        corContorno = { 0.12, 0.26, 0.42, 0.95 },
        arma = "grimorio",
    })

    -- Ato V (Setor High-Tech): Hacker Clandestina & Técnico de Manutenção
    S.npc_hacker = criarHumanoide({
        pele = { 0.84, 0.68, 0.56 },
        cabelo = { 0.86, 0.22, 0.62 },
        visor = { 0.20, 0.96, 1.0 },
        roupa = { 0.18, 0.22, 0.30 },
        detalhe = { 0.90, 0.26, 0.76 },
        bota = { 0.14, 0.16, 0.22 },
        arma = "holopad",
    })
    S.npc_engenheiro = criarHumanoide({
        pele = { 0.52, 0.34, 0.22 },
        capaceteMinerador = { 0.94, 0.78, 0.16 },
        luzCapacete = { 0.24, 0.92, 0.96 },
        roupa = { 0.22, 0.46, 0.64 },
        detalhe = { 0.92, 0.68, 0.18 },
        bota = { 0.20, 0.22, 0.26 },
        arma = "chave_inglesa",
    })

    -- Ato VI (Núcleo do Abismo): Oráculo do Vazio & Prisioneiro Esquecido
    S.npc_oraculo_vazio = criarHumanoide({
        pele = { 0.72, 0.64, 0.82 },
        capuz = true,
        mantoLongo = true,
        roupa = { 0.24, 0.12, 0.40 },
        detalhe = { 0.94, 0.78, 0.28 },
        halo = { 0.98, 0.86, 0.34 },
        olho = { 1.0, 0.96, 1.0 },
        arma = "orbe",
        gema = { 0.82, 0.32, 1.0 },
    })
    S.npc_prisioneiro = criarHumanoide({
        pele = { 0.82, 0.72, 0.62 },
        cabelo = { 0.36, 0.32, 0.28 },
        barba = { 0.38, 0.34, 0.30 },
        roupa = { 0.56, 0.52, 0.44 },
        detalhe = { 0.36, 0.34, 0.30 },
        bota = { 0.44, 0.36, 0.28 },
        arma = "correntes",
    })

    -- 4. MONSTROS — ATO I (Ruínas de Pedra)
    S.slime             = criarGosma({ 0.28, 0.68, 0.34 }, { 0.08, 0.12, 0.08 }, { 0.74, 0.96, 0.76 }, false)
    S.boss_slime        = criarGosma({ 0.24, 0.72, 0.42 }, { 0.96, 0.20, 0.20 }, { 0.80, 1.00, 0.82 }, true)
    S.goblin            = criarHumanoide({ pele = { 0.42, 0.68, 0.28 }, roupa = { 0.46, 0.28, 0.16 }, detalhe = { 0.66, 0.66, 0.70 }, olho = { 0.95, 0.25, 0.15 }, arma = "adagas" })
    S.boss_goblin       = criarHumanoide({ pele = { 0.34, 0.58, 0.22 }, roupa = { 0.58, 0.18, 0.18 }, coroa = true, detalhe = { 0.92, 0.78, 0.24 }, olho = { 1, 0.8, 0.1 }, arma = "machado" })
    S.rato_lama         = criarFera({ corpo = { 0.42, 0.34, 0.28 }, barriga = { 0.30, 0.24, 0.18 }, olho = { 0.95, 0.22, 0.22 } })
    S.morcego           = criarAlado({ 0.24, 0.20, 0.30 }, { 0.36, 0.28, 0.44 }, { 1.0, 0.30, 0.25 }, false)
    S.harpia            = criarAlado({ 0.78, 0.62, 0.50 }, { 0.64, 0.46, 0.34 }, { 0.98, 0.80, 0.20 }, false)
    S.diabretedechifres = criarHumanoide({ pele = { 0.80, 0.22, 0.22 }, roupa = { 0.28, 0.12, 0.18 }, chifres = { 0.92, 0.84, 0.66 }, olho = { 1, 0.86, 0.2 }, arma = "cajado", gema = { 1, 0.45, 0.1 } })
    -- 4 NOVOS ATO I
    S.kobold_saqueador  = criarHumanoide({ pele = { 0.68, 0.36, 0.20 }, roupa = { 0.32, 0.28, 0.24 }, chifres = { 0.85, 0.78, 0.62 }, olho = { 1, 0.85, 0.2 }, arma = "adagas" })
    S.aranha_musgo      = criarAracnideo({ 0.24, 0.38, 0.22 }, { 0.40, 0.52, 0.26 }, { 0.98, 0.25, 0.20 })
    S.besouro_couraca   = criarFera({ corpo = { 0.22, 0.32, 0.48 }, barriga = { 0.14, 0.20, 0.32 }, espinhos = { 0.86, 0.74, 0.32 }, olho = { 1, 0.65, 0.15 } })
    S.bandido_ruinas    = criarHumanoide({ pele = { 0.86, 0.70, 0.56 }, capuz = true, roupa = { 0.38, 0.22, 0.16 }, detalhe = { 0.72, 0.72, 0.76 }, arma = "espada" })

    -- 5. MONSTROS — ATO II (Esgotos de Lodo — tons sujos e sombrios)
    S.zumbi             = criarHumanoide({ pele = { 0.44, 0.52, 0.38 }, roupa = { 0.26, 0.24, 0.20 }, detalhe = { 0.34, 0.22, 0.18 }, olho = { 0.85, 0.85, 0.30 } })
    S.sapo_lodo         = criarGosma({ 0.32, 0.40, 0.22 }, { 0.95, 0.72, 0.18 }, { 0.48, 0.54, 0.30 }, false)
    S.sahagin           = criarHumanoide({ pele = { 0.22, 0.46, 0.44 }, roupa = { 0.26, 0.32, 0.24 }, chifres = { 0.32, 0.62, 0.54 }, olho = { 1, 0.8, 0.2 }, arma = "machado" })
    S.boss_bolor        = criarGosma({ 0.36, 0.38, 0.24 }, { 0.95, 0.35, 0.20 }, { 0.56, 0.54, 0.34 }, true)
    S.boss_banha        = criarHumanoide({ pele = { 0.64, 0.58, 0.42 }, roupa = { 0.28, 0.26, 0.18 }, coroa = true, detalhe = { 0.52, 0.48, 0.26 }, olho = { 0.95, 0.25, 0.18 }, arma = "martelo" })
    -- 4 NOVOS ATO II
    S.sanguessuga_gigante = criarGosma({ 0.36, 0.14, 0.20 }, { 0.95, 0.75, 0.30 }, { 0.55, 0.24, 0.30 }, false)
    S.verme_esgoto        = criarFera({ corpo = { 0.44, 0.34, 0.26 }, barriga = { 0.32, 0.24, 0.18 }, espinhos = { 0.68, 0.62, 0.44 }, olho = { 0.90, 0.85, 0.40 } })
    S.cogumelo_toxico     = criarHumanoide({ pele = { 0.76, 0.72, 0.58 }, chapeuMago = true, roupa = { 0.46, 0.24, 0.38 }, detalhe = { 0.78, 0.74, 0.42 }, olho = { 0.20, 0.12, 0.18 } })
    S.crocodilo_lodo      = criarFera({ corpo = { 0.26, 0.34, 0.20 }, barriga = { 0.42, 0.40, 0.28 }, espinhos = { 0.18, 0.24, 0.14 }, olho = { 0.98, 0.78, 0.16 } })

    -- 6. MONSTROS — ATO III (Forja de Lava)
    S.elemental_lava   = criarGosma({ 0.86, 0.28, 0.10 }, { 1.0, 0.92, 0.32 }, { 1.0, 0.62, 0.16 }, false)
    S.golem_ferro      = criarMecanico({ 0.46, 0.44, 0.48 }, { 0.98, 0.48, 0.14 }, "behemoth")
    S.armadura_viva    = criarHumanoide({ pele = { 0.18, 0.12, 0.14 }, elmo = { 0.66, 0.68, 0.74 }, roupa = { 0.50, 0.52, 0.58 }, detalhe = { 0.96, 0.42, 0.14 }, olho = { 1, 0.5, 0.1 }, arma = "espada" })
    S.boss_quimera     = criarFera({ corpo = { 0.72, 0.22, 0.14 }, barriga = { 0.46, 0.16, 0.12 }, asas = { 0.88, 0.44, 0.14 }, espinhos = { 1, 0.84, 0.25 }, caudaAlta = true })
    S.boss_wyvern      = criarAlado({ 0.78, 0.20, 0.14 }, { 0.96, 0.46, 0.14 }, { 1, 0.92, 0.30 }, true)
    -- 3 NOVOS ATO III
    S.salamandra_ignea = criarFera({ corpo = { 0.88, 0.34, 0.12 }, barriga = { 0.98, 0.76, 0.24 }, espinhos = { 1, 0.88, 0.34 }, olho = { 1, 0.95, 0.5 } })
    S.cao_infernal     = criarFera({ corpo = { 0.26, 0.14, 0.14 }, barriga = { 0.76, 0.22, 0.12 }, espinhos = { 0.98, 0.44, 0.14 }, olho = { 1, 0.75, 0.15 }, caudaAlta = true })
    S.diabo_cinzas     = criarHumanoide({ pele = { 0.38, 0.34, 0.36 }, roupa = { 0.58, 0.18, 0.12 }, chifres = { 0.98, 0.48, 0.14 }, olho = { 1, 0.68, 0.18 }, arma = "machado" })

    -- 7. MONSTROS — ATO IV (Cripta Gélida)
    S.esqueleto        = criarHumanoide({ pele = { 0.90, 0.90, 0.86 }, roupa = { 0.32, 0.36, 0.44 }, detalhe = { 0.76, 0.78, 0.82 }, olho = { 0.25, 0.80, 1.0 }, arma = "espada" })
    S.fantasma         = criarHumanoide({ pele = { 0.74, 0.92, 0.98 }, capuz = true, mantoLongo = true, roupa = { 0.44, 0.72, 0.88 }, detalhe = { 0.82, 0.96, 1.0 }, olho = { 0.10, 0.20, 0.35 } })
    S.mumia            = criarHumanoide({ pele = { 0.82, 0.78, 0.64 }, mantoLongo = true, roupa = { 0.76, 0.72, 0.58 }, detalhe = { 0.54, 0.48, 0.36 }, olho = { 0.35, 0.90, 0.85 } })
    S.gargula          = criarAlado({ 0.48, 0.52, 0.60 }, { 0.36, 0.40, 0.48 }, { 0.40, 0.88, 1.0 }, false)
    S.boss_manticora   = criarFera({ corpo = { 0.44, 0.66, 0.84 }, barriga = { 0.28, 0.44, 0.64 }, asas = { 0.66, 0.86, 0.98 }, espinhos = { 0.88, 0.96, 1.0 }, caudaAlta = true, olho = { 0.1, 0.9, 1 } })
    S.boss_gigante     = criarHumanoide({ pele = { 0.56, 0.76, 0.92 }, roupa = { 0.24, 0.36, 0.54 }, coroa = true, barba = { 0.86, 0.94, 1.0 }, detalhe = { 0.76, 0.90, 1.0 }, arma = "martelo" })
    -- 3 NOVOS ATO IV
    S.vampiro_menor    = criarHumanoide({ pele = { 0.86, 0.82, 0.84 }, cabelo = { 0.12, 0.10, 0.14 }, roupa = { 0.18, 0.14, 0.22 }, capa = { 0.66, 0.12, 0.18 }, detalhe = { 0.86, 0.74, 0.30 }, olho = { 0.98, 0.18, 0.22 } })
    S.banshee_gelida   = criarHumanoide({ pele = { 0.80, 0.92, 0.98 }, cabelo = { 0.64, 0.86, 0.98 }, mantoLongo = true, roupa = { 0.30, 0.54, 0.76 }, detalhe = { 0.86, 0.96, 1.0 }, olho = { 0.20, 0.95, 1.0 } })
    S.cavaleiro_morte  = criarHumanoide({ pele = { 0.20, 0.24, 0.30 }, elmo = { 0.22, 0.26, 0.34 }, roupa = { 0.16, 0.18, 0.26 }, capa = { 0.26, 0.44, 0.68 }, detalhe = { 0.42, 0.86, 0.98 }, olho = { 0.35, 0.92, 1.0 }, arma = "espada" })

    -- 8. MONSTROS — ATO V (Setor High-Tech)
    S.robo_neon        = criarMecanico({ 0.32, 0.38, 0.46 }, { 0.20, 0.92, 0.96 }, "drone")
    S.ciborgue         = criarHumanoide({ pele = { 0.74, 0.72, 0.74 }, elmo = { 0.36, 0.42, 0.50 }, roupa = { 0.24, 0.30, 0.38 }, detalhe = { 0.20, 0.90, 0.95 }, olho = { 1, 0.2, 0.25 }, arma = "espada" })
    S.torreta          = criarMecanico({ 0.38, 0.42, 0.48 }, { 0.98, 0.30, 0.24 }, "torreta")
    S.boss_behemoth    = criarMecanico({ 0.42, 0.46, 0.56 }, { 0.25, 0.95, 1.00 }, "behemoth")
    S.benzac           = criarHumanoide({ pele = { 0.90, 0.74, 0.60 }, cabelo = { 0.86, 0.86, 0.90 }, mantoLongo = true, roupa = { 0.88, 0.90, 0.94 }, detalhe = { 0.25, 0.84, 0.92 }, arma = "luvas" })
    -- 3 NOVOS ATO V
    S.sentinela_laser  = criarMecanico({ 0.28, 0.32, 0.40 }, { 1.00, 0.22, 0.36 }, "drone")
    S.mutante_quimico  = criarHumanoide({ pele = { 0.48, 0.62, 0.34 }, roupa = { 0.30, 0.26, 0.38 }, detalhe = { 0.76, 0.42, 0.92 }, olho = { 1, 0.9, 0.2 }, arma = "martelo" })
    S.drone_medico     = criarMecanico({ 0.84, 0.88, 0.92 }, { 0.22, 0.90, 0.46 }, "drone")

    -- 9. MONSTROS — ATO VI (Núcleo do Abismo)
    S.abismal           = criarHumanoide({ pele = { 0.26, 0.14, 0.36 }, elmo = { 0.36, 0.18, 0.52 }, roupa = { 0.18, 0.10, 0.28 }, detalhe = { 0.80, 0.32, 0.96 }, olho = { 1, 0.35, 0.95 }, arma = "machado" })
    S.devorador         = criarAbissal({ 0.44, 0.14, 0.56 }, { 0.98, 0.22, 0.36 }, true)
    S.boss_hidra        = criarAlado({ 0.48, 0.16, 0.62 }, { 0.72, 0.24, 0.84 }, { 1, 0.82, 0.24 }, true)
    S.boss_final_benzac = criarHumanoide({ pele = { 0.86, 0.72, 0.64 }, coroa = true, capa = { 0.52, 0.12, 0.68 }, roupa = { 0.22, 0.10, 0.30 }, detalhe = { 0.98, 0.82, 0.28 }, olho = { 1, 0.22, 0.45 }, arma = "luvas" })
    -- 3 NOVOS ATO VI
    S.olho_vazio        = criarAbissal({ 0.22, 0.12, 0.34 }, { 0.32, 0.92, 1.00 }, true)
    S.arauto_caos       = criarHumanoide({ pele = { 0.34, 0.16, 0.44 }, chapeuMago = true, mantoLongo = true, roupa = { 0.38, 0.12, 0.48 }, detalhe = { 0.98, 0.42, 0.18 }, olho = { 1, 0.78, 0.2 }, arma = "cajado", gema = { 1, 0.22, 0.62 } })
    S.titan_sombrio     = criarMecanico({ 0.20, 0.14, 0.28 }, { 0.86, 0.26, 0.96 }, "behemoth")

    -- Overrides any sprite if a custom 24x24 PNG exists in assets/<name>.png
    for nome, _ in pairs(S) do
        local png = "assets/" .. nome .. ".png"
        if love.filesystem.getInfo(png) then
            local img = love.graphics.newImage(png)
            local sw, sh = img:getDimensions()
            if sw > 48 or sh > 48 then
                img:setFilter("linear", "linear")
            else
                img:setFilter("nearest", "nearest")
            end
            S[nome] = img
        end
    end

    Sprites.imagens = S
    return S
end

return Sprites
