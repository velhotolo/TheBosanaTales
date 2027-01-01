return {
    guerreiro = {
        id = "guerreiro",
        nome = "Warrior",
        desc = "Starts with Fighter advantage (+1d6 physical) and Podanza 2. Uses all weapons and armor.",
        resumoBonus = "Free: Fighter (+1d6 physical)",
        resumoGear = "Gear: All weapons | All armor",
        podeMagia = false,
        vantagensIniciais = { lutador = true },
        periciasIniciais = {},
        armaInicial = "machado_ferro",
        armaduraInicial = "armadura_escamas_bronze",
        armasPermitidas = {
            espada = true, machado = true, martelo = true, lanca = true, maca = true, adaga = true,
        },
        armadurasPermitidas = { leve = true, media = true, pesada = true },
    },

    especialista = {
        id = "especialista",
        nome = "Specialist",
        desc = "Starts with lockpicking, improved critic (4,4 Lv10 / 3,3 Lv20) and Hanzanza 2. Uses light/medium gear and agile blades.",
        resumoBonus = "Free: Lockpicking | Improved Critic",
        resumoGear = "Gear: Daggers, Spears | Light/Med armor",
        podeMagia = false,
        vantagensIniciais = {},
        periciasIniciais = { arrombamento = true },
        armaInicial = "adaga_madeira",
        armaduraInicial = "armadura_couro_cru",
        armasPermitidas = {
            lanca = true, adaga = true,
        },
        armadurasPermitidas = { leve = true, media = true },
    },

    mago = {
        id = "mago",
        nome = "Mage",
        desc = "Starts with Magic. Limited to staves, daggers and light armor.",
        resumoBonus = "Free: Magic",
        resumoGear = "Gear: Staves, Daggers | Light armor",
        podeMagia = true,
        vantagensIniciais = { mago = true },
        periciasIniciais = {},
        armaInicial = "",
        armaduraInicial = "",
        armasPermitidas = {
            cajado = true, adaga = true,
        },
        armadurasPermitidas = { leve = true },
    },
}

