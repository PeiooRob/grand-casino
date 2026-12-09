---
type: feuille-de-route
statut: en-cours
maj: 2026-12-09
source: Note de reprise rédigée le 01/12/2026 à 22 h 11 (sauvegarde v373) ; résumé de conversation
tags: [grand-casino, feuille-de-route, zone/salon-saphir, statut/en-cours]
---

# Sapphire Tactics — Point de reprise

Retour : [[Feuille de route]] · Jeu : [[Sapphire Tactics]].

> [!info] Contexte
> Pause demandée par le propriétaire le **01/12/2026 à 22 h 11** : « arrête-toi là, on continue après, et sauvegarde ». La place a été sauvegardée en **v373**, sans publication.

## Fait et testé ✅

Ces tests ont été réellement exécutés dans Studio, avec des profils isolés :
- **Code en place :**
  - config, règles partagées, IA à 4 niveaux, module serveur ;
  - client 3D (Figurines, Monde, Interface, Animations) ;
  - registre Saphir passé en « actif » ;
  - type de message `tactics` ajouté au client commun.
- **25 tests de règles** réussis.
- **Tutoriel** complet en 8 étapes.
- **Parties complètes** en Normal, Avancé, Expert et Hyper.
- **5 étoiles = 11 100 Crédits, versés une seule fois.**
- **Fins de partie :**
  - égalité à la limite de tours, défaite ;
  - abandon (l'IA s'arrête) ;
  - 3 temps dépassés = défaite ;
  - durée maximale = égalité ;
  - blocage = égalité.
- **Tentatives de triche** refusées et comptées comme anomalies.
- **Caméra** restaurée après l'écran de résultats.

## Correctifs appliqués après les tests, NON revérifiés en jeu ⚠️

- `ClientAilePrestigeJeux.ouvrir` ferme d'abord l'écran précédent. Cela corrige une fuite : des ouvertures répétées laissaient 12 mondes et 12 moteurs, avec la caméra bloquée.
- Un seul moteur Tactics vivant à la fois.
- Lustre déplacé (éblouissement en vue de dessus).
- Interfaces du casino (`CasinoHud`) maintenues masquées pendant la partie.
- Glyphes remplacés par 🔮 et 🗡 (caractères manquants).
- Carte d'unité tronquée corrigée. Textes de difficulté raccourcis.
- Sessions terminées ignorées par la passerelle de test.

## Reprise du 09/12/2026 ✅
- **Remparts :** simulation relancée. Le joueur ne gagne plus tout (détail dans [[Sapphire Tactics]]). Aucune modification nécessaire.
- **Correctifs revérifiés en Play :** fuite (B-01), caméra, fermeture. Le HUD clignotait : il est corrigé (B-11), archivé et testé.
- **`DOC_ArchitectureAilePrestige`** complété avec une section Sapphire Tactics. Archive `DOC_ArchitectureAilePrestige_AvantDocTactics`.
- **Place sauvegardée en version 378**, sans publication. Script modifié réexporté dans `Scripts/`.

## Ce qu'il reste
1. Contrôle visuel de l'éblouissement en vue de dessus (B-05), par le propriétaire.
2. *(Facultatif, à décider : Q-06)* Thème Saphir du menu et des résultats communs.
3. Tests à deux joueurs, sur mobile et à la manette, à faire par le propriétaire.

## À faire en reprenant (liste d'origine du 01/12/2026, conservée pour l'historique)

1. **Équilibre du scénario « Remparts ».**
   - Avant la modification, le joueur gagnait tout.
   - Carte modifiée : `#.....#` / `..#.#..` / `..^o^..`, Commandant = Gardien.
   - Le journal de simulation `_G.ST_LOG` est **perdu** (Studio fermé depuis). **Il faut relancer la simulation.**
2. **Revérifier en Play :**
   - pas de fuite si l'on ouvre 2 fois ;
   - caméra en mode `Custom` après un abandon ou une fermeture ;
   - vue de dessus ;
   - `CasinoHud` masqué.
3. **Captures d'écran finales** dans plusieurs environnements.
4. *(Facultatif)* **Thème Saphir** du menu et des résultats communs, aujourd'hui aux couleurs du Rubis.
   - ⚠️ Il faut vérifier que cela ne modifie pas l'apparence du Rubis : priorité absolue.
   - L'apparence du salon lui-même est validée et ne change pas.
5. **Documentation :**
   - mettre à jour `DOC_ArchitectureAilePrestige`, qui ne parle pas encore de Tactics, ou créer un DOC Tactics ;
   - mettre à jour ce dépôt.
6. **Archives :** les `*_AvantSapphireTactics` sont déjà faites (Config, EpreuveSaphirConfig, Saphir, ClientAilePrestigeJeux). Archiver tout autre script retouché.
7. **Sauvegarde sans publication, puis compte rendu honnête.**

## Non vérifiable dans Studio

- Deux joueurs réels sur les 2 bornes.
- Mobile et manette physiques.
- Classement mondial (désactivé pour les profils de test).

## Rappels 🔒

- **Ne pas commencer** Azure Network, Sapphire Control ni le Cœur de Saphir.
- Ne pas modifier l'apparence du Salon Saphir sans nécessité.
- L'identifiant du Studio a changé : le 09/12/2026, c'est `556c41a7-…`. Appeler `list_roblox_studios`.
