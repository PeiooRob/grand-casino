# B1 — Simulations de la table de bluff (16/12/2026)

## 0. Cadre
- **État vérifié en lecture seule :** dépôt propre (HEAD `7ead537` = `origin/main`), Studio en mode Edit, place conforme à la v517. Aucun objet « bluff ». `ModeTestStudio` inactif.
- **Rien n'a été modifié :** ni Studio, ni le dépôt. Aucun commit ni push.
- **Dossier de travail, hors dépôt :** `~/Projets Roblox/grand-casino-B1/`.
  - Simulateur : `bluff.py` (règles et profils) et `sim.py` (lanceur).
  - Scripts d'étapes : `etape0_1b.py`, `etape1s_2_3.py`, `etape1c.py`, `etape2b_5_6_7_9.py`, `etape4_8.py`, `complements.py`, `relances.py`.
  - Résultats : 365 fichiers JSON dans `resultats/`, plus `resultats_etapes_2b_9.txt` et `resultats_etapes_4_8.txt`.
- **Méthode :**
  - l'unité statistique est la donne ; les parties d'une même donne sont jouées en miroir ;
  - les variantes sont comparées par paires sur les mêmes donnes ;
  - intervalles à 95 % ; graine 2026 ; relances sur de nouvelles donnes (graines 7777 et 8888, à partir de la donne 1 000 000) ;
  - 10 000 donnes pour le tri, 50 000 pour les sièges, 40 000 à 200 000 pour les relances.
- **Contrôles faits avant les essais :**
  - `p_tient` est conforme au calcul exact ;
  - vue légale : 1 329 vues identiques sur 1 329 essais. Aucun joueur simulé ne voit d'information secrète.
- **Règle de référence des étapes 5 à 9 :** décideur tournant, premier annonceur tourné entre les tours, expiration « croire ».

## 1. Verdict
1. **Le cœur des règles tient.**
   - Le poids de la main est nul.
   - Le décideur tournant est nettement meilleur que le décideur fixe.
   - L'option « croire » neutralise l'abus d'expiration.
   - L'option C du forfait est la seule à respecter tous les invariants.
2. **L'expérimenté H5 tel que validé n'est pas une bonne référence.** Il ne bat pas le débutant (50,2 %).
   - Une variante de sensibilité, H5s (seuil + 0,10), atteint 64,8 %, dans la cible.
   - En revanche, **aucun** expérimenté à stratégie fixe ne résiste à tous les profils purs.
   - Seul un joueur qui s'adapte (H6) les bat tous. C'est la nature normale d'un jeu de bluff, mais deux indicateurs du protocole sont à reformuler.
3. **Les égalités sont trop fréquentes à 3 et 4 joueurs** (23,8 % et 26,2 % après départage). La mort subite les ramène à 5,7 % et 6,3 %.
4. **Aucune variante de la valeur à l'honneur ne passe les seuils.** Selon C15, on garde les huit valeurs sans bonus.
5. **L'économie a deux failles d'abus :**
   - les parties éclair entre comptes complices, faute de durée minimale ;
   - le « nourrissage » d'un compte principal.

   Les ententes à la table restent, elles, dans les seuils (sauf la paire complice à 3 joueurs, au § 2.2).

## 2. Résultats par étape

### Étape 0 — Recette ✅
Les valeurs simulées sont conformes au calcul exact (joueurs H3, décideur suivant).

| Joueurs | Égalités avant départage | Égalités après départage | Score nul |
|---|---|---|---|
| 2 | 23,1 ± 0,6 % | 17,2 ± 0,5 % | 0,83 % |
| 3 | 33,4 ± 0,5 % | 20,6 ± 0,5 % | 0,08 % |
| 4 | 38,2 ± 0,5 % | 21,4 ± 0,4 % | 0,01 % |

### Étape 1 — Duel de référence et sensibilité de H5

