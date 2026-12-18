---
type: bug
statut: verifie
maj: 2026-12-19
source: DOC V2 sections E et F, NOTES_IdeesFutures (audit Rubis), référence de test du 01/12/2026, note de reprise Sapphire Tactics
tags: [grand-casino, bug, systeme/tests]
---

# Registre des tests

Retour : [[Bugs - Index]] · Outils : [[Tests et passerelles Studio]].

> [!important] Règle 🔒
> Seuls les tests **réellement exécutés** figurent comme « réalisés ». Ils ont tous été faits dans **Roblox Studio (Play)**, avec des **profils de test isolés**, sauf mention contraire.

## Économie V2 (01/12/2026)

### Réalisés ✅
- Profil neuf à 1 000 (DataStore simulé en mémoire) ; rechargement sans second versement de départ ; profil existant non modifié.
- Verrou de session : chargement et écriture refusés depuis un autre serveur.
- 6 exemples de tranches : 3 000 → 3 000, 6 000 → 6 000, 8 000 → 7 000, 10 000 → 8 000, 12 000 → 8 500, 14 000 → 9 000.
- Franchissement des seuils 100/50 et 50/25 dans un même versement.
- Plafond de 9 000 : gain et XP à 0.
- Récupération progressive avec l'horloge décalée, à la seconde annoncée. Fenêtre vidée après 62 min.
- Reconnexion et autre serveur : fenêtre conservée. Reprise de l'ancien plafond V1.
- Missions et coffres versés au plafond (sources distinctes).
- Coffres :
  - coffre déjà ouvert refusé ;
  - coffre non marqué ouvert si le versement est impossible, puis versé ;
  - 5 ouvertures simultanées = 1 versement.
- 30 gains simultanés ≤ 9 000. Maximum de catégorie respecté.
- Valeurs NaN, négatives et infinies refusées. 10 000 maximum par opération.
- Achats : double achat, 4 achats simultanés = 1, solde insuffisant, objet indisponible.
- Fortune inchangée pour les types test, remboursement, restauration et admin.
- **Huit américain réel** : victoire 500 via le rendement, défaite 0.
- Interface : pastille, détail, ligne néon.
- Performances : environ 0,05 ms par gain, 0,01 ms par état.
- **Vrai profil identique après les tests.**

### À faire ⏳
- [ ] Abandon d'un jeu d'arcade en vraie partie (la passerelle `TestArcade` ne trouve plus de borne).
- [ ] Défis du Neon District en vraie partie ; heure néon réelle.
- [ ] Cartes à plusieurs avec plusieurs vrais joueurs (règle des 3 coups).
- [ ] Jardin, Vault et Lounge par les vraies invites de proximité.
- [ ] Changement de serveur réel (jeu publié).
- [ ] Écriture du classement « Fortune cumulée » (désactivée en Studio pour les profils de test).
- [ ] Pastille de rendement sur mobile.

## Salon Rubis

### Référence avant l'architecture commune (01/12/2026) ✅
| Test | Résultat |
|---|---|
| Ruby Pulse Normal (bot, entrées réelles) | 2 étoiles : 400 + 800 Cr, 150 + 250 XP ; record 75 320 ; tutoriel marqué ; vitesse de marche restaurée |
| Ruby Prism Normal (1 énigme) | 1 étoile, 400 Cr / 150 XP, record 1 000 ; la partie se termine seule |
| Crimson Code Normal (bot) | 1 étoile, 400 / 150, record 7 782 |
| Accès | 14 étoiles : épreuve refusée ; niveau 10 : refusé ; niveau 1 + Prestige 1 : accepté |
| 15 étoiles | Éveil activé, puis animation cliente jouée une fois |
| Épreuve complète (bot, 186 s) | Victoire avec 3 vies en 149,4 s ; titre Maître Rubis et `aura_rubis` ; 10 000 Cr / 3 000 XP en **une seule** ligne ; cérémonie ; record |
| Profil réel | Crédits 8 691, niveau 16, historique 92, titres inchangés, inventaire vide (seulement +15 XP de temps de jeu passif) |

### Audit du Salon Rubis (01/12/2026) ✅
- 6 bornes : ouverture, partie, libération.
- 15 étoiles obtenues en jouant (bots de test).
- Éveil, épreuve gagnée, cérémonie, récompenses uniques, **rejeu sans doublon**.
- Relecture du DataStore (magasin de test).
- Entrées réseau invalides : aucune erreur serveur.
- Mémoire stable sur 13 parties.
- Déplacements à pied.

### Non testable dans Studio
- Vraie manette, vrai écran tactile.
- Deux joueurs simultanés.
- Vrai Rebirth (effets simulés sur une copie).
- Écriture du classement mondial réel.

## Azure Network, étape 6 : table holographique (13/12/2026)

Tests faits dans **Roblox Studio en mode édition** (aucun joueur, aucun profil, aucune donnée concernés). Détail : [[Azure Network - Étape 6 (table holographique)]].

### Réalisés ✅
- **Construction** de la maquette sans erreur ; les **9 conduits** de démonstration sont acceptés par `AzureNetworkLogique.Poser`.
- **Comptage** : 533 pièces, 24 faisceaux, 1 lumière (étiquetée `LumiereCasino`), 0 particule, 56 billboards.
- **Captures** en mode édition : vue du joueur, vue générale, gros plans des 6 éléments, pied de la table.
- **Sens des chevrons** : pointe vers la destination (vérifié sur captures) ; défilement vers la destination estimé par deux captures à 2,5 s d'écart (⚠️ mesure approximative).
- **Non-régression** : 126 scripts existants identiques (empreinte FNV-1a), `STATUT = "a_programmer"`, attribut `AzureNetworkTest` absent avant la sauvegarde.
- **Export** des 5 nouveaux modules : taille, lignes et FNV-1a identiques à Studio.

### Non testés ⚠️
- Le monde en **mode Play** (pas encore branché : étape 7).
- **Vrai téléphone** et images par seconde : seule une simulation calculée a été faite.
- Validation visuelle du propriétaire (jalon 2). → ✅ Direction artistique et structure validées le 14/12/2026 (D-53), finition demandée.

### Mesure du décalage de sélection K-30 (14/12/2026, avant l'étape 7 bis)

Play Studio, mode test, partie Normal (fenêtre 1215 × 764, barre Roblox 58 px, caméra inclinée de 58°, champ de vision 64). Pour chaque nœud, cinq hauteurs (0,5 à 6 studs) projetées à l'écran, puis un appui envoyé par la commande de test `toucher`, une fois avec la position que donne vraiment la souris (écran moins 58 px), une fois avec la position d'écran exacte. Lecture seule : rien n'a été modifié.

**Résultats ✅ (mesurés)**
- Position réelle de la souris : appui au pied d'une tour = **aucune sélection** pour les 6 tours ; appui sur la case vide **devant** = sélection de la tour située derrière.
- Position d'écran exacte : la tour est sélectionnée de 0,5 à 2 studs de hauteur seulement ; à 3,5 studs et plus, rien, ou la tour de la rangée de derrière.

**Non testés ⚠️**
- ~~Vraie souris et vrai téléphone (le toucher suit le même chemin dans le code).~~ Vraie souris testée à l'étape 7 bis (ci-dessous) ; vrai téléphone toujours non testé.

### Couleurs du losange K-29 (14/12/2026, D-61, version 425)

