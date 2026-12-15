---
type: feuille-de-route
statut: valide
maj: 2026-12-15
source: Studio (versions 458 et 460, mesures et essais en Play du 15/12/2026), dossier « Grand-Casino-Claude.pdf » (section 03), message du propriétaire (D-69)
tags: [grand-casino, zone/casino, zone/hall, decor, circulation, statut/a-valider]
---

# Hall — Section 03 (hall et accès)

Retour : [[Feuille de route]] · Décision : [[Décisions validées]] (D-69) · Essai précédent : [[Hall - Essai visuel S01 et audit]] · Tests : [[Registre des tests]] · Archives : [[ServerStorage, archives et retour arrière]].

> [!important] Point de reprise au 15/12/2026
> - **Section 03 réalisée et sauvegardée** : version **460** (finale), version **458** (intermédiaire). ~~**En attente de la validation visuelle du propriétaire.**~~ **Validée (D-70)** ; suite : [[Hall - Section 03 bis (finitions et identité)]].
> - Points de retour conservés : **448** (hall intact) et **451** (essai S01 seul).
> - Retour en arrière sans rouvrir de version : module `ServerStorage.HallS03_Bascule` (§ 3).
> - **Ne pas commencer** la table de bluff ni les sections 04 à 13 avant l'accord du propriétaire.
> - Non modifiés : économie, profils, jeux, Aile Prestige intérieure, Arena Royale, règles d'accès, `Lighting`. Aucun script du jeu modifié (seul ajout : le module de bascule, qui ne s'exécute que sur appel).
> - Les 50 scripts `GeneratedLayout` et les archives existantes sont **conservés**.
> - État de Studio à la sauvegarde : `ModeTestStudio` **désactivé**, `Workspace.AzureNetworkTest` absent, éclairage d'origine du mode Edit, `B.etat()` = `section03`.

## 1. Sécurisation ✅

- **Isolation vérifiée avant chaque Play** (deux sessions) : `ModeTestStudioEtat:Invoke("etat")` ne renvoie que la clé du profil en mémoire, marqué, à 50 000 Crédits de test et niveau 60. Aucun appel vers le vrai profil.
- **Incident du premier essai S01** (vrai profil chargé), vérifié en lecture seule dans les versions du DataStore :
  - **une seule écriture automatique**, le 15/12/2026 à 11:56:51 (UTC) ;
  - changements : compteurs mineurs seulement (missions 20 801 → 20 802, quêtes, zone « Hall » marquée visitée, temps actif + 15) ;
  - Crédits, XP et niveau **inchangés** ; aucun verrou de session resté ouvert ;
  - durée réelle : environ **1 min 25 s** (et non « environ 3 minutes » comme noté d'abord).
  - Le profil n'a **pas été modifié** par Claude, ni pendant l'incident ni pendant la vérification.

## 2. Ce qui a été fait

Tous les ajouts sont dans `Workspace.GrandCasino.HallS03` (2 086 pièces, 3 lumières étiquetées `LumiereCasino`). Les objets existants retouchés (**2 316**) portent l'attribut `S03_Orig` (valeurs d'origine en JSON). Une matière nouvelle : `MaterialService.HallS03.CasinoMarbreSombre` (le marbre sombre validé en S01).

### Lot 1 — Circulation
- Les 8 volées passent dans les deux sens. Défaut trouvé et corrigé : les volées **3_N et 3_S** étaient bloquées par une `PaliersEscaliers.BarriereInvisible` (barrière recalée, original archivé).
- 3 compléments invisibles (`Circulation.ComplementGC_*`) bouchent des interstices de garde-corps aux départs de volées 1_N, 2_E et 3_N.
- Règles d'accès (`Zones`, `BarriereZone`) **non modifiées**.

### Lot 2 — Plafonds, éclairage et marbre sombre
- **Faux plafond orange du hall supprimé visuellement** : `RezDeChausseeNeon.FauxPlafond` (12) en Plaster brun profond (78,68,58).
- **Carrés néon bleus** : les 536 `CaissonLumiere` passent en blanc chaud tamisé (132,118,96), les 536 `CaissonCadre` en laiton (140,108,66). Les néons des machines et des arcades sont **inchangés**.
- Plafond architecturé : `PlafondRDC` = 156 moulures de caisson, 156 losanges en laiton, 4 corniches ivoire, 4 filets en laiton.
- **Marbre sombre généralisé** aux 20 dalles des niveaux 1 à 5 vues de l'atrium (`Planchers.Dalle1E` … `Dalle5S`) et aux 8 sous-faces d'escalier.
- Lustres du rez-de-chaussée : anneaux brun laiton (86,66,44), ampoules ambrées, lumières à 0,8.
- Calibrage final fait en Play à la qualité 3 (téléphone) et 10 : la première teinte du faux plafond était surexposée, assombrie en trois passes.

