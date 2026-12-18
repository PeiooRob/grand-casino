---
type: accueil
maj: 2026-12-19
tags: [grand-casino, accueil]
---

# 🎰 GRAND CASINO — Accueil

Mémoire permanente du projet Roblox **GRAND CASINO** (place « Casino royal », placeId 136175970921620).

Les règles de travail se trouvent dans [[CLAUDE]].

> [!info] État au ~~15/12/2026~~ ~~17/12/2026~~ 18/12/2026
> - Dernière sauvegarde de la place : ~~**version 460**, le 15/12/2026~~ **version 517**, le 16/12/2026 (voir [[Versions et sauvegardes]]). Rien n’est publié.
> - ~~Chantier en cours : **casino principal, hall** (D-68, D-69, D-70).~~ **Hall clôturé le 16/12/2026 (D-80, version 517)** ; prochaine étape du casino principal : **table de bluff multijoueur**, audit en lecture seule fait et validé (D-81), **lot B0 (dossier de conception) fait, rien de programmé** : [[Table de bluff - B0 (dossier de conception)]] ; ~~choix à présenter un par un, **B1 seulement sur accord**~~ **17/12/2026 (D-99) : B1 et B1 bis (simulations faites sur le Mac) intégrés au dépôt et réconciliés avec B0** : [[Table de bluff - B1 et B1 bis (simulations)]] ; décisions D-82 à D-98 inscrites ; **neuf arbitrages à trancher, ~~B2 seulement sur accord~~ B2 autorisé le 18/12/2026 (D-120)** : [[B1-03 Arbitrages avant B2 et défauts des simulations]]. **17/12/2026 (D-100) : étude B1 ter faite sur le PC** (vérification des décisions, défauts K-64 et K-65 corrigés **dans les simulations**, nouvelle campagne, rapport et archive), ~~**validation du propriétaire attendue, rien n'est validé par l'étude**~~ **nom et corrections conservés par le propriétaire le 18/12/2026 (D-101), ses recommandations ne sont pas validées** : [[Table de bluff - B1 ter (vérification et corrections)]]. **18/12/2026 (D-102) : étude « B1 quater » (nom de travail) faite sur le PC, hors du dépôt**, après une contre-vérification indépendante de B1 ter : défauts K-66 et K-67 corrigés **dans les simulations**, 173 contrôles automatiques, nouvelle comparaison économique ; ~~**rien n'est validé, point A à présenter en premier**~~ **nom et corrections validés (D-103) ; point A tranché (D-104 : plafond réel de 6 500 Crédits bruts en principe, montant provisoire) ; ~~point B présenté~~ point B tranché (D-105 : exclusion à la 3e expiration cumulée par partie) ; étude intégrée au dépôt (D-106, `Tests/Table de bluff/B1 quater/`) ; ~~point C présenté, validation attendue~~ points C à J tranchés (D-107 à D-114) ; ~~N2, N3, N5, N7, N8, dix règles de clôture et organisation de B2 à B7 présentés, validation attendue (D-115)~~ N2, N3, N5, N7, N8, dix règles de clôture et organisation de B2 à B7 validés (D-116 à D-120)** : [[Table de bluff - B1 quater (contre-vérification et corrections)]] et [[Table de bluff - Dernières décisions et organisation de B2 à B7 (proposition)]]. **19/12/2026 (D-120) : lots B2 et B3 faits dans un dossier commun** (règles consolidées, maquettes interactives, propositions visuelles, conformité, architecture du moteur, autorisations) ; archive `Grand-Casino-Bluff-B2-B3.zip` sur le bureau du PC ; **rien n'est programmé ; validation du propriétaire attendue ; B4 et B5 seulement sur autorisation** : [[Table de bluff - B2 et B3 (dossier commun)]] et [[B2-B3 Décisions restantes]]. Accès libre aux étages 0 à 3 validé en conception (D-81) et confirmé (D-99), scripts inchangés jusqu'à une autorisation séparée : [[B0-02 Accès aux étages]]. Essais restant au propriétaire : [[Checklist avant publication]] § A. Historique du hall (D-68, D-69, D-70) : ~~Section 03 (hall et accès) réalisée, **validation visuelle du propriétaire attendue**.~~ Section 03 validée ; ~~**section 03 bis** (finitions et identité) : finitions faites (version 466), propositions en attente de choix, captures à faire.~~ section 03 bis, mobilier et ascenseurs J1 à J3 validés (version 508, D-71 à D-79) ; ~~**ascenseurs J4 faits (version 515), validation définitive attendue**~~ ascenseurs J4 faits (version 515), clôture validée sous réserve des essais (D-80). Voir [[Ascenseurs - J1 à J4 (cabines collectives)]].
> - **Aile Prestige en pause** : Azure Network reprendra à l'étape 9, sur accord. Voir [[Azure Network - Point de reprise]].
> - ~~Chantier en cours : **Azure Network**. Les étapes 0 à 5 sont faites : le jeu est branché sur le moteur de l'Aile, mais reste invisible. **Reprise :** décisions J2-1 à J2-5, puis l'étape 6.~~ (état du 09/12/2026, dépassé)
> - Chantier précédent : **Sapphire Tactics**, finitions faites le 09/12/2026. Voir [[Sapphire Tactics - Point de reprise]].
> - Économie V2 installée et validée le 01/12/2026.

