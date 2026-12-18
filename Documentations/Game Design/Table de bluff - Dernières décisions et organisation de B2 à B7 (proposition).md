---
type: game-design
statut: propose
maj: 2026-12-19
source: message du propriétaire du 18/12/2026 (D-107 à D-115) ; B0-02, B0-07, B0-12 ; B1-01 § 6 ; B1-03 ; notes B1 ter et B1 quater ; Décisions validées D-82 à D-106
tags: [grand-casino, game-design, systeme/cartes, multijoueur, decisions, statut/propose]
---

# Table de bluff — Dernières décisions et organisation de B2 à B7 (proposition)

Retour : [[Feuille de route]] · [[Décisions validées]] (D-107 à D-120) · [[Questions ouvertes]] (Q-12, Q-22, Q-26) · [[Table de bluff - B1 quater (contre-vérification et corrections)]].

> [!caution] ~~Proposition — rien n'est validé dans cette note~~ Proposition du 18/12/2026, tranchée le même jour (D-116 à D-120)
> - ✅ **Réponse du propriétaire (18/12/2026)** : N2, N3, N5, N7 et N8 validés (D-116) ; contradictions de Q-26 tranchées (D-117) ; recommandations des dix règles validées, avec une exception pour la règle 3 (D-118) ; autres points (D-119) ; organisation accélérée validée, B2 et B3 autorisés (D-120).
> - ⚠️ **Deux écarts avec les recommandations ci-dessous** : pour la deuxième table, un personnage distinct et non Victoria répétée (R1) ; pour la règle 3, l'annonce est neutralisée au lieu d'un « Croire » automatique. Le texte ci-dessous reste l'**historique de la proposition** ; ce qui fait foi : [[Décisions validées]] et [[B2-01 Règles consolidées et cas particuliers]].
> - Suite : [[Table de bluff - B2 et B3 (dossier commun)]] (B2 et B3 faits le 19/12/2026, validation attendue).
> - Rédigée le 18/12/2026 à la demande du propriétaire (D-115) : « Présente-moi maintenant les cinq dernières décisions N2, N3, N5, N7 et N8 dans un seul message », les dix règles de clôture « dans un format synthétique », puis « une proposition d'organisation ».
> - Les recommandations (💡) attendent sa réponse. ~~**B2 n'est pas commencé.**~~ Rien n'a été fait dans Roblox Studio, ni dans les scripts du jeu, ni dans les profils.
> - Aucune nouvelle simulation n'a été lancée : les chiffres viennent de B0, B1 ter et B1 quater.

## 1. Ce que le propriétaire a tranché le 18/12/2026 ✅

| Point | Décision | Réf. |
|---|---|---|
| C | H6r, parties 6 à 10, indicateur principal d'adaptation (62 à 75 %) ; H5 critère historique visible ; H5s profil de comparaison ; première partie suivie ; garde-fou de 55 % à vérifier ; résultats présentés séparément ; habileté face à de nouveaux adversaires à mesurer | D-107 (actualise D-98) |
| D | Mort subite A, finalistes seulement, suspension dans le budget de C12, gel au dernier coup résolu, avance stricte sinon sa seule part de partage, aucun ordinateur | D-108 |
| E | Série personnelle : affichage seulement | D-109 |
| F | D-104 conservée ; franchise de 3 000 et plafond de 6 500 hypothèses privilégiées ; aucun montant figé ; pertes extrêmes des honnêtes non acceptées ; messages neutres | D-110 |
| G | Rotation acceptée pour le prototype ; écarts connus conservés ; vérification avec de vrais joueurs | D-111 |
| H | Orientations de D-82 à D-98 confirmées ; T1 à T4 et T6 validés comme principes ; T5 et montants provisoires | D-112 |
| I | Protections qui suivent le joueur ; identifiant unique de partie ; reprise après panne ; étude en B3 ; profils inchangés | D-113 |
| J | Joker de défi : maquette à 3 joueurs, désactivé par défaut | D-114 |

