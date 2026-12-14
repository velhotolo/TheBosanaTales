-- =========================================================================
-- BESTIARIO.LUA — Fábrica de Monstros (Lê dados/monstros.lua)
-- =========================================================================
local Entidade = require("entidade")
local Monstros = require("dados.monstros")

local Bestiario = {}
Bestiario.mob = Monstros

function Bestiario.criar(id, x, y, bonusNivel)
    local molde = Monstros[id] or Monstros.slime
    local b = bonusNivel or 0

    local vCopy = {}
    for k, v in pairs(molde.vantagens or {}) do vCopy[k] = v end

    local mCopy = {}
    for i, m in ipairs(molde.magias or {}) do
        local cm = {}
        for k, v in pairs(m) do cm[k] = v end
        mCopy[i] = cm
    end

    local hpCalc = (molde.maxHp or 20) + (b * 6)

    return Entidade:new({
        id           = id,
        ehMonstro    = true,
        nome         = molde.nome or "Monstro",
        sprite       = molde.sprite or "slime",
        x            = x or 2,
        y            = y or 2,
        vivo         = true,
        podanza      = (molde.pod or 2) + b,
        hazanza      = molde.haz or 1,
        armanza      = (molde.arm or 1) + b,
        hp           = hpCalc,
        maxHp        = hpCalc,
        mana         = molde.mana or 0,
        maxMana      = molde.maxMana or 0,
        magias       = mCopy,
        vantagens    = vCopy,
        xpRecompensa = (molde.xp or 25) + (b * 15),
        ouroDrop     = molde.ouro or { 5, 12 },
        loot         = molde.loot,
        ehBoss       = molde.ehBoss or false,
        ehBossFinal  = molde.ehBossFinal or false,
        arma         = { id = "garras", nome = "Garras", tipo = "arma", bonus = 0, dano = 0 },
        armadura     = { id = "pele",   nome = "Couro",  tipo = "armadura", defesa = 0, bonus = 0 },
    })
end

return Bestiario
