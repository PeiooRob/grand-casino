---
type: game-design
statut: propose
maj: 2026-12-19
source: étude faite sur le PC le 18/12/2026 (D-102) ; contre-vérification indépendante de B1 ter transmise par le propriétaire ; copie de travail hors du dépôt, intégrée ensuite au dépôt (D-106) ; règles C9, C12, § 5.2 et § 6 de la transmission C1 à C15 ; décisions D-103 à D-106
tags: [grand-casino, game-design, systeme/cartes, multijoueur, statut/propose]
---

# Table de bluff — B1 quater (contre-vérification et corrections)

Retour : [[Feuille de route]] · [[Table de bluff - B1 ter (vérification et corrections)]] · [[Table de bluff - B1 et B1 bis (simulations)]] · [[Décisions validées]] (D-101, D-102).

> [!caution] Nature — simulations hors du jeu, rien n'est validé
> - Étude faite **sur le PC le 18/12/2026**, sur demande du propriétaire (D-102), à la suite d'une **contre-vérification indépendante** de B1 ter faite par ChatGPT.
> - Ce sont des **simulations Python**. **Aucune partie réelle, rien dans Roblox Studio, aucun script du jeu modifié, aucun profil, Économie V2 inchangée.**
> - ~~L'étude vit dans une **copie de travail hors du dépôt**, sur le bureau du PC : dossier `Grand-Casino-Bluff-B1-quater` et archive `Grand-Casino-Bluff-B1-quater.zip`.~~ L'étude a été faite dans une copie de travail hors du dépôt (dossier et archive `Grand-Casino-Bluff-B1-quater`, sur le bureau du PC, gardés **inchangés** comme version autonome), puis **intégrée au dépôt le 18/12/2026 (D-106)** dans `Tests/Table de bluff/B1 quater/` (§ 12). Les dossiers `Tests/Table de bluff/B0/`, `B1/` et `B1 ter/` ne sont **pas modifiés**.
> - ~~**« B1 quater » est un nom de travail** proposé par Claude, non validé.~~ **Nom validé le 18/12/2026 (D-103)**, ainsi que la conservation des corrections de K-66 et K-67 dans le simulateur. Les numéros K-66 à K-69 sont attribués ici.
> - ~~**Aucun arbitrage A à J n'est validé** (D-102).~~ **Point A tranché le 18/12/2026 (D-104)** : voir § 10. **Point B tranché le même jour (D-105)** : voir § 13. ~~Les points B à J ne sont pas validés.~~ Les points C à J ne sont pas validés (point C présenté le 18/12/2026). Seuils d'admissibilité et sous-plafonds restent des **hypothèses de travail**.
> - ~~B2 n'est pas commencé.~~ B2 et B3 faits le 19/12/2026 (D-120) : [[Table de bluff - B2 et B3 (dossier commun)]]. ~~**Intégration au dépôt proposée (§ 11), non autorisée.**~~ **Intégration au dépôt autorisée et faite (D-106, § 12).**

## 1. Les documents

~~Ils sont **hors du dépôt**, dans le dossier `Grand-Casino-Bluff-B1-quater` du bureau du PC et dans l'archive du même nom.~~ Depuis le 18/12/2026 (D-106), ils sont **dans le dépôt**, dossier `Tests/Table de bluff/B1 quater/` : commencer par [[RAPPORT_B1_quater]] ou par `Rapport-B1-quater.html`, puis le `LISEZ-MOI.md` du même dossier. La version autonome (dossier et archive `Grand-Casino-Bluff-B1-quater` du bureau du PC) est conservée telle quelle. Le tableau ci-dessous décrit la version autonome ; dans le dépôt, `reference_ter/` n'existe pas : ces fichiers sont lus dans `Tests/Table de bluff/B1 ter/`.

