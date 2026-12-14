---
type: game-design
statut: valide
maj: 2026-12-14
source: décisions D-42 à D-47 du propriétaire (09/12/2026, 17 h 56) ; concept validé [[Azure Network - Concept (proposition)]] ; règles détaillées rédigées par Claude le 09/12/2026 (points marqués « à valider » dans le plan)
tags: [grand-casino, game-design, zone/salon-saphir, zone/aile-prestige, azure-network, statut/valide]
---

# Azure Network — Référence de conception

Retour : [[Salon Saphir]] · Plan : [[Azure Network - Plan de réalisation]] · Références : [[Références visuelles - Azure Network]] · Historique : [[Azure Network - Concept (proposition)]]

> [!success] Statut
> - **Concept validé** le 09/12/2026 : décisions AN-1 à AN-10 selon les recommandations, et précisions du propriétaire (D-42, D-43).
> - **AN-11** (défi quotidien) : prévu **plus tard**, hors première version.
> - **Programmation en cours,** selon le [[Azure Network - Plan de réalisation|plan de réalisation]]. Étapes 0 à 5 faites ; dernier compte rendu : [[Azure Network - Étapes 4 et 5 (intégration au moteur)]]. Le jeu est branché sur le moteur commun mais **pas encore jouable** : sans interface (étape 7) et invisible tant que le statut reste `a_programmer`.
> - **Plan de réalisation et décisions PR-1 à PR-10 validés** le 09/12/2026 à 18 h 11, avec 7 précisions du propriétaire (D-46).
> - **Étapes 0, 1 et 2 réalisées** le 09/12/2026 : voir [[Azure Network - Jalon 1 (étapes 0 à 2)]].

## 1. Cadre fixé par le propriétaire

- Jeu **original, stratégique, profond et rejouable**.
- **Exclusivement solo**, **sans pari**, sans hasard dans les gains.
- **Récompenses uniques** inchangées : 11 100 Crédits et 2 950 XP au total, versés une seule fois.
- **Moteur commun de l'Aile Prestige** conservé : accès, sessions, étoiles, paiements uniques, records, classement, anti-triche.
- Le décor du Salon Saphir est validé : **on n'y touche pas**.

## 2. Le jeu en une phrase

Le joueur, ingénieur de la citadelle Saphir, **construit un réseau d'énergie** sur une table holographique. Il doit alimenter **exactement** chaque phare, avec un **matériel limité**, et chercher le réseau **le plus économe**.

## 3. Le plateau

- **Grille** de points d'ancrage : 5×5 (Normal), 6×6 (Avancé), 7×7 (Expert et Hyper).
- **Coordonnées affichées** : colonnes A à G, lignes 1 à 7 (par exemple C4). Elles servent aux bilans, aux tests et aux comptes rendus.
- Chaque point porte **au plus un élément**.

| Élément | Paramètre affiché | Rôle et règle |
|---|---|---|
| **Générateur d'azur** | Production **P** (2 à 6) | Source. Il émet de l'énergie et n'en reçoit jamais. Il peut garder une **réserve** : il n'est pas obligé de tout émettre |
| **Phare** | Demande **D** (1 à 4) | Destination. Il reçoit et ne renvoie rien (il est **terminal**) |
| **Relais de cristal** | Ports **k** (2, 3 ou 4) | Jonction. Il reçoit et redistribue. Au plus k conduits branchés |
| **Nœud instable** *(Expert, Hyper)* | Débit max **K** | Relais fragile : il surchauffe si l'énergie qui le traverse dépasse K |
| **Échangeur** *(Avancé et plus)* | — | Case de croisement. **Un** conduit horizontal et **un** conduit vertical peuvent s'y croiser sans se mélanger. Ce n'est pas un nœud : on ne s'y branche pas |
| **Faille** | — | Obstacle. Aucun conduit ne la traverse |

## 4. Les conduits

### 4.1 Pose
- Un conduit relie **deux nœuds alignés** (générateur, phare, relais ou nœud instable), à l'horizontale ou à la verticale.
- Entre ses deux bouts, il ne traverse que des **points vides** ou un **échangeur**. Il s'arrête sur le premier élément rencontré : il ne passe jamais « à travers » un nœud.
- **Un seul conduit** entre deux mêmes nœuds. Pour transporter plus, on le passe en double.
- Deux conduits ne peuvent **ni se superposer ni se croiser**, sauf sur un échangeur.
- Liaisons interdites : générateur–générateur et phare–phare.
- Un nœud ne peut pas avoir plus de conduits que ses ports (4 pour un générateur ou un phare, k pour un relais).
- La pose est **refusée immédiatement** si une de ces règles n'est pas respectée. Le conduit fantôme devient rouge et un court message explique pourquoi.

