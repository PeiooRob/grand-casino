---
type: game-design
statut: verifie
maj: 2026-12-09
source: CasinoConfig.MISSIONS, CALENDRIER_V2, EVENEMENTS ; en-têtes Missions, Quotidien, Evenements
tags: [grand-casino, game-design, systeme/progression, statut/verifie]
---

# Missions, calendrier et événements

Retour : [[Game Design - Vue d'ensemble]] · Montants : [[Sources de revenus et récompenses]].

Toutes ces récompenses sont des **sources distinctes**. Elles sont versées directement, **hors rendement décroissant**, et contrôlées par le serveur. ✅

Les jours et les semaines suivent l'**heure de Paris** : minuit pour les jours, lundi pour les semaines. L'heure d'été est gérée dans `CasinoConfig.DecalageParis`.

## Missions quotidiennes ✅

Chaque jour : **2 simples et 1 difficile**, tirées parmi les listes ci-dessous.

| Simple | But | Crédits | XP |
|---|---|---|---|
| Jouer 3 parties | 3 | 100 | 40 |
| Gagner 1 partie | 1 | 100 | 40 |
| Visiter 3 zones du casino | 3 | 80 | 30 |
| Jouer 10 minutes | 600 s | 80 | 30 |
| Jouer avec un ami présent sur le serveur | 1 | 120 | 50 |

| Difficile | But | Crédits | XP |
|---|---|---|---|
| Série de 3 victoires | 3 | 250 | 120 |
| Réussir 1 Défi ×2 | 1 | 250 | 120 |
| Gagner une partie de cartes | 1 | 200 | 100 |
| Battre son record dans un jeu | 1 | 200 | 100 |
| Trouver le coffre du labyrinthe | 1 | 200 | 100 |

**Coffre du jour**, quand les 3 quotidiennes sont terminées : **200 Crédits et 100 XP**. Son contenu est fixe et affiché d'avance.

## Missions hebdomadaires ✅

**3 par semaine**, parmi :

| Mission | Crédits | XP |
|---|---|---|
| Jouer 30 parties | 600 | 300 |
| Gagner 15 parties | 600 | 300 |
| Réussir 5 Défis ×2 | 700 | 350 |
| Jouer 2 heures | 500 | 250 |

## Succès permanents ✅

| Succès | Crédits | XP |
|---|---|---|
| Niveau 10, 20, 35, 50, 75, 100 | 300, 500, 800, 1 200, 1 600, 2 500 | 0 |
| 100 parties, 500 parties | 500, 1 500 | 200, 600 |
| 50 victoires, 250 victoires | 600, 2 000 | 250, 800 |
| 5 h de jeu, 20 h de jeu | 600, 2 000 | 250, 800 |
| Première victoire dans chaque jeu | 100 chacune | 50 |

Total des succès : **14 200 Crédits**, d'après `EconomieConfig.UNIQUES`.

## Calendrier de connexion (cycle de 7 jours, non punitif) ✅

Manquer un jour ne fait rien perdre : le joueur reprend au jour suivant du cycle.

| Jour | Récompense |
|---|---|
| 1 | 200 Crédits |
| 2 | 150 XP |
| 3 | Emote « Applaudir » (touche B), ou 300 Crédits si déjà obtenue |
| 4 | 400 Crédits |
| 5 | Traînée dorée pendant 24 h |
| 6 | Badge doré pendant 24 h |
| 7 | Titre « Fidèle » et 1 000 Crédits (500 si le titre est déjà obtenu) |

## Événements ✅

| Événement | Règle |
|---|---|
| Week-end XP | XP ×1,5 le samedi et le dimanche |
| Heure néon | De 20 h à 21 h : +25 % de Crédits sur les jeux du Neon District |
| Défi communautaire (tous serveurs) | Objectif de 2 000 ; 5 parties minimum par joueur. Récompense : **1 000 Crédits** et titre « Bâtisseur » |
| Tournoi de la semaine | Jeu tournant : Reactor, Heist, Voltage. Prix : 5 000 / 3 000 / 2 000 pour les 3 premiers, 1 000 pour le Top 10, 200 de participation. Titre « Champion » au 1er |

⚠️ L'unité exacte de l'objectif du défi communautaire (parties ? points ?) n'a pas été relue dans le script `Evenements`.

Voir aussi : [[Titres, cosmétiques et boutique]].
