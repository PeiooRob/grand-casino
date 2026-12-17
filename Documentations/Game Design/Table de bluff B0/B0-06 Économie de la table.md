---
type: game-design
statut: propose
maj: 2026-12-17
source: simulations B0 (Tests/Table de bluff/B0/simulation_economie.py, 400 sessions par case) ; EconomieConfig (copie Scripts/, index du 16/12/2026) ; dossier § 08 ; [[Économie V2]]
tags: [grand-casino, game-design, economie, systeme/cartes, statut/propose]
---

# B0-06 — Économie de la table de bluff

Retour : [[Table de bluff - B0 (dossier de conception)]] · [[Économie V2]].

> [!warning] Mise à jour du 17/12/2026 — montants non tranchés
> - Seul le **cadre** des récompenses est validé (D-86 : Économie V2 inchangée, principes des cas limites, résultat en quatre étapes). **Les montants ne le sont pas**, ni la règle « au seul vainqueur », encore provisoire.
> - Les options de cette note (150 × joueurs, 10 XP par annonce, durée minimale payante) sont dépassées par les études du Mac, **sans décision définitive** : grille 150/340/600 préférée (arbitrage 7), protections contre les ententes (arbitrage 3).
> - L'étude du Mac écarte la durée minimale payante : elle rend l'attente rentable.
> - La partie économique du Mac contient un défaut non corrigé (K-64).
>
> Détail : [[B1-03 Arbitrages avant B2 et défauts des simulations]].

> [!caution] Nature des chiffres
> **Simulations** de sessions, avec les vraies règles de rendement de `EconomieConfig` (tranches 100 / 50 / 25 / 10 %, fenêtre de 60 min, plafond de sécurité 9 000) et les durées modélisées de [[B0-05 Équilibrage et profondeur]]. **Aucun paramètre de l'économie V2 n'est modifié.** Les montants ci-dessous sont des options à choisir (C5).

## 1. Cadre fixé (rappel)

- **Aucune mise, aucune perte de crédits liée au résultat, aucun transfert entre joueurs, aucun avantage payant** (D-01, D-81).
- Crédits de départ : **1 000** (inchangé). Catégorie de gains existante : `cartes`, **100 à 600** par partie.
- Dossier § 08 : crédits **au vainqueur seul** ; ex æquo : **une** récompense divisée ; participation = au moins 1 tour personnel complet (une annonce résolue) ; XP partielle si le dernier adversaire part (2 tours complets).
- Rendement décroissant et plafond de sécurité : déjà actifs, ils s'appliquent à la table (préfixe `arcade:`).

## 2. Options de récompense étudiées

| Option | Vainqueur à 2 / 3 / 4 joueurs | Idée |
|---|---|---|
| E1 · fixe | 300 / 300 / 300 | Simple, mais les tables pleines rapportent moitié moins par heure |
| **E2 · 150 × nombre de joueurs** 💡 | 300 / 450 / 600 | Compense la durée plus longue et la victoire plus rare à 4 |
| E3 · 100 × joueurs + 100 | 300 / 400 / 500 | Compromis |

XP communes aux trois options (hypothèses de la simulation) :

- vainqueur : crédits × 0,2 (règle actuelle `XP_PAR_CREDIT`) ;
- **chaque participant : 10 XP par annonce résolue** (30 XP par partie), même sans victoire — à verser par un chemin qui ne demande pas de crédits (voir [[B0-01 Audit technique]], § 3) ;
- bonus existants : temps actif (15 XP / 5 min, 180 / h au plus), première victoire du jour (50 XP).

## 3. Gains simulés par session (joueur moyen = part équitable des victoires)

Option **E2** (les tableaux E1 et E3 sont dans `resultats/economie.md`) :

| Profil | Joueurs | 15 min | 30 min | 1 h | 2 h | XP en 1 h | Niveau atteint en 2 h (depuis 1) |
|---|---|---|---|---|---|---|---|
| Moyen | 2 | 884 | 2 008 | 4 066 | 8 241 | 1 853 | 15 |
| Moyen | 3 | 734 | 1 530 | 2 989 | 5 856 | 1 428 | 12 |
| Moyen | 4 | 586 | 1 149 | 2 386 | 4 745 | 1 187 | 11 |
| Fort (observateur) | 2 | 1 066 | 2 240 | 4 715 | 9 443 | 1 983 | 15 |
| Fort (observateur) | 4 | 920 | 1 812 | 3 531 | 7 086 | 1 416 | 12 |
| Débutant | 2 | 891 | 2 018 | 4 070 | 8 335 | 1 854 | 15 |
| Débutant | 4 | 462 | 926 | 1 820 | 3 734 | 1 072 | 10 |

