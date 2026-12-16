---
type: architecture
statut: verifie
maj: 2026-12-16
source: Inventaire de StarterPlayerScripts lu dans Studio le 09/12/2026
tags: [grand-casino, architecture, statut/verifie]
---

# Scripts client (`StarterPlayer.StarterPlayerScripts`)

Retour : [[Architecture - Vue d'ensemble]].

✅ 37 LocalScripts au 09/12/2026. Ils ne font qu'**afficher et demander** : aucune décision n'est prise côté client.

## Interface principale (HUD et fenêtres)

| Script | Lignes | Rôle |
|---|---|---|
| `ClientHud` | 200 | HUD permanent noir et or, style « Simulator ». Barre de Crédits, niveau, titre et XP, bouton SHOP, boutons carrés (seuls ceux dont la fonction existe sont affichés), raccourcis 1 à 9. |
| `ClientSignauxHud` | 18 | Range les signaux d'ouverture des fenêtres dans un ScreenGui jamais réinitialisé. Corrige la perte des boutons à la réapparition du personnage. |
| `ClientEconomie` | 426 | Solde et menu du joueur : Profil, Quotidien, Boutique, Historique, Progression. |
| `ClientRendement` | 131 | Pastille « Rendement xx % » et panneau de détail (Économie V2). Voir [[Rendement décroissant]]. |
| `ClientGains` | 29 | Affichage « +N Crédits ». |
| `ClientNiveau` | 39 | Annonce de passage de niveau et de nouveau titre. |
| `ClientMissions` | 220 | Fenêtre QUESTS : quotidiennes, hebdomadaires, succès. |
| `ClientClassements` | 90 | Fenêtre LEADERBOARD (Top 100). |
| `ClientZones` | 220 | Barrières, panneaux d'approche, fenêtres ZONES et INDEX. |
| `ClientRebirth` | 92 | Fenêtre REBIRTH avec double confirmation. |
| `ClientTitres` | 155 | Fenêtre MES TITRES. |
| `ClientCompagnons` | 756 | Compagnons qui suivent le joueur (1 à 3), fenêtre PETS. |
| `ClientEvenements` | 117 | Bandeau et fenêtre ÉVÉNEMENTS. |
| `ClientEmotes` | 25 | Emote « Applaudir » (touche B). |
| `ClientAnalyse` | 54 | Panneau d'analyse économique (F6), visible du propriétaire seulement. |
| `ClientPremierePersonne` | 52 | Vue à la première personne, souris libérée dans les fenêtres, touche Alt. |

## Jeux

| Script | Lignes | Rôle |
|---|---|---|
| `ClientArcade` | 478 | Interface des jeux d'arcade. |
| `ClientCartes` | 412 | Cartes en solo (huit américain, rami). |
| `ClientCartesMulti` | 726 | Cartes à plusieurs (3e étage). |
| `ClientDefis` | 1 139 | Jeux du Neon District. |
| `ClientAilePrestigeJeux` | 947 | **Client commun** des mini-jeux de l'Aile Prestige : menu, tutoriel, partie, résultats, panneaux du salon. Voir [[Aile Prestige - Architecture technique]]. |
| `ClientJardin` | 45 | Trampolines et messages du jardin. |

## Zones et accès

| Script | Lignes | Rôle |
|---|---|---|
| `ClientVault` | 21 | Fondu du passage secret. |
| `ClientAscenseurs` | 60 | Panneau d'étage et fondu. Inchangé ; depuis J2, son menu sert au choix de l'étage dans la cabine (`Aller`). |
| `ClientBoutiquePNJ` | 13 | Bulle de Vincent. |
| `ClientAccesAile` | 110 | Portes des salons : ouvertes, ou fermées par un voile solide. |
| `ClientSalonRubis` | 132 | Animations et ambiance sonore du Salon Rubis (local). |
| `ClientSanctuaireRubis` | 362 | Sanctuaire du Cœur de Rubis selon les étoiles du joueur (0 à 15), éveil, cérémonie. |
| `ClientAuraRubis` | 33 | Rotation des fragments de l'Aura de Rubis. |
| `ClientSalonSaphir` | 233 | Animations décoratives du Salon Saphir (BulkMoveTo, 30 images/s). |

## Ambiance et décor

| Script | Lignes | Rôle |
|---|---|---|
| `GestionLumieres` | 49 | Allume seulement les lumières les plus proches (limite d'environ 64). Depuis J3 (D-78), une lumière marquée `Prioritaire` passe avant les autres. |
| `ClientLumiereCasino` | 42 | Éclairage d'ambiance intérieur. Depuis D-77 (16/12/2026) : la zone des cabines de transit des ascenseurs compte comme intérieur (local, suit la caméra). |
| `ClientAscenseursCabines` | 952 | Ascenseurs ~~J2 (D-77) : bandeau des messages et fermeture du menu d'étages au départ~~ J3 (D-78) : tableau mural et panneau à l'écran propres au joueur, portes animées, indicateurs, sons, vibration désactivable, éclairage anticipé du transit, une seule invite selon la position. |
| `ClientNeons` | 18 | Néons allumés la nuit seulement (attribut `MatJour`). |
| `ClientVegas` | 46 | Chenillards des arches, projecteurs, fontaines. |
| `ClientFeux` | 40 | Feux tricolores (cycle de 54 s). |
| `ClientEntree` | 37 | Ampoules des arches et podiums de voitures de l'entrée. |
| `SiegesHallClient` | 33 | Mobilier du hall (D-74, 15/12/2026) : toutes les 0,2 s, active l'invite d'un siège proche (12 studs) seulement si la place est libre, le joueur debout et **devant** l'assise (B-74). |
| `AscenseursCabinesVisibilite` | 95 | Ascenseurs option C, J1 (D-76, 15/12/2026). Toutes les 0,25 s, il montre seulement les cabines jumelles de l'étage du joueur (seuils y 18, 38, 58, 78) et masque les autres, localement : `LocalTransparencyModifier`, interfaces des cabines, lumières `Desactivee`. Il masque aussi tout personnage dont la racine est **dans** une cabine masquée, nom compris. Aucune collision modifiée. Empreinte `fa24927d`. |
| `ClientDJ` | 65 | Écran LED, piste de danse, projecteurs, au rythme de la musique. |

> [!warning] Point d'attention
> Plusieurs écrans plein écran (mini-jeux) masquent le `CasinoHud`. Sapphire Tactics le force masqué toutes les 0,25 s : voir [[Bugs - Index]].

Voir aussi : [[Scripts serveur]] · [[Modules partagés]].
