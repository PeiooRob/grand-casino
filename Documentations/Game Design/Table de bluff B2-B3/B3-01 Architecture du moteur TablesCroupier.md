---
type: architecture
statut: propose
maj: 2026-12-19
source: D-82, D-86, D-93, D-96, D-113, D-116 à D-120 ; B0-10 Plan technique (base mise à jour) ; copie Scripts/ (CartesMulti, Recompenses, Statistiques, Profils, lecture seule) ; bonnes pratiques Roblox relevées le 18/12/2026 ; skills roblox-architecture, roblox-networking et roblox-security-economy
tags: [grand-casino, architecture, systeme/cartes, multijoueur, statut/propose]
---

# B3-01 — Architecture du moteur TablesCroupier

Retour : [[Table de bluff - B2 et B3 (dossier commun)]] · base : [[B0-10 Plan technique]] · règles : [[B2-01 Règles consolidées et cas particuliers]].

> [!important] Statut
> - Le **principe** est ✅ validé (D-82) : un moteur indépendant et réutilisable, `TablesCroupier`, distinct de `CartesMulti`, pour le Bluff, le Contrat secret, le Pli d'or et la Soirée VIP. **Aucune modification des anciens jeux de cartes.**
> - Le **détail** de cette note est une 💡 proposition d'architecture, à valider avec le dossier.
> - **Rien n'est créé.** Aucun module, aucun dossier, aucune modification dans Studio. B4 attend une autorisation ([[B3-06 Autorisations nécessaires]]).
> - Les faits tirés de la copie `Scripts/` sont à relire dans Studio au début de B4 (la copie peut être en retard).

## 1. Principes

1. **Le serveur décide de tout.** Le client n'envoie que des intentions et dessine ce qu'on lui montre.
2. **Les règles sont pures.** Les modules de règles ne connaissent pas Roblox : ils reçoivent un état et une action, et rendent un nouvel état et des événements. On peut les tester seuls et les comparer au simulateur.
3. **Le moteur ne connaît pas le Bluff.** Il gère des tables, des sièges, des phases, des délais, la diffusion et les incidents. Chaque jeu lui fournit un module de règles qui respecte la même interface.
4. **Rien de secret ne quitte le serveur** sauf vers son propriétaire ([[B3-02 Confidentialité, réseau et protections]]).
5. **Jouable d'abord, récompenses ensuite** (D-120). De B4 à B6, le moteur calcule les résultats mais ne verse rien et n'écrit rien dans les profils.
6. **Tout est neuf et séparé.** Désactiver un seul script retire le moteur ([[B3-03 Déconnexions, erreurs et restauration]]).

## 2. Organisation des modules

```text
ReplicatedStorage
  TablesCroupier/                       (dossier)
    Config          paramètres par jeu : délais, tailles, options (mort subite, joker, récompenses)
    Protocole       noms et formes des messages (types Luau), valeurs autorisées
    Textes          tous les textes affichés, en un seul endroit (lexique, nom public)
    Regles/
      Bluff         règles PURES du Bluff (aucune dépendance à Roblox)
      Cloture       statuts finaux PURS (admissibilité, forfait, palier, dix règles)
    Remotes/        créés par le serveur : Action, Etat, Prive

ServerScriptService
  TablesCroupier/                       (Script, seul point d'entrée du serveur)
    Tables          découverte et validation des tables du décor (contrat de B3-04)
    Sieges          attribution atomique des places, départs, réservation à la déconnexion
    Partie          machine à états d'une table ; un objet par table
    Horloge         délais gardés (identifiant de partie + numéro de phase)
    Diffusion       vues publique, privée et spectateur ; choix des destinataires
    MaitreDeJeu     ordres de mise en scène (désigner, distribuer, retourner, annoncer)
    Resultats       résultat en quatre étapes, identifiant de partie, journal
    Recompenses     adaptateur vers les systèmes existants — INACTIF jusqu'à B7
    Garde           limite de débit, validation des requêtes, durée maximale, arrêt du serveur
    Diagnostic      passerelle Studio « TestTablesCroupier » (joueurs simulés, donne imposée)

StarterPlayer.StarterPlayerScripts
  ClientTablesCroupier/                 (LocalScript, seul point d'entrée du client)
    Interface       écrans de B2 : main, annonce, décision, points, incidents, résultat
    Commandes       InputContext de la table ; invites selon PreferredInput
    Camera          caméra de table par siège, vue spectateur, retour à la caméra normale
    Scene           cartes 3D locales, halos, mise en scène du maître de jeu
    Sons            sons locaux (API audio actuelle)
    Spectateur      vue et commandes du spectateur
```

Changements par rapport à B0-10 :

