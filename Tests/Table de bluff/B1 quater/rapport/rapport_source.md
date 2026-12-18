sur: GRAND CASINO · Table de bluff · Étude « B1 quater » · 18 décembre 2026
titre: Contre-vérification de B1 ter : corrections ciblées et nouvelle comparaison économique
chapo: Ce rapport reprend les problèmes relevés par la contre-vérification indépendante de B1 ter. Il les reproduit, les corrige dans le simulateur, sépare les indicateurs qui étaient mélangés et compare à nouveau les protections économiques, variante comprise. Tout est simulé hors du jeu, en Python, dans une copie de travail séparée, intégrée ensuite au dépôt. Rien n'a été modifié dans Roblox Studio, dans les scripts du jeu, dans l'Économie V2, ni dans les dossiers B0, B1, B1 bis et B1 ter.
pastilles: **Simulations hors du jeu** ; **Aucune décision validée** par ce rapport ; Python [[python]] ; [[ctl_ok]] contrôles automatiques réussis sur [[ctl_n]] ; [[ident_ok]] valeurs de B1 ter retrouvées à l'identique ; B0, B1, B1 bis et B1 ter intacts ; Intégrée au dépôt (D-106)
pied: Étude du 18/12/2026, faite sur le PC dans une copie de travail indépendante, puis intégrée au dépôt le même jour (D-106) dans `Tests/Table de bluff/B1 quater/` ; les fichiers de B1 ter y sont relus, sans modification, dans le dossier voisin `B1 ter/`. Le nom « B1 quater » et les corrections de K-66 et K-67 sont validés (D-103). Tous les chiffres de cette page sont tirés par le script `rapport/construire_rapport.py` des fichiers du dossier `resultats/` et des journaux du dossier `journaux/`. Depuis la remise : principe d'un plafond de 6 500 Crédits bruts par compte sur 60 minutes glissantes retenu, montant provisoire (D-104) ; règle d'inactivité tranchée (D-105). Franchise, sous-plafonds et seuils d'admissibilité restent des hypothèses de travail. Aucune donnée de joueur, aucun profil réel, aucun accès à Roblox Studio.
---corps---
## L'essentiel en une page {#essentiel}

{chapo} Cette section suffit pour décider. Les suivantes donnent les preuves, pour vous et pour une nouvelle vérification indépendante.

::tuiles::
- [[ctl_ok]] / [[ctl_n]] | Contrôles automatiques réussis | Cinq suites, rejouées sur l'état final du code
- [[cv_xp_exclu_avant]] → [[cv_xp_exclu_apres]] | XP versée à un joueur exclu pour inactivité | Défaut K-66, reproduit puis corrigé
- [[cv_cr_adv_avant]] → [[cv_cr_adv_apres]] | Crédits du joueur resté seul après un arrêt anticipé | Plus aucune victoire automatique
- [[cv_exp_avant]] → [[cv_exp_apres]] | Expiration comptée quand un remplaçant laisse passer son délai | Défaut K-67 ; au troisième délai, exclusion
- [[p_h1_typ_adaptatif_hasard_P6]] % → [[p_h1_typ_adaptatif_hasard_PV]] % | Perte du joueur honnête dans le cas extrême | P6 puis variante : chiffres de ChatGPT retrouvés
- × [[adr_2_PV]] | Abus rapporté au rendement légitime, en duel | Avec P6 comme avec la variante ; seuil du protocole : 1,25

> [!simple] Ce qu'il faut retenir
> - **Les deux problèmes signalés par ChatGPT sont réels.** Ses trois scripts, rejoués sans changement sur les modules de B1 ter, donnent ici les mêmes sorties que chez lui. Les deux défauts sont corrigés dans le simulateur et verrouillés par des contrôles automatiques.
> - **K-66, récompenses et exclusions.** Un joueur exclu pour inactivité ne reçoit plus ni Crédit, ni XP, ni progression. Son adversaire ne reçoit plus de victoire automatique : il lui faut deux tours complets, un adversaire qui a réellement joué et une avance stricte ; il touche alors une part de la récompense proportionnelle aux tours joués, jamais la récompense complète d'office.
> - **K-67, remplaçant silencieux.** Quand un joueur remplace un décideur déconnecté et laisse passer son propre délai, cette expiration est maintenant comptée, une seule fois, à lui seul. Au troisième délai expiré, il est exclu. Le retard du joueur absent ne lui est jamais attribué.
> - **Les chiffres économiques publiés par B1 ter tiennent.** [[ident_ok]] valeurs recalculées sur [[ident_n]] sont identiques au chiffre près. Les [[ident_ko]] autres appartiennent à un seul scénario, dont le fichier avait été écrit avant la dernière retouche du moteur (défaut K-69, expliqué plus bas).
> - **La variante de ChatGPT est confirmée, avec ses limites.** Elle réduit bien la perte du cas extrême de [[p_h1_typ_adaptatif_hasard_P6]] à [[p_h1_typ_adaptatif_hasard_PV]] %. Elle ne change rien au pire abus (6 500 Crédits bruts, comme P6). Elle aide surtout en duel : à quatre joueurs, elle ne change presque rien.
> - **Ni P1, ni P6, ni la variante ne respectent le critère « un abus ne rapporte pas plus de 1,25 fois le jeu légitime »** en duel (× [[adr_2_PV]]) et à trois joueurs (× [[adr_3_PV]]). Une piste supplémentaire, réglée selon la taille de la table, le respecte partout. Elle a un coût, mesuré.
> - **Rien n'est validé par ce rapport.** Au moment de sa remise, le nom « B1 quater », la franchise, les plafonds et les seuils d'admissibilité étaient des hypothèses de travail.

