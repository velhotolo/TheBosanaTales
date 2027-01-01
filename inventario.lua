-- =========================================================================
-- INVENTARIO.LUA — Backpack (14 slots), Equipment (Weapon/Armor/Ring)
-- =========================================================================
local Itens = require("itens")
local Classes = require("dados.classes")

local Inventario = {}
Inventario.MAX_SLOTS = 14

function Inventario.podeUsar(heroi, item)
    if not heroi or not item then return false, "Invalid item." end
    local cfg = Classes[heroi.classeId or "guerreiro"]
    if not cfg then return true end
    -- 1. Restrição específica do item (ex: apenasClasses = { mago = true })
    if item.apenasClasses and not item.apenasClasses[heroi.classeId] then
        return false, cfg.nome .. " cannot use " .. (item.nome or "this item")
    end
    -- 2. Restrição de armas pelo subtipo
    if item.tipo == "arma" and item.subtipo and not
        cfg.armasPermitidas[item.subtipo] then
        return false, cfg.nome .. " cannot wield " .. item.subtipo .. " weapons!"
    end
    -- 3. Restrição de armaduras pela categoria
    if item.tipo == "armadura" and item.categoria and not
        cfg.armadurasPermitidas[item.categoria] then
        return false, cfg.nome .. " cannot wear " .. item.categoria .. " armor!"
    end
    return true
end

function Inventario.layout(screenWidth)
    local w = screenWidth or love.graphics.getWidth()
    local invW = 336
    local invX = w - invW - 15
    local invY = 54
    return {
        invX = invX, invY = invY, invW = invW,
        toggleH = 36,
        openH = 356,
        colW = 153,
        slotH = 36,
        gapX = 10,
        gapY = 7,
        startY = invY + 44
    }
end

function Inventario.obterItem(heroi, slotIdx)
    if not heroi or not heroi.inventario then return nil end
    return heroi.inventario[slotIdx]
end

function Inventario.contar(heroi, itemId)
    if not heroi or not heroi.inventario or not itemId then return 0 end
    local total = 0
    for _, it in ipairs(heroi.inventario) do
        if it.id == itemId then total = total + (it.qtd or 1) end
    end
    return total
end

