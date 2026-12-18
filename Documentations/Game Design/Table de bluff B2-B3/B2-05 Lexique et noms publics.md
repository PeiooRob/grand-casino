---
type: game-design
statut: propose
maj: 2026-12-18
source: D-94, D-116 (N8) ; note « Dernières décisions et organisation de B2 à B7 » § 2 ; maquettes de B2
tags: [grand-casino, game-design, systeme/cartes, vocabulaire, statut/propose]
---

# B2-05 — Lexique et noms publics

Retour : [[Table de bluff - B2 et B3 (dossier commun)]].

> [!important] Statut
> - Le **lexique** est ✅ validé (D-116, N8 : « Je valide le lexique proposé. »).
> - Les **noms publics** sont des 💡 propositions : le propriétaire a demandé « plusieurs propositions de noms publics pour le jeu, élégants, mémorables et cohérents avec l'univers Grand Casino ». **Aucun n'est choisi.**

## 1. Lexique ✅

| À employer | À éviter |
|---|---|
| annoncer ; « Je te crois » ; « Tu bluffes ! » | miser, mise, parier, pari |
| point public, point secret, tour, révélation | pot, jetons, cagnotte, jackpot, gros lot |
| récompense de victoire, Crédits, revanche | banque, tapis, relancer, se coucher |
| Victoria — Maîtresse de jeu ; place, spectateur | « croupier » pour Victoria ; « gains » pour les Crédits |

Règles d'usage :

- La conformité repose sur les **mécaniques**, jamais sur le vocabulaire (D-94). Le lexique évite seulement de suggérer ce que le jeu n'est pas.
- Tous les textes (table, lutrin, totem, tutoriel, bulles de Victoria) sortiront d'**un seul module de textes**, pour être relus et corrigés en un endroit.
- Le nom interne `TablesCroupier` ne s'affiche jamais à l'écran.
- Le ton reste factuel et courtois. Une réduction de récompense s'explique sans accuser le joueur (D-104).

### Formulations retenues dans les maquettes 💡

| Situation | Texte des maquettes |
|---|---|
| Victoria désigne le décideur | « Lina, à vous : croyez-vous cette annonce ? » |
| Bandeau du décideur | « À vous de décider » |
| Annonce crue (message commun) | « La carte reste cachée. Aucun point visible n'est marqué. » — identique pour une vérité et pour un bluff |
| Point secret (zone privée) | « Bluff réussi : +1 point secret » |
| Bluff démasqué | « Annonce « Roi » : c'était un Huit. +1 point pour Lina. » |
| Vérité défiée | « Annonce « Roi » : c'était bien un Roi. +1 point pour vous. » |
| Premier temps écoulé | « Temps écoulé : votre tour est passé, sans carte ni point. » |
| Deuxième temps écoulé | « Au troisième, vous quitterez cette partie : elle comptera comme une défaite. » |
| Retrait pour inactivité | « Trois temps écoulés. Partie quittée. La partie continue sans vous. » |
| Annonce neutralisée | « Cette annonce est neutralisée. Nous passons à la suivante. » |
| Mort subite | « Mort subite : chacun joue une dernière carte. » |
| Égalité parfaite | « Une seule récompense de victoire est partagée. » |
| Plafond, avertissement | « Encore environ 900 Crédits avant la pause horaire. Cette partie est récompensée normalement. » |
| Plafond, pause | « Vous avez reçu beaucoup de récompenses cette heure-ci aux tables de bluff. Vous pouvez continuer à jouer : la partie, les points et le classement ne changent pas. » |

- Dans les textes destinés au joueur, on dit « temps écoulé » et « retrait », pas « expiration » ni « exclusion ».
- Les chiffres « 900 Crédits » et « 14 min » des écrans du plafond sont des exemples d'affichage, pas des valeurs de réglage.
- Le bandeau existant du salon, « Jeux de cartes · sans mise · pour le plaisir », est conservé : il dit ce que le jeu n'est pas.
- Ces phrases seront relues avec le propriétaire avant B6.

## 2. Noms publics 💡

Le nom s'affiche sur le lutrin, le totem, l'écran de résultat et l'aide. Dans les maquettes, un sélecteur permet d'essayer six noms sur tous les écrans.

| Nom | Ce qu'il évoque | Points forts | Réserves |
|---|---|---|---|
| **Sur Parole** (recommandé) | Croire quelqu'un sur parole : c'est le geste du jeu | Court, français, élégant ; dit la règle sans le mot « bluff » ; se décline (« Jouer Sur Parole ») | Moins immédiat pour un très jeune joueur |
| Le Grand Bluff | Le cœur du jeu, avec l'écho de GRAND CASINO | Compris tout de suite ; mémorable | Plus attendu |
| Double Jeu | Dire une chose, en cacher une autre | Deux mots, sonore | Peut évoquer la tromperie plus que le jeu |
| Parole d'or | La valeur d'une annonce ; l'or de la maison | S'accorde au laiton et au monogramme | Proche de « Sur Parole » |
| Vrai ou Bluff | La question posée au décideur | Très clair, bon pour un tutoriel | Ton plus familier, moins « salon » |
| Bluff Royal | Le Roi, carte emblème des maquettes | Sonne « grande maison » | « Royal » est très utilisé ailleurs |

Autres pistes, non placées dans le sélecteur : « Coup de bluff », « Parole de Roi ».

À éviter :
- « Le Menteur » : nom d'un jeu de cartes traditionnel ; il annoncerait d'autres règles ;
- « Poker face » et tout nom tiré du poker : il suggérerait un jeu de mise ;
- tout nom bâti sur « Secret de Victoria » : il rappellerait une marque existante.

> [!warning] Non vérifié
> La disponibilité de ces noms (marques déposées, jeux Roblox existants du même nom) **n'a pas été vérifiée**. À contrôler avant la publication, pour le nom retenu seulement.

## 3. Où le nom apparaît

| Endroit | Forme |
|---|---|
| Lutrin de la table | « SUR PAROLE · TABLE 1 » |
| Totem du hall | « Sur Parole — 2e étage, salon des cartes » |
| Bandeau de phase | Nom en petit, au-dessus du tour en cours |
| Écran de résultat | Nom et monogramme GC |
| Identifiant technique | `Bluff` (attribut `Jeu`), jamais affiché |

Changer de nom public ne touche donc qu'au module de textes.
