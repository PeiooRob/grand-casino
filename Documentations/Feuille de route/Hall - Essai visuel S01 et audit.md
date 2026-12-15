---
type: feuille-de-route
statut: valide
maj: 2026-12-15
source: Studio (versions 448 et 451, mesures et essais du 15/12/2026), dossier « Grand-Casino-Claude.pdf » (sections 01, 02 et 13)
tags: [grand-casino, zone/casino, zone/hall, decor, audit, statut/a-valider]
---

# Hall — Essai visuel S01 et audit du casino principal

Retour : [[Feuille de route]] · Décision : [[Décisions validées]] (D-68) · Tests : [[Registre des tests]] · Archives : [[ServerStorage, archives et retour arrière]].

> [!success] Suite : essai S01 **validé** le 15/12/2026 (D-69), « particulièrement le nouveau marbre sombre et le principe des balustrades ». La section 03 a généralisé ce principe au hall (version 460) : voir **[[Hall - Section 03 (hall et accès)]]**, qui est désormais le point de reprise.

> [!important] État au 15/12/2026 (avant D-69)
> - **Essai fait et sauvegardé** (version **451**), ~~**en attente de l'avis du propriétaire**~~ validé (D-69). Point de retour : version **448**.
> - Portée respectée : **trois retouches seulement** (plafond, fontaine, premier balcon derrière la fontaine), **sur une portion chacune**. Rien n'est généralisé.
> - Sections 03 à 13 du dossier : **non commencées** (à attendre après le retour du propriétaire, section 01 du dossier).
> - Aile Prestige, économie, profils et mécaniques de jeu : **non modifiés**. Aucun script du jeu modifié.

## 1. Repérage (section 01 du dossier) ✅

| Élément | Où | Matière d'origine |
|---|---|---|
| Entrée | Façade sud, ouverture x −22 → 22, z −99 (hauteur 16) | — |
| Fontaine | `GrandCasino.FontaineClassique` (centre, 341 pièces, 25 émetteurs de particules) | Limestone (Cork, Fawn brown, Bronze), statue en Marble Burlap, eau en Glass |
| Statues | `GrandCasino.Statues` (4, à ±24 ; ±22) | Marble Hurricane grey, couronnes Neon |
| Escalier diagonal | `GrandCasino.Escaliers` (8 volées ; 0_E et 0_W vont du hall au niveau 1) | Marches Granite, sous-face **Marble « Really black »** |
| Balcons | `GrandCasino.Balcons` (4 niveaux) | Poteaux et lisses Metal (48,48,56), verre bleuté |
| Plafond veiné | Dessous de la dalle du niveau 1 (`Planchers.Dalle1S`, y = 18,4), **bande de 12 studs autour de l'atrium** non couverte par le faux plafond | **Marble par défaut, couleur sombre** : veines claires roses très visibles |
| Lumières du hall | `ClientLumiereCasino` (ambiance intérieure côté joueur) ; `GestionLumieres` (36 lumières les plus proches de la caméra, étiquettes `LumiereCasino` / `LumiereNuit`) | Fontaine : `LumiereEau` (PointLight cyan 170,225,235), `SpotStatue` ; atrium : `LumieresAtrium.SourceAtrium` |

- Version de départ : **447**. Point de retour sauvegardé avant toute retouche : **448** (`ModeTestStudio` désactivé, hall intact).
- La matière `Marble` est **partagée** par 666 pièces du casino (hors Aile) : elle n'a donc pas été modifiée. L'essai utilise une **variante isolée** (voir § 2).

## 2. Ce qui a été fait (section 02 du dossier) ✅

### Plafond — bande sud au premier plan
- Ajout : `GrandCasino.HallEssai_S01.Plafond` → `SousFaceSud` (114 × 0,1 × 11,5, juste sous la dalle) et `TrancheSud` (tranche de la dalle côté atrium). Décor pur, sans collision.
- Variante **isolée** `MaterialService.HallEssai_S01.HallMarbreSombreEssai` : copie de la texture `PrestigeMarbreNoir2`, **sans modifier l'originale** ; `StudsPerTile` 24 ; teinte (46,41,40).
- Résultat : marbre brun très sombre, veines ambrées fines et discrètes ; le contraste avec le sol crème est conservé.
- La dalle d'origine `Dalle1S` n'est **pas modifiée** : elle est simplement recouverte.

