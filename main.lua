-- =========================================================================
-- MAIN.LUA — Orquestrador Principal do Jogo (The Bosana Tales)
-- =========================================================================
local Sprites    = require("sprites")
local Entidade   = require("entidade")
local Andares    = require("andares")
local Menu       = require("menu")
local Efeitos    = require("efeitos")
local Save       = require("save")
local Traits     = require("traits")
local Bestiario  = require("bestiario")
local Itens      = require("itens")
local Inventario = require("inventario")
local Loja       = require("loja")

-- Subsistemas desacoplados
local Camera     = require("camera")
local Batalha    = require("batalha")
local HUD        = require("hud")
local Dialogos   = require("dialogos")

-- Módulo de Ajuda (carregamento seguro)
local statusAjuda, Ajuda = pcall(require, "ajuda")
if not statusAjuda then Ajuda = nil end

-- =========================================================================
-- ESTADO GLOBAL DO JOGO
-- =========================================================================
local estadoJogo       = "menu"
local sprites          = {}
local andares          = {}
local andarAtual       = 1
local heroi            = nil
local logCombate       = {}
local inventarioAberto = false
local fichaAberta      = false

-- Mapeamento dos cenários por Ato (6 andares por bioma)
local BIOMAS_ATOS = {
    [1] = { chao = "chao_pedra",    parede = "parede_pedra" },
    [2] = { chao = "chao_lodo",     parede = "parede_lodo" },
    [3] = { chao = "chao_lava",     parede = "parede_lava" },
    [4] = { chao = "chao_cripta",   parede = "parede_cripta" },
    [5] = { chao = "chao_hightech", parede = "parede_hightech" },
    [6] = { chao = "chao_abismo",   parede = "parede_abismo" },
}

-- Temporizador para avisos de ação no ecrã
local mensagemAcao  = nil
local timerMensagem = 0

-- Banner Global de Level Up
_G.AvisoLevelUp = nil

local function dialogoAtivo()
    return Dialogos and Dialogos.ativo and Dialogos.ativo()
end

local function lojaAtiva()
    return Loja and Loja.estaAtiva and Loja.estaAtiva()
end

local function ajudaAtiva()
    return Ajuda and Ajuda.estaAtivo and Ajuda.estaAtivo()
end

local function obterAndar()
    return andares and andares[andarAtual]
end

local function adicionarLog(msg)
    if not msg then return end
    table.insert(logCombate, msg)
    if #logCombate > 6 then
        table.remove(logCombate, 1)
    end
end

-- =========================================================================
-- TRANSIÇÃO DE COMBATE (INSTANCIAÇÃO DE ENTIDADE)
-- =========================================================================
local function iniciarCombate(inimigoPrincipal)
    estadoJogo = "batalha"

    local tropa = {}
    local sufixos = { "A", "B", "C", "D" }

    local function criarInstancia(molde, letra)
        local dados = {}
        for k, v in pairs(molde) do dados[k] = v end
        dados.hp = dados.maxHp or dados.hp or 10
        dados.vivo = true
        if letra then
            dados.nome = (molde.nome or "Monstro") .. " " .. letra
        end
        return Entidade:new(dados)
    end

    if inimigoPrincipal.ehBoss then
        table.insert(tropa, criarInstancia(inimigoPrincipal, nil))
    else
        local qtdTotal = math.random(2, 4)

        for i = 1, qtdTotal do
            local molde = nil

            if Bestiario then
                if Bestiario.obterPorAndar then
                    molde = Bestiario.obterPorAndar(andarAtual)
                elseif Bestiario.sortear then
                    molde = Bestiario.sortear(andarAtual)
                elseif Bestiario.criar and inimigoPrincipal.id then
                    molde = Bestiario.criar(inimigoPrincipal.id)
                end
            end

            molde = molde or inimigoPrincipal
            table.insert(tropa, criarInstancia(molde, sufixos[i]))
        end
    end

    Batalha.iniciar(heroi, tropa, {
        onVitoria = function()
            inimigoPrincipal.vivo = false
            local bossFinal = inimigoPrincipal.ehBossFinal or (andarAtual == 36 and inimigoPrincipal.ehBoss)
            estadoJogo = bossFinal and "vitoria" or "jogo"
            adicionarLog("Vitória! Todo o bando inimigo foi derrotado.")

            local totalXp = 0
            for _, ini in ipairs(tropa) do
                totalXp = totalXp + (ini.xpRecompensa or ini.xp or 12)
                
                if ini.loot and math.random(100) <= (ini.loot.chance or 70) then
                    local idItem = ini.loot.item
                    local itemObj = (Itens and Itens.obter and Itens.obter(idItem)) or { id = idItem, nome = idItem }
                    local pegou = Inventario.adicionar(heroi, itemObj, 1)
                    if pegou then
                        adicionarLog("Espólio obtido: " .. (itemObj.nome or idItem))
                    end
                end
            end

            if heroi and heroi.ganharXP then
                heroi:ganharXP(totalXp)
            else
                heroi.xp = (heroi.xp or 0) + totalXp
            end

            adicionarLog(string.format("+%d XP recebidos do confronto!", totalXp))
            mensagemAcao = string.format("Vitória! +%d XP acumulados.", totalXp)
            timerMensagem = 3.5

            if Efeitos and Efeitos.texto then
                Efeitos.texto(heroi.x, heroi.y, "+" .. totalXp .. " XP", { 1, 0.85, 0.2 })
            end
        end,

        onDerrota = function()
            estadoJogo = "gameover"
            adicionarLog("VOCÊ TOMBOU! Pressione [F9] para Carregar ou [M] para o Menu.")
        end,

        onFuga = function()
            estadoJogo = "jogo"
            adicionarLog("Você recuou e escapou do combate!")
        end
    })
