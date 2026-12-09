---
type: game-design
statut: verifie
maj: 2026-12-09
source: CasinoConfig.CLASSEMENTS ; en-têtes Classements, PodiumsClassements ; DOC_EconomieGrandCasino_V2 ; DOC_ArchitectureAilePrestige
tags: [grand-casino, game-design, statut/verifie]
---

# Classements

Retour : [[Game Design - Vue d'ensemble]].

## Classements mondiaux du casino ✅

Top 100, OrderedDataStore, fenêtre **LEADERBOARD**.

| Id | Nom | Unité | Podium dans le hall |
|---|---|---|---|
| `richesse` | **Solde actuel** (anciennement « Les plus riches ») | Crédits | oui |
| `fortune` | **Fortune cumulée** (nouveau en V2) | Crédits gagnés | non |
| `niveau` | Niveau | XP | oui |
| `serie` | Meilleure série | victoires | oui |
| `temps` | Temps de jeu | heures | oui |
| `prestige` | Prestige | rebirths | non |
| `collection` | Collectionneurs | points | oui |
| `jeu_<id>` | Meilleur score par jeu | points | non |

- **Écriture :** au plus toutes les 2 min par joueur et par classement, et seulement si la valeur a changé.
- **Lecture :** toutes les 5 min.
- **Pourquoi deux classements de richesse** (décision V2) : acheter ou faire un Rebirth fait baisser le solde, mais **ne pénalise pas** au classement de la fortune cumulée.
- **Podiums du hall :** 4 podiums (richesse, niveau, série, temps) avec Top 10 et statues des 3 premiers.

⚠️ Le code de `PodiumsClassements` n'a pas été relu pour vérifier s'il existe aussi un podium « collection ». La configuration indique `podium = true` pour la collection, mais 4 podiums seulement existent dans le hall.

## Classements de l'Aile Prestige ✅

- Un par mini-jeu : `AilePrestige_<ID>_v1` (meilleure valeur entière). Top 5 diffusé toutes les 5 min sur les panneaux « Meilleurs du salon ».
- Épreuve Rubis : `AilePrestige_EpreuveRubis_v1`. Le temps est encodé en `10 000 000 − centièmes`, pour que la valeur augmente quand le temps baisse.
- **Jamais écrits depuis Studio ni pour un profil de test.** L'écriture réelle n'a donc **jamais été testée**.

## Autres affichages
- Mur des légendes (Grand Palace) : classement Prestige.
- Mur des compagnons (VIP Lounge) : Top 10 richesse.
