---
type: game-design
statut: propose
maj: 2026-12-17
source: Transmission-C1-C15-actualise-Mac (17/12/2026) ; RAPPORT_B1_bis § 2, 3 et 16 ; message du propriétaire du 17/12/2026 (D-99)
tags: [grand-casino, game-design, decisions, systeme/cartes, statut/propose]
---

# B1-02 — Décisions C1 à C15 : ce qui est définitif, provisoire ou seulement recommandé

Retour : [[Table de bluff - B1 et B1 bis (simulations)]] · [[Décisions validées]].

> [!important] Quatre statuts, à ne pas confondre
> | Marque | Sens | Où c'est inscrit |
> |---|---|---|
> | ✅ **Définitif** | Validé explicitement par le propriétaire | [[Décisions validées]], D-82 à D-99 |
> | ⏳ **Provisoire** | Validé comme **base de travail**, à confirmer | Cette note seulement |
> | 💡 **Recommandation** | Proposition de Claude, **non validée** | Cette note et [[Idées - Index]] |
> | 🔒 **Autorisation séparée** | Décidé sur le principe, mais chaque réalisation technique attend un accord distinct | Cette note, § 4 |
>
> **Source :** les décisions C1 à C15 ont été prises dans la conversation du Mac. Le PC n'a pas cette conversation : il les connaît par la [[Transmission-C1-C15-actualise-Mac]]. Les formulations ci-dessous sont celles de la transmission, pas des citations du propriétaire.
> **Les neuf arbitrages ne sont pas validés** ([[B1-03 Arbitrages avant B2 et défauts des simulations]]).

## 1. ✅ Décisions définitives

| N° | Décision du Mac | L'essentiel | Ce qui n'en fait **pas** partie |
|---|---|---|---|
| D-82 | C1 — Architecture | Moteur indépendant et réutilisable `TablesCroupier`, distinct de `CartesMulti` ; il servira aussi au Contrat secret, au Pli d'or et à la Soirée VIP ; module de règles pur, testable seul | — |
| D-83 | C2 — Emplacement | Salon des cartes du 2e étage ; les 20 tables solo de la salle de jeux restent ; salons des champions réservés à de futurs contenus | 🔒 rangement des 4 tables solo du salon ; 🔒 passage aux nouveaux accès et retrait des panneaux de niveau |
| D-84 | C3 — Attente active | Affichage des joueurs en attente ; entraînement facultatif contre Victoria sans aucune récompense ; aucun ordinateur dans une vraie partie ; notifications limitées et désactivables | 🔒 mémorisation de la désactivation |
| D-85 | C4 — Paquet | 32 cartes à toutes les tailles de table ; aide-mémoire public limité aux cartes révélées ; paquet de 24 et mains échangées écartés | — |
| D-86 | C5 — Cadre des récompenses (éléments marqués ✅ seulement) | Économie V2 et 1 000 Crédits de départ inchangés ; aucune modification des Crédits, de l'XP ni des récompenses sans validation séparée ; principes T1, T2, T3, T4 et T6 ; résultat en quatre étapes ; jauge simple | ⚠️ **C5 est « provisoire » dans son ensemble** dans la transmission : restent ⏳ « au seul vainqueur », la lecture de « rien pour les perdants », **les montants** (grille, XP, barème), les versements, le palier |
| D-87 | C6 — Égalités | Deux critères avant partage : total, puis bluffs correctement démasqués ; partage d'une seule récompense ; score nul sans Crédit ni victoire, séries conservées | ⏳ **mort subite** |
| D-88 | C7 — Séries et statistiques | Résultat « neutre » ; série personnelle ; série globale avec registre des adversaires sur 24 h ; jamais de perte due à une panne | 🔒 tous les stockages |
| D-89 | C8 — Affichage des points | Points publics visibles de tous ; points secrets connus de leur seul propriétaire ; rien ne doit trahir un bluff accepté | — |
| D-90 | C9 — Chronomètre et inactivité (principes) | Annonce faite à la main acquise ; personne n'est pénalisé par l'inactivité d'un autre ; compteur commun ; avertissement avant le seuil ; exclusion après 2 expirations consécutives ou 3 cumulées | 💡 passage à « 3 cumulées » (arbitrage 2) ; ⚠️ durées 15/10 ou 20/15 non tranchées |
| D-91 | C10 — Totem et guidage | Totem du hall à affichage dynamique ; quatre actions ; guidage local Art déco ; ni téléportation, ni déplacement automatique, ni réservation à distance | 🔒 réalisation |
| D-92 | C11 — Maîtres de jeu | Victoria (bluff), Édouard, Céleste, Alexander ; « Victoria — Maîtresse de jeu » ; seule Victoria est développée ; bulles en français, sans voix de synthèse | 🔒 avatar, ressources, animations ; titres des trois autres à choisir |
| D-93 | C12 — Déconnexions | Siège réservé 30 s ; aucun ordinateur ne joue à la place d'un absent ; suspension si un seul connecté ; reconnexion sur le même serveur en première version | 🔒 stockages ; reconnexion entre serveurs reportée |
| D-94 | C13 — Hasard et conformité | Mélange par le serveur seul ; aucun hasard ailleurs ; aucune mise, aucun pot, aucune offre en Robux à la table ; la conformité repose sur les mécaniques | — |
| D-95 | C14 — Apprentissage | Trois niveaux : vignettes, tutoriel 3D avec Victoria lancé hors siège, entraînement libre ; conseils désactivables pendant les 3 premières vraies parties | 🔒 mémorisation permanente |
| D-96 | C15 — Liberté d'annonce | Huit valeurs libres, jamais de bluff forcé ; valeur à l'honneur abandonnée pour la V1 ; règle anti-fuite | — |
| D-97 | Règles du jeu et rotation | Cœur du jeu ; décideur tournant ; premier annonceur tourné entre les tours ; siège de départ changé entre les parties ; ordre visuel fixe ; révélation finale | ⏳ mort subite |
| D-98 | Méthode et organisation | Protocole de simulation et seuils d'origine ; références H1, H5, H5s et H6 ; lots B1 à B7 du Mac ; conformité examinée dès B2 ; essais multijoueurs dès que le moteur le permet | 💡 changement des indicateurs (arbitrage 6) |
| D-99 | Reprise sur le PC (17/12/2026) | Ordre de reprise validé ; intégration et réconciliation autorisées ; cinq confirmations ; limites | — |

