-- =========================================================================
-- INVENTARIO.LUA — Gestor de Mochila, Equipamentos e Atalhos (Sistema Bosano)
-- =========================================================================
local Inventario = {}

Inventario.MAX_SLOTS = 12

-- -------------------------------------------------------------------------
-- CONSULTA E VALIDAÇÃO
-- -------------------------------------------------------------------------
function Inventario.obterItem(heroi, slotIdx)
    if not heroi or not heroi.inventario then return nil end
    return heroi.inventario[slotIdx]
end

function Inventario.contar(heroi, itemId)
    if not heroi or not heroi.inventario or not itemId then return 0 end
    local total = 0
    for _, it in ipairs(heroi.inventario) do
        if it.id == itemId then
            total = total + (it.qtd or 1)
        end
    end
    return total
end

-- -------------------------------------------------------------------------
-- ADIÇÃO E EMPILHAMENTO DE ITENS
-- -------------------------------------------------------------------------
function Inventario.adicionar(heroi, item, qtd)
    if not heroi then return false, "Herói inválido." end
    if not item then return false, "Item inválido." end
    heroi.inventario = heroi.inventario or {}
    qtd = math.max(1, qtd or item.qtd or 1)

    -- 1. Tenta empilhar em slots existentes se o item for empilhável
    if item.empilhavel then
        local maxPilha = item.maxPilha or 12
        for _, it in ipairs(heroi.inventario) do
            if it.id == item.id and (it.qtd or 1) < maxPilha then
                local espaco = maxPilha - (it.qtd or 1)
                local transferir = math.min(espaco, qtd)
                it.qtd = (it.qtd or 1) + transferir
                qtd = qtd - transferir
                if qtd <= 0 then
                    return true, string.format("+%s adicionado à pilha.", item.nome or item.id)
                end
            end
        end
    end

    -- 2. Aloca sobras ou itens únicos em novos slots vazios
    while qtd > 0 do
        if #heroi.inventario >= Inventario.MAX_SLOTS then
            return false, "Mochila cheia! Limite de 12 slots atingido."
        end

        local novoItem = {}
        for k, v in pairs(item) do novoItem[k] = v end

        local maxPilha = item.maxPilha or 12
        local qtdSlot = item.empilhavel and math.min(maxPilha, qtd) or 1

        novoItem.qtd = qtdSlot
        table.insert(heroi.inventario, novoItem)
        qtd = qtd - qtdSlot
    end

    return true, string.format("+%s guardado na mochila.", item.nome or item.id)
end

-- -------------------------------------------------------------------------
-- USO, CONSUMO E TROCA DE EQUIPAMENTOS (SWAP)
-- -------------------------------------------------------------------------
function Inventario.usarSlot(heroi, slotIdx)
    if not heroi or not heroi.inventario then
        return false, "Herói inválido."
    end

    local item = heroi.inventario[slotIdx]
    if not item then
        return false, "Slot vazio!"
    end

    -- 1. EQUIPAR ARMA (Troca direta com a arma equipada)
    if item.tipo == "arma" then
        local armaAntiga = heroi.arma or { nome = "Punhos Nus", tipo = "arma", bonus = 0, dano = 0 }
        heroi.arma = item
        heroi.inventario[slotIdx] = armaAntiga

        if heroi.recalcularDerivados then heroi:recalcularDerivados(false) end
        local bonusAtk = item.bonus or item.dano or 0
        return true, string.format("Empunhou: %s (+%d Ataque)", item.nome, bonusAtk)

    -- 2. EQUIPAR ARMADURA (Troca direta com a armadura equipada)
    elseif item.tipo == "armadura" then
        local armaduraAntiga = heroi.armadura or { nome = "Trapos Rasgados", tipo = "armadura", defesa = 0, bonus = 0 }
        heroi.armadura = item
        heroi.inventario[slotIdx] = armaduraAntiga

        if heroi.recalcularDerivados then heroi:recalcularDerivados(false) end
        local bonusDef = item.defesa or item.bonus or 0
        return true, string.format("Vestiu: %s (+%d Defesa)", item.nome, bonusDef)

    -- 3. CONSUMÍVEL OU POÇÃO
    elseif item.tipo == "pocao" or item.tipo == "consumivel" then
        if item.usar then
            local sucesso, msg = item:usar(heroi)
            if sucesso then
                if item.qtd and item.qtd > 1 then
                    item.qtd = item.qtd - 1
                else
                    table.remove(heroi.inventario, slotIdx)
                end
                return true, msg
            else
                return false, msg
            end
        end
    end

    return false, "Este item não pode ser utilizado diretamente."
end

-- -------------------------------------------------------------------------
-- REMOÇÃO MANUAL DE ITENS
-- -------------------------------------------------------------------------
function Inventario.remover(heroi, slotIdx, qtd)
    if not heroi or not heroi.inventario or not heroi.inventario[slotIdx] then
        return false, "Slot inválido."
    end

    local item = heroi.inventario[slotIdx]
    qtd = qtd or 1

    if item.qtd and item.qtd > qtd then
        item.qtd = item.qtd - qtd
        return true, string.format("Removido(s) %d de %s.", qtd, item.nome or item.id)
    else
        table.remove(heroi.inventario, slotIdx)
        return true, string.format("%s descartado.", item.nome or item.id)
    end
end

-- -------------------------------------------------------------------------
-- MAPEAMENTO DE CLIQUES E TOQUES NA TELA
-- -------------------------------------------------------------------------
function Inventario.obterSlotPorToque(mx, my, screenWidth, inventarioAberto)
    local w = screenWidth or love.graphics.getWidth()

    -- Botão Mochila no topo direito da tela (X: w - 120 a w - 20, Y: 52 a 82)
    if mx >= w - 120 and mx <= w - 20 and my >= 52 and my <= 82 then
        return "toggle"
    end

    -- Se o inventário lateral estiver aberto na tela
    if inventarioAberto then
        local painelX = w - 240
        local startY  = 130
        local colW    = 100
        local rowH    = 38
        local gap     = 6

        -- Grade com 2 colunas x 6 linhas (12 slots)
        for i = 1, Inventario.MAX_SLOTS do
            local col = (i - 1) % 2
            local lin = math.floor((i - 1) / 2)

            local sx = painelX + 16 + col * (colW + gap)
            local sy = startY + lin * (rowH + gap)

            if mx >= sx and mx <= sx + colW and my >= sy and my <= sy + rowH then
                return i
            end
        end
    end

    return nil
end

return Inventario