| Document | Contenu |
|---|---|
| `Rapport-B1-quater.html` | Rapport complet, lisible hors ligne : 21 graphiques et tableaux, thème sombre ou clair |
| `RAPPORT_B1_quater.md` | Même contenu, en texte |
| `LISEZ-MOI.md` | Contenu du dossier, origine de chaque fichier, hypothèses, limites, façon de relancer |
| `EMPREINTES.md` | Empreinte SHA-256 de 897 fichiers |
| `contre_verification/` | Avis, scripts et journaux de ChatGPT, tels que reçus |
| `reference_ter/` | Modules de B1 ter inchangés : le témoin « avant » |

~~💡 **Proposition, non faite** : recopier ce dossier dans `Tests/Table de bluff/B1 quater/`, pour qu'il soit sauvegardé avec le dépôt. À faire seulement sur accord du propriétaire.~~ ✅ Fait le 18/12/2026, sous la forme « fichiers propres seulement » (D-106, § 12).

## 2. Ce qui a été demandé (D-102)

1. Reproduire les deux cas de `controle.py`, puis corriger la liaison entre le moteur de partie et le calcul des récompenses.
2. Vérifier les expirations et les reconnexions quand un joueur remplace un décideur déconnecté pendant la mort subite.
3. Présenter séparément les indicateurs ; reprendre la progression à profil constant (H6 et H6r).
4. Comparer P1, P6 et la variante de ChatGPT ; vérifier ses chiffres de façon indépendante.
5. Remettre un bilan et une archive pour une nouvelle vérification indépendante.

## 3. Défauts confirmés ✅ (dans les simulations seulement)

| Défaut | Ce qui n'allait pas | Avant | Après |
|---|---|---|---|
| K-66 | Récompenses versées malgré une exclusion pour inactivité ou un arrêt anticipé | Exclu : 25 XP. Adversaire : 150 Crédits et 55 XP | Exclu : 0 Crédit, 0 XP, série à zéro. Adversaire : neutre, 0 Crédit |
| K-67 | Pendant la mort subite, l'expiration d'un remplaçant n'était pas comptée | 0 expiration comptée | 1 expiration, comptée au remplaçant seul ; exclusion au troisième délai |
| K-68 | Un seul chiffre, « part de victoire », mélangeait victoires, partages et scores nuls ; la progression « 59,9 % → 69,6 % » venait de deux profils | Un chiffre | Six colonnes séparées ; progression à profil constant |
| K-69 | Un fichier de résultats de B1 ter contenait des valeurs écrites avant la dernière retouche du moteur | 49 valeurs sur 1 254, un seul scénario | Cause isolée ; écart de 0,36 % au plus ; fichier historique **non modifié** |

### K-66 — récompenses et exclusions

- **Cause.** Le moteur savait qu'un joueur était exclu et que la partie s'arrêtait tôt. La liaison vers le calcul économique ne transmettait que « qui a gagné ».
- **Correction.** Le moteur garde, pour chaque partie : exclusions, actions faites à la main, occasions offertes, tours complets, motif d'arrêt, présence au résultat. Un nouveau module, `cloture.py`, en déduit le statut de chaque joueur et son admissibilité, économique et compétitive. Il applique les règles déjà établies : C9, C12, option C du forfait (§ 5.2), XP partielle (§ 6.2), palier 2a (§ 6.4).
- **Joueur exclu pour inactivité** : aucun Crédit, aucune XP, aucune progression, série remise à zéro.
- **Joueur resté seul** : plus de victoire automatique. Il lui faut deux tours complets, un adversaire qui a réellement joué et une avance stricte. Il reçoit alors une part au prorata des tours joués : 100 Crédits après deux tours sur trois, pour une grille de 150.
- **Tests.** `tests_k66.py` : 28 contrôles sur 28. Sur 4 000 parties aléatoires, aucune violation ; l'ancienne liaison aurait donné de l'XP à un exclu dans 1 590 cas et une récompense complète après un arrêt anticipé dans 313.
- **Tables complètes.** Les 13 scénarios économiques honnêtes de B1 ter ne contiennent aucun incident (1 560 parties rejouées) : leurs chiffres ne changent pas. Le défaut touchait les parties interrompues, que B1 ter ne modélisait pas.