> [!attention] Statut depuis la remise (18/12/2026)
> Le propriétaire a depuis validé le nom « B1 quater » et les corrections de K-66 et K-67 (D-103), retenu le principe d'un plafond réel de 6 500 Crédits bruts par compte sur 60 minutes glissantes, montant provisoire, avec la variante « franchise de 3 000 » comme hypothèse privilégiée (D-104), tranché la règle d'inactivité (D-105 : exclusion à la troisième expiration cumulée par partie, remplaçant compté) et autorisé l'intégration de l'étude au dépôt (D-106). Les sous-plafonds de 5 050 et 6 200, la franchise elle-même, les seuils d'admissibilité et les lectures des dix règles ambiguës ne sont pas validés. Le reste de ce rapport décrit l'étude telle qu'elle a été remise.

::g defauts::

### Ce qui a été fait, et ce qui ne l'a pas été

| Nature | Ce que cela couvre | Fiabilité |
|---|---|---|
| **Testé automatiquement** | [[ctl_n]] contrôles : chaque cas demandé est rejoué à chaque lancement et comparé au résultat attendu | Preuve directe, sur le moteur de simulation seulement |
| **Reproduit** | Les trois scripts de la contre-vérification, sans changement, sur les modules de B1 ter inchangés | Lignes identiques à ses journaux : [[rp_controle_ok]] sur [[rp_controle_n]], [[rp_variante_ok]] sur [[rp_variante_n]] et [[rp_audit_ok]] sur [[rp_audit_n]] |
| **Mesuré en simulation** | Effets des protections économiques, décomposition des indicateurs, coût des nouvelles règles | Solide pour comparer deux règles ; dépend des profils de joueurs simulés |
| **Réutilisé** | Les résultats de B1 ter (campagne, réflexion, économie) sont relus, pas recalculés. Seuls les échantillons économiques, que B1 ter n'avait pas gardés, sont régénérés avec les mêmes graines (environ une minute) | Contrôle d'identité : [[ident_ok]] valeurs sur [[ident_n]] |
| **Hypothèse** | Seuils d'admissibilité, horloge de la couche de reconnexion, franchise, plafonds | À arbitrer ; aucune n'est validée |
| **Non vérifié** | Le comportement de vrais joueurs, le réseau réel, tout ce qui touche Roblox Studio | À établir par des essais réels, à partir de B4 |

Les campagnes complètes de B1 ter n'ont pas été relancées. Aucun fichier du dépôt n'a servi de dossier de travail : l'étude a été faite dans un dossier séparé, puis intégrée au dépôt (D-106) sans dupliquer B1 ter, dont les fichiers sont relus dans le dossier voisin.

## Les défauts confirmés et corrigés {#defauts}

### K-66 — Récompenses versées malgré une exclusion ou un arrêt anticipé

**Ce que ChatGPT a constaté.** En reliant directement le résultat d'une partie au calcul des récompenses, un joueur totalement inactif, exclu, recevait 25 XP, et son adversaire pouvait recevoir la récompense complète après un arrêt anticipé.

**Reproduction.** Sortie de son script `controle.py`, sans changement, sur les modules de B1 ter inchangés. Les deux dernières listes de chaque ligne « Donne » sont les Crédits bruts puis l'XP, par siège :

```
[[controle_avant]]
```

**Cause.** Le moteur savait qu'un joueur était exclu et que la partie s'était arrêtée tôt, mais la liaison vers le calcul économique ne transmettait que « qui a gagné ». L'exclusion, le motif d'arrêt, les tours joués et les actions faites à la main étaient perdus en route. Le modèle économique avait été écrit pour des tables complètes.

**Correction.** Le moteur conserve maintenant, pour chaque partie : les exclusions, les actions manuelles et les occasions offertes, les tours complets, le motif d'arrêt, la présence au moment du résultat. Un module séparé, `cloture.py`, en déduit le statut de chaque joueur et son admissibilité, économique et compétitive, en appliquant les règles déjà établies (C9, C12, option C du forfait, palier 2a). Le calcul des récompenses lit ce statut.

Le même script, sans changement, sur la copie corrigée :

```
[[controle_apres]]
```

> [!mesure] Ce qui est vérifié
> - Un joueur exclu pour inactivité ne reçoit **aucun Crédit, aucune XP, aucune progression**, et ses séries retombent à zéro.
> - Le joueur resté seul ne reçoit **aucune victoire automatique**. Sans adversaire qui a réellement joué, il est « neutre » : ni victoire, ni défaite, séries conservées.
> - Si l'adversaire a réellement joué puis part après deux tours complets, et si le restant est **strictement** en tête, il obtient une victoire par forfait payée au prorata des tours : 100 Crédits sur 150 après deux tours sur trois. Jamais les 150 d'office.
> - Un meneur qui part ne reçoit pas la victoire ; à égalité ou sur un score nul, personne ne gagne.
> - Le joueur resté actif garde son admissibilité : l'inactivité de l'autre ne lui est pas reprochée (C9).
> - Sur [[inv_n]] parties aléatoires de 2 à 4 joueurs avec inactifs, lents, instables et départs : [[inv_viol]] règle violée, [[inv_inc]] parties avec incident. Avec l'ancienne liaison, ces mêmes parties auraient versé de l'XP à un exclu dans [[inv_xp]] cas et la récompense complète après un arrêt anticipé dans [[inv_arret]] cas.

::g k66_heure::

