---
type: feuille-de-route
statut: verifie
maj: 2026-12-10
source: tests et campagnes exécutés par Claude dans Roblox Studio (mode édition et Play) le 10/12/2026, place version 391
tags: [grand-casino, feuille-de-route, azure-network, zone/salon-saphir, systeme/tests, statut/verifie]
---

# Azure Network — Jalon 1 bis : étape 3 (mode Hyper évolutif)

Retour : [[Azure Network - Plan de réalisation]] · Précédent : [[Azure Network - Jalon 1 (étapes 0 à 2)]] · Règles : [[Azure Network]] · Reprise : [[Azure Network - Point de reprise]]

> [!info] Résumé
> - **Décisions J1-1 à J1-4 validées** par le propriétaire le 10/12/2026 (D-47).
> - **Étape 3 terminée**, avec les cartes à pertes nécessaires (J1-1). Arrêt demandé avant l'étape 4.
> - Place **sauvegardée en version 391**, sans publication.
> - Aucun script du jeu en service n'a été modifié. Le jeu reste invisible : bornes `a_programmer`.

## 1. Ce qui a été fait

| Élément | Emplacement | Rôle |
|---|---|---|
| `Solveur` (modifié, archivé avant : `Solveur_AvantEtape3`) | `ServerStorage.AzureNetworkDev` | Recherche **à distance limitée** d'un réseau de référence. Le décompte est le même que celui des modifications Hyper. Collecte des solutions ; statistiques d'usage des pertes |
| `Generateur` (modifié, archivé avant : `Generateur_AvantEtape3`) | idem | **Version 2** : cartes à **pertes nécessaires** (J1-1) ; point d'accroche pour le mode Hyper |
| `Avaries` (nouveau) | idem | 4 avaries ; transposition des réseaux ; plan optimal garanti ; pièges ; **contrôle de viabilité** ; bulletin public |
| `Partie` (nouveau) | idem | **Partie côté serveur, seule juge** : intentions validées, quota, chrono, transitions, score, étoiles, solution seulement après clôture |
| `TestsHyper`, `CampagneHyper` (nouveaux) | idem | Tests et campagne reproductibles de l'étape 3 |

Aucun de ces modules n'est chargé par le jeu : ils sont tous dans `ServerStorage`. Le branchement sur le moteur commun de l'Aile se fera à l'**étape 4**.

## 2. J1-1 : cartes à pertes nécessaires

- **Fonctionnement :**
  - pour une partie des graines, le réseau témoin reçoit d'abord une **longue branche double** (4 à 6 cases) qui ne livre que 1 ;
  - la carte n'est gardée que si **toutes** ses solutions optimales utilisent au moins un conduit à perte.
- **Tirage compensé :** les cartes à pertes échouent plus souvent. Pour obtenir environ 25 % des **cartes produites**, la part de graines tirées est de 29 % en Expert et de 35 % en Hyper.

| | Cartes produites | Dont à pertes | Solutions optimales sans perte sur ces cartes (contrôle indépendant) |
|---|---|---|---|
| Expert (500 graines) | 488 | **123 (25,2 %)** | **0** |
| Hyper (300 graines) | 250 | **68 (27,2 %)** | — (filtre du générateur) |

## 3. Mode Hyper : règles programmées

