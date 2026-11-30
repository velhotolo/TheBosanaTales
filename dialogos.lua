-- =========================================================================
-- DIALOGOS.LUA
-- =========================================================================
local Efeitos = require("efeitos")
local Dialogos = {hunter_prisioneiro = {
        start = {
            speaker = "Ranger Enjaulado",
            text = "Esses salteadores me emboscaram enquanto eu rastreava a torre. Se me soltar, minha pontaria é sua.",
            options = {
                { label = "1. [Podanza >= 3] Arrombar as cordas e recrutá-lo", reqPodanza = 3, action = "recrutar_hunter", next = "sucesso" },
                { label = "2. Deixá-lo aí por enquanto", next = nil }
            }
        },
        sucesso = {
            speaker = "Hunter",
            text = "Dívida paga com flechas. Vamos em frente.",
            options = { { label = "1. Bem-vindo ao grupo.", next = nil } }
        }
    }
}

   
    
    

local dialogoAtual = nil

function Dialogos.ativo()
    return dialogoAtual ~= nil
end

function Dialogos.fechar()
    dialogoAtual = nil
end

function Dialogos.abrir(npc, hero, addLog)
    dialogoAtual = {
        npc = npc or { nome = "Velho da Forja" },
        text = "Saudações, " .. ((hero and hero.nome) or "Herói") .. "! O bolor se aprofunda nos andares inferiores.",
        options = {
            {
                label = "[1] Pode me abençoar?",
                action = function()
                    if not npc.deuBencao then
                        npc.deuBencao = true
                        if hero and hero.recalcularDerivados then hero:recalcularDerivados(true) end
                        if hero and hero.inventario then
                            table.insert(hero.inventario, { nome = "Poção de Cura", tipo = "pocao", cura = 12 })
                        end
                        dialogoAtual.text = "Suas forças foram restauradas! Pegue esta poção."
                        if addLog then addLog("O Velho da Forja restaurou Vida, Mana e Feats!") end
                        if Efeitos and Efeitos.flash and hero then Efeitos.flash(hero.x, hero.y, { 0.4, 1, 0.6 }, 34) end
                    else
                        dialogoAtual.text = "A escada fica a sudeste. Boa sorte!"
                    end
                    dialogoAtual.options = {
                        { label = "[1] Até mais!", action = function() Dialogos.fechar() end }
                    }
                end
            },
            {
                label = "[2] Sair",
                action = function() Dialogos.fechar() end
            }
        }
    }
end

function Dialogos.keypressed(key)
    if not dialogoAtual then return end

    if key == "escape" or key == "space" or key == "return" then
        Dialogos.fechar()
        return
    end

    local idx = tonumber(key)
    if idx and dialogoAtual.options and dialogoAtual.options[idx] then
        dialogoAtual.options[idx].action()
    end
end

function Dialogos.draw()
    if not dialogoAtual then return end

    local w, h = love.graphics.getDimensions()
    local dw, dh = 640, 160
    local dx, dy = (w - dw) / 2, h - dh - 25

    -- Fundo escuro com borda roxa brilhante
    love.graphics.setColor(0.05, 0.06, 0.10, 0.98)
    love.graphics.rectangle("fill", dx, dy, dw, dh, 8, 8)

    love.graphics.setColor(0.65, 0.40, 0.95, 1)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", dx, dy, dw, dh, 8, 8)
    love.graphics.setLineWidth(1)

    -- Nome do NPC
    love.graphics.setColor(1, 0.85, 0.30, 1)
    love.graphics.print(dialogoAtual.npc.nome or "NPC", dx + 20, dy + 15)

    -- Mensagem
    love.graphics.setColor(0.95, 0.95, 0.95, 1)
    love.graphics.printf(dialogoAtual.text or "", dx + 20, dy + 42, dw - 40, "left")

    -- Opções de resposta
    for i, op in ipairs(dialogoAtual.options or {}) do
        love.graphics.setColor(0.40, 0.90, 1, 1)
        love.graphics.print(op.label, dx + 20, dy + 95 + (i - 1) * 26)
    end

    -- Reset de cor para não afetar outros draws
    love.graphics.setColor(1, 1, 1, 1)
end
-- Compatibilidade com chamadas em inglês no main.lua
Dialogos.open  = Dialogos.abrir
Dialogos.close = Dialogos.fechar
return Dialogos