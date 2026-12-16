-- =========================================================================
-- UI_WIZARDRY.LUA — Identidade Visual Clássica Wizardry (Molduras chanfradas,
--                   pergaminho, ouro, sombra projetada e botões retrô)
-- =========================================================================
local UI = {}

UI.PALETA = {
    fundo        = { 0.06, 0.05, 0.07 },
    painel       = { 0.14, 0.13, 0.16, 0.96 },
    painelEscuro = { 0.09, 0.08, 0.11, 0.97 },
    painelSlot   = { 0.18, 0.17, 0.21, 0.96 },
    ouro         = { 0.92, 0.78, 0.34 },
    ouroBrilho   = { 1.00, 0.88, 0.42 },
    pergaminho   = { 0.92, 0.89, 0.80 },
    cinza        = { 0.65, 0.63, 0.60 },
    cinzaDesat   = { 0.38, 0.37, 0.40 },
    verdeOk      = { 0.42, 0.82, 0.44 },
    vermelhoErro = { 0.86, 0.32, 0.28 },
    magia        = { 0.72, 0.52, 0.92 },
    ciano        = { 0.45, 0.88, 0.96 },
    btnJogar     = { 0.18, 0.36, 0.22 },
    btnCriar     = { 0.18, 0.28, 0.46 },
    btnEscolher  = { 0.36, 0.20, 0.28 },
    btnVoltar    = { 0.34, 0.16, 0.16 },
    btnNeutro    = { 0.20, 0.19, 0.23 },
    btnOuro      = { 0.46, 0.34, 0.14 },
}

function UI.printSombra(texto, x, y, limite, alinhamento, cor)
    x, y = math.floor(x), math.floor(y)
    local r, g, b, a = love.graphics.getColor()
    love.graphics.setColor(0, 0, 0, 0.92)
    if limite then
        love.graphics.printf(texto, x + 2, y + 2, limite, alinhamento or "left")
        love.graphics.setColor(cor or UI.PALETA.pergaminho)
        love.graphics.printf(texto, x, y, limite, alinhamento or "left")
    else
        love.graphics.print(texto, x + 2, y + 2)
        love.graphics.setColor(cor or UI.PALETA.pergaminho)
        love.graphics.print(texto, x, y)
    end
    love.graphics.setColor(r, g, b, a)
end

function UI.painel(x, y, w, h, corFundo, bordaOuro)
    x, y, w, h = math.floor(x), math.floor(y), math.floor(w), math.floor(h)
    local r, g, b, a = love.graphics.getColor()
    -- Sombra projetada
    love.graphics.setColor(0, 0, 0, 0.72)
    love.graphics.rectangle("fill", x + 4, y + 4, w, h)
    -- Corpo do painel
    love.graphics.setColor(corFundo or UI.PALETA.painel)
    love.graphics.rectangle("fill", x, y, w, h)
    -- Chanfro claro (topo e esquerda)
    love.graphics.setColor(bordaOuro and { 0.76, 0.64, 0.32 } or { 0.50, 0.45, 0.36 })
    love.graphics.rectangle("fill", x + 2, y + 2, w - 4, 2)
    love.graphics.rectangle("fill", x + 2, y + 2, 2, h - 4)
    -- Chanfro escuro (base e direita)
    love.graphics.setColor(0.04, 0.03, 0.05)
    love.graphics.rectangle("fill", x + 2, y + h - 4, w - 4, 2)
    love.graphics.rectangle("fill", x + w - 4, y + 2, 2, h - 4)
    -- Contorno externo fino
    love.graphics.setColor(0.02, 0.02, 0.03)
    love.graphics.rectangle("line", x, y, w, h)
    love.graphics.setColor(r, g, b, a)
end

function UI.botao(x, y, w, h, label, cor, hover, desabilitado, align)
    x, y, w, h = math.floor(x), math.floor(y), math.floor(w), math.floor(h)
    if hover == nil and not desabilitado then
        local mx, my = love.mouse.getPosition()
        hover = (mx >= x and mx <= x + w and my >= y and my <= y + h)
    end
    local base = desabilitado and { 0.14, 0.14, 0.16 } or (cor or UI.PALETA.btnNeutro)
    local r, g, b = base[1], base[2], base[3]
    if hover and not desabilitado then
        r, g, b = math.min(1, r + 0.10), math.min(1, g + 0.10), math.min(1, b + 0.10)
    end

    love.graphics.setColor(0, 0, 0, 0.65)
    love.graphics.rectangle("fill", x + 2, y + 2, w, h)
    love.graphics.setColor(r, g, b, 1)
    love.graphics.rectangle("fill", x, y, w, h)

    -- Chanfro retrô do botão
    love.graphics.setColor(desabilitado and { 0.25, 0.25, 0.28 } or (hover and UI.PALETA.ouro or { 0.52, 0.47, 0.38 }))
    love.graphics.rectangle("fill", x + 1, y + 1, w - 2, 1)
    love.graphics.rectangle("fill", x + 1, y + 1, 1, h - 2)
    love.graphics.setColor(0.04, 0.04, 0.05)
    love.graphics.rectangle("fill", x + 1, y + h - 2, w - 2, 1)
    love.graphics.rectangle("fill", x + w - 2, y + 1, 1, h - 2)
    love.graphics.setColor(hover and not desabilitado and UI.PALETA.ouro or { 0.35, 0.32, 0.28 })
    love.graphics.rectangle("line", x, y, w, h)

    local corTexto = desabilitado and UI.PALETA.cinzaDesat or (hover and UI.PALETA.ouro or UI.PALETA.pergaminho)
    local fh = love.graphics.getFont():getHeight()
    UI.printSombra(label or "", x + 6, y + math.floor((h - fh) / 2), w - 12, align or "center", corTexto)
end

function UI.barra(x, y, w, h, atual, maximo, corPreenchimento)
    x, y, w, h = math.floor(x), math.floor(y), math.floor(w), math.floor(h)
    love.graphics.setColor(0.06, 0.05, 0.07, 0.95)
    love.graphics.rectangle("fill", x, y, w, h)
    local pct = math.max(0, math.min(1, (atual or 0) / math.max(1, maximo or 1)))
    if pct > 0 then
        love.graphics.setColor(corPreenchimento)
        love.graphics.rectangle("fill", x + 1, y + 1, math.max(1, math.floor((w - 2) * pct)), h - 2)
    end
    love.graphics.setColor(0.45, 0.40, 0.32)
    love.graphics.rectangle("line", x, y, w, h)
end

return UI
