---
type: architecture
statut: propose
maj: 2026-12-18
source: D-93, D-105, D-108, D-113, D-117, D-118 ; B0-10 § 9 ; couche d'essai « Reseau » du simulateur de B1 quater (lecture seule) ; règles du projet (CLAUDE.md § 2 et § 12 bis) ; skill roblox-architecture
tags: [grand-casino, architecture, systeme/cartes, multijoueur, restauration, statut/propose]
---

# B3-03 — Déconnexions, erreurs et restauration

Retour : [[Table de bluff - B2 et B3 (dossier commun)]] · règles : [[B2-01 Règles consolidées et cas particuliers]], § 4 et § 5.

> [!important] Statut
> - Les **règles** de déconnexion et de suspension sont ✅ validées (D-93, D-108, D-117, D-118).
> - Leur **mise en œuvre** est une 💡 proposition. Rien n'est programmé ; rien n'est modifié dans Studio.

## 1. Déconnexion d'un joueur assis

| Moment | Ce que fait le serveur |
|---|---|
| Le joueur quitte le serveur pendant une partie | Le siège passe à « réservé ». Une échéance est posée : le temps qui reste dans son budget de 30 s cumulées. Ses cartes restent dans l'état du serveur |
| Pendant la réservation | Deux connectés ou plus : la partie continue. Si c'est à l'absent d'annoncer : annonce expirée, **non comptée** comme inactivité. Si c'est à lui de décider : à la fin de son délai de décision, transmission à un autre joueur (règles 3 à 5) |
| Un seul joueur connecté | Suspension : le chronomètre de jeu est gelé ; seul le délai de suspension court (30 s par interruption, 60 s cumulées) |
| Le joueur revient à temps, sur le même serveur | On attend qu'il soit vraiment chargé (`Player.Presence`), puis il retrouve sa place : état public complet, puis **son** état privé |
| Le budget est épuisé | Siège perdu. Statut « déconnexion protégée » ou « non protégée » à la clôture |
| La partie se termine pendant la réservation | Classement des présents ; l'absent est traité comme « non récupéré », même s'il revient après |
| Salle d'attente, entraînement | Le siège est libéré tout de suite |

Précisions 💡 :

