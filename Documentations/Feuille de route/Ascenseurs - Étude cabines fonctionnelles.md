---
type: etude-technique
statut: realise
maj: 2026-12-16
source: Studio (version 464, mesures du 15/12/2026), script `AscenseursTeleport` (lu dans Studio et dans Scripts/), message du propriétaire (section 03 bis, D-70)
tags: [grand-casino, zone/casino, zone/hall, ascenseurs, multijoueur, statut/proposition]
---

# Ascenseurs : étude des cabines fonctionnelles multijoueurs

Retour : [[Hall - Section 03 bis (finitions et identité)]] · [[Feuille de route]] · Problèmes : [[Problèmes connus]] (K-44) · Bugs : [[Bugs - Index]] (B-41).

> [!note] Suite (16/12/2026)
> L'option C a été réalisée en J1 à J4 : J1 à J3 dans [[Ascenseurs - Plan technique option C]], J4 et bilan de clôture dans [[Ascenseurs - J1 à J4 (cabines collectives)]]. Cette étude est conservée comme historique.

> [!note] Suite (D-74, 15/12/2026)
> Le propriétaire valide le **principe de l'option C** (voyage collectif, tableau d'étages dans la cabine). Plan détaillé : [[Ascenseurs - Plan technique option C]]. **Aucun script modifié avant son accord sur ce plan.**

> [!warning] Proposition, rien n'est appliqué
> Le propriétaire a demandé cette étude **avant toute intervention** (D-70) : « Ne modifie pas encore leur fonctionnement structurel. Présente-moi les solutions possibles, leurs avantages et leurs risques avant intervention. »
> Le fonctionnement actuel est **inchangé**. La section 03 bis n'a touché qu'à l'habillage (cadres des vantaux, pilastres, éventails, sens d'un motif).

## 1. Ce qui existe aujourd'hui ✅ (vérifié dans Studio, version 464)

| Élément | Constat |
|---|---|
| Script serveur | `ServerScriptService.AscenseursTeleport` : **téléportation**, pas de cabine mobile |
| Échanges | `ReplicatedStorage.AscenseurRemotes` : `Ouvrir` (menu des étages), `Fondu` (écran noir), `Aller` (RemoteFunction, choix de l'étage) |
| Client | `StarterPlayer.StarterPlayerScripts.ClientAscenseurs` |
| Ascenseurs | 2 : `Ascenseur_Est` et `Ascenseur_Ouest` (attributs `SensX` = ±1, `CentreZ` = −25), 80 pièces chacun |
| Cage (`Puits`) | x 36,5 → 45,5 ; z −29,5 → −20,5 ; y 0 → 102,5 ; 38 pièces, toutes solides |
| Cabine | **au rez-de-chaussée seulement** : 7,2 × 9 × 7,2 studs, 12 pièces dont 4 solides |
| Portes | 5 paires (`Portes0` à `Portes4`, une par niveau), vantaux qui glissent de 2,8 studs (attribut `ZFerme`) |
| Appels | `BoutonAppel0` à `BoutonAppel4` (attribut `Niveau`), `ProximityPrompt`, portée 16 studs |
| Hauteur d'étage | 20 studs, 5 niveaux (0 à 4) |
| Accès | `Zones.PeutAllerEtage` côté serveur, `Zones.Refus` en cas de refus |
| Déroulé | verrou `occupe[joueur]` → fondu → 0,7 s → téléportation du `HumanoidRootPart` devant les portes d'arrivée → portes ouvertes 2,5 s → fermeture |
| Anciens ascenseurs mobiles | rangés dans `ServerStorage.AscenseursRetires` (`Ascenseur_NW` et `Ascenseur_SW`, 108 pièces chacun) après **B-41** (joueurs coincés) |
| Sécurité aux étages | la cage est vide aux niveaux 1 à 4 ; le garde-corps du balcon passe devant les portes (**K-44**) |

Points forts du système actuel : simple, sûr, serveur seul juge de l'accès, aucun joueur ne peut rester dans une cage. Point faible : peu crédible (la cabine n'existe qu'en bas, portes barrées par le garde-corps aux étages, voyage individuel).

## 2. Ce que demande le propriétaire

Cabines **multijoueurs** avec portes coulissantes, indicateurs d'étage, appels, synchronisation entre joueurs, gestion des accès VIP et protection contre les chutes.

## 3. Trois solutions

### A. Cabine-décor à chaque étage, voyage toujours individuel

On garde la téléportation telle quelle. On ajoute une cabine **fixe** identique derrière les portes de chaque étage, des indicateurs lumineux et un retour visuel aux boutons. On ouvre le garde-corps devant les portes.

| Avantages | Risques et limites |
|---|---|
| Effort faible (environ une séance), script serveur presque inchangé | Toujours un voyage **par joueur** : deux amis montent séparément |
| Plus de cage vide : la porte s'ouvre sur un plancher, K-44 résolu | « Synchronisation » purement visuelle |
| Aucun risque de blocage (B-41) | Indicateurs décoratifs (aucune vraie cabine à suivre) |
| Coût : environ +96 pièces (4 cabines × 2 ascenseurs × 12) | |

### B. Vraies cabines mobiles dans la cage

Une cabine physique par ascenseur monte et descend réellement. Le serveur gère une file d'appels (algorithme « collectif sélectif » : la cabine dessert dans l'ordre les étages demandés sur son trajet). Portes palières et portes de cabine sont synchronisées, les indicateurs suivent la position réelle.

