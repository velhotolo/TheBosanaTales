-- =========================================================================
-- MENU.LUA — Main Menu & Character Creator (Visual Selector + Skills)
-- =========================================================================
local Traits   = require("traits")
local Pericias = require("pericias")
local Sprites  = require("sprites")
local Classes    = require("dados.classes")
local Progressao = require("dados.progressao")
local ORDEM_CLASSES = { "guerreiro", "especialista", "mago" }

-- Le os bonus gratis de nivel 1 diretamente de dados/progressao.lua ([1])
local function bonusNivel1(classeId)
    local tab = Progressao[classeId or "guerreiro"]
    local g = tab and tab[1]
    if not g then return { pod = 0, han = 0, arm = 0, feats = 0, raw = nil } end
    return {
        pod   = g.pod or 0,
        han   = g.han or g.haz or 0,
        arm   = g.arm or 0,
        feats = g.feats or 0,
        raw   = g,
    }
end

local function copiarTabelaSimples(t)
    local out = {}
    for k, v in pairs(t or {}) do out[k] = v end
    return out
end

local function aplicarBonusNivel1NaFicha(base)
    local cid = base.classeId or "guerreiro"
    local b = bonusNivel1(cid)
    local novo = {}
    for k, v in pairs(base) do
        if type(v) == "table" then novo[k] = copiarTabelaSimples(v) else novo[k] = v end
    end
    novo.podanza = (base.podanza or 1) + b.pod
    novo.hazanza = (base.hazanza or 1) + b.han
    novo.armanza = (base.armanza or 1) + b.arm
    novo.featsBonusNivel = (base.featsBonusNivel or 0) + b.feats
    if b.raw then
        if b.raw.habilidade and b.raw.habilidade.id then
            novo.habilidades = novo.habilidades or {}
            novo.habilidades[b.raw.habilidade.id] = b.raw.habilidade
        end
        if b.raw.pericias then
            novo.bonusPericia = novo.bonusPericia or { cura = 0, combate = 0, magia = 0, lore = 0 }
            for pk, pv in pairs(b.raw.pericias) do
                if pv and pv > 0 then
                    novo.bonusPericia[pk] = (novo.bonusPericia[pk] or 0) + pv
                end
            end
        end
    end
    novo.aplicouNivel1 = true
    return novo
end

local function formatarResumoBonusNivel1(b)
    local partes = {}
    if b.pod > 0 then table.insert(partes, "+" .. b.pod .. " Podanza") end
    if b.han > 0 then table.insert(partes, "+" .. b.han .. " Hazanza") end
    if b.arm > 0 then table.insert(partes, "+" .. b.arm .. " Armanza") end
    if b.feats > 0 then table.insert(partes, "+" .. b.feats .. " Feats") end
    if #partes == 0 then return nil end
    return table.concat(partes, ", ") .. " FREE"
end

local VANTAGENS    = Traits.VANTAGENS
local DESVANTAGENS = Traits.DESVANTAGENS
local PERICIAS     = Pericias.LISTA

local Menu = {}
local tela = "inicio"
local botoes = {}
local animSheets = {}
local previewAnim = nil
local previewId = nil
local iconAnims = {}
local premadeAnims = {}

local function sincronizarPreviewAnim(spriteId)
    if previewId == spriteId and previewAnim then return end
    previewId = spriteId
    local sheet = animSheets and animSheets[spriteId]
    if sheet then
        previewAnim = sheet:new("Idle")
        previewAnim:setDirection("S")
    else
        previewAnim = nil
    end
end

function Menu.setAnimSheets(sheets)
    animSheets = sheets or {}
    iconAnims = {}
    premadeAnims = {}
    previewAnim = nil
    previewId = nil
    for id, sheet in pairs(animSheets) do
        local ic = sheet:new("Idle")
        ic:setDirection("S")
        iconAnims[id] = ic
    end
end

function Menu.update(dt)
    if tela == "criar" and previewAnim then
        previewAnim:update(dt)
    elseif tela == "escolher" then
        for _, anim in pairs(premadeAnims) do
            anim:update(dt)
        end
    end
end

