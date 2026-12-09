---
type: economie
statut: verifie
maj: 2026-12-09
source: DOC_EconomieGrandCasino_V2 sections D et I ; EconomieConfig.OBJECTIFS_HORAIRES / OBJECTIFS_CUMULES
tags: [grand-casino, economie, systeme/economie, statut/verifie]
---

# Simulations et objectifs économiques

Retour : [[Économie V2]].

> [!warning] Nature des chiffres
> Ce sont des **estimations par simulation**, pas des mesures sur de vrais joueurs. Le propriétaire a demandé de les **vérifier auprès de joueurs humains**.
>
> Modèle de simulation :
> - brut répétable horaire par profil ;
> - missions, calendrier, missions hebdomadaires, défi communautaire, participation au tournoi, coffres, succès, étoiles Rubis ;
> - Crédits de départ inclus, sans dépense.

## Objectifs de gains répétables par heure (références) ✅

| Profil | Min | Max |
|---|---|---|
| Débutant | 2 000 | 3 000 |
| Occasionnel | 3 000 | 4 000 |
| Régulier | 4 000 | 5 000 |
| Expérimenté | 5 000 | 6 500 |
| Expert | 6 500 | 8 000 |
| Plafond de sécurité | 9 000 | 9 000 |

## Objectifs cumulés, joueur régulier ✅

| Heures | Objectif | Simulé (V2) |
|---|---|---|
| 0 | 1 000 | — |
| 1 | 5 000 | 6 100 |
| 5 | 25 000 | 33 500 |
| 10 | 55 000 | 62 100 |
| 25 | 150 000 | 158 900 |
| 50 | 325 000 | 355 300 |
| 100 | 700 000 | 739 400 |
| 200 | 1 500 000 | 1 503 600 |
| 500 | 4 000 000 | 3 936 500 |

Le joueur régulier simulé joue 1,5 h par jour, avec un brut de 4 000 à 7 200 par heure selon son expérience. Le début de courbe dépasse l'objectif à cause des récompenses uniques : succès, premières étoiles Rubis, calendrier.

## V1 et V2 : versé horaire répétable ✅

| Brut par heure | V1 (blocage à 6 000) | V2 (tranches + 9 000) |
|---|---|---|
| 2 500 | 2 500 | 2 500 |
| 3 500 | 3 500 | 3 500 |
| 5 000 | 5 000 | 5 000 |
| 7 000 | 6 000 | 6 500 |
| 10 000 | 6 000 | 8 000 |
| 20 000 (farm) | 6 000 | 9 000 |

## Fortune à 500 h, selon le profil ✅

| Profil | Fortune |
|---|---|
| Débutant | 2,10 M |
| Occasionnel | 2,69 M |
| Régulier | 3,94 M |
| Expérimenté (2 h par jour) | 3,86 M |
| Expert | 4,61 M |
| Farm (6 h par jour) | 4,70 M (V1 : 3,13 M) |

Répartition pour le joueur régulier à 500 h :

| Poste | Montant |
|---|---|
| Répétable | 3 135 000 |
| Quotidien, hebdomadaire, événements | 456 000 |
| Uniques | 51 700 |
| Coffres | 292 800 |

## Prestige ✅

Voir [[Rebirth et Prestige]].

| Système | P1 | P2 | P3 | P4 | P5 | P10 |
|---|---|---|---|---|---|---|
| Actuel (garde 25 %) | 44 h | 174 h | 785 h | — | — | 4 152 h |
| Actuel, 25 % des gains dépensés | 57 h | 227 h | 1 039 h | — | — | 5 528 h |
| V2 proposé | 44 h | 148 h | 344 h | 600 h | 985 h | 5 279 h |
| V2 proposé, 25 % dépensés | — | — | 450 h | — | — | 7 032 h |
| Expert, actuel / V2 | — | — | — | — | — | 3 503 h / 4 458 h |

🔒 **Objectif validé :** **P1 → P10 en 1 000 à 1 500 h**. Les coûts du Prestige V2 sont donc à réduire, plus tard.

## Fichiers de simulation

Les scripts Python de simulation (`sim.py`, `sim2.py`, `sim_v2.py`, `prestige.py`, résultats `sim_v2.json`) sont restés dans le dossier temporaire de travail de Claude. ⚠️ **Ils ne sont pas dans le dépôt** et peuvent avoir disparu. Les chiffres ci-dessus viennent de la documentation V2 dans Studio.
