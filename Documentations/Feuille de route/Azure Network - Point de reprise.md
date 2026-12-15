---
type: feuille-de-route
statut: en-cours
maj: 2026-12-15
source: fin des étapes 4 et 5 le 10/12/2026 (message du propriétaire : « arrête-toi après l'étape 5 pour me présenter ton rapport ») ; [[Azure Network - Étapes 4 et 5 (intégration au moteur)]]
tags: [grand-casino, feuille-de-route, azure-network, zone/salon-saphir, reprise]
---

# Azure Network — Point de reprise (étape 8 faite, 14/12/2026)

> [!important] 15/12/2026 : **AILE PRESTIGE EN PAUSE** (D-68) — point de reprise complet
> Le propriétaire reprend le casino principal (voir [[Hall - Essai visuel S01 et audit]]).
> - **Avancement d'Azure Network :**
>   - étapes 0 à 8 faites et validées ; étape 7 bis faite ;
>   - étape 8 validée (D-65 à D-67) ; dernière version de l'Aile : **447** ;
>   - jeu toujours **invisible** (`STATUT = "a_programmer"`) jusqu'à l'étape 12.
> - **Aucun correctif en cours** : D-67 était terminé avant la pause.
> - **`ModeTestStudio` désactivé** le 15/12/2026, à la demande du propriétaire (point de retour : version **448**). Pour rejouer Azure Network en mode test : le réactiver, puis lancer Play. ⚠️ Sans lui, Play charge le **vrai profil** du compte Studio.
> - **Problèmes restants :**
>   - K-36 : accéder aux conduits masqués depuis la fiche d'une tour, prévu **à l'étape 10** ;
>   - K-39 : Select simulé pas toujours reçu (outil de test) ;
>   - K-40 : bouton QUITTER commun sans confirmation (comportement d'origine).
> - **Jamais testé :**
>   - vraie manette et vrai téléphone ;
>   - abandon pendant la transition des phases 2 → 3 de l'Épreuve Rubis ;
>   - déconnexion d'un vrai client.
> - **Prochaine étape : étape 9, seulement sur accord du propriétaire**, quand l'Aile Prestige redeviendra prioritaire. Relire d'abord [[Azure Network - Plan de réalisation]] (étape 9) et ce point de reprise.

> [!note] 15/12/2026 : version 444 validée ; correctifs ciblés faits (D-67), version 447
> - **Fait :** Crimson Code, « Passer » sans attente (K-37 / B-63) ; Épreuve Rubis, abandon avec confirmation pendant les cinématiques (K-38 / B-64). Azure Network inchangé : déconnexion, nouvelle session après 30 min et absence de double lancement **vérifiées**.
> - **Gardé :** K-36 pour l'étape 10. Nouveaux points connus K-39 et K-40 (voir [[Problèmes connus]]).
> - ~~`ModeTestStudio` toujours **activé**.~~ Désactivé le 15/12/2026 (D-68). **Prochaine étape :** étape 9, **seulement sur accord**.

> [!note] 15/12/2026 : propositions 1 et 2 validées (D-66) ; finalisation de l'étape 8 terminée, version 444
> - **Fait :** mode « tutoriel » du menu côté serveur (5 min sans activité, 30 min au total depuis la première ouverture, distance conservée ; autres jeux à 150 s) ; signal de 45 s retiré ; « Jouer directement » et « Jouer en Normal » lancent une vraie partie Normal (`TUTO_JOUER_DIRECT`) ; bouton RÈGLES du menu (`BOUTON_REGLES`, touche H) ; « Toutes les règles » dans la pause (K-35) ; écran final à trois boutons ; B-61 (bandeau Hyper sur téléphone) ; B-62.
> - **Vérifié :** voir [[Registre des tests]] (D-66). Délais vérifiés en reculant les horloges ; **déconnexion non rejouée** ; vrais appareils mobiles et manette non testés.
> - ~~**Proposé, non appliqué :** K-37 (Crimson Code, ~2,8 s après « Passer ») et K-38 (Épreuve Rubis, Retour arrière ignoré pendant la cinématique) ; scripts de ces jeux non modifiés.~~ Faits ensuite (D-67, version 447). K-36 : piste « conduits masqués depuis la fiche d'une tour » à étudier plus tard.
> - `ModeTestStudio` toujours **activé**. **Prochaine étape :** essais du propriétaire. **Ne pas commencer l'étape 9.**

> [!note] 15/12/2026 : étape 8 validée sous réserve des essais personnels (D-65) ; finalisation faite en partie, version 441 (suite : D-66 ci-dessus)
> - **Fait :** conduits d'une case sélectionnables en partie réelle (B-59, choix 3D) ; bandeau Hyper sous la carte d'avarie (B-60). Archives `*_AvantEtape8Finalisation`.
> - **Vérifié :** B-39 absent des cinq autres jeux (vraies touches) ; H ; mémorisation du tutoriel ; 10 ouvertures et fermetures ; captures choisies dans `Tests/Azure Network/Etape 8/Selection/`.
> - ~~**En attente de validation (rien d'appliqué) :**~~ (validé et appliqué : D-66) client commun (« Jouer directement » → vraie partie Normal ; bouton RÈGLES ; options `TUTO_JOUER_DIRECT` et `BOUTON_REGLES`) ; serveur (mode « tutoriel » du menu : inactivité réelle 5 min, plafond 30 min) ; K-35 (règles dans la pause de l'étape 6).
> - `ModeTestStudio` toujours **activé**. **Prochaine étape :** accord du propriétaire sur les deux propositions, puis ses essais. Ne pas commencer l'étape 9.

> [!important] 14/12/2026 : étape 8 (tutoriel) validée (D-64) et **faite**, versions 436 et 437 ; **validation personnelle du propriétaire attendue avant l'étape 9**
> - **Ajouté :** modules `AzureNetworkClient.Tutoriel` (accueil « Jouer directement / Commencer le tutoriel / Toutes les règles », six étapes sur le vrai plateau, main fantôme, validations automatiques, remarques sur les erreurs, indice, pause, finale renforcée) et `AzureNetworkClient.Regles` (règles complètes, touche H ; présentations des échangeurs, pertes, nœuds instables et avaries : carte en Normal / Avancé, bandeau de 8 s en Expert / Hyper). Dernière énigme : deux solutions au coût 13, budget 18 (38 %).
> - **Corrigé :** vraies touches D, Ctrl+Z, Q, Espace, A et flèches qui ne marchaient pas, **aussi en partie réelle** (B-39, absorbées par le blocage du personnage du client commun) ; tutoriel fermé par le serveur à 150 s (B-54, contourné côté client) ; défauts trouvés en test (B-55 à B-58).
> - **Inchangés :** serveur, profils (option A : champ `Tuto` existant), moteur commun, client commun (`0f019754`), règles, génération, équilibrage, économie. Aucun Crédit, XP, étoile, record ni déblocage (photo du profil identique).
> - **Testé :** en Play avec de vraies entrées et captures 3D (`Tests/Azure Network/Etape 8/`, 39 captures) ; tablette et téléphone **simulés** (appareil tactile, gabarit 844 × 390). Détail : [[Registre des tests]].
> - **Non vérifié :** vrai téléphone, vraie tablette, manette, son de la finale, présentation des avaries (Hyper non joué).
> - **Proposé, non appliqué (accord nécessaire) :** client commun : « Jouer directement » qui lance aussitôt une partie (aujourd'hui : retour au menu, K-34) et bouton « RÈGLES » dans le menu ; serveur : `MENU_INACTIF` adapté pendant un tutoriel (K-33).
> - Au Kanban : rejouer une étape précise (D-64) ; conduits d'une case difficiles à cliquer en partie (K-32).
> - `ModeTestStudio` toujours **activé**. **Prochaine étape :** essais du propriétaire. Ne pas commencer l'étape 9.

> [!note] Historique : 14/12/2026 : étape 7 bis validée par le propriétaire après ses parties (D-63) ; étape 8 (tutoriel) ~~**proposée, en attente d'accord**~~ validée ensuite (D-64)
> - ~~**Rien n'est programmé** pour l'étape 8~~ Programmée ensuite (ci-dessus) ; Studio inchangé depuis la version 431 ; aucune sauvegarde de place.
> - Maquettes (9 pages) : `Assets/UI/Azure Network/maquettes-8/` (`build.py`, rendus PNG dans `rendus/`).
> - **Déroulement proposé** : carte d'accueil à la première découverte (Commencer / Plus tard) ; 1 Découverte (cliquer générateur, relais, phare) ; 2 Première connexion (G6 en C2, phare 1 en B2) ; 3 Simple ou double (phare B2 passe à 2, passer le conduit en double) ; 4 Relais (carte de la capture, deux solutions dont une sans E2 : relais facultatif) ; 5 Ressources (erreur volontaire C4→E4 en double, diagnostic, matériel 12, « énergie non envoyée » inutile à distribuer) ; 6 Mise en pratique (G5, phares 1/2/2, matériel 16, solution unique, activer le réseau) ; fin (vague de victoire, aucune récompense).
> - **Cartes vérifiées dans Studio** (lecture seule, vraies règles `AzureNetworkLogique`, recherche exhaustive) : étape 2 et 3 une solution (coût 1, puis 2) ; étapes 4 et 5 deux solutions (coût 9) ; étape 6 une solution (coût 15/16).
> - **Technique proposée** : nouveau module client `AzureNetworkClient.Tutoriel` remplaçant le bouchon `AN:LancerTutoriel` ; serveur simulé côté client (aucune session serveur, donc aucune récompense possible) qui applique les intentions avec les règles partagées ; aucun changement du serveur ni du client commun.
> - **Mémorisation (à choisir)** : A recommandée, champ `Tuto` existant (aucune modification des profils) ; B nouveau champ `TutoFini` (touche profils, serveur et client commun).
> - **Prochaine étape :** accord du propriétaire sur le déroulement, les maquettes et l'option de mémorisation. Ne pas commencer l'étape 9.

> [!note] Historique : 14/12/2026 : étape 7 bis validée (D-62) et réalisée, version 431
> - **Sélection (K-30 corrigé)** : rayon dans le repère des entrées, sans décalage fixe ; toute la tour est sélectionnable, du socle au badge, avec tolérance (14 px, 22 au toucher). 30/30 vrais clics corrects.
> - **Lisibilité** : badges de rôle (générateur hexagonal avec éclair, relais losange saphir avec ports, nœud instable losange doré, phare rond avec anneau reçu / demande), fiches avec rôle, coordonnées, énergie engagée / disponible, ports utilisés et « k à envoyer ». Modèles 3D conservés. Nouvelle planche de pictogrammes `rbxassetid://109309205433856` (source : `Assets/UI/Azure Network/icones/planche_7bis.py`).
> - **Connexions** : destinations compatibles cerclées, aperçu avec conséquences, simple ou double ; **glissement** souris et doigt en plus du clic ; au toucher, carte de pose avec confirmation ; un glissement relâché ailleurs ne pose rien.
> - **Aides** (réglage dans la légende : Auto par défaut, Toujours, Réduites ; sans effet sur scores, étoiles, récompenses, progression) : état du réseau cliquable, bilan d'énergie, légende, vue énergie (touche V), légende (touche L), phrase guidée en première partie Normal, rappel après 60 s (Normal), conseils en Normal seulement. Diagnostic : « Voir » localise la tour.
> - **Panneaux** : ne couvrent pas les tours (état du réseau réduit ou replié, légende à droite ou repliée, toujours rouvrable).
> - **Non modifiés** : serveur, client commun, règles, génération, équilibrage, économie, progression. Modules touchés : `AzureNetworkClient`, `Interface`, `AzureNetworkConfig` (`C.AIDES`), nouveau `Aides` ; archives `*_AvantEtape7bis` (4).
> - **Limites connues** : réglage des aides et phrase guidée mémorisés pour la session seulement ; vue énergie et légende sans bouton de manette ; captures 3D à refaire avec Studio au premier plan ; vrai téléphone non testé ; en vue rapprochée, des tours de bord peuvent passer sous un panneau (« Recentrer » règle).
> - `ModeTestStudio` toujours **activé**. **Prochaine étape :** essais du propriétaire ; l'étape 8 (tutoriel) **seulement sur accord**.

> [!note] Historique : 14/12/2026 (nuit) : étape 7 bis demandée (ergonomie et compréhension), propositions présentées, ~~en attente d'accord~~ validées (D-62)
> - Diagnostic mesuré du décalage de sélection (K-30) ; propositions et 7 maquettes : `Assets/UI/Azure Network/maquettes-7bis/`.
> - ~~Rien n'est programmé.~~ Programmé ensuite (version 431, ci-dessus).

> [!note] Historique : 14/12/2026 (soir) : couleurs du losange faites (K-29, D-61), version 425
> - Option du client commun `NOTES_COULEURS` (désactivée par défaut), activée pour Azure Network seulement : S or animé, A saphir, B argent, C bronze, tiret gris fixe. Cinq autres jeux vérifiés inchangés ; animations arrêtées à la fermeture du bilan.
> - `ModeTestStudio` toujours **activé** pour les essais du propriétaire.
> - **Prochaine étape :** parties personnelles du propriétaire. L'étape 8 (tutoriel) **seulement sur accord**.

> [!note] Historique : 14/12/2026 (clôture) : version 421 validée (D-60), vérifications faites, mode test activé, version 423
> - Vérifié en Play : Expert gagné → HYPER débloqué ; acquis de 8 anciens profils fictifs conservés ; vitrine des compagnons jamais écrite pour un profil de test (témoin positif en mémoire). K-28 corrigé (textes courts, capture 18).
> - **`ModeTestStudio` activé** pour les essais du propriétaire : F5 → devant la borne, 0 étoile, NORMAL seul ; progression gardée pendant la session, remise à zéro à la suivante. Ne pas le désactiver sans accord.
> - **En attente d'accord** : couleurs du losange par lettre (K-29), modification du client commun présentée le 14/12/2026.
> - **Prochaine étape :** parties personnelles du propriétaire. L'étape 8 (tutoriel) **seulement sur accord**.

> [!note] Historique : 14/12/2026 (nuit, fin) : progression des difficultés faite (D-58, D-59), version 421
> - **Fait, pour Azure Network seulement** (accord D-59) : NORMAL ouvert ; une victoire **validée par le serveur** ouvre la difficulté suivante, pour toujours (champ `Ouvertes` du profil de jeu). Rien après une défaite, un abandon ou un chronomètre expiré. Étoiles, récompenses et économie **inchangées**.
> - **Architecture réutilisable** : module partagé `ReplicatedStorage.AilePrestige.ProgressionDifficultes` ; un jeu y participe en déclarant `CONFIG.PROGRESSION`. Seul `AzureNetworkConfig` le déclare : les cinq autres jeux sont inchangés (re-testés).
> - **Moteur** `AilePrestigeJeux` : refus `verrou_difficulte` au départ (menu, Rejouer, demande directe), déblocage dans `terminer`, `ouvertes` dans le résumé du profil, options de test `toutesDifficultes` et `donnees`. **Client commun** : cartes assombries avec cadenas et condition, sélection protégée, cérémonie au bilan, ouverture animée du cadenas au menu.
> - **Corrections** : K-22 (lettre S/A/B/C du losange), K-26 (chiffres de rangées sur iPad), K-27 (vitrine des compagnons jamais écrite pour un profil de test), ligne de record raccourcie sur téléphone.
> - **Mode test** `ModeTestStudio` (désactivé) : nouveau joueur par défaut (zéro étoile, NORMAL seul) ; attribut `ToutesDifficultes = true` pour tout ouvrir.
> - **Place : version 421**, sans publication (418 à 420 non faites par Claude). Attribut `AzureNetworkTest` absent, `STATUT = "a_programmer"`, `ModeTestStudio` désactivé. Captures : `Tests/Azure Network/Progression D-58 (captures)/`.
> - **Prochaine étape :** parties personnelles du propriétaire ; l'étape 8 (tutoriel) **seulement sur accord** ; généralisation aux autres jeux à décider jeu par jeu ([[Idées - Index]]).

> [!note] Historique : 14/12/2026 (nuit, suite) : nouvelle règle de progression des difficultés (D-58), mise en œuvre ensuite (D-59)
> - Règle validée : Normal ouvert, puis chaque difficulté se débloque par une victoire dans la précédente, définitivement. Économie inchangée.
> - ~~**Rien n'est encore programmé**~~ (fait le 14/12/2026, version 421) : la mise en œuvre demande de petites retouches du moteur commun (serveur `AilePrestigeJeux` et client `ClientAilePrestigeJeux`), présentées au propriétaire le 14/12/2026 avec impacts, migrations et risques. **En attente de son accord.**
> - Généralisation aux autres jeux : à étudier ([[Idées - Index]]). Tutoriel (étape 8) : toujours pas commencé.

> [!note] 14/12/2026 (nuit) : passe de corrections faite (D-57), le propriétaire joue avant l'étape 8
> - 7c et 7d **validées** (D-57). Corrections : étoile 4, ligne RECORD du menu, aperçu d'une case, titre sous la barre Roblox, libellés sur téléphone. Vérifications : signaux 60/30 s, défaite par le temps, quota Hyper, synchronisation, caméra après Ruby Pulse (non reproduite), simulateur d'appareils.
> - **Nouveau mode test Studio** `ServerScriptService.ModeTestStudio`, **désactivé** : présenté au propriétaire, à valider (D-57 demandait de le présenter avant toute modification des systèmes communs ; aucun n'a été modifié).
> - **En attente du propriétaire** : choix de la note du losange (K-22) ; validation du mode test ; parties personnelles. **L'étape 8 (tutoriel) ne démarre que sur accord.**
> - **Place : version 417**, sans publication. Détail : [[Azure Network - Étape 7 (interface et commandes)]], sections 11 et 12.

> [!note] Historique : 14/12/2026 (soir), étapes 7c et 7d faites, en attente de validation avant l'étape 8 (D-56)
> - **7c et 7d faits d'une traite** (accord du propriétaire, D-56) :
>   - serveur `AzureNetwork` : transition d'entrée de 2,5 s non comptée par le chronomètre, réglable par le serveur ; « Passer » accepté **une seule fois, seulement avant le départ**, sans jamais réinitialiser le chronomètre ; toute action avant le départ est refusée ;
>   - `AzureNetworkConfig` : `InfoCarte` (défaut antérieur du menu commun corrigé), `Temps`, `LignesResultats` ; récompenses, étoiles, records et économie inchangés ;
>   - `AzureNetworkClient` : nouveau module `Interface` (barres, fiche, diagnostic, chronomètre, phases Hyper, bilan avec code de carte et distinction « réseau optimal », QUITTER unique avec confirmation d'abandon), prédiction immédiate, aperçu du conduit, cadrage adapté à l'écran ; `Flux` complété ;
>   - client commun `ClientAilePrestigeJeux` **non modifié**. Règles d'inversion inchangées.
> - **Archives** : `AzureNetwork_AvantEtape7c`, `AzureNetworkConfig_AvantEtape7c`, `Flux_AvantEtape7c`, `AzureNetworkClient_AvantEtape7c` (+ `Interface_Etape7cIntermediaire`).
> - **Place : version 415**, sauvegardée **sans publication** (409 à 414 non faites par Claude). Attribut `AzureNetworkTest` absent, `STATUT = "a_programmer"`.
> - **Prochaine étape :** validation des étapes 7c et 7d par le propriétaire, puis l'étape 8 (tutoriel) **seulement sur accord**.
> - Détail, tests, performances et procédure pour jouer : [[Azure Network - Étape 7 (interface et commandes)]], sections 6 à 10.

> [!note] Historique : 14/12/2026 (fin), étapes 7a et 7b faites, en attente de validation des maquettes (D-55)
> - **7a fait :**
>   - client commun `ClientAilePrestigeJeux` modifié (J2-2 A : `azure` ajouté au masquage du HUD ; J2-2 B : exception de test limitée à Azure Network, `RunService:IsStudio()` et `AzureNetworkTest == true`) ; archive `ClientAilePrestigeJeux_AvantEtape7` ;
>   - `AzureNetworkClient` (init) : cycle de vie, caméra scriptée adaptée à l'écran (`CalculerCadrage`), sélection et pointage, zoom limité, recentrage, désélection, commandes PC, manette et tactile (Input Action System) ; archive `AzureNetworkClient_AvantEtape7`.
> - **7b fait :** 8 maquettes HTML sur la vraie capture de la table 404, dans `Assets/UI/Azure Network/maquettes/` (`index.html`, source `build.py`, rendus `rendus/*.png`).
> - **Place : version 408**, sauvegardée **sans publication** (la 407 aussi par Claude ; 405 et 406 non faites par Claude). Attribut `AzureNetworkTest` absent, `STATUT = "a_programmer"`.
> - **Prochaine étape :** validation des maquettes par le propriétaire, puis 7c et 7d **seulement sur accord**. Points à présenter avant 7c :
>   - retouche du serveur, **dans le module AzureNetwork seulement**, pour que le chronomètre Hyper ne compte pas la transition d'entrée ;
>   - touche F (et une touche manette) pour le diagnostic, Tab étant réservée par Roblox ;
>   - remplacement du bouton QUITTER du client commun par celui de l'interface (comme `cacherQuitter` de Sapphire Tactics) ;
>   - « Réessayer » (J2-3) : toute troisième modification du client commun sera présentée avant application.
> - Détail : [[Azure Network - Étape 7 (interface et commandes)]].

> [!note] Historique : 14/12/2026 (suite), jalon 2 validé (D-54), étape 7 en préparation
> - Rendu de la version 404 **validé**, direction artistique conservée.
> - Étape 7 demandée. **Rien n'est programmé** avant la validation de la modification J2-2 du client commun et du plan technique, présentés au propriétaire le 14/12/2026.
> - Attentes du propriétaire :
>   - **interface** premium et discrète : matériel, phares alimentés, chronomètre, boutons Annuler, Recommencer, Activer et Quitter, diagnostic, phases et avaries en Hyper ;
>   - **interactions** : sélection, conduit fantôme avec son coût, simple ou double, connexions possibles, retrait, inversion, retour immédiat ;
>   - **animations** : énergie, phares, cristaux, réussite et surcharge, transitions Hyper, sans éblouissement ;
>   - **mobile et accessibilité** : E6-2 impératif, grille entière visible, caméra adaptée, tactile, PC et manette, pas seulement des couleurs ;
>   - **sécurité et tests** : serveur seule autorité, économie inchangée, bornes, restauration caméra, personnage et HUD, pas de retour des bugs de Sapphire Tactics, E6-3, parties de test en Studio avec profil isolé et sans récompense réelle, jeu désactivé en production.
> - La maquette `Workspace.MaquetteAzureNetwork_Etape6` sera rangée dans `ServerStorage` au début de l'étape 7.

> [!note] Historique : 14/12/2026, finition visuelle faite, nouvelles captures à valider
> - **Direction artistique et structure validées** (D-53). Passe de finition réalisée : or champagne, or pâle et bronze ; cristaux à trois couches ; murs Art déco, constellations et cristaux suspendus ; failles cerclées de platine ; caméra plus proche et plus plongeante. Détail : [[Azure Network - Étape 6 (table holographique)]], section « Finition ».
> - **Place : version 404**, sauvegardée le 14/12/2026 **sans publication** (la 403 n'a pas été faite par Claude). `Monde` archivé avant modification (`Monde_AvantFinitionEtape6`) ; ancienne maquette rangée dans `ServerStorage.AzureNetworkDev.MaquetteAzureNetwork_Etape6_v402`.
> - **Décidé :** E6-2 traité à l'étape 7 (taille adaptée à l'écran, sans chevauchement) ; E6-4 matériaux inutilisés conservés provisoirement ; E6-5 Pavillon Network inchangé, miniature holographique à étudier plus tard.
> - **Prochaine étape :** validation des nouvelles captures (AN-E6F-1 à 7), puis l'étape 7 **seulement sur accord**, en commençant par présenter la modification du client commun (J2-2).
>
> L'encadré suivant (13/12/2026) est conservé comme historique.

> [!note] Historique : mise à jour du 13/12/2026, étape 6 faite, en attente du jalon 2
> - **Étape 6 terminée** (D-52) : `AzureNetworkClient` (avec `Monde`, `Flux`, `Modeles`), outils `ModelesAzureNetwork` et `MaquetteAzureNetwork`, 4 textures et 2 matériaux originaux. Compte rendu : [[Azure Network - Étape 6 (table holographique)]].
> - **Place : version 402**, sauvegardée le 13/12/2026 **sans publication**. Attribut `AzureNetworkTest` absent, `STATUT = "a_programmer"`, 126 scripts existants inchangés.
> - **Maquette visible** dans `Workspace.MaquetteAzureNetwork_Etape6` (en altitude), à ranger dans `ServerStorage` après validation.
> - **Décisions J2 tranchées** (D-52) : J2-1 reporté (K-19 conservé), J2-2 présenter la modification du client commun avant l'étape 7, J2-3 message « Réessayer » validé, J2-4 seuils provisoires (revus à l'étape 10), J2-5 lancé.
> - **Prochaine étape :** validation visuelle (E6-1 à E6-5), puis l'étape 7 **seulement sur accord**.
>
> Le contenu ci-dessous décrit l'état après l'étape 5 ; il est conservé comme historique.

## Historique : point de reprise après l'étape 5 (10/12/2026)

Retour : [[Feuille de route]] · Plan : [[Azure Network - Plan de réalisation]] · Dernier compte rendu : [[Azure Network - Étapes 4 et 5 (intégration au moteur)]] · Précédents : [[Azure Network - Jalon 1 bis (étape 3)]], [[Azure Network - Jalon 1 (étapes 0 à 2)]] · Règles : [[Azure Network]]

> [!important] Consigne
> Arrêt après l'étape 5, pour le rapport. **L'étape 6 ne démarre que sur accord du propriétaire.**
> **Graphify ne sera mis à jour qu'après la finalisation complète d'Azure Network** (D-48).

## 1. État à la reprise

| Élément | État |
|---|---|
| Place Roblox | **Version 396**, sauvegardée le 10/12/2026, **sans publication** |
| Étapes 0 à 5 | ✅ Terminées |
| Décisions | J1-1 à J1-4 (D-47) ; JH-1 à JH-5 (D-49, JH-3 avec une vérification de secours) |
| Étapes 4 et 5 | ⏳ **Décisions J2-1 à J2-5 en attente** |
| Étape 6 (table holographique) | Non commencée |
| Jeu visible par les joueurs | **Non** : `STATUT = "a_programmer"`, donc aucune borne branchée et aucune génération |
| Attribut de test `Workspace.AzureNetworkTest` | **Absent** (vérifié avant la sauvegarde) |
| Moteur commun et autres jeux de l'Aile | Non modifiés (empreintes identiques) |

## 2. Modules en place (exportés dans `Scripts/` ; 126 sur 126 vérifiés)

| Module | Emplacement | Étape |
|---|---|---|
| `AzureNetworkConfig` | `ReplicatedStorage.AilePrestige` | 0, 5 |
| `AzureNetworkLogique` | idem | 1 |
| `AzureNetwork` (module de jeu) | `ServerScriptService.AilePrestigeJeux` | 4 |
| `Solveur`, `Generateur`, `Avaries`, `Partie` | `ServerScriptService.AilePrestigeJeux.AzureNetwork` | 2 à 5 |
| `TestsAzureNetwork`, `CampagneAzureNetwork`, `TestsHyper`, `CampagneHyper` | `ServerStorage.AzureNetworkDev` | Tests (à retirer avant publication, K-18) |

## 3. Pour tester dans Studio
1. En mode édition, mettre l'attribut `AzureNetworkTest = true` sur `Workspace`, **avant** de lancer Play.
2. Utiliser un profil de test et l'économie simulée :
   - `TestAilePrestige` : `profilTest`, `economieSimulee` = `"registre"` ;
   - `TestAzureNetwork` : `graine`, `vieillir`, `intentionsPlan`, `intentionsPiege`, etc.
3. **Retirer l'attribut avant toute sauvegarde.** Vérifier ensuite en Play : 9 bornes, attribut `AZURE_NETWORK_EN_PREPARATION`.

## 4. Décisions en attente

Le détail est dans [[Azure Network - Étapes 4 et 5 (intégration au moteur)]], section 5.

| N° | Sujet | Proposition |
|---|---|---|
| J2-1 | Panneau Rubis qui compte toutes les étoiles de l'Aile (K-19, défaut antérieur) | Le corriger sur accord |
| J2-2 | Ajouter le type `azure` au client commun à l'étape 7 | Une ligne, présentée d'abord |
| J2-3 | Échec de génération (jamais observé) : erreur à l'ouverture | Message « réessayez » à l'étape 7 |
| J2-4 | Seuils de partie non validée (0,15 s par action + 1 s ; 60 anomalies) | Valider, puis les régler à l'étape 10 |
| J2-5 | Lancer l'étape 6 | Sur accord |

## 5. Actions du propriétaire
- [ ] **Commit et push GitHub** :
  - notes ;
  - nouveau dossier `Scripts/ServerScriptService/AilePrestigeJeux/AzureNetwork/` ;
  - `AzureNetworkConfig.luau`, `TestsHyper.luau` ;
  - `INDEX.md`, `README.md`, `export-manifest.json`.
- Graphify : **rien à faire maintenant** (D-48).

## 6. Étape 6 : ordre de travail prévu (sur accord)
1. Relire [[CLAUDE]], cette note et le compte rendu des étapes 4 et 5. Vérifier que Studio est dans l'état de la version 396 (empreintes des 126 scripts).
2. Inscrire les décisions J2 dans [[Décisions validées]].
3. Construire la table holographique, selon le plan (budget : environ 700 pièces, environ 50 faisceaux, lumières étiquetées) et les [[Références visuelles - Azure Network]].
4. Faire la maquette en mode édition et ses captures (PC et téléphone), qui forment le **jalon 2**. La validation visuelle du propriétaire est nécessaire (K-17).

## 7. Rappels techniques
- **Cache de `require` dans Studio :** cloner l'instance, la remplacer, puis `require` le clone (voir [[Tests et passerelles Studio]]).
- **Calculs longs :** dans un `task.spawn` qui cède la main toutes les 0,2 s, avec le résultat lu dans un second appel.
- **Archiver avant de modifier**, y compris un module déjà archivé à une étape précédente. Le 10/12, les versions de l'étape 3 ont dû être archivées après coup.
- **Export :** retour d'environ 99 000 caractères enregistré dans un fichier, puis vérification par empreinte FNV-1a.
