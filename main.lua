-- =========================================================================
-- MAIN.LUA — Hardened Main Orchestrator (The Bosana Tales 24x24)
-- =========================================================================
local Sprites    = require("sprites")
local Efeitos    = require("efeitos")
local Entidade   = require("entidade")
local Andares    = require("andares")
local Menu       = require("menu")
local Save       = require("save")
local Bestiario  = require("bestiario")
local Itens      = require("itens")
local Inventario = require("inventario")
local Loja       = require("loja")
local Camera     = require("camera")
local AnimatedSprite = require("animated_sprite")
local heroSheets = {}

local HERO_SHEET_PATHS = {
    guerreiro_1 = "sprites/Knight/Knight.lua",
    guerreiro_2 = "sprites/Knight/Knight.lua",
    ladino_1    = "sprites/especialista/Especialista_Caucasiana/Especialista_Caucasiana.lua",
    ladino_2    = "sprites/especialista/Especialista_Negra/Especialista_Negra.lua",
    mago_1      = "sprites/sprites_mago/Mago/Mago_Caucasiana/Mago_Caucasiana.lua",
    mago_2      = "sprites/sprites_mago/Mago/Mago_Negra/Mago_Negra.lua",
}

local function carregarHeroSheets()
    heroSheets = {}
    local cache = {}
    for id, caminho in pairs(HERO_SHEET_PATHS) do
        if love.filesystem.getInfo(caminho) then
            if not cache[caminho] then
                cache[caminho] = AnimatedSprite.load(caminho)
            end
            heroSheets[id] = cache[caminho]
        end
    end
end

local function anexarSpriteAnimado(h)
    if not h then return end
    h.visX = h.x
    h.visY = h.y
    h.fromX = h.x
    h.fromY = h.y
    h.moving = false
    h.moveTimer = 0
    h.moveDuration = 0.14

    local sheet = heroSheets[h.sprite]
    if not sheet then
        if h.classeId == "especialista" then
            sheet = heroSheets.ladino_1
        elseif h.classeId == "mago" then
            sheet = heroSheets.mago_1
        else
            sheet = heroSheets.guerreiro_1
        end
    end

    if sheet then
        h.animSprite = sheet:new("Idle")
        h.animSprite:setDirection("S")
    else
        h.animSprite = nil
    end
end

local Batalha    = require("batalha")
local HUD        = require("hud")
local Dialogos   = require("dialogos")
local DadosIntro = (pcall(require, "dados.intro") and require("dados.intro")) or nil
local Ajuda      = require("ajuda")
local UI         = require("ui_wizardry")
local Pericias   = require("pericias")
local Som        = require("som")

local estadoJogo       = "menu"
local sprites          = {}
local andares          = {}
local andarAtual       = 0 -- Começa na Vila de Peasantbulil!
local heroi            = nil
local logCombate       = {}
local inventarioAberto = false
local itemArrastando   = nil
local introFonte       = nil
local introTituloFonte = nil
local introBgImg       = nil
local introTimer       = 0
local introBrasas      = {}

local function adicionarLog(msg)
    if not msg then return end
    table.insert(logCombate, msg)
    while #logCombate > 6 do table.remove(logCombate, 1) end
end

local function droparItemNoChao(andarObj, gx, gy, itemObj)
    if not andarObj or not itemObj then return end
    andarObj.itensChao = andarObj.itensChao or {}
    table.insert(andarObj.itensChao, {
        x = gx, y = gy, item = itemObj
    })
end

local function pegarItensNoChao(andarObj, gx, gy)
    if not andarObj or not andarObj.itensChao or #andarObj.itensChao == 0 then return end
    for i = #andarObj.itensChao, 1, -1 do
        local drop = andarObj.itensChao[i]
        if drop.x == gx and drop.y == gy then
            local ok, msg = Inventario.adicionar(heroi, drop.item, drop.item.qtd or 1)
            if ok then
                table.remove(andarObj.itensChao, i)
                adicionarLog("Picked up from ground: " .. (drop.item.nome or "Item"))
                Efeitos.texto(gx, gy, "+" .. (drop.item.nome or "Item"), { 0.45, 1.0, 0.55 })
            else
                adicionarLog(msg or "Backpack full!")
            end
        end
    end
end

local fichaAberta      = false
local fichaAba         = "stats" -- "stats" | "abilities"
local mensagemAcao     = nil
local timerMensagem    = 0

_G.AvisoLevelUp = nil

local BIOMAS_SPRITES = {
    vila     = { chao = "chao_vila",     estrada = "estrada_vila", parede = "parede_vila" },
    floresta = { chao = "chao_pedra",    estrada = "pedra",        parede = "parede_pedra" },
    lodo     = { chao = "chao_lodo",     estrada = "estrada_lodo", parede = "parede_lodo" },
    lava     = { chao = "chao_lava",     estrada = "chao_lava",    parede = "parede_lava" },
    cripta   = { chao = "chao_cripta",   estrada = "chao_cripta",  parede = "parede_cripta" },
    hightech = { chao = "chao_hightech", estrada = "chao_hightech",parede = "parede_hightech" },
    abismo   = { chao = "chao_abismo",   estrada = "chao_abismo",  parede = "parede_abismo" },
}

local function dialogoAtivo() return Dialogos.ativo() end
local function lojaAtiva() return Loja.estaAtiva() end
local function ajudaAtiva() return Ajuda.estaAtivo() end
local function obterAndar() return andares[andarAtual] end

local function mostrarAviso(msg, dur)
    mensagemAcao = msg
    timerMensagem = dur or 2.8
end

