---
type: game-design
statut: termine
maj: 2026-12-09
source: NOTES_IdeesFutures (22/11 → 01/12), configurations RubyPulse / RubyPrism / CrimsonCode / EpreuveRubis, Salons.Rubis (Studio, 09/12/2026)
tags: [grand-casino, game-design, zone/aile-prestige, zone/salon-rubis, statut/termine, statut/verifie]
---

# Salon Rubis

Retour : [[Aile Prestige - Vue d'ensemble]].

> [!danger] Priorité absolue 🔒
> **La protection du Salon Rubis est la priorité absolue.** Toute modification du moteur commun doit être vérifiée pour ne rien casser au Rubis. Les données Rubis existantes doivent rester intactes. Voir [[Décisions validées]].

## Accès et identité ✅

- **Accès :** niveau 15 **ou** Prestige 1, définitif. Les joueurs qui ont déjà joué au Rubis en héritent.
- **Volume :** X −256 à −170, Z 118 à 158,2. Point de retour : (−213 ; 3,2 ; 166).
- **Thème :** rubis (200, 20, 60), sombre, clair, accent or.
- **Décor** (étape 5A) :
  - sol en marbre noir avec grille or et incrustations rubis ;
  - murs capitonnés ;
  - plafond étoilé et lustre ;
  - **6 bornes** : RubyPulse_1/2, RubyPrism_1/2, CrimsonCode_1/2 ;
  - sanctuaire : estrade, cristal animé, obélisques, voile d'énergie, panneau des 15 étoiles ;
  - tableaux de records, 4 vitrines, banquettes.
- **Ambiance :** `ClientSalonRubis`.
  - Musique 1840172649 (« The Imperial Ballroom », APM).
  - Chant du cristal 9125602541.
  - ⚠️ Sons **choisis dans la bibliothèque mais jamais écoutés** : à valider à l'écoute.

## Ruby Pulse — rythme ✅

- Cristal à quatre facettes et impulsions à frapper en rythme.
- La partition est **générée et jugée par le serveur**, et envoyée par petits lots.
- **Difficultés :** Normal (découvrir le rythme), Avancé (doubles, maintiens, rafales), Expert (rafales rapides et fausses impulsions), Hyper.
- **Étoiles :**

| Étoile | Condition | Récompense |
|---|---|---|
| 1 | Terminer avec 40 % de précision | 400 Cr / 150 XP |
| 2 | 75 000 points | 800 / 250 |
| 3 | 85 % de précision en Avancé ou plus | 1 500 / 400 |
| 4 | Sans-faute en Expert ou Hyper | 2 500 / 600 |
| 5 | Terminer Hyper avec 92 % | 4 000 / 1 000 |

- **Revue** (archives `_AvantRevue`) :
  - les appuis dans le vide au-delà d'une tolérance comptent dans la précision ;
  - un **martelage** invalide la partie ;
  - couloirs entièrement visibles ;
  - jugement au centre du cristal ;
  - textes agrandis sur petit écran.

## Ruby Prism — énigmes de rayons ✅

- Grille avec sources de lumière, miroirs, prismes, filtres et cristaux à éclairer. Le joueur tourne les éléments.
- **Générateur et solveur serveur :** jamais d'énigme impossible.
- **Grilles :** Normal 5×5, Avancé 7×7, Expert 8×8, Hyper 8×8 avec 3 énigmes d'affilée en 8 min. Le 8×8 a été **choisi pour la lisibilité sur mobile**.
- **Étoiles :**

| Étoile | Condition | Récompense |
|---|---|---|
| 1 | Résoudre une énigme Normal ou plus | 400 / 150 |
| 2 | Résoudre une énigme Avancé ou plus | 800 / 250 |
| 3 | Résoudre une énigme Expert ou Hyper | 1 500 / 400 |
| 4 | Expert ou Hyper avec le nombre de mouvements de référence | 2 500 / 600 |
| 5 | Hyper : 3 énigmes en moins de 8 min | 4 000 / 1 000 |

- **Tutoriel :** 6 étapes.
- **Finitions :** archives `_AvantPolishPrism`.

## Crimson Code — mémoire de runes ✅

- **18 runes originales** et leurs reflets en miroir.
- **Règles :** ordre normal ou inverse, miroir (toucher le reflet), leurres dorés, mélange des plaques.
- **Plateaux :** Normal 3×3, Avancé 3×3, Expert 4×4, Hyper 4×4 (8 manches, chrono serré).
- Chaque manche est générée **au moment où elle commence**. La réponse n'est jamais envoyée au client.
- **Étoiles :**

| Étoile | Condition | Récompense |
|---|---|---|
| 1 | Terminer en Normal ou plus | 400 / 150 |
| 2 | Terminer en Avancé ou plus | 800 / 250 |
| 3 | Terminer en Expert ou Hyper | 1 500 / 400 |
| 4 | Expert ou Hyper sans erreur | 2 500 / 600 |
| 5 | Hyper avec 90 % de précision | 4 000 / 1 000 |

- **Tutoriel :** 6 étapes.

## Le Cœur de Rubis — épreuve finale ✅

- **Condition :** 15 étoiles. Le sanctuaire évolue avec les étoiles du joueur (0 à 15). L'**éveil** est unique et animé.
- **Déroulement :** 3 phases avec les **vrais modules** des 3 jeux (Pulse, puis Prism, puis Code), **3 vies partagées**, chronomètre. Introduction, transitions, défaite et victoire sont mises en scène.
- **Première réussite** (une seule fois) :
  - titre **Maître Rubis** ;
  - **Aura de Rubis** ;
  - **10 000 Crédits** et **3 000 XP** ;
  - cérémonie unique.
- **Records :** meilleur temps, meilleures vies. Classement mondial `AilePrestige_EpreuveRubis_v1`.
- **Débloque** la condition de maîtrise du [[Salon Saphir]].

## Tests réels (Studio, profils isolés) ✅

Détail dans [[Registre des tests]] :
- **Audit du 01/12/2026 :**
  - 6 bornes ;
  - 15 étoiles obtenues en jouant (bots) ;
  - éveil, épreuve gagnée, cérémonie ;
  - récompenses uniques, rejeu sans doublon ;
  - relecture du DataStore (magasin de test) ;
  - entrées réseau invalides ;
  - mémoire stable sur 13 parties ;
  - déplacements à pied.
- **Référence avant l'architecture commune** (01/12/2026) :
  - Ruby Pulse Normal : 2 étoiles, record 75 320 ;
  - Ruby Prism Normal : 1 étoile ;
  - Crimson Code Normal : 1 étoile, record 7 782 ;
  - épreuve gagnée par un bot en 149,4 s avec 3 vies.

## Défauts connus

- Mur « Meilleurs du salon » : un trait du décor barre la 2e ligne. Défaut d'origine, **non modifié**. Voir [[Problèmes connus]].
- Le bouton Annuler de Ruby Prism ne connaît que les coups joués à l'écran ; le serveur reste la référence.

Idées liées : [[Idées - Aile Prestige]].