**Référence telle que validée :**
- H5 contre H1 : 50,2 ± 0,7 %. ❌ (rejet sous 58 %)
- H0 contre H5 : 31,1 %. ✅ (≤ 35 %)
- P1 contre H5 : 61,7 %. ❌ (≥ 55 %)
- P2 contre H5 : 60,6 %. ❌
- Score nul entre deux H1 : 14,4 % (théorie : 14,22 %).

**Sensibilité exigée par le protocole** (b0 de 0,25 à 0,40, seuil ± 0,10 ; duel, 10 000 donnes) :

| b0 | Seuil | Variante contre H1 | H0 contre la variante | Meilleur profil pur contre la variante |
|---|---|---|---|---|
| 0,25 | 0,23 | 50,2 | 30,8 | 61,8 |
| 0,25 | 0,33 | 64,5 | 72,0 | 83,5 |
| 0,25 | 0,43 | 66,9 | 84,5 | 97,6 |
| 0,33 | 0,23 | 31,7 | 3,8 | 97,3 |
| **0,33** | **0,33 (H5 validé)** | **50,2** | **31,0** | **61,7** |
| **0,33** | **0,43 (H5s)** | **64,5** | **72,0** | **83,5** |
| 0,40 | 0,23 | 31,2 | 3,2 | 97,8 |
| 0,40 | 0,33 | 32,1 | 4,5 | 97,0 |
| 0,40 | 0,43 | 61,4 | 68,9 | 82,0 |

- **Une règle à seuil fixe bascule d'un extrême à l'autre :**
  - quand elle défie beaucoup, elle est battue par ceux qui disent toujours vrai (P1, P2) ;
  - quand elle croit beaucoup, elle est battue par ceux qui bluffent toujours (P3, H0).
- **Aucun réglage ne passe les trois indicateurs à la fois.**
- **H6 (adaptatif, séries de 5 parties) bat tous les profils purs :**
  - contre P1 : 77,9 % ; P2 : 76,1 % ; P3 : 93,2 % ; P4 : 91,6 % ; H0 : 88,7 % ;
  - contre H1 : 60,2 %, dans la zone entre le rejet (58 %) et l'acceptation (62 %) ;
  - contre H5 : 49,5 %.
- **Conclusion :** aucune stratégie pure ne domine un joueur qui s'adapte. C'est la propriété voulue pour un jeu de bluff. Les indicateurs « profil pur contre H5 » et « H0 contre H5 » mesurent le robot, pas le jeu.

### Étape 2 — Décideur, premier annonceur, sièges, ententes

**2.1 Décideur fixe ou tournant** (H5, 10 000 donnes) : **tournant confirmé.**

| Mesure | Fixe | Tournant |
|---|---|---|
| Un débutant (H1) à la table : écart entre les H5, à 3 joueurs | 7,2 points | 0,3 point |
| Même mesure à 4 joueurs | 14,5 points | 1,5 point |
| Paire complice X4 : part de l'inconnu (en % de sa part équitable), voisins à 3 joueurs | 56 % | 68 % |
| Même mesure, voisins à 4 joueurs | 80 % | 93 % |
| Même mesure, face à face à 4 joueurs | 100 % | 94 % |

**2.2 Premier annonceur.** Écart maximal au partage égal, joueurs identiques, 50 000 donnes, intervalle d'environ ± 0,35 point :

| Profil | 2 joueurs, premier fixe / tourné | 3 joueurs, fixe / tourné | 4 joueurs, fixe / tourné |
|---|---|---|---|
| H5 | 2,42 / 0,74 | 3,50 / 1,16 | 2,78 / 2,41 |
| H5s | 0,92 / 1,20 | 2,44 / 2,05 | 1,93 / 2,30 |
| Population | 0,36 / 0,27 | 0,18 / 0,19 | 0,49 / 0,13 |

- **Relance à 3 joueurs** (premier tourné, 200 000 nouvelles donnes) :
  - H5 : 1,35 ± 0,19 point → **indéterminé** ;
  - H5s : 2,10 ± 0,17 point → entre les seuils de 1,5 et 3 points.
