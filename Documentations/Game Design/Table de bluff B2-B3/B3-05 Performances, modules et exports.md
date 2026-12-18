---
type: architecture
statut: propose
maj: 2026-12-18
source: D-116 (quatre tables), D-120 (60 à 80 joueurs) ; B0-07 et B0-10 § 8 ; Ascenseurs - Plan technique option C (diffusion en continu active, relevé de J1) ; CLAUDE.md § 5, § 7 et § 8 ; skills roblox-architecture et roblox-networking
tags: [grand-casino, architecture, performance, systeme/cartes, multijoueur, statut/propose]
---

# B3-05 — Performances, modules et exports

Retour : [[Table de bluff - B2 et B3 (dossier commun)]] · architecture : [[B3-01 Architecture du moteur TablesCroupier]].

> [!important] Statut
> - Demande du propriétaire (D-120) : prévoir les performances « avec 60 à 80 joueurs » et « l'organisation des modules et des futurs exports ».
> - Tout ce qui suit est un **budget prévisionnel** : des estimations et des règles de conception. **Rien n'a été mesuré**, puisque rien n'est construit. Les mesures se feront en B4, B5 et B6.

## 1. Ordre de grandeur

Avec quatre tables au plus (D-116), **16 joueurs** sont assis en même temps, plus les spectateurs. Sur un serveur de 60 à 80 joueurs, la plupart sont ailleurs dans le casino. Le coût de la table doit donc rester faible **pour ceux qui ne jouent pas**.

| Poste | Estimation | Règle de conception |
|---|---|---|
| Calcul du serveur | Négligeable | Aucune boucle par image ; tout part d'une action ou d'une échéance |
| Délais | Une échéance active par table | Délais gardés ; jamais un délai par joueur et par seconde |
| Messages | Au plus 2 événements par seconde et par table, moins de 200 octets chacun | Événements envoyés aux **seuls** joueurs de la table et spectateurs inscrits |
| Chronomètre | Un message par phase | L'échéance est une heure du serveur ; le client dessine seul |
| État pour lutrin et totem | Quelques attributs, modifiés à chaque changement de phase | Rien par seconde |
| Mémoire du serveur | Quelques kilo-octets par partie | Nettoyage à la fin ; tables indexées par joueur vidées à son départ |
| Pièces du décor | 120 à 180 par table (estimation de B0) | À mesurer en B5 ; pour mémoire, la place compte environ 75 000 pièces |
| Cartes 3D | 25 au plus par table, **chez les clients proches seulement** | Réserve de cartes réutilisées ; aucune création par coup |
| Maître de jeu | Un personnage par table | Racine ancrée, aucune physique ; gestes joués seulement pour les clients proches |
| Lumières | Une lumière réelle par table | Étiquette `LumiereCasino` ; le moteur ignore les lumières au-delà d'environ 64 |
| Interface | Construite une fois | Mise à jour en place ; aucune reconstruction par événement |

## 2. Pour les joueurs qui ne sont pas à la table

- Ils ne reçoivent **aucun** événement de partie.
- Ils voient la table comme un décor : plateau, sièges, maître de jeu au repos, lutrin.
- Les cartes 3D, les gestes détaillés et les sons ne sont joués que pour les clients proches de la table (seuil de distance réglable).
- Le client de la table ne tourne que lorsque le joueur est assis ou spectateur : son `InputContext` est désactivé ailleurs.

## 3. Diffusion en continu (`StreamingEnabled`)

D'après le relevé fait pour les ascenseurs, la diffusion en continu est **active** dans la place : un client n'a que les pièces proches.

| Conséquence | Réponse |
|---|---|
| Une table peut ne pas être chargée chez un client éloigné | Le client attend les éléments avec un délai ; le lutrin et le totem lisent des attributs, pas des pièces |
| Les éléments d'une table doivent arriver ensemble | Modèle de table en mode « atomique » (`ModelStreamingMode = Atomic`) |
| Un joueur qui s'assoit doit avoir toute la table | La table est proche de lui par définition ; contrôle au moment de s'asseoir |
| Retour d'un joueur reconnecté | Charger la zone avant de le replacer (`RequestStreamAroundAsync`), comme pour les ascenseurs |

⚠️ À revérifier dans Studio au début de B4 (réglage actuel et rayon de diffusion).

## 4. Téléphone

- Interface en proportion de la hauteur d'écran ; trois réglages (téléphone, tablette, ordinateur et manette).
- Animations courtes, sans flou ni effet plein écran ; option « réduire les mouvements ».
- Aucune image à télécharger pour la première table (cadres, filets, dégradés, texte).
- Aucun effet de particules permanent ; l'effet de victoire est bref.
- Essais prévus : simulateur d'appareils de Studio en B6 ; vrai téléphone par le propriétaire.

