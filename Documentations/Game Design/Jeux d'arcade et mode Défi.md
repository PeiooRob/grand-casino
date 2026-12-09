---
type: game-design
statut: verifie
maj: 2026-12-09
source: CasinoConfig.ARCADE et ARCADE.DEFI, en-tête JeuxArcade (Studio, 09/12/2026)
tags: [grand-casino, game-design, systeme/arcade, zone/casino, statut/verifie]
---

# Jeux d'arcade et mode Défi

Retour : [[Game Design - Vue d'ensemble]].

## Principe ✅

- Jeux d'**adresse et de réflexion**, sans mise. On les lance avec la touche **E** devant une borne (niveau 1 du casino, plus de 500 bornes thématisées : DRAGON, PHARAON, ROYAL, PIRATE, DIAMANTS, FRUITS, ESPACE, RETRO).
- Récompense **déterministe** : `min + (max − min) × performance`, la performance allant de 0 à 1.
  - Performance nulle, partie invalide ou **abandon** : **0 Crédit**. Depuis l'Économie V2, un abandon ne rapporte plus rien ; avant, il donnait une récompense partielle.
- Tous ces gains sont **répétables** et soumis au [[Rendement décroissant]].

## Jeux et catégories de gains ✅

| Jeu (id) | Nom affiché | Catégorie | Gains (min à max) |
|---|---|---|---|
| `memoire` | Mémoire des fruits | memoire | 100 à 500 |
| `quiz` | Quiz royal | quiz | 100 à 400 |
| `reflexes` | Lanternes du Dragon | arcade | 100 à 750 |
| `calcul` | Navigation galactique | arcade | 100 à 750 |
| `mastermind` | Mastermind des diamants | arcade | 100 à 750 |
| `nim` | Défi du Pharaon | arcade | 100 à 750 |
| `puissance4` | Puissance 4 du Capitaine | arcade | 100 à 750 |
| `hanoi` | Tour de Hanoï | arcade | 100 à 750 |

## Mode Défi ✅

Même jeu, en plus difficile. **Aucune mise, aucune perte possible.**

| Jeu | Variante | Objectif |
|---|---|---|
| Mémoire | Fruits beaucoup plus rapides | Manche 8 |
| Mastermind | 6 essais au lieu de 8 | Briser le code |
| Réflexes | Lanternes plus rapides | 700 points |
| Pharaon (nim) | Rangées de 6 à 10 pierres | Prendre la dernière pierre |
| Calcul | 8 s par calcul au lieu de 12 | 9 bonnes réponses |
| Puissance 4 | Le Capitaine voit 2 coups plus loin | Gagner |
| Quiz | 8 s par question au lieu de 15 | 7 bonnes réponses |
| Hanoï | 5 disques (31 coups minimum) | 40 coups ou moins |
| Huit américain | L'ordinateur compte les cartes | Gagner |
| Rami | L'ordinateur pose dès qu'il peut | Gagner la manche |

- **Objectif atteint :** récompense normale **×2**, et maximum de catégorie doublé (`EconomieConfig.DEFI_MULTIPLICATEUR = 2`).
- **Objectif manqué :** le joueur garde la récompense normale de sa performance.

## Records et classements ✅

- Un classement par jeu (meilleur score) : `jeu_<id>`. Voir [[Classements]].
- Les missions « Battre ton record » et « Réussir 1 Défi ×2 » s'appuient sur ces jeux. Voir [[Missions, calendrier et événements]].

## Historique

- ⚠️ La date de création des jeux d'arcade est antérieure au 22/11/2026 et n'est pas connue.
- 22/11/2026 : allées de l'étage 1 réaménagées pour rendre **544 bornes accessibles** (Place d'honneur décalée, jardinières d'angle). ✅ (NOTES_IdeesFutures)
- 23/11/2026 : 4 bornes d'arcade de la Salle des défis remplacées par Credit Rush. Elles sont rangées dans `ServerStorage.BornesRemplaceesRush`.

Voir aussi : [[Neon District - Jeux de défis]] · [[Jeux de cartes]].
