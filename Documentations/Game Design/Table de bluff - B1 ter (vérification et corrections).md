---
type: game-design
statut: propose
maj: 2026-12-19
source: étude faite sur le PC le 17/12/2026 (D-100) ; fichiers de Tests/Table de bluff/B1 ter/ ; relecture de D-82 à D-99, de la transmission C1 à C15 et du rapport B1 bis
tags: [grand-casino, game-design, systeme/cartes, multijoueur, statut/propose]
---

# Table de bluff — B1 ter (vérification et corrections)

Retour : [[Feuille de route]] · [[Table de bluff - B1 et B1 bis (simulations)]] · [[B1-03 Arbitrages avant B2 et défauts des simulations]] · [[Décisions validées]] (D-100).

> [!caution] Nature — simulations hors du jeu, rien n'est validé
> - Étude faite **sur le PC le 17/12/2026**, sur demande du propriétaire (D-100), dans une **copie de travail distincte** : `Tests/Table de bluff/B1 ter/`.
> - Ce sont des **simulations Python**. **Aucune partie réelle, rien dans Roblox Studio, aucun script du jeu modifié, aucun profil, Économie V2 inchangée.**
> - Les dossiers historiques `Tests/Table de bluff/B0/` et `B1/` ne sont **pas modifiés**.
> - **« B1 ter » est un nom de travail** proposé par Claude. Les neuf points de la configuration de travail sont des **hypothèses**, pas des décisions (D-100).
> - ~~**Validation du propriétaire attendue.**~~ ~~B2 n'est pas commencé.~~ B2 et B3 faits le 19/12/2026 (D-120) : [[Table de bluff - B2 et B3 (dossier commun)]].
> - **18/12/2026 (D-101)** : « Je souhaite conserver le nom B1 ter et les corrections ciblées de K-64 et K-65 dans le simulateur. » Le nom et les deux corrections sont donc **conservés**. Les recommandations, les neuf hypothèses et les points A à J ne sont **pas** validés.
> - **18/12/2026 (D-102)** : une contre-vérification indépendante a relevé deux défauts et deux erreurs de présentation dans cette étude. Ils sont traités dans [[Table de bluff - B1 quater (contre-vérification et corrections)]] (K-66 à K-69). Les fichiers de `Tests/Table de bluff/B1 ter/`, rapport compris, ne sont **pas modifiés** : les corrections de lecture sont portées dans cette note seulement.

## 1. Les documents

| Document | Contenu |
|---|---|
| `Tests/Table de bluff/B1 ter/Rapport-B1-ter.html` | Rapport complet, lisible hors ligne : 35 graphiques et tableaux, thème sombre ou clair |
| [[RAPPORT_B1_ter]] | Le même rapport en Markdown |
| `Tests/Table de bluff/B1 ter/LISEZ-MOI.md` | Contenu du dossier et commandes pour tout rejouer |
| `Tests/Table de bluff/B1 ter/EMPREINTES.md` | Empreintes SHA-256 des 1 214 fichiers de l'étude |
| `resultats/`, `journaux/` | 1 183 fichiers de résultats bruts et 8 journaux |
| Bureau du PC : `Grand-Casino-Bluff-B1-ter.zip` | Archive complète pour une seconde vérification (1 579 fichiers, 1,9 Mo), hors dépôt |

## 2. Ce qui a été fait

| Phase | Travail | Résultat |
|---|---|---|
| 1 | Dépôt contrôlé ; D-82 à D-99 relues une par une ; Q-13 et Q-14 examinées | Aucune contradiction ; 5 décisions à préciser (§ 4) |
| 2 | **K-64** : huit protections comparées (P0 à P7) sur les abus et sur les joueurs honnêtes | Défaut fermé par l'extension d'O4r aux partages ; la cible de 6 500 n'est pas tenue pour autant |
| 3 | **K-65** : moteur corrigé, 45 contrôles automatiques | Plus aucun joueur éliminé ne peut agir pendant la finale |
| 4 | Nouvelle campagne : 563 + 255 études dans la configuration de travail | Voir § 3 |
| 5 | Analyse critique de l'expérience joueur | Hypothèses et mesures séparées dans le rapport |
| 6 | Rapport HTML et Markdown, archive ZIP | Voir § 1 |