### 4.2 Jauge (capacité)
- **Simple** : transporte **1** unité.
- **Double** : transporte **2** unités.
- Un conduit transporte **toujours sa jauge complète** quand sa source peut la fournir. On ne peut pas « régler » un conduit à moitié. C'est ce qui rend possibles les **surcharges**.

### 4.3 Sens du flux
- Un conduit qui touche un **générateur** part toujours du générateur.
- Un conduit qui touche un **phare** arrive toujours au phare.
- Entre deux relais (ou nœuds instables), le sens est celui du **tracé** (du premier nœud choisi vers le second). On peut l'**inverser** à tout moment. ✅ validé (PR-1).
- Le sens est toujours visible : des **chevrons lumineux** défilent le long du conduit dans le sens du flux.

### 4.4 Coût en matériel
- **Longueur L** : nombre de cases entre les deux bouts (1 à 6).
- **Coût = L × jauge**, en segments. Un double de 3 cases coûte 6 segments.
- Chaque carte fournit un **budget** de segments. C'est un **plafond strict** : une pose qui dépasserait le budget est refusée. ✅ validé (PR-9).
- La jauge « Matériel 14 / 18 » est affichée en permanence.

### 4.5 Pertes *(Expert et Hyper)*
- Un conduit d'au moins **4 cases** perd **1 unité** en route : il prélève sa jauge complète à sa source, mais en livre une de moins. ✅ validé (PR-4).
- Un double long livre donc 1. Un simple long ne livre **rien** : il est signalé comme « conduit inutile ».
- Pour éviter les pertes, on coupe les longues lignes avec des relais. Mais chaque relais consomme des ports : c'est un arbitrage.

## 5. Circulation et conservation de l'énergie

### 5.1 Lois du réseau
1. **Rien ne se crée en route.** Seuls les générateurs produisent.
2. **Conservation aux relais :** un relais (ou nœud instable) **ne stocke ni ne jette** d'énergie. Dans un réseau valide, ce qui entre ressort exactement. ✅ validé (PR-3).
3. **Énergie émise = énergie livrée + pertes.** La part perdue est toujours visible.
4. **Pas de boucle.** Un circuit fermé (A → B → C → A) est signalé et empêche l'activation.

### 5.2 Bifurcations et jonctions
- **Bifurcation :** un générateur ou un relais alimente plusieurs conduits sortants. Par exemple, un relais qui reçoit 3 peut envoyer un double vers un phare et un simple vers un autre relais.
- **Jonction :** un relais ou un phare reçoit plusieurs conduits entrants, qui s'additionnent. Par exemple, deux générateurs de 1 qui alimentent un phare de 2.
- Un relais peut à la fois réunir et répartir, dans la limite de ses ports.

