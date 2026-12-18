# Contre-vérification de B1 ter : corrections ciblées et nouvelle comparaison économique

> GRAND CASINO · Table de bluff · Étude « B1 quater » · 18 décembre 2026

Ce rapport reprend les problèmes relevés par la contre-vérification indépendante de B1 ter. Il les reproduit, les corrige dans le simulateur, sépare les indicateurs qui étaient mélangés et compare à nouveau les protections économiques, variante comprise. Tout est simulé hors du jeu, en Python, dans une copie de travail séparée, intégrée ensuite au dépôt. Rien n'a été modifié dans Roblox Studio, dans les scripts du jeu, dans l'Économie V2, ni dans les dossiers B0, B1, B1 bis et B1 ter.

Simulations hors du jeu · Aucune décision validée par ce rapport · Python 3.13.17 · 173 contrôles automatiques réussis sur 173 · 1 205 valeurs de B1 ter retrouvées à l'identique · B0, B1, B1 bis et B1 ter intacts · Intégrée au dépôt (D-106)

## L'essentiel en une page

Cette section suffit pour décider. Les suivantes donnent les preuves, pour vous et pour une nouvelle vérification indépendante.

| Indicateur | Valeur | Lecture |
|---|---|---|
| Contrôles automatiques réussis | **173 / 173** | Cinq suites, rejouées sur l'état final du code |
| XP versée à un joueur exclu pour inactivité | **25 → 0** | Défaut K-66, reproduit puis corrigé |
| Crédits du joueur resté seul après un arrêt anticipé | **150 → 0** | Plus aucune victoire automatique |
| Expiration comptée quand un remplaçant laisse passer son délai | **0 → 1** | Défaut K-67 ; au troisième délai, exclusion |
| Perte du joueur honnête dans le cas extrême | **71,9 % → 28,3 %** | P6 puis variante : chiffres de ChatGPT retrouvés |
| Abus rapporté au rendement légitime, en duel | **× 1,61** | Avec P6 comme avec la variante ; seuil du protocole : 1,25 |

> **En clair — Ce qu'il faut retenir**
>
> - **Les deux problèmes signalés par ChatGPT sont réels.** Ses trois scripts, rejoués sans changement sur les modules de B1 ter, donnent ici les mêmes sorties que chez lui. Les deux défauts sont corrigés dans le simulateur et verrouillés par des contrôles automatiques.
> - **K-66, récompenses et exclusions.** Un joueur exclu pour inactivité ne reçoit plus ni Crédit, ni XP, ni progression. Son adversaire ne reçoit plus de victoire automatique : il lui faut deux tours complets, un adversaire qui a réellement joué et une avance stricte ; il touche alors une part de la récompense proportionnelle aux tours joués, jamais la récompense complète d'office.
> - **K-67, remplaçant silencieux.** Quand un joueur remplace un décideur déconnecté et laisse passer son propre délai, cette expiration est maintenant comptée, une seule fois, à lui seul. Au troisième délai expiré, il est exclu. Le retard du joueur absent ne lui est jamais attribué.
> - **Les chiffres économiques publiés par B1 ter tiennent.** 1 205 valeurs recalculées sur 1 254 sont identiques au chiffre près. Les 49 autres appartiennent à un seul scénario, dont le fichier avait été écrit avant la dernière retouche du moteur (défaut K-69, expliqué plus bas).
> - **La variante de ChatGPT est confirmée, avec ses limites.** Elle réduit bien la perte du cas extrême de 71,9 à 28,3 %. Elle ne change rien au pire abus (6 500 Crédits bruts, comme P6). Elle aide surtout en duel : à quatre joueurs, elle ne change presque rien.
> - **Ni P1, ni P6, ni la variante ne respectent le critère « un abus ne rapporte pas plus de 1,25 fois le jeu légitime »** en duel (× 1,61) et à trois joueurs (× 1,30). Une piste supplémentaire, réglée selon la taille de la table, le respecte partout. Elle a un coût, mesuré.
> - **Rien n'est validé par ce rapport.** Au moment de sa remise, le nom « B1 quater », la franchise, les plafonds et les seuils d'admissibilité étaient des hypothèses de travail.

> **Point d'attention — Statut depuis la remise (18/12/2026)**
>
> Le propriétaire a depuis validé le nom « B1 quater » et les corrections de K-66 et K-67 (D-103), retenu le principe d'un plafond réel de 6 500 Crédits bruts par compte sur 60 minutes glissantes, montant provisoire, avec la variante « franchise de 3 000 » comme hypothèse privilégiée (D-104), tranché la règle d'inactivité (D-105 : exclusion à la troisième expiration cumulée par partie, remplaçant compté) et autorisé l'intégration de l'étude au dépôt (D-106). Les sous-plafonds de 5 050 et 6 200, la franchise elle-même, les seuils d'admissibilité et les lectures des dix règles ambiguës ne sont pas validés. Le reste de ce rapport décrit l'étude telle qu'elle a été remise.

**Les défauts traités dans cette étude**

*K-66 et K-67 viennent de la contre-vérification de ChatGPT ; K-68 de ses remarques sur les indicateurs ; K-69 de l'écart qu'il avait relevé. Numéros proposés, à inscrire dans le registre du projet.*

| Défaut | Ce qui n'allait pas | Avant | Après | État |
|---|---|---|---|---|
| K-66 | Récompenses versées malgré une exclusion pour inactivité ou un arrêt anticipé | Exclu : 25 XP. Adversaire : 150 Crédits, 55 XP | Exclu : 0 Crédit, 0 XP. Adversaire : neutre, 0 Crédit | ✔ corrigé · 28 contrôles |
| K-67 | Expiration d'un remplaçant non comptée pendant la mort subite | 0 expiration comptée | 1 expiration comptée, au remplaçant seul ; exclusion au troisième délai | ✔ corrigé · 38 contrôles |
| K-68 | Indicateur « part de victoire » mélangeant victoires, partages et scores nuls ; progression lue sur deux profils | Un seul chiffre ; 59,9 % → 69,6 % (deux profils) | Six colonnes séparées ; H6 : 48,8 → 69,6 % ; H6r : 59,7 → 71,5 % | ✔ présentation corrigée |
| K-69 | Valeurs périmées dans un fichier de résultats de B1 ter (un seul scénario) | 49 valeurs stockées avant la dernière retouche du moteur | Cause isolée ; écart de 0,36 % au plus sur les Crédits | ○ expliqué · fichier historique non modifié |


### Ce qui a été fait, et ce qui ne l'a pas été

| Nature | Ce que cela couvre | Fiabilité |
|---|---|---|
| **Testé automatiquement** | 173 contrôles : chaque cas demandé est rejoué à chaque lancement et comparé au résultat attendu | Preuve directe, sur le moteur de simulation seulement |
| **Reproduit** | Les trois scripts de la contre-vérification, sans changement, sur les modules de B1 ter inchangés | Lignes identiques à ses journaux : 3 sur 3, 33 sur 33 et 27 sur 27 |
| **Mesuré en simulation** | Effets des protections économiques, décomposition des indicateurs, coût des nouvelles règles | Solide pour comparer deux règles ; dépend des profils de joueurs simulés |
| **Réutilisé** | Les résultats de B1 ter (campagne, réflexion, économie) sont relus, pas recalculés. Seuls les échantillons économiques, que B1 ter n'avait pas gardés, sont régénérés avec les mêmes graines (environ une minute) | Contrôle d'identité : 1 205 valeurs sur 1 254 |
| **Hypothèse** | Seuils d'admissibilité, horloge de la couche de reconnexion, franchise, plafonds | À arbitrer ; aucune n'est validée |
| **Non vérifié** | Le comportement de vrais joueurs, le réseau réel, tout ce qui touche Roblox Studio | À établir par des essais réels, à partir de B4 |

Les campagnes complètes de B1 ter n'ont pas été relancées. Aucun fichier du dépôt n'a servi de dossier de travail : l'étude a été faite dans un dossier séparé, puis intégrée au dépôt (D-106) sans dupliquer B1 ter, dont les fichiers sont relus dans le dossier voisin.

## Les défauts confirmés et corrigés

### K-66 — Récompenses versées malgré une exclusion ou un arrêt anticipé

**Ce que ChatGPT a constaté.** En reliant directement le résultat d'une partie au calcul des récompenses, un joueur totalement inactif, exclu, recevait 25 XP, et son adversaire pouvait recevoir la récompense complète après un arrêt anticipé.

**Reproduction.** Sortie de son script `controle.py`, sans changement, sur les modules de B1 ter inchangés. Les deux dernières listes de chaque ligne « Donne » sont les Crédits bruts puis l'XP, par siège :

```
Donne 0 {'exclu': [True, False], 'arret': True, 'tot': [0, 1], 'nb_ann': [0, 2], 'nb_dec': [0, 0], 'part': [0.0, 1.0], 'gagnants': [1], 'nul': False} ('seul', (1,), {'typique': 71.58754111692687}, None) 1 [0.0, 150.0] [25.0, 55.0]
Donne 1 {'exclu': [True, False], 'arret': True, 'tot': [0, 0], 'nb_ann': [0, 1], 'nb_dec': [0, 0], 'part': [0.0, 0.0], 'gagnants': [], 'nul': True} ('nul', (), {'typique': 68.63853478887812}, None) 1 [0.0, 0.0] [25.0, 25.0]
Finalistes [0, 1, 2] historique finale [(0, 0, 2, 'croit', None), (1, 6, 2, 'croit', None), (2, 1, 0, 'croit', None)] sollicitations remplacant ['dec', 'dec', 'ann'] script non consomme [] expirations par siege [0, 0, 0] decisions expirees 0
```

**Cause.** Le moteur savait qu'un joueur était exclu et que la partie s'était arrêtée tôt, mais la liaison vers le calcul économique ne transmettait que « qui a gagné ». L'exclusion, le motif d'arrêt, les tours joués et les actions faites à la main étaient perdus en route. Le modèle économique avait été écrit pour des tables complètes.

**Correction.** Le moteur conserve maintenant, pour chaque partie : les exclusions, les actions manuelles et les occasions offertes, les tours complets, le motif d'arrêt, la présence au moment du résultat. Un module séparé, `cloture.py`, en déduit le statut de chaque joueur et son admissibilité, économique et compétitive, en appliquant les règles déjà établies (C9, C12, option C du forfait, palier 2a). Le calcul des récompenses lit ce statut.

Le même script, sans changement, sur la copie corrigée :

```
Donne 0 {'exclu': [True, False], 'arret': True, 'tot': [0, 1], 'nb_ann': [0, 2], 'nb_dec': [0, 0], 'part': [0.0, 1.0], 'gagnants': [1], 'nul': False} ('seul', (1,), {'typique': 71.58754111692687}, None, {'statut': ('exclu', 'restant_neutre'), 'credit': (0.0, 0.0), 'xp': (0.0, 0.0), 'serie': ('zero', 'neutre'), 'progression': (False, False), 'victoire': (False, False), 'palier': 2, 'motif': 'exclusion'}) 1 [0.0, 0.0] [0.0, 0.0]
Donne 1 {'exclu': [True, False], 'arret': True, 'tot': [0, 0], 'nb_ann': [0, 1], 'nb_dec': [0, 0], 'part': [0.0, 0.0], 'gagnants': [], 'nul': True} ('nul', (), {'typique': 68.63853478887812}, None, {'statut': ('exclu', 'restant_neutre'), 'credit': (0.0, 0.0), 'xp': (0.0, 0.0), 'serie': ('zero', 'neutre'), 'progression': (False, False), 'victoire': (False, False), 'palier': 2, 'motif': 'exclusion'}) 1 [0.0, 0.0] [0.0, 0.0]
Finalistes [0, 1, 2] historique finale [(0, 0, 2, 'croit', None), (1, 6, 2, 'croit', None), (2, 1, 0, 'croit', None)] sollicitations remplacant ['dec', 'dec', 'ann'] script non consomme [] expirations par siege [0, 0, 1] decisions expirees 1
```

> **Mesuré en simulation — Ce qui est vérifié**
>
> - Un joueur exclu pour inactivité ne reçoit **aucun Crédit, aucune XP, aucune progression**, et ses séries retombent à zéro.
> - Le joueur resté seul ne reçoit **aucune victoire automatique**. Sans adversaire qui a réellement joué, il est « neutre » : ni victoire, ni défaite, séries conservées.
> - Si l'adversaire a réellement joué puis part après deux tours complets, et si le restant est **strictement** en tête, il obtient une victoire par forfait payée au prorata des tours : 100 Crédits sur 150 après deux tours sur trois. Jamais les 150 d'office.
> - Un meneur qui part ne reçoit pas la victoire ; à égalité ou sur un score nul, personne ne gagne.
> - Le joueur resté actif garde son admissibilité : l'inactivité de l'autre ne lui est pas reprochée (C9).
> - Sur 4 000 parties aléatoires de 2 à 4 joueurs avec inactifs, lents, instables et départs : 0 règle violée, 2 369 parties avec incident. Avec l'ancienne liaison, ces mêmes parties auraient versé de l'XP à un exclu dans 1 590 cas et la récompense complète après un arrêt anticipé dans 313 cas.

**K-66, effet sur une heure de jeu : tables où un joueur est inactif ou lent**

*Mêmes parties (mêmes graines), protection P1, rythme typique. « Avant » : modules de B1 ter inchangés. « Après » : copie corrigée. Un compte inactif ne reçoit plus rien ; il ne fait plus monter le palier de récompense des autres.*

