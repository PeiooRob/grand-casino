---
type: game-design
statut: propose
maj: 2026-12-17
source: simulation d'affluence B0 (Tests/Table de bluff/B0/simulation_economie.py, fonction frequentation, 8 h simulées par case)
tags: [grand-casino, game-design, multijoueur, systeme/cartes, statut/propose]
---

# B0-07 — Fréquentation, nombre de tables et remplissage

Retour : [[Table de bluff - B0 (dossier de conception)]].

> [!note] Mise à jour du 17/12/2026 — étude toujours utile
> Ce modèle de fréquentation reste la seule étude sur le sujet. Deux points ont changé :
> - les notifications suivent D-84 : après 30 s d'attente, au plus une toutes les 5 min par joueur et toutes les 2 min par table, désactivables ;
> - le mode Apprentissage séparé devient l'**entraînement facultatif contre Victoria**, sans aucune récompense (D-84).
>
> Le **nombre de tables reste à décider** (questions R1 et R2 de [[B1-01 Réconciliation B0 et B1]]).

> [!caution] Nature des chiffres
> Modèle simplifié, **pas des mesures** : chaque joueur du serveur décide de temps en temps de venir au bluff ; il attend en moyenne 2 min avant de repartir ; il se déclare prêt après 4 à 15 s ; deux fois sur trois, il rejoue. Deux hypothèses d'intérêt : **10 %** et **25 %** du temps de jeu passé au bluff. Tableaux complets : `Tests/Table de bluff/B0/resultats/frequentation.md`.
> Règle du propriétaire respectée : **aucun adversaire contrôlé par ordinateur** dans les parties publiques.

## 1. Deux façons de placer les joueurs

- **Au hasard** : le joueur choisit librement une table.
- **Tables occupées d'abord + appel discret** 💡 : le panneau et l'invite proposent en premier la table où quelqu'un attend déjà ; quand un joueur attend seul, une notification discrète (« Une place vous attend à la table de bluff — 2e étage ») est proposée aux joueurs proches ou à ses amis, au plus une fois toutes les 3 min.

## 2. Résultats (intérêt 10 %, puis 25 %)

Parties par heure sur le serveur, selon le nombre de tables (placement « occupées d'abord »). Entre parenthèses, attente moyenne avant la partie.

| Joueurs sur le serveur | 1 table | 2 tables | 3 tables | 4 tables | 6 tables |
|---|---|---|---|---|---|
| 1 | 0 | 0 | 0 | 0 | 0 |
| 2 | 0 / 0,8 | 0 / 0,6 | 0 / 0,5 | 0,4 / 0,1 | 0 / 0,9 |
| 5 | 0,5 / 5,1 | 1,2 / 6,5 | 0,6 / 5,6 | 1,8 / 4,2 | 1,2 / 6,0 |
| 10 | 2,2 / 11,9 | **6,1 / 14,6** | 2,4 / 13,6 | 3,0 / 14,8 | 2,9 / 16,1 |
| 20 | 9,4 / 19,6 | 10,8 / 30,2 | 10,4 / 35,0 | **14,9 / 38,5** | 11,8 / 38,4 |
| 40 | 17,6 / 19,6 | 22,9 / 39,5 | 26,2 / 56,9 | **31,6 / 68,8** | 31,9 / 76,2 |
| 60 | 18,2 / 19,5 | 32,0 / 39,1 | 42,4 / 59,9 | **44,5 / 76,0** | 48,6 / 105,2 |
| 80 | 20,4 / 19,1 | 37,8 / 39,2 | 51,2 / 57,0 | **58,8 / 77,2** | 65,2 / 113,4 |

(Chaque case : parties / h avec 10 % d'intérêt / avec 25 %.)

Effet du placement « occupées d'abord » (exemples, 10 %) :

| Serveur | Tables | Au hasard | Occupées d'abord |
|---|---|---|---|
| 10 joueurs | 2 | 2,0 parties / h | **6,1** |
| 20 joueurs | 4 | 3,0 | **14,9** |
| 40 joueurs | 4 | 11,1 | **31,6** |
| 80 joueurs | 4 | 37,9 | **58,8** (abandons 28 → 15 / h) |

## 3. Ce que cela montre

1. **Une table saturée plafonne à ≈ 20 parties / h** (≈ 3 min par partie, attente comprise).
2. **Le placement « occupées d'abord » double ou triple le nombre de parties** sur les serveurs de 10 à 40 joueurs, et divise les abandons par deux.
3. **Trop de tables disperse les joueurs** : au hasard, 6 tables font moins bien que 2 sur un serveur de 20.
4. **Sous 5 joueurs, les parties sont rares** (moins de 2 par heure). Sans ordinateur, il faut une autre réponse : apprentissage en solo et invitations d'amis (§ 5).
5. L'attente moyenne reste courte (15 à 40 s) dès qu'une partie se forme.

## 4. Recommandations 💡

| Sujet | Proposition |
|---|---|
| Nombre de tables | **4 tables** dans l'espace du bluff, prévues pour 60 à 80 joueurs ; le moteur gère n'importe quel nombre |
| Ouverture progressive | Les 4 tables existent, mais le panneau n'en **propose** qu'une tant qu'elle n'est pas pleine ou en partie (les autres restent accessibles) |
| Affichage des places | Au-dessus de chaque table : « 2 / 4 · en attente », « Partie en cours · tour 2 / 3 », « Libre » ; même information dans le panneau « Tables ouvertes » du hall |
| Invitations d'amis | Bouton « Inviter un ami » à la table (invitation Roblox standard vers ce serveur) ; « Rejoindre » quand un ami est assis |
| Notifications | Discrètes, hors partie, désactivables, au plus une toutes les 3 min ; jamais pendant une autre partie |
| Remplissage | Le décompte de 10 s à 4 joueurs (dossier) ; à 2 ou 3, départ dès que tous sont prêts |
| Attente avant départ | Proposer « Prêt » dès l'arrivée ; animation d'attente du croupier ; règles en 3 vignettes pendant l'attente |
| Joueur seul | La table reste ouverte (dossier) ; **mode Apprentissage** proposé : partie d'entraînement contre le croupier, **sans crédits ni XP de victoire**, clairement signalée, jamais mélangée aux parties publiques (décision C3) |

## 5. Apprentissage sans adversaire humain

- **Ce que demande le propriétaire** : de vraies parties entre humains ; aucun ordinateur ajouté automatiquement aux parties publiques sans son accord.
- **Ce qui est proposé** (non validé) : un mode Apprentissage à part, choisi par le joueur, avec le croupier qui joue des « mains de démonstration » ; aucune récompense en crédits ; arrêt immédiat si un humain s'assoit à la même table.
- **Alternative** sans aucune partie contre la machine : tutoriel animé seulement (situation 18 des maquettes).

## 6. Limites du modèle

- Intérêt des joueurs inconnu (10 % et 25 % sont des hypothèses).
- Pas de groupes d'amis arrivant ensemble (ils remplissent mieux les tables que le modèle).
- Pas de déplacement physique entre tables.
