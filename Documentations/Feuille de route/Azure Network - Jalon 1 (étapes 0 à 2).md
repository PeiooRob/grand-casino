---
type: feuille-de-route
statut: verifie
maj: 2026-12-09
source: tests et campagnes exécutés par Claude dans Roblox Studio (mode édition et Play) le 09/12/2026, place version 385
tags: [grand-casino, feuille-de-route, azure-network, zone/salon-saphir, systeme/tests, statut/verifie]
---

# Azure Network — Jalon 1 : étapes 0, 1 et 2

Retour : [[Azure Network - Plan de réalisation]] · Règles : [[Azure Network]] · Tests : [[Registre des tests]]

> [!info] Résumé
> - **Étapes 0, 1 et 2 terminées** le 09/12/2026. Arrêt demandé par le propriétaire avant l'étape 3.
> - Place **sauvegardée en version 385**, sans publication.
> - **Aucun script existant n'a été modifié.** 5 modules ont été créés. Le jeu reste invisible : bornes `a_programmer`.

## Étape 0 — Préparation ✅
- **Studio identique à la version 378 :** 116 empreintes sur 116 identiques à l'export `Scripts/`.
- **Archive** `AncienneVersionScripts.AzureNetworkConfig_AvantAzureNetwork`, avec `ParentOrigine` et `NomOrigine`. Elle est identique à l'original, qui n'est pas modifié.
- **Dossier de développement** `ServerStorage.AzureNetworkDev`, hors du moteur.
  - Pourquoi : le moteur charge tous les modules de `AilePrestigeJeux` au démarrage. Un module encore incomplet y produirait un avertissement.
  - Le solveur et le générateur rejoindront `AilePrestigeJeux.AzureNetwork` à l'étape 4.
- **Images de référence tierces** exclues de GitHub (`.gitignore`). Elles restent sur le PC (décision du propriétaire).

## Étape 1 — Règles partagées `AzureNetworkLogique` ✅
**Emplacement :** `ReplicatedStorage.AilePrestige.AzureNetworkLogique`, 15 052 octets. Aucun script ne le charge encore.

Fonctions :
- `Preparer` : liens possibles, croisements, échangeurs ;
- `Verifier`, `Poser`, `Jauge`, `Inverser`, `Retirer` ;
- `Evaluer` : circulation, états, problèmes, bilan d'énergie ;
- `Cout`, `Difference` : modifications du mode Hyper ;
- `Encoder`, `Decoder` : transport réseau ;
- `Signature`, `DepuisTexte`, `Texte`.

**Tests unitaires** (`AzureNetworkDev.TestsAzureNetwork`) : **76 réussis sur 76**.

| Groupe | Ce qui est vérifié |
|---|---|
| Liens | Alignement ; liens G–G et P–P interdits ; faille ; arrêt au premier nœud ; échangeur ; croisement interdit sur case vide ; sens imposé ou libre ; pertes à 4 cases |
| Pose | Coût = longueur × jauge ; croisement refusé ; un seul conduit par lien ; budget strict ; ports ; sens imposé ; inversion |
| Circulation | Phare exact, sous-alimenté, en surcharge ; surrégime ; **priorité N, E, S, O** ; bifurcation ; jonction ; fuite ; déficit ; pertes ; **boucle sans création d'énergie** ; surchauffe ; contrôles de sécurité |
| Modifications Hyper | Ajout 1 ; suppression 1 ; jauge 1 ; inversion 1 ; jauge + inversion 2 ; annuler = 0 ; retirer puis reposer en double = 1 |
| Propriétés (400 réseaux aléatoires) | Rien ne se crée (`émis = livré + pertes + fuites`, sorties ≤ entrées, générateurs ≤ production) ; **valide ⇔ contraintes locales exactes + aucune boucle** (propriété sur laquelle repose le solveur) |
| Performance | **0,018 ms** par évaluation d'un réseau 7×7 (objectif : moins de 1 ms) ; résultat déterministe |

