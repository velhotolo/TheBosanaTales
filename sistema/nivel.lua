local Nivel = {}
function Nivel.xpProximo(nv)
    if nv >= 50 then return math.huge end
    return math.floor((100 * (nv ^ 1.65)) / 10) * 10
end
-- Exemplo de aplicacao de um nivel (dados vindos de dados/progressao.lua)
function Nivel.subir(h, ganho, armasCatalogo)
    h.nivel = h.nivel + 1
    local resumo = { "LEVEL UP! Reached Level " .. h.nivel .. "!" }
    -- 1. HP rolado (1d6, 1d4, 1d5, 1d3 ou 0)
    if ganho.hpDado and ganho.hpDado > 0 then
        local rolado = math.random(1, ganho.hpDado)
        h.hpRoladoNivel = (h.hpRoladoNivel or 0) + rolado
        resumo[#resumo + 1] = string.format("+%d HP (1d%d)", rolado, ganho.hpDado)
    end
    -- 2. Feats diretos e atributos base
    if (ganho.feats or 0) > 0 then
        h.featsBonusNivel = (h.featsBonusNivel or 0) + ganho.feats
        resumo[#resumo + 1] = "+" .. ganho.feats .. " Max Feats"
    end
    h.podanza = h.podanza + (ganho.pod or 0)
    h.hanzanza = h.hanzanza + (ganho.han or 0)
    h.armanza = h.armanza + (ganho.arm or 0)
    -- 3. Pericias: so sobe se o heroi ja tiver a pericia!
    h.bonusPericia = h.bonusPericia or { cura = 0, combate = 0, magia = 0, lore = 0 }
    for id, val in pairs(ganho.pericias or {}) do
        if val > 0 and h.pericias and h.pericias[id] then
            h.bonusPericia[id] = (h.bonusPericia[id] or 0) + val
            resumo[#resumo + 1] = string.format("Skill %s +%d", id, val)
        end
    end
    -- 4. Habilidade nova (passiva ou ativa)
    if ganho.habilidade then
        h.habilidades = h.habilidades or {}
        h.habilidades[ganho.habilidade.id] = true
        resumo[#resumo + 1] = string.format("NEW ABILITY: %s - %s",
            ganho.habilidade.nome, ganho.habilidade.desc)
    end
end
-- 5. Recalcula maximos a partir dos valores base + acumulados
Ficha.recalcularMaximos(h, armasCatalogo)
h.hp, h.mana, h.feats = h.maxHp, h.maxMana, h.maxFeats
return resumo -- exibir na janela modal de Level Up!