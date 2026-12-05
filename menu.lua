-- =========================================================================
-- MENU.LUA — Telas Iniciais e Criação de Personagens com Seletor 16x16
-- =========================================================================
local Entidade     = require("entidade")
local Traits       = require("traits")
local Sprites      = require("sprites")

local VANTAGENS    = Traits.VANTAGENS
local DESVANTAGENS = Traits.DESVANTAGENS

local Menu = {}

local tela = "inicio"
local botoes = {}

-- -------------------------------------------------------------------------
-- 6 OPÇÕES DE VISUAL & CLASSE
-- -------------------------------------------------------------------------
local VISUAIS_HEROI = {
    { id = "guerreiro_caucasiano", nome = "Homem de Armas",  classe = "Guerreiro branco" },
    { id = "guerreiro_negro",      nome = "Homem de Armas", classe = "Guerreiro negro" },
    { id = "ladino_caucasiano",    nome = "Especialista",     classe = "Ladino branco" },
    { id = "ladino_negro",         nome = "Especialista",    classe = "Ladino negro" },
    { id = "mago_caucasiano",      nome = "Magista",       classe = "Mago branco" },
    { id = "mago_preto",           nome = "Magista",      classe = "Mago negro" }
}
local visualIndex = 1

local PALETA = {
    fundo        = { 0.06, 0.05, 0.07 },
    painel       = { 0.14, 0.13, 0.15 },
    ouro         = { 0.90, 0.76, 0.34 },
    pergaminho   = { 0.92, 0.88, 0.78 },
    cinza        = { 0.65, 0.62, 0.58 },
    verdeOk      = { 0.45, 0.80, 0.42 },
    vermelhoErro = { 0.85, 0.32, 0.28 },
    magia        = { 0.72, 0.52, 0.90 },

    btnJogar     = { 0.18, 0.34, 0.20 },
    btnCriar     = { 0.18, 0.26, 0.42 },
    btnEscolher  = { 0.36, 0.18, 0.24 },
    btnVoltar    = { 0.34, 0.16, 0.16 },
    btnNeutro    = { 0.20, 0.19, 0.22 },
    btnAtivoVant = { 0.20, 0.38, 0.22 },
    btnAtivoDesv = { 0.44, 0.18, 0.18 },
}

local function printSombra(texto, x, y, limite, alinhamento, cor)
    x, y = math.floor(x), math.floor(y)
    love.graphics.setColor(0, 0, 0, 0.92)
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
    love.graphics.setLineStyle("rough")

    love.graphics.setColor(0, 0, 0, 0.70)
    love.graphics.rectangle("fill", x + 5, y + 5, w, h)

    love.graphics.setColor(corFundo or PALETA.painel)
    love.graphics.rectangle("fill", x, y, w, h)

    love.graphics.setColor(0.50, 0.45, 0.36)
    love.graphics.rectangle("fill", x + 2, y + 2, w - 4, 3)
    love.graphics.rectangle("fill", x + 2, y + 2, 3, h - 4)

    love.graphics.setColor(0.05, 0.04, 0.06)
    love.graphics.rectangle("fill", x + 2, y + h - 5, w - 4, 3)
    love.graphics.rectangle("fill", x + w - 5, y + 2, 3, h - 4)

    love.graphics.setColor(0.02, 0.02, 0.03)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", x, y, w, h)
    love.graphics.setLineWidth(1)

    local cantos = {
        { x + 7, y + 7 }, { x + w - 11, y + 7 },
        { x + 7, y + h - 11 }, { x + w - 11, y + h - 11 }
    }
    for _, c in ipairs(cantos) do
        love.graphics.setColor(0.04, 0.04, 0.06)
        love.graphics.rectangle("fill", c[1], c[2], 4, 4)
        love.graphics.setColor(0.78, 0.66, 0.36)
        love.graphics.rectangle("fill", c[1], c[2], 2, 2)
    end
end

