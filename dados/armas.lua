-- =========================================================================
-- DATA/ARMAS.LUA — Weapons Catalog (Easy to edit and expand)
-- To add a weapon, copy a block, change the key and values.
-- Fields: id, nome, bonus (damage), material, subtipo, preco, desc (optional)
-- NOTE: Staves (subtipo = "cajado") kept at original bonus values.
-- =========================================================================
return {
    -- TIER 1: RUSTIC (+2 Damage; staves unchanged)
    adaga_madeira   = { nome = "Wooden Dagger",           bonus = 2, material = "madeira", subtipo = "adaga",   preco = 10, desc = "Light training blade." },
    porrete_osso    = { nome = "Bone Club",               bonus = 2, material = "osso",    subtipo = "maca",    preco = 12, desc = "Heavy bone wrapped in leather." },
    faca_pedra      = { nome = "Stone Knife",             bonus = 2, material = "pedra",   subtipo = "adaga",   preco = 14, desc = "Sharpened stone with a jagged edge." },
    lanca_bambu     = { nome = "Pointed Spear",           bonus = 2, material = "madeira", subtipo = "lanca",   preco = 15, desc = "Light shaft with quick reach." },
    clava_madeira   = { nome = "Gnarled Club",            bonus = 2, material = "madeira", subtipo = "maca",    preco = 15, desc = "Dense oak wood." },
    varinha_lascada = { nome = "Splintered Wand",         bonus = 1, material = "madeira", subtipo = "cajado",  preco = 16, desc = "Rustic arcane focus.", manaBonus = 2 },
    machado_pedra   = { nome = "Stone Axe",               bonus = 2, material = "pedra",   subtipo = "machado", preco = 18, desc = "Crude stone edge." },

    -- TIER 2: BRONZE (+4 Damage; staves unchanged)
    adaga_bronze    = { nome = "Bronze Dagger",           bonus = 4, material = "bronze",  subtipo = "adaga",   preco = 30, desc = "Fast and well-balanced." },
    espada_bronze   = { nome = "Bronze Sword",            bonus = 4, material = "bronze",  subtipo = "espada",  preco = 35, desc = "Reliable militia blade." },
    maca_bronze     = { nome = "Bronze Mace",             bonus = 4, material = "bronze",  subtipo = "maca",    preco = 36, desc = "Crushes bones and shells." },
    machado_bronze  = { nome = "Bronze Axe",              bonus = 4, material = "bronze",  subtipo = "machado", preco = 38, desc = "Broad cast-bronze edge." },
    lanca_bronze    = { nome = "Bronze Spear",            bonus = 4, material = "bronze",  subtipo = "lanca",   preco = 40, desc = "Piercing bronze tip." },
    cajado_bronze   = { nome = "Bronze Staff",            bonus = 2, material = "bronze",  subtipo = "cajado",  preco = 42, desc = "Good conductor of arcane energy.", manaBonus = 6 },

    -- TIER 3: IRON (+5 Reinforced / +6 Heavy; staves unchanged)
    adaga_ferro     = { nome = "Iron Stiletto",           bonus = 5, material = "ferro",   subtipo = "adaga",   preco = 48, desc = "Finds gaps in armor." },
    lanca_ferro     = { nome = "Iron Pike",               bonus = 5, material = "ferro",   subtipo = "lanca",   preco = 54, desc = "Standard of the Peasantbulil guard." },
    espada_ferro    = { nome = "Iron Longsword",          bonus = 5, material = "ferro",   subtipo = "espada",  preco = 55, desc = "Simple hammer-forged steel." },
    cajado_freixo   = { nome = "Enchanted Staff",         bonus = 2, material = "madeira", subtipo = "cajado",  preco = 56, desc = "Runes carved into the wood.", manaBonus = 16 },
    machado_ferro   = { nome = "Iron Axe",                bonus = 6, material = "ferro",   subtipo = "machado", preco = 62, desc = "Heavy battle axe." },
    martelo_ferro   = { nome = "Iron Hammer",             bonus = 6, material = "ferro",   subtipo = "martelo", preco = 64, desc = "Demolishing impact." },

    -- TIER 4: STEEL & SILVER (+8 Damage; staves unchanged)
    rapieira_aco    = { nome = "Steel Rapier",            bonus = 8, material = "aco",     subtipo = "espada",  preco = 85,  desc = "Swift and precise thrust." },
    foice_aco       = { nome = "Steel Scythe",            bonus = 8, material = "aco",     subtipo = "machado", preco = 92,  desc = "Reaping curve." },
    espada_aco      = { nome = "Steel Broadsword",        bonus = 8, material = "aco",     subtipo = "espada",  preco = 95,  desc = "High-alloy tempered steel." },
    machadinha_aco  = { nome = "Steel Double Axe",        bonus = 8, material = "aco",     subtipo = "machado", preco = 98,  desc = "Two lethal edges." },
    martelo_guerra_aco = { nome = "Steel Hammer",         bonus = 8, material = "aco",     subtipo = "martelo", preco = 100, desc = "Shatters shields with ease." },
    alabarda_aco    = { nome = "Steel Halberd",           bonus = 8, material = "aco",     subtipo = "lanca",   preco = 105, desc = "Spear and axe combined." },
    varinha_prateada= { nome = "Silver Wand",             bonus = 3, material = "prata",   subtipo = "cajado",  preco = 110, desc = "Pure silver amplifies spells." },
    lamina_prata    = { nome = "Silver Blade",            bonus = 8, material = "prata",   subtipo = "espada",  preco = 115, desc = "Feared by the undead." },
    adaga_aco = { nome = "Steel Dirk", bonus = 8, material = "aco", subtipo = "adaga", preco = 78, desc = "Balanced steel dagger for quick strikes." },
    maca_aco = { nome = "Steel Flanged Mace", bonus = 8, material = "aco", subtipo = "maca", preco = 88, desc = "Flanged head built to dent armor." },
    cajado_carvalho_runico= { nome = "Runic Oak Staff", bonus = 3, material = "madeira", subtipo = "cajado", preco = 105, desc = "Ancient oak carved with mana conduits.", manaBonus = 24 },

    -- TIER 5: OBSIDIAN, TITANIUM & RELICS (+10 Damage; staves unchanged)
    cimitarra_obsidiana  = { nome = "Obsidian Scimitar",   bonus = 10, material = "obsidiana", subtipo = "espada",  preco = 160, desc = "Razor-sharp volcanic glass." },
    maca_estelar_titanio = { nome = "Titanium Mace",       bonus = 10, material = "titanio",   subtipo = "maca",    preco = 175, desc = "Ultralight metal alloy." },
    lanca_obsidiana      = { nome = "Obsidian Spear",      bonus = 10, material = "obsidiana", subtipo = "lanca",   preco = 180, desc = "Pierces thick plates." },
    montante_titanio     = { nome = "Titanium Greatsword", bonus = 10, material = "titanio",   subtipo = "espada",  preco = 185, desc = "Colossal high-tech sword." },
    tridente_profundezas = { nome = "Abyssal Trident",     bonus = 10, material = "titanio",   subtipo = "lanca",   preco = 185, desc = "Forged in the abyssal trenches." },
    machado_titanio      = { nome = "Titanium Axe",        bonus = 10, material = "titanio",   subtipo = "machado", preco = 190, desc = "Vibrating blade." },
    cetro_arcano_cristal = { nome = "Frost Scepter",       bonus = 4,  material = "cristal",   subtipo = "cajado",  preco = 195, desc = "Pulses with arcane cold.", manaBonus = 38 },
    glaive_adamante      = { nome = "Adamantine Glaive",   bonus = 10, material = "adamante",  subtipo = "espada",  preco = 200, desc = "Indestructible edge." },
    adaga_obsidiana = { nome = "Obsidian Fang", bonus = 10, material = "obsidiana", subtipo = "adaga", preco = 155, desc = "Silent, razor-thin volcanic blade." },
    martelo_obsidiana = { nome = "Obsidian Maul", bonus = 10, material = "obsidiana", subtipo = "martelo", preco = 178, desc = "Heavy volcanic slab on an iron shaft." },

    -- BOSS TROPHIES (+11 to +12 Damage; staves unchanged)
    lanca_infernal    = { nome = "Wyvern Spear",          bonus = 11, material = "fogo",     subtipo = "lanca",   preco = 240, raridade = "epica", desc = "Still burns with embers of the forge." },
    martelo_gelo      = { nome = "Glacial Giant Hammer",  bonus = 12, material = "gelo",     subtipo = "martelo", preco = 300, raridade = "epica", desc = "Absolute cold with every strike." },
    luvas_boxe_benzac = { nome = "Dr. Benzac's Gloves",   bonus = 12, material = "titanio",  subtipo = "maca",    preco = 380, raridade = "epica", desc = "Scientific knockout guaranteed." },
    adaga_adamante = { nome = "Adamantine Stiletto", bonus = 12, material = "adamante", subtipo = "adaga", preco = 260, desc = "Pierces even military-grade plating." },
    espada_adamante = { nome = "Adamantine Longsword", bonus = 12, material = "adamante", subtipo = "espada", preco = 285, desc = "Holds an eternal, unchipping edge." },
    machado_adamante = { nome = "Adamantine Greataxe", bonus = 12, material = "adamante", subtipo = "machado", preco = 295, desc = "Cleaves shields and bone alike." },
    cajado_adamante = { nome = "Adamantine Conduit", bonus = 5, material = "adamante", subtipo = "cajado", preco = 310, desc = "Channels raw arcane energy without fracture.", manaBonus = 46 },
    lanca_adamante = { nome = "Adamantine Halberd", bonus = 12, material = "adamante", subtipo = "lanca", preco = 300, desc = "Unbreakable reach weapon." },

    -- TIER 6: LEGENDARY BOSANO WEAPONS (+15 / +17 Damage; staves unchanged)
    espada_bosana  = { nome = "Bosano Blade",   bonus = 15, material = "eter_bosano", subtipo = "espada",  raridade = "bosana", preco = 1600, desc = "Legendary relic of the Forge." },
    machado_bosano = { nome = "Bosano Axe",     bonus = 15, material = "eter_bosano", subtipo = "machado", raridade = "bosana", preco = 1600, desc = "Splits mountains in half." },
    lanca_bosana   = { nome = "Bosano Spear",   bonus = 15, material = "eter_bosano", subtipo = "lanca",   raridade = "bosana", preco = 1600, desc = "Pierces any armor." },
    martelo_bosano = { nome = "Bosano Hammer",  bonus = 15, material = "eter_bosano", subtipo = "martelo", raridade = "bosana", preco = 1600, desc = "Echoes like thunder." },
    cajado_bosano  = { nome = "Bosano Staff",   bonus = 6,  material = "eter_bosano", subtipo = "cajado",  raridade = "bosana", preco = 1600, desc = "Pinnacle of arcane power." },
    adaga_bosana = { nome = "Bosano Fang", bonus = 15, material = "eter_bosano", subtipo = "adaga", raridade = "bosana", preco = 1600, desc = "Strikes faster than the eye can follow.", manaBonus = 86 },
    maca_bosana = { nome = "Bosano Morning Star", bonus = 15, material = "eter_bosano", subtipo = "maca", raridade = "bosana", preco = 1600, desc = "Radiates crushing astral force." },
    lamina_solar = { nome = "Solaris Greatsword", bonus = 17, material = "fogo", subtipo = "espada", raridade = "epica", preco = 2800, desc = "Blazes with the heat of a dying star." },
    cajado_vazio = { nome = "Voidweaver Staff", bonus = 7, material = "eter_maldito", subtipo = "cajado", raridade = "epica", preco = 2950, desc = "Draws mana straight from the abyss.", manaBonus = 74 },

    -- TIER 7: SECRET OMANDINE WEAPONS (+21 Damage; staves unchanged)
    espada_omandine  = { nome = "Omandine Blade",   bonus = 21, material = "eter_maldito", subtipo = "espada",  raridade = "bosana", preco = 5600, desc = "Omandine Relic." },
    machado_omandine = { nome = "Omandine Axe",     bonus = 21, material = "eter_maldito", subtipo = "machado", raridade = "bosana", preco = 5600, desc = "Omandine Ezergonal." },
    lanca_omandine   = { nome = "Omandine Spear",   bonus = 21, material = "eter_maldito", subtipo = "lanca",   raridade = "bosana", preco = 5600, desc = "Omandine Piercer." },
    martelo_omandine = { nome = "Omandine Hammer",  bonus = 21, material = "eter_maldito", subtipo = "martelo", raridade = "bosana", preco = 5600, desc = "Omandine Skullcrusher." },
    cajado_omandine  = { nome = "Omandine Staff",   bonus = 8,  material = "eter_maldito", subtipo = "cajado",  raridade = "bosana", preco = 5600, desc = "Omandine vital energy.", manaBonus = 102 },
    adaga_omandine = { nome = "Omandine Shadowblade", bonus = 21, material = "eter_maldito", subtipo = "adaga", raridade = "bosana", preco = 5600, desc = "Cursed assassin relic." },
    maca_omandine = { nome = "Omandine Crusher", bonus = 21, material = "eter_maldito", subtipo = "maca", raridade = "bosana", preco = 5600, desc = "Shatters willpower and bone." },

    -- TIER 8: BRUTAL WEAPONS (+28/+30/+32) & JOHNNY DELGADO'S SPEAR (+52)
    brutalismo         = { nome = "Total Brutality",        bonus = 28, material = "brutalidade", subtipo = "espada",  raridade = "bosana", preco = 550950, desc = "Brutal Relic." },
    machado_brutalismo = { nome = "Brutal Cleaver",         bonus = 30, material = "brutalidade", subtipo = "machado", raridade = "bosana", preco = 620000, desc = "Pure, unfiltered devastation." },
    martelo_brutalismo = { nome = "Brutal Earthshaker",     bonus = 32, material = "brutalidade", subtipo = "martelo", raridade = "bosana", preco = 710000, desc = "Cracks the dungeon floor on impact." },
    lanca_brutalismo   = { nome = "Johnny Delgado's Spear", bonus = 52, material = "brutalidade", subtipo = "lanca",   raridade = "bosana", preco = 820000, desc = "The supreme lance of Johnny Delgado. Pierces to the death." },
}
