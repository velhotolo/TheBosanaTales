-- =========================================================================
-- ENTIDADE.LUA — Character Sheet, Rings, Buffs, Progression, Spells & Combat
-- =========================================================================
local Traits = require("traits")
local Pericias = require("pericias")

local Entidade = {}
local Efeitos = (pcall(require, "efeitos") and require("efeitos")) or nil
Entidade.__index = Entidade

Entidade.MAGIAS_POR_NIVEL = {
    fadudayn      = { nivel = 1,  custo = 2,  tipo = "dano_unico",  nome = "Fadudayn" },
    curatorayn    = { nivel = 1,  custo = 3,  tipo = "cura",        nome = "Curatorayn Touch" },
    nuvemayn      = { nivel = 2,  custo = 3,  tipo = "dano_area",   nome = "Estaticayn Cloud" },
    escudayn      = { nivel = 3,  custo = 4,  tipo = "buff_arm",    nome = "Arcane Escudayn" },
    boladefogayn  = { nivel = 5,  custo = 5,  tipo = "dano_fogo",   nome = "Boladefogayn" },
    congelayn     = { nivel = 6,  custo = 5,  tipo = "controle",    nome = "Congelayn Breath" },
    relampagayn   = { nivel = 7,  custo = 7,  tipo = "cadeia",      nome = "Relampagayn" },
    sanguessugayn = { nivel = 9,  custo = 9,  tipo = "dreno",       nome = "Sanguessugayn" },
    tentacolayn   = { nivel = 10, custo = 10, tipo = "debuff_area", nome = "Abyssal Tentacolayn" },
    blizzardayn   = { nivel = 11, custo = 11, tipo = "dano_area",   nome = "Blizzardayn" },
    furiarcanayn  = { nivel = 13, custo = 12, tipo = "buff_furia",  nome = "Furiarcanayn" },
    pedrayn       = { nivel = 14, custo = 13, tipo = "buff_pedra",  nome = "Pedrayn Carapace" },
    pesadelayn    = { nivel = 15, custo = 14, tipo = "confusao",    nome = "Pesadelayn Mist" },
    meteorayn     = { nivel = 17, custo = 16, tipo = "dano_pesado", nome = "Meteorayn Fall" },
    buraconegrayn = { nivel = 18, custo = 18, tipo = "vortice",     nome = "Buraconegrayn Vortex" },
    apocalipsayn  = { nivel = 20, custo = 22, tipo = "suprema",     nome = "Apocalipsayn Wrath" },
}

