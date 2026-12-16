---
type: architecture
statut: verifie
maj: 2026-12-16
source: Inventaire de ServerScriptService lu dans Studio le 09/12/2026 (noms, nombre de lignes, en-têtes)
tags: [grand-casino, architecture, statut/verifie]
---

# Scripts serveur (`ServerScriptService`)

Retour : [[Architecture - Vue d'ensemble]].

✅ Inventaire relevé le 09/12/2026. Le rôle de chaque script est tiré de son commentaire d'en-tête.

## Économie et profil

| Script | Type | Lignes | Rôle |
|---|---|---|---|
| `Profils` | Module | 224 | Chargement et sauvegarde sécurisés (DataStore), verrou de session, profils de test isolés (`_isolerTest`, `_finTest`), `_donneesDepuis`. Voir [[Données des joueurs]]. |
| `Portefeuille` | Module | 113 | **Seul** point d'entrée pour modifier les Crédits. Chaque opération est validée, inscrite dans l'historique et envoyée au client. `assainir`, `HORS_FORTUNE`, `TotalDepense`. |
| `Recompenses` | Module | 240 | Façade unique des récompenses de jeu (V2). Fonctions : `Donner` (rendement décroissant pour les raisons `arcade:`), `DonnerDistinct`, `OuvrirCoffre`, `_decalerHorloge` (Studio). Voir [[Rendement décroissant]]. |
| `Progression` | Module | 65 | XP, niveaux 1 à 100, rangs. |
| `EconomieAPI` | Script | 84 | Passerelle sécurisée entre l'interface et l'économie : le client demande, le serveur décide. |
| `EconomieServeur` | Script | 32 | (pas d'en-tête) Démarrage de l'économie. ⚠️ Rôle exact non relu. |
| `Quotidien` | Module | 98 | Calendrier de connexion sur 7 jours, non punitif. |
| `Boutique` | Module | 70 | Achats validés (solde, doublons, disponibilité), inventaire, équipement. |
| `Cosmetiques` | Module | 205 | Objets équipés construits sur le personnage, dont l'Aura de Rubis. Purement visuel. |
| `EffetsTemporaires` | Module | 82 | Effets de 24 h (traînée, badge), titres et emotes obtenus. |
| `JournalEconomie` | Module | 86 | Totaux des Crédits créés et dépensés, par source. En mémoire, et cumulés par jour dans un DataStore. |
| `AnalyseEconomie` | Script | 35 | Données de l'économie pour le **propriétaire seulement** (panneau F6). |
| `Statistiques` | Module | 147 | Résultats des parties et temps de jeu actif (hors AFK), champ `Stats` du profil. |

## Progression, social, zones

| Script | Type | Lignes | Rôle |
|---|---|---|---|
| `Missions` | Module | 243 | Quêtes quotidiennes (3), hebdomadaires (3), succès permanents, coffre du jour. |
| `Zones` | Module | 184 | Zones débloquées selon le niveau ou le prestige (`d.Zones`, attribut `CasinoZones`), barrières locales. Contient l'**accès total du propriétaire** (`estProprio`), à retirer avant ouverture. |
| `Prestige` | Module | 97 | Rebirth : niveau remis à 1, 25 % des Crédits conservés, bonus d'XP, titre, aura, accès au Palace. |
| `Titres` | Script | 132 | Choix du titre affiché. Titres payants vérifiés auprès de Roblox à chaque connexion, jamais sauvegardés. |
| `BadgesJoueurs` | Script | 74 | Nom et rang au-dessus de la tête. |
| `Classements` | Module | 172 | Top 100 mondiaux (OrderedDataStore). Écriture au plus toutes les 2 min, lecture toutes les 5 min. |
| `PodiumsClassements` | Script | 64 | 4 podiums du hall : Top 10 et statues des 3 premiers. |
| `Compagnons` | Script | 441 | Compagnons de richesse : œufs gratuits, éclosion, tirage selon les taux affichés, incubateur, boutique. |
| `MurCompagnons` | Script | 58 | Mur du VIP Lounge : compagnons les plus rares du Top 10 richesse. |
| `Evenements` | Module | 192 | Week-end XP, heure néon, défi communautaire, tournoi de la semaine. |

## Jeux du casino

| Script | Type | Lignes | Rôle |
|---|---|---|---|
| `JeuxArcade` | Script | 823 | Jeux d'adresse et de réflexion du niveau 1 (touche E), mode Défi. |
| `JeuxCartes` | Script | 399 | Huit américain et Rami contre l'ordinateur (niveau 2). |
| `CartesRegles` | Module | 484 | Règles et IA des cartes (logique pure). |
| `CartesMulti` | Script | 742 | Tables de cartes à plusieurs (3e étage) : salle d'attente, tours de 30 s, remplacement par l'ordinateur. |
| `CartesMulti.Jeux.huit_americain` / `rami` / `belote` | Modules | 269 / 319 / 503 | Règles multijoueur (logique pure). |
| `JeuxDefis` | Script | 1013 | Jeux du Neon District (difficulté, série, chronométrage serveur). |
| `JeuxDefis.CreditRush` | Module | 60 | Programme d'une partie de Credit Rush (logique pure). |
| `JardinJeux` | Script | 164 | Échecs géants, chasse aux lanternes, coffre du labyrinthe. |
| `DJServeur` | Script | 61 | Liste de lecture du DJ. Morceau suivant avec E, au plus toutes les 12 s. |

## Accès et déplacements

| Script | Type | Lignes | Rôle |
|---|---|---|---|
| `VaultAcces` | Script | 66 | Passage secret (livre de la bibliothèque du hall) vers The Vault, niveau 25. Coffre quotidien. |
| `LoungeVIP` | Script | 88 | Coffre doré quotidien et Alfred le majordome : boost XP +25 % pendant 30 min, titre. |
| `PalaceAcces` | Script | 58 | Ascenseur privé vers le Grand Palace (Prestige), mur des légendes. |
| ~~`AscenseursTeleport`~~ | Script | 93 | Ascenseurs par panneau d'étage et fondu, avec vérification de zone. **Désactivé depuis le 16/12/2026 (D-77)**, source inchangée ; réactivé par `AscenseursCabines_Bascule.retirer()`. |
| `AscenseursCabines` (+ module `Ordonnanceur`) | Script | 756 (+ 617) | Ascenseurs collectifs, option C, J2 (D-77, 16/12/2026). L'`Ordonnanceur` (logique pure) décide des portes, choix, départs, trajets et transits ; l'adaptateur observe les cabines à 10 Hz (positions des racines), anime les portes, place les joueurs (cabine, palier, hall, réapparition), tient un filet à 2 Hz (puits, transits). Accès par `Zones.PeutAllerEtage` au choix, au départ et à l'arrivée. Remotes `AscenseurRemotes` : `Ouvrir`, `Fondu`, `Aller` (ancien menu), `Choisir`, `Retour`, `Trajet`. Ne démarre pas si `AscenseursTeleport` est actif. Paramètres : `ReplicatedStorage.AscenseursConfig`. Voir [[Ascenseurs - Plan technique option C]] § 16. **16/12/2026 (D-80, version 517)** : 941 lignes (+ 684) ; n'appelle plus `Zones.Refus` (un seul bandeau de refus, celui de l'ascenseur, avec le niveau requis, K-59) ; les règles d'accès restent celles de `Zones`. |
| `SiegesHall` | Script | 75 | Sièges du mobilier du hall (D-74, 15/12/2026) : invite « S'asseoir » sur chaque `Seat` étiqueté `SiegeHall` (Attachment `PointInvite`) ; contrôle serveur (place libre, avatar vivant et debout, distance ≤ 9, limite 0,6 s), puis `Seat:Sit()`. Les `Seat` sont sans contact : aucune assise accidentelle. |
| `BoutiquePNJ` | Script | 38 | Vincent, le vendeur de la boutique du hall. |
| `AccesAilePrestige` | Script | 151 | Accès aux salons de l'Aile Prestige (portes, renvoi, accès définitifs). Voir [[Aile Prestige - Architecture technique]]. |

## Aile Prestige (`AilePrestigeJeux`)

| Script | Type | Lignes | Rôle |
|---|---|---|---|
| `AilePrestigeJeux` | Script | 624 | **Moteur commun** des mini-jeux solo : bornes, sessions, accès, étoiles, récompenses, records, classements, tutoriels, épreuves. |
| `.DonneesAile` | Module | 177 | Sauvegarde : champ `AilePrestige` du profil. |
| `.RubyPulse` | Module | 335 | Règles de Ruby Pulse. |
| `.RubyPrism` (+ `.Generateur` 323) | Module | 255 | Règles de Ruby Prism, générateur et solveur d'énigmes. |
| `.CrimsonCode` | Module | 242 | Règles de Crimson Code. |
| `.EpreuveRubis` | Module | 276 | Épreuve finale du Cœur de Rubis. |
| `.SapphireTactics` (+ `.SapphireTacticsIA` 271) | Module | 356 | Règles serveur de Sapphire Tactics et IA. |
| `.AzureNetwork` (+ `.Solveur` 347, `.Generateur` 434, `.Avaries` 337, `.Partie` 219) | Module | 319 | Azure Network (10/12/2026) : réserve de cartes, jugement des intentions, étoiles, records. **Invisible** tant que `STATUT ~= "actif"`. Voir [[Azure Network - Étapes 4 et 5 (intégration au moteur)]]. |

> [!note] Règle d'organisation
> Le moteur charge **tous** les `ModuleScript` enfants directs de `AilePrestigeJeux` comme des jeux. Un module d'aide (IA, générateur) doit donc être placé **sous** le module du jeu, pas à côté.

## Divers

| Script | Rôle |
|---|---|
| `TaillePersonnages` | Échelle des personnages : 1,35. |
| `InitLumieres` | Éteint les lumières au démarrage (limite moteur d'environ 64). |
| `CycleJourNuit` | Nuit permanente par défaut. |

Voir aussi : [[Scripts client]] · [[Modules partagés]].