### 5.3 Calcul (identique sur le client et le serveur)
Le calcul est **déterministe**. Il est fait par une seule règle partagée (`AzureNetworkLogique`), après chaque modification et jamais à chaque image.
1. Ordonner les nœuds de l'amont vers l'aval (tri topologique, puis ordre fixe des coordonnées en cas d'égalité).
2. Pour chaque nœud, calculer l'**énergie disponible** : P pour un générateur, la somme des arrivées pour un relais.
3. Calculer la **demande sortante** : la somme des jauges des conduits sortants.
4. Si la disponible couvre la demande, chaque conduit sortant reçoit sa jauge.
5. Sinon, le nœud sert ses conduits dans l'ordre **Nord, Est, Sud, Ouest**. Chacun reçoit ce qui reste, jusqu'à sa jauge. Les conduits servis partiellement sont « sous-alimentés ». ✅ validé (PR-3).
6. **Arrivée d'un conduit** = énergie reçue au départ − perte (minimum 0).

### 5.4 États affichés en temps réel
**Code commun :**
- **azur** = correct ;
- **ambre** et symbole ▽ = **pas assez** ;
- **rouge** et symbole △ = **trop** ;
- les **chiffres** sont toujours présents, pour une lecture sans les couleurs.

| Élément | Correct | Pas assez (ambre ▽) | Trop (rouge △) |
|---|---|---|---|
| Phare | Reçoit **D** : allumé, anneau complet ✓ | **Sous-alimenté** : anneau partiel, « 2/3 » | **Surcharge** : « 4/3 », pulsation rouge |
| Générateur | Émet ≤ P, réserve affichée | — | **Surrégime** : émet plus que P |
| Relais | Entrées = sorties ✓ | **Déficit** : « −1 », sorties sous-alimentées | **Fuite** : « +1 », énergie perdue |
| Nœud instable | Débit ≤ K | — | **Surchauffe** : débit > K |
| Conduit | Plein, chevrons réguliers | **Sous-alimenté** : chevrons hachés | — · **Perte** : faisceau qui pâlit, étincelles et « −1 » |

- Un **panneau de diagnostic** liste les problèmes, par exemple « Phare C2 : 2/3 · Relais E4 : fuite +1 ». Toucher une ligne centre la vue sur l'élément.
- Avant chaque pose, le **conduit fantôme** montre son coût et l'effet qu'il aura.

### 5.5 Réseau valide
L'activation est acceptée seulement si :
1. chaque phare reçoit **exactement** sa demande ;
2. aucun générateur n'est en surrégime ;
3. chaque relais et chaque nœud instable est **équilibré** ;
4. aucun nœud instable ne surchauffe ;
5. il n'y a aucune boucle ;
6. les ports, les croisements et le budget sont respectés (déjà garanti à la pose).

Le **serveur est seul juge**. Il refait tout le calcul et ne fait jamais confiance au client.

### 5.6 Cohérence : conservation, capacité et priorité N-E-S-O (vérifiée le 09/12/2026)
Le propriétaire a demandé de vérifier que ces trois règles ne se contredisent jamais et qu'aucun relais ne crée d'énergie.
1. **Un nœud ne distribue jamais plus que son disponible.**
   - Chaque conduit sortant reçoit `min(jauge, reste)`, puis le reste diminue d'autant.
   - Le total distribué est donc toujours inférieur ou égal au disponible : la production pour un générateur, la somme des arrivées pour un relais.
2. **La capacité est respectée.** Un conduit ne reçoit jamais plus que sa jauge (1 ou 2). Il ne livre jamais plus que ce qu'il a reçu : l'arrivée vaut ce qui a été reçu moins la perte, et jamais moins de 0.
3. **La priorité N-E-S-O ne joue qu'en cas de manque.** Elle choisit **quels** conduits sont servis d'abord ; elle ne change **pas la quantité** totale.
   - Dans un réseau valide, chaque relais est équilibré. Tous les conduits sont donc pleins, et la priorité n'intervient jamais.
   - Elle sert seulement à afficher, de façon prévisible, un réseau encore faux.
4. **Bilan exact :** énergie émise par les générateurs = énergie livrée aux phares + pertes + fuites.
   - Une fuite est l'énergie entrée dans un relais et non redistribuée, toujours ≥ 0.
   - Rien d'autre n'existe : l'énergie ne peut pas apparaître.
5. **Les boucles sont interdites.** Sans cette règle, quatre relais en carré, reliés en double, seraient tous « équilibrés » (2 entrent, 2 sortent) avec une énergie venue de nulle part.
   - Le calcul les détecte (tri amont → aval) et leur attribue 0.
   - Le réseau est déclaré invalide.
6. **Valide ⇔ contraintes locales exactes et aucune boucle.** Le solveur repose sur cette équivalence. Elle a été vérifiée sur 400 réseaux aléatoires, puis sur 254 cartes comparées à l'énumération complète : 0 écart.

## 6. Solutions et optimum

- Une carte a **plusieurs réseaux valides**.
- Le **minimum de matériel** est calculé par le solveur du serveur, à la génération.
- **Toute solution valide qui atteint le minimum est optimale** et acceptée comme telle. Le serveur ne compare **jamais** à une solution enregistrée : il compare seulement le coût (D-43).
- La solution et le minimum ne sont **jamais envoyés** au client pendant la partie. Le minimum est révélé dans le bilan.

## 7. Les quatre difficultés

| | NORMAL | AVANCÉ | EXPERT | HYPER |
|---|---|---|---|---|
| Grille | 5×5 | 6×6 | 7×7 | 7×7 |
| Générateurs | 1 | 2 | 2 à 3 | 3 |
| Phares | 2 à 3 | 3 à 4 | 4 à 6 | 5 à 6 (+1 possible par avarie) |
| Relais | 0 à 1 | 1 à 2 | 2 à 3 | 3 |
| Échangeurs | — | 1 à 2 | 1 à 2 | 2 |
| Pertes, nœuds instables | — | — | ✔ | ✔ |
| Marge de budget (au-dessus du minimum) | ≈ +50 % | ≈ +25 % | ≈ +10 % | ≈ +15 % |
| Chrono | Non | Non | Compté pour le score | **Limite** (≈ 12 min, à régler) |
| Durée visée | 2 à 3 min | 4 à 5 min | 6 à 8 min | 8 à 12 min |

Les valeurs marquées ≈ sont des points de départ. Elles seront réglées pendant l'équilibrage (plan, étape 11).

## 7 bis. Progression des difficultés (D-58, 14/12/2026) ✅

**Règle validée** (permanente) :
- Normal accessible immédiatement ; Avancé après une victoire en Normal ; Expert après une victoire en Avancé ; Hyper après une victoire en Expert.
- Une seule victoire suffit, quels que soient le score et le temps. **Victoire** = partie réussie et validée par le serveur (`res.termine` et `res.valide`). Abandon, défaite, expiration du chronomètre : aucun déblocage.
- Les difficultés débloquées le restent définitivement ; elles se rejouent librement.
- Interface : les quatre difficultés visibles dès le début, cadenas élégant et condition de déblocage sur les verrouillées, animation au déblocage.
- Sécurité : contrôle côté serveur au lancement d'une partie ; une requête manipulée ne peut pas lancer une difficulté verrouillée.
- Économie inchangée : 5 étoiles, 11 100 Crédits et 2 950 XP au total, versés une seule fois ; les étoiles restent indépendantes du déblocage.

~~⚠️ **Mise en œuvre en attente** : elle demande de petites retouches du moteur commun (serveur et client) à présenter et valider d'abord.~~ ✅ **Programmée le 14/12/2026** (accord D-59, version 421) : module partagé `ProgressionDifficultes`, `C.PROGRESSION` dans `AzureNetworkConfig` ; lettre du losange : S = réseau optimal, A = +1, B = +2 ou +3, C = au-delà, « - » si abandon ou défaite. Plan : compte rendu du 14/12/2026 et [[Azure Network - Point de reprise]].

💡 **Généralisation aux autres jeux de l'Aile : à étudier**, non décidée (voir [[Idées - Index]]).
## 8. Le mode Hyper : réseau évolutif en 3 phases (AN-2)

### 8.1 Principe
- **Même carte** pendant les 3 phases.
- **Phase 1 :** construction libre, dans le budget.
- **Phases 2 et 3 :** une **avarie** modifie la carte. Le joueur garde son réseau et dispose d'un **nombre limité de modifications** pour le réparer.

### 8.2 Avaries annoncées (D-43 : anticipation, pas hasard)
- **Dès le début de la partie**, un **bulletin d'avaries** indique pour les phases 2 et 3 :
  - le type d'avarie ;
  - l'élément ou la zone touchés ;
  - l'effet exact.
- Toucher une avarie **met en évidence la zone menacée** sur la table et montre l'état futur, par exemple « Phare F2 : 2 → 3 ».
- **Types prévus** pour la première version :

| Avarie | Effet |
|---|---|
| Faille | Un passage devient infranchissable. Le conduit qui y passe est coupé, et son matériel est rendu |
| Demande accrue | La demande d'un phare augmente de 1 |
| Générateur affaibli | La production d'un générateur baisse de 1 ou 2 |
| Nouveau phare | Un phare s'allume sur un point annoncé. Un conduit qui passe par ce point est coupé |

### 8.3 Modifications autorisées
- **Quota par phase :** 3 modifications (réglable après les simulations). ✅ validé (PR-5).
- **Référence :** le réseau de **début de phase**, tel qu'il est **après** l'avarie. Un conduit coupé par l'avarie ne coûte donc rien.
- **Définition précise** (09/12/2026), programmée dans `AzureNetworkLogique.Difference` et testée :

| Changement d'un conduit par rapport au début de phase | Modifications |
|---|---|
| **Ajout** d'un conduit (simple ou double, dans n'importe quel sens) | 1 |
| **Suppression** d'un conduit | 1 |
| **Changement de jauge** (simple ↔ double) | 1 |
| **Inversion du sens** (seulement entre deux relais) | 1 |
| Changement de jauge **et** inversion du même conduit | 2 |
| Retirer puis reposer un conduit **identique** | 0 |
| Retirer puis reposer en double un conduit simple | 1 (c'est un changement de jauge) |
| Annuler une action | Rend la modification |

- Le décompte est une **différence** entre deux états, pas une somme d'actions. On peut donc essayer librement, et toujours revenir au réseau de début de phase sans rien perdre.

### 8.4 Victoire toujours possible (D-43)
- **À la génération :** le serveur ne garde une carte Hyper que s'il existe un **plan complet** (réseaux des phases 1, 2 et 3). Ce plan doit respecter les quotas et le budget, et **atteindre le minimum de matériel à chaque phase**.
- **À chaque activation** (phases 1 et 2) : un **contrôle de viabilité** vérifie qu'il reste une suite gagnante depuis le réseau du joueur, dans les quotas.
  - Si ce n'est pas le cas, l'activation est **refusée** avec un message comme : « Ce réseau ne pourra pas absorber l'avarie de la phase 3 ».
  - **Aucune solution n'est révélée.**
- **Conséquence :** le réseau de début de chaque phase est toujours viable, et on peut toujours y revenir. Le joueur ne peut donc **jamais être bloqué**. Seul le chrono peut faire échouer la partie.
- **Pour que l'anticipation compte**, la génération exige au moins un piège : un réseau de phase 1 **valide mais condamné**, ou **optimal mais sans suite optimale**. Ce piège guette le joueur qui ne lit pas le bulletin.

### 8.5 Réalisation (étape 3, 10/12/2026)
Modules `Avaries` et `Partie`, sous `ServerScriptService.AilePrestigeJeux.AzureNetwork` depuis l'étape 4. Détails et mesures : [[Azure Network - Jalon 1 bis (étape 3)]].
- **Transposition :** à chaque avarie, un conduit est gardé (même jauge, même sens) si le lien entre les mêmes extrémités existe encore ; sinon, il est coupé **sans coût**.
- **Avaries choisies pour compter :** la faille et le nouveau phare visent les cases traversées par les réseaux optimaux ; le générateur affaibli vise un générateur réellement utilisé.
  - Chaque avarie doit rendre invalide **tout** réseau optimal de la phase précédente.
  - Sur les plans générés, chaque transition demande de 1 à 3 modifications.
- **Budget par phase :** minimum de la phase + 15 % (au moins +1), annoncé dans le bulletin. Validé (JH-1, D-49).
- **Contrôle de viabilité :** recherche exacte « à distance limitée » (3 modifications) avec le même décompte que `Difference`. Il prend 2,7 ms au pire.
  - Un résultat « incertain » (limite de calcul atteinte) n'a jamais été observé.
- **Vérification de secours (JH-3, D-49, réalisée à l'étape 4) :** si le contrôle principal ne conclut pas :
  1. on vérifie si le réseau est à au plus 3 modifications du **plan** de la phase suivante (réponse sûre quand c'est « oui ») ;
  2. sinon, on refait le contrôle avec des limites 10 fois plus grandes ;
  3. si rien ne conclut, l'activation est **refusée** (`non_confirme`), sans refus compté ni pénalité. Le joueur continue.

  Le chrono n'avance pas pendant la vérification : sa durée est rendue. **Un réseau non confirmé n'est jamais validé automatiquement.**
- **Codes de carte :** version 2 du générateur (`AN2-…`) depuis le 10/12/2026.

## 9. Génération, reproductibilité, équité

### 9.1 Reproductibilité (D-43)
- Une carte est entièrement définie par : **version du générateur + difficulté + graine**.
- Seule source de hasard : `Random.new(graine)`.
  - Pas d'horloge.
  - Pas de parcours `pairs` dont l'ordre varie : on parcourt des listes triées.
- **Code de carte** affiché dans le bilan, par exemple `AN1-E-00A3F2C9` (version 1, Expert, graine). La passerelle de test Studio recrée exactement la même carte, avec le même minimum.
- Ce code ne permet pas de tricher : le joueur ne choisit jamais sa carte (le serveur la tire au hasard, de façon équitable entre joueurs, dans une réserve).

### 9.2 Méthode de génération (programmée le 09/12/2026, étape 2)
1. **Croissance du réseau témoin.**
   - Les générateurs sont placés en premier, répartis sur la grille.
   - Le réseau pousse ensuite branche par branche. Chaque nouvelle branche est droite et ne croise rien, sauf sur un échangeur créé à cet endroit. Elle porte un relais ou un phare à son bout.
   - Chaque conduit transporte au plus 2.
   - La carte est donc **toujours soluble**.
2. **Jonctions :** un phare reçoit un second conduit d'un autre nœud aligné. C'est ce qui donne les phares de 3 ou 4.
3. **Éléments ajoutés autour du témoin :**
   - relais **leurres**, alignés avec d'autres nœuds : ce sont des chemins concurrents ;
   - **échangeurs** posés sur une branche, avec un relais de part et d'autre, ce qui crée une vraie ligne concurrente ;
   - **failles**, jamais sur le témoin.
4. **Valeurs déduites du témoin :**
   - demandes des phares ;
   - production des générateurs, plus une réserve de 0 à 2 ;
   - ports des relais : ceux utilisés, plus une marge ;
   - débit maximal des nœuds instables.
5. **Solveur exact** (recherche avec élagage) : il calcule le minimum. Le budget est alors fixé : minimum × (1 + marge), et au moins minimum + 1. Le solveur énumère ensuite tous les réseaux valides dans ce budget.
6. **Filtres de qualité :**
   - un nombre minimal de réseaux valides (2, 3, 4, 4 selon la difficulté) ;
   - au moins un **piège**, c'est-à-dire un réseau valide non optimal (Expert, Hyper) ;
   - au plus 6 solutions optimales (Expert, Hyper) ;
   - un relais réellement utilisé (Avancé et plus) ;
   - le nombre d'échangeurs prévu ;
   - la **bande de complexité** (voir 9.3).
7. **Limites déterministes :** au plus 80 essais par graine et 400 000 nœuds pour le solveur, jamais une durée.
8. **Cartes à pertes nécessaires** (J1-1, 10/12/2026) :
   - pour environ 25 % des cartes Expert et Hyper produites, le témoin reçoit une longue branche double (4 à 6 cases) qui ne livre que 1 ;
   - la carte n'est gardée que si **toutes** ses solutions optimales utilisent une perte ;
   - le tirage est compensé (29 % des graines en Expert, 35 % en Hyper), car ces cartes échouent plus souvent.
9. **Anti-répétition par signature** et **réserve pré-générée** en tâche de fond. C'est le même principe que Ruby Prism ; il sera installé à l'étape 4.

### 9.3 Équité des classements (D-43)
- Le score de matériel est mesuré par rapport au **minimum de la carte jouée**, pas en valeur absolue.
- **Indice de complexité** = liens possibles + unités à livrer.
  - Seules les cartes comprises entre le 10e et le 90e centile de leur difficulté sont gardées : Normal 8 à 11, Avancé 13 à 19, Expert 21 à 29, Hyper 24 à 31 (campagne du 09/12/2026).
  - Chaque carte porte un `facteurTemps` de 0,85 à 1,15, qui ajuste le temps de référence du bonus de temps. À valider au jalon 1 (J1-3).
- Tout est calculé par le serveur ; le client n'envoie que des intentions.
- **Limites de débit** et durée maximale de session (moteur commun).
- « Recommencer » remet à zéro **la même carte**. Abandonner ne rapporte rien.

## 10. Score, étoiles, records

### 10.1 Score ⚠️ barème à régler par simulation (AN-7, PR-6)
- **Base :** 1 000 (Normal), 1 500 (Avancé), 2 200 (Expert), 3 000 (Hyper).
- **Matériel :** 1 500 − 250 × écart au minimum, au moins 0.
  - L'écart est mesuré en segments.
  - En Hyper, c'est la somme des écarts des 3 phases.
- **Temps** (Expert et Hyper seulement, AN-5) : jusqu'à 1 000 points.
  - Expert : 1 000 × (1 − temps / temps de référence), au moins 0.
  - Hyper : proportionnel au temps restant.
- Le bonus « sans annulation » de la proposition est **retiré** : il découragerait l'expérimentation, qui est au cœur du jeu.
- **Restent réglables** après les simulations et les essais réels (précision du propriétaire, D-46) : le barème complet, la limite de temps du mode Hyper (12 min au départ) et le quota de modifications. Ce seront des paramètres de `AzureNetworkConfig`, jamais des valeurs écrites dans le code.

### 10.2 Étoiles (montants inchangés, AN-8)

| Étoile | Condition | Crédits / XP |
|---|---|---|
| 1 | Rétablir un réseau Normal ou plus | 500 / 200 |
| 2 | Rétablir un réseau Avancé ou plus | 1 000 / 300 |
| 3 | Rétablir un réseau Expert ou Hyper | 1 800 / 500 |
| 4 | Expert avec le **matériel minimal exact**, ou Hyper avec **un écart total d'au plus 1** (AN-3). Texte en jeu : « Matériel minimal : exact en Expert, écart d'au plus 1 en Hyper » | 3 000 / 750 |
| 5 | Réussir les **3 phases** d'un réseau Hyper dans le temps imparti. Texte en jeu : « Hyper : rétablir les trois phases dans le temps imparti » | 4 800 / 1 200 |

- **Une partie non terminée** (abandon, déconnexion, temps dépassé) rapporte 0 Crédit et aucune étoile, **sans pénalité**.
- **Partie non validée :** une réussite plus rapide que 0,15 s par action + 1 s, ou avec plus de 60 intentions malformées, ne rapporte ni étoile, ni record, ni solution (seuils provisoires, J2-4).
- **Records par difficulté :** meilleur score, meilleur temps, plus petit écart de matériel, nombre de réussites (programmés à l'étape 4).
- **Classement mondial :** meilleur score (`AilePrestige_AzureNetwork_v1`, moteur commun).

## 11. Bilan de fin de partie (D-43)
- **Temps.**
- **Matériel utilisé**, **minimum possible** et écart. En Hyper, une ligne par phase.
- **Score détaillé :** base, matériel et temps.
- **Étoiles :** les étoiles obtenues, celles gagnées pendant cette partie mises en valeur, avec les Crédits et l'XP versés par le moteur commun.
- **Record personnel** de la difficulté, avec la mention « Nouveau record » le cas échéant.
- **Code de carte.**
- Boutons **Rejouer**, **Changer de difficulté**, **Quitter**.
- *Option :* « Voir un réseau optimal » après la partie. ✅ validé (PR-7).
  - **Seulement après la clôture définitive** de la session : score calculé, étoiles et record enregistrés, session fermée. Ensuite, plus aucune intention n'est acceptée (précision du propriétaire, D-46).
  - **Impossible à exploiter :**
    - une carte n'est jamais rejouable ;
    - le serveur tire la graine ;
    - « Rejouer » donne une nouvelle carte ;
    - la signature empêche de revoir la même carte.

## 12. Interface 3D et confort (D-43, D-44)
Voir aussi [[Références visuelles - Azure Network]].

### 12.1 La table holographique de l'Observatoire
- **Monde 3D local,** construit chez le joueur seul et détruit à la fin, comme la table de Sapphire Tactics (AN-9).
- **Plateau :** marbre nuit, filets d'or et grille d'or fine. Légère vitre bleutée « holographique ». Socles octogonaux sous les éléments.
- **Générateurs :** piliers-turbines bleus inspirés des générateurs Nord et Sud du pavillon, avec un halo à la source.
- **Relais :** cristaux taillés.
- **Phares :** lanternes qui s'ouvrent et s'illuminent une fois alimentées.
- **Conduits :** faisceaux à chevrons défilants. Un brin pour le simple, deux brins pour le double. Le chiffre est affiché au milieu.
- **Alertes :**
  - surcharge : pulsation rouge ;
  - sous-alimentation : anneau ambre partiel ;
  - perte : faisceau qui pâlit et étincelles.
- **Moments forts :** activation (onde azur sur tout le réseau), avarie (fissure de la faille, conduit coupé), réussite (les phares s'élèvent, carillon).

### 12.2 Écran
- **Haut :** phares allumés « 4/5 », jauge de matériel, chrono (selon la difficulté), bulletin d'avaries et jetons de modifications (Hyper).
- **Côté :** fiche de l'élément choisi et panneau de diagnostic.
- **Bas :** Annuler, Recommencer, **ACTIVER LE RÉSEAU**, Règles, Pause.
- Thème Saphir (bleu nuit, azur, or), dans le style de `InterfaceLuxe`.

### 12.3 Commandes

| | PC | Téléphone | Manette |
|---|---|---|---|
| Poser un conduit | Cliquer un nœud puis un nœud aligné, ou glisser | Toucher puis toucher, ou glisser | Curseur aimanté sur la grille, A puis A |
| Simple → double → retirer | Clic sur le conduit | Toucher le conduit | X sur le conduit |
| Inverser le sens (relais–relais) | Clic droit | Appui long | Y |
| Annuler | Ctrl+Z ou bouton | Bouton | B |
| Caméra | Molette (zoom), Q / E (pivot de 90°) | Pincer, boutons de pivot | LB / RB, gâchettes |
| Activer | Bouton | Bouton | Maintenir Start |

- **Zones de toucher larges :** au moins 48 pixels par point, aimantées. Le cadrage s'adapte automatiquement à l'écran du téléphone.
- **Lisible sans les couleurs :** chiffres, symboles ▽ et △, anneaux partiels.
- **Fluidité :**
  - animations portées par le moteur (faisceaux qui défilent) ;
  - calcul seulement après une modification ;
  - pas de vraies lumières ou très peu (limite d'environ 64) ;
  - nombre de pièces limité.

### 12.4 Ergonomie et compréhension (étape 7 bis, D-62, 14/12/2026) ✅
- **Sélection :** toute la tour (socle, fût, cristal, badge) répond, avec une tolérance de 14 px (22 au toucher) ; si deux tours se recouvrent, celle de devant gagne.
- **Badges de rôle** (modèles 3D inchangés) : générateur = hexagone or avec **éclair**, « disponible / production » ; relais = losange saphir, losanges des **ports** utilisés, « k à envoyer » ; nœud instable = losange doré ; phare = rond azur avec **anneau reçu / demande**. Étiquette d'état (manque, trop, ports, surchauffe, équilibré) avec couleur **et** symbole.
- **Fiches :** rôle en une phrase, **coordonnées** (« Colonne X, rangée Y »), production engagée / disponible, ports, cause du problème (selon le niveau d'aide).
- **Connexions :** destinations compatibles cerclées ; aperçu avec coût (cases × capacité), capacité, conséquences « après la pose » ; simple ou double ; **glissement** souris et doigt en plus du clic ; au toucher, carte de pose et confirmation (Poser ≥ 44 points) ; glissement relâché ailleurs = rien n'est posé, avec la raison.
- **Aides** (réglage dans la légende : **Auto** par défaut, Toujours, Réduites ; aucun effet sur score, étoiles, récompenses ni progression ; aucune ne donne la solution) :

| Aide (Auto) | Normal | Avancé | Expert | Hyper |
|---|---|---|---|---|
| Destinations compatibles en surbrillance | ✓ | ✓ | ✓ | ✓ |
| Coût, capacité, aperçu | complet | complet | matériel | matériel |
| Légende (touche L) | ouverte | repliée | repliée | repliée |
| État du réseau | phrases | phrases | symboles | — (diagnostic) |
| Cause du problème | ✓ | ✓ | — | — |
| Bilan d'énergie | ✓ | ✓ | ✓ | — |
| Conseils contextuels, rappel après 60 s | ✓ | — | — | — |
| Diagnostic complet (F), « Voir » localise | ✓ | ✓ | ✓ | ✓ |

- **Bilan d'énergie :** livrée / attendue, manque, surplus, perdue en route, bloquée dans les relais, non envoyée, surrégime, produite ; la somme retombe toujours sur la production ; pas de bilan en cas de boucle.
- **Vue énergie** (touche V, facultative) : décor estompé, il reste conduits et nombres. **Phrase guidée** lors de la première partie Normal. **Son discret** à la sélection, propre à chaque rôle.
- **Panneaux :** ils ne couvrent pas les tours (état du réseau réduit puis replié, légende à droite ou repliée), restent repliables, et le joueur peut toujours les rouvrir.
- **Commandes inchangées :** Tab, clic droit, LB, RB, Y ; nouvelles touches clavier L et V seulement.

### 12.5 Tutoriel interactif et règles (étape 8, D-64, 14/12/2026) ✅
- **Accueil** à la première ouverture de la borne (tant que le champ existant `Tuto` est faux) : « Jouer directement », « Commencer le tutoriel », « Toutes les règles ». Le tutoriel reste accessible depuis le menu (bouton TUTORIEL, touche T). Durée visée 1 à 3 minutes, sans chronomètre.
- **Six étapes sur le vrai plateau 3D** (cartes 5 × 5 propres au tutoriel, vérifiées avec les vraies règles) :

| Étape | Exercice | Message mis en avant |
|---|---|---|
| 1 Les trois rôles | Choisir le générateur C2, le relais C4, le phare B2 | Source, transport, destination |
| 2 Poser un conduit | C2 → A2 (2 cases) | Un générateur peut conserver de l'énergie inutilisée |
| 3 Simple ou double | Le phare demande 2 : passer le conduit en double | Le coût dépend de la longueur et de la capacité (2 cases × 2 = 4) |
| 4 Relais | Alimenter 3 phares par le relais C4 | Toute énergie reçue par un relais doit être redistribuée ; tous les relais ne sont pas obligatoires (E2 facultatif) |
| 5 Diagnostiquer | Réseau à 11 / 12 qui ne marche pas : diagnostic, retirer C4 → E4, reconnecter | Retirer un conduit permet de récupérer le matériel |
| 6 Votre premier réseau | 3 phares, budget 18, deux solutions au coût minimal 13 (marge 38 %) ; activer | Chaque phare doit recevoir exactement sa demande |

- **Guidage :** main fantôme animée vers la tour, le conduit ou le bouton attendu ; objectifs cochés automatiquement ; erreurs volontaires commentées (faits et règle, jamais la solution) ; bouton **Indice** à l'étape 6 ; commandes inutiles masquées selon l'étape ; compteurs du haut propres à chaque exercice.
- **Contrôle :** Recommencer (R), Passer l'étape (P), Quitter le tutoriel (Q, ouvre une pause : Continuer, Recommencer, Passer, Indice, Quitter) ; transitions courtes avec un garde-fou de 1,5 s : un passage d'étape ne peut jamais bloquer.
- **Finale :** vague lumineuse sur les conduits, bandeau « RÉSEAU RÉTABLI » qui s'ouvre avec un reflet, trois notes, paillettes dorées ; boutons Toutes les règles, Revoir le tutoriel, Jouer.
- **Aucune récompense :** le réseau du tutoriel est simulé côté client, sans session serveur : ni Crédits, ni XP, ni étoile, ni record, ni classement, ni déblocage. Seul le champ existant `Tuto` est mis à vrai (option A).
- **Règles complètes** : panneau à droite (touche H, ligne « Toutes les règles » de la légende, boutons du tutoriel) : objectif, éléments, conduits, circulation, mécaniques avancées.
- **Présentations des mécaniques avancées** à leur première apparition dans la session (échangeurs, pertes d'énergie, nœuds instables, avaries) : en Normal et Avancé, petite carte (Compris, Toutes les règles) qui s'efface à la première action ; en Expert et Hyper, bandeau discret de 8 s qui n'arrête ni le jeu ni le chronomètre.
- ⚠️ « Jouer directement » ramène au menu (démarrage direct = modification du client commun, présentée). Rejouer une étape précise : reporté.

## 13. Hors première version
- **AN-11, défi quotidien :** même carte pour tous, grâce à la graine du jour. La génération par graine le rend facile à ajouter plus tard.
- **Épreuve du Cœur de Saphir :** une phase « network » y est envisagée. Non programmée (D-21, D-41).
