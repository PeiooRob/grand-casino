---
type: game-design
statut: propose
maj: 2026-12-17
source: D-81 ; copie Scripts/ (index du 16/12/2026) ; relevé en lecture seule dans Studio (version 517)
tags: [grand-casino, game-design, zone/casino, systeme/zones, statut/propose]
---

# B0-02 — Accès aux étages : audit et plan

Retour : [[Table de bluff - B0 (dossier de conception)]] · [[Décisions validées]] (D-81).

> [!note] Mise à jour du 17/12/2026 (D-99) — plan toujours valable, toujours non appliqué
> Le propriétaire a confirmé la règle : « Le RDC et les étages 1 à 3 doivent être accessibles dès la première connexion. Seuls le VIP et le toit restent soumis aux restrictions prévues. La modification technique des accès reste soumise à une autorisation séparée. »
> Ce plan reste le lot séparé **A1**. Il attend une **autorisation technique distincte** ([[B1-02 Décisions C1 à C15 et statuts]], § 4). Le bluff n'exigera plus le niveau 10 (D-83).

> [!important] Statut
> **Décision de conception validée (D-81)** : rez-de-chaussée, 1er (Arcades), 2e (High Roller Lounge) et 3e (Diamond Club) accessibles dès la première connexion ; 4e (VIP Lounge) et toit inchangés.
> **Aucun script d'accès n'a été modifié.** Le plan ci-dessous attend l'accord du propriétaire.

## 1. Comment l'accès fonctionne aujourd'hui (vérifié dans les scripts)

Tout part d'une seule table de données : `ReplicatedStorage.CasinoConfig.ZONES` (lignes 220 à 241).

| Zone | Étage | Condition actuelle | Après D-81 |
|---|---|---|---|
| `hall` (Main Hall) | 0 | niveau 1 | inchangé (libre) |
| `arcade` (Arcade) | 1 | niveau 2 | **libre** |
| `highroller` (High Roller Lounge) | 2 | niveau 10 | **libre** |
| `diamond` (Diamond Club) | 3 | niveau 35 | **libre** |
| `vip` (VIP Lounge) | 4 | niveau 50 ou statut VIP | **inchangé** |
| `palace` (toit) | toit | prestige 1 | **inchangé** |
| `neon` (Neon District) | aile | niveau 20 | inchangé — **question au propriétaire** (§ 6) |
| `vault` (The Vault) | aile | niveau 25 | inchangé — **question au propriétaire** (§ 6) |

Chaîne de contrôle :

1. **`ServerScriptService.Zones`** (module serveur) :
   - `remplit(d, z)` (l. 23-30) compare le niveau, le statut VIP et le prestige ;
   - `M.Verifier` (l. 52-66) **écrit** les zones obtenues dans le profil (`d.Zones`, sauvegardé) et envoie l'annonce « NOUVELLE ZONE DÉBLOQUÉE » (`RE_Debloquee`) ;
   - `publier` (l. 39-49) publie la liste dans l'attribut joueur `CasinoZones` ;
   - `M.APlace` (l. 68-72) et `M.PeutAllerEtage` (l. 74-78) répondent aux autres scripts ;
   - **contrôle de position** (l. 113-136), toutes les 1,5 s : un joueur trouvé sur un étage dont il n'a pas la zone est renvoyé au hall (`RETOUR`, 0, 4, −40) avec un message de refus. ⚠️ Cette boucle lit `ensemble(d)` **directement**, sans passer par `APlace` : elle doit être modifiée elle aussi ;
   - `RF_Etat` (l. 140-161) renvoie `zones = ensemble(d)` aux fenêtres ZONES et INDEX ;
   - passerelle Studio `TestZones` (verrouiller, niveau, etat).
2. **Ascenseurs** : `AscenseursCabines` (serveur) appelle `Zones.PeutAllerEtage` (l. 96, 253, 647) ; `exigence()` (l. 65) fabrique le texte « (niveau %d requis) ». `AscenseursTeleport` (désactivé, D-77) fait de même (l. 48, 60).
3. **Client** :
   - `ClientZones` : barrières étiquetées `BarriereZone` (collision seulement si la zone est fermée), frontons « 🔒 NOM · NIVEAU n » (l. 46), panneau d'approche « Niveau %d requis · tu es niveau %d » (l. 73), annonce de déblocage, bandeau de refus (l. 120), fenêtre ZONES (l. 165-173) ;
   - `ClientAscenseursCabines` : `CONDITIONS[etage] = "Niveau %d requis"` (l. 58-63) ; boutons grisés selon `AscAcces` ou `CasinoZones` (l. 80-92).
