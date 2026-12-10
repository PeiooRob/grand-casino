---
type: feuille-de-route
statut: verifie
maj: 2026-12-10
source: travaux et tests exécutés par Claude dans Roblox Studio (mode édition et Play) le 10/12/2026, places 394 et 396
tags: [grand-casino, feuille-de-route, azure-network, zone/salon-saphir, systeme/tests, statut/verifie]
---

# Azure Network — Étapes 4 et 5 : intégration au moteur de l'Aile

Retour : [[Azure Network - Plan de réalisation]] · Précédent : [[Azure Network - Jalon 1 bis (étape 3)]] · Règles : [[Azure Network]] · Reprise : [[Azure Network - Point de reprise]]

> [!info] Résumé
> - **JH-1, JH-2, JH-4 et JH-5 validées ; JH-3 validée avec une vérification de secours** (D-49). Étapes 4 et 5 autorisées.
> - **Étapes 4 et 5 terminées.** Arrêt demandé avant l'étape 6.
> - Azure Network est **branché sur le moteur commun de l'Aile**, mais **reste invisible** : sans le drapeau de test de Studio, aucune borne n'est branchée et aucune carte n'est générée.
> - Place **sauvegardée en versions 394 puis 396**, sans publication. Le moteur commun et les autres jeux n'ont **pas** été modifiés.

## 1. Ce qui a été fait

| Élément | Emplacement | Changement |
|---|---|---|
| `AzureNetwork` (**nouveau**) | `ServerScriptService.AilePrestigeJeux` | Module de jeu pour le moteur : `Demarrer`, `Entree`, `Maj`, `Resultat`, `Etoiles`, `Record`, `ValeurClassement`, `ApresPartie` |
| `Solveur`, `Generateur`, `Avaries`, `Partie` | **déplacés** de `ServerStorage.AzureNetworkDev` vers `AilePrestigeJeux.AzureNetwork` | Simple changement de parent : aucune copie, aucune suppression |
| `Solveur` | idem | Point d'accroche `Solveur.Ceder` : rend la main toutes les 2 048 étapes, **seulement** dans les tâches autorisées |
| `Avaries` | idem | Réglages lus dans la config ; limites de calcul passées en paramètre ; nouvelle fonction `VersPlan` (secours) |
| `Partie` | idem | Barème lu dans la config ; **vérification de secours** (JH-3) ; chrono suspendu pendant une vérification |
| `AzureNetworkConfig` | `ReplicatedStorage.AilePrestige` | Étape 5 : textes, réglages, barème, records secondaires, limites des vérifications. **Montants des étoiles inchangés** ; statut toujours `a_programmer` |
| `TestsHyper` | `ServerStorage.AzureNetworkDev` | Groupe 6 « secours » : 11 tests |

### Archives
- `AzureNetworkConfig_AvantAzureNetwork` (étape 0) : identique à la version d'avant l'étape 5 (empreinte `9ab6c7f9`).
- `Solveur_AvantEtape4`, `Avaries_AvantEtape4`, `Partie_AvantEtape4`, `TestsHyper_AvantEtape4`.

> [!warning] Archivage fait après coup
> Les versions de l'étape 3 de ces quatre modules n'avaient **pas** été archivées avant leur modification. Elles ont été **restaurées depuis l'export de l'étape 3** et archivées à la fin de la séance. Les empreintes ont été vérifiées : elles sont identiques aux fichiers exportés en version 391. Rien n'a été perdu.

## 2. Fonctionnement côté serveur

### Jeu invisible (garde-fou)
- `ATTRIBUT = "AZURE_NETWORK_EN_PREPARATION"` tant que `STATUT ~= "actif"`.
  - Aucune borne n'a cet attribut : le moteur n'en branche donc aucune.
  - Aucune tâche de génération ne démarre.
- **Seule exception, dans Studio :** l'attribut `AzureNetworkTest = true` sur `Workspace` au lancement de Play. Il a été **retiré** avant chaque sauvegarde.

