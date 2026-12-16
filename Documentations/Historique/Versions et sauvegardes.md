---
type: historique
statut: incertain
maj: 2026-12-16
source: Note de reprise (01/12/2026), notes de conception, list_roblox_studios (09/12/2026)
tags: [grand-casino, historique, statut/incertain]
---

# Versions et sauvegardes

Retour : [[Journal de développement]].

## Place Roblox ✅

| Élément | Valeur |
|---|---|
| Nom dans Studio | « Casino royal » |
| placeId | 136175970921620 |
| universeId | 10777332487 |
| Sauvegarde | Cloud (`persistedToCloud = true`) |
| Publication | **Aucune** publication par Claude (règle D-31) |

## Sauvegardes connues

| Version | Date | Contenu | Fiabilité |
|---|---|---|---|
| v363 | 01/12/2026 | Dernière sauvegarde **avant** la coupure du chantier Sapphire Tactics (config réécrite non sauvegardée à ce moment-là) | ⚠️ |
| v373 | 01/12/2026, vers 22 h 11 | Sapphire Tactics actif, tests réels faits, correctifs appliqués mais non revérifiés | ✅ (note de reprise) |
| v374 à v377 | entre le 01/12 et le 09/12/2026 | ⚠️ Sauvegardes non faites par Claude, ou non consignées (contenu inconnu) | ⚠️ |

⚠️ Les numéros des versions antérieures ne sont pas consignés. À partir de maintenant, chaque sauvegarde est notée ici :

