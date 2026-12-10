---
type: feuille-de-route
statut: en-cours
maj: 2026-12-10
source: fin de l'étape 3 le 10/12/2026 (message du propriétaire : « Arrête-toi après l'étape 3 et présente-moi ton rapport ») ; [[Azure Network - Jalon 1 bis (étape 3)]]
tags: [grand-casino, feuille-de-route, azure-network, zone/salon-saphir, reprise]
---

# Azure Network — Point de reprise (après l'étape 3, 10/12/2026)

Retour : [[Feuille de route]] · Plan : [[Azure Network - Plan de réalisation]] · Dernier compte rendu : [[Azure Network - Jalon 1 bis (étape 3)]] · Précédent : [[Azure Network - Jalon 1 (étapes 0 à 2)]] · Règles : [[Azure Network]]

> [!important] Consigne
> Arrêt après l'étape 3, pour le rapport. **L'étape 4 ne démarre que sur accord du propriétaire.**

## 1. État à la reprise

| Élément | État |
|---|---|
| Place Roblox | **Version 391**, sauvegardée le 10/12/2026, **sans publication** |
| Étapes 0 à 3 | ✅ Terminées |
| Décisions J1-1 à J1-4 | ✅ Validées (D-47) |
| Jalon 1 bis | ⏳ **Décisions JH-1 à JH-6 en attente** |
| Étape 4 (module serveur branché sur le moteur) | Non commencée |
| Jeu visible par les joueurs | Non : bornes `AzureNetwork_1` et `AzureNetwork_2` au statut `a_programmer` |
| Scripts du jeu en service modifiés | Aucun (tout est dans `ServerStorage.AzureNetworkDev`, sauf `AzureNetworkLogique`, que rien ne charge encore) |

## 2. Modules en place (exportés dans `Scripts/`, 125 fichiers vérifiés)

| Module | Emplacement | Étape |
|---|---|---|
| `AzureNetworkLogique` | `ReplicatedStorage.AilePrestige` | 1 |
| `Solveur` (modifié à l'étape 3) | `ServerStorage.AzureNetworkDev` | 2, 3 |
| `Generateur` (version 2, cartes à pertes) | idem | 2, 3 |
| `Avaries` (mode Hyper, viabilité) | idem | 3 |
| `Partie` (jugement serveur, quota, chrono, étoiles) | idem | 3 |
| `TestsAzureNetwork`, `CampagneAzureNetwork`, `TestsHyper`, `CampagneHyper` | idem | Tests (à retirer avant publication, K-18) |

## 3. Résultats de l'étape 3 (résumé)
- **Tests :** 54 sur 54 (`TestsHyper`) et 76 sur 76 (règles). Force brute et symétries : 0 écart.
- **Campagne Hyper, 250 cartes :**
  - plan rejoué : 250 victoires, avec les 5 étoiles ;
  - 400 réseaux condamnés sur 400 refusés ;
  - viabilité : 0 écart sur 1 833 avec le contrôle indépendant ;
  - viabilité en 2,7 ms au pire, génération en 472 ms au pire.
- **Cartes à pertes :** Expert 25,2 %, Hyper 27,2 %. Toutes leurs solutions optimales utilisent une perte.

## 4. Décisions en attente (jalon 1 bis)

| N° | Question | Proposition de Claude | Décision |
|---|---|---|---|
| JH-1 | Budget recalculé à chaque phase (+15 %), annoncé dans le bulletin | Valider | ⏳ |
| JH-2 | 36 % des réseaux valides de phase 1 sont condamnés (activation refusée, phase indiquée) | Garder le quota de 3, avec une explication claire dans l'interface | ⏳ |
| JH-3 | Résultat « incertain » du contrôle de viabilité (jamais observé) | Accepter l'activation et la consigner dans le journal de la partie | ⏳ |
| JH-4 | Chaque avarie casse tous les réseaux optimaux (1 à 3 modifications à chaque fois) | Valider | ⏳ |
| JH-5 | Bonus de temps Hyper = 1 000 × (1 − t ÷ (720 s × facteur)) | Provisoire, réglé à l'étape 11 | ⏳ |
| JH-6 | Lancer l'étape 4 | Sur accord | ⏳ |

## 5. Actions du propriétaire
- [ ] **Mise à jour incrémentale de Graphify**, depuis Claude Code sur le PC. Elle n'est pas encore faite : la dernière analyse date du 09/12 à 16 h.
  - **9 modules** d'Azure Network sont concernés : ceux du 09/12 (`AzureNetworkLogique`, `Solveur`, `Generateur`, `TestsAzureNetwork`, `CampagneAzureNetwork`) et ceux du 10/12 (`Avaries`, `Partie`, `TestsHyper`, `CampagneHyper`). `Solveur` et `Generateur` ont aussi été modifiés.
  - Ne versionner que les 3 résultats finaux (voir [[CLAUDE]], section 8.6).
- [ ] **Commit et push GitHub** : notes, 6 scripts exportés, `Tests/Azure Network/` (planches 5 et 6, données de l'étape 3).

## 6. Étape 4 : ordre de travail prévu (sur accord)
1. Relire [[CLAUDE]], cette note et [[Azure Network - Jalon 1 bis (étape 3)]]. Vérifier que Studio est dans l'état de la version 391 (empreintes des 125 scripts exportés).
2. Inscrire les décisions JH dans [[Décisions validées]].
3. Créer le module de jeu `ServerScriptService.AilePrestigeJeux.AzureNetwork` (API du moteur : `Demarrer`, `Entree`, `Maj`, `Resultat`, `Etoiles`, `Record`, `ValeurClassement`, `ApresPartie`), et y déplacer `Solveur`, `Generateur`, `Avaries`, `Partie`.
4. Ajouter :
   - la **réserve de cartes** en tâche de fond ;
   - l'**anti-répétition** par joueur ;
   - la **limite de débit** des intentions ;
   - la **passerelle** `TestAzureNetwork`, réservée à Studio.
5. Garder le jeu invisible : `Salons.Saphir` et `AzureNetworkConfig` restent au statut `a_programmer` jusqu'à l'étape 12.
6. **Vérifier en mode Play** que le moteur ne signale aucun avertissement, puis faire un test sur un profil isolé.

## 7. Rappels techniques
- **Cache de `require` dans Studio :** cloner l'instance, la remplacer, puis `require` le clone (voir [[Tests et passerelles Studio]]).
- **Calculs longs :** dans un `task.spawn` qui cède la main toutes les 0,2 s, avec le résultat lu dans un second appel.
  - Le 10/12, un appel a été signalé « refusé » alors qu'il s'était bien exécuté. Toujours vérifier l'état avant de relancer.
- **Export :** retour d'environ 99 000 caractères enregistré dans un fichier, puis vérification par empreinte FNV-1a.
