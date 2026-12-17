---
type: feuille-de-route
statut: propose
maj: 2026-12-16
source: audit préalable § 12 ; D-81 ; dossier § 13
tags: [grand-casino, feuille-de-route, systeme/cartes, statut/propose]
---

# B0-11 — Découpage détaillé des lots B0 à B7

Retour : [[Table de bluff - B0 (dossier de conception)]].

> [!important] Règle
> Chaque lot commence **seulement sur accord** du propriétaire. Après chaque lot : arrêt du mode Play, sauvegarde de la place (sans publication), export des scripts, documentation, compte rendu. Le **plan d'accès aux étages** ([[B0-02 Accès aux étages]]) est un lot **séparé** (A1), indépendant de la table.

## A1 — Accès aux étages 0 à 3 (hors table, sur accord)

| Rubrique | Contenu |
|---|---|
| Objectifs | Appliquer D-81 : étages 0 à 3 libres, VIP et toit inchangés |
| Fichiers | `CasinoConfig`, `Zones`, `AscenseursCabines`, `ClientZones`, `ClientAscenseursCabines` |
| Systèmes réutilisés | Barrières `BarriereZone`, passerelle `TestZones` |
| Dépendances | Aucune ; peut précéder B2 |
| Difficulté | Faible à moyenne (5 scripts, logique simple) |
| Risques | Boucle de position oubliée ; textes restant « niveau requis » ; régression du VIP |
| Validation | Les essais du § 7 de B0-02 passent ; captures des frontons et des ascenseurs |
| Retour arrière | Archives `*_AvantD81Acces` ; retrait des marques `libre` |

## B0 — Dossier de conception (ce lot)

| Rubrique | Contenu |
|---|---|
| Objectifs | Audits, simulations, maquettes, plan, décisions |
| Fichiers | Documentation, `Tests/Table de bluff/B0/`, `Assets/UI/Table de bluff/maquettes-B0/`, ZIP sur le bureau |
| Difficulté | — |
| Validation | Revue du propriétaire ; 14 choix présentés un par un |
| Retour arrière | Rien de modifié dans le jeu |

## B1 — Règles pures et campagne de parties

| Rubrique | Contenu |
|---|---|
| Objectifs | Module `Regles/Bluff` sans Roblox, avec les règles validées (V0 ou V2b, départage, C6, C8) |
| Fonctionnalités | Distribution, annonces, décisions, scores privés et différés, départage, coup automatique, retrait, vues privée / publique / spectateur |
| Fichiers | `ReplicatedStorage.TablesCroupier.Regles.Bluff`, `Config` |
| Systèmes réutilisés | Aucun (pur) |
| Dépendances | Décisions C4, C6, C8, D-B1 |
| Difficulté | Faible |
| Risques | Écart avec la simulation Python |
| Tests | Tests Luau dans Studio (skill `rbx-unit-test`), 10 000 parties au hasard : aucune erreur, scores cohérents, mêmes statistiques que la simulation à ±1 point |
| Validation | Rapport chiffré |
| Retour arrière | Module isolé, non branché |

## B2 — Moteur de table et passerelle de test

| Rubrique | Contenu |
|---|---|
| Objectifs | `TablesCroupier` serveur : sièges, prêt, décompte, tours, délais, départs, confidentialité, nettoyage |
| Fichiers | `ServerScriptService.TablesCroupier/*`, `Remotes`, `Protocole` ; **une** table provisoire en zone de test |
| Systèmes réutilisés | Procédés de `CartesMulti` (recopiés), `Profils`, `ModeTestStudio` |
| Dépendances | B1 ; emplacement (C2) pour la table définitive, sinon zone de test hors casino |
| Difficulté | Élevée |
| Risques | Fuite d'information ; anciens délais ; double attribution de siège |
| Tests | Passerelle `TestTablesCroupier` avec joueurs simulés ; essais du § 3 de B0-09 sans interface |
| Validation | Journal d'essais, captures de la table provisoire |
| Retour arrière | Script désactivé ; table provisoire rangée dans `ServerStorage` |