| Version | Date | Contenu | Par |
|---|---|---|---|
| **378** | 09/12/2026, soir | Correctif B-11 (HUD de Sapphire Tactics), DOC Architecture complété. Sans publication | Claude |
| 379 à 384 | 09/12/2026 | ⚠️ Non faites par Claude : probablement des sauvegardes automatiques ou le redémarrage de Studio (contenu non consigné) | ⚠️ |
| **385** | 09/12/2026, soir | Azure Network, étapes 0 à 2 : archive de la configuration ; `AzureNetworkLogique` ; `ServerStorage.AzureNetworkDev` (Solveur, Generateur, TestsAzureNetwork, CampagneAzureNetwork). Aucun script existant modifié. Sans publication | Claude |
| 386 à 390 | 09–10/12/2026 | ⚠️ Non faites par Claude : probablement des sauvegardes automatiques (contenu non consigné) | ⚠️ |
| **391** | 10/12/2026, après-midi | Azure Network, étape 3 : `Solveur` et `Generateur` modifiés (archivés avant) ; `Avaries`, `Partie`, `TestsHyper`, `CampagneHyper` ajoutés dans `ServerStorage.AzureNetworkDev`. Aucun script du jeu en service modifié. Sans publication | Claude |
| 392, 393 | 10/12/2026 | ⚠️ Non faites par Claude : probablement des sauvegardes automatiques de Team Create (contenu non consigné) | ⚠️ |
| **394** | 10/12/2026, après-midi | Azure Network, étapes 4 et 5 : module `AilePrestigeJeux.AzureNetwork` ; `Solveur`, `Generateur`, `Avaries`, `Partie` déplacés sous lui ; `AzureNetworkConfig` et `TestsHyper` modifiés. Attribut de test retiré, jeu invisible vérifié en Play. Sans publication | Claude |
| 395 | 10/12/2026 | ⚠️ Non faite par Claude : probablement une sauvegarde automatique (contenu non consigné) | ⚠️ |
| **396** | 10/12/2026, après-midi | Ajout des archives `Solveur_AvantEtape4`, `Avaries_AvantEtape4`, `Partie_AvantEtape4`, `TestsHyper_AvantEtape4` (versions de l'étape 3, restaurées depuis l'export). Sans publication | Claude |
| 397 à 401 | 10–13/12/2026 | ⚠️ Non faites par Claude : probablement des sauvegardes automatiques de Team Create (contenu non consigné) | ⚠️ |
| **402** | 13/12/2026 | Azure Network, étape 6 : `AzureNetworkClient` (`Monde`, `Flux`, dossier `Modeles`), outils `ModelesAzureNetwork` et `MaquetteAzureNetwork`, variantes `AzureMarbreNuit` et `AzureOrGuilloche` dans `MaterialService`, maquette visible `Workspace.MaquetteAzureNetwork_Etape6`. Aucun script existant modifié (126 empreintes identiques). Attribut de test absent. Sans publication. Sauvegarde faite depuis **Claude Code** (outil `save_place`, emplacement « TeamCreate ») | Claude |
| 403 | entre le 13 et le 14/12/2026 | Version non faite par Claude (sauvegarde du propriétaire ou automatique de Studio) ; contenu non vérifié | ⚠️ inconnu |
| **404** | 14/12/2026 | Azure Network, finition de l'étape 6 (D-53) : `AzureNetworkClient.Monde` modifié (archive `Monde_AvantFinitionEtape6`) ; maquette reconstruite ; l'ancienne est rangée dans `ServerStorage.AzureNetworkDev.MaquetteAzureNetwork_Etape6_v402`. Attribut de test absent, `STATUT = a_programmer`. Sans publication | Claude |
| 405, 406 | 14/12/2026 | Versions non faites par Claude (sauvegardes du propriétaire ou automatiques de Studio) ; contenu non vérifié | ⚠️ inconnu |
| **407** | 14/12/2026 | Azure Network, étape 7a (D-55) : client commun `ClientAilePrestigeJeux` modifié (archive `ClientAilePrestigeJeux_AvantEtape7`) ; `AzureNetworkClient` (archive `AzureNetworkClient_AvantEtape7`) ; maquette `MaquetteAzureNetwork_Etape6` rangée dans `ServerStorage.AzureNetworkDev`. Attribut de test absent, `STATUT = a_programmer`. Sans publication | Claude |
| **408** | 14/12/2026 | Azure Network, étape 7a : `AzureNetworkClient` avec le cadrage `CalculerCadrage` (FNV `5b8e56b5`). Attribut de test absent. Sans publication | Claude |
| 409 à 414 | 14/12/2026 | ⚠️ Non faites par Claude (sauvegardes automatiques ou de Team Create) ; contenu non vérifié | ⚠️ inconnu |
| **415** | 14/12/2026 | Azure Network, étapes 7c et 7d (D-56) : serveur `AzureNetwork` (FNV `375069ef`), `AzureNetworkConfig` (`851c9f85`), `Flux` (`af735073`), `AzureNetworkClient` (`59a248cd`), nouveau module `Interface` (`4e32f55b`). Archives `_AvantEtape7c`. Client commun inchangé (`17cd178f`). Attribut de test absent, `STATUT = a_programmer`. Sans publication | Claude |
| 416 | 14/12/2026 | ⚠️ Non faite par Claude ; contenu non vérifié | ⚠️ inconnu |
| **417** | 14/12/2026 | Correctifs avant l'étape 8 : `AzureNetwork` (`d314041e`), `AzureNetworkConfig` (`6ed49a27`), `AzureNetworkClient` (`02e7f5ee`), `Flux` (`e8d22a28`), `Interface` (`737ee6dc`) ; nouveau `ModeTestStudio` (`12f05450`, **désactivé**). Archives `_AvantEtape7Correctifs` (5). Systèmes communs inchangés. Attribut de test absent, `STATUT = a_programmer`, simulateur d'appareils arrêté. Sans publication | Claude |
| 418 à 420 | 14/12/2026 | ⚠️ Non faites par Claude ; contenu non vérifié | ⚠️ inconnu |
| **421** | 14/12/2026 | Progression des difficultés D-58 (accord D-59) et K-22, K-26, K-27 : nouveau `ProgressionDifficultes` (`e555d6b1`) ; `AilePrestigeJeux` (`61c8e63a`), `ClientAilePrestigeJeux` (`c398141c`), `Compagnons` (`760bbc99`), `ModeTestStudio` (`89b7078b`, **désactivé**), `AzureNetworkConfig` (`cfcc62eb`), `AzureNetwork` (`3b7126ad`), `Monde` (`fdf0470f`). Archives `_AvantEtapeProgressionD58` (6) et `Monde_AvantEtapeCorrectifK26`. Attribut de test absent, `STATUT = a_programmer`, attribut `ToutesDifficultes` absent. Sans publication | Claude |
| 422 | 14/12/2026 | ⚠️ Non faite par Claude ; contenu non vérifié | ⚠️ inconnu |
| **423** | 14/12/2026 | Vérifications de la version 421 (D-60) : `AzureNetworkConfig` (`7adb7671`, K-28), `Compagnons` (`99c8f382`, passerelle Studio de la vitrine), `ModeTestStudio` (`80a00f57`, **activé** à la demande du propriétaire). Archives `_AvantEtapeVerifD58` (3). Attribut de test absent, `STATUT = a_programmer`, attribut `ToutesDifficultes` absent, simulateur d'appareils arrêté. Sans publication | Claude |
| 424 | 14/12/2026 | ⚠️ Non faite par Claude ; contenu non vérifié | ⚠️ inconnu |
| **425** | 14/12/2026 | K-29 (D-61) : `ClientAilePrestigeJeux` (`0f019754`, option `NOTES_COULEURS`), `AzureNetworkConfig` (`d15b998f`). Archives `_AvantEtapeCouleursNoteK29` (2). `ModeTestStudio` **activé** (accord du propriétaire). Attribut de test absent, `STATUT = a_programmer`, attribut `ToutesDifficultes` absent. Sans publication | Claude |
| 426 à 430 | 14/12/2026 | ⚠️ Non faites par Claude ; contenu non vérifié | ⚠️ inconnu |
| **431** | 14/12/2026 | Étape 7 bis d'Azure Network (D-62) : `AzureNetworkClient` (`d79dd415`), `AzureNetworkClient.Interface` (`218a5985`), `AzureNetworkConfig` (`2fec74bb`, `C.AIDES`), **nouveau** `AzureNetworkClient.Aides` (`78fced5c`). Archives `_AvantEtape7bis` (4). Serveur et client commun inchangés. `ModeTestStudio` **activé** (accord du propriétaire). Attribut de test absent, `STATUT = a_programmer`, attribut `ToutesDifficultes` absent. Sans publication | Claude |
| 432 à 435 | 14/12/2026 | ⚠️ Non faites par Claude dans cette session (essais du propriétaire ou sauvegardes automatiques) ; contenu non vérifié | ⚠️ inconnu |
| **436** | 14/12/2026 | Étape 8 d'Azure Network (D-64) : `AzureNetworkClient` (`925d13ba`), `AzureNetworkClient.Interface` (`29fd080a`), **nouveaux** `AzureNetworkClient.Tutoriel` (`055eb422`) et `AzureNetworkClient.Regles` (`6991d30e`). Archives `_AvantEtape8` (4 ; `AzureNetworkClient` et `Interface` identiques à la version 431). Serveur, profils et client commun (`0f019754`) inchangés. `ModeTestStudio` **activé**. Attribut de test absent, `STATUT = a_programmer`, attribut `ToutesDifficultes` absent. Sans publication | Claude |
| **437** | 14/12/2026 | Commentaire renuméroté dans `AzureNetworkClient` (B-40 → B-54, numéro déjà pris) : `76fe8de3`. Mêmes contrôles. Sans publication | Claude |
| 438 à 440 | 14-15/12/2026 | ⚠️ Non faites par Claude (essais du propriétaire ou sauvegardes automatiques) ; contenu non vérifié | ⚠️ inconnu |
| **441** | 15/12/2026 | Finalisation de l'étape 8 d'Azure Network : `AzureNetworkClient` (`d9034fda` : choix 3D des conduits posés, B-59) et `AzureNetworkClient.Regles` (`bd73d8ac` : bandeau Hyper sous la carte d'avarie, B-60) ; archives `*_AvantEtape8Finalisation` (2). Contrôles : `AzureNetworkTest` et `ToutesDifficultes` absents, `STATUT = a_programmer`, `ModeTestStudio` actif. Serveur et client commun inchangés. Sans publication | Claude |
| 442 à 443 | 15/12/2026 | ⚠️ Non faites par Claude (essais du propriétaire ou sauvegardes automatiques) ; contenu non vérifié | ⚠️ inconnu |
| **444** | 15/12/2026 | Finalisation de l'étape 8, suite (D-66) : `ClientAilePrestigeJeux` (`c33fdf80` : bouton RÈGLES, `TUTO_JOUER_DIRECT`, signal d'activité du tutoriel), `AilePrestigeJeux` (`d3e30405` : mode « tutoriel » du menu, 5 min / 30 min, passerelle `vieillirMenu`), `AzureNetworkClient` (`bb707477`), `AzureNetworkClient.Tutoriel` (`2685eece`), `AzureNetworkClient.Regles` (`61f8d55c`, B-61), `AzureNetworkConfig` (`f32dbd04`). Archives `_AvantEtape8Finalisation` (4) et `_AvantEtape8FinalisationD66` (2). Contrôles : `AzureNetworkTest` et `ToutesDifficultes` absents, `STATUT = a_programmer`, `ModeTestStudio` actif. Sans publication | Claude |
| 445 à 446 | 15/12/2026 | ⚠️ Non faites par Claude (essais du propriétaire ou sauvegardes automatiques) ; contenu non vérifié | ⚠️ inconnu |
| **447** | 15/12/2026 | Correctifs ciblés avant l'étape 9 (D-67) : `CrimsonCodeClient` (`851d0226`, K-37 / B-63) et `EpreuveRubisClient` (`6b5244f4`, K-38 / B-64). Archives `_AvantEtapeCorrectifsD67` (2). Serveur, client commun et Azure Network inchangés. Contrôles : `AzureNetworkTest` et `ToutesDifficultes` absents, `STATUT = a_programmer`, `ModeTestStudio` actif. Sans publication | Claude |
| **448** | 15/12/2026 | **Pause de l'Aile Prestige (D-68)** : `ModeTestStudio` **désactivé**. Point de retour **avant l'essai du hall** : hall intact. Contrôles : `AzureNetworkTest` et `ToutesDifficultes` absents, `STATUT = a_programmer`. Sans publication | Claude |
| 449 à 450 | 15/12/2026 | ⚠️ Non faites explicitement par Claude (probablement des sauvegardes automatiques de Team Create pendant l'essai) ; elles peuvent contenir un état intermédiaire : `ModeTestStudio` réactivé le temps des essais en Play, éclairage d'aperçu provisoire. **Ne pas s'en servir comme point de retour** | ⚠️ inconnu |
| **451** | 15/12/2026 | **Premier essai visuel du hall (S01)** : plafond (bande sud), fontaine et balcon nord du niveau 1. 9 objets modifiés (attribut `EssaiS01_Orig`), 66 pièces et 1 lumière ajoutées dans `GrandCasino.HallEssai_S01`, variante `HallMarbreSombreEssai`, copies dans `ServerStorage.HallEssai_S01_Originaux`, module `ServerStorage.HallEssai_S01_Bascule`. Aucun script du jeu modifié. Contrôles : `ModeTestStudio` désactivé, `Lighting` d'origine, `AzureNetworkTest` absent. Sans publication. Voir [[Hall - Essai visuel S01 et audit]] | Claude |
| 452 à 457 | 15/12/2026 | ⚠️ Non faites explicitement par Claude (probablement des sauvegardes automatiques pendant la section 03) ; état intermédiaire possible (`ModeTestStudio` réactivé, éclairage d'aperçu). **Ne pas s'en servir comme point de retour** | ⚠️ inconnu |
| **458** | 15/12/2026 | **Section 03 du hall, sauvegarde intermédiaire** (D-69), avant les essais en Play : circulation (B-65, B-66), plafonds, marbre sombre, balcons, escaliers, ascenseurs, lustre. `ModeTestStudio` désactivé, `AzureNetworkTest` absent. Sans publication | Claude |
| 459 | 15/12/2026 | ⚠️ Non faite explicitement par Claude ; état intermédiaire possible. **Ne pas s'en servir comme point de retour** | ⚠️ inconnu |
| **460** | 15/12/2026 | **Section 03 du hall, version finale** (D-69) : 2 086 pièces et 3 lumières dans `GrandCasino.HallS03`, 2 316 objets existants retouchés (attribut `S03_Orig`), matière `MaterialService.HallS03.CasinoMarbreSombre`, copies dans `ServerStorage.HallS03_Originaux`, ancien `LustreAtrium` dans `HallS03_Retires`, nouveau module `ServerStorage.HallS03_Bascule` (`d0405253`). Aucun script du jeu modifié. Contrôles : `ModeTestStudio` désactivé, `Lighting` d'origine, `AzureNetworkTest` absent, `B.etat()` = `section03`. ~~**En attente de validation visuelle.**~~ **Validée (D-70).** Points de retour : 451 et 448. Sans publication. Voir [[Hall - Section 03 (hall et accès)]] | Claude |
| 461 à 463 | 15/12/2026 | ⚠️ Non faites explicitement par Claude (probablement des sauvegardes automatiques pendant la section 03 bis) ; état intermédiaire possible. **Ne pas s'en servir comme point de retour** | ⚠️ inconnu |
| **464** | 15/12/2026 | **Section 03 bis, sauvegarde intermédiaire** (D-70) : plafonniers `PlafonnierGC` (anciens lustres dans `HallS03bis_Retires`), reflets orange et caissons atténués, flancs d'escalier, finitions des portes d'ascenseur (B-68), 15 palmiers, kit `IdentiteGC`, totems, textes harmonisés ; module `ServerStorage.HallS03bis_Bascule` (`274e0033`). Contrôles : `ModeTestStudio` désactivé, `AzureNetworkTest` absent, `Lighting` d'origine, `etat()` = `section03bis`. Sans publication | Claude |
| 465 | 15/12/2026 | ⚠️ Non faite explicitement par Claude ; état intermédiaire possible. **Ne pas s'en servir comme point de retour** | ⚠️ inconnu |
| **466** | 15/12/2026 | **Section 03 bis, après les essais en Play** : collisions invisibles des 15 palmiers et des 2 gabarits (B-69) ; maquettes de statues A, B, C rangées dans `ServerStorage.HallS03bis_Propositions` (non installées). Aucun script du jeu modifié. Contrôles : `ModeTestStudio` désactivé, `AzureNetworkTest` absent, `Lighting` d'origine (exposition 0,15, heure 14), `etat()` = `section03bis` et `section03`. **Captures non faites** (K-47). Points de retour : 460, 451, 448. Sans publication. Voir [[Hall - Section 03 bis (finitions et identité)]] | Claude |
| 467 à 470 | 15/12/2026 | ⚠️ Non faites explicitement par Claude (sans doute des sauvegardes automatiques de la session Team Create pendant les compléments du Mac) ; état intermédiaire possible. **Ne pas s'en servir comme point de retour** | ⚠️ inconnu |
| **471** | 15/12/2026 | **Section 03 bis, compléments du Mac (D-71)** : cage d'ascenseur habillée sur 4 faces (Est et Ouest, 3 unions chacune) ; 24 pilastres de départ et d'arrivée des escaliers, recalés sur les limons ; 7 filets de paliers ; calibrage des 8 plafonniers ; B-70 (socle de cage : parois invisibles) ; B-71 (texte du totem). Aucun script modifié. Contrôles : `ModeTestStudio` désactivé, `AzureNetworkTest` absent, `ToutesDifficultes` absent, `etat()` = `section03bis` et `section03`, 270 pièces et 8 lumières étiquetées dans `HallS03bis`. Captures faites (`Tests/Hall/Section 03 bis/`). Points de retour : 466, 460, 451, 448. Sans publication | Claude |
| 472 et 473 | 15/12/2026 | ⚠️ Non faites explicitement par Claude (sauvegardes automatiques probables) ; état intermédiaire possible. **Ne pas s'en servir comme point de retour** | ⚠️ inconnu |
| **474** | 15/12/2026 | **Section 03 bis, préparation de la validation (D-72)** : K-48 corrigé (lisses d'arrivée raccourcies, 16 joues `JoueArrivee`, boule disco du DJ remontée) ; B-72 (8 lisses basses des volées en x) ; B-73 (pied des vitres de départ) ; totem à 23. Aucun script modifié. Contrôles : `ModeTestStudio` désactivé, `AzureNetworkTest` absent, bascules `section03bis` / `section03`, `HallS03bis` 286 pièces et 8 lumières, 1 085 objets `S03b_Orig`, 26 originaux | ✅ |
| 475 à 479 | 15/12/2026 | ⚠️ Non faites explicitement par Claude (sauvegardes automatiques probables pendant les essais) ; état intermédiaire possible. **Ne pas s'en servir comme point de retour** | ⚠️ inconnu |
| **480** | 15/12/2026 | **Mobilier du hall (D-74)** : `Workspace.GrandCasino.HallMobilier` (M1, M2, M3, M4, M6 : 84 pièces, 55 sièges, aucune lumière) ; 78 pièces des anciens salons dans `ServerStorage.HallMobilier_Retires` ; gabarits `HallMobilier_Modeles` ; nouveaux scripts `SiegesHall`, `SiegesHallClient` et module `HallMobilier_Bascule`. Statues : essai en Play seulement, rien d'enregistré. Contrôles : `ModeTestStudio` désactivé, `AzureNetworkTest` absent, bascules `section03bis` / `section03` / `mobilier`, 1 085 objets `S03b_Orig` | ✅ |
| **481** | 15/12/2026 | Identique à 480, indentation du script client `SiegesHallClient` remise en forme (aucun changement de comportement). ~~**Dernier point de retour**~~ Point de retour avant K-49 ; la **474** reste le point de retour validé avant mobilier (D-73) | ✅ |
| 482 | 15/12/2026 | ⚠️ Non faite explicitement par Claude (sauvegarde automatique probable pendant les essais) ; état intermédiaire possible. **Ne pas s'en servir comme point de retour** | ⚠️ inconnu |
| **483** | 15/12/2026 | **K-49 corrigé (B-75)** : panneaux `HallS03.Signaletique.Orientation` et `TablesOuvertes` écartés de 4 studs (x ±17), attributs `K49_PivotOrigine` et `K49_Motif`. Aucun script modifié. Captures des statues (essai temporaire) et du mobilier, mesures, essai à deux occupants : rien d'autre d'enregistré. Contrôles : `ModeTestStudio` désactivé, `AzureNetworkTest` absent, bascules `section03bis` / `section03` / `mobilier`, 1 085 objets `S03b_Orig`, mobilier 139 pièces et 55 sièges, statues d'origine. ~~**Dernier point de retour**~~ **Point de retour technique** (D-76) ; la **474** reste la référence visuelle validée (D-73) | ✅ |
| 484 | 15/12/2026 | ⚠️ Non faite explicitement par Claude (sauvegarde automatique probable pendant J1) ; état intermédiaire. **Ne pas s'en servir comme point de retour** | ⚠️ inconnu |
| **485** | 15/12/2026 | **D-76 : velours et ascenseurs J1.** Velours : 85 pièces Fabric en (48, 9, 18), attribut `VeloursAvant` ; 20 unions en `UsePartColor = true` (attribut `VeloursUsePartColorAvant`). **J1 des ascenseurs** : `Workspace.GrandCasino.AscenseursCabines` (10 cabines jumelles, 8 transits à y −250, 602 pièces, 18 lumières `LumiereCasino`), gabarits `ServerStorage.AscenseursCabines_Modeles`, décor de l'ancienne cabine du RDC rangé dans `AscenseursCabines_Retires`, nouveau LocalScript `AscenseursCabinesVisibilite`, nouveau module `AscenseursCabines_Bascule`, archives `AscenseursTeleport_AvantCabines` et `ClientAscenseurs_AvantCabines`. **Scripts des ascenseurs inchangés** ; garde-corps K-44 en place ; panneaux et statues inchangés. Contrôles : `ModeTestStudio` désactivé, `AzureNetworkTest` et `ToutesDifficultes` absents, bascules cabines / mobilier / section03bis / section03, 1 085 `S03b_Orig`. **Point de retour avant D-77** (demandé par le propriétaire) ; la 483 reste le point de retour technique validé (D-76) | ✅ |
| 486 à 492 | 16/12/2026 | ⚠️ Non faites explicitement par Claude (sauvegardes automatiques probables pendant les finitions et J2) ; états intermédiaires. **Ne pas s'en servir comme point de retour** | ⚠️ inconnu |
| **493** | 16/12/2026 | **D-77 : hall définitif et ascenseurs J2.** Hall : statues d'origine rangées dans `ServerStorage.HallStatues_Originales`, nouveau dossier `GrandCasino.HallStatues` (2 Gardiens face à l'entrée, 2 Stratèges face à la scène, 164 pièces, marbre clair × 0,84, attribut `MarbreAvant`) ; panneaux `Orientation` et `TablesOuvertes` en (±23 ; −40) (attribut `D77_PivotAvant`) ; module `HallFinitions_Bascule`. Cabines : monogramme GC (`MonogrammeCabine`) dans les 20 cabines ; lumière des transits 2,4 / portée 14 (attribut `J2_LumiereAvant`). **J2** : nouveaux scripts `AscenseursCabines` (+ `Ordonnanceur`), `AscenseursConfig`, `ClientAscenseursCabines`, module d'essais `AscenseursCabines_Essais` ; `AscenseursTeleport` **désactivé** (source inchangée) ; `ClientLumiereCasino` et `AscenseursCabines_Bascule` modifiés ; archives `*_AvantJ2` (3) ; dossier `AscenseursCabines.Rideaux` (10) ; 20 vantaux sans collision (attribut `J2_CanCollideAvant`) ; K-44 ouvert devant les portes des niveaux 1 à 4 (24 pièces d'origine dans `AscenseursCabines_K44Originaux`, 32 segments et 16 poteaux d'extrémité `K44_Segment`). Contrôles : `ModeTestStudio` désactivé, `AzureNetworkTest` et `ToutesDifficultes` absents, mannequin d'essai absent, bascules ascenseurs et finitions essayées dans les deux sens. **Dernier point de retour** ; la 485 reste le point de retour avant D-77, la 483 le point de retour technique, la 474 la référence visuelle | ✅ |
| 494 à 507 | 16/12/2026 | ⚠️ Non faites explicitement par Claude (sauvegardes automatiques probables pendant J3) ; états intermédiaires | ⚠️ |
| **508** | 16/12/2026 | **D-78 : ascenseurs J3** (version 493 = point de retour technique). Archives `_AvantJ3` (AscenseursCabines avec Ordonnanceur, AscenseursConfig, ClientAscenseursCabines, GestionLumieres, AscenseursCabines_Bascule, AscenseursCabines_Essais). K-52 à K-55 corrigés ; tableau mural et panneau à l'écran propres à chaque joueur ; portes animées côté client ; indicateurs de cabine et de palier ; carillon, moteur et clic (bibliothèques Roblox) ; vibration désactivable ; `GestionLumieres` : lumière `Prioritaire`. Décor J3 : 128 pièces sans collision. `ModeTestStudio` désactivé, `AzureNetworkTest`, `ToutesDifficultes` et `MannequinEssaiJ2` absents. Sans publication | Claude |
| 509 à 514 | 16/12/2026 | ⚠️ Non faites explicitement par Claude (sauvegardes automatiques probables pendant les essais J4, sur le PC) ; état intermédiaire possible (`ModeTestStudio` réactivé). **Ne pas s'en servir comme point de retour** | ⚠️ inconnu |
| **515** | 16/12/2026 | **Ascenseurs J4** (D-79 ; version 508 = point de retour validé par le propriétaire) : `AscenseursCabines` (`0b333413`) et `ClientAscenseursCabines` (`38b2c597`) modifiés, archives `AscenseursCabines_AvantJ4` et `ClientAscenseursCabines_AvantJ4`. Contrôles : `ModeTestStudio` désactivé, `AzureNetworkTest` absent, aucun obstacle de test laissé, réglages de Studio (simulateur d'appareils, réseau) remis. ~~**En attente de validation définitive.**~~ **Clôture de J4 validée par le propriétaire (D-80), sous réserve des essais multijoueurs et matériels** : nouveau point de retour. Points de retour : 508, puis 493, 485, 483, 474, 466, 460, 451, 448. Sans publication. Voir [[Ascenseurs - J1 à J4 (cabines collectives)]] | Claude (PC) |
| 516 | 16/12/2026 | ⚠️ Non faite explicitement par Claude (sauvegarde automatique probable pendant les essais D-80) ; état intermédiaire possible (`ModeTestStudio` actif ou bascule en mode d'origine). **Ne pas s'en servir comme point de retour** | ⚠️ inconnu |
| **517** | 16/12/2026 | **Dernière intervention sur le hall** (D-80 ; version 515 = point de retour) : K-59 (`AscenseursCabines`, `b187d07b`) et K-60 (`AscenseursCabines_Bascule`, `e4a84053`) corrigés, archives `AscenseursCabines_AvantK59` et `AscenseursCabines_Bascule_AvantK60`. Bascule essayée aller et retour, cabines rétablies ; attribut `AscenseursSysteme` = « cabines ». Contrôles : `ModeTestStudio` désactivé, `AzureNetworkTest` absent. **Clôture de la rénovation du hall.** Sans publication | Claude (PC) |
| — | — | *(prochaine sauvegarde)* | — |

## Identifiants de session Studio (MCP)

Ils changent à chaque ouverture de Studio. Toujours appeler `list_roblox_studios`.

| Date | Identifiant |
|---|---|
| 01/12/2026 | `949e86f6-9f10-469f-9982-0e9ead202489` |
| 09/12/2026 | `556c41a7-a328-46cc-b5c2-dc571efd29ad` |
| 10/12/2026 | `563811fc-3c95-433a-9cd1-5f4ccc9b8e1c` |
| 15/12/2026 | `757421aa-5cc4-4715-81ec-a5badb0d23e0` |
| 15/12/2026 (Mac) | `d4a6c8ea-764e-4635-9f3b-0a11ad4c9a3e` |
| 16/12/2026 (PC) | `e626f948-9cc4-44c0-b067-6507618085a6` |

## Correspondance entre archives et étapes

Chaque étape importante a son suffixe d'archive dans `AncienneVersionScripts`. Voir [[ServerStorage, archives et retour arrière]].

## Dépôt GitHub `grand-casino`

- Créé par le propriétaire, avec GitHub Desktop.
- Première documentation écrite par Claude le 09/12/2026, **sans commit** : c'est le propriétaire qui valide les commits.