end

-- =========================================================================
-- CICLO DE VIDA E INICIALIZAÇÃO
-- =========================================================================
local function iniciarAventura(ficha)
    ficha = ficha or {}
    andares = Andares.criar()
    andarAtual = ficha.andarAtual or ficha.currentFloor or 1

    if Dialogos and Dialogos.fechar then Dialogos.fechar() end
    if Loja and Loja.fechar then Loja.fechar() end
    if Ajuda and Ajuda.fechar then Ajuda.fechar() end
    if Efeitos and Efeitos.limpar then Efeitos.limpar() end

    local dadosAndarAtual = andares[andarAtual] or andares[1]
    local spawnX = ficha.x or (dadosAndarAtual and dadosAndarAtual.spawnX) or 2
    local spawnY = ficha.y or (dadosAndarAtual and dadosAndarAtual.spawnY) or 2

    local classeNome = ficha.classe or "Guerreiro"
    local ehConjurador = (classeNome == "Mago") or (ficha.podeMagia == true) or (ficha.magico == true) or (ficha.vantagens and ficha.vantagens.mago)

    local dadosHeroi = {
        nome           = ficha.nome or "Herói da Forja",
        sprite         = ficha.sprite or "guerreiro_caucasiano",
        classe         = classeNome,
        podeMagia      = ehConjurador,
        x              = spawnX,
        y              = spawnY,
        vivo           = true,
        nivel          = ficha.nivel or 1,
        hp             = ficha.hp,
        maxHp          = ficha.maxHp or 25,
        mana           = ficha.mana,
        maxMana        = ficha.maxMana or 12,
        feats          = ficha.feats,
        maxFeats       = ficha.maxFeats or 3,
        podanza        = ficha.podanza or ficha.pod or 4,
        hazanza        = ficha.hazanza or ficha.haz or 2,
        armanza        = ficha.armanza or ficha.arm or 3,
        pontosAtributo = ficha.pontosAtributo or 0,
        xp             = ficha.xp or 0,
        xpProximo      = ficha.xpProximo or 250,
        ouro           = ficha.ouro or 60,
        arma           = ficha.arma or { nome = "Porrete de Osso", tipo = "arma", bonus = 1, dano = 1 },
        armadura       = ficha.armadura or { nome = "Gibão de Couro Cru", tipo = "armadura", defesa = 1 },
        inventario     = ficha.inventario or {},
        vantagens      = ficha.vantagens or {},
        desvantagens   = ficha.desvantagens or {},
        buffFuria      = 0,
        turnosArmadura = ficha.turnosArmadura or 0,
        turnosRegen    = ficha.turnosRegen or 0,
        sheet          = ficha
    }

    heroi = Entidade:new(dadosHeroi)

    if ficha.hp then
        heroi.hp = ficha.hp
        heroi.mana = ficha.mana
        heroi.feats = ficha.feats or heroi.maxFeats
        heroi:recalcularDerivados(false)
    else
        heroi:recalcularDerivados(true)
    end

    if heroi.ganharXP then
        heroi:ganharXP(0)
    end

    if #heroi.inventario == 0 and Inventario and Inventario.adicionar then
        local pocaoInicial = (Itens and Itens.criar and Itens.criar("pocao_cura_leve")) or {
            id = "pocao_cura_leve", nome = "Poção de Cura Leve", tipo = "pocao", cura = 5, empilhavel = true, maxPilha = 12
        }
        Inventario.adicionar(heroi, pocaoInicial, 3)
    end

    if Camera and Camera.centralizarAgora then
        Camera.centralizarAgora()
    end

    estadoJogo = "jogo"
end

local function carregarAventura()
    if Save and Save.carregar then
        local dados = Save.carregar()
        if dados then
            iniciarAventura(dados)
            adicionarLog("Jogo carregado com sucesso!")
            if Efeitos and Efeitos.texto then
                Efeitos.texto(heroi.x, heroi.y, "CARREGADO!", { 0.3, 1, 0.5 })
            end
            return
        end
    end
    adicionarLog("Nenhum ficheiro de save foi encontrado.")
end

function onIniciar(ficha)
    iniciarAventura(ficha)
end

