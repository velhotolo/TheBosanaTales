-- =========================================================================
-- LOJA.LUA — Interface e Sistema de Compras com NPCs
-- =========================================================================
local Itens      = require("itens")
local Inventario = require("inventario")
local NpcsLoja = require("npcs_loja")

local Loja = {}

local npcAtual    = nil
local heroiRef    = nil
local ativa       = false
local mensagemLog = nil
local timerMsg    = 0

function Loja.abrir(npc, heroi)
    npcAtual    = npc
    heroiRef    = heroi
    ativa       = true
    mensagemLog = nil
end

function Loja.fechar()
    ativa    = false
    npcAtual = nil
end

function Loja.estaAtiva()
    return ativa
end

function Loja.comprarItem(idx, adicionarLog)
    if not ativa or not npcAtual or not npcAtual.itens then return end
    local itemInfo = npcAtual.itens[idx]
    if not itemInfo then return end

    local preco = itemInfo.preco or 10
    local ouroAtual = heroiRef.ouro or 0

    if ouroAtual < preco then
        mensagemLog = "Ouro insuficiente!"
        timerMsg = 2.0
        if adicionarLog then adicionarLog("Você não tem ouro suficiente!") end
        return
    end

    local itemObj = Itens.obter(itemInfo.id)
    local pegou, motivo = Inventario.adicionar(heroiRef, itemObj, 1)

    if pegou then
        heroiRef.ouro = ouroAtual - preco
        mensagemLog = string.format("Comprou: %s (-%d Ouro)", itemObj.nome, preco)
        timerMsg = 2.5
        if adicionarLog then adicionarLog(mensagemLog) end
    else
        mensagemLog = motivo or "Mochila cheia!"
        timerMsg = 2.0
        if adicionarLog then adicionarLog(mensagemLog) end
    end
end

function Loja.update(dt)
    if timerMsg > 0 then
        timerMsg = timerMsg - dt
        if timerMsg <= 0 then mensagemLog = nil end
    end
end

function Loja.keypressed(key, adicionarLog)
    if not ativa then return false end

    if key == "escape" or key == "e" or key == "space" then
        Loja.fechar()
        return true
    end

    local keyMap = { ["1"] = 1, ["2"] = 2, ["3"] = 3, ["4"] = 4 }
    local idx = keyMap[key]
    if idx then
        Loja.comprarItem(idx, adicionarLog)
        return true
    end

    return true
end

function Loja.mousepressed(mx, my, button, adicionarLog)
    if not ativa or button ~= 1 then return false end

    local w, h = love.graphics.getDimensions()
    local painelW, painelH = 540, 360
    local px = (w - painelW) / 2
    local py = (h - painelH) / 2

    -- Botão Fechar [X] no topo
    if mx >= px + painelW - 45 and mx <= px + painelW - 15 and my >= py + 12 and my <= py + 42 then
        Loja.fechar()
        return true
    end

    -- Cliques nos botões de compra
    local startY = py + 130
    for i, it in ipairs(npcAtual.itens or {}) do
        local btnY = startY + (i - 1) * 48
        if mx >= px + painelW - 130 and mx <= px + painelW - 25 and my >= btnY and my <= btnY + 36 then
            Loja.comprarItem(i, adicionarLog)
            return true
        end
    end

    return true
end

function Loja.draw()
    if not ativa or not npcAtual then return end

    local w, h = love.graphics.getDimensions()
    local painelW, painelH = 540, 360
    local px = (w - painelW) / 2
    local py = (h - painelH) / 2

    -- Escurece fundo do jogo
    love.graphics.setColor(0, 0, 0, 0.75)
    love.graphics.rectangle("fill", 0, 0, w, h)

    -- Caixa Principal da Loja
    love.graphics.setColor(0.08, 0.10, 0.14, 0.98)
    love.graphics.rectangle("fill", px, py, painelW, painelH, 8, 8)
    love.graphics.setColor(0.75, 0.65, 0.20, 1.0) -- Borda Dourada
    love.graphics.rectangle("line", px, py, painelW, painelH, 8, 8)

    -- Cabeçalho
    love.graphics.setColor(1, 0.85, 0.2, 1)
    love.graphics.printf(npcAtual.nome .. " — " .. (npcAtual.titulo or "Mercador"), px + 20, py + 16, painelW - 70, "left")

    -- Botão [X] Fechar
    love.graphics.setColor(0.8, 0.2, 0.2, 1)
    love.graphics.rectangle("fill", px + painelW - 42, py + 14, 28, 26, 4, 4)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.printf("X", px + painelW - 42, py + 18, 28, "center")

    -- Frase do NPC
    love.graphics.setColor(0.75, 0.80, 0.85, 0.9)
    love.graphics.printf('"' .. (npcAtual.fala or "O que vai levar?") .. '"', px + 20, py + 48, painelW - 40, "left")

    -- Divisória
    love.graphics.setColor(0.25, 0.30, 0.35, 1)
    love.graphics.line(px + 20, py + 86, px + painelW - 20, py + 86)

    -- Ouro do Jogador
    love.graphics.setColor(1, 0.85, 0.2, 1)
    love.graphics.printf("Seu Ouro: " .. (heroiRef.ouro or 0) .. " G", px + 20, py + 96, painelW - 40, "right")

    -- Lista de Itens à Venda
    local startY = py + 130
    for i, it in ipairs(npcAtual.itens or {}) do
        local obj = Itens.obter(it.id)
        local itemY = startY + (i - 1) * 48

        -- Caixa do item
        love.graphics.setColor(0.12, 0.15, 0.20, 0.9)
        love.graphics.rectangle("fill", px + 20, itemY, painelW - 40, 42, 5, 5)

        -- Nome e Tipo
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.printf(string.format("[%d] %s", i, obj.nome), px + 30, itemY + 8, 300, "left")

        local detalhe = (obj.bonus and ("+" .. obj.bonus .. (obj.defesa and " Arm" or " Dano"))) or (obj.cura and ("+" .. obj.cura .. " HP")) or ""
        love.graphics.setColor(0.4, 0.8, 1, 1)
        love.graphics.printf(detalhe, px + 30, itemY + 24, 250, "left")

        -- Botão Comprar
        local podeComprar = (heroiRef.ouro or 0) >= it.preco
        love.graphics.setColor(podeComprar and 0.2 or 0.15, podeComprar and 0.6 or 0.25, podeComprar and 0.25 or 0.15, 1)
        love.graphics.rectangle("fill", px + painelW - 130, itemY + 4, 100, 34, 4, 4)

        love.graphics.setColor(1, 1, 1, podeComprar and 1 or 0.4)
        love.graphics.printf(it.preco .. " G", px + painelW - 130, itemY + 12, 100, "center")
    end

    -- Mensagem de Confirmação ou Erro
    if mensagemLog then
        love.graphics.setColor(1, 0.9, 0.3, 1)
        love.graphics.printf(mensagemLog, px + 20, py + painelH - 35, painelW - 40, "center")
    else
        love.graphics.setColor(0.5, 0.5, 0.6, 1)
        love.graphics.printf("[1-4] Comprar  |  [ESC/E] Sair da Loja", px + 20, py + painelH - 35, painelW - 40, "center")
    end
end

return Loja