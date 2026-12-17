---
type: architecture
statut: propose
maj: 2026-12-17
source: [[Table de bluff - Audit préalable]] ; copie Scripts/ (index du 16/12/2026) ; dossier GRAND-CASINO.md § 04, 05, 08, 11, 13 ; D-01, D-02, D-79 à D-81
tags: [grand-casino, architecture, systeme/cartes, statut/propose]
---

# B0-01 — Audit technique complet

Retour : [[Table de bluff - B0 (dossier de conception)]].

> [!warning] Mise à jour du 17/12/2026 — note conservée comme historique
> Le relevé technique reste valable. Trois points sont dépassés ou inexacts :
> - § 3, point 6 : il existe déjà deux personnages non joueurs, Vincent (`BoutiquePNJ`) et Alfred (`LoungeVIP`) ; il n'existe toujours aucun croupier ;
> - § 4, ligne 9 : le croupier ne reprend plus la main d'un joueur parti. Le siège est réservé 30 s et **aucun ordinateur ne joue à sa place** (D-93) ;
> - les numéros de lots cités (A1, B2, B4…) sont ceux de l'ancien découpage : la numérotation du Mac est retenue (D-99).
>
> Détail : [[B1-01 Réconciliation B0 et B1]].

> [!note] Base
> Cet audit **complète** [[Table de bluff - Audit préalable]] (validé dans ses conclusions générales, D-81). Il n'en reprend que l'essentiel et ajoute ce qui a été vérifié pendant B0. Lecture seule : aucun script, objet ou profil modifié.

## 1. Sources relues pendant B0

| Source | Vérifié |
|---|---|
| Dossier d'instructions, sections 04, 05, 08, 11, 12, 13 (version texte) | ✅ relu ; la version PDF n'a pas été lue (⚠️) |
| [[Économie V2]] et `EconomieConfig` (en entier) | ✅ |
| `Zones`, `ClientZones`, `ClientAscenseursCabines`, `AscenseursCabines`, `CasinoConfig.ZONES` | ✅ (voir [[B0-02 Accès aux étages]]) |
| `CartesMulti` (lignes 20-54, 277-714), `Recompenses` (100-189), `Statistiques` (25-119) | ✅ |
| Studio version 517 : 2e étage, barrières, scripts contenant « zone » | ✅ lecture seule |
| Bonnes pratiques Roblox (outil `get_best_practices`, 16/12/2026) | ✅ |

## 2. Systèmes réutilisables (rappel)

| Élément | Réutilisation dans `TablesCroupier` |
|---|---|
| Siège atomique (`CartesMulti.asseoir`, l. 316-345) | Procédé recopié |
| Identifiant de partie + garde `finie` + délai qui vérifie l'identifiant (l. 417) | Procédé recopié |
| Limite de débit 12 / s | Procédé recopié |
| Gains simulés, vitesse, passerelle Studio | Procédé recopié (`TestTablesCroupier`) |
| `Recompenses.Donner(..., "arcade:bluff")` | Appelé tel quel (rendement V2) |
| `Statistiques.FinPartie` → missions, événements, « Meilleure série » | Appelé tel quel, sauf pour les ex æquo |
| Profils isolés, `ModeTestStudio` | Pour tous les essais |
| Palette et polices des interfaces récentes (`ClientAscenseursCabines`) | Référence de style |

## 3. Contraintes vérifiées

1. **XP sans crédits** : `Recompenses.Donner` ne verse aucune XP si les crédits sont nuls (l. 158 et 185). L'XP de participation des perdants passe donc par un autre chemin (`Progression`, ou `DonnerDistinct` qui échappe au rendement) : décision C5.
2. **Séries** : `Statistiques.FinPartie(joueur, jeu, victoire, …)` remet la série à 0 à toute non-victoire (l. 52). Pour qu'un ex æquo garde son compteur sans toucher ce module commun : ne pas l'appeler pour lui (C7).
3. **Accès** : les jeux ne vérifient pas le niveau ; seul l'étage protège. Après D-81 (lot A1), la table n'a **aucune** vérification d'accès à faire.
4. **Lumières** : étiquette `LumiereCasino`, ≤ 1 par table.
5. **Hall figé (D-79)** : le panneau « Tables ouvertes » peut être **branché** (affichage), pas redessiné.
6. **Aucun croupier, personnage non joueur, animation de distribution ni caméra de table** n'existe dans le projet : tout est à créer (B4).

## 4. Contradictions et écarts avec le cahier des charges

| # | Cahier des charges | Constat B0 | Suite |
|---|---|---|---|
| 1 | Table au 2e étage, **niveau 10** requis | D-81 rend les étages 0 à 3 libres | Résolu par le propriétaire ; plan A1 |
| 2 | Scores publics mis à jour **à la fin de chaque tour** | À 2 joueurs, cela révèle aussitôt le bluff accepté (un seul autre joueur a pu marquer en privé) | C8 |
| 3 | Hypothèse « bluffer et défier 1 fois sur 3 » | Juste à 2 joueurs, **fausse à 3 et 4** (20-25 % / 40-43 %) | Information ; aide de jeu |
| 4 | Règles du § 05 | Le clic au hasard y est **aussi efficace** que la moyenne : contraire à l'objectif « difficile à maîtriser » | N1 (V2b + départage) — changement de règle à valider |
| 5 | Ex æquo : **une récompense partagée** | Égalités dans 24 à 35 % des parties | Départage proposé (C6, N1) |
| 6 | Ex æquo garde sa série | `Statistiques` ne le permet pas sans modification | C7 (ne pas appeler pour l'ex æquo) |
| 7 | Joueur seul : la table attend | Sous 5 joueurs sur le serveur, presque aucune partie | Mode Apprentissage séparé (C3) — idée nouvelle |
| 8 | Participation = 1 tour personnel complet | Économie V2 actuelle des cartes à plusieurs : 3 coups et 30 s | Le moteur B applique le dossier, sans toucher `EconomieConfig.PARTIES` (paramètres propres dans `TablesCroupier.Config`) |
| 9 | Croupier qui reprend la main d'un joueur parti | Compatible ; l'ordinateur n'est **pas** un adversaire ajouté (D-81) | Coup automatique minimal (annonce vraie, « croire ») |

## 5. Choix d'architecture

Option B validée en principe (D-81) : voir [[B0-10 Plan technique]].

## 6. Non vérifié

- Scripts relus dans la copie `Scripts/` (index mis à jour le 16/12/2026) ; pas de relecture ligne à ligne dans Studio. Avant toute modification (lot A1, B2…), chaque script sera relu dans Studio (CLAUDE.md § 7).
- Version PDF du dossier.
- Comportement de `CartesMulti` à 2 vrais joueurs (jamais testé).
