---
type: feuille-de-route
statut: valide-J3-fait
maj: 2026-12-16
source: Studio (version 481, lecture seule ; J1 en version 485), scripts AscenseursTeleport (eb58b3b3) et ClientAscenseurs (e0a01934), module Zones ; message du propriétaire (D-74)
tags: [grand-casino, zone/casino, zone/hall, ascenseurs, multijoueur, statut/valide]
---

# Ascenseurs : plan technique de l'option C (voyage collectif)

Retour : [[Ascenseurs - Étude cabines fonctionnelles]] · [[Hall - Section 03 bis (finitions et identité)]] · Décision : [[Décisions validées]] (D-74) · Problèmes : [[Problèmes connus]] (K-44) · Bugs : [[Bugs - Index]] (B-41).

> [!warning] ~~Plan à valider, rien n'est programmé~~ Principe et paramètres validés (D-76) ; **J1 fait (version 485)** ; ~~J2 seulement après examen des captures de J1 et de ce plan complété (§ 13 à 15)~~ J1 validé, **J2 fait (D-77, version 493, § 16)** ; ~~**J3 seulement sur accord du propriétaire**~~ **J3 fait** (D-78, version 508, § 17) ; **J4 fait** (D-79, version 515) et **clôture validée** sous réserve des essais multijoueurs et matériels (D-80) ; K-59 et K-60 corrigés (version 517). Suite et point de reprise : [[Ascenseurs - J1 à J4 (cabines collectives)]]
> Le propriétaire a validé le **principe** de l'option C (D-74) et demande ce plan **avant toute modification des scripts** : « Prépare d'abord le plan technique détaillé des ascenseurs et attends mon accord avant de modifier leurs scripts. »
> ~~Les ascenseurs fonctionnent toujours comme avant (téléportation individuelle).~~ *(périmé : depuis J2, voyage collectif ; l'ancien système ne revient que par la bascule)*
> **15/12/2026 (D-75)** : plan transmis en entier au propriétaire dans la conversation, à sa demande ; ~~**examen et validation définitive attendus**. Rien n'est commencé.~~ *(périmé : examiné et validé, D-76 et D-77)*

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
- **Une cabine de transit** par trajet en cours, prise dans une réserve ~~(4 par ascenseur)~~ **dynamique : 4 par ascenseur au départ, agrandie à la demande** (§ 14, point 1), placée **hors du casino**, loin sous la ville (y ≈ −250, sous le Vault qui descend à y −64 ; limite de destruction des chutes à −500 ; aucune zone de `CasinoConfig` à cet endroit, vérifié) et fermée de toutes parts. Elle est identique à l'intérieur d'une cabine.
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
| 5. Annonce de départ | ~~3 s~~ **2,5 s** (D-76) après le premier choix | Compte à rebours sur l'indicateur, bip ; les autres peuvent encore choisir ; chaque nouveau choix ne relance pas le délai (pas de blocage) |
| 6. Fermeture | 0,8 s | Si un joueur est dans le **seuil** : réouverture (2 fois au plus), puis fermeture |
| 7. Départ | instantané | Le serveur relève les joueurs **dans** la cabine, vérifie **chacun** (accès, choix, vivant, encore connecté) et envoie les passagers dans le transit |
| 8. Réouverture au départ | 0,8 s | S'il reste des joueurs (refusés ou sans choix), les portes de départ se rouvrent ; message aux refusés |
| 9. Simulation | 1,5 s + 0,6 s par étage (0 → 4 : 3,9 s) | Indicateur qui défile (1… 2… 3…), son du moteur, vibration de caméra **très légère et désactivable, coupée si la réduction des mouvements est active** (D-76, § 13) |
| 10. Arrivée | 0,3 s | Passagers placés dans la cabine d'arrivée, portes fermées, **à des places distinctes** |
| 11. Ouverture à l'arrivée | 0,8 s | Carillon d'arrivée (son 3D sur le palier), nom de l'étage, portes ouvertes 4 s minimum |

Durée totale d'un trajet 0 → 4 : ~~environ 9 s~~ environ **8,5 s** avec l'annonce de 2,5 s (contre 3,2 s aujourd'hui).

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
- **Décor des cabines** : Art déco, dans la famille du hall (marbre noir, laiton brossé, ~~velours bordeaux pour une banquette d'appoint en option~~ **aucune banquette**, D-76). ~~Maquette présentée avant la construction des 8 cabines.~~ Construites en J1 (§ 15).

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

> [!success] Réponses du propriétaire (D-76, 15/12/2026)
> 1. ✅ Principe des cabines jumelles et des cabines de transit validé.
> 2. ✅ Annonce de départ **2,5 s** ; trajet 1,5 s + 0,6 s par étage ; vibration **très légère, désactivable, respectant la réduction des mouvements**.
> 3. ✅ Capacité **9**.
> 4. ✅ Inactivité **60 s**, avec **avertissement à 45 s**.
> 5. ✅ Tableau mural interactif **avec** invite complémentaire.
> 6. ✅ Masquage local des autres cabines.
> 7. ✅ Organisation J1 à J4 ; **J1 autorisé**, J2 après présentation des captures de J1 et du plan complété.
> Intérieur : Art déco haut de gamme, marbre noir, laiton brossé, éclairage blanc chaud, miroirs décoratifs si leur coût reste raisonnable, **aucune banquette**.

## 13. Paramètres retenus (D-76)

| Paramètre | Valeur | Mise en œuvre prévue |
|---|---|---|
| Annonce du départ | 2,5 s après le premier choix, non relancée par les choix suivants | Serveur (`AscenseursConfig.ANNONCE = 2.5`) |
| Trajet | 1,5 s + 0,6 s par étage | Serveur ; le client affiche le défilement à partir de l'heure de départ (`GetServerTimeNow`) |
| Vibration | Amplitude ≤ 0,03 stud, au démarrage et à l'arrêt seulement (0,4 s chacun), rien pendant le trajet | Client. **Coupée** si `GuiService.ReducedMotionEnabled` est vrai (propriété présente dans Studio, vérifié le 15/12/2026) ou si le joueur la désactive sur le tableau. Préférence gardée **pour la session seulement** : aucun champ ajouté au profil |
| Capacité | 9 places (3 × 3) | Serveur ; « Cabine complète » au-delà |
| Inactivité | Avertissement à **45 s** (« Choisissez un étage ou sortez »), placement doux sur le palier à **60 s** | Serveur ; temps compté depuis l'entrée dans la cabine, **pas remis à zéro** par des choix annulés (anti-abus, point 3) |
| Tableau | Tableau mural (SurfaceGui par client, souris et toucher) **et** invite « Choisir l'étage » (manette, petits écrans) | Client (J3) |
| Masquage | Chaque joueur ne voit que les cabines de son étage, **et** une cabine dont les portes sont ouvertes (la cabine « est là ») | Client : `AscenseursCabinesVisibilite` (J1) ; règle des portes ouvertes ajoutée en J3 |
| Intérieur | Marbre noir, laiton brossé, panneau lumineux blanc chaud et une lumière réelle par cabine (`LumiereCasino`), panneaux de **miroir fumé bronze**, aucune banquette | Fait en J1 (§ 15). Les vrais miroirs n'existent pas dans Roblox : un reflet (`Reflectance`) montre le ciel, ce qui a été essayé et écarté (`Tests/Ascenseurs/J1/essais-miroir/`) |

## 14. Points techniques obligatoires (D-76)

### Point 1. Réserve de transits et saturation
- **Constat** (simulation, § 14 point 9) : départs depuis le rez-de-chaussée seuls → **4** transits simultanés au plus par ascenseur ; montées et descentes mêlées (40 + 16 joueurs) → **8**. Le pire cas théorique est bien plus haut : 5 cabines × 4 destinations, et une cabine peut repartir (cycle ≥ 4,1 s) avant la fin de ses transits (≤ 8,2 s avec l'attente d'arrivée). **La réserve fixe de 4 ne suffit pas.**
- **Solution** : réserve **dynamique**. 4 transits par ascenseur sont construits d'avance (fait en J1) ; au-delà, le serveur clone le gabarit `CabineTransitGC` (≈ 35 pièces, quelques millisecondes) sur une grille à y = −250 (pas de 14 studs). **Plafond : 24 par ascenseur.** Les transits ajoutés restent en réserve (jamais détruits pendant la partie).
- **Saturation (plafond atteint)** : le départ est **différé** : les portes restent ouvertes, l'indicateur affiche « Départ imminent », nouvel essai toutes les 0,25 s. L'attente est bornée : chaque transit se libère au plus 8,2 s après son départ, et le chien de garde (point 6) libère tout transit bloqué. Un compteur `SaturationsTransit` (attribut serveur) permet de mesurer le phénomène en essai.

### Point 2. Cabine d'arrivée encore complète après 4 s
- **Aucun chevauchement** : un passager n'est placé que sur une **place libre**, vérifiée par le serveur (`GetPartBoundsInBox` de la place, aucun personnage ni pièce solide).
- **Après 4 s** : les passagers sans place arrivent **sur le palier**, devant les portes, sur une grille de 12 emplacements prédéfinis (pas de 2,5 studs, entre 3 et 9 studs des portes), chacun vérifié libre ; puis une seconde couronne de 12 ; en dernier recours, le point sûr de l'étage (attribut `PointSur`, vérifié de même). Message : « Cabine complète : arrivée sur le palier ». **Aucune attente au-delà de 4 s.**
- Simulation : avec 40 montées et 16 descentes simultanées, ce repli touche **0,35 joueur par épisode en moyenne (6 au pire sur 500)** : rare, mais il doit exister.

### Point 3. Portes : aucun blocage volontaire, jamais de fermeture sur un avatar
- **Jamais sur un avatar** : pendant l'animation (0,8 s), les vantaux sont **sans collision** (animation seulement). L'état « fermé » solide est un **rideau invisible fixe** dans le plan de la porte, activé par le serveur **seulement si le volume du seuil est vide** au même instant. Un rideau fixe ne pousse et n'écrase personne.
- **Réouverture** si quelqu'un entre dans le seuil pendant la fermeture : **2 fois au plus par cycle**.
- **Anti-blocage** : au 3ᵉ blocage, le ou les joueurs du seuil sont **déplacés doucement côté palier** (1,5 stud, jamais vers la cabine), avec le message « Merci de ne pas bloquer les portes », puis la fermeture reprend. Pendant 10 s, ce joueur ne provoque plus de réouverture : s'il revient dans le seuil pendant une fermeture, il est de nouveau replacé sur le palier.
- **Choix et annulations répétés** : limite de 0,3 s entre deux demandes et de 10 changements par cycle ; l'annonce de 2,5 s n'est **jamais relancée** ; l'inactivité est comptée depuis l'entrée (point 4 du § 13).
- Durée maximale pendant laquelle un joueur peut retenir un départ : environ 2,5 + 3 × 0,8 ≈ **5 s**.

### Point 4. Transits, limites verticales, StreamingEnabled et contrôles de zones (vérifié en J1 ✅)
- `FallenPartsDestroyHeight` = −500 ; aucune pièce sous y = −100 ; aucun terrain entre −260 et −240 (lecture des voxels) : y = −250 est libre et au-dessus de la limite de destruction.
- `Zones` ne contrôle que l'intérieur du casino (y > −2) ; volumes de `CasinoConfig` : Vault y −62 à −34, Palace y 99,5 à 140, Neon y −2 à 30 → **aucun** ne contient les transits.
- **Essai réel (Play, profil isolé)** : joueur placé dans `Transit_Est_1` pendant plus de 30 s : y stable (−245,95), santé 100, `GameplayPaused = false`, **aucun renvoi** par le contrôle de zones ; `RequestStreamAroundAsync` en 0,03 s ; transits en `ModelStreamingMode = Persistent`.
- ⚠️ **Constat** : à y = −250, `ClientLumiereCasino` applique l'éclairage **extérieur** (nuit) : la cabine de transit est très sombre (`Tests/Ascenseurs/J1/transit/D01`). Avec l'éclairage du casino, simulé localement, elle ressemble aux autres cabines (`D02`). **Correction proposée pour J2** : ajouter le volume des transits aux volumes « intérieur » de `ClientLumiereCasino` (une condition, script archivé avant). C'est la modification d'un script existant **hors ascenseurs** : **à valider par le propriétaire**. Sinon, solution de repli sans toucher ce script : éclairage propre plus fort dans les transits (moins fidèle).

### Point 5. Masquage : ni avatar flottant, ni élément invisible gênant (vérifié en J1 ✅)
- Masquage **local et visuel seulement** (`LocalTransparencyModifier`) : collisions, accès et serveur inchangés.
- Au rez-de-chaussée, seules les cabines du rez-de-chaussée sont visibles (captures `A01` et `A02`) ; au niveau 2, seules celles du niveau 2 (`A03`).
- **Personnages** : tout personnage (joueur ou non) dont la racine est **dans** une cabine masquée est masqué, nom compris (vérifié avec un personnage non joueur dans la cabine du niveau 1, vu du rez-de-chaussée, et dans celle du rez-de-chaussée, vu du niveau 2) ; un joueur sur le seuil ou sur le palier reste visible.
- **Lumières** des cabines masquées éteintes (`Desactivee`, géré par `GestionLumieres`).
- **Éléments invisibles gênants** : une cabine masquée n'est atteignable que par ses portes, qui ne s'ouvrent qu'à son étage, où elle est visible. En J1, les cabines des étages restent derrière le garde-corps K-44.
- Reste à faire en J3 : afficher aussi une cabine **dont les portes sont ouvertes** (sinon, vu d'un autre étage, on verrait des portes ouvertes sur un puits vide).

### Point 6. Récupération automatique
- **Chaque trajet est un enregistrement serveur** (joueur, départ, destination, transit, échéance) ; chaque étape est protégée par `pcall`.
- **En cas d'erreur, ou d'échéance dépassée de 6 s** (chien de garde à 1 Hz), le joueur est **récupéré** : palier de destination s'il est autorisé et qu'une place est libre, sinon palier de départ, sinon le hall (0 ; 4 ; −40). Le client reçoit `Trajet{fin}` et retrouve aussitôt caméra, interface et commandes.
- **Filet de sécurité à 2 Hz** : un joueur dans la zone des transits **sans trajet actif** depuis plus de 1 s est récupéré ; un joueur dans un puits hors cabine est replacé sur le palier autorisé le plus proche.
- **Côté client** : le serveur ne bloque jamais les commandes. Si l'arrivée n'est pas reçue dans la durée prévue + 8 s, le client rend seul caméra et commandes, puis envoie une demande `Secours` que le serveur vérifie.
- **Chargement** : `RequestStreamAroundAsync` (3 s au plus) avant l'arrivée ; les cabines sont persistantes, donc le plancher est toujours là.
- **Panne du nouveau système** : `AscenseursTeleport` est conservé, **désactivé** ; si `AscenseursCabines` échoue à son démarrage (`pcall`), il réactive l'ancien système de téléportation et le signale dans la console. Les joueurs ne restent jamais sans ascenseur.
- Mort, réinitialisation ou déconnexion pendant un trajet : retrait immédiat de l'enregistrement (`CharacterRemoving`, `PlayerRemoving`) ; le transit est libéré.

### Point 7. Modifier ou annuler sa destination
- Toucher un autre étage sur le tableau **remplace** la destination ; toucher l'étage déjà choisi, ou « Annuler », **retire** le choix.
- Accepté **jusqu'à la fermeture effective** (instant du départ) ; une demande arrivée après le départ reçoit « Ascenseur déjà parti ».
- Si plus personne n'a de choix, l'annonce s'arrête et les portes restent ouvertes. Un joueur qui annule pendant la fermeture ne part pas : les portes se rouvrent juste après le départ des autres (étape 8 du § 4), sans réouverture supplémentaire.

### Point 8. Autorisations vérifiées trois fois
- Au **choix**, au **départ** et à l'**arrivée** (`Zones.PeutAllerEtage`, module inchangé).
- Refus à l'arrivée (cas exceptionnel : données changées pendant le trajet) : le joueur revient sur le **palier de départ** (emplacement libre), avec le message de `Zones.Refus` ; si ce palier n'est plus autorisé non plus, le hall.

### Point 9. Forte affluence (simulation, modèle) ⚠️
Simulation à événements discrets des règles de ce plan (`Tests/Ascenseurs/simulation/`, 500 tirages par ligne). Hypothèses : entrée en cabine 0,5 s par joueur, choix 1 à 3 s après l'entrée, sortie 1,5 à 3 s, 10 % de refus, destinations 1 : 40 %, 2 : 25 %, 3 : 20 %, 4 : 15 %. **Ce n'est pas un essai avec de vrais joueurs.**

| Situation | Dernier arrivé (médiane / 95ᵉ centile / pire) | Arrivée moyenne | Transits simultanés par ascenseur (max) | Replis sur le palier |
|---|---|---|---|---|
| 20 joueurs quittent le RDC | 17,7 / 19,1 / 23,7 s | 12,4 s | 4 | 0 |
| 30 joueurs quittent le RDC | 23,5 / 25,1 / 29,1 s | 14,6 s | 4 | 0 |
| 40 joueurs quittent le RDC | 28,6 / 30,7 / 32,4 s | 16,9 s | 4 | 0 |
| 20 montent + 16 descendent | 17,8 / 19,3 / 23,8 s | 11,8 s | 8 | 1 au pire |
| 40 montent + 16 descendent | 28,8 / 30,9 / 32,4 s | 15,3 s | 8 | 0,35 en moyenne, 6 au pire |

Conclusions :
- le goulot est la **cabine du rez-de-chaussée** (2 × 9 places) : 40 joueurs partent en 3 vagues par ascenseur, le dernier arrive vers 29 s, et les escaliers soulagent ;
- la réserve de transits doit être **dynamique** (point 1) ;
- le repli sur le palier (point 2) est **rare, mais réel** en trafic mêlé.

En J2 :
- un essai de charge **côté serveur** avec des passagers simulés (enregistrements fictifs, sans profil) vérifiera ces chiffres sur le vrai code ;
- l'essai à 2 ou 3 vrais joueurs reste prévu en J4.

## 15. J1 réalisé (15/12/2026, version 485) ✅

- **Archives** (scripts **non modifiés**, par précaution) : `AscenseursTeleport_AvantCabines`, `ClientAscenseurs_AvantCabines` dans `ServerStorage.AncienneVersionScripts`.
- **Construction réversible**, `Workspace.GrandCasino.AscenseursCabines` :
  - `Jumelles` : 10 cabines Art déco (niveaux 0 à 4 × Est, Ouest), dont celle du rez-de-chaussée à la place de l'ancienne cabine vitrée ;
  - `Transit` : 8 cabines de transit fermées (4 par ascenseur), à y = −250 ;
  - 602 pièces, 18 lumières (`LumiereCasino`), modèles persistants ;
  - gabarits dans `ServerStorage.AscenseursCabines_Modeles`.
- **Ancienne cabine du rez-de-chaussée** : ses 22 pièces de décor sont rangées dans `ServerStorage.AscenseursCabines_Retires` ; son `Plancher` reste en place, rendu invisible (utilisé par `Zones`).
- **Seuils** : un seuil en laiton à chaque porte (10), affleurant le palier.
- **Masquage** : nouveau `StarterPlayerScripts.AscenseursCabinesVisibilite`.
- **Retour en arrière** : `ServerStorage.AscenseursCabines_Bascule` (`etat`, `retirer`, `appliquer`), vérifié dans les deux sens. À retirer **avant** `HallMobilier_Bascule`.
- **Fonctionnement actuel préservé** : trajets réels Est 0 → 2 → 0 et Ouest 0 → 3 → 0 en Play, arrivées correctes ; `AscenseursTeleport` et `ClientAscenseurs` identiques (empreintes `eb58b3b3`, `e0a01934`).
- **Garde-corps K-44 conservé.** Son remplacement a été **essayé** en Play : garde-corps rendu traversable le temps de l'essai, portes du niveau 1 ouvertes. L'avatar entre dans la cabine du niveau 1, y circule, saute deux fois et ressort : aucune chute, hauteur constante (24,2). Garde-corps rétabli. **Il ne sera retiré qu'en J2, avec les portes gérées par le nouveau serveur.**
- **Captures** : `Tests/Ascenseurs/J1/` :
  - masquage : A01 à A03 ;
  - palier et intérieur : B01, C00 à C02 ;
  - transit : D01, D02 ;
  - essais de miroir écartés.
- **Non fait en J1** : portes de cabine, tableau, indicateurs, sons (J3) ; mesures de performances avec les cabines ; essai sur téléphone.

## 16. J2 réalisé (16/12/2026, version 493, D-77) ✅

### 16.1 Ce qui a été installé
- **Archives** dans `ServerStorage.AncienneVersionScripts` : `AscenseursTeleport_AvantJ2`, `ClientLumiereCasino_AvantJ2` (désactivées), `AscenseursCabines_Bascule_AvantJ2`.
- **Serveur** `ServerScriptService.AscenseursCabines` (adaptateur, 756 lignes) et son module **`Ordonnanceur`** (logique pure, 617 lignes, sans accès au monde : testable seul).
- **Paramètres** `ReplicatedStorage.AscenseursConfig` : annonce 2,5 s ; trajet 1,5 + 0,6 s par étage ; capacité 9 ; avertissement 45 s, sortie 60 s ; portes 0,8 s ; cabine vide ouverte 8 s ; arrivée gardée ouverte 4 s ; 2 réouvertures au plus, puis replacement et 10 s d'anti-blocage ; arrivée complète : 4 s puis palier ; 4 transits initiaux, 24 au plus, retrait 60 s après le pic ; 10 changements de destination au plus ; boucle à 10 Hz, filet à 2 Hz.
- **Client** `ClientAscenseursCabines` : bandeau des messages (contour rouge pour les alertes) et fermeture du menu d'origine au départ. Le menu d'origine (`ClientAscenseurs`, inchangé) sert au choix de l'étage jusqu'au tableau de J3.
- **`AscenseursTeleport` désactivé** (source inchangée, `eb58b3b3`).
- **`ClientLumiereCasino`** : la zone des transits (|x| 20–140, z −60 à 85, y −300 à −180) compte comme « intérieur ». Local à chaque joueur (position de sa caméra) ; aucune autre zone touchée ; restauration automatique (mort, réapparition, trajet interrompu, erreur) puisque l'éclairage suit la caméra toutes les 0,3 s.
- **Portes** : 10 `Rideaux` invisibles (dossier `AscenseursCabines.Rideaux`), solides portes fermées seulement ; les 20 vantaux n'ont plus de collision (attribut `J2_CanCollideAvant`) : rien ne pousse ni n'écrase un avatar.
- **Invites** : `BoutonAppel` renommé « Appeler l'ascenseur » (en jeu seulement) ; nouvelle invite `ChoisirEtage` sur le tableau de chaque cabine.
- **Garde-corps K-44** ouvert devant les portes (z −28,3 à −21,7) aux niveaux 1 à 4 des deux côtés, **après** vérification des protections (B-82).
- **Lumière des transits** 2,4 / portée 14 (B-81).
- **Outils Studio** : passerelle `ServerStorage.TestAscenseurs` (créée en Play, Studio seulement) ; module d'essais `ServerStorage.AscenseursCabines_Essais`.

### 16.2 Fonctionnement
- **Un seul système** : le serveur ne démarre pas si `AscenseursTeleport` est actif ; s'il échoue au démarrage, il réactive l'ancien ; il s'arrête si l'ancien est réactivé. La bascule coupe toujours un système avant d'activer l'autre. Attribut `ServerScriptService.AscenseursSysteme`.
- **Accès** vérifiés par `Zones.PeutAllerEtage` (inchangé) **au choix, au départ et à l'arrivée** ; refusé au départ : reste dans la cabine, portes rouvertes, message ; refusé à l'arrivée : retour au départ.
- **Modifier ou annuler** : possible jusqu'à la fermeture effective ; pendant la fermeture, les portes se rouvrent.
- **Réservations** : rendues à chaque interruption (mort, réapparition, déconnexion, refus, chien de garde, erreur d'action).
- **Arrivées** : dans la cabine si elle a la place, même pendant une annonce de départ ; sinon 4 s d'attente au plus, puis le palier (2 couronnes devant les portes), puis le reste de l'étage, puis le hall, puis la réapparition. Jamais de chevauchement (volume libre vérifié), jamais d'attente infinie.
- **Filet** à 2 Hz : transit sans trajet depuis 1 s → hall ; puits hors cabine → palier autorisé le plus proche.

### 16.3 Plafond de 24 transits par ascenseur (justification)
- **Besoin au pire** : 5 cabines × 4 destinations possibles = **20** groupes en route en même temps, plus **4** de marge pour les trajets qui finissent (attente de 4 s à l'arrivée, placement) : **24**.
- **Occupation d'un transit** : 8,2 s au plus (trajet de 3,9 s au maximum, 4 s d'attente si la cabine d'arrivée est complète, placement).
- **Simulation** : 7 transits simultanés au plus pour 40 joueurs qui quittent le RDC, 9 avec des descentes en même temps : le plafond n'est jamais atteint.
- **Coût** : chaque transit compte environ 34 pièces et une lumière étiquetée `LumiereCasino`, hors de vue à y −250. Au plafond, 48 cabines font **1 632 pièces** (mesuré).
- **Retrait** : un transit supplémentaire (5 à 24) libre depuis **60 s** est détruit ; les 4 initiaux restent.
- **Saturation** (24 occupés) : départ différé portes ouvertes, message « Départ imminent… », sans perte de destination (T9).

### 16.4 Essais et mesures
Voir [[Registre des tests]] (« Hall définitif et ascenseurs J2 ») : séparés entre **observé en Play**, **temps simulé** (19 essais de l'Ordonnanceur) et **simulation d'affluence** (modèle).

### 16.5 Restant pour J3 et décisions à prendre (✅ fait en J3, voir § 17)
- Tableau mural interactif (choix entre les deux invites, K-53), indicateurs lumineux, portes animées côté client, son d'arrivée, vibration désactivable (préférence de réduction des mouvements), annonce visible du départ.
- Allumer la lumière du transit dès l'annonce (K-54) ; fondu sans nom de destination en cas de refus à l'arrivée (K-52).
- **Essai à deux vrais clients** (K-56) : intervention du propriétaire.
- Avatar non joueur dans le passage (K-55) : à garder tel quel tant qu'aucun personnage non joueur ne circule près des ascenseurs.

## 17. J3 réalisé (16/12/2026, version 508, D-78) ✅

### 17.1 Archives et fichiers
- **Archives `_AvantJ3`** dans `ServerStorage.AncienneVersionScripts` : `AscenseursCabines` (avec son `Ordonnanceur`), `AscenseursConfig`, `ClientAscenseursCabines`, `GestionLumieres`, `AscenseursCabines_Bascule`, `AscenseursCabines_Essais`.
- **Modifiés** : serveur `AscenseursCabines` (926 lignes) et `Ordonnanceur` (684) ; `AscenseursConfig` (sons, vibration, distance du tableau, flèche d'arrivée) ; client `ClientAscenseursCabines` (952 lignes, réécrit pour J3) ; `GestionLumieres` (une ligne : une lumière marquée `Prioritaire` passe avant les autres) ; bascule et module d'essais.
- **Inchangés** : `ClientLumiereCasino`, `AscenseursCabinesVisibilite`, `Zones`, profils, économie, `AscenseursTeleport` (toujours désactivé).
- **Décor J3** (128 pièces, toutes sans collision, requête ni contact) : relief en laiton du tableau mural (`TableauEtages`, dessiné par le client dans la cabine jumelle ou le transit du joueur) et indicateurs lumineux ; 20 indicateurs de palier (10 par côté) dans `AscenseursCabines.IndicateursPaliers`, de part et d'autre de l'éventail du linteau.

### 17.2 Corrections prioritaires
- **K-52** : plus aucun nom de destination avant l'arrivée réelle. Si l'accès est retiré pendant le trajet, le tableau affiche « Retour : Hall » (ou l'étage de départ), la destination refusée passe en verrou, puis à l'arrivée : « Accès à VIP Lounge retiré pendant le trajet : retour à Hall. »
- **K-53** : une seule invite selon la position. Sur le palier, « Appeler l'ascenseur » ; dans la cabine, « Choisir l'étage ». Le serveur ouvre le tableau du joueur par `AscenseurRemotes.Tableau` ; l'ancien menu n'est plus ouvert dans les cabines.
- **K-54** : l'`Ordonnanceur` publie `previsions()` (transit que prendra chaque départ annoncé, sans rien réserver). Le client allume la lumière de ce transit dès le choix ; elle est marquée `Prioritaire` pour `GestionLumieres`. Changement de destination, annulation et transits créés en cours de route vérifiés.
- **K-55** : un passager dont la racine est à moins de 3,1 studs du plan des portes (devant le tableau, un bras dans le passage) ne rouvre plus les portes. Un joueur qui reste dans le seuil : 2 réouvertures, puis replacement doux sur le palier et 10 s sans réouverture. **PNJ** : un avatar non joueur mobile est replacé de la même façon ; un avatar ancré est ignoré (les portes n'ont pas de collision et ne peuvent pas l'écraser). Recommandation pour les futurs PNJ : un `PathfindingModifier` (passage interdit) sur les seuils des cabines.
- **Chevauchement des départs** : départs successifs depuis un même étage simulés ; 7 transits sur 24 au plus (cas « étage ») ; cas extrême « colonne » : 24 atteints, 4 départs différés portes ouvertes, aucun secours, aucune destination perdue.

### 17.3 Tableau mural et panneau
- **Tableau mural** (SurfaceGui dessiné à moins de 12 studs, propre à chaque joueur) : fond noir, cadre et boutons en laiton brossé en relief, numéro et nom des 5 niveaux, en-tête « étage actuel ▲/▼ destination ». États : « Vous êtes ici », destination choisie (éclairage ambré discret), accessible, verrouillé avec sa condition (« Niveau 35 requis », « Niveau 50 requis »…), « En route », « Retour ». Bouton Annuler, compte à rebours « Départ dans 2 s », occupation sur 9 places (points).
- **Panneau à l'écran** (`AscenseurTableau`, compact en bas de l'écran, mis à l'échelle sur téléphone) : mêmes états, boutons de 64 × 100 px (environ 76 px sur l'iPhone simulé), Annuler, Fermer, bouton de vibration. Souris, toucher et manette (`Activated`, objets sélectionnables, B pour fermer).
- Chaque joueur voit **ses** accès et **sa** destination : les accès sont calculés pour lui, le choix des autres n'est pas affiché.

### 17.4 Portes, indicateurs, sons et caméra
- **Portes** : le serveur publie `PortesOuvertes` et `PortesT` (temps serveur) ; chaque client anime les vantaux (sinusoïde, 0,8 s) et leur cadre décoratif. En fin de course, les vantaux s'estompent localement dans la poche vitrée (ils restaient visibles à travers les côtés vitrés depuis J1). Les protections du serveur (rideaux invisibles) suivent les mêmes instants.
- **Indicateurs** : chiffre de l'étage et flèches de direction dans la cabine et sur les paliers (« ▲ 1 ▲ » pendant le trajet, progression étage par étage) ; flèche d'arrivée « ▼ 0 ▼ » sur le palier de 2,5 s avant à 3,5 s après l'arrivée ; retirée si le trajet est interrompu (mort, départ, secours).
- **Sons** (bibliothèques sous licence de Roblox, utilisables dans toute expérience) : carillon APM « Musical Doorbell (d) » (volume 0,32, atténué au-delà de 45 studs), moteur PSE « Command Room Tone… Hum 1 » (0,10, ralenti à 0,75), clic PSE « Dvd Player Button 2 » (0,22, 0,18 s). Groupe `SoundService.AscenseursSons`, sous la musique du casino. **Non écoutés** dans Studio.
- **Vibration** : amplitude 0,03 pendant 0,4 s, désactivable sur le panneau et coupée si la réduction des mouvements est active.

### 17.5 Défauts trouvés et corrigés pendant J3
Voir [[Bugs - Index]] (B-83 à B-93) : passager bloquant la fermeture, dossier des surfaces détruit à la réapparition, message resté après la mort, indicateurs cachés dans le linteau, panneaux des vantaux immobiles, annonce d'arrivée non retirée, en-tête ambigu, vantaux visibles dans la poche vitrée, ordre `PortesT`/`PortesOuvertes`, cabines arrivées tard sans écouteurs, « En route » sur une destination refusée.

### 17.6 Essais
Voir [[Registre des tests]] (« Ascenseurs J3 »). Captures : `Tests/Hall/J3-ascenseurs/` et `~/Desktop/Hall-v508-J3.zip`.

### 17.7 Restant (~~J4 sur accord~~ J4 fait le 16/12/2026, D-79, version 515 : voir [[Ascenseurs - J1 à J4 (cabines collectives)]])
- ⚠️ À faire par le propriétaire : **vraie manette**, **vrai écran tactile**, **écoute des sons** (volume par rapport à la musique), **essai à deux vrais clients** (K-56).
- ⚠️ La bulle de l'invite de proximité n'apparaît pas dans les captures du simulateur de téléphone (l'invite est pourtant active) : à regarder sur un vrai téléphone.
- ~~**Ne pas commencer J4** sans accord du propriétaire.~~ J4 autorisé (D-79) et fait (version 515) : contraste de l'étage choisi, téléphone, rappel de destination, interfaces rangées, souris, formulations, K-58 (B-94 à B-97). Restent les essais du propriétaire (K-56, K-57).