function Entidade:new(dados)
    dados = dados or {}
    local ehMonstro = dados.ehMonstro == true
    local instancia = setmetatable({
        id             = dados.id,
        nome           = dados.nome or "Hero",
        sprite         = dados.sprite or "guerreiro_1",
        classe         = dados.classe or "Warrior",
        podeMagia      = dados.podeMagia or false,
        ehMonstro      = ehMonstro,
        x              = dados.x or 1,
        y              = dados.y or 1,
        vivo           = dados.vivo ~= false,

        -- Tríade de Atributos Base
        podanza        = dados.podanza or dados.pod or 2,
        hazanza        = dados.hazanza or dados.haz or 2,
        armanza        = dados.armanza or dados.arm or 2,

        -- Progressão e Economia
        nivel          = dados.nivel or 1,
        xp             = dados.xp or 0,
        xpProximo      = dados.xpProximo or 250,
        pontosAtributo = dados.pontosAtributo or 0,
        xpRecompensa   = dados.xpRecompensa or dados.xp or 30,
        ouro           = dados.ouro or 0,
        ouroDrop       = dados.ouroDrop,

        -- Recursos
        hp             = dados.hp,
        maxHp          = dados.maxHp or 25,
        mana           = dados.mana,
        maxMana        = dados.maxMana or 0,
        feats          = dados.feats,
        maxFeats       = dados.maxFeats or 3,
        featsArmados   = 0,

        -- Equipamentos & Mochila (agora inclui Anel!)
        inventario     = dados.inventario or {},
        arma           = dados.arma or { id = "punhos", nome = "Bare Fists", tipo = "arma", bonus = 0, dano = 0 },
        armadura       = dados.armadura or { id = "trapos", nome = "Rags", tipo = "armadura", defesa = 0, bonus = 0 },
        anel           = dados.anel or nil,

        -- Buffs Temporários e Status
        buffFuria        = dados.buffFuria or 0,
        turnosFuria      = dados.turnosFuria or 0,
        buffPodanza      = dados.buffPodanza or 0,
        turnosPodanza    = dados.turnosPodanza or 0,
        turnosArmadura   = dados.turnosArmadura or 0,
        absorcaoArmadura = dados.absorcaoArmadura or 0,
        buffRegen        = dados.buffRegen or 0,
        turnosRegen      = dados.turnosRegen or 0,
        turnosPedra      = dados.turnosPedra or 0,
        buffHazanza      = dados.buffHazanza or 0,
        turnosHazanza    = dados.turnosHazanza or 0,
        passosRegen      = 0,
        paralisado       = false,
        confuso          = false,

        -- Traços, Chefe, Magias e Flags de Missão
        vantagens      = dados.vantagens or {},
        desvantagens   = dados.desvantagens or {},
        magias         = dados.magias or {},
        ehBoss         = dados.ehBoss or false,
        ehBossFinal    = dados.ehBossFinal or false,
        loot           = dados.loot,
        pericias       = dados.pericias or {},
        ultimoUsoCura  = dados.ultimoUsoCura or 0,
        flags          = dados.flags or {},
    }, Entidade)

    if not ehMonstro then
        instancia:recalcularDerivados(dados.hp == nil)
    else
        instancia.maxHp = dados.maxHp or dados.hp or 20
        instancia.hp = dados.hp or instancia.maxHp
        instancia.maxMana = dados.maxMana or dados.mana or 0
        instancia.mana = dados.mana or instancia.maxMana
    end

    return instancia
end

-- Atributos efetivos (base + anel + buffs ativos)
function Entidade:getPodanza()
    local v = self.podanza or 1
    if self.anel and self.anel.bonusPod then v = v + self.anel.bonusPod end
    if (self.turnosPodanza or 0) > 0 then v = v + (self.buffPodanza or 0) end
    return v
end

function Entidade:getHazanza()
    local v = self.hazanza or 1
    if self.anel and self.anel.bonusHaz then v = v + self.anel.bonusHaz end
    if (self.turnosHazanza or 0) > 0 then v = v + (self.buffHazanza or 0) end
    return v
end

function Entidade:getArmanza()
    local v = self.armanza or 1
    if self.anel and self.anel.bonusArm then v = v + self.anel.bonusArm end
    return v
end

-- ganharDiferenca: soma ao HP/Mana atual o aumento do máximo (só em ponto de atributo;
-- na troca de equipamento o valor atual apenas é limitado ao novo máximo)
function Entidade:recalcularDerivados(recuperarTudo, ganharDiferenca)
    if self.ehMonstro then return end
    local pod = self:getPodanza() - ((self.turnosPodanza or 0) > 0 and (self.buffPodanza or 0) or 0)
    local haz = self:getHazanza() - ((self.turnosHazanza or 0) > 0 and (self.buffHazanza or 0) or 0)
    local arm = self:getArmanza()

    local conjurador = self.podeMagia or (self.vantagens and self.vantagens.mago)
    local bonusHpAnel   = (self.anel and self.anel.bonusHp) or 0
    local bonusManaAnel = (self.anel and self.anel.bonusMana) or 0

    local novoMaxHp    = 15 + (arm * 4) + bonusHpAnel
    local novoMaxMana  = conjurador and (8 + (haz * 3) + bonusManaAnel) or bonusManaAnel
    local novoMaxFeats = 2 + math.floor((pod + haz) / 2)

    -- Bônus de Traits (+Vida / +Mana)
    if self.vantagens and self.vantagens.mais_vida then novoMaxHp = novoMaxHp + 6 end
    if self.vantagens and self.vantagens.mais_mana then novoMaxMana = novoMaxMana + 4 end

    if recuperarTudo then
        self.hp    = novoMaxHp
        self.mana  = novoMaxMana
        self.feats = novoMaxFeats
    else
        local dHp = novoMaxHp - (self.maxHp or novoMaxHp)
        self.hp = math.max(1, math.min(novoMaxHp, (self.hp or novoMaxHp) + (ganharDiferenca and math.max(0, dHp) or 0)))
        local dMp = novoMaxMana - (self.maxMana or novoMaxMana)
        self.mana = math.max(0, math.min(novoMaxMana, (self.mana or novoMaxMana) + (ganharDiferenca and math.max(0, dMp) or 0)))
        self.feats = math.min(novoMaxFeats, self.feats or novoMaxFeats)
    end

    self.maxHp    = novoMaxHp
    self.maxMana  = novoMaxMana
    self.maxFeats = novoMaxFeats
