---
type: game-design
statut: propose
maj: 2026-12-17
source: Dossier d'instructions du propriétaire (GRAND-CASINO.md, sections 04, 05, 08, 11 et 13) ; Décisions validées (D-01, D-02, D-79, D-80) ; Feuille de route ; Scripts/ (CartesMulti, Recompenses, Statistiques, EconomieConfig) ; relevé en lecture seule dans Studio (version 517)
tags: [grand-casino, game-design, systeme/cartes, zone/casino, statut/propose]
---

# Table de bluff — Audit préalable

Retour : [[Feuille de route]] · [[Jeux de cartes]] · [[Décisions validées]].

> [!warning] Mise à jour du 17/12/2026 — audit conservé comme historique
> - Depuis cet audit, le propriétaire a pris des décisions qui **remplacent plusieurs règles du dossier d'origine** transcrites ici : décideur tournant (D-97), points secrets (D-89), aucun ordinateur à la place d'un absent (D-93), maîtres de jeu (D-92), exemple « 8 annoncé Roi » (D-95).
> - Le découpage en lots du § 12 est remplacé par la numérotation du Mac (D-99).
> - Trois inexactitudes ont été relevées : § 7, point 4, et § 11, C8 (la fuite de fin de tour existe à toutes les tailles de table) ; § 4 (Vincent et Alfred existent) ; § 11, C2 (formulation ambiguë sur les tables solo).
>
> Détail : [[B1-01 Réconciliation B0 et B1]], § 2, § 3 et § 7.

> [!caution] Statut 💡 — proposition, rien n'est programmé
> Audit **en lecture seule** demandé le 16/12/2026 (D-80). **Conclusions générales validées le 16/12/2026 (D-81)** ; suite : [[Table de bluff - B0 (dossier de conception)]]. Aucun script, aucun objet, aucun profil n'a été modifié pour l'écrire.
> **Rien de ce qui suit n'est validé.** Les recommandations sont signalées comme telles et attendent l'accord du propriétaire, une décision à la fois (dossier, section 13).

## 1. Sources relues

| Source | Ce qui en est tiré | Fiabilité |
|---|---|---|
| Dossier d'instructions, version texte `GRAND-CASINO.md` (sections 04, 05, 08, 11, 13) | Règles du bluff, arrivée à table, économie des trois tables, méthode | ✅ lu en entier. La version PDF (`Grand-Casino-Claude.pdf`, datée 45 min plus tard) **n'a pas été lue** : aucun lecteur de PDF installé ⚠️ |
| [[Décisions validées]] | D-01 (aucun pari, aucun hasard dans les gains), D-02 (Aile solo), D-79 (esthétique du hall figée), D-80 (audit seulement) | ✅ |
| `CartesMulti/init.server.luau` (713 lignes) et `Jeux/*.luau` | Moteur de tables à plusieurs du 3e étage | ✅ copie `Scripts/` ; Studio non relu ligne à ligne |
| `Recompenses.luau`, `Statistiques.luau`, `EconomieConfig` | Versements, rendement décroissant, séries | ✅ copie `Scripts/` |
| Studio, version 517 (lecture seule) | Espaces du 2e étage, signalétique « Tables ouvertes » | ✅ relevé, sans capture |

## 2. Mécaniques prévues par le dossier

### 2.1 Le jeu (section 05)

- **Lieu :** première table du **2e étage** (High Roller Lounge, ~~niveau 10 requis~~ **libre dès la première connexion selon D-81**, scripts inchangés jusqu'à l'accord du propriétaire). Le Contrat secret viendra à côté.
- **Joueurs :** 2 à 4, chacun pour soi.
- **Distribution :** le croupier donne **5 cartes privées** à chacun.
- **Déroulé :** **3 tours de table complets**. Chaque joueur joue une carte par tour, donc 3 cartes sur 5.
- **Un coup :** le joueur pose une carte face cachée et annonce une valeur, vraie ou fausse. **Seul le joueur suivant** décide : croire, ou dire « Tu bluffes ! ». Puis ce joueur annonce à son tour.

| Annonce | Le suivant croit | Le suivant défie |
|---|---|---|
| Vérité | Personne ne marque, la carte reste cachée | Carte révélée, **l'auteur** gagne 1 point |
| Bluff | **L'auteur** gagne 1 point, **en privé**, la carte reste cachée | Carte révélée, **le défieur** gagne 1 point |

