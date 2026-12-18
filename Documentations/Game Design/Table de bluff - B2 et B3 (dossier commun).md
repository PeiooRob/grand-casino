---
type: game-design
statut: propose
maj: 2026-12-19
source: message du propriétaire du 18/12/2026 (D-116 à D-120) ; Décisions validées D-82 à D-120 ; maquettes de B2 ; notes B2-01 à B2-08 et B3-01 à B3-06
tags: [grand-casino, game-design, architecture, systeme/cartes, multijoueur, statut/propose]
---

# Table de bluff — B2 et B3 (dossier commun)

Retour : [[Feuille de route]] · [[Décisions validées]] (D-116 à D-120) · étape précédente : [[Table de bluff - Dernières décisions et organisation de B2 à B7 (proposition)]].

> [!important] Statut au 18/12/2026
> - **B2 et B3 sont faits**, dans un dossier commun, comme autorisé par D-120. **Validation du propriétaire attendue.**
> - C'est un dossier de **conception** : règles, maquettes, propositions visuelles, architecture. **Rien n'est programmé.**
> - **Aucune modification dans Roblox Studio** ; aucun script du jeu, aucun profil, aucun réglage de l'Économie V2 n'a changé ; l'Aile Prestige n'est pas touchée ; aucun achat, aucun téléversement. La place reste en version 517.
> - **B4 et B5 ne sont pas commencés** : ils attendent une autorisation ([[B3-06 Autorisations nécessaires]]).
> - Aucune nouvelle campagne de simulations (D-115).

## 1. Ce que contient le dossier

### B2 — règles, maquettes et propositions

| Note | Contenu |
|---|---|
| [[B2-01 Règles consolidées et cas particuliers]] | La règle pour le joueur, la règle de référence, les dix règles de clôture, le statut final de chaque joueur |
| [[B2-02 Interfaces et maquettes]] | Les 32 écrans, l'organisation de l'écran, téléphone, tablette, manette, ce qui est réalisable dans Roblox |
| [[B2-03 Direction artistique et propositions visuelles]] | Victoria, le deuxième maître de jeu, la table, les cartes, le salon |
| [[B2-04 Signalétique et guidage]] | Totem, lutrin, parcours guidé, repères |
| [[B2-05 Lexique et noms publics]] | Lexique validé ; six propositions de noms |
| [[B2-06 Pré-examen de conformité Roblox]] | Sources officielles relues le 18/12/2026, risques, mesures |
| [[B2-07 Après le plafond (proposition Q-25)]] | Solution proposée, **non validée** |
| [[B2-08 Différences avec le simulateur et tests ciblés]] | Écarts volontaires et plan de tests de B4 |

### B3 — architecture et autorisations

| Note | Contenu |
|---|---|
| [[B3-01 Architecture du moteur TablesCroupier]] | Modules, responsabilités du serveur et du client, interface des règles |
| [[B3-02 Confidentialité, réseau et protections]] | Qui voit quoi, protocole, abus, doubles versements, étude des stockages |
| [[B3-03 Déconnexions, erreurs et restauration]] | Déconnexions, pannes, retour en arrière |
| [[B3-04 Contrat entre le décor et le moteur]] | Noms et repères qu'une table doit porter |
| [[B3-05 Performances, modules et exports]] | Budget pour 60 à 80 joueurs, organisation, exports |
| [[B3-06 Autorisations nécessaires]] | Liste précise, étape par étape |

### Synthèse

[[B2-B3 Décisions restantes]] : tous les choix encore ouverts, regroupés.

## 2. Les maquettes

- Dossier : `Assets/UI/Table de bluff/maquettes-B2/`. Ouvrir `index.html` ; tout fonctionne hors ligne.
- Une application de **32 écrans**, en versions ordinateur, téléphone, tablette et manette, avec une **partie jouable** de démonstration.
- Quatre planches de propositions : maîtres de jeu, table et cartes, salon, signalétique.
- Les maquettes de B0 (`maquettes-B0/`) ne sont pas modifiées.

> [!warning] Deux précautions de lecture
> - Les dessins sont des **intentions**, pas des rendus de Roblox Studio. Ils n'emploient que des formes réalisables avec des pièces simples, mais le rendu réel sera jugé sur captures, en B5.
> - Dans la partie jouable, les adversaires sont simulés **par la page**. Dans le jeu, aucun ordinateur ne joue dans les véritables parties (D-84, D-99).

## 3. L'archive

`Grand-Casino-Bluff-B2-B3.zip`, sur le bureau du PC : sa page d'accueil donne accès aux maquettes, aux planches et à toutes les notes ci-dessus, converties en pages hors ligne. Elle est fabriquée par `Tests/Table de bluff/B2-B3/construire_dossier_b2_b3.py` (voir `Tests/Table de bluff/B2-B3/LISEZ-MOI.md`), qui réutilise le convertisseur de B0 sans le modifier.

| Dans l'archive | Contenu |
|---|---|
| Page d'accueil, à la racine | Le jeu, les propositions visuelles, les décisions, B2, B3 |
| `maquettes/` | Copie des maquettes de B2 (14 fichiers), avec un lien de retour vers l'accueil |
| `documents/` | Les 16 notes du dossier, converties, et les décisions D-116 à D-120 recopiées |
| `LISEZ-MOI.txt` | Mode d'emploi court |

