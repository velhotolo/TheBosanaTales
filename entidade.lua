-- =========================================================================
-- ENTIDADE.LUA — Character Sheet, Rings, Buffs, Progression, Spells & Combat
-- =========================================================================
local Traits = require("traits")
local Pericias = require("pericias")

local okEfeitos, modEfeitos = pcall(require, "efeitos")
local Efeitos = okEfeitos and modEfeitos or nil

local okNivel, modNivel = pcall(require, "nivel")
local Nivel = okNivel and modNivel or nil

local okArmas, modArmas = pcall(require, "dados.armas")
local Armas = okArmas and modArmas or nil

local Entidade = {}
Entidade.__index = Entidade

Entidade.MAGIAS_POR_NIVEL = {
    fadudayn        = { nivel = 1,  custo = 2,   tipo = "dano_unico",        nome = "Magic Blast" },
    curatorayn      = { nivel = 1,  custo = 1,   tipo = "cura",              nome = "Heal" },
    nuvemayn        = { nivel = 2,  custo = 3,   tipo = "dano_area",         nome = "Static Cloud" },
    escudayn        = { nivel = 2,  custo = 3,   tipo = "buff_arm",          nome = "Arcane Shield" },
    soul_barrier    = { nivel = 3,  custo = 4,   tipo = "barrier",           nome = "Soul Barrier" },
    boladefogayn    = { nivel = 5,  custo = 5,   tipo = "dano_fogo",         nome = "Fireball" },
    congelayn       = { nivel = 6,  custo = 5,   tipo = "controle",          nome = "Freezing Breath" },
    great_healing   = { nivel = 7,  custo = 6,   tipo = "mta_cura",          nome = "Great Healing" },
    relampagayn     = { nivel = 7,  custo = 7,   tipo = "cadeia",            nome = "Lightning" },
    sanguessugayn   = { nivel = 9,  custo = 9,   tipo = "dreno",             nome = "Drain Life" },
    pedrayn         = { nivel = 10, custo = 13,  tipo = "buff_pedra",        nome = "Stoneskin" },
    great_fireball  = { nivel = 10, custo = 11,  tipo = "dano_fogao",        nome = "Great Fireball" },
    tentacolayn     = { nivel = 10, custo = 10,  tipo = "debuff_area",       nome = "Tentacles of the Abyss" },
    blizzardayn     = { nivel = 11, custo = 11,  tipo = "dano_area",         nome = "Blizzard" },
    furiarcanayn    = { nivel = 13, custo = 4,   tipo = "buff_furia",        nome = "Fury" },
    pesadelayn      = { nivel = 15, custo = 14,  tipo = "confusao",          nome = "Nightmare Mist" },
    meteorayn       = { nivel = 17, custo = 16,  tipo = "dano_pesado",       nome = "Meteor Fall" },
    buraconegrayn   = { nivel = 18, custo = 18,  tipo = "vortice",           nome = "Blackhole Vortex" },
    apocalipsayn    = { nivel = 20, custo = 22,  tipo = "suprema",           nome = "Apocalipse Wrath" },
    diamond_barrier = { nivel = 23, custo = 25,  tipo = "barreira_diamante", nome = "Diamond Barrier" },
    full_heal       = { nivel = 25, custo = 30,  tipo = "full_heal",         nome = "Full Healing" },
    manashield      = { nivel = 30, custo = 40,  tipo = "defesa",            nome = "Mana Shield" },
    dragao          = { nivel = 35, custo = 45,  tipo = "area_fire",         nome = "Dragon Breath" },
    esfera          = { nivel = 40, custo = 47,  tipo = "esfera_deca",       nome = "Sphere of Decay" },
    chuvaadaga      = { nivel = 45, custo = 55,  tipo = "dano_variado",      nome = "Dagger Rain" },
    oreon           = { nivel = 49, custo = 105, tipo = "total_destruction", nome = "Oreon" },
}

