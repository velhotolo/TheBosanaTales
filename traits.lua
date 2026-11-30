local Traits = {}

Traits.VANTAGENS = {
    { id = "mago",        nome = "Mago",        custo = 3, desc = "Permite lançar magias por nível" },
    {
        id = "mais_mana",
        nome = "+ Mana",
        custo = 1,
        desc = "+3 Mana máxima",
        onCreate = function(h) h.maxMana = (h.maxMana or 0) + 3 end
    },
    {
        id = "mais_vida",
        nome = "+ Vida",
        custo = 1,
        desc = "+5 HP máximo",
        onCreate = function(h) h.maxHp = (h.maxHp or 10) + 5 end
    },
    {
        id = "resistencia",
        nome = "Resistência",
        custo = 2,
        desc = "-2 de todo dano recebido",
        onDefense = function(h, dmg) return math.max(0, dmg - 2) end
    },
    {
        id = "manadrainer",
        nome = "Drena-Mana",
        custo = 2,
        desc = "+2 mana a cada ataque recebido",
        onTurn = function(h, dmg) if dmg >= 0 then h.mana = math.min(h.maxMana, h.mana + 2) end end
    },
    {
        id = "pulo_duplo",
        nome = "Pulo Duplo",
        custo = 2,
        desc = "+2 de dano em ataques",
        onAttack = function(h, dmg) return dmg + 2 end
    },
    { id = "lutador",     nome = "Lutador",     custo = 2, desc = "+1d6 em todos os ataques" },
    { id = "regeneracao", nome = "Regeneração", custo = 4, desc = "Regenera 1 HP a cada 5 turnos" },
    { id = "ambi",        nome = "Ambidestria", custo = 4, desc = "Pode lutar com 2 armas" },
}

Traits.DESVANTAGENS = {
    { id = "medroso",     nome = "Medroso",        ganho = 4, desc = "-1d6 nos combates" },
    { id = "pele_mole",   nome = "Pele Mole",      ganho = 2, desc = "+2 de dano recebido" },
    { id = "amaldicoado", nome = "Amaldiçoado",    ganho = 2, desc = "1 dado sempre cai 1" },
    { id = "lento",       nome = "Lento",          ganho = 2, desc = "-2 no modificador de ataque" },
    { id = "ponto_fraco", nome = "Ponto Fraco",    ganho = 2, desc = "Chance de levar dano crítico" },
    { id = "easy",        nome = "Fácil de matar", ganho = 2, desc = "O personagem morre com 5 Hp ou menos" },
    { id = "fragil",      nome = "Frágil",         ganho = 1, desc = "O personagem perde 1 dado quando o Hp chega na metade (arredondado para baixo)" },
    {
        id = "desastrado",
        nome = "Desastrado",
        ganho = 1,
        desc = "1 em 6 de chance de errar o ataque",
        onAttack = function(h, dmg)
            if math.random(1, 6) == 1 then return 0 end
            return dmg
        end
    },
}

local porId = {}
for _, v in ipairs(Traits.VANTAGENS) do porId[v.id] = v end
for _, d in ipairs(Traits.DESVANTAGENS) do porId[d.id] = d end

function Traits.aplicar(heroi, hook, valor)
    for id, ativo in pairs(heroi.vantagens or {}) do
        if ativo and porId[id] and porId[id][hook] then
            valor = porId[id][hook](heroi, valor)
        end
    end
    for id, ativo in pairs(heroi.desvantagens or {}) do
        if ativo and porId[id] and porId[id][hook] then
            valor = porId[id][hook](heroi, valor)
        end
    end
    return valor
end

return Traits
