---
type: architecture
statut: propose
maj: 2026-12-18
source: D-86, D-88, D-89, D-93, D-96, D-97, D-113, D-117 ; B0-09 Sécurité et informations (base mise à jour) ; Transmission-C1-C15-actualise-Mac (§ 6.6, § 16.5) ; étude B1 quater ; skills roblox-networking et roblox-security-economy
tags: [grand-casino, architecture, securite, reseau, systeme/cartes, multijoueur, statut/propose]
---

# B3-02 — Confidentialité, réseau et protections

Retour : [[Table de bluff - B2 et B3 (dossier commun)]] · base : [[B0-09 Sécurité et informations]] · architecture : [[B3-01 Architecture du moteur TablesCroupier]].

> [!important] Statut
> - Les **principes** sont ✅ validés : rien ne trahit un bluff accepté (D-89), règle anti-fuite (D-96), résultat en quatre étapes (D-86), protections qui suivent le joueur (D-113, D-117).
> - Le **détail technique** est une 💡 proposition. Rien n'est programmé.
> - L'étude des stockages (§ 6) est faite **sur papier**, comme le demande D-113. **Aucun profil, aucun stockage n'est modifié ni créé** ; chacun demandera une autorisation séparée 🔒.

## 1. Qui voit quoi

| Information | Son propriétaire | Autres joueurs de la table | Spectateurs | Reste du serveur | Serveur |
|---|---|---|---|---|---|
| Main | Oui | Nombre de cartes seulement | Nombre seulement | Non | Toutes |
| Carte posée | Oui | Après un défi seulement | Après un défi seulement | Non | Oui |
| Annonce, décision | Oui | Oui | Oui | Non | Oui |
| Point d'un défi | Oui | Oui | Oui | Non | Oui |
| **Point d'un bluff accepté** | **Lui seul** | Non | Non | Non | Oui |
| Total secret | Le sien | « ? » | « ? » | Non | Oui |
| Cartes révélées (aide-mémoire) | Oui | Oui | Oui | Non | Oui |
| Indicateurs d'inactivité | Les siens | Non | Non | Non | Oui |
| Rendement, plafond | Le sien | Non | Non | Non | Oui |
| État de la table (places, phase, tour) | Oui | Oui | Oui | Oui (lutrin, totem) | Oui |
| Paquet, ordre de distribution | Non | Non | Non | Non | Seul |
| Résultat final | Classement et **sa** récompense | Classement | Classement sans les récompenses | Non | Oui |

Les déductions qu'un joueur fait lui-même après la partie sont acceptées (D-89).

## 2. Les règles de confidentialité

Les six règles de B0-09, confirmées, et quatre règles ajoutées en B3.