Comparaison en 1 h (joueur moyen) : E1 4 084 / 2 051 / 1 196 ; **E2 4 066 / 2 989 / 2 386** ; E3 4 022 / 2 657 / 1 975.

### Lecture

- **Par rapport aux objectifs horaires de l'économie V2** (Débutant 2 000–3 000, Occasionnel 3 000–4 000, Régulier 4 000–5 000, Expérimenté 5 000–6 500, Expert 6 500–8 000) :
  - à 2 joueurs, la table rapporte comme un jeu « Régulier » ;
  - à 3 et 4, entre « Débutant » et « Occasionnel » ;
  - un très bon joueur ne dépasse pas ≈ 4 700 / h : **la table ne devient pas la meilleure source du casino**.
- **E2 réduit l'écart entre petites et grandes tables** (rapport 1,7 au lieu de 3,4 avec E1). Elle évite que les joueurs fuient les tables à 4, qui sont les plus sociales.
- **Les débutants progressent** : niveau 10 à 15 en 2 h, grâce à l'XP de participation.
- **Le rendement décroissant ne s'active presque jamais** pour un joueur normal (< 6 000 / h), sauf entente (§ 4).
- **Aile Prestige** : ses récompenses sont des sources **distinctes** (étoiles, épreuves finales), solo, et ne sont pas touchées. La table reste une source **répétable**, soumise au rendement : elle ne concurrence pas l'Aile.

## 4. Ententes entre amis (1 h, décisions instantanées, victoires alternées)

| Option | Joueurs | Sans parade | Avec durée minimale payante |
|---|---|---|---|
| E2 | 2 | 53 parties, **7 021** versés | 36 parties, **5 308** |
| E2 | 4 | 33 parties, 4 902 | 22 parties, 3 315 |
| E1 | 2 | 6 958 | 5 296 |

- Sans parade, deux amis qui s'arrangent gagnent **≈ 1,7 fois** un joueur honnête à 2.
- **Parade proposée 💡 : durée minimale payante** — une partie terminée en moins de 90 s à 2 joueurs (+30 s par joueur supplémentaire) donne l'XP, mais **pas de crédits**. Gain de l'entente ramené à ≈ 1,3 fois.
- Le rendement décroissant et le plafond de sécurité (9 000 / h) bornent le pire cas.
- Autres parades à décider (C7) : série comptée seulement contre des adversaires différents ; statistiques de classement limitées à N parties par jour contre le même adversaire.

## 5. Égalités, séries, classements, maîtrise

| Sujet | Dossier | Proposition 💡 |
|---|---|---|
| Égalité en tête | Une récompense divisée à parts égales | Garder ; avec le départage (V2b), elle devient rare (7 à 13 %) |
| Reste de la division | Non précisé | Arrondi au crédit supérieur (≤ 1 crédit de différence) |
| Meilleur total à 0 | Cas à trancher | **Aucun crédit**, XP de participation seulement |
| Perdants | Rien | XP de participation (10 par annonce résolue) |
| Joueur parti avant la fin | Rien | Rien ; ses annonces restantes jouées par le croupier |
| Série | 1re place seule ; ex æquo garde son compteur | Garder ; série comptée seulement si au moins un adversaire diffère des 3 dernières parties |
| Classements | — | « Victoires au bluff (semaine) », « Défis réussis », « Meilleure série » ; jamais de classement en crédits gagnés au bluff |
| Maîtrise | — | Titres : « Visage de marbre » (25 bluffs réussis), « Œil de lynx » (25 défis réussis), « Maître du salon » (100 victoires). Cosmétiques, sans gain de jeu |
| Limite de gains | Rendement V2 | Suffisante ; pas de limite propre à la table |

## 6. Effets de victoire (cosmétiques)

- Achetables **en crédits** (dépense utile : environ 5 000 à 25 000 selon l'effet) **ou en Robux**, **sans tirage au sort** : l'effet acheté est connu à l'avance.
- Purement visuels : aucun effet sur le score, la vitesse ou les récompenses.
- Rien n'est créé ni mis en vente sans décision du propriétaire.

## 7. À mesurer en lot B5 (gains simulés, profils isolés)

- Durées réelles à 2, 3 et 4 joueurs ; gains par minute ; part de parties sous la durée minimale ; effet du départage ; nombre de versements par partie (toujours ≤ 1 par joueur).