| Principe validé | Réalisation |
|---|---|
| **Trois phases, une même carte** | Phase 1 libre. Phases 2 et 3 : la carte reçoit une avarie et le réseau est **transposé** : un conduit dont le lien n'existe plus est coupé, **sans coût** |
| **Avaries annoncées dès le début** | `Avaries.Bulletin` : type, case (par exemple E2), valeur avant et après, budget de la phase. Rien d'autre n'est révélé |
| **Avaries qui comptent** | Chaque avarie rend **invalide tout réseau optimal** de la phase précédente : il faut toujours réagir. Sur les 250 plans, chaque transition demande de 1 à 3 modifications |
| **Trois modifications par transition** | Le décompte est une **différence** avec le début de phase (ajout, suppression, jauge ou inversion = 1 ; jauge + inversion = 2 ; annuler rend la modification). Une 4e modification est refusée (code `quota`) |
| **Chrono provisoire de 12 min** | 720 s dans `Avaries.PARAMS` ; au-delà, la partie s'arrête (raison `temps`, ni score ni étoile, sans pénalité). Réglable |
| **Victoire toujours possible** | À la génération, un **plan complet** (phases 1 à 3) respecte les quotas et atteint le **minimum de chaque phase**. À chaque activation (phases 1 et 2), `Avaries.Viable` vérifie qu'une suite gagnante existe ; sinon, refus `non_viable` avec la phase qui échouerait, sans rien révéler |
| **Aucune situation impossible ou injuste** | Le réseau de début de phase est toujours viable, et on peut toujours y revenir (« Recommencer »). Seul le chrono peut faire échouer la partie |
| **Budget de chaque phase** | Recalculé à partir du minimum de la phase (+15 %, au moins +1), et **annoncé dans le bulletin** |
| **Piège d'anticipation** | Toujours présent : un réseau de phase 1 valide mais condamné, ou optimal mais sans suite optimale |
| **Validation côté serveur** | `Partie` recalcule tout. Le client n'envoie que des intentions. Les étoiles et le score sont calculés par le serveur. Le réseau optimal n'est donné qu'**après la clôture définitive** |

## 4. Tests de l'étape 3 (`TestsHyper`) : **54 réussis sur 54**

| Groupe | Ce qui est vérifié |
|---|---|
| Avaries | Faille : le conduit traversé est coupé, les autres sont gardés, la carte d'origine reste intacte. Nouveau phare : la ligne est coupée et un nouveau lien apparaît. Demande accrue : le phare devient sous-alimenté. Générateur affaibli : surrégime. Avarie sur une case occupée : refusée. Un conduit coupé ne coûte rien |
| Faisabilité | Quota 1 : réseau non viable, phase 3 annoncée. Quota 3 : viable. L'activation d'un réseau condamné est refusée (`non_viable`, phase 3) et la partie reste en phase 1 |
| Transitions | Réseau vide : `invalide`. Phase 1 → 2 : avarie appliquée, compteur à 0. **3 modifications acceptées, la 4e refusée.** Annuler rend une modification ; recommencer remet à 0. Phase 2 → 3 : quota remis à zéro. Victoire. Étoiles, score = base + matériel + temps. Plus aucune action après la victoire. Solution refusée avant la clôture et donnée après. État public sans minimum, ni plan, ni solution |
| Chrono et sécurité | 720 s ; action acceptée à 719 s ; fin à 721 s. 11 intentions invalides refusées (action inconnue, identifiant 0, 1,5, « 1 » ou 999, jauge 3, sens −1, absent, rien à annuler…). Temps dépassé ou abandon : aucune étoile |
| Expert | Réseau optimal : étoiles 1 à 4 et 1 500 points de matériel. Réseau non optimal : étoiles 1 à 3 et 250 points de moins par segment d'écart |

## 5. Campagne Hyper : 300 graines (`CampagneHyper`)

| Contrôle | Résultat |
|---|---|
| Cartes produites | 250 sur 300. Les 50 graines sans carte sont sans effet pour le joueur : le serveur prend la suivante, à l'avance |
| Plan valide, optimal, dans le quota, pour chaque phase | **250 sur 250** (0 invalide, 0 non optimal, 0 hors quota) |
| **Plan rejoué par de vraies intentions** dans une partie serveur | **250 victoires sur 250**, écart 0, **5 étoiles** |
| Réseaux de phase 1 condamnés, activés par un joueur simulé | **400 sur 400 refusés**, avec la bonne phase annoncée |
| Viabilité comparée à un **contrôle indépendant** (énumération complète puis filtre par `Difference`, sans la recherche à distance) | **0 écart sur 1 833** |
| Résultats « incertains » (limite de calcul atteinte) | **0** sur 2 386 contrôles |
| Déterminisme (23 cartes regénérées) | Identiques |
| Avaries tirées | Demande accrue 198, nouveau phare 136, générateur affaibli 99, faille 67 |
| Modifications demandées par le plan | Transition 1→2 : 1 (72 cartes), 2 (79), 3 (99). Transition 2→3 : 1 (61), 2 (95), 3 (94) |
| Pièges | 241 cartes sur 250 ont un réseau de phase 1 valide mais condamné. En tout, **36 %** des réseaux valides de phase 1 examinés sont condamnés. 97 cartes ont un réseau optimal sans suite optimale |
| Minimum de matériel (médiane) | Phase 1 : 24 ; phase 2 : 27 ; phase 3 : 31 |

