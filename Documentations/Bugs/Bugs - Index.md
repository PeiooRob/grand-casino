---
type: bug
statut: verifie
maj: 2026-12-17
source: NOTES_IdeesFutures, DOC V2, note de reprise Sapphire Tactics, résumé de conversation (01/12/2026), noms des archives
tags: [grand-casino, bug]
---

# Bugs — Index

Retour : [[Accueil]] · Problèmes ouverts : [[Problèmes connus]] · Tests : [[Registre des tests]].

**Format d'une entrée :**
- **B-xx** : numéro ;
- **Domaine** ;
- **Symptôme** ;
- **Cause** ;
- **Correction** ;
- **Test associé**, avec son statut :
  - ✅ revérifié après correction ;
  - ⚠️ corrigé, non revérifié.

## Sapphire Tactics (01/12/2026)

| N° | Symptôme | Cause | Correction | Test |
|---|---|---|---|---|
| B-01 | Ouvertures répétées : **12 mondes 3D et 12 moteurs** laissés en mémoire, caméra bloquée en `Scriptable` | `ouvrir` du client commun ne fermait pas l'écran précédent | `if etat ~= "ferme" then fermerTout(false) end` au début de `ouvrir(d)` ; un seul moteur Tactics vivant | ✅ **Revérifié le 09/12/2026** en Play : 3 ouvertures → 1 seul monde ; fermeture → 0 monde, caméra `Custom`, HUD rétabli, personnage libre |
| B-02 | Figurines couchées sur le côté | `WorldPivot` mal défini ; rotations des cylindres (casque, bâton) erronées | Pivot et rotations corrigés | ✅ Vérifié visuellement à l'époque |
| B-03 | Le `CasinoHud` réapparaît pendant la partie | Un autre script le réaffiche | Masquage forcé toutes les 0,25 s | ❌ Insuffisant : provoquait un clignotement. Remplacé par **B-11** |
| B-04 | Glyphes manquants (carrés vides) | Caractères absents de la police | Remplacés par 🔮 et 🗡 | ⚠️ Non revérifié |
| B-05 | Éblouissement en vue de dessus | Lustre au-dessus du plateau | Lustre déplacé | ⚠️ Non revérifiable par Claude : les captures en Play ne montrent pas la 3D. **Contrôle visuel par le propriétaire** |
| B-06 | La passerelle de test affichait d'anciennes sessions | Les sessions terminées n'étaient pas filtrées | Sessions terminées ignorées | ⚠️ Non revérifié |
| B-07 | Carte d'unité tronquée, textes de difficulté trop longs | Mise en page | Textes raccourcis | ⚠️ Non revérifié |
| B-08 | Équilibre : le joueur gagnait tous les scénarios « Remparts » | Carte trop favorable | Carte et Commandant modifiés | ✅ **Simulation du 09/12/2026** : le joueur ne gagne plus tout (voir [[Sapphire Tactics]]) |
| B-09 | Équilibre : le Mage dominait les dégâts | Statistiques trop hautes | Mage affaibli (65 PV, 30 d'attaque, Nova en croix de 5 cases à 22) | ✅ Simulations de l'époque |
| B-10 | Équilibre du scénario Défense | Trois règles successives essayées | Règle finale des **3 sceaux** | ✅ Simulations de l'époque |
| B-11 | **Le HUD du casino clignote** au-dessus du plateau 3D pendant Sapphire Tactics (trouvé le 09/12/2026 : alternance visible/masqué mesurée toutes les 0,15 s) | `ClientHud` remet `CasinoHud.Enabled = true` toutes les 0,3 s (il ne connaît que l'arcade et les cartes) ; Tactics le recoupait toutes les 0,25 s. Les écrans du Rubis ne sont pas touchés : leur fond opaque recouvre le HUD | Dans `SapphireTacticsClient` seulement : le cadre `CasinoHud.Racine` est masqué (`Visible = false`) au lieu de couper le ScreenGui, puis rétabli à la fermeture. Archive `SapphireTacticsClient_AvantCorrectifHud`. Version 378 | ✅ 09/12/2026 en Play : HUD invisible sur 40 échantillons (tutoriel + partie), rétabli après fermeture |

## Azure Network (14/12/2026)

| N° | Symptôme | Cause | Correction | Test |
|---|---|---|---|---|
| B-12 | Le menu commun de l'Aile **plantait à l'ouverture de la borne** Azure Network (`ClientAilePrestigeJeux:256`, concaténation d'une valeur nil) | `AzureNetworkConfig` ne fournissait pas `InfoCarte`, attendue par le menu commun. Défaut antérieur à l'étape 7c | `C.InfoCarte(D)` ajoutée dans `AzureNetworkConfig` (archive `AzureNetworkConfig_AvantEtape7c`). Client commun non modifié. Version 415 | ✅ 14/12/2026 en Play : menu ouvert pour Normal, Expert et Hyper, sans erreur |
| B-13 | Pendant l'étape 7c : bouton « Poser » illisible, numéro du diagnostic invisible, astuce et message masquant la grille, zones tactiles de 29 à 40 points, chevauchement au 667×375 | Défauts de la nouvelle interface trouvés en test | Corrigés avant la sauvegarde (voir [[Azure Network - Étape 7 (interface et commandes)]], section 6) | ✅ Revérifiés en Play et par `simulerEcran` |

| B-14 | Texte de l'étoile 4 qui déborde dans le menu (K-21) ; ligne RECORD du menu qui calculait une précision absente d'Azure Network dès qu'un record existait | Texte trop long ; `TexteRecord` absent de la Config | Texte raccourci (règle inchangée) et `C.TexteRecord` ajoutée (archive `AzureNetworkConfig_AvantEtape7Correctifs`). Version 417 | ✅ 14/12/2026 en Play : 325 px sur 392 ; menu rouvert après une victoire, ligne correcte |
| B-15 | Aperçu d'un conduit d'une seule case invisible (K-23) | Brin de 2 studs masqué par la tour | `Flux.Fantome` : trait au sol et arc (archive `Flux_AvantEtape7Correctifs`) | ✅ capture 16 |
| B-16 | Titre « AZURE NETWORK » sous les boutons Roblox ; libellés des compteurs coupés sur téléphone | Écran commun sans marge pour la barre du haut ; pastilles étroites | `Interface` : colonne de gauche sous la barre, libellés courts en mode colonnes (archive `Interface_AvantEtape7Correctifs`) | ✅ position mesurée ; `TextFits` vrai sur Galaxy A06 |
| B-17 | Losange du bilan Azure Network toujours à « - » (K-22) | `res.note` absente du résultat d'Azure | `C.Note` (barème validé D-59) et `note` dans `AzureNetwork.Resultat` (archives `*_AvantEtapeProgressionD58`) | ✅ captures 11 et 14 (`Progression D-58`) |
| B-18 | Chiffres de rangées 1 et 3 cachés sur iPad (K-26) ; ligne de record du menu qui débordait sur téléphone | Pastilles voisines dessinées devant ; ligne « meilleur temps … » trop longue | `Monde` : rangées écartées du bord (archive `Monde_AvantEtapeCorrectifK26`) ; `TexteRecord` raccourcie | ✅ captures 10 et 12 |
| B-19 | Plateau Azure Network non construit pendant un essai (erreur `ZIndexOffset is not a valid member of BillboardGui`) | Erreur introduite par la première version de la correction K-26 (propriété inexistante) | Ligne retirée dans la même session, avant la sauvegarde ; jamais sauvegardée | ✅ plateau construit et affiché sur iPad (capture 10) ; console de cette session non relue |
| ~~B-20~~ **B-20 bis** | Vitrine publique des compagnons écrivable depuis un profil de test (K-27). *Numéro en double avec B-20 (heure néon, Économie V2, 01/12/2026, le premier attribué) ; désigné « B-20 bis » depuis le 16/12/2026, sans autre changement* | `sauverVitrine` sans garde | Garde sur les marques de test (archive `Compagnons_AvantEtapeProgressionD58`) | ⚠️ vérifié par lecture du code → ✅ 14/12/2026 en Play, magasin en mémoire : témoin positif 1 écriture, chaque garde seule 0 |
| B-27 | Textes des cartes NORMAL, EXPERT, HYPER et ligne Hyper qui dépassaient la carte sur téléphone (K-28) | Textes trop longs une fois agrandis à 27 px (456 à 538 px pour 440) | Textes raccourcis dans `AzureNetworkConfig`, « 3 phases » retiré de la ligne Hyper car déjà dans le texte (archive `AzureNetworkConfig_AvantEtapeVerifD58`). Version 423 | ✅ capture 18 (Galaxy A06) |
| B-28 | Lettre du losange toujours dorée, sans distinction de rang (K-29) | Rendu unique dans `afficherResultats` | Styles par lettre dans le client commun, activés par `CONFIG.NOTES_COULEURS` (Azure Network seulement) ; archives `*_AvantEtapeCouleursNoteK29`. Version 425 | ✅ captures `Losange K-29 (captures)` 01 à 10, vidéo 12 |
| B-29 | Sélection décalée dans Azure Network (K-30) | Repères mélangés (`InputObject.Position` passé à `ViewportPointToRay`, écart de 58 px) et clic projeté sur le sol | ✅ Corrigé (étape 7 bis, version 431) : rayon dans le repère des entrées, sélection par la silhouette de toute la tour (socle à badge) avec tolérance, survol | ✅ 30/30 vrais clics de souris (Normal) ; 3 zooms par passerelle (Normal 71/72, Hyper 151/153, écarts = socles masqués) ; vrai téléphone non testé |
| B-35 | Panneau « État du réseau » qui couvrait des tours (tablette 1024 × 768 simulée, cas chargé ; vue rapprochée en Normal) | Nombre de lignes fixe (6) | Lignes réduites puis panneau replié s'il couvre une tour (mesure réelle à l'écran, toutes les 0,3 s) ; retour complet après recentrage. Trouvé et corrigé pendant l'étape 7 bis, avant sauvegarde | ✅ Hyper, vue rapprochée sur 5 tours : 0 tour sous le panneau |
| B-36 | Légende PC jamais consultable quand une fiche est affichée (survol presque permanent) | Repli automatique dès qu'une fiche la chevauchait | La légende passe en bas à droite et y reste ; repliée seulement si elle couvrirait une tour, rouvrable, ouverture volontaire respectée. Trouvé et corrigé pendant l'étape 7 bis | ✅ Hyper et Normal tactile (captures 03 et 09) |
| B-37 | Légende repliée (à droite) dessinée par-dessus le panneau Diagnostic | Pas de masquage sous le diagnostic | Masquée tant que le diagnostic est ouvert, réaffichée ensuite. Trouvé et corrigé pendant l'étape 7 bis | ✅ capture 04 (avant) ; correctif contrôlé en Normal (légende à gauche) ; cas « à droite + diagnostic » non recapturé |
| B-38 | Bilan d'énergie dont la somme ne retombait pas sur la production (« livrée 3 / 3 · produite 4 ») | Énergie restée aux générateurs non affichée ; surrégime non nommé | Ajout de « non envoyée k » et « surrégime k ». Trouvé et corrigé pendant l'étape 7 bis | ✅ 3 cas vérifiés + 600 réseaux aléatoires cohérents |
| B-39 | Vraies touches D, Ctrl+Z, Q, Espace / A et flèches sans effet dans Azure Network (K-31), en partie réelle comme dans le tutoriel | Le blocage du personnage du client commun (`ContextActionService` « APBloque », priorité 2999) absorbe ces touches avant le contexte d'Azure. Défaut antérieur à l'étape 8 | Repli dans `AzureNetworkClient` (touches marquées traitées → même commande, attente de 50 ms contre les doublons, rien pendant une saisie). Client commun inchangé. Version 436 | ✅ 14/12/2026 en Play, vraies touches : D (tutoriel étapes 3 et 4, partie Normal), Ctrl+Z (tutoriel étape 5, partie Normal), Q (pause du tutoriel, abandon en partie) |
| B-54 | Tutoriel fermé au bout de 150 s avec « Tu t'es éloigné de la borne » (K-33) | `MENU_INACTIF` du serveur : un menu sans partie se ferme après 150 s | Le tutoriel rafraîchit l'horloge par la commande existante `profil` toutes les 45 s. Serveur inchangé. Version 436. ~~Signal de 45 s~~ remplacé le 15/12/2026 par le mode « tutoriel » du serveur (D-66, version 444) | ✅ tutoriel toujours ouvert après 173 s |
| B-55 | Main fantôme du tutoriel environ 58 px trop bas | `WorldToViewportPoint` comparé à `AbsolutePosition` (repère sous la barre Roblox) | `WorldToScreenPoint`. Trouvé et corrigé pendant l'étape 8 | ✅ captures `Tests/Azure Network/Etape 8/T8_02` à `T8_07` |
| B-56 | Conduit d'une case de l'étape 3 du tutoriel impossible à cliquer | Silhouettes des tours prioritaires (voir K-32) | Cartes des étapes 2 et 3 : phare en A2, conduit de 2 cases (textes et coûts adaptés). Trouvé et corrigé pendant l'étape 8 | ✅ vrai clic sur le conduit puis vraie touche D |
| B-57 | Panneau Diagnostic qui couvrait la colonne E (étapes 4 à 6 du tutoriel) | Champ de vision plafonné à 64° ; clé du cadrage sans la marge droite | Plafond propre aux étapes avec diagnostic (`fovMax`), marge droite dans la clé ; fiche du tutoriel déplacée en bas à gauche. Trouvé et corrigé pendant l'étape 8 | ✅ `chevauchements` : 0 tour sous un panneau ; capture `T8_26` (`Tests/Azure Network/Etape 8/`) |
| B-58 | Petits défauts du tutoriel : fiche de survol périmée après une réussite, conseil « Cliquez sur une tour cerclée » à l'étape 1, remarque en double à l'étape 5, barre de commandes visible sous le bandeau final, en-tête « ÉTAPE » recouvert sur téléphone, bandeau Expert qui masquait les badges de la première rangée, « d'Énergie » mal mis en minuscule | Défauts de la première version | Corrigés pendant l'étape 8, avant sauvegarde | ✅ captures `T8_03`, `T8_24`, `T8_38`, `T8_39` (`Tests/Azure Network/Etape 8/`) |
| B-59 | Conduit d'une seule case impossible à sélectionner en partie réelle (K-32) | Silhouettes des tours (disques vus de face, `Aides.NoeudSous`) qui débordent sur l'espace entre deux tours voisines ; le conduit n'était cherché qu'au sol, après les tours | `AzureNetworkClient` : `AN:conduitVise` compare le rayon du pointeur au tracé visible du conduit (mêmes mesures que `Flux.Conduit`) ; conduit retenu seulement s'il est visible (volume des tours devant lui, pastilles) ; il l'emporte sur le trait dessiné, et dans sa marge (7 px, 12 au toucher) si le pointeur n'est pas dans la silhouette d'une tour ; jamais pendant un glissement. Version 441, archive `AzureNetworkClient_AvantEtape8Finalisation` | ✅ 15/12/2026 en Play : avant, 22/22 points des conduits verticaux d'une case → une tour ; après, vrais clics de souris : conduit horizontal D4–E4 et vertical D4–D5 sélectionnés, tours D4, E4, D5 et pastille de D5 toujours sélectionnées ; balayage par passerelle à 3 zooms, souris et toucher, gabarits téléphone 844 × 390 et tablette 1180 × 820 ; 0 tour prise par un conduit. Vrai téléphone non testé |
| B-60 | Hyper : le bandeau « Nouveau : … · H : toutes les règles » recouvrait la carte « Prochaine avarie » pendant 8 s | Les deux se posaient au même endroit (sous le titre, à gauche) ; la carte d'avarie n'existe qu'en Hyper | `AzureNetworkClient.Regles` : le bandeau se pose sous la carte d'avarie (hauteur réelle) et la suit. Version 441, archive `Regles_AvantEtape8Finalisation` | ✅ 15/12/2026 : avarie 72→120, bandeau 127→164, fiche dès 251 (`chevauchements`) ; captures `T8_45` (avant) et `T8_46` (après). Mode téléphone (« colonnes ») non modifié |
| B-61 | Hyper sur téléphone (mode « colonnes ») : le bandeau des nouvelles mécaniques recouvrait le compteur « matériel » et les badges de la première rangée ; texte affiché « nŒuds » | Le mode « colonnes » n'avait pas été repris par B-60 ; mise en minuscule qui ne traitait pas « Œ » | `AzureNetworkClient.Regles` : en mode « colonnes », le bandeau se pose dans la colonne de gauche, sous les compteurs et la carte d'avarie, texte replié à la largeur de la colonne, repositionné par `R.Maj` ; « Œ » → « œ ». Version 444 (D-66), archive `Regles_AvantEtape8FinalisationD66` | ✅ 15/12/2026, gabarit téléphone : captures `T8_53` (avant) et `T8_54` (après, « nœuds ») ; absence de chevauchement jugée sur la capture (bandeau déjà effacé lors de la mesure). Vrai téléphone non testé |
| B-63 | Crimson Code : Entrée perdue juste après « Passer » le tutoriel (K-37) | `CrimsonCodeClient` attendait `1.4 + 0.45 × nb` s (≈ 2,8 s) avant de rendre la main au menu ; pendant ce temps, les touches allaient encore au tutoriel (Entrée pouvait toucher une plaque) | Attentes du tutoriel interrompues dès « Passer » ; plaque ignorée après « Passer » (`CC:toucher`). Version 447 (D-67), archive `CrimsonCodeClient_AvantEtapeCorrectifsD67` | ✅ 15/12/2026 : sans « Passer », attente normale 2,62 s (inchangée) ; « Passer » pendant cette attente → menu en 0,06 s ; plaque touchée juste après « Passer » ignorée ; vraies touches Retour arrière puis Entrée 300 ms plus tard → menu à 0,16 s, une seule vraie partie ; en vraie partie, Espace touche toujours une plaque |
| B-64 | Épreuve Rubis : Retour arrière sans effet pendant la cinématique d'introduction et les transitions (K-38) | L'action `APQuitterPartie` du client commun n'est liée que pendant la phase Ruby Pulse ; les autres phases ont leurs propres touches ; rien pendant les cinématiques | `EpreuveRubisClient` : action `APEpreuveCine` (priorité 3002) pendant l'introduction et les transitions ; Retour arrière, Select ou B ouvrent « ABANDONNER L'ÉPREUVE ? » ; Entrée, ou le bouton ABANDONNER, envoie l'abandon habituel au serveur ; Retour arrière, Select ou B referment ; la question se ferme si la phase commence. Pendant les tests, un risque de **double action à la manette** (A sur le bouton sélectionné + raccourci A) a été trouvé et supprimé avant la sauvegarde : A ne sert qu'au bouton sélectionné (CONTINUER par défaut). Version 447 (D-67), archive `EpreuveRubisClient_AvantEtapeCorrectifsD67` | ✅ 15/12/2026, vraies touches : introduction (ouvrir, annuler, Entrée seule sans effet, rouvrir, abandonner) ; transition après une vraie phase 1 (abandon → « PARTIE ABANDONNÉE », phase atteinte 1/3) ; clic souris sur ABANDONNER ; B simulé (ouvrir, fermer, rouvrir) ; aucune récompense, aucun record, session close, borne libérée, caméra Custom ; captures `T8_58` à `T8_60`. Vraie manette non testée |
| B-62 | Tutoriel, étape 6 : H avec les règles ouvertes depuis la pause donnait l'indice au lieu de fermer les règles | Le mode « étape » traitait « Aide » sans regarder si les règles étaient ouvertes | `AzureNetworkClient.Tutoriel` : en mode étape, « Aide » ferme d'abord les règles ouvertes. Trouvé et corrigé pendant les tests de D-66, version 444 | ✅ 15/12/2026, vraies touches : H → règles (pause fermée) ; H → règles fermées ; H → indice 1 |

## Casino principal : hall (section 03, 15/12/2026, D-69)

| N° | Symptôme | Cause | Correction | Test |
|---|---|---|---|---|
| B-65 | Volées d'escalier **3_N et 3_S** (niveau 3 → 4) impossibles à monter | Une `PaliersEscaliers.BarriereInvisible` coupait le départ des volées | Barrière recalée (position et taille), règles d'accès inchangées ; original copié dans `ServerStorage.HallS03_Originaux`, valeurs d'origine dans `S03_Orig`. Version 458 | ✅ 15/12/2026 en Play (profil isolé) : 8 volées × 2 sens réussies, 1,8 à 2,2 s chacune |
| B-66 | Interstices dans les garde-corps aux départs des volées 1_N, 2_E et 3_N | Raccords d'origine entre garde-corps d'escalier et de balcon | 3 compléments invisibles avec collision (`HallS03.Circulation.ComplementGC_*`). Version 458 | ✅ sauts latéraux à mi-volée sur les 8 volées : retenus à 4,4–5,0 studs, aucune chute |
| B-67 | Balustres ajoutés par la section 03 placés devant les portes d'ascenseur des étages | Pose automatique sur toute la longueur des balcons | 47 balustres et lisses basses ajoutés par Claude retirés (pièces propres à la section 03). Version 460 | ✅ capture après retrait ; trajets d'ascenseur réussis. ⚠️ La capture `13_palier_niveau2` est antérieure au retrait |

## Casino principal : hall (section 03 bis, 15/12/2026, D-70)

| N° | Symptôme | Cause | Correction | Test |
|---|---|---|---|---|
| B-68 | Les 10 motifs d'éventail des vantaux de l'**ascenseur ouest** (ajoutés en section 03) regardaient l'intérieur de la cabine | `SurfaceGui.Face = Left` recopiée de l'ascenseur est, alors que le palier ouest est du côté opposé | `Face = Right` (vers le palier) par `HallS03bis_Bascule.modifier`, valeur d'origine gardée. Version 464 | ~~⚠️ Vérifié par la géométrie (normale de la face tournée vers x < −45) ; **contrôle visuel à faire** (rendu indisponible)~~ ✅ **vérifié à l'image en Play** (version 474) : les éventails regardent le palier au rez-de-chaussée et au niveau 2 (`Tests/Hall/Section 03 bis/final_v474/B-68/`) |
| B-69 | L'avatar **montait sur les jardinières** des nouveaux palmiers et les traversait | Jardinière de 1,2 stud au-dessus du sol : franchie par la montée automatique de l'avatar | Cylindre de collision invisible `CollisionPalmier` (3,2 × 6 studs) dans chacun des 15 palmiers et dans les 2 gabarits ; aucun contact gênant (`GetPartsInPart`). Version 466 | ✅ défaut trouvé à pied en Play (profil isolé). ~~⚠️ Nouvelle marche **après** correction à faire~~ ✅ marche après correction (version 471) : avatar arrêté à z −77,4 devant la jardinière (51,8 ; −79,6), Y constant (4,03 à 4,05) |
| B-70 | Contre le **socle de la cage d'ascenseur habillée** (D-71), l'avatar s'élevait de 0,3 à 0,45 stud | Socle solide de 1,4 stud de haut (union `CageSocle`, fidélité précise) : prise par la montée automatique | Socle sans collision ; 3 parois invisibles solides `ParoisSocle` (arrière, nord, sud ; 0,2 × 4) sur ses faces extérieures, aux deux cages. Version 471 | ✅ marche en Play (profil isolé) contre les faces nord, arrière et sud des cages Est et Ouest : arrêt net, écart de Y ≤ 0,02 |
| B-71 | Totem « Orientation » : le titre « AILE PRESTIGE » touchait le cadre à droite | Texte de 200 pixels dans une étiquette de 200 (taille 27) | Les trois titres du totem passent de 27 à 25 (attribut `S03b_TextSizeAvant`) : 194 pixels pour 200. Version 471. ~~Suffisant~~ En Play, « AILE PRESTIGE » touchait encore le cadre à 25 : titres ramenés à **23** (112, 178 et 131 pixels pour 200), version 474 | ✅ `TextBounds` relu ; gros plan après correction (Edit) |
| B-72 | Sur les volées **1_N, 1_S, 3_N et 3_S** (orientées selon x), les 8 `LisseBassePente` de la section 03 n'étaient que des **cubes de 0,22 × 0,22 × 0,45** à mi-volée | Mauvaise dimension à la pose de la section 03 (longueur portée sur le mauvais axe) ; trouvé en cherchant K-48 | `Size = (L ; 0,22 ; 0,22)` le long de la volée par `HallS03bis_Bascule.modifier` : L = 39,52 à l'intérieur (jusqu'au pilastre d'arrivée), 22 à l'extérieur. Décor sans collision. Version 474 | ✅ géométrie relue (extrémités au pilastre) ; vues finales en Play |
| B-73 | Au pied des escaliers, un **petit bloc sombre** dépassait devant les 8 pilastres `Depart_Int` | Coin bas de `GardeCorpsPente.VerrePente` (vitre, transparence 0,8) 0,13 à 0,14 stud devant le fût | Les 8 vitres raccourcies de 0,19 à leur pied par `HallS03bis_Bascule.modifier`. `PoteauOr` et barrières invisibles (`BarrierePente`, `BarriereInvisibleVolee`) inchangés. Version 474 | ✅ gros plans en Edit (`final_v474/gros_plans/02-…`, `02b-…`). ⚠️ Nouvelle marche à pied non refaite (barrières solides inchangées) |
| B-74 | Mobilier du hall (D-74) : l'invite « S'asseoir » apparaissait **depuis l'arrière du dossier** d'un canapé | `RequiresLineOfSight` part de la caméra, pas de l'avatar : vue dégagée au-dessus du dossier | Script client `SiegesHallClient` : l'invite n'est active que si l'avatar est **devant** l'assise (produit scalaire avec `LookVector` > 0), place libre et joueur non assis. Trouvé et corrigé avant la sauvegarde 480 | ✅ Play, profil isolé : aucune invite derrière les canapés ; une fois assis, aucune invite voisine active |
| B-75 | Hall (K-49) : sur l'axe d'entrée C1, un avatar qui longeait les bords en x ±13 **butait** contre le cadre du panneau d'orientation | Panneaux `HallS03.Signaletique.Orientation` (x 13) et `TablesOuvertes` (x −13), posés en section 03, empiétaient sur les bords de l'axe C1 | Les deux modèles écartés de **4 studs vers l'extérieur** (x ±17, z −36), rotation de 9° et textes inchangés ; attributs `K49_PivotOrigine` (position d'origine) et `K49_Motif`. Emprise x 14,65 à 19,35 (miroir à l'ouest), zone libre vérifiée avant le décalage. Retour : `m:PivotTo(m:GetAttribute("K49_PivotOrigine"))`. Version 483 | ✅ Play, profil isolé, `Humanoid:MoveTo` de z −80 à −14 dans les deux sens : x ±13 arrivée à 0,8–1,2 stud, écart latéral ≤ 0,03 ; x ±14 frôle sans arrêt ; x ±21 libre. Captures avant/après depuis l'entrée (`Tests/Hall/D-74 statues et mobilier/K-49/`) |

## Casino principal : ascenseurs collectifs J2 (16/12/2026, D-77)

| N° | Symptôme | Cause | Correction | Test |
|---|---|---|---|---|
| B-76 | Simulation d'affluence (40 montées + 16 descentes) : 7,2 descendants par tirage placés sur le palier du RDC | `Ordonnanceur:_disponible` refusait toute cabine dont le départ était annoncé (`departA`), même portes ouvertes et avec des places | Une cabine ouverte accepte les arrivants pendant l'annonce ; son départ attend `ouvertMin` (0,8 + 4 s) pour les laisser sortir | 🧪 T7b : arrivée en cabine pendant l'annonce, départ retardé de 5,6 s ; affluence refaite (§ Registre) |
| B-77 | Après le chien de garde (secours), les places « attendues » d'une cabine d'arrivée n'étaient jamais rendues | Le compteur `arrivants` n'était décrémenté que par `confirmer` | `tj.attendus[cle]` suivi par trajet ; `_finTrajet` rend les places non confirmées ; `confirmer` ignore un trajet déjà clos | 🧪 T12 : transit et places rendus |
| B-78 | Occupant fantôme possible quand la fiche du joueur disparaît pendant l'observation | `observer` passait par `_quitterCabine` qui suppose la fiche présente | Retrait direct de `c.occupants[id]` avant `_quitterCabine` | 🧪 T11, T16 |
| B-79 | Mort pendant le transit : le trajet restait ouvert jusqu'à la réapparition (environ 5 s) et le fondu d'arrivée était encore envoyé | Seul `CharacterRemoving` libérait le joueur | `Humanoid.Died` suivi pour chaque personnage (`oublier`) | ✅ Play : trajet clos et transit rendu 0,3 s après la mort |
| B-80 | Après une mort ou une déconnexion en transit, l'attribut `Libre` du modèle de transit restait à faux | L'attribut n'était remis qu'à l'arrivée ou au palier | Synchronisation sur l'Ordonnanceur à chaque passage du filet (2 Hz) | ✅ Play : tous les transits `Libre` 0,8 s après la mort |
| B-81 | K-50 : cabine de transit très sombre | `ClientLumiereCasino` appliquait l'éclairage extérieur de nuit sous le casino ; lumière de la cabine trop faible | Zone des transits ajoutée aux volumes « intérieur » (archive `ClientLumiereCasino_AvantJ2`) ; lumière du transit 1,1 → 2,4, portée 11 → 14 (attribut `J2_LumiereAvant`) | ✅ Play : Ambient 178 constant pendant le trajet ; captures `J2-ascenseurs/J2` et `J3` |
| B-82 | K-44 : garde-corps devant les portes des niveaux 1 à 4 | Aucune cabine aux étages avant l'option C | Ouverture de z −28,3 à −21,7 : 24 pièces d'origine rangées (`AscenseursCabines_K44Originaux`), 32 segments et 16 poteaux d'extrémité ; rideaux solides portes fermées ; filet du puits | ✅ Play : aucun vide dans le plan des portes (8 paliers), sauts, filet en 0,5 s ; bascule dans les deux sens |

## Casino principal : ascenseurs collectifs J3 (16/12/2026, D-78)

| N° | Symptôme | Cause | Correction | Test |
|---|---|---|---|---|
| B-83 | Un passager debout devant le tableau, un bras dans le passage, rouvrait les portes sans fin | Le seuil comptait tout avatar dont une pièce touchait le passage | Passager dont la racine est à moins de 3,1 studs du plan des portes ignoré (`PASSAGER_X`) ; joueur dans le seuil : 2 réouvertures puis replacement doux et 10 s sans réouverture (K-55) | ✅ Play : départ en 6,9 s après 2 réouvertures |
| B-84 | Après une réapparition, le tableau mural et les indicateurs ne s'affichaient plus | Les SurfaceGui étaient rangées dans un dossier de `PlayerGui`, détruit à chaque réapparition (un dossier n'a pas `ResetOnSpawn`) | SurfaceGui posées directement dans `PlayerGui`, avec `ResetOnSpawn = false` | ✅ Play : 37 surfaces après réapparition (27 + 10 indicateurs jumeaux) |
| B-85 | Message de la cabine resté à l'écran après une mort en cabine | Aucun effacement à la mort | `effacerMessage()` à la mort et à la réapparition | ✅ Play : panneau et message fermés |
| B-86 | Indicateurs de palier masqués | Posés contre le linteau, cachés par son décor | Une paire d'indicateurs de part et d'autre de l'éventail du linteau | ✅ Captures J3-02, J3-03 |
| B-87 | Panneaux décoratifs (`CadreVantail`) immobiles pendant l'ouverture des portes | Unions de la section 03 bis non suivies par l'animation | Cadres déplacés avec leur vantail (écart relevé : au centième) | ✅ Play, 10 cabines |
| B-88 | Flèche d'arrivée et carillon restés sur un palier après un trajet interrompu | L'annonce d'arrivée n'était jamais retirée | `executer.annulerArrivee` (serveur) et retrait par l'`Ordonnanceur` à l'interruption | ✅ Play : mort en vol, palier 4 sans flèche (J3-12) |
| B-89 | En-tête du tableau ambigu (étage actuel et destination confondus) | Un seul chiffre | En-tête « actuel ▲/▼ destination » | ✅ Captures J3-06, J3-07 |
| B-90 | Vantaux dorés visibles au-delà de la façade, portes ouvertes | Visibles à travers les côtés vitrés du puits (depuis J1) | Estompage local en fin de course (`LocalTransparencyModifier`) | ✅ Comparatif J3-C3 |
| B-91 | Vantaux sans animation côté client (saut de 0 à 2,8) | Le serveur écrit `PortesT` avant `PortesOuvertes` : le client lisait une valeur périmée | Écoute des deux attributs ; horodatage périmé remplacé | ✅ Play : 20 images intermédiaires par mouvement |
| B-92 | Seulement 4 cabines sur 10 animées ni carillonnées | Cabines `Persistent` arrivées après le démarrage du script, sans écouteurs | `Jumelles.ChildAdded` et `ChildRemoved` | ✅ Play : 10 cabines sur 10 |
| B-93 | Tableau « En route » vers une destination refusée pendant le trajet (K-52) | `etatEtage` suivait la destination demandée | Destination réelle (ou retour au départ) seule en route ; l'étage refusé passe en verrou | ✅ Captures J3-09, J3-10 |

## Casino principal : ascenseurs J4 (16/12/2026, D-79)

> Ces quatre bugs avaient d'abord reçu les numéros B-70 à B-73, déjà utilisés par le Mac pour la section 03 bis ; ils ont été renumérotés B-94 à B-97 lors de la résolution du conflit Git du 16/12/2026.
| N° | Problème | Cause | Correction | Test |
|---|---|---|---|---|
| B-94 | Joueur tactile : boutons d'étage muraux difficiles à toucher ; double appui possible (K-58) | Boutons de 0,25 stud et tolérance de visée de 0,19 stud ; l'invite « Choisir l'étage » restait active sous le panneau ouvert | Tolérance au toucher 0,3 stud (le plus proche gagne) ; invite effacée pendant le panneau ; pastille de rappel de destination qui rouvre le panneau. `ClientAscenseursCabines`, version 515 | ✅ simulateur d'appareils, vraies entrées tactiles simulées (appel, ouverture, choix, rappel). ⚠️ Vrai téléphone non essayé ; toucher précis impossible par MCP (voir K-58) |
| B-95 | PC : le panneau d'étages se commandait mal à la souris | La vue est verrouillée à la première personne (`ClientPremierePersonne`) : la souris restait bloquée au centre | Bouton Fermer en `Modal` : la souris est libérée tant que le panneau est ouvert | ✅ Play solo : clic sur l'étage 2 accepté |
| B-96 | Étage choisi peu lisible (J3-14, J3-17) ; fond du disque resté brun après une annulation | Contraste insuffisant entre le chiffre et le fond de l'état « choisi » ; fond du disque non remis dans les autres états | Fond champagne clair, chiffre sombre (contraste supérieur à 12:1) ; fond remis à chaque état | ✅ capture de l'interface en Play |
| B-97 | Message « retour à Hall » (signalé par le propriétaire) et autres messages d'accès | Nom d'étage inséré sans article ni préposition adaptée | Fonction `lieu()` (« au hall », « à l'Arcade », « au Diamond Club ») côté serveur et client | ✅ messages lus en Play (refus, retour en vol, arrivée) |

## Casino principal : dernière intervention sur le hall (16/12/2026, D-80)

| N° | Symptôme | Cause | Correction | Test |
|---|---|---|---|---|
| B-98 | Bascule des ascenseurs : en mode d'origine, l'attribut `AscenseursSysteme` restait « cabines » (K-60) | `AscenseursCabines_Bascule.systeme()` activait et désactivait les scripts sans régler l'attribut ; seul le serveur des cabines l'écrivait, au démarrage | `systeme()` règle l'attribut (« cabines » ou « teleport ») ; archive `AscenseursCabines_Bascule_AvantK60`. Attribut purement informatif (aucun lecteur). Version 517 | ✅ Edit et Play : « teleport » après `retirer()`, « cabines » après `appliquer()` |
| B-99 | Refus d'accès à un étage : deux bandeaux en même temps, 🔒 des zones (en haut) et message d'ascenseur (dessous) (K-59) | Le serveur des cabines appelait `Zones.Refus` **en plus** de son propre message, au choix, au départ et à l'arrivée | Les 3 appels `Zones.Refus` retirés de `AscenseursCabines` ; le message de l'ascenseur reprend le niveau requis (« (niveau 10 requis) »), lu dans `Zones.ParId`. `Zones`, `ClientZones` et règles d'accès inchangés ; archive `AscenseursCabines_AvantK59`. Version 517 | ✅ Play, 3 cas : 0 bandeau 🔒, 1 message, texte entier (16 à 19 px) ; capture. Bandeau 🔒 des barrières de zone : code inchangé, non réessayé |

## Table de bluff : simulations hors du jeu (17/12/2026, D-100)

> [!caution] Ces deux corrections ne touchent **aucun script du jeu**. Elles portent sur le simulateur Python, dans la copie de travail `Tests/Table de bluff/B1 ter/`. Les fichiers historiques de B1 bis ne sont pas modifiés. **Validation du propriétaire attendue** ; les entrées K-64 et K-65 restent dans [[Problèmes connus]] jusque-là.

| N° | Symptôme | Cause | Correction | Test |
|---|---|---|---|---|
| B-100 | Simulations économiques : des complices qui se partagent la première place n'étaient jamais freinés par la protection contre les ententes (K-64) | Dans `bis_7_economie.py`, un partage ne recevait que la réduction de rythme : ni O4r, ni compteur de victoires | Modèle réécrit (`eco_ter.py`) : un partage compte comme une victoire de chaque premier contre chaque perdant, et reçoit la même réduction. Le modèle reproduit d'abord les chiffres de B1 bis, défaut compris. Économie V2 recopiée sans changement | ✅ `tests_k64.py` : 38 contrôles sur 38 ; partage à deux 7 650 → 1 530 Crédits bruts par heure (3 joueurs), 10 800 → 2 430 (4 joueurs). ⚠️ La manœuvre « juste sous le seuil » n'est pas arrêtée |
| B-101 | Simulations : pendant la mort subite, un joueur qui n'est pas finaliste pouvait décider à la place d'un finaliste absent (K-65) | Dans `bluff.py`, le remplaçant était cherché parmi tous les joueurs non exclus ; le test portait sur la taille de la table, pas sur le nombre de finalistes | Moteur corrigé (`bluff.py` de la copie de travail) : annonce, décision et remplacement limités aux finalistes du tour ; « croire » s'il n'en reste qu'un autre ; dernier finaliste présent vainqueur seulement s'il est strictement en tête (lecture à confirmer) | ✅ `tests_k65.py` : 45 contrôles sur 45 (défaut reproduit sur l'ancien moteur, sept cas demandés, 2 000 parties aléatoires sans violation, non-régression) ; 359 études de B1 bis rejouées, 342 identiques |

## Économie V2 (01/12/2026)

| N° | Symptôme | Cause | Correction | Test |
|---|---|---|---|---|
| B-20 | L'heure néon était souvent sans effet | Bonus appliqué avant le maximum de catégorie | Appliqué après le maximum, avant le rendement | ✅ Ligne néon visible dans l'interface |
| B-21 | Coffres : double versement possible, ou coffre marqué ouvert sans versement | Pas de verrou ; marque posée avant le paiement | `Recompenses.OuvrirCoffre` avec verrou ; marque après un versement réussi | ✅ 5 ouvertures simultanées = 1 versement |
| B-22 | Un abandon d'arcade donnait une récompense partielle | Ancienne règle | Abandon = 0 | ⚠️ La passerelle de test ne trouve plus de borne : non testé en vraie partie |
| B-23 | Cartes à plusieurs : gains sans vraiment jouer | Pas de minimum de coups | 3 coups joués soi-même minimum (`p.coups`) et 30 s | ⚠️ Non testé à plusieurs |
| B-24 | La fortune cumulée augmentait avec les remboursements et les tests | Aucun filtrage | Types Test, Remboursement, Restauration et Admin exclus | ✅ |
| B-25 | `EtatRendement` créait `d.Rendement` sur le vrai profil à la simple lecture | Écriture lors d'une lecture | Lecture seule | ✅ |
| B-26 | Erreur de documentation : une défaite aux cartes solo « rapportait 250 » | Erreur d'analyse de Claude dans l'audit | Corrigée dans la doc V2 : seules les victoires paient | ✅ |

## Salon Rubis (30/11 et 01/12/2026)

| N° | Symptôme | Cause | Correction | Test |
|---|---|---|---|---|
| B-30 | Commandes envoyées trop vite au serveur | Pas de limite de débit | Limite sur `RF_Commande` : 15 par 2 s | ✅ Audit du 01/12 |
| B-31 | Changement d'appareil (PC, mobile) pendant l'épreuve | Moteur d'épreuve non prévenu | `ER:majAppareil` | ✅ Audit du 01/12 |
| B-32 | Passerelle de test : `prismEtat` en erreur sans énigme | Cas non géré | Garde ajoutée | ✅ |
| B-33 | Ruby Pulse : précision faussée par les appuis dans le vide ; martelage possible | Règles trop permissives | Appuis hors tolérance comptés ; martelage = partie invalide | ✅ Revue `_AvantRevue` |
| B-34 | Boutique : la liste remontait en haut après Équiper ou Retirer | Reconstruction de la liste | Position de défilement conservée (`_AvantDefilementBoutique`) | ⚠️ Non revérifié |

## Interface générale (avant le 22/11/2026, dates inconnues)

| N° | Symptôme | Correction | Test |
|---|---|---|---|
| B-40 | Les boutons du HUD (REBIRTH, INDEX, QUESTS…) ne marchaient plus après une réapparition | `ClientSignauxHud` : signaux rangés dans un ScreenGui jamais réinitialisé | ⚠️ |
| B-41 | Joueurs coincés dans les ascenseurs mobiles | Ascenseurs par téléportation (`AscenseursTeleport`) ; anciens ascenseurs rangés | ⚠️ |
| B-42 | Lumières ignorées par le moteur (plus de 64) | `InitLumieres` et `GestionLumieres`, étiquettes `LumiereCasino` et `LumiereNuit` | ⚠️ |
| B-43 | Ancien défaut de construction : des blocs transformés en cylindres | Table d'options partagée entre plusieurs pièces : toujours la copier | ⚠️ |
| B-44 | Animation figée | Angle non borné : utiliser `(t * vitesse) % (2π)` | ⚠️ |

## Outils (MCP et Luau)

| N° | Problème | Solution |
|---|---|---|
| B-50 | Le saut de ligne en tête d'une chaîne `[==[` supprimait un caractère | Corrigé dans le script de génération |
| B-51 | `]]` dans `[[...]]` cassait l'analyse | Utiliser `[=[ ... ]=]` |
| B-52 | Modifier une table renvoyée par une BindableFunction était sans effet (copie) | Passer par les fonctions du module |
| B-53 | Expiration des appels longs et échecs du classificateur | Travail asynchrone (`task.spawn` et `_G`) |
