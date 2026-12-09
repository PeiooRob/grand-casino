---
type: game-design
statut: remplace
maj: 2026-12-09
source: AzureNetworkConfig, registre Salons.Saphir, pavillon « Observatoire des Flux » (Studio, lu le 09/12/2026), décisions D-01, D-02, D-13, D-21 ; proposition de Claude
tags: [grand-casino, game-design, idee, zone/salon-saphir, zone/aile-prestige, statut/propose]
---

# Azure Network — Concept (proposition à valider)

Retour : [[Salon Saphir]] · Décisions : [[Décisions validées]] · Comparaison : [[Salon Rubis]], [[Sapphire Tactics]]

> [!success] Concept validé le 09/12/2026 à 17 h 56 (D-42)
> AN-1 à AN-10 validés selon les propositions ; AN-11 prévu plus tard. Le propriétaire a ajouté des exigences (D-43).
> **La référence est désormais [[Azure Network]].** Cette note est conservée pour l'historique de la proposition.

> [!caution] Statut d'origine 💡
> **Proposition de Claude du 09/12/2026, non validée.** Aucune construction ni programmation tant que le propriétaire n'a pas validé le concept (décision D-41). Les points à trancher sont listés à la fin.

## 1. Ce qui existe déjà ✅ (vérifié dans Studio le 09/12/2026)

