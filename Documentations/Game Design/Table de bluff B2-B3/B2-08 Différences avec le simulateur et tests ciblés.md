---
type: test
statut: propose
maj: 2026-12-18
source: D-115, D-118 ; simulateur de B1 quater (bluff.py, cloture.py, suites tests_k64 à tests_k67, lecture seule) ; B0-09 § 3 ; méthode de test du projet (passerelles Studio, profils isolés)
tags: [grand-casino, tests, systeme/cartes, multijoueur, statut/propose]
---

# B2-08 — Différences avec le simulateur et tests ciblés

Retour : [[Table de bluff - B2 et B3 (dossier commun)]] · règles : [[B2-01 Règles consolidées et cas particuliers]] · simulateur : [[Table de bluff - B1 quater (contre-vérification et corrections)]].

> [!important] Cadre
> - Demande du propriétaire (D-118) : « Documenter précisément les différences avec le simulateur et prévoir les tests ciblés correspondants. **Aucune nouvelle grande campagne de simulations.** »
> - Cette note est un **plan**. Aucun test n'a été lancé : le moteur du jeu n'existe pas. Le simulateur n'a pas été modifié ; `Tests/Table de bluff/B1 quater/` reste tel quel.
> - Les tests décrits ici se feront en B4, dans Studio, avec des profils isolés, sans aucune récompense.

## 1. Rôle du simulateur à partir de maintenant

Le simulateur Python de B1 quater devient l'**arbitre** du moteur Luau : pour une même donne et les mêmes actions, les deux doivent produire les mêmes événements et les mêmes statuts finaux — sauf sur les points du § 3, où la règle du jeu a volontairement changé.

Configuration de référence du simulateur (celle qui correspond aux décisions) :

```text
Regles(n, decideur="tournant", premier="tours", expiration="croire",
       exclusion="3t", ms="A", remplacant="compte", defi3=None)
```

⚠️ `exclusion="3t"` doit être écrit explicitement : la valeur par défaut du simulateur est encore l'ancienne règle (« deux consécutives ou trois cumulées »), abandonnée par D-105.

## 2. Ce qui est identique (à reproduire à l'identique)

