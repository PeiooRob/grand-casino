# Graph Report - grand-casino  (2026-12-09)

## Corpus Check
- 170 files · ~264,500 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 1751 nodes · 3991 edges · 107 communities (72 shown, 35 thin omitted)
- Extraction: 90% EXTRACTED · 10% INFERRED · 0% AMBIGUOUS · INFERRED: 389 edges (avg confidence: 0.86)
- Token cost: 202,267 input · 0 output

## Community Hubs (Navigation)
- Épreuve et Ruby Pulse client
- Génération de scènes (SG)
- Sapphire Tactics client
- Crimson Code client
- Jeux de cartes serveur
- Configs jeux Aile Prestige
- Serveur Aile Prestige et titres
- Ruby Prism et jeux de défis
- Interface compagnons
- Interface défis Neon
- Docs architecture
- Cartes multijoueur serveur
- Belote
- Ruby Prism client et Rebirth
- Simulations économiques
- Décisions et feuille de route
- Économie V2 et bugs
- Huit américain
- Accueil et vues d'ensemble
- Données Aile Prestige
- Rami
- Interface cartes multi
- Archives et registre des salons
- Interfaces cartes et arcade
- Ruby Pulse serveur
- Concept Aile Prestige
- CasinoConfig et zones
- Profils joueurs
- Épreuve du Cœur de Rubis
- Monétisation et pay-to-win
- Jeux d'arcade serveur
- Sanctuaire Rubis client
- Récompenses et rendement
- Construction du monde
- Concepts de progression sociale
- Compagnons serveur
- Interface économie
- Interface missions
- Progression et accès zones
- Boucle Rebirth et Prestige
- Jeux du Jardin
- HUD
- Zones serveur
- Interface zones
- Ascenseurs et mur compagnons
- Événements
- Export des scripts
- Neon District et arcade
- Jeux du Salon Rubis
- Registre Aile Prestige
- Figurines
- Missions
- Interface événements
- Portefeuille
- Config Épreuve Rubis
- Cosmétiques et boutique
- Interface classements
- Interface titres
- Classements DataStore
- Podiums et badges
- Interface rendement
- Historique et sauvegardes
- Journal économie
- Coffre quotidien
- XP et VIP Lounge
- Boutique module
- Lounge VIP serveur
- Salon Saphir client
- Credit Rush logique
- Prestige module
- Accès Aile client
- Première personne
- Salon Rubis client
- Analyse économie client
- Néons client
- Crown Trials
- Credit Rush (doc)
- Nuit permanente
- Thème Macao
- Dépôt GitHub
- Espaces gardés
- Badges de collection
- Échanges entre joueurs
- Missions compagnons
- Surnoms compagnons
- Défilement boutique
- Images de référence
- Modèle Templater
- Biens immobiliers

## God Nodes (most connected - your core abstractions)
1. `GRAND CASINO — Accueil` - 51 edges
2. `K.tween()` - 40 edges
3. `K.son()` - 39 edges
4. `issue()` - 39 edges
5. `K.new()` - 31 edges
6. `Décisions validées` - 28 edges
7. `Économie V2` - 26 edges
8. `num()` - 25 edges
9. `CLAUDE.md — Instructions permanentes du projet GRAND CASINO` - 25 edges
10. `Architecture — Vue d'ensemble` - 23 edges

## Surprising Connections (you probably didn't know these)
- `Méthode de travail dans Roblox Studio (MCP, task.spawn, _G)` --semantically_similar_to--> `Conseils techniques (MCP) : expiration 30 s, copies de tables, [=[ ]=]`  [INFERRED] [semantically similar]
  CLAUDE.md → Documentations/Architecture/Tests et passerelles Studio.md
- `nouvelleManche()` --calls--> `L.Titre()`  [INFERRED]
  Scripts/ServerScriptService/AilePrestigeJeux/CrimsonCode.luau → Scripts/ReplicatedStorage/AilePrestige/CrimsonCodeLogique.luau
