# B1 bis — Compléments de simulation de la table de bluff (16 et 17/12/2026)

## 0. Cadre

- **Tout a été fait dans le dossier indépendant du Mac** `~/Projets Roblox/grand-casino-B1/`.
  - Aucun changement dans le dépôt GitHub ni dans Roblox Studio. Aucun accès aux données réelles. Aucun commit ni push.
  - B0 n'a pas été recréé. B2 n'est pas commencé.
- **Simulateur :** `bluff.py`, étendu pour B1 bis. Il reste compatible avec B1 : 2 400 parties identiques sur 2 400 avec la copie archivée `B1_archive/bluff_B1.py`.
- **Règle de base de B1 bis :**
  - décideur tournant ; premier annonceur tourné entre les tours ; siège de départ changé entre les parties ;
  - décision expirée : « croire » (transmission pour un absent) ;
  - mort subite B, sauf mention contraire ;
  - 32 cartes, huit valeurs libres, aucune valeur à l'honneur.
- **Méthode :**
  - l'unité statistique est la donne ; variantes comparées par paires sur les mêmes donnes ;
  - intervalles à 95 % ; graines enregistrées dans chaque fichier de résultats ;
  - **seuils d'origine du protocole conservés. Aucun seuil n'a été modifié.**
- **Contrôles faits** (`outils/nonregression_B1.py` et `controles_bis.py` ; journaux `log_nonregression.txt` et `log_controles_bis.txt`) :
  - non-régression avec B1 : 2 400 / 2 400 ;
  - mort subite : 20 000 parties × 3 variantes, 14 445 morts subites jouées, 0 erreur d'invariant ;
  - **test de bruit** (protocole § 8.1) : on remplace par du bruit les mains adverses, les cartes d'origine et les points secrets des autres. Sur 27 000 parties (séries de 6 revanches, H5, H5s et H6), **aucune partie ne change**. Aucun joueur simulé n'utilise d'information interdite ;
  - assertion : l'historique observé par H6 ne contient une carte que pour les annonces défiées.
- **Deux défauts du simulateur ont été trouvés et corrigés pendant B1 bis.** Aucun résultat déjà produit n'en dépendait :
  - une boucle sans fin dans la mort subite, quand un finaliste était exclu pour inactivité pendant un tour. Elle ne pouvait se produire qu'avec des expirations. Les résultats des études 1 et 2 sont identiques avant et après la correction ;
  - la protection économique D devait combiner B et C, mais elle valait C seul. Elle a été corrigée avant le calcul de l'étude économique.

## 1. Synthèse

1. **Les règles de base tiennent.** Rotation validée, 32 cartes, huit valeurs libres, « croire », forfait C avec prorata : aucun résultat de B1 bis ne les remet en cause.
2. **Mort subite :** les trois variantes ramènent les égalités sous 15 % (zone « excellent »).
   - **A (un tour)** : 7,6 / 11,3 / 12,3 % pour 2, 3 et 4 joueurs. Elle ajoute 6 à 12 s en moyenne.
   - **B (deux tours au plus)** : 3,6 / 5,3 / 5,6 %. Elle ajoute 8 à 16 s, avec des parties longues plus longues : 95e centile de 268 s à 4 joueurs.
   - **Recommandation : A à toutes les tailles de table**, pour sa simplicité (« une dernière carte »). B reste possible si vous préférez moins de partages.
3. **Références expérimentées :**
   - H5 est proche de l'équilibre. Il n'est presque pas exploitable (H6 contre H5 : 49 %), mais il **n'exploite pas** les débutants (50 % contre H1) ;
   - H5s exploite le débutant prudent (66,8 % contre H1, dans la cible), mais il est très exploitable par les bluffeurs (P3 : 83 %) ;
   - **H6 apprend en cours de série.** Après quelques revanches, il bat toutes les familles : sur les parties 6 à 10, 70 % contre H1 et au moins 88 % contre chaque profil pur.
   - Aucun réglage de H6 ne change cette conclusion.
4. **Rotation :**
   - sur un **cycle complet**, l'équité est exacte par construction ;
   - en **partie isolée**, l'écart est négligeable avec des joueurs variés (au plus 0,5 point) ;
   - entre experts identiques, il peut atteindre 3,2 points à 3 et 4 joueurs ;
   - accepté provisoirement, comme vous l'avez demandé.
5. **Expirations :** « croire » neutralise l'abus (X1 ne gagne rien).
   - Avec la rotation, un joueur a souvent **deux décisions de suite**. La règle « 2 expirations consécutives » exclut alors un joueur honnête sur un téléphone lent environ deux fois plus souvent que la règle « 3 expirations cumulées » : 5,9 % contre 2,5 % des parties, à 10 % d'actions perdues.
   - **À arbitrer** : passer à « 3 cumulées » seulement.
6. **Économie :**
   - la grille 150/340/600 reste préférable ;
   - la protection la plus juste combine :
     - **B** : la récompense d'une partie anormalement rapide est proportionnelle à sa durée. Attendre ne rapporte rien, et aucun temps d'attente n'est imposé ;
     - **O4r** : à partir de la 6e victoire contre le même adversaire dans l'heure, si elles font au moins 90 % des parties décidées entre eux, la victoire est payée 10 %.
   - Elle touche peu les joueurs honnêtes : au plus 5,4 % de moins, pour un expert face à des débutants, et presque rien pour des amis ou des joueurs rapides. Elle ramène sous 6 500 bruts par heure tous les abus étudiés, y compris la table de 4 complices (§ 10).
   - Les protections C et C + O4, envisagées d'abord, sont écartées : avec C, attendre redevient rentable ; O4 strict se contourne en rendant une victoire de temps en temps.
7. **Ententes à 3 joueurs :** le chiffre de 69 % de B1 dépend du profil de l'inconnu. Mesuré proprement (avec et sans entente), l'effet de la paire complice reste notable.
   - La seule amélioration simple qui aide est le **joker de défi** (un défi hors tour par joueur et par partie), mais son effet dépend du joueur.
   - La « double décision » est à écarter : elle change tout le jeu.
8. **Méthodologie :**
   - le poids de la main est nul en duel et avec des joueurs variés ;
   - il est **non nul entre experts identiques à 3 et 4 joueurs**, et dans un sens inattendu : un brelan est un handicap. La mesure de B1, faite en duel seulement, ne le voyait pas ;
   - les conclusions principales sont stables avec quatre autres populations ;
   - les intervalles de B1 sont confirmés, pour les parties en miroir comme pour les séries de revanches : trois méthodes de calcul donnent la même largeur (§ 12.3).

## 2. Règles recommandées

