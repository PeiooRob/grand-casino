---
type: game-design
statut: verifie
maj: 2026-12-09
source: CasinoConfig.BOUTIQUE, TITRES ; en-têtes Boutique, Cosmetiques, Titres, EffetsTemporaires
tags: [grand-casino, game-design, statut/verifie]
---

# Titres, cosmétiques et boutique

Retour : [[Game Design - Vue d'ensemble]].

## Boutique (Crédits) ✅

Achats validés par le serveur : solde, doublons, disponibilité. Les objets sont **purement visuels**.

| Objet | Prix | Catégorie | Disponible |
|---|---|---|---|
| Lunettes | 1 000 | Accessoire | oui |
| Costume élégant | 3 000 | Vêtement | oui |
| Animation spéciale (danse, touche G) | 5 000 | Animation | oui |
| Effet lumineux (étincelles dorées) | 7 500 | Effet | oui |
| Costume premium | 10 000 | Vêtement | oui |
| Montre de luxe | 12 000 | Accessoire | oui |
| Aura de Rubis | — | Effet | **exclusif** : réussir l'épreuve du Cœur de Rubis |
| Aura de Saphir | — | Effet | **exclusif** : réussir l'épreuve du Cœur de Saphir (effet à créer) |
| Appartement privé | 30 000 | Espace | non (prévu) |
| Suite présidentielle | 100 000 | Espace | non (prévu) |

- **Corrigé :** la liste de la boutique garde maintenant sa position de défilement après Équiper ou Retirer (archive `_AvantDefilementBoutique`). ⚠️ Correction probable, après l'idée notée le 30/11 ; non revérifiée en jeu.
- **Cible future :** une boutique de 150 à 250 articles, proposée et **non validée** pour la création. Voir [[Propositions économiques non activées]].

## Titres ✅

Le titre est affiché au-dessus de la tête et se choisit dans la fenêtre **MES TITRES**.

### Titres gagnés en jouant

| Titre | Obtention |
|---|---|
| Maître Rubis | Réussir l'épreuve du Cœur de Rubis |
| Maître Saphir | Réussir l'épreuve du Cœur de Saphir (non programmée) |
| Fidèle | Calendrier de connexion, 7e jour |
| Habitué du Lounge | Parler à Alfred au VIP Lounge (niveau 50) |
| Bâtisseur | Réussir le défi communautaire (5 parties minimum) |
| Champion | Finir 1er du tournoi de la semaine |
| Collectionneur débutant / expert / impérial | 6, 12 ou 18 compagnons |
| Maître des évolutions | Faire évoluer les 18 compagnons |
| Prestige I à X | Rebirth (voir [[Rebirth et Prestige]]) |

### Titres payants (pass de jeu, purement cosmétiques)

| Titre | Prix | Style |
|---|---|---|
| Jet-setteur | 99 R$ | argent |
| Millionnaire | 149 R$ | or |
| Baron du Casino | 249 R$ | baron |
| Magnat | 349 R$ | magnat |
| Richissime | 499 R$ | animé |
| Roi du Casino | 799 R$ | animé, préfixe 👑 |

- La possession **n'est jamais sauvegardée** : elle est vérifiée auprès de Roblox à chaque connexion et après chaque achat, ce qui gère les essais gratuits et les remboursements.
- **En attente :** créer les 6 pass sur le Creator Dashboard, puis renseigner `pass = <identifiant>` dans `CasinoConfig.TITRES.payants`.
- Les icônes des titres ont été produites le 22/11/2026 (images de travail non conservées dans le dépôt).

## Effets temporaires et emotes ✅

- Traînée dorée et badge doré pendant 24 h (calendrier).
- Emote « Applaudir » (touche B).

## Cosmétiques de l'Aile Prestige ✅

- **Aura de Rubis :** fragments de rubis en orbite. Animée localement par `ClientAuraRubis`, construite par `Cosmetiques`.
- **Aura de Saphir :** éclats de saphir et halo d'azur. **Effet à créer** avec l'épreuve Saphir.

Voir aussi : [[Monétisation Robux (cosmétique)]] · [[Compagnons]].
