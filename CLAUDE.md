# CLAUDE.md — Instructions permanentes du projet GRAND CASINO

> Ce fichier est lu **avant chaque intervention** sur le projet. Il fixe les règles de travail validées par le propriétaire du projet et indique les documents à consulter.
> Dernière mise à jour : 19/12/2026 (D-101 à D-120 ; lots B2 et B3 de la table de bluff faits, validation attendue ; place inchangée, version 517).

## 1. Le projet en une phrase

GRAND CASINO est un jeu Roblox (place « Casino royal », placeId 136175970921620, universeId 10777332487). C'est un casino de luxe **sans aucun pari**. On y gagne des Crédits virtuels par l'habileté et la réflexion, puis on progresse : niveaux, zones, compagnons, titres et Aile Prestige.

## 2. Règles absolues (validées par le propriétaire)

Le détail et l'historique de ces règles se trouvent dans [[Règles permanentes de travail]] et [[Décisions validées]].

1. **Aucun pari, aucune mise et aucun hasard dans les gains.**
   - Pas de pay-to-win.
   - Aucun achat de Crédits contre des Robux.
   - Les Robux ne servent qu'à des cosmétiques.
2. **Ne rien détruire.**
   - Avant de modifier un script, l'archiver dans `ServerStorage.AncienneVersionScripts`.
   - L'archive porte le suffixe `_Avant<Etape>` et les attributs `ParentOrigine` et `NomOrigine`.
   - Le décor retiré est rangé dans `ServerStorage`, jamais supprimé.
3. **Ne rien publier.** On sauvegarde la place, on ne publie jamais.
4. **Préserver toutes les données existantes.**
   - Les tests se font avec des **profils de test isolés**.
   - Ne jamais toucher aux données personnelles du propriétaire ni à son profil réel.
5. **Ne jamais présenter un test fictif comme un test réel.**
   - Toujours séparer ce qui a été testé de ce qui ne l'a pas été.
   - Toujours séparer ce qui a été vérifié de ce qui est supposé.
6. **Ne pas modifier les autres bâtiments** quand on travaille sur une zone précise.
7. **L'Aile Prestige reste solo uniquement.**
8. **La protection du Salon Rubis est la priorité absolue.**
9. **Le Salon Saphir a une apparence validée.** Ne plus la modifier sans nécessité.
10. **Économie V2 :**
    - Les paramètres sont validés et restent tels qu'installés.
    - Ne pas toucher au Rebirth ni aux seuils de Prestige pour l'instant.