Contrôle fait le 19/12/2026, **après extraction dans un dossier vide** : 33 fichiers, tous identiques aux fichiers fabriqués (empreintes SHA-256) ; 24 pages ; tous les liens relatifs suivis (plus de 300), dont ceux qui ouvrent un écran précis ; aucune ressource en ligne ; aucun chemin du PC ni donnée personnelle. Les contrôles des maquettes (§ 6) ont été rejoués sur cette copie extraite.

L'archive n'est pas dans le dépôt : le dépôt en contient toutes les sources.

## 4. Ce qui est décidé, proposé, reporté

| Sujet | État |
|---|---|
| Règles du jeu, rotation, départage, mort subite A | ✅ D-85, D-87, D-97, D-108 |
| Inactivité, déconnexions, dix règles de clôture | ✅ D-93, D-105, D-118 (règles 2 et 3 changées) |
| Lexique ; aucun effet de victoire payant en V1 | ✅ D-116 |
| Une table au jalon 1, deux avant publication, compatible avec quatre | ✅ D-116 |
| Accès aux étages 1 à 3 dès la première connexion | ✅ D-116 ; **réalisation A1 sur autorisation séparée** |
| Organisation : B4 et B5 en parallèle, jalon 1 sans récompenses, B6, puis B7 et A1 | ✅ D-120 |
| Nom public, variantes de Victoria, deuxième maître de jeu, table, feutre, cartes, travaux du salon | 💡 propositions à choisir |
| Précisions d'écriture des règles 2 et 3, départ, décompte, revanche, retour après déconnexion | 💡 à confirmer |
| Après le plafond (Q-25) | 💡 proposition non validée |
| Délais, seuils d'admissibilité, grille, XP, plafond, franchise | ⏳ provisoires |
| Récompenses, statistiques, stockages, plafond | Reportés à B7 🔒 |
| Entraînement, tutoriel 3D, totem dynamique | **Après le deuxième jalon** (D-120) — prévus, non oubliés |
| Joker de défi | Maquette, désactivé par défaut (D-114, D-119) |

## 5. Points d'attention signalés par ce dossier

| Point | Où |
|---|---|
| Le salon tient **trois postes** de jeu, pas quatre tables de bluff plus le Contrat secret | [[B2-03 Direction artistique et propositions visuelles]], § 5 |
| Aucune carte ne doit avoir de face dans la 3D chez les autres joueurs : les mains se lisent dans l'interface | [[B3-02 Confidentialité, réseau et protections]], § 2 |
| Les graines du simulateur ne donnent pas les mêmes donnes en Luau : les parties de référence transportent la donne | [[B2-08 Différences avec le simulateur et tests ciblés]], § 3 |
| Le retour d'un joueur reconnecté demande de le replacer sur son siège | [[B3-03 Déconnexions, erreurs et restauration]], § 1 |
| Risque d'interprétation de « casino-style mechanics » par la modération ; expérience réservée aux 13 ans et plus selon la page lue | [[B2-06 Pré-examen de conformité Roblox]] |
| Sans le lot A1, un joueur de niveau inférieur à 10 ne peut pas monter au 2e étage | [[B2-04 Signalétique et guidage]], § 7 |

Aucun de ces points n'est bloquant pour B4 ni B5.

## 6. Testé, simulé, non vérifié

- ✅ **Testé** (maquettes seulement, navigateur sans affichage) : 32 écrans × 4 appareils = 128 combinaisons, 0 erreur de script, 0 débordement ; 300 parties automatiques de la démonstration sans incohérence de règle (rejouées le 19/12/2026 sur la copie extraite de l'archive : 273 victoires, 26 partages, 1 exclusion, 53 morts subites) ; archive extraite dans un dossier vide, fichiers et liens contrôlés (§ 3) ; pages de lecture regardées en largeur d'ordinateur et de téléphone (390 px).
- 👁 **Regardé** : captures des écrans clés et des quatre planches.
- ♻️ **Repris sans nouveau calcul** : chiffres des simulations de B1 bis, B1 ter et B1 quater.
- ⚠️ **Non vérifié** : tout ce qui touche Roblox Studio (rendu, polices, nombre de pièces, performances, diffusion en continu) ; tout essai sur un vrai téléphone, une vraie tablette ou une vraie manette ; la page du centre d'aide de Roblox (accès refusé) ; la disponibilité des noms publics ; la proposition Q-25, qui n'a pas été simulée.

## 7. Suite

1. **Validation de B2 et B3** par le propriétaire, avec ses choix ([[B2-B3 Décisions restantes]]).
2. Sur autorisation : **B4 et B5 en parallèle**, jusqu'à la première table jouable dans le casino, **sans récompenses** (jalon 1).
3. B6 : finition visuelle, sonore et interactive (jalon 2).
4. B7 et A1 : économie, accès, deuxième table, essais réels.
5. Après le jalon 2 : entraînement, tutoriel, totem dynamique.

Skills appliqués pour ce dossier : `roblox-architecture`, `roblox-networking`, `roblox-security-economy` (B3) ; `casino-game-designer`, `roblox-game-ux`, `roblox-input`, `roblox-ui-maker` avec la direction artistique de GRAND CASINO, `premium-world-builder` et `grand-casino-ajout-decor` (B2).
