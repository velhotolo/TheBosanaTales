-- =========================================================================
-- BATALHA.LUA — Motor Multi-Inimigo (1 a 4 Alvos) no Estilo FF1 (Sistema Bosano)
-- =========================================================================
local Batalha = {}

local heroiRef         = nil
local inimigos         = {}          -- Lista de 1 a 4 inimigos
local alvoIndex        = 1           -- Índice do inimigo focado
local callbacksRef     = nil
local turno            = "jogador"   -- "jogador", "inimigos", "animacao", "fim"
local submenu          = "principal" -- "principal", "magias"
local timerTransicao   = 0
local logLocal         = {}
local indiceAtaqueMob  = 1           -- Fila de ataques dos monstros vivos

local function registrarLog(msg, callbackLogExterno)
    if not msg then return end
    table.insert(logLocal, msg)
    if #logLocal > 5 then table.remove(logLocal, 1) end
    if callbackLogExterno then callbackLogExterno(msg) end
end

-- Rola Xd6 com teto de 3d6 para mortais e sem teto para chefes
local function rolarDados(qtd, ehBoss)
    local dadosEfetivos = qtd
    if not ehBoss then
        dadosEfetivos = math.min(3, math.max(1, qtd))
    else
        dadosEfetivos = math.max(1, qtd)
    end

    local rolagens = {}
    local soma = 0
    for i = 1, dadosEfetivos do
        local r = math.random(1, 6)
        table.insert(rolagens, r)
        soma = soma + r
    end
    return soma, rolagens, dadosEfetivos
end

-- Resolução de ataque físico e defesa
local function executarAtaque(atacante, defensor, dadosExtrasAtk, dadosExtrasDef, cbLog)
    local qtdAtk = 1 + (dadosExtrasAtk or 0)
    local qtdDef = 1 + (dadosExtrasDef or 0)

    local somaAtk, rolagensAtk = rolarDados(qtdAtk, atacante.ehBoss)
    local somaDef, rolagensDef = rolarDados(qtdDef, defensor.ehBoss)

    local pod = (atacante.podanza or atacante.pod or 0) + ((atacante.arma and (atacante.arma.bonus or atacante.arma.dano)) or 0)
    local arm = (defensor.armanza or defensor.arm or 0) + ((defensor.armadura and (defensor.armadura.bonus or defensor.armadura.defesa)) or 0)

    -- Aplica buff de Poção de Podanza
    if atacante.buffPodanza and atacante.turnosPodanza and atacante.turnosPodanza > 0 then
        pod = pod + atacante.buffPodanza
    end

    local totalAtk = somaAtk + pod
    local totalDef = somaDef + arm
    local dano = math.max(0, totalAtk - totalDef)

    -- Absorção de dano da Poção de Armanza
    if dano > 0 and defensor.absorcaoArmadura and defensor.turnosArmadura and defensor.turnosArmadura > 0 then
        local absorvido = math.min(dano, defensor.absorcaoArmadura)
        dano = dano - absorvido
        registrarLog(string.format("-> Escudo absorveu %d de dano!", absorvido), cbLog)
    end

    defensor.hp = math.max(0, defensor.hp - dano)

    local strAtk = table.concat(rolagensAtk, "+") .. " + " .. pod .. " (POD) = " .. totalAtk
    local strDef = table.concat(rolagensDef, "+") .. " + " .. arm .. " (ARM) = " .. totalDef

    registrarLog(string.format("%s rola [%s] vs [%s]", atacante.nome, strAtk, strDef), cbLog)

    if dano > 0 then
        registrarLog(string.format("-> %s sofreu %d de dano!", defensor.nome, dano), cbLog)
    else
        registrarLog("-> Golpe repelido pela armadura!", cbLog)
    end

    return dano
end

local function verificarVitoria()
    for _, ini in ipairs(inimigos) do
        if ini.hp > 0 then return false end
    end
    return true
end

local function ajustarAlvoValido()
    if inimigos[alvoIndex] and inimigos[alvoIndex].hp > 0 then return end
    for i, ini in ipairs(inimigos) do
        if ini.hp > 0 then
            alvoIndex = i
            return
        end
    end
end

