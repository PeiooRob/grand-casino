---
type: feuille-de-route
statut: proposition
maj: 2026-12-15
source: Studio (version 481, lecture seule), scripts AscenseursTeleport (eb58b3b3) et ClientAscenseurs (e0a01934), module Zones ; message du propriétaire (D-74)
tags: [grand-casino, zone/casino, zone/hall, ascenseurs, multijoueur, statut/proposition]
---

# Ascenseurs : plan technique de l'option C (voyage collectif)

Retour : [[Ascenseurs - Étude cabines fonctionnelles]] · [[Hall - Section 03 bis (finitions et identité)]] · Décision : [[Décisions validées]] (D-74) · Problèmes : [[Problèmes connus]] (K-44) · Bugs : [[Bugs - Index]] (B-41).

> [!warning] Plan à valider, rien n'est programmé
> Le propriétaire a validé le **principe** de l'option C (D-74) et demande ce plan **avant toute modification des scripts** : « Prépare d'abord le plan technique détaillé des ascenseurs et attends mon accord avant de modifier leurs scripts. »
> Les ascenseurs fonctionnent toujours comme avant (téléportation individuelle).
> **15/12/2026 (D-75)** : plan transmis en entier au propriétaire dans la conversation, à sa demande ; **examen et validation définitive attendus**. Rien n'est commencé.

## 1. Demande du propriétaire (D-74)

- Voyage **collectif** et **tableau d'étages interactif dans la cabine**.
- **Portes coulissantes animées**, **indicateur lumineux**, **son d'arrivée** et **courte simulation du déplacement**.
- Chaque joueur **choisit librement** de participer au trajet.
- À prévoir : **destinations différentes**, **départs simultanés**, **déconnexions**, **réapparitions**, **joueurs qui entrent pendant la fermeture** et **refus VIP individuels**.
- Les joueurs refusés **restent au départ**, portes **rouvertes**, avec une **explication claire**.
- **Aucun risque de chute, de blocage ou de contournement des accès.**

## 2. Existant vérifié (15/12/2026, version 481) ✅