### Lot 3 — Balcons et escaliers
- Balcons des **4 niveaux** harmonisés : 33 `VerreBalcon` en verre neutre (196,204,208, transparence 0,82), 33 `LisseOr` en laiton brossé, 158 `PoteauOr` en métal sombre (36,31,29) ; **collisions conservées**.
- Ajouts sans collision : 665 balustres fins, 23 lisses basses, 27 filets de tranche en laiton, 158 losanges Art déco sur les poteaux.
- 47 balustres et lisses basses **ajoutés par Claude** devant les portes d'ascenseur des étages ont été retirés (ils masquaient les portes).
- Escaliers : `BarriereInterieure` grises rendues invisibles (collision conservée), 16 `VerrePente` en verre neutre, 16 mains courantes en laiton, 40 poteaux sombres ; 160 marches en marbre crème (214,204,188) ; 160 nez de marche en néon ambré doux (éclairage discret) ; ajouts : 160 contremarches, 16 seuils en laiton, 16 lisses basses en pente.

### Lot 4 — Ascenseurs et paliers
- Cadres existants (montants, linteaux, poteaux, enseignes) en laiton ; parois en verre neutre ; vantaux en laiton satiné avec **motif d'éventail Art déco** (20 SurfaceGui, rattachés aux vantaux).
- Ajouts par palier (2 × 5) : pilastres et linteau en marbre sombre, gradins, filets et bandes en laiton, **numéro d'étage architectural** et nom de la zone (RDC « MAIN HALL », 1 « ARCADE », 2 « HIGH ROLLER », 3 « DIAMOND CLUB », 4 « VIP LOUNGE »).
- Identité par étage : boutons et accent d'étage d'une couleur propre (ivoire, rubis, émeraude, bleu glacier, or), le reste commun.

### Lot 5 — Fontaine et lustre central
- Fontaine (339 objets retouchés, dossier complet copié avant modification) : or ramené à un laiton (156,122,76) ; pierre et statue moins claires ; eau plus profonde (bassin (58,112,118), fond (44,52,52)) ; jets avec une texture de fumée étirée, plus fins ; 2 émetteurs ajoutés (reflets sur l'urne, brume sur la vasque).
- **Lustre central à trois niveaux** (`HallS03.Lustre`, 146 pièces, 3 lumières) : couronnes, 36 éventails, 72 cristaux et un grand cristal, structure en laiton ; hauteur y 60,6 → 99,1, diamètre 23,7 : visible du hall et des 4 niveaux, sans toucher les balcons. L'ancien `LustreAtrium` (128 pièces) est rangé dans `ServerStorage.HallS03_Retires`.

### Lot 6 — Dallage, galerie, signalétique, accès à l'Aile
- `SolEventail` : 4 éventails crème dans l'anneau noir, sur les axes (136 pièces).
- `GalerieArches` : 2 piliers neufs (x ±36, z 58, avec collision) et 4 grandes arches Art déco (linteau, angles à gradins, éventail en laiton, ligne de néon chaud).
- `Signaletique` (bois sombre et laiton sur marbre sombre) :
  - **TablesOuvertes** (−13 ; 0 ; −36), attribut `EmplacementTablesOuvertes` : « Les parties en cours s'afficheront ici. / BIENTÔT » ; **aucune donnée inventée** ;
  - **Orientation** (13 ; 0 ; −36) : arcades et scène DJ, Aile Prestige, escaliers et ascenseurs, liste des niveaux ;
  - **RelaisAile** (−33,5 ; 0 ; 46) : « AILE PRESTIGE ↗ — Suivez les deux filets de laiton — ESPACE SOLO ».
- `AccesAile` :
  - **grande arche** « AILE PRESTIGE » (piliers x −118,4 et −103,6) ; ouverture de 12,8 pour une porte de 12 ;
  - porte de l'Aile et ancienne enseigne « PRESTIGE WING » **non modifiées** (l'enseigne est cachée derrière le couronnement) ;
  - **deux filets de laiton** au sol de l'entrée jusqu'aux piliers de l'arche, qu'ils remontent.

## 3. Retour en arrière ✅ testé

```lua
local B = require(game.ServerStorage.HallS03_Bascule)
B.etat()      -- "section03" ou "origine"
B.retirer()   -- remet les 2 316 objets à l'origine, range les ajouts dans ServerStorage
B.appliquer() -- remet la section 03
```
- Testé en Edit et en Play (côté serveur) : c'est ainsi que les mesures « avant » ont été prises.
- Copies avant modification : `ServerStorage.HallS03_Originaux` (103 objets ou dossiers, dont la fontaine entière). Objets retirés : `ServerStorage.HallS03_Retires`.
- Autres retours : versions **451** (essai S01) et **448** (hall intact).
- L'essai S01 (`HallEssai_S01`, module `HallEssai_S01_Bascule`) reste en place, sous la section 03.

## 4. Essais réels (Play, profil isolé) ✅

