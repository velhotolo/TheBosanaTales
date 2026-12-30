-- =========================================================================
-- LOJA.LUA — Buy & Sell System (1/3 Value) with NPCs
-- =========================================================================
local Itens      = require("itens")
local Inventario = require("inventario")
local Npcs       = require("dados.npcs")

local Loja = {}

local npcAtual    = nil
local heroiRef    = nil
local ativa       = false
local abaAtual    = "comprar"
local mensagemLog = nil
local timerMsg    = 0
local pagina      = 1
local POR_PAGINA  = 8

-- Menor preço pelo qual cada item é vendido em alguma loja
local menorPreco = {}
local function registrarPrecos(npc)
    for _, it in ipairs(npc.itens or {}) do
        if it.preco and (not menorPreco[it.id] or it.preco < menorPreco[it.id]) then
            menorPreco[it.id] = it.preco
        end
    end
end
for _, npc in ipairs(Npcs.vila) do registrarPrecos(npc) end
for _, npc in ipairs(Npcs.mercadores) do registrarPrecos(npc) end

function Loja.abrir(npc, heroi)
    npcAtual    = npc
    heroiRef    = heroi
    ativa       = true
    abaAtual    = "comprar"
    mensagemLog = nil
    timerMsg    = 0
    pagina      = 1
end

function Loja.fechar()
    ativa    = false
    npcAtual = nil
end

function Loja.estaAtiva()
    return ativa
end

function Loja.valorVenda(item)
    if not item then return 1 end
    local base = item.preco
    if not base and item.id then
        local ref = Itens.obter(item.id)
        base = ref and ref.preco
    end
    base = base or 12
    -- 1/3 do menor preço: impede comprar barato e revender com lucro
    if item.id and menorPreco[item.id] then base = math.min(base, menorPreco[item.id]) end
    return math.max(1, math.floor(base / 3))
end

local function obterListaVenda(heroi)
    local lista = {}
    if not heroi then return lista end
    if heroi.arma and heroi.arma.id and heroi.arma.id ~= "punhos" then
        table.insert(lista, { origem = "equip", slotEquip = "arma", item = heroi.arma })
    end
    if heroi.armadura and heroi.armadura.id and heroi.armadura.id ~= "trapos" then
        table.insert(lista, { origem = "equip", slotEquip = "armadura", item = heroi.armadura })
    end
    if heroi.anel and heroi.anel.id then
        table.insert(lista, { origem = "equip", slotEquip = "anel", item = heroi.anel })
    end
    for idx, it in ipairs(heroi.inventario or {}) do
        table.insert(lista, { origem = "inv", slotIdx = idx, item = it })
    end
    return lista
end

