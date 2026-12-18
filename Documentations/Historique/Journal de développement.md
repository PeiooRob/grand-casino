---
type: historique
statut: verifie
maj: 2026-12-19
source: NOTES_IdeesFutures, DOC_ dans Studio, noms des archives, dates des fichiers de travail et des captures (22/11 → 01/12/2026), résumé de conversation
tags: [grand-casino, historique]
---

# Journal de développement

Retour : [[Accueil]] · Versions : [[Versions et sauvegardes]].

> [!warning] Fiabilité des dates
> - Les **dates** du 22/11 au 01/12/2026 viennent des notes datées dans Studio et des horodatages des fichiers et captures de travail : ✅.
> - Les **heures** viennent des mêmes journaux. Elles sont indicatives : ⚠️.
> - Tout ce qui précède le 22/11/2026 est **sans date connue** : l'ordre est reconstitué d'après les noms d'étapes et d'archives (⚠️).

**Ajouter les nouvelles entrées en haut de la section la plus récente.**

---

## Décembre 2026

### 18 et 19/12/2026 — Table de bluff : D-116 à D-120, lots B2 et B3 faits dans un dossier commun (PC, conception et documentation seulement)
- **Décisions inscrites mot pour mot** : D-116 (N2, N3, N5, N7, N8 ; maîtres de jeu), D-117 (contradictions de Q-26), D-118 (dix règles de clôture, règles 2 et 3 changées), D-119 (autres décisions), D-120 (organisation accélérée, autorisation de B2 et B3). D-87, D-90, D-92, D-93 et D-98 annotées.
- **B2** (huit notes) : règles consolidées et cas particuliers ; interfaces ; direction artistique ; signalétique ; lexique et noms publics ; pré-examen de conformité ; proposition pour Q-25 ; différences avec le simulateur et tests ciblés. Maquettes interactives `Assets/UI/Table de bluff/maquettes-B2/` : 32 écrans, quatre appareils, une partie jouable de démonstration, quatre planches de propositions (maîtres de jeu, table et cartes, salon, signalétique).
- **B3** (six notes) : architecture du moteur `TablesCroupier` ; confidentialité, réseau et protections ; déconnexions, erreurs et restauration ; contrat entre le décor et le moteur ; performances, modules et exports ; autorisations nécessaires.
- **Synthèse** : [[Table de bluff - B2 et B3 (dossier commun)]] et [[B2-B3 Décisions restantes]] (V1 à V6, R1 à R8, A1 à A7).
- **Archive** `Grand-Casino-Bluff-B2-B3.zip` sur le bureau du PC, fabriquée par `Tests/Table de bluff/B2-B3/construire_dossier_b2_b3.py` (convertisseur de B0 réutilisé sans modification) ; vérifiée après extraction : 33 fichiers identiques, 24 pages, 350 liens, aucune ressource en ligne, aucune donnée personnelle.
- **Contrôles des maquettes**, hors de Roblox : 128 combinaisons écran × appareil sans erreur ni débordement ; 300 parties automatiques sans incohérence de règle. Détail : [[Registre des tests]].
- **Conformité** : page « content ratings » du Creator Hub relue le 18/12/2026 ; page du centre d'aide inaccessible (403), non lue.
- Questions closes : Q-12, Q-20, Q-22, Q-23, Q-26 ; Q-11 et Q-25 complétées (la proposition pour Q-25 n'est pas validée) ; Q-27 ouverte (choix restants).
- **Documentation réparée** : un lien vers la note des dernières décisions manquait à cinq endroits de `Accueil.md` et de `CLAUDE.md` (fragments « puis , puis », « · ** · »).
- **Non fait** : rien dans Roblox Studio, aucun script du jeu, aucun profil, aucune simulation, aucun achat ni téléversement, aucune publication, aucun commit ; B4 et B5 non commencés ; Graphify non relancé ; `Scripts/` et les dossiers `B0/`, `B1/`, `B1 ter/`, `B1 quater/` inchangés.
- **Pause demandée par le propriétaire le 19/12/2026**, après la remise du bilan (« sauvegarde on continue plus tard ») : **aucune réponse encore** sur la validation de B2 et B3, sur les choix V1 à V6 et R1 à R8, ni sur l'autorisation de B4 et B5. Reprise : [[Table de bluff - B2 et B3 (dossier commun)]] et [[B2-B3 Décisions restantes]].

### 18/12/2026 — Table de bluff : points C à J tranchés (D-107 à D-114), dernières décisions et organisation de B2 à B7 présentées (PC, documentation seulement)
- **Bilan d'intégration de B1 quater validé** (D-106 annotée).
- **Points C à J** inscrits mot pour mot : D-107 (habileté ; **D-98 actualisée** : H6r indicateur principal d'adaptation, H5 critère historique), D-108 (mort subite A, finalistes, avance stricte), D-109 (série personnelle en affichage), D-110 (protection économique, montants provisoires), D-111 (sièges), D-112 (D-82 à D-98 confirmées, T1 à T4 et T6 validés), D-113 (stockage, B3), D-114 (joker). D-86, D-87, D-88 et D-97 annotées. **D-115** : accélérer vers une première table jouable, sans nouvelle grande campagne.
- **Contradictions signalées sans interprétation** (demande du point H) : Q-26 (H5 et règle d'adoption de D-98 ; XP de victoire de D-87 et plafond ; Victoria et plusieurs tables ; siège et compteurs entre serveurs ; première partie sans cible).
- **Présentés au propriétaire** : N2, N3, N5, N7, N8 avec recommandations ; les dix règles de clôture (n° 6 et n° 8 tranchées par D-108 ; changement recommandé pour la n° 2) ; organisation de B2 à B7 (B2 et B3 en un dossier, moteur et décor en parallèle, récompenses en B7, parties de référence exportées du simulateur) : nouvelle note [[Table de bluff - Dernières décisions et organisation de B2 à B7 (proposition)]].
- Questions closes : Q-14, Q-17, Q-18, Q-19 ; Q-11, Q-12, Q-20 à Q-23, Q-25 complétées ; Q-26 ouverte.
- **Non fait** : aucun calcul, aucune simulation, rien dans Studio, aucun script du jeu ni profil, B2 non commencé, aucun commit.

### 18/12/2026 — Table de bluff : point B tranché (D-105), B1 quater intégré au dépôt (D-106), point C présenté (PC, simulations et documentation seulement)
- **Point B (D-105)** : exclusion à la 3e expiration cumulée par partie ; exclusion après 2 consécutives supprimée (D-90 modifiée) ; compteur commun (Q-13 tranchée) ; remplaçant compté dans son propre compteur ; conséquences et interface B2 (trois indicateurs Art déco, deux avertissements) inscrites ; délais provisoires. Q-16 tranchée.
- **Intégration de B1 quater (D-106)** : `Tests/Table de bluff/B1 quater/` (55 fichiers, 2,08 Mo) ; nouveau module `chemins.py` (dépôt : B1 ter lu dans le dossier voisin ; archive du bureau : copies locales) ; mentions de statut actualisées, rapport reconstruit avec un encadré « Statut depuis la remise » ; `outils_empreintes.py` contrôle aussi les 1 194 fichiers de B1 ter relus.
- **Vérifié** : 173 contrôles sur 173 dans le dépôt et dans une copie déplacée ; contre-vérification 3/3, 33/33, 27/27 ; résultats identiques au bureau hors durées ; aucune ouverture de fichier hors de l'arborescence, casse exacte ; B0, B1, B1 ter, `Scripts/` et archive du bureau inchangés ; confidentialité : 0 occurrence. Non vérifié : essai sur un Mac.
- `.gitignore` (cache et essai court de B1 quater) et `.graphifyignore` (journaux, rapport HTML et source, fichiers bruts de la contre-vérification, empreintes) complétés.
- **Point C présenté** (mesure de l'habileté, Q-17), à partir des mesures existantes ; aucun calcul nouveau.
- Notes mises à jour : décisions (D-90 annotée, D-103 annotée, D-105, D-106), questions ouvertes (Q-13, Q-16, Q-24 closes ; ligne Q-23/Q-24 séparée), problèmes connus (K-67), Kanban, registre des tests, B1-01, B1-03, note B1 ter, note B1 quater (§ 12, § 13), feuille de route, Accueil, CLAUDE.md.
- **Non fait, sur consigne** : campagne complète, Studio, scripts du jeu, profils, Économie V2, B2. Aucun commit, aucun téléversement, Graphify non relancé.

### 18/12/2026 — Table de bluff : B1 quater validé, point A tranché (D-103, D-104), point B présenté (PC, documentation seulement)
- **Décisions du propriétaire** : nom « B1 quater » et corrections de K-66 et K-67 dans le simulateur **conservés** (D-103) ; **point A** : plafond réel de 6 500 Crédits bruts par compte sur 60 minutes glissantes, commun aux tables de bluff, montant provisoire ; variante « franchise de 3 000 » retenue comme hypothèse privilégiée ; sous-plafonds non validés ; huit exigences pour l'expérience du joueur (D-104).
- **Intégration de B1 quater au dépôt** : solution proposée (fichiers propres seulement, environ 55 fichiers et 2,1 Mo ; le reste est lu dans `B1 ter/`, où il existe déjà à l'identique : 844 fichiers vérifiés par empreinte). **Non réalisée**, sur consigne.
- **Point B présenté** (exclusion pour inactivité), à partir des mesures de B1 ter et de B1 quater ; aucun nouveau calcul.
- Notes mises à jour : décisions, problèmes connus, questions ouvertes (Q-15 tranchée, Q-25 ouverte), Kanban, idées, feuille de route, note B1 quater, Accueil, CLAUDE.md.
- **Non fait, sur consigne** : intégration au dépôt, toute modification technique (profils, Économie V2), campagne de simulations, B2, Studio. Aucun commit, aucun téléversement, Graphify non relancé.

### 18/12/2026 — Table de bluff : contre-vérification de B1 ter, corrections ciblées et nouvelle comparaison économique (D-101, D-102, étude « B1 quater »), sans modification du jeu (PC)
- **Contexte** : le propriétaire a fait contre-vérifier l'étude B1 ter par ChatGPT (dossier `Grand-Casino-Verification-B1-ter` sur le bureau du PC). Deux nouveaux problèmes relevés, une variante économique proposée.
- **Décisions du propriétaire** : le nom « B1 ter » et les corrections de K-64 et K-65 dans le simulateur sont **conservés** (D-101) ; vérifications et corrections ciblées autorisées dans une copie de travail **indépendante du dépôt** (D-102). Aucun arbitrage A à J n'est validé.
- **Vérifié avant d'agir** : `main` local, `origin/main` et dépôt distant sur le même commit `cceeb29` ; dépôt propre.
- **Copie de travail hors du dépôt** : dossier `Grand-Casino-Bluff-B1-quater` sur le bureau du PC. « B1 quater » est un **nom de travail de Claude**, non validé. `Tests/Table de bluff/B0/`, `B1/` et `B1 ter/` ne sont pas modifiés.
- **Reproduction** : les trois scripts de ChatGPT, rejoués sans changement sur les modules de B1 ter inchangés, donnent ses sorties ligne pour ligne (3 sur 3, 33 sur 33, 27 sur 27).
- **K-66 corrigé dans le simulateur** (B-102) : un joueur exclu pour inactivité ne reçoit plus ni Crédit, ni XP, ni progression ; plus de victoire automatique ni de récompense complète pour le joueur resté seul. Nouveau module de clôture ; 28 contrôles.
- **K-67 corrigé dans le simulateur** (B-103) : l'expiration d'un remplaçant est comptée, à lui seul ; exclusion au troisième délai. Couche d'essai des reconnexions (C12) ajoutée ; 38 contrôles.
- **K-68** (B-104) : indicateurs présentés séparément ; progression à profil constant (H6 : 48,8 → 69,6 % ; H6r : 59,7 → 71,5 %). Le « 59,9 % → 69,6 % » de B1 ter comparait deux profils : erreur de présentation de Claude.
- **K-69** : écart relevé par ChatGPT expliqué (un fichier de résultats de B1 ter écrit avant la dernière retouche du moteur ; 49 valeurs, un scénario, 0,36 % au plus). Fichier historique non modifié.
- **Contrôles automatiques** : **173 sur 173**.
- **Économie** : les chiffres de ChatGPT sont retrouvés (perte du cas extrême : 71,9 % avec P6, 28,3 % avec sa variante). **Constats** : la variante aide surtout en duel ; le pire abus reste 6 500 Crédits bruts avec P6 comme avec elle ; le critère de 1,25 du protocole n'est tenu ni en duel (× 1,61) ni à trois joueurs (× 1,30). Piste supplémentaire de Claude (PT, réglée selon la taille de la table) : critère tenu partout, avec un coût mesuré. **Rien n'est validé.**
- **Campagnes de B1 ter non relancées** : résultats relus ; seuls les échantillons économiques sont régénérés avec les mêmes graines (environ une minute) ; 1 205 valeurs sur 1 254 identiques.
- **Livrables, hors du dépôt** : `Rapport-B1-quater.html` (autonome, 21 graphiques et tableaux), `RAPPORT_B1_quater.md`, `LISEZ-MOI.md`, `EMPREINTES.md`, archive `Grand-Casino-Bluff-B1-quater.zip` sur le bureau. Dans le dépôt : note [[Table de bluff - B1 quater (contre-vérification et corrections)]].
- **Contrôles de fin** : archive extraite dans un dossier vide, 897 empreintes identiques ; relance complète sans cache dans la copie extraite (173 sur 173 ; résultats économiques identiques, seules les durées diffèrent) ; 958 fichiers sans donnée personnelle ; liens internes des notes modifiées contrôlés ; `B0/`, `B1/`, `B1 ter/` et `Scripts/` sans modification.
- **Non fait, sur consigne** : B2 ; validation des points A à J ; toute réalisation technique ; relance des campagnes complètes.
- **Studio** : non ouvert. **Aucune sauvegarde de la place** (version 517 inchangée), aucun profil touché, Économie V2 inchangée, Graphify non relancé, aucun commit, aucun téléversement.
- **En attente** : le propriétaire, à qui le **point A** est présenté en premier.

### 17/12/2026 — Table de bluff : étude B1 ter, vérification approfondie et correction des simulations avant B2 (D-100), sans modification du jeu (PC)
- **Contexte** : après la deuxième sauvegarde GitHub (commit `cad8c45`), le propriétaire a autorisé sur le PC une dernière phase de vérification et de correction des simulations. Neuf points de configuration donnés comme **hypothèses de travail**, pas comme validations.
- **Vérifié avant d'agir** : `main` local et `origin/main` sur le même commit ; dépôt propre.
- **Copie de travail distincte** : `Tests/Table de bluff/B1 ter/`. Les dossiers `B0/` et `B1/` ne sont pas modifiés ; les fichiers d'origine utiles sont recopiés tels quels dans `reference/`.
- **Décisions D-82 à D-99 relues une par une** : aucune contradiction avec les mesures ; cinq décisions à préciser (D-86, D-88, D-90, D-93, D-97) ; Q-13 et Q-14 restent ouvertes. Aucune recommandation transformée en décision.
- **K-65 corrigé dans le simulateur** (B-101) : la finale est réservée aux finalistes ; 45 contrôles automatiques ; 342 études de B1 bis sur 359 identiques après correction.
- **K-64 corrigé dans le modèle économique** (B-100) : les partages sont protégés comme les victoires ; 38 contrôles automatiques. **Constat principal** : cette correction ne suffit pas à tenir la cible de 6 500 Crédits bruts par heure face à un groupe organisé ; seul un plafond propre à la table la tient. La cible (protocole, Crédits bruts, appliquée par aucun code) est distincte du plafond de 9 000 Crédits versés de l'Économie V2.
- **Nouvelle campagne** : 563 + 255 études ; seuils du protocole inchangés ; profils d'étude H6i et H6r ajoutés et signalés comme tels.
- **Livrables** : `Rapport-B1-ter.html` (autonome, 35 graphiques et tableaux), [[RAPPORT_B1_ter]], `LISEZ-MOI.md`, `EMPREINTES.md`, archive `Grand-Casino-Bluff-B1-ter.zip` sur le bureau (hors dépôt), note [[Table de bluff - B1 ter (vérification et corrections)]].
- **Relevé en relisant le rapport** : la « part de victoire » de 27,8 % d'un joueur qui ne joue jamais en duel vient de la convention de B1 bis sur les parties nulles (comptées pour moitié à chacun). Convention gardée, désormais expliquée dans le rapport, avec le taux de parties nulles (4,5 / 0,8 / 0,2 %).
- **`.graphifyignore`** : journaux, rapport HTML, gabarit et manifeste de B1 ter exclus ; les JSON l'étaient déjà. Aucune analyse lancée.
- **Non fait, sur consigne** : B2 ; validation des neuf arbitrages ; toute réalisation technique.
- **Studio** : non ouvert. **Aucune sauvegarde de la place** (version 517 inchangée), aucun profil touché, Économie V2 inchangée, Graphify non relancé, aucun commit, aucun téléversement.
- **Contrôles de fin** : archive finale (1 579 fichiers) extraite dans un dossier vide, 1 578 fichiers identiques octet par octet à ceux du dépôt, tests relancés (38 sur 38, 45 sur 45), rapport reconstruit à l'identique ; liens internes des notes modifiées contrôlés ; lignes ajoutées aux notes sans donnée personnelle ; `B0/`, `B1/` et `Scripts/` sans modification.
- **En attente** : validation du propriétaire.
- ⏸️ **Pause demandée par le propriétaire** après la remise du bilan (« on reprend plus tard »). **Rien n'est validé à ce stade.** À la reprise : sa réponse sur l'étude (nom « B1 ter », corrections de K-64 et K-65 dans les simulations), puis les points A à J présentés un par un, en commençant par A.

### 17/12/2026 — Table de bluff : intégration de B1 et B1 bis (Mac) et réconciliation avec B0 (D-99), sans modification du jeu (PC)
- **Contexte** : B0 a été fait sur le PC pendant que B1 et B1 bis se faisaient sur le Mac, hors du dépôt. Le propriétaire a d'abord demandé un audit de reprise en lecture seule, puis sauvegardé B0 (commit `7e57775`) et autorisé l'intégration et la réconciliation.
- **Vérifié avant d'agir** : `main` local, `origin/main` et GitHub sur le même commit ; dépôt propre ; aucun conflit.
- **Intégré** : `Tests/Table de bluff/B1/`, copie du dossier de reprise du Mac (783 fichiers : 776 de B1 et B1 bis, 4 de contrôle complémentaire, 3 messages), plus `LISEZ-MOI.md` et `EMPREINTES.md`. Originaux du bureau non touchés. Chemin personnel du Mac masqué dans 3 fichiers ; 780 empreintes SHA-256 identiques, 3 différences expliquées.
- **Contrôlé** sur une copie de travail hors du dépôt : 30 scripts sans erreur de syntaxe ; rapport HTML et transmission régénérés à l'identique (aux fins de ligne près) ; non-régression 2 400 sur 2 400 ; contrôle complémentaire rejoué, sortie identique. **Les études elles-mêmes n'ont pas été refaites sur le PC.**
- **Deux défauts des simulations reproduits, non corrigés sur consigne** : K-64 (les partages échappent à la protection contre les ententes) et K-65 (en mort subite, un joueur éliminé peut décider).
- **`.graphifyignore`** : résultats bruts, journaux, rapport HTML, versions intermédiaires et manifeste exclus ; rapports, transmission et notes conservés. Motifs contrôlés sans lancer d'analyse.
- **Décisions inscrites** : D-82 à D-98 (décisions prises sur le Mac, d'après la transmission) et D-99 (reprise sur le PC, confirmations et limites du propriétaire).
- **Réconciliation** : [[Table de bluff - B1 et B1 bis (simulations)]], [[B1-01 Réconciliation B0 et B1]] (18 contradictions, éléments de B0 dépassés), [[B1-02 Décisions C1 à C15 et statuts]] (définitif, provisoire, recommandé), [[B1-03 Arbitrages avant B2 et défauts des simulations]]. B0 conservé comme historique : renvois ajoutés, recommandations dépassées barrées. Numérotation des lots du Mac retenue.
- **Corrigé dans mes propres comptes rendus** : l'audit de reprise appelait « erreurs de B0 » deux règles qui venaient en fait du dossier d'instructions d'origine, et décalait d'un rang quatre numéros de maquettes ([[B1-01 Réconciliation B0 et B1]], § 8).
- **Non fait, sur consigne** : correction de K-64 et K-65 ; validation des neuf arbitrages ; lot B2.
- **Studio** : non ouvert. **Aucune sauvegarde de la place** (version 517 inchangée), aucun profil touché, Graphify non relancé, aucun commit.

### 16 et 17/12/2026 — Table de bluff : lots B1 et B1 bis, simulations (Mac, hors dépôt et hors Studio)
- Entrée écrite **sur le PC le 17/12/2026**, d'après les documents transmis par le Mac ; le PC n'a pas la conversation correspondante.
- **B1** (16/12/2026) : simulateur Python des règles, étapes 0 à 9 ; rapport [[RAPPORT_B1]].
- **B1 bis** (16 et 17/12/2026) : joueurs experts, rotation du décideur, mort subite, expirations, ententes, forfait, économie ; rapport [[RAPPORT_B1_bis]] et sa version HTML.
- **Décisions prises par le propriétaire pendant ces lots** : C1 à C15, règles du jeu et rotation, méthode ([[Transmission-C1-C15-actualise-Mac]]) ; inscrites en D-82 à D-98.
- **Simulé, jamais réel** : aucune partie entre joueurs, aucune durée mesurée, rien dans Roblox Studio.

### 16/12/2026 — Table de bluff : lot B0, dossier de conception (D-81), sans modification du jeu (PC)
- Le propriétaire **valide** la clôture du hall en version 517, les conclusions générales de l'audit, le principe de l'option B (moteur indépendant) et une **nouvelle règle d'accès** : étages 0 à 3 libres dès la première connexion, VIP et toit inchangés (conception validée, scripts inchangés jusqu'à son accord). Il autorise **B0 seulement**.
- **Fait** : [[Table de bluff - B0 (dossier de conception)]] et 13 notes `B0-01` à `B0-13` (audit technique, accès aux étages, implantation au 2e étage, exemples, équilibrage, économie, fréquentation, social, sécurité, plan technique, découpage B0-B7, décisions, conformité Roblox).
- **Simulé** (pas réel) : `Tests/Table de bluff/B0/` — 9 profils, 10 variantes de règles, 6 000 parties par cas ; sessions de 15 min à 2 h avec le rendement V2 ; affluence de 1 à 80 joueurs. Constats : l'hypothèse des 33 % ne vaut qu'à 2 joueurs ; avec les règles du dossier, le clic au hasard fait aussi bien que la moyenne ; égalités 24 à 35 %. Variante proposée : deux valeurs proposées + départage.
- **Maquettes** : `Assets/UI/Table de bluff/maquettes-B0/index.html`, 20 situations, ordinateur, téléphone, tablette, souris, tactile, manette ; 60 rendus vérifiés dans un navigateur sans interface.
- **Studio** : lecture seule (relevé du 2e étage, 8 captures caméra en mode Édition) ; **aucune modification, aucune sauvegarde nécessaire**. Aucun profil touché. Graphify non relancé.
- **Livrable** : `Grand-Casino-Bluff-B0.zip` sur le bureau, liens relatifs vérifiés après extraction.

### 16/12/2026 — Clôture du hall : K-59, K-60, K-47, ancien menu ; audit de la table de bluff (D-80), version 517 (PC)
- Le propriétaire **valide la clôture de J4 en version 515**, sous réserve des essais multijoueurs et matériels avant publication, après avoir fusionné le travail du Mac et du PC sur GitHub (commits `14221af` et `6e755c8`). Numérotation conservée : D-79, B-94 à B-97.
- **Corrigé** (archives `AscenseursCabines_AvantK59` et `AscenseursCabines_Bascule_AvantK60`) : K-60 (B-98), la bascule règle l'attribut `AscenseursSysteme` ; K-59 (B-99), un seul bandeau de refus, celui de l'ascenseur, avec le niveau requis ; `Zones`, `ClientZones` et règles d'accès inchangés.
- **Vérifié** : ancien menu après `retirer()` (s'ouvre, voyage correct ; défaut **K-63** trouvé : souris verrouillée en première personne, non corrigé) ; retour aux cabines par `appliquer()`.
- **K-47 expliqué** : la fenêtre de Studio était réduite sur le PC (même cause que K-20) ; aucun réglage modifié.
- **Documentation** : protocole multijoueur corrigé (même destination / destinations différentes), [[Checklist avant publication]] complétée (§ A), doublon B-20 désigné « B-20 bis », 17 lignes de l'index des scripts et 3 entrées du manifeste ramenées au compte des sauts de ligne, en-têtes périmés barrés.
- **Rénovation du hall clôturée.** Audit en lecture seule de la table de bluff : [[Table de bluff - Audit préalable]] (rien de programmé).

### 16/12/2026 — Ascenseurs J4 : interface et validation multijoueur (D-79), version 515 (PC)
- **J3 validé** par le propriétaire (version 508, point de retour) ; esthétique du hall **définitive** ; J4 autorisé.
- **Corrigé** dans `ClientAscenseursCabines` et `AscenseursCabines` (archives `_AvantJ4`) : contraste de l'étage choisi (B-96), lisibilité sur téléphone, pastille de rappel de destination, interfaces secondaires rangées puis rendues à l'identique, souris libérée en première personne (B-95), formulations françaises (B-97), toucher des boutons muraux (K-58, B-94).
- **Testé** : 13 des 15 scénarios multijoueurs en solo avec passagers simulés, latence simulée, nettoyage après 16 trajets, bascule complète, 19 tests unitaires. Aucun essai à plusieurs clients réels ni sur vrai téléphone (K-56, K-57).
- **Exporté** : `AscenseursCabines` (n° 150) et `ClientAscenseursCabines` (n° 153) dans leur version J4.
- ⚠️ Travail fait sur le PC sans avoir récupéré les 7 commits du Mac (J1 à J3) : conflit Git résolu le 16/12/2026 (numérotation J4 corrigée : D-79, B-94 à B-97 ; K-61 et K-62 fusionnés dans K-58, K-56 et K-57). Sauvegarde complète du dépôt avant résolution : `Documents\Sauvegardes-grand-casino\grand-casino_avant-resolution-conflit_2026-12-16`. Bilan : [[Ascenseurs - J1 à J4 (cabines collectives)]].

### 16/12/2026 — Ascenseurs collectifs J3 (D-78), version 508
- Le propriétaire valide le bilan de J2, fait de la **493** le nouveau point de retour technique et autorise J3 (corrections K-52 à K-55, tableau mural Art déco, animations, sons, essais, ZIP de captures).
- **Archives `_AvantJ3`** des 6 scripts touchés. Serveur : un passager devant le tableau ne bloque plus les portes, PNJ replacé (K-55), annonce d'arrivée retirée si le trajet est interrompu, plus de nom de destination avant l'arrivée (K-52), tableau ouvert par l'invite de la cabine (K-53), `previsions()` de l'Ordonnanceur (K-54).
- **Client** `ClientAscenseursCabines` réécrit : tableau mural et panneau à l'écran propres à chaque joueur (états, conditions de déblocage, Annuler, compte à rebours, occupation sur 9), portes animées, indicateurs, sons, vibration désactivable. `GestionLumieres` : lumière `Prioritaire`.
- **Défauts trouvés et corrigés** pendant les essais : B-83 à B-93 (dont les vantaux visibles dans la poche vitrée, l'ordre `PortesT`/`PortesOuvertes` et les cabines arrivées tard sans écouteurs).
- **Essais** en Play (un joueur, profil isolé) : 10 cabines, portes, K-52 à K-55, annulation, morts, 20 trajets, bascule, ordinateur et téléphone simulé ; voir [[Registre des tests]]. Non faits : vraie manette, vrai toucher, écoute des sons, deux clients.
- **Livrables** : captures `Tests/Hall/J3-ascenseurs/` (16 captures et 3 comparatifs) ; `Hall-v508-J3.zip` sur le bureau ; exports `Scripts/` (7 fichiers). Arrêt avant J4.

### 16/12/2026 — Hall définitif, monogramme des cabines et ascenseurs collectifs J2 (D-77), version 493
- Le propriétaire valide le hall (mobilier, 55 places, statues, panneaux en option B, cages, seuils, panneaux fumés), garde la **485** comme point de retour, demande un marbre moins lumineux et un monogramme GC dans les cabines, valide **J1** et autorise **J2**, ainsi que la modification de `ClientLumiereCasino` pour les trajets.
- **Statues installées** (`GrandCasino.HallStatues`, originales dans `HallStatues_Originales`) ; marbre clair × 0,84 (vert × 0,985, bleu × 0,92 : reste ivoire), éclairage global inchangé ; panneaux en (±23 ; −40) ; module `HallFinitions_Bascule`. 14 trajets de circulation : aucun blocage.
- **Monogramme** GC et filets Art déco sur le panneau bronze du fond des 20 cabines ; murs latéraux inchangés.
- **J2** : serveur `AscenseursCabines` + `Ordonnanceur`, `AscenseursConfig`, `ClientAscenseursCabines`, essais `AscenseursCabines_Essais` ; `AscenseursTeleport` désactivé ; rideaux de portes, vantaux sans collision ; K-44 ouvert après vérification (B-82) ; transits éclairés (B-81).
- **Essais** : 19 essais de l'Ordonnanceur en temps simulé ; 5 scénarios d'affluence × 200 tirages (simulation) ; trajets, refus, annulation, inactivité, portes, filets, mort en transit, bascule et compatibilité observés en Play (profil isolé vérifié avant chaque Play). Défauts trouvés et corrigés : B-76 à B-80.
- Mesures : 0,06 à 0,14 ms par pas à 10 Hz (solo) ; 1 632 pièces au plafond de 48 transits.
- Sauvegarde **493**. Rien publié, aucun commit, Graphify non relancé. **J3 attend l'accord du propriétaire.**

### 15/12/2026 — Velours bordeaux, étude des panneaux, ascenseurs option C : plan complété et J1 (D-76), version 485
- Le propriétaire fait de la **483** le point de retour technique (la 474 reste la référence visuelle), choisit Gardiens face à l'entrée et Stratèges face à la scène, demande un velours plus sombre, une étude des panneaux devant les Gardiens et un ZIP de captures ; il valide le principe des ascenseurs option C avec leurs paramètres, demande de compléter le plan sur 9 points et autorise **J1**.
- **Velours** : la couleur des unions était figée (`UsePartColor = false`) : c'est ce qui laissait le velours rouge vif. 85 pièces Fabric en (48, 9, 18) ; 20 unions en `UsePartColor = true`. Attributs `VeloursAvant` et `VeloursUsePartColorAvant` pour revenir en arrière. 55 places inchangées.
- **Panneaux devant les Gardiens** : options A (±21 ; −46) et B (±23 ; −40) essayées en Play, puis rétablies. **B recommandée**, car lisible depuis l'entrée et l'allée. Marche vérifiée. **Non appliquée.**
- **Statues** : variante finale (Stratèges face à la scène) capturée. **Non installées.**
- **ZIP** `Hall-v483.zip` sur le bureau du Mac : 77 fichiers, avec une page `index.html`.
- **Ascenseurs, J1** : archives des deux scripts ; 10 cabines jumelles Art déco et 8 transits à y −250, construits de façon réversible ; seuils ; masquage local (`AscenseursCabinesVisibilite`) ; bascule `AscenseursCabines_Bascule`. Scripts des ascenseurs **inchangés**, trajets actuels revérifiés ; garde-corps K-44 **conservé**, son remplacement essayé sans chute.
- **Transit** : y stable, aucun renvoi par `Zones`. L'éclairage y passe en ambiance de nuit (K-50).
- **Plan complété** ([[Ascenseurs - Plan technique option C]] § 13 à 15). La simulation d'affluence (modèle, `Tests/Ascenseurs/simulation/`) montre jusqu'à 8 transits simultanés par ascenseur : il faut une **réserve dynamique**.
- Sauvegarde 485. Rien publié, aucun commit. **J2 attend l'accord du propriétaire.**

### 15/12/2026 — Hall : captures des statues et du mobilier, K-49 corrigé, essai à deux occupants (D-74), version 483
- Le propriétaire conserve le mobilier et la version 474 comme point de retour, et demande les captures manquantes, la correction de K-49, la vérification des exports et un essai à deux joueurs. Il demande à **examiner le plan complet des ascenseurs** avant validation.
- Rendu de Studio revenu (K-47) : **statues A et C en situation** (9 vues avant/après, variante des Stratèges face à la scène) et **mobilier avant/après** (8 vues) dans `Tests/Hall/D-74 statues et mobilier/`. Mesures comparatives : +61 primitives, +0,2 à 0,4 ms de processeur (15 images/s plafonnées).
- **K-49 corrigé (B-75)** : panneaux `Orientation` et `TablesOuvertes` écartés de 4 studs vers l'extérieur ; marche vérifiée.
- **Essai à deux occupants** avec un personnage non joueur : assises simultanées, invite masquée pour la place prise, libération après départ, mort, destruction du personnage et réapparition.
- Exports des 3 scripts du mobilier revérifiés. Statues **non installées**, ascenseurs **non commencés**.
- Sauvegarde 483. Rien publié, aucun commit.

### 15/12/2026 — Hall : version 474 validée (D-73) ; mobilier installé, statues essayées, plan des ascenseurs (D-74), versions 480 et 481
- Le propriétaire **valide définitivement la version 474** et en fait un point de retour (D-73). Il choisit 2 Gardiens A et 2 Stratèges C, valide le mobilier M1, M2, M3, M4 et M6 (M5 reporté à la boutique) et le principe de l'option C des ascenseurs (D-74).
- **Étape 1** : bascule 03 bis rejouée en Play dans les deux sens, 48 passages sur les 8 volées : aucun défaut.
- **Étape 2** : statues A et C posées **temporairement** en Play ; aucun contact gênant. **Aucune capture** : la vue 3D de Studio est de nouveau blanche (K-47). Rien n'est installé.
- **Étape 3** : mobilier Art déco (velours bordeaux, laiton brossé, marbre noir) : 6 salons rénovés (12 canapés, 6 tables), 4 banquettes, 2 consoles au monogramme, banquette et guéridon de la réception, 2 vases monumentaux. 84 pièces, 55 places assises. Les 78 pièces des anciens salons sont rangées dans `ServerStorage.HallMobilier_Retires` (pots, tapis, lampadaires, vases et livres gardés).
- **Sièges sans assise accidentelle** : `Seat` sans contact (`CanTouch = false`), invite « S'asseoir » au bord avant de l'assise. Nouveaux scripts `SiegesHall` (serveur) et `SiegesHallClient` (client) ; aucun script existant modifié. **B-74** trouvé et corrigé (invite visible derrière le dossier).
- Nouveau retour en arrière : `ServerStorage.HallMobilier_Bascule`, à retirer **avant** les bascules du hall.
- **Étape 4** : [[Ascenseurs - Plan technique option C]] rédigé (cabines jumelles et cabine de transit, cas particuliers, sécurité, échanges, essais). **Accord du propriétaire attendu** ; aucun script d'ascenseur modifié.
- Signalé : K-49 (totem « Orientation » au bord de l'axe d'entrée, existant).
- Sauvegardes 480 et 481. Exports des 3 nouveaux scripts vérifiés. Rien publié, aucun commit.

### 15/12/2026 — Section 03 bis du hall : préparation de la validation définitive (D-72), version 474
- Le propriétaire valide **O1** pour les balustres (rien ne change) et demande K-48, le contrôle de B-68 et les captures finales avant de valider la section 03 bis.
- **K-48 corrigé** : arrivées d'escalier (lisses raccourcies, 16 joues `JoueArrivee`) ; titre du DJ dégagé (la boule disco le masquait, remontée de 2,8 studs).
- **Trouvés et corrigés** : B-72 (8 lisses basses de 0,45 stud sur les volées en x), B-73 (coin de vitre devant les pilastres de départ). Totem ramené à 23.
- **B-68 vérifié à l'image** en Play (profil isolé vérifié avant le lancement).
- Captures finales : `Tests/Hall/Section 03 bis/final_v474/` (10 vues, B-68, gros plans) et page de comparaison `comparatif-v474.html` (section 03 / version 466 / version 474).
- Aucun script modifié. Aucune proposition (statues, mobilier, ascenseurs) commencée.

### 15/12/2026 — Section 03 bis du hall : compléments depuis le Mac (D-71), version 471
- Reprise depuis le Mac : `git pull` (commit `2520ec9`), état de Studio vérifié en lecture seule (version 466 conforme à la note).
- **Cage d'ascenseur habillée sur ses 4 faces** (« que l'ascenseur fasse le tour ») : 3 unions par cage (laiton, marbre, socle), fonctionnement inchangé.
- **Escaliers** : 24 pilastres `PilastreGC` aux départs et aux arrivées, recalés pour englober l'extrémité des limons ; 7 filets de laiton aux paliers.
- **Plafonniers** calibrés (verre, cœur et bandeau plus sombres) après un essai en Play.
- **Captures** enfin faites (le rendu fonctionne sur le Mac) : 10 vues avant/après, gros plans, Galaxy A06 et iPad au simulateur.
- **Essais en Play** (profil isolé vérifié avant chaque lancement) : marche contre les jardinières (B-69 vérifié), escaliers, socle de cage. Défaut trouvé et corrigé : B-70 (socle). Corrigé aussi : B-71 (titre du totem). Nouvelles petites réserves : K-48.
- Aucun script modifié (pas d'export nécessaire). Détail : [[Hall - Section 03 bis (finitions et identité)]].

### 15/12/2026 — Section 03 bis du hall : finitions et identité visuelle (D-70), versions 464 et 466
- **Version 460 validée** par le propriétaire ; section 03 bis lancée.
- **Réalisé**, avec retour en arrière par `ServerStorage.HallS03bis_Bascule` (à retirer avant la section 03) :
  - plafonniers : famille `PlafonnierGC` (8 plafonniers, 40 pièces, 8 lumières) à la place des anciens lustres (112 pièces, 8 lumières, rangés) ;
  - reflets orange supprimés et caissons atténués (dont 760 caissons des étages × 0,82) ;
  - flancs des 8 escaliers : panneaux continus et filets de laiton ;
  - portes d'ascenseur : cadres, pilastres cannelés, éventails (fonctionnement inchangé ; motifs de l'ascenseur ouest retournés, B-68) ;
  - 15 palmiers aux formes naturelles (107 anciens objets rangés), arche de l'Aile dégagée ; collisions invisibles ajoutées après l'essai à pied (B-69) ;
  - kit `IdentiteGC` (monogramme GC, 6 pictogrammes, flèches), 3 totems refaits, 2 totems au pied des escaliers, 68 enseignes et 4 inscriptions harmonisées (français accentué, noms de zones officiels ; « POKER » retiré).
- **Propositions** (rien d'installé) : 3 maquettes de statues (`HallS03bis_Propositions`), plan d'implantation du mobilier (`Tests/Hall/Section 03 bis/propositions/plan-mobilier-rdc.png`), [[Ascenseurs - Étude cabines fonctionnelles]], analyse des 665 balustres (garder tel quel recommandé).
- **Essais en Play** (profil isolé vérifié) : escaliers, sauts latéraux, 10 trajets d'ascenseur, recherche de chemin, bascule dans les deux sens, mesures comparées (−75 pièces, rendu processeur inchangé).
- ⚠️ **Aucune capture** : vue 3D de Studio indisponible (K-47).
- Module exporté : `Scripts/ServerStorage/HallS03bis_Bascule.luau` (`274e0033`). Détail : [[Hall - Section 03 bis (finitions et identité)]].

### 15/12/2026 — Section 03 du hall : hall et accès (D-69), versions 458 et 460
- **Essai S01 validé** par le propriétaire (marbre sombre, principe des balustrades) ; section 03 lancée.
- **Sécurisation** : isolation du profil de test vérifiée avant chaque Play. Incident S01 vérifié en lecture seule : une seule écriture automatique, compteurs mineurs, ≈ 1 min 25 s (et non 3 min) ; profil non modifié.
- **Circulation** : 8 volées × 2 sens et 10 trajets d'ascenseur réussis en Play ; volées 3_N et 3_S débloquées (B-65) ; 3 interstices de garde-corps bouchés (B-66). Règles d'accès inchangées.
- **Décor** (2 086 pièces ajoutées dans `GrandCasino.HallS03`, 2 316 objets existants retouchés avec `S03_Orig`) :
  - plafond orange et carrés néon bleus ramenés au brun profond, au blanc chaud et au laiton ; caissons, moulures, losanges et corniches ;
  - marbre sombre (`CasinoMarbreSombre`) sur les 20 dalles des niveaux 1 à 5 et les 8 sous-faces d'escalier ;
  - balcons des 4 niveaux (verre neutre, poteaux sombres, laiton, 665 balustres, losanges Art déco) ; escaliers (marches crème, contremarches, seuils en laiton, garde-corps gris et violets remplacés) ;
  - ascenseurs : cadres en laiton et marbre, portes à éventail, numéro et nom de zone à chaque palier, couleur propre par étage ;
  - fontaine adoucie (or, eau, jets) ; **lustre central à trois niveaux** (l'ancien `LustreAtrium` est rangé) ;
  - éventails au sol, 4 arches Art déco à la galerie, 3 totems (Tables ouvertes, orientation, relais de l'Aile) ; arche « AILE PRESTIGE » et deux filets de laiton.
- **Retour en arrière** : nouveau module `ServerStorage.HallS03_Bascule`, testé en Edit et en Play. Copies dans `HallS03_Originaux`, objets retirés dans `HallS03_Retires`.
- **Performances** : 60 img/s, + 0 à 0,2 ms de rendu, + 2 005 primitives ; téléphone et tablette simulés.
- Captures avant et après aux mêmes positions : `Tests/Hall/Section 03/`. Note : [[Hall - Section 03 (hall et accès)]].
- **En attente de la validation visuelle** du propriétaire. Table de bluff et sections 04 à 13 non commencées.

### 15/12/2026 — Pause de l'Aile Prestige ; premier essai visuel du hall (D-68), versions 448 et 451
- **Aile Prestige en pause** : point de reprise d'Azure Network complété. `ModeTestStudio` est désactivé (version 448, point de retour). L'étape 9 n'est pas commencée.
- **Hall du casino principal** (dossier du propriétaire, sections 01 et 02) :
  - plafond : la bande sud sous la dalle du niveau 1 passe en marbre brun très sombre aux veines atténuées, avec une variante isolée ;
  - fontaine : lumière et eau en blanc chaud et turquoise pâle, plus une petite lumière pour les éventails ;
  - balcon nord du niveau 1 : 61 balustres fins sombres, main courante en laiton brossé, verre neutre.
- Plusieurs passes de finition (variante trop chaude, lumière trop forte, balustres trop clairs). Une bande est, ajoutée par erreur de lecture de la vue, a été retirée.
- Retour en arrière : module de bascule testé en Edit et en Play. Captures avant et après aux cadrages identiques, en Play.
- Trajet entrée → fontaine → palier du niveau 1 sans blocage ; garde-corps retenant l'avatar ; 60 img/s avec ou sans l'essai.
- Audit en lecture seule du casino principal et plan priorisé : voir [[Hall - Essai visuel S01 et audit]].
- ⚠️ Incident : un premier Play sans `ModeTestStudio` a chargé le vrai profil pendant environ 3 minutes. Rien n'y a été modifié. Les essais suivants ont été faits en profil isolé.

### 15/12/2026 — Correctifs ciblés avant l'étape 9 (D-67), version 447
- Version 444 validée par le propriétaire ; dernière passe de corrections avant l'étape 9.
- **Crimson Code (K-37 → B-63)** : « Passer » le tutoriel rend la main en 0,06 s au lieu d'environ 2,8 s ; aucune plaque ne peut plus être touchée après « Passer ».
- **Épreuve Rubis (K-38 → B-64)** : abandon possible pendant l'introduction et les transitions, avec la question « ABANDONNER L'ÉPREUVE ? » ; même abandon que pendant une phase, sans récompense ni record. Risque de double action à la manette trouvé pendant les tests et supprimé avant la sauvegarde.
- **Azure Network** : déconnexion pendant le tutoriel, nouvelle session après 30 minutes et absence de double lancement vérifiées ; aucun changement de code. K-36 gardé pour l'étape 10.
- Nouveaux points connus : K-39 (Select simulé), K-40 (QUITTER commun sans confirmation, d'origine).
- Archives `_AvantEtapeCorrectifsD67` (2). Exports vérifiés. `ModeTestStudio` actif. Étape 9 non commencée.

### 15/12/2026 — Finalisation de l'étape 8, suite (D-66), version 444
- **Validation** des propositions 1 (client commun) et 2 (serveur) par le propriétaire (D-66).
- **Serveur** (`AilePrestigeJeux`) : mode « tutoriel » du menu pour les jeux qui le déclarent (`TUTO_INACTIF = 300`, `TUTO_MAX = 1800`, Azure seulement) : 5 min sans activité, 30 min au total comptées depuis la **première** ouverture du tutoriel (jamais remises à zéro), distance conservée ; commandes `tutoDebut` et `tutoActivite` ; autres jeux : 150 s inchangées. Passerelle de test `vieillirMenu`. Ancien signal `profil` de 45 s retiré d'Azure.
- **Client commun** : options `TUTO_JOUER_DIRECT` (« Jouer directement » et « Jouer en Normal » lancent une vraie partie Normal) et `BOUTON_REGLES` (bouton RÈGLES, touche H, manette X) ; signal d'activité limité à un envoi toutes les 20 s ; messages de fermeture du tutoriel.
- **Azure** : « Toutes les règles » dans la pause du tutoriel (K-35) ; écran final à trois boutons (« Jouer en Normal » doré, « Revoir le tutoriel », « Retour au menu ») ; panneau de règles autonome pour le menu (`R.Autonome`, `AN.AfficherRegles`) ; B-61 (bandeau Hyper sur téléphone, « nœuds ») ; B-62 trouvé et corrigé pendant les tests.
- **Tests** : expirations (horloges reculées), triche par demandes répétées, libération de la borne (expiration, distance, réapparition, fermeture), lancements directs, absence de récompense, cinq autres jeux, 8 cycles. Anomalies de Crimson Code (K-37) et de l'Épreuve Rubis (K-38) reproduites et expliquées : **propositions non appliquées**. Déconnexion non rejouée.
- Archives `_AvantEtape8Finalisation` / `_AvantEtape8FinalisationD66` (6). Exports de 6 scripts vérifiés. `ModeTestStudio` actif. Étape 9 non commencée.

### 15/12/2026 — Finalisation de l'étape 8 (D-65), version 441
- **Validation** de l'étape 8 sous réserve des essais personnels du propriétaire (D-65), avec cinq points à finaliser avant l'étape 9.
- **Conduits d'une case (K-32 → B-59)** : nouveau choix en 3D des conduits posés dans `AzureNetworkClient` (`AN:conduitVise`) : rayon du pointeur comparé au tracé visible, conduit retenu seulement s'il est visible (tours devant lui, pastilles). Avant : 22/22 points donnaient une tour. Après : vrais clics corrects dans les deux orientations ; balayage à 3 zooms, souris et toucher, téléphone et tablette simulés.
- **B-60** : en Hyper, le bandeau des nouvelles mécaniques recouvrait la carte « Prochaine avarie » ; il se pose désormais dessous (module `Regles`).
- **B-39 dans les cinq autres jeux** (vraies touches) : aucun blocage ; leurs liaisons passent avant le blocage commun.
- Tests : touche H (K-35 : règles inaccessibles à l'étape 6 du tutoriel), mémorisation du tutoriel avec un profil isolé, 10 ouvertures et fermetures répétées sans trace, sélection de 8 captures réelles (`Tests/Azure Network/Etape 8/Selection/`).
- **Présentés, non appliqués** (en attente de validation) : option du client commun « Jouer directement » + bouton RÈGLES (réutilisable, activée pour Azure seulement) ; mode « tutoriel » du menu côté serveur pour remplacer le maintien par `profil`.
- Serveur, client commun, profils **inchangés**. Archives `*_AvantEtape8Finalisation` (2). Exports de 2 scripts vérifiés. Étape 9 non commencée.

### 14/12/2026 — Étape 8 réalisée (D-64), versions 436 et 437
- **Validation** du propriétaire (D-64) : 9 maquettes, déroulement, option A (champ `Tuto` existant), avec ajustements (« Jouer directement », six messages pédagogiques, dernière énigme à deux solutions et marge de 30 à 40 %, célébration renforcée, présentations des mécaniques avancées, règles depuis le menu).
- **Nouveaux modules** `AzureNetworkClient.Tutoriel` (six étapes sur le vrai plateau, réseau simulé côté client, main fantôme, validations automatiques, remarques sur les erreurs, indice, pause, finale) et `AzureNetworkClient.Regles` (règles complètes, présentations contextuelles : carte en Normal / Avancé, bandeau discret de 8 s en Expert / Hyper).
- `AzureNetworkClient` : branchement du tutoriel et des règles, **repli des touches absorbées par le client commun** (B-39 : D, Ctrl+Z, Q, Espace, A, flèches ne marchaient pas, aussi en partie réelle), maintien du menu pendant le tutoriel (B-54), commande de test `gabarit`. `Interface` : ligne « Toutes les règles » dans la légende.
- Dernière énigme : coût minimal 13 pour un budget de 18 (38 %), deux solutions vérifiées avec les vraies règles.
- Défauts trouvés en test et corrigés avant sauvegarde : B-55 à B-58 (main décalée, conduit d'une case, diagnostic sur la colonne E, petits défauts d'affichage).
- Serveur, profils, moteur commun et client commun **inchangés**. Proposés sans application : démarrage direct par « Jouer directement » et bouton « Règles » dans le menu (client commun), adaptation de `MENU_INACTIF` (serveur).
- Tests en Play avec vraies entrées et captures 3D : [[Registre des tests]]. Exports de 4 scripts vérifiés. `.gitignore` : caches Python exclus.

### 14/12/2026 — Étape 8 (tutoriel) proposée, rien de programmé
- **Validation personnelle de l'étape 7 bis** par le propriétaire après ses parties (D-63) ; aucune modification supplémentaire demandée.
- **Étape 8 demandée au stade de la proposition** : déroulement, pédagogie, technique, mémorisation et maquettes avant toute programmation.
- Cinq cartes de tutoriel vérifiées dans Studio, en lecture seule, avec les vraies règles partagées (nombre de solutions et coûts).
- 9 maquettes HTML générées (`Assets/UI/Azure Network/maquettes-8/build.py`, qui réutilise les outils de `maquettes-7bis`) et rendues en PNG.
- Studio non modifié (toujours version 431), aucune sauvegarde de place, aucun export de scripts.
- Remarque : le premier lancement du générateur a créé `maquettes-7bis/__pycache__` (cache Python non exclu par le `.gitignore`) ; à ne pas versionner.

### 14/12/2026 — Étape 7 bis réalisée (D-62), version 431
- **Validation** du propriétaire (D-62) : 7 maquettes et réalisation complète, avec ajustements (glissement, éclair des générateurs, trois réglages d'aides, diagnostic interactif, bilan honnête, 44 points au toucher, panneaux qui ne masquent pas les tours).
- **Sélection (K-30, B-29)** : `ScreenPointToRay` (repère des entrées) et sélection par silhouette dans le nouveau module `Aides` (`NoeudSous`). Le repère réel de l'outil de test a été mesuré : un premier essai à +58 px était faux et a été refait (30/30).
- **Interface** : badges de rôle, pictogrammes (planche générée par `Assets/UI/Azure Network/icones/planche_7bis.py`, téléversée), contours (Highlight) de sélection, survol, destinations et localisation ; état du réseau, légende, vue énergie, réglage des aides (`C.AIDES` dans `AzureNetworkConfig`).
- **Défauts trouvés et corrigés pendant la passe** : B-35 (état du réseau sur les tours), B-36 (légende jamais consultable), B-37 (légende sur le diagnostic), B-38 (bilan qui ne retombait pas sur la production).
- **Non modifiés** : serveur, client commun, règles, génération, équilibrage, économie, progression. Archives `*_AvantEtape7bis` (4). Tests : [[Registre des tests]] ; captures : `Tests/Azure Network/Etape 7bis/` (3D blanche : Studio en arrière-plan).
- Sauvegarde **version 431**, sans publication ; `ModeTestStudio` laissé activé ; attribut de test retiré. Arrêt avant l'étape 8.

### 14/12/2026 (nuit) — Étape 7 bis demandée : diagnostic, propositions et maquettes (rien de programmé)
- Retour du propriétaire après ses essais : types de tours difficiles à distinguer, chiffres peu clairs, simple et double mal compris, erreurs en partie comprises, partie Normal non terminée, sélection décalée.
- **Cause du décalage mesurée** en Play (K-30, B-29) : mélange de repères (58 px) et clic projeté sur le sol.
- Propositions et 7 maquettes HTML : `Assets/UI/Azure Network/maquettes-7bis/` (rendus PNG dans `rendus/`). **En attente d'accord** ; Studio non modifié, aucune sauvegarde.

### 14/12/2026 (soir) — Couleurs du losange K-29 (D-61)
- **Client commun** `ClientAilePrestigeJeux` : styles de lettre par rang (S or animé, A saphir, B argent, C bronze, tiret gris fixe), activés par jeu avec `CONFIG.NOTES_COULEURS` (désactivée par défaut). Animation arrêtée d'elle-même dès que le bilan disparaît. Passerelle de test : `noteAnim`, `bilanNote`.
- `AzureNetworkConfig` : `C.NOTES_COULEURS = true`. Aucun autre jeu ne la déclare.
- Archives `*_AvantEtapeCouleursNoteK29` (2). Export : 2 fichiers, identiques à Studio. **Place : version 425**, sans publication. `ModeTestStudio` reste activé.

### 14/12/2026 (clôture) — Vérifications de la version 421, K-28, mode test activé (D-60)
- Vérifié en Play : victoire en Expert → Hyper débloqué ; 8 anciens profils fictifs conservent leurs acquis ; vitrine des compagnons sans écriture pour un profil de test (témoin positif dans un magasin en mémoire).
- **K-28 corrigé** : textes des cartes raccourcis dans `AzureNetworkConfig`.
- Passerelle Studio `TestVitrineCompagnons` dans `Compagnons` ; commande `marque` dans `ModeTestStudio` (essais seulement).
- **`ModeTestStudio` activé** à la demande du propriétaire pour ses essais (F5 : devant la borne, 0 étoile, NORMAL seul ; progression gardée pendant la session, remise à zéro à la suivante).
- Couleurs du losange par lettre : absentes ; modification du client commun **présentée, non faite** (K-29).
- Archives `*_AvantEtapeVerifD58` (3). Export : 3 fichiers, identiques à Studio. **Place : version 423**, sans publication.

### 14/12/2026 (fin) — Azure Network : progression des difficultés programmée (D-59), K-22, K-26, K-27
- **Nouveau module partagé** `ReplicatedStorage.AilePrestige.ProgressionDifficultes` (sans état) ; Azure Network y participe par `C.PROGRESSION` ; aucun autre jeu.
- **Moteur `AilePrestigeJeux`** : refus `verrou_difficulte` au départ ; déblocage permanent dans `terminer` (victoire validée seulement), `retour.debloquee` ; `ouvertes` dans le résumé ; passerelle de test `toutesDifficultes` et `donnees`.
- **Client commun** : cadenas dessiné, cartes assombries, condition « Remporte une partie en … pour débloquer », sélection protégée (clic, flèches, manette, Jouer, Rejouer), cérémonie « Nouvelle difficulté » au bilan, ouverture animée au menu.
- **Corrections** : K-22 (lettre S/A/B/C), K-26 (rangées sur iPad), K-27 (vitrine des compagnons), ligne de record raccourcie. Une erreur introduite pendant la correction K-26 (`ZIndexOffset`) a été trouvée et retirée avant la sauvegarde (B-19).
- **Mode test** : nouveau joueur par défaut ; attribut `ToutesDifficultes` ; essai de reconnexion isolé.
- Archives `*_AvantEtapeProgressionD58` (6) et `Monde_AvantEtapeCorrectifK26`. Export : 8 fichiers, identiques à Studio. **Place : version 421**, sans publication. Tests : [[Registre des tests]].

### 14/12/2026 — Azure Network : progression obligatoire des difficultés (D-58)
- Règle validée et inscrite ([[Décisions validées]], [[Azure Network]] section 7 bis). Analyse du moteur commun : la mise en œuvre demande des retouches du serveur et du client communs, présentées au propriétaire. **Aucune modification dans Studio.**

### 14/12/2026 — Azure Network : passe de corrections et mode test Studio (D-57)
- Étapes 7c et 7d validées ; passe de corrections demandée avant l'étape 8 (D-57).
- **Corrigé** : texte de l'étoile 4, ligne RECORD du menu (`TexteRecord`), aperçu d'une case, titre sous la barre Roblox, libellés coupés sur téléphone.
- **Vérifié** : signaux 60/30 s, défaite par le temps, quota Hyper, synchronisation après refus, caméra après Ruby Pulse (non reproduite), simulateur d'appareils (3 appareils).
- **Nouveau** : `ServerScriptService.ModeTestStudio`, désactivé par défaut (aucun système commun modifié).
- Détail : [[Azure Network - Étape 7 (interface et commandes)]], sections 11 et 12. Place : version 417, sans publication. Export : 6 fichiers.

### 14/12/2026 — Azure Network : étapes 7c et 7d (D-56)
- Maquettes validées avec une liste d'améliorations, puis réalisation de 7c et 7d d'une traite (D-56).
- **Modifié dans Studio** (archives `_AvantEtape7c` faites avant) :
  - serveur `AzureNetwork` : transition d'entrée de 2,5 s hors chronomètre, « Passer » unique et seulement avant le départ, actions bloquées avant le départ ;
  - `AzureNetworkConfig` : `InfoCarte`, `Temps`, `LignesResultats` (économie inchangée) ;
  - `AzureNetworkClient` (init) et `Flux` ; **nouveau module `Interface`** (interface complète, bilan, QUITTER avec confirmation).
- **Non modifiés :** client commun `ClientAilePrestigeJeux`, `AzureNetworkLogique`, `Monde`.
- **Défaut antérieur corrigé :** le menu commun plantait à l'ouverture de la borne (`InfoCarte` absente de la Config).
- Tests réels en Play avec profil isolé, performances, problèmes restants : [[Azure Network - Étape 7 (interface et commandes)]], sections 7 à 9 ; [[Registre des tests]].
- Place : version 415, sans publication. Export de `Scripts/` mis à jour (5 fichiers, dont 1 nouveau).

### 14/12/2026 — Azure Network : étapes 7a et 7b (D-54, D-55)
- **Jalon 2 validé** (D-54), puis **J2-2 et plan de l'étape 7 validés** (D-55).
- **7a, modifié dans Studio** (archives faites avant) :
  - client commun `ClientAilePrestigeJeux`, retouches A et B ;
  - `AzureNetworkClient` (init) : cycle de vie, caméra adaptée à l'écran, sélection, zoom, recentrage, commandes PC, manette et tactile.
- **7b :** 8 maquettes HTML dans `Assets/UI/Azure Network/maquettes/`.
- Tests et non-testé : [[Azure Network - Étape 7 (interface et commandes)]] et [[Registre des tests]].
- Place : versions 407 et 408, sans publication. Export de `Scripts/` mis à jour (2 fichiers).

### 14/12/2026 — Azure Network : finition visuelle de l'étape 6 (D-53)
- **Direction artistique et structure validées** par le propriétaire. Une passe de finition a été demandée avant l'étape 7.
- **Modifié :**
  - `AzureNetworkClient.Monde`, archivé d'abord sous `Monde_AvantFinitionEtape6` ;
  - or en trois nuances (champagne, pâle poli, bronze) ;
  - cristaux à trois couches ;
  - murs Art déco, constellations, colonnes cannelées et 8 cristaux suspendus ;
  - failles cerclées de platine, avec des fissures lilas ;
  - caméra plus proche et plus plongeante.
- **Ajouté :** 2 textures originales téléversées, `AzurConstellations` et `AzurArtDeco`.
- **Maquette :** reconstruite (651 pièces, 24 faisceaux, 1 lumière). L'ancienne est rangée dans `ServerStorage.AzureNetworkDev.MaquetteAzureNetwork_Etape6_v402`.
- **Sans changement :** éclairage global, Pavillon Network, moteur commun, économie et autres jeux.
- **Sauvegarde :** version 404, sans publication. Export de `Monde.luau` vérifié (FNV `5b9f9c4f`).

### 13/12/2026 — Azure Network : étape 6, table holographique (D-52)
- **Décisions J2** tranchées par le propriétaire (D-52) ; étape 6 lancée depuis **Claude Code** (VS Code), Studio piloté par le serveur MCP `Roblox_Studio`.
- **Créé :** `AzureNetworkClient` avec `Monde` (Observatoire, table, éléments, caméra), `Flux` (conduits statiques) et 6 gabarits CSG ; outils `ModelesAzureNetwork` et `MaquetteAzureNetwork` ; 4 textures originales téléversées (numpy, aucune image de référence) ; 2 variantes de matériau générées (`AzureOrGuilloche` écartée).
- **Maquette** visible dans `Workspace.MaquetteAzureNetwork_Etape6` : 533 pièces, 24 faisceaux, 1 lumière, 0 particule.
- **Appris :** `IntersectAsync` coupe par la réunion des pièces (couper plan par plan) ; `Glass` masque le néon ; les captures sont blanches quand la fenêtre de Studio est réduite (K-20).
- Aucun script existant modifié (126 empreintes identiques). Place sauvegardée en **version 402**, sans publication. Scripts exportés, manifeste corrigé (4 entrées historiques).
- **Arrêt pour le jalon 2** (validation visuelle). Détail : [[Azure Network - Étape 6 (table holographique)]].

### 13/12/2026 — Skills : Pack 3 intégré (D-51)
- **Vérification en lecture seule** depuis Claude Code : 40 Skills synchronisés (37 Roblox, 3 propres au projet). Les copies locales et synchronisées des 5 Skills du Pack 3 sont identiques, et les correctifs Windows sont conservés. Game Pipeline est en activation manuelle. `python3` trouve NumPy et Pillow.
- **`CLAUDE.md` (section 8.5) :** ajout des Skills à usage réservé, de lignes au tableau par domaine (VFX, UI Maker, Game Score, Trailer) et de deux préséances.
- ~~**Claude Code n'a pas accès à Roblox Studio** (aucun outil Studio dans la session VS Code). Diagnostic remis au propriétaire ; aucune configuration MCP modifiée.~~
- **Claude Code connecté à Roblox Studio** (accord du propriétaire) : serveur `Roblox_Studio` ajouté en portée « local » (dossier `grand-casino`). La configuration de Claude Desktop est inchangée (empreinte identique). `claude mcp list` indique « Connected ». Un appel en lecture seule à `list_roblox_studios` retrouve « Casino royal » (placeId 136175970921620, universeId 10777332487) en mode Edit. 47 outils sont exposés.
- Aucun changement dans Studio, aucun Graphify, aucun commit.
- Détail : [[Inventaire des Skills (13-12-2026)]], section 7.

### 13/12/2026 — Skills : inventaire et règle d'utilisation (D-50)
- **Inventaire vérifié :** 63 Skills accessibles, dont 32 Skills Roblox. Le chargement réel de `roblox-economy-balancing` fonctionne. **Roblox Game Pipeline est absent** de la session.
- **Limites constatées :**
  - `google-workspace` et `morning` ne sont pas utilisables, faute de connexions ;
  - 15 Skills sont cités par les Skills Roblox mais ne sont pas installés ; un équivalent est donné pour chacun ;
  - plusieurs recommandations sont écartées par les décisions du projet : monétisation, échanges entre joueurs, `ProfileStore`, bibliothèques externes.
- **`CLAUDE.md` :** la section 8.5 est réécrite. Elle donne la méthode en 5 étapes, les règles d'économie de quota, un tableau par domaine, la liste des autres Skills, les préséances, les recommandations écartées et les équivalents des Skills absents.
- Aucun script, aucun changement dans Studio, aucun commit.
- Détail : [[Inventaire des Skills (13-12-2026)]].

### 10/12/2026 (après-midi) — Azure Network : étapes 4 et 5 (intégration au moteur)
- **D-49 :**
  - JH-1, JH-2, JH-4 et JH-5 validées ;
  - JH-3 avec une **vérification de secours** : jamais de validation automatique sans faisabilité confirmée, et aucune pénalité injuste ;
  - étapes 4 et 5 autorisées.
- **Module de jeu `AilePrestigeJeux.AzureNetwork`** pour le moteur commun.
  - `Solveur`, `Generateur`, `Avaries` et `Partie` y sont **déplacés**.
  - Réserve de cartes en tâche de fond, avec anti-répétition.
  - Intentions filtrées ; intervalle minimal ; détection des réussites trop rapides et des anomalies.
  - Solution envoyée seulement après la clôture.
  - **Jeu invisible** tant que `STATUT ~= "actif"`. Seule exception : l'attribut de test `AzureNetworkTest`, dans Studio.
- **Vérification de secours (JH-3) :**
  - d'abord par le plan, puis par un contrôle élargi ;
  - sinon refus `non_confirme`, sans pénalité ;
  - le chrono est rendu.
- **`AzureNetworkConfig` (étape 5) :** textes des difficultés et des étoiles 4 et 5, réglages, barème, records secondaires, limites des vérifications. **Montants inchangés.**
- **Tests :**
  - 76 sur 76 et 65 sur 65 en mode édition ;
  - en Play, avec un profil de test et l'économie en registre : Normal, Expert, Hyper en 3 phases, piège, quota, chrono dépassé, triche, abandon, mort, déconnexion ;
  - **5 versements pour 5 étoiles** ; aucune double récompense ;
  - les 5 autres jeux de l'Aile fonctionnent.
- **Défaut existant trouvé, non corrigé :** K-19, le panneau Rubis compte les étoiles de toute l'Aile. Le Rubis est protégé : la correction attend l'accord du propriétaire.
- **Écart de méthode, corrigé :** les versions de l'étape 3 de `Solveur`, `Avaries`, `Partie` et `TestsHyper` n'avaient pas été archivées avant leur modification. Elles ont été restaurées depuis l'export de l'étape 3 et archivées (`*_AvantEtape4`, empreintes vérifiées).
- **Sauvegardes :** versions 394 et 396, sans publication. Le drapeau de test est retiré.
- **Export :** 130 fichiers ; 126 présents dans Studio, vérifiés à 126 sur 126.
- Graphify **non mis à jour** (D-48).
- Compte rendu : [[Azure Network - Étapes 4 et 5 (intégration au moteur)]].

### 10/12/2026 — Graphify : mise à jour incrémentale et règles d'économie (D-48)
- **Mise à jour incrémentale validée par le propriétaire.** Seuls les 40 fichiers modifiés ont été retraités : 13 scripts par l'analyse structurelle sans modèle de langage, 27 notes par 3 agents. Résultat : 1 810 nœuds, 4 192 liens, 104 communautés, 0 lien cassé (contre 155 le 09/12). ✅
- **Incident maîtrisé :** le garde-fou de graphify a refusé d'écrire `graph.json`, et un nettoyage trop précoce a laissé le rapport en avance sur le graphe. Tout a été reconstruit depuis le cache, sans nouvelle analyse. Vérification faite : les 105 nœuds retirés venaient uniquement des notes réanalysées. ✅
- **Ajouté :**
  - `.graphifyignore` : exclut de l'analyse les images de `Assets/References/` et de `Tests/`, qui restent dans leurs dossiers ;
  - règles d'économie dans `CLAUDE.md` § 8.4 bis ;
  - limites d'analyse Luau dans `CLAUDE.md` § 8.3.
- **Prochaine mise à jour de Graphify :** seulement après la finalisation complète d'Azure Network.
- Aucun script du jeu modifié, Studio non touché.

### 10/12/2026 — Azure Network : J1 validé, étape 3 (mode Hyper)
- **Reprise vérifiée :**
  - Studio est identique à la version 385 (121 empreintes sur 121) ;
  - les notes du PC sont identiques ;
  - Graphify n'a **pas encore** été mis à jour (dernière analyse le 09/12).
- **D-47 :** J1-1 à J1-4 validées ; pertes nécessaires dans environ 25 % des cartes Expert et Hyper ; étape 3 autorisée.
- **Archives :** `Solveur_AvantEtape3`, `Generateur_AvantEtape3`.
- **Solveur :** recherche à distance limitée (quota), collecte des solutions, statistiques de pertes.
- **Générateur V2 :** cartes à pertes nécessaires (codes `AN2-…`).
  - Un défaut introduit en cours de route a été trouvé et corrigé le jour même : le débit des nœuds instables était faux sur le témoin.
  - Part des cartes à pertes compensée : 29 % des graines en Expert, 35 % en Hyper.
- **Nouveaux modules :**
  - `Avaries` : 4 avaries ; chaque avarie casse tous les réseaux optimaux ; plan optimal garanti ; pièges ; viabilité ;
  - `Partie` : jugement côté serveur, quota de 3, chrono de 720 s, étoiles, score, solution après clôture ;
  - `TestsHyper` : 54 tests sur 54 ;
  - `CampagneHyper` : 250 cartes, 0 anomalie.
- **Non-régression** complète : aucun écart. **Play** sans erreur.
- **Sauvegarde : version 391**, sans publication. 6 modules exportés. Planches 5 et 6.
- Compte rendu : [[Azure Network - Jalon 1 bis (étape 3)]].

### 09/12/2026, 18 h 58 — Fin de séance
- Arrêt demandé par le propriétaire. Aucune modification après la sauvegarde 385.
- **Point de reprise :** [[Azure Network - Point de reprise]]. Décisions J1-1 à J1-4 en attente ; mise à jour incrémentale de Graphify à faire par le propriétaire ; puis l'étape 3 (mode Hyper).

### 09/12/2026 (soir) — Azure Network : étapes 0, 1 et 2 (jalon 1)
- **Plan et PR-1 à PR-10 validés** par le propriétaire, avec 7 précisions (D-46). Il indique que Roblox Studio a été redémarré (K-16).
- **Étape 0 :**
  - Studio identique à la version 378 (116 empreintes sur 116) ;
  - archive `AzureNetworkConfig_AvantAzureNetwork` ;
  - dossier `ServerStorage.AzureNetworkDev`, hors du moteur ;
  - images de référence tierces exclues de GitHub.
- **Étape 1 :** module partagé `AzureNetworkLogique`, avec **76 tests sur 76**.
  - Conservation vérifiée : rien ne se crée, et les boucles sont interdites.
  - La définition des modifications Hyper est programmée.
  - Une évaluation prend 0,018 ms.
- **Étape 2 :** `Solveur` exact et `Generateur` par croissance.
  - Une première version du générateur, par placement au hasard, échouait presque toujours : elle a été remplacée.
  - Réglages : marges, leurres, échangeurs actifs, bande de complexité.
  - Campagne de **1 970 cartes**. **0 écart** avec l'énumération complète (254 cartes) et avec les symétries (1 180 comparaisons). **Déterminisme** vérifié sur 393 cartes. Au plus 75 ms par carte.
- **Constat soumis au propriétaire :** les pertes ne sont jamais utilisées dans l'optimum (J1-1).
- Contrôle en Play : aucune erreur, bornes toujours `a_programmer`. Aucun script existant modifié.
- **Sauvegarde : version 385**, sans publication. 5 modules exportés dans `Scripts/`. Planches dans `Tests/Azure Network/`.
- Compte rendu : [[Azure Network - Jalon 1 (étapes 0 à 2)]].

### 09/12/2026 (soir) — Azure Network : concept validé, plan proposé
- **Le propriétaire valide AN-1 à AN-10** (D-42). AN-11 est prévu plus tard. Il ajoute des exigences (D-43) : flux animés, alertes en temps réel, avaries annoncées, victoire Hyper garantie, toute solution minimale acceptée, cartes reproductibles, bilan détaillé, interface 3D soignée, confort sur PC, téléphone et manette.
- **Règles détaillées rédigées :** circulation, conservation, capacité, coût, bifurcations, pertes, viabilité Hyper, graine et code de carte. Voir [[Azure Network]].
- **3 images de référence** rangées dans `Assets/References/Azure Network/`, avec une note d'analyse (D-44).
- **Plan de réalisation** en 13 étapes et 4 jalons, proposé et non validé. Voir [[Azure Network - Plan de réalisation]].
- Aucune modification dans Studio. Aucune programmation (D-45).

### 09/12/2026 (soir) — Conception d'Azure Network
- Fin du chantier Sapphire Tactics validée par le propriétaire, sous réserve de sa vérification visuelle (D-41).
- **Analyse de l'existant :**
  - configuration (textes, étoiles provisoires) ;
  - registre ;
  - 2 bornes ;
  - décor de l'Observatoire des Flux, lu dans Studio sans modification.
- **Constat :** la configuration actuelle est très proche de Ruby Prism. Graphify relie aussi les deux jeux.
- **Concept proposé :** construction de réseau d'énergie à quantités exactes avec budget de matériel ; Hyper en « réseau évolutif ». Voir [[Azure Network - Concept (proposition)]]. 11 décisions sont à valider (AN-1 à AN-11).
- Aucune construction ni programmation.

### 09/12/2026 (soir) — Reprise de Sapphire Tactics
- **Mode de travail :** développement depuis Claude Desktop avec mise à jour automatique des outils (décision D-40, `CLAUDE.md` section 9).
- **Équilibre de « Remparts » :** simulation de 96 parties IA contre IA. Le joueur ne gagne plus tout. Aucune retouche.
- **Revérification en Play :**
  - la correction de la fuite des ouvertures répétées (B-01) fonctionne ;
  - la caméra et le personnage sont bien rendus à la fermeture.
- **Bug trouvé et corrigé, B-11 :** le HUD du casino clignotait au-dessus du plateau 3D. `SapphireTacticsClient` masque maintenant le cadre `Racine` du HUD au lieu de couper le ScreenGui. Archive `SapphireTacticsClient_AvantCorrectifHud`. Le Salon Rubis n'est pas concerné.
- **`DOC_ArchitectureAilePrestige`** (Studio) complété avec Sapphire Tactics. Archive `DOC_ArchitectureAilePrestige_AvantDocTactics`.
- **Place sauvegardée en version 378** (sans publication). Script réexporté et vérifié dans `Scripts/`.
- **Constats sur les outils :** l'outil MCP remet le type de caméra à la fin d'un appel (K-15) ; Studio demande à être redémarré après une mise à jour de l'assistant (K-16).

### 09/12/2026 (fin d'après-midi) — Outils de développement et Graphify
- **Outils installés par le propriétaire :** GitHub Desktop, Obsidian, Visual Studio Code, Claude Code, Graphify, Skills personnalisés Roblox.
- **Cartographie Graphify** générée dans `graphify-out/` :
  - 170 fichiers analysés : la copie `Scripts/`, la documentation, `CLAUDE.md` et `Accueil.md` ;
  - 1 751 nœuds, 3 991 liens (90 % extraits, 10 % déduits, 2 ambigus), 107 communautés.
- **`CLAUDE.md`, nouvelle section 8 :** méthode permanente, hiérarchie des sources (Studio d'abord), limites de Graphify avec Luau, actualisation après chaque modification, Skills, GitHub. Décision D-39.
- **`.gitignore` créé :** seuls `GRAPH_REPORT.md`, `graph.json` et `graph.html` sont versionnables. Les caches, `manifest.json`, `cost.json` et les fichiers internes, dont `.graphify_root` qui contient le chemin du PC, restent locaux. Règles testées dans un dépôt d'essai.
- **Contrôle des trois résultats :**
  - tailles : 27,9 Ko, 2,09 Mo et 2,02 Mo ;
  - aucun chemin du PC, nom d'utilisateur, secret ni identifiant de joueur ;
  - une seule adresse web : la bibliothèque d'affichage `vis-network` chargée par `graph.html`.
- Aucune modification du jeu. Aucun commit.

### 09/12/2026 (après-midi) — Export du code dans `Scripts/`
- À la demande du propriétaire : copie en **lecture seule** de tous les scripts actifs de Roblox Studio vers `Scripts/` dans le dépôt.
- **Contenu :** 116 scripts, soit 24 Script, 37 LocalScript et 55 ModuleScript ; 31 049 lignes ; 1 522 308 octets.
- **Organisation :** hiérarchie de Studio ; extensions `.server.luau`, `.client.luau` et `.luau`.
- **Fichiers ajoutés :** `Scripts/INDEX.md` (emplacement d'origine de chaque script), `Scripts/README.md`, `Scripts/export-manifest.json`.
- **Vérification :** 116 / 116 fichiers identiques à Studio (taille, lignes, empreinte FNV-1a), contrôlés dans le dossier de travail puis **relus depuis le PC**.
- **Confidentialité :** aucun secret, aucune adresse web, aucun identifiant de joueur ; seuls des identifiants publics de ressources Roblox. Aucune ligne n'a été masquée.
- **Non exportés**, car inactifs : `ServerStorage` (143 scripts), 50 scripts désactivés `Workspace.GeneratedLayout`, 3 scripts `Animate` des personnages décoratifs.
- **Aucune modification** dans Studio. Script Sync n'est pas activé. Rien n'a été publié. Aucun commit.
- Les empreintes ont dû être recalculées dans Studio : la première version de la fonction perdait en précision numérique. La comparaison finale utilise la version exacte.

### 09/12/2026 — Mémoire permanente du projet
- Accès donné à Claude au dépôt local `grand-casino`, qui est aussi le coffre Obsidian.
- Création de la documentation complète (8 dossiers), de la note [[Accueil]] et de `CLAUDE.md`.
- **Aucune modification dans Roblox Studio** : uniquement des lectures (inventaires, configurations, documents DOC_).
- Le Studio porte désormais l'identifiant `556c41a7-…` (il était `949e86f6-…` le 01/12).
- Décisions D-36, D-37 et D-38 : voir [[Décisions validées]].

### Entre le 01/12 et le 09/12/2026
- Questions du propriétaire sur la différence entre travailler ici et dans Claude Code.
- Conseil de Claude : rester dans cet environnement, une conversation par grande étape, PC allumé (non validé formellement).

### 01/12/2026 — Journée majeure
Ordre reconstitué :
1. **Salon Saphir (décor)**
   - Plan vu de dessus, `SaphirLib`, construction dans l'ancien volume de l'Émeraude.
   - Pavillons Tactics, Network et Control ; 6 bornes ; sanctuaire ; records ; vitrines.
   - `ClientSalonSaphir`, 10 captures de référence.
   - **Apparence validée** par le propriétaire (D-04).
2. **Accès de l'Aile Prestige**
   - `AccesAilePrestige` et `ClientAccesAile`.
   - Accès définitifs ; Saphir = (niveau 25 ou P1) + Maître Rubis.
   - Archive `_AvantAccesSaphir`.
3. **Audit du Salon Rubis**
   - Tests complets.
   - Corrections : limite de débit, changement d'appareil, passerelle.
   - Archive `_AvantAuditRubis`. Voir [[Registre des tests]].
4. **Architecture commune de l'Aile Prestige**
   - Registre des salons et configurations Saphir prêtes.
   - Outil `RetourArriere`, document `DOC_ArchitectureAilePrestige`.
   - Archive `_AvantArchitectureCommune`. Une restauration de test a produit les archives `_AvantRestauration_…`.
5. **Audit économique complet**, à la demande du propriétaire : « avant de poursuivre… faire un point complet sur l'économie ».
6. **Économie V2** (cahier des charges du propriétaire)
   - Installation : `EconomieConfig`, `Recompenses` réécrit, rendement décroissant, coffres, heure néon, compteurs, classement Fortune, `ClientRendement`, document DOC V2.
   - Tests réels. 16 scripts archivés `_AvantEconomieV2`.
   - **Validée vers 21 h 21** (D-15 à D-18).
7. **Sapphire Tactics** (cahier des charges du propriétaire)
   - Config réécrite (10 scénarios) ; règles partagées ; IA à 4 niveaux ; module serveur ; client 3D.
   - Tests réels.
   - Équilibrage : Mage affaibli, Défense à 3 sceaux, Remparts modifié.
   - Correctifs : fuite de mondes, HUD, glyphes, lustre.
   - Archives `_AvantSapphireTactics`.
   - Sauvegarde intermédiaire v363 ⚠️.
8. **Pause demandée vers 22 h 11**, sauvegarde **v373** (D-22). Voir [[Sapphire Tactics - Point de reprise]].

### 30/11/2026 — Épreuve du Cœur de Rubis
- **Vers 0 h 30 : Crimson Code**. Logique, config, serveur et client ; 18 runes ; tutoriel. Archive `_AvantCrimsonCode`.
- **Soir : épreuve finale.**
  - Config, serveur, client ; sanctuaire évolutif ; éveil ; cérémonie.
  - Titre Maître Rubis, Aura de Rubis, 10 000 Crédits et 3 000 XP.
  - Classement `AilePrestige_EpreuveRubis_v1`.
  - Archives `_AvantEpreuveRubis` (11 scripts).
- **Finitions de l'épreuve et de l'aura** : archives `_AvantFinitionsEpreuve` et `_AvantFinitionsAura`.
- **Bot de test** : épreuve gagnée en 149,4 s.
- Notes : défilement de la boutique à corriger (fait ensuite : `_AvantDefilementBoutique`).

## Novembre 2026

### 29/11/2026 — Salon Rubis
- Plan du Salon Rubis. Construction (étape 5A) : décor, 6 bornes, sanctuaire, records, vitrines. `ClientSalonRubis`.
- **Ruby Pulse** (⚠️ date probable : le jeu a pu commencer entre le 24 et le 29/11)
  - Moteur commun `AilePrestigeJeux`, `DonneesAile`, client commun `ClientAilePrestigeJeux`, `InterfaceLuxe`.
  - Revue (`_AvantRevue`) : étoile 2 à 75 000, précision de 40 %, anti-martelage.
- **Ruby Prism** (`_AvantRubyPrism`, puis `_AvantPolishPrism`)
  - Générateur et solveur, 4 difficultés, tutoriel en 6 étapes.
- Souris libérée dans les écrans de l'Aile (`_AvantSourisLibre`) ⚠️ (date estimée).

### 24/11/2026 ⚠️
- Activité enregistrée (14 captures). Contenu probable : **Aile Prestige, étapes 4A et 4B** (Grand Vestibule, Grande Galerie, grand escalier, atrium, mezzanine, balcon ; modèles générés).
- **Date non certaine** pour ces étapes : elles se situent entre le 23/11 et le 29/11.

### 23/11/2026 — Cartes à plusieurs, Credit Rush, thème Macao, Aile Prestige
- **Cartes à plusieurs** au 3e étage (`CartesMulti`) :
  - salle d'attente, huit américain (2 à 10), rami (2 à 6) ;
  - **belote** (`_AvantBelote`) ;
  - 4 salons privés (amis et invitations) ;
  - gains réduits de moitié sans autre vrai joueur ; missions ; XP des compagnons.
  - Archive `_AvantCartesMulti`.
- **Credit Rush** : 4 bornes de la Salle des défis. Les anciennes bornes sont rangées. Archive `_AvantRush`.
- **Rez-de-chaussée, thème Macao** : sol à motifs, chemins vers la boutique et le Neon District, plaque, néon.
- **Aile Prestige, étape 1** : structure provisoire à la place du centre commercial, rangé dans `AvantAilePrestige`. **Plan à 2 niveaux validé** (D-03).

### 22/11/2026 — Compagnons, raccourcis, titres
Notes `NOTES_IdeesFutures` créées ce jour :
- **Allées de l'étage 1** : 544 bornes accessibles.
- **Raccourcis clavier 1 à 9** et rappel Alt (`_AvantRaccourcis`).
- **Œufs en 3D** : 5 modèles (`_AvantOeufs3D`), puis œufs V2 plus grands (`_AvantOeufsV2`).
- **Classement des collectionneurs** (`_AvantCollectionneurs`).
- **Titres payants** : 6 titres prêts, icônes produites (`_AvantTitres`). Pass à créer.
- Liste des idées futures des compagnons (voir [[Idées - Compagnons]]) et de la checklist d'ouverture.

## Avant le 22/11/2026 (dates inconnues) ⚠️

Reconstitution d'après les étapes citées dans `CasinoConfig` et les archives :
- **Ville et casino** : place, fontaines, parkings, quartiers, néons, entrée ; casino de 5 niveaux.
  - Anciennes versions rangées : `AncienNiveau1`, `GrandPalace_V1`, `NeonDistrict_V1`, `PortiqueAvantRefonte`, `Etage2_AvantPokerRoom`, `Etage3_AvantSalleCartes`, `AscenseursRetires`…
  - Passage à la **nuit permanente** (`CycleJourNuit_avant_nuit_fixe`) et nouvelle gestion des lumières (`GestionLumieres_avant_ville`).
- **Économie d'origine, construite par « étapes »** (le contenu des étapes 1 à 3 et 9 n'est pas identifié) :
  - étape 4 : missions et calendrier ;
  - étape 5 : classements ;
  - étape 6 : zones ;
  - étape 7 : jeux du Neon District (`_AvantPhase4` contient `JeuxDefis`) ;
  - étape 8 : Rebirth et Prestige ;
  - étape 10 : événements et tournois.
- **Jeux d'arcade, mode Défi** (`JeuxArcade_avant_defi`), **cartes solo**, **jardin**, **DJ**, **Vault**, **Lounge**, **Palace**.
- **Compagnons, phases 1 à 7** :
  - archives `_AvantPhase1`, `2`, `4`, `5`, `6`, `7` ;
  - versions « sans œufs » archivées : les œufs ont été ajoutés ensuite ;
  - mur des compagnons.
- **Ancien calendrier** (`Quotidien_Ancien`) et ancienne vue du casino (`ClientVueCasino`).