- **Lecture :**
  - avec des joueurs variés, les sièges sont équitables (≤ 0,5 point) ;
  - entre experts identiques, un résidu de 1 à 2,4 points par partie subsiste à 3 et 4 joueurs, quelle que soit l'option.
  - Il se compense exactement sur un cycle de n parties si le siège de départ tourne aussi d'une partie à l'autre. Mesure en miroir H5 contre H5 : 50,1 %.
- **Annonces et décisions :** sans absence, chacun fait exactement 3 annonces et 3 décisions dans 100 % des parties.
- **Paires complices, avec la règle retenue :**
  - 3 joueurs : part de l'inconnu = **69,2 % de sa part équitable** (intervalle de 68,6 à 69,9 %, 40 000 nouvelles donnes). C'est sous l'objectif de 70 %, loin du rejet à 50 % ;
  - 4 joueurs : 92 % (voisins), 94 % (face à face), 92 % (3 complices contre 1). ✅

### Étape 3 — Expirations
Part de victoire du profil X1 (il laisse expirer ses 2 premières décisions) contre H5. Part équitable : 50 % en duel, 33,3 % à 3 joueurs.

| Solution | Duel | 3 joueurs |
|---|---|---|
| Annulation | **62,3 % ❌** | 29,3 % |
| Croire | 48,4 % ✅ | 22,5 % |
| Point de forfait | 20,4 % | 13,3 % |
| Transmission | 48,4 % (revient à « croire » en duel) | 15,0 % |
| Départage | **58,1 % ❌** | 24,0 % |

- **Combinaison prioritaire** (« croire » pour un présent silencieux, transmission pour un absent) : **aucun gain pour l'abus.**
- **Annulation et départage récompensent le silence en duel :** à écarter.
- **Avec le premier annonceur tourné,** l'ordre des tours place parfois deux décisions consécutives. La règle « 2 expirations consécutives » exclut alors X1 dans 50 % des duels (sa part tombe à 36,3 %).
- **Joueur inactif X6 :**
  - en duel, il est exclu et la partie s'arrête (100 %), puis suit l'option de forfait ;
  - à 3 et 4 joueurs, la partie continue, et 0 % des présents restent sans occasion de décider.
  - La « part » de X6 en duel (33 %) est un artefact de mesure : par la règle C9, l'exclusion est une défaite.

### Étape 4 — Départs (énumération complète, sans tirage)
États énumérés : 3 744 (2 à 4 joueurs ; gel après 0, 1 ou 2 tours complets ; totaux de 0 à 3, secrets inclus ; chaque siège restant).

| Option (dernier restant) | Invariant 2 | Invariant 3 | Invariant 4 | Invariant 9 |
|---|---|---|---|---|
| A | 198 violations | 0 | 0 | 0 |
| B (référence) | 0 | 0 | 0 | **1 050 violations** |
| **C** | **0** | **0** | **0** | **0** |
| **C + prorata** | **0** | **0** | **0** | **0** |
| D + prorata | 198 violations | 0 | 0 | 0 |

- **Invariant 1 et meneur déconnecté :** respectés par construction (le partant ne reçoit rien).
- **Méthodes de palier 1, 2a, 2b et 3 :** l'invariant 4 est respecté. Le palier reste au plus à 0,83 à 0,92 fois G(n0) selon la grille.
- **Gain par minute** (rythme typique, tous les comptes de la table complices) :
  - en duel, C **sans** prorata donne 1,42 fois une partie complète ❌ ; C **avec** prorata, 0,95 fois ✅ ;
  - à 3 et 4 joueurs, toutes les options et méthodes donnent au plus 0,90 fois une partie complète : partir n'accélère pas le gain.
  - Par compte, face au duel légitime, les méthodes 2b et 3 à 4 joueurs donnent 1,23 fois (et 1,41 fois à vitesse maximale). Cela vient de la grille, plus généreuse à 4 joueurs, pas du départ.