local function totalPaginas()
    return math.max(1, math.ceil(#obterListaVenda(heroiRef) / POR_PAGINA))
end

local function mudarPagina(delta)
    pagina = ((pagina - 1 + delta) % totalPaginas()) + 1
end

function Loja.comprarItem(idx, adicionarLog)
    if not ativa or not npcAtual or not npcAtual.itens then return end
    local itemInfo = npcAtual.itens[idx]
    if not itemInfo then return end

    local itemObj = Itens.obter(itemInfo.id)
    local preco = itemInfo.preco or (itemObj and itemObj.preco) or 10
    local ouroAtual = heroiRef.ouro or 0

    if ouroAtual < preco then
        mensagemLog = "Not enough gold!"
        timerMsg = 2.0
        if adicionarLog then adicionarLog("You don't have enough gold!") end
        return
    end

    local pegou, motivo = Inventario.adicionar(heroiRef, itemObj, 1)
    if pegou then
        heroiRef.ouro = ouroAtual - preco
        mensagemLog = string.format("Bought: %s (-%d Gold)", itemObj.nome, preco)
        timerMsg = 2.5
        if adicionarLog then adicionarLog(mensagemLog) end
    else
        mensagemLog = motivo or "Backpack full!"
        timerMsg = 2.0
        if adicionarLog then adicionarLog(mensagemLog) end
    end
end

function Loja.venderEntrada(idx, adicionarLog)
    if not ativa or not heroiRef then return end
    local lista = obterListaVenda(heroiRef)
    local entrada = lista[idx]
    if not entrada or not entrada.item then return end

    local ganho = Loja.valorVenda(entrada.item)
    local nomeItem = entrada.item.nome or entrada.item.id or "Item"

    if entrada.origem == "equip" then
        if entrada.slotEquip == "arma" then
            heroiRef.arma = { id = "punhos", nome = "Bare Fists", tipo = "arma", bonus = 0, dano = 0 }
        elseif entrada.slotEquip == "armadura" then
            heroiRef.armadura = { id = "trapos", nome = "Rags", tipo = "armadura", defesa = 0, bonus = 0 }
        elseif entrada.slotEquip == "anel" then
            heroiRef.anel = nil
        end
        if heroiRef.recalcularDerivados then heroiRef:recalcularDerivados(false) end
        heroiRef.ouro = (heroiRef.ouro or 0) + ganho
        mensagemLog = string.format("Sold %s (+%d Gold)", nomeItem, ganho)
        timerMsg = 2.5
        if adicionarLog then adicionarLog(mensagemLog) end
    else
        local ok = Inventario.remover(heroiRef, entrada.slotIdx, 1)
        if ok then
            heroiRef.ouro = (heroiRef.ouro or 0) + ganho
            mensagemLog = string.format("Sold %s (+%d Gold)", nomeItem, ganho)
            timerMsg = 2.5
            if adicionarLog then adicionarLog(mensagemLog) end
        end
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
    if key == "tab" or key == "left" or key == "right" then
        abaAtual = (abaAtual == "comprar") and "vender" or "comprar"
        return true
    end
    if abaAtual == "vender" and (key == "up" or key == "pageup") then mudarPagina(-1); return true end
    if abaAtual == "vender" and (key == "down" or key == "pagedown") then mudarPagina(1); return true end
    local idx = tonumber(key)
    if idx then
        if abaAtual == "comprar" and npcAtual and npcAtual.itens and npcAtual.itens[idx] then
            Loja.comprarItem(idx, adicionarLog)
            return true
        elseif abaAtual == "vender" and idx >= 1 and idx <= POR_PAGINA then
            Loja.venderEntrada((pagina - 1) * POR_PAGINA + idx, adicionarLog)
            return true
        end
    end
    return true
end

local function getDimensoes()
    local w, h = love.graphics.getDimensions()
    local qtdItensLoja = (npcAtual and npcAtual.itens) and #npcAtual.itens or 3
    local qtdVenda = #obterListaVenda(heroiRef)
    local qtd = math.max(qtdItensLoja, qtdVenda, 3)
    local painelW = 640
    local painelH = math.max(360, 210 + math.min(qtd, POR_PAGINA) * 44)
    return (w - painelW) / 2, (h - painelH) / 2, painelW, painelH
end

function Loja.mousepressed(mx, my, button, adicionarLog)
    if not ativa or button ~= 1 then return false end
    local px, py, painelW, painelH = getDimensoes()

    if mx >= px + painelW - 44 and mx <= px + painelW - 14 and my >= py + 12 and my <= py + 42 then
        Loja.fechar()
        return true
    end

    local tabY = py + 84
    if mx >= px + 20 and mx <= px + 150 and my >= tabY and my <= tabY + 28 then
        abaAtual = "comprar"
        return true
    elseif mx >= px + 160 and mx <= px + 310 and my >= tabY and my <= tabY + 28 then
        abaAtual = "vender"
        return true
    end

    local startY = py + 136
    if abaAtual == "comprar" then
        for i, _ in ipairs(npcAtual.itens or {}) do
            local itemY = startY + (i - 1) * 44
            if mx >= px + painelW - 134 and mx <= px + painelW - 24 and my >= itemY + 3 and my <= itemY + 37 then
                Loja.comprarItem(i, adicionarLog)
                return true
            end
        end
    else
        local lista = obterListaVenda(heroiRef)
        if totalPaginas() > 1 and my >= py + painelH - 62 and my <= py + painelH - 36 then
            if mx >= px + 20 and mx <= px + 110 then mudarPagina(-1); return true end
            if mx >= px + painelW - 110 and mx <= px + painelW - 20 then mudarPagina(1); return true end
        end
        pagina = math.min(pagina, totalPaginas())
        for i = 1, POR_PAGINA do
            local indice = (pagina - 1) * POR_PAGINA + i
            local itemY = startY + (i - 1) * 44
            if lista[indice] and mx >= px + painelW - 134 and mx <= px + painelW - 24 and my >= itemY + 3 and my <= itemY + 37 then
                Loja.venderEntrada(indice, adicionarLog)
                return true
            end
        end
    end
    return true
end

function Loja.draw()
    if not ativa or not npcAtual then return end
    local UI = require("ui_wizardry")
    local P = UI.PALETA
    local w, h = love.graphics.getDimensions()
    local px, py, painelW, painelH = getDimensoes()

    love.graphics.setColor(0, 0, 0, 0.76)
    love.graphics.rectangle("fill", 0, 0, w, h)

    UI.painel(px, py, painelW, painelH, P.painelEscuro, true)

    UI.printSombra((npcAtual.nome or "Merchant") .. " — " .. (npcAtual.titulo or "Shop"), px + 20, py + 16, painelW - 76, "left", P.ouro)

    UI.botao(px + painelW - 42, py + 14, 28, 26, "X", P.btnVoltar)

    UI.printSombra('"' .. (npcAtual.fala or "What will you be taking?") .. '"', px + 20, py + 44, painelW - 40, "left", P.cinza)

    local tabY = py + 84
    UI.botao(px + 20, tabY, 130, 28, "Buy", abaAtual == "comprar" and P.btnJogar or P.btnNeutro)
    local podeEquipar = Inventario.podeUsar(heroiRef, obj)
    local sufixo = podeEquipar and "" or " [Class Locked]"
    local corNome = podeEquipar and P.pergaminho or P.vermelhoErro
    UI.printSombra(string.format("[%d] %s%s", i, obj and obj.nome or it.id, sufixo),
        px + 30, itemY + 4, nil, nil, corNome)
    UI.botao(px + 160, tabY, 150, 28, "Sell (1/3)", abaAtual == "vender" and P.btnOuro or P.btnNeutro)

    UI.printSombra("Your Gold: " .. (heroiRef.ouro or 0) .. " G", px + 20, py + 90, painelW - 40, "right", P.ouro)

    love.graphics.setColor(0.45, 0.40, 0.32, 1)
    love.graphics.line(px + 20, py + 124, px + painelW - 20, py + 124)

    local startY = py + 136
    if abaAtual == "comprar" then
        for i, it in ipairs(npcAtual.itens or {}) do
            local obj = Itens.obter(it.id)
            local preco = it.preco or (obj and obj.preco) or 10
            local itemY = startY + (i - 1) * 44

            love.graphics.setColor(0.10, 0.09, 0.12, 0.96)
            love.graphics.rectangle("fill", px + 20, itemY, painelW - 40, 38)
            love.graphics.setColor(0.32, 0.28, 0.24)
            love.graphics.rectangle("line", px + 20, itemY, painelW - 40, 38)

            UI.printSombra(string.format("[%d] %s", i, obj and obj.nome or it.id), px + 30, itemY + 4, nil, nil, P.pergaminho)
            UI.printSombra(obj and Itens.descrever(obj) or "", px + 30, itemY + 21, nil, nil, P.ciano)

            local podeComprar = (heroiRef.ouro or 0) >= preco
            UI.botao(px + painelW - 134, itemY + 3, 104, 32, preco .. " G", podeComprar and P.btnJogar or P.btnVoltar, nil, not podeComprar)
        end
    else
        local lista = obterListaVenda(heroiRef)
        if #lista == 0 then
            UI.printSombra("You have no items to sell.", px + 20, startY + 24, painelW - 40, "center", P.cinza)
        else
            pagina = math.min(pagina, totalPaginas())
            for i = 1, math.min(POR_PAGINA, #lista - (pagina - 1) * POR_PAGINA) do
                local entrada = lista[(pagina - 1) * POR_PAGINA + i]
                local item = entrada.item
                local valor = Loja.valorVenda(item)
                local itemY = startY + (i - 1) * 44
                local tag = (entrada.origem == "equip") and " [Equipped]" or ((item.qtd and item.qtd > 1) and (" x" .. item.qtd) or "")

                love.graphics.setColor(0.10, 0.09, 0.12, 0.96)
                love.graphics.rectangle("fill", px + 20, itemY, painelW - 40, 38)
                love.graphics.setColor(0.32, 0.28, 0.24)
                love.graphics.rectangle("line", px + 20, itemY, painelW - 40, 38)

                UI.printSombra(string.format("[%d] %s%s", i, item.nome or item.id, tag), px + 30, itemY + 4, nil, nil,
                    entrada.origem == "equip" and P.ouro or P.pergaminho)
                UI.printSombra(Itens.descrever(item), px + 30, itemY + 21, nil, nil, P.verdeOk)

                UI.botao(px + painelW - 134, itemY + 3, 104, 32, "+" .. valor .. " G", P.btnOuro)
            end
        end
    end

    if abaAtual == "vender" and totalPaginas() > 1 then
        UI.botao(px + 20, py + painelH - 62, 90, 26, "< Prev", P.btnNeutro)
        UI.botao(px + painelW - 110, py + painelH - 62, 90, 26, "Next >", P.btnNeutro)
        UI.printSombra(string.format("Page %d/%d", pagina, totalPaginas()), px + 20, py + painelH - 57, painelW - 40, "center", P.ouro)
    end

    if mensagemLog then
        UI.printSombra(mensagemLog, px + 20, py + painelH - 30, painelW - 40, "center", P.ouro)
    else
        UI.printSombra("[TAB] Buy/Sell | [1-8] or Click | [UP/DOWN] Page | [ESC/E] Exit", px + 20, py + painelH - 30, painelW - 40, "center", P.cinza)
    end
    love.graphics.setColor(1, 1, 1, 1)
end

return Loja