### Fontaine — dominantes locales
| Objet existant | Avant | Après |
|---|---|---|
| `LumiereEau.PointLight` | (170,225,235) cyan, intensité 1,4, portée 18 | (255,234,204) blanc chaud, 0,6, 18 |
| `EauBassin` | (70,140,152), transparence 0,30, reflet 0,25 | (92,168,172), 0,24, 0,22 |
| `EauVasque` | (80,150,160), 0,30, 0,25 | (100,174,176), 0,24, 0,22 |
| `FondBassin` | (70,92,96) | (122,132,124) |
- Ajout : `HallEssai_S01.Fontaine.SourceEventails` (pièce invisible, PointLight blanc chaud (255,226,186), intensité 0,4, portée 14, étiquette `LumiereCasino`).
- L'éclairage global (`Lighting`) est **inchangé**. Aucun néon ajouté.
- Effet constaté : le reflet cyan qui teintait l'anneau de sol en bleu disparaît. L'eau garde un turquoise pâle lisible. Les éventails et le bassin restent détaillés, les visages des statues restent lisibles.

### Premier balcon derrière la fontaine (niveau 1, côté nord, z = 45,5)
| Objet existant | Avant | Après |
|---|---|---|
| `Balcons.LisseOr` (2, travées x −28,5 → 45 et −45 → −37) | Metal (48,48,56), reflet 0,15 | **Laiton brossé** Metal (166,128,74), reflet 0,06 |
| `Balcons.VerreBalcon` (2, mêmes travées) | (190,210,235), transparence 0,55 | (196,204,208), 0,82 — **collision conservée** |
- Ajout : `HallEssai_S01.Balcon` → **61 balustres fins sombres** (0,16 × 3,27 × 0,16, pas d'environ 1,15, SmoothPlastic (30,26,25), juste devant le verre) et 2 lisses basses sombres. Sans collision : la protection reste assurée par le verre et les poteaux existants.

### Passes de finition (captures dans `Tests/Hall/Essai S01/passes/`)
1. Plafond : la première teinte de la variante donnait des veines orangées trop vives. Elle a été assombrie deux fois (92,74,64 → 58,50,47 → 46,41,40).
2. Fontaine : la première lumière était trop forte et brûlait l'eau en blanc. Intensités divisées par deux. L'eau, devenue ensuite trop laiteuse, a été recolorée en turquoise pâle.
3. Balcon : les balustres en Metal reflétaient l'environnement et paraissaient clairs ; le verre teinté les voilait. Ils ont été passés en finition mate et placés devant le verre, qui a été éclairci.
4. Portée : une bande est de plafond avait été ajoutée par erreur de lecture de la vue. Elle a été **retirée**, car elle n'est pas au premier plan.

### Bilan des pièces
- **9 objets existants modifiés**, tous marqués de l'attribut `EssaiS01_Orig`, qui contient leurs propriétés d'origine en JSON. Une copie de chacun, prise avant modification, est rangée dans `ServerStorage.HallEssai_S01_Originaux` : 8 copies, la lumière est dans la copie de `LumiereEau`.
- **66 pièces ajoutées et 1 lumière**, toutes dans `Workspace.GrandCasino.HallEssai_S01`, ainsi que la variante de matière.

## 3. Retour en arrière ✅ testé
Module `ServerStorage.HallEssai_S01_Bascule` (il ne s'exécute que si on l'appelle) :
```lua
local B = require(game.ServerStorage.HallEssai_S01_Bascule)
B.etat()      -- "essai" ou "origine"
B.retirer()   -- remet les 9 objets à l'origine et range le dossier de l'essai dans ServerStorage
B.appliquer() -- remet l'essai
```
- Testé en Edit, puis en Play : 9 objets remis à l'origine, puis remis dans l'état de l'essai, valeurs vérifiées.
- Autre retour possible : rouvrir la **version 448**.

## 4. Essais réels (Play, profil isolé) ✅
- **Profil :** `ModeTestStudio` a été réactivé **le temps des essais**, puis désactivé avant la sauvegarde. Le profil en mémoire est marqué ; 50 000 Crédits de test ; aucune écriture.
- **Captures avant / après aux cadrages identiques :**
  - même position, même orientation, FOV 70, qualité graphique 10, nuit de jeu ;
  - interface masquée ;
  - avant / après obtenus par la bascule côté serveur, dans la même session.
- **Trajet à pied** (PathfindingService, puis `Humanoid:MoveTo` étape par étape) :
  - entrée → fontaine : 4 s ;
  - fontaine → pied de l'escalier est : 2,2 s ;
  - pied de l'escalier → palier du niveau 1 : 2,6 s ;
  - arrivée à 1,5 stud de la cible, **aucun blocage**.
- **Garde-corps du balcon modifié :** marche contre le garde-corps avec sauts répétés pendant 3 s, à x = 8, 20, −20 et −41. L'avatar est retenu partout : z minimal 46,44, pour un verre à 45,5.
- **Vue des avatars à l'étage :** depuis le hall, l'avatar placé au balcon reste visible à travers la balustrade (capture 05).
- **Contacts :** `GetPartsInPart` sur les 66 pièces. Seuls des contacts sans effet ont été relevés : la lisse basse traverse les poteaux, la tranche s'enfonce dans un palier existant, la source lumineuse est dans le pied de la fontaine.
- **Performances :** 60 images/s avec ou sans l'essai, soit la limite de l'écran (image la plus longue : 20,5 ms contre 19,7 ms) ; 38 lumières du casino allumées près du hall.
- **Console :** aucune erreur.

**Non vérifié :**
- téléphone, tablette et petits appareils ;
- autres niveaux de qualité graphique ;
- ressenti en mouvement continu, en dehors des captures fixes.

> [!warning] Incident signalé (honnêteté)
> Le premier lancement de Play a été fait **sans `ModeTestStudio`**, puisqu'il venait d'être désactivé : le **profil réel** du compte Studio s'est alors chargé (8 991 Crédits, niveau 16).
> - Claude n'y a **rien modifié** (déplacement de l'avatar seulement) et a arrêté Play après environ 3 minutes.
> - Seul effet possible : la sauvegarde normale du jeu, dont le compteur de temps de jeu.
> - **Vérifié ensuite (D-69, lecture seule)** : une seule écriture automatique, compteurs mineurs seulement ; Crédits, XP et niveau inchangés ; durée réelle ≈ **1 min 25 s** (et non 3 min).
> - Les essais suivants ont tous été faits avec `ModeTestStudio` réactivé temporairement.
> - **Règle retenue :** tout essai en Play de Claude réactive `ModeTestStudio` pendant l'essai et le désactive avant la sauvegarde.

