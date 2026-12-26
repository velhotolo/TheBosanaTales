-- =========================================================================
-- PERICIAS.LUA — Skills System (Combat, Magic, Lockpicking, Healing)
-- =========================================================================
local Pericias = {}

Pericias.COOLDOWN_CURA_SEGUNDOS = 600 -- 10 real minutes (hidden from player)

Pericias.LISTA = {
    {
        id    = "luta",
        nome  = "Combat",
        custo = 2,
        desc  = "+1d6 on physical",
    },
    {
        id    = "magia",
        nome  = "Magic",
        custo = 2,
        desc  = "+2d6 on magical",
    },
    {
        id    = "arrombamento",
        nome  = "Lockpicking",
        custo = 2,
        desc  = "Opens chests",
    },
    {
        id    = "cura",
        nome  = "Healing",
        custo = 1,
        desc  = "Heals 2d6 HP",
    },
}

local porId = {}
for _, p in ipairs(Pericias.LISTA) do
    porId[p.id] = p
end

function Pericias.obter(id)
    return porId[id]
end

function Pericias.tem(heroi, id)
    return heroi and heroi.pericias and heroi.pericias[id] == true
end

-- Uses the Healing skill (2d6 HP). Real 10-minute cooldown (600s), hidden from player.
function Pericias.usarCura(heroi)
    if not Pericias.tem(heroi, "cura") then
        return false, "You do not have the Healing skill."
    end
    if not heroi.vivo then
        return false, "Cannot heal right now."
    end
    if (heroi.hp or 0) >= (heroi.maxHp or 1) then
        return false, "Your health is already full!"
    end

    local agora = os.time()
    local ultimo = heroi.ultimoUsoCura or 0
    if ultimo > 0 and (agora - ultimo) < Pericias.COOLDOWN_CURA_SEGUNDOS then
        return false, "Your hands are still exhausted from your last heal. Try again later."
    end

    local rolagem = math.random(1, 6) + math.random(1, 6)
    local antes = heroi.hp or 0
    heroi.hp = math.min(heroi.maxHp, antes + rolagem)
    heroi.ultimoUsoCura = agora
    local ganho = heroi.hp - antes
    return true, string.format("Healing Skill (2d6 = %d): +%d HP recovered!", rolagem, ganho), ganho
end

function Pericias.cdPorAndar(numAndar)
    if numAndar <= 6 then return 6
    elseif numAndar <= 12 then return 9
    elseif numAndar <= 20 then return 12
    elseif numAndar <= 30 then return 15
    else return 18 end
end

function Pericias.testar(heroi, idPericia, cd, temEfeitoExtra)
    local qtdDados = 1
    if heroi.pericias and heroi.pericias[idPericia] then
        qtdDados = qtdDados + 1
    end
    if temEfeitoExtra then
        qtdDados = qtdDados + 1
    end

    local total, rolagens = 0, {}
    for i = 1, qtdDados do
        local v = math.random(1, 6)
        total = total + v
        rolagens[i] = tostring(v)
    end

    local sucesso = (total >= cd)
    local resumo = string.format("Check [%s] (%dd6: %s = %d vs DC %d) -> %s", idPericia, qtdDados, table.concat(rolagens, "+"), total, cd, sucesso and "SUCCESS!" or "FAILURE!")
    return sucesso, total, resumo
end

return Pericias