## 2. ⏳ Décisions provisoires (bases de travail)

Elles servent aux simulations et aux maquettes. **Aucune n'est acquise.**

| Sujet | Base de travail | Source | Ce qui la confirmera |
|---|---|---|---|
| Mort subite | Jouée entre les premiers ex æquo, après les deux critères, avant le partage | Transmission § 16.3 ; rapport B1 bis § 6 | Arbitrage 1 |
| Décision expirée | « Croire » pour un présent silencieux ; transmission à un autre humain pour un absent signalé | Transmission C9, § 16.6 | Essais réels |
| Annonce expirée | Tour passé, sans carte ni point | Transmission C9 | Essais réels |
| Forfait tardif | Option C avec prorata des tours : le restant gagne s'il est strictement en tête au dernier état résolu, après 2 tours complets ; un meneur déconnecté ne reçoit pas la victoire | Transmission § 5, § 16.5 | Vérification sur le code réel (B4) |
| Instants des rappels du chronomètre | Rappel visuel à 5 s, rappel sonore à 3 s | Transmission C9 (donnés avec les durées) | Avec les durées (question R3) |
| Palier en cas de départs | Méthode 2a ; un seul restant : plancher G(2), puis prorata | Transmission § 6.4, T5 | B2 |
| Bénéficiaire des Crédits | Crédits de victoire au seul vainqueur ; « rien pour les perdants » ne vise que ces Crédits, les perdants admissibles gardent leur XP de participation ; règles des compagnons inchangées | Transmission C5 (classé provisoire dans son ensemble) | Validation économique séparée |
| Crédits de victoire | 150 / 340 / 600 à 2, 3 et 4 joueurs | Transmission C5, § 16.7 | Arbitrage 7 |
| XP de participation | 25 XP ; barème sur 60 min : 25 × 8, 12 × 6, 5 × 6, puis 0 ; jauge simple | Transmission § 6.3 | Validation économique séparée |
| Versements | `Recompenses.Donner` pour la victoire ; `DonnerDistinct` pour l'XP de participation | Transmission § 6.2 | B3, autorisations |
| Délais | 15 s pour annoncer, 10 s pour décider, une prolongation de 10 s | Transmission C9 ; point ouvert n° 8 | Mesures sur téléphone ; question R3 |
| Rotation en partie isolée | Écarts résiduels entre experts identiques acceptés provisoirement | Transmission § 16.2 | Arbitrage 9 |
| Ententes à 3 joueurs | Décideur tournant gardé | Transmission § 16.9 | Arbitrages 5 et 9 |