## 2. Les cinq décisions de B0 encore ouvertes 💡

### N2 — Application du plan d'accès (lot A1)

- **Recommandation** : la marque `libre = true` dans `CasinoConfig.ZONES` ([[B0-02 Accès aux étages]]), en lot séparé, **réalisé avant les premiers essais avec de vrais joueurs**, pas forcément avant B2. On garde les barrières des étages 1 à 3 (elles s'ouvrent seules) et la mission « Visiter 3 zones ».
- **Avantages** : réversible (on retire la marque) ; rien n'est écrit dans les profils ; aucune annonce « zone débloquée ».
- **Conséquences** : cinq scripts modifiés après archivage (`CasinoConfig`, `Zones`, `AscenseursCabines`, `ClientZones`, `ClientAscenseursCabines`) ; essais avec un profil isolé de niveau 1 ; la progression perd trois « portes » (niveaux 2, 10 et 35). **Sans A1, un joueur de niveau inférieur à 10 ne peut pas monter au 2e étage** : la table ne serait essayée que par des profils avancés. L'autorisation technique séparée reste nécessaire.
- Écartée : `niveau = 1`, irréversible pour les profils.

### N3 — Neon District et The Vault

- **Recommandation** : inchangés (niveaux 20 et 25).
- **Avantages** : ce sont des ailes, pas des étages ; D-81 et D-99 ne les citent pas ; ils gardent deux objectifs de progression au moment où les étages en perdent trois.
- **Conséquences** : aucune modification. D'après B0-02 (non relu dans Studio aujourd'hui), le coffre quotidien du Vault dépend du niveau 25 : ouvrir le Vault plus tôt toucherait une source de Crédits, donc l'Économie V2.

### N5 — Nombre de tables et placement (avec R1 et R2)

- **Chiffres du modèle de B0** (pas des mesures) : une table saturée plafonne vers 20 parties par heure ; le placement « tables occupées d'abord » double ou triple les parties de 10 à 40 joueurs ; trop de tables dispersent les joueurs.
- **Recommandation** :
  - **une seule table au premier jalon jouable** ;
  - **deux tables avant la publication**, puis jusqu'à quatre selon la fréquentation réellement mesurée ;
  - placement « tables occupées d'abord », avec les notifications déjà validées (D-84) ;
  - emplacements dessinés dès B5 dans le salon des cartes (D-83). Leur nombre dépend du relevé du salon, qui accueille aussi le Contrat secret.
- **R1, qui tient plusieurs tables ?** Une seule table au premier jalon : la question ne bloque rien. Pour la deuxième, trois possibilités :
  - a) Victoria à chaque table (même personnage répété) ;
  - b) Victoria à la table d'honneur, les autres tables tenues par un croupier de la maison sans prénom ;
  - c) une seule maîtresse de jeu pour toutes les tables.

  Recommandation : a) à titre provisoire, à juger sur captures en B5. b) modifierait D-92.
- **Avantages** : premier jalon plus rapide ; pas de dispersion ; le moteur gère de toute façon plusieurs tables.
- **Conséquences** : avec une seule table, la file d'attente se forme dès 40 joueurs intéressés. D'où la deuxième table avant la publication.

### N7 — Effets de victoire en vente (R4)

- **Recommandation** : **aucun effet en vente dans la première version.**
  - Un effet de victoire sobre, le même pour tous, pendant la révélation finale.
  - Les effets personnalisés (gagnés par la progression, ou vendus dans la boutique, jamais à la table) seront étudiés après B7, avec la rénovation de la boutique (M5).
- **Avantages** :
  - rien à vendre, donc rien de plus à vérifier pour la conformité ;
  - aucune nouvelle dépense de Crédits, donc l'Économie V2 ne bouge pas ;
  - B5 et B6 vont plus vite.
