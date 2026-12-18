---
type: game-design
statut: propose
maj: 2026-12-19
source: Transmission-C1-C15-actualise-Mac § 16.12 ; RAPPORT_B1_bis § 16 ; verification/NOTE.txt ; lecture du code et contrôle rejoué sur le PC le 17/12/2026 ; B0-12 ; renvois vers l'étude B1 ter ajoutés le 17/12/2026 (D-100)
tags: [grand-casino, game-design, decisions, systeme/cartes, statut/propose]
---

# B1-03 — Arbitrages avant B2 et défauts des simulations

Retour : [[Table de bluff - B1 et B1 bis (simulations)]] · [[B1-02 Décisions C1 à C15 et statuts]].

> [!important] Rien n'est décidé ici
> - ~~**Les neuf arbitrages ne sont pas validés** (consigne du propriétaire du 17/12/2026, D-99).~~ **18/12/2026** : arbitrages 1, 2, 5 et 6 tranchés ; 3, 8 et 9 (sièges) tranchés dans leur principe ; restent le 4, le 7 (montants provisoires) et l'entente à 3 (colonne « Choix de travail » ci-dessous). Les « recommandations » sont celles du Mac.
> - ~~**Les deux défauts des simulations ne sont pas corrigés** (même consigne).~~ **17/12/2026 (D-100)** : corrigés **dans les simulations**, sur une copie de travail, par l'étude B1 ter. Validation du propriétaire attendue : [[Table de bluff - B1 ter (vérification et corrections)]].
> - **B2 ne commence pas** avant ces arbitrages et l'accord explicite du propriétaire.
> - Cette note garde le constat du 17/12/2026 **avant** correction. Les mesures après correction et les recommandations actualisées, non validées, sont dans [[RAPPORT_B1_ter]].

## 1. Les deux défauts des simulations

Ils ont été signalés par un contrôle externe (dossier `Tests/Table de bluff/B1/verification/`). Sur le PC, le 17/12/2026 :
- ✅ **vus dans le code** ;
- ✅ **reproduits** : `verification.py`, lancé sur une copie hors du dépôt, donne exactement la sortie fournie (`resultats.txt`).

Ce sont des défauts du **simulateur**, pas du jeu : rien n'est programmé dans Roblox.

### K-64 — Les partages entre ex æquo échappent à la protection O4r

- **Rappel.** O4r réduit à 10 % la récompense d'un joueur qui gagne presque toujours contre le même adversaire : à partir de la 6e victoire dans l'heure, si ces victoires font au moins 90 % des parties décidées entre eux.
- **Où.** `bis_7_economie.py`, fonction `heure`, lignes 136 à 163.
  - Une victoire seule applique la protection de rythme et O4r, et compte dans les victoires contre l'adversaire.
  - Un **partage** n'applique que la protection de rythme, et n'est compté nulle part.
- **Effet.** Des comptes complices qui finissent toujours premiers ex æquo ne sont jamais freinés par O4r.
- **Chiffres du contrôle** (scénario extrême de partages systématiques, 300 heures simulées, grille 150/340/600, mort subite A, exclusion à 3 expirations cumulées) :

| Table | Crédits bruts par heure et par premier ex æquo | Versés après l'Économie V2 |
|---|---|---|
| 3 joueurs, rythme d'abus | 7 648 | 6 824 |
| 4 joueurs, rythme d'abus | 11 066 | 8 267 |
| 4 joueurs, rythme typique | 4 608 | 4 608 |

- **Lecture.** La cible d'équilibrage de 6 500 Crédits bruts par heure est dépassée. Le plafond de 9 000 Crédits versés ne l'est pas. Ces chiffres ne disent rien de la fréquence réelle d'un tel abus.
- **Cas voisin, déjà signalé par le Mac** (rapport B1 bis § 10.5) : un nourrissage réglé juste sous 90 % de victoires échappe aussi à O4r, pour environ 7 500 bruts et 6 760 versés par heure.
- **Conséquence.** Les arbitrages 3 et 4 ne peuvent pas être figés tant que ce défaut n'est pas corrigé et rechiffré.
- **Suite (17/12/2026, B1 ter, D-100).** Corrigé dans la copie de travail : O4r traite un partage comme une victoire. Partage à deux : 7 650 → 1 530 Crédits bruts par heure à 3 joueurs, 10 800 → 2 430 à 4. Le cas voisin ci-dessus (rester sous 90 %) **n'est pas arrêté** : 7 800 / 11 220 / 14 100 bruts par heure. Seul un plafond propre à la table tient la cible ; il n'est pas décidé.