Captures : `Tests/Hall/Essai S01/`.
- `comparatif_01_entree.jpg` : vue imposée par le dossier, depuis l'entrée, à hauteur d'avatar ;
- `comparatif_02_vue_reference.jpg` : même angle que la capture du dossier ;
- `comparatif_03_fontaine_balcon.jpg` ;
- `comparatif_04_balcon_proche.jpg` ;
- `05_apres_avatar_au_balcon.jpg`.

Caméras pour refaire les vues (Scriptable, FOV 70) :
| Vue | Position | Regarde vers |
|---|---|---|
| Entrée | (0 ; 5,5 ; −94) | (0 ; 9 ; 0) |
| Référence | (24 ; 4,5 ; −54) | (−10 ; 22 ; −8) |
| Fontaine et balcon | (6 ; 5,5 ; −30) | (6 ; 20 ; 46) |
| Balcon proche | (12 ; 9 ; 28) | (4 ; 22 ; 46) |

## 5. Audit en lecture seule du casino principal 💡

Mesures du 15/12/2026 en Edit. Rien n'a été modifié.

**Étages :** dessus des dalles à y = 0, 20, 40, 60, 80 et 100 ; le Grand Palace est sur le toit.

**Escaliers :** 8 volées.
- 0_E et 0_W : hall → niveau 1 ;
- 1_N et 1_S : niveau 1 → 2 ;
- 2_E et 2_W : niveau 2 → 3 ;
- 3_N et 3_S : niveau 3 → 4.
- Chaque volée arrive d'un côté de l'atrium et la suivante part d'un autre côté. Le parcours tourne donc autour de l'atrium à chaque étage.

**Ascenseurs :** `AscenseursTeleport`, par téléportation, niveaux 0 à 4.
- Les 10 points d'arrivée (2 ascenseurs × 5 niveaux) sont dégagés et ont un sol.
- Les 10 boutons d'appel sont présents.
- Le toit (niveau 5) n'est accessible que par `GrandPalace.AscenseurPrive`, depuis le niveau 4.
- Fonctionnement en Play **non testé** dans cette séance.

**Accès :** 8 barrières de zone au pied des escaliers (arcade, highroller, diamond, vip).
- En Edit, elles bloquent la recherche de chemin.
- En Play, avec le profil de test, le trajet vers le niveau 1 passe.