| Élément | État |
|---|---|
| `ReplicatedStorage.AilePrestige.AzureNetworkConfig` | Identité (`AZURE_NETWORK`, talent **LOGIQUE**, « Observatoire des Flux · Salon Saphir · Solo »), 4 difficultés (textes seulement), 5 étoiles **provisoires**, record (score max ; secondaires temps et connexions). Statut `a_programmer` |
| Registre `Salons.Saphir` | Jeu déclaré, statut `a_programmer`, pavillon `Network` |
| Bornes | `AzureNetwork_1` (−171,1 ; 3,25 ; 190) et `AzureNetwork_2` (… ; 198), solo, avec un point de placement du joueur. Elles se branchent seules quand le jeu passe « actif » |
| Pavillon « Observatoire des Flux » | ≈ 363 pièces : sculpture centrale « Nœud des flux », générateurs Nord et Sud, 2 relais de cristal, halo suspendu, carte murale « CARTE DES FLUX · Réseau d'azur », conduits au sol, enseigne |
| Moteur commun de l'Aile | Sessions, bornes, accès, étoiles payées une seule fois, records, classement `AilePrestige_AzureNetwork_v1`, tutoriels, statistiques, anti-triche |
| Sauvegarde prévue | `AilePrestige.Saphir.AzureNetwork` (format standard de l'Aile) |
| Règles, générateur, interface, sons | **Rien.** Aucun code de jeu n'existe |

Les textes actuels de la configuration :
- **Difficultés :**
  - Normal : « relier les premiers nœuds d'énergie » ;
  - Avancé : « flux croisés et relais » ;
  - Expert : « générateurs multiples, pertes d'énergie » ;
  - Hyper : « trois réseaux d'affilée, chrono serré ».
- **Étoiles :**
  1. réseau Normal ;
  2. réseau Avancé ;
  3. réseau Expert ;
  4. Expert ou Hyper avec les « connexions de référence » ;
  5. Hyper : 3 réseaux en moins de 8 min.

> [!warning] Risque de doublon
> Telle quelle, cette configuration ressemble beaucoup à **Ruby Prism** : énigme de logique, « mouvements de référence », Hyper en 3 énigmes en moins de 8 min. Graphify relie d'ailleurs les deux jeux (lien déduit « semantically similar »). La proposition ci-dessous les différencie.

## 2. Concept proposé : « Rétablir le réseau d'azur »

**Fantasme du joueur :** je suis l'ingénieur de la citadelle Saphir. Les lignes d'énergie sont coupées : je **conçois moi-même un réseau** qui alimente chaque phare **exactement** comme il faut, avec un matériel limité, et je cherche le réseau **le plus élégant**.

**Genre :** jeu de **construction de réseau et de flux**. On construit un graphe et on répartit des quantités, sous contraintes. C'est un puzzle de planification sans adversaire et sans hasard.

### Les éléments du plateau
Grille de 5×5 à 7×7 « points d'ancrage » vue de dessus.

| Élément | Rôle | Règle |
|---|---|---|
| **Générateur d'azur** | Source | Produit **N unités** de flux (chiffre affiché). Il n'est pas obligé de tout utiliser, sauf règle « Générateur saturé » (Expert) |
| **Phare** | Destination | Demande **exactement D unités**. Allumé seulement s'il reçoit D. **Moins = éteint, plus = surcharge** (rouge) |
| **Relais de cristal** | Jonction | Ne produit rien ; répartit le flux. A un nombre de **ports** limité (2 à 4 conduits) |
| **Conduit** | Lien | Ligne droite horizontale ou verticale entre deux éléments alignés, sans obstacle. **Simple** (1 unité) ou **double** (2 unités). Un conduit **ne peut pas croiser** un autre conduit |
| **Échangeur** (Avancé et plus) | Croisement | Case spéciale où deux conduits peuvent se croiser sans se mélanger |
| **Obstacle / faille** | Terrain | Bloque les conduits |
| **Nœud instable** (Expert et plus) | Contrainte | Laisse passer au plus K unités au total, sinon il grille |
| **Perte d'énergie** (Expert et plus) | Contrainte | Un conduit de plus de 3 cases perd 1 unité en route |

### Déroulement d'une partie
1. Le serveur génère un réseau **toujours soluble**. Un solveur le vérifie et calcule la **solution optimale** (le minimum de matériel).
2. Le joueur pose et retire des conduits librement : toucher un élément, puis un élément aligné ; un deuxième toucher passe en double, un troisième retire. Il peut annuler et recommencer.
3. **Aperçu en direct** : chaque phare affiche ce qu'il reçoit (par exemple 2/3). Les règles de flux sont partagées entre serveur et client.
4. Quand tout est allumé, le joueur appuie sur **ACTIVER LE RÉSEAU**. Le serveur, seul juge, vérifie et calcule le score.
5. **Matériel :** chaque carte fournit un nombre limité de segments de conduit. Un conduit double coûte deux fois plus. Il y a plusieurs solutions valides ; la meilleure économise le plus de matériel.

### Pourquoi c'est stratégique et rejouable
- **Plusieurs solutions valides**, mais une seule optimale. On gagne facilement, on maîtrise difficilement : l'étoile 4 et le record se jouent là.
- **Arbitrages permanents :** un conduit double court ou deux simples longs ? passer par un relais (qui consomme un port) ou contourner ? un échangeur ou un détour ?
- **Planification globale :** un conduit posé tôt peut bloquer une ligne indispensable plus tard (pas de croisement).
- **Génération procédurale** avec solveur : des milliers de réseaux différents, jamais deux fois le même.
- **Zéro hasard** dans le jeu et dans les gains (D-01).

### Exemple (niveau Normal)
- Un générateur **3** au centre.
- Deux phares : **2** au nord, **1** à l'est. Un obstacle entre le centre et l'est.
- Solution : un conduit **double** vers le nord, et un conduit **simple** qui contourne l'obstacle par un relais.
- Une solution qui gaspille du matériel allume aussi les phares, mais rapporte moins de score.

## 3. Différences avec les autres jeux de l'Aile Prestige

| Jeu | Talent | Le joueur… | Nature |
|---|---|---|---|
| Ruby Pulse | Réflexes | frappe des impulsions en rythme | Action, timing |
| Ruby Prism | Logique optique | **tourne** des pièces **déjà placées** pour guider des rayons | Énigme à solution unique |
| Crimson Code | Mémoire | mémorise et reproduit des suites de runes | Mémoire |
| Sapphire Tactics | Stratégie | affronte une IA au tour par tour | Adversaire |
| **Azure Network** | **Logique de réseau** | **construit** le réseau à partir de rien, **répartit des quantités**, **gère un budget** | **Construction et optimisation**, plusieurs solutions, sans adversaire |

## 4. Les quatre difficultés (proposition)

| | NORMAL | AVANCÉ | EXPERT | HYPER |
|---|---|---|---|---|
| Grille | 5×5 | 6×6 | 7×7 | 7×7 |
| Générateurs | 1 | 2 | 2 à 3 | 3 |
| Phares | 2 à 3 | 3 à 4 | 4 à 6 | 5 à 6 |
| Relais | 0 à 1 | 1 à 2 (ports limités) | 2 à 3 | 3 |
| Échangeurs | — | 1 à 2 | 1 à 2 | 2 |
| Pertes, nœuds instables | — | — | ✔ | ✔ |
| Matériel | Généreux | Juste | Serré | Serré |
| Chrono | Non | Non | Indicatif (score) | **Oui** |
| Durée visée | 2 à 3 min | 4 à 5 min | 6 à 8 min | 8 à 12 min |

Le 7×7 est le maximum, pour la lisibilité sur téléphone (même choix que Ruby Prism en 8×8).

### HYPER : deux options à trancher
- **Option A** (configuration actuelle) : **3 réseaux d'affilée en moins de 8 min**, avec toutes les règles. Simple, mais très proche du Hyper de Ruby Prism.
- **Option B** (proposée, plus originale) : **réseau évolutif en 3 phases**.
  - Même carte du début à la fin. À chaque phase, une **avarie** annoncée change la carte : un conduit coupé, un phare qui demande plus, un générateur affaibli.
  - Le joueur garde son réseau et n'a droit qu'à **un nombre limité de modifications** par phase.
  - Il faut donc **anticiper** dès la phase 1 : c'est le cœur stratégique du jeu.
  - Chrono global.

## 5. Étoiles, progression, récompenses

**Montants existants** (identiques à Sapphire Tactics) :
- étoiles : 500 / 1 000 / 1 800 / 3 000 / 4 800 Crédits ;
- XP : 200 / 300 / 500 / 750 / 1 200 ;
- total : **11 100 Crédits et 2 950 XP**, versés une seule fois.

Ce sont des sources distinctes, hors rendement décroissant, et les récompenses de l'Aile restent inchangées (D-13).

| Étoile | Proposition |
|---|---|
| 1 | Rétablir un réseau Normal ou plus |
| 2 | Rétablir un réseau Avancé ou plus |
| 3 | Rétablir un réseau Expert ou Hyper |
| 4 | Expert ou Hyper avec le **matériel optimal** (ou optimal + 1 : à décider) |
| 5 | Hyper réussi selon l'option choisie (A : 3 réseaux en moins de 8 min ; B : 3 phases en moins de X min) |

- **Score (proposition) :** base selon la difficulté (1 000 / 1 500 / 2 200 / 3 000, comme Tactics) + 150 par segment économisé par rapport au budget + bonus de temps (Expert et Hyper) + bonus « sans annulation ».
- **Records :** par difficulté (score, temps, matériel). Classement mondial par score.
- **Progression :**
  - les 5 étoiles comptent pour les **15 étoiles** du Cœur de Saphir ;
  - tutoriel obligatoire à la première partie, sans récompense ;
  - statistiques et XP des compagnons, comme les autres jeux.
- **Partie invalide** (abandon, déconnexion, temps Hyper dépassé) : 0 Crédit, aucune étoile, aucune pénalité.

## 6. Interface et environnement visuel (proposition)

**Monde 3D local**, comme Sapphire Tactics : la **Table holographique de l'Observatoire**, construite chez le joueur seul au-dessus du salon et détruite à la fin.
- Grille de marbre nuit et d'or, avec un ciel étoilé.
- **Générateurs** en piliers-turbines bleus, inspirés des générateurs Nord et Sud du pavillon.
- **Relais** en cristaux taillés, comme les relais de cristal du décor.
- **Phares** en lanternes qui s'allument en azur, et en rouge en cas de surcharge.
- **Conduits** en faisceaux lumineux parcourus d'impulsions, plus épais quand ils sont doubles.
- **Échangeurs** en petites arches. **Pertes** : faisceau qui pâlit.

**Interface** (thème Saphir bleu et or, canevas 1920×1080 adapté au téléphone) :
- bandeau d'objectif : phares allumés x/y ;
- jauge de **matériel** ;
- chrono (selon la difficulté) ;
- fiche de l'élément sélectionné ;
- boutons ANNULER, RECOMMENCER, **ACTIVER LE RÉSEAU**, PAUSE et RÈGLES ;
- écran de fin : score, matériel utilisé comparé à l'optimum, étoiles.

**Commandes :** souris, tactile, manette, clavier. Indices lisibles **sans les couleurs** : chiffres et formes.

**Tutoriel interactif en 6 étapes :**
1. un conduit ;
2. le double ;
3. la demande exacte ;
4. le relais ;
5. le matériel ;
6. activer.

**Sons** (choisis puis à valider à l'écoute) : bourdonnement du réseau, déclic de pose, carillon des phares.

## 7. Sécurité et technique (proposition)

- **Le serveur est seul juge :**
  - il génère les cartes, garde la solution et l'optimum ;
  - il valide chaque intention (poser ou retirer un conduit, activer) ;
  - il calcule le score.
- Le client n'envoie que des **intentions** et ne reçoit **jamais la solution**.
- Limites de débit du moteur commun.
- Une **logique partagée** (`AzureNetworkLogique`) permet l'aperçu instantané côté client.
- **Générateur et solveur côté serveur :**
  - aucune carte impossible ;
  - optimum calculé hors chrono ;
  - temps de génération borné.
- **Profils de test isolés**, passerelle de test Studio, bots pour les tests réels.
- **Préparation de l'épreuve du Cœur de Saphir :** une phase « network » plus courte, avec 3 vies partagées. Elle ne sera **pas programmée** tant que le propriétaire ne l'a pas demandé (D-21).

## 8. Reste à créer (si le concept est validé)

1. `AzureNetworkLogique`, la règle partagée, et ses tests.
2. Le générateur et le solveur serveur.
3. Le module serveur `AilePrestigeJeux.AzureNetwork`.
4. Le client `AzureNetworkClient` : monde 3D, interface, tutoriel, animations.
5. La mise à jour de `AzureNetworkConfig` : textes, étoiles 4 et 5, réglages. **Archivée avant.**
6. Le passage au statut « actif » dans le registre.
7. Les tests réels, les simulations d'équilibre, la documentation, l'export des scripts et la sauvegarde **sans publication**.

## 9. Décisions à valider par le propriétaire

| N° | Décision | Proposition de Claude |
|---|---|---|
| AN-1 | Concept général : construction de réseau, flux à quantités exactes, budget de matériel, plusieurs solutions | Oui |
| AN-2 | Mode HYPER : A (3 réseaux en moins de 8 min) ou B (réseau évolutif en 3 phases) | **B** |
| AN-3 | Étoile 4 : matériel optimal exact, ou optimal + 1 | Optimal exact en Expert, optimal + 1 accepté en Hyper |
| AN-4 | Aperçu en direct des phares (x/y) ou seulement à l'activation | **En direct** : la difficulté est dans l'optimisation |
| AN-5 | Chrono : seulement en Hyper (et indicatif en Expert) | Oui |
| AN-6 | Grille maximale 7×7 (lisibilité mobile) | Oui |
| AN-7 | Barème de score (base, matériel économisé, temps) | Valeurs de la section 5, à affiner par simulation |
| AN-8 | Récompenses : montants actuels inchangés (11 100 Crédits, 2 950 XP) | Oui (D-13) |
| AN-9 | Mise en scène : monde 3D local (Table holographique) | Oui |
| AN-10 | Noms des éléments : Générateur d'azur, Phare, Relais de cristal, Conduit, Échangeur, Nœud instable | Oui |
| AN-11 | Défi quotidien (même réseau pour tous) | **Plus tard**, idée non incluse dans la première version |
