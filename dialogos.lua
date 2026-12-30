-- =========================================================================
-- DIALOGOS.LUA — Declarative Dialogue Engine (Classic Wizardry Aesthetic)
-- Supports atomic item/gold gifts (`presente`), persistent hero flags,
-- backpack space validation, and automatic wrapped text layout.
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

-- Verifica se TODOS os itens de um presente cabem juntos na mochila antes de entregar
local function cabemTodosNaMochila(heroi, listaItens)
    if not listaItens or #listaItens == 0 then return true end
    local inv = heroi.inventario or {}
    local slotsLivres = Inventario.MAX_SLOTS - #inv

    -- Copia espaço restante em pilhas já existentes
    local sobraPilha = {}
    for _, it in ipairs(inv) do
        if it.empilhavel then
            local maxP = it.maxPilha or 12
            sobraPilha[it.id] = (sobraPilha[it.id] or 0) + math.max(0, maxP - (it.qtd or 1))
        end
    end

    for _, spec in ipairs(listaItens) do
        local molde = Itens.criar(spec.id)
        if molde then
            local qtd = math.max(1, spec.qtd or 1)
            if molde.empilhavel then
                local usarExist = math.min(qtd, sobraPilha[molde.id] or 0)
                sobraPilha[molde.id] = (sobraPilha[molde.id] or 0) - usarExist
                qtd = qtd - usarExist
                if qtd > 0 then
                    local maxP = molde.maxPilha or 12
                    local novosSlots = math.ceil(qtd / maxP)
                    if novosSlots > slotsLivres then return false end
                    slotsLivres = slotsLivres - novosSlots
                    sobraPilha[molde.id] = (sobraPilha[molde.id] or 0) + (novosSlots * maxP - qtd)
                end
            else
                if qtd > slotsLivres then return false end
                slotsLivres = slotsLivres - qtd
            end
        end
    end
    return true
end

local function entregarPresente(presente, npc, heroi, addLog)
    if not presente or not heroi then return true end
    heroi.flags = heroi.flags or {}
    local flag = presente.flag or (npc and npc.flagPresente)
    if flag and heroi.flags[flag] then return true end

    if not cabemTodosNaMochila(heroi, presente.itens) then
        if addLog then addLog("Backpack full! Free some space to receive the gift.") end
        return false
    end

    local recebidos = {}
    for _, spec in ipairs(presente.itens or {}) do
        local item = Itens.criar(spec.id)
        if item then
            local qtd = math.max(1, spec.qtd or 1)
            Inventario.adicionar(heroi, item, qtd)
            local nome = item.nome or spec.id
            table.insert(recebidos, qtd > 1 and (qtd .. "x " .. nome) or nome)
        end
    end
    if presente.ouro and presente.ouro > 0 then
        heroi.ouro = (heroi.ouro or 0) + presente.ouro
        table.insert(recebidos, presente.ouro .. " Gold")
    end

    if flag then heroi.flags[flag] = true end
    if npc then npc.deuPresente = true end

    if #recebidos > 0 then
        if addLog then addLog("Received from " .. (npc and npc.nome or "NPC") .. ": " .. table.concat(recebidos, " + ") .. "!") end
        if Efeitos and Efeitos.flash then Efeitos.flash(heroi.x, heroi.y, { 1.0, 0.85, 0.30 }, 42) end
        if Efeitos and Efeitos.texto then Efeitos.texto(heroi.x, heroi.y, "GIFT!", { 1.0, 0.88, 0.32 }) end
    end
    return true
end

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
    elseif arvore.flagPresente and heroi and heroi.flags and heroi.flags[arvore.flagPresente] and arvore.ja_entregou then
        noInicial = "ja_entregou"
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

    local proxNo = op.prox

    if op.presente then
        local ok = entregarPresente(op.presente, atual.npc, atual.heroi, atual.addLog)
        if not ok then
            proxNo = op.proxCheio or nil
        end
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

    if proxNo and atual.arvore[proxNo] then
        atual.no = atual.arvore[proxNo]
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

local function calcularLayoutDialogo()
    local w, h = love.graphics.getDimensions()
    local dw = math.min(740, w - 40)
    local font = love.graphics.getFont()
    local _, linhas = font:getWrap(atual.no.fala or "", dw - 44)
    local falaH = math.max(2, #linhas) * (font:getHeight() + 2)
    local opcoes = atual.no.opcoes or {}
    local opY0 = 46 + falaH + 10
    local dh = math.max(196, opY0 + #opcoes * 28 + 30)
    local dx, dy = (w - dw) / 2, h - dh - 20
    return dx, dy, dw, dh, opY0
end

function Dialogos.mousepressed(mx, my, button)
    if not atual or button ~= 1 then return false end
    local dx, dy, dw, _, opY0 = calcularLayoutDialogo()

    for i, _ in ipairs(atual.no.opcoes or {}) do
        local oy = dy + opY0 + (i - 1) * 28
        if mx >= dx + 20 and mx <= dx + dw - 20 and my >= oy - 3 and my <= oy + 23 then
            escolherOpcao(i)
            return true
        end
    end
    return true
end

function Dialogos.draw()
    if not atual or not atual.no then return end
    local dx, dy, dw, dh, opY0 = calcularLayoutDialogo()

    UI.painel(dx, dy, dw, dh, P.painelEscuro, true)

    local titulo = atual.npc.nome or "NPC"
    if atual.npc.titulo and atual.npc.titulo ~= "" then
        titulo = titulo .. "  (" .. atual.npc.titulo .. ")"
    end
    UI.printSombra(titulo, dx + 22, dy + 14, dw - 44, "left", P.ouro)
    UI.printSombra(atual.no.fala or "", dx + 22, dy + 42, dw - 44, "left", P.pergaminho)

    for i, op in ipairs(atual.no.opcoes or {}) do
        local oy = dy + opY0 + (i - 1) * 28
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