## Étape 2 — Solveur et générateur ✅

### Exactitude du solveur
| Contrôle | Résultat |
|---|---|
| Comparaison avec l'**énumération complète** (toutes les combinaisons, validées par `Evaluer`) sur 254 petites cartes aléatoires | **0 écart** sur le minimum, le nombre de solutions optimales et le nombre de réseaux valides |
| **Symétries** sur des cartes générées 5×5 à 7×7 : carte en miroir et transposée, explorées dans un autre ordre | **0 écart sur 1 180 comparaisons** |
| Solutions optimales des 1 970 cartes de la campagne, revalidées par `Evaluer` | **0 invalide**, coût toujours égal au minimum |

### Campagne finale : 500 graines par difficulté
Elle a été mesurée dans Studio, en mode édition, pas sur un serveur Roblox réel. Sur un serveur, la génération se fera en tâche de fond, dans une réserve.

| | Normal | Avancé | Expert | Hyper (phase 1) |
|---|---|---|---|---|
| Graines donnant une carte | 472 / 500 | 499 / 500 | 499 / 500 | 500 / 500 |
| Temps de génération : moyenne, 95 % des cas, maximum | 3,6 / 10,5 / 12,7 ms | 4,6 / 13,4 / 25,1 ms | 13,9 / 42,5 / 75,5 ms | 6,7 / 19,3 / 47,4 ms |
| Nœuds explorés par le solveur : médiane, 95 % des cas, maximum | 9 / 17 / 38 | 24 / 70 / 222 | 79 / 370 / 1 234 | 100 / 654 / 3 028 |
| Minimum de matériel : médiane (plage) | 9 (6 à 15) | 16 (8 à 32) | 21 (11 à 38) | 23 (11 à 39) |
| Marge du budget au-dessus du minimum (médiane) | +5 | +4 | +3 | +4 |
| Réseaux valides dans le budget : 10 % des cartes, médiane, 90 % | 2 / 2 / 3 | 3 / 3 / 5 | 4 / 5 / 9 | 4 / 5 / 11 |
| Solutions optimales : médiane (max) | 2 (3) | 1 (7) | 2 (6) | 1 (6) |
| Cartes avec au moins un piège (réseau valide non optimal) | 38 % | 84 % | **100 %** | **100 %** |
| Indice de complexité retenu | 8 à 11 | 13 à 19 | 21 à 29 | 24 à 31 |

**Contrôles de la campagne :**

| Contrôle | Résultat |
|---|---|
| Déterminisme : 393 cartes regénérées | **identiques** (signature, minimum, budget, solution) |
| Code de carte relu (`AN1-E-…` → difficulté et graine) | 0 erreur |
| Carte publique (ce que recevra le client) | Elle ne contient **ni minimum, ni solution, ni statistiques** : 0 fuite |
| Budget | Toujours supérieur ou égal au minimum + 1 |
| Réseau témoin (construction) | Toujours valide. Dans 175 cartes, il dépasse le budget serré : c'est attendu, car le minimum est plus bas que le témoin |
| Recréation d'une carte par son code (`Rejouer("AN1-E-00000001")`) | Carte identique à la planche ci-dessous |
| Mode Play | Démarrage sans erreur ; bornes Azure Network toujours `a_programmer` ; « 9 bornes de jeu actives » comme avant |

### Rôle réel des règles avancées
Sur 200 cartes par difficulté, part des solutions optimales qui utilisent chaque règle :

| | Normal | Avancé | Expert | Hyper |
|---|---|---|---|---|
| Passe par un relais | 97 % | 100 % | 95 % | 98 % |
| Croise sur un échangeur | — | 80 % | 79 % | 85 % |
| Passe par un nœud instable | — | — | 69 % | 69 % |
| **Utilise un conduit à perte** | — | — | **0 %** | **0 %** |