- `ST:animBouclier()` --calls--> `K.tween()`  [INFERRED]
  Scripts/ReplicatedStorage/AilePrestige/SapphireTacticsClient/Animations.luau → Scripts/ReplicatedStorage/AilePrestige/InterfaceLuxe.luau
- `RP:majHud()` --calls--> `C.Palier()`  [INFERRED]
  Scripts/ReplicatedStorage/AilePrestige/RubyPulseClient.luau → Scripts/ReplicatedStorage/AilePrestige/RubyPulseConfig.luau
- `vue()` --calls--> `liste()`  [INFERRED]
  Scripts/ServerScriptService/Missions.luau → Scripts/ServerScriptService/AscenseursTeleport.server.luau

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Chaîne unique de modification des Crédits (Économie V2)** — documentations_architecture_architecture___vue_d_ensemble_point_entree_unique_argent, scripts_serverscriptservice_portefeuille, scripts_serverscriptservice_recompenses, scripts_replicatedstorage_economieconfig, documentations_architecture_données_des_joueurs_champ_rendement [EXTRACTED 1.00]
- **Architecture commune de l'Aile Prestige (moteur, registre, sauvegarde, client, accès)** — documentations_architecture_aile_prestige___architecture_technique_moteur_central, documentations_architecture_aile_prestige___architecture_technique_registre_des_salons, documentations_architecture_aile_prestige___architecture_technique_sauvegarde_aileprestige, documentations_architecture_aile_prestige___architecture_technique_client_commun, documentations_architecture_aile_prestige___architecture_technique_acces_physiques, documentations_architecture_aile_prestige___architecture_technique_api_module_de_jeu [EXTRACTED 1.00]
- **Tests isolés dans Studio sans toucher au profil réel** — documentations_architecture_tests_et_passerelles_studio_profils_isoles, documentations_architecture_tests_et_passerelles_studio_testaileprestige, documentations_architecture_tests_et_passerelles_studio_testaccesaile, documentations_architecture_tests_et_passerelles_studio_testsapphiretactics, documentations_architecture_données_des_joueurs_profil_reel_proprietaire [INFERRED 0.85]
- **Calcul d'un gain répétable : heure néon, tranches marginales, plafond 9 000, fenêtre glissante** — documentations_economie_économie_v2_heure_néon, documentations_economie_rendement_décroissant_tranches_marginales, documentations_economie_rendement_décroissant_plafond_de_sécurité_9000, documentations_economie_rendement_décroissant_fenêtre_glissante_d_rendement, documentations_economie_sources_de_revenus_et_récompenses_gains_répétables [EXTRACTED 1.00]
- **Reprise de Sapphire Tactics : pause, correctifs non revérifiés, Remparts** — documentations_décisions_validées_décisions_validées_d_22_pause_sapphire_tactics, documentations_bugs_bugs___index_b_01_fuite_des_ouvertures_répétées, documentations_bugs_bugs___index_b_08_équilibre_remparts, documentations_feuille_de_route_sapphire_tactics___point_de_reprise_scénario_remparts, documentations_feuille_de_route_sapphire_tactics___point_de_reprise [INFERRED 0.85]
- **Monétisation Robux cosmétique soumise à la règle pas de pay-to-win** — documentations_décisions_validées_décisions_validées_d_01_aucun_pari_pas_de_pay_to_win, documentations_economie_monétisation_robux__cosmétique__titres_payants, documentations_economie_monétisation_robux__cosmétique__compagnons_exclusifs, documentations_economie_monétisation_robux__cosmétique__statut_vip_payant, documentations_décisions_validées_décisions_validées_p_02_prix_robux_à_confirmer [INFERRED 0.85]
- **Modèle d'un salon de l'Aile Prestige : 3 mini-jeux à étoiles, sanctuaire, épreuve, titre et aura** — documentations_game_design_salon_rubis_ruby_pulse, documentations_game_design_salon_rubis_ruby_prism, documentations_game_design_salon_rubis_crimson_code, documentations_game_design_salon_rubis_cœur_de_rubis, documentations_game_design_salon_rubis_maître_rubis, documentations_game_design_salon_rubis_aura_de_rubis [EXTRACTED 1.00]
- **Jeux et épreuve du Salon Saphir (Tactics, Network, Control, Cœur de Saphir)** — documentations_game_design_sapphire_tactics_sapphire_tactics, documentations_game_design_salon_saphir_azure_network, documentations_game_design_salon_saphir_sapphire_control, documentations_game_design_salon_saphir_cœur_de_saphir [EXTRACTED 1.00]
- **Rotation des jeux du tournoi de la semaine** — documentations_game_design_missions__calendrier_et_événements_tournoi_de_la_semaine, documentations_game_design_neon_district___jeux_de_défis_reactor, documentations_game_design_neon_district___jeux_de_défis_memory_heist, documentations_game_design_neon_district___jeux_de_défis_high_voltage [EXTRACTED 1.00]
- **Journée majeure du 01/12/2026 (Saphir, accès, audit Rubis, architecture commune, Économie V2, Sapphire Tactics)** — documentations_historique_journal_de_développement_salon_saphir_decor, documentations_historique_journal_de_développement_acces_aile_prestige, documentations_historique_journal_de_développement_audit_salon_rubis, documentations_historique_journal_de_développement_architecture_commune_aile, documentations_historique_journal_de_développement_installation_economie_v2, documentations_historique_journal_de_développement_chantier_sapphire_tactics [EXTRACTED 1.00]
- **Jeux et épreuve du Salon Rubis** — documentations_historique_journal_de_développement_ruby_pulse, documentations_historique_journal_de_développement_ruby_prism, documentations_historique_journal_de_développement_crimson_code, documentations_historique_journal_de_développement_epreuve_coeur_de_rubis [INFERRED 0.85]
- **Propositions économiques préparées dans EconomieConfig, non activées** — documentations_idées_idées___économie_et_boutique_boutique_elargie, documentations_idées_idées___économie_et_boutique_biens_immobiliers, documentations_idées_idées___économie_et_boutique_prestige_v2, scripts_replicatedstorage_economieconfig [EXTRACTED 1.00]

