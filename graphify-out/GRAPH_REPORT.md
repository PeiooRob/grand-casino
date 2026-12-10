# Graph Report - grand-casino  (2026-12-10)

## Corpus Check
- 194 files · ~340,816 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 1 file(s) not represented in the graph (top: (none) 1)

## Summary
- 1810 nodes · 4192 edges · 104 communities (72 shown, 32 thin omitted)
- Extraction: 91% EXTRACTED · 9% INFERRED · 0% AMBIGUOUS · INFERRED: 359 edges (avg confidence: 0.85)
- Token cost: 383,499 input · 0 output

## Community Hubs (Navigation)
- Épreuve et Ruby Pulse client
- Génération de scènes (SG)
- Crimson Code client
- Épreuve Rubis et client commun
- Azure Network logique et partie
- Jeux de cartes serveur
- Serveur Aile Prestige et titres
- Décisions, feuille de route, Azure Network
- Configs jeux Aile Prestige
- Sapphire Tactics client
- Interface compagnons
- Interface défis Neon
- Accueil et architecture
- Sapphire Tactics client
- Cartes multijoueur serveur
- Azure Network outils de dev
- Belote
- Ruby Prism client et Rebirth
- Économie V2
- Huit américain
- Données Aile Prestige
- Rami
- Interface cartes multi
- Zones et accès Aile
- Récompenses et portefeuille
- Accueil et vues d'ensemble
- Interfaces cartes et arcade
- Profils joueurs
- Ruby Pulse serveur
- Bugs, tests, Sapphire Tactics
- Monétisation et idées
- CasinoConfig et zones
- Jeux d'arcade serveur
- Sanctuaire Rubis client
- Construction du monde
- Compagnons serveur
- Interface économie
- Interface missions
- Jeux du Jardin
- HUD
- Interface zones
- Archives et registre des salons
- Cosmétiques et boutique
- Boucle Rebirth et Prestige
- Événements
- Concepts de progression sociale
- Registre Aile Prestige
- Figurines
- Missions
- Interface événements
- Concept Aile Prestige
- Neon District et arcade
- Config Épreuve Rubis
- Interface classements
- Interface titres
- Classements DataStore
- Archives et sauvegardes
- Credit Rush et Vault
- Ascenseurs et mur compagnons
- Podiums et badges
- Interface rendement
- Journal économie
- Coffre quotidien
- Boutique module
- Lounge VIP serveur
- Salon Saphir client
- XP et VIP Lounge
- Prestige module
- Première personne
- Salon Rubis client
- Mur des compagnons
- Progression XP
- Analyse économie client
- Néons client
- Jeux du Salon Rubis
- Crown Trials
- Décisions et feuille de route
- Espaces gardés
- Ruby Prism 9×9
- Badges de collection
- Échanges entre joueurs
- Missions compagnons
- Surnoms compagnons
- Défilement boutique
- Images de référence
- Modèle Templater
- Biens immobiliers

## God Nodes (most connected - your core abstractions)
1. `Accueil` - 53 edges
2. `K.tween()` - 40 edges
3. `issue()` - 39 edges
4. `K.son()` - 30 edges
5. `Architecture — Vue d'ensemble` - 30 edges
6. `Décisions validées` - 30 edges
7. `K.new()` - 29 edges
8. `Index des scripts exportés` - 28 edges
9. `CLAUDE.md — Instructions permanentes` - 27 edges
10. `Azure Network — Plan de réalisation` - 26 edges

## Surprising Connections (you probably didn't know these)
- `AncienneVersionScripts (archives _Avant<Etape>)` --rationale_for--> `Règles absolues du projet`  [INFERRED]
  Documentations/Architecture/ServerStorage, archives et retour arrière.md → CLAUDE.md
- `ST:animBouclier()` --calls--> `K.tween()`  [INFERRED]
  Scripts/ReplicatedStorage/AilePrestige/SapphireTacticsClient/Animations.luau → Scripts/ReplicatedStorage/AilePrestige/InterfaceLuxe.luau
