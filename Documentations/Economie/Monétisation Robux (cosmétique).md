---
type: economie
statut: verifie
maj: 2026-12-09
source: CasinoConfig.TITRES.payants, COMPAGNONS.exclusifs ; NOTES_IdeesFutures (22/11/2026)
tags: [grand-casino, economie, statut/verifie]
---

# Monétisation Robux (cosmétique uniquement)

Retour : [[Économie V2]].

> [!danger] Règle 🔒
> **Pas de pay-to-win. Aucun achat de Crédits contre des Robux.** Les Robux ne donnent accès qu'à des cosmétiques. Voir [[Décisions validées]].

## Prévu dans la configuration ✅

### Titres payants (pass de jeu)

| Titre | Prix |
|---|---|
| Jet-setteur | 99 R$ |
| Millionnaire | 149 R$ |
| Baron du Casino | 249 R$ |
| Magnat | 349 R$ |
| Richissime | 499 R$ |
| Roi du Casino | 799 R$ |

- La possession est vérifiée auprès de Roblox à chaque connexion. Elle n'est **jamais sauvegardée**.
- **État : pass non créés** (`pass = nil`). Il faut les créer sur le Creator Dashboard, puis renseigner les identifiants.

### Compagnons exclusifs

| Compagnon | Prix |
|---|---|
| Lion arc-en-ciel | 399 R$ |
| Slime galaxie | 149 R$ |
| Dragon de l'ombre | 299 R$ |
| Phénix de glace | 249 R$ |

- **État : produits non créés** (`produit = nil`).
- Les exclusifs **ne comptent pas** dans la collection ni dans le classement des collectionneurs.

### Réglage de sécurité
- `COMPAGNONS.creditsVendusEnRobux = false`. Les œufs ne se vendent plus.

## Points à clarifier ⚠️

- `ZONES.vip.vipPayant = true` et le texte « Accès aussi avec le statut VIP (bientôt) » évoquent un **statut VIP payant** donnant accès au VIP Lounge.
  - Cela pourrait être vu comme un avantage payant d'accès à une zone. Cette zone offre un coffre de 600 Crédits par jour et un boost d'XP.
  - **Non validé, et à arbitrer** au regard de la règle « pas de pay-to-win ». Voir [[Questions ouvertes]].
- Les modèles 3D des 4 exclusifs sont à refaire : idée n°4 des notes compagnons. Voir [[Idées - Compagnons]].