- **Reconnaître le joueur** : par son identifiant de joueur, sur le serveur d'origine. Le siège réservé n'est écrit nulle part ailleurs (D-117).
- **Retour du personnage** : à sa reconnexion, le personnage apparaît au point d'arrivée du casino, loin du salon. Proposition : le **replacer sur son siège réservé**. Ce n'est pas un guidage ni un déplacement choisi par le jeu (D-91 l'interdit pour le totem) : c'est la restauration d'une place qu'il occupait. ⚠️ À confirmer ([[B2-B3 Décisions restantes]]).
- **Les délais ne sont pas rendus** : le temps consommé reste consommé ; la prolongation utilisée n'est pas rendue (D-93).
- **Reconnexion entre serveurs** : non prévue en première version (D-93). Seuls les compteurs de protection suivront le joueur, à partir de B7.

## 2. Ce qui n'est pas une déconnexion

| Événement | Traitement |
|---|---|
| Réapparition du personnage (chute, réinitialisation) | Le joueur reste dans la partie. Le personnage est réinstallé sur son siège ; **rien n'est relancé** |
| Le joueur se lève de son siège pendant une partie | Le serveur le rassoit et l'interface ouvre la confirmation « Quitter ». Sans confirmation, il reste en jeu |
| « Quitter » confirmé | Départ volontaire : défaite immédiate (règle 9) |
| Changement d'appareil d'entrée (manette branchée) | Les invites changent (`PreferredInput`) ; la partie n'est pas touchée |
| Perte de focus, application en arrière-plan sur téléphone | Rien de particulier : si le délai passe, c'est une expiration ; si la connexion tombe, c'est une déconnexion |

## 3. Erreurs et pannes

| Situation | Réponse |
|---|---|
| Erreur dans un gestionnaire de requête | Chaque gestionnaire est protégé (`pcall`). La requête est ignorée, l'erreur est journalisée côté serveur, la partie continue |
| Erreur dans le module de règles | La partie est **annulée** : aucun résultat, aucune sanction (incident imputable au jeu, D-88). La table est nettoyée et repasse à « Libre ». Un message neutre prévient les joueurs |
| Partie bloquée | Durée maximale (12 minutes 💡) : au-delà, annulation et nettoyage |
| Table du décor non conforme au contrat | La table n'est pas activée ; un message clair apparaît dans la sortie de Studio ; les autres tables fonctionnent ([[B3-04 Contrat entre le décor et le moteur]]) |
| Arrêt du serveur (`BindToClose`) | Avant B7 : parties annulées. À partir de B7 : les résultats déjà calculés sont écrits ; les autres parties sont annulées sans sanction |
| Panne d'un stockage (B7) | Résultat laissé en attente ; série conservée sans hausse ; jamais de perte due à une panne |
| Client qui n'affiche plus rien | À sa demande (retour à la table), le serveur renvoie l'état complet |
| Objet de la table détruit ou déplacé pendant une partie | Le client attend l'objet avec un délai (`WaitForChild`) et revient à une interface sans 3D plutôt que de planter |

**Nettoyage à la fin d'une partie** : mains, références, échéances et connexions sont effacées ; les tables indexées par joueur sont vidées à son départ (`PlayerRemoving`) ; les cartes 3D locales retournent dans leur réserve.

**Journal du serveur** : par partie, la suite des actions résolues et des incidents, sous l'identifiant de partie. Il sert aux essais (comparaison avec le simulateur) et au diagnostic. Hors de Studio, il ne cite jamais une carte cachée.

## 4. Restauration : pouvoir revenir en arrière

Règle du projet : ne rien détruire, toujours prévoir un retour en arrière.

### Le code

| Mesure | Effet |
|---|---|
| Tout le nouveau code dans des dossiers neufs (`TablesCroupier`, `ClientTablesCroupier`) | Aucun script existant n'est modifié de B4 à B6 |
| Un seul script d'entrée par côté | Le désactiver retire tout le moteur |
| Interrupteur `Config.ACTIF` | Coupe le moteur sans rien retirer |
| En B7 et A1 : archivage avant toute modification d'un script existant | Copies dans `ServerStorage.AncienneVersionScripts`, suffixes `_AvantB7` et `_AvantA1`, attributs `ParentOrigine` et `NomOrigine` |

### Le décor

| Mesure | Effet |
|---|---|
| Nouveau décor dans un dossier dédié du salon | Supprimer ce dossier ne touche rien d'autre — mais on ne supprime pas : on range |
| Éléments retirés du salon (quatre tables solo, statue, tapis) rangés dans `ServerStorage.Bluff_Retires`, avec `ParentOrigine` et `NomOrigine` | Restaurables à l'identique |
| Module `ServerStorage.Bluff_Bascule` (`Activer`, `Restaurer`) | Remet le salon dans son état de la version 517 en un appel |
| Ordre des bascules | `Bluff_Bascule` s'ajoute **en tête** de la liste existante (avant `AscenseursCabines_Bascule`) : on défait le plus récent d'abord |

### Les points de retour

| Point | Rôle |
|---|---|
| Version 517 | État actuel de la place, **référence avant B4 et B5** |
| Une sauvegarde par étape (moteur sans décor, décor sans moteur, jalon 1) | Retour possible à chaque étape ; consignée dans [[Versions et sauvegardes]] |

On sauvegarde la place, on ne publie jamais.

### Les données

- De B4 à B6 : **aucune donnée de joueur n'est écrite**. Il n'y a rien à restaurer.
- Les essais utilisent des profils isolés ; `ModeTestStudio` est activé pendant l'essai seulement, puis désactivé avant la sauvegarde.
- À partir de B7 : tout nouveau champ de profil arrive par une migration qui n'efface rien ; un profil sans ces champs reste valide.

## 5. Cas limites à surveiller en B4

| Cas | Pourquoi |
|---|---|
| Deux joueurs se déconnectent à la suite (« en relais ») | Règle 7 : clôture propre si la suspension dépasse ses limites |
| Le décideur se déconnecte pendant son délai | Transmission à la fin du délai, délai entier pour le remplaçant |
| Le remplaçant se déconnecte à son tour | Autre décideur, sinon neutralisation (règle 3) |
| Déconnexion pendant la révélation finale | Le résultat est déjà figé ; rien n'est appliqué pendant la scène |
| Retour une seconde après la fin du budget | Siège perdu : le joueur arrive en spectateur, avec une explication |
| Finaliste qui se déconnecte en mort subite | Suspension jugée sur les finalistes (règle 6) |
| Tous les joueurs partent | Clôture, libération vérifiée des ressources |

Ces cas sont dans le plan de tests : [[B2-08 Différences avec le simulateur et tests ciblés]].