### K-67 — remplaçant, expirations et reconnexions

- **Correction.** Une décision transmise à un remplaçant est obligatoire. S'il laisse passer son propre délai, l'expiration lui est comptée, une seule fois. Le retard du joueur absent ne lui est jamais attribué.
- **Couche d'essai C12 ajoutée** (horloge simulée) : siège réservé 30 secondes cumulées, suspension de 30 secondes par interruption et de 60 secondes au total, déconnexion reconnue distincte de l'inactivité, retour avant et après le délai, dernier finaliste connecté, départ du meneur, gel des scores au dernier coup résolu.
- **Tests.** `tests_k67.py` : 38 contrôles sur 38. `tests_k65.py` : 46 contrôles sur 46, bloc (c) adapté. Sur 3 000 parties avec coupures, aucune violation.
- **Coût mesuré** pour des joueurs lents (10 % d'actions expirées) assis avec un joueur instable : exclusions de 1,92 à 2,13 % des parties à trois joueurs, de 1,47 à 1,69 % à quatre.
- **Absence au résultat.** Sur 2 833 finales, 137 sont gagnées seul par un joueur qui a manqué une action (12,4 % des finales avec action manquée). Avec une vraie période de coupure, un joueur **absent au moment du résultat ne gagne jamais**. « Action manquée » et « absent à l'arrivée » sont deux choses distinctes.

### K-68 — indicateurs séparés

- Les indicateurs et les seuils du protocole sont **conservés**. Six mesures sont maintenant présentées à part : victoires individuelles, premières places partagées, scores nuls, exclusions, forfaits, part moyenne historique.
- **Progression à profil constant**, en duel contre un débutant prudent (H1), valeurs de B1 ter relues :

| Profil suivi | Première partie | Parties 6 à 10 |
|---|---|---|
| H6, expert qui apprend entre les parties | 48,8 % | 69,6 % |
| H6r, expert attentif et réactif | 59,7 % | 71,5 % |

- ~~« 59,9 % dès une partie ; 69,6 % après cinq »~~ : ces deux chiffres de B1 ter venaient de deux profils différents. Erreur de présentation de Claude, relevée par ChatGPT.
- Un compte totalement inactif gardait 27,8 % de « part de victoire » en duel. En réalité il est exclu dans 100 % des parties et ne gagne jamais.

## 4. Contrôles automatiques ✅

| Suite | Objet | Résultat |
|---|---|---|
| `tests_k64.py` | Protections économiques de B1 ter (non-régression) | 38 sur 38 |
| `tests_k65.py` | Finale et joueurs éliminés | 46 sur 46 |
| `tests_k66.py` | Récompenses, exclusions, forfaits, arrêts anticipés | 28 sur 28 |
| `tests_k67.py` | Remplaçant, expirations, reconnexions | 38 sur 38 |
| `tests_variante.py` | Franchise, plafonds, pistes PS et PT | 23 sur 23 |
| **Total** | | **173 sur 173** |

Les trois scripts de ChatGPT, rejoués **sans changement** sur les modules de B1 ter inchangés, donnent ses sorties ligne pour ligne : `controle.py` 3 sur 3, `variante.py` 33 sur 33, `audit.py` 27 sur 27.

## 5. Comparaison économique 🧮 (simulée)

Quatre solutions, toutes avec la protection contre les parties anormalement rapides, inchangée. L'Économie V2 est appliquée telle quelle.

| Code | Solution |
|---|---|
| P1 | Protection actuelle de B1 ter : réduction à 10 % des gains par domination répétée d'un même adversaire (O4r), partages compris |
| P6 | P1, plus un plafond strict de 6 500 Crédits bruts par compte sur 60 minutes glissantes |
| Variante | P6, mais les 3 000 premiers Crédits bruts de l'heure échappent à O4r (proposition de ChatGPT) |
| PT | Piste de Claude : la variante, avec un sous-plafond de 5 050 en duel et de 6 200 à trois joueurs ; à quatre, plafond de 6 500 seul, sans O4r |

### Les chiffres de ChatGPT sont retrouvés

- Cas extrême (expert adapté contre un joueur qui clique au hasard, en duel) : perte de **71,9 %** avec P1 et P6, de **28,3 %** avec la variante.
- En deuxième heure : 89,2 % puis 32,1 % (3 015 Crédits bruts ici, 3 012 chez lui : autre tirage, même conclusion).

### Joueurs honnêtes, première heure, rythme typique (perte de Crédits bruts)

| Situation | P1 et P6 | Variante | PT |
|---|---|---|---|
| Débutants, amis de même niveau | 0,3 % au plus | 0,3 % au plus | 0,3 % au plus |
| Expérimenté contre un débutant (duel) | 5,2 % | 0,4 % | 0,4 % |
| Expérimenté contre 2 débutants | 6,3 % | 3,2 % | 3,2 % |
| Expérimenté contre 3 débutants | 6,4 % | 5,9 % | 0,2 % |
| Expert adapté contre 3 débutants | 10,9 % | 10,6 % | 1,6 % |

- Sur 30 situations honnêtes en première heure, celles qui perdent plus de 5 % : 11 avec P1, 13 avec P6, 10 avec la variante, 7 avec PT.
- **La variante aide surtout en duel.** À quatre joueurs, elle ne change presque rien : 3 000 Crédits, c'est cinq victoires.
- **Au rythme rapide, c'est le plafond lui-même qui coûte.** Le plafond seul retire 4,0 à 10,9 % de Crédits bruts aux joueurs les plus forts à trois joueurs, 14,3 à 24,7 % à quatre (7,9 à 14,0 % en Crédits réellement versés).
- **Égalités légitimes réduites**, première heure, rythme typique : aucune en duel ; 2,6 % (P6) et 1,5 % (variante) pour trois habitués ; 4,3 %, 3,2 % et 0 % (PT) pour quatre habitués.

### Comptes complices

- Le pire abus reste **6 500 Crédits bruts** par compte avec P6, la variante et le plafond seul.
- La variante paie davantage les manœuvres **naïves** : victoires à sens unique en duel, 1 560 → 3 585 Crédits bruts.
- **Critère du protocole** : un abus ne doit pas rapporter plus de 1,25 fois le jeu légitime.

| Solution | Duel | 3 joueurs | 4 joueurs |
|---|---|---|---|
| P1 | × 1,93 | × 2,25 | × 2,63 |
| P6, variante, plafond seul | × 1,61 | × 1,30 | × 1,22 |
| PT | × 1,25 | × 1,24 | × 1,22 |

- **Changement de serveur.** Si les compteurs ne suivent pas le joueur, toutes les protections tombent : 7 500, 13 600 et 19 800 Crédits bruts à 2, 3 et 4 joueurs.
- **Rotation de comptes nourriciers** : contourne P1 ; le plafond tient à 6 500.
- **Limite commune** : aucune solution ne limite le total d'un groupe. Quatre comptes qui gagnent à tour de rôle totalisent 21 600 Crédits bruts, sans qu'aucune protection ne les touche.

## 6. Recommandation de l'étude 💡 (non validée)

1. Garder la protection contre les parties anormalement rapides, inchangée.
2. Faire des 6 500 Crédits bruts un **plafond réel**, par compte, sur 60 minutes glissantes, commun à toutes les tables de bluff et enregistré avec le joueur.
3. Préférer la variante à P6 : même pire cas, moins de joueurs honnêtes pénalisés en duel et à trois.
4. À quatre joueurs, étudier le plafond seul, sans réduction pour domination.
5. En duel et à trois, décider si le critère de 1,25 doit être tenu. Si oui : sous-plafonds de 5 050 et 6 200, avec un coût pour les experts rapides en duel. C'est un choix de valeur, qui revient au propriétaire.

Le compteur enregistré avec le joueur relève de B3 et d'une **autorisation séparée** (profils).

## 7. Ce qui bloque B2, et ce qui peut attendre 🔒

**Bloquant avant B2 :**
- le **point A** : 6 500, repère ou plafond réel ;
- le choix de la famille de protection (P6, variante, PT) ;
- les dix règles de clôture restées ambiguës (ci-dessous), à écrire pendant B2.

Aucun défaut connu du simulateur ne bloque B2. Les écarts déjà inscrits par B1 ter restent ouverts : sièges à quatre joueurs, paire de complices à trois, indicateur H5 sous sa cible.

**Peut attendre les essais avec de vrais joueurs :** les valeurs (franchise, sous-plafonds, délais, budgets de reconnexion), la fréquence réelle des situations coûteuses, les vraies coupures de réseau, le ressenti du joueur resté seul ou plafonné, le taux d'exclusion des joueurs lents, les durées de partie.

### Dix règles restées ambiguës

Pour chacune, la simulation applique la lecture indiquée. **Aucune n'est validée.**

| N° | Règle à préciser | Lecture appliquée |
|---|---|---|
| 1 | Seuils d'admissibilité sans valeur chiffrée | Une action manuelle au moins ; 50 % des occasions offertes ; deux tours complets |
| 2 | XP du joueur honnête resté seul avant deux tours complets | Aucune XP (lecture stricte du § 6.2) |
| 3 | Remplaçant lui-même déconnecté | « Croire » immédiatement, personne n'est compté |
| 4 | En duel, « croire pour un absent » ou suspension de C12 | La suspension passe d'abord |
| 5 | Moment où la décision passe au remplaçant | À la fin du délai de l'absent ; le remplaçant a ensuite un délai entier |
| 6 | En mort subite, suspension jugée sur les finalistes ou sur la table | Sur les finalistes. ✅ Retenu par D-108 (18/12/2026) |
| 7 | Coupures en relais et limite de 30 secondes par interruption | Partie close ; cas rare (5 parties sur 3 000) |
| 8 | « Classement des présents » quand le seul présent est mené par un absent | Pas de victoire sans avance stricte. ✅ Retenu par D-108 (18/12/2026) |
| 9 | Nature d'un départ et protection des 24 heures | Données d'entrée de la clôture ; les deux cas sont testés |
| 10 | Le palier 2a s'applique-t-il aux exclusions pour inactivité | Oui |

## 8. Testé, simulé, non vérifié

- ✅ **Testé automatiquement** (moteur de simulation seulement) : 173 contrôles, relancés sur l'état final ; archive extraite dans un dossier vide, 897 empreintes identiques.
- ✅ **Reproduit** : les trois scripts de ChatGPT, lignes identiques.
- 🧮 **Simulé** : protections économiques, indicateurs, coût des nouvelles règles. 6 000 parties par situation, 300 heures simulées par point.
- ♻️ **Réutilisé** : les résultats de B1 ter sont relus, pas recalculés. Seuls les échantillons économiques, que B1 ter n'avait pas gardés, sont régénérés avec les mêmes graines (environ une minute) : 1 205 valeurs sur 1 254 identiques, les 49 autres expliquées (K-69).
- ⚠️ **Non vérifié** :
  - aucune vraie partie, aucun réseau réel, aucune durée chronométrée, aucun essai dans Studio ;
  - la fréquence réelle des départs, des coupures et de l'inactivité ;
  - le moteur du jeu, qui n'existe pas : il devra réussir les mêmes contrôles en B4.

## 9. Suite

1. ~~Présenter le **point A** au propriétaire, en premier.~~ ✅ Tranché (D-104, § 10).
2. Puis les points B à J et les neuf arbitrages, **un par un**. ~~**Point B présenté le 18/12/2026**, réponse attendue.~~ ✅ Point B tranché (D-105, § 13). ~~**Point C présenté le 18/12/2026** (mesure de l'habileté, Q-17) : **attendre la validation du propriétaire** avant de poursuivre les arbitrages.~~ ✅ Points C à J tranchés le 18/12/2026 (D-107 à D-114, § 14). N2, N3, N5, N7, N8, dix règles de clôture et organisation de B2 à B7 présentés le même jour : [[Table de bluff - Dernières décisions et organisation de B2 à B7 (proposition)]] ; **réponse attendue**.
3. Étude des effets du plafond sur l'XP, les missions, les séries et les compagnons (Q-25).
4. ~~Intégration au dépôt, sur accord (§ 11).~~ ✅ Faite (D-106, § 12).
5. Accord explicite pour B2.

## 10. Point A : décision du propriétaire (18/12/2026, D-104) ✅

- **Principe retenu** : plafond réel de 6 500 Crédits bruts par compte sur 60 minutes glissantes, **commun à toutes les tables de bluff**. **Montant provisoire** jusqu'aux essais avec de vrais joueurs.
- **Hypothèse privilégiée** : la variante de la contre-vérification — protection contre les parties anormalement rapides ; franchise de 3 000 Crédits bruts avant la réduction O4r ; réduction appliquée seulement à la fraction concernée ; plafond commun de 6 500 ; Économie V2 et plafond global inchangés.
- **Non validés** : les sous-plafonds de 5 050 et 6 200 (piste PT), gardés comme variantes à réévaluer après les essais réels.
- **Exigences pour le joueur** : il continue à jouer après le plafond ; il connaît son rendement avant la partie ; avertissement discret à l'approche ; temps avant le retour des gains affiché ; réductions expliquées sans l'accuser de tricher ; affichage élégant, discret, Art déco ; effets sur l'XP, les missions, les séries et les compagnons étudiés à part (Q-25) ; compteur qui suit le joueur entre serveurs et reconnexions.
- **Aucune modification technique** des profils ni de l'Économie V2 à ce stade.

## 11. Intégration au dépôt : solution proposée ~~💡 (non réalisée)~~ (validée et réalisée : D-106, § 12)

Constat du 18/12/2026 (empreintes SHA-256) : les dossiers `reference/`, `reference_ter/` et `resultats_ter/` de la copie de travail (844 fichiers, environ 4,8 Mo) sont **identiques** à des fichiers déjà présents dans `Tests/Table de bluff/B1 ter/`. Les fichiers propres à B1 quater sont environ 55, pour environ 2,1 Mo.

Proposition : créer `Tests/Table de bluff/B1 quater/` avec **les seuls fichiers propres** (scripts, résultats, journaux, rapport, fichiers de la contre-vérification, `LISEZ-MOI.md`, `EMPREINTES.md`). Les scripts liraient les modules et résultats de B1 ter dans `../B1 ter/`, comme B1 ter lit `../B1/`, avec un contrôle d'empreintes de ces fichiers lus. L'archive du bureau reste la version autonome pour une vérification indépendante. Détail présenté au propriétaire le 18/12/2026 ; ~~**à faire seulement sur son accord**~~ accord donné le même jour (D-106).

## 12. Intégration au dépôt : réalisée (18/12/2026, D-106) ✅

**Emplacement** : `Tests/Table de bluff/B1 quater/` — 55 fichiers, 2,08 Mo : les 53 fichiers propres de l'étude, le nouveau module `chemins.py` et `EMPREINTES.md` regénéré. Aucun fichier de B1 ter n'est recopié.

**Comment l'étude retrouve B1 ter** : `chemins.py` choisit la disposition. Dans le dépôt, les modules de B1 ter (témoin « avant »), `B1 ter/reference/` et `B1 ter/resultats/` sont **lus sans modification** dans le dossier voisin. Dans l'archive autonome du bureau (non modifiée), les copies locales `reference_ter/`, `reference/` et `resultats_ter/` restent utilisées. Les chemins sont relatifs et construits avec `os.path` ; aucun lecteur ni chemin personnel n'est écrit en dur.

**Fichiers modifiés à l'intégration** (25 sur 53) : la ligne qui situe les fichiers de B1 ter dans 10 scripts (`qua_3_indicateurs.py`, `qua_4_economie.py`, `tests_k64.py` à `tests_k67.py`, `tests_variante.py`, `ter_2_k64.py`, `relancer_tout.py`, `temoin_ter.py` pour sa description) ; les mentions de statut (« nom de travail », « hors du dépôt ») dans `bluff.py`, `eco_ter.py`, `LISEZ-MOI.md` et le texte source du rapport, qui reçoit un encadré « Statut depuis la remise » ; `outils_empreintes.py`, qui contrôle aussi les fichiers de B1 ter relus ; enfin le rapport, les journaux et trois fichiers de résultats, regénérés par la relance. **Le calcul n'a pas changé.**

**Vérifications faites sur le PC** :
- ✅ **Relance complète dans le dépôt** (`relancer_tout.py`, 177 s, aucune campagne complète) : **173 contrôles sur 173** ; scripts de la contre-vérification : 3 sur 3, 33 sur 33 et 27 sur 27 lignes identiques ; code de sortie 0.
- ✅ **Résultats identiques à ceux du bureau** : 6 fichiers, 43 822 valeurs comparées une à une ; seules les 3 durées d'exécution diffèrent.
- ✅ **Rapport reconstruit** : 21 figures, aucune erreur ni valeur manquante ; par rapport au bureau, seules changent les mentions de statut et la durée (177 s au lieu de 149 s).
- ✅ **Empreintes** : 54 fichiers propres et 1 194 fichiers de B1 ter relus (six modules, `reference/` et `resultats/` entiers) inscrits dans `EMPREINTES.md` et contrôlés : tous identiques. Recoupement avec l'archive du bureau : ses 840 copies de B1 ter ont la même empreinte que les fichiers relus dans le dépôt ; les 4 autres sont des journaux qu'aucun script ne lit.
- ✅ **Portabilité** : copie déplacée hors du dépôt, chaque ouverture de fichier tracée pendant les cinq suites de contrôles, le témoin, les trois scripts de la contre-vérification, le rapport et les empreintes : **aucun fichier ouvert hors de la copie, aucune différence de casse** (utile pour macOS et Linux) ; relance complète à cet emplacement (167 s) : 173 contrôles sur 173, résultats identiques à ceux du dépôt hors durées.
- ✅ **B0, B1, B1 ter et `Scripts/` sans aucune modification** (Git) ; aucun `__pycache__` créé (ceux de `B1 ter/` datent du 17/12/2026 et sont ignorés par Git) ; l'archive du bureau n'a pas été modifiée.
- ✅ **Confidentialité** : 85 fichiers du dossier parcourus, aucun chemin personnel, nom de compte ni adresse.
- ✅ **Exclusions** : Git ignore `resultats/_cache_*/` et `essai_rapide/` ; Graphify ignore les journaux, le rapport HTML, sa source et son gabarit, les journaux et le message de la contre-vérification et `EMPREINTES.md` (les JSON l'étaient déjà). Graphify n'a pas été relancé.
- ⚠️ **Non vérifié** : aucun essai sur un Mac. La portabilité repose sur l'analyse des chemins et la copie déplacée sur le PC.

**Condition d'usage** : `B1 ter` et `B1 quater` doivent rester côte à côte dans `Tests/Table de bluff/`. Si un fichier de B1 ter change, `outils_empreintes.py` le signale.

## 13. Point B : décision du propriétaire (18/12/2026, D-105) ✅

- **Règle** : exclusion à la **troisième expiration cumulée par partie** ; l'exclusion après deux expirations consécutives est **supprimée** (D-90 modifiée) ; compteur **commun** aux annonces et aux décisions (Q-13 tranchée) ; une décision obligatoire transmise à un remplaçant compte **dans son propre compteur** (lecture de K-67 confirmée) ; aucune expiration pour un joueur qui n'a pas réellement pu agir ; déconnexions reconnues : C12 seulement ; aucune sanction pour un incident technique du jeu ; remise à zéro à chaque partie ; la mort subite garde le compteur de la partie.
- **Conséquences de l'exclusion** : défaite ; aucun Crédit ni XP ; aucune progression de mission ; séries en cours remises à zéro ; records historiques conservés.
- **Interface à prévoir en B2** : trois petits indicateurs Art déco près du chronomètre, visibles du seul joueur concerné ; premier avertissement discret ; deuxième avertissement explicite (la prochaine expiration exclut) ; signal visuel et sonore discret ; lisible sur ordinateur, téléphone, tablette et manette ; jamais par la seule couleur.
- **Provisoire** : 15 s pour annoncer, 10 s pour décider, prolongation individuelle de 10 s, jusqu'aux essais réels.
- La règle est celle que le simulateur de B1 quater applique déjà (`Regles(remplacant="compte")`, exclusion à 3) : aucun calcul nouveau n'a été nécessaire.

## 14. Points C à J : décisions du propriétaire (18/12/2026, D-107 à D-114) ✅

- **C (D-107, actualise D-98)** : H6r, parties 6 à 10, indicateur principal d'adaptation (cible 62 à 75 %) ; H5 reste visible avec ses seuils historiques et son résultat insuffisant ; H5s profil de comparaison ; première partie suivie ; aucun style systématique au-dessus de 55 % contre un joueur attentif sur une série (à vérifier) ; victoires, partages, nuls, exclusions et forfaits présentés séparément ; habileté face à de nouveaux adversaires à mesurer aux essais.
- **D (D-108)** : mort subite A, un seul tour, finalistes seulement ; suspension quand un seul finaliste reste connecté, dans le budget de C12 ; gel des scores à la dernière annonce entièrement résolue ; avance stricte, sinon sa seule part de partage ; aucun ordinateur. Règles n° 6 et n° 8 du § 7 tranchées.
- **E (D-109)** : série personnelle en affichage seulement.
- **F (D-110)** : D-104 conservée ; franchise de 3 000 et plafond de 6 500, hypothèses privilégiées ; aucun montant figé ; pertes extrêmes des honnêtes non acceptées comme définitives ; messages neutres.
- **G (D-111)** : rotation acceptée pour le prototype ; écarts connus conservés ; vérification avec de vrais joueurs.
- **H (D-112)** : orientations de D-82 à D-98 confirmées ; T1 à T4 et T6 validés ; T5 et montants provisoires. Contradictions signalées sans interprétation : Q-26.
- **I (D-113)** : protections qui suivent le joueur, identifiant unique de partie, reprise après panne ; étude en B3 ; profils inchangés.
- **J (D-114)** : joker de défi en maquette à 3 joueurs, désactivé par défaut.
- **Suite (D-115)** : accélérer vers B2, sans nouvelle grande campagne avant une version jouable. Présentation des points N, des dix règles et d'une organisation : [[Table de bluff - Dernières décisions et organisation de B2 à B7 (proposition)]]. ~~**Rien de cette proposition n'est validé ; B2 n'est pas commencé.**~~ **Validée le 18/12/2026 (D-116 à D-120)**, avec deux écarts (deuxième maître de jeu, règle 3). **B2 et B3 faits le 19/12/2026** : [[Table de bluff - B2 et B3 (dossier commun)]] ; écarts volontaires avec ce simulateur et tests ciblés : [[B2-08 Différences avec le simulateur et tests ciblés]].
