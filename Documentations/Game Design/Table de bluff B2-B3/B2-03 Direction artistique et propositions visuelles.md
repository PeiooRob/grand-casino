---
type: game-design
statut: propose
maj: 2026-12-18
source: D-83, D-85, D-92, D-94, D-116, D-120 ; B0-03 Implantation au 2e étage (relevé de la version 517) ; planches de B2 (maitres-de-jeu.html, table-cartes.html, salon.html) ; skills premium-world-builder, grand-casino-ajout-decor et roblox-ui-maker (principes compatibles)
tags: [grand-casino, game-design, direction-artistique, decor, systeme/cartes, statut/propose]
---

# B2-03 — Direction artistique et propositions visuelles

Retour : [[Table de bluff - B2 et B3 (dossier commun)]] · contrat technique du décor : [[B3-04 Contrat entre le décor et le moteur]].

> [!important] Statut
> - La **direction** est ✅ fixée par le propriétaire (D-120) : « Art déco, marbre noir et ivoire, laiton brossé, velours bordeaux, éclairages chauds, monogramme GC, animations élégantes et interfaces modernes », en cohérence avec le hall rénové.
> - Tout le reste de cette note est une série de 💡 **propositions à choisir**. Rien n'est construit dans Studio. Rien n'est acheté ni téléversé.
> - Les planches sont des **dessins d'intention**, pas des rendus de Roblox Studio. Elles n'emploient que des formes réalisables avec des pièces simples.

Planches : `Assets/UI/Table de bluff/maquettes-B2/` → `maitres-de-jeu.html`, `table-cartes.html`, `salon.html`.

## 1. Principes

| Principe | Application |
|---|---|
| Une table de jeu de société haut de gamme | Bois noir laqué, filet de laiton brossé, feutre profond. **Aucun jeton, aucune zone de mise, aucun pot** (D-94) |
| Continuité avec le hall | Mêmes matières (marbre noir et ivoire, laiton, velours bordeaux), mêmes éclairages chauds, monogramme GC |
| Une couleur par jeu | Bordeaux pour le Bluff ; bleu nuit, vert émeraude, noir et or réservés aux futurs jeux (D-92) |
| La lecture se fait dans l'interface | Les cartes de la main sont à l'écran ; la 3D porte l'ambiance. C'est ce qui garantit la lisibilité sur téléphone |
| Rien ne trahit un bluff | Aucun geste, regard, son, lumière ni délai ne dépend de la carte posée (D-89, D-96) |
| Sobriété des effets | Animations courtes ; un seul effet de victoire, identique pour tous ; aucun effet payant en V1 (D-116) |

## 2. Maîtres de jeu

Éléments imposés à tous ✅ (D-92) : avatar R15, chemise blanche, gilet bordeaux, pantalon noir, nœud papillon, boutons dorés, badge nominatif, monogramme GC. Pour Victoria : cheveux bruns attachés, montre discrète. Bulles en français, sans voix de synthèse.

### Victoria — trois variantes 💡

| Variante | Détails | Remarque |
|---|---|---|
| **A · Chignon haut** (recommandée) | Gilet droit à trois boutons dorés, nœud papillon noir | La plus simple à construire, la plus lisible de loin |
| B · Queue basse | Gilet à col châle, nœud papillon bordeaux, gants blancs | Plus habillée ; les gants rendent les mains moins expressives |
| C · Chignon et gilet croisé | Gilet croisé à quatre boutons, broche en éventail, boucles dorées | La plus « soirée » ; demande plus de petites pièces |

### Deuxième table — trois personnages 💡

Demande du propriétaire ✅ (D-116) : « un personnage distinct, avec la même identité vestimentaire mais un prénom, un visage et quelques détails différents ». Victoria peut être dupliquée pendant les essais seulement.

| Personnage | Détails | Remarque |
|---|---|---|
| **Gabriel — Maître de jeu** (recommandé) | Cheveux noirs plaqués, fine moustache, pochette ivoire | Se distingue de Victoria au premier coup d'œil |
| Hélène — Maîtresse de jeu | Carré blond, boucles dorées, broche en éventail, col châle | Plus proche de Victoria : la différence repose sur la coiffure |
| Auguste — Maître de jeu | Cheveux gris, lunettes rondes en laiton, gilet croisé, chaîne de montre, jarretières de manches | Le « doyen » du salon |

