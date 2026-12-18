---
type: game-design
statut: verifie
maj: 2026-12-19
source: En-têtes JeuxCartes, CartesRegles, CartesMulti et modules de jeux ; EconomieConfig.PARTIES ; NOTES_IdeesFutures
tags: [grand-casino, game-design, systeme/cartes, zone/casino, statut/verifie]
---

# Jeux de cartes

Retour : [[Game Design - Vue d'ensemble]].

**Aucune mise, aucun jeton.** On joue pour le plaisir et la récompense dépend du résultat. ✅

## Solo contre l'ordinateur (niveau 2, High Roller Lounge) ✅

- **Huit américain** et **Rami** (`JeuxCartes`, règles et IA dans `CartesRegles`).
- Tables : `Niveau2_PokerRoom`, 20 tables alternant huit américain et rami, ainsi que le salon des cartes.
- Récompense de la catégorie « cartes » : 100 à 600 Crédits. **Seules les victoires rapportent.**
- Mode Défi : l'ordinateur joue mieux. Une victoire paie ×2, une défaite ne fait rien perdre.

## À plusieurs (niveau 3, Diamond Club) ✅

Script `CartesMulti`, ajouté le 23/11/2026.

- **Salle d'attente :** chaises, bouton PRÊT, compte à rebours. L'ordinateur complète la table.
- **Tours de 30 s :** coup automatique si le temps est écoulé. Un joueur parti est remplacé par l'ordinateur.

| Jeu | Joueurs | Règles |
|---|---|---|
| Huit américain | 2 à 10 | Mêmes règles qu'au 2e étage |
| Rami | 2 à 6 | 10 cartes, pioche ou défausse puis défausse |
| Belote | 4, en deux équipes (1 et 3 contre 2 et 4) | Belote classique, partie en 501 points |

- **Tables :** 12 tables de 4 à 10 places (`Niveau3_SalleCartes`).
- **Salons privés :** 4 salons (`SalonPrive_I` à `IV`), ouverts aux amis Roblox et sur invitation.
- **Règles de récompense** (Économie V2, `EconomieConfig.PARTIES`) :
  - aucune récompense si la partie dure **moins de 30 s** ;
  - aucune récompense si le joueur a joué **moins de 3 coups lui-même** (les coups automatiques ne comptent pas) ;
  - **moitié** de la récompense s'il n'y a pas de deuxième vrai joueur au départ.
- Les gains sont répétables : rendement décroissant.
- Missions et XP des compagnons sont branchés sur ces parties.

> [!warning] Non testé ⚠️
> Le test réel à 2 joueurs (invitation, refus d'un non-ami, gains réels, règle des 3 coups) **n'a jamais été fait**. Voir [[Registre des tests]].

## Captures de référence

Captures de travail du 23/11/2026 (non copiées dans le dépôt) : salle d'attente, huit américain à 10 joueurs, choix de couleur, rami (combinaisons), belote (enchères, pli), salon privé, gains.

Voir aussi : [[Jeux d'arcade et mode Défi]].

> [!note] Table de bluff (proposition 💡, 16/12/2026)
> Audit en lecture seule de la future table de bluff du 2e étage (dossier du propriétaire, section 05) : [[Table de bluff - Audit préalable]]. Lot B0 (D-81) : [[Table de bluff - B0 (dossier de conception)]] ; nouveau moteur indépendant, **`CartesMulti` et les jeux du 3e étage ne changent pas**. Il relève les écarts entre `CartesMulti` et les règles prévues (ordinateur, départ, récompense au vainqueur seul, séries). **Rien n'est programmé** ~~ni validé~~.
> **17/12/2026 :** simulations B1 et B1 bis intégrées et décisions D-82 à D-98 inscrites : [[Table de bluff - B1 et B1 bis (simulations)]]. Le moteur `TablesCroupier` est validé (D-82) ; **`CartesMulti` n'est pas modifié** (D-88). ~~B2 n'est pas commencé.~~
> **19/12/2026 :** lots B2 et B3 faits (D-120), validation attendue : [[Table de bluff - B2 et B3 (dossier commun)]]. Architecture proposée du moteur : [[B3-01 Architecture du moteur TablesCroupier]]. Rien n'est programmé ; `CartesMulti` reste inchangé.