## 3. Résultats principaux (simulés)

Chiffres donnés pour 2, 3 et 4 joueurs. Intervalles et détail : [[RAPPORT_B1_ter]].

### K-65 — la finale réservée aux finalistes

- **Défaut mesuré.** Sur l'ancien moteur, un joueur éliminé était sollicité dans 0,65 à 4,65 % des parties à 3 et 4 joueurs dès qu'un joueur avait une connexion instable (1,7 à 12,2 % des morts subites). En duel, le défaut ne pouvait pas se produire.
- **Correction.** Pendant la mort subite, seuls les finalistes annoncent, décident ou remplacent un décideur. L'issue change dans 1,32 % des parties au plus.
- **Anciens résultats.** 359 études de B1 bis rejouées : **342 identiques au chiffre près**, 17 modifiées, écart maximal 0,28 point, aucun indicateur hors de son intervalle historique.
- **Tests.** `tests_k65.py` : 45 contrôles réussis sur 45, dont les sept cas demandés, le défaut reproduit sur l'ancien moteur (graine 12) et 2 000 parties aléatoires sans aucune violation.
- ⚠️ **Lecture retenue, à confirmer** : le dernier finaliste encore présent ne gagne que s'il est **strictement en tête** ; sinon il reçoit sa part de partage. Cette lecture applique « un joueur qui ne fait que posséder un point ne gagne jamais automatiquement » (D-93), mais elle n'est écrite nulle part mot pour mot.
- ⚠️ **Reste ouvert** : ~~un finaliste **absent** gagne encore 11 à 13 % des finales concernées. La suspension de 30 secondes de D-93 n'est pas simulée.~~ **Précisé le 18/12/2026 (K-67, K-68)** : ces 11 à 13 % comptent des finalistes qui ont **manqué une action**, pas des joueurs absents au moment du résultat. Avec la suspension simulée (B1 quater), un joueur absent à l'arrivée ne gagne jamais. Autre défaut trouvé depuis : l'expiration d'un remplaçant n'était pas comptée (K-67, corrigé dans B1 quater).

### K-64 — les récompenses partagées

- **Correction.** O4r traite désormais un partage comme une victoire (protection « P1 »).

| Manœuvre | Avant (Crédits bruts par heure) | Après |
|---|---|---|
| Partage à deux, 3 joueurs | 7 650 | 1 530 |
| Partage à deux, 4 joueurs | 10 800 | 2 430 |
| Partage à trois, 4 joueurs | 7 200 | 1 620 |
| Alternance victoire et égalité, 3 / 4 joueurs | 6 052 / 9 180 | 2 686 / 4 050 |

- **Tests.** `tests_k64.py` : 38 contrôles réussis sur 38. Le modèle réécrit reproduit d'abord les chiffres de B1 bis, défaut compris.
- **Ce que la correction ne règle pas.** Un groupe qui maintient son taux de victoire juste sous le seuil obtient encore **7 800 / 11 220 / 14 100** Crédits bruts par heure (6 900 / 8 305 / 9 000 versés). Durcir le seuil (P2, P3) ou plafonner l'avance nette (P4) ne tient pas la cible sans pénaliser les bons joueurs honnêtes.
- **6 500 n'est pas 9 000.**
  - 6 500 est la **cible du protocole**, en Crédits **bruts** par heure et par compte. **Aucun code ne l'applique.**
  - 9 000 est le **plafond de l'Économie V2**, en Crédits **versés** sur 60 minutes glissantes, pour tout le casino. Il est atteint à 14 000 bruts.
  - Seul un **plafond propre à la table** (P5, P6) tient la cible de 6 500. Il n'est pas décidé.
- **Coût pour les joueurs honnêtes (P1).** Deux amis en duel : 0,3 % de perte au plus. Habitués : 2,9 %. Expérimenté contre débutants : 5,2 à 10,9 % la première heure. Cas extrême d'un expert adapté contre un joueur qui clique au hasard : 72 %.
- **Déplacements.** Si les compteurs suivent le joueur, changer de table ou de serveur ne rapporte rien. S'ils restent dans la mémoire du serveur, la protection est annulée (7 500 à 19 800 bruts par heure).