| Élément | Constat |
|---|---|
| Serveur | `ServerScriptService.AscenseursTeleport` (92 lignes, `eb58b3b3`, copie `Scripts/` identique) : bouton d'appel → menu → fondu → téléportation du joueur seul devant les portes d'arrivée |
| Client | `StarterPlayerScripts.ClientAscenseurs` (59 lignes, `e0a01934`, identique) : menu des étages (ScreenGui) et fondu |
| Échanges | `ReplicatedStorage.AscenseurRemotes` : `Ouvrir`, `Fondu` (RemoteEvent), `Aller` (RemoteFunction) |
| Accès | `Zones.PeutAllerEtage(joueur, niveau)` et `Zones.Refus(joueur, niveau)` ; zones par étage : 1 Arcade, 2 High Roller Lounge, 3 Diamond Club, 4 VIP Lounge |
| Contrôle de position | `Zones` renvoie dans le hall (0 ; 4 ; −40), toutes les 1,5 s, tout joueur présent dans une zone non débloquée, sauf dans la cabine du rez-de-chaussée (`dansCabine`). Ce contrôle ne regarde que l'intérieur du casino (\|x\| < 121, \|z\| < 101, −2 < y < 102) |
| Ascenseurs | `Ascenseur_Est` (`SensX` = 1) et `Ascenseur_Ouest` (−1), `CentreZ` = −25 ; puits x 36,5 → 45,5 (Est) ; 5 niveaux de 20 studs |
| Cabine | une seule, au rez-de-chaussée : 7,2 × 8,6 × 7,2, plancher granite, parois **vitrées** (transparence 0,5), 5 voyants d'étage en Neon, 12 pièces |
| Portes | `Portes0` à `Portes4` : 2 vantaux de 3 × 7,5 (x = 45 pour l'Est), glissement de 2,8 studs, animés **par le serveur** (TweenService) |
| Boutons | `BoutonAppel0` à `4` en (45,7 ; 4 + 20 n ; −19,8), invite à 16 studs |
| Cage | vitrée (transparence 0,72) et habillée sur 4 faces (D-71, décor seulement) |
| Garde-corps | K-44 : aux niveaux 1 à 4, le garde-corps du balcon passe devant les portes |
| Diffusion | `StreamingEnabled` actif |

## 3. Principe retenu : cabines jumelles et cabine de transit

- **Une cabine identique derrière les portes de chaque étage** (8 nouvelles : niveaux 1 à 4 × 2 ascenseurs), plus la cabine existante du rez-de-chaussée. Aucune pièce ne bouge dans la cage : **aucun risque de type B-41**.
- **Une cabine de transit** par trajet en cours, prise dans une réserve (4 par ascenseur), placée **hors du casino**, loin sous la ville (y ≈ −250, sous le Vault qui descend à y −64 ; limite de destruction des chutes à −500 ; aucune zone de `CasinoConfig` à cet endroit, vérifié) et fermée de toutes parts. Elle est identique à l'intérieur d'une cabine.
- Au départ, les passagers passent **instantanément** dans la cabine de transit. **La cabine de départ est libérée tout de suite** : les portes se rouvrent pour les joueurs restés (refusés ou non-participants), comme le demande le propriétaire.
- Pendant la simulation, les passagers sont dans le transit : portes fermées, indicateur qui défile, son du moteur. Puis ils sont placés dans la cabine d'arrivée, portes fermées, et les portes s'ouvrent.
- **Pourquoi le transit** : sans lui, la cabine de départ serait occupée pendant tout le trajet. Les joueurs restés y seraient enfermés, et deux groupes qui échangent leurs étages (0 → 3 et 3 → 0) s'attendraient l'un l'autre indéfiniment.

## 4. Déroulé d'un trajet (durées proposées)

| Étape | Durée | Ce qui se passe |
|---|---|---|
| 1. Appel | — | Invite « Appeler l'ascenseur » sur le bouton du palier. Les portes s'ouvrent sur la cabine de l'étage |
| 2. Ouverture | 0,8 s | Vantaux palier et cabine animés **côté client** (fluide) ; carillon doux |
| 3. Embarquement | portes ouvertes tant que quelqu'un est dans la cabine ou le seuil (8 s si vide) | Tableau des étages actif pour les joueurs **dans** la cabine |
| 4. Choix | — | Chaque joueur choisit **son** étage (tableau mural ou menu). Sans choix, il ne part pas. Voyants : étages autorisés en or, interdits avec cadenas (propres à chaque joueur) |
| 5. Annonce de départ | 3 s après le premier choix | Compte à rebours sur l'indicateur, bip ; les autres peuvent encore choisir ; chaque nouveau choix ne relance pas le délai (pas de blocage) |
| 6. Fermeture | 0,8 s | Si un joueur est dans le **seuil** : réouverture (2 fois au plus), puis fermeture |
| 7. Départ | instantané | Le serveur relève les joueurs **dans** la cabine, vérifie **chacun** (accès, choix, vivant, encore connecté) et envoie les passagers dans le transit |
| 8. Réouverture au départ | 0,8 s | S'il reste des joueurs (refusés ou sans choix), les portes de départ se rouvrent ; message aux refusés |
| 9. Simulation | 1,5 s + 0,6 s par étage (0 → 4 : 3,9 s) | Indicateur qui défile (1… 2… 3…), son du moteur, légère vibration de caméra (désactivable) |
| 10. Arrivée | 0,3 s | Passagers placés dans la cabine d'arrivée, portes fermées, **à des places distinctes** |
| 11. Ouverture à l'arrivée | 0,8 s | Carillon d'arrivée (son 3D sur le palier), nom de l'étage, portes ouvertes 4 s minimum |

Durée totale d'un trajet 0 → 4 : environ 9 s (contre 3,2 s aujourd'hui), dont 3 s d'attente des autres joueurs.

## 5. Cas particuliers

