-- =========================================================================
-- ENTIDADE.LUA — Ficha, Progressão, Magias e Combate (Sistema Bosano)
-- =========================================================================
local Entidade = {}
Entidade.__index = Entidade

-- =========================================================================
-- CATÁLOGO DE MAGIAS (16 FEITIÇOS - NÍVEIS 1 A 20)
-- =========================================================================
Entidade.MAGIAS_POR_NIVEL = {
    fadudayn      = { nivel = 1,  custo = 2,  tipo = "dano_unico",   nome = "Fadudayn" },
    curatorayn    = { nivel = 1,  custo = 3,  tipo = "cura",         nome = "Toque Curatorayn" },
    nuvemayn      = { nivel = 2,  custo = 4,  tipo = "dano_area",    nome = "Nuvem Estaticayn" },
    escudayn      = { nivel = 3,  custo = 5,  tipo = "buff_arm",     nome = "Escudayn Arcano" },
    boladefogayn  = { nivel = 5,  custo = 6,  tipo = "dano_fogo",    nome = "Boladefogayn" },
    congelayn     = { nivel = 6,  custo = 7,  tipo = "controle",     nome = "Sopro Congelayn" },
    relampagayn   = { nivel = 7,  custo = 8,  tipo = "cadeia",       nome = "Relampagayn" },
    sanguessugayn = { nivel = 9,  custo = 9,  tipo = "dreno",        nome = "Sanguessugayn" },
    tentacolayn   = { nivel = 10, custo = 10, tipo = "debuff_area",  nome = "Tentacolayn Abissal" },
    blizzardayn   = { nivel = 11, custo = 11, tipo = "dano_area",    nome = "Ventania Blizzardayn" },
    furiarcanayn  = { nivel = 13, custo = 12, tipo = "buff_furia",   nome = "Furiarcanayn" },
    pedrayn       = { nivel = 14, custo = 13, tipo = "buff_pedra",   nome = "Carapaça Pedrayn" },
    pesadelayn    = { nivel = 15, custo = 14, tipo = "confusao",     nome = "Névoa Pesadelayn" },
    meteorayn     = { nivel = 17, custo = 16, tipo = "dano_pesado",  nome = "Queda de Meteorayn" },
    buraconegrayn = { nivel = 18, custo = 18, tipo = "vortice",      nome = "Vórtice Buraconegrayn" },
    apocalipsayn  = { nivel = 20, custo = 22, tipo = "suprema",      nome = "Ira Apocalipsayn" },
}

-- =========================================================================
-- INSTANCIAÇÃO
-- =========================================================================
function Entidade:new(dados)
    dados = dados or {}
    local instancia = setmetatable({
        nome           = dados.nome or "Herói",
        sprite         = dados.sprite or "heroi",
        classe         = dados.classe or "Guerreiro",
        podeMagia      = dados.podeMagia or false,
        x              = dados.x or 1,
        y              = dados.y or 1,
        vivo           = dados.vivo ~= false,

        -- Tríade de Atributos
        podanza        = dados.podanza or dados.pod or 2,
        hazanza        = dados.hazanza or dados.haz or 2,
        armanza        = dados.armanza or dados.arm or 2,

        -- Progressão e XP
        nivel          = dados.nivel or 1,
        xp             = dados.xp or 0,
        xpProximo      = dados.xpProximo or 250,
        pontosAtributo = dados.pontosAtributo or 0,
        xpRecompensa   = dados.xpRecompensa or 30,
        ouro           = dados.ouro or 0,

        -- Recursos Dinâmicos
        hp             = dados.hp,
        maxHp          = dados.maxHp or 25,
        mana           = dados.mana,
        maxMana        = dados.maxMana or 12,
        feats          = dados.feats,
        maxFeats       = dados.maxFeats or 3,
        featsArmados   = 0,

        -- Equipamento e Inventário
        inventario     = dados.inventario or {},
        arma           = dados.arma or { nome = "Desarmado", tipo = "arma", bonus = 0, peso = 0 },
        armadura       = dados.armadura or { nome = "Trapos", tipo = "armadura", defesa = 0, peso = 0 },

        -- Buffs e Status de Combate
        buffFuria        = 0,
        buffPodanza      = dados.buffPodanza or 0,
        turnosPodanza    = dados.turnosPodanza or 0,
        turnosArmadura   = dados.turnosArmadura or 0,
        absorcaoArmadura = dados.absorcaoArmadura or 0,
        turnosPedra      = 0,
        turnosRegen      = dados.turnosRegen or 0,
        paralisado       = false,
        confuso          = false,

        -- Traços
        vantagens      = dados.vantagens or {},
        desvantagens   = dados.desvantagens or {},
        ehBoss         = dados.ehBoss or false,
        ehBossFinal    = dados.ehBossFinal or false,
        loot           = dados.loot,
        sheet          = dados.sheet
    }, Entidade)

    if not dados.hp then
        instancia:recalcularDerivados(true)
    else
        instancia:recalcularDerivados(false)
    end

    -- Garante que se feats vier nulo/zero na inicialização, comece cheio
    if not instancia.feats or instancia.feats <= 0 then
        instancia.feats = instancia.maxFeats
    end

    return instancia
