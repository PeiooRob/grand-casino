---
type: reference
statut: propose
maj: 2026-12-17
source: pages officielles Roblox lues le 16/12/2026 (liste § 1)
tags: [grand-casino, conformite, monetisation, statut/propose]
---

# B0-13 — Conformité aux règles officielles de Roblox

Retour : [[Table de bluff - B0 (dossier de conception)]].

> [!note] Mise à jour du 17/12/2026 — constats concordants avec le Mac
> - Le Mac a lu les mêmes pages et garde les mêmes incertitudes.
> - Décision prise depuis (D-94) : **aucune offre en Robux à la table ni dans les résultats** ; la conformité repose sur les mécaniques, jamais sur le vocabulaire. La ligne « effets de victoire en Robux » du § 3 ne vaut donc plus pour la table.
> - Un pré-examen de conformité du bluff est prévu dès B2, et un audit du casino complet avant publication (D-98).
>
> Détail : [[B1-01 Réconciliation B0 et B1]].

> [!caution] Portée
> Lecture des règles publiques **au 16/12/2026**, pas un avis juridique. Les règles de Roblox changent : à relire avant toute publication ([[Checklist avant publication]]).

## 1. Sources officielles consultées

| Source | Adresse | Lue |
|---|---|---|
| Roblox Community Standards | https://about.roblox.com/community-standards | ✅ |
| Content maturity labels (questionnaire de classement) | https://create.roblox.com/docs/production/promotion/content-ratings | ✅ |
| Paid random items | https://create.roblox.com/docs/production/monetization/paid-random-items | ✅ |
| Centre d'aide Roblox (page sur les jeux d'argent) | — | ❌ accès refusé (erreur 403), non lue |

## 2. Ce que disent les textes (citations)

- **Community Standards** : « we allow unplayable gambling content, such as references to gambling and related imagery » ; « However, we prohibit both simulated and actual gambling activities on the platform. » ; « No real money, Robux, or in-game items of value may be exchanged in connection with any gambling activities. »
- **Content maturity** : « Gambling is the practice of exchanging real world money, Robux, or in-game items of value for a game of chance. » On peut montrer « a casino or people playing cards that players cannot bet on or play ». « If your game includes gambling themes, you must answer yes to the first question in this category. » « Games with unplayable gambling content are only available to players that are at least 13 years old. » Exemples de contenu jouable interdit : « Games with betting, wagering, or casino-style mechanics », « Interactive slot machines ». Exemple de contenu non jouable : « Games with casinos or gambling settings ».
- **Paid random items** : les chances doivent être affichées en chiffres et totaliser 100 % ; il faut respecter `PolicyService` (`ArePaidRandomItemsRestricted`, `IsPaidItemTradingAllowed`).

## 3. Analyse pour la table de bluff

| Point | Constat | Risque |
|---|---|---|
| Échange de valeur | Aucune mise, aucune perte de crédits, aucun transfert entre joueurs, crédits non convertibles : la définition du jeu d'argent (échange de valeur contre un jeu de hasard) **n'est pas remplie** | Faible |
| Hasard | Les points dépendent des choix (dire vrai, bluffer, croire, défier), pas du tirage (D-01, C13) | Faible |
| « Simulated gambling » et « casino-style mechanics » | Termes **non définis précisément** ; un modérateur pourrait voir dans une table de cartes au casino une « mécanique de casino » | **Moyen** : à réduire par la présentation (§ 4) |
| Thème casino | Le jeu entier a un décor de casino : il faut répondre **oui** à la première question « gambling » du questionnaire → expérience réservée aux **13 ans et plus** | Certain — décision de publication du propriétaire |
| Incohérence des pages | Le tableau de maturité de la même page associe le contenu non jouable aux niveaux « Moderate / Restricted », alors que le texte dit « 13 ans et plus » | À relire au moment du questionnaire |
| Effets de victoire en Robux | Cosmétiques, **sans tirage au sort** : la règle des objets aléatoires payants ne s'applique pas | Faible |
| Classements | Ne jamais classer des crédits « gagnés au bluff » ; classer des victoires et des défis réussis | Faible |

## 4. Recommandations de présentation 💡

- Présenter la table comme un **jeu de cartes de déduction et de bluff**, sans pari.
- **Bannir** : jetons, pot, « mise », « miser », « tapis » au sens du poker, « all-in », « gains en jeu », sons de machine à sous.
- Le croupier distribue des **cartes**, jamais des jetons ; aucun jeton décoratif sur la table.
- Afficher sur le panneau : « Jeu de cartes · sans mise » (cohérent avec la signalétique existante « Jeux de cartes · sans mise · pour le plaisir »).
- Questionnaire de maturité : répondre honnêtement (thème casino) ; garder une copie des réponses.
- Pas de récompense en Robux ni d'objet de valeur échangeable lié au résultat.

## 5. Non vérifié

- Page du centre d'aide (403).
- Interprétation réelle par la modération : impossible à vérifier avant publication.
