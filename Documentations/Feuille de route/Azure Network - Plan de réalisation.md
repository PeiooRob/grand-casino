---
type: feuille-de-route
statut: valide
maj: 2026-12-13
source: proposition de Claude du 09/12/2026, fondée sur [[Azure Network]], les scripts exportés (version 378) et l'architecture de Ruby Prism et de Sapphire Tactics
tags: [grand-casino, feuille-de-route, zone/salon-saphir, azure-network, statut/valide]
---

# Azure Network — Plan de réalisation

Retour : [[Feuille de route]] · Conception : [[Azure Network]] · Références : [[Références visuelles - Azure Network]]

> [!success] Statut
> **Plan et décisions PR-1 à PR-10 validés le 09/12/2026 à 18 h 11** (D-46), avec 7 précisions du propriétaire (voir [[Décisions validées]]).
>
> | Étape | État |
> |---|---|
> | 0, 1, 2 | ✅ Terminées le 09/12/2026, version 385. Compte rendu : [[Azure Network - Jalon 1 (étapes 0 à 2)]] |
> | ⛳ Jalon 1 | ✅ Décisions J1-1 à J1-4 validées le 10/12/2026 (D-47) |
> | 3 | ✅ Terminée le 10/12/2026, version 391. Compte rendu : [[Azure Network - Jalon 1 bis (étape 3)]] |
> | ⛳ Jalon 1 bis | ✅ JH-1, JH-2, JH-4 et JH-5 validées ; JH-3 avec une vérification de secours (D-49, 10/12/2026) |
> | 4, 5 | ✅ Terminées le 10/12/2026, versions 394 et 396. Compte rendu : [[Azure Network - Étapes 4 et 5 (intégration au moteur)]] (décisions J2-1 à J2-5 **en attente**) |
> | ~~6 à 12~~ | ~~Non commencées. L'étape 6 démarre seulement sur accord~~ |
> | 6 | ✅ Construite le 13/12/2026 (D-52), version 402. Compte rendu : [[Azure Network - Étape 6 (table holographique)]] |
> | ⛳ Jalon 2 | ⏳ Validation visuelle du propriétaire en attente (E6-1 à E6-5) |
> | 7 à 12 | Non commencées. L'étape 7 démarre seulement sur accord |

## 1. Principes de réalisation

- **Même architecture que les jeux existants.** On suit le modèle de Ruby Prism (générateur, solveur, réserve de cartes) et celui de Sapphire Tactics (monde 3D local, client découpé en modules).
- **Le moteur commun reste tel quel** (`AilePrestigeJeux`, `ClientAilePrestigeJeux`, `AccesAilePrestige`, `DonneesAile`).
  - Le nouveau module de règles est chargé automatiquement par le moteur.
  - Le client est chargé par le registre du salon.
  - Objectif : **zéro modification du moteur.** Si une retouche se révèle indispensable, je la présente avant de la faire.
- **Ne rien détruire :**
  - tout script modifié est d'abord archivé dans `ServerStorage.AncienneVersionScripts` (`_Avant<Étape>`, avec `ParentOrigine` et `NomOrigine`) ;
  - seuls deux scripts existants seront modifiés : `AzureNetworkConfig` et `Salons.Saphir`.
- **Rien n'est touché hors d'Azure Network :**
  - ni le décor du Salon Saphir (apparence validée), ni le pavillon, ni les bornes ;
  - ni le Salon Rubis, ni les autres jeux, ni l'économie, ni les récompenses.
- **Le jeu reste invisible** (statut `a_programmer`) jusqu'à l'activation de l'étape 12, soumise à ton accord.
- **Tests :** profils de test isolés et passerelles réservées à Studio (`RunService:IsStudio()`), comme `TestSapphireTactics`.
- **Sauvegarde sans publication** à la fin de chaque étape qui modifie Studio. Mise à jour de la documentation et de l'export `Scripts/`.

## 2. Ce qui sera créé

