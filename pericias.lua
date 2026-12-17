-- =========================================================================
-- PERICIAS.LUA — Sistema de Perícias (Luta, Magia, Arrombamento, Cura)
-- =========================================================================
local Pericias = {}

Pericias.COOLDOWN_CURA_SEGUNDOS = 600 -- 10 minutos reais (oculto do jogador)

Pericias.LISTA = {
    {
        id    = "luta",
        nome  = "Luta",
        custo = 2,
        desc  = "+1d6 em físicos",
    },
    {
        id    = "magia",
        nome  = "Magia",
        custo = 2,
        desc  = "+2d6 em mágicos",
    },
    {
        id    = "arrombamento",
        nome  = "Arrombamento",
        custo = 2,
        desc  = "Abre baús",
    },
    {
        id    = "cura",
        nome  = "Cura",
        custo = 1,
        desc  = "Cura 2d6 de HP",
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

-- Usa a perícia Cura (1d6 HP). Cooldown real de 10 minutos (600s), oculto do jogador.
function Pericias.usarCura(heroi)
    if not Pericias.tem(heroi, "cura") then
        return false, "Você não possui a perícia Cura."
    end
    if not heroi.vivo then
        return false, "Não é possível se curar agora."
    end
    if (heroi.hp or 0) >= (heroi.maxHp or 1) then
        return false, "Sua vida já está cheia!"
    end

    local agora = os.time()
    local ultimo = heroi.ultimoUsoCura or 0
    if ultimo > 0 and (agora - ultimo) < Pericias.COOLDOWN_CURA_SEGUNDOS then
        return false, "Suas mãos ainda estão exaustas da última cura. Tente novamente mais tarde."
    end

    local rolagem = math.random(1, 6) + math.random(1, 6)
    local antes = heroi.hp or 0
    heroi.hp = math.min(heroi.maxHp, antes + rolagem)
    heroi.ultimoUsoCura = agora
    local ganho = heroi.hp - antes
    return true, string.format("Perícia Cura (2d6 = %d): +%d HP recuperado!", rolagem, ganho), ganho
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
    local resumo = string.format("Teste [%s] (%dd6: %s = %d vs CD %d) -> %s", idPericia, qtdDados, table.concat(rolagens, "+"), total, cd, sucesso and "SUCESSO!" or "FALHA!")
    return sucesso, total, resumo
end

return Pericias
