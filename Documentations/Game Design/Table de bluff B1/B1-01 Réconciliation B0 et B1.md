---
type: game-design
statut: propose
maj: 2026-12-18
source: comparaison du 17/12/2026 entre le dossier B0 (PC), le dossier d'instructions du propriétaire (via l'audit préalable) et la transmission C1 à C15 du Mac ; D-81, D-82 à D-99
tags: [grand-casino, game-design, systeme/cartes, multijoueur, statut/propose]
---

# B1-01 — Réconciliation de B0 (PC) avec B1 et B1 bis (Mac)

Retour : [[Table de bluff - B1 et B1 bis (simulations)]] · [[Table de bluff - B0 (dossier de conception)]].

> [!important] Comment lire cette note
> - Le PC et le Mac ont travaillé **en parallèle, sans se voir**. B0 a suivi le **dossier d'instructions d'origine** du propriétaire. Sur le Mac, le propriétaire a ensuite **validé des décisions qui remplacent plusieurs règles de ce dossier**.
> - Quand une décision du Mac est **définitive** (✅, numéro D), elle l'emporte sur le dossier d'origine et sur B0.
> - Quand elle est **provisoire** (⏳) ou une **recommandation** (💡), rien n'est tranché : la colonne « Verdict » le dit.
> - **B0 reste dans le dépôt comme historique.** Ses notes ne sont pas réécrites ; elles portent un renvoi vers cette note.

## 1. Ce qui concorde

| Sujet | B0 (PC) | Mac | Décision |
|---|---|---|---|
| Moteur | Nouveau moteur `TablesCroupier`, indépendant de `CartesMulti` (option B) | Identique ; module de règles pur, testable seul | ✅ D-81, D-82 |
| Emplacement | Salon des cartes du 2e étage (P1) | Identique | ✅ D-83 |
| Paquet | 32 cartes | 32 cartes, à toutes les tailles de table | ✅ D-85 |
| Lecture de D-01 | La donne au hasard est acceptée ; la main ne décide jamais des points | Identique ; aucun hasard ailleurs | ✅ D-94 |
| Accès | Étages 0 à 3 libres ; VIP et toit inchangés ; scripts inchangés jusqu'à l'accord | Identique | ✅ D-81, confirmé D-99 |
| Ordinateur dans les parties | Aucun adversaire contrôlé par ordinateur dans les parties publiques | Aucun ordinateur ne complète ni ne remplace un participant dans une vraie partie | ✅ D-81, D-84, D-99 |
| Aucun pari | Aucune mise, aucune perte, aucun transfert de Crédits | Identique ; ni jeton, ni pot | ✅ D-01, D-81, D-94 |
| Guidage | Bouton qui guide jusqu'à la table, sans téléportation | Identique, plus détaillé (totem dynamique, jalons dorés) | ✅ D-91 |
| Score nul | Aucun Crédit si le meilleur total est 0 | Identique ; séries conservées | ✅ D-87 |
| Confidentialité | Rien de secret envoyé hors de son propriétaire ; « croire » identique pour vérité et bluff | Identique ; règle anti-fuite | ✅ D-89, D-96 |
| Hypothèse des 33 % | Juste à 2 joueurs, fausse à 3 et 4 | Équilibre du duel à 1/3, qui « ne vaut pas tel quel » à 3 et 4 | Constats concordants |
| Conformité Roblox | Mêmes pages officielles ; thème casino : 13 ans et plus | Mêmes pages ; mêmes incertitudes | Voir [[B0-13 Conformité Roblox]] et transmission § 9 |

## 2. Les contradictions

« Dossier » désigne le dossier d'instructions d'origine du propriétaire, tel que transcrit dans [[Table de bluff - Audit préalable]].

