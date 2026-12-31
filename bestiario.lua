-- =========================================================================
-- BESTIARIO.LUA — Monster Factory (MODO VOVOGAROTO — Escala Desafiadora)
-- Reads dados/monstros.lua
-- =========================================================================
local Entidade = require("entidade")
local Monstros = require("dados.monstros")

local Bestiario = {}
Bestiario.mob = Monstros

-- Preset ativo: "normal" | "dificil" | "vovogaroto"
Bestiario.DIFICULDADE = "facil"

local PRESETS = {
    facil     = { hp = 0.80, pod = 0.90, arm = 0.80, mag = 0.80, bossHp = 1.00, bossPod = 1.00 },
    normal     = { hp = 1.00, pod = 1.00, arm = 1.00, mag = 1.00, bossHp = 1.25, bossPod = 1.15 },
    dificil    = { hp = 1.35, pod = 1.20, arm = 1.20, mag = 1.25, bossHp = 1.65, bossPod = 1.30 },
    vovogaroto = { hp = 1.65, pod = 1.35, arm = 1.35, mag = 1.45, bossHp = 2.20, bossPod = 1.45 },
}

-- Infere o patamar do monstro mesmo quando main.lua chama Bestiario.criar(id, x, y, 0)
-- Comeco (tier 1): leve aumento | Meio (tier 2): pau a pau pesado | Final (tier 3): brutal
local function calcularMultiplicadorTier(molde, b)
    local xpBase = molde.xp or 25
    local hpBase = molde.maxHp or 20

    -- Patamar 1 (Comeco — Ato I / Lv 1-10): facil-justo, sem ser passeio
    if xpBase <= 45 and hpBase <= 35 and b <= 2 then
        return { hp = 1.05, pod = 1.05, arm = 1.00, mag = 1.10 }
        -- Patamar 2 (Meio — Atos II-IV / Lv 11-30): igual pra igual, exige Feats/Curas/Buffs
    elseif xpBase <= 160 and hpBase <= 120 and b <= 8 then
        return { hp = 1.45, pod = 1.25, arm = 1.25, mag = 1.35 }
        -- Patamar 3 (Final — Atos V-VI / Lv 31-50): VOVOGAROTO (aguenta Dragon Breath / Oreon)
    else
        return { hp = 2.15, pod = 1.45, arm = 1.45, mag = 1.65 }
    end
end

function Bestiario.criar(id, x, y, bonusNivel)
    local molde = Monstros[id] or Monstros.slime
    local b = math.max(0, bonusNivel or 0)
    local preset = PRESETS[Bestiario.DIFICULDADE] or PRESETS.vovogaroto
    local tier = calcularMultiplicadorTier(molde, b)

    local vCopy = {}
    for k, v in pairs(molde.vantagens or {}) do vCopy[k] = v end

    -- Escala nao-linear por bonusNivel (evita que Lv 30-50 derreta monstros)
    local curvaHp  = math.floor((b ^ 1.38) * 10)
    local curvaPod = math.floor((b ^ 1.22) * 1.6)
    local curvaArm = math.floor((b ^ 1.20) * 1.4)

    -- Multiplicadores finais
    local multHp  = tier.hp  * preset.hp
    local multPod = tier.pod * preset.pod
    local multArm = tier.arm * preset.arm
    local multMag = tier.mag * preset.mag

    if molde.ehBoss then
        multHp  = multHp  * preset.bossHp
        multPod = multPod * preset.bossPod
        multArm = multArm * 1.20
    end
    if molde.ehBossFinal then
        -- Chefe final calibrado para segurar Full Heal, Diamond Barrier, Cataclismo e Oreon
        multHp  = multHp  * 1.45
        multPod = multPod * 1.20
        multArm = multArm * 1.15
    end

    local hpCalc  = math.max(10, math.floor(((molde.maxHp or 20) + curvaHp)  * multHp))
    local podCalc = math.max(2,  math.floor(((molde.pod   or 2)  + curvaPod) * multPod))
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
        if cm.chanceUso and (molde.ehBoss or tier.mag >= 1.35) then
            cm.chanceUso = math.min(75, cm.chanceUso + 15)
        end
        mCopy[i] = cm
    end

    local manaCalc = math.floor((molde.maxMana or molde.mana or 0) * (1 + b * 0.15))
    local xpCalc   = math.floor(((molde.xp or 25) + (b * 22)) * (tier.hp >= 1.45 and 1.25 or 1.0))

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
        armadura     = { id = "pele",   nome = "Hide",  tipo = "armadura", defesa = 0, bonus = 0 },
    })
end

return Bestiario