**Points techniques à résoudre :**
- **Transport des personnages :** un personnage est simulé par son propre client. Une pièce ancrée déplacée par `CFrame` ne l'emporte pas : il glisse, traverse le plancher ou tombe. Il faut :
  - soit une cabine **non ancrée** guidée par un `PrismaticConstraint`, avec le serveur comme propriétaire réseau ;
  - soit une cabine ancrée animée image par image, qui reçoit une `AssemblyLinearVelocity` égale à sa vitesse.
  - Essai du 15/12/2026 (Edit) : déplacer la pièce de base par `CFrame` entraîne bien les pièces soudées ; par `Position`, non. Il faut donc déplacer la cabine avec `PivotTo`.
- **Saccades :** sans simulation locale, chaque client voit la cabine à ~20 Hz. Solution : le serveur publie l'état (`EtageDepart`, `EtageArrivee`, `HeureDepart`) et chaque client anime sa copie à partir de `workspace:GetServerTimeNow()`. Le personnage, lui, reste soumis à la vraie cabine du serveur. C'est délicat et source de rebonds.
- **Accès VIP dans une cabine partagée :** si un joueur autorisé choisit le niveau 4 alors qu'un joueur non autorisé est à bord, le serveur doit l'empêcher de sortir. Il faut alors une barrière par joueur (groupes de collision par joueur) ou interdire l'arrêt quand un occupant n'est pas autorisé. C'est complexe et frustrant.
- **Protection contre les chutes :** portes palières solides tant que la cabine n'est pas à l'étage (verrouillage), plafond de cage, filet au fond (contact → retour au palier du rez-de-chaussée), contrôle régulier « joueur dans la cage hors de la cabine → palier le plus proche ».
- **Triche :** sauter sur le toit de la cabine, bloquer les portes, rester dans la cage. Le serveur doit vérifier les positions et ne jamais faire confiance au client.

| Avantages | Risques et limites |
|---|---|
| Expérience la plus crédible, vraie synchronisation | **Risque élevé** de revivre B-41 (joueurs coincés, éjectés, tombés) |
| Indicateurs réels, attente réelle | Effort élevé (plusieurs séances), réécriture du serveur et du client |
| | Essais **à plusieurs joueurs réels** obligatoires (intervention du propriétaire), latence à simuler |
| | Gestion VIP compliquée dans une cabine partagée |
| | Attente de la cabine : peut gêner 60 à 80 joueurs avec seulement 2 cabines |

### C. Solution hybride : voyage collectif par téléportation entre cabines jumelles (recommandée 💡)

