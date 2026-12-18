---
type: architecture
statut: propose
maj: 2026-12-18
source: D-83, D-92, D-97, D-116, D-120 ; note « Dernières décisions et organisation de B2 à B7 » § 6 ; B0-03 et B0-10 ; skills roblox-architecture et grand-casino-ajout-decor
tags: [grand-casino, architecture, decor, systeme/cartes, statut/propose]
---

# B3-04 — Contrat entre le décor et le moteur

Retour : [[Table de bluff - B2 et B3 (dossier commun)]] · décor : [[B2-03 Direction artistique et propositions visuelles]] · moteur : [[B3-01 Architecture du moteur TablesCroupier]].

> [!important] À quoi sert ce contrat
> - Il fixe **les noms et les repères** qu'une table doit porter pour que le moteur la fasse fonctionner. Tout le reste appartient au décor.
> - Grâce à lui, le moteur (B4) et le décor (B5) avancent **en parallèle**, sans reprise (D-120).
> - C'est une 💡 proposition. **Rien n'est construit** ; aucun objet n'existe dans Studio.

## 1. Le modèle de table

Un `Model` par table, dans un dossier dédié du salon des cartes.

| Élément | Valeur | Rôle |
|---|---|---|
| Nom | `TableBluff_1`, `TableBluff_2`… | Lisible dans l'Explorateur |
| Étiquette (`CollectionService`) | `TableCroupier` | C'est par elle que le moteur trouve la table |
| Attribut `Jeu` | `"Bluff"` | Choisit le module de règles |
| Attribut `Numero` | `1`, `2`… | Affiché sur le lutrin |
| Attribut `Active` | `true` ou `false` | `false` : table visible mais fermée (état « verrouillé ») |
| `PrimaryPart` | Le plateau | Pivot du modèle |

Le moteur écrit lui-même, sur ce modèle, des attributs **publics** lus par le lutrin et le totem : `Etat`, `Places`, `Occupes`, `Tour`. Le décor ne les crée pas et ne les modifie pas.

## 2. Les éléments obligatoires

Noms exacts. Les repères sont des `Attachment` placés sur le plateau (ou de petites pièces invisibles) ; seule leur position et leur orientation comptent.

| Chemin dans le modèle | Type | Rôle |
|---|---|---|
| `Sieges/Siege1` à `Siege4` | `Seat` | Les quatre places. Attribut `Numero` de 1 à 4 |
| `Reperes/Centre` | Repère | Centre du feutre ; référence de toutes les distances |
| `Reperes/Pioche` | Repère | Où repose le paquet, devant le maître de jeu |
| `Reperes/Main1` à `Main4` | Repère | Devant chaque siège : l'éventail de dos de ce joueur |
| `Reperes/Carte1` à `Carte4` | Repère | Où chaque joueur pose sa carte annoncée |
| `Reperes/Revelation` | Repère | Où la carte défiée est retournée et montrée |
| `Reperes/MaitreDeJeu` | Repère | Où se tient le maître de jeu, tourné vers le centre |
| `Reperes/Camera1` à `Camera4` | Repère | Vue de table de chaque siège |
| `Reperes/CameraSpectateur` | Repère | Vue des spectateurs |
| `Halos/Halo1` à `Halo4` | Pièce | Anneau discret qui s'éclaire quand ce siège est désigné. Surface `Neon`, **pas** une lumière |
| `Lutrin/Ecran` | Pièce avec `SurfaceGui` | Nom du jeu, numéro, places, état ; invite pour s'asseoir |
| `Plaque/Texte` | Pièce avec `SurfaceGui` | « Victoria — Maîtresse de jeu » |
| `Spectateurs` | Pièce invisible, sans collision | Zone de l'arc des spectateurs |
| `MaitreDeJeu` | `Model` (personnage R15) | Le maître de jeu. Attributs `Prenom` et `Titre` |

Éléments facultatifs : `Lumiere` (la seule lumière réelle de la table, étiquetée `LumiereCasino`) ; `Tapis`, `Decor` (tout ce que le décor veut ajouter).

## 3. Conventions

