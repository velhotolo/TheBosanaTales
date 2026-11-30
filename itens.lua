-- =========================================================================
-- ITENS.LUA — Catálogo Completo de Itens e Equipamentos (Sistema Bosano)
-- =========================================================================
local Itens = {}

-- -------------------------------------------------------------------------
-- 1. CATÁLOGO GERAL DE ITENS
-- -------------------------------------------------------------------------
Itens.catalogo = {
    -- =====================================================================
    -- POÇÕES & CONSUMÍVEIS
    -- =====================================================================
    pocao_cura_leve = {
        id = "pocao_cura_leve",
        nome = "Poção de Cura Leve",
        tipo = "pocao",
        empilhavel = true,
        maxPilha = 12,
        preco = 8,
        cura = 5,
        usar = function(self, alvo)
            if alvo.hp >= alvo.maxHp then
                return false, alvo.nome .. " já está com a vida cheia!"
            end
            alvo.hp = math.min(alvo.maxHp, alvo.hp + 5)
            return true, alvo.nome .. " recuperou 5 HP!"
        end
    },

    pocao_cura_moderada = {
        id = "pocao_cura_moderada",
        nome = "Poção de Cura Moderada",
        tipo = "pocao",
        empilhavel = true,
        maxPilha = 12,
        preco = 18,
        cura = 10,
        usar = function(self, alvo)
            if alvo.hp >= alvo.maxHp then
                return false, alvo.nome .. " já está com a vida cheia!"
            end
            alvo.hp = math.min(alvo.maxHp, alvo.hp + 10)
            return true, alvo.nome .. " recuperou 10 HP!"
        end
    },

    pocao_bosana = {
        id = "pocao_bosana",
        nome = "Poção Bosana",
        tipo = "pocao",
        empilhavel = true,
        maxPilha = 12,
        preco = 35,
        cura = 20,
        usar = function(self, alvo)
            if alvo.hp >= alvo.maxHp then
                return false, alvo.nome .. " já está com a vida cheia!"
            end
            alvo.hp = math.min(alvo.maxHp, alvo.hp + 20)
            return true, alvo.nome .. " recuperou 20 HP com a bênção Bosana!"
        end
    },

    -- Alias de compatibilidade com versões antigas
    pocao_vida = {
        id = "pocao_vida",
        nome = "Poção de Vida",
        tipo = "pocao",
        empilhavel = true,
        maxPilha = 12,
        preco = 35,
        cura = 20,
        usar = function(self, alvo)
            if alvo.hp >= alvo.maxHp then
                return false, alvo.nome .. " já está com a vida cheia!"
            end
            alvo.hp = math.min(alvo.maxHp, alvo.hp + 20)
            return true, alvo.nome .. " recuperou 20 HP!"
        end
    },

    pocao_dalibosilbosana = {
        id = "pocao_dalibosilbosana",
        nome = "Poção DaliBosilBosana",
        tipo = "pocao",
        empilhavel = true,
        maxPilha = 6,
        preco = 120,
        usar = function(self, alvo)
            if alvo.hp >= alvo.maxHp then
                return false, alvo.nome .. " já está em sua plenitude física!"
            end
            local curado = alvo.maxHp - alvo.hp
            alvo.hp = alvo.maxHp
            return true, alvo.nome .. " restaurou toda a sua vitalidade (+" .. curado .. " HP)!"
        end
    },

    pocao_hanzana = {
        id = "pocao_hanzana",
        nome = "Poção Hanzana",
        tipo = "pocao",
        empilhavel = true,
        maxPilha = 12,
        preco = 12,
        usar = function(self, alvo)
            if (alvo.mana or 0) >= (alvo.maxMana or 0) then
                return false, alvo.nome .. " já está com a reserva de mana completa!"
            end
            alvo.mana = math.min(alvo.maxMana, (alvo.mana or 0) + 5)
            return true, alvo.nome .. " canalizou +5 de Mana!"
        end
    },

    pocao_hanzanabil = {
        id = "pocao_hanzanabil",
        nome = "Poção Hanzanabil",
        tipo = "pocao",
        empilhavel = true,
        maxPilha = 12,
        preco = 25,
        usar = function(self, alvo)
            if (alvo.mana or 0) >= (alvo.maxMana or 0) then
                return false, alvo.nome .. " já está com a reserva de mana completa!"
            end
            alvo.mana = math.min(alvo.maxMana, (alvo.mana or 0) + 10)
            return true, alvo.nome .. " expandiu seu éter (+10 de Mana)!"
        end
    },

    pocao_xibalahanzaril = {
        id = "pocao_xibalahanzaril",
        nome = "Poção Xibalahanzaril",
        tipo = "pocao",
        empilhavel = true,
        maxPilha = 12,
        preco = 55,
        usar = function(self, alvo)
            if (alvo.mana or 0) >= (alvo.maxMana or 0) then
                return false, alvo.nome .. " já está com a reserva de mana completa!"
            end
            alvo.mana = math.min(alvo.maxMana, (alvo.mana or 0) + 20)
            return true, alvo.nome .. " bebeu a essência primordial (+20 de Mana)!"
        end
    },

    pocao_podanza = {
        id = "pocao_podanza",
        nome = "Poção de Podanza",
        tipo = "pocao",
        empilhavel = true,
        maxPilha = 6,
        preco = 45,
        usar = function(self, alvo)
            alvo.buffPodanza = 5
            alvo.turnosPodanza = 3
            return true, alvo.nome .. " sente o sangue ferver: +5 POD por 3 turnos!"
        end
    },

    pocao_armanza = {
        id = "pocao_armanza",
        nome = "Poção de Armanza",
        tipo = "pocao",
        empilhavel = true,
        maxPilha = 6,
        preco = 45,
        usar = function(self, alvo)
            alvo.turnosArmadura = 3
            alvo.absorcaoArmadura = (alvo.absorcaoArmadura or 0) + 5
            return true, alvo.nome .. " endureceu a pele: absorve 5 de dano por 3 turnos!"
        end
    },

    -- =====================================================================
    -- ARMAS (BÔNUS +1 ATÉ +4 POR TIER DE MATERIAL)
    -- =====================================================================

    -- --- TIER RÚSTICO (+1 Bônus) ---
    adaga_madeira = {
        id = "adaga_madeira", nome = "Adaga de Madeira", tipo = "arma",
        bonus = 1, dano = 1, material = "madeira", subtipo = "adaga", preco = 10
    },
    porrete_osso = {
        id = "porrete_osso", nome = "Porrete de Osso", tipo = "arma",
        bonus = 1, dano = 1, material = "osso", subtipo = "maca", preco = 12
    },
    faca_pedra = {
        id = "faca_pedra", nome = "Faca Lascada de Pedra", tipo = "arma",
        bonus = 1, dano = 1, material = "pedra", subtipo = "adaga", preco = 14
    },
    lanca_bambu = {
        id = "lanca_bambu", nome = "Lança de Bambu Pontudo", tipo = "arma",
        bonus = 1, dano = 1, material = "madeira", subtipo = "lanca", preco = 15
    },
    machado_pedra = {
        id = "machado_pedra", nome = "Machado Rústico de Pedra", tipo = "arma",
        bonus = 1, dano = 1, material = "pedra", subtipo = "machado", preco = 18
    },
    varinha_lascada = {
        id = "varinha_lascada", nome = "Varinha Lascada", tipo = "arma",
        bonus = 1, dano = 1, material = "madeira", subtipo = "cajado", preco = 16
    },
    clava_madeira = {
        id = "clava_madeira", nome = "Clava Nodosa de Carvalho", tipo = "arma",
        bonus = 1, dano = 1, material = "madeira", subtipo = "maca", preco = 15
    },

    -- --- TIER BRONZE (+2 Bônus) ---
    adaga_bronze = {
        id = "adaga_bronze", nome = "Adaga de Bronze", tipo = "arma",
        bonus = 2, dano = 2, material = "bronze", subtipo = "adaga", preco = 30
    },
    espada_bronze = {
        id = "espada_bronze", nome = "Espada Curta de Bronze", tipo = "arma",
        bonus = 2, dano = 2, material = "bronze", subtipo = "espada", preco = 35
    },
    machado_bronze = {
        id = "machado_bronze", nome = "Machado de Bronze", tipo = "arma",
        bonus = 2, dano = 2, material = "bronze", subtipo = "machado", preco = 38
    },
    maca_bronze = {
        id = "maca_bronze", nome = "Maça Pesada de Bronze", tipo = "arma",
        bonus = 2, dano = 2, material = "bronze", subtipo = "maca", preco = 36
    },
    lanca_bronze = {
        id = "lanca_bronze", nome = "Lança com Ponta de Bronze", tipo = "arma",
        bonus = 2, dano = 2, material = "bronze", subtipo = "lanca", preco = 40
    },
    cajado_bronze = {
        id = "cajado_bronze", nome = "Cajado com Anel de Bronze", tipo = "arma",
        bonus = 2, dano = 2, material = "bronze", subtipo = "cajado", preco = 42
    },

    -- --- TIER FERRO (+2 Bônus Reforçado) ---
    adaga_ferro = {
        id = "adaga_ferro", nome = "Stiletto de Ferro", tipo = "arma",
        bonus = 2, dano = 2, material = "ferro", subtipo = "adaga", preco = 48
    },
    espada_ferro = {
        id = "espada_ferro", nome = "Espada Longa de Ferro", tipo = "arma",
        bonus = 2, dano = 2, material = "ferro", subtipo = "espada", preco = 55
    },
    machado_ferro = {
        id = "machado_ferro", nome = "Machado de Guerra de Ferro", tipo = "arma",
        bonus = 2, dano = 2, material = "ferro", subtipo = "machado", preco = 58
    },
    martelo_ferro = {
        id = "martelo_ferro", nome = "Martelo Forjado de Ferro", tipo = "arma",
        bonus = 2, dano = 2, material = "ferro", subtipo = "martelo", preco = 60
    },
    lanca_ferro = {
        id = "lanca_ferro", nome = "Pique de Guarda de Ferro", tipo = "arma",
        bonus = 2, dano = 2, material = "ferro", subtipo = "lanca", preco = 54
    },
    cajado_freixo = {
        id = "cajado_freixo", nome = "Cajado de Freixo Encantado", tipo = "arma",
        bonus = 2, dano = 2, material = "madeira", subtipo = "cajado", preco = 56
    },

    -- --- TIER AÇO & PRATA (+3 Bônus) ---
    rapieira_aco = {
        id = "rapieira_aco", nome = "Rapieira Fina de Aço", tipo = "arma",
        bonus = 3, dano = 3, material = "aco", subtipo = "espada", preco = 85
    },
    espada_aco = {
        id = "espada_aco", nome = "Espada Larga de Aço Temperado", tipo = "arma",
        bonus = 3, dano = 3, material = "aco", subtipo = "espada", preco = 95
    },
    machadinha_aco = {
        id = "machadinha_aco", nome = "Machado Duplo de Aço", tipo = "arma",
        bonus = 3, dano = 3, material = "aco", subtipo = "machado", preco = 98
    },
    martelo_guerra_aco = {
        id = "martelo_guerra_aco", nome = "Martelo de Guerra de Aço", tipo = "arma",
        bonus = 3, dano = 3, material = "aco", subtipo = "martelo", preco = 100
    },
    alabarda_aco = {
        id = "alabarda_aco", nome = "Alabarda Polida de Aço", tipo = "arma",
        bonus = 3, dano = 3, material = "aco", subtipo = "lanca", preco = 105
    },
    lamina_prata = {
        id = "lamina_prata", nome = "Lâmina Espectral de Prata", tipo = "arma",
        bonus = 3, dano = 3, material = "prata", subtipo = "espada", preco = 115
    },
    varinha_prateada = {
        id = "varinha_prateada", nome = "Varinha com Fio de Prata", tipo = "arma",
        bonus = 3, dano = 3, material = "prata", subtipo = "cajado", preco = 110
    },
    foice_aco = {
        id = "foice_aco", nome = "Foice Afiada de Aço", tipo = "arma",
        bonus = 3, dano = 3, material = "aco", subtipo = "machado", preco = 92
    },

    -- --- TIER OBSIDIANA & TITÂNIO (+4 Bônus — Teto Padrão) ---
    cimitarra_obsidiana = {
        id = "cimitarra_obsidiana", nome = "Cimitarra de Obsidiana Negra", tipo = "arma",
        bonus = 4, dano = 4, material = "obsidiana", subtipo = "espada", preco = 160
    },
    montante_titanio = {
        id = "montante_titanio", nome = "Montante Maciço de Titânio", tipo = "arma",
        bonus = 4, dano = 4, material = "titanio", subtipo = "espada", preco = 185
    },
    machado_titanio = {
        id = "machado_titanio", nome = "Machado Algoz de Titânio", tipo = "arma",
        bonus = 4, dano = 4, material = "titanio", subtipo = "machado", preco = 190
    },
    maca_estelar_titanio = {
        id = "maca_estelar_titanio", nome = "Maça Estelar de Titânio", tipo = "arma",
        bonus = 4, dano = 4, material = "titanio", subtipo = "maca", preco = 175
    },
    lanca_obsidiana = {
        id = "lanca_obsidiana", nome = "Lança Espiral de Obsidiana", tipo = "arma",
        bonus = 4, dano = 4, material = "obsidiana", subtipo = "lanca", preco = 180
    },
    cetro_arcano_cristal = {
        id = "cetro_arcano_cristal", nome = "Cetro Arcano de Cristal Frio", tipo = "arma",
        bonus = 4, dano = 4, material = "cristal", subtipo = "cajado", preco = 195
    },
    tridente_profundezas = {
        id = "tridente_profundezas", nome = "Tridente Escavado do Abismo", tipo = "arma",
        bonus = 4, dano = 4, material = "titanio", subtipo = "lanca", preco = 185
    },
    glaive_adamante = {
        id = "glaive_adamante", nome = "Glaive Serrilhada de Adamante", tipo = "arma",
        bonus = 4, dano = 4, material = "adamante", subtipo = "espada", preco = 200
    },

    -- =====================================================================
    -- ARMAS BOSANAS (LENDÁRIAS / RARÍSSIMAS: +6 DE DANO)
    -- =====================================================================
    espada_bosana = {
        id = "espada_bosana", nome = "Lâmina Sagrada Bosana", tipo = "arma",
        bonus = 6, dano = 6, material = "éter_bosano", subtipo = "espada",
        raridade = "bosana", preco = 600
    },
    machado_bosano = {
        id = "machado_bosano", nome = "Machado Rachador Bosano", tipo = "arma",
        bonus = 6, dano = 6, material = "éter_bosano", subtipo = "machado",
        raridade = "bosana", preco = 600
    },
    lanca_bosana = {
        id = "lanca_bosana", nome = "Lança Perfuradora Bosana", tipo = "arma",
        bonus = 6, dano = 6, material = "éter_bosano", subtipo = "lanca",
        raridade = "bosana", preco = 600
    },
    martelo_bosano = {
        id = "martelo_bosano", nome = "Martelo Esmagador Bosano", tipo = "arma",
        bonus = 6, dano = 6, material = "éter_bosano", subtipo = "martelo",
        raridade = "bosana", preco = 600
    },
    cajado_bosano = {
        id = "cajado_bosano", nome = "Cajado Místico Bosano", tipo = "arma",
        bonus = 6, dano = 6, material = "éter_bosano", subtipo = "cajado",
        raridade = "bosana", preco = 600
    }
}

