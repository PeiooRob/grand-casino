---
type: feuille-de-route
statut: en-cours
maj: 2026-12-14
source: fin des étapes 4 et 5 le 10/12/2026 (message du propriétaire : « arrête-toi après l'étape 5 pour me présenter ton rapport ») ; [[Azure Network - Étapes 4 et 5 (intégration au moteur)]]
tags: [grand-casino, feuille-de-route, azure-network, zone/salon-saphir, reprise]
---

# Azure Network — Point de reprise (étapes 7a et 7b faites, 14/12/2026)

> [!important] 14/12/2026 (fin) : étapes 7a et 7b faites, en attente de validation des maquettes (D-55)
> - **7a fait :**
>   - client commun `ClientAilePrestigeJeux` modifié (J2-2 A : `azure` ajouté au masquage du HUD ; J2-2 B : exception de test limitée à Azure Network, `RunService:IsStudio()` et `AzureNetworkTest == true`) ; archive `ClientAilePrestigeJeux_AvantEtape7` ;
>   - `AzureNetworkClient` (init) : cycle de vie, caméra scriptée adaptée à l'écran (`CalculerCadrage`), sélection et pointage, zoom limité, recentrage, désélection, commandes PC, manette et tactile (Input Action System) ; archive `AzureNetworkClient_AvantEtape7`.
> - **7b fait :** 8 maquettes HTML sur la vraie capture de la table 404, dans `Assets/UI/Azure Network/maquettes/` (`index.html`, source `build.py`, rendus `rendus/*.png`).
> - **Place : version 408**, sauvegardée **sans publication** (la 407 aussi par Claude ; 405 et 406 non faites par Claude). Attribut `AzureNetworkTest` absent, `STATUT = "a_programmer"`.
> - **Prochaine étape :** validation des maquettes par le propriétaire, puis 7c et 7d **seulement sur accord**. Points à présenter avant 7c :
>   - retouche du serveur, **dans le module AzureNetwork seulement**, pour que le chronomètre Hyper ne compte pas la transition d'entrée ;
>   - touche F (et une touche manette) pour le diagnostic, Tab étant réservée par Roblox ;
>   - remplacement du bouton QUITTER du client commun par celui de l'interface (comme `cacherQuitter` de Sapphire Tactics) ;
>   - « Réessayer » (J2-3) : toute troisième modification du client commun sera présentée avant application.
> - Détail : [[Azure Network - Étape 7 (interface et commandes)]].

> [!note] Historique : 14/12/2026 (suite), jalon 2 validé (D-54), étape 7 en préparation
> - Rendu de la version 404 **validé**, direction artistique conservée.
> - Étape 7 demandée. **Rien n'est programmé** avant la validation de la modification J2-2 du client commun et du plan technique, présentés au propriétaire le 14/12/2026.
> - Attentes du propriétaire :
>   - **interface** premium et discrète : matériel, phares alimentés, chronomètre, boutons Annuler, Recommencer, Activer et Quitter, diagnostic, phases et avaries en Hyper ;
>   - **interactions** : sélection, conduit fantôme avec son coût, simple ou double, connexions possibles, retrait, inversion, retour immédiat ;
>   - **animations** : énergie, phares, cristaux, réussite et surcharge, transitions Hyper, sans éblouissement ;
>   - **mobile et accessibilité** : E6-2 impératif, grille entière visible, caméra adaptée, tactile, PC et manette, pas seulement des couleurs ;
>   - **sécurité et tests** : serveur seule autorité, économie inchangée, bornes, restauration caméra, personnage et HUD, pas de retour des bugs de Sapphire Tactics, E6-3, parties de test en Studio avec profil isolé et sans récompense réelle, jeu désactivé en production.
> - La maquette `Workspace.MaquetteAzureNetwork_Etape6` sera rangée dans `ServerStorage` au début de l'étape 7.

> [!note] Historique : 14/12/2026, finition visuelle faite, nouvelles captures à valider
> - **Direction artistique et structure validées** (D-53). Passe de finition réalisée : or champagne, or pâle et bronze ; cristaux à trois couches ; murs Art déco, constellations et cristaux suspendus ; failles cerclées de platine ; caméra plus proche et plus plongeante. Détail : [[Azure Network - Étape 6 (table holographique)]], section « Finition ».
> - **Place : version 404**, sauvegardée le 14/12/2026 **sans publication** (la 403 n'a pas été faite par Claude). `Monde` archivé avant modification (`Monde_AvantFinitionEtape6`) ; ancienne maquette rangée dans `ServerStorage.AzureNetworkDev.MaquetteAzureNetwork_Etape6_v402`.
> - **Décidé :** E6-2 traité à l'étape 7 (taille adaptée à l'écran, sans chevauchement) ; E6-4 matériaux inutilisés conservés provisoirement ; E6-5 Pavillon Network inchangé, miniature holographique à étudier plus tard.
> - **Prochaine étape :** validation des nouvelles captures (AN-E6F-1 à 7), puis l'étape 7 **seulement sur accord**, en commençant par présenter la modification du client commun (J2-2).
>
> L'encadré suivant (13/12/2026) est conservé comme historique.

> [!note] Historique : mise à jour du 13/12/2026, étape 6 faite, en attente du jalon 2
> - **Étape 6 terminée** (D-52) : `AzureNetworkClient` (avec `Monde`, `Flux`, `Modeles`), outils `ModelesAzureNetwork` et `MaquetteAzureNetwork`, 4 textures et 2 matériaux originaux. Compte rendu : [[Azure Network - Étape 6 (table holographique)]].
> - **Place : version 402**, sauvegardée le 13/12/2026 **sans publication**. Attribut `AzureNetworkTest` absent, `STATUT = "a_programmer"`, 126 scripts existants inchangés.
> - **Maquette visible** dans `Workspace.MaquetteAzureNetwork_Etape6` (en altitude), à ranger dans `ServerStorage` après validation.
> - **Décisions J2 tranchées** (D-52) : J2-1 reporté (K-19 conservé), J2-2 présenter la modification du client commun avant l'étape 7, J2-3 message « Réessayer » validé, J2-4 seuils provisoires (revus à l'étape 10), J2-5 lancé.
> - **Prochaine étape :** validation visuelle (E6-1 à E6-5), puis l'étape 7 **seulement sur accord**.
>
> Le contenu ci-dessous décrit l'état après l'étape 5 ; il est conservé comme historique.