| Convention | Règle |
|---|---|
| Numérotation des sièges | De 1 à 4, dans le sens des aiguilles d'une montre vu de dessus, en partant du siège à la **gauche du maître de jeu**. L'ordre visuel est fixe (D-97) |
| Orientation des repères | L'axe « avant » pointe vers `Centre` ; l'axe « haut » vers le plafond |
| Hauteur des repères de cartes | Sur le feutre ; le moteur ajoute l'épaisseur de la carte |
| Caméras | Placées par le décor, à hauteur d'yeux d'un joueur assis, légèrement en arrière. Aucune caméra ne doit voir derrière un autre joueur de près |
| Taille | Diamètre du feutre d'environ 12 studs ; cartes posées d'environ 1,4 × 2 studs (💡 à régler sur captures en B5) |
| Ancrage | Tout est ancré. Aucune physique |
| Collisions | Sièges et plateau solides ; repères, halos et zone des spectateurs sans collision, sans détection de rayon |
| Lumières | Au plus une lumière réelle par table, étiquetée `LumiereCasino` |

## 4. Ce que fait le moteur avec ces éléments

| Élément | Usage |
|---|---|
| Sièges | Détecte qui s'assoit ; attribue la place ; rassoit un joueur qui se lève en cours de partie |
| Repères de cartes | Chaque **client** y dessine ses cartes locales (dos seulement pour les autres) |
| `Revelation` | Seul endroit où une face de carte apparaît dans la 3D, après un défi |
| Halos | Désignation du décideur par Victoria ; halo doré des finalistes en mort subite |
| Caméras | Vue de table du joueur assis ; vue du spectateur |
| Lutrin, plaque | Textes écrits par le client, à partir des attributs publics et du module de textes |
| `MaitreDeJeu` | Gestes et bulles, joués sur chaque client d'après les ordres datés du serveur |
| `Spectateurs` | Un joueur dans la zone peut demander à observer |

Le moteur **ne crée aucun décor** et ne déplace aucune pièce du décor. Il ne crée que les cartes, côté client, dans un dossier à lui.

## 5. Ce que le décor peut changer librement

Forme de la table (ronde, octogone), feutre, matières, sièges, tapis, murs, appliques, apparence du maître de jeu, position de la table dans le salon : **tout**, tant que les éléments du § 2 existent avec leurs noms. Passer de la variante A à la variante C de Victoria, ou de la table ronde à l'octogone, ne demande aucune modification du moteur.

## 6. Contrôle automatique

Au démarrage, et à chaque table ajoutée, le module `Tables` vérifie le modèle :

- chaque élément obligatoire est présent, avec le bon type ;
- les quatre sièges portent les numéros 1 à 4, sans doublon ;
- les repères sont à une distance plausible du centre ;
- l'attribut `Jeu` correspond à un module de règles existant.

Une table qui échoue **n'est pas activée** : le moteur écrit la liste de ce qui manque dans la sortie et continue avec les autres tables. La passerelle de diagnostic expose le même contrôle (`valider`), pour que le décor puisse être vérifié sans lancer de partie.

## 7. Travailler en parallèle

| Besoin | Solution |
|---|---|
| Essayer le moteur avant que le décor existe | Une **table d'essai** minimale (plateau, quatre sièges, repères), créée par la passerelle de diagnostic pendant l'essai et retirée avant la sauvegarde |
| Vérifier le décor avant que le moteur soit fini | Le contrôle du § 6, plus des captures depuis les repères de caméra |
| Assembler | Poser l'étiquette `TableCroupier` sur la table du décor : le moteur la prend en charge |
| Deuxième table | Un deuxième modèle conforme ; aucun code nouveau |

## 8. Le maître de jeu

| Point | Règle |
|---|---|
| Modèle | Personnage R15, racine ancrée, sans script propre |
| Attributs | `Prenom = "Victoria"`, `Titre = "Maîtresse de jeu"` (deuxième table : le prénom choisi) |
| Animations | Repos en boucle ; gestes calculés pour distribuer, désigner, retourner (D-92) |
| Confidentialité | Aucun geste, regard ni délai ne dépend d'une carte cachée (D-96) |
| Essais | Victoria peut être dupliquée à la deuxième table **pendant les essais seulement** (D-116) |

## 9. À mesurer en B5

- Nombre de pièces par table (estimation de B0 : 120 à 180).
- Lisibilité depuis chaque repère de caméra, sur ordinateur et sur téléphone.
- Position exacte des trois postes du salon (x = −23, 0 et +23 ; z ≈ 79, d'après le relevé de B0) et passages à pied autour.
