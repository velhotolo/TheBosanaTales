-- =========================================================================
-- SOM.LUA — Procedural Retro RPG Sound Engine + Streaming Music Manager
-- Tip: Drop any .ogg or .wav inside assets/sons/<name>.ogg to override SFX!
-- =========================================================================
local Som = {
    banco        = {},
    ativo        = true,
    volume       = 0.65,
    musicaAtiva  = true,
    volumeMusica = 0.45,
}

-- Mapeamento de trilhas por estado/bioma (streaming para baixo uso de RAM)
Som.MUSICAS = {
    intro    = "assets/before_the_winter_breaks.mp3",
    vila     = "assets/vows_of_peasantbulil.mp3",
    floresta = "assets/where_the_stone_breathes.mp3",
    lodo     = "assets/beneath_the_sluice_gates.mp3",
    lava     = "assets/the_iron_maw.mp3",
    cripta   = "assets/beneath_the_glacial_grave.mp3",
    hightech = "assets/cathedral_of_iron.mp3",
    abismo   = "assets/before_the_last_strike.mp3",
}

local musicaChaveAtual = nil
local musicaAtual      = nil
local musicaAtualVol   = 0
local musicasSaindo    = {} -- lista de { src = Source, vol = number } para crossfade suave
local FADE_IN_SPEED    = 0.75
local FADE_OUT_SPEED   = 1.15

local TAXA = 44100

local function gerarOnda(duracao, fn)
    local ok, data = pcall(love.sound.newSoundData, math.floor(TAXA * duracao), TAXA, 16, 1)
    if not ok or not data then return nil end
    local amostras = data:getSampleCount()
    for i = 0, amostras - 1 do
        local t = i / TAXA
        local prog = i / math.max(1, amostras)
        local env = 1 - prog
        local val = fn(t, env, prog) or 0
        if val > 1 then val = 1 elseif val < -1 then val = -1 end
        data:setSample(i, val)
    end
    local okSrc, src = pcall(love.audio.newSource, data, "static")
    return okSrc and src or nil
end

local function carregarOuGerar(nome, duracao, fn)
    for _, ext in ipairs({ ".ogg", ".wav", ".mp3" }) do
        local caminho = "assets/sons/" .. nome .. ext
        if love.filesystem.getInfo(caminho) then
            local ok, src = pcall(love.audio.newSource, caminho, "static")
            if ok and src then return src end
        end
    end
    return gerarOnda(duracao, fn)
end