- **Après 2 tours** (population) :
  - le seul meneur gagne dans 90 %, 84 % et 81 % des parties (2, 3 et 4 joueurs) ;
  - le mené gagne ou égalise dans 15,1 %, 12,6 % et 10,3 % des parties (cible de 15 à 40 % : limite en duel, sous la cible à 3 et 4 joueurs).
  - Cela confirme le choix de C (« strictement en tête au gel »).
- **Hypothèse de calcul :** le palier de forfait C utilise la méthode 2a.

### Étape 5 — Égalités (population, règle de référence)

| | 2 joueurs | 3 joueurs | 4 joueurs |
|---|---|---|---|
| Égalités avant départage | 21,4 % | 34,8 % | 40,6 % |
| Après les 2 critères | **16,0 %** (acceptable) | **23,8 %** (amélioration nécessaire) | **26,2 %** (variante à revoir, > 25 %) |
| Effet du 2e critère | − 5,4 points | − 11,1 points | − 14,4 points |
| Avec mort subite | **3,6 %** | **5,7 %** | **6,3 %** |
| Annonces ajoutées par la mort subite | 0,63 | 1,12 | 1,42 |
| Score nul | 4,4 % | 0,9 % | 0,2 % |

- **Effets de la mort subite :**
  - habileté (H5s contre H1) : de 64,8 à 68,1 %, toujours dans la cible ;
  - sièges à 4 joueurs : population 0,05 point ; H5s 1,62 ; H5 2,98 ;
  - durée à 4 joueurs : environ 213 s selon le modèle, au-dessus de la limite de 210 s ;
  - aucun effet sur les scores nuls entre deux H1 (14,4 %).
- **Le 2e critère avantage un peu les joueurs qui défient :** P2 contre H5s passe de 37,3 à 40,7 % (sous 55 %).
- **Limite :** les profils simulés ne changent pas de comportement selon les règles d'égalité. Le taux de défi reste donc à 25 % par construction.

### Étape 6 — Valeur à l'honneur
Comparaison par paires avec la désignation sans bonus. Les valeurs sont données pour 2, 3 et 4 joueurs.

| Variante | Égalités (écart en points) | Avantage du détenteur (points) | Parties modifiées | X2 contre H5 | X3 contre H5 | Habileté |
|---|---|---|---|---|---|---|
| D, règle publique | −0,7 / −1,3 / −1,8 ❌ | 2,7 ± 2,1 / 2,3 ± 1,2 / 2,1 ± 0,8 | 3,8 / 7,4 / 10,0 % | **71,2 % ❌** | 28,5 % | + 1,8 |
| D, tirage | −0,4 / −1,2 / −1,5 ❌ | −0,4 ± 8,1 / 2,7 ± 2,8 / 2,0 ± 1,5 | 3,7 / 7,5 / 9,8 % | **73,5 % ❌** | 29,5 % | + 1,1 |
| E (2e tour seulement) | −0,4 / −0,5 / −0,7 ❌ | 3,2 / 2,8 / 1,7 | 1,3 / 2,6 / 3,7 % ❌ | 56,4 % ❌ | 40,7 % | + 0,5 |
| B | −3,0 / −4,7 / −6,0 ✅ | 4,9 ± 2,9 / 3,4 / 2,8 | 12,5 / 22,8 / 29,2 % ❌ | 63,8 % ❌ | 60,2 % ❌ | + 9,9 |
| C | −2,2 / −4,3 / −5,4 | 3,3 / 1,1 / 0,2 | 10,3 / 17,5 / 22,7 % | 37,1 % (64,7 % contre H5s ❌) | 55,7 % ❌ | + 8,1 |
| G (témoin) | +0,8 / −1,2 / −2,4 | — | — | 50,1 % | 50,1 % | − 1,6 |