end

-- =========================================================================
-- RECALCULAR LIMITES E DERIVADOS
-- =========================================================================
function Entidade:recalcularDerivados(recuperarTudo)
   local pod = self.podanza or 4
    local haz = self.hazanza or 2
    local arm = self.armanza or 3

    -- Fórmulas atreladas puramente à tríade de atributos (sem influência do nível)
    local novoMaxHp    = 15 + (arm * 3)
    local novoMaxMana  = self.podeMagia and (10 + (pod * 3)) or 0
    local novoMaxFeats = 3 + math.floor(haz / 2)

    if recuperarTudo then
        self.hp = novoMaxHp
        self.mana = novoMaxMana
        self.feats = novoMaxFeats
    else
        if self.maxHp and self.maxHp > 0 then
            local deltaHp = novoMaxHp - self.maxHp
            self.hp = math.min(novoMaxHp, (self.hp or self.maxHp) + math.max(0, deltaHp))
        else
            self.hp = novoMaxHp
        end

        if self.podeMagia then
            if self.maxMana and self.maxMana > 0 then
                local deltaMana = novoMaxMana - self.maxMana
                self.mana = math.min(novoMaxMana, (self.mana or self.maxMana) + math.max(0, deltaMana))
            else
                self.mana = novoMaxMana
            end
        else
            self.mana = 0
        end

        -- Recupera/Ajusta Feats no avanço de nível
        if self.maxFeats and self.maxFeats > 0 then
            local deltaFeats = novoMaxFeats - self.maxFeats
            self.feats = math.min(novoMaxFeats, (self.feats or 0) + math.max(1, deltaFeats))
        else
            self.feats = novoMaxFeats
        end
    end

    self.maxHp = novoMaxHp
    self.maxMana = novoMaxMana
    self.maxFeats = novoMaxFeats

    if self.sheet then
        self.sheet.maxHp = self.maxHp
        self.sheet.hp = self.hp
        self.sheet.maxMana = self.maxMana
        self.sheet.mana = self.mana
        self.sheet.maxFeats = self.maxFeats
        self.sheet.feats = self.feats
        self.sheet.nivel = self.nivel
        self.sheet.pontosAtributo = self.pontosAtributo
        self.sheet.podanza = self.podanza
        self.sheet.hazanza = self.hazanza
        self.sheet.armanza = self.armanza
        self.sheet.xp = self.xp
        self.sheet.xpProximo = self.xpProximo
    end
end

