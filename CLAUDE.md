# CLAUDE.md — Instructions permanentes du projet GRAND CASINO

> Ce fichier est lu **avant chaque intervention** sur le projet. Il fixe les règles de travail validées par le propriétaire du projet et indique les documents à consulter.
> Dernière mise à jour : 09/12/2026.

## 1. Le projet en une phrase

GRAND CASINO est un jeu Roblox (place « Casino royal », placeId 136175970921620, universeId 10777332487). C'est un casino de luxe **sans aucun pari**. On y gagne des Crédits virtuels par l'habileté et la réflexion, puis on progresse : niveaux, zones, compagnons, titres et Aile Prestige.

## 2. Règles absolues (validées par le propriétaire)

Le détail et l'historique de ces règles se trouvent dans [[Règles permanentes de travail]] et [[Décisions validées]].

1. **Aucun pari, aucune mise et aucun hasard dans les gains.**
   - Pas de pay-to-win.
   - Aucun achat de Crédits contre des Robux.
   - Les Robux ne servent qu'à des cosmétiques.
2. **Ne rien détruire.**
   - Avant de modifier un script, l'archiver dans `ServerStorage.AncienneVersionScripts`.
   - L'archive porte le suffixe `_Avant<Etape>` et les attributs `ParentOrigine` et `NomOrigine`.
   - Le décor retiré est rangé dans `ServerStorage`, jamais supprimé.
3. **Ne rien publier.** On sauvegarde la place, on ne publie jamais.
4. **Préserver toutes les données existantes.**
   - Les tests se font avec des **profils de test isolés**.
   - Ne jamais toucher aux données personnelles du propriétaire ni à son profil réel.
5. **Ne jamais présenter un test fictif comme un test réel.**
   - Toujours séparer ce qui a été testé de ce qui ne l'a pas été.
   - Toujours séparer ce qui a été vérifié de ce qui est supposé.
6. **Ne pas modifier les autres bâtiments** quand on travaille sur une zone précise.
7. **L'Aile Prestige reste solo uniquement.**
8. **La protection du Salon Rubis est la priorité absolue.**
9. **Le Salon Saphir a une apparence validée.** Ne plus la modifier sans nécessité.
10. **Économie V2 :**
    - Les paramètres sont validés et restent tels qu'installés.
    - Ne pas toucher au Rebirth ni aux seuils de Prestige pour l'instant.
11. **Ne pas commencer** Azure Network, Sapphire Control ni le Cœur de Saphir sans demande explicite.
12. **Toujours répondre en français.** Les comptes rendus sont honnêtes et sobres.
13. **GitHub :**
    - Claude n'effectue aucun commit ni push.
    - Le propriétaire gère le dépôt avec GitHub Desktop.
    - Claude ne supprime aucun fichier du dépôt.
14. **Une idée n'est jamais considérée comme validée** sans l'accord explicite du propriétaire.

## 3. À lire avant chaque intervention

| Ordre | Document | Pourquoi |
|---|---|---|
| 1 | [[Accueil]] | Plan de la documentation |
| 2 | [[Décisions validées]] | Ce qui est acquis et ne doit pas être remis en cause |
| 3 | [[Feuille de route]] et [[Tableau Kanban]] | Ce qui est en cours et la prochaine étape |
| 4 | [[Sapphire Tactics - Point de reprise]] | Dernier chantier interrompu |
| 5 | [[Problèmes connus]] | Pièges et défauts connus |
| 6 | La note du domaine concerné (Architecture, Game Design, Économie…) | Détails techniques |

Dans Roblox Studio, la documentation interne se trouve dans les scripts désactivés :
- `ServerStorage.DOC_ArchitectureAilePrestige`
- `ServerStorage.DOC_EconomieGrandCasino_V2`
- `ServerStorage.NOTES_IdeesFutures`

Ces trois scripts restent la référence technique côté Studio. Ce dépôt en est la mémoire structurée.

## 4. Mise à jour obligatoire de la documentation

Quand Claude a accès au dossier `grand-casino`, il **met à jour les notes concernées** après chaque modification importante, chaque correction de bug et chaque décision validée :

