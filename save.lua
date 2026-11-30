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
            local chave = type(k) == "number"
                and ("[" .. k .. "]")
                or  ("[" .. string.format("%q", tostring(k)) .. "]")
            table.insert(partes, chave .. "=" .. serializar(v))
        end
        return "{" .. table.concat(partes, ",") .. "}"
    end
    return "nil"
end

function Save.existe()
    return love.filesystem.getInfo(ARQUIVO) ~= nil
end

function Save.salvar(heroi, andarAtual)
    local dados = {
        andarAtual     = andarAtual,
        currentFloor   = andarAtual, -- Salva as duas chaves para não ter erro de leitura
        x              = heroi.x,
        y              = heroi.y,
        nome           = heroi.nome,
        podanza        = heroi.podanza,
        hazanza        = heroi.hazanza,
        armanza        = heroi.armanza,
        vantagens      = heroi.vantagens,
        desvantagens   = heroi.desvantagens,
        nivel          = heroi.nivel,
        xp             = heroi.xp,
        xpProximo      = heroi.xpProximo,
        pontosAtributo = heroi.pontosAtributo,
        hp             = heroi.hp,
        maxHp          = heroi.maxHp,
        mana           = heroi.mana,
        maxMana        = heroi.maxMana,
        feats          = heroi.feats,
        maxFeats       = heroi.maxFeats,
        ouro           = heroi.ouro,
        turnosArmadura = heroi.turnosArmadura,
        turnosRegen    = heroi.turnosRegen,
        arma           = heroi.arma,
        armadura       = heroi.armadura,
        inventario     = heroi.inventario,
    }
    local conteudo = "return " .. serializar(dados)
    return love.filesystem.write(ARQUIVO, conteudo)
end

function Save.carregar()
    if not Save.existe() then return nil, "Nenhum save encontrado." end
    local conteudo, err = love.filesystem.read(ARQUIVO)
    if not conteudo then return nil, err end

    local chunk, errComp = compilar(conteudo)
    if not chunk then return nil, errComp end

    local ok, dados = pcall(chunk)
    if not ok or type(dados) ~= "table" then
        return nil, "Arquivo de save corrompido."
    end
    return dados
end

return Save