end

-- Regeneração passiva ao andar pelo mapa
function Entidade:tickTurno()
    if self.vantagens and self.vantagens.regeneracao and self.vivo and self.hp < self.maxHp then
        self.passosRegen = (self.passosRegen or 0) + 1
        if self.passosRegen >= 4 then
            self.passosRegen = 0
            self.hp = math.min(self.maxHp, self.hp + 1)
            return true
        end
    end
    return false
end

-- Decaimento de buffs e regeneração no fim de cada rodada de batalha
function Entidade:tickCombate()
    local msgs = {}
    -- Regeneração por anel ou óleo
    local regenTotal = (self.anel and self.anel.regenHp) or 0
    if (self.turnosRegen or 0) > 0 then
        regenTotal = regenTotal + (self.buffRegen or 0)
        self.turnosRegen = self.turnosRegen - 1
        if self.turnosRegen <= 0 then self.buffRegen = 0 end
    end
    if regenTotal > 0 and self.vivo and self.hp < self.maxHp then
        local antes = self.hp
        self.hp = math.min(self.maxHp, self.hp + regenTotal)
        table.insert(msgs, string.format("%s regenerated +%d HP!", self.nome, self.hp - antes))
    end

    if (self.turnosHazanza or 0) > 0 then
        self.turnosHazanza = self.turnosHazanza - 1
        if self.turnosHazanza <= 0 then self.buffHazanza = 0 end
    end
    if (self.turnosPodanza or 0) > 0 then
        self.turnosPodanza = self.turnosPodanza - 1
        if self.turnosPodanza <= 0 then self.buffPodanza = 0 end
    end
    if (self.turnosArmadura or 0) > 0 then
        self.turnosArmadura = self.turnosArmadura - 1
        if self.turnosArmadura <= 0 then self.absorcaoArmadura = 0 end
    end
    if (self.turnosFuria or 0) > 0 then
        self.turnosFuria = self.turnosFuria - 1
        if self.turnosFuria <= 0 then self.buffFuria = 0 end
    end
    if (self.turnosPedra or 0) > 0 then
        self.turnosPedra = self.turnosPedra - 1
    end
    return msgs
end

function Entidade:ganharXP(valor)
    valor = tonumber(valor) or 0
    self.xp = (self.xp or 0) + valor
    self.xpProximo = self.xpProximo or 250
    self.nivel = self.nivel or 1

    local subiu = false
    while self.xp >= self.xpProximo do
        self.xp = self.xp - self.xpProximo
        self.nivel = self.nivel + 1
        subiu = true
        self.xpProximo = math.floor(self.xpProximo * 1.28)
        if self.nivel % 3 == 0 then
            self.pontosAtributo = (self.pontosAtributo or 0) + 1
        end
        self:recalcularDerivados(true)
    end

    if subiu then
        local subTexto = string.format("HP: %d | Mana: %d | Feats: %d/%d",
        self.maxHp, self.maxMana, self.feats, self.maxFeats)
        if (self.pontosAtributo or 0) > 0 then
            subTexto = subTexto .. string.format("\n[+] %d Attribute Point(s)! Press [C]", self.pontosAtributo)
        end
        _G.AvisoLevelUp = {
            titulo = string.format("LEVEL UP! REACHED LEVEL %d", self.nivel),
            subtitulo = subTexto,
            timer = 5.0
        }
    end