-- =========================================================================
-- EXPLORAÇÃO, INTERAÇÃO COM NPC E MOVIMENTAÇÃO
-- =========================================================================
local function atualizarInimigosMapa()
    if not heroi or not heroi.vivo or dialogoAtivo() or lojaAtiva() or ajudaAtiva() or fichaAberta then return end

    if heroi.tickTurno and heroi:tickTurno() then
        adicionarLog("Regeneração: +1 HP recuperado!")
        if Efeitos and Efeitos.texto then
            Efeitos.texto(heroi.x, heroi.y, "+1 HP", { 0.3, 1, 0.45 })
        end
    end

    local andar = obterAndar()
    local inimigos = (andar and andar.inimigos) or {}
    for _, e in ipairs(inimigos) do
        if e.vivo then
            local dx = heroi.x - e.x
            local dy = heroi.y - e.y
            local distancia = math.abs(dx) + math.abs(dy)

            if distancia == 1 then
                iniciarCombate(e)
                return
            elseif distancia <= 6 then
                local sx = (dx > 0 and 1) or (dx < 0 and -1) or 0
                local sy = (dy > 0 and 1) or (dy < 0 and -1) or 0
                local mapa = andar.mapa

                if sx ~= 0 and mapa[e.y] and mapa[e.y][e.x + sx] ~= 3 then
                    e.x = e.x + sx
                elseif sy ~= 0 and mapa[e.y + sy] and mapa[e.y + sy][e.x] ~= 3 then
                    e.y = e.y + sy
                end
            end
        end
    end
end

local function tentarInteracao()
    if not heroi or not heroi.vivo or dialogoAtivo() or lojaAtiva() or ajudaAtiva() or fichaAberta then return end
    local andar = obterAndar()
    if not andar then return end

    local npcs = andar.npcs or {}
    for _, n in ipairs(npcs) do
        local distancia = math.abs(heroi.x - n.x) + math.abs(heroi.y - n.y)
        if distancia <= 1 then
            if n.ehLoja and Loja and Loja.abrir then
                Loja.abrir(n, heroi)
                return
            elseif Dialogos and Dialogos.abrir then
                Dialogos.abrir(n, heroi, adicionarLog)
                return
            end
        end
    end

    local baus = andar.baus or {}
    for _, c in ipairs(baus) do
        local distancia = math.abs(heroi.x - c.x) + math.abs(heroi.y - c.y)
        if distancia <= 1 then
            if not c.aberto then
                local itemPraPegar = c.item or c.conteudo
                if itemPraPegar then
                    local pegou, motivo = false, ""
                    if Inventario and Inventario.adicionar then
                        pegou, motivo = Inventario.adicionar(heroi, itemPraPegar, (itemPraPegar.qtd or 1))
                    else
                        table.insert(heroi.inventario, itemPraPegar)
                        pegou = true
                    end

                    if pegou then
                        c.aberto = true
                        local nomeItem = itemPraPegar.nome or "Item"
                        adicionarLog("Você pegou: " .. nomeItem)
                        mensagemAcao = "Você pegou: " .. nomeItem
                        timerMensagem = 2.5
                        if Efeitos and Efeitos.texto then
                            Efeitos.texto(c.x, c.y, nomeItem, { 1, 0.9, 0.3 })
                        end
                        atualizarInimigosMapa()
                    else
                        adicionarLog(motivo or "Mochila cheia!")
                    end
                else
                    c.aberto = true
                    adicionarLog("O baú estava vazio...")
                end
            else
                mensagemAcao = "O baú já está vazio."
                timerMensagem = 2.0
            end
            return
        end
    end
end

local function acaoJogador(nx, ny)
    if not heroi or not heroi.vivo or dialogoAtivo() or lojaAtiva() or ajudaAtiva() or fichaAberta then return end

    local andar = obterAndar()
    if not andar or not andar.mapa then return end

    local npcs = andar.npcs or {}
    for _, n in ipairs(npcs) do
        if n.x == nx and n.y == ny then return end
    end

    local inimigos = andar.inimigos or {}
    for _, e in ipairs(inimigos) do
        if e.vivo and e.x == nx and e.y == ny then
            iniciarCombate(e)
            return
        end
    end

    local baus = andar.baus or {}
    for _, c in ipairs(baus) do
        if c.x == nx and c.y == ny then
            if not c.aberto then
                local itemPraPegar = c.item or c.conteudo
                if itemPraPegar then
                    local pegou, motivo = false, ""
                    if Inventario and Inventario.adicionar then
                        pegou, motivo = Inventario.adicionar(heroi, itemPraPegar, (itemPraPegar.qtd or 1))
                    else
                        table.insert(heroi.inventario, itemPraPegar)
                        pegou = true
                    end

                    if pegou then
                        c.aberto = true
                        local nomeItem = itemPraPegar.nome or "Item"
                        adicionarLog("Você pegou: " .. nomeItem)
                        mensagemAcao = "Você pegou: " .. nomeItem
                        timerMensagem = 2.5
                        if Efeitos and Efeitos.texto then
                            Efeitos.texto(c.x, c.y, nomeItem, { 1, 0.9, 0.3 })
                        end
                        atualizarInimigosMapa()
                    else
                        adicionarLog(motivo or "Mochila cheia!")
                    end
                else
                    c.aberto = true
                    adicionarLog("O baú estava vazio...")
                end
            end
            return
        end
    end

    local mapa = andar.mapa
    if mapa[ny] and mapa[ny][nx] == 4 and andares[andarAtual + 1] then
        andarAtual = andarAtual + 1
        local novoAndar = obterAndar()
        heroi.x = novoAndar.spawnX or 2
        heroi.y = novoAndar.spawnY or 2
        heroi.feats = heroi.maxFeats
        if Efeitos and Efeitos.limpar then Efeitos.limpar() end
        if Save and Save.salvar then Save.salvar(heroi, andarAtual) end
        adicionarLog("Você desceu para: " .. (novoAndar.nome or ("Andar " .. andarAtual)))
        return
    end

    if mapa[ny] and mapa[ny][nx] and mapa[ny][nx] ~= 3 then
        heroi.x = nx
        heroi.y = ny
        atualizarInimigosMapa()
    end