-- =====================================================================
    -- ARMADURAS (BÔNUS DE DEFESA +1 A +4 / BOSANA +6)
    -- =====================================================================
    armadura_couro_cru = {
        id = "armadura_couro_cru", nome = "Gibão de Couro Cru", tipo = "armadura",
        defesa = 1, bonus = 1, preco = 25
    }
    armadura_couro_batido = {
        id = "armadura_couro_batido", nome = "Couro Batido com Rebites", tipo = "armadura",
        defesa = 1, bonus = 1, preco = 40
    }
    armadura_escamas_bronze = {
        id = "armadura_escamas_bronze", nome = "Cota de Escamas de Bronze", tipo = "armadura",
        defesa = 2, bonus = 2, preco = 75
    }
    cota_malha_ferro = {
        id = "cota_malha_ferro", nome = "Cota de Malha de Ferro", tipo = "armadura",
        defesa = 2, bonus = 2, preco = 110
    }
    placas_aco = {
        id = "placas_aco", nome = "Armadura de Placas de Aço", tipo = "armadura",
        defesa = 3, bonus = 3, preco = 180
    }
    armadura_prata = {
        id = "armadura_prata", nome = "Peitoral de Prata Benzedor", tipo = "armadura",
        defesa = 3, bonus = 3, preco = 230
    }
    armadura_titanio = {
        id = "armadura_titanio", nome = "Couraça Blindada de Titânio", tipo = "armadura",
        defesa = 4, bonus = 4, preco = 350
    }
    armadura_adamante = {
        id = "armadura_adamante", nome = "Placas Abissais de Adamante", tipo = "armadura",
        defesa = 4, bonus = 4, preco = 420
    }
    armadura_bosana = {
        id = "armadura_bosana", nome = "Manto Sagrado Bosano", tipo = "armadura",
        defesa = 6, bonus = 6, raridade = "bosana", preco = 900
    }

