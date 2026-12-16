---
type: feuille-de-route
statut: termine-sous-reserve
maj: 2026-12-16
source: Studio (versions 508, 515 et 517, lecture des scripts et essais en Play du 16/12/2026), scripts exportés le 16/12/2026, messages du propriétaire du 16/12/2026 (D-79, D-80) ; J1 à J3 : [[Ascenseurs - Plan technique option C]] (Mac)
tags: [grand-casino, zone/casino, zone/hall, ascenseurs, multijoueur, statut/termine]
---

# Ascenseurs : cabines collectives (J1 à J4) et bilan de clôture du hall

Retour : [[Feuille de route]] · Décision : [[Décisions validées]] (D-79) · J1 à J3 : [[Ascenseurs - Plan technique option C]] (§ 13 à 17) · Étude d'origine : [[Ascenseurs - Étude cabines fonctionnelles]] · Hall : [[Hall - Section 03 bis (finitions et identité)]], [[Hall - Section 03 (hall et accès)]] · Tests : [[Registre des tests]] · Problèmes : [[Problèmes connus]] · Outils : [[Tests et passerelles Studio]].

> [!important] Point de reprise au 16/12/2026 (D-80)
> - ~~**J4 fait**, place sauvegardée en **version 515** ; **point de retour : version 508**~~ ~~**En attente de la validation définitive du propriétaire.**~~ **Clôture de J4 validée en version 515** par le propriétaire (D-80), **sous réserve des validations multijoueurs et matérielles restantes avant publication** ([[Checklist avant publication]], § A).
> - Dernière intervention sur le hall faite (§ 10) : K-59 et K-60 corrigés, cause de K-47 trouvée, ancien menu vérifié, protocole multijoueur corrigé. Place sauvegardée en **version 517**. **Rénovation du hall clôturée.**
> - Points de retour : **515** (J4 validé), **508** (fin de J3), puis 493, 485, 483, 474, 466, 460, 451, 448.
> - Ne pas commencer **la programmation** de la table de bluff (audit en lecture seule seulement : [[Table de bluff - Audit préalable]]), ni les sections 04 à 13, ni l'Aile Prestige, sans accord.
> - Esthétique **définitive** (D-79) : plus aucune modification architecturale ou décorative sans nécessité fonctionnelle.
> - Les vérifications qui demandent le propriétaire (plusieurs clients réels, vrai téléphone, manette, écoute) sont décrites au § 7.

> [!note] Origine de cette note
> J4 a été fait sur le PC sans les 7 commits du Mac, qui documentaient J1 à J3. ~~Les étapes J1 à J3 [...] n'avaient pas été documentées dans ce dépôt ; D-71 à D-77 et K-48 à K-57 non retrouvés.~~ Ils l'étaient : D-71 à D-78 dans [[Décisions validées]], K-48 à K-58 dans [[Problèmes connus]], B-70 à B-93 dans [[Bugs - Index]], détail technique dans [[Ascenseurs - Plan technique option C]]. Après la résolution du conflit Git du 16/12/2026, les numéros de J4 sont : décision **D-79**, bugs **B-94 à B-97** ; ~~K-61~~ fusionné dans K-58, ~~K-62~~ fusionné dans K-56 et K-57. Les § 1 et 2 ci-dessous sont un résumé ; la référence pour J1 à J3 reste le plan technique.

## 1. Système en place (option C) ✅ vérifié dans Studio

| Élément | Rôle |
|---|---|
| `ServerScriptService.AscenseursCabines` (Script) | Adaptateur serveur : cabines jumelles, cabines de transit, portes, accès, passerelle Studio `TestAscenseurs` |
| `…AscenseursCabines.Ordonnanceur` (ModuleScript) | Logique pure : départs groupés, capacité, réouvertures, anti-blocage, réservation des transits |
| `ReplicatedStorage.AscenseursConfig` | Réglages validés (D-76) : annonce 2,5 s, portes 0,8 s, trajet 1,5 s + 0,6 s par étage, capacité 9, inactivité 45 s (avertissement) puis 60 s (sortie), 2 réouvertures au plus, anti-blocage 10, attente d'arrivée 4 s au plus |
| `StarterPlayerScripts.ClientAscenseursCabines` | Tableau mural, panneau d'étages, sons, portes et indicateurs vus par chaque joueur |
| `StarterPlayerScripts.AscenseursCabinesVisibilite` | Chaque joueur ne voit que les cabines de **son** étage |
| `ServerStorage.AscenseursCabines_Bascule` | Retour à l'ancien système (`AscenseursTeleport`) : `etat`, `retirer`, `appliquer` |
| `ServerStorage.AscenseursCabines_Essais` | 19 tests unitaires et simulations d'affluence (temps simulé, aucun joueur ni profil) |

