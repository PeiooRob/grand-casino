---
type: game-design
statut: en-cours
maj: 2026-12-09
source: SapphireTacticsConfig lu dans Studio le 09/12/2026 ; notes de conception et de reprise du 01/12/2026 ; cahier des charges du propriétaire
tags: [grand-casino, game-design, zone/salon-saphir, zone/aile-prestige, statut/en-cours, statut/verifie]
---

# Sapphire Tactics

Retour : [[Salon Saphir]] · Reprise : [[Sapphire Tactics - Point de reprise]].

> Jeu de **stratégie tactique au tour par tour**, **solo contre une IA**, dans la **Salle du Conseil** du Salon Saphir. **Aucun hasard** : ni dans les dégâts, ni dans les gains. ✅

Le cahier des charges complet a été fourni par le propriétaire le 01/12/2026, avec 3 images de référence. Il fixe : plateau 7×7, 4 unités, mécaniques, 5 objectifs, 5 environnements, 4 niveaux d'IA, 5 étoiles, direction artistique, interface, tutoriel, records, intégration, préparation de l'épreuve, sécurité, tests obligatoires, archives, sauvegarde sans publication. ⚠️ Le texte intégral de ce cahier des charges n'est **pas** conservé dans le dépôt.

## Plateau et tours ✅

- Plateau **7 × 7** :
  - x de 1 à 7, de gauche à droite ;
  - y = 1 : ligne du joueur ; y = 7 : ligne de l'IA.
- **Le joueur commence.** Un tour = le tour du joueur, puis celui de l'IA.
- Chaque unité a **1 déplacement et 1 action** par tour, dans l'ordre choisi.
- **Déplacements :**
  - orthogonaux ;
  - les alliés sont traversables ;
  - les ennemis bloquent, sauf pour l'Éclaireur.
- **Limites de temps :**
  - tour du joueur : **150 s**, puis fin automatique ;
  - **3 fins d'office d'affilée** = défaite ;
  - durée maximale de **35 min** = égalité.
- **Blocages :**
  - un camp sans action possible passe son tour automatiquement ;
  - 2 tours complets sans action des deux camps = égalité.

## Les 4 unités (valeurs finales) ✅

| Unité | PV | Attaque | Mouvement | Portée | Passif | Capacité (recharge) |
|---|---|---|---|---|---|---|
| **Gardien** | 120 | 28 | 1 | 1 | *Protection* : alliés adjacents −20 % de dégâts | *Égide royale* (3) : bouclier de 30 sur lui et ses alliés au contact (8 cases) jusqu'à son prochain tour |
| **Lancier** | 90 | 32 | 2 | 1 à 2 en ligne droite | Frappe en ligne | *Charge repoussante* (3) : 28 dégâts et recul d'une case ; **+16** si la cible heurte un obstacle ou une unité |
| **Mage** | 65 | 30 | 2 | 2 à 3, avec ligne de vue, jamais au contact | *Distance* | *Nova de saphir* (3) : **22** dégâts à chaque ennemi dans une **croix de 5 cases** (centre à 3 cases au plus, en vue) |
| **Éclaireur** | 85 | 28 | 3 | 1 | *Agile* : ignore les terrains difficiles, traverse les unités, **+50 %** contre une cible isolée, capture immédiate, zones comptées double | *Bond de l'ombre* (2) : saut jusqu'à 3 cases sur une case libre |

**Modificateurs :**
- encerclement +15 % ;
- embuscade de l'Éclaireur +50 % ;
- protection du Gardien −20 %.

## Terrains ✅

| Symbole | Terrain | Effet |
|---|---|---|
| `.` | Dalle | Aucun effet |
| `#` | Obstacle | Infranchissable, bloque la vue |
| `~` | Vide | Infranchissable, ne bloque pas la vue |
| `^` | Hauteur | Entrer coûte 2 ; +25 % de dégâts infligés depuis cette case |
| `*` | Couvert | −25 % de dégâts reçus à distance (2 cases ou plus) |
| `+` | Case énergétique | Au début du tour : recharge −1 et +10 PV |
| `o` | Zone protectrice | −30 % de dégâts reçus |
| `=` | Glace | Entrer coûte 2 |

Les dégâts sont arrondis, absorbés d'abord par le bouclier, avec un minimum de 1.

## Objectifs ✅