### Sessions individuelles
- C'est le moteur qui les gère : une session par joueur, partie solo.
- Il s'occupe aussi de l'abandon (bouton, mort, éloignement), de la déconnexion et du paiement unique des étoiles.
- Le module ajoute :
  - une **durée maximale de 30 minutes** (au-delà : abandon, raison `duree_max`) ;
  - une **célébration de 2,5 s** avant le bilan.

### Génération anticipée des cartes
- Une **réserve de 3 cartes par difficulté** est remplie en tâche de fond. Le calcul rend la main régulièrement.
- **Anti-répétition :**
  - 600 signatures sont mémorisées pour le serveur ;
  - chaque joueur garde aussi sa propre liste de cartes déjà jouées.
- Si la réserve est vide, la carte est générée **immédiatement**, sans céder la main, pour que la session reste cohérente.

### Sécurisation des échanges

| Menace | Parade |
|---|---|
| Faux résultat, fausses étoiles ou faux score envoyés par le client | Le client n'envoie que des **intentions**. Seuls `action`, `id`, `j`, `de` et `seq` sont lus ; tout le reste est ignoré |
| Valeurs piégées (NaN, chaînes, nombres énormes, tables) | Nombres filtrés : finis et inférieurs à 10⁶. Action inconnue ou malformée : ignorée et comptée comme **anomalie** |
| Rafales (script) | Au moins **0,06 s** entre deux intentions. S'y ajoute la limite du moteur : 40 entrées par seconde |
| Réussite trop rapide pour un humain | Une réussite plus rapide que 0,15 s par action + 1 s rend la partie **non validée** : aucune étoile, aucun versement, aucune solution. Le record et le classement ne sont pas touchés |
| Trop d'anomalies | Plus de 60 anomalies : partie non validée |
| Lecture de la solution | L'état public ne contient jamais le minimum, le plan ni la solution. Le réseau optimal n'est envoyé **qu'après la clôture définitive** de la partie |
| Double récompense | Le moteur pose le drapeau `Paye` **avant** de verser : chaque étoile n'est payée qu'une fois |

### Vérification de faisabilité (JH-3)
1. **Contrôle principal**, avec les limites de l'étape 3.
2. S'il ne conclut pas, **vérification de secours** :
   - par le **plan** de la carte : le réseau est-il à au plus 3 modifications du plan de la phase suivante ? Cette réponse est sûre quand elle est « oui » ;
   - sinon, **contrôle élargi**, avec des limites 10 fois plus grandes.
3. Si rien ne conclut, l'activation est **refusée** avec le code `non_confirme` :
   - pas de refus compté, aucune pénalité ;
   - le joueur peut continuer à jouer ;
   - l'événement est noté dans le journal de la partie.
4. **Équité :**
   - pendant une vérification, les actions sont bloquées et le chrono ne s'arrête jamais ;
   - la durée de la vérification est **rendue** au chrono.

> [!note] Un réseau dont la faisabilité n'est pas confirmée n'est **jamais** validé automatiquement.

### Étoiles, score et records
- **Étoiles :** comme décidé en AN-3 ; les textes des étoiles 4 et 5 sont précisés.
- **Score :** base + matériel + temps. Barème provisoire, réglé à l'étape 11.
- **Record par difficulté :** meilleur score, meilleur temps, plus petit écart de matériel, nombre de réussites. Seule une partie **réussie et validée** compte.
- **Classement mondial :** il est écrit par le moteur (`OrderedDataStore AilePrestige_AzureNetwork_v1`, valeur = score). Il n'est **jamais** écrit dans Studio, ni pour un profil de test.

## 3. Tests réalisés (tous réels, dans Studio)

Conditions :
- profil de test **isolé** (niveau 25, titre « Maître Rubis ») ;
- économie simulée en **registre** : aucun Credit réel n'est versé ;
- client réel : les intentions passent par le vrai `RemoteEvent`.