| Sujet | Référence dans le simulateur |
|---|---|
| Paquet de 32 cartes, 5 cartes, 3 tours | `bluff.py` |
| Décideur tournant à 2, 3 et 4 joueurs ; parité des parties à 3 ; premier annonceur tourné entre les tours | `decideur="tournant"`, `premier="tours"` |
| Points : vérité crue, vérité défiée, bluff cru, bluff démasqué | `coup()` |
| Annonce expirée : tour passé, sans carte ni point | `coup()` |
| Décision expirée d'un présent : « croire », une expiration comptée | `expiration="croire"` |
| Décision d'un absent : transmise dans l'ordre des sièges après le décideur, sans l'auteur ni les exclus | `remplacants()` |
| Remplaçant présent qui laisse expirer : compté pour lui seul | `expiration_remplacant()` (K-67) |
| Exclusion à la troisième expiration cumulée | `exclusion="3t"` |
| Départage : total, bluffs démasqués, mort subite A entre finalistes, partage | `ms="A"` (K-65) |
| Statuts de clôture, admissibilité, forfait, palier 2a | `cloture.py` (K-66) |
| Siège réservé 30 s cumulées ; suspension 30 s par interruption, 60 s cumulées | classe `Reseau` (couche d'essai) |
| Coup non résolu après un départ : annonce annulée sans point | `coup()` |

## 3. Ce qui diffère volontairement

| N° | Sujet | Simulateur (B1 quater) | Jeu (règle validée) | Effet attendu | Test |
|---|---|---|---|---|---|
| E1 | **Règle 2** : joueur honnête resté seul avant deux tours complets | Aucune XP de participation | XP au prorata des tours joués ; ni Crédits, ni victoire ; neutre pour les séries (D-118) | Quelques XP de plus dans un cas d'incident ; aucun Crédit | T-E1 |
| E2 | **Règle 3** : remplaçant lui-même déconnecté | « Croire » tout de suite ; un bluff reçoit donc son point secret | Autre décideur admissible cherché ; à défaut, annonce **neutralisée** : aucun point, aucune révélation, auteur non pénalisé (D-118) | Un point secret de moins dans un cas rare ; ferme une manœuvre possible (annoncer devant des absents) | T-E2 |
| E3 | Récompenses | Calculées et « versées » dans le modèle économique | **Rien n'est versé** de B4 à B6 ; le moteur calcule les statuts et les journalise | Aucun | T-E3 |
| E4 | Protections économiques (parties rapides, O4r, franchise, plafond) | Modélisées (`eco_ter.py`) | Absentes jusqu'à B7 | Aucun avant B7 | En B7 |
| E5 | Protection des 24 h, registre des adversaires | Données d'entrée (`protege`) | Demandent un stockage 🔒 ; absents jusqu'à B7 | Jusqu'à B7, toute déconnexion non récupérée est traitée comme « protégée » dans les journaux d'essai | En B7 |
| E6 | Temps | Durées d'un modèle, horloge simulée | Horloge du serveur, délais réels, latence | Les durées de partie réelles restent à mesurer | T-E6 |
| E7 | Hasard | Générateur de Python, graines enregistrées | Générateur de Luau : **les mêmes graines ne donnent pas les mêmes donnes** | Les parties de référence transportent la **donne**, pas la graine | T-A |
| E8 | Avant et après la partie | Non modélisés | Attente, « tous prêts », décompte, revanche (propositions de B2) | Sans effet sur les règles | T-E8 |
| E9 | Variantes | Mort subite B et C, joker, double décision, valeur à l'honneur, propositions de valeurs : disponibles en option | **Absentes** du moteur de la première table (le joker reste une maquette, D-114) | Aucun | — |
| E10 | Interface | Aucune | Aucune valeur préremplie, aucune animation qui trahit l'ordre de la main (D-97) | Hors du simulateur | T-C |

Aucune autre différence n'est connue. Toute différence découverte en B4 sera **signalée avant d'être interprétée** (D-112).

## 4. Les tests ciblés

### T-A — Parties de référence (première étape de B4)

- **Principe** : exporter du simulateur un petit jeu de parties (donne complète, liste des actions, événements attendus, statuts finaux), que le moteur Luau rejoue par la passerelle de diagnostic. C'est un **export de cas**, pas une campagne (D-115).
- **Contenu proposé** 💡, environ 60 parties :

| Lot | Nombre | Contenu |
|---|---|---|
| Parties complètes sans incident | 24 | 2, 3 et 4 joueurs ; parties paires et impaires ; chaque premier annonceur |
| Départages | 10 | Égalité levée au deuxième critère ; mort subite gagnée ; mort subite restée à égalité (partage) ; score nul |
| Expirations | 10 | Annonce expirée ; décision expirée d'un présent ; trois expirations (exclusion) ; remplaçant qui laisse expirer (K-67) ; prolongation utilisée |
| Départs et déconnexions | 12 | Retour avant et après 30 s ; deux coupures cumulées ; suspension ; meneur parti ; dernier restant en tête ou non ; coupures en relais (règle 7) ; « Quitter » |
| Clôtures | 6 | Cas des contrôles K-65 (finale), K-66 (exclusion, arrêt anticipé) |

- **Critère** : pour chaque partie hors E1 et E2, événements publics, événements privés et statuts finaux identiques à ceux du simulateur.
- **Garde-fou** : la donne imposée n'existe que dans la passerelle de diagnostic, en Studio. En jeu, le mélange vient toujours du serveur (D-94).

### T-E1 — Règle 2

| Cas | Attendu |
|---|---|
| Duel, l'adversaire se déconnecte au tour 1 et ne revient pas | Le restant : statut « resté seul, neutre », 8 XP de participation (formule proposée), 0 Crédit, série inchangée |
| Idem au tour 2, avant la fin du tour | 16 XP, 0 Crédit, pas de victoire |
| Idem après deux tours complets, restant strictement en tête | Victoire par forfait (inchangé) |
| Le restant n'a fait aucune action manuelle | Non admissible, 0 XP |

### T-E2 — Règle 3

| Cas | Attendu |
|---|---|
| 3 joueurs, décideur désigné absent, remplaçant absent | Annonce neutralisée : aucun point, carte non révélée ; compteurs d'inactivité inchangés ; l'annonce compte comme action manuelle de l'auteur |
| 4 joueurs, décideur absent, premier remplaçant absent, dernier adversaire présent | Le dernier adversaire décide, avec un délai entier |
| 4 joueurs, trois adversaires absents | Un seul connecté : suspension (D-93), pas de neutralisation |
| Duel, adversaire absent | Suspension (règle 4) |
| Annonce neutralisée d'une vérité, puis d'un bluff | Messages réseau **identiques** (forme, taille, moment) |
| Mort subite, finaliste décideur absent, aucun autre finaliste disponible | Suspension jugée sur les finalistes (règle 6), puis clôture |

### T-C — Confidentialité (deux clients au moins)

| Cas | Attendu |
|---|---|
| Vérité crue puis bluff cru, vus du décideur et d'un spectateur | Mêmes messages, même taille, même délai ; aucune différence d'animation ni de son |
| Inspection des objets répliqués pendant une partie | Aucune main, aucune valeur de carte cachée, aucun point secret dans `Workspace`, les attributs ou `ReplicatedStorage` |
| Cartes des autres joueurs sur mon client | Dos seulement ; aucune face chargée avant un défi |
| Reconnexion | Le joueur reçoit l'état public, puis **son** état privé seulement |
| Journal public | Jamais « bluff réussi » |

### T-S — Robustesse du serveur

| Cas | Attendu |
|---|---|
| Action hors de son tour, hors phase, avec un ancien identifiant de partie | Ignorée |
| Carte absente de la main, valeur hors de la liste | Ignorée |
| Clics répétés, deux décisions envoyées | Une seule acceptée |
| Deux joueurs sur la dernière place | Un seul assis |
| Ancien chronomètre après la fin de la partie | Sans effet |
| Réapparition du personnage pendant une partie | La partie continue ; rien n'est relancé |
| Partie au-delà de la durée maximale | Annulée, table nettoyée |
| Arrêt du serveur | Parties annulées proprement |

### T-E3, T-E6, T-E8 — Vérifications simples

- **T-E3** : après chaque essai, le journal des versements simulés montre zéro appel aux récompenses réelles ; les profils de test ne changent pas.
- **T-E6** : chronométrer quelques parties à 2, 3 et 4 clients et comparer aux durées du modèle (110, 157 et 201 s).
- **T-E8** : départ quand tous sont prêts ; retrait pendant le décompte ; revanche à trois avec rotation inversée.

## 5. Ce que ces tests ne remplacent pas

| Besoin | Pourquoi les tests ne suffisent pas |
|---|---|
| Vrais joueurs | Compréhension, plaisir, délais ressentis, lenteur réelle des téléphones |
| Vrai réseau | Coupures réelles, latence, reconnexions |
| Deux à quatre vrais clients, téléphone, manette | Intervention du propriétaire (comme K-56 et K-57) |
| Économie | Aucune récompense avant B7 |
| Entente à trois, critère de 1,25 | Risque connu et indicateur de surveillance (D-119) |

## 6. Méthode

- Passerelle Studio `TestTablesCroupier` (module `Diagnostic`), sur le modèle des passerelles existantes ([[Tests et passerelles Studio]]).
- Profils de test isolés ; `ModeTestStudio` activé pendant l'essai seulement, puis désactivé avant la sauvegarde.
- Chaque compte rendu sépare ce qui a été **testé**, **simulé** et **non vérifié**. Un joueur simulé par la passerelle n'est jamais présenté comme un vrai client.
