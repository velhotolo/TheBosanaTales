-- =========================================================================
-- DATA/ARMAS.LUA — Weapons Catalog (Easy to edit and expand)
-- To add a weapon, copy a block, change the key and values.
-- Fields: id, nome, bonus (damage), material, subtipo, preco, desc (optional)
-- =========================================================================
return {
    -- TIER 1: RUSTIC (+1 Damage)
    adaga_madeira   = { nome = "Wooden Dagger",           bonus = 1, material = "madeira", subtipo = "adaga",   preco = 10, desc = "Light training blade." },
    porrete_osso    = { nome = "Bone Club",               bonus = 1, material = "osso",    subtipo = "maca",    preco = 12, desc = "Heavy bone wrapped in leather." },
    faca_pedra      = { nome = "Stone Knife",             bonus = 1, material = "pedra",   subtipo = "adaga",   preco = 14, desc = "Sharpened stone with a jagged edge." },
    lanca_bambu     = { nome = "Pointed Spear",           bonus = 1, material = "madeira", subtipo = "lanca",   preco = 15, desc = "Light shaft with quick reach." },
    clava_madeira   = { nome = "Gnarled Club",            bonus = 1, material = "madeira", subtipo = "maca",    preco = 15, desc = "Dense oak wood." },
    varinha_lascada = { nome = "Splintered Wand",         bonus = 1, material = "madeira", subtipo = "cajado",  preco = 16, desc = "Rustic arcane focus." },
    machado_pedra   = { nome = "Stone Axe",               bonus = 1, material = "pedra",   subtipo = "machado", preco = 18, desc = "Crude stone edge." },

    -- TIER 2: BRONZE (+2 Damage)
    adaga_bronze    = { nome = "Bronze Dagger",           bonus = 2, material = "bronze",  subtipo = "adaga",   preco = 30, desc = "Fast and well-balanced." },
    espada_bronze   = { nome = "Bronze Sword",            bonus = 2, material = "bronze",  subtipo = "espada",  preco = 35, desc = "Reliable militia blade." },
    maca_bronze     = { nome = "Bronze Mace",             bonus = 2, material = "bronze",  subtipo = "maca",    preco = 36, desc = "Crushes bones and shells." },
    machado_bronze  = { nome = "Bronze Axe",              bonus = 2, material = "bronze",  subtipo = "machado", preco = 38, desc = "Broad cast-bronze edge." },
    lanca_bronze    = { nome = "Bronze Spear",            bonus = 2, material = "bronze",  subtipo = "lanca",   preco = 40, desc = "Piercing bronze tip." },
    cajado_bronze   = { nome = "Bronze Staff",            bonus = 2, material = "bronze",  subtipo = "cajado",  preco = 42, desc = "Good conductor of arcane energy." },

    -- TIER 3: IRON (+2 Reinforced Damage / +3 Special)
    adaga_ferro     = { nome = "Iron Stiletto",           bonus = 2, material = "ferro",   subtipo = "adaga",   preco = 48, desc = "Finds gaps in armor." },
    lanca_ferro     = { nome = "Iron Pike",               bonus = 2, material = "ferro",   subtipo = "lanca",   preco = 54, desc = "Standard of the Peasantbulil guard." },
    espada_ferro    = { nome = "Iron Longsword",          bonus = 2, material = "ferro",   subtipo = "espada",  preco = 55, desc = "Simple hammer-forged steel." },
    cajado_freixo   = { nome = "Enchanted Staff",         bonus = 2, material = "madeira", subtipo = "cajado",  preco = 56, desc = "Runes carved into the wood." },
    machado_ferro   = { nome = "Iron Axe",                bonus = 3, material = "ferro",   subtipo = "machado", preco = 62, desc = "Heavy battle axe." },
    martelo_ferro   = { nome = "Iron Hammer",             bonus = 3, material = "ferro",   subtipo = "martelo", preco = 64, desc = "Demolishing impact." },

    -- TIER 4: STEEL & SILVER (+3 Damage)
    rapieira_aco    = { nome = "Steel Rapier",            bonus = 3, material = "aco",     subtipo = "espada",  preco = 85,  desc = "Swift and precise thrust." },
    foice_aco       = { nome = "Steel Scythe",            bonus = 3, material = "aco",     subtipo = "machado", preco = 92,  desc = "Reaping curve." },
    espada_aco      = { nome = "Steel Broadsword",        bonus = 3, material = "aco",     subtipo = "espada",  preco = 95,  desc = "High-alloy tempered steel." },
    machadinha_aco  = { nome = "Steel Double Axe",        bonus = 3, material = "aco",     subtipo = "machado", preco = 98,  desc = "Two lethal edges." },
    martelo_guerra_aco = { nome = "Steel Hammer",         bonus = 3, material = "aco",     subtipo = "martelo", preco = 100, desc = "Shatters shields with ease." },
    alabarda_aco    = { nome = "Steel Halberd",           bonus = 3, material = "aco",     subtipo = "lanca",   preco = 105, desc = "Spear and axe combined." },
    varinha_prateada= { nome = "Silver Wand",             bonus = 3, material = "prata",   subtipo = "cajado",  preco = 110, desc = "Pure silver amplifies spells." },
    lamina_prata    = { nome = "Silver Blade",            bonus = 3, material = "prata",   subtipo = "espada",  preco = 115, desc = "Feared by the undead." },

    -- TIER 5: OBSIDIAN, TITANIUM & RELICS (+4 / +5 Damage)
    cimitarra_obsidiana  = { nome = "Obsidian Scimitar",   bonus = 4, material = "obsidiana", subtipo = "espada",  preco = 160, desc = "Razor-sharp volcanic glass." },
    maca_estelar_titanio = { nome = "Titanium Mace",       bonus = 4, material = "titanio",   subtipo = "maca",    preco = 175, desc = "Ultralight metal alloy." },
    lanca_obsidiana      = { nome = "Obsidian Spear",      bonus = 4, material = "obsidiana", subtipo = "lanca",   preco = 180, desc = "Pierces thick plates." },
    montante_titanio     = { nome = "Titanium Greatsword", bonus = 4, material = "titanio",   subtipo = "espada",  preco = 185, desc = "Colossal high-tech sword." },
    tridente_profundezas = { nome = "Abyssal Trident",     bonus = 4, material = "titanio",   subtipo = "lanca",   preco = 185, desc = "Forged in the abyssal trenches." },
    machado_titanio      = { nome = "Titanium Axe",        bonus = 4, material = "titanio",   subtipo = "machado", preco = 190, desc = "Vibrating blade." },
    cetro_arcano_cristal = { nome = "Frost Scepter",       bonus = 4, material = "cristal",   subtipo = "cajado",  preco = 195, desc = "Pulses with arcane cold." },
    glaive_adamante      = { nome = "Adamantine Glaive",   bonus = 4, material = "adamante",  subtipo = "espada",  preco = 200, desc = "Indestructible edge." },

    -- BOSS TROPHIES (+4 to +5 Damage)
    lanca_infernal    = { nome = "Wyvern Spear",          bonus = 4, material = "fogo",     subtipo = "lanca",   preco = 240, raridade = "epica", desc = "Still burns with embers of the forge." },
    martelo_gelo      = { nome = "Glacial Giant Hammer",  bonus = 5, material = "gelo",     subtipo = "martelo", preco = 300, raridade = "epica", desc = "Absolute cold with every strike." },
    luvas_boxe_benzac = { nome = "Dr. Benzac's Gloves",   bonus = 5, material = "titanio",  subtipo = "maca",    preco = 380, raridade = "epica", desc = "Scientific knockout guaranteed." },

    -- TIER 6: LEGENDARY BOSANO WEAPONS (+6 Damage)
    espada_bosana  = { nome = "Bosano Blade",   bonus = 6, material = "eter_bosano", subtipo = "espada",  raridade = "bosana", preco = 1600, desc = "Legendary relic of the Forge." },
    machado_bosano = { nome = "Bosano Axe",     bonus = 6, material = "eter_bosano", subtipo = "machado", raridade = "bosana", preco = 1600, desc = "Splits mountains in half." },
    lanca_bosana   = { nome = "Bosano Spear",   bonus = 6, material = "eter_bosano", subtipo = "lanca",   raridade = "bosana", preco = 1600, desc = "Pierces any armor." },
    martelo_bosano = { nome = "Bosano Hammer",  bonus = 6, material = "eter_bosano", subtipo = "martelo", raridade = "bosana", preco = 1600, desc = "Echoes like thunder." },
    cajado_bosano  = { nome = "Bosano Staff",   bonus = 6, material = "eter_bosano", subtipo = "cajado",  raridade = "bosana", preco = 1600, desc = "Pinnacle of arcane power." },

    -- TIER 7: SECRET OMANDINE WEAPONS (+8 Damage)
    espada_omandine  = { nome = "Omandine Blade",   bonus = 8, material = "eter_maldito", subtipo = "espada",  raridade = "bosana", preco = 5600, desc = "Omandine Relic." },
    machado_omandine = { nome = "Omandine Axe",     bonus = 8, material = "eter_maldito", subtipo = "machado", raridade = "bosana", preco = 5600, desc = "Omandine Ezergonal." },
    lanca_omandine   = { nome = "Omandine Spear",   bonus = 8, material = "eter_maldito", subtipo = "lanca",   raridade = "bosana", preco = 5600, desc = "Omandine Piercer." },
    martelo_omandine = { nome = "Omandine Hammer",  bonus = 8, material = "eter_maldito", subtipo = "martelo", raridade = "bosana", preco = 5600, desc = "Omandine Skullcrusher." },
    cajado_omandine  = { nome = "Omandine Staff",   bonus = 8, material = "eter_maldito", subtipo = "cajado",  raridade = "bosana", preco = 5600, desc = "Omandine vital energy." },

    -- TIER 8: BRUTAL WEAPON (+12 Damage)
    brutalismo  = { nome = "TOtal Brutality",   bonus = 12, material = "brutalidade", subtipo = "espada",  raridade = "bosana", preco = 550950, desc = "Brutal Relic." },
}
