---
type: game-design
statut: propose
maj: 2026-12-18
source: D-104, D-110, D-117, D-119 ; Transmission-C1-C15-actualise-Mac (§ 6) ; étude B1 quater (simulations) ; copie Scripts/ de Recompenses, Statistiques et Compagnons (lecture seule, à revérifier dans Studio)
tags: [grand-casino, game-design, economie, systeme/cartes, statut/propose]
---

# B2-07 — Après le plafond : proposition pour Q-25

Retour : [[Table de bluff - B2 et B3 (dossier commun)]] · [[Questions ouvertes]] (Q-25) · [[Économie V2]].

> [!caution] Proposition — non validée
> - Demande du propriétaire (D-117) : « Je souhaite conserver un intérêt à jouer après le plafond de Crédits, mais sans permettre une exploitation illimitée de l'XP. Présente dans B2 une solution équilibrée pour Q-25, incluant les missions, les compagnons, les séries et le bonus quotidien. **Ne considère pas encore cette solution comme définitivement validée.** »
> - Tout ce qui suit est une 💡 proposition. Les chiffres sont des **hypothèses**, à régler en B7 puis avec de vrais joueurs.
> - **Rien n'est modifié** : ni profils, ni Économie V2, ni scripts. Aucune nouvelle simulation n'a été lancée.

## 1. Ce qui est déjà décidé ✅

| Décision | Contenu |
|---|---|
| D-104 | Plafond réel de 6 500 Crédits bruts par compte sur 60 minutes glissantes, commun aux tables de bluff. Montant provisoire. Le joueur continue à jouer après le plafond ; il connaît son rendement avant la partie ; avertissement discret ; temps avant le retour affiché ; aucune accusation ; affichage Art déco ; le compteur suit le joueur |
| D-110 | Franchise de 3 000 Crédits bruts avant la réduction O4r : hypothèse privilégiée |
| D-117 | L'XP de victoire **suit les réductions O4r** |
| D-119 | Les victoires réduites par O4r sont **neutres** pour les missions, le bonus quotidien et les séries |
| Économie V2 | Inchangée (rendement par tranches, plafond de versement de 9 000) |

Deux mécanismes à ne pas confondre :

- **O4r** vise un comportement : dominer à répétition le même adversaire. Il réduit la récompense.
- **Le plafond** vise un volume : beaucoup de Crédits en une heure, même honnêtement. Il met les Crédits en pause.

## 2. La proposition 💡

| Élément | Avant le plafond | Victoire réduite par O4r | **Après le plafond** (victoire ordinaire) |
|---|---|---|---|
| Crédits de victoire | Selon la grille | Réduits sur la fraction concernée | **0**, avec le temps avant le retour affiché |
| XP de victoire | Proportionnelle aux Crédits versés | Suit la réduction ✅ | **Demi-taux**, dans un plafond propre d'environ **300 XP par heure glissante** |
| XP de participation | Barème habituel (25, puis dégressif) | Inchangée | **Inchangée**, même barème |
| Missions | Victoire comptée | Neutre ✅ | **Victoire comptée** |
| Séries | Hausse | Neutre ✅ | **Hausse**, aux conditions habituelles (registre de 24 h pour la série globale) |
| Bonus de la première victoire du jour | Donné | Neutre ✅ | **Donné**, inchangé |
| Compagnons | Règles existantes | XP de partie seulement, sans bonus de victoire | **Règles existantes, inchangées** |
| Classements, records | Comptés | Non décidé : à préciser en B7 | **Comptés** |

En une phrase : **après le plafond, on ne reçoit plus de Crédits, mais la partie reste une vraie partie** ; l'XP continue au ralenti et s'arrête à son tour.

### Pourquoi le demi-taux et un plafond d'XP

- L'XP de victoire vaut aujourd'hui 0,2 XP par Crédit versé (réglage de l'Économie V2, d'après la copie `Scripts/`). Une victoire à quatre joueurs donne donc 120 XP ; à demi-taux, 60 XP.
- Avant le plafond, 6 500 Crédits bruts représentent au plus environ 1 300 XP de victoire par heure. Avec 300 XP de plus, l'heure la plus rentable possible monte à environ 1 600 XP de victoire : **+23 % au maximum**, et pas davantage.
- Au-delà de ces 300 XP : plus d'XP de victoire jusqu'au retour des récompenses. Missions, séries, compagnons et records continuent.
- L'XP de participation garde son propre barème (302 XP par heure au plus), qui existe déjà pour la même raison.

