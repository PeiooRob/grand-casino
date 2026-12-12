---
type: historique
statut: verifie
maj: 2026-12-13
source: vérification faite par Claude le 13/12/2026 dans la session cloud (dossiers de Skills sur le disque, liste de la session, test de chargement, outils installés) et sur le PC (dossiers connectés)
tags: [grand-casino, historique, outils, skills]
---

# Inventaire des Skills (13/12/2026)

Retour : [[CLAUDE]] (section 8.5) · Décision : [[Décisions validées]] (D-50)

> [!info] Résultat
> - **63 Skills accessibles** dans la session : 50 synchronisés depuis le compte (dont **32 Skills Roblox**) et 13 fournis par l'application.
> - ~~**Roblox Game Pipeline : absent.** Il n'est ni dans la liste de la session, ni sur le disque, ni dans le dépôt.~~ **Mise à jour (13/12/2026, Pack 3) :** il est installé, en activation manuelle uniquement (voir la section 7). Son usage reste réservé au propriétaire (D-50, D-51).
> - **Après l'import du Pack 3 : 40 Skills** synchronisés pour le jeu, soit **37 Skills Roblox** et **3 propres au projet** (section 7).
> - Cet inventaire est une **photographie** : la liste peut changer d'une session à l'autre. La revérifier en cas de doute.

## 1. Méthode
- **Liste de la session :** Skills proposés par l'outil Skill.
- **Disque :**
  - dossiers synchronisés (`/root/.claude/skills/synced/…`) : nom, `SKILL.md`, fichiers annexes ;
  - Skills publics (`/mnt/skills/public`) ;
  - modèles (`/mnt/skills/examples`) ;
  - extensions (`/root/.claude/plugins`).
- **PC :**
  - le dépôt `grand-casino` ne contient pas de dossier `.claude` ;
  - le dossier personnel n'a pas de dossier `.claude` visible ;
  - il existe un dossier `.roblox-tools`, non connecté à la session, donc non inspecté.
- **Chargement réel :** `roblox-economy-balancing` (Skill Roblox ajouté récemment) se charge correctement. Les autres Skills ont été vérifiés **sur le disque** (fichier présent et nom correct), sans être chargés, par économie de quota.
- **Dépendances :**
  - renvois d'un Skill vers d'autres Skills ;
  - fichiers annexes cités ;
  - outils installés dans la session.

## 2. Skills accessibles (63)

### Roblox (32, synchronisés)
| Skill | Remarque |
|---|---|
| `roblox-architecture`, `roblox-luau`, `roblox-networking`, `roblox-data-stores`, `roblox-security`, `roblox-performance`, `roblox-physics`, `roblox-input`, `roblox-ui`, `roblox-audio`, `roblox-characters-animation`, `roblox-world-building`, `roblox-npc-ai`, `roblox-teleport-matchmaking`, `roblox-testing`, `roblox-code-review`, `roblox-studio-mcp`, `roblox-game-systems` | Skills techniques détaillés (6 à 13 Ko), souvent avec des fichiers de référence. Tous présents |
| `roblox-game-ux`, `roblox-world-level-design`, `roblox-economy-balancing`, `roblox-quest-progression-systems`, `roblox-retention-monetization`, `roblox-monetization-optimization`, `roblox-security-economy`, `roblox-social-systems`, `roblox-analytics-instrumentation`, `roblox-animation-audio-feedback`, `roblox-mobile-playtest`, `roblox-combat-systems` | Skills de conception, courts (2 à 3 Ko) |
| `roblox-ultimate-developer`, `roblox-debugger` | Skills personnels du propriétaire, déjà utilisés |

### Autres Skills synchronisés (18)
- **Propres au projet :** `casino-game-designer`, `premium-world-builder`, `grand-casino-ajout-decor`.
- **Documents :** `docs`, `docx`, `pdf`, `pptx`, `xlsx`.
- **Navigateurs et PC :** `built-in-browser`, `chrome-browser`, `computer-use`.
- **Divers :** `artifact-emulator`, `deep-research`, `google-workspace`, `import-memory`, `morning`, `skill-creator`, `video-making`.

