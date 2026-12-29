-- =========================================================================
-- MENU.LUA — Main Menu & Character Creator (Visual Selector + Skills)
-- =========================================================================
local Traits   = require("traits")
local Pericias = require("pericias")
local Sprites  = require("sprites")

local VANTAGENS    = Traits.VANTAGENS
local DESVANTAGENS = Traits.DESVANTAGENS
local PERICIAS     = Pericias.LISTA

local Menu = {}
local tela = "inicio"
local botoes = {}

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

    local fh = love.graphics.getFont():getHeight()
    if b.spriteImg then
        love.graphics.setColor(1, 1, 1, 1)
        local sc = b.spriteScale or 1.8
        local sw = 24 * sc
        love.graphics.draw(b.spriteImg, math.floor(x + (w - sw) / 2), math.floor(y + 4), 0, sc, sc)
        if b.label and b.label ~= "" then
            printSombra(b.label, x + 2, y + h - fh - 4, w - 4, "center", hover and PALETA.ouro or PALETA.pergaminho)
        end
    else
        printSombra(b.label, x + 8, y + math.floor((h - fh) / 2), w - 16, b.align or "left", hover and PALETA.ouro or PALETA.pergaminho)
    end
end

local PRONTOS = {
    {
        nome = "Botazopa", sprite = "guerreiro_1",
        podanza = 3, hazanza = 1, armanza = 4,
        vantagens = { resistencia = true }, desvantagens = {},
        pericias = { luta = true },
        desc = "High vitality, Resistance, and Combat skill."
    },
    {
        nome = "Lilazipa", sprite = "mago_1",
        podanza = 2, hazanza = 5, armanza = 5,
        vantagens = { mago = true, mais_mana = true, mais_vida = true },
        desvantagens = { medroso = true },
        pericias = { magia = true, cura = true },
        desc = "High Mana, arcane spells, and Magic & Healing skills."
    },
    {
        nome = "Vulto", sprite = "ladino_2",
        podanza = 5, hazanza = 1, armanza = 4,
        vantagens = { mais_vida = true, ambi = true },
        desvantagens = {},
        pericias = { arrombamento = true, luta = true },
        desc = "5 Podanza, Ambidexterity, and Lockpicking skill."
    },
    {
        nome = "Brutus Malditus", sprite = "guerreiro_2",
        podanza = 4, hazanza = 1, armanza = 5,
        vantagens = { regeneracao = true },
        desvantagens = { amaldicoado = true },
        pericias = { luta = true, cura = true },
        desc = "Regenerates HP while exploring and masters Combat & Healing."
    }
}

local ficha = {}

function Menu.resetarFicha()
    visualIndex = 1
    ficha = {
        nome = "Hero of the Forge",
        sprite = VISUAIS_HEROI[1].id,
        podanza = 1, hazanza = 1, armanza = 1,
        vantagens = {},
        desvantagens = {},
        pericias = {},
    }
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
    local gastosVant = 0
    for _, v in ipairs(VANTAGENS) do
        if ficha.vantagens[v.id] then gastosVant = gastosVant + v.custo end
    end
    local gastosPeri = 0
    for _, p in ipairs(PERICIAS) do
        if ficha.pericias[p.id] then gastosPeri = gastosPeri + p.custo end
    end
    return 10 + ganhos - gastosAttr - gastosVant - gastosPeri, ganhos
end

local function addBotao(x, y, w, h, label, cor, acao, align, spriteImg, spriteScale)
    table.insert(botoes, {
        x = x, y = y, w = w, h = h, label = label, cor = cor,
        acao = acao, align = align, spriteImg = spriteImg, spriteScale = spriteScale
    })
end

