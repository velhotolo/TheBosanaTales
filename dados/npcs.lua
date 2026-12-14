-- =========================================================================
-- DADOS/NPCS.LUA — NPCs da Vila Inicial (Andar 0) e Mercadores (Andares 1-36)
-- Para criar um mercador novo, basta adicionar uma entrada em `mercadores`.
-- =========================================================================
local Npcs = {}

-- NPCs fixos da Vila Inicial de Peasantbulil (Andar 0)
Npcs.vila = {
    {
        id = "velhinho_preto",
        nome = "Velho Bosana",
        titulo = "Ancião da Vila",
        sprite = "velhinho_preto",
        dialogoId = "velhinho_peasantbulil",
        ehLoja = false,
        x = 7, y = 5, -- bem perto da fonte central (8, 6)
    },
    {
        id = "loja_armas_vila",
        nome = "Ferreiro Garrik",
        titulo = "Loja de Armas",
        sprite = "mercador_armas",
        fala = "Aço fresco da bigorna! Não entre nas ruínas de Peasantbulil de mãos abanando.",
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
        nome = "Armeira Brena",
        titulo = "Loja de Armaduras & Anéis",
        sprite = "mercador_armaduras",
        fala = "Um bom couro e um anel firme mantêm seus ossos inteiros lá embaixo.",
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
        nome = "Alquimista Mira",
        titulo = "Loja de Poções & Buffs",
        sprite = "mercador_pocoes",
        fala = "Elixires de cura, mana e tônicos de combate! Leve de sobra para o esgoto.",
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

-- Mercadores encontrados ao longo dos 36 andares da masmorra
Npcs.mercadores = {
    -- ANDARES 1–6 (2 mercadores: 2 e 5)
    {
        andar = 2, nome = "Brakko, o Sucateiro", titulo = "Vendedor de Sucata", sprite = "mercador_armas",
        fala = "Não é bonito, mas racha crânio de goblin igual melancia!",
        itens = {
            { id = "faca_pedra",         preco = 14 },
            { id = "porrete_osso",       preco = 12 },
            { id = "armadura_couro_cru", preco = 25 },
            { id = "pocao_cura_leve",    preco = 8 },
        }
    },
    {
        andar = 5, nome = "Ferreiro Doran", titulo = "Artífice do Bronze", sprite = "mercador_armas",
        fala = "O chefe goblin está logo abaixo. Não vá lá com pedra e osso!",
        itens = {
            { id = "espada_bronze",         preco = 35 },
            { id = "machado_bronze",        preco = 38 },
            { id = "armadura_couro_batido", preco = 40 },
            { id = "pocao_cura_moderada",   preco = 18 },
        }
    },

    -- ANDARES 7–12 (2 mercadores: 8 e 11)
    {
        andar = 8, nome = "Rastejador Vael", titulo = "Caçador Subterrâneo", sprite = "mercador_pocoes",
        fala = "Beba isso e você vai bater tão forte quanto uma marreta.",
        itens = {
            { id = "pocao_podanza",           preco = 45 },
            { id = "lanca_bronze",            preco = 40 },
            { id = "armadura_escamas_bronze", preco = 75 },
            { id = "pocao_hanzanabil",        preco = 25 },
        }
    },
    {
        andar = 11, nome = "Capitão Kaelen", titulo = "Guarda Desertor", sprite = "mercador_armaduras",
        fala = "Larguei a guarda real, mas ainda tenho as melhores armas de ferro.",
        itens = {
            { id = "espada_ferro",     preco = 55 },
            { id = "martelo_ferro",    preco = 64 },
            { id = "cota_malha_ferro", preco = 110 },
            { id = "tonico_proeza",    preco = 30 },
        }
    },

    -- ANDARES 13–18 (2 mercadores: 14 e 17)
    {
        andar = 14, nome = "Ignis", titulo = "Mestre da Fundição", sprite = "mercador_armas",
        fala = "O aço temperado na lava nunca perde o fio. Cuidado para não queimar as mãos.",
        itens = {
            { id = "machado_ferro",    preco = 62 },
            { id = "machadinha_aco",   preco = 98 },
            { id = "pocao_bosana",     preco = 35 },
            { id = "anel_vitalidade",  preco = 165 },
        }
    },
    {
        andar = 17, nome = "Armeiro Vulcan", titulo = "Ferreiro Imperial", sprite = "mercador_armaduras",
        fala = "Armas de verdade para quem pretende desafiar o Wyvern.",
        itens = {
            { id = "espada_aco",   preco = 95 },
            { id = "alabarda_aco", preco = 105 },
            { id = "placas_aco",   preco = 180 },
            { id = "pocao_furia",  preco = 50 },
        }
    },

    -- ANDARES 19–24 (2 mercadores: 20 e 23)
    {
        andar = 20, nome = "Sylvan, o Escriba", titulo = "Erudito Espectral", sprite = "mercador_pocoes",
        fala = "A morte me congelou aqui séculos atrás... mas o comércio continua eterno.",
        itens = {
            { id = "pocao_xibalahanzaril", preco = 55 },
            { id = "pocao_armanza",        preco = 45 },
            { id = "varinha_prateada",     preco = 110 },
            { id = "anel_eter",            preco = 120 },
        }
    },
    {
        andar = 23, nome = "Freya", titulo = "Valquíria Banida", sprite = "mercador_armas",
        fala = "A prata afasta os horrores da cripta. Leve o aço sagrado com você.",
        itens = {
            { id = "lamina_prata",       preco = 115 },
            { id = "martelo_guerra_aco", preco = 100 },
            { id = "armadura_prata",     preco = 230 },
            { id = "anel_armanza",       preco = 110 },
        }
    },

    -- ANDARES 25–30 (2 mercadores: 26 e 29)
    {
        andar = 26, nome = "Unidade RX-77", titulo = "Androide Mercante", sprite = "mercador_armaduras",
        fala = "BEEP. Protocolo de abastecimento ativo. Moeda orgânica aceita.",
        itens = {
            { id = "montante_titanio",     preco = 185 },
            { id = "maca_estelar_titanio", preco = 175 },
            { id = "armadura_titanio",     preco = 350 },
            { id = "tonico_proeza",        preco = 30 },
        }
    },
    {
        andar = 29, nome = "Dr. Synthex", titulo = "Bioquímico Renegado", sprite = "mercador_pocoes",
        fala = "Minhas fórmulas purificadas regeneram tecidos celulares instantaneamente.",
        itens = {
            { id = "pocao_dalibosilbosana", preco = 120 },
            { id = "pocao_podanza",         preco = 45 },
            { id = "pocao_armanza",         preco = 45 },
            { id = "pocao_furia",           preco = 50 },
        }
    },

    -- ANDARES 31–36 (2 mercadores: 32 e 35)
    {
        andar = 32, nome = "Xur'Koth", titulo = "Mercador do Vazio", sprite = "mercador_armas",
        fala = "O abismo devora tudo... menos o brilho do ouro e a força do adamante.",
        itens = {
            { id = "glaive_adamante",      preco = 200 },
            { id = "tridente_profundezas", preco = 185 },
            { id = "armadura_adamante",    preco = 420 },
            { id = "anel_vitalidade",      preco = 165 },
        }
    },
    {
        andar = 35, nome = "O Eremita Bosano", titulo = "Guardião da Centelha", sprite = "mercador_pocoes",
        fala = "Você chegou ao limiar do fim. Leve as relíquias primordiais para a batalha derradeira.",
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
        nome = "Batedor Torm",
        titulo = "Guardião das Ruínas",
        sprite = "npc",
        dialogoId = "batedor_ruinas",
        ehLoja = false,
        x = 6, y = 2,
    },
    {
        andar = 7,
        id = "sobrevivente_esgoto",
        nome = "Vira-Lata Velho",
        titulo = "Rastreador do Lodo",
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