## Plan de la documentation

### 🏛️ Architecture
- [[Architecture - Vue d'ensemble]] : services Roblox, conventions, organisation générale.
- [[Carte du monde]] : ville, casino (5 niveaux), Neon District, The Vault, Grand Palace, Aile Prestige.
- [[Scripts serveur]] · [[Scripts client]] · [[Modules partagés]]
- [[ServerStorage, archives et retour arrière]]
- [[Aile Prestige - Architecture technique]] : moteur commun, registre des salons, sauvegarde, accès.
- [[Données des joueurs]] : profil, DataStore, champs connus.
- [[Tests et passerelles Studio]]
- **Code source :** [Index des scripts exportés](Scripts/INDEX.md). Copie en lecture seule des scripts de Studio (126 au 10/12/2026, dont Azure Network), faite le 09/12/2026 et tenue à jour.
- **Cartographie Graphify :**
  - [rapport](graphify-out/GRAPH_REPORT.md) ;
  - `graphify-out/graph.html`, la vue interactive, à ouvrir dans un navigateur.

  C'est une aide à l'analyse des dépendances : toujours vérifier dans Studio. Voir [[CLAUDE]], section 8.

### 🎮 Game Design
- [[Game Design - Vue d'ensemble]]
- [[Progression - Niveaux, rangs et zones]]
- [[Jeux d'arcade et mode Défi]] · [[Jeux de cartes]] · [[Neon District - Jeux de défis]]
- [[Activités annexes - Jardin, Vault, Lounge, Palace, DJ]]
- [[Missions, calendrier et événements]]
- [[Compagnons]] · [[Titres, cosmétiques et boutique]] · [[Classements]]
- [[Rebirth et Prestige]]
- [[Aile Prestige - Vue d'ensemble]] → [[Salon Rubis]] · [[Salon Saphir]] → [[Sapphire Tactics]] · [[Azure Network]] (références visuelles : [[Références visuelles - Azure Network]])

### 💰 Économie
- [[Économie V2]] : document principal.
- [[Rendement décroissant]]
- [[Sources de revenus et récompenses]]
- [[Simulations et objectifs économiques]]
- [[Propositions économiques non activées]]
- [[Monétisation Robux (cosmétique)]]

### ✅ Décisions validées
- [[Décisions validées]] : registre complet des décisions approuvées.
- [[Règles permanentes de travail]]

### 🗺️ Feuille de route
- [[Feuille de route]] : terminé, en cours, à venir, par priorité.
- [[Tableau Kanban]]
- **[[Table de bluff - B2 et B3 (dossier commun)]]** (19/12/2026, D-120 : B2 et B3 faits, **validation attendue**) · [[B2-B3 Décisions restantes]] (choix regroupés, rien de validé) · **[[Table de bluff - B1 quater (contre-vérification et corrections)]]** (étude du 18/12/2026, ~~hors du dépôt, rien de validé~~ intégrée au dépôt (D-106) ; points A à J tranchés, D-104 à D-114) · [[Table de bluff - Dernières décisions et organisation de B2 à B7 (proposition)]] (validée par D-116 à D-120) · [[Table de bluff - B1 ter (vérification et corrections)]] (étude du 17/12/2026, ~~validation attendue~~ nom et corrections conservés, D-101) · [[Table de bluff - B1 et B1 bis (simulations)]] (B1 et B1 bis intégrés, ~~B2 non commencé~~ B2 et B3 faits le 19/12/2026) · [[B1-01 Réconciliation B0 et B1]] · [[B1-02 Décisions C1 à C15 et statuts]] · [[B1-03 Arbitrages avant B2 et défauts des simulations]] · [[Table de bluff - B0 (dossier de conception)]] (B0 fait, ~~choix en cours~~ conservé comme historique) · [[Table de bluff - Audit préalable]] (validé, D-81) · [[Ascenseurs - J1 à J4 (cabines collectives)]] (~~chantier en cours~~ hall clôturé, bilan de clôture) · [[Ascenseurs - Plan technique option C]] (J1 à J3) · [[Hall - Section 03 bis (finitions et identité)]] · [[Ascenseurs - Étude cabines fonctionnelles]] · [[Hall - Section 03 (hall et accès)]] · [[Hall - Essai visuel S01 et audit]]
- [[Azure Network - Point de reprise]] (en pause)
- [[Sapphire Tactics - Point de reprise]]
- [[Checklist avant publication]]
- [[Questions ouvertes]]

### 🐞 Bugs
- [[Bugs - Index]] · [[Problèmes connus]] · [[Registre des tests]]

### 📜 Historique
- [[Journal de développement]] · [[Versions et sauvegardes]] · [[Sources de cette documentation]]

### 💡 Idées
- [[Idées - Index]] : propositions **non validées**.

## Légende de fiabilité

Elle est utilisée dans toutes les notes.

| Marqueur | Signification |
|---|---|
| ✅ **Vérifié** | Lu directement dans Roblox Studio (scripts, configurations, documents DOC_) le 09/12/2026, ou résultat d'un test réel consigné à l'époque. |
| ⚠️ **Incertain** | Repris d'un résumé de conversation, d'une note de travail ou de mémoire. Non revérifié. À confirmer avant de s'en servir. |
| 💡 **Idée** | Proposition non validée par le propriétaire. |
| 🔒 **Validé** | Décision explicitement approuvée par le propriétaire (voir [[Décisions validées]]). |

## Convention de tags

Les tags sont placés dans le frontmatter (`tags: [...]`).

- **Projet :** `grand-casino`, présent sur toutes les notes.
- **Type de note :**
  - `architecture`, `game-design`, `economie` ;
  - `decision`, `feuille-de-route`, `bug` ;
  - `historique`, `idee`, `accueil`.
- **Statut :**
  - `statut/verifie`, `statut/incertain`, `statut/valide` ;
  - `statut/propose`, `statut/en-cours`, `statut/termine`, `statut/a-faire`.
- **Zone :**
  - `zone/casino`, `zone/ville`, `zone/neon-district`, `zone/vault`, `zone/palace` ;
  - `zone/aile-prestige`, `zone/salon-rubis`, `zone/salon-saphir`.
- **Système :**
  - `systeme/economie`, `systeme/compagnons`, `systeme/cartes`, `systeme/arcade` ;
  - `systeme/progression`, `systeme/prestige`, `systeme/tests`.

## Vues automatiques (Dataview)

Toutes les notes de la documentation, par dossier :

```dataview
TABLE type, statut, maj
FROM "Documentations"
SORT file.folder ASC, file.name ASC
```

Notes dont l'ensemble reste à confirmer :

```dataview
LIST
FROM #statut/incertain
SORT file.name ASC
```

Pour retrouver **chaque point incertain** à l'intérieur des notes, chercher `⚠️` dans la recherche d'Obsidian (Ctrl + Maj + F).

Décisions et idées :

```dataview
TABLE statut, maj
FROM #decision OR #idee
SORT file.name ASC
```