end

function Entidade:alocarAtributo(atributo)
    if (self.pontosAtributo or 0) <= 0 then return false end
    if atributo == "podanza" or atributo == "hazanza" or atributo == "armanza" then
        self[atributo] = (self[atributo] or 1) + 1
        self.pontosAtributo = self.pontosAtributo - 1
        self:recalcularDerivados(false, true)
        return true
    end
    return false
end

function Entidade:receberDano(dano)
    dano = math.max(0, math.floor(dano or 0))
    self.hp = math.max(0, (self.hp or self.maxHp) - dano)
    if self.desvantagens and self.desvantagens.easy and self.hp <= 5 then
        self.hp = 0
    end
    if self.hp <= 0 then
        self.vivo = false
    end
    Traits.aplicar(self, "onHit", dano)
    return dano
end

function Entidade:rolarDados(qtd)
    local dadosQtd = qtd or 1
    if self.desvantagens and self.desvantagens.medroso then dadosQtd = dadosQtd - 1 end
    if self.vantagens and self.vantagens.lutador then dadosQtd = dadosQtd + 1 end

    -- Chefes NÃO têm teto de 3d6; mortais respeitam teto 3d6
    if self.ehBoss then
        dadosQtd = math.max(1, math.min(6, dadosQtd))
    else
        dadosQtd = math.max(0, math.min(3, dadosQtd))
    end
    if dadosQtd == 0 then return 0, "(0)" end

    local soma, resultados = 0, {}
    for i = 1, dadosQtd do
        local v = math.random(1, 6)
        if i == 1 and self.desvantagens and self.desvantagens.amaldicoado then v = 1 end
        soma = soma + v
        table.insert(resultados, tostring(v))
    end
    return soma, "(" .. table.concat(resultados, "+") .. ")"
end

function Entidade:atacar(alvo)
    local dadosAtk = 1 + (self.featsArmados or 0) + (self.buffFuria or 0)
    if self.ehBoss then dadosAtk = dadosAtk + 1 end
    if self.desvantagens and self.desvantagens.fragil and self.hp <= math.floor(self.maxHp / 2) then
        dadosAtk = math.max(1, dadosAtk - 1)
    end

    local bonusArma = (self.arma and (self.arma.bonus or self.arma.dano)) or 0
    local poderTotal = self:getPodanza() + bonusArma
    if self.desvantagens and self.desvantagens.lento then poderTotal = math.max(0, poderTotal - 2) end

    local rolAtk, strAtk = self:rolarDados(dadosAtk)
    local rolDef, strDef = alvo:rolarDados(1)

    local defTotal = alvo:getArmanza()
    if alvo.armadura then
        defTotal = defTotal + (alvo.armadura.defesa or alvo.armadura.bonus or 0)
    end

    local danoFinal = math.max(1, (rolAtk + poderTotal) - (rolDef + defTotal))
    danoFinal = Traits.aplicar(self, "onAttack", danoFinal)
    if danoFinal > 0 then
        danoFinal = Traits.aplicar(alvo, "onDefense", danoFinal)
        if (alvo.turnosArmadura or 0) > 0 then
            local abs = (alvo.absorcaoArmadura and alvo.absorcaoArmadura > 0) and alvo.absorcaoArmadura or 3
            danoFinal = math.max(0, danoFinal - abs)
        end
        if (alvo.turnosPedra or 0) > 0 then
            danoFinal = math.max(0, danoFinal - 8)
        end
        if alvo.desvantagens and alvo.desvantagens.pele_mole then
            danoFinal = danoFinal + 2
        end
        if alvo.desvantagens and alvo.desvantagens.ponto_fraco and math.random(1, 6) == 1 then
            danoFinal = danoFinal + 4
        end
        if self.vantagens and self.vantagens.ambi then
            danoFinal = danoFinal + math.max(1, math.floor(danoFinal * 0.5))
        end
        if Pericias.tem(self, "luta") then
            danoFinal = danoFinal + math.random(1, 6)
        end
    end

    alvo:receberDano(danoFinal)
    if Efeitos and Efeitos.dano and danoFinal > 0 and alvo.x and alvo.y and not (alvo.emBatalhaTela) then
        Efeitos.dano(alvo.x, alvo.y, danoFinal, (self.featsArmados or 0) > 0, nil, true)
    end
    self.featsArmados = 0
    if (self.turnosFuria or 0) <= 0 then self.buffFuria = 0 end

    return danoFinal, strAtk, poderTotal, strDef