### Campagne

| Mesure | Résultat simulé | Lecture selon le protocole |
|---|---|---|
| Habileté, indicateur d'origine (H5 contre H1, duel) | 50,8 % ± 0,7 | Zone de rejet (cible 62 à 75) |
| Habileté avec H5s contre H1 | 66,5 % ; mais 26,0 % contre un joueur au hasard | Dans la cible, instrument discutable |
| Joueur attentif contre un débutant | ~~59,9 % dès une partie ; 69,6 % après cinq~~ **Corrigé le 18/12/2026 (K-68)** : ces deux chiffres venaient de deux profils. À profil constant : H6, 48,8 % à la première partie puis 69,6 % aux parties 6 à 10 ; H6r, 59,7 % puis 71,5 % | — |
| Sièges entre joueurs identiques | H5s : 0,58 / 1,55 / 2,99 points | Indéterminé à 4 (cible 1,5 ; rejet 3) |
| Débutant prudent parmi des experts | 43,7 / 23,2 / 14,0 % | — |
| Stratégie dominante | Aucune ; « bluffer et défier toujours » rentable tant que la table ne défie pas (57,6 % à 3) | — |
| Entente à 3, part de l'inconnu | 44 % de sa part équitable (61 % à joueurs égaux) | Zone de rejet (lecture littérale) |
| Égalités, mort subite A | 7,6 / 11,3 / 12,3 % | Dans la cible |
| Parties nulles (personne n'a marqué) | 4,5 / 0,8 / 0,2 % | Ni vainqueur ni récompense |
| Durée moyenne, rythme typique | 108 / 154 / 197 s | Dans la cible |
| Crédits bruts par heure, rythme typique | 1 853 à 3 206 (débutant à expérimenté) | Sous la cible |
| Expert adapté, rythme rapide | 6 526 (3 joueurs), 7 354 (4 joueurs) | Dépasse 6 500 sans tricher |
| Exclusion d'un joueur honnête (10 % de décisions manquées) | 2,0 % avec 3 cumulées ; 5,4 % avec la règle inscrite en D-90 | — |
| Joker de défi à 3 | Utile contre une paire seulement (44 → 53 %) | — |

## 4. Points soumis à l'arbitrage du propriétaire 🔒

Aucun n'est tranché. Détail, options et recommandations (non validées) : section « Ce qui demande votre arbitrage » du rapport.

| Point | Question |
|---|---|
| A | La cible de 6 500 Crédits bruts par heure est-elle un repère d'équilibrage ou un plafond réel ? Seul un plafond de table la garantit |
| B | Exclusion pour inactivité : la règle inscrite en D-90 (« 2 consécutives ou 3 cumulées ») ou l'hypothèse de travail (« 3 cumulées ») ? Q-13 se règle en même temps. ✅ **Tranché le 18/12/2026 (D-105)** : 3 cumulées par partie, compteur commun |
| C | Comment mesurer l'habileté : remplacer H5 par H5s, ou garder l'indicateur d'origine et mesurer l'adaptation ? ✅ **Tranché le 18/12/2026 (D-107)** : H6r indicateur principal d'adaptation, H5 critère historique |
| D | Finaliste absent pendant la mort subite, et lecture « avance stricte » du dernier finaliste. ✅ **Tranché le 18/12/2026 (D-108)** |
| E | La série personnelle (D-88) peut-elle donner une récompense, alors qu'elle se nourrit contre un complice (59 victoires de suite en une heure) ? ✅ **Non (D-109)** : affichage seulement |
| F | Faux positif d'O4r contre un adversaire très faible : message au joueur, seuil, ou rien. ✅ **Tranché le 18/12/2026 (D-110)** : pertes extrêmes non acceptées comme définitives, messages neutres, montants provisoires |
| G | Écart entre sièges à 4 joueurs (jusqu'à 2,99 points) : accepté ou à traiter. ✅ **Accepté pour le prototype (D-111)**, écart connu, à vérifier avec de vrais joueurs |
| H | Q-14 : relecture de D-82 à D-98 ; statut de D-86 (C5 provisoire dans son ensemble). ✅ **Tranché le 18/12/2026 (D-112)** ; contradictions signalées en Q-26 |
| I | Stockage des compteurs de protection : avec le joueur, pas dans la mémoire du serveur (autorisation séparée). ✅ **Principe tranché le 18/12/2026 (D-113)** ; étude en B3 |
| J | Joker de défi à 3 joueurs : maquette seulement, ou abandon. ✅ **Maquette à 3 joueurs, désactivé par défaut (D-114)** |

## 5. Les neuf arbitrages : recommandations, non validées 💡

| N° | Arbitrage | Recommandation de l'étude |
|---|---|---|
| 1 | Mort subite | Garder A, sous réserve du point D |
| 2 | Exclusion | Retenir 3 cumulées, ce qui modifie D-90 |
| 3 | Protections économiques | Retenir P1 comme correction minimale ; arbitrer le plafond de table |
| 4 | Victoires réduites | Retenir le principe ; missions non simulées |
| 5 | Joker de défi | Maquette seulement, désactivé par défaut |
| 6 | Mesure de l'habileté | Ne pas remplacer H5 par H5s ; mesurer l'adaptation |
| 7 | Grille de Crédits | Garder 150 / 340 / 600 provisoirement, jusqu'à B7 |
| 8 | Identifiant de partie | Retenir le principe ; stockage sur autorisation |
| 9 | Écarts résiduels | Les inscrire comme écarts connus, pas comme points acquis |

Les décisions N2, N3, N5, N7 et N8 de B0 restent ouvertes ; l'étude n'en tranche aucune. **18/12/2026** : elles sont présentées ensemble au propriétaire, avec les dix règles de clôture et une organisation de B2 à B7 : [[Table de bluff - Dernières décisions et organisation de B2 à B7 (proposition)]].

## 6. Testé, simulé, non vérifié

- ✅ **Testé automatiquement** (moteur de simulation seulement) : 45 contrôles K-65 et 38 contrôles K-64, relancés en fin d'intervention ; archive extraite dans un dossier vide, empreintes identiques, rapport reconstruit à l'identique.
- 🧮 **Simulé** : toutes les parts de victoire, égalités, ententes, protections, durées et gains par heure. Joueurs à règles simples (profils H0 à H6), durées issues d'un modèle repris de B1 bis sans changement.
- ⚠️ **Non vérifié** :
  - aucune vraie partie, aucune durée chronométrée, aucun essai dans Studio ;
  - le comportement réel des débutants (leur taux de défi est l'inconnue qui pèse le plus) ;
  - les missions, le bonus du jour et la série globale sur 24 heures ;
  - la suspension de reconnexion de D-93 ;
  - le moteur du jeu, qui n'existe pas : il devra réussir les mêmes contrôles en B4.

## 7. Ce qui reste avant B2

> [!note] ⏸️ Point de reprise (17/12/2026)
> Bilan remis au propriétaire, qui a demandé une pause avant de répondre. **Rien n'est validé.** À la reprise : sa réponse sur l'étude (étape 1 ci-dessous), puis les points A à J **un par un**, en commençant par A. Aucun calcul n'est en cours ni à refaire.

> [!note] Suite du 18/12/2026
> Le propriétaire a répondu : nom « B1 ter » et corrections de K-64 et K-65 **conservés** (D-101). Il a ensuite demandé des vérifications ciblées après une contre-vérification indépendante (D-102) : voir [[Table de bluff - B1 quater (contre-vérification et corrections)]]. Le **point A** lui est présenté en premier.

1. ~~**Validation de cette étude par le propriétaire**, y compris le nom « B1 ter » et les corrections de K-64 et K-65.~~ ✅ Nom et corrections conservés (D-101) ; le reste n'est pas validé.
2. Arbitrage des points A à J, puis des neuf arbitrages, **un par un**, en commençant par A, avec les mesures complémentaires de B1 quater.
3. Décisions de B0 encore ouvertes : N2, N3, N5, N7, N8, et questions R1 à R6.
4. Accord explicite pour B2.