11. **Ne pas commencer** Sapphire Control ni le Cœur de Saphir sans demande explicite.
    - **Azure Network** : concept validé le 09/12/2026 (D-42, D-43), plan validé (D-46). Étapes 0 à 5 faites (D-47, D-49) ; étape 6 (table holographique) construite le 13/12/2026 (D-52) ; direction artistique validée et finition visuelle faite le 14/12/2026 (D-53, version 404) ; **jalon 2 validé** (D-54). Étape 7 : J2-2 et plan validés (D-55) ; 7a et 7b faites (version 408) ; ~~7c et 7d seulement après validation des maquettes HTML~~ maquettes validées, **7c et 7d faites** (D-56, version 415) et validées (D-57) ; correctifs faits (version 417) ; **étape 7 bis (ergonomie et compréhension) validée et faite** (D-62, version 431 : modules `AzureNetworkClient`, `Interface`, `AzureNetworkConfig` et nouveau `Aides` ; serveur et client commun inchangés) ; ~~**étape 8 (tutoriel) seulement sur accord**, après les parties du propriétaire~~ 7 bis validée par le propriétaire après ses parties (D-63) ; ~~**étape 8 (tutoriel) proposée** (maquettes `Assets/UI/Azure Network/maquettes-8/`) : **ne rien programmer avant son accord**, ni toucher aux profils avant le choix de la mémorisation~~ **étape 8 validée (D-64, option A : champ `Tuto` existant) et faite** (versions 436 et 437 : nouveaux modules `Tutoriel` et `Regles` ; touches bloquées réparées, B-39) ; ~~**validation personnelle du propriétaire attendue**~~ **étape 8 validée sous réserve de ses essais (D-65)** ; finalisation du 15/12/2026 (version 441) : conduits d'une case corrigés (B-59), bandeau Hyper (B-60) ; ~~**propositions présentées, en attente d'accord, rien d'appliqué**~~ propositions **validées (D-66) et faites** (version 444) : options `TUTO_JOUER_DIRECT` et `BOUTON_REGLES` (client commun, Azure seulement), mode « tutoriel » du menu (serveur : 5 min sans activité, 30 min au total, autres jeux à 150 s), K-35, B-61 ; ~~K-37 (Crimson Code) et K-38 (Épreuve Rubis) **proposés, non appliqués**~~ version 444 validée, K-37 et K-38 **corrigés** (D-67, version 447) ; K-36 gardé pour l'étape 10 ; **ne pas commencer l'étape 9** sans accord. Progression obligatoire des difficultés validée (D-58) ; ~~sa mise en œuvre touche le moteur commun : **attendre l'accord** sur le plan présenté~~ **programmée pour Azure Network seulement** (D-59, version 421 : module `ReplicatedStorage.AilePrestige.ProgressionDifficultes`, activé par `CONFIG.PROGRESSION`) ; **ne pas la généraliser** aux autres jeux sans décision du propriétaire, jeu par jeu. Mode test Studio : `ServerScriptService.ModeTestStudio` (~~désactivé par défaut~~ ~~**activé le 14/12/2026 avec l'accord du propriétaire** pour ses essais personnels, D-60, version 423~~ **désactivé le 15/12/2026 à la demande du propriétaire** (D-68) ; ⚠️ sans lui, Play charge le vrai profil du compte Studio : pour tout essai en Play, Claude le réactive pendant l'essai seulement et le désactive avant la sauvegarde ; couleurs du losange K-29 faites pour Azure Network seulement par l'option `NOTES_COULEURS` du client commun, D-61, version 425 ; ne jamais le laisser actif sans accord ; nouveau joueur par défaut, attribut `ToutesDifficultes = true` pour tout ouvrir, à retirer avant sauvegarde). Toute troisième modification du client commun est présentée avant application. Pavillon Network inchangé ; miniature holographique à étudier plus tard. La maquette de l'étape 6 est rangée dans `ServerStorage.AzureNetworkDev`. Chaque étape suivante démarre **seulement sur accord** du propriétaire. Le jeu reste invisible (`STATUT = "a_programmer"`) jusqu'à l'étape 12 ; dans Studio, l'attribut de test `Workspace.AzureNetworkTest` doit être **absent** avant toute sauvegarde.
    - Pour son aspect visuel, consulter les références de `Assets/References/Azure Network/` : s'en inspirer, sans les reproduire (D-44).
    - **15/12/2026 (D-68) : Aile Prestige EN PAUSE.** Reprise du **casino principal**. Point de reprise d'Azure Network : [[Azure Network - Point de reprise]].
12 bis. **Casino principal (D-68, D-69, D-70, D-79, D-80, D-81, D-82 à D-99)** :
    - suivre le dossier d'instructions du propriétaire : sections 01-02 faites ; ~~sections 03 à 13 seulement après son retour~~ **section 03 faite** (D-69, version 460) **et validée** (D-70) ; **section 03 bis** (finitions et identité, D-70) : finitions faites (version 466), complétées en version 471 (D-71 : cage d'ascenseur habillée sur 4 faces, décor seulement ; pilastres d'escalier ; captures faites) ; version 474 (D-72 : balustres O1 validée, K-48 corrigé, B-68 vérifié, captures finales `Tests/Hall/Section 03 bis/final_v474/`) : ~~**validation définitive du propriétaire attendue**~~ **validée définitivement (D-73), point de retour** ; ~~table de bluff et sections 04 à 13 seulement après sa validation visuelle de la section 03~~ **ne pas commencer la table de bluff ni les sections 04 à 13** sans son accord ;
    - ~~**statues, mobilier et cabines d'ascenseur fonctionnelles : propositions seulement**, rien à installer avant son choix~~ **choix faits (D-74)** :
      - **mobilier** M1, M2, M3, M4 et M6 **installé** (versions 480 et 481 : `Workspace.GrandCasino.HallMobilier`, scripts `SiegesHall` et `SiegesHallClient`) ; M5 attendra la rénovation de la boutique ;
      - **statues** : 2 Gardiens A côté entrée, 2 Stratèges C côté scène ; essai en Play fait, **captures en situation puis validation visuelle du propriétaire avant toute installation** (maquettes dans `ServerStorage.HallS03bis_Propositions`) ; D-76 : Gardiens **face à l'entrée**, Stratèges **face à la scène**, captures dans `~/Desktop/Hall-v483.zip`, ~~**toujours ne pas installer** avant sa validation visuelle~~ ; ~~panneaux devant les Gardiens : étude faite (option B recommandée), **ne pas déplacer sans son choix**~~ ; velours bordeaux profond fait (version 485) ; **D-77 : hall validé définitivement, statues installées** (`GrandCasino.HallStatues`, marbre atténué × 0,84), **panneaux en option B**, monogramme GC dans les cabines (version 493) ;
      - **ascenseurs** : principe de l'option C validé ; ~~plan [[Ascenseurs - Plan technique option C]] **en attente de son accord** : **ne pas modifier les scripts des ascenseurs** avant~~ principe et paramètres **validés** (D-76) ; **J1 fait** (version 485 : cabines réversibles `GrandCasino.AscenseursCabines`, masquage `AscenseursCabinesVisibilite`, garde-corps K-44 conservé) ; plan complété (§ 13 à 15) ; ~~**ne pas commencer J2** (ni modifier `AscenseursTeleport`, `ClientAscenseurs`, `ClientLumiereCasino`, ni retirer le garde-corps) avant son examen des captures de J1 et du plan~~ J1 validé, **J2 fait** (D-77, version 493 : serveur `AscenseursCabines` + `Ordonnanceur`, `AscenseursConfig`, `ClientAscenseursCabines`, `AscenseursTeleport` **désactivé**, `ClientLumiereCasino` modifié pour les transits, K-44 ouvert devant les portes ; plan § 16) ; ~~**ne pas commencer J3** (tableau, indicateurs, portes animées côté client, sons, vibration) sans son accord~~ J2 validé, **J3 fait** (D-78, version 508 : K-52 à K-55 corrigés, tableau mural et panneau propres à chaque joueur, portes animées, indicateurs, sons, vibration désactivable ; `GestionLumieres` modifié ; plan § 17 ; captures `~/Desktop/Hall-v508-J3.zip`) ; ~~**ne pas commencer J4** sans son accord~~ J3 validé, statues, mobilier, panneaux, cabines, monogramme, portes et tableau mural validés : **esthétique définitive** (D-79), plus aucune modification architecturale ou décorative sans nécessité fonctionnelle ; **J4 fait** (D-79, version 515 : contraste de l'étage choisi, lisibilité et rappel de destination sur téléphone, interfaces du casino rangées puis rendues, souris libérée en première personne, formulations françaises, K-58 ; archives `*_AvantJ4` ; 13 scénarios multijoueurs sur 15 en solo avec passagers simulés) : ~~**validation définitive du propriétaire attendue**~~ **clôture validée en version 515 (D-80)**, sous réserve des essais multijoueurs et matériels avant publication ([[Checklist avant publication]] § A) ; **D-80 fait** (version 517 : K-59 et K-60 corrigés, archives `*_AvantK59` et `*_AvantK60` ; K-47 expliqué : fenêtre de Studio réduite, la restaurer sans focus avant une capture ; K-63 noté) ; **rénovation du hall clôturée** ; ~~**table de bluff : audit en lecture seule seulement** ([[Table de bluff - Audit préalable]]), **aucune programmation avant validation du propriétaire**~~ **D-81** : clôture du hall validée en version 517 ; audit de la table de bluff validé dans ses conclusions générales ; **lot B0 fait** ([[Table de bluff - B0 (dossier de conception)]], aucun script modifié) ; ~~**présenter les 14 choix un par un et attendre chaque réponse** ; **ne pas commencer B1 sans son accord**~~ ; **D-99 (17/12/2026)** : pendant B0, **B1 et B1 bis ont été faits sur le Mac** (simulations Python, hors Studio) et le propriétaire y a traité les choix C1 à C15 ; ces travaux sont **intégrés au dépôt** (`Tests/Table de bluff/B1/`, 783 fichiers, chemins personnels du Mac masqués, empreintes vérifiées) et **réconciliés** avec B0 ([[Table de bluff - B1 et B1 bis (simulations)]], [[B1-01 Réconciliation B0 et B1]]) ; décisions définitives **D-82 à D-98** (moteur, salon des cartes, entraînement facultatif contre Victoria sans aucune récompense, 32 cartes, cadre des récompenses, égalités, séries, points secrets, inactivité, totem et guidage, maîtres de jeu, déconnexions, conformité, apprentissage, huit valeurs libres sans bluff forcé, décideur tournant, méthode) ; **B0 conservé comme historique** (recommandations dépassées barrées, variante F archivée, maquettes de B0 non modifiées) ; **numérotation des lots du Mac** : B2 règles définitives, spécification et maquettes ; B3 architecture et autorisations ; B4 moteur ; B5 salon, table et Victoria ; B6 interfaces ; B7 économie et essais ; A1 accès, à part ; ~~**ne pas commencer B2 sans son accord**~~ accord donné le 18/12/2026 (D-120) ; **les neuf arbitrages ne sont pas validés** : les présenter un par un et attendre chaque réponse ([[B1-03 Arbitrages avant B2 et défauts des simulations]]) ; ~~**ne pas corriger les deux défauts des simulations (K-64, K-65) sans son accord**~~ **D-100 (17/12/2026)** : étude **B1 ter** (nom de travail) faite sur le PC, **dans les simulations seulement** (copie de travail `Tests/Table de bluff/B1 ter/` ; `B0/` et `B1/` non modifiés) : K-64 et K-65 **corrigés dans le simulateur** (38 et 45 contrôles automatiques), 359 études de B1 bis rejouées, nouvelle campagne, rapport `Rapport-B1-ter.html` et archive `Grand-Casino-Bluff-B1-ter.zip` sur le bureau ; ~~**validation du propriétaire attendue**~~ **D-101 (18/12/2026)** : le nom « B1 ter » et les corrections de K-64 et K-65 dans le simulateur sont **conservés** ; « Aucun arbitrage A à J ou N n'est définitivement validé par ce message » ; **D-102 (18/12/2026)** : après une contre-vérification indépendante de B1 ter (ChatGPT), étude **« B1 quater »** (nom de travail de Claude, non validé) faite sur le PC, **dans les simulations seulement et hors du dépôt** (dossier `Grand-Casino-Bluff-B1-quater` et archive du même nom, sur le bureau ; `B0/`, `B1/` et `B1 ter/` non modifiés) : K-66 (récompenses malgré une exclusion ou un arrêt anticipé) et K-67 (expiration d'un remplaçant non comptée) **corrigés dans le simulateur**, K-68 (indicateurs mélangés) et K-69 (valeurs périmées d'un fichier de B1 ter) traités, 173 contrôles automatiques, comparaison de P1, P6, de la variante « franchise de 3 000 » et d'une piste PT ; **cette étude ne valide rien non plus** : franchise, plafonds, sous-plafonds, seuils d'admissibilité et lectures des dix règles de clôture ambiguës sont des hypothèses ; ~~**présenter le point A en premier**~~, puis les autres un par un ([[Table de bluff - B1 quater (contre-vérification et corrections)]]) ; ~~ne pas recopier le dossier du bureau dans le dépôt sans son accord (Q-24)~~ intégré au dépôt (D-106) ; **D-103 (18/12/2026)** : nom « B1 quater » et corrections de K-66 et K-67 **validés** ; ~~intégration au dépôt **proposée, non autorisée**~~ intégration autorisée et **faite** (D-106) (« Ne réalise pas encore cette intégration ») ; **D-104 (18/12/2026), point A** : plafond réel de 6 500 Crédits bruts par compte sur 60 minutes glissantes, commun à toutes les tables de bluff (**décision de conception, montant provisoire**) ; variante « franchise de 3 000 » = hypothèse privilégiée ; sous-plafonds 5 050 et 6 200 **non validés** ; huit exigences pour le joueur (continuer à jouer après le plafond, rendement connu avant la partie, avertissement discret, temps avant le retour des gains, explication sans accusation, affichage Art déco, effets sur XP, missions, séries et compagnons à étudier, compteur qui suit le joueur) ; **aucune modification technique des profils ni de l'Économie V2** ; ~~**point B présenté le 18/12/2026, réponse attendue**~~ **D-105 (18/12/2026), point B** : exclusion à la troisième expiration cumulée par partie, exclusion après deux consécutives supprimée (D-90 modifiée), compteur commun (Q-13 tranchée), remplaçant compté dans son propre compteur, interface à prévoir en B2 (trois indicateurs Art déco, deux avertissements), délais 15 s / 10 s / prolongation de 10 s **provisoires** ; **D-106 (18/12/2026)** : B1 quater **intégré au dépôt** dans `Tests/Table de bluff/B1 quater/` (fichiers propres seulement, module `chemins.py`, B1 ter relu sans modification dans le dossier voisin, empreintes des 1 194 fichiers relus contrôlées) ; l'archive du bureau reste autonome et ne doit pas être modifiée ; ~~**point C présenté le 18/12/2026 : attendre sa validation avant de poursuivre les arbitrages (D à J)**~~ **D-107 à D-114 (18/12/2026)** : points C à J tranchés (C : H6r indicateur principal d'adaptation, H5 critère historique, **D-98 actualisée** ; D : mort subite A, finalistes, avance stricte ; E : série personnelle en affichage ; F : franchise de 3 000 et plafond de 6 500 provisoires ; G : rotation acceptée pour le prototype ; H : D-82 à D-98 confirmées, T1 à T4 et T6 validés, T5 et montants provisoires, **contradictions à signaler avant toute interprétation** (Q-26) ; I : protections qui suivent le joueur, étude en B3 ; J : joker en maquette) ; **D-115** : accélérer vers une première table jouable, **aucune nouvelle grande campagne de simulations avant une version jouable** ; ~~N2, N3, N5, N7, N8, dix règles de clôture et organisation de B2 à B7 **présentés, validation attendue**~~ ([[Table de bluff - Dernières décisions et organisation de B2 à B7 (proposition)]]) ; **D-116 à D-120 (18/12/2026)** : N2, N3, N5, N7 et N8 **validés** (D-116 : une table au premier jalon, deux avant publication, architecture compatible avec quatre ; Victoria maîtresse de jeu principale, **personnage distinct pour la deuxième table**, Victoria dupliquée pendant les essais seulement ; aucun effet de victoire payant en V1 ; lexique validé) ; contradictions de Q-26 tranchées (D-117 : H5 historique non décisif, H6r principal, première partie sans seuil, siège lié au serveur d'origine, compteurs qui suivent le joueur, XP de victoire qui suit O4r ; **la solution pour Q-25 n'est pas validée**) ; dix règles de clôture (D-118 : recommandations validées, **règle 2 changée**, **règle 3 : annonce neutralisée** si aucun décideur humain admissible n'est disponible ; différences avec le simulateur à documenter, tests ciblés, aucune grande campagne) ; D-119 (victoires réduites par O4r neutres pour les missions, le bonus quotidien et les séries ; entente à trois = risque connu ; critère de 1,25 = indicateur de surveillance ; joker en maquette désactivée ; plafond de 6 500 validé dans son principe, montant provisoire) ; **D-120** : organisation accélérée validée ; **lots B2 et B3 autorisés et faits le 19/12/2026** dans un dossier commun ([[Table de bluff - B2 et B3 (dossier commun)]] : 16 notes ; maquettes `Assets/UI/Table de bluff/maquettes-B2/` ; archive `Grand-Casino-Bluff-B2-B3.zip` sur le bureau du PC, vérifiée après extraction) ; **validation du propriétaire attendue** : ses choix sont regroupés dans [[B2-B3 Décisions restantes]] (Q-27) et **aucune proposition du dossier n'est validée** (noms publics, personnages, table, cartes, travaux du salon, précisions de règles, Q-25, architecture détaillée) ; **ne commencer ni B4 ni B5 sans son autorisation** (« Aucun lancement de B4 ou B5 sans mon autorisation. ») ; suite validée : B4 et B5 en parallèle (première table réellement jouable, **sans récompenses**), B6 (finition), B7 et A1 (économie, accès, deuxième table, essais réels) ; entraînement, tutoriel et totem dynamique **après le deuxième jalon, à ne pas oublier** ; « Aucun achat, téléversement ou dépense de Robux. » ; **l'étude B1 ter ne valide rien** : ses neuf points de configuration sont des hypothèses de travail, ses recommandations et ses dix points d'arbitrage (A à J) sont à présenter un par un ([[Table de bluff - B1 ter (vérification et corrections)]]) ; la cible de 6 500 Crédits bruts par heure (protocole, appliquée par aucun code) reste distincte du plafond de 9 000 Crédits versés de l'Économie V2, **qui ne change pas** ; ne jamais traiter comme acquis ce qui est provisoire ou seulement recommandé ([[B1-02 Décisions C1 à C15 et statuts]]) ; **chaque réalisation technique (accès, stockages, `Profils`, `Statistiques`, totem du hall, Victoria) attend une autorisation séparée** ; option B (moteur indépendant `TablesCroupier`, réutilisable pour les trois tables et la soirée VIP) ~~validée en principe~~ **validée (D-82)**, **aucune modification des anciens jeux de cartes** ; ~~**aucun adversaire contrôlé par ordinateur ajouté aux parties publiques sans son accord**~~ **aucun ordinateur dans les véritables parties** ; seul l'entraînement facultatif contre Victoria est admis, sans aucune récompense (D-84, D-99) ; **accès** : étages 0 à 3 libres dès la première connexion, 4e (VIP) et toit inchangés — décision de conception validée et confirmée (D-99), **scripts d'accès inchangés jusqu'à son accord** : « La modification technique des accès reste soumise à une autorisation séparée » (plan [[B0-02 Accès aux étages]]) ; niveaux, XP et progression conservés pour les récompenses, titres, cosmétiques et contenus exclusifs ; point de reprise [[Ascenseurs - J1 à J4 (cabines collectives)]] ; passerelle Studio `TestAscenseurs` (passagers simulés : `fantomesVider` après chaque essai) ; vrai essai à deux clients, vraie manette, vrai toucher et écoute des sons à faire (K-56, K-57, intervention du propriétaire) ;
      - ~~captures des statues, avant/après du mobilier et mesures de rendu bloquées par K-47 (vue 3D blanche) : à faire dès que le rendu revient~~ captures et mesures **faites** (version 483, `Tests/Hall/D-74 statues et mobilier/`) ; K-49 corrigé (B-75, panneaux d'orientation écartés) ; essai à deux occupants simulé, **vrai essai à deux clients à faire** ; ~~plan des ascenseurs **transmis en entier** au propriétaire, **en attente de son examen**~~ examiné et validé (D-76, D-77) ;
    - ~~premier essai visuel du hall fait (version 451), en attente de son avis~~ essai S01 **validé** (D-69) : [[Hall - Essai visuel S01 et audit]] ; ~~point de reprise : [[Hall - Section 03 (hall et accès)]], en attente de validation~~ ~~**point de reprise : [[Hall - Section 03 bis (finitions et identité)]]**~~ **point de reprise : [[Ascenseurs - J1 à J4 (cabines collectives)]]** ; ~~captures à faire quand la vue 3D de Studio reviendra (K-47)~~ captures avant/après faites sur le Mac (`Tests/Hall/Section 03 bis/`), ~~**validation visuelle du propriétaire attendue**~~ validée (D-73, D-77) ; ~~**prochain point de reprise : [[Table de bluff - Audit préalable]]** (D-80)~~ ~~**prochain point de reprise : [[Table de bluff - B0 (dossier de conception)]]** et [[B0-12 Décisions à prendre]] (D-81)~~ ~~**prochain point de reprise : [[Table de bluff - B1 et B1 bis (simulations)]]** et [[B1-03 Arbitrages avant B2 et défauts des simulations]] (D-99)~~ ~~**prochain point de reprise : [[Table de bluff - B1 ter (vérification et corrections)]]** (D-100, validation attendue)~~ **prochain point de reprise : [[Table de bluff - B2 et B3 (dossier commun)]]** (D-120 : B2 et B3 faits le 19/12/2026, **validation attendue** ; ni B4 ni B5 sans autorisation) et [[B2-B3 Décisions restantes]] (choix regroupés), puis [[Table de bluff - B1 quater (contre-vérification et corrections)]] (~~D-102 : point A à présenter en premier, rien de validé~~ D-103, D-104 : point A tranché ; ~~réponse au point B attendue, puis C à J~~ D-105 : point B tranché ; D-106 : étude intégrée au dépôt ; ~~validation du point C attendue, puis D à J~~ D-107 à D-114 : points C à J tranchés ; ~~D-115 : validation de la proposition attendue~~ D-116 à D-120 : proposition validée), puis [[Table de bluff - Dernières décisions et organisation de B2 à B7 (proposition)]], puis [[Table de bluff - B1 ter (vérification et corrections)]] (D-100, D-101), [[Table de bluff - B1 et B1 bis (simulations)]] et [[B1-03 Arbitrages avant B2 et défauts des simulations]] ;
    - **ne pas généraliser** les retouches du hall aux autres zones avant sa validation ;
    - toujours prévoir un retour en arrière : modules `ServerStorage.AscenseursCabines_Bascule` (ascenseurs J1 et J2, D-76, D-77 ; un seul système d'ascenseur actif à la fois), puis `ServerStorage.HallFinitions_Bascule` (statues et panneaux, D-77), puis `ServerStorage.HallMobilier_Bascule` (mobilier, D-74), puis `ServerStorage.HallS03bis_Bascule` (section 03 bis), puis `ServerStorage.HallS03_Bascule` (section 03, copies dans `HallS03_Originaux`, retraits dans `HallS03_Retires`), puis `ServerStorage.HallEssai_S01_Bascule` (essai S01) — **dans cet ordre** ; points de retour : versions **515 (J4 validé, D-80)**, **508 (avant J4, validée par le propriétaire, D-79)**, **493 (point de retour technique, D-78)**, **485 (avant D-77, demandé par le propriétaire)**, **483 (point de retour technique, D-76)**, 481, **474 (référence visuelle validée, D-73)**, 471, 466, 460, 451 et 448 ;
    - conserver les 50 scripts `GeneratedLayout` et les archives existantes tant que le propriétaire n'a pas décidé ;
    - ne modifier ni l'Aile Prestige, ni l'Arena Royale, ni l'économie, ni les profils, ni les mécaniques de jeu, ni les règles d'accès.
12. **Toujours répondre en français.** Les comptes rendus sont honnêtes et sobres.
13. **GitHub :**
    - Claude n'effectue aucun commit ni push.
    - Le propriétaire gère le dépôt avec GitHub Desktop.
    - Claude ne supprime aucun fichier du dépôt.
14. **Une idée n'est jamais considérée comme validée** sans l'accord explicite du propriétaire.

## 3. À lire avant chaque intervention

| Ordre | Document | Pourquoi |
|---|---|---|
| 1 | [[Accueil]] | Plan de la documentation |
| 2 | [[Décisions validées]] | Ce qui est acquis et ne doit pas être remis en cause |
| 3 | [[Feuille de route]] et [[Tableau Kanban]] | Ce qui est en cours et la prochaine étape |
| 4 | **[[Table de bluff - B2 et B3 (dossier commun)]]** (lots B2 et B3 faits le 19/12/2026, D-120 : règles consolidées, maquettes, propositions visuelles, conformité, architecture, autorisations ; **validation attendue, rien de programmé, ni B4 ni B5 sans autorisation**) et [[B2-B3 Décisions restantes]] (choix regroupés, **rien de validé**), puis **[[Table de bluff - B1 quater (contre-vérification et corrections)]]** (étude du 18/12/2026, D-102 : simulations seulement, ~~hors du dépôt~~ intégrée au dépôt le 18/12/2026 (D-106), K-66 et K-67 corrigés dans le simulateur, nouvelle comparaison économique ; **rien de validé, point A à présenter en premier**) ; points A et B tranchés (D-104, D-105), étude intégrée au dépôt (D-106, `Tests/Table de bluff/B1 quater/`), points C à J tranchés (D-107 à D-114), [[Table de bluff - Dernières décisions et organisation de B2 à B7 (proposition)]] (proposition validée par D-116 à D-120, avec deux écarts), [[Table de bluff - B1 ter (vérification et corrections)]] (étude du 17/12/2026, D-100 : simulations seulement, K-64 et K-65 corrigés dans le simulateur, dix points d'arbitrage ; ~~**validation attendue, rien de validé**~~ nom et corrections conservés, D-101 ; recommandations non validées), [[Table de bluff - B1 et B1 bis (simulations)]] (B1 et B1 bis intégrés, D-99 ; ~~B2 non commencé~~ B2 et B3 faits le 19/12/2026, rien de programmé), [[B1-03 Arbitrages avant B2 et défauts des simulations]] (neuf arbitrages non validés, ~~défauts K-64 et K-65~~ constat des défauts avant correction), [[B1-02 Décisions C1 à C15 et statuts]] (définitif, provisoire, recommandé), [[B1-01 Réconciliation B0 et B1]], puis [[Table de bluff - B0 (dossier de conception)]] (B0 fait, ~~choix en cours~~ conservé comme historique) et [[Table de bluff - Audit préalable]] (validé, D-81), **[[Ascenseurs - J1 à J4 (cabines collectives)]]** (J4 validé sous réserve, D-80 ; hall clôturé), [[Checklist avant publication]] (essais du propriétaire), [[Ascenseurs - Plan technique option C]] (J1 à J3, § 13 à 17), **[[Hall - Section 03 bis (finitions et identité)]]** (validée, D-77), [[Ascenseurs - Étude cabines fonctionnelles]] (proposition), [[Hall - Section 03 (hall et accès)]] (D-69, validé) et [[Hall - Essai visuel S01 et audit]] (D-68, validé) ; [[Azure Network - Point de reprise]] (chantier en pause), puis [[Azure Network - Plan de réalisation]], [[Azure Network - Jalon 1 (étapes 0 à 2)]], [[Azure Network - Jalon 1 bis (étape 3)]], [[Azure Network - Étapes 4 et 5 (intégration au moteur)]] et [[Azure Network - Étape 6 (table holographique)]] ; [[Sapphire Tactics - Point de reprise]] (chantier terminé) | Où reprendre, et ce qui reste à décider |
| 5 | [[Problèmes connus]] | Pièges et défauts connus |
| 6 | La note du domaine concerné (Architecture, Game Design, Économie…) | Détails techniques |

Dans Roblox Studio, la documentation interne se trouve dans les scripts désactivés :
- `ServerStorage.DOC_ArchitectureAilePrestige`
- `ServerStorage.DOC_EconomieGrandCasino_V2`
- `ServerStorage.NOTES_IdeesFutures`

Ces trois scripts restent la référence technique côté Studio. Ce dépôt en est la mémoire structurée.

## 4. Mise à jour obligatoire de la documentation

Quand Claude a accès au dossier `grand-casino`, il **met à jour les notes concernées** après chaque modification importante, chaque correction de bug et chaque décision validée :

| Événement | Notes à mettre à jour |
|---|---|
| Modification de script ou de système | Note d'architecture concernée, [[Journal de développement]] |
| Nouvelle mécanique ou nouveau jeu | Note de Game Design, [[Feuille de route]], [[Tableau Kanban]] |
| Changement économique | [[Économie V2]] (ou la note économique concernée) |
| Décision approuvée par le propriétaire | [[Décisions validées]], avec date et formulation exacte |
| Bug trouvé ou corrigé | [[Bugs - Index]], [[Problèmes connus]] et le test associé dans [[Registre des tests]] |
| Sauvegarde de la place | [[Versions et sauvegardes]] |
| Proposition non validée | [[Idées - Index]] (jamais dans Décisions validées) |

Pour chaque note modifiée :
- changer le champ `maj:` du frontmatter ;
- garder les marqueurs de fiabilité ✅, ⚠️ et 💡 (voir [[Accueil]]) ;
- ne jamais effacer l'historique : barrer (`~~texte~~`) ou déplacer vers l'historique plutôt que supprimer.

## 5. Méthode de travail dans Roblox Studio

- **Connexion :**
  - Roblox Studio passe par le serveur MCP local, à travers l'app Claude sur le PC.
  - Depuis le 13/12/2026, **Claude Code** (VS Code) y accède aussi : serveur `Roblox_Studio`, portée « local » limitée au dossier `grand-casino`, déclaré dans `~/.claude.json` (commande `cmd /c %LOCALAPPDATA%\Roblox\mcp.bat`). La configuration de Claude Desktop n'a pas changé. **Ne pas piloter Studio depuis les deux applications en même temps.**
  - L'identifiant du Studio change d'une session à l'autre : appeler d'abord `list_roblox_studios`.
- **Appels longs :** au-delà d'environ 30 s, l'appel expire.
  - Lancer le travail lourd dans un `task.spawn`.
  - Récupérer les journaux via `_G`.
- **Tests :**
  - Utiliser les passerelles Studio et les profils isolés (voir [[Tests et passerelles Studio]]).
  - Ne jamais tester avec le vrai profil.
- **Après une étape :**
  - Arrêter le mode Play.
  - Sauvegarder la place sans publier.
  - Faire un compte rendu court : ajouté, retiré, testé et comment, non vérifié.
- **Lumières :**
  - Toute nouvelle lumière reçoit l'étiquette `LumiereCasino` (dans le casino) ou `LumiereNuit` (dans la ville).
  - Raison : le moteur ignore les lumières au-delà d'environ 64.

## 6. Accès au dépôt local

- Chemin : `C:\Users\pierr\Documents\GitHub\grand-casino`. Le dépôt est aussi le coffre Obsidian.
- L'accès se donne **par conversation**. Dans une nouvelle conversation, Claude redemande l'accès, ou le propriétaire ajoute le dossier via « Add folder » dans l'app Claude.
- Claude peut créer et remplacer des fichiers, mais pas les supprimer.
- Dossiers :
  - `Documentations/` : 8 sous-dossiers ;
  - `Scripts/` : copie en lecture seule des 116 scripts actifs, exportée le 09/12/2026. Voir `Scripts/INDEX.md` et `Scripts/README.md` ;
  - `Assets/` : références visuelles du projet. Depuis le 09/12/2026, `Assets/References/Azure Network/` contient 3 images et leur note d'analyse. Ce sont des références internes uniquement : ne jamais les utiliser telles quelles dans le jeu. `Assets/UI/Table de bluff/` contient les maquettes HTML de la table de bluff : `maquettes-B0/` (16/12/2026, historique, non modifiées) et `maquettes-B2/` (18/12/2026, D-120 : 32 écrans, quatre appareils, planches de propositions). Ce sont des intentions de conception, pas l'interface du jeu ;
  - `Tests/` : résultats de tests réels. Depuis le 09/12/2026, `Tests/Azure Network/` contient les planches de cartes générées et les données de la campagne (aucune donnée de joueur). Depuis les 16 et 17/12/2026, `Tests/Table de bluff/` contient les simulations **hors du jeu** de la table de bluff : `B0/` (PC), `B1/` (copie des travaux du Mac, D-99 ; voir `B1/LISEZ-MOI.md`) et `B1 ter/` (étude du PC du 17/12/2026, D-100 ; voir `B1 ter/LISEZ-MOI.md` ; elle lit `B1/` sans le modifier). ~~L'étude « B1 quater » du 18/12/2026 (D-102) n'est **pas** dans le dépôt : elle est dans le dossier `Grand-Casino-Bluff-B1-quater` du bureau du PC, sur consigne (« copie de travail indépendante du dépôt ») ; sa recopie dans `Tests/Table de bluff/` attend l'accord du propriétaire.~~ L'étude « B1 quater » du 18/12/2026 (D-102) est **intégrée au dépôt** depuis le même jour (D-106) : `B1 quater/` ne contient que ses fichiers propres et relit, sans les modifier, les fichiers de `B1 ter/` (dossier voisin, à garder côte à côte) ; voir `B1 quater/LISEZ-MOI.md`. Sa version autonome (dossier et archive `Grand-Casino-Bluff-B1-quater` du bureau du PC) reste inchangée. Depuis le 19/12/2026 (D-120), `B2-B3/` contient seulement l'outil qui fabrique l'archive du dossier B2-B3 (`construire_dossier_b2_b3.py`, aucune simulation ; voir `B2-B3/LISEZ-MOI.md`) ; l'archive `Grand-Casino-Bluff-B2-B3.zip` est sur le bureau du PC, hors du dépôt. Ce ne sont pas des tests dans Studio ; les résultats bruts sont exclus de Graphify par `.graphifyignore`.
  - **Images de référence tierces :** elles restent sur le PC et ne sont pas envoyées sur GitHub (`.gitignore`), tant que leurs droits de redistribution ne sont pas établis (D-46).

## 7. Le dossier `Scripts/`

- **Roblox Studio reste la seule référence du code.**
  - `Scripts/` n'est qu'une **copie**.
  - Aucune synchronisation n'est active : ni Script Sync, ni Rojo.
  - Ne jamais modifier ces fichiers en pensant modifier le jeu.
- **Pour lire le code**, `Scripts/` évite d'ouvrir Studio. Avant toute modification, il faut quand même relire le script dans Studio, car la copie peut être périmée.
- **Après une modification de scripts dans Studio**, proposer un nouvel export pour garder la copie à jour.
  - Il se fait en lecture seule.
  - Chaque fichier est vérifié par sa taille, son nombre de lignes et son empreinte FNV-1a calculée dans Studio.
  - Il faut aussi mettre à jour `Scripts/INDEX.md` et `Scripts/export-manifest.json`.
- **Conventions des fichiers :**
  - `.server.luau` pour un Script, `.client.luau` pour un LocalScript, `.luau` pour un ModuleScript ;
  - `Nom/init.<ext>` pour un script qui a des enfants.
- **Confidentialité :** n'exporter ni donnée de joueur ni secret. Faire un contrôle avant chaque export.

## 8. Outils de développement et méthode de travail permanente (ajouté le 09/12/2026)

Le propriétaire a validé ces règles le 09/12/2026 (décision D-39). Elles **s'ajoutent** aux sections 1 à 7 sans les remplacer.

**Environnement installé :**
- GitHub Desktop, pour le dépôt `grand-casino` ;
- Obsidian : le dépôt est le coffre ;
- Visual Studio Code ;
- Claude Code ;
- Graphify ;
- Skills : ~~32 Skills Roblox au 13/12/2026~~ → **40 Skills** depuis l'import du Pack 3 (13/12/2026) : **37 Skills Roblox** et **3 propres au projet**. Voir la section 8.5.

### 8.1 Hiérarchie des sources (de la plus fiable à la moins fiable)

| Rang | Source | Usage |
|---|---|---|
| 1 | **Roblox Studio** | **Source de vérité.** C'est là qu'il faut vérifier toute information importante avant d'agir. |
| 2 | `Scripts/` (copie exportée) | Lire et chercher dans le code sans ouvrir Studio. Elle peut être en retard sur Studio : voir sa date dans `Scripts/INDEX.md`. |
| 3 | Documentation Obsidian (`Documentations/`, `Accueil.md`) | Décisions, historique, fonctionnalités existantes, bugs, feuille de route. |
| 4 | Graphify (`graphify-out/`) | Vue d'ensemble des dépendances et des liens entre code et documentation. **Aide à l'analyse, jamais une preuve.** |

### 8.2 Avant chaque intervention importante
1. Relire ce `CLAUDE.md`.
2. Retrouver dans Obsidian les décisions, l'historique et les fonctionnalités concernées : [[Accueil]], [[Décisions validées]], [[Feuille de route]], [[Problèmes connus]], note du domaine.
3. Pour une question de dépendances (qui appelle quoi, quel module dépend de quel autre, impact d'une modification), consulter `graphify-out/GRAPH_REPORT.md`, puis `graphify-out/graph.json` si besoin.
4. **Vérifier toute information importante directement dans les scripts, puis dans Roblox Studio.**
5. Choisir et charger les Skills utiles, selon la section 8.5 (un principal, un ou deux d'appoint au plus).

### 8.3 Limites connues de Graphify
Elles ont été constatées sur le graphe du 09/12/2026 : 1 751 nœuds, 3 991 liens, 107 communautés.
- **10 % des liens sont « INFERRED »**, c'est-à-dire déduits par le modèle, et 2 sont « AMBIGUOUS ». Ils sont à vérifier avant de s'en servir.
- **Luau est mal résolu.** Des alias locaux de même nom dans des modules différents sont confondus : `K.tween()` reçoit 38 appels déduits venant de plusieurs clients. Les `require(...)` passant par `game:GetService(...)` et `:WaitForChild(...)` sont souvent non résolus et produisent des nœuds « externes ». Les liens réseau (RemoteEvent, BindableFunction) et les attributs Roblox ne sont pas vus.
- **Analyse syntaxique partielle de Luau** (constaté le 09 et le 10/12/2026) : l'analyseur ne reconnaît pas toute la syntaxe Luau (types, certaines formes de fonctions et de tables). Il s'arrête alors dans le fichier et n'en extrait qu'une partie.
  - 13 scripts concernés au 09/12, dont `SG.luau`, `CrimsonCodeClient.luau`, `SapphireTacticsRegles.luau`.
  - 4 au 10/12 : `AzureNetworkLogique.luau`, `Generateur.luau`, `SapphireTacticsClient/init.luau`, et surtout `Solveur.luau`, dont **une seule fonction** est extraite.
  - 8 fichiers ne donnent **aucun symbole** : modules de pure configuration ou de données, par exemple `AzureNetworkConfig.luau`, `Salons/Rubis.luau`, `EconomieServeur.server.luau`.
  - **Conséquence :** pour ces fichiers, le graphe est incomplet. Lire le script lui-même.
- Le graphe décrit **la copie `Scripts/` et la documentation à la date de l'analyse**, pas l'état actuel de Studio.
- Une absence de lien dans le graphe ne prouve pas qu'il n'y a pas de dépendance.
- Les chiffres ci-dessus datent du graphe du 09/12/2026. Au 10/12/2026, après la mise à jour incrémentale, le graphe compte 1 810 nœuds, 4 192 liens et 104 communautés. **On ne relance jamais une analyse pour actualiser ces chiffres** (D-48).

### 8.4 Après chaque modification dans Studio
1. Exporter **à nouveau, en lecture seule, les scripts concernés** vers `Scripts/`. Vérifier taille, lignes et empreinte. Mettre à jour `Scripts/INDEX.md` et `Scripts/export-manifest.json`.
2. Mettre à jour les **notes Obsidian** concernées (section 4).
3. Si le changement est **structurel**, mettre à jour Graphify : nouveau module, script déplacé ou renommé, nouvelle dépendance importante, nouveau système.
   - Utiliser la **mise à jour incrémentale** plutôt qu'une reconstruction complète. Vérifier la commande exacte dans l'aide de l'outil avant de l'utiliser.
   - Une petite correction interne à une fonction ne justifie pas de mise à jour.
   - Ne versionner que les trois résultats finaux (voir 8.6).

### 8.4 bis Règles d'économie de Graphify (décision D-48 du 10/12/2026)
Objectif : **économiser au maximum les tokens sans sacrifier la fiabilité.**
- **Prochaine mise à jour : seulement après la finalisation complète d'Azure Network.** Aucune analyse avant.
- **Exclusions :** les images de référence et les planches de tests sont exclues par `.graphifyignore`. Elles restent dans leurs dossiers.
- **Code d'abord, sans modèle de langage :** l'analyse du code est structurelle (AST) et gratuite. Quand seuls des scripts ont changé, ne pas lancer d'analyse sémantique.
- **Documents :** ne réanalyser que les notes réellement nécessaires.
  - Le cache évite de relire les notes inchangées.
  - Une note modifiée pour un simple détail peut attendre la mise à jour suivante.
  - Donner aux agents la liste exacte des identifiants de notes et de scripts : le 10/12, elle a fait passer les liens cassés de 155 à 0.
- **Commandes (Graphify 0.9.129) :**
  - `graphify update` ne réanalyse **que le code**. Pour des notes modifiées, suivre le parcours `--update` du skill graphify.
  - Toujours passer par l'interpréteur de `graphify-out/.graphify_python`, avec `python -m graphify ...`, car Windows bloque `graphify.exe` (contrôle d'applications). Ne pas désactiver cette protection.
- **Protections contre la perte de données :** ne jamais les contourner à l'aveugle.
  - Quand `to_json` refuse d'écraser `graph.json`, vérifier d'abord que les nœuds absents viennent **uniquement** des fichiers réanalysés. Seulement ensuite, forcer l'écriture.
  - Les **fichiers temporaires ne sont supprimés qu'après vérification** que `graph.json`, `graph.html` et `GRAPH_REPORT.md` sont écrits et cohérents entre eux : même nombre de nœuds, et aucun chemin absolu dans les fichiers versionnés.
  - Le 10/12/2026, un nettoyage lancé trop tôt avait laissé le rapport en avance sur le graphe. Tout a été reconstruit depuis le cache, sans perte.

### 8.5 Utilisation intelligente des Skills (décision D-50 du 13/12/2026)

> [!important] Priorité
> **Les décisions de GRAND CASINO et les règles de ce fichier priment toujours sur les recommandations d'un Skill.** Quand un Skill propose autre chose (bibliothèque externe, monétisation, échanges entre joueurs, réécriture), la décision du projet s'applique et l'écart est signalé.

**Avant chaque intervention importante :**
1. Identifier les compétences nécessaires (code, interface, économie, décor, sécurité, tests, etc.).
2. Sélectionner **un Skill principal**, plus au besoin **un ou deux Skills d'appoint**, avec le tableau ci-dessous. Les charger avec l'outil Skill.
3. Appliquer leurs recommandations **compatibles** avec les décisions du projet.
4. Indiquer en une ligne, dans le compte rendu, les Skills réellement chargés.
5. Signaler un Skill nécessaire mais indisponible, puis continuer avec le plus proche.

**Économie de quota :**
- Ne jamais charger tous les Skills. Pas plus de **3 par intervention**, sauf besoin réel.
- Un Skill déjà chargé dans la conversation n'est pas rechargé. Ses consignes restent en vigueur.
- Pas de Skill pour une question simple, une correction minime ou une simple mise à jour de documentation.
- Éviter les analyses redondantes. Ne relire que les fichiers utiles.
- Ne pas lancer d'agents parallèles sans nécessité (le Skill `deep-research` en lance : à éviter sauf demande).
- Graphify : appliquer la section 8.4 bis (D-48).
- **`Roblox Game Pipeline` : réservé à l'activation manuelle du propriétaire.** Ne jamais l'utiliser de soi-même. ~~Il n'était d'ailleurs pas installé dans la session du 13/12/2026.~~ Installé depuis le Pack 3 (13/12/2026), avec `disable-model-invocation: true` : seul le propriétaire peut le lancer (D-51).

#### Skills à usage réservé (décision D-51 du 13/12/2026)

| Skill | Usage |
|---|---|
| `roblox-vfx` | Particules, effets lumineux, pouvoirs, récompenses et animations visuelles. Utilisable de soi-même quand c'est pertinent. |
| `roblox-ui-maker` | Interfaces premium, menus, HUD et compatibilité mobile. **Toujours en respectant la direction artistique existante de GRAND CASINO** : elle sert de style de référence, à la place du style « stud » par défaut du Skill. |
| `roblox-trailer` | Bandes-annonces et contenus promotionnels, **uniquement sur demande du propriétaire**. |
| `roblox-game-score` | Compositions musicales, **uniquement quand ses dépendances seront disponibles** (générateur local `claude-music` / ACE-Step) **et sur demande**. |
| `roblox-game-pipeline` | **Activation manuelle uniquement** par le propriétaire. |

**Copies locales et synchronisées :** ces 5 Skills existent en double, dans `~/.claude/skills/` (copie locale) et dans la copie synchronisée. La copie locale est celle que la session utilise. Les fichiers actifs sont identiques dans les deux copies, et les correctifs Windows y sont conservés. **On garde les deux copies** (D-51). Leurs scripts Python passent par `python3`, l'environnement `roblox-skills-py313` qui contient NumPy et Pillow.

#### Tableau par domaine

| Domaine | Skill principal | Appoint (si utile) |
|---|---|---|
| Programmation Luau, refactorisation | `roblox-luau` | `roblox-ultimate-developer` |
| Architecture, emplacement du code, réplication | `roblox-architecture` | `roblox-ultimate-developer` |
| Création ou conception d'un mini-jeu | `casino-game-designer` | `roblox-game-systems`, `roblox-game-ux` |
| Construction 3D, éclairage, effets du monde | `roblox-world-building` | `premium-world-builder` |
| Décor de GRAND CASINO (ajout, retouche) | `grand-casino-ajout-decor` | `premium-world-builder`, `roblox-world-building` |
| Plan des lieux, parcours, zones, repères | `roblox-world-level-design` | `premium-world-builder` |
| Interfaces premium : création ou refonte de menus, HUD, écrans, compatibilité mobile (D-51) | `roblox-ui-maker` (direction artistique de GRAND CASINO) | `roblox-ui`, `roblox-game-ux` |
| Interfaces : petite retouche ou correction d'un écran existant | `roblox-ui` | `roblox-game-ux` |
| Expérience utilisateur, accueil des nouveaux joueurs | `roblox-game-ux` | `roblox-ui`, `roblox-input` |
| Commandes (clavier, tactile, manette), caméras | `roblox-input` | `roblox-game-ux` |
| Animations, personnages, interpolations | `roblox-characters-animation` | `roblox-animation-audio-feedback` |
| Effets visuels : particules, effets lumineux, pouvoirs, récompenses, animations visuelles (D-51) | `roblox-vfx` | `roblox-animation-audio-feedback`, `roblox-world-building` |
| Ressenti (retours visuels, sonores, récompenses) | `roblox-animation-audio-feedback` | `roblox-vfx` (effets visuels) |
| Musiques et bruitages | `roblox-audio` | `roblox-animation-audio-feedback` |
| Composition musicale originale (sur demande, dépendances requises) | `roblox-game-score` | `roblox-audio` |
| Bande-annonce, contenu promotionnel (sur demande seulement) | `roblox-trailer` | — |
| Économie de Crédits, courbes, sources et dépenses | `roblox-economy-balancing` | `casino-game-designer` |
| Progression, missions, succès, collections, prestige | `roblox-quest-progression-systems` | `roblox-economy-balancing` |
| Sauvegarde, classements, DataStore | `roblox-data-stores` | `roblox-security-economy` |
| Échanges client-serveur | `roblox-networking` | `roblox-security` |
| Sécurité, anti-triche | `roblox-security` | `roblox-security-economy`, `roblox-networking` |
| Sécurité de l'économie (récompenses, achats, inventaire) | `roblox-security-economy` | `roblox-data-stores` |
| Multijoueur, social (tables de cartes, classements) | `roblox-social-systems` | `roblox-security-economy` |
| Plusieurs places ou serveurs (non utilisé à ce jour) | `roblox-teleport-matchmaking` | `roblox-data-stores` |
| Physique, détection de contact, rayons | `roblox-physics` | — |
| Personnages non joueurs (PNJ) | `roblox-npc-ai` | `roblox-characters-animation` |
| Combat (non prévu dans GRAND CASINO) | `roblox-combat-systems` | `roblox-security` |
| Optimisation, latence, mémoire | `roblox-performance` | — |
| Optimisation et essais sur mobile | `roblox-mobile-playtest` | `roblox-performance`, `roblox-ui` |
| Tests | `roblox-testing` | `roblox-studio-mcp` |
| Correction de bugs | `roblox-debugger` | `roblox-code-review` |
| Relecture de code, audit avant publication | `roblox-code-review` | `roblox-security` |
| Pilotage de Studio par MCP | `roblox-studio-mcp` | — |
| Fidélisation équitable | `roblox-retention-monetization` | `roblox-quest-progression-systems` |
| Monétisation équitable (sur demande seulement) | `roblox-monetization-optimization` | `roblox-retention-monetization` |
| Mesures et statistiques | `roblox-analytics-instrumentation` | — |

#### Autres Skills de la session (hors jeu)

| Skill | Quand l'utiliser |
|---|---|
| `docs`, `docx`, `pdf`, `pptx`, `xlsx` | Documents, présentations et tableaux demandés par le propriétaire (format nommé ou artefact) |
| `file-reading`, `pdf-reading` | Lire un fichier joint dont le contenu n'est pas déjà visible |
| `dataviz` | Graphique ou tableau de bord (statistiques de tests, économie) |
| `frontend-design`, `artifact-design`, `artifact-diagramming`, `artifact-capabilities`, `artifact-emulator` | Pages et schémas publiés comme artefacts |
| `built-in-browser`, `chrome-browser`, `claude-in-chrome` | Navigation sur un site (documentation Roblox, Creator Hub) quand la recherche web ne suffit pas |
| `computer-use` | Agir dans une application du PC autre que Studio (Studio passe par son MCP) |
| `deep-research` | Recherche approfondie, sur demande explicite (lance des agents) |
| `skill-creator` | Créer ou améliorer un Skill, sur demande |
| `video-making` | Vidéo de présentation, sur demande |
| `product-self-knowledge` | Question sur les produits Anthropic (Claude Code, offres, limites) |
| `explain-usage` | Question sur la consommation de la session |
| `google-workspace`, `morning`, `import-memory`, `setup-claude`, `cowork-plugin`, `plugin-authoring` | Hors projet. `google-workspace` et `morning` demandent des connexions absentes à ce jour |

#### Doublons et préséances
- **Code :** `roblox-luau` et `roblox-architecture` sont plus précis et plus récents que `roblox-ultimate-developer` (généraliste). Utiliser ce dernier seulement en appoint.
- **Bugs :** `roblox-debugger` pour un diagnostic ; `roblox-code-review` pour une relecture ou un audit.
- **Sécurité :** `roblox-security` pour les échanges et l'anti-triche ; `roblox-security-economy` pour la valeur (Crédits, récompenses, sauvegarde).
- **Décor :** `grand-casino-ajout-decor` (méthode du projet) l'emporte sur `premium-world-builder` et `roblox-world-building`.
- **Effets visuels :** `roblox-vfx` l'emporte sur la partie « particules » de `roblox-world-building`. Les nouvelles lumières gardent l'étiquette `LumiereCasino` ou `LumiereNuit` (section 5).
- **Interfaces :** `roblox-ui-maker` pour créer ou refaire un écran ; `roblox-ui` pour une retouche. La direction artistique de GRAND CASINO l'emporte sur le style par défaut de `roblox-ui-maker`.
- **Économie et fidélisation :** `casino-game-designer` pour un mini-jeu ; `roblox-economy-balancing` pour les chiffres ; `roblox-retention-monetization` et `roblox-monetization-optimization` se recoupent : prendre le premier par défaut.
- **Navigateurs :** `chrome-browser` et `claude-in-chrome` couvrent le même Chrome ; préférer le navigateur intégré (réglage du propriétaire).

#### Recommandations des Skills écartées par les décisions du projet
- **Aucun pari, aucune mise, aucun hasard dans les gains** (D-01), aucun achat de Crédits contre des Robux, aucune pression d'achat (pas d'urgence artificielle ni d'offre limitée « FOMO »), aucun avantage payant. Les passages sur les passes de jeu, les boosts payants et les offres limitées ne s'appliquent **pas** sans décision du propriétaire.
- **Aile Prestige solo uniquement** (D-02) : pas d'échange, de don ni de commerce entre joueurs (parties « trading » et « gifting »).
- **Sauvegarde :** le projet garde son module `Profils` (verrou de session, migrations). Ne pas introduire `ProfileStore` sans décision.
- **Outils et bibliothèques externes** (Rojo, Wally, Knit, Jest Lua, TestEZ, Lune, run-in-roblox, Zap, Blink, React-lua, Fusion, Vide, StyLua, Selene) : **absents** du projet et de la session. Ne pas les introduire sans accord. Les tests passent par Studio et son MCP (`roblox-studio-mcp`).
- **Réécritures :** préférer de petits changements (section 5 de ce fichier), avec archivage préalable.
- **Mode strict `--!strict` :** l'ajouter seulement aux nouveaux modules, jamais par réécriture massive de l'existant.

#### Liens vers des Skills absents
Les Skills Roblox renvoient à 15 Skills **non installés**. On utilise alors l'équivalent indiqué :

| Renvoi absent | Équivalent installé |
|---|---|
| `roblox-playtest-qa` | `roblox-testing`, `roblox-mobile-playtest` |
| `roblox-performance-optimization` | `roblox-performance` |
| `roblox-datastore-persistence` | `roblox-data-stores` |
| `roblox-debugging-bugfix`, `roblox-triage` | `roblox-debugger` |
| `roblox-monetization` | `roblox-monetization-optimization` |
| `roblox-ui-implementation` | `roblox-ui` |
| `roblox-analytics-liveops`, `roblox-liveops-roadmap` | `roblox-analytics-instrumentation`, `roblox-retention-monetization` |
| `roblox-policy-compliance` | aucun : vérifier les règles Roblox sur le Creator Hub (recherche web) |
| `roblox-open-cloud`, `roblox-tooling`, `roblox-ts`, `roblox-text-chat`, `roblox-to-issues` | aucun (non utilisés par le projet) |

Inventaire détaillé : [[Inventaire des Skills (13-12-2026)]].

### 8.6 GitHub et publication
- **Ne jamais publier le jeu** sans l'autorisation explicite du propriétaire.
- **Aucun commit ni push** sans son accord.
- Le `.gitignore` versionne uniquement `graphify-out/GRAPH_REPORT.md`, `graph.json` et `graph.html`. Caches, manifeste, coûts et fichiers internes de Graphify restent locaux.
- **Avant de proposer de versionner** de nouveaux résultats Graphify ou un nouvel export, vérifier deux choses :
  - leur **taille** (au-delà de 50 Mo par fichier, GitHub avertit ; au-delà de 100 Mo, il refuse) ;
  - leur **confidentialité** : chemins absolus du PC, nom d'utilisateur, secrets, identifiants de joueurs.
- **Ne modifier aucun élément du jeu** quand la demande ne porte que sur les outils ou la documentation.

## 9. Mode de travail au quotidien (ajouté le 09/12/2026, décision D-40)

- **Où :** le développement se fait principalement depuis la conversation **Claude Desktop**, avec Roblox Studio.
- **Automatisme :** Claude utilise de lui-même, sans rappel, les outils et Skills pertinents :
  - `CLAUDE.md` ;
  - Obsidian ;
  - Graphify, uniquement si c'est utile et sans relancer d'analyse complète inutile ;
  - export des scripts ;
  - Skills Roblox, choisis selon la section 8.5 (jamais tous à la fois).
- **Après chaque intervention**, Claude tient à jour, sans qu'on le lui demande :
  - les scripts exportés ;
  - les notes concernées ;
  - la [[Feuille de route]] et le [[Tableau Kanban]] ;
  - les [[Décisions validées]] ;
  - le [[Bugs - Index]], les [[Problèmes connus]] et le [[Registre des tests]] ;
  - le [[Journal de développement]] et les [[Versions et sauvegardes]].
- **Ce que Claude signale au propriétaire** se limite à trois cas :
  - une intervention manuelle nécessaire : approuver un accès, tester à deux joueurs, utiliser un téléphone ou une manette, écouter un son ;
  - une autre application à ouvrir ;
  - le moment opportun pour une **sauvegarde GitHub** (commit et push faits par le propriétaire).

  Le reste n'est pas détaillé : le propriétaire se concentre sur la création du jeu.
- **Toutes les règles de sécurité et de publication restent en vigueur :** aucun pari, ne rien détruire, profils isolés, rien publié, aucun commit, Studio source de vérité.