| Objectif | Règle |
|---|---|
| Élimination | Éliminer toutes les unités adverses |
| Cristal ennemi | Capturer le cristal adverse : l'Éclaireur le prend aussitôt, les autres doivent tenir jusqu'au tour suivant. Éliminer l'armée adverse fait aussi gagner |
| Cible prioritaire | Éliminer le Commandant ennemi (couronne dorée) avant la limite. À la limite : **défaite** |
| Défense | L'autel porte **3 sceaux**. Une unité ennemie qui finit son tour dessus en brise un. Il faut garder au moins un sceau jusqu'à la fin du tour limite |
| Zones | À la fin de chaque tour : +1 point par zone occupée (2 pour l'Éclaireur). Le premier à atteindre l'objectif gagne |

## Environnements ✅

| Environnement | Ambiance |
|---|---|
| Citadelle de glace | La glace ralentit ; l'Éclaireur y court librement |
| Îles suspendues | Le vide coupe les chemins, laisse passer la magie et les regards |
| Forteresse royale | Remparts en hauteur, tours de garde, zones protectrices |
| Temple ancien | Piliers, autels d'énergie, estrades sacrées |
| Vallée des cristaux | Cristaux géants qui coupent la vue, bosquets pour se couvrir |

## Les 10 scénarios ✅

| # | Id | Nom | Objectif | Limite de tours |
|---|---|---|---|---|
| 1 | cour | La Cour d'honneur | élimination | 16 |
| 2 | remparts | Les Remparts | priorité | 12 |
| 3 | lac | Le Lac gelé | cristal | 16 |
| 4 | glaciers | Les Glaciers | zones | 12 |
| 5 | autel | L'Autel du Temple | défense (3 sceaux) | 7 |
| 6 | colonnades | Les Colonnades | élimination | 16 |
| 7 | faille | La Faille de cristal | zones | 12 |
| 8 | prismes | Le Jardin des prismes | cristal | 16 |
| 9 | ponts | Les Ponts suspendus | élimination | 16 |
| 10 | archipel | L'Archipel | priorité | 12 |

**« Remparts » modifié en dernier** (01/12/2026), car le joueur gagnait tout :
- carte `#.....#` / `..#.#..` / `..^o^..` / `.*...*.` / `..+.+..` / `.......` / `.......` ;
- le Commandant IA est un Gardien en (4, 7).

**Simulation du 09/12/2026** ✅ :
- **Méthode :** IA contre IA, 4 parties par case. Le « joueur » est joué par l'IA de niveau 2 ou 3. Budget de 0,35 s (le niveau HYPER réel, avec 2,5 s, est plus fort).
- **Résultats** (victoires joueur / IA / égalités) :

| Scénario | Joueur N2 contre NORMAL / AVANCÉ / EXPERT / HYPER | Joueur N3 contre NORMAL / AVANCÉ / EXPERT / HYPER |
|---|---|---|
| Remparts (priorité) | 4/0/0 · 2/2/0 · 2/2/0 · 2/2/0 | 4/0/0 · 2/2/0 · 0/4/0 · 0/4/0 |
| Archipel (priorité) | 4/0/0 · 1/3/0 · 0/4/0 · 1/3/0 | 4/0/0 · 3/1/0 · 4/0/0 · 0/4/0 |
| Cour d'honneur (élimination) | 4/0/0 · 2/0/2 · 1/1/2 · 1/2/1 | 4/0/0 · 3/1/0 · 0/0/4 · 0/0/4 |

- **Conclusion :** « Remparts » n'est plus gagné à tous les coups. La difficulté monte avec le niveau, comme dans l'autre scénario « priorité ». Aucune retouche n'a été faite.
- ⚠️ Les échantillons sont petits (4 parties) : ce sont des tendances. À confirmer par de vrais joueurs.

## IA (serveur, `SapphireTacticsIA`) ✅

L'IA joue avec **exactement les mêmes règles et informations** que le joueur. Aucune triche.

| Niveau | Bruit | Erreur | Poids de la menace | Faisceau | Agir puis bouger | Comportement |
|---|---|---|---|---|---|---|
| NORMAL | 30 | 28 % | 0 | 1 | non | Glouton, parfois maladroit |
| AVANCÉ | 6 | 0 | 0,35 | 1 | non | Exploite le terrain, protège ses blessés |
| EXPERT | 0 | 0 | 0,8 | 3 | oui | Anticipe et coordonne |
| HYPER | 0 | 0 | 1 | 6 | oui | Recherche en faisceau, vision à long terme |

- **Budget de réflexion :** 2,5 s, étalé.
- Les actions de l'IA sont jouées **une par une**, avec 1,15 s d'animation chacune.

## Score, étoiles, records ✅

- **Score d'une victoire :** base (1 000 / 1 500 / 2 200 / 3 000 selon la difficulté) + 150 par survivant + 300 × % de PV restants + 100 par tour gagné sous la référence.
- **Sinon :** 40 par ennemi éliminé.

| Étoile | Condition | Récompense |
|---|---|---|
| 1 | Gagner en Normal ou plus | 500 Cr / 200 XP |
| 2 | Gagner en Avancé ou plus | 1 000 / 300 |
| 3 | Gagner en Expert ou Hyper | 1 800 / 500 |
| 4 | Expert ou Hyper sans perdre d'unité | 3 000 / 750 |
| 5 | Hyper dans le nombre de tours de référence | 4 800 / 1 200 |

- **Total :** **11 100 Crédits**, versés une seule fois (vérifié en test).
- **Records :** par difficulté. Records globaux : parties, victoires, défaites, égalités, série, série maximale, victoires sans perte, difficulté maximale, meilleurs tours par scénario.

## Client 3D ✅

- **Monde local :** la Salle du Conseil, une table stratégique royale et un plateau en marbre blanc et saphir. Il est construit à **(−213, 760, 206)**, visible du joueur seul, et détruit en fin de partie.
- **Figurines :** deux armées reconnaissables **sans les couleurs** :
  - **Saphir** : socle rond, cimiers à plumet ;
  - **Obsidienne** : socle carré posé en losange, casques à cornes.
- **Commandes :** souris, tactile, manette, clavier. Interface 1920 × 1080 mise à l'échelle.
- **Écrans :**
  - bandeau d'objectif, tour, chrono, fiche d'unité, prévisions de dégâts, journal ;
  - écran **PAUSE** (reprendre, règles, abandonner avec confirmation), qui remplace le bouton QUITTER générique.
- **Tutoriel interactif :** 8 étapes, local, sans récompense.

## Sécurité ✅

- Le serveur est le **seul juge** : déplacements, attaques, dégâts, recharges, victoire, score, étoiles.
- Le client envoie des intentions numérotées : `{ k = "pret" | "deplacer" | "attaquer" | "capacite" | "fin", u, x, y, n }`.
- Les actions invalides sont refusées et **comptées comme anomalies**.

## État

Le jeu est **actif** dans le registre. Les tests réels sont passés : voir [[Registre des tests]]. Les finitions sont en cours : voir [[Sapphire Tactics - Point de reprise]].