## Historique : point de reprise après l'étape 5 (10/12/2026)

Retour : [[Feuille de route]] · Plan : [[Azure Network - Plan de réalisation]] · Dernier compte rendu : [[Azure Network - Étapes 4 et 5 (intégration au moteur)]] · Précédents : [[Azure Network - Jalon 1 bis (étape 3)]], [[Azure Network - Jalon 1 (étapes 0 à 2)]] · Règles : [[Azure Network]]

> [!important] Consigne
> Arrêt après l'étape 5, pour le rapport. **L'étape 6 ne démarre que sur accord du propriétaire.**
> **Graphify ne sera mis à jour qu'après la finalisation complète d'Azure Network** (D-48).

## 1. État à la reprise

| Élément | État |
|---|---|
| Place Roblox | **Version 396**, sauvegardée le 10/12/2026, **sans publication** |
| Étapes 0 à 5 | ✅ Terminées |
| Décisions | J1-1 à J1-4 (D-47) ; JH-1 à JH-5 (D-49, JH-3 avec une vérification de secours) |
| Étapes 4 et 5 | ⏳ **Décisions J2-1 à J2-5 en attente** |
| Étape 6 (table holographique) | Non commencée |
| Jeu visible par les joueurs | **Non** : `STATUT = "a_programmer"`, donc aucune borne branchée et aucune génération |
| Attribut de test `Workspace.AzureNetworkTest` | **Absent** (vérifié avant la sauvegarde) |
| Moteur commun et autres jeux de l'Aile | Non modifiés (empreintes identiques) |