-- 6 visuais livres (o jogador escolhe o sprite e monta a ficha como quiser!)
local VISUAIS_HEROI = {
    { id = "guerreiro_1", titulo = "Look I" },
    { id = "guerreiro_2", titulo = "Look II" },
    { id = "ladino_1",    titulo = "Look III" },
    { id = "ladino_2",    titulo = "Look IV" },
    { id = "mago_1",      titulo = "Look V" },
    { id = "mago_2",      titulo = "Look VI" },
}
local visualIndex = 1

local PALETA = {
    fundo        = { 0.06, 0.05, 0.07 },
    painel       = { 0.14, 0.13, 0.16 },
    ouro         = { 0.92, 0.78, 0.34 },
    pergaminho   = { 0.92, 0.89, 0.80 },
    cinza        = { 0.65, 0.63, 0.60 },
    verdeOk      = { 0.42, 0.82, 0.44 },
    vermelhoErro = { 0.86, 0.32, 0.28 },
    magia        = { 0.72, 0.52, 0.92 },
    ciano        = { 0.45, 0.88, 0.96 },
    btnJogar     = { 0.18, 0.36, 0.22 },
    btnCriar     = { 0.18, 0.28, 0.46 },
    btnEscolher  = { 0.36, 0.20, 0.28 },
    btnVoltar    = { 0.34, 0.16, 0.16 },
    btnNeutro    = { 0.20, 0.19, 0.23 },
    btnAtivoVant = { 0.20, 0.40, 0.24 },
    btnAtivoPeri = { 0.18, 0.34, 0.48 },
    btnAtivoDesv = { 0.46, 0.18, 0.18 },
}

local function printSombra(texto, x, y, limite, alinhamento, cor)
    x, y = math.floor(x), math.floor(y)
    love.graphics.setColor(0, 0, 0, 0.90)
    if limite then
        love.graphics.printf(texto, x + 2, y + 2, limite, alinhamento or "left")
        love.graphics.setColor(cor or PALETA.pergaminho)
        love.graphics.printf(texto, x, y, limite, alinhamento or "left")
    else
        love.graphics.print(texto, x + 2, y + 2)
        love.graphics.setColor(cor or PALETA.pergaminho)
        love.graphics.print(texto, x, y)
    end
end

local function drawPainelRPG(x, y, w, h, corFundo)
    x, y, w, h = math.floor(x), math.floor(y), math.floor(w), math.floor(h)
    love.graphics.setColor(0, 0, 0, 0.68)
    love.graphics.rectangle("fill", x + 4, y + 4, w, h)
    love.graphics.setColor(corFundo or PALETA.painel)
    love.graphics.rectangle("fill", x, y, w, h)
    love.graphics.setColor(0.50, 0.45, 0.36)
    love.graphics.rectangle("fill", x + 2, y + 2, w - 4, 2)
    love.graphics.rectangle("fill", x + 2, y + 2, 2, h - 4)
    love.graphics.setColor(0.05, 0.04, 0.06)
    love.graphics.rectangle("fill", x + 2, y + h - 4, w - 4, 2)
    love.graphics.rectangle("fill", x + w - 4, y + 2, 2, h - 4)
    love.graphics.setColor(0.02, 0.02, 0.03)
    love.graphics.rectangle("line", x, y, w, h)
end

-- O criador de personagem precisa de 1280x720; janelas menores são reduzidas
local function escala()
    local w, h = love.graphics.getDimensions()
    return math.min(1, w / 1280, h / 720)
end

