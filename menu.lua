-- =========================================================================
-- MENU.LUA — Menu Principal e Criador de Personagens (Seletor Visual 24x24)
-- Sem rótulos étnicos: o jogador escolhe diretamente o sprite visual!
-- =========================================================================
local Traits  = require("traits")
local Sprites = require("sprites")

local VANTAGENS    = Traits.VANTAGENS
local DESVANTAGENS = Traits.DESVANTAGENS

local Menu = {}
local tela = "inicio"
local botoes = {}

-- 6 visuais neutros selecionados diretamente pela imagem 24x24!
local VISUAIS_HEROI = {
    { id = "guerreiro_1", classe = "Guerreiro", titulo = "Guerreiro I" },
    { id = "guerreiro_2", classe = "Guerreiro", titulo = "Guerreiro II" },
    { id = "ladino_1",    classe = "Ladino",    titulo = "Ladino I" },
    { id = "ladino_2",    classe = "Ladino",    titulo = "Ladino II" },
    { id = "mago_1",      classe = "Mago",      titulo = "Mago I" },
    { id = "mago_2",      classe = "Mago",      titulo = "Mago II" },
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
    btnJogar     = { 0.18, 0.36, 0.22 },
    btnCriar     = { 0.18, 0.28, 0.46 },
    btnEscolher  = { 0.36, 0.20, 0.28 },
    btnVoltar    = { 0.34, 0.16, 0.16 },
    btnNeutro    = { 0.20, 0.19, 0.23 },
    btnAtivoVant = { 0.20, 0.40, 0.24 },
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

local function drawBotaoRPG(b)
    local mx, my = love.mouse.getPosition()
    local hover = (mx >= b.x and mx <= b.x + b.w and my >= b.y and my <= b.y + b.h)
    local x, y, w, h = math.floor(b.x), math.floor(b.y), math.floor(b.w), math.floor(b.h)
    local r, g, bl = b.cor[1], b.cor[2], b.cor[3]
    if hover then r, g, bl = math.min(1, r + 0.10), math.min(1, g + 0.10), math.min(1, bl + 0.10) end

    love.graphics.setColor(r, g, bl)
    love.graphics.rectangle("fill", x, y, w, h, 3, 3)
    love.graphics.setColor(hover and PALETA.ouro or { 0.45, 0.42, 0.36 })
    love.graphics.rectangle("line", x, y, w, h, 3, 3)

    if b.spriteImg then
        love.graphics.setColor(1, 1, 1, 1)
        local sc = b.spriteScale or 2
        local sw = 24 * sc
        love.graphics.draw(b.spriteImg, math.floor(x + (w - sw) / 2), math.floor(y + 4), 0, sc, sc)
        if b.label and b.label ~= "" then
            printSombra(b.label, x + 2, y + h - 18, w - 4, "center", hover and PALETA.ouro or PALETA.pergaminho)
        end
    else
        printSombra(b.label, x + 8, y + (h - 14) / 2, w - 16, b.align or "left", hover and PALETA.ouro or PALETA.pergaminho)
    end
end

local PRONTOS = {
    {
        nome = "Botazopa", classe = "Guerreiro", sprite = "guerreiro_1",
        podanza = 3, hazanza = 1, armanza = 4,
        vantagens = { resistencia = true }, desvantagens = {},
        desc = "Bastião de defesa: alta vitalidade e reduz 2 de todo dano."
    },
    {
        nome = "Lilazipa", classe = "Mago", sprite = "mago_1",
        podanza = 2, hazanza = 5, armanza = 3,
        vantagens = { mago = true, mais_mana = true, mais_vida = true },
        desvantagens = { medroso = true },
        desc = "Alta Mana e magias arcanas, mas Medroso (-1d6 no ataque físico)."
    },
    {
        nome = "Vulto", classe = "Ladino", sprite = "ladino_2",
        podanza = 5, hazanza = 3, armanza = 4,
        vantagens = { mais_vida = true, mais_mana = true },
        desvantagens = { pele_mole = true },
        desc = "5 de Podanza e golpes precisos, mas tem Pele Mole."
    },
    {
        nome = "Brutus Malditus", classe = "Guerreiro", sprite = "guerreiro_2",
        podanza = 4, hazanza = 1, armanza = 5,
        vantagens = { regeneracao = true },
        desvantagens = { amaldicoado = true },
        desc = "Regenera HP ao explorar, mas o 1º dado sempre cai 1."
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
    return 10 + ganhos - gastosAttr - gastosVant, ganhos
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
    ficha.classe = VISUAIS_HEROI[visualIndex].classe
end

function Menu.keypressed(key)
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
    local imgs = spritesLoaded or Sprites.imagens or {}

    if tela == "inicio" then
        local pw, ph = 500, 420
        local px, py = (w - pw) / 2, (h - ph) / 2 - 15
        drawPainelRPG(px, py, pw, ph)

        printSombra("THE BOSANA TALES", px, py + 28, pw, "center", PALETA.ouro)
        printSombra("RPG Isométrico em Turnos — Edição 24x24", px, py + 56, pw, "center", PALETA.cinza)

        local bx = w / 2 - 165
        addBotao(bx, py + 108, 330, 50, "JOGAR (Herói Aleatório)", PALETA.btnJogar, function()
            onIniciar(PRONTOS[math.random(1, #PRONTOS)])
        end, "center")
        addBotao(bx, py + 172, 330, 50, "CRIAR PERSONAGEM", PALETA.btnCriar, function()
            Menu.resetarFicha(); tela = "criar"
        end, "center")
        addBotao(bx, py + 236, 330, 50, "ESCOLHER CAMPEÃO PRONTO", PALETA.btnEscolher, function()
            tela = "escolher"
        end, "center")
        addBotao(bx, py + 300, 330, 50, "SAIR", PALETA.btnVoltar, function()
            love.event.quit()
        end, "center")
        printSombra("[F9] Carregar Save existente", px, py + 372, pw, "center", PALETA.cinza)

    elseif tela == "escolher" then
        printSombra("ESCOLHA SEU CAMPEÃO", 0, 30, w, "center", PALETA.ouro)
        for i, p in ipairs(PRONTOS) do
            local col = (i - 1) % 2
            local row = math.floor((i - 1) / 2)
            local px = w / 2 - 440 + col * 450
            local py = 86 + row * 230
            drawPainelRPG(px, py, 430, 208)

            local spr = imgs[p.sprite]
            if spr then
                love.graphics.setColor(1, 1, 1, 1)
                love.graphics.draw(spr, px + 332, py + 20, 0, 3, 3)
            end

            printSombra(p.nome .. " (" .. p.classe .. ")", px + 18, py + 18, nil, nil, PALETA.ouro)
            local hp   = 15 + p.armanza * 4 + (p.vantagens.mais_vida and 6 or 0)
            local mana = (p.classe == "Mago" or p.vantagens.mago) and (8 + p.hazanza * 3 + (p.vantagens.mais_mana and 4 or 0)) or 0
            printSombra(string.format("Pod: %d  |  Haz: %d  |  Arm: %d", p.podanza, p.hazanza, p.armanza), px + 18, py + 48)
            printSombra(string.format("HP: %d  |  Mana: %d", hp, mana), px + 18, py + 72)
            printSombra(p.desc, px + 18, py + 102, 305, "left", PALETA.cinza)

            addBotao(px + 18, py + 154, 195, 36, "Jogar com este", PALETA.btnJogar, function()
                onIniciar(p)
            end, "center")
        end
        addBotao(w / 2 - 100, h - 72, 200, 42, "Voltar", PALETA.btnVoltar, function() tela = "inicio" end, "center")

    elseif tela == "criar" then
        local pts, ganhos = calcularPontos()
        printSombra("CRIADOR DE PERSONAGEM", 36, 16, nil, nil, PALETA.ouro)
        printSombra(string.format("Pontos Restantes: %d   (Desvantagens: +%d / máx +4)", pts, ganhos),
            36, 40, nil, nil, pts >= 0 and PALETA.verdeOk or PALETA.vermelhoErro)

        -- SELETOR VISUAL DE SPRITES 24x24 (Grade 3x2 — escolha clicando no boneco!)
        drawPainelRPG(36, 68, 360, 178)
        printSombra("ESCOLHA O SPRITE & CLASSE (Clique ou A/D):", 48, 76, nil, nil, PALETA.ouro)

        for i, vis in ipairs(VISUAIS_HEROI) do
            local col = (i - 1) % 3
            local row = math.floor((i - 1) / 3)
            local sx = 48 + col * 114
            local sy = 100 + row * 70
            local sel = (i == visualIndex)
            addBotao(sx, sy, 106, 64, vis.classe,
                sel and PALETA.btnAtivoVant or PALETA.btnNeutro,
                function() selecionarVisual(i) end,
                "center", imgs[vis.id], 1.75)
        end

        -- Atributos
        printSombra("ATRIBUTOS (1 a 5)", 36, 258, nil, nil, PALETA.ouro)
        local attrs = {
            { k = "podanza", nome = "Podanza (Ataque)" },
            { k = "hazanza", nome = "Hazanza (Mana / Fuga)" },
            { k = "armanza", nome = "Armanza (Defesa / HP)" },
        }
        for i, a in ipairs(attrs) do
            local ay = 284 + (i - 1) * 40
            printSombra(a.nome .. ": " .. ficha[a.k], 36, ay + 6)
            addBotao(310, ay, 36, 30, "-", PALETA.btnVoltar, function()
                if ficha[a.k] > 1 then ficha[a.k] = ficha[a.k] - 1 end
            end, "center")
            addBotao(354, ay, 36, 30, "+", PALETA.btnJogar, function()
                if ficha[a.k] < 5 and pts > 0 then ficha[a.k] = ficha[a.k] + 1 end
            end, "center")
        end

        -- Resumo com prévia 24x24 ampliada
        local hp = 15 + ficha.armanza * 4 + (ficha.vantagens.mais_vida and 6 or 0)
        local conj = (ficha.classe == "Mago") or ficha.vantagens.mago
        local mana = conj and (8 + ficha.hazanza * 3 + (ficha.vantagens.mais_mana and 4 or 0)) or 0
        local feats = 2 + math.floor((ficha.podanza + ficha.hazanza) / 2)

        drawPainelRPG(36, 412, 360, 175)
        printSombra("RESUMO DA FICHA", 52, 424, nil, nil, PALETA.ouro)
        printSombra("Classe: " .. ficha.classe, 52, 448, nil, nil, PALETA.pergaminho)
        printSombra(string.format("HP: %d  |  Mana: %d  |  Feats: %d", hp, mana, feats), 52, 472)
        if conj then
            printSombra("MAGIAS HABILITADAS!", 52, 502, 210, "left", PALETA.magia)
        else
            printSombra("Escolha um sprite de Mago ou a vantagem 'Mago' para conjurar.", 52, 502, 220, "left", PALETA.cinza)
        end
        local sprAtivo = imgs[ficha.sprite]
        if sprAtivo then
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.draw(sprAtivo, 294, 456, 0, 3.5, 3.5)
        end

        -- Vantagens
        printSombra("VANTAGENS", 418, 68, nil, nil, PALETA.verdeOk)
        for i, v in ipairs(VANTAGENS) do
            local vy = 94 + (i - 1) * 44
            local ativo = ficha.vantagens[v.id]
            addBotao(418, vy, 405, 38, string.format("[%s] %s (%dpt) - %s", ativo and "X" or " ", v.nome, v.custo, v.desc),
                ativo and PALETA.btnAtivoVant or PALETA.btnNeutro,
                function()
                    if ativo then ficha.vantagens[v.id] = nil
                    elseif pts >= v.custo then ficha.vantagens[v.id] = true end
                end)
        end

        -- Desvantagens
        printSombra("DESVANTAGENS (+4 pts máx)", 842, 68, nil, nil, PALETA.vermelhoErro)
        for i, d in ipairs(DESVANTAGENS) do
            local dy = 94 + (i - 1) * 44
            local ativo = ficha.desvantagens[d.id]
            addBotao(842, dy, 405, 38, string.format("[%s] %s (+%dpt) - %s", ativo and "X" or " ", d.nome, d.ganho, d.desc),
                ativo and PALETA.btnAtivoDesv or PALETA.btnNeutro,
                function()
                    if ativo then ficha.desvantagens[d.id] = nil
                    elseif ganhos + d.ganho <= 4 then ficha.desvantagens[d.id] = true end
                end)
        end

        addBotao(36, h - 66, 160, 42, "Voltar", PALETA.btnVoltar, function() tela = "inicio" end, "center")
        addBotao(w - 270, h - 66, 234, 42, "COMEÇAR NA VILA!", PALETA.btnJogar, function()
            if pts >= 0 then onIniciar(ficha) end
        end, "center")
    end

    for _, b in ipairs(botoes) do drawBotaoRPG(b) end
    love.graphics.setColor(1, 1, 1, 1)
end

function Menu.mousepressed(mx, my, button)
    if button ~= 1 then return end
    for _, b in ipairs(botoes) do
        if mx >= b.x and mx <= b.x + b.w and my >= b.y and my <= b.y + b.h then
            b.acao(); return
        end
    end
end

Menu.open  = Menu.abrir
Menu.close = Menu.fechar
return Menu
