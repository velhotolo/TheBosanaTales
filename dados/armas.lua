-- =========================================================================
-- DADOS/ARMAS.LUA — Catálogo de Armas (Fácil de editar e expandir)
-- Para adicionar uma arma, copie um bloco, mude a chave e os valores.
-- Campos: id, nome, bonus (dano), material, subtipo, preco, desc (opcional)
-- =========================================================================
return {
    -- TIER 1: RÚSTICO (+1 Dano)
    adaga_madeira   = { nome = "Adaga de Madeira",          bonus = 1, material = "madeira", subtipo = "adaga",   preco = 10, desc = "Lâmina leve de treino." },
    porrete_osso    = { nome = "Porrete de Osso",           bonus = 1, material = "osso",    subtipo = "maca",    preco = 12, desc = "Osso pesado amarrado em couro." },
    faca_pedra      = { nome = "Faca Lascada de Pedra",     bonus = 1, material = "pedra",   subtipo = "adaga",   preco = 14, desc = "Pedra afiada com fio irregular." },
    lanca_bambu     = { nome = "Lança de Bambu Pontudo",    bonus = 1, material = "madeira", subtipo = "lanca",   preco = 15, desc = "Haste leve de alcance rápido." },
    clava_madeira   = { nome = "Clava Nodosa de Carvalho",  bonus = 1, material = "madeira", subtipo = "maca",    preco = 15, desc = "Madeira densa de carvalho." },
    varinha_lascada = { nome = "Varinha Lascada",           bonus = 1, material = "madeira", subtipo = "cajado",  preco = 16, desc = "Canalizador rústico." },
    machado_pedra   = { nome = "Machado Rústico de Pedra",  bonus = 1, material = "pedra",   subtipo = "machado", preco = 18, desc = "Corte bruto de pedra." },

    -- TIER 2: BRONZE (+2 Dano)
    adaga_bronze    = { nome = "Adaga de Bronze",           bonus = 2, material = "bronze",  subtipo = "adaga",   preco = 30, desc = "Rápida e bem balanceada." },
    espada_bronze   = { nome = "Espada Curta de Bronze",    bonus = 2, material = "bronze",  subtipo = "espada",  preco = 35, desc = "Lâmina confiável da milícia." },
    maca_bronze     = { nome = "Maça Pesada de Bronze",     bonus = 2, material = "bronze",  subtipo = "maca",    preco = 36, desc = "Esmaga ossos e cascos." },
    machado_bronze  = { nome = "Machado de Bronze",         bonus = 2, material = "bronze",  subtipo = "machado", preco = 38, desc = "Gume largo fundido em bronze." },
    lanca_bronze    = { nome = "Lança com Ponta de Bronze", bonus = 2, material = "bronze",  subtipo = "lanca",   preco = 40, desc = "Ponta perfurante de bronze." },
    cajado_bronze   = { nome = "Cajado com Anel de Bronze", bonus = 2, material = "bronze",  subtipo = "cajado",  preco = 42, desc = "Bom condutor de energia arcana." },

    -- TIER 3: FERRO (+2 Dano Reforçado / +3 Especial)
    adaga_ferro     = { nome = "Stiletto de Ferro",         bonus = 2, material = "ferro",   subtipo = "adaga",   preco = 48, desc = "Acha frestas na armadura." },
    lanca_ferro     = { nome = "Pique de Guarda de Ferro",  bonus = 2, material = "ferro",   subtipo = "lanca",   preco = 54, desc = "Padrão da guarda de Peasantbulil." },
    espada_ferro    = { nome = "Espada Longa de Ferro",     bonus = 2, material = "ferro",   subtipo = "espada",  preco = 55, desc = "Aço simples forjado a martelo." },
    cajado_freixo   = { nome = "Cajado de Freixo Encantado",bonus = 2, material = "madeira", subtipo = "cajado",  preco = 56, desc = "Runas gravadas na madeira." },
    machado_ferro   = { nome = "Machado de Guerra de Ferro",bonus = 3, material = "ferro",   subtipo = "machado", preco = 62, desc = "Machado pesado de batalha." },
    martelo_ferro   = { nome = "Martelo Forjado de Ferro",  bonus = 3, material = "ferro",   subtipo = "martelo", preco = 64, desc = "Impacto demolidor." },

    -- TIER 4: AÇO & PRATA (+3 Dano)
    rapieira_aco    = { nome = "Rapieira Fina de Aço",      bonus = 3, material = "aco",     subtipo = "espada",  preco = 85,  desc = "Estocada veloz e precisa." },
    foice_aco       = { nome = "Foice Afiada de Aço",       bonus = 3, material = "aco",     subtipo = "machado", preco = 92,  desc = "Curva ceifadora." },
    espada_aco      = { nome = "Espada Larga de Aço",       bonus = 3, material = "aco",     subtipo = "espada",  preco = 95,  desc = "Aço temperado de alta liga." },
    machadinha_aco  = { nome = "Machado Duplo de Aço",      bonus = 3, material = "aco",     subtipo = "machado", preco = 98,  desc = "Dois gumes letais." },
    martelo_guerra_aco = { nome = "Martelo de Guerra de Aço", bonus = 3, material = "aco",   subtipo = "martelo", preco = 100, desc = "Quebra escudos com facilidade." },
    alabarda_aco    = { nome = "Alabarda Polida de Aço",    bonus = 3, material = "aco",     subtipo = "lanca",   preco = 105, desc = "Lança e machado combinados." },
    varinha_prateada= { nome = "Varinha com Fio de Prata",  bonus = 3, material = "prata",   subtipo = "cajado",  preco = 110, desc = "Prata pura amplifica magias." },
    lamina_prata    = { nome = "Lâmina Espectral de Prata", bonus = 3, material = "prata",   subtipo = "espada",  preco = 115, desc = "Temida por mortos-vivos." },

    -- TIER 5: OBSIDIANA, TITÂNIO & RELÍQUIAS (+4 / +5 Dano)
    cimitarra_obsidiana  = { nome = "Cimitarra de Obsidiana",   bonus = 4, material = "obsidiana", subtipo = "espada",  preco = 160, desc = "Vidro vulcânico afiadíssimo." },
    maca_estelar_titanio = { nome = "Maça Estelar de Titânio",  bonus = 4, material = "titanio",   subtipo = "maca",    preco = 175, desc = "Liga metálica ultraleve." },
    lanca_obsidiana      = { nome = "Lança Espiral de Obsidiana", bonus = 4, material = "obsidiana", subtipo = "lanca", preco = 180, desc = "Perfura placas espessas." },
    montante_titanio     = { nome = "Montante de Titânio",      bonus = 4, material = "titanio",   subtipo = "espada",  preco = 185, desc = "Espada colossal de alta tecnologia." },
    tridente_profundezas = { nome = "Tridente do Abismo",       bonus = 4, material = "titanio",   subtipo = "lanca",   preco = 185, desc = "Forjado nas fossas abissais." },
    machado_titanio      = { nome = "Machado Algoz de Titânio", bonus = 4, material = "titanio",   subtipo = "machado", preco = 190, desc = "Lâmina vibratória." },
    cetro_arcano_cristal = { nome = "Cetro de Cristal Frio",    bonus = 4, material = "cristal",   subtipo = "cajado",  preco = 195, desc = "Pulsa com frio arcano." },
    glaive_adamante      = { nome = "Glaive de Adamante",       bonus = 4, material = "adamante",  subtipo = "espada",  preco = 200, desc = "Fio indestrutível." },

    -- TROFÉUS DE CHEFES (+4 a +5 Dano)
    lanca_infernal    = { nome = "Lança Infernal do Wyvern",    bonus = 4, material = "fogo",     subtipo = "lanca",   preco = 240, raridade = "epica", desc = "Ainda arde com brasas da forja." },
    martelo_gelo      = { nome = "Martelo do Gigante Glacial",  bonus = 5, material = "gelo",     subtipo = "martelo", preco = 300, raridade = "epica", desc = "Frio absoluto a cada golpe." },
    luvas_boxe_benzac = { nome = "Luvas de Boxe do Dr. Benzac", bonus = 5, material = "titanio",  subtipo = "maca",    preco = 380, raridade = "epica", desc = "Nocaute científico garantido." },

    -- TIER 6: ARMAS BOSANAS LENDÁRIAS (+6 Dano)
    espada_bosana  = { nome = "Lâmina Sagrada Bosana",   bonus = 6, material = "eter_bosano", subtipo = "espada",  raridade = "bosana", preco = 1600, desc = "Relíquia lendária da Forja." },
    machado_bosano = { nome = "Machado Rachador Bosano", bonus = 6, material = "eter_bosano", subtipo = "machado", raridade = "bosana", preco = 1600, desc = "Parte montanhas ao meio." },
    lanca_bosana   = { nome = "Lança Perfuradora Bosana",bonus = 6, material = "eter_bosano", subtipo = "lanca",   raridade = "bosana", preco = 1600, desc = "Atravessa qualquer blindagem." },
    martelo_bosano = { nome = "Martelo Esmagador Bosano",bonus = 6, material = "eter_bosano", subtipo = "martelo", raridade = "bosana", preco = 1600, desc = "Ecoa como trovão." },
    cajado_bosano  = { nome = "Cajado Místico Bosano",   bonus = 6, material = "eter_bosano", subtipo = "cajado",  raridade = "bosana", preco = 1600, desc = "Ápice do poder arcano." },

    -- TIER 7: ARMAS SECRETAS OMANDINE (+8 Dano)
    espada_bosana  = { nome = "Lâmina Maldita Omandine",   bonus = 8, material = "eter_maldito", subtipo = "espada",  raridade = "bosana", preco = 5600, desc = "Relíquia Omandine." },
    machado_bosano = { nome = "Machado Tremedor Omandine", bonus = 8, material = "eter_maldito", subtipo = "machado", raridade = "bosana", preco = 5600, desc = "Ezergonal Omandine." },
    lanca_bosana   = { nome = "Lança Destruidora Omandine",bonus = 8, material = "eter_maldito", subtipo = "lanca",   raridade = "bosana", preco = 5600, desc = "Perfuração Omandine." },
    martelo_bosano = { nome = "Martelo Esmagador Omandine",bonus = 8, material = "eter_maldito", subtipo = "martelo", raridade = "bosana", preco = 5600, desc = "Quebra-crânio Omandine." },
    cajado_bosano  = { nome = "Cajado Místico Omandine",   bonus = 8, material = "eter_maldito", subtipo = "cajado",  raridade = "bosana", preco = 5600, desc = "Energia vital Omandine." },
}
