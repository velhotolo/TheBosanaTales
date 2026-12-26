-- =========================================================================
-- CONF.LUA — The Bosana Tales (24x24 Hardened Edition)
-- =========================================================================
function love.conf(t)
    t.identity = "the_bosana_tales"
    t.version = "11.5"
    t.window.title = "The Bosana Tales"
    t.window.width = 1280
    t.window.height = 720
    t.window.resizable = true
    t.window.minwidth = 1024
    t.window.minheight = 600
    t.window.vsync = 1
    t.modules.physics = false
    t.modules.joystick = false
end
