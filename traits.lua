-- =========================================================================
-- TRAITS.LUA — Advantages and Disadvantages of the Bosano System
-- =========================================================================
local Traits = {}

Traits.VANTAGENS = {

    { id = "mais_mana",   nome = "+ Mana",      custo = 1, desc = "+8 Max Mana" },
    { id = "mais_vida",   nome = "+ Health",    custo = 1, desc = "+12 Max HP" },
    { id = "mais_feat",   nome = "+ Feat",    custo = 3, desc = "+2 Max Feats" },
    { id = "resistencia", nome = "Resistance",  custo = 1, desc = "-4 damage taken",
        onDefense = function(_, dmg) return math.max(0, dmg - 4) end },
    { id = "manadrainer", nome = "Mana Drain",  custo = 3, desc = "+1 Mana per hit",
        onHit = function(h, dmg) if dmg > 0 and (h.maxMana or 0) > 0 then h.mana = math.min(h.maxMana, (h.mana or 0) + 1) end end },
    { id = "pulo_duplo",  nome = "Firm Strike", custo = 2, desc = "+4 physical damage",
        onAttack = function(_, dmg) return dmg > 0 and (dmg + 4) or 0 end },
    { id = "regeneracao", nome = "Regeneration",custo = 1, desc = "Regens 1 HP every 4 steps" },
    { id = "ambi",        nome = "Ambidexterity", custo = 3, desc = "+50% damage" },
    { id = "reflexes",        nome = "Super Reflexes", custo = 2, desc = "+1d6 defense" },
    { id = "luck",        nome = "Lucky", custo = 2, desc = "one die is always 6" },
    { id = "masteradaga",   nome = "Master: Daggers",    custo = 1, desc = "+4 Dmg" },
    { id = "masterlanca",   nome = "Master: Spears",    custo = 2, desc = "+4 Dmg" },
    { id = "masterespada",   nome = "Master: Swords",    custo = 3, desc = "+6 Dmg" },
    { id = "mastermachado",   nome = "Master: Axes",    custo = 3, desc = "+8 Dmg" },
    { id = "mastercajado",   nome = "Master: Staff",    custo = 2, desc = "+24 Mana" },
    { id = "mastermartelo",   nome = "Master: Hammer",    custo = 3, desc = "+8 Dmg" },

}

Traits.DESVANTAGENS = {
    { id = "medroso",     nome = "Cowardly",       ganho = 2, desc = "-1d6 in combat" },
    { id = "pele_mole",   nome = "Soft Skin",      ganho = 1, desc = "Takes +2 damage" },
    { id = "amaldicoado", nome = "Cursed",         ganho = 1, desc = "1st die is always 1" },
    { id = "lento",       nome = "Slow",           ganho = 1, desc = "-2 to attack mod" },
    { id = "ponto_fraco", nome = "Weak Spot",      ganho = 1, desc = "1 in 6 chance of taking crit" },
    { id = "easy",        nome = "Easy to Kill",   ganho = 2, desc = "Falls at 5 HP or less" },
    { id = "hemofilia",   nome = "Hemophila",      ganho = 2, desc = "Loses 1 HP/turn for 10 turns" },
    { id = "curadevagar", nome = "Bad healing",    ganho = 3, desc = "Cure only 40% from healing items" },
    { id = "fragil",      nome = "Fragile",        ganho = 2, desc = "Loses 1 die at half HP" },
    { id = "desastrado",  nome = "Clumsy",         ganho = 1, desc = "1 in 6 chance to miss attack",
        onAttack = function(_, dmg)
            if math.random(1, 6) == 1 then return 0 end
            return dmg
        end },
}

local porId = {}
for _, v in ipairs(Traits.VANTAGENS) do porId[v.id] = v end
for _, d in ipairs(Traits.DESVANTAGENS) do porId[d.id] = d end

function Traits.obter(id)
    return porId[id]
end

function Traits.aplicar(heroi, hook, valor)
    if not heroi then return valor end
    for id, ativo in pairs(heroi.vantagens or {}) do
        if ativo and porId[id] and porId[id][hook] then
            local r = porId[id][hook](heroi, valor)
            if r ~= nil then valor = r end
        end
    end
    for id, ativo in pairs(heroi.desvantagens or {}) do
        if ativo and porId[id] and porId[id][hook] then
            local r = porId[id][hook](heroi, valor)
            if r ~= nil then valor = r end
        end
    end
    return valor
end

return Traits
