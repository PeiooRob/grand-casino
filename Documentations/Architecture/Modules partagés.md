---
type: architecture
statut: verifie
maj: 2026-12-09
source: Inventaire de ReplicatedStorage lu dans Studio le 09/12/2026
tags: [grand-casino, architecture, zone/aile-prestige, statut/verifie]
---

# Modules partagés (`ReplicatedStorage`)

Retour : [[Architecture - Vue d'ensemble]].

Ces modules sont lus par le serveur **et** par le client. Ils ne contiennent aucune donnée secrète : solutions et réponses restent côté serveur.

## Configuration générale ✅

| Module | Lignes | Contenu |
|---|---|---|
| `EconomieConfig` | 202 | **Source unique** des paramètres économiques (V2). Voir [[Économie V2]]. |
| `CasinoConfig` | 517 | Monnaie, catégories de jeux de l'arcade, mode Défi, niveaux et rangs, bonus d'XP, boutique, missions et succès, volumes des zones, heure de Paris, calendrier, classements, zones à débloquer, jeux du Neon District, Prestige, événements, compagnons, titres. Il reprend les valeurs de `EconomieConfig` sans les recopier. |
| `SceneGeneration.SG` | 3 506 | ⚠️ Module de génération de scène, rôle non relu. Probablement lié à des outils de construction ou de génération de décor. |

## Dossier `AilePrestige` ✅

### Communication
- `Remotes.Commande` (RemoteFunction), `Remotes.Etat` (RemoteEvent), `Remotes.Entree` (RemoteEvent).

### Registre des salons
- `Salons.Registre` (114 lignes) : `Salon(id)`, `Ordre()`, `JeuxDuSalon(id)`, `InfoJeu`, `SalonDuJeu`, `ConfigJeu`, `EtoilesTotales`, `Maitrise`, `TexteConditions`, `Verifier()`. `VERSION_DONNEES = 1`.
- `Salons.Rubis` (29 lignes) et `Salons.Saphir` (32 lignes) : configuration de chaque salon. Voir [[Salon Rubis]] et [[Salon Saphir]].

### Interface
- `InterfaceLuxe` (149 lignes) : boîte à outils d'interface (rubis, noir, dorures).

### Par mini-jeu

| Jeu | Config | Logique partagée | Client |
|---|---|---|---|
| Ruby Pulse | `RubyPulseConfig` (122) | — | `RubyPulseClient` (712) |
| Ruby Prism | `RubyPrismConfig` (120) | `RubyPrismLogique` (136) | `RubyPrismClient` (1 195) |
| Crimson Code | `CrimsonCodeConfig` (135) | `CrimsonCodeLogique` (190) | `CrimsonCodeClient` (1 220) |
| Épreuve Rubis | `EpreuveRubisConfig` (112) | — | `EpreuveRubisClient` (608) |
| Sapphire Tactics | `SapphireTacticsConfig` (185) | `SapphireTacticsRegles` (526) | `SapphireTacticsClient` (867) + `Figurines` (218), `Monde` (394), `Interface` (456), `Animations` (291) |
| Azure Network | `AzureNetworkConfig` (32), **préparation seulement** | — | — |
| Sapphire Control | `SapphireControlConfig` (32), **préparation seulement** | — | — |
| Épreuve Saphir | `EpreuveSaphirConfig` (34), **préparation seulement** | — | — |

### Forme commune d'une configuration de jeu
`ID`, `SALON`, `ATTRIBUT_BORNE`, `JEU_STATS`, `TITRE`, `SOUS_TITRE`, `DIFFICULTES`, `ETOILES { texte, credits, xp }`, `RECORD`, puis les réglages propres au jeu.

### API commune d'un client de jeu
`new(racine, appareil)`, `Demarrer(info, envoyer)`, `SurMessage(d)`, `Detruire()`, `majAppareil(a)`, `LancerTutoriel(e, cb)` (avec `TUTORIEL_PROPRE`), `SONS.souffle`.

Voir [[Aile Prestige - Architecture technique]].
