---
type: feuille-de-route
statut: a-faire
maj: 2026-12-16
source: NOTES_IdeesFutures (« AVANT L'OUVERTURE PUBLIQUE »), DOC_ArchitectureAilePrestige, DOC_EconomieGrandCasino_V2 ; 16/12/2026 (D-80) : [[Problèmes connus]], [[Registre des tests]], [[Ascenseurs - J1 à J4 (cabines collectives)]] (dépôt fusionné Mac et PC, commit 6e755c8, place version 517)
tags: [grand-casino, feuille-de-route, statut/a-faire]
---

# Checklist avant publication

Retour : [[Feuille de route]].

> [!danger] Rappel 🔒
> **Ne rien publier** sans une demande explicite du propriétaire. Cette liste sert le jour où il le décidera.

## A. Essais du propriétaire restant à faire (16/12/2026, D-80)

Claude ne pilote qu'**un seul client** et ne peut ni toucher un vrai téléphone, ni tenir une manette, ni écouter. Ces essais sont donc tous à faire par le propriétaire. Pour un essai à plusieurs dans Studio : demander d'abord à Claude d'activer `ModeTestStudio` (profils en mémoire), puis le désactiver avant toute sauvegarde.

### A1. Plusieurs joueurs réels

| ☐ | Essai | Référence | Procédure |
|---|---|---|---|
| [ ] | Ascenseurs, **même destination** : deux joueurs vers le même étage, un seul départ, même transit, arrivée ensemble, chacun voit l'autre | K-56, S1 | [[Ascenseurs - J1 à J4 (cabines collectives)]], § 7 A1 |
| [ ] | Ascenseurs, **destinations différentes** : deux transits en même temps, chacun voit **son** étage choisi, pas d'arrêt intermédiaire, pas d'avatar fantôme | K-56, S2 | § 7 A2 |
| [ ] | Ascenseurs, changement de destination pendant le compte à rebours (facultatif) | K-56, S4 | § 7 A2, étape 11 |
| [ ] | Ascenseurs, **portes bloquées** par un vrai avatar (2 réouvertures, puis replacement) | K-56, S8, S9 | § 7 A3 |
| [ ] | Ascenseurs, **visibilité** des avatars (balcons, escalier, paliers) | K-56, S13 | § 7 A3 |
| [ ] | Ascenseurs, **interfaces, sons et lumières propres à chaque joueur** (tableau mural, panneau, moteur) | K-56, S14 (code seulement) | § 7 A |
| [ ] | Mobilier du hall : deux joueurs sur un même canapé ou des sièges voisins | D-74 (essai à deux occupants **simulé** seulement) | [[Hall - Section 03 bis (finitions et identité)]] |
| [ ] | Cartes à plusieurs (salle du 3ᵉ étage) : règle des 3 coups et 30 s avant un gain | B-23 (non testé à plusieurs) | [[Jeux de cartes]] |
| [ ] | Compagnons, aura, célébrations | Liste d'origine ci-dessous | — |
| [ ] | Aile Prestige : deux joueurs dans des salons différents, sans interférence (le jeu reste **solo**, D-02) | Liste d'origine ci-dessous | — |

### A2. Vrai téléphone (après une publication décidée par le propriétaire, ou par l'application Roblox en test d'équipe)

| ☐ | Essai | Référence |
|---|---|---|
| [ ] | Ascenseurs : toucher « Appeler l'ascenseur », « Choisir l'étage », chaque bouton d'étage ; lecture des noms, du compteur, de la pastille de rappel ; bulle de l'invite visible | K-57, K-58, B-94 ; § 7 B, étapes 15 et 16 |
| [ ] | Azure Network : sélection d'une tour au doigt (corrigée et vérifiée à la souris seulement) | B-29 |
| [ ] | HUD, menus du casino et du hall : lisibilité et zones tactiles (vérifiés au simulateur d'appareils seulement) | — |

### A3. Vraie manette

| ☐ | Essai | Référence |
|---|---|---|
| [ ] | Ascenseurs : appeler, ouvrir le panneau, choisir, annuler, fermer (la manette simulée n'est pas reconnue par Studio) | K-57 ; § 7 B, étape 17 |
| [ ] | Épreuve Rubis : touche **Select** pour la confirmation d'abandon (B fonctionne) | K-39 |
| [ ] | Bouton QUITTER commun de l'Aile : abandon sans confirmation à la manette | K-40 (décision à prendre) |

### A4. Écoute

| ☐ | Sons | Référence |
|---|---|---|
| [ ] | Ascenseurs : carillon d'arrivée (0,32, portée 45), moteur (0,10, vitesse 0,75), choix d'étage (0,22), par rapport à la musique du casino | K-57 ; § 7 C |
| [ ] | Salon Rubis, Ruby Prism, Crimson Code (choisis pendant des tests automatiques, jamais écoutés) | K-08 |
| [ ] | Musiques du DJ (droits à vérifier, voir « Contenu et droits ») | — |

### A5. Rendu 3D (Claude)

- [x] ~~Captures 3D impossibles sur le PC~~ : cause trouvée le 16/12/2026 (fenêtre de Studio réduite, K-47). Claude restaure la fenêtre sans focus avant ses captures ; aucune action du propriétaire.

## B. Autres points ouverts liés au hall (D-80)

- [ ] Retirer ou neutraliser la passerelle Studio `TestAscenseurs` (créée seulement dans Studio) avec les autres points de test (K-18, K-25).
- [ ] Décider du sort des 50 scripts `GeneratedLayout` désactivés (K-43).
- [ ] Ancien système d'ascenseur (secours) : souris verrouillée dans son menu (K-63). Sans effet tant que les cabines sont actives ; à corriger seulement si on revient durablement à l'ancien système.

## Nettoyage des outils de test
- [ ] Retirer les points de test : `TestCompagnons`, `TestMur`, `TestLounge`, `TestZones`, `TestPrestige`, `TestEvenements`, `TestStatistiques`, `TestTitres`. ⚠️ Vérifier aussi `TestAilePrestige`, `TestAccesAile`, `TestSapphireTactics`, `TestArcade` et les ponts clients `APTest` et `STTest`, même s'ils sont limités à Studio.
- [ ] Retirer l'**accès total du propriétaire** :
  - `estProprio` dans le module `Zones` ;
  - accès de visite dans `AccesAilePrestige`, si souhaité.
- [ ] Remettre à zéro les **profils et classements de test**, et **seulement** eux. Ne jamais toucher aux vrais profils.

## Contenu et droits
- [ ] Vérifier les **droits des musiques du DJ**.
- [ ] Écouter et valider les sons du Salon Rubis (choisis mais non écoutés) et ceux des mini-jeux.
- [ ] Remplir le **questionnaire de classification d'âge** de Roblox.

## Monétisation (cosmétique)
- [ ] Créer les 6 pass de titres et les 4 produits « compagnons exclusifs ». Renseigner les identifiants dans `CasinoConfig`.
- [ ] Vérifier qu'aucun achat Robux ne donne de Crédits ni d'avantage de jeu (règle D-01).

## Tests indispensables
- [ ] Test à **deux joueurs** : compagnons, aura, célébrations, cartes à plusieurs, Aile Prestige. *(détaillé au § A1 depuis le 16/12/2026)*
- [ ] Test sur **téléphone** et à la **manette**. *(détaillé aux § A2 et A3 depuis le 16/12/2026)*
- [ ] Changement de serveur réel : fenêtre de rendement, verrou de session.
- [ ] Écriture réelle des classements.
- [ ] Vrai Rebirth.

## Documentation
- [ ] Mettre à jour [[Versions et sauvegardes]] et [[Journal de développement]] avec la version publiée.
