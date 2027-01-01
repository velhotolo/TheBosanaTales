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

Entidade.MAESTRIA_DANO = {
    adaga = 4, lanca = 4, espada = 6, machado = 8, martelo = 8,
}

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
        manaShieldAtivo    = dados.manaShieldAtivo or false,
        powerBlowAtivo     = false,
        sobrecargaAtiva    = false,
        shadowplayAtivo    = false,
        ultimoFolegoUsado  = false,
        turnosFuriaInc     = dados.turnosFuriaInc or 0,
        turnosLaminaVeneno = dados.turnosLaminaVeneno or 0,
        turnosQuebraEscudo = dados.turnosQuebraEscudo or 0,
        turnosCongelado    = dados.turnosCongelado or 0,
        turnosCego         = dados.turnosCego or 0,
        turnosCooldownCura = 0,
        buffVenenoArma     = dados.buffVenenoArma or 0,
        turnosVenenoArma   = dados.turnosVenenoArma or 0,
        buffDefesaDado     = dados.buffDefesaDado or 0,
        turnosDefesaDado   = dados.turnosDefesaDado or 0,
        buffManaRegen      = dados.buffManaRegen or 0,
        turnosManaRegen    = dados.turnosManaRegen or 0,
        turnosLuck         = dados.turnosLuck or 0,
        buffEspinhos       = dados.buffEspinhos or 0,
        turnosEspinhos     = dados.turnosEspinhos or 0,
        buffRouboVida      = dados.buffRouboVida or 0,
        turnosRouboVida    = dados.turnosRouboVida or 0,
        passosRegen        = 0,
        paralisado         = false,
        confuso            = false,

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
    self.powerBlowAtivo = false
    self.sobrecargaAtiva = false
    self.shadowplayAtivo = false
    self.ultimoFolegoUsado = false
    self.turnosFuriaInc = 0
    self.turnosLaminaVeneno = 0
    self.turnosQuebraEscudo = 0
    self.turnosCongelado = 0
    self.turnosCego = 0
    self.turnosCooldownCura = 0
    self.featsArmados = 0
    self.paralisado = false
    self.confuso = false
end

function Entidade:temHabilidade(idHab)
    return self.habilidades and self.habilidades[idHab] ~= nil and self.habilidades[idHab] ~= false
end

function Entidade:getBonusMaestria(armaObj)
    local arma = armaObj or self.arma
    if not arma or not arma.subtipo or not self.vantagens then return 0 end
    if self.vantagens["master" .. arma.subtipo] or self.vantagens[arma.subtipo] then
        return Entidade.MAESTRIA_DANO[arma.subtipo] or 0
    end
    return 0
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
    if (self.turnosQuebraEscudo or 0) > 0 then v = math.floor(v / 2) end
    return v
end

