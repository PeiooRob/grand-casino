---
type: game-design
statut: verifie
maj: 2026-12-09
source: CasinoConfig.DEFIS, en-tête JeuxDefis / CreditRush (Studio, 09/12/2026)
tags: [grand-casino, game-design, zone/neon-district, systeme/arcade, statut/verifie]
---

# Neon District — Jeux de défis

Retour : [[Game Design - Vue d'ensemble]].

Le Neon District est l'aile futuriste aux néons (accès au **niveau 20**). Elle comprend la Cyber arcade et la Salle des défis. ✅

## Règles communes ✅

- Le serveur décide de tout : paramètres, chronométrage, score, récompense. Rater ne coûte rien.
- **Difficulté** choisie avant la partie :

| Difficulté | Multiplicateur |
|---|---|
| Facile | ×0,6 |
| Difficile | ×1,0 |
| Extrême | ×1,5 |
| Cauchemar | ×2,0 |

- **Bonus de série** (victoires d'affilée avant la partie) : ×1,2 dès 1, ×1,5 dès 3, ×2 dès 5.
- **Récompense :** 300 × performance × difficulté × série, bornée à **600**. La catégorie « defi » va de 60 à 600, mais le minimum de 60 n'est pas imposé (récompense proportionnelle).
- **Heure néon :** de 20 h à 21 h, heure de Paris, **+25 %**. Ce bonus s'applique après le maximum de catégorie et avant le rendement décroissant (corrigé en V2 : avant, il était souvent annulé).
- XP : 0,4 par Crédit.

## Les jeux ✅

| Id | Nom | Principe (d'après les réglages) |
|---|---|---|
| `rush` | **Credit Rush** | Plateau 6 × 4, 45 s. Attraper pièces, liasses, lingots (appui de 0,6 s) et diamants (double clic) avec le bon geste, éviter les faux jetons. Combo jusqu'à ×4. Objectif : de 32 à 45 % du score parfait selon la difficulté. |
| `reactor` | Reactor | 10 manches, curseur à arrêter dans la zone parfaite, qui accélère et rétrécit. 3 erreurs maximum. |
| `heist` | Memory Heist | 8 manches. Mémoriser un code lumineux, avec leurres et symboles cachés selon la difficulté. |
| `voltage` | High Voltage | 15 signaux à frapper dans une fenêtre de temps, avec faux signaux. Anticipation refusée sous 0,11 s. |
| `beat` | Neon Beat | Jeu de rythme : 40 à 90 notes, 100 à 160 BPM, fenêtres parfait / bien / ok. |
| `drift` | Neon Drift | Course d'esquive : 35 à 80 obstacles, barrages sur 2 voies, boost, 3 crashs. |
| `moto` | Cyber Moto | Murs et lasers (sauter ou se baisser), 3 vies. |
| `hack` | Hack the Grid | 3 grilles de 4×4 à 7×7, de 45 à 60 s chacune, virus en difficultés hautes. |
| `hockey` | Neon Hockey | Air hockey contre l'ordinateur, 5 buts, 240 s maximum. Duel possible (attente de 45 s). |

Bornes dans `NeonDistrict.Interieur.Bornes` : RUSH, REACTOR, HEIST, VOLTAGE, HACK, et des bornes classiques.

## Tournoi de la semaine ✅

Le jeu du tournoi change chaque semaine, en alternant **Reactor**, **Heist** et **Voltage**. Voir [[Missions, calendrier et événements]].

## Historique
- ⚠️ « Étape 7 » de la construction de l'économie, antérieure au 22/11/2026. Date inconnue.
- 23/11/2026 : ajout de **Credit Rush** (archives `_AvantRush`).

> [!warning] Non testé ⚠️
> Les défis n'ont pas été rejoués en vraie partie après l'Économie V2. L'heure néon n'a pas été testée à l'heure réelle (20 h à 21 h). Voir [[Registre des tests]].
