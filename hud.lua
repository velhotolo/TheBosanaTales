-- =========================================================================
-- HUD.LUA — Status Panel, Equipment, Backpack (14 slots), and Minimap
--           Styled in classic Wizardry aesthetic (ui_wizardry.lua)
-- =========================================================================
local Inventario = require("inventario")
local UI         = require("ui_wizardry")
local P          = UI.PALETA

local HUD = {}

local function drawMinimap(w, h, andar, hero, currentFloor, totalFloors)
    local grid = andar and andar.mapa
    if not grid or #grid == 0 or not grid[1] then return end
    local rows, cols = #grid, #grid[1]
    local cell, pad = 10, 12
    local title = (currentFloor == 0) and "VILLAGE (Cyan = Ruins)"
        or (currentFloor < totalFloors and "MAP (Cyan = Stairs)" or "MAP (Act Boss)")
    local boxW = math.max(cols * cell, love.graphics.getFont():getWidth(title)) + pad * 2
    local boxH = rows * cell + pad * 2 + 26
    local x0, y0 = w - boxW - 15, h - boxH - 15

    UI.painel(x0, y0, boxW, boxH, P.painelEscuro, true)

    UI.printSombra(title, x0 + pad, y0 + 6, nil, nil, P.ouro)

    local ox, oy = x0 + pad, y0 + 28
    local pulse = (math.floor(love.timer.getTime() * 4) % 2 == 0)
    local ehEsgoto = (andar.tema == "lodo")

    for gy = 1, rows do
        for gx = 1, cols do
            local tile = grid[gy][gx]
            local px, py = ox + (gx - 1) * cell, oy + (gy - 1) * cell
            if tile == 3 then
                love.graphics.setColor(ehEsgoto and { 0.24, 0.23, 0.19 } or { 0.34, 0.31, 0.28 })
            elseif tile == 4 or tile == 6 then
                love.graphics.setColor(pulse and { 0.2, 1, 1 } or { 0.1, 0.55, 0.65 })
            elseif tile == 5 then
                love.graphics.setColor(0.25, 0.72, 0.98)
            elseif tile == 2 then
                love.graphics.setColor(ehEsgoto and { 0.18, 0.19, 0.12 } or { 0.32, 0.27, 0.20 })
            else
                love.graphics.setColor(ehEsgoto and { 0.13, 0.15, 0.10 } or { 0.15, 0.22, 0.15 })
            end
            love.graphics.rectangle("fill", px, py, cell - 1, cell - 1)

            if hero and gx == hero.x and gy == hero.y and hero.vivo then
                love.graphics.setColor(1, 0.85, 0.25)
                love.graphics.rectangle("fill", px + 1, py + 1, cell - 3, cell - 3)
            end
        end
    end

    for _, n in ipairs(andar.npcs or {}) do
        local px, py = ox + (n.x - 1) * cell, oy + (n.y - 1) * cell
        love.graphics.setColor(n.ehLoja and { 0.35, 0.95, 0.45 } or { 0.95, 0.65, 1.0 })
        love.graphics.rectangle("fill", px + 2, py + 2, cell - 5, cell - 5)
    end
end