### Qui atteint le plafond ?

D'après les simulations de B1 bis (modèle, pas une mesure) : un joueur au rythme typique reçoit de 2 100 à 2 500 Crédits bruts par heure, loin du plafond. Un joueur qui gagnerait **toutes** ses parties à quatre joueurs l'atteindrait en 36 minutes environ (calcul : 600 Crédits toutes les 201 secondes). Le plafond touche donc peu de joueurs, et surtout les plus forts : d'où l'importance de leur laisser une raison de rester.

## 3. Trois solutions comparées

| Solution | Intérêt à continuer | Risque d'exploitation de l'XP | Simplicité pour le joueur |
|---|---|---|---|
| A · Plus rien après le plafond (ni Crédits, ni XP de victoire) | Faible : il reste les missions, les séries et le plaisir | Aucun | Très simple |
| **B · Demi-taux, plafonné à 300 XP par heure** (proposée) | Réel, mais borné | Borné : +23 % au plus | Une phrase : « l'XP continue au ralenti » |
| C · XP de victoire entière, sans limite | Fort | **Illimité** : écarté par la demande du propriétaire | Simple |

## 4. Résistance aux abus (raisonnement, non simulé)

| Manœuvre | Ce qui la limite |
|---|---|
| Comptes complices qui font gagner toujours le même | O4r : victoires réduites à partir de la franchise, donc XP réduite (D-117) et neutres pour missions, bonus et séries (D-119) |
| Changer d'adversaires complices pour éviter O4r | Le plafond de 6 500 tient ; ensuite l'XP est bornée à 300 par heure |
| Changer de serveur | Les compteurs suivent le joueur (D-113, D-117) 🔒 |
| Gonfler la série globale | Un adversaire ne compte qu'une fois par 24 h (T6) |
| Répéter la « première victoire du jour » | Une seule par jour : inchangé |
| Gonfler les missions après le plafond | Possible seulement par de vraies victoires non réduites par O4r, donc contre des adversaires variés |

⚠️ Limite connue (B1 quater) : aucune protection ne limite le total d'un **groupe** de comptes qui gagnent à tour de rôle. La proposition ne change rien à ce point.

## 5. Ce que voit le joueur

Écran « Plafond horaire » des maquettes, en deux temps :

1. **Avertissement discret**, avant la partie : « Encore environ 900 Crédits avant la pause horaire. Cette partie est récompensée normalement. »
2. **Pause** : « Récompenses en Crédits — en pause · retour dans 14 min », suivi de ce qui continue, et d'un bouton « Jouer quand même ».

Règles d'affichage ✅ :
- l'indication ne change **jamais pendant une partie**, seulement entre deux parties (D-89) : sinon elle pourrait trahir un résultat ;
- aucun mot d'accusation (D-104) ;
- un simple indicateur près du lutrin, pas un compteur de Crédits permanent (D-94).

## 6. Précisions à trancher en B7 💡

| Question | Proposition |
|---|---|
| La victoire qui franchit le plafond | Versée à hauteur du reliquat ; le reste suit la règle « après le plafond » |
| Partage après le plafond | Chaque part suit la même règle |
| Ordre des protections | Partie anormalement rapide, puis O4r (au-delà de la franchise), puis plafond, puis rendement de l'Économie V2 |
| XP d'une victoire à la fois réduite par O4r et après le plafond | La règle la plus stricte s'applique : celle d'O4r |
| Effet sur l'Économie V2 | Aucun : le plafond de la table s'applique au montant brut, avant le rendement, qui reste inchangé |

## 7. Ce que la proposition demandera techniquement 🔒

Rien avant B7. Ensuite, sur autorisations séparées ([[B3-06 Autorisations nécessaires]]) :

- un compteur d'XP de victoire « après plafond » par heure glissante, rangé avec les autres compteurs de protection ;
- un résultat « neutre » dans `Statistiques` (déjà nécessaire pour D-88) ;
- aucun changement dans `Recompenses` ni dans l'Économie V2 : l'adaptateur de la table calcule les montants et appelle les fonctions existantes.

## 8. Non vérifié

- Aucune simulation de cette proposition : D-115 écarte toute nouvelle campagne avant une version jouable.
- Les valeurs de la copie `Scripts/` (0,2 XP par Crédit, XP des compagnons, bonus du jour de 50 XP) sont à relire dans Studio avant B7.
- Le ressenti d'un joueur plafonné ne se mesure qu'avec de vrais joueurs.
