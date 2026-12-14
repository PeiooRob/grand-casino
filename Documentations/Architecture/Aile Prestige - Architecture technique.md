---
type: architecture
statut: verifie
maj: 2026-12-14
source: ServerStorage.DOC_ArchitectureAilePrestige (01/12/2026), en-têtes des scripts, configs des salons (lus le 09/12/2026)
tags: [grand-casino, architecture, zone/aile-prestige, statut/verifie]
---

# Aile Prestige — Architecture technique

Retour : [[Architecture - Vue d'ensemble]] · Game design : [[Aile Prestige - Vue d'ensemble]].

## Principe ✅

> Un **moteur central unique** et un **registre de configuration par salon**. Ajouter un salon ou un mini-jeu revient à ajouter des modules : le moteur central ne change pas.

Cette architecture commune a été mise en place le **01/12/2026**. Les archives correspondantes portent le suffixe `_AvantArchitectureCommune`.

## 1. Registre des salons

Emplacement : `ReplicatedStorage.AilePrestige.Salons`.

Un module par salon (`Rubis`, `Saphir`) contient :
- `acces` : `{ niveau, prestige, maitrise }` ;
- `heritage` ;
- `jeux` : `{ id, config, client, statut = "actif" | "a_programmer" }` ;
- `epreuve`, `etoilesParJeu` ;
- `maitrise` : `{ titre, objet }` ;
- `attributs` : préfixe des attributs joueur ;
- `monde` : `{ volume, retour, regard, porte }` ;
- `theme` : couleurs.

## 2. Moteur central

Emplacement : `ServerScriptService.AilePrestigeJeux`.

| Fonction | Comportement |
|---|---|
| Bornes | Dossiers `Salons.<Salon>.Stations` et `Sanctuaire`. Attribut `Jeu` (ou `JeuPrevu`) = `ATTRIBUT` d'un module chargé. Une borne accueille un seul joueur ; elle est libérée à la fermeture, à l'éloignement ou à la déconnexion. |
| Accès | `DonneesAile.AccesOk` est vérifié à l'ouverture **et** au lancement. `module.Acces` sert pour une épreuve (étoiles requises). |
| Sessions | Une session par joueur, générée et jugée par le serveur. Personnage gelé. Boucle à 20 Hz. Fin forcée si le joueur meurt, s'éloigne à plus de 15 studs ou se déconnecte. |
| Étoiles | `module.Etoiles(res, diff)` : étoiles permanentes, jamais retirées. |
| Récompenses | Une seule fois par étoile. Le drapeau `Paye` est posé **avant** le versement. Épreuve : `module.ApresPartie(ctx)` avec `ctx.payer`, `ctx.titre` et `ctx.objet`. |
| Records | Par difficulté (`module.Record` si le jeu a une règle propre). |
| Classements | OrderedDataStore `AilePrestige_<ID>_v1`. Top 5 diffusé toutes les 5 min. **Jamais écrit depuis Studio ni pour un profil de test.** |
| Tutoriels | Drapeau `Tuto` par jeu (commande `tuto`). |
| Épreuves | Module de règles comme un jeu (`NB_ETOILES = 0`). Progression publiée en attributs : `<préfixe>Etoiles`, `Detail`, `Eveil`, `EveilAJouer`, `Maitre`, `CeremonieAJouer`, `Victoires`, `MeilleurTemps`, `MeilleuresVies`. |
| Statistiques | `Statistiques.FinPartie(JEU_STATS)` et XP des compagnons. Désactivé dans le Studio simulé et pour les profils de test. |
| Anti-triche | Intentions seulement. `Commande` : 15 appels par 2 s. `Entree` : 40 par s. Distance à la borne vérifiée. Jeu, difficulté, accès et borne revérifiés au lancement. Aucune solution envoyée. |

