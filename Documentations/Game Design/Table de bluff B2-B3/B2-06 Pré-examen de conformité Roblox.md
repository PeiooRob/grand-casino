---
type: reference
statut: propose
maj: 2026-12-18
source: pages officielles Roblox relues le 18/12/2026 (liste § 1) ; B0-13 Conformité Roblox (lecture du 16/12/2026) ; D-94, D-98, D-116 ; maquettes de B2
tags: [grand-casino, conformite, systeme/cartes, statut/propose]
---

# B2-06 — Pré-examen de conformité Roblox

Retour : [[Table de bluff - B2 et B3 (dossier commun)]] · lecture précédente : [[B0-13 Conformité Roblox]].

> [!caution] Portée
> - Pré-examen demandé par D-98 et D-120, « à partir des sources officielles disponibles ». C'est une **lecture des règles publiques au 18/12/2026**, pas un avis juridique.
> - Il porte sur la **conception** de la table de bluff (règles, maquettes). Rien n'est programmé.
> - L'**audit du casino complet** avant publication reste à faire (D-98). Le questionnaire de classification appartient au propriétaire seul.
> - Les règles de Roblox changent : à relire avant toute publication ([[Checklist avant publication]]).

## 1. Sources officielles

| Source | Adresse | Lecture du 18/12/2026 |
|---|---|---|
| Roblox Community Standards | https://about.roblox.com/community-standards | ✅ lue (section « Illegal and Regulated Goods and Activities ») |
| Content ratings (questionnaire de classement) | https://create.roblox.com/docs/production/promotion/content-ratings | ✅ lue ; page longue, lue en deux fois ; partie « Gambling » lue mot à mot |
| Paid random items | https://create.roblox.com/docs/production/monetization/paid-random-items | ✅ lue |
| Restricted Content Policy (centre d'aide) | https://en.help.roblox.com/hc/en-us/articles/15869919570708-Restricted-Content-Policy | ❌ **accès refusé (erreur 403)**, non lue, comme le 16/12/2026 |

Aucune de ces pages n'affiche de date de mise à jour. Les textes lus sont **les mêmes** que ceux relevés le 16/12/2026 dans B0-13.

## 2. Ce que disent les textes (citations)

**Community Standards**
- « we allow unplayable gambling content » « such as references to gambling and related imagery. »
- « However, we prohibit both simulated and actual gambling activities on the platform. »
- « No real money, Robux, or in-game items of value may be exchanged in connection with any gambling activities. »
- Concours : « Users may not independently use Roblox content or systems to promote contests, games of chance, or player competitions » « where Robux or anything of real money value is offered as a prize. »

**Content ratings**
- « Roblox is transitioning to a new content rating system ».
- « Gambling is the practice of exchanging real world money, Robux, or in-game items of value for a game of chance. »
- « Roblox's Community Standards prohibit playable gambling content, including simulated gambling, » « but you can depict unplayable gambling content, such as showing a casino or people playing cards that players cannot bet on or play. »
- « If your game includes gambling themes, you must answer yes to the first question in this category. »
- Exemples de contenu jouable interdit : « Games with betting, wagering, or casino-style mechanics » ; « Interactive slot machines ».
- Exemples de contenu non jouable : « Gambling 3D assets like betting chips, slot machines, and roulette wheels » ; « Games with casinos or gambling settings ».
- « Games with unplayable gambling content are only available to players that are at least 13 years old. »
- Tableau de maturité : le contenu non jouable figure à la ligne « Moderate » (« … and/or unplayable gambling content. ») **et** à la ligne « Restricted ».

**Paid random items**
- Les chances doivent être affichées en chiffres et totaliser 100 % ; `PolicyService` indique si ces objets sont restreints pour le joueur.

## 3. La table de bluff face à ces textes

| Point | Constat dans la conception de B2 | Risque |
|---|---|---|
| Échange de valeur | Aucune mise, aucune perte de Crédits, aucun transfert entre joueurs. Les Crédits ne se convertissent pas. La définition (« exchanging … for a game of chance ») **n'est pas remplie** | Faible |
| Hasard | Seul le mélange est aléatoire. Les points viennent des choix : dire vrai, bluffer, croire, défier. Aucun montant aléatoire, aucun départage au hasard (D-94) | Faible |
| Robux | Aucune offre en Robux à la table ni dans les résultats ; aucun effet de victoire payant en V1 (D-94, D-116). Aucun objet aléatoire payant | Faible |
| Prix | Aucun Robux ni objet de valeur réelle en récompense : la règle sur les concours n'est pas touchée | Faible |
| « Casino-style mechanics », « simulated gambling » | Termes **non définis**. Une table de cartes dans un décor de casino peut être jugée « mécanique de casino » par un modérateur, même sans mise | **Moyen** — voir § 4 |
| « people playing cards that players cannot bet on or play » | Phrase ambiguë. Elle décrit ce qu'on peut **montrer** d'un jeu d'argent. Le bluff n'est pas un jeu d'argent au sens de la définition, mais la phrase peut être lue plus largement | **Moyen** — même réponse |
| Thème du jeu entier | Le casino est un décor de casino : il faudra répondre **oui** à la première question « gambling » du questionnaire. Conséquence annoncée par la page : expérience réservée aux **13 ans et plus** | Certain — décision de publication du propriétaire |
| Incohérence de la page | Le texte dit « 13 ans et plus » ; le tableau cite le contenu non jouable aux niveaux « Moderate » et « Restricted ». **Non résolu** par la lecture | À relire au moment du questionnaire |

## 4. Ce que la conception fait pour réduire le risque moyen ✅

Ces points sont déjà dans les règles et les maquettes (D-94 : la conformité repose sur les mécaniques, jamais sur le vocabulaire).

| Mesure | Où la voir |
|---|---|
| Une **table de jeu de société** : forme ronde de salon, pas de demi-lune de casino | [[B2-03 Direction artistique et propositions visuelles]], § 3 |
| **Aucun jeton, aucune zone de mise, aucun pot**, même décoratif, sur la table | Planche `table-cartes.html` |
| Victoria distribue des **cartes** ; elle est « maîtresse de jeu », jamais « croupier » | [[B2-05 Lexique et noms publics]] |
| Les récompenses possibles se lisent dans une **zone d'information discrète**, jamais en affichage permanent | Écran « Attendre des joueurs » |
| Écran de résultat **sans bouton d'achat** ni offre | Écran « Résultat » |
| Remise de récompense sobre ; aucun son de machine à sous | À tenir en B6 |
| Aucun échange de valeur entre joueurs ; une seule récompense par partie, fixée par les règles | [[B2-01 Règles consolidées et cas particuliers]], § 6 |
| Classements : des victoires et des défis réussis, jamais des Crédits « gagnés au bluff » | À tenir en B7 |
| Aucun texte libre : annonces et réponses choisies dans des listes | Maquettes |

## 5. Vérification écran par écran

Les 32 écrans des maquettes ont été relus avec quatre questions.

| Question | Résultat |
|---|---|
| Un écran montre-t-il une mise, un pot, des jetons ou une perte de Crédits ? | Non, aucun |
| Un écran propose-t-il un achat ou des Robux ? | Non, aucun |
| Un écran emploie-t-il un mot écarté par le lexique ? | Non. La recherche automatique dans les fichiers des maquettes ne trouve que « sans mise » (bandeau existant du salon) et des mentions de règle (« aucun pot »). Une phrase (« Vous avez beaucoup gagné ») a été corrigée pendant ce contrôle |
| Un écran affiche-t-il un montant en permanence ? | Non. Le rendement s'affiche avant la partie ; les Crédits n'apparaissent qu'au résultat |

⚠️ Cette vérification porte sur des maquettes. Elle sera refaite sur les vraies interfaces en B6.

## 6. Points hors de la table, pour l'audit complet (D-98)

Non examinés ici ; à traiter avant la publication :

- le décor du casino entier (objets de type « jetons », « machines », « roulette » : autorisés comme décor non jouable, à vérifier un par un) ;
- les autres jeux du casino, et tout ce qui pourrait passer pour une machine interactive ;
- la boutique et les produits en Robux (cosmétiques seulement, D-01) ;
- les invitations (`SocialService`) et les notifications, qui ont leurs propres règles ;
- le nom public du jeu et celui de la table (éviter tout nom de jeu d'argent).

## 7. Ce qui revient au propriétaire

1. **Le questionnaire de classification** : répondre honnêtement (thème casino), garder une copie des réponses. Claude ne le remplit pas.
2. La décision de publier pour les **13 ans et plus**, si la page se confirme.
3. La relecture de la page du centre d'aide, que les outils n'ont pas pu ouvrir.

## 8. Conclusion du pré-examen

- La conception de B2 **ne contient aucune mécanique de mise**, aucun échange de valeur et aucune offre en Robux. Elle respecte D-94.
- Le risque qui reste est un **risque d'interprétation** par la modération (« casino-style mechanics »), lié au décor du jeu entier plus qu'à la table. Il ne peut pas être levé avant la publication.
- Aucun point de ce pré-examen ne bloque B4 ni B5.

## 9. Non vérifié

- La page « Restricted Content Policy » (403).
- L'interprétation réelle par la modération.
- Les règles propres à chaque pays (les Community Standards réservent le cas des lois locales).
- La suite de la page « Content ratings » au-delà de la partie « Gambling », lue en résumé seulement.
