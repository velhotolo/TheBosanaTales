-- =========================================================================
-- SAVE.LUA — Hardened Persistence (setfenv sandbox, no functions written to disk)
-- =========================================================================
local Save = {}
local ARQUIVO = "savegame.lua"
local compilar = loadstring or load

local function serializar(val)
    local t = type(val)
    if t == "number" or t == "boolean" then
        return tostring(val)
    elseif t == "string" then
        return string.format("%q", val)
    elseif t == "table" then
        local partes = {}
        for k, v in pairs(val) do
            if type(v) ~= "function" and type(v) ~= "userdata" then
                local chave = type(k) == "number"
                    and ("[" .. k .. "]")
                    or  ("[" .. string.format("%q", tostring(k)) .. "]")
                table.insert(partes, chave .. "=" .. serializar(v))
            end
        end
        return "{" .. table.concat(partes, ",") .. "}"
    end
    return "nil"
end

function Save.existe()
    return love.filesystem.getInfo(ARQUIVO) ~= nil
end

function Save.salvar(heroi, andarAtual, andares)
    if not heroi then return false, "No active hero." end
    local dados = {
        versao           = 3,
        classeId = heroi.classeId,
        mundo            = andares,
        andarAtual       = andarAtual or 0,
        x                = heroi.x,
        y                = heroi.y,
        nome             = heroi.nome,
        sprite           = heroi.sprite,
        classe           = heroi.classe,
        podeMagia        = heroi.podeMagia,
        podanza          = heroi.podanza,
        hazanza          = heroi.hazanza,
        armanza          = heroi.armanza,
        vantagens        = heroi.vantagens,
        dadosExtras      = heroi.dadosExtras or 0,
        desvantagens     = heroi.desvantagens,
        nivel            = heroi.nivel,
        xp               = heroi.xp,
        xpProximo        = heroi.xpProximo,
        pontosAtributo   = heroi.pontosAtributo,
        hp               = heroi.hp,
        maxHp            = heroi.maxHp,
        mana             = heroi.mana,
        maxMana          = heroi.maxMana,
        feats            = heroi.feats,
        maxFeats         = heroi.maxFeats,
        ouro             = heroi.ouro,
        buffPodanza      = heroi.buffPodanza,
        buffHazanza      = heroi.buffHazanza,
        turnosHazanza    = heroi.turnosHazanza,
        buffFuria        = heroi.buffFuria,
        turnosFuria      = heroi.turnosFuria,
        turnosPedra      = heroi.turnosPedra,
        turnosPodanza    = heroi.turnosPodanza,
        turnosArmadura   = heroi.turnosArmadura,
        absorcaoArmadura = heroi.absorcaoArmadura,
        buffRegen         = heroi.buffRegen,
        turnosRegen       = heroi.turnosRegen,
        buffArmanza       = heroi.buffArmanza,
        turnosArmanza     = heroi.turnosArmanza,
        turnosVeneno      = heroi.turnosVeneno,
        danoVeneno        = heroi.danoVeneno,
        turnosSangramento = heroi.turnosSangramento,
        danoSangramento   = heroi.danoSangramento,
        turnosImuneStatus = heroi.turnosImuneStatus,
        arma             = heroi.arma,
        armadura         = heroi.armadura,
        anel             = heroi.anel,
        inventario       = heroi.inventario,
        pericias         = heroi.pericias,
        ultimoUsoCura    = heroi.ultimoUsoCura,
        flags            = heroi.flags,
    }
    return love.filesystem.write(ARQUIVO, "return " .. serializar(dados))
end

function Save.carregar()
    if not Save.existe() then return nil, "No save file found." end
    local conteudo, err = love.filesystem.read(ARQUIVO)
    if not conteudo then return nil, err end
    if conteudo:byte(1) == 27 then return nil, "Invalid save (bytecode rejected)." end

    local chunk, errComp = compilar(conteudo)
    if not chunk then return nil, errComp end
    if setfenv then setfenv(chunk, {}) end

    local ok, dados = pcall(chunk)
    if not ok or type(dados) ~= "table" then
        return nil, "Corrupted save file."
    end
    return dados
end

return Save
