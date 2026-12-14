-- =========================================================================
-- DADOS/DIALOGOS.LUA — Árvores de Diálogo de NPCs (Fácil de editar!)
-- Estrutura de cada diálogo:
--   id_do_dialogo = {
--       inicio = {
--           fala = "Texto do NPC...",
--           opcoes = {
--               { texto = "Resposta do jogador", acao = "nome_acao", prox = "outro_no" },
--           }
--       }
--   }
-- Ações prontas suportadas por dialogos.lua:
--   "aceitar_missao_benzac" -> marca missão aceita e agradece
--   "curar_fonte"           -> restaura 100% HP, Mana e Feats
--   "bencao_forja"          -> cura total + 1 Poção de Cura Leve (uma vez por NPC)
--   "abrir_loja"            -> abre a loja do NPC
-- =========================================================================
return {
    velhinho_peasantbulil = {
        inicio = {
            fala = "Benzac Omandine dominou as ruínas de Peasantbulil!!! Estamos perdidos! Perdidos!!!! Você pode impedi-lo??",
            opcoes = {
                { texto = "É claro!", acao = "aceitar_missao_benzac", prox = "agradecimento" },
            }
        },
        agradecimento = {
            fala = "Que os antigos abençoem sua coragem! Equipe-se nas três lojas da vila, beba da fonte se precisar e siga pela estrada a sudeste para entrar nas ruínas!",
            opcoes = {
                { texto = "Partirei agora mesmo!", prox = nil },
            }
        },
        ja_aceito = {
            fala = "O caminho para as ruínas de Peasantbulil está aberto a sudeste da fonte! Derrote Benzac Omandine e salve nossa vila!",
            opcoes = {
                { texto = "É claro!", prox = nil },
            }
        },
    },

    fonte_vila = {
        inicio = {
            fala = "As águas cristalinas da fonte de Peasantbulil brilham suavemente. Um gole restaura todas as suas forças.",
            opcoes = {
                { texto = "Beber da fonte (Restaurar HP, Mana e Feats)", acao = "curar_fonte", prox = "bebeu" },
                { texto = "Afastar-se", prox = nil },
            }
        },
        bebeu = {
            fala = "Suas feridas se fecham e sua energia volta ao máximo!",
            opcoes = {
                { texto = "Continuar", prox = nil },
            }
        },
    },

    velho_forja = {
        inicio = {
            fala = "Saudações, viajante! O bolor e os monstros se aprofundam nos andares inferiores.",
            opcoes = {
                { texto = "Pode me abençoar?", acao = "bencao_forja", prox = "depois" },
                { texto = "Até mais", prox = nil },
            }
        },
        depois = {
            fala = "A escada para o próximo andar fica a sudeste. Mantenha seu aço afiado!",
            opcoes = {
                { texto = "Obrigado!", prox = nil },
            }
        },
    },
    batedor_ruinas = {
        inicio = {
            fala = "As ruínas estão infestadas de slimes, goblins e saqueadores. Arraste itens da mochila para o chão ou venda por 1/3 nas lojas!",
            opcoes = {
                { texto = "Bom saber!", prox = nil },
            }
        },
    },
    sobrevivente_esgoto = {
        inicio = {
            fala = "Cuidado com o bolor e a banha aqui embaixo. Os chefes têm bons drops e ouro!",
            opcoes = {
                { texto = "Receber bênção da estrada", acao = "bencao_forja", prox = nil },
                { texto = "Seguir adiante", prox = nil },
            }
        },
    },
}