- **Conséquences** : aucun revenu lié à la table au lancement. La révélation garde un emplacement « effet de victoire » pour ajouter des effets plus tard. Rappel de D-89 : un effet ne doit jamais trahir un bluff accepté, donc il n'apparaît qu'à la révélation finale et dure le même temps pour tous.

### N8 — Vocabulaire (R5)

- **Recommandation** : fixer dès maintenant un **lexique de travail**, qui sera validé avec les maquettes de B2.

| À employer | À éviter |
|---|---|
| annoncer ; « Je te crois » ; « Tu bluffes ! » | miser, mise, parier, pari |
| point public, point secret, tour, révélation | pot, jetons, cagnotte, jackpot, gros lot |
| récompense de victoire, Crédits, revanche | banque, tapis, relancer, se coucher |
| Victoria — Maîtresse de jeu ; place, spectateur | « croupier » pour Victoria ; « gains » pour les Crédits |

- **Avantages** : les maquettes sont écrites une seule fois avec les mots définitifs ; le pré-examen de conformité (D-98) est plus simple.
- **Conséquences** : tous les textes (table, totem, tutoriel, bulles de Victoria) sortent d'un seul module de textes. Le nom interne `TablesCroupier` ne s'affiche jamais. Le nom public du jeu reste à choisir en B2 (« Bluff » en attendant).

### Questions R encore ouvertes

| Question | État |
|---|---|
| R1, R2 | Avec N5 ci-dessus |
| R3 (délais) | Réglée à titre provisoire par D-105 : 15 s, 10 s, prolongation de 10 s |
| R4, R5 | N7 et N8 |
| R6 (clic au hasard assez puni ?) | 💡 À rattacher au garde-fou de D-107 (aucun style fixe au-dessus de 55 % contre un joueur attentif) et aux essais réels. Le joueur attentif bat le hasard de 69 à 75 % dès la première partie (B1 ter) |

## 3. Les dix règles de clôture (Q-22)

| N° | Règle | Lecture simulée | État | Recommandation 💡 |
|---|---|---|---|---|
| 1 | Seuils d'admissibilité | 1 action manuelle ; 50 % des occasions offertes ; 2 tours complets | Ouverte | Retenir ces trois seuils, à titre provisoire |
| 2 | XP du joueur honnête resté seul avant 2 tours complets | Aucune XP | Ouverte | ⚠️ **Changer** : XP de participation au prorata des tours joués, sans Crédits ni victoire, résultat neutre pour les séries. La lecture simulée heurte D-90 (« un joueur ne perd jamais son admissibilité à cause de l'inactivité d'un autre ») |
| 3 | Remplaçant lui-même déconnecté | « Croire » tout de suite, personne n'est compté | Ouverte | Retenir (cohérent avec D-105) |
| 4 | En duel : « croire pour un absent » ou suspension | Suspension d'abord | Ouverte | Retenir (cohérent avec D-93) |
| 5 | Quand la décision passe au remplaçant | À la fin du délai de l'absent ; le remplaçant a ensuite un délai entier | Ouverte | Retenir pour B4 ; revoir aux essais si l'attente paraît longue |
| 6 | Suspension en mort subite : finalistes ou table | Finalistes | ✅ D-108 | — |
| 7 | Coupures en relais, limite de 30 s par interruption | Partie close (5 parties sur 3 000) | Ouverte | Retenir : clôture propre, à observer aux essais |
| 8 | Seul présent mené par un absent | Pas de victoire sans avance stricte | ✅ D-108 | — |
| 9 | Nature d'un départ et protection des 24 h | Donnée d'entrée de la clôture | Ouverte | Retenir : « Quitter » confirmé = départ volontaire ; perte de connexion non récupérée = déconnexion ; le compteur de 24 h suit le joueur (D-113, B3) |
| 10 | Le palier 2a vaut-il pour les exclusions | Oui | Ouverte | Retenir : l'exclu compte comme un départ pour les autres (palier T5, provisoire) |