4. **Escaliers et barrières (Studio, version 517)** : 10 barrières `BarriereZone` :
   - Arcade ×2 : `RezDeChausseeNeon.BarrieresZones.Barriere_arcade_Escalier_0_E/W` (±39, 14, 6) ;
   - High Roller ×2 : `Escalier_1_N/S` (−18, 34, ±39) ;
   - Diamond ×2 : `Escalier_2_E/W` (±39, 54, 18) ;
   - VIP ×2 (18, 74, ±39) ; Neon ×2 (NeonDistrict).
   - Les 4 `PaliersEscaliers/BarriereInvisible` (transparence 1, à ±9/±39) ne sont **pas** liées aux zones : ce sont des garde-corps anti-chute probables. **À conserver** ; vérification visuelle prévue en lot B2.
5. **Autres usages de `APlace`** (à garder tels quels) : `LoungeVIP` (vip), `PalaceAcces` (palace), `VaultAcces` (vault, et coffre du Vault).
6. **Les jeux eux-mêmes ne vérifient pas le niveau** : ni `CartesMulti` (`asseoir`), ni les tables solo du 2e étage, ni les arcades. Leur seule protection est l'accès à l'étage. Les coffres quotidiens (`EconomieConfig.COFFRES`) ne concernent que Vault (25) et Lounge (50).
7. **Missions et contenus qui dépendent des étages** :
   - « Visiter 3 zones » (`CasinoConfig` l. 97 : 80 crédits, 30 XP) devient plus facile ;
   - « Atteindre le niveau 10 / 35 » (l. 118, 120) : objectifs de niveau, **inchangés** ;
   - fenêtre INDEX « Zones visitées » (`d.ZonesVisitees`) : inchangée.

## 2. Ce qu'il faut changer (plan proposé, rien d'appliqué)

### Option recommandée 💡 : une marque `libre = true` dans `CasinoConfig.ZONES`

Principe : une zone `libre` est ouverte à tous **sans être écrite dans le profil**. On revient en arrière en retirant la marque.