local function drawBotaoRPG(b)
    local mx, my = love.mouse.getPosition()
    local hover = (mx >= b.x and mx <= b.x + b.w and my >= b.y and my <= b.y + b.h)
    local apertado = hover and love.mouse.isDown(1)

    local x, y, w, h = math.floor(b.x), math.floor(b.y), math.floor(b.w), math.floor(b.h)
    local r, g, bl = b.cor[1], b.cor[2], b.cor[3]
    if hover then
        r, g, bl = math.min(1, r + 0.10), math.min(1, g + 0.10), math.min(1, bl + 0.10)
    end

    love.graphics.setColor(r, g, bl)
    love.graphics.rectangle("fill", x, y, w, h)

    local luz    = apertado and { 0.06, 0.05, 0.08 } or (hover and PALETA.ouro or { 0.62, 0.56, 0.46 })
    local sombra = apertado and { 0.55, 0.50, 0.42 } or { 0.05, 0.04, 0.06 }

    love.graphics.setColor(luz)
    love.graphics.rectangle("fill", x + 2, y + 2, w - 4, 3)
    love.graphics.rectangle("fill", x + 2, y + 2, 3, h - 4)

    love.graphics.setColor(sombra)
    love.graphics.rectangle("fill", x + 2, y + h - 5, w - 4, 3)
    love.graphics.rectangle("fill", x + w - 5, y + 2, 3, h - 4)

    love.graphics.setColor(0.02, 0.02, 0.03)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", x, y, w, h)
    love.graphics.setLineWidth(1)

    local off = apertado and 2 or 0
    local corTexto = hover and PALETA.ouro or PALETA.pergaminho
    printSombra(b.label, x + 10 + off, y + (h - 14) / 2 + off, w - 20, b.align or "left", corTexto)
end

-- Campeões pré-definidos com visuais e sprites correspondentes
local PRONTOS = {
    {
        nome = "Botazopa", classe = "Guerreiro", sprite = "guerreiro_caucasiano",
        podanza = 3, hazanza = 1, armanza = 4,
        vantagens = { resistencia = true },
        desvantagens = {},
        desc = "Um poderoso bastião de defesa: 30 HP e reduz 2 de todo dano."
    },
    {
        nome = "Lilazipa", classe = "Mago", sprite = "mago_caucasiano",
        podanza = 2, hazanza = 5, armanza = 3,
        vantagens = { mago = true, mais_mana = true, mais_vida = true },
        desvantagens = { medroso = true },
        desc = "18 de Mana e magias, mas Medroso (-1d6 no ataque franco)."
    },
    {
        nome = "Vulto", classe = "Ladino", sprite = "ladino_negro",
        podanza = 5, hazanza = 3, armanza = 4,
        vantagens = { mais_vida = true, mais_mana = true },
        desvantagens = { pele_mole = true },
        desc = "5 de Podanza e 5 Feats! Bate forte, mas tem Pele Mole."
    },
    {
        nome = "Brutus Malditus", classe = "Guerreiro", sprite = "guerreiro_negro",
        podanza = 4, hazanza = 1, armanza = 5,
        vantagens = { regeneracao = true },
        desvantagens = { amaldicoado = true },
        desc = "Regenera HP sozinho, mas 1 dado sempre cai 1."
    }
}

local ficha = {}

