-- =========================================================================
-- DATA/DIALOGOS.LUA — NPC Dialogue Trees (Easy to edit!)
-- Structure of each dialogue:
--   dialogue_id = {
--       flagPresente = "optional_hero_flag", -- auto-opens `ja_entregou` once claimed
--       inicio = {
--           fala = "NPC text...",
--           opcoes = {
--               {
--                   texto = "Player reply",
--                   acao = "optional_action_name",
--                   presente = { -- declarative gift (checks backpack space first!)
--                       flag = "presente_id",
--                       ouro = 25,
--                       itens = { { id = "pocao_cura_moderada", qtd = 1 } },
--                   },
--                   prox = "next_node",
--                   proxCheio = "mochila_cheia", -- fallback if backpack is full
--               },
--           }
--       }
--   }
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
                { texto = "Can you bless me?", acao = "bencao_forja", prox = "depois" },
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

    catador_de_sucata = {
        inicio = {
            fala = "Shhh! Keep your boots quiet, pal. Harpies shriek loud enough to shatter teeth, and those Armored Beetles shrug off dull blades!",
            opcoes = {
                { texto = "Any scrap worth taking?", prox = "sucata" },
                { texto = "I'll stay sharp.", prox = nil },
            }
        },
        sucata = {
            fala = "Check every locked chest you see — even rusty junk sells to dungeon merchants for coin, though those vultures charge double!",
            opcoes = {
                { texto = "Thanks for the warning.", prox = nil },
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
            fala = "There's a great weapon out there. It belonged to a mighty hero, knight of the castle. His name was Johnny Delgado. I think you should look for it.",
            opcoes = {
                { texto = "What is this fearsome weapon?", prox = "arma" },
                { texto = "Go away", prox = nil },
            }
        },
        arma = {
            fala = "It's a spear! Stronger than the Omandine weapons, stronger than the Bosana weapons, stronger than ALL weapons!",
            opcoes = {
                { texto = "Do you know its whereabouts?", prox = "onde" },
                { texto = "Interesting. Farewell.", prox = nil },
            }
        },
        onde = {
            fala = "Deep in the castle, close to the terrible Benzac Omandine. Open every chest you can find!!",
            opcoes = {
                { texto = "I will find it!", prox = nil },
            }
        },
    },

    -- =====================================================================
    -- +12 DUNGEON NPCS (MADNESS, MONSTER TIPS & 8 ITEM/GOLD GIFTS!)
    -- =====================================================================

    -- 1. ACT I (Floor 2) — MONSTER TIPS + GIFT #1 (Moderate Healing + 25 Gold)
    npc_cartografo = {
        flagPresente = "presente_npc_cartografo",
        inicio = {
            fala = "Thank goodness, another living soul! My compass broke near the Moss Spiders — their Venomous Web poisons you, and the Slime King on Floor 3 spits Acid Split almost every turn!",
            opcoes = {
                { texto = "Any spare supplies for the road?", prox = "entrega" },
                { texto = "How do I beat the Slime King?", prox = "dica" },
                { texto = "Good luck with your map.", prox = nil },
            }
        },
        dica = {
            fala = "Keep your HP above 15 before going down to Floor 3. Acid Split inflicts poison, so burst the Slime King down fast with Feats!",
            opcoes = {
                { texto = "Do you have anything to spare?", prox = "entrega" },
                { texto = "Got it, thanks!", prox = nil },
            }
        },
        entrega = {
            fala = "Take my emergency Moderate Healing potion and 25 gold I salvaged from a goblin pouch. I'm staying right here until my knees stop shaking!",
            opcoes = {
                {
                    texto = "Take Moderate Healing + 25 Gold",
                    presente = {
                        flag = "presente_npc_cartografo",
                        ouro = 25,
                        itens = { { id = "pocao_cura_moderada", qtd = 1 } },
                    },
                    prox = "obrigado",
                    proxCheio = "mochila_cheia",
                },
            }
        },
        obrigado = {
            fala = "Put it to better use than I could! Watch your step around those Moss Spiders.",
            opcoes = { { texto = "Stay safe, Pip.", prox = nil } }
        },
        mochila_cheia = {
            fala = "Whoa, your backpack is stuffed full! Drop or use something to free 1 slot, then talk to me again.",
            opcoes = { { texto = "I'll clear some space.", prox = nil } }
        },
        ja_entregou = {
            fala = "Still mapping Floor 2! Remember: Moss Spiders and the Slime King on Floor 3 inflict poison. Stay healthy!",
            opcoes = { { texto = "Will do!", prox = nil } }
        },
    },

    -- 2. ACT I (Floor 5) — MONSTER TIPS + GIFT #2 (Whetstone + 2x Light Healing)
    npc_cavaleiro_ferido = {
        flagPresente = "presente_npc_cavaleiro_ferido",
        inicio = {
            fala = "Ugh... don't mind the blood. A Horned Imp blasted me with Sebaceous Fireballs, and Goblin Chief Mamadillies is waiting right below on Floor 6!",
            opcoes = {
                { texto = "Are you going to make it?", prox = "oferta" },
                { texto = "Tell me about Chief Mamadillies.", prox = "dica" },
                { texto = "Rest well, knight.", prox = nil },
            }
        },
        dica = {
            fala = "Mamadillies hits brutally hard in melee and won't let you flee. Sharpen your weapon before engaging him, and wipe out his Ruins Bandit escorts!",
            opcoes = {
                { texto = "Can I help you?", prox = "oferta" },
                { texto = "I'll avenge you!", prox = nil },
            }
        },
        oferta = {
            fala = "My leg's done for today, hero, so you finish the job. Take my Whetstone and two Light Healing potions — sharpen your steel before Floor 6!",
            opcoes = {
                {
                    texto = "Accept Whetstone + 2x Light Healing",
                    presente = {
                        flag = "presente_npc_cavaleiro_ferido",
                        itens = {
                            { id = "pedra_amolar", qtd = 1 },
                            { id = "pocao_cura_leve", qtd = 2 },
                        },
                    },
                    prox = "obrigado",
                    proxCheio = "mochila_cheia",
                },
            }
        },
        obrigado = {
            fala = "Strike true! Give Mamadillies one from Sir Gareth!",
            opcoes = { { texto = "Count on it!", prox = nil } }
        },
        mochila_cheia = {
            fala = "Your pack is full! Free up 2 slots and speak with me again so I can hand these over.",
            opcoes = { { texto = "I'll make room.", prox = nil } }
        },
        ja_entregou = {
            fala = "Use that Whetstone right before Goblin Chief Mamadillies on Floor 6 — +2 Podanza for 4 turns makes a huge difference!",
            opcoes = { { texto = "Thanks, Sir Gareth!", prox = nil } }
        },
    },

    -- 3. ACT II (Floor 9) — SHADY LOCAL MONSTER TIPS (No item)
    npc_contrabandista = {
        inicio = {
            fala = "Heh, another hero wading through raw sewage? Hold your nose — the Mold Lord rules THIS very floor, and he loves poisoning and stalling fights!",
            opcoes = {
                { texto = "How does the Mold Lord fight?", prox = "chefe" },
                { texto = "What about the other sewer beasts?", prox = "monstros" },
                { texto = "Out of my way.", prox = nil },
            }
        },
        chefe = {
            fala = "He blasts toxic Spore Cloud almost every round AND heals 22 HP with Fungal Regeneration! Don't play defensive — pop a Podanza buff or Fury and burn him down fast!",
            opcoes = {
                { texto = "And the smaller sewer monsters?", prox = "monstros" },
                { texto = "Solid advice. Thanks.", prox = nil },
            }
        },
        monstros = {
            fala = "Giant Leeches heal themselves with Dark Drain, and Venomous Toads spit Toxic Sludge. Oh — and the Emperor of Moldy Grease on Floor 12 has thick armor, so upgrade to Iron soon!",
            opcoes = { { texto = "Noted. Stay dry, Vex.", prox = nil } }
        },
    },

    -- 4. ACT II (Floor 10) — MAD ALCHEMIST + GIFT #3 (2x Pure Antidote + Life Potion)
    npc_alquimista_louco = {
        flagPresente = "presente_npc_alquimista_louco",
        inicio = {
            fala = "HEHEHE! Don't step on Bartholomew! That Venomous Toad is my lab assistant! He taught me how to cure Toxic Sludge and Fetid Spores with pure liquid sunshine!",
            opcoes = {
                { texto = "You're completely out of your mind...", prox = "loucura" },
                { texto = "Wait — did you brew real antidotes?", prox = "presente" },
                { texto = "Back away slowly.", prox = nil },
            }
        },
        loucura = {
            fala = "Mad?! MAD?! The Putrid Zombies clap when my cauldron explodes! Though the Sludge Crocodiles ate my left shoe... rude reptiles, very high biting power!",
            opcoes = {
                { texto = "Can I have some of your potions?", prox = "presente" },
                { texto = "Right... goodbye.", prox = nil },
            }
        },
        presente = {
            fala = "Ooh, a volunteer taste-tester!! Take TWO Pure Antidotes (cures poison & grants 3-turn immunity!) and a Life Potion! Side effects include NOT DYING! HEHEHE!",
            opcoes = {
                {
                    texto = "Take 2x Pure Antidote + Life Potion",
                    presente = {
                        flag = "presente_npc_alquimista_louco",
                        itens = {
                            { id = "antidoto_puro", qtd = 2 },
                            { id = "pocao_vida", qtd = 1 },
                        },
                    },
                    prox = "obrigado",
                    proxCheio = "mochila_cheia",
                },
            }
        },
        obrigado = {
            fala = "YEEES! Drink a Pure Antidote whenever spores or slime poison you — or BEFORE fighting a toxic beast! Tell Bartholomew I said croak!",
            opcoes = { { texto = "Thanks... I think.", prox = nil } }
        },
        mochila_cheia = {
            fala = "No room! NO ROOM! Your pockets are bursting like an overboiled toad! Free 2 slots and come back!",
            opcoes = { { texto = "Alright, alright!", prox = nil } }
        },
        ja_entregou = {
            fala = "HEHEHE! Bartholomew says the Emperor of Moldy Grease on Floor 12 smells like three-month-old bacon! Bring big potions!",
            opcoes = { { texto = "Stay off the fumes, Barnaby.", prox = nil } }
        },
    },

    -- 5. ACT III (Floor 13) — DELIRIOUS MINER + MONSTER TIPS (No item)
    npc_minerador = {
        inicio = {
            fala = "*cough* The rocks are singing, friend! Have you heard the Stone Golems hum? Boom, clack, crunch — they hit like falling boulders and barely feel a scratch!",
            opcoes = {
                { texto = "Have you been breathing sulfur fumes?", prox = "loucura" },
                { texto = "What else lurks in the Lava Forge?", prox = "dica" },
                { texto = "I need to keep moving.", prox = nil },
            }
        },
        loucura = {
            fala = "Sulfur? Nonsense! That's just spicy air! My pickaxe told me the Fire Salamanders aren't bad guys — they just sneeze Ember Breath when they get nervous!",
            opcoes = {
                { texto = "Any serious warning about this Act?", prox = "dica" },
                { texto = "Take care of yourself, Digby.", prox = nil },
            }
        },
        dica = {
            fala = "Listen close, though: deeper down on Floors 17 and 18 live Ash Devils. They cast Ash Rain almost EVERY SINGLE TURN (95% of the time)! Stack defense and healing before going down!",
            opcoes = { { texto = "That's actually super helpful!", prox = nil } }
        },
    },

    -- 6. ACT III (Floor 15) — FORGE VETERAN + GIFT #4 (Stoneskin Tonic + Regenerator)
    npc_ferreiro_anao = {
        flagPresente = "presente_npc_ferreiro_anao",
        inicio = {
            fala = "By my singed beard, someone actually made it to the Chimera Furnace! The Magma Chimera prowling this floor blasts Flame Breath nonstop, and the Fire Wyvern on Floor 18 is even worse!",
            opcoes = {
                { texto = "How do I survive the fire bosses?", prox = "dica" },
                { texto = "Got any forge gear to spare?", prox = "oferta" },
                { texto = "I'll handle the heat.", prox = nil },
            }
        },
        dica = {
            fala = "Defense absorption and regeneration! Flame Breath and Ember Storm chew right through light armor. Pop an absorption tonic on turn one and watch their flames bounce off!",
            opcoes = {
                { texto = "Do you have any tonics left?", prox = "oferta" },
                { texto = "Thanks for the strategy!", prox = nil },
            }
        },
        oferta = {
            fala = "A proper warrior deserves proper steel — or at least stone skin! Take my Stoneskin Tonic and a vial of Regenerator oil. Slay that Chimera for me!",
            opcoes = {
                {
                    texto = "Take Stoneskin Tonic + Regenerator",
                    presente = {
                        flag = "presente_npc_ferreiro_anao",
                        itens = {
                            { id = "pele_pedra", qtd = 1 },
                            { id = "oleo_regeneracao", qtd = 1 },
                        },
                    },
                    prox = "obrigado",
                    proxCheio = "mochila_cheia",
                },
            }
        },
        obrigado = {
            fala = "Hah! Now you're forge-ready! Watch out for Arcane Armor suits on the next floors too — tough shells, heavy swings.",
            opcoes = { { texto = "Thank you, Brokk!", prox = nil } }
        },
        mochila_cheia = {
            fala = "Your pack's heavier than an anvil! Clear 2 slots and talk to me again.",
            opcoes = { { texto = "Be right back.", prox = nil } }
        },
        ja_entregou = {
            fala = "Keep that Stoneskin Tonic handy for the Magma Chimera here or the Fire Wyvern on Floor 18. Hammer 'em flat!",
            opcoes = { { texto = "Will do!", prox = nil } }
        },
    },

    -- 7. ACT IV (Floor 19) — FROST HERMIT TIPS + GIFT #5 (Bosana Potion + Prowess Tonic)
    npc_eremita_gelo = {
        flagPresente = "presente_npc_eremita_gelo",
        inicio = {
            fala = "Welcome to the Frozen Crypt, warm-blooded one. Here the dead do not sleep: Frost Wraiths chill your marrow with Freezing Touch, and Lesser Vampires drink your blood to heal!",
            opcoes = {
                { texto = "What should I fear most down here?", prox = "dica" },
                { texto = "How have you survived in this ice?", prox = "oferta" },
                { texto = "I must move on.", prox = nil },
            }
        },
        dica = {
            fala = "Frost Banshees scream Glacial Wail, and the Glacial Manticore on Floor 21 pelts Ice Spikes. Buy Silver gear from Freya on Floor 23 before challenging the Frost Giant on Floor 24!",
            opcoes = {
                { texto = "Can you spare any supplies?", prox = "oferta" },
                { texto = "I'll remember that.", prox = nil },
            }
        },
        oferta = {
            fala = "I need little in my solitude, and you carry the hope of Peasantbulil. Take this Bosana Potion (+50 HP) and a Prowess Tonic to fuel your Feats.",
            opcoes = {
                {
                    texto = "Take Bosana Potion + Prowess Tonic",
                    presente = {
                        flag = "presente_npc_eremita_gelo",
                        itens = {
                            { id = "pocao_bosana", qtd = 1 },
                            { id = "tonico_proeza", qtd = 1 },
                        },
                    },
                    prox = "obrigado",
                    proxCheio = "mochila_cheia",
                },
            }
        },
        obrigado = {
            fala = "May the spark keep your blood warm through the catacombs.",
            opcoes = { { texto = "Thank you, Orin.", prox = nil } }
        },
        mochila_cheia = {
            fala = "Your pack is full, traveler. Free 2 slots and speak with me again.",
            opcoes = { { texto = "I'll make room.", prox = nil } }
        },
        ja_entregou = {
            fala = "Beware Lesser Vampires' Crimson Bite and Death Knights on the deeper ice floors. Keep your Bosana Potion ready!",
            opcoes = { { texto = "Farewell, Hermit.", prox = nil } }
        },
    },

    -- 8. ACT IV (Floor 22) — ECCENTRIC GHOST LIBRARIAN + BOSS LOOT TIP (No item)
    npc_espirito_sabio = {
        inicio = {
            fala = "AHEM! Quiet in the mausoleum, please! You are four hundred and twelve years overdue on 'Basics of Crypt Etiquette'! ...Wait. Am I transparent again?",
            opcoes = {
                { texto = "Sir, you're a ghost.", prox = "loucura" },
                { texto = "What do your books say about the crypt monsters?", prox = "dica" },
                { texto = "Sorry, I'll whisper!", prox = nil },
            }
        },
        loucura = {
            fala = "Preposterous! A minor case of frostbite, nothing more! Now stop rattling like a Skeleton Soldier — those boneheads never return their scrolls either!",
            opcoes = {
                { texto = "Tell me about the Frost Giant on Floor 24.", prox = "dica" },
                { texto = "Carry on, Archivist.", prox = nil },
            }
        },
        dica = {
            fala = "Ah, Volume IV! Death Knights hit like runaway carts, and the Frost Giant on Floor 24 is a titan — BUT defeating him guarantees his Glacial Giant Hammer (+5)! Worth every bruise!",
            opcoes = { { texto = "Guaranteed hammer drop? Nice!", prox = nil } }
        },
    },

    -- 9. ACT V (Floor 25) — PANICKED TECH + MONSTER TIPS + GIFT #6 (Greater Healing + Master Prowess)
    npc_engenheiro = {
        flagPresente = "presente_npc_engenheiro",
        inicio = {
            fala = "Whoa, don't shoot! I'm just maintenance! Dr. Benzac's security grid went berserk — Laser Sentinels, Plasma Turrets, and worst of all, Medic Drones!",
            opcoes = {
                { texto = "Why are Medic Drones dangerous?", prox = "dica" },
                { texto = "Got any emergency kits in that locker?", prox = "oferta" },
                { texto = "Stay hidden, Otto.", prox = nil },
            }
        },
        dica = {
            fala = "Medic Drones spam Repair Nanobots (70% chance!) to heal their squad, while High-Tech Drones spray toxic Chemical Discharge! Burst the healers down first with Feats!",
            opcoes = {
                { texto = "Do you have a spare medkit?", prox = "oferta" },
                { texto = "I'll scrap them first!", prox = nil },
            }
        },
        oferta = {
            fala = "Here, take the floor's emergency locker stash: a Greater Healing vial (+150 HP) and a Master Prowess tonic (+4 Feats). Pull the plug on Benzac for us!",
            opcoes = {
                {
                    texto = "Take Greater Healing + Master Prowess",
                    presente = {
                        flag = "presente_npc_engenheiro",
                        itens = {
                            { id = "pocao_cura_maior", qtd = 1 },
                            { id = "tonico_proeza_maior", qtd = 1 },
                        },
                    },
                    prox = "obrigado",
                    proxCheio = "mochila_cheia",
                },
            }
        },
        obrigado = {
            fala = "Watch out for the Mecha-Behemoth on Floor 27 — its Electrical Overload hits for 30 damage! Good luck!",
            opcoes = { { texto = "Thanks, Otto!", prox = nil } }
        },
        mochila_cheia = {
            fala = "Your inventory's maxed out! Free up 2 slots and talk to me again to grab the locker kit.",
            opcoes = { { texto = "One moment.", prox = nil } }
        },
        ja_entregou = {
            fala = "Remember: High-Tech Drones spray Chemical Discharge, Medic Drones heal allies, and the Mecha-Behemoth on Floor 27 packs a 30-damage Electrical Overload!",
            opcoes = { { texto = "Got it!", prox = nil } }
        },
    },

    -- 10. ACT V (Floor 28) — PARANOID HACKER + BENZAC INTEL + GIFT #7 (Fury + Aether Ring)
    npc_hacker = {
        flagPresente = "presente_npc_hacker",
        inicio = {
            fala = "Shh! The floor tiles have microphones! I decrypted Benzac's lab logs — he's putting micro-slimes in the coolant AND rigging Floor 30 as a boxing ring!",
            opcoes = {
                { texto = "A boxing ring?! Tell me about Dr. Benzac!", prox = "dica" },
                { texto = "You sound a little paranoid...", prox = "loucura" },
                { texto = "Gotta run.", prox = nil },
            }
        },
        loucura = {
            fala = "Paranoid? The Plasma Turret in the hallway blinked in Morse code and insulted my hair! ...Anyway, I cracked his vault and stole a combat stimulant and a ring.",
            opcoes = {
                { texto = "Tell me Benzac's weakness first!", prox = "dica" },
                { texto = "I'll take that stolen gear!", prox = "oferta" },
            }
        },
        dica = {
            fala = "Dr. Benzac Omandine on Floor 30 uses Biochemical Cocktail to heal 45 HP (85% chance!) AND throws Cross-Punch Combos for 34 damage! You NEED Fury or heavy burst to out-damage his heal!",
            opcoes = {
                { texto = "Can I borrow that stolen stimulant?", prox = "oferta" },
                { texto = "Killer intel, Nyx!", prox = nil },
            }
        },
        oferta = {
            fala = "Take it before the cameras notice! One Fury vial (+1d6 attack dice) and an Aether Ring (+6 Max Mana). Go knock Benzac's gloves off!",
            opcoes = {
                {
                    texto = "Take Fury + Aether Ring",
                    presente = {
                        flag = "presente_npc_hacker",
                        itens = {
                            { id = "pocao_furia", qtd = 1 },
                            { id = "anel_eter", qtd = 1 },
                        },
                    },
                    prox = "obrigado",
                    proxCheio = "mochila_cheia",
                },
            }
        },
        obrigado = {
            fala = "Upload complete! Now vanish before the Chemical Mutants smell our Wi-Fi!",
            opcoes = { { texto = "See ya, Nyx-09!", prox = nil } }
        },
        mochila_cheia = {
            fala = "Buffer overflow! Your backpack needs 2 free slots before I can transfer the loot!",
            opcoes = { { texto = "Clearing buffer!", prox = nil } }
        },
        ja_entregou = {
            fala = "Don't forget: Dr. Benzac on Floor 30 heals 45 HP with Biochemical Cocktail. Stack Fury + high Podanza and smash him!",
            opcoes = { { texto = "On my way!", prox = nil } }
        },
    },

    -- 11. ACT VI (Floor 31) — COMPLETELY MAD VOID PRISONER (Pure madness + dark warning)
    npc_prisioneiro = {
        inicio = {
            fala = "Hahaha! Look, look, a visitor with skin still attached! My chains say Tuesday, the purple walls say Thursday, and the Eye of the Void keeps staring into my breakfast!",
            opcoes = {
                { texto = "Who chained you down here?", prox = "loucura" },
                { texto = "What monsters roam the Abyss Core?", prox = "dica" },
                { texto = "Leave him be.", prox = nil },
            }
        },
        loucura = {
            fala = "Nobody! Everybody! Maybe I locked myself in so the Soul Devourers couldn't borrow my knees! Hahaha! Wait... did you see my other elbow walk past?",
            opcoes = {
                { texto = "Any clue what lies deeper?", prox = "dica" },
                { texto = "Poor soul... farewell.", prox = nil },
            }
        },
        dica = {
            fala = "The Eyes shoot Entropic Rays, the Heralds rip Chaotic Rifts, and the Shadow Titans don't even bleed! Buy Adamantine or Bosano gear — or you'll join me counting purple bricks! HAHAHA!",
            opcoes = { { texto = "I'll survive this Abyss.", prox = nil } }
        },
    },

    -- 12. ACT VI (Floor 33) — VOID ORACLE + FINAL PROPHECY + GIFT #8 (Bosano Blessing + DaliBosil Potion)
    npc_oraculo_vazio = {
        flagPresente = "presente_npc_oraculo_vazio",
        inicio = {
            fala = "The threads of the Bosano System converge upon you, mortal. On this very floor coils the Chaos Hydra — and beyond Floor 35 awaits Primordial Benzac himself!",
            opcoes = {
                { texto = "Reveal the prophecy of Primordial Benzac.", prox = "profecia" },
                { texto = "Have you a blessing for the final climb?", prox = "oferta" },
                { texto = "I walk my own fate.", prox = nil },
            }
        },
        profecia = {
            fala = "The Chaos Hydra unleashes Triple Abyssal Breath (38 dmg). Worse still, Primordial Benzac on Floor 36 wields Organic Nuclear Fusion (65 dmg!) AND Total Cellular Regeneration (+65 HP). Only overwhelming power breaks him!",
            opcoes = {
                { texto = "Grant me your aid, Oracle.", prox = "oferta" },
                { texto = "I will be ready.", prox = nil },
            }
        },
        oferta = {
            fala = "Take these relics woven from the last spark of light: a Bosano Blessing (+3 Podanza, Armanza & Hazanza for 3 turns!) and a DaliBosil Potion (100% HP). Save them for the Primordial Throne!",
            opcoes = {
                {
                    texto = "Receive Bosano Blessing + DaliBosil Potion",
                    presente = {
                        flag = "presente_npc_oraculo_vazio",
                        itens = {
                            { id = "bencao_bosana", qtd = 1 },
                            { id = "pocao_dalibosilbosana", qtd = 1 },
                        },
                    },
                    prox = "obrigado",
                    proxCheio = "mochila_cheia",
                },
            }
        },
        obrigado = {
            fala = "Go forth, champion of Peasantbulil. Also seek the Bosano Hermit on Floor 35 before entering Floor 36!",
            opcoes = { { texto = "Thank you, Oracle Nyxara.", prox = nil } }
        },
        mochila_cheia = {
            fala = "Your pack cannot hold my gifts yet. Free 2 slots and return to me.",
            opcoes = { { texto = "I shall return.", prox = nil } }
        },
        ja_entregou = {
            fala = "Save the Bosano Blessing and DaliBosil Potion for Primordial Benzac on Floor 36 — and visit the Bosano Hermit on Floor 35!",
            opcoes = { { texto = "Peasantbulil will be free!", prox = nil } }
        },
    },
}