### Performances (Studio, mode édition)

| Mesure | Moyenne | 95 % des cas | Maximum |
|---|---|---|---|
| Génération d'une carte Hyper complète (3 phases, plan, pièges) | 98 ms | 246 ms | 472 ms |
| **Contrôle de viabilité** à l'activation de la phase 1 (2 037 mesures) | 0,42 ms | 0,78 ms | **2,7 ms** |
| Contrôle de viabilité à l'activation de la phase 2 (349 mesures) | 0,15 ms | 0,27 ms | 0,55 ms |
| Génération Expert (500 graines) | 18 ms | 56 ms | 84 ms |

L'objectif était un contrôle de viabilité sous 300 ms dans 95 % des cas : il est très largement tenu. Les cartes seront générées en tâche de fond (réserve, étape 4). **Rien ne tourne sur le téléphone**, sauf le calcul du réseau (0,018 ms).

### Équité
- **Matériel :** toujours comparé au minimum de **chaque phase** de la carte jouée. L'écart 0 est garanti possible (plan optimal) : l'étoile 4 est accessible sur toutes les cartes.
- **Complexité :** la carte de phase 1 reste dans la bande 24 à 31 (médiane 27,5). Le temps de référence du bonus est ajusté par le `facteurTemps` de la carte.
- **Avaries :** toutes « efficaces » (aucune carte où l'avarie ne change rien), et toutes annoncées.

## 6. Non-régression (refaite après les modifications)

| Contrôle | Résultat |
|---|---|
| 76 tests des règles partagées | 76 sur 76 |
| Solveur et énumération complète (254 petites cartes) | 0 écart |
| Symétries, Expert et Hyper (400 comparaisons) | 0 écart |
| Campagnes Normal et Avancé (500 graines) | **Mêmes cartes qu'à l'étape 2** (472 et 499), 0 anomalie |
| Campagne Expert (500 graines) | 488 cartes, 0 anomalie, déterminisme vérifié sur 100 |
| Mode Play | Démarrage sans erreur ; bornes Azure Network `a_programmer` ; 9 bornes actives dans l'Aile, comme avant |

## 7. Planches (données réelles exportées de Studio)
![[Planche 5 - Hyper (3 phases).png]]
![[Planche 6 - Hyper à pertes (3 phases).png]]

Les planches 1 à 4 du jalon 1 viennent du générateur **version 1** (codes `AN1-…`). Les cartes Expert et Hyper ont changé en version 2 ; les codes `AN1` ne sont plus reproductibles.

## 8. Ce qui n'est PAS testé
- Le fonctionnement sur un **vrai serveur Roblox** : les mesures viennent de Studio.
- Le branchement sur le moteur commun (paiement unique des étoiles, records, classement) : c'est l'étape 4. Ici, `Partie` calcule les étoiles et le score, mais **rien n'est versé**.
- Toute **partie jouée par un humain** : il n'existe encore ni client ni interface.

## 9. Décisions à valider au jalon 1 bis

| N° | Question | Proposition de Claude |
|---|---|---|
| JH-1 | **Budget recalculé à chaque phase** (minimum de la phase + 15 %, au moins +1), annoncé dans le bulletin | Valider |
| JH-2 | **36 % des réseaux valides de phase 1 sont condamnés.** L'activation est alors refusée et le message indique la phase qui échouerait | Garder le quota de 3. L'interface expliquera clairement le refus (étape 7) |
| JH-3 | Résultat « incertain » du contrôle de viabilité (jamais observé : 0 sur 2 386) | Si cela arrive : **accepter** l'activation et le consigner dans le journal de la partie, plutôt que bloquer un joueur |
| JH-4 | Chaque avarie casse tous les réseaux optimaux précédents : il faut toujours de 1 à 3 modifications | Valider |
| JH-5 | Bonus de temps Hyper = 1 000 × (1 − temps ÷ (720 s × `facteurTemps`)) | Provisoire, à régler à l'étape 11 |
| JH-6 | Suite : **étape 4**, avec ces 3 chantiers : <br>• brancher le module serveur sur le moteur commun ; <br>• créer la réserve de cartes ; <br>• créer la passerelle de test `TestAzureNetwork` | À lancer sur ton accord |