function Entidade:new(dados)
    dados = dados or {}
    local ehMonstro = dados.ehMonstro == true
    local nivelInicial = dados.nivel or 1
    local xpProxPadrao = (Nivel and Nivel.xpProximo) and Nivel.xpProximo(nivelInicial) or 150

    local instancia = setmetatable({
        id             = dados.id,
        nome           = dados.nome or "Hero",
        sprite         = dados.sprite or "guerreiro_1",
        classe         = dados.classe or "Warrior",
        classeId       = dados.classeId or "guerreiro",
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
        nivel           = nivelInicial,
        xp              = dados.xp or 0,
        xpProximo       = dados.xpProximo or xpProxPadrao,
        pontosAtributo  = dados.pontosAtributo or 0,
        hpRoladoNivel   = dados.hpRoladoNivel or 0,
        featsBonusNivel = dados.featsBonusNivel or 0,
        xpRecompensa    = dados.xpRecompensa or dados.xp or 30,
        ouro            = dados.ouro or 0,
        ouroDrop        = dados.ouroDrop,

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
        buffHazanza       = dados.buffHazanza or 0,
        turnosHazanza     = dados.turnosHazanza or 0,
        buffArmanza       = dados.buffArmanza or 0,
        turnosArmanza     = dados.turnosArmanza or 0,
        turnosVeneno      = dados.turnosVeneno or 0,
        danoVeneno        = dados.danoVeneno or 0,
        turnosSangramento = dados.turnosSangramento or 0,
        danoSangramento   = dados.danoSangramento or 0,
        turnosImuneStatus = dados.turnosImuneStatus or 0,
        manaShieldAtivo   = dados.manaShieldAtivo or false,
        passosRegen       = 0,
        paralisado        = false,
        confuso           = false,

        -- Traços, Habilidades, Chefe, Magias e Flags de Missão
        vantagens      = dados.vantagens or {},
        dadosExtras    = dados.dadosExtras or dados.dados_extras or 0,
        desvantagens   = dados.desvantagens or {},
        habilidades    = dados.habilidades or {},
        magias         = dados.magias or {},
        ehBoss         = dados.ehBoss or false,
        ehBossFinal    = dados.ehBossFinal or false,
        loot           = dados.loot,
        pericias       = dados.pericias or {},
        bonusPericia   = dados.bonusPericia or { cura = 0, combate = 0, magia = 0, lore = 0 },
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

-- Helper para limpar estados temporários ao encerrar combate (chamar em batalha.lua)
function Entidade:limparEstadosCombate()
    self.manaShieldAtivo = false
    self.featsArmados = 0
    self.paralisado = false
    self.confuso = false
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
    if (self.turnosArmanza or 0) > 0 then v = v + (self.buffArmanza or 0) end
    return v
end

-- ganharDiferenca: soma ao HP/Mana atual o aumento do máximo (só em ponto de atributo;
-- na troca de equipamento o valor atual apenas é limitado ao novo máximo)
function Entidade:recalcularDerivados(recuperarTudo, ganharDiferenca, armasCatalogo)
    if self.ehMonstro then return end
    local pod = self:getPodanza() - ((self.turnosPodanza or 0) > 0 and (self.buffPodanza or 0) or 0)
    local haz = self:getHazanza() - ((self.turnosHazanza or 0) > 0 and (self.buffHazanza or 0) or 0)
    local arm = self:getArmanza() - ((self.turnosArmanza or 0) > 0 and (self.buffArmanza or 0) or 0)

    local conjurador = self.podeMagia
        or (self.classeId == "mago")
        or (self.vantagens and self.vantagens.mago == true)
    local bonusHpAnel   = (self.anel and self.anel.bonusHp) or 0
    local bonusManaAnel = (self.anel and self.anel.bonusMana) or 0

    local novoMaxHp    = 15 + (arm * 4) + bonusHpAnel
    local novoMaxMana  = conjurador and (8 + (haz * 3) + bonusManaAnel) or bonusManaAnel
    local novoMaxFeats = 2 + math.floor((pod + haz) / 2)

    -- Bônus de Traits (+Vida / +Mana / +Feats)
    if self.vantagens and self.vantagens.mais_vida then novoMaxHp = novoMaxHp + 6 end
    if self.vantagens and self.vantagens.mais_mana then novoMaxMana = novoMaxMana + 4 end
    if self.vantagens and self.vantagens.mais_feat then novoMaxFeats = novoMaxFeats + 2 end

    -- Bônus acumulados de subida de nível (dados rolados de HP + Feats por nível)
    novoMaxHp    = novoMaxHp + (self.hpRoladoNivel or 0)
    novoMaxFeats = novoMaxFeats + (self.featsBonusNivel or 0)

    -- Passiva do Mago (Nv 4): Mana from Staves + Weapon Master: Staff
    local manaCajado = 0
    local catalogo = armasCatalogo or Armas
    local arma = self.arma
    if (not arma or not arma.subtipo or arma.manaBonus == nil) and catalogo then
        local armaId = self.armaId or (arma and arma.id)
        if armaId and catalogo[armaId] then
            arma = catalogo[armaId]
        end
    end
    if arma and arma.subtipo == "cajado" then
        if self.habilidades and self.habilidades.mana_from_staves then
            manaCajado = manaCajado + (arma.manaBonus or 0)
        end
        if self.vantagens and self.vantagens.cajado then
            manaCajado = manaCajado + 8
        end
    end
    novoMaxMana = novoMaxMana + manaCajado

    if recuperarTudo then
        self.hp    = novoMaxHp
        self.mana  = novoMaxMana
        self.feats = novoMaxFeats
        self.turnosVeneno, self.danoVeneno = 0, 0
        self.turnosSangramento, self.danoSangramento = 0, 0
        self.paralisado, self.confuso = false, false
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

-- Alias de compatibilidade para nivel.lua (Nivel.subir / Nivel.ganharXP)
function Entidade.recalcularMaximos(h, armasCatalogo)
    if not h then return end
    if type(h.recalcularDerivados) == "function" then
        h:recalcularDerivados(false, false, armasCatalogo)
    else
        Entidade.recalcularDerivados(h, false, false, armasCatalogo)
    end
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
    if (self.turnosArmanza or 0) > 0 then
        self.turnosArmanza = self.turnosArmanza - 1
        if self.turnosArmanza <= 0 then self.buffArmanza = 0 end
    end
    if (self.turnosPedra or 0) > 0 then
        self.turnosPedra = self.turnosPedra - 1
    end
    if (self.turnosImuneStatus or 0) > 0 then
        self.turnosImuneStatus = self.turnosImuneStatus - 1
    end

    -- Status negativos: Veneno e Sangramento (curáveis com Pure Antidote / Hemostatic Bandage)
    if (self.turnosVeneno or 0) > 0 and self.vivo then
        local dv = math.max(1, self.danoVeneno or 2)
        self.turnosVeneno = self.turnosVeneno - 1
        if self.turnosVeneno <= 0 then self.danoVeneno = 0 end
        self.hp = math.max(0, (self.hp or 0) - dv)
        if self.desvantagens and self.desvantagens.easy and self.hp <= 5 then self.hp = 0 end
        if self.hp <= 0 then self.vivo = false end
        table.insert(msgs, string.format("%s took -%d poison damage!", self.nome, dv))
    end
    if (self.turnosSangramento or 0) > 0 and self.vivo then
        local ds = math.max(1, self.danoSangramento or 1)
        self.turnosSangramento = self.turnosSangramento - 1
        if self.turnosSangramento <= 0 then self.danoSangramento = 0 end
        self.hp = math.max(0, (self.hp or 0) - ds)
        if self.desvantagens and self.desvantagens.easy and self.hp <= 5 then self.hp = 0 end
        if self.hp <= 0 then self.vivo = false end
        table.insert(msgs, string.format("%s is bleeding (-%d HP)!", self.nome, ds))
    end
    return msgs
end

-- Ganho de XP (usa nivel.lua se existir; caso contrário usa curva simples de fallback)
function Entidade:ganharXP(valor, armasCatalogo)
    valor = tonumber(valor) or 0
    if valor <= 0 then return false, {} end

    local subiu = false
    local resumo = {}

    if Nivel and Nivel.ganharXP then
        subiu, resumo = Nivel.ganharXP(self, valor, armasCatalogo or Armas, Entidade.recalcularMaximos)
        self.xpProximo = Nivel.xpProximo(self.nivel or 1)
    else
        self.xp = (self.xp or 0) + valor
        self.xpProximo = self.xpProximo or 150
        self.nivel = self.nivel or 1

        while self.xp >= self.xpProximo do
            self.xp = self.xp - self.xpProximo
            self.nivel = self.nivel + 1
            subiu = true
            self.xpProximo = math.floor(self.xpProximo * 1.20)
            if self.nivel % 3 == 0 then
                self.pontosAtributo = (self.pontosAtributo or 0) + 1
            end
            self:recalcularDerivados(true)
        end
    end

    if subiu then
        local detalhes = {}
        for _, linha in ipairs(resumo) do
            if not linha:match("^LEVEL UP!") then
                detalhes[#detalhes + 1] = linha
            end
        end
        local subTexto = (#detalhes > 0)
            and table.concat(detalhes, " | ")
            or string.format("HP: %d | Mana: %d | Feats: %d/%d",
                self.maxHp, self.maxMana, self.feats, self.maxFeats)
        if (self.pontosAtributo or 0) > 0 then
            subTexto = subTexto .. string.format("\n[+] %d Attribute Point(s)! Press [C]", self.pontosAtributo)
        end
        _G.AvisoLevelUp = {
            titulo    = string.format("LEVEL UP! REACHED LEVEL %d", self.nivel),
            subtitulo = subTexto,
            timer     = 5.0,
        }
    end

    return subiu, resumo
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

-- Retorna: danoNoHp, evento ("mana_shield" | "mana_shield_quebrou" | nil), manaAbsorvida
function Entidade:receberDano(dano)
    dano = math.max(0, math.floor(dano or 0))
    if dano == 0 then return 0, nil, 0 end

    local evento = nil
    local absorvido = 0

    -- Mana Shield: absorve dano pela Mana antes de atingir o HP
    if self.manaShieldAtivo and (self.mana or 0) > 0 then
        absorvido = math.min(self.mana, dano)
        self.mana = self.mana - absorvido
        dano = dano - absorvido

        if self.mana <= 0 then
            self.mana = 0
            self.manaShieldAtivo = false
            evento = (dano > 0) and "mana_shield_quebrou" or "mana_shield"
        else
            evento = "mana_shield"
        end

        if dano <= 0 then
            Traits.aplicar(self, "onHit", absorvido)
            return 0, evento, absorvido
        end
    end

    self.hp = math.max(0, (self.hp or self.maxHp) - dano)
    if self.desvantagens and self.desvantagens.easy and self.hp <= 5 then
        self.hp = 0
    end
    if self.hp <= 0 then
        self.vivo = false
    elseif dano > 0 and self.desvantagens and self.desvantagens.hemofilia and (self.turnosImuneStatus or 0) <= 0 then
        self.turnosSangramento = 10
        self.danoSangramento = 1
    end
    Traits.aplicar(self, "onHit", dano + absorvido)
    return dano, evento, absorvido
end

function Entidade:adicionarDadoExtra(qtd)
    self.dadosExtras = math.max(0, (self.dadosExtras or 0) + (qtd or 1))
    return self.dadosExtras
end

-- Limite de critico fisico por classe/nivel (6 para todos; Especialista: 4 no Nv 10, 3 no Nv 20)
function Entidade:getLimiteCritico()
    if not self.ehMonstro and self.classeId == "especialista" then
        local nv = self.nivel or 1
        if nv >= 20 then return 3 end
        if nv >= 10 then return 4 end
    end
    return 6
end

function Entidade:rolarDados(qtd, limiteCrit)
    local dadosQtd = qtd or 1
    if self.desvantagens and self.desvantagens.medroso then dadosQtd = dadosQtd - 1 end
    if self.vantagens and self.vantagens.lutador then
        local bonusLut = (type(self.vantagens.lutador) == "number") and self.vantagens.lutador or 1
        dadosQtd = dadosQtd + bonusLut
    end

    -- Teto base (mortais: até 3d6; chefes: até 6d6)
    if self.ehBoss then
        dadosQtd = math.max(1, math.min(6, dadosQtd))
    else
        dadosQtd = math.max(0, math.min(3, dadosQtd))
    end

    -- Parâmetro empilhável INFINITAMENTE (+1d6 por ponto, SEM TETO!)
    local extras = math.max(0, math.floor(self.dadosExtras or 0))
    if self.vantagens and self.vantagens.dados_extras then
        if type(self.vantagens.dados_extras) == "number" then
            extras = extras + math.max(0, math.floor(self.vantagens.dados_extras))
        elseif self.vantagens.dados_extras == true then
            extras = extras + 1
        end
    end
    dadosQtd = dadosQtd + extras

    local limCrit = limiteCrit or 6
    if dadosQtd <= 0 then return 0, "(0)", 0 end

    local soma, resultados, qtdCrit = 0, {}, 0
    for i = 1, dadosQtd do
        local v = math.random(1, 6)
        if i == 1 and self.desvantagens and self.desvantagens.amaldicoado then v = 1 end
        if v >= limCrit then qtdCrit = qtdCrit + 1 end
        soma = soma + v
        table.insert(resultados, tostring(v))
    end
    return soma, "(" .. table.concat(resultados, "+") .. ")", qtdCrit
end

function Entidade:atacar(alvo)
    local dadosAtk = 1 + (self.featsArmados or 0) + (self.buffFuria or 0)
    if self.ehBoss then dadosAtk = dadosAtk + 1 end
    if self.desvantagens and self.desvantagens.fragil and self.hp <= math.floor(self.maxHp / 2) then
        dadosAtk = math.max(1, dadosAtk - 1)
    end

    local bonusArma = (self.arma and (self.arma.bonus or self.arma.dano)) or 0
    local poderBase = self:getPodanza() + bonusArma
    local poderTotal = poderBase
    if self.desvantagens and self.desvantagens.lento then poderTotal = math.max(0, poderTotal - 2) end

    local limCrit = self:getLimiteCritico()
    local rolAtk, strAtk, qtdCritAtk = self:rolarDados(dadosAtk, limCrit)
    local rolDef, strDef = alvo:rolarDados(1)

    -- Critico fisico universal: dois (ou mais) dados >= limCrit (6,6 padrao; Especialista: 4,4 Nv 10 / 3,3 Nv 20)
    -- Soma Poder + bonus da arma mais uma vez. Nao se aplica a magia.
    local critico = ((qtdCritAtk or 0) >= 2)
    local bonusCrit = critico and poderBase or 0

    local defTotal = alvo:getArmanza()
    if alvo.armadura then
        defTotal = defTotal + (alvo.armadura.defesa or alvo.armadura.bonus or 0)
    end

    local danoFinal = math.max(1, (rolAtk + poderTotal + bonusCrit) - (rolDef + defTotal))
    danoFinal = Traits.aplicar(self, "onAttack", danoFinal)
    if danoFinal > 0 then
        danoFinal = Traits.aplicar(alvo, "onDefense", danoFinal)
        if alvo.armadura and (alvo.armadura.rd or 0) > 0 then
            danoFinal = math.max(0, danoFinal - alvo.armadura.rd)
        end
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

    local danoAplicado, eventoAlvo, manaAbsorvida = alvo:receberDano(danoFinal)
    if Efeitos and Efeitos.dano and danoAplicado > 0 and alvo.x and alvo.y and not (alvo.emBatalhaTela) then
        Efeitos.dano(alvo.x, alvo.y, danoAplicado, (self.featsArmados or 0) > 0, nil, true)
    end
    self.featsArmados = 0
    if (self.turnosFuria or 0) <= 0 then self.buffFuria = 0 end

    return danoAplicado, strAtk, poderTotal, strDef, eventoAlvo, manaAbsorvida, critico, limCrit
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
    if info.tipo == "defesa" and self.manaShieldAtivo then
        return false, "Mana Shield is already active."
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

    elseif info.tipo == "dano_variado" then
        local defAlvo = target and math.floor((target:getArmanza() or 0) / 6) or 0
        local dmg = math.max(20, (dado + bonusMagia + haz * 4) - defAlvo)
        if target then target:receberDano(dmg) end
        return true, string.format("%s hit %s (-%d HP).", info.nome, target and target.nome or "target", dmg)

    elseif info.tipo == "cura" then
        local cura = 10 + (haz * 2) + bonusMagia
        local antes = self.hp or 0
        self.hp = math.min(self.maxHp, antes + cura)
        return true, string.format("%s restored +%d HP.", info.nome, self.hp - antes)

    elseif info.tipo == "mta_cura" then
        local cura = 20 + (haz * 3) + bonusMagia
        local antes = self.hp or 0
        self.hp = math.min(self.maxHp, antes + cura)
        return true, string.format("%s restored +%d HP.", info.nome, self.hp - antes)

    elseif info.tipo == "full_heal" then
        local antes = self.hp or 0
        self.hp = self.maxHp
        return true, string.format("%s restored ALL HP (+%d HP).", info.nome, self.hp - antes)

    elseif info.tipo == "dano_area" then
        local baseDado = (idMagia == "blizzardayn")
            and (math.random(1, 6) + math.random(1, 6))
            or dado
        local acertados = 0
        for _, mob in ipairs(lista) do
            if mob and mob.vivo then
                local defMob = math.floor((mob:getArmanza() or 0) / 2)
                local dmg = math.max(3, baseDado + bonusMagia + (haz * 3) - defMob)
                mob:receberDano(dmg)
                acertados = acertados + 1
            end
        end
        return true, string.format("%s hit %d enemies in area.", info.nome, acertados)

    elseif info.tipo == "total_destruction" then
        local baseDado = (idMagia == "oreon")
            and (math.random(1, 6) + math.random(1, 6) + math.random(1, 6))
            or dado
        local acertados = 0
        for _, mob in ipairs(lista) do
            if mob and mob.vivo then
                local defMob = math.floor((mob:getArmanza() or 0) / 12)
                local dmg = math.max(150, baseDado + bonusMagia + (haz * 9) - defMob)
                mob:receberDano(dmg)
                acertados = acertados + 1
            end
        end
        return true, string.format("%s hit %d enemies in area.", info.nome, acertados)

    elseif info.tipo == "buff_arm" then
        self.turnosArmadura = (self.turnosArmadura or 0) + 4
        self.absorcaoArmadura = math.max(self.absorcaoArmadura or 0, 4)
        return true, "Arcane Shield active (+4 absorption for 4 turns)."

    elseif info.tipo == "barrier" then
        self.turnosArmadura = (self.turnosArmadura or 0) + 6
        self.absorcaoArmadura = math.max(self.absorcaoArmadura or 0, 6)
        return true, "Soul Barrier active (+6 absorption for 6 turns)."

    elseif info.tipo == "barreira_diamante" then
        self.turnosArmadura = (self.turnosArmadura or 0) + 10
        self.absorcaoArmadura = math.max(self.absorcaoArmadura or 0, 18)
        return true, "Diamond Barrier active (+18 absorption for 10 turns)."

    elseif info.tipo == "defesa" then
        self.manaShieldAtivo = true
        if (self.mana or 0) <= 0 then
            return true, "Mana Shield active! (Warning: 0 MP left — restore Mana to absorb hits.)"
        end
        return true, "Mana Shield active! Damage will be absorbed by Mana."

    elseif info.tipo == "dano_fogo" then
        local defAlvo = target and math.floor((target:getArmanza() or 0) / 4) or 0
        local dmg = math.max(4, math.random(1, 6) + math.random(1, 6) + bonusMagia + 4 + (haz * 2) - defAlvo)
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

    elseif info.tipo == "dano_fogao" then
        local defAlvo = target and math.floor((target:getArmanza() or 0) / 6) or 0
        local dmg = math.max(8, math.random(1, 6) + math.random(1, 6) + bonusMagia + 8 + (haz * 3) - defAlvo)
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

    elseif info.tipo == "area_fire" then
        local acertados = 0
        for _, mob in ipairs(lista) do
            if mob and mob.vivo then
                local defMob = math.floor((mob:getArmanza() or 0) / 8)
                local dmg = math.max(12, math.random(1, 6) + math.random(1, 6) + bonusMagia + 12 + (haz * 3) - defMob)
                mob:receberDano(dmg)
                if Efeitos and Efeitos.fogoPixelado and mob.x and mob.y and not mob.emBatalhaTela then
                    Efeitos.fogoPixelado(mob.x, mob.y, true)
                end
                if Efeitos and Efeitos.dano and mob.x and mob.y and not mob.emBatalhaTela then
                    Efeitos.dano(mob.x, mob.y, dmg, true, { 1.0, 0.55, 0.15 }, true)
                end
                acertados = acertados + 1
            end
        end
        return true, string.format("%s incinerated %d enemies in area.", info.nome, acertados)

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
        local cura = math.max(2, math.floor(dmg * 0.5))
        self.hp = math.min(self.maxHp, (self.hp or 0) + cura)
        return true, string.format("%s drained %d HP (+%d healed).", info.nome, dmg, cura)

    elseif info.tipo == "debuff_area" then
        for _, mob in ipairs(lista) do
            if mob and mob.vivo then
                mob:receberDano(math.max(2, dado + bonusMagia + haz))
                mob.armanza = math.max(0, (mob.armanza or 1) - 3)
            end
        end
        return true, "Tentacles of the Abyss reduced enemies' Armanza."

    elseif info.tipo == "esfera_deca" then
        for _, mob in ipairs(lista) do
            if mob and mob.vivo then
                mob:receberDano(math.max(8, dado + bonusMagia + haz))
                mob.armanza = math.max(0, (mob.armanza or 1) - 12)
                mob.podanza = math.max(0, (mob.podanza or 1) - 12)
                mob.hazanza = math.max(0, (mob.hazanza or 1) - 12)
            end
        end
        return true, "Sphere of Decay reduced all of enemies' attributes!"

    elseif info.tipo == "buff_furia" then
        self.buffFuria = 2
        self.turnosFuria = 4
        return true, "Fury active (+2 extra dice for 4 turns)."

    elseif info.tipo == "buff_pedra" then
        self.turnosPedra = 5
        return true, "Stoneskin active (-8 damage for 5 rounds)."

    elseif info.tipo == "confusao" then
        if target then target.confuso = true end
        return true, string.format("%s confused %s.", info.nome, target and target.nome or "target")

    elseif info.tipo == "dano_pesado" then
        local base = math.random(1, 6) + math.random(1, 6) + math.random(1, 6) + bonusMagia + (haz * 4)
        for _, mob in ipairs(lista) do
            if mob and mob.vivo then
                local defMob = math.floor((mob:getArmanza() or 0) / 4)
                mob:receberDano(math.max(6, base - defMob))
            end
        end
        return true, "Meteor Fall struck the area."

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
        return true, string.format("Blackhole Vortex restored +%d Mana.", totalDreno)

    elseif info.tipo == "suprema" then
        local qtdDados = temMagia and 6 or 4
        local danoPuro = bonusMagia + (haz * 5)
        for _ = 1, qtdDados do
            danoPuro = danoPuro + math.random(1, 6)
        end
        for _, mob in ipairs(lista) do
            if mob and mob.vivo then
                mob:receberDano(danoPuro)
            end
        end
        return true, string.format("Apocalipse Wrath dealt %d damage.", danoPuro)
    end

    return true, "Spell cast."
end

return Entidade