> [!attention] Tables complètes et forfaits : deux simulations distinctes
> - **Tables complètes.** Les parties sans incident suivent exactement le même calcul qu'en B1 ter, au bit près. Les treize scénarios économiques de B1 ter ne contiennent aucune partie avec incident ([[hon_rejouees]] parties rejouées, [[hon_incidents]] incident) : ses chiffres publiés ne dépendent donc pas de K-66.
> - **Forfaits, exclusions, arrêts.** Ils sont vérifiés cas par cas et sur des parties aléatoires, mais ils n'entrent pas dans les gains horaires des joueurs honnêtes : la fréquence réelle des départs et des coupures n'est pas connue. Le tableau ci-dessus ne montre que cinq tables d'exemple.
> - **Un effet nouveau à connaître.** Le palier de récompense suit désormais les joueurs qui ont réellement joué (méthode 2a, écrite pour les départs, appliquée ici aux exclusions). À une table de trois avec un compte inactif, les deux autres jouent donc pour la récompense d'un duel : [[inc_table3_inactif_avant_c0]] Crédits bruts par heure avant, [[inc_table3_inactif_apres_c0]] après, pour le joueur expérimenté. Un compte dormant ne peut plus servir à faire monter le palier. Cette lecture de la règle est à confirmer (règle ambiguë n° 10).

### K-67 — L'expiration d'un remplaçant n'était pas comptée

**Ce que ChatGPT a constaté.** Pendant une finale à trois, le décideur est absent. Le joueur suivant reçoit la décision, puis laisse expirer son propre délai. Le simulateur enregistrait « croire » et aucune expiration.

**Reproduction.** C'est la troisième ligne des deux sorties ci-dessus : « expirations par siège [0, 0, 0] » avant, « [0, 0, 1] » après.

**Correction.** La décision transmise est traitée comme obligatoire, comme vous l'avez demandé. Si le remplaçant ne répond pas, son expiration est comptée une fois, à lui seul. Elle s'ajoute à ses autres expirations : à la troisième, il est exclu, éliminé de la finale, et ne reçoit rien. Le joueur déconnecté n'est jamais sanctionné pour le silence de son remplaçant, et le remplaçant dispose d'un délai entier : le temps perdu par l'absent ne lui est pas retiré.

::g k67_cout::

Dans les anciens contrôles de K-65, la règle s'applique dans [[k65_app]] parties sur [[k65_n]] ; [[k65_chg]] issues ou historiques changent, et aucune autre différence n'apparaît. Avec l'ancienne lecture (remplaçant « libre »), les [[k65_n]] parties restent identiques à la référence de B1 bis.

### Reconnexions (C12) : ce qui a été ajouté pour pouvoir tester

Le simulateur n'avait pas d'horloge : une absence était tirée action par action. Pour tester de vraies périodes de coupure, une couche d'essai a été ajoutée au moteur. Elle n'est active que si on la demande ; sans elle, les parties sont identiques.

| Élément demandé | Ce qui est vérifié | Résultat |
|---|---|---|
| Troisième délai expiré | Le remplaçant muet est exclu au troisième délai, quitte la finale, ne reçoit rien | Réussi |
| Déconnexion reconnue | Les actions manquées pendant une coupure ne comptent jamais comme inactivité | Réussi ([[res_parties]] parties aléatoires, 0 violation) |
| Retour avant le délai | Partie suspendue puis reprise, aucune sanction, même résultat | Réussi |
| Retour après le délai | Siège perdu à 30 secondes d'absence cumulée ; déconnexion « non récupérée » | Réussi |
| Budgets de C12 | 30 secondes cumulées par joueur ; suspension de 30 secondes au plus, 60 secondes par partie | Réussi |
| Dernier finaliste connecté | Victoire seulement s'il est strictement en tête au dernier coup résolu ; sinon sa seule part, le reste n'est pas versé | Réussi |
| Départ du meneur | Il ne reçoit pas la victoire ; le joueur mené ne gagne pas non plus | Réussi |
| Gel des scores | L'annonce non résolue au moment de la coupure ne rapporte rien | Réussi |
| Action manquée ou absence au résultat | Un joueur revenu à temps gagne normalement ; un meneur absent au moment du résultat ne gagne pas | Réussi |

> [!mesure] Action manquée et absence au résultat ne sont pas la même chose
> Dans le modèle sans horloge, sur [[fin_manq]] finales avec au moins une action manquée, [[fin_vs]] se terminent par la victoire d'un joueur qui en avait manqué une ([[fin_vs_pct]] %, proche des 11,34 % relevés par ChatGPT). Mais seules [[fin_vsa]] ([[fin_vsa_pct]] %) concernent un joueur dont la **dernière** sollicitation était une absence. Avec la couche de reconnexion, sur [[res_parties]] parties aléatoires ([[res_coupures]] coupures, [[res_suspensions]] suspensions, [[res_sieges_perdus]] sièges perdus), un joueur absent au moment du résultat ne reçoit jamais la victoire : [[res_absents_resultat]] cas, tous classés « déconnexion non récupérée ».

### K-68 — Des indicateurs qui mélangeaient plusieurs choses

Le chiffre appelé « part de victoire » additionne les victoires, une fraction des premières places partagées et, pour chaque score nul, une fraction égale pour chaque siège. Il faut le lire comme une **part moyenne**, pas comme un taux de victoire. Exemple parlant : un compte totalement inactif affiche [[x6_part]] % de part moyenne en duel, alors qu'il ne gagne jamais et qu'il est exclu dans [[x6_excl]] % des parties.

Deuxième point : le rapport B1 ter rapprochait 59,9 % (première partie isolée, profil H6r) et 69,6 % (parties 6 à 10, profil H6). Ce sont deux profils différents. À profil constant, en duel contre un débutant prudent :

| Profil | Part moyenne, première partie | Part moyenne, parties 6 à 10 | Victoires individuelles, première partie | Victoires individuelles, parties 6 à 10 |
|---|---:|---:|---:|---:|
| H6, apprend entre les parties | [[h6_part_1]] % | [[h6_part_610]] % | [[h6_vic_1]] % | [[h6_vic_610]] % |
| H6r, observe aussi pendant la partie | [[h6r_part_1]] % | [[h6r_part_610]] % | [[h6r_vic_1]] % | [[h6r_vic_610]] % |

