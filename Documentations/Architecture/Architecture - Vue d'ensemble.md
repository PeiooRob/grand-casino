---
type: architecture
statut: verifie
maj: 2026-12-09
source: Lecture de Roblox Studio (place v373), 09/12/2026
tags: [grand-casino, architecture, statut/verifie]
---

# Architecture — Vue d'ensemble

Retour : [[Accueil]].

## Principes techniques ✅

> [!success] Vérifié dans les en-têtes des scripts (Studio, 09/12/2026)

- **Le serveur décide de tout.**
  - Les clients n'envoient que des *intentions*.
  - Solde, gains, récompenses, tirages et validation des parties sont calculés côté serveur. Voir [[Scripts serveur]].
- **Point d'entrée unique pour l'argent.**
  - `Portefeuille` est le seul module qui modifie les Crédits.
  - `Recompenses` est la façade unique des récompenses de jeu (Économie V2). Voir [[Économie V2]].
- **Configuration centralisée** dans `ReplicatedStorage` :
  - `EconomieConfig` : paramètres économiques ;
  - `CasinoConfig` : contenu du jeu (boutique, missions, zones, compagnons, titres…) ;
  - une configuration par mini-jeu de l'Aile Prestige.
- **Logique pure séparée du réseau.**
  - Exemples : `CartesRegles`, `CartesMulti.Jeux.*`, `CreditRush`, `RubyPrismLogique`, `CrimsonCodeLogique`, `SapphireTacticsRegles`.
  - Ces modules sont testables sans joueur.
- **Rendu local.**
  - Plateaux 3D des mini-jeux, animations de décor, néons et feux tricolores sont calculés chez chaque joueur.
  - Rien n'est répliqué, et l'animation n'a lieu qu'à proximité de la caméra.
- **Limite des lumières (~64).**
  - Le serveur éteint toutes les lumières au démarrage (`InitLumieres`).
  - Le client `GestionLumieres` rallume les plus proches.
  - Toute nouvelle lumière doit porter l'étiquette `LumiereCasino` ou `LumiereNuit`.
- **Personnages agrandis** à l'échelle 1,35 (`CasinoConfig.TAILLE_PERSO`, script `TaillePersonnages`) : le décor est à grande échelle.
- **Vue à la première personne permanente** (`ClientPremierePersonne`).
  - La souris est libérée quand une fenêtre est ouverte.
  - La touche Alt affiche ou masque la souris.
- **La ville est toujours de nuit** par défaut (`CycleJourNuit`, `HEURE_FIXE`).

## Répartition par service Roblox ✅

| Service | Contenu | Note détaillée |
|---|---|---|
| `ServerScriptService` | 52 scripts et modules serveur (économie, jeux, compagnons, Aile Prestige…) | [[Scripts serveur]] |
| `ReplicatedStorage` | `CasinoConfig`, `EconomieConfig`, dossier `AilePrestige` (configs, clients, logiques, Remotes, registre des salons), `SceneGeneration` | [[Modules partagés]] |
| `StarterPlayer.StarterPlayerScripts` | 37 LocalScripts (HUD, fenêtres, jeux, animations de décor) | [[Scripts client]] |
| `ServerStorage` | Bibliothèques de construction, documents DOC_, archives des scripts, décors retirés | [[ServerStorage, archives et retour arrière]] |
| `Workspace` | `GrandCasino`, `Ville`, `NeonDistrict`, `TheVault` | [[Carte du monde]] |
| `StarterGui`, `ReplicatedFirst`, `StarterCharacterScripts` | Vides : les interfaces sont créées par script | — |

## Grands sous-systèmes

| Sous-système | Scripts principaux | Notes |
|---|---|---|
| Profil et sauvegarde | `Profils`, `Statistiques`, `JournalEconomie` | [[Données des joueurs]] |
| Économie | `Portefeuille`, `Recompenses`, `EconomieAPI`, `EconomieServeur`, `Boutique`, `Quotidien` | [[Économie V2]] |
| Progression | `Progression`, `Zones`, `Prestige`, `Missions`, `Titres` | [[Progression - Niveaux, rangs et zones]] |
| Jeux du casino | `JeuxArcade`, `JeuxCartes`, `CartesMulti`, `JeuxDefis`, `JardinJeux` | [[Jeux d'arcade et mode Défi]], [[Jeux de cartes]], [[Neon District - Jeux de défis]] |
| Social et collection | `Compagnons`, `MurCompagnons`, `Classements`, `PodiumsClassements`, `BadgesJoueurs` | [[Compagnons]], [[Classements]] |
| Zones spéciales | `VaultAcces`, `LoungeVIP`, `PalaceAcces`, `AscenseursTeleport` | [[Activités annexes - Jardin, Vault, Lounge, Palace, DJ]] |
| Aile Prestige | `AilePrestigeJeux` (+ modules de jeux), `AccesAilePrestige` | [[Aile Prestige - Architecture technique]] |
| Événements | `Evenements` | [[Missions, calendrier et événements]] |

## Sécurité réseau ✅

- **Aile Prestige :**
  - RemoteFunction `Commande` : 15 appels par 2 s ;
  - RemoteEvent `Entree` : 40 par s ;
  - distance à la borne vérifiée ;
  - aucune solution envoyée au client.
- **Économie :**
  - montants NaN, négatifs ou infinis refusés ;
  - 10 000 Crédits maximum par opération ;
  - solde maximum : 1 milliard ;
  - demandes d'état du rendement limitées à une par 0,5 s.
- **Profils :**
  - un verrou de session empêche qu'un joueur soit chargé sur deux serveurs ;
  - si le chargement échoue, aucun profil par défaut n'est créé en ligne.

## Copie locale du code ✅

- Les 116 scripts actifs sont copiés en lecture seule dans le dossier `Scripts/` du dépôt, à la date du 09/12/2026.
- Voir l'[index des scripts](../../Scripts/INDEX.md), avec l'emplacement d'origine de chaque script dans Studio.
- **Studio reste la référence.** Aucune synchronisation n'est active.

## Cartographie des dépendances (Graphify) ✅ / ⚠️

- `graphify-out/GRAPH_REPORT.md` et `graph.json`, du 09/12/2026.
- Ils sont utiles pour repérer les communautés de code et les liens entre scripts et notes.
- ⚠️ Ces liens restent à confirmer :
  - liens déduits par le modèle ;
  - alias Luau confondus entre modules ;
  - `require` via `WaitForChild` non résolus ;
  - Remotes et attributs non vus.
- Toujours vérifier dans les scripts et dans Studio. Voir [[CLAUDE]], section 8.3.

## Liens
- [[Carte du monde]] · [[Aile Prestige - Architecture technique]] · [[Tests et passerelles Studio]]