### API d'un module de jeu
```lua
local M = { ID = C.ID, CONFIG = C, SALON = C.SALON, ATTRIBUT = C.ATTRIBUT_BORNE, NB_ETOILES = #C.ETOILES }
-- Demarrer(s), Entree(s, data, ping), Maj(s, now), Resultat(s), Etoiles(res, diff)
-- optionnels : Record(r, res), ValeurClassement(res), ApresPartie(ctx), Acces(...)
-- res.termine = victoire (statistiques), res.valide, res.score, res.note
-- facultatif dans CONFIG : PROGRESSION = { condition = "victoire", recordVictoire = true } (D-58)
-- facultatif dans CONFIG : NOTES_COULEURS = true (ou table { S = style, ... }) : lettre du bilan coloree et animee (K-29, D-61)
```

### Couleurs de la lettre du bilan (K-29, D-61, 14/12/2026) ✅
- Client commun `ClientAilePrestigeJeux` : `STYLES_NOTE`, `styleDeNote`, `decorerNote`, appelés par `afficherResultats`. **Désactivé par défaut** : un jeu sans `CONFIG.NOTES_COULEURS` garde le rendu doré d'origine. Seul Azure Network l'active.
- S : dégradé or, reflet balayant (copie blanche de la lettre), pulsation, halo, étoile à huit branches, éclats ; A : saphir et reflet léger ; B argent ; C bronze ; « - » gris fixe.
- Une seule connexion `RenderStepped` par bilan ; elle se coupe dès que le cadre du bilan n'existe plus ou qu'un autre bilan l'a remplacé (menu, rejouer, quitter, fermeture).
- Passerelle de test (Studio) : `noteAnim` (animations en cours), `bilanNote` (réaffiche le dernier bilan avec une autre lettre, localement).

### Progression des difficultés (D-58, 14/12/2026) ✅
- Module partagé `ReplicatedStorage.AilePrestige.ProgressionDifficultes` (sans état), lu par le moteur et par le client commun : `Active`, `Liste`, `EstOuverte`, `Remplie`, `Suivante`, `Condition`.
- Un jeu y participe en déclarant `CONFIG.PROGRESSION`. **Seul Azure Network le fait** ; sans cette entrée, rien ne change.
- Serveur (autorité) : `commencer` refuse une difficulté fermée (`verrou_difficulte`) ; `terminer` ouvre la difficulté suivante après une victoire **validée** (jamais après un abandon) et renvoie `debloquee` ; `resume` ajoute `ouvertes = { [i] = bool }`.
- Donnée persistante : `<Jeu>.Ouvertes = { <id de difficulté> = true }` dans le profil de jeu (champ ajouté sans migration ; absent = seule la difficulté 1, plus les acquis déduits des records).
- Client : cartes assombries avec cadenas et condition, sélection protégée, cérémonie au bilan et ouverture animée au menu ; sans `ouvertes`, le menu est identique à avant.

## 3. Sauvegarde

Module `AilePrestigeJeux.DonneesAile`. Les données vont dans le champ `AilePrestige` du profil existant (V = 1, format inchangé) :

```
AilePrestige = {
  V = 1,
  Acces = { Rubis = date, Saphir = date },
  <Salon> = {
    <Jeu> = { Etoiles, Paye, Records, Parties, Tuto [, Ouvertes] },   -- Ouvertes : D-58, jeux à progression
    <Epreuve> = { Eveil, EveilVu, Maitre, CeremonieVue, Recompense, Victoires, Records },
  },
}
```

