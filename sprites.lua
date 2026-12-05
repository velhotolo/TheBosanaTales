local Sprites = {}

local paleta = {
    G = { 0.25, 0.58, 0.28 },
    g = { 0.20, 0.98, 0.23 },
    S = { 0.55, 0.55, 0.60 },
    s = { 0.40, 0.40, 0.46 },
    d = { 0.28, 0.28, 0.34 },
    C = { 0.45, 0.25, 0.15 },
    c = { 0.30, 0.16, 0.08 },
    P = { 0.95, 0.80, 0.65 }, -- Pele caucasiana
    p = { 0.52, 0.32, 0.20 }, -- Pele negra
    N = { 0.28, 0.16, 0.10 }, -- Cabelo escuro / couro escuro
    R = { 0.85, 0.15, 0.25 },
    A = { 0.20, 0.40, 0.85 },
    B = { 0.95, 0.95, 0.95 },
    M = { 0.35, 0.85, 0.25 },
    m = { 0.18, 0.25, 0.15 },
    Y = { 0.95, 0.85, 0.20 },
    V = { 0.60, 0.25, 0.80 },
    L = { 0.45, 0.45, 0.52 },
    K = { 0.08, 0.08, 0.10 },
    W = { 0.88, 0.90, 0.92 },
    X = { 0.22, 0.10, 0.32 },
    ["0"] = { 0.00, 0.00, 0.00 },
}