Les prénoms déjà réservés (Édouard, Céleste, Alexander, D-92) ne sont pas repris.

### Comment les construire 💡

| Voie | Ce que c'est | Coût | Limites |
|---|---|---|---|
| **1 · Sans ressource importée** (recommandée pour la première table) | Personnage R15 standard, couleurs de corps ; gilet, nœud, badge et insigne faits de pièces fines soudées au torse | Aucun Robux, aucun téléversement | Aspect plus « blocs », cohérent avec les avatars des joueurs ; visage simple |
| 2 · Articles du catalogue | Tenue appliquée par `HumanoidDescription`, avec des articles gratuits | À vérifier article par article ; aucun achat sans accord | Dépend d'articles de tiers, qui peuvent changer ou disparaître |
| 3 · Vêtements sur mesure | Chemise et gilet dessinés pour le casino | Téléversement payant : accord nécessaire | La plus fidèle aux dessins ; à étudier en B6 seulement |

Animations : une animation de repos, puis des gestes calculés en direct (`IKControl`) pour distribuer et désigner le décideur (D-92).

⚠️ Non vérifié : le rendu réel d'un personnage de la voie 1 dans Studio. Une Victoria provisoire sera montrée sur captures au jalon 1.

## 3. La table

| Forme | Pour | Contre |
|---|---|---|
| **A · Ronde, de salon** (recommandée ; celle des écrans) | Les joueurs se font face : on lit les visages, c'est le sujet du jeu. Forme la moins « casino ». Simple : un cylindre, un anneau de laiton | — |
| A′ · Octogone | Même disposition, silhouette Art déco plus marquée | Huit pans à ajuster : un peu plus de pièces |
| B · Demi-lune | Très lisible : tous regardent la maîtresse de jeu | Forme typique des tables de casino, **à éviter** pour l'image du jeu ; les joueurs se voient de profil |

- Diamètre d'environ 12 studs. Cinq positions en étoile : la maîtresse de jeu et quatre sièges. Le côté ouvert reçoit la vue de table et les spectateurs.
- **Feutre** : bordeaux profond (recommandé, couleur du Bluff et du gilet de Victoria) ; vert bouteille (plutôt réservé au Pli d'or) ; anthracite (sobre, mais se confond avec le marbre noir).

## 4. Les cartes

32 cartes, du 7 à l'As, quatre exemplaires de chaque valeur ✅ (D-85). **Seule la valeur compte** dans le jeu.

| Proposition | Description | Remarque |
|---|---|---|
| **A · Enseignes discrètes** (recommandée ; celle des écrans) | Grande valeur au centre, petit index en coin ; rouge et noir | L'enseigne anime la main mais ne joue aucun rôle |
| B · Cartes « maison » | Sans enseigne : un losange de laiton, la valeur seule | Encore plus lisible, mais moins « jeu de cartes » |

- **Dos** : bordeaux à rayures, monogramme GC dans un losange.
- **Tailles** : sur téléphone, la carte montre la valeur seule ; à la révélation, une grande carte.
- ⚠️ Avec la proposition A, il faut dire au joueur, dans les règles et le tutoriel, que l'enseigne ne compte pas.

## 5. Le salon des cartes

Relevé de la version 517 (B0-03) : salon d'environ 68 studs sur 43, ouvert au sud sur l'atrium, en face de l'escalier nord. Aujourd'hui : plafond saumon, moquette rouge quadrillée, quatre tables solo aux angles, statue et tapis au centre.

### Plan 💡

| Demande du propriétaire (D-116) | Réponse du plan |
|---|---|
| Une table au premier jalon | Table 1 **au centre** du salon, visible depuis l'atrium et l'escalier ; Victoria dos au mur nord |
| Deux tables avant publication | Table 2 **à l'ouest**, à 23 studs de la première, avec son propre maître de jeu |
| Compatible avec quatre tables | Le moteur accepte autant de tables que le décor en déclare. **Dans le salon, trois postes tiennent à l'aise.** Une troisième table de bluff peut occuper l'alcôve est tant que le Contrat secret n'existe pas. La quatrième demande un autre emplacement : décision à prendre plus tard, selon la fréquentation |
| Place pour le Contrat secret | Alcôve est réservée, de la taille d'une table de bluff |
| Spectateurs | Un arc de 3 à 4 studs au sud de chaque table, hors du passage : 8 à 12 personnes |
| Espaces d'attente | Deux banquettes près de l'entrée, avec vue sur les tables |
| Favoriser les tables occupées | Totem et lutrin mettent en avant la table où il manque un joueur ; le joueur reste libre |

> [!warning] Limite à connaître
> Le salon ne contient pas confortablement **quatre tables de bluff plus le Contrat secret**. Le plan en garantit trois postes au total. C'est signalé ici plutôt que découvert en B5.

### Trois niveaux de travaux 💡

| Niveau | Contenu | Remarque |
|---|---|---|
| 1 · La table seule | Table, sièges, tapis, lutrin et une lumière, posés dans le salon actuel | Le moins de travail ; la table jure avec le décor ancien |
| **2 · Le salon habillé** (recommandé) | Niveau 1, plus l'habillage du salon : mur nord, pilastres, sol, appliques, enseigne | Rien n'est touché en dehors du salon. C'est ce que montrent les dessins |
| 3 · Tout l'étage | Rénovation générale du 2e étage | Hors périmètre : aucune décision ne la prévoit (B0-03 : « aucune modification du reste de l'étage sans décision ») |