- Fonctions : `Jeu`, `Resume`, `EtoilesSalon`, `EtatSalon`, `Maitrise`, `ConditionsOk`, `AccesOk`, `AccesAcquis`, `Debloquer`, `Migrer` (point d'entrée pour une V2 des données).
- Compatibilité conservée : `SALONS`, `ORDRE_SALONS`, `JEUX_RUBIS`, `EtatRubis`, `MaitreRubis`.

## 4. Accès physiques

Scripts : `AccesAilePrestige` (serveur) et `ClientAccesAile` (client).

- **Rubis :** niveau 15 **ou** Prestige ≥ 1.
- **Saphir :** (niveau 25 **ou** Prestige ≥ 1) **et** titre Maître Rubis (ou épreuve Rubis réussie).
- L'accès est écrit **définitivement** (`AilePrestige.Acces`) et conservé après un Rebirth. Les anciens joueurs du Rubis en héritent.
- Attribut joueur `AileAcces`.
- Pour un joueur sans accès, la porte est fermée par un voile solide, et le joueur est renvoyé dans la galerie (contrôle toutes les 0,5 s).
- **Studio :** rien n'est écrit dans un vrai profil. Passerelle `ServerStorage.TestAccesAile`.
- ⚠️ **Le propriétaire du jeu a un accès de visite**, comme dans le module Zones. Il est à retirer avant publication si souhaité (voir [[Checklist avant publication]]).

## 5. Client commun

Script `ClientAilePrestigeJeux`.

- Menu, tutoriel, partie, résultats, panneaux du salon.
- Restauration à la fermeture : écran, curseur, touches, caméra.
- Les jeux au statut `actif` du registre sont chargés automatiquement.
- Types de messages traités : `prism`, `enigme`, `cc`, `manche`, `epreuve`, `tactics`, `azure`.
- Depuis le 14/12/2026 (D-58) : cadenas des difficultés fermées, refus `verrou_difficulte`, cérémonie « Nouvelle difficulté » au bilan.
- Depuis le 01/12/2026, `ouvrir(d)` ferme d'abord l'écran précédent. C'est la correction d'une fuite de mondes 3D : voir [[Bugs - Index]].

### Client d'Azure Network (étape 7 bis, D-62, 14/12/2026) ✅
`ReplicatedStorage.AilePrestige.AzureNetworkClient` (chargé par le client commun pour le type `azure`) et ses enfants `Monde`, `Flux`, `Interface` et, depuis la version 431, **`Aides`** (affichage seul, aucune règle).
- **Repère des entrées :** `InputObject.Position` et `Camera:WorldToScreenPoint` / `ScreenPointToRay` partagent le même repère (barre Roblox exclue) ; `GetMouseLocation()` et `WorldToViewportPoint` incluent la barre. Ne jamais ajouter de décalage fixe (K-30). Pour comparer un panneau (`AbsolutePosition`) à une tour, retirer `GuiService:GetGuiInset().Y` de `WorldToViewportPoint` si l'écran n'ignore pas la barre.
- **Sélection :** `Aides.NoeudSous` projette quelques disques par tour (socle à badge) et choisit la tour de devant ; repli sur la case du sol.
- **Contours :** objets `Highlight` (survol, sélection, localisation, 4 destinations) parentés au modèle du plateau, détruits avec lui.
- **Aides :** niveaux dans `AzureNetworkConfig.C.AIDES` (par difficulté, plus `REDUITES`) ; réglage du joueur `AN.reglageAides`, mémorisé pour la session seulement.
- **Nettoyage vérifié :** la vue énergie détruit son `ColorCorrectionEffect` et remet `LocalTransparencyModifier` à 0 ; les connexions passent par `self.connexions`.
- Passerelle de test Studio `ReplicatedStorage.ANTest` (seulement avec `Workspace.AzureNetworkTest`) : `projection`, `elementSous`, `survolInfo`, `badges`, `aides`, `journal`, `verifBilan`, `simulerEcran`, `chevauchements`. **Ne jamais `require` le client depuis la console** : une seconde copie remplace la passerelle.

### Tutoriel et règles d'Azure Network (étape 8, D-64, 14/12/2026) ✅
Deux enfants de plus dans `AzureNetworkClient` (version 436) : **`Tutoriel`** et **`Regles`**. Serveur, profils, moteur commun et client commun inchangés.
- **Branchement :** le client commun appelle `moteur:LancerTutoriel(e, rappel)` (bouchon remplacé). `AN:LancerTutoriel` crée `Tutoriel.new(an, e, rappel)` et remplace `an.envoyer` par `Tutoriel:Serveur` : les intentions (poser, jauge, inverser, retirer, annuler, activer) sont appliquées **côté client** avec les règles partagées (`AzureNetworkLogique`) et renvoyées par `an:SurMessage`. Aucune session serveur, donc aucune récompense possible. Le rappel unique envoie `RF "tuto"` (champ `Tuto` existant, option A).
- **Première fois :** l'événement `Remotes.Etat` « ouvrir » est écouté en lecture seule (`AN.ouverture`) ; accueil si l'ouverture date de moins de 3 s et que `tuto` est faux.
- **Jeton :** chaque passage d'étape incrémente `jeton` ; les réponses et délais anciens sont ignorés ; garde-fou de 1,5 s sur les transitions ; `Detruire` invalide tout.
- **Mise en page :** `Tu:Disposer` est appelé par `AN:disposer(force)` ; marges de caméra propres au tutoriel (carte et fiche à gauche, diagnostic à droite) et option `marges.fovMax` (plafond du champ de vision) prise en compte par `AN.CalculerCadrage`.
- **Touches absorbées (B-39) :** le client commun lie `APBloque` (`ContextActionService`, priorité 2999) sur W A S D Z Q, flèches, Espace, joystick gauche et A pendant tout l'écran de jeu. `AzureNetworkClient` rattrape ces seules touches par `UserInputService.InputBegan` quand elles arrivent « traitées » (ni saisie de texte, ni bouton d'interface sélectionné à la manette) et attend 50 ms pour ne jamais doubler une action reçue normalement.
- **Maintien du menu (B-54) :** commande existante `profil` toutes les 45 s tant que le tutoriel vit (le serveur ferme un menu sans partie après `MENU_INACTIF = 150` s).
- **Règles :** `Regles.Basculer` (touche H, boutons `regles` / `reglesFermer`) ; présentations `Regles.Intro` par mécanique, mémorisées dans `AN.introVues` pour la session.
- Passerelle `ANTest` : `tuto` (`etat`, `bouton`, `commande`, `aller`, `resoudre`), `regles`, `toucheRepli`, `gabarit` (interface réelle disposée pour une taille d'écran donnée, tests seulement).

## 6. Titres et cosmétiques exclusifs

- Titres « Maître Rubis » et « Maître Saphir » : `CasinoConfig.TITRES.gagnes`.
- Objets `aura_rubis` et `aura_saphir` dans `CasinoConfig.BOUTIQUE`, avec `Disponible = false` et `Exclusif = true`. Ils ne s'achètent pas.
- L'effet visuel `aura_saphir` est **à créer avec l'épreuve Saphir**.

## Ajouter un mini-jeu

> [!note] Azure Network (10/12/2026, étapes 4 et 5)
> `AilePrestigeJeux.AzureNetwork` est un module de jeu chargé par le moteur, avec ses enfants `Solveur`, `Generateur`, `Avaries` et `Partie`.
> - Tant que `AzureNetworkConfig.STATUT ~= "actif"`, son `ATTRIBUT` vaut `AZURE_NETWORK_EN_PREPARATION` : aucune borne n'est branchée et aucune carte n'est générée.
> - Dans Studio seulement, l'attribut `Workspace.AzureNetworkTest = true` (posé avant Play) l'active pour les tests.
> - Le moteur commun n'a pas été modifié. Le client commun ne transmet pas encore les messages `azure` (étape 7, J2-2).
>
> Voir [[Azure Network - Étapes 4 et 5 (intégration au moteur)]].

1. Créer `<Jeu>Config` et `<Jeu>Client` dans `ReplicatedStorage.AilePrestige`.
2. Créer le module de règles `ServerScriptService.AilePrestigeJeux.<Jeu>`.
3. Passer `statut = "actif"` dans `Salons.<Salon>`. Les bornes (`JeuPrevu`) se branchent seules.

## Ajouter un salon

Créer :
- `Salons.<Id>` ;
- ses configurations ;
- ses bornes ;
- le dossier `Workspace.GrandCasino.AilePrestige.Salons.<Id>`.

Le moteur ne change pas.

Voir aussi : [[Tests et passerelles Studio]] · [[Salon Rubis]] · [[Salon Saphir]] · [[Sapphire Tactics]].
