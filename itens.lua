-- =========================================================================
-- ITENS.LUA — Unified Loader for Weapons, Armor, Rings, Potions, and Buffs
-- Edite os itens diretamente em dados/armas.lua, dados/armaduras.lua,
-- dados/aneis.lua, dados/pocoes.lua e dados/buffs.lua!
-- =========================================================================
local Itens = {
    catalogo = {},
    porTipo  = { arma = {}, armadura = {}, anel = {}, pocao = {}, buff = {} }
}

local function registrar(caminho, tipo)
    local tabela = require(caminho)
    for id, dados in pairs(tabela) do
        assert(not Itens.catalogo[id], "ERROR: Duplicate item id in dados/: " .. tostring(id))
        local item = {}
        for k, v in pairs(dados) do item[k] = v end
        item.id   = id
        item.tipo = tipo

        if tipo == "arma" then
            item.bonus = item.bonus or item.dano or 1
            item.dano  = item.bonus
        elseif tipo == "armadura" then
            item.defesa = item.defesa or item.bonus or 1
            item.bonus  = item.defesa
        elseif tipo == "pocao" or tipo == "buff" then
            item.empilhavel = true
            item.maxPilha   = item.maxPilha or 12
        end

        Itens.catalogo[id] = item
        table.insert(Itens.porTipo[tipo], id)
    end
    table.sort(Itens.porTipo[tipo])
end

registrar("dados.armas",     "arma")
registrar("dados.armaduras", "armadura")
registrar("dados.aneis",     "anel")
registrar("dados.pocoes",    "pocao")
registrar("dados.buffs",     "buff")

-- Executa o efeito de uma poção ou buff sem precisar guardar funções na tabela do save!
function Itens.aplicarConsumivel(item, alvo)
    if not item or not alvo then return false, "Invalid target or item." end
    local molde = Itens.catalogo[item.id] or item

    if molde.curaTotal then
        if alvo.hp >= alvo.maxHp then
            return false, alvo.nome .. " is already at full health!"
        end
        local curado = alvo.maxHp - alvo.hp
        alvo.hp = alvo.maxHp
        return true, string.format("%s restored full health (+%d HP)!", alvo.nome, curado)
    end

    if molde.cura and molde.cura > 0 then
        if alvo.hp >= alvo.maxHp then
            return false, alvo.nome .. " is already at full health!"
        end
        local antes = alvo.hp
        alvo.hp = math.min(alvo.maxHp, alvo.hp + molde.cura)
        return true, string.format("%s recovered +%d HP!", alvo.nome, alvo.hp - antes)
    end

    if molde.mana and molde.mana > 0 then
        if (alvo.maxMana or 0) <= 0 then
            return false, alvo.nome .. " does not use Mana!"
        end
        if (alvo.mana or 0) >= alvo.maxMana then
            return false, alvo.nome .. " is already at full Mana!"
        end
        local antes = alvo.mana or 0
        alvo.mana = math.min(alvo.maxMana, antes + molde.mana)
        return true, string.format("%s recovered +%d Mana!", alvo.nome, alvo.mana - antes)
    end

    if molde.feats and molde.feats > 0 then
        if (alvo.feats or 0) >= (alvo.maxFeats or 1) then
            return false, alvo.nome .. " already has full Feats!"
        end
        local antes = alvo.feats or 0
        alvo.feats = math.min(alvo.maxFeats, antes + molde.feats)
        return true, string.format("%s recovered +%d Feats!", alvo.nome, alvo.feats - antes)
    end

    if molde.buff then
        local b = molde.buff
        if b.tipo == "podanza" then
            alvo.buffPodanza   = math.max(alvo.buffPodanza or 0, b.valor)
            alvo.turnosPodanza = b.turnos
            return true, string.format("%s gained +%d Podanza for %d turns!", alvo.nome, b.valor, b.turnos)
        elseif b.tipo == "hazanza" then
            alvo.buffHazanza   = math.max(alvo.buffHazanza or 0, b.valor)
            alvo.turnosHazanza = b.turnos
            return true, string.format("%s gained +%d Hazanza for %d turns!", alvo.nome, b.valor, b.turnos)
        elseif b.tipo == "armanza" then
            alvo.absorcaoArmadura = math.max(alvo.absorcaoArmadura or 0, b.valor)
            alvo.turnosArmadura   = b.turnos
            return true, string.format("%s absorbs %d damage for %d turns!", alvo.nome, b.valor, b.turnos)
        elseif b.tipo == "furia" then
            alvo.buffFuria      = math.max(alvo.buffFuria or 0, b.valor)
            alvo.turnosFuria    = b.turnos
            return true, string.format("%s entered Fury (+%dd6 for %d turns)!", alvo.nome, b.valor, b.turnos)
        elseif b.tipo == "regen" then
            alvo.buffRegen   = math.max(alvo.buffRegen or 0, b.valor)
            alvo.turnosRegen = b.turnos
            return true, string.format("%s will regenerate +%d HP/turn for %d turns!", alvo.nome, b.valor, b.turnos)
        end
    end

    return false, "This item has no usable effect."
