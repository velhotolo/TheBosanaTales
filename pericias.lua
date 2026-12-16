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
        desc  = "+1d6 em mágicos",
    },
    {
        id    = "arrombamento",
        nome  = "Arrombamento",
        custo = 1,
        desc  = "Abre baús e portas trancadas",
    },
    {
        id    = "cura",
        nome  = "Cura",
        custo = 1,
        desc  = "Cura 1d6 de HP",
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

    local rolagem = math.random(1, 6)
    local antes = heroi.hp or 0
    heroi.hp = math.min(heroi.maxHp, antes + rolagem)
    heroi.ultimoUsoCura = agora
    local ganho = heroi.hp - antes
    return true, string.format("Perícia Cura (1d6 = %d): +%d HP recuperado!", rolagem, ganho), ganho
end

return Pericias
