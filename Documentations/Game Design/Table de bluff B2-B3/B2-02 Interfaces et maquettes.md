---
type: game-design
statut: propose
maj: 2026-12-18
source: maquettes de B2 (Assets/UI/Table de bluff/maquettes-B2) ; D-89, D-91, D-94, D-95, D-97, D-104, D-105, D-116 à D-120 ; skills roblox-ui-maker, roblox-game-ux et roblox-input (principes compatibles)
tags: [grand-casino, game-design, interface, systeme/cartes, multijoueur, statut/propose]
---

# B2-02 — Interfaces et maquettes

Retour : [[Table de bluff - B2 et B3 (dossier commun)]] · règles : [[B2-01 Règles consolidées et cas particuliers]].

> [!important] Statut
> - Les maquettes sont des **pages HTML hors ligne**. Elles montrent ce qui est prévu ; **rien n'existe dans Roblox Studio**.
> - Elles remplacent, pour la suite, les maquettes de B0 (`Assets/UI/Table de bluff/maquettes-B0/`), qui restent intactes comme historique.
> - La mise en page, les commandes et les délais marqués 💡 sont des propositions.

## 1. Où sont les maquettes

Dossier : `Assets/UI/Table de bluff/maquettes-B2/`. Ouvrir `index.html` dans un navigateur ; aucune connexion n'est nécessaire.

| Fichier | Contenu |
|---|---|
| `index.html` | Sommaire : partie jouable, écrans, appareils, planches de propositions |
| `maquette.html` | L'application : 32 écrans, quatre appareils, choix du nom public, plein écran |
| `maitres-de-jeu.html` | Victoria (trois variantes) et le deuxième maître de jeu (trois personnages) |
| `table-cartes.html` | Formes de table, feutres, cartes |
| `salon.html` | Salon des cartes : état actuel, vues, plans à une et deux tables |
| `signaletique.html` | Totem (sept états), lutrin, parcours guidé |
| `gc.css`, `scene.js`, `maquette.js`, `ecrans.js`, `partie.js`, `propositions.js` | Feuille de style et scripts communs |
| `img/` | Deux captures existantes du jeu (salon actuel, hall rénové) |

**Dans l'application** : la barre du haut choisit l'appareil (Ordinateur, Téléphone, Tablette, Manette) et le nom public affiché ; les flèches ← → du clavier changent d'écran ; chaque écran a une fiche (but, ce que voit le joueur, règles appliquées, réalisation dans Roblox, commandes).

## 2. Les 32 écrans

| Groupe | Écran | Ce qu'il montre | Réf. |
|---|---|---|---|
| Arriver | Découvrir la table | Arrivée par le portique du salon, lutrin, jalons dorés | D-91 |
| | Attendre des joueurs | Places libres, invitation, rendement connu avant la partie | D-84, D-104 |
| | Départ imminent | État « prêt » de chacun, décompte 💡 | D-97 |
| | Distribution | Cinq cartes privées, aucune animation qui trahit l'ordre de la main | D-97 |
| Jouer | Annoncer | Choix de la carte puis de la valeur, **sans valeur préremplie** (interactif) | D-96, D-97 |
| | L'adversaire décide | Attente identique pour une vérité et pour un bluff | D-89 |
| | Annonce crue | Message commun, puis point secret dans la zone privée | D-89 |
| | Défi et révélation | Bluff démasqué ou vérité défiée (bascule) | D-97 |
| | Regarder les autres | Ce que voit un joueur hors du coup ; aide-mémoire | D-85 |
| | Décider | « Je te crois » ou « Tu bluffes ! », prolongation | D-105 |
| | Fin d'un tour | Points publics, « ? » pour les points secrets des autres | D-89 |
| Conclure | Révélation finale | Bluffs réussis, addition, classement | D-89 |
| | Mort subite | Finalistes, halo doré, un seul tour | D-108 |
| | Résultat | Vainqueur, statut de chacun | D-86 |
| | Égalité parfaite | Partage d'une seule récompense | D-87 |
| | Revanche | Rester ou libérer sa place 💡 | D-97, D-116 |
| Incidents | Premier temps écoulé | Avertissement discret, un indicateur sur trois | D-105 |
| | Deuxième temps écoulé | Avertissement explicite | D-105 |
| | Retrait pour inactivité | Ton factuel, conséquences | D-105 |
| | Un joueur se déconnecte | Siège réservé, délai, transmission de la décision | D-93, D-118 |
| | Partie suspendue | Un seul connecté ; pas de « Terminer maintenant » | D-93 |
| | Revenir dans sa partie | Retour sur le même serveur | D-93, D-117 |
| | Annonce neutralisée | Exception à la règle 3 | D-118 |
| | Quitter la partie | Confirmation ; « Rester » par défaut | D-93 |
| | Plafond horaire | Avertissement discret ou pause (bascule), temps avant le retour | D-104, D-110 |
| Apprendre | Comment jouer ? | Les cinq phrases en vignettes | D-95 |
| | Tutoriel avec Victoria | Hors siège, sans chronomètre | D-95 |
| | Entraînement | Sans aucune récompense, table affichée « recherche » | D-84 |
| | Conseils des premières parties | Désactivables, jamais personnalisés | D-95 |
| | Observer une partie | Vue du spectateur : information publique seulement | D-89 |
| Options | Joker de défi (désactivé) | Maquette à trois joueurs | D-114 |
| | Partie jouable (démonstration) | Une partie entière contre trois adversaires **simulés par la maquette** | — |

