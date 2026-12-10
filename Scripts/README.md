---
type: architecture
statut: verifie
maj: 2026-12-09
tags: [grand-casino, architecture, statut/verifie]
---

# Scripts — copie du code de GRAND CASINO

Retour : [[Accueil]] · Liste complète : [INDEX](INDEX.md)

> [!warning] Copie en lecture seule
> - Ce dossier contient une **copie** du code des scripts actifs de Roblox Studio, faite le **09/12/2026** depuis la place « Casino royal » (placeId 136175970921620), en mode Edit.
> - **Roblox Studio reste la seule référence.** Modifier ces fichiers ne modifie pas le jeu : aucune synchronisation n'est active (ni Script Sync, ni Rojo).
> - Pour mettre la copie à jour, demander un nouvel export à Claude.

## Organisation

L'arborescence reprend celle de Studio, un dossier par service :

```
Scripts/
├── ServerScriptService/                → serveur : Scripts et ModuleScripts serveur
│   ├── AilePrestigeJeux/               → un script qui a des enfants devient un dossier
│   │   ├── init.server.luau            →   … le script lui-même
│   │   ├── RubyPrism/init.luau         →   … un module qui a lui-même un enfant
│   │   └── RubyPrism/Generateur.luau
│   ├── CartesMulti/Jeux/belote.luau    → un dossier (Folder) de Studio reste un dossier
│   └── Profils.luau
├── ReplicatedStorage/                  → ModuleScripts partagés serveur + client
│   └── AilePrestige/…
└── StarterPlayer/StarterPlayerScripts/ → client : LocalScripts
```

## Extensions

| Type Roblox | Extension | Où il s'exécute |
|---|---|---|
| `Script` | `.server.luau` | Serveur |
| `LocalScript` | `.client.luau` | Client (chaque joueur) |
| `ModuleScript` | `.luau` | Là où il est chargé (`require`) |

- Un script qui contient d'autres scripts est exporté sous la forme `NomDuScript/init.<extension>`, avec ses enfants dans le même dossier.
- Ces conventions sont celles de Rojo et de l'éditeur Luau. ⚠️ Elles ont été choisies pour la lisibilité ; **aucun outil de synchronisation n'est configuré**, et aucun fichier de projet (`default.project.json`) n'a été créé.

## Contenu exact

| Catégorie | Nombre |
|---|---|
| Scripts serveur (`Script`) | 24 |
| Scripts client (`LocalScript`) | 37 |
| ModuleScripts serveur (ServerScriptService) | 28 |
| ModuleScripts partagés (ReplicatedStorage) | 27 |
| **Total** | **130** fichiers, 35 250 lignes, 1 710 293 octets : **126** scripts présents dans Studio (33 960 lignes, 1 654 506 octets) + **4** fichiers historiques d'Azure Network (versions de l'étape 3 de `Solveur`, `Generateur`, `Avaries`, `Partie`, conservés à leur ancien emplacement `ServerStorage/AzureNetworkDev/` après leur déplacement de l'étape 4). Mise à jour du 10/12/2026 : voir INDEX |

Le détail, avec l'emplacement d'origine de chaque script, est dans [INDEX](INDEX.md). Le fichier `export-manifest.json` donne les mêmes informations dans un format lisible par un programme.

## Méthode et vérification

1. **Inventaire dans Studio** de tous les scripts de tous les services : actifs, désactivés, et contexte d'exécution.
2. **Lecture du code source** dans Studio, **sans aucune modification** :
   - lecture par lots, au format JSON ;
   - les gros scripts sont découpés sur des frontières de caractères UTF-8, puis recollés.
3. **Écriture des fichiers** octet pour octet :
   - encodage UTF-8, sans BOM ;
   - fins de ligne `\n` d'origine ;
   - aucune reformulation, aucun reformatage.
4. **Contrôle de chaque fichier** contre Studio :
   - taille en octets ;
   - nombre de lignes ;
   - empreinte FNV-1a 32 bits, calculée dans Studio puis sur le fichier.

   Résultat : **116 / 116 identiques**.
5. **Contrôle sur le PC** : la taille de chaque fichier écrit dans le dépôt a été relue.

## Contrôle de confidentialité

Recherches faites sur les 116 fichiers :

| Recherche | Résultat |
|---|---|
| Adresses web, webhooks, clés d'API, jetons, mots de passe, en-têtes d'autorisation, Open Cloud | **Aucun.** Les mots « secret » et « token » n'apparaissent que dans du code de jeu, par exemple « coffre secret » ou un compteur `st.token` |
| Adresses e-mail, adresses IP | Aucune |
| Identifiants de joueurs écrits en dur | **Aucun.** L'accès du propriétaire passe par `game.CreatorId`. La liste `ADMINS` d'`AnalyseEconomie` est vide ; `12345678` n'y est qu'un exemple en commentaire |
| Noms de joueurs écrits en dur | Aucun |
| Grands nombres | Identifiants publics de **ressources Roblox** : sons, images, emotes, musiques du DJ. Ils sont nécessaires au code et ne sont pas confidentiels |

Aucune donnée de joueur n'est exportée : les profils sont dans les DataStores de Roblox, pas dans les scripts. **Aucune ligne n'a donc été masquée**, et le code est complet.

## Ce qui n'est pas exporté

Voir la fin de l'[INDEX](INDEX.md) :
- `ServerStorage`, jamais exécuté par Roblox ;
- les 50 scripts désactivés `Workspace.GeneratedLayout` ;
- les 3 scripts d'animation des personnages décoratifs.