local function drawBotaoRPG(b)
    local mx, my = love.mouse.getPosition()
    mx, my = mx / escala(), my / escala()
    local hover = (mx >= b.x and mx <= b.x + b.w and my >= b.y and my <= b.y + b.h)
    local x, y, w, h = math.floor(b.x), math.floor(b.y), math.floor(b.w), math.floor(b.h)
    local r, g, bl = b.cor[1], b.cor[2], b.cor[3]
    if hover then r, g, bl = math.min(1, r + 0.10), math.min(1, g + 0.10), math.min(1, bl + 0.10) end

    love.graphics.setColor(r, g, bl)
    love.graphics.rectangle("fill", x, y, w, h, 3, 3)
    love.graphics.setColor(hover and PALETA.ouro or { 0.45, 0.42, 0.36 })
    love.graphics.rectangle("line", x, y, w, h, 3, 3)

    local font = love.graphics.getFont()
    local fh = font:getHeight()
    if b.animIcon then
        love.graphics.setColor(1, 1, 1, 1)
        local sc = b.animScale or 0.42
        local cx = math.floor(x + w * 0.5)
        local cy = math.floor(y + h - fh - 7)
        b.animIcon:draw(cx, cy, sc)
        if b.label and b.label ~= "" then
            printSombra(b.label, x + 2, y + h - fh - 4, w - 4, "center", hover and PALETA.ouro or PALETA.pergaminho)
        end
    elseif b.spriteImg then
        love.graphics.setColor(1, 1, 1, 1)
        local sc = b.spriteScale or 1.8
        local sw = 24 * sc
        love.graphics.draw(b.spriteImg, math.floor(x + (w - sw) / 2), math.floor(y + 4), 0, sc, sc)
        if b.label and b.label ~= "" then
            printSombra(b.label, x + 2, y + h - fh - 4, w - 4, "center", hover and PALETA.ouro or PALETA.pergaminho)
        end
    else
        -- Centraliza verticalmente mesmo se o texto quebrar em 2 linhas
        local _, linhas = font:getWrap(b.label or "", w - 16)
        local textoH = math.max(1, #linhas) * fh
        local ty = y + math.max(2, math.floor((h - textoH) / 2))
        printSombra(b.label, x + 8, ty, w - 16, b.align or "left", hover and PALETA.ouro or PALETA.pergaminho)
    end
end

local PRONTOS = {
    {
        nome = "Kadaboom", sprite = "guerreiro_1",
        classeId = "guerreiro",
        podanza = 5, hazanza = 1, armanza = 4,
        vantagens = { resistencia = true }, desvantagens = {},
        desc = "High vitality, Resistance, and Combat skill."
    },
    {
        nome = "Zaribah", sprite = "mago_1",
        classeId = "mago",
        podanza = 1, hazanza = 5, armanza = 3,
        vantagens = { mais_mana = true },
        desvantagens = { medroso = true },
        pericias = { magia = true, cura = true },
        desc = "High Mana, arcane spells, and Magic & Healing skills."
    },
    {
        nome = "Vulto", sprite = "ladino_2",
        classeId = "especialista",
        podanza = 5, hazanza = 1, armanza = 4,
        vantagens = { ambi = true },
        desvantagens = { pele_mole = true },
        pericias = {},
        desc = "5 Podanza, Ambidexterity, and Lockpicking skill."
    },
    {
        nome = "Brutus Malditus", sprite = "guerreiro_2",
        classeId = "guerreiro",
        podanza = 4, hazanza = 1, armanza = 4,
        vantagens = { regeneracao = true },
        desvantagens = { amaldicoado = true },
        pericias = { cura = true },
        desc = "Regenerates HP while exploring and masters Combat & Healing."
    }
}

local ficha = {}

function Menu.resetarFicha()
    visualIndex = 1
    ficha = {
        nome = "Hero of the Forge",
        classeId = "guerreiro",
        sprite = VISUAIS_HEROI[1].id,
        podanza = 1, hazanza = 1, armanza = 1,
        vantagens = { lutador = true },
        desvantagens = {},
        pericias = {},
    }
end

local function selecionarClasse(novoId)
    local antiga = Classes[ficha.classeId]
    if antiga then
        for id in pairs(antiga.vantagensIniciais or {}) do ficha.vantagens[id] = nil end
        for id in pairs(antiga.periciasIniciais or {}) do ficha.pericias[id] = nil end
    end
    ficha.classeId = novoId
    local nova = Classes[novoId]
    if nova then
        for id in pairs(nova.vantagensIniciais or {}) do ficha.vantagens[id] = true end
        for id in pairs(nova.periciasIniciais or {}) do ficha.pericias[id] = true end
    end
end

function Menu.abrir()
    tela = "inicio"
    Menu.resetarFicha()
end

local function calcularPontos()
    local ganhos = 0
    for _, d in ipairs(DESVANTAGENS) do
        if ficha.desvantagens[d.id] then ganhos = ganhos + d.ganho end
    end
    local gastosAttr = (ficha.podanza - 1) + (ficha.hazanza - 1) + (ficha.armanza - 1)
    local cfgClasse = Classes[ficha.classeId or "guerreiro"]
    local gastosVant = 0
    for _, v in ipairs(VANTAGENS) do
        local gratis = cfgClasse.vantagensIniciais and cfgClasse.vantagensIniciais[v.id]
        if ficha.vantagens[v.id] and not gratis then
            gastosVant = gastosVant + v.custo
        end
    end
    local gastosPeri = 0
    for _, p in ipairs(PERICIAS) do
        local gratis = cfgClasse.periciasIniciais and cfgClasse.periciasIniciais[p.id]
        if ficha.pericias[p.id] and not gratis then
            gastosPeri = gastosPeri + p.custo
        end
    end
    return 10 + ganhos - gastosAttr - gastosVant - gastosPeri, ganhos
end

local function addBotao(x, y, w, h, label, cor, acao, align, spriteImg, spriteScale, animIcon, animScale)
    table.insert(botoes, {
        x = x, y = y, w = w, h = h, label = label, cor = cor,
        acao = acao, align = align, spriteImg = spriteImg, spriteScale = spriteScale,
        animIcon = animIcon, animScale = animScale
    })
end

local function selecionarVisual(idx)
    visualIndex = ((idx - 1) % #VISUAIS_HEROI) + 1
    ficha.sprite = VISUAIS_HEROI[visualIndex].id
    sincronizarPreviewAnim(ficha.sprite)
end

function Menu.keypressed(key)
    if key == "escape" and tela ~= "inicio" then tela = "inicio"; return true end
    if tela == "criar" then
        if key == "left" or key == "a" then selecionarVisual(visualIndex - 1); return true
        elseif key == "right" or key == "d" then selecionarVisual(visualIndex + 1); return true end
    end
    return false
end

function Menu.draw(onIniciar, spritesLoaded)
    botoes = {}
    local w, h = love.graphics.getDimensions()
    love.graphics.clear(PALETA.fundo)
    local s = escala()
    love.graphics.push()
    love.graphics.scale(s, s)
    w, h = w / s, h / s
    local imgs = spritesLoaded or Sprites.imagens or {}

    if tela == "inicio" then
        local pw, ph = 540, 440
        local px, py = (w - pw) / 2, (h - ph) / 2 - 10
        drawPainelRPG(px, py, pw, ph)

        printSombra("THE BOSANA TALES", px, py + 28, pw, "center", PALETA.ouro)
        printSombra("Turn-Based Isometric RPG", px, py + 58, pw, "center", PALETA.cinza)

        local bx = w / 2 - 180
        addBotao(bx, py + 110, 360, 52, "PLAY (Random Hero)", PALETA.btnJogar, function()
            onIniciar(aplicarBonusNivel1NaFicha(PRONTOS[math.random(1, #PRONTOS)]))
        end, "center")
        addBotao(bx, py + 176, 360, 52, "CREATE CHARACTER", PALETA.btnCriar, function()
            Menu.resetarFicha(); tela = "criar"
        end, "center")
        addBotao(bx, py + 242, 360, 52, "CHOOSE PREMADE CHAMPION", PALETA.btnEscolher, function()
            tela = "escolher"
        end, "center")
        addBotao(bx, py + 308, 360, 52, "QUIT", PALETA.btnVoltar, function()
            love.event.quit()
        end, "center")
        printSombra("[F9] Load existing Save", px, py + 382, pw, "center", PALETA.cinza)

    elseif tela == "escolher" then
        printSombra("CHOOSE YOUR CHAMPION", 0, 26, w, "center", PALETA.ouro)
        for i, p in ipairs(PRONTOS) do
            local col = (i - 1) % 2
            local row = math.floor((i - 1) / 2)
            local px = w / 2 - 470 + col * 480
            local py = 80 + row * 244
            drawPainelRPG(px, py, 460, 224)

            local pSheet = animSheets and animSheets[p.sprite]
            if pSheet then
                if not premadeAnims[i] then
                    premadeAnims[i] = pSheet:new("Idle")
                    premadeAnims[i]:setDirection("S")
                end
                premadeAnims[i]:drawShadow(px + 398, py + 132, 0.95)
                premadeAnims[i]:draw(px + 398, py + 132, 0.95)
            else
                local spr = imgs[p.sprite]
                if spr then
                    love.graphics.setColor(1, 1, 1, 1)
                    love.graphics.draw(spr, px + 362, py + 22, 0, 3, 3)
                end
            end

            printSombra(p.nome, px + 18, py + 16, nil, nil, PALETA.ouro)
            local bp = bonusNivel1(p.classeId)
            local podP = p.podanza + bp.pod
            local hazP = p.hazanza + bp.han
            local armP = p.armanza + bp.arm
            local hp   = 15 + armP * 4 + (p.vantagens.mais_vida and 12 or 0)
            local isConj = (p.classeId == "mago") or (p.vantagens and p.vantagens.mago)
            local mana = isConj and (8 + hazP * 3 + (p.vantagens and p.vantagens.mais_mana and 8 or 0)) or 0
            local podTxt = bp.pod > 0 and string.format("%d (%d+%d)", podP, p.podanza, bp.pod) or tostring(podP)
            local hazTxt = bp.han > 0 and string.format("%d (%d+%d)", hazP, p.hazanza, bp.han) or tostring(hazP)
            local armTxt = bp.arm > 0 and string.format("%d (%d+%d)", armP, p.armanza, bp.arm) or tostring(armP)
            printSombra(string.format("Pod: %s | Haz: %s | Arm: %s", podTxt, hazTxt, armTxt), px + 18, py + 46)
            printSombra(string.format("HP: %d  |  Mana: %d", hp, mana), px + 18, py + 72)
            printSombra(p.desc, px + 18, py + 102, 330, "left", PALETA.cinza)

            addBotao(px + 18, py + 168, 210, 38, "Play as this hero", PALETA.btnJogar, function()
                onIniciar(aplicarBonusNivel1NaFicha(p))
            end, "center")
        end
        addBotao(w / 2 - 110, h - 68, 220, 44, "Back", PALETA.btnVoltar, function() tela = "inicio" end, "center")

    elseif tela == "criar" then
        local pts, ganhos = calcularPontos()
        printSombra("CHARACTER CREATOR", 28, 12, nil, nil, PALETA.ouro)
        printSombra(string.format("Remaining Points: %d   (Disadvantages: +%d / max +4)", pts, ganhos),
            28, 36, nil, nil, pts >= 0 and PALETA.verdeOk or PALETA.vermelhoErro)

        -- =========================================================
        -- COLUNA ESQUERDA: CLASSES + SPRITES + ATRIBUTOS + RESUMO
        -- =========================================================
        local cfgClasse = Classes[ficha.classeId or "guerreiro"]

        -- 1. Seletor das 3 classes (y = 66)
        for i, cid in ipairs(ORDEM_CLASSES) do
            local c = Classes[cid]
            local bx = 28 + (i - 1) * 124
            local ativo = (ficha.classeId == cid)
            addBotao(bx, 66, 116, 34, c.nome,
                ativo and PALETA.btnAtivoVant or PALETA.btnNeutro,
                function() selecionarClasse(cid) end, "center")
        end

        -- 2. Seletor de Visual (y = 108)
        drawPainelRPG(28, 108, 364, 174)
        printSombra("CHOOSE LOOK (Click or A/D):", 40, 116, nil, nil, PALETA.ouro)
        for i, vis in ipairs(VISUAIS_HEROI) do
            local col = (i - 1) % 3
            local row = math.floor((i - 1) / 3)
            local sx = 40 + col * 114
            local sy = 140 + row * 68
            local sel = (i == visualIndex)
            addBotao(sx, sy, 106, 62, vis.titulo,
                sel and PALETA.btnAtivoVant or PALETA.btnNeutro,
                function() selecionarVisual(i) end,
                "center", imgs[vis.id], 1.55, iconAnims[vis.id], 0.42)
        end

        -- 3. Atributos (y = 290) + Bonus gratis de Nivel 1 de dados/progressao.lua
        local b1 = bonusNivel1(ficha.classeId or "guerreiro")
        local podTotal = ficha.podanza + b1.pod
        local hazTotal = ficha.hazanza + b1.han
        local armTotal = ficha.armanza + b1.arm

        local titAttr = (b1.pod > 0 or b1.han > 0 or b1.arm > 0)
            and "ATTRIBUTES (1-5 + Class FREE)"
            or  "ATTRIBUTES (1 to 5)"
        printSombra(titAttr, 28, 290, nil, nil, PALETA.ouro)
        local attrs = {
            { k = "podanza", b = "pod", nome = "Podanza (Attack)", curto = "Podanza (Atk)" },
            { k = "hazanza", b = "han", nome = "Hazanza (MP/Esc/Ft)", curto = "Hazanza (MP/Esc)" },
            { k = "armanza", b = "arm", nome = "Armanza (Def/HP)", curto = "Armanza (Def/HP)" },
        }
        for i, a in ipairs(attrs) do
            local ay = 314 + (i - 1) * 36
            local extra = b1[a.b] or 0
            local total = ficha[a.k] + extra
            local lblAttr = (extra > 0)
                and string.format("%s: %d (%d +%d FREE)", a.curto, total, ficha[a.k], extra)
                or  (a.nome .. ": " .. total)
            printSombra(lblAttr, 28, ay + 5, nil, nil, extra > 0 and PALETA.verdeOk or PALETA.pergaminho)
            addBotao(308, ay, 38, 30, "-", PALETA.btnVoltar, function()
                if ficha[a.k] > 1 then ficha[a.k] = ficha[a.k] - 1 end
            end, "center")
            addBotao(354, ay, 38, 30, "+", PALETA.btnJogar, function()
                if ficha[a.k] < 5 and pts > 0 then ficha[a.k] = ficha[a.k] + 1 end
            end, "center")
        end

        -- 4. Resumo da Classe (y = 430) — ja reflete os bonus gratis de Nivel 1!
        local hp = 15 + armTotal * 4 + (ficha.vantagens.mais_vida and 12 or 0)
        local conj = (cfgClasse.podeMagia == true) or (ficha.vantagens.mago == true)
        local mana = conj and (8 + hazTotal * 3 + (ficha.vantagens.mais_mana and 8 or 0)) or 0
        local feats = 2 + math.floor((podTotal + hazTotal) / 2) + b1.feats + (ficha.vantagens.mais_feat and 2 or 0)

        drawPainelRPG(28, 430, 364, 170)
        printSombra(string.format("CLASS: %s", cfgClasse.nome), 40, 440, 224, "left", PALETA.ouro)
        printSombra(string.format("HP: %d | MP: %d | Ft: %d", hp, mana, feats), 40, 464, 224, "left", PALETA.pergaminho)

        local descClasse
        if ficha.classeId == "guerreiro" then
            descClasse = "Better initial gear, uses all weapons/armor, +1 attack die."
        elseif ficha.classeId == "especialista" then
            descClasse = "Opens locked chests, light/med gear, improved critic (4,4 Lv10 / 3,3 Lv20)."
        else
            descClasse = "Weak initial gear, but casts powerful arcane spells."
        end
        local txtBonus1 = formatarResumoBonusNivel1(b1)
        if txtBonus1 then
            descClasse = "Free: " .. txtBonus1 .. ". " .. descClasse
        end
        printSombra(descClasse, 40, 492, 224, "left", PALETA.cinza)

        -- Moldura de Preview 3D em animação Idle do Look selecionado
        sincronizarPreviewAnim(ficha.sprite)
        local pvx, pvy, pvw, pvh = 272, 440, 110, 150
        love.graphics.setColor(0.08, 0.07, 0.10, 0.92)
        love.graphics.rectangle("fill", pvx, pvy, pvw, pvh, 4, 4)
        love.graphics.setColor(0.50, 0.45, 0.36, 0.85)
        love.graphics.rectangle("line", pvx, pvy, pvw, pvh, 4, 4)
        printSombra("PREVIEW", pvx, pvy + 4, pvw, "center", PALETA.ouro)
        if previewAnim then
            previewAnim:drawShadow(pvx + pvw * 0.5, pvy + pvh - 22, 1.05)
            previewAnim:draw(pvx + pvw * 0.5, pvy + pvh - 22, 1.05)
        elseif imgs[ficha.sprite] then
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.draw(imgs[ficha.sprite], pvx + 19, pvy + 40, 0, 3, 3)
        end

        -- =========================================================
        -- COLUNA CENTRAL: VANTAGENS (16 itens, espaçamento compacto)
        -- =========================================================
        printSombra("ADVANTAGES", 408, 66, nil, nil, PALETA.verdeOk)
        local vantPasso = 35
        local vantAlt   = 32
        for i, v in ipairs(VANTAGENS) do
            local vy = 88 + (i - 1) * vantPasso
            local daClasse = cfgClasse.vantagensIniciais and cfgClasse.vantagensIniciais[v.id]
            local ativo = ficha.vantagens[v.id] or daClasse
            local tag = daClasse and "CLASS" or (ativo and "X" or " ")
            local custoTxt = daClasse and "FREE" or (v.custo .. "pt")
            addBotao(408, vy, 422, vantAlt,
                string.format("[%s] %s (%s) - %s", tag, v.nome, custoTxt, v.desc),
                ativo and PALETA.btnAtivoVant or PALETA.btnNeutro,
                function()
                    if daClasse then return end -- travado pela classe!
                    if ativo then ficha.vantagens[v.id] = nil
                    elseif pts >= v.custo then ficha.vantagens[v.id] = true end
                end)
        end

        -- =========================================================
        -- COLUNA DIREITA: DESVANTAGENS (topo) + PERÍCIAS (base)
        -- =========================================================
        local colDirX = 846
        local colDirW = 408
        local desvY0    = 88
        local desvPasso = 38
        local desvAlt   = 36

        printSombra("DISADVANTAGES (+4 pts max)", colDirX, 66, nil, nil, PALETA.vermelhoErro)
        for i, d in ipairs(DESVANTAGENS) do
            local dy = desvY0 + (i - 1) * desvPasso
            local ativo = ficha.desvantagens[d.id]
            addBotao(colDirX, dy, colDirW, desvAlt,
                string.format("[%s] %s (+%dpt) - %s", ativo and "X" or " ", d.nome, d.ganho, d.desc),
                ativo and PALETA.btnAtivoDesv or PALETA.btnNeutro,
                function()
                    if ativo then ficha.desvantagens[d.id] = nil
                    elseif ganhos + d.ganho <= 4 then ficha.desvantagens[d.id] = true end
                end)
        end

        -- Perícias posicionadas dinamicamente abaixo das Desvantagens
        local yFimDesv      = desvY0 + (#DESVANTAGENS - 1) * desvPasso + desvAlt
        local ySkillsTitulo = yFimDesv + 16
        local ySkillsLista  = ySkillsTitulo + 22
        local skillPasso    = 35
        local skillAlt      = 32

        printSombra("SKILLS", colDirX, ySkillsTitulo, nil, nil, PALETA.ciano)
        for i, p in ipairs(PERICIAS) do
            local py = ySkillsLista + (i - 1) * skillPasso
            local daClasse = cfgClasse.periciasIniciais and cfgClasse.periciasIniciais[p.id]
            local ativo = ficha.pericias[p.id] or daClasse
            local tag = daClasse and "CLASS" or (ativo and "X" or " ")
            local custoTxt = daClasse and "FREE" or (p.custo .. "pt")
            addBotao(colDirX, py, colDirW, skillAlt,
                string.format("[%s] %s (%s) - %s", tag, p.nome, custoTxt, p.desc),
                ativo and PALETA.btnAtivoPeri or PALETA.btnNeutro,
                function()
                    if daClasse then return end -- travado pela classe!
                    if ativo then ficha.pericias[p.id] = nil
                    elseif pts >= p.custo then ficha.pericias[p.id] = true end
                end)
        end

        addBotao(28, h - 58, 170, 42, "Back", PALETA.btnVoltar, function() tela = "inicio" end, "center")
        addBotao(w - 270, h - 58, 242, 42, "START IN VILLAGE!", PALETA.btnJogar, function()
            if pts >= 0 then onIniciar(aplicarBonusNivel1NaFicha(ficha)) end
        end, "center")
    end

    for _, b in ipairs(botoes) do drawBotaoRPG(b) end
    love.graphics.pop()
    love.graphics.setColor(1, 1, 1, 1)
end

function Menu.mousepressed(mx, my, button)
    if button ~= 1 then return end
    mx, my = mx / escala(), my / escala()
    for _, b in ipairs(botoes) do
        if mx >= b.x and mx <= b.x + b.w and my >= b.y and my <= b.y + b.h then
            b.acao(); return
        end
    end
end

Menu.open  = Menu.abrir
Menu.close = Menu.fechar
return Menu