- `avis()` --calls--> `K.tween()`  [INFERRED]
  Scripts/StarterPlayer/StarterPlayerScripts/ClientAilePrestigeJeux.client.luau → Scripts/ReplicatedStorage/AilePrestige/InterfaceLuxe.luau
- `majSelectionMenu()` --calls--> `K.tween()`  [INFERRED]
  Scripts/StarterPlayer/StarterPlayerScripts/ClientAilePrestigeJeux.client.luau → Scripts/ReplicatedStorage/AilePrestige/InterfaceLuxe.luau
- `RP:majHud()` --calls--> `C.Palier()`  [INFERRED]
  Scripts/ReplicatedStorage/AilePrestige/RubyPulseClient.luau → Scripts/ReplicatedStorage/AilePrestige/RubyPulseConfig.luau

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Aile Prestige : moteur central, registre des salons et sauvegarde** — documentations_architecture_aile_prestige___architecture_technique_moteur_central, documentations_architecture_aile_prestige___architecture_technique_registre_des_salons, scripts_serverscriptservice_aileprestigejeux_donneesaile [EXTRACTED 0.95]
- **Modules de développement Azure Network (ServerStorage.AzureNetworkDev)** — scripts_serverstorage_azurenetworkdev_solveur, scripts_serverstorage_azurenetworkdev_generateur, scripts_serverstorage_azurenetworkdev_avaries, scripts_serverstorage_azurenetworkdev_partie, scripts_replicatedstorage_aileprestige_azurenetworklogique [EXTRACTED 0.95]
- **Chantier Sapphire Tactics : jeu, salon, point de reprise** — documentations_game_design_sapphire_tactics, documentations_game_design_salon_saphir, documentations_feuille_de_route_sapphire_tactics___point_de_reprise [EXTRACTED 0.95]
- **Triade de suivi : Bugs - Index, Problèmes connus, Registre des tests** — documentations_bugs_bugs___index, documentations_bugs_problèmes_connus, documentations_bugs_registre_des_tests [EXTRACTED 0.95]
- **Modèle d'un salon de l'Aile Prestige : 3 mini-jeux à étoiles, sanctuaire, épreuve, titre et aura** — documentations_game_design_salon_rubis_ruby_pulse, documentations_game_design_salon_rubis_ruby_prism, documentations_game_design_salon_rubis_crimson_code, documentations_game_design_salon_rubis_cœur_de_rubis, documentations_game_design_salon_rubis_maître_rubis, documentations_game_design_salon_rubis_aura_de_rubis [EXTRACTED 1.00]
- **Documentation Azure Network (concept, règles, plan, jalons, reprise)** — documentations_game_design_azure_network___concept__proposition_, documentations_game_design_azure_network, documentations_feuille_de_route_azure_network___plan_de_réalisation, documentations_feuille_de_route_azure_network___jalon_1__étapes_0_à_2_, documentations_feuille_de_route_azure_network___jalon_1_bis__étape_3_, documentations_feuille_de_route_azure_network___point_de_reprise [EXTRACTED 1.00]
- **Modules de développement Azure Network (étapes 1 à 3)** — scripts_replicatedstorage_aileprestige_azurenetworklogique, scripts_serverstorage_azurenetworkdev_solveur, scripts_serverstorage_azurenetworkdev_generateur, scripts_serverstorage_azurenetworkdev_avaries, scripts_serverstorage_azurenetworkdev_partie [EXTRACTED 1.00]
- **Propositions économiques préparées dans EconomieConfig, non activées** — documentations_idées_idées___économie_et_boutique_boutique_elargie, documentations_idées_idées___économie_et_boutique_biens_immobiliers, documentations_idées_idées___économie_et_boutique_prestige_v2, scripts_replicatedstorage_economieconfig [EXTRACTED 1.00]
- **Calcul d'un gain répétable : heure néon, tranches marginales, plafond 9 000, fenêtre glissante** — documentations_economie_économie_v2_heure_néon, documentations_economie_rendement_décroissant_tranches_marginales, documentations_economie_rendement_décroissant_plafond_de_sécurité_9000, documentations_economie_rendement_décroissant_fenêtre_glissante_d_rendement, documentations_economie_sources_de_revenus_et_récompenses_gains_répétables [EXTRACTED 1.00]
- **Rotation des jeux du tournoi de la semaine** — documentations_game_design_missions__calendrier_et_événements_tournoi_de_la_semaine, documentations_game_design_neon_district___jeux_de_défis_reactor, documentations_game_design_neon_district___jeux_de_défis_memory_heist, documentations_game_design_neon_district___jeux_de_défis_high_voltage [EXTRACTED 1.00]
- **Monétisation Robux cosmétique soumise à la règle pas de pay-to-win** — documentations_economie_monétisation_robux__cosmétique__titres_payants, documentations_economie_monétisation_robux__cosmétique__compagnons_exclusifs, documentations_economie_monétisation_robux__cosmétique__statut_vip_payant [INFERRED 0.85]
- **Pilotage du projet : Feuille de route, Tableau Kanban, Questions ouvertes** — documentations_feuille_de_route_feuille_de_route, documentations_feuille_de_route_tableau_kanban, documentations_feuille_de_route_questions_ouvertes [INFERRED 0.85]