end

-- =========================================================================
-- CALLBACKS DO MOTOR LÖVE2D
-- =========================================================================
function love.load()
    math.randomseed(os.time())
    love.filesystem.setIdentity("forja_rpg_isometrico")
    love.window.setTitle("The Bosana Tales — RPG em Turnos do Sistema Bosano")
    love.window.setMode(1280, 720, { resizable = true, vsync = 1 })
    sprites = Sprites.carregar()
    Menu.abrir()
end

function love.update(dt)
    if _G.AvisoLevelUp and _G.AvisoLevelUp.timer > 0 then
        _G.AvisoLevelUp.timer = _G.AvisoLevelUp.timer - dt
        if _G.AvisoLevelUp.timer <= 0 then
            _G.AvisoLevelUp = nil
        end
    end

    if estadoJogo == "batalha" then
        if Batalha and Batalha.update then
            Batalha.update(dt, heroi)
        end
        return
    end

    if estadoJogo == "jogo" and heroi then
        if Camera and Camera.seguir then
            Camera.seguir(heroi.x, heroi.y, dt)
        end
    end

    if Loja and Loja.update then
        Loja.update(dt)
    end

    if timerMensagem > 0 then
        timerMensagem = timerMensagem - dt
        if timerMensagem <= 0 then
            mensagemAcao = nil
        end
    end

    if Efeitos and Efeitos.update then
        Efeitos.update(dt)
    end
end

function love.keypressed(key)
    if key == "f1" or key == "h" then
        if Ajuda and Ajuda.toggle then
            Ajuda.toggle()
            return
        end
    end

    if ajudaAtiva() then
        if Ajuda.keypressed(key) then return end
    end

    if lojaAtiva() then
        if Loja.keypressed and Loja.keypressed(key, adicionarLog) then
            return
        end
    end

    -- Menu da Ficha / Alocação de Atributos com as teclas 1, 2, 3
    if fichaAberta and estadoJogo == "jogo" and heroi then
        if key == "1" then
            if heroi:alocarAtributo("podanza") then
                adicionarLog("+1 em Podanza! Ataque e Mana aumentados.")
            end
            return
        elseif key == "2" then
            if heroi:alocarAtributo("hazanza") then
                adicionarLog("+1 em Hazanza! Velocidade e Feats aumentados.")
            end
            return
        elseif key == "3" then
            if heroi:alocarAtributo("armanza") then
                adicionarLog("+1 em Armanza! Defesa e HP aumentados.")
            end
            return
        elseif key == "c" or key == "escape" then
            fichaAberta = false
            return
        end
    end

    local keyMap = { ["1"]=1, ["2"]=2, ["3"]=3, ["4"]=4, ["5"]=5, ["6"]=6, ["7"]=7, ["8"]=8, ["9"]=9, ["0"]=10, ["-"]=11, ["="]=12 }
    local slot = keyMap[key]

    if slot and estadoJogo == "jogo" and heroi and heroi.vivo and not dialogoAtivo() and not fichaAberta then
        if Inventario and Inventario.usarSlot then
            local usou, msg = Inventario.usarSlot(heroi, slot)
            if msg then adicionarLog(msg) end
            if usou and Efeitos and Efeitos.texto then
                Efeitos.texto(heroi.x, heroi.y, "+EFEITO", { 0.3, 1, 0.4 })
            end
        end
        return
    end

    if key == "escape" then
        if ajudaAtiva() then
            Ajuda.fechar()
            return
        end
        if lojaAtiva() then
            Loja.fechar()
            return
        end
        if fichaAberta then
            fichaAberta = false
            return
        end
        if dialogoAtivo() then
            if Dialogos.fechar then Dialogos.fechar() end
            return
        end
        if estadoJogo == "batalha" then
            if Batalha and Batalha.keypressed then
                Batalha.keypressed(key, heroi, adicionarLog)
            end
            return
        end
        if estadoJogo == "jogo" or estadoJogo == "gameover" then
            estadoJogo = "menu"
            Menu.abrir()
            return
        end
        love.event.quit()
        return
    end

    if dialogoAtivo() then
        if Dialogos.keypressed then Dialogos.keypressed(key) end
        return
    end

    if estadoJogo == "menu" then
        if Menu and Menu.keypressed and Menu.keypressed(key) then return end
        if key == "f9" and Save and Save.existe and Save.existe() then carregarAventura() end
        return
    end

    if estadoJogo == "vitoria" then
        if key == "return" or key == "m" then estadoJogo = "menu"; Menu.abrir() end
        return
    end

    if estadoJogo == "gameover" then
        if key == "f9" and Save and Save.existe and Save.existe() then carregarAventura()
        elseif key == "m" or key == "r" then estadoJogo = "menu"; Menu.abrir() end
        return
    end

    if estadoJogo == "batalha" then
        if Batalha and Batalha.keypressed then
            Batalha.keypressed(key, heroi, adicionarLog)
        end
        return
    end

    if estadoJogo == "jogo" and heroi and heroi.vivo then
        if key == "c" then
            fichaAberta = not fichaAberta
        elseif key == "space" or key == "e" or key == "return" then
            tentarInteracao()
        elseif key == "f5" then
            if Save and Save.salvar then Save.salvar(heroi, andarAtual) end
            adicionarLog("Jogo salvo com sucesso!")
            if Efeitos and Efeitos.texto then Efeitos.texto(heroi.x, heroi.y, "SALVO!", { 0.4, 0.9, 1 }) end
        elseif key == "f9" then
            carregarAventura()
        elseif key == "m" then
            estadoJogo = "menu"
            Menu.abrir()
        elseif key == "i" then
            inventarioAberto = not inventarioAberto

        -- Movimentação no grid
        elseif key == "w" or key == "up" then
            acaoJogador(heroi.x, heroi.y - 1)
        elseif key == "s" or key == "down" then
            acaoJogador(heroi.x, heroi.y + 1)
        elseif key == "a" or key == "left" then
            acaoJogador(heroi.x - 1, heroi.y)
        elseif key == "d" or key == "right" then
            acaoJogador(heroi.x + 1, heroi.y)
        end
    end
