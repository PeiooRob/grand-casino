---
type: decision
statut: propose
maj: 2026-12-18
source: D-83, D-92, D-99, D-116, D-120 ; B1-02 § 4 (liste de la transmission) ; note « Dernières décisions et organisation de B2 à B7 » § 6 ; CLAUDE.md § 2
tags: [grand-casino, decisions, autorisations, systeme/cartes, statut/propose]
---

# B3-06 — Autorisations nécessaires pour les étapes suivantes

Retour : [[Table de bluff - B2 et B3 (dossier commun)]] · [[B2-B3 Décisions restantes]].

> [!caution] Aucune de ces autorisations n'est donnée
> - Demande du propriétaire (D-120) : « la liste précise des autorisations nécessaires pour les étapes suivantes ».
> - **B4 et B5 ne commencent pas sans son accord** (« Aucun lancement de B4 ou B5 sans mon autorisation »).
> - Chaque réalisation technique sur les accès, les stockages, `Profils`, `Statistiques`, le totem du hall et Victoria attend une **autorisation séparée** (D-99).
> - Les règles du projet restent en vigueur partout : rien n'est détruit, rien n'est publié, aucun commit ni push par Claude, profils de test isolés.

## 1. Pour B4 — le moteur

| N° | Autorisation demandée | Ce que cela touche | Retour en arrière |
|---|---|---|---|
| B4-1 | Créer les dossiers et modules **nouveaux** `TablesCroupier` (`ReplicatedStorage`, `ServerScriptService`) et `ClientTablesCroupier` (`StarterPlayerScripts`) | Aucun script existant | Désactiver le script d'entrée |
| B4-2 | Créer la passerelle Studio `TestTablesCroupier` (joueurs simulés, donne imposée en Studio seulement) | Studio uniquement | Désactivation |
| B4-3 | Poser une **table d'essai** provisoire pendant les essais, retirée avant chaque sauvegarde | Rien de permanent | — |
| B4-4 | Activer `ModeTestStudio` **pendant les essais seulement**, avec des profils isolés ; le désactiver avant la sauvegarde | Aucun profil réel | — |
| B4-5 | Exporter du simulateur un jeu de **parties de référence** dans `Tests/Table de bluff/` | Dépôt (documentation et tests) ; aucune campagne | — |
| B4-6 | Sauvegarder la place à chaque étape, **sans publier** | Nouvelles versions | Version 517 |
| B4-7 | Exporter les nouveaux scripts vers `Scripts/` (copie en lecture seule) | Dépôt | — |

Aucune récompense, aucune écriture dans les profils, aucune modification de l'Économie V2.

## 2. Pour B5 — le décor, la table et Victoria

| N° | Autorisation demandée | Ce que cela touche | Retour en arrière |
|---|---|---|---|
| B5-1 | Faire le **relevé** du salon des cartes dans Studio (lecture seule) | Rien | — |
| B5-2 | **Ranger** dans `ServerStorage.Bluff_Retires` les quatre tables solo du salon (`TableCartes_huit_americain` × 2, `TableCartes_rami` × 2), la statue et le tapis central (D-83) | Salon des cartes seulement ; les 20 tables solo de la salle de jeux restent | `Bluff_Bascule.Restaurer()` |
| B5-3 | Construire la **table 1** au centre du salon, avec lutrin, plaque et arc des spectateurs, dans un dossier dédié | Salon des cartes | Bascule |
| B5-4 | Choisir le **niveau de travaux** : table seule, ou salon habillé (mur nord, pilastres, sol, appliques, enseigne) | Salon des cartes ; rien en dehors | Bascule |
| B5-5 | Créer une **Victoria provisoire** sans ressource importée (voie 1) | Un personnage dans le salon | Bascule |
| B5-6 | Ajouter **une lumière** par table, étiquetée `LumiereCasino` | Budget de lumières du casino | Bascule |

⚠️ À vérifier pendant le relevé (B5-1), avant de ranger quoi que ce soit : que les jeux des quatre tables solo du salon restent bien jouables ailleurs.

Non demandé en B5 : aucun achat, aucun téléversement, aucune dépense de Robux, aucune modification hors du salon.

