-- =========================================================================
-- BATALHA.LUA — Sistema de Combate em Turnos (The Bosana Tales)
-- =========================================================================
local Efeitos = require("efeitos")

local Batalha = {
    ativa = false,
    heroi = nil,
    inimigos = {},
    alvoIndex = 1,
    callbacks = {},
    menuAberto = "principal", -- "principal", "magias"
    log = {},
    turnoHeroi = true,
    animTimer = 0,
    alvoAnimX = 0
}

-- -------------------------------------------------------------------------
-- INICIALIZAÇÃO DO ENCONTRO
-- -------------------------------------------------------------------------
function Batalha.iniciar(heroi, tropaInimigos, callbacks)
    Batalha.ativa = true
    Batalha.heroi = heroi
    Batalha.inimigos = tropaInimigos or {}
    Batalha.callbacks = callbacks or {}
    Batalha.alvoIndex = 1
    Batalha.menuAberto = "principal"
    Batalha.log = { string.format("Batalha iniciada contra bando de %d monstros!", #Batalha.inimigos) }
    Batalha.turnoHeroi = true
    Batalha.animTimer = 0

    -- Garante primeiro alvo vivo selecionado
    for i, ini in ipairs(Batalha.inimigos) do
        if ini.vivo then
            Batalha.alvoIndex = i
            break
        end
    end
end

local function adicionarLog(msg)
    if not msg then return end
    table.insert(Batalha.log, msg)
    if #Batalha.log > 5 then
        table.remove(Batalha.log, 1)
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

-- -------------------------------------------------------------------------
-- TURNO DOS INIMIGOS
-- -------------------------------------------------------------------------
local function executarTurnoInimigos()
    if todosInimigosMortos() then
        Batalha.ativa = false
        if Batalha.callbacks.onVitoria then Batalha.callbacks.onVitoria() end
        return
    end

    for _, ini in ipairs(Batalha.inimigos) do
        if ini.vivo and Batalha.heroi.vivo then
            -- Inimigo tenta usar magia ou ataca
            local usouMagia = false
            if ini.magias and #ini.magias > 0 and ini.mana and ini.mana > 0 then
                local mag = ini.magias[math.random(1, #ini.magias)]
                if ini.mana >= mag.custo and math.random(100) <= (mag.chanceUso or 40) then
                    ini.mana = ini.mana - mag.custo
                    if mag.tipo == "cura" then
                        ini.hp = math.min(ini.maxHp, ini.hp + mag.potencia)
                        adicionarLog(string.format("%s usou %s e curou +%d HP!", ini.nome, mag.nome, mag.potencia))
                    else
                        local dmg = math.max(1, mag.potencia - math.floor((Batalha.heroi.armanza or 1) / 2))
                        Batalha.heroi:receberDano(dmg)
                        adicionarLog(string.format("%s conjurou %s causando %d de dano!", ini.nome, mag.nome, dmg))
                        if Efeitos and Efeitos.shake then Efeitos.shake(4, 0.2) end
                    end
                    usouMagia = true
                end
            end

            if not usouMagia then
                local danoCausado = ini:atacar(Batalha.heroi)
                adicionarLog(string.format("%s atacou causando %d de dano!", ini.nome, danoCausado))
                if Efeitos and Efeitos.shake then Efeitos.shake(3, 0.15) end
            end

            if not Batalha.heroi.vivo then
                Batalha.ativa = false
                if Batalha.callbacks.onDerrota then Batalha.callbacks.onDerrota() end
                return
            end
        end
    end

    Batalha.turnoHeroi = true
end

-- -------------------------------------------------------------------------
-- AÇÕES DO HERÓI
-- -------------------------------------------------------------------------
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

    local dano, strAtk, pod, strDef = Batalha.heroi:atacar(alvo)
    adicionarLog(string.format("Você atingiu %s causando %d de dano!", alvo.nome, dano))

    if not alvo.vivo then
        adicionarLog(string.format("%s foi derrotado!", alvo.nome))
        if todosInimigosMortos() then
            Batalha.ativa = false
            if Batalha.callbacks.onVitoria then Batalha.callbacks.onVitoria() end
            return
        else
            proximoAlvoValido(1)
        end
    end

    Batalha.turnoHeroi = false
    executarTurnoInimigos()
end

local function heroiLancarMagia(idMagia)
    local alvo = obterAlvo()
    local ok, msg = Batalha.heroi:lancarMagia(idMagia, { alvo })
    if ok then
        adicionarLog(msg)
        Batalha.menuAberto = "principal"

        if not alvo.vivo then
            adicionarLog(string.format("%s sucumbiu!", alvo.nome))
            if todosInimigosMortos() then
                Batalha.ativa = false
                if Batalha.callbacks.onVitoria then Batalha.callbacks.onVitoria() end
                return
            else
                proximoAlvoValido(1)
            end
        end

        Batalha.turnoHeroi = false
        executarTurnoInimigos()
    else
        adicionarLog(msg)
    end
end

-- -------------------------------------------------------------------------
-- ENTRADAS DE TECLADO E MOUSE
-- -------------------------------------------------------------------------
function Batalha.update(dt, heroi)
    Batalha.animTimer = Batalha.animTimer + dt
end

function Batalha.keypressed(key, heroi, logExterno)
    if not Batalha.ativa or not Batalha.turnoHeroi then return end

    if key == "up" or key == "w" then
        proximoAlvoValido(-1)
        return
    elseif key == "down" or key == "s" then
        proximoAlvoValido(1)
        return
    end

    if Batalha.menuAberto == "principal" then
        if key == "1" then
            heroiAtacar(false)
        elseif key == "2" then
            heroiAtacar(true)
        elseif key == "3" then
            if Batalha.heroi.podeMagia or (Batalha.heroi.vantagens and Batalha.heroi.vantagens.mago) then
                Batalha.menuAberto = "magias"
            else
                adicionarLog("Seu herói não conjura magias!")
            end
        elseif key == "4" then
            if math.random(100) <= 65 then
                adicionarLog("Fuga bem sucedida!")
                Batalha.ativa = false
                if Batalha.callbacks.onFuga then Batalha.callbacks.onFuga() end
            else
                adicionarLog("Falha ao tentar escapar!")
                Batalha.turnoHeroi = false
                executarTurnoInimigos()
            end
        end
    elseif Batalha.menuAberto == "magias" then
        if key == "escape" or key == "backspace" then
            Batalha.menuAberto = "principal"
            return
        end

        local num = tonumber(key)
        local magiasDisponiveis = {}
        for id, m in pairs(heroi.MAGIAS_POR_NIVEL or {}) do
            if (heroi.nivel or 1) >= m.nivel then
                table.insert(magiasDisponiveis, { id = id, nome = m.nome, custo = m.custo })
            end
        end
        table.sort(magiasDisponiveis, function(a, b) return a.custo < b.custo end)

        if num and magiasDisponiveis[num] then
            heroiLancarMagia(magiasDisponiveis[num].id)
        end
    end
end

function Batalha.mousepressed(mx, my, button, heroi)
    if not Batalha.ativa or not Batalha.turnoHeroi or button ~= 1 then return end
    local w, h = love.graphics.getDimensions()

    -- 1. Clique nos Inimigos para Seleção de Alvo
    local startY = 130
    local stepY = 120
    for i, ini in ipairs(Batalha.inimigos) do
        if ini.vivo then
            local ey = startY + (i - 1) * stepY
            if mx >= 160 and mx <= 420 and my >= ey - 20 and my <= ey + 70 then
                Batalha.alvoIndex = i
                return
            end
        end
    end

    -- 2. Cliques nos Botões da Barra Inferior
    local barY = h - 160
    if Batalha.menuAberto == "principal" then
        -- [1] Atacar
        if mx >= 40 and mx <= 220 and my >= barY + 20 and my <= barY + 68 then
            heroiAtacar(false)
            return
        end
        -- [2] Feat
        if mx >= 235 and mx <= 430 and my >= barY + 20 and my <= barY + 68 then
            heroiAtacar(true)
            return
        end
        -- [3] Magias
        if mx >= 40 and mx <= 220 and my >= barY + 78 and my <= barY + 126 then
            if Batalha.heroi.podeMagia or (Batalha.heroi.vantagens and Batalha.heroi.vantagens.mago) then
                Batalha.menuAberto = "magias"
            else
                adicionarLog("Seu herói não conjura magias!")
            end
            return
        end
        -- [4] Fugir
        if mx >= 235 and mx <= 430 and my >= barY + 78 and my <= barY + 126 then
            if math.random(100) <= 65 then
                adicionarLog("Fuga bem sucedida!")
                Batalha.ativa = false
                if Batalha.callbacks.onFuga then Batalha.callbacks.onFuga() end
            else
                adicionarLog("Falha ao tentar escapar!")
                Batalha.turnoHeroi = false
                executarTurnoInimigos()
            end
            return
        end
    end
end

-- -------------------------------------------------------------------------
-- RENDERIZAÇÃO DA ARENA DE BATALHA
-- -------------------------------------------------------------------------
function Batalha.draw(w, h, heroi, sprites, andar)
    love.graphics.setColor(0.05, 0.07, 0.10, 0.98)
    love.graphics.rectangle("fill", 15, 15, w - 30, h - 30, 8, 8)
    love.graphics.setColor(0.18, 0.25, 0.38, 1)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", 15, 15, w - 30, h - 30, 8, 8)
    love.graphics.setLineWidth(1)

    -- ---------------------------------------------------------------------
    -- LADO ESQUERDO: BANDO DE INIMIGOS (1 A 4)
    -- ---------------------------------------------------------------------
    local startY = 130
    local stepY = 120

    for i, ini in ipairs(Batalha.inimigos) do
        if ini.vivo then
            local ex = 180
            local ey = startY + (i - 1) * stepY
            local isAlvo = (i == Batalha.alvoIndex)

            -- Cursor do Alvo Ativo (Triângulo Amarelo Pulsante)
            if isAlvo then
                local pulse = math.sin(Batalha.animTimer * 8) * 4
                love.graphics.setColor(1, 0.85, 0.2, 1)
                love.graphics.polygon("fill", ex + 75 + pulse, ey + 18, ex + 65 + pulse, ey + 12, ex + 65 + pulse, ey + 24)
            end

            -- Sprite do Monstro (16x16 escalado em 4x)
            local spr = sprites and (sprites[ini.sprite] or sprites.slime)
            if spr then
                love.graphics.setColor(1, 1, 1, 1)
                love.graphics.draw(spr, ex - 32, ey - 16, 0, 4, 4)
            else
                love.graphics.setColor(0.85, 0.25, 0.25, 1)
                love.graphics.rectangle("fill", ex - 24, ey - 12, 48, 48, 4, 4)
            end

            -- Nome e Barra de Vida do Inimigo
            love.graphics.setColor(isAlvo and { 1, 0.9, 0.4 } or { 0.85, 0.88, 0.92 })
            love.graphics.print(ini.nome, ex + 85, ey + 6)

            local bw = 120
            local hpMax = math.max(1, ini.maxHp or ini.hp or 10)
            local hpCur = math.max(0, ini.hp or 0)
            local pct = math.min(1, hpCur / hpMax)

            love.graphics.setColor(0.12, 0.14, 0.18, 0.9)
            love.graphics.rectangle("fill", ex + 85, ey + 26, bw, 8, 2, 2)
            love.graphics.setColor(0.85, 0.25, 0.25, 1)
            love.graphics.rectangle("fill", ex + 85, ey + 26, bw * pct, 8, 2, 2)

            love.graphics.setColor(0.7, 0.75, 0.82)
            love.graphics.print(string.format("%d/%d", hpCur, hpMax), ex + 85, ey + 38)
        end
    end

    love.graphics.setColor(0.40, 0.70, 0.95)
    love.graphics.print("[SETAS CIMA / BAIXO ou CLIQUE] Escolher Alvo", 40, h - 195)

    -- ---------------------------------------------------------------------
    -- LADO DIREITO: HERÓI CORRESPONDENTE SELECIONADO
    -- ---------------------------------------------------------------------
    local hx = w - 280
    local hy = h * 0.42

    -- BUSCA DINÂMICA DO SPRITE DO HERÓI ATUAL (16x16)
    local sprHeroi = nil
    if sprites then
        sprHeroi = sprites[heroi.sprite] or sprites.guerreiro_caucasiano or sprites.heroi
    end

    if sprHeroi then
        love.graphics.setColor(1, 1, 1, 1)
        -- Desenha o sprite 16x16 ampliado 4x (64x64) centralizado
        love.graphics.draw(sprHeroi, hx - 32, hy - 48, 0, 4, 4)
    else
        love.graphics.setColor(0.3, 0.85, 0.4, 1)
        love.graphics.rectangle("fill", hx - 24, hy - 24, 48, 48, 6, 6)
    end

    -- Nome, Classe e Estatísticas Vitais
    love.graphics.setColor(0.95, 0.95, 0.98)
    local classeTxt = heroi.classe and (" (" .. heroi.classe .. ")") or ""
    love.graphics.printf(heroi.nome .. classeTxt, hx - 120, hy + 26, 240, "center")

    -- Barra de HP do Herói
    local hBarW = 170
    local hMaxHp = math.max(1, heroi.maxHp or 20)
    local hCurHp = math.max(0, heroi.hp or 0)
    local hPct = math.min(1, hCurHp / hMaxHp)

    love.graphics.setColor(0.12, 0.14, 0.18, 0.9)
    love.graphics.rectangle("fill", hx - (hBarW / 2), hy + 48, hBarW, 10, 3, 3)
    love.graphics.setColor(0.25, 0.85, 0.35, 1)
    love.graphics.rectangle("fill", hx - (hBarW / 2), hy + 48, hBarW * hPct, 10, 3, 3)

    love.graphics.setColor(0.9, 0.92, 0.96)
    love.graphics.printf(string.format("HP: %d/%d  |  MP: %d/%d", hCurHp, hMaxHp, heroi.mana or 0, heroi.maxMana or 0), hx - 120, hy + 64, 240, "center")

    love.graphics.setColor(1, 0.85, 0.20)
    love.graphics.printf(string.format("FEATS: %d / %d", heroi.feats or 0, heroi.maxFeats or 3), hx - 120, hy + 86, 240, "center")

    -- ---------------------------------------------------------------------
    -- PAINEL INFERIOR: AÇÕES DE COMBATE E LOG DE BATALHA
    -- ---------------------------------------------------------------------
    local barY = h - 160
    love.graphics.setColor(0.08, 0.10, 0.14, 0.92)
    love.graphics.rectangle("fill", 25, barY, w - 50, 135, 6, 6)
    love.graphics.setColor(0.22, 0.28, 0.38, 1)
    love.graphics.rectangle("line", 25, barY, w - 50, 135, 6, 6)

    if Batalha.menuAberto == "principal" then
        -- Botão [1] Atacar
        love.graphics.setColor(0.18, 0.40, 0.75, 1)
        love.graphics.rectangle("fill", 40, barY + 20, 180, 48, 4, 4)
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf("[1] Atacar (1d6)", 40, barY + 34, 180, "center")

        -- Botão [2] Feat (+1d6)
        local temFeat = (heroi.feats or 0) > 0
        love.graphics.setColor(temFeat and { 0.80, 0.48, 0.18, 1 } or { 0.35, 0.28, 0.22, 1 })
        love.graphics.rectangle("fill", 235, barY + 20, 195, 48, 4, 4)
        love.graphics.setColor(temFeat and { 1, 1, 1 } or { 0.6, 0.6, 0.6 })
        love.graphics.printf(string.format("[2] +1d6 Feat (%d)", heroi.feats or 0), 235, barY + 34, 195, "center")

        -- Botão [3] Magias
        local podeMagia = heroi.podeMagia or (heroi.vantagens and heroi.vantagens.mago)
        love.graphics.setColor(podeMagia and { 0.50, 0.20, 0.75, 1 } or { 0.28, 0.20, 0.35, 1 })
        love.graphics.rectangle("fill", 40, barY + 78, 180, 48, 4, 4)
        love.graphics.setColor(podeMagia and { 1, 1, 1 } or { 0.55, 0.55, 0.55 })
        love.graphics.printf("[3] Magias", 40, barY + 92, 180, "center")

        -- Botão [4] Fugir
        love.graphics.setColor(0.32, 0.34, 0.38, 1)
        love.graphics.rectangle("fill", 235, barY + 78, 195, 48, 4, 4)
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf("[4] Fugir", 235, barY + 92, 195, "center")

    elseif Batalha.menuAberto == "magias" then
        love.graphics.setColor(0.95, 0.85, 0.20)
        love.graphics.print("SELECIONE A MAGIA (Ou ESC para Voltar):", 40, barY + 12)

        local magias = {}
        for id, m in pairs(heroi.MAGIAS_POR_NIVEL or {}) do
            if (heroi.nivel or 1) >= m.nivel then
                table.insert(magias, { id = id, nome = m.nome, custo = m.custo })
            end
        end
        table.sort(magias, function(a, b) return a.custo < b.custo end)

        for i, m in ipairs(magias) do
            if i <= 6 then
                local col = (i <= 3) and 1 or 2
                local row = (i <= 3) and i or (i - 3)
                local mx = 40 + (col - 1) * 200
                local my = barY + 36 + (row - 1) * 28

                local temMana = (heroi.mana or 0) >= m.custo
                love.graphics.setColor(temMana and { 0.35, 0.75, 1.0 } or { 0.5, 0.5, 0.5 })
                love.graphics.print(string.format("[%d] %s (%d MP)", i, m.nome, m.custo), mx, my)
            end
        end
    end

    -- ---------------------------------------------------------------------
    -- LOG HISTÓRICO DE COMBATE
    -- ---------------------------------------------------------------------
    local logX = 460
    local logW = w - logX - 45
    love.graphics.setColor(0.85, 0.90, 0.95)
    for i, msg in ipairs(Batalha.log) do
        love.graphics.print(msg, logX, barY + 16 + (i - 1) * 22)
    end
end

return Batalha