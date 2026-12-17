---
type: architecture
statut: propose
maj: 2026-12-17
source: D-81 (option B validée en principe) ; CartesMulti (procédés réutilisés sans modification) ; bonnes pratiques Roblox du 16/12/2026 ; skills roblox-architecture, roblox-networking (principes généraux)
tags: [grand-casino, architecture, systeme/cartes, multijoueur, statut/propose]
---

# B0-10 — Plan technique détaillé (option B)

Retour : [[Table de bluff - B0 (dossier de conception)]].

> [!warning] Mise à jour du 17/12/2026 — base pour le lot B3, deux éléments dépassés
> - L'architecture est **validée** (D-82). La liste des modules reste une base pour le lot B3 (numérotation du Mac).
> - Dépassés : `Bluff.coupAutomatique` et le croupier qui joue pour un absent (D-93).
> - À ajouter en B3 : résultat en quatre étapes avec identifiant de partie (D-86), registre des adversaires (D-88), file de résultats (D-93). Chaque stockage demande une autorisation séparée.
>
> Détail : [[B1-01 Réconciliation B0 et B1]] et [[B1-02 Décisions C1 à C15 et statuts]], § 4.

> [!important] Cadre
> **Option B validée en principe (D-81)** : un moteur **indépendant** des anciens jeux de cartes, réutilisable pour les trois nouvelles tables (bluff, Contrat secret, Pli d'or) et la soirée VIP. **Aucune modification des anciens jeux.** Rien n'est créé pendant B0.

## 1. Nom et emplacement

Nom proposé : **`TablesCroupier`** (moteur commun), jeu `Bluff`.

```text
ReplicatedStorage
  TablesCroupier/                      (Folder)
    Config            (ModuleScript)   paramètres par jeu : délais, montants, options de règles
    Protocole         (ModuleScript)   noms et formes des messages réseau (types Luau)
    Regles/
      Bluff           (ModuleScript)   règles PURES (sans Roblox) : partagées client/serveur pour l'aide uniquement
    Remotes/          (Folder)         créés par le serveur : Action (RemoteEvent), Etat (RemoteEvent), Info (RemoteFunction)
ServerScriptService
  TablesCroupier/                      (Script, point d'entrée)
    Tables            (ModuleScript)   découverte des tables (étiquette CollectionService « TableCroupier »), sièges
    Sieges            (ModuleScript)   attribution atomique, file de spectateurs, levée
    Partie            (ModuleScript)   machine à états : attente → prêt → distribution → tours → fin → nettoyage
    Diffusion         (ModuleScript)   vues publique, privée, spectateur ; règles de confidentialité (B0-09)
    Croupier          (ModuleScript)   ordres d'animation, prénom, phrases ; pilote l'AnimationGraph
    Recompenses       (ModuleScript)   adaptateur vers Recompenses / Progression / Statistiques existants, référence unique
    Statistiques      (ModuleScript)   compteurs propres au bluff (bluffs, défis), séries, classements
    Garde             (ModuleScript)   limites de débit, durée maximale, nettoyage, BindToClose
    Diagnostic        (ModuleScript)   passerelle Studio « TestTablesCroupier » (joueurs simulés, gains simulés, vitesse)
StarterPlayerScripts
  ClientTablesCroupier/                (LocalScript)
    Interface         (ModuleScript)   main, annonce, décision, scores, historique, fin (direction artistique GRAND CASINO)
    Commandes         (ModuleScript)   InputContext « TableBluff » ; invites selon PreferredInput
    Camera            (ModuleScript)   caméra de table, libération, zoom de révélation
    Animations        (ModuleScript)   cartes 3D côté client (distribution, pose, retournement), synchronisées sur GetServerTimeNow
    Sons              (ModuleScript)   AudioPlayer / AudioEmitter ; son local du point privé
    Spectateur        (ModuleScript)   vue spectateur
```

Tables dans le monde : `Workspace.GrandCasino.TableBluff_<n>` (modèle avec `Seat` ×4, emplacement du croupier, centre du tapis), étiquette `TableCroupier`, attribut `Jeu = "Bluff"`.

## 2. Séparation demandée par le propriétaire

| Domaine | Module(s) |
|---|---|
| Règles du jeu | `Regles/Bluff` (pur, testable seul) |
| Gestion des parties | `Partie` |
| Sièges | `Sieges`, `Tables` |
| Serveur / client | `Protocole`, `Remotes`, `Diffusion` ↔ `ClientTablesCroupier` |
| Interfaces | `Interface` |
| Animations | `Croupier` (serveur, ordres), `Animations` (client, exécution) |
| Récompenses | `Recompenses` (adaptateur) |
| Paramètres d'équilibrage | `Config` |
| Statistiques et classements | `Statistiques` |
| Outils de test et de diagnostic | `Diagnostic`, passerelle Studio |

## 3. Interface du module de règles (pur)

```lua
-- Regles/Bluff : aucune dépendance à Roblox ; aléa injecté (Random) pour les essais reproductibles
Bluff.nouvelle(joueurs: {number}, options, rng) -> etat
Bluff.actif(etat) -> (indice, "annonce" | "decision")
Bluff.annoncer(etat, joueur, indexCarte, valeur) -> ok, evenements
Bluff.decider(etat, joueur, "croire" | "defier") -> ok, evenements
Bluff.coupAutomatique(etat) -> evenements            -- absence ou départ
Bluff.retirer(etat, joueur) -> evenements             -- départ : le croupier joue sa main
Bluff.vuePrivee(etat, joueur) / Bluff.vuePublique(etat) / Bluff.vueSpectateur(etat)
Bluff.fini(etat) -> bool ; Bluff.classement(etat) -> { gagnants, scores, departage }
```

Les événements produits distinguent `public` et `prive[joueur]` : `Diffusion` n'a qu'à les acheminer.

## 4. Machine à états d'une table

```text
Libre → Attente (1 joueur) → Prêts (2-3 : tous prêts ; 4 : décompte 10 s) → Distribution
     → [Annonce → Décision → (Révélation)] × (joueurs × 3) avec Fin de tour après chaque tour de table
     → Résultat → Revanche (15 s) → Attente ou Libre
Toute phase : départ d'un joueur → coup automatique / retrait ; < 2 joueurs → partie arrêtée, sans crédits
Toute phase : durée maximale dépassée → annulation, nettoyage
```

## 5. Réutilisation sans modification

| Existant | Usage | Modifié ? |
|---|---|---|
| `Recompenses.Donner(pl, credits, xp, "arcade:bluff")` | Crédits du vainqueur, rendement V2 | Non |
| Versement de l'XP de participation | `Progression` ou `DonnerDistinct` (à choisir, C5) | Non (appel seulement) |
| `Statistiques.FinPartie` | Seulement pour les victoires et défaites franches ; ex æquo : non appelé (série conservée, C7) | Non |
| `Missions`, `Evenements` | Branchés par `FinPartie` | Non |
| `Profils`, `ModeTestStudio` | Profils isolés pour les essais | Non |
| Procédés de `CartesMulti` (siège atomique, identifiant de partie, garde des délais, gains simulés) | **Recopiés et adaptés**, pas appelés | Non |

## 6. Réseau

- 3 objets : `Action` (client → serveur, intentions), `Etat` (serveur → client, vues), `Info` (fonction : état des tables pour le panneau).
- Formes fixes (`Protocole`), mêmes champs pour vérité et bluff.
- Synchronisation des animations : horodatage serveur (`workspace:GetServerTimeNow()`) dans chaque ordre.
- Taille : quelques centaines d'octets par message ; ≤ 2 messages par seconde et par table.

## 7. Bonnes pratiques Roblox retenues (16/12/2026)

- **Input Action System** (`InputContext`, `InputAction`, `InputBinding`) pour les commandes de table.
- **`UserInputService.PreferredInput`** pour les invites (pas `TouchEnabled`).
- **Animation Graphs** (`AnimationTrack:SetParameter`) pour le croupier.
- **Nouvelle API audio** (`AudioPlayer`, `AudioEmitter`, `AudioListener`, `Wire`).
- **`Player.Presence`** : attendre qu'un joueur soit vraiment chargé avant de l'installer.
- `--!strict` seulement dans les nouveaux modules.
- Pas de bibliothèque externe (CLAUDE.md § 8.5).

## 8. Performances (60 à 80 joueurs)

- Cartes 3D : 20 au plus par table ; réutilisées d'une partie à l'autre (pas de création à chaque coup).
- Croupier : un personnage par table, animations légères ; aucune physique.
- Lumières : au plus 1 par table, étiquette `LumiereCasino`.
- Aucun calcul par image côté serveur ; minuteurs à base de `task.delay` gardés.
- Interfaces construites une fois, mises à jour en place.

## 9. Retour en arrière

- Tout le nouveau code dans des dossiers neufs ; désactiver le script `TablesCroupier` suffit à retirer la table.
- Décor retiré du 2e étage rangé dans `ServerStorage.Bluff_Retires` ; module de bascule `ServerStorage.Bluff_Bascule`.
- Aucun script existant n'est modifié, sauf le plan d'accès aux étages (lot séparé, sur accord).