## Communities (104 total, 32 thin omitted)

### Community 0 - "Épreuve et Ruby Pulse client"
Cohesion: 0.06
Nodes (104): CC:construireHud(), apparaitre(), blason(), ER:alerter(), ER:badge(), ER:boucle(), ER:boutonsDevant(), ER:cacherCine() (+96 more)

### Community 1 - "Génération de scènes (SG)"
Cohesion: 0.05
Nodes (106): arc(), arr(), assetTemplate(), bindZFight(), boundAttribute(), boxSize(), buildDeck(), clearGrassUnder() (+98 more)

### Community 2 - "Crimson Code client"
Cohesion: 0.07
Nodes (77): CC:animerPlaques(), CC:bilanManche(), CC:boucle(), CC:brancherEntrees(), CC:caseSous(), CC:changerRune(), CC:chargerManche(), CC:construireAutel() (+69 more)

### Community 3 - "Épreuve Rubis et client commun"
Cohesion: 0.05
Nodes (39): Moteur central AilePrestigeJeux, Épreuve du Cœur de Rubis et Crimson Code (30/11/2026), L.Cle(), L.Preparer(), L.Tracer(), orientation(), copie(), demarrerPhase() (+31 more)

### Community 4 - "Azure Network logique et partie"
Cohesion: 0.06
Nodes (57): Chevrons lumineux pour le sens du flux, Contrôle de viabilité à l'activation, Avaries (faille, demande accrue, générateur affaibli, nouveau phare), Conduits (pose, jauge, sens, coût, pertes), Mode Hyper : réseau évolutif en 3 phases, Réseau valide (conditions d'activation), Azure Network : étapes 0 à 2 (09/12/2026), L.DepuisNom() (+49 more)

### Community 5 - "Jeux de cartes serveur"
Cohesion: 0.09
Nodes (50): autre(), choisirCouleur(), copie(), finNul(), finParComptage(), flexIA(), haut(), hautR() (+42 more)

### Community 6 - "Serveur Aile Prestige et titres"
Cohesion: 0.07
Nodes (38): chercherBornes(), classementStore(), commencer(), distanceBorne(), donneesDe(), donnerObjet(), donnerTitre(), ecranBorne() (+30 more)

