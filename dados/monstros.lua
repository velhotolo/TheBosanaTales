-- =========================================================================
-- DATA/MONSTROS.LUA — Complete Bestiary (32 Original + 20 New = 52)
-- To edit or create a monster, simply add/modify a block below.
-- Main fields:
--   nome, sprite (24x24), pod, haz, arm, maxHp, xp, ouro = {min, max}
--   ehBoss = true (no 3d6 dice cap and prevents fleeing)
--   magias = { { nome, custo, tipo = "ataque"|"cura", potencia, chanceUso } }
--   loot   = { item = "id_em_dados", chance = 0..100 }
-- =========================================================================
return {
    -- =====================================================================
    -- ACT I: STONE RUINS (Floors 1 to 6)
    -- =====================================================================
    slime = {
        nome = "Slime", sprite = "slime",
        pod = 2, haz = 1, arm = 1, maxHp = 25, xp = 30, ouro = { 4, 9 },
        loot = { item = "pocao_cura_leve", chance = 25 }
    },
    goblin = {
        nome = "Sly Goblin", sprite = "goblin",
        pod = 2, haz = 1, arm = 2, maxHp = 35, xp = 45, ouro = { 6, 13 },
        loot = { item = "adaga_madeira", chance = 15 }
    },
    rato_lama = {
        nome = "Mud Rat", sprite = "rato_lama",
        pod = 2, haz = 2, arm = 2, maxHp = 48, xp = 50, ouro = { 5, 11 },
        loot = { item = "pocao_cura_leve", chance = 15 }
    },
    morcego = {
        nome = "Cave Bat", sprite = "morcego",
        pod = 3, haz = 3, arm = 2, maxHp = 25, mana = 16, maxMana = 16, xp = 70, ouro = { 5, 10 },
        magias = { { nome = "Uabaroal Screech", custo = 6, tipo = "ataque", potencia = 7, chanceUso = 55 } }
    },
    harpia = {
        nome = "Winged Harpy", sprite = "harpia",
        pod = 3, haz = 3, arm = 2, maxHp = 50, mana = 14, maxMana = 14, xp = 80, ouro = { 10, 18 },
        magias = { { nome = "Sonic Shriek", custo = 7, tipo = "ataque", potencia = 11, chanceUso = 55 } }
    },
    diabretedechifres = {
        nome = "Horned Imp", sprite = "diabretedechifres",
        pod = 3, haz = 1, arm = 3, maxHp = 68, mana = 16, maxMana = 16, xp = 100, ouro = { 12, 22 },
        magias = { { nome = "Sebaceous Fireballs", custo = 5, tipo = "ataque", potencia = 8, chanceUso = 50 } }
    },
    -- 4 NEW FROM ACT I
    kobold_saqueador = {
        nome = "Kobold Raider", sprite = "kobold_saqueador",
        pod = 2, haz = 2, arm = 1, maxHp = 30, xp = 35, ouro = { 9, 18 },
        loot = { item = "faca_pedra", chance = 18 }
    },
    aranha_musgo = {
        nome = "Moss Spider", sprite = "aranha_musgo",
        pod = 3, haz = 1, arm = 1, maxHp = 52, mana = 12, maxMana = 12, xp = 60, ouro = { 7, 14 },
        magias = { { nome = "Venomous Web", custo = 6, tipo = "ataque", potencia = 8, chanceUso = 45 } },
        loot = { item = "pocao_cura_leve", chance = 35 }
    },
    besouro_couraca = {
        nome = "Armored Beetle", sprite = "besouro_couraca",
        pod = 2, haz = 1, arm = 5, maxHp = 85, xp = 125, ouro = { 8, 16 },
        vantagens = { resistencia = true },
        loot = { item = "armadura_couro_cru", chance = 55 }
    },
    bandido_ruinas = {
        nome = "Ruins Bandit", sprite = "bandido_ruinas",
        pod = 4, haz = 2, arm = 2, maxHp = 45, xp = 150, ouro = { 14, 24 },
        loot = { item = "espada_bronze", chance = 45 }
    },
    -- ACT I BOSSES
    boss_slime = {
        nome = "Slime King", sprite = "boss_slime", ehBoss = true,
        pod = 5, haz = 2, arm = 3, maxHp = 175, mana = 28, maxMana = 28, xp = 500, ouro = { 60, 90 },
        magias = { { nome = "Acid Split", custo = 9, tipo = "ataque", potencia = 10, chanceUso = 80 } },
        loot = { item = "anel_armanza", chance = 100 }
    },
    boss_goblin = {
        nome = "Goblin Chief Mamadillies", sprite = "boss_goblin", ehBoss = true,
        pod = 6, haz = 2, arm = 4, maxHp = 205, xp = 850, ouro = { 90, 130 },
        vantagens = { lutador = true, lutador = true, lutador = true },
        loot = { item = "machado_ferro", chance = 50 }
    },

    -- =====================================================================
    -- ACT II: SLUDGE SEWERS (Floors 7 to 12)
    -- =====================================================================
    zumbi = {
        nome = "Putrid Zombie", sprite = "zumbi",
        pod = 6, haz = 1, arm = 2, maxHp = 50, xp = 110, ouro = { 10, 18 },
        vantagens = { resistencia = true, lento = true },
        loot = { item = "pocao_cura_moderada", chance = 20 }
    },
    sapo_lodo = {
        nome = "Venomous Toad", sprite = "sapo_lodo",
        pod = 5, haz = 4, arm = 3, maxHp = 50, mana = 18, maxMana = 18, xp = 125, ouro = { 12, 20 },
        magias = { { nome = "Toxic Sludge", custo = 6, tipo = "ataque", potencia = 12, chanceUso = 50 } }
    },
    sahagin = {
        nome = "Sassichin Warrior", sprite = "sahagin",
        pod = 7, haz = 4, arm = 3, maxHp = 80, mana = 20, maxMana = 20, xp = 200, ouro = { 16, 26 },
        magias = { { nome = "Water Trident", custo = 8, tipo = "ataque", potencia = 13, chanceUso = 40 } },
        loot = { item = "elixir_eter", chance = 22 }
    },
    -- 4 NEW FROM ACT II
    sanguessuga_gigante = {
        nome = "Giant Leech", sprite = "sanguessuga_gigante",
        pod = 8, haz = 2, arm = 1, maxHp = 45, mana = 16, maxMana = 16, xp = 205, ouro = { 10, 18 },
        magias = { { nome = "Dark Drain", custo = 6, tipo = "cura", potencia = 12, chanceUso = 40 } }
    },
    verme_esgoto = {
        nome = "Sewer Worm", sprite = "verme_esgoto",
        pod = 9, haz = 2, arm = 2, maxHp = 60, xp = 230, ouro = { 12, 22 },
        loot = { item = "oleo_regeneracao", chance = 45 }
    },
    cogumelo_toxico = {
        nome = "Toxic Mushroom", sprite = "cogumelo_toxico",
        pod = 6, haz = 3, arm = 4, maxHp = 55, mana = 20, maxMana = 20, xp = 155, ouro = { 13, 22 },
        magias = { { nome = "Fetid Spore", custo = 7, tipo = "ataque", potencia = 12, chanceUso = 55 } },
        loot = { item = "pocao_hanzanabil", chance = 20 }
    },
    crocodilo_lodo = {
        nome = "Sludge Crocodile", sprite = "crocodilo_lodo",
        pod = 8, haz = 3, arm = 5, maxHp = 70, xp = 265, ouro = { 18, 30 },
        vantagens = { resistencia = true, lutador = true },
        loot = { item = "armadura_escamas_bronze", chance = 22 }
    },
    -- ACT II BOSSES
    boss_bolor = {
        nome = "Mold Lord", sprite = "boss_bolor", ehBoss = true,
        pod = 9, haz = 3, arm = 6, maxHp = 250, mana = 50, maxMana = 50, xp = 1200, ouro = { 110, 160 },
        magias = {
            { nome = "Spore Cloud",    custo = 12, tipo = "ataque", potencia = 16, chanceUso = 45 },
            { nome = "Fungal Regeneration", custo = 10, tipo = "cura",   potencia = 22, chanceUso = 30 }
        },
        loot = { item = "pocao_furia", chance = 100 }
    },
    boss_banha = {
        nome = "Emperor of Moldy Grease", sprite = "boss_banha", ehBoss = true,
        pod = 10, haz = 2, arm = 7, maxHp = 320, xp = 1500, ouro = { 140, 195 },
        vantagens = { resistencia = true },
        loot = { item = "peitoral_reforcado", chance = 100 }
    },

    -- =====================================================================
    -- ACT III: LAVA FORGE (Floors 13 to 18)
    -- =====================================================================
    elemental_lava = {
        nome = "Magma Elemental", sprite = "elemental_lava",
        pod = 7, haz = 3, arm = 4, maxHp = 68, mana = 25, maxMana = 25, xp = 205, ouro = { 20, 32 },
        magias = { { nome = "Igneous Eruption", custo = 9, tipo = "ataque", potencia = 16, chanceUso = 50 } }
    },
    golem_ferro = {
        nome = "Stone Golem", sprite = "golem_ferro",
        pod = 8, haz = 1, arm = 12, maxHp = 120, xp = 400, ouro = { 22, 36 },
        vantagens = { resistencia = true },
        loot = { item = "pedra_amolar", chance = 30 }
    },
    armadura_viva = {
        nome = "Arcane Armor", sprite = "armadura_viva",
        pod = 4, haz = 3, arm = 10, maxHp = 150, xp = 570, ouro = { 24, 38 },
        loot = { item = "espada_aco", chance = 18 }
    },
    -- 3 NEW FROM ACT III
    salamandra_ignea = {
        nome = "Fire Salamander", sprite = "salamandra_ignea",
        pod = 12, haz = 4, arm = 2, maxHp = 60, mana = 22, maxMana = 22, xp = 390, ouro = { 20, 34 },
        magias = { { nome = "Ember Breath", custo = 8, tipo = "ataque", potencia = 15, chanceUso = 50 } }
    },
    cao_infernal = {
        nome = "Hellhound", sprite = "cao_infernal",
        pod = 9, haz = 5, arm = 3, maxHp = 70, xp = 305, ouro = { 22, 35 },
        loot = { item = "pocao_podanza", chance = 16 }
    },
    diabo_cinzas = {
        nome = "Ash Devil", sprite = "diabo_cinzas",
        pod = 8, haz = 4, arm = 5, maxHp = 78, mana = 26, maxMana = 26, xp = 305, ouro = { 26, 40 },
        magias = { { nome = "Ash Rain", custo = 9, tipo = "ataque", potencia = 17, chanceUso = 55 } },
        loot = { item = "anel_podanza", chance = 10 }
    },
    -- ACT III BOSSES
    boss_quimera = {
        nome = "Magma Chimera", sprite = "boss_quimera", ehBoss = true,
        pod = 15, haz = 4, arm = 6, maxHp = 590, mana = 40, maxMana = 40, xp = 2350, ouro = { 170, 230 },
        magias = { { nome = "Flame Breath", custo = 12, tipo = "ataque", potencia = 20, chanceUso = 45 } },
        loot = { item = "elixir_eter", chance = 100 }
    },
    boss_wyvern = {
        nome = "Fire Wyvern", sprite = "boss_wyvern", ehBoss = true,
        pod = 18, haz = 5, arm = 12, maxHp = 600, mana = 45, maxMana = 45, xp = 3650, ouro = { 210, 280 },
        magias = { { nome = "Ember Storm", custo = 14, tipo = "ataque", potencia = 24, chanceUso = 50 } },
        loot = { item = "lanca_infernal", chance = 100 }
    },

    -- =====================================================================
    -- ACT IV: FROZEN CRYPT (Floors 19 to 24)
    -- =====================================================================
    esqueleto = {
        nome = "Skeleton Soldier", sprite = "esqueleto",
        pod = 8, haz = 4, arm = 4, maxHp = 74, xp = 320, ouro = { 26, 40 }
    },
    fantasma = {
        nome = "Frost Wraith", sprite = "fantasma",
        pod = 9, haz = 5, arm = 3, maxHp = 68, mana = 30, maxMana = 30, xp = 335, ouro = { 28, 44 },
        magias = { { nome = "Freezing Touch", custo = 10, tipo = "ataque", potencia = 18, chanceUso = 55 } }
    },
    mumia = {
        nome = "Ancient Mummy", sprite = "mumia",
        pod = 12, haz = 2, arm = 6, maxHp = 90, xp = 625, ouro = { 30, 48 },
        loot = { item = "pocao_bosana", chance = 22 }
    },
    gargula = {
        nome = "Petrified Gargoyle", sprite = "gargula",
        pod = 9, haz = 3, arm = 14, maxHp = 195, xp = 970, ouro = { 32, 50 },
        vantagens = { resistencia = true }
    },
    -- 3 NEW FROM ACT IV
    vampiro_menor = {
        nome = "Lesser Vampire", sprite = "vampiro_menor",
        pod = 9, haz = 5, arm = 4, maxHp = 84, mana = 28, maxMana = 28, xp = 560, ouro = { 34, 52 },
        magias = { { nome = "Crimson Bite", custo = 9, tipo = "cura", potencia = 18, chanceUso = 40 } },
        loot = { item = "anel_vitalidade", chance = 10 }
    },
    banshee_gelida = {
        nome = "Frost Banshee", sprite = "banshee_gelida",
        pod = 8, haz = 6, arm = 4, maxHp = 76, mana = 34, maxMana = 34, xp = 465, ouro = { 32, 50 },
        magias = { { nome = "Glacial Wail", custo = 11, tipo = "ataque", potencia = 20, chanceUso = 60 } }
    },
    cavaleiro_morte = {
        nome = "Death Knight", sprite = "cavaleiro_morte",
        pod = 10, haz = 4, arm = 7, maxHp = 106, xp = 495, ouro = { 40, 62 },
        vantagens = { lutador = true },
        loot = { item = "lamina_prata", chance = 14 }
    },
    -- ACT IV BOSSES
    boss_manticora = {
        nome = "Glacial Manticore", sprite = "boss_manticora", ehBoss = true,
        pod = 22, haz = 5, arm = 7, maxHp = 980, mana = 45, maxMana = 45, xp = 4000, ouro = { 240, 320 },
        magias = { { nome = "Ice Spikes", custo = 14, tipo = "ataque", potencia = 25, chanceUso = 50 } },
        loot = { item = "anel_armanza", chance = 100 }
    },
    boss_gigante = {
        nome = "Frost Giant", sprite = "boss_gigante", ehBoss = true,
        pod = 24, haz = 3, arm = 8, maxHp = 1240, xp = 5250, ouro = { 280, 360 },
        vantagens = { lutador = true },
        loot = { item = "martelo_gelo", chance = 100 }
    },

    -- =====================================================================
    -- ACT V: HIGH-TECH SECTOR (Floors 25 to 30)
    -- =====================================================================
    robo_neon = {
        nome = "High-Tech Drone", sprite = "robo_neon",
        pod = 10, haz = 5, arm = 6, maxHp = 98, mana = 35, maxMana = 35, xp = 320, ouro = { 42, 66 },
        vantagens = { resistencia = true },
        magias = {
            { nome = "Adrenaline Injection", custo = 12, tipo = "cura",   potencia = 24, chanceUso = 30 },
            { nome = "Chemical Discharge",      custo = 14, tipo = "ataque", potencia = 22, chanceUso = 50 }
        }
    },
    ciborgue = {
        nome = "Cyborg Sentinel", sprite = "ciborgue",
        pod = 11, haz = 5, arm = 6, maxHp = 108, xp = 345, ouro = { 46, 72 },
        loot = { item = "elixir_eter", chance = 25 }
    },
    torreta = {
        nome = "Plasma Turret", sprite = "torreta",
        pod = 11, haz = 2, arm = 7, maxHp = 94, mana = 40, maxMana = 40, xp = 360, ouro = { 48, 75 },
        magias = { { nome = "Focused Beam", custo = 10, tipo = "ataque", potencia = 24, chanceUso = 60 } }
    },
    -- 3 NEW FROM ACT V
    sentinela_laser = {
        nome = "Laser Sentinel", sprite = "sentinela_laser",
        pod = 11, haz = 6, arm = 5, maxHp = 96, mana = 36, maxMana = 36, xp = 350, ouro = { 46, 70 },
        magias = { { nome = "Photon Shot", custo = 10, tipo = "ataque", potencia = 23, chanceUso = 55 } }
    },
    mutante_quimico = {
        nome = "Chemical Mutant", sprite = "mutante_quimico",
        pod = 12, haz = 4, arm = 6, maxHp = 118, xp = 375, ouro = { 50, 78 },
        loot = { item = "pocao_armanza", chance = 22 }
    },
    drone_medico = {
        nome = "Medic Drone", sprite = "drone_medico",
        pod = 8, haz = 5, arm = 6, maxHp = 92, mana = 45, maxMana = 45, xp = 340, ouro = { 44, 68 },
        magias = { { nome = "Repair Nanobots", custo = 10, tipo = "cura_aliado", potencia = 26, chanceUso = 70 } },
        loot = { item = "pocao_dalibosilbosana", chance = 12 }
    },
    -- ACT V BOSSES
    boss_behemoth = {
        nome = "Mecha-Behemoth", sprite = "boss_behemoth", ehBoss = true,
        pod = 13, haz = 4, arm = 8, maxHp = 500, mana = 50, maxMana = 50, xp = 2700, ouro = { 340, 440 },
        magias = { { nome = "Electrical Overload", custo = 16, tipo = "ataque", potencia = 30, chanceUso = 45 } },
        loot = { item = "blindagem_titanio", chance = 100 }
    },
    boss_benzac = {
        nome = "Dr. Benzac Omandine", sprite = "benzac", ehBoss = true,
        pod = 14, haz = 6, arm = 8, maxHp = 580, mana = 60, maxMana = 60, xp = 3400, ouro = { 420, 540 },
        magias = {
            { nome = "Biochemical Cocktail",   custo = 18, tipo = "cura",   potencia = 45, chanceUso = 35 },
            { nome = "Cross-Punch Combo", custo = 15, tipo = "ataque", potencia = 34, chanceUso = 50 }
        },
        loot = { item = "luvas_boxe_benzac", chance = 100 }
    },

    -- =====================================================================
    -- ACT VI: ABYSS CORE (Floors 31 to 36)
    -- =====================================================================
    abismal = {
        nome = "Abyssal Guard", sprite = "abismal",
        pod = 12, haz = 5, arm = 7, maxHp = 130, mana = 40, maxMana = 40, xp = 440, ouro = { 62, 95 },
        vantagens = { resistencia = true },
        magias = { { nome = "Void Pulse", custo = 14, tipo = "ataque", potencia = 28, chanceUso = 50 } },
        loot = { item = "pocao_bosana", chance = 30 }
    },
    devorador = {
        nome = "Soul Devourer", sprite = "devorador",
        pod = 13, haz = 6, arm = 6, maxHp = 124, xp = 465, ouro = { 66, 100 }
    },
    -- 3 NEW FROM ACT VI
    olho_vazio = {
        nome = "Eye of the Void", sprite = "olho_vazio",
        pod = 12, haz = 7, arm = 6, maxHp = 118, mana = 50, maxMana = 50, xp = 475, ouro = { 68, 102 },
        magias = { { nome = "Entropic Ray", custo = 14, tipo = "ataque", potencia = 31, chanceUso = 65 } },
        loot = { item = "pocao_xibalahanzaril", chance = 20 }
    },
    arauto_caos = {
        nome = "Herald of Chaos", sprite = "arauto_caos",
        pod = 14, haz = 6, arm = 7, maxHp = 142, mana = 45, maxMana = 45, xp = 520, ouro = { 74, 110 },
        magias = { { nome = "Chaotic Rift", custo = 16, tipo = "ataque", potencia = 33, chanceUso = 55 } },
        loot = { item = "pocao_furia", chance = 24 }
    },
    titan_sombrio = {
        nome = "Shadow Titan", sprite = "titan_sombrio",
        pod = 15, haz = 4, arm = 9, maxHp = 165, xp = 580, ouro = { 85, 125 },
        vantagens = { resistencia = true, lutador = true },
        loot = { item = "armadura_adamante", chance = 12 }
    },
    -- ACT VI BOSSES
    boss_hidra = {
        nome = "Chaos Hydra", sprite = "boss_hidra", ehBoss = true,
        pod = 15, haz = 5, arm = 8, maxHp = 680, mana = 65, maxMana = 65, xp = 4400, ouro = { 520, 680 },
        magias = { { nome = "Triple Abyssal Breath", custo = 20, tipo = "ataque", potencia = 38, chanceUso = 50 } },
        loot = { item = "coroa_abissal", chance = 100 }
    },
    boss_final_benzac = {
        nome = "Primordial Benzac", sprite = "boss_final_benzac", ehBoss = true, ehBossFinal = true,
        pod = 24, haz = 15, arm = 18, maxHp = 3250, mana = 185, maxMana = 185, xp = 80000, ouro = { 900, 1200 },
        vantagens = { resistencia = true, lutador = true },
        magias = {
            { nome = "Organic Nuclear Fusion",    custo = 24, tipo = "ataque", potencia = 44, chanceUso = 88 },
            { nome = "Total Cellular Regeneration", custo = 24, tipo = "cura",   potencia = 65, chanceUso = 28 }
        },
        loot = { item = "trofeu_mestre_da_forja", chance = 100 }
    },
}
