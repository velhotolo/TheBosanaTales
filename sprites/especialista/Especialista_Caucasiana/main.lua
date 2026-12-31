-- Example made by Model2Sprite. Drag this folder onto love.exe to run it.
-- Arrow keys or WASD: move.  1-9: change the animation.  Esc: quit.
local AnimatedSprite = require("animated_sprite")
local sheet, sprite
local x, y = 400, 330
local SCALE, SPEED = 2, 140

function love.load()
  sheet = AnimatedSprite.load("Especialista_Caucasiana.lua")
  sprite = sheet:new()
end

function love.update(dt)
  local k = love.keyboard.isDown
  local dx = (k("right", "d") and 1 or 0) - (k("left", "a") and 1 or 0)
  local dy = (k("down", "s") and 1 or 0) - (k("up", "w") and 1 or 0)
  if dx ~= 0 or dy ~= 0 then
    local length = math.sqrt(dx * dx + dy * dy)
    x, y = x + dx / length * SPEED * dt, y + dy / length * SPEED * dt
    sprite:face(dx, dy)
  end
  sprite:update(dt)
end

function love.keypressed(key)
  if key == "escape" then love.event.quit() end
  local name = sheet.order[tonumber(key)]
  if name then sprite:play(name, true) end
end

function love.draw()
  love.graphics.clear(0.35, 0.42, 0.38)
  sprite:draw(x, y, SCALE)
  for i, name in ipairs(sheet.order) do love.graphics.print(i .. "  " .. name, 12, 12 + (i - 1) * 18) end
  love.graphics.print("Arrow keys: move", 12, love.graphics.getHeight() - 28)
end
