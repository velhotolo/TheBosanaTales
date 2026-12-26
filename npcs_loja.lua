-- =========================================================================
-- NPCS_LOJA.LUA — Merchant Registry and Stock by Power Level
-- =========================================================================
local NpcsLoja = {}

NpcsLoja.mercadores = {
    -- ---------------------------------------------------------------------
    -- ATO I: RUÍNAS DE PEDRA (Nível Baixo / Rústico)
    -- ---------------------------------------------------------------------
    [1] = {
        andar = 1,
        nome = "Old Man of the Forge",
        titulo = "Master Alchemist",
        fala = "The ruins are unforgiving, traveler. Take medicine before heading down.",
        itens = {
            { id = "pocao_cura_leve", preco = 8 },
            { id = "pocao_hanzana",   preco = 12 }
        }
    },
    [2] = {
        andar = 2,
        nome = "Brakko the Scrapper",
        titulo = "Scrap Dealer",
        fala = "It ain't pretty, but it cracks goblin skulls like watermelons!",
        itens = {
            { id = "faca_pedra",          preco = 14 },
            { id = "porrete_osso",        preco = 12 },
            { id = "armadura_couro_cru",  preco = 25 }
        }
    },
    [3] = {
        andar = 4,
        nome = "Mirtila",
        titulo = "Herb Gatherer",
        fala = "I picked these leaves in the harpy nest. They heal nasty wounds.",
        itens = {
            { id = "pocao_cura_leve",     preco = 8 },
            { id = "pocao_cura_moderada", preco = 18 },
            { id = "pocao_hanzana",       preco = 12 }
        }
    },
    [4] = {
        andar = 5,
        nome = "Blacksmith Doran",
        titulo = "Bronze Artificer",
        fala = "The goblin chief is just below. Don't go down there with stone and bone!",
        itens = {
            { id = "espada_bronze",          preco = 35 },
            { id = "machado_bronze",         preco = 38 },
            { id = "armadura_couro_batido", preco = 40 }
        }
    },

    -- ---------------------------------------------------------------------
    -- ATO II: ESGOTOS DE LODO (Nível Médio-Baixo / Bronze & Ferro)
    -- ---------------------------------------------------------------------
    [5] = {
        andar = 7,
        nome = "Gordor",
        titulo = "Sewer Smuggler",
        fala = "Finders keepers in the sludge. Pay in clean gold and it's yours.",
        itens = {
            { id = "adaga_ferro",             preco = 48 },
            { id = "armadura_escamas_bronze", preco = 75 },
            { id = "pocao_hanzanabil",        preco = 25 }
        }
    },
    [6] = {
        andar = 8,
        nome = "Crawler Vael",
        titulo = "Bat Hunter",
        fala = "Drink this and you'll hit as hard as a sledgehammer.",
        itens = {
            { id = "pocao_podanza",       preco = 45 },
            { id = "lanca_bronze",        preco = 40 },
            { id = "pocao_cura_moderada", preco = 18 }
        }
    },
    [7] = {
        andar = 10,
        nome = "Elion the Blind",
        titulo = "Subterranean Apothecary",
        fala = "I cannot see the dark, yet I can smell the power of the Bosano...",
        itens = {
            { id = "pocao_bosana",        preco = 35 },
            { id = "pocao_armanza",       preco = 45 },
            { id = "pocao_hanzanabil",    preco = 25 }
        }
    },
    [8] = {
        andar = 11,
        nome = "Captain Kaelen",
        titulo = "Deserter Guard",
        fala = "I left the royal guard, but I still have the finest iron weapons.",
        itens = {
            { id = "espada_ferro",     preco = 55 },
            { id = "martelo_ferro",    preco = 60 },
            { id = "cota_malha_ferro", preco = 110 }
        }
    },

    -- ---------------------------------------------------------------------
    -- ATO III: FORJA DE LAVA (Nível Médio / Ferro & Aço)
    -- ---------------------------------------------------------------------
    [9] = {
        andar = 14,
        nome = "Ignis",
        titulo = "Foundry Master",
        fala = "Steel tempered in lava never loses its edge. Careful not to burn your hands.",
        itens = {
            { id = "machado_ferro",    preco = 58 },
            { id = "machadinha_aco",   preco = 98 },
            { id = "cota_malha_ferro", preco = 110 }
        }
    },
    [10] = {
        andar = 16,
        nome = "Madame Vespera",
        titulo = "Fire Witch",
        fala = "Magma boils the soul. Bring concentrated essences so you don't melt.",
        itens = {
            { id = "pocao_bosana",        preco = 35 },
            { id = "pocao_xibalahanzaril",preco = 55 },
            { id = "pocao_podanza",       preco = 45 }
        }
    },
    [11] = {
        andar = 17,
        nome = "Armorer Vulcan",
        titulo = "Imperial Smith",
        fala = "Real weapons for anyone planning to challenge the Wyvern.",
        itens = {
            { id = "espada_aco",   preco = 95 },
            { id = "alabarda_aco", preco = 105 },
            { id = "placas_aco",   preco = 180 }
        }
    },

    -- ---------------------------------------------------------------------
    -- ATO IV: CRIPTA GÉLIDA (Nível Alto / Aço Temperado & Prata)
    -- ---------------------------------------------------------------------
    [12] = {
        andar = 20,
        nome = "Sylvan the Scribe",
        titulo = "Spectral Scholar",
        fala = "Death froze me here centuries ago... yet commerce remains eternal.",
        itens = {
            { id = "pocao_xibalahanzaril", preco = 55 },
            { id = "pocao_armanza",        preco = 45 },
            { id = "varinha_prateada",     preco = 110 }
        }
    },
    [13] = {
        andar = 22,
        nome = "Freya",
        titulo = "Banished Valkyrie",
        fala = "Silver wards off the horrors of the crypt. Take sacred steel with you.",
        itens = {
            { id = "lamina_prata",      preco = 115 },
            { id = "martelo_guerra_aco",preco = 100 },
            { id = "armadura_prata",    preco = 230 }
        }
    },

    -- ---------------------------------------------------------------------
    -- ATO V: SETOR HIGH-TECH (Nível Muito Alto / Titânio & Cibernética)
    -- ---------------------------------------------------------------------
    [14] = {
        andar = 26,
        nome = "Unit RX-77",
        titulo = "Merchant Android",
        fala = "BEEP. Supply protocol active. Organic currency accepted.",
        itens = {
            { id = "montante_titanio",     preco = 185 },
            { id = "maca_estelar_titanio", preco = 175 },
            { id = "armadura_titanio",     preco = 350 }
        }
    },
    [15] = {
        andar = 28,
        nome = "Dr. Synthex",
        titulo = "Renegade Biochemist",
        fala = "My purified formulas regenerate cellular tissue instantaneously.",
        itens = {
            { id = "pocao_dalibosilbosana", preco = 120 },
            { id = "pocao_podanza",          preco = 45 },
            { id = "pocao_armanza",          preco = 45 }
        }
    },

    -- ---------------------------------------------------------------------
    -- ATO VI: NÚCLEO DO ABISMO (Endgame / Obsidiana, Adamante & Bosano)
    -- ---------------------------------------------------------------------
    [16] = {
        andar = 32,
        nome = "Xur'Koth",
        titulo = "Void Merchant",
        fala = "The abyss devours all... save the gleam of gold and the strength of adamantine.",
        itens = {
            { id = "glaive_adamante",      preco = 200 },
            { id = "tridente_profundezas", preco = 185 },
            { id = "armadura_adamante",    preco = 420 }
        }
    },
    [17] = {
        andar = 35,
        nome = "The Bosano Hermit",
        titulo = "Keeper of the Spark",
        fala = "You have reached the threshold of the end. Take the primordial relics for the final battle.",
        itens = {
            { id = "espada_bosana",          preco = 600 },
            { id = "armadura_bosana",        preco = 900 },
            { id = "pocao_dalibosilbosana", preco = 120 }
        }
    }
}

-- Retorna os dados do mercador correspondente ao número do andar
function NpcsLoja.obterPorAndar(numAndar)
    for _, npc in ipairs(NpcsLoja.mercadores) do
        if npc.andar == numAndar then
            return npc
        end
    end
    return nil
end

return NpcsLoja