| Élément | Règle recommandée | Statut |
|---|---|---|
| Joueurs, paquet, mains | 2 à 4 joueurs ; 32 cartes (7 à As, 4 exemplaires) ; 5 cartes chacun ; 3 tours | ✅ définitif (paquet de 24 et mains échangées écartés) |
| Annonce | Valeur libre parmi les 8, vraie ou fausse ; aucune valeur à l'honneur | ✅ (valeur à l'honneur abandonnée pour la V1) |
| Barème | Vérité crue 0 ; vérité défiée +1 public à l'auteur ; bluff cru +1 secret à l'auteur ; bluff démasqué +1 public au défieur | ✅ |
| Décideur | Tournant : en duel, l'adversaire ; à 3, suivant / précédent / suivant (inversé une partie sur deux) ; à 4, suivant / en face / précédent | ✅ validé |
| Premier annonceur | Tourne entre les tours ; siège de départ changé entre les parties ; ordre visuel fixe | ✅ validé |
| Points | Publics visibles de tous ; secrets connus de leur seul propriétaire ; révélation finale du nombre de bluffs réussis | ✅ (C8) |
| Fin et départage | Total, puis bluffs démasqués, puis **mort subite** entre les premiers ex æquo, puis partage d'une seule récompense | ⏳ mort subite provisoire ; variante à arbitrer (**A recommandée**) |
| Chronomètre | 15 s pour annoncer, 10 s pour décider, une prolongation de 10 s par partie | ✅ (C9) ; vraies durées à mesurer |
| Décision expirée | Joueur présent : « croire » ; absent signalé : transmission à un autre humain (« croire » en duel) | ⏳ validé provisoirement |
| Annonce expirée | Tour passé, sans carte ni point | ⏳ validé provisoirement |
| Exclusion pour inactivité | Compteur commun ; avertissement avant le seuil ; **exclusion à 3 expirations cumulées** (au lieu de « 2 consécutives ou 3 cumulées ») | 💡 à arbitrer (§ 9) |
| Déconnexions | C12 inchangé (siège réservé 30 s, budget de 30 s, suspension si un seul connecté) | ✅ (stockages 🔒) |
| Forfait tardif | Option C : le restant gagne s'il est strictement en tête au dernier état résolu, après 2 tours complets, avec prorata des tours | ⏳ validé provisoirement |
| Palier en cas de départs | Méthode 2a ; un seul restant : plancher G(2), puis prorata | ⏳ |
| Crédits de victoire | 150 / 340 / 600 (2 / 3 / 4 joueurs), sans mise | ⏳ préférence provisoire |
| XP de participation | 25 XP ; barème sur 60 min : 25 × 8, 12 × 6, 5 × 6, puis 0 ; jauge simple | ⏳ conservé |
| Protections économiques | **B** (récompense proportionnelle à la durée d'une partie anormalement rapide) + **O4r** (6 victoires, 90 %, ×0,1) ; victoires réduites neutres pour missions et séries | 💡 à arbitrer (§ 10) |
| Ententes à 3 joueurs | Décideur tournant ; joker de défi en option | 💡 à arbitrer (§ 11) |

## 3. Décisions définitives, provisoires et à arbitrer

**Définitives** (validées par vous, inchangées par B1 bis) :
- décideur tournant ; premier annonceur tourné entre les tours ; siège de départ changé entre les parties ; ordre visuel fixe ;
- paquet de 32 cartes ; paquet de 24 et mains échangées écartés ;
- huit valeurs libres sans bonus ; valeur à l'honneur abandonnée pour la V1 (résultats conservés) ;
- H5 conservé comme référence, avec H5s et H6 ; seuils d'origine inchangés.

**Provisoires** (validées comme base de travail) :
- mort subite après les deux critères ;
- forfait C avec prorata ; méthode de palier 2a ;
- « croire » pour un présent, transmission pour un absent ; annonce expirée sans carte ni point ; compteur commun ;
- grille 150/340/600 ; barème d'XP à quatre tranches avec jauge simple ;
- écarts résiduels de rotation en partie isolée.

**À arbitrer avant B2** : voir le § 16.

## 4. Références expérimentées : H5, H5s et H6

### 4.1 Ce qui a été mesuré
- **Séries de 10 parties** contre les mêmes adversaires : 5 000 séries par configuration, à 2, 3 et 4 joueurs.
  - Tous les profils ont été mesurés : H0 à H6 et P1 à P4 ; X1 et X6 en duel ; la population de référence à 3 et 4 joueurs.
- Trois mesures : la **première partie**, la **moyenne des 10** et les **parties 6 à 10** (après plusieurs revanches).
- **H6** (adaptatif) :
  - il part de H5, puis estime à chaque partie la fréquence de défi et de bluff de chaque adversaire ;
  - il n'utilise pour cela que l'historique public, c'est-à-dire les cartes révélées par un défi ;
  - il n'utilise même pas le nombre de bluffs réussis montré à la révélation finale. Il apprend donc **moins** que ce qu'un humain pourrait légalement déduire.

<!--GRAPH:experts_duel_1-->
<!--GRAPH:experts_duel_610-->
<!--GRAPH:apprentissage-->

### 4.2 Indicateurs du protocole, seuils d'origine

| Indicateur (seuil d'origine) | H5 | H5s | H6, 1re partie | H6, parties 6 à 10 |
|---|---|---|---|---|
| Habileté contre H1 (62-75 % ; rejet < 58 %) | 51,0 ± 1,4 ❌ | 66,5 ± 1,3 ✅ | 48,5 ± 1,4 ❌ | 69,9 ✅ |
| H0 contre l'expert (≤ 35 %) | 29,9 ✅ | 74,7 ❌ | 31,7 ✅ | 2,3 ✅ |
| Meilleur profil pur contre l'expert (< 55 %) | P1 63,1 ❌ | P3 82,7 ❌ | P1 67,6 ❌ | P2 12,0 ✅ |

- **Lecture :**
  - H5 et H5s sont deux stratégies fixes. Chacune échoue sur un indicateur différent. C'est le constat de B1 : un robot à seuil fixe bascule d'un extrême à l'autre.
  - H6 échoue à la première partie, parce qu'il n'a encore rien observé (il joue alors comme H5). Il passe tous les seuils après quelques revanches.
- **Proposition, à arbitrer :** garder les seuils tels quels, mais mesurer :
  - l'**habileté** avec H5s ;
  - la **résistance aux profils purs et à H0** avec H6 sur une série de revanches (parties 6 à 10).

  Ce n'est pas un assouplissement des seuils. Cela revient à mesurer la règle avec un joueur qui fait ce que fait un humain : s'adapter.

### 4.3 À 3 et 4 joueurs

<!--GRAPH:experts_3-->
<!--GRAPH:experts_4-->

- **H6 face à la population :** 47,3 % à 3 joueurs (équitable 33,3 %) et 37,0 % à 4 joueurs (équitable 25 %), en moyenne sur 10 parties.
- **H5s s'effondre** face aux bluffeurs à plusieurs : 7,6 % contre H0 à 3 joueurs, 2,7 % à 4 joueurs. Face à P3 et P4, environ 5 %.
- **H5 face à lui-même** reste à la part équitable (33,5 % et 25,1 %).

### 4.4 Exploitation des mauvaises décisions et résistance aux stratégies systématiques
- **H6 exploite les erreurs adverses** : sur les parties 6 à 10 en duel, 97,7 % contre H0, 100 % contre P3 et P4, 94,3 % contre P1, 88,0 % contre P2, 80,1 % contre H5p.
- **H6 n'exploite presque pas H5** (49 %). H5 est proche de l'équilibre du duel : défier un tiers des annonces et bluffer un tiers du temps.
- **Contre H6, la stratégie la plus solide est H5.** Les stratégies déséquilibrées perdent toutes au fil des revanches. C'est la propriété attendue d'un jeu de bluff.
- **X1** (laisse expirer ses deux premières décisions) : avantage seulement à la 1re partie (67,8 % pour H5), qui vient de l'exclusion de X1 (règle « 2 consécutives »). Ensuite, rien.
- **X6** (inactif) : la « part » affichée de l'expert (66,7 %) est un **artefact de mesure**. Par la règle C9, l'exclusion est une défaite : l'expert gagne en réalité 100 % de ces parties.

### 4.5 Influence des paramètres de H6
Duel, moyenne des 10 parties.

| Force de l'a priori | Réponse (bluff si l'adversaire défie peu / beaucoup) | H0 | H1 | H5 | H5s | P1 | P3 | H6 de référence |
|---|---|---|---|---|---|---|---|---|
| 0,5 | 0,60 / 0,15 | 93,3 | 66,7 | 48,9 | 64,4 | 88,8 | 96,8 | 47,2 |
| 0,5 | 0,80 / 0,10 | 93,3 | 69,5 | 50,3 | 75,5 | 92,3 | 96,9 | 49,7 |
| 0,5 | 0,45 / 0,25 | 92,9 | 63,9 | 46,8 | 56,6 | 83,3 | 96,8 | 44,5 |
| **1 (référence)** | **0,60 / 0,15** | **93,5** | **65,4** | **48,9** | **64,4** | **87,0** | **96,8** | **49,9** |
| 1 | 0,80 / 0,10 | 93,5 | 68,1 | 50,3 | 75,1 | 91,8 | 96,9 | 51,8 |
| 1 | 0,45 / 0,25 | 93,1 | 62,3 | 47,5 | 57,0 | 79,8 | 96,8 | 47,4 |
| 3 | 0,60 / 0,15 | 92,6 | 61,5 | 48,6 | 62,8 | 79,9 | 96,2 | 52,7 |
| 3 | 0,80 / 0,10 | 92,7 | 64,1 | 49,3 | 71,2 | 86,5 | 96,2 | 54,5 |
| 3 | 0,45 / 0,25 | 92,3 | 59,0 | 47,8 | 56,6 | 71,0 | 96,2 | 50,9 |

- Une réponse plus franche (0,80 / 0,10) exploite davantage, sans perdre contre H5.
- Un a priori plus fort (force 3) apprend plus lentement.
- **Tous les réglages** battent largement H0 et les profils purs, et restent autour de 47 à 50 % contre H5. La conclusion ne dépend pas des paramètres.

### 4.6 Limites des profils et problèmes du système de règles
- **Limites des profils :**
  - ce sont des règles simples, pas des humains : ils ne lisent pas les hésitations et ne bluffent pas « au caractère » ;
  - ils ne changent pas de comportement selon les règles d'égalité ou de récompense ;
  - H6 n'apprend qu'à partir des défis et sur une seule série ;
  - la population de référence est une hypothèse (§ 12.2 pour sa stabilité).
- **Problèmes révélés dans les règles :**
  - à la première partie, un joueur systématique peut battre un joueur équilibré. P1 (« toujours vrai, toujours croire ») gagne 63 % contre H5. Un humain s'adapte en quelques parties, comme H6 ;
  - entre experts identiques à 3 joueurs, le siège reste sensible en partie isolée (§ 5) ;
  - à 3 joueurs, une paire complice garde un avantage réel (§ 11) ;
  - entre experts à 3 et 4 joueurs, la composition de la main pèse un peu (§ 12.1).

## 5. Rotation : partie isolée et cycle complet

<!--GRAPH:rotation-->

**Partie isolée** (joueurs identiques, 50 000 parties ; écart maximal d'une position au partage égal) :

| Profil | 2 joueurs | 3 j, partie paire | 3 j, partie impaire | 4 joueurs |
|---|---|---|---|---|
| H5, sans mort subite | 0,73 | 0,82 | 2,92 | 2,41 |
| H5, mort subite B | 0,56 | 0,81 | **3,19** | 2,49 |
| H5s, sans mort subite | 1,20 | 2,69 | 1,62 | 2,30 |
| H5s, mort subite B | 0,27 | 1,53 | 1,46 | 2,87 |
| Population, sans mort subite | 0,27 | 0,18 | 0,35 | 0,13 |
| Population, mort subite B | 0,31 | 0,16 | 0,53 | 0,05 |

- Intervalle d'environ ± 0,4 point.
- **Avec des joueurs variés**, l'écart reste sous 0,6 point : très en dessous du seuil d'acceptation de 1,5 point.
- **Entre experts identiques**, il atteint jusqu'à 2,3 à 3,2 points à 3 et 4 joueurs, selon le profil et la parité de la partie. Le cas le plus élevé (H5, 3 joueurs, partie impaire, mort subite B : 3,19 ± 0,39) chevauche le seuil de rejet de 3 points : c'est « indéterminé » selon le protocole.

**Cycle complet :**
- sur n parties (6 à 3 joueurs, à cause de l'alternance paire/impaire), chaque joueur occupe chaque position une fois ;
- la part de chacun est alors la moyenne des positions, soit **exactement 1/n**. C'est une identité arithmétique, pas une mesure.

**Table mixte** (un débutant H1 et des experts H5s) :

| | Débutant en position 0 | Position 1 | Position 2 | Position 3 | Cycle complet |
|---|---|---|---|---|---|
| 3 joueurs, sans mort subite | H1 22,9 ; écart entre experts 1,1 | 20,4 ; 2,5 | 21,2 ; 2,0 | — | H1 21,5 ; experts 38,7 et 39,8 |
| 3 joueurs, mort subite B | 20,2 ; 0,9 | 18,4 ; 0,2 | 19,5 ; 4,4 | — | H1 19,4 ; experts 39,5 et 41,2 |
| 4 joueurs, sans mort subite | 15,3 ; 1,6 | 15,8 ; 4,1 | 16,5 ; 2,0 | 15,0 ; 2,3 | H1 15,6 ; experts 27,3 / 28,7 / 28,3 |
| 4 joueurs, mort subite B | 13,7 ; 3,5 | 14,3 ; 2,8 | 15,2 ; 3,9 | 13,5 ; 2,9 | H1 14,2 ; experts 27,7 / 29,2 / 28,9 |

- **Sur une partie isolée**, la place du débutant influe sur l'écart entre les experts : jusqu'à 4,4 points. Sa propre part varie peu (1,5 à 2,5 points).
- **Sur le cycle**, il reste 1,1 à 1,7 point entre experts. Ce résidu vient des voisinages fixes autour du débutant : l'expert assis juste après lui n'est pas jugé de la même façon que celui assis avant. Cette mesure garde la parité de partie fixe. L'alternance paire/impaire de la vraie rotation devrait en compenser une partie (non mesuré). Aucune rotation supplémentaire simple ne le supprime.
- **Conclusion :** la rotation validée est la bonne. Les écarts résiduels sont ceux que vous avez acceptés provisoirement.

## 6. Mort subite

### 6.1 Définition recommandée (à intégrer en B2)
1. **Déclenchement :**
   - après le 3e tour **et la révélation normale** (C8), si au moins deux joueurs restent premiers ex æquo après les deux critères (total, puis bluffs démasqués) ;
   - jamais en cas de score nul (tous à 0).
   - Comme la révélation a déjà eu lieu, aucun point secret du jeu normal n'est exposé par la mort subite.
2. **Participants :**
   - seuls les **finalistes** (premiers ex æquo) jouent ;
   - les autres deviennent spectateurs, avec une défaite définitive.
3. **Cartes :** les finalistes jouent leurs **cartes restantes** (2 chacun). Aucun nouveau tirage, aucun multiplicateur.
4. **Compteurs :**
   - les points de mort subite partent de 0 ;
   - les scores du jeu normal restent affichés comme historique, mais ne départagent plus.
5. **Ordre :**
   - **premier annonceur** : le premier finaliste rencontré dans l'ordre de la table à partir du siège qui aurait ouvert un 4e tour, soit (premier + 3) modulo n. La rotation continue donc naturellement. Au 2e tour de mort subite (variante B), on avance d'un finaliste ;
   - **décideurs, choisis parmi les finalistes seulement** :
     - à 2 finalistes, l'autre ;
     - à 3, le suivant au 1er tour et le précédent au 2e ;
     - à 4, le suivant au 1er tour et celui d'en face au 2e.
6. **Points :**
   - mêmes règles qu'en jeu normal ; les points secrets restent confidentiels pendant le tour ;
   - une courte révélation à la fin de chaque tour de mort subite montre les points de chaque finaliste.
7. **Départage, après chaque tour de mort subite :**
   - points de mort subite, puis bluffs démasqués pendant la mort subite ;
   - un seul en tête : il gagne ;
   - sinon, seuls les ex æquo de tête continuent (variante B) ;
   - à la fin, partage C6 entre les finalistes encore à égalité ;
   - aucun prolongement au-delà des cartes restantes, même si tout le monde reste à 0.
8. **Expirations :**
   - même compteur qu'en jeu normal ;
   - décision expirée : « croire » pour un présent ; transmission à un autre finaliste pour un absent (« croire » s'il n'y a que 2 finalistes) ;
   - annonce expirée : sans carte ni point.
9. **Exclusion ou départ d'un finaliste :**
   - il est éliminé (défaite) ;
   - s'il ne reste qu'un finaliste, il gagne **seulement s'il est strictement en tête** des points de mort subite au dernier coup entièrement résolu (comme l'option C) ; sinon, il reçoit sa part de partage.
   - ⚠️ Le simulateur traite ce cas très rare plus simplement : le finaliste restant qui a au moins un point gagne. Cette différence n'a d'effet mesurable que pour les joueurs lents à 20 % d'actions perdues.
10. **Déconnexion protégée (C12) :**
    - si la mort subite ne peut pas se terminer pendant la réservation du siège, c'est un **partage** ;
    - la part de l'absent n'est pas versée (C12 : neutre, aucun Crédit) ;
    - le total versé ne dépasse jamais le palier.
11. **Récompenses :**
    - palier G(n0) du nombre de joueurs au départ ; aucun multiplicateur ;
    - une victoire en mort subite est une **vraie victoire** : séries, missions et bonus du jour ;
    - un partage suit T1 (pas de victoire de mission ni de bonus du jour) ;
    - XP de participation une seule fois par partie.
12. **Confidentialité :** rien ne doit trahir un bluff accepté pendant la mort subite (C8). Les spectateurs ne voient que l'information publique.

### 6.2 Comparaison des variantes
Population de référence, 20 000 donnes en miroir, variantes appariées. C = B à 3 et 4 joueurs ; C = D en duel.

<!--GRAPH:ms_egalites-->

| | Égalités restantes (2 / 3 / 4 j) | Mort subite jouée | 2e tour joué | Annonces ajoutées par partie |
|---|---|---|---|---|
| D (sans) | 16,5 / 24,0 / 26,1 % | — | — | — |
| A (1 tour) | 7,6 / 11,3 / 12,3 % | 16,5 / 24,0 / 26,1 % | — | 0,33 / 0,53 / 0,62 |
| B (2 tours au plus) | 3,6 / 5,3 / 5,6 % | 16,5 / 24,0 / 26,1 % | 7,6 / 11,3 / 12,3 % | 0,48 / 0,77 / 0,89 |
| C (B à 3 et 4 seulement) | 16,5 / 5,3 / 5,6 % | 0 / 24,0 / 26,1 % | 0 / 11,3 / 12,3 % | 0 / 0,77 / 0,89 |

Intervalles : ± 0,2 à 0,4 point.

### 6.3 Durées (modèle par phases)

<!--GRAPH:ms_durees-->

| Joueurs, variante | Moyenne | Médiane | 90e centile | 95e centile | Rythme rapide, 95e centile | Rythme lent : moyenne / 95e centile |
|---|---|---|---|---|---|---|
| 2, D | 102 s | 101 s | 116 s | 121 s | 73 s | 127 / 146 s |
| 2, A | 108 s | 104 s | 136 s | 146 s | 92 s | 135 / 181 s |
| 2, B | 110 s | 104 s | 146 s | 165 s | 104 s | 138 / 207 s |
| 3, D | 143 s | 143 s | 161 s | 167 s | 98 s | 182 / 205 s |
| 3, A | 154 s | 149 s | 187 s | 198 s | 119 s | 194 / 246 s |
| 3, B | 157 s | 149 s | 203 s | 219 s | 133 s | 199 / 275 s |
| 4, D | 185 s | 185 s | 206 s | 212 s | 122 s | 237 / 263 s |
| 4, A | 197 s | 192 s | 234 s | 245 s | 145 s | 251 / 307 s |
| 4, B | 201 s | 192 s | 251 s | 268 s | 159 s | 256 / 337 s |

- Les durées moyennes restent sous les repères du protocole (120 s en duel, 210 s à 4 joueurs) pour toutes les variantes.
- Les parties longues (95e centile) les dépassent déjà sans mort subite à 4 joueurs. B allonge la queue de 56 s à 4 joueurs, contre 33 s pour A.

### 6.4 Effets sur le jeu
Part de victoire du premier joueur nommé ; 10 000 donnes en miroir.

| Table | D | A | B | C |
|---|---|---|---|---|
| H5s contre H1 (habileté) | 64,6 | 66,5 | 66,9 | 64,6 |
| H5 contre H1 | 50,3 | 50,8 | 50,6 | 50,3 |
| H5s contre la population (duel) | 55,5 | 56,5 | 56,9 | 55,5 |
| H5s contre la population (3 j) | 34,9 | 35,8 | 36,1 | 36,1 |
| H5s contre la population (4 j) | 24,6 | 25,5 | 25,8 | 25,8 |
| H1 contre 2 H5s | 21,8 | 20,1 | 19,7 | 19,7 |
| H1 contre 3 H5s | 15,4 | 14,2 | 13,9 | 13,9 |
| P2 contre H5s | 40,2 | 40,2 | 40,2 | 40,2 |
| P4 contre H5s | 68,3 | 73,0 | 75,5 | 68,3 |
| H0 contre H5s | 71,5 | 74,1 | 75,4 | 71,5 |
| P1 contre H5 | 61,9 | 61,8 | 62,6 | 61,9 |

- La mort subite **renforce un peu l'habileté** : l'expert gagne 1 à 2 points et le débutant en perd autant.
- Elle **accentue l'exploitation de H5s** par les bluffeurs systématiques (P4, H0 : + 4 à 7 points). Ce sont des stratégies que H6 écrase en quelques parties (§ 4) : c'est une faiblesse du robot à seuil fixe, pas de la règle.
- La position de départ n'est pas modifiée de façon notable (§ 5).

### 6.5 Recommandation
- **A, à toutes les tailles de table.**
  - Toutes les égalités passent sous 15 % (zone « excellent »).
  - C'est la règle la plus simple à expliquer : « en cas d'égalité, les premiers jouent une dernière carte ».
  - C'est la plus courte : 6 à 12 s de plus en moyenne.
  - Elle est identique en duel et à plusieurs, ce qui simplifie le tutoriel.
- **B** si vous préférez réduire encore les partages (environ 5 %), au prix d'une règle « les ex æquo continuent » et de parties longues plus longues.
- **C** ne me paraît pas utile : la règle changerait selon la taille de la table, pour un gain faible en duel (16,5 % y est déjà « acceptable »).
- ⚠️ L'étude économique (§ 10) a été calculée avec B, la plus longue. Avec A, les durées sont plus courtes de 2 à 4 s en moyenne : les conclusions ne changent pas.

### 6.6 Mise en scène proposée (étude seulement, rien n'est créé dans Studio)
1. **Fin de la révélation normale** (5 à 7 s, C8) : Victoria nomme l'égalité : « Égalité parfaite entre Léa et Marc. »
2. **Annonce** (environ 4 s) :
   - Victoria : « Mort subite : chacun joue une dernière carte. » ;
   - la lumière générale baisse légèrement, avec un halo doré discret sur les sièges des finalistes (étiquette `LumiereCasino`) ;
   - la musique passe à une variation plus tendue, à volume bas ;
   - les non-finalistes rangent leurs cartes et passent en spectateurs.
3. **Tour de mort subite :** déroulement normal (même chronomètre, décideur désigné par Victoria).
4. **Mini-révélation** (environ 3 s) : points de mort subite de chaque finaliste.
5. **Conclusion :**
   - même animation de victoire qu'en jeu normal (C8 : rien ne doit trahir un bluff accepté) ;
   - en cas de partage, une phrase sobre de Victoria.
- **Accessibilité :**
  - réduction des mouvements respectée ;
  - aucun flash ;
  - la même information en texte pour les joueurs qui coupent le son.
- **Coût :** quelques secondes ; aucun nouvel objet permanent.

## 7. Valeur à l'honneur et paquet

- **Valeur à l'honneur : abandonnée pour la V1**, comme vous l'avez décidé.
  - Les huit valeurs restent libres, sans bonus.
  - Les résultats de B1 sont conservés (annexe A, étape 6). Aucune variante ne passait tous les seuils.
- **Paquet :** 32 cartes à toutes les tailles de table, définitif.
  - Le paquet de 24 cartes et les mains échangées sont écartés. Ils n'apportaient aucun gain mesurable (B1, étape 7).
  - La donne encadrée n'avait aucun effet. Elle n'est pas retenue.

## 8. Forfait et abandons

Option C avec prorata, validée provisoirement : le restant gagne seulement s'il est strictement en tête au dernier état résolu, après 2 tours complets, face à un adversaire humain engagé, avec les points secrets vérifiés par le serveur. Il n'y a ni gain complet automatique ni victoire en cas de score nul.

### 8.1 Méthode de palier : 2a ou 3, avec plusieurs départs tardifs
Grille 150/340/600. Les m partants s'en vont ensemble après a annonces chacun. Chaque case donne le palier versé au vainqueur et, entre crochets, son gain par minute rapporté à une partie complète.

| Table | Après 0 annonce | Après 1 | Après 2 | Après 3 |
|---|---|---|---|---|
| 3 j, 1 partant | 2a 150 [×0,62] · 3 : 150 [×0,62] | 2a 150 [×0,55] · 3 : 213 [×0,78] | 2a 150 [×0,49] · 3 : 277 [×0,90] | 2a 340 [×1,00] · 3 : 340 [×1,00] |
| 3 j, 2 partants (un seul restant) | 0 · 0 | 0 · 0 | 2a 100 [×0,42] · 3 : 184 [×0,78] | 340 · 340 |
| 4 j, 1 partant | 340 [×0,73] · 340 | 2a 340 [×0,67] · 3 : 427 [×0,84] | 2a 340 [×0,61] · 3 : 513 [×0,93] | 600 · 600 |
| 4 j, 2 partants | 150 [×0,46] · 150 | 2a 150 [×0,36] · 3 : 300 [×0,72] | 340 [×0,67] · 340 | 2a 600 [×1,00] · 3 : **340 [×0,57]** |
| 4 j, 3 partants (un seul restant) | 0 · 0 | 0 · 0 | 2a 100 [×0,24] · 3 : 227 [×0,55] | 2a 600 · 3 : **340** |

La grille 120/300/600 donne les mêmes conclusions (journal `log_bis_6.txt`).

- **Les deux méthodes ne dépassent jamais ×1,00.** Partir ne rend jamais une partie plus rentable par minute qu'une partie complète.
- **2a est monotone et simple** : plus la partie a été jouée, plus le palier est élevé.
- **La méthode 3 paie trop peu** quand les partants avaient tout annoncé (340 au lieu de 600).
- **Recommandation : 2a**, comme vous la privilégiez.
- **Palier quand il ne reste qu'un joueur.** Les grilles commencent à 2 joueurs, donc on prend au minimum G(2), puis le prorata des tours terminés :
  - 0 avant 2 tours (option C : aucune victoire) ;
  - G(2) × 2/3 après 2 tours, soit 100 Crédits avec la grille 150 ;
  - le palier entier si les partants avaient tout annoncé.

### 8.2 Les neuf invariants, avec leur méthode de vérification

| # | Invariant | Méthode | Résultat | Reste à faire |
|---|---|---|---|---|
| 1 | Partir ne rapporte jamais plus au partant que rester et jouer passivement | Énumération (règles C7 et C12 : partant 0 Crédit ; XP partielle seulement pour une déconnexion protégée après 2 tours, au plus 25) | 0 violation sur 48 cas | Implémentation (B4) |
| 2 | Le départ d'un mené ne supprime pas la victoire d'un meneur présent | Énumération de 93 600 états (option C, prorata, 2a et 3, deux grilles) | 0 violation après 2 tours. 4 080 états où le meneur perd la victoire parce que l'adversaire part **avant** 2 tours : c'est voulu, car l'invariant 3 prime | Implémentation |
| 3 | Aucune victoire sans adversaire admissible ayant terminé 2 tours | Énumération (93 600 états) | 0 violation | Implémentation |
| 4 | Le total versé ne dépasse jamais le palier de départ | Énumération (93 600 états) ; plusieurs restants avec partage arrondi | 0 violation ; 0 sur 236 avec partage | Implémentation |
| 5 | Un joueur actif à 100 % est toujours admissible | Construction (définition T4 : rapport actions / occasions offertes = 1) ; simulation (bis_3 : aucun joueur sans expiration exclu ni privé d'occasion) | Respecté | Compteur réel (B4) |
| 6 | Un seul statut final par joueur | Énumération de la table de décision | 0 cas sans statut unique sur 64 | Implémentation (B4) |
| 7 | Protection consommée au plus une fois par 24 h, jamais sur un incident ni sur un retour réussi | Énumération d'un modèle de la règle C12 | 0 violation sur 7 458 séquences | Stockage réel (B4) |
| 8 | Rejouer deux fois la clôture d'une partie ne verse rien de plus | Modèle des écritures (rejeux, pannes entre deux écritures) | Identifiant de partie écrit **dans le profil, dans la même écriture que les Crédits** : 0 double versement sur 14 séquences. Marque seulement dans la file : **6 sur 14** | **Exigence pour B3 et B4** |
| 9 | Un meneur déconnecté ne gagne pas ; un restant à égalité ou à zéro non plus | Construction (seul un présent peut gagner) et énumération | 0 victoire attribuée à un absent ; 0 violation | Implémentation |

- **Rien n'a encore été vérifié sur une implémentation réelle** : il n'en existe pas.
- Toutes les vérifications portent sur un modèle des règles (énumération), une construction logique ou une simulation.

## 9. Expirations

### 9.1 Décisions successives (énumération exacte)
Avec la règle retenue (premier annonceur tourné entre les tours, décideur tournant), on a énuméré toutes les séquences : chaque premier annonceur, chaque parité de partie.

| Joueurs | Joueurs ayant au moins deux décisions de suite, sans annonce entre elles | Paires « décision-décision » par joueur et par partie | Même décideur sur deux annonces consécutives |
|---|---|---|---|
| 2 | 8 situations sur 8 (toujours) | 1,00 | 2 fois par partie |
| 3 | 12 sur 18 | 0,67 | 1 fois par partie |
| 4 | 16 sur 32 | 0,50 | jamais |

- **En duel, chaque joueur a une fois par partie deux décisions de suite**, au changement de tour. Elles se suivent à environ 10 s d'intervalle, sans annonce entre elles.
- Conséquence : avec la règle « 2 expirations consécutives », un téléphone qui se fige une vingtaine de secondes au mauvais moment suffit à exclure un joueur présent.

### 9.2 Téléphone lent et connexion instable
Joueur honnête (base H5s) contre H5s, 10 000 donnes en miroir.
- « **lent** » : une action expire avec la probabilité p ; elle compte comme inactivité.
- « **instable** » : une action est perdue par déconnexion reconnue ; elle ne compte pas (C12).

<!--GRAPH:perturbe_2-->
<!--GRAPH:perturbe_4-->

| Joueurs | Actions perdues | Exclu, règle « 2 consécutives ou 3 cumulées » | Exclu, règle « 3 cumulées » | Part, lent (2c3t / 3t) | Part, instable | Équitable |
|---|---|---|---|---|---|---|
| 2 | 2 % | 0,3 % | 0,0 % | 49,4 / 49,5 | 49,5 | 50 |
| 2 | 5 % | 1,6 % | 0,4 % | 47,9 / 48,2 | 48,3 | 50 |
| 2 | 10 % | **5,9 %** | **2,5 %** | 45,6 / 46,2 | 46,9 | 50 |
| 2 | 20 % | 22,6 % | 14,6 % | 38,8 / 39,6 | 43,2 | 50 |
| 3 | 10 % | 5,9 % | 2,4 % | 28,4 / 29,2 | 29,3 | 33,3 |
| 3 | 20 % | 21,5 % | 13,5 % | 21,7 / 23,3 | 25,4 | 33,3 |
| 4 | 10 % | 5,9 % | 2,4 % | 20,6 / 21,1 | 21,1 | 25 |
| 4 | 20 % | 20,7 % | 12,8 % | 15,3 / 16,4 | 17,5 | 25 |

- **Un déconnecté reconnu n'est jamais exclu** (C12 fonctionne).
  - Il perd seulement les occasions manquées : environ 3 à 4 points à 10 % d'actions perdues.
  - La durée de la partie augmente un peu (95e centile + 13 s en duel à 10 %).
- **Un joueur lent est exclu environ deux fois plus souvent** avec « 2 consécutives » qu'avec « 3 cumulées ». L'exclusion est une défaite, avec les séries remises à 0.

### 9.3 Abus d'expiration selon la règle d'exclusion

| Joueurs | X1 (laisse expirer 2 décisions) : part, 2c3t / 3t | Part de sa base H5 à la même table | X1 exclu (2c3t / 3t) | X6 (inactif) exclu | Durée moyenne avec X6 (2c3t / 3t) |
|---|---|---|---|---|---|
| 2 | 36,9 / 52,2 | 53,4 | 50 % / 0 % | 100 % / 100 % | 52 / 69 s |
| 3 | 24,1 / 36,6 | 43,5 | 33 % / 0 % | 100 % / 100 % | 135 / 146 s |
| 4 | 20,8 / 28,0 | 36,6 | 25 % / 0 % | 100 % / 100 % | 183 / 193 s |

- **Avec « croire », laisser expirer coûte toujours** à X1 : de 1,2 à 8,6 points de moins que sa base H5 (1re partie d'une série, même table, mesurée au § 4), même quand il n'est jamais exclu (« 3 cumulées »).
- La règle « 3 cumulées » exclut le joueur inactif une action plus tard : 10 à 17 s de plus.
- La « part » de X6 en duel est un artefact de mesure : l'exclusion est une défaite (C9).

### 9.4 Lecture et proposition
- **« Croire » et la transmission suffisent à rendre l'expiration non rentable.** L'exclusion n'est plus un outil anti-abus. Elle sert seulement à libérer la table d'un joueur absent.
- **Proposition, à arbitrer :** exclusion à **3 expirations cumulées**, au lieu de « 2 consécutives ou 3 cumulées ».
  - Avertissement à la 1re et à la 2e expiration.
  - Elle protège les téléphones lents. Le prix est de 10 à 17 s de plus quand un joueur est réellement inactif.
  - Elle modifie un principe validé (C9) : c'est à vous de décider.
- **Deux décisions successives :** aucun problème d'équité avec « croire ». Il faudra seulement vérifier en B4 que le chronomètre de la 2e décision démarre après l'affichage complet de la 1re.
- **À mesurer en vrai :** délais réels sur téléphone, taux réel de pertes d'actions.

## 10. Économie

Modèle horaire par tirage aléatoire (300 heures simulées par cas). Chaque partie reçoit une durée tirée du modèle par phases et une issue tirée des simulations, avec les règles retenues et la mort subite B.
- Économie V2 appliquée telle quelle : rendement décroissant sur l'heure, plafond de 9 000.
- XP de participation : barème à quatre tranches (au plus 302 XP par heure).
- **Aucune valeur de l'Économie V2 ni des profils n'a été modifiée.**

### 10.1 Durées avec mort subite (modèle par phases)

| Joueurs | Typique : moyenne / médiane / 95e centile | Rapide : moyenne / 5e centile | Lent : moyenne / 95e centile | Seuil « anormalement rapide » | Vitesse maximale |
|---|---|---|---|---|---|
| 2 | 110 / 103 / 165 s | 68 / 55 s | 138 / 206 s | 50 s | 40 s |
| 3 | 157 / 148 / 221 s | 95 / 76 s | 200 / 278 s | 68 s | 50 s |
| 4 | 201 / 192 / 269 s | 118 / 97 s | 257 / 338 s | 87 s | 61 s |

- Le seuil « anormalement rapide » vaut 90 % du 5e centile des parties légitimes au rythme rapide.
- Une partie honnête, même rapide, n'y descend presque jamais : 0,1 victoire par heure touchée chez deux joueurs rapides (S8).

### 10.2 Grilles : 150/340/600 ou 120/300/600
Rythme typique, gain moyen par compte et par heure, sans abus.

| Grille | Duel | 3 joueurs | 4 joueurs | Duel / tables à 3 et 4 (≤ 110 %) | Heures de Bluff seul en duel pour les niveaux 10 / 25 / 35 / 50 |
|---|---|---|---|---|---|
| **150/340/600** | 2 097 | 2 377 | 2 483 | **86 %** ✅ | 2,5 / 12,9 / 24,2 / 47,5 |
| 120/300/600 | 1 678 | 2 097 | 2 483 | 73 % ✅ | 2,8 / 14,6 / 27,3 / 53,8 |

- Les deux grilles respectent la limite du duel.
- Les gains restent dans la tranche « Débutant » de l'Économie V2 (2 000 à 3 000 par heure), sous l'objectif « Expérimenté ».
- La 150/340/600 rend le duel un peu plus attrayant et accélère légèrement la progression.
- **Recommandation : 150/340/600**, votre préférence provisoire. La mort subite ne change pas la conclusion (+ 5 s environ par partie).

### 10.3 Parties éclair : quatre protections
Le seuil est celui du § 10.1. La protection ne touche que les parties plus courtes que lui.
- **A** — durée minimale : la récompense est multipliée par durée / seuil.
- **B** — récompense progressive : multipliée par (durée + entre-deux) / (seuil + entre-deux). Le gain **par minute** ne dépasse donc jamais celui d'une partie jouée au seuil.
- **C** — rendement décroissant : les 3 premières parties anormalement rapides de l'heure sont pleines, la 4e à la 6e à moitié, les suivantes au quart.
- **D** — combinaison : B × C.

<!--GRAPH:attente-->

- **A, C et D rendent l'attente rentable.** Deux comptes qui jouent en 40 s gagnent beaucoup moins sous C (1 575 par heure et par compte) qu'en ralentissant juste au-dessus du seuil (4 500). C'est contraire à votre exigence.
- **B est la seule qui satisfait les trois conditions :**
  - une partie légitime rapide, au-dessus du seuil, n'est jamais touchée ;
  - attendre ne rapporte rien : 4 522 en 40 s, 4 500 en 50 s ;
  - aucun temps d'attente n'est imposé : la partie se joue à son rythme, seule sa récompense suit sa durée.
- **Limite de toute protection fondée sur la durée.** Deux comptes qui alternent les victoires en jouant juste au-dessus du seuil (S9) gagnent 4 425 par heure et par compte. C'est à peine plus (environ 2 %) que deux joueurs honnêtes qui joueraient aussi vite. Ce chiffre est calculé directement à partir des issues de S1 : 6 % de partages, 1,6 % de scores nuls. Aucune règle de durée ne peut les distinguer, et ce gain reste sous 6 500 par compte.

### 10.4 Comptes complices : protections étudiées
- **O1** : victoires répétées contre les mêmes adversaires.
- **O2** : plafond de Crédits par adversaire (1 000, puis 2 000).
- **O3** : diversité des adversaires.
- **O4** : sens unique strict (au moins 4 victoires et aucune en retour).
- **O5** : même gagnant sur les 4 dernières parties de la table.
- **O4r** (ajoutée en B1 bis) : **sens unique relatif.** À partir de la 6e victoire contre un même adversaire dans l'heure, si ces victoires représentent au moins 90 % des parties décidées entre eux, la récompense est multipliée par 0,1.

**O1, O2 et O3 pénalisent l'amitié** : deux amis honnêtes perdent 23 à 49 % de leurs gains (S1 : 1 061, 1 602 ou 1 299 au lieu de 2 086). **Elles sont à écarter**, conformément à votre refus.

**O4 strict se contourne** : il suffit de rendre une victoire de temps en temps. Avec un nourrissage « déguisé » à 90 %, juste au-dessus du seuil (S10), le compte principal garde 7 264 bruts par heure.

### 10.5 Les sept scénarios demandés et les contrôles
Grille 150/340/600, compte suivi (« compte 0 »). Valeurs par heure.
- Les colonnes « sans » et « avec » donnent les Crédits bruts, sans protection puis avec la protection recommandée (B + O4r).
- Le versé est le montant après l'Économie V2.

<!--GRAPH:eco_reco-->

| Scénario | Brut sans → avec | Versé avec | XP avec | Victoires (dont plein tarif) | Série personnelle max. | Progressions de série globale |
|---|---|---|---|---|---|---|
| S1 deux amis honnêtes (duel) | 2 086 → 2 083 | 2 083 | 719 | 13,1 (13,1) | 4,0 | 1 |
| S2 couple de niveaux très différents (H5s-H1) | 2 825 → 2 700 (− 4,4 %) | 2 700 | 842 | 18,3 (17,4) | 6,5 | 1 |
| S2b même couple, H6 en 1re partie | 2 118 → 2 114 | 2 114 | 725 | 13,9 (13,9) | 4,0 | 1 |
| S3 expérimenté contre 3 débutants (4 j) | 4 340 → 4 107 (− 5,4 %) | 4 107 | 1 106 | 6,9 (5,9) | 2,9 | 1 |
| S4 multi-comptes : nourrissage à sens unique, vitesse max. | 10 800 → 1 459 | 1 459 | 594 | 72 (0) | 72 | 1 |
| S4 multi-comptes : victoires alternées au seuil (S9) | 4 432 → 4 424 | 4 424 | 1 187 | 29,5 (29,5) | 5,2 | 1 |
| S4 multi-comptes : nourrissage déguisé à 90 %, au seuil (S10) | 8 008 → 4 070 | 3 922 | 1 086 | 53,4 (24,2) | 22,8 | 1 |
| S5 table de 4 complices, vitesse max. | 30 000 → 4 187 | 4 187 | 1 139 | 50 (0) | 50 | 1 |
| S5 table de 4 complices, au seuil | 21 600 → 4 860 | 4 860 | 1 274 | 36 (5) | 36 | 1 |
| S6 honnête rejoignant une paire complice (3 j) | 3 151 → 3 029 (− 3,9 %) | 3 029 | 907 | 7,6 (6,8) | 3,0 | 1 |
| S7 serveur peu peuplé : les 3 mêmes joueurs (3 j) | 2 200 → 2 195 | 2 195 | 741 | 6,2 (6,2) | 2,2 | 1 |
| S8 deux joueurs honnêtes rapides (duel) | 3 258 → 3 257 | 3 257 | 953 | 20,6 (20,5) | 4,8 | 1 |

- **Joueurs honnêtes :** aucun effet pour les amis, les joueurs rapides et les serveurs peu peuplés. Un joueur nettement plus fort perd 4 à 5 % de ses gains contre des débutants.
- **Abus :** tous passent sous 6 500 bruts par heure sur le compte principal.
  - Le nourrissage déguisé (S10 : 4 070) rapporte 1,25 fois le gain de deux joueurs honnêtes rapides (S8 : 3 258). C'est exactement la limite fixée par le protocole.
  - La table de 4 complices au seuil (4 860) atteint 1,12 fois l'expérimenté honnête à 4 joueurs (S3 : 4 340).
- **Séries et missions :**
  - **la série globale ne progresse qu'une fois par heure dans tous les scénarios.** Le registre des 24 h (T6) fonctionne ;
  - en revanche, le nourrissage gonfle la **série personnelle** (72 victoires de suite).
  - **Proposition :** une victoire à tarif réduit par O4r ne compte ni pour les missions, ni pour le bonus du jour, ni pour les séries (série conservée sans hausse).
- **Ce qui reste possible :**
  - un nourrissage réglé juste sous 90 % échappe à O4r. Calcul direct : 59 parties par heure × 85 % × 150, soit environ 7 500 bruts et 6 760 versés après l'Économie V2. C'est sous le plafond de 9 000, mais au-dessus de 6 500 bruts ;
  - abaisser le seuil à 85 % le couvrirait, au prix de plus de faux positifs : avec 5 victoires et 85 %, un expérimenté contre des débutants perd 11 % ;
  - l'Économie V2 reste le dernier rempart.

### 10.6 Recommandation économique
1. **Grille 150/340/600.**
2. **Parties éclair : protection B.** La récompense d'une partie plus courte que le seuil est proportionnelle à sa durée. Aucun temps d'attente n'est imposé.
3. **Comptes complices : O4r** (6 victoires, 90 %, multiplicateur 0,1). Les victoires réduites sont neutres pour les missions, le bonus du jour et les séries.
4. **Aucune sanction fondée sur l'amitié ou sur le fait de jouer souvent ensemble.** O1, O2 et O3 sont écartées.
5. **Économie V2 inchangée.**
6. **Barème d'XP à quatre tranches conservé**, avec jauge simple.
- Tout cela est **à arbitrer** (§ 16). Ces règles demanderont un stockage sur 60 min (B3, autorisation 🔒).

## 11. Ententes à 3 joueurs

Paire complice X4 : les deux complices ne se défient jamais et bluffent toujours quand le partenaire juge. Le troisième joueur est l'inconnu. 20 000 donnes en miroir à 3 joueurs, 10 000 à 4.

### 11.1 Deux lectures de l'indicateur
- **Lecture littérale du protocole :** part de l'inconnu divisée par sa part équitable (1/n). Elle mélange deux effets : l'entente et la différence de niveau entre l'inconnu et les complices (dont la base est H5).
- **Effet propre de l'entente :** part de l'inconnu face à la paire complice, divisée par sa part face aux mêmes joueurs **sans entente** (deux H5). C'est la mesure de ce que l'entente lui retire.

<!--GRAPH:ententes-->

| Table | Inconnu | Avec entente | Sans entente | Lecture littérale | Effet propre |
|---|---|---|---|---|---|
| 3 joueurs, règle actuelle | H5 | 22,4 % | 33,5 % | 67 % | 67 % |
| 3 joueurs, règle actuelle | H5s | 14,4 % | 24,0 % | **43 % ❌** | 60 % |
| 3 joueurs, règle actuelle | H4 | 14,0 % | 20,7 % | **42 % ❌** | 68 % |
| 3 joueurs, joker de défi | H5 | 26,1 % | 33,5 % | 78 % ✅ | 78 % ✅ |
| 3 joueurs, joker de défi | H5s | 17,3 % | 23,8 % | 52 % | 72 % ✅ |
| 3 joueurs, joker de défi | H4 | 14,0 % | 20,4 % | 42 % ❌ | 69 % |
| 4 joueurs, règle actuelle | H5 | 22,9 % | 24,9 % | 92 % ✅ | 92 % ✅ |
| 4 joueurs, règle actuelle | H5s | 14,8 % | 17,7 % | 59 % | 84 % ✅ |
| 4 joueurs, règle actuelle | H4 | 12,7 % | 15,8 % | 51 % | 81 % ✅ |

- **Le chiffre de 69 % de B1 vaut pour un inconnu H5.**
  - Lu littéralement, l'indicateur tombe sous le seuil de rejet de 50 % pour un inconnu H5s ou H4. Ce sont surtout des joueurs moins forts que les complices.
  - **L'effet propre de l'entente** à 3 joueurs est de 60 à 68 % : entre le rejet (50 %) et l'acceptation (70 %).
- **À 4 joueurs, l'entente pèse beaucoup moins** (81 à 92 %).

### 11.2 Améliorations simples étudiées
- **Joker de défi :**
  - chaque joueur peut, une fois par partie, défier une annonce qui ne lui était pas destinée ;
  - il fait passer l'effet propre de 67 à 78 % (H5) et de 60 à 72 % (H5s) ;
  - **il n'a d'effet que si l'inconnu s'en sert** : H4, qui ne l'utilise pas, n'y gagne rien ;
  - sur les parties ordinaires, il est presque invisible : 0,02 joker par partie, égalités et durée inchangées, taux de défi 25,8 % contre 25,5 %.
- **Double décision** (l'autre joueur décide aussi) : **à écarter.**
  - Elle double presque le taux de défi (43,5 % contre 25,5 %) ;
  - elle efface l'avantage de l'expert (H5s contre deux H1 : 45,6 % contre 52,0 %) ;
  - elle donne 227 % à un inconnu H5 face à la paire : elle change le jeu au lieu de corriger l'entente.

| Population à 3 joueurs | Égalités | Taux de défi | Jokers par partie | Durée moyenne / 95e centile |
|---|---|---|---|---|
| Règle actuelle | 5,3 % | 25,5 % | — | 157 / 218 s |
| Joker de défi | 5,3 % | 25,8 % | 0,02 | 157 / 219 s |
| Double décision | 4,4 % | 43,5 % | — | 158 / 218 s |

| Joueur 0 (premier nommé) | Règle actuelle | Joker | Double décision |
|---|---|---|---|
| H5s contre 2 H1 | 52,0 | 52,2 | 45,6 |
| H1 contre 2 H5s | 19,7 | 19,6 | 24,8 |
| P3 contre 2 H5s | 74,2 | 72,0 | 52,9 |
| H0 contre 2 H5s | 71,6 | 70,0 | 66,0 |

### 11.3 Proposition
- **Garder le décideur tournant**, comme vous l'avez demandé.
- **Joker de défi : option à arbitrer.**
  - Il est simple à expliquer (« une fois par partie, vous pouvez défier n'importe quelle annonce »). Il ne change presque rien aux parties ordinaires et il donne à l'inconnu un moyen d'agir contre une paire.
  - Il ajoute toutefois un bouton et une règle. Son bénéfice dépend du joueur.
  - Il pourrait être réservé aux tables de 3, là où l'entente pèse le plus.
- **Dans tous les cas**, la protection O4r (§ 10) limite le gain d'une paire qui se nourrit : ses victoires répétées à sens unique sont payées 10 %.

## 12. Méthodologie

### 12.1 Poids de la main, par catégorie
Part de victoire selon la main de départ, joueurs identiques, 20 000 donnes en miroir. Fréquences exactes des mains (5 cartes sur 32) : brelan ou mieux 6,12 % ; deux paires 12,01 % ; une paire 53,39 % ; cinq valeurs différentes 28,48 %.

| Joueurs identiques | Brelan ou mieux | Deux paires | Une paire | Cinq valeurs | Part équitable | Plus grand écart (seuil : ≤ 5 ; rejet > 10) |
|---|---|---|---|---|---|---|
| H5, duel | 47,0 ± 1,4 | 50,4 | 50,1 | 50,4 | 50 | 3,0 ✅ |
| H5, 3 j | 26,9 ± 0,9 | 30,9 | 33,2 | 36,3 | 33,3 | **6,4 ⚠️** |
| H5, 4 j | 18,2 ± 0,5 | 22,4 | 25,1 | 27,9 | 25 | **6,8 ⚠️** |
| H5s, duel | 48,1 | 50,3 | 50,0 | 50,3 | 50 | 1,9 ✅ |
| H5s, 3 j | 30,2 | 34,0 | 33,9 | 33,1 | 33,3 | 3,1 ✅ |
| H5s, 4 j | 22,1 | 26,7 | 25,4 | 24,3 | 25 | 2,9 ✅ |
| H1, 2 / 3 / 4 j | 49,7 / 32,9 / 24,2 | | | | | ≤ 0,8 ✅ |
| Population, 2 / 3 / 4 j | 50,9 / 33,3 / 25,6 | | | | | ≤ 0,9 ✅ |

- **Avec des joueurs variés ou des débutants, la main ne pèse rien.** C'est le cas des parties réelles les plus probables.
- **Entre experts H5 identiques à 3 et 4 joueurs**, une main sans paire est un léger avantage et un brelan un handicap : de 6 à 7 points, pour 6 % des mains. C'est entre le seuil d'acceptation (5) et le seuil de rejet (10). Pour H5s, l'écart reste sous 5.
  - ⚠️ Explication probable, **non vérifiée** : avec moins de valeurs différentes en main, un joueur a moins d'annonces vraies variées ; il doit plus souvent bluffer ou répéter une valeur, ce que des experts identiques sanctionnent mieux.
  - La mesure de B1 (duel seulement) ne pouvait pas le voir.
- **Proposition :** accepter ce résidu pour la V1, sans changer de règle. Il ne concerne que des experts identiques et une main sur seize. Une vraie mesure sur des parties réelles dira s'il existe chez des humains.

### 12.2 Stabilité avec d'autres populations
10 000 donnes par case. Égalités sans et avec mort subite B ; parts de victoire de H5, H5s et H6 (moyenne de 10 revanches) face à la population.

| Population | Joueurs | Égalités sans / avec mort subite B | H5 | H5s | H6 | Équitable |
|---|---|---|---|---|---|---|
| Référence | 2 / 3 / 4 | 16,4 / 3,5 · 24,0 / 5,4 · 26,2 / 5,6 | 54,7 · 42,3 · 34,1 | 56,9 · 36,1 · 25,8 | 63,8 · 47,3 · 37,0 | 50 · 33,3 · 25 |
| Débutants | 2 / 3 / 4 | 17,8 / 4,0 · 23,0 / 5,2 · 23,6 / 5,2 | 57,0 · 42,6 · 33,5 | 56,2 · 34,5 · 22,9 | 66,2 · 51,4 · 41,1 | |
| Experts | 2 / 3 / 4 | 18,7 / 3,6 · 22,9 / 5,0 · 26,5 / 5,9 | 51,8 · 38,4 · 29,7 | 49,6 · 28,8 · 19,2 | 63,4 · 43,0 · 32,8 | |
| Agressifs | 2 / 3 / 4 | 16,3 / 4,1 · 14,4 / 2,6 · 16,8 / 2,9 | 59,6 · 33,3 · 21,3 | 43,6 · 17,4 · 7,5 | 70,4 · 51,8 · 39,6 | |
| Uniforme | 2 / 3 / 4 | 16,0 / 3,0 · 20,5 / 4,1 · 21,8 / 4,2 | 55,4 · 40,4 · 29,9 | 50,2 · 28,4 · 17,1 | 66,6 · 48,3 · 37,8 | |

Compositions :
- **référence** : H1 25, H1a 10, H2 25, H4 20, H5 10, H5p 5, H5a 5 ;
- **débutants** : H0 10, H1 40, H1a 20, H2 30 ;
- **experts** : H4 20, H5 30, H5s 20, H5p 15, H5a 15 ;
- **agressifs** : H0 10, H1a 35, H2 20, H5a 25, P4 10 ;
- **uniforme** : 10 profils à parts égales.

Intervalles : ± 0,2 à 0,7 point.

- **Les conclusions principales tiennent dans toutes les populations :**
  - la mort subite ramène toujours les égalités sous 6 % (variante B). Avec A, c'est environ le double dans la population de référence ; par extrapolation (non mesuré ici), elle resterait sous 15 % ;
  - H6 reste toujours au-dessus de la part équitable après quelques revanches ;
  - H5s s'effondre face aux bluffeurs (7,5 % à 4 joueurs chez les agressifs). C'est une faiblesse du robot fixe, pas de la règle.
- **Les égalités sans mort subite varient beaucoup** selon la population (14 à 27 %). C'est un argument de plus pour la mort subite.

### 12.3 Intervalles de confiance

| Mesure | Moyenne | Intervalle « naïf » (parties supposées indépendantes) | Par unité (méthode de B1) | Rééchantillonnage des unités |
|---|---|---|---|---|
| Duel H5s contre H1, 2 parties en miroir par donne | 67,11 % | ± 0,62 | ± 0,63 | [66,50 ; 67,76] (± 0,63) |
| Séries de 10 revanches, H6 contre H1 | 65,89 % | ± 0,46 | ± 0,42 | [65,48 ; 66,32] (± 0,42) |

- **La méthode de B1 est confirmée.** Les trois calculs donnent la même largeur, à 0,04 point près.
- Pour les séries, l'intervalle naïf est même un peu **plus large** : il n'y a pas de fausse précision.
- ⚠️ Cela **corrige une hypothèse prudente** formulée pendant l'étude : on craignait des intervalles trop étroits pour les séries. Ce n'est pas le cas.

### 12.4 Vérifiabilité avant B4 (pertes, doubles versements, erreurs de sauvegarde)
Ce que l'implémentation devra permettre de vérifier sur des **profils de test isolés**, avant toute mise en service :
1. **Aucun double versement** (inv. 8) : l'identifiant de partie est écrit **dans le profil, dans la même écriture** que les Crédits et l'XP. Le modèle montre qu'une marque tenue seulement dans une file laisse 6 doubles versements sur 14 séquences de panne.
2. **Aucune perte** : une clôture interrompue est reprise et versée une fois, et une seule.
3. **Erreurs de sauvegarde** : on simule un échec d'écriture à chaque étape de la clôture. Le résultat doit être « versé une fois » ou « rien versé, repris plus tard », jamais « versé deux fois » ni « perdu sans trace ».
4. **Total versé ≤ palier** (inv. 4) dans chaque issue : victoire, partage, forfait, mort subite, déconnexion.
5. **Confidentialité** (C8) : aucun message réseau vers un client ne contient les cartes cachées ou les points secrets d'un autre joueur. À vérifier en lisant les messages envoyés, sur deux vrais clients.
6. **Journal de partie** côté serveur : donne, annonces, décisions, expirations et issue. Il permet de rejouer une partie contestée et de comparer avec le moteur simulé.
- 🔒 Toute modification de `Profils` et tout nouveau champ persistant demandent votre accord technique séparé (B3).

## 13. Limites et essais réels nécessaires

**Limites de B1 bis :**
- Les joueurs simulés sont des règles simples. Les résultats dépendent d'eux et des populations supposées (§ 12.2).
- H6 n'apprend qu'à partir des défis, sur une seule série. Un humain apprend aussi des expressions, des hésitations et d'une partie à l'autre.
- Les durées viennent d'un **modèle par phases** (hypothèses), pas de mesures.
- **Économie :**
  - modèle horaire simplifié : 300 heures par cas, 10 s entre deux parties, pas de file d'attente ni de changement de table ;
  - Économie V2 appliquée d'après sa note (tranches et plafond), pas exécutée dans Studio ;
  - le seuil « anormalement rapide » vient du modèle de durée : il devra être recalé sur les vraies durées.
- Les ententes par la voix ou par une messagerie externe ne sont pas modélisées. Les comptes complices le sont seulement par des stratégies simples.
- La mort subite simulée traite plus simplement l'exclusion d'un finaliste (§ 6.1, point 9).
- La table mixte (§ 5) garde une parité de partie fixe.
- Les invariants du forfait sont vérifiés sur un modèle des règles, pas sur un code réel (§ 8.2).

**Ce qui exige de vrais joueurs** (inchangé depuis B1, complété) :
- compréhension des règles, de la mort subite et, s'il est retenu, du joker ;
- plaisir et rejouabilité ;
- vraies durées sur téléphone (15 et 10 s) et taux réel d'actions perdues ;
- perception d'une récompense réduite (protection B ou O4r) : elle doit être annoncée clairement et sans reproche ;
- indices involontaires ; abandons et reconnexions ;
- absence de fuite d'information sur de vrais clients ;
- essais à deux clients, sur téléphone, à la manette (intervention du propriétaire).

## 14. Ce qui exige encore B0

Rien n'a été recréé. Restent dépendants de B0, resté sur le PC Windows :
1. **la variante F** (« deux valeurs proposées par Victoria ») : sans objet pour la V1 si la valeur à l'honneur reste abandonnée ;
2. **la comparaison avec les simulations de B0** : paramètres, profils et données d'égalités (24 à 35 % et 7 à 13 %) ;
3. **les 14 décisions de B0, ses maquettes et les règles originales du dossier.** Il faudra vérifier qu'aucune ne contredit :
   - la mort subite ;
   - l'exclusion à 3 expirations cumulées ;
   - le joker de défi ;
   - les protections économiques.

  La mise en scène proposée (§ 6.6) devra aussi être rapprochée des maquettes de B0.

## 15. Reproductibilité
- **Python 3.9.6, bibliothèque standard seulement** (`multiprocessing`, 8 processus). Durée totale de B1 bis sur ce Mac : environ 30 minutes.
- **Graines :** donne d = graine × 1 000 003 + d (graine 2026 par défaut) ; `bis_5` et `bis_7` fixent leurs graines dans le code ; chaque JSON enregistre sa configuration et sa première donne.
- **Commandes et sorties :** voir le `README.md`. Chaque script écrit son journal (`log_bis_*.txt`) et ses résultats bruts (`resultats_bis/`, 361 fichiers JSON).
- **Contrôles journalisés :**
  - `log_nonregression.txt` : B1 rejoué à l'identique, 2 400 / 2 400 ;
  - `log_controles_bis.txt` : mort subite, test de bruit, historique public de H6.
- **Rapport :** `python3 rapport/generer_rapport.py` régénère ce document HTML à partir du texte et des résultats. Aucune ressource externe : tout est intégré au fichier.

## 16. Arbitrages nécessaires avant B2

| # | Question | Recommandation | Alternative |
|---|---|---|---|
| 1 | Variante de mort subite | **A** (un tour, toutes tailles) | B (deux tours au plus, moins de partages) ; D (sans) |
| 2 | Exclusion pour inactivité | **3 expirations cumulées**, avec avertissements | garder « 2 consécutives ou 3 cumulées » (C9) |
| 3 | Protections économiques | **B** (récompense proportionnelle à la durée des parties anormalement rapides) + **O4r** (6 victoires, 90 %, ×0,1) | O4r à ×0,25 (laisse la table de 4 complices au-dessus de 6 500 bruts) ; seuil 85 % (plus strict, plus de faux positifs) |
| 4 | Victoires réduites par O4r | **Neutres** pour les missions, le bonus du jour et les séries (série conservée sans hausse) | les compter normalement |
| 5 | Joker de défi | **Option**, plutôt réservée aux tables de 3 | pas de joker (décideur tournant seul) |
| 6 | Mesure des experts | Habileté avec **H5s** ; résistance (H0, profils purs) avec **H6** sur les parties 6 à 10 ; seuils inchangés | garder H5 pour tout (deux indicateurs restent en échec) |
| 7 | Grille de Crédits | **150 / 340 / 600** | 120 / 300 / 600 |
| 8 | Identifiant de partie dans le profil (B3/B4) | **Oui**, dans la même écriture que les Crédits (🔒 accord technique séparé) | marque dans une file seulement (doubles versements possibles) |
| 9 | Résidus acceptés pour la V1 | **Accepter** : sièges entre experts identiques (jusqu'à 3,2 points en partie isolée) ; poids de la main entre experts H5 (6 à 7 points) ; entente à 3 (effet propre 60 à 68 %) | étudier un remède dans B2 |

Rien d'autre ne bloque B2 : les autres règles sont validées ou provisoires (§ 3).