## 5. Mesures à faire (et quand)

| Mesure | Quand | Comment |
|---|---|---|
| Nombre de pièces et de lumières ajoutées | B5 | Comptage dans Studio, avant et après |
| Coût de rendu de la table | B5 | Mesures de rendu, comme pour le hall |
| Trafic d'une partie à 4 | B4 | Console du développeur, onglet réseau |
| Quatre tables actives en même temps | B4 puis B7 | Joueurs simulés par la passerelle (annoncés comme simulés) |
| Mémoire après 50 parties enchaînées | B4 | Recherche de fuite : la mémoire doit rester stable |
| Téléphone | B6 | Simulateur d'appareils, puis vrai appareil |
| Serveur plein | Avant publication | Essai réel : seul moyen de vérifier ([[Checklist avant publication]]) |

Aucune de ces mesures ne peut être présentée comme faite avant d'avoir été faite.

## 6. Organisation des modules

| Module | Côté | Pur ? | Dépend de | Testé par |
|---|---|---|---|---|
| `Config`, `Protocole`, `Textes` | Partagé | Oui | — | Lecture |
| `Regles/Bluff` | Partagé | **Oui** | `Config` | Parties de référence (T-A) |
| `Regles/Cloture` | Partagé | **Oui** | — | Cas de clôture (T-E1, T-E2, K-66) |
| `Tables`, `Sieges` | Serveur | Non | Décor (contrat) | Contrôle de table ; dernière place disputée |
| `Partie`, `Horloge` | Serveur | Non | Règles | Machine à états ; anciens délais |
| `Diffusion` | Serveur | Non | `Protocole` | Confidentialité (T-C) |
| `MaitreDeJeu` | Serveur | Non | — | Mêmes ordres pour vérité et bluff |
| `Resultats` | Serveur | Non | `Cloture` | Résultat figé une seule fois |
| `Recompenses` | Serveur | Non | Systèmes existants (B7) | Journal vide de B4 à B6 (T-E3) |
| `Garde` | Serveur | Non | — | Robustesse (T-S) |
| `Diagnostic` | Serveur, Studio | Non | Tous | — |
| `Interface`, `Commandes`, `Camera`, `Scene`, `Sons`, `Spectateur` | Client | Non | `Protocole`, `Textes` | Essais par appareil |

Règles :

- `--!strict` dans tous les nouveaux modules ; types des messages dans `Protocole`.
- Un seul script d'entrée par côté ; tout le reste en modules, chargés dans un ordre fixe.
- Aucune dépendance circulaire ; aucune variable globale partagée (`_G` réservé à la passerelle de diagnostic, comme dans le reste du projet).
- Le code partagé (`ReplicatedStorage`) est lisible par un client modifié : il ne contient **aucun secret**, aucun seuil de protection économique. Ces seuils vivront côté serveur en B7.
- Aucune bibliothèque externe.

## 7. Exports vers `Scripts/`

Roblox Studio reste la seule référence du code ; `Scripts/` n'est qu'une copie (CLAUDE.md § 7).

| Sujet | Règle |
|---|---|
| Emplacements | `Scripts/ReplicatedStorage/TablesCroupier/…`, `Scripts/ServerScriptService/TablesCroupier/…`, `Scripts/StarterPlayer/StarterPlayerScripts/ClientTablesCroupier/…` (à aligner sur l'arborescence réelle de `Scripts/` au premier export) |
| Noms de fichiers | `.luau` pour un module, `.server.luau` pour un script, `.client.luau` pour un script local ; `init.<ext>` pour un script qui a des enfants |
| Quand | Après chaque étape qui modifie des scripts (fin de B4, jalon 1, fin de B6, B7) |
| Contrôles | Taille, nombre de lignes et empreinte FNV-1a calculée dans Studio, pour chaque fichier |
| Index | `Scripts/INDEX.md` et `Scripts/export-manifest.json` mis à jour |
| Confidentialité | Aucun identifiant de joueur, aucun secret ; contrôle avant chaque export |
| Parties de référence | Exportées du simulateur dans `Tests/Table de bluff/` (emplacement à créer en B4), en données sans joueur réel |
| Graphify | Non relancé : la prochaine mise à jour attend la fin d'Azure Network (D-48) |

## 8. Documentation à tenir

À chaque étape : note d'architecture du moteur, [[Journal de développement]], [[Versions et sauvegardes]], [[Registre des tests]], [[Bugs - Index]] et [[Problèmes connus]] si besoin, [[Feuille de route]] et [[Tableau Kanban]].