> [!warning] Une incohérence entre deux documents du Mac
> Le **compteur d'inactivité commun** est classé « principe validé ✅ » dans la transmission (C9), mais « provisoire » dans le rapport B1 bis (§ 3). Il est inscrit en D-90 d'après la transmission, document de référence des décisions. **À confirmer par le propriétaire.**

## 3. 💡 Recommandations et propositions (non validées)

| Sujet | Proposition | Source |
|---|---|---|
| Les neuf arbitrages | Voir [[B1-03 Arbitrages avant B2 et défauts des simulations]] | Transmission § 16.12 |
| Mise en scène de la mort subite | Victoria, halo doré, mini-révélation | Rapport B1 bis § 6.6 |
| Départ pendant la révélation | Rien n'est appliqué au partant pendant la scène ; résultat mis dans la file avec une heure « pas avant » | Transmission § 6.6 |
| File de résultats | Statut final unique par joueur et par partie ; liste des parties appliquées écrite avec leurs effets | Transmission § 6.6 |
| Lecture de la conformité | Le bluff ne comporte aucun échange de valeur, donc il ne répond pas à la définition du jeu d'argent | Transmission § 9 (interprétation) |
| Combinaison économique | Protection B + O4r | Rapport B1 bis § 10 |
| Joker de défi | Un défi hors tour par joueur et par partie, en option | Rapport B1 bis § 11 |

## 4. 🔒 Autorisations techniques encore nécessaires

Liste de la transmission (§ 11). **Aucune n'est donnée à ce jour.**

1. Règles d'accès (étages 1 à 3 libres, bluff sans niveau 10) et panneaux de niveau : plan dans [[B0-02 Accès aux étages]], lot A1.
2. Rangement des 4 tables du salon ; aménagement du 2e étage.
3. Affichage dynamique du totem du hall (esthétique du hall définitive, D-79 : justification fonctionnelle).
4. Résultat neutre dans `Statistiques`.
5. Modifications de `Profils` : file de résultats, retours rapides, aucun versement pendant un départ.
6. Nouveaux champs du profil : horodatages d'XP, protection sur 24 h, parties appliquées, identifiants d'adversaires, réglages, tutoriel.
7. Nouveaux stockages : file de résultats, registre des adversaires, plus tard registre de reconnexion.
8. Missions : ajout du bluff aux jeux de cartes, série globale admissible, parties nulles.
9. Victoria : avatar, ressources, animations. Aucun téléversement, achat ni Robux sans accord.
10. Grille économique et barème d'XP définitifs.
11. Essais à plusieurs vrais clients, sur téléphone et à la manette (intervention du propriétaire).
12. Questionnaire de classification de Roblox (propriétaire seul).
13. Toute modification du jeu existant liée à l'audit de conformité.

## 5. Points encore ouverts de la transmission (§ 15)

| N° | Point | État au 17/12/2026 |
|---|---|---|
| 1 | Contenu exact de B0 et écarts | ✅ fait : [[B1-01 Réconciliation B0 et B1]] |
| 3 | Règle d'exclusion ; admissibilité d'un joueur sans occasion de décider | Arbitrage 2 ; le second point reste à étudier |
| 5 | Grille définitive ; protections contre les parties éclair et les comptes complices | Arbitrages 3 et 7 |
| 8 | Durées 15/10 ou 20/15 ; prolongation | Ouvert (R3) |
| 9 | Écriture des résultats dès le calcul ou à la révélation | B3 |
| 10 | Reprise entre serveurs | Après mesure des vrais délais |
| 11 | Titres d'Édouard, Céleste et Alexander ; apparence finale de Victoria | Ouvert |
| 12 | Réconciliation des numéros de lots | ✅ numérotation du Mac (D-99) |
| 13 | Questionnaire de classification ; suites de l'audit de conformité | Ouvert (propriétaire) |
| 14 | Inscription des décisions dans le dépôt | ✅ fait : D-82 à D-99 |

Les points 2, 4, 6 et 7 sont traités dans la transmission elle-même :
- 2 (décideur tournant) et 6 (valeur à l'honneur abandonnée) sont définitifs : D-97 et D-96 ;
- 4 (forfait C avec prorata) reste provisoire ;
- 7 : le paquet est définitif (D-85), la mort subite reste provisoire.