Principe : une cabine « jumelle » par ascenseur et par étage (`Workspace.GrandCasino.AscenseursCabines.Jumelles.Cabine_<Est|Ouest>_<0-4>`). Au départ, les passagers sont transférés, portes fermées, dans une cabine de **transit** cachée sous la carte (y −250 ; 4 par ascenseur au départ, 24 au plus, les cabines supplémentaires sont retirées après 60 s), puis dans la jumelle de l'étage d'arrivée. Les règles d'accès (`Zones.PeutAllerEtage`) sont vérifiées au choix **et** à l'arrivée.

Ancien système conservé : `AscenseursTeleport` (désactivé) et `ClientAscenseurs` ; il revient avec la bascule.

## 2. Étapes

| Étape | Contenu (résumé ; détail dans le plan technique) | Version |
|---|---|---|
| J1 (D-76) | Cabines jumelles par étage, cabines de transit, visibilité par étage | 485 |
| J2 (D-77) | Serveur `AscenseursCabines` et `Ordonnanceur`, `AscenseursConfig`, client, `AscenseursTeleport` désactivé, garde-corps K-44 ouvert ; hall définitif (statues, panneaux option B, monogramme des cabines) | 493 |
| J3 (D-78) | Tableau mural et panneau propres à chaque joueur, portes animées, indicateurs, sons, vibration, K-52 à K-55, tests T17 à T19 | **508** |
| **J4** (D-79) | Correctifs d'interface et validation multijoueur, ci-dessous | **515** |

## 3. J4 : correctifs (16/12/2026) ✅

Archives avant modification (`ServerStorage.AncienneVersionScripts`, attributs `ParentOrigine`, `NomOrigine`, `ArchiveLe`) : `AscenseursCabines_AvantJ4`, `ClientAscenseursCabines_AvantJ4`.

| Demande | Correction |
|---|---|
| J3-14, J3-17 : contraste de l'étage choisi | Bouton mural : fond champagne clair, halo or, chiffre sombre. Disque de l'écran : fond clair dégradé, anneau or, chiffre sombre (contraste supérieur à 12:1). Le fond du disque est remis à chaque changement d'état : il restait brun après une annulation |
| Lisibilité sur téléphone | Carte agrandie (384 × 240) ; compteur d'occupation 14 px ; noms d'étages 13 px (10 au minimum pour les noms longs) ; boutons Fermer 48 × 48, Annuler 110 × 48, Vibration 104 × 48 |
| Rappel de destination sur téléphone | Nouvelle pastille en bas de l'écran (`AscenseurRappel`) : « Destination : X · départ dans N s », « En route vers … », « Retour au … ». La toucher rouvre le panneau. Affichée seulement quand la commande préférée est le toucher |
| Interfaces secondaires masquées | Pendant le panneau, les interfaces du casino déjà ouvertes sont rangées. Restent : commandes tactiles, invites, chat, première personne, messages d'ascenseur. À la fermeture, après une mort ou si une autre fenêtre s'ouvre, elles reviennent **exactement** dans leur état précédent. Si une autre fenêtre s'ouvre (raccourci), le panneau se ferme |
| Souris en première personne | Le jeu verrouille la souris (vue à la première personne) ; le panneau la libère maintenant (`Modal`). Avant, le panneau ne se commandait au clic qu'avec difficulté |
| Formulations françaises | « retour au hall », « Accès au Diamond Club réservé », « Accès à l'Arcade… », « Vers le … », « Vous êtes au … », « Rez-de-chaussée · Hall », « Étage N · nom ». Messages serveur et client relus |
| K-58 (joueur tactile) | Voir § 4 |