Ces quatre paires sont celles de ChatGPT, au centième près. L'adaptation fonctionne bien contre ce profil programmé ; elle part simplement de plus bas que ce que laissait penser le résumé de B1 ter. Le détail est dans la section suivante.

### K-69 — Des valeurs périmées dans un fichier de résultats de B1 ter

ChatGPT obtenait 4 581 au lieu de 4 579 Crédits pour l'expert adaptatif face à trois débutants, et écrivait que la cause restait à isoler. Elle est isolée : le fichier `k64_protections.json` de B1 ter a été écrit le 17/12 à 16 h 22, et le moteur a reçu sa dernière retouche à 16 h 45. Ce fichier n'a pas été régénéré ensuite. Un seul scénario était sensible à cette retouche : c'est lui qui porte les [[ident_ko]] valeurs différentes.

Les modules de B1 ter, rejoués tels quels, donnent ici [[k69_exemple_calcule]] Crédits au lieu des [[k69_exemple_stocke]] stockés en première heure, et [[k69_exemple2_calcule]] au lieu de [[k69_exemple2_stocke]] en deuxième heure : ce sont les valeurs de ChatGPT. Sur les Crédits, l'écart ne dépasse pas [[k69_ecart]] % et ne change aucune conclusion. Le fichier historique n'est pas modifié ; les valeurs à jour sont dans cette étude.

## Les contrôles automatiques {#controles}

::g controles::

::g repro::

Toute la chaîne se relance avec une seule commande, `python -I -B relancer_tout.py`. La dernière exécution a pris [[duree_tout_s]] secondes sur le PC de l'étude, échantillons économiques déjà en cache ; compter quelques minutes de plus la première fois. Le détail de chaque contrôle est en annexe.

## Des indicateurs présentés séparément {#indicateurs}

Les seuils et les indicateurs du protocole ne changent pas. La « part moyenne » historique est conservée, pour rester comparable ; six colonnes disent maintenant ce qui s'est réellement passé. Les [[ind_fichiers]] fichiers de B1 ter concernés ont été rejoués avec les mêmes graines : la part moyenne recalculée est identique à la valeur stockée.

::g progression::

::g ind_series::

::g ind_parties::