Détail dans [[Registre des tests]].
- **Escaliers** : 8 volées × 2 sens, 1,8 à 2,2 s chacune ; sauts latéraux à mi-volée bloqués partout, aucune chute.
- **Ascenseurs** : 10 trajets réels par le remote (Est et Ouest : 0→2, 2→4, 4→1, 1→3, 3→0), tous réussis ; chaque arrêt desservi ; retour vers la porte stoppé à x ±46,5, aucune chute.
- **Refus** (séance précédente) : distance, niveau invalide, ascenseur inconnu, joueur sans profil. **Refus VIP non observable en solo** (le propriétaire a tous les accès).
- **Parcours des filets** : entrée → arche de l'Aile, 8 étapes en 12,8 s.
- **Croisements** avec un second avatar serveur : escalier 0_E (distance minimale 2,4) et arche de l'Aile (2,1), les deux arrivent.
- **Contacts** : seul contact entre les arches et les `ChapiteauOr` existants (voulu).

## 5. Performances ✅ mesuré

Play client, écran limité à 60 images/s dans Studio. « Avant » = `B.retirer()` dans la même session. Rendu CPU / GPU en ms :

| Vue | Qualité | Avant | Après |
|---|---|---|---|
| Entrée | 1 | 8,00 / 1,22 | 8,20 / 1,34 |
| Entrée | 5 | 8,77 / 1,42 | 8,91 / 1,50 |
| Entrée | 10 | 9,49 / 2,33 | 9,69 / 2,38 |
| Atrium | 1 | 6,03 / 0,37 | 6,13 / 0,41 |
| Atrium | 5 | 6,06 / 0,49 | 6,11 / 0,52 |
| Atrium | 10 | 6,76 / 1,30 | 6,88 / 1,29 |
| Lustre | 1 | 6,93 / 0,50 | 6,94 / 0,52 |
| Lustre | 5 | 7,38 / 0,69 | 7,59 / 0,72 |
| Lustre | 10 | 8,21 / 1,75 | 8,21 / 1,89 |

- 60 images/s partout (image la plus longue ≈ 20 ms).
- Primitives : 73 996 → 76 001 (+2 005) ; instances : 154 150 → 156 832 ; mémoire : écart dans le bruit de mesure.
- La section 03 ajoute environ **2,8 %** des pièces de la place (75 370) et **3 lumières**.
- **Simulateur** : Galaxy A06 (qualités 3 et 10) et iPad 10ᵉ génération (qualité 5). Titres et flèches lisibles sur tablette ; petits textes lisibles de près seulement.
- ⚠️ **Non mesuré** : 60 à 80 joueurs réels, vrai téléphone, PC modeste.

## 6. Problèmes restants

| Réf. | Problème | Gravité |
|---|---|---|
| K-44 | Le garde-corps des balcons passe devant les portes d'ascenseur des niveaux 1 à 4 (antérieur à la section 03). Il protège de la cage vide : la cabine n'existe qu'au rez-de-chaussée, l'arrivée se fait par téléportation. Une cabine à chaque étage serait un changement structurel risqué : **documenté, non modifié** | Moyenne (cohérence) |
| K-45 | Les SurfaceGui des paliers d'étage ne s'affichent pas dans l'aperçu du mode Edit (en Play : correct) | Faible (outil) |
| K-46 | Les disques des lustres du rez-de-chaussée gardent un reflet jaune-orangé près de l'entrée | Faible |
| K-46 | Un palmier existant masque en partie l'inscription « AILE PRESTIGE » depuis l'allée ; l'inscription n'est pas visible du centre du hall (d'où le totem relais) | Faible |
| K-46 | La fontaine reste assez claire sous ses propres projecteurs | Faible |
| — | Panneau « Tables ouvertes » : emplacement seulement, à relier aux vraies tables à la section 13 | Prévu |

**Non vérifié :** refus VIP et circulation à plusieurs vrais joueurs (essai à deux comptes du propriétaire) ; vrai téléphone ; ressenti en mouvement continu.

## 7. Captures (`Tests/Hall/Section 03/`)

- `avant/` (version 451) et `apres/` (version 460) : 10 vues aux **mêmes positions** : entrée, fontaine, atrium vertical, lustre, balcons, escalier, ascenseur, galerie d'arcades, accès à l'Aile, vue d'étage.
- `comparatifs/` : les 10 vues côte à côte (`*_avant_apres.jpg`).
- Vues supplémentaires : `11_arches_galerie`, `12_allee_aile_prestige`, `13_palier_niveau2`, et téléphone et tablette (`mobile_*`, `tablette_*`).
- ⚠️ Les vues 03, 04, 05 et 10 ont été prises avant le dernier assombrissement du faux plafond (il y est peu visible) ; la vue 13 est antérieure au retrait des balustres devant les portes d'ascenseur.

## 8. Suite (sur accord seulement)
1. Validation visuelle du propriétaire, retouches éventuelles.
2. Essai à deux comptes du propriétaire : refus VIP, circulation à plusieurs.
3. Ensuite seulement : table de bluff, puis sections 04 à 13.
