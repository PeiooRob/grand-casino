---
type: feuille-de-route
statut: en-cours
maj: 2026-12-16
source: Studio (versions 464, 466, 471, 474, 480, 481 et 483, mesures, captures et essais en Play du 15/12/2026 sur Mac), message du propriétaire (section 03 bis, D-70 à D-74)
tags: [grand-casino, zone/casino, zone/hall, decor, identite-visuelle, statut/en-cours]
---

# Hall — Section 03 bis (finitions architecturales et identité visuelle)

Retour : [[Feuille de route]] · Décision : [[Décisions validées]] (D-70) · Section précédente : [[Hall - Section 03 (hall et accès)]] · Étude séparée : [[Ascenseurs - Étude cabines fonctionnelles]] · Tests : [[Registre des tests]] · Archives : [[ServerStorage, archives et retour arrière]].

> [!note] Suite (16/12/2026)
> Statues, mobilier, panneaux et ascenseurs J1 à J3 validés à la version 508 (D-79 : esthétique définitive, plus aucune modification architecturale ou décorative sans nécessité fonctionnelle). Le point de reprise est maintenant [[Ascenseurs - J1 à J4 (cabines collectives)]] (J4 et bilan de clôture des sections 03, 03 bis, du mobilier et des ascenseurs). Le texte ci-dessous est conservé comme historique.

> [!important] Point de reprise au 15/12/2026 (historique)
> - **Version 474 validée définitivement (D-73)** : point de retour avant mobilier. **Versions 480 et 481 (D-74)** : mobilier M1, M2, M3, M4 et M6 installé et testé (§ 8 bis), aucune assise accidentelle ; statues A et C ~~essayées en Play sans captures~~ essayées en Play, **captures faites** (§ 7, § 10 quater), rien d'installé ; plan des ascenseurs : [[Ascenseurs - Plan technique option C]], transmis en entier au propriétaire, **accord attendu** avant de toucher aux scripts.
> - **Version 483** : K-49 corrigé (B-75) ; captures des statues et du mobilier, mesures, essai à deux occupants simulé (§ 10 quater). Dernier point de retour ; la 474 reste le point de retour validé.
> - ~~**À faire dès que la vue 3D revient** : captures des statues en situation (entrée, fontaine, escaliers, étages), avant/après du mobilier, mesures de rendu (§ 11).~~ Fait (version 483). Reste la **validation visuelle des statues** par le propriétaire, et un vrai essai à deux clients sur le mobilier.
> - Retour en arrière, **dans cet ordre** : `HallMobilier_Bascule` (§ 8 bis) → `HallS03bis_Bascule` → `HallS03_Bascule` → `HallEssai_S01_Bascule`.
> - ~~**Version 474 (D-72, dernière)**~~ Version 474 (D-72) : K-48 corrigé (§ 4 ter), B-72 et B-73, totem à 23, **B-68 vérifié à l'image**, captures finales (`Tests/Hall/Section 03 bis/final_v474/`, page `comparatif-v474.html`). Balustres : **O1 validée** (rien ne change). ~~Validation définitive de la section 03 bis attendue.~~ ✅ Validée (D-73).
> - **Finitions réalisées** et sauvegardées : version **471** (compléments du Mac), version **466**, version **464** (intermédiaire). Base : version **460** (section 03 validée).
> - Version 471 (D-71) : **cage d'ascenseur habillée sur ses 4 faces** (§ 5 bis), **pilastres de départ et d'arrivée** des escaliers et **filets des paliers** (§ 4), calibrage des plafonniers (§ 3), correctifs B-70 (socle de cage) et B-71 (texte du totem).
> - ~~**Propositions en attente** de l'accord du propriétaire, rien d'installé : statues (§ 7), plan du mobilier (§ 8), cabines d'ascenseur fonctionnelles (note séparée).~~ *(périmé : statues, mobilier et cabines installés et validés, D-74 à D-80)* ~~optimisation des balustres (§ 9)~~ O1 validée (D-72).
> - ~~⚠️ **Aucune capture n'a pu être faite** : la vue 3D de Studio ne s'affiche plus (image blanche en Edit comme en Play, `RenderGPUFrameTime = 0`). Elle reprendra quand la fenêtre de Studio sera au premier plan. Les captures avant/après, les gros plans, les essais sur simulateur d'appareils et la calibration visuelle des teintes restent donc **à faire** (§ 11).~~ ✅ Le rendu fonctionne sur le Mac : **captures avant/après faites** (10 vues), gros plans et simulateur d'appareils (Galaxy A06, iPad) dans `Tests/Hall/Section 03 bis/` (§ 10 bis). Restent : statues en situation, mesures par la carte graphique (§ 11).
> - Retour en arrière : `ServerStorage.HallS03bis_Bascule` (§ 2), **avant** `HallS03_Bascule` puis `HallEssai_S01_Bascule`.
> - Non modifiés : économie, profils, jeux, règles d'accès, Aile Prestige intérieure, Arena Royale, `Lighting`, fonctionnement des ascenseurs. Aucun script du jeu modifié (seul ajout : le module de bascule ; aucun script touché en version 471).
> - **Ne pas commencer** les sections 04 à 13 ni la table de bluff.

## 1. Demande (D-70)

Finitions architecturales et identité visuelle du hall avant les jeux. Six lots :
- **réalisables directement** : plafonniers et éclairage, escaliers, portes d'ascenseur, végétation, signalétique ;
- **sur proposition d'abord** : statues, mobilier, transformation fonctionnelle des ascenseurs.

S'y ajoute une analyse d'optimisation (balustres). Formulation exacte : [[Décisions validées]] (D-70).

## 2. Sécurisation et retour en arrière ✅

- Module `ServerStorage.HallS03bis_Bascule` (export : `Scripts/ServerStorage/HallS03bis_Bascule.luau`). Il a la même interface que `HallS03_Bascule` : `etat`, `retirer`, `appliquer`, `modifier`, `retirerObjet`, `ajouterDans`.
- Dossiers associés :

  | Dossier | Contenu |
  |---|---|
  | `ServerStorage.HallS03bis_Originaux` | Copies des pièces modifiées (une copie par série) |
  | `ServerStorage.HallS03bis_Retires` | Objets retirés : anciens lustres, anciens palmiers |
  | `ServerStorage.HallS03bis_AjoutsInternes` | Repères des ajouts placés dans des objets existants |
  | `ServerStorage.HallS03bis_Modeles` | Gabarits réutilisables |
  | `ServerStorage.HallS03bis_Propositions` | Maquettes des statues, non installées |