| N° | Règle |
|---|---|
| 1 | Les mains ne sont **jamais** placées dans un objet répliqué (`Workspace`, attribut, `ReplicatedStorage`). Elles partent par `FireClient`, vers leur seul propriétaire |
| 2 | Les cartes des autres joueurs sont des **dos**. Aucune face n'existe sur un client avant un défi |
| 3 | « Je te crois » produit **le même message, au même moment, avec la même durée** pour tous. Le point privé part dans un message séparé |
| 4 | Le journal public ne contient jamais « bluff réussi » |
| 5 | Les délais du serveur ne dépendent jamais de la vérité d'une annonce |
| 6 | Les messages ont **la même forme** pour une vérité et pour un bluff : mêmes champs, même taille |
| 7 💡 | **Le message privé part toujours.** Après chaque annonce crue, l'auteur reçoit son total secret, qu'il ait changé ou non. Le serveur fait donc exactement la même chose dans les deux cas |
| 8 💡 | **Les cartes 3D sont créées par chaque client**, à partir de l'état public. Le serveur n'en crée aucune : il n'y a rien à cacher dans le monde |
| 9 💡 | **La caméra ne montre aucune face.** Les mains des autres sont dessinées en éventails de dos, sur la table. Ma main se lit dans l'interface, pas dans la 3D |
| 10 💡 | **Les messages de diagnostic du serveur** (`print`, journaux d'essai) ne citent jamais une carte cachée hors de Studio |

La règle 9 vient d'un constat fait en dessinant les maquettes : avec une caméra placée derrière les joueurs proches, des cartes tenues en main avec une vraie face seraient visibles à l'écran des voisins. La solution est de n'avoir **aucune** face de carte dans la 3D, sauf la carte retournée par un défi.

La neutralisation d'une annonce (règle 3 de clôture) suit la règle 6 : même message pour une vérité et pour un bluff.

## 3. Le protocole

Trois objets, créés par le serveur dans `ReplicatedStorage.TablesCroupier.Remotes`.

| Objet | Sens | Contenu | Destinataires |
|---|---|---|---|
| `Action` (RemoteEvent) | Client → serveur | Une intention | — |
| `Etat` (RemoteEvent) | Serveur → clients | Événements publics, échéances | Joueurs de la table et spectateurs inscrits, **pas tout le serveur** |
| `Prive` (RemoteEvent) | Serveur → un client | Main, total secret, indicateurs personnels | Le seul joueur concerné |

- L'état pour le lutrin et le totem passe par des **attributs publics** sur le modèle de table (places, état, tour) : ils se répliquent seuls et ne contiennent rien de privé.
- **Jamais d'appel du serveur vers le client qui attend une réponse** (`InvokeClient`) : un client qui ne répond pas bloquerait le serveur.
- Aucune table mixte (liste et dictionnaire mélangés), aucune référence à un objet que le client ne verrait pas.

### Intentions acceptées

| Intention | Champs | Vérifications du serveur |
|---|---|---|
| `asseoir`, `lever` | table, siège | Place libre, attribuée sans attente ; un seul siège par joueur |
| `pret`, `revanche` | partie | Joueur assis ; phase d'attente |
| `annoncer` | partie, phase, index de carte, valeur | C'est son tour ; carte présente dans **sa** main ; valeur parmi les huit ; une seule fois |
| `croire`, `defier` | partie, phase | Il est le décideur désigné ; dans le délai ; une seule fois |
| `prolonger` | partie, phase | C'est à lui d'agir ; prolongation non utilisée |
| `quitter` | partie | Confirmation déjà faite côté client ; effet immédiat |
| `observer`, `guider`, `prevenir` | table | Limites de fréquence |

Ordre de traitement de chaque requête : **limite de débit → type et taille de chaque champ → partie et phase → règles**. Toute requête qui échoue est ignorée sans réponse détaillée.

### Événements envoyés

- Chaque événement porte l'identifiant de partie et un numéro d'ordre. Le client ignore un événement en retard.
- Une échéance est envoyée **une fois**, sous forme d'heure du serveur. Le client dessine le chronomètre seul : aucun message par seconde.
- Taille visée : moins de 200 octets par événement ; au plus deux événements par seconde et par table, aux moments les plus denses.

## 4. Protections contre les abus

| Menace | Parade |
|---|---|
| Lecture du trafic par un client modifié | Règles 1 à 10 : rien de secret n'arrive chez lui |
| Action hors de son tour, hors phase, sur une ancienne partie | Identifiant de partie et numéro de phase vérifiés à chaque requête |
| Carte absente, valeur inventée | Index vérifié dans la main ; valeur dans la liste |
| Requêtes répétées | Limite de débit ; une seule action acceptée par phase |
| Deux joueurs sur la dernière place | Attribution en une seule opération, sans attente entre la vérification et l'attribution |
| Ancien chronomètre | Chaque délai vérifie la partie et la phase avant d'agir |
| Inactivité volontaire | Une décision silencieuse vaut « Je te crois » : se taire ne rapporte rien ; exclusion à la troisième expiration (D-105) |
| Déconnexion tactique | Un absent au résultat ne gagne jamais ; un meneur déconnecté ne reçoit pas la victoire ; budget de 30 s non renouvelé (D-93) |
| Annoncer devant des absents | Annonce neutralisée, sans point (D-118) |
| Ralentir la partie | Délais du serveur ; une seule prolongation par partie |
| Entente entre amis | Une seule récompense par partie ; à partir de B7 : protection contre les parties rapides, O4r, franchise, plafond (D-104, D-110) |
| Entente à trois contre un inconnu | **Risque connu**, à vérifier en conditions réelles (D-119). Aucune parade technique simple |
| Plusieurs comptes d'une même personne | Les mêmes parades limitent le bénéfice. On ne cherche pas à relier des comptes |
| Changer de serveur pour remettre les compteurs à zéro | Les compteurs suivent le joueur (D-113, D-117) 🔒 § 6 |
| Texte libre | Il n'y en a pas : tout est choisi dans des listes |
| Spectateur complice | Le spectateur ne reçoit que l'information publique |
| Notifications envahissantes | Limites de D-84 : une toutes les 5 min par joueur, une toutes les 2 min par table |

## 5. Protection contre les doubles versements

**De B4 à B6, il n'y a aucun versement** : l'adaptateur `Recompenses` écrit seulement dans un journal d'essai. Ce qui suit décrit B7, pour que l'architecture soit prête.

### Le résultat en quatre étapes ✅ (D-86)

| Étape | Ce qui se passe | Garantie |
|---|---|---|
| 1. Calcul | À la dernière action résolue, `Resultats` fige un résultat par joueur, sous l'identifiant de partie | Immuable ; un seul statut par joueur et par partie |
| 2. Mise en attente | Le résultat est rangé en attente, avec une heure « pas avant » (la fin de la révélation) | Rien n'est visible avant la révélation |
| 3. Application | Quand Victoria nomme le vainqueur, le résultat est appliqué au profil | Une fois, et une seule |
| 4. Affichage | L'écran de résultat suit la révélation | Aucune fuite par le solde |

### Les règles d'idempotence 💡

1. **Référence unique** `bluff:<identifiant de partie>:<identifiant du joueur>`.
2. **La référence est écrite dans le profil, dans la même écriture que les Crédits** (invariant 8 de B1 bis). Sinon, d'après l'étude du Mac, 6 séquences de panne sur 14 donnent un double versement.
3. Avant d'appliquer, on vérifie que la référence n'est pas déjà dans la liste des parties appliquées.
4. Un drapeau « partie finie » empêche un second calcul ; une animation interrompue ne relance rien.
5. Chaque appel aux systèmes existants est entouré d'un `pcall` ; une erreur laisse le résultat en attente au lieu de le perdre ou de le doubler.
6. **Départ pendant la révélation** : rien n'est appliqué au partant pendant la scène ; son résultat attend dans la file ; Victoria nomme le vainqueur même absent.
7. La file d'un joueur est vidée avant qu'il ne s'assoie à une table.
8. Le total versé à une table ne dépasse jamais le palier de départ ; il n'y a jamais deux vainqueurs (contrôles repris du simulateur).

Limite connue : si le serveur s'arrête entre le calcul et l'écriture, le résultat est perdu, sans gain ni sanction. Écrire dès le calcul supprime ce cas, au prix de deux écritures par joueur : **à trancher en B7**.

## 6. Étude des stockages (D-113) — sur papier 🔒

Ce qui doit suivre le joueur d'un serveur à l'autre, et où cela pourrait être rangé. **Recommandation, pas décision.**

| Donnée | Durée de vie | Proposition 💡 | Pourquoi |
|---|---|---|---|
| Parties déjà appliquées (références) | Quelques jours | Dans le **profil** | Même écriture que les Crédits (règle 2) |
| Compteur du plafond (heure, montant brut) | 60 minutes | Dans le profil, en liste d'horodatages | Le profil est rechargé à chaque changement de serveur : le compteur suit |
| Compteurs O4r (victoires par adversaire dans l'heure) | 60 minutes | Dans le profil | Idem |
| Barème d'XP de participation, XP après plafond | 60 minutes | Dans le profil | Idem |
| Protection de déconnexion (une par 24 h) | 24 heures | Dans le profil | Idem |
| Registre des adversaires (série globale, T6) | 24 heures | `MemoryStore`, avec expiration | Commun à `TablesCroupier` (D-88) ; s'efface seul |
| File de résultats en attente | Jusqu'à application | Stockage durable, clé fondée sur l'identifiant du joueur | Le joueur peut avoir quitté le serveur |
| Siège de reconnexion | 30 secondes | **Mémoire du serveur seulement** | Le siège reste lié au serveur d'origine (D-117) |
| Réglages (conseils, mouvements réduits), tutoriel vu | Permanent | Futur système de réglages | En attendant : mémoire de session (D-95) |

- Ordre de grandeur : une heure de jeu représente au plus une trentaine de parties, soit moins d'un kilo-octet de compteurs.
- Si une vérification est indisponible (panne d'un stockage) : la série est conservée sans hausse, la récompense reste en attente. **Jamais de perte due à une panne** (D-88).
- Les écritures sur deux clés ne sont pas atomiques : c'est pourquoi tout repose sur l'idempotence, pas sur l'ordre.
- `MessagingService` peut accélérer, il ne garantit rien : aucune règle n'en dépend.
- Les clés suivent l'identifiant du joueur, pour respecter les demandes d'effacement.

Chaque ligne de ce tableau demande une autorisation séparée ([[B3-06 Autorisations nécessaires]]). Le module `Profils` du projet est conservé (verrou de session, migrations) : aucune bibliothèque de sauvegarde externe.

## 7. Essais de sécurité

Prévus en B4, puis refaits en B7 pour les versements : voir [[B2-08 Différences avec le simulateur et tests ciblés]], tests T-C et T-S.