> [!warning] La démonstration n'est pas le jeu
> Dans la « partie jouable », les trois adversaires sont simulés par la page pour que le propriétaire puisse essayer le rythme. **Dans le jeu, aucun ordinateur ne joue dans les véritables parties** (D-84, D-99). La page le rappelle à l'écran.

## 3. Organisation de l'écran

| Zone | Contenu | Pourquoi |
|---|---|---|
| Haut gauche | Chronomètre et trois indicateurs d'inactivité | Vu sans quitter la table des yeux ; indicateurs réservés au joueur concerné |
| Haut centre | Bandeau de phase (tour, qui annonce, qui décide) | Répond à « que se passe-t-il ? » |
| Haut droite | Points : publics pour tous, « ? » pour les secrets des autres | Lecture rapide |
| Bas centre | Main de cinq cartes ; sélecteur des huit valeurs au-dessus | Geste principal sous les yeux |
| Bas droite | Bouton d'action et **zone privée** (bord vert, icône d'œil) | Tout ce qui n'est vu que du joueur arrive au même endroit |
| Bas gauche | Aide-mémoire, réductible | Jamais devant la table |

Le centre de l'écran reste libre : on y voit la table, les cartes posées et Victoria.

### Téléphone (lisibilité et fluidité)

- Essayé à 844 × 390 (paysage). Cibles tactiles d'au moins 44 px.
- Les deux boutons de décision occupent les **coins bas** : pouce gauche pour croire, pouce droit pour défier.
- L'aide-mémoire passe en haut à gauche, sous le chronomètre ; les plaques de nom des joueurs proches remontent pour ne pas passer sous la zone privée.
- Le cadrage de la caméra est plus serré, pour garder Victoria et le centre de la table visibles sous le bandeau.
- Une action par écran : choisir la carte, puis la valeur, puis confirmer. Pas de glisser-déposer obligatoire.
- À respecter dans Roblox : marges sûres de l'appareil (`ScreenInsets`), aucune information importante sous les commandes tactiles par défaut.

### Tablette et manette

- Tablette (1024 × 768) : même organisation que l'ordinateur, textes plus grands, cadrage recentré.
- Manette : le bouton doré porte le focus par défaut ; chaque bouton affiche son symbole ; une action destructive (quitter) demande un appui maintenu.

## 4. Commandes 💡 (propositions)

