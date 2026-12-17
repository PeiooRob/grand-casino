---
type: game-design
statut: propose
maj: 2026-12-17
source: simulations B0 (exemples tirés de simulation_bluff.py, graine fixe) ; règles du dossier § 05
tags: [grand-casino, game-design, systeme/cartes, statut/propose]
---

# B0-04 — Exemples de parties complètes

Retour : [[Table de bluff - B0 (dossier de conception)]].

> [!warning] Mise à jour du 17/12/2026 — exemples d'historique
> Ces parties suivent les règles du dossier d'origine : **seul le joueur suivant décide**. Depuis, le propriétaire a validé le **décideur tournant** (D-97) et les points secrets connus de leur seul propriétaire (D-89). Ces exemples **ne décrivent plus les règles retenues**. De nouveaux exemples seront écrits en B2. Voir [[B1-01 Réconciliation B0 et B1]].

> [!note] Nature
> Parties **simulées** avec les règles du dossier (V0), entre profils programmés. Elles illustrent le déroulé, pas un résultat réel. Durées modélisées.

Rappel des points : vérité crue → personne ; vérité défiée → l'auteur ; bluff cru → l'auteur, **en privé** ; bluff défié → le défieur. Paquet de 32 cartes (7 à As), 5 cartes en main, 3 tours.

## 1. Partie à 2 joueurs — Léa (observatrice) contre Marc (bluffeur)

| Tour | Auteur | Carte posée | Annonce | Décision du suivant | Point | Ce que voit la table |
|---|---|---|---|---|---|---|
| 1 | Léa | 8 | « 8 » | Marc croit | — | Carte au centre, face cachée |
| 1 | Marc | Dame | « Dame » | Léa croit | — | Idem |
| 2 | Léa | 10 | « Dame » | Marc croit | Léa +1 **en privé** | Rien de différent pour Marc |
| 2 | Marc | As | « Dame » | Léa croit | Marc +1 **en privé** | Rien de différent pour Léa |
| 3 | Léa | Roi | « 10 » | Marc croit | Léa +1 en privé | — |
| 3 | Marc | 7 | « 7 » | Léa défie | Marc +1 (vérité défiée) | Retournement : un 7, « C'était vrai : +1 Marc » |

**Résultat :** 2 à 2, victoire partagée. Durée modélisée : 103 s.

Remarques :

- Au 2e tour, Marc annonce « Dame » juste après la Dame de son propre tour 1 : Léa pourrait s'en souvenir. C'est l'information que donne la mémoire.
- **Point faible du dossier à 2 joueurs** : si les scores publics sont mis à jour à la fin de chaque tour, Marc découvre au tour 2 que Léa a marqué, donc qu'elle a bluffé. C'est le choix C8 ([[B0-12 Décisions à prendre]]).
- Avec le départage proposé (§ 4 de [[B0-05 Équilibrage et profondeur]]) : aucun défi réussi ni aucun bluff démasqué de part et d'autre. L'égalité reste : la récompense est partagée.

## 2. Partie à 3 joueurs — Paul (prudent), Inès (agressive), Léa (observatrice)

| Tour | Auteur | Carte | Annonce | Suivant | Décision | Point |
|---|---|---|---|---|---|---|
| 1 | Paul | 9 | « 9 » | Inès | défie | Paul +1 (vérité défiée) |
| 1 | Inès | 8 | « 8 » | Léa | défie | Inès +1 (vérité défiée) |
| 1 | Léa | As | « As » | Paul | croit | — |
| 2 | Paul | Valet | « Valet » | Inès | défie | Paul +1 |
| 2 | Inès | 7 | « 10 » | Léa | défie | **Léa +1 (bluff démasqué)** |
| 2 | Léa | 10 | « As » | Paul | croit | Léa +1 en privé |
| 3 | Paul | Dame | « Dame » | Inès | défie | Paul +1 |
| 3 | Inès | 7 | « 7 » | Léa | défie | Inès +1 |
| 3 | Léa | 10 | « 9 » | Paul | croit | Léa +1 en privé |

**Résultat :** Paul 3, Léa 3, Inès 2. Victoire partagée Paul et Léa. Durée modélisée : 168 s.

- Inès défie à chaque fois : Paul, prudent, dit toujours vrai et marque 3 points sur ses défis. Un joueur qui défie trop nourrit l'auteur honnête.
- Avec le départage : Léa a 1 défi réussi, Paul 0 → **Léa gagne seule**.

## 3. Partie à 4 joueurs — Tom (débutant), Marc (bluffeur), Léa (observatrice), Hugo (expert)

| Tour | Auteur | Carte | Annonce | Suivant | Décision | Point |
|---|---|---|---|---|---|---|
| 1 | Tom | Valet | « Valet » | Marc | croit | — |
| 1 | Marc | 7 | « 7 » | Léa | défie | Marc +1 |
| 1 | Léa | 7 | « Dame » | Hugo | défie | **Hugo +1 (bluff démasqué)** |
| 1 | Hugo | 7 | « 7 » | Tom | croit | — |
| 2 | Tom | 9 | « 9 » | Marc | croit | — |
| 2 | Marc | Valet | « Roi » | Léa | défie | **Léa +1** |
| 2 | Léa | Dame | « Dame » | Hugo | croit | — |
| 2 | Hugo | 9 | « 9 » | Tom | défie | Hugo +1 |
| 3 | Tom | As | « As » | Marc | défie | Tom +1 |
| 3 | Marc | Dame | « Dame » | Léa | défie | Marc +1 |
| 3 | Léa | Roi | « Dame » | Hugo | défie | **Hugo +1** |
| 3 | Hugo | 9 | « 10 » | Tom | croit | Hugo +1 en privé |

**Résultat :** Hugo 4, Marc 2, Léa 1, Tom 1. Hugo gagne seul. Durée modélisée : 215 s.

- Hugo, assis après Léa, la démasque deux fois : à 4 joueurs, **on ne décide que sur l'annonce de son voisin de droite**. La lecture porte donc surtout sur ce voisin.
- Au 3e tour, deux Dames déjà révélées et Léa qui annonce « Dame » : le comptage justifie le défi.
- Pendant les 9 annonces où il ne décide pas, Tom regarde : d'où l'importance d'un rythme court et de l'historique public (situation 12 des maquettes).

## 4. Le même coup avec la variante V2b (deux valeurs proposées)

Le croupier annonce : « **Dame ou Roi** ». Léa tient 7, 9, Dame, As, As.

- Elle peut dire vrai : poser sa Dame et annoncer « Dame ».
- Elle peut bluffer : poser un 7 et annoncer « Roi ».
- Hugo, qui décide, tient deux Rois et sait qu'un Roi a déjà été révélé : il ne reste **qu'un Roi inconnu**. Une annonce « Roi » de Léa est donc probablement un bluff. Une annonce « Dame » est plus crédible.

La valeur proposée change à chaque annonce (Dame/Roi, puis Roi/As, etc.). C'est ce qui rend le comptage utile et le clic au hasard moins efficace.

## 5. Ce que chaque joueur sait pendant un coup

| Moment | Auteur | Suivant (décideur) | Autres joueurs | Spectateurs |
|---|---|---|---|---|
| Choix de la carte | Sa main, la carte choisie | Dos des cartes | Dos | Dos |
| Annonce | La valeur annoncée | La valeur annoncée | Idem | Idem |
| Décision « croire » | « Croit » + son point privé éventuel | « Croit » | « Croit » | « Croit » |
| Décision « défier » | Révélation + point | Idem | Idem | Idem |
| Fin du tour | Scores publics | Idem | Idem | Idem |