- **Ce que voient les autres :**
  - le retournement et l'annonce du résultat sont synchronisés ;
  - un bluff qui passe n'est montré qu'à son auteur ;
  - les scores publics ne sont mis à jour **qu'à la fin du tour de table** ;
  - aucun son ni aucune animation visible de tous ne doit trahir un bluff accepté.
- **Fin :** après le 3e tour, le meilleur total gagne. Les premiers ex æquo se partagent **une seule** récompense en crédits.
- **Cas à trancher avant tout paiement :** si tout le monde dit vrai et croit, le score reste à 0–0.

### 2.2 Rejoindre la table (section 04)

- **Panneau « Tables ouvertes »** dans le hall. Il indique le jeu, l'étage, les joueurs en attente et les places libres, et donne accès à « Comment jouer ? ».
- **Choix du siège :** le serveur vérifie dans la même opération l'accès, la disponibilité du joueur et celle du siège. Si deux joueurs visent la dernière place, un seul l'obtient. L'avatar est installé face au croupier.
- **Départ de la partie :**

| Joueurs assis | Comportement |
|---|---|
| 1 | La table reste ouverte, le croupier attend |
| 2 ou 3 | « Prêt » à cocher ou décocher ; distribution dès que tous sont prêts |
| 4 | Décompte de 10 s ; départ immédiat si tous sont prêts, sinon à zéro |
| Une place se libère | Le décompte est annulé ; un ancien chronomètre ne lance jamais une partie |

- **Croupier :** un par table, avec un prénom affiché. La carte suit sa main, du paquet jusqu'au joueur. Chaque geste est court et lisible.
- **Ce qui est public ou privé :** les dos des cartes adverses sont visibles ; les mains et les décisions restent privées.
- **Fin de partie :** « Rejouer à cette table ».
- **Essais demandés :** départ à deux, 4e siège pris puis libéré, reconnexion, deux parties enchaînées.

### 2.3 Économie (section 08, commune aux trois tables)

| Situation | XP | Crédits |
|---|---|---|
| Arrivée puis départ immédiat | 0 | 0 |
| Fin normale | Rester jusqu'au résultat et avoir joué **au moins 1 tour personnel complet** | **Au vainqueur seul.** En cas d'égalité, une récompense divisée à parts égales |
| Dernier adversaire parti | XP partielle à partir de 2 tours personnels complets | 0 |

- **Ce qui compte comme action :** au bluff, une **annonce résolue**. Le temps en salle, « Prêt » et les actions automatiques ne comptent pas.
- **Déconnexion :** le croupier reprend la main du joueur parti. À 2 joueurs ou plus, la partie continue ; en dessous, elle s'arrête et le dernier joueur garde sa série.
- **Série :** seule une **1re place individuelle** dans une partie complète la fait avancer. Les premiers ex æquo **gardent** leur compteur.
- **À mesurer avant de fixer les montants :** durées à 2, 3 et 4 joueurs, gains par minute, gains possibles entre amis. Les essais se font avec des profils isolés et des gains simulés.

### 2.4 Méthode (section 13) et suite (section 11)

- Le bluff est la **première table jouable de bout en bout** : panneau, sièges, mains privées, animations, caméra, résultat. On teste à 2, puis à 4. Les éléments communs serviront au Contrat secret et au Pli d'or.
- **Contrôles communs :**
  - le serveur décide de tout ;
  - les informations privées restent sur le serveur et chez leur destinataire ;
  - une animation interrompue ne produit jamais un second résultat ;
  - chaque versement porte une référence unique (partie + joueur) ;
  - on teste les clics répétés, les départs simultanés et les anciens compteurs ;
  - pour chaque lot, on dit ce que deux amis pourraient gagner en s'arrangeant.
- La **soirée VIP** (4e étage) réutilisera le bluff : il faut donc un moteur réutilisable, pas une table figée.

## 3. Analyse : hasard (D-01) et équilibre

**Le hasard n'entre pas dans le calcul du score** ✅ (déduit des règles) :

- **La main ne décide pas des points.** Une annonce peut porter sur n'importe quelle valeur, et les points dépendent seulement de deux choix : dire vrai ou bluffer, croire ou défier.
- **La main donne seulement de l'information.** Avec 4 rois par paquet, un joueur qui en tient 3 sait qu'une annonce « roi » a des chances d'être fausse. C'est de la déduction, pas un tirage.
- **Le statut est le même que pour les jeux de cartes déjà en place.** Huit américain, rami et belote distribuent aussi des mains au hasard et sont récompensés (Économie V2).