local raw = {



    grama = {
        ".......GG.......", ".....GGgGGG.....", "...GGGGGGGGGG...", ".GGGGgGGGGgGGGG.",
        ".GGGGGGGGGGGGGG.", "...GGGgGGGGGG...", ".....GGGGGG.....", ".......GG......."
    },
    pedra = {
        ".......SS.......", ".....SSSSSS.....", "...SSsSSSSSSS...", ".SSSSSSSSsSSSSS.",
        ".SSSSSsSSSSSSSS.", "...SSSSSSSSSS...", ".....SSsSSS.....", ".......SS......."
    },
    parede = {
        ".......SS.......", ".....SSSSSS.....", "...SSSSSSSSSS...", ".SSSSSSSSSSSSSS.",
        ".sSSSSSSSSSSSSd.", ".sssSSSSSSSSddd.", ".sssssSSSSddddd.", ".sssssssddddddd.",
        ".sssssssddddddd.", ".sssssssddddddd.", ".sssssssddddddd.", ".sssssssddddddd.",
        "...sssssddddd...", ".....sssddd.....", ".......sd.......", "................"
    },
    escada = {
        ".......KK.......", ".....KKSSKK.....", "...KKSSSSssKK...", ".KKSSSSssssddKK.",
        ".KKSSssssddddKK.", "...KKssddddKK...", ".....KKddKK.....", ".......KK......."
    },

    -- ATO 2: ESGOTOS DE LODO (Andares 7 a 12)
    chao_lodo = {
        ".......MM.......",
        ".....MMmmMM.....",
        "...MMmmmmmmMM...",
        ".MMmmmmmmmmmmMM.",
        ".MMmmggmmggmmMM.",
        "...MMmmggmmMM...",
        ".....MMmmMM.....",
        ".......MM......."
    },
    parede_lodo = {
        ".......MM.......",
        ".....MMMMMM.....",
        "...MMMMMMMMMM...",
        ".MMMMMMMMMMMMMM.",
        ".mMMMMMMMMMMMMg.",
        ".mmmMMMMMMMMggg.",
        ".mmmmmMMMMggggg.",
        ".mmmmmmmmgggggg.",
        ".mmmmmmmmgggggg.",
        ".mmmmmmmmgggggg.",
        ".mmmmmmmmgggggg.",
        ".mmmmmmmmgggggg.",
        "...mmmmmggggg...",
        ".....mmmggg.....",
        ".......mg.......",
        "................"
    },

    -- ATO 3: FORJA DE LAVA (Andares 13 a 18)
    chao_lava = {
        ".......CC.......",
        ".....CCccCC.....",
        "...CCcCRRcCC...",
        ".CCcCRRYYRcCC.",
        ".CCcCRRYYRcCC.",
        "...CCcCRRcCC...",
        ".....CCccCC.....",
        ".......CC......."
    },
    parede_lava = {
        ".......CC.......",
        ".....CCCCCC.....",
        "...CCCCCCCCCC...",
        ".CCCCCCCCCCCCCC.",
        ".cCCCCCCCCCCCCR.",
        ".cccCCCCCCCCRRR.",
        ".cccccCCCCRRRRR.",
        ".ccccccccRRRRRR.",
        ".ccccccccRRRRRR.",
        ".ccccccccRRRRRR.",
        ".ccccccccRRRRRR.",
        ".ccccccccRRRRRR.",
        "...cccccRRRRR...",
        ".....cccRRR.....",
        ".......cR.......",
        "................"
    },

    -- ATO 4: CRIPTA GÉLIDA (Andares 19 a 24)
    chao_cripta = {
        ".......AA.......",
        ".....AAuuAA.....",
        "...AAuuuuuuAA...",
        ".AAuuuuBBuuuuAA.",
        ".AAuuuuBBuuuuAA.",
        "...AAuuuuuuAA...",
        ".....AAuuAA.....",
        ".......AA......."
    },
    parede_cripta = {
        ".......AA.......",
        ".....AAAAAA.....",
        "...AAAAAAAAAA...",
        ".AAAAAAAAAAAAAA.",
        ".uAAAAAAAAAAAAu.",
        ".uuuAAAAAAAAuuu.",
        ".uuuuuAAAAuuuuu.",
        ".uuuuuuuuuuuuuu.",
        ".uuuuuuuuuuuuuu.",
        ".uuuuuuuuuuuuuu.",
        ".uuuuuuuuuuuuuu.",
        ".uuuuuuuuuuuuuu.",
        "...uuuuuuuuuu...",
        ".....uuuuuu.....",
        ".......uu.......",
        "................"
    },

    -- ATO 5: SETOR HIGH-TECH (Andares 25 a 30)
    chao_hightech = {
        ".......dd.......",
        ".....ddkkdd.....",
        "...ddkkAAkkdd...",
        ".ddkkAAAAAAkkdd.",
        ".ddkkAAAAAAkkdd.",
        "...ddkkAAkkdd...",
        ".....ddkkdd.....",
        ".......dd......."
    },
    parede_hightech = {
        ".......dd.......",
        ".....dddddd.....",
        "...dddddddddd...",
        ".dddddddddddddd.",
        ".kddddddddddddA.",
        ".kkkddddddddAAA.",
        ".kkkkkddddAAAAA.",
        ".kkkkkkkkAAAAAA.",
        ".kkkkkkkkAAAAAA.",
        ".kkkkkkkkAAAAAA.",
        ".kkkkkkkkAAAAAA.",
        ".kkkkkkkkAAAAAA.",
        "...kkkkkAAAAA...",
        ".....kkkAAA.....",
        ".......kA.......",
        "................"
    },

    -- ATO 6: NÚCLEO DO ABISMO (Andares 31 a 36)
    chao_abismo = {
        ".......XX.......",
        ".....XXKKXX.....",
        "...XXKKvvKKXX...",
        ".XXKKvvvvvvKKXX.",
        ".XXKKvvvvvvKKXX.",
        "...XXKKvvKKXX...",
        ".....XXKKXX.....",
        ".......XX......."
    },
    parede_abismo = {
        ".......XX.......",
        ".....XXXXXX.....",
        "...XXXXXXXXXX...",
        ".XXXXXXXXXXXXXX.",
        ".KXXXXXXXXXXXXv.",
        ".KKKXXXXXXXXvvv.",
        ".KKKKKXXXXvvvvv.",
        ".KKKKKKKKvvvvvv.",
        ".KKKKKKKKvvvvvv.",
        ".KKKKKKKKvvvvvv.",
        ".KKKKKKKKvvvvvv.",
        ".KKKKKKKKvvvvvv.",
        "...KKKKKvvvvv...",
        ".....KKKvvv.....",
        ".......Kv.......",
        "................"
    },
    heroi = {
        "..CCCC..", ".CCCCCC.", ".CPPPPC.", "..PPPP..",
        ".ARRRRA.", ".ARRRRB.", "..RRRR..", "..C..C.."
    },

    guerreiro_caucasiano = {
        "......SSSS......",
        ".....SSSSSS.....",
        "....SSs0s0sS....",
        "....SSsPPPsS....",
        "....SSSSSSSS....",
        ".B..SSsLLsSS....",
        "BWB.SsLLLLsS.B..",
        "BWB.SSLLLLSS.B..",
        ".B..SSsLLsSS.B..",
        "....SSSddSSS.Y..",
        "....SSs..sSS.C..",
        "....SS....SS....",
        "....SS....SS....",
        "....dd....dd....",
        "....KK....KK....",
        "................"
    },
    guerreiro_negro = {
        "......SSSS......",
        ".....SSSSSS.....",
        "....SSs0s0sS....",
        "....SSspppsS....",
        "....SSSSSSSS....",
        ".B..SSsLLsSS....",
        "BWB.SsLLLLsS.B..",
        "BWB.SSLLLLSS.B..",
        ".B..SSsLLsSS.B..",
        "....SSSddSSS.Y..",
        "....SSs..sSS.C..",
        "....SS....SS....",
        "....SS....SS....",
        "....dd....dd....",
        "....KK....KK....",
        "................"
    },

    -- ---------------------------------------------------------------------
    -- LADINO (Capuz de Couro, Adagas Duplas e Traje Ágil)
    -- ---------------------------------------------------------------------
    ladino_caucasiano = {
        "......cccc......",
        ".....cccccc.....",
        "....ccC0C0Cc....",
        "....ccCPPCcc....",
        "....ccC00Ccc....",
        ".....cccccc.....",
        "....cCCCCCCc....",
        "...ccCdssdCcc...",
        "..B.cCdssdCc.B..",
        "..B..CddddC..B..",
        "..Y..Cd..dC..Y..",
        ".....Cd..dC.....",
        ".....CC..CC.....",
        ".....cc..cc.....",
        ".....KK..KK.....",
        "................"
    },
    ladino_negro = {
        "......cccc......",
        ".....cccccc.....",
        "....ccC0C0Cc....",
        "....ccCppCcc....",
        "....ccC00Ccc....",
        ".....cccccc.....",
        "....cCCCCCCc....",
        "...ccCdssdCcc...",
        "..B.cCdssdCc.B..",
        "..B..CddddC..B..",
        "..Y..Cd..dC..Y..",
        ".....Cd..dC.....",
        ".....CC..CC.....",
        ".....cc..cc.....",
        ".....KK..KK.....",
        "................"
    },

    -- ---------------------------------------------------------------------
    -- MAGO (Chapéu Pontudo, Manto Arcano e Cajado Rúnico)
    -- ---------------------------------------------------------------------
    mago_caucasiano = {
        ".......VV.......",
        "......VVVV......",
        ".....VVVVVV.....",
        "....VVVVVVVV....",
        "..VVVVVVVVVVVV..",
        "....NNPPPPNN....",
        "....NN0PP0NN.Y..",
        "....NNPPPPNN.C..",
        "....WWWWWWWW.C..",
        "....VVVVVVVV.C..",
        "....VVVYYVVV.C..",
        "...VVVV..VVVVC..",
        "...VVVV..VVVVC..",
        "...VVVV..VVVVC..",
        "....KK....KK....",
        "................"
    },
    mago_preto = {
        ".......VV.......",
        "......VVVV......",
        ".....VVVVVV.....",
        "....VVVVVVVV....",
        "..VVVVVVVVVVVV..",
        "....NNppppNN....",
        "....NN0pp0NN.Y..",
        "....NNppppNN.C..",
        "....WWWWWWWW.C..",
        "....VVVVVVVV.C..",
        "....VVVYYVVV.C..",
        "...VVVV..VVVVC..",
        "...VVVV..VVVVC..",
        "...VVVV..VVVVC..",
        "....KK....KK....",
        "................"
    },

    npc = {
        "......VVVV......",
        "....VVVVVVVV....",
        "...VVVVVVVVVV...",
        "...VPPPPPPPPv...",
        "...VPP0PP0PPv...",
        "...VPPPPPPPPv...",
        "....vvBBBBvv....",
        "...VVVVVVVVVV...",
        "..VVVVVVVVVVVV..",
        "..VVVYYYYYYVVV..",
        "..VVVVYYYYVVVV..",
        "...VVVVVVVVVV...",
        "....VVVVVVVV....",
        ".....C....C.....",
        ".....C....C.....",
        "....cc....cc...."
    },

    -- ---------------------------------------------------------------------
    -- ATO I: RUÍNAS DE PEDRA (Andares 1 a 6)
    -- ---------------------------------------------------------------------
    slime = {
        "................",
        "......BBBB......",
        "....BBBBBBBB....",
        "...BBBBBBBBBB...",
        "..BBBBCCBBCCBB..",
        "..BBBBCCBBCCBB..",
        ".BBB00BB00BBBB..",
        ".BBB00BB00BBBB..",
        "BBBBBBBBBBBBBBBB",
        "BBBBBBBBBBBBBBBB",
        "BBBBBBBBBBBBBBBB",
        "BBBBBBBBBBBBBBBB",
        ".BBBBBBBBBBBBBB.",
        ".BBBBBBBBBBBBBB.",
        "..BBBBBBBBBBBB..",
        "................"
    },

    goblin = {
        ".mm..........mm.",
        ".mmmm......mmmm.",
        "..mmmmmmmmmmmm..",
        "..mmmmmmmmmmmm..",
        "..mm00mmmm00mm..",
        "..mm00mmmm00mm..",
        "...mmmmmmmmmm...",
        "....RRRRRRRR....",
        "...mRRRRRRRRm...",
        "..mmRRRRRRRRmm..",
        "..mmRRRRRRRRmm..",
        "...m.RRRRRR.m...",
        ".....mm..mm.....",
        ".....mm..mm.....",
        ".....00..00.....",
        "....000..000...."
    },

    rato_lama = {
        "................",
        "................",
        "................",
        "......mmmm......",
        "....mmmmmmmm....",
        "...mmmmmmmmmm...",
        "..mmmm00mmmmmM..",
        "..mmmm00mmmmmM..",
        ".mmmmmmmmmmmM...",
        "mmmmmmmmmmmM....",
        "mmmmmmmmmmmm....",
        ".m.m.m..m.m.....",
        ".m.m.m..m.m.....",
        "................",
        "................",
        "................"
    },

    harpia = {
        "....XXXX........",
        "...XXXXXX.......",
        "..XXPPPPXX......",
        "..XXPPPPXX......",
        "..XX00PPXX......",
        "..XX00PPXX......",
        "XXXXXXXXXXXX....",
        "XXXXXXXXXXXX....",
        "XXXXPPXXXXXX....",
        "XXXXPPXXXXXX....",
        "..XXPPXX........",
        "..XXPPXX........",
        "....YYYY........",
        "....YYYY........",
        "...YYYYYY.......",
        "................"
    },

    boss_slime = {
        "..Y..YYYY..Y....",
        "..YY.YYYY.YY....",
        "....YYYYYY......",
        "...MMMMMMMM.....",
        "..MMMMMMMMMM....",
        ".MMMMMMMMMMMM...",
        ".MMYYMMMMYYMM...",
        "MMMMMMMMMMMMMM..",
        "MMMMMMMMMMMMMM..",
        "MMMMRRRRRRMMMM..",
        "MMMMRRRRRRMMMM..",
        ".mmMMMMMMMMmm...",
        ".mmMMMMMMMMmm...",
        "..mmmmmmmmmm....",
        "...mmmmmmmm.....",
        "................"
    },

    morcego = {
        "XX............XX",
        "XXXX........XXXX",
        "XXXXXX....XXXXXX",
        "XXXXXXXXXXXXXXXX",
        "XXXXXXXXXXXXXXXX",
        "XXXX00XXXX00XXXX",
        "XXXX00XXXX00XXXX",
        "..XXXXXXXXXXXX..",
        "...XXXXXXXXXX...",
        "....XXXXXXXX....",
        ".....XXXXXX.....",
        "......XXXX......",
        ".......XX.......",
        "................",
        "................",
        "................"
    },
    diabretedechifres =
    {
        ".MM..........MM.",
        ".MMM........MMM.",
        "..MM.GGGGGG.MM..",
        "...GGGGGGGGGG...",
        "..GG00GGGG00GG..",
        "..GG00GGGG00GG..",
        "..GGGG0000GGGG..",
        "...GGGGGGGGGG...",
        "....MMMMMMMM....",
        "...MMMMMMMMMM...",
        "..MMM.MMMM.MMM..",
        "..MM..MMMM..MM..",
        "......MMMM......",
        ".....GG..GG.....",
        "....GGG..GGG....",
        "................"
    },

    boss_goblin = {
        "..Y..YYYY..Y....",
        "..m..YYYY..m....",
        ".mmYYYYYYYYmm...",
        ".mmYYYYYYYYmm...",
        ".mmRRmmmmRRmm...",
        ".mmRRmmmmRRmm...",
        "...mmmmmmmm.....",
        "RRRRRRRRRRRRRR..",
        "RRRRRRRRRRRRRR..",
        "RRYYYRRRRYYYRR..",
        "RRYYYRRRRYYYRR..",
        "..CCCCCCCCCC....",
        "..CCCCCCCCCC....",
        "...m......m.....",
        "...m......m.....",
        "..mm......mm...."
    },

    -- ---------------------------------------------------------------------
    -- ATO II: ESGOTOS DE LODO (Andares 7 a 12)
    -- ---------------------------------------------------------------------
    zumbi = {
        "....GGGGGG......",
        "...GGGGGGGG.....",
        "..GGGGGGGGGG....",
        "..GG00GG00GG....",
        "..GG00GG00GG....",
        "..GGGGGGGGGG....",
        "...GGGGGGGG.....",
        "..MMMMMMMMMM....",
        ".GMMMMMMMMMMG...",
        ".GMMMMMMMMMMG...",
        "..MMMMMMMMMM....",
        "...MMMM..MMMM...",
        "...MMMM..MMMM...",
        "...GGGG..GGGG...",
        "...GGGG..GGGG...",
        "....GG....GG...."
    },
    sapo_lodo = {
        "..YY........YY..",
        "..YYYY....YYYY..",
        ".YYYYYYYYYYYYYY.",
        ".YYYYYYYYYYYYYY.",
        "YY00YYYYYYYY00YY",
        "YY00YYYYYYYY00YY",
        "YYYYYYYYYYYYYYYY",
        "YYYYYYYYYYYYYYYY",
        "YYYYGGGGGGGGYYYY",
        "YYYYGGGGGGGGYYYY",
        ".YYYYYYYYYYYYYY.",
        "..YYYYYYYYYYYY..",
        "..YY..YYYY..YY..",
        "..YY..YYYY..YY..",
        "................",
        "................"
    },

    sahagin = {
        "....CCCCCCCC....",
        "...CCCCCCCCCC...",
        "..CC00CCCC00CC..",
        "..CC00CCCC00CC..",
        "..CCCCCCCCCCCC..",
        "...CCCCCCCCCC...",
        "SSCCCCBBBBCCCCSS",
        "SSCCCCBBBBCCCCSS",
        "SSCCBBBBBBBBCCSS",
        "SSCCBBBBBBBBCCSS",
        "..CCBBBBBBBBCC..",
        "...CCBB..BBCC...",
        "...CCCC..CCCC...",
        "...CCCC..CCCC...",
        "....CC....CC....",
        "................"
    },

    ciclopeverde =
    {
        ".....GGGGGG.....",
        "...GGGGGGGGGG...",
        "..GGGGGGGGGGGG..",
        "..GGGG0000GGGG..",
        "..GGG00MM00GGG..",
        "..GGG00MM00GGG..",
        "..GGGG0000GGGG..",
        "..GGGGGGGGGGGG..",
        "...GGGGMMGGGG...",
        "....GGMMMMGG....",
        ".....GGGGGG.....",
        "....MMGGGGMM....",
        "...MM.GGGG.MM...",
        "...MM.GGGG.MM...",
        "......GGGG......",
        ".....GG..GG....."
    },

    zumbidepantano =
    {
        "....GGGGGGGG....",
        "...GGGGGGGGGG...",
        "..GG00GGGG00GG..",
        "..GG00GGGG00GG..",
        "..GGGGGGGGGGGG..",
        "...GGGG00GGGG...",
        "....GG0000GG....",
        "..MMMMMMMMMMMM..",
        ".MMMMMMMMMMMMMM.",
        ".MM.MMMMMMMM.MM.",
        ".GG.MMMMMMMM.GG.",
        "....MMMMMMMM....",
        "....MMMMMMMM....",
        "....GGGGGGGG....",
        "....GG....GG....",
        "...GGG....GGG..."
    },

    boss_bolor = {
        "..Y...VVVV...Y..",
        "..YY.VVVVVV.YY..",
        "...VVVVVVVVVV...",
        "..VVRRVVVVRRVV..",
        "..VVRRVVVVRRVV..",
        "..VVVVVVVVVVVV..",
        ".MVVVVVVVVVVVVM.",
        ".MVVVVVVVVVVVVM.",
        ".MVVVYYYYYYVVVM.",
        ".MVVVYYYYYYVVVM.",
        "..VVVVVVVVVVVV..",
        "...VVVVVVVVVV...",
        "....mm....mm....",
        "....mm....mm....",
        "...mmmm..mmmm...",
        "................"
    },

    boss_banha = {
        "YY..YYYYYYYY..YY",
        "YYYYYYYYYYYYYYYY",
        "YYRRYYYYYYYYRRYY",
        "YYRRYYYYYYYYRRYY",
        "YYYYYYYYYYYYYYYY",
        "YYYYYYYYYYYYYYYY",
        "RRRRYYYYYYYYRRRR",
        "RRRRYYYYYYYYRRRR",
        "RRYYYYYYYYYYYYRR",
        "RRYYYYYYYYYYYYRR",
        ".RRRRRRRRRRRRRR.",
        "..RRRRRRRRRRRR..",
        "...CCCC..CCCC...",
        "...CCCC..CCCC...",
        "...CCCC..CCCC...",
        "................"
    },

    -- ---------------------------------------------------------------------
    -- ATO III: FORJA DE LAVA (Andares 13 a 18)
    -- ---------------------------------------------------------------------
    elemental_lava = {
        "......YYYY......",
        "....YYYYYYYY....",
        "...YYYYYYYYYY...",
        "..YYYRRRRRRYYY..",
        "..YYYRRRRRRYYY..",
        ".YYRRRRRRRRRRYY.",
        ".YYRRRRRRRRRRYY.",
        ".YY00RRRRRR00YY.",
        ".YY00RRRRRR00YY.",
        "..YYYYRRRRYYYY..",
        "...YYYYYYYYYY...",
        "....YYYYYYYY....",
        ".....YYYYYY.....",
        "......YYYY......",
        ".......YY.......",
        "................"
    },

    golem_ferro = {
        "..SSSSSSSSSSSS..",
        ".SSSSSSSSSSSSSS.",
        ".SSSSsSSSSsSSSS.",
        ".SSSSsSSSSsSSSS.",
        ".SSSS00SS00SSSS.",
        ".SSSS00SS00SSSS.",
        "SSSSSSSSSSSSSSSS",
        "SSSSSSSSSSSSSSSS",
        "SSSSSSSSSSSSSSSS",
        "SSSSSSSSSSSSSSSS",
        ".SSSSSSSSSSSSSS.",
        "..SSSSSSSSSSSS..",
        "...SSSS..SSSS...",
        "...SSSS..SSSS...",
        "...SSSS..SSSS...",
        "...SSSS..SSSS..."
    },

    armadura_viva = {
        "....SSSSSSSS....",
        "...SSSSSSSSSS...",
        "..SSss0000ssSS..",
        "..SSss0000ssSS..",
        "..SSSSSSSSSSSS..",
        "..SSSSSSSSSSSS..",
        ".SSSSSSSSSSSSSS.",
        ".SSSSSSSSSSSSSS.",
        "SSSSSSSSSSSSSSSS",
        "SSssSSSSSSSSssSS",
        "SSssSSSSSSSSssSS",
        "..SSSSSSSSSSSS..",
        "...SSSS..SSSS...",
        "...SSSS..SSSS...",
        "...SSSS..SSSS...",
        "....SS....SS...."
    },

    boss_quimera = {
        "MM...YYYY...RRRR",
        "MMMM.YYYY.RRRRRR",
        "MMMMMYYYYRRRRRRR",
        "MM00MYYYYR00RRRR",
        "MM00MYYYYR00RRRR",
        "MMMMMYYYYRRRRRRR",
        "MMMMYYYYYYYYRRRR",
        "MMMMYYYYYYYYRRRR",
        ".YYYYYYYYYYYYYY.",
        "..YYYYYYYYYYYY..",
        "..MMMM....RRRR..",
        "..MMMM....RRRR..",
        "..MMMM....RRRR..",
        "..MMMM....RRRR..",
        ".MMMM......RRRR.",
        "................"
    },

    boss_wyvern = {
        "RR............RR",
        "RRRR........RRRR",
        "RRRRRR....RRRRRR",
        ".RRRRRRRRRRRRRR.",
        ".RRRRRRRRRRRRRR.",
        "RRRR00RRRR00RRRR",
        "RRRR00RRRR00RRRR",
        "RRRRRRRRRRRRRRRR",
        "RRRRRRRRRRRRRRRR",
        ".RRRRRRRRRRRRRR.",
        "..RRRRRRRRRRRR..",
        "..RRRRYYYYRRRR..",
        "...RRRYYYYRRR...",
        "....RR....RR....",
        "................",
        "................"
    },

    -- ---------------------------------------------------------------------
    -- ATO IV: CRIPTA GÉLIDA (Andares 19 a 24)
    -- ---------------------------------------------------------------------
    esqueleto = {
        "....WWWWWWWW....",
        "...WWWWWWWWWW...",
        "..WW00WWWW00WW..",
        "..WW00WWWW00WW..",
        "..WWWW0000WWWW..",
        "..WWWW0000WWWW..",
        "...WWWWWWWWWW...",
        "....WWWWWWWW....",
        "..SSWWWWWWWWSs..",
        "..SSWWWWWWWWSs..",
        "....WWWWWWWW....",
        "....WWWWWWWW....",
        "....WW....WW....",
        "....WW....WW....",
        "..0000....0000..",
        "..0000....0000.."
    },

    fantasma = {
        "....CCCCCCCC....",
        "...CCCCCCCCCC...",
        "..CCCCCCCCCCCC..",
        "..CC00CCCC00CC..",
        "..CC00CCCC00CC..",
        ".CCCCCCCCCCCCCC.",
        "CCCCCCCCCCCCCCCC",
        "CCCCCCCCCCCCCCCC",
        "CCCCCCCCCCCCCCCC",
        "CCCCCCCCCCCCCCCC",
        ".CCCCCCCCCCCCCC.",
        "..CCCCCCCCCCCC..",
        "..CC.CCCC.CC.C..",
        "..CC.CCCC.CC.C..",
        "................",
        "................"
    },

    mumia = {
        "....YYYYYYYY....",
        "...YYYYYYYYYY...",
        "..YY00YYYY00YY..",
        "..YY00YYYY00YY..",
        "..YYYYYYYYYYYY..",
        "...YYYYYYYYYY...",
        "....YYYYYYYY....",
        "..YYYYYYYYYYYY..",
        ".YYYYYYYYYYYYYY.",
        "YYYYYYYYYYYYYYYY",
        "YYYYYYYYYYYYYYYY",
        "..YYYYYYYYYYYY..",
        "...YYYY..YYYY...",
        "...YYYY..YYYY...",
        "...YYYY..YYYY...",
        "....YY....YY...."
    },

    gargula = {
        "SS............SS",
        "SSSS........SSSS",
        ".SSSSSSSSSSSSSS.",
        ".SSSSSSSSSSSSSS.",
        "SSSS00SSSS00SSSS",
        "SSSS00SSSS00SSSS",
        "SSSSSSSSSSSSSSSS",
        "SSSSSSSSSSSSSSSS",
        "SSSSSSSSSSSSSSSS",
        ".SSSSSSSSSSSSSS.",
        "..SSSSSSSSSSSS..",
        "...SSSS..SSSS...",
        "...SSSS..SSSS...",
        "...SSSS..SSSS...",
        "................",
        "................"
    },

    boss_manticora = {
        "CC...YYYY...CCCC",
        "CCCCCC....CCCCCC",
        "CCCCCCCCCCCCCCCC",
        "CCCC00CCCC00CCCC",
        "CCCC00CCCC00CCCC",
        "CCCCCCCCCCCCCCCC",
        "CCCCCCCCCCCCCCCC",
        "CCCCCCCCCCCCCCCC",
        "CCCCCCCCCCCCCCCC",
        ".CCCCCCCCCCCCCC.",
        "..CCCCCCCCCCCC..",
        "...CCCC..CCCC...",
        "...CCCC..CCCC...",
        "..............YY",
        "............YYYY",
        "..........YYYYYY"
    },

    boss_gigante = {
        "..CCCCCCCCCCCC..",
        ".CCCCCCCCCCCCCC.",
        ".CCCCsCCCCsCCCC.",
        ".CCCCsCCCCsCCCC.",
        ".CCCC00CC00CCCC.",
        ".CCCC00CC00CCCC.",
        "CCCCCCCCCCCCCCCC",
        "CCCCCCCCCCCCCCCC",
        "CCCCCCCCCCCCCCCC",
        "CCCCCCCCCCCCCCCC",
        ".CCCCCCCCCCCCCC.",
        "..CCCCCCCCCCCC..",
        "...CCCC..CCCC...",
        "...CCCC..CCCC...",
        "...CCCC..CCCC...",
        "...CCCC..CCCC..."
    },

    -- ---------------------------------------------------------------------
    -- ATO V: SETOR HIGH-TECH (Andares 25 a 30)
    -- ---------------------------------------------------------------------
    robo_neon = {
        "....SSSSSSSS....",
        "...SSSSSSSSSS...",
        "..SSCCCCCCCCSS..",
        "..SSCCCCCCCCSS..",
        "..SC00CCCC00CS..",
        "..SC00CCCC00CS..",
        "..SSCCCCCCCCSS..",
        "...SSSSSSSSSS...",
        "..SSSSYYYYSSSS..",
        "..SSSSYYYYSSSS..",
        "..SSSSSSSSSSSS..",
        "...SSSS..SSSS...",
        "...SSSS..SSSS...",
        "...SSSS..SSSS...",
        "CCCC........CCCC",
        "CCCC........CCCC"
    },

    ciborgue = {
        "....SSSSPPPP....",
        "...SSSSSPPPPP...",
        "..SS00SSPP00PP..",
        "..SS00SSPP00PP..",
        "..SSSSPPSPPPPP..",
        "...SSSSSPPPP....",
        "....SSSSPPPP....",
        "..SSSSSSSSSSSS..",
        ".SSSSSSSSSSSSSS.",
        "SSssSSSSSSSSssSS",
        "SSssSSSSSSSSssSS",
        "..SSSSSSSSSSSS..",
        "...SSSS..SSSS...",
        "...SSSS..SSSS...",
        "..0000....0000..",
        "..0000....0000.."
    },

    torreta = {
        "......CCCC......",
        "....CCCCCCCC....",
        "...CCCCCCCCCC...",
        "...CC000000CC...",
        "...CC000000CC...",
        "....CCCCCCCC....",
        "......CCCC......",
        "..SSSSSSSSSSSS..",
        ".SSSSSSSSSSSSSS.",
        "SSSSSSSSSSSSSSSS",
        "SSSSSSSSSSSSSSSS",
        "SSSS........SSSS",
        "SSSS........SSSS",
        "0000........0000",
        "0000........0000",
        "................"
    },

    boss_behemoth = {
        "SS............SS",
        "SSSS........SSSS",
        "SSSSSS....SSSSSS",
        "SSSSSSSSSSSSSSSS",
        "SSSS00SSSS00SSSS",
        "SSSS00SSSS00SSSS",
        "SSSSSSSSSSSSSSSS",
        "SSSSSSSSSSSSSSSS",
        "SSSSSSSSSSSSSSSS",
        "SSSSSSSSSSSSSSSS",
        ".SSSSSSSSSSSSSS.",
        "..SSSSSSSSSSSS..",
        "..SSSS....SSSS..",
        "..SSSS....SSSS..",
        "SSSS........SSSS",
        "SSSS........SSSS"
    },

    benzac = {
        "....WWWWWWWW....",
        "...WWWWWWWWWW...",
        "..WWP00WW00PWW..",
        "..WWP00WW00PWW..",
        "..WWPPPPPPPPWW..",
        "...WWWWWWWWWW...",
        "....WWWWWWWW....",
        "..WWWWWWWWWWWW..",
        ".WWWWWWWWWWWWWW.",
        "RRWWWWWWWWWWLL..",
        "RRWWWWWWWWWWLL..",
        "..RRRR....LLLL..",
        "..RRRR....LLLL..",
        "..0000....0000..",
        "..0000....0000..",
        "................"
    },

    -- ---------------------------------------------------------------------
    -- ATO VI: NÚCLEO DO ABISMO (Andares 31 a 36)
    -- ---------------------------------------------------------------------
    abismal = {
        "....XXXXXXXX....",
        "...XXXXXXXXXX...",
        "..XX00XXXX00XX..",
        "..XX00XXXX00XX..",
        "..XXXXXXXXXXXX..",
        "...XXXXXXXXXX...",
        "....XXXXXXXX....",
        "..XXXXXXXXXXXX..",
        ".XXXXXXXXXXXXXX.",
        "XXXXXXXXXXXXXXXX",
        "XXXXXXXXXXXXXXXX",
        "..XXXXXXXXXXXX..",
        "...XXXX..XXXX...",
        "...XXXX..XXXX...",
        "...XXXX..XXXX...",
        "....XX....XX...."
    },

    devorador = {
        "..XX........XX..",
        ".XXXX......XXXX.",
        "XXXXXXXXXXXXXXXX",
        "XXXXXXXXXXXXXXXX",
        "XXXX00XXXX00XXXX",
        "XXXX00XXXX00XXXX",
        "XXXXXXXXXXXXXXXX",
        "XXXXXXXXXXXXXXXX",
        "XXXXXXXXXXXXXXXX",
        ".XXXXXXXXXXXXXX.",
        "..XXXXXXXXXXXX..",
        "...XXXXXXXXXX...",
        "...XX......XX...",
        "...XX......XX...",
        "................",
        "................"
    },

    boss_hidra = {
        "XX....XX....XX..",
        "XXXX..XXXX..XXXX",
        "XX00..XX00..XX00",
        "XX00..XX00..XX00",
        "XXXXXXXXXXXXXXXX",
        "XXXXXXXXXXXXXXXX",
        "XXXXXXXXXXXXXXXX",
        "XXXXXXXXXXXXXXXX",
        ".XXXXXXXXXXXXXX.",
        "..XXXXXXXXXXXX..",
        "..XXXXXXXXXXXX..",
        "...XXXXXXXXXX...",
        "....XXXXXXXX....",
        ".....XXXXXX.....",
        "................",
        "................"
    },

    boss_final_benzac = {
        "XX..WWWWWWWW..XX",
        "XX.WWWWWWWWWW.XX",
        "XWWP00WWWW00PWWX",
        "XWWP00WWWW00PWWX",
        "XWWPPPPPPPPPPWWX",
        ".XXWWWWWWWWWWXX.",
        "..XXXXXXXXXXXX..",
        "XXXXXXXXXXXXXXXX",
        "XXXXXXXXXXXXXXXX",
        "XXXXWWWWWWWWXXXX",
        "XXXXWWWWWWWWXXXX",
        "..XXXX....XXXX..",
        "..XXXX....XXXX..",
        "..0000....0000..",
        "..0000....0000..",
        "................"
    },

    -- ---------------------------------------------------------------------
    -- BAÚS
    -- ---------------------------------------------------------------------
    bau_fechado = {
        "................",
        "................",
        "..cccccccccccc..",
        ".cCCCCCCCCCCCCc.",
        ".cCCCCCCCCCCCCc.",
        ".cYYYYYYYYYYYYc.",
        ".cYYYYYYYYYYYYc.",
        ".cCCYYCCCCYYCCc.",
        ".cCCYYCCCCYYCCc.",
        ".cCCCCCCCCCCCCc.",
        ".cCCCCCCCCCCCCc.",
        "..cccccccccccc..",
        "..cccccccccccc..",
        "................",
        "................",
        "................"
    },

    bau_aberto = {
        "..cccccccccccc..",
        ".cKKKKKKKKKKKKc.",
        ".cKKKKKKKKKKKKc.",
        ".cKKKKKKKKKKKKc.",
        ".cYYYYYYYYYYYYc.",
        ".cYYYYYYYYYYYYc.",
        ".cCCCCCCCCCCCCc.",
        ".cCCCCCCCCCCCCc.",
        ".cCCCCCCCCCCCCc.",
        ".cCCCCCCCCCCCCc.",
        "..cccccccccccc..",
        "..cccccccccccc..",
        "................",
        "................",
        "................",
        "................"
    }
}




local function criarSprite(linhas)
    local h, w = #linhas, #linhas[1]
    local imgData = love.image.newImageData(w, h)
    for y = 1, h do
        for x = 1, w do
            local cor = paleta[string.sub(linhas[y], x, x)]
            if cor then
                imgData:setPixel(x - 1, y - 1, cor[1], cor[2], cor[3], 1)
            else
                imgData:setPixel(x - 1, y - 1, 0, 0, 0, 0)
            end
        end
    end
    local img = love.graphics.newImage(imgData)
    img:setFilter("nearest", "nearest")
    return img
end

function Sprites.carregar()
    local lista = {}
    for nome, linhas in pairs(raw) do
        lista[nome] = criarSprite(linhas)
    end
    return lista
end

return Sprites