| Cas | Traitement |
|---|---|
| **Destinations différentes** | Chaque passager a sa destination. Un même départ peut envoyer 3 joueurs au niveau 2 et 2 au niveau 4 : un transit par destination, simulations de durées différentes |
| **Départs simultanés** | Chaque cabine jumelle est indépendante : les 10 cabines peuvent partir en même temps |
| **Même destination depuis plusieurs étages** | Les groupes arrivent ensemble si la place suffit (9 places) ; sinon le second groupe arrive après le premier (le transit dure un peu plus, invisible pour lui) |
| **Cabine d'arrivée occupée** (joueurs en train d'embarquer) | L'arrivée attend que la cabine se vide ou parte (4 s au plus) ; au-delà, les passagers arrivent quand même, aux places libres |
| **Échange croisé** (0 → 3 et 3 → 0) | Pas d'attente mutuelle grâce au transit (les deux cabines sont libérées au départ) |
| **Joueur qui entre pendant la fermeture** | Dans le seuil : réouverture. Entièrement entré : il peut encore choisir jusqu'à la fermeture complète ; sinon il reste au départ (portes rouvertes) |
| **Joueur qui saute** au moment du relevé | Volume de détection haut (plancher → plafond) et marge de 0,5 stud |
| **Capacité** | 9 places numérotées (grille 3 × 3) ; au-delà, le tableau affiche « Cabine complète » pour les suivants, qui partent au trajet suivant |
| **Refus VIP individuel** | Vérifié au choix **et** au départ (`Zones.PeutAllerEtage`). Le joueur refusé reste au départ, portes rouvertes, avec le message existant de `Zones.Refus` et une ligne propre à l'ascenseur (« Accès réservé au … : … ») |
| **Déconnexion** | Retiré de la liste au départ ou pendant le transit (`PlayerRemoving`) ; aucune place ne reste réservée |
| **Mort, réinitialisation, réapparition** pendant le trajet | `CharacterRemoving` : retiré du trajet ; le nouveau personnage apparaît normalement |
| **Joueur inactif dans une cabine** | Les portes restent ouvertes ; après 60 s sans choix, il est placé sur le palier (doucement, devant les portes) pour libérer la cabine |
| **Clics répétés, menus forgés** | Limite de 0,3 s par joueur ; arguments vérifiés (nom d'ascenseur connu, niveau entier 0 à 4, joueur réellement dans cette cabine) |
| **Perte de diffusion** (StreamingEnabled) | Cabines jumelles et transit en `ModelStreamingMode = Persistent` (toujours chargés, quelques dizaines de pièces) ; `RequestStreamAroundAsync` avant l'arrivée |

## 6. Sécurité : aucune chute, aucun blocage, aucun contournement

- **Le serveur décide de tout** : relevé des passagers, accès, positions de départ et d'arrivée. Le client ne fait qu'afficher et demander.
- **Accès** : `Zones` n'est **pas modifié**. Une cabine jumelle d'un étage réservé n'est atteignable que par un trajet autorisé ; un joueur non autorisé qui s'y trouverait quand même est renvoyé par le contrôle de position existant (seule la cabine du rez-de-chaussée en est exemptée, comme aujourd'hui). Le transit est hors du casino : le contrôle ne s'y applique pas, mais personne n'y entre sans le serveur.
- **Chutes** : plancher de cabine à chaque niveau, **seuil** comblant l'écart palier-cabine, vantaux palier toujours solides fermés. **Filet de sécurité** : toutes les 0,5 s, un joueur dans le puits mais hors cabine et hors transit est replacé sur le palier autorisé le plus proche (sinon le hall).
- **Blocages** : aucune pièce mobile sous les joueurs ; les portes ne se ferment jamais sur un joueur dans le seuil (2 réouvertures, puis le joueur est poussé côté palier) ; arrivée plafonnée à 4 s d'attente.
- **Portes** : la position finale et la collision restent décidées par le serveur ; seule l'animation est faite par les clients (au lieu de TweenService côté serveur, saccadé).
- **Garde-corps K-44** : rangé dans `ServerStorage` (jamais supprimé), remplacé par le seuil de chaque cabine.

## 7. Échanges client-serveur

| Nom | Type | Sens | Contenu |
|---|---|---|---|
| `Ouvrir` (existant) | RemoteEvent | serveur → client | ouverture du menu, conservé pour le choix sans tableau mural |
| `Choisir` (nouveau) | RemoteEvent | client → serveur | ascenseur, destination. Pas de RemoteFunction : réponse par `Retour` |
| `Retour` (nouveau) | RemoteEvent | serveur → client | choix accepté, refus (motif), cabine complète |
| `Trajet` (nouveau) | RemoteEvent | serveur → passagers | départ, arrivée, heure de départ (`GetServerTimeNow`), durée, nom de l'étage |
| Attributs des cabines | réplication | serveur → tous | `Etat` (repos, ouverte, départ, …), `Compte` (fin du compte à rebours), `PortesOuvertes` |
| `Fondu`, `Aller` (existants) | — | — | conservés dans l'archive, plus utilisés par le nouveau client |

Un trajet produit environ 5 messages par passager. Aucun envoi image par image.

## 8. Interface et ressenti

- **Tableau mural** dans chaque cabine : une interface dessinée par **chaque client**, posée sur le panneau, avec les 5 étages, des cadenas propres au joueur et l'étage actuel. Cliquable à la souris et au doigt.
- **Invite « Choisir l'étage »** sur le tableau : ouvre le menu actuel, adapté (manette, petits écrans).
- **Indicateurs lumineux** : au-dessus de chaque porte de palier (les enseignes « Ascenseur » actuelles peuvent l'accueillir) et dans la cabine : numéro d'étage et flèche, en Neon (aucune lumière réelle ajoutée).
- **Sons** : bip de fermeture, moteur doux pendant la simulation, carillon d'arrivée en 3D sur le palier. Sons à choisir dans les ressources autorisées pour le jeu, et à faire écouter au propriétaire.
- **Visibilité** : à travers la cage vitrée, on verrait 5 cabines empilées. Chaque client n'affiche donc que la cabine de **son** étage (masquage local des autres). Vu de l'atrium, il n'y a qu'une cabine, à votre niveau.
- **Décor des cabines** : Art déco, dans la famille du hall (marbre noir, laiton brossé, velours bordeaux pour une banquette d'appoint en option). Maquette présentée avant la construction des 8 cabines.

## 9. Fichiers et objets touchés (après accord seulement)

- **Archives** avant toute modification : `AscenseursTeleport_AvantCabines` et `ClientAscenseurs_AvantCabines` dans `ServerStorage.AncienneVersionScripts`, avec `ParentOrigine` et `NomOrigine`.
- **Nouveaux modules** :
  - `ServerScriptService.AscenseursCabines` : machine d'états des cabines, trajets, réserve de transit, filet de sécurité ;
  - `ServerScriptService.AscenseursCabines.Ordonnanceur` : module pur (sans Roblox) qui décide des arrivées (places, capacité, attente), testable à part ;
  - `ReplicatedStorage.AscenseursConfig` : durées, capacité, options (vibration) ;
  - client : `StarterPlayerScripts.ClientAscenseurs` réécrit (tableau, indicateurs, portes, sons, visibilité), l'ancien étant archivé.
- **Inchangés** : `Zones`, `CasinoConfig`, profils, économie, règles d'accès.
- **Construction** : 8 cabines jumelles (≈ 20 pièces chacune avec le tableau et le seuil) et 8 cabines de transit (≈ 14 pièces), soit environ **270 pièces**, **0 lumière réelle**.
- **Retour en arrière** : module `ServerStorage.AscenseursCabines_Bascule` (réactive l'ancien script, range les cabines, remet le garde-corps). Ordre de retour : ascenseurs, puis mobilier, puis section 03 bis, etc.

## 10. Performances et 60 à 80 joueurs

- **Serveur** : une boucle à 10 Hz seulement quand une cabine est active (relevé de volumes : quelques boîtes par cabine) ; filet de sécurité à 2 Hz sur les joueurs proches des puits. Coût négligeable devant les systèmes existants.
- **Réseau** : environ 5 messages par passager et par trajet, plus quelques attributs par cabine.
- **Rendu** : +270 pièces (0,4 % du Workspace), dont la moitié hors de vue (transit) ; masquage local des cabines des autres étages.
- **Débit** : 10 cabines × 9 places, un départ toutes les 10 s environ par cabine. Le débit théorique dépasse largement 80 joueurs par minute ; en pratique, la limite vient de la file devant les portes, que les escaliers déchargent.

## 11. Essais prévus

1. **Ordonnanceur seul** (dans Studio, sans joueur) : destinations multiples, échanges croisés, capacité, attente plafonnée, déconnexions simulées.
2. **Un joueur** (profil isolé) : chaque trajet 0 ↔ 4 sur les deux ascenseurs, choix puis abandon, entrée pendant la fermeture, saut au relevé, refus d'un étage non débloqué (profil de test sans l'accès), réinitialisation pendant le transit.
3. **Deux ou trois joueurs** (serveur local de Studio, **avec le propriétaire**) : départs simultanés, destinations différentes, refus d'un seul joueur, déconnexion pendant le trajet.
4. **Chutes** : sauts dans le seuil et contre les portes à chaque niveau.
5. **Téléphone** (simulateur) : lisibilité du tableau et de l'indicateur.

## 12. Décisions demandées au propriétaire

1. Accord sur ce plan (cabines jumelles et cabine de transit) ?
2. Durées : annonce de départ 3 s, simulation 1,5 s + 0,6 s par étage ? Vibration de caméra : oui, non, ou réglable ?
3. Capacité : 9 places par cabine ?
4. Joueur inactif dans une cabine : replacé sur le palier après 60 s ?
5. Tableau mural **et** invite « Choisir l'étage » (proposé), ou tableau seul ?
6. Masquage local des cabines des autres étages (proposé) ?
7. Ordre de réalisation proposé : **J1** cabines jumelles, seuils et visibilité (décor, sans changer le fonctionnement) → captures ; **J2** serveur et ordonnanceur avec ses essais ; **J3** tableau, indicateurs, portes animées et sons ; **J4** essai à plusieurs joueurs avec le propriétaire.