- Attributs posés sur les pièces modifiées : `S03b_Orig`, `S03b_Val`, `S03b_ParentOrigine`, `S03b_Motif`, `S03b_AjoutDans`, `S03b_RemisEnPlace`.
- Nouveaux éléments : `Workspace.GrandCasino.HallS03bis` (attributs `Section = 03bis`, `VersionBase = 460`), avec les sous-dossiers `Plafonniers`, `Escaliers`, `Ascenseurs`, `Vegetation` et `Signaletique`.
- **Essai réel de la bascule** en Play (15/12/2026) : `retirer()` puis `etat() = origine`, puis `appliquer()` et `etat() = section03bis`. Les deux sens fonctionnent.
- Ordre de retour complet : **03 bis → 03 → S01**. Points de retour : versions 460, 451 et 448.

## 3. Plafonniers et éclairage ✅ (réalisé)

- **Nouvelle famille de luminaires** `PlafonnierGC`, dérivée du lustre central (couronne, éventails Art déco, verre étagé, cristaux, bandeau, cœur lumineux). Elle compte 5 pièces par plafonnier, grâce à des unions partagées.
  - 8 plafonniers posés aux 8 emplacements des anciens lustres circulaires, dont celui de l'entrée.
  - Accroche sous le plafond à y = 17,75 (hauteur vérifiée partout).
  - Une lumière chacun : PointLight de luminosité 0,7, portée 18, blanc chaud, étiquette `LumiereCasino`. Le nombre de lumières est inchangé (8 pour 8).
- **Retrait** de l'ancien dossier `RezDeChaussee.Lustres` (112 pièces, 8 lumières), rangé dans `HallS03bis_Retires`. Aucun script n'y fait référence (vérifié).
- **Derniers reflets orange et surfaces surexposées** (via `B.modifier`) :

  | Élément | Nombre | Avant | Après |
  |---|---|---|---|
  | `Plafonds.BandeauLumineux` (rez-de-chaussée) | 12 | Neon orange (200, 105, 40) | crème (176, 150, 116) |
  | `Plafonds.Nervure` | 12 | — | laiton (150, 116, 70), reflet 0,06 |
  | `RDC_ThemeMacao.Chemins.BorneLueur` | 38 | orange (255, 170, 70) | champagne (224, 200, 156) |
  | `RezDeChausseeNeon.PlafondCaissons.CaissonLumiere` | 156 | — | atténués (116, 104, 88) |
  | Caissons des plafonds des niveaux 1 à 4, vus depuis l'atrium | 760 | blancs chauds | **× 0,82** (même teinte, moins lumineuse) |

  ⚠️ Les 760 caissons des étages dépassent un peu le rez-de-chaussée. Ils sont **vus depuis le hall** à travers l'atrium. Leur couleur d'origine était un blanc chaud dans tous les cas, sans couleur de zone : seule l'intensité baisse. Retour possible par la bascule.
- Laissés volontairement : le bronze des podiums et les flammes de la cheminée.
- **Calibrage des plafonniers (version 471)** : en Play, les 8 `PlafonnierGC` paraissaient surexposés (verre presque blanc). Valeurs essayées côté client, comparées à l'image, puis appliquées en Edit aux 8 plafonniers et au gabarit (attribut `Calibrage`) :

  | Pièce | Avant | Après |
  |---|---|---|
  | `Verre` | (236, 226, 206), transparence 0,35 | (200, 182, 150), transparence 0,45 |
  | `Coeur` (Neon) | (196, 168, 128) | (150, 124, 90) |
  | `Bandeau` (Neon) | (184, 152, 112) | (150, 122, 86) |

  La PointLight est inchangée (0,7 ; 18). Gros plans : `gros_plans/plafonnier-avant-calibrage.jpg`, `plafonnier-calibre.jpg` (Play) et `plafonnier-calibre-edit.jpg`.
- 💡 Le plafonnier `PlafonnierGC_8`, en (0 ; 16,6 ; 60), cache en partie le titre « DJ GRAND CASINO » vu depuis la fontaine. L'ancien lustre faisait de même. Rien n'est changé.

## 4. Escaliers ✅ (réalisé)