## B3 — Interface client (PC, téléphone, tablette, manette)

| Rubrique | Contenu |
|---|---|
| Objectifs | Écrans validés en maquettes : main, annonce, décision, scores, historique, fin, attente |
| Fichiers | `ClientTablesCroupier/Interface`, `Commandes`, `Camera` |
| Systèmes réutilisés | Palette et polices de GRAND CASINO ; `ClientPremierePersonne` (fenêtres à ranger) |
| Dépendances | B2 ; maquettes validées |
| Difficulté | Élevée |
| Risques | Lisibilité sur téléphone ; conflits de commandes avec le déplacement |
| Tests | Simulateur d'appareils (`rbx-device-simulator-lua`), émulateur de manette ; captures 1920×1080, 1366×768, 844×390 |
| Validation | Captures comparées aux maquettes |
| Retour arrière | LocalScript désactivé |

## B4 — Croupier, animations, caméra, sons

| Rubrique | Contenu |
|---|---|
| Objectifs | Croupier animé et nommé, cartes 3D, réactions, effets de victoire de base, ambiance |
| Fichiers | `Croupier`, `Animations`, `Sons`, modèles du croupier |
| Systèmes réutilisés | Étiquette `LumiereCasino` ; nouvelle API audio |
| Dépendances | B2, B3 ; C11 (croupier) ; téléversement d'animations et de sons **sur accord** |
| Difficulté | Moyenne à élevée |
| Risques | Droits des animations ; animation qui trahit un bluff ; performances |
| Tests | Captures et vidéo ; mesure des durées identiques « croire vrai » / « croire bluff » |
| Validation | Vidéo vue par le propriétaire ; écoute des sons (intervention du propriétaire) |
| Retour arrière | Modules désactivables séparément |

## B5 — Économie en gains simulés

| Rubrique | Contenu |
|---|---|
| Objectifs | Brancher `Recompenses` en mode simulé ; mesurer durées et gains ; proposer les montants définitifs |
| Fichiers | `TablesCroupier/Recompenses`, `Statistiques`, `Config` |
| Systèmes réutilisés | `Recompenses.Donner`, rendement V2, `Statistiques.FinPartie`, missions |
| Dépendances | C5, C6, C7 |
| Difficulté | Moyenne |
| Risques | Double versement ; XP sans crédits ; série des ex æquo |
| Tests | Profils isolés, gains simulés, ententes simulées |
| Validation | Chiffres présentés **avant** activation des vrais gains |
| Retour arrière | Option `gainsSimules` ; aucun profil réel touché |

## B6 — Panneau « Tables ouvertes », apprentissage, intégration au 2e étage

| Rubrique | Contenu |
|---|---|
| Objectifs | Affichage branché sur le panneau du hall (décor inchangé, D-79), « Comment jouer ? », mode Apprentissage (si C3), installation définitive des tables (C2), notifications discrètes |
| Fichiers | Panneau (affichage seulement), modèles des tables, décor retiré → `ServerStorage` |
| Dépendances | C2, C3, C10, C14 ; méthode `grand-casino-ajout-decor` |
| Difficulté | Moyenne |
| Risques | Encombrement du 2e étage ; lumières au-delà de la limite |
| Tests | Collisions, passages (`PathfindingService`), captures de nuit |
| Validation | Captures avant / après |
| Retour arrière | `Bluff_Bascule` |

## B7 — Vrais essais multijoueurs

| Rubrique | Contenu |
|---|---|
| Objectifs | Essais à 2 puis 4 vrais clients ; reconnexion ; deux parties enchaînées ; téléphone, tablette, manette ; écoute |
| Dépendances | B1 à B6 ; **intervention du propriétaire** (comptes, appareils) |
| Difficulté | Organisation |
| Risques | Fuite d'information visible seulement à plusieurs |
| Validation | Grille d'essais signée par le propriétaire ; ajout à la [[Checklist avant publication]] |
| Retour arrière | Table désactivée en un réglage |
