---
type: feuille-de-route
statut: en-cours
maj: 2026-12-09
source: fin de séance du 09/12/2026 à 18 h 58 (message du propriétaire) ; [[Azure Network - Jalon 1 (étapes 0 à 2)]]
tags: [grand-casino, feuille-de-route, azure-network, zone/salon-saphir, reprise]
---

# Azure Network — Point de reprise (arrêt du 09/12/2026, 18 h 58)

Retour : [[Feuille de route]] · Plan : [[Azure Network - Plan de réalisation]] · Compte rendu détaillé : [[Azure Network - Jalon 1 (étapes 0 à 2)]] · Règles : [[Azure Network]]

> [!important] Consigne du propriétaire
> « On s'arrête ici pour aujourd'hui. […] Demain, nous reprendrons avec la validation de ces décisions, puis l'étape 3 concernant le mode Hyper. Ne commence aucune nouvelle modification aujourd'hui. »
> Aucune modification n'a été faite dans Studio après la sauvegarde 385.

## 1. État à la reprise

| Élément | État |
|---|---|
| Place Roblox | **Version 385**, sauvegardée le 09/12/2026, **sans publication** |
| Étapes 0, 1, 2 | ✅ Terminées |
| Jalon 1 | ⏳ **Décisions J1-1 à J1-4 en attente** du propriétaire |
| Étape 3 (mode Hyper) | Non commencée. Elle démarre **après** la validation des décisions |
| Jeu visible par les joueurs | Non : bornes `AzureNetwork_1` et `AzureNetwork_2` au statut `a_programmer` |
| Scripts existants modifiés | Aucun |

## 2. Résultats des étapes 0 à 2 (résumé)

**Étape 0 — Préparation**
- Studio identique à l'export de la version 378 : 116 empreintes sur 116.
- Archive `AncienneVersionScripts.AzureNetworkConfig_AvantAzureNetwork` (la configuration n'est pas encore modifiée).
- Modules serveur en cours de réalisation rangés dans `ServerStorage.AzureNetworkDev`, hors du moteur (K-18).
- Images de référence tierces exclues de GitHub par `.gitignore` : elles restent sur le PC.

**Étape 1 — Règles partagées** (`ReplicatedStorage.AilePrestige.AzureNetworkLogique`)
- 76 tests unitaires sur 76 réussis.
- Conservation vérifiée : aucun relais ne crée d'énergie, les boucles sont interdites, la priorité N-E-S-O ne change jamais la quantité.
- Modifications Hyper définies et programmées :
  - ajout, suppression, changement de jauge, inversion : 1 chacun ;
  - jauge + inversion sur le même conduit : 2 ;
  - annuler rend la modification.
- 0,018 ms par évaluation d'un réseau 7×7, ce qui convient au téléphone.

**Étape 2 — Solveur et générateur** (`ServerStorage.AzureNetworkDev`)
- Le solveur trouve le minimum exact :
  - 0 écart avec l'énumération complète sur 254 cartes ;
  - 0 écart en miroir et en transposition sur 1 180 comparaisons.
- Générateur « par croissance » :
  - 1 970 cartes, 0 solution invalide ;
  - déterminisme vérifié sur 393 cartes ;
  - aucune fuite dans la carte publique ;
  - au plus 75 ms par carte.
- Équité : indice de complexité (bande du 10e au 90e centile) et `facteurTemps` de 0,85 à 1,15.
- Planches et données : `Tests/Azure Network/`.

## 3. Décisions en attente (jalon 1)

| N° | Question | Proposition de Claude | Décision |
|---|---|---|---|
| J1-1 | Les pertes ne servent jamais l'optimum (0 % des solutions optimales) : elles sont seulement un piège | Générer environ 25 % de cartes Expert et Hyper où un conduit double à perte est **nécessaire** (ports de relais épuisés), pour en faire un vrai arbitrage | ⏳ |
| J1-2 | Normal : médiane de 2 réseaux valides ; 31 % des cartes ont une seule solution optimale | Garder : c'est le niveau d'apprentissage | ⏳ |
| J1-3 | Équité : bande de complexité et `facteurTemps` de 0,85 à 1,15 sur le temps de référence | Valider | ⏳ |
| J1-4 | 5,6 % des graines Normal ne donnent pas de carte | Sans effet pour le joueur : le serveur prend la graine suivante, à l'avance | ⏳ |

Si J1-1 est validé, son réglage se fera dans `Generateur`. Il faudra ensuite relancer la campagne (`CampagneAzureNetwork`) **avant** l'étape 3.

## 4. Actions du propriétaire

- [ ] **Mise à jour incrémentale de Graphify**, depuis Claude Code sur le PC. Elle est nécessaire parce que 5 nouveaux modules ont été ajoutés :
  - `Scripts/ReplicatedStorage/AilePrestige/AzureNetworkLogique.luau` ;
  - `Scripts/ServerStorage/AzureNetworkDev/` : `Solveur`, `Generateur`, `TestsAzureNetwork`, `CampagneAzureNetwork`.

  Vérifier la commande exacte dans l'aide de Graphify (mise à jour incrémentale, pas de reconstruction). Ne versionner que les 3 résultats finaux (voir [[CLAUDE]], section 8.6). Claude ne peut pas lancer Graphify depuis sa session.
- [ ] **Commit et push GitHub** des notes, des 5 scripts exportés et de `Tests/Azure Network/`.
  - Si les 3 images de `Assets/References/Azure Network/` avaient déjà été envoyées, il faut les retirer une fois du suivi Git : le `.gitignore` seul ne les retire pas.

## 5. Reprise : ordre de travail prévu

1. Relire [[CLAUDE]], cette note, [[Azure Network - Jalon 1 (étapes 0 à 2)]] et [[Problèmes connus]] (K-18).
2. Vérifier dans Studio que la place est toujours dans l'état de la version 385 : empreintes des 121 scripts exportés.
3. Faire valider **J1-1 à J1-4**. Les inscrire dans [[Décisions validées]].
4. Si J1-1 est validé : régler le générateur et relancer la campagne. Archiver avant de modifier `Generateur`.
5. **Étape 3 — Mode Hyper :**
   - les 4 avaries, annoncées dès le début ;
   - un plan garanti atteignant le minimum à chaque phase ;
   - un piège d'anticipation obligatoire ;
   - le contrôle de viabilité à l'activation (objectif : moins de 300 ms dans 95 % des cas) ;
   - les quotas comptés comme une différence.

   Arrêt au **jalon 1 bis** pour présenter les cartes Hyper, les taux de viabilité et les performances.

## 6. Rappels techniques utiles
- **Cache de `require` dans Studio (outil MCP) :** pour tester une nouvelle version d'un module en cours de création, cloner l'instance, la remplacer, puis `require` le clone (voir [[Tests et passerelles Studio]]).
- **Calculs longs :** les lancer dans un `task.spawn` qui cède la main toutes les 0,2 s, puis lire le résultat dans un second appel. Sinon, la liaison avec Studio est coupée.
- **Export :** les sources passent par un retour d'environ 99 000 caractères enregistré dans un fichier, puis sont vérifiées par empreinte FNV-1a.