## 3. Pour B6 — la finition

| N° | Autorisation demandée | Remarque |
|---|---|---|
| B6-1 | Remplacer l'interface simple par les écrans de B2 | Nouveaux modules seulement |
| B6-2 | Animer le maître de jeu (repos, gestes calculés) | Si une animation doit être **créée et enregistrée comme ressource**, c'est un téléversement : accord séparé |
| B6-3 | Sons | Sons déjà présents dans le jeu en priorité ; tout nouveau son téléversé demande un accord séparé |
| B6-4 | Vêtements sur mesure ou articles du catalogue pour Victoria (voies 2 et 3) | Seulement si le propriétaire choisit ces voies ; chaque article vérifié, aucun achat sans accord |

## 4. Pour B7 et A1 — une autorisation par ligne

| N° | Autorisation | Ce que cela touche |
|---|---|---|
| B7-1 | Résultat « neutre » dans `Statistiques` | Script existant, archivé avant modification |
| B7-2 | Nouveaux champs du profil : parties appliquées, compteurs (plafond, O4r, XP), protection de 24 h, réglages | `Profils`, avec migration ; profils réels |
| B7-3 | Nouveaux stockages : registre des adversaires (`MemoryStore`), file de résultats en attente | Nouveaux stockages |
| B7-4 | Brancher les versements (`Recompenses.Donner`, `DonnerDistinct`) | Crédits et XP réels |
| B7-5 | Grille, barème d'XP, plafond, franchise : valeurs définitives | Économie de la table ; l'Économie V2 ne change pas |
| B7-6 | Solution « après le plafond » (Q-25) | Validation de la proposition, puis réalisation |
| B7-7 | Missions : ajouter le Bluff aux jeux de cartes, série globale, parties nulles | `Missions` |
| B7-8 | Deuxième table et deuxième maître de jeu | Salon des cartes |
| A1-1 | Accès : marque réversible dans `CasinoConfig.ZONES` et scripts liés (`Zones`, `AscenseursCabines`, `ClientZones`, `ClientAscenseursCabines`), archivés avant | Règles d'accès des étages 1 à 3 |
| A1-2 | Retrait ou adaptation des panneaux de niveau des étages | Décor des paliers |

## 5. Après le deuxième jalon

| N° | Autorisation | Remarque |
|---|---|---|
| S-1 | Affichage dynamique du **totem du hall** | Le hall a une esthétique définitive (D-79) : nécessité fonctionnelle à confirmer |
| S-2 | Tutoriel 3D avec Victoria | Aucune récompense |
| S-3 | Entraînement contre Victoria | Aucune récompense ; aucun ordinateur dans une vraie partie |
| S-4 | Mémorisation permanente des réglages et du tutoriel | Profils |

## 6. Ce qui revient au propriétaire seul

| Sujet | Pourquoi |
|---|---|
| Essais à plusieurs vrais clients, sur téléphone, à la manette ; écoute des sons | Les outils ne peuvent pas le faire |
| Questionnaire de classification de Roblox | Déclaration du propriétaire ([[B2-06 Pré-examen de conformité Roblox]]) |
| Publication du jeu | Jamais faite par Claude |
| Commit et push | Faits avec GitHub Desktop |
| Tout achat, téléversement payant ou dépense de Robux | Décision du propriétaire |

## 7. Ce qui n'est demandé nulle part

- Aucune modification de l'Aile Prestige ni de l'Arena Royale.
- Aucune modification des paramètres de l'Économie V2, du Rebirth ni des seuils de Prestige.
- Aucune modification de `CartesMulti` ni des jeux de cartes existants.
- Aucune modification des 20 tables solo de la salle de jeux.
- Aucun changement des conditions de Neon District, du Vault, de l'étage VIP ni du toit.

## 8. Demande groupée pour démarrer

Pour lancer **B4 et B5 en parallèle** jusqu'au jalon 1 (première table jouable, sans récompenses), il faut l'accord sur les lignes **B4-1 à B4-7** et **B5-1 à B5-6**, avec le choix du niveau de travaux (B5-4). Tout le reste peut attendre.