-- =========================================================================
-- PROGRESSÃO DE EXPERIÊNCIA E LEVEL UP
-- =========================================================================
function Entidade:ganharXP(valor)
    valor = tonumber(valor) or 0
    self.xp = (self.xp or 0) + valor
    self.xpProximo = self.xpProximo or 250
    self.nivel = self.nivel or 1

    local subiuAlgumNivel = false
    local niveisGanhos = 0
    local atributosGanhos = 0

    while self.xp >= self.xpProximo do
        self.xp = self.xp - self.xpProximo
        self.nivel = self.nivel + 1
        niveisGanhos = niveisGanhos + 1
        subiuAlgumNivel = true

        self.xpProximo = math.floor(self.xpProximo * 1.3)

        if self.nivel % 4 == 0 then
            self.pontosAtributo = (self.pontosAtributo or 0) + 1
            atributosGanhos = atributosGanhos + 1
        end

        self:recalcularDerivados(false)
    end

    -- Restaura Feats ao subir de nível
    if subiuAlgumNivel then
        self.feats = self.maxFeats
    end

    if self.sheet then
        self.sheet.xp = self.xp
        self.sheet.xpProximo = self.xpProximo
        self.sheet.nivel = self.nivel
        self.sheet.pontosAtributo = self.pontosAtributo
        self.sheet.maxHp = self.maxHp
        self.sheet.hp = self.hp
        self.sheet.maxMana = self.maxMana
        self.sheet.mana = self.mana
        self.sheet.feats = self.feats
        self.sheet.maxFeats = self.maxFeats
    end

    if subiuAlgumNivel then
        print("\n" .. string.rep("=", 52))
        print(string.format("  ★ LEVEL UP! %s ALCANÇOU O NÍVEL %d! ★", tostring(self.nome):upper(), self.nivel))
        print(string.rep("=", 52))
        print(string.format("  HP: %d  |  Mana: %d  |  Feats: %d/%d", self.maxHp, self.maxMana, self.feats, self.maxFeats))
        if (self.pontosAtributo or 0) > 0 then
            print(string.format("  >>> VOCÊ TEM %d PONTO(S) DE ATRIBUTO! Pressione [C] no mapa <<<", self.pontosAtributo))
        end
        print(string.rep("=", 52) .. "\n")

        local subTexto = string.format("HP: %d | Mana: %d | Feats: %d/%d", self.maxHp, self.maxMana, self.feats, self.maxFeats)
        if (self.pontosAtributo or 0) > 0 then
            subTexto = subTexto .. string.format("\n[+] %d Ponto(s) para distribuir! Pressione [C]", self.pontosAtributo)
        end

        _G.AvisoLevelUp = {
            titulo = string.format("★ LEVEL UP! NÍVEL %d ALCANÇADO ★", self.nivel),
            subtitulo = subTexto,
            timer = 5.0
        }
    end
end

-- =========================================================================
-- DISTRIBUIÇÃO DE PONTOS DE ATRIBUTO
-- =========================================================================
function Entidade:alocarAtributo(atributo)
    if (self.pontosAtributo or 0) <= 0 then return false end
    if atributo == "podanza" or atributo == "hazanza" or atributo == "armanza" then
        self[atributo] = (self[atributo] or 0) + 1
        self.pontosAtributo = self.pontosAtributo - 1
        self:recalcularDerivados(false)
        return true
    end
    return false
end

-- =========================================================================
-- DANO E STATUS
-- =========================================================================
function Entidade:receberDano(dano)
    dano = math.max(0, dano or 0)
    self.hp = math.max(0, (self.hp or self.maxHp) - dano)
    if self.hp <= 0 then
        self.vivo = false
    end
    if self.sheet then
        self.sheet.hp = self.hp
    end
    return dano
end

-- =========================================================================
-- GESTÃO DE CARGA E PESO
-- =========================================================================
function Entidade:maxSlots() return 12 end

function Entidade:maxPeso() return (self.podanza * 8) + 10 end

function Entidade:calcularPeso()
    local total = 0
    for _, item in ipairs(self.inventario or {}) do
        total = total + (item.peso or 1) * (item.qtd or 1)
    end
    if self.arma and self.arma.peso then total = total + self.arma.peso end
    if self.armadura and self.armadura.peso then total = total + self.armadura.peso end
    return total
end

function Entidade:estaSobrecarregado()
    return self:calcularPeso() > self:maxPeso()
end

-- =========================================================================
-- ROLAGEM DE DADOS D6
-- =========================================================================
function Entidade:rolarDados(qtd)
    local dadosQtd = qtd or 1

    if self.desvantagens and self.desvantagens.medroso then
        dadosQtd = dadosQtd - 1
    end
    if self.vantagens and self.vantagens.lutador then
        dadosQtd = dadosQtd + 1
    end

    dadosQtd = math.max(0, math.min(3, dadosQtd))
    if dadosQtd == 0 then return 0, "(0)" end

    local soma = 0
    local resultados = {}

    for i = 1, dadosQtd do
        local v = math.random(1, 6)
        if i == 1 and self.desvantagens and self.desvantagens.amaldicoado then
            v = 1
        end
        soma = soma + v
        table.insert(resultados, tostring(v))
    end

    return soma, "(" .. table.concat(resultados, "+") .. ")"
