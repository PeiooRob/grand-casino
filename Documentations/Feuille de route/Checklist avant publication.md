---
type: feuille-de-route
statut: a-faire
maj: 2026-12-09
source: NOTES_IdeesFutures (« AVANT L'OUVERTURE PUBLIQUE »), DOC_ArchitectureAilePrestige, DOC_EconomieGrandCasino_V2
tags: [grand-casino, feuille-de-route, statut/a-faire]
---

# Checklist avant publication

Retour : [[Feuille de route]].

> [!danger] Rappel 🔒
> **Ne rien publier** sans une demande explicite du propriétaire. Cette liste sert le jour où il le décidera.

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
- [ ] Test à **deux joueurs** : compagnons, aura, célébrations, cartes à plusieurs, Aile Prestige.
- [ ] Test sur **téléphone** et à la **manette**.
- [ ] Changement de serveur réel : fenêtre de rendement, verrou de session.
- [ ] Écriture réelle des classements.
- [ ] Vrai Rebirth.

## Documentation
- [ ] Mettre à jour [[Versions et sauvegardes]] et [[Journal de développement]] avec la version publiée.