| N° | Sujet | Dossier d'origine et B0 | Mac | Verdict |
|---|---|---|---|---|
| 1 | Qui décide | Dossier : « seul le joueur suivant ». B0 l'a suivi (exemples, maquettes, simulations) | **Décideur tournant** | ✅ D-97 : B0 dépassé |
| 2 | Variante de règles | B0, N1 : « deux valeurs proposées » + départage. Elle peut **forcer un bluff** | **Huit valeurs libres, jamais de bluff forcé** | ✅ D-96, confirmé D-99 : N1 écartée ; variante archivée (§ 5) |
| 3 | Affichage des points | Dossier : scores publics mis à jour à la fin du tour de table. B0, C8 : fin de tour à 3-4 joueurs, fin de partie à 2 | Points publics visibles ; points secrets connus de leur seul propriétaire (« ? » pour les autres) ; révélation finale | ✅ D-89 : B0 dépassé. La fuite de fin de tour existe **à toutes les tailles** de table : la recommandation de B0 était insuffisante |
| 4 | Joueur parti ou déconnecté | Dossier : « le croupier reprend la main du joueur parti ». B0 l'a suivi (maquette 19, `coupAutomatique`) ; siège libéré tout de suite | Siège réservé 30 s ; **aucun ordinateur ne joue à sa place** ; ses cartes restent sur le serveur | ✅ D-93 : dossier et B0 dépassés |
| 5 | Maîtres de jeu | Dossier : un croupier par table, avec un prénom. B0 : Victor, Margaux, Armand, Céleste (un par table de bluff) | Un personnage attitré **par jeu** : **Victoria — Maîtresse de jeu** (bluff), Édouard, Céleste, Alexander | ✅ D-92 : B0 dépassé. Question née de l'écart : § 6, R1 |
| 6 | Séries | B0, C7 : série comptée si un adversaire diffère des 3 dernières parties | Résultat « neutre » ; série personnelle ; série globale avec registre des adversaires sur 24 h | ✅ D-88 : B0 dépassé (stockages 🔒) |
| 7 | Joueur seul | B0, C3 : attente + mode Apprentissage séparé | Entraînement facultatif contre Victoria, **sur un vrai siège**, sans aucune récompense ; il ne retarde jamais un vrai joueur | ✅ D-84, confirmé D-99 |
| 8 | Notifications | B0, N6 : au plus une toutes les 3 min | Après 30 s d'attente ; au plus une toutes les 5 min par joueur et toutes les 2 min par table ; désactivable | ✅ D-84 : N6 dépassée |
| 9 | Robux à la table | B0, maquette 15 : effets « achetables en crédits ou en Robux » sur l'écran de victoire | **Aucune offre en Robux à la table ni dans les résultats** | ✅ D-94 : maquette à ne pas reprendre. N7 reste ouverte pour une vente **hors table** (§ 6) |
| 10 | Exemple de règle | Dossier et maquette 18 : « un 4 annoncé Roi » | Impossible avec 32 cartes ; remplacé par « **8 annoncé Roi** » | ✅ D-95 (tutoriel) |
| 11 | Tables solo du 2e étage | B0-03 : les 4 tables solo du salon **restent** ; l'aile ouest accueille les tables suivantes en rangeant 2 tables de la salle de jeux | Les **4 tables solo du salon** vont dans `ServerStorage` (🔒) ; les **20 tables de la salle de jeux restent** | ✅ D-83 : le plan P1/P2 de B0-03 est à revoir. Question : § 6, R2 |
| 12 | Égalités | B0 : départage par les défis réussis, puis par les bluffs démasqués subis, puis partage | Total, puis bluffs correctement démasqués, puis partage d'une seule récompense | ✅ D-87 pour les deux critères. Le 2e critère de B0 n'est pas retenu. **Mort subite : ⏳ provisoire** (arbitrage 1) |
| 13 | Délais | B0, C9 : 20 s pour annoncer, 15 s pour décider | 15 s et 10 s, une prolongation de 10 s par partie | ⚠️ **Non tranché** : le Mac garde « 15/10 ou 20/15 » en point ouvert (transmission § 15, point 8). Vraies durées à mesurer |
| 14 | Inactivité | B0, C9 : coup automatique ; retrait après 2 absences | Décision expirée : « croire » (présent) ou transmission (absent) ; annonce expirée : tour passé sans carte ni point ; exclusion après 2 consécutives ou 3 cumulées | Principes ✅ D-90 ; « croire » et transmission ⏳ ; ~~**seuil d'exclusion : arbitrage 2**~~ seuil tranché le 18/12/2026 (D-105) : 3 expirations cumulées par partie |
| 15 | Crédits et XP | B0, C5 : 300 / 450 / 600 (150 × joueurs) ; 10 XP par annonce résolue | 150 / 340 / 600 ; 25 XP par partie, barème en quatre tranches sur 60 min | ⏳ provisoire des deux côtés : **arbitrage 7**. Cadre ✅ D-86 |
| 16 | Parade contre les ententes | B0, N4 : durée minimale payante (90 s à 2, + 30 s par joueur) | Une durée minimale **rend l'attente rentable** (protection A écartée) ; proposition B + O4r | 💡 **arbitrage 3**, lié au défaut K-64 |
| 17 | Vocabulaire | B0, N8 : « jeu de cartes de déduction, sans mise » | « La conformité repose sur les mécaniques, jamais sur le vocabulaire » ; luxe et identité visuelle conservés | ✅ D-94 pour le principe ; le choix des mots reste à faire en B2 (§ 6) |
| 18 | Numéros des lots | B0-11 : B1 = règles en code, B2 = moteur, B3 = interface… | B1 = simulations, B2 = règles définitives et maquettes, B3 = architecture… | ✅ D-99 : **numérotation du Mac** |

