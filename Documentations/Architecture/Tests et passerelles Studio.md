---
type: architecture
statut: verifie
maj: 2026-12-16
source: DOC_ArchitectureAilePrestige, DOC_EconomieGrandCasino_V2, NOTES_IdeesFutures, notes de travail Sapphire Tactics (01/12/2026)
tags: [grand-casino, architecture, systeme/tests, statut/verifie]
---

# Tests et passerelles Studio

Retour : [[Architecture - Vue d'ensemble]] · Résultats des tests : [[Registre des tests]].

## Règles 🔒

- Ne jamais tester avec le profil réel du propriétaire. Utiliser des **profils isolés**.
- **Depuis le 15/12/2026 (D-68), `ModeTestStudio` est désactivé** : un Play lancé sans lui charge le **vrai profil** du compte Studio (K-41). Pour tout essai en Play :
  1. réactiver `ServerScriptService.ModeTestStudio` en Edit ;
  2. vérifier l'isolement avec `ServerStorage.ModeTestStudioEtat:Invoke("etat")` (`marque = true`) ;
  3. arrêter Play, puis désactiver `ModeTestStudio` **avant** la sauvegarde.
- `Profils._isolerTest` appelé depuis l'outil MCP **ne fonctionne pas** sur un joueur déjà chargé : `require` y donne une autre instance du module, qui renvoie `profil_absent`. La passerelle `profilTest` n'isole que le profil de l'Aile. Seul `ModeTestStudio` isole le profil du casino dès le chargement (constaté le 15/12/2026).
- L'outil MCP `execute_luau` **rétablit le type de caméra** après chaque appel. Pour des captures à caméra fixe, forcer la caméra à chaque image avec `RunService:BindToRenderStep`.
- **Constaté pendant la section 03 du hall (15/12/2026, D-69)** :
  - vérification d'isolation attendue : `appels` ne contient que la clé du profil en mémoire, `marque = true` ;
  - ascenseurs : le remote est `ReplicatedStorage.AscenseurRemotes.Aller:InvokeServer(nomAscenseur, niveau)` (pas `RF_Aller`) ; arrivée en (±50 ; niveau × 20 + 4 ; −25) ;
  - en Play, l'éclairage est géré côté client (exposition ≈ 0,85 près de l'entrée) : les teintes se calibrent **en Play**, pas dans l'aperçu Edit ;
  - simulateur d'appareils : `StudioDeviceSimulatorService` dans le modèle Client ; les noms d'appareils sont traduits, chercher avec `Name:find("A06")` ; revenir avec `StopSimulationAsync()` ;
  - mesures de rendu : `Stats.RenderCPUFrameTime` et `RenderGPUFrameTime` (secondes), `Stats.PrimitivesCount`.
- **Constaté pendant la section 03 bis (15/12/2026, D-70)** :
  - si `screen_capture` renvoie une **image blanche** alors que l'interface s'affiche et que `Stats.RenderGPUFrameTime = 0` (cadence bloquée à 15 images/s), Studio ne dessine plus la 3D, probablement parce que sa fenêtre est réduite ou masquée (K-47). Aucune correction possible par le MCP : demander au propriétaire de remettre Studio au premier plan. Les mesures prises dans cet état ne valent qu'en **comparaison** ;
  - pied des escaliers du hall : la recherche de chemin le donne « sans chemin » (barrières d'accès), mais la vraie marche passe. Départs exacts des volées 0_E et 0_W : (±39 ; 0,5 ; −11,1), arrivée vers z = 23 ;
  - la marche au contact (`Humanoid:MoveTo` à travers l'objet) révèle les obstacles trop bas : en dessous d'environ 2 studs, l'avatar monte dessus.
- Ne jamais présenter un test simulé ou fictif comme un test réel.
- Les classements mondiaux ne sont **jamais écrits** depuis Studio ni pour un profil de test.

## Outils de test côté serveur ✅

| Outil | Emplacement | Usage |
|---|---|---|
| Profils isolés | `Profils._isolerTest(player)` / `Profils._finTest(player)` | Le joueur de test travaille sur un profil en mémoire. Rien n'est écrit dans le DataStore réel. Studio uniquement. |
| Store injectable | `Profils._utiliserStore(s)` | DataStore simulé en mémoire, pour tester création, rechargement et verrou. |
| Horloge décalée | `Recompenses._decalerHorloge(sec)` | Tester l'expiration de la fenêtre de rendement. Studio uniquement. |
| `TestAilePrestige` | BindableFunction dans `ServerStorage`, créée à l'exécution | `profilTest` (niveau, prestige, étoiles, étoiles par salon, titres, accès), `donneesTest`, `registre`, `ouvrir`, `commencer`, `terminer`, `forcerFin`, `acces`, `jeux`, `bornes`, `economieSimulee("registre")`, photo/restaurer. |
| `TestAccesAile` | `ServerStorage` | `simuler`, `proprio`, `etat`, `conditions`. |
| `TestSapphireTactics` | `ServerStorage` | `scenario`, `vitesse`, `etat`, `entree`, `entreeBrute`, `jouerPourMoi`, `modifier`, `vieillirTour`, `vieillirPartie`, `sessionActive`, `dernier`. |
| `AzureNetworkDev.TestsAzureNetwork` | `ServerStorage` (module) | Tests unitaires des règles d'Azure Network : `require(module)(L)`. Le résultat donne le nombre de tests réussis, les échecs et les mesures |
| `AzureNetworkDev.CampagneAzureNetwork` | `ServerStorage` (module) | `ForceBrute`, `Campagne`, `Miroir`, `Rejouer(code)`. Voir [[Azure Network - Jalon 1 (étapes 0 à 2)]] |
| `TestAzureNetwork` | BindableFunction dans `ServerStorage`, créée à l'exécution **dans Studio seulement**, par le module `AzureNetwork` | `etat` (réserve, statistiques, mode test), `graine(joueur, diff, graine)` (carte imposée pour la prochaine partie), `partie`, `intentionsPlan`, `intentionsPiege`, `intentionsSousOptimal`, `vieillir(joueur, s)`, `limitesVerification` (brider les contrôles pour tester le secours), `reserve`. Le jeu ne s'active que si l'attribut `Workspace.AzureNetworkTest = true` est posé **avant** Play ; **le retirer avant toute sauvegarde** |
| `AzureNetworkDev.TestsHyper` | `ServerStorage` (module) | Tests des étapes 3 à 5 (dont 11 tests de la vérification de secours) : `require(module).Lancer(L, S, Gen, A, P)`. Il fournit aussi `Intentions(g, r0, r1)`, qui convertit un réseau cible en intentions de joueur |
| `AzureNetworkDev.CampagneHyper` | `ServerStorage` (module) | `Lancer(L, S, Gen, A, P, T, debut, fin, etat)` : campagne Hyper (plan rejoué, pièges, viabilité comparée à un contrôle indépendant, temps). Voir [[Azure Network - Jalon 1 bis (étape 3)]] |
| `TestAscenseurs` | BindableFunction dans `ServerStorage`, créée à l'exécution **dans Studio seulement**, par `AscenseursCabines` (D-77) | `bilan`, `refuser(userId, etage, vrai/faux)` (refus d'essai, sans toucher à `Zones`), `choisir`, `annuler`, `appel`, `cabine(cle)`, `joueur(userId)`, `decaler(userId, s)` (inactivité). Ajouts utilisés en J4 (16/12/2026) : `previsions`, `fantome(cle, negId, etage)` (passager **simulé** côté serveur, identifiant négatif, sans profil), `fantomesVider`. ⚠️ Un passager simulé reste inscrit dans sa cabine d'origine : appeler `fantomesVider` après chaque essai. Voir [[Ascenseurs - J1 à J4 (cabines collectives)]] |
| `AscenseursCabines_Essais` | `ServerStorage` (module) | `unitaires()` (19 tests de l'Ordonnanceur), `chevauchement(mode, duree)`, `affluence(scenario, tirages, graine)` : temps simulé, aucun joueur ni profil |
| `AscenseursCabines_Essais` | `ServerStorage` (module, D-77) | `require(module:Clone()).unitaires()` : 19 essais de l'Ordonnanceur en temps simulé ; `.affluence({montee, descente}, tirages, graine)` : simulation d'affluence ; `.Monde(opt)` : monde simulé. Mode Edit, aucun joueur. |
| `TestArcade` | ⚠️ | Passerelle des jeux d'arcade. **Ne trouve plus de borne** depuis la V2 (voir [[Problèmes connus]]). |
| Points de test historiques | `TestCompagnons`, `TestMur`, `TestLounge`, `TestZones`, `TestPrestige`, `TestEvenements`, `TestStatistiques`, `TestTitres` | Listés dans `NOTES_IdeesFutures`, à **retirer avant l'ouverture**. ⚠️ Leur présence actuelle n'a pas été vérifiée : ils sont absents de l'arborescence en mode Edit, donc probablement créés à l'exécution. |

## Outils de test côté client ✅

| Outil | Usage |
|---|---|
| `ClientAilePrestigeJeux.APTest` | `jouer`, `passer`, `fermer`, `etat` |
| `ReplicatedStorage.STTest` (en Play) | Pont de test du client Sapphire Tactics |

## Bots de test

- Scripts de travail (dossier temporaire de Claude, **non conservés** dans le dépôt) :
  - `bot_epreuve.lua` : bot qui joue l'épreuve Rubis complète ;
  - `bot_jeu.lua` : bot qui joue un mini-jeu ;
  - `run_A.lua`.
- Avec les « entrées réelles », le bot envoie de vraies intentions au serveur, comme un joueur.

## Conseils techniques (MCP)
- **Cache de `require` (constaté le 09/12/2026) :** dans Studio, l'outil MCP garde en mémoire un module déjà chargé, d'un appel à l'autre, même après modification de son code. Pour tester une nouvelle version, il faut remplacer l'instance par un clone (`local c = m:Clone(); c.Parent = m.Parent; m:Destroy()`), puis `require(c)`. N'appliquer cette méthode qu'aux modules en cours de création.
- **Calculs longs :** les lancer dans un `task.spawn` qui cède la main toutes les 0,2 s, puis lire le résultat dans un second appel. Un appel trop long coupe la liaison avec Studio (constaté avec une énumération complète).

- **Simulateur d'appareils (16/12/2026, K-58) :** piloté par MCP, `user_mouse_input` pose toujours le toucher au même point (305 ; 111 de l'interface), quelles que soient les coordonnées. On peut vérifier qu'un toucher réel déclenche une invite ou un bouton, mais pas viser un bouton précis. Arrêter le simulateur après l'essai.
- **Simulateur réseau (16/12/2026) :** les préréglages (3G…) s'appliquent pendant le Play ; remettre les réglages à 0 après l'essai.
- **Taille des sorties :** `execute_luau` coupe au-delà de 100 000 caractères ; pour exporter de gros scripts, les envoyer par lots en base64 et les décoder sur le PC.

- Les appels `execute_luau` de plus de 30 s environ expirent. Lancer le travail dans un `task.spawn` et lire le résultat dans `_G` (par exemple `_G.ST_LOG`).
- Un `BindableFunction` renvoie des **copies** de tables : pour modifier un état de test, passer par les fonctions du module.
- Dans un long texte Luau `[[...]]`, un `]]` interne casse l'analyse : utiliser `[=[ ... ]=]`.

## Ce qui ne peut pas être testé dans Studio via MCP

- Deux joueurs réels simultanés.
- Vraie manette et vrai écran tactile.
- Vrai changement de serveur : il faut un jeu publié.
- Écriture réelle des classements mondiaux.
- Vrai Rebirth : seuls des effets simulés sur une copie ont été testés.
- Mesures de performance sur mobile réel.
