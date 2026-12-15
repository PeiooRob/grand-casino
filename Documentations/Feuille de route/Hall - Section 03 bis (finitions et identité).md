---
type: feuille-de-route
statut: en-cours
maj: 2026-12-15
source: Studio (versions 464 et 466, mesures et essais en Play du 15/12/2026), message du propriétaire (section 03 bis, D-70)
tags: [grand-casino, zone/casino, zone/hall, decor, identite-visuelle, statut/en-cours]
---

# Hall — Section 03 bis (finitions architecturales et identité visuelle)

Retour : [[Feuille de route]] · Décision : [[Décisions validées]] (D-70) · Section précédente : [[Hall - Section 03 (hall et accès)]] · Étude séparée : [[Ascenseurs - Étude cabines fonctionnelles]] · Tests : [[Registre des tests]] · Archives : [[ServerStorage, archives et retour arrière]].

> [!important] Point de reprise au 15/12/2026
> - **Finitions réalisées** et sauvegardées : version **466** (dernière), version **464** (intermédiaire). Base : version **460** (section 03 validée).
> - **Propositions en attente** de l'accord du propriétaire, rien d'installé : statues (§ 7), plan du mobilier (§ 8), cabines d'ascenseur fonctionnelles (note séparée), optimisation des balustres (§ 9).
> - ⚠️ **Aucune capture n'a pu être faite** : la vue 3D de Studio ne s'affiche plus (image blanche en Edit comme en Play, `RenderGPUFrameTime = 0`). Elle reprendra quand la fenêtre de Studio sera au premier plan. Les captures avant/après, les gros plans, les essais sur simulateur d'appareils et la calibration visuelle des teintes restent donc **à faire** (§ 11).
> - Retour en arrière : `ServerStorage.HallS03bis_Bascule` (§ 2), **avant** `HallS03_Bascule` puis `HallEssai_S01_Bascule`.
> - Non modifiés : économie, profils, jeux, règles d'accès, Aile Prestige intérieure, Arena Royale, `Lighting`, fonctionnement des ascenseurs. Aucun script du jeu modifié (seul ajout : le module de bascule).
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

## 4. Escaliers ✅ (réalisé)

- Les flancs des 8 volées sont habillés de **panneaux continus** (`Limon`, marbre sombre, 0,3 d'épaisseur), avec **filets de laiton** en haut et en bas, une ligne médiane et 4 losanges par flanc.
- Cela fait 32 pièces, issues de 2 gabarits (`FlancEscalier_Modeles`).
- Les panneaux sont posés à partir de la sous-face de chaque volée (même géométrie pour les 8) et **raccourcis à l'arrivée** pour rejoindre les balcons. Les dimensions des escaliers sont inchangées.
- Toutes les pièces ajoutées sont **sans collision** : rien ne change pour les déplacements. Contacts mesurés : simple affleurement (≈ 0,05) avec les poteaux et lisses des balcons.
- ⚠️ Départs, arrivées et jonctions avec les balcons : non retravaillés au-delà de cet habillage, faute de contrôle visuel. À reprendre après les captures.

## 5. Portes d'ascenseur ✅ (réalisé, fonctionnement inchangé)

- **20 cadres de vantail** (`CadreVantail`) : montants et traverses en laiton, plinthe, traverse médiane.
- **20 pilastres cannelés** : 3 cannelures bronze, base et chapiteau en laiton.
- **10 éventails de linteau** Art déco, centrés sur les linteaux en marbre de la section 03.
- Total : 50 pièces, gabarit `Ascenseur_Modeles`. Les vantaux, leurs mouvements et le script `AscenseursTeleport` ne sont **pas modifiés**.
- **Défaut corrigé (B-68)** : les 10 motifs d'éventail posés en section 03 sur les vantaux de l'ascenseur ouest étaient tournés vers l'intérieur de la cabine. Ils regardent désormais le palier.

## 6. Végétation et signalétique ✅ (réalisé)

### Végétation
- **2 gabarits de palmier** `PalmierGC_A` et `PalmierGC_B` : tronc en 7 segments courbés avec bagues, 9 palmes de 3 segments en deux verts, jardinière en marbre sombre avec bague de laiton.
- **15 palmiers** posés : orientation et taille (0,94 à 1,06) variées. Ils remplacent **107 objets** des anciens palmiers géométriques, rangés dans `HallS03bis_Retires`.
- **Arche de l'Aile Prestige dégagée** : le palmier qui la masquait, en (−112 ; 80), est déplacé en (88 ; 93), un emplacement libre qui rééquilibre l'est et l'ouest.
- Le palmier prévu en (99 ; −80) chevauchait une colonne : il est posé en (103,5 ; −80).
- **Défaut trouvé en Play et corrigé (B-69)** : les jardinières ne dépassent que de 1,2 stud. L'avatar montait dessus et traversait les palmiers. Un **cylindre de collision invisible** (`CollisionPalmier`, 3,2 × 6 studs) est ajouté à chaque palmier et aux 2 gabarits, sans aucun contact gênant (vérifié). ⚠️ L'essai à pied **après** cette correction reste à refaire.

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
- ⚠️ **Lisibilité à hauteur d'avatar, à distance et sur téléphone : non vérifiée** (pas de rendu).

## 7. Statues : trois propositions 💡 (rien n'est installé)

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

## 8. Mobilier : plan d'implantation 💡 (rien n'est installé)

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

## 9. Balustres : analyse d'optimisation 💡 (rien n'est modifié)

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

## 11. Non vérifié, à faire dès que le rendu revient ⚠️

1. Captures **avant/après** aux cadrages de `Tests/Hall/Section 03/apres` (01 à 10), avec la bascule sur le serveur en Play, et gros plans : plafonnier, flanc d'escalier, porte d'ascenseur, palmier et jardinière, totems, monogramme.
2. **Statues** : poser en Play (serveur, temporairement) chaque maquette aux 4 emplacements, puis capturer avec les cadrages « Entrée » et « Fontaine et balcon ».
3. Calibration des teintes **en Play** (plafonniers, caissons atténués, bornes de chemin).
4. Simulateur d'appareils (téléphone et tablette) : lisibilité des totems et des enseignes.
5. Marche au contact des jardinières **après** B-69.
6. Mesures de rendu par la carte graphique (`RenderGPUFrameTime`), fenêtre au premier plan.

## 12. Décisions attendues du propriétaire

- Statues : A, B, C, un mélange (un personnage par emplacement) ou autre ?
- Mobilier : propositions M1 à M6 retenues ? Teinte du velours (bordeaux, bleu nuit, vert bouteille) ?
- Ascenseurs : solution A, B, C ou C2 ([[Ascenseurs - Étude cabines fonctionnelles]]) ?
- Balustres : garder tel quel (recommandé) ?
- Validation visuelle des finitions, après les captures.
