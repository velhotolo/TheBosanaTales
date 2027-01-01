-- =========================================================================
-- BATALHA.LUA — Hardened Turn-Based Combat (24x24 Sprites, Items, Buffs)
-- =========================================================================
local Efeitos    = require("efeitos")
local Inventario = require("inventario")
local Som        = require("som")
local Armas      = require("dados.armas")
local Classes    = require("dados.classes")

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

local MAESTRIA_DANO = {
    adaga = 2, lanca = 2, espada = 3, machado = 4, martelo = 4,
}

local HudStats = {}
Batalha.HudStats = HudStats

-- Devolve: qtdDados, bonusTotal, textoPronto (ex: "2d6 + 5")
function HudStats.ataque(h)
    local dados = 1 -- 1d6 padrao
    local cfgClasse = Classes[h.classeId or "guerreiro"]

    -- Dados extras: classe Guerreiro, pericia combate, buff Furia
    if cfgClasse and cfgClasse.dadoExtraDano then dados = dados + 1 end
    if h.pericias and (h.pericias.combate or h.pericias.luta) then dados = dados + 1 end
    if (h.buffs and h.buffs.furia and (h.buffs.furia.turnos or 0) > 0)
        or (h.turnosFuria or 0) > 0 then
        dados = dados + 1
    end

    -- Penalidades de dados: medroso ou fragil com <= 50% HP
    if h.desvantagens and h.desvantagens.medroso then
        dados = dados - 1
    end
    local maxHp = h.maxHp or 1
    if h.desvantagens and h.desvantagens.fragil and (h.hp or maxHp) <= (maxHp * 0.5) then
        dados = dados - 1
    end

    dados = math.max(1, dados)

    -- Dados extras empilhaveis infinitamente (+1d6 por ponto, sem teto)
    local extras = math.max(0, math.floor(h.dadosExtras or 0))
    if h.vantagens and h.vantagens.dados_extras then
        if type(h.vantagens.dados_extras) == "number" then
            extras = extras + math.max(0, math.floor(h.vantagens.dados_extras))
        elseif h.vantagens.dados_extras == true then
            extras = extras + 1
        end
    end
    dados = dados + extras

    -- Bonus fixo: Podanza + arma + maestria + pulo_duplo - lento + buff Podanza
    local bonus = (h.getPodanza and h:getPodanza()) or h.podanza or 0
    local arma = h.arma or (h.armaId and Armas[h.armaId]) or nil
    if arma then
        bonus = bonus + (arma.bonus or arma.dano or 0)
        if h.vantagens and arma.subtipo and h.vantagens[arma.subtipo] then
            bonus = bonus + (MAESTRIA_DANO[arma.subtipo] or 0)
        end
    end
    if h.vantagens and h.vantagens.pulo_duplo then bonus = bonus + 2 end
    if h.desvantagens and h.desvantagens.lento then bonus = bonus - 2 end
    if h.buffs and h.buffs.podanza and (h.buffs.podanza.turnos or 0) > 0 then
        bonus = bonus + (h.buffs.podanza.valor or 0)
    end

    local sinal = bonus >= 0 and "+" or "-"
    local texto = (bonus == 0)
        and string.format("%dd6", dados)
        or string.format("%dd6 %s %d", dados, sinal, math.abs(bonus))
    return dados, bonus, texto
end

-- Devolve: qtdDados, bonusTotal, textoPronto para qualquer pericia
function HudStats.pericia(h, id)
    local dados, bonus = 2, 0 -- padrao 2d6
    local haz = (h.getHazanza and h:getHazanza()) or h.hazanza or 0
    local bonusNivel = (h.bonusPericia and h.bonusPericia[id]) or 0

    if id == "cura" then
        dados = 3 -- Healing: 3d6 HP
        bonus = ((h.vantagens and h.vantagens.mais_vida) and 2 or 0) + bonusNivel
    elseif id == "magia" then
        dados = 2
        bonus = haz + bonusNivel
    elseif id == "lore" then
        dados = 2
        bonus = math.floor(haz / 2) + bonusNivel
    elseif id == "combate" then
        dados = 2
        bonus = ((h.getPodanza and h:getPodanza()) or h.podanza or 0) + bonusNivel
    else
        bonus = bonusNivel
    end

    local sinal = bonus >= 0 and "+" or "-"
    local texto = (bonus == 0)
        and string.format("%dd6", dados)
        or string.format("%dd6 %s %d", dados, sinal, math.abs(bonus))
    return dados, bonus, texto