-- -------------------------------------------------------------------------
-- 2. TABELAS DE LOOT PROGRESSIVO POR ANDAR (1 A 36)
-- -------------------------------------------------------------------------
local TABELA_LOOT = {
    -- Andares 1 a 6 (Ato I)
    [1] = {
        pocoes = { "pocao_cura_leve", "pocao_hanzana" },
        armas  = { "adaga_madeira", "porrete_osso", "faca_pedra", "lanca_bambu", "machado_pedra", "varinha_lascada" }
    },
    -- Andares 7 a 12 (Ato II)
    [2] = {
        pocoes = { "pocao_cura_leve", "pocao_cura_moderada", "pocao_hanzana", "pocao_hanzanabil" },
        armas  = { "adaga_bronze", "espada_bronze", "machado_bronze", "maca_bronze", "lanca_bronze", "cajado_bronze" }
    },
    -- Andares 13 a 18 (Ato III)
    [3] = {
        pocoes = { "pocao_cura_moderada", "pocao_bosana", "pocao_hanzanabil", "pocao_podanza", "pocao_armanza" },
        armas  = { "adaga_ferro", "espada_ferro", "machado_ferro", "martelo_ferro", "lanca_ferro", "cajado_freixo" }
    },
    -- Andares 19 a 24 (Ato IV)
    [4] = {
        pocoes = { "pocao_cura_moderada", "pocao_bosana", "pocao_hanzanabil", "pocao_xibalahanzaril", "pocao_podanza", "pocao_armanza" },
        armas  = { "rapieira_aco", "espada_aco", "machadinha_aco", "martelo_guerra_aco", "alabarda_aco", "lamina_prata", "varinha_prateada" }
    },
    -- Andares 25 a 30 (Ato V)
    [5] = {
        pocoes = { "pocao_bosana", "pocao_xibalahanzaril", "pocao_podanza", "pocao_armanza", "pocao_dalibosilbosana" },
        armas  = { "cimitarra_obsidiana", "montante_titanio", "machado_titanio", "maca_estelar_titanio", "lanca_obsidiana", "cetro_arcano_cristal" }
    },
    -- Andares 31 a 36 (Ato VI)
    [6] = {
        pocoes = { "pocao_bosana", "pocao_xibalahanzaril", "pocao_dalibosilbosana", "pocao_podanza", "pocao_armanza" },
        armas  = { "montante_titanio", "machado_titanio", "tridente_profundezas", "glaive_adamante", "cetro_arcano_cristal" }
    }
}