- **G impose des bluffs :** 0,42 / 0,61 / 0,82 bluff forcé par partie, ce qui est contraire à C15.
- **F n'a pas pu être testée :** elle attend B0.
- **Aucune variante ne passe tous les seuils.** Selon C15, on garde les **huit valeurs sans bonus**.
- **Écart au protocole :** D avec tirage a été testée alors que l'avantage du détenteur de D (règle publique) reste indéterminé en duel. Elle aurait dû attendre ce résultat. Le coût était faible, et cela ne change pas la conclusion.

### Étape 7 — Paquet de 24, donne encadrée, mains échangées (duel)
- **Paquet de 24 cartes (8 × 3) :**
  - égalités : 16,1 % contre 16,0 % ; scores nuls : 4,5 % contre 4,4 % ;
  - habileté : 66,1 % contre 64,8 % ;
  - aucun gain mesurable.
- **Donne encadrée :** aucun effet.
- **Poids de la main :** même main gagnante dans 49,4 à 50,6 % des cas (50 % attendu). L'excès est nul ✅.
- **Série de 2 parties à mains échangées :**
  - égalités : 12,5 % ; habileté : 69,3 % ;
  - mais la durée double.

### Étape 8 — Économie
Durées issues d'un **modèle par phases** (hypothèses, pas des mesures) :

| Rythme | Duel | 3 joueurs | 4 joueurs |
|---|---|---|---|
| Typique | 105 s ✅ | 149 s | 192 s ✅ |
| Délais pleins | 183 s | 266 s | 348 s |
| Vitesse maximale | 42 s | 54 s | 66 s |

Les seuils de durée (≤ 120 s à deux, ≤ 210 s à quatre) sont respectés au rythme typique, pas avec les délais pleins.

**Gains et progression par grille** (rythme typique, joueur moyen) :

| Grille | Crédits par heure (2 / 3 / 4 joueurs) | Duel / tables à 3 et 4 (≤ 110 %) | Heures pour les niveaux 10 / 25 / 35 / 50 (Bluff seul, duel) |
|---|---|---|---|
| 200/300/400 | 2 992 / 2 249 / 1 778 | **149 % ❌** | 2,0 / 10,3 / 19,4 / 38,1 |
| 200/400/600 | 2 992 / 2 999 / 2 668 | 106 % ✅ (de justesse) | 2,0 / 10,3 / 19,4 / 38,1 |
| 150/340/600 | 2 244 / 2 549 / 2 668 | 86 % ✅ | 2,4 / 12,4 / 23,2 / 45,7 |
| 120/300/600 | 1 795 / 2 249 / 2 668 | 73 % ✅ | 2,7 / 14,1 / 26,4 / 51,9 |

- **Niveau des gains :**
  - toutes les grilles restent sous l'objectif horaire « Expérimenté » (5 000 à 6 500), au niveau de la tranche « Débutant » ;
  - un expérimenté gagne environ autant que la moyenne à 3 et 4 joueurs (part de victoire face à la population : 55,8 / 34,9 / 24,6 %).
- **XP de participation :** le barème à quatre tranches et la limite simple de 12 parties donnent presque la même chose (302 contre 300 XP par heure en duel ; 287 contre 300 à 4 joueurs).
- **Scénarios d'abus** (par compte, rapporté au gain légitime d'un expérimenté) :

| Scénario | Rapport | Brut du compte principal par heure | Verdict |
|---|---|---|---|
| Duel alterné à vitesse maximale (2 comptes) | × 1,98 | 4 154 à 6 923 | ❌ |
| Défaite volontaire à sens unique | × 1,98 | 8 308 à 13 846 | ❌ (> 6 500) |
| Table de 4 comptes d'appoint | × 2,70 | 18 947 à 28 421 (versé plafonné à 9 000) | ❌ |
| Paire X4 contre 1 inconnu (3 joueurs) | × 1,10 | — | ✅ |
| 3 complices contre 1 (4 joueurs) | × 1,04 | — | ✅ |
| Parties nulles éclair | 0 Crédit ; XP ≤ 302 par heure | — | ✅ |
| Départ après 2 tours, option C avec prorata | ≤ × 0,95 | — | ✅ |