end

-- =========================================================================
-- RESOLUÇÃO DE COMBATE FÍSICO
-- =========================================================================
function Entidade:atacar(alvo)
    local dadosAtk = 1 + (self.featsArmados or 0) + (self.buffFuria or 0)
    local bonusArma = (self.arma and (self.arma.bonus or self.arma.dano)) or 0
    local poderTotal = self.podanza + bonusArma

    if self:estaSobrecarregado() then poderTotal = math.max(0, poderTotal - 2) end
    if self.desvantagens and self.desvantagens.lento then poderTotal = math.max(0, poderTotal - 2) end

    if self.desvantagens and self.desvantagens.fragil and self.hp <= math.floor(self.maxHp / 2) then
        dadosAtk = math.max(1, dadosAtk - 1)
    end

   local rolAtk, strAtk = (self.rolarDados and self:rolarDados(dadosAtk)) or { math.random(1, 6), "(1d6)" }
local rolDef, strDef = (alvo.rolarDados and alvo:rolarDados(1)) or { math.random(1, 6), "(1d6)" }

    local defTotal = alvo.armanza or 1
    if alvo.armadura then
        defTotal = defTotal + (alvo.armadura.defesa or alvo.armadura.bonus or 0)
    end

    local danoBruto = math.max(0, (rolAtk + poderTotal) - (rolDef + defTotal))
    local danoFinal = danoBruto

    if alvo.vantagens and alvo.vantagens.resistencia then
        danoFinal = math.max(0, danoFinal - 2)
    end
    if (alvo.turnosArmadura or 0) > 0 then
        danoFinal = math.max(0, danoFinal - 3)
    end
    if (alvo.turnosPedra or 0) > 0 then
        danoFinal = math.max(0, danoFinal - 8)
    end
    if alvo.desvantagens and alvo.desvantagens.pele_mole then
        danoFinal = danoFinal + 2
    end

    alvo:receberDano(danoFinal)

    if self.vantagens and self.vantagens.ambi then
        alvo:receberDano(danoFinal)
    end

    self.featsArmados = 0
    self.buffFuria = 0

    return danoFinal, strAtk, poderTotal, strDef
end

