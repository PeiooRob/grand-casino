---
type: game-design
statut: propose
maj: 2026-12-16
source: audit préalable § 11 ; D-81 ; dossier B0
tags: [grand-casino, game-design, decisions, statut/propose]
---

# B0-12 — Décisions à prendre

Retour : [[Table de bluff - B0 (dossier de conception)]].

> [!important] Méthode
> Les 14 choix sont présentés **un par un** au propriétaire, avec options, exemples, avantages et inconvénients, conséquences, difficulté et recommandation argumentée ; **on attend sa réponse avant le suivant** (D-81, point 12). Les décisions nouvelles (N1 à N8) viennent ensuite, de la même façon. **Rien n'est décidé ici.** Chaque réponse sera inscrite dans [[Décisions validées]].

## Les 14 choix de l'audit (mis à jour après D-81)

| N° | Choix | Options | Recommandation 💡 | Remarque depuis D-81 |
|---|---|---|---|---|
| C1 | Moteur | A : étendre `CartesMulti` ; B : nouveau moteur `TablesCroupier` | B | **Principe de B validé (D-81)** : reste à confirmer le périmètre (nom, soirée VIP, `CartesMulti` intact) |
| C2 | Emplacement au 2e étage | P1 Salon des cartes ; P2 aile ouest ou est ; P3 couloirs de l'atrium ; P4 salons Champions | P1 (+ P2 en réserve pour les tables suivantes) | Voir [[B0-03 Implantation au 2e étage]] |
| C3 | Joueur seul | Attendre seulement ; mode Apprentissage séparé sans crédits ; tutoriel animé seul | Attente + mode Apprentissage séparé | Aucun ordinateur dans les parties publiques (D-81) |
| C4 | Paquet et annonces | 32 cartes (7 à As) ; 52 cartes | 32 | Simulations : effet faible sur l'équilibre, gain net de lisibilité sur téléphone |
| C5 | Montants et XP | E1 fixe 300 ; E2 150 × joueurs ; E3 100 × joueurs + 100 ; XP de participation ; chemin de versement de l'XP | E2 ; 10 XP par annonce résolue | À confirmer après les mesures de B5 |
| C6 | Égalités et 0–0 | Partage égal ; départage ; 0–0 sans crédits | Départage puis partage ; aucun crédit si meilleur total 0 | Lié à N1 |
| C7 | Séries | Ex æquo garde son compteur ; parade contre la série gonflée | Garder ; série comptée si un adversaire diffère des 3 dernières parties | — |
| C8 | Scores publics | Fin de chaque tour (dossier) ; fin de partie seulement ; fin de tour à 3-4 et fin de partie à 2 | Fin de tour à 3-4 joueurs, **fin de partie à 2** | À 2, la mise à jour de fin de tour révèle le bluff accepté |
| C9 | Délais et absences | 20 s / 15 s ; coup automatique ; retrait après 2 absences | Comme proposé | — |
| C10 | Panneau « Tables ouvertes » | Information seule ; installation directe depuis le hall | Information + bouton « Y aller » qui guide (flèche au sol), sans téléportation | Plus de vérification d'accès nécessaire au 2e étage (D-81) |
| C11 | Croupier | Prénoms, tenue, animations | 4 prénoms, tenue Art déco, animations propres au jeu | Téléversements sur accord |
| C12 | Reconnexion | Siège libéré ; siège réservé quelques secondes | Libéré tout de suite | — |
| C13 | Lecture de D-01 | Distribution aléatoire acceptée (comme les jeux de cartes existants) | Accepter | La main ne décide jamais des points |
| C14 | « Comment jouer ? » | 3 vignettes ; démonstration du croupier ; les deux | Les deux (vignettes dans le panneau, démonstration pendant l'attente) | — |

## Décisions nouvelles apparues pendant B0

| N° | Décision | Options | Recommandation 💡 |
|---|---|---|---|
| N1 | Variante de règles à essayer en B1 | Dossier (V0) ; V2b « deux valeurs proposées » ; départage seul ; V2b + départage | **V2b + départage**, en gardant V0 comme réglage de secours |
| N2 | Application du plan d'accès aux étages (lot A1) | Marque `libre` (réversible) ; `niveau = 1` (irréversible pour les profils) | Marque `libre`, en lot séparé avant B2 |
| N3 | Neon District et The Vault | Inchangés ; ouverts aussi | Inchangés |
| N4 | Parade contre les ententes | Durée minimale payante ; aucune | Durée minimale payante (90 s à 2 joueurs, +30 s par joueur) |
| N5 | Nombre de tables et placement | 1 à 6 tables ; au hasard ; occupées d'abord | 4 tables ; occupées d'abord ; appel discret |
| N6 | Notifications | Aucune ; discrètes, désactivables | Discrètes, désactivables, au plus une toutes les 3 min |
| N7 | Effets de victoire en vente | Crédits seulement ; crédits et Robux ; aucun | Crédits et Robux, cosmétiques, sans tirage au sort, après B7 |
| N8 | Vocabulaire et présentation | Vocabulaire de casino libre ; vocabulaire de jeu de cartes et de déduction | Jeu de cartes et de déduction : ni jetons, ni pot, ni « mise » ([[B0-13 Conformité Roblox]]) |
