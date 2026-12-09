---
type: economie
statut: valide
maj: 2026-12-09
source: ServerStorage.DOC_EconomieGrandCasino_V2 et ReplicatedStorage.EconomieConfig (lus dans Studio le 09/12/2026)
tags: [grand-casino, economie, systeme/economie, statut/valide, statut/verifie]
---

# Économie V2

Retour : [[Accueil]].

> [!success] Statut 🔒
> L'Économie V2 a été **installée le 01/12/2026** (non publiée) et **validée par le propriétaire le 01/12/2026 à 21 h 21**. Les paramètres installés sont **conservés tels quels**. La phase de consolidation économique est **terminée**, sous réserve des tests restants. Voir [[Décisions validées]].

## Principes ✅

- Aucune mise et aucun hasard dans les gains.
- **Aucun achat de Crédits contre des Robux.** Aucun avantage payé : les pass de titres sont cosmétiques.
- Crédits **virtuels et non convertibles**.
- Toutes les décisions sont prises par le serveur.
- **Source unique des paramètres :** `ReplicatedStorage.EconomieConfig`. `CasinoConfig` reprend ses valeurs sans les recopier.

## Les modifications installées ✅

1. **Configuration centrale `EconomieConfig`.**
   - Champs supprimés de `CasinoConfig`, car lus par aucun script actif : `C.GAINS`, `C.CALENDRIER` (ancien calendrier 500 à 3 000), `C.VIP` (ancien statut par niveau), `ARCADE.PLAFOND_HORAIRE`.
2. **Crédits de départ : 1 000.**
   - Ils font partie du profil par défaut, donc ne sont versés qu'à la création.
   - Aucun solde existant n'est modifié.
3. **Rendement décroissant** sur toutes les récompenses répétables. Voir [[Rendement décroissant]].
4. **Sources distinctes**, hors rendement : missions, coffres, succès, calendrier, étoiles et épreuves de l'Aile, tournoi, défi communautaire. Voir [[Sources de revenus et récompenses]].
5. **Coffres du Vault et du Lounge :**
   - fonction `Recompenses.OuvrirCoffre`, hors rendement ;
   - verrou contre le double déclenchement ;
   - coffre marqué ouvert **seulement après un versement réussi**.
6. **Heure néon :**
   - appliquée **après** le maximum de catégorie (avant, elle était souvent annulée) et **avant** le rendement ;
   - bornée à ×1,25 (`BONUS_MAX`).
7. **Parties :**
   - un abandon d'arcade ne rapporte plus rien ;
   - cartes solo : seules les victoires paient ;
   - cartes à plusieurs : 3 coups joués soi-même et 30 s minimum.
8. **Compteurs :**
   - `TotalDepense` et `CompteursDepuis` sont ajoutés ;
   - la fortune cumulée n'augmente plus pour les types Test, Remboursement, Restauration et Admin ;
   - classement « Solde actuel » (ex-« Les plus riches ») et nouveau classement « **Fortune cumulée** ».
9. **Sécurité :**
   - solde assaini au chargement, seulement s'il est invalide, avec trace ;
   - dépense refusée si elle est invalide ou supérieure au solde ;
   - valeurs NaN, infinies ou négatives refusées ;
   - XP bornée ;
   - profils de test isolés et horloge décalable (Studio uniquement).
10. **Interface :**
    - pastille « Rendement xx % » sous la barre de Crédits, et détail au clic (`ClientRendement`) ;
    - textes « plafond » remplacés par « rendement horaire ».

## Paramètres actuels ✅

| Paramètre | Valeur | Statut |
|---|---|---|
| Crédits de départ | 1 000 | actif |
| Gains par partie (min à max) | arcade 100–750, mémoire 100–500, cartes 100–600, quiz 100–400, défi 60–600 | actif, **provisoire** |
| Mode Défi réussi | ×2 | actif |
| XP par Crédit | 0,2 (arcade), 0,4 (Neon District) | actif |
| Rendement | tranches 100 % / 50 % / 25 % / 10 % (seuils 6 000 / 10 000 / 15 000) | actif |
| Plafond de sécurité | **9 000** versés par 60 min glissantes | actif, **provisoire** |
| Coffre du Vault | 300 Cr / 120 XP (niveau 25) | actif |
| Coffre du Lounge | 600 Cr / 200 XP (niveau 50) | actif |
| Heure néon | 20 h–21 h, ×1,25 | actif |
| Gain maximal par opération | 10 000 | actif |
| Solde maximal | 1 000 000 000 | actif |
| XP maximale par appel | 100 000 | actif |
| Cartes à plusieurs | 30 s minimum, 3 coups, ×0,5 sans 2e vrai joueur | actif, **provisoire** |

## Compteurs économiques ✅

| Compteur | Champ | Définition |
|---|---|---|
| Solde | `Credits` | Solde actuel (baisse avec les achats et le Rebirth) |
| Fortune | `FortuneCumulee` | Crédits réellement gagnés, jamais diminués |
| Dépenses | `TotalDepense` | Depuis `CompteursDepuis` (ajouté le 01/12/2026, non reconstitué) |
| Prestiges | `Prestige` | |

## Tests

- **Réalisés et à faire :** voir [[Registre des tests]] (section Économie).
- **Données :** aucun profil réinitialisé. Le profil réel du propriétaire n'a pas servi aux tests.

## Retour arrière ✅

- Archives : `*_AvantEconomieV2`, 16 scripts.
- Restauration : `RetourArriere.Restaurer("_AvantEconomieV2")`.
- Voir [[ServerStorage, archives et retour arrière]].

## Suivi demandé par le propriétaire (01/12/2026) 🔒

- [ ] Étudier une petite récompense d'**XP conservée au plafond** de Crédits.
- [ ] Vérifier les **gains réels auprès de joueurs humains** : les objectifs horaires sont des estimations.
- [ ] Réaliser les **tests multijoueurs et mobiles** restants.
- [ ] Réévaluer les **possibilités de farm** avec le nouveau plafond : 9 000 par heure au maximum, contre 6 000 en V1.
- [ ] Vérifier l'**équilibre après chaque nouvelle activité importante** : salons, multijoueur, tournois, boutique, immobilier.

Voir aussi : [[Simulations et objectifs économiques]] · [[Propositions économiques non activées]].