end

function Entidade:lancarMagia(idMagia, alvos, alvoUnico)
    if not self.podeMagia and not (self.vantagens and self.vantagens.mago) then
        return false, "No access to magic."
    end

    local info = Entidade.MAGIAS_POR_NIVEL[idMagia]
    if not info then
        return false, "Spell does not exist."
    end
    if (self.nivel or 1) < info.nivel then
        return false, string.format("Insufficient level (requires Lv. %d).", info.nivel)
    end
    if (self.mana or 0) < info.custo then
        return false, string.format("Insufficient Mana (cost: %d MP).", info.custo)
    end

    self.mana = self.mana - info.custo

    local lista = {}
    if type(alvos) == "table" then
        for _, v in ipairs(alvos) do
            table.insert(lista, v)
        end
    elseif alvos then
        table.insert(lista, alvos)
    end

    local target = alvoUnico or lista[1]
    local dado = math.random(1, 6)
    local haz = self:getHazanza()
    local temMagia = Pericias.tem(self, "magia")
    local bonusMagia = temMagia and (math.random(1, 6) + math.random(1, 6)) or 0

    if info.tipo == "dano_unico" then
        local defAlvo = target and math.floor((target:getArmanza() or 0) / 2) or 0
        local dmg = math.max(2, (dado + bonusMagia + haz + 4) - defAlvo)
        if target then target:receberDano(dmg) end
        return true, string.format("%s hit %s (-%d HP).", info.nome, target and target.nome or "target", dmg)

    elseif info.tipo == "cura" then
        local cura = 10 + (haz * 2) + bonusMagia
        local antes = self.hp or 0
        self.hp = math.min(self.maxHp, antes + cura)
        return true, string.format("%s restored +%d HP.", info.nome, self.hp - antes)

    elseif info.tipo == "dano_area" then
        local baseDado = (idMagia == "blizzardayn")
        and (math.random(1, 6) + math.random(1, 6))
        or dado
        local acertados = 0
        for _, mob in ipairs(lista) do
            if mob and mob.vivo then
                local defMob = math.floor((mob:getArmanza() or 0) / 2)
                local dmg = math.max(3, baseDado + bonusMagia + (haz * 2) - defMob)
                mob:receberDano(dmg)
                acertados = acertados + 1
            end
        end
        return true, string.format("%s hit %d enemies in area.", info.nome, acertados)

    elseif info.tipo == "buff_arm" then
        self.turnosArmadura = (self.turnosArmadura or 0) + 5
        self.absorcaoArmadura = math.max(self.absorcaoArmadura or 0, 4)
        return true, "Arcane Escudayn active (+4 absorption for 5 turns)."

    elseif info.tipo == "dano_fogo" then
        local defAlvo = target and math.floor((target:getArmanza() or 0) / 4) or 0
        local dmg = math.max(4, math.random(1, 6) + math.random(1, 6) + bonusMagia + 3 + (haz * 2) - defAlvo)
        if target then
            target:receberDano(dmg)
            if Efeitos and Efeitos.fogoPixelado and target.x and target.y and not target.emBatalhaTela then
                Efeitos.fogoPixelado(target.x, target.y, true)
            end
            if Efeitos and Efeitos.dano and target.x and target.y and not target.emBatalhaTela then
                Efeitos.dano(target.x, target.y, dmg, true, { 1.0, 0.55, 0.15 }, true)
            end
        end
        return true, string.format("%s incinerated %s (-%d HP).", info.nome, target and target.nome or "target", dmg)

    elseif info.tipo == "controle" then
        local dmg = math.max(2, dado + bonusMagia + (haz * 2))
        if target then
            target:receberDano(dmg)
            target.paralisado = true
            if Efeitos and Efeitos.geloPixelado and target.x and target.y and not target.emBatalhaTela then
                Efeitos.geloPixelado(target.x, target.y, true)
            end
            if Efeitos and Efeitos.dano and target.x and target.y and not target.emBatalhaTela then
                Efeitos.dano(target.x, target.y, dmg, false, { 0.45, 0.88, 1.0 }, true)
            end
        end
        return true, string.format("%s froze %s (-%d HP and paralyzed).", info.nome, target and target.nome or "target", dmg)

    elseif info.tipo == "cadeia" then
        local defAlvo = target and math.floor((target:getArmanza() or 0) / 4) or 0
        local dmgPrincipal = math.max(4, (dado + bonusMagia + 4 + (haz * 2)) - defAlvo)
        if target then target:receberDano(dmgPrincipal) end
        for _, mob in ipairs(lista) do
            if mob and mob ~= target and mob.vivo then
                mob:receberDano(math.max(2, math.floor(dmgPrincipal * 0.6)))
            end
        end
        return true, string.format("%s chained lightning (-%d HP to primary target).", info.nome, dmgPrincipal)

    elseif info.tipo == "dreno" then
        local defAlvo = target and math.floor((target:getArmanza() or 0) / 2) or 0
        local dmg = math.max(3, dado + bonusMagia + (haz * 2) + 2 - defAlvo)
        if target then target:receberDano(dmg) end
        local cura = math.max(2, math.floor(dmg * 0.6))
        self.hp = math.min(self.maxHp, (self.hp or 0) + cura)
        return true, string.format("%s drained %d HP (+%d healed).", info.nome, dmg, cura)

    elseif info.tipo == "debuff_area" then
        for _, mob in ipairs(lista) do
            if mob and mob.vivo then
                mob:receberDano(math.max(2, dado + bonusMagia + haz))
                mob.armanza = math.max(0, (mob.armanza or 1) - 3)
            end
        end
        return true, "Tentacolayn reduced enemies' Armanza."

    elseif info.tipo == "buff_furia" then
        self.buffFuria = 2
        self.turnosFuria = 4
        return true, "Furiarcanayn active (+2 extra dice for 4 turns)."

    elseif info.tipo == "buff_pedra" then
        self.turnosPedra = 5
        return true, "Pedrayn Carapace active (-8 damage for 5 rounds)."

    elseif info.tipo == "confusao" then
        if target then target.confuso = true end
        return true, string.format("%s confused %s.", info.nome, target and target.nome or "target")

    elseif info.tipo == "dano_pesado" then
        local base = math.random(1, 6) + math.random(1, 6) + math.random(1, 6) + bonusMagia + (haz * 4)
        for _, mob in ipairs(lista) do
            if mob and mob.vivo then
                local defMob = math.floor((mob:getArmanza() or 0) / 6)
                mob:receberDano(math.max(6, base - defMob))
            end
        end
        return true, "Meteorayn Fall struck the area."

    elseif info.tipo == "vortice" then
        local totalDreno = 0
        for _, mob in ipairs(lista) do
            if mob and mob.vivo then
                local dmg = math.max(4, dado + bonusMagia + (haz * 4))
                mob:receberDano(dmg)
                totalDreno = totalDreno + math.max(1, math.floor(dmg * 0.25))
            end
        end
        self.mana = math.min(self.maxMana, (self.mana or 0) + totalDreno)
        return true, string.format("Buraconegrayn restored +%d Mana.", totalDreno)

    elseif info.tipo == "suprema" then
        local qtdDados = temMagia and 6 or 4
        local danoPuro = bonusMagia + (haz * 4)
        for _ = 1, qtdDados do
            danoPuro = danoPuro + math.random(1, 6)
        end
        for _, mob in ipairs(lista) do
            if mob and mob.vivo then
                mob:receberDano(danoPuro)
            end
        end
        return true, string.format("Apocalipsayn Wrath dealt %d damage.", danoPuro)
    end

    return true, "Spell cast."
end

-- No final do arquivo entidade.lua:
return Entidade