### K-65 — En mort subite, un joueur éliminé peut prendre une décision

- **Où.** `bluff.py`, fonction `coup`, lignes 223 à 233.
  - Quand le décideur est absent (déconnexion), son remplaçant est cherché parmi **tous** les joueurs encore actifs, et pas parmi les seuls finalistes (ligne 225).
  - Le test `self.n >= 3` (ligne 227) porte sur la taille de la table, pas sur le nombre de finalistes. Avec 2 finalistes à une table de 3, la décision part chez le joueur éliminé au lieu d'être « croire ».
- **Cas reproduit.** Graine 12, trois joueurs : finalistes 0 et 2 ; une décision de mort subite est prise par le joueur 1.
- **Règle écrite.** La définition de la mort subite (rapport B1 bis § 6.1, point 8) dit le contraire : transmission à un autre **finaliste**, et « croire » s'il n'y a que 2 finalistes. **La règle est juste, le simulateur est faux.**
- **Pourquoi les contrôles du Mac ne l'ont pas vu.** Ils plaçaient le même profil à chaque siège et ne simulaient pas de déconnexion.
- **Conséquence.** Les chiffres de mort subite des parties avec un joueur absent sont à recalculer. L'effet sur les résultats déjà produits est probablement limité à ces parties, mais il ~~**n'a pas été mesuré**~~ a été mesuré le 17/12/2026.
- **Suite (17/12/2026, B1 ter, D-100).** Corrigé dans la copie de travail : seuls les finalistes agissent pendant la mort subite. Le défaut touchait 0,65 à 4,65 % des parties à 3 et 4 joueurs avec un joueur instable. 342 des 359 études de B1 bis sont identiques après correction ; écart maximal 0,28 point.

### Ce que la correction devra montrer (~~non commencée~~ faite le 17/12/2026 dans l'étude B1 ter)

D'après le message de travail du propriétaire pour le Mac (`01-CLAUDE-MAC.txt`, proposition) :
- travailler sur une **copie** du simulateur, sur **une seule machine** ;
- pour K-64 : une protection des partages répétés qui préserve les égalités légitimes et la neutralité des séries ; comparaison avant et après, avec des joueurs honnêtes et des comptes complices ; montants bruts et versés séparés ; cible d'équilibrage distinguée d'un plafond garanti ;
- pour K-65 : tous les remplacements limités aux finalistes encore admissibles ; cas à un seul finaliste connecté, exclusions, reprise, avance stricte, partage ; tests avec des profils **différents** à chaque siège.

## 2. Les neuf arbitrages (transmission § 16.12)

La dernière colonne reprend les **choix de travail** écrits par le propriétaire dans `01-CLAUDE-MAC.txt`. Ce message est une proposition pour le Mac : **il ne vaut pas validation**.

