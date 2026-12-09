---
type: economie
statut: valide
maj: 2026-12-09
source: EconomieConfig.RENDEMENT, en-tête Recompenses, DOC_EconomieGrandCasino_V2 (Studio, 09/12/2026)
tags: [grand-casino, economie, systeme/economie, statut/valide, statut/verifie]
---

# Rendement décroissant

Retour : [[Économie V2]].

Il remplace l'ancien **blocage net à 6 000 Crédits par heure** de la V1. ✅

## Champ d'application ✅

Toute récompense dont la *raison* commence par **`arcade:`**, donnée par `Recompenses.Donner` :
- jeux d'arcade, mémoire, quiz ;
- cartes solo et à plusieurs ;
- défis du Neon District ;
- lanternes et labyrinthe du jardin ;
- futurs jeux répétables.

**Non concernées** (`DonnerDistinct`, `OuvrirCoffre`, Portefeuille) : missions, coffres, succès, calendrier, étoiles et épreuves de l'Aile Prestige, tournoi, défi communautaire.

## Calcul ✅

1. **Tranches marginales** sur le **brut** des 60 dernières minutes :

| Brut cumulé sur 60 min | Taux appliqué |
|---|---|
| 0 → 6 000 | 100 % |
| 6 000 → 10 000 | 50 % |
| 10 000 → 15 000 | 25 % |
| au-delà de 15 000 | 10 % |

2. **Plafond de sécurité** (prioritaire) : **9 000 Crédits versés** au plus sur 60 min glissantes. Ce plafond est **provisoire**.

3. L'**XP** d'un gain répétable suit **le même taux** que les Crédits.

### Exemples vérifiés en jeu ✅

| Brut sur l'heure | Versé |
|---|---|
| 3 000 | 3 000 |
| 6 000 | 6 000 |
| 8 000 | 7 000 |
| 10 000 | 8 000 |
| 12 000 | 8 500 |
| 14 000 et plus | 9 000 |

> [!warning] Conséquence du plafond provisoire
> Le versé atteint 9 000 dès 14 000 de brut. La fin de la tranche à 25 % (14 000 à 15 000) et **toute la tranche à 10 %** sont donc **inaccessibles** tant que le plafond de 9 000 reste en place.

## Stockage ✅

- Fenêtre glissante dans le profil : `d.Rendement = { v, migre, e = { { m = minute, b = brut, p = versé } } }`.
- Précision de 1 minute : une entrée expire au plus tard 61 min après sa minute, une marge en faveur de la sécurité.
- 70 entrées au maximum.
- **Sauvegardée avec le profil :** une reconnexion ou un changement de serveur ne la remet pas à zéro (verrou de session).
- **Réservation** dans la fenêtre **avant** le versement : des gains simultanés ne dépassent jamais le plafond. Vérifié avec 30 gains simultanés.
- **Reprise unique** de l'ancien plafond V1 (`PlafondArcade`) s'il date de moins d'une heure.

## Interface ✅

- **Pastille** « Rendement xx % » sous la barre de Crédits. Elle n'est visible qu'après un gain répétable dans l'heure.
- **Détail au clic :**
  - gains normaux ;
  - versés sur 9 000 ;
  - taux actuel ;
  - temps avant un meilleur taux.
- **Ligne discrète** après un gain réduit ou bonifié.

## Fonctions utiles (`EconomieConfig`)

- `VerseCumule(brut)` : versé théorique, sans le plafond.
- `TauxMarginal(brut)` : taux appliqué au prochain Crédit.
- `CalculerVersement(B, V, g)` : versé pour un nouveau gain `g`, quand la fenêtre contient déjà le brut `B` et le versé `V`.

## Points ouverts

- XP nulle au plafond : à étudier. Voir [[Feuille de route]].
- Pastille non testée sur mobile. Voir [[Registre des tests]].