Une cabine **identique** se trouve derrière les portes de chaque étage (comme A). Le voyage devient **collectif** :
1. Le joueur appelle la cabine : les portes de son étage s'ouvrent sur la cabine.
2. Les joueurs entrent ; l'un d'eux choisit l'étage sur le tableau intérieur (ou sur le menu actuel).
3. Les portes se ferment ; le serveur relève les joueurs **présents dans le volume de la cabine**.
4. Il vérifie l'accès **joueur par joueur** (`Zones.PeutAllerEtage`). Les joueurs refusés restent dans la cabine de départ, dont les portes se rouvrent, avec le message habituel.
5. Fondu, son et indicateur qui défile (« 1 … 2 … 3 »), puis tous les joueurs autorisés sont placés **à la même position relative** dans la cabine jumelle de l'étage d'arrivée, portes fermées.
6. Les portes s'ouvrent.

**Variante C2 (plus réaliste) :** le serveur suit une cabine **virtuelle** unique par ascenseur (étage courant, déplacement de 2 s par étage). Un appel depuis un autre étage fait patienter le temps du « trajet », avec l'indicateur qui suit. C'est plus crédible, mais avec de l'attente.

| Avantages | Risques et limites |
|---|---|
| Voyage **à plusieurs**, indicateurs et appels crédibles | Une cabine par étage : un œil attentif peut voir deux groupes partir « en même temps » (sauf en C2) |
| **Aucune cage vide** : plancher à chaque étage, garde-corps devant les portes retirable (K-44 résolu) | Le script serveur doit être **étendu** (archivage préalable) ; le client aussi (tableau intérieur) |
| Pas de pièce mobile : aucun risque de type B-41 | Détection des occupants à fiabiliser (volume de cabine, joueurs en train de sauter) |
| Accès VIP vérifié **par joueur**, sans barrière spéciale | Essai à deux joueurs souhaitable (intervention du propriétaire) |
| Réutilise la logique actuelle (fondu, téléportation, portes) | |
| Coût : environ +96 pièces, 0 lumière réelle de plus (indicateurs en Neon) | |
| Effort moyen (une à deux séances) | |

## 4. Comparaison

| Critère | A | B | C (C2) |
|---|---|---|---|
| Crédibilité | ★★ | ★★★★★ | ★★★★ |
| Voyage à plusieurs | Non | Oui | Oui |
| Protection contre les chutes | Excellente | À construire (risquée) | Excellente |
| Risque de blocage (B-41) | Nul | Élevé | Très faible |
| Accès VIP | Inchangé | Complexe | Simple (par joueur) |
| Charge serveur et réseau | Nulle | Moyenne | Faible |
| Pièces ajoutées | ≈ 96 | ≈ 60 + mécanismes | ≈ 96 (+ tableau intérieur) |
| Effort | Faible | Élevé | Moyen |
| Essais nécessaires | 1 joueur | Plusieurs joueurs réels + latence | 1 joueur + idéalement 2 |

## 5. Recommandation 💡

**Solution C**, en **C2** si le propriétaire préfère le réalisme d'une cabine unique, avec ces règles :
- archivage de `AscenseursTeleport` et `ClientAscenseurs` dans `ServerStorage.AncienneVersionScripts` (suffixe `_AvantCabines`) ;
- garde-corps devant les portes **rangé** dans `ServerStorage`, jamais supprimé, et remplacé par la cabine jumelle ;
- portes palières **solides** à tout moment (le joueur ne passe que si la cabine est là, ce qui est toujours le cas en C) ;
- tableau intérieur lisible sur téléphone (boutons d'étage grisés si l'accès est refusé, comme aujourd'hui) ;
- essais : un joueur en Play isolé, puis à deux joueurs avec le propriétaire (« Serveur local, 2 joueurs ») ;
- retour en arrière : module de bascule sur le modèle de `HallS03bis_Bascule`.

La solution B reste possible plus tard, si le propriétaire tient à une vraie cabine mobile. Elle demanderait d'abord une maquette isolée, hors du hall.

## 6. Questions pour le propriétaire

1. Solution A, B, C ou C2 ?
2. Tableau d'étages **dans la cabine** (plus réaliste) ou menu actuel conservé (plus simple sur téléphone) ?
3. Les joueurs refusés pour un étage VIP : les laisser dans la cabine de départ, portes rouvertes (proposé) ?