end

function love.mousepressed(mx, my, button)
    if button ~= 1 then return end
    local w, h = love.graphics.getDimensions()

    -- Botão C / Ficha no HUD superior
    if estadoJogo == "jogo" and mx >= 270 and mx <= 380 and my >= 118 and my <= 145 then
        fichaAberta = not fichaAberta
        return
    end

    -- Cliques no painel modal de atributos
    if fichaAberta and estadoJogo == "jogo" and heroi then
        local pw, ph = 460, 360
        local px, py = math.floor((w - pw) * 0.5), math.floor((h - ph) * 0.5)

        -- Botões [+] de Atributos (alinhamento exato com o love.draw)
        if (heroi.pontosAtributo or 0) > 0 then
            local btnX = px + pw - 72
            local btnW = 38
            local btnH = 24

            -- Botão Podanza
            if mx >= btnX and mx <= btnX + btnW and my >= py + 120 + 4 and my <= py + 120 + 4 + btnH then
                if heroi:alocarAtributo("podanza") then
                    adicionarLog("+1 em Podanza! Ataque e Mana aumentados.")
                end
                return
            -- Botão Hazanza
            elseif mx >= btnX and mx <= btnX + btnW and my >= py + 160 + 4 and my <= py + 160 + 4 + btnH then
                if heroi:alocarAtributo("hazanza") then
                    adicionarLog("+1 em Hazanza! Velocidade e Feats aumentados.")
                end
                return
            -- Botão Armanza
            elseif mx >= btnX and mx <= btnX + btnW and my >= py + 200 + 4 and my <= py + 200 + 4 + btnH then
                if heroi:alocarAtributo("armanza") then
                    adicionarLog("+1 em Armanza! Defesa e HP aumentados.")
                end
                return
            end
        end

        -- Fechar Ficha [C]
        if mx >= px + pw - 100 and mx <= px + pw - 24 and my >= py + ph - 42 and my <= py + ph - 16 then
            fichaAberta = false
            return
        end
        return
    end

    if mx >= w - 120 and mx <= w - 20 and my >= 14 and my <= 44 then
        if Ajuda and Ajuda.toggle then Ajuda.toggle() end
        return
    end

    if ajudaAtiva() then
        if Ajuda.mousepressed and Ajuda.mousepressed(mx, my, button) then return end
    end

    if estadoJogo == "menu" then
        if Menu and Menu.mousepressed then Menu.mousepressed(mx, my, button) end
        return
    end

    if estadoJogo == "batalha" then
        if Batalha and Batalha.mousepressed then Batalha.mousepressed(mx, my, button, heroi) end
        return
    end

    if lojaAtiva() then
        if Loja.mousepressed and Loja.mousepressed(mx, my, button, adicionarLog) then return end
    end

    if estadoJogo ~= "jogo" or dialogoAtivo() then return end

    if Inventario and Inventario.obterSlotPorToque then
        local toqueMochila = Inventario.obterSlotPorToque(mx, my, w, inventarioAberto)
        if toqueMochila == "toggle" then
            inventarioAberto = not inventarioAberto
            return
        elseif type(toqueMochila) == "number" then
            local usou, msg = Inventario.usarSlot(heroi, toqueMochila)
            if msg then adicionarLog(msg) end
            if usou and Efeitos and Efeitos.texto then
                Efeitos.texto(heroi.x, heroi.y, "+EFEITO", { 0.3, 1, 0.4 })
            end
            return
        end
    end

    if my >= 118 and my <= 145 then
        if mx >= 24 and mx <= 95 then
            if Save and Save.salvar then Save.salvar(heroi, andarAtual) end
            adicionarLog("Jogo salvo com sucesso!")
            if Efeitos and Efeitos.texto then Efeitos.texto(heroi.x, heroi.y, "SALVO!", { 0.4, 0.9, 1 }) end
            return
        elseif mx >= 105 and mx <= 185 then
            carregarAventura()
            return
        elseif mx >= 195 and mx <= 260 then
            estadoJogo = "menu"
            Menu.abrir()
            return
        end
    end

    if Camera and Camera.screenToGrid and heroi then
        local gx, gy = Camera.screenToGrid(mx, my)
        if math.abs(gx - heroi.x) + math.abs(gy - heroi.y) == 1 then
            acaoJogador(gx, gy)
        end
    end