-- =========================================================================
-- INÍCIO DE COMBATE
-- =========================================================================
local function iniciarCombate(inimigoPrincipal)
    estadoJogo = "batalha"
    local andar = obterAndar()
    local tropa = {}
    local sufixos = { "A", "B", "C", "D" }

    if inimigoPrincipal.ehBoss then
        local chefe = Bestiario.criar(inimigoPrincipal.id or "boss_slime", inimigoPrincipal.x, inimigoPrincipal.y, 0)
        chefe.ehBoss = true
        chefe.ehBossFinal = inimigoPrincipal.ehBossFinal
        table.insert(tropa, chefe)
    else
        local pool = (andar and andar.mobsPool and #andar.mobsPool > 0) and andar.mobsPool or { inimigoPrincipal.id or "slime" }
        local qtd = math.random(2, 3)
        for i = 1, qtd do
            local idMob = (i == 1 and inimigoPrincipal.id) or pool[math.random(#pool)]
            local inst = Bestiario.criar(idMob, inimigoPrincipal.x, inimigoPrincipal.y, 0)
            inst.nome = inst.nome .. " " .. sufixos[i]
            table.insert(tropa, inst)
        end
    end

    Batalha.iniciar(heroi, tropa, {
        andarAtual = andarAtual,
        onDarItem = function(itemObj)
            droparItemNoChao(andar, heroi.x, heroi.y, itemObj)
        end,
        onVitoria = function()
            inimigoPrincipal.vivo = false
            local bossFinal = inimigoPrincipal.ehBossFinal or (andarAtual == Andares.TOTAL_ANDARES and inimigoPrincipal.ehBoss)
            estadoJogo = bossFinal and "vitoria" or "jogo"

            local totalXp, totalOuro = 0, 0
            for _, ini in ipairs(tropa) do
                totalXp = totalXp + (ini.xpRecompensa or 25)
                local faixa = ini.ouroDrop or { 6, 14 }
                totalOuro = totalOuro + math.random(faixa[1], faixa[2])

                if ini.loot and (ini.ehBoss or math.random(100) <= (ini.loot.chance or 40)) then
                    local itemObj = Itens.obter(ini.loot.item)
                    if itemObj then
                        local pegou = Inventario.adicionar(heroi, itemObj, 1)
                        if pegou then
                            adicionarLog("Loot obtained: " .. itemObj.nome)
                        else
                            droparItemNoChao(andar, heroi.x, heroi.y, itemObj)
                            adicionarLog("Backpack full — " .. itemObj.nome .. " dropped on the ground!")
                        end
                    end
                end
            end

            heroi.ouro = (heroi.ouro or 0) + totalOuro
            local subiuNivel, linhasNivel = heroi:ganharXP(totalXp)
            if subiuNivel and linhasNivel then
                for _, linha in ipairs(linhasNivel) do
                    adicionarLog(linha)
                end
            end

            Som.tocar("vitoria")
            local resumo = string.format("Victory! +%d XP and +%d Gold!", totalXp, totalOuro)
            adicionarLog(resumo)
            mostrarAviso(resumo, 3.5)
            Efeitos.texto(heroi.x, heroi.y, string.format("+%d XP +%dG", totalXp, totalOuro), { 1, 0.85, 0.25 })
        end,

        onDerrota = function()
            Som.tocar("derrota")
            estadoJogo = "gameover"
            adicionarLog("YOU FELL! Press [F9] to Load or [M] for the Menu.")
        end,

        onFuga = function()
            estadoJogo = "jogo"
            adicionarLog("You retreated and escaped from combat!")
        end
    })
end

-- =========================================================================
-- INICIALIZAÇÃO DA AVENTURA (COMEÇA NA VILA DE PEASANTBULIL — ANDAR 0)
-- =========================================================================
local function iniciarAventura(ficha)
    local Classes = require("dados.classes")
    local classeId = ficha.classeId or "guerreiro"
    local cfgClasse = Classes[classeId] or Classes.guerreiro
    ficha = ficha or {}
    local carregado = ficha.versao ~= nil
    local vant = {}
    for k, v in pairs(ficha.vantagens or {}) do vant[k] = v end
    for k, v in pairs(cfgClasse.vantagensIniciais or {}) do vant[k] = v end
    local peri = {}
    for k, v in pairs(ficha.pericias or {}) do peri[k] = v end
    for k, v in pairs(cfgClasse.periciasIniciais or {}) do peri[k] = v end
    local habs = {}
    for k, v in pairs(ficha.habilidades or {}) do habs[k] = v end
    local bonusPeri = { cura = 0, combate = 0, magia = 0, lore = 0 }
    for k, v in pairs(ficha.bonusPericia or {}) do bonusPeri[k] = v end
    local podIni = ficha.podanza or 3
    local hazIni = ficha.hazanza or 2
    local armIni = ficha.armanza or 3
    local featsBonusIni = ficha.featsBonusNivel or 0
    if not carregado and not ficha.aplicouNivel1 then
        local okProg, Progressao = pcall(require, "dados.progressao")
        local tabProg = okProg and Progressao and Progressao[classeId]
        local g1 = tabProg and tabProg[1]
        if g1 then
            podIni = podIni + (g1.pod or 0)
            hazIni = hazIni + (g1.han or g1.haz or 0)
            armIni = armIni + (g1.arm or 0)
            featsBonusIni = featsBonusIni + (g1.feats or 0)
            if g1.habilidade and g1.habilidade.id then
                habs[g1.habilidade.id] = g1.habilidade
            end
            for pk, pv in pairs(g1.pericias or {}) do
                if pv and pv > 0 then bonusPeri[pk] = (bonusPeri[pk] or 0) + pv end
            end
        end
    end
    if ficha.mundo and ficha.mundo[0] then
        -- Restaura o mundo salvo (mapas, baús, inimigos e itens no chão)
        andares = ficha.mundo
        for _, a in pairs(andares) do
            for _, e in ipairs(a.inimigos or {}) do setmetatable(e, Entidade) end
        end
        if Andares.sincronizarNpcs then Andares.sincronizarNpcs(andares) end
        Andares.cache = andares
    else
        andares = Andares.criar()
    end
    andarAtual = (ficha.andarAtual ~= nil) and ficha.andarAtual or 0

    inventarioAberto, fichaAberta, itemArrastando = false, false, nil
    mensagemAcao, timerMensagem, introTimer = nil, 0, 0
    _G.AvisoLevelUp = nil

    Dialogos.fechar()
    Loja.fechar()
    Ajuda.fechar()
    Efeitos.limpar()
    logCombate = {}

    local dadosAndar = obterAndar() or andares[0]
    local spawnX = ficha.x or dadosAndar.spawnX or 6
    local spawnY = ficha.y or dadosAndar.spawnY or 6
    -- Saves antigos (sem mundo salvo) podem apontar para dentro de uma parede
    local tileSalvo = dadosAndar.mapa[spawnY] and dadosAndar.mapa[spawnY][spawnX]
    if not tileSalvo or tileSalvo == 3 or tileSalvo == 5 then
        spawnX, spawnY = dadosAndar.spawnX, dadosAndar.spawnY
    end

    -- Compatibilidade de nomes antigos de sprites caso carregue um save antigo
    local aliasSprites = {
        guerreiro_caucasiano = "guerreiro_1", guerreiro_negro = "guerreiro_2",
        ladino_caucasiano    = "ladino_1",    ladino_negro    = "ladino_2",
        mago_caucasiano      = "mago_1",      mago_preto      = "mago_2",
    }
    local spriteEscolhido = aliasSprites[ficha.sprite] or ficha.sprite or "guerreiro_1"
    heroi = Entidade:new({
        nome               = ficha.nome or "Hero of the Forge",
        sprite             = spriteEscolhido,
        classeId           = classeId,
        classe             = cfgClasse.nome,
        podeMagia          = cfgClasse.podeMagia or (vant.mago == true),
        x                  = spawnX,
        y                  = spawnY,
        vivo               = true,
        nivel              = ficha.nivel or 1,
        hp                 = ficha.hp,
        maxHp              = ficha.maxHp,
        mana               = ficha.mana,
        maxMana            = ficha.maxMana,
        feats              = ficha.feats,
        maxFeats           = ficha.maxFeats,
        podanza            = podIni,
        hazanza            = hazIni,
        armanza            = armIni,
        pontosAtributo     = ficha.pontosAtributo or 0,
        hpRoladoNivel      = ficha.hpRoladoNivel or 0,
        featsBonusNivel    = featsBonusIni,
        xp                 = ficha.xp or 0,
        xpProximo          = ficha.xpProximo or 250,
        ouro               = ficha.ouro or 80,
        arma               = ficha.arma or Itens.criar(cfgClasse.armaInicial),
        armadura           = ficha.armadura or Itens.criar(cfgClasse.armaduraInicial),
        anel               = ficha.anel or nil,
        inventario         = ficha.inventario or {},
        vantagens          = vant,
        dadosExtras        = ficha.dadosExtras or 0,
        desvantagens       = ficha.desvantagens or {},
        habilidades        = habs,
        buffPodanza        = ficha.buffPodanza or 0,
        buffHazanza        = ficha.buffHazanza or 0,
        turnosHazanza      = ficha.turnosHazanza or 0,
        buffFuria          = ficha.buffFuria or 0,
        turnosFuria        = ficha.turnosFuria or 0,
        turnosPedra        = ficha.turnosPedra or 0,
        turnosPodanza      = ficha.turnosPodanza or 0,
        turnosArmadura     = ficha.turnosArmadura or 0,
        absorcaoArmadura   = ficha.absorcaoArmadura or 0,
        buffRegen          = ficha.buffRegen or 0,
        turnosRegen        = ficha.turnosRegen or 0,
        buffArmanza        = ficha.buffArmanza or 0,
        turnosArmanza      = ficha.turnosArmanza or 0,
        turnosVeneno       = ficha.turnosVeneno or 0,
        danoVeneno         = ficha.danoVeneno or 0,
        turnosSangramento  = ficha.turnosSangramento or 0,
        danoSangramento    = ficha.danoSangramento or 0,
        turnosImuneStatus  = ficha.turnosImuneStatus or 0,
        manaShieldAtivo    = ficha.manaShieldAtivo or false,
        turnosFuriaInc     = ficha.turnosFuriaInc or 0,
        turnosLaminaVeneno = ficha.turnosLaminaVeneno or 0,
        buffVenenoArma     = ficha.buffVenenoArma or 0,
        turnosVenenoArma   = ficha.turnosVenenoArma or 0,
        buffDefesaDado     = ficha.buffDefesaDado or 0,
        turnosDefesaDado   = ficha.turnosDefesaDado or 0,
        buffManaRegen      = ficha.buffManaRegen or 0,
        turnosManaRegen    = ficha.turnosManaRegen or 0,
        turnosLuck         = ficha.turnosLuck or 0,
        buffEspinhos       = ficha.buffEspinhos or 0,
        turnosEspinhos     = ficha.turnosEspinhos or 0,
        buffRouboVida      = ficha.buffRouboVida or 0,
        turnosRouboVida    = ficha.turnosRouboVida or 0,
        pericias           = peri,
        bonusPericia       = bonusPeri,
        ultimoUsoCura      = ficha.ultimoUsoCura or 0,
        flags              = ficha.flags or {},
    })

    if carregado then
        if ficha.hpBase      ~= nil then heroi.hpBase      = ficha.hpBase      end
        if ficha.manaBase    ~= nil then heroi.manaBase    = ficha.manaBase    end
        if ficha.featsBase   ~= nil then heroi.featsBase   = ficha.featsBase   end
        if ficha.podanzaBase ~= nil then heroi.podanzaBase = ficha.podanzaBase end
        if ficha.hazanzaBase ~= nil then heroi.hazanzaBase = ficha.hazanzaBase end
        if ficha.armanzaBase ~= nil then heroi.armanzaBase = ficha.armanzaBase end
    end

    if not carregado and #heroi.inventario == 0 then
        Inventario.adicionar(heroi, Itens.criar("pocao_cura_leve"), 3)
    end

    if heroi and not heroi.animSprite then anexarSpriteAnimado(heroi) end
    if heroi then heroi.visX, heroi.visY, heroi.moving = heroi.x, heroi.y, false end
    Camera.centralizarAgora(heroi.x, heroi.y)
    if ficha.pularIntro or (heroi.flags and heroi.flags.viuIntro) or andarAtual ~= 0 then
        estadoJogo = "jogo"
    else
        heroi.flags.viuIntro = true
        estadoJogo = "intro"
        local w, h = love.graphics.getDimensions()
        introBrasas = {}
        for i = 1, 60 do
            introBrasas[i] = {
                x = math.random(0, w), y = math.random(0, h),
                vx = math.random(-8, 8), vy = -math.random(18, 55),
                tam = math.random(2, 4), fase = math.random() * 6.28,
            }
        end
    end

    if andarAtual == 0 then
        adicionarLog("Welcome to the Village of Peasantbulil! Talk to the Old Man near the fountain [E].")
    else
        adicionarLog("You are in: " .. dadosAndar.nome)
    end
end

local function carregarAventura()
    local dados, err = Save.carregar()
    if dados then
        dados.pularIntro = true
        iniciarAventura(dados)
        adicionarLog("Game loaded successfully!")
        Efeitos.texto(heroi.x, heroi.y, "LOADED!", { 0.3, 1, 0.5 })
    else
        adicionarLog(err or "No save file found.")
    end
end

-- =========================================================================
-- EXPLORAÇÃO, INTERAÇÕES & MOVIMENTO
-- =========================================================================
local function livreParaInimigo(andar, x, y, quem)
    local t = andar.mapa[y] and andar.mapa[y][x]
    if not t or t == 3 or t == 4 or t == 5 or t == 6 then return false end
    for _, lista in ipairs({ andar.baus or {}, andar.npcs or {} }) do
        for _, o in ipairs(lista) do
            if o.x == x and o.y == y then return false end
        end
    end
    for _, o in ipairs(andar.inimigos or {}) do
        if o ~= quem and o.vivo and o.x == x and o.y == y then return false end
    end
    return true
end

local function atualizarInimigosMapa()
    if not heroi or not heroi.vivo or dialogoAtivo() or lojaAtiva() or ajudaAtiva() or fichaAberta then return end

    if heroi:tickTurno() then
        adicionarLog("Regeneration: +1 HP recovered!")
        Efeitos.texto(heroi.x, heroi.y, "+1 HP", { 0.3, 1, 0.45 })
    end

    local andar = obterAndar()
    if not andar or andar.ehVila then return end

    for _, e in ipairs(andar.inimigos or {}) do
        if e.vivo then
            local dx = heroi.x - e.x
            local dy = heroi.y - e.y
            local dist = math.abs(dx) + math.abs(dy)
            if dist == 1 then
                iniciarCombate(e)
                return
            elseif dist <= 6 then
                local sx = (dx > 0 and 1) or (dx < 0 and -1) or 0
                local sy = (dy > 0 and 1) or (dy < 0 and -1) or 0
                if sx ~= 0 and livreParaInimigo(andar, e.x + sx, e.y, e) then
                    e.x = e.x + sx
                elseif sy ~= 0 and livreParaInimigo(andar, e.x, e.y + sy, e) then
                    e.y = e.y + sy
                end
            end
        end
    end
end

local function abrirBau(c)
    if c.aberto then
        mostrarAviso("The chest is already empty.", 1.8)
        return
    end
    if c.trancado then
        if not Pericias.tem(heroi, "arrombamento") then
            mostrarAviso("Locked chest! Requires the Lockpicking skill.", 2.6)
            adicionarLog("This chest is locked (requires Lockpicking skill).")
            return
        end
        local cdBau = (c.teste and c.teste.cd) or 9
        local bonusArromb = (heroi.bonusPericia and heroi.bonusPericia.arrombamento) or 0
        if heroi:getHazanza() + bonusArromb + math.random(1, 6) + math.random(1, 6) >= cdBau then
            c.trancado = false
            adicionarLog("You unlocked the chest using Lockpicking!")
            Efeitos.texto(c.x, c.y, "UNLOCKED!", { 0.45, 0.92, 1.0 })
        else
            mostrarAviso("The lock resists... try again [E].", 2.2)
            adicionarLog("Lockpicking failed. Each attempt takes a turn.")
            atualizarInimigosMapa()
            return
        end
    end
    local item = c.item
    if not item then c.aberto = true; return end
    local pegou, motivo = Inventario.adicionar(heroi, item, item.qtd or 1)
    if pegou then
        c.aberto = true
        Som.tocar("bau")
        adicionarLog("You found in the chest: " .. item.nome)
        mostrarAviso("Found: " .. item.nome, 2.5)
        Efeitos.texto(c.x, c.y, item.nome, { 1, 0.9, 0.3 })
        atualizarInimigosMapa()
    else
        adicionarLog(motivo or "Backpack full!")
    end
end

local function tentarInteracao()
    if not heroi or not heroi.vivo or dialogoAtivo() or lojaAtiva() or ajudaAtiva() or fichaAberta then return end
    local andar = obterAndar()
    if not andar then return end

    -- 0. Itens no chão sob os pés ou adjacentes
    if andar.itensChao and #andar.itensChao > 0 then
        for _, drop in ipairs(andar.itensChao) do
            if math.abs(heroi.x - drop.x) + math.abs(heroi.y - drop.y) <= 1 then
                pegarItensNoChao(andar, drop.x, drop.y)
                return
            end
        end
    end

    -- 1. NPCs adjacentes (Lojas ou Diálogos)
    for _, n in ipairs(andar.npcs or {}) do
        if math.abs(heroi.x - n.x) + math.abs(heroi.y - n.y) <= 1 then
            if n.ehLoja then
                Loja.abrir(n, heroi)
            else
                Dialogos.abrir(n, heroi, adicionarLog)
            end
            return
        end
    end

    -- 2. Fonte da Vila (tile 5)
    if andar.fonteX and math.abs(heroi.x - andar.fonteX) + math.abs(heroi.y - andar.fonteY) <= 1 then
        Dialogos.abrir({ nome = "Peasantbulil Fountain" }, heroi, adicionarLog, "fonte_vila")
        return
    end

    -- 3. Baús adjacentes
    for _, c in ipairs(andar.baus or {}) do
        if math.abs(heroi.x - c.x) + math.abs(heroi.y - c.y) <= 1 then
            abrirBau(c)
            return
        end
    end
end

local function mudarAndar(novoNum, spawnCustomX, spawnCustomY)
    if not andares[novoNum] then return end
    andarAtual = novoNum
    local novoAndar = obterAndar()
    heroi.x = spawnCustomX or novoAndar.spawnX or 2
    heroi.y = spawnCustomY or novoAndar.spawnY or 2
    heroi.feats = heroi.maxFeats
    Efeitos.limpar()
    if heroi and not heroi.animSprite then anexarSpriteAnimado(heroi) end
    if heroi then heroi.visX, heroi.visY, heroi.moving = heroi.x, heroi.y, false end
    Camera.centralizarAgora(heroi.x, heroi.y)
    Save.salvar(heroi, andarAtual, andares)
    adicionarLog("Entered: " .. novoAndar.nome)
    mostrarAviso(novoAndar.nome, 2.6)
end

local function acaoJogador(nx, ny)
    if not heroi or not heroi.vivo or dialogoAtivo() or lojaAtiva() or ajudaAtiva() or fichaAberta then return end
    local andar = obterAndar()
    if not andar or not andar.mapa then return end

    -- Esbarrar em NPC abre conversa ou loja automaticamente!
    for _, n in ipairs(andar.npcs or {}) do
        if n.x == nx and n.y == ny then
            if n.ehLoja then Loja.abrir(n, heroi) else Dialogos.abrir(n, heroi, adicionarLog) end
            return
        end
    end

    -- Esbarrar na Fonte da Vila abre diálogo da fonte
    if andar.fonteX and nx == andar.fonteX and ny == andar.fonteY then
        Dialogos.abrir({ nome = "Peasantbulil Fountain" }, heroi, adicionarLog, "fonte_vila")
        return
    end

    -- Esbarrar em inimigo inicia combate
    for _, e in ipairs(andar.inimigos or {}) do
        if e.vivo and e.x == nx and e.y == ny then
            iniciarCombate(e)
            return
        end
    end

    -- Esbarrar em baú abre baú
    for _, c in ipairs(andar.baus or {}) do
        if c.x == nx and c.y == ny then
            abrirBau(c)
            return
        end
    end

    local tile = andar.mapa[ny] and andar.mapa[ny][nx]
    if not tile or tile == 3 or tile == 5 then return end

    -- Portal / Escada de descida (Vila -> Andar 1, ou Andar N -> N+1)
    if tile == 4 and andares[andarAtual + 1] then
        Som.tocar("escada")
        mudarAndar(andarAtual + 1)
        return
    end

    -- Escada de volta à Vila (no Andar 1)
    if tile == 6 and andarAtual == 1 then
        mudarAndar(0, 13, 10)
        return
    end

    local dgx, dgy = nx - heroi.x, ny - heroi.y
    heroi.fromX, heroi.fromY = heroi.x, heroi.y
    heroi.x, heroi.y = nx, ny
    heroi.moving = true
    heroi.moveTimer = 0
    heroi.moveDuration = 0.14
    if heroi.animSprite then
        heroi.animSprite:faceGridIso(dgx, dgy)
        heroi.animSprite:play("Walk", false, { speed = 1.25 })
    end
    pegarItensNoChao(andar, heroi.x, heroi.y)
    atualizarInimigosMapa()
end

-- =========================================================================
-- CALLBACKS LÖVE2D
-- =========================================================================
local function atualizarMusicaEstado()
    if estadoJogo == "intro" then
        Som.tocarMusica("intro")
    elseif estadoJogo == "jogo" or estadoJogo == "batalha" then
        local andar = obterAndar()
        local tema = andar and andar.tema or "vila"
        Som.tocarMusica(tema)
    elseif estadoJogo == "vitoria" then
        Som.tocarMusica("vila")
    else
        Som.pararMusica()
    end
end

function love.load()
    math.randomseed(os.time())
    love.graphics.setDefaultFilter("nearest", "nearest")
    if love.filesystem.getInfo("assets/fonte.ttf") then
        local f = love.graphics.newFont("assets/fonte.ttf", 15)
        f:setFilter("nearest", "nearest")
        love.graphics.setFont(f)
    else
        love.graphics.setNewFont(15)
    end
    Som.carregar()
    sprites = Sprites.carregar()
    carregarHeroSheets()
    if Menu.setAnimSheets then
        Menu.setAnimSheets(heroSheets)
    end
    if love.filesystem.getInfo("icon.png") then
        love.window.setIcon(love.image.newImageData("icon.png"))
    end
    Menu.abrir()
end

function love.update(dt)
    atualizarMusicaEstado()
    Som.update(dt)
    if estadoJogo == "menu" then
        if Menu.update then Menu.update(dt) end
        return
    end
    if estadoJogo == "intro" then
        introTimer = introTimer + dt
        local w, h = love.graphics.getDimensions()
        for _, b in ipairs(introBrasas) do
            b.y = b.y + b.vy * dt
            b.x = b.x + (b.vx + math.sin(introTimer * 2 + b.fase) * 10) * dt
            if b.y < -10 then
                b.y = h + 10
                b.x = math.random(0, w)
            end
        end
        return
    end
    if _G.AvisoLevelUp and _G.AvisoLevelUp.timer > 0 then
        _G.AvisoLevelUp.timer = _G.AvisoLevelUp.timer - dt
        if _G.AvisoLevelUp.timer <= 0 then _G.AvisoLevelUp = nil end
    end

    if estadoJogo == "batalha" then
        Batalha.update(dt)
        Efeitos.update(dt)
        return
    end

    if estadoJogo == "jogo" and heroi then
        if heroi.moving then
            heroi.moveTimer = (heroi.moveTimer or 0) + dt
            local dur = heroi.moveDuration or 0.14
            local t = math.min(1, heroi.moveTimer / dur)
            local ease = t * t * (3 - 2 * t)
            heroi.visX = (heroi.fromX or heroi.x) + (heroi.x - (heroi.fromX or heroi.x)) * ease
            heroi.visY = (heroi.fromY or heroi.y) + (heroi.y - (heroi.fromY or heroi.y)) * ease
            if t >= 1 then
                heroi.visX, heroi.visY = heroi.x, heroi.y
                heroi.moving = false
            end
        elseif heroi.vivo and not dialogoAtivo() and not lojaAtiva() and not ajudaAtiva() and not fichaAberta then
            local k = love.keyboard.isDown
            if k("w", "up") then acaoJogador(heroi.x, heroi.y - 1)
            elseif k("s", "down") then acaoJogador(heroi.x, heroi.y + 1)
            elseif k("a", "left") then acaoJogador(heroi.x - 1, heroi.y)
            elseif k("d", "right") then acaoJogador(heroi.x + 1, heroi.y)
            elseif heroi.animSprite then
                heroi.animSprite:play("Idle", false, { speed = 1.0 })
            end
        elseif heroi.animSprite then
            heroi.animSprite:play("Idle", false, { speed = 1.0 })
        end
        if heroi.animSprite then
            heroi.animSprite:update(dt)
        end
        Camera.seguir(heroi.visX or heroi.x, heroi.visY or heroi.y, dt)
    end
    Loja.update(dt)
    if timerMensagem > 0 then
        timerMensagem = timerMensagem - dt
        if timerMensagem <= 0 then mensagemAcao = nil end
    end
    Efeitos.update(dt)
end

function love.keypressed(key)
    if key == "f8" then
        local ligada = Som.alternarMusica()
        if estadoJogo == "jogo" then
            mostrarAviso(ligada and "Music: ON [F8]" or "Music: OFF [F8]", 1.8)
        end
        return
    end
    if estadoJogo == "intro" then
        if key == "return" or key == "kpenter" or key == "space" or key == "escape" then
            estadoJogo = "jogo"
        end
        return
    end
    if key == "f1" or key == "h" then
        Ajuda.toggle(); return
    end
    if ajudaAtiva() then Ajuda.keypressed(key); return end
    if lojaAtiva() then Loja.keypressed(key, adicionarLog); return end

    if fichaAberta and estadoJogo == "jogo" and heroi then
        if key == "1" and heroi:alocarAtributo("podanza") then adicionarLog("+1 to Podanza!")
        elseif key == "2" and heroi:alocarAtributo("hazanza") then adicionarLog("+1 to Hazanza!")
        elseif key == "3" and heroi:alocarAtributo("armanza") then adicionarLog("+1 to Armanza!")
        elseif key == "tab" then fichaAba = (fichaAba == "stats") and "abilities" or "stats"
        elseif key == "c" or key == "escape" then fichaAberta = false end
        return
    end

    if dialogoAtivo() then Dialogos.keypressed(key); return end

    local keySlot = { ["1"]=1,["2"]=2,["3"]=3,["4"]=4,["5"]=5,["6"]=6,["7"]=7,["8"]=8,["9"]=9,["0"]=10,["-"]=11,["="]=12 }
    if keySlot[key] and estadoJogo == "jogo" and heroi and heroi.vivo then
        local usou, msg = Inventario.usarSlot(heroi, keySlot[key])
        if msg then adicionarLog(msg) end
        if usou then Som.tocar("pocao"); Efeitos.texto(heroi.x, heroi.y, "+USED", { 0.35, 1, 0.45 }) end
        return
    end

    if key == "escape" then
        if estadoJogo == "menu" and Menu.keypressed(key) then return end
        if estadoJogo == "jogo" and inventarioAberto then inventarioAberto = false; return end
        if estadoJogo == "batalha" then Batalha.keypressed(key, heroi); return end
        if estadoJogo == "jogo" or estadoJogo == "gameover" or estadoJogo == "vitoria" then
            estadoJogo = "menu"; Menu.abrir(); return
        end
        love.event.quit(); return
    end

    if estadoJogo == "menu" then
        if Menu.keypressed(key) then return end
        if key == "f9" and Save.existe() then carregarAventura() end
        return
    elseif estadoJogo == "vitoria" then
        if key == "return" or key == "m" then estadoJogo = "menu"; Menu.abrir() end
        return
    elseif estadoJogo == "gameover" then
        if key == "f9" and Save.existe() then carregarAventura()
        elseif key == "m" or key == "r" then estadoJogo = "menu"; Menu.abrir() end
        return
    elseif estadoJogo == "batalha" then
        Batalha.keypressed(key, heroi); return
    end

    if estadoJogo == "jogo" and heroi and heroi.vivo then
        if key == "c" then fichaAberta = not fichaAberta
        elseif key == "k" then
            local ok, msg, ganho = Pericias.usarCura(heroi)
            adicionarLog(msg)
            mostrarAviso(msg, 2.8)
            if ok and ganho and ganho > 0 then
                Efeitos.texto(heroi.x, heroi.y, "+" .. ganho .. " HP", { 0.35, 1.0, 0.55 })
            end
        elseif key == "space" or key == "e" or key == "return" then tentarInteracao()
        elseif key == "f5" then
            Save.salvar(heroi, andarAtual, andares)
            adicionarLog("Game saved successfully!")
            Efeitos.texto(heroi.x, heroi.y, "SAVED!", { 0.4, 0.9, 1 })
        elseif key == "f9" then carregarAventura()
        elseif key == "m" then estadoJogo = "menu"; Menu.abrir()
        elseif key == "i" then inventarioAberto = not inventarioAberto
        elseif key == "w" or key == "up"    then acaoJogador(heroi.x, heroi.y - 1)
        elseif key == "s" or key == "down"  then acaoJogador(heroi.x, heroi.y + 1)
        elseif key == "a" or key == "left"  then acaoJogador(heroi.x - 1, heroi.y)
        elseif key == "d" or key == "right" then acaoJogador(heroi.x + 1, heroi.y) end
    end
end

function love.mousepressed(mx, my, button)
    if button ~= 1 then return end
    local w, h = love.graphics.getDimensions()

    -- Botão [F1] Ajuda no topo direito
    if estadoJogo ~= "menu" and mx >= w - 120 and mx <= w - 15 and my >= 14 and my <= 44 then
        Ajuda.toggle(); return
    end
    if ajudaAtiva() then Ajuda.mousepressed(mx, my, button); return end
    if estadoJogo == "menu" then Menu.mousepressed(mx, my, button); return end
    if estadoJogo == "intro" then estadoJogo = "jogo"; return end
    if estadoJogo == "batalha" then Batalha.mousepressed(mx, my, button, heroi); return end
    if lojaAtiva() then Loja.mousepressed(mx, my, button, adicionarLog); return end
    if dialogoAtivo() then Dialogos.mousepressed(mx, my, button); return end

    if estadoJogo ~= "jogo" or not heroi then return end

    -- Botão [C] Ficha
    if not fichaAberta and mx >= 362 and mx <= 496 and my >= 140 and my <= 170 then
        fichaAberta = not fichaAberta; return
    end

    if fichaAberta then
        local pw, ph = 720, 480
        local px, py = math.floor((w - pw) * 0.5), math.floor((h - ph) * 0.5)

        -- Botão [Usar] da perícia Cura dentro da Ficha (3a linha: y = py + 282 + 2*36 + 2 = py + 356)
        if fichaAba == "stats" and Pericias.tem(heroi, "cura") then
            local cx, cy = px + pw - 104, py + 356
            if mx >= cx and mx <= cx + 78 and my >= cy and my <= cy + 26 then
                local ok, msg, ganho = Pericias.usarCura(heroi)
                adicionarLog(msg)
                mostrarAviso(msg, 2.8)
                if ok and ganho and ganho > 0 then
                    Efeitos.texto(heroi.x, heroi.y, "+" .. ganho .. " HP", { 0.35, 1.0, 0.55 })
                end
                return
            end
        end

        local equipBoxes = {
            { slot = "arma",     item = (heroi.arma and heroi.arma.id ~= "punhos") and heroi.arma or nil,         x = px + 24, y = py + 225, w = 220, h = 34 },
            { slot = "armadura", item = (heroi.armadura and heroi.armadura.id ~= "trapos") and heroi.armadura or nil, x = px + 24, y = py + 266, w = 220, h = 34 },
            { slot = "anel",     item = (heroi.anel and heroi.anel.id) and heroi.anel or nil,                     x = px + 24, y = py + 307, w = 220, h = 34 },
        }
        for _, eb in ipairs(equipBoxes) do
            if eb.item and mx >= eb.x and mx <= eb.x + eb.w and my >= eb.y and my <= eb.y + eb.h then
                itemArrastando = {
                    origem = "equip",
                    slotEquip = eb.slot,
                    item = eb.item,
                    startX = mx,
                    startY = my,
                    arrastou = false,
                    fichaRect = { x = px, y = py, w = pw, h = ph }
                }
                return
            end
        end

        if (heroi.pontosAtributo or 0) > 0 then
            local bx = px + pw - 74
            if mx >= bx and mx <= bx + 42 and my >= py + 106 and my <= py + 130 then heroi:alocarAtributo("podanza"); return
            elseif mx >= bx and mx <= bx + 42 and my >= py + 144 and my <= py + 168 then heroi:alocarAtributo("hazanza"); return
            elseif mx >= bx and mx <= bx + 42 and my >= py + 182 and my <= py + 206 then heroi:alocarAtributo("armanza"); return end
        end
        -- Botão alternar Stats / Abilities na Ficha
        if mx >= px + 266 and mx <= px + 440 and my >= py + ph - 42 and my <= py + ph - 12 then
            fichaAba = (fichaAba == "stats") and "abilities" or "stats"
            return
        end
        if mx >= px + pw - 122 and mx <= px + pw - 20 and my >= py + ph - 42 and my <= py + ph - 12 then
            fichaAberta = false
        end
        return
    end

    -- Mochila (clique para usar ou arrastar para fora do inventário)
    local toque = Inventario.obterSlotPorToque(mx, my, w, inventarioAberto)
    if toque == "toggle" then
        inventarioAberto = not inventarioAberto; return
    elseif type(toque) == "number" then
        local itSlot = Inventario.obterItem(heroi, toque)
        if itSlot then
            itemArrastando = { slot = toque, item = itSlot, startX = mx, startY = my, arrastou = false }
        end
        return
    end

    if Inventario.estaDentroPainel(mx, my, w, inventarioAberto) then return end

    -- Clique no mapa isométrico
    local gx, gy = Camera.screenToGrid(mx, my)
    local andarClique = obterAndar()
    if andarClique and andarClique.itensChao then
        for _, drop in ipairs(andarClique.itensChao) do
            if drop.x == gx and drop.y == gy and math.abs(gx - heroi.x) + math.abs(gy - heroi.y) <= 1 then
                pegarItensNoChao(andarClique, gx, gy)
                return
            end
        end
    end
    if math.abs(gx - heroi.x) + math.abs(gy - heroi.y) == 1 then
        acaoJogador(gx, gy)
    end
end

local function removerEquipadoHeroi(slotEquip)
    if not heroi then return nil end
    local retirado = nil
    if slotEquip == "arma" and heroi.arma and heroi.arma.id ~= "punhos" then
        retirado = heroi.arma
        heroi.arma = { id = "punhos", nome = "Bare Fists", tipo = "arma", bonus = 0, dano = 0 }
    elseif slotEquip == "armadura" and heroi.armadura and heroi.armadura.id ~= "trapos" then
        retirado = heroi.armadura
        heroi.armadura = { id = "trapos", nome = "Rags", tipo = "armadura", defesa = 0, bonus = 0 }
    elseif slotEquip == "anel" and heroi.anel and heroi.anel.id then
        retirado = heroi.anel
        heroi.anel = nil
    end
    if retirado and heroi.recalcularDerivados then
        heroi:recalcularDerivados(false)
    end
    return retirado
end

function love.mousereleased(mx, my, button)
    if button ~= 1 or not itemArrastando then return end
    local w = love.graphics.getWidth()
    local dx, dy = mx - itemArrastando.startX, my - itemArrastando.startY
    local dist = math.sqrt(dx * dx + dy * dy)

    if itemArrastando.origem == "equip" then
        local fr = itemArrastando.fichaRect
        local foraFicha = not fr or (mx < fr.x or mx > fr.x + fr.w or my < fr.y or my > fr.y + fr.h)
        if itemArrastando.arrastou and dist > 12 and foraFicha and estadoJogo == "jogo" and heroi then
            local retirado = removerEquipadoHeroi(itemArrastando.slotEquip)
            if retirado then
                local andar = obterAndar()
                droparItemNoChao(andar, heroi.x, heroi.y, retirado)
                adicionarLog("Dropped equipment on the ground: " .. (retirado.nome or "Item"))
                Efeitos.texto(heroi.x, heroi.y, retirado.nome or "Item", { 1.0, 0.85, 0.35 })
            end
        else
            local retirado = removerEquipadoHeroi(itemArrastando.slotEquip)
            if retirado then
                local ok, msg = Inventario.adicionar(heroi, retirado, 1)
                if ok then
                    adicionarLog("Unequipped: " .. (retirado.nome or "Item"))
                else
                    if itemArrastando.slotEquip == "arma" then heroi.arma = retirado
                    elseif itemArrastando.slotEquip == "armadura" then heroi.armadura = retirado
                    elseif itemArrastando.slotEquip == "anel" then heroi.anel = retirado end
                    if heroi.recalcularDerivados then heroi:recalcularDerivados(false) end
                    adicionarLog(msg or "Backpack full!")
                end
            end
        end
        itemArrastando = nil
        return
    end

    local foraPainel = not Inventario.estaDentroPainel(mx, my, w, inventarioAberto)
    if itemArrastando.arrastou and dist > 12 and foraPainel and estadoJogo == "jogo" and heroi then
        local ok, _, removido = Inventario.remover(heroi, itemArrastando.slot, 1)
        if ok and removido then
            local andar = obterAndar()
            local gx, gy = Camera.screenToGrid(mx, my)
            local mapa = andar and andar.mapa
            local t = mapa and mapa[gy] and mapa[gy][gx]
            if (t ~= 1 and t ~= 2)
                or math.abs(gx - heroi.x) + math.abs(gy - heroi.y) > 1 then
                gx, gy = heroi.x, heroi.y
            end
            droparItemNoChao(andar, gx, gy, removido)
            adicionarLog("Dropped on the ground: " .. (removido.nome or "Item"))
            Efeitos.texto(gx, gy, removido.nome or "Item", { 1.0, 0.85, 0.35 })
        end
    else
        local usou, msg = Inventario.usarSlot(heroi, itemArrastando.slot)
        if msg then adicionarLog(msg) end
        if usou then Efeitos.texto(heroi.x, heroi.y, "+USED", { 0.35, 1, 0.45 }) end
    end
    itemArrastando = nil
end

function love.mousemoved(mx, my)
    if itemArrastando then
        local dx, dy = mx - itemArrastando.startX, my - itemArrastando.startY
        if math.sqrt(dx * dx + dy * dy) > 10 then
            itemArrastando.arrastou = true
        end
    end
end


local function desenharTela()
    local w, h = love.graphics.getDimensions()

    if estadoJogo == "menu" then
        Menu.draw(iniciarAventura, sprites)
        return
    end

    if estadoJogo == "batalha" then
        Batalha.draw(w, h, heroi, sprites)
        UI.botao(w - 120, 14, 105, 30, "[F1] Help", UI.PALETA.btnCriar)
        return
    end

    if estadoJogo == "intro" then
        if not introFonte then
            introFonte = love.filesystem.getInfo("assets/fonte.ttf") and love.graphics.newFont("assets/fonte.ttf", 20) or love.graphics.newFont(20)
        end
        if not introTituloFonte then
            introTituloFonte = love.filesystem.getInfo("assets/fonte.ttf") and love.graphics.newFont("assets/fonte.ttf", 30) or love.graphics.newFont(30)
        end
        if not introBgImg and love.filesystem.getInfo("assets/benzac_peasantbulil.png") then
            introBgImg = love.graphics.newImage("assets/benzac_peasantbulil.png")
            if introBgImg then introBgImg:setFilter("nearest", "nearest") end
        end

        -- Fundo noturno sombrio com brasas flutuando
        love.graphics.clear(0.04, 0.03, 0.06, 1)

        if introBgImg then
            local bw, bh = introBgImg:getDimensions()
            local metadeW = w * 0.48
            local scale = math.max(metadeW / bw, h / bh)
            love.graphics.setColor(1, 0.92, 0.85, 0.28)
            love.graphics.draw(introBgImg, w - bw * scale, (h - bh * scale) * 0.5, 0, scale, scale)
        end

        -- Brasas / fagulhas subindo ao fundo
        for _, b in ipairs(introBrasas) do
            local alfa = 0.25 + 0.45 * math.abs(math.sin(introTimer * 3 + b.fase))
            love.graphics.setColor(1.0, 0.45 + (b.tam * 0.08), 0.14, alfa)
            love.graphics.rectangle("fill", math.floor(b.x), math.floor(b.y), b.tam, b.tam)
        end

        -- Moldura clássica Wizardry para o pergaminho da narrativa
        local boxX, boxY = 48, 52
        local boxW, boxH = math.min(w - 96, 860), h - 116
        UI.painel(boxX, boxY, boxW, boxH, { 0.08, 0.07, 0.11, 0.90 }, true)

        local prevFont = love.graphics.getFont()
        local cfgIntro = DadosIntro or { titulo = "THE FALL OF PEASANTBULIL", linhas = {} }

        -- Título dourado com linha ornamental
        love.graphics.setFont(introTituloFonte)
        UI.printSombra(cfgIntro.titulo or "INTRODUCTION", boxX + 32, boxY + 26, boxW - 64, "left", UI.PALETA.ouro)
        love.graphics.setColor(0.82, 0.68, 0.28, 0.75)
        love.graphics.rectangle("fill", boxX + 32, boxY + 68, boxW - 64, 2)

        -- Parágrafos com fade-in progressivo e quebra automática limpa
        love.graphics.setFont(introFonte)
        local curY = boxY + 90
        local maxW = boxW - 64
        for i, linha in ipairs(cfgIntro.linhas or {}) do
            local delay = (i - 1) * 1.05
            local alpha = math.max(0, math.min(1, (introTimer - delay) / 0.85))
            if alpha > 0 then
                local _, wrapped = introFonte:getWrap(linha, maxW)
                love.graphics.setColor(0, 0, 0, alpha * 0.85)
                love.graphics.printf(linha, boxX + 34, curY + 2, maxW, "left")
                love.graphics.setColor(0.95, 0.93, 0.86, alpha)
                love.graphics.printf(linha, boxX + 32, curY, maxW, "left")
                curY = curY + (#wrapped * (introFonte:getHeight() + 4)) + 18
            end
        end

        if prevFont then love.graphics.setFont(prevFont) end
        local pulso = 0.60 + 0.40 * math.sin(introTimer * 4)
        love.graphics.setColor(0.95, 0.82, 0.36, pulso)
        love.graphics.printf("[ENTER / SPACE] Continue    |    [ESC] Skip", boxX, boxY + boxH - 34, boxW - 28, "right")
        love.graphics.setColor(1, 1, 1, 1)
        return
    end

    if estadoJogo == "vitoria" then
        love.graphics.clear(0.06, 0.08, 0.12)
        love.graphics.setColor(0.95, 0.85, 0.25)
        love.graphics.printf("SUPREME VICTORY!", 0, h * 0.36, w, "center")
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf("Benzac Omandine has been defeated and the Village of Peasantbulil is safe!", 0, h * 0.44, w, "center")
        love.graphics.setColor(0.45, 0.92, 0.50)
        love.graphics.printf("[ENTER] or [M] for Main Menu", 0, h * 0.54, w, "center")
        return
    end

    if estadoJogo == "gameover" then
        love.graphics.clear(0.05, 0.02, 0.02)
        love.graphics.setColor(0.88, 0.18, 0.18)
        love.graphics.printf("YOU HAVE FALLEN", 0, h * 0.36, w, "center")
        love.graphics.setColor(0.9, 0.9, 0.9)
        love.graphics.printf("The ruins of Peasantbulil have claimed another hero.", 0, h * 0.44, w, "center")
        love.graphics.setColor(0.95, 0.80, 0.30)
        love.graphics.printf("[F9] Load Save     [M] Main Menu", 0, h * 0.54, w, "center")
        return
    end

    -- Fundo temático (no esgoto, escuro e sombrio!)
    local andar = obterAndar()
    if andar and andar.tema == "lodo" then
        love.graphics.clear(0.04, 0.05, 0.03)
    elseif andar and andar.tema == "vila" then
        love.graphics.clear(0.07, 0.10, 0.09)
    else
        love.graphics.clear(0.05, 0.05, 0.08)
    end

    love.graphics.push()
    local sx, sy = Efeitos.getShakeOffset()
    love.graphics.translate(sx, sy)

    local mapa = andar and andar.mapa
    local biomaSpr = BIOMAS_SPRITES[andar and andar.tema or "floresta"] or BIOMAS_SPRITES.floresta
    local sprChao    = sprites[biomaSpr.chao] or sprites.chao_pedra
    local sprEstrada = sprites[biomaSpr.estrada] or sprChao
    local sprParede  = sprites[biomaSpr.parede] or sprites.parede_pedra

    if mapa and mapa[1] then
        local alt, larg = #mapa, #mapa[1]
        local sc = Camera.SCALE -- 3x (24*3 = 72px)
        local halfW = Camera.TILE_W / 2 -- 36px
        local t = love.timer.getTime()

        -- Rótulos são desenhados depois de todos os blocos, para não ficarem encobertos
        local rotulos = {}
        local function rotulo(texto, x, y, largura, cor, fundo)
            rotulos[#rotulos + 1] = { texto, x, y, largura, cor, fundo }
        end

        for gy = 1, alt do
            for gx = 1, larg do
                local tile = mapa[gy][gx]
                local px, py = Camera.gridToScreen(gx, gy)

                -- 1. Piso isométrico (24x12 @ 3x = 72x36)
                local imgPiso = (tile == 2) and sprEstrada
                    or ((tile == 4 or tile == 6) and sprites.escada)
                    or sprChao
                if imgPiso then
                    love.graphics.setColor(1, 1, 1, 1)
                    love.graphics.draw(imgPiso, px - halfW, py, 0, sc, sc)
                end

                -- Rótulos flutuantes de portais/escadas
                if tile == 4 then
                    local alfa = 0.65 + 0.35 * math.sin(t * 4)
                    local flut = math.sin(t * 5) * 3
                    local lbl = (andarAtual == 0) and "[RUINS v]" or "[STAIRS v]"
                    rotulo(lbl, px - 55, py - 24 + flut, 110, { 0.25, 0.95, 1.0, alfa })
                elseif tile == 6 then
                    rotulo("[VILLAGE ^]", px - 55, py - 22, 110, { 0.45, 1.0, 0.60, 0.9 })
                end

                -- 2. Parede 3D isométrica (24x24 @ 3x = 72x72, erguida 36px)
                if tile == 3 and sprParede then
                    love.graphics.setColor(1, 1, 1, 1)
                    love.graphics.draw(sprParede, px - halfW, py - Camera.TILE_H, 0, sc, sc)
                end

                -- 3. Fonte Central da Vila (tile 5)
                if tile == 5 and sprites.fonte then
                    love.graphics.setColor(1, 1, 1, 1)
                    love.graphics.draw(sprites.fonte, px - halfW, py - Camera.TILE_H, 0, sc, sc)
                    rotulo("Fountain", px - 40, py - 46, 80, { 0.40, 0.90, 1.0, 0.85 })
                end

                -- 4. Baús (24x24 @ 3x, ancorados nos pés no centro do losango)
                for _, c in ipairs(andar.baus or {}) do
                    if c.x == gx and c.y == gy then
                        local img = c.aberto and sprites.bau_aberto or sprites.bau_fechado
                        if img then
                            love.graphics.setColor(1, 1, 1, 1)
                            love.graphics.draw(img, px - halfW, py - Camera.TILE_H + 8, 0, sc, sc)
                        end
                    end
                end

                -- 4b. Itens soltos no chão (arrastados do inventário ou dropados)
                for _, drop in ipairs(andar.itensChao or {}) do
                    if drop.x == gx and drop.y == gy then
                        local imgItem = (drop.item and drop.item.sprite and sprites[drop.item.sprite]) or sprites.bau_fechado
                        if imgItem then
                            love.graphics.setColor(1, 1, 1, 1)
                            love.graphics.draw(imgItem, px - 18, py - 10, 0, 1.5, 1.5)
                        else
                            love.graphics.setColor(1.0, 0.86, 0.28, 1)
                            love.graphics.rectangle("fill", px - 7, py + 4, 14, 10, 2, 2)
                        end
                        rotulo(drop.item and drop.item.nome or "Item", px - 70, py - 24, 140, { 1.0, 0.92, 0.45, 0.95 })
                    end
                end

                -- 5. NPCs da Vila, Mercadores e Dungeon (suporta sprites 24x24 e 128x128 3D)
                for _, n in ipairs(andar.npcs or {}) do
                    if n.x == gx and n.y == gy then
                        local img = sprites[n.sprite] or sprites.npc
                        local lblY = py - 56
                        if img then
                            local sw, sh = img:getDimensions()
                            if sw > 32 or sh > 32 then
                                local alvoMap = (n.sprite == "npc_ferreiro_anao") and 88 or 100
                                local ns = alvoMap / math.max(sw, sh)
                                local dw, dh = sw * ns, sh * ns
                                local feetY = py + Camera.TILE_H * 0.55
                                love.graphics.setColor(0, 0, 0, 0.36)
                                love.graphics.ellipse("fill", px, feetY, dw * 0.25, dw * 0.11)
                                love.graphics.setColor(1, 1, 1, 1)
                                love.graphics.draw(img, px - dw * 0.5, feetY - dh * (110 / 128), 0, ns, ns)
                                lblY = feetY - dh * (110 / 128) - 18
                            else
                                love.graphics.setColor(1, 1, 1, 1)
                                love.graphics.draw(img, px - halfW, py - Camera.TILE_H - 6, 0, sc, sc)
                            end
                        end
                        if andar.ehVila and n.titulo then
                            local texto = n.ehLoja and n.titulo or "Old Man [!]"
                            local larguraTexto = love.graphics.getFont():getWidth(texto) + 12
                            rotulo(texto, px - larguraTexto / 2, lblY, larguraTexto,
                                n.ehLoja and { 1, 0.88, 0.35 } or { 0.80, 0.75, 1.0 }, true)
                        elseif not andar.ehVila then
                            local temPresente = n.flagPresente and not (heroi and heroi.flags and heroi.flags[n.flagPresente])
                            local texto = n.ehLoja and (n.titulo or "Merchant")
                                or (temPresente and ((n.nome or "NPC") .. " [!]") or (n.nome or "NPC"))
                            local larguraTexto = love.graphics.getFont():getWidth(texto) + 12
                            local corRot = n.ehLoja and { 1, 0.88, 0.35 }
                                or (temPresente and { 0.45, 0.96, 0.62 } or { 0.80, 0.82, 0.94 })
                            rotulo(texto, px - larguraTexto / 2, lblY, larguraTexto, corRot, true)
                        end
                    end
                end

                -- 6. Inimigos no mapa (suporta tanto sprites 24x24 quanto 128x128 renderizados em 3D)
                for _, e in ipairs(andar.inimigos or {}) do
                    if e.vivo and e.x == gx and e.y == gy then
                        local img = sprites[e.sprite] or sprites.slime
                        if img then
                            local sw, sh = img:getDimensions()
                            if sw > 32 or sh > 32 then
                                local alvoMap = (e.ehBoss and 1.05 or 0.82) * 108
                                local es = alvoMap / math.max(sw, sh)
                                local dw, dh = sw * es, sh * es
                                local feetY = py + Camera.TILE_H * 0.55
                                love.graphics.setColor(0, 0, 0, 0.36)
                                love.graphics.ellipse("fill", px, feetY, dw * 0.28, dw * 0.12)
                                love.graphics.setColor(1, 1, 1, 1)
                                love.graphics.draw(img, px - dw * 0.5, feetY - dh * (110 / 128), 0, es, es)
                            else
                                local es = e.ehBoss and (sc * 1.15) or sc
                                love.graphics.setColor(1, 1, 1, 1)
                                love.graphics.draw(img, px - (12 * es), py - (24 * es) + 26, 0, es, es)
                            end
                        end
                    end
                end

                -- 7. Herói
                if heroi and gx == heroi.x and gy == heroi.y and heroi.vivo then
                    if heroi.animSprite then
                        local hpx, hpy = Camera.gridToScreen(heroi.visX or heroi.x, heroi.visY or heroi.y)
                        local feetY = hpy + Camera.TILE_H * 0.55
                        heroi.animSprite:drawShadow(hpx, feetY, 0.85)
                        heroi.animSprite:draw(hpx, feetY, 0.85)
                    else
                        local imgH = sprites[heroi.sprite] or sprites.guerreiro_1
                        if imgH then
                            love.graphics.setColor(1, 1, 1, 1)
                            love.graphics.draw(imgH, px - halfW, py - Camera.TILE_H - 8, 0, sc, sc)
                        end
                    end
                end
            end
        end

        for _, r in ipairs(rotulos) do
            local texto, x, y, largura, cor, fundo = r[1], r[2], r[3], r[4], r[5], r[6]
            if fundo then
                love.graphics.setColor(0, 0, 0, 0.72)
                love.graphics.rectangle("fill", x, y, largura, 19, 3, 3)
            end
            love.graphics.setColor(cor)
            love.graphics.printf(texto, x, y + 1, largura, "center")
        end
    end

    Efeitos.draw(Camera.gridToScreen)
    love.graphics.pop()

    HUD.draw(heroi, andar, Andares.TOTAL_ANDARES, andarAtual, logCombate, inventarioAberto)

    -- Botão [C] Ficha dentro do painel superior (estilo Wizardry)
    if heroi then
        local temPts = (heroi.pontosAtributo or 0) > 0
        UI.botao(362, 140, 134, 30,
            temPts and string.format("[C] Sheet (%d)", heroi.pontosAtributo) or "[C] Sheet",
            temPts and UI.PALETA.btnOuro or UI.PALETA.btnNeutro)
    end

    -- Botão [F1] Ajuda (estilo Wizardry)
    UI.botao(w - 120, 14, 105, 30, "[F1] Help", UI.PALETA.btnCriar)

    if mensagemAcao then
        UI.painel(w / 2 - 205, h - 208, 410, 38, UI.PALETA.painelEscuro, true)
        UI.printSombra(mensagemAcao, w / 2 - 195, h - 196, 390, "center", UI.PALETA.pergaminho)
    end

    if _G.AvisoLevelUp and _G.AvisoLevelUp.timer > 0 then
        local bw, bh = 560, 90
        local bx, by = math.floor((w - bw) / 2), 48
        UI.painel(bx, by, bw, bh, UI.PALETA.painelEscuro, true)
        UI.printSombra(_G.AvisoLevelUp.titulo, bx, by + 16, bw, "center", UI.PALETA.ouro)
        UI.printSombra(_G.AvisoLevelUp.subtitulo, bx + 12, by + 42, bw - 24, "center", UI.PALETA.pergaminho)
    end

    if fichaAberta and heroi then
        local pw, ph = 720, 480
        local px, py = math.floor((w - pw) * 0.5), math.floor((h - ph) * 0.5)
        love.graphics.setColor(0, 0, 0, 0.78)
        love.graphics.rectangle("fill", 0, 0, w, h)
        UI.painel(px, py, pw, ph, UI.PALETA.painelEscuro, true)

        UI.printSombra("CHARACTER SHEET — EQUIPMENT, ATTRIBUTES & SKILLS", px, py + 16, pw, "center", UI.PALETA.ouro)

        UI.painel(px + 18, py + 48, 232, 412, UI.PALETA.painel, false)

        if heroi.animSprite then
            local dirAnterior = heroi.animSprite:getDirectionName()
            heroi.animSprite:setDirection("S")
            heroi.animSprite:drawShadow(px + 134, py + 168, 1.05)
            heroi.animSprite:draw(px + 134, py + 168, 1.05)
            heroi.animSprite:setDirection(dirAnterior)
        else
            local sprCorpo = sprites[heroi.sprite] or sprites.guerreiro_1
            if sprCorpo then
                love.graphics.setColor(1, 1, 1, 1)
                love.graphics.draw(sprCorpo, px + 86, py + 62, 0, 4, 4)
            end
        end
        UI.printSombra("Click: unequip | Drag out: drop", px + 22, py + 186, 224, "center", UI.PALETA.cinza)

        local equips = {
            { lbl = "Weapon",     item = heroi.arma,     y = py + 225 },
            { lbl = "Armor", item = heroi.armadura, y = py + 266 },
            { lbl = "Ring",     item = heroi.anel,     y = py + 307 },
        }
        for _, eq in ipairs(equips) do
            love.graphics.setColor(0.10, 0.09, 0.12)
            love.graphics.rectangle("fill", px + 24, eq.y, 220, 34)
            love.graphics.setColor(0.45, 0.40, 0.32)
            love.graphics.rectangle("line", px + 24, eq.y, 220, 34)
            local nomeEq = (eq.item and eq.item.nome) or "Empty"
            UI.printSombra(eq.lbl .. ": " .. nomeEq, px + 30, eq.y + 8, 208, "left", UI.PALETA.ouro)
        end

        local rx = px + 266
        local rw = pw - 284
        UI.printSombra(string.format("%s — Level %d", heroi.nome, heroi.nivel), rx, py + 48, nil, nil, UI.PALETA.pergaminho)
        UI.printSombra(string.format("XP: %d / %d   |   Points: %d", heroi.xp, heroi.xpProximo, heroi.pontosAtributo or 0),
            rx, py + 72, nil, nil, (heroi.pontosAtributo or 0) > 0 and UI.PALETA.verdeOk or UI.PALETA.cinza)

        local pts = heroi.pontosAtributo or 0
        local attrs = {
            { nome = "Podanza", val = heroi:getPodanza(), base = heroi.podanza, desc = "Physical attack",      y = py + 102, t = "[1]" },
            { nome = "Hazanza", val = heroi:getHazanza(), base = heroi.hazanza, desc = "Mana, Escape & Feats", y = py + 140, t = "[2]" },
            { nome = "Armanza", val = heroi:getArmanza(), base = heroi.armanza, desc = "Defense & HP",        y = py + 178, t = "[3]" },
        }
        for _, at in ipairs(attrs) do
            love.graphics.setColor(0.11, 0.10, 0.14)
            love.graphics.rectangle("fill", rx, at.y, rw, 32)
            love.graphics.setColor(0.36, 0.32, 0.26)
            love.graphics.rectangle("line", rx, at.y, rw, 32)
            local extra = (at.val ~= at.base) and string.format(" (%d)", at.val) or ""
            UI.printSombra(string.format("%s: %d%s", at.nome, at.base, extra), rx + 10, at.y + 7, nil, nil, UI.PALETA.pergaminho)
            UI.printSombra(at.desc, rx + 145, at.y + 7, nil, nil, UI.PALETA.cinza)
            if pts > 0 then
                UI.botao(px + pw - 74, at.y + 4, 42, 24, "+" .. at.t, UI.PALETA.btnJogar)
            end
        end

        UI.printSombra(string.format("HP %d/%d  |  Mana %d/%d  |  Feats %d/%d",
            heroi.hp, heroi.maxHp, heroi.mana, heroi.maxMana, heroi.feats, heroi.maxFeats),
            rx, py + 224, rw, "center", UI.PALETA.pergaminho)

        if fichaAba == "stats" then
            -- SEÇÃO DE PERÍCIAS NA FICHA
            UI.printSombra("SKILLS", rx, py + 258, nil, nil, UI.PALETA.ciano)
            for i, p in ipairs(Pericias.LISTA) do
                local pyRow = py + 282 + (i - 1) * 36
                local tem = Pericias.tem(heroi, p.id)
                love.graphics.setColor(tem and { 0.12, 0.16, 0.20 } or { 0.09, 0.09, 0.11 })
                love.graphics.rectangle("fill", rx, pyRow, rw, 30)
                love.graphics.setColor(tem and UI.PALETA.ciano or { 0.28, 0.26, 0.24 })
                love.graphics.rectangle("line", rx, pyRow, rw, 30)
                local bKey = (p.id == "luta") and "combate" or p.id
                local bLvl = (heroi.bonusPericia and heroi.bonusPericia[bKey]) or 0
                local bTxt = (tem and bLvl > 0) and (" [+" .. bLvl .. "]") or ""
                local tag = tem and "[OK] " or "[--] "
                UI.printSombra(tag .. p.nome .. bTxt .. " — " .. p.desc, rx + 8, pyRow + 6, rw - 92, "left",
                    tem and UI.PALETA.pergaminho or UI.PALETA.cinzaDesat)
                if p.id == "cura" and tem then
                    UI.botao(px + pw - 104, pyRow + 2, 78, 26, "Use [K]", UI.PALETA.btnJogar)
                end
            end
        else
            UI.printSombra("CLASS ABILITIES & CRIT", rx, py + 258, nil, nil, UI.PALETA.ouro)
            local limC = heroi.getLimiteCritico and heroi:getLimiteCritico() or 6
            UI.printSombra(string.format("Physical Crit Margin: %d,%d+ on 2+ dice", limC, limC),
                rx, py + 278, rw, "left", UI.PALETA.verdeOk)
            local habLista = {}
            for id, hab in pairs(heroi.habilidades or {}) do
                if type(hab) == "table" then
                    table.insert(habLista, hab)
                elseif hab then
                    table.insert(habLista, { nome = tostring(id), tipo = "passiva", desc = "" })
                end
            end
            table.sort(habLista, function(a, b) return (a.nome or "") < (b.nome or "") end)
            if #habLista == 0 then
                UI.printSombra("No level-up abilities unlocked yet.", rx, py + 306, rw, "left", UI.PALETA.cinza)
            else
                for idx = 1, math.min(5, #habLista) do
                    local hb = habLista[idx]
                    local hy = py + 302 + (idx - 1) * 26
                    local tp = (hb.tipo == "ativa") and "[ACT]" or "[PAS]"
                    local cTxt = ((hb.custoFeat or 0) > 0) and (" (" .. hb.custoFeat .. "F)") or ""
                    UI.printSombra(tp .. " " .. (hb.nome or "?") .. cTxt, rx, hy, rw, "left",
                        hb.tipo == "ativa" and UI.PALETA.ouro or UI.PALETA.ciano)
                end
                if #habLista > 5 then
                    UI.printSombra("+" .. (#habLista - 5) .. " more (all active in battle [6])", rx, py + 432, rw, "left", UI.PALETA.cinza)
                end
            end
        end

        UI.botao(px + 266, py + ph - 42, 174, 30,
            fichaAba == "stats" and "Abilities [TAB]" or "Skills [TAB]", UI.PALETA.btnCriar)
        UI.botao(px + pw - 122, py + ph - 42, 102, 30, "Close [C]", UI.PALETA.btnVoltar)
    end

    if itemArrastando and itemArrastando.arrastou then
        local mx, my = love.mouse.getPosition()
        UI.painel(mx - 54, my - 15, 108, 30, UI.PALETA.painelEscuro, true)
        UI.printSombra(itemArrastando.item and itemArrastando.item.nome or "Item", mx - 50, my - 7, 100, "center", UI.PALETA.ouro)
    end

    Dialogos.draw()
    Loja.draw()
end

function love.draw()
    desenharTela()
    Ajuda.draw()
    love.graphics.setColor(1, 1, 1, 1)
end
