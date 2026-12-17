---
type: game-design
statut: verifie
maj: 2026-12-16
source: CasinoConfig (NIVEAU_MAX, XpPourPasser, RANGS, XP_BONUS, ZONES), en-têtes Progression / Zones
tags: [grand-casino, game-design, systeme/progression, statut/verifie]
---

# Progression — Niveaux, rangs et zones

Retour : [[Game Design - Vue d'ensemble]].

## Niveaux ✅

- **100 niveaux** (`NIVEAU_MAX = 100`).
- XP pour passer du niveau *n* au niveau *n + 1* : **100 + 25 × (n − 1)**.
  - Niveau 1 → 2 : 100 XP.
  - Niveau 50 → 51 : 1 325 XP.
  - Niveau 99 → 100 : 2 550 XP.
  - Cumul du niveau 1 au niveau 100 : 99 × 100 + 25 × (0 + … + 98) = **131 175 XP** (calcul fait par Claude à partir de la formule).

## Sources d'XP ✅

| Source | Valeur |
|---|---|
| Jeux d'arcade | 0,2 XP par Crédit gagné (`EconomieConfig.XP_PAR_CREDIT`) |
| Jeux du Neon District | 0,4 XP par Crédit (`DEFIS.XP_PAR_CREDIT`) |
| Temps actif | 15 XP toutes les 300 s, 180 XP par heure au maximum |
| Première victoire du jour | 50 XP |
| Missions, succès, calendrier, coffres, étoiles | Montants fixes (voir [[Sources de revenus et récompenses]]) |
| Week-end | XP ×1,5 (samedi et dimanche, heure de Paris) |
| Prestige | +10 % par Prestige, +30 % au maximum |
| Alfred (VIP Lounge) | Boost +25 % pendant 30 min, une fois par jour |

> [!warning] À étudier (décision du 01/12/2026)
> L'XP d'un gain répétable suit le taux du rendement décroissant. Elle **tombe à 0 au plafond** de 9 000 Crédits par heure. Il faut étudier une petite récompense d'XP conservée au plafond. Voir [[Feuille de route]].

## Rangs (titres de niveau) ✅

| Rang | Niveau |
|---|---|
| Rookie | 1 |
| Regular | 5 |
| High Roller | 10 |
| Elite | 20 |
| Diamond | 35 |
| Legend | 50 |
| Master | 75 |
| Grand Master | 100 |

Le rang est affiché au-dessus de la tête (`BadgesJoueurs`), dans la couleur du rang.

## Zones à débloquer ✅

Configuration : `CasinoConfig.ZONES`, module `Zones`.

| Zone | Étage | Condition |
|---|---|---|
| Main Hall | 0 | niveau 1 |
| Arcade | 1 | niveau 2 — 💡 D-81 : libre (conception validée, scripts inchangés) |
| High Roller Lounge | 2 | niveau 10 — 💡 D-81 : libre (conception validée, scripts inchangés) |
| Neon District | aile | niveau 20 |
| The Vault | aile (souterrain) | niveau 25 |
| Diamond Club | 3 | niveau 35 (⚠️ « à décider » d'après les notes du 22/11 : voir [[Questions ouvertes]]) — 💡 D-81 : libre dès la première connexion (conception validée, scripts inchangés) |
| VIP Lounge | 4 | niveau 50 (le texte mentionne aussi « accès avec le statut VIP (bientôt) » : voir [[Questions ouvertes]]) |
| Grand Palace | toit | Prestige 1 |
| Aile Prestige, Salon Rubis | — | niveau 15 ou Prestige 1 |
| Aile Prestige, Salon Saphir | — | (niveau 25 ou Prestige 1) **et** titre Maître Rubis |

Fonctionnement :
- Les zones débloquées sont **sauvegardées** et restent acquises après un Rebirth.
- Les barrières d'escaliers bloquent seulement chez le joueur qui n'a pas la zone : la collision est gérée côté client.
- Le panneau d'approche affiche la condition. Les fenêtres ZONES (carte) et INDEX sont disponibles.
- ⚠️ Le module `Zones` donne au **propriétaire du jeu un accès total** (`estProprio`). Il est à retirer avant l'ouverture : voir [[Checklist avant publication]].

Voir aussi : [[Rebirth et Prestige]] · [[Carte du monde]].