## 3. Ce qui est devenu obsolète dans B0

B0 est conservé tel quel. Ces éléments **ne doivent plus servir de base** :

| Élément de B0 | Pourquoi | Remplacé par |
|---|---|---|
| [[B0-12 Décisions à prendre]] : recommandations C3, C7, C8, C11, C12, N1, N6 | Tranchées autrement sur le Mac | D-84, D-88, D-89, D-92, D-93, D-96 |
| B0-12 : recommandations C5, C6 (2e critère), C9, N4 | Dépassées par les études du Mac, sans décision définitive | Arbitrages 1, 2, 3 et 7 |
| B0-12 : présentation « un par un » des 14 choix (D-81, point 12) | C1 à C15 ont été traités sur le Mac | [[B1-02 Décisions C1 à C15 et statuts]] ; il reste les neuf arbitrages |
| [[B0-04 Exemples de parties]] | Décideur fixe ; variante V2b | Règles de D-97 ; nouveaux exemples en B2 |
| [[B0-05 Équilibrage et profondeur]] : recommandation « V2b + départage » | Bluff forcé, contraire à D-96 | Mort subite (⏳) ; résultats gardés comme comparaison historique |
| [[B0-06 Économie de la table]] : E2, 10 XP par annonce, durée minimale payante | Voir contradictions 15 et 16 | Transmission § 6 et § 16.7 |
| [[B0-08 Social et immersion]] : prénoms des croupiers | Voir contradiction 5 | D-92 |
| [[B0-09 Sécurité et informations]] : ligne « valeurs proposées », délais 20 s / 15 s, siège libéré, coup automatique | Voir contradictions 2, 4, 13 et 14 | D-90, D-93, D-96 ; le tableau « qui voit quoi » reste valable pour le reste |
| [[B0-10 Plan technique]] : `Bluff.coupAutomatique`, croupier qui joue pour un absent | Voir contradiction 4 | D-93 ; la liste des modules reste une base pour B3 |
| [[B0-11 Découpage B0 à B7]] | Voir contradiction 18 | Lots du Mac |
| Maquettes B0 : situations 5, 9, 11, 13, 15, 18, 19 et 20 | Dans l'ordre : croupier « Victor » ; décideur « suivant » ; bluff cru visible dans les scores ; départage de B0 ; effets achetables en Robux à l'écran de victoire ; « 4 annoncé Roi » ; croupier qui joue pour un absent ; coup automatique et retrait après 2 absences | Nouvelles maquettes en B2 ; celles de B0 restent une base visuelle, **non modifiées** |
| [[Table de bluff - Audit préalable]] : § 12 (ancien découpage) et trois inexactitudes | Voir § 7 | Lots du Mac |

## 4. Ce qui manque

