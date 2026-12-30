-- =========================================================================
-- DATA/DIALOGOS.LUA — NPC Dialogue Trees (Easy to edit!)
-- Structure of each dialogue:
--   dialogue_id = {
--       inicio = {
--           fala = "NPC text...",
--           opcoes = {
--               { texto = "Player reply", acao = "action_name", prox = "next_node" },
--           }
--       }
--   }
-- Built-in actions supported by dialogos.lua:
--   "aceitar_missao_benzac" -> marks quest accepted and gives thanks
--   "curar_fonte"           -> restores 100% HP, Mana, and Feats
--   "bencao_forja"          -> full heal + 1 Light Healing Potion (once per NPC)
--   "abrir_loja"            -> opens the NPC's shop
-- =========================================================================
return {
    velhinho_peasantbulil = {
        inicio = {
            fala = "Benzac Omandine has taken over the ruins of Peasantbulil!!! We are doomed! Doomed!!!! Can you stop him??",
            opcoes = {
                { texto = "Of course!", acao = "aceitar_missao_benzac", prox = "agradecimento" },
            }
        },
        agradecimento = {
            fala = "May the ancients bless your courage! Gear up at the village's three shops, drink from the fountain if you need to, and head down the southeast road to enter the ruins!",
            opcoes = {
                { texto = "I'll head out right away!", prox = nil },
            }
        },
        ja_aceito = {
            fala = "The path to the ruins of Peasantbulil is open southeast of the fountain! Defeat Benzac Omandine and save our village!",
            opcoes = {
                { texto = "Of course!", prox = nil },
            }
        },
    },

    fonte_vila = {
        inicio = {
            fala = "The crystal-clear waters of the Peasantbulil fountain glow softly. A sip restores all your strength.",
            opcoes = {
                { texto = "Drink from the fountain (Restore HP, Mana, and Feats)", acao = "curar_fonte", prox = "bebeu" },
                { texto = "Step away", prox = nil },
            }
        },
        bebeu = {
            fala = "Your wounds close and your energy returns to full!",
            opcoes = {
                { texto = "Continue", prox = nil },
            }
        },
    },

    velho_forja = {
        inicio = {
            fala = "Greetings, traveler! The mold and monsters grow thicker on the lower floors.",
            opcoes = {
                { texto = "Can you bless me?", acao = "bencao_forja", prox = "later." },
                { texto = "See you around", prox = nil },
            }
        },
        depois = {
            fala = "The stairs to the next floor are to the southeast. Keep your steel sharp!",
            opcoes = {
                { texto = "Thank you!", prox = nil },
            }
        },
    },
    batedor_ruinas = {
        inicio = {
            fala = "The ruins are crawling with slimes, goblins, and raiders. Drag items from your pack onto the floor or sell them for 1/3 price at shops!",
            opcoes = {
                { texto = "Good to know!", prox = nil },
            }
        },
    },
    sobrevivente_esgoto = {
        inicio = {
            fala = "Watch out for the mold and grease down here. The bosses drop great loot and gold! But the merchants... the merchants are scum! They double the prices!!!",
            opcoes = {
                { texto = "Receive the road's blessing", acao = "bencao_forja", prox = nil },
                { texto = "Press onward", prox = nil },
            }
        },
    },
    sabio_do_esgoto = {
        inicio = {
            fala = "There's a great weapon out there. It belonged to a mighty hero, knight of the castle. His name was Johnny Delgado. I think you might look for it.",
            opcoes = {
                { texto = "What's this fearsome weapon?", prox = "It's a spear. It's stronger than the Omandine weapons, the Bosana weapons, all the weapons!",
                    texto = "Do you now its whereabouts?", prox = "Higher in the castle, close to the terrible Benzac Omandine. Look for the chests!!", prox = nil},
                { texto = "Go away", prox = nil },
            }
        },
    },
}