end

function love.touchpressed(id, x, y, dx, dy, pressure)
    love.mousepressed(x, y, 1)
end

function love.draw()
    local w, h = love.graphics.getDimensions()

    if estadoJogo == "menu" then
        Menu.draw(iniciarAventura)
        return
    end

    if estadoJogo == "batalha" then
        Batalha.draw(w, h, heroi, sprites, obterAndar())

        love.graphics.setColor(0.18, 0.42, 0.75, 0.95)
        love.graphics.rectangle("fill", w - 120, 14, 100, 30, 4, 4)
        love.graphics.setColor(0.4, 0.8, 1, 1)
        love.graphics.rectangle("line", w - 120, 14, 100, 30, 4, 4)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.printf("[F1] Ajuda", w - 120, 21, 100, "center")

        if Ajuda and Ajuda.draw then Ajuda.draw() end
        return
    end

    if estadoJogo == "vitoria" then
        love.graphics.setColor(0.1, 0.12, 0.18, 0.95)
        love.graphics.rectangle("fill", 0, 0, w, h)
        love.graphics.setColor(0.95, 0.85, 0.25, 1)
        love.graphics.printf("VITÓRIA SUPREMA!", 0, h * 0.38, w, "center")
        love.graphics.setColor(1, 1, 1, 0.9)
        love.graphics.printf("O calabouço foi expurgado e o Dr. Benzac derrotado.", 0, h * 0.46, w, "center")
        love.graphics.setColor(0.5, 0.9, 0.5, 1)
        love.graphics.printf("[ENTER] ou [M] para o Menu Principal", 0, h * 0.54, w, "center")
        love.graphics.setColor(1, 1, 1, 1)
        return
    end

    if estadoJogo == "gameover" then
        love.graphics.setColor(0.04, 0.02, 0.02, 0.96)
        love.graphics.rectangle("fill", 0, 0, w, h)
        love.graphics.setColor(0.85, 0.15, 0.15, 1)
        love.graphics.printf("VOCÊ TOMBOU", 0, h * 0.36, w, "center")
        love.graphics.setColor(0.9, 0.9, 0.9, 0.8)
        love.graphics.printf("As trevas do calabouço consumiram seu guerreiro.", 0, h * 0.43, w, "center")
        love.graphics.setColor(0.95, 0.80, 0.30, 1)
        love.graphics.printf("[F9] Carregar Save     [M] Menu Principal", 0, h * 0.52, w, "center")
        love.graphics.setColor(1, 1, 1, 1)
        return
    end

    -- ---------------------------------------------------------------------
    -- RENDERIZAÇÃO ISOMÉTRICA DO MUNDO
    -- ---------------------------------------------------------------------
    love.graphics.push()
    love.graphics.setColor(1, 1, 1, 1)

    local sx, sy = 0, 0
    if Efeitos and Efeitos.getShakeOffset then sx, sy = Efeitos.getShakeOffset() end
    love.graphics.translate(sx, sy)

    local andar = obterAndar()
    local mapa = andar and andar.mapa

    -- Seleção do bioma correspondente (1 a 6)
    local atoAtual = math.min(6, math.max(1, math.floor((andarAtual - 1) / 6) + 1))
    local bioma = BIOMAS_ATOS[atoAtual] or BIOMAS_ATOS[1]
    local spriteChaoAtivo = sprites[bioma.chao] or sprites.pedra or sprites.grama
    local spriteParedeAtiva = sprites[bioma.parede] or sprites.parede

    if mapa and mapa[1] then
        local alt = #mapa
        local larg = #mapa[1]

        for gy = 1, alt do
            for gx = 1, larg do
                local tile = mapa[gy] and mapa[gy][gx]
                if tile then
                    local px, py = Camera.gridToScreen(gx, gy)

                    -- 1. Chão Dinâmico do Bioma
                    local imgChao = (tile == 2 and spriteChaoAtivo) or (tile == 4 and sprites.escada) or spriteChaoAtivo
                    if imgChao then
                        love.graphics.setColor(1, 1, 1, 1)
                        love.graphics.draw(imgChao, px - Camera.TILE_W / 2, py, 0, Camera.SCALE, Camera.SCALE)
                    else
                        local hw = Camera.TILE_W / 2
                        local hh = Camera.TILE_H / 2
                        love.graphics.setColor(0.35, 0.38, 0.42, 1)
                        love.graphics.polygon("fill", px, py, px + hw, py + hh, px, py + Camera.TILE_H, px - hw, py + hh)
                    end

                    -- Efeito luminoso da escada
                    if tile == 4 then
                        local t = love.timer.getTime()
                        local alfa = 0.65 + 0.35 * math.sin(t * 4)
                        local flutuacao = math.sin(t * 6) * 3
                        love.graphics.setColor(0, 1, 1, alfa)
                        love.graphics.printf("[ESCADA v]", px - 50, py - 24 + flutuacao, 100, "center")
                        love.graphics.setColor(1, 1, 1, 1)
                    end

                    -- 2. Parede 3D Dinâmica do Bioma
                    if tile == 3 then
                        if spriteParedeAtiva then
                            love.graphics.setColor(1, 1, 1, 1)
                            love.graphics.draw(spriteParedeAtiva, px - Camera.TILE_W / 2, py - Camera.TILE_H, 0, Camera.SCALE, Camera.SCALE)
                        else
                            local hw = Camera.TILE_W / 2
                            local hh = Camera.TILE_H / 2
                            love.graphics.setColor(0.48, 0.40, 0.35, 1)
                            love.graphics.polygon("fill", px, py - hh, px + hw, py, px, py + hh, px - hw, py)
                            love.graphics.setColor(0.2, 0.15, 0.1, 1)
                            love.graphics.polygon("line", px, py - hh, px + hw, py, px, py + hh, px - hw, py)
                        end
                    end

                    -- 3. Baús
                    for _, c in ipairs(andar.baus or {}) do
                        if c.x == gx and c.y == gy then
                            local img = c.aberto and sprites.bau_aberto or sprites.bau_fechado
                            if img then 
                                love.graphics.setColor(1, 1, 1, 1)
                                love.graphics.draw(img, px - 16, py - 16, 0, Camera.SCALE, Camera.SCALE) 
                            else
                                love.graphics.setColor(0.9, 0.7, 0.2, 1)
                                love.graphics.rectangle("fill", px - 12, py - 12, 24, 24, 3, 3)
                            end
                        end
                    end

                    -- 4. NPCs
                    for _, n in ipairs(andar.npcs or {}) do
                        if n.x == gx and n.y == gy then
                            local img = sprites.npc
                            if img then 
                                love.graphics.setColor(1, 1, 1, 1)
                                love.graphics.draw(img, px - 16, py - 16, 0, Camera.SCALE, Camera.SCALE) 
                            else
                                love.graphics.setColor(0.2, 0.8, 1, 1)
                                love.graphics.circle("fill", px, py, 12)
                            end
                        end
                    end

                    -- 5. Inimigos
                    for _, e in ipairs(andar.inimigos or {}) do
                        if e.vivo and e.x == gx and e.y == gy then
                            local img = sprites[e.sprite] or sprites.slime
                            if img then 
                                love.graphics.setColor(1, 1, 1, 1)
                                love.graphics.draw(img, px - 16, py - 16, 0, Camera.SCALE, Camera.SCALE) 
                            else
                                love.graphics.setColor(0.85, 0.2, 0.2, 1)
                                love.graphics.circle("fill", px, py, 12)
                            end
                        end
                    end

                    -- 6. Herói com o sprite correspondente
                    if heroi and gx == heroi.x and gy == heroi.y and heroi.vivo then
                        local imgHeroi = sprites[heroi.sprite] or sprites.guerreiro_caucasiano or sprites.heroi
                        if imgHeroi then
                            love.graphics.setColor(1, 1, 1, 1)
                            love.graphics.draw(imgHeroi, px - 16, py - 16, 0, Camera.SCALE, Camera.SCALE)
                        else
                            love.graphics.setColor(0.2, 0.9, 0.2, 1)
                            love.graphics.circle("fill", px, py, 14)
                        end
                    end
                end
            end
        end
    end

    if Efeitos and Efeitos.draw then Efeitos.draw(Camera.gridToScreen) end
    love.graphics.pop()

    if HUD and HUD.draw then
        HUD.draw(heroi, andar, andares, andarAtual, logCombate, inventarioAberto)
    end

    -- Botão C / Ficha no HUD
    if estadoJogo == "jogo" and heroi then
        local temPontos = (heroi.pontosAtributo or 0) > 0
        love.graphics.setColor(temPontos and {0.9, 0.7, 0.1, 0.95} or {0.18, 0.22, 0.28, 0.9})
        love.graphics.rectangle("fill", 270, 118, 110, 27, 4, 4)
        love.graphics.setColor(temPontos and {1, 0.9, 0.3, 1} or {0.35, 0.45, 0.6, 1})
        love.graphics.rectangle("line", 270, 118, 110, 27, 4, 4)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.printf(temPontos and string.format("[C] Ficha (%d)", heroi.pontosAtributo) or "[C] Ficha", 270, 124, 110, "center")
    end

    if mensagemAcao then
        love.graphics.setColor(0.05, 0.08, 0.12, 0.92)
        love.graphics.rectangle("fill", w / 2 - 180, h - 80, 360, 38, 6, 6)
        love.graphics.setColor(0.3, 0.8, 1, 1)
        love.graphics.rectangle("line", w / 2 - 180, h - 80, 360, 38, 6, 6)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.printf(mensagemAcao, w / 2 - 170, h - 68, 340, "center")
    end

    if _G.AvisoLevelUp and _G.AvisoLevelUp.timer > 0 then
        local bw, bh = 560, 92
        local bx = math.floor((w - bw) * 0.5)
        local by = 48
        local alpha = math.min(1, _G.AvisoLevelUp.timer)

        love.graphics.setColor(0.04, 0.05, 0.08, 0.94 * alpha)
        love.graphics.rectangle("fill", bx, by, bw, bh, 8, 8)
        love.graphics.setColor(1, 0.85, 0.2, alpha)
        love.graphics.setLineWidth(2)
        love.graphics.rectangle("line", bx, by, bw, bh, 8, 8)
        love.graphics.setLineWidth(1)

        love.graphics.printf(_G.AvisoLevelUp.titulo, bx, by + 16, bw, "center")
        love.graphics.setColor(1, 1, 1, alpha)
        love.graphics.printf(_G.AvisoLevelUp.subtitulo, bx + 12, by + 42, bw - 24, "center")
    end

    -- PAINEL MODAL DA FICHA / DISTRIBUIÇÃO DE PONTOS
    if fichaAberta and heroi then
        local pw, ph = 460, 360
        local px, py = math.floor((w - pw) * 0.5), math.floor((h - ph) * 0.5)

        love.graphics.setColor(0, 0, 0, 0.75)
        love.graphics.rectangle("fill", 0, 0, w, h)

        love.graphics.setColor(0.10, 0.12, 0.16, 0.98)
        love.graphics.rectangle("fill", px, py, pw, ph, 8, 8)
        love.graphics.setColor(0.35, 0.45, 0.60, 1)
        love.graphics.rectangle("line", px, py, pw, ph, 8, 8)

        love.graphics.setColor(1, 0.85, 0.2, 1)
        love.graphics.printf("★ FICHA DO HERÓI & ATRIBUTOS ★", px, py + 18, pw, "center")

        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.printf(string.format("%s — Nível %d (%s)", heroi.nome, heroi.nivel, heroi.classe), px + 24, py + 50, pw - 48, "left")
        love.graphics.setColor(0.7, 0.75, 0.85, 1)
        love.graphics.printf(string.format("XP: %d / %d", heroi.xp, heroi.xpProximo), px + 24, py + 72, pw - 48, "left")

        local pts = heroi.pontosAtributo or 0
        love.graphics.setColor(pts > 0 and {0.3, 1, 0.4, 1} or {0.6, 0.6, 0.6, 1})
        love.graphics.printf(string.format("Pontos Disponíveis: %d", pts), px + 24, py + 94, pw - 48, "left")

        local atributos = {
            { nome = "Podanza", val = heroi.podanza, key = "podanza", desc = "Ataque físico e Dano/MP Mágico", y = py + 120, tecla = "[1]" },
            { nome = "Hazanza", val = heroi.hazanza, key = "hazanza", desc = "Velocidade, Evasão e Feats", y = py + 160, tecla = "[2]" },
            { nome = "Armanza", val = heroi.armanza, key = "armanza", desc = "Defesa e Vida Máxima (HP)", y = py + 200, tecla = "[3]" },
        }

        for _, at in ipairs(atributos) do
            love.graphics.setColor(0.16, 0.20, 0.26, 1)
            love.graphics.rectangle("fill", px + 24, at.y, pw - 48, 32, 4, 4)

            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.print(string.format("%s: %d", at.nome, at.val), px + 36, at.y + 8)

            love.graphics.setColor(0.65, 0.70, 0.80, 1)
            love.graphics.print(at.desc, px + 150, at.y + 9)

            if pts > 0 then
                love.graphics.setColor(0.2, 0.6, 0.3, 1)
                love.graphics.rectangle("fill", px + pw - 72, at.y + 4, 38, 24, 3, 3)
                love.graphics.setColor(1, 1, 1, 1)
                love.graphics.printf("+ " .. at.tecla, px + pw - 72, at.y + 9, 38, "center")
            end
        end

        love.graphics.setColor(0.85, 0.90, 0.95, 1)
        love.graphics.printf(string.format("Derivados: HP %d/%d  |  Mana: %d/%d  |  Feats: %d/%d", 
            heroi.hp, heroi.maxHp, heroi.mana or 0, heroi.maxMana or 0, heroi.feats or 0, heroi.maxFeats or 3), px + 24, py + 250, pw - 48, "center")

        love.graphics.setColor(0.25, 0.30, 0.38, 1)
        love.graphics.rectangle("fill", px + pw - 100, py + ph - 42, 76, 26, 4, 4)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.printf("Fechar [C]", px + pw - 100, py + ph - 36, 76, "center")
    end

    love.graphics.setColor(0.18, 0.42, 0.75, 0.95)
    love.graphics.rectangle("fill", w - 120, 14, 100, 30, 4, 4)
    love.graphics.setColor(0.4, 0.8, 1, 1)
    love.graphics.rectangle("line", w - 120, 14, 100, 30, 4, 4)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.printf("[F1] Ajuda", w - 120, 21, 100, "center")

    if Dialogos and Dialogos.draw then Dialogos.draw(w, h) end
    if Loja and Loja.draw then Loja.draw() end
    if Ajuda and Ajuda.draw then Ajuda.draw() end
end