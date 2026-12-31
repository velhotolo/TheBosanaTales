-- Plays sprite sheets made by Model2Sprite.
--
--   local AnimatedSprite = require("animated_sprite")
--   local sheet = AnimatedSprite.load("hero/hero.lua")
--   local hero = sheet:new("Walk")
--   hero:face(dx, dy)      -- movement vector, y pointing down
--   hero:update(dt)
--   hero:draw(x, y)        -- x, y is where the model origin (its feet) goes

local AnimatedSprite = {}
local Sheet, Sprite = {}, {}
Sheet.__index, Sprite.__index = Sheet, Sprite

local ANGLE = {}
for i, name in ipairs({ "E", "ESE", "SE", "SSE", "S", "SSW", "SW", "WSW",
                        "W", "WNW", "NW", "NNW", "N", "NNE", "NE", "ENE" }) do
  ANGLE[name] = (i - 1) * math.pi / 8
end

function AnimatedSprite.load(path)
  local info = assert(love.filesystem.load(path))()
  local folder = path:match("^(.*/)") or ""
  local self = setmetatable({ info = info, clips = {}, order = {} }, Sheet)
  self.dirIndex = {}
  for i, d in ipairs(info.directions) do self.dirIndex[d] = i end
  for _, c in ipairs(info.clips) do
    local image = love.graphics.newImage(folder .. c.image)
    image:setFilter("nearest", "nearest")
    local quads = {}
    for i = 0, c.frames * #info.directions - 1 do
      quads[i + 1] = love.graphics.newQuad(
        (i % c.columns) * (info.frameWidth + info.spacing),
        math.floor(i / c.columns) * (info.frameHeight + info.spacing),
        info.frameWidth, info.frameHeight, image:getDimensions())
    end
    self.clips[c.name] = { image = image, quads = quads, frames = c.frames, fps = c.fps, loop = c.loop }
    self.order[#self.order + 1] = c.name
  end
  return self
end

-- A sprite that uses this sheet. Many sprites can share one sheet.
function Sheet:new(clip)
  local s = setmetatable({ sheet = self, dir = 1, time = 0, speed = 1 }, Sprite)
  s:play(clip or self.order[1])
  return s
end

-- Changes the animation. Does nothing if it is already playing, unless restart is true.
function Sprite:play(name, restart)
  if self.clip == name and not restart then return end
  assert(self.sheet.clips[name], "no such clip: " .. tostring(name))
  self.clip, self.time = name, 0
end

-- Direction by name: "S", "SW", "W"...
function Sprite:setDirection(name)
  self.dir = assert(self.sheet.dirIndex[name], "no such direction: " .. tostring(name))
end

-- Picks the direction closest to a movement vector.
function Sprite:face(dx, dy)
  if dx == 0 and dy == 0 then return end
  local want = math.atan2(dy, dx)
  -- Start from the current direction, so that ties do not make the sprite turn.
  local best = math.cos(want - ANGLE[self.sheet.info.directions[self.dir]])
  for i, name in ipairs(self.sheet.info.directions) do
    local closeness = math.cos(want - ANGLE[name])
    if closeness > best + 1e-6 then best, self.dir = closeness, i end
  end
end

function Sprite:update(dt) self.time = self.time + dt * self.speed end

function Sprite:frame()
  local c = self.sheet.clips[self.clip]
  local f = math.floor(self.time * c.fps + 1e-6)
  return c.loop and f % c.frames or math.min(f, c.frames - 1)
end

-- True when a clip that does not loop has reached its last frame.
function Sprite:finished()
  local c = self.sheet.clips[self.clip]
  return not c.loop and self:frame() >= c.frames - 1
end

function Sprite:draw(x, y, scale)
  local c, info = self.sheet.clips[self.clip], self.sheet.info
  love.graphics.draw(c.image, c.quads[(self.dir - 1) * c.frames + self:frame() + 1],
    math.floor(x + 0.5), math.floor(y + 0.5), 0, scale or 1, scale or 1, info.originX, info.originY)
end

return AnimatedSprite