## Communities (107 total, 35 thin omitted)

### Community 0 - "Épreuve et Ruby Pulse client"
Cohesion: 0.05
Nodes (109): CC:construireHud(), apparaitre(), blason(), ER:alerter(), ER:badge(), ER:boucle(), ER:boutonsDevant(), ER:cacherCine() (+101 more)

### Community 1 - "Génération de scènes (SG)"
Cohesion: 0.05
Nodes (106): arc(), arr(), assetTemplate(), bindZFight(), boundAttribute(), boxSize(), buildDeck(), clearGrassUnder() (+98 more)

### Community 2 - "Sapphire Tactics client"
Cohesion: 0.05
Nodes (89): K.son(), angleVers(), animer(), lisse(), ST:animAttaque(), ST:animBouclier(), ST:animCapacite(), ST:animChoc() (+81 more)

### Community 3 - "Crimson Code client"
Cohesion: 0.08
Nodes (56): CC:animerPlaques(), CC:bilanManche(), CC:boucle(), CC:brancherEntrees(), CC:caseSous(), CC:changerRune(), CC:chargerManche(), CC:construireAutel() (+48 more)

### Community 4 - "Jeux de cartes serveur"
Cohesion: 0.09
Nodes (50): autre(), choisirCouleur(), copie(), finNul(), finParComptage(), flexIA(), haut(), hautR() (+42 more)

### Community 5 - "Configs jeux Aile Prestige"
Cohesion: 0.07
Nodes (27): Forme commune d'une configuration de jeu, C.BonusManche(), C.LignesResultats(), C.Limite(), C.PointsRune(), C.Rythme(), C.Temps(), C.TexteRecord() (+19 more)

### Community 6 - "Serveur Aile Prestige et titres"
Cohesion: 0.09
Nodes (33): calculer(), donnees(), estProprio(), chercherBornes(), classementStore(), commencer(), distanceBorne(), donneesDe() (+25 more)