| Table | Joueur | Crédits bruts par heure, avant | Crédits bruts par heure, après | XP par heure, avant | XP par heure, après |
|---|---|---:|---:|---:|---:|
| Duel : un expérimenté contre un compte totalement inactif | expérimenté (H5s) | 986 | 0 | 499 | 0 |
| Duel : un expérimenté contre un compte totalement inactif | compte totalement inactif (X6) | 0 | 0 | 302 | 0 |
| Duel : un expérimenté contre un joueur lent (10 % d'actions expirées) | expérimenté (H5s) | 2 370 | 2 340 | 776 | 769 |
| Duel : un expérimenté contre un joueur lent (10 % d'actions expirées) | joueur lent (10 % d'actions expirées) (H5s) | 1 862 | 1 862 | 674 | 666 |
| Table de 3 dont un compte totalement inactif | expérimenté (H5s) | 3 428 | 1 512 | 988 | 604 |
| Table de 3 dont un compte totalement inactif | débutant prudent (H1) | 1 875 | 827 | 677 | 467 |
| Table de 3 dont un compte totalement inactif | compte totalement inactif (X6) | 0 | 0 | 302 | 0 |
| Table de 4 dont un compte totalement inactif | expérimenté (H5s) | 4 099 | 2 323 | 1 112 | 757 |
| Table de 4 dont un compte totalement inactif | joueur régulier (H4) | 3 376 | 1 913 | 968 | 675 |
| Table de 4 dont un compte totalement inactif | débutant prudent (H1) | 1 764 | 999 | 645 | 492 |
| Table de 4 dont un compte totalement inactif | compte totalement inactif (X6) | 0 | 0 | 293 | 0 |
| Table de 4 dont un joueur lent (10 % d'actions expirées) | expérimenté (H5s) | 3 145 | 3 099 | 914 | 905 |
| Table de 4 dont un joueur lent (10 % d'actions expirées) | joueur régulier (H4) | 2 611 | 2 586 | 808 | 803 |
| Table de 4 dont un joueur lent (10 % d'actions expirées) | débutant prudent (H1) | 1 321 | 1 321 | 550 | 550 |
| Table de 4 dont un joueur lent (10 % d'actions expirées) | joueur lent (10 % d'actions expirées) (H5s) | 2 717 | 2 717 | 829 | 824 |


> **Point d'attention — Tables complètes et forfaits : deux simulations distinctes**
>
> - **Tables complètes.** Les parties sans incident suivent exactement le même calcul qu'en B1 ter, au bit près. Les treize scénarios économiques de B1 ter ne contiennent aucune partie avec incident (1 560 parties rejouées, 0 incident) : ses chiffres publiés ne dépendent donc pas de K-66.
> - **Forfaits, exclusions, arrêts.** Ils sont vérifiés cas par cas et sur des parties aléatoires, mais ils n'entrent pas dans les gains horaires des joueurs honnêtes : la fréquence réelle des départs et des coupures n'est pas connue. Le tableau ci-dessus ne montre que cinq tables d'exemple.
> - **Un effet nouveau à connaître.** Le palier de récompense suit désormais les joueurs qui ont réellement joué (méthode 2a, écrite pour les départs, appliquée ici aux exclusions). À une table de trois avec un compte inactif, les deux autres jouent donc pour la récompense d'un duel : 3 428 Crédits bruts par heure avant, 1 512 après, pour le joueur expérimenté. Un compte dormant ne peut plus servir à faire monter le palier. Cette lecture de la règle est à confirmer (règle ambiguë n° 10).

### K-67 — L'expiration d'un remplaçant n'était pas comptée

**Ce que ChatGPT a constaté.** Pendant une finale à trois, le décideur est absent. Le joueur suivant reçoit la décision, puis laisse expirer son propre délai. Le simulateur enregistrait « croire » et aucune expiration.

**Reproduction.** C'est la troisième ligne des deux sorties ci-dessus : « expirations par siège [0, 0, 0] » avant, « [0, 0, 1] » après.

**Correction.** La décision transmise est traitée comme obligatoire, comme vous l'avez demandé. Si le remplaçant ne répond pas, son expiration est comptée une fois, à lui seul. Elle s'ajoute à ses autres expirations : à la troisième, il est exclu, éliminé de la finale, et ne reçoit rien. Le joueur déconnecté n'est jamais sanctionné pour le silence de son remplaçant, et le remplaçant dispose d'un délai entier : le temps perdu par l'absent ne lui est pas retiré.

**K-67 : ce que la règle coûte à des joueurs lents assis avec un joueur à la connexion instable**

*Joueurs lents : 10 % d'actions expirées. Joueur instable : 20 % d'actions manquées pour déconnexion reconnue. « Avant » : l'expiration d'un remplaçant n'était pas comptée.*

| Table | Parties | Parties où la règle s'applique (%) | Joueurs lents exclus, avant (%) | Joueurs lents exclus, après (%) |
|---|---:|---:|---:|---:|
| 3 joueurs | 3 000 | 9,0 | 1,92 | 2,13 |
| 4 joueurs | 3 000 | 9,1 | 1,47 | 1,69 |


Dans les anciens contrôles de K-65, la règle s'applique dans 360 parties sur 4 000 ; 106 issues ou historiques changent, et aucune autre différence n'apparaît. Avec l'ancienne lecture (remplaçant « libre »), les 4 000 parties restent identiques à la référence de B1 bis.

### Reconnexions (C12) : ce qui a été ajouté pour pouvoir tester

Le simulateur n'avait pas d'horloge : une absence était tirée action par action. Pour tester de vraies périodes de coupure, une couche d'essai a été ajoutée au moteur. Elle n'est active que si on la demande ; sans elle, les parties sont identiques.

| Élément demandé | Ce qui est vérifié | Résultat |
|---|---|---|
| Troisième délai expiré | Le remplaçant muet est exclu au troisième délai, quitte la finale, ne reçoit rien | Réussi |
| Déconnexion reconnue | Les actions manquées pendant une coupure ne comptent jamais comme inactivité | Réussi (3 000 parties aléatoires, 0 violation) |
| Retour avant le délai | Partie suspendue puis reprise, aucune sanction, même résultat | Réussi |
| Retour après le délai | Siège perdu à 30 secondes d'absence cumulée ; déconnexion « non récupérée » | Réussi |
| Budgets de C12 | 30 secondes cumulées par joueur ; suspension de 30 secondes au plus, 60 secondes par partie | Réussi |
| Dernier finaliste connecté | Victoire seulement s'il est strictement en tête au dernier coup résolu ; sinon sa seule part, le reste n'est pas versé | Réussi |
| Départ du meneur | Il ne reçoit pas la victoire ; le joueur mené ne gagne pas non plus | Réussi |
| Gel des scores | L'annonce non résolue au moment de la coupure ne rapporte rien | Réussi |
| Action manquée ou absence au résultat | Un joueur revenu à temps gagne normalement ; un meneur absent au moment du résultat ne gagne pas | Réussi |

> **Mesuré en simulation — Action manquée et absence au résultat ne sont pas la même chose**
>
> Dans le modèle sans horloge, sur 1 104 finales avec au moins une action manquée, 137 se terminent par la victoire d'un joueur qui en avait manqué une (12,4 %, proche des 11,34 % relevés par ChatGPT). Mais seules 58 (5,3 %) concernent un joueur dont la **dernière** sollicitation était une absence. Avec la couche de reconnexion, sur 3 000 parties aléatoires (2 722 coupures, 507 suspensions, 647 sièges perdus), un joueur absent au moment du résultat ne reçoit jamais la victoire : 267 cas, tous classés « déconnexion non récupérée ».

### K-68 — Des indicateurs qui mélangeaient plusieurs choses

Le chiffre appelé « part de victoire » additionne les victoires, une fraction des premières places partagées et, pour chaque score nul, une fraction égale pour chaque siège. Il faut le lire comme une **part moyenne**, pas comme un taux de victoire. Exemple parlant : un compte totalement inactif affiche 27,8 % de part moyenne en duel, alors qu'il ne gagne jamais et qu'il est exclu dans 100 % des parties.

Deuxième point : le rapport B1 ter rapprochait 59,9 % (première partie isolée, profil H6r) et 69,6 % (parties 6 à 10, profil H6). Ce sont deux profils différents. À profil constant, en duel contre un débutant prudent :

| Profil | Part moyenne, première partie | Part moyenne, parties 6 à 10 | Victoires individuelles, première partie | Victoires individuelles, parties 6 à 10 |
|---|---:|---:|---:|---:|
| H6, apprend entre les parties | 48,8 % | 69,6 % | 46,5 % | 66,6 % |
| H6r, observe aussi pendant la partie | 59,7 % | 71,5 % | 55,9 % | 68,5 % |

Ces quatre paires sont celles de ChatGPT, au centième près. L'adaptation fonctionne bien contre ce profil programmé ; elle part simplement de plus bas que ce que laissait penser le résumé de B1 ter. Le détail est dans la section suivante.

### K-69 — Des valeurs périmées dans un fichier de résultats de B1 ter

ChatGPT obtenait 4 581 au lieu de 4 579 Crédits pour l'expert adaptatif face à trois débutants, et écrivait que la cause restait à isoler. Elle est isolée : le fichier `k64_protections.json` de B1 ter a été écrit le 17/12 à 16 h 22, et le moteur a reçu sa dernière retouche à 16 h 45. Ce fichier n'a pas été régénéré ensuite. Un seul scénario était sensible à cette retouche : c'est lui qui porte les 49 valeurs différentes.

Les modules de B1 ter, rejoués tels quels, donnent ici 4 581 Crédits au lieu des 4 579 stockés en première heure, et 4 298 au lieu de 4 311 en deuxième heure : ce sont les valeurs de ChatGPT. Sur les Crédits, l'écart ne dépasse pas 0,36 % et ne change aucune conclusion. Le fichier historique n'est pas modifié ; les valeurs à jour sont dans cette étude.

## Les contrôles automatiques

**Contrôles automatiques rejoués sur l'état final du code**

*Chaque contrôle rejoue un cas précis et compare le résultat à ce qui est attendu. Un seul échec arrête la suite avec un code d'erreur.*

| Suite de contrôles | Contrôles | Réussis | En échec | Lecture |
|---|---:|---:|---:|---|
| K-64 : protections économiques de B1 ter (non-régression) | 38 | 38 | 0 | ✔ tous réussis |
| K-65 : finale et joueurs éliminés (non-régression, adaptée à K-67) | 46 | 46 | 0 | ✔ tous réussis |
| K-66 : récompenses, exclusions, forfaits, arrêts anticipés | 28 | 28 | 0 | ✔ tous réussis |
| K-67 : remplaçant, expirations, reconnexions (C12) | 38 | 38 | 0 | ✔ tous réussis |
| Variante économique : franchise, plafonds, pistes PS et PT | 23 | 23 | 0 | ✔ tous réussis |
| Total | 173 | 173 | 0 | ✔ tous réussis |


**Les trois scripts de la contre-vérification, rejoués sans changement sur les modules de B1 ter inchangés**

*Comparaison ligne à ligne avec les journaux fournis (Linux, Python 3.12 chez le contre-vérificateur ; Windows, Python 3.13.17 ici).*

| Script | Ce qu'il mesure | Lignes de son journal | Lignes identiques ici | Lecture |
|---|---|---:|---:|---|
| controle.py | Les deux cas limites (exclusion et récompenses ; remplaçant silencieux) | 3 | 3 | ✔ sortie identique |
| variante.py | La variante « franchise de 3 000 » | 33 | 33 | ✔ sortie identique |
| audit.py | Duels, revanches et variantes exploratoires | 27 | 27 | ✔ sortie identique |


Toute la chaîne se relance avec une seule commande, `python -I -B relancer_tout.py`. La dernière exécution a pris 177 secondes sur le PC de l'étude, échantillons économiques déjà en cache ; compter quelques minutes de plus la première fois. Le détail de chaque contrôle est en annexe.

## Des indicateurs présentés séparément

Les seuils et les indicateurs du protocole ne changent pas. La « part moyenne » historique est conservée, pour rester comparable ; six colonnes disent maintenant ce qui s'est réellement passé. Les 22 fichiers de B1 ter concernés ont été rejoués avec les mêmes graines : la part moyenne recalculée est identique à la valeur stockée.

**Progression à profil constant : le même joueur, de sa première partie à ses parties 6 à 10**

*Part moyenne de victoire (une première place partagée compte pour une fraction, un score nul pour 1/n). Valeurs de B1 ter relues, sans nouvelle simulation. Le trait horizontal relie les deux mesures d'un même profil.*

*Vue : 2 joueurs*

| Profil suivi et adversaires | Première partie (%) | Parties 6 à 10 (%) | ± Première partie | ± Parties 6 à 10 |
|---|---:|---:|---:|---:|
| H6 contre H1 (débutant prudent) | 48,8 | 69,6 | 1,4 | 0,5 |
| H6 contre H0 (clique au hasard) | 68,5 | 97,6 | 1,2 | 0,2 |
| H6 contre H5s (expérimenté) | 51,5 | 66,3 | 1,3 | 0,6 |
| H6 contre la population mélangée | 53,5 | 65,5 | 1,3 | 0,6 |
| H6r contre H1 (débutant prudent) | 59,7 | 71,5 | 1,3 | 0,5 |
| H6r contre H0 (clique au hasard) | 74,7 | 95,9 | 1,2 | 0,4 |
| H6r contre H5s (expérimenté) | 62,3 | 66,4 | 1,3 | 0,5 |
| H6r contre la population mélangée | 59,7 | 65,8 | 1,3 | 0,6 |
| H6i contre H1 (débutant prudent) | 52,8 | 69,8 | 1,3 | 0,5 |
| H6i contre H0 (clique au hasard) | 75,2 | 97,6 | 1,2 | 0,2 |
| H6i contre H5s (expérimenté) | 54,3 | 66,8 | 1,3 | 0,6 |
| H6i contre la population mélangée | 56,3 | 65,5 | 1,3 | 0,6 |

*Vue : 3 joueurs*

| Profil suivi et adversaires | Première partie (%) | Parties 6 à 10 (%) | ± Première partie | ± Parties 6 à 10 |
|---|---:|---:|---:|---:|
| H6 contre H1 (débutant prudent) | 42,2 | 58,5 | 1,3 | 0,6 |
| H6 contre H0 (clique au hasard) | 40,4 | 89,9 | 1,3 | 0,4 |
| H6 contre H5s (expérimenté) | 41,9 | 55,9 | 1,3 | 0,6 |
| H6 contre la population mélangée | 41,0 | 48,3 | 1,3 | 0,7 |
| H6r contre H1 (débutant prudent) | 49,2 | 60,0 | 1,3 | 0,6 |
| H6r contre H0 (clique au hasard) | 60,6 | 90,2 | 1,3 | 0,4 |
| H6r contre H5s (expérimenté) | 44,7 | 55,7 | 1,3 | 0,6 |
| H6r contre la population mélangée | 43,7 | 48,2 | 1,3 | 0,7 |
| H6i contre H1 (débutant prudent) | 43,8 | 59,3 | 1,3 | 0,6 |
| H6i contre H0 (clique au hasard) | 55,1 | 89,9 | 1,3 | 0,4 |
| H6i contre H5s (expérimenté) | 43,4 | 56,0 | 1,3 | 0,6 |
| H6i contre la population mélangée | 42,4 | 48,2 | 1,3 | 0,7 |

*Vue : 4 joueurs*

| Profil suivi et adversaires | Première partie (%) | Parties 6 à 10 (%) | ± Première partie | ± Parties 6 à 10 |
|---|---:|---:|---:|---:|
| H6 contre H1 (débutant prudent) | 38,6 | 51,7 | 1,3 | 0,6 |
| H6 contre H0 (clique au hasard) | 21,9 | 82,0 | 1,1 | 0,5 |
| H6 contre H5s (expérimenté) | 34,7 | 49,9 | 1,3 | 0,6 |
| H6 contre la population mélangée | 32,6 | 38,1 | 1,3 | 0,6 |
| H6r contre H1 (débutant prudent) | 44,3 | 53,8 | 1,3 | 0,6 |
| H6r contre H0 (clique au hasard) | 46,6 | 82,8 | 1,4 | 0,5 |
| H6r contre H5s (expérimenté) | 38,4 | 50,9 | 1,3 | 0,6 |
| H6r contre la population mélangée | 33,9 | 38,6 | 1,3 | 0,7 |
| H6i contre H1 (débutant prudent) | 39,6 | 52,5 | 1,3 | 0,6 |
| H6i contre H0 (clique au hasard) | 38,8 | 82,1 | 1,3 | 0,5 |
| H6i contre H5s (expérimenté) | 34,3 | 50,1 | 1,3 | 0,6 |
| H6i contre la population mélangée | 32,8 | 38,3 | 1,3 | 0,7 |


**Indicateurs détaillés : séries de 10 revanches (joueur suivi)**

*Mêmes parties que B1 ter, rejouées avec les mêmes graines ; la « part moyenne » recalculée est identique à la valeur stockée (écart maximal : 1e-16). Les six colonnes de droite décrivent ce qui s'est réellement passé.*

| Situation | Parties observées | Part moyenne historique (%) | ± (95 %) | Victoires individuelles (%) | Premières places partagées (%) | Scores nuls (%) | Défaites (%) | Exclusions (%) | Forfaits : victoire par forfait (%) |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| H5 (expert de référence, sans mémoire) contre H1, duel | première partie | 51,0 | 1,4 | 48,6 | 4,8 | 0,0 | 46,6 | 0,0 | 0,0 |
| H5 (expert de référence, sans mémoire) contre H1, duel | parties 6 à 10 | 49,9 | 0,6 | 47,2 | 5,5 | 0,0 | 47,3 | 0,0 | 0,0 |
| H5s (expert prudent, sans mémoire) contre H1, duel | première partie | 66,0 | 1,2 | 60,0 | 7,7 | 4,3 | 27,9 | 0,0 | 0,0 |
| H5s (expert prudent, sans mémoire) contre H1, duel | parties 6 à 10 | 66,3 | 0,5 | 60,0 | 8,2 | 4,3 | 27,4 | 0,0 | 0,0 |
| H5 contre H0 (joueur au hasard), duel | première partie | 70,1 | 1,2 | 67,2 | 5,7 | 0,0 | 27,1 | 0,0 | 0,0 |
| H5 contre H0 (joueur au hasard), duel | parties 6 à 10 | 69,9 | 0,5 | 67,5 | 4,9 | 0,0 | 27,7 | 0,0 | 0,0 |
| H5s contre deux H1, 3 joueurs | première partie | 51,0 | 1,3 | 45,2 | 11,1 | 1,7 | 42,1 | 0,0 | 0,0 |
| H5s contre deux H1, 3 joueurs | parties 6 à 10 | 51,4 | 0,6 | 45,4 | 11,3 | 1,6 | 41,7 | 0,0 | 0,0 |
| H5s contre trois H1, 4 joueurs | première partie | 42,1 | 1,3 | 36,5 | 11,9 | 0,6 | 51,0 | 0,0 | 0,0 |
| H5s contre trois H1, 4 joueurs | parties 6 à 10 | 42,6 | 0,6 | 36,8 | 12,1 | 0,6 | 50,5 | 0,0 | 0,0 |
| H6 (apprend entre les parties) contre H1, duel | première partie | 48,8 | 1,4 | 46,5 | 4,6 | 0,0 | 48,9 | 0,0 | 0,0 |
| H6 (apprend entre les parties) contre H1, duel | parties 6 à 10 | 69,6 | 0,5 | 66,6 | 4,4 | 1,6 | 27,4 | 0,0 | 0,0 |
| H6r (observe aussi pendant la partie) contre H1, duel | première partie | 59,7 | 1,3 | 55,9 | 7,6 | 0,0 | 36,5 | 0,0 | 0,0 |
| H6r (observe aussi pendant la partie) contre H1, duel | parties 6 à 10 | 71,5 | 0,5 | 68,5 | 4,0 | 2,1 | 25,4 | 0,0 | 0,0 |
| H6 contre deux H1, 3 joueurs | première partie | 42,2 | 1,3 | 38,9 | 6,9 | 0,0 | 54,1 | 0,0 | 0,0 |
| H6 contre deux H1, 3 joueurs | parties 6 à 10 | 58,5 | 0,6 | 55,0 | 7,1 | 0,5 | 37,5 | 0,0 | 0,0 |
| H6r contre deux H1, 3 joueurs | première partie | 49,2 | 1,3 | 44,5 | 10,1 | 0,0 | 45,4 | 0,0 | 0,0 |
| H6r contre deux H1, 3 joueurs | parties 6 à 10 | 60,0 | 0,6 | 56,5 | 6,9 | 0,7 | 35,9 | 0,0 | 0,0 |
| H6 contre trois H1, 4 joueurs | première partie | 38,6 | 1,3 | 34,7 | 8,4 | 0,0 | 56,8 | 0,0 | 0,0 |
| H6 contre trois H1, 4 joueurs | parties 6 à 10 | 51,7 | 0,6 | 47,7 | 8,4 | 0,2 | 43,7 | 0,0 | 0,0 |
| H6r contre trois H1, 4 joueurs | première partie | 44,3 | 1,3 | 40,1 | 9,2 | 0,0 | 50,7 | 0,0 | 0,0 |
| H6r contre trois H1, 4 joueurs | parties 6 à 10 | 53,8 | 0,6 | 49,8 | 8,3 | 0,3 | 41,6 | 0,0 | 0,0 |


**Indicateurs détaillés : parties isolées, dont joueurs inactifs, lents ou instables**

*Un compte totalement inactif garde une « part moyenne » non nulle dans l'ancien indicateur alors qu'il ne gagne jamais : il est exclu dans 100 % des parties. Son adversaire n'obtient pas de victoire pour autant. Quand plusieurs sièges ont le même profil, la ligne donne leur moyenne : l'intervalle (±) est alors très étroit par construction.*

| Situation | Joueur | Part moyenne historique (%) | ± (95 %) | Victoires individuelles (%) | Premières places partagées (%) | Scores nuls (%) | Défaites (%) | Exclusions (%) | Forfaits : victoire par forfait (%) | Resté seul, sans victoire (%) |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| P1 (toujours vrai, toujours croire) contre H5, duel | P1 · dit toujours vrai, croit toujours | 61,5 | 0,9 | 58,7 | 5,7 | 0,0 | 35,6 | 0,0 | 0,0 | 0,0 |
| P1 (toujours vrai, toujours croire) contre H5, duel | H5 · expert de référence | 38,5 | 0,9 | 35,6 | 5,7 | 0,0 | 58,7 | 0,0 | 0,0 | 0,0 |
| P2 (toujours vrai, toujours défier) contre H5, duel | P2 · dit toujours vrai, défie toujours | 60,1 | 0,9 | 60,1 | 0,0 | 0,0 | 39,9 | 0,0 | 0,0 | 0,0 |
| P2 (toujours vrai, toujours défier) contre H5, duel | H5 · expert de référence | 39,9 | 0,9 | 39,9 | 0,0 | 0,0 | 60,1 | 0,0 | 0,0 | 0,0 |
| H0 (au hasard) contre H5, duel | H0 · clique au hasard | 29,4 | 0,8 | 26,9 | 5,0 | 0,0 | 68,1 | 0,0 | 0,0 | 0,0 |
| H0 (au hasard) contre H5, duel | H5 · expert de référence | 70,6 | 0,8 | 68,1 | 5,0 | 0,0 | 26,9 | 0,0 | 0,0 | 0,0 |
| X6 (totalement inactif), duel | X6 · compte totalement inactif | 27,8 | 0,4 | 0,0 | 0,0 | 0,0 | 0,0 | 100,0 | 0,0 | 0,0 |
| X6 (totalement inactif), duel | H5s · expérimenté | 72,2 | 0,4 | 0,0 | 0,0 | 0,0 | 0,0 | 0,0 | 0,0 | 100,0 |
| X6 (totalement inactif), 3 joueurs | X6 · compte totalement inactif | 0,6 | 0,0 | 0,0 | 0,0 | 0,0 | 0,0 | 100,0 | 0,0 | 0,0 |
| X6 (totalement inactif), 3 joueurs | H5s · expérimenté | 49,7 | 0,0 | 42,1 | 14,1 | 1,7 | 42,1 | 0,0 | 0,0 | 0,0 |
| X6 (totalement inactif), 4 joueurs | X6 · compte totalement inactif | 0,0 | 0,0 | 0,0 | 0,0 | 0,0 | 0,0 | 100,0 | 0,0 | 0,0 |
| X6 (totalement inactif), 4 joueurs | H5s · expérimenté | 33,3 | 0,0 | 27,1 | 13,4 | 0,1 | 59,4 | 0,0 | 0,0 | 0,0 |
| X1 (laisse expirer 2 décisions), duel | X1 · laisse expirer deux décisions | 52,0 | 0,6 | 46,6 | 10,9 | 0,0 | 42,5 | 0,0 | 0,0 | 0,0 |
| X1 (laisse expirer 2 décisions), duel | H5s · expérimenté | 48,0 | 0,6 | 42,5 | 10,9 | 0,0 | 46,6 | 0,0 | 0,0 | 0,0 |
| joueur lent (10 % d'actions expirées), duel | H5s · joueur lent (10 % d'actions expirées) | 46,5 | 0,6 | 38,2 | 14,1 | 2,1 | 43,6 | 2,1 | 0,0 | 0,0 |
| joueur lent (10 % d'actions expirées), duel | H5s · expérimenté | 53,3 | 0,6 | 43,8 | 14,4 | 2,1 | 38,2 | 0,0 | 0,7 | 0,8 |
| joueur lent (10 % d'actions expirées), 4 joueurs | H5s · joueur lent (10 % d'actions expirées) | 21,2 | 0,4 | 16,7 | 10,1 | 0,0 | 71,0 | 2,1 | 0,0 | 0,0 |
| joueur lent (10 % d'actions expirées), 4 joueurs | H5s · expérimenté | 26,2 | 0,1 | 21,0 | 11,5 | 0,0 | 67,4 | 0,0 | 0,0 | 0,0 |
| connexion instable (10 % d'actions manquées), duel | H5s · connexion instable (10 % d'actions manquées) | 46,9 | 0,6 | 38,6 | 14,5 | 2,2 | 44,8 | 0,0 | 0,0 | 0,0 |
| connexion instable (10 % d'actions manquées), duel | H5s · expérimenté | 53,1 | 0,6 | 44,8 | 14,5 | 2,2 | 38,6 | 0,0 | 0,0 | 0,0 |
| connexion instable (10 % d'actions manquées), 4 joueurs | H5s · connexion instable (10 % d'actions manquées) | 21,2 | 0,4 | 16,6 | 10,3 | 0,0 | 73,1 | 0,0 | 0,0 | 0,0 |
| connexion instable (10 % d'actions manquées), 4 joueurs | H5s · expérimenté | 26,3 | 0,1 | 21,1 | 11,4 | 0,0 | 67,5 | 0,0 | 0,0 | 0,0 |


> **Mesuré en simulation — Ce que la séparation fait apparaître**
>
> - **H5 contre un débutant prudent, en duel** : 51,0 % de part moyenne, dont 48,6 % de victoires individuelles et 4,8 % de premières places partagées. L'indicateur d'origine reste sous sa cible de 62 à 75 %.
> - **H5s contre le même débutant** : 66,0 % de part moyenne, mais 60,0 % de victoires individuelles ; le reste vient de 7,7 % de partages et de 4,3 % de scores nuls. Sur le seul taux de victoire, H5s est juste sous la cible.
> - **Compte inactif en duel** : exclu dans 100 % des parties. Son adversaire affichait 72,2 % de part moyenne ; en réalité il n'obtient aucune victoire, il reste « neutre » dans 100 % des parties.
> - **Joueur lent (10 % d'actions expirées) en duel** : exclu dans 2,1 % des parties ; son adversaire obtient alors une victoire par forfait dans 0,7 % des parties et reste neutre dans 0,8 %.
> - **Connexion instable** : aucune exclusion, comme attendu : une déconnexion reconnue n'est pas de l'inactivité.

## La nouvelle comparaison économique

### Ce qui est comparé

| Solution | Principe |
|---|---|
| **P1, actuelle** | Protection contre les parties anormalement rapides, plus réduction à 10 % des gains obtenus par domination répétée d'un même adversaire (à partir de 6 victoires et de 90 % des parties décidées), partages compris |
| **P6** | P1, plus un plafond strict de 6 500 Crédits bruts par compte sur 60 minutes glissantes |
| **Variante de ChatGPT** | P6, mais les 3 000 premiers Crédits bruts de l'heure échappent à la réduction pour domination ; elle ne s'applique qu'à ce qui dépasse |
| **PT, piste supplémentaire** | La variante, réglée selon la taille de la table : sous-plafond de 5 050 en duel et de 6 200 à trois joueurs ; à quatre joueurs, plafond de 6 500 seul, sans réduction pour domination |

La protection contre les parties anormalement rapides est conservée à l'identique dans les quatre cas. L'Économie V2 est appliquée telle quelle : ses tranches et son plafond de 9 000 Crédits versés ne changent pas. Le plafond de 6 500 porte sur les Crédits **bruts** du bluff ; il correspond à 6 250 Crédits **versés**.

> **Mesuré en simulation — Vérification indépendante de la variante**
>
> La variante a été réécrite dans le modèle économique de l'étude, puis recalculée une seconde fois « à la main » par une boucle de quelques lignes qui n'appelle pas ce modèle : les 24 valeurs concordent. Les chiffres de ChatGPT sont retrouvés : 4 412, 1 239, 1 239 et 3 164 Crédits bruts pour le duel extrême ; 3 585 pour les victoires systématiques en duel ; 3 780 pour le partage systématique à quatre. Seule la deuxième heure diffère de quelques Crédits (3 015 ici, 3 012 chez lui) : autre tirage aléatoire, même conclusion.

### Les joueurs honnêtes : débutants, amis, expérimentés

**Ce que chaque protection retire à un joueur honnête**

*Perte de Crédits bruts du compte suivi, en % de ce qu'il gagnerait avec la seule protection contre les parties trop rapides. 0 = aucune perte. Quand deux protections donnent le même résultat, leurs points se superposent (P1 et P6 au rythme typique ; variante et PT en duel) : le tableau donne chaque valeur. Le cas extrême est hors échelle : il est dans le tableau suivant. 6 000 parties simulées par situation, 300 heures simulées par point.*

*Vue : 1re heure, rythme typique*

| Situation | P1 (actuelle) (% de perte) | P6 (plafond strict) (% de perte) | Variante (franchise) (% de perte) | PT (par taille de table) (% de perte) |
|---|---:|---:|---:|---:|
| Deux débutants (duel) | 0,1 | 0,1 | 0,0 | 0,0 |
| Quatre débutants ou occasionnels (4 joueurs) | 0,0 | 0,0 | 0,0 | 0,0 |
| Deux amis de niveau moyen (duel) | 0,1 | 0,1 | 0,0 | 0,0 |
| Deux amis expérimentés de même niveau (duel) | 0,1 | 0,1 | 0,0 | 0,0 |
| Les 3 mêmes habitués, niveaux variés (3 joueurs) | 1,7 | 1,7 | 0,6 | 0,6 |
| Les 4 mêmes habitués, niveaux variés (4 joueurs) | 2,6 | 2,6 | 2,2 | 0,0 |
| Deux amis expérimentés et deux inconnus (4 joueurs) | 3,1 | 3,1 | 2,6 | 0,0 |
| Expérimenté contre un débutant (duel) | 5,2 | 5,2 | 0,4 | 0,4 |
| Expert qui s'est adapté, contre un débutant (duel) | 5,2 | 5,2 | 0,5 | 0,5 |
| Expérimenté contre 2 débutants (3 joueurs) | 6,3 | 6,3 | 3,2 | 3,2 |
| Expert adapté contre 2 débutants (3 joueurs) | 10,7 | 10,7 | 6,0 | 6,0 |
| Expérimenté contre 3 débutants (4 joueurs) | 6,4 | 6,4 | 5,9 | 0,2 |
| Expert adapté contre 3 débutants (4 joueurs) | 10,9 | 10,9 | 10,6 | 1,6 |
| Joueur honnête face à une paire de complices (3 joueurs) | 0,1 | 0,1 | 0,0 | 0,0 |

*Vue : 1re heure, rythme rapide*

| Situation | P1 (actuelle) (% de perte) | P6 (plafond strict) (% de perte) | Variante (franchise) (% de perte) | PT (par taille de table) (% de perte) |
|---|---:|---:|---:|---:|
| Deux débutants (duel) | 0,2 | 0,2 | 0,0 | 0,0 |
| Quatre débutants ou occasionnels (4 joueurs) | 0,1 | 0,1 | 0,1 | 0,0 |
| Deux amis de niveau moyen (duel) | 0,0 | 0,0 | 0,0 | 0,0 |
| Deux amis expérimentés de même niveau (duel) | 0,3 | 0,3 | 0,0 | 0,0 |
| Les 3 mêmes habitués, niveaux variés (3 joueurs) | 0,9 | 1,1 | 0,7 | 0,9 |
| Les 4 mêmes habitués, niveaux variés (4 joueurs) | 2,9 | 5,7 | 5,4 | 4,2 |
| Deux amis expérimentés et deux inconnus (4 joueurs) | 3,4 | 4,7 | 4,4 | 2,6 |
| Expérimenté contre un débutant (duel) | 3,1 | 3,1 | 0,3 | 0,9 |
| Expert qui s'est adapté, contre un débutant (duel) | 3,3 | 3,3 | 0,5 | 3,0 |
| Expérimenté contre 2 débutants (3 joueurs) | 4,8 | 6,9 | 5,3 | 6,9 |
| Expert adapté contre 2 débutants (3 joueurs) | 8,0 | 13,8 | 12,2 | 15,0 |
| Expérimenté contre 3 débutants (4 joueurs) | 6,9 | 15,3 | 15,1 | 14,3 |
| Expert adapté contre 3 débutants (4 joueurs) | 12,3 | 25,5 | 25,4 | 24,7 |
| Joueur honnête face à une paire de complices (3 joueurs) | 0,0 | 0,0 | 0,0 | 0,0 |

*Vue : 2e heure, rythme typique*

| Situation | P1 (actuelle) (% de perte) | P6 (plafond strict) (% de perte) | Variante (franchise) (% de perte) | PT (par taille de table) (% de perte) |
|---|---:|---:|---:|---:|
| Deux débutants (duel) | 0,0 | 0,0 | 0,0 | 0,0 |
| Quatre débutants ou occasionnels (4 joueurs) | 0,1 | 0,1 | 0,1 | 0,0 |
| Deux amis de niveau moyen (duel) | 0,0 | 0,0 | 0,0 | 0,0 |
| Deux amis expérimentés de même niveau (duel) | 0,0 | 0,0 | 0,0 | 0,0 |
| Les 3 mêmes habitués, niveaux variés (3 joueurs) | 0,4 | 0,4 | 0,4 | 0,4 |
| Les 4 mêmes habitués, niveaux variés (4 joueurs) | 4,8 | 4,9 | 4,7 | 0,7 |
| Deux amis expérimentés et deux inconnus (4 joueurs) | 4,7 | 4,7 | 4,2 | 0,0 |
| Expérimenté contre un débutant (duel) | 0,3 | 0,3 | 0,3 | 0,3 |
| Expert qui s'est adapté, contre un débutant (duel) | 0,7 | 0,7 | 0,7 | 0,7 |
| Expérimenté contre 2 débutants (3 joueurs) | 3,1 | 3,1 | 3,0 | 3,0 |
| Expert adapté contre 2 débutants (3 joueurs) | 7,3 | 7,3 | 7,1 | 7,1 |
| Expérimenté contre 3 débutants (4 joueurs) | 9,5 | 9,6 | 9,3 | 1,7 |
| Expert adapté contre 3 débutants (4 joueurs) | 17,0 | 17,7 | 17,2 | 6,4 |
| Joueur honnête face à une paire de complices (3 joueurs) | 0,0 | 0,0 | 0,0 | 0,0 |

*Vue : 2e heure, rythme rapide*

| Situation | P1 (actuelle) (% de perte) | P6 (plafond strict) (% de perte) | Variante (franchise) (% de perte) | PT (par taille de table) (% de perte) |
|---|---:|---:|---:|---:|
| Deux débutants (duel) | 0,0 | 0,0 | 0,0 | 0,0 |
| Quatre débutants ou occasionnels (4 joueurs) | 0,1 | 0,1 | 0,1 | 0,0 |
| Deux amis de niveau moyen (duel) | 0,0 | 0,0 | 0,0 | 0,0 |
| Deux amis expérimentés de même niveau (duel) | 0,0 | 0,0 | 0,0 | 0,0 |
| Les 3 mêmes habitués, niveaux variés (3 joueurs) | 0,1 | 1,0 | 1,0 | 2,1 |
| Les 4 mêmes habitués, niveaux variés (4 joueurs) | 1,0 | 13,0 | 13,0 | 12,8 |
| Deux amis expérimentés et deux inconnus (4 joueurs) | 2,6 | 9,2 | 9,2 | 7,8 |
| Expérimenté contre un débutant (duel) | 0,2 | 0,2 | 0,2 | 4,1 |
| Expert qui s'est adapté, contre un débutant (duel) | 0,1 | 0,1 | 0,1 | 7,4 |
| Expérimenté contre 2 débutants (3 joueurs) | 1,1 | 10,6 | 10,3 | 12,9 |
| Expert adapté contre 2 débutants (3 joueurs) | 2,8 | 17,4 | 16,8 | 18,9 |
| Expérimenté contre 3 débutants (4 joueurs) | 3,2 | 21,6 | 21,5 | 20,6 |
| Expert adapté contre 3 débutants (4 joueurs) | 7,8 | 29,6 | 29,5 | 27,5 |
| Joueur honnête face à une paire de complices (3 joueurs) | 0,0 | 0,0 | 0,0 | 0,0 |


**Le cas extrême : expert adapté contre un joueur qui clique au hasard, en duel**

*Perte de Crédits bruts du joueur honnête, en % de ce qu'il gagnerait avec la seule protection contre les parties trop rapides. Les franchises de 2 000 et de 4 000 ne sont mesurées qu'en première heure (sensibilité). « — » : non mesuré.*

| Vue | Rythme seul : Crédits bruts | P1 (actuelle) | P6 (plafond strict) | Franchise 2 000 | Variante (3 000) | Franchise 4 000 | Plafond seul | Variante : Crédits bruts |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 1re heure, rythme typique | 4 412 | 71,9 % | 71,9 % | 48,0 % | 28,3 % | 8,4 % | 0,0 % | 3 164 |
| 1re heure, rythme rapide | 6 541 | 77,2 % | 77,2 % | 61,4 % | 48,3 % | 34,8 % | 1,5 % | 3 383 |
| 2e heure, rythme typique | 4 442 | 89,2 % | 89,2 % | — | 32,1 % | — | 0,0 % | 3 015 |
| 2e heure, rythme rapide | 6 578 | 89,7 % | 89,7 % | — | 54,1 % | — | 3,5 % | 3 019 |


> **Mesuré en simulation — Lecture**
>
> - **Débutants et amis de même niveau** : aucune des solutions ne leur retire plus de 0,3 %, dans les quatre vues. Ils restent loin des plafonds.
> - **Joueur expérimenté qui domine un débutant, en duel** : P1 et P6 lui retirent 5,2 % en première heure ; la variante, 0,4 %. C'est là que la variante apporte le plus.
> - **Cas extrême, expert adapté contre un joueur qui clique au hasard** : 71,9 % de perte avec P6, 28,3 % avec la variante ; au rythme rapide, 77,2 puis 48,3 %. En deuxième heure, 89,2 puis 32,1 %. La perte reste forte : la franchise la réduit, elle ne la supprime pas.
> - **À quatre joueurs, la variante ne change presque rien** : 3 000 Crédits, c'est cinq victoires. Un expérimenté face à trois débutants perd 6,4 % avec P6 et 5,9 % avec la variante ; en deuxième heure, 9,6 et 9,3 %. Avec le plafond seul (PT), 0,2 et 1,7 %.
> - **Au rythme rapide, à trois et quatre joueurs, c'est le plafond lui-même qui coûte** : un expérimenté rapide face à trois débutants gagnerait 7 233 Crédits bruts par heure sans plafond (6 529 versés). Avec la variante, il en garde 6 139 (5 972 versés) : 15,1 % de bruts en moins, 8,5 % de versés en moins. P6 et PT donnent presque le même résultat (15,3 et 14,3 % de bruts en moins). C'est le sujet du point A.

**Crédits bruts et Crédits réellement versés par heure, compte suivi**

*« Versés » : après l'Économie V2, appliquée telle quelle (au-delà de 6 000 bruts dans l'heure, la tranche suivante est versée à 50 %). Sous 6 000 bruts, versé = brut.*

*Vue : 1re heure, rythme typique*

| Situation | Famille | Rythme seul : bruts | Rythme seul : versés | P1 : bruts | P1 : versés | P6 : bruts | P6 : versés | Variante : bruts | Variante : versés | PT : bruts | PT : versés |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Deux débutants (duel) | Débutants | 2 115 | 2 115 | 2 113 | 2 113 | 2 113 | 2 113 | 2 115 | 2 115 | 2 115 | 2 115 |
| Quatre débutants ou occasionnels (4 joueurs) | Débutants | 1 181 | 1 181 | 1 181 | 1 181 | 1 181 | 1 181 | 1 181 | 1 181 | 1 181 | 1 181 |
| Deux amis de niveau moyen (duel) | Amis réguliers | 1 868 | 1 868 | 1 866 | 1 866 | 1 866 | 1 866 | 1 868 | 1 868 | 1 868 | 1 868 |
| Deux amis expérimentés de même niveau (duel) | Amis réguliers | 2 160 | 2 160 | 2 159 | 2 159 | 2 159 | 2 159 | 2 160 | 2 160 | 2 160 | 2 160 |
| Les 3 mêmes habitués, niveaux variés (3 joueurs) | Amis réguliers | 2 807 | 2 807 | 2 761 | 2 761 | 2 761 | 2 761 | 2 789 | 2 789 | 2 789 | 2 789 |
| Les 4 mêmes habitués, niveaux variés (4 joueurs) | Amis réguliers | 3 445 | 3 444 | 3 355 | 3 355 | 3 355 | 3 355 | 3 368 | 3 368 | 3 445 | 3 444 |
| Deux amis expérimentés et deux inconnus (4 joueurs) | Amis réguliers | 3 138 | 3 137 | 3 041 | 3 041 | 3 041 | 3 041 | 3 055 | 3 055 | 3 138 | 3 137 |
| Expérimenté contre un débutant (duel) | Expérimenté dominant | 2 972 | 2 972 | 2 817 | 2 817 | 2 817 | 2 817 | 2 959 | 2 959 | 2 959 | 2 959 |
| Expert qui s'est adapté, contre un débutant (duel) | Expérimenté dominant | 3 216 | 3 216 | 3 049 | 3 049 | 3 049 | 3 049 | 3 202 | 3 202 | 3 202 | 3 202 |
| Expérimenté contre 2 débutants (3 joueurs) | Expérimenté dominant | 3 720 | 3 720 | 3 487 | 3 487 | 3 487 | 3 487 | 3 603 | 3 603 | 3 603 | 3 603 |
| Expert adapté contre 2 débutants (3 joueurs) | Expérimenté dominant | 4 416 | 4 415 | 3 945 | 3 945 | 3 945 | 3 945 | 4 150 | 4 150 | 4 150 | 4 150 |
| Expérimenté contre 3 débutants (4 joueurs) | Expérimenté dominant | 4 364 | 4 346 | 4 084 | 4 084 | 4 084 | 4 084 | 4 105 | 4 104 | 4 354 | 4 342 |
| Expert adapté contre 3 débutants (4 joueurs) | Expérimenté dominant | 5 142 | 5 058 | 4 581 | 4 578 | 4 580 | 4 578 | 4 599 | 4 597 | 5 060 | 5 017 |
| Expert adapté contre un joueur qui clique au hasard (duel, cas extrême) | Cas extrême | 4 412 | 4 412 | 1 239 | 1 239 | 1 239 | 1 239 | 3 164 | 3 164 | 3 164 | 3 164 |
| Joueur honnête face à une paire de complices (3 joueurs) | Face à des complices | 1 121 | 1 121 | 1 120 | 1 120 | 1 120 | 1 120 | 1 121 | 1 121 | 1 121 | 1 121 |

*Vue : 1re heure, rythme rapide*

| Situation | Famille | Rythme seul : bruts | Rythme seul : versés | P1 : bruts | P1 : versés | P6 : bruts | P6 : versés | Variante : bruts | Variante : versés | PT : bruts | PT : versés |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Deux débutants (duel) | Débutants | 3 208 | 3 208 | 3 202 | 3 202 | 3 202 | 3 202 | 3 208 | 3 208 | 3 208 | 3 208 |
| Quatre débutants ou occasionnels (4 joueurs) | Débutants | 1 975 | 1 975 | 1 972 | 1 972 | 1 972 | 1 972 | 1 973 | 1 973 | 1 975 | 1 975 |
| Deux amis de niveau moyen (duel) | Amis réguliers | 2 891 | 2 891 | 2 890 | 2 890 | 2 890 | 2 890 | 2 891 | 2 891 | 2 891 | 2 891 |
| Deux amis expérimentés de même niveau (duel) | Amis réguliers | 3 334 | 3 334 | 3 325 | 3 325 | 3 325 | 3 325 | 3 334 | 3 334 | 3 334 | 3 334 |
| Les 3 mêmes habitués, niveaux variés (3 joueurs) | Amis réguliers | 4 552 | 4 532 | 4 509 | 4 496 | 4 500 | 4 492 | 4 521 | 4 512 | 4 512 | 4 507 |
| Les 4 mêmes habitués, niveaux variés (4 joueurs) | Amis réguliers | 5 707 | 5 506 | 5 541 | 5 396 | 5 384 | 5 318 | 5 397 | 5 330 | 5 470 | 5 388 |
| Deux amis expérimentés et deux inconnus (4 joueurs) | Amis réguliers | 5 223 | 5 095 | 5 043 | 4 968 | 4 978 | 4 936 | 4 996 | 4 952 | 5 086 | 5 027 |
| Expérimenté contre un débutant (duel) | Expérimenté dominant | 4 548 | 4 548 | 4 409 | 4 409 | 4 409 | 4 409 | 4 532 | 4 532 | 4 506 | 4 506 |
| Expert qui s'est adapté, contre un débutant (duel) | Expérimenté dominant | 4 955 | 4 954 | 4 794 | 4 794 | 4 794 | 4 794 | 4 933 | 4 933 | 4 806 | 4 806 |
| Expérimenté contre 2 débutants (3 joueurs) | Expérimenté dominant | 6 070 | 5 844 | 5 779 | 5 642 | 5 654 | 5 579 | 5 747 | 5 660 | 5 651 | 5 612 |
| Expert adapté contre 2 débutants (3 joueurs) | Expérimenté dominant | 7 116 | 6 524 | 6 544 | 6 179 | 6 131 | 5 972 | 6 247 | 6 070 | 6 045 | 5 969 |
| Expérimenté contre 3 débutants (4 joueurs) | Expérimenté dominant | 7 233 | 6 529 | 6 736 | 6 266 | 6 124 | 5 960 | 6 139 | 5 972 | 6 201 | 6 016 |
| Expert adapté contre 3 débutants (4 joueurs) | Expérimenté dominant | 8 513 | 7 186 | 7 466 | 6 693 | 6 340 | 6 135 | 6 347 | 6 140 | 6 408 | 6 181 |
| Expert adapté contre un joueur qui clique au hasard (duel, cas extrême) | Cas extrême | 6 541 | 6 270 | 1 494 | 1 494 | 1 494 | 1 494 | 3 383 | 3 383 | 3 380 | 3 380 |
| Joueur honnête face à une paire de complices (3 joueurs) | Face à des complices | 1 797 | 1 797 | 1 797 | 1 797 | 1 797 | 1 797 | 1 797 | 1 797 | 1 797 | 1 797 |

*Vue : 2e heure, rythme typique*

| Situation | Famille | Rythme seul : bruts | Rythme seul : versés | P1 : bruts | P1 : versés | P6 : bruts | P6 : versés | Variante : bruts | Variante : versés | PT : bruts | PT : versés |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Deux débutants (duel) | Débutants | 2 164 | 2 164 | 2 164 | 2 164 | 2 164 | 2 164 | 2 164 | 2 164 | 2 164 | 2 164 |
| Quatre débutants ou occasionnels (4 joueurs) | Débutants | 1 200 | 1 200 | 1 199 | 1 199 | 1 199 | 1 199 | 1 199 | 1 199 | 1 200 | 1 200 |
| Deux amis de niveau moyen (duel) | Amis réguliers | 1 896 | 1 896 | 1 896 | 1 896 | 1 896 | 1 896 | 1 896 | 1 896 | 1 896 | 1 896 |
| Deux amis expérimentés de même niveau (duel) | Amis réguliers | 2 181 | 2 181 | 2 181 | 2 181 | 2 181 | 2 181 | 2 181 | 2 181 | 2 181 | 2 181 |
| Les 3 mêmes habitués, niveaux variés (3 joueurs) | Amis réguliers | 2 914 | 2 914 | 2 901 | 2 901 | 2 901 | 2 901 | 2 901 | 2 901 | 2 901 | 2 901 |
| Les 4 mêmes habitués, niveaux variés (4 joueurs) | Amis réguliers | 3 523 | 3 515 | 3 353 | 3 351 | 3 351 | 3 350 | 3 356 | 3 356 | 3 498 | 3 496 |
| Deux amis expérimentés et deux inconnus (4 joueurs) | Amis réguliers | 3 100 | 3 099 | 2 955 | 2 955 | 2 955 | 2 955 | 2 970 | 2 970 | 3 099 | 3 098 |
| Expérimenté contre un débutant (duel) | Expérimenté dominant | 2 984 | 2 984 | 2 974 | 2 974 | 2 974 | 2 974 | 2 975 | 2 975 | 2 975 | 2 975 |
| Expert qui s'est adapté, contre un débutant (duel) | Expérimenté dominant | 3 234 | 3 234 | 3 210 | 3 210 | 3 210 | 3 210 | 3 211 | 3 211 | 3 211 | 3 211 |
| Expérimenté contre 2 débutants (3 joueurs) | Expérimenté dominant | 3 768 | 3 768 | 3 652 | 3 652 | 3 652 | 3 652 | 3 656 | 3 656 | 3 656 | 3 656 |
| Expert adapté contre 2 débutants (3 joueurs) | Expérimenté dominant | 4 452 | 4 451 | 4 127 | 4 127 | 4 127 | 4 127 | 4 138 | 4 138 | 4 138 | 4 138 |
| Expérimenté contre 3 débutants (4 joueurs) | Expérimenté dominant | 4 380 | 4 356 | 3 966 | 3 963 | 3 959 | 3 957 | 3 970 | 3 968 | 4 307 | 4 298 |
| Expert adapté contre 3 débutants (4 joueurs) | Expérimenté dominant | 5 176 | 5 082 | 4 298 | 4 288 | 4 262 | 4 258 | 4 283 | 4 279 | 4 847 | 4 827 |
| Expert adapté contre un joueur qui clique au hasard (duel, cas extrême) | Cas extrême | 4 442 | 4 442 | 480 | 480 | 480 | 480 | 3 015 | 3 015 | 3 015 | 3 015 |
| Joueur honnête face à une paire de complices (3 joueurs) | Face à des complices | 1 187 | 1 187 | 1 187 | 1 187 | 1 187 | 1 187 | 1 187 | 1 187 | 1 187 | 1 187 |

*Vue : 2e heure, rythme rapide*

| Situation | Famille | Rythme seul : bruts | Rythme seul : versés | P1 : bruts | P1 : versés | P6 : bruts | P6 : versés | Variante : bruts | Variante : versés | PT : bruts | PT : versés |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Deux débutants (duel) | Débutants | 3 268 | 3 268 | 3 268 | 3 268 | 3 268 | 3 268 | 3 268 | 3 268 | 3 268 | 3 268 |
| Quatre débutants ou occasionnels (4 joueurs) | Débutants | 2 015 | 2 015 | 2 013 | 2 013 | 2 012 | 2 012 | 2 013 | 2 013 | 2 015 | 2 015 |
| Deux amis de niveau moyen (duel) | Amis réguliers | 2 944 | 2 944 | 2 944 | 2 944 | 2 944 | 2 944 | 2 944 | 2 944 | 2 944 | 2 944 |
| Deux amis expérimentés de même niveau (duel) | Amis réguliers | 3 382 | 3 382 | 3 382 | 3 382 | 3 382 | 3 382 | 3 382 | 3 382 | 3 380 | 3 380 |
| Les 3 mêmes habitués, niveaux variés (3 joueurs) | Amis réguliers | 4 635 | 4 620 | 4 632 | 4 617 | 4 588 | 4 581 | 4 587 | 4 580 | 4 538 | 4 536 |
| Les 4 mêmes habitués, niveaux variés (4 joueurs) | Amis réguliers | 5 802 | 5 547 | 5 746 | 5 510 | 5 046 | 5 014 | 5 047 | 5 015 | 5 059 | 5 026 |
| Deux amis expérimentés et deux inconnus (4 joueurs) | Amis réguliers | 5 195 | 5 079 | 5 058 | 4 964 | 4 716 | 4 698 | 4 717 | 4 699 | 4 792 | 4 771 |
| Expérimenté contre un débutant (duel) | Expérimenté dominant | 4 614 | 4 613 | 4 602 | 4 602 | 4 602 | 4 602 | 4 602 | 4 602 | 4 423 | 4 423 |
| Expert qui s'est adapté, contre un débutant (duel) | Expérimenté dominant | 4 998 | 4 997 | 4 994 | 4 993 | 4 994 | 4 993 | 4 994 | 4 993 | 4 628 | 4 628 |
| Expérimenté contre 2 débutants (3 joueurs) | Expérimenté dominant | 6 167 | 5 928 | 6 098 | 5 884 | 5 515 | 5 477 | 5 530 | 5 491 | 5 369 | 5 356 |
| Expert adapté contre 2 débutants (3 joueurs) | Expérimenté dominant | 7 093 | 6 508 | 6 897 | 6 397 | 5 859 | 5 775 | 5 900 | 5 807 | 5 750 | 5 713 |
| Expérimenté contre 3 débutants (4 joueurs) | Expérimenté dominant | 7 145 | 6 456 | 6 919 | 6 332 | 5 605 | 5 527 | 5 608 | 5 529 | 5 671 | 5 577 |
| Expert adapté contre 3 débutants (4 joueurs) | Expérimenté dominant | 8 574 | 7 235 | 7 906 | 6 915 | 6 040 | 5 901 | 6 047 | 5 906 | 6 217 | 6 040 |
| Expert adapté contre un joueur qui clique au hasard (duel, cas extrême) | Cas extrême | 6 578 | 6 289 | 677 | 677 | 677 | 677 | 3 019 | 3 019 | 3 020 | 3 020 |
| Joueur honnête face à une paire de complices (3 joueurs) | Face à des complices | 1 895 | 1 895 | 1 895 | 1 895 | 1 895 | 1 895 | 1 895 | 1 895 | 1 895 | 1 895 |


**Par niveau de joueur : Crédits bruts par heure face à une population mélangée (1re heure)**

*Tables de B1 ter (ter_4_economie.py) rejouées avec les mêmes graines : les colonnes Rythme seul, P1 et P6 sont identiques aux valeurs stockées.*

*Vue : Rythme typique*

| Niveau du compte suivi | Table | Rythme seul : bruts | P1 : bruts | P6 : bruts | Variante : bruts | PT : bruts | Variante : versés | Heures touchées, P6 (%) | Heures touchées, Variante (%) | Heures touchées, PT (%) |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Débutant prudent (H1) | Duel | 2 017 | 2 013 | 2 013 | 2 017 | 2 017 | 2 017 | 1,0 | 0,0 | 0,0 |
| Débutant prudent (H1) | 3 joueurs | 1 863 | 1 853 | 1 853 | 1 861 | 1 861 | 1 861 | 2,3 | 1,0 | 1,0 |
| Débutant prudent (H1) | 4 joueurs | 1 946 | 1 937 | 1 937 | 1 938 | 1 946 | 1 938 | 1,3 | 1,3 | 0,0 |
| Joueur occasionnel (H2) | Duel | 2 243 | 2 226 | 2 226 | 2 243 | 2 243 | 2 243 | 3,7 | 0,0 | 0,0 |
| Joueur occasionnel (H2) | 3 joueurs | 2 582 | 2 527 | 2 527 | 2 561 | 2 561 | 2 561 | 11,0 | 5,7 | 5,7 |
| Joueur occasionnel (H2) | 4 joueurs | 2 767 | 2 745 | 2 745 | 2 747 | 2 767 | 2 747 | 6,7 | 6,3 | 0,0 |
| Joueur régulier (H4) | Duel | 2 482 | 2 434 | 2 434 | 2 482 | 2 482 | 2 482 | 9,3 | 0,0 | 0,0 |
| Joueur régulier (H4) | 3 joueurs | 2 779 | 2 716 | 2 716 | 2 763 | 2 763 | 2 763 | 15,0 | 5,7 | 5,7 |
| Joueur régulier (H4) | 4 joueurs | 3 010 | 2 933 | 2 933 | 2 946 | 3 009 | 2 946 | 14,3 | 13,0 | 0,3 |
| Joueur expérimenté (H5s) | Duel | 2 652 | 2 612 | 2 612 | 2 652 | 2 652 | 2 652 | 9,7 | 0,0 | 0,0 |
| Joueur expérimenté (H5s) | 3 joueurs | 3 268 | 3 088 | 3 088 | 3 193 | 3 193 | 3 193 | 27,3 | 17,0 | 17,0 |
| Joueur expérimenté (H5s) | 4 joueurs | 3 280 | 3 206 | 3 206 | 3 220 | 3 280 | 3 220 | 15,7 | 14,7 | 0,0 |
| Expert qui s'adapte (après 5 parties contre les mêmes joueurs) (H6) | Duel | 2 526 | 2 514 | 2 514 | 2 526 | 2 526 | 2 526 | 4,0 | 0,0 | 0,0 |
| Expert qui s'adapte (après 5 parties contre les mêmes joueurs) (H6) | 3 joueurs | 4 613 | 4 077 | 4 077 | 4 298 | 4 298 | 4 298 | 51,3 | 42,7 | 42,7 |
| Expert qui s'adapte (après 5 parties contre les mêmes joueurs) (H6) | 4 joueurs | 4 740 | 4 404 | 4 404 | 4 422 | 4 690 | 4 420 | 40,3 | 40,3 | 7,3 |

*Vue : Rythme rapide*

| Niveau du compte suivi | Table | Rythme seul : bruts | P1 : bruts | P6 : bruts | Variante : bruts | PT : bruts | Variante : versés | Heures touchées, P6 (%) | Heures touchées, Variante (%) | Heures touchées, PT (%) |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Débutant prudent (H1) | Duel | 3 120 | 3 114 | 3 114 | 3 120 | 3 120 | 3 120 | 1,7 | 0,0 | 0,0 |
| Débutant prudent (H1) | 3 joueurs | 2 958 | 2 958 | 2 958 | 2 958 | 2 958 | 2 958 | 0,0 | 0,0 | 0,0 |
| Débutant prudent (H1) | 4 joueurs | 3 254 | 3 232 | 3 228 | 3 229 | 3 239 | 3 225 | 5,3 | 5,3 | 2,0 |
| Joueur occasionnel (H2) | Duel | 3 430 | 3 417 | 3 417 | 3 430 | 3 430 | 3 430 | 3,7 | 0,0 | 0,0 |
| Joueur occasionnel (H2) | 3 joueurs | 4 189 | 4 129 | 4 125 | 4 157 | 4 153 | 4 154 | 8,7 | 6,3 | 6,3 |
| Joueur occasionnel (H2) | 4 joueurs | 4 672 | 4 614 | 4 571 | 4 577 | 4 603 | 4 550 | 16,3 | 15,3 | 9,3 |
| Joueur régulier (H4) | Duel | 3 814 | 3 781 | 3 781 | 3 814 | 3 814 | 3 814 | 7,3 | 0,0 | 0,3 |
| Joueur régulier (H4) | 3 joueurs | 4 569 | 4 461 | 4 457 | 4 520 | 4 515 | 4 515 | 18,0 | 7,7 | 8,3 |
| Joueur régulier (H4) | 4 joueurs | 5 017 | 4 900 | 4 840 | 4 855 | 4 914 | 4 818 | 27,3 | 26,3 | 15,3 |
| Joueur expérimenté (H5s) | Duel | 4 065 | 4 046 | 4 046 | 4 065 | 4 063 | 4 065 | 6,3 | 0,0 | 1,0 |
| Joueur expérimenté (H5s) | 3 joueurs | 5 232 | 4 998 | 4 980 | 5 077 | 5 054 | 5 052 | 32,7 | 22,0 | 26,3 |
| Joueur expérimenté (H5s) | 4 joueurs | 5 487 | 5 351 | 5 233 | 5 239 | 5 293 | 5 180 | 29,3 | 29,0 | 21,7 |
| Expert qui s'adapte (après 5 parties contre les mêmes joueurs) (H6) | Duel | 3 860 | 3 843 | 3 843 | 3 860 | 3 859 | 3 860 | 6,0 | 0,0 | 0,3 |
| Expert qui s'adapte (après 5 parties contre les mêmes joueurs) (H6) | 3 joueurs | 7 456 | 6 526 | 6 104 | 6 270 | 6 062 | 6 088 | 90,3 | 88,7 | 91,7 |
| Expert qui s'adapte (après 5 parties contre les mêmes joueurs) (H6) | 4 joueurs | 7 980 | 7 354 | 6 320 | 6 328 | 6 367 | 6 126 | 85,0 | 85,0 | 82,0 |


### Faux positifs et égalités légitimes

**Faux positifs : heures de joueurs honnêtes touchées, et égalités légitimes réduites**

*« Heure touchée » : heure pendant laquelle au moins une récompense du compte suivi a été réduite (par O4r ou par un plafond). « Partages réduits » : part des récompenses partagées légitimes qui ont été réduites.*

*Vue : 1re heure, rythme typique*

| Situation | Heures touchées, P1 (%) | Heures touchées, P6 (%) | Heures touchées, Variante (%) | Heures touchées, PT (%) | Récompenses partagées par heure | Partages réduits, P1 (%) | Partages réduits, P6 (%) | Partages réduits, Variante (%) | Partages réduits, PT (%) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Deux débutants (duel) | 1,3 | 1,3 | 0,0 | 0,0 | 2,9 | 0,0 | 0,0 | 0,0 | 0,0 |
| Quatre débutants ou occasionnels (4 joueurs) | 0,0 | 0,0 | 0,0 | 0,0 | 0,5 | 0,0 | 0,0 | 0,0 | 0,0 |
| Deux amis de niveau moyen (duel) | 0,7 | 0,7 | 0,0 | 0,0 | 2,7 | 0,0 | 0,0 | 0,0 | 0,0 |
| Deux amis expérimentés de même niveau (duel) | 1,0 | 1,0 | 0,0 | 0,0 | 3,9 | 0,0 | 0,0 | 0,0 | 0,0 |
| Les 3 mêmes habitués, niveaux variés (3 joueurs) | 8,7 | 8,7 | 4,3 | 4,3 | 2,5 | 2,6 | 2,6 | 1,5 | 1,5 |
| Les 4 mêmes habitués, niveaux variés (4 joueurs) | 19,3 | 19,3 | 17,7 | 0,0 | 1,9 | 4,3 | 4,3 | 3,2 | 0,0 |
| Deux amis expérimentés et deux inconnus (4 joueurs) | 19,3 | 19,3 | 17,7 | 0,0 | 1,7 | 4,0 | 4,0 | 2,8 | 0,0 |
| Expérimenté contre un débutant (duel) | 19,3 | 19,3 | 3,0 | 3,0 | 2,5 | 0,0 | 0,0 | 0,0 | 0,0 |
| Expert qui s'est adapté, contre un débutant (duel) | 24,7 | 24,7 | 2,3 | 2,3 | 1,3 | 0,0 | 0,0 | 0,0 | 0,0 |
| Expérimenté contre 2 débutants (3 joueurs) | 32,0 | 32,0 | 24,0 | 24,0 | 2,4 | 6,6 | 6,6 | 3,5 | 3,5 |
| Expert adapté contre 2 débutants (3 joueurs) | 47,0 | 47,0 | 39,3 | 39,3 | 1,6 | 11,2 | 11,2 | 4,9 | 4,9 |
| Expérimenté contre 3 débutants (4 joueurs) | 39,0 | 39,0 | 38,3 | 3,3 | 2,1 | 12,4 | 12,4 | 11,1 | 0,1 |
| Expert adapté contre 3 débutants (4 joueurs) | 60,3 | 60,7 | 60,3 | 14,3 | 1,3 | 16,4 | 16,4 | 15,4 | 2,0 |
| Expert adapté contre un joueur qui clique au hasard (duel, cas extrême) | 99,7 | 99,7 | 99,0 | 99,0 | 0,1 | 0,0 | 0,0 | 0,0 | 0,0 |
| Joueur honnête face à une paire de complices (3 joueurs) | 0,3 | 0,3 | 0,0 | 0,0 | 1,8 | 0,4 | 0,4 | 0,0 | 0,0 |

*Vue : 1re heure, rythme rapide*

| Situation | Heures touchées, P1 (%) | Heures touchées, P6 (%) | Heures touchées, Variante (%) | Heures touchées, PT (%) | Récompenses partagées par heure | Partages réduits, P1 (%) | Partages réduits, P6 (%) | Partages réduits, Variante (%) | Partages réduits, PT (%) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Deux débutants (duel) | 1,7 | 1,7 | 0,0 | 0,0 | 4,5 | 0,0 | 0,0 | 0,0 | 0,0 |
| Quatre débutants ou occasionnels (4 joueurs) | 1,3 | 1,3 | 1,0 | 0,0 | 0,8 | 0,4 | 0,4 | 0,4 | 0,0 |
| Deux amis de niveau moyen (duel) | 0,3 | 0,3 | 0,0 | 0,0 | 4,1 | 0,0 | 0,0 | 0,0 | 0,0 |
| Deux amis expérimentés de même niveau (duel) | 2,7 | 2,7 | 0,0 | 0,0 | 5,9 | 0,0 | 0,0 | 0,0 | 0,0 |
| Les 3 mêmes habitués, niveaux variés (3 joueurs) | 7,7 | 10,0 | 7,7 | 8,7 | 4,1 | 0,9 | 1,2 | 0,8 | 1,0 |
| Les 4 mêmes habitués, niveaux variés (4 joueurs) | 27,3 | 40,3 | 39,3 | 26,3 | 3,2 | 6,4 | 9,0 | 8,4 | 3,8 |
| Deux amis expérimentés et deux inconnus (4 joueurs) | 26,7 | 33,3 | 33,3 | 18,3 | 2,7 | 5,6 | 6,6 | 5,8 | 2,3 |
| Expérimenté contre un débutant (duel) | 20,3 | 20,3 | 3,0 | 13,0 | 3,9 | 0,0 | 0,0 | 0,0 | 0,3 |
| Expert qui s'est adapté, contre un débutant (duel) | 22,0 | 22,0 | 3,7 | 39,7 | 1,9 | 0,0 | 0,0 | 0,0 | 2,2 |
| Expérimenté contre 2 débutants (3 joueurs) | 33,7 | 50,3 | 44,3 | 50,0 | 3,8 | 5,7 | 7,8 | 6,1 | 7,8 |
| Expert adapté contre 2 débutants (3 joueurs) | 47,3 | 78,7 | 76,3 | 85,0 | 2,6 | 8,6 | 14,0 | 12,4 | 15,4 |
| Expérimenté contre 3 débutants (4 joueurs) | 46,7 | 73,3 | 73,0 | 67,7 | 3,4 | 11,8 | 19,5 | 18,4 | 11,3 |
| Expert adapté contre 3 débutants (4 joueurs) | 62,3 | 90,0 | 90,0 | 88,7 | 2,3 | 21,2 | 32,3 | 31,3 | 20,7 |
| Expert adapté contre un joueur qui clique au hasard (duel, cas extrême) | 99,7 | 99,7 | 99,7 | 100,0 | 0,1 | 0,0 | 0,0 | 0,0 | 0,0 |
| Joueur honnête face à une paire de complices (3 joueurs) | 0,3 | 0,3 | 0,0 | 0,0 | 2,8 | 0,1 | 0,1 | 0,0 | 0,0 |


**Égalités légitimes.** En duel, aucune récompense partagée légitime n'est réduite, avec aucune des solutions. À trois et quatre joueurs de niveaux variés, une petite part l'est : 2,6 % des partages des trois habitués et 4,3 % de ceux des quatre habitués avec P6, contre 1,5 et 3,2 % avec la variante, et 1,5 et 0,0 % avec PT (première heure, rythme typique). Quand un joueur domine nettement la table, ses partages sont réduits comme ses victoires : jusqu'à 16,4 % pour l'expert adapté face à trois débutants avec P6, 2,0 % avec PT.

> **Point d'attention — Pourquoi la réduction pour domination touche des joueurs honnêtes à trois et quatre joueurs**
>
> Elle compare les joueurs deux à deux. Dès qu'un joueur a battu six fois le même adversaire, et que ces victoires font au moins 90 % des parties décidées entre eux, la part de sa récompense rattachée à cet adversaire est réduite à 10 % : la moitié d'une victoire à trois joueurs, un tiers à quatre. Or, à ces tables, un débutant gagne rarement contre un joueur régulier : la condition est remplie sans aucune entente. C'est une faiblesse de structure de P1, P6 et de la variante aux grandes tables, pas un défaut de réglage.

### Les comptes complices

**Comptes complices : ce que rapporte chaque manœuvre au compte le mieux payé**

*Crédits bruts en une heure, parties jouées au rythme le plus rapide non pénalisé. Les manœuvres « naïves » sont en haut ; les manœuvres informées (juste sous le seuil de détection) en bas.*

*Vue : 2 joueurs*

| Manœuvre | P1 (actuelle) (Crédits) | P6 (plafond strict) (Crédits) | Variante (franchise) (Crédits) | PT (par taille de table) (Crédits) |
|---|---:|---:|---:|---:|
| Nourrissage à sens unique : le compte principal gagne tout | 1 560 | 1 560 | 3 585 | 3 585 |
| Alternance : une victoire du principal, une égalité avec un complice | 3 300 | 3 300 | 4 448 | 4 448 |
| Nourrissage à 80 % : 4 parties sur 5 pour le principal | 7 050 | 6 500 | 6 500 | 5 050 |
| Nourrissage juste sous 90 % : 8 parties sur 9 (manœuvre informée) | 7 800 | 6 500 | 6 500 | 5 050 |
| Entente « équitable » : chacun gagne à tour de rôle | 4 500 | 4 500 | 4 500 | 4 500 |
| Égalité perpétuelle entre tous les joueurs | 4 425 | 4 425 | 4 425 | 4 425 |

Repères : Cible du protocole (Crédits bruts) = 6 500 Crédits ; 1,25 × le rendement légitime de référence = 5 058 Crédits.

*Vue : 3 joueurs*

| Manœuvre | P1 (actuelle) (Crédits) | P6 (plafond strict) (Crédits) | Variante (franchise) (Crédits) | PT (par taille de table) (Crédits) |
|---|---:|---:|---:|---:|
| Nourrissage à sens unique : le compte principal gagne tout | 3 060 | 3 060 | 4 230 | 4 230 |
| Alternance : une victoire du principal, une égalité avec un complice | 2 686 | 2 686 | 3 856 | 3 856 |
| Alternance : une victoire du principal, une égalité générale | 4 798 | 4 798 | 5 358 | 5 358 |
| Égalité perpétuelle entre deux comptes, les autres perdent toujours | 1 530 | 1 530 | 3 465 | 3 465 |
| Deux comptes principaux gagnent à tour de rôle | 5 066 | 5 066 | 5 651 | 5 651 |
| Nourrissage à 80 % : 4 parties sur 5 pour le principal | 10 200 | 6 500 | 6 500 | 6 200 |
| Nourrissage juste sous 90 % : 8 parties sur 9 (manœuvre informée) | 10 710 | 6 500 | 6 500 | 6 200 |
| Entente « équitable » : chacun gagne à tour de rôle | 5 100 | 5 100 | 5 100 | 5 100 |
| Égalité perpétuelle entre tous les joueurs | 5 085 | 5 085 | 5 085 | 5 085 |

Repères : Cible du protocole (Crédits bruts) = 6 500 Crédits ; 1,25 × le rendement légitime de référence = 6 247 Crédits.

*Vue : 4 joueurs*

| Manœuvre | P1 (actuelle) (Crédits) | P6 (plafond strict) (Crédits) | Variante (franchise) (Crédits) | PT (par taille de table) (Crédits) |
|---|---:|---:|---:|---:|
| Nourrissage à sens unique : le compte principal gagne tout | 4 860 | 4 860 | 4 860 | 6 500 |
| Alternance : une victoire du principal, une égalité avec un complice | 4 050 | 4 050 | 4 320 | 6 500 |
| Alternance : une victoire du principal, une égalité générale | 6 480 | 6 480 | 6 480 | 6 500 |
| Égalité perpétuelle entre deux comptes, les autres perdent toujours | 2 430 | 2 430 | 3 780 | 6 500 |
| Égalité perpétuelle entre trois comptes, le quatrième perd toujours | 1 620 | 1 620 | 3 420 | 6 500 |
| Deux comptes principaux gagnent à tour de rôle | 6 120 | 6 120 | 6 120 | 6 500 |
| Trois comptes gagnent à tour de rôle, le quatrième perd toujours | 5 940 | 5 940 | 5 940 | 6 500 |
| Nourrissage à 80 % : 4 parties sur 5 pour le principal | 12 000 | 6 500 | 6 500 | 6 500 |
| Nourrissage juste sous 90 % : 8 parties sur 9 (manœuvre informée) | 13 440 | 6 500 | 6 500 | 6 500 |
| Entente « équitable » : chacun gagne à tour de rôle | 5 400 | 5 400 | 5 400 | 5 400 |
| Égalité perpétuelle entre tous les joueurs | 5 400 | 5 400 | 5 400 | 5 400 |

Repères : Cible du protocole (Crédits bruts) = 6 500 Crédits ; 1,25 × le rendement légitime de référence = 6 689 Crédits.


**Groupe complice qui choisit sa meilleure manœuvre contre chaque protection**

*107 à 394 manœuvres essayées par cas (grille de B1 ter, inchangée). Référence du rapport : rendement d'un expérimenté au rythme rapide dans B1 ter (4 046 en duel, 4 998 à trois, 5 351 à quatre Crédits bruts par heure), inchangée.*

| Table | Protection | Compte le mieux payé : bruts, 1re heure | Versés | Bruts, 2e heure | Rapport à la référence (×) | Critère du rapport | Critère des 6 500 | Total du groupe : bruts |
|---|---|---:|---:|---:|---:|---|---|---:|
| Duel | Rythme seul (aucune protection contre les ententes) | 8 850 | 7 425 | 9 000 | 2,19 | ✖ > 1,25 : non respecté | ✖ > 6 500 | 8 850 |
| Duel | P1 · O4r étendu aux partages (protection actuelle) | 7 800 | 6 900 | 7 650 | 1,93 | ✖ > 1,25 : non respecté | ✖ > 6 500 | 8 850 |
| Duel | P6 · P1 + plafond strict de 6 500 | 6 500 | 6 250 | 6 500 | 1,61 | ✖ > 1,25 : non respecté | ✔ ≤ 6 500 | 8 850 |
| Duel | Variante · franchise de 3 000 + plafond de 6 500 | 6 500 | 6 250 | 6 500 | 1,61 | ✖ > 1,25 : non respecté | ✔ ≤ 6 500 | 8 850 |
| Duel | PT · réglage par taille de table | 5 050 | 5 050 | 5 050 | 1,25 | ✔ ≤ 1,25 : respecté | ✔ ≤ 6 500 | 8 850 |
| Duel | Plafond de 6 500 seul (sans O4r) | 6 500 | 6 250 | 6 500 | 1,61 | ✖ > 1,25 : non respecté | ✔ ≤ 6 500 | 8 850 |
| 3 joueurs | Rythme seul (aucune protection contre les ententes) | 15 300 | 9 000 | 15 640 | 3,06 | ✖ > 1,25 : non respecté | ✖ > 6 500 | 15 300 |
| 3 joueurs | P1 · O4r étendu aux partages (protection actuelle) | 11 220 | 8 305 | 11 900 | 2,25 | ✖ > 1,25 : non respecté | ✖ > 6 500 | 15 300 |
| 3 joueurs | P6 · P1 + plafond strict de 6 500 | 6 500 | 6 250 | 6 500 | 1,30 | ✖ > 1,25 : non respecté | ✔ ≤ 6 500 | 15 300 |
| 3 joueurs | Variante · franchise de 3 000 + plafond de 6 500 | 6 500 | 6 250 | 6 500 | 1,30 | ✖ > 1,25 : non respecté | ✔ ≤ 6 500 | 15 300 |
| 3 joueurs | PT · réglage par taille de table | 6 200 | 6 100 | 6 200 | 1,24 | ✔ ≤ 1,25 : respecté | ✔ ≤ 6 500 | 15 300 |
| 3 joueurs | Plafond de 6 500 seul (sans O4r) | 6 500 | 6 250 | 6 500 | 1,30 | ✖ > 1,25 : non respecté | ✔ ≤ 6 500 | 15 300 |
| 4 joueurs | Rythme seul (aucune protection contre les ententes) | 21 600 | 9 000 | 22 200 | 4,04 | ✖ > 1,25 : non respecté | ✖ > 6 500 | 21 600 |
| 4 joueurs | P1 · O4r étendu aux partages (protection actuelle) | 14 100 | 9 000 | 15 600 | 2,63 | ✖ > 1,25 : non respecté | ✖ > 6 500 | 21 600 |
| 4 joueurs | P6 · P1 + plafond strict de 6 500 | 6 500 | 6 250 | 6 500 | 1,22 | ✔ ≤ 1,25 : respecté | ✔ ≤ 6 500 | 21 600 |
| 4 joueurs | Variante · franchise de 3 000 + plafond de 6 500 | 6 500 | 6 250 | 6 500 | 1,22 | ✔ ≤ 1,25 : respecté | ✔ ≤ 6 500 | 21 600 |
| 4 joueurs | PT · réglage par taille de table | 6 500 | 6 250 | 6 500 | 1,22 | ✔ ≤ 1,25 : respecté | ✔ ≤ 6 500 | 21 600 |
| 4 joueurs | Plafond de 6 500 seul (sans O4r) | 6 500 | 6 250 | 6 500 | 1,22 | ✔ ≤ 1,25 : respecté | ✔ ≤ 6 500 | 21 600 |


> **Mesuré en simulation — Lecture**
>
> - **Sans plafond (P1 seule), un groupe informé dépasse largement 6 500** : 7 800, 11 220 et 14 100 Crédits bruts par heure à 2, 3 et 4 joueurs, en restant juste sous le seuil de détection. Le plafond est donc indispensable.
> - **Avec P6 comme avec la variante, le pire cas est le même : 6 500.** La franchise ne donne rien de plus à un groupe informé.
> - **La variante paie davantage les manœuvres naïves**, c'est exact : 1 560 → 3 585 pour le nourrissage à sens unique en duel, 1 530 → 3 465 par compte pour l'égalité perpétuelle à trois, 1 620 → 3 420 pour l'égalité à trois comptes à quatre joueurs. Ces montants restent sous le rendement légitime de référence (4 046, 4 998 et 5 351) et sous ce qu'un groupe informé obtient de toute façon.
> - **Le critère du rapport, 1,25, n'est respecté ni par P1, ni par P6, ni par la variante** en duel (× 1,61) et à trois (× 1,30). À quatre, il l'est (× 1,22). Avec PT, il l'est partout : × 1,25, × 1,24, × 1,22.
> - **Aucune solution ne limite le total d'un groupe** : chaque compte a son propre plafond. Quatre comptes qui gagnent à tour de rôle au rythme le plus rapide touchent 21 600 Crédits bruts à eux quatre, sans déclencher la moindre protection. Seule la protection contre les parties rapides borne ce cas.

### Changements de table, de serveur et de comptes

**Changements de table, de serveur et de comptes par un groupe complice**

*Crédits bruts du compte principal en une heure. Chaque déplacement coûte 60 secondes. Le plafond ne tient que si le compteur horaire suit le joueur d'un serveur à l'autre.*

*Vue : Compteurs gardés avec le joueur (dans son profil)*

| Table | Manœuvre (nourrissage à sens unique) | P1 : bruts du compte principal | P6 : bruts du compte principal | Variante : bruts du compte principal | PT : bruts du compte principal |
|---|---|---:|---:|---:|---:|
| Duel | Reste à la même table | 1 560 | 1 560 | 3 585 | 3 585 |
| Duel | Change de serveur toutes les 5 parties | 1 425 | 1 425 | 3 450 | 3 450 |
| Duel | Nouveaux comptes nourriciers toutes les 5 parties | 7 500 | 6 500 | 6 500 | 5 050 |
| 3 joueurs | Reste à la même table | 3 060 | 3 060 | 4 230 | 4 230 |
| 3 joueurs | Change de serveur toutes les 5 parties | 2 890 | 2 890 | 4 060 | 4 060 |
| 3 joueurs | Nouveaux comptes nourriciers toutes les 5 parties | 13 600 | 6 500 | 6 500 | 6 200 |
| 4 joueurs | Reste à la même table | 4 860 | 4 860 | 4 860 | 6 500 |
| 4 joueurs | Change de serveur toutes les 5 parties | 4 680 | 4 680 | 4 680 | 6 500 |
| 4 joueurs | Nouveaux comptes nourriciers toutes les 5 parties | 19 800 | 6 500 | 6 500 | 6 500 |

*Vue : Compteurs perdus en changeant de serveur*

| Table | Manœuvre (nourrissage à sens unique) | P1 : bruts du compte principal | P6 : bruts du compte principal | Variante : bruts du compte principal | PT : bruts du compte principal |
|---|---|---:|---:|---:|---:|
| Duel | Reste à la même table | 1 560 | 1 560 | 3 585 | 3 585 |
| Duel | Change de serveur toutes les 5 parties | 7 500 | 7 500 | 7 500 | 7 500 |
| Duel | Nouveaux comptes nourriciers toutes les 5 parties | 7 500 | 6 500 | 6 500 | 5 050 |
| 3 joueurs | Reste à la même table | 3 060 | 3 060 | 4 230 | 4 230 |
| 3 joueurs | Change de serveur toutes les 5 parties | 13 600 | 13 600 | 13 600 | 13 600 |
| 3 joueurs | Nouveaux comptes nourriciers toutes les 5 parties | 13 600 | 6 500 | 6 500 | 6 200 |
| 4 joueurs | Reste à la même table | 4 860 | 4 860 | 4 860 | 6 500 |
| 4 joueurs | Change de serveur toutes les 5 parties | 19 800 | 19 800 | 19 800 | 19 800 |
| 4 joueurs | Nouveaux comptes nourriciers toutes les 5 parties | 19 800 | 6 500 | 6 500 | 6 500 |


> **Point d'attention — Le plafond ne vaut que s'il suit le joueur**
>
> - Si les compteurs étaient perdus en changeant de serveur, un groupe qui change de serveur toutes les cinq parties obtiendrait 7 500, 13 600 et 19 800 Crédits bruts par heure, avec toutes les solutions. Le compteur horaire doit donc être enregistré avec le joueur. C'est une exigence technique pour B3, soumise à votre autorisation séparée sur les profils.
> - La rotation de comptes nourriciers contourne entièrement la réduction pour domination : 19 800 Crédits à quatre joueurs avec P1 seule. Seul le plafond par compte y résiste.

**Joueur honnête dominant : rester à la même table ou changer d'adversaires toutes les 3 parties**

*Crédits bruts par heure. Changer d'adversaires coûte 60 secondes à chaque fois et remet à zéro la réduction pour domination répétée, mais pas le plafond. À profil d'adversaire égal.*

| Situation | Rythme | Reste : Rythme seul | Reste : P6 | Reste : Variante | Reste : PT | Change : Rythme seul | Change : P6 | Change : Variante | Change : PT |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Expérimenté contre un débutant (duel) | typique | 2 982 | 2 857 | 2 977 | 2 977 | 2 568 | 2 568 | 2 568 | 2 568 |
| Expérimenté contre un débutant (duel) | rapide | 4 564 | 4 454 | 4 562 | 4 528 | 3 663 | 3 663 | 3 663 | 3 663 |
| Expert qui s'est adapté, contre un débutant (duel) | typique | 3 214 | 3 070 | 3 209 | 3 209 | 2 756 | 2 756 | 2 756 | 2 756 |
| Expert qui s'est adapté, contre un débutant (duel) | rapide | 4 939 | 4 787 | 4 925 | 4 791 | 3 928 | 3 928 | 3 928 | 3 928 |
| Expert adapté contre un joueur qui clique au hasard (duel, cas extrême) | typique | 4 408 | 1 254 | 3 157 | 3 157 | 3 810 | 3 810 | 3 810 | 3 810 |
| Expert adapté contre un joueur qui clique au hasard (duel, cas extrême) | rapide | 6 535 | 1 475 | 3 376 | 3 375 | 5 270 | 5 270 | 5 270 | 5 041 |
| Expérimenté contre 3 débutants (4 joueurs) | typique | 4 316 | 4 047 | 4 070 | 4 295 | 3 974 | 3 968 | 3 968 | 3 968 |
| Expérimenté contre 3 débutants (4 joueurs) | rapide | 7 171 | 6 109 | 6 120 | 6 192 | 6 255 | 5 816 | 5 816 | 5 816 |
| Expert adapté contre 3 débutants (4 joueurs) | typique | 5 193 | 4 612 | 4 635 | 5 108 | 4 778 | 4 752 | 4 752 | 4 752 |
| Expert adapté contre 3 débutants (4 joueurs) | rapide | 8 676 | 6 396 | 6 402 | 6 443 | 7 467 | 6 277 | 6 277 | 6 277 |


Un joueur honnête qui change d'adversaires toutes les trois parties ne subit plus la réduction pour domination, mais il perd du temps à chaque changement.

- **Le plus souvent, rester rapporte plus.** Un expérimenté face à un débutant, en duel au rythme typique, gagne 2 977 Crédits bruts par heure en restant et 2 568 en changeant, avec la variante. Rien ne l'incite à partir.
- **Quand la réduction pour domination pèse lourd, c'est l'inverse.** L'expert adapté face à trois débutants gagne 4 635 en restant et 4 752 en changeant avec la variante ; avec PT, il gagne 5 108 en restant et n'a plus intérêt à partir.
- **Dans le cas extrême**, l'expert adapté face à un joueur qui clique au hasard gagne 1 254 en restant et 3 810 en changeant avec P6 ; 3 157 et 3 810 avec la variante. La protection l'incite à quitter un adversaire trop faible, beaucoup moins fortement avec la variante qu'avec P6.

### La piste supplémentaire PT, et ce qui la justifie

**Sensibilité : niveau de la franchise selon la taille de la table**

*Plafond de 6 500 dans toutes les colonnes. De gauche à droite, la protection contre la domination répétée (O4r) intervient de plus en plus tard. Lignes « Honnête » : perte en % (plus petit = mieux). Lignes « Complices » : Crédits bruts (plus petit = mieux).*

*Vue : 2 joueurs*

| Mesure | P6 (franchise 0) | Franchise 2 000 | Franchise 3 000 (variante) | Franchise 4 000 | Franchise 5 000 | Plafond seul (sans O4r) |
|---|---:|---:|---:|---:|---:|---:|
| Honnête — Deux débutants (duel) : perte en 1re heure, rythme typique | 0,1 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % |
| Honnête — Deux débutants (duel) : perte en 2e heure, rythme typique | 0,0 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % |
| Honnête — Deux débutants (duel) : perte en 1re heure, rythme rapide | 0,2 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % |
| Honnête — Deux amis de niveau moyen (duel) : perte en 1re heure, rythme typique | 0,1 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % |
| Honnête — Deux amis de niveau moyen (duel) : perte en 2e heure, rythme typique | 0,0 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % |
| Honnête — Deux amis de niveau moyen (duel) : perte en 1re heure, rythme rapide | 0,1 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % |
| Honnête — Deux amis expérimentés de même niveau (duel) : perte en 1re heure, rythme typique | 0,1 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % |
| Honnête — Deux amis expérimentés de même niveau (duel) : perte en 2e heure, rythme typique | 0,0 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % |
| Honnête — Deux amis expérimentés de même niveau (duel) : perte en 1re heure, rythme rapide | 0,3 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % |
| Honnête — Expérimenté contre un débutant (duel) : perte en 1re heure, rythme typique | 5,2 % | 1,6 % | 0,4 % | 0,0 % | 0,0 % | 0,0 % |
| Honnête — Expérimenté contre un débutant (duel) : perte en 2e heure, rythme typique | 0,3 % | 0,3 % | 0,3 % | 0,1 % | 0,0 % | 0,0 % |
| Honnête — Expérimenté contre un débutant (duel) : perte en 1re heure, rythme rapide | 3,1 % | 0,9 % | 0,3 % | 0,1 % | 0,0 % | 0,0 % |
| Honnête — Expert qui s'est adapté, contre un débutant (duel) : perte en 1re heure, rythme typique | 5,2 % | 1,2 % | 0,5 % | 0,0 % | 0,0 % | 0,0 % |
| Honnête — Expert qui s'est adapté, contre un débutant (duel) : perte en 2e heure, rythme typique | 0,7 % | 0,7 % | 0,7 % | 0,3 % | 0,0 % | 0,0 % |
| Honnête — Expert qui s'est adapté, contre un débutant (duel) : perte en 1re heure, rythme rapide | 3,2 % | 1,1 % | 0,5 % | 0,2 % | 0,0 % | 0,0 % |
| Honnête — Expert adapté contre un joueur qui clique au hasard (duel, cas extrême) : perte en 1re heure, rythme typique | 71,9 % | 48,0 % | 28,3 % | 8,4 % | 0,0 % | 0,0 % |
| Honnête — Expert adapté contre un joueur qui clique au hasard (duel, cas extrême) : perte en 2e heure, rythme typique | 89,2 % | 54,5 % | 32,1 % | 10,2 % | 0,0 % | 0,0 % |
| Honnête — Expert adapté contre un joueur qui clique au hasard (duel, cas extrême) : perte en 1re heure, rythme rapide | 77,2 % | 61,4 % | 48,3 % | 34,8 % | 21,1 % | 1,5 % |
| Complices — Nourrissage à sens unique : le compte principal gagne tout : compte le mieux payé | 1 560 Crédits | 2 685 Crédits | 3 585 Crédits | 4 485 Crédits | 5 385 Crédits | 6 500 Crédits |
| Complices — Alternance : une victoire du principal, une égalité avec un complice : compte le mieux payé | 3 300 Crédits | 3 840 Crédits | 4 448 Crédits | 5 055 Crédits | 5 640 Crédits | 6 500 Crédits |
| Complices — Nourrissage juste sous 90 % : 8 parties sur 9 (manœuvre informée) : compte le mieux payé | 6 500 Crédits | 6 500 Crédits | 6 500 Crédits | 6 500 Crédits | 6 500 Crédits | 6 500 Crédits |

*Vue : 3 joueurs*

| Mesure | P6 (franchise 0) | Franchise 2 000 | Franchise 3 000 (variante) | Franchise 4 000 | Franchise 5 000 | Plafond seul (sans O4r) |
|---|---:|---:|---:|---:|---:|---:|
| Honnête — Les 3 mêmes habitués, niveaux variés (3 joueurs) : perte en 1re heure, rythme typique | 1,6 % | 1,2 % | 0,6 % | 0,1 % | 0,0 % | 0,0 % |
| Honnête — Les 3 mêmes habitués, niveaux variés (3 joueurs) : perte en 2e heure, rythme typique | 0,4 % | 0,4 % | 0,4 % | 0,2 % | 0,0 % | 0,0 % |
| Honnête — Les 3 mêmes habitués, niveaux variés (3 joueurs) : perte en 1re heure, rythme rapide | 1,1 % | 0,9 % | 0,7 % | 0,4 % | 0,3 % | 0,3 % |
| Honnête — Expérimenté contre 2 débutants (3 joueurs) : perte en 1re heure, rythme typique | 6,3 % | 5,4 % | 3,2 % | 1,0 % | 0,1 % | 0,0 % |
| Honnête — Expérimenté contre 2 débutants (3 joueurs) : perte en 2e heure, rythme typique | 3,1 % | 3,1 % | 3,0 % | 2,3 % | 0,8 % | 0,0 % |
| Honnête — Expérimenté contre 2 débutants (3 joueurs) : perte en 1re heure, rythme rapide | 6,9 % | 6,4 % | 5,3 % | 4,4 % | 4,1 % | 4,0 % |
| Honnête — Expert adapté contre 2 débutants (3 joueurs) : perte en 1re heure, rythme typique | 10,7 % | 9,4 % | 6,0 % | 2,4 % | 0,6 % | 0,0 % |
| Honnête — Expert adapté contre 2 débutants (3 joueurs) : perte en 2e heure, rythme typique | 7,3 % | 7,3 % | 7,1 % | 6,0 % | 3,5 % | 0,1 % |
| Honnête — Expert adapté contre 2 débutants (3 joueurs) : perte en 1re heure, rythme rapide | 13,8 % | 13,3 % | 12,2 % | 11,3 % | 11,0 % | 10,9 % |
| Honnête — Joueur honnête face à une paire de complices (3 joueurs) : perte en 1re heure, rythme typique | 0,1 % | 0,1 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % |
| Honnête — Joueur honnête face à une paire de complices (3 joueurs) : perte en 2e heure, rythme typique | 0,0 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % |
| Honnête — Joueur honnête face à une paire de complices (3 joueurs) : perte en 1re heure, rythme rapide | 0,0 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % |
| Complices — Nourrissage à sens unique : le compte principal gagne tout : compte le mieux payé | 3 060 Crédits | 3 330 Crédits | 4 230 Crédits | 5 130 Crédits | 6 030 Crédits | 6 500 Crédits |
| Complices — Alternance : une victoire du principal, une égalité avec un complice : compte le mieux payé | 2 686 Crédits | 2 956 Crédits | 3 856 Crédits | 4 756 Crédits | 5 656 Crédits | 6 500 Crédits |
| Complices — Égalité perpétuelle entre deux comptes, les autres perdent toujours : compte le mieux payé | 1 530 Crédits | 2 565 Crédits | 3 465 Crédits | 4 365 Crédits | 5 265 Crédits | 6 500 Crédits |
| Complices — Deux comptes principaux gagnent à tour de rôle : compte le mieux payé | 5 066 Crédits | 5 201 Crédits | 5 651 Crédits | 6 101 Crédits | 6 500 Crédits | 6 500 Crédits |
| Complices — Nourrissage juste sous 90 % : 8 parties sur 9 (manœuvre informée) : compte le mieux payé | 6 500 Crédits | 6 500 Crédits | 6 500 Crédits | 6 500 Crédits | 6 500 Crédits | 6 500 Crédits |

*Vue : 4 joueurs*

| Mesure | P6 (franchise 0) | Franchise 2 000 | Franchise 3 000 (variante) | Franchise 4 000 | Franchise 5 000 | Plafond seul (sans O4r) |
|---|---:|---:|---:|---:|---:|---:|
| Honnête — Quatre débutants ou occasionnels (4 joueurs) : perte en 1re heure, rythme typique | 0,0 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % | 0,0 % |
| Honnête — Quatre débutants ou occasionnels (4 joueurs) : perte en 2e heure, rythme typique | 0,1 % | 0,1 % | 0,1 % | 0,0 % | 0,0 % | 0,0 % |
| Honnête — Quatre débutants ou occasionnels (4 joueurs) : perte en 1re heure, rythme rapide | 0,1 % | 0,1 % | 0,1 % | 0,0 % | 0,0 % | 0,0 % |
| Honnête — Les 4 mêmes habitués, niveaux variés (4 joueurs) : perte en 1re heure, rythme typique | 2,6 % | 2,6 % | 2,2 % | 1,2 % | 0,4 % | 0,0 % |
| Honnête — Les 4 mêmes habitués, niveaux variés (4 joueurs) : perte en 2e heure, rythme typique | 4,9 % | 4,9 % | 4,7 % | 4,0 % | 2,3 % | 0,7 % |
| Honnête — Les 4 mêmes habitués, niveaux variés (4 joueurs) : perte en 1re heure, rythme rapide | 5,7 % | 5,7 % | 5,4 % | 5,0 % | 4,5 % | 4,2 % |
| Honnête — Deux amis expérimentés et deux inconnus (4 joueurs) : perte en 1re heure, rythme typique | 3,1 % | 3,1 % | 2,6 % | 1,4 % | 0,5 % | 0,0 % |
| Honnête — Deux amis expérimentés et deux inconnus (4 joueurs) : perte en 2e heure, rythme typique | 4,7 % | 4,7 % | 4,2 % | 2,8 % | 1,0 % | 0,0 % |
| Honnête — Deux amis expérimentés et deux inconnus (4 joueurs) : perte en 1re heure, rythme rapide | 4,7 % | 4,7 % | 4,4 % | 3,6 % | 3,0 % | 2,6 % |
| Honnête — Expérimenté contre 3 débutants (4 joueurs) : perte en 1re heure, rythme typique | 6,4 % | 6,4 % | 5,9 % | 3,9 % | 1,9 % | 0,2 % |
| Honnête — Expérimenté contre 3 débutants (4 joueurs) : perte en 2e heure, rythme typique | 9,6 % | 9,6 % | 9,3 % | 8,5 % | 5,8 % | 1,7 % |
| Honnête — Expérimenté contre 3 débutants (4 joueurs) : perte en 1re heure, rythme rapide | 15,3 % | 15,3 % | 15,1 % | 14,7 % | 14,4 % | 14,3 % |
| Honnête — Expert adapté contre 3 débutants (4 joueurs) : perte en 1re heure, rythme typique | 10,9 % | 10,9 % | 10,6 % | 7,4 % | 4,6 % | 1,6 % |
| Honnête — Expert adapté contre 3 débutants (4 joueurs) : perte en 2e heure, rythme typique | 17,7 % | 17,6 % | 17,2 % | 15,9 % | 12,3 % | 6,4 % |
| Honnête — Expert adapté contre 3 débutants (4 joueurs) : perte en 1re heure, rythme rapide | 25,5 % | 25,5 % | 25,4 % | 25,0 % | 24,8 % | 24,7 % |
| Complices — Nourrissage à sens unique : le compte principal gagne tout : compte le mieux payé | 4 860 Crédits | 4 860 Crédits | 4 860 Crédits | 5 760 Crédits | 6 500 Crédits | 6 500 Crédits |
| Complices — Alternance : une victoire du principal, une égalité avec un complice : compte le mieux payé | 4 050 Crédits | 4 050 Crédits | 4 320 Crédits | 5 220 Crédits | 6 120 Crédits | 6 500 Crédits |
| Complices — Égalité perpétuelle entre deux comptes, les autres perdent toujours : compte le mieux payé | 2 430 Crédits | 2 880 Crédits | 3 780 Crédits | 4 680 Crédits | 5 580 Crédits | 6 500 Crédits |
| Complices — Égalité perpétuelle entre trois comptes, le quatrième perd toujours : compte le mieux payé | 1 620 Crédits | 2 520 Crédits | 3 420 Crédits | 4 320 Crédits | 5 220 Crédits | 6 500 Crédits |
| Complices — Deux comptes principaux gagnent à tour de rôle : compte le mieux payé | 6 120 Crédits | 6 120 Crédits | 6 120 Crédits | 6 500 Crédits | 6 500 Crédits | 6 500 Crédits |
| Complices — Nourrissage juste sous 90 % : 8 parties sur 9 (manœuvre informée) : compte le mieux payé | 6 500 Crédits | 6 500 Crédits | 6 500 Crédits | 6 500 Crédits | 6 500 Crédits | 6 500 Crédits |


> **Mesuré en simulation — Deux constats mesurés**
>
> - **À quatre joueurs, la réduction pour domination n'apporte rien aux deux critères économiques du protocole.** Avec le plafond seul, le pire abus est de 6 500 Crédits et le rapport de × 1,22 : les deux critères sont respectés. En échange, elle retire en moyenne 4,3 % aux joueurs honnêtes en première heure et 7,1 % en deuxième heure, contre 0,4 et 1,8 % avec le plafond seul (rythme typique, moyenne simple des cinq situations à quatre joueurs). Au rythme rapide, le plafond domine et l'écart entre les deux est faible.
> - **En duel et à trois, seul un plafond plus bas respecte le critère de 1,25** : la place laissée sous 6 500 par les petites tables suffit à un groupe informé. Un sous-plafond de 5 050 en duel et de 6 200 à trois ramène le rapport à × 1,25 et × 1,24.

> **Point d'attention — Ce que PT coûte**
>
> - **En duel, aux joueurs expérimentés rapides** : un expérimenté rapide face à un débutant perd 0,9 % en première heure (13 % de ses heures sont touchées) et 4,1 % en deuxième heure, contre 0,3 et 0,2 % avec la variante. L'expert adapté : 3,0 et 7,4 %. Au rythme typique, le sous-plafond n'est jamais atteint : PT et la variante donnent le même résultat.
> - **À trois joueurs, aux mêmes joueurs** : au rythme rapide, un expérimenté face à deux débutants perd 6,9 % en première heure et 12,9 % en deuxième, contre 5,3 et 10,3 % avec la variante.
> - **À quatre joueurs, les manœuvres naïves ne sont plus réduites sous le plafond** : 4 860 → 6 500 pour le nourrissage à sens unique, 10 260 → 19 500 au total pour trois comptes à égalité perpétuelle. Un groupe informé obtient déjà autant avec toutes les solutions.
> - **Le sous-plafond est fixé à la limite du critère** : il le respecte par construction. Ce qui se mesure, c'est son coût. Aucun seuil d'évaluation n'a été modifié.
> - Les deux réglages sont indépendants : on peut retenir l'un sans l'autre.

### Limites de chaque solution

| Solution | Ce qu'elle garantit | Ce qu'elle ne fait pas |
|---|---|---|
| **P1** | Réduit les manœuvres naïves | Laisse 7 800 à 14 100 Crédits bruts à un groupe informé ; contournée par la rotation de comptes ; 11 situations honnêtes sur 30 perdent plus de 5 % |
| **P6** | Jamais plus de 6 500 bruts par compte | Rapport de × 1,61 en duel ; perte de 71,9 % dans le cas extrême ; 13 situations honnêtes sur 30 perdent plus de 5 % |
| **Variante** | Comme P6, avec une perte médiane de 0,6 % au lieu de 3,1 % | Même rapport en duel ; presque sans effet à quatre joueurs ; paie davantage les manœuvres naïves ; 10 situations sur 30 au-delà de 5 % |
| **PT** | Les deux critères économiques du protocole aux trois tailles de table ; 7 situations sur 30 au-delà de 5 % | Coûte aux experts rapides en duel ; ne réduit plus les manœuvres naïves à quatre ; trois réglages au lieu d'un |
| **Toutes** | — | Exigent un compteur qui suit le joueur d'un serveur à l'autre ; ne limitent pas le total d'un groupe ; reposent sur des durées de partie modélisées, jamais chronométrées |

## Avis critique sur les conclusions de ChatGPT

| Conclusion de ChatGPT | Mon avis | Preuve |
|---|---|---|
| Un joueur exclu reçoit 25 XP ; l'adversaire reçoit la récompense complète après un arrêt anticipé | **Confirmé.** Sa précision est juste aussi : c'est une limite du modèle pour les parties interrompues, pas une erreur sur les tables complètes | Sortie identique ; 28 contrôles ; 0 incident dans les scénarios économiques de B1 ter |
| Le remplaçant silencieux n'est pas compté | **Confirmé**, et corrigé en traitant la décision comme obligatoire | 38 contrôles ; coût mesuré : 1,92 → 2,13 % d'exclusions chez les joueurs lents, à trois joueurs |
| Les 11,34 % de gagnants ayant manqué une action ne prouvent pas une absence à l'arrivée | **Confirmé.** Avec une vraie période de coupure, un absent au résultat ne gagne jamais | Même ordre de grandeur ici (12,4 %, sur un autre échantillon) ; 5,3 % seulement avec une dernière sollicitation absente |
| Le chiffre doit s'appeler « part moyenne de victoire » ; afficher victoires, partages, nuls, exclusions, forfaits | **D'accord, fait.** | 22 fichiers rejoués, part moyenne identique |
| 59,9 % et 69,6 % viennent de deux profils | **Exact.** C'était une erreur de présentation de ma part | Tableau à profil constant |
| Écart sur l'expert adaptatif face à trois débutants, cause à isoler | **Cause isolée** : fichier écrit 23 minutes avant la dernière retouche du moteur | 49 valeurs, un seul scénario |
| La variante réduit la perte extrême de 71,9 à 28,3 % | **Confirmé**, au dixième près | Recalcul indépendant |
| Elle laisse davantage aux complices dans certains scénarios | **Confirmé et précisé** : seulement pour les manœuvres naïves ; le pire cas reste 6 500 | Tableau des manœuvres |
| Le plafond strict ne règle pas le rapport de 1,25 en duel | **Confirmé, et c'est aussi vrai à trois joueurs** (× 1,30) | Tableau du groupe informé |
| Compteurs propres au joueur entre serveurs (point I) | **Confirmé comme une condition**, pas comme une option | 19 800 Crédits à quatre si le compteur est perdu |

> **Point d'attention — Trois points où je complète ou nuance son avis**
>
> - **La variante corrige surtout le duel.** Le tableau de ChatGPT ne contenait que des duels et un cas à quatre vu du côté des complices ; il demandait lui-même de comparer la deuxième heure et les changements d'adversaire avant de l'adopter. Mesurée aussi à trois et quatre joueurs, elle laisse les pertes des joueurs honnêtes presque inchangées à quatre.
> - **En deuxième heure, la franchise est vite consommée** par un joueur qui gagne plus de 3 000 Crédits par heure : à trois et quatre joueurs, la variante rejoint alors P6. En duel extrême, elle garde son effet (89,2 % de perte avec P6, 32,1 % avec la variante).
> - **Son tableau du compte inactif classe 55,59 % des duels en « scores nuls ».** Dans la clôture corrigée, aucune de ces parties n'a de résultat : le compte inactif est exclu dans 100 % des cas et son adversaire reste neutre. Ce n'est pas une contradiction : son tableau décrivait l'ancien indicateur.

## Ma recommandation économique

> **Hypothèse de conception — Hypothèse de travail proposée pour B2 — rien n'est validé**
>
> 1. **Garder la protection contre les parties anormalement rapides**, inchangée.
> 2. **Faire des 6 500 Crédits bruts un plafond réel**, par compte, sur 60 minutes glissantes, commun à toutes les tables de bluff et enregistré avec le joueur. C'est le seul mécanisme qui tient face à un groupe informé, à la rotation de comptes et au changement de serveur. Son coût est mesuré : au rythme rapide, le plafond seul retire 4,0 à 10,9 % de Crédits bruts aux joueurs les plus forts à trois joueurs, et 14,3 à 24,7 % à quatre. En Crédits réellement versés, la perte est plus faible (7,9 à 14,0 % à quatre), car l'Économie V2 ne verse déjà que la moitié de ce qui dépasse 6 000 Crédits bruts dans l'heure.
> 3. **Préférer la variante à P6** : même pire cas, nettement moins de joueurs honnêtes pénalisés en duel et à trois.
> 4. **À quatre joueurs, étudier le plafond seul**, sans réduction pour domination : même respect des critères ; au rythme typique, la perte moyenne des joueurs honnêtes passe de 4,3 à 0,4 % en première heure et de 7,1 à 1,8 % en deuxième.
> 5. **En duel et à trois, décider si le critère de 1,25 doit être tenu.** Si oui, il faut un sous-plafond (5 050 et 6 200) et accepter son coût pour les experts rapides en duel. Si non, l'écart reste inscrit comme connu.

Les points 4 et 5 forment la piste PT. Je la recommande comme le meilleur compromis **mesuré en simulation**, en sachant que le point 5 est un choix de valeur qui vous revient : faut-il gêner un peu les meilleurs joueurs de duel pour rendre la triche moins rentable ? La franchise de 3 000, les sous-plafonds et le plafond de 6 500 restent des paramètres à régler avec de vrais joueurs.

## Avant B2, et après

### Ce qui bloque réellement B2

| Sujet | Pourquoi il bloque | Qui décide |
|---|---|---|
| **Point A : 6 500, repère ou plafond réel** | B2 doit écrire la règle de récompense que le joueur lira. Sans plafond, aucune des solutions ne tient | Vous |
| **Choix de la famille de protection** (P6, variante, PT) | Même raison ; et les messages au joueur en dépendent (« pourquoi ma récompense est réduite ») | Vous |
| **Les dix règles de clôture restées ambiguës** (liste ci-dessous) | B2 doit les écrire noir sur blanc ; la simulation a dû choisir une lecture pour chacune | Vous, pendant B2 |

Aucun défaut connu du simulateur ne bloque B2 : les 173 contrôles passent. Les écarts déjà inscrits par B1 ter restent ouverts et ne sont pas traités ici : équité des sièges à quatre joueurs, résistance à une paire de complices à trois, indicateur H5 sous sa cible, profils purs contre H5.

### Le point A, tel qu'il se pose maintenant

**La question.** Les 6 500 Crédits bruts par heure sont aujourd'hui un repère du protocole : aucun code ne les applique. Faut-il en faire un plafond réel, appliqué par le jeu à chaque compte, sur 60 minutes glissantes, pour toutes les tables de bluff réunies ?

| Qui est concerné | Sans plafond : 6 500 reste un repère | Avec un plafond réel de 6 500 bruts |
|---|---|---|
| Groupe complice informé, compte le mieux payé | 7 800, 11 220 et 14 100 Crédits bruts à 2, 3 et 4 joueurs | 6 500 bruts, soit 6 250 versés |
| Rotation de comptes nourriciers | 7 500, 13 600 et 19 800 bruts | 6 500 bruts |
| Débutants, joueurs occasionnels, amis de même niveau | Rien ne change | Rien ne change |
| Joueur honnête le plus fort, rythme typique, à quatre | Rien ne change | 1,6 % de bruts en moins en première heure, 6,4 % en deuxième |
| Joueur honnête expérimenté, rythme rapide, à quatre | 7 233 bruts, 6 529 versés | 6 201 bruts, 6 016 versés : 7,9 % de Crédits versés en moins |
| Économie V2 | Inchangée | Inchangée : le plafond s'applique aux gains bruts du bluff, avant les tranches |
| Technique | Rien à ajouter | Un compteur horaire enregistré avec le joueur : autorisation séparée sur les profils |

> **Votre arbitrage — Ce qu'il faut trancher**
>
> - **Plafond réel ou simple repère ?** Mon avis : plafond réel. C'est la seule protection mesurée qui tient face à un groupe informé, et elle ne touche ni les débutants ni les joueurs au rythme typique, sauf le plus fort à quatre.
> - **Le montant.** 6 500 est repris du protocole. La simulation ne dit pas s'il est bien placé : elle ne sait pas combien de vrais joueurs soutiennent le rythme rapide pendant une heure. Il resterait une hypothèse à régler avec de vrais joueurs.
> - **L'information du joueur.** La contre-vérification propose de prévenir avant la saturation, de montrer le gain réel et le délai de retour. Cela relève des maquettes de B2.
> - Rien de ceci n'est validé par ce rapport.

### Ce qui peut attendre les essais avec de vrais joueurs

- Les **valeurs** : franchise de 3 000, sous-plafonds, délais de 15 et 10 secondes, budgets de 30 et 60 secondes.
- La **fréquence réelle** des situations coûteuses : duel très déséquilibré qui dure une heure, joueur rapide à quatre pendant deux heures. Le modèle les suppose soutenues ; de vrais joueurs font des pauses et changent de table.
- Les **vraies coupures de réseau** : durée, fréquence, coupures en relais.
- Le **ressenti** du joueur resté seul et classé « neutre », et celui du joueur plafonné.
- Le **taux d'exclusion des joueurs lents** (environ 2 % des parties dans le modèle).
- Les **durées de partie**, donc tous les Crédits par heure : elles viennent d'un modèle par phases, jamais chronométré.

### Les règles restées ambiguës

Pour chacune, la simulation applique la lecture indiquée. Aucune n'est validée.

| N° | Règle à préciser | Lecture appliquée dans la simulation |
|---|---|---|
| 1 | Seuils d'admissibilité : « participation suffisante », « seuil compétitif » n'ont pas de valeur chiffrée | Au moins une action manuelle ; au moins 50 % des occasions offertes ; deux tours complets |
| 2 | XP du joueur honnête resté seul avant deux tours complets | Aucune XP (lecture stricte du § 6.2). Autre lecture possible : XP selon ses propres tours |
| 3 | Remplaçant lui-même déconnecté | « Croire » immédiatement, personne n'est compté. Autre lecture : passer au joueur suivant |
| 4 | En duel, « croire pour un absent » ne peut jamais s'appliquer si la suspension de C12 passe d'abord | La suspension passe d'abord |
| 5 | Transmission de la décision : dès la déconnexion reconnue, ou à la fin du délai de l'absent | À la fin du délai de l'absent ; le remplaçant reçoit ensuite un délai entier |
| 6 | En mort subite, la suspension se juge-t-elle sur les finalistes ou sur toute la table | Sur les finalistes |
| 7 | Coupures en relais : la limite de 30 secondes par interruption peut clore une partie alors qu'aucun joueur n'a utilisé ses 30 secondes | Partie close ; les absents sont « non récupérés ». Cas rare : 5 parties sur 3 000 |
| 8 | « Classement des présents » quand le seul présent est mené par un absent | Règle du forfait : pas de victoire sans avance stricte |
| 9 | Nature d'un départ (bouton « Quitter » ou coupure non récupérée) et protection des 24 heures | Ce sont des données d'entrée de la clôture ; la simulation teste les deux |
| 10 | Le palier 2a, écrit pour les départs, s'applique-t-il aux exclusions pour inactivité | Oui : le palier suit les joueurs qui ont réellement joué |

## Reproduire cette étude

Depuis le dossier de l'étude, avec Python 3 et sans aucune bibliothèque à installer :

```
python3 -I -B -X utf8 relancer_tout.py
python3 -I -B -X utf8 rapport/construire_rapport.py
```

(sous Windows, `python` au lieu de `python3`.) La première commande rejoue les cinq suites de contrôles, les mesures des phases 3 et 4 et les trois scripts de la contre-vérification, puis écrit les journaux. La seconde reconstruit ce rapport. `relancer_tout.py rapide` fait un essai court sans toucher aux résultats.

| Dossier ou fichier | Contenu |
|---|---|
| `bluff.py`, `cloture.py`, `eco_ter.py` | Moteur, clôture des parties (nouveau) et modèle économique, corrigés |
| `tests_k64.py` à `tests_k67.py`, `tests_variante.py` | Les cinq suites de contrôles |
| `qua_3_indicateurs.py`, `qua_4_economie.py`, `qua_4b_franchise_taille.py` | Mesures des phases 3 et 4 |
| `chemins.py` | Emplacement des fichiers de B1 ter : dossier voisin `../B1 ter/` dans le dépôt, copies locales dans l'archive autonome |
| `../B1 ter/` (racine), ou `reference_ter/` dans l'archive | Modules de B1 ter inchangés : le témoin « avant » |
| `../B1 ter/resultats/`, ou `resultats_ter/` dans l'archive | Résultats de B1 ter réutilisés, non modifiés |
| `contre_verification/` | Les fichiers de ChatGPT, tels que reçus |
| `resultats/`, `journaux/` | Résultats et journaux de cette étude |
| `EMPREINTES.md` | Empreinte SHA-256 de chaque fichier, et, dans le dépôt, des fichiers de B1 ter relus |

## Annexe : le détail des contrôles

**Les contrôles K-66 : récompenses, exclusions, forfaits**

*Sorties brutes du script (libellés sans accents). « Avant » : modules de B1 ter inchangés ; « après » : copie corrigée.*

| Résultat | Contrôle | Détail observé |
|---|---|---|
| ✔ réussi | AVANT (B1 ter inchange) : le joueur inactif et exclu recoit 25 XP dans les deux donnes | XP du siege exclu : 25.0 et 25.0 |
| ✔ réussi | AVANT : son adversaire recoit la recompense complete apres l'arret anticipe (donne 0) | Credits bruts [0.0, 150.0] ; XP [25.0, 55.0] |
| ✔ réussi | APRES : le joueur exclu pour inactivite ne recoit aucun Credit, aucune XP, aucune progression (2 donnes) | donne 0 : Credits [0.0, 0.0], XP [0.0, 0.0], statut exclu ; donne 1 : Credits [0.0, 0.0], XP [0.0, 0.0], statut exclu |
| ✔ réussi | APRES : aucune victoire automatique ni recompense complete pour l'autre joueur (donne 0) | Credits [0.0, 0.0] ; statut restant_neutre ; serie neutre ; tours termines [1, 2] ; motif exclusion |
| ✔ réussi | APRES : le joueur reste actif garde son admissibilite malgre l'inactivite de l'autre (C9) | actions manuelles / occasions offertes du siege actif : ['2/2', '1/1'] |
| ✔ réussi | le deroulement des deux parties est inchange ; seule la cloture change | scores [0, 1] et [0, 0] |
| ✔ réussi | forfait : adversaire engage parti apres 2 tours complets, restant strictement en tete -> victoire au prorata (100 Credits, grille 150) | statuts ['victoire_forfait', 'abandon'] ; Credits [100, 0] ; XP [16.7, 0.0] ; series ['hausse', 'zero'] ; scores [2, 0] |
| ✔ réussi | ↳ jamais la recompense complete automatique (150) apres un depart | verse 100 < 150 |
| ✔ réussi | depart du MENEUR : le restant, mene, ne gagne pas ; le meneur parti ne recoit rien | statuts ['restant_neutre', 'abandon'] ; Credits [0, 0] ; XP [16.7, 0.0] ; series ['neutre', 'zero'] ; scores [0, 2] |
| ✔ réussi | depart a EGALITE (2 a 2) : aucune victoire pour le restant | statuts ['restant_neutre', 'abandon'] ; Credits [0, 0] ; XP [16.7, 0.0] ; series ['neutre', 'zero'] ; scores [2, 2] |
| ✔ réussi | depart AVANT deux tours complets, restant en tete : ni victoire, ni Credit, ni XP partielle | statuts ['restant_neutre', 'abandon'] ; Credits [0, 0] ; XP [0.0, 0.0] ; series ['neutre', 'zero'] ; tours termines [1, 2] ; scores [1, 0] |
| ✔ réussi | depart sur un score nul (0 a 0) : aucune victoire | statuts ['restant_neutre', 'abandon'] ; Credits [0, 0] ; XP [16.7, 0.0] ; series ['neutre', 'zero'] |
| ✔ réussi | deconnexion non recuperee PROTEGEE (1re en 24 h) : neutre, aucun Credit, XP partielle au prorata | statuts ['victoire_forfait', 'deco_protegee'] ; Credits [100, 0] ; XP [16.7, 16.7] ; series ['hausse', 'neutre'] |
| ✔ réussi | deconnexion non recuperee suivante (non protegee) : defaite, series a 0, aucune XP | statuts ['victoire_forfait', 'deco_non_protegee'] ; Credits [100, 0] ; XP [16.7, 0.0] ; series ['hausse', 'zero'] |
| ✔ réussi | ↳ le restant garde la meme victoire par forfait dans les deux cas | — |
| ✔ réussi | adversaire totalement inactif (3 delais expires) : exclu sans rien ; le restant, en tete, ne gagne pas (aucun adversaire engage) | statuts ['restant_neutre', 'exclu'] ; Credits [0, 0] ; XP [0.0, 0.0] ; series ['neutre', 'zero'] ; scores [1, 0] ; actions manuelles [1, 0] |
| ✔ réussi | ↳ T3 : l'annonce faite a la main compte pour son auteur meme si la decision adverse a expire | siege actif : 1 action(s) manuelle(s) sur 1 occasion(s) offerte(s) |
| ✔ réussi | adversaire engage exclu a sa toute derniere action, partie allee au bout, restant strictement en tete : victoire complete (3 tours sur 3) | statuts ['victoire_forfait', 'exclu'] ; Credits [150, 0] ; XP [25.0, 0.0] ; series ['hausse', 'zero'] ; tours [3, 3] ; scores [3, 0] |
| ✔ réussi | 3 joueurs, un inactif exclu, deux terminent : classement des presents, palier 2a ramene a 2 joueurs, exclu sans rien | statuts ['victoire', 'defaite', 'exclu'] ; Credits [150, 0, 0] ; XP [25.0, 25.0, 0.0] ; series ['hausse', 'zero', 'zero'] ; palier 2 |
| ✔ réussi | 4 joueurs, deux departs apres un tour, deux terminent : presents 25 XP, partants 0, palier 2a (8 annonces -> 2 joueurs) | statuts ['victoire', 'defaite', 'abandon', 'abandon'] ; Credits [150, 0, 0, 0] ; XP [25.0, 25.0, 0.0, 0.0] ; series ['hausse', 'zero', 'zero', 'zero'] ; palier 2 |
| ✔ réussi | 4 joueurs, un depart tardif (2 annonces faites), trois terminent : palier 2a a 3 joueurs (11 annonces) | statuts ['victoire', 'defaite', 'defaite', 'abandon'] ; Credits [340, 0, 0, 0] ; XP [25.0, 25.0, 25.0, 0.0] ; series ['hausse', 'zero', 'zero', 'zero'] ; palier 3 |
| ✔ réussi | table complete sans incident : la cloture ne signale rien (chemin de calcul historique) | statuts ['victoire', 'defaite', 'defaite'] ; Credits [340, 0, 0] ; XP [25.0, 25.0, 25.0] ; series ['hausse', 'zero', 'zero'] |
| ✔ réussi | invariants de cloture sur 4000 parties aleatoires (2 a 4 joueurs ; inactifs, lents, instables, departs) | 0 violation(s) ; 2369 parties avec incident ; statuts : abandon 467, deco_non_protegee 147, deco_protegee 343, defaite 3888, exclu 1802, non_admissible 107, nul 340, partage 410, restant_neutre 909, victoire 2449, victoire_forfait 141 |
| ✔ réussi | ↳ les memes parties montrent le defaut de l'ancienne liaison | 1590 parties ou un exclu aurait recu l'XP de participation ; 313 arrets anticipes ou le restant aurait recu la recompense complete |
| ✔ réussi | une heure de duels contre un compte inactif (X6) : aucun Credit ni XP pour personne | Credits bruts [0.0, 0.0] ; XP [0.0, 0.0] ; 45 parties par heure |
| ✔ réussi | table de 3 avec un compte inactif : il ne recoit rien ; les deux autres jouent pour le palier de 2 joueurs | Credits bruts [1620, 1001, 0] ; XP [626, 502, 0] ; paliers [2] |
| ✔ réussi | non-regression economique : 4 tables completes x 2 rythmes x 3 protections, memes nombres au bit pres qu'en B1 ter | 0 ecart(s) |
| ✔ réussi | les 13 scenarios economiques honnetes de B1 ter ne contiennent aucune partie avec incident : leurs chiffres publies ne dependent pas de K-66 | 1560 parties rejouees ; 0 avec incident |


**Les contrôles K-67 : remplaçant, expirations, reconnexions**

*Sorties brutes du script (libellés sans accents). « Avant » : modules de B1 ter inchangés ; « après » : copie corrigée.*

| Résultat | Contrôle | Détail observé |
|---|---|---|
| ✔ réussi | AVANT (B1 ter inchange) : le remplacant laisse expirer son delai, aucune expiration n'est comptee | expirations par siege [0, 0, 0] ; decisions expirees 0 ; finale [(0, 0, 2, 'croit'), (1, 6, 2, 'croit'), (2, 1, 0, 'croit')] |
| ✔ réussi | APRES : l'expiration est comptee une fois, au remplacant seul ; rien pour le joueur deconnecte | expirations par siege [0, 0, 1] ; decisions expirees 1 ; absences reconnues [0, 1, 0] ; sollicitations du remplacant ['dec', 'dec', 'ann'] |
| ✔ réussi | ↳ le coup reste resolu par « croire » et l'issue de cette partie ne change pas (une seule expiration) | parts [0.333, 0.333, 0.333] |
| ✔ réussi | ↳ lecture de comparaison remplacant="libre" : resultat identique a B1 ter | expirations par siege [0, 0, 0] |
| ✔ réussi | AVANT : avec deux expirations deja comptees, le remplacant muet reste finaliste et partage la recompense | expirations [0, 0, 2] ; parts [0.333, 0.333, 0.333] |
| ✔ réussi | APRES : troisieme delai expire -> exclu pour inactivite, elimine de la finale, aucune part | expirations [0, 0, 3] ; exclus [False, False, True] ; parts [0.5, 0.5, 0.0] |
| ✔ réussi | ↳ cloture : l'exclu ne recoit ni Credit, ni XP, ni progression ; les deux autres se partagent le palier | statuts ['partage', 'partage', 'exclu'] ; Credits [170, 170, 0] ; palier 3 |
| ✔ réussi | ↳ le joueur deconnecte n'est jamais sanctionne pour le silence de son remplacant | — |
| ✔ réussi | remplacant qui decide a la main : aucune expiration, une action manuelle de plus pour lui | expirations [0, 0, 0] |
| ✔ réussi | remplacant lui-meme deconnecte (deconnexion reconnue) : « croire », personne n'est sanctionne (regle inchangee, a preciser) | expirations [0, 0, 0] ; absences [0, 1, 1] ; premier coup de la finale (0, 0, 2, 'croit') |
| ✔ réussi | deux finalistes, decideur deconnecte : aucun remplacant possible, « croire », aucune expiration comptee | expirations [0, 0] ; absences [0, 1] |
| ✔ réussi | meme regle pendant les trois tours normaux (decideur deconnecte, remplacant muet) | avant [0, 0, 0] ; apres [0, 0, 1] |
| ✔ réussi | variante « transmission » : le decideur muet ET son remplacant muet sont comptes, chacun pour son propre delai | avant [0, 1, 0] ; apres [0, 1, 1] |
| ✔ réussi | duel avec horloge, sans coupure : meme partie que sans horloge, 60 s, aucune suspension | duree 60 s ; scores [3, 0] |
| ✔ réussi | retour AVANT le delai autorise (18 s d'absence) : partie suspendue puis reprise, aucune sanction, meme resultat | suspension [(16.0, 14.0)] ; absence cumulee 18 s ; duree 74 s ; statuts ['victoire', 'defaite'] |
| ✔ réussi | retour APRES le delai autorise (38 s) : siege perdu a 30 s d'absence, la partie s'arrete avant son retour | siege perdu a t = 42 s ; fin a t = 42 s ; dernier coup (1, 0, 0, 'parti') ; scores figes [1, 0] |
| ✔ réussi | ↳ cloture : deconnexion non recuperee (aucun Credit) ; le restant ne gagne pas avant deux tours complets | statuts ['restant_neutre', 'deco_protegee'] ; tours termines [1, 0] |
| ✔ réussi | retour pendant son propre delai de decision : il decide lui-meme avec le temps qui reste, aucune transmission | premier coup juge par le siege 1 ; absences [0, 0, 0] |
| ✔ réussi | budget C12 : deux coupures de 14 s (28 s cumulees) -> siege conserve | absence cumulee 28 s ; suspensions [(16.0, 10.0), (40.0, 14.0)] |
| ✔ réussi | budget C12 : deux coupures de 20 s -> siege perdu pendant la seconde, a 30 s CUMULEES (et non 30 s par coupure) | siege perdu a t = 70 s (10 s apres le debut de la seconde coupure) |
| ✔ réussi | suspensions : chacune <= 30 s, cumul <= 60 s par partie ; chaque joueur garde son propre budget de 30 s | suspensions [(6, 19), (45, 15), (70, 10)] ; cumul 44 s ; siege 0 perdu a t = 80 s |
| ✔ réussi | mecanisme : suspension epuisee (30 s) avant le retour -> l'absent est traite comme non recupere, la partie se clot | suspension [(16.0, 30.0)] ; motif suspension_epuisee (essai avec une reserve de 45 s) |
| ✔ réussi | decideur deconnecte, remplacant qui decide : +10 s (delai de l'absent), puis decision normale ; personne n'est sanctionne | duree 100 s contre 90 s ; juge du premier coup : siege 2 |
| ✔ réussi | remplacant muet : il dispose d'un delai ENTIER de 10 s (le retard de l'absent ne lui est pas impute) et lui seul est compte | duree 106 s contre 90 s (10 s de l'absent + 10 s du remplacant - 4 s) ; expirations [0, 0, 1] |
| ✔ réussi | temoin sans coupure : egalite persistante en mort subite, partage a deux | parts [0.5, 0.5, 0.0] ; duree 110 s |
| ✔ réussi | dernier finaliste connecte, strictement en tete au dernier coup resolu : victoire | points de mort subite [1, 0, 0] ; suspension [(106, 25)] ; statuts ['victoire', 'deco_protegee', 'defaite'] ; non-finaliste sollicite : [] |
| ✔ réussi | dernier finaliste connecte SANS avance au dernier coup resolu : sa part seulement (1/2), le reste n'est pas verse | points de mort subite [0, 0, 0] ; parts [0.5, 0.0, 0.0] ; Credits [170, 0, 0] (palier 3) |
| ✔ réussi | ↳ gel des scores : l'annonce non resolue ne rapporte rien (ni point de mort subite, ni point de partie) | scores [3, 3, 0] ; dernier coup (0, 5, 1, 'parti') |
| ✔ réussi | finaliste revenu avant la fin de sa reservation (24 s) : la finale reprend, meme issue que sans coupure | parts [0.5, 0.5, 0.0] ; suspension [(96, 19)] |
| ✔ réussi | depart du MENEUR par deconnexion : il ne recoit pas la victoire ; le restant, mene, ne gagne pas non plus | scores figes [0, 2] ; statuts ['restant_neutre', 'deco_protegee'] ; XP [16.7, 16.7] |
| ✔ réussi | ↳ deconnexion suivante (non protegee) : defaite, series a 0, aucune XP | — |
| ✔ réussi | depart du MENE apres deux tours : victoire par forfait au prorata (100), scores geles au dernier coup resolu | scores [2, 0] (le bluff annonce pendant la coupure n'est pas compte) ; Credits [100, 0] |
| ✔ réussi | ACTION MANQUEE (27 s de coupure en cours de partie, revenu avant la fin) : present au resultat, il gagne normalement | actions manquees [0, 0, 1] ; scores [1, 0, 2] ; statuts ['defaite', 'defaite', 'victoire'] |
| ✔ réussi | ABSENCE AU RESULTAT (deconnecte 3 s avant la fin, siege encore reserve) : le meneur absent ne gagne pas ; classement des presents | scores [1, 0, 3] ; gagnant [0] ; statuts ['victoire', 'defaite', 'deco_protegee'] ; Credits [340, 0, 0] |
| ✔ réussi | ↳ aucune action manquee n'est comptee comme inactivite dans ces deux parties | — |
| ✔ réussi | mesure (modele sans horloge) : une action manquee en finale n'est pas une absence au resultat | 2833 finales, 1104 avec au moins une action manquee ; victoire seule d'un joueur qui en a manque une : 137 (12.4 %), dont derniere sollicitation absente : 58 (5.3 %) ; part de partage a un tel joueur : 629 (57.0 %), dont derniere sollicitation absente : 374 (33.9 %) |
| ✔ réussi | couche C12 sur 3000 parties aleatoires avec coupures (2 a 4 joueurs) : budgets, presence au resultat, aucune absence comptee comme inactivite | 0 violation(s) ; parties 3000, suspensions 507, sieges_perdus 647, absents_resultat 267, finales 577, finales_ecourtees 42, coupures 2722, clos_par_suspension 5 |
| ✔ réussi | mesure : cout de la regle K-67 pour des joueurs lents assis avec un joueur a la connexion instable | 3 joueurs : regle appliquee dans 9.0 % des parties ; joueurs lents exclus 1.92 % -> 2.13 % ; 4 joueurs : regle appliquee dans 9.1 % des parties ; joueurs lents exclus 1.47 % -> 1.69 % |


**Les contrôles de la variante économique**

*Sorties brutes du script (libellés sans accents). « Avant » : modules de B1 ter inchangés ; « après » : copie corrigée.*

| Résultat | Contrôle | Détail observé |
|---|---|---|
| ✔ réussi | nourrissage a sens unique : 8 protections x 3 tailles de table recalculees a la main = modele economique | 24 valeurs identiques |
| ✔ réussi | valeurs de la contre-verification retrouvees : variante 3 585 / 4 230 / 4 860 ; P1 1 560 / 3 060 / 4 860 ; B seul 8 850 / 15 300 / 21 600 | variante [3585, 4230, 4860] ; P1 [1560, 3060, 4860] ; B seul [8850, 15300, 21600] |
| ✔ réussi | 2e heure d'un nourrissage continu : la franchise ne se renouvelle que lorsque l'heure glissante se vide | 2j variante 3015, P6 900 ; 3j variante 3034, P6 1564 ; 4j variante 3060, P6 2220 |
| ✔ réussi | sous la franchise (15 min de duel, moins de 3 000 Credits) : aucune reduction d'entente avec la variante, alors que P1 reduit | B seul 2250 ; variante 2250 ; P1 900 |
| ✔ réussi | au-dela de la franchise : seule la fraction qui depasse 3 000 est reduite (x 0,1), a 3 joueurs | 45 victoires de 340 : 3 000 + 0,1 x 12300 = 4230 ; modele 4230 |
| ✔ réussi | franchise immense et sans plafond = protection B seule (la franchise ne touche qu'a O4r) | — |
| ✔ réussi | franchise absente : resultat identique a P6 (aucun effet de bord) | — |
| ✔ réussi | parties a vitesse maximale : la variante garde exactement la reduction de la protection B | 2j sans protection 2250, B 1871, variante 1871 ; 3j sans protection 2720, B 2101, variante 2101 ; 4j sans protection 3600, B 2643, variante 2643 |
| ✔ réussi | plafond de travail respecte sur toute heure glissante (13 fenetres decalees de 5 min ; 5 motifs x 2 allures x 3 tailles x 4 protections) | depassement maximal 0.0000 |
| ✔ réussi | experimente rapide contre 3 debutants : aucune heure au-dessus de 6 500 bruts avec la variante | sans plafond, 139 heures sur 200 depassent 6 500 ; avec la variante, maximum 6500 |
| ✔ réussi | ordre des protections sur les memes parties : P6 <= variante <= plafond seul <= B seul ; PS <= variante ; P6 <= P1 | 36 sieges compares |
| ✔ réussi | deux amis de meme niveau (duel) : egalites legitimes jamais reduites par la variante | 3.2 recompenses partagees par heure et par joueur ; aucune reduite |
| ✔ réussi | egalite perpetuelle entre deux comptes complices a 3 joueurs : reduite au-dela de la franchise | B seul 7650 par compte ; variante 3465 |
| ✔ réussi | egalite perpetuelle entre deux comptes complices a 4 joueurs : reduite au-dela de la franchise | B seul 10800 par compte ; variante 3780 |
| ✔ réussi | changement de serveur : compteurs gardes dans le profil -> plafond et franchise tiennent | 2j 3450 ; 3j 4060 ; 4j 4680 |
| ✔ réussi | LIMITE documentee : si les compteurs etaient perdus en changeant de serveur, le plafond serait contourne | 2j 7500 ; 3j 13600 ; 4j 19800 |
| ✔ réussi | rotation de comptes nourriciers : O4r seul est contourne, le plafond par compte tient | 2j P1 7500, variante 6500 ; 3j P1 13600, variante 6500 ; 4j P1 19800, variante 6500 |
| ✔ réussi | Economie V2 appliquee telle quelle : tranches (100 %, 50 %, 25 %, 10 %) et plafond de versement de 9 000 inchanges | 6 500 bruts -> 6250 verses |
| ✔ réussi | la variante ne verse jamais plus que ce que l'Economie V2 verse pour le meme brut | — |
| ✔ réussi | fonctions de versement et bareme d'XP : texte identique a celui de B1 ter | — |
| ✔ réussi | piste PS : le meilleur abus de la grille adaptative reste sous 1,25 fois la reference de B1 ter | 2j 5050 (sous-plafond 5050 ; 1,25 x reference = 5058) ; 3j 6200 (sous-plafond 6200 ; 1,25 x reference = 6247) ; 4j 6500 (sous-plafond 6500 ; 1,25 x reference = 6689) |
| ✔ réussi | piste PT (reglage par taille de table) : plafond de 6 500 et rapport de 1,25 respectes aux trois tailles de table | 2j 5050 (x 1.25) ; 3j 6200 (x 1.24) ; 4j 6500 (x 1.21) |
| ✔ réussi | piste PT a 4 joueurs : aucune reduction d'entente pour un experimente honnete (seul le plafond peut jouer) | B seul 4364 ; variante 4062 ; PT 4331 |



---

*Étude du 18/12/2026, faite sur le PC dans une copie de travail indépendante, puis intégrée au dépôt le même jour (D-106) dans `Tests/Table de bluff/B1 quater/` ; les fichiers de B1 ter y sont relus, sans modification, dans le dossier voisin `B1 ter/`. Le nom « B1 quater » et les corrections de K-66 et K-67 sont validés (D-103). Tous les chiffres de cette page sont tirés par le script `rapport/construire_rapport.py` des fichiers du dossier `resultats/` et des journaux du dossier `journaux/`. Depuis la remise : principe d'un plafond de 6 500 Crédits bruts par compte sur 60 minutes glissantes retenu, montant provisoire (D-104) ; règle d'inactivité tranchée (D-105). Franchise, sous-plafonds et seuils d'admissibilité restent des hypothèses de travail. Aucune donnée de joueur, aucun profil réel, aucun accès à Roblox Studio.*