-- ganharDiferenca: soma ao HP/Mana atual o aumento do máximo (só em ponto de atributo;
-- na troca de equipamento o valor atual apenas é limitado ao novo máximo)
function Entidade:recalcularDerivados(recuperarTudo, ganharDiferenca, armasCatalogo)
    if self.ehMonstro then return end
    local pod = (self.podanza or 1) + ((self.anel and self.anel.bonusPod) or 0)
    local haz = (self.hazanza or 1) + ((self.anel and self.anel.bonusHaz) or 0)
    local arm = (self.armanza or 1) + ((self.anel and self.anel.bonusArm) or 0)

    local conjurador = self.podeMagia
        or (self.classeId == "mago")
        or (self.vantagens and self.vantagens.mago == true)
    local bonusHpAnel   = (self.anel and self.anel.bonusHp) or 0
    local bonusManaAnel = (self.anel and self.anel.bonusMana) or 0

    local novoMaxHp    = 15 + (arm * 4) + bonusHpAnel
    local novoMaxMana  = conjurador and (8 + (haz * 3) + bonusManaAnel) or bonusManaAnel
    local novoMaxFeats = 2 + math.floor((pod + haz) / 2)

    -- Bônus de Traits (+Vida / +Mana / +Feats)
    if self.vantagens and self.vantagens.mais_vida then novoMaxHp = novoMaxHp + 12 end
    if self.vantagens and self.vantagens.mais_mana then novoMaxMana = novoMaxMana + 8 end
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
        if self.vantagens and (self.vantagens.cajado or self.vantagens.mastercajado) then
            manaCajado = manaCajado + 24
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
    if (self.turnosFuriaInc or 0) > 0 then
        self.turnosFuriaInc = self.turnosFuriaInc - 1
    end
    if (self.turnosLaminaVeneno or 0) > 0 then
        self.turnosLaminaVeneno = self.turnosLaminaVeneno - 1
    end
    if (self.turnosQuebraEscudo or 0) > 0 then
        self.turnosQuebraEscudo = self.turnosQuebraEscudo - 1
    end
    if (self.turnosCongelado or 0) > 0 then
        self.turnosCongelado = self.turnosCongelado - 1
    end
    if (self.turnosCego or 0) > 0 then
        self.turnosCego = self.turnosCego - 1
    end
    if (self.turnosCooldownCura or 0) > 0 then
        self.turnosCooldownCura = self.turnosCooldownCura - 1
    end
    if (self.turnosVenenoArma or 0) > 0 then
        self.turnosVenenoArma = self.turnosVenenoArma - 1
        if self.turnosVenenoArma <= 0 then self.buffVenenoArma = 0 end
    end
    if (self.turnosDefesaDado or 0) > 0 then
        self.turnosDefesaDado = self.turnosDefesaDado - 1
        if self.turnosDefesaDado <= 0 then self.buffDefesaDado = 0 end
    end
    if (self.turnosLuck or 0) > 0 then
        self.turnosLuck = self.turnosLuck - 1
    end
    if (self.turnosEspinhos or 0) > 0 then
        self.turnosEspinhos = self.turnosEspinhos - 1
        if self.turnosEspinhos <= 0 then self.buffEspinhos = 0 end
    end
    if (self.turnosRouboVida or 0) > 0 then
        self.turnosRouboVida = self.turnosRouboVida - 1
        if self.turnosRouboVida <= 0 then self.buffRouboVida = 0 end
    end

    -- Regeneracao de Mana (Fluxo Arcano + Focus Incense)
    local manaRegenTotal = 0
    if self:temHabilidade("fluxo_arcano") and self.vivo and (self.maxMana or 0) > 0 then
        manaRegenTotal = manaRegenTotal + 2 + math.floor(self:getHazanza() / 5)
    end
    if (self.turnosManaRegen or 0) > 0 then
        manaRegenTotal = manaRegenTotal + (self.buffManaRegen or 0)
        self.turnosManaRegen = self.turnosManaRegen - 1
        if self.turnosManaRegen <= 0 then self.buffManaRegen = 0 end
    end
    if manaRegenTotal > 0 and self.vivo and (self.maxMana or 0) > 0 and (self.mana or 0) < self.maxMana then
        local mAntes = self.mana or 0
        self.mana = math.min(self.maxMana, mAntes + manaRegenTotal)
        table.insert(msgs, string.format("%s restored +%d Mana!", self.nome, self.mana - mAntes))
    end

    -- Status negativos: Veneno e Sangramento (curáveis com Pure Antidote / Hemostatic Bandage)
    if (self.turnosVeneno or 0) > 0 and self.vivo then
        local dv = math.max(1, self.danoVeneno or 2)
        self.turnosVeneno = self.turnosVeneno - 1
        if self.turnosVeneno <= 0 then self.danoVeneno = 0 end
        self.hp = math.max(0, (self.hp or 0) - dv)
        if self.desvantagens and self.desvantagens.easy and self.hp <= 5 then self.hp = 0 end
        if self.hp <= 0 then
            if self:temHabilidade("ultimo_folego") and not self.ultimoFolegoUsado then
                self.ultimoFolegoUsado = true
                self.hp = 1
                self.vivo = true
                self.feats = math.min(self.maxFeats or 1, (self.feats or 0) + 3)
                table.insert(msgs, string.format("%s survived poison with LAST STAND (1 HP, +3 Feats)!", self.nome))
            else
                self.vivo = false
            end
        end
        table.insert(msgs, string.format("%s took -%d poison damage!", self.nome, dv))
    end
    if (self.turnosSangramento or 0) > 0 and self.vivo then
        local ds = math.max(1, self.danoSangramento or 1)
        self.turnosSangramento = self.turnosSangramento - 1
        if self.turnosSangramento <= 0 then self.danoSangramento = 0 end
        self.hp = math.max(0, (self.hp or 0) - ds)
        if self.desvantagens and self.desvantagens.easy and self.hp <= 5 then self.hp = 0 end
        if self.hp <= 0 then
            if self:temHabilidade("ultimo_folego") and not self.ultimoFolegoUsado then
                self.ultimoFolegoUsado = true
                self.hp = 1
                self.vivo = true
                self.feats = math.min(self.maxFeats or 1, (self.feats or 0) + 3)
                table.insert(msgs, string.format("%s survived bleeding with LAST STAND (1 HP, +3 Feats)!", self.nome))
            else
                self.vivo = false
            end
        end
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

