---
type: game-design
statut: verifie
maj: 2026-12-09
source: CasinoConfig.COMPAGNONS, SCORE_COLLECTION ; en-têtes Compagnons / ClientCompagnons / MurCompagnons ; NOTES_IdeesFutures
tags: [grand-casino, game-design, systeme/compagnons, statut/verifie]
---

# Compagnons (« pets » de richesse)

Retour : [[Game Design - Vue d'ensemble]] · Idées : [[Idées - Index]].

Les compagnons sont **purement cosmétiques**. Le joueur en équipe de 1 à 3, qui flottent autour de lui et sont visibles par tous. Fenêtre **PETS** : statistiques, 3 emplacements, œufs, collection avec filtres, favoris, recherche et tri. ✅

## Obtention ✅

1. **Œufs gratuits par paliers de fortune cumulée** (Crédits gagnés, jamais diminués) :
   - **Bronze :** 5 000, 10 000, 20 000, 35 000 ;
   - **Argent :** 60 000, 100 000, 160 000, 250 000 ;
   - **Or :** 400 000, 650 000, 1 000 000, 1 600 000 ;
   - **Platine :** 2 000 000, 2 500 000, 3 000 000 ;
   - **Diamant :** 4 000 000, 6 000 000, 8 000 000.

   L'œuf **éclot en temps réel**, puis le serveur tire le compagnon selon des **taux affichés** :

| Œuf | Éclosion | Commun | Rare | Épique | Légendaire | Mythique |
|---|---|---|---|---|---|---|
| Bronze | 5 min | 70 % | 25 % | 5 % | — | — |
| Argent | 15 min | 35 % | 45 % | 17 % | 3 % | — |
| Or | 30 min | — | 35 % | 45 % | 17 % | 3 % |
| Platine | 1 h | — | — | 40 % | 45 % | 15 % |
| Diamant | 2 h | — | — | — | 55 % | 45 % |

- **Incubateur :** 10 œufs au maximum. Au-delà, une **file d'attente sauvegardée** garde les œufs : aucun œuf n'est perdu.
- Les œufs **ne se vendent plus**. Le réglage `creditsVendusEnRobux = false` est conservé.

2. **Achat direct et garanti** d'un compagnon choisi, avec des Crédits, sans hasard, une seule fois par compagnon :

| Rareté | Prix | Niveau requis |
|---|---|---|
| Commun | 7 500 | 10 |
| Rare | 25 000 | 15 |
| Épique | 75 000 | 25 |
| Légendaire | 200 000 | 35 |
| Mythique | 500 000 | 50 |

## Les 18 compagnons officiels ✅

| Compagnon | Rareté | Fortune de référence | Évolution |
|---|---|---|---|
| Jeton doré | Commun | 5 000 | Jeton impérial |
| Dé porte-bonheur | Commun | 10 000 | Dé royal |
| Chat porte-bonheur | Commun | 20 000 | Chat royal |
| Grenouille couronnée | Commun | 35 000 | Grenouille souveraine |
| Slime doré | Rare | 60 000 | Slime solaire |
| Hibou de nuit | Rare | 100 000 | Hibou astral |
| Lapin de jade | Rare | 160 000 | Lapin céleste |
| Pingouin en smoking | Rare | 250 000 | Pingouin de gala |
| Renard d'or | Épique | 400 000 | Renard solaire |
| Panda VIP | Épique | 650 000 | Panda empereur |
| Dragonnet néon | Épique | 1 000 000 | Dragon néon Alpha |
| Méduse holographique | Épique | 1 600 000 | Méduse prismatique |
| Lion doré | Légendaire | 2 500 000 | Lion impérial |
| Phénix | Légendaire | 4 000 000 | Phénix éternel |
| Licorne de cristal | Légendaire | 6 500 000 | Licorne céleste |
| Tigre de diamant | Mythique | 10 000 000 | Tigre astral |
| Dragon impérial | Mythique | 25 000 000 | Dragon impérial suprême |
| Roi Slime de diamant | Mythique | 50 000 000 | Roi Slime céleste |

⚠️ La colonne « fortune » des compagnons ne correspond pas exactement aux paliers d'œufs (paliers platine et diamant différents). Son usage exact (affichage, ordre) n'a pas été relu.

## XP et évolution ✅

Barème **validé par le créateur** (commentaire dans `CasinoConfig`) :
- XP gagnée : partie 5, victoire 20, record 10, tournoi 50 ;
- partie de 15 s minimum, délai de 60 s ;
- **évolution à 2 000 XP**.

**Brillant :** obtenu avec 3 doublons.

## Collection ✅

| Palier | Récompense |
|---|---|
| 6 compagnons | Titre « Collectionneur débutant » |
| 12 compagnons | Titre « Collectionneur expert » |
| 18 compagnons | Titre « Collectionneur impérial », trophée des 18, aura dorée |
| 18 évolués | Titre « Maître des évolutions » |

**Classement des collectionneurs :** 10 points par compagnon, +5 par compagnon évolué, +5 par brillant. Les exclusifs ne comptent pas.

## Exclusifs Robux (cosmétiques) ✅

Prix fixes :

| Compagnon | Prix |
|---|---|
| Lion arc-en-ciel | 399 R$ |
| Slime galaxie | 149 R$ |
| Dragon de l'ombre | 299 R$ |
| Phénix de glace | 249 R$ |

Les produits **ne sont pas encore créés** sur le Creator Dashboard (`produit = nil`). Voir [[Monétisation Robux (cosmétique)]].

## Historique ✅ / ⚠️

- **Phases 1 à 7 du système de compagnons :** archives `_AvantPhase1` à `_AvantPhase7`, sans phase 3. ⚠️ Antérieures au 22/11/2026, dates inconnues.
- **22/11/2026 :**
  - œufs en 3D, 5 modèles de 1,6 stud avec teinte (anciens dans `CompagnonsModelesPrimitifs`) ;
  - œufs V2 plus grands ;
  - classement des collectionneurs.
- **Modèles 3D :** des aperçus générés sont rangés dans `ServerStorage.ApercuCompagnonsGeneres` (48 dossiers). ⚠️ Leur statut (adoptés ou candidats) n'est pas connu.
