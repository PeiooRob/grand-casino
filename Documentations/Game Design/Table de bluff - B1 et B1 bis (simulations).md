---
type: game-design
statut: propose
maj: 2026-12-19
source: dossier de reprise du Mac (transmission C1 à C15 actualisée, RAPPORT_B1, RAPPORT_B1_bis, contrôles complémentaires) ; D-82 à D-99 ; contrôles d'intégration faits sur le PC le 17/12/2026
tags: [grand-casino, game-design, systeme/cartes, multijoueur, statut/propose]
---

# Table de bluff — B1 et B1 bis (simulations)

Retour : [[Feuille de route]] · [[Table de bluff - B0 (dossier de conception)]] · [[Décisions validées]] (D-82 à D-99).

> [!caution] Nature — simulations hors du jeu, rien n'est programmé
> - B1 et B1 bis ont été faits **sur le Mac**, les 16 et 17/12/2026, **hors du dépôt et hors de Roblox Studio**, sans le dossier B0.
> - Ce sont des **simulations Python** : joueurs à règles simples, durées issues d'un modèle. **Aucune partie réelle, aucun test dans Studio.**
> - Les fichiers ont été copiés dans le dépôt le 17/12/2026 (D-99) : `Tests/Table de bluff/B1/`.
> - ~~**B2 n'est pas commencé.** Il attend les arbitrages du propriétaire ([[B1-03 Arbitrages avant B2 et défauts des simulations]]) et son accord explicite.~~ Arbitrages tranchés le 18/12/2026 (D-104 à D-119) ; **B2 et B3 faits le 19/12/2026** (D-120), validation attendue : [[Table de bluff - B2 et B3 (dossier commun)]].
> - **Suite du 17/12/2026 (D-100)** : étude B1 ter faite sur le PC, dans une copie de travail distincte. Ce dossier-ci reste l'historique, **non modifié** : [[Table de bluff - B1 ter (vérification et corrections)]].

## 1. Les documents

| Document | Contenu |
|---|---|
| [[B1-01 Réconciliation B0 et B1]] | Ce qui concorde, ce qui se contredit, ce qui est dépassé dans B0, ce qui manque |
| [[B1-02 Décisions C1 à C15 et statuts]] | Chaque décision du Mac avec son statut : définitive (numéro D), provisoire, simple recommandation |
| [[B1-03 Arbitrages avant B2 et défauts des simulations]] | Les neuf arbitrages, les deux défauts des simulations, les décisions de B0 encore ouvertes |

**Sources d'origine, copiées sans réécriture** (dossier `Tests/Table de bluff/B1/grand-casino-B1/`) :

| Fichier | Contenu |
|---|---|
| [[Transmission-C1-C15-actualise-Mac]] | Décisions C1 à C15, corrections mathématiques, protocole, conformité, risques, autorisations, lots ; résultats de B1 et B1 bis au § 16 |
| [[RAPPORT_B1]] | Rapport B1 (16/12/2026) : étapes 0 à 9 |
| [[RAPPORT_B1_bis]] | Rapport B1 bis (16 et 17/12/2026) : compléments, règles recommandées, arbitrages |
| `Rapport-B1-bis.html` | Le même rapport, avec graphiques, lisible hors ligne dans un navigateur |
| `README.md` | Commandes pour rejouer les calculs |
| `resultats/`, `resultats_bis/`, `log_*.txt` | 726 fichiers de résultats bruts et les journaux |

Fiche de la copie, masquage et empreintes : `Tests/Table de bluff/B1/LISEZ-MOI.md` et `EMPREINTES.md`.

## 2. Les lots (numérotation du Mac, retenue le 17/12/2026)

Le propriétaire a demandé de **conserver la numérotation du Mac** (D-99). L'ancien découpage de [[B0-11 Découpage B0 à B7]] et de l'audit préalable est dépassé ; la correspondance figure dans B0-11.