Vue proposée : mur de velours bordeaux à rayons de laiton, médaillon GC, appliques en éventail, tapis bordeaux à filet de laiton, portique d'ivoire à l'entrée.

## 6. Ce qui est réalisable dans Roblox Studio

| Élément | Construction prévue | Remarque |
|---|---|---|
| Plateau et feutre | Cylindres ancrés ; feutre en `Fabric`, laque en `SmoothPlastic`, filet en `Metal` | Aucune union coûteuse, aucune transparence superposée |
| Sièges | Quatre `Seat` à dossier de velours, repérés par un attribut de numéro | Ordre visuel fixe (D-97) |
| Cartes sur la table | Pièces fines avec un `SurfaceGui` : dos dessiné par des cadres, valeur écrite en texte | Aucune image à téléverser. Une carte cachée n'a pas de face chez les autres joueurs |
| Murs, pilastres, sol | Pièces simples, matières existantes du hall | Dossier dédié, module de bascule |
| Éclairage | **Une seule lumière réelle par table**, étiquetée `LumiereCasino` ; appliques et jalons en surfaces `Neon` | Le moteur ignore les lumières au-delà d'environ 64 |
| Budget | Environ 120 à 180 pièces par table, sièges et maître de jeu compris | Estimation de B0, **à mesurer** dans Studio en B5 |

Méthode de décor du projet : tout nouvel ajout dans un dossier dédié ; décor pur sans collision ni ombre portée pour les petits détails ; contrôle des doublons, des collisions et des passages ; capture de nuit ; rien n'est détruit.

## 7. Autorisations liées au décor 🔒

Chacune est séparée et **aucune n'est donnée** : ranger les quatre tables solo du salon, la statue et le tapis dans `ServerStorage` (D-83) ; habiller le salon ; créer Victoria ; tout téléversement ou achat. Liste complète : [[B3-06 Autorisations nécessaires]].

## 8. Non vérifié

- Positions exactes des tables solo et des éléments à ranger ; passages à pied ; rendu de nuit. Ces contrôles se font dans Studio, en B5.
- Nombre réel de pièces et coût de rendu.
- Lisibilité du personnage et de la table à la distance de la caméra de jeu.

## 9. Choix attendus

Variante de Victoria ; personnage de la deuxième table ; voie de construction ; forme de la table ; feutre ; cartes ; niveau de travaux du salon ; emplacement des tables 3 et 4. Ils sont regroupés dans [[B2-B3 Décisions restantes]].
