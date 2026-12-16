---
type: architecture
statut: verifie
maj: 2026-12-16
source: Export en lecture seule depuis Roblox Studio (place « Casino royal », 136175970921620), 09/12/2026
tags: [grand-casino, architecture, statut/verifie]
---

# Index des scripts exportés

Retour : [[Accueil]] · Explications : [README](README.md) · Architecture : [[Architecture - Vue d'ensemble]]

> [!warning] Copie en lecture seule
> Ces fichiers sont une **copie** des scripts de Roblox Studio au **09/12/2026**. **Roblox Studio reste la référence** : modifier un fichier ici ne change pas le jeu (Script Sync n'est pas activé).

## Mises à jour de la copie

| Date | Script | Raison | Version de la place |
|---|---|---|---|
| 09/12/2026 | `ReplicatedStorage.AilePrestige.SapphireTacticsClient` | Correctif B-11 : le HUD du casino ne clignote plus pendant Sapphire Tactics | 378 |
| 09/12/2026 (soir) | 5 nouveaux modules d'Azure Network (n° 117 à 121) | Étapes 1 et 2 du [[Azure Network - Plan de réalisation\|plan]] : règles partagées, solveur, générateur, tests | 385 |
| 10/12/2026 | `Solveur` et `Generateur` modifiés ; 4 nouveaux modules d'Azure Network (n° 122 à 125) | Étape 3 : mode Hyper (avaries, viabilité, partie serveur), cartes à pertes (J1-1) | 391 |
| 10/12/2026 (après-midi) | Nouveau module `AilePrestigeJeux.AzureNetwork` (n° 126) ; `Solveur`, `Generateur`, `Avaries`, `Partie` **déplacés** sous lui (n° 127 à 130) ; `AzureNetworkConfig` (n° 105), `TestsHyper` (n° 124) modifiés | Étapes 4 et 5 : intégration au moteur commun de l'Aile, réserve de cartes, étoiles, records, sécurité, vérification de secours (JH-3). Les fichiers n° 118, 119, 122, 123 restent dans le dépôt comme **historique** de l'étape 3 (aucune suppression) | 394 (396 après archivage) |
| 13/12/2026 | 5 nouveaux modules (n° 131 à 135) : `AzureNetworkClient` (avec `Monde` et `Flux`), `ModelesAzureNetwork`, `MaquetteAzureNetwork` ; manifeste : les n° 118, 119, 122, 123 portent maintenant `statut: historique`, `present_dans_studio: false` et `deplace_vers` | Étape 6 : table holographique ([[Azure Network - Étape 6 (table holographique)]]) | 402 |
| 14/12/2026 | `AzureNetworkClient.Monde` réexporté (finition visuelle) ; ancienne version archivée dans Studio : `AncienneVersionScripts.Monde_AvantFinitionEtape6` (481 lignes, `5d6c30ff`) | Finition de l'étape 6 ([[Azure Network - Étape 6 (table holographique)]]) | 404 |
| 14/12/2026 | `ClientAilePrestigeJeux` (J2-2 A : type `azure` ; J2-2 B : chargement d'Azure Network en Studio avec `AzureNetworkTest` seulement) et `AzureNetworkClient` (étape 7a) réexportés ; archives : `ClientAilePrestigeJeux_AvantEtape7`, `AzureNetworkClient_AvantEtape7` | Étape 7a d'Azure Network | 407 |
| 14/12/2026 | Étapes 7c et 7d : `AzureNetwork` (serveur), `AzureNetworkConfig`, `AzureNetworkClient`, `AzureNetworkClient.Flux` réexportés ; **nouveau** n° 136 `AzureNetworkClient.Interface` ; archives : `*_AvantEtape7c` (4) et `Interface_Etape7cIntermediaire` ; vérifiés identiques à Studio (taille, lignes, FNV-1a) ; client commun inchangé (`17cd178f`) | Étapes 7c et 7d d'Azure Network (D-56) | 415 |
| 14/12/2026 | Correctifs avant l'étape 8 : `AzureNetwork` (serveur : reconnaît `ModeTestStudio`), `AzureNetworkConfig` (étoile 4, `TexteRecord`), `AzureNetworkClient`, `Flux` (aperçu d'une case), `Interface` (titre sous la barre Roblox, libellés courts) réexportés ; **nouveau** n° 137 `ModeTestStudio` ; archives `*_AvantEtape7Correctifs` (5) ; vérifiés identiques à Studio ; systèmes communs inchangés | Passe de corrections avant l'étape 8 | 417 |
| 14/12/2026 | Progression D-58 et correctifs K-22, K-26, K-27 : moteur `AilePrestigeJeux`, client commun `ClientAilePrestigeJeux`, `Compagnons`, `ModeTestStudio`, `AzureNetworkConfig`, `AzureNetwork` (serveur), `AzureNetworkClient.Monde` réexportés ; **nouveau** n° 138 `ProgressionDifficultes` ; archives `*_AvantEtapeProgressionD58` (6) et `Monde_AvantEtapeCorrectifK26` ; vérifiés identiques à Studio (taille, lignes, FNV-1a) | Progression des difficultés d'Azure Network (D-58) | 421 |
| 14/12/2026 | Vérifications avant les essais du propriétaire : `AzureNetworkConfig` (K-28, textes courts pour le téléphone), `Compagnons` (passerelle Studio `TestVitrineCompagnons`), `ModeTestStudio` (commande `marque`) réexportés ; archives `*_AvantEtapeVerifD58` (3) ; vérifiés identiques à Studio (taille, lignes, FNV-1a) | Vérifications de la version 421 (D-60) | 423 |
| 14/12/2026 | K-29 : `ClientAilePrestigeJeux` (client commun : couleur et animation de la lettre du bilan, option `NOTES_COULEURS` désactivée par défaut) et `AzureNetworkConfig` (option activée) réexportés ; archives `*_AvantEtapeCouleursNoteK29` (2) ; vérifiés identiques à Studio (taille, lignes, FNV-1a) | Couleurs du losange (D-61) | 425 |
| 14/12/2026 | Étape 7 bis : `AzureNetworkClient`, `AzureNetworkClient.Interface`, `AzureNetworkConfig` (`C.AIDES`) réexportés ; **nouveau** n° 139 `AzureNetworkClient.Aides` ; archives `*_AvantEtape7bis` (4) ; vérifiés identiques à Studio (taille, lignes, FNV-1a 32 bits exact) ; serveur et client commun inchangés | Ergonomie d'Azure Network (D-62) | 431 |
| 14/12/2026 | Étape 8 : `AzureNetworkClient` (tutoriel, règles, repli des touches bloquées B-39, maintien du menu B-54, commande de test `gabarit`) et `AzureNetworkClient.Interface` (ligne « Toutes les règles ») réexportés ; **nouveaux** n° 140 `AzureNetworkClient.Tutoriel` et n° 141 `AzureNetworkClient.Regles` ; archives `*_AvantEtape8` (4 ; celles de `Tutoriel` et `Regles` sont des versions intermédiaires de l'étape) ; vérifiés identiques à Studio (taille, lignes, FNV-1a) ; serveur, profils et client commun inchangés (`0f019754`) | Tutoriel d'Azure Network (D-64) | 436 puis 437 (commentaire renuméroté) |
| 15/12/2026 | Finalisation de l'étape 8 : `AzureNetworkClient` (choix 3D des conduits posés, K-32 / B-59 ; commande de test `vise`) et `AzureNetworkClient.Regles` (bandeau Hyper sous la carte d'avarie, B-60) réexportés ; archives `AzureNetworkClient_AvantEtape8Finalisation` (`76fe8de3`) et `Regles_AvantEtape8Finalisation` (`6991d30e`) ; vérifiés identiques à Studio (taille, lignes, FNV-1a) ; serveur et client commun inchangés | Finalisation de l'étape 8 d'Azure Network | 441 |
| 15/12/2026 | Finalisation de l'étape 8 (suite, D-66) : client commun `ClientAilePrestigeJeux` (options `TUTO_JOUER_DIRECT`, `BOUTON_REGLES`, mode tutoriel), moteur `AilePrestigeJeux` (commandes `tutoDebut` / `tutoActivite`, délais du mode tutoriel, passerelle `vieillirMenu`), `AzureNetworkConfig` (4 options), `AzureNetworkClient` (`AfficherRegles`, retrait du signal de 45 s), `Tutoriel` (écran final à trois choix, règles dans la pause, K-35), `Regles` (panneau du menu, bandeau téléphone B-61) réexportés ; archives `*_AvantEtape8Finalisation` (4) et `*_AvantEtape8FinalisationD66` (2) ; vérifiés identiques à Studio (taille, sauts de ligne, FNV-1a) | Finalisation de l'étape 8 d'Azure Network (D-66) | 444 |
| 15/12/2026 | Correctifs ciblés avant l'étape 9 (D-67) : `CrimsonCodeClient` (« Passer » le tutoriel sans attente, plaques ignorées après « Passer », K-37) et `EpreuveRubisClient` (abandon avec confirmation pendant l'introduction et les transitions, K-38) réexportés ; archives `*_AvantEtapeCorrectifsD67` (2) ; vérifiés identiques à Studio (taille, sauts de ligne, FNV-1a) ; serveur et client commun inchangés | Correctifs K-37 et K-38 (D-67) | 447 |
| 15/12/2026 | Mobilier du hall (D-74) : **nouveaux** n° 145 `SiegesHall` (serveur), n° 146 `SiegesHallClient` (client) et n° 147 `HallMobilier_Bascule` (outil de retour) ; aucun script existant modifié ; vérifiés identiques à Studio (taille, sauts de ligne, FNV-1a 32 bits en arithmétique exacte) | Mobilier M1, M2, M3, M4, M6 | 480 (puis 481 : mise en forme du client) |
| 15/12/2026 | Ascenseurs, étape J1 (D-76) : **nouveaux** n° 148 `AscenseursCabinesVisibilite` (client) et n° 149 `AscenseursCabines_Bascule` (outil de retour) ; `AscenseursTeleport` (`eb58b3b3`) et `ClientAscenseurs` (`e0a01934`) **inchangés**, archivés par précaution (`*_AvantCabines`) ; vérifiés identiques à Studio (taille, sauts de ligne, FNV-1a) | Ascenseurs J1 : cabines jumelles, seuils, transit, masquage | 485 |
| 16/12/2026 | Ascenseurs, étape J2, et finitions du hall (D-77) : **nouveaux** n° 150 `AscenseursCabines` (serveur), n° 151 `AscenseursCabines.Ordonnanceur`, n° 152 `AscenseursConfig`, n° 153 `ClientAscenseursCabines`, n° 154 `HallFinitions_Bascule`, n° 155 `AscenseursCabines_Essais` ; `ClientLumiereCasino` (n° 37 : zone des transits) et `AscenseursCabines_Bascule` (n° 149) réexportés ; `AscenseursTeleport` **désactivé**, source inchangée (`eb58b3b3`) ; archives `*_AvantJ2` (3) ; vérifiés identiques à Studio (taille, sauts de ligne, FNV-1a 32 bits exact) | Ascenseurs collectifs J2 | 493 |
| 16/12/2026 | Ascenseurs, étape J3 (D-78) : `ClientAscenseursCabines` (n° 153 : tableau mural du joueur, panneau à l'écran, portes animées, indicateurs, sons, vibration ; K-52 à K-54 ; correctifs des portes), `AscenseursCabines` (n° 150 : K-55, portes par `PortesT`, annulation d'arrivée), `Ordonnanceur` (n° 151), `AscenseursConfig` (n° 152 : sons, anti-blocage), `GestionLumieres` (n° 25 : lumière prioritaire, K-54), `AscenseursCabines_Bascule` (n° 149) et `AscenseursCabines_Essais` (n° 155 : T17 à T19) réexportés ; `ClientLumiereCasino` et `AscenseursCabinesVisibilite` inchangés ; archives `*_AvantJ3` (6) ; vérifiés identiques à Studio (taille, sauts de ligne, FNV-1a 32 bits exact) | Ascenseurs J3 | 508 |
| 16/12/2026 | Ascenseurs, étape J4 (D-79, sur le PC) : `AscenseursCabines` (n° 150 : messages d'accès en français, « retour au hall ») et `ClientAscenseursCabines` (n° 153 : contraste de l'étage choisi, textes agrandis, rappel de destination au toucher, interfaces du casino rangées puis rendues, souris libérée en première personne, K-58) réexportés ; archives `AscenseursCabines_AvantJ4` et `ClientAscenseursCabines_AvantJ4` (identiques aux exports de la version 508) ; vérifiés identiques à Studio (taille, sauts de ligne, FNV-1a). Conflit Git avec les exports du Mac résolu le 16/12/2026 : numérotation du Mac conservée (n° 145 à 155) | Ascenseurs J4 | 515 |
| 16/12/2026 | Dernière intervention sur le hall (D-80, sur le PC) : `AscenseursCabines` (n° 150 : K-59, un seul bandeau de refus, niveau requis dans le message de l'ascenseur) et `AscenseursCabines_Bascule` (n° 149 : K-60, attribut `AscenseursSysteme` réglé par la bascule) réexportés ; archives `AscenseursCabines_AvantK59` (`0b333413`) et `AscenseursCabines_Bascule_AvantK60` (`52257f25`) ; vérifiés identiques à Studio (taille, sauts de ligne, FNV-1a). **Harmonisation** : la colonne « Lignes » compte les sauts de ligne (LF) ; 17 lignes de cet index et 3 entrées du manifeste, exportées du 13 au 15/12/2026 avec un décodeur qui comptait « sauts de ligne + 1 », sont ramenées à cette convention (tailles et empreintes inchangées, fichiers identiques) | K-59, K-60 ; nettoyage après la fusion Git | 517 |

## Résumé

| Élément | Valeur |
|---|---|
| Mise à jour du 13/12/2026 | **135** fichiers : **131** présents dans Studio (les 126 ci-dessous + 5 modules de l'étape 6, vérifiés identiques : taille, lignes, FNV-1a) et 4 historiques. Les chiffres de lignes et d'octets ci-dessous datent du 10/12/2026 et n'incluent pas ces 5 modules (36 112 octets, 777 lignes) |
| Scripts exportés (10/12/2026) | **130** fichiers : **126** présents dans Studio (116 scripts actifs d'origine + `AzureNetworkLogique` + 5 modules serveur d'Azure Network, chargés mais **jeu invisible** tant que `STATUT ~= "actif"`, + 4 modules de test dans `ServerStorage.AzureNetworkDev`) et **4** fichiers historiques (n° 118, 119, 122, 123) |
| Lignes de code | 35 250 (dont 33 960 pour les 126 scripts présents dans Studio) |
| Taille totale | 1 710 293 octets (dont 1 654 506 pour les 126 scripts présents dans Studio) |
| Vérification | **126 / 126** scripts présents dans Studio identiques (10/12/2026, version 396), aucun script actif non exporté ; les 4 fichiers historiques sont identiques à leurs archives `*_AvantEtape4` (taille en octets, nombre de lignes, empreinte FNV-1a 32 bits calculée dans Studio puis sur les fichiers) |
| Données personnelles, secrets | Aucun trouvé (voir [README](README.md#contrôle-de-confidentialité)) |


## Scripts serveur (`Script`, `.server.luau`) — 24

| N° | Emplacement dans Studio | Fichier | Lignes | Octets | Empreinte |
|---|---|---|---|---|---|
| 1 | `ServerScriptService.TaillePersonnages` | [ServerScriptService/TaillePersonnages.server.luau](ServerScriptService/TaillePersonnages.server.luau) | 19 | 841 | `3d42933b` |
| 2 | `ServerScriptService.InitLumieres` | [ServerScriptService/InitLumieres.server.luau](ServerScriptService/InitLumieres.server.luau) | 11 | 494 | `79638748` |
| 3 | `ServerScriptService.JeuxArcade` | [ServerScriptService/JeuxArcade.server.luau](ServerScriptService/JeuxArcade.server.luau) | 822 | 34229 | `36648c1c` |
| 4 | `ServerScriptService.EconomieServeur` | [ServerScriptService/EconomieServeur.server.luau](ServerScriptService/EconomieServeur.server.luau) | 31 | 1675 | `d50b8f3c` |
| 5 | `ServerScriptService.EconomieAPI` | [ServerScriptService/EconomieAPI.server.luau](ServerScriptService/EconomieAPI.server.luau) | 83 | 3574 | `1d965957` |
| 6 | `ServerScriptService.DJServeur` | [ServerScriptService/DJServeur.server.luau](ServerScriptService/DJServeur.server.luau) | 60 | 2361 | `1e8d2a40` |
| 7 | `ServerScriptService.JeuxCartes` | [ServerScriptService/JeuxCartes.server.luau](ServerScriptService/JeuxCartes.server.luau) | 398 | 16902 | `0ef25e44` |
| 8 | `ServerScriptService.CycleJourNuit` | [ServerScriptService/CycleJourNuit.server.luau](ServerScriptService/CycleJourNuit.server.luau) | 44 | 1759 | `68b9e5d1` |
| 9 | `ServerScriptService.JardinJeux` | [ServerScriptService/JardinJeux.server.luau](ServerScriptService/JardinJeux.server.luau) | 163 | 7196 | `0d5f3d89` |
| 10 | `ServerScriptService.AnalyseEconomie` | [ServerScriptService/AnalyseEconomie.server.luau](ServerScriptService/AnalyseEconomie.server.luau) | 34 | 1913 | `a448dbc3` |
| 11 | `ServerScriptService.BadgesJoueurs` | [ServerScriptService/BadgesJoueurs.server.luau](ServerScriptService/BadgesJoueurs.server.luau) | 73 | 4635 | `97cfded0` |
| 12 | `ServerScriptService.PodiumsClassements` | [ServerScriptService/PodiumsClassements.server.luau](ServerScriptService/PodiumsClassements.server.luau) | 63 | 3128 | `cb7fb8b9` |
| 13 | `ServerScriptService.JeuxDefis` | [ServerScriptService/JeuxDefis/init.server.luau](ServerScriptService/JeuxDefis/init.server.luau) | 1012 | 43161 | `a4d05707` |
| 14 | `ServerScriptService.VaultAcces` | [ServerScriptService/VaultAcces.server.luau](ServerScriptService/VaultAcces.server.luau) | 65 | 3596 | `84bddbf2` |
| 15 | `ServerScriptService.BoutiquePNJ` | [ServerScriptService/BoutiquePNJ.server.luau](ServerScriptService/BoutiquePNJ.server.luau) | 37 | 1991 | `da5ad423` |
| 16 | `ServerScriptService.PalaceAcces` | [ServerScriptService/PalaceAcces.server.luau](ServerScriptService/PalaceAcces.server.luau) | 57 | 3601 | `253424b4` |
| 17 | `ServerScriptService.AscenseursTeleport` *(désactivé depuis le 16/12/2026, J2 D-77 : remplacé par `AscenseursCabines` ; source inchangée ; réactivé par `AscenseursCabines_Bascule.retirer()`)* | [ServerScriptService/AscenseursTeleport.server.luau](ServerScriptService/AscenseursTeleport.server.luau) | 92 | 4592 | `eb58b3b3` |
| 18 | `ServerScriptService.LoungeVIP` | [ServerScriptService/LoungeVIP.server.luau](ServerScriptService/LoungeVIP.server.luau) | 87 | 4143 | `582d76c0` |
| 19 | `ServerScriptService.Compagnons` | [ServerScriptService/Compagnons.server.luau](ServerScriptService/Compagnons.server.luau) | 464 | 25432 | `99c8f382` |
| 20 | `ServerScriptService.MurCompagnons` | [ServerScriptService/MurCompagnons.server.luau](ServerScriptService/MurCompagnons.server.luau) | 57 | 3340 | `c8ea4748` |
| 21 | `ServerScriptService.Titres` | [ServerScriptService/Titres.server.luau](ServerScriptService/Titres.server.luau) | 131 | 6272 | `25764be8` |
| 22 | `ServerScriptService.CartesMulti` | [ServerScriptService/CartesMulti/init.server.luau](ServerScriptService/CartesMulti/init.server.luau) | 741 | 34529 | `4a34ab57` |
| 23 | `ServerScriptService.AilePrestigeJeux` | [ServerScriptService/AilePrestigeJeux/init.server.luau](ServerScriptService/AilePrestigeJeux/init.server.luau) | 707 | 35272 | `d3e30405` |
| 24 | `ServerScriptService.AccesAilePrestige` | [ServerScriptService/AccesAilePrestige.server.luau](ServerScriptService/AccesAilePrestige.server.luau) | 150 | 6704 | `51c9f9ec` |

## Scripts client (`LocalScript`, `.client.luau`) — 37

| N° | Emplacement dans Studio | Fichier | Lignes | Octets | Empreinte |
|---|---|---|---|---|---|
| 25 | `StarterPlayer.StarterPlayerScripts.GestionLumieres` *(modifié le 16/12/2026, J3 D-78 : une lumière marquée `Prioritaire` passe en tête, K-54)* | [StarterPlayer/StarterPlayerScripts/GestionLumieres.client.luau](StarterPlayer/StarterPlayerScripts/GestionLumieres.client.luau) | 49 | 2179 | `fff902ba` |
| 26 | `StarterPlayer.StarterPlayerScripts.ClientArcade` | [StarterPlayer/StarterPlayerScripts/ClientArcade.client.luau](StarterPlayer/StarterPlayerScripts/ClientArcade.client.luau) | 477 | 26423 | `c73446ff` |
| 27 | `StarterPlayer.StarterPlayerScripts.ClientEconomie` | [StarterPlayer/StarterPlayerScripts/ClientEconomie.client.luau](StarterPlayer/StarterPlayerScripts/ClientEconomie.client.luau) | 425 | 28753 | `4a22c419` |
| 28 | `StarterPlayer.StarterPlayerScripts.ClientDJ` | [StarterPlayer/StarterPlayerScripts/ClientDJ.client.luau](StarterPlayer/StarterPlayerScripts/ClientDJ.client.luau) | 64 | 2937 | `2704dafc` |
| 29 | `StarterPlayer.StarterPlayerScripts.ClientCartes` | [StarterPlayer/StarterPlayerScripts/ClientCartes.client.luau](StarterPlayer/StarterPlayerScripts/ClientCartes.client.luau) | 411 | 26666 | `b75d40f6` |
| 30 | `StarterPlayer.StarterPlayerScripts.ClientFeux` | [StarterPlayer/StarterPlayerScripts/ClientFeux.client.luau](StarterPlayer/StarterPlayerScripts/ClientFeux.client.luau) | 39 | 1603 | `2419995c` |
| 31 | `StarterPlayer.StarterPlayerScripts.ClientNeons` | [StarterPlayer/StarterPlayerScripts/ClientNeons.client.luau](StarterPlayer/StarterPlayerScripts/ClientNeons.client.luau) | 17 | 899 | `ba823301` |
| 32 | `StarterPlayer.StarterPlayerScripts.ClientVegas` | [StarterPlayer/StarterPlayerScripts/ClientVegas.client.luau](StarterPlayer/StarterPlayerScripts/ClientVegas.client.luau) | 45 | 1817 | `81e4a990` |
| 33 | `StarterPlayer.StarterPlayerScripts.ClientJardin` | [StarterPlayer/StarterPlayerScripts/ClientJardin.client.luau](StarterPlayer/StarterPlayerScripts/ClientJardin.client.luau) | 44 | 2311 | `e7ebea56` |
| 34 | `StarterPlayer.StarterPlayerScripts.ClientEntree` | [StarterPlayer/StarterPlayerScripts/ClientEntree.client.luau](StarterPlayer/StarterPlayerScripts/ClientEntree.client.luau) | 36 | 1632 | `6c57ad12` |
| 35 | `StarterPlayer.StarterPlayerScripts.ClientEvenements` | [StarterPlayer/StarterPlayerScripts/ClientEvenements.client.luau](StarterPlayer/StarterPlayerScripts/ClientEvenements.client.luau) | 116 | 10273 | `55954767` |
| 36 | `StarterPlayer.StarterPlayerScripts.ClientGains` | [StarterPlayer/StarterPlayerScripts/ClientGains.client.luau](StarterPlayer/StarterPlayerScripts/ClientGains.client.luau) | 28 | 2079 | `bc5f04c4` |
| 37 | `StarterPlayer.StarterPlayerScripts.ClientLumiereCasino` *(modifié le 16/12/2026, J2 D-77 : la zone des cabines de transit garde l'ambiance intérieure ; archive `ClientLumiereCasino_AvantJ2`, `5d8fea85`)* | [StarterPlayer/StarterPlayerScripts/ClientLumiereCasino.client.luau](StarterPlayer/StarterPlayerScripts/ClientLumiereCasino.client.luau) | 42 | 2445 | `9c5149a0` |
| 38 | `StarterPlayer.StarterPlayerScripts.ClientAnalyse` | [StarterPlayer/StarterPlayerScripts/ClientAnalyse.client.luau](StarterPlayer/StarterPlayerScripts/ClientAnalyse.client.luau) | 53 | 3985 | `69850b50` |
| 39 | `StarterPlayer.StarterPlayerScripts.ClientNiveau` | [StarterPlayer/StarterPlayerScripts/ClientNiveau.client.luau](StarterPlayer/StarterPlayerScripts/ClientNiveau.client.luau) | 38 | 2681 | `340fd5cb` |
| 40 | `StarterPlayer.StarterPlayerScripts.ClientHud` | [StarterPlayer/StarterPlayerScripts/ClientHud.client.luau](StarterPlayer/StarterPlayerScripts/ClientHud.client.luau) | 199 | 13558 | `429540fd` |
| 41 | `StarterPlayer.StarterPlayerScripts.ClientMissions` | [StarterPlayer/StarterPlayerScripts/ClientMissions.client.luau](StarterPlayer/StarterPlayerScripts/ClientMissions.client.luau) | 219 | 13949 | `c38bd08c` |
| 42 | `StarterPlayer.StarterPlayerScripts.ClientEmotes` | [StarterPlayer/StarterPlayerScripts/ClientEmotes.client.luau](StarterPlayer/StarterPlayerScripts/ClientEmotes.client.luau) | 24 | 1112 | `970cdc4e` |
| 43 | `StarterPlayer.StarterPlayerScripts.ClientClassements` | [StarterPlayer/StarterPlayerScripts/ClientClassements.client.luau](StarterPlayer/StarterPlayerScripts/ClientClassements.client.luau) | 89 | 7166 | `8c432ea2` |
| 44 | `StarterPlayer.StarterPlayerScripts.ClientZones` | [StarterPlayer/StarterPlayerScripts/ClientZones.client.luau](StarterPlayer/StarterPlayerScripts/ClientZones.client.luau) | 219 | 13754 | `de728334` |
| 45 | `StarterPlayer.StarterPlayerScripts.ClientDefis` | [StarterPlayer/StarterPlayerScripts/ClientDefis.client.luau](StarterPlayer/StarterPlayerScripts/ClientDefis.client.luau) | 1138 | 74574 | `3e8c6dd2` |
| 46 | `StarterPlayer.StarterPlayerScripts.ClientRebirth` | [StarterPlayer/StarterPlayerScripts/ClientRebirth.client.luau](StarterPlayer/StarterPlayerScripts/ClientRebirth.client.luau) | 91 | 8087 | `40d1d3f9` |
| 47 | `StarterPlayer.StarterPlayerScripts.ClientVault` | [StarterPlayer/StarterPlayerScripts/ClientVault.client.luau](StarterPlayer/StarterPlayerScripts/ClientVault.client.luau) | 20 | 1903 | `16e77454` |
| 48 | `StarterPlayer.StarterPlayerScripts.ClientBoutiquePNJ` | [StarterPlayer/StarterPlayerScripts/ClientBoutiquePNJ.client.luau](StarterPlayer/StarterPlayerScripts/ClientBoutiquePNJ.client.luau) | 12 | 643 | `aed15572` |
| 49 | `StarterPlayer.StarterPlayerScripts.ClientPremierePersonne` | [StarterPlayer/StarterPlayerScripts/ClientPremierePersonne.client.luau](StarterPlayer/StarterPlayerScripts/ClientPremierePersonne.client.luau) | 51 | 2980 | `12a9ae94` |
| 50 | `StarterPlayer.StarterPlayerScripts.ClientAscenseurs` | [StarterPlayer/StarterPlayerScripts/ClientAscenseurs.client.luau](StarterPlayer/StarterPlayerScripts/ClientAscenseurs.client.luau) | 59 | 4936 | `e0a01934` |
| 51 | `StarterPlayer.StarterPlayerScripts.ClientCompagnons` | [StarterPlayer/StarterPlayerScripts/ClientCompagnons.client.luau](StarterPlayer/StarterPlayerScripts/ClientCompagnons.client.luau) | 755 | 55679 | `06de10d9` |
| 52 | `StarterPlayer.StarterPlayerScripts.ClientSignauxHud` | [StarterPlayer/StarterPlayerScripts/ClientSignauxHud.client.luau](StarterPlayer/StarterPlayerScripts/ClientSignauxHud.client.luau) | 17 | 1152 | `90d29872` |
| 53 | `StarterPlayer.StarterPlayerScripts.ClientTitres` | [StarterPlayer/StarterPlayerScripts/ClientTitres.client.luau](StarterPlayer/StarterPlayerScripts/ClientTitres.client.luau) | 154 | 10789 | `4ebb372f` |
| 54 | `StarterPlayer.StarterPlayerScripts.ClientCartesMulti` | [StarterPlayer/StarterPlayerScripts/ClientCartesMulti.client.luau](StarterPlayer/StarterPlayerScripts/ClientCartesMulti.client.luau) | 725 | 42580 | `97b7b6e8` |
| 55 | `StarterPlayer.StarterPlayerScripts.ClientSalonRubis` | [StarterPlayer/StarterPlayerScripts/ClientSalonRubis.client.luau](StarterPlayer/StarterPlayerScripts/ClientSalonRubis.client.luau) | 131 | 5535 | `29e86535` |
| 56 | `StarterPlayer.StarterPlayerScripts.ClientAilePrestigeJeux` | [StarterPlayer/StarterPlayerScripts/ClientAilePrestigeJeux.client.luau](StarterPlayer/StarterPlayerScripts/ClientAilePrestigeJeux.client.luau) | 1360 | 75602 | `c33fdf80` |
| 57 | `StarterPlayer.StarterPlayerScripts.ClientSanctuaireRubis` | [StarterPlayer/StarterPlayerScripts/ClientSanctuaireRubis.client.luau](StarterPlayer/StarterPlayerScripts/ClientSanctuaireRubis.client.luau) | 361 | 17069 | `3599a05e` |
| 58 | `StarterPlayer.StarterPlayerScripts.ClientAuraRubis` | [StarterPlayer/StarterPlayerScripts/ClientAuraRubis.client.luau](StarterPlayer/StarterPlayerScripts/ClientAuraRubis.client.luau) | 32 | 1476 | `a786f716` |
| 59 | `StarterPlayer.StarterPlayerScripts.ClientSalonSaphir` | [StarterPlayer/StarterPlayerScripts/ClientSalonSaphir.client.luau](StarterPlayer/StarterPlayerScripts/ClientSalonSaphir.client.luau) | 232 | 9432 | `8ddf0b0c` |
| 60 | `StarterPlayer.StarterPlayerScripts.ClientAccesAile` | [StarterPlayer/StarterPlayerScripts/ClientAccesAile.client.luau](StarterPlayer/StarterPlayerScripts/ClientAccesAile.client.luau) | 109 | 3739 | `c9cb4614` |
| 61 | `StarterPlayer.StarterPlayerScripts.ClientRendement` | [StarterPlayer/StarterPlayerScripts/ClientRendement.client.luau](StarterPlayer/StarterPlayerScripts/ClientRendement.client.luau) | 130 | 7260 | `162b13cb` |

## ModuleScripts serveur (`.luau`, dans ServerScriptService) — 28

| N° | Emplacement dans Studio | Fichier | Lignes | Octets | Empreinte |
|---|---|---|---|---|---|
| 62 | `ServerScriptService.Recompenses` | [ServerScriptService/Recompenses.luau](ServerScriptService/Recompenses.luau) | 239 | 10324 | `6c30a760` |
| 63 | `ServerScriptService.Profils` | [ServerScriptService/Profils.luau](ServerScriptService/Profils.luau) | 223 | 8873 | `bf884149` |
| 64 | `ServerScriptService.Portefeuille` | [ServerScriptService/Portefeuille.luau](ServerScriptService/Portefeuille.luau) | 112 | 4788 | `00b01d18` |
| 65 | `ServerScriptService.Progression` | [ServerScriptService/Progression.luau](ServerScriptService/Progression.luau) | 64 | 2566 | `2c0ba736` |
| 66 | `ServerScriptService.Quotidien` | [ServerScriptService/Quotidien.luau](ServerScriptService/Quotidien.luau) | 97 | 4392 | `797fcce1` |
| 67 | `ServerScriptService.Boutique` | [ServerScriptService/Boutique.luau](ServerScriptService/Boutique.luau) | 69 | 2452 | `2a4c93e1` |
| 68 | `ServerScriptService.Cosmetiques` | [ServerScriptService/Cosmetiques.luau](ServerScriptService/Cosmetiques.luau) | 204 | 9901 | `5ac6b784` |
| 69 | `ServerScriptService.CartesRegles` | [ServerScriptService/CartesRegles.luau](ServerScriptService/CartesRegles.luau) | 483 | 17956 | `82e67482` |
| 70 | `ServerScriptService.Statistiques` | [ServerScriptService/Statistiques.luau](ServerScriptService/Statistiques.luau) | 146 | 5697 | `56ca40a3` |
| 71 | `ServerScriptService.JournalEconomie` | [ServerScriptService/JournalEconomie.luau](ServerScriptService/JournalEconomie.luau) | 85 | 3055 | `0e25946d` |
| 72 | `ServerScriptService.Missions` | [ServerScriptService/Missions.luau](ServerScriptService/Missions.luau) | 242 | 10176 | `914b9228` |
| 73 | `ServerScriptService.EffetsTemporaires` | [ServerScriptService/EffetsTemporaires.luau](ServerScriptService/EffetsTemporaires.luau) | 81 | 4382 | `e3d512f6` |
| 74 | `ServerScriptService.Classements` | [ServerScriptService/Classements.luau](ServerScriptService/Classements.luau) | 171 | 6871 | `ba5bebe5` |
| 75 | `ServerScriptService.Zones` | [ServerScriptService/Zones.luau](ServerScriptService/Zones.luau) | 183 | 7435 | `a6de1175` |
| 76 | `ServerScriptService.JeuxDefis.CreditRush` | [ServerScriptService/JeuxDefis/CreditRush.luau](ServerScriptService/JeuxDefis/CreditRush.luau) | 59 | 2045 | `f2e6b591` |
| 77 | `ServerScriptService.Prestige` | [ServerScriptService/Prestige.luau](ServerScriptService/Prestige.luau) | 96 | 4544 | `8d0aacff` |
| 78 | `ServerScriptService.Evenements` | [ServerScriptService/Evenements.luau](ServerScriptService/Evenements.luau) | 191 | 8877 | `7ad11352` |
| 79 | `ServerScriptService.CartesMulti.Jeux.huit_americain` | [ServerScriptService/CartesMulti/Jeux/huit_americain.luau](ServerScriptService/CartesMulti/Jeux/huit_americain.luau) | 268 | 9491 | `0451d2f9` |
| 80 | `ServerScriptService.CartesMulti.Jeux.rami` | [ServerScriptService/CartesMulti/Jeux/rami.luau](ServerScriptService/CartesMulti/Jeux/rami.luau) | 318 | 12073 | `7998acba` |
| 81 | `ServerScriptService.CartesMulti.Jeux.belote` | [ServerScriptService/CartesMulti/Jeux/belote.luau](ServerScriptService/CartesMulti/Jeux/belote.luau) | 502 | 20015 | `f0ccea80` |
| 82 | `ServerScriptService.AilePrestigeJeux.DonneesAile` | [ServerScriptService/AilePrestigeJeux/DonneesAile.luau](ServerScriptService/AilePrestigeJeux/DonneesAile.luau) | 176 | 6766 | `348c78f4` |
| 83 | `ServerScriptService.AilePrestigeJeux.RubyPulse` | [ServerScriptService/AilePrestigeJeux/RubyPulse.luau](ServerScriptService/AilePrestigeJeux/RubyPulse.luau) | 334 | 11829 | `81c51e46` |
| 84 | `ServerScriptService.AilePrestigeJeux.RubyPrism` | [ServerScriptService/AilePrestigeJeux/RubyPrism/init.luau](ServerScriptService/AilePrestigeJeux/RubyPrism/init.luau) | 254 | 9072 | `511831fd` |
| 85 | `ServerScriptService.AilePrestigeJeux.RubyPrism.Generateur` | [ServerScriptService/AilePrestigeJeux/RubyPrism/Generateur.luau](ServerScriptService/AilePrestigeJeux/RubyPrism/Generateur.luau) | 322 | 12776 | `f0868c68` |
| 86 | `ServerScriptService.AilePrestigeJeux.CrimsonCode` | [ServerScriptService/AilePrestigeJeux/CrimsonCode.luau](ServerScriptService/AilePrestigeJeux/CrimsonCode.luau) | 241 | 8720 | `921d0bf0` |
| 87 | `ServerScriptService.AilePrestigeJeux.EpreuveRubis` | [ServerScriptService/AilePrestigeJeux/EpreuveRubis.luau](ServerScriptService/AilePrestigeJeux/EpreuveRubis.luau) | 275 | 10539 | `65aaa183` |
| 88 | `ServerScriptService.AilePrestigeJeux.SapphireTactics` | [ServerScriptService/AilePrestigeJeux/SapphireTactics/init.luau](ServerScriptService/AilePrestigeJeux/SapphireTactics/init.luau) | 355 | 14524 | `e473ebb2` |
| 89 | `ServerScriptService.AilePrestigeJeux.SapphireTactics.SapphireTacticsIA` | [ServerScriptService/AilePrestigeJeux/SapphireTactics/SapphireTacticsIA.luau](ServerScriptService/AilePrestigeJeux/SapphireTactics/SapphireTacticsIA.luau) | 270 | 10160 | `5d6f5950` |

## ModuleScripts partagés (`.luau`, dans ReplicatedStorage) — 27

| N° | Emplacement dans Studio | Fichier | Lignes | Octets | Empreinte |
|---|---|---|---|---|---|
| 90 | `ReplicatedStorage.CasinoConfig` | [ReplicatedStorage/CasinoConfig.luau](ReplicatedStorage/CasinoConfig.luau) | 516 | 34861 | `5c0b8baa` |
| 91 | `ReplicatedStorage.EconomieConfig` | [ReplicatedStorage/EconomieConfig.luau](ReplicatedStorage/EconomieConfig.luau) | 201 | 11604 | `86924ba2` |
| 92 | `ReplicatedStorage.SceneGeneration.SG` | [ReplicatedStorage/SceneGeneration/SG.luau](ReplicatedStorage/SceneGeneration/SG.luau) | 3505 | 137634 | `0002533f` |
| 93 | `ReplicatedStorage.AilePrestige.RubyPulseConfig` | [ReplicatedStorage/AilePrestige/RubyPulseConfig.luau](ReplicatedStorage/AilePrestige/RubyPulseConfig.luau) | 121 | 5980 | `439600f5` |
| 94 | `ReplicatedStorage.AilePrestige.InterfaceLuxe` | [ReplicatedStorage/AilePrestige/InterfaceLuxe.luau](ReplicatedStorage/AilePrestige/InterfaceLuxe.luau) | 148 | 7134 | `d1926ef2` |
| 95 | `ReplicatedStorage.AilePrestige.RubyPulseClient` | [ReplicatedStorage/AilePrestige/RubyPulseClient.luau](ReplicatedStorage/AilePrestige/RubyPulseClient.luau) | 711 | 33834 | `b6d2efad` |
| 96 | `ReplicatedStorage.AilePrestige.RubyPrismLogique` | [ReplicatedStorage/AilePrestige/RubyPrismLogique.luau](ReplicatedStorage/AilePrestige/RubyPrismLogique.luau) | 135 | 4411 | `47d2fc99` |
| 97 | `ReplicatedStorage.AilePrestige.RubyPrismConfig` | [ReplicatedStorage/AilePrestige/RubyPrismConfig.luau](ReplicatedStorage/AilePrestige/RubyPrismConfig.luau) | 119 | 6161 | `cb5268e7` |
| 98 | `ReplicatedStorage.AilePrestige.RubyPrismClient` | [ReplicatedStorage/AilePrestige/RubyPrismClient.luau](ReplicatedStorage/AilePrestige/RubyPrismClient.luau) | 1194 | 59109 | `63530e26` |
| 99 | `ReplicatedStorage.AilePrestige.CrimsonCodeConfig` | [ReplicatedStorage/AilePrestige/CrimsonCodeConfig.luau](ReplicatedStorage/AilePrestige/CrimsonCodeConfig.luau) | 134 | 6158 | `72f163d1` |
| 100 | `ReplicatedStorage.AilePrestige.CrimsonCodeLogique` | [ReplicatedStorage/AilePrestige/CrimsonCodeLogique.luau](ReplicatedStorage/AilePrestige/CrimsonCodeLogique.luau) | 189 | 8671 | `52cf054f` |
| 101 | `ReplicatedStorage.AilePrestige.CrimsonCodeClient` | [ReplicatedStorage/AilePrestige/CrimsonCodeClient.luau](ReplicatedStorage/AilePrestige/CrimsonCodeClient.luau) | 1231 | 58962 | `851d0226` |
| 102 | `ReplicatedStorage.AilePrestige.EpreuveRubisConfig` | [ReplicatedStorage/AilePrestige/EpreuveRubisConfig.luau](ReplicatedStorage/AilePrestige/EpreuveRubisConfig.luau) | 111 | 5363 | `c411f022` |
| 103 | `ReplicatedStorage.AilePrestige.EpreuveRubisClient` | [ReplicatedStorage/AilePrestige/EpreuveRubisClient.luau](ReplicatedStorage/AilePrestige/EpreuveRubisClient.luau) | 696 | 37421 | `6b5244f4` |
| 104 | `ReplicatedStorage.AilePrestige.SapphireTacticsConfig` | [ReplicatedStorage/AilePrestige/SapphireTacticsConfig.luau](ReplicatedStorage/AilePrestige/SapphireTacticsConfig.luau) | 184 | 13758 | `9216e983` |
| 105 | `ReplicatedStorage.AilePrestige.AzureNetworkConfig` | [ReplicatedStorage/AilePrestige/AzureNetworkConfig.luau](ReplicatedStorage/AilePrestige/AzureNetworkConfig.luau) | 162 | 10464 | `f32dbd04` |
| 106 | `ReplicatedStorage.AilePrestige.SapphireControlConfig` | [ReplicatedStorage/AilePrestige/SapphireControlConfig.luau](ReplicatedStorage/AilePrestige/SapphireControlConfig.luau) | 31 | 1650 | `cc6cc5ff` |
| 107 | `ReplicatedStorage.AilePrestige.EpreuveSaphirConfig` | [ReplicatedStorage/AilePrestige/EpreuveSaphirConfig.luau](ReplicatedStorage/AilePrestige/EpreuveSaphirConfig.luau) | 33 | 1577 | `d00692c0` |
| 108 | `ReplicatedStorage.AilePrestige.SapphireTacticsRegles` | [ReplicatedStorage/AilePrestige/SapphireTacticsRegles.luau](ReplicatedStorage/AilePrestige/SapphireTacticsRegles.luau) | 525 | 21453 | `c78d00fa` |
| 109 | `ReplicatedStorage.AilePrestige.SapphireTacticsClient` | [ReplicatedStorage/AilePrestige/SapphireTacticsClient/init.luau](ReplicatedStorage/AilePrestige/SapphireTacticsClient/init.luau) | 874 | 39689 | `5c34afcb` |
| 110 | `ReplicatedStorage.AilePrestige.SapphireTacticsClient.Figurines` | [ReplicatedStorage/AilePrestige/SapphireTacticsClient/Figurines.luau](ReplicatedStorage/AilePrestige/SapphireTacticsClient/Figurines.luau) | 217 | 10957 | `5ecd0481` |
| 111 | `ReplicatedStorage.AilePrestige.SapphireTacticsClient.Monde` | [ReplicatedStorage/AilePrestige/SapphireTacticsClient/Monde.luau](ReplicatedStorage/AilePrestige/SapphireTacticsClient/Monde.luau) | 393 | 22238 | `ca12157c` |
| 112 | `ReplicatedStorage.AilePrestige.SapphireTacticsClient.Interface` | [ReplicatedStorage/AilePrestige/SapphireTacticsClient/Interface.luau](ReplicatedStorage/AilePrestige/SapphireTacticsClient/Interface.luau) | 455 | 28072 | `dfa73b46` |
| 113 | `ReplicatedStorage.AilePrestige.SapphireTacticsClient.Animations` | [ReplicatedStorage/AilePrestige/SapphireTacticsClient/Animations.luau](ReplicatedStorage/AilePrestige/SapphireTacticsClient/Animations.luau) | 290 | 12707 | `23387e3f` |
| 114 | `ReplicatedStorage.AilePrestige.Salons.Rubis` | [ReplicatedStorage/AilePrestige/Salons/Rubis.luau](ReplicatedStorage/AilePrestige/Salons/Rubis.luau) | 28 | 1494 | `7e4e767c` |
| 115 | `ReplicatedStorage.AilePrestige.Salons.Saphir` | [ReplicatedStorage/AilePrestige/Salons/Saphir.luau](ReplicatedStorage/AilePrestige/Salons/Saphir.luau) | 31 | 1931 | `e066c73e` |
| 116 | `ReplicatedStorage.AilePrestige.Salons.Registre` | [ReplicatedStorage/AilePrestige/Salons/Registre.luau](ReplicatedStorage/AilePrestige/Salons/Registre.luau) | 113 | 5252 | `422372b9` |

## Azure Network, en développement (ajouts du 09 et du 10/12/2026)

Depuis l'étape 4 (10/12/2026), le module serveur `AilePrestigeJeux.AzureNetwork` et ses 4 enfants sont **chargés** par le moteur de l'Aile, avec `AzureNetworkLogique`. Le jeu reste **invisible** : tant que `AzureNetworkConfig.STATUT ~= "actif"`, il ne se branche à aucune borne et ne génère aucune carte (seule exception : Studio, avec l'attribut `AzureNetworkTest = true` sur `Workspace`). Les modules de test restent dans `ServerStorage.AzureNetworkDev` (jamais exécuté).

Les fichiers n° 118, 119, 122 et 123 sont **historiques** : versions de l'étape 3, conservées à leur ancien emplacement après le déplacement des modules. Les versions en service sont les n° 127 à 130.

| N° | Script (Studio) | Fichier | Lignes | Octets | FNV-1a |
|---|---|---|---|---|---|
| 117 | `ReplicatedStorage.AilePrestige.AzureNetworkLogique` | [ReplicatedStorage/AilePrestige/AzureNetworkLogique.luau](ReplicatedStorage/AilePrestige/AzureNetworkLogique.luau) | 375 | 15052 | `d6e842b9` |
| 118 | *(historique)* `ServerStorage.AzureNetworkDev.Solveur` | [ServerStorage/AzureNetworkDev/Solveur.luau](ServerStorage/AzureNetworkDev/Solveur.luau) | 342 | 12995 | `9e5da266` |
| 119 | *(historique)* `ServerStorage.AzureNetworkDev.Generateur` | [ServerStorage/AzureNetworkDev/Generateur.luau](ServerStorage/AzureNetworkDev/Generateur.luau) | 434 | 19769 | `f8e43c15` |
| 120 | `ServerStorage.AzureNetworkDev.TestsAzureNetwork` | [ServerStorage/AzureNetworkDev/TestsAzureNetwork.luau](ServerStorage/AzureNetworkDev/TestsAzureNetwork.luau) | 336 | 16327 | `138d7540` |
| 121 | `ServerStorage.AzureNetworkDev.CampagneAzureNetwork` | [ServerStorage/AzureNetworkDev/CampagneAzureNetwork.luau](ServerStorage/AzureNetworkDev/CampagneAzureNetwork.luau) | 115 | 5134 | `e0497ac6` |
| 122 | *(historique)* `ServerStorage.AzureNetworkDev.Avaries` | [ServerStorage/AzureNetworkDev/Avaries.luau](ServerStorage/AzureNetworkDev/Avaries.luau) | 322 | 14525 | `ddb5887e` |
| 123 | *(historique)* `ServerStorage.AzureNetworkDev.Partie` | [ServerStorage/AzureNetworkDev/Partie.luau](ServerStorage/AzureNetworkDev/Partie.luau) | 192 | 8498 | `eb565295` |
| 124 | `ServerStorage.AzureNetworkDev.TestsHyper` | [ServerStorage/AzureNetworkDev/TestsHyper.luau](ServerStorage/AzureNetworkDev/TestsHyper.luau) | 259 | 14629 | `d4aafdc8` |
| 125 | `ServerStorage.AzureNetworkDev.CampagneHyper` | [ServerStorage/AzureNetworkDev/CampagneHyper.luau](ServerStorage/AzureNetworkDev/CampagneHyper.luau) | 134 | 5983 | `f0e77261` |
| 126 | `ServerScriptService.AilePrestigeJeux.AzureNetwork` | [ServerScriptService/AilePrestigeJeux/AzureNetwork/init.luau](ServerScriptService/AilePrestigeJeux/AzureNetwork/init.luau) | 357 | 16422 | `3b7126ad` |
| 127 | `ServerScriptService.AilePrestigeJeux.AzureNetwork.Solveur` | [ServerScriptService/AilePrestigeJeux/AzureNetwork/Solveur.luau](ServerScriptService/AilePrestigeJeux/AzureNetwork/Solveur.luau) | 347 | 13401 | `3f080c9d` |
| 128 | `ServerScriptService.AilePrestigeJeux.AzureNetwork.Generateur` | [ServerScriptService/AilePrestigeJeux/AzureNetwork/Generateur.luau](ServerScriptService/AilePrestigeJeux/AzureNetwork/Generateur.luau) | 434 | 19769 | `f8e43c15` |
| 129 | `ServerScriptService.AilePrestigeJeux.AzureNetwork.Avaries` | [ServerScriptService/AilePrestigeJeux/AzureNetwork/Avaries.luau](ServerScriptService/AilePrestigeJeux/AzureNetwork/Avaries.luau) | 337 | 15632 | `f2b71a59` |
| 130 | `ServerScriptService.AilePrestigeJeux.AzureNetwork.Partie` | [ServerScriptService/AilePrestigeJeux/AzureNetwork/Partie.luau](ServerScriptService/AilePrestigeJeux/AzureNetwork/Partie.luau) | 219 | 9916 | `62b034d9` |
| 131 | `ReplicatedStorage.AilePrestige.AzureNetworkClient` | [ReplicatedStorage/AilePrestige/AzureNetworkClient/init.luau](ReplicatedStorage/AilePrestige/AzureNetworkClient/init.luau) | 2414 | 119682 | `bb707477` |
| 132 | `ReplicatedStorage.AilePrestige.AzureNetworkClient.Monde` | [ReplicatedStorage/AilePrestige/AzureNetworkClient/Monde.luau](ReplicatedStorage/AilePrestige/AzureNetworkClient/Monde.luau) | 534 | 26956 | `fdf0470f` |
| 133 | `ReplicatedStorage.AilePrestige.AzureNetworkClient.Flux` | [ReplicatedStorage/AilePrestige/AzureNetworkClient/Flux.luau](ReplicatedStorage/AilePrestige/AzureNetworkClient/Flux.luau) | 171 | 8611 | `e8d22a28` |
| 134 | `ServerStorage.AzureNetworkDev.ModelesAzureNetwork` | [ServerStorage/AzureNetworkDev/ModelesAzureNetwork.luau](ServerStorage/AzureNetworkDev/ModelesAzureNetwork.luau) | 115 | 5078 | `aa82dcf7` |
| 135 | `ServerStorage.AzureNetworkDev.MaquetteAzureNetwork` | [ServerStorage/AzureNetworkDev/MaquetteAzureNetwork.luau](ServerStorage/AzureNetworkDev/MaquetteAzureNetwork.luau) | 84 | 3468 | `5f40e434` |
| 136 | `ReplicatedStorage.AilePrestige.AzureNetworkClient.Interface` *(nouveau, étape 7c)* | [ReplicatedStorage/AilePrestige/AzureNetworkClient/Interface.luau](ReplicatedStorage/AilePrestige/AzureNetworkClient/Interface.luau) | 973 | 59586 | `29fd080a` |
| 137 | `ServerScriptService.ModeTestStudio` *(nouveau, 14/12/2026 : mode test personnel, Studio uniquement ; ~~activé le 14/12/2026 avec l'accord du propriétaire, D-60~~ **désactivé le 15/12/2026** (`Enabled = false`, D-68), code inchangé)* | [ServerScriptService/ModeTestStudio.server.luau](ServerScriptService/ModeTestStudio.server.luau) | 182 | 10389 | `80a00f57` |
| 138 | `ReplicatedStorage.AilePrestige.ProgressionDifficultes` *(nouveau, 14/12/2026 : progression des difficultés D-58, module partagé)* | [ReplicatedStorage/AilePrestige/ProgressionDifficultes.luau](ReplicatedStorage/AilePrestige/ProgressionDifficultes.luau) | 72 | 3412 | `e555d6b1` |
| 139 | `ReplicatedStorage.AilePrestige.AzureNetworkClient.Aides` *(nouveau, 14/12/2026 : étape 7 bis, pictogrammes, badges, sélection par silhouette, bilan d'énergie ; affichage seul)* | [ReplicatedStorage/AilePrestige/AzureNetworkClient/Aides.luau](ReplicatedStorage/AilePrestige/AzureNetworkClient/Aides.luau) | 353 | 20012 | `78fced5c` |
| 140 | `ReplicatedStorage.AilePrestige.AzureNetworkClient.Tutoriel` *(nouveau, 14/12/2026 : étape 8, tutoriel interactif en 6 étapes, réseau simulé côté client, sans récompense)* | [ReplicatedStorage/AilePrestige/AzureNetworkClient/Tutoriel.luau](ReplicatedStorage/AilePrestige/AzureNetworkClient/Tutoriel.luau) | 1065 | 56293 | `2685eece` |
| 141 | `ReplicatedStorage.AilePrestige.AzureNetworkClient.Regles` *(nouveau, 14/12/2026 : étape 8, règles complètes et présentations des mécaniques avancées)* | [ReplicatedStorage/AilePrestige/AzureNetworkClient/Regles.luau](ReplicatedStorage/AilePrestige/AzureNetworkClient/Regles.luau) | 402 | 23782 | `61f8d55c` |
| 142 | `ServerStorage.HallEssai_S01_Bascule` *(nouveau, 15/12/2026 : outil de retour arrière de l'essai visuel du hall S01, D-68 ; ModuleScript dans ServerStorage, jamais exécuté par le jeu, seulement s'il est appelé à la main)* | [ServerStorage/HallEssai_S01_Bascule.luau](ServerStorage/HallEssai_S01_Bascule.luau) | 82 | 3127 | `3a2e73be` |
| 143 | `ServerStorage.HallS03_Bascule` *(nouveau, 15/12/2026 : outil de retour arrière de la section 03 du hall, D-69 ; ModuleScript dans ServerStorage, jamais exécuté par le jeu, seulement s'il est appelé à la main ; `etat`, `retirer`, `appliquer`, `modifier`, `retirerObjet`, `ajouterDans`)* | [ServerStorage/HallS03_Bascule.luau](ServerStorage/HallS03_Bascule.luau) | 210 | 7438 | `d0405253` |
| 144 | `ServerStorage.HallS03bis_Bascule` *(nouveau, 15/12/2026 : outil de retour arrière de la section 03 bis du hall, D-70 ; même interface que le n° 143 ; à retirer **avant** la section 03 ; jamais exécuté par le jeu, seulement s'il est appelé à la main)* | [ServerStorage/HallS03bis_Bascule.luau](ServerStorage/HallS03bis_Bascule.luau) | 211 | 7592 | `274e0033` |
| 145 | `ServerScriptService.SiegesHall` *(nouveau, 15/12/2026 : places assises du mobilier du hall, D-74 ; sièges étiquetés `SiegeHall`, `CanTouch = false`, invite « S'asseoir » vérifiée par le serveur)* | [ServerScriptService/SiegesHall.server.luau](ServerScriptService/SiegesHall.server.luau) | 75 | 2610 | `eab2191f` |
| 146 | `StarterPlayer.StarterPlayerScripts.SiegesHallClient` *(nouveau, 15/12/2026 : n'active l'invite que face à l'assise et si le joueur n'est pas déjà assis, D-74)* | [StarterPlayer/StarterPlayerScripts/SiegesHallClient.client.luau](StarterPlayer/StarterPlayerScripts/SiegesHallClient.client.luau) | 33 | 1346 | `01cf3467` |
| 147 | `ServerStorage.HallMobilier_Bascule` *(nouveau, 15/12/2026 : retour arrière du mobilier du hall, D-74 ; `etat`, `retirer`, `appliquer` ; à retirer **avant** la section 03 bis ; jamais exécuté par le jeu, seulement s'il est appelé à la main)* | [ServerStorage/HallMobilier_Bascule.luau](ServerStorage/HallMobilier_Bascule.luau) | 93 | 2767 | `96e66968` |
| 148 | `StarterPlayer.StarterPlayerScripts.AscenseursCabinesVisibilite` *(nouveau, 15/12/2026 : ascenseurs J1, D-76 ; chaque joueur ne voit que les cabines de son étage, masquage local, personnages dans une cabine masquée masqués aussi ; aucune collision ni règle d'accès touchée)* | [StarterPlayer/StarterPlayerScripts/AscenseursCabinesVisibilite.client.luau](StarterPlayer/StarterPlayerScripts/AscenseursCabinesVisibilite.client.luau) | 95 | 4095 | `fa24927d` |
| 149 | `ServerStorage.AscenseursCabines_Bascule` *(nouveau, 15/12/2026 : retour arrière des cabines jumelles et de transit, D-76 ; modifié le 16/12/2026, J2 D-77 : un seul système d'ascenseur actif à la fois, collision des vantaux, garde-corps K-44 ; à retirer **avant** `HallFinitions_Bascule` ; modifié le 16/12/2026, J3 D-78 : range aussi le décor J3 et remet les vantaux fermés ; modifié le 16/12/2026, D-80 : règle l'attribut `AscenseursSysteme`, K-60 ; jamais exécuté par le jeu)* | [ServerStorage/AscenseursCabines_Bascule.luau](ServerStorage/AscenseursCabines_Bascule.luau) | 139 | 5014 | `e4a84053` |
| 150 | `ServerScriptService.AscenseursCabines` *(nouveau, 16/12/2026 : ascenseurs collectifs J2, D-77 ; adaptateur serveur : portes, observation des cabines, placements, filet de sécurité à 2 Hz, invites ; ne démarre pas si `AscenseursTeleport` est actif ; passerelle `TestAscenseurs` dans Studio seulement ; modifié le 16/12/2026, J3 D-78 : portes animées par `PortesT`, K-55, annulation d'arrivée ; J4 D-79 : formulations des messages d'accès ; D-80 : un seul bandeau de refus, niveau requis dans le message, K-59)* | [ServerScriptService/AscenseursCabines/init.server.luau](ServerScriptService/AscenseursCabines/init.server.luau) | 941 | 37009 | `b187d07b` |
| 151 | `ServerScriptService.AscenseursCabines.Ordonnanceur` *(nouveau, 16/12/2026 : logique pure, sans accès au monde ; états des cabines, trajets, réserve de transits 4 à 24 ; modifié le 16/12/2026, J3 D-78 : prévisions de transit, annulation d'arrivée)* | [ServerScriptService/AscenseursCabines/Ordonnanceur.luau](ServerScriptService/AscenseursCabines/Ordonnanceur.luau) | 684 | 21510 | `fc894895` |
| 152 | `ReplicatedStorage.AscenseursConfig` *(nouveau, 16/12/2026 : paramètres validés D-76 ; complété le 16/12/2026, J3 D-78 : sons, anti-blocage, tableau)* | [ReplicatedStorage/AscenseursConfig.luau](ReplicatedStorage/AscenseursConfig.luau) | 45 | 2529 | `4c46a96d` |
| 153 | `StarterPlayer.StarterPlayerScripts.ClientAscenseursCabines` *(nouveau, 16/12/2026 : bandeau des messages, fermeture du menu au départ ; J3 D-78 : tableau mural du joueur, panneau à l'écran, portes animées, indicateurs, sons, vibration ; J4 D-79 : contraste, téléphone, rappel de destination, interfaces rangées, souris libérée, K-58)* | [StarterPlayer/StarterPlayerScripts/ClientAscenseursCabines.client.luau](StarterPlayer/StarterPlayerScripts/ClientAscenseursCabines.client.luau) | 1075 | 50619 | `38b2c597` |
| 154 | `ServerStorage.HallFinitions_Bascule` *(nouveau, 16/12/2026 : retour arrière des statues définitives et des panneaux en option B, D-77 ; à retirer **avant** `HallMobilier_Bascule` ; jamais exécuté par le jeu)* | [ServerStorage/HallFinitions_Bascule.luau](ServerStorage/HallFinitions_Bascule.luau) | 53 | 1910 | `3af44b09` |
| 155 | `ServerStorage.AscenseursCabines_Essais` *(nouveau, 16/12/2026 : essais de l'Ordonnanceur et simulation d'affluence en temps simulé ; complété le 16/12/2026, J3 D-78 : 19 essais dont T17 à T19, chevauchement des départs ; Studio seulement, jamais exécuté par le jeu)* | [ServerStorage/AscenseursCabines_Essais.luau](ServerStorage/AscenseursCabines_Essais.luau) | 594 | 24952 | `4aebc46a` |

Étape 6 (13/12/2026) : les n° 131 à 133 ne sont chargés par **aucun** script tant que le client commun ne connaît pas le type `azure` (J2-2, étape 7). Le dossier `AzureNetworkClient.Modeles` contient 6 gabarits CSG (pas de code). Les n° 134 et 135 sont des outils Studio, jamais exécutés en jeu.

## Non exportés (inactifs) et pourquoi

| Emplacement | Nombre | Raison |
|---|---|---|
| `ServerStorage` (tout le service) | 160 (au 10/12/2026) | Roblox n'exécute **jamais** un script placé dans ServerStorage. Il contient les archives (`AncienneVersionScripts`, dont 4 nouvelles `*_AvantEtape4` le 10/12/2026), les documents `DOC_` et `NOTES_`, les bibliothèques de construction, les anciennes versions et les scripts de décors rangés. Aucun script actif ne charge (`require`) un module de ServerStorage en jeu publié. Seule exception, **dans Studio uniquement** (`RunService:IsStudio()`) : la passerelle de test `TestAzureNetwork` du module `AzureNetwork` charge `AzureNetworkDev.TestsHyper` à la demande. |
| `Workspace.GeneratedLayout` | 50 | Scripts **désactivés** (`Enabled = false`), générés par un outil de génération de scène. |
| `Workspace.GrandCasino.RezDeChausseeNeon.Boutique` (Vincent et 2 mannequins), `Animate` | 3 | Scripts d'animation standard de Roblox fournis avec les personnages. Un LocalScript ne s'exécute pas dans le Workspace hors du personnage d'un joueur. |
| `StarterGui`, `ReplicatedFirst`, `StarterCharacterScripts`, autres services | 0 | Aucun script. |

## Remarque sur un module exporté
- `ReplicatedStorage.SceneGeneration.SG` (3 505 lignes) est un module de l'outil de génération de scène de Roblox Studio, et non du code écrit pour le jeu. Aucun script du jeu ne le charge. Il est exporté parce qu'il se trouve dans un emplacement actif.