> [!mesure] Ce que la séparation fait apparaître
> - **H5 contre un débutant prudent, en duel** : [[h5_part_1]] % de part moyenne, dont [[h5_vic_1]] % de victoires individuelles et [[h5_par_1]] % de premières places partagées. L'indicateur d'origine reste sous sa cible de 62 à 75 %.
> - **H5s contre le même débutant** : [[h5s_part_1]] % de part moyenne, mais [[h5s_vic_1]] % de victoires individuelles ; le reste vient de [[h5s_par_1]] % de partages et de [[h5s_nul_1]] % de scores nuls. Sur le seul taux de victoire, H5s est juste sous la cible.
> - **Compte inactif en duel** : exclu dans [[x6_excl]] % des parties. Son adversaire affichait [[x6_adv_part]] % de part moyenne ; en réalité il n'obtient aucune victoire, il reste « neutre » dans [[x6_adv_neutre]] % des parties.
> - **Joueur lent (10 % d'actions expirées) en duel** : exclu dans [[lent_excl]] % des parties ; son adversaire obtient alors une victoire par forfait dans [[lent_adv_forfait]] % des parties et reste neutre dans [[lent_adv_neutre]] %.
> - **Connexion instable** : aucune exclusion, comme attendu : une déconnexion reconnue n'est pas de l'inactivité.

## La nouvelle comparaison économique {#economie}

### Ce qui est comparé

| Solution | Principe |
|---|---|
| **P1, actuelle** | Protection contre les parties anormalement rapides, plus réduction à 10 % des gains obtenus par domination répétée d'un même adversaire (à partir de 6 victoires et de 90 % des parties décidées), partages compris |
| **P6** | P1, plus un plafond strict de 6 500 Crédits bruts par compte sur 60 minutes glissantes |
| **Variante de ChatGPT** | P6, mais les 3 000 premiers Crédits bruts de l'heure échappent à la réduction pour domination ; elle ne s'applique qu'à ce qui dépasse |
| **PT, piste supplémentaire** | La variante, réglée selon la taille de la table : sous-plafond de [[sous_2]] en duel et de [[sous_3]] à trois joueurs ; à quatre joueurs, plafond de 6 500 seul, sans réduction pour domination |

La protection contre les parties anormalement rapides est conservée à l'identique dans les quatre cas. L'Économie V2 est appliquée telle quelle : ses tranches et son plafond de 9 000 Crédits versés ne changent pas. Le plafond de 6 500 porte sur les Crédits **bruts** du bluff ; il correspond à 6 250 Crédits **versés**.

> [!mesure] Vérification indépendante de la variante
> La variante a été réécrite dans le modèle économique de l'étude, puis recalculée une seconde fois « à la main » par une boucle de quelques lignes qui n'appelle pas ce modèle : les 24 valeurs concordent. Les chiffres de ChatGPT sont retrouvés : [[b_h1_typ_adaptatif_hasard_B]], [[b_h1_typ_adaptatif_hasard_P1]], [[b_h1_typ_adaptatif_hasard_P6]] et [[b_h1_typ_adaptatif_hasard_PV]] Crédits bruts pour le duel extrême ; [[ab_2_sens_unique_PV]] pour les victoires systématiques en duel ; [[ab_4_partage_a_deux_PV]] pour le partage systématique à quatre. Seule la deuxième heure diffère de quelques Crédits ([[b_h2_typ_adaptatif_hasard_PV]] ici, 3 012 chez lui) : autre tirage aléatoire, même conclusion.

### Les joueurs honnêtes : débutants, amis, expérimentés

::g eco_honnetes::

::g eco_extreme::

> [!mesure] Lecture
> - **Débutants et amis de même niveau** : aucune des solutions ne leur retire plus de 0,3 %, dans les quatre vues. Ils restent loin des plafonds.
> - **Joueur expérimenté qui domine un débutant, en duel** : P1 et P6 lui retirent [[p_h1_typ_expert_debutant_P6]] % en première heure ; la variante, [[p_h1_typ_expert_debutant_PV]] %. C'est là que la variante apporte le plus.
> - **Cas extrême, expert adapté contre un joueur qui clique au hasard** : [[p_h1_typ_adaptatif_hasard_P6]] % de perte avec P6, [[p_h1_typ_adaptatif_hasard_PV]] % avec la variante ; au rythme rapide, [[p_h1_rap_adaptatif_hasard_P6]] puis [[p_h1_rap_adaptatif_hasard_PV]] %. En deuxième heure, [[p_h2_typ_adaptatif_hasard_P6]] puis [[p_h2_typ_adaptatif_hasard_PV]] %. La perte reste forte : la franchise la réduit, elle ne la supprime pas.
> - **À quatre joueurs, la variante ne change presque rien** : 3 000 Crédits, c'est cinq victoires. Un expérimenté face à trois débutants perd [[p_h1_typ_expert_3debutants_P6]] % avec P6 et [[p_h1_typ_expert_3debutants_PV]] % avec la variante ; en deuxième heure, [[p_h2_typ_expert_3debutants_P6]] et [[p_h2_typ_expert_3debutants_PV]] %. Avec le plafond seul (PT), [[p_h1_typ_expert_3debutants_PT]] et [[p_h2_typ_expert_3debutants_PT]] %.
> - **Au rythme rapide, à trois et quatre joueurs, c'est le plafond lui-même qui coûte** : un expérimenté rapide face à trois débutants gagnerait [[b_h1_rap_expert_3debutants_B]] Crédits bruts par heure sans plafond ([[v_h1_rap_expert_3debutants_B]] versés). Avec la variante, il en garde [[b_h1_rap_expert_3debutants_PV]] ([[v_h1_rap_expert_3debutants_PV]] versés) : [[p_h1_rap_expert_3debutants_PV]] % de bruts en moins, [[pv_h1_rap_expert_3debutants_PV]] % de versés en moins. P6 et PT donnent presque le même résultat ([[p_h1_rap_expert_3debutants_P6]] et [[p_h1_rap_expert_3debutants_PT]] % de bruts en moins). C'est le sujet du point A.

::g eco_table::

::g eco_niveaux::

### Faux positifs et égalités légitimes

::g eco_fp::

**Égalités légitimes.** En duel, aucune récompense partagée légitime n'est réduite, avec aucune des solutions. À trois et quatre joueurs de niveaux variés, une petite part l'est : [[pr_h1_typ_trois_habitues_P6]] % des partages des trois habitués et [[pr_h1_typ_quatre_habitues_P6]] % de ceux des quatre habitués avec P6, contre [[pr_h1_typ_trois_habitues_PV]] et [[pr_h1_typ_quatre_habitues_PV]] % avec la variante, et [[pr_h1_typ_trois_habitues_PT]] et [[pr_h1_typ_quatre_habitues_PT]] % avec PT (première heure, rythme typique). Quand un joueur domine nettement la table, ses partages sont réduits comme ses victoires : jusqu'à [[pr_h1_typ_adaptatif_3debutants_P6]] % pour l'expert adapté face à trois débutants avec P6, [[pr_h1_typ_adaptatif_3debutants_PT]] % avec PT.

> [!attention] Pourquoi la réduction pour domination touche des joueurs honnêtes à trois et quatre joueurs
> Elle compare les joueurs deux à deux. Dès qu'un joueur a battu six fois le même adversaire, et que ces victoires font au moins 90 % des parties décidées entre eux, la part de sa récompense rattachée à cet adversaire est réduite à 10 % : la moitié d'une victoire à trois joueurs, un tiers à quatre. Or, à ces tables, un débutant gagne rarement contre un joueur régulier : la condition est remplie sans aucune entente. C'est une faiblesse de structure de P1, P6 et de la variante aux grandes tables, pas un défaut de réglage.

### Les comptes complices

::g eco_abus::

::g eco_adaptatif::

> [!mesure] Lecture
> - **Sans plafond (P1 seule), un groupe informé dépasse largement 6 500** : [[ad_2_P1]], [[ad_3_P1]] et [[ad_4_P1]] Crédits bruts par heure à 2, 3 et 4 joueurs, en restant juste sous le seuil de détection. Le plafond est donc indispensable.
> - **Avec P6 comme avec la variante, le pire cas est le même : 6 500.** La franchise ne donne rien de plus à un groupe informé.
> - **La variante paie davantage les manœuvres naïves**, c'est exact : [[ab_2_sens_unique_P6]] → [[ab_2_sens_unique_PV]] pour le nourrissage à sens unique en duel, [[ab_3_partage_a_deux_P6]] → [[ab_3_partage_a_deux_PV]] par compte pour l'égalité perpétuelle à trois, [[ab_4_partage_a_trois_P6]] → [[ab_4_partage_a_trois_PV]] pour l'égalité à trois comptes à quatre joueurs. Ces montants restent sous le rendement légitime de référence ([[ref_2]], [[ref_3]] et [[ref_4]]) et sous ce qu'un groupe informé obtient de toute façon.
> - **Le critère du rapport, 1,25, n'est respecté ni par P1, ni par P6, ni par la variante** en duel (× [[adr_2_PV]]) et à trois (× [[adr_3_PV]]). À quatre, il l'est (× [[adr_4_PV]]). Avec PT, il l'est partout : × [[adr_2_PT]], × [[adr_3_PT]], × [[adr_4_PT]].
> - **Aucune solution ne limite le total d'un groupe** : chaque compte a son propre plafond. Quatre comptes qui gagnent à tour de rôle au rythme le plus rapide touchent [[abg_4_rotation_equitable_PV]] Crédits bruts à eux quatre, sans déclencher la moindre protection. Seule la protection contre les parties rapides borne ce cas.

### Changements de table, de serveur et de comptes

::g eco_dep::

> [!attention] Le plafond ne vaut que s'il suit le joueur
> - Si les compteurs étaient perdus en changeant de serveur, un groupe qui change de serveur toutes les cinq parties obtiendrait [[dep_2_serveur_PV_serveur]], [[dep_3_serveur_PV_serveur]] et [[dep_4_serveur_PV_serveur]] Crédits bruts par heure, avec toutes les solutions. Le compteur horaire doit donc être enregistré avec le joueur. C'est une exigence technique pour B3, soumise à votre autorisation séparée sur les profils.
> - La rotation de comptes nourriciers contourne entièrement la réduction pour domination : [[dep_4_comptes_P1_profil]] Crédits à quatre joueurs avec P1 seule. Seul le plafond par compte y résiste.

::g eco_change::

Un joueur honnête qui change d'adversaires toutes les trois parties ne subit plus la réduction pour domination, mais il perd du temps à chaque changement.

- **Le plus souvent, rester rapporte plus.** Un expérimenté face à un débutant, en duel au rythme typique, gagne [[chg_expert_debutant_typ_reste_PV]] Crédits bruts par heure en restant et [[chg_expert_debutant_typ_change_PV]] en changeant, avec la variante. Rien ne l'incite à partir.
- **Quand la réduction pour domination pèse lourd, c'est l'inverse.** L'expert adapté face à trois débutants gagne [[chg_adaptatif_3debutants_typ_reste_PV]] en restant et [[chg_adaptatif_3debutants_typ_change_PV]] en changeant avec la variante ; avec PT, il gagne [[chg_adaptatif_3debutants_typ_reste_PT]] en restant et n'a plus intérêt à partir.
- **Dans le cas extrême**, l'expert adapté face à un joueur qui clique au hasard gagne [[chg_adaptatif_hasard_typ_reste_P6]] en restant et [[chg_adaptatif_hasard_typ_change_P6]] en changeant avec P6 ; [[chg_adaptatif_hasard_typ_reste_PV]] et [[chg_adaptatif_hasard_typ_change_PV]] avec la variante. La protection l'incite à quitter un adversaire trop faible, beaucoup moins fortement avec la variante qu'avec P6.

### La piste supplémentaire PT, et ce qui la justifie

::g franchise::

> [!mesure] Deux constats mesurés
> - **À quatre joueurs, la réduction pour domination n'apporte rien aux deux critères économiques du protocole.** Avec le plafond seul, le pire abus est de 6 500 Crédits et le rapport de × [[adr_4_P9]] : les deux critères sont respectés. En échange, elle retire en moyenne [[ftm_4_f3]] % aux joueurs honnêtes en première heure et [[ftm2_4_f3]] % en deuxième heure, contre [[ftm_4_fs]] et [[ftm2_4_fs]] % avec le plafond seul (rythme typique, moyenne simple des cinq situations à quatre joueurs). Au rythme rapide, le plafond domine et l'écart entre les deux est faible.
> - **En duel et à trois, seul un plafond plus bas respecte le critère de 1,25** : la place laissée sous 6 500 par les petites tables suffit à un groupe informé. Un sous-plafond de [[sous_2]] en duel et de [[sous_3]] à trois ramène le rapport à × [[adr_2_PT]] et × [[adr_3_PT]].

> [!attention] Ce que PT coûte
> - **En duel, aux joueurs expérimentés rapides** : un expérimenté rapide face à un débutant perd [[p_h1_rap_expert_debutant_PT]] % en première heure ([[t_h1_rap_expert_debutant_PT]] % de ses heures sont touchées) et [[p_h2_rap_expert_debutant_PT]] % en deuxième heure, contre [[p_h1_rap_expert_debutant_PV]] et [[p_h2_rap_expert_debutant_PV]] % avec la variante. L'expert adapté : [[p_h1_rap_adaptatif_debutant_PT]] et [[p_h2_rap_adaptatif_debutant_PT]] %. Au rythme typique, le sous-plafond n'est jamais atteint : PT et la variante donnent le même résultat.
> - **À trois joueurs, aux mêmes joueurs** : au rythme rapide, un expérimenté face à deux débutants perd [[p_h1_rap_expert_2debutants_PT]] % en première heure et [[p_h2_rap_expert_2debutants_PT]] % en deuxième, contre [[p_h1_rap_expert_2debutants_PV]] et [[p_h2_rap_expert_2debutants_PV]] % avec la variante.
> - **À quatre joueurs, les manœuvres naïves ne sont plus réduites sous le plafond** : [[ab_4_sens_unique_PV]] → [[ab_4_sens_unique_PT]] pour le nourrissage à sens unique, [[abg_4_partage_a_trois_PV]] → [[abg_4_partage_a_trois_PT]] au total pour trois comptes à égalité perpétuelle. Un groupe informé obtient déjà autant avec toutes les solutions.
> - **Le sous-plafond est fixé à la limite du critère** : il le respecte par construction. Ce qui se mesure, c'est son coût. Aucun seuil d'évaluation n'a été modifié.
> - Les deux réglages sont indépendants : on peut retenir l'un sans l'autre.

### Limites de chaque solution

| Solution | Ce qu'elle garantit | Ce qu'elle ne fait pas |
|---|---|---|
| **P1** | Réduit les manœuvres naïves | Laisse [[ad_2_P1]] à [[ad_4_P1]] Crédits bruts à un groupe informé ; contournée par la rotation de comptes ; [[nb5_P1]] situations honnêtes sur [[nb_cas]] perdent plus de 5 % |
| **P6** | Jamais plus de 6 500 bruts par compte | Rapport de × [[adr_2_P6]] en duel ; perte de [[p_h1_typ_adaptatif_hasard_P6]] % dans le cas extrême ; [[nb5_P6]] situations honnêtes sur [[nb_cas]] perdent plus de 5 % |
| **Variante** | Comme P6, avec une perte médiane de [[med_PV]] % au lieu de [[med_P6]] % | Même rapport en duel ; presque sans effet à quatre joueurs ; paie davantage les manœuvres naïves ; [[nb5_PV]] situations sur [[nb_cas]] au-delà de 5 % |
| **PT** | Les deux critères économiques du protocole aux trois tailles de table ; [[nb5_PT]] situations sur [[nb_cas]] au-delà de 5 % | Coûte aux experts rapides en duel ; ne réduit plus les manœuvres naïves à quatre ; trois réglages au lieu d'un |
| **Toutes** | — | Exigent un compteur qui suit le joueur d'un serveur à l'autre ; ne limitent pas le total d'un groupe ; reposent sur des durées de partie modélisées, jamais chronométrées |

## Avis critique sur les conclusions de ChatGPT {#avis}

| Conclusion de ChatGPT | Mon avis | Preuve |
|---|---|---|
| Un joueur exclu reçoit 25 XP ; l'adversaire reçoit la récompense complète après un arrêt anticipé | **Confirmé.** Sa précision est juste aussi : c'est une limite du modèle pour les parties interrompues, pas une erreur sur les tables complètes | Sortie identique ; [[n_k66]] contrôles ; 0 incident dans les scénarios économiques de B1 ter |
| Le remplaçant silencieux n'est pas compté | **Confirmé**, et corrigé en traitant la décision comme obligatoire | [[n_k67]] contrôles ; coût mesuré : [[k67_av_3]] → [[k67_ap_3]] % d'exclusions chez les joueurs lents, à trois joueurs |
| Les 11,34 % de gagnants ayant manqué une action ne prouvent pas une absence à l'arrivée | **Confirmé.** Avec une vraie période de coupure, un absent au résultat ne gagne jamais | Même ordre de grandeur ici ([[fin_vs_pct]] %, sur un autre échantillon) ; [[fin_vsa_pct]] % seulement avec une dernière sollicitation absente |
| Le chiffre doit s'appeler « part moyenne de victoire » ; afficher victoires, partages, nuls, exclusions, forfaits | **D'accord, fait.** | [[ind_fichiers]] fichiers rejoués, part moyenne identique |
| 59,9 % et 69,6 % viennent de deux profils | **Exact.** C'était une erreur de présentation de ma part | Tableau à profil constant |
| Écart sur l'expert adaptatif face à trois débutants, cause à isoler | **Cause isolée** : fichier écrit 23 minutes avant la dernière retouche du moteur | [[ident_ko]] valeurs, un seul scénario |
| La variante réduit la perte extrême de 71,9 à 28,3 % | **Confirmé**, au dixième près | Recalcul indépendant |
| Elle laisse davantage aux complices dans certains scénarios | **Confirmé et précisé** : seulement pour les manœuvres naïves ; le pire cas reste 6 500 | Tableau des manœuvres |
| Le plafond strict ne règle pas le rapport de 1,25 en duel | **Confirmé, et c'est aussi vrai à trois joueurs** (× [[adr_3_PV]]) | Tableau du groupe informé |
| Compteurs propres au joueur entre serveurs (point I) | **Confirmé comme une condition**, pas comme une option | [[dep_4_serveur_PV_serveur]] Crédits à quatre si le compteur est perdu |

> [!attention] Trois points où je complète ou nuance son avis
> - **La variante corrige surtout le duel.** Le tableau de ChatGPT ne contenait que des duels et un cas à quatre vu du côté des complices ; il demandait lui-même de comparer la deuxième heure et les changements d'adversaire avant de l'adopter. Mesurée aussi à trois et quatre joueurs, elle laisse les pertes des joueurs honnêtes presque inchangées à quatre.
> - **En deuxième heure, la franchise est vite consommée** par un joueur qui gagne plus de 3 000 Crédits par heure : à trois et quatre joueurs, la variante rejoint alors P6. En duel extrême, elle garde son effet ([[p_h2_typ_adaptatif_hasard_P6]] % de perte avec P6, [[p_h2_typ_adaptatif_hasard_PV]] % avec la variante).
> - **Son tableau du compte inactif classe 55,59 % des duels en « scores nuls ».** Dans la clôture corrigée, aucune de ces parties n'a de résultat : le compte inactif est exclu dans 100 % des cas et son adversaire reste neutre. Ce n'est pas une contradiction : son tableau décrivait l'ancien indicateur.

## Ma recommandation économique {#recommandation}

> [!hypothese] Hypothèse de travail proposée pour B2 — rien n'est validé
> 1. **Garder la protection contre les parties anormalement rapides**, inchangée.
> 2. **Faire des 6 500 Crédits bruts un plafond réel**, par compte, sur 60 minutes glissantes, commun à toutes les tables de bluff et enregistré avec le joueur. C'est le seul mécanisme qui tient face à un groupe informé, à la rotation de comptes et au changement de serveur. Son coût est mesuré : au rythme rapide, le plafond seul retire [[p_h1_rap_expert_2debutants_P9]] à [[p_h1_rap_adaptatif_2debutants_P9]] % de Crédits bruts aux joueurs les plus forts à trois joueurs, et [[p_h1_rap_expert_3debutants_P9]] à [[p_h1_rap_adaptatif_3debutants_P9]] % à quatre. En Crédits réellement versés, la perte est plus faible ([[pv_h1_rap_expert_3debutants_P9]] à [[pv_h1_rap_adaptatif_3debutants_P9]] % à quatre), car l'Économie V2 ne verse déjà que la moitié de ce qui dépasse 6 000 Crédits bruts dans l'heure.
> 3. **Préférer la variante à P6** : même pire cas, nettement moins de joueurs honnêtes pénalisés en duel et à trois.
> 4. **À quatre joueurs, étudier le plafond seul**, sans réduction pour domination : même respect des critères ; au rythme typique, la perte moyenne des joueurs honnêtes passe de [[ftm_4_f3]] à [[ftm_4_fs]] % en première heure et de [[ftm2_4_f3]] à [[ftm2_4_fs]] % en deuxième.
> 5. **En duel et à trois, décider si le critère de 1,25 doit être tenu.** Si oui, il faut un sous-plafond ([[sous_2]] et [[sous_3]]) et accepter son coût pour les experts rapides en duel. Si non, l'écart reste inscrit comme connu.

Les points 4 et 5 forment la piste PT. Je la recommande comme le meilleur compromis **mesuré en simulation**, en sachant que le point 5 est un choix de valeur qui vous revient : faut-il gêner un peu les meilleurs joueurs de duel pour rendre la triche moins rentable ? La franchise de 3 000, les sous-plafonds et le plafond de 6 500 restent des paramètres à régler avec de vrais joueurs.

## Avant B2, et après {#suite}

### Ce qui bloque réellement B2

| Sujet | Pourquoi il bloque | Qui décide |
|---|---|---|
| **Point A : 6 500, repère ou plafond réel** | B2 doit écrire la règle de récompense que le joueur lira. Sans plafond, aucune des solutions ne tient | Vous |
| **Choix de la famille de protection** (P6, variante, PT) | Même raison ; et les messages au joueur en dépendent (« pourquoi ma récompense est réduite ») | Vous |
| **Les dix règles de clôture restées ambiguës** (liste ci-dessous) | B2 doit les écrire noir sur blanc ; la simulation a dû choisir une lecture pour chacune | Vous, pendant B2 |

Aucun défaut connu du simulateur ne bloque B2 : les [[ctl_n]] contrôles passent. Les écarts déjà inscrits par B1 ter restent ouverts et ne sont pas traités ici : équité des sièges à quatre joueurs, résistance à une paire de complices à trois, indicateur H5 sous sa cible, profils purs contre H5.

### Le point A, tel qu'il se pose maintenant

**La question.** Les 6 500 Crédits bruts par heure sont aujourd'hui un repère du protocole : aucun code ne les applique. Faut-il en faire un plafond réel, appliqué par le jeu à chaque compte, sur 60 minutes glissantes, pour toutes les tables de bluff réunies ?

| Qui est concerné | Sans plafond : 6 500 reste un repère | Avec un plafond réel de 6 500 bruts |
|---|---|---|
| Groupe complice informé, compte le mieux payé | [[ad_2_P1]], [[ad_3_P1]] et [[ad_4_P1]] Crédits bruts à 2, 3 et 4 joueurs | 6 500 bruts, soit 6 250 versés |
| Rotation de comptes nourriciers | [[dep_2_comptes_P1_profil]], [[dep_3_comptes_P1_profil]] et [[dep_4_comptes_P1_profil]] bruts | 6 500 bruts |
| Débutants, joueurs occasionnels, amis de même niveau | Rien ne change | Rien ne change |
| Joueur honnête le plus fort, rythme typique, à quatre | Rien ne change | [[p_h1_typ_adaptatif_3debutants_P9]] % de bruts en moins en première heure, [[p_h2_typ_adaptatif_3debutants_P9]] % en deuxième |
| Joueur honnête expérimenté, rythme rapide, à quatre | [[b_h1_rap_expert_3debutants_B]] bruts, [[v_h1_rap_expert_3debutants_B]] versés | [[b_h1_rap_expert_3debutants_P9]] bruts, [[v_h1_rap_expert_3debutants_P9]] versés : [[pv_h1_rap_expert_3debutants_P9]] % de Crédits versés en moins |
| Économie V2 | Inchangée | Inchangée : le plafond s'applique aux gains bruts du bluff, avant les tranches |
| Technique | Rien à ajouter | Un compteur horaire enregistré avec le joueur : autorisation séparée sur les profils |

> [!arbitrage] Ce qu'il faut trancher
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
| 7 | Coupures en relais : la limite de 30 secondes par interruption peut clore une partie alors qu'aucun joueur n'a utilisé ses 30 secondes | Partie close ; les absents sont « non récupérés ». Cas rare : [[res_clos_par_suspension]] parties sur [[res_parties]] |
| 8 | « Classement des présents » quand le seul présent est mené par un absent | Règle du forfait : pas de victoire sans avance stricte |
| 9 | Nature d'un départ (bouton « Quitter » ou coupure non récupérée) et protection des 24 heures | Ce sont des données d'entrée de la clôture ; la simulation teste les deux |
| 10 | Le palier 2a, écrit pour les départs, s'applique-t-il aux exclusions pour inactivité | Oui : le palier suit les joueurs qui ont réellement joué |

## Reproduire cette étude {#reproduire}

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

## Annexe : le détail des contrôles {#annexe}

::g t_k66::

::g t_k67::

::g t_var::