local function selecionarVisual(idx)
    visualIndex = ((idx - 1) % #VISUAIS_HEROI) + 1
    ficha.sprite = VISUAIS_HEROI[visualIndex].id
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
        printSombra("Turn-Based Isometric RPG — 24x24 Edition", px, py + 58, pw, "center", PALETA.cinza)

        local bx = w / 2 - 180
        addBotao(bx, py + 110, 360, 52, "PLAY (Random Hero)", PALETA.btnJogar, function()
            onIniciar(PRONTOS[math.random(1, #PRONTOS)])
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

            local spr = imgs[p.sprite]
            if spr then
                love.graphics.setColor(1, 1, 1, 1)
                love.graphics.draw(spr, px + 362, py + 22, 0, 3, 3)
            end

            printSombra(p.nome, px + 18, py + 16, nil, nil, PALETA.ouro)
            local hp   = 15 + p.armanza * 4 + (p.vantagens.mais_vida and 6 or 0)
            local mana = p.vantagens.mago and (8 + p.hazanza * 3 + (p.vantagens.mais_mana and 4 or 0)) or 0
            printSombra(string.format("Pod: %d  |  Haz: %d  |  Arm: %d", p.podanza, p.hazanza, p.armanza), px + 18, py + 46)
            printSombra(string.format("HP: %d  |  Mana: %d", hp, mana), px + 18, py + 72)
            printSombra(p.desc, px + 18, py + 102, 330, "left", PALETA.cinza)

            addBotao(px + 18, py + 168, 210, 38, "Play as this hero", PALETA.btnJogar, function()
                onIniciar(p)
            end, "center")
        end
        addBotao(w / 2 - 110, h - 68, 220, 44, "Back", PALETA.btnVoltar, function() tela = "inicio" end, "center")

    elseif tela == "criar" then
        local pts, ganhos = calcularPontos()
        printSombra("CHARACTER CREATOR", 28, 12, nil, nil, PALETA.ouro)
        printSombra(string.format("Remaining Points: %d   (Disadvantages: +%d / max +4)", pts, ganhos),
        28, 36, nil, nil, pts >= 0 and PALETA.verdeOk or PALETA.vermelhoErro)

        -- COLUNA ESQUERDA: SPRITES + ATRIBUTOS + RESUMO
        drawPainelRPG(28, 66, 364, 184)
        printSombra("CHOOSE LOOK (Click or A/D):", 40, 74, nil, nil, PALETA.ouro)

        for i, vis in ipairs(VISUAIS_HEROI) do
            local col = (i - 1) % 3
            local row = math.floor((i - 1) / 3)
            local sx = 40 + col * 114
            local sy = 100 + row * 72
            local sel = (i == visualIndex)
            addBotao(sx, sy, 106, 66, vis.titulo,
            sel and PALETA.btnAtivoVant or PALETA.btnNeutro,
            function() selecionarVisual(i) end,
            "center", imgs[vis.id], 1.65)
        end

        printSombra("ATTRIBUTES (1 to 5)", 28, 260, nil, nil, PALETA.ouro)
        local attrs = {
            { k = "podanza", nome = "Podanza (Attack)" },
            { k = "hazanza", nome = "Hazanza (Mana / Escape / Feats)" },
            { k = "armanza", nome = "Armanza (Defense / HP)" },
        }
        for i, a in ipairs(attrs) do
            local ay = 286 + (i - 1) * 40
            printSombra(a.nome .. ": " .. ficha[a.k], 28, ay + 6)
            addBotao(308, ay, 38, 32, "-", PALETA.btnVoltar, function()
                if ficha[a.k] > 1 then ficha[a.k] = ficha[a.k] - 1 end
            end, "center")
            addBotao(354, ay, 38, 32, "+", PALETA.btnJogar, function()
                if ficha[a.k] < 5 and pts > 0 then ficha[a.k] = ficha[a.k] + 1 end
            end, "center")
        end

        local hp = 15 + ficha.armanza * 4 + (ficha.vantagens.mais_vida and 6 or 0)
        local conj = ficha.vantagens.mago == true
        local mana = conj and (8 + ficha.hazanza * 3 + (ficha.vantagens.mais_mana and 4 or 0)) or 0
        local feats = 2 + math.floor((ficha.podanza + ficha.hazanza) / 2)

        drawPainelRPG(28, 414, 364, 178)
        printSombra("CHARACTER SUMMARY", 42, 424, nil, nil, PALETA.ouro)
        printSombra(string.format("HP: %d  |  Mana: %d  |  Feats: %d", hp, mana, feats), 42, 452)
        if conj then
            printSombra("SPELLS ENABLED!", 42, 482, 225, "left", PALETA.magia)
        else
            printSombra("Requires 'Mage' advantage to cast spells.", 42, 482, 225, "left", PALETA.cinza)
        end
        local sprAtivo = imgs[ficha.sprite]
        if sprAtivo then
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.draw(sprAtivo, 290, 466, 0, 3.5, 3.5)
        end

        -- COLUNA CENTRAL: VANTAGENS (topo) + PERÍCIAS (base)
        printSombra("ADVANTAGES", 408, 66, nil, nil, PALETA.verdeOk)
        for i, v in ipairs(VANTAGENS) do
            local vy = 90 + (i - 1) * 38
            local ativo = ficha.vantagens[v.id]
            addBotao(408, vy, 422, 34, string.format("[%s] %s (%dpt) - %s", ativo and "X" or " ", v.nome, v.custo, v.desc),
            ativo and PALETA.btnAtivoVant or PALETA.btnNeutro,
            function()
                if ativo then ficha.vantagens[v.id] = nil
                elseif pts >= v.custo then ficha.vantagens[v.id] = true end
            end)
        end

        printSombra("SKILLS", 408, 444, nil, nil, PALETA.ciano)
        for i, p in ipairs(PERICIAS) do
            local py = 468 + (i - 1) * 38
            local ativo = ficha.pericias[p.id]
            addBotao(408, py, 422, 34, string.format("[%s] %s (%dpt) - %s", ativo and "X" or " ", p.nome, p.custo, p.desc),
            ativo and PALETA.btnAtivoPeri or PALETA.btnNeutro,
            function()
                if ativo then ficha.pericias[p.id] = nil
                elseif pts >= p.custo then ficha.pericias[p.id] = true end
            end)
        end

        -- COLUNA DIREITA: DESVANTAGENS
        printSombra("DISADVANTAGES (+4 pts max)", 846, 66, nil, nil, PALETA.vermelhoErro)
        for i, d in ipairs(DESVANTAGENS) do
            local dy = 90 + (i - 1) * 40
            local ativo = ficha.desvantagens[d.id]
            addBotao(846, dy, 408, 36, string.format("[%s] %s (+%dpt) - %s", ativo and "X" or " ", d.nome, d.ganho, d.desc),
            ativo and PALETA.btnAtivoDesv or PALETA.btnNeutro,
            function()
                if ativo then ficha.desvantagens[d.id] = nil
                elseif ganhos + d.ganho <= 4 then ficha.desvantagens[d.id] = true end
            end)
        end

        addBotao(28, h - 58, 170, 42, "Back", PALETA.btnVoltar, function() tela = "inicio" end, "center")
        addBotao(w - 270, h - 58, 242, 42, "START IN VILLAGE!", PALETA.btnJogar, function()
            if pts >= 0 then onIniciar(ficha) end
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
