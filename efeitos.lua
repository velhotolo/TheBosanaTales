-- =========================================================================
-- EFEITOS.LUA — Floating text (world or screen), Flashes, Particles, Screen Shake
-- =========================================================================
local Efeitos = {
    textos = {},
    flashes = {},
    particulas = {},
    shakeForca = 0,
    shakeTimer = 0
}

local Camera = require("camera")
local fonteDano = nil

function Efeitos.shake(forca, duracao)
    Efeitos.shakeForca = math.max(Efeitos.shakeForca or 0, forca or 10)
    Efeitos.shakeTimer = math.max(Efeitos.shakeTimer or 0, duracao or 0.15)
end

function Efeitos.getShakeOffset()
    if Efeitos.shakeTimer > 0 then
        return math.floor((math.random() * 2 - 1) * Efeitos.shakeForca),
        math.floor((math.random() * 2 - 1) * Efeitos.shakeForca)
    end
    return 0, 0
end

function Efeitos.limpar()
    Efeitos.textos = {}
    Efeitos.flashes = {}
    Efeitos.particulas = {}
    Efeitos.shakeForca = 0
    Efeitos.shakeTimer = 0
end

function Efeitos.texto(x, y, msg, cor, noGrid, ehDano)
    if noGrid == nil then noGrid = (x <= 40 and y <= 40) end
    table.insert(Efeitos.textos, {
        x = x, y = y, noGrid = noGrid,
        msg = tostring(msg or ""), cor = cor or { 1, 1, 1 },
        ehDano = ehDano or false,
        tempo = 0,
        duracao = ehDano and 2.2 or 1.45,
        vy = ehDano and -20 or -28,
        offY = 0
    })
end

function Efeitos.dano(x, y, valor, critico, corCustom, noGrid)
    local txt = (type(valor) == "number") and ("-" .. tostring(math.floor(valor))) or tostring(valor)
    local cor = corCustom or (critico and { 1.0, 0.92, 0.25 } or { 1.0, 0.28, 0.24 })
    Efeitos.texto(x, y, txt, cor, noGrid, true)
    Efeitos.spawnPixelBurst(x, y, cor, critico and 16 or 10, 95, noGrid)
end

function Efeitos.flash(x, y, cor, raioMax, noGrid)
    if noGrid == nil then noGrid = (x <= 40 and y <= 40) end
    table.insert(Efeitos.flashes, {
        x = x, y = y, noGrid = noGrid,
        cor = cor or { 1, 1, 1 }, raioMax = raioMax or 45,
        tempo = 0, duracao = 0.35
    })
end

function Efeitos.spawnPixelBurst(x, y, cor, qtd, velocidade, noGrid)
    local sx, sy = x, y
    if noGrid == nil then noGrid = (x <= 40 and y <= 40) end
    if noGrid then
        sx, sy = Camera.gridToScreen(x, y)
        sy = sy - 16
    end
    qtd = qtd or 12
    velocidade = velocidade or 110
    for _ = 1, qtd do
        local ang = math.random() * math.pi * 2
        local spd = (0.35 + math.random() * 0.85) * velocidade
        table.insert(Efeitos.particulas, {
            x = sx, y = sy,
            vx = math.cos(ang) * spd,
            vy = math.sin(ang) * spd - 35,
            gravidade = 160,
            tam = math.random(4, 9),
            cor = cor or { 1, 0.85, 0.3 },
            tempo = 0,
            duracao = 0.32 + math.random() * 0.28
        })
    end
end