local ARMAS_BOSANAS = {
    "espada_bosana",
    "machado_bosano",
    "lanca_bosana",
    "martelo_bosano",
    "cajado_bosano"
}

-- -------------------------------------------------------------------------
-- 3. FUNÇÕES PÚBLICAS DO MÓDULO
-- -------------------------------------------------------------------------

-- Instancia e duplica a tabela do item
function Itens.criar(id)
    local molde = Itens.catalogo[id]
    if not molde then return nil end
    local novo = {}
    for k, v in pairs(molde) do
        novo[k] = v
    end
    return novo
end

-- Busca com fallback de segurança
function Itens.obter(id)
    return Itens.criar(id) or { id = id, nome = id, tipo = "desconhecido" }
end

-- Sorteia drops de monstros e baús baseado no andar da masmorra
function Itens.sortearItem(andar)
    andar = andar or 1
    local ato = math.min(6, math.max(1, math.ceil(andar / 6)))
    local tier = TABELA_LOOT[ato]

    -- 1. Chance rara de drop de Armas Bosanas (+6 de dano)
    -- 1% a partir do andar 13, 2% a partir do andar 25, 4% nos andares finais
    local chanceBosana = 0
    if andar >= 31 then
        chanceBosana = 4
    elseif andar >= 25 then
        chanceBosana = 2
    elseif andar >= 13 then
        chanceBosana = 1
    end

    if chanceBosana > 0 and math.random(100) <= chanceBosana then
        local idBosana = ARMAS_BOSANAS[math.random(#ARMAS_BOSANAS)]
        return Itens.criar(idBosana)
    end

    -- 2. Sorteio padrão: 65% Poção / 35% Arma
    if math.random(100) <= 65 then
        local listaPocoes = tier.pocoes
        local idPocao = listaPocoes[math.random(#listaPocoes)]
        return Itens.criar(idPocao)
    else
        local listaArmas = tier.armas
        local idArma = listaArmas[math.random(#listaArmas)]
        return Itens.criar(idArma)
    end
end

return Itens