| Action | Clavier et souris | Tactile | Manette |
|---|---|---|---|
| S'asseoir, se dire prêt | `E` | Bouton large en bas | `A` |
| Règles | `H` | Bouton | `Y` |
| Observer, inviter | `O`, `I` | Boutons | `X` |
| Choisir la carte | `←` `→` ou clic | Toucher la carte | Croix directionnelle |
| Choisir la valeur | `1` à `8` ou clic | Toucher la valeur | `LB` et `RB` |
| Annoncer | `Entrée` | Bouton sous le pouce droit | `A` |
| Je te crois | `C` | Coin bas gauche | `A` |
| Tu bluffes ! | `B` | Coin bas droit | `X` |
| Prolonger de 10 s | `P` | Bouton près du chronomètre | Bouton ciblé |
| Quitter | `Échap` puis confirmation | Bouton puis confirmation | `B` maintenu |

Les touches réservées par Roblox (menu, discussion, liste des joueurs) ne sont pas utilisées. La touche `B` du clavier et le bouton `B` de la manette n'ont pas le même rôle : l'affichage montre toujours le symbole de l'appareil en cours.

## 5. Ce qui est réalisable dans Roblox

Les maquettes n'emploient que des éléments faisables avec les outils du projet. Elles n'utilisent aucune image externe en dehors de deux captures du jeu.

| Élément de la maquette | Réalisation prévue | Remarque |
|---|---|---|
| Vue de la table | Caméra `Scriptable` fixe par siège, repères du contrat ([[B3-04 Contrat entre le décor et le moteur]]) | Le décor dessiné en SVG tient lieu de vue 3D |
| Panneaux, boutons, bandeaux | `ScreenGui`, cadres à coins arrondis, filets (`UIStroke`), dégradés (`UIGradient`) | Aucune image à téléverser pour la première table |
| Cartes de la main | Cadres avec texte (valeur) et symbole d'enseigne | Les enseignes en image sont une option de B6 |
| Cartes sur la table | Pièces 3D réutilisées ; **aucune face chez les autres clients** | [[B3-02 Confidentialité, réseau et protections]] |
| Chronomètre | Anneau piloté par l'heure du serveur | Un seul message donne l'échéance |
| Invites de touche | Selon `UserInputService.PreferredInput` | Pas de test sur la seule présence d'un écran tactile |
| Commandes | `InputContext` propre à la table, avec ses `InputAction` | Désactivé hors de la table |
| Animations | Interpolations côté client, courtes (0,2 à 0,5 s) ; option « réduire les mouvements » | Même durée pour une vérité et pour un bluff |
| Polices | Titres en capitales espacées, chiffres à empattements, texte courant en Gotham | ⚠️ Polices exactes à vérifier dans Studio en B6 ; la copie `Scripts/` montre surtout Gotham |
| Adaptation aux écrans | Tailles en proportion de la hauteur d'écran | Trois réglages : téléphone, tablette, ordinateur et manette |

## 6. Vérifications faites sur les maquettes

| Vérification | Résultat |
|---|---|
| ✅ Chargement de chaque écran sur chaque appareil (navigateur sans affichage) | 32 écrans × 4 appareils = 128 combinaisons ; 0 erreur de script ; 0 élément qui déborde du cadre |
| ✅ Parties automatiques de la démonstration | 300 parties ; aucune incohérence de règle relevée (points, rotation, départage, mort subite, exclusion) |
| ✅ Captures regardées une à une | Annonce, décision, défi, annonce crue, résultat, découverte, planches de propositions |
| ⚠️ Non vérifié | Aucun essai sur un vrai téléphone, une vraie tablette ni une vraie manette ; aucun essai dans Studio ; le rendu réel des polices et des dégradés de Roblox |

Les 300 parties automatiques contrôlent la **page de démonstration**, pas le futur moteur : elles ne remplacent ni le simulateur ni les tests de B4 ([[B2-08 Différences avec le simulateur et tests ciblés]]).

## 7. Ce que les maquettes ne montrent pas encore

- Le son : il sera traité en B6 (retours discrets, rien qui trahisse un bluff).
- Les effets personnalisés de victoire : aucun en V1 (D-116).
- Le réglage « réduire les mouvements » et la désactivation des conseils : montrés comme principes ; leur mémorisation permanente demande une autorisation (profils).
