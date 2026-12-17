---
type: game-design
statut: propose
maj: 2026-12-17
source: dossier § 04, 05, 13 ; D-81 ; bonnes pratiques Roblox (get_best_practices, 16/12/2026)
tags: [grand-casino, game-design, multijoueur, animation, statut/propose]
---

# B0-08 — Social, immersion, croupier, caméra et sons

Retour : [[Table de bluff - B0 (dossier de conception)]].

> [!warning] Mise à jour du 17/12/2026 — les croupiers deviennent des maîtres de jeu
> - Les prénoms proposés ici (un croupier par table) sont remplacés par un personnage attitré **par jeu** : **Victoria — Maîtresse de jeu** pour le bluff ; Édouard, Céleste et Alexander pour les autres (D-92).
> - **Aucune offre en Robux à la table ni dans les résultats** (D-94).
> - Le reste de la note reste une base pour B2 et B5.
>
> Détail : [[B1-01 Réconciliation B0 et B1]].

> [!important] Lecture
> Chaque ligne indique son origine : **📘 prévu** (dossier d'instructions ou D-81) ou **💡 nouvelle idée** (soumise à validation). Rien n'est construit.

## 1. Le croupier

| Élément | Origine | Proposition |
|---|---|---|
| Un croupier par table, prénom affiché | 📘 § 04 | Prénoms français courts et lisibles : Victor, Margaux, Armand, Céleste (un par table) |
| La carte suit sa main, du paquet au joueur ; gestes courts | 📘 § 04 | Distribution ≈ 0,25 s par carte, en arc, synchronisée sur l'heure du serveur |
| Croupier animé | 📘 D-81 | Personnage R15 en tenue Art déco (gilet noir, nœud champagne, brassard laiton). Animations pilotées par le serveur via un graphe d'animation (`AnimationGraph`, `SetParameter`), selon les bonnes pratiques Roblox |
| Phrases du croupier | 💡 | Bulles courtes et neutres : « Mesdames, messieurs, la partie commence », « À Léa d'annoncer », « Croire ou défier ? ». Jamais de vocabulaire de pari (voir [[B0-13 Conformité Roblox]]) |
| Attente animée | 💡 | Mélange du paquet, regard vers les places libres, salut aux arrivants |
| Démonstration des règles | 💡 (C14) | Le croupier joue un coup exemple pendant l'attente |

## 2. Les joueurs à table

| Élément | Origine | Proposition |
|---|---|---|
| Avatar installé face au croupier | 📘 § 04 | Siège `Seat` + invite de proximité, comme `CartesMulti` |
| Animation de réflexion pendant l'annonce et la décision | 📘 D-81 | Main au menton ou cartes tapotées, **identique** pour tout le monde et de durée fixe, afin de ne rien trahir |
| Animation de bluff et de révélation sans fuite | 📘 D-81 | Révélation seulement lors d'un défi. « Croire » joue **toujours** la même animation, que la carte soit vraie ou fausse |
| Réactions facultatives | 📘 D-81 | 6 réactions prédéfinies (sourire, sourcil levé, applaudir, hausser les épaules, « Bien joué ! », « Hmm… »), limitées à 1 toutes les 3 s, désactivables ; **pas de texte libre** |
| Interactions sociales | 📘 D-81 | « Bien joué » en fin de partie ; chat Roblox standard conservé |
| Célébration du vainqueur à la table | 📘 § 05 | Halo doré bref, applaudissements du croupier |
| Effets de victoire personnalisables | 📘 D-81 | Confettis champagne, pluie d'étincelles laiton, éventail de cartes doré… Achetables en crédits ou en Robux, **cosmétiques, sans tirage au sort** |
| Statistiques personnelles | 💡 | Bluffs réussis, défis réussis, victoires, meilleure série (fiche au clic sur un avatar, seulement les données publiques) |

## 3. Spectateurs

| Élément | Origine | Proposition |
|---|---|---|
| Mode spectateur sans information privée | 📘 D-81 | Zone autour de la table (anneau à 6-10 studs) ; on voit les dos des cartes, les annonces, les défis, les scores publics. **Jamais** les mains ni les points privés |
| Places | 💡 | 8 à 12 spectateurs par table ; au-delà, la vue reste possible de plus loin |
| Rejoindre après la partie | 💡 | « Prendre la prochaine place libre » (file d'attente simple, sans priorité payante) |

## 4. Caméra

| Situation | Proposition 💡 |
|---|---|
| Assis à la table | Caméra fixe semi-plongeante (≈ 35°) centrée sur le tapis, le croupier au fond ; adaptée au format de l'écran (plus haute sur téléphone) |
| Libérer la caméra | Bouton ou touche (C / ⓡ manette) pour regarder la salle ; retour automatique à son tour |
| Défi | Léger zoom (≈ 0,4 s) sur la carte retournée, **pour tous** au même moment |
| Spectateur | Caméra normale ; option « Vue de la table » |
| Mouvements | Interpolations courtes ; aucun tremblement ; respect du réglage de confort (mouvement réduit) |

## 5. Sons

| Son | Origine | Proposition 💡 |
|---|---|---|
| Ambiance du salon | 📘 D-81 | Jazz feutré bas, murmures, verres (boucle discrète, spatialisée) |
| Cartes | 📘 D-81 | Mélange, distribution (une note par carte), pose sur le feutre, retournement |
| Table | 📘 D-81 | Petit coup de croupier sur le bois au changement de tour |
| Point privé d'un bluff réussi | 📘 § 05 | Son **local de l'interface**, entendu par l'auteur seul ; aucun son 3D |
| « Croire » | 📘 § 05 | Même son, même durée dans les deux cas |
| Victoire | 💡 | Courte fanfare de cuivres feutrés |
| API | Bonnes pratiques Roblox | Nouvelle API audio (`AudioPlayer`, `AudioEmitter`, `Wire`) pour les sons spatialisés |

## 6. Revanche, amis, retour

| Élément | Origine | Proposition |
|---|---|---|
| « Rejouer à cette table » | 📘 § 04 | Revanche en un clic ; si tous acceptent, départ immédiat |
| Rejoindre des amis | 📘 D-81 | « Rejoindre » dans le panneau quand un ami est assis ; invitation Roblox standard |
| Retour au casino | 📘 D-81 | « Quitter la table » : l'avatar se relève à côté de son siège |
| Revanche « croisée » | 💡 | Proposer de changer de place pour varier les voisins |

## 7. Commandes (PC, téléphone, tablette, manette)

- Système d'actions d'entrée (`InputContext` « TableBluff », priorité au-dessus du déplacement, `Sink`), avec liaisons clavier, manette et boutons tactiles.
- Invites affichées selon `UserInputService.PreferredInput`.
- PC : clic sur la carte, puis sur la valeur ; touches 1-5 (carte), ←/→ (valeur), Entrée (annoncer), C / D (croire / défier).
- Manette : croix (carte), gâchettes (valeur), Ⓐ annoncer, Ⓧ croire, Ⓨ défier, Ⓑ retour.
- Tactile : cartes larges (≥ 56 px), boutons « Je te crois » / « Tu bluffes ! » de 48 px au moins, hors des bords.

## 8. Ce que les maquettes montrent

Les 20 situations des maquettes HTML (dossier `maquettes/` du ZIP) mettent ces éléments en scène, avec la table au centre et une interface discrète. Les éléments 💡 y sont marqués « proposition ».