### En mode édition
| Test | Résultat |
|---|---|
| Règles (`TestsAzureNetwork`) | **76 / 76** |
| `TestsHyper`, dont les 11 tests de secours | **65 / 65** |

Les tests de secours vérifient que :
- le secours par le plan accepte un réseau proche du plan ;
- le secours élargi confirme un réseau viable et refuse un réseau condamné (`non_viable`) ;
- quand les deux contrôles sont bridés exprès, la réponse est `non_confirme`, sans refus compté, avec le chrono rendu, et le jeu continue ;
- les actions sont bloquées pendant la vérification, et le chrono n'arrête jamais la partie pendant celle-ci.

### En mode Play, sans le drapeau de test
- 9 bornes actives, comme avant l'étape 4 : Azure n'est pas branché.
- Attribut `AZURE_NETWORK_EN_PREPARATION`, réserve vide (0, 0, 0, 0).
- Console sans avertissement.
- Contrôle fait deux fois : avant les tests, puis après le retrait du drapeau.

### En mode Play, avec le drapeau de test (11 bornes)

| Scénario | Résultat |
|---|---|
| Réserve | 3 cartes par difficulté en environ 14 s |
| Partie tirée **de la réserve** par le vrai `RemoteFunction` (`commencer`) | Carte `AN2-N-01D6F933` ; la réserve se remplit de nouveau. Une 2e partie donne une carte différente (`AN2-N-4F6829C1`) |
| Normal réussie (`AN2-N-00000007`, 60 s) | Valide, score 2 500, étoile 1 versée **une fois** (500 Credits, 200 XP), record enregistré, solution **après** la clôture |
| Normal réussie par un robot (0,79 s) | **Non validée** : aucune étoile, aucun versement, aucune solution, aucun record |
| **16 envois piégés** + rafale de 150 envois en 1,5 s | Champs `score`, `etoiles`, `reussi` ignorés ; seules 2 actions légitimes acceptées ; 93 anomalies comptées |
| Abandon (bouton du moteur) | Aucun versement, partie non comptée, pas de solution |
| Expert réussie (`AN2-E-00000005`, 150 s) | Valide, score 4 407 ; étoiles 2, 3 et 4 versées **une fois** |
| **Hyper, piège** (`AN2-H-00000002`) | Activation refusée `non_viable`, phase 2 annoncée ; aucune solution révélée ; état public sans minimum, plan ni solution |
| **Hyper, quota** (phase 2) | 3 modifications acceptées ; la 4e est refusée (`quota`) ; retour à 0 après remise en place |
| **Hyper, 3 phases** | Transitions vers les phases 2 et 3 avec l'avarie annoncée ; victoire, score 4 789 ; **seule l'étoile 5** est nouvelle et versée une fois (4 800 Credits, 1 200 XP) ; solution des 3 phases après la clôture |
| **Double récompense** : 2e partie Normal réussie | Aucune nouvelle étoile, aucun versement ; record inchangé |
| **Chrono Hyper dépassé** (721 s) | Fin `temps` : aucune étoile, aucun versement ; partie comptée ; solution affichée |
| **Mort** du personnage en pleine partie | Abandon, aucun versement, pas de solution, session supprimée |
| **Déconnexion** (expulsion) en pleine partie Avancé | Session supprimée **sans résultat**, aucun versement |
| Bilan des versements | **5 versements pour 5 étoiles**, exactement un par étoile |
| Profil de test | Étoiles 1 à 5, `Paye` 1 à 5, records Normal, Expert et Hyper |

### Autres jeux de l'Aile (non-régression)
- **Ruby Pulse, Ruby Prism, Crimson Code, Sapphire Tactics :** démarrage, puis abandon ; session fermée ; aucun versement.
- **Épreuve du Cœur de Rubis :**
  - refusée sans étoiles Rubis ;
  - avec un profil de test à 5, 5 et 5 étoiles : démarrage, puis abandon, sans versement.
