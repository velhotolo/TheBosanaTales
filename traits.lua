-- =========================================================================
-- TRAITS.LUA — Vantagens e Desvantagens do Sistema Bosano
-- =========================================================================
local Traits = {}

Traits.VANTAGENS = {
    { id = "mago",        nome = "Mago",        custo = 1, desc = "Permite conjurar magias por nível" },
    { id = "mais_mana",   nome = "+ Mana",      custo = 1, desc = "+5 Mana máxima",
        onCreate = function(h) h.maxMana = (h.maxMana or 0) + 5 end },
    { id = "mais_vida",   nome = "+ Vida",      custo = 1, desc = "+5 HP máximo",
        onCreate = function(h) h.maxHp = (h.maxHp or 15) + 5 end },
    { id = "resistencia", nome = "Resistência", custo = 2, desc = "-2 de todo dano recebido",
        onDefense = function(_, dmg) return math.max(0, dmg - 2) end },
    { id = "manadrainer", nome = "Drena-Mana",  custo = 2, desc = "+2 Mana a cada golpe recebido",
        onHit = function(h, dmg) if dmg > 0 and (h.maxMana or 0) > 0 then h.mana = math.min(h.maxMana, (h.mana or 0) + 2) end end },
    { id = "pulo_duplo",  nome = "Golpe Firme", custo = 2, desc = "+2 de dano em ataques físicos",
        onAttack = function(_, dmg) return dmg > 0 and (dmg + 2) or 0 end },
    { id = "lutador",     nome = "Lutador",     custo = 2, desc = "+1d6 em todos os ataques" },
    { id = "regeneracao", nome = "Regeneração", custo = 2, desc = "Regenera 1 HP a cada 4 passos" },
    { id = "ambi",        nome = "Ambidestria", custo = 3, desc = "Golpe secundário (+50% de dano)" },
}

Traits.DESVANTAGENS = {
    { id = "medroso",     nome = "Medroso",        ganho = 4, desc = "-1d6 nos combates" },
    { id = "pele_mole",   nome = "Pele Mole",      ganho = 2, desc = "+2 de dano recebido" },
    { id = "amaldicoado", nome = "Amaldiçoado",    ganho = 2, desc = "1º dado sempre cai 1" },
    { id = "lento",       nome = "Lento",          ganho = 2, desc = "-2 no modificador de ataque" },
    { id = "ponto_fraco", nome = "Ponto Fraco",    ganho = 2, desc = "1 em 6 de sofrer dano crítico (+4)" },
    { id = "easy",        nome = "Fácil de Matar", ganho = 2, desc = "Cai ao chegar em 5 HP ou menos" },
    { id = "fragil",      nome = "Frágil",         ganho = 1, desc = "Perde 1 dado com HP na metade" },
    { id = "desastrado",  nome = "Desastrado",     ganho = 1, desc = "1 em 6 de chance de errar ataque",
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
