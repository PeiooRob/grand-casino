---
type: architecture
statut: verifie
maj: 2026-12-09
source: ServerScriptService.Profils (lignes 1-90 lues le 09/12/2026), DOC_EconomieGrandCasino_V2, DOC_ArchitectureAilePrestige
tags: [grand-casino, architecture, systeme/economie, statut/verifie]
---

# Données des joueurs (profil)

Retour : [[Architecture - Vue d'ensemble]].

> [!danger] Règle 🔒
> Toutes les données existantes sont préservées. Aucun profil n'est jamais réinitialisé. Les tests utilisent des **profils isolés**. Le **profil réel du propriétaire n'est jamais utilisé pour tester**. Voir [[Règles permanentes de travail]].

## Stockage ✅

- DataStore principal : **`CasinoProfils_v1`**, une clé par joueur.
- Sauvegarde automatique toutes les **60 s**.
- **Verrou de session :**
  - champ `Verrou = { JobId, T }` ;
  - un verrou de plus de 10 min est considéré comme abandonné ;
  - un autre serveur ne peut ni charger ni écrire tant que le verrou est valide.
- Si le chargement échoue en ligne, **aucun profil par défaut n'est créé**. Le joueur est renvoyé, ce qui évite d'écraser des données.
- Les champs absents (nouvelles fonctionnalités) sont ajoutés par `Completer`, **sans modifier les valeurs existantes**.

## Profil par défaut ✅

Fonction `Profils.ParDefaut()`. Elle n'est utilisée que si aucune donnée n'existe :

| Champ | Valeur initiale | Remarque |
|---|---|---|
| `Version` | 1 | |
| `CreeLe` | date de création | |
| `Credits` | 1 000 (`EconomieConfig.CREDITS_DEPART`) | Versés une seule fois, à la création |
| `Xp`, `Niveau` | 0, 1 | |
| `Prestige` | 0 | |
| `Vip`, `Rang` | « Aucun », « Rookie » | `Vip` est un champ hérité de l'ancien statut VIP |
| `Inventaire`, `Equipe` | `{}` | Objets de la boutique |
| `Titres`, `TitreActif` | `{}`, « » | |
| `Quotidien` | `{ Serie = 0, DernierJour = 0 }` | Calendrier de connexion |
| `Missions` | `{ Terminees = {} }` | |
| `Saison`, `Historique`, `Stats` | `{}` | `Historique` : 100 transactions au maximum |
| `TotalDepense` | 0 | Économie V2 : compteur de dépenses |
| `CompteursDepuis` | date | 0 pour les profils existants (non reconstitué) |

## Champs ajoutés par d'autres systèmes

| Champ | Système | Fiabilité |
|---|---|---|
| `FortuneCumulee` | Portefeuille : Crédits réellement gagnés, jamais diminués | ✅ (`EconomieConfig.COMPTEURS`) |
| `Rendement = { v, migre, e = { { m, b, p } } }` | Recompenses : fenêtre glissante de 60 min, 70 entrées max, créée au premier gain répétable | ✅ |
| `PlafondArcade` | Ancien plafond V1, repris une seule fois s'il date de moins d'une heure | ✅ (doc V2) |
| `Zones` | Zones débloquées | ✅ (en-tête de `Zones`) |
| `AilePrestige` | Étoiles, paiements, records, accès, épreuves | ✅ Voir [[Aile Prestige - Architecture technique]] |
| Compagnons, œufs, file d'attente d'œufs, collection | `Compagnons` | ⚠️ Noms de champs non relus |
| Effets temporaires, emotes | `EffetsTemporaires` | ⚠️ Noms de champs non relus |

## Autres DataStores connus

| Nom | Usage | Fiabilité |
|---|---|---|
| `Classement_<categorie>_v1` (par exemple `Classement_fortune_v1`) | Classements mondiaux (OrderedDataStore) | ✅ pour `fortune` ; ⚠️ pour la forme exacte des autres |
| `AilePrestige_<ID>_v1` | Classements des mini-jeux de l'Aile | ✅ |
| `AilePrestige_EpreuveRubis_v1` | Classement de l'épreuve Rubis : temps encodé `10 000 000 − centièmes` | ✅ |
| Journal économique quotidien | `JournalEconomie` | ⚠️ Nom non relu |

## Profil réel du propriétaire

Dernières valeurs connues, vérifiées après les tests du 01/12/2026 :
- **8 691 Crédits**, **niveau 16**, historique de 92 lignes ;
- titres inchangés, inventaire vide.

Le profil a reçu des structures vides lors des mises à jour : `TotalDepense`, `CompteursDepuis`, `Rendement` vide, `AilePrestige.Saphir.SapphireTactics` vide. Ses valeurs n'ont pas changé.

⚠️ Ces valeurs datent du 01/12/2026. Elles n'ont pas été relues aujourd'hui.

## Profils de test

Voir [[Tests et passerelles Studio]].