### Community 7 - "Ruby Prism et jeux de défis"
Cohesion: 0.08
Nodes (26): L.Cle(), L.Preparer(), L.Tracer(), orientation(), G.Resoudre(), commencerEnigme(), envoyer(), etatTableau() (+18 more)

### Community 8 - "Interface compagnons"
Cohesion: 0.14
Nodes (35): action(), adapterEcran(), apercu(), apercuFixe(), assurerSignal(), b(), bandeau(), bouton() (+27 more)

### Community 9 - "Interface défis Neon"
Cohesion: 0.14
Nodes (30): changer(), coins(), construireBeat(), construireDrift(), construireHack(), construireHeist(), construireHockey(), construireMoto() (+22 more)

### Community 10 - "Docs architecture"
Cohesion: 0.08
Nodes (34): Méthode de travail dans Roblox Studio (MCP, task.spawn, _G), Aile Prestige — Architecture technique, Accès physiques aux salons Rubis et Saphir, Anti-triche de l'Aile Prestige (intentions seulement, limites d'appels), API d'un module de jeu (Demarrer, Entree, Maj, Resultat, Etoiles), Sauvegarde : champ AilePrestige du profil (DonneesAile, V = 1), Sécurité réseau (Aile Prestige, Économie, Profils), Données des joueurs (profil) (+26 more)

### Community 11 - "Cartes multijoueur serveur"
Cohesion: 0.16
Nodes (32): asseoir(), avancer(), brancherJoueur(), construire(), coupOrdi(), creerPanneau(), d(), effacer3D() (+24 more)

### Community 12 - "Belote"
Cohesion: 0.18
Nodes (29): annoncesDe(), choisirCarte(), commencerJeu(), coul(), distribuerReste(), equipe(), evalPrise(), finDonne() (+21 more)

### Community 13 - "Ruby Prism client et Rebirth"
Cohesion: 0.13
Nodes (28): API commune d'un client de jeu, boule(), cylindre(), dore(), maillage(), marbre(), neon(), noirci() (+20 more)

### Community 14 - "Simulations économiques"
Cohesion: 0.08
Nodes (26): Propositions économiques non activées, Biens immobiliers (chambre à propriété impériale), Boutique cible (150 à 250 articles), Prestige V2 (coût fixe P1 à P10), Raretés et fourchettes de prix (Commun à Impérial), Simulations et objectifs économiques, Objectifs de gains répétables par heure et par profil, Scripts Python de simulation (sim_v2.py, prestige.py) hors dépôt (+18 more)

### Community 15 - "Décisions et feuille de route"
Cohesion: 0.12
Nodes (21): Légende de fiabilité (✅ Vérifié, ⚠️ Incertain, 💡 Idée, 🔒 Validé), CLAUDE.md — Instructions permanentes du projet GRAND CASINO, Problèmes connus (non résolus), K-03 Passerelle TestArcade ne trouve plus de borne, K-04 XP nulle au plafond de 9 000, K-05 Tranches de rendement 25 % (fin) et 10 % inaccessibles, K-11 Accès total ou de visite du propriétaire, Décisions validées (+13 more)

### Community 16 - "Économie V2 et bugs"
Cohesion: 0.09
Nodes (23): Masquage du CasinoHud par les mini-jeux plein écran, Bugs — Index, B-01 Fuite des ouvertures répétées (12 mondes 3D, caméra bloquée), B-08 Équilibre du scénario Remparts, B-20 Heure néon souvent sans effet, B-25 EtatRendement écrivait d.Rendement sur le vrai profil, B-26 Erreur de documentation : défaite aux cartes « rapportait 250 », B-42 Lumières ignorées par le moteur (plus de 64) (+15 more)

### Community 17 - "Huit américain"
Cohesion: 0.16
Nodes (22): couleur(), finir(), haut(), jouable(), jouerIndex(), legaux(), M.action(), M.dessus() (+14 more)

