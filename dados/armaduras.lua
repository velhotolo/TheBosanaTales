-- =========================================================================
-- DADOS/ARMADURAS.LUA — Catálogo de Armaduras (Fácil de editar e expandir)
-- Campos: nome, defesa (e bonus), preco, raridade (opcional), desc
-- =========================================================================
return {
    armadura_couro_cru      = { nome = "Gibão de Couro Cru",          defesa = 1, preco = 25,  desc = "Proteção leve e barata." },
    armadura_couro_batido   = { nome = "Couro Batido com Rebites",    defesa = 1, preco = 40,  desc = "Couro fervido com rebites de bronze." },
    armadura_escamas_bronze = { nome = "Cota de Escamas de Bronze",   defesa = 2, preco = 75,  desc = "Escamas sobrepostas resistentes." },
    cota_malha_ferro        = { nome = "Cota de Malha de Ferro",      defesa = 2, preco = 110, desc = "Anéis de ferro entrelaçados." },
    peitoral_reforcado      = { nome = "Peitoral Reforçado do Esgoto",defesa = 3, preco = 150, desc = "Chapa grossa resistente a corrosão." },
    placas_aco              = { nome = "Armadura de Placas de Aço",   defesa = 3, preco = 180, desc = "Placas articuladas de cavaleiro." },
    armadura_prata          = { nome = "Peitoral de Prata Benzedor",  defesa = 3, preco = 230, desc = "Brilho sagrado contra mortos-vivos." },
    armadura_titanio        = { nome = "Couraça de Titânio",          defesa = 4, preco = 350, desc = "Blindagem de grau militar." },
    blindagem_titanio       = { nome = "Blindagem do Mecha-Behemoth", defesa = 5, preco = 450, raridade = "epica", desc = "Chassi reforçado de colosso." },
    armadura_adamante       = { nome = "Placas Abissais de Adamante", defesa = 4, preco = 420, desc = "Quase impenetrável." },
    armadura_bosana         = { nome = "Manto Sagrado Bosano",        defesa = 6, preco = 1500, raridade = "bosana", desc = "A defesa suprema do Sistema Bosano." },
}
