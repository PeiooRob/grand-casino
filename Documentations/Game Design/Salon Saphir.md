---
type: game-design
statut: en-cours
maj: 2026-12-09
source: NOTES_IdeesFutures, Salons.Saphir, AzureNetworkConfig, SapphireControlConfig, EpreuveSaphirConfig (Studio, 09/12/2026)
tags: [grand-casino, game-design, zone/aile-prestige, zone/salon-saphir, statut/en-cours, statut/verifie]
---

# Salon Saphir

Retour : [[Aile Prestige - Vue d'ensemble]].

> [!success] Apparence validée 🔒
> Le propriétaire a **validé l'apparence** du Salon Saphir : « Ne modifie plus son apparence sans nécessité ». Voir [[Décisions validées]].

> [!warning] Ne pas commencer sans demande 🔒
> **Azure Network**, **Sapphire Control** et **le Cœur de Saphir** ne doivent **pas** être commencés tant que le propriétaire ne le demande pas.

## Accès et identité ✅

- **Accès :** (niveau 25 **ou** Prestige 1) **et** titre **Maître Rubis** (ou épreuve Rubis réussie). Pas d'héritage.
- **Volume :** X −256 à −170, Z 181,8 à 230, Y −2 à 24. C'est l'ancien volume de l'Émeraude.
- **Thème :** saphir (36, 96, 230), sombre (10, 20, 58), clair, accent or.

## Décor ✅

Construit le 01/12/2026, dans `Workspace.GrandCasino.AilePrestige.Salons.Saphir` (≈ 5 085 descendants).

- **Structure :** sol, murs, plafond avec verrières et **coupole à oculus**, colonnades, **Arc d'honneur**.
- **Éclairage :** lustre monumental.
- **Pavillons :**
  - **Salle du Conseil** (Tactics) ;
  - **Observatoire des Flux** (Network) ;
  - **Arène de la Sphère** (Control).
- **6 bornes**, avec l'attribut `JeuPrevu` :
  - `SapphireTactics_1` en (−254,9 ; 3,25 ; 190) et `_2` en (−254,9 ; 3,25 ; 198) ;
  - 2 bornes Network et 2 bornes Control.
- **Sanctuaire du Cœur de Saphir**, avec le pupitre `EPREUVE_SAPHIR`.
- **Records :** `TesRecords`, `MeilleursDuSalon`.
- **Vitrines**, dont le Trésor « Aura de Saphir ».
- Mobilier, décoration, ambiance.

Autres éléments :
- **Animations :** `ClientSalonSaphir`, locales et actives seulement à proximité.
- **Outils et modèles :** `ServerStorage.SaphirLib`, `ServerStorage.ModelesSaphir`.
- **Captures de référence** du 01/12/2026, 10 vues (non copiées dans le dépôt) : nef, sanctuaire, arc, salle du Conseil, observatoire, arène, records, trésor, porte verrouillée, vue plongeante.

## Les jeux du salon

| Jeu | Talent | Statut | Étoiles (Crédits / XP) |
|---|---|---|---|
| [[Sapphire Tactics]] | STRATÉGIE | ✅ **actif**, finitions en cours | 500/200 · 1 000/300 · 1 800/500 · 3 000/750 · 4 800/1 200 |
| [[Azure Network]] | LOGIQUE | 📐 **concept validé** (D-42), plan de réalisation à valider, non programmé | Mêmes montants (confirmés, AN-8) |
| Sapphire Control | MAÎTRISE | ⛔ **préparation seulement**, ne pas commencer | Mêmes montants (provisoires) |
| Le Cœur de Saphir (épreuve) | — | ⛔ **préparation seulement**, ne pas commencer | 10 000 Cr, 4 000 XP, titre Maître Saphir, Aura de Saphir |

### Azure Network (config prête, non programmé) ✅
> [!info] Concept validé le 09/12/2026 (D-42, D-43)
> Référence : [[Azure Network]]. Plan proposé : [[Azure Network - Plan de réalisation]]. Aucune programmation avant validation du plan (D-45).
> Ce qui suit décrit la **configuration actuelle dans Studio**, qui sera mise à jour à l'étape 5 du plan.

- Pavillon : Observatoire des Flux.
- **Thème :** relier des nœuds d'énergie, avec flux croisés et relais, générateurs multiples et pertes d'énergie. Le mode Hyper enchaîne 3 réseaux.
- **Étoiles provisoires :**
  - rétablir un réseau Normal, puis Avancé, puis Expert ;
  - Expert ou Hyper avec les connexions de référence ;
  - Hyper : 3 réseaux en moins de 8 min.

### Sapphire Control (config prête, non programmé) ✅
- Pavillon : Arène de la Sphère.
- **Thème :** stabiliser une sphère d'énergie (anneaux, perturbations, gyroscope).
- **Étoiles provisoires :**
  - 40 % de stabilité ;
  - 75 000 points ;
  - 85 % de stabilité en Avancé ;
  - Expert ou Hyper sans perte de contrôle ;
  - Hyper avec 92 %.

### Le Cœur de Saphir (config prête, non programmé) ✅
- **Condition :** 15 étoiles.
- **Déroulement :** 3 vies partagées et 3 phases, Tactics puis Network puis Control. Même modèle que l'épreuve Rubis.
- **Record :** meilleur temps. Classement : `10 000 000 − centièmes`.
- **Préparation déjà faite :**
  - `SapphireTactics.BilanPourEpreuve(s)` renvoie les survivants, les PV et l'énergie ;
  - `SapphireTacticsConfig.EPREUVE` vaut `{ energieBase = 0, energieParSurvivant = 25 }`.

## À faire (connu)

- **Thème Saphir des écrans communs :** menu et résultats sont **encore aux couleurs du Rubis**. C'est facultatif : voir [[Sapphire Tactics - Point de reprise]].
- **Message de refus** propre au Saphir dans `ClientAilePrestigeJeux`.
- **Tests à faire :**
  - deux joueurs (portes locales, bornes solo) ;
  - performances sur mobile réel.
