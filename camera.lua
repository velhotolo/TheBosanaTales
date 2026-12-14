-- =========================================================================
-- CAMERA.LUA — Projeção Isométrica 2:1 (Tiles 24x12 em escala 3x = 72x36)
-- =========================================================================
local Camera = {}

Camera.SCALE  = 3
Camera.TILE_W = 24 * Camera.SCALE -- 72px
Camera.TILE_H = 12 * Camera.SCALE -- 36px

Camera.x = 0
Camera.y = 0

function Camera.gridToScreen(gx, gy)
    return Camera.x + (gx - gy) * (Camera.TILE_W / 2),
           Camera.y + (gx + gy) * (Camera.TILE_H / 2)
end

function Camera.screenToGrid(mx, my)
    local dx = mx - Camera.x
    local dy = my - Camera.y
    local hw = Camera.TILE_W / 2
    local hh = Camera.TILE_H / 2
    -- Compensa o deslocamento vertical do centro do losango (+hh)
    local dyCentro = dy - hh
    local gx = math.floor((dx / hw + dyCentro / hh) / 2 + 0.5)
    local gy = math.floor((dyCentro / hh - dx / hw) / 2 + 0.5)
    return gx, gy
end

local function alvoCamera(alvoX, alvoY)
    local w, h = love.graphics.getDimensions()
    local hw = Camera.TILE_W / 2
    local hh = Camera.TILE_H / 2
    local ax = alvoX or 7
    local ay = alvoY or 6
    local isoX = (ax - ay) * hw
    local isoY = (ax + ay) * hh
    -- Centraliza o herói no meio da área livre (levando em conta HUD inferior)
    return math.floor(w * 0.50 - isoX), math.floor(h * 0.45 - isoY)
end

function Camera.centralizarAgora(alvoX, alvoY)
    Camera.x, Camera.y = alvoCamera(alvoX, alvoY)
end

function Camera.seguir(alvoX, alvoY, dt)
    local targetX, targetY = alvoCamera(alvoX, alvoY)
    local smooth = math.min(1, (dt or 0.016) * 10)
    Camera.x = Camera.x + (targetX - Camera.x) * smooth
    Camera.y = Camera.y + (targetY - Camera.y) * smooth
end

return Camera