| Instance (Studio) | Type | Rôle |
|---|---|---|
| `ReplicatedStorage.AilePrestige.AzureNetworkLogique` | Module partagé | Règles : pose, circulation, pertes, états, validité, coût. Identique sur le client et le serveur |
| `ServerScriptService.AilePrestigeJeux.AzureNetwork` | Module serveur | API du moteur : `Demarrer`, `Entree`, `Maj`, `Resultat`, `Etoiles`, `Record`, `ValeurClassement`, `ApresPartie` |
| `… AzureNetwork.Generateur` (provisoirement `ServerStorage.AzureNetworkDev.Generateur`) | Module serveur | Cartes par graine, filtres de difficulté, signatures, réserve |
| `… AzureNetwork.Solveur` (provisoirement `ServerStorage.AzureNetworkDev.Solveur`) | Module serveur | Minimum exact, comptage des optimums, complexité, joueur automatique pour les tests |
| `… AzureNetwork.Avaries` | Module serveur | Hyper : avaries, plan garanti, contrôle de viabilité, quotas |
| `ReplicatedStorage.AilePrestige.AzureNetworkClient` | Module client | Chef d'orchestre du client (cycle de vie, écoute du serveur, prédiction) |
| `… AzureNetworkClient.Monde` | Module client | Table holographique 3D locale, caméra |
| `… AzureNetworkClient.Flux` | Module client | Faisceaux animés, chiffres, alertes |
| `… AzureNetworkClient.Interface` | Module client | Écran, diagnostic, bulletin d'avaries, bilan |
| `… AzureNetworkClient.Commandes` | Module client | Souris, tactile, manette, clavier |
| `… AzureNetworkClient.Tutoriel` | Module client | Tutoriel interactif en 6 étapes, plus une étape Hyper |
| `ServerStorage.AzureNetworkDev.TestsAzureNetwork` et `CampagneAzureNetwork` | Modules (Studio) | Tests unitaires et campagnes de génération (créés à l'étape 1 et 2) |

## 3. Les étapes

Taille indicative : **S** (petite), **M** (moyenne), **L** (grande). Les jalons ⛳ sont des points d'arrêt où je te montre le résultat avant de continuer.

### Étape 0 — Préparation (S)
- Relire `CLAUDE.md`, les décisions, les problèmes connus. Vérifier dans Studio que l'état correspond à la version 378 (aucun écart avec l'export).
- Archiver `AzureNetworkConfig` (`_AvantAzureNetwork`).
- Préparer le profil de test isolé (niveau 25, Maître Rubis, comme pour Sapphire Tactics).
- **Ton action, avant de commencer :** redémarrer Roblox Studio (K-16).

### Étape 1 — Règles partagées `AzureNetworkLogique` (M)
- **Modèle de données :** carte, réseau, conduit, avarie.
- **Fonctions :**
  - `PeutPoser` (alignement, obstacles, croisements, ports, budget) ;
  - `Evaluer` (tri amont-aval, répartition, pertes, états de chaque élément et de chaque conduit) ;
  - `EstValide` ;
  - `Cout` ;
  - `Difference` (modifications du mode Hyper) ;
  - `Signature`.
- **Tests unitaires (environ 50 cas) :** chaque règle des sections 4 et 5 de [[Azure Network]], les bifurcations et jonctions, les boucles, le rationnement N-E-S-O, les pertes, la surcharge, la fuite, le déficit, le surrégime, la surchauffe, les échangeurs.
- **Critère :** 100 % des tests passent. Le calcul d'un réseau 7×7 prend moins de 1 ms.

### Étape 2 — Générateur et solveur (L) ⛳ Jalon 1
- Génération par graine (`Random.new`), réseau témoin, filtres de qualité, signature, réserve en tâche de fond.
- **Solveur exact** par recherche avec élagage : minimum de matériel, comptage des solutions optimales, mesure de complexité.
- **Campagne reproductible :** graines 1 à 500 pour chaque difficulté.
  - **Déterminisme :** même graine, même carte et même minimum, deux fois de suite.
  - **Exactitude :** sur les petites cartes, le minimum est comparé à une recherche exhaustive.
  - **Temps de génération :** objectif < 1,5 s par carte en tâche de fond, sans à-coup sur le serveur.
- **Jalon 1, ce que tu reçois :**
  - une **planche de cartes** (images générées à partir des données réelles), avec leur minimum ;
  - les statistiques de difficulté ;
  - les temps mesurés.

### Étape 3 — Mode Hyper : avaries et viabilité (L) ⛳ Jalon 1 bis
- Les 4 types d'avaries. Plan garanti à la génération, chaque phase atteignant son minimum. Piège d'anticipation obligatoire.
- **Contrôle de viabilité** à l'activation, avec un budget de calcul borné.
- **Mesures :** taux de cartes acceptées, temps de contrôle (objectif < 300 ms pour 95 % des cas).
- **Risque principal du projet :** une recherche de viabilité trop lente en Luau.
- **Solutions de repli,** à te soumettre si l'objectif n'est pas tenu :
  1. réduire le quota à 2 ;
  2. limiter l'avarie à une zone connue, ce qui permet une réparation locale ;
  3. vérifier la viabilité pendant que le joueur construit, en tâche de fond, plutôt qu'au moment d'activer.

### Étape 4 — Module serveur `AilePrestigeJeux.AzureNetwork` (M)
- **Intentions acceptées :** `poser`, `jauge`, `inverser`, `retirer`, `annuler`, `recommencer`, `activer`, `bulletin`.
  - Toutes sont validées par `AzureNetworkLogique` ;
  - limite de débit (environ 0,08 s), durée maximale de session ;
  - réponses minimales, **sans solution ni minimum avant la fin**.
