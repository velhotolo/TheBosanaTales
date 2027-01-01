-- =========================================================================
-- PERICIAS.LUA — Skills System (Combat, Magic, Lockpicking, Healing)
-- =========================================================================
local Pericias = {}

Pericias.COOLDOWN_CURA_SEGUNDOS = 600 -- 10 real minutes out of combat (hidden from player)
Pericias.COOLDOWN_CURA_COMBATE_TURNOS = 5 -- 5-turn cooldown inside combat (resets each battle)

Pericias.LISTA = {
    {
        id    = "luta",
        nome  = "Combat",
        custo = 3,
        desc  = "+1d6 on physical",
    },
    {
        id    = "magia",
        nome  = "Magic",
        custo = 2,
        desc  = "+1d6 on magical",
    },
    {
        id    = "cura",
        nome  = "Healing",
        custo = 1,
        desc  = "Heals 3d6 HP",
    },
    {
        id    = "lore",
        nome  = "Lore",
        custo = 1,
        desc  = "Can know monsters' stats",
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

-- Uses the Healing skill (3d6 + mais_vida(+2) + bonusPericia.cura HP). Real 10-minute cooldown (600s), hidden from player.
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

    local d1, d2, d3 = math.random(1, 6), math.random(1, 6), math.random(1, 6)
    local bonusVida = (heroi.vantagens and heroi.vantagens.mais_vida) and 2 or 0
    local bonusNivel = (heroi.bonusPericia and heroi.bonusPericia.cura) or 0
    local rolagem = d1 + d2 + d3 + bonusVida + bonusNivel
    local antes = heroi.hp or 0
    heroi.hp = math.min(heroi.maxHp, antes + rolagem)
    heroi.ultimoUsoCura = agora
    local ganho = heroi.hp - antes
    local bonusTxt = (bonusVida + bonusNivel) > 0 and string.format("+%d", bonusVida + bonusNivel) or ""
    return true, string.format("Healing Skill (3d6%s = %d): +%d HP recovered!", bonusTxt, rolagem, ganho), ganho
end

-- Uses the Healing skill DURING COMBAT (3d6 + mais_vida(+2) + bonusPericia.cura HP).
-- Independent 5-turn combat cooldown (resets automatically at the start of every battle).
function Pericias.usarCuraCombate(heroi)
    if not Pericias.tem(heroi, "cura") then
        return false, "You do not have the Healing skill."
    end
    if not heroi.vivo then
        return false, "Cannot heal right now."
    end
    if (heroi.hp or 0) >= (heroi.maxHp or 1) then
        return false, "Your health is already full!"
    end
    local cd = heroi.turnosCooldownCura or 0
    if cd > 0 then
        return false, string.format("Healing is recovering (%d turn(s) left).", cd)
    end

    local d1, d2, d3 = math.random(1, 6), math.random(1, 6), math.random(1, 6)
    local bonusVida = (heroi.vantagens and heroi.vantagens.mais_vida) and 2 or 0
    local bonusNivel = (heroi.bonusPericia and heroi.bonusPericia.cura) or 0
    local bonusTotal = bonusVida + bonusNivel
    local rolagem = d1 + d2 + d3 + bonusTotal
    local antes = heroi.hp or 0
    heroi.hp = math.min(heroi.maxHp or 1, antes + rolagem)
    heroi.turnosCooldownCura = Pericias.COOLDOWN_CURA_COMBATE_TURNOS
    local ganho = heroi.hp - antes
    local bonusTxt = (bonusTotal > 0) and string.format("+%d", bonusTotal) or ""
    return true, string.format("HEALING (3d6%s = %d): +%d HP! (CD: %dt)", bonusTxt, rolagem, ganho, Pericias.COOLDOWN_CURA_COMBATE_TURNOS), ganho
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
    local tem = heroi and heroi.pericias and (heroi.pericias[idPericia] or (idPericia == "combate" and heroi.pericias.luta))
    if tem then
        qtdDados = qtdDados + 1
    end
    if temEfeitoExtra then
        qtdDados = qtdDados + 1
    end

    local bonusKey = (idPericia == "luta") and "combate" or idPericia
    local bonusNivel = (heroi and heroi.bonusPericia and heroi.bonusPericia[bonusKey]) or 0

    local total, rolagens = bonusNivel, {}
    for i = 1, qtdDados do
        local v = math.random(1, 6)
        total = total + v
        rolagens[i] = tostring(v)
    end

    local sucesso = (total >= cd)
    local bStr = (bonusNivel ~= 0) and string.format("+%d", bonusNivel) or ""
    local resumo = string.format("Check [%s] (%dd6: %s%s = %d vs DC %d) -> %s", idPericia, qtdDados, table.concat(rolagens, "+"), bStr, total, cd, sucesso and "SUCCESS!" or "FAILURE!")
    return sucesso, total, resumo
end

return Pericias