function Inventario.adicionar(heroi, item, qtd)
    if not heroi or not item then return false, "Invalid item." end
    heroi.inventario = heroi.inventario or {}
    qtd = math.max(1, qtd or item.qtd or 1)

    -- Tudo ou nada: sem isto, um encaixe parcial duplicava itens do chão
    local capacidade = (Inventario.MAX_SLOTS - #heroi.inventario)
    if item.empilhavel then
        local maxPilha = item.maxPilha or 12
        capacidade = capacidade * maxPilha
        for _, it in ipairs(heroi.inventario) do
            if it.id == item.id then capacidade = capacidade + math.max(0, maxPilha - (it.qtd or 1)) end
        end
    end
    if qtd > capacidade then return false, "Backpack full (14/14 slots)!" end

    if item.empilhavel then
        local maxPilha = item.maxPilha or 12
        for _, it in ipairs(heroi.inventario) do
            if it.id == item.id and (it.qtd or 1) < maxPilha then
                local espaco = maxPilha - (it.qtd or 1)
                local transferir = math.min(espaco, qtd)
                it.qtd = (it.qtd or 1) + transferir
                qtd = qtd - transferir
                if qtd <= 0 then
                    return true, string.format("+%s added to stack.", item.nome or item.id)
                end
            end
        end
    end

    while qtd > 0 do
        if #heroi.inventario >= Inventario.MAX_SLOTS then
            return false, "Backpack full (14/14 slots)!"
        end
        local novoItem = Itens.criar(item.id)
        if not novoItem then
            novoItem = {}
            for k, v in pairs(item) do
                if type(v) ~= "function" then novoItem[k] = v end
            end
        end
        local maxPilha = novoItem.maxPilha or 12
        local qtdSlot = novoItem.empilhavel and math.min(maxPilha, qtd) or 1
        novoItem.qtd = qtdSlot
        table.insert(heroi.inventario, novoItem)
        qtd = qtd - qtdSlot
    end

    return true, string.format("+%s stored in backpack.", item.nome or item.id)
end

function Inventario.usarSlot(heroi, slotIdx)
    if not heroi or not heroi.inventario then return false, "Invalid hero." end
    local item = heroi.inventario[slotIdx]
    if not item then return false, "Empty slot!" end
    local permitido, motivo = Inventario.podeUsar(heroi, item)
    if not permitido then
        return false, motivo
    end

    if item.tipo == "arma" then
        local antiga = heroi.arma
        heroi.arma = item
        if antiga and antiga.id and antiga.id ~= "punhos" then
            heroi.inventario[slotIdx] = antiga
        else
            table.remove(heroi.inventario, slotIdx)
        end
        if heroi.recalcularDerivados then heroi:recalcularDerivados(false) end
        return true, string.format("Equipped weapon: %s (+%d Damage)", item.nome, item.bonus or item.dano or 0)

    elseif item.tipo == "armadura" then
        local antiga = heroi.armadura
        heroi.armadura = item
        if antiga and antiga.id and antiga.id ~= "trapos" then
            heroi.inventario[slotIdx] = antiga
        else
            table.remove(heroi.inventario, slotIdx)
        end
        if heroi.recalcularDerivados then heroi:recalcularDerivados(false) end
        local rdArm = item.rd or 0
        local rdTxt = rdArm > 0 and string.format(", RD %d", rdArm) or ""
        return true, string.format("Equipped armor: %s (+%d Defense%s)", item.nome, item.defesa or item.bonus or 0, rdTxt)

    elseif item.tipo == "anel" then
        local antigo = heroi.anel
        heroi.anel = item
        if antigo and antigo.id then
            heroi.inventario[slotIdx] = antigo
        else
            table.remove(heroi.inventario, slotIdx)
        end
        if heroi.recalcularDerivados then heroi:recalcularDerivados(false) end
        return true, string.format("Equipped ring: %s (%s)", item.nome, Itens.descrever(item))

    elseif item.tipo == "pocao" or item.tipo == "buff" or item.tipo == "consumivel" then
        local ok, msg = Itens.aplicarConsumivel(item, heroi)
        if ok then
            if item.qtd and item.qtd > 1 then
                item.qtd = item.qtd - 1
            else
                table.remove(heroi.inventario, slotIdx)
            end
            return true, msg
        end
        return false, msg
    end

    return false, "This item cannot be used directly."
end

function Inventario.remover(heroi, slotIdx, qtd)
    if not heroi or not heroi.inventario or not heroi.inventario[slotIdx] then
        return false, "Invalid slot."
    end
    local item = heroi.inventario[slotIdx]
    qtd = qtd or 1
    local removido = {}
    for k, v in pairs(item) do
        if type(v) ~= "function" then removido[k] = v end
    end
    if item.qtd and item.qtd > qtd then
        item.qtd = item.qtd - qtd
        removido.qtd = qtd
    else
        removido.qtd = item.qtd or 1
        table.remove(heroi.inventario, slotIdx)
    end
    return true, (removido.nome or "Item") .. " removed.", removido
end

function Inventario.estaDentroPainel(mx, my, screenWidth, inventarioAberto)
    local L = Inventario.layout(screenWidth)
    local hTotal = inventarioAberto and L.openH or L.toggleH
    return mx >= L.invX and mx <= L.invX + L.invW and my >= L.invY and my <= L.invY + hTotal
end

function Inventario.obterSlotPorToque(mx, my, screenWidth, inventarioAberto)
    local L = Inventario.layout(screenWidth)

    if mx >= L.invX and mx <= L.invX + L.invW and my >= L.invY and my <= L.invY + L.toggleH then
        return "toggle"
    end

    if inventarioAberto then
        for i = 1, Inventario.MAX_SLOTS do
            local col = (i <= 7) and 1 or 2
            local row = (i <= 7) and i or (i - 7)
            local sx = L.invX + 10 + (col - 1) * (L.colW + L.gapX)
            local sy = L.startY + (row - 1) * (L.slotH + L.gapY)
            if mx >= sx and mx <= sx + L.colW and my >= sy and my <= sy + L.slotH then
                return i
            end
        end
    end

    return nil
end

return Inventario
