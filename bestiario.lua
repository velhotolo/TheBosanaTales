-- =========================================================================
-- BESTIARIO.LUA — Monster Factory (Corrigido: Facil/Normal sem inflacao)
-- Reads dados/monstros.lua
-- =========================================================================
local Entidade = require("entidade")
local Monstros = require("dados.monstros")

local Bestiario = {}
Bestiario.mob = Monstros

-- Preset ativo: "facil" | "normal" | "dificil" | "vovogaroto"
Bestiario.DIFICULDADE = "normal"

local PRESETS = {
    facil      = { hp = 0.75, pod = 0.85, arm = 0.75, mag = 0.75, bossHp = 0.95, bossPod = 0.95, bossArm = 1.00, finalHp = 1.00, finalPod = 1.00, finalArm = 1.00, usaTier = false },
    normal     = { hp = 1.00, pod = 1.00, arm = 1.00, mag = 1.00, bossHp = 1.10, bossPod = 1.05, bossArm = 1.05, finalHp = 1.15, finalPod = 1.05, finalArm = 1.05, usaTier = false },
    dificil    = { hp = 1.25, pod = 1.15, arm = 1.15, mag = 1.20, bossHp = 1.35, bossPod = 1.20, bossArm = 1.15, finalHp = 1.25, finalPod = 1.15, finalArm = 1.10, usaTier = true  },
    vovogaroto = { hp = 1.50, pod = 1.30, arm = 1.25, mag = 1.35, bossHp = 1.65, bossPod = 1.35, bossArm = 1.20, finalHp = 1.45, finalPod = 1.20, finalArm = 1.15, usaTier = true  },
}

-- Escala de patamar aplicada SOMENTE nos modos "dificil" e "vovogaroto".
-- Em "facil" e "normal", os multiplicadores do preset sao respeitados diretamente.
local function calcularMultiplicadorTier(molde, b, preset)
    if not (preset and preset.usaTier) then
        return { hp = 1.00, pod = 1.00, arm = 1.00, mag = 1.00 }
    end

    local xpBase = molde.xp or 25
    local hpBase = molde.maxHp or 20

    -- Patamar 1 (Comeco — Ato I)
    if xpBase <= 45 and hpBase <= 35 and b <= 2 then
        return { hp = 1.00, pod = 1.00, arm = 1.00, mag = 1.00 }
        -- Patamar 2 (Meio — Atos II-IV)
    elseif xpBase <= 160 and hpBase <= 120 and b <= 8 then
        return { hp = 1.15, pod = 1.10, arm = 1.10, mag = 1.15 }
        -- Patamar 3 (Final — Atos V-VI)
    else
        return { hp = 1.35, pod = 1.20, arm = 1.20, mag = 1.25 }
    end
end

function Bestiario.criar(id, x, y, bonusNivel)
    local molde = Monstros[id] or Monstros.slime
    local b = math.max(0, bonusNivel or 0)
    local preset = PRESETS[Bestiario.DIFICULDADE] or PRESETS.normal
    local tier = calcularMultiplicadorTier(molde, b, preset)

    local vCopy = {}
    for k, v in pairs(molde.vantagens or {}) do vCopy[k] = v end

    -- Escala opcional por bonusNivel (quando chamado com b > 0)
    local curvaHp  = math.floor((b ^ 1.25) * 8)
    local curvaPod = math.floor((b ^ 1.10) * 1.2)
    local curvaArm = math.floor((b ^ 1.10) * 1.0)

    -- Multiplicadores finais
    local multHp  = tier.hp  * preset.hp
    local multPod = tier.pod * preset.pod
    local multArm = tier.arm * preset.arm
    local multMag = tier.mag * preset.mag

    if molde.ehBoss then
        multHp  = multHp  * (preset.bossHp  or 1.00)
        multPod = multPod * (preset.bossPod or 1.00)
        multArm = multArm * (preset.bossArm or 1.00)
    end
    if molde.ehBossFinal then
        multHp  = multHp  * (preset.finalHp  or 1.00)
        multPod = multPod * (preset.finalPod or 1.00)
        multArm = multArm * (preset.finalArm or 1.00)
    end

    local hpCalc  = math.max(10, math.floor(((molde.maxHp or 20) + curvaHp)  * multHp))
    local podCalc = math.max(1,  math.floor(((molde.pod   or 2)  + curvaPod) * multPod))
    local armCalc = math.max(1,  math.floor(((molde.arm   or 1)  + curvaArm) * multArm))
    local hazCalc = math.max(1,  math.floor((molde.haz    or 1)  + (b * 0.5)))

    -- Copia e escala magias do monstro (se tiver)
    local mCopy = {}
    for i, m in ipairs(molde.magias or {}) do
        local cm = {}
        for k, v in pairs(m) do cm[k] = v end
        if cm.potencia then
            cm.potencia = math.max(2, math.floor((cm.potencia + curvaPod) * multMag))
        end
        if cm.chanceUso and preset.usaTier and (molde.ehBoss or tier.mag >= 1.20) then
            cm.chanceUso = math.min(75, cm.chanceUso + 10)
        end
        mCopy[i] = cm
    end

    local manaCalc = math.floor((molde.maxMana or molde.mana or 0) * (1 + b * 0.15))
    local xpCalc   = math.floor(((molde.xp or 25) + (b * 22)) * (tier.hp >= 1.15 and 1.20 or 1.0))

    return Entidade:new({
        id           = id,
        ehMonstro    = true,
        nome         = molde.nome or "Monster",
        sprite       = molde.sprite or "slime",
        x            = x or 2,
        y            = y or 2,
        vivo         = true,
        podanza      = podCalc,
        hazanza      = hazCalc,
        armanza      = armCalc,
        hp           = hpCalc,
        maxHp        = hpCalc,
        mana         = manaCalc,
        maxMana      = manaCalc,
        magias       = mCopy,
        vantagens    = vCopy,
        dadosExtras  = molde.dadosExtras or molde.dados_extras or 0,
        xpRecompensa = xpCalc,
        ouroDrop     = molde.ouro or { 5, 12 },
        loot         = molde.loot,
        ehBoss       = molde.ehBoss or false,
        ehBossFinal  = molde.ehBossFinal or false,
        arma         = { id = "garras", nome = "Claws", tipo = "arma", bonus = 0, dano = 0 },
        armadura     = { id = "pele",   nome = "Hide",  tipo = "armadura", defesa = 0, bonus = 0, rd = 0 },
    })
end

return Bestiario