- **Remède calculé** (💡 proposition, non validée) :
  - une durée minimale payante par partie (entre-deux compris) de 82 s en duel, 121 s à 3 joueurs et 164 s à 4 joueurs ramène l'abus par compte à 1,25 fois au plus ;
  - le compte principal d'un « nourrissage » dépasserait encore 6 500 brut par heure (sauf en duel avec la grille 120, à 5 268). Il faudrait en plus limiter les Crédits de victoire contre un même adversaire sur 60 min.
  - L'Économie V2 reste le dernier rempart : au plus 9 000 versés par heure.

### Étape 9 — Robustesse (règle de référence, contre H5s)
- **X1 n'a aucun gain :** 36,3 / 23,5 / 19,8 % (parts équitables : 50 / 33,3 / 25 %).
- **X6 est exclu.**
- **Profils purs et H0 contre H5s :**

| Profil | 2 joueurs | 3 joueurs | 4 joueurs |
|---|---|---|---|
| P3 | 83,0 % | 71,5 % | 69,3 % |
| P4 | 68,0 % | 77,7 % | 84,1 % |
| H0 | 71,8 % | 67,7 % | 67,7 % |

  Ils exploitent le robot à seuil fixe, mais pas H6 (§ étape 1).

## 3. Ce qui exige réellement B0
1. **La variante F :** règles exactes des « deux valeurs proposées par Victoria ».
2. **La comparaison avec B0 :** paramètres et profils de ses simulations, données d'égalités (24 à 35 % et 7 à 13 %).
3. **Les 14 décisions de B0, ses maquettes et les règles originales du dossier.**

Rien d'autre dans B1 n'en dépend. Rien de B0 n'a été recréé.

## 4. Ce qui exige de vrais joueurs
- compréhension des règles et du tutoriel ;
- plaisir et rejouabilité ;
- vraies durées : délais de 15/10 s ou de 20/15 s sur téléphone ;
- réactions réelles au 2e critère et à la mort subite ;
- indices involontaires ;
- abandons et reconnexions ;
- absence de fuite sur de vrais clients ;
- perception au regard des règles de Roblox.

## 5. Limites
- Les résultats dépendent des profils simulés et de la population supposée : H1 25 %, H1a 10 %, H2 25 %, H4 20 %, H5 10 %, H5p 5 %, H5a 5 %.
- L'équilibre à 3 et 4 joueurs n'est qu'approché.
- Les durées et les gains par heure viennent d'un modèle.
- Les ententes par voix ou messagerie externe ne sont pas modélisées.

## 6. Décisions demandées avant B2
1. **Référence experte :** H5s pour l'habileté ; « profils purs » et « H0 » mesurés contre H6 (adaptatif) plutôt que contre H5 ?
2. **Premier annonceur :** tourné entre les tours, et siège de départ tourné entre les parties ? Le résidu de 1 à 2,4 points entre experts identiques est-il accepté (il est compensé sur un cycle) ?
3. **Égalités à 3 et 4 joueurs :** adopter la mort subite (5,7 % et 6,3 %), malgré environ 20 s de plus à 4 joueurs, ou garder les 2 critères seuls (23,8 % et 26,2 %) ?
4. **Valeur à l'honneur :** abandon, et retour aux huit valeurs sans bonus, conformément à C15 ?
5. **Forfait tardif :** option C avec prorata ? Méthode de palier T5 : 2a ou 3 (la 2b est plus généreuse) ?
6. **Expirations :** confirmer la combinaison prioritaire et écarter l'annulation et le départage ?
7. **Économie :**
   - choix de la grille (200/300/400 éliminée ; 200/400/600 à 106 %, juste sous la limite) ;
   - étude d'une durée minimale payante et d'une limite par adversaire ;
   - barème à quatre tranches ou limite simple de 12 parties ?
8. **Paquet de 24 cartes :** abandon, faute d'effet mesurable ?
9. **Paire complice à 3 joueurs (69 %) :** acceptée telle quelle, ou mesure supplémentaire ?
