---
type: feuille-de-route
statut: en-attente-validation
maj: 2026-12-14
source: réalisation de l'étape 6 par Claude Code le 13/12/2026 (Studio par MCP, mode édition) ; décision D-52 ; captures dans Tests/Azure Network/Etape 6 - table holographique
tags: [grand-casino, feuille-de-route, azure-network, zone/salon-saphir, jalon-2]
---

# Azure Network — Étape 6 : table holographique (13/12/2026) ⛳ Jalon 2

Retour : [[Azure Network - Point de reprise]] · Plan : [[Azure Network - Plan de réalisation]] · Règles : [[Azure Network]] · Références : [[Références visuelles - Azure Network]] · Décision : D-52 dans [[Décisions validées]]

> [!important] Arrêt pour validation
> L'étape 6 est construite. **L'étape 7 ne commence pas** avant la validation visuelle du propriétaire (jalon 2).
> La maquette est **temporairement visible** dans `Workspace.MaquetteAzureNetwork_Etape6`. Après validation, elle sera rangée dans `ServerStorage` (rien n'est supprimé).

## 1. Ce qui a été fait ✅

| Élément | Emplacement | Rôle |
|---|---|---|
| `AzureNetworkClient` (module minimal) | `ReplicatedStorage.AilePrestige` | Futur chef d'orchestre du client (étape 7). Chargé par **aucun** script : le client commun ne connaît pas encore le type `azure` (J2-2) |
| `AzureNetworkClient.Monde` | idem | Construit **localement** l'Observatoire et la table holographique ; cadrage de la vue du joueur ; statistiques |
| `AzureNetworkClient.Flux` | idem | Conduits **statiques** : un brin (simple) ou deux brins (double), chevrons défilants, aura, rail, chiffre |
| `AzureNetworkClient.Modeles` (dossier) | idem | 6 gabarits CSG réutilisés : `Octogone`, `CadreOcto`, `CadreFin`, `Anneau`, `AnneauFin`, `Gemme` (cristal taillé à 17 facettes) |
| `ModelesAzureNetwork` (outil) | `ServerStorage.AzureNetworkDev` | Reconstruit les gabarits. Une série précédente est **rangée** dans `AncienneVersionScripts` (`Modeles_Avant…`) |
| `MaquetteAzureNetwork` (outil) | idem | Construit la maquette de validation : carte 7 × 7 de démonstration, 9 conduits acceptés par `AzureNetworkLogique` |
| 4 textures originales | Roblox (voir `Assets/VFX/Azure Network/assets.json`) | Chevrons, halo, trame holographique, lueur. Dessinées avec numpy, **sans** image de référence |
| 2 matériaux générés | `MaterialService` | `AzureMarbreNuit` (utilisé) ; `AzureOrGuilloche` (**non utilisé** : rendu proche du bois) |

**Non modifiés** (vérifié par empreinte FNV-1a des 126 scripts, 13/12/2026) : moteur commun, autres jeux, économie, `AzureNetworkConfig` (`STATUT = "a_programmer"`). Le **Pavillon Network** du Salon Saphir n'a pas été touché.

## 2. Direction artistique appliquée

- **Matières :** plateau et socles en marbre bleu nuit, champ de jeu en marbre noir profond (les faisceaux ressortent, comme dans AN-ref-02), filets et griffes d'or.
- **Cristaux de saphir facettés :** gemme CSG à couronne et pavillon, en verre saphir, avec un **cœur lumineux** plus petit (profondeur).
- **Verre holographique :** voile translucide et trame de balayage sur le champ.
- **Faisceaux azur :** chevrons qui pointent et défilent vers la destination, aura douce, rail bleu nuit. Une seule couleur de flux ; rouge et ambre restent réservés aux alertes (étape 7).
- **Éclairage maîtrisé :** une seule vraie lumière (le lustre, étiquette `LumiereCasino`), néon dosé, halos doux (B-05 évité).
- **Silhouettes reconnaissables :**

| Élément | Silhouette |
|---|---|
| Générateur | Pilier-turbine : cage de 4 ailettes d'or, noyau azur, couronne et saphir |
| Phare | Lanterne à 4 pétales d'or : **fermés et cœur éteint** sans énergie, **ouverts et cœur lumineux** une fois alimenté ; pastilles de demande sur le socle |
| Relais | Saphir flottant tenu par 3 griffes d'or ; marques de ports sur le socle |
| Nœud instable | Cristal dans un **gyroscope** de 3 anneaux d'or |
| Échangeur | Canal bas nord-sud et **pont de verre** est-ouest (les conduits horizontaux passent plus haut) |
| Faille | Socle brisé et éclats d'obsidienne, sans lumière |
| Point vide | Pastille d'or à cœur azur |

- **Lieu :** Observatoire octogonal fermé (murs de marbre, pilastres à filet azur, médaillons d'or et saphir), 8 obélisques couronnés de saphirs, lustre-pendeloque de saphir au-dessus de la table, coordonnées A à G et 1 à 7 sur les bords.

## 3. Captures (mode édition, 13/12/2026)

Les captures en mode édition **fonctionnent** quand la fenêtre de Studio n'est pas réduite (voir K-20).

| Vue | Fichier |
|---|---|
| Vue réelle du joueur (caméra de jeu, FOV 52) | ![[AN-E6-1_vue_joueur.jpg]] |
| Vue générale | ![[AN-E6-2_vue_generale.jpg]] |
| Ensemble en diagonale | ![[AN-E6-3_ensemble_diagonale.jpg]] |
| Générateur (gros plan) | ![[AN-E6-4_generateur.jpg]] |
| Phares allumé et éteint | ![[AN-E6-5_phares.jpg]] |
| Relais et faille | ![[AN-E6-6_relais_faille.jpg]] |
| Nœud instable | ![[AN-E6-7_instable.jpg]] |
| Échangeur (pont et conduit qui le franchit) | ![[AN-E6-8_echangeur.jpg]] |
| Pied de la table | ![[AN-E6-9_pied_table.jpg]] |
| **Simulation** téléphone paysage (844 × 390 points) | ![[AN-E6-10_simulation_mobile.png]] |

⚠️ La simulation mobile est **calculée**, pas un essai sur téléphone : capture de la vue du joueur avec les étiquettes agrandies de 764/390, puis réduite au format téléphone. À champ vertical égal, un téléphone voit davantage sur les côtés (bandes sombres).

## 4. Performances (maquette 7 × 7, comptées dans Studio)

| Mesure | Maquette | Budget du plan |
|---|---|---|
| Pièces | **533** (Observatoire, table et plateau ; 6 maillages CSG réutilisés) | ≈ 700 ✅ |
| Faisceaux | **24** (15 brins et 9 auras pour 9 conduits) | ≈ 50 ✅ |
| Vraies lumières | **1** (étiquette `LumiereCasino`) | ≤ 2 ✅ |
| Particules | **0** (réservées aux événements, étape 7) | ✅ |
| Billboards | 56 (halos, chiffres, coordonnées) | — |
| Textures | 4 (≈ 22 Ko au total) | — |

⚠️ **Non mesuré :** images par seconde et mémoire sur un vrai téléphone ; comportement en Play (le monde n'est pas encore branché, étape 7).

## 5. Observer la maquette dans Studio

1. Dans l'**Explorateur** : `Workspace` → `MaquetteAzureNetwork_Etape6` → `TableHolographique`. Sélectionner le modèle et appuyer sur **F** : la caméra se place dessus. Elle se trouve en altitude, au-dessus du casino (environ X −213, Y 760, Z −420).
2. **Vue du joueur :** coller dans la barre de commande (Affichage → Barre de commande) :
   `local v = workspace.MaquetteAzureNetwork_Etape6.TableHolographique.VueJoueur; workspace.CurrentCamera.CFrame = v.CFrame; workspace.CurrentCamera.FieldOfView = v:GetAttribute("FieldOfView")`
3. Les chevrons défilent aussi en mode édition. Pour revenir au FOV habituel : `workspace.CurrentCamera.FieldOfView = 70`.
4. **Mobile :** onglet Test → Émulation d'appareil (par exemple un téléphone en paysage), puis l'étape 2.

## 6. À valider ou à décider (jalon 2)

| N° | Sujet | Proposition |
|---|---|---|
| E6-1 | **Rendu général** de la table et de l'Observatoire | Validation visuelle du propriétaire |
| E6-2 | **Pastilles chiffrées sur téléphone** : lisibles mais grandes, elles se chevauchent parfois (« max 3 » sur « 5 ») | Étape 7 : taille adaptée à l'écran, et chiffres des conduits affichés seulement quand c'est utile (sélection, diagnostic) |
| E6-3 | **Sens de défilement des chevrons** : la pointe va bien vers la destination ; le défilement a été mesuré par deux captures (environ un quart de motif vers la destination) | À confirmer à l'œil dans Studio |
| E6-4 | Variantes générées non utilisées (`AzureOrGuilloche` et ses copies, copies de `AzureMarbreNuit`) | Les laisser en place (aucune suppression) ou autoriser leur retrait |
| E6-5 | « **Pièce maîtresse du Salon Saphir** » : en jeu, la table est le monde local de la partie ; le décor du Pavillon Network reste l'entrée, inchangé | Une réplique physique dans le salon modifierait son apparence validée (règle 9) : seulement sur décision |

> [!success] Réponses du propriétaire (14/12/2026, D-53)
> - **E6-1** : direction artistique générale et structure **validées**, avec une passe de finition demandée (section 8).
> - **E6-2** : validé, traité **à l'étape 7** (chevauchements corrigés, informations adaptées à la taille de l'écran).
> - **E6-3** : pas de retour à ce jour ; reste à confirmer à l'œil.
> - **E6-4** : matériaux inutilisés **conservés provisoirement**.
> - **E6-5** : Pavillon Network **inchangé pour le moment** ; une miniature holographique sera étudiée plus tard (💡 idée, non validée).

## 8. Finition visuelle (14/12/2026, D-53) ✅

Module modifié : `AzureNetworkClient.Monde`, 481 → 535 lignes, FNV `5d6c30ff` → `5b9f9c4f`. La version précédente est archivée dans `ServerStorage.AncienneVersionScripts.Monde_AvantFinitionEtape6`. La table n'a pas été redessinée : les gabarits, la disposition et la logique sont inchangés. Seuls les matériaux, les cristaux, les failles, l'habillage des murs et le cadrage ont été modifiés. L'éclairage global du casino n'a pas été touché.

| Demande | Réalisé |
|---|---|
| Or trop jaune et plastique | Palette en trois nuances : **or champagne** (200, 166, 108) satiné, reflet 0,12 ; **or pâle poli** (222, 196, 144), reflet 0,16, pour les filets ; **bronze patiné** (116, 86, 50) pour les bases, les fûts et les pieds de pilastres |
| Cristaux | Trois couches : enveloppe translucide à reflets ; jumeau sombre tourné de 22,5°, qui double les facettes visibles et donne de la profondeur ; cœur néon. Elles s'appliquent aussi aux cristaux de la table, des obélisques, des murs et du lustre |
| Murs répétitifs | Panneau **Art déco** gravé en or (arche à gradins, éventail de 13 rayons autour du médaillon, soubassement en chevrons) ; **constellations** inventées, décalées d'un mur à l'autre, et voûte étoilée ; deux **colonnes cannelées** en relief par mur ; **8 cristaux suspendus** hors du champ de la caméra |
| Failles peu visibles | Abîme noir cerné d'un liseré de **platine froid** et de **fissures lilas pâle** ; éclats d'obsidienne réfléchissants. Aucune vraie lumière ; ni azur (réseau), ni rouge ou ambre (alertes) |
| Caméra | Plus proche et plus plongeante : environ 58° au lieu de 48°, FOV 50 au lieu de 52 |

**Ressources ajoutées :** 2 textures originales dessinées avec numpy (`python3 textures_azure_network.py finition`), téléversées sans dépense :
- `AzurConstellations` : `rbxassetid://86433885286173` ;
- `AzurArtDeco` : `rbxassetid://103253582042821`.

Aucune image de référence n'a été utilisée.

**Performances (maquette, comptées dans Studio) :**

| Mesure | Avant | Après | Budget |
|---|---|---|---|
| Pièces | 533 | **651** | environ 700 |
| Faisceaux | 24 | 24 | environ 50 |
| Vraies lumières | 1 | 1 | 2 au plus |
| Particules | 0 | 0 | — |
| Textures | — | 18 | — |

**Captures** (mode édition, 14/12/2026) :

| Vue | Fichier |
|---|---|
| Vue du joueur (nouveau cadrage) | ![[AN-E6F-1 - joueur.jpg]] |
| Vue générale de l'Observatoire | ![[AN-E6F-2 - generale.jpg]] |
| Mur : Art déco, constellations, colonnes | ![[AN-E6F-3 - mur.jpg]] |
| Voûte, lustre et cristaux suspendus | ![[AN-E6F-4 - voute.jpg]] |
| Générateur : or et bronze | ![[AN-E6F-5 - generateur.jpg]] |
| Relais : cristal à trois couches | ![[AN-E6F-6 - relais.jpg]] |
| Faille | ![[AN-E6F-7 - faille.jpg]] |

**Non vérifié :**
- le mode Play et un vrai téléphone ;
- les images par seconde ;
- la simulation mobile, qui n'a pas été refaite : le point E6-2 est traité à l'étape 7.

L'ancienne maquette est conservée pour comparaison dans `ServerStorage.AzureNetworkDev.MaquetteAzureNetwork_Etape6_v402`.

## 9. Notes techniques

- **CSG :** `GeometryService:IntersectAsync(a, {b, c})` coupe `a` par la **réunion** de `b` et `c`. Pour tailler la gemme, les 17 coupes sont faites **une par une**.
- Le repère d'une `PartOperation` n'est pas toujours au centre de sa boîte : la gemme a son repère au niveau du rondiste.
- Le matériau **Glass** masque le néon placé derrière : les manchons des générateurs et les lanternes sont en plastique lisse translucide.
- **Texture fraîchement téléversée** (14/12/2026) : elle peut manquer sur la première capture, le temps du chargement. Il faut refaire la capture.
- **Mur `Texture`** : les murs sont orientés avec `CFrame.lookAt` vers le centre ; leur face `Front` (-Z) regarde donc la table. Les textures Art déco et constellations y sont posées.
- Les badges en `AlwaysOnTop` n'apparaissaient pas dans les captures : ils sont placés au-dessus des éléments, sans `AlwaysOnTop`.
- Skills utilisés : `roblox-world-building`, `roblox-vfx`, `premium-world-builder`. Écart signalé : le Skill VFX préfère un autre serveur MCP (`robloxstudio`) ; seul le serveur intégré `Roblox_Studio` est installé, il a été utilisé.