> [!question] À confirmer par le propriétaire
> Cette lecture de D-01 vaut-elle pour le bluff ? Les jeux de cartes existants l'appliquent déjà.

**Équilibre (calcul, non mesuré) 💡 :**

- **Un jeu de « pile ou face » psychologique.** L'auteur gagne quand les deux choix ne concordent pas (vérité défiée, bluff cru). Le défieur ne gagne que s'il démasque un bluff.
- **L'équilibre théorique.** Si l'on compte l'écart de points entre les deux joueurs, il est atteint quand on bluffe **1 fois sur 3** et qu'on défie **1 fois sur 3**. L'auteur gagne alors en moyenne +1/3 de point d'écart par annonce.
- **Aucune place n'est avantagée.** Chaque joueur annonce 3 fois et décide 3 fois, donc l'avantage moyen s'annule sur la partie, quel que soit le premier à jouer.
- **Les égalités seront fréquentes, surtout à 2 joueurs** (6 annonces au total). Elles pèseront sur le partage des récompenses et sur les séries (choix C6 et C7).

## 4. Systèmes existants réutilisables

| Élément | Où | Réutilisable | Remarque |
|---|---|---|---|
| Moteur de tables (attente, Prêt, tours, minuteur, fin, retour en salle) | `ServerScriptService.CartesMulti` | ⚠️ en partie | Ses règles diffèrent du dossier sur plusieurs points (§ 5) |
| Interface de jeu des modules (`nouveau`, `tour`, `fini`, `action`, `ia`, `auto`, `vue(e, k)`, `vuePublique`, `classement`, `infoFin`, `resultat`) | `CartesMulti/Jeux/*.luau` | ✅ | Un module `bluff` pur (sans Roblox) suivrait la même forme. `tour()` renvoie un seul joueur actif, ce qui convient : l'auteur annonce, puis le suivant décide |
| Vue privée par joueur | `vuePartie(t, k)` envoyée par `Etat:FireClient` à chacun | ✅ | Chaque client ne reçoit que sa main |
| Siège attribué de façon atomique | `asseoir()` (lignes 316-345) : vérification puis attribution, sans pause entre les deux | ✅ | Le cas « deux joueurs, une place » est déjà couvert. L'option `sansDistance` existe pour la passerelle de test |
| Sièges créés depuis les chaises (`Seat` + `ProximityPrompt`) ; se lever quitte la table | `construire()` (lignes 588-631) | ✅ | |
| Limite de débit des actions (12 par seconde) et contrôle de la phase | `Action.OnServerEvent` | ✅ | |
| Identifiant unique de partie | `HttpService:GenerateGUID` (`pa.id`), garde `pa.finie` | ✅ | Le modèle `cartes:<partie>:<UserId>` existe déjà pour l'XP des compagnons |
| Ancien délai qui ne relance rien | `task.delay` qui vérifie `t.partie.id == idPartie` (ligne 417) | ✅ | Même principe à appliquer au décompte de 10 s |
| Gains simulés, accélération, passerelle Studio | `gainsSimules`, `vitesse`, `ServerStorage.TestCartesMulti` | ✅ | Pour les essais sans toucher aux profils |
| Versement avec rendement décroissant | `Recompenses.Donner(..., "arcade:<jeu>")` | ⚠️ | **Ne verse pas d'XP sans crédits** (lignes 158 et 185) : les perdants ne pourraient pas recevoir d'XP par ce chemin |
| Montants des cartes | `EconomieConfig` : catégorie `cartes` 100 à 600 ; `PARTIES` (30 s, 3 coups, ×0,5 seul) ; `XP_PAR_CREDIT` 0,2 | ⚠️ | Règles de participation différentes du dossier |
| Séries et statistiques | `Statistiques.FinPartie(joueur, jeu, victoire, score, defi)` | ⚠️ | Seulement victoire ou défaite : toute non-victoire **remet la série à 0** (ligne 52). Le dossier veut que l'ex æquo garde son compteur |
| Classement « Meilleure série », missions, événements | `CasinoConfig`, `Missions.Evenement`, `Evenements.FinPartie` | ✅ | Branchés automatiquement par `FinPartie` |
| Interface de salle d'attente et de résultat | `ClientCartesMulti` | ⚠️ | Base possible ; l'annonce, la décision, le score privé et le score différé sont nouveaux |
| Signalétique « Tables ouvertes » | `GrandCasino.HallS03.Signaletique.TablesOuvertes` | ⚠️ | Décor seulement, rien n'y est branché (idée (j) de [[Idées - Index]]). Hall figé par D-79 : on ne retouche pas le décor, on peut seulement brancher un affichage |
| Profils isolés et mode test | `ModeTestStudio`, passerelles | ✅ | Obligatoires pour tous les essais |

