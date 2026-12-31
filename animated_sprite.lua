-- =========================================================================
-- ANIMATED_SPRITE.LUA — Player aprimorado para sprite sheets do Model2Sprite
-- Compatível com qualquer personagem exportado (Knight, Goblin, Mage, etc.)
-- =========================================================================
local AnimatedSprite = {}
local Sheet, Sprite = {}, {}
Sheet.__index, Sprite.__index = Sheet, Sprite

local ANGLE = {}
for i, name in ipairs({
    "E", "ESE", "SE", "SSE", "S", "SSW", "SW", "WSW",
    "W", "WNW", "NW", "NNW", "N", "NNE", "NE", "ENE"
}) do
    ANGLE[name] = (i - 1) * math.pi / 8
end

-- Cache de sheets para não recarregar PNGs repetidos (ex.: vários inimigos iguais)
AnimatedSprite.cache = {}

function AnimatedSprite.load(path)
    if AnimatedSprite.cache[path] then
        return AnimatedSprite.cache[path]
    end
    local info = assert(love.filesystem.load(path))()
    local folder = path:match("^(.*/)") or ""
    local self = setmetatable({ info = info, clips = {}, order = {} }, Sheet)
    self.dirIndex = {}
    for i, d in ipairs(info.directions) do
        self.dirIndex[d] = i
    end
    for _, c in ipairs(info.clips) do
        local image = love.graphics.newImage(folder .. c.image)
        image:setFilter("nearest", "nearest")
        local quads = {}
        local total = c.frames * #info.directions
        for i = 0, total - 1 do
            quads[i + 1] = love.graphics.newQuad(
                (i % c.columns) * (info.frameWidth + info.spacing),
                math.floor(i / c.columns) * (info.frameHeight + info.spacing),
                info.frameWidth, info.frameHeight, image:getDimensions()
            )
        end
        self.clips[c.name] = {
            image  = image,
            quads  = quads,
            frames = c.frames,
            fps    = c.fps,
            loop   = c.loop,
        }
        self.order[#self.order + 1] = c.name
    end
    AnimatedSprite.cache[path] = self
    return self
end

function Sheet:new(clip)
    local s = setmetatable({
        sheet      = self,
        dir        = 1,
        time       = 0,
        speed      = 1,
        loopMode   = nil, -- opcional: sobrescreve c.loop sem editar o arquivo do personagem
        onComplete = nil,
        completed  = false,
    }, Sprite)
    s:play(clip or self.order[1], true)
    return s
end

-- Troca animação. `opts` opcional: { loop = false, speed = 1.2, onComplete = fn }
function Sprite:play(name, restart, opts)
    if self.clip == name and not restart then
        if opts and opts.speed then self.speed = opts.speed end
        return
    end
    local c = assert(self.sheet.clips[name], "Clip inexistente: " .. tostring(name))
    self.clip = name
    self.time = 0
    self.completed = false
    self.speed = (opts and opts.speed) or 1
    if opts and opts.loop ~= nil then
        self.loopMode = opts.loop
    else
        self.loopMode = c.loop
    end
    self.onComplete = opts and opts.onComplete or nil
end

function Sprite:setDirection(name)
    self.dir = assert(self.sheet.dirIndex[name], "Direção inexistente: " .. tostring(name))
end

function Sprite:getDirectionName()
    return self.sheet.info.directions[self.dir] or "S"
end

-- Vetor unitário (dx, dy) para onde o personagem está olhando (útil para hitbox de ataque)
function Sprite:facingVector()
    local ang = ANGLE[self:getDirectionName()] or (math.pi * 0.5)
    return math.cos(ang), math.sin(ang)
end

-- Aponta para a direção mais próxima de um vetor (dx, dy) em coordenadas de tela (y para baixo)
function Sprite:face(dx, dy)
    if dx == 0 and dy == 0 then return end
    local want = math.atan2(dy, dx)
    local best = math.cos(want - ANGLE[self.sheet.info.directions[self.dir]])
    for i, name in ipairs(self.sheet.info.directions) do
        local closeness = math.cos(want - ANGLE[name])
        if closeness > best + 1e-6 then
            best, self.dir = closeness, i
        end
    end
end

-- Atalho para jogos isométricos 2:1 (como Bosana Tales): converte delta de grid (dgx, dgy) para tela
function Sprite:faceGridIso(dgx, dgy)
    if dgx == 0 and dgy == 0 then return end
    local isoDx = (dgx - dgy)
    local isoDy = (dgx + dgy) * 0.5
    self:face(isoDx, isoDy)
end

function Sprite:update(dt)
    local c = self.sheet.clips[self.clip]
    self.time = self.time + dt * self.speed
    if not self.loopMode and not self.completed then
        local duracao = c.frames / math.max(1, c.fps)
        if self.time >= duracao then
            self.completed = true
            if self.onComplete then
                local cb = self.onComplete
                self.onComplete = nil
                cb(self)
            end
        end
    end
end

function Sprite:frame()
    local c = self.sheet.clips[self.clip]
    local f = math.floor(self.time * c.fps + 1e-6)
    if self.loopMode then
        return f % c.frames
    end
    return math.min(f, c.frames - 1)
end

-- Progresso de 0.0 a 1.0 dentro do clipe atual
function Sprite:progress()
    local c = self.sheet.clips[self.clip]
    return math.min(1, self:frame() / math.max(1, c.frames - 1))
end

function Sprite:finished()
    return (not self.loopMode) and self.completed
end

-- Sombra suave ancorada nos pés (originX, originY)
function Sprite:drawShadow(x, y, scale, alpha)
    local s = scale or 1
    love.graphics.setColor(0, 0, 0, alpha or 0.32)
    love.graphics.ellipse("fill", math.floor(x + 0.5), math.floor(y + 0.5), 22 * s, 10 * s)
    love.graphics.setColor(1, 1, 1, 1)
end

function Sprite:draw(x, y, scale, alpha)
    local c, info = self.sheet.clips[self.clip], self.sheet.info
    local s = scale or 1
    love.graphics.setColor(1, 1, 1, alpha or 1)
    love.graphics.draw(
        c.image,
        c.quads[(self.dir - 1) * c.frames + self:frame() + 1],
        math.floor(x + 0.5),
        math.floor(y + 0.5),
        0, s, s,
        info.originX, info.originY
    )
    love.graphics.setColor(1, 1, 1, 1)
end

return AnimatedSprite