## 4. Contradictions et points non écrits (point H, Q-26) 💡

Signalés comme le demande D-112 ; **aucun n'est interprété dans les décisions**.

| N° | Constat | Recommandation |
|---|---|---|
| 1 | D-98 n'adopte une variante que si elle « passe tous les seuils décisifs ». Si H5 reste décisif, la règle de référence échoue elle-même (50,8 %) et aucune variante ne peut être adoptée | H5 devient un **repère historique non décisif** ; le seuil décisif d'habileté est celui de H6r |
| 2 | D-87 : « l'XP de victoire est proportionnelle aux Crédits versés ». Lue en général, elle ferait aussi baisser l'XP avec le plafond (D-104) et la réduction O4r | L'XP de victoire suit O4r (abus), mais pas le plafond (volume honnête), pour que jouer après le plafond garde un sens. À trancher dans l'étude Q-25 |
| 3 | D-92 (un maître de jeu par jeu, seule Victoria développée) et plusieurs tables | Voir N5, R1 |
| 4 | D-93 (reconnexion sur le même serveur seulement) et D-113 (protections qui suivent le joueur entre les serveurs) | Pas de contradiction si on l'écrit : le **siège** reste lié au serveur ; les **compteurs** (plafond, O4r, registre de 24 h, déconnexions, identifiant de partie) suivent le joueur partout |
| 5 | D-107 : aucune cible chiffrée pour la première partie | Suivi sans seuil jusqu'aux essais réels |

Contrainte à respecter en B2 : le rendement et l'avertissement de plafond (D-104) ne changent jamais pendant une partie, seulement entre deux parties, pour ne rien trahir (D-89).

## 5. Petits restes hors des points N 💡

Aucun ne bloque B2 à B6, car les récompenses ne seront branchées qu'en B7 (§ 6).

| Reste | Recommandation |
|---|---|
| Arbitrage 4 : victoires réduites par O4r ou par le plafond | Reprendre le choix de travail du propriétaire : neutres pour les missions, le bonus du jour et les séries ; séries du gagnant conservées |
| Entente à 3 (44 % de la part équitable) | Écart connu, comme les sièges (D-111) ; à mesurer avec de vrais joueurs |
| Critère « 1,25 fois le jeu légitime » en duel et à 3 (Q-23) | Non exigé pour la première version ; à revoir avec les essais (PT gardée comme variante) |
| Effets du plafond sur l'XP, les missions, les séries, les compagnons (Q-25) | Étude écrite dans la spécification de B2, sans modification technique |
| Montants (arbitrage 7) | Provisoires jusqu'à B7 (D-112) |

## 6. Organisation proposée pour B2 à B7 💡

### Principes

1. **Jouable d'abord, récompenses ensuite.**
   - De B4 à B6, la table fonctionne **sans aucun versement** : ni Crédits, ni XP, ni statistiques.
   - Profils, `Statistiques`, `MemoryStore`, plafond et identifiant de partie arrivent en B7.
   - Conséquence : B4 à B6 ne demandent aucune autorisation sur les profils, et ne font courir aucun risque aux données.
2. **Aucune nouvelle campagne** (D-115).
   - Le simulateur sert d'**arbitre** au moteur du jeu.
   - On en exporte un jeu de parties de référence (graines, actions, résultats attendus) que le moteur Luau devra reproduire à l'identique. On y ajoute les cas des contrôles K-65, K-66 et K-67.
   - C'est un export de cas, pas une campagne.
3. **Un contrat entre le décor et le moteur**, écrit en B3.
   - Il fixe les points d'attache nommés : places 1 à 4, emplacements des cartes, pile, Victoria, caméra.
   - Ce contrat permet de construire le décor pendant que le moteur avance, sans reprise.
4. **Moins d'arrêts, mais des arrêts nets.**
   - Une validation à chaque jalon. Entre deux jalons, Claude avance seul, comme pour les ascenseurs (J2).
   - Les autorisations techniques sont demandées **groupées**, une seule fois, en B3.