- **Fonctions du moteur :**
  - chrono Hyper dans `Maj` ;
  - `Resultat` (score détaillé) ;
  - `Etoiles` (AN-3) ;
  - `Record` (score, temps, écart, par difficulté) ;
  - `ValeurClassement` ;
  - `ApresPartie` (données du bilan).
- **Passerelle `TestAzureNetwork`,** réservée à Studio :
  - `carte(diff, graine)` ;
  - `jouerPourMoi` (le solveur joue l'optimum, ou volontairement un réseau non optimal) ;
  - `vitesse` ;
  - `dernier`.

### Étape 5 — Configuration `AzureNetworkConfig` (S)
- **Ajouts :** textes des difficultés et des étoiles 4 et 5, réglages par difficulté (taille, éléments, marges, bandes de complexité, quotas, limite Hyper), barème, records secondaires (temps, écart de matériel).
- **Montants des étoiles inchangés.** Statut maintenu à `a_programmer`.

### Étape 6 — Construction de la table holographique (L) ⛳ Jalon 2
- Module `Monde`, construit localement : plateau, socles, générateurs, relais, phares, nœuds instables, échangeurs, failles, ciel, caméra en 3/4 plongeante.
- Direction artistique : [[Références visuelles - Azure Network]].
- **Budget de performance :**
  - environ 700 pièces au maximum ;
  - environ 50 faisceaux ;
  - pas de vraie lumière, ou 2 au plus avec l'étiquette `LumiereCasino` ;
  - particules seulement pendant les événements.
- **Contrôle visuel :** mes captures d'écran en Play n'affichent pas la 3D (K-17). Je construis donc aussi une **maquette en mode édition**, que je capture puis que je range dans `ServerStorage` (rien n'est supprimé).
- **Jalon 2 :** captures de la maquette (PC et format téléphone). **Ta validation visuelle dans Studio est nécessaire.**

### Étape 7 — Client `AzureNetworkClient` (L)
- **Flux :** faisceaux à chevrons, un ou deux brins, chiffres, états et alertes en temps réel, conduit fantôme avec son coût.
- **Interface :** haut (phares, matériel, chrono, bulletin, jetons), fiche de l'élément, diagnostic, boutons. Thème Saphir, style `InterfaceLuxe`.
- **Commandes :** PC, téléphone, manette, clavier (voir [[Azure Network]], section 12.3).
- **Prédiction :**
  - le client affiche tout de suite le résultat calculé par `AzureNetworkLogique` ;
  - le serveur confirme ;
  - en cas de désaccord, l'état du serveur l'emporte.
- **Moments forts :** activation, avarie, réussite.
- **Bilan détaillé :** voir [[Azure Network]], section 11.
- **Fermeture propre,** comme Sapphire Tactics : un seul monde, caméra `Custom`, HUD du casino rétabli, personnage libéré.

### Étape 8 — Tutoriel et règles (M)
- **Tutoriel interactif obligatoire** à la première partie, sans récompense. 6 étapes :
  1. un conduit ;
  2. le double ;
  3. la demande exacte ;
  4. le relais ;
  5. le matériel ;
  6. activer.
- **Fiche d'introduction** à la première rencontre avec chaque règle avancée : échangeur, perte, nœud instable, avaries.
- **Écran « Règles »** consultable à tout moment.

### Étape 9 — Sons et finitions (S)
- Sons choisis dans la bibliothèque Roblox : bourdonnement du réseau, déclic de pose, carillon des phares, alerte de surcharge, avarie, réussite.
- **À écouter et valider par toi** (comme K-08).

### Étape 10 — Tests réels (M) ⛳ Jalon 3
Tous les tests sont faits en Play, avec le profil isolé. Je sépare ce qui est testé de ce qui ne l'est pas.
- **Parties complètes :** dans les 4 difficultés, avec de vraies commandes simulées et avec la passerelle.
- **Récompenses :** étoiles 1 à 5 versées **une seule fois** (une seconde partie ne rapporte plus rien), record, classement (non écrit en Studio).
- **Malveillance :**
  - coordonnées invalides ;
  - croisement interdit ;
  - dépassement des ports ou du budget ;
  - rafales d'intentions ;
  - activation d'un réseau invalide ;
  - double activation ;
  - quotas Hyper dépassés.
- **Cycles de vie :** abandon, fermeture, temps Hyper dépassé, réouvertures répétées (pas de fuite, voir B-01), caméra, HUD.
- **Non-régression :** Sapphire Tactics, Ruby Pulse, Ruby Prism, Crimson Code, Cœur de Rubis (ouverture, partie, fermeture).
- **Performances mesurées :** temps de calcul côté serveur, nombre d'instances côté client.
- **À faire par toi :**
  - contrôle visuel en jeu ;
  - essai sur un vrai téléphone et à la manette ;
  - écoute des sons.

### Étape 11 — Équilibrage (M) ⛳ Jalon 3 bis
- **Simulations sur 500 cartes par difficulté :**
  - écart entre budget et minimum ;
  - nombre de solutions ;
  - complexité ;
  - taux de réussite d'un joueur automatique « naïf » (qui gaspille) par rapport au joueur optimal ;
  - en Hyper, taux de pièges.
- **Réglages :** marges de budget, bandes de complexité, quotas Hyper, limite de temps, barème du score.
- **Durées réelles :** mesurées sur tes parties, puis comparées aux durées visées.
- **Les récompenses ne changent pas.**

### Étape 12 — Activation et clôture (S), **sur ton accord**
- Archiver puis passer `Salons.Saphir` et `AzureNetworkConfig` au statut `actif` : les bornes se branchent seules.
- Ajouter une section Azure Network à `DOC_ArchitectureAilePrestige` (archivé avant).
- **Mises à jour :**
  - export `Scripts/` ;
  - notes Obsidian (bugs, tests, journal, versions) ;
  - mise à jour incrémentale de Graphify (nouveaux modules).
- **Sauvegarde sans publication.**
- **Ton action :** commit et push GitHub.

## 4. Jalons de validation

| Jalon | Après l'étape | Ce que tu valides |
|---|---|---|
| ⛳ 1 | 2 et 3 | Exemples de cartes, difficulté, performances du solveur, éventuelle solution de repli pour Hyper |
| ⛳ 2 | 6 | Rendu de la table holographique (captures et contrôle dans Studio) |
| ⛳ 3 | 10 et 11 | Rapport de tests, équilibrage, essais sur téléphone et manette |
| ⛳ 4 | 12 | Activation du jeu (statut `actif`) |

## 5. Décisions à valider avec ce plan

| N° | Question | Proposition |
|---|---|---|
| PR-1 | Sens d'un conduit entre deux relais | Sens du tracé, inversible ; automatique quand un bout est un générateur ou un phare |
| PR-2 | Les phares relaient-ils l'énergie ? | **Non** : ils sont terminaux (plus lisible) |
| PR-3 | Conservation aux relais et répartition | Conservation stricte (ni fuite ni déficit dans un réseau valide) ; en cas de manque, service dans l'ordre N-E-S-O ; le générateur peut garder une réserve ; la règle « générateur saturé » est retirée de la première version |
| PR-4 | Pertes | Un conduit d'au moins 4 cases perd 1 unité (Expert et Hyper) |
| PR-5 | Hyper | 3 modifications par phase, comptées comme une différence ; contrôle de viabilité à l'activation, qui refuse un réseau condamné sans révéler la solution ; limite d'environ 12 min |
| PR-6 | Barème | Base + matériel (jusqu'à 1 500, −250 par segment d'écart) + temps (jusqu'à 1 000, Expert et Hyper) ; bonus « sans annulation » retiré |
| PR-7 | Montrer un réseau optimal dans le bilan, après la partie | Oui (sans risque : le joueur ne peut pas rejouer la même carte) |
| PR-8 | Code de carte visible dans le bilan | Oui |
| PR-9 | Budget de matériel | Plafond strict : une pose trop chère est refusée |
| PR-10 | Ordre de travail | Étapes 0 à 12 dans l'ordre, avec les 4 jalons |

## 6. Risques et parades

| Risque | Parade |
|---|---|
| Solveur ou contrôle de viabilité trop lents en Luau | Prototype et mesures dès les étapes 2 et 3, réserve en tâche de fond, solutions de repli soumises au jalon 1 |
| Grille 7×7 peu lisible sur téléphone | Cadrage automatique, points aimantés, chiffres toujours visibles, essai réel au jalon 3 |
| Règles avancées difficiles à comprendre | Introduction progressive, fiche à la première rencontre, diagnostic qui explique chaque problème |
| Je ne vois pas la 3D dans mes captures en Play (K-17) | Maquette en mode édition pour les captures, et ton contrôle visuel |
| Limite d'environ 64 lumières, éblouissement (B-05) | Surfaces `Neon` plutôt que lumières, caméra sans source vive dans le champ |
| Résultats différents entre le client et le serveur | Une seule règle partagée, tests de déterminisme ; le serveur l'emporte toujours |
| Régression sur les autres jeux de l'Aile | Aucune modification du moteur prévue, tests de non-régression à l'étape 10 |