Play Studio, `ModeTestStudio` activé (profil en mémoire, profil de test de l'Aile). Captures et vidéo : `Tests/Azure Network/Losange K-29 (captures)/`.

**Réalisés ✅**
- **Rang S, victoire réelle** (Normal, plan optimal, intentions réelles) : lettre or, reflet qui balaie la lettre, pulsation, halo, étoile à huit branches qui tourne, éclats dorés et son (capture 01, vidéo 12). La cérémonie « Nouvelle difficulté » passe par-dessus puis laisse l'animation visible (capture 11, première version).
- **Rangs A, B, C** : affichés sur ce même bilan réel par la passerelle de test `bilanNote`, qui **remplace seulement la lettre** (affichage local, rien d'envoyé au serveur) : bleu saphir avec léger reflet, argent, bronze (captures 02 à 04). Ce ne sont pas des parties réellement notées A, B ou C.
- **Tiret gris, abandon réel** : gris, sans dégradé ni animation (capture 05).
- **Arrêt des animations** (compteur `noteAnim` du client) : 1 pendant un bilan S, 0 après MENU, après REJOUER (partie relancée) et après QUITTER (écran fermé, aucun reste de lettre) ; un nouveau bilan arrête le précédent (compteur resté à 1) ; 0 pour B, C et le tiret.
- **Cinq autres jeux** (Ruby Pulse, Ruby Prism, Crimson Code, Sapphire Tactics, Épreuve du Rubis) : partie lancée puis abandonnée ; lettre avec le dégradé doré d'origine, contour d'origine, aucun reflet, aucune animation ajoutée (captures 06 à 10). Leur configuration ne déclare pas `NOTES_COULEURS`.
- Console sans erreur. Serveur, règles, récompenses et économie non modifiés (aucun script serveur touché).

**Non testés ⚠️**
- Parties réellement notées A, B ou C (rendu vérifié par la passerelle seulement).
- Son et fluidité sur un vrai téléphone ; manette.

### Étape 7 bis : sélection, connexions, aides (14/12/2026, D-62, version 431)

Play Studio, `ModeTestStudio` activé, profil de test isolé de l'Aile (niveau 60, toutes difficultés), économie simulée. Fenêtre 1215 × 764, barre Roblox 58 px. Captures : `Tests/Azure Network/Etape 7bis/` (01 à 09).

**Repère des coordonnées ✅ (mesuré)** : l'outil d'entrée de Studio envoie les coordonnées dans le repère des entrées (`InputObject.Position`, barre Roblox exclue) ; `GetMouseLocation()` donne la même position **+ 58 px**. Le code compare `InputObject.Position` à `Camera:WorldToScreenPoint` / `ScreenPointToRay` (même repère) : **aucun décalage fixe**, l'écart suit `GuiService` tout seul. Un premier essai, envoyé avec +58 px par erreur de méthode (27/30), est **écarté**.

**Réalisés avec de vrais clics de souris ✅**
- **Sélection** : 30 clics réels sur 6 tours × 5 hauteurs (socle à badge), Normal 5×5 : **30/30** bonne tour.
- **Glissement souris** B3 → B5 : aperçu pendant le glissement (fiche « Nouveau conduit »), conduit posé au relâchement. B3 → E2 (non aligné) : **rien posé**, message « … ne sont pas alignés … Rien n'a été posé. »
- **Méthode classique** (clic source, clic destination) : pose directe, inchangée depuis l'étape 7 (aperçu au survol).
- **Mode tactile forcé** (`appareil tactile`, gestes à la souris) : glissement → carte de pose avec confirmation, **rien posé** ; vrai clic sur **Poser** (63 × 44) → posé. Appui source puis destination → aperçu seulement.
- **Diagnostic** : vrai clic sur « Voir » (Phare B4, Hyper) → contour, sélection, vue rapprochée.
- **Victoire réelle** Normal (plan du serveur de test) → écran de résultats S, profil isolé (capture 06). Console sans erreur.

**Réalisés par la passerelle de test (mêmes fonctions du jeu, sans geste réel) ✅**
- Sélection à 3 zooms : Normal 71/72 ; Hyper 7×7 151/153. Les 3 écarts sont des **socles masqués** par la tour de devant (D5 devant D4 ; badge de B3 devant le socle de B1 au zoom maximal) : l'élément visible gagne, comportement voulu.
- Bilan : 600 réseaux aléatoires, **0 incohérence** (produite = livrée + surplus + perdue + bloquée + non envoyée ; « surrégime » affiché si négatif). Texte vérifié sur 3 cas.
- Réglages Auto / Toujours / Réduites ; rappel après inactivité (« Point à regarder : Phare B1 : 0 / 1, manque 1. », aucune solution) ; vue énergie allumée puis éteinte (effet de couleur détruit, 0 pièce estompée) ; lignes de l'état du réseau → localisation.
- Formats simulés (`simulerEcran`, interface réelle construite hors écran) : 844 × 390 et 667 × 375 tactile → boutons ≥ **44 points**, aucune tour masquée ; 1366 × 768, 1920 × 1080, 2560 × 1080 → aucune tour masquée ; **1024 × 768 tactile** : le panneau d'état (cas chargé, 7 lignes) couvrait E2 et E3 → **corrigé** (lignes réduites puis panneau replié s'il couvre une tour, mesure réelle à l'écran) et vérifié en Hyper avec la vue rapprochée.
- Légende : passe à droite si une fiche la chevauche ; repliée automatiquement si elle couvrirait une tour (rouvrable ; une ouverture volontaire est respectée) ; masquée sous le diagnostic quand elle est à droite (défaut vu en capture 04, corrigé).
- Touches : L et V non utilisées ailleurs ; Tab, clic droit, LB, RB, Y inchangés.
- Profil : photo comparée à chaque fin de session : seuls le temps actif et deux tables vides de l'Aile diffèrent (profil en mémoire du mode test, jamais sauvegardé).

**Non testés ⚠️**
- **Captures 3D** : la scène sort blanche (Studio en arrière-plan) ; l'interface est réelle. Captures 3D à refaire Studio au premier plan.
- Vrai téléphone, vrai toucher, pincement, manette (curseur aimanté vers les destinations : code seulement).
- Formats autres que 1215 × 764 **en Play** : simulés seulement. En vue rapprochée, des tours de bord peuvent passer sous la barre d'actions, les compteurs ou la fiche (la tour localisée reste dégagée ; « Recentrer » rend la vue d'ensemble).
- Images par seconde mesurées (seul un relevé des objets 3D : 433 pièces, 34 panneaux, 1 lumière, 0 particule en Normal).

### Premier essai visuel du hall S01 (15/12/2026, D-68, version 451)

Play dans Studio avec `ModeTestStudio` **réactivé le temps des essais** :
- profil en mémoire marqué, 50 000 Crédits de test, aucune écriture ;
- `ModeTestStudio` désactivé ensuite, avant la sauvegarde.

Captures dans `Tests/Hall/Essai S01/`. Détail dans [[Hall - Essai visuel S01 et audit]].

**Réalisés ✅**
- **Captures avant / après aux cadrages identiques** : 4 vues, caméra Scriptable aux mêmes coordonnées, FOV 70, qualité 10, interface masquée. L'avant et l'après sont obtenus dans la **même session** par la bascule côté serveur.
- **Trajet à pied**, entrée (0 ; 3,5 ; −92) → fontaine → pied de l'escalier est → palier du niveau 1 :
  - recherche de chemin réussie à chaque étape ;
  - `MoveTo` sans blocage ; arrivée à 1,5 stud de chaque cible ;
  - temps : 4 s, puis 2,2 s, puis 2,6 s.
- **Garde-corps du balcon modifié** : marche contre le garde-corps avec sauts pendant 3 s, à x = 8, 20, −20 et −41. L'avatar est retenu partout : z minimal 46,44, pour un verre à 45,5.
- **Visibilité** : l'avatar placé au balcon reste visible depuis le hall à travers la balustrade.
- **Contacts** (`GetPartsInPart`, 66 pièces) : seulement des contacts sans effet.
- **Performances** : 60 img/s avec et sans l'essai, soit la limite de l'écran (image la plus longue : 20,5 / 19,7 ms).
- **Bascule** : retrait puis remise des 9 objets, valeurs vérifiées, en Edit et en Play.
- **Console** : aucune erreur.

**Non testés ⚠️**
- Téléphone, tablette, autres niveaux de qualité graphique.
- Ascenseurs en Play : seul le contrôle géométrique des 10 arrivées est fait (audit).

**Incident ⚠️** : le premier Play de la séance a été lancé sans `ModeTestStudio`, qui venait d'être désactivé. Le **vrai profil** s'est chargé pendant ~~environ 3 minutes~~ environ **1 min 25 s** (vérifié ensuite, voir section 03 ci-dessous). Aucune modification par Claude ; il a été arrêté dès que le problème a été constaté.

## Table de bluff, lots B2 et B3 (18 et 19/12/2026, D-120) — maquettes et archive, hors du jeu

> [!caution] Nature
> **Aucun test dans Roblox Studio, aucun profil chargé, aucune partie réelle, aucune simulation du moteur.** Les contrôles portent sur des **maquettes HTML** et sur une **archive**, sur le PC. La « partie jouable » des maquettes est une démonstration : ses adversaires sont simulés par la page, et ses règles sont une réécriture en JavaScript, distincte du simulateur Python comme du futur moteur. Détail : [[Table de bluff - B2 et B3 (dossier commun)]] et [[B2-02 Interfaces et maquettes]].

### Réalisés ✅ sur le PC (navigateur Edge sans affichage, Python 3.13.17)
- **Écrans** : 32 écrans × 4 appareils (ordinateur, téléphone, tablette, manette) = 128 combinaisons ; 0 erreur de script, 0 débordement. Rejoué le 19/12/2026 sur la copie extraite de l'archive.
- **Partie de démonstration** : 300 parties automatiques, aucune incohérence de règle relevée. Rejouées le 19/12/2026 sur la copie extraite : 273 victoires, 26 partages, 1 exclusion, 53 morts subites.
- **Contrôle visuel** : captures des écrans clés, des quatre planches de propositions, de l'accueil de l'archive et de quatre pages de documents, en largeur d'ordinateur et de téléphone (390 px).
- **Textes** : recherche des mots à éviter du lexique (D-116) dans les maquettes ; une formulation corrigée ; il ne reste que des mentions de règle (« sans mise », « aucun pot ») et des mots de décor.
- **Archive** `Grand-Casino-Bluff-B2-B3.zip` (33 fichiers, 1,06 Mo) extraite dans un dossier vide : 33 fichiers identiques aux fichiers fabriqués (SHA-256) ; 24 pages ; 350 liens relatifs suivis, dont 21 vers un écran précis (32 écrans déclarés) ; aucune ressource en ligne ; aucun chemin du PC, aucune adresse, aucun nom d'utilisateur (détecteur vérifié par un contrôle positif). Seconde extraction avec l'outil de Windows : 33 fichiers.
- **Liens Obsidian** des notes créées ou modifiées : aucun lien cassé.
- **GitHub, en lecture seule**, à la fin : `main` sur le commit `56c13ab` ; seuls apparaissent les notes, les maquettes et `Tests/Table de bluff/B2-B3/` ; `Scripts/`, `B0/`, `B1/`, `B1 ter/` et `B1 quater/` sans aucune modification.
- **Sources de conformité** : page « content ratings » du Creator Hub relue le 18/12/2026 (réponse 200) ; page « Restricted Content Policy » du centre d'aide : accès refusé (403), **non lue**.

### Repris sans nouveau calcul ♻️
- Chiffres de B1 bis, B1 ter et B1 quater (durées, gains, indicateurs). Aucune simulation lancée (D-115, D-118).

### Non testés ⚠️
- Tout ce qui touche Roblox Studio : rendu, polices, nombre de pièces, performances avec 60 à 80 joueurs, diffusion en continu (`StreamingEnabled`), commandes réelles.
- Vrai téléphone, vraie tablette, vraie manette ; autres navigateurs qu'Edge.
- La proposition pour Q-25 ([[B2-07 Après le plafond (proposition Q-25)]]) : raisonnée, **non simulée**.
- Les écarts volontaires avec le simulateur (E1 à E10) : décrits ; tests ciblés **à faire en B4** ([[B2-08 Différences avec le simulateur et tests ciblés]]).
- La disponibilité des noms publics proposés.

## Table de bluff, étude B1 quater (18/12/2026, D-102) — simulations hors du jeu

> [!caution] Nature
> **Aucun test dans Roblox Studio, aucun profil chargé, aucune partie réelle.** Tout est simulé en Python sur le PC, dans une **copie de travail hors du dépôt** (dossier `Grand-Casino-Bluff-B1-quater`, sur le bureau). « Testé » veut dire ici : contrôle automatique rejoué sur le **moteur de simulation**. Détail : [[Table de bluff - B1 quater (contre-vérification et corrections)]].

### Réalisés ✅ sur le PC (contrôles automatiques, Python 3.13.17)
- **GitHub, en lecture seule**, avant l'étude et à la fin : `main` local, `origin/main` et le dépôt distant sur le même commit `cceeb29` ; `Tests/Table de bluff/B0/`, `B1/`, `B1 ter/` et `Scripts/` sans aucune modification.
- **Cinq suites de contrôles, relancées sur l'état final : 173 contrôles réussis sur 173.**
  - `tests_k64.py` : 38 sur 38 (non-régression des protections de B1 ter) ;
  - `tests_k65.py` : 46 sur 46 (finale et joueurs éliminés ; bloc adapté à K-67) ;
  - `tests_k66.py` : 28 sur 28 (exclusion, forfait, arrêt anticipé ; 4 000 parties aléatoires sans violation) ;
  - `tests_k67.py` : 38 sur 38 (remplaçant, troisième délai expiré, déconnexion reconnue, retour avant et après le délai, dernier finaliste connecté, départ du meneur, gel des scores, budgets de C12 ; 3 000 parties avec coupures sans violation) ;
  - `tests_variante.py` : 23 sur 23 (franchise, plafonds, pistes PS et PT ; recalcul « à la main » concordant sur 24 valeurs).
- **Scripts de la contre-vérification rejoués sans changement** sur les modules de B1 ter inchangés : sorties identiques ligne à ligne à ses journaux (`controle.py` 3 sur 3, `variante.py` 33 sur 33, `audit.py` 27 sur 27) → les défauts **K-66** et **K-67** sont **reproduits**. Sur la copie corrigée, `controle.py` ne les montre plus.
- **Contrôle d'identité avec B1 ter** : 1 254 valeurs économiques recalculées avec les mêmes graines, 1 205 identiques au chiffre près ; les 49 autres appartiennent à un seul scénario (K-69, écart de 0,36 % au plus).
- **Indicateurs** : 22 fichiers de B1 ter rejoués, part moyenne identique à la valeur stockée (écart maximal 1e-16).
- **Archive** `Grand-Casino-Bluff-B1-quater.zip` (898 entrées, intégrité contrôlée) extraite dans un dossier vide : 897 empreintes identiques. **Relance complète sans cache dans la copie extraite** : 173 contrôles sur 173, 160 secondes ; les 42 583 valeurs des deux fichiers de résultats économiques sont identiques à celles de l'étude ; seules les durées d'exécution inscrites diffèrent.
- **Rapport HTML** ouvert dans un navigateur sans affichage : aucune erreur, 21 figures remplies, aucun repère chiffré manquant ; relu sur captures en thème sombre et, pour deux figures, en thème clair.
- **Confidentialité** : 958 fichiers de la copie de travail parcourus, aucun chemin personnel, nom de compte ni adresse.

### Simulés 🧮 (résultats d'étude, pas des tests du jeu)
- Comparaison de P1, P6, de la variante « franchise de 3 000 » et de la piste PT : 30 situations honnêtes (première et deuxième heure, rythme typique et rapide), manœuvres de comptes complices, changements de table, de serveur et de comptes. 6 000 parties par situation, 300 heures simulées par point.
- Sensibilité : franchises de 2 000 et 4 000, plafond seul, franchise par taille de table.
- Effet de K-66 sur une heure de jeu avec un joueur inactif ou lent ; coût de K-67 pour des joueurs lents.

### Réutilisés ♻️
- Les campagnes complètes de B1 ter **ne sont pas relancées** : leurs résultats sont relus. Seuls les échantillons économiques, que B1 ter n'avait pas gardés, sont régénérés avec les mêmes graines (environ une minute).

### Non testés ⚠️
- Aucune vraie partie, aucun client Roblox, aucun réseau réel, aucune durée chronométrée.
- La couche de reconnexion utilise une horloge simulée : elle vérifie la logique des règles, pas un vrai réseau.
- La fréquence réelle des départs, des coupures et de l'inactivité : inconnue ; les incidents sont vérifiés cas par cas, pas pondérés dans les gains horaires.
- Le moteur du jeu n'existe pas : les mêmes contrôles seront à refaire en B4.
- Le rapport n'a pas été relu en largeur réduite (téléphone).

### Intégration au dépôt (18/12/2026, D-106) — contrôles réalisés ✅ sur le PC
> Simulations hors du jeu, comme ci-dessus. Dossier `Tests/Table de bluff/B1 quater/` (fichiers propres seulement ; B1 ter relu dans le dossier voisin). Détail : [[Table de bluff - B1 quater (contre-vérification et corrections)]], § 12.
- **Relance complète dans le dépôt** (`relancer_tout.py`, 177 s, aucune campagne complète) : 173 contrôles sur 173 ; contre-vérification 3 sur 3, 33 sur 33, 27 sur 27 lignes identiques.
- **Résultats comparés à ceux de l'archive du bureau** : 43 822 valeurs dans 6 fichiers ; seules les 3 durées d'exécution diffèrent.
- **Rapport reconstruit** et ouvert dans un navigateur sans affichage : 21 figures, aucune erreur ; écarts avec le bureau limités aux mentions de statut et à la durée.
- **Empreintes** : 54 fichiers propres et 1 194 fichiers de B1 ter relus, tous conformes à `EMPREINTES.md` ; les 840 copies de B1 ter de l'archive du bureau ont la même empreinte que les fichiers relus.
- **Portabilité** : copie déplacée hors du dépôt, ouvertures de fichiers tracées (cinq suites, témoin, trois scripts de la contre-vérification, rapport, empreintes) : aucune hors de la copie, aucune différence de casse ; 173 contrôles sur 173.
- **Intégrité** : B0, B1, B1 ter et `Scripts/` inchangés (Git) ; aucun cache Python créé ; archive du bureau non modifiée.
- **Confidentialité** : 85 fichiers parcourus, aucune occurrence.
- ⚠️ **Non testé** : aucun essai sur un Mac.

## Table de bluff, étude B1 ter (17/12/2026, D-100) — simulations hors du jeu

> [!caution] Nature
> **Aucun test dans Roblox Studio, aucun profil chargé, aucune partie réelle.** Tout est simulé en Python sur le PC, dans la copie de travail `Tests/Table de bluff/B1 ter/`. « Testé » veut dire ici : contrôle automatique rejoué sur le **moteur de simulation**. Détail : [[Table de bluff - B1 ter (vérification et corrections)]] et [[RAPPORT_B1_ter]].

### Réalisés ✅ sur le PC (contrôles automatiques, Python 3.13.17)
- **GitHub, en lecture seule**, avant l'étude et à la fin : `main` local et `origin/main` sur le même commit `cad8c45` ; seul le nouveau dossier `Tests/Table de bluff/B1 ter/` et les notes modifiées apparaissent ; `B0/` et `B1/` sans aucune modification.
- **`tests_k65.py 2000`** : **45 contrôles réussis sur 45**.
  - défaut reproduit sur l'ancien moteur (graine 12, table de 3 : finalistes 0 et 2, décision prise par le joueur 1), puis absent du moteur corrigé ;
  - les sept cas demandés : déconnexion d'un finaliste, exclusion pour inactivité, retour d'un joueur, dernier finaliste encore présent, expirations simultanées, égalité persistante, absence de décideur admissible ;
  - 2 000 parties aléatoires : aucune annonce, décision ni remplacement par un joueur hors finale (53 parties fautives sur l'ancien moteur) ;
  - cinq contrôles de non-régression et un contrôle de reproductibilité.
- **`tests_k64.py`** : **38 contrôles réussis sur 38** : Économie V2 recopiée sans changement (6 500 bruts → 6 250 versés ; 14 000 bruts → 9 000 versés) ; défaut reproduit au chiffre près (7 647,61 bruts) puis fermé (1 530) ; protections P1 à P7.
- **Les deux séries relancées en fin d'intervention** : mêmes résultats.
- **Rejeu de B1 bis avec le moteur corrigé** (`ter_1_k65_impact.py`) : 359 études, **342 identiques au chiffre près**, 17 modifiées (connexions lentes ou instables), écart maximal 0,28 point, aucun des 11 260 indicateurs hors de son intervalle historique.
- **Reproductibilité** : campagne relancée après l'ajout d'un profil d'étude, synthèse identique à l'octet près.
- **Archive** `Grand-Casino-Bluff-B1-ter.zip` (version finale, 1 579 fichiers) extraite dans un dossier vide : 1 578 fichiers identiques octet par octet à ceux du dépôt (le 1 579e est la notice propre à l'archive), 1 214 empreintes identiques, tests réussis (38 sur 38 et 45 sur 45), rapport reconstruit à l'identique, résultats historiques lisibles par les scripts.
- **Rapport HTML** ouvert dans un navigateur sans affichage : aucune erreur, 35 figures remplies, aucun repère chiffré manquant ; relu sur captures en thème sombre, en thème clair et en largeur réduite.
- **Confidentialité** : les 1 579 fichiers de l'archive finale parcourus, aucun chemin personnel, nom de compte ni adresse (3 signalements, tous sur l'expression « pierre-feuille-ciseaux » : fausses alertes).

### Simulés 🧮 (résultats d'étude, pas des tests du jeu)
- Comparaison des protections P0 à P7 (`ter_2_k64.py`) : les huit situations demandées (égalités légitimes, deux amis, comptes complices, alternance, ententes à trois et quatre, taux sous le seuil, déplacements, expérimentés contre débutants) ; 394 manœuvres essayées par protection.
- Campagne (`ter_3_campagne.py`, 563 études), compléments (`ter_3b`), réflexion contre hasard (`ter_3c`, 255 études), économie (`ter_4_economie.py`).
- Durée totale des calculs : environ un quart d'heure sur 12 processus.

### Non testés ⚠️
- Aucune vraie partie, aucun client Roblox, aucune durée chronométrée : les durées, donc tous les chiffres « par heure », viennent d'un modèle repris de B1 bis sans changement.
- Le moteur du jeu n'existe pas : les mêmes contrôles seront à refaire en B4.
- Missions, bonus du jour et série globale sur 24 heures : non simulés.
- Suspension de reconnexion de 30 s (D-93) : non simulée.
- Compteur d'inactivité séparé pour les annonces et les décisions (Q-13) : non simulé.
- Deux fichiers économiques de B1 bis ne sont pas rejouables tels quels : traités par la comparaison « avant et après » du rapport.

## Table de bluff, lots B1 et B1 bis (16 et 17/12/2026) et leur intégration au dépôt (17/12/2026, D-99) — hors du jeu

> [!caution] Nature
> **Aucun test dans Roblox Studio, aucun profil chargé.** B1 et B1 bis sont des **simulations Python faites sur le Mac**. Le PC n'a contrôlé que la **copie** des fichiers et rejoué trois scripts sur une copie de travail hors du dépôt. Rien n'est présenté comme une partie réelle.

### Réalisés ✅ sur le PC (17/12/2026, contrôles d'intégration)
- **GitHub, en lecture seule** : `main` local, `origin/main` et la branche distante sur le même commit `7e57775` (B0) ; dépôt propre ; aucun conflit.
- **Copie** du dossier de reprise vers `Tests/Table de bluff/B1/` : 783 fichiers à la source, 783 à l'arrivée. Empreintes SHA-256 avant masquage : 783 identiques.
- **Masquage** du chemin personnel du Mac : 3 fichiers modifiés, une occurrence chacun, 11 octets en moins chacun (`RAPPORT_B1.md`, `Transmission-C1-C15-actualise-Mac.md`, `outils/actualiser_transmission.py`). Après masquage : 780 empreintes identiques, 3 différentes et expliquées. Manifeste : `Tests/Table de bluff/B1/EMPREINTES.md`.
- **Recherche de chemins personnels** dans la copie : il ne reste que l'expression de masquage de `rapport/generer_rapport.py`, qui ne contient aucun nom de compte.
- **Syntaxe** des 30 scripts Python (analyse sans exécution) : 0 erreur. Aucun chemin absolu ni appel dangereux ; tous les chemins partent de l'emplacement du script.
- **Rejoués sur une copie de travail hors du dépôt** (Python 3.13, Windows) :
  - `rapport/generer_rapport.py` : le rapport HTML obtenu est identique à celui du dépôt, aux fins de ligne près ;
  - `outils/actualiser_transmission.py` : « 39 remplacements », résultat identique à la transmission masquée, aux fins de ligne près ;
  - `outils/nonregression_B1.py` : 2 400 parties sur 2 400 identiques, comme dans le journal du Mac ;
  - `verification/verification.py` : sortie identique ligne à ligne à `resultats.txt` → les défauts **K-64** et **K-65** sont **reproduits**.
- **`.graphifyignore`** : motifs contrôlés avec les fonctions de filtrage de Graphify, **sans lancer d'analyse** (`graphify-out/` inchangé). Sous `Tests/Table de bluff` : 728 JSON, 14 fichiers texte, 3 Markdown et 1 HTML exclus ; 34 scripts, 15 Markdown, 6 fichiers texte et 1 image vectorielle conservés. Les 2 JSON des autres dossiers de `Tests/` ne sont pas touchés.
- **Documentation** : numéros D-82 à D-99 et K-64, K-65 vérifiés libres avant inscription ; 534 liens internes des notes nouvelles et modifiées contrôlés, aucun cassé, aucun nom de note ambigu ; statuts de D-82 à D-98 relus contre la transmission (C5 resserré aux seuls éléments marqués définitifs).
- **Contrôle final** : empreintes recalculées en fin d'intervention (780 identiques, 3 masquées) ; manifeste cohérent avec la copie (783 lignes) ; `graphify-out/` inchangé depuis le 10/12/2026 ; originaux du bureau non modifiés.

### Simulés sur le Mac 🧮 (non refaits sur le PC)
- Toutes les études de B1 (étapes 0 à 9) et de B1 bis (`bis_1` à `bis_7b`) : environ 30 minutes de calcul, 726 fichiers de résultats. Chiffres et intervalles : [[RAPPORT_B1]] et [[RAPPORT_B1_bis]] ; résumé dans [[Table de bluff - B1 et B1 bis (simulations)]].
- Le PC s'appuie sur ces résultats **tels que fournis** ; seule la non-régression (2 400 parties) a été rejouée.

### Non testés ⚠️
- Aucune vraie partie, aucun client Roblox, aucune durée chronométrée, rien dans Studio.
- ~~Effet des défauts K-64 et K-65 sur les résultats déjà produits : **non mesuré** (correction suspendue, D-99).~~ Mesuré le 17/12/2026 dans l'étude B1 ter (D-100), voir la section ci-dessus.
- Empreinte du ZIP d'origine du Mac : ce ZIP n'est pas sur le PC ; seule la copie du bureau a servi de référence.
- Fins de ligne : la copie garde celles du Mac. Git peut les convertir lors d'une prochaine récupération ; les empreintes changeraient alors sans que le texte change.

## Table de bluff, lot B0 (16/12/2026, D-81) — simulations hors du jeu

> [!caution] Nature
> **Aucun test dans Roblox Studio.** Ce sont des **simulations Python** (profils programmés, durées modélisées) et des rendus de pages HTML. Rien n'est présenté comme une partie réelle.

### Réalisés ✅ (hors jeu)
- `Tests/Table de bluff/B0/simulation_bluff.py` : 9 profils, 10 variantes de règles, 6 000 parties par cas (graine fixe), duels, joueur seul contre d'autres profils, durées modélisées, calcul exact des équilibres.
- `simulation_economie.py` : 400 sessions par case (15 min, 30 min, 1 h, 2 h ; 3 options de récompense ; 3 profils) avec le rendement décroissant de l'Économie V2 ; ententes entre amis ; affluence de 1 à 80 joueurs (8 h simulées par case).
- Maquettes `Assets/UI/Table de bluff/maquettes-B0/index.html` : 20 situations × 3 formats (ordinateur, téléphone, tablette) affichées sans erreur dans Chrome sans interface ; contrôle visuel de 12 captures.
- ZIP `Grand-Casino-Bluff-B0.zip` : extrait dans un dossier temporaire, chaque lien relatif (`href`, `src`) vérifié.

### Non testés ⚠️
- Aucune vraie partie, aucun client Roblox, aucune durée chronométrée ; rendu des maquettes non vérifié dans Roblox.
### Dernière intervention sur le hall : K-59, K-60, K-47, ancien menu (16/12/2026, D-80, version 517)

Sur le PC. Play solo, `ModeTestStudio` actif **pendant les essais seulement** ; isolation vérifiée avant chaque série (`ModeTestStudioEtat` : seule la clé `J_12009691821`, `marque = true`) ; désactivé avant la sauvegarde, `AzureNetworkTest` absent. Détail : [[Ascenseurs - J1 à J4 (cabines collectives)]], § 10.

**Réalisés ✅**
- **K-59 (B-99)**, refus d'accès forcé par `TestAscenseurs.refuser`, compteur posé côté client sur `ZonesAnnonce` : refus au choix (Diamond Club), au départ (High Roller Lounge, « vous restez ici »), à l'arrivée (VIP Lounge, retour au hall) → **0** bandeau 🔒, **1** message d'ascenseur par cas, `TextFits` vrai (16 à 19 px ; anciennes formulations : 18 à 26 px). Capture du bandeau unique.
- **K-60 (B-98)** : Edit, `retirer()` → attribut « teleport », scripts du bon système actifs ; Play en mode d'origine → « teleport » ; `appliquer()` → « cabines » ; Play → « cabines ».
- **Ancien menu** après `retirer()` (Edit, puis Play) : invite affichée chez le joueur (`PromptShown`) ; menu ouvert, 5 étages ; voyage hall → étage 2 par `Aller` (y 4,0 → 44,2). Retour : `appliquer()`, 1 176 descendants dans le dossier des cabines, voyage hall → étage 1 en 5,7 s ; console sans erreur.
- **K-47** : fenêtre de Studio réduite (`IsIconic` vrai) → capture blanche ; restaurée sans focus → scène dessinée en Edit et en Play (4 captures dans `Tests/Hall/K-47 K-59 (16-12-2026)/`). `RenderGPUFrameTime = 0` dans les deux états.

**Non vérifiés ⚠️**
- Appui réel sur l'ancienne invite : `InputHoldBegin` et touche E simulée sans effet (fenêtre réduite à ce moment) ; le menu a été ouvert par l'échange `Ouvrir`, avec la liste construite comme dans le serveur d'origine.
- Défaut trouvé, non corrigé : **K-63** (ancien menu, souris verrouillée au centre en première personne).
- Bandeau 🔒 des barrières de zone : code inchangé, pas réessayé.
- Plusieurs clients réels, vrai téléphone, vraie manette, écoute : toujours à faire (K-56, K-57) ; voir [[Checklist avant publication]].

### Ascenseurs J4 : interface et validation multijoueur (16/12/2026, D-79, version 515)

Play solo dans Studio avec `ModeTestStudio` **réactivé le temps des essais**, désactivé avant la sauvegarde 515. Isolation vérifiée avant les séries (`ModeTestStudioEtat:Invoke("etat")` : clé unique `J_12009691821`, `marque = true`). Passagers supplémentaires **simulés** côté serveur par `TestAscenseurs`. Détail et tableau des 15 scénarios : [[Ascenseurs - J1 à J4 (cabines collectives)]].

**Réalisés ✅ (client réel solo + passagers simulés)**
- Scénarios S1 à S12 et S15 réussis ; bilan propre après chacun (trajets 0, transits occupés 0/8, réservations 0, arrivants 0).
- Interface : panneau ouvert à E, 20 → 7 interfaces visibles, toutes rendues ensuite ; mort et raccourci Rebirth avec le panneau ouvert : interfaces rendues, caméra correcte ; disque champagne clair et chiffre sombre (capture).
- Toucher (simulateur d'appareils, Galaxy A06) : appel, ouverture du panneau, choix d'un étage, pastille de rappel (K-58, B-94). Limite : le toucher piloté par MCP tombe toujours au même point (voir K-58).
- 16 trajets répétés : aucune instance, aucun son ni aucune interface résiduels ; coût serveur 0,10 ms par pas au plus.
- Bascule complète en Play (`retirer`, `appliquer`) : géométrie identique, trajet correct ensuite.
- Tests unitaires `AscenseursCabines_Essais` : 19/19 ; chevauchement 180 s et affluence (30 tirages) propres.
- Console : aucune erreur.

**Simulations ⚙️**
- Latence (simulateur réseau, préréglage 3G, ping d'environ 390 ms) : portes fermées avant le transfert, lumière du transit dès la première image, arrivée exacte.

**Code seulement 📖**
- S14 (interfaces, sons, lumières propres à chaque joueur) ; départ du serveur pendant un trajet (test unitaire T11).

**Non testés ⚠️**
- Plusieurs clients réels (S13, S14 ; K-56), vrai téléphone et écoute des sons (K-57), rendu 3D sur le PC (K-47), menu de l'ancien système après bascule (K-60). Procédure : [[Ascenseurs - J1 à J4 (cabines collectives)]], § 7.
### Ascenseurs J3 : tableau, portes animées, sons, K-52 à K-55 (16/12/2026, D-78, version 508)

Sessions Play réelles avec `ModeTestStudio` **réactivé le temps des essais**, puis désactivé avant la sauvegarde 508. Isolation vérifiée avant chaque Play (`cles = ["J_12009691821"]`, `Hydraa111111` marqué, niveau 60, `actifs = 1`). Un seul vrai joueur. Les refus d'accès passent par la passerelle Studio `TestAscenseurs` (`refuser`), car le profil d'essai a accès à tout.

**Observés en Play ✅**
- **K-53** : sur le palier, seule l'invite « Appeler l'ascenseur » ; dans la cabine, seule « Choisir l'étage », qui ouvre le tableau du joueur (vraie touche E, caméra vers le tableau).
- **K-54** : lumière du transit allumée et prioritaire du choix jusqu'à l'arrivée ; suit un changement de destination, s'éteint à l'annulation (comparatif `J3-C2`).
- **K-55** : joueur qui reste dans le seuil : 2 réouvertures, replacement à x 7,5 sur le palier, départ en 6,9 s. PNJ mobile replacé ; PNJ ancré ignoré (les portes n'ont pas de collision).
- **Dix cabines** : trajets 0 → 4 → 2 → 1 → 3 → 0 des deux côtés : arrivées, indicateurs et portes corrects. Portes : 20 images intermédiaires par mouvement sur les 10 cabines, transparence en fin de course 1, cadre décoratif revenu sur son vantail (après B-91 et B-92).
- **Palier** : flèche d'arrivée « ▼ 0 ▼ » des deux côtés (`J3-02`) ; portes fermées, ouvertes, en mouvement (`J3-03` à `J3-05`).
- **Tableau mural** : en-tête « 2 ▼ 0 », « Départ dans 2 s », verrous « Niveau 50 requis » et « Niveau 35 requis », destination éclairée, « Vous êtes ici », Annuler, occupation 1/9 (`J3-06`, `J3-07`).
- **Trajet** : « ▲ 1 ▲ » en progression, tableau « Vers VIP Lounge » (`J3-08`).
- **K-52** : accès retiré en vol : tableau « Retour : Hall », Hall « en route », VIP verrouillé (`J3-09`) ; à l'arrivée, message « Accès à VIP Lounge retiré pendant le trajet : retour à Hall. » pendant 3 s (`J3-10`).
- **Modifier, annuler** : choix 3 puis annulation 1,8 s plus tard (bouton Annuler cliqué) : aucun départ, joueur resté au niveau 1.
- **Panneau à l'écran sur ordinateur** : ouvert par E ; choix « 2 » à la souris ; compte à rebours (`J3-13`, `J3-14`).
- **Mort pendant l'annonce et pendant le trajet** : annonce d'arrivée retirée en moins de 0,5 s, portes d'arrivée fermées, palier 4 sans flèche (`J3-12`) ; après la réapparition : 0 son d'ascenseur, panneau et message fermés, choix effacé, 37 surfaces, caméra `Custom`.
- **Durée** : 20 trajets successifs sans dégradation (aucune surface, son ni écouteur en trop).
- **Bascule** : `AscenseursCabines_Bascule.retirer()` puis `appliquer()` complets (vantaux refermés, collision et K-44 rendus puis rouverts) ; trajet réussi ensuite.
- **Avant la sauvegarde (Edit)** : `ModeTestStudio` désactivé ; `AzureNetworkTest`, `ToutesDifficultes` et `MannequinEssaiJ2` absents ; décor J3 : 128 pièces, aucune avec collision, requête ou contact ; 10 indicateurs par côté ; aucun vantail hors position fermée ; `AscenseursTeleport` inactif.

**Téléphone simulé (iPhone 17 Pro, paysage) ⚠️ partiel**
- Tableau mural lisible (`J3-15`). Panneau ouvert **par le secours serveur** (le clic de l'outil ne produit pas de vrai toucher) ; boutons d'environ 76 px ; verrous et compte à rebours visibles (`J3-16`, `J3-17`).
- L'invite de proximité est active mais sa bulle n'apparaît pas dans la capture (K-58).

**Essais de l'Ordonnanceur (temps simulé) 🧪** : 19 / 19 réussis. **Chevauchement des départs d'un même étage** : cas « étage » 7 transits sur 24 au plus ; cas extrême « colonne » 24 atteints, 4 départs différés portes ouvertes, 0 secours.

**Non testés ⚠️** (intervention du propriétaire : K-56, K-57) : vraie manette (la manette simulée n'est pas reconnue), vrai toucher, **écoute des sons**, essai à deux vrais clients (deux joueurs sur le même tableau).

**Captures** : `Tests/Hall/J3-ascenseurs/` (J3-02 à J3-17, comparatifs J3-C1 à J3-C3) ; ZIP `Hall-v508-J3.zip` sur le bureau.

### Hall définitif et ascenseurs J2 (16/12/2026, D-77, version 493)

Quatre sessions Play réelles, avec `ModeTestStudio` **réactivé le temps des essais**, puis désactivé avant la sauvegarde 493. Isolation vérifiée avant **chaque** Play : clé unique `J_12009691821`, profil `Hydraa111111` marqué (50 000 Crédits de test, niveau 60, prestige 2), un seul joueur. Captures : `Tests/Hall/D-77 finitions/`. Détail : [[Ascenseurs - Plan technique option C]] § 16.

**Observés en Play ✅** (un seul vrai joueur)
- **Marbre des statues** : 4 variantes capturées (× 1, 0,90, 0,82, 0,84) ; 0,84 retenu (`statues-marbre/`). Statues installées, captures définitives `final_v493/F1`, `F2`.
- **Circulations du hall après installation** : 14 trajets à pied (x ±27, ±18,5, ±14, ±13 de z −62 à −8 ; x ±27, ±13 de z 8 à 48 ; traversées z = ±31) : arrêt final à 1,0–1,3 stud du but, identique à une ligne de référence dégagée ; aucun blocage.
- **Monogramme** dans la cabine du RDC : `cabines/H1`, `final_v493/F3`.
- **Trajet individuel complet**, Est 0 → 3 : appel, portes ouvertes en 0,8 s, entrée à pied (`MoveTo` côté client), choix par `Choisir`, départ à 3,5 s, arrivée à 6,9 s dans la cabine `Est_3` ; sortie à pied sur le palier du 3e, garde-corps ouvert ; portes refermées derrière l'avatar.
- **Trajets supplémentaires** : Est 1 → 4 (menu d'origine ouvert par la **vraie touche E**, choix par `Aller`), Ouest 0 → 1, Ouest 0 → 4 (refus à l'arrivée), Ouest 4 → 0, Est 0 → 2 (départ 3,5 s, arrivée 6,4 s).
- **Éclairage pendant le transit** : Ambient 178 et exposition 0,85 constants du départ à l'arrivée (relevé toutes les 0,5 s). Après une mort en transit, réapparition en ville : éclairage extérieur rétabli (Ambient 105, exposition 0,30).
- **Modifier, annuler** : choix 3 → 4 → annulation : aucun départ.
- **Refus d'accès** (refus d'essai de la passerelle Studio : le propriétaire a accès à tout, un vrai refus `Zones` ne se produit pas en solo) : au choix (« Accès réservé »), au départ (le joueur reste, aucun départ), à l'arrivée (retour dans la cabine de départ, message).
- **Inactivité** (passerelle `decaler`) : avertissement à 45 s, sortie sur le palier à 60 s (1re couronne, (7,5 ; −3,75)), puis fermeture.
- **Portes bloquées par un avatar non joueur** (mannequin dans le passage) : 4 réouvertures en 5,4 s, **aucune fermeture sur l'avatar** ; départ 1,5 s après son retrait.
- **Protections de remplacement du K-44, avant de garder son retrait** : sur les 8 paliers des niveaux 1 à 4, rayons horizontaux tous les 0,5 stud de 0,5 à 19,5 au-dessus du sol, en 5 positions de l'ouverture : **aucun vide**, portes fermées (rideau solide jusqu'à 7,7, linteau au-dessus). Sauts répétés contre les portes fermées du 3e et aux deux bords de l'ouverture : l'avatar ne passe jamais sous x 45,9 (les portes s'ouvrent quand il atteint le seuil, il entre alors dans la cabine).
- **Filet du puits** : avatar placé entre deux cabines de l'ouest : replacé sur le palier du 2e en moins de 0,53 s.
- **Filet des transits** : avatar placé dans un transit sans trajet : ramené au hall en 1,3 s.
- **Mort pendant le trajet** : trajet clos et transit rendu **0,3 s** après la mort (après le correctif B-79) ; modèles de transit tous `Libre` après 0,8 s (après B-80).
- **Réserve extensible** : 40 transits clonés (5 à 24 des deux côtés) en 48 ms ; 48 cabines, 1 632 pièces, étendue |x| ≤ 86,9 et z ≤ 48,6 (dans la zone du filet), lumières étiquetées `LumiereCasino` ; tous retirés ensuite.
- **Un seul système** : avec les cabines, `AscenseursTeleport` désactivé, attribut `AscenseursSysteme = cabines`. Après `AscenseursCabines_Bascule.retirer()` : ancien système seul (invite « Prendre l'ascenseur », 3 remotes d'origine, téléportation Est 0 → 2 réussie). Après `appliquer()` : retour aux cabines.
- **Compatibilité des bascules** (Edit) : `AscenseursCabines.retirer` → `HallFinitions.retirer` (statues d'origine) → `HallFinitions.appliquer` → `AscenseursCabines.appliquer` ; mobilier inchangé.
- **Mesures** : coût moyen d'un pas de l'adaptateur (10 Hz) **0,06 à 0,14 ms**, en solo ; 612 pièces dans `AscenseursCabines` ; console sans erreur ; attribut `Erreurs` absent.
- **Captures** : `final_v493/` (hall, Gardien et panneau, cabine) ; `J2-ascenseurs/` (palier du 3e ouvert, transit avant et après la lumière renforcée).

**Essais de l'Ordonnanceur (temps simulé, vrai module, joueurs simulés) 🧪** : 19 / 19 réussis (T1 à T16, T6b, T7b), `AscenseursCabines_Essais.unitaires()`.

**Simulation d'affluence (modèle, pas un essai réel) 💡** : `AscenseursCabines_Essais.affluence`, 200 tirages par ligne, 10 % de refus d'accès tirés au hasard, entrées toutes les 0,5 s, choix 1 à 3 s après l'entrée.

| Scénario | Dernier arrivé (médiane / 95e centile / pire) | Arrivée moyenne | Transits simultanés max | Replis sur le palier | Saturations, secours, non-arrivés | Fin propre |
|---|---|---|---|---|---|---|
| 20 montées | 13,8 / 16,5 / 17,6 s | 10,0 s | 6 | 0 | 0 | 200 / 200 |
| 30 montées | 17,4 / 19,0 / 20,4 s | 11,6 s | 6 | 0 | 0 | 200 / 200 |
| 40 montées | 21,0 / 22,8 / 23,9 s | 13,3 s | 7 | 0 | 0 | 200 / 200 |
| 20 montées + 16 descentes | 19,6 / 20,5 / 21,6 s | 11,1 s | 9 | 0 | 0 | 200 / 200 |
| 40 montées + 16 descentes | 23,0 / 24,4 / 25,9 s | 14,3 s | 8 | 5,5 en moyenne, 8 au plus (tous au RDC) | 0 | 200 / 200 |

Dans le dernier scénario, la file de 20 joueurs par ascenseur remplit sans cesse la cabine du RDC : les descendants qui arrivent trouvent la cabine complète et sont placés **devant les portes du RDC** après 4 s (repli prévu, aucun chevauchement). Dernier descendant arrivé au plus à 15,0 s. Un premier passage (10 tirages, avant correctif) donnait 7,2 replis, dont une part venait d'un défaut : une cabine en annonce de départ refusait les arrivants (B-76, corrigé, essai T7b ajouté).

**Non testés ⚠️**
- **Deux vrais clients** : blocage des portes par un **joueur** (réouvertures puis replacement doux) seulement en temps simulé (T6) ; cabines complètes, arrivées simultanées, paliers encombrés et masquage croisé seulement en simulation.
- Un vrai refus par `Zones` (compte sans accès).
- Téléphone, tablette, manette ; latence réseau réelle.
- Charge à 60–80 joueurs (le coût mesuré est en solo).

### Hall et ascenseurs J1 : velours, panneaux, cabines, masquage, transit, affluence (15/12/2026, D-76, version 485)

Deux Play réels, avec `ModeTestStudio` **réactivé le temps des essais**, puis désactivé avant la sauvegarde 485. Isolation vérifiée avant chaque Play avec `ModeTestStudioEtat:Invoke("etat")` : clé unique `J_12009691821`, profil marqué (50 000 Crédits de test, niveau 60, prestige 2), un seul joueur.

**Réalisés ✅**
- **Velours** : captures avant et après (M01, M02, M04), `Tests/Hall/D-76 statues velours panneaux/velours/`. Couleur affichée 300912 ; 55 sièges, 139 pièces.
- **Panneaux** : options A et B essayées sur le serveur, puis rétablies ; captures depuis l'entrée et l'allée (`panneaux/`). Marche avec l'option B en x ±13, ±14, ±18,5 et ±27 : toutes les arrivées sont atteintes (écart ≤ 0,51 à ±18,5, dû au socle de la statue).
- **Statues** : variante Stratèges face à la scène (`statues/S07`). Statues d'origine remises.
- **Ascenseurs actuels inchangés** : Est 0 → 2 (y 44,2) → 0 ; Ouest 0 → 3 (y 64,2) → 0 ; arrivées correctes, portes animées.
- **Masquage** :
  - au RDC, seules les cabines du RDC sont visibles (A01, et A02 sans masquage) ;
  - au niveau 2, seules celles du niveau 2 (A03) ;
  - personnage non joueur dans la cabine du RDC vu du niveau 2, puis dans celle du niveau 1 vu du RDC : masqué, nom compris ;
  - lumière de la cabine 3 `Desactivee`.
  Revérifié avec le script installé (second Play).
- **Remplacement du garde-corps K-44**, Est niveau 1 : garde-corps rendu traversable et portes ouvertes à la main, pendant le Play seulement. Entrée, marche, angles, deux sauts, sortie : y minimal 24,19, **aucune chute**. Garde-corps rétabli (`CanCollide = true`, vérifié en Edit).
- **Transit** `Transit_Est_1` : `RequestStreamAroundAsync` en 0,03 s ; plus de 30 s sur place, y stable à −245,95, santé 100, `GameplayPaused = false`, **aucun renvoi** par `Zones`. Éclairage de nuit constaté (K-50) ; rendu avec l'éclairage du casino simulé localement (D02).
- **Bascule** `AscenseursCabines_Bascule` en Edit : `cabines` → `origine` → `cabines`.
- Console : aucune erreur.

**Simulation (modèle, pas un essai réel) 💡** : `Tests/Ascenseurs/simulation/` (500 tirages par ligne). Pour 20, 30 et 40 joueurs qui quittent le RDC, le dernier arrive en médiane à 17,7, 23,5 et 28,6 s. Il faut 4 transits par ascenseur au plus, et 8 en trafic mêlé. En trafic mêlé, des replis sur le palier se produisent (0,35 par épisode en moyenne). Voir [[Ascenseurs - Plan technique option C]] § 14, point 9.

**Non testés ⚠️**
- Masquage avec un deuxième **vrai** joueur (fait avec un personnage non joueur) ;
- essai à plusieurs clients ;
- téléphone ;
- mesures de performances avec les cabines.

### Hall : bascule après v474, statues A et C, mobilier (15/12/2026, D-74, versions 480 et 481)

Plusieurs sessions Play avec `ModeTestStudio` **réactivé le temps des essais**, désactivé avant les sauvegardes 480 et 481. Isolation vérifiée avant **chaque** Play : `ModeTestStudioEtat:Invoke("etat")` → clé unique `J_12009691821`, profil marqué (50 000 Crédits de test, niveau 60, prestige 2), un seul joueur. Détail : [[Hall - Section 03 bis (finitions et identité)]] § 8 bis.

**Réalisés ✅**
- **Bascule 03 bis après v474** (serveur, Play) : `retirer()` puis `appliquer()` sans erreur, en 0,06 s environ. Valeurs relues dans les deux sens : boule disco 15,80 → 13,00 → 15,80 ; lisse 1_N 39,52 → 0,45 → 39,52 ; lisse 0_E 39,52 → 41,18 → 39,52 ; 8 vitres `VerrePente` 40,99/41,00 → 41,18 → 40,99/41,00 ; titres du totem à 23.
- **Marche sur les 8 volées** après B-73 : 3 trajectoires (centre, ±5,2), montée et descente, 48 passages : tous arrivés à 1,5 stud au plus, aucune chute. Les arrêts à environ 1 stud sont des butées normales (balustrade, totem). Hauteur anormale relevée en descente de 1_N et 1_S : **fausse alerte**, mesure prise en pleine marche (au repos 0,5 s plus tard, HRP 24,25 au sol) ; même comportement en section 03.
- **Statues A et C** (essai temporaire en Play, rien d'enregistré) : `Statues` mises de côté, 2 `Statue_A_Gardien` en (±22 ; 0 ; −22) face à l'entrée, 2 `Statue_C_Stratege` en (±22 ; 0 ; 22) face à la scène ; aucun contact gênant ; socles hors de la fontaine. Après l'arrêt du Play, l'Edit est propre.
- **Mobilier, assises accidentelles** : aucune en longeant les meubles, en butant contre eux, en marchant sur une assise, en traversant un salon ni en sautant devant un canapé.
- **Mobilier, assise volontaire** par l'invite « S'asseoir » : `Canape_E0_S` (places 1 et 2), `Banquette_O_N` (place 1), y compris après un aller-retour de la bascule ; on se relève en sautant.
- **Tailles d'avatar ×0,8, ×1 et ×1,3** sur canapé et banquette : hanches entre 2,15 et 2,38 pour une assise à 1,8 ; tête de 4,7 à 6,5 ; pieds au plus 0,64 devant le bord.
- **B-74** trouvé (invite visible derrière un dossier), corrigé par `SiegesHallClient`, retesté.
- **12 trajets de passage** (C1, vers les vases M6, couloir est devant la console, porte de Neon District, réception vers M4, allées C4 est et ouest, entre les salons, couloir ouest devant les banquettes) : tous arrivés à 0,7–0,9 stud. Seule gêne : bords de C1 en x ±13 contre le totem existant (K-49).
- **Points d'apparition** : tous dehors (z ≤ −125), loin du mobilier.
- **Bascule du mobilier** (`HallMobilier_Bascule`) : `retirer()` remet les 78 anciennes pièces et range le mobilier ; `appliquer()` remet 55 sièges actifs et range les 78 pièces.
- **Mesures client comparatives** (sans / avec mobilier) : primitives 75 977 → 76 038 ; instances 156 353 → 156 618 ; mémoire 5 414 → 5 423 Mo (bruit). Console : aucune erreur.
- **Contrôles avant sauvegarde** : `ModeTestStudio` désactivé ; `AzureNetworkTest` absent ; bascules `section03bis`, `section03`, `mobilier` ; 1 085 objets `S03b_Orig` ; `HallS03bis` 286 pièces et 8 lumières ; mobilier 84 pièces, 55 sièges, 0 lumière ; `Statues` d'origine présentes, aucune trace d'essai.
- **Exports** : `SiegesHall`, `SiegesHallClient`, `HallMobilier_Bascule` identiques à Studio (taille, sauts de ligne, empreinte FNV-1a exacte).

**Non testés ⚠️**
- ~~**Aucune capture** : vue 3D blanche (K-47). Statues en situation (entrée, fontaine, escaliers, étages) et avant/après du mobilier **à faire**.~~ ✅ Faites le 15/12/2026 (version 483, section suivante).
- Rendu par la carte graphique : le temps de rendu processeur mesuré (1,57 → 1,99 ms) n'a pas de valeur, le rendu étant figé.
- Plusieurs joueurs (deux avatars sur un même canapé, invite masquée pour l'autre), vrai téléphone et manette (invite tactile), refus VIP (aucune règle d'accès modifiée). *(15/12/2026 : deux occupants simulés avec un personnage non joueur, section suivante ; vrai essai à deux clients toujours à faire.)*
- Ascenseurs : plan seulement, aucun essai (aucun script modifié).


### Hall : captures des statues et du mobilier, mesures, K-49, deux occupants (15/12/2026, D-74, version 483)

Un Play avec `ModeTestStudio` **réactivé le temps de l'essai**, désactivé avant la sauvegarde 483. Isolation vérifiée avant le Play : `ModeTestStudioEtat:Invoke("etat")` → clé unique `J_12009691821`, profil marqué (50 000 Crédits de test, niveau 60, prestige 2), un seul joueur.

**Réalisés ✅**
- **Statues en situation** (essai temporaire sur le serveur, 2 `Statue_A_Gardien` en (±22 ; 0 ; −22), 2 `Statue_C_Stratege` en (±22 ; 0 ; 22)) : 9 vues avant (statues actuelles) et après, interface et avatar masqués : entrée, allée, fontaine vers la scène, escalier 0_E, balcons des niveaux 1 et 2, scène vers l'entrée, gros plans d'un Gardien et d'un Stratège. Variante « Stratèges face à la scène » (2 vues). `Tests/Hall/D-74 statues et mobilier/statues/`. Statues d'origine remises, aucune trace d'essai (vérifié sur le serveur puis en Edit).
- **Mobilier avant/après** (`HallMobilier_Bascule.retirer()` en 0,02 s, puis `appliquer()` : état `mobilier`, 55 sièges actifs) : 8 vues (salons est et ouest, gros plan d'un salon, banquette, console, réception, vases de l'entrée, côté ouest). `Tests/Hall/D-74 statues et mobilier/mobilier/`.
- **Mesures client comparatives** (moyenne sur 3 s ; Studio en arrière-plan : 15 images/s plafonnées, `RenderGPUFrameTime = 0`) : processeur avec / sans mobilier : entrée 12,38 / 11,97 ms ; salons est 10,37 / 9,94 ms ; salons ouest 10,74 / 10,51 ms ; primitives 75 376 / 75 315 (+61) ; instances ≈ 155 827 / 155 562 (+265) ; mémoire 5 767–5 809 / 5 770–5 775 Mo (bruit).
- **K-49 (B-75)** : marche serveur (`Humanoid:MoveTo`, z −80 → −14 et retour) : x ±13 arrivée à 0,8–1,2 stud, écart latéral 0,00 à 0,03, ≈ 3,3 s ; x ±14 frôle le panneau (écart 0,53 et 0,68) sans arrêt ; x ±21 (z −70 → −28) écart 0, ≈ 2,2 s. Captures avant/après en Edit depuis l'entrée.
- **Deux occupants sur un canapé** (`Canape_E0_S`) : un personnage non joueur R15 (`TestSiege_PNJ`) assis sur la place 1 → invite de la place 1 désactivée côté serveur **et** côté client ; le joueur s'assoit sur la place 2 par l'invite (`InputHoldBegin`) pendant que le personnage reste sur la place 1 ; une fois assis, aucune invite.
- **Libération des places** : personnage détruit → place 1 libre, invite rétablie ; joueur mort assis (Health = 0) → place 2 libérée ; joueur assis puis `Character:Destroy()` (équivalent d'une déconnexion) → place 3 libérée ; assis puis `LoadCharacter()` → libérée. **0 place occupée** à la fin.
- **Console** : aucune erreur du jeu.
- **Contrôles avant sauvegarde** (Edit) : `ModeTestStudio` désactivé ; `AzureNetworkTest` absent ; bascules `section03bis`, `section03`, `mobilier` ; 1 085 objets `S03b_Orig` ; `HallS03bis` 286 pièces et 8 lumières ; mobilier 139 pièces dont 55 sièges, 0 lumière ; 78 retraits ; `Statues` présentes ; ni `EssaiStatues`, ni `TestSiege_PNJ`, ni `_EssaiStatuesOrigine`.
- **Exports** : `SiegesHall` (2 610 octets, `eab2191f`), `SiegesHallClient` (1 346, `01cf3467`), `HallMobilier_Bascule` (2 767, `96e66968`) revérifiés identiques à Studio.

**Non testés ⚠️**
- **Vrai essai à deux clients** (onglet Test de Studio, 2 joueurs) : le second occupant était un personnage non joueur. Le refus d'une place déjà occupée (`siege.Occupant ~= nil`) n'est vérifié **qu'à la lecture du code**.
- Vraie déconnexion d'un client (simulée par `Character:Destroy()`).
- Rendu par la carte graphique (Studio en arrière-plan) ; vrai téléphone ; manette.
- Pilotage : l'Assistant de Studio rétablit le type de caméra après chaque appel ; les invites n'apparaissent qu'en vue à la première personne, caméra tournée vers l'assise. Artefact de l'outil, pas un défaut du jeu.
### Section 03 bis du hall : validation, K-48 et B-68 (15/12/2026, D-72, version 474)

Une session Play avec `ModeTestStudio` **réactivé le temps de l'essai**, désactivé avant la sauvegarde 474. Détail : [[Hall - Section 03 bis (finitions et identité)]] § 4 ter et § 10 ter. Captures : `Tests/Hall/Section 03 bis/final_v474/` et page `comparatif-v474.html`.

**Réalisés ✅**
- **Isolation avant le Play** : `ModeTestStudioEtat:Invoke("etat")` → clé unique `J_12009691821`, profil marqué (50 000 Crédits de test, niveau 60, prestige 2), un seul joueur.
- **10 vues finales** aux cadrages des vues « avant », champ de vision 70, interface et avatar masqués.
- **B-68** : contrôle visuel en Play, ascenseur ouest, rez-de-chaussée et niveau 2 : éventails tournés vers le palier.
- **K-48 (a)** : arrivées d'escalier en gros plan avant/après (Edit) ; **K-48 (b)** : titre « DJ GRAND CASINO » lisible depuis la fontaine (vue 08 et gros plan).
- **B-72, B-73, totem à 23** : géométrie et `TextBounds` relus, gros plans en Edit.
- **Contrôles avant sauvegarde** : `ModeTestStudio` désactivé ; `AzureNetworkTest` absent ; bascules `section03bis` et `section03` ; 286 pièces et 8 lumières dans `HallS03bis` ; 1 085 objets marqués `S03b_Orig` ; 26 copies dans `HallS03bis_Originaux`.

**Non testés ⚠️**
- `retirer()` / `appliquer()` non rejoués après les modifications de la version 474.
- Marche à pied après le raccourcissement des vitres (B-73) ; les barrières solides sont inchangées.
- Rendu par la carte graphique, vrai téléphone, plusieurs joueurs, refus VIP.
- Les vues finales en Play précèdent B-73 et le totem à 23 (gros plans en Edit pour ces deux points).

### Section 03 bis du hall : compléments sur Mac (15/12/2026, D-71, version 471)

Deux sessions Play avec `ModeTestStudio` **réactivé le temps de l'essai**, désactivé avant la sauvegarde 471. Détail : [[Hall - Section 03 bis (finitions et identité)]] § 10 bis. Captures : `Tests/Hall/Section 03 bis/`.

**Réalisés ✅**
- **Isolation avant chaque Play** : `ModeTestStudioEtat:Invoke("etat")` → clé unique `J_12009691821`, profil `marque = true` (50 000 Crédits de test, niveau 60, prestige 2), un seul joueur.
- **Captures avant/après** (10 vues, bascule `retirer()` puis `appliquer()` sur le serveur en Play), gros plans, simulateur d'appareils (Galaxy A06, iPad 10e génération), puis retour à l'affichage par défaut.
- **Jardinières après B-69** : arrêt net, aucune montée.
- **Escaliers** : 0_E (centre, bords intérieur et extérieur, montée et descente), 0_W (bord intérieur), 2_W, 1_S (centre et bord extérieur) : montées complètes en 1,97 à 2,35 s, départs dégagés après le recalage des pilastres.
- **Socle de cage** : défaut B-70 trouvé (montée de 0,3 à 0,45), corrigé, puis revérifié à pied sur les deux cages.
- **Contrôle géométrique** des 16 pilastres de départ : aucun coin de limon, de filet ni de poteau ne dépasse du fût. Parois invisibles : aucun contact solide (`GetPartsInPart`).
- **Mesures comparées** (fenêtre en arrière-plan) : rendu processeur 12,15 → 11,96 ms (entrée), 9,73 → 10,28 ms (étage), 9,14 → 9,32 ms (cage) ; +358 instances.

**Non testés ⚠️**
- Rendu par la carte graphique (fenêtre en arrière-plan).
- Vrai téléphone, plusieurs joueurs, refus VIP (aucune règle d'accès modifiée).
- Statues en situation (propositions).
- ~~Contrôle visuel de B-68 (portes de l'ascenseur ouest).~~ ✅ fait en version 474.

### Section 03 bis du hall (15/12/2026, D-70, versions 464 et 466)

Play dans Studio avec `ModeTestStudio` **réactivé le temps de l'essai** (une session), désactivé avant la sauvegarde 466. Détail : [[Hall - Section 03 bis (finitions et identité)]].

**Réalisés ✅**
- **Isolation avant le Play** : `ModeTestStudioEtat:Invoke("etat")` → clé unique `J_12009691821`, profil en mémoire `marque = true` (50 000 Crédits de test, niveau 60, prestige 2) ; bandeau « MODE TEST · profil isolé » affiché.
- **Escaliers 0_E et 0_W** : montée et descente (`Humanoid:MoveTo`), 2,2 à 2,3 s ; sauts latéraux à mi-volée des deux côtés : l'avatar reste sur la volée, aucune chute (flancs 03 bis sans collision).
- **Ascenseurs** : 10 trajets par `AscenseurRemotes.Aller` (Est et Ouest : 0→2→4→1→3→0), tous arrivés au bon palier.
- **Recherche de chemin** (serveur) : 11 trajets sur 13 réussis (arche de l'Aile, palmier déplacé, réception, Neon, ascenseurs, boutique, coins sud, scène) ; les 2 échecs sont le pied des escaliers (barrières d'accès, limite connue), la vraie marche y passe.
- **Marche au contact** : totem d'escalier bloquant ✅ ; jardinières **traversées** → défaut B-69, corrigé en Edit (non re-testé à pied).
- **Bascule** `HallS03bis_Bascule` en Play (serveur) : `retirer()` → `origine`, `appliquer()` → `section03bis`.
- **Mesures comparées** (même session, fenêtre en arrière-plan) : −75 pièces côté client (75 526 → 75 451), rendu processeur 2,2 à 2,4 ms dans les deux états, 39 lumières actives dans les deux états.

**Non testés ⚠️**
- **Aucune capture** : la vue 3D de Studio ne se dessine plus (K-47). Avant/après, gros plans, statues en situation, simulateur d'appareils : en attente.
- Rendu de la carte graphique et cadence réelle (fenêtre en arrière-plan, limitée à 15 images/s).
- Marche au contact des jardinières après B-69 ; escaliers des étages (non modifiés hormis l'habillage sans collision).
- Plusieurs vrais joueurs ; refus VIP (essai à deux comptes).

### Section 03 du hall (15/12/2026, D-69, versions 458 et 460)

Play dans Studio avec `ModeTestStudio` **réactivé le temps des essais** (deux sessions), désactivé avant chaque sauvegarde. Détail : [[Hall - Section 03 (hall et accès)]]. Captures : `Tests/Hall/Section 03/`.

**Réalisés ✅**
- **Isolation avant chaque Play** : `ModeTestStudioEtat:Invoke("etat")` → une seule clé, le profil en mémoire marqué (50 000 Crédits de test, niveau 60) ; aucun appel vers le vrai profil.
- **Incident S01, vérification en lecture seule** des versions du DataStore `CasinoProfils_v1` : une seule écriture automatique (11:56:51 UTC), compteurs mineurs seulement ; Crédits, XP, niveau inchangés ; aucun verrou ouvert ; durée ≈ 1 min 25 s. Profil non modifié.
- **Escaliers** (`Humanoid:MoveTo` côté client) : 8 volées × 2 sens réussies, 1,8 à 2,2 s, dont 3_N et 3_S après correction (B-65).
- **Garde-corps** : sauts latéraux à mi-volée sur les 8 volées, retenus à 4,4–5,0 studs, aucune chute (B-66).
- **Ascenseurs** : 10 trajets réels par `AscenseurRemotes.Aller` (Est et Ouest : 0→2, 2→4, 4→1, 1→3, 3→0), tous `ok` ; chaque arrêt desservi ; retour vers la porte arrêté à x ±46,5, aucune chute. Refus (distance, niveau invalide, ascenseur inconnu, joueur sans profil) vérifiés dans la séance précédente.
- **Parcours des filets de laiton** : entrée → arche de l'Aile Prestige, 8 étapes atteintes en 12,8 s.
- **Croisements** avec un second avatar (clone côté serveur, détruit ensuite) : escalier 0_E en sens inverse (distance minimale 2,4) et arche de l'Aile (2,1) ; les deux arrivent.
- **Contacts** (`GetPartsInPart`) : seul contact entre les arches de la galerie et les `ChapiteauOr` existants (voulu).
- **Performances** (avant = `B.retirer()` dans la même session) : qualités 1, 5 et 10 sur 3 vues ; 60 img/s partout ; rendu CPU + 0 à 0,2 ms, GPU + 0 à 0,14 ms ; primitives + 2 005. Tableau complet dans la note de la section.
- **Simulateur** : Galaxy A06 (qualités 3 et 10), iPad 10ᵉ génération (qualité 5) ; plafond recalibré pour la qualité 3.
- **Bascule** `HallS03_Bascule` : retrait et remise en Edit et en Play (serveur).
- **Console** : aucune erreur due aux ajouts (avertissements de file d'attente DataStore pour les classements `voltage`, `reflexes`, `rush`, sans lien avec les profils, non approfondis).

**Non testés ⚠️**
- **Refus VIP** : impossible en solo (le propriétaire a tous les accès) ; essai à deux comptes nécessaire.
- Circulation à plusieurs **vrais** joueurs (seulement un second avatar serveur) ; charge de 60 à 80 joueurs.
- Vrai téléphone, vraie tablette.

### Correctifs ciblés avant l'étape 9 (15/12/2026, D-67, version 447)

Play dans Studio, mode test Studio actif, **profils de test isolés** (`profilTest`, économie simulée « registre ») : aucune donnée réelle touchée. Captures `Tests/Azure Network/Etape 8/T8_58` à `T8_60` et `Selection/13`.

**Réalisés ✅**
- **Crimson Code (K-37)** :
  - vraies touches Retour arrière (« Passer ») puis Entrée 300 ms plus tard : menu à 0,16 s, puis une seule vraie partie (session `diff = 1`) ;
  - même essai pendant l'attente qui suit une manche ratée : partie lancée ;
  - mesure chronométrée dans le client : sans « Passer », l'attente normale après une manche ratée vaut 2,62 s (inchangée) ; « Passer » pendant cette attente → menu en **0,06 s** ;
  - une plaque touchée juste après « Passer » est ignorée ;
  - vraie partie : Espace touche toujours une plaque (1 erreur comptée) ; Retour arrière → bilan → fermeture ; borne libérée, rien versé.
- **Épreuve Rubis (K-38)**, vraies touches et suivi de l'état :
  - introduction : Retour arrière → question (1,7 s), Retour arrière → fermée, Entrée seule → sans effet, Retour arrière → question, Entrée → abandon et bilan « PARTIE ABANDONNÉE » ;
  - la question laissée ouverte se ferme quand la phase 1 commence, l'action est libérée ; Retour arrière en phase quitte toujours comme avant ;
  - **transition après une vraie phase 1** (jouée par un pilote automatique côté client qui appuie au bon moment) : Retour arrière → question (`T8_59`), Entrée → bilan « phase atteinte 1/3, phases réussies 1/3, aucun record ni étoile » ;
  - clic souris sur ABANDONNER → abandon ;
  - manette **simulée** : B ouvre, ferme, rouvre ; A ne provoque pas d'abandon ; Select pas toujours reçu (K-39) ;
  - après chaque abandon : session close côté serveur, registre de récompenses vide, profil de test inchangé (Crédits 0, XP 0, aucun titre, `EpreuveRubis.Records` vide, étoiles vides, `Parties` 0), borne libérée après fermeture, caméra `Custom`, vitesse du personnage rendue, action `APEpreuveCine` retirée ; « Rejouer » repart de l'introduction (phase 1).
- **Azure Network** :
  - **déconnexion pendant le tutoriel** (joueur exclu par le serveur dans Studio) : menu supprimé, aucune session, borne libre, invite réactivée ;
  - **après 30 minutes** (horloge reculée) : menu fermé, borne libre ; réouverture → nouvelle session légitime en mode tutoriel, durée repartie de 0 ;
  - **aucun double lancement** : accueil, Retour arrière puis trois Entrée en 0,3 s → une seule session ; écran final, cinq appuis (Entrée, Espace) en 0,6 s → une seule session ; console sans erreur.
- **Mode édition avant sauvegarde** : `AzureNetworkTest` absent, `ToutesDifficultes` absent, `ModeTestStudio` actif, `STATUT = a_programmer` ; archives identiques aux versions d'avant ; export identique à Studio.

**Non testés ⚠️**
- Vraie manette (A sur ABANDONNER, Select), vrai téléphone (bouton QUITTER commun, qui quitte sans question : K-40).
- Abandon pendant la transition entre les phases 2 et 3 (même code que la transition 1 → 2).
- Phase Crimson Code dans l'Épreuve après la modification (seul le tutoriel est concerné par le changement ; le jeu normal a été rejoué).
- Déconnexion réelle depuis un vrai client (exclusion dans Studio seulement).

### Finalisation de l'étape 8, suite (15/12/2026, D-66, version 444)

Tests en **Play dans Studio**, mode test Studio actif, **profils de test isolés** : aucune donnée réelle touchée. Captures : `Tests/Azure Network/Etape 8/T8_47` à `T8_57` et `Selection/09` à `12`. Les délais de 5 et 30 min ont été vérifiés en **reculant les horloges du serveur** (passerelle `vieillirMenu`), pas en attendant réellement.

**Réalisés ✅**
- **Mode « tutoriel » du serveur** : profil neuf ouvrant Azure → `mode = tuto`. 10 demandes `tutoDebut` et 5 `tutoActivite` envoyées depuis le client (simulation de triche) : **durée totale inchangée** (~1 009 s, reste 791 s), seule l'inactivité est remise à zéro. Vrai clic de souris → signal d'activité (inactivité 212 s → 0,75 s) ; second clic dans les 20 s → aucun envoi (limitation vérifiée).
- **Expirations** : inactivité > 300 s → menu fermé `tuto_inactif`, borne libre, invite réactivée, message côté client (`T8_55`) ; total 1 799 s → ouvert, 1 801 s → fermé `tuto_duree` (`T8_56`). Après retour au menu normal avec un total > 1 800 s : `tutoDebut` refusé (`duree`) 3 fois, `tutoActivite` refusé. Pendant une vraie partie : `tutoDebut` → `partie`, `tutoActivite` refusé.
- **Libération de la borne** : distance 30 studs en mode tutoriel (fermé, borne libre, caméra Custom) ; réapparition du personnage (`LoadCharacter`) ; fermeture du tutoriel ; expirations ci-dessus.
- **Lancement direct** : accueil, vraie touche Retour arrière (« Jouer directement ») → session serveur `diff = 1`, menu revenu en mode normal (`T8_57`) ; écran final, vraie touche Entrée → `diff = 1` ; vrai clic sur « Jouer en Normal » (gabarit téléphone) → `diff = 1` ; écran final, Retour arrière → menu, sans partie.
- **Aucune récompense ni progression par le tutoriel** : après tutoriels et lancements, Crédits 0, XP 0, aucune étoile, records vides, aucune difficulté ouverte, 0 partie ; seul `Tuto = true`.
- **Bouton RÈGLES du menu** : vraie touche H → panneau (`T8_47`, `T8_48`) ; flèches ↓ → défilement jusqu'au bas ; Retour arrière → fermé, menu toujours ouvert ; H / H bascule ; vrai clic sur RÈGLES puis clic à l'extérieur ; `ButtonX` / `ButtonB` simulés.
- **K-35** : pause de l'étape 6 avec « Toutes les règles (H) » (`T8_49`) ; H → règles, pause fermée (`T8_50`) ; H → fermées ; H → indice 1 (après correctif B-62).
- **Écran final** : trois boutons, « Jouer en Normal » doré et plus haut, sur PC (`T8_51`) et gabarit téléphone (`T8_52` : 213 / 247 / 212 px, une seule rangée).
- **Bandeau Hyper sur téléphone** : avant (`T8_53`, chevauchement et « nŒuds ») ; après B-61 (`T8_54`), colonne de gauche sous la carte d'avarie, « nœuds ».
- **Cinq autres jeux, vraies touches** : Ruby Pulse (pas de bouton RÈGLES, H sans effet, menu, partie à 690 points, bilan, M, fermeture) ; Ruby Prism (tutoriel D S, Retour arrière → menu, partie, Espace, bilan, fermeture) ; Crimson Code (partie, Espace, bilan, fermeture) ; Sapphire Tactics (1 → Gardien, clic PASSER, H sans effet, partie, 2 → Lancier, fermeture) ; Épreuve Rubis (briefing fini seul à 18,2 s, partie, bilan, fermeture). À chaque fois : borne libre, caméra Custom, serveur sans mode tutoriel (150 s conservées).
- **Anomalies intermittentes retestées** : Crimson Code, Entrée 300 ms après « Passer » perdue — **reproduite**, cause trouvée (K-37) ; Épreuve Rubis, Retour arrière sans effet **pendant la cinématique d'introduction** — reproduit, cause trouvée (K-38). Scripts non modifiés.
- **8 cycles automatiques** d'ouverture et fermeture (fermeture directe, partie, tutoriel, « Jouer directement ») : borne libre avant chaque ouverture ; état final : borne libre, aucun menu, aucune session. Côté client, états propres aux cycles 3, 5 et 8 (les autres rouverts par le script de test).
- **Console** sans erreur. **Mode édition avant sauvegarde** : `AzureNetworkTest` absent, `ToutesDifficultes` absent, `ModeTestStudio` actif, `STATUT = a_programmer`. Export : taille, lignes et FNV-1a identiques à Studio pour les 6 scripts.

**Non testés ⚠️**
- **Déconnexion** pendant le tutoriel (code de nettoyage du serveur inchangé, non rejoué).
- Attente réelle de 5 et 30 min (horloges reculées).
- Vrai téléphone, vraie tablette, vraie manette (touches de manette simulées).
- Persistance réelle dans le DataStore.

### Finalisation de l'étape 8 (15/12/2026, version 441)

Tests en **Play dans Studio**, mode test Studio actif, **profils de test isolés** (`profilTest`) : aucune donnée réelle touchée. Captures : `Tests/Azure Network/Etape 8/T8_40` à `T8_46` et sélection dans `Tests/Azure Network/Etape 8/Selection/`.

**Réalisés ✅**
- **Conduits d'une case (K-32 → B-59), avant correctif** : carte Normal avec conduits verticaux A4–A5 et D4–D5 posés ; 11 points le long de chacun → **22/22 donnaient une tour**.
- **Après correctif, vrais clics de souris** (carte Normal avec D4–E4 horizontal et D4–D5 vertical d'une case, plus B4–D4 double) : conduit vertical → fiche « CONDUIT D4 → D5 » ; conduit horizontal → conduit ; tours D4, E4, D5 et pastille de D5 → la bonne tour.
- **Balayage par passerelle** (`vise`, même fonction que le clic) : 21 points par conduit, zooms 1,00 / 0,86 / 0,72, souris et toucher, gabarits 844 × 390 (téléphone) et 1180 × 820 (tablette). Conduit horizontal : 13 à 14 points sur 21 retenus (le reste = tours aux extrémités) ; vertical : 8 à 10 points aux zooms 1,00 et téléphone, 4 au zoom 0,86, **0 au zoom 0,72** (conduit entièrement caché par la tour de devant, K-36). Tours testées à 3 hauteurs : **jamais prises par un conduit** (un seul écart, préexistant : la base de D4 cachée par la tour D5 au zoom maximal).
- **B-39 dans les 5 autres jeux, vraies touches** : Ruby Pulse (menu ↓ / ↑ / Entrée, W A S D et flèches en partie : 5 notes réussies, Retour arrière → bilan, M → menu, Retour arrière → fermeture) ; Ruby Prism (tutoriel : D S A ↑ ← W Q Z déplacent le curseur ; partie : Espace tourne un miroir) ; Crimson Code (D W S Q Z → ← ↑ ↓ et A déplacent le curseur, Espace touche une plaque) ; Sapphire Tactics (1 choisit une unité ; 10 touches de déplacement font changer la case survolée) ; Épreuve Rubis (Entrée lance ; phase 1 : 3 notes réussies avec W A S D et flèches ; Retour arrière → bilan). **Aucun blocage** : leurs liaisons sont de priorité 3000 ou 3001, au-dessus du blocage commun (2999).
- **H** : en partie Hyper, H ouvre puis ferme les règles, Retour arrière les ferme sans demander l'abandon ; tutoriel étape 3 : H → règles ; étape 6 : H → indice (règles fermées). Voir K-35.
- **Mémorisation du tutoriel** (profil isolé neuf) : accueil affiché ; vraie touche Retour arrière (« Jouer directement ») → menu, `profil.tuto = true` côté serveur ; fermeture au clavier puis réouverture → **menu directement**, sans tutoriel.
- **Ouvertures et fermetures répétées** : 10 cycles (fermer, tutoriel puis fermer, partie puis fermer) : caméra rendue (Custom), 0 contexte de touches Azure restant (seuls les 6 contextes par défaut de Roblox), plateau retiré, moteur inactif, console sans erreur.
- **Hyper** : carte « Prochaine avarie · phase 2 » lisible (capture `T8_43`) ; bandeau des 4 nouvelles mécaniques **posé sur cette carte** (B-60, capture `T8_45`), corrigé puis vérifié (capture `T8_46`).

**Non testés ⚠️**
- Vrai téléphone, vraie tablette, vraie manette (gabarits et passerelle seulement).
- Persistance réelle du champ `Tuto` dans le DataStore (le mode test garde le profil en mémoire, par conception).
- Hyper en mode « colonnes » (téléphone) après B-60 : code de ce mode inchangé, non recapturé.
- Observation non reproduite : une première frappe Entrée envoyée juste après la sortie du tutoriel de Crimson Code n'a pas lancé la partie (la seconde oui) ; une frappe Retour arrière dans l'Épreuve Rubis est restée sans effet une fois, puis a fonctionné. Le briefing de l'Épreuve ne se passe pas au clavier (bouton PASSER seulement) : comportement d'origine.

### Étape 8 : tutoriel interactif, règles, mécaniques avancées (14/12/2026, D-64, versions 436 et 437)

Play Studio, `ModeTestStudio` activé, profil de test isolé en mémoire (nouveau joueur : 50 000 Crédits de test, 0 XP), fenêtre 1215 × 764, **Studio au premier plan : captures avec la scène 3D**. Captures `Tests/Azure Network/Etape 8/` (T8_01 à T8_39).

**Réalisés avec de vraies entrées (souris et clavier) ✅**
- Accueil à la première ouverture (T8_01) ; « Commencer le tutoriel » par vrai clic.
- Étape 1 : vrais clics C2, C4, B2 (T8_02, T8_03) ; main fantôme sur la bonne tour (correctif B-55).
- Étape 2 : vrai glisser C2 → A2 (T8_05). Étape 3 : vrai clic sur le conduit de 2 cases, vraie touche **D** (B-39, B-56).
- Étape 4 : trois vrais glisser, erreur volontaire commentée « un relais ne crée pas d'énergie » (T8_08), vrai clic sur le conduit puis D → réussite à 9 (T8_10).
- Étape 5 : vraie touche **F** (diagnostic), vrai clic + **Suppr**, vrai **Ctrl+Z** (réseau rétabli à 11), retrait puis vrai glisser simple → 9/12 (T8_12).
- Étape 6 : vraies touches **H** (indice) et **Q** (pause, T8_13) ; Entrée (Continuer, Activer).
- Finale (T8_14), vraie touche **R** (Revoir → étape 1), **Q puis Q** (quitter → menu, T8_15) ; réouverture : le menu s'ouvre sans relancer le tutoriel (option A mémorisée, T8_16).
- Vraie partie Normal lancée depuis le menu après le tutoriel (T8_17) : **H** (règles, T8_18), vrai glisser, **D** (double, T8_21), **Ctrl+Z**, **Q** (confirmation d'abandon, T8_22). Le défaut des touches (B-39) existait donc aussi en partie réelle.
- « Jouer directement » par **Retour arrière** → menu (T8_37). Menu → tutoriel par **T** : étape 1 sans accueil.
- Avancé : présentation « Échangeurs » (T8_31), vrai clic sur **Compris** → fermée ; partie suivante : pas de nouvelle présentation (T8_32). Expert : bandeau discret, chronomètre non arrêté, disparu seul après 8 s (T8_36, puis à gauche T8_38).

**Réalisés par la passerelle de test (fonctions du jeu, sans geste réel) ✅**
- Étape 6 : les **deux solutions** posées par `tuto resoudre` (A et B) sont valides avec les vraies règles, coût minimal **13** pour un budget de 18 (marge 38 %).
- Aller à une étape, pause, finale ; `chevauchements` : 0 tour hors écran ou sous un panneau (étapes 1 et 5, diagnostic ouvert, T8_23, T8_26).
- Tablette : appareil tactile sur l'écran réel (consignes tactiles, aperçu et main sur « Poser », T8_25).
- Téléphone : commande de test `gabarit` 844 × 390 (interface réelle du tutoriel disposée pour ce format, caméra restée sur l'écran réel) : carte, pause et finale lisibles, en-tête corrigé (T8_27 à T8_29, T8_39).
- **Aucune récompense** : photo du profil avant et après tutoriel complet, Revoir et Quitter : **aucune différence** (Crédits, XP, statistiques, Aile Prestige) ; menu toujours « Aucune partie ».
- **Nettoyage** après Quitter : 0 contexte de commandes, caméra `Custom` (70°), aucune interface du tutoriel ni plateau restant.
- **Maintien du menu (B-54)** : tutoriel toujours ouvert après 173 s (fermé à 150 s auparavant).
- Code : 4 modules compilés dans Studio ; sources identiques à Studio (taille, lignes, FNV-1a). Client commun inchangé (`0f019754`), archives identiques à la version 431.

**Non testés ⚠️**
- Vrai téléphone, vraie tablette, vrai toucher, **manette** (touches affichées et repli de `ButtonA` : code seulement).
- Présentations des **avaries** (Hyper) et des **nœuds instables** seuls : Expert les a montrées avec les pertes ; Hyper non joué.
- Son de la finale (écoute réelle : intervention du propriétaire) ; images par seconde non mesurées.
- Rejouer chaque étape séparément : reporté au Kanban (D-64).

### Vérifications avant les essais du propriétaire (14/12/2026, D-60, version 423)

Essais en **Play Studio, `ModeTestStudio` activé** (profil chargé du magasin en mémoire : un seul appel `J_<id>`, 1 profil actif, attributs `CasinoSansSauvegarde` et `ModeTestStudio` posés). Captures 15 à 18 : `Tests/Azure Network/Progression D-58 (captures)/`.

**Réalisés ✅**
- **Victoire en Expert → Hyper** : profil de test avec `Ouvertes = {avance, expert}` ; partie Expert gagnée par les intentions réelles (coût 19/19, 0 refus, 0 anomalie, score 4 171, lettre S) ; cérémonie « NOUVELLE DIFFICULTÉ HYPER » au bilan (capture 16), cadenas HYPER qui s'ouvre au menu (capture 17) ; serveur : `Ouvertes = {avance, expert, hyper}`. Étoiles 1 à 4 versées une fois chacune au registre de test (500/200, 1 000/300, 1 800/500, 3 000/750), comme le prévoient les règles existantes.
- **Conservation des acquis, 8 anciens profils fictifs** (données injectées, puis écriture JSON et relecture `Profils._chargerBrut` / `_donneesDepuis` dans le magasin en mémoire, puis `commencer` serveur sur les 4 difficultés) : sans donnée Azure → NORMAL seul ; record NORMAL → +AVANCÉ ; record AVANCÉ → jusqu'à EXPERT ; record EXPERT → tout ; record HYPER seul → tout ; records NORMAL et AVANCÉ avec `Ouvertes` partiel → jusqu'à EXPERT ; 5 parties sans record → NORMAL seul ; toutes les étoiles sans record → NORMAL seul (étoiles conservées). 8 sur 8 conformes ; reconnexion sans erreur.
- **Vitrine publique des compagnons (K-27)** : magasin de vitrine remplacé, pour la session Play seulement, par un magasin **en mémoire** (passerelle Studio `TestVitrineCompagnons`) ; aucune écriture réelle possible. Tous marqueurs présents : 0 écriture. **Témoin positif** (tous marqueurs retirés) : 1 écriture (clé = identifiant du joueur), ce qui prouve que le test voit bien les écritures. Chaque garde seule (`CasinoSansSauvegarde`, `CasinoProfilTest`, `ModeTestStudio`, marque `ModeTestStudio` du profil) : 0 écriture. Marqueurs rétablis ensuite.
- **K-28 sur téléphone** (Galaxy A06, 705×338, toutes difficultés ouvertes) : les quatre textes et la ligne Hyper tiennent dans les cartes (capture 18). Largeurs mesurées à 27 px : 329, 421, 427, 408 px, et 392 px pour la ligne Hyper, pour 440 px disponibles.
- **Départ du mode test** (nouvelle session Play, sans option) : joueur à 3,4 studs de la borne `AzureNetwork_1`, 0/5 étoile, NORMAL seul ouvert (capture 15).

**Non testés ⚠️**
- Le lancement par la touche F5 du propriétaire lui-même (Play lancé par le MCP, même chemin).
- Couleurs du losange par lettre : **non programmées** (voir [[Problèmes connus]], K-29).

### Progression des difficultés D-58 et correctifs K-22, K-26, K-27 (14/12/2026, D-59, version 421)

Tous les essais en **Play Studio, mode test `ModeTestStudio` activé pendant l'essai** (profil chargé depuis le magasin en mémoire, profil de test de l'Aile, aucun vrai magasin touché). Captures : `Tests/Azure Network/Progression D-58 (captures)/`.

**Réalisés ✅**
- Nouveau joueur : zéro étoile, seul NORMAL ouvert ; trois cartes assombries avec cadenas et condition, non sélectionnables (captures 01, 07).
- Contournements refusés : carte verrouillée choisie puis « Jouer » (refus local et explication) ; bouton REJOUER du bilan sur HYPER verrouillé (refus) ; demandes directes `commencer` au serveur pour 2, 3, 4 et « 4 » (`verrou_difficulte`), pour 0, 1,5 et 5 (`difficulte`) ; passerelle serveur `commencer` HYPER (`verrou_difficulte`).
- Aucun déblocage : après un abandon (QUITTER) ; après une partie validée non gagnée (close par le serveur) ; après un chronomètre expiré en HYPER (`Temps écoulé`, 0 étoile, 0 record, `Ouvertes` inchangé, losange « - », capture 11).
- Victoire NORMAL (réseau optimal) : `Ouvertes = { avance = true }`, `debloquee = 2`, lettre **S** (capture 14), cérémonie au bilan (captures 08, 09), cadenas qui s'ouvre au menu puis AVANCÉ choisi (captures 02, 03). Victoire AVANCÉ : EXPERT débloqué (capture 05, avant retouche).
- Économie inchangée : versements du registre de test 500 crédits / 200 XP (étoile 1) puis 1 000 / 300 (étoile 2), une seule fois.
- Reconnexion avec des données isolées : profil de test de l'Aile écrit au format JSON dans le magasin **en mémoire**, oublié, relu par `Profils._chargerBrut` / `_donneesDepuis` puis repris : `Ouvertes`, étoiles et record conservés ; menu rouvert avec NORMAL et AVANCÉ ouverts ; EXPERT toujours refusé par le serveur.
- Nouvelle session Play : on repart de zéro (NORMAL seul), comme un nouveau joueur.
- Option `ToutesDifficultes = true` : quatre difficultés ouvertes, zéro étoile, bandeau « toutes difficultés » (capture 13) ; attribut retiré ensuite.
- Cinq autres jeux re-testés (Ruby Pulse, Ruby Prism, Crimson Code, Épreuve du Rubis, Sapphire Tactics) : côté serveur, toutes leurs difficultés démarrent et s'abandonnent, sans `ouvertes` ni `debloquee` ; une partie close par le serveur passe par `terminer` sans erreur ; côté client, menu sans cadenas, lancement réel puis sortie vers le bilan.
- Lisibilité : PC 1215×764 ; Galaxy A06 705×338 (condition et « VERROUILLÉ » sans chevauchement après retouche, capture 12) ; iPad Pro 13" 1375×1032 (captures 04, 13) ; K-26 : rangées 1 à 6 lisibles sur iPad (capture 10).
- Logique pure (Edit) : `Liste` sans données = 1000 ; `{avance}` = 1100 ; record NORMAL = 1100 ; record EXPERT = 1111 (conservation des acquis) ; jeu sans progression = tout ouvert ; barème `S A B B C` pour des écarts 0 à 4.

**Non testés ⚠️**
- Vraie reconnexion (quitter puis revenir) : impossible avec un seul client Studio et un magasin en mémoire qui disparaît à l'arrêt ; seul le chemin de sauvegarde et de relecture a été rejoué.
- Manette : navigation entre cartes (les flèches et la croix sautent les cartes verrouillées par lecture du code, non essayées avec une manette).
- Garde de la vitrine des compagnons (K-27) : vérifiée par lecture du code seulement. → ✅ testée en Play le 14/12/2026 (version 423, ci-dessus).
- Son de l'animation : non écouté.
- Profils réels antérieurs à D-58 avec records Azure : aucun n'existe (jeu invisible) ; la conservation des acquis n'a été vérifiée que par la logique pure.
### Correctifs avant l'étape 8 (14/12/2026, version 417)
**Réalisés ✅** (Play dans Studio, mode test Studio : profil en mémoire + profil de test de l'Aile + économie simulée « registre »)
- Mode test : profil chargé uniquement depuis le magasin en mémoire (1 appel `J_<id>`, marque présente), Aile en profil de test, Azure Network en service, joueur placé à 3,9 studs du poste. Empreintes de `Profils`, `AilePrestigeJeux`, `ClientAilePrestigeJeux` inchangées.
- Signaux 60 s et 30 s déclenchés une fois chacun ; pulsation chaque seconde sous 30 s.
- Défaite par le temps (Hyper) : « Temps écoulé », 1/3 phase, aucune étoile ni record, registre vide.
- Quota Hyper : 4ᵉ modification bloquée côté client ; envoyée brute, refusée par le serveur (`quota`) ; client et serveur identiques.
- Synchronisation après refus : 0 prédiction en attente ; deux intentions rapprochées : une seule appliquée.
- Partie Normal gagnée en 4 conduits + activation ; étoile 1 notée `test=true` (profil temporaire).
- Menu rouvert après victoire : ligne RECORD correcte ; étoile 4 tient dans sa ligne.
- Caméra après Ruby Pulse : non reproduite (avec et sans 15 étoiles Rubis).
- Simulateur d'appareils : Galaxy A06, iPhone 17 Pro, iPad Pro 13 pouces (Hyper 7×7) ; libellés corrigés puis revérifiés sur Galaxy A06.
- Échantillon de cartes (mode édition, 120 graines par difficulté) : Normal 2 à 5 conduits (aucune à 1).
- Captures : `Tests/Azure Network/Correctifs avant etape 8 (captures)/` (6 images).

**Non testés ⚠️**
- Vrai téléphone, vraie manette, sons (signaux comptés, non écoutés).
- Mode test lancé à la main par le propriétaire (case `Enabled` cochée dans Studio).
- Portrait (jeu en paysage).

### Étapes 7c et 7d (14/12/2026, D-56)
**Réalisés ✅** (Play dans Studio, profil isolé `profilTest`, économie simulée « registre », photo du vrai profil restaurée, 0 différence)
- **Normal 5×5 jusqu'à la victoire** : prédiction immédiate puis confirmée ; serveur 1 action, 0 anomalie ; diagnostic sur réseau invalide ; bilan 2 500 points, code `AN2-N-525BE796`, distinction, record, étoile 1 inscrite une fois.
- **Hyper 7×7, 3 phases jusqu'à la victoire** : avaries cohérentes avec la carte (phases 2 et 3) ; chronomètre 10:24 restant, temps 01:36, score 5 371 ; 5 étoiles inscrites une fois chacune, montants inchangés.
- **Passer** : accepté une seule fois avant le départ (départ avancé de 2,4 s, `t0` = départ) ; refusé après le départ et aux essais suivants, départ et `t0` inchangés ; action avant le départ bloquée.
- **Refus avec message** : `existe`, `fixe`, `jauge`, `passer_refuse`, éléments non alignés.
- **QUITTER** : bouton commun masqué ; confirmation (Retour, Q, Entrée) ; abandon sans record ni étoile, registre inchangé.
- **Tactile** par appuis simulés à l'écran : sélection, aperçu, pose, fiche.
- **Fermeture** : caméra Custom, champ de vision 70, HUD, personnage restaurés ; monde et contexte de commandes supprimés.
- **Non-régression** : Ruby Pulse, Crimson Code, Ruby Prism, Épreuve du Rubis, Sapphire Tactics ouverts, joués, fermés sans erreur.
- **Formats d'écran (calcul `simulerEcran`, interface réelle)** : 7 formats de 667×375 à 1920×1080, cartes 6×6 et 7×7 : 0 élément hors écran ou sous un panneau, zones tactiles ≥ 44 points.
- **Performances** : rendu CPU 7,4 ms contre 7,2 ms sans le jeu ; Lua +1 Mo ; 1 017 instances ; aucune nouvelle lumière.
- Captures : `Tests/Azure Network/Etape 7c-7d (captures)/` (14 images).

**Non testés ⚠️**
- Vrai téléphone, simulateur d'appareils, vraies touches, manette, sons.
- Refus de quota ; fin de partie par le temps et signaux de 60 et 30 s.
- Images par seconde réelles (Studio plafonne à 15 i/s sans le focus).

### Étape 7a (14/12/2026, D-55)
**Réalisés ✅** (Play dans Studio, profil isolé, économie simulée « registre »)
- Partie normale 5×5 et Hyper 7×7 ouvertes par la borne. Pose, jauge, annulation et retrait acceptés. Refus attendus `fixe` et `lien_inconnu` reçus.
- Pointage, zoom plafonné, curseur, recentrage.
- Fermeture : caméra, champ de vision 70, HUD, personnage restaurés ; aucun reste ; 3 ouvertures successives ; réapparition en pleine partie.
- Non-régression du client commun : Ruby Pulse, Ruby Prism, Crimson Code, Sapphire Tactics, Épreuve du Rubis.
- Données : 0 écriture réelle ; photo du vrai profil restaurée, 0 différence.
- Cadrage `CalculerCadrage` **calculé** pour 4 formats d'écran (grille entre 13 et 85 % de la hauteur).

**Non testés ⚠️**
- Le nouveau cadrage en Play après réinstallation.
- Vrai clavier, manette et téléphone : seuls des appels directs ont été faits.
- Prédiction client corrigée en cas de refus, et transition d'entrée (prévues en 7c).

### Finition visuelle (14/12/2026, D-53)
**Réalisés ✅**
- **Reconstruction** de la maquette sans erreur ; les 9 conduits sont acceptés.
- **Comptage :** 651 pièces, 24 faisceaux, 1 lumière, 0 particule, 56 billboards, 18 textures.
- **Captures** AN-E6F-1 à 7 : joueur, vue générale, mur, voûte, générateur, relais, faille.
  - Première série : la vue générale était placée hors des murs, et la texture du mur n'était pas encore chargée.
  - Les deux ont été refaites.
- **Vérifié :** `STATUT = "a_programmer"`, attribut `AzureNetworkTest` absent avant la sauvegarde. Export de `Monde.luau` identique à Studio (FNV `5b9f9c4f`, 26 839 octets, 535 lignes).

**Non testés ⚠️**
- Le **contrôle complet des 126 empreintes n'a pas été refait**. Seul `Monde` a été modifié ; `Flux` et `MaquetteAzureNetwork` ont été vérifiés inchangés.
- Le mode Play, un vrai téléphone, les images par seconde, la simulation mobile (reportée à l'étape 7, E6-2).
- La validation des nouvelles captures par le propriétaire.

## Azure Network, étapes 4 et 5 : intégration au moteur (10/12/2026)

Tests faits dans **Roblox Studio**, en mode édition puis en mode Play. Conditions :
- **profil de test isolé** ;
- économie simulée en **registre** : aucun Credit réel versé ;
- intentions envoyées par le vrai `RemoteEvent` du client.

Le détail est dans [[Azure Network - Étapes 4 et 5 (intégration au moteur)]].

### Réalisés ✅
- **Mode édition :**
  - 76 tests sur 76 pour les règles ;
  - 65 tests sur 65 pour `TestsHyper`, dont 11 tests de la **vérification de secours** (JH-3) : secours par le plan, secours élargi, `non_confirme` sans pénalité, chrono rendu, actions bloquées pendant la vérification.
- **Jeu invisible**, vérifié en Play avant et après les tests : 9 bornes, Azure non branché, aucune génération, console propre.
- **Avec le drapeau de test :**
  - 11 bornes ; réserve de 3 cartes par difficulté en environ 14 s ;
  - partie tirée de la réserve par le vrai `RemoteFunction` ; anti-répétition vérifié.
- **Parties :**
  - Normal réussie, puis **seconde** Normal réussie : aucune double récompense ;
  - Expert réussie : étoiles 2 à 4 ;
  - Hyper en 3 phases : seule l'étoile 5 est nouvelle ;
  - bilan : **5 versements pour 5 étoiles**.
- **Hyper :**
  - piège refusé `non_viable`, avec la phase annoncée ;
  - 4e modification refusée `quota` ;
  - chrono dépassé : aucune étoile.
- **Triche :**
  - 16 envois piégés et une rafale de 150 envois : champs étrangers ignorés, 93 anomalies comptées ;
  - réussite d'un robot en 0,79 s : **non validée** (aucune étoile, aucun versement, aucun record, aucune solution).
- **Fins de partie :** abandon (bouton), mort du personnage et déconnexion : aucun versement, aucune solution, session supprimée.
- **Solution :** jamais dans l'état public ; envoyée seulement après la clôture.
- **Autres jeux de l'Aile :**
  - Ruby Pulse, Ruby Prism, Crimson Code, Sapphire Tactics : démarrage et abandon sans versement ;
  - Épreuve du Cœur de Rubis : refusée sans étoiles ; démarrage avec un profil de test à 15 étoiles.

### Non testés ⏳
- **Écriture du classement mondial :** interdite dans Studio et pour les profils de test, afin de protéger les vraies données.
- **Plusieurs joueurs simultanés :** un seul joueur est possible dans Studio.
- **Interface du joueur** (étape 7) et **parties humaines** (étape 10).
- **Vrai serveur Roblox.**

## Azure Network, étape 3 : mode Hyper (10/12/2026)

Ces tests ont été exécutés dans **Roblox Studio en mode édition** (aucun joueur ni profil concerné), sauf le dernier, fait en mode Play. Le détail est dans [[Azure Network - Jalon 1 bis (étape 3)]].

### Réalisés ✅
- **54 tests** de `TestsHyper`, tous réussis : avaries, transposition, faisabilité, transitions, quota (4e modification refusée), annuler et recommencer, chrono de 720 s, 11 intentions invalides, étoiles et score, solution seulement après la clôture, état public sans fuite.
- **Campagne Hyper (300 graines, 250 cartes) :**
  - plan valide, optimal et dans le quota pour 250 cartes sur 250 ;
  - plan **rejoué par intentions** : 250 victoires, avec les 5 étoiles ;
  - 400 réseaux condamnés sur 400 refusés à l'activation ;
  - viabilité : 0 écart sur 1 833 comparaisons avec un contrôle indépendant, 0 résultat incertain ;
  - déterminisme vérifié ;
  - viabilité en 2,7 ms au pire, génération en 472 ms au pire.
- **J1-1 :** Expert 25,2 % et Hyper 27,2 % de cartes à pertes. Aucune solution optimale sans perte sur ces cartes (contrôle indépendant en Expert).
- **Non-régression :**
  - 76 tests des règles, force brute et symétries (0 écart) ;
  - Normal et Avancé identiques à l'étape 2 ;
  - Expert : 0 anomalie.
- **Mode Play :** aucune erreur, bornes `a_programmer`.

### Non testés ⏳
- Un vrai serveur Roblox.
- Le moteur commun : versement unique des étoiles, records, classement (étape 4).
- Toute partie humaine : il n'y a encore ni client ni interface.

## Azure Network, étapes 1 et 2 (09/12/2026)

Ces tests ont été exécutés dans **Roblox Studio en mode édition** (modules appelés directement, aucun joueur ni profil concerné), sauf le dernier, fait en mode Play. Le détail est dans [[Azure Network - Jalon 1 (étapes 0 à 2)]].

### Réalisés ✅
- **76 tests unitaires** de `AzureNetworkLogique`, tous réussis :
  - liens possibles, pose, ports, budget, sens ;
  - circulation et priorité N-E-S-O ;
  - bifurcations, jonctions, fuites, déficits, pertes, boucles, surchauffe ;
  - définition des modifications Hyper ;
  - transport réseau ;
  - 400 réseaux aléatoires (conservation, équivalence entre validité et contraintes locales) ;
  - performance : 0,018 ms par évaluation 7×7.
- **Solveur comparé à l'énumération complète** sur 254 petites cartes : 0 écart (minimum, nombre de solutions optimales, nombre de réseaux valides).
- **Solveur et symétries** (miroir, transposition) sur des cartes générées : 0 écart sur 1 180 comparaisons.
- **Campagne de 500 graines par difficulté** : 1 970 cartes.
  - 0 solution invalide ; 0 fuite dans la carte publique ; codes de carte justes.
  - Déterminisme : 393 cartes regénérées à l'identique.
  - Bande de complexité respectée.
  - Au plus 75,5 ms par carte (Expert).
- **Recréation d'une carte par son code** (`AN1-E-00000001`) : identique.
- **Mode Play** : démarrage sans erreur, bornes Azure Network toujours `a_programmer`, nombre de bornes actives de l'Aile inchangé (9).

### Non testés ⏳
- Génération sur un vrai serveur Roblox.
- Mode Hyper complet (étape 3).
- Toute partie jouée : le module serveur, le client et l'interface n'existent pas encore.

## Sapphire Tactics (01/12/2026)

### Réalisés ✅
- 25 tests de règles.
- Tutoriel complet (8 étapes).
- Parties complètes en Normal, Avancé, Expert et Hyper.
- 5 étoiles = 11 100 Crédits, une seule fois.
- Égalité à la limite, défaite, abandon (arrêt de l'IA), 3 temps dépassés = défaite, durée maximale = égalité, blocage = égalité.
- Triche refusée et comptée en anomalies.
- Caméra restaurée après les résultats.

### Réalisés le 09/12/2026 ✅
Tests en Play, profil de test isolé (niveau 25, Maître Rubis), vitesse de l'IA ×0,15 :
- **Ouvertures répétées** (B-01) : 3 ouvertures de la borne `SapphireTactics_1` → 1 seul monde 3D.
- **Fermeture en cours de partie :**
  - 0 monde, caméra `Custom`, HUD rétabli, personnage libre, souris rendue ;
  - côté serveur : session close, borne libérée, partie notée abandon, aucune récompense.
- **HUD** (B-11) : invisible sur 15 échantillons pendant le tutoriel et 25 pendant la partie (avant correctif : `01010000`, clignotement), rétabli après fermeture.
- **Tutoriel → menu** : monde détruit, caméra `Custom`.
- **Simulation d'équilibre**, 96 parties IA contre IA, en mémoire :
  - le « joueur » est joué par l'IA de niveau 2 ou 3 ;
  - 4 parties par configuration ;
  - budget de réflexion de 0,35 s (plus faible que les 2,5 s du jeu réel : HYPER y est sous-estimé).
  - Voir [[Sapphire Tactics]].
- Console : aucune erreur du jeu.

### À faire ⏳
- [ ] Contrôle visuel de l'éblouissement en vue de dessus (B-05), par le propriétaire.
- [ ] Deux joueurs réels sur les 2 bornes ; mobile et manette physiques ; classement mondial.

## Systèmes antérieurs (avant le 22/11/2026)

⚠️ Les tests des étapes 1 à 10 de l'économie d'origine et des phases des compagnons ne sont **pas documentés** dans les sources disponibles.

À faire avant l'ouverture : test à deux joueurs (compagnons, aura, célébrations) et test sur téléphone.

## Cartes à plusieurs (23/11/2026)

- ✅ Captures de parties de test : salle d'attente, huit américain à 10, rami, belote, salon privé, gains (simulations et bots).
- ⏳ **Test réel à 2 joueurs jamais fait** : invitation, refus d'un non-ami, gains réels.
