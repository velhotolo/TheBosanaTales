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
            item.rd     = item.rd or 0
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

    -- 1. Pure Antidote (limpaStatus): cures poison, bleeding, paralysis, confusion + 3t immunity!
    if molde.limpaStatus then
        local curados = {}
        if (alvo.turnosVeneno or 0) > 0 then
            alvo.turnosVeneno, alvo.danoVeneno = 0, 0
            table.insert(curados, "poison")
        end
        if (alvo.turnosSangramento or 0) > 0 then
            alvo.turnosSangramento, alvo.danoSangramento = 0, 0
            table.insert(curados, "bleeding")
        end
        if alvo.paralisado then
            alvo.paralisado = false
            table.insert(curados, "paralysis")
        end
        if alvo.confuso then
            alvo.confuso = false
            table.insert(curados, "confusion")
        end
        local jaImune = (alvo.turnosImuneStatus or 0) >= 3
        if #curados == 0 and jaImune then
            return false, alvo.nome .. " already has Pure Antidote immunity active!"
        end
        alvo.turnosImuneStatus = math.max(alvo.turnosImuneStatus or 0, 3)
        if #curados > 0 then
            return true, string.format("%s cured %s and gained Status Immunity (3 turns)!",
                alvo.nome, table.concat(curados, ", "))
        end
        return true, string.format("%s drank Pure Antidote: Status & Poison Immunity for 3 turns!", alvo.nome)
    end

    -- 2. Hemostatic Bandage (limpaSangramento + optional heal)
    if molde.limpaSangramento then
        local estancou = (alvo.turnosSangramento or 0) > 0
        local podeCurar = (molde.cura or 0) > 0 and (alvo.hp or 0) < (alvo.maxHp or 1)
        if not estancou and not podeCurar then
            return false, alvo.nome .. " is not bleeding and is already at full health!"
        end
        alvo.turnosSangramento, alvo.danoSangramento = 0, 0
        local partes = {}
        if estancou then table.insert(partes, "stopped bleeding") end
        if podeCurar then
            local antes = alvo.hp
            alvo.hp = math.min(alvo.maxHp, alvo.hp + molde.cura)
            table.insert(partes, string.format("+%d HP", alvo.hp - antes))
        end
        return true, string.format("%s used %s (%s)!", alvo.nome, molde.nome or "Bandage", table.concat(partes, ", "))
    end

    -- 3. Restorative Potions (supports single AND multi-resource elixirs like Ambrosia / Hero's Elixir)
    local temRestauracao = molde.curaTotal or (molde.cura and molde.cura > 0)
        or molde.manaTotal or (molde.mana and molde.mana > 0)
        or molde.featsTotal or (molde.feats and molde.feats > 0)

    if temRestauracao then
        local efeitosMsg = {}
        local aplicou = false
        local motivoFalha = nil

        if molde.curaTotal then
            if (alvo.hp or 0) < (alvo.maxHp or 1) then
                local curado = alvo.maxHp - alvo.hp
                alvo.hp = alvo.maxHp
                table.insert(efeitosMsg, string.format("+%d HP (Full)", curado))
                aplicou = true
            else
                motivoFalha = alvo.nome .. " is already at full health!"
            end
        elseif molde.cura and molde.cura > 0 then
            if (alvo.hp or 0) < (alvo.maxHp or 1) then
                local antes = alvo.hp
                local ganho = molde.cura
                if alvo.desvantagens and alvo.desvantagens.curadevagar then
                    ganho = math.max(1, math.floor(ganho * 0.4))
                end
                alvo.hp = math.min(alvo.maxHp, alvo.hp + ganho)
                table.insert(efeitosMsg, string.format("+%d HP", alvo.hp - antes))
                aplicou = true
            else
                motivoFalha = alvo.nome .. " is already at full health!"
            end
        end

        if molde.manaTotal then
            if (alvo.maxMana or 0) > 0 and (alvo.mana or 0) < alvo.maxMana then
                local ganho = alvo.maxMana - (alvo.mana or 0)
                alvo.mana = alvo.maxMana
                table.insert(efeitosMsg, string.format("+%d Mana (Full)", ganho))
                aplicou = true
            elseif not motivoFalha then
                motivoFalha = ((alvo.maxMana or 0) <= 0) and (alvo.nome .. " does not use Mana!") or (alvo.nome .. " is already at full Mana!")
            end
        elseif molde.mana and molde.mana > 0 then
            if (alvo.maxMana or 0) > 0 and (alvo.mana or 0) < alvo.maxMana then
                local antes = alvo.mana or 0
                alvo.mana = math.min(alvo.maxMana, antes + molde.mana)
                table.insert(efeitosMsg, string.format("+%d Mana", alvo.mana - antes))
                aplicou = true
            elseif not motivoFalha then
                motivoFalha = ((alvo.maxMana or 0) <= 0) and (alvo.nome .. " does not use Mana!") or (alvo.nome .. " is already at full Mana!")
            end
        end

        if molde.featsTotal then
            if (alvo.feats or 0) < (alvo.maxFeats or 1) then
                local ganho = (alvo.maxFeats or 1) - (alvo.feats or 0)
                alvo.feats = alvo.maxFeats or 1
                table.insert(efeitosMsg, string.format("+%d Feats (Full)", ganho))
                aplicou = true
            elseif not motivoFalha then
                motivoFalha = alvo.nome .. " already has full Feats!"
            end
        elseif molde.feats and molde.feats > 0 then
            if (alvo.feats or 0) < (alvo.maxFeats or 1) then
                local antes = alvo.feats or 0
                alvo.feats = math.min(alvo.maxFeats or 1, antes + molde.feats)
                table.insert(efeitosMsg, string.format("+%d Feats", alvo.feats - antes))
                aplicou = true
            elseif not motivoFalha then
                motivoFalha = alvo.nome .. " already has full Feats!"
            end
        end

        if aplicou then
            return true, string.format("%s recovered %s!", alvo.nome, table.concat(efeitosMsg, ", "))
        end
        return false, motivoFalha or "Already at full capacity!"
    end

    -- 4. Buff Consumables (including bencao_bosana -> tipo == "todos"!)
    if molde.buff then
        local b = molde.buff
        if b.tipo == "podanza" then
            alvo.buffPodanza   = math.max(alvo.buffPodanza or 0, b.valor)
            alvo.turnosPodanza = math.max(alvo.turnosPodanza or 0, b.turnos)
            return true, string.format("%s gained +%d Podanza for %d turns!", alvo.nome, b.valor, b.turnos)
        elseif b.tipo == "hazanza" then
            alvo.buffHazanza   = math.max(alvo.buffHazanza or 0, b.valor)
            alvo.turnosHazanza = math.max(alvo.turnosHazanza or 0, b.turnos)
            return true, string.format("%s gained +%d Hazanza for %d turns!", alvo.nome, b.valor, b.turnos)
        elseif b.tipo == "armanza" then
            alvo.absorcaoArmadura = math.max(alvo.absorcaoArmadura or 0, b.valor)
            alvo.turnosArmadura   = math.max(alvo.turnosArmadura or 0, b.turnos)
            return true, string.format("%s absorbs %d damage for %d turns!", alvo.nome, b.valor, b.turnos)
        elseif b.tipo == "furia" then
            alvo.buffFuria   = math.max(alvo.buffFuria or 0, b.valor)
            alvo.turnosFuria = math.max(alvo.turnosFuria or 0, b.turnos)
            return true, string.format("%s entered Fury (+%dd6 for %d turns)!", alvo.nome, b.valor, b.turnos)
        elseif b.tipo == "regen" then
            alvo.buffRegen   = math.max(alvo.buffRegen or 0, b.valor)
            alvo.turnosRegen = math.max(alvo.turnosRegen or 0, b.turnos)
            return true, string.format("%s will regenerate +%d HP/turn for %d turns!", alvo.nome, b.valor, b.turnos)
        elseif b.tipo == "todos" then
            -- Bosano Blessing (bencao_bosana): +valor Podanza, Armanza, and Hazanza for b.turnos!
            alvo.buffPodanza   = math.max(alvo.buffPodanza or 0, b.valor)
            alvo.turnosPodanza = math.max(alvo.turnosPodanza or 0, b.turnos)
            alvo.buffArmanza   = math.max(alvo.buffArmanza or 0, b.valor)
            alvo.turnosArmanza = math.max(alvo.turnosArmanza or 0, b.turnos)
            alvo.buffHazanza   = math.max(alvo.buffHazanza or 0, b.valor)
            alvo.turnosHazanza = math.max(alvo.turnosHazanza or 0, b.turnos)
            return true, string.format("%s received Bosano Blessing (+%d POD/ARM/HAZ for %d turns)!",
                alvo.nome, b.valor, b.turnos)
        elseif b.tipo == "veneno" then
            alvo.buffVenenoArma   = math.max(alvo.buffVenenoArma or 0, b.valor)
            alvo.turnosVenenoArma = math.max(alvo.turnosVenenoArma or 0, b.turnos)
            return true, string.format("%s coated weapon in Venom Oil (+%d poison dmg/hit for %d turns)!",
                alvo.nome, b.valor, b.turnos)
        elseif b.tipo == "defesa_dado" then
            alvo.buffDefesaDado   = math.max(alvo.buffDefesaDado or 0, b.valor)
            alvo.turnosDefesaDado = math.max(alvo.turnosDefesaDado or 0, b.turnos)
            return true, string.format("%s gained +%dd6 defense for %d turns!", alvo.nome, b.valor, b.turnos)
        elseif b.tipo == "mana_regen" then
            alvo.buffManaRegen   = math.max(alvo.buffManaRegen or 0, b.valor)
            alvo.turnosManaRegen = math.max(alvo.turnosManaRegen or 0, b.turnos)
            return true, string.format("%s will restore +%d Mana/turn for %d turns!", alvo.nome, b.valor, b.turnos)
        elseif b.tipo == "luck" then
            alvo.turnosLuck = math.max(alvo.turnosLuck or 0, b.turnos)
            return true, string.format("%s is blessed by Lucky Dust (one die rolls 6 for %d turns)!", alvo.nome, b.turnos)
        elseif b.tipo == "espinhos" then
            alvo.buffEspinhos   = math.max(alvo.buffEspinhos or 0, b.valor)
            alvo.turnosEspinhos = math.max(alvo.turnosEspinhos or 0, b.turnos)
            return true, string.format("%s gained Thorn Oil (reflects %d dmg for %d turns)!", alvo.nome, b.valor, b.turnos)
        elseif b.tipo == "roubo_vida" then
            alvo.buffRouboVida   = math.max(alvo.buffRouboVida or 0, b.valor)
            alvo.turnosRouboVida = math.max(alvo.turnosRouboVida or 0, b.turnos)
            return true, string.format("%s drank Vampiric Draught (heals +%d HP/hit for %d turns)!", alvo.nome, b.valor, b.turnos)
        end
    end

    return false, "This item has no usable effect."
end

function Itens.descrever(item)
    if not item then return "" end
    local molde = Itens.catalogo[item.id] or item
    if molde.tipo == "armadura" then
        local rd = molde.rd or item.rd or 0
        local stats = string.format("+%d Def%s", molde.defesa or 0, rd > 0 and (", RD " .. rd) or "")
        if molde.desc and molde.desc ~= "" then return stats .. " — " .. molde.desc end
        return stats
    end
    if molde.desc and molde.desc ~= "" then return molde.desc end
    if molde.tipo == "arma" then return "+" .. (molde.bonus or 0) .. " Damage" end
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
