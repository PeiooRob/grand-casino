---
type: feuille-de-route
statut: a-faire
maj: 2026-12-17
source: Analyse des notes et configurations (09/12/2026) ; réconciliation de la table de bluff (17/12/2026)
tags: [grand-casino, feuille-de-route, statut/incertain]
---

# Questions ouvertes (à trancher par le propriétaire)

Retour : [[Feuille de route]].

Ces points ne sont **ni validés ni rejetés**. Claude ne doit pas les trancher seul.

| N° | Question | Contexte |
|---|---|---|
| Q-01 | ~~Le **3e étage (Diamond Club)** reste-t-il au niveau 35 ?~~ ✅ **Tranché le 16/12/2026 (D-81)** : étages 0 à 3 libres dès la première connexion (décision de conception) | Noté « à décider » le 22/11/2026. Configuré actuellement à 35 ; **reste à 35 dans les scripts jusqu'à l'accord du propriétaire** sur le plan [[B0-02 Accès aux étages]]. |
| Q-02 | Faut-il un **statut VIP payant** donnant accès au VIP Lounge ? | `ZONES.vip.vipPayant = true`, texte « accès aussi avec le statut VIP (bientôt) ». Le Lounge donne 600 Crédits par jour et un boost d'XP : **risque d'avantage payant**, contraire à la règle D-01. |
| Q-03 | Quelle **suite pour l'Aile Prestige** après le Saphir ? | Le plan initial prévoyait : Rubis 15, **Émeraude 30**, **Obsidienne 50**, **Salle du Trône** (Prestige 1, trône, statues des meilleurs, jeu « Crown Trials »). Le Saphir occupe le volume de l'Émeraude. |
| Q-04 | Les **prix Robux** des titres (99 à 799) et des compagnons exclusifs (149 à 399) sont-ils validés ? | Configurés, pass et produits non créés. |
| Q-05 | Les jeux 7 à 11 du plan du Neon District (Vault Breaker, The 7 Seals, Blackout, Shadow Duel, Lucky Grid) sont-ils toujours prévus ? | Plan du 22/11/2026. Aucun n'est en configuration. |
| Q-06 | Le **thème Saphir** des écrans communs est-il souhaité ? | Facultatif. Aujourd'hui en couleurs Rubis. |
| Q-07 | Que faire des **aperçus de compagnons générés** (`ApercuCompagnonsGeneres`, 48 dossiers) ? | Statut inconnu : candidats ou modèles adoptés. |
| Q-08 | Le **défi communautaire** : quelle unité pour l'objectif de 2 000, et quelle périodicité ? | Non relu dans le script `Evenements`. |
| Q-09 | Faut-il **copier dans le dépôt** les images de référence (plans de l'aile, du Rubis et du Saphir, captures) ? | Elles sont dans le dossier temporaire de Claude et ont pu disparaître. **Mise à jour du 09/12/2026 :** les 3 références d'Azure Network sont rangées dans `Assets/References/Azure Network/` (D-44). Les images plus anciennes (du 22/11 au 01/12/2026) sont encore disponibles dans les pièces jointes de la conversation ; reste à décider s'il faut les copier. |
| ~~Q-10~~ | ~~Faut-il **exporter les scripts Luau** dans `Scripts/` pour les versionner avec GitHub ?~~ | ✅ **Tranché le 09/12/2026** : export en lecture seule demandé par le propriétaire et réalisé (116 scripts). Voir [l'index](../../Scripts/INDEX.md). |
| Q-11 | **Table de bluff : les neuf arbitrages avant B2.** Mort subite ; exclusion pour inactivité ; protections économiques ; victoires réduites ; joker de défi ; mesure de l'habileté ; grille de Crédits ; identifiant de partie ; écarts résiduels | Ouvert le 17/12/2026 (D-99 : « Ne considère pas les neuf arbitrages comme définitivement validés »). À présenter **un par un**. Les arbitrages 1, 3 et 4 dépendent des défauts K-64 et K-65, non corrigés. Détail : [[B1-03 Arbitrages avant B2 et défauts des simulations]] |
| Q-12 | **Table de bluff : décisions de B0 encore ouvertes et questions nées de la réconciliation.** N2 (application du plan d'accès), N3 (Neon District et The Vault), N5 (nombre de tables), N7 (vente d'effets de victoire hors de la table), mots de N8 ; R1 à R6 (qui tient plusieurs tables, où les placer, délais 15/10 ou 20/15…) | Ouvert le 17/12/2026. Détail : [[B1-01 Réconciliation B0 et B1]], § 6, et [[B0-12 Décisions à prendre]] |
| Q-13 | **Table de bluff : le compteur d'inactivité commun aux annonces et aux décisions est-il définitif ?** | Deux documents du Mac se contredisent : « principe validé » dans la transmission (C9), « provisoire » dans le rapport B1 bis (§ 3). Inscrit en D-90 d'après la transmission, avec cette réserve. Détail : [[B1-02 Décisions C1 à C15 et statuts]], § 2 |
| Q-14 | **Table de bluff : les décisions D-82 à D-98 sont-elles fidèles ?** | Elles ont été prises dans la conversation du Mac, que le PC ne voit pas. Elles sont inscrites d'après la transmission, pas d'après les mots du propriétaire. Une relecture par le propriétaire lèverait le doute. Points à regarder en premier : C5 (récompenses), classé « provisoire » dans son ensemble dans la transmission, dont seuls les éléments marqués ✅ sont en D-86 ; C7, C9 et C12, marqués ✅ sans le mot « définitif » |
