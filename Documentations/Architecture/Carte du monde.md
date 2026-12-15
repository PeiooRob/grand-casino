---
type: architecture
statut: verifie
maj: 2026-12-15
source: Arborescence Workspace lue dans Studio le 09/12/2026 + CasinoConfig.ZONES / ZonePour
tags: [grand-casino, architecture, zone/casino, zone/ville, zone/neon-district, zone/vault, zone/palace, zone/aile-prestige, statut/verifie]
---

# Carte du monde

Retour : [[Architecture - Vue d'ensemble]].

## Vue générale ✅

`Workspace` contient quatre grands dossiers :

| Dossier | Taille (descendants) | Contenu |
|---|---|---|
| `GrandCasino` | ≈ 47 550 | Le casino lui-même (5 niveaux), son décor, les bornes et l'**Aile Prestige** |
| `Ville` | ≈ 34 800 | Routes, place, fontaines, parkings, 80 immeubles de quartier, hôtel GRAND PALACE, jardin, entrée, néons, clôtures |
| `NeonDistrict` | ≈ 3 750 | Aile futuriste : Cyber arcade et Salle des défis (≈ 89 bornes) |
| `TheVault` | ≈ 815 | Salle des coffres souterraine (8 bornes) |

## Le casino : niveaux et zones ✅

La fonction `CasinoConfig.ZonePour` détermine la zone d'un joueur. Le bâtiment occupe |X| < 120 et |Z| < 100.

| Hauteur Y | Zone | Dossiers principaux dans `GrandCasino` |
|---|---|---|
| 0 à 18 | **Hall** (rez-de-chaussée) | `RezDeChaussee`, `RezDeChausseeDeco`, `RezDeChausseeNeon` (bornes témoin, podiums de classements, bibliothèque secrète, boutique avec Vincent), `HallFinition`, `RDC_ThemeMacao`, `DJ`, `FontaineClassique` ; depuis le 15/12/2026, `HallEssai_S01` (essai visuel réversible, D-68 : voir [[Hall - Essai visuel S01 et audit]]) et `HallS03` (section 03 : plafonds, balcons et escaliers des 4 niveaux, paliers d'ascenseur, lustre central y 60,6 → 99,1, éventails au sol, arches de la galerie, totems, arche « AILE PRESTIGE » et filets de laiton ; réversible, D-69 : voir [[Hall - Section 03 (hall et accès)]]) et `HallS03bis` (section 03 bis : 8 plafonniers, flancs d'escalier, finitions des portes d'ascenseur, 15 palmiers, totems au monogramme GC ; réversible, D-70 : voir [[Hall - Section 03 bis (finitions et identité)]]) |
| 18 à 38 | **Arcade** (niveau 1) | `Niveau1_BornesNeon` (≈ 565 bornes), `Niveau1_Decoration` (enseignes, kiosques, Place d'honneur), `Niveau1_Lumieres` |
| 38 à 58 | **Salles de jeux** (niveau 2, High Roller Lounge) | `Niveau2_Salles` (salon des cartes, bar), `Niveau2_PokerRoom` (20 tables huit américain et rami), `Niveau2_SalonsChampions`, `Niveau2_Decoration` |
| 58 à 78 | **Salle des cartes** (niveau 3, Diamond Club) | `Niveau3_SalleCartes` (12 tables de 4 à 10 places), `Niveau3_Poker` (4 salons privés I à IV), `Niveau3_DiamondClub` |
| 78 à 101 | **Étage VIP** (niveau 4, VIP Lounge) | `Niveau4_VIP` (bar, espaces SILVER, GOLD et DIAMOND, 4 suites, terrasse), `Niveau4_Luxe` (salon de jeu privé, mur des compagnons, Alfred), `Niveau4_Salons` |
| 99,5 à 140 | **Grand Palace** (toit) | `GrandPalace` : toit (arcades, bistrot, transats, palmiers) et pavillon |

Autres zones reconnues par `ZonePour` :
- **Neon District** : X 130 à 254, Z −90 à 90 ;
- **The Vault** : X ±41, Z ±31, Y −62 à −34 ;
- **Jardin du casino** : X −311 à −161, Z −204 à 99 ;
- **Esplanade** : |X| < 70, Z −330 à −100.

Circulation :
- escaliers 0 à 3, nord, sud, est et ouest (`Escaliers`) ;
- ascenseurs Est et Ouest par téléportation (`AscenseursTeleport`). Les anciens ascenseurs mobiles sont rangés dans `ServerStorage.AscenseursRetires`.

## L'Aile Prestige ✅

Elle se trouve dans `Workspace.GrandCasino.AilePrestige` (≈ 9 900 descendants) et remplace l'ancien centre commercial, rangé dans `ServerStorage.AvantAilePrestige`.

- **Structure, Porche, EscalierPrincipal, Extérieur :**
  - quatre façades ;
  - coupole de l'atrium ;
  - enseignes.
- **Intérieur :**
  - Vestibule ;
  - Grande Galerie ;
  - Atrium, avec grand escalier, mezzanine et balcon.
- **Salons :**
  - `Rubis` : X −256 à −170, Z 118 à 158,2, Y −2 à 24. Voir [[Salon Rubis]].
  - `Saphir` : X −256 à −170, Z 181,8 à 230, Y −2 à 24. Il occupe l'ancien volume prévu pour l'Émeraude. Voir [[Salon Saphir]].
- **Plateaux 3D des mini-jeux :** ils sont construits localement, loin au-dessus des salons.
  - Ruby Prism : (−213, 720, 138) ⚠️ ;
  - Sapphire Tactics : (−213, 760, 206).

Plans d'origine (images de travail du 23/11 et du 29/11/2026, non copiées dans le dépôt) :
- plan à 2 niveaux de l'aile ;
- plan du Salon Rubis ;
- plan vu de dessus du Salon Saphir.

## La ville ✅

`Ville` contient :
- `Sol`, `Routes`, `Trottoirs`, `Marquages`, `Signalisation` (feux animés par `ClientFeux`, cycle de 54 s) ;
- `Place` (deux grandes fontaines) ;
- `Parkings` (Principal, VIP, Couvert, Central ; environ 3 000 pièces de voitures) ;
- `Batiments` (80 immeubles de quartiers, passerelles, hôtel GRAND PALACE) ;
- `MobilierUrbain` ;
- `Decor` ;
- `Neons` (13 arches, portail de bienvenue, anneaux de palmiers ; animés par `ClientVegas`) ;
- `ArriereCasino` (théâtre GRAND SHOW) ;
- `Densification` (petits parcs et jardins) ;
- `JardinJeux` (labyrinthe, échecs géants, trampolines, manège, lanternes, pergola, étang, serre, pique-nique) ;
- `Cloture` ;
- `EntreeCasino` (9 arches, obélisques, parvis, podiums de voitures, jardins) ;
- `MontagnesLointaines`.

## Décors retirés (rangés, non supprimés) ✅

Voir [[ServerStorage, archives et retour arrière]] : ancien niveau 1, première version du Grand Palace, ancien Neon District, allées rangées, anciens ascenseurs, anciens œufs, anciennes fontaines, etc.

> [!warning] Point non vérifié
> Les coordonnées précises des bornes et des points d'apparition n'ont pas été relevées pour cette note. Pour toute construction, suivre la méthode décrite dans [[Règles permanentes de travail]] : analyse de la zone, collisions, passages.