**Absent du projet** (grep dans `Scripts/`) : aucun croupier ni personnage non joueur, aucune animation de distribution, aucune caméra de table.

## 5. Écarts entre `CartesMulti` et le dossier

| Point | `CartesMulti` aujourd'hui | Dossier (bluff) |
|---|---|---|
| Joueur seul | L'ordinateur complète les places | La table attend un adversaire, sans ordinateur |
| Départ | 5 s si tous sont prêts, 20 s sinon ; les joueurs pas prêts sont levés | 2-3 joueurs : attente libre jusqu'à ce que tous soient prêts ; 4 joueurs : décompte de 10 s |
| Joueur parti | L'ordinateur prend sa place | Le croupier reprend la main ; la partie continue à 2 ou plus, s'arrête en dessous |
| Récompense | Tous les rangs, au prorata (25 % à 100 %) | Vainqueur seul ; une récompense partagée entre ex æquo |
| Participation | 3 coups joués soi-même, 30 s minimum, moitié si seul | 1 tour personnel complet (une annonce résolue) |
| Égalité et série | Série remise à 0 | Série conservée |
| Journal public (`noter`) | Texte envoyé à tous | Interdit pour un bluff accepté : il le révélerait |
| Croupier, animations | Aucun | Croupier nommé, carte qui suit sa main |
| Étage | 3e (Diamond Club, niveau 35 ; libre selon D-81) | 2e (~~niveau 10~~ libre selon D-81) |

> [!important] Conséquence
> Adapter `CartesMulti` changerait les règles des jeux du 3e étage, sauf à ajouter des options par jeu. Or ses mécaniques **ne doivent pas changer** (CLAUDE.md, § 12 bis).

## 6. Architecture possible (choix C1)

| Option | Principe | Avantages | Inconvénients |
|---|---|---|---|
| **A** | Ajouter `Jeux/bluff.luau` à `CartesMulti`, avec des options par jeu (sans ordinateur, départ, versement, journal privé, croupier) | Moins de code neuf | Touche un moteur en service et non testé à 2 vrais joueurs ; risque de régression au 3e étage ; le moteur se complique |
| **B** (recommandée 💡) | Nouveau moteur `TablesCroupier`, commun au bluff, au Contrat secret, au Pli d'or et plus tard à la soirée VIP. Il reprend les procédés éprouvés de `CartesMulti` (siège atomique, identifiant de partie, garde contre les anciens délais, gains simulés) **sans le modifier** | `CartesMulti` intact ; règles du dossier appliquées partout ; réutilisable pour la section 11 | Plus de code neuf ; deux moteurs de cartes à maintenir |

Dans les deux cas, le module de règles serait **pur** (sans Roblox) et testable seul : distribution, annonces, décisions, scores, scores privés et différés, fin, ex æquo.

## 7. Contraintes techniques

1. **Le serveur décide de tout** : places, tours, cartes, scores, accès, récompenses. Le client n'envoie que des intentions : annonce (index de carte + valeur choisie dans une liste), croire, défier, prêt, quitter.
2. **Aucune valeur de carte cachée ne quitte le serveur**, sauf vers son propriétaire. La valeur n'est envoyée à tous qu'au moment de la révélation d'un défi.
3. **Messages identiques pour tous**, à l'exception du destinataire d'un point privé :
   - « croit » produit le même message, au même moment, avec la même durée d'animation, que la carte soit vraie ou fausse ;
   - le point privé part dans un message séparé, vers l'auteur seulement.
