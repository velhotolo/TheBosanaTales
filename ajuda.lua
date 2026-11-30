-- =========================================================================
-- AJUDA.LUA — Manual Interativo e Tutorial do Sistema Bosano
-- =========================================================================
local Ajuda = {}

local ativo = false
local abaAtual = 1

local ABAS = {
    { id = 1, titulo = "1. Controles & Mapa" },
    { id = 2, titulo = "2. Combate & Dados" },
    { id = 3, titulo = "3. Feats & Magia" },
    { id = 4, titulo = "4. Itens & Lojas" }
}

function Ajuda.toggle()
    ativo = not ativo
end

function Ajuda.abrir()
    ativo = true
end

function Ajuda.fechar()
    ativo = false
end

function Ajuda.estaAtivo()
    return ativo
end

function Ajuda.keypressed(key)
    if not ativo then return false end

    if key == "escape" or key == "f1" or key == "h" then
        ativo = false
        return true
    elseif key == "tab" or key == "right" then
        abaAtual = (abaAtual % #ABAS) + 1
        return true
    elseif key == "left" then
        abaAtual = abaAtual - 1
        if abaAtual < 1 then abaAtual = #ABAS end
        return true
    elseif key == "1" then abaAtual = 1; return true
    elseif key == "2" then abaAtual = 2; return true
    elseif key == "3" then abaAtual = 3; return true
    elseif key == "4" then abaAtual = 4; return true
    end

    return true
end

function Ajuda.mousepressed(mx, my, button)
    if not ativo or button ~= 1 then return false end

    local w, h = love.graphics.getDimensions()
    local pw, ph = 680, 480
    local px = (w - pw) / 2
    local py = (h - ph) / 2

    -- Botão Fechar [X]
    if mx >= px + pw - 42 and mx <= px + pw - 12 and my >= py + 12 and my <= py + 40 then
        ativo = false
        return true
    end

    -- Abas superiores
    local tabW = (pw - 40) / #ABAS
    for i = 1, #ABAS do
        local tx = px + 20 + (i - 1) * tabW
        if mx >= tx and mx <= tx + tabW - 4 and my >= py + 55 and my <= py + 85 then
            abaAtual = i
            return true
        end
    end

    return true
end

function Ajuda.draw()
    if not ativo then return end

    local w, h = love.graphics.getDimensions()
    local pw, ph = 680, 480
    local px = (w - pw) / 2
    local py = (h - ph) / 2

    -- Cortina de fundo
    love.graphics.setColor(0, 0, 0, 0.78)
    love.graphics.rectangle("fill", 0, 0, w, h)

    -- Janela Principal
    love.graphics.setColor(0.08, 0.10, 0.14, 0.98)
    love.graphics.rectangle("fill", px, py, pw, ph, 8, 8)
    love.graphics.setColor(0.35, 0.65, 0.85, 1.0)
    love.graphics.rectangle("line", px, py, pw, ph, 8, 8)

    -- Cabeçalho
    love.graphics.setColor(1, 0.85, 0.25, 1)
    love.graphics.printf("MANUAL DO AVENTUREIRO — SISTEMA BOSANO", px + 20, py + 16, pw - 70, "left")

    -- Botão [X] Fechar
    love.graphics.setColor(0.85, 0.20, 0.20, 1)
    love.graphics.rectangle("fill", px + pw - 40, py + 14, 28, 26, 4, 4)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.printf("X", px + pw - 40, py + 18, 28, "center")

    -- Botões das Abas
    local tabW = (pw - 40) / #ABAS
    for i, aba in ipairs(ABAS) do
        local tx = px + 20 + (i - 1) * tabW
        local selecionada = (abaAtual == i)

        if selecionada then
            love.graphics.setColor(0.20, 0.45, 0.75, 1)
        else
            love.graphics.setColor(0.12, 0.15, 0.20, 0.9)
        end
        love.graphics.rectangle("fill", tx, py + 55, tabW - 4, 30, 4, 4)

        love.graphics.setColor(selecionada and 1 or 0.6, selecionada and 1 or 0.6, selecionada and 1 or 0.6, 1)
        love.graphics.printf(aba.titulo, tx, py + 62, tabW - 4, "center")
    end

    -- Caixa de Conteúdo da Aba
    local cx = px + 20
    local cy = py + 95
    local cw = pw - 40
    local ch = ph - 145

    love.graphics.setColor(0.05, 0.06, 0.09, 0.95)
    love.graphics.rectangle("fill", cx, cy, cw, ch, 6, 6)
    love.graphics.setColor(0.20, 0.25, 0.32, 1)
    love.graphics.rectangle("line", cx, cy, cw, ch, 6, 6)

    love.graphics.setColor(0.9, 0.95, 1.0, 1)

    -- CONTEÚDO DAS ABAS
    if abaAtual == 1 then
        local t = {
            "MOVIMENTAÇÃO E EXPLORAÇÃO",
            "• [W, A, S, D] ou Setas: Movimenta o herói pelas coordenadas do losango isométrico.",
            "• [Clique do Mouse]: Também movimenta se clicar na casa vizinha ao personagem.",
            "• [ESPAÇO] ou [E]: Interage com Mercadores/NPCs adjacentes e abre Baús de tesouro.",
            "• [ESCADA v]: Pise na escada do mapa para avançar ao andar seguinte (do 1 ao 36).",
            "",
            "GERENCIAMENTO E ATALHOS",
            "• [I] ou [MOCHILA]: Abre/fecha o inventário expandido na lateral direita.",
            "• [1 a 12]: Atalho rápido no teclado para consumir poções ou equipar armas da barra.",
            "• [F5]: Salva a aventura imediatamente no disco rígido.",
            "• [F9]: Carrega o último save gravado.",
            "• [F1] ou [H]: Abre e fecha este manual a qualquer momento."
        }
        for idx, linha in ipairs(t) do
            if idx == 1 or idx == 7 then love.graphics.setColor(1, 0.85, 0.3, 1)
            else love.graphics.setColor(0.85, 0.90, 0.95, 1) end
            love.graphics.printf(linha, cx + 16, cy + 14 + (idx - 1) * 20, cw - 32, "left")
        end

    elseif abaAtual == 2 then
        local t = {
            "MECÂNICA DE ROLAGEM DE DADOS",
            "• Ataque Físico: Rola 1d6 (base) + PODANZA (POD) do herói + Bônus da Arma equipada.",
            "• Defesa: Rola 1d6 (base) + ARMANZA (ARM) do defensor + Bônus da Armadura.",
            "• Resolução de Dano: Dano = Total do Ataque - Total da Defesa (mínimo 0).",
            "",
            "LIMITES DE DADOS E CHEFES",
            "• Teto Mortal (Máximo 3d6): Jogadores e monstros comuns nunca ultrapassam 3 dados",
            "  na rolagem, somando itens, armas e habilidades.",
            "• Chefes Ilimitados: Chefes (andares 3, 6, 9... e 36) NÃO possuem teto de dados!",
            "  Eles podem rolar 4d6, 5d6 ou mais dependendo da sua fúria.",
            "",
            "FUGA DE COMBATE",
            "• Opção [4] Fugir depende do atributo HAZANZA (HAZ).",
            "• Criaturas Chefe NUNCA permitem fuga da batalha!"
        }
        for idx, linha in ipairs(t) do
            if idx == 1 or idx == 5 or idx == 11 then love.graphics.setColor(1, 0.85, 0.3, 1)
            else love.graphics.setColor(0.85, 0.90, 0.95, 1) end
            love.graphics.printf(linha, cx + 16, cy + 14 + (idx - 1) * 20, cw - 32, "left")
        end

    elseif abaAtual == 3 then
        local t = {
            "O QUE SÃO FEATS (PROEZAS HEROICAS)?",
            "• Cada herói possui pontos de Feat por andar (ex: 2/2, 4/4).",
            "• Na batalha, selecione [2] Atacar com Feat para queimar 1 ponto e somar +1d6 no ataque!",
            "• O bônus respeita o teto de 3d6 para mortais. Use contra inimigos de alta armadura.",
            "• Todos os pontos de Feat são TOTALMENTE recuperados ao descer para o próximo andar.",
            "",
            "RESTRIÇÃO DE CLASSES E MAGIA",
            "• Conjuradores (Magos): Têm afinidade arcana e gastam Mana (MP) no menu [3] Magias.",
            "• Bárbaros e Guerreiros: Classes marciais puras NÃO conjuram feitiços.",
            "• Se um bárbaro tentar acessar magia, a opção estará bloqueada com a mensagem:",
            "  'Sem Magia — confie no seu aço!'. Sua força reside no machado, armadura e nos Feats."
        }
        for idx, linha in ipairs(t) do
            if idx == 1 or idx == 6 then love.graphics.setColor(1, 0.85, 0.3, 1)
            else love.graphics.setColor(0.85, 0.90, 0.95, 1) end
            love.graphics.printf(linha, cx + 16, cy + 14 + (idx - 1) * 20, cw - 32, "left")
        end

    elseif abaAtual == 4 then
        local t = {
            "MERCADORES E PROGRESSÃO (17 LOJAS)",
            "• Há 17 Mercadores temáticos espalhados do Piso 1 ao 35 (Ruínas, Esgoto, Lava, Cripta...).",
            "• Aproxime-se e pressione [ESPAÇO] ou [E] para abrir a loja e comprar com Ouro.",
            "• O poder do equipamento sobe por Ato: Madeira/Pedra (+1), Bronze/Ferro (+2), Aço/Prata (+3)",
            "  e Titânio/Adamante (+4).",
            "",
            "EQUIPAMENTOS BOSANOS LENDÁRIOS",
            "• O teto padrão é +4, mas as raríssimas Armas Bosanas concedem impressionantes +6 de dano!",
            "",
            "POÇÕES ESPECIAIS DO SISTEMA",
            "• Poção de Podanza: Ferve o sangue do guerreiro, concedendo +5 POD por 3 turnos.",
            "• Poção de Armanza: Cria uma película de pedra mágica que absorve 5 de dano por 3 turnos.",
            "• DaliBosilBosana: Poção suprema que regenera 100% da vida máxima do personagem."
        }
        for idx, linha in ipairs(t) do
            if idx == 1 or idx == 7 or idx == 9 then love.graphics.setColor(1, 0.85, 0.3, 1)
            else love.graphics.setColor(0.85, 0.90, 0.95, 1) end
            love.graphics.printf(linha, cx + 16, cy + 14 + (idx - 1) * 20, cw - 32, "left")
        end
    end

    -- Rodapé explicativo
    love.graphics.setColor(0.6, 0.65, 0.7, 1)
    love.graphics.printf("[TAB / 1-4] Alternar Abas   |   [F1 / H / ESC] Fechar Manual", px + 20, py + ph - 35, pw - 40, "center")
end

return Ajuda