Fichiers modifiés : `AscenseursCabines` (messages d'accès seulement) et `ClientAscenseursCabines`. Inchangés : `Ordonnanceur`, `AscenseursConfig`, bascules, essais, visibilité, éclairage, règles d'accès, économie, profils, autres jeux.

## 4. K-58 : le joueur tactile peut-il appeler et choisir ? ✅ (simulateur) · ⚠️ (vrai téléphone non essayé)

K-58 (défini sur le Mac en J3 : la bulle de l'invite n'apparaît pas dans les captures du simulateur de téléphone) ~~n'est défini nulle part dans le dépôt ni dans Studio~~ ; il est traité d'après la demande du propriétaire (« Analyse et corrige K-58. Vérifie que le joueur tactile peut réellement appeler l'ascenseur et choisir sa destination »). Correction : B-94.

Causes trouvées et corrigées :
1. Les boutons muraux font 0,25 stud : trop petits pour un doigt. La tolérance de visée au toucher passe de 0,19 à 0,3 stud (le bouton le plus proche l'emporte).
2. L'invite « Choisir l'étage » restait active sous le panneau ouvert : risque de double appui. Elle s'efface tant que le panneau est ouvert.
3. Pas de rappel de destination sur un petit écran : ajouté (§ 3).

Vérifié dans le simulateur d'appareils de Studio (Galaxy A06, 705 × 338, commande préférée « toucher »), avec de **vraies entrées tactiles simulées** :
- toucher l'invite « Appeler l'ascenseur » ouvre les portes ;
- toucher l'invite « Choisir l'étage » ouvre le panneau, qui tient entre le joystick et le bouton de saut ;
- toucher un bouton du panneau choisit l'étage ;
- la pastille de rappel s'affiche (« En route vers le Diamond Club »).

Limite : dans le simulateur, l'outil MCP pose toujours le toucher au même point, quelles que soient les coordonnées. Il est donc impossible de viser un bouton précis : seul le bouton situé à ce point (étage 1) a été touché. Ce n'est pas un défaut du jeu.

## 5. J4 : validation multijoueur (15 scénarios)

> [!note] Comment lire ce tableau
> - **Aucun essai avec plusieurs clients réels** n'a été fait : l'outil MCP pilote un seul client.
> - « Solo + simulés » : un vrai joueur en Play, profil de test isolé (clé `J_12009691821`, `marque = true`, vérifiée avant chaque série). Les autres passagers sont **simulés** côté serveur par la passerelle `TestAscenseurs` (`fantome`, `appel`, `choisir`, `refuser`).
> - « Code » : vérification par lecture du code, sans exécution.

| N° | Scénario | Type de test | Résultat |
|---|---|---|---|
| S1 | Même cabine, même destination | Solo + simulés | ✅ 1 seul départ, arrivée en 6,0 s |
| S2 | Même cabine, destinations différentes (4 et 0) | Solo + simulés | ✅ 2 départs, 2 transits simultanés |
| S3 | Un joueur reste à l'étage de départ | Solo + simulés | ✅ la cabine se rouvre avec son occupant ; le joueur arrive à l'étage 1 |
| S4 | Changement ou annulation pendant le compte à rebours | Solo + simulés | ✅ changement 3 → 0 après 1 s : un départ vers 0. Annulation pendant le compte à rebours et pendant la fermeture : aucun départ, cabine ouverte |
| S5 | Droits différents, un seul accès VIP | Solo + simulés | ✅ joueur refusé (« Accès au Diamond Club réservé. »), le passager simulé part. Accès retiré en vol : retour au hall avec le message « Accès au Diamond Club retiré pendant le trajet : retour au hall. » |
| S6 | Est et Ouest en même temps | Solo + simulés | ✅ 4 départs, aucune saturation, aucun palier |
| S7 | Trajets inverses | Solo + simulés | ✅ (même série que S6) |
| S8 | Portes bloquées | Solo + simulés | ✅ 2 réouvertures, puis le gêneur est replacé sur le palier à 6,6 s (« Merci de ne pas bloquer les portes. »), puis départ |
| S9 | Entrée pendant la fermeture | Solo + simulés (avatar déplacé par `MoveTo`) | ✅ 1 réouverture ; le passager part seul ; le joueur reste dans la cabine sans choix |
| S10 | Mort, départ ou réapparition pendant le trajet | Solo (mort réelle) ; départ du serveur : test unitaire T11 | ✅ trajet et transit libérés aussitôt ; côté client, plus de son moteur, de surface de transit ni de rappel ; caméra correcte |
| S11 | Cabine pleine et joueurs en trop | Solo + simulés | ✅ le 10ᵉ reçoit « complet » ; après le départ des 9, son choix fonctionne |
| S12 | Arrivée dans une cabine ou un palier encombrés | Solo + simulés | ✅ cabine pleine : placé sur le palier (x local 7,5). Palier avec 3 obstacles : placé en (10 ; −3,8), sans chevauchement |
| S13 | Visibilité des autres avatars | **Non vérifié** (plusieurs clients nécessaires) | ⚠️ à faire par le propriétaire (§ 7) |
| S14 | Interfaces, sons et lumières propres à chaque joueur | **Code seulement** | ⚠️ tout est créé côté client et rien n'est répliqué ; à confirmer à plusieurs (§ 7) |
| S15 | Libération des ressources après des trajets répétés | Solo + simulés | ✅ 16 trajets sans échec ; mesures au § 6 |

Après chaque scénario, le bilan était propre : trajets 0, transits occupés 0/8, réservations 0, arrivants 0. Les passagers simulés ont été vidés (`fantomesVider`) après chaque essai.

Autres essais réels en solo (Play, profil isolé) :
- touche E : le panneau s'ouvre, 7 interfaces visibles au lieu de 20 ; clic sur l'étage 2 accepté ; disque champagne clair et chiffre sombre confirmés par capture ;
- après le trajet, les 20 interfaces ouvertes avant sont rendues, aucune ne manque ;
- mort avec le panneau ouvert : interfaces rendues, caméra normale sur le nouveau personnage ;
- raccourci 2 (Rebirth) avec le panneau ouvert : le panneau se ferme, Rebirth s'ouvre, interfaces rendues.

Tests unitaires (`AscenseursCabines_Essais`, temps simulé) : **19/19 réussis**.
- Chevauchement d'une colonne pendant 180 s : 1 140 passagers, 1 139 embarqués, 984 arrivés en cabine (les autres sur le palier), 24/24 transits au plus, 4 saturations, aucun secours, état propre.
- Affluence (40 montées, 12 descentes, 30 tirages) : médiane 22,8 s, 95ᵉ centile 26,0 s, pire cas 26,4 s, 8 transits au plus, 2,8 paliers en moyenne (6 au plus), aucune saturation, aucun secours, tous arrivés, 30/30 propres.

## 6. Performances et fiabilité

| Mesure | Type | Résultat |
|---|---|---|
| Serveur, 16 trajets (S15) | Solo + simulés | Instances 184 802 → 184 802 ; mémoire Lua 223 → 193 Ko ; transits 8 → 8 ; coût par pas 0,10 ms au plus |
| Client, 16 trajets | Solo | Descendants de `PlayerGui` 958 → 958 ; sons 0 → 0 ; instances 159 286 → 159 286 ; Lua 291 → 295 Ko ; 37 surfaces stables |
| Transits supplémentaires | Tests unitaires + code | Retirés après 60 s ; aucun transit en trop à la fin des essais |
| Latence (préréglage 3G, ping d'environ 390 ms) | **Simulation** (simulateur réseau de Studio) | Choix confirmé en 0,42 s ; portes visuellement fermées à 3,45 s, avant le transfert à 3,82 s ; lumière du transit allumée dès la première image ; arrivée exacte dans la cabine |
| Caméra | Solo | Rendue après trajet, mort et fermeture |
| Bascule complète | Solo, en Play | `retirer()` : ancien système actif (`AscenseursTeleport` activé, dossier des cabines retiré, ancienne invite). `appliquer()` : géométrie identique (390 pièces, empreinte 960550). Passerelle et trajet de nouveau corrects après la bascule |
| Console | Solo | Aucune erreur ni avertissement pendant la session |

Réglages de Studio remis à leur état de départ après les essais (simulateur d'appareils arrêté, réseau à 0).

**Volumes à écouter** (aucun son n'a été écouté par Claude) : carillon d'arrivée `rbxassetid://1840084286` (volume 0,32, portée 45), moteur `9125446543` (0,10, vitesse 0,75), choix d'étage `9114213189` (0,22).

## 7. Procédure pour le propriétaire (vérifications manuelles)

**A. Plusieurs joueurs (S13, S14, S8 et S9 avec de vrais avatars)**

⚠️ Profils : `ModeTestStudio` est désactivé (D-68). Sans lui, un serveur local de Studio chargerait et **sauvegarderait dans le vrai magasin de données** les profils des comptes de test (« Player1 », « Player2 »…, identifiants négatifs). Votre profil réel ne serait pas touché, mais des profils de test resteraient dans les données du jeu. Avec `ModeTestStudio` actif, chaque joueur reçoit un profil **en mémoire**, jamais sauvegardé (lu dans le code : `Players.PlayerAdded`, magasin en mémoire).

> [!warning] Protocole corrigé le 16/12/2026 (D-80)
> L'ancienne version (étapes 5 à 7 ci-dessous, barrées) mélangeait deux cas. Le système envoie **un transit par destination** (plan technique, § « Destinations différentes » ; S2). Deux passagers de **destinations différentes** voyagent donc chacun dans **leur** cabine de transit : ils ne se voient pas pendant le trajet et il n'y a **pas d'arrêt intermédiaire**. Seuls les passagers de **même destination** voyagent ensemble.
>
> ~~5. Les deux entrent. Player1 choisit l'étage 1, Player2 l'étage 2. Vérifier que chacun voit **son** étage en champagne clair, et pas celui de l'autre.~~
> ~~6. Pendant le trajet, vérifier que chacun entend son propre moteur et voit l'autre avatar dans la cabine.~~
> ~~7. À l'arrivée de Player1 à l'étage 1, vérifier depuis Player2 (resté dans la cabine jusqu'à l'étage 2) qu'il n'y a ni saut ni avatar fantôme.~~

Préparation :

1. Demander à Claude d'activer `ModeTestStudio` pour cet essai (ou, dans l'Explorateur, `ServerScriptService` > `ModeTestStudio` > cocher `Enabled`). Chaque joueur reçoit alors un profil **en mémoire** de niveau 60 : les étages 0 à 4 lui sont ouverts.
2. Dans Studio, onglet **Test**, choisir **Local Server** et **2 joueurs** (3 si possible), puis **Start**. Les joueurs apparaissent devant la borne du Salon Saphir : les amener dans le hall.
3. Dans la fenêtre Player1, aller devant l'ascenseur Est au rez-de-chaussée ; dans Player2, faire de même.
4. Player1 appelle l'ascenseur. Vérifier que Player2 voit les portes s'ouvrir.

**A1. Même destination (les deux vers l'étage 2)**

5. Les deux entrent. Player1 choisit l'étage 2, puis Player2 aussi. Vérifier : chacun voit l'étage 2 en champagne clair sur **son** panneau ; **un seul** compte à rebours, une seule fermeture des portes.
6. Pendant le trajet : les deux sont dans **la même** cabine de transit ; chacun voit l'autre avatar et entend **son** moteur.
7. À l'arrivée : les deux sortent **ensemble** à l'étage 2, dans la même cabine, sans saut ni avatar fantôme ; chacun voit l'autre.

**A2. Destinations différentes (Player1 vers l'étage 1, Player2 vers l'étage 2)**

8. Ramener les deux au rez-de-chaussée, dans la même cabine. Player1 choisit l'étage 1, Player2 l'étage 2. Vérifier : chacun voit **son** étage en champagne clair, **pas** celui de l'autre.
9. Au départ : les portes se ferment une fois, puis **deux transits partent en même temps**. Pendant le trajet, chacun est seul dans sa cabine de transit : il est **normal** de ne pas voir l'autre.
10. À l'arrivée : Player1 sort à l'étage 1, Player2 à l'étage 2, **sans arrêt intermédiaire**. Depuis chaque étage, aucun avatar fantôme de l'autre ; la cabine de l'étage 1 n'est vue que depuis l'étage 1.
11. (Facultatif) Changement : dans la même cabine, Player2 passe de l'étage 2 à l'étage 1 pendant le compte à rebours. Le voyage redevient « même destination » : un seul transit, arrivée ensemble.

**A3. Portes, escalier, fin**

12. Ramener les deux au rez-de-chaussée. Player2 se place dans l'embrasure pendant la fermeture : les portes doivent se rouvrir (2 fois au plus), puis Player2 est replacé sur le palier avec un message.
13. Monter par l'escalier avec Player1 pendant que Player2 prend l'ascenseur : vérifier que chacun voit l'autre depuis les balcons.
14. Fermer avec **Stop** (Cleanup), puis désactiver `ModeTestStudio` (ou le demander à Claude) **avant** toute sauvegarde.

**B. Vrai téléphone (seulement après une publication que vous aurez décidée : rien n'est publié aujourd'hui)**

15. Toucher l'invite « Appeler l'ascenseur », puis « Choisir l'étage ».
16. Vérifier la lecture des noms d'étages, du compteur et de la pastille de rappel, et toucher chaque bouton d'étage.
17. Vraie manette (sur PC ou console) : appeler, ouvrir le panneau, choisir un étage, annuler et fermer avec la manette seule.

**C. Écoute**

18. Pendant l'essai A, écouter le carillon, le moteur et le son du choix d'étage (volumes au § 6). Dire si l'un est trop fort ou trop faible.

**D. Rendu 3D** ~~(quand K-47 sera résolu)~~ ✅ K-47 expliqué le 16/12/2026 (D-80)

~~14. Remettre la fenêtre de Studio au premier plan (ou redémarrer Studio) pour que Claude refasse les captures 3D (portes, tableaux, invites).~~ Plus d'intervention nécessaire : la vue était blanche parce que la fenêtre de Studio était **réduite**. Claude la restaure sans lui prendre le focus avant ses captures. Il suffit de ne pas fermer Studio pendant le travail.

## 8. Bilan de clôture : sections 03, 03 bis, mobilier et ascenseurs J1 à J4

### 8.1 Défauts restants

| Réf. | Défaut | Gravité |
|---|---|---|
| K-56 | Aucun essai avec **plusieurs clients réels** (S13, S14 ; même destination et destinations différentes) | **Bloquant avant publication** (à faire par le propriétaire, § 7 A) |
| K-57 | Aucun essai sur **vrai téléphone** ni vraie manette | **Bloquant avant publication** (§ 7 B) |
| K-58 | Bulle de l'invite absente des captures ; toucher précis impossible par MCP dans le simulateur | Outil de test ; à confirmer sur vrai téléphone |
| ~~K-47~~ | ~~Vue 3D de Studio blanche **sur le PC** (le rendu fonctionne sur le Mac) : pas de captures 3D de J4~~ | ✅ Expliqué (D-80) : fenêtre de Studio réduite ; rendu revenu en la restaurant sans focus |
| K-57 | Sons des ascenseurs non écoutés | À valider (§ 7 C) |
| ~~K-59~~ | ~~Refus d'accès : deux bandeaux en même temps (bandeau 🔒 des zones et message d'ascenseur)~~ | ✅ Corrigé (B-99, version 517) |
| ~~K-60~~ | ~~Bascule : l'attribut `AscenseursSysteme` reste « cabines » en mode d'origine ; le menu de l'ancien système n'a pas été essayé après la bascule~~ | ✅ Corrigé (B-98, version 517) ; menu essayé (§ 10) |
| K-63 | Ancien menu (après `retirer()`) : souris verrouillée au centre en première personne, boutons non cliquables sur PC | Faible : système de secours inactif ; non corrigé |
| K-43 | 50 scripts `GeneratedLayout` désactivés conservés | Technique, décision du propriétaire |
| K-11, K-18, K-25 | Accès propriétaire, passerelles Studio (`TestAscenseurs` comprise, Studio seulement) | À retirer ou vérifier avant publication |

Aucun défaut bloquant n'est connu dans le **fonctionnement** des ascenseurs : tous les scénarios exécutés ont réussi.

### 8.2 Performances

Coût serveur négligeable (0,10 ms par pas au plus), mémoire stable sur 16 trajets, aucune instance ni connexion résiduelle constatée côté client ou serveur. Les mesures de rendu (images par seconde) ne sont pas fiables tant que K-47 persiste.

### 8.3 Limites connues

- 9 passagers par cabine ; au-delà, palier.
- Les cabines jumelles ne sont vues que depuis leur étage : un joueur dans l'escalier ne voit pas une cabine « monter ».
- L'outil MCP ne permet ni plusieurs clients ni un toucher précis.

### 8.4 Avant publication (rappel)

[[Checklist avant publication]], plus : essais du § 7, retrait ou neutralisation des passerelles Studio, décision sur `GeneratedLayout`, captures 3D.

## 9. Retour en arrière

1. Ascenseurs : `require(game.ServerStorage.AscenseursCabines_Bascule:Clone()).retirer()` rend l'ancien système ; `appliquer()` remet les cabines. Ordre complet des bascules : `AscenseursCabines` → `HallFinitions` → `HallMobilier` → `HallS03bis` → `HallS03` → `HallEssai_S01` (voir [[ServerStorage, archives et retour arrière]]).
2. Scripts J4 seulement : archives `AscenseursCabines_AvantJ4` et `ClientAscenseursCabines_AvantJ4`. Correctifs D-80 seulement : `AscenseursCabines_AvantK59` et `AscenseursCabines_Bascule_AvantK60`.
3. Place entière : version **515** (J4 validé, avant D-80), **508** (avant J4), puis 493, 485, 483, 474, 466, 460, 451, 448.

## 10. Dernière intervention sur le hall (16/12/2026, D-80, version 517)

Archives avant modification : `AscenseursCabines_AvantK59`, `AscenseursCabines_Bascule_AvantK60` (attributs `ParentOrigine`, `NomOrigine`, `ArchiveLe`). Essais en Play avec `ModeTestStudio` actif **pendant l'essai seulement**, isolation vérifiée avant chaque série (`ModeTestStudioEtat` : seule la clé `J_12009691821`, `marque = true`) ; mode test désactivé avant la sauvegarde ; `AzureNetworkTest` absent.

| Point | Ce qui a été fait | Vérification |
|---|---|---|
| **K-60** (B-98) | `AscenseursCabines_Bascule.systeme()` règle l'attribut informatif `ServerScriptService.AscenseursSysteme` (« cabines » ou « teleport »). Aucun script ne lit cet attribut (recherche dans tous les scripts) | ✅ Edit : `retirer()` → « teleport », `appliquer()` → « cabines » ; Play : « teleport » en mode d'origine, « cabines » après retour |
| **K-59** (B-99) | L'ascenseur n'appelle plus `Zones.Refus` (3 appels retirés : refus au choix, au départ, à l'arrivée). Son message reprend le niveau requis, lu dans `Zones.ParId` : « Accès au High Roller Lounge réservé (niveau 10 requis). » / « … : vous restez ici. ». `Zones`, `ClientZones`, `PeutAllerEtage` et le bandeau 🔒 des barrières de zone sont **inchangés** | ✅ Play, 3 cas (choix, départ, arrivée) : **0** bandeau 🔒 compté côté client, 1 message d'ascenseur à chaque fois ; capture `Tests/Hall/K-47 K-59 (16-12-2026)/K59_bandeau_unique_v517.jpg`. Lisibilité : police de 16 à 19 px dans le bandeau (avant : 18 à 26 px), texte entier (`TextFits`). Barrières de zone : code inchangé, **non réessayées** |
| **Ancien menu** après `retirer()` | Restauration réelle en Edit, puis Play | ✅ ancienne invite visible par le joueur (`PromptShown`) ; menu ouvert avec 5 étages ; voyage hall → étage 2 par `Aller` (y 4,0 → 44,2). ⚠️ L'appui sur l'invite n'a pas pu être simulé (`InputHoldBegin` et touche E simulée sans effet, fenêtre alors réduite) : le menu a été ouvert par l'échange `Ouvrir`, avec la liste construite comme dans `AscenseursTeleport`. Défaut trouvé : **K-63** (souris verrouillée, boutons non cliquables sur PC). Puis `appliquer()` : cabines rétablies (1 176 descendants), voyage hall → étage 1 en 5,7 s, console sans erreur |
| **K-47** | Cause recherchée en lecture seule | ✅ fenêtre de Studio **réduite** (même cause que K-20). Détail dans [[Problèmes connus]] |
| **Protocole multijoueur** | § 7 A réécrit : A1 même destination, A2 destinations différentes | Relu d'après le plan technique et S1, S2 |

**Rénovation du hall : clôturée** (sections 01-02, 03, 03 bis, mobilier, statues, panneaux, ascenseurs J1 à J4). Restent seulement les essais du propriétaire listés dans [[Checklist avant publication]].