end

function Batalha.iniciar(heroi, tropaInimigos, callbacks)
    Batalha.ativa      = true
    Batalha.heroi      = heroi
    Batalha.inimigos   = tropaInimigos or {}
    Batalha.callbacks  = callbacks or {}
    Batalha.alvoIndex  = 1
    Batalha.menuAberto = "principal"
    Batalha.log        = { string.format("Battle started against %d enemy(ies)!", #Batalha.inimigos) }
    Batalha.turnoHeroi = true
    Batalha.animTimer  = 0

    if Batalha.heroi and Batalha.heroi.animSprite then
        Batalha.heroi.animSprite:setDirection("W")
        Batalha.heroi.animSprite:play("Idle", true, { loop = true, speed = 1.0 })
    end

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
    -- Hit Flash + Knockback visual
    alvo.hitFlash = critico and 0.14 or 0.09
    alvo.hitRecuo = critico and 20 or 12
    local sx = alvo.screenX or 167
    local sy = alvo.screenY or 130
    if Efeitos and Efeitos.dano then
        Efeitos.dano(sx, sy, dano, critico, corCustom, false)
    end
    if Efeitos and Efeitos.flash then
        Efeitos.flash(sx, sy, critico and { 1.0, 0.90, 0.30 } or { 1.0, 0.45, 0.35 }, critico and 56 or 38, false)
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

function Batalha.bonusMaestria(heroi, arma)
    if not arma or not arma.subtipo then return 0 end
    if heroi.vantagens and heroi.vantagens[arma.subtipo] then
        return MAESTRIA_DANO[arma.subtipo] or 0
    end
    return 0
end

function Batalha.rolarDados(heroi, qtdBase, tipo)
    local qtd = qtdBase
    if tipo == "defesa" and heroi.vantagens and heroi.vantagens.reflexes then qtd = qtd + 1 end
    if heroi.desvantagens and heroi.desvantagens.medroso then qtd = qtd - 1 end
    qtd = math.max(1, qtd)

    local dados = {}
    for i = 1, qtd do dados[i] = math.random(1, 6) end
    -- Ordem de prioridade: amaldicoado trava o 1º dado em 1; luck trava o último em 6
    if heroi.vantagens and heroi.vantagens.luck then dados[#dados] = 6 end
    return dados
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
                adicionarLog(ini.nome .. " is frozen and lost their turn!")
            elseif ini.confuso and math.random(1, 2) == 1 then
                ini.confuso = false
                local autoDmg = math.max(2, math.floor(ini:getPodanza()))
                ini:receberDano(autoDmg)
                adicionarLog(string.format("%s is confused and hit itself (-%d HP)!", ini.nome, autoDmg))
            else
                ini.confuso = false
                local usouMagia = false
                if ini.magias and #ini.magias > 0 and (ini.mana or 0) > 0 then
                    local mag = ini.magias[math.random(1, #ini.magias)]
                    if ini.mana >= mag.custo and math.random(100) <= (mag.chanceUso or 40) then
                        ini.mana = ini.mana - mag.custo
                        if mag.tipo == "cura" then
                            ini.hp = math.min(ini.maxHp, ini.hp + mag.potencia)
                            adicionarLog(string.format("%s used %s (+%d HP)!", ini.nome, mag.nome, mag.potencia))
                        elseif mag.tipo == "cura_aliado" then
                            -- Cura o aliado mais ferido do bando
                            local ferido = ini
                            for _, ali in ipairs(Batalha.inimigos) do
                                if ali.vivo and (ali.hp / ali.maxHp) < (ferido.hp / ferido.maxHp) then ferido = ali end
                            end
                            ferido.hp = math.min(ferido.maxHp, ferido.hp + mag.potencia)
                            adicionarLog(string.format("%s repaired %s (+%d HP)!", ini.nome, ferido.nome, mag.potencia))
                        else
                            local rdArm = (Batalha.heroi.armadura and Batalha.heroi.armadura.rd) or 0
                            local dmg = math.max(0, mag.potencia - math.floor(Batalha.heroi:getArmanza() / 2) - rdArm)
                            if dmg > 0 then
                                Batalha.heroi:receberDano(dmg)
                                efeitoDanoNoAlvo(Batalha.heroi, dmg, false, { 1.0, 0.35, 0.30 })
                                Som.tocar("magia", 0.85)
                                adicionarLog(string.format("%s cast %s (-%d HP)!", ini.nome, mag.nome, dmg))
                                if Efeitos and Efeitos.shake then Efeitos.shake(4, 0.18) end
                            else
                                Som.tocar("erro", 1.15)
                                adicionarLog(string.format("%s cast %s, absorbed by your armor RD!", ini.nome, mag.nome))
                            end
                            -- Toxic / venomous monster spells inflict Poison (curable by Pure Antidote!)
                            local mLow = tostring(mag.nome or ""):lower()
                            if Batalha.heroi.vivo and (mLow:find("venom") or mLow:find("toxic") or mLow:find("spore") or mLow:find("acid") or mLow:find("chemical")) then
                                if (Batalha.heroi.turnosImuneStatus or 0) > 0 then
                                    adicionarLog("Pure Antidote warded off the poison!")
                                else
                                    local pDmg = math.max(2, math.floor((mag.potencia or 8) / 4))
                                    Batalha.heroi.turnosVeneno = 3
                                    Batalha.heroi.danoVeneno = math.max(Batalha.heroi.danoVeneno or 0, pDmg)
                                    adicionarLog(string.format("You were poisoned (-%d HP/turn for 3 turns)!", Batalha.heroi.danoVeneno))
                                end
                            end
                        end
                        usouMagia = true
                    end
                end

                if not usouMagia then
                    local dano, strAtk, _, _, _, _, critico = ini:atacar(Batalha.heroi)
                    if dano > 0 then
                        efeitoDanoNoAlvo(Batalha.heroi, dano, critico, critico and { 1.0, 0.85, 0.25 } or { 1.0, 0.28, 0.24 })
                        Som.tocar(critico and "critico" or "dano_heroi")
                        if critico then
                            adicionarLog(string.format("CRITICAL %s! %s attacked (-%d HP)!", strAtk or "", ini.nome, dano))
                        else
                            adicionarLog(string.format("%s attacked (-%d HP)!", ini.nome, dano))
                        end
                        if Efeitos and Efeitos.shake then Efeitos.shake(critico and 6 or 3, critico and 0.22 or 0.14) end
                    else
                        Som.tocar("erro", 1.15)
                        adicionarLog(string.format("%s attacked, blocked by your armor!", ini.nome))
                    end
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

    -- Tick de buffs, regeneração e status negativos do herói
    if Batalha.heroi.tickCombate then
        for _, m in ipairs(Batalha.heroi:tickCombate()) do adicionarLog(m) end
    end
    if not Batalha.heroi.vivo then
        Batalha.ativa = false
        if Batalha.callbacks.onDerrota then Batalha.callbacks.onDerrota() end
        return
    end

    Batalha.turnoHeroi = true
end

local function heroiAtacar(usarFeat)
    local alvo = obterAlvo()
    if not alvo or not alvo.vivo then return end

    if usarFeat then
        if (Batalha.heroi.feats or 0) <= 0 then
            adicionarLog("No Feats available!")
            return
        end
        Batalha.heroi.feats = Batalha.heroi.feats - 1
        Batalha.heroi.featsArmados = (Batalha.heroi.featsArmados or 0) + 1
    end

    if Batalha.heroi and Batalha.heroi.animSprite then
        Batalha.heroi.animSprite:setDirection("W")
        Batalha.heroi.animSprite:play("Attack", true, {
            loop = false,
            speed = 1.25,
            onComplete = function(s) s:play("Idle", true, { loop = true, speed = 1.0 }) end
        })
    end
    local dano, strAtk, _, _, _, _, critico, limCrit = Batalha.heroi:atacar(alvo)
    if dano == 0 then
        Som.tocar("erro")
        adicionarLog("Your strike missed or was completely blocked!")
    else
        local destaque = usarFeat or critico
        efeitoDanoNoAlvo(alvo, dano, destaque, destaque and { 1.0, 0.92, 0.25 } or { 1.0, 0.28, 0.24 })
        if destaque then
            Som.tocar("critico")
            if Efeitos and Efeitos.shake then Efeitos.shake(critico and 8 or 7, 0.24) end
        else
            Som.tocar("golpe")
            if Efeitos and Efeitos.shake then Efeitos.shake(3, 0.11) end
        end
        if critico then
            if (limCrit or 6) < 6 then
                adicionarLog(string.format("IMPROVED CRIT %s (%d,%d+)! Hit %s (-%d HP)!", strAtk or "", limCrit, limCrit, alvo.nome, dano))
            else
                adicionarLog(string.format("CRITICAL %s! Hit %s (-%d HP)!", strAtk or "", alvo.nome, dano))
            end
        else
            adicionarLog(string.format("You hit %s (-%d HP)!", alvo.nome, dano))
        end
    end
    if not alvo.vivo then
        adicionarLog(alvo.nome .. " was defeated!")
        proximoAlvoValido(1)
    end
    Batalha.turnoHeroi = false
    finalizarTurnoHeroi()
end

function Batalha.usarLore(heroi, monstro)
    local d1, d2 = math.random(1, 6), math.random(1, 6)
    local total = d1 + d2
    local cd = monstro.cd or 9

    if total >= cd then
        local habs = (monstro.habilidades and #monstro.habilidades > 0)
            and table.concat(monstro.habilidades, ", ")
            or "None"
        Batalha.modalLore = {
            titulo = monstro.nome,
            linhas = {
                string.format("Roll: %d + %d = %d (CD %d) - SUCCESS", d1, d2, total, cd),
                string.format("HP: %d / %d", monstro.hp, monstro.maxHp),
                string.format("Podanza: %d", monstro.podanza or 0),
                "Special Abilities: " .. habs,
            }
        }
    else
        adicionarLog(string.format("Lore failed (%d + %d = %d vs CD %d).", d1, d2, total, cd))
    end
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
        Som.tocar("magia")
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
        Som.tocar("pocao")
        Batalha.menuAberto = "principal"
        Batalha.turnoHeroi = false
        finalizarTurnoHeroi()
    end
end

local function tentarFugir()
    if temBossNaTropa() then
        adicionarLog("Cannot flee from a Boss!")
        return
    end
    local chance = math.min(85, 45 + (Batalha.heroi:getHazanza() * 8))
    if math.random(100) <= chance then
        Batalha.ativa = false
        if Batalha.callbacks.onFuga then Batalha.callbacks.onFuga() end
    else
        adicionarLog("Failed to escape!")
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
    table.sort(lista, function(a, b)
        if a.custo ~= b.custo then return a.custo < b.custo end
        return a.id < b.id
    end)
    return lista
end

local POR_PAGINA = 6
Batalha.pagina = 1

local function totalPaginas(lista)
    return math.max(1, math.ceil(#lista / POR_PAGINA))
end

local function listaDoMenu(heroi)
    if Batalha.menuAberto == "magias" then return listarMagiasHeroi(heroi) end
    if Batalha.menuAberto == "itens" then return listarConsumiveisBatalha() end
    return {}
end

local function abrirSubmenu(nome)
    Batalha.menuAberto = nome
    Batalha.pagina = 1
end

local function mudarPagina(heroi, delta)
    local total = totalPaginas(listaDoMenu(heroi))
    Batalha.pagina = ((Batalha.pagina - 1 + delta) % total) + 1
end

local function entradaDaPagina(lista, n)
    if n < 1 or n > POR_PAGINA then return nil end
    return lista[(Batalha.pagina - 1) * POR_PAGINA + n]
end

local function posicaoNaPagina(n)
    local col = (n <= 3) and 1 or 2
    local row = (n <= 3) and n or (n - 3)
    return 38 + (col - 1) * 256, row
end

function Batalha.update(dt)
    Batalha.animTimer = Batalha.animTimer + dt
    for _, ini in ipairs(Batalha.inimigos or {}) do
        if (ini.hitFlash or 0) > 0 then ini.hitFlash = math.max(0, ini.hitFlash - dt) end
        if (ini.hitRecuo or 0) > 0 then ini.hitRecuo = math.max(0, ini.hitRecuo - dt * 110) end
    end
    if Batalha.heroi then
        if (Batalha.heroi.hitFlash or 0) > 0 then Batalha.heroi.hitFlash = math.max(0, Batalha.heroi.hitFlash - dt) end
        if (Batalha.heroi.hitRecuo or 0) > 0 then Batalha.heroi.hitRecuo = math.max(0, Batalha.heroi.hitRecuo - dt * 110) end
        if Batalha.heroi.animSprite then
            local cur = Batalha.heroi.animSprite.clipName
            if cur ~= "Attack" and cur ~= "Idle" then
                Batalha.heroi.animSprite:play("Idle", true, { loop = true, speed = 1.0 })
            end
            Batalha.heroi.animSprite:update(dt)
        end
    end
end

function Batalha.keypressed(key, heroi)
    if not Batalha.ativa or not Batalha.turnoHeroi then return end

    if key == "up" or key == "w" then proximoAlvoValido(-1); Som.tocar("ui", 1.1); return
    elseif key == "down" or key == "s" then proximoAlvoValido(1); Som.tocar("ui", 0.95); return end

    if Batalha.menuAberto == "principal" then
        if key == "1" then
            heroiAtacar(false)
        elseif key == "2" then
            heroiAtacar(true)
        elseif key == "3" then
            if heroi.podeMagia or (heroi.vantagens and heroi.vantagens.mago) then
                abrirSubmenu("magias")
            else
                adicionarLog("No Magic — trust your steel!")
            end
        elseif key == "4" then
            if #listarConsumiveisBatalha() == 0 then
                adicionarLog("No potions or buffs in your backpack!")
            else
                abrirSubmenu("itens")
            end
        elseif key == "5" then
            tentarFugir()
        end
    elseif Batalha.menuAberto == "magias" or Batalha.menuAberto == "itens" then
        if key == "escape" or key == "backspace" then Batalha.menuAberto = "principal"; return end
        if key == "left" or key == "a" then mudarPagina(heroi, -1); return end
        if key == "right" or key == "d" then mudarPagina(heroi, 1); return end
        local num = tonumber(key)
        local escolha = num and entradaDaPagina(listaDoMenu(heroi), num)
        if escolha then
            if Batalha.menuAberto == "magias" then heroiLancarMagia(escolha.id) else heroiUsarItem(escolha.slot) end
        end
    end
end

function Batalha.mousepressed(mx, my, button, heroi)
    if not Batalha.ativa or not Batalha.turnoHeroi or button ~= 1 then return end
    local _, h = love.graphics.getDimensions()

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
                if heroi.podeMagia or (heroi.vantagens and heroi.vantagens.mago) then abrirSubmenu("magias")
                else adicionarLog("No Magic — trust your steel!") end
            end },
            { x = 36,  y = barY + 74, w = 210, h = 46, fn = function()
                if #listarConsumiveisBatalha() == 0 then adicionarLog("No potions/buffs in your backpack!")
                else abrirSubmenu("itens") end
            end },
            { x = 254, y = barY + 74, w = 205, h = 46, fn = tentarFugir },
        }
        for _, b in ipairs(btns) do
            if mx >= b.x and mx <= b.x + b.w and my >= b.y and my <= b.y + b.h then
                b.fn(); return
            end
        end
    elseif Batalha.menuAberto == "magias" or Batalha.menuAberto == "itens" then
        local lista = listaDoMenu(heroi)
        if totalPaginas(lista) > 1 and my >= barY + 112 and my <= barY + 134 then
            if mx >= 38 and mx <= 130 then mudarPagina(heroi, -1); return end
            if mx >= 400 and mx <= 540 then mudarPagina(heroi, 1); return end
        end
        for n = 1, POR_PAGINA do
            local escolha = entradaDaPagina(lista, n)
            if escolha then
                local bx, row = posicaoNaPagina(n)
                local by = barY + 38 + (row - 1) * 28
                if mx >= bx and mx <= bx + 245 and my >= by and my <= by + 24 then
                    if Batalha.menuAberto == "magias" then heroiLancarMagia(escolha.id) else heroiUsarItem(escolha.slot) end
                    return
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
                local sxShake, syShake = Efeitos.getShakeOffset()
                local recuo = -(ini.hitRecuo or 0)
                local dx = ex - sz / 2 + 12 + recuo + sxShake
                local dy = ey + 32 - sz / 2 + syShake
                love.graphics.setColor(1, 1, 1, 1)
                love.graphics.draw(spr, dx, dy, 0, sc, sc)
                if (ini.hitFlash or 0) > 0 then
                    love.graphics.setBlendMode("add")
                    love.graphics.setColor(1, 1, 1, 0.85)
                    love.graphics.draw(spr, dx, dy, 0, sc, sc)
                    love.graphics.setBlendMode("alpha")
                end
            end

            UI.printSombra(ini.nome, ex + 96, ey + 10, nil, nil, isAlvo and P.ouro or P.pergaminho)

            UI.barra(ex + 96, ey + 32, 150, 10, ini.hp, ini.maxHp, ini.ehBoss and { 0.90, 0.55, 0.16 } or { 0.78, 0.22, 0.22 })
            UI.printSombra(string.format("%d/%d HP", ini.hp or 0, ini.maxHp or 1), ex + 96, ey + 46, nil, nil, P.cinza)
        end
    end

    UI.printSombra("[UP/DOWN ARROWS or CLICK] Choose Target", 36, h - 192, nil, nil, P.ouro)

    -- Herói à direita (24x24 @ 4x = 96x96)
    local hx, hy = w - 270, h * 0.38
    local sxShake, syShake = Efeitos.getShakeOffset()
    local recuo = (heroi.hitRecuo or 0)
    if heroi.animSprite then
        heroi.animSprite:setDirection("W")
        local fx = hx + recuo + sxShake
        local fy = hy + 28 + syShake
        heroi.animSprite:drawShadow(fx, fy, 1.30)
        heroi.animSprite:draw(fx, fy, 1.30)
        if (heroi.hitFlash or 0) > 0 then
            love.graphics.setBlendMode("add")
            heroi.animSprite:draw(fx, fy, 1.30, 0.75)
            love.graphics.setBlendMode("alpha")
        end
    else
        local sprH = sprites and (sprites[heroi.sprite] or sprites.guerreiro_1)
        if sprH then
            local dx = hx - 48 + recuo + sxShake
            local dy = hy - 68 + syShake
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.draw(sprH, dx, dy, 0, 4, 4)
            if (heroi.hitFlash or 0) > 0 then
                love.graphics.setBlendMode("add")
                love.graphics.setColor(1, 0.45, 0.40, 0.85)
                love.graphics.draw(sprH, dx, dy, 0, 4, 4)
                love.graphics.setBlendMode("alpha")
            end
        end
    end

    UI.printSombra(heroi.nome, hx - 130, hy + 36, 260, "center", P.ouro)

    UI.barra(hx - 90, hy + 58, 180, 10, heroi.hp, heroi.maxHp, { 0.24, 0.76, 0.32 })

    UI.printSombra(string.format("HP: %d/%d  |  MP: %d/%d", heroi.hp or 0, heroi.maxHp or 1, heroi.mana or 0, heroi.maxMana or 0),
        hx - 130, hy + 74, 260, "center", P.pergaminho)

    local _, _, txtAtk = HudStats.ataque(heroi)
    UI.printSombra(string.format("FEATS: %d/%d  |  ATK: %s", heroi.feats or 0, heroi.maxFeats or 1, txtAtk),
        hx - 130, hy + 94, 260, "center", P.ouro)

    local buffs = {}
    if (heroi.turnosPodanza or 0) > 0 then table.insert(buffs, "+" .. heroi.buffPodanza .. " POD(" .. heroi.turnosPodanza .. "t)") end
    if (heroi.turnosArmanza or 0) > 0 then table.insert(buffs, "+" .. heroi.buffArmanza .. " ARM(" .. heroi.turnosArmanza .. "t)") end
    if (heroi.turnosHazanza or 0) > 0 then table.insert(buffs, "+" .. heroi.buffHazanza .. " HAZ(" .. heroi.turnosHazanza .. "t)") end
    if (heroi.turnosArmadura or 0) > 0 then table.insert(buffs, "Shield(" .. heroi.turnosArmadura .. "t)") end
    if (heroi.turnosFuria or 0) > 0 then table.insert(buffs, "Fury(" .. heroi.turnosFuria .. "t)") end
    if (heroi.turnosRegen or 0) > 0 then table.insert(buffs, "Regen(" .. heroi.turnosRegen .. "t)") end
    if (heroi.turnosImuneStatus or 0) > 0 then table.insert(buffs, "Antidote(" .. heroi.turnosImuneStatus .. "t)") end
    if #buffs > 0 then
        UI.printSombra(table.concat(buffs, " | "), hx - 170, hy + 114, 340, "center", P.verdeOk)
    end
    local debuffs = {}
    if (heroi.turnosVeneno or 0) > 0 then table.insert(debuffs, "POISON -" .. (heroi.danoVeneno or 2) .. "(" .. heroi.turnosVeneno .. "t)") end
    if (heroi.turnosSangramento or 0) > 0 then table.insert(debuffs, "BLEED -" .. (heroi.danoSangramento or 1) .. "(" .. heroi.turnosSangramento .. "t)") end
    if #debuffs > 0 then
        UI.printSombra(table.concat(debuffs, " | "), hx - 170, hy + (#buffs > 0 and 130 or 114), 340, "center", P.vermelhoErro)
    end

    -- Painel inferior estilo Wizardry
    local barY = h - 165
    UI.painel(24, barY, w - 48, 140, P.painel, true)

    if Batalha.menuAberto == "principal" then
        UI.botao(36,  barY + 18, 135, 46, "[1] Attack", P.btnCriar)
        UI.botao(180, barY + 18, 145, 46, string.format("[2] Feat (%d)", heroi.feats or 0),
            (heroi.feats or 0) > 0 and P.btnOuro or P.btnNeutro, nil, (heroi.feats or 0) <= 0)
        local podeM = heroi.podeMagia or (heroi.vantagens and heroi.vantagens.mago)
        UI.botao(334, barY + 18, 125, 46, "[3] Spells", podeM and P.btnEscolher or P.btnNeutro, nil, not podeM)
        UI.botao(36,  barY + 74, 210, 46, "[4] Potions & Buffs", P.btnJogar)
        UI.botao(254, barY + 74, 205, 46, temBossNaTropa() and "[5] Boss (No Flee)" or "[5] Flee",
            temBossNaTropa() and P.btnVoltar or P.btnNeutro, nil, temBossNaTropa())
    elseif Batalha.menuAberto == "magias" or Batalha.menuAberto == "itens" then
        local ehMagia = Batalha.menuAberto == "magias"
        local lista = listaDoMenu(heroi)
        local total = totalPaginas(lista)
        if Batalha.pagina > total then Batalha.pagina = total end
        UI.printSombra(ehMagia and "SPELLS [1-6 or Click]  (ESC back):" or "POTIONS & BUFFS [1-6 or Click]  (ESC back):",
            38, barY + 12, nil, nil, ehMagia and P.ouro or P.verdeOk)
        for n = 1, POR_PAGINA do
            local e = entradaDaPagina(lista, n)
            if e then
                local bx, row = posicaoNaPagina(n)
                local texto, cor
                if ehMagia then
                    texto = string.format("[%d] %s (%d MP)", n, e.nome, e.custo)
                    cor = ((heroi.mana or 0) >= e.custo) and P.ciano or P.cinzaDesat
                else
                    texto = string.format("[%d] %s x%d", n, e.item.nome, e.item.qtd or 1)
                    cor = P.pergaminho
                end
                UI.printSombra(texto, bx, barY + 38 + (row - 1) * 28, nil, nil, cor)
            end
        end
        if total > 1 then
            UI.printSombra("< [A/Left]", 38, barY + 116, nil, nil, P.cinza)
            UI.printSombra(string.format("Page %d/%d", Batalha.pagina, total), 38, barY + 116, 502, "center", P.ouro)
            UI.printSombra("[D/Right] >", 400, barY + 116, 140, "right", P.cinza)
        end
    end

    if Efeitos and Efeitos.draw then
        local sx, sy = Efeitos.getShakeOffset()
        love.graphics.push()
        love.graphics.translate(sx, sy)
        Efeitos.draw()
        love.graphics.pop()
    end

    -- Log de batalha
    local logX = 560
    for i, msg in ipairs(Batalha.log) do
        UI.printSombra(msg, logX, barY + 16 + (i - 1) * 22, w - logX - 40, "left", P.pergaminho)
    end
    love.graphics.setColor(1, 1, 1, 1)
end

return Batalha