### Community 18 - "Accueil et vues d'ensemble"
Cohesion: 0.17
Nodes (28): GRAND CASINO — Accueil, Convention de tags (projet, type, statut, zone, système), État au 09/12/2026 : sauvegarde v373, rien publié, Architecture — Vue d'ensemble, Carte du monde, Workspace.Ville, Sources de revenus et récompenses, Dépenses (puits de Crédits) (+20 more)

### Community 19 - "Données Aile Prestige"
Cohesion: 0.11
Nodes (18): aJoue(), M.AccesAcquis(), M.AccesOk(), M.ConditionsOk(), M.Debloquer(), M.EtatRubis(), M.EtatSalon(), M.EtoilesSalon() (+10 more)

### Community 20 - "Rami"
Cohesion: 0.16
Nodes (20): couleur(), defausser(), haut(), M.action(), M.analyse(), M.dessus(), M.ia(), M.nouveau() (+12 more)

### Community 21 - "Interface cartes multi"
Cohesion: 0.19
Nodes (20): bouton(), boutonQuitter(), carte(), choisirCouleur(), coulC(), dos(), ecranPartieGenerique(), ecranResultat() (+12 more)

### Community 22 - "Archives et registre des salons"
Cohesion: 0.08
Nodes (17): Client commun ClientAilePrestigeJeux, Registre des salons (ReplicatedStorage.AilePrestige.Salons), Workspace.GrandCasino.AilePrestige (salons Rubis et Saphir), Workspace.GrandCasino (casino, 5 niveaux), Workspace.NeonDistrict, Workspace.TheVault, CasinoConfig.ZonePour (zones par coordonnées), Azure Network, Sapphire Control, Épreuve Saphir (préparation seulement) (+9 more)

### Community 23 - "Interfaces cartes et arcade"
Cohesion: 0.14
Nodes (19): button(), choisir(), clearContent(), ecranMode(), label(), make(), render(), round() (+11 more)

### Community 24 - "Ruby Pulse serveur"
Cohesion: 0.18
Nodes (19): C.Juger(), C.MultPourCombo(), C.Palier(), C.PenaliteVides(), ecartType(), envoyer(), etatCommun(), M.Demarrer() (+11 more)

### Community 25 - "Concept Aile Prestige"
Cohesion: 0.14
Nodes (23): 4 difficultés (NORMAL, AVANCÉ, EXPERT, HYPER), Aile Prestige, Salons Émeraude, Obsidienne et Salle du Trône (prévus), Sanctuaire et épreuve finale, Crimson Code, Le Cœur de Rubis, Ruby Prism, Ruby Pulse (+15 more)

### Community 26 - "CasinoConfig et zones"
Cohesion: 0.13
Nodes (16): Titres et cosmétiques exclusifs (Maître Rubis, Maître Saphir, aura_rubis, aura_saphir), K-13 CLASSEMENTS podium « collection » mais 4 podiums seulement, Économie d'origine par étapes, C.DansNeon(), C.DansPalace(), C.DansVault(), C.DecalageParis(), C.EstWeekend() (+8 more)

### Community 27 - "Profils joueurs"
Cohesion: 0.15
Nodes (15): Profils.ParDefaut(), Contrôle de confidentialité, completer(), copie(), getStore(), M.Charger(), M._chargerBrut(), M.Demarrer() (+7 more)

### Community 28 - "Épreuve du Cœur de Rubis"
Cohesion: 0.19
Nodes (14): copie(), demarrerPhase(), envoyer(), finirPhase(), M.Demarrer(), M.Entree(), M.Maj(), maintenant() (+6 more)

### Community 29 - "Monétisation et pay-to-win"
Cohesion: 0.13
Nodes (19): P-02 Prix des titres payants et compagnons exclusifs (à confirmer), Monétisation Robux (cosmétique uniquement), Compagnons exclusifs (4, 149 à 399 R$), Statut VIP payant (ZONES.vip.vipPayant), Titres payants (6 pass, 99 à 799 R$), Neon District jeux 7 à 11 (Vault Breaker, The 7 Seals, Blackout, Shadow Duel, Lucky Grid), Questions ouvertes, Q-01 3e étage (Diamond Club) au niveau 35 ? (+11 more)

### Community 30 - "Jeux d'arcade serveur"
Cohesion: 0.18
Nodes (11): aiMove(), boardFull(), closeSession(), evaluate(), finish(), minimax(), quit(), setFrozen() (+3 more)

### Community 31 - "Sanctuaire Rubis client"
Cohesion: 0.22
Nodes (13): emetteur(), grandTexte(), jouerCeremonie(), jouerEveil(), masquerHud(), onde(), pieceLocale(), plan() (+5 more)

### Community 32 - "Récompenses et rendement"
Cohesion: 0.22
Nodes (13): Champ Rendement (fenêtre glissante de 60 min), B-21 Double versement des coffres, E.TauxMarginal(), ajouter(), entierPositif(), etatDepuis(), expiration(), fenetre() (+5 more)

### Community 33 - "Construction du monde"
Cohesion: 0.26
Nodes (11): boule(), couvert(), cyl(), eclats(), energie(), obstacle(), part(), sanctuaire() (+3 more)

### Community 34 - "Concepts de progression sociale"
Cohesion: 0.13
Nodes (14): DJ du Main Hall, Main Hall, Mur des compagnons, Vincent, le vendeur, Classements mondiaux du casino, Podiums du hall, Achat direct de compagnon, Collection de compagnons (+6 more)

### Community 35 - "Compagnons serveur"
Cohesion: 0.21
Nodes (10): appliquer(), compterPrets(), donnees(), donnerXP(), emplacementsPour(), remplirIncubateur(), sauverVitrine(), valeurVitrine() (+2 more)

### Community 36 - "Interface économie"
Cohesion: 0.23
Nodes (14): afficher(), appel(), arcadeOuvert(), basculer(), button(), carte(), fmt(), label() (+6 more)

### Community 37 - "Interface missions"
Cohesion: 0.33
Nodes (13): borner(), carteCoffre(), charger(), coins(), contour(), fmt(), ligne(), majObjectif() (+5 more)

### Community 38 - "Progression et accès zones"
Cohesion: 0.15
Nodes (3): M.AjouterXp(), M.NiveauPourXp(), M.RangPourNiveau()

### Community 39 - "Boucle Rebirth et Prestige"
Cohesion: 0.19
Nodes (12): Grand Palace, Mur des légendes, Incubateur, Œufs de compagnons, Boucle de jeu, Crédits, Niveaux (100, XP = 100 + 25 × (n − 1)), Rangs (Rookie à Grand Master) (+4 more)

### Community 40 - "Jeux du Jardin"
Cohesion: 0.29
Nodes (12): brancherCoffre(), brancherLanterne(), brancherPiece(), caseXZ(), deselect(), dire(), placer(), present() (+4 more)

### Community 41 - "HUD"
Cohesion: 0.20
Nodes (7): animer(), bouton(), coins(), contour(), fmt(), majCredits(), texte()

### Community 42 - "Zones serveur"
Cohesion: 0.26
Nodes (8): Accès total du propriétaire (estProprio), ensemble(), estProprio(), M.APlace(), M.PeutAllerEtage(), M.Verifier(), publier(), remplit()

### Community 43 - "Interface zones"
Cohesion: 0.28
Nodes (9): ajoute(), boutonsOnglets(), carte(), coins(), debloquees(), majBarriere(), make(), texte() (+1 more)

### Community 44 - "Ascenseurs et mur compagnons"
Cohesion: 0.20
Nodes (4): liste(), actualiser(), exposer(), socle()

### Community 45 - "Événements"
Cohesion: 0.29
Nodes (9): donnees(), etat(), lireTop(), M.FinPartie(), M.MultCreditsNeon(), M.MultXp(), reclamer(), storeTournoi() (+1 more)

### Community 46 - "Export des scripts"
Cohesion: 0.27
Nodes (10): Empreinte FNV-1a, Export du code dans Scripts/ (09/12/2026), Idées — Technique et confort, Synchronisation Studio ↔ fichiers (Script Sync ou Rojo), Index des scripts exportés, Export de 116 scripts actifs (24 serveur, 37 client, 55 modules), Scripts non exportés (ServerStorage, GeneratedLayout, Animate), Scripts — copie du code de GRAND CASINO (+2 more)

### Community 47 - "Neon District et arcade"
Cohesion: 0.24
Nodes (9): The Vault, Jeux d'arcade, Heure néon, Tournoi de la semaine, Credit Rush, High Voltage, Memory Heist, Neon District (+1 more)

### Community 48 - "Jeux du Salon Rubis"
Cohesion: 0.18
Nodes (11): Accès de l'Aile Prestige (AccesAilePrestige, ClientAccesAile), Crimson Code, Épreuve du Cœur de Rubis, Moteur commun AilePrestigeJeux, Ruby Prism, Ruby Pulse, Titre Maître Rubis, Crimson Code — mode quotidien (+3 more)

### Community 49 - "Registre Aile Prestige"
Cohesion: 0.24
Nodes (4): R.ConfigJeu(), R.EtoilesTotales(), R.Maitrise(), R.TexteConditions()

### Community 50 - "Figurines"
Cohesion: 0.51
Nodes (9): boule(), casque(), coin(), corps(), couronne(), cyl(), F.Creer(), part() (+1 more)

### Community 51 - "Missions"
Cohesion: 0.40
Nodes (8): aReclamer(), etat(), M.Evenement(), publier(), reclamer(), tirer(), valeurSucces(), vue()

### Community 52 - "Interface événements"
Cohesion: 0.35
Nodes (9): bloc(), bouton(), charger(), coins(), duree(), majBandeau(), make(), ouvrir() (+1 more)

### Community 53 - "Portefeuille"
Cohesion: 0.33
Nodes (5): entier(), M.Depenser(), M.Gagner(), M.Rafraichir(), noter()

### Community 54 - "Config Épreuve Rubis"
Cohesion: 0.29
Nodes (5): C.BilanMenu(), C.LignePrincipale(), C.LignesResultats(), C.Temps(), C.TexteRecord()

### Community 55 - "Cosmétiques et boutique"
Cohesion: 0.28
Nodes (6): Aura de Rubis, Aura de Saphir, Boutique (Crédits), costume(), fixer(), partie()

### Community 56 - "Interface classements"
Cohesion: 0.58
Nodes (8): afficher(), coins(), construire(), fmt(), make(), ouvrir(), texte(), valeurTexte()

### Community 57 - "Interface titres"
Cohesion: 0.36
Nodes (5): bouton(), coins(), make(), styliser(), texte()

### Community 58 - "Classements DataStore"
Cohesion: 0.39
Nodes (6): DataStores de classement (Classement_<categorie>_v1, AilePrestige_<ID>_v1), ecrire(), lireTout(), nomsPour(), store(), valeur()

### Community 59 - "Podiums et badges"
Cohesion: 0.36
Nodes (5): badge(), brancher(), fmt(), maj(), valeurTexte()

### Community 60 - "Interface rendement"
Cohesion: 0.50
Nodes (7): couleur(), demander(), duree(), fmt(), informer(), maj(), make()

### Community 61 - "Historique et sauvegardes"
Cohesion: 0.29
Nodes (7): Chantier Sapphire Tactics (01/12/2026), Sources de cette documentation, Informations manquantes, Résumé de conversation, Place Roblox « Casino royal », Sauvegarde v363, Sauvegarde v373 (dernière connue)

### Community 62 - "Journal économie"
Cohesion: 0.43
Nodes (5): jour(), M.Jours(), M.Noter(), M.Vider(), source()

### Community 63 - "Coffre quotidien"
Cohesion: 0.52
Nodes (5): ensemble(), jour(), M.Reclamer(), M.Statut(), position()

### Community 64 - "XP et VIP Lounge"
Cohesion: 0.33
Nodes (4): Alfred le majordome, VIP Lounge, Week-end XP, Sources d'XP

### Community 65 - "Boutique module"
Cohesion: 0.60
Nodes (4): M.Acheter(), M.Article(), M.Equiper(), M.Retirer()

### Community 66 - "Lounge VIP serveur"
Cohesion: 0.53
Nodes (4): donnees(), majAttribut(), ouvrirCoffre(), parlerAlfred()

### Community 67 - "Salon Saphir client"
Cohesion: 0.47
Nodes (3): groupe(), salon(), scanner()

### Community 69 - "Prestige module"
Cohesion: 0.60
Nodes (3): M.Info(), M.Renaitre(), publier()

### Community 71 - "Première personne"
Cohesion: 0.70
Nodes (3): fenetreOuverte(), maj(), suivre()

### Community 73 - "Analyse économie client"
Cohesion: 1.00
Nodes (3): fmt(), lignesSources(), rafraichir()

### Community 74 - "Néons client"
Cohesion: 0.83
Nodes (3): appliquer(), matJour(), toutes()

## Ambiguous Edges - Review These
- `ClientSalonRubis.client.luau` → `Salon Rubis (zone)`  [AMBIGUOUS]
  Documentations/Game Design/Salon Rubis.md · relation: references
- `D-01 Aucun pari, aucune mise, pas de pay-to-win, aucun Crédit contre Robux` → `Statut VIP payant (ZONES.vip.vipPayant)`  [AMBIGUOUS]
  Documentations/Economie/Monétisation Robux (cosmétique).md · relation: conceptually_related_to

## Knowledge Gaps
- **73 isolated node(s):** `Convention de tags (projet, type, statut, zone, système)`, `État au 09/12/2026 : sauvegarde v373, rien publié`, `Client commun ClientAilePrestigeJeux`, `Titres et cosmétiques exclusifs (Maître Rubis, Maître Saphir, aura_rubis, aura_saphir)`, `Workspace.Ville` (+68 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 352 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **35 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Index des scripts exportés` connect `Export des scripts` to `Récompenses et rendement`, `Génération de scènes (SG)`, `Simulations économiques`, `Décisions et feuille de route`, `Registre Aile Prestige`, `Accueil et vues d'ensemble`, `Données Aile Prestige`, `Portefeuille`, `CasinoConfig et zones`, `Profils joueurs`, `Monétisation et pay-to-win`?**
  _High betweenness centrality (0.147) - this node is a cross-community bridge._
- **Are the 38 inferred relationships involving `K.tween()` (e.g. with `CC:Demarrer()` and `CC:LancerTutoriel()`) actually correct?**
  _`K.tween()` has 38 INFERRED edges - model-reasoned connections that need verification._
- **What connects `Convention de tags (projet, type, statut, zone, système)`, `État au 09/12/2026 : sauvegarde v373, rien publié`, `Client commun ClientAilePrestigeJeux` to the rest of the system?**
  _73 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Épreuve et Ruby Pulse client` be split into smaller, more focused modules?**
  _Cohesion score 0.053536821705426355 - nodes in this community are weakly interconnected._
- **Why does `Modules partagés (ReplicatedStorage)` connect `Docs architecture` to `Épreuve et Ruby Pulse client`, `Configs jeux Aile Prestige`, `Ruby Prism client et Rebirth`, `Simulations économiques`, `Économie V2 et bugs`, `Registre Aile Prestige`, `Accueil et vues d'ensemble`, `Archives et registre des salons`, `CasinoConfig et zones`?**
  _High betweenness centrality (0.137) - this node is a cross-community bridge._

### Low-confidence Hints
_AMBIGUOUS edges — the extractor was unsure. Verify before acting on these._

- **What is the exact relationship between `ClientSalonRubis.client.luau` and `Salon Rubis (zone)`?**
  _Edge tagged AMBIGUOUS (relation: references) - confidence is low._
- **What is the exact relationship between `D-01 Aucun pari, aucune mise, pas de pay-to-win, aucun Crédit contre Robux` and `Statut VIP payant (ZONES.vip.vipPayant)`?**
  _Edge tagged AMBIGUOUS (relation: conceptually_related_to) - confidence is low._