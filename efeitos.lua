local Efeitos = {
    textos = {},
    flashes = {},
    particulas = {},
    shakeForca = 0,
    shakeTimer = 0
}

-- =========================================================================
-- CONTROLE DE TREMOR DE TELA (SHAKE)
-- =========================================================================
function Efeitos.shake(forca, duracao)
    Efeitos.shakeForca = forca or 5
    Efeitos.shakeTimer = duracao or 0.15
end

function Efeitos.getShakeOffset()
    if Efeitos.shakeTimer > 0 then
        local ox = (math.random() * 2 - 1) * Efeitos.shakeForca
        local oy = (math.random() * 2 - 1) * Efeitos.shakeForca
        return ox, oy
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

-- =========================================================================
-- POPUP DE TEXTO FLUTUANTE
-- =========================================================================
function Efeitos.texto(x, y, msg, cor)
    table.insert(Efeitos.textos, {
        x = x,
        y = y,
        msg = msg,
        cor = cor or { 1, 1, 1 },
        tempo = 0,
        duracao = 0.9,
        vy = -38
    })
end

-- =========================================================================
-- CLARÃO CIRCULAR (FLASH)
-- =========================================================================
function Efeitos.flash(x, y, cor, raioMax)
    table.insert(Efeitos.flashes, {
        x = x,
        y = y,
        cor = cor or { 1, 1, 1 },
        raioMax = raioMax or 45,
        tempo = 0,
        duracao = 0.35
    })
end

-- =========================================================================
-- GERADOR DE PARTÍCULAS ELEMENTAIS
-- =========================================================================
local function criarParticula(x, y, vx, vy, tam, cor, duracao, gravidade)
    return {
        x = x,
        y = y,
        vx = vx,
        vy = vy,
        tam = tam,
        cor = cor,
        tempo = 0,
        duracao = duracao or 0.5,
        gravidade = gravidade or 0
    }
end

function Efeitos.fogo(x, y)
    Efeitos.flash(x, y, { 1.0, 0.4, 0.1 }, 50)
    Efeitos.shake(4, 0.15)
    for _ = 1, 18 do
        local ang = math.random() * math.pi * 2
        local vel = math.random(60, 160)
        local vx = math.cos(ang) * vel
        local vy = math.sin(ang) * vel - 40
        local tam = math.random(3, 7)
        local tom = math.random()
        local cor = tom > 0.4 and { 1.0, 0.35 + tom * 0.4, 0.1 } or { 0.9, 0.15, 0.1 }
        table.insert(Efeitos.particulas, criarParticula(x, y, vx, vy, tam, cor, 0.45 + math.random() * 0.2, -30))
    end
end

function Efeitos.gelo(x, y)
    Efeitos.flash(x, y, { 0.4, 0.8, 1.0 }, 40)
    Efeitos.shake(3, 0.12)
    for _ = 1, 16 do
        local vx = (math.random() * 2 - 1) * math.random(40, 110)
        local vy = -math.random(30, 90)
        local tam = math.random(2, 5)
        local cor = math.random() > 0.3 and { 0.5, 0.85, 1.0 } or { 0.9, 0.95, 1.0 }
        table.insert(Efeitos.particulas, criarParticula(x, y, vx, vy, tam, cor, 0.5 + math.random() * 0.3, 140))
    end
end

function Efeitos.raio(x, y)
    Efeitos.flash(x, y, { 0.8, 0.9, 1.0 }, 65)
    Efeitos.shake(7, 0.20)
    for _ = 1, 22 do
        local ang = math.random() * math.pi * 2
        local vel = math.random(140, 260)
        local vx = math.cos(ang) * vel
        local vy = math.sin(ang) * vel
        local tam = math.random(2, 4)
        local cor = math.random() > 0.4 and { 0.3, 0.7, 1.0 } or { 1.0, 1.0, 1.0 }
        table.insert(Efeitos.particulas, criarParticula(x, y, vx, vy, tam, cor, 0.20 + math.random() * 0.15, 0))
    end
end

-- =========================================================================
-- LOOP DE ATUALIZAÇÃO (UPDATE)
-- =========================================================================
function Efeitos.update(dt)
    if Efeitos.shakeTimer > 0 then
        Efeitos.shakeTimer = Efeitos.shakeTimer - dt
    end

    for i = #Efeitos.textos, 1, -1 do
        local t = Efeitos.textos[i]
        t.tempo = t.tempo + dt
        t.y = t.y + t.vy * dt
        if t.tempo >= t.duracao then
            table.remove(Efeitos.textos, i)
        end
    end

    for i = #Efeitos.flashes, 1, -1 do
        local f = Efeitos.flashes[i]
        f.tempo = f.tempo + dt
        if f.tempo >= f.duracao then
            table.remove(Efeitos.flashes, i)
        end
    end

    for i = #Efeitos.particulas, 1, -1 do
        local p = Efeitos.particulas[i]
        p.tempo = p.tempo + dt
        p.vy = p.vy + (p.gravidade or 0) * dt
        p.x = p.x + p.vx * dt
        p.y = p.y + p.vy * dt
        if p.tempo >= p.duracao then
            table.remove(Efeitos.particulas, i)
        end
    end
end

-- =========================================================================
-- RENDERIZAÇÃO
-- =========================================================================
function Efeitos.draw()
    local r, g, b, a = love.graphics.getColor()

    for _, f in ipairs(Efeitos.flashes) do
        local prog = f.tempo / f.duracao
        local alpha = 1.0 - prog
        local raio = f.raioMax * (0.4 + 0.6 * prog)
        love.graphics.setColor(f.cor[1], f.cor[2], f.cor[3], alpha * 0.45)
        love.graphics.circle("fill", f.x, f.y, raio)
        love.graphics.setColor(1, 1, 1, alpha * 0.7)
        love.graphics.circle("line", f.x, f.y, raio)
    end

    for _, p in ipairs(Efeitos.particulas) do
        local alpha = 1.0 - (p.tempo / p.duracao)
        love.graphics.setColor(p.cor[1], p.cor[2], p.cor[3], alpha)
        love.graphics.rectangle("fill", p.x - p.tam / 2, p.y - p.tam / 2, p.tam, p.tam)
    end

    for _, t in ipairs(Efeitos.textos) do
        local alpha = 1.0 - (t.tempo / t.duracao)
        love.graphics.setColor(0, 0, 0, alpha)
        love.graphics.printf(t.msg, t.x - 79, t.y + 1, 160, "center")
        love.graphics.setColor(t.cor[1], t.cor[2], t.cor[3], alpha)
        love.graphics.printf(t.msg, t.x - 80, t.y, 160, "center")
    end

    love.graphics.setColor(r, g, b, a)
end

return Efeitos