### Fournis par l'application (13)
- **Avec un dossier sur le disque :** `file-reading`, `frontend-design`, `pdf-reading`, `product-self-knowledge`.
- **Sans dossier local**, servis par l'application : `dataviz`, `artifact-design`, `artifact-diagramming`, `artifact-capabilities`, `cowork-plugin`, `explain-usage`, `setup-claude`, `claude-in-chrome`, `plugin-authoring`.

## 3. Disponibles, mais utilisables ou non ?

| Catégorie | Skills | État |
|---|---|---|
| **Utilisables tout de suite** pour GRAND CASINO | Les 32 Skills Roblox, `casino-game-designer`, `premium-world-builder`, `grand-casino-ajout-decor` | ✅ Studio est joignable par son serveur MCP (« announced » sur le PC) |
| Utilisables, avec des outils présents | `docx`, `pdf`, `pptx`, `xlsx`, `artifact-emulator`, `video-making`, `docs` | ✅ Les outils nécessaires sont installés : bibliothèques Python et Node, LibreOffice, ffmpeg, Playwright, connecteur Docs |
| Utilisables sous condition | `built-in-browser`, `chrome-browser`, `claude-in-chrome`, `computer-use` | ⚠️ Il faut que l'application de bureau ou Chrome soit ouverte sur le PC |
| Utilisable, mais coûteux | `deep-research` | ⚠️ Lance des agents : seulement sur demande (D-50) |
| **Non utilisables actuellement** | `google-workspace`, `morning` | ❌ Aucune connexion Google, agenda ou messagerie dans la session |
| Non vérifiés par chargement | Les 9 Skills fournis sans dossier local | Listés par la session ; inutiles pour cette tâche |
| **Présents sur le disque mais non proposés** | `session-start-hook` (nom `startup-hook-skill`) ; copies publiques de `docx`, `pdf`, `pptx`, `xlsx` ; une trentaine de modèles dans `/mnt/skills/examples` | Ne comptent pas parmi les Skills accessibles |

## 4. Doublons et chevauchements
- **`docx`, `pdf`, `pptx`, `xlsx`** existent en deux exemplaires sur le disque : public et synchronisé. Seule la version synchronisée (`anthropic-skills:`) est proposée. Ce n'est pas gênant.
- **Navigateur Chrome :** `chrome-browser` et `claude-in-chrome` visent le même navigateur.
- **Code :** `roblox-ultimate-developer` recoupe `roblox-luau` et `roblox-architecture`, plus détaillés.
- **Bugs :** `roblox-debugger` recoupe `roblox-code-review`.
- **Sécurité :** `roblox-security`, `roblox-security-economy` et `roblox-networking` se recoupent tous les trois sur la validation des échanges.
- **Économie :**
  - `roblox-retention-monetization` et `roblox-monetization-optimization` sont presque identiques ;
  - `roblox-economy-balancing` et `casino-game-designer` se recoupent.
- **Décor :** `grand-casino-ajout-decor`, `premium-world-builder`, `roblox-world-building` et `roblox-world-level-design` se recoupent.
- **Son et animation :** `roblox-animation-audio-feedback` recoupe `roblox-audio` et `roblox-characters-animation`.
- **Tests :** `roblox-testing` recoupe `roblox-mobile-playtest` et `roblox-studio-mcp`.

Les préséances retenues sont dans [[CLAUDE]], section 8.5.

## 5. Conflits avec les décisions du projet
| Recommandation d'un Skill | Décision du projet qui l'emporte |
|---|---|
| Passes de jeu, boosts et multiplicateurs payants, offres à durée limitée (`roblox-monetization-optimization`, `roblox-retention-monetization`, `roblox-economy-balancing`) | D-01 : pas d'avantage payant, pas d'achat de Crédits contre des Robux, pas de pression d'achat |
| Échanges et dons entre joueurs (`roblox-social-systems`, `roblox-security-economy`) | D-02 : Aile Prestige solo. Aucun échange de valeur prévu |
| `ProfileStore` pour la sauvegarde (`roblox-data-stores`, `roblox-game-systems`) | Le module `Profils` du projet est conservé |
| Rojo, Wally, Knit, Jest Lua, TestEZ, Lune, run-in-roblox, Zap, Blink, React-lua, Fusion, Vide, StyLua | Absents du projet et de la session (`rojo`, `wally`, `lune`, `stylua`, `selene` introuvables ; installation impossible, le réseau étant fermé). Pas d'introduction sans accord |
| Réécritures, passage général en `--!strict` | Petits changements, avec archivage préalable (« ne rien détruire ») |