-- Retorna: danoNoHp, evento ("mana_shield" | "mana_shield_quebrou" | "ultimo_folego" | nil), manaAbsorvida
function Entidade:receberDano(dano)
    dano = math.max(0, math.floor(dano or 0))
    if dano == 0 then return 0, nil, 0 end

    -- Prisao Temporal: alvo congelado sofre 50% menos dano
    if (self.turnosCongelado or 0) > 0 then
        dano = math.max(1, math.floor(dano * 0.5))
    end
    -- Furia Incontrolavel: recebe +25% de dano
    if (self.turnosFuriaInc or 0) > 0 then
        dano = math.ceil(dano * 1.25)
    end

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
        if self:temHabilidade("ultimo_folego") and not self.ultimoFolegoUsado then
            self.ultimoFolegoUsado = true
            self.hp = 1
            self.vivo = true
            self.feats = math.min(self.maxFeats or 1, (self.feats or 0) + 3)
            evento = "ultimo_folego"
        else
            self.vivo = false
        end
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

-- Limite de critico fisico por classe/nivel/habilidade (6 padrao; Especialista: 4 Nv 10, 3 Nv 20)
function Entidade:getLimiteCritico()
    if self:temHabilidade("improved_critic_20") then return 3 end
    if self:temHabilidade("improved_critic_10") then return 4 end
    if not self.ehMonstro and self.classeId == "especialista" then
        local nv = self.nivel or 1
        if nv >= 20 then return 3 end
        if nv >= 10 then return 4 end
    end
    return 6
end