- Les flancs des 8 volées sont habillés de **panneaux continus** (`Limon`, marbre sombre, 0,3 d'épaisseur), avec **filets de laiton** en haut et en bas, une ligne médiane et 4 losanges par flanc.
- Cela fait 32 pièces, issues de 2 gabarits (`FlancEscalier_Modeles`).
- Les panneaux sont posés à partir de la sous-face de chaque volée (même géométrie pour les 8) et **raccourcis à l'arrivée** pour rejoindre les balcons. Les dimensions des escaliers sont inchangées.
- Toutes les pièces ajoutées sont **sans collision** : rien ne change pour les déplacements. Contacts mesurés : simple affleurement (≈ 0,05) avec les poteaux et lisses des balcons.
- ~~⚠️ Départs, arrivées et jonctions avec les balcons : non retravaillés au-delà de cet habillage, faute de contrôle visuel. À reprendre après les captures.~~
- **Départs et arrivées (version 471)** : 24 pilastres `PilastreGC` dans `HallS03bis.Escaliers.Pilastres` (gabarit dans `HallS03bis_Modeles.FlancEscalier_Modeles`).
  - Composition : fût en marbre sombre (0,9 × 3,87 × 0,9) et une union de laiton (base, chapiteau à redans, pointe en losange, 4 rainures). Hauteur 4,4.
  - Par volée : `Depart_Int`, `Depart_Ext` et `Arrivee_Int`.
  - `Depart_Int` englobe le `PoteauOr` existant (attribut `EnglobePoteau`) ; il est sans collision, le poteau restant l'obstacle réel. `Depart_Ext` est solide. `Arrivee_Int` est sans collision.
  - Recalage après les captures : l'extrémité basse des limons dépassait de 0,06 à 0,5 stud devant les pilastres. Les 16 pilastres de départ sont posés à 0,35 stud derrière l'extrémité du limon. Contrôle géométrique : **aucun coin** de limon, de filet ni de poteau ne dépasse du fût (dépassement maximal 0,000).
  - Volées 1_N et 1_S : le pilastre extérieur englobe aussi le `Balcons.PoteauOr` voisin (−37 ; 22 ; ±45,5) (attribut `EnglobePoteauBalcon`), au lieu de le laisser collé à 0,04 stud.
  - L'ancienne position de chaque pilastre déplacé est notée dans l'attribut `S03b_PivotAvant`.
- **Jonctions avec les balcons** : 7 unions `FiletPalier` (`HallS03bis.Escaliers.FiletsPaliers`), filets de laiton en haut et en bas des 7 paliers `RezDeChausseeNeon.PaliersEscaliers.Palier`, sans collision.
- ~~💡 Petit défaut restant à l'arrivée (gros plan `arrivee-escalier.jpg`) : un éclat de marche blanche et une pièce sombre (sans doute `LisseBassePente`) dépassent près du pilastre d'arrivée. Mineur, non corrigé.~~ ✅ Corrigé en version 474 (§ 4 ter).

## 4 ter. Corrections avant la validation définitive ✅ (version 474, D-72)

Toutes faites par `HallS03bis_Bascule.modifier` (valeurs d'origine dans `S03b_Orig`) ou dans des dossiers de `HallS03bis` : la bascule les retire aussi.

- **K-48 (a), arrivées d'escalier** :
  - les 4 `HallS03.Escaliers.Escalier_{0_E,0_W,2_E,2_W}.LisseBassePente` intérieures dépassaient de 1,46 stud derrière le pilastre d'arrivée : raccourcies de 1,67, extrémité au centre du pilastre ;
  - 16 joues `HallS03bis.Escaliers.JouesArrivee.JoueArrivee_<id>_Int/_Ext` (marbre sombre `CasinoMarbreSombre` comme le limon, 0,28 d'épaisseur, de l'angle haut du limon jusqu'à 0,45 derrière le pilastre, 2 studs de haut) : elles couvrent l'éclat de marche blanche et le coin sombre de la sous-face. Sans collision, sans requête, sans contact ni ombre.
  - Côté extérieur : caché sous la dalle du niveau 1, rien de visible.
- **K-48 (b), titre du DJ** : il n'était pas masqué par `PlafonnierGC_8` mais par la **boule disco** `DJ.Scene.BouleDisco` (4 × 4 × 4 en (0 ; 13 ; 69)). Boule remontée en (0 ; 15,8 ; 69), chaîne `ChaineBoule` raccourcie (0,2 × 0,6 × 0,2 en (0 ; 18,1 ; 69)). Seul `ClientDJ` (ligne 57) change sa couleur : fonctionnement inchangé.
- **B-72** : sur les volées 1_N, 1_S, 3_N et 3_S, les 8 `LisseBassePente` étaient des cubes de 0,45 stud (défaut de pose de la section 03). Rétablies le long de la volée : 39,52 à l'intérieur, 22 à l'extérieur.
- **B-73** : le pied des 8 `GardeCorpsPente.VerrePente` dépassait de 0,13 à 0,14 devant les pilastres `Depart_Int` (petit bloc sombre) : vitres raccourcies de 0,19. `PoteauOr` et barrières invisibles inchangés.
- **Totem « Orientation »** : titres ramenés de 25 à **23** (en Play, « AILE PRESTIGE » touchait encore le cadre).
- Bilan : `HallS03bis` 286 pièces (+16) et 8 lumières (inchangé) ; 1 085 objets portent `S03b_Orig` (+22).

## 5. Portes d'ascenseur ✅ (réalisé, fonctionnement inchangé)

- **20 cadres de vantail** (`CadreVantail`) : montants et traverses en laiton, plinthe, traverse médiane.
- **20 pilastres cannelés** : 3 cannelures bronze, base et chapiteau en laiton.
- **10 éventails de linteau** Art déco, centrés sur les linteaux en marbre de la section 03.
- Total : 50 pièces, gabarit `Ascenseur_Modeles`. Les vantaux, leurs mouvements et le script `AscenseursTeleport` ne sont **pas modifiés**.
- **Défaut corrigé (B-68)** : les 10 motifs d'éventail posés en section 03 sur les vantaux de l'ascenseur ouest étaient tournés vers l'intérieur de la cabine. Ils regardent désormais le palier.

## 5 bis. Cage d'ascenseur habillée sur ses quatre faces ✅ (version 471, D-71, décor seulement)

Demande : « j'aimerais que l'ascenseur fasse le tour pas seulement une façade ». Choix du propriétaire : les 4 faces de la cage, sans toucher au fonctionnement.

- `HallS03bis.Ascenseurs.Cage_Est` (centre (41 ; 0 ; −25)) et `Cage_Ouest` (copie tournée de 180° autour de (−41 ; 0 ; −25)). Chacune compte 3 unions :

  | Union | Formes réunies | Contenu | Collision |
  |---|---|---|---|
  | `CageLaiton` | 86 | socle de laiton, filets, losanges, meneaux, traverses, éventails | non |
  | `CageMarbre` | 23 | bagues d'étage (y = 20 × niveau) et couronnement à redans (y 94,6 à 99,8 ; face avant limitée à 98,35 à cause de `Dalle5E`) | non |
  | `CageSocle` | 3 | socle de marbre (8,45 × 1,4 × 9,7) | ~~oui~~ non depuis B-70 |

- **B-70 (corrigé)** : le socle solide faisait monter l'avatar de 0,3 à 0,45 stud quand il marchait contre. Le socle est désormais sans collision et 3 **parois invisibles** (`ParoisSocle` : arrière, nord, sud ; 0,2 × 4 de haut) suivent ses faces extérieures. La face avant, côté portes, reste libre. Essai à pied : plus aucune montée (écart de Y ≤ 0,02).
- Les vitres, les portes, les cabines et le script `AscenseursTeleport` ne sont pas modifiés.
- Coût : 6 unions et 6 parois invisibles pour les deux cages.

## 6. Végétation et signalétique ✅ (réalisé)

### Végétation
- **2 gabarits de palmier** `PalmierGC_A` et `PalmierGC_B` : tronc en 7 segments courbés avec bagues, 9 palmes de 3 segments en deux verts, jardinière en marbre sombre avec bague de laiton.
- **15 palmiers** posés : orientation et taille (0,94 à 1,06) variées. Ils remplacent **107 objets** des anciens palmiers géométriques, rangés dans `HallS03bis_Retires`.
- **Arche de l'Aile Prestige dégagée** : le palmier qui la masquait, en (−112 ; 80), est déplacé en (88 ; 93), un emplacement libre qui rééquilibre l'est et l'ouest.
- Le palmier prévu en (99 ; −80) chevauchait une colonne : il est posé en (103,5 ; −80).
- **Défaut trouvé en Play et corrigé (B-69)** : les jardinières ne dépassent que de 1,2 stud. L'avatar montait dessus et traversait les palmiers. Un **cylindre de collision invisible** (`CollisionPalmier`, 3,2 × 6 studs) est ajouté à chaque palmier et aux 2 gabarits, sans aucun contact gênant (vérifié). ~~⚠️ L'essai à pied **après** cette correction reste à refaire.~~ ✅ Essai à pied fait (version 471) : l'avatar est arrêté par la jardinière (51,8 ; −79,6) à z −77,4, sans monter (Y de 4,03 à 4,05). Autour du palmier (−112 ; 50), il glisse sans monter.

### Signalétique et identité
- **Kit `IdentiteGC`** (`HallS03bis_Modeles`) :
  - **monogramme GC original** : losanges de laiton imbriqués, G or et C champagne, rayons et barre ;
  - **6 pictogrammes** dessinés en cadres, sans glyphe : arcade, couronne, escalier, ascenseur, cartes, podium ;
  - **4 flèches**.
- **3 totems de la section 03 refaits** : l'ancienne interface est désactivée (et non supprimée) et une nouvelle interface `IdentiteGC` est ajoutée. Chaque totem a un en-tête avec le monogramme et des filets de laiton, puis une hiérarchie titre → sous-titre → étages.
- **2 nouveaux totems au pied des escaliers** (`TotemEscalier_E` et `_O`), en double face : « NIVEAU 1 · ARCADE · puis niveaux 2 à 4 ».
- **Cohérence de la langue** : noms officiels des zones en anglais (noms propres de `CasinoConfig.ZONES`), tout le reste en français avec accents.
  - 68 enseignes du niveau 1 corrigées, par exemple « ALLEE DU TRESOR - PUISSANCE 4 » → « ALLÉE DU TRÉSOR · PUISSANCE 4 ».
  - « RÉCEPTION » ; « HIGH ROLLER » → « HIGH ROLLER LOUNGE » ;
  - « POKER - VIP » → « CARTES · VIP LOUNGE ». Aucun poker n'existe, et le mot évoque le pari.
- ~~⚠️ **Lisibilité à hauteur d'avatar, à distance et sur téléphone : non vérifiée** (pas de rendu).~~ Lisibilité vérifiée en Play (version 471, § 10 bis) : à hauteur d'avatar, depuis l'entrée, sur Galaxy A06 et sur iPad.
- **B-71 (corrigé)** : sur le totem « Orientation », le titre « AILE PRESTIGE » touchait le cadre à droite (texte de 200 pixels pour une étiquette de 200). Les trois titres (ARCADES, AILE PRESTIGE, ESCALIERS) passent de 27 à 25 pixels (attribut `S03b_TextSizeAvant`) : 194 pixels pour 200. Gros plan : `gros_plans/totem-orientation-corrige-edit.jpg`.

## 7. Statues : trois propositions 💡 (rien n'est installé)

> [!note] Choix du propriétaire (D-74)
> **Deux Gardiens A côté entrée, deux Stratèges C côté scène.** Installation définitive **seulement après sa validation visuelle** des maquettes en situation.
> - ✅ Essai temporaire en Play (15/12/2026) : `Statues` mises de côté ; `Statue_A_Gardien` en (±22 ; 0 ; −22), face −Z (vers l'entrée) ; `Statue_C_Stratege` en (±22 ; 0 ; 22), tournées de 180° (face à la scène). Aucun contact gênant, socles (5,6) hors de la fontaine. Rien n'est enregistré : l'Edit est revenu à l'état d'origine.
> - ~~⚠️ **Aucune capture** : vue 3D blanche (K-47). À refaire au retour du rendu, avec les vues : entrée (0 ; 6 ; −96) → (0 ; 9 ; 0), fontaine (20 ; 8 ; −26) → (0 ; 6 ; 2), escaliers, balcons des étages.~~ ✅ Captures faites (§ 10 quater) : `Tests/Hall/D-74 statues et mobilier/statues/`. **Orientation des Stratèges à choisir** : face à l'entrée (`apres/`) ou face à la scène (`variante_C_face_scene/`).
> - Maquettes : pivot en (0 ; 0 ; 0), base à y = 0, face avant −Z (plaque GC).

Les 4 statues actuelles sont en (±22 ; ±22). Ce sont des formes simples en marbre gris, coiffées d'un **cube en néon bordeaux** (la « couronne »).

Les trois maquettes sont rangées dans `ServerStorage.HallS03bis_Propositions.Statues`. Elles ont en commun :
- une silhouette d'avatar Roblox reconnaissable (tête cylindrique, torse et membres en blocs) ;
- un **marbre clair** (232, 226, 214) aux veines discrètes, avec des incrustations en laiton (ceinture, diadème, filets) ;
- **un socle Art déco** à redans, avec une plaque au **monogramme GC** sur la face avant. Le socle seul est solide.

| Maquette | Idée | Élément sculpté qui remplace le cube en néon | Pièces | Hauteur |
|---|---|---|---|---|
| **A, le Gardien** | Debout, bras croisés, longue robe cannelée à trois redans | **Couronne rayonnante** en laiton (disque et 9 rayons) derrière la tête | 50 | ≈ 13,9 |
| **B, le Porteur de flambeau** | Debout, en marche, cape plissée, bras levé | **Flambeau** : coupe et flamme sculptées en laiton, sans lumière | 36 | ≈ 17 |
| **C, le Stratège** | Assis, main au menton (réflexion) | **Globe de laiton** à méridiens, tenu sur le genou | 32 | ≈ 13,1 |

- L'atrium est ouvert jusqu'à la verrière (y = 100) : aucune contrainte de hauteur.
- Après le choix, les pièces d'une statue pourront être réunies en 3 ou 4 unions (marbre, laiton, socle) et réutilisées pour les 4 emplacements. On passerait de 28 pièces aujourd'hui à environ 16 au total.
- Variante possible : un personnage différent par emplacement (A, B, C et un quatrième), sur le thème des qualités récompensées par le casino (habileté, réflexion, prestige, accueil).
- ⚠️ **Captures en situation à faire** dès que le rendu revient (procédure au § 11). Aucune image n'est encore disponible.

## 8. Mobilier : plan d'implantation ✅ M1, M2, M3, M4, M6 validés et installés (D-74, § 8 bis) ; M5 reporté à la boutique

Plan : `Tests/Hall/Section 03 bis/propositions/plan-mobilier-rdc.png`. Il est tiré d'une carte d'occupation relevée dans Studio (cases de 2 studs, objets entre 0,8 et 6 studs de haut).

**Existant :** 6 petits salons en (±76 ; −30 / 0 / 30) : 12 fauteuils, 6 tables, 2 tapis, 6 lampadaires.

| Code | Proposition | Emplacement |
|---|---|---|
| M1 | Rénover les 6 salons existants : fauteuils Art déco en velours, tables basses en marbre et laiton | Même emprise |
| M2 | 4 banquettes en velours (12 × 3) sous les rideaux | Murs est et ouest, z de ±18 à ±31 |
| M3 | 2 consoles murales avec vase et monogramme | Murs est et ouest, z ≈ 0 |
| M4 | Attente de la réception : banquette murale et guéridon | Est de la réception (x 112 à 116,5 ; z −72 à −58) |
| M5 | Attente de la boutique : 2 fauteuils et une table basse | x −90 à −70 ; z −50 à −46 |
| M6 | 2 vases monumentaux sur socle, de part et d'autre de l'entrée | (±19 ; −86) |

**Circulations gardées libres :**

| Code | Passage | Largeur |
|---|---|---|
| C1 | Entrée → fontaine | 28 studs |
| C2 | Anneau de la fontaine | — |
| C3 | Fontaine → scène DJ | 40 studs |
| C4 | Allées est et ouest | 12 studs |
| C5 | Galerie des bornes (file d'attente) | 12 studs |
| C6 | Accès à l'arche de l'Aile | — |
| C7 | Accès Neon District | — |

**Réserve R1 :** bande libre de 88 × 10 studs au nord des escaliers, gardée pour les futurs jeux ou des animations.

**Capacité :** surface libre au sol mesurée avant les propositions : ≈ 35 700 studs², soit ≈ 450 studs² par joueur à 80 joueurs. Les propositions occupent environ 300 studs² (moins de 1 %). 💡 Estimation de surface, pas un essai à 80 joueurs.

## 8 bis. Mobilier installé (D-74, versions 480 et 481) ✅

Consigne : « velours bordeaux profond, laiton brossé, marbre noir et finitions Art déco » ; sièges « réellement utilisables », adaptés aux tailles d'avatars, **sans assise accidentelle** ; passages, apparitions et futures zones de jeu préservés.

**Teintes** : velours Fabric (96, 20, 36), côtes (70, 12, 26) ; laiton Metal (150, 116, 70), réflectance 0,08 ; marbre noir `CasinoMarbreSombre` (46, 41, 40) ; crème Marble (232, 226, 214).

**Gabarits** (`ServerStorage.HallMobilier_Modeles`) :

| Gabarit | Pièces | Détails |
|---|---|---|
| `Canape_M1` | 6 | 9,8 × 3,4, dossier 4,3, traversins, capitonnage en côtes, assise à 1,8, 3 places |
| `Banquette_M2` | 7 | 12 × 3, dossier 4,1, 4 places |
| `Banquette_M4` | 6 | 10 × 3, 3 places |
| `Table_M1` | 2 | plateau en marbre Ø 5,2 à 3,0 (garde les vases et livres de `HallFinition`) |
| `Gueridon_M4` | 3 | marbre, laiton, vase |
| `Console_M3` | 4 | 6 × 1,6, dessus à 3,2, deux vases crème, médaillon au monogramme GC |
| `Vase_M6` | 5 | socle à redans cannelé, vase noir à bagues de laiton, palmes stylisées ; ≈ 10,2 de haut |

**Pose** (`Workspace.GrandCasino.HallMobilier`, 84 pièces, 55 places, aucune lumière ; +61 pièces nettes) :

| Dossier | Contenu |
|---|---|
| `M1_Salons` | 6 salons en (±76 ; −30 / 0 / 30) : 2 canapés face à face (z ± 7) et une table |
| `M2_Banquettes` | 4 banquettes sous les rideaux, (±116,1 ; ±25) |
| `M3_Consoles` | `Console_E` (116,8 ; −5), décalée car l'ouverture vers Neon District va de z 2 à 18 ; `Console_O` (−116,8 ; 0) |
| `M4_Reception` | banquette (116,1 ; −66) et guéridon (115,6 ; −58,8) |
| `M6_Vases` | (±19 ; −86), de part et d'autre de l'entrée |

**Retiré** : les 78 pièces des anciens salons (assises, dossiers, accoudoirs, pieds, plateaux) sont rangées dans `ServerStorage.HallMobilier_Retires` (attributs `ParentOrigine`, `NomOrigine`). Pots, feuillages, tapis, lampadaires, vases et livres de `HallFinition` restent en place.

**Physique** : `CanTouch = false` partout ; collisions seulement sur socles, velours, marbre et assises ; laiton, vases et feuillage sans collision ni requête.

**Sièges** :
- `Seat` sans contact : passer à côté ou marcher dessus ne fait pas asseoir ;
- une invite « S'asseoir » par place (Attachment `PointInvite` au bord avant de l'assise, distance 6, sans maintien), créée par `ServerScriptService.SiegesHall` ; le serveur vérifie la place libre, l'avatar vivant, non assis et à 9 studs au plus, avec une limite de 0,6 s ; on se relève en sautant ;
- `StarterPlayerScripts.SiegesHallClient` n'active l'invite que **devant** l'assise, place libre et joueur debout (B-74).

**Retour en arrière** : `require(game.ServerStorage.HallMobilier_Bascule:Clone())` ; `etat()` (`mobilier`, `origine`), `retirer()` (range `HallMobilier` dans `ServerStorage.HallMobilier_Stock` et remet les anciennes pièces), `appliquer()`. À retirer **avant** les bascules du hall. Testé en Play dans les deux sens.

**Essais** : voir [[Registre des tests]] (D-74). Réserve R1 et circulations C1 à C7 libres ; points d'apparition intacts (z ≤ −125).

## 9. Balustres : analyse d'optimisation ✅ O1 validée (D-72, rien n'est modifié)

Mesures du 15/12/2026 :
- `HallS03.Balcons.Balustres` : **665 Parts identiques** (bloc 0,16 × 3,17 × 0,16, SmoothPlastic sombre), réparties ainsi : niveau 1 : 141, niveau 2 : 174, niveau 3 : 168, niveau 4 : 182.
- Toutes sont **sans collision**, sans ombre et sans requête ni contact : la sécurité vient des lisses et du verre.
- 61 autres balustres dans `HallEssai_S01.Balcon`.
- Elles représentent **0,9 %** des 75 248 pièces du Workspace (`StreamingEnabled` actif).

| Option | Gain | Risques |
|---|---|---|
| **O1. Garder tel quel (recommandé)** | — | Aucun. Les pièces identiques (même forme, même matière) sont déjà dessinées par lots : coût de rendu faible, aucun coût physique |
| O2. Une union par côté de balcon (≈ 16 unions) | −650 objets | Chaque union devient un maillage unique : on perd le dessin par lots, d'où un gain de rendu nul ou négatif. Opération lourde à refaire en cas de retouche |
| O3. Un module de 10 balustres réuni en une union, cloné (maillage partagé) | ≈ −600 objets, rendu identique | Nécessite un pas régulier : les extrémités irrégulières restent en pièces seules. Gain réel faible (mémoire et chargement) |
| O4. Remplacer par une texture sur panneau | Fort | **Dégrade le rendu** en vue rasante. Écarté |

**Recommandation :** O1 tant qu'aucune mesure ne montre de surcoût. O3 seulement si une mesure sur téléphone le justifie.

✅ **Décision (D-72)** : « Je valide O1 pour les balustres. » Les 665 balustres restent telles quelles.

## 10. Essais réels en Play (15/12/2026, version 464 + corrections) ✅

- **Isolation vérifiée avant le lancement** : `ModeTestStudioEtat:Invoke("etat")` ne contient que la clé `J_12009691821`, `marque = true`, 50 000 Crédits de test, niveau 60. `ModeTestStudio` est activé pour l'essai seulement, puis désactivé avant la sauvegarde.
- **Escaliers 0_E et 0_W** : montée et descente à pied, 2,2 à 2,3 s. Sauts latéraux à mi-volée des deux côtés : l'avatar reste sur la volée (x entre 34 et 44), aucune chute.
- **Ascenseurs** : Est et Ouest, enchaînement 0 → 2 → 4 → 1 → 3 → 0. Les 10 trajets arrivent au bon palier (±50 ; niveau × 20 + 4 ; −25).
- **Recherche de chemin** (serveur, rayon 1,5) : 11 trajets sur 13 réussis, détours de 1 à 24 %. Ils mènent à l'arche de l'Aile, aux abords du palmier déplacé, à la réception, à Neon, aux ascenseurs, à la boutique, aux deux coins sud et à la scène.
  - Le pied des escaliers ressort « sans chemin » : c'est la limite déjà connue avec les barrières d'accès. La vraie marche passe (voir plus haut).
- **Marche au contact** :
  - totem d'escalier : bloque bien ;
  - jardinières : **traversées**, d'où la correction B-69 (à refaire à pied).
  - L'obstacle trouvé dans l'allée ouest est le **piano existant** (`RezDeChausseeDeco.PianoCorps`, en (−104 ; 0)), sans lien avec la section 03 bis.
- **Mesures** (fenêtre de Studio en arrière-plan, rendu de la carte graphique à 0, cadence limitée à 15 images/s : **seules les comparaisons ont un sens**) :

| État | Pièces côté client | Primitives | Rendu processeur | Lumières actives | Mémoire |
|---|---|---|---|---|---|
| Section 03 (bascule retirée) | 75 526 | 75 954 | 2,27 à 2,41 ms | 39 | 4 247 Mo |
| Section 03 bis | 75 451 (−75) | 75 879 | 2,20 à 2,26 ms | 39 | 4 213 Mo |

Depuis, +15 cylindres de collision invisibles ont été ajoutés : bilan net ≈ −60 pièces.

## 10 bis. Captures et essais du 15/12/2026 sur Mac (version 466, puis 471) ✅

- **Rendu disponible** sur le Mac (pas d'image blanche, K-47 non rencontré). Studio restait en arrière-plan : 15 images/s et `RenderGPUFrameTime = 0`. Les mesures restent donc **comparatives**.
- **Isolation vérifiée avant chaque Play** : `ModeTestStudioEtat:Invoke("etat")` ne contient que la clé `J_12009691821` (profil marqué, 50 000 Crédits de test, prestige 2, niveau 60). `ModeTestStudio` est activé pendant l'essai seulement, puis désactivé avant la sauvegarde.
- **Avant/après** : en Play, sur le serveur, `HallS03bis_Bascule.retirer()` (1 063 objets, 108 retraits remis), captures, puis `appliquer()`. Caméra fixe côté client, interface et avatar masqués. Champ de vision 70. Fichiers : `Tests/Hall/Section 03 bis/avant/` et `apres/`. ⚠️ Les vues « après » précèdent les corrections du § 3 (calibrage), du § 4 (recalage) et de B-71 ; trois gros plans pris en Edit montrent l'état final.

  | Vue | Caméra → cible |
  |---|---|
  | 01 entrée | (0, 6, −96) → (0, 9, 0) |
  | 02 fontaine | (20, 8, −26) → (0, 6, 2) |
  | 03 atrium vertical | (−6, 3, −28) → (0, 60, 12) |
  | 04 lustre | (−28, 42, −34) → (0, 78, 0) |
  | 05 balcons | (−34, 28, −40) → (30, 40, 30) |
  | 06 escalier | (27, 6, −18) → (40, 5, −4) |
  | 07 cage d'ascenseur | (−5, 50, 10) → (41, 40, −25) |
  | 08 galerie des arcades | (0, 7, 22) → (0, 9, 70) |
  | 09 accès à l'Aile | (−104, 7, 66) → (−111, 9, 96) |
  | 10 vue d'étage | (−30, 47, 40) → (30, 40, −30) |

  Les cadrages 02 et 06 diffèrent de ceux de la section 03 : les anciens étaient bouchés par le totem et par un socle.
- **Gros plans** (`gros_plans/`, champ de vision 60) : plafonnier avant et après calibrage, pilastre de départ avant et après recalage, porte d'ascenseur, couronnement de la cage, palmier et jardinière, totem et monogramme (avant et après B-71), arrivée d'escalier.
- **Simulateur d'appareils** (`ecrans/`, Play côté client), paysage :

  | Appareil | Fenêtre | Constat |
  |---|---|---|
  | Samsung Galaxy A06 (800 × 360) | 705 × 338 | Totem à 11 studs : titres lisibles, sous-titres petits mais lisibles. Entrée : enseignes « BIENVENUE AU GRAND CASINO » et « ARCADE · CARTES · VIP LOUNGE » lisibles, classements latéraux coupés par le cadrage large |
  | iPad 10e génération (1180 × 820) | 1179 × 819 | Entrée : enseignes et classements lisibles, totems lisibles seulement de près |

  Le simulateur est revenu à l'affichage par défaut (`StopSimulationAsync`). ⚠️ Simulation dans Studio, **pas un vrai téléphone**.
- **Mesures** (comparatives, Play) :

  | Vue | Rendu processeur avant → après | Primitives | Instances | Mémoire |
  |---|---|---|---|---|
  | Entrée | 12,15 → 11,96 ms | 75 954 → 75 955 | 155 882 → 156 240 | 5 478 → 5 447 Mo |
  | Étage | 9,73 → 10,28 ms | — | — | — |
  | Cage | 9,14 → 9,32 ms | — | — | — |

  Écarts dans le bruit de mesure ; +358 instances (avant les 6 parois invisibles).
- **Déplacements** (vraie marche, `Humanoid:MoveTo`) :
  - escalier 0_E : montée au centre 2,02 s, descente 2,08 s ; bord intérieur (x = 33,6) 2,08 à 2,12 s ; bord extérieur (x = 44,4) 2,10 s ; escalier 2_W : montée 1,97 s ;
  - après le recalage des pilastres : 0_E et 0_W, centre, bords intérieur et extérieur, départs dégagés ; 1_S, centre et bord extérieur (z −44,4), montée complète en 2,1 s. Une cible placée **au-delà** du palier d'arrivée de 0_E côté intérieur (33,7 ; 26) n'est pas atteinte : l'avatar s'arrête à z 25 contre la balustrade, ce qui est normal ;
  - socle de cage (après B-70) : arrêt net contre les faces nord, arrière et sud, aux cages Est et Ouest, sans montée ;
  - jardinières (B-69) : voir § 6.
- **Fausse alerte** : des palmiers « de l'ancien style » semblaient visibles derrière la réception. Ce sont les nouveaux palmiers (103,5 ; −80) et (112 ; −80) vus de loin. Aucun ancien palmier ne reste dans le hall (recherche dans le Workspace).

## 10 ter. Captures finales et contrôles (version 474, D-72) ✅

- **Isolation vérifiée avant le Play** (même profil marqué `J_12009691821`) ; `ModeTestStudio` désactivé avant la sauvegarde 474.
- **10 vues finales** en Play aux cadrages du § 10 bis (champ de vision 70) : `Tests/Hall/Section 03 bis/final_v474/vues/`. ⚠️ Prises après K-48 et B-72, **avant** B-73 et le totem à 23 : ces deux points sont montrés par des gros plans en Edit.
- **B-68** vérifié à l'image : `final_v474/B-68/` (rez-de-chaussée et niveau 2, ascenseur ouest).
- **Gros plans définitifs** (`final_v474/gros_plans/`, champ de vision 60) : plafonnier, pilastre de départ (avant B-73 en Play, après en Edit), porte de l'ascenseur Est, couronnement et faces arrière de la cage, arrivée d'escalier (avant/après K-48), totem à 23, palmier, scène DJ vue de la fontaine.
- **Page de comparaison** `Tests/Hall/Section 03 bis/comparatif-v474.html` : section 03 / version 466 / version 474 côte à côte, puis paires avant/après des corrections (aucun outil d'assemblage d'images sur le Mac : page HTML plutôt que montage).
- ⚠️ Non refaits : `retirer()` / `appliquer()` après la version 474, marche à pied après B-73.

## 10 quater. Captures, mesures et essais complémentaires (D-74, version 483) ✅

- **Isolation vérifiée avant le Play** (clé unique `J_12009691821`, profil marqué) ; `ModeTestStudio` désactivé avant la sauvegarde 483.
- **Statues** (`Tests/Hall/D-74 statues et mobilier/statues/`, `avant/` = statues actuelles, `apres/` = 2 Gardiens A et 2 Stratèges C face à l'entrée, `variante_C_face_scene/` = Stratèges tournés vers la scène) :

  | Vue | Caméra → cible | Champ |
  |---|---|---|
  | S01 entrée | (0 ; 6 ; −96) → (0 ; 9 ; 0) | 70 |
  | S02 allée | (0 ; 7 ; −55) → (0 ; 9 ; 10) | 70 |
  | S03 fontaine vers la scène | (0 ; 9 ; −16) → (0 ; 8 ; 40) | 70 |
  | S04 escalier 0_E | (39 ; 18 ; 10) → (0 ; 6 ; −4) | 70 |
  | S05 balcon niveau 1 | (10 ; 26 ; −47) → (0 ; 4 ; 4) | 70 |
  | S06 balcon niveau 2 | (47 ; 47 ; −18) → (0 ; 4 ; 0) | 70 |
  | S07 scène vers l'entrée | (0 ; 8 ; 62) → (0 ; 7 ; −40) | 70 |
  | S08 gros plan Gardien | (9 ; 7 ; −42) → (22 ; 8 ; −22) | 60 |
  | S09 gros plan Stratège | (19 ; 7 ; 1) → (22 ; 7,5 ; 22) | 60 |

- **Mobilier** (`mobilier/avant/` et `apres/`, bascule `HallMobilier_Bascule`) : M01 salons est, M02 gros plan d'un salon, M03 salons ouest, M04 banquette est, M05 console est, M06 réception, M07 vases de l'entrée, M08 côté ouest.
- **Observations** :
  - le velours paraît **rouge vif** sous l'éclairage chaud du hall, plus que « bordeaux profond » : teinte à juger par le propriétaire (assombrissement possible sur son accord) ;
  - depuis l'entrée, les panneaux K-49 écartés passent **devant le bas des socles** des Gardiens A (vue S01 après) ;
  - en vue M07, les vases M6 cachent les poubelles existantes `HallFinition.Poubelles` (±26 ; −94), conservées.
- **Mesures** : voir [[Registre des tests]] (+61 primitives, +265 instances, +0,2 à 0,4 ms de processeur ; carte graphique non mesurée).
- **K-49 (B-75)** : panneaux `Orientation` et `TablesOuvertes` écartés de 4 studs (x ±17) ; captures `K-49/` ; marche vérifiée.
- **Deux occupants** (personnage non joueur + joueur) sur `Canape_E0_S` : assises simultanées, invites cohérentes, places libérées après départ, mort, destruction du personnage et réapparition.

## 10 quinquies. Velours, panneaux et choix des statues (D-76, version 485) ✅

- **Velours bordeaux profond.** Le rouge vif venait des **unions** du mobilier : avec `UsePartColor = false`, leur couleur restait figée.
  - Les 85 pièces Fabric (72 dans `HallMobilier`, 13 dans les gabarits) passent en (48, 9, 18), soit 300912 à l'affichage. Attribut `VeloursAvant` = 601424.
  - Les 20 unions passent en `UsePartColor = true`. Attribut `VeloursUsePartColorAvant`.
  - 55 sièges et leur fonctionnement : inchangés.
  - Captures : `Tests/Hall/D-76 statues velours panneaux/velours/` (M02 avant et après, M01, M04).
- **Panneaux devant les Gardiens** (K-49 conservée). Étude en Play seulement, **rien d'appliqué** :

  | Option | Position (`Orientation` / `TablesOuvertes`) | Depuis l'entrée | Depuis l'allée | Passages |
  |---|---|---|---|---|
  | Actuelle | (±17 ; −36) | masquent le bas des socles | lisibles | ✅ |
  | A | (±21 ; −46) | socles dégagés | sortis du champ | ✅ |
  | **B (recommandée)** | (±23 ; −40) | socles dégagés, panneaux lisibles | lisibles | ✅ marche en x ±13, ±14, ±18,5, ±27 |

  Captures : `panneaux/S01-*`, `S02-*`. Application sur accord du propriétaire : déplacement des deux modèles, attributs `K49_PivotOrigine` conservés.
- **Statues** : choix D-76, Gardiens **face à l'entrée**, Stratèges **face à la scène** (`statues/S07`). **Installation définitive seulement après validation visuelle.**
- **ZIP** pour le propriétaire : `~/Desktop/Hall-v483.zip` (77 fichiers ; 1 statues v483, 2 mobilier v483, 3 K-49, 4 statues choix final, 5 panneaux, 6 velours, 7 ascenseurs J1 ; page `index.html`).

## 10 sexies. Validation définitive et finitions (D-77, version 493) ✅

- **Validé définitivement par le propriétaire** (D-77) : mobilier bordeaux profond et 55 places, 2 Gardiens face à l'entrée, 2 Stratèges face à la scène, panneaux en option B, cages d'ascenseur, seuils, panneaux fumés bronze. Version **485** gardée comme point de retour avant D-77.
- **Statues installées** : dossier `GrandCasino.HallStatues` (164 pièces) ; statues d'origine dans `ServerStorage.HallStatues_Originales`.
- **Marbre atténué progressivement** : variantes × 0,90, 0,82 et 0,84 capturées (`Tests/Hall/D-77 finitions/statues-marbre/`) ; **0,84** retenu, vert × 0,985 et bleu × 0,92 pour garder l'ivoire ; 88 pièces claires, attribut `MarbreAvant` ; laiton et éclairage global inchangés.
- **Panneaux** `Orientation` et `TablesOuvertes` en (±23 ; −40).
- **Monogramme GC** doré au centre du panneau bronze du fond, avec 3 filets Art déco de chaque côté, dans les 20 cabines (jumelles, transits, gabarits) ; murs latéraux inchangés.
- **Circulations** : 14 trajets à pied après installation, aucun blocage.
- **Retour** : `HallFinitions_Bascule`, à retirer après `AscenseursCabines_Bascule` et avant `HallMobilier_Bascule`.
- **Captures définitives** : `Tests/Hall/D-77 finitions/final_v493/`.

## 11. Non vérifié, à faire dès que le rendu revient ⚠️

1. ~~Captures **avant/après** aux cadrages de `Tests/Hall/Section 03/apres` (01 à 10), avec la bascule sur le serveur en Play, et gros plans : plafonnier, flanc d'escalier, porte d'ascenseur, palmier et jardinière, totems, monogramme.~~ ✅ Fait (§ 10 bis).
2. ~~**Statues** (D-74 : A côté entrée, C côté scène) : reposer en Play (serveur, temporairement), puis capturer depuis l'entrée, la fontaine, les escaliers et les étages. ⚠️ Essai de pose fait, captures en attente (K-47).~~ ✅ Fait (§ 10 quater). Validation visuelle du propriétaire attendue.
3. Calibration des teintes **en Play** : ~~plafonniers~~ ✅ fait (§ 3) ; caissons atténués et bornes de chemin **non réglés finement** : ils sont visibles sur les vues 01, 02 et 08, à juger par le propriétaire.
4. ~~Simulateur d'appareils (téléphone et tablette) : lisibilité des totems et des enseignes.~~ ✅ Fait (§ 10 bis). Reste : un vrai téléphone.
5. ~~Marche au contact des jardinières **après** B-69.~~ ✅ Fait (§ 6).
6. Mesures de rendu par la carte graphique (`RenderGPUFrameTime`), fenêtre au premier plan. ⚠️ Toujours à faire.
7. Essai à plusieurs joueurs et refus d'accès VIP aux paliers : non refaits pour les versions 471 et 474 (aucune règle d'accès modifiée).
8. ~~Rejouer `HallS03bis_Bascule.retirer()` puis `appliquer()` après la version 474, et une marche au pied des escaliers après B-73.~~ ✅ Fait (D-74, [[Registre des tests]]).
9. **Mobilier** : ~~captures avant/après avec `HallMobilier_Bascule` ; gros plans d'un salon, d'une banquette, d'une console et d'un vase~~ ✅ fait (§ 10 quater) ; essai à deux joueurs sur un même canapé : ✅ simulé avec un personnage non joueur, ⚠️ **vrai essai à deux clients à faire**.

## 12. Décisions attendues du propriétaire *(historique : toutes prises, D-72 à D-80 ; hall clôturé le 16/12/2026)*

- ~~Statues : A, B, C, un mélange (un personnage par emplacement) ou autre ?~~ ✅ 2 A et 2 C (D-74) ; ~~**validation visuelle en situation attendue**~~ validées et installées (D-77).
- ~~Mobilier : propositions M1 à M6 retenues ? Teinte du velours (bordeaux, bleu nuit, vert bouteille) ?~~ ✅ M1, M2, M3, M4, M6, velours bordeaux (D-74), installés.
- ~~Ascenseurs : solution A, B, C ou C2 ([[Ascenseurs - Étude cabines fonctionnelles]]) ?~~ ✅ Principe C (D-74) ; ~~**accord sur le plan technique attendu**~~ paramètres validés, J1 fait (D-76) ; **examen avant J2** : [[Ascenseurs - Plan technique option C]] § 13 à 15.
- ~~Panneaux devant les Gardiens : option A, **B (recommandée)** ou inchangés ? (§ 10 quinquies)~~ ✅ B validée et appliquée (D-77).
- ~~Balustres : garder tel quel (recommandé) ?~~ ✅ O1 validée (D-72).
- ~~**Validation définitive** de la section 03 bis, au vu de `comparatif-v474.html` et de `final_v474/` (D-72).~~ ✅ D-73.