### Planches (données réelles exportées de Studio, réseau optimal du solveur)
![[Planche 1 - Normal.png]]
![[Planche 2 - Avancé.png]]
![[Planche 3 - Expert.png]]
![[Planche 4 - Hyper.png]]

Les fichiers sont dans `Tests/Azure Network/`, avec les données de la campagne (`Campagne étape 2 - données.json`).

## Équité des classements (précision du propriétaire)
1. **Matériel :** le score compare toujours au **minimum de la carte jouée**. L'écart au minimum a le même sens sur toutes les cartes.
2. **Complexité homogène :** un indice (liens possibles + unités à livrer) est calculé pour chaque carte. Seules les cartes entre le 10e et le 90e centile de leur difficulté sont gardées. Sur la campagne, l'indice suit l'effort du solveur (corrélation de 0,53 à 0,58).
3. **Temps :** chaque carte porte un `facteurTemps` (de 0,85 à 1,15, selon son indice). Il ajustera le temps de référence du bonus de temps (étape 4, à valider).
4. **Pas de choix de carte :** le serveur tire la graine. Le code affiché ne permet pas de choisir une carte. Une même carte n'est pas reproposée au même joueur (signature, comme Ruby Prism).

## Révélation de la solution (précision du propriétaire)
**Règle retenue pour les étapes 4 et 7 :**
- le serveur n'envoie un réseau optimal qu'**après la clôture définitive** de la session, c'est-à-dire :
  - score calculé ;
  - étoiles et record enregistrés ;
  - session fermée ;
- une session close n'accepte plus aucune intention ;
- la carte n'est **jamais rejouable** par un joueur, ni par son code, ni par « Rejouer » (qui donne une nouvelle carte). « Recommencer » n'existe que pendant la partie et ne montre rien.

## Fluidité sur téléphone (précision du propriétaire)
- Le solveur et le générateur tournent **uniquement sur le serveur**.
- Le client n'utilise que `Evaluer` : 0,018 ms par appel, et seulement après une modification.
- Côté serveur, le pire cas mesuré est de 75 ms par carte. Les cartes seront produites en tâche de fond, à l'avance (réserve), pour un temps d'attente nul à l'ouverture.

## Ce qui n'est PAS testé
- La génération sur un **vrai serveur Roblox** : les mesures viennent de Studio.
- Le **mode Hyper complet** (avaries, quotas, viabilité) : c'est l'étape 3. Les cartes Hyper ci-dessus sont la phase 1 seulement.
- L'**intérêt réel pour un joueur humain** (difficulté ressentie, durées) : ce sera mesuré aux étapes 10 et 11.

## Décisions à valider au jalon 1

> [!success] Validées le 10/12/2026 (D-47)
> J1-1 à J1-4 sont validées. Pour J1-1, le propriétaire veut qu'environ 25 % des cartes Expert et Hyper nécessitent **réellement** de gérer les pertes : c'est réalisé, voir [[Azure Network - Jalon 1 bis (étape 3)]].

| N° | Question | Proposition de Claude |
|---|---|---|
| J1-1 | **Les pertes ne servent jamais l'optimum (0 %).** Elles jouent seulement le rôle de piège | Faire produire au générateur environ 25 % de cartes Expert et Hyper où un conduit double à perte est **nécessaire** (ports de relais épuisés). La perte devient alors un vrai arbitrage |
| J1-2 | Normal : médiane de 2 réseaux valides, et 31 % des cartes n'ont qu'une solution optimale | Garder : le Normal sert d'apprentissage |
| J1-3 | Équité : bande de complexité du 10e au 90e centile, et `facteurTemps` de 0,85 à 1,15 sur le temps de référence | Valider |
| J1-4 | 5,6 % des graines Normal ne donnent pas de carte | Sans effet pour le joueur : le serveur prend la graine suivante, à l'avance |
| J1-5 | Suite : étape 3 (mode Hyper : avaries, quotas, viabilité) | À lancer sur ton accord |