function Menu.resetarFicha()
    visualIndex = 1
    ficha = {
        nome = "Herói da Forja",
        sprite = VISUAIS_HEROI[1].id,
        classe = VISUAIS_HEROI[1].classe,
        podanza = 1, hazanza = 1, armanza = 1,
        vantagens = {},
        desvantagens = {}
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
    local disponiveis = 10 + ganhos - gastosAttr - gastosVant
    return disponiveis, ganhos
end

local function addBotao(x, y, w, h, label, cor, acao, align)
    table.insert(botoes, { x = x, y = y, w = w, h = h, label = label, cor = cor, acao = acao, align = align })
end

local function ajustarVisual(delta)
    visualIndex = visualIndex + delta
    if visualIndex < 1 then visualIndex = #VISUAIS_HEROI end
    if visualIndex > #VISUAIS_HEROI then visualIndex = 1 end
    ficha.sprite = VISUAIS_HEROI[visualIndex].id
    ficha.classe = VISUAIS_HEROI[visualIndex].classe
end

function Menu.keypressed(key)
    if tela == "criar" then
        if key == "left" or key == "a" then
            ajustarVisual(-1)
            return true
        elseif key == "right" or key == "d" then
            ajustarVisual(1)
            return true
        end
    end
    return false
end

function Menu.draw(onIniciar)
    botoes = {}
    local w, h = love.graphics.getDimensions()
    love.graphics.clear(PALETA.fundo)

    if tela == "inicio" then
        local pw, ph = 480, 410
        local px, py = (w - pw) / 2, (h - ph) / 2 - 20
        drawPainelRPG(px, py, pw, ph)

        printSombra("THE BOSANA TALES - AN ISO RPG", px, py + 62, pw, "center", PALETA.cinza)

        local bx = w / 2 - 160
        addBotao(bx, py + 125, 320, 52, "JOGAR (Aleatório)", PALETA.btnJogar, function()
            onIniciar(PRONTOS[math.random(1, #PRONTOS)])
        end, "center")
        addBotao(bx, py + 195, 320, 52, "CRIAR PERSONAGEM", PALETA.btnCriar, function()
            Menu.resetarFicha()
            tela = "criar"
        end, "center")
        addBotao(bx, py + 265, 320, 52, "ESCOLHER PERSONAGEM", PALETA.btnEscolher, function()
            tela = "escolher"
        end, "center")
        addBotao(bx, py + 335, 320, 52, "SAIR", PALETA.ouro, function()
            love.event.quit()
        end, "center")

    elseif tela == "escolher" then
        printSombra("ESCOLHA SEU CAMPEÃO", 0, 36, w, "center", PALETA.ouro)

        for i, p in ipairs(PRONTOS) do
            local col = (i - 1) % 2
            local row = math.floor((i - 1) / 2)
            local px = w / 2 - 430 + col * 440
            local py = 95 + row * 225

            drawPainelRPG(px, py, 420, 200)
            printSombra(p.nome .. " (" .. (p.classe or "Aventureiro") .. ")", px + 20, py + 18, nil, nil, PALETA.ouro)

            local hp   = p.armanza * 5 + (p.vantagens.mais_vida and 5 or 0)
            local mana = p.hazanza * 3 + (p.vantagens.mais_mana and 3 or 0)
            printSombra(string.format("Pod: %d  |  Haz: %d  |  Arm: %d", p.podanza, p.hazanza, p.armanza), px + 20, py + 48)
            printSombra(string.format("HP: %d  |  Mana: %d  |  Feats: %d", hp, mana, p.podanza), px + 20, py + 72)
            printSombra(p.desc, px + 20, py + 102, 380, "left", PALETA.cinza)

            addBotao(px + 20, py + 148, 190, 36, "Jogar com este", PALETA.btnJogar, function()
                onIniciar(p)
            end, "center")
        end

        addBotao(w / 2 - 100, h - 80, 200, 42, "Voltar", PALETA.btnVoltar, function()
            tela = "inicio"
        end, "center")

    elseif tela == "criar" then
        local pts, ganhos = calcularPontos()

        printSombra("CRIADOR DE PERSONAGEM", 40, 18, nil, nil, PALETA.ouro)
        printSombra(
            string.format("Pontos Restantes: %d   (Desvantagens: +%d / máx +4)", pts, ganhos),
            40, 44, nil, nil, pts >= 0 and PALETA.verdeOk or PALETA.vermelhoErro
        )

        -- SELETOR DE APARÊNCIA E CLASSE
        local opcVisual = VISUAIS_HEROI[visualIndex]
        drawPainelRPG(40, 72, 350, 110)
        printSombra("APARÊNCIA (< / > ou Teclado):", 54, 80, nil, nil, PALETA.ouro)
        printSombra(opcVisual.nome .. " [" .. opcVisual.classe .. "]", 54, 102, 320, "left", PALETA.pergaminho)

        -- Renderização da Prévia 16x16
        local mat = Sprites.matrizes and Sprites.matrizes[opcVisual.id]
        if mat then
            local escalaPrevia = 3
            local oxPrevia = 260
            local oyPrevia = 82
            for y = 1, #mat do
                local linha = mat[y]
                for x = 1, #linha do
                    local char = linha:sub(x, x)
                    local cor = Sprites.paleta[char]
                    if cor then
                        love.graphics.setColor(cor[1], cor[2], cor[3], cor[4] or 1.0)
                        love.graphics.rectangle("fill", oxPrevia + (x - 1) * escalaPrevia, oyPrevia + (y - 1) * escalaPrevia, escalaPrevia, escalaPrevia)
                    end
                end
            end
        end

        addBotao(54, 136, 40, 32, "<", PALETA.btnNeutro, function() ajustarVisual(-1) end, "center")
        addBotao(102, 136, 40, 32, ">", PALETA.btnNeutro, function() ajustarVisual(1) end, "center")

        -- Coluna 1: Atributos
        printSombra("ATRIBUTOS (1 a 5)", 40, 194, nil, nil, PALETA.ouro)

        local attrs = {
            { k = "podanza", nome = "Podanza (Ataque / Feats)" },
            { k = "hazanza", nome = "Hazanza (Mana)" },
            { k = "armanza", nome = "Armanza (Defesa / HP)" },
        }
        for i, a in ipairs(attrs) do
            local ay = 222 + (i - 1) * 44
            printSombra(a.nome .. ": " .. ficha[a.k], 40, ay + 6)
            addBotao(310, ay, 34, 30, "-", PALETA.btnVoltar, function()
                if ficha[a.k] > 1 then ficha[a.k] = ficha[a.k] - 1 end
            end, "center")
            addBotao(352, ay, 34, 30, "+", PALETA.btnJogar, function()
                if ficha[a.k] < 5 and pts > 0 then ficha[a.k] = ficha[a.k] + 1 end
            end, "center")
        end

        -- Resumo da Ficha
        local hp   = ficha.armanza * 5 + (ficha.vantagens.mais_vida and 5 or 0)
        local mana = ficha.hazanza * 3 + (ficha.vantagens.mais_mana and 3 or 0)
        drawPainelRPG(40, 362, 350, 185)
        printSombra("RESUMO DA FICHA", 58, 374, nil, nil, PALETA.ouro)
        printSombra(string.format("Classe: %s  |  Sprite: %s", ficha.classe, ficha.sprite), 58, 398, nil, nil, PALETA.cinza)
        printSombra(string.format("HP: %d  |  Mana: %d  |  Feats: %d", hp, mana, ficha.podanza), 58, 422)

        if ficha.vantagens.mago or ficha.classe == "Mago" then
            printSombra("MAGIAS HABILITADAS!", 58, 452, nil, nil, PALETA.magia)
            printSombra("O herói conjura feitiços de dano e controle.", 58, 474, 314, "left", PALETA.cinza)
        else
            printSombra("Compre 'Mago' ou escolha a classe Mago para conjurar magias.", 58, 452, 314, "left", PALETA.cinza)
        end

        -- Coluna 2: Vantagens
        printSombra("VANTAGENS", 420, 72, nil, nil, PALETA.verdeOk)
        for i, v in ipairs(VANTAGENS) do
            local vy = 100 + (i - 1) * 46
            local ativo = ficha.vantagens[v.id]
            local cor = ativo and PALETA.btnAtivoVant or PALETA.btnNeutro
            addBotao(420, vy, 395, 40, string.format("[%s] %s (%dpt) - %s", ativo and "X" or " ", v.nome, v.custo, v.desc), cor, function()
                if ativo then
                    ficha.vantagens[v.id] = nil
                elseif pts >= v.custo then
                    ficha.vantagens[v.id] = true
                end
            end)
        end

        -- Coluna 3: Desvantagens
        printSombra("DESVANTAGENS (+4 pts máx)", 840, 72, nil, nil, PALETA.vermelhoErro)
        for i, d in ipairs(DESVANTAGENS) do
            local dy = 100 + (i - 1) * 46
            local ativo = ficha.desvantagens[d.id]
            local cor = ativo and PALETA.btnAtivoDesv or PALETA.btnNeutro
            addBotao(840, dy, 400, 40, string.format("[%s] %s (+%dpt) - %s", ativo and "X" or " ", d.nome, d.ganho, d.desc), cor, function()
                if ativo then
                    ficha.desvantagens[d.id] = nil
                elseif ganhos + d.ganho <= 4 then
                    ficha.desvantagens[d.id] = true
                end
            end)
        end

        addBotao(40, h - 70, 160, 44, "Voltar", PALETA.btnVoltar, function()
            tela = "inicio"
        end, "center")
        addBotao(w - 270, h - 70, 230, 44, "COMEÇAR AVENTURA!", PALETA.btnJogar, function()
            if pts >= 0 then 
                ficha.sprite = VISUAIS_HEROI[visualIndex].id
                ficha.classe = VISUAIS_HEROI[visualIndex].classe
                onIniciar(ficha) 
            end
        end, "center")
    end

    for _, b in ipairs(botoes) do
        drawBotaoRPG(b)
    end
end

function Menu.mousepressed(mx, my, button)
    if button ~= 1 then return end
    for _, b in ipairs(botoes) do
        if mx >= b.x and mx <= b.x + b.w and my >= b.y and my <= b.y + b.h then
            b.acao()
            return
        end
    end
end

Menu.open  = Menu.abrir
Menu.close = Menu.fechar
return Menu