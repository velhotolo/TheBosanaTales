-- =========================================================================
-- AJUDA.LUA — Manual Interativo do Aventureiro (The Bosana Tales 24x24)
-- =========================================================================
local Ajuda = {}
local ativo = false
local abaAtual = 1

local ABAS = {
    { id = 1, titulo = "1. Vila & Controles" },
    { id = 2, titulo = "2. Combate & Dados" },
    { id = 3, titulo = "3. Feats & Magia" },
    { id = 4, titulo = "4. Itens, Anéis & Buffs" },
}

function Ajuda.toggle() ativo = not ativo end
function Ajuda.abrir() ativo = true end
function Ajuda.fechar() ativo = false end
function Ajuda.estaAtivo() return ativo end

function Ajuda.keypressed(key)
    if not ativo then return false end
    if key == "escape" or key == "f1" or key == "h" then ativo = false; return true
    elseif key == "tab" or key == "right" then abaAtual = (abaAtual % #ABAS) + 1; return true
    elseif key == "left" then abaAtual = ((abaAtual - 2) % #ABAS) + 1; return true
    elseif tonumber(key) and ABAS[tonumber(key)] then abaAtual = tonumber(key); return true end
    return true
end

function Ajuda.mousepressed(mx, my, button)
    if not ativo or button ~= 1 then return false end
    local w, h = love.graphics.getDimensions()
    local pw, ph = 700, 470
    local px, py = (w - pw) / 2, (h - ph) / 2
    if mx >= px + pw - 42 and mx <= px + pw - 12 and my >= py + 12 and my <= py + 40 then
        ativo = false; return true
    end
    local tabW = (pw - 40) / #ABAS
    for i = 1, #ABAS do
        local tx = px + 20 + (i - 1) * tabW
        if mx >= tx and mx <= tx + tabW - 4 and my >= py + 54 and my <= py + 84 then
            abaAtual = i; return true
        end
    end
    return true
end

function Ajuda.draw()
    if not ativo then return end
    local UI = require("ui_wizardry")
    local P = UI.PALETA
    local w, h = love.graphics.getDimensions()
    local pw, ph = 700, 470
    local px, py = (w - pw) / 2, (h - ph) / 2

    love.graphics.setColor(0, 0, 0, 0.78)
    love.graphics.rectangle("fill", 0, 0, w, h)
    UI.painel(px, py, pw, ph, P.painelEscuro, true)

    UI.printSombra("MANUAL DO AVENTUREIRO — THE BOSANA TALES", px + 20, py + 16, nil, nil, P.ouro)
    UI.botao(px + pw - 40, py + 14, 28, 26, "X", P.btnVoltar)

    local tabW = (pw - 40) / #ABAS
    for i, aba in ipairs(ABAS) do
        local tx = px + 20 + (i - 1) * tabW
        local sel = (abaAtual == i)
        UI.botao(tx, py + 54, tabW - 4, 30, aba.titulo, sel and P.btnCriar or P.btnNeutro)
    end

    local cx, cy, cw, ch = px + 20, py + 94, pw - 40, ph - 140
    UI.painel(cx, cy, cw, ch, { 0.08, 0.07, 0.10, 0.96 }, false)

    local conteudos = {
        [1] = {
            "VILA DE PEASANTBULIL (ANDAR 0)",
            "• Você começa na vila! Fale com o Velhinho de Preto perto da fonte central.",
            "• Visite as 3 lojas: Armas (noroeste), Armaduras & Anéis (nordeste) e Poções (sudoeste).",
            "• Interaja com a Fonte [E / ESPAÇO] para restaurar 100% de HP, Mana e Feats grátis.",
            "• Siga pela estrada a sudeste para entrar nas Ruínas de Peasantbulil.",
            "",
            "CONTROLES PRINCIPAIS",
            "• [WASD / Setas] ou Clique vizinho: Movimenta no mapa isométrico.",
            "• [E / ESPAÇO / ENTER]: Falar com NPCs, abrir Lojas, beber da Fonte e pegar itens.",
            "• [I]: Abre/fecha a Mochila (14 slots)  |  [C]: Abre Corpo, Equipamentos & Atributos.",
            "• Arraste itens da mochila ou do corpo para fora da janela para jogar no chão.",
            "• [F5] Salvar  |  [F9] Carregar  |  [F1 / H] Ajuda"
        },
        [2] = {
            "SISTEMA DE DADOS (D6)",
            "• Ataque: 1d6 + PODANZA + Bônus da Arma (+ Buffs de Podanza/Fúria).",
            "• Defesa: 1d6 + ARMANZA + Defesa da Armadura (+ Escudos/Absorção).",
            "• Dano mínimo de acerto: 1 (reduzido por Resistência e Escudos).",
            "",
            "TETO DE DADOS & CHEFES",
            "• Heróis e monstros comuns têm teto de 3d6 por rolagem.",
            "• Chefes NÃO têm teto de 3d6 e não permitem fuga!",
            "• Inimigos derrotados concedem XP, Ouro e chances de Espólio (armas, anéis, poções)."
        },
        [3] = {
            "FEATS & MAGIAS",
            "• Em batalha, [2] Feat gasta 1 ponto de Feat para somar +1d6 ao ataque.",
            "• Seus Feats são totalmente recuperados na Fonte da Vila ou ao descer escadas.",
            "• Magos (ou heróis com a vantagem Mago) desbloqueiam 16 magias do Nv. 1 ao 20.",
            "• Magias de área (Nuvem, Tentacolayn, Blizzardayn, Meteorayn) atingem TODO o bando!",
            "• Use [4] Poções & Buffs durante a batalha para se curar ou ativar bônus temporários."
        },
        [4] = {
            "ARMAS, ARMADURAS, ANÉIS, POÇÕES & BUFFS",
            "• Equipamentos: você possui 3 slots ativos — Arma, Armadura e Anel!",
            "• Anéis dão bônus passivos permanentes enquanto equipados (+POD, +HAZ, +ARM, +HP, +Regen).",
            "• Poções de Buff (Podanza, Armanza, Fúria, Pedra de Amolar, Óleo de Regeneração)",
            "  duram vários turnos em combate e são exibidas abaixo do seu herói na arena.",
            "• Você pode vender itens da mochila ou equipados por 1/3 do valor nos mercadores."
        }
    }

    for idx, linha in ipairs(conteudos[abaAtual]) do
        local ehTitulo = (linha == linha:upper() and #linha > 3)
        UI.printSombra(linha, cx + 16, cy + 14 + (idx - 1) * 21, cw - 32, "left", ehTitulo and P.ouro or P.pergaminho)
    end

    UI.printSombra("[TAB / 1-4] Alternar Abas   |   [F1 / H / ESC] Fechar", px + 20, py + ph - 32, pw - 40, "center", P.cinza)
    love.graphics.setColor(1, 1, 1, 1)
end

return Ajuda