| N° | Question | Recommandation du Mac 💡 | Autre possibilité | Choix de travail du propriétaire (non validé) |
|---|---|---|---|---|
| 1 | Variante de mort subite | **A** : un seul tour, à toutes les tailles de table (égalités 7,6 / 11,3 / 12,3 %) | B : deux tours au plus (3,6 / 5,3 / 5,6 %, parties longues plus longues) ; aucune mort subite (16,5 / 24,0 / 26,1 %) | A. ✅ **Tranché le 18/12/2026 (D-108)** : A, finalistes seulement, avance stricte |
| 2 | Exclusion pour inactivité | **3 expirations cumulées**, avec avertissements | Garder « 2 consécutives ou 3 cumulées » (D-90) | 3 cumulées, en distinguant une déconnexion reconnue de l'inactivité. ✅ **Tranché le 18/12/2026 (D-105)** : 3 cumulées par partie |
| 3 | Protections économiques | **B** (récompense proportionnelle à la durée d'une partie anormalement rapide) **+ O4r à ×0,1** | O4r à ×0,25 ; seuil à 85 % | À tester avec 10 %, sans figer la règle. ✅ **Principe tranché le 18/12/2026 (D-104, D-110)** : plafond de 6 500 et franchise de 3 000, hypothèses privilégiées, montants provisoires |
| 4 | Victoires réduites par O4r | **Neutres** pour les missions, le bonus du jour et les séries | Les compter normalement | Neutres ; séries du gagnant conservées. **Toujours ouvert** (recommandation du 18/12/2026 : reprendre ce choix) |
| 5 | Joker de défi | **En option**, plutôt aux tables de 3 | Pas de joker | Maquette seulement, à 3 joueurs, hors mort subite, désactivé par défaut. ✅ **Tranché le 18/12/2026 (D-114)** |
| 6 | Mesure de l'habileté | **H5s** pour l'habileté ; **H6** (parties 6 à 10) pour la résistance ; seuils inchangés | Garder H5 pour tout | H5s et H6 ; H5 gardé en comparaison. ✅ **Tranché autrement le 18/12/2026 (D-107)** : H6r (parties 6 à 10) indicateur principal d'adaptation ; H5 critère historique ; H5s comparaison |
| 7 | Grille de Crédits | **150 / 340 / 600** | 120 / 300 / 600 | 150 / 340 / 600 provisoire, à recalculer avec A et 3 expirations. ⏳ Montants provisoires jusqu'aux essais (D-110, D-112) |
| 8 | Identifiant de partie | **Écrit dans le profil**, dans la même écriture que les Crédits (🔒 accord technique séparé) | Marque dans une file seulement : doubles versements possibles | Identifiant unique prévu ; aucune modification du profil à ce stade. ✅ **Principe tranché le 18/12/2026 (D-113)** ; étude en B3 |
| 9 | Écarts résiduels acceptés pour la V1 | **Accepter** : sièges entre experts identiques, poids de la main entre experts, entente à 3 | Étudier un remède en B2 | Tolérer pour le prototype ; entente à 3 gardée ouverte pour les essais humains. ✅ **Sièges tranchés le 18/12/2026 (D-111)** ; entente à 3 toujours ouverte |

**Liens avec les défauts :** l'arbitrage 1 dépend de K-65 ; les arbitrages 3 et 4 dépendent de K-64.

## 3. Décisions de B0 encore ouvertes

[[B0-12 Décisions à prendre]] contenait 14 choix (C1 à C14) et 8 décisions nouvelles (N1 à N8). Après la réconciliation :

| Décision de B0 | État |
|---|---|
| C1 à C4, C6 à C8, C10 à C14 | ✅ traitées par D-82 à D-96 |
| C5 (montants et XP) | ⏳ arbitrage 7 |
| C9 (délais et absences) | Principes ✅ D-90 ; seuil d'exclusion : arbitrage 2 ; durées : question R3 |
| N1 (variante de règles) | ✅ écartée : huit valeurs libres (D-96, D-99) |
| N2 (application du plan d'accès : marque `libre`) | 🔒 **ouverte** : autorisation technique séparée (D-99) |
| N3 (Neon District et The Vault inchangés) | **Ouverte** ; D-99 ne parle que du rez-de-chaussée, des étages 1 à 3, du VIP et du toit |
| N4 (durée minimale payante) | Écartée par l'analyse du Mac ; remplacée par l'arbitrage 3 |
| N5 (nombre de tables et placement) | **Ouverte** : question R2 |
| N6 (notifications) | ✅ traitée par D-84 |
| N7 (effets de victoire en vente) | **Ouverte** : question R4 |
| N8 (vocabulaire) | Principe ✅ D-94 ; choix des mots : question R5 |

Les questions R1 à R6 sont dans [[B1-01 Réconciliation B0 et B1]], § 6.

## 4. Ordre proposé (à valider)

1. ~~Corriger K-64 et K-65 sur une copie, avec les résultats avant et après.~~ Fait le 17/12/2026 (D-100) ; validation du propriétaire attendue.
2. Présenter les neuf arbitrages **un par un**, en attendant chaque réponse. L'étude B1 ter y ajoute dix points (A à J) : [[Table de bluff - B1 ter (vérification et corrections)]], § 4.
3. Présenter ensuite les décisions ouvertes de B0 (N2, N3, N5, N7) et les questions R1 à R6. **Fait le 18/12/2026** (avec N8, dans un seul message, à la demande du propriétaire, D-115) : [[Table de bluff - Dernières décisions et organisation de B2 à B7 (proposition)]] ; ~~réponse attendue~~ réponse reçue le 18/12/2026 (D-116 à D-119).
4. Inscrire chaque réponse dans [[Décisions validées]].
5. ~~Commencer B2 seulement sur accord explicite.~~ Accord donné le 18/12/2026 (D-120) ; B2 et B3 faits le 19/12/2026 : [[Table de bluff - B2 et B3 (dossier commun)]]. B4 et B5 attendent une autorisation.
