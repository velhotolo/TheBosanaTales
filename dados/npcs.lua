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
            { id = "faca_pedra",         preco = 28 },
            { id = "porrete_osso",       preco = 24 },
            { id = "armadura_couro_cru", preco = 50 },
            { id = "pocao_cura_leve",    preco = 16 },
        }
    },
    {
        andar = 5, nome = "Blacksmith Doran", titulo = "Bronze Artificer", sprite = "mercador_armas",
        fala = "The goblin chief is just below. Don't go down there with stone and bone!",
        itens = {
            { id = "espada_bronze",         preco = 70 },
            { id = "machado_bronze",        preco = 80 },
            { id = "armadura_couro_batido", preco = 80 },
            { id = "pocao_cura_moderada",   preco = 36 },
        }
    },

    -- FLOORS 7–12 (2 merchants: 8 and 11)
    {
        andar = 8, nome = "Crawler Vael", titulo = "Subterranean Hunter", sprite = "mercador_pocoes",
        fala = "Drink this and you'll hit as hard as a sledgehammer.",
        itens = {
            { id = "pocao_podanza",           preco = 90 },
            { id = "lanca_bronze",            preco = 90 },
            { id = "armadura_escamas_bronze", preco = 180 },
            { id = "pocao_hanzanabil",        preco = 50 },
        }
    },
    {
        andar = 11, nome = "Captain Kaelen", titulo = "Deserter Guard", sprite = "mercador_armaduras",
        fala = "I left the royal guard, but I still have the finest iron weapons.",
        itens = {
            { id = "espada_ferro",     preco = 110 },
            { id = "martelo_ferro",    preco = 128 },
            { id = "cota_malha_ferro", preco = 220 },
            { id = "tonico_proeza",    preco = 60 },
        }
    },

    -- FLOORS 13–18 (2 merchants: 14 and 17)
    {
        andar = 14, nome = "Ignis", titulo = "Foundry Master", sprite = "mercador_armas",
        fala = "Steel tempered in lava never loses its edge. Careful not to burn your hands.",
        itens = {
            { id = "machado_ferro",    preco = 124 },
            { id = "machadinha_aco",   preco = 200 },
            { id = "pocao_bosana",     preco = 70 },
            { id = "anel_vitalidade",  preco = 370 },
        }
    },
    {
        andar = 17, nome = "Armorer Vulcan", titulo = "Imperial Smith", sprite = "mercador_armaduras",
        fala = "Real weapons for anyone planning to challenge the Wyvern.",
        itens = {
            { id = "espada_aco",   preco = 200 },
            { id = "alabarda_aco", preco = 210 },
            { id = "placas_aco",   preco = 360 },
            { id = "pocao_furia",  preco = 100 },
        }
    },

    -- FLOORS 19–24 (2 merchants: 20 and 23)
    {
        andar = 20, nome = "Sylvan the Scribe", titulo = "Spectral Scholar", sprite = "mercador_pocoes",
        fala = "Death froze me here centuries ago... yet commerce remains eternal.",
        itens = {
            { id = "pocao_xibalahanzaril", preco = 110 },
            { id = "pocao_armanza",        preco = 90 },
            { id = "varinha_prateada",     preco = 220 },
            { id = "anel_eter",            preco = 240 },
        }
    },
    {
        andar = 23, nome = "Freya", titulo = "Banished Valkyrie", sprite = "mercador_armas",
        fala = "Silver wards off the horrors of the crypt. Take sacred steel with you.",
        itens = {
            { id = "lamina_prata",       preco = 230 },
            { id = "martelo_guerra_aco", preco = 200 },
            { id = "armadura_prata",     preco = 560 },
            { id = "anel_armanza",       preco = 220 },
        }
    },

    -- FLOORS 25–30 (2 merchants: 26 and 29)
    {
        andar = 26, nome = "Unit RX-77", titulo = "Merchant Android", sprite = "mercador_armaduras",
        fala = "BEEP. Supply protocol active. Organic currency accepted.",
        itens = {
            { id = "montante_titanio",     preco = 360 },
            { id = "maca_estelar_titanio", preco = 360 },
            { id = "armadura_titanio",     preco = 700 },
            { id = "tonico_proeza",        preco = 60 },
        }
    },
    {
        andar = 29, nome = "Dr. Synthex", titulo = "Renegade Biochemist", sprite = "mercador_pocoes",
        fala = "My purified formulas regenerate cellular tissue instantaneously.",
        itens = {
            { id = "pocao_dalibosilbosana", preco = 240 },
            { id = "pocao_podanza",         preco = 90 },
            { id = "pocao_armanza",         preco = 90 },
            { id = "pocao_furia",           preco = 100 },
        }
    },

    -- FLOORS 31–36 (2 merchants: 32 and 35)
    {
        andar = 32, nome = "Xur'Koth", titulo = "Void Merchant", sprite = "mercador_armas",
        fala = "The abyss devours all... save the gleam of gold and the strength of adamantine.",
        itens = {
            { id = "glaive_adamante",      preco = 400 },
            { id = "tridente_profundezas", preco = 280 },
            { id = "armadura_adamante",    preco = 840 },
            { id = "anel_vitalidade",      preco = 340 },
        }
    },
    {
        andar = 35, nome = "The Bosano Hermit", titulo = "Keeper of the Spark", sprite = "mercador_pocoes",
        fala = "You have reached the threshold of the end. Take the primordial relics for the final battle.",
        itens = {
            { id = "espada_bosana",         preco = 1800 },
            { id = "armadura_bosana",       preco = 1900 },
            { id = "pocao_dalibosilbosana", preco = 240 },
            { id = "tonico_proeza",         preco = 60 },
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
        andar = 4,
        id = "catador_de_sucata",
        nome = "Catador Jeuri",
        titulo = "Scavenger",
        sprite = "npc",
        dialogoId = "catador_de_sucata",
        ehLoja = false,
        x = 4, y = 2,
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
    {
        andar = 8,
        id = "sabio_do_esgoto",
        nome = "Sage Tobias Malloney",
        titulo = "The Ezergonal Sage",
        sprite = "velhinho_preto",
        dialogoId = "sabio_do_esgoto",
        ehLoja = false,
        x = 5, y = 2,
    },
    {
        andar = 12,
        id = "sabio_do_esgoto",
        nome = "Sage Tobias Malloney",
        titulo = "The Ezergonal Sage",
        sprite = "velhinho_preto",
        dialogoId = "sabio_do_esgoto",
        ehLoja = false,
        x = 5, y = 2,
    },
    {
        andar = 16,
        id = "sabio_do_esgoto",
        nome = "Sage Tobias Malloney",
        titulo = "The Ezergonal Sage",
        sprite = "velhinho_preto",
        dialogoId = "sabio_do_esgoto",
        ehLoja = false,
        x = 5, y = 2,
    },
    {
        andar = 18,
        id = "sabio_do_esgoto",
        nome = "Sage Tobias Malloney",
        titulo = "The Ezergonal Sage",
        sprite = "velhinho_preto",
        dialogoId = "sabio_do_esgoto",
        ehLoja = false,
        x = 5, y = 2,
    },
    {
        andar = 21,
        id = "sabio_do_esgoto",
        nome = "Sage Tobias Malloney",
        titulo = "The Ezergonal Sage",
        sprite = "velhinho_preto",
        dialogoId = "sabio_do_esgoto",
        ehLoja = false,
        x = 5, y = 2,
    },
    {
        andar = 24,
        id = "sabio_do_esgoto",
        nome = "Sage Tobias Malloney",
        titulo = "The Ezergonal Sage",
        sprite = "velhinho_preto",
        dialogoId = "sabio_do_esgoto",
        ehLoja = false,
        x = 5, y = 2,
    },
    {
        andar = 28,
        id = "sabio_do_esgoto",
        nome = "Sage Tobias Malloney",
        titulo = "The Ezergonal Sage",
        sprite = "velhinho_preto",
        dialogoId = "sabio_do_esgoto",
        ehLoja = false,
        x = 5, y = 2,
    },
    {
        andar = 32,
        id = "sabio_do_esgoto",
        nome = "Sage Tobias Malloney",
        titulo = "The Ezergonal Sage",
        sprite = "velhinho_preto",
        dialogoId = "sabio_do_esgoto",
        ehLoja = false,
        x = 5, y = 2,
    },
    {
        andar = 34,
        id = "sabio_do_esgoto",
        nome = "Sage Tobias Malloney",
        titulo = "The Ezergonal Sage",
        sprite = "velhinho_preto",
        dialogoId = "sabio_do_esgoto",
        ehLoja = false,
        x = 5, y = 2,
    },
    -- =====================================================================
    -- +12 DUNGEON NPCS (2 PER ACT: MAD CHARACTERS, MONSTER TIPS & 8 GIFTS!)
    -- =====================================================================
    -- ACT I: STONE RUINS (Floors 1-6)
    {
        andar = 2,
        id = "npc_cartografo",
        nome = "Cartographer Pip",
        titulo = "Lost Surveyor",
        sprite = "npc_cartografo",
        dialogoId = "npc_cartografo",
        flagPresente = "presente_npc_cartografo",
        ehLoja = false,
        x = 8, y = 3,
    },
    {
        andar = 5,
        id = "npc_cavaleiro_ferido",
        nome = "Sir Gareth",
        titulo = "Wounded Knight",
        sprite = "npc_cavaleiro_ferido",
        dialogoId = "npc_cavaleiro_ferido",
        flagPresente = "presente_npc_cavaleiro_ferido",
        ehLoja = false,
        x = 8, y = 3,
    },

    -- ACT II: SLUDGE SEWERS (Floors 7-12)
    {
        andar = 9,
        id = "npc_contrabandista",
        nome = "Ratsbane Vex",
        titulo = "Sewer Smuggler",
        sprite = "npc_contrabandista",
        dialogoId = "npc_contrabandista",
        ehLoja = false,
        x = 6, y = 2,
    },
    {
        andar = 10,
        id = "npc_alquimista_louco",
        nome = "Barnaby the Frothing",
        titulo = "Mad Alchemist",
        sprite = "npc_alquimista_louco",
        dialogoId = "npc_alquimista_louco",
        flagPresente = "presente_npc_alquimista_louco",
        ehLoja = false,
        x = 6, y = 2,
    },

    -- ACT III: LAVA FORGE (Floors 13-18)
    {
        andar = 13,
        id = "npc_minerador",
        nome = "Digby Ashbeard",
        titulo = "Trapped Miner",
        sprite = "npc_minerador",
        dialogoId = "npc_minerador",
        ehLoja = false,
        x = 6, y = 2,
    },
    {
        andar = 15,
        id = "npc_ferreiro_anao",
        nome = "Dwarf Smith Brokk",
        titulo = "Forge Veteran",
        sprite = "npc_ferreiro_anao",
        dialogoId = "npc_ferreiro_anao",
        flagPresente = "presente_npc_ferreiro_anao",
        ehLoja = false,
        x = 6, y = 2,
    },

    -- ACT IV: FROZEN CRYPT (Floors 19-24)
    {
        andar = 19,
        id = "npc_eremita_gelo",
        nome = "Hermit Orin",
        titulo = "Frost Recluse",
        sprite = "npc_eremita_gelo",
        dialogoId = "npc_eremita_gelo",
        flagPresente = "presente_npc_eremita_gelo",
        ehLoja = false,
        x = 6, y = 2,
    },
    {
        andar = 22,
        id = "npc_espirito_sabio",
        nome = "Archivist Maelor",
        titulo = "Spectral Librarian",
        sprite = "npc_espirito_sabio",
        dialogoId = "npc_espirito_sabio",
        ehLoja = false,
        x = 6, y = 2,
    },

    -- ACT V: HIGH-TECH SECTOR (Floors 25-30)
    {
        andar = 25,
        id = "npc_engenheiro",
        nome = "Tech-Clerk Otto",
        titulo = "Maintenance Crew",
        sprite = "npc_engenheiro",
        dialogoId = "npc_engenheiro",
        flagPresente = "presente_npc_engenheiro",
        ehLoja = false,
        x = 6, y = 2,
    },
    {
        andar = 28,
        id = "npc_hacker",
        nome = "Nyx-09",
        titulo = "Rogue Hacker",
        sprite = "npc_hacker",
        dialogoId = "npc_hacker",
        flagPresente = "presente_npc_hacker",
        ehLoja = false,
        x = 8, y = 3,
    },

    -- ACT VI: ABYSS CORE (Floors 31-36)
    {
        andar = 31,
        id = "npc_prisioneiro",
        nome = "Hollow Jack",
        titulo = "Forgotten Prisoner",
        sprite = "npc_prisioneiro",
        dialogoId = "npc_prisioneiro",
        ehLoja = false,
        x = 6, y = 2,
    },
    {
        andar = 33,
        id = "npc_oraculo_vazio",
        nome = "Oracle Nyxara",
        titulo = "Seer of the Void",
        sprite = "npc_oraculo_vazio",
        dialogoId = "npc_oraculo_vazio",
        flagPresente = "presente_npc_oraculo_vazio",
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