### Les étapes

| Étape | Contenu | Validation |
|---|---|---|
| 0 | Réponses aux points N, aux dix règles, à Q-26 et aux restes | Ce message |
| B2 + B3 (un seul dossier) | Règle du jeu définitive (une page pour le joueur, une règle de référence) ; dix règles de clôture écrites ; états de la table ; lexique ; maquettes HTML mises à jour depuis celles de B0, pour les écrans clés (attente, annonce, décision, indicateurs d'inactivité, révélation, résultats, téléphone, manette) ; pré-examen de conformité ; architecture (`TablesCroupier` : règles pures, serveur, client), échanges client-serveur et règle anti-fuite (D-96) ; contrat décor-moteur ; plan de tests ; étude du stockage (D-113, sur papier) ; liste groupée des autorisations | Une validation |
| B4 ∥ B5 (en parallèle) | **Moteur** : nouveaux modules en `--!strict`, serveur seul maître, parties de référence rejouées dans Studio, profils isolés, aucune récompense. **Décor** : relevé du salon des cartes ; rangement des 4 tables solo dans `ServerStorage` (🔒) ; table Art déco, sièges, cartes, éclairage `LumiereCasino` ; Victoria provisoire, puis propositions visuelles (aucun achat ni téléversement sans accord) | — |
| **Jalon 1 : première table jouable dans le casino** | Moteur, table et décor presque définitifs, interface simple mais complète, une seule table, sans récompense. Captures, essais à 2-4 clients dans Studio | Une validation |
| B6 | Interfaces Art déco (D-105 compris), Victoria animée, sons, vignettes « Comment jouer ? », téléphone, tablette, manette | — |
| **Jalon 2 : table aboutie** | Captures avant/après, essais sur appareils simulés | Une validation |
| B7 + A1 | Récompenses, plafond, identifiant de partie, stockages, accès des étages, deuxième table | Autorisations séparées |
| Jalon 3 : prête pour les essais réels | Essais avec de vrais joueurs ; [[Checklist avant publication]] | Une validation |

Le tutoriel 3D, l'entraînement contre Victoria (D-84, D-95) et le totem dynamique (D-91) viennent **après le jalon 2**. Ils ne sont pas nécessaires pour voir une première table aboutie.

### Ce que « en parallèle » veut dire

- Claude alterne le moteur et le décor dans les mêmes séances. Un seul outil pilote Studio à la fois (CLAUDE.md, § 5).
- Le décor ne dépend que du contrat de B3. Le moteur ne dépend que des règles de B2.
- **Risques** :
  - le salon pourrait être trop petit pour le nombre d'emplacements voulu (relevé au début de B5) ;
  - l'apparence de Victoria peut demander plusieurs essais (d'où une Victoria provisoire au jalon 1) ;
  - un vrai essai à plusieurs clients demande l'intervention du propriétaire (comme K-56).

### Autorisations à demander en une fois en B3 (rien n'est demandé aujourd'hui)

| Autorisation | Pourquoi |
|---|---|
| Créer de nouveaux modules et scripts `TablesCroupier`, sans toucher aux anciens jeux | Moteur (B4) |
| Construire dans le salon des cartes et ranger ses 4 tables solo dans `ServerStorage` | Décor (B5, D-83) |
| Créer Victoria à partir d'un avatar R15 ; téléversements éventuels sur liste fermée | Décor (D-92) |
| Activer `ModeTestStudio` pendant les essais seulement | Tests (règle du projet) |
| Plus tard, séparément : profils, `Statistiques`, `MemoryStore`, totem, accès A1 | B7 |

En B3, les choix techniques suivront les pratiques Roblox actuelles, à vérifier à ce moment-là : système d'actions d'entrée (`InputAction`) pour clavier, manette et toucher ; `PreferredInput` pour les invites ; nouvelle API audio ; attente du chargement des joueurs avant de lancer une partie.