| Changement | Raison |
|---|---|
| `Bluff.coupAutomatique` et le croupier qui joue pour un absent : **supprimés** | Aucun ordinateur ne joue à la place d'un absent (D-90, D-93) |
| Nouveau module pur `Cloture` | Les dix règles de clôture (D-118) ; équivalent de `cloture.py` du simulateur |
| Nouveau module `Resultats` | Résultat en quatre étapes avec identifiant de partie (D-86) |
| `Croupier` renommé `MaitreDeJeu` | Lexique (D-116) ; le nom du moteur, `TablesCroupier`, reste celui de D-82 et ne s'affiche jamais |
| Nouveau module `Textes` | Un seul endroit pour les textes et le nom public |
| `Statistiques` propre à la table : **reporté à B7** | Rien n'est enregistré avant B7 |
| `Info` (fonction) remplacé par des attributs publics sur la table | Lutrin et totem lisent l'état sans requête ; aucun appel du serveur vers le client |
| Cartes 3D créées par le client (`Scene`) | Une carte cachée n'a pas de face chez les autres joueurs (D-92) |

## 3. Qui fait quoi

| Sujet | Serveur | Client |
|---|---|---|
| Mélange, distribution | Seul ; générateur du serveur | Rien ; reçoit sa main |
| Mains | Les garde toutes | Ne connaît que la sienne |
| Tour, décideur, premier annonceur | Calcule | Affiche |
| Annonce, décision | Vérifie (phase, joueur, partie, carte, valeur) et résout | Envoie l'intention |
| Points publics | Calcule et diffuse | Affiche |
| Points secrets | Calcule ; envoie au seul auteur | Affiche les siens |
| Délais | Seule référence ; envoie l'échéance | Dessine le chronomètre d'après l'heure du serveur |
| Déconnexions, suspensions | Décide | Affiche |
| Clôture, statuts, récompenses | Calcule ; rien de versé avant B7 | Affiche le résultat reçu |
| Caméra, animations, sons, cartes 3D | Donne des ordres datés | Exécute, selon l'appareil |
| Commandes | — | `InputContext` actif à la table seulement |
| État pour le lutrin et le totem | Attributs publics sur le modèle de table | Lit et dessine |

## 4. Interface d'un module de règles

Tout jeu branché sur le moteur fournit ces fonctions. Elles ne lisent ni l'heure, ni le réseau, ni le monde.

```lua
--!strict
-- Regles/Bluff : fonctions pures. L'aléa vient d'un Random fourni par le serveur
-- (ou d'une donne imposée par la passerelle de diagnostic, en Studio seulement).
Bluff.nouvelle(sieges: {number}, options: Options, donne: Donne) -> Etat
Bluff.attendu(etat: Etat) -> { siege: number, action: "annonce" | "decision" }?
Bluff.annoncer(etat, siege, indexCarte, valeur) -> (boolean, {Evenement})
Bluff.decider(etat, siege, "croire" | "defier") -> (boolean, {Evenement})
Bluff.expirer(etat, siege) -> {Evenement}                -- délai écoulé d'un joueur présent
Bluff.absenter(etat, siege) -> {Evenement}               -- déconnexion reconnue : transmission ou neutralisation
Bluff.retirer(etat, siege, motif) -> {Evenement}         -- exclusion, « Quitter », siège perdu
Bluff.fini(etat) -> boolean
Bluff.classement(etat) -> Classement                     -- total, bluffs démasqués, mort subite, partage
Bluff.vuePublique(etat) -> VuePublique
Bluff.vuePrivee(etat, siege) -> VuePrivee
```

- Chaque **événement** porte un champ `public` et, au besoin, un champ `prive` par siège. `Diffusion` n'a qu'à les acheminer : elle ne peut pas se tromper de destinataire.
- `Cloture.statuts(etat, contexte)` rend un statut par siège ([[B2-01 Règles consolidées et cas particuliers]], § 6), sans rien verser.
- Le Contrat secret et le Pli d'or auront leur propre module, avec la même interface. Le moteur ne change pas.

## 5. Une partie, côté serveur

```text
Tables  : trouve les modèles étiquetés « TableCroupier », les valide, crée une Partie par table
Sieges  : un joueur s'assoit → place attribuée en une seule opération, sans attente
Partie  : Libre → Attente → Départ imminent → Distribution
          → [Annonce → Décision → Résolution] × joueurs × 3 → (Mort subite)
          → Révélation finale → Résultat → Revanche → Attente ou Libre
Horloge : à chaque phase, UNE échéance. À l'échéance, elle vérifie l'identifiant de partie
          et le numéro de phase avant d'agir : un ancien délai ne peut rien relancer
Diffusion : après chaque action résolue, envoie les événements aux bons destinataires
Resultats : à la dernière action résolue, fige le résultat sous l'identifiant de partie
```

- **Identifiant de partie** : créé au départ de chaque partie (`HttpService:GenerateGUID`), présent dans chaque message et chaque délai. Il servira de référence unique aux versements en B7.
- **Numéro de phase** : augmente à chaque changement de phase. Une requête qui porte un ancien numéro est ignorée.
- **Aucune boucle par image** côté serveur : tout est déclenché par une action ou une échéance.
- **Plusieurs tables** : les objets `Partie` sont indépendants. Ajouter une table revient à poser un modèle conforme dans le décor (D-116 : une, puis deux, compatible avec quatre).