function Efeitos.fogoPixelado(x, y, noGrid)
    local sx, sy = x, y
    if noGrid == nil then noGrid = (x <= 40 and y <= 40) end
    if noGrid then
        sx, sy = Camera.gridToScreen(x, y)
        sy = sy - 14
    end
    Efeitos.flash(sx, sy, { 1.0, 0.42, 0.12 }, 52, false)
    Efeitos.shake(5, 0.22)
    local pal = {
        { 1.0, 0.92, 0.30 },
        { 1.0, 0.55, 0.12 },
        { 0.92, 0.20, 0.08 },
        { 0.35, 0.12, 0.08 },
    }
    for _ = 1, 24 do
        local cor = pal[math.random(#pal)]
        table.insert(Efeitos.particulas, {
            x = sx + math.random(-22, 22),
            y = sy + math.random(-12, 14),
            vx = math.random(-55, 55),
            vy = -math.random(65, 165),
            gravidade = -40,
            tam = math.random(5, 10),
            cor = cor,
            tempo = 0,
            duracao = 0.35 + math.random() * 0.35
        })
    end
end

function Efeitos.geloPixelado(x, y, noGrid)
    local sx, sy = x, y
    if noGrid == nil then noGrid = (x <= 40 and y <= 40) end
    if noGrid then
        sx, sy = Camera.gridToScreen(x, y)
        sy = sy - 14
    end
    Efeitos.flash(sx, sy, { 0.45, 0.88, 1.0 }, 48, false)
    Efeitos.shake(4, 0.18)
    local pal = {
        { 0.88, 0.98, 1.0 },
        { 0.42, 0.86, 1.0 },
        { 0.20, 0.58, 0.95 },
        { 0.65, 0.85, 1.0 },
    }
    for _ = 1, 22 do
        local cor = pal[math.random(#pal)]
        local ang = math.random() * math.pi * 2
        local spd = math.random(35, 115)
        table.insert(Efeitos.particulas, {
            x = sx + math.random(-18, 18),
            y = sy + math.random(-14, 10),
            vx = math.cos(ang) * spd,
            vy = math.sin(ang) * spd - 20,
            gravidade = 95,
            tam = math.random(4, 9),
            cor = cor,
            tempo = 0,
            duracao = 0.38 + math.random() * 0.32
        })
    end
end

function Efeitos.update(dt)
    if Efeitos.shakeTimer > 0 then
        Efeitos.shakeTimer = math.max(0, Efeitos.shakeTimer - dt)
        if Efeitos.shakeTimer == 0 then Efeitos.shakeForca = 0 end
    end
    for i = #Efeitos.textos, 1, -1 do
        local t = Efeitos.textos[i]
        t.tempo = t.tempo + dt
        t.offY = t.offY + t.vy * dt
        if t.tempo >= t.duracao then table.remove(Efeitos.textos, i) end
    end
    for i = #Efeitos.flashes, 1, -1 do
        local f = Efeitos.flashes[i]
        f.tempo = f.tempo + dt
        if f.tempo >= f.duracao then table.remove(Efeitos.flashes, i) end
    end
    for i = #Efeitos.particulas, 1, -1 do
        local p = Efeitos.particulas[i]
        p.tempo = p.tempo + dt
        p.vy = p.vy + (p.gravidade or 0) * dt
        p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
        if p.tempo >= p.duracao then table.remove(Efeitos.particulas, i) end
    end
end

function Efeitos.draw(gridToScreen)
    if not fonteDano then
        if love.filesystem.getInfo("assets/fonte.ttf") then
            fonteDano = love.graphics.newFont("assets/fonte.ttf", 28)
        else
            fonteDano = love.graphics.newFont(28)
        end
    end
    local fonteAntiga = love.graphics.getFont()
    local r, g, b, a = love.graphics.getColor()

    for _, f in ipairs(Efeitos.flashes) do
        local sx, sy = f.x, f.y
        if f.noGrid and gridToScreen then sx, sy = gridToScreen(f.x, f.y) end
        local prog = f.tempo / f.duracao
        local alpha = 1.0 - prog
        local raio = f.raioMax * (0.4 + 0.6 * prog)
        love.graphics.setColor(f.cor[1], f.cor[2], f.cor[3], alpha * 0.45)
        love.graphics.circle("fill", sx, sy, raio)
        love.graphics.setColor(1, 1, 1, alpha * 0.7)
        love.graphics.circle("line", sx, sy, raio)
    end
    for _, p in ipairs(Efeitos.particulas) do
        local alpha = 1.0 - (p.tempo / p.duracao)
        love.graphics.setColor(p.cor[1], p.cor[2], p.cor[3], alpha)
        love.graphics.rectangle("fill", math.floor(p.x - p.tam / 2), math.floor(p.y - p.tam / 2), p.tam, p.tam)
    end
    for _, t in ipairs(Efeitos.textos) do
        local sx, sy = t.x, t.y
        if t.noGrid and gridToScreen then sx, sy = gridToScreen(t.x, t.y) end
        sy = sy + t.offY - 24
        local prog = t.tempo / t.duracao
        local alpha = (prog < 0.60) and 1.0 or (1.0 - (prog - 0.60) / 0.40)
        if t.ehDano then
            love.graphics.setFont(fonteDano)
        elseif fonteAntiga then
            love.graphics.setFont(fonteAntiga)
        end
        love.graphics.setColor(0, 0, 0, alpha)
        love.graphics.printf(t.msg, sx - 112, sy + 2, 224, "center")
        love.graphics.printf(t.msg, sx - 108, sy + 2, 224, "center")
        love.graphics.printf(t.msg, sx - 110, sy - 1, 224, "center")
        love.graphics.setColor(t.cor[1], t.cor[2], t.cor[3], alpha)
        love.graphics.printf(t.msg, sx - 110, sy, 224, "center")
    end

    if fonteAntiga then love.graphics.setFont(fonteAntiga) end
    love.graphics.setColor(r, g, b, a)
end

return Efeitos