-- -------------------------------------------------------------------------
-- INICIALIZAÇÃO
-- -------------------------------------------------------------------------
function Batalha.iniciar(heroi, listaInimigos, callbacks)
    heroiRef         = heroi
    inimigos         = listaInimigos or {}
    alvoIndex        = 1
    callbacksRef     = callbacks or {}
    turno            = "jogador"
    submenu          = "principal"
    timerTransicao   = 0
    logLocal         = {}
    indiceAtaqueMob  = 1

    ajustarAlvoValido()
    registrarLog(string.format("Batalha iniciada contra bando de %d monstros!", #inimigos))
end

-- -------------------------------------------------------------------------
-- ATUALIZAÇÃO E IA DA FILA DE INIMIGOS
-- -------------------------------------------------------------------------
function Batalha.update(dt, heroi)
    if turno == "animacao" then
        timerTransicao = timerTransicao - dt
        if timerTransicao <= 0 then
            if verificarVitoria() then
                turno = "fim"
                if callbacksRef and callbacksRef.onVitoria then callbacksRef.onVitoria() end
                return
            end

            if heroiRef.hp <= 0 then
                turno = "fim"
                if callbacksRef and callbacksRef.onDerrota then callbacksRef.onDerrota() end
                return
            end

            -- Passa a vez para a fila de ataques dos inimigos vivos
            turno = "inimigos"
            indiceAtaqueMob = 1
            timerTransicao = 0.5
        end

    elseif turno == "inimigos" then
        timerTransicao = timerTransicao - dt
        if timerTransicao <= 0 then
            -- Pula inimigos que já foram mortos
            while indiceAtaqueMob <= #inimigos and inimigos[indiceAtaqueMob].hp <= 0 do
                indiceAtaqueMob = indiceAtaqueMob + 1
            end

            if indiceAtaqueMob <= #inimigos then
                local mob = inimigos[indiceAtaqueMob]
                
                -- Ataque do mob atual
                local dadosBoss = (mob.ehBoss and 1) or 0
                executarAtaque(mob, heroiRef, dadosBoss, 0, nil)

                indiceAtaqueMob = indiceAtaqueMob + 1
                timerTransicao = 0.6

                if heroiRef.hp <= 0 then
                    turno = "fim"
                    if callbacksRef and callbacksRef.onDerrota then callbacksRef.onDerrota() end
                    return
                end
            else
                -- Fim da rodada de todos os inimigos
                if heroiRef.turnosPodanza and heroiRef.turnosPodanza > 0 then
                    heroiRef.turnosPodanza = heroiRef.turnosPodanza - 1
                    if heroiRef.turnosPodanza == 0 then heroiRef.buffPodanza = 0 end
                end
                if heroiRef.turnosArmadura and heroiRef.turnosArmadura > 0 then
                    heroiRef.turnosArmadura = heroiRef.turnosArmadura - 1
                    if heroiRef.turnosArmadura == 0 then heroiRef.absorcaoArmadura = 0 end
                end

                ajustarAlvoValido()
                turno = "jogador"
                submenu = "principal"
            end
        end
    end
end

-- -------------------------------------------------------------------------
-- AÇÕES DO JOGADOR
-- -------------------------------------------------------------------------
local function acaoAtacar(usarFeat, cbLog)
    if turno ~= "jogador" then return end
    ajustarAlvoValido()

    local alvo = inimigos[alvoIndex]
    if not alvo or alvo.hp <= 0 then return end

    local dadosExtras = 0
    if usarFeat then
        if (heroiRef.feats or 0) > 0 then
            heroiRef.feats = heroiRef.feats - 1
            dadosExtras = 1
            registrarLog("Você queima 1 FEAT (+1d6 no ataque)!", cbLog)
        else
            registrarLog("Sem pontos de Feat disponíveis!", cbLog)
            return
        end
    end

    executarAtaque(heroiRef, alvo, dadosExtras, 0, cbLog)
    ajustarAlvoValido()

    turno = "animacao"
    timerTransicao = 0.8
end

local function acaoFugir(cbLog)
    if turno ~= "jogador" then return end

    for _, ini in ipairs(inimigos) do
        if ini.ehBoss then
            registrarLog("Impossível fugir de uma criatura Chefe!", cbLog)
            return
        end
    end

    local chanceFuga = math.max(25, 45 + (heroiRef.hazanza or 1) * 8 - (#inimigos * 5))
    if math.random(100) <= chanceFuga then
        turno = "fim"
        if callbacksRef and callbacksRef.onFuga then callbacksRef.onFuga() end
    else
        registrarLog("Falha ao tentar escapar do cerco!", cbLog)
        turno = "animacao"
        timerTransicao = 0.6
    end
end

-- -------------------------------------------------------------------------
-- ENTRADAS (TECLADO E MOUSE)
-- -------------------------------------------------------------------------
function Batalha.keypressed(key, heroi, cbLog)
    if turno ~= "jogador" then return end

    -- Seleção de alvo com setas CIMA / BAIXO
    if key == "up" or key == "w" then
        for i = alvoIndex - 1, 1, -1 do
            if inimigos[i] and inimigos[i].hp > 0 then
                alvoIndex = i
                break
            end
        end
        return
    elseif key == "down" or key == "s" then
        for i = alvoIndex + 1, #inimigos do
            if inimigos[i] and inimigos[i].hp > 0 then
                alvoIndex = i
                break
            end
        end
        return
    end

    if submenu == "principal" then
        if key == "1" then
            acaoAtacar(false, cbLog)
        elseif key == "2" then
            acaoAtacar(true, cbLog)
        elseif key == "3" then
            if not heroiRef.podeMagia then
                registrarLog((heroiRef.nome or "Bárbaro") .. " não conjura magias! Confie no seu aço.", cbLog)
            else
                submenu = "magias"
            end
        elseif key == "4" then
            acaoFugir(cbLog)
        end
    elseif submenu == "magias" then
        if key == "escape" or key == "backspace" then
            submenu = "principal"
        elseif key == "1" then
            if not heroiRef.podeMagia then
                submenu = "principal"
                return
            end
            if (heroiRef.mana or 0) >= 6 then
                heroiRef.mana = heroiRef.mana - 6
                local alvo = inimigos[alvoIndex]
                local danoM = 12 + (heroiRef.hazanza or 1) * 3
                alvo.hp = math.max(0, alvo.hp - danoM)
                registrarLog(string.format("Raio Místico atingiu %s causando %d de dano!", alvo.nome, danoM), cbLog)
                ajustarAlvoValido()
                turno = "animacao"
                timerTransicao = 0.8
            else
                registrarLog("Mana insuficiente (requer 6 MP)!", cbLog)
            end
        end
    end
end

function Batalha.mousepressed(mx, my, button, heroi)
    if button ~= 1 or turno ~= "jogador" then return end

    local w, h = love.graphics.getDimensions()
    local painelY = h - 160

    -- Clique no monstro para selecioná-lo como alvo
    local nMobs = #inimigos
    local espacamento = math.min(100, 320 / math.max(1, nMobs))
    local startY = (h * 0.38) - ((nMobs - 1) * espacamento * 0.5)

    for i, ini in ipairs(inimigos) do
        local mX = w * 0.22 - ((i % 2) * 35)
        local mY = startY + (i - 1) * espacamento
        if ini.hp > 0 and mx >= mX - 50 and mx <= mX + 100 and my >= mY - 30 and my <= mY + 30 then
            alvoIndex = i
            return
        end
    end

    -- Botões de Ação na barra inferior
    if submenu == "principal" then
        if mx >= 40 and mx <= 210 and my >= painelY + 20 and my <= painelY + 62 then
            acaoAtacar(false, nil)
        elseif mx >= 225 and mx <= 410 and my >= painelY + 20 and my <= painelY + 62 then
            acaoAtacar(true, nil)
        elseif mx >= 40 and mx <= 210 and my >= painelY + 75 and my <= painelY + 117 then
            if not heroiRef.podeMagia then
                registrarLog((heroiRef.nome or "Bárbaro") .. " não conjura magias!", nil)
            else
                submenu = "magias"
            end
        elseif mx >= 225 and mx <= 410 and my >= painelY + 75 and my <= painelY + 117 then
            acaoFugir(nil)
        end
    elseif submenu == "magias" then
        if mx >= 40 and mx <= 160 and my >= painelY + 20 and my <= painelY + 62 then
            submenu = "principal"
        elseif mx >= 175 and mx <= 410 and my >= painelY + 20 and my <= painelY + 62 then
            if not heroiRef.podeMagia then
                submenu = "principal"
                return
            end
            if (heroiRef.mana or 0) >= 6 then
                heroiRef.mana = heroiRef.mana - 6
                local alvo = inimigos[alvoIndex]
                local danoM = 12 + (heroiRef.hazanza or 1) * 3
                alvo.hp = math.max(0, alvo.hp - danoM)
                registrarLog(string.format("Raio Místico causou %d de dano a %s!", danoM, alvo.nome), nil)
                ajustarAlvoValido()
                turno = "animacao"
                timerTransicao = 0.8
            else
                registrarLog("Mana insuficiente!", nil)
            end
        end
    end
end

-- -------------------------------------------------------------------------
-- RENDERIZAÇÃO GRÁFICA (ESTILO FINAL FANTASY 1)
-- -------------------------------------------------------------------------
function Batalha.draw(w, h, heroi, sprites, andar)
    love.graphics.setColor(0.05, 0.07, 0.10, 1.0)
    love.graphics.rectangle("fill", 0, 0, w, h)

    love.graphics.setColor(0.18, 0.22, 0.28, 1.0)
    love.graphics.rectangle("line", 16, 16, w - 32, h - 32, 6, 6)

    -- Inimigos alinhados verticalmente na esquerda
    local nMobs = #inimigos
    local espacamento = math.min(100, 320 / math.max(1, nMobs))
    local startY = (h * 0.38) - ((nMobs - 1) * espacamento * 0.5)

    for i, ini in ipairs(inimigos) do
        local mX = w * 0.22 - ((i % 2) * 35)
        local mY = startY + (i - 1) * espacamento

        if ini.hp > 0 then
            local img = (sprites and ini.sprite and sprites[ini.sprite]) or (sprites and sprites.slime)
            if img then
                love.graphics.setColor(1, 1, 1, 1)
                love.graphics.draw(img, mX - 32, mY - 32, 0, 4, 4)
            end

            -- Indicador / Cursor de Alvo (Triângulo dourado animado)
            if i == alvoIndex and turno == "jogador" then
                local t = love.timer.getTime()
                local flutua = math.sin(t * 8) * 4
                love.graphics.setColor(1, 0.85, 0.2, 1)
                love.graphics.polygon("fill", mX + 38 + flutua, mY, mX + 50 + flutua, mY - 8, mX + 50 + flutua, mY + 8)
            end

            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.printf(ini.nome or "Monstro", mX + 56, mY - 14, 160, "left")

            local pctHp = math.max(0, ini.hp / (ini.maxHp or 1))
            love.graphics.setColor(0.2, 0.2, 0.2, 1)
            love.graphics.rectangle("fill", mX + 56, mY + 4, 110, 8, 2, 2)
            love.graphics.setColor(0.85, 0.2, 0.2, 1)
            love.graphics.rectangle("fill", mX + 56, mY + 4, 110 * pctHp, 8, 2, 2)
            love.graphics.setColor(0.8, 0.8, 0.8, 0.9)
            love.graphics.printf(string.format("%d/%d", ini.hp, ini.maxHp), mX + 56, mY + 14, 110, "left")
        else
            love.graphics.setColor(0.4, 0.4, 0.4, 0.4)
            love.graphics.printf("[ Derrotado ]", mX, mY - 6, 120, "left")
        end
    end

    -- Herói alinhado à direita
    local heroiX = w * 0.78
    local heroiY = h * 0.38

    if sprites and sprites.heroi then
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(sprites.heroi, heroiX - 40, heroiY - 40, 0, 5, 5)
    end

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.printf(string.format("%s (%s)", heroiRef.nome or "Herói", heroiRef.classe or "Aventureiro"), heroiX - 120, heroiY + 50, 240, "center")

    local pctHpHeroi = math.max(0, heroiRef.hp / (heroiRef.maxHp or 1))
    love.graphics.setColor(0.2, 0.2, 0.2, 1)
    love.graphics.rectangle("fill", heroiX - 80, heroiY + 70, 160, 10, 2, 2)
    love.graphics.setColor(0.2, 0.8, 0.2, 1)
    love.graphics.rectangle("fill", heroiX - 80, heroiY + 70, 160 * pctHpHeroi, 10, 2, 2)

    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.printf(string.format("HP: %d/%d  |  MP: %d/%d", heroiRef.hp, heroiRef.maxHp, heroiRef.mana or 0, heroiRef.maxMana or 0), heroiX - 120, heroiY + 84, 240, "center")
    
    love.graphics.setColor(1, 0.8, 0.2, 1)
    love.graphics.printf(string.format("FEATS: %d / %d", heroiRef.feats or 0, heroiRef.maxFeats or 3), heroiX - 120, heroiY + 102, 240, "center")

    -- Painel de Ações Inferior
    local painelY = h - 160
    love.graphics.setColor(0.08, 0.10, 0.14, 0.95)
    love.graphics.rectangle("fill", 24, painelY, w - 48, 136, 6, 6)
    love.graphics.setColor(0.25, 0.32, 0.40, 1)
    love.graphics.rectangle("line", 24, painelY, w - 48, 136, 6, 6)

    if submenu == "principal" then
        love.graphics.setColor(0.15, 0.35, 0.65, 1)
        love.graphics.rectangle("fill", 40, painelY + 20, 170, 42, 4, 4)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.printf("[1] Atacar (1d6)", 40, painelY + 34, 170, "center")

        local temFeat = (heroiRef.feats or 0) > 0
        love.graphics.setColor(temFeat and 0.75 or 0.25, temFeat and 0.45 or 0.25, 0.15, 1)
        love.graphics.rectangle("fill", 225, painelY + 20, 185, 42, 4, 4)
        love.graphics.setColor(1, 1, 1, temFeat and 1 or 0.4)
        love.graphics.printf("[2] +1d6 Feat (" .. (heroiRef.feats or 0) .. ")", 225, painelY + 34, 185, "center")

        if heroiRef.podeMagia then
            love.graphics.setColor(0.45, 0.20, 0.65, 1)
            love.graphics.rectangle("fill", 40, painelY + 75, 170, 42, 4, 4)
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.printf("[3] Magias", 40, painelY + 89, 170, "center")
        else
            love.graphics.setColor(0.18, 0.18, 0.20, 0.8)
            love.graphics.rectangle("fill", 40, painelY + 75, 170, 42, 4, 4)
            love.graphics.setColor(0.50, 0.50, 0.55, 0.8)
            love.graphics.printf("[3] Sem Magia", 40, painelY + 89, 170, "center")
        end

        love.graphics.setColor(0.35, 0.35, 0.35, 1)
        love.graphics.rectangle("fill", 225, painelY + 75, 185, 42, 4, 4)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.printf("[4] Fugir", 225, painelY + 89, 185, "center")
    elseif submenu == "magias" then
        love.graphics.setColor(0.3, 0.3, 0.3, 1)
        love.graphics.rectangle("fill", 40, painelY + 20, 120, 42, 4, 4)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.printf("[ESC] Voltar", 40, painelY + 34, 120, "center")

        local temMana = (heroiRef.mana or 0) >= 6
        love.graphics.setColor(temMana and 0.2 or 0.15, temMana and 0.5 or 0.2, temMana and 0.8 or 0.2, 1)
        love.graphics.rectangle("fill", 175, painelY + 20, 235, 42, 4, 4)
        love.graphics.setColor(1, 1, 1, temMana and 1 or 0.4)
        love.graphics.printf("[1] Raio Místico (6 MP)", 175, painelY + 34, 235, "center")
    end

    -- Histórico de Rolagens
    local logX = 430
    local logW = w - logX - 40
    love.graphics.setColor(0.04, 0.05, 0.07, 0.85)
    love.graphics.rectangle("fill", logX, painelY + 12, logW, 112, 4, 4)

    for i, msg in ipairs(logLocal) do
        local alpha = 0.4 + (i / #logLocal) * 0.6
        love.graphics.setColor(0.85, 0.9, 0.95, alpha)
        love.graphics.printf(msg, logX + 10, painelY + 16 + (i - 1) * 20, logW - 20, "left")
    end

    if turno == "inimigos" then
        love.graphics.setColor(1, 0.3, 0.3, 1)
        love.graphics.printf("TURNO DOS INIMIGOS...", 40, painelY - 24, 300, "left")
    else
        love.graphics.setColor(0.6, 0.8, 1, 0.8)
        love.graphics.printf("[SETAS CIMA / BAIXO ou CLIQUE] Escolher Alvo", 40, painelY - 24, 400, "left")
    end
end

return Batalha