**Dans le travail du Mac** (seul B0 l'apporte) :
- le plan détaillé d'accès aux étages, avec le piège du contrôle de position de `Zones` : [[B0-02 Accès aux étages]] ;
- le relevé du 2e étage, le plan et les 8 captures : [[B0-03 Implantation au 2e étage]] ;
- les simulations de fréquentation et la question du nombre de tables : [[B0-07 Fréquentation et nombre de tables]] ;
- le tableau « qui voit quoi » et la liste des menaces : [[B0-09 Sécurité et informations]] ;
- la liste des modules du moteur : [[B0-10 Plan technique]] ;
- les 20 maquettes interactives (le Mac n'en a aucune).

**Dans B0** (seul le Mac l'apporte) :
- les décisions C1 à C15 et leurs statuts ;
- les corrections mathématiques (transmission § 4) ;
- la définition de la mort subite en 12 points ;
- les neuf invariants du forfait ;
- les protections économiques étudiées ;
- l'exigence d'un identifiant de partie écrit dans le profil ;
- la liste des autorisations techniques (transmission § 11).

**Des deux côtés** :
- aucune vraie partie entre joueurs, aucune durée mesurée, rien dans Roblox Studio ;
- la variante F n'a pas été simulée avec les règles et les profils du Mac.

## 5. La variante F (« deux valeurs proposées »)

- **Sur le Mac**, F est un simple témoin de l'étude de la valeur à l'honneur. Elle n'a **pas** été simulée, faute de B0.
- **Dans B0**, elle s'appelle V2b : le croupier propose deux valeurs qui se suivent, et l'auteur doit annoncer l'une des deux. Résultats simulés de B0, à 2, 3 et 4 joueurs :

| | Égalités | Clic au hasard (part de victoire) |
|---|---|---|
| Règles du dossier (V0) | 23,6 / 30,1 / 35,4 % | 49,3 / 35,7 / 27,1 % |
| V2b seule | 20,5 / 28,7 / 33,1 % | 48,5 / 31,3 / 21,7 % |
| V2b + départage | 13,0 / 8,5 / 7,3 % | 47,6 / 29,8 / 21,1 % |

- **Ces chiffres ne se comparent pas à ceux du Mac** : décideur fixe, autres profils de joueurs, autre départage, aucune mort subite. Le Mac note aussi que la baisse des égalités de B0 mélange plusieurs changements.
- **F est écartée pour la V1.** Elle peut forcer un bluff : le Mac calcule au moins un bluff forcé dans 89,6 % des duels avec deux valeurs proposées. Le propriétaire a confirmé les huit valeurs libres, sans bluff forcé (D-96, D-99).
- **Statut** (D-99) : « La variante F reste archivée comme comparaison historique. » Ses résultats restent dans `Tests/Table de bluff/B0/resultats/`. Aucune nouvelle simulation n'est prévue.
- À titre de repère : la mort subite d'un tour (A) obtient 7,6 / 11,3 / 12,3 % d'égalités en laissant les annonces libres.

## 6. Questions nées de la réconciliation

**Rien n'est tranché ici.** Ces points s'ajoutent aux neuf arbitrages ([[B1-03 Arbitrages avant B2 et défauts des simulations]]).

| N° | Question | Pourquoi elle se pose |
|---|---|---|
| R1 | S'il y a plusieurs tables de bluff, qui les tient ? | D-92 attribue Victoria au bluff ; B0 prévoyait un croupier par table |
| R2 | Combien de tables de bluff, et où ? | B0 recommandait 4 tables, dont 3 dans l'aile ouest ; D-83 garde les 20 tables de la salle de jeux et libère le salon de ses 4 tables solo |
| R3 | Délais de 15 s / 10 s ou de 20 s / 15 s ? | Point ouvert du Mac ; B0 recommandait 20 / 15 |
| R4 | Vente d'effets de victoire cosmétiques hors de la table (N7) ? | D-94 interdit toute offre en Robux à la table et dans les résultats, pas ailleurs |
| R5 | Quels mots pour présenter le jeu (N8) ? | D-94 : les mécaniques priment, le luxe et l'identité sont conservés |
| R6 | Le clic au hasard est-il assez puni ? | B0 : le hasard fait jeu égal avec un joueur moyen. Mac : le hasard perd contre un joueur expérimenté (31 %) et contre un joueur qui s'adapte. Adversaires différents : à vérifier avec de vrais joueurs |

## 7. Corrections à l'audit préalable signalées par le Mac

| Point de l'audit | Correction | Vérification sur le PC |
|---|---|---|
| § 7, point 4, et § 11, C8 : « à 2 joueurs, la mise à jour de fin de tour révèle un bluff accepté » | La fuite existe à toutes les tailles de table : tout point non expliqué par un défi public est un bluff cru | ✅ raisonnement vérifié |
| § 4 : « aucun croupier ni personnage non joueur » dans le projet | Vincent (`BoutiquePNJ`) et Alfred (`LoungeVIP`) existent | ✅ vérifié dans la copie `Scripts/` |
| § 11, C2 : tables solo de la salle de jeux « rangées dans `ServerStorage` » | Les tables solo sont en place dans le Workspace | Formulation ambiguë de l'audit : il parlait de tables **à ranger**, pas de tables déjà rangées. État réel ⚠️ non revérifié dans Studio (non ouvert) ; cohérent avec le relevé de B0-03 |

## 8. Correction de l'audit de reprise du 17/12/2026

Le bilan de reprise présenté au propriétaire contenait deux inexactitudes, corrigées ici :

- **Deux points de B0 y étaient qualifiés d'« erreurs de B0 »** : le croupier qui joue pour un joueur parti, et l'exemple « 4 annoncé Roi ». En réalité, **ces deux éléments viennent du dossier d'instructions d'origine**, que B0 a suivi. Ils sont dépassés par les décisions prises ensuite sur le Mac (D-93, D-85 et D-95).
- **Les numéros de quatre maquettes étaient décalés d'un rang.** Les bons numéros sont : 15 (Robux à l'écran de victoire), 18 (« 4 annoncé Roi »), 19 (croupier qui joue pour un absent) et 20 (coup automatique).