4. **Scores publics différés** jusqu'à la fin du tour de table ; chaque joueur voit son propre score à tout moment. Limite : à 2 joueurs, la mise à jour de fin de tour révèle aussitôt un bluff accepté (choix C8).
5. **Annonce choisie dans une liste**, sans texte libre : pas de filtrage de texte à prévoir.
6. **Versement unique** : référence `bluff:<partie>:<UserId>` et liste des versements déjà faits. Garde de fin du type `pa.finie`. Une animation interrompue ne relance rien.
7. **Délais** : tout délai vérifie l'identifiant de la partie et la phase avant d'agir (décompte, fin, retour en salle).
8. **XP sans crédits** : impossible par `Recompenses.Donner` (§ 4). Il faut un autre chemin pour l'XP des non-vainqueurs (`DonnerDistinct` ou `Progression.AjouterXp`), qui échappe au rendement décroissant : à décider (C5).
9. **Séries** : garder le compteur d'un ex æquo demande un troisième résultat dans `Statistiques.FinPartie`, qui est un module commun, ou de ne pas l'appeler pour les ex æquo (la partie ne serait alors pas comptée). Choix C7.
10. **Accès** : ~~le 2e étage demande le niveau 10.~~ D-81 rend le 2e étage libre (plan : [[B0-02 Accès aux étages]]) ; la suite reste vraie pour un éventuel déplacement depuis le hall. S'asseoir depuis le panneau du hall déplacerait l'avatar sans passer par les ascenseurs. Il faudrait alors vérifier l'accès (`Zones`) et mettre à jour l'éclairage d'étage du client (`ClientLumiereCasino` gère aujourd'hui les transits d'ascenseur). Choix C10.
11. **Lumières** : toute nouvelle lumière reçoit l'étiquette `LumiereCasino`.
12. **Décor** :
    - hall figé (D-79) ;
    - au 2e étage, on n'enlève rien ; tout retrait va dans `ServerStorage` (règle 2) ;
    - aucune modification des autres bâtiments.
13. **Commandes** : clavier, tactile et manette. Les nouvelles commandes de table relèveraient du système d'actions d'entrée (`InputContext` / `InputAction`) et des invites selon `UserInputService.PreferredInput` (bonnes pratiques Roblox du 15/12/2026).
14. **Animations du croupier** : le croupier est piloté par le serveur ; les animations doivent appartenir au propriétaire ou au groupe du jeu (droits). Rien n'est téléversé sans accord.
15. **Essais** : profils isolés, `ModeTestStudio` actif pendant l'essai seulement, gains simulés. Les vrais essais à 2 puis 4 clients demandent l'intervention du propriétaire.

## 8. Interactions entre joueurs

### 8.1 Déroulé d'un coup

