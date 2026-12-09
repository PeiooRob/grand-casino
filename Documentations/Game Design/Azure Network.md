---
type: game-design
statut: valide
maj: 2026-12-09
source: décisions D-42 à D-45 du propriétaire (09/12/2026, 17 h 56) ; concept validé [[Azure Network - Concept (proposition)]] ; règles détaillées rédigées par Claude le 09/12/2026 (points marqués « à valider » dans le plan)
tags: [grand-casino, game-design, zone/salon-saphir, zone/aile-prestige, azure-network, statut/valide]
---

# Azure Network — Référence de conception

Retour : [[Salon Saphir]] · Plan : [[Azure Network - Plan de réalisation]] · Références : [[Références visuelles - Azure Network]] · Historique : [[Azure Network - Concept (proposition)]]

> [!success] Statut
> - **Concept validé** le 09/12/2026 : décisions AN-1 à AN-10 selon les recommandations, et précisions du propriétaire (D-42, D-43).
> - **AN-11** (défi quotidien) : prévu **plus tard**, hors première version.
> - **Rien n'est programmé.** La programmation commence seulement après validation du [[Azure Network - Plan de réalisation|plan de réalisation]] (D-45).
> - Les règles détaillées des sections 3 à 6 sont **rédigées par Claude**. Les choix qui n'ont pas encore été tranchés sont repérés par « ⚠️ à valider » et listés dans le plan (PR-1 à PR-10).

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
- Entre deux relais (ou nœuds instables), le sens est celui du **tracé** (du premier nœud choisi vers le second). On peut l'**inverser** à tout moment. ⚠️ à valider (PR-1).
- Le sens est toujours visible : des **chevrons lumineux** défilent le long du conduit dans le sens du flux.

### 4.4 Coût en matériel
- **Longueur L** : nombre de cases entre les deux bouts (1 à 6).
- **Coût = L × jauge**, en segments. Un double de 3 cases coûte 6 segments.
- Chaque carte fournit un **budget** de segments. C'est un **plafond strict** : une pose qui dépasserait le budget est refusée. ⚠️ à valider (PR-9).
- La jauge « Matériel 14 / 18 » est affichée en permanence.

### 4.5 Pertes *(Expert et Hyper)*
- Un conduit d'au moins **4 cases** perd **1 unité** en route : il prélève sa jauge complète à sa source, mais en livre une de moins. ⚠️ à valider (PR-4).
- Un double long livre donc 1. Un simple long ne livre **rien** : il est signalé comme « conduit inutile ».
- Pour éviter les pertes, on coupe les longues lignes avec des relais. Mais chaque relais consomme des ports : c'est un arbitrage.

## 5. Circulation et conservation de l'énergie