## 6. Réglages (`Config`)

| Réglage | Valeur de départ | État |
|---|---|---|
| Interrupteur général `ACTIF` | `true` ; `false` coupe le moteur sans rien retirer ([[B3-03 Déconnexions, erreurs et restauration]] § 4) | 💡 proposition de B3 |
| Délai d'annonce, de décision, prolongation | 15 s, 10 s, 10 s | ⏳ D-105 |
| Réservation du siège, suspension | 30 s cumulées ; 30 s par interruption, 60 s cumulées | ✅ D-93 |
| Exclusion | Troisième expiration | ✅ D-105 |
| Mort subite | « A » | ✅ D-108 |
| Joker de défi | `false` | ✅ D-114 |
| Récompenses | `false` jusqu'à B7 | ✅ D-120 |
| Départ, décompte, revanche | Tous prêts ; 3 s ; 12 s | 💡 propositions de B2 |
| Durée maximale d'une partie | 12 minutes | 💡 calcul : pire cas d'environ 9 min 40 à quatre joueurs, mort subite et suspension comprises |
| Limite de débit | 12 requêtes par seconde et par joueur | 💡 procédé de `CartesMulti` |

Les réglages sont lus au démarrage. Aucun n'est modifiable par le client.

## 7. Liens avec l'existant

| Système existant | Lien | Quand | Modifié ? |
|---|---|---|---|
| `CartesMulti` et les jeux de cartes actuels | **Aucun.** Quelques procédés sont recopiés (place attribuée sans attente, délais gardés) | — | Non |
| `Profils`, `ModeTestStudio` | Profils isolés pendant les essais | B4 | Non |
| `Recompenses.Donner`, `Recompenses.DonnerDistinct` | Appelés par l'adaptateur | **B7** 🔒 | Non (appel seulement) |
| `Statistiques.FinPartie` | Aujourd'hui, toute non-victoire remet la série à zéro : un résultat « neutre » est nécessaire | **B7** 🔒 | Oui, sur autorisation |
| `Missions`, `Evenements`, compagnons | Par `Statistiques` et l'adaptateur | **B7** 🔒 | À décider |
| `GestionLumieres` | La lumière de la table porte l'étiquette `LumiereCasino` | B5 | Non prévu |
| Accès aux étages (`CasinoConfig.ZONES`) | Lot A1 | **A1** 🔒 | Oui, sur autorisation |
| Aile Prestige, Arena Royale | **Aucun** | — | Non |

## 8. Pratiques Roblox retenues

Relevées dans les recommandations de Roblox consultées le 18/12/2026 ; à confirmer au début de B4, car elles évoluent.

| Pratique | Usage |
|---|---|
| Système d'actions d'entrée (`InputContext`, `InputAction`, `InputBinding`) | Commandes de la table, à la place de `ContextActionService` |
| `UserInputService.PreferredInput` | Choix des invites (clavier, tactile, manette) |
| API audio actuelle (`AudioPlayer`, `AudioEmitter`, `AudioListener`, `Wire`) | Sons de la table, à la place de `Sound` |
| `Player.Presence` | Attendre qu'un joueur soit vraiment chargé avant de l'installer ou de le réinstaller |
| `workspace:GetServerTimeNow()` | Échéances et synchronisation des animations |
| `UnreliableRemoteEvent` | Réservé à l'esthétique pure ; jamais pour l'état du jeu |
| Clés de stockage fondées sur l'identifiant du joueur | Pour tout stockage futur (B7) |
| `--!strict` | Dans tous les nouveaux modules, et seulement eux |
| Aucune bibliothèque externe | Règle du projet |

Pour le maître de jeu : animation de repos et gestes calculés (`IKControl`, D-92). Les graphes d'animation et la mise à niveau des articulations d'avatar sont à étudier en B6, sur un personnage d'essai.

## 9. Ce qui est reporté

| Sujet | Lot |
|---|---|
| Versements, statistiques, séries, missions, compagnons | B7 🔒 |
| Plafond, O4r, franchise, protection contre les parties rapides | B7 🔒 |
| Registre des adversaires, protection des 24 h, compteurs qui suivent le joueur | B7 🔒 (étude : [[B3-02 Confidentialité, réseau et protections]], § 6) |
| Reconnexion entre serveurs | Après mesure des vrais délais |
| Tutoriel 3D, entraînement contre Victoria, totem dynamique | Après le jalon 2 (D-120) |
| Deuxième table et deuxième maître de jeu | B7 |
| Joker de défi | Maquette seulement |

L'architecture leur réserve une place : l'adaptateur `Recompenses` existe dès B4 en mode « journal », et l'entraînement sera un deuxième « mode » de `Partie`, sans siège de joueur réel occupé par un ordinateur dans une vraie partie.