## 6. Dépendances manquantes
- **15 Skills cités mais non installés.** Ils sont cités par les Skills Roblox, probablement issus d'un ensemble plus grand. Leurs équivalents sont dans [[CLAUDE]], section 8.5 :
  - `roblox-playtest-qa` (6 renvois), `roblox-monetization` (5), `roblox-tooling` (4), `roblox-open-cloud` (3) ;
  - `roblox-text-chat` (3) ; `roblox-performance-optimization`, `roblox-datastore-persistence`, `roblox-analytics-liveops`, `roblox-liveops-roadmap` (2 chacun) ;
  - `roblox-ts`, `roblox-ui-implementation`, `roblox-debugging-bugfix`, `roblox-triage`, `roblox-to-issues`, `roblox-policy-compliance` (1 chacun).
- **Fichiers de référence** cités dans les Skills : tous présents. Les seuls signalements concernent `pptx` et sont de faux positifs (exemples de commandes).
- ~~**Roblox Game Pipeline :** introuvable. S'il existe sur le PC (par exemple dans Claude Code), il n'est pas accessible depuis cette session.~~ Installé depuis le Pack 3 (section 7).

## 7. Mise à jour du 13/12/2026 : import du Pack 3 (D-51)

✅ Vérifié par Claude Code sur le PC le 13/12/2026, en lecture seule (aucune suppression ni modification).

- **Pack 3 :** `roblox-vfx`, `roblox-ui-maker`, `roblox-trailer`, `roblox-game-score` et `roblox-game-pipeline`.
- **Total :** 40 Skills synchronisés pour le jeu, soit **37 Skills Roblox** (les 32 de la section 2 et les 5 du Pack 3) et **3 propres au projet** (`casino-game-designer`, `premium-world-builder`, `grand-casino-ajout-decor`).
- **Copies en double :** les 5 Skills du Pack 3 existent dans `~/.claude/skills/` (copie locale) et dans la copie synchronisée (`~/.claude/plugins/synced/…`).
  - Les fichiers actifs sont **identiques** dans les deux copies.
  - Seule la copie locale contient les 7 sauvegardes `.original` et 2 fichiers de cache Python.
  - C'est la copie locale que la session utilise. Les deux copies sont conservées (D-51).
- **Correctifs Windows :** 7 fichiers corrigés, présents dans les deux copies (`SKILL.md` de Game Pipeline ; `cdp.mjs`, `export.mjs`, `mockshot.mjs`, `calibrate_rows.py` et `fit_text.py` de UI Maker ; `clip_frames.py` de VFX). Chacun diffère bien de son `.original`.
- **Game Pipeline :** `disable-model-invocation: true` dans les deux copies. Claude ne peut pas le lancer de lui-même.
- **Python :** `python3` mène à l'environnement `~/.claude/venvs/roblox-skills-py313` (Python 3.13.17), avec NumPy 2.5.5 et Pillow 13.0.0.
- **Corbeille :** `~/.claude/skills/.trash` contient une ancienne copie de `grand-casino-ajout-decor`. Elle est sans effet et a été laissée en place.
- ⚠️ **Non vérifié :** chargement réel des 5 Skills, par économie de quota. Les dépendances de `roblox-game-score` (générateur local ACE-Step) ne sont pas disponibles à ce jour.

| Skill | Usage décidé (D-51) |
|---|---|
| `roblox-vfx` | Particules, effets lumineux, pouvoirs, récompenses, animations visuelles |
| `roblox-ui-maker` | Interfaces premium, menus, HUD, compatibilité mobile, dans la direction artistique de GRAND CASINO |
| `roblox-trailer` | Bandes-annonces et contenus promotionnels, sur demande du propriétaire |
| `roblox-game-score` | Compositions musicales, quand les dépendances seront disponibles |
| `roblox-game-pipeline` | Activation manuelle uniquement |
