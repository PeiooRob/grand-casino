---
type: game-design
statut: verifie
maj: 2026-12-09
source: NOTES_IdeesFutures, registre des salons, configurations (Studio, 09/12/2026)
tags: [grand-casino, game-design, zone/aile-prestige, statut/verifie]
---

# Aile Prestige — Vue d'ensemble

Retour : [[Game Design - Vue d'ensemble]] · Technique : [[Aile Prestige - Architecture technique]].

## Concept ✅

Une aile de luxe sur **2 niveaux** (plan validé), construite à la place de l'ancien centre commercial.

Elle comprend :
- un porche ;
- un Grand Vestibule et une Grande Galerie ;
- un atrium avec grand escalier, mezzanine et balcon ;
- des **salons à thème de pierre précieuse**.

Chaque salon propose **3 mini-jeux solo** à **5 étoiles permanentes**. Avec les **15 étoiles**, le joueur éveille le **sanctuaire** du salon, qui ouvre une **épreuve finale**. La réussir donne un **titre de maîtrise** et une **aura exclusive**.

🔒 L'Aile Prestige est **solo uniquement**.

## Les salons

| Ordre | Salon | Accès | Jeux | Épreuve | État |
|---|---|---|---|---|---|
| 1 | [[Salon Rubis]] | niveau 15 **ou** Prestige 1 | Ruby Pulse, Ruby Prism, Crimson Code | Le Cœur de Rubis | ✅ **Terminé**, audité le 01/12/2026 |
| 2 | [[Salon Saphir]] | (niveau 25 **ou** Prestige 1) **et** titre Maître Rubis | [[Sapphire Tactics]] (actif), Azure Network, Sapphire Control | Le Cœur de Saphir | 🟡 **En cours** : décor validé, Tactics presque fini, le reste n'est pas commencé |

Volumes prévus à l'origine (notes du 22/11/2026, portes verrouillées) :
- Rubis : niveau 15 ;
- **Émeraude** : niveau 30 ;
- **Obsidienne** : niveau 50 ;
- **Salle du Trône** : Prestige 1.

Le Salon Saphir a pris le volume prévu pour l'Émeraude. ⚠️ Le sort des salons Émeraude et Obsidienne et de la Salle du Trône n'a pas été redécidé : voir [[Idées - Index]] et [[Questions ouvertes]].

## Règles communes ✅

- **Étoiles :** permanentes, chacune **payée une seule fois**. Le drapeau est posé avant le versement.
- **Récompenses** hors rendement décroissant (sources distinctes) :
  - Rubis : 400 / 800 / 1 500 / 2 500 / 4 000 par jeu ;
  - Saphir : 500 / 1 000 / 1 800 / 3 000 / 4 800 par jeu ;
  - épreuve : 10 000 Crédits.
- **4 difficultés** par jeu : NORMAL, AVANCÉ, EXPERT, HYPER.
- **Tutoriel interactif** par jeu, sans récompense.
- **Records** par difficulté et classement mondial par jeu.
- **Côté joueur :** le personnage est gelé pendant la partie, et la partie s'arrête s'il s'éloigne à plus de 15 studs.

## Total des récompenses uniques ✅

D'après `EconomieConfig.UNIQUES` :
- Salon Rubis : **37 600 Crédits**, soit 3 × 9 200 + 10 000 ;
- Salon Saphir : **43 300 Crédits**, soit 3 × 11 100 + 10 000.

## Hors salons (décor)

Emplacements marqués « à programmer » dès le 22/11/2026 (attribut `Etat = a_programmer`) :
- écran d'accueil ;
- panneau des salons (dynamique) ;
- panneau de progression des zones (galerie est) ;
- 4 vitrines de récompenses.

⚠️ Leur état actuel n'a pas été revérifié : voir [[Feuille de route]].

Espaces gardés pour de futures mises à jour : Réserve A, Réserve B, Réserve étage, Loge sud, Loge nord.
