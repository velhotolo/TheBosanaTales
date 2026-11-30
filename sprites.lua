local Sprites = {}

local paleta = {
    G = { 0.25, 0.58, 0.28 }, g = { 0.20, 0.98, 0.23 },
    S = { 0.55, 0.55, 0.60 }, s = { 0.40, 0.40, 0.46 }, d = { 0.28, 0.28, 0.34 },
    C = { 0.45, 0.25, 0.15 }, c = { 0.30, 0.16, 0.08 },
    P = { 0.95, 0.80, 0.65 }, R = { 0.85, 0.15, 0.25 },
    A = { 0.20, 0.40, 0.85 }, B = { 0.95, 0.95, 0.95 },
    M = { 0.35, 0.85, 0.25 }, m = { 0.18, 0.25, 0.15 },
    Y = { 0.95, 0.85, 0.20 }, V = { 0.60, 0.25, 0.80 },
    L = { 0.45, 0.45, 0.52 }, -- Cor adicionada para a cota de malha/armadura
    K = { 0.08, 0.08, 0.10 },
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
    heroi = {
        "..CCCC..", ".CCCCCC.", ".CPPPPC.", "..PPPP..",
        ".ARRRRA.", ".ARRRRB.", "..RRRR..", "..C..C.."
    },
    heroi_costas = {
        "....KKKKKKKK....",
        "...KRRRRRRRRK...",
        "..KRRRRRRRRRRK..",
        "..KBBBBBBBBBBK..",
        "...KBBBBBBBBK...",
        "....KKKKKKKK....",
        "..KKAAAAAAAAKK..",
        ".KAAAKKKKKKAAAK.",
        ".KAAKLLLLLLKAAK.",
        ".KAAKLLLLLLKAAK.",
        ".KPKKAAAAAAKKPK.",
        "..K..KAAAAK..K..",
        ".....KAAAAK.....",
        "....KAAKKAAK....",
        "....KBBKKBBK....",
        "....KKKKKKKK...."
    },
    npc = {
        "..VVVV..", ".VVVVVV.", ".VPPPPv.", "..BBBB..",
        ".VVVVVV.", ".VYYYYV.", "..VVVV..", "..C..C.."
    },
   -- ---------------------------------------------------------------------
    -- ATO I: RUÍNAS DE PEDRA (Andares 1 a 6)
    -- ---------------------------------------------------------------------
    slime = {
        "........", "...BB...", "..BBBB..", ".BBCCBB.",
        ".BB00BB.", "BBBBBBBB", "BBBBBBBB", ".BBBBBB."
    },
    goblin = {
        ".m....m.", ".mmmmmm.", ".m0mm0m.", "..mmmm..",
        "..RRRR..", ".mRRRRm.", "..m..m..", "..0..0.."
    },
    rato_lama = {
        "........", "........", "...mm...", "..mmmm..",
        ".mmm0mmM", "mmmmmmmM", ".m.m.m..", "........"
    },
    harpia = {
        "..XX....", ".XPPX...", ".X0PX...", "XXXXXX..",
        "XXPPXXXX", ".XPPX...", "..YY....", "..YY...."
    },
    boss_slime = {
        ".Y.YY.Y.", "..YYYY..", ".MMMMMM.", "MMYMMYMM",
        "MMMMMMMM", "MMRRRRMM", "mmMMMMmm", ".mmmmmm."
    },
    boss_goblin = {
        ".Y.YY.Y.", ".mYYYYm.", ".mRmmRm.", "..mmmm..",
        "RRRRRRRR", "RRYRRYRR", ".CCCCCC.", ".m....m."
    },

    -- ---------------------------------------------------------------------
    -- ATO II: ESGOTOS DE LODO (Andares 7 a 12)
    -- ---------------------------------------------------------------------
    zumbi = {
        "..GGGG..", ".G0GG0G.", ".GGGGGG.", "..GGGG..",
        ".MMMMMM.", "GMMMMMMG", ".MM..MM.", ".GG..GG."
    },
    morcego = {
        "X......X", "XX....XX", "XXXXXXXX", "XX0XX0XX",
        ".XXXXXX.", "..XXXX..", "...XX...", "........"
    },
    sapo_lodo = {
        ".Y....Y.", ".YYYYYY.", "YY0YY0YY", "YYYYYYYY",
        "YYGGGGYY", ".YYYYYY.", ".YY..YY.", "........"
    },
    sahagin = {
        "..CCCC..", ".C0CC0C.", ".CCCCCC.", "..CCCC..",
        "SCCBBSCC", "SCBBBBCS", ".CB..BC.", ".CC..CC."
    },
    boss_bolor = {
        ".Y.VV.Y.", "..VVVV..", ".VRVVRV.", ".VVVVVV.",
        "MVVVVVVM", "MVVYYVVM", ".VVVVVV.", ".m....m."
    },
    boss_banha = {
        "Y.YYYY.Y", ".YYYYYY.", "YRYYYYRY", "YYYYYYYY",
        "RRYYYYRR", "RYYYYYYR", ".RRRRRR.", ".C....C."
    },

    -- ---------------------------------------------------------------------
    -- ATO III: FORJA DE LAVA (Andares 13 a 18)
    -- ---------------------------------------------------------------------
    elemental_lava = {
        "...YY...", "..YYYY..", ".YYRRYY.", "YYRRRRYY",
        "YY0RR0YY", ".YYYYYY.", "..YYYY..", "...YY..."
    },
    golem_ferro = {
        ".SSSSSS.", "SSsSSsSS", "SS0SS0SS", "SSSSSSSS",
        "SSSSSSSS", ".SSSSSS.", ".SS..SS.", ".SS..SS."
    },
    armadura_viva = {
        "..SSSS..", ".Ss00sS.", ".SSSSSS.", ".SSSSSS.",
        "SSSSSSSS", "SsSSSSsS", ".SS..SS.", ".SS..SS."
    },
    boss_quimera = {
        "M..YY..R", "MMMYYRRR", "M0MYYR0R", "MMMYYRRR",
        "MMYYYYRR", ".YYYYYY.", ".MM..RR.", ".MM..RR."
    },
    boss_wyvern = {
        "R......R", "RR....RR", ".RRRRRR.", "RR0RR0RR",
        "RRRRRRRR", ".RRRRRR.", ".RRYYRR.", "........"
    },

    -- ---------------------------------------------------------------------
    -- ATO IV: CRIPTA GÉLIDA (Andares 19 a 24)
    -- ---------------------------------------------------------------------
    esqueleto = {
        "..WWWW..", ".W0WW0W.", ".WW00WW.", "..WWWW..",
        ".SWWWS..", "..WWWW..", "..W..W..", ".00..00."
    },
    fantasma = {
        "..CCCC..", ".CCCCCC.", "CC0CC0CC", "CCCCCCCC",
        "CCCCCCCC", ".CCCCCC.", ".C.CC.C.", "........"
    },
    mumia = {
        "..YYYY..", ".Y0YY0Y.", ".YYYYYY.", "..YYYY..",
        ".YYYYYY.", "YYYYYYYY", ".YY..YY.", ".YY..YY."
    },
    gargula = {
        "S......S", ".SSSSSS.", "SS0SS0SS", "SSSSSSSS",
        "SSSSSSSS", ".SSSSSS.", ".SS..SS.", "........"
    },
    boss_manticora = {
        "C..YY..C", "CCCCCC..", "CC0CC0C.", "CCCCCCCC",
        "CCCCCCCC", ".CCCCCC.", ".CC..CC.", "......YY"
    },
    boss_gigante = {
        ".CCCCCC.", "CCsCCsCC", "CC0CC0CC", "CCCCCCCC",
        "CCCCCCCC", ".CCCCCC.", ".CC..CC.", ".CC..CC."
    },

    -- ---------------------------------------------------------------------
    -- ATO V: SETOR HIGH-TECH (Andares 25 a 30)
    -- ---------------------------------------------------------------------
    robo_neon = {
        "..SSSS..", ".SCCCCS.", "SC0CC0CS", ".SCCCCS.",
        "SSYYYYSS", ".SSSSSS.", ".SS..SS.", "CC....CC"
    },
    ciborgue = {
        "..SSPP..", ".S0PP0P.", ".SSPPPP.", "..SSPP..",
        ".SSSSSS.", "SSsSSsSS", ".SS..SS.", ".00..00."
    },
    torreta = {
        "...CC...", "..CCCC..", "..C00C..", "...CC...",
        ".SSSSSS.", "SSSSSSSS", "SS....SS", "00....00"
    },
    boss_behemoth = {
        "S......S", "SS....SS", "SSSSSSSS", "SS0SS0SS",
        "SSSSSSSS", "SSSSSSSS", ".SSSSSS.", "SS....SS"
    },
    benzac = {
        "..WWWW..", ".WP00PW.", ".WPPPPW.", "..WWWW..",
        ".WWWWWW.", "RRWWWWLL", ".RR..LL.", ".00..00."
    },

    -- ---------------------------------------------------------------------
    -- ATO VI: NÚCLEO DO ABISMO (Andares 31 a 36)
    -- ---------------------------------------------------------------------
    abismal = {
        "..XXXX..", ".X0XX0X.", ".XXXXXX.", "..XXXX..",
        ".XXXXXX.", "XXXXXXXX", ".XX..XX.", ".XX..XX."
    },
    devorador = {
        ".XX..XX.", "XXXXXXXX", "XX0XX0XX", "XXXXXXXX",
        "XXXXXXXX", ".XXXXXX.", ".X....X.", "........"
    },
    boss_hidra = {
        "X..X..X.", "X0.X0.X0", "XXXXXXXX", "XXXXXXXX",
        ".XXXXXX.", ".XXXXXX.", "..XXXX..", "........"
    },
    boss_final_benzac = {
        "X.WWWW.X", "XWP00PWX", "XWPPPPWX", ".XWWWWX.",
        "XXXXXXXX", "XXWWWWXX", ".XX..XX.", ".00..00."
    },
     bau_fechado = {
        "........", ".cccccc.", "cCCCCCCc", "cYYYYYYc",
        "cCCYYCCc", "cCCCCCCc", ".cccccc.", "........"
    },
    bau_aberto = {
        ".cccccc.", "cKKKKKKc", "cKKKKKKc", "cYYYYYYc",
        "cCCCCCCc", "cCCCCCCc", ".cccccc.", "........"
    }
}
    boss_slime = {
        ".Y.YY.Y.", "..YYYY..", ".MMMMMM.", "MMYMMYMM",
        "MMMMMMMM", "MMRRRRMM", "mmMMMMmm", ".mmmmmm."
    }
    boss_goblin = {
        ".Y.YY.Y.", ".mYYYYm.", ".mRmmRm.", "..mmmm..",
        "RRRRRRRR", "RRYRRYRR", ".CCCCCC.", ".m....m."
    }
    boss_bolor = {
        ".Y.VV.Y.", "..VVVV..", ".VRVVRV.", ".VVVVVV.",
        "MVVVVVVM", "MVVYYVVM", ".VVVVVV.", ".m....m."
    }
    boss_banha = {
        "Y.YYYY.Y", ".YYYYYY.", "YRYYYYRY", "YYYYYYYY",
        "RRYYYYRR", "RYYYYYYR", ".RRRRRR.", ".C....C."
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