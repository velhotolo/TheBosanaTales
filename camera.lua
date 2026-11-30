local Camera = {}

Camera.SCALE  = 4
Camera.TILE_W = 16 * Camera.SCALE -- 64px
Camera.TILE_H = 8  * Camera.SCALE -- 32px

Camera.x = 0
Camera.y = 0

-- Converte coordenadas do grid isométrico para pixels de tela
function Camera.gridToScreen(gx, gy)
    return Camera.x + (gx - gy) * (Camera.TILE_W / 2),
           Camera.y + (gx + gy) * (Camera.TILE_H / 2)
end

-- Converte clique de tela para célula do grid
function Camera.screenToGrid(mx, my)
    local dx = mx - Camera.x
    local dy = my - Camera.y
    local gx = math.floor((dx / (Camera.TILE_W / 2) + dy / (Camera.TILE_H / 2)) / 2)
    local gy = math.floor((dy / (Camera.TILE_H / 2) - dx / (Camera.TILE_W / 2)) / 2)
    return gx, gy
end

-- Centraliza a câmera no diorama considerando a resolução atual
function Camera.centralizarAgora()
    local w, h = love.graphics.getDimensions()
    Camera.x = math.floor(w * 0.5)
    Camera.y = math.floor(h * 0.22)
end

function Camera.seguir(alvoX, alvoY, dt)
    local w, h = love.graphics.getDimensions()
    local targetX = math.floor(w * 0.5)
    local targetY = math.floor(h * 0.22)

    local smooth = math.min(1, (dt or 0.016) * 12)
    Camera.x = Camera.x + (targetX - Camera.x) * smooth
    Camera.y = Camera.y + (targetY - Camera.y) * smooth
end

return Camera