| Fichier | Modification proposée | Risque |
|---|---|---|
| `ReplicatedStorage.CasinoConfig` | Ajouter `libre = true` à `arcade`, `highroller` et `diamond` ; adapter les descriptions (Diamond « réservée aux joueurs confirmés ») | Module partagé : relire tous ses lecteurs |
| `ServerScriptService.Zones` | `remplit` ignore les zones libres (pas d'annonce « débloquée ») ; `APlace` renvoie vrai pour une zone libre ; `publier` ajoute les zones libres à `CasinoZones` ; la boucle de position utilise `APlace` ; `RF_Etat` marque les zones libres comme ouvertes | Cœur de l'accès : essais complets obligatoires |
| `ServerScriptService.AscenseursCabines` | `exigence()` ne produit aucun texte pour une zone libre | Aucun autre changement : il passe déjà par `PeutAllerEtage` |
| `ClientZones` | Frontons, panneau d'approche, bandeau de refus et fenêtre ZONES : une zone libre s'affiche « Ouvert à tous » | Textes seulement |
| `ClientAscenseursCabines` | `CONDITIONS` ignore les zones libres | Textes seulement |
| Barrières `BarriereZone` des étages 1 à 3 (6 pièces) | Aucune modification nécessaire : elles s'ouvrent seules, car la zone figure dans `CasinoZones`. Option : les ranger dans `ServerStorage` (règle 2), plus tard | Aucun |
| `AscenseursTeleport` (désactivé) | Aucun | — |

Archives avant modification : `*_AvantD81Acces` dans `ServerStorage.AncienneVersionScripts`, avec `ParentOrigine` et `NomOrigine`.

### Option écartée : mettre `niveau = 1`

- Plus courte, mais `M.Verifier` écrirait `arcade`, `highroller` et `diamond` dans le profil de **chaque joueur** qui se connecte.
- **Irréversible pour les profils** : revenir aux anciens niveaux ne retirerait pas les zones déjà écrites.
- Elle déclencherait aussi trois annonces « NOUVELLE ZONE DÉBLOQUÉE » à la première connexion.

## 3. Ce qui ne change pas (D-81)

- Le **VIP Lounge** (niveau 50 ou statut VIP), le **toit** (prestige 1), l'**Aile Prestige** (`AccesAilePrestige`, `DonneesAile`, salons Rubis et Saphir), **Neon** et **Vault** (sauf décision, § 6), et les autres bâtiments.
- Le système de niveaux, d'XP et de progression : il continue de servir aux titres (rangs), aux compagnons (`CasinoConfig` l. 456-460), aux récompenses, au Rebirth, aux coffres, aux missions de niveau et aux contenus exclusifs.

## 4. Références aux anciennes restrictions dans la documentation

À barrer (`~~…~~`) et compléter **après** l'application, pas avant :

| Note | Ligne(s) | Texte actuel |
|---|---|---|
| [[Carte du monde]] | 32 | niveaux des étages |
| [[Décisions validées]] | P-06 | déjà annoté le 16/12/2026 |
| [[Ascenseurs - J1 à J4 (cabines collectives)]] | 234 | « niveau requis » des étages |
| [[Questions ouvertes]] | 17 | accès par niveau |
| [[Game Design - Vue d'ensemble]] | 54, 55, 58 | Arcade 2, High Roller 10, Diamond 35 |
| [[Jeux de cartes]] | 15 | 3e étage, niveau 35 |
| [[Progression - Niveaux, rangs et zones]] | 60, 61, 64 | tableau des zones |
| [[Table de bluff - Audit préalable]] | 31, 146, 173 | « niveau 10 » (annoté le 16/12/2026) |

## 5. Risques

| Risque | Effet | Parade proposée |
|---|---|---|
| Moins d'objectifs pour les niveaux 2, 10 et 35 | La progression perd trois « portes » | Les remplacer par des contenus non bloquants : titres, cosmétiques, missions (rien sans accord) |
| Jeux du 3e étage ouverts au niveau 1 | Un nouveau venu peut jouer aux cartes du Diamond Club et viser leur catégorie de gains | Le rendement décroissant (Économie V2) s'applique déjà ; à observer |
| Mission « Visiter 3 zones » | Faite dès la première visite | Acceptable ; on peut la garder ou la changer plus tard |
| Affluence aux étages 1 à 3 | Plus de joueurs autour des tables | Favorable à la table de bluff |
| Essais | Le mode test Studio donne le niveau 60 | Profil isolé **de niveau 1** à créer pour les essais (passerelle `TestZones`, action `niveau`) |
| Anciennes zones écrites dans les profils | Sans effet : elles restent vraies | Rien à migrer |
| Boucle de position oubliée | Un joueur de niveau 1 serait renvoyé au hall malgré l'ouverture | Elle fait partie du plan (§ 2) |

## 6. Questions ouvertes pour le propriétaire

1. **Neon District (niveau 20) et The Vault (niveau 25)** : ce sont des ailes, pas des étages. D-81 ne les cite pas. Recommandation 💡 : les laisser inchangées.
2. **Barrières des étages 1 à 3** : les laisser (elles restent ouvertes) ou les ranger dans `ServerStorage` ?
3. **Mission « Visiter 3 zones »** : la garder telle quelle ?

## 7. Essais prévus (au moment de l'application)

- Profil isolé de niveau 1 : escaliers 0→1→2→3, ascenseurs vers 1, 2 et 3, refus au 4e et au toit, aucune annonce « débloquée », aucun renvoi au hall.
- Profil isolé de niveau 50 sans VIP, puis avec VIP : 4e inchangé.
- Prestige 0 et 1 : toit inchangé.
- Aile Prestige : aucun changement (contrôle de non-régression).
- Fenêtres ZONES et INDEX, frontons, panneau d'approche, ascenseurs : textes « Ouvert à tous ».
- Retour en arrière : retrait des marques `libre`, puis même série d'essais.
