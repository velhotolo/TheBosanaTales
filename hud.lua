-- hud.lua
local HUD = {}

local function drawBar(x, y, width, current, maxVal, color)
    love.graphics.setColor(0.15, 0.15, 0.15, 0.85)
    love.graphics.rectangle("fill", x - width / 2, y, width, 5)
    love.graphics.setColor(color)
    love.graphics.rectangle("fill", x - width / 2, y, width * math.max(0, (current or 0) / math.max(1, (maxVal or 1))), 5)
end

local function drawMinimap(w, h, map, hero, currentFloor, totalFloors)
    if type(w) == "table" then
        totalFloors  = hero
        currentFloor = map
        hero         = h
        map          = w
        w, h         = love.graphics.getDimensions()
    else
        w = w or love.graphics.getWidth()
        h = h or love.graphics.getHeight()
    end

    local grid = (map and map.mapa) or map
    if not grid or type(grid) ~= "table" or #grid == 0 or not grid[1] then return end

    local rows = #grid
    local cols = #grid[1]
    if not cols or cols == 0 then return end

    local cell, pad = 10, 12
    local boxW = cols * cell + pad * 2
    local boxH = rows * cell + pad * 2 + 22
    local x0, y0 = w - boxW - 15, h - boxH - 15

    love.graphics.setColor(0.08, 0.09, 0.13, 0.90)
    love.graphics.rectangle("fill", x0, y0, boxW, boxH, 6, 6)
    love.graphics.setColor(0.30, 0.35, 0.45)
    love.graphics.rectangle("line", x0, y0, boxW, boxH, 6, 6)

    love.graphics.setColor(0.45, 0.90, 1)
    local curF = currentFloor or 1
    local totF = totalFloors or 1
    local title = (curF < totF) and "MAPA (Ciano = Escada)" or "MAPA (Sala do Chefe!)"
    love.graphics.print(title, x0 + pad, y0 + 6)

    local ox, oy = x0 + pad, y0 + 26
    local pulse = (math.floor(love.timer.getTime() * 4) % 2 == 0)

    for gy = 1, rows do
        for gx = 1, cols do
            local tile = grid[gy][gx]
            local px, py = ox + (gx - 1) * cell, oy + (gy - 1) * cell

            if tile == 3 then 
                love.graphics.setColor(0.28, 0.30, 0.36)
            elseif tile == 4 then 
                love.graphics.setColor(pulse and { 0.2, 1, 1 } or { 0.1, 0.55, 0.65 })
            elseif tile == 2 then 
                love.graphics.setColor(0.18, 0.20, 0.24)
            else 
                love.graphics.setColor(0.12, 0.18, 0.14) 
            end
            love.graphics.rectangle("fill", px, py, cell - 1, cell - 1)

            if hero and gx == hero.x and gy == hero.y and hero.vivo then
                love.graphics.setColor(0.30, 0.75, 1)
                love.graphics.rectangle("fill", px + 1, py + 1, cell - 3, cell - 3)
            end
        end
    end
end

