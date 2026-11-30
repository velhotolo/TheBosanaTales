-- =========================================================================
-- NPCS_LOJA.LUA — Registro de Mercadores e Estoque por Power Level
-- =========================================================================
local NpcsLoja = {}

NpcsLoja.mercadores = {
    -- ---------------------------------------------------------------------
    -- ATO I: RUÍNAS DE PEDRA (Nível Baixo / Rústico)
    -- ---------------------------------------------------------------------
    [1] = {
        andar = 1,
        nome = "Velho da Forja",
        titulo = "Mestre Alquimista",
        fala = "As ruínas são impiedosas, viajante. Leve remédio antes de descer.",
        itens = {
            { id = "pocao_cura_leve", preco = 8 },
            { id = "pocao_hanzana",   preco = 12 }
        }
    },
    [2] = {
        andar = 2,
        nome = "Brakko, o Sucateiro",
        titulo = "Vendedor de Sucata",
        fala = "Não é bonito, mas racha crânio de goblin igual melancia!",
        itens = {
            { id = "faca_pedra",          preco = 14 },
            { id = "porrete_osso",        preco = 12 },
            { id = "armadura_couro_cru",  preco = 25 }
        }
    },
    [3] = {
        andar = 4,
        nome = "Mirtila",
        titulo = "Coletora de Ervas",
        fala = "Colhi essas folhas no ninho das harpias. Curam feridas feias.",
        itens = {
            { id = "pocao_cura_leve",     preco = 8 },
            { id = "pocao_cura_moderada", preco = 18 },
            { id = "pocao_hanzana",       preco = 12 }
        }
    },
    [4] = {
        andar = 5,
        nome = "Ferreiro Doran",
        titulo = "Artífice do Bronze",
        fala = "O chefe goblin está logo abaixo. Não vá lá com pedra e osso!",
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
        titulo = "Contrabandista do Esgoto",
        fala = "Achado no lodo não é roubado. Pagando em ouro limpo, é seu.",
        itens = {
            { id = "adaga_ferro",             preco = 48 },
            { id = "armadura_escamas_bronze", preco = 75 },
            { id = "pocao_hanzanabil",        preco = 25 }
        }
    },
    [6] = {
        andar = 8,
        nome = "Rastejador Vael",
        titulo = "Caçador de Morcegos",
        fala = "Beba isso e você vai bater tão forte quanto uma marreta.",
        itens = {
            { id = "pocao_podanza",       preco = 45 },
            { id = "lanca_bronze",        preco = 40 },
            { id = "pocao_cura_moderada", preco = 18 }
        }
    },
    [7] = {
        andar = 10,
        nome = "Elion, o Cego",
        titulo = "Boticário Subterrâneo",
        fala = "Não vejo a escuridão, mas sinto o cheiro do poder do Bosano...",
        itens = {
            { id = "pocao_bosana",        preco = 35 },
            { id = "pocao_armanza",       preco = 45 },
            { id = "pocao_hanzanabil",    preco = 25 }
        }
    },
    [8] = {
        andar = 11,
        nome = "Capitão Kaelen",
        titulo = "Guarda Desertor",
        fala = "Larguei a guarda real, mas ainda tenho as melhores armas de ferro.",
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
        titulo = "Mestre da Fundição",
        fala = "O aço temperado na lava nunca perde o fio. Cuidado para não queimar as mãos.",
        itens = {
            { id = "machado_ferro",    preco = 58 },
            { id = "machadinha_aco",   preco = 98 },
            { id = "cota_malha_ferro", preco = 110 }
        }
    },
    [10] = {
        andar = 16,
        nome = "Madame Vespera",
        titulo = "Bruxa Ígnea",
        fala = "O magma ferve a alma. Leve essências concentradas para não derreter.",
        itens = {
            { id = "pocao_bosana",        preco = 35 },
            { id = "pocao_xibalahanzaril",preco = 55 },
            { id = "pocao_podanza",       preco = 45 }
        }
    },
    [11] = {
        andar = 17,
        nome = "Armeiro Vulcan",
        titulo = "Ferreiro Imperial",
        fala = "Armas de verdade para quem pretende desafiar o Wyvern.",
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
        nome = "Sylvan, o Escriba",
        titulo = "Erudito Espectral",
        fala = "A morte me congelou aqui séculos atrás... mas o comércio continua eterno.",
        itens = {
            { id = "pocao_xibalahanzaril", preco = 55 },
            { id = "pocao_armanza",        preco = 45 },
            { id = "varinha_prateada",     preco = 110 }
        }
    },
    [13] = {
        andar = 22,
        nome = "Freya",
        titulo = "Valquíria Banida",
        fala = "A prata afasta os horrores da cripta. Leve o aço sagrado com você.",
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
        nome = "Unidade RX-77",
        titulo = "Androide Mercante",
        fala = "BEEP. Protocolo de abastecimento ativo. Moeda orgânica aceita.",
        itens = {
            { id = "montante_titanio",     preco = 185 },
            { id = "maca_estelar_titanio", preco = 175 },
            { id = "armadura_titanio",     preco = 350 }
        }
    },
    [15] = {
        andar = 28,
        nome = "Dr. Synthex",
        titulo = "Bioquímico Renegado",
        fala = "Minhas drogas purificadas regeneram tecidos celulares instantaneamente.",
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
        titulo = "Mercador do Vazio",
        fala = "O abismo devora tudo... menos o brilho do ouro e a força do adamante.",
        itens = {
            { id = "glaive_adamante",      preco = 200 },
            { id = "tridente_profundezas", preco = 185 },
            { id = "armadura_adamante",    preco = 420 }
        }
    },
    [17] = {
        andar = 35,
        nome = "O Eremita Bosano",
        titulo = "Guardião da Centelha",
        fala = "Você chegou ao limiar do fim. Leve as relíquias primordiais para a batalha derradeira.",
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