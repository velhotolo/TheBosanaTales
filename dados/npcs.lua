-- =========================================================================
-- DATA/NPCS.LUA — Starting Village NPCs (Floor 0) and Merchants (Floors 1-36)
-- To create a new merchant, simply add an entry to `mercadores`.
-- =========================================================================
local Npcs = {}

-- Fixed NPCs in the Starting Village of Peasantbulil (Floor 0)
Npcs.vila = {
    {
        id = "velhinho_preto",
        nome = "Old Bosana",
        titulo = "Village Elder",
        sprite = "velhinho_preto",
        dialogoId = "velhinho_peasantbulil",
        ehLoja = false,
        x = 7, y = 5, -- right near the central fountain (8, 6)
    },
    {
        id = "loja_armas_vila",
        nome = "Blacksmith Garrik",
        titulo = "Weapon Shop",
        sprite = "mercador_armas",
        fala = "Fresh steel off the anvil! Don't walk into the ruins of Peasantbulil empty-handed.",
        ehLoja = true,
        x = 3, y = 3,
        itens = {
            { id = "adaga_madeira", preco = 10 },
            { id = "faca_pedra",    preco = 14 },
            { id = "machado_pedra", preco = 18 },
            { id = "espada_bronze", preco = 35 },
            { id = "machado_bronze",preco = 38 },
            { id = "cajado_bronze", preco = 42 },
        }
    },
    {
        id = "loja_armaduras_vila",
        nome = "Armorer Brena",
        titulo = "Armor & Rings Shop",
        sprite = "mercador_armaduras",
        fala = "Good leather and a sturdy ring will keep your bones in one piece down there.",
        ehLoja = true,
        x = 12, y = 3,
        itens = {
            { id = "armadura_couro_cru",      preco = 25 },
            { id = "armadura_couro_batido",   preco = 40 },
            { id = "armadura_escamas_bronze", preco = 75 },
            { id = "anel_cobre",              preco = 35 },
            { id = "anel_podanza",            preco = 95 },
            { id = "anel_armanza",            preco = 110 },
        }
    },
    {
        id = "loja_pocoes_vila",
        nome = "Alchemist Mira",
        titulo = "Potions & Buffs Shop",
        sprite = "mercador_pocoes",
        fala = "Healing elixirs, mana potions, and combat tonics! Bring plenty for the sewers.",
        ehLoja = true,
        x = 3, y = 9,
        itens = {
            { id = "pocao_cura_leve",     preco = 8 },
            { id = "pocao_cura_moderada", preco = 18 },
            { id = "pocao_hanzana",       preco = 12 },
            { id = "pedra_amolar",        preco = 30 },
            { id = "pocao_podanza",       preco = 45 },
            { id = "pocao_armanza",       preco = 45 },
        }
    },
}

