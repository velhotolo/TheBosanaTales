-- =========================================================================
-- AJUDA.LUA — Interactive Adventurer's Manual (The Bosana Tales 24x24)
-- =========================================================================
local Ajuda = {}
local ativo = false
local abaAtual = 1

local ABAS = {
    { id = 1, titulo = "1. Village & Controls" },
    { id = 2, titulo = "2. Combat & Dice" },
    { id = 3, titulo = "3. Feats & Magic" },
    { id = 4, titulo = "4. Items, Rings & Buffs" },
}

function Ajuda.toggle() ativo = not ativo end
function Ajuda.abrir() ativo = true end
function Ajuda.fechar() ativo = false end
function Ajuda.estaAtivo() return ativo end

function Ajuda.keypressed(key)
    if not ativo then return false end
    if key == "escape" or key == "f1" or key == "h" then ativo = false; return true
    elseif key == "tab" or key == "right" then abaAtual = (abaAtual % #ABAS) + 1; return true
    elseif key == "left" then abaAtual = ((abaAtual - 2) % #ABAS) + 1; return true
    elseif tonumber(key) and ABAS[tonumber(key)] then abaAtual = tonumber(key); return true end
    return true
end

function Ajuda.mousepressed(mx, my, button)
    if not ativo or button ~= 1 then return false end
    local w, h = love.graphics.getDimensions()
    local pw, ph = 840, 480
    local px, py = (w - pw) / 2, (h - ph) / 2
    if mx >= px + pw - 42 and mx <= px + pw - 12 and my >= py + 12 and my <= py + 40 then
        ativo = false; return true
    end
    local tabW = (pw - 40) / #ABAS
    for i = 1, #ABAS do
        local tx = px + 20 + (i - 1) * tabW
        if mx >= tx and mx <= tx + tabW - 4 and my >= py + 54 and my <= py + 84 then
            abaAtual = i; return true
        end
    end
    return true
end

function Ajuda.draw()
    if not ativo then return end
    local UI = require("ui_wizardry")
    local P = UI.PALETA
    local w, h = love.graphics.getDimensions()
    local pw, ph = 840, 480
    local px, py = (w - pw) / 2, (h - ph) / 2

    love.graphics.setColor(0, 0, 0, 0.78)
    love.graphics.rectangle("fill", 0, 0, w, h)
    UI.painel(px, py, pw, ph, P.painelEscuro, true)

    UI.printSombra("ADVENTURER'S MANUAL — THE BOSANA TALES", px + 20, py + 16, nil, nil, P.ouro)
    UI.botao(px + pw - 40, py + 14, 28, 26, "X", P.btnVoltar)

    local tabW = (pw - 40) / #ABAS
    for i, aba in ipairs(ABAS) do
        local tx = px + 20 + (i - 1) * tabW
        local sel = (abaAtual == i)
        UI.botao(tx, py + 54, tabW - 4, 30, aba.titulo, sel and P.btnCriar or P.btnNeutro)
    end

    local cx, cy, cw, ch = px + 20, py + 94, pw - 40, ph - 140
    UI.painel(cx, cy, cw, ch, { 0.08, 0.07, 0.10, 0.96 }, false)

    local conteudos = {
        [1] = {
            "VILLAGE OF PEASANTBULIL (FLOOR 0)",
            "• You start in the village! Talk to the Old Man in Black near the central fountain.",
            "• Visit the 3 shops: Weapons (northwest), Armor & Rings (northeast), and Potions (southwest).",
            "• Interact with the Fountain [E / SPACE] to restore 100% HP, Mana, and Feats for free.",
            "• Follow the road southeast to enter the Ruins of Peasantbulil.",
            "",
            "MAIN CONTROLS",
            "• [WASD / Arrows] or Click adjacent tile: Move on the isometric map.",
            "• [E / SPACE / ENTER]: Talk to NPCs, open Shops, drink from the Fountain, and pick up items.",
            "• [I]: Open/close Backpack (14 slots)  |  [C]: Open Character Sheet, Equipment & Stats.",
            "• Drag items out of the backpack or character sheet window to drop them on the ground.",
            "• [F5] Save  |  [F9] Load  |  [F1 / H] Help"
        },
        [2] = {
            "DICE SYSTEM (D6)",
            "• Attack: 1d6 + PODANZA + Weapon Bonus (+ Podanza/Fury Buffs).",
            "• Defense: 1d6 + ARMANZA + Armor Defense (+ Shields/Absorption).",
            "• Minimum hit damage: 1 (reduced by Resistance and Shields).",
            "",
            "DICE CAP & BOSSES",
            "• Heroes and regular monsters have a 3d6 cap per roll.",
            "• Bosses have NO 3d6 cap and do not allow fleeing!",
            "• Defeated enemies grant XP, Gold, and a chance for Loot (weapons, rings, potions)."
        },
        [3] = {
            "FEATS & SPELLS",
            "• [2] Feat spends 1 Feat point for +1d6 attack. Physical crits trigger on 6,6+ (Esp: 4,4+ Lv10 / 3,3+ Lv20).",
            "• [6] Skills opens active class abilities and the Healing skill (3d6, 5-turn combat CD).",
            "• [L] Lore reveals a monster's HP, attributes, spells and loot if you have Lore.",
            "• Mages (or Mage trait) unlock 26 spells from Lv. 1 to 49, including area spells.",
            "• Medium & Heavy armor grant Defense + Damage Reduction (RD) against attacks & enemy spells."
        },
        [4] = {
            "WEAPONS, ARMOR, RINGS, POTIONS & BUFFS",
            "• Equipment: you have 3 active slots — Weapon, Armor, and Ring!",
            "• Rings give permanent passive bonuses while equipped (+POD, +HAZ, +ARM, +HP, +Regen).",
            "• Buff Potions (Podanza, Armanza, Fury, Whetstone, Regeneration Oil)",
            "  last several turns in combat and are displayed below your hero in the arena.",
            "• You can sell backpack or equipped items for 1/3 of their value at merchants."
        }
    }

    local fonte = love.graphics.getFont()
    local y = cy + 14
    for _, linha in ipairs(conteudos[abaAtual]) do
        local ehTitulo = (linha == linha:upper() and #linha > 3)
        UI.printSombra(linha, cx + 16, y, cw - 32, "left", ehTitulo and P.ouro or P.pergaminho)
        local _, quebras = fonte:getWrap(linha, cw - 32)
        y = y + math.max(1, #quebras) * fonte:getHeight() + 3
    end

    UI.printSombra("[TAB / 1-4] Switch Tabs   |   [F1 / H / ESC] Close", px + 20, py + ph - 32, pw - 40, "center", P.cinza)
    love.graphics.setColor(1, 1, 1, 1)
end

return Ajuda