### Constats, par priorité

| Priorité | Constat | Proposition (non appliquée) |
|---|---|---|
| **P1** | Les **3 autres bandes** de sous-face du niveau 1 (nord, est, ouest) et les **8 sous-faces d'escalier** gardent le marbre aux veines roses vives. On les voit depuis le hall, en particulier la sous-face de l'escalier 1_S, juste à côté de la bande traitée. | Si l'essai est validé, appliquer la même variante isolée à ces surfaces, puis aux dalles des niveaux 2 à 5 vues depuis l'atrium. |
| **P1** | **Faux plafond orange** du hall (`RezDeChausseeNeon.PlafondCaissons` : 4 panneaux et 60 caissons en néon). C'est la principale source de la dominante orange. | Décision du propriétaire : harmonisation crème et or, à rattacher à la section 03. |
| **P1** | **Carrés néon bleus** au plafond du niveau 1, vus depuis le hall : dominante bleue hors des jeux. | Les ramener vers le blanc chaud, ou les garder seulement au-dessus des bornes. |
| **P1** | **Balcons des 4 niveaux** : poteaux noirs et verre bleuté. Seul le balcon nord du niveau 1 est traité. | Généraliser après validation. Budget : environ 60 balustres par côté et par niveau (≈ 1 000 pièces pour tout). Variante plus légère : 1 balustre sur 2. |
| **P2** | Garde-corps d'escaliers : `BarrierePente` en SmoothPlastic violet clair et `BarriereInterieure` en Plastic gris moyen. Ces matières ne vont pas avec le laiton et le verre. | Laiton brossé et verre neutre, dans la section 03 (escaliers et ascenseurs). |
| **P2** | Parcours d'étage en baïonnette (arrivée et départ des volées sur des côtés différents) : orientation peu lisible. | Incrustations en laiton au sol et repères vers la volée suivante (section 03). |
| **P2** | Ascenseurs : seul le contrôle géométrique est fait. | Essai réel des 2 ascenseurs × 5 niveaux en Play (profil isolé), en début de prochaine séance. |
| **P3** | **50 scripts `GeneratedLayout` désactivés** à la racine de `Workspace` : environ 7 Mo de code, restes d'une génération de scène par l'Assistant Roblox. Ils alourdissent la place. | Les ranger dans `ServerStorage` (archive), sur décision du propriétaire. |
| **P3** | `RezDeChausseeNeon.FinitionTransitions.LedSousBalcon` : LED enfoncées de 0,35 à 0,65 stud **dans** la tranche des dalles. Elles sont invisibles (décor sans effet). | À reprendre lors du traitement des tranches. |
| **P3** | Dossier `PaliersAscenseursRetires` : son nom est trompeur. Il contient des **paliers en service** aux niveaux 1, 3 et 4, dont 4 barrières invisibles. Aucun script n'y fait référence. | Le documenter seulement, ne pas le renommer sans besoin. |
| **P3** | 666 pièces en `Marble` sans variante (hors Aile), dont environ 200 sombres : dalles, 15 colonnes, 44 pilastres, podiums, socles. | Une variante commune « marbre sombre casino », appliquée **zone par zone** après validation. |
| Info | 294 lumières, toutes étiquetées sauf une ; `GestionLumieres` en garde 36 ; 34 pièces non ancrées (PNJ Vincent et Alfred, normal) ; aucun doublon exact de pièce. | — |

### Ordre proposé pour la suite (conforme à la section 13 du dossier)
1. **Retour du propriétaire sur l'essai S01**, puis généralisation P1 zone par zone, avec captures à chaque étape.
2. **Section 03**, accès et décor :
   - escaliers et ascenseurs, avec l'essai réel des ascenseurs ;
   - motif d'éventail, lustre à trois niveaux, galerie d'arcades ;
   - enseigne « Tables ouvertes » ;
   - lignes de laiton vers l'arche de l'Aile Prestige (l'Aile elle-même restant intacte).
3. Ensuite seulement, la première table jouable (bluff), puis les autres lots.

## Décisions attendues du propriétaire
- ~~Teinte du plafond et intensité de la fontaine : à valider avant toute généralisation.~~ Validé (D-69).
- ~~Faux plafond orange et carrés néon bleus : faut-il les traiter dans la section 03 ?~~ Oui (D-69), faits en version 460.
- Rangement des 50 scripts `GeneratedLayout` : conservés pendant la section 03 (D-69), décision toujours ouverte.
