-- =========================================================================
-- BATALHA.LUA — Combate em Turnos Blindado (Sprites 24x24, Itens, Buffs)
-- =========================================================================
local Efeitos    = require("efeitos")
local Inventario = require("inventario")

local Batalha = {
    ativa      = false,
    heroi      = nil,
    inimigos   = {},
    alvoIndex  = 1,
    callbacks  = {},
    menuAberto = "principal", -- "principal", "magias", "itens"
    log        = {},
    turnoHeroi = true,
    animTimer  = 0,
}

function Batalha.iniciar(heroi, tropaInimigos, callbacks)
    Batalha.ativa      = true
    Batalha.heroi      = heroi
    Batalha.inimigos   = tropaInimigos or {}
    Batalha.callbacks  = callbacks or {}
    Batalha.alvoIndex  = 1
    Batalha.menuAberto = "principal"
    Batalha.log        = { string.format("Batalha iniciada contra %d inimigo(s)!", #Batalha.inimigos) }
    Batalha.turnoHeroi = true
    Batalha.animTimer  = 0

    for i, ini in ipairs(Batalha.inimigos) do
        if ini.vivo then Batalha.alvoIndex = i; break end
    end
end

local function adicionarLog(msg)
    if not msg then return end
    table.insert(Batalha.log, msg)
    while #Batalha.log > 5 do table.remove(Batalha.log, 1) end
end

local function atualizarPosicoesTela()
    local w, h = love.graphics.getDimensions()
    local startY, stepY = 105, 112
    for i, ini in ipairs(Batalha.inimigos or {}) do
        local ex = 155
        local ey = startY + (i - 1) * stepY
        local sc = ini.ehBoss and 4 or 3
        local sz = 24 * sc
        ini.emBatalhaTela = true
        ini.screenX = ex - sz / 2 + 12 + sz * 0.5
        ini.screenY = ey + 32 - sz * 0.35
    end
    if Batalha.heroi then
        local hx, hy = w - 270, h * 0.38
        Batalha.heroi.emBatalhaTela = true
        Batalha.heroi.screenX = hx
        Batalha.heroi.screenY = hy - 28
    end
end

local function efeitoDanoNoAlvo(alvo, dano, critico, corCustom)
    if not alvo or not dano or dano <= 0 then return end
    atualizarPosicoesTela()
    local sx = alvo.screenX or 167
    local sy = alvo.screenY or 130
    if Efeitos and Efeitos.dano then
        Efeitos.dano(sx, sy, dano, critico, corCustom, false)
    end
end

local function obterAlvo()
    return Batalha.inimigos[Batalha.alvoIndex]
end

local function todosInimigosMortos()
    for _, ini in ipairs(Batalha.inimigos) do
        if ini.vivo then return false end
    end
    return true
end

local function temBossNaTropa()
    for _, ini in ipairs(Batalha.inimigos) do
        if ini.vivo and ini.ehBoss then return true end
    end
    return false
end

local function proximoAlvoValido(dir)
    local count = #Batalha.inimigos
    if count == 0 then return end
    local idx = Batalha.alvoIndex
    for _ = 1, count do
        idx = idx + dir
        if idx > count then idx = 1 end
        if idx < 1 then idx = count end
        if Batalha.inimigos[idx] and Batalha.inimigos[idx].vivo then
            Batalha.alvoIndex = idx
            return
        end
    end
end

local function listarConsumiveisBatalha()
    local lista = {}
    for slot, it in ipairs(Batalha.heroi.inventario or {}) do
        if it.tipo == "pocao" or it.tipo == "buff" or it.tipo == "consumivel" then
            table.insert(lista, { slot = slot, item = it })
        end
    end
    return lista
end

local function finalizarTurnoHeroi()
    if todosInimigosMortos() then
        Batalha.ativa = false
        if Batalha.callbacks.onVitoria then Batalha.callbacks.onVitoria() end
        return
    end

    -- Turno dos inimigos
    for _, ini in ipairs(Batalha.inimigos) do
        if ini.vivo and Batalha.heroi.vivo then
            if ini.paralisado then
                ini.paralisado = false
                adicionarLog(ini.nome .. " está congelado e perdeu o turno!")
            elseif ini.confuso and math.random(1, 2) == 1 then
                ini.confuso = false
                local autoDmg = math.max(2, math.floor(ini:getPodanza()))
                ini:receberDano(autoDmg)
                adicionarLog(string.format("%s confuso acertou a si mesmo (-%d HP)!", ini.nome, autoDmg))
            else
                ini.confuso = false
                local usouMagia = false
                if ini.magias and #ini.magias > 0 and (ini.mana or 0) > 0 then
                    local mag = ini.magias[math.random(1, #ini.magias)]
                    if ini.mana >= mag.custo and math.random(100) <= (mag.chanceUso or 40) then
                        ini.mana = ini.mana - mag.custo
                        if mag.tipo == "cura" then
                            ini.hp = math.min(ini.maxHp, ini.hp + mag.potencia)
                            adicionarLog(string.format("%s usou %s (+%d HP)!", ini.nome, mag.nome, mag.potencia))
                        elseif mag.tipo == "cura_aliado" then
                            -- Cura o aliado mais ferido do bando
                            local ferido = ini
                            for _, ali in ipairs(Batalha.inimigos) do
                                if ali.vivo and (ali.hp / ali.maxHp) < (ferido.hp / ferido.maxHp) then ferido = ali end
                            end
                            ferido.hp = math.min(ferido.maxHp, ferido.hp + mag.potencia)
                            adicionarLog(string.format("%s reparou %s (+%d HP)!", ini.nome, ferido.nome, mag.potencia))
                        else
                            local dmg = math.max(1, mag.potencia - math.floor(Batalha.heroi:getArmanza() / 2))
                            Batalha.heroi:receberDano(dmg)
                            efeitoDanoNoAlvo(Batalha.heroi, dmg, false, { 1.0, 0.35, 0.30 })
                            adicionarLog(string.format("%s conjurou %s (-%d HP)!", ini.nome, mag.nome, dmg))
                            if Efeitos and Efeitos.shake then Efeitos.shake(4, 0.18) end
                        end
                        usouMagia = true
                    end
                end

                if not usouMagia then
                    local dano = ini:atacar(Batalha.heroi)
                    efeitoDanoNoAlvo(Batalha.heroi, dano, false, { 1.0, 0.28, 0.24 })
                    adicionarLog(string.format("%s atacou (-%d HP)!", ini.nome, dano))
                    if Efeitos and Efeitos.shake then Efeitos.shake(3, 0.14) end
                end
            end

            if not Batalha.heroi.vivo then
                Batalha.ativa = false
                if Batalha.callbacks.onDerrota then Batalha.callbacks.onDerrota() end
                return
            end
        end
    end

    if todosInimigosMortos() then
        Batalha.ativa = false
        if Batalha.callbacks.onVitoria then Batalha.callbacks.onVitoria() end
        return
    end

    if not obterAlvo() or not obterAlvo().vivo then proximoAlvoValido(1) end

    -- Tick de buffs e regeneração do herói
    if Batalha.heroi.tickCombate then
        for _, m in ipairs(Batalha.heroi:tickCombate()) do adicionarLog(m) end
    end

    Batalha.turnoHeroi = true
end

local function heroiAtacar(usarFeat)
    local alvo = obterAlvo()
    if not alvo or not alvo.vivo then return end

    if usarFeat then
        if (Batalha.heroi.feats or 0) <= 0 then
            adicionarLog("Sem Feats disponíveis!")
            return
        end
        Batalha.heroi.feats = Batalha.heroi.feats - 1
        Batalha.heroi.featsArmados = (Batalha.heroi.featsArmados or 0) + 1
    end

    local dano = Batalha.heroi:atacar(alvo)
    if dano == 0 then
        adicionarLog("Seu golpe errou ou foi totalmente bloqueado!")
    else
        efeitoDanoNoAlvo(alvo, dano, usarFeat, usarFeat and { 1.0, 0.92, 0.25 } or { 1.0, 0.28, 0.24 })
        adicionarLog(string.format("Você acertou %s (-%d HP)!", alvo.nome, dano))
    end
    if not alvo.vivo then
        adicionarLog(alvo.nome .. " foi derrotado!")
        proximoAlvoValido(1)
    end
    Batalha.turnoHeroi = false
    finalizarTurnoHeroi()
end

local function heroiLancarMagia(idMagia)
    atualizarPosicoesTela()
    local alvo = obterAlvo()
    local hpAntes = {}
    for idx, mob in ipairs(Batalha.inimigos or {}) do
        hpAntes[idx] = mob.hp or 0
    end
    local infoMag = Batalha.heroi.MAGIAS_POR_NIVEL and Batalha.heroi.MAGIAS_POR_NIVEL[idMagia]
    local ok, msg = Batalha.heroi:lancarMagia(idMagia, Batalha.inimigos, alvo)
    adicionarLog(msg)
    if ok then
        if infoMag and (infoMag.tipo == "dano_fogo" or idMagia == "boladefogayn") then
            if alvo and Efeitos and Efeitos.fogoPixelado then
                Efeitos.fogoPixelado(alvo.screenX or 167, alvo.screenY or 130, false)
            end
        elseif infoMag and (infoMag.tipo == "controle" or idMagia == "congelayn" or idMagia == "blizzardayn") then
            for idx, mob in ipairs(Batalha.inimigos or {}) do
                if (hpAntes[idx] or 0) > (mob.hp or 0) and Efeitos and Efeitos.geloPixelado then
                    Efeitos.geloPixelado(mob.screenX or 167, mob.screenY or 130, false)
                end
            end
        end
        for idx, mob in ipairs(Batalha.inimigos or {}) do
            local diff = (hpAntes[idx] or 0) - (mob.hp or 0)
            if diff > 0 then
                efeitoDanoNoAlvo(mob, diff, infoMag and infoMag.tipo == "dano_fogo", { 1.0, 0.35, 0.25 })
            end
        end
        Batalha.menuAberto = "principal"
        if not alvo or not alvo.vivo then proximoAlvoValido(1) end
        Batalha.turnoHeroi = false
        finalizarTurnoHeroi()
    end
end

local function heroiUsarItem(slot)
    local ok, msg = Inventario.usarSlot(Batalha.heroi, slot)
    adicionarLog(msg)
    if ok then
        Batalha.menuAberto = "principal"
        Batalha.turnoHeroi = false
        finalizarTurnoHeroi()
    end
end

local function tentarFugir()
    if temBossNaTropa() then
        adicionarLog("Impossível fugir de um Chefe!")
        return
    end
    local chance = math.min(85, 45 + (Batalha.heroi:getHazanza() * 8))
    if math.random(100) <= chance then
        Batalha.ativa = false
        if Batalha.callbacks.onFuga then Batalha.callbacks.onFuga() end
    else
        adicionarLog("Falha ao tentar escapar!")
        Batalha.turnoHeroi = false
        finalizarTurnoHeroi()
    end
end

local function listarMagiasHeroi(heroi)
    local lista = {}
    for id, m in pairs(heroi.MAGIAS_POR_NIVEL or {}) do
        if (heroi.nivel or 1) >= m.nivel then
            table.insert(lista, { id = id, nome = m.nome, custo = m.custo })
        end
    end
    table.sort(lista, function(a, b) return a.custo < b.custo end)
    return lista
end

function Batalha.update(dt)
    Batalha.animTimer = Batalha.animTimer + dt
end

function Batalha.keypressed(key, heroi)
    if not Batalha.ativa or not Batalha.turnoHeroi then return end

    if key == "up" or key == "w" then proximoAlvoValido(-1); return
    elseif key == "down" or key == "s" then proximoAlvoValido(1); return end

    if Batalha.menuAberto == "principal" then
        if key == "1" then
            heroiAtacar(false)
        elseif key == "2" then
            heroiAtacar(true)
        elseif key == "3" then
            if heroi.podeMagia or (heroi.vantagens and heroi.vantagens.mago) then
                Batalha.menuAberto = "magias"
            else
                adicionarLog("Sem Magia — confie no seu aço!")
            end
        elseif key == "4" then
            if #listarConsumiveisBatalha() == 0 then
                adicionarLog("Nenhuma poção ou buff na mochila!")
            else
                Batalha.menuAberto = "itens"
            end
        elseif key == "5" then
            tentarFugir()
        end
    elseif Batalha.menuAberto == "magias" then
        if key == "escape" or key == "backspace" then Batalha.menuAberto = "principal"; return end
        local num = tonumber(key)
        local magias = listarMagiasHeroi(heroi)
        if num and magias[num] then heroiLancarMagia(magias[num].id) end
    elseif Batalha.menuAberto == "itens" then
        if key == "escape" or key == "backspace" then Batalha.menuAberto = "principal"; return end
        local num = tonumber(key)
        local itens = listarConsumiveisBatalha()
        if num and itens[num] then heroiUsarItem(itens[num].slot) end
    end
end

function Batalha.mousepressed(mx, my, button, heroi)
    if not Batalha.ativa or not Batalha.turnoHeroi or button ~= 1 then return end
    local w, h = love.graphics.getDimensions()

    -- Seleção de alvo no bando
    local startY, stepY = 105, 112
    for i, ini in ipairs(Batalha.inimigos) do
        if ini.vivo then
            local ey = startY + (i - 1) * stepY
            if mx >= 120 and mx <= 440 and my >= ey - 10 and my <= ey + 82 then
                Batalha.alvoIndex = i
                return
            end
        end
    end

    local barY = h - 165
    if Batalha.menuAberto == "principal" then
        local btns = {
            { x = 36,  y = barY + 18, w = 135, h = 46, fn = function() heroiAtacar(false) end },
            { x = 180, y = barY + 18, w = 145, h = 46, fn = function() heroiAtacar(true) end },
            { x = 334, y = barY + 18, w = 125, h = 46, fn = function()
                if heroi.podeMagia or (heroi.vantagens and heroi.vantagens.mago) then Batalha.menuAberto = "magias"
                else adicionarLog("Sem Magia — confie no seu aço!") end
            end },
            { x = 36,  y = barY + 74, w = 210, h = 46, fn = function()
                if #listarConsumiveisBatalha() == 0 then adicionarLog("Nenhuma poção/buff na mochila!")
                else Batalha.menuAberto = "itens" end
            end },
            { x = 254, y = barY + 74, w = 205, h = 46, fn = tentarFugir },
        }
        for _, b in ipairs(btns) do
            if mx >= b.x and mx <= b.x + b.w and my >= b.y and my <= b.y + b.h then
                b.fn(); return
            end
        end
    elseif Batalha.menuAberto == "magias" then
        local magias = listarMagiasHeroi(heroi)
        for i, m in ipairs(magias) do
            if i <= 6 then
                local col = (i <= 3) and 1 or 2
                local row = (i <= 3) and i or (i - 3)
                local bx = 38 + (col - 1) * 215
                local by = barY + 38 + (row - 1) * 28
                if mx >= bx and mx <= bx + 205 and my >= by and my <= by + 24 then
                    heroiLancarMagia(m.id); return
                end
            end
        end
    elseif Batalha.menuAberto == "itens" then
        local itens = listarConsumiveisBatalha()
        for i, it in ipairs(itens) do
            if i <= 6 then
                local col = (i <= 3) and 1 or 2
                local row = (i <= 3) and i or (i - 3)
                local bx = 38 + (col - 1) * 215
                local by = barY + 38 + (row - 1) * 28
                if mx >= bx and mx <= bx + 205 and my >= by and my <= by + 24 then
                    heroiUsarItem(it.slot); return
                end
            end
        end
    end
end

function Batalha.draw(w, h, heroi, sprites)
    local UI = require("ui_wizardry")
    local P = UI.PALETA
    atualizarPosicoesTela()

    UI.painel(15, 15, w - 30, h - 30, P.painelEscuro, true)

    -- Inimigos à esquerda (24x24 @ 3x = 72x72, Chefe @ 4x = 96x96)
    local startY, stepY = 105, 112
    for i, ini in ipairs(Batalha.inimigos) do
        if ini.vivo then
            local ex = 155
            local ey = startY + (i - 1) * stepY
            local isAlvo = (i == Batalha.alvoIndex)

            if isAlvo then
                local pulse = math.sin(Batalha.animTimer * 8) * 4
                love.graphics.setColor(1, 0.85, 0.2, 1)
                love.graphics.polygon("fill", ex + 82 + pulse, ey + 28, ex + 70 + pulse, ey + 20, ex + 70 + pulse, ey + 36)
            end

            local spr = sprites and (sprites[ini.sprite] or sprites.slime)
            local sc = ini.ehBoss and 4 or 3
            local sz = 24 * sc
            if spr then
                love.graphics.setColor(1, 1, 1, 1)
                love.graphics.draw(spr, ex - sz / 2 + 12, ey + 32 - sz / 2, 0, sc, sc)
            end

            UI.printSombra(ini.nome, ex + 96, ey + 10, nil, nil, isAlvo and P.ouro or P.pergaminho)

            UI.barra(ex + 96, ey + 32, 150, 10, ini.hp, ini.maxHp, ini.ehBoss and { 0.90, 0.55, 0.16 } or { 0.78, 0.22, 0.22 })
            UI.printSombra(string.format("%d/%d HP", ini.hp or 0, ini.maxHp or 1), ex + 96, ey + 46, nil, nil, P.cinza)
        end
    end

    UI.printSombra("[SETAS CIMA/BAIXO ou CLIQUE] Escolher Alvo", 36, h - 192, nil, nil, P.ouro)

    -- Herói à direita (24x24 @ 4x = 96x96)
    local hx, hy = w - 270, h * 0.38
    local sprH = sprites and (sprites[heroi.sprite] or sprites.guerreiro_1)
    if sprH then
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(sprH, hx - 48, hy - 68, 0, 4, 4)
    end

    UI.printSombra(heroi.nome .. " (" .. (heroi.classe or "Herói") .. ")", hx - 130, hy + 36, 260, "center", P.ouro)

    UI.barra(hx - 90, hy + 58, 180, 10, heroi.hp, heroi.maxHp, { 0.24, 0.76, 0.32 })

    UI.printSombra(string.format("HP: %d/%d  |  MP: %d/%d", heroi.hp or 0, heroi.maxHp or 1, heroi.mana or 0, heroi.maxMana or 0),
        hx - 130, hy + 74, 260, "center", P.pergaminho)
    UI.printSombra(string.format("FEATS: %d/%d", heroi.feats or 0, heroi.maxFeats or 1),
        hx - 130, hy + 94, 260, "center", P.ouro)

    local buffs = {}
    if (heroi.turnosPodanza or 0) > 0 then table.insert(buffs, "+" .. heroi.buffPodanza .. " POD(" .. heroi.turnosPodanza .. "t)") end
    if (heroi.turnosArmadura or 0) > 0 then table.insert(buffs, "Escudo(" .. heroi.turnosArmadura .. "t)") end
    if (heroi.turnosFuria or 0) > 0 then table.insert(buffs, "Fúria(" .. heroi.turnosFuria .. "t)") end
    if (heroi.turnosRegen or 0) > 0 then table.insert(buffs, "Regen(" .. heroi.turnosRegen .. "t)") end
    if #buffs > 0 then
        UI.printSombra(table.concat(buffs, " | "), hx - 150, hy + 114, 300, "center", P.verdeOk)
    end

    -- Painel inferior estilo Wizardry
    local barY = h - 165
    UI.painel(24, barY, w - 48, 140, P.painel, true)

    if Batalha.menuAberto == "principal" then
        UI.botao(36,  barY + 18, 135, 46, "[1] Atacar", P.btnCriar)
        UI.botao(180, barY + 18, 145, 46, string.format("[2] Feat (%d)", heroi.feats or 0),
            (heroi.feats or 0) > 0 and P.btnOuro or P.btnNeutro, nil, (heroi.feats or 0) <= 0)
        local podeM = heroi.podeMagia or (heroi.vantagens and heroi.vantagens.mago)
        UI.botao(334, barY + 18, 125, 46, "[3] Magias", podeM and P.btnEscolher or P.btnNeutro, nil, not podeM)
        UI.botao(36,  barY + 74, 210, 46, "[4] Poções & Buffs", P.btnJogar)
        UI.botao(254, barY + 74, 205, 46, temBossNaTropa() and "[5] Chefe (Sem Fuga)" or "[5] Fugir",
            temBossNaTropa() and P.btnVoltar or P.btnNeutro, nil, temBossNaTropa())
    elseif Batalha.menuAberto == "magias" then
        UI.printSombra("MAGIAS [1-6 ou Clique]  (ESC volta):", 38, barY + 12, nil, nil, P.ouro)
        for i, m in ipairs(listarMagiasHeroi(heroi)) do
            if i <= 6 then
                local col = (i <= 3) and 1 or 2
                local row = (i <= 3) and i or (i - 3)
                local temMp = (heroi.mana or 0) >= m.custo
                UI.printSombra(string.format("[%d] %s (%d MP)", i, m.nome, m.custo),
                    38 + (col - 1) * 215, barY + 38 + (row - 1) * 28, nil, nil, temMp and P.ciano or P.cinzaDesat)
            end
        end
    elseif Batalha.menuAberto == "itens" then
        UI.printSombra("POÇÕES & BUFFS [1-6 ou Clique]  (ESC volta):", 38, barY + 12, nil, nil, P.verdeOk)
        for i, it in ipairs(listarConsumiveisBatalha()) do
            if i <= 6 then
                local col = (i <= 3) and 1 or 2
                local row = (i <= 3) and i or (i - 3)
                UI.printSombra(string.format("[%d] %s x%d", i, it.item.nome, it.item.qtd or 1),
                    38 + (col - 1) * 215, barY + 38 + (row - 1) * 28, nil, nil, P.pergaminho)
            end
        end
    end

    if Efeitos and Efeitos.draw then
        local sx, sy = (Efeitos.getShakeOffset and Efeitos.getShakeOffset()) or 0, 0
        love.graphics.push()
        love.graphics.translate(sx, sy)
        Efeitos.draw()
        love.graphics.pop()
    end

    -- Log de batalha
    local logX = 480
    for i, msg in ipairs(Batalha.log) do
        UI.printSombra(msg, logX, barY + 16 + (i - 1) * 22, w - logX - 40, "left", P.pergaminho)
    end
    love.graphics.setColor(1, 1, 1, 1)
end

return Batalha