function Som.carregar()
    if not love.audio or not love.sound then
        Som.ativo = false
        Som.musicaAtiva = false
        return
    end
    Som.banco = {
        passo = carregarOuGerar("passo", 0.055, function(t, e)
            return ((math.random() * 2 - 1) * 0.35 + math.sin(2 * math.pi * 95 * t) * 0.25) * (e * e)
        end),
        ui = carregarOuGerar("ui", 0.045, function(t, e)
            return math.sin(2 * math.pi * (620 + t * 900) * t) * e * 0.28
        end),
        golpe = carregarOuGerar("golpe", 0.13, function(t, e)
            local ruido = (math.random() * 2 - 1) * 0.55
            local corpo = math.sin(2 * math.pi * (165 - t * 420) * t) * 0.55
            return (ruido + corpo) * e
        end),
        critico = carregarOuGerar("critico", 0.24, function(t, e)
            local ruido = (math.random() * 2 - 1) * 0.45
            local s1 = math.sin(2 * math.pi * (280 - t * 650) * t) * 0.55
            local s2 = math.sin(2 * math.pi * (540 - t * 900) * t) * 0.35
            return (ruido + s1 + s2) * e
        end),
        dano_heroi = carregarOuGerar("dano_heroi", 0.16, function(t, e)
            return (math.sin(2 * math.pi * (120 - t * 280) * t) * 0.65 + (math.random() * 2 - 1) * 0.35) * e
        end),
        erro = carregarOuGerar("erro", 0.15, function(t, e)
            return math.sin(2 * math.pi * (140 - t * 120) * t) * e * 0.38
        end),
        magia = carregarOuGerar("magia", 0.28, function(t, e)
            local freq = 320 + math.sin(t * 45) * 90 + t * 500
            return (math.sin(2 * math.pi * freq * t) * 0.45 + (math.random() * 2 - 1) * 0.15) * e
        end),
        pocao = carregarOuGerar("pocao", 0.26, function(t, e)
            local freq = 380 + t * 880
            return math.sin(2 * math.pi * freq * t) * e * 0.36
        end),
        bau = carregarOuGerar("bau", 0.28, function(t, e)
            local degrau = (t < 0.12) and 520 or 780
            return math.sin(2 * math.pi * degrau * t) * e * 0.38
        end),
        escada = carregarOuGerar("escada", 0.22, function(t, e)
            local degrau = 260 - math.floor(t * 16) * 28
            return math.sin(2 * math.pi * math.max(90, degrau) * t) * e * 0.35
        end),
        vitoria = carregarOuGerar("vitoria", 0.45, function(t, e)
            local notas = { 440, 554, 659, 880 }
            local idx = math.min(#notas, math.floor(t / 0.11) + 1)
            return math.sin(2 * math.pi * notas[idx] * t) * e * 0.42
        end),
        derrota = carregarOuGerar("derrota", 0.50, function(t, e)
            local notas = { 260, 220, 185, 130 }
            local idx = math.min(#notas, math.floor(t / 0.12) + 1)
            return math.sin(2 * math.pi * notas[idx] * t) * e * 0.42
        end),
        levelup = carregarOuGerar("levelup", 0.52, function(t, e)
            local notas = { 392, 494, 587, 784 }
            local idx = math.min(#notas, math.floor(t / 0.12) + 1)
            return (math.sin(2 * math.pi * notas[idx] * t) * 0.38 + math.sin(2 * math.pi * notas[idx] * 2 * t) * 0.12) * e
        end),
    }
end

function Som.tocar(nome, pitch, vol)
    if not Som.ativo then return end
    local s = Som.banco and Som.banco[nome]
    if not s then return end
    local ok, clone = pcall(function() return s:clone() end)
    if not ok or not clone then return end
    local p = (pitch or 1.0) + (math.random() * 0.08 - 0.04)
    clone:setPitch(math.max(0.5, p))
    clone:setVolume((vol or 1.0) * Som.volume)
    clone:play()
end

-- -------------------------------------------------------------------------
-- SISTEMA DE TRILHA SONORA (Crossfade suave por cena / bioma)
-- -------------------------------------------------------------------------
function Som.tocarMusica(chave)
    if not Som.ativo or not love.audio then return end
    if chave == musicaChaveAtual then
        -- Se já é a faixa atual e está ativa, garante que está tocando
        if musicaAtual and Som.musicaAtiva and not musicaAtual:isPlaying() then
            pcall(function() musicaAtual:play() end)
        end
        return
    end

    -- Empurra a música anterior para a fila de fade-out
    if musicaAtual then
        table.insert(musicasSaindo, { src = musicaAtual, vol = musicaAtualVol })
        musicaAtual = nil
        musicaAtualVol = 0
    end

    musicaChaveAtual = chave
    if not chave then return end

    local caminho = Som.MUSICAS[chave]
    if not caminho or not love.filesystem.getInfo(caminho) then return end

    local ok, src = pcall(love.audio.newSource, caminho, "stream")
    if not ok or not src then return end

    src:setLooping(true)
    src:setVolume(0)
    if Som.musicaAtiva then
        pcall(function() src:play() end)
    end
    musicaAtual = src
    musicaAtualVol = 0
end

function Som.pararMusica()
    Som.tocarMusica(nil)
end

function Som.alternarMusica()
    Som.musicaAtiva = not Som.musicaAtiva
    if musicaAtual then
        if Som.musicaAtiva then
            pcall(function() musicaAtual:play() end)
        else
            musicaAtual:setVolume(0)
            pcall(function() musicaAtual:pause() end)
        end
    end
    if not Som.musicaAtiva then
        for _, item in ipairs(musicasSaindo) do
            pcall(function() item.src:stop() end)
        end
        musicasSaindo = {}
    end
    return Som.musicaAtiva
end

function Som.update(dt)
    if not Som.ativo or not love.audio then return end
    dt = math.min(dt or 0.016, 0.1)

    -- Fade-in da música atual
    if musicaAtual then
        if Som.musicaAtiva then
            local alvo = Som.volumeMusica
            if musicaAtualVol < alvo then
                musicaAtualVol = math.min(alvo, musicaAtualVol + dt * FADE_IN_SPEED * alvo)
            elseif musicaAtualVol > alvo then
                musicaAtualVol = math.max(alvo, musicaAtualVol - dt * FADE_OUT_SPEED * alvo)
            end
            musicaAtual:setVolume(musicaAtualVol)
        else
            musicaAtual:setVolume(0)
        end
    end

    -- Fade-out das músicas anteriores
    for i = #musicasSaindo, 1, -1 do
        local item = musicasSaindo[i]
        item.vol = item.vol - dt * FADE_OUT_SPEED * math.max(0.2, Som.volumeMusica)
        if item.vol <= 0.005 then
            pcall(function() item.src:stop() end)
            table.remove(musicasSaindo, i)
        else
            item.src:setVolume(item.vol)
        end
    end
end

return Som
