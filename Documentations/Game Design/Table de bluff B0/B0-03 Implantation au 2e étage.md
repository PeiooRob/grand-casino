---
type: game-design
statut: propose
maj: 2026-12-17
source: relevé en lecture seule dans Studio (version 517) et 8 captures en mode Édition (Tests/Table de bluff/B0/captures/) ; skills grand-casino-ajout-decor, premium-world-builder (principes)
tags: [grand-casino, game-design, zone/casino, decor, statut/propose]
---

# B0-03 — Implantation au 2e étage (High Roller Lounge)

Retour : [[Table de bluff - B0 (dossier de conception)]].

> [!warning] Mise à jour du 17/12/2026 — relevé valable, plan des tables à revoir
> - Le relevé, le plan et les captures restent valables. L'emplacement P1 (salon des cartes) est **validé** (D-83).
> - D-83 prévoit de **ranger les 4 tables solo du salon** dans `ServerStorage` (sur autorisation séparée) et de **garder les 20 tables de la salle de jeux**. Cette note proposait l'inverse pour les tables suivantes.
> - Le nombre et la place des tables de bluff restent à décider (questions R1 et R2).
>
> Détail : [[B1-01 Réconciliation B0 et B1]], § 2 (ligne 11) et § 6.

> [!important] Statut
> **Étude seulement. Aucune installation dans Studio pendant B0** (D-81). Rien n'a été déplacé ; les captures ont été prises en mode Édition, caméra seulement.

## 1. Ce qui existe aujourd'hui (relevé, version 517)

- Sol à y ≈ 40 ; emprise x ±120, z ±100 ; **vide de l'atrium** de ±45 bordé de balcons.
- **Arrivées** : ascenseurs est et ouest (x ±41, z −25) ; escaliers 1 N et 1 S depuis le 1er étage (x −36 à 0, z ±32 à 45) ; escaliers 2 E et 2 O vers le 3e (x ±33 à 45, z 0 à 36).
- **`Niveau2_PokerRoom`** : 20 tables solo (≈ 18 × 14 chacune) en deux ailes (ouest x −109 à −63, est x 63 à 109, z −33 à 33) et deux groupes au nord (z 65 à 97).
- **`Niveau2_Salles.SalonCartes`** (x −34 à 34, z 55 à 98) : 4 tables solo de cartes (Huit américain, Rami…) aux angles, tapis rond central, statue, tableau « GRAND CASINO ♠♥♦♣ », enseigne « SALON DES CARTES » et bandeau « Jeux de cartes · sans mise · pour le plaisir ».
- **`BarSalon`** au sud (x −58 à 58, z −98 à −57) ; **4 salons Champions** de 28 × 15 (±84, ±46) ; décor : palmiers, statues, tables hautes, vitrines, lustres ; cloisons de verre basses (x −56 / 58).
- **Style** : ancien, **non rénové** (plafond saumon, moquette rouge à quadrillage orange, chaises rouges). La rénovation du hall (D-79) ne s'étend pas à cet étage sans décision.

![[plan_etage2.svg]]

## 2. Captures (mode Édition, 16/12/2026)

| Vue | Capture |
|---|---|
| Arrivée de l'escalier nord : le Salon des cartes est en face | ![[E2_02_arrivee_escalier_nord.jpg]] |
| Salon des cartes : espace central libre | ![[E2_03_salon_cartes.jpg]] |
| Aile ouest de la Poker Room | ![[E2_04_aile_ouest.jpg]] |
| Aile est | ![[E2_05_aile_est.jpg]] |
| Bar du Grand Casino (sud) | ![[E2_06_bar_sud.jpg]] |
| Angle nord-ouest | ![[E2_07_angle_nord_ouest.jpg]] |
| Vue générale | ![[E2_08_vue_generale.jpg]] |
| Palier de l'ascenseur est : le Salon des cartes se voit depuis l'atrium | ![[E2_01_palier_ascenseur_est.jpg]] |

## 3. Propositions

| | P1 · Centre du Salon des cartes | P2 · Rang central de l'aile ouest (ou est) | P3 · Couloirs de l'atrium | P4 · Salons Champions | P5 · Bar |
|---|---|---|---|---|---|
| Place libre | ≈ 34 × 37 studs | ≈ 46 × 38 en rangeant 2 tables solo | 10 à 14 de large | 28 × 15 | Comptoir et tabourets |
| Tables possibles | **1** (vitrine) | **2 à 3** | 0 | 0 (salons privés plus tard) | 0 |
| Visibilité | En face de l'arrivée de l'escalier nord ; visible depuis l'atrium | Sous un lustre, visible du palier de l'ascenseur ouest | Forte | Faible | Moyenne |
| Thème | **Idéal** (salon des cartes, « sans mise ») | Bon (salle de jeu) | — | — | Ambiance, pas de jeu |
| Ce qui serait rangé (`ServerStorage`) | Statue et tapis rond central | 2 tables solo de la Poker Room (18 restent) | — | — | — |
| Spectateurs | Anneau de 6 à 8 studs autour de la table ; les 4 tables solo restent | Grand espace autour | — | — | — |
| Circulation | Le passage entre les tables solo reste ≥ 8 studs | Allées de la Poker Room conservées | Gênerait le passage | — | — |
| Verdict | ✅ **Recommandée** pour la 1re table | ✅ **Recommandée** pour les tables suivantes et le Contrat secret | ❌ trop étroit | ❌ trop petit | ❌ |

### Recommandation 💡

1. **Première table au centre du Salon des cartes (P1)** : vitrine du jeu, vue dès l'arrivée, cohérente avec le bandeau « sans mise ». Le croupier se tient côté nord, dos au tableau « GRAND CASINO » ; les joueurs font face au mur décoré.
2. **Tables 2 à 4 dans l'aile ouest (P2)**, quand l'affluence le demande ([[B0-07 Fréquentation et nombre de tables]]) ; l'aile est (P2 bis) reste réservée au **Contrat secret** et au **Pli d'or**.
3. **Signalisation** : un petit panneau « Table de bluff → » au palier des ascenseurs et en haut de l'escalier nord (affichage seulement).

## 4. Capacité (60 à 80 joueurs)

- 4 tables × 4 places = 16 joueurs assis, + 8 à 12 spectateurs par table : 50 à 60 personnes au plus autour des tables. Le reste de l'étage (≈ 30 000 studs² hors atrium) absorbe sans peine le reste d'un serveur de 80.
- Les ascenseurs J2-J4 et les deux escaliers suffisent aux arrivées ; la table P1 ne bloque aucun parcours.

## 5. Performances sur appareils modestes

- Table, sièges et croupier : ≈ 120 à 180 pièces par table (à mesurer) ; pas de transparence superposée ; pas d'unions coûteuses.
- **1 lumière au plus par table**, étiquette `LumiereCasino` (limite ≈ 64).
- Cartes 3D réutilisées ; effets de victoire courts.

## 6. Style

- La table est l'occasion d'apporter la direction artistique Art déco **à la table seulement** : bois noir laqué, bordure laiton brossé, tapis **vert bouteille** ou **bordeaux profond** (C11 / B4), éclairage doux suspendu.
- **Aucune modification du reste de l'étage** sans décision (pas de rénovation générale du 2e étage).

## 7. Non vérifié

- Nombre exact de pièces libérées en rangeant la statue et le tapis.
- Passage à pied réel (`PathfindingService`, trajet en jeu) : prévu en B6.
- Rendu de nuit et éclairage : prévu en B6.
