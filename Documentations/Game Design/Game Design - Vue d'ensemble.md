---
type: game-design
statut: verifie
maj: 2026-12-09
source: CasinoConfig, EconomieConfig, en-têtes des scripts (Studio, 09/12/2026)
tags: [grand-casino, game-design, statut/verifie]
---

# Game Design — Vue d'ensemble

Retour : [[Accueil]].

## Concept

**GRAND CASINO** est un casino de luxe immense dans une ville néon, toujours de nuit, où **l'on ne parie jamais**. ✅

- Le joueur gagne des **Crédits** (monnaie virtuelle, non convertible) **par l'habileté et la réflexion** : jeux d'arcade, cartes, défis, mini-jeux de l'Aile Prestige.
- Les Crédits servent à **progresser** et à acheter des **cosmétiques**. Ils ne donnent aucun avantage de jeu.
- Le casino se découvre **étage par étage** : chaque zone se débloque au niveau ou au Prestige.

## Principes fondateurs 🔒

Ces règles sont validées. Voir [[Décisions validées]].
1. Aucune mise, aucun pari, aucun jeu de hasard avec gain. Un jeu de type « Mines » est à refaire en jeu de déduction (voir [[Idées - Index]]).
2. La récompense dépend de la **performance** (ratio de 0 à 1), jamais du hasard. Rater ne coûte rien.
3. Pas de pay-to-win. Les Robux n'achètent que des cosmétiques. Voir [[Monétisation Robux (cosmétique)]].
4. Le serveur décide de tout.

> [!note] Seul tirage aléatoire du jeu
> L'éclosion des œufs de compagnons tire un compagnon selon des **taux affichés**. Les œufs sont **gratuits** (paliers de fortune) et l'on peut aussi acheter **directement** un compagnon choisi avec des Crédits, sans hasard. Voir [[Compagnons]].

## Boucle de jeu

```mermaid
flowchart LR
  A[Jouer : arcade, cartes, défis, Aile Prestige] --> B[Crédits + XP]
  B --> C[Niveaux et rangs]
  C --> D[Nouvelles zones]
  D --> A
  B --> E[Fortune cumulée]
  E --> F[Œufs de compagnons gratuits]
  B --> G[Boutique cosmétique]
  C --> H[Rebirth / Prestige]
  H --> D
  A --> I[Étoiles de l'Aile Prestige]
  I --> J[Épreuve finale du salon : titre + aura]
```

## Contenu par zone

| Zone | Accès | Activités | Note |
|---|---|---|---|
| Main Hall | niveau 1 | Bornes du hall, DJ, boutique (Vincent), classements, bibliothèque secrète | [[Activités annexes - Jardin, Vault, Lounge, Palace, DJ]] |
| Arcade (niveau 1) | niveau 2 | 8 jeux d'arcade, plus de 500 bornes, mode Défi | [[Jeux d'arcade et mode Défi]] |
| High Roller Lounge (niveau 2) | niveau 10 | Rami et huit américain contre l'ordinateur | [[Jeux de cartes]] |
| Neon District | niveau 20 | 9 jeux de défis, Credit Rush | [[Neon District - Jeux de défis]] |
| The Vault | niveau 25 | Jeux de réflexion, coffre secret quotidien | [[Activités annexes - Jardin, Vault, Lounge, Palace, DJ]] |
| Diamond Club (niveau 3) | niveau 35 | Cartes à plusieurs : belote, rami, huit américain ; salons privés | [[Jeux de cartes]] |
| VIP Lounge (niveau 4) | niveau 50 | Coffre doré, Alfred, mur des compagnons, suites | [[Activités annexes - Jardin, Vault, Lounge, Palace, DJ]] |
| Grand Palace (toit) | Prestige 1 | Salons, mur des légendes | [[Rebirth et Prestige]] |
| Jardin du casino | libre | Échecs géants, lanternes, labyrinthe, trampolines | [[Activités annexes - Jardin, Vault, Lounge, Palace, DJ]] |
| **Aile Prestige** | Rubis : niveau 15 ou P1 ; Saphir : (niveau 25 ou P1) + Maître Rubis | Mini-jeux solo à étoiles, épreuves finales | [[Aile Prestige - Vue d'ensemble]] |

## Systèmes transverses

- [[Progression - Niveaux, rangs et zones]]
- [[Missions, calendrier et événements]]
- [[Compagnons]]
- [[Titres, cosmétiques et boutique]]
- [[Classements]]
- [[Rebirth et Prestige]]
- Économie : [[Économie V2]]