1. Le croupier indique à qui c'est le tour : l'**auteur**.
2. L'auteur choisit une carte de sa main et une valeur, puis valide. La carte glisse face cachée au centre, et la bulle « Roi » s'affiche pour tous.
3. Le **joueur suivant** choisit « Je te crois » ou « Tu bluffes ! ». Les autres attendent.
4. Selon sa décision :
   - **croit** : même animation pour tous. Si c'était un bluff, seul l'auteur voit « +1 (bluff réussi) » ;
   - **défie** : retournement synchronisé, puis annonce publique du point (« Bluff démasqué : +1 Léa » ou « C'était vrai : +1 Marc »).
5. Le joueur suivant devient l'auteur.
6. À la fin du tour de table, les scores publics se mettent à jour.

### 8.2 Qui voit quoi

| Information | Auteur | Joueur suivant | Autres joueurs |
|---|---|---|---|
| Sa propre main | ✅ | ✅ (la sienne) | ✅ (la sienne) |
| Nombre de cartes de chacun (dos) | ✅ | ✅ | ✅ |
| Valeur réelle de la carte posée | ✅ | ❌ (sauf défi) | ❌ (sauf défi) |
| Annonce | ✅ | ✅ | ✅ |
| Décision « croit » ou « défie » | ✅ | ✅ | ✅ |
| Point d'un bluff accepté | ✅ seul | ❌ | ❌ |
| Point d'un défi | ✅ | ✅ | ✅ |
| Scores publics | À la fin du tour de table | Idem | Idem |
| Son propre total | Toujours | Toujours | Toujours |

### 8.3 À plusieurs et entre amis

- **À 3 ou 4 joueurs**, une seule personne décide sur chaque annonce. Les autres regardent : il faut un rythme court et lisible.
- **Social :** fin de partie avec « Rejouer à cette table » ; célébration du vainqueur à la table seulement. Aucun échange de valeur entre joueurs : rien à sécuriser de ce côté.

## 9. Animations, caméra et sons

| Moment | Proposition 💡 | Remarque |
|---|---|---|
| Arrivée du croupier | Personnage R15 fixe, nom affiché, attente animée | Aucun personnage non joueur dans le projet : à créer |
| Distribution | La carte part du paquet dans la main du croupier, puis glisse jusqu'à chaque place (≈ 0,25 s par carte) | Animation côté client, à partir d'un ordre du serveur |
| Main privée | Éventail 2D en bas de l'écran ; en 3D, des dos de cartes devant chaque joueur | Lisible sur téléphone |
| Annonce | Carte posée face cachée au centre ; bulle avec la valeur au-dessus de l'auteur | |
| Croire | Signe de tête du croupier, la carte rejoint la pile ; **identique** en cas de vérité ou de bluff | Aucun son différent |
| Défier | « Tu bluffes ! », retournement synchronisé sur l'heure du serveur (`GetServerTimeNow`), puis +1 public | |
| Bluff réussi | Message discret « +1 », visible par l'auteur seul | Sans son audible par les autres : c'est un son local de l'interface |
| Fin du tour de table | Tableau des scores mis à jour pour tous | |
| Fin de partie | Classement, vainqueur(s), gains (simulés pendant les essais), « Rejouer » | |
| Caméra | Vue fixe de la table à l'assise (le joueur garde la possibilité de la libérer), adaptée au téléphone | Comme la table holographique d'Azure Network |

## 10. Risques

| Risque | Gravité | Piste |
|---|---|---|
| **Fuite d'information** (journal public, son, durée d'animation, données envoyées à tous) révélant un bluff accepté | Haute | Règles 2 et 3 du § 7 ; essai à deux clients prévu par le dossier |
| **Entente entre amis** pour accélérer les gains : l'un bluffe, l'autre croit, puis inversion à la partie suivante | Moyenne | Une seule récompense par partie (l'entente ne multiplie rien) ; rendement décroissant existant ; durée minimale. Gains par minute à mesurer avant de chiffrer |
| **Entente contre un inconnu** à 3 ou 4 : un ami nourrit l'autre en points | Moyenne | Pas de parade simple. À signaler, à observer en essai |
| **Série gonflée** pour le classement « Meilleure série » : un ami perd exprès à chaque partie | Moyenne | Plafond, ou série limitée aux parties contre des joueurs différents ; à décider (C7), rien sans accord (section 13) |
| **0–0 et égalités** : partie nulle partagée sans effort | Moyenne | Choix C6 |
| **Joueur absent** : si le coup automatique est « croire », l'adversaire bluffe sans risque | Moyenne | Choix C9 |
| **Tables vides** : ~~niveau 10 requis~~ (levé par D-81), pas d'ordinateur, serveurs peu peuplés | Moyenne | Panneau « Tables ouvertes », invitation, choix C3 |
| **Régression du 3e étage** si `CartesMulti` est modifié | Haute | Option B (§ 6) |
| **Double versement** (animation interrompue, départs simultanés, ancien délai) | Haute | Référence unique et gardes (§ 7) ; clics répétés à tester |
| **Déplacement depuis le panneau** qui contourne les ascenseurs ou l'éclairage d'étage | Faible | Choix C10 |
| **Droits des animations** du croupier | Faible | Animations propres au jeu, téléversées sur accord seulement |
| **Durée** trop longue à 4 joueurs (12 annonces) | Faible | Délais courts, à mesurer |

**Durées estimées (calcul, non mesuré) ⚠️ :** 6 annonces à 2 joueurs, 9 à 3, 12 à 4. À environ 10 s par annonce décidée, cela donne 1 à 1,5 min à 2 joueurs et 2 à 3 min à 4. Si chaque coup va au bout des délais, compter 3 à 7 min. Le dossier demande de **chronométrer**.

## 11. Choix restant à faire

Questions à présenter **une à la fois** (section 13). Recommandations 💡 entre parenthèses.

| N° | Choix | Options |
|---|---|---|
| C1 | Moteur | A : étendre `CartesMulti` ; B : nouveau moteur commun `TablesCroupier` (💡 B) |
| C2 | Emplacement au 2e étage | `SalonCartes` (x −34 à 34, z 56 à 97), 1 ou 2 des 20 tables solo du `Niveau2_PokerRoom` (rangées dans `ServerStorage`), ou un des 4 `SalonsChampions`. Visite visuelle à faire ; place prévue à côté pour le Contrat secret |
| C3 | Joueur seul | Attendre sans ordinateur, comme le dossier (💡) ; ou proposer en plus une partie d'entraînement sans gains |
| C4 | Paquet et annonces | Paquet de 32 cartes (8 valeurs, du 7 à l'As : annonces plus simples sur téléphone) ou de 52 (13 valeurs) (💡 32) |
| C5 | Montants et XP | Crédits du vainqueur dans la catégorie `cartes` (100 à 600) ; montant de l'XP des participants ; XP partielle ; chemin de versement de l'XP sans crédits. **À fixer après les mesures** |
| C6 | Égalités et 0–0 | Partage égal (dossier) ; reste de division (arrondi inférieur ou au supérieur) ; 0–0 : partage, XP seule ou rien (💡 aucun crédit si le meilleur total est 0) |
| C7 | Séries | Ex æquo qui garde son compteur (modifier `Statistiques` ou ne pas l'appeler) ; règle du joueur qui quitte et du perdant ; parade contre la série gonflée |
| C8 | Scores publics | Mis à jour à la fin du tour de table (dossier), ou seulement en fin de partie (protège mieux le bluff à 2 joueurs) |
| C9 | Délais et absences | Durée d'annonce et de décision (💡 20 s et 15 s) ; coup automatique (💡 annonce vraie d'une carte, décision « croire ») ; retrait après 2 absences |
| C10 | Panneau « Tables ouvertes » | Panneau d'information seulement (on monte à pied ou en ascenseur), ou installation directe à la table depuis le hall (vérification d'accès et éclairage d'étage à gérer) |
| C11 | Croupier | Prénoms, tenue, animations (création et téléversement sur accord) |
| C12 | Reconnexion | Siège libéré tout de suite (💡) ou réservé quelques secondes |
| C13 | Lecture de D-01 | Confirmer que la distribution aléatoire, sans effet direct sur le score, est acceptée comme pour les jeux de cartes existants |
| C14 | « Comment jouer ? » | Exemple du dossier (un 4 annoncé roi) en 3 vignettes, ou démonstration animée par le croupier |

## 12. Découpage proposé (chaque lot sur accord)

| Lot | Contenu | Essais |
|---|---|---|
| B0 | Maquettes HTML des écrans (annonce, décision, scores, résultat, téléphone, manette) et plan technique détaillé | Revue du propriétaire |
| B1 | Module de règles pur et campagne de parties simulées (équilibre, durées théoriques, égalités) | Automatiques, sans interface |
| B2 | Moteur de table : sièges, Prêt, décompte, tours, informations privées, départs ; passerelle `TestBluff` avec joueurs simulés | Studio, profils isolés |
| B3 | Interface client, PC, téléphone et manette | Studio, simulateur d'appareils |
| B4 | Croupier, animations, caméra, sons | Captures et vidéo |
| B5 | Économie en gains simulés, mesure des durées et des gains par minute, puis proposition de montants | Chiffres présentés avant activation |
| B6 | Panneau « Tables ouvertes » et « Comment jouer ? » | Studio |
| B7 | Vrais essais à 2, puis à 4 clients, reconnexion, deux parties enchaînées | **Intervention du propriétaire** |

## 13. Vérifié et non vérifié

- ✅ **Lu :** dossier (version texte), décisions D-01, D-02, D-79, D-80, feuille de route, scripts cités (copie `Scripts/`).
- ✅ **Relevé dans Studio en lecture seule (version 517) :**
  - `Niveau2_Salles` contient `SalonCartes` (256 pièces, x −34 à 34, y 40 à 57, z 56 à 97), `BarSalon` et l'enseigne du bar ;
  - `Niveau2_SalonsChampions` compte 4 salons ;
  - `HallS03.Signaletique.TablesOuvertes` existe.
- ⚠️ **Non vérifié :**
  - version PDF du dossier ;
  - contenu détaillé et place libre de chaque espace du 2e étage (aucune capture) ;
  - comportement réel de `CartesMulti` à 2 vrais joueurs (jamais testé, voir [[Jeux de cartes]]) ;
  - durées et équilibre : calculs seulement.
- **Rien n'a été modifié** dans Studio, dans les profils ou dans les scripts pour cet audit.