end

function Itens.descrever(item)
    if not item then return "" end
    local molde = Itens.catalogo[item.id] or item
    if molde.desc and molde.desc ~= "" then return molde.desc end
    if molde.tipo == "arma" then return "+" .. (molde.bonus or 0) .. " Damage" end
    if molde.tipo == "armadura" then return "+" .. (molde.defesa or 0) .. " Defense" end
    if molde.cura then return "+" .. molde.cura .. " HP" end
    if molde.mana then return "+" .. molde.mana .. " Mana" end
    return ""
end

-- Cria uma cópia rasa pura (sem funções, 100% serializável no save!)
function Itens.criar(id)
    local molde = Itens.catalogo[id]
    if not molde then return nil end
    local novo = {}
    for k, v in pairs(molde) do
        if type(v) == "table" then
            local sub = {}
            for sk, sv in pairs(v) do sub[sk] = sv end
            novo[k] = sub
        elseif type(v) ~= "function" then
            novo[k] = v
        end
    end
    return novo
end

function Itens.obter(id)
    return Itens.criar(id) or { id = tostring(id), nome = tostring(id), tipo = "desconhecido", preco = 0 }
end

-- Tabelas de loot progressivo por Ato (1 a 6)
local TABELA_LOOT = {
    [1] = {
        pocoes = { "pocao_cura_leve", "pocao_hanzana", "pedra_amolar" },
        armas  = { "adaga_madeira", "porrete_osso", "faca_pedra", "lanca_bambu", "machado_pedra", "varinha_lascada" },
        aneis  = { "anel_cobre" }
    },
    [2] = {
        pocoes = { "pocao_cura_leve", "pocao_cura_moderada", "pocao_hanzana", "pocao_hanzanabil", "oleo_regeneracao" },
        armas  = { "adaga_bronze", "espada_bronze", "machado_bronze", "maca_bronze", "lanca_bronze", "cajado_bronze" },
        aneis  = { "anel_cobre", "anel_podanza", "anel_hazanza" }
    },
    [3] = {
        pocoes = { "pocao_cura_moderada", "pocao_bosana", "pocao_hanzanabil", "pocao_podanza", "pocao_armanza", "pocao_furia" },
        armas  = { "adaga_ferro", "espada_ferro", "machado_ferro", "martelo_ferro", "lanca_ferro", "cajado_freixo" },
        aneis  = { "anel_podanza", "anel_armanza", "anel_eter" }
    },
    [4] = {
        pocoes = { "pocao_bosana", "elixir_eter", "pocao_xibalahanzaril", "pocao_podanza", "pocao_armanza", "tonico_proeza" },
        armas  = { "rapieira_aco", "espada_aco", "machadinha_aco", "martelo_guerra_aco", "alabarda_aco", "lamina_prata", "varinha_prateada" },
        aneis  = { "anel_armanza", "anel_eter", "anel_vitalidade" }
    },
    [5] = {
        pocoes = { "pocao_bosana", "pocao_xibalahanzaril", "pocao_podanza", "pocao_armanza", "pocao_dalibosilbosana", "pocao_furia" },
        armas  = { "cimitarra_obsidiana", "montante_titanio", "machado_titanio", "maca_estelar_titanio", "lanca_obsidiana", "cetro_arcano_cristal" },
        aneis  = { "anel_vitalidade", "anel_eter" }
    },
    [6] = {
        pocoes = { "pocao_bosana", "pocao_xibalahanzaril", "pocao_dalibosilbosana", "pocao_podanza", "pocao_armanza", "tonico_proeza" },
        armas  = { "montante_titanio", "machado_titanio", "tridente_profundezas", "glaive_adamante", "cetro_arcano_cristal" },
        aneis  = { "anel_vitalidade", "coroa_abissal" }
    }
}

local ARMAS_BOSANAS = { "espada_bosana", "machado_bosano", "lanca_bosana", "martelo_bosano", "cajado_bosano" }

function Itens.sortearItem(andar)
    andar = math.max(1, andar or 1)
    local ato = math.min(6, math.max(1, math.ceil(andar / 6)))
    local tier = TABELA_LOOT[ato]

    local chanceBosana = (andar >= 31 and 4) or (andar >= 25 and 2) or (andar >= 13 and 1) or 0
    if chanceBosana > 0 and math.random(100) <= chanceBosana then
        return Itens.criar(ARMAS_BOSANAS[math.random(#ARMAS_BOSANAS)])
    end

    local roll = math.random(100)
    if roll <= 55 then
        return Itens.criar(tier.pocoes[math.random(#tier.pocoes)])
    elseif roll <= 88 then
        return Itens.criar(tier.armas[math.random(#tier.armas)])
    else
        return Itens.criar(tier.aneis[math.random(#tier.aneis)])
    end
end

return Itens
