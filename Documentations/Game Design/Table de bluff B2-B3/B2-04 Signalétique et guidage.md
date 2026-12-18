---
type: game-design
statut: propose
maj: 2026-12-18
source: D-84, D-91, D-94, D-116, D-120 ; Transmission-C1-C15-actualise-Mac (C10) ; planche signaletique.html de B2 ; B0-03 Implantation au 2e étage (trajets mesurés en version 517)
tags: [grand-casino, game-design, signaletique, guidage, systeme/cartes, statut/propose]
---

# B2-04 — Signalétique et guidage

Retour : [[Table de bluff - B2 et B3 (dossier commun)]] · planche : `Assets/UI/Table de bluff/maquettes-B2/signaletique.html`.

> [!important] Statut
> - Les principes sont ✅ validés (D-91) : totem du hall à affichage dynamique, quatre actions, guidage local, **ni téléportation, ni déplacement automatique, ni réservation à distance**.
> - Les dessins et les textes de cette note sont des 💡 propositions.
> - **Calendrier** ✅ (D-120) : le totem dynamique vient **après le deuxième jalon**, avec le tutoriel et l'entraînement. La première table jouable n'a besoin que du **lutrin**.
> - Modifier le totem du hall demande une autorisation séparée 🔒 : l'esthétique du hall est définitive (D-79), seule une nécessité fonctionnelle la justifie.

## 1. But

Un joueur qui entre dans le hall doit savoir, en un regard, s'il peut jouer, où, et comment s'y rendre. Il y va **à pied** : le jeu ne le déplace jamais.

## 2. Le totem « Tables ouvertes » : sept états ✅ (D-91)

Le totem existant (`HallS03.Signaletique.TablesOuvertes`) garde son architecture ; seul son affichage devient dynamique. Chaque état porte un symbole **et** un texte : la couleur n'est jamais la seule information.

| État | Symbole | Ce qu'il dit au joueur (exemple de la planche) | Actions proposées 💡 |
|---|---|---|---|
| Libre | ◇ | 0 / 4 · « Aucune partie en cours » | Me guider · Comment jouer ? |
| Recherche de joueurs | ◈ | 2 / 4 · « Deux places libres » | Me guider · Comment jouer ? · Observer |
| Dernière place | ◆ | 3 / 4 · « Une place libre » | Me guider · Observer |
| Départ imminent | ▲ | 4 / 4 · « La partie commence » | Observer |
| En cours | ▶ | 4 / 4 · « Tour 2 sur 3 » | Observer · Me prévenir |
| Résultats et revanche | ★ | 3 / 4 · « Une place va peut-être se libérer » | Me prévenir · Observer |
| Verrouillé | ■ | « Table fermée pour l'instant » | Aucune |

Les sept états sont ✅ validés (D-91) ; la répartition des actions par état est une proposition.

- Les tables qui cherchent des joueurs passent en premier ; seuls les jeux jouables sont affichés.
- **Favoriser les tables occupées** ✅ (D-116) : la table où il manque un joueur est mise en avant. Rien n'est imposé.
- Le serveur donne les disponibilités ; le client dessine. Le totem ne montre **aucune information confidentielle**.

## 3. Les quatre actions ✅

| Action | Effet |
|---|---|
| Me guider | Trace le chemin jusqu'à la table |
| Comment jouer ? | Ouvre les vignettes ; plus tard, lance aussi le tutoriel hors siège |
| Observer | Mène à l'arc des spectateurs |
| Me prévenir | Un seul message quand une place se libère. Expire après la première alerte ou à la fin de la session, sans rien écrire dans le profil |

Aucune action ne réserve une place à distance. Les notifications suivent les limites de D-84 : au plus une toutes les 5 minutes par joueur et toutes les 2 minutes par table, désactivables.

## 4. Le parcours guidé

- Jalons dorés Art déco, dessinés **chez le seul joueur** qui a demandé le guidage.
- Destination, étage et distance affichés ; annulation à tout moment.
- Le joueur choisit l'ascenseur ou l'escalier ; les jalons suivent son choix. Le tracé est suspendu dans la cabine.
- Fin à l'arrivée, après 90 s, ou sur demande.
- Si « réduire les mouvements » est actif, les jalons ne clignotent pas.
- **Changement en route** : si la table se remplit, le joueur est prévenu discrètement et on lui propose une autre table, l'arc des spectateurs, une alerte ou l'annulation. Jamais de redirection sans son accord.

Trajets mesurés dans la version 517 (B0-03, `PathfindingService`) : environ 123 studs depuis les ascenseurs du 2e étage, 25 studs depuis le haut de l'escalier nord. Les escaliers vers le 3e masquent le salon depuis les ascenseurs : d'où le panneau de palier ci-dessous.

## 5. Les repères sur place 💡

| Repère | Où | Ce qu'il dit | Réalisation | Quand |
|---|---|---|---|---|
| Lutrin de table | Devant chaque table | Nom du jeu, numéro de table, places, état | Marbre noir, `SurfaceGui` ; invite pour s'asseoir | **Jalon 1** |
| Plaque du maître de jeu | Sur la table | « Victoria — Maîtresse de jeu » | Chevalet de laiton, texte gravé | Jalon 1 |
| Arc des spectateurs | Au sol, au sud de chaque table | Où se tenir pour regarder | Filet de laiton incrusté, sans collision | Jalon 1 |
| Enseigne du salon | Au-dessus de l'entrée | « SALON DES CARTES » | L'enseigne existante, reprise dans le style du hall | Avec l'habillage du salon |
| Bandeau « sans mise » | Mur du salon | « Jeux de cartes · sans mise · pour le plaisir » | Bandeau existant, conservé | — |
| Panneau de palier | Paliers des ascenseurs et haut de l'escalier nord, 2e étage | « Salon des cartes → » | Plaque noire à filet d'or, comme les panneaux du hall | Avec l'habillage 🔒 |
| Totem du salon | À l'entrée, côté est | Les tables du salon et leur état | Même affichage que le totem du hall, limité au salon | Après le jalon 2 |
| Totem du hall | Hall | Voir § 2 | Affichage dynamique | Après le jalon 2 🔒 |

Le lutrin suffit à la première table : il affiche le même état que le futur totem, à partir des mêmes données du serveur. Le totem ne sera donc qu'un deuxième affichage, sans nouvelle logique.

## 6. Ce que la signalétique ne fait jamais ✅

- Ni téléportation, ni déplacement automatique, ni réservation à distance (D-91).
- Aucune redirection sans l'accord du joueur.
- Aucune information confidentielle : ni main, ni point secret, ni rendement d'un autre joueur.
- Aucun montant affiché en permanence comme un pot ; aucune offre en Robux (D-94). Les récompenses possibles se lisent dans une zone d'information discrète.

## 7. Accès ✅ (D-116, N2 et N3)

- Rez-de-chaussée et étages 1 à 3 accessibles dès la première connexion, avec un réglage réversible ; VIP et toit inchangés ; Neon District et The Vault inchangés.
- **Rien n'est modifié à ce jour** : l'intervention technique A1 attend une autorisation séparée 🔒. Tant qu'elle n'est pas faite, un joueur de niveau inférieur à 10 ne peut pas monter au 2e étage : la signalétique affichera alors l'état « verrouillé » avec la condition d'accès.

## 8. Non vérifié

- Lisibilité du lutrin et des panneaux à distance, de jour comme de nuit.
- Tracé réel des jalons dans les escaliers et autour des ascenseurs.
- Tout cela se contrôle dans Studio, en B5 pour le lutrin, plus tard pour le reste.