function HUD.draw(hero, andar, totalFloors, currentFloor, combatLog, inventoryOpen)
    if not hero then return end
    local w, h = love.graphics.getDimensions()

    -- 1. Status Panel (Top Left — laid out for 15px font)
    UI.painel(15, 15, 495, 206, P.painel, true)

    UI.printSombra(string.format("%s (Lv.%d) | %s", hero.nome or "Hero", hero.nivel or 1, andar and andar.nome or ""),
        26, 22, 472, "left", P.ouro)

    UI.printSombra(string.format("HP: %d/%d  |  MP: %d/%d  |  Feats: %d/%d  |  %dG",
        hero.hp or 0, hero.maxHp or 1, hero.mana or 0, hero.maxMana or 0,
        hero.feats or 0, hero.maxFeats or 1, hero.ouro or 0), 26, 46, 472, "left", P.pergaminho)

    UI.barra(26, 70, 472, 10, hero.hp, hero.maxHp, { 0.78, 0.22, 0.22 })

    UI.printSombra(string.format("Pod: %d  |  Haz: %d  |  Arm: %d  |  XP: %d/%d",
        hero:getPodanza(), hero:getHazanza(), hero:getArmanza(), hero.xp or 0, hero.xpProximo or 250),
        26, 88, 472, "left", P.pergaminho)

    local arma     = hero.arma or { nome = "Unarmed", bonus = 0 }
    local armadura = hero.armadura or { nome = "Rags", defesa = 0 }
    local anelNome = (hero.anel and hero.anel.nome) or "None"
    UI.printSombra(string.format("Weapon: %s (+%d)", arma.nome or "Unarmed", arma.bonus or 0),
        26, 112, 325, "left", P.ouroBrilho)
    local rdArm = armadura.rd or 0
    local rdTxt = rdArm > 0 and string.format(", RD %d", rdArm) or ""
    UI.printSombra(string.format("Armor: %s (+%d%s)", armadura.nome or "Rags", armadura.defesa or armadura.bonus or 0, rdTxt),
        26, 134, 325, "left", P.ouroBrilho)
    UI.printSombra("Ring: " .. anelNome, 26, 156, 325, "left", P.ciano)

    UI.printSombra("[F5] Save | [F9] Load | [M] Menu | [E] Interact", 26, 188, 472, "left", P.cinza)

    -- 2. Backpack (14 slots)
    local L = Inventario.layout(w)
    local invH = inventoryOpen and L.openH or L.toggleH
    UI.painel(L.invX, L.invY, L.invW, invH, P.painel, true)
    UI.printSombra(inventoryOpen and "BACKPACK (14 SLOTS) [-]" or "BACKPACK [I] [+]", L.invX + 12, L.invY + 10, nil, nil, P.ouro)

    if inventoryOpen then
        local invList = hero.inventario or {}
        local mx, my = love.mouse.getPosition()
        for i = 1, Inventario.MAX_SLOTS do
            local col = (i <= 7) and 1 or 2
            local row = (i <= 7) and i or (i - 7)
            local sx = L.invX + 10 + (col - 1) * (L.colW + L.gapX)
            local sy = L.startY + (row - 1) * (L.slotH + L.gapY)
            local item = invList[i]
            local hover = (mx >= sx and mx <= sx + L.colW and my >= sy and my <= sy + L.slotH)

            love.graphics.setColor(hover and { 0.24, 0.22, 0.28 } or { 0.10, 0.09, 0.12 })
            love.graphics.rectangle("fill", sx, sy, L.colW, L.slotH)
            love.graphics.setColor(hover and P.ouro or { 0.36, 0.32, 0.26 })
            love.graphics.rectangle("line", sx, sy, L.colW, L.slotH)

            if item then
                local qtdStr = (item.qtd and item.qtd > 1) and (" x" .. item.qtd) or ""
                local nome = item.nome or "Item"
                if #nome > 11 then nome = nome:sub(1, 10) .. "." end
                UI.printSombra(string.format("[%d] %s%s", i, nome, qtdStr), sx + 6, sy + 9, nil, nil, P.pergaminho)
            else
                UI.printSombra(string.format("[%d] ---", i), sx + 6, sy + 9, nil, nil, P.cinzaDesat)
            end
        end
    end

    -- 3. Adventure Log (Bottom Left)
    UI.painel(15, h - 156, 650, 141, P.painelEscuro, true)
    for i, msg in ipairs(combatLog or {}) do
        UI.printSombra(msg, 26, h - 147 + (i - 1) * 21, 628, "left", P.pergaminho)
    end

    -- 4. Minimap (Bottom Right)
    drawMinimap(w, h, andar, hero, currentFloor, totalFloors)
    love.graphics.setColor(1, 1, 1, 1)
end

return HUD
