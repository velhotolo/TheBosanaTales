local Entidade     = require("entidade")
local Traits       = require("traits")

local VANTAGENS    = Traits.VANTAGENS
local DESVANTAGENS = Traits.DESVANTAGENS

local Menu = {}

local tela = "inicio"
local botoes = {}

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

-- Campeões pré-definidos com classe garantida
local PRONTOS = {
    {
        nome = "Botazopa", classe = "Guardião",
        podanza = 4, hazanza = 1, armanza = 5,
        vantagens = { resistencia = true, mais_vida = true },
        desvantagens = {},
        desc = "Um poderoso bastião de defesa: 30 HP e reduz 2 de todo dano."
    },
    {
        nome = "Lilazipa", classe = "Mago",
        podanza = 2, hazanza = 5, armanza = 3,
        vantagens = { mago = true, mais_mana = true, mais_vida = true },
        desvantagens = { medroso = true },
        desc = "18 de Mana e magias, mas Medroso (-1d6 no ataque franco)."
    },
    {
        nome = "Vulto", classe = "Assassino",
        podanza = 5, hazanza = 3, armanza = 4,
        vantagens = { mais_vida = true, mais_mana = true },
        desvantagens = { pele_mole = true },
        desc = "5 de Podanza e 5 Feats! Bate forte, mas tem Pele Mole."
    },
    {
        nome = "Brutus Malditus", classe = "Bárbaro",
        podanza = 4, hazanza = 1, armanza = 5,
        vantagens = { regeneracao = true },
        desvantagens = { amaldicoado = true },
        desc = "Regenera HP sozinho, mas 1 dado sempre cai 1."
    }
}

local ficha = {}

function Menu.resetarFicha()
    ficha = {
        nome = "Herói da Forja",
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

        printSombra("CRIADOR DE PERSONAGEM", 40, 22, nil, nil, PALETA.ouro)
        printSombra(
            string.format("Pontos Restantes: %d   (Desvantagens: +%d / máx +4)", pts, ganhos),
            40, 48, nil, nil, pts >= 0 and PALETA.verdeOk or PALETA.vermelhoErro
        )

        -- Coluna 1: Atributos
        printSombra("ATRIBUTOS (1 a 5)", 40, 90, nil, nil, PALETA.ouro)

        local attrs = {
            { k = "podanza", nome = "Podanza (Ataque / Feats)" },
            { k = "hazanza", nome = "Hazanza (Mana)" },
            { k = "armanza", nome = "Armanza (Defesa / HP)" },
        }
        for i, a in ipairs(attrs) do
            local ay = 122 + (i - 1) * 48
            printSombra(a.nome .. ": " .. ficha[a.k], 40, ay + 8)
            addBotao(310, ay, 34, 32, "-", PALETA.btnVoltar, function()
                if ficha[a.k] > 1 then ficha[a.k] = ficha[a.k] - 1 end
            end, "center")
            addBotao(352, ay, 34, 32, "+", PALETA.btnJogar, function()
                if ficha[a.k] < 5 and pts > 0 then ficha[a.k] = ficha[a.k] + 1 end
            end, "center")
        end

        -- Resumo
        local hp   = ficha.armanza * 5 + (ficha.vantagens.mais_vida and 5 or 0)
        local mana = ficha.hazanza * 3 + (ficha.vantagens.mais_mana and 3 or 0)
        drawPainelRPG(40, 280, 350, 260)
        printSombra("RESUMO DA FICHA", 58, 298, nil, nil, PALETA.ouro)
        printSombra(string.format("HP: %d  |  Mana: %d  |  Feats: %d", hp, mana, ficha.podanza), 58, 328)

        if ficha.vantagens.mago then
            printSombra("MAGIAS POR NÍVEL (Mago):", 58, 366, nil, nil, PALETA.magia)
            for i, m in ipairs(Entidade.MAGIAS_POR_NIVEL) do
                printSombra(string.format("Nv.%d: %s (%d Mana)", m.nivel, m.nome, m.custo), 58, 392 + (i - 1) * 24)
            end
        else
            printSombra("Compre a vantagem 'Mago' (+3 pts) para desbloquear magias por nível.", 58, 376, 314, "left", PALETA.cinza)
        end

        -- Coluna 2: Vantagens
        printSombra("VANTAGENS", 420, 90, nil, nil, PALETA.verdeOk)
        for i, v in ipairs(VANTAGENS) do
            local vy = 122 + (i - 1) * 48
            local ativo = ficha.vantagens[v.id]
            local cor = ativo and PALETA.btnAtivoVant or PALETA.btnNeutro
            addBotao(420, vy, 395, 42, string.format("[%s] %s (%dpt) - %s", ativo and "X" or " ", v.nome, v.custo, v.desc), cor, function()
                if ativo then
                    ficha.vantagens[v.id] = nil
                elseif pts >= v.custo then
                    ficha.vantagens[v.id] = true
                end
            end)
        end

        -- Coluna 3: Desvantagens
        printSombra("DESVANTAGENS (+4 pts máx)", 840, 90, nil, nil, PALETA.vermelhoErro)
        for i, d in ipairs(DESVANTAGENS) do
            local dy = 122 + (i - 1) * 48
            local ativo = ficha.desvantagens[d.id]
            local cor = ativo and PALETA.btnAtivoDesv or PALETA.btnNeutro
            addBotao(840, dy, 400, 42, string.format("[%s] %s (+%dpt) - %s", ativo and "X" or " ", d.nome, d.ganho, d.desc), cor, function()
                if ativo then
                    ficha.desvantagens[d.id] = nil
                elseif ganhos + d.ganho <= 4 then
                    ficha.desvantagens[d.id] = true
                end
            end)
        end

        addBotao(40, h - 80, 160, 44, "Voltar", PALETA.btnVoltar, function()
            tela = "inicio"
        end, "center")
        addBotao(w - 270, h - 80, 230, 44, "COMEÇAR AVENTURA!", PALETA.btnJogar, function()
            if pts >= 0 then onIniciar(ficha) end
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
-- Compatibilidade com chamadas em inglês no main.lua
Menu.open  = Menu.abrir
Menu.close = Menu.fechar
return Menu