function HUD.draw(hero, floor, floors, currentFloor, combatLog, inventoryOpen)
    if not hero then return end
    local w, h = love.graphics.getDimensions()

    -- 1. Painel de Status (Canto Superior Esquerdo)
    love.graphics.setColor(0.10, 0.11, 0.15, 0.92)
    love.graphics.rectangle("fill", 15, 15, 390, 158, 6, 6)
    love.graphics.setColor(0.6, 0.9, 0.6)
    love.graphics.print((hero.nome or "Herói") .. " (Lv." .. (hero.nivel or 1) .. ") | " .. (floor and floor.nome or ""), 26, 22)
    love.graphics.setColor(0.95, 0.95, 0.95)
    love.graphics.print(string.format("HP: %d/%d   Mana: %d/%d   Feats: %d/%d",
        hero.hp or 10, hero.maxHp or 10,
        hero.mana or 0, hero.maxMana or 0,
        hero.feats or 0, hero.maxFeats or 0
    ), 26, 44)

    drawBar(210, 65, 360, hero.hp, hero.maxHp, { 0.85, 0.2, 0.25 })
    love.graphics.print(string.format("Pod: %d | Haz: %d | Arm: %d | XP: %d/%d",
        hero.podanza or 1, hero.hazanza or 1, hero.armanza or 1, hero.xp or 0, hero.xpProximo or 250), 26, 78)

    local arma = hero.arma or { nome = "Desarmado", bonus = 0 }
    love.graphics.setColor(0.95, 0.85, 0.45)
    love.graphics.print("Weapon: " .. (arma.nome or "Desarmado") .. " (+" .. (arma.bonus or 0) .. " Pod)", 26, 102)
    love.graphics.setColor(0.65, 0.72, 0.82)
    love.graphics.print("[F5] Salvar  |  [F9] Carregar  |  [M] Menu", 26, 124)

    -- 2. Mochila / Inventário Touch (12 Slots em 2 Colunas de 6)
    local invW = 280
    local invX = w - invW - 15
    local invY = 15
    local invH = inventoryOpen and 280 or 40

    love.graphics.setColor(0.10, 0.11, 0.15, 0.92)
    love.graphics.rectangle("fill", invX, invY, invW, invH, 6, 6)
    love.graphics.setColor(0.24, 0.28, 0.38)
    love.graphics.rectangle("line", invX, invY, invW, invH, 6, 6)

    -- Botão/Título de toque para abrir e fechar a mochila
    love.graphics.setColor(0.5, 0.9, 0.5)
    love.graphics.print(inventoryOpen and "MOCHILA (12 SLOTS) [-]" or "MOCHILA [I] [+]", invX + 14, invY + 12)

    if inventoryOpen then
        local invList = hero.inventario or {}
        local colW = 125
        local slotH = 32
        local startY = invY + 44
        local mx, my = love.mouse.getPosition()

        for i = 1, 12 do
            local col = (i <= 6) and 1 or 2
            local row = (i <= 6) and i or (i - 6)
            local sx = invX + 10 + (col - 1) * (colW + 10)
            local sy = startY + (row - 1) * (slotH + 6)
            local item = invList[i]

            -- Efeito de hover / toque sobre o botão
            local emCima = (mx >= sx and mx <= sx + colW and my >= sy and my <= sy + slotH)
            if emCima then
                love.graphics.setColor(0.25, 0.32, 0.42, 0.95)
            else
                love.graphics.setColor(0.16, 0.18, 0.24, 0.90)
            end
            love.graphics.rectangle("fill", sx, sy, colW, slotH, 4, 4)

            -- Borda do slot
            love.graphics.setColor(emCima and { 0.4, 0.8, 0.5 } or { 0.25, 0.28, 0.36 })
            love.graphics.rectangle("line", sx, sy, colW, slotH, 4, 4)

            if item then
                local qtdStr = (item.qtd and item.qtd > 1) and (" x" .. item.qtd) or ""
                local nomeCurto = item.nome or "Item"
                if #nomeCurto > 10 then nomeCurto = nomeCurto:sub(1, 9) .. "." end

                love.graphics.setColor(0.95, 0.95, 0.95)
                love.graphics.print(string.format("[%d] %s%s", i, nomeCurto, qtdStr), sx + 6, sy + 8)
            else
                love.graphics.setColor(0.35, 0.38, 0.45)
                love.graphics.print(string.format("[%d] ---", i), sx + 6, sy + 8)
            end
        end
    end

    -- 3. Combat Log (Canto Inferior Esquerdo)
    love.graphics.setColor(0.10, 0.11, 0.15, 0.88)
    love.graphics.rectangle("fill", 15, h - 142, 580, 128, 6, 6)
    for i, msg in ipairs(combatLog or {}) do
        love.graphics.setColor(0.85, 0.92, 0.85)
        love.graphics.print(msg, 26, h - 134 + (i - 1) * 20)
    end

    -- 4. Minimapa (Canto Inferior Direito)
    if floor and floor.mapa then
        drawMinimap(w, h, floor.mapa, hero, currentFloor, #floors)
    end
end

return HUD