### 5.1 Lois du réseau
1. **Rien ne se crée en route.** Seuls les générateurs produisent.
2. **Conservation aux relais :** un relais (ou nœud instable) **ne stocke ni ne jette** d'énergie. Dans un réseau valide, ce qui entre ressort exactement. ⚠️ à valider (PR-3).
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
5. Sinon, le nœud sert ses conduits dans l'ordre **Nord, Est, Sud, Ouest**. Chacun reçoit ce qui reste, jusqu'à sa jauge. Les conduits servis partiellement sont « sous-alimentés ». ⚠️ à valider (PR-3).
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
- **Quota par phase :** 3 modifications (à régler). ⚠️ à valider (PR-5).
- **Une modification** = un conduit qui diffère du réseau de début de phase (tel qu'il est **après** l'avarie : un conduit coupé par l'avarie ne coûte rien) : ajouté, retiré, jauge changée ou sens inversé.
- Le décompte est une **différence**, pas une somme d'actions. Annuler une action rend la modification, et l'on peut toujours revenir au réseau de début de phase.

### 8.4 Victoire toujours possible (D-43)
- **À la génération :** le serveur ne garde une carte Hyper que s'il existe un **plan complet** (réseaux des phases 1, 2 et 3). Ce plan doit respecter les quotas et le budget, et **atteindre le minimum de matériel à chaque phase**.
- **À chaque activation** (phases 1 et 2) : un **contrôle de viabilité** vérifie qu'il reste une suite gagnante depuis le réseau du joueur, dans les quotas.
  - Si ce n'est pas le cas, l'activation est **refusée** avec un message comme : « Ce réseau ne pourra pas absorber l'avarie de la phase 3 ».
  - **Aucune solution n'est révélée.**
- **Conséquence :** le réseau de début de chaque phase est toujours viable, et on peut toujours y revenir. Le joueur ne peut donc **jamais être bloqué**. Seul le chrono peut faire échouer la partie.
- **Pour que l'anticipation compte**, la génération exige au moins un réseau de phase 1 **optimal mais non viable** : un piège qu'un joueur qui ne lit pas le bulletin peut choisir.

## 9. Génération, reproductibilité, équité

### 9.1 Reproductibilité (D-43)
- Une carte est entièrement définie par : **version du générateur + difficulté + graine**.
- Seule source de hasard : `Random.new(graine)`.
  - Pas d'horloge.
  - Pas de parcours `pairs` dont l'ordre varie : on parcourt des listes triées.
- **Code de carte** affiché dans le bilan, par exemple `AN1-E-00A3F2C9` (version 1, Expert, graine). La passerelle de test Studio recrée exactement la même carte, avec le même minimum.
- Ce code ne permet pas de tricher : le joueur ne choisit jamais sa carte (le serveur la tire au hasard, de façon équitable entre joueurs, dans une réserve).

### 9.2 Méthode de génération
1. Placer les éléments selon le profil de la difficulté.
2. Construire un **réseau témoin** valide, puis fixer les demandes des phares à partir de ce réseau. La carte est donc **toujours soluble**.
3. **Solveur exact** (recherche avec élagage) : il calcule le minimum de matériel, compte les solutions optimales (jusqu'à un plafond) et mesure la **complexité**.
4. Budget = minimum × (1 + marge de la difficulté), arrondi.
5. **Filtres de qualité :** la carte est rejetée si :
   - sa complexité sort de la bande de la difficulté ;
   - un élément annoncé est inutile (par exemple, un échangeur qu'aucune solution optimale n'emprunte en Avancé) ;
   - une méthode gloutonne simple trouve l'optimum (en Expert et Hyper).
6. **Anti-répétition :** une signature empêche de revoir la même carte, comme dans Ruby Prism.
7. **Réserve pré-générée** en tâche de fond, pour un temps d'attente nul à l'ouverture (même principe que Ruby Prism).

### 9.3 Équité des classements (D-43)
- Le score de matériel est mesuré par rapport au **minimum de la carte jouée**, pas en valeur absolue.
- Les cartes d'une même difficulté sont tenues dans une **bande de complexité étroite**, ce qui garde un bonus de temps comparable.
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

### 10.2 Étoiles (montants inchangés, AN-8)

| Étoile | Condition | Crédits / XP |
|---|---|---|
| 1 | Rétablir un réseau Normal ou plus | 500 / 200 |
| 2 | Rétablir un réseau Avancé ou plus | 1 000 / 300 |
| 3 | Rétablir un réseau Expert ou Hyper | 1 800 / 500 |
| 4 | Expert avec le **matériel minimal exact**, ou Hyper avec **un écart total d'au plus 1** (AN-3) | 3 000 / 750 |
| 5 | Réussir les **3 phases** d'un réseau Hyper dans le temps imparti | 4 800 / 1 200 |

- **Une partie non terminée** (abandon, déconnexion, temps dépassé) rapporte 0 Crédit et aucune étoile, **sans pénalité**.
- **Records par difficulté :** meilleur score, meilleur temps, plus petit écart de matériel.
- **Classement mondial :** meilleur score (`AilePrestige_AzureNetwork_v1`, moteur commun).

## 11. Bilan de fin de partie (D-43)
- **Temps.**
- **Matériel utilisé**, **minimum possible** et écart. En Hyper, une ligne par phase.
- **Score détaillé :** base, matériel et temps.
- **Étoiles :** les étoiles obtenues, celles gagnées pendant cette partie mises en valeur, avec les Crédits et l'XP versés par le moteur commun.
- **Record personnel** de la difficulté, avec la mention « Nouveau record » le cas échéant.
- **Code de carte.**
- Boutons **Rejouer**, **Changer de difficulté**, **Quitter**.
- *Option :* « Voir un réseau optimal » après la partie. ⚠️ à valider (PR-7).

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

## 13. Hors première version
- **AN-11, défi quotidien :** même carte pour tous, grâce à la graine du jour. La génération par graine le rend facile à ajouter plus tard.
- **Épreuve du Cœur de Saphir :** une phase « network » y est envisagée. Non programmée (D-21, D-41).
