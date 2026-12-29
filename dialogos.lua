-- =========================================================================
-- DIALOGOS.LUA — Declarative Dialogue Engine (Classic Wizardry Aesthetic)
-- =========================================================================
local Efeitos      = require("efeitos")
local Itens        = require("itens")
local Inventario   = require("inventario")
local DadosDialogo = require("dados.dialogos")
local UI           = require("ui_wizardry")
local P            = UI.PALETA

local Dialogos = {}
local atual = nil

local ACOES = {
    aceitar_missao_benzac = function(_, heroi, addLog)
        if heroi then
            heroi.flags = heroi.flags or {}
            heroi.flags.missao_benzac = true
        end
        if addLog then
            addLog("Quest accepted: Defeat Benzac Omandine in the ruins of Peasantbulil!")
        end
        if Efeitos and Efeitos.texto and heroi then
            Efeitos.texto(heroi.x, heroi.y, "Of course!", { 1, 0.9, 0.35 })
        end
    end,

    curar_fonte = function(_, heroi, addLog)
        if heroi then
            heroi:recalcularDerivados(true)
            if Efeitos and Efeitos.flash then Efeitos.flash(heroi.x, heroi.y, { 0.35, 0.85, 1.0 }, 42) end
            if Efeitos and Efeitos.texto then Efeitos.texto(heroi.x, heroi.y, "RESTORED!", { 0.35, 1.0, 0.75 }) end
        end
        if addLog then addLog("The fountain waters restored all your Health, Mana, and Feats!") end
    end,

    bencao_forja = function(npc, heroi, addLog)
        if npc and not npc.deuBencao and heroi then
            npc.deuBencao = true
            heroi:recalcularDerivados(true)
            Inventario.adicionar(heroi, Itens.criar("pocao_cura_leve"), 1)
            if addLog then addLog("Blessing received: Health/Mana/Feats restored + 1 Light Healing Potion!") end
            if Efeitos and Efeitos.flash then Efeitos.flash(heroi.x, heroi.y, { 0.4, 1, 0.6 }, 38) end
        end
    end,
}

function Dialogos.ativo()
    return atual ~= nil
end

function Dialogos.fechar()
    atual = nil
end

function Dialogos.abrir(npc, heroi, addLog, dialogoIdOverride)
    local dId = dialogoIdOverride or (npc and npc.dialogoId) or "velho_forja"
    local arvore = DadosDialogo[dId] or DadosDialogo.velho_forja

    local noInicial = "inicio"
    if dId == "velhinho_peasantbulil" and heroi and heroi.flags and heroi.flags.missao_benzac and arvore.ja_aceito then
        noInicial = "ja_aceito"
    end

    atual = {
        npc    = npc or { nome = "Villager" },
        heroi  = heroi,
        addLog = addLog,
        arvore = arvore,
        no     = arvore[noInicial],
        cursor = 1,
    }
end

local function escolherOpcao(idx)
    if not atual or not atual.no then return end
    local opcoes = atual.no.opcoes or {}
    local op = opcoes[idx]
    if not op then
        Dialogos.fechar()
        return
    end

    if op.acao and ACOES[op.acao] then
        ACOES[op.acao](atual.npc, atual.heroi, atual.addLog)
    end

    if op.acao == "abrir_loja" and atual.npc.ehLoja then
        local npc, heroi = atual.npc, atual.heroi
        Dialogos.fechar()
        require("loja").abrir(npc, heroi)
        return
    end

    if op.prox and atual.arvore[op.prox] then
        atual.no = atual.arvore[op.prox]
        atual.cursor = 1
    else
        Dialogos.fechar()
    end
end

function Dialogos.keypressed(key)
    if not atual or not atual.no then return end
    local opcoes = atual.no.opcoes or {}

    if key == "escape" then
        Dialogos.fechar()
        return
    end

    if key == "up" or key == "w" then
        if #opcoes > 1 then
            atual.cursor = ((atual.cursor - 2) % #opcoes) + 1
        end
        return
    elseif key == "down" or key == "s" then
        if #opcoes > 1 then
            atual.cursor = (atual.cursor % #opcoes) + 1
        end
        return
    elseif key == "return" or key == "kpenter" or key == "space" then
        escolherOpcao(atual.cursor)
        return
    end

    local num = tonumber(key)
    if num and opcoes[num] then
        escolherOpcao(num)
    end
end

function Dialogos.mousepressed(mx, my, button)
    if not atual or button ~= 1 then return false end
    local w, h = love.graphics.getDimensions()
    local dw, dh = 700, 196
    local dx, dy = (w - dw) / 2, h - dh - 24

    for i, _ in ipairs(atual.no.opcoes or {}) do
        local oy = dy + 110 + (i - 1) * 28
        if mx >= dx + 20 and mx <= dx + dw - 20 and my >= oy - 2 and my <= oy + 24 then
            escolherOpcao(i)
            return true
        end
    end
    return true
end

function Dialogos.draw()
    if not atual or not atual.no then return end
    local w, h = love.graphics.getDimensions()
    local dw, dh = 700, 196
    local dx, dy = (w - dw) / 2, h - dh - 24

    UI.painel(dx, dy, dw, dh, P.painelEscuro, true)

    UI.printSombra(atual.npc.nome or "NPC", dx + 22, dy + 14, nil, nil, P.ouro)
    UI.printSombra(atual.no.fala or "", dx + 22, dy + 42, dw - 44, "left", P.pergaminho)

    for i, op in ipairs(atual.no.opcoes or {}) do
        local oy = dy + 110 + (i - 1) * 28
        local sel = (i == atual.cursor)
        if sel then
            love.graphics.setColor(0.24, 0.20, 0.15, 0.95)
            love.graphics.rectangle("fill", dx + 18, oy - 3, dw - 36, 24)
            love.graphics.setColor(P.ouro)
            love.graphics.rectangle("line", dx + 18, oy - 3, dw - 36, 24)
        end
        UI.printSombra(string.format("[%d] %s", i, op.texto), dx + 26, oy, nil, nil, sel and P.ouro or P.pergaminho)
    end

    UI.printSombra("[ENTER / SPACE / 1-9] Reply  |  [ESC] Close", dx + 20, dy + dh - 22, dw - 40, "right", P.cinza)
    love.graphics.setColor(1, 1, 1, 1)
end

Dialogos.open  = Dialogos.abrir
Dialogos.close = Dialogos.fechar
return Dialogos