- **Console :** aucune erreur des jeux. Les deux seules erreurs viennent des tests eux-mêmes :
  - une erreur de frappe dans une commande de test ;
  - la graine forcée n° 7 en Hyper, qui ne donne pas de carte valable.

### Non testé (et pourquoi)
- **Écriture du classement mondial :** impossible dans Studio sans toucher aux vraies données. Le moteur l'interdit volontairement. La logique est celle des autres jeux de l'Aile.
- **Interface du joueur :** elle sera faite à l'étape 7. Les tests passent par le vrai `RemoteEvent`, mais sans affichage.
- **Plusieurs joueurs en même temps :** non testé, car un seul joueur est possible dans Studio. Les sessions sont indépendantes par joueur.

## 4. Écarts avec le plan (à connaître)
- **Pas d'intention `bulletin` :** le bulletin des avaries est déjà joint à chaque état envoyé.
- **Intervalle minimal entre deux actions :** 0,06 s au lieu d'environ 0,08 s, pour garder la pose fluide.
- **Passerelle `TestAzureNetwork`** (Studio seulement), avec d'autres noms que ceux du plan : `etat`, `graine`, `partie`, `intentionsPlan`, `intentionsPiege`, `intentionsSousOptimal`, `vieillir`, `limitesVerification`, `reserve`. Elle couvre `carte`, `jouerPourMoi` et `dernier`.
- **Pas de réglages par difficulté dans la config :** les profils de génération restent dans `Generateur`, côté serveur, pour ne pas les révéler au client.

## 5. Constats et décisions à prendre

| N° | Constat | Proposition de Claude | Décision |
|---|---|---|---|
| J2-1 | **Défaut existant, non lié à Azure :** le panneau de progression Rubis (`ClientAilePrestigeJeux.majPanneaux`) additionne les étoiles de **tous** les jeux, Saphir compris, sur un total de « / 15 » | Ne compter que les jeux du Salon Rubis. Ce serait une petite correction du client commun, à faire sur ton accord (le Rubis est protégé). Inscrit en **K-19** dans [[Problèmes connus]] | ⏳ |
| J2-2 | Le client commun ne transmet que les messages `prism`, `enigme`, `cc`, `manche`, `epreuve` et `tactics` | À l'étape 7, ajouter le type `azure` au client commun : une ligne, présentée avant d'être faite | ⏳ |
| J2-3 | Si la carte ne peut pas être générée (réserve vide et 18 essais ratés, ce qui n'a jamais été observé), `Demarrer` lève une erreur. Le moteur n'ouvre alors pas de session, mais le client reçoit une erreur | Garder ainsi pour l'instant. À l'étape 7, le client affichera « réessayez » | ⏳ |
| J2-4 | Seuils de partie non validée : 0,15 s par action + 1 s, et 60 anomalies. Ils sont provisoires | Valider, et les régler à l'étape 10 avec de vraies parties | ⏳ |
| J2-5 | Lancer l'étape 6 : table holographique, avec la maquette et les captures du jalon 2 | Sur accord | ⏳ |

> [!note] « Nouveau record » au premier essai
> Lors d'une première réussite dans une difficulté, le bilan indique `nouveauRecord = false`. C'est la convention du moteur, la même pour tous les jeux de l'Aile : un « nouveau record » signifie qu'on bat un record précédent. Le record est bien enregistré.

## 6. Sauvegardes et exports
- **Version 394 :** fin des tests ; drapeau de test retiré ; bornes Azure de nouveau invisibles (vérifié en Play).
- **Version 396 :** ajout des 4 archives `*_AvantEtape4`.
- **Export :** 130 fichiers.
  - 126 sont présents dans Studio, et **126 sur 126 ont des empreintes identiques** ;
  - aucun script actif n'est oublié ;
  - 4 fichiers sont **historiques** : versions de l'étape 3 gardées à leur ancien emplacement, puisque rien n'est supprimé. Voir [INDEX](../../Scripts/INDEX.md).
- **Graphify n'a pas été mis à jour** : il le sera après la finalisation complète d'Azure Network (D-48).
