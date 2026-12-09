---
type: game-design
statut: verifie
maj: 2026-12-09
source: CasinoConfig.PRESTIGE, en-tête Prestige, EconomieConfig.PRESTIGE_V2, DOC_EconomieGrandCasino_V2 section I
tags: [grand-casino, game-design, systeme/prestige, statut/verifie]
---

# Rebirth et Prestige

Retour : [[Game Design - Vue d'ensemble]] · Économie : [[Propositions économiques non activées]].

## Système actuel (actif) ✅

Le **Rebirth** remet le **niveau à 1** et conserve **25 % des Crédits**. En échange, le joueur obtient un **Prestige permanent**.

| Passage | Niveau requis | Crédits requis |
|---|---|---|
| P0 → P1 | 50 | 250 000 |
| P1 → P2 | 75 | 1 000 000 |
| P2 → P3 et suivants | 100 | 5 000 000 |

- **Maximum :** Prestige X (`MAX = 10`).
- **Avantages :**
  - +10 % d'XP par Prestige, +30 % au maximum ;
  - titre « Prestige I, II… X » ;
  - aura (4 couleurs) ;
  - **accès au Grand Palace** ;
  - classement Prestige ;
  - accès aux salons de l'Aile Prestige (le Prestige 1 remplace la condition de niveau).
- **Conservé :**
  - zones déjà débloquées ;
  - objets ;
  - accès de l'Aile Prestige (écrits définitivement) ;
  - étoiles et titres de l'Aile Prestige : ⚠️ probable (ils sont stockés à part dans `AilePrestige`), mais non vérifié par un vrai Rebirth.
- **Interface :** fenêtre REBIRTH avec conditions, progression, avantages, **double confirmation** et célébration.

## Décisions 🔒

Décision du 01/12/2026. Voir [[Décisions validées]].

- **Ne pas modifier pour l'instant** le Rebirth ni les seuils de Prestige.
- **Objectif futur :** une progression complète **P1 → P10 en 1 000 à 1 500 heures** de jeu pour un joueur régulier qui se consacre aux Prestiges.
- L'équilibrage définitif se fera **après** le développement de l'ensemble des salons, des jeux multijoueurs, des tournois et de la boutique.

## Simulations ✅

Joueur régulier, d'après la documentation V2 :

| Système | P1 | P2 | P3 | P10 |
|---|---|---|---|---|
| Actuel (garde 25 %) | 44 h | 174 h | 785 h | **4 152 h** |
| Actuel, si 25 % des gains sont dépensés | 57 h | 227 h | 1 039 h | 5 528 h |
| Prestige V2 proposé (coût fixe) | 44 h | 148 h | 344 h | **5 279 h** |

Les deux systèmes dépassent largement l'objectif de 1 000 à 1 500 h. Les coûts du Prestige V2 sont **provisoires** et devront être **réduits**. Voir [[Simulations et objectifs économiques]].

## Prestige V2 (proposé, non activé)

Voir [[Propositions économiques non activées]] : coût fixe par palier, de 250 000 à 10 000 000, et une récompense cosmétique distincte par Prestige.

> [!warning] Non testé
> Un vrai Rebirth n'a jamais été effectué dans un test : seuls des effets simulés sur une copie de profil l'ont été. Voir [[Registre des tests]].