function Entidade:rolarDados(qtd, limiteCrit, maximizar)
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

    local vals = {}
    for i = 1, dadosQtd do
        local v = maximizar and 6 or math.random(1, 6)
        if not maximizar and i == 1 and self.desvantagens and self.desvantagens.amaldicoado then
            v = 1
        end
        vals[i] = v
    end
    -- Lucky trait ou Lucky Dust: garante ultimo dado = 6
    if not maximizar and ((self.vantagens and self.vantagens.luck) or (self.turnosLuck or 0) > 0) then
        vals[#vals] = 6
    end

    local soma, resultados, qtdCrit = 0, {}, 0
    for i = 1, #vals do
        local v = vals[i]
        if v >= limCrit then qtdCrit = qtdCrit + 1 end
        soma = soma + v
        resultados[i] = tostring(v)
    end
    return soma, "(" .. table.concat(resultados, "+") .. ")", qtdCrit
end

function Entidade:atacar(alvo, opts)
    opts = opts or {}
    local extrasInfo = {}

    -- Esquiva Fantasma (Especialista Nv 32): 20% de chance de esquivar completamente ataques fisicos
    if alvo and alvo:temHabilidade("esquiva_fantasma") and not opts.ignorarEsquiva and math.random(100) <= 20 then
        extrasInfo.esquiva = true
        self.featsArmados = 0
        self.powerBlowAtivo = false
        if (self.turnosFuria or 0) <= 0 then self.buffFuria = 0 end
        return 0, "(dodge)", 0, "(0)", "esquiva", 0, false, 6, extrasInfo
    end

    local powerBlow = (self.powerBlowAtivo == true) or (opts.maximizar == true)
    if powerBlow then extrasInfo.powerBlow = true end

    local dadosAtk = 1 + (self.featsArmados or 0) + (self.buffFuria or 0)
    if self.ehBoss then dadosAtk = dadosAtk + 1 end
    if self.desvantagens and self.desvantagens.fragil and self.hp <= math.floor(self.maxHp / 2) then
        dadosAtk = math.max(1, dadosAtk - 1)
    end

    local bonusArma = (self.arma and (self.arma.bonus or self.arma.dano)) or 0
    local bonusMaestria = self:getBonusMaestria(self.arma)
    local poderBase = self:getPodanza() + bonusArma + bonusMaestria
    local poderTotal = poderBase
    if self.desvantagens and self.desvantagens.lento then poderTotal = math.max(0, poderTotal - 2) end

    local limCrit = self:getLimiteCritico()
    local rolAtk, strAtk, qtdCritAtk = self:rolarDados(dadosAtk, limCrit, powerBlow)

    -- Defesa: 1d6 (+1d6 Super Reflexes + buff Reflex Elixir)
    local dadosDef = 1
    if alvo.vantagens and alvo.vantagens.reflexes then dadosDef = dadosDef + 1 end
    if (alvo.turnosDefesaDado or 0) > 0 then dadosDef = dadosDef + (alvo.buffDefesaDado or 1) end
    local rolDef, strDef
    if powerBlow then
        rolDef, strDef = dadosDef, "(" .. string.rep("1+", math.max(0, dadosDef - 1)) .. "1)"
    else
        rolDef, strDef = alvo:rolarDados(dadosDef)
    end

    -- Critico fisico universal: dois (ou mais) dados >= limCrit (6,6 padrao; Especialista: 4,4 Nv 10 / 3,3 Nv 20)
    -- Olho de Aguia (Esp Nv 19): +10% margem de critico e multiplicador sobe de 2x para 2.5x (+1.5x extra)
    local critico = ((qtdCritAtk or 0) >= 2)
    local temOlho = self:temHabilidade("olho_aguia")
    if not critico and temOlho and math.random(100) <= 10 then
        critico = true
        extrasInfo.olhoAguiaCrit = true
    end
    local bonusCrit = critico and math.floor(poderBase * (temOlho and 1.5 or 1.0)) or 0

    local defTotal, rdArm = 0, 0
    if not opts.ignorarArmadura then
        defTotal = alvo:getArmanza()
        if alvo.armadura then
            defTotal = defTotal + (alvo.armadura.defesa or alvo.armadura.bonus or 0)
            rdArm = alvo.armadura.rd or 0
        end
    end

    local danoFinal = math.max(1, (rolAtk + poderTotal + bonusCrit) - (rolDef + defTotal))
    if not powerBlow then
        danoFinal = Traits.aplicar(self, "onAttack", danoFinal)
    elseif self.vantagens and self.vantagens.pulo_duplo then
        danoFinal = danoFinal + 4
    end

    if danoFinal > 0 then
        danoFinal = Traits.aplicar(alvo, "onDefense", danoFinal)
        if rdArm > 0 then
            danoFinal = math.max(0, danoFinal - rdArm)
        end
        if (alvo.turnosArmadura or 0) > 0 then
            local abs = (alvo.absorcaoArmadura and alvo.absorcaoArmadura > 0) and alvo.absorcaoArmadura or 3
            danoFinal = math.max(0, danoFinal - abs)
        end
        if (alvo.turnosPedra or 0) > 0 then
            danoFinal = math.max(0, danoFinal - 8)
        end
        -- Pele de Ferro (Guerreiro Nv 26)
        if alvo:temHabilidade("pele_ferro") and not opts.ignorarArmadura then
            local redFerro = math.max(1, 2 + math.floor(alvo:getArmanza() / 4))
            danoFinal = math.max(0, danoFinal - redFerro)
        end
        if alvo.desvantagens and alvo.desvantagens.pele_mole then
            danoFinal = danoFinal + 2
        end
        if alvo.desvantagens and alvo.desvantagens.ponto_fraco and math.random(1, 6) == 1 then
            danoFinal = danoFinal + 4
        end
        -- Skilled (Guerreiro Nv 4): +2 em ataques fisicos
        if self:temHabilidade("skilled") then
            danoFinal = danoFinal + 2
        end
        if self.vantagens and self.vantagens.ambi then
            danoFinal = danoFinal + math.max(1, math.floor(danoFinal * 0.5))
        end
        if Pericias.tem(self, "luta") or Pericias.tem(self, "combate") then
            local dadoLuta = powerBlow and 6 or math.random(1, 6)
            local bonusComb = (self.bonusPericia and self.bonusPericia.combate) or 0
            danoFinal = danoFinal + dadoLuta + bonusComb
        end
        -- Golpe do Colosso (Guerreiro Nv 48): soma Podanza inteira ao dano final
        if opts.somaPodanzaFinal then
            danoFinal = danoFinal + self:getPodanza()
        end
        -- Furia Incontrolavel (Guerreiro Nv 33): +50% de dano causado
        if (self.turnosFuriaInc or 0) > 0 then
            danoFinal = math.floor(danoFinal * 1.5)
        end
        -- Execucao Silenciosa (Esp Nv 47): alvo < 30% HP sofre 3x (1.75x contra Chefe)
        if opts.execucao and (alvo.hp or 0) < ((alvo.maxHp or 1) * 0.30) then
            local mult = alvo.ehBoss and 1.75 or 3.0
            danoFinal = math.floor(danoFinal * mult)
            extrasInfo.execucaoAtivada = true
        end
        -- Venom Oil: +dano veneno por golpe
        if (self.turnosVenenoArma or 0) > 0 and (self.buffVenenoArma or 0) > 0 then
            danoFinal = danoFinal + self.buffVenenoArma
        end
    end

    local danoAplicado, eventoAlvo, manaAbsorvida = alvo:receberDano(danoFinal)
    if eventoAlvo == "ultimo_folego" then extrasInfo.ultimoFolego = true end

    if danoAplicado > 0 then
        -- Vampiric Draught: cura HP em cada acerto
        if (self.turnosRouboVida or 0) > 0 and self.vivo and self.hp < self.maxHp then
            local rv = self.buffRouboVida or 3
            local antes = self.hp
            self.hp = math.min(self.maxHp, self.hp + rv)
            extrasInfo.rouboVida = self.hp - antes
        end
        -- Lamina Envenenada (Esp Nv 25): envenena o alvo
        if (self.turnosLaminaVeneno or 0) > 0 and alvo.vivo then
            local pDmg = 4 + math.floor(self:getHazanza() / 3)
            alvo.turnosVeneno = 3
            alvo.danoVeneno = math.max(alvo.danoVeneno or 0, pDmg)
            extrasInfo.envenenou = pDmg
        end
        -- Thorn Oil: reflete dano no atacante
        if (alvo.turnosEspinhos or 0) > 0 and self.vivo then
            local esp = alvo.buffEspinhos or 4
            local espApl = self:receberDano(esp)
            extrasInfo.espinhos = espApl
        end
        -- Quebra-Escudo (Guerreiro Nv 20)
        if opts.quebraEscudo and alvo.vivo then
            alvo.turnosQuebraEscudo = 3
            extrasInfo.quebrouEscudo = true
        end
        -- Golpe Baixo (Esp Nv 14)
        if opts.golpeBaixo and alvo.vivo then
            local chAtord = math.min(90, 50 + self:getHazanza())
            if math.random(100) <= chAtord then
                alvo.paralisado = true
                extrasInfo.atordoou = true
            end
        end
    end

    if Efeitos and Efeitos.dano and danoAplicado > 0 and alvo.x and alvo.y and not (alvo.emBatalhaTela) then
        Efeitos.dano(alvo.x, alvo.y, danoAplicado, (self.featsArmados or 0) > 0 or powerBlow, nil, true)
    end
    self.featsArmados = 0
    self.powerBlowAtivo = false
    if (self.turnosFuria or 0) <= 0 then self.buffFuria = 0 end

    return danoAplicado, strAtk, poderTotal, strDef, eventoAlvo, manaAbsorvida, critico, limCrit, extrasInfo
end

local TIPOS_MAGIA_NAO_OFENSIVA = {
    cura = true, mta_cura = true, full_heal = true,
    buff_arm = true, barrier = true, barreira_diamante = true,
    defesa = true, buff_furia = true, buff_pedra = true,
}

function Entidade:getCustoMagia(idMagia)
    local info = Entidade.MAGIAS_POR_NIVEL[idMagia]
    if not info then return 0 end
    local custo = info.custo or 0
    if self:temHabilidade("maestria_elemental") then
        custo = math.max(1, math.floor(custo * 0.8))
    end
    if self.sobrecargaAtiva and not TIPOS_MAGIA_NAO_OFENSIVA[info.tipo] then
        custo = custo * 2
    end
    return custo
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

    local ehOfensiva = not TIPOS_MAGIA_NAO_OFENSIVA[info.tipo]
    local custoFinal = self:getCustoMagia(idMagia)
    if (self.mana or 0) < custoFinal then
        return false, string.format("Insufficient Mana (cost: %d MP).", custoFinal)
    end

    local sobrecarga = ehOfensiva and (self.sobrecargaAtiva == true)
    if sobrecarga then self.sobrecargaAtiva = false end
    self.mana = self.mana - custoFinal

    local lista = {}
    if type(alvos) == "table" then
        for _, v in ipairs(alvos) do
            table.insert(lista, v)
        end
    elseif alvos then
        table.insert(lista, alvos)
    end

    local function d6() return sobrecarga and 6 or math.random(1, 6) end
    local function multMag(dmg)
        if sobrecarga then dmg = math.floor(dmg * 1.3) end
        if (self.turnosFuriaInc or 0) > 0 then dmg = math.floor(dmg * 1.5) end
        return dmg
    end

    local target = alvoUnico or lista[1]
    local dado = d6()
    local haz = self:getHazanza()
    local temMagia = Pericias.tem(self, "magia")
    local bonusPerMag = (self.bonusPericia and self.bonusPericia.magia) or 0
    local bonusMagia = (temMagia and (d6() + d6()) or 0) + bonusPerMag

    if info.tipo == "dano_unico" then
        local defAlvo = target and math.floor((target:getArmanza() or 0) / 2) or 0
        local dmg = multMag(math.max(2, (dado + bonusMagia + haz + 4) - defAlvo))
        if target then target:receberDano(dmg) end
        return true, string.format("%s hit %s (-%d HP).", info.nome, target and target.nome or "target", dmg)

    elseif info.tipo == "dano_variado" then
        local defAlvo = target and math.floor((target:getArmanza() or 0) / 6) or 0
        local dmg = multMag(math.max(20, (dado + bonusMagia + haz * 4) - defAlvo))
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
            and (d6() + d6())
            or dado
        local acertados = 0
        for _, mob in ipairs(lista) do
            if mob and mob.vivo then
                local defMob = math.floor((mob:getArmanza() or 0) / 2)
                local dmg = multMag(math.max(3, baseDado + bonusMagia + (haz * 3) - defMob))
                mob:receberDano(dmg)
                acertados = acertados + 1
            end
        end
        return true, string.format("%s hit %d enemies in area.", info.nome, acertados)

    elseif info.tipo == "total_destruction" then
        local baseDado = (idMagia == "oreon")
            and (d6() + d6() + d6())
            or dado
        local acertados = 0
        for _, mob in ipairs(lista) do
            if mob and mob.vivo then
                local defMob = math.floor((mob:getArmanza() or 0) / 12)
                local dmg = multMag(math.max(150, baseDado + bonusMagia + (haz * 9) - defMob))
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
        local dmg = multMag(math.max(4, d6() + d6() + bonusMagia + 4 + (haz * 2) - defAlvo))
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
        local dmg = multMag(math.max(8, d6() + d6() + bonusMagia + 8 + (haz * 3) - defAlvo))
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
                local dmg = multMag(math.max(12, d6() + d6() + bonusMagia + 12 + (haz * 3) - defMob))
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
        local dmg = multMag(math.max(2, dado + bonusMagia + (haz * 2)))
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
        local dmgPrincipal = multMag(math.max(4, (dado + bonusMagia + 4 + (haz * 2)) - defAlvo))
        if target then target:receberDano(dmgPrincipal) end
        for _, mob in ipairs(lista) do
            if mob and mob ~= target and mob.vivo then
                mob:receberDano(math.max(2, math.floor(dmgPrincipal * 0.6)))
            end
        end
        return true, string.format("%s chained lightning (-%d HP to primary target).", info.nome, dmgPrincipal)

    elseif info.tipo == "dreno" then
        local defAlvo = target and math.floor((target:getArmanza() or 0) / 2) or 0
        local dmg = multMag(math.max(3, dado + bonusMagia + (haz * 2) + 2 - defAlvo))
        if target then target:receberDano(dmg) end
        local cura = math.max(2, math.floor(dmg * 0.5))
        self.hp = math.min(self.maxHp, (self.hp or 0) + cura)
        return true, string.format("%s drained %d HP (+%d healed).", info.nome, dmg, cura)

    elseif info.tipo == "debuff_area" then
        for _, mob in ipairs(lista) do
            if mob and mob.vivo then
                mob:receberDano(multMag(math.max(2, dado + bonusMagia + haz)))
                mob.armanza = math.max(0, (mob.armanza or 1) - 3)
            end
        end
        return true, "Tentacles of the Abyss reduced enemies' Armanza."

    elseif info.tipo == "esfera_deca" then
        for _, mob in ipairs(lista) do
            if mob and mob.vivo then
                mob:receberDano(multMag(math.max(8, dado + bonusMagia + haz)))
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
        local base = d6() + d6() + d6() + bonusMagia + (haz * 4)
        for _, mob in ipairs(lista) do
            if mob and mob.vivo then
                local defMob = math.floor((mob:getArmanza() or 0) / 4)
                mob:receberDano(multMag(math.max(6, base - defMob)))
            end
        end
        return true, "Meteor Fall struck the area."

    elseif info.tipo == "vortice" then
        local totalDreno = 0
        for _, mob in ipairs(lista) do
            if mob and mob.vivo then
                local dmg = multMag(math.max(4, dado + bonusMagia + (haz * 4)))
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
            danoPuro = danoPuro + d6()
        end
        danoPuro = multMag(danoPuro)
        for _, mob in ipairs(lista) do
            if mob and mob.vivo then
                mob:receberDano(danoPuro)
            end
        end
        return true, string.format("Apocalipse Wrath dealt %d damage.", danoPuro)
    end

    return true, "Spell cast."
end


function Entidade:getCustoHabilidadeMana(hab)
    local custo = (hab and hab.custoMana) or 0
    if custo > 0 and self:temHabilidade("maestria_elemental") then
        custo = math.max(1, math.floor(custo * 0.8))
    end
    if hab and hab.id == "cataclismo_arcano" and self.sobrecargaAtiva then
        custo = custo * 2
    end
    return custo
end

-- Retorna: ok (bool), msg (string), info (table: { encerraTurno, fugiu, roubou, itemId, alvo, dano, dano2, emArea, critico, extra, extra2 })
function Entidade:usarHabilidadeAtiva(idHab, inimigos, alvo, ctx)
    ctx = ctx or {}
    local hab = self.habilidades and self.habilidades[idHab]
    if not hab or type(hab) ~= "table" then
        return false, "Ability not unlocked."
    end
    if hab.tipo ~= "ativa" then
        return false, "This ability is passive (always active)."
    end

    local custoFeat = hab.custoFeat or 0
    local custoMana = self:getCustoHabilidadeMana(hab)
    if (self.feats or 0) < custoFeat then
        return false, string.format("Not enough Feats (requires %d).", custoFeat)
    end
    if (self.mana or 0) < custoMana then
        return false, string.format("Not enough Mana (requires %d MP).", custoMana)
    end

    local lista = inimigos or {}
    local target = alvo or lista[1]
    local res = { encerraTurno = true }

    -- Validacoes antes de gastar recurso
    if idHab == "double_strike" then
        if not (self.arma and self.arma.subtipo == "adaga") then
            return false, "Double Strike requires an equipped dagger!"
        end
        if not target or not target.vivo then return false, "No living target." end
    elseif idHab == "shadowplay" then
        for _, m in ipairs(lista) do
            if m and m.vivo and m.ehBoss then
                return false, "Cannot flee from a Boss with Shadowplay!"
            end
        end
    elseif idHab == "mana_shield" then
        if self.manaShieldAtivo then
            return false, "Mana Shield is already active."
        end
    elseif idHab == "power_blow" then
        if self.powerBlowAtivo then
            return false, "Power Blow is already armed!"
        end
    elseif idHab == "sobrecarga_magica" then
        if self.sobrecargaAtiva then
            return false, "Overload is already armed!"
        end
    elseif idHab == "steal" then
        if not target or not target.vivo then return false, "No living target." end
        if target.roubado then return false, target.nome .. " has already been picked clean!" end
    elseif idHab == "quebra_escudo" or idHab == "golpe_colosso" or idHab == "golpe_baixo" or idHab == "execucao_silenciosa" or idHab == "drenar_essencia" or idHab == "prisao_temporal" then
        if not target or not target.vivo then return false, "No living target." end
    end

    -- Debita custos
    self.feats = (self.feats or 0) - custoFeat
    self.mana  = (self.mana or 0) - custoMana

    -- ========================= GUERREIRO =========================
    if idHab == "power_blow" then
        self.powerBlowAtivo = true
        return true, "POWER BLOW armed! Next attack deals MAX damage! [free]", { encerraTurno = false }

    elseif idHab == "mighty_bastion" then
        self.buffArmanza = math.max(self.buffArmanza or 0, 4)
        self.turnosArmanza = math.max(self.turnosArmanza or 0, 3)
        return true, "MIGHTY BASTION! +4 Armanza for 3 turns!", res

    elseif idHab == "quebra_escudo" then
        local dmg, _, _, _, _, _, crit, _, extra = self:atacar(target, { quebraEscudo = true })
        res.dano = dmg; res.alvo = target; res.critico = crit; res.extra = extra; res.ataqueAnim = true
        return true, string.format("SHIELD BREAKER hit %s (-%d HP)%s!", target.nome, dmg,
            (extra and extra.quebrouEscudo) and " — Armanza halved (3t)" or ""), res

    elseif idHab == "furia_incontrolavel" then
        self.turnosFuriaInc = 3
        return true, "UNCONTROLLABLE FURY! +50% dmg dealt, +25% taken (3t)! [free]", { encerraTurno = false }

    elseif idHab == "golpe_colosso" then
        local dmg, _, _, _, _, _, crit, _, extra = self:atacar(target, { ignorarArmadura = true, somaPodanzaFinal = true })
        res.dano = dmg; res.alvo = target; res.critico = crit; res.extra = extra; res.ataqueAnim = true
        return true, string.format("COLOSSUS STRIKE ignored armor on %s (-%d HP)!", target.nome, dmg), res

    -- ========================= ESPECIALISTA =========================
    elseif idHab == "shadowplay" then
        local baseChance = math.min(85, 45 + (self:getHazanza() * 8))
        local chanceFinal = math.min(100, baseChance + 80)
        if math.random(100) <= chanceFinal then
            res.fugiu = true
            return true, string.format("SHADOWPLAY! Escaped into the shadows (%d%% chance)!", chanceFinal), res
        end
        return true, "SHADOWPLAY failed! Still trapped in combat!", res

    elseif idHab == "double_strike" then
        local d1, _, _, _, _, _, c1, _, e1 = self:atacar(target)
        res.alvo = target; res.dano = d1; res.critico = c1; res.extra = e1; res.ataqueAnim = true
        if target.vivo then
            local d2, _, _, _, _, _, c2, _, e2 = self:atacar(target)
            res.dano2 = d2; res.critico2 = c2; res.extra2 = e2
            return true, string.format("DOUBLE STRIKE on %s (-%d / -%d HP)!", target.nome, d1, d2), res
        end
        return true, string.format("DOUBLE STRIKE killed %s on 1st hit (-%d HP)!", target.nome, d1), res

    elseif idHab == "steal" then
        local chance = math.min(90, 5 + math.floor((self.nivel or 1) * 1.5))
        if math.random(100) <= chance then
            target.roubado = true
            local itemId = target.loot and target.loot.item
            res.roubou = true
            res.itemId = itemId
            return true, string.format("STEAL SUCCESS (%d%%) from %s!", chance, target.nome), res
        end
        return true, string.format("Steal failed (%d%% chance)!", chance), res

    elseif idHab == "golpe_baixo" then
        local dmg, _, _, _, _, _, crit, _, extra = self:atacar(target, { golpeBaixo = true })
        res.dano = dmg; res.alvo = target; res.critico = crit; res.extra = extra; res.ataqueAnim = true
        local stunTxt = (extra and extra.atordoou) and " — STUNNED (1t)!" or ""
        return true, string.format("LOW BLOW hit %s (-%d HP)%s", target.nome, dmg, stunTxt), res

    elseif idHab == "lamina_envenenada" then
        self.turnosLaminaVeneno = 4
        return true, string.format("POISONED BLADE! Hits poison %d/t (4t)! [free]", 4 + math.floor(self:getHazanza() / 3)), { encerraTurno = false }

    elseif idHab == "bomba_fumaca" then
        local cegos = 0
        for _, m in ipairs(lista) do
            if m and m.vivo then m.turnosCego = 2; cegos = cegos + 1 end
        end
        return true, string.format("SMOKE BOMB blinded %d enemy(ies) for 2 turns!", cegos), res

    elseif idHab == "execucao_silenciosa" then
        local dmg, _, _, _, _, _, crit, _, extra = self:atacar(target, { execucao = true })
        res.dano = dmg; res.alvo = target; res.critico = crit; res.extra = extra; res.ataqueAnim = true
        local exTxt = (extra and extra.execucaoAtivada) and " [EXECUTE!]" or ""
        return true, string.format("SILENT EXECUTION%s hit %s (-%d HP)!", exTxt, target.nome, dmg), res

    -- ========================= MAGO =========================
    elseif idHab == "mana_shield" then
        self.manaShieldAtivo = true
        return true, "MANA SHIELD active until battle ends!", res

    elseif idHab == "sobrecarga_magica" then
        self.sobrecargaAtiva = true
        return true, "ARCANE OVERLOAD! Next spell: 2x MP, MAX dice +30%! [free]", { encerraTurno = false }

    elseif idHab == "drenar_essencia" then
        local bonusPerMag = (self.bonusPericia and self.bonusPericia.magia) or 0
        local dmg = math.random(1, 6) + math.random(1, 6) + bonusPerMag
        if (self.turnosFuriaInc or 0) > 0 then dmg = math.floor(dmg * 1.5) end
        local apl = target:receberDano(dmg)
        local ganhoMp = math.max(1, math.floor(apl * 0.5))
        local mpAntes = self.mana or 0
        self.mana = math.min(self.maxMana or 0, mpAntes + ganhoMp)
        res.dano = apl; res.alvo = target; res.ataqueAnim = true
        return true, string.format("DRAIN ESSENCE hit %s (-%d HP, +%d MP)!", target.nome, apl, self.mana - mpAntes), res

    elseif idHab == "prisao_temporal" then
        target.turnosCongelado = 2
        return true, string.format("TIME PRISON froze %s for 2 turns (-50%% dmg taken)!", target.nome), res

    elseif idHab == "cataclismo_arcano" then
        local sobrec = (self.sobrecargaAtiva == true)
        if sobrec then self.sobrecargaAtiva = false end
        local base = 0
        for _ = 1, 6 do base = base + (sobrec and 10 or math.random(1, 10)) end
        local bonusPerMag = (self.bonusPericia and self.bonusPericia.magia) or 0
        local dmgTotal = base + self:getHazanza() + bonusPerMag
        if sobrec then dmgTotal = math.floor(dmgTotal * 1.3) end
        if (self.turnosFuriaInc or 0) > 0 then dmgTotal = math.floor(dmgTotal * 1.5) end
        local acertados = 0
        for _, m in ipairs(lista) do
            if m and m.vivo then
                m:receberDano(dmgTotal)
                acertados = acertados + 1
            end
        end
        res.emArea = true; res.danoArea = dmgTotal; res.ataqueAnim = true
        return true, string.format("ARCANE CATACLYSM struck %d enemy(ies) for %d dmg!", acertados, dmgTotal), res
    end

    return false, "Ability not implemented: " .. tostring(idHab)
end

return Entidade