## 2. Modules en place (exportés dans `Scripts/` ; 126 sur 126 vérifiés)

| Module | Emplacement | Étape |
|---|---|---|
| `AzureNetworkConfig` | `ReplicatedStorage.AilePrestige` | 0, 5 |
| `AzureNetworkLogique` | idem | 1 |
| `AzureNetwork` (module de jeu) | `ServerScriptService.AilePrestigeJeux` | 4 |
| `Solveur`, `Generateur`, `Avaries`, `Partie` | `ServerScriptService.AilePrestigeJeux.AzureNetwork` | 2 à 5 |
| `TestsAzureNetwork`, `CampagneAzureNetwork`, `TestsHyper`, `CampagneHyper` | `ServerStorage.AzureNetworkDev` | Tests (à retirer avant publication, K-18) |

## 3. Pour tester dans Studio
1. En mode édition, mettre l'attribut `AzureNetworkTest = true` sur `Workspace`, **avant** de lancer Play.
2. Utiliser un profil de test et l'économie simulée :
   - `TestAilePrestige` : `profilTest`, `economieSimulee` = `"registre"` ;
   - `TestAzureNetwork` : `graine`, `vieillir`, `intentionsPlan`, `intentionsPiege`, etc.
3. **Retirer l'attribut avant toute sauvegarde.** Vérifier ensuite en Play : 9 bornes, attribut `AZURE_NETWORK_EN_PREPARATION`.

## 4. Décisions en attente

Le détail est dans [[Azure Network - Étapes 4 et 5 (intégration au moteur)]], section 5.

| N° | Sujet | Proposition |
|---|---|---|
| J2-1 | Panneau Rubis qui compte toutes les étoiles de l'Aile (K-19, défaut antérieur) | Le corriger sur accord |
| J2-2 | Ajouter le type `azure` au client commun à l'étape 7 | Une ligne, présentée d'abord |
| J2-3 | Échec de génération (jamais observé) : erreur à l'ouverture | Message « réessayez » à l'étape 7 |
| J2-4 | Seuils de partie non validée (0,15 s par action + 1 s ; 60 anomalies) | Valider, puis les régler à l'étape 10 |
| J2-5 | Lancer l'étape 6 | Sur accord |

## 5. Actions du propriétaire
- [ ] **Commit et push GitHub** :
  - notes ;
  - nouveau dossier `Scripts/ServerScriptService/AilePrestigeJeux/AzureNetwork/` ;
  - `AzureNetworkConfig.luau`, `TestsHyper.luau` ;
  - `INDEX.md`, `README.md`, `export-manifest.json`.
- Graphify : **rien à faire maintenant** (D-48).

## 6. Étape 6 : ordre de travail prévu (sur accord)
1. Relire [[CLAUDE]], cette note et le compte rendu des étapes 4 et 5. Vérifier que Studio est dans l'état de la version 396 (empreintes des 126 scripts).
2. Inscrire les décisions J2 dans [[Décisions validées]].
3. Construire la table holographique, selon le plan (budget : environ 700 pièces, environ 50 faisceaux, lumières étiquetées) et les [[Références visuelles - Azure Network]].
4. Faire la maquette en mode édition et ses captures (PC et téléphone), qui forment le **jalon 2**. La validation visuelle du propriétaire est nécessaire (K-17).

## 7. Rappels techniques
- **Cache de `require` dans Studio :** cloner l'instance, la remplacer, puis `require` le clone (voir [[Tests et passerelles Studio]]).
- **Calculs longs :** dans un `task.spawn` qui cède la main toutes les 0,2 s, avec le résultat lu dans un second appel.
- **Archiver avant de modifier**, y compris un module déjà archivé à une étape précédente. Le 10/12, les versions de l'étape 3 ont dû être archivées après coup.
- **Export :** retour d'environ 99 000 caractères enregistré dans un fichier, puis vérification par empreinte FNV-1a.
