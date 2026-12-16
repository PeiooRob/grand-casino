---
type: architecture
statut: verifie
maj: 2026-12-16
source: Inventaire de ServerStorage et de AncienneVersionScripts lu dans Studio le 09/12/2026
tags: [grand-casino, architecture, statut/verifie]
---

# ServerStorage, archives et retour arrière

Retour : [[Architecture - Vue d'ensemble]].

Ces conventions appliquent la règle 🔒 **« Ne rien détruire »** (voir [[Règles permanentes de travail]]).

## Bibliothèques et outils ✅

| Élément | Rôle |
|---|---|
| `VilleLib` | Construction : `part`, `box`, `cylV`, `slab`, `texte`, `dossier`. Toujours l'utiliser avec `require(VilleLib:Clone())`. |
| `DecoLib` | `palmier`, `lampadaire`, `statue`. |
| `CasinoLib` | Bibliothèque de construction du casino. ⚠️ Contenu non relu. |
| `AilePrestigeLib`, `AilePrestigeDeco` | Construction de l'Aile Prestige. |
| `SaphirLib` | Fonctions de construction du Salon Saphir : lustre, borne… |
| `SimCartes`, `CartesMultiTest` | Simulations et tests des jeux de cartes. |
| `OutilsAilePrestige.RetourArriere` | Outil générique de restauration (voir plus bas). |

## Documents internes (scripts désactivés) ✅

- `DOC_ArchitectureAilePrestige` : architecture commune de l'Aile Prestige, au 01/12/2026. ⚠️ Il ne décrit pas encore Sapphire Tactics.
- `DOC_EconomieGrandCasino_V2` : Économie V2, sections A à I.
- `NOTES_IdeesFutures` : notes de développement depuis le 22/11/2026 (idées, plan, état des salons).

## Archives des scripts : `AncienneVersionScripts` ✅

Il y avait 105 scripts archivés lors de l'inventaire. Studio en compte **108** le 09/12/2026 au soir : `SapphireTacticsClient_AvantCorrectifHud`, `DOC_ArchitectureAilePrestige_AvantDocTactics` et `AzureNetworkConfig_AvantAzureNetwork` ont été ajoutés. Chaque archive porte le suffixe de l'étape qui l'a précédée. Les archives récentes ont les attributs `ParentOrigine` et `NomOrigine`.

| Suffixe | Nb | Scripts archivés |
|---|---|---|
| `_AvantPhase1` | 4 | Compagnons, Recompenses, ClientEconomie, ClientCompagnons |
| `_AvantPhase2` | 2 | Compagnons, ClientCompagnons |
| `_AvantPhase4` | 4 | Compagnons, JeuxDefis, Evenements, ClientCompagnons |
| `_AvantPhase5` | 1 | ClientCompagnons |
| `_AvantPhase6` | 3 | Compagnons, MurCompagnons, ClientCompagnons |
| `_AvantPhase7` | 1 | ClientCompagnons |
| `_AvantTitres` | 4 | CasinoConfig, EffetsTemporaires, BadgesJoueurs, ClientHud |
| `_AvantRaccourcis` | 1 | ClientHud |
| `_AvantOeufs3D`, `_AvantOeufsV2` | 1 + 1 | ClientCompagnons |
| `_AvantCollectionneurs` | 3 | CasinoConfig, Classements, ClientClassements |
| `_AvantCartesMulti` | 4 | ClientHud, ClientPremierePersonne, ClientMissions, CasinoConfig |
| `_AvantBelote` | 2 | Missions, CasinoConfig |
| `_AvantRush` | 3 | JeuxDefis, ClientDefis, CasinoConfig |
| `_AvantRevue` | 4 | RubyPulseConfig, RubyPulse, RubyPulseClient, ClientAilePrestigeJeux |
| `_AvantRubyPrism` | 3 | AilePrestigeJeux, DonneesAile, ClientAilePrestigeJeux |
| `_AvantPolishPrism` | 3 | RubyPrismClient, RubyPrismConfig, Generateur |
| `_AvantCrimsonCode` | 2 | AilePrestigeJeux, ClientAilePrestigeJeux |
| `_AvantSourisLibre` | 1 | ClientAilePrestigeJeux |
| `_AvantEpreuveRubis` | 11 | AilePrestigeJeux, DonneesAile, RubyPulse, RubyPrism, CrimsonCode, ClientAilePrestigeJeux, ClientSalonRubis, CasinoConfig, Boutique, Cosmetiques, ClientEconomie |
| `_AvantFinitionsEpreuve` | 5 | EpreuveRubisClient, ClientSanctuaireRubis, EpreuveRubis, ClientAilePrestigeJeux, EpreuveRubisConfig |
| `_AvantFinitionsAura` | 2 | Cosmetiques, ClientAuraRubis |
| `_AvantDefilementBoutique` | 1 | ClientEconomie |
| `_AvantAuditRubis` | 3 | AilePrestigeJeux, EpreuveRubisClient, ClientAilePrestigeJeux |
| `_AvantAccesSaphir` | 1 | DonneesAile |
| `_AvantArchitectureCommune` | 6 | AilePrestigeJeux, DonneesAile, EpreuveRubis, AccesAilePrestige, ClientAilePrestigeJeux, CasinoConfig |
| `_AvantRestauration_AvantArchitectureCommune` | 5 | Copies faites par l'outil de retour arrière lors d'un essai de restauration |
| `_AvantEconomieV2` | 16 | CasinoConfig, Profils, Portefeuille, Recompenses, JeuxArcade, JeuxDefis, CartesMulti, VaultAcces, LoungeVIP, Classements, JardinJeux, EconomieServeur, JeuxCartes, ClientCartes, ClientCartesMulti, ClientGains |
| `_AvantSapphireTactics` | 4 | SapphireTacticsConfig, EpreuveSaphirConfig, Saphir (registre), ClientAilePrestigeJeux |
| *(sans suffixe)* | 4 | Quotidien_Ancien, ClientVueCasino, Compagnons_SansOeufs, ClientCompagnons_SansOeufs |

Autres anciennes versions rangées à la racine de `ServerStorage` :
- `GestionLumieres_avant_ville` ;
- `CycleJourNuit_avant_nuit_fixe` ;
- `JeuxArcade_avant_defi` (StringValue).

> [!warning] Phase 3 absente
> Il n'existe aucune archive `_AvantPhase3`. Soit la phase 3 des compagnons n'a modifié aucun script, soit elle n'a pas été archivée. ⚠️ Non déterminable.

### Ajout du 09/12/2026 (Azure Network)

| Archive | Original | Étape |
|---|---|---|
| `AzureNetworkConfig_AvantAzureNetwork` | `ReplicatedStorage.AilePrestige.AzureNetworkConfig` (inchangé à ce jour) | Étape 0 du plan d'Azure Network |
| `Solveur_AvantEtape3` | `ServerStorage.AzureNetworkDev.Solveur` (version 385) | Étape 3, 10/12/2026 |
| `Generateur_AvantEtape3` | `ServerStorage.AzureNetworkDev.Generateur` (version 385) | Étape 3, 10/12/2026 |
| `Solveur_AvantEtape4`, `Avaries_AvantEtape4`, `Partie_AvantEtape4`, `TestsHyper_AvantEtape4` | Versions de l'étape 3 (version 391) des modules d'Azure Network | Étape 4, 10/12/2026. ⚠️ Archivées **après** la modification : elles ont été restaurées depuis l'export de l'étape 3, avec des empreintes vérifiées identiques |

La version d'avant l'étape 5 de `AzureNetworkConfig` est identique à `AzureNetworkConfig_AvantAzureNetwork` (empreinte `9ab6c7f9`).

### Dossier de développement `AzureNetworkDev` (09/12/2026)
Depuis l'étape 4 (10/12/2026), `ServerStorage.AzureNetworkDev` ne contient plus que les modules de test : `TestsAzureNetwork`, `CampagneAzureNetwork`, `TestsHyper`, `CampagneHyper`. `Solveur`, `Generateur`, `Avaries` et `Partie` ont été **déplacés** sous `ServerScriptService.AilePrestigeJeux.AzureNetwork`.
- Il y avait **110 archives** au 10/12/2026, puis **114** après l'ajout des 4 archives `*_AvantEtape4`.
- Les modules de test ne sont jamais exécutés par le jeu. Seule la passerelle `TestAzureNetwork`, dans Studio, charge `TestsHyper` à la demande.
- Les modules de test restent dans ServerStorage. Ils sont à retirer avant publication (K-18).

## Décors retirés (dossiers) ✅

- **Bâtiment et aménagements :**
  - `AncienNiveau1` ;
  - `PortiqueAvantRefonte` ;
  - `GrandPalace_V1` ;
  - `NeonDistrict_V1` ;
  - `OuvertureNeonDistrict_Retire` ;
  - `AscenseursRetires` ;
  - `GardeCorpsEscaliersPlats` ;
  - `Etage2_AvantPokerRoom` ;
  - `Etage3_AvantSalleCartes` ;
  - `AvantAilePrestige` (ancien centre commercial).
- **Décor rangé :**
  - `FontainesAnciennes` ;
  - `FontaineInterieureAncienne` ;
  - `AlleeDesNeons_Rangee` ;
  - `RueGourmande_Rangee` ;
  - `EnseignesOriginales` ;
  - `BornesRemplaceesRush` (4 bornes d'arcade remplacées par Credit Rush).
- **Compagnons et œufs :**
  - `CompagnonsModelesPrimitifs` ;
  - `ApercuCompagnonsAnciens` ;
  - `ApercuCompagnonsGeneres` ;
  - `OeufsAnciensV1`.
- **Modèles générés :**
  - `AilePrestigeModeles` (lustre, lion, plante, phénix, couronne…) ;
  - `ModelesSaphir`.
- **Ressources :**
  - `CandidatsIcones` (45 identifiants d'icônes) ;
  - `SceneGeneration`.

## Outil de retour arrière ✅

```lua
local RA = require(game.ServerStorage.OutilsAilePrestige.RetourArriere)
RA.Verifier("_AvantEconomieV2")   -- liste ce qui serait restauré
RA.Restaurer("_AvantEconomieV2")  -- archive d'abord la version courante sous *_AvantRestauration_<suffixe>
```

- Les nouveaux modules ajoutés depuis peuvent rester en place.
- Après une restauration de l'Économie V2, désactiver `ClientRendement`. Il se masque seul sans son RemoteEvent.

## Essai visuel du hall S01 (15/12/2026, D-68) ✅

Ce retour arrière concerne le **décor**, pas les scripts.

**Copies d'origine :** `ServerStorage.HallEssai_S01_Originaux` contient 8 copies, prises **avant** la modification :
- `LumiereEau`, avec sa lumière ;
- `EauBassin`, `EauVasque`, `FondBassin` ;
- 2 `LisseOr` et 2 `VerreBalcon`.

Chaque copie porte l'attribut `CheminOrigine`.

**Objets modifiés en place :** ils portent l'attribut `EssaiS01_Orig`, qui contient leurs propriétés d'origine en JSON.

**Bascule :** le module `ServerStorage.HallEssai_S01_Bascule` passe d'un état à l'autre (testé en Edit et en Play) :
```lua
local B = require(game.ServerStorage.HallEssai_S01_Bascule)
B.etat()      -- "essai" ou "origine"
B.retirer()   -- propriétés d'origine + dossier Workspace.GrandCasino.HallEssai_S01 rangé dans ServerStorage
B.appliquer() -- remet l'essai
```

**Variante de matière de l'essai :** `MaterialService.HallEssai_S01.HallMarbreSombreEssai`. C'est une copie : `PrestigeMarbreNoir2` de l'Aile n'est pas modifiée.

**Retour complet :** rouvrir la version **448**. Voir [[Hall - Essai visuel S01 et audit]].

## Section 03 du hall (15/12/2026, D-69) ✅

Ce retour arrière concerne aussi le **décor**, pas les scripts.

| Élément | Contenu |
|---|---|
| `Workspace.GrandCasino.HallS03` | Tous les ajouts : 2 086 pièces et 3 lumières (`LumiereCasino`), en 10 sous-dossiers (Circulation, PlafondRDC, Lustre, Balcons, Escaliers, Ascenseurs, SolEventail, GalerieArches, Signaletique, AccesAile) |
| Attribut `S03_Orig` | Sur les **2 316 objets existants retouchés** : propriétés d'origine en JSON, notées une seule fois par propriété |
| Attribut `S03_AjoutDans` | Sur les 22 objets ajoutés **à l'intérieur** d'objets existants (SurfaceGui des vantaux d'ascenseur, émetteurs de la fontaine) |
| `ServerStorage.HallS03_Originaux` | 103 copies prises **avant** modification (barrières, faux plafonds, caissons, dalles, sous-faces, garde-corps, lustres du RDC… et la **fontaine entière**) |
| `ServerStorage.HallS03_Retires` | Objets retirés du décor : l'ancien `LustreAtrium` (128 pièces), jamais supprimé |
| `MaterialService.HallS03.CasinoMarbreSombre` | Matière du marbre sombre validé (S01), généralisée au hall |

**Bascule :** module `ServerStorage.HallS03_Bascule` (export `Scripts/ServerStorage/HallS03_Bascule.luau`, empreinte `d0405253`), testé en Edit et en Play (serveur) :
```lua
local B = require(game.ServerStorage.HallS03_Bascule)
B.etat()      -- "section03" ou "origine"
B.retirer()   -- propriétés d'origine, ajouts rangés dans ServerStorage
B.appliquer() -- remet la section 03
```

> [!warning] Ordre des retours
> La section 03 a repris des objets déjà retouchés par l'essai S01 (balcon nord, eau de la fontaine). Ses valeurs « d'origine » sont donc celles de l'essai S01. Pour revenir au hall intact : **d'abord** `HallS03_Bascule.retirer()`, **ensuite** `HallEssai_S01_Bascule.retirer()`. Ou rouvrir la version **451** (essai S01 seul) ou **448** (hall intact).
> **Depuis le 15/12/2026 (D-70)**, retirer d'abord la section 03 bis : `HallS03bis_Bascule` → `HallS03_Bascule` → `HallEssai_S01_Bascule`.
> **Depuis le 15/12/2026 (D-74)**, retirer d'abord le mobilier : `HallMobilier_Bascule` → `HallS03bis_Bascule` → `HallS03_Bascule` → `HallEssai_S01_Bascule`.
> **Depuis le 15/12/2026 (D-76, version 485)**, retirer d'abord les cabines d'ascenseur : `AscenseursCabines_Bascule` → `HallMobilier_Bascule` → `HallS03bis_Bascule` → `HallS03_Bascule` → `HallEssai_S01_Bascule`. Le velours (D-76) se rétablit par les attributs `VeloursAvant` et `VeloursUsePartColorAvant`.
> **Depuis le 16/12/2026 (D-77, version 493)**, ordre complet : `AscenseursCabines_Bascule` → `HallFinitions_Bascule` → `HallMobilier_Bascule` → `HallS03bis_Bascule` → `HallS03_Bascule` → `HallEssai_S01_Bascule` (essayé pour les deux premiers, dans les deux sens). Le marbre des statues se rétablit par l'attribut `MarbreAvant`, la lumière des transits par `J2_LumiereAvant`.

## Section 03 bis du hall (15/12/2026, D-70) ✅

Retour arrière du **décor** uniquement. Aucun script du jeu n'est concerné.

| Élément | Contenu |
|---|---|
| `Workspace.GrandCasino.HallS03bis` | Tous les ajouts : 203 pièces et 8 lumières (`LumiereCasino`), en 5 sous-dossiers (Plafonniers, Escaliers, Ascenseurs, Vegetation, Signaletique) |
| Attributs `S03b_Orig` et `S03b_Val` | Sur les objets existants retouchés (bandeaux, nervures, bornes de chemin, caissons, enseignes, SurfaceGui des totems et des vantaux ouest) |
| Attribut `S03b_AjoutDans` | Sur les SurfaceGui `IdentiteGC` ajoutées dans les 3 totems de la section 03 |
| `ServerStorage.HallS03bis_Originaux` | Copies prises avant modification (une par série) |
| `ServerStorage.HallS03bis_Retires` | Ancien dossier `RezDeChaussee.Lustres` (112 pièces, 8 lumières) et les 107 objets des anciens palmiers ; attributs `S03b_ParentOrigine` et `S03b_Motif` |
| `ServerStorage.HallS03bis_AjoutsInternes` | Repères des ajouts placés dans des objets existants |
| `ServerStorage.HallS03bis_Modeles` | Gabarits réutilisables : `PlafonnierGC`, `FlancEscalier_Modeles`, `Ascenseur_Modeles`, `PalmierGC_A`, `PalmierGC_B`, kit `IdentiteGC` (monogramme, pictogrammes, flèches) |
| `ServerStorage.HallS03bis_Propositions` | Maquettes de statues A, B et C, **non installées** (D-74 : 2 A et 2 C choisies, installation après validation visuelle) |

**Bascule :** module `ServerStorage.HallS03bis_Bascule` (export `Scripts/ServerStorage/HallS03bis_Bascule.luau`, empreinte `274e0033`). Il a été testé en Play (serveur) dans les deux sens. Toujours le charger par une copie : `require(game.ServerStorage.HallS03bis_Bascule:Clone())`. Fonctions : `etat()` (`section03bis` ou `origine`), `retirer()`, `appliquer()`.

## Mobilier du hall (15/12/2026, D-74) ✅

| Élément | Contenu |
|---|---|
| `Workspace.GrandCasino.HallMobilier` | M1 à M4 et M6 : 84 pièces, 55 sièges `Seat` (étiquette `SiegeHall`), aucune lumière |
| `ServerStorage.HallMobilier_Modeles` | 7 gabarits (canapé, 2 banquettes, table, guéridon, console, vase) |
| `ServerStorage.HallMobilier_Retires` | 78 pièces des anciens salons de `RezDeChaussee.Salons` (attributs `ParentOrigine`, `NomOrigine`) |
| `ServerStorage.HallMobilier_Stock` | Créé par `retirer()` pour y ranger `HallMobilier` |

**Bascule :** module `ServerStorage.HallMobilier_Bascule` (export `Scripts/ServerStorage/HallMobilier_Bascule.luau`, empreinte `96e66968`). Testé en Play dans les deux sens. Le charger par une copie : `require(game.ServerStorage.HallMobilier_Bascule:Clone())`. Fonctions : `etat()` (`mobilier`, `origine` ou `inconnu`), `retirer()`, `appliquer()`. À retirer **avant** `HallS03bis_Bascule`. Scripts associés (laissés en place par la bascule, sans effet sans sièges) : `SiegesHall`, `SiegesHallClient`.

## Ascenseurs, cabines option C, J1 (15/12/2026, D-76) ✅

| Élément | Contenu |
|---|---|
| `Workspace.GrandCasino.AscenseursCabines` | `Jumelles` : `Cabine_Est_n` et `Cabine_Ouest_n` (n = 0 à 4) ; `Transit` : `Transit_Est_k` et `Transit_Ouest_k` (k = 1 à 4), à y −250. 602 pièces, 18 lumières `LumiereCasino`, modèles persistants |
| `ServerStorage.AscenseursCabines_Modeles` | Gabarits `CabineGC` (jumelle, avec seuil) et `CabineTransitGC` (portes fermées) |
| `ServerStorage.AscenseursCabines_Retires` | 22 pièces de décor de l'ancienne cabine vitrée du RDC (attribut `ParentOrigine`) ; le `Plancher` reste en place, invisible (attribut `J1_TransparenceAvant`), car `Zones` s'en sert |
| `ServerStorage.AscenseursCabines_Range` | Créé par `retirer()` pour y ranger `AscenseursCabines` |
| `ServerStorage.AncienneVersionScripts` | `AscenseursTeleport_AvantCabines`, `ClientAscenseurs_AvantCabines` (archives préalables ; originaux **inchangés**) |

**Bascule :** module `ServerStorage.AscenseursCabines_Bascule` (export `Scripts/ServerStorage/AscenseursCabines_Bascule.luau`, empreinte `a60031f6`). Elle a été essayée en Edit dans les deux sens.
- Fonctions : `etat()` (`cabines` ou `origine`), `retirer()` (range le dossier, remet le décor retiré, rétablit le plancher et désactive `AscenseursCabinesVisibilite`) et `appliquer()`.
- À retirer **avant** `HallMobilier_Bascule`. Depuis D-77 : **avant** `HallFinitions_Bascule`.

## Ascenseurs J2 et finitions du hall (16/12/2026, D-77) ✅

| Élément | Contenu |
|---|---|
| `ServerStorage.AncienneVersionScripts` | `AscenseursTeleport_AvantJ2`, `ClientLumiereCasino_AvantJ2` (désactivées), `AscenseursCabines_Bascule_AvantJ2` |
| `Workspace.GrandCasino.AscenseursCabines.Rideaux` | 10 `Rideau_<Asc>_<n>` invisibles, solides seulement portes fermées (gérés par le serveur) |
| Vantaux `Portes0` à `Portes4` | sans collision ; attribut `J2_CanCollideAvant = true` |
| `Workspace.GrandCasino.Balcons` | 32 segments et 16 poteaux d'extrémité, attribut `K44_Segment` |
| `ServerStorage.AscenseursCabines_K44Originaux` | 24 pièces d'origine du garde-corps K-44 (`K44_Original`, `ParentOrigine`, `NomOrigine`) |
| `ServerStorage.AscenseursCabines_K44Segments` | Créé par `retirer()` pour y ranger les segments |
| `Workspace.GrandCasino.HallStatues` | 2 Gardiens, 2 Stratèges (164 pièces), marbre atténué (attribut `MarbreAvant`) |
| `ServerStorage.HallStatues_Originales` | Dossier `Statues` d'origine (32 pièces) |
| `ServerStorage.HallFinitions_Stock` | Créé par `retirer()` pour y ranger `HallStatues` |
| Panneaux `HallS03.Signaletique.Orientation`, `TablesOuvertes` | en (±23 ; −40) ; attributs `D77_PivotAvant` et `D77_PivotApres` |

**Bascules :**
- `AscenseursCabines_Bascule` (`66d68bbc`) : `retirer()` désactive `AscenseursCabines`, `ClientAscenseursCabines` et `AscenseursCabinesVisibilite`, **puis** réactive `AscenseursTeleport` ; remet la collision des vantaux et le garde-corps d'origine. `appliquer()` fait l'inverse, en coupant d'abord l'ancien système. Essayée en Edit dans les deux sens, puis en Play (ancien système seul, trajet réussi ; puis cabines seules).
- `HallFinitions_Bascule` (`3af44b09`) : `etat()` (`finitions`, `origine`, `inconnu`), `retirer()`, `appliquer()`.
- À utiliser **en mode Edit** : couper le serveur des cabines en pleine partie laisserait les joueurs en transit sans filet.

## Ascenseurs J3 (16/12/2026, D-78, version 508) ✅

| Élément | Contenu |
|---|---|
| `ServerStorage.AncienneVersionScripts` | `AscenseursCabines_AvantJ3` (avec son `Ordonnanceur`), `AscenseursConfig_AvantJ3`, `ClientAscenseursCabines_AvantJ3`, `GestionLumieres_AvantJ3`, `AscenseursCabines_Bascule_AvantJ3`, `AscenseursCabines_Essais_AvantJ3` |
| `Workspace.GrandCasino.AscenseursCabines` | Décor J3 (tableau et boutons en laiton, 20 indicateurs de palier dans `IndicateursPaliers`) : 128 pièces sans collision, requête ni contact ; part et revient avec le dossier des cabines |
| Vantaux | attribut `ZFerme` (position fermée), utilisé par la bascule |

**Bascule :** `AscenseursCabines_Bascule` (`52257f25`) : comme en J2, et `retirer()` remet aussi les vantaux en position fermée (le système d'origine part de portes fermées). Essayée dans les deux sens, trajet réussi ensuite. **Point de retour technique : version 493 (D-78)**.

## Ascenseurs J4 (16/12/2026, D-79, version 515) ✅

| Élément | Contenu |
|---|---|
| `ServerStorage.AncienneVersionScripts` | `AscenseursCabines_AvantJ4` (avec son `Ordonnanceur` ; 35 989 octets, `f68e80c1`) et `ClientAscenseursCabines_AvantJ4` (43 914 octets, `0e1fa478`), soit les scripts de la version 508 ; attributs `ParentOrigine`, `NomOrigine`, `ArchiveLe` = « 2026-12-16 J4 » |

Aucun objet du décor n'a été ajouté ni retiré en J4 (esthétique définitive, D-79). La bascule `AscenseursCabines_Bascule` (`52257f25`, inchangée) a été essayée **en Play** dans les deux sens le 16/12/2026 : géométrie identique (390 pièces), trajet réussi ensuite ; ~~l'attribut `AscenseursSysteme` reste « cabines » en mode d'origine (K-60)~~ (corrigé en version 517, B-98). Pour annuler seulement J4, le plus simple est de rouvrir la version 508. Voir [[Ascenseurs - J1 à J4 (cabines collectives)]].

## Dernière intervention sur le hall (16/12/2026, D-80, version 517) ✅

| Élément | Contenu |
|---|---|
| `ServerStorage.AncienneVersionScripts` | `AscenseursCabines_AvantK59` (avec son `Ordonnanceur` ; 36 530 octets, `0b333413`, version 515) et `AscenseursCabines_Bascule_AvantK60` (4 727 octets, `52257f25`) ; attributs `ParentOrigine`, `NomOrigine`, `ArchiveLe` = « 2026-12-16 » |

**Bascule :** `AscenseursCabines_Bascule` (`e4a84053`) règle maintenant l'attribut informatif `ServerScriptService.AscenseursSysteme` (« cabines » ou « teleport », K-60). Essayée en Edit dans les deux sens le 16/12/2026, avec un Play dans chaque état : ancien menu ouvert et voyage correct (défaut K-63 sur la souris), puis cabines rétablies (1 176 descendants) et voyage correct. **Point de retour : version 515** (J4 validé, D-80). Aucun objet du décor ajouté ni retiré.