| Lot | Contenu | Où | État |
|---|---|---|---|
| B0 | Dossier de conception : audits, premières simulations, 20 maquettes, plan technique | PC | ✅ fait (D-81) |
| B1 | Simulations et calculs ; rapport chiffré avec intervalles | Mac, hors Studio | ✅ fait |
| B1 bis | Compléments : experts, rotation, mort subite, expirations, ententes, forfait, économie | Mac, hors Studio | ✅ fait ; ~~deux défauts à corriger~~ deux défauts corrigés dans l'étude B1 ter |
| B1 ter (nom de travail) | Vérification des décisions, correction de K-64 et K-65 dans les simulations, nouvelle campagne, rapport : [[Table de bluff - B1 ter (vérification et corrections)]] | PC, hors Studio | ✅ fait le 17/12/2026 (D-100) ; **validation du propriétaire attendue** |
| **B2** | Règles définitives ; spécification ; maquettes HTML ; propositions visuelles de Victoria ; pré-examen de conformité du bluff | Documents et maquettes | 🔒 **non commencé** : arbitrages, puis accord |
| B3 | Architecture et dossier d'autorisations (moteur, réseau, confidentialité, stockages, `Profils`, `Statistiques`, accès) ; plan d'essais | Documents | 🔒 après B2 |
| B4 | Moteur `TablesCroupier` et règles côté serveur, sans décor ; clients simulés ; audit des fuites ; premiers essais de sauvegarde sur profils isolés | Studio | 🔒 après les autorisations de B3 |
| B5 | Salon du 2e étage ; table 3D ; Victoria (maquette) ; signalétique ; totem dynamique ; guidage | Studio | 🔒 |
| B6 | Interfaces ; tutoriel en trois niveaux ; entraînement ; notifications ; accessibilité ; téléphone et manette | Studio | 🔒 |
| B7 | Branchement de l'économie, des séries, des missions et de la file ; déconnexions ; essais à plusieurs vrais clients ; audit de conformité | Studio, puis essais du propriétaire | 🔒 |
| A1 | Accès libre aux étages 0 à 3 ([[B0-02 Accès aux étages]]) | Studio | 🔒 lot séparé, **autorisation technique séparée** (D-81, D-99) |

Chaque lot démarre **seulement sur accord** du propriétaire.

## 3. Ce que montrent les simulations (résumé)

Chiffres simulés, donnés pour 2, 3 et 4 joueurs. Détail et intervalles : [[RAPPORT_B1_bis]].

- **Le cœur des règles tient.** Le décideur tournant est nettement plus équitable que le décideur fixe. « Croire » rend l'expiration volontaire non rentable. Le forfait C avec prorata est la seule option qui respecte les neuf invariants.
- **Égalités.** Après les deux critères de départage : 16,5 / 24,0 / 26,1 %. Avec une mort subite d'un tour (A) : 7,6 / 11,3 / 12,3 %. Avec deux tours au plus (B) : 3,6 / 5,3 / 5,6 %.
- **Habileté.** Aucune stratégie fixe ne résiste à tout. Un joueur qui s'adapte (profil H6) bat tous les profils purs après quelques parties : au moins 88 %, et 97,7 % contre le hasard.
- **Valeur à l'honneur.** Aucune variante ne passe les seuils : abandonnée pour la V1.
- **Paquet.** 24 cartes et mains échangées : aucun gain mesurable.
- **Économie.** La grille 150/340/600 donne 2 097 / 2 377 / 2 483 Crédits par heure au rythme typique. Les parties éclair et le nourrissage entre comptes complices sont les deux abus à contenir.
- **Ententes à 3 joueurs.** Une paire complice réduit la part de l'inconnu à 60-68 % de ce qu'elle serait sans entente.

## 4. Ce qui reste à faire avant B2

1. ~~**Corriger les deux défauts des simulations**, sur une copie, avec les résultats avant et après.~~ Voir [[B1-03 Arbitrages avant B2 et défauts des simulations]] et [[Problèmes connus]] (K-64, K-65). ~~**Non corrigés à ce jour**, à la demande du propriétaire.~~ **Fait le 17/12/2026 (D-100)** dans l'étude B1 ter, sur une copie de travail : [[Table de bluff - B1 ter (vérification et corrections)]]. **Validation du propriétaire attendue.**
2. **Trancher les neuf arbitrages**, un par un. **Aucun n'est validé définitivement.** L'étude B1 ter y ajoute dix points d'arbitrage (A à J).
3. **Trancher les décisions de B0 encore ouvertes** : N2, N3, N5, N7 et N8, plus les points nés de la réconciliation.
4. **Accord explicite du propriétaire pour B2.**

## 5. Testé, simulé, non vérifié

- ✅ **Vérifié sur le PC le 17/12/2026** :
  - copie complète (783 fichiers) ; 780 empreintes identiques, 3 fichiers masqués ;
  - 30 scripts sans erreur de syntaxe ;
  - rapport HTML et transmission régénérés à l'identique, aux fins de ligne près ;
  - non-régression rejouée : 2 400 parties sur 2 400 ;
  - contrôle complémentaire rejoué : sortie identique à celle fournie, donc **les deux défauts sont reproduits**.
- 🧮 **Simulé sur le Mac, non refait sur le PC** : toutes les études de B1 et B1 bis (environ 30 minutes de calcul).
- ⚠️ **Non vérifié** :
  - aucune vraie partie, aucune durée mesurée, rien dans Studio ;
  - les mots exacts du propriétaire dans la conversation du Mac ne sont pas disponibles sur le PC : les décisions sont inscrites d'après la transmission ;
  - l'empreinte du ZIP d'origine du Mac (ce ZIP n'est pas sur le PC) ;
  - ~~l'effet chiffré des deux défauts sur les résultats déjà produits.~~ Mesuré le 17/12/2026 par l'étude B1 ter : 342 études de B1 bis sur 359 identiques après correction de K-65, écart maximal 0,28 point ; partie économique rechiffrée après correction de K-64.
