---
type: game-design
statut: propose
maj: 2026-12-17
source: simulations B0 (Tests/Table de bluff/B0/simulation_bluff.py, 6 000 parties par cas, graine fixe) ; dossier § 05
tags: [grand-casino, game-design, systeme/cartes, equilibrage, statut/propose]
---

# B0-05 — Équilibrage, profondeur et propositions

Retour : [[Table de bluff - B0 (dossier de conception)]].

> [!warning] Mise à jour du 17/12/2026 — recommandation écartée, chiffres d'historique
> - La recommandation « deux valeurs proposées + départage » (V2b) est **écartée** : elle peut forcer un bluff. Le propriétaire a confirmé « les huit valeurs librement annonçables, sans bluff forcé » (D-96, D-99).
> - Elle reste **archivée comme comparaison historique** (variante F). Aucune nouvelle simulation n'est prévue.
> - Ces simulations utilisent le décideur fixe, remplacé par le décideur tournant (D-97) : leurs chiffres **ne se comparent pas** à ceux de B1 et B1 bis.
>
> Détail : [[B1-01 Réconciliation B0 et B1]], § 5. Résultats du Mac : [[Table de bluff - B1 et B1 bis (simulations)]].

> [!caution] Nature des chiffres
> **Simulations**, pas des parties réelles. Les joueurs sont des profils programmés (§ 1). Les durées sont **modélisées** (temps de réflexion tirés au hasard, délais d'animation estimés), pas chronométrées. Les règles ne sont **pas modifiées** : les variantes sont des propositions à valider.
> Scripts et données : `Tests/Table de bluff/B0/` (`simulation_bluff.py`, `resultats/equilibrage.json`, tableaux `resultats/*.md`).

## 1. Profils simulés

| Profil | Comportement |
|---|---|
| Débutant | Bluffe peu (15 %), défie peu (20 %), remarque une fois sur deux qu'une valeur est impossible |
| Aléatoire | Bluffe et défie à pile ou face (« clic au hasard ») |
| Prudent | Bluffe peu, compte les cartes, ne défie que si le bluff paraît probable à plus de 60 % |
| Agressif | Bluffe 35 %, défie 60 %, compte les cartes |
| Bluffeur régulier | Bluffe 70 %, choisit des valeurs plausibles |
| Observateur adaptatif | Compte les cartes, mesure les habitudes de chaque adversaire (bluff et défi) et s'y adapte |
| Stratégie théorique | Bluffe et défie 1 fois sur 3 (hypothèse du dossier) |
| Expert | Équilibre exact selon le nombre de joueurs + comptage des cartes |
| Équilibre ajusté | Équilibre selon le nombre de joueurs, sans comptage |

## 2. Résultats avec les règles du dossier (V0 : 32 cartes, 5 en main, 3 tours)

| Mesure | 2 joueurs | 3 joueurs | 4 joueurs |
|---|---|---|---|
| Égalités en tête | 23,6 % | 30,1 % | 35,4 % |
| Scores 0–0 (ou meilleur total 0) | 2,0 % | ≈ 0 % | ≈ 0 % |
| Durée modélisée (sans l'attente) | 111 s (95–127) | 158 s | 205 s |
| Durée « entente » (décisions instantanées) | 59 s | 80 s | 100 s |
| Équité des places (part de victoires) | 50,0 / 50,0 | 34,6 / 33,3 / 32,1 | 25,5 / 24,3 / 24,6 / 25,6 |

Part de victoires dans des tables aux profils tirés au hasard (part équitable : 50 / 33,3 / 25 %) :

| Profil | 2 j | 3 j | 4 j |
|---|---|---|---|
| Observateur adaptatif | **58,8 %** | **42,4 %** | **37,6 %** |
| Agressif | 49,7 % | 37,2 % | 27,8 % |
| **Aléatoire** | **49,3 %** | **35,7 %** | **27,1 %** |
| Expert | 50,7 % | 33,9 % | 25,9 % |
| Stratégie théorique (1/3) | 47,4 % | 31,9 % | 23,4 % |
| Débutant | 50,4 % | 28,1 % | 19,0 % |
| Prudent | 46,8 % | 24,6 % | 15,3 % |

### Ce que cela montre

1. **Lire ses adversaires paie.** L'observateur gagne nettement plus que sa part (+9 à +13 points).
2. **L'inquiétude du propriétaire est en partie fondée.** Le clic au hasard fait **aussi bien ou mieux** que la moyenne, que l'expert et que la stratégie 1/3. Le jeu récompense l'adaptation, mais ne punit pas assez le hasard.
3. **Les égalités sont trop fréquentes** (une partie sur trois à 4 joueurs) : elles diluent la victoire et les séries.
4. **Aucune place n'est avantagée** (écarts < 2 points, dans le bruit statistique).

## 3. L'hypothèse des 33 %

Calcul exact (`theorie()` du simulateur ; vérifié par les duels simulés) :

| Joueurs | Prise de risque | Bluff d'équilibre | Défi d'équilibre |
|---|---|---|---|
| 2 | non | **33,3 %** | **33,3 %** |
| 3 | non | 25,0 % | 40,0 % |
| 4 | non | 20,0 % | 42,9 % |
| 2 | oui (−1 au perdant d'un défi) | 40,0 % | 20,0 % |
| 4 | oui | 44,4 % | 27,3 % |

- **À 2 joueurs, l'hypothèse est juste** : bluffer et défier 1 fois sur 3. L'auteur gagne alors en moyenne +1/3 de point d'écart par annonce.
- **À 3 et 4 joueurs, elle est fausse.** Un défi réussi ne prend des points qu'à l'auteur, alors que la victoire se joue contre plusieurs adversaires. Il faut moins bluffer (20 à 25 %) et défier plus (40 à 43 %).
- **Pourquoi le hasard résiste** : à 2 joueurs, jouer à 50/50 donne en moyenne +0,25 point d'écart à l'auteur au lieu de +0,33. L'écart est trop petit pour être visible sur 3 annonces par joueur. Le jeu « pile ou face » pur ne sépare pas assez les bons joueurs des autres.

Duels à 2 joueurs (extraits, ligne contre colonne) : l'observateur bat le bluffeur 74,3 %, le prudent 73,3 %, le hasard 59,8 % ; le hasard bat le bluffeur 61,3 % et le prudent 53,8 %. Ces relations « pierre-feuille-ciseaux » sont saines : **aucun profil fixe ne domine tous les autres**.

## 4. Variantes étudiées (propositions, aucune appliquée)

| Variante | Égalités 2/3/4 j | Aléatoire 2/3/4 j | Observateur 2/3/4 j | Expert seul contre 3 aléatoires (équitable 25 %) |
|---|---|---|---|---|
| V0 · dossier (32 cartes) | 23,6 / 30,1 / 35,4 % | 49,3 / 35,7 / 27,1 | 58,8 / 42,4 / 37,6 | 26,6 % |
| V0b · 52 cartes | 23,2 / 31,0 / 34,5 % | 49,0 / 36,1 / 27,1 | 57,2 / 44,4 / 35,7 | 26,0 % |
| V1 · scores publics seulement en fin de partie | 23,7 / 31,5 / 34,6 % | 48,1 / 35,2 / 25,5 | 56,7 / 43,7 / 37,6 | 28,8 % |
| V2 · une valeur imposée par le croupier | 18,0 / 26,3 / 29,6 % | 49,9 / 31,0 / 21,6 | 68,1 / 50,4 / 45,3 | 52,3 % |
| **V2b · deux valeurs proposées** | 20,5 / 28,7 / 33,1 % | 48,5 / 31,3 / 21,7 | 55,5 / 42,6 / 39,1 | 43,8 % |
| **V2b + départage** | **13,0 / 8,5 / 7,3 %** | **47,6 / 29,8 / 21,1** | 58,2 / 46,6 / 42,0 | 46,6 % |
| V3 · dossier + départage | 17,3 / 13,4 / 13,4 % | 51,9 / 36,7 / 26,9 | 58,5 / 45,4 / 39,3 | 32,2 % |
| V4 · 24 cartes | 22,9 / 30,1 / 34,3 % | 49,5 / 35,3 / 26,8 | 58,1 / 43,0 / 37,1 | 28,6 % |
| V6 · prise de risque | 19,9 / 28,1 / 31,7 % | 46,7 / 34,6 / 28,3 | 57,4 / 38,4 / 27,3 | 23,7 % |
| V7 · valeur imposée + risque | 14,0 / 20,5 / 26,2 % | 52,3 / 33,6 / 25,1 | 67,3 / 45,7 / 41,5 | 21,1 % |

Définitions :

- **V2 · valeur imposée** : à chaque annonce, le croupier désigne la valeur à annoncer ; l'auteur dit vrai s'il la possède, sinon il est obligé de bluffer. Le comptage des cartes devient décisif, mais l'auteur perd presque tout choix et les débutants s'effondrent.
- **V2b · deux valeurs proposées** 💡 : le croupier propose **deux valeurs consécutives** (par exemple « Dame ou Roi ») ; l'auteur annonce l'une des deux, avec la carte de son choix. On garde le choix de l'auteur, on donne une **information exploitable** (qui peut tenir ces valeurs ?), et le comptage récompense l'attention.
- **Départage** 💡 : en cas d'égalité de points, gagne celui qui a réussi le plus de défis, puis celui qui a subi le moins de bluffs démasqués. Égalité restante : victoire partagée (règle du dossier).
- **Prise de risque** : un défi perdu coûte 1 point. Rend le jeu plus dur pour les débutants et aplatit l'avantage des bons joueurs à 4 : **non recommandé seul**.

## 5. Synthèse : la combinaison recommandée pour les essais de B1

**V2b + départage**, avec le paquet de 32 cartes et les 3 tours du dossier :

| Effet | V0 (dossier) | V2b + départage |
|---|---|---|
| Égalités à 2 / 3 / 4 joueurs | 23,6 / 30,1 / 35,4 % | **13,0 / 8,5 / 7,3 %** |
| Clic au hasard à 4 joueurs | 27,1 % (au-dessus de sa part) | **21,1 %** (en dessous) |
| Clic au hasard contre 3 Experts | 21,4 % | **8,3 %** |
| Expert seul contre 3 joueurs au hasard | 26,6 % | **46,6 %** |
| Observateur à 4 joueurs | 37,6 % | 42,0 % |
| Débutant à 4 joueurs | 19,0 % | 12,2 % ⚠️ |
| Durée | inchangée | inchangée (+1 à 3 s) |
| Équité des places | ✅ | ✅ (24,3 à 25,4 % à 4) |

- ✅ Le hasard devient nettement moins efficace que la réflexion, **sans supprimer** la psychologie (l'observateur reste le meilleur).
- ✅ Les égalités baissent de moitié à 2 joueurs et de quatre cinquièmes à 4.
- ⚠️ **Le débutant perd davantage.** Parades proposées : aide contextuelle (« Il reste 1 Roi inconnu ») et parties d'entraînement (voir [[B0-08 Social et immersion]]) ; titre de progression qui récompense la participation, pas seulement la victoire.
- ⚠️ C'est un **changement de règle** par rapport au dossier : il demande l'accord du propriétaire (décision D-B1 de [[B0-12 Décisions à prendre]]).

## 6. Autres points étudiés

| Question | Constat | Proposition |
|---|---|---|
| Lecture des adversaires | Elle paie (+9 à +13 points) | Montrer l'historique public des annonces et des défis (situation 12 des maquettes) |
| Mémoire | Le comptage seul ne paie pas en V0 (expert ≈ moyenne), il paie en V2b | V2b ; aide de comptage facultative pour les débutants |
| Information pour décider | En V0, le suivant ne sait presque rien de la main de l'auteur | V2b donne une information utile sans la révéler |
| Prise de risque | Pas de coût à défier en V0 | Garder sans pénalité (V6 non recommandé) |
| Retour au score | 3 annonces par joueur : un défi réussi au dernier tour peut tout changer | Garder les 3 tours ; scores publics à chaque fin de tour (sauf à 2, voir C8) |
| Différences 2 / 3 / 4 joueurs | Équilibres différents (§ 3) | Aide de la règle : « à plusieurs, on défie plus souvent » |
| Égalités et 0–0 | Fréquentes en V0 ; 0–0 à 2 % à 2 joueurs | Départage ; aucun crédit si le meilleur total est 0 (C6) |
| Stratégie dominante | Aucune trouvée parmi les 9 profils | Surveiller en essais réels |
| Comportements répétitifs | Les profils fixes sont exploités par l'observateur | Bon signe : la variété est récompensée |
| Équité des places | Respectée dans toutes les variantes | Ordre de départ tiré au hasard à chaque partie (sans effet sur les gains) |
| Rejouabilité après des dizaines de parties | Valeurs proposées et mains différentes ; adversaires humains changeants | Statistiques personnelles (taux de bluffs réussis, défis réussis), titres de maîtrise |
| Durée idéale | 2 à 3,5 min par partie | Garder 3 tours ; V5 (4 tours à 2 joueurs, 143 s) n'apporte presque rien |

## 7. Limites

- Profils programmés : de vrais joueurs mentent, hésitent et se lisent autrement. Les essais réels du lot B7 trancheront.
- Le modèle de durée n'inclut ni la latence ni les animations réelles du croupier.
- Les variantes V2b et départage n'ont été testées qu'en simulation.
