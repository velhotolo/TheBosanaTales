-- =========================================================================
-- NIVEL.LUA — Motor de XP, Level Up e Recalculo de Maximos pelos Valores Base
-- Requer: dados/progressao.lua
-- =========================================================================
local Progressao = require("dados.progressao")

local Nivel = {}

-- Curva de XP necessaria para passar do nivel `nv` para `nv + 1`
function Nivel.xpProximo(nv)
    if nv >= 50 then return math.huge end
    return math.floor((100 * (nv ^ 1.65)) / 10) * 10
end

-- Normaliza o nome da classe ("Guerreiro"/"Warrior" -> "guerreiro", "Ladino"/"Rogue" -> "especialista")
local function normalizarClasse(classe)
    if not classe then return "guerreiro" end
    local k = tostring(classe):lower()
    if k == "warrior" then k = "guerreiro" end
    if k == "ladino" or k == "rogue" or k == "specialist" then k = "especialista" end
    if k == "mage" or k == "wizard" then k = "mago" end
    return k
end

-- Retorna a tabela de ganhos do nivel alvo para a classe
function Nivel.obterGanho(classe, nivelAlvo)
    local tab = Progressao[normalizarClasse(classe)]
    if not tab then return nil end
    return tab[nivelAlvo]
end

-- -------------------------------------------------------------------------
-- RECALCULO DE MAXIMOS A PARTIR DOS VALORES BASE
-- -------------------------------------------------------------------------
function Nivel.recalcularMaximos(h, armasCatalogo)
    h.hpBase     = h.hpBase     or h.maxHp    or h.hp    or 15
    h.manaBase   = h.manaBase   or h.maxMana  or h.mana  or 0
    h.featsBase  = h.featsBase  or h.maxFeats or h.feats or 2

    h.podanzaBase = h.podanzaBase or h.podanza or 0
    h.hazanzaBase = h.hazanzaBase or h.hazanza or 0
    h.armanzaBase = h.armanzaBase or h.armanza or 0

    local deltaArm = math.max(0, (h.armanza or 0) - h.armanzaBase)
    local deltaPod = math.max(0, (h.podanza or 0) - h.podanzaBase)
    local deltaHaz = math.max(0, (h.hazanza or 0) - h.hazanzaBase)

    local bonusHpPorArmanza    = math.floor(h.hpBase    * (deltaArm * 0.10))
    local bonusFeatsPorAtrib   = math.floor(h.featsBase * ((deltaPod + deltaHaz) * 0.10))
    local bonusManaPorHazanza  = math.floor(h.manaBase  * (deltaHaz * 0.15))

    -- Passiva do Mago (Nv 4): Mana from Staves
    local bonusManaCajado = 0
    if h.habilidades and h.habilidades["mana_from_staves"] then
        local arma = h.arma
        if (not arma or not arma.manaBonus) and armasCatalogo then
            local armaId = h.armaId or (arma and arma.id)
            if armaId and armasCatalogo[armaId] then arma = armasCatalogo[armaId] end
        end
        if arma and arma.manaBonus then
            bonusManaCajado = arma.manaBonus
        end
    end

    h.maxHp    = h.hpBase    + (h.hpRoladoNivel   or 0) + bonusHpPorArmanza
    h.maxFeats = h.featsBase + (h.featsBonusNivel or 0) + bonusFeatsPorAtrib
    h.maxMana  = h.manaBase  + bonusManaPorHazanza      + bonusManaCajado
end

-- -------------------------------------------------------------------------
-- APLICA 1 LEVEL UP NO HEROI
-- -------------------------------------------------------------------------
function Nivel.subir(h, armasCatalogo, recalcularFn)
    if (h.nivel or 1) >= 50 then
        return { "Nivel maximo (50) alcancado!" }
    end

    h.nivel = (h.nivel or 1) + 1
    local classeRef = h.classeId or h.classe
    local ganho = Nivel.obterGanho(classeRef, h.nivel) or {}
    local resumo = { "LEVEL UP! Alcancou o Nivel " .. h.nivel .. "!" }

    -- 1. HP rolado (1d6, 1d4, 1d5, 1d3 ou 0)
    if ganho.hpDado and ganho.hpDado > 0 then
        local rolado = math.random(1, ganho.hpDado)
        h.hpRoladoNivel = (h.hpRoladoNivel or 0) + rolado
        resumo[#resumo + 1] = string.format("+%d HP (1d%d)", rolado, ganho.hpDado)
    end

    -- 2. Feats diretos e atributos (usa `hazanza` conforme entidade.lua)
    if (ganho.feats or 0) > 0 then
        h.featsBonusNivel = (h.featsBonusNivel or 0) + ganho.feats
        resumo[#resumo + 1] = "+" .. ganho.feats .. " Max Feats"
    end
    if (ganho.pod or 0) > 0 then
        h.podanza = (h.podanza or 0) + ganho.pod
        resumo[#resumo + 1] = "+" .. ganho.pod .. " Podanza"
    end
    if (ganho.han or 0) > 0 then
        h.hazanza = (h.hazanza or 0) + ganho.han
        resumo[#resumo + 1] = "+" .. ganho.han .. " Hazanza"
    end
    if (ganho.arm or 0) > 0 then
        h.armanza = (h.armanza or 0) + ganho.arm
        resumo[#resumo + 1] = "+" .. ganho.arm .. " Armanza"
    end

    -- 3. Pericias: so sobe se o heroi ja tiver a pericia
    h.bonusPericia = h.bonusPericia or { cura = 0, combate = 0, magia = 0, lore = 0 }
    for id, val in pairs(ganho.pericias or {}) do
        local possui = h.pericias and (h.pericias[id] or (id == "combate" and h.pericias.luta))
        if val > 0 and possui then
            h.bonusPericia[id] = (h.bonusPericia[id] or 0) + val
            resumo[#resumo + 1] = string.format("Skill %s +%d", id, val)
        end
    end

    -- 4. Habilidade nova (passiva ou ativa)
    if ganho.habilidade then
        h.habilidades = h.habilidades or {}
        h.habilidades[ganho.habilidade.id] = ganho.habilidade
        resumo[#resumo + 1] = string.format(
            "NEW ABILITY (%s): %s - %s",
            ganho.habilidade.tipo:upper(),
            ganho.habilidade.nome,
            ganho.habilidade.desc
        )
    end

    -- 5. Recalcula maximos a partir dos valores base + acumulados e restaura recursos
    if recalcularFn then
        recalcularFn(h, armasCatalogo)
    else
        Nivel.recalcularMaximos(h, armasCatalogo)
    end
    h.hp, h.mana, h.feats = h.maxHp, h.maxMana, h.maxFeats
    h.xpProximo = Nivel.xpProximo(h.nivel)

    return resumo
end

-- -------------------------------------------------------------------------
-- ADICIONA XP E DISPARA QUANTOS LEVEL UPS FOREM NECESSARIOS
-- -------------------------------------------------------------------------
function Nivel.ganharXP(h, quantidade, armasCatalogo, recalcularFn)
    h.xp = (h.xp or 0) + (quantidade or 0)
    local subiu = false
    local todasLinhas = {}

    while (h.nivel or 1) < 50 do
        local nec = Nivel.xpProximo(h.nivel or 1)
        if h.xp < nec then break end
        h.xp = h.xp - nec
        subiu = true
        local linhas = Nivel.subir(h, armasCatalogo, recalcularFn)
        for _, l in ipairs(linhas) do
            todasLinhas[#todasLinhas + 1] = l
        end
    end

    h.xpProximo = Nivel.xpProximo(h.nivel or 1)
    return subiu, todasLinhas
end

return Nivel