| Événement | Notes à mettre à jour |
|---|---|
| Modification de script ou de système | Note d'architecture concernée, [[Journal de développement]] |
| Nouvelle mécanique ou nouveau jeu | Note de Game Design, [[Feuille de route]], [[Tableau Kanban]] |
| Changement économique | [[Économie V2]] (ou la note économique concernée) |
| Décision approuvée par le propriétaire | [[Décisions validées]], avec date et formulation exacte |
| Bug trouvé ou corrigé | [[Bugs - Index]], [[Problèmes connus]] et le test associé dans [[Registre des tests]] |
| Sauvegarde de la place | [[Versions et sauvegardes]] |
| Proposition non validée | [[Idées - Index]] (jamais dans Décisions validées) |

Pour chaque note modifiée :
- changer le champ `maj:` du frontmatter ;
- garder les marqueurs de fiabilité ✅, ⚠️ et 💡 (voir [[Accueil]]) ;
- ne jamais effacer l'historique : barrer (`~~texte~~`) ou déplacer vers l'historique plutôt que supprimer.

## 5. Méthode de travail dans Roblox Studio

- **Connexion :**
  - Roblox Studio passe par le serveur MCP local, à travers l'app Claude sur le PC.
  - L'identifiant du Studio change d'une session à l'autre : appeler d'abord `list_roblox_studios`.
- **Appels longs :** au-delà d'environ 30 s, l'appel expire.
  - Lancer le travail lourd dans un `task.spawn`.
  - Récupérer les journaux via `_G`.
- **Tests :**
  - Utiliser les passerelles Studio et les profils isolés (voir [[Tests et passerelles Studio]]).
  - Ne jamais tester avec le vrai profil.
- **Après une étape :**
  - Arrêter le mode Play.
  - Sauvegarder la place sans publier.
  - Faire un compte rendu court : ajouté, retiré, testé et comment, non vérifié.
- **Lumières :**
  - Toute nouvelle lumière reçoit l'étiquette `LumiereCasino` (dans le casino) ou `LumiereNuit` (dans la ville).
  - Raison : le moteur ignore les lumières au-delà d'environ 64.

## 6. Accès au dépôt local

- Chemin : `C:\Users\pierr\Documents\GitHub\grand-casino`. Le dépôt est aussi le coffre Obsidian.
- L'accès se donne **par conversation**. Dans une nouvelle conversation, Claude redemande l'accès, ou le propriétaire ajoute le dossier via « Add folder » dans l'app Claude.
- Claude peut créer et remplacer des fichiers, mais pas les supprimer.
- Dossiers :
  - `Documentations/` : 8 sous-dossiers ;
  - `Scripts/` : copie en lecture seule des 116 scripts actifs, exportée le 09/12/2026. Voir `Scripts/INDEX.md` et `Scripts/README.md` ;
  - `Assets/`, `Tests/` : vides au 09/12/2026.

## 7. Le dossier `Scripts/`

- **Roblox Studio reste la seule référence du code.**
  - `Scripts/` n'est qu'une **copie**.
  - Aucune synchronisation n'est active : ni Script Sync, ni Rojo.
  - Ne jamais modifier ces fichiers en pensant modifier le jeu.
- **Pour lire le code**, `Scripts/` évite d'ouvrir Studio. Avant toute modification, il faut quand même relire le script dans Studio, car la copie peut être périmée.
- **Après une modification de scripts dans Studio**, proposer un nouvel export pour garder la copie à jour.
  - Il se fait en lecture seule.
  - Chaque fichier est vérifié par sa taille, son nombre de lignes et son empreinte FNV-1a calculée dans Studio.
  - Il faut aussi mettre à jour `Scripts/INDEX.md` et `Scripts/export-manifest.json`.
- **Conventions des fichiers :**
  - `.server.luau` pour un Script, `.client.luau` pour un LocalScript, `.luau` pour un ModuleScript ;
  - `Nom/init.<ext>` pour un script qui a des enfants.
- **Confidentialité :** n'exporter ni donnée de joueur ni secret. Faire un contrôle avant chaque export.