-- Merchants found throughout the 36 floors of the dungeon
Npcs.mercadores = {
    -- FLOORS 1–6 (2 merchants: 2 and 5)
    {
        andar = 2, nome = "Brakko the Scrapper", titulo = "Scrap Dealer", sprite = "mercador_armas",
        fala = "It ain't pretty, but it cracks goblin skulls like watermelons!",
        itens = {
            { id = "faca_pedra",         preco = 14 },
            { id = "porrete_osso",       preco = 12 },
            { id = "armadura_couro_cru", preco = 25 },
            { id = "pocao_cura_leve",    preco = 8 },
        }
    },
    {
        andar = 5, nome = "Blacksmith Doran", titulo = "Bronze Artificer", sprite = "mercador_armas",
        fala = "The goblin chief is just below. Don't go down there with stone and bone!",
        itens = {
            { id = "espada_bronze",         preco = 35 },
            { id = "machado_bronze",        preco = 38 },
            { id = "armadura_couro_batido", preco = 40 },
            { id = "pocao_cura_moderada",   preco = 18 },
        }
    },

    -- FLOORS 7–12 (2 merchants: 8 and 11)
    {
        andar = 8, nome = "Crawler Vael", titulo = "Subterranean Hunter", sprite = "mercador_pocoes",
        fala = "Drink this and you'll hit as hard as a sledgehammer.",
        itens = {
            { id = "pocao_podanza",           preco = 45 },
            { id = "lanca_bronze",            preco = 40 },
            { id = "armadura_escamas_bronze", preco = 75 },
            { id = "pocao_hanzanabil",        preco = 25 },
        }
    },
    {
        andar = 11, nome = "Captain Kaelen", titulo = "Deserter Guard", sprite = "mercador_armaduras",
        fala = "I left the royal guard, but I still have the finest iron weapons.",
        itens = {
            { id = "espada_ferro",     preco = 55 },
            { id = "martelo_ferro",    preco = 64 },
            { id = "cota_malha_ferro", preco = 110 },
            { id = "tonico_proeza",    preco = 30 },
        }
    },

    -- FLOORS 13–18 (2 merchants: 14 and 17)
    {
        andar = 14, nome = "Ignis", titulo = "Foundry Master", sprite = "mercador_armas",
        fala = "Steel tempered in lava never loses its edge. Careful not to burn your hands.",
        itens = {
            { id = "machado_ferro",    preco = 62 },
            { id = "machadinha_aco",   preco = 98 },
            { id = "pocao_bosana",     preco = 35 },
            { id = "anel_vitalidade",  preco = 165 },
        }
    },
    {
        andar = 17, nome = "Armorer Vulcan", titulo = "Imperial Smith", sprite = "mercador_armaduras",
        fala = "Real weapons for anyone planning to challenge the Wyvern.",
        itens = {
            { id = "espada_aco",   preco = 95 },
            { id = "alabarda_aco", preco = 105 },
            { id = "placas_aco",   preco = 180 },
            { id = "pocao_furia",  preco = 50 },
        }
    },

    -- FLOORS 19–24 (2 merchants: 20 and 23)
    {
        andar = 20, nome = "Sylvan the Scribe", titulo = "Spectral Scholar", sprite = "mercador_pocoes",
        fala = "Death froze me here centuries ago... yet commerce remains eternal.",
        itens = {
            { id = "pocao_xibalahanzaril", preco = 55 },
            { id = "pocao_armanza",        preco = 45 },
            { id = "varinha_prateada",     preco = 110 },
            { id = "anel_eter",            preco = 120 },
        }
    },
    {
        andar = 23, nome = "Freya", titulo = "Banished Valkyrie", sprite = "mercador_armas",
        fala = "Silver wards off the horrors of the crypt. Take sacred steel with you.",
        itens = {
            { id = "lamina_prata",       preco = 115 },
            { id = "martelo_guerra_aco", preco = 100 },
            { id = "armadura_prata",     preco = 230 },
            { id = "anel_armanza",       preco = 110 },
        }
    },

    -- FLOORS 25–30 (2 merchants: 26 and 29)
    {
        andar = 26, nome = "Unit RX-77", titulo = "Merchant Android", sprite = "mercador_armaduras",
        fala = "BEEP. Supply protocol active. Organic currency accepted.",
        itens = {
            { id = "montante_titanio",     preco = 185 },
            { id = "maca_estelar_titanio", preco = 175 },
            { id = "armadura_titanio",     preco = 350 },
            { id = "tonico_proeza",        preco = 30 },
        }
    },
    {
        andar = 29, nome = "Dr. Synthex", titulo = "Renegade Biochemist", sprite = "mercador_pocoes",
        fala = "My purified formulas regenerate cellular tissue instantaneously.",
        itens = {
            { id = "pocao_dalibosilbosana", preco = 120 },
            { id = "pocao_podanza",         preco = 45 },
            { id = "pocao_armanza",         preco = 45 },
            { id = "pocao_furia",           preco = 50 },
        }
    },

    -- FLOORS 31–36 (2 merchants: 32 and 35)
    {
        andar = 32, nome = "Xur'Koth", titulo = "Void Merchant", sprite = "mercador_armas",
        fala = "The abyss devours all... save the gleam of gold and the strength of adamantine.",
        itens = {
            { id = "glaive_adamante",      preco = 200 },
            { id = "tridente_profundezas", preco = 185 },
            { id = "armadura_adamante",    preco = 420 },
            { id = "anel_vitalidade",      preco = 165 },
        }
    },
    {
        andar = 35, nome = "The Bosano Hermit", titulo = "Keeper of the Spark", sprite = "mercador_pocoes",
        fala = "You have reached the threshold of the end. Take the primordial relics for the final battle.",
        itens = {
            { id = "espada_bosana",         preco = 600 },
            { id = "armadura_bosana",       preco = 900 },
            { id = "pocao_dalibosilbosana", preco = 120 },
            { id = "tonico_proeza",         preco = 30 },
        }
    },
}

Npcs.andares = {
    {
        andar = 1,
        id = "batedor_ruinas",
        nome = "Scout Torm",
        titulo = "Guardian of the Ruins",
        sprite = "npc",
        dialogoId = "batedor_ruinas",
        ehLoja = false,
        x = 6, y = 2,
    },
    {
        andar = 7,
        id = "sobrevivente_esgoto",
        nome = "Old Stray",
        titulo = "Sludge Tracker",
        sprite = "velhinho_preto",
        dialogoId = "sobrevivente_esgoto",
        ehLoja = false,
        x = 6, y = 2,
    },
}

function Npcs.obterPorAndar(numAndar)
    local lista = {}
    for _, npc in ipairs(Npcs.andares or {}) do
        if npc.andar == numAndar then
            table.insert(lista, npc)
        end
    end
    return lista
end

function Npcs.obterMercadorPorAndar(numAndar)
    for _, npc in ipairs(Npcs.mercadores) do
        if npc.andar == numAndar then
            return npc
        end
    end
    return nil
end

return Npcs