### Community 7 - "Décisions, feuille de route, Azure Network"
Cohesion: 0.07
Nodes (42): Références visuelles — Azure Network, Traduction des références pour Roblox (Beam, Neon, sans lumière), CLAUDE.md — Instructions permanentes, Limites connues de Graphify avec Luau, Mise à jour obligatoire de la documentation, Skills spécialisés Roblox, Décisions validées, D-42 Concept d'Azure Network validé (AN-1 à AN-10) (+34 more)

### Community 8 - "Configs jeux Aile Prestige"
Cohesion: 0.07
Nodes (28): Forme commune d'une configuration de jeu, Hyper : option A (3 réseaux) ou option B (réseau évolutif), C.BonusManche(), C.LignesResultats(), C.Limite(), C.PointsRune(), C.Rythme(), C.Temps() (+20 more)

### Community 9 - "Sapphire Tactics client"
Cohesion: 0.09
Nodes (39): IA à 4 niveaux (Normal, Avancé, Expert, Hyper), Les 4 unités : Gardien, Lancier, Mage, Éclaireur, autre(), cle(), manh(), occupation(), R.ActionsUnite(), R.Chemin() (+31 more)

### Community 10 - "Interface compagnons"
Cohesion: 0.14
Nodes (35): action(), adapterEcran(), apercu(), apercuFixe(), assurerSignal(), b(), bandeau(), bouton() (+27 more)

### Community 11 - "Interface défis Neon"
Cohesion: 0.14
Nodes (30): changer(), coins(), construireBeat(), construireDrift(), construireHack(), construireHeist(), construireHockey(), construireMoto() (+22 more)

### Community 12 - "Accueil et architecture"
Cohesion: 0.12
Nodes (32): Accueil, Convention de tags, Légende de fiabilité (✅ ⚠️ 💡 🔒), Aile Prestige — Architecture technique, API d'un module de jeu, Architecture — Vue d'ensemble, Limite des lumières (~64) et étiquettes LumiereCasino / LumiereNuit, Sécurité réseau (limites de débit, profils, verrou de session) (+24 more)

### Community 13 - "Sapphire Tactics client"
Cohesion: 0.12
Nodes (31): Sapphire Tactics : développement et finitions (01/12 et 09/12/2026), nomUnite(), ST:actionCase(), ST:annuler(), ST:appliquerEtat(), ST:apresActionJoueur(), ST:cacherQuitter(), ST:changerMode() (+23 more)

### Community 14 - "Cartes multijoueur serveur"
Cohesion: 0.16
Nodes (32): asseoir(), avancer(), brancherJoueur(), construire(), coupOrdi(), creerPanneau(), d(), effacer3D() (+24 more)

### Community 15 - "Azure Network outils de dev"
Cohesion: 0.09
Nodes (19): Azure Network, Sapphire Control, Épreuve Saphir (préparation seulement), ServerStorage.AzureNetworkDev (dossier de développement), Passerelles de test (TestAilePrestige, TestAccesAile, TestSapphireTactics), Profils de test isolés (Profils._isolerTest), K-18 Modules Azure Network provisoirement dans ServerStorage.AzureNetworkDev, Tests Azure Network étapes 1 et 2 (76 tests, 1 970 cartes), Tests Azure Network étape 3 (mode Hyper, 54 tests, campagne 300 graines), Cartes à pertes nécessaires (J1-1) (+11 more)

### Community 16 - "Belote"
Cohesion: 0.18
Nodes (29): annoncesDe(), choisirCarte(), commencerJeu(), coul(), distribuerReste(), equipe(), evalPrise(), finDonne() (+21 more)

### Community 17 - "Ruby Prism client et Rebirth"
Cohesion: 0.13
Nodes (28): API commune d'un client de jeu, boule(), cylindre(), dore(), maillage(), marbre(), neon(), noirci() (+20 more)

### Community 18 - "Économie V2"
Cohesion: 0.08
Nodes (27): D-12 Rendement décroissant et plafond de 9 000 par 60 min, D-15 Installation de l'Économie V2 validée, Propositions économiques non activées, Biens immobiliers (chambre à propriété impériale), Boutique cible (150 à 250 articles), Prestige V2 (coût fixe P1 à P10), Raretés et fourchettes de prix (Commun à Impérial), Rendement décroissant (+19 more)