-- =========================================================================
-- RESOLUÇÃO DE MAGIAS
-- =========================================================================
function Entidade:lancarMagia(idMagia, alvos)
    if not self.podeMagia and not (self.vantagens and self.vantagens.mago) then
        return false, "Classe não conjura magias!"
    end

    local info = Entidade.MAGIAS_POR_NIVEL[idMagia]
    if not info then return false, "Magia inexistente!" end

    if (self.nivel or 1) < info.nivel then
        return false, string.format("Nível insuficiente! Exige Nv. %d.", info.nivel)
    end

    if (self.mana or 0) < info.custo then
        return false, string.format("Mana insuficiente! Custo: %d MP.", info.custo)
    end

    self.mana = self.mana - info.custo
    local target = (type(alvos) == "table" and alvos[1]) or alvos
    local dado = math.random(1, 6)

    if info.tipo == "dano_unico" then
        local dmg = math.max(1, (dado + self.hazanza) - (target.armanza or 0))
        target:receberDano(dmg)
        return true, string.format("%s atingiu %s causando %d de dano místico!", info.nome, target.nome, dmg)
    elseif info.tipo == "cura" then
        local cura = 4 + (self.hazanza * 2)
        local antes = self.hp
        self.hp = math.min(self.maxHp, self.hp + cura)
        return true, string.format("%s restaurou %d de HP!", info.nome, self.hp - antes)
    elseif info.tipo == "dano_area" then
        local baseDado = (idMagia == "blizzardayn") and (math.random(1, 6) + math.random(1, 6)) or dado
        for _, mob in ipairs(alvos) do
            if mob.vivo then
                local dmg = math.max(2, baseDado + self.hazanza - math.floor((mob.armanza or 0) / 2))
                mob:receberDano(dmg)
            end
        end
        return true, string.format("%s explodiu causando dano em área!", info.nome)
    elseif info.tipo == "buff_arm" then
        self.turnosArmadura = (self.turnosArmadura or 0) + 5
        return true, "Escudayn Arcano ativado! Reduz 3 de dano sofrido por 5 turnos."
    elseif info.tipo == "dano_fogo" then
        local danoExtra = math.random(1, 6) + math.random(1, 6) + 2
        local dmg = math.max(3, (danoExtra + self.hazanza) - (target.armanza or 0))
        target:receberDano(dmg)
        return true, string.format("%s incinerou %s com %d de dano!", info.nome, target.nome, dmg)
    elseif info.tipo == "controle" then
        local dmg = math.max(1, dado + self.hazanza)
        target:receberDano(dmg)
        target.paralisado = true
        return true, string.format("%s congelou %s (-%d HP e paralisado)!", info.nome, target.nome, dmg)
    elseif info.tipo == "cadeia" then
        local dmgPrincipal = math.max(3, (dado + 4 + self.hazanza) - (target.armanza or 0))
        target:receberDano(dmgPrincipal)
        for _, mob in ipairs(alvos) do
            if mob ~= target and mob.vivo then
                local dmgSec = math.max(1, math.floor(dmgPrincipal * 0.5))
                mob:receberDano(dmgSec)
            end
        end
        return true, string.format("%s encadeou choque massivo pelo grupo!", info.nome)
    elseif info.tipo == "dreno" then
        local dmg = math.max(2, (dado + self.hazanza) - (target.armanza or 0))
        target:receberDano(dmg)
        local cura = math.max(1, math.floor(dmg / 2))
        self.hp = math.min(self.maxHp, self.hp + cura)
        return true, string.format("%s drenou %d de HP de %s!", info.nome, dmg, target.nome)
    elseif info.tipo == "debuff_area" then
        for _, mob in ipairs(alvos) do
            if mob.vivo then
                local dmg = math.max(1, dado + math.floor(self.hazanza / 2))
                mob:receberDano(dmg)
                mob.armanza = math.max(0, (mob.armanza or 1) - 1)
            end
        end
        return true, "Tentacolayn rasgou o grupo! Inimigos perderam -1 de Armanza!"
    elseif info.tipo == "buff_furia" then
        self.buffFuria = (self.buffFuria or 0) + 2
        return true, "Furiarcanayn ativado! +2d6 adicionados ao próximo ataque."
    elseif info.tipo == "buff_pedra" then
        self.turnosPedra = 5
        return true, "Carapaça Pedrayn erguida! -8 de dano sofrido por 5 rodadas."
    elseif info.tipo == "confusao" then
        target.confuso = true
        return true, string.format("%s desorientou %s!", info.nome, target.nome)
    elseif info.tipo == "dano_pesado" then
        local base = math.random(1, 6) + math.random(1, 6) + math.random(1, 6) + (self.hazanza * 2)
        for _, mob in ipairs(alvos) do
            if mob.vivo then
                local dmg = math.max(5, base - (mob.armanza or 0))
                mob:receberDano(dmg)
            end
        end
        return true, "Meteorayn esmagou o grupo de alvos!"
    elseif info.tipo == "vortice" then
        local totalDreno = 0
        for _, mob in ipairs(alvos) do
            if mob.vivo then
                local dmg = math.max(3, dado + self.hazanza)
                mob:receberDano(dmg)
                totalDreno = totalDreno + 3
            end
        end
        self.mana = math.min(self.maxMana, self.mana + totalDreno)
        return true, string.format("Buraconegrayn restaurou +%d de Mana!", totalDreno)
    elseif info.tipo == "suprema" then
        local danoPuro = math.random(1, 6) + math.random(1, 6) + math.random(1, 6) + math.random(1, 6) + (self.hazanza * 3)
        for _, mob in ipairs(alvos) do
            if mob.vivo then
                mob:receberDano(danoPuro)
            end
        end
        return true, string.format("Apocalipsayn causou %d de dano absoluto no grupo!", danoPuro)
    end

    return true, "Magia conjurada!"
end

return Entidade