### Community 19 - "Huit américain"
Cohesion: 0.16
Nodes (22): couleur(), finir(), haut(), jouable(), jouerIndex(), legaux(), M.action(), M.dessus() (+14 more)

### Community 20 - "Données Aile Prestige"
Cohesion: 0.11
Nodes (18): aJoue(), M.AccesAcquis(), M.AccesOk(), M.ConditionsOk(), M.Debloquer(), M.EtatRubis(), M.EtatSalon(), M.EtoilesSalon() (+10 more)

### Community 21 - "Rami"
Cohesion: 0.16
Nodes (20): couleur(), defausser(), haut(), M.action(), M.analyse(), M.dessus(), M.ia(), M.nouveau() (+12 more)

### Community 22 - "Interface cartes multi"
Cohesion: 0.19
Nodes (20): bouton(), boutonQuitter(), carte(), choisirCouleur(), coulC(), dos(), ecranPartieGenerique(), ecranResultat() (+12 more)

### Community 23 - "Zones et accès Aile"
Cohesion: 0.11
Nodes (16): Accès physiques Rubis et Saphir, Accès total du propriétaire (estProprio, module Zones), K-11 Accès total du propriétaire à retirer avant publication, Accès total du propriétaire (estProprio), calculer(), donnees(), estProprio(), ensemble() (+8 more)

### Community 24 - "Récompenses et portefeuille"
Cohesion: 0.13
Nodes (19): Point d'entrée unique pour l'argent (Portefeuille, Recompenses), Champ Rendement (fenêtre glissante de 60 min), B-21 Double versement des coffres (verrou OuvrirCoffre), E.TauxMarginal(), entier(), M.Depenser(), M.Gagner(), M.Rafraichir() (+11 more)

### Community 25 - "Accueil et vues d'ensemble"
Cohesion: 0.13
Nodes (26): Sources de revenus et récompenses, Dépenses (puits de Crédits), Sources distinctes (hors rendement), Activités annexes - Jardin, Vault, Lounge, Palace, DJ, Jardin du casino, Classements, Classements de l'Aile Prestige, XP et évolution des compagnons (+18 more)

### Community 26 - "Interfaces cartes et arcade"
Cohesion: 0.14
Nodes (19): button(), choisir(), clearContent(), ecranMode(), label(), make(), render(), round() (+11 more)

### Community 27 - "Profils joueurs"
Cohesion: 0.14
Nodes (15): DataStore CasinoProfils_v1, Profils.ParDefaut(), completer(), copie(), getStore(), M.Charger(), M._chargerBrut(), M.Demarrer() (+7 more)

### Community 28 - "Ruby Pulse serveur"
Cohesion: 0.18
Nodes (19): C.Juger(), C.MultPourCombo(), C.Palier(), C.PenaliteVides(), ecartType(), envoyer(), etatCommun(), M.Demarrer() (+11 more)

### Community 29 - "Bugs, tests, Sapphire Tactics"
Cohesion: 0.10
Nodes (18): Masquage du CasinoHud par les mini-jeux plein écran, Bugs - Index, B-01 Fuite de mondes 3D et moteurs Tactics, B-11 Clignotement du HUD du casino pendant Sapphire Tactics, B-42 Limite de 64 lumières (LumiereCasino, LumiereNuit), Problèmes connus (non résolus), K-04 XP nulle au plafond de 9 000 Crédits par heure, K-15 execute_luau remet le type de caméra (+10 more)

### Community 30 - "Monétisation et idées"
Cohesion: 0.12
Nodes (18): Monétisation Robux (cosmétique uniquement), Compagnons exclusifs (4, 149 à 399 R$), Statut VIP payant (ZONES.vip.vipPayant), Questions ouvertes, Q-02 Statut VIP payant (risque de pay-to-win), Q-03 Suite de l'Aile Prestige après le Saphir (Émeraude, Obsidienne, Salle du Trône), Compagnons, Sécurité : le serveur est le seul juge, intentions numérotées (+10 more)

### Community 31 - "CasinoConfig et zones"
Cohesion: 0.16
Nodes (13): C.DansNeon(), C.DansPalace(), C.DansVault(), C.DecalageParis(), C.EstWeekend(), C.FinSemaine(), C.FinWeekend(), C.HeureParis() (+5 more)

### Community 32 - "Jeux d'arcade serveur"
Cohesion: 0.18
Nodes (11): aiMove(), boardFull(), closeSession(), evaluate(), finish(), minimax(), quit(), setFrozen() (+3 more)

### Community 33 - "Sanctuaire Rubis client"
Cohesion: 0.22
Nodes (13): emetteur(), grandTexte(), jouerCeremonie(), jouerEveil(), masquerHud(), onde(), pieceLocale(), plan() (+5 more)

### Community 34 - "Construction du monde"
Cohesion: 0.26
Nodes (11): boule(), couvert(), cyl(), eclats(), energie(), obstacle(), part(), sanctuaire() (+3 more)

### Community 35 - "Compagnons serveur"
Cohesion: 0.21
Nodes (10): appliquer(), compterPrets(), donnees(), donnerXP(), emplacementsPour(), remplirIncubateur(), sauverVitrine(), valeurVitrine() (+2 more)

### Community 36 - "Interface économie"
Cohesion: 0.23
Nodes (14): afficher(), appel(), arcadeOuvert(), basculer(), button(), carte(), fmt(), label() (+6 more)

### Community 37 - "Interface missions"
Cohesion: 0.33
Nodes (13): borner(), carteCoffre(), charger(), coins(), contour(), fmt(), ligne(), majObjectif() (+5 more)

### Community 38 - "Jeux du Jardin"
Cohesion: 0.29
Nodes (12): brancherCoffre(), brancherLanterne(), brancherPiece(), caseXZ(), deselect(), dire(), placer(), present() (+4 more)

### Community 39 - "HUD"
Cohesion: 0.20
Nodes (7): animer(), bouton(), coins(), contour(), fmt(), majCredits(), texte()

### Community 40 - "Interface zones"
Cohesion: 0.28
Nodes (9): ajoute(), boutonsOnglets(), carte(), coins(), debloquees(), majBarriere(), make(), texte() (+1 more)

### Community 41 - "Archives et registre des salons"
Cohesion: 0.17
Nodes (10): Registre des salons, Workspace.GrandCasino.AilePrestige (salons Rubis et Saphir), Workspace.GrandCasino (casino, 5 niveaux), Workspace.NeonDistrict, Workspace.TheVault, CasinoConfig.ZonePour (zones par coordonnées), Décors retirés (rangés dans ServerStorage), Azure Network — Concept (proposition à valider) (+2 more)

### Community 42 - "Cosmétiques et boutique"
Cohesion: 0.20
Nodes (9): DJ du Main Hall, Main Hall, Vincent, le vendeur, Podiums du hall, Aura de Rubis, Boutique (Crédits), costume(), fixer() (+1 more)

### Community 43 - "Boucle Rebirth et Prestige"
Cohesion: 0.23
Nodes (10): Grand Palace, Mur des légendes, Incubateur, Œufs de compagnons, Boucle de jeu, Crédits, Zones à débloquer, Prestige (I à X) (+2 more)

### Community 44 - "Événements"
Cohesion: 0.29
Nodes (9): donnees(), etat(), lireTop(), M.FinPartie(), M.MultCreditsNeon(), M.MultXp(), reclamer(), storeTournoi() (+1 more)

### Community 45 - "Concepts de progression sociale"
Cohesion: 0.22
Nodes (11): Alfred le majordome, Mur des compagnons, VIP Lounge, Classements mondiaux du casino, Collection de compagnons, Compagnons (pets de richesse), Compagnons exclusifs Robux, Défi communautaire (+3 more)

### Community 47 - "Registre Aile Prestige"
Cohesion: 0.24
Nodes (4): R.ConfigJeu(), R.EtoilesTotales(), R.Maitrise(), R.TexteConditions()

### Community 48 - "Figurines"
Cohesion: 0.51
Nodes (9): boule(), casque(), coin(), corps(), couronne(), cyl(), F.Creer(), part() (+1 more)

### Community 49 - "Missions"
Cohesion: 0.40
Nodes (8): aReclamer(), etat(), M.Evenement(), publier(), reclamer(), tirer(), valeurSucces(), vue()

### Community 50 - "Interface événements"
Cohesion: 0.35
Nodes (9): bloc(), bouton(), charger(), coins(), duree(), majBandeau(), make(), ouvrir() (+1 more)

### Community 51 - "Concept Aile Prestige"
Cohesion: 0.29
Nodes (9): 4 difficultés (NORMAL, AVANCÉ, EXPERT, HYPER), Aile Prestige, Salons Émeraude, Obsidienne et Salle du Trône (prévus), Sanctuaire et épreuve finale, Crimson Code, Le Cœur de Rubis, Ruby Prism, Ruby Pulse (+1 more)

### Community 52 - "Neon District et arcade"
Cohesion: 0.24
Nodes (7): Achat direct de compagnon, Heure néon, Tournoi de la semaine, High Voltage, Memory Heist, Neon District, Reactor

### Community 53 - "Config Épreuve Rubis"
Cohesion: 0.29
Nodes (5): C.BilanMenu(), C.LignePrincipale(), C.LignesResultats(), C.Temps(), C.TexteRecord()

### Community 54 - "Interface classements"
Cohesion: 0.58
Nodes (8): afficher(), coins(), construire(), fmt(), make(), ouvrir(), texte(), valeurTexte()

### Community 55 - "Interface titres"
Cohesion: 0.36
Nodes (5): bouton(), coins(), make(), styliser(), texte()

### Community 56 - "Classements DataStore"
Cohesion: 0.39
Nodes (6): DataStores de classement (Classement_<categorie>_v1, AilePrestige_<ID>_v1), ecrire(), lireTout(), nomsPour(), store(), valeur()

### Community 57 - "Archives et sauvegardes"
Cohesion: 0.25
Nodes (8): AncienneVersionScripts (archives _Avant<Etape>), Outil RetourArriere (Verifier, Restaurer), Titres payants (6 pass, 99 à 799 R$), Checklist avant publication, Nettoyage des outils de test (points Test*, ponts APTest/STTest), Versions et sauvegardes, Place Roblox « Casino royal » (placeId 136175970921620), Sauvegardes connues (v363 à v391)

### Community 58 - "Credit Rush et Vault"
Cohesion: 0.29
Nodes (5): The Vault, Jeux d'arcade, Credit Rush, M.mult(), M.scoreParfait()

### Community 60 - "Podiums et badges"
Cohesion: 0.36
Nodes (5): badge(), brancher(), fmt(), maj(), valeurTexte()

### Community 61 - "Interface rendement"
Cohesion: 0.50
Nodes (7): couleur(), demander(), duree(), fmt(), informer(), maj(), make()

### Community 62 - "Journal économie"
Cohesion: 0.43
Nodes (5): jour(), M.Jours(), M.Noter(), M.Vider(), source()

### Community 63 - "Coffre quotidien"
Cohesion: 0.52
Nodes (5): ensemble(), jour(), M.Reclamer(), M.Statut(), position()

### Community 64 - "Boutique module"
Cohesion: 0.60
Nodes (4): M.Acheter(), M.Article(), M.Equiper(), M.Retirer()

### Community 65 - "Lounge VIP serveur"
Cohesion: 0.53
Nodes (4): donnees(), majAttribut(), ouvrirCoffre(), parlerAlfred()

### Community 66 - "Salon Saphir client"
Cohesion: 0.47
Nodes (3): groupe(), salon(), scanner()

### Community 67 - "XP et VIP Lounge"
Cohesion: 0.40
Nodes (4): Week-end XP, Niveaux (100, XP = 100 + 25 × (n − 1)), Rangs (Rookie à Grand Master), Sources d'XP

### Community 68 - "Prestige module"
Cohesion: 0.60
Nodes (3): M.Info(), M.Renaitre(), publier()

### Community 69 - "Première personne"
Cohesion: 0.70
Nodes (3): fenetreOuverte(), maj(), suivre()

### Community 71 - "Mur des compagnons"
Cohesion: 0.83
Nodes (3): actualiser(), exposer(), socle()

### Community 72 - "Progression XP"
Cohesion: 0.83
Nodes (3): M.AjouterXp(), M.NiveauPourXp(), M.RangPourNiveau()

### Community 73 - "Analyse économie client"
Cohesion: 1.00
Nodes (3): fmt(), lignesSources(), rafraichir()

### Community 74 - "Néons client"
Cohesion: 0.83
Nodes (3): appliquer(), matJour(), toutes()

## Ambiguous Edges - Review These
- `ClientSalonRubis.client.luau` → `Salon Rubis (zone)`  [AMBIGUOUS]
  Documentations/Game Design/Salon Rubis.md · relation: references

## Knowledge Gaps
- **108 isolated node(s):** `Test d'accès Claude`, `Profil réel du propriétaire (jamais utilisé pour tester)`, `Remotes Commande, Etat, Entree`, `Azure Network, Sapphire Control, Cœur de Saphir`, `Biens immobiliers personnalisables` (+103 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 394 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **32 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Index des scripts exportés` connect `Azure Network outils de dev` to `Génération de scènes (SG)`, `Épreuve Rubis et client commun`, `Azure Network logique et partie`, `Serveur Aile Prestige et titres`, `Décisions, feuille de route, Azure Network`, `Accueil et architecture`, `Économie V2`, `Zones et accès Aile`, `Récompenses et portefeuille`, `Profils joueurs`, `Monétisation et idées`, `CasinoConfig et zones`?**
  _High betweenness centrality (0.183) - this node is a cross-community bridge._
- **Are the 38 inferred relationships involving `K.tween()` (e.g. with `CC:Demarrer()` and `CC:LancerTutoriel()`) actually correct?**
  _`K.tween()` has 38 INFERRED edges - model-reasoned connections that need verification._
- **What connects `Test d'accès Claude`, `Profil réel du propriétaire (jamais utilisé pour tester)`, `Remotes Commande, Etat, Entree` to the rest of the system?**
  _108 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Épreuve et Ruby Pulse client` be split into smaller, more focused modules?**
  _Cohesion score 0.0627763041556145 - nodes in this community are weakly interconnected._
- **Why does `Modules partagés (ReplicatedStorage)` connect `Accueil et architecture` to `Épreuve et Ruby Pulse client`, `Configs jeux Aile Prestige`, `Azure Network outils de dev`, `Registre Aile Prestige`, `Ruby Prism client et Rebirth`, `Économie V2`, `CasinoConfig et zones`?**
  _High betweenness centrality (0.072) - this node is a cross-community bridge._
- **Are the 29 inferred relationships involving `K.son()` (e.g. with `CC:bilanManche()` and `CC:boucle()`) actually correct?**
  _`K.son()` has 29 INFERRED edges - model-reasoned connections that need verification._

### Low-confidence Hints
_AMBIGUOUS edges — the extractor was unsure. Verify before acting on these._

- **What is the exact relationship between `ClientSalonRubis.client.luau` and `Salon Rubis (zone)`?**
  _Edge tagged AMBIGUOUS (relation: references) - confidence is low._