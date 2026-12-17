---
type: game-design
statut: propose
maj: 2026-12-17
source: dossier § 04, 05, 08, 13 ; CartesMulti, Recompenses, Statistiques (copie Scripts/, index du 16/12/2026) ; skills roblox-security-economy et roblox-social-systems (consignes compatibles)
tags: [grand-casino, game-design, securite, multijoueur, statut/propose]
---

# B0-09 — Sécurité et confidentialité des informations

Retour : [[Table de bluff - B0 (dossier de conception)]].

> [!warning] Mise à jour du 17/12/2026 — quatre éléments dépassés
> Le tableau « qui voit quoi » et la liste des menaces **restent valables**. Quatre éléments sont dépassés :
> - la ligne « valeurs proposées » : les huit valeurs sont libres (D-96) ;
> - les délais de 20 s et 15 s : non tranchés (question R3) ;
> - le siège libéré tout de suite : il est réservé 30 s (D-93) ;
> - le coup automatique : aucun ordinateur ne joue pour un absent (D-90, D-93).
>
> Détail : [[B1-01 Réconciliation B0 et B1]], § 3.

> [!important] Principe
> **Le serveur décide de tout.** Le client n'envoie que des intentions : s'asseoir, prêt, annoncer (index de carte + valeur choisie dans une liste), croire, défier, réagir, quitter. **Un bluff accepté doit rester secret** : rien de ce qu'envoie le serveur aux autres ne doit permettre de le deviner.

## 1. Qui peut accéder à quoi

| Information | Auteur de l'annonce | Joueur qui décide | Autres joueurs de la table | Croupier (personnage) | Spectateurs | Autres joueurs du serveur | Serveur |
|---|---|---|---|---|---|---|---|
| Sa propre main | ✅ | ✅ (la sienne) | ✅ (la sienne) | — | ❌ | ❌ | ✅ toutes |
| Mains des autres | ❌ | ❌ | ❌ | ❌ (il ne fait que des gestes) | ❌ | ❌ | ✅ |
| Nombre de cartes de chacun | ✅ | ✅ | ✅ | ✅ | ✅ | ❌ | ✅ |
| Valeur réelle de la carte posée | ✅ | ❌ sauf défi | ❌ sauf défi | ❌ | ❌ sauf défi | ❌ | ✅ |
| Valeurs proposées (variante V2b) | ✅ | ✅ | ✅ | ✅ (il les annonce) | ✅ | ❌ | ✅ |
| Annonce | ✅ | ✅ | ✅ | ✅ | ✅ | ❌ | ✅ |
| Décision croire / défier | ✅ | ✅ | ✅ | ✅ | ✅ | ❌ | ✅ |
| Point d'un bluff accepté | ✅ **seul** | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ |
| Point d'un défi | ✅ | ✅ | ✅ | ✅ | ✅ | ❌ | ✅ |
| Scores publics | Fin du tour de table (ou de partie, C8) | Idem | Idem | — | Idem | ❌ | ✅ en continu |
| Son propre total | ✅ toujours | ✅ toujours | ✅ toujours | — | — | ❌ | ✅ |
| Paquet et ordre de distribution | ❌ | ❌ | ❌ | ❌ | ❌ | ❌ | ✅ seul |
| Cartes révélées (défis) | ✅ | ✅ | ✅ | ✅ | ✅ | ❌ | ✅ |
| État de la table (places, phase) | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ (panneau) | ✅ |
| Résultat final et gains | Les siens | Les siens | Les siens | — | Classement public sans les gains | ❌ | ✅ |

Règles techniques qui en découlent :

1. Les mains ne sont **jamais** répliquées dans des objets du monde (`Workspace`, attributs, `ReplicatedStorage`) : seulement envoyées par `FireClient` à leur propriétaire.
2. Les cartes 3D des autres joueurs sont des **dos** sans valeur (aucune texture de face chargée avant la révélation).
3. « Croire » produit **le même message, au même moment, avec la même durée** pour tous. Le point privé part dans un message séparé, vers l'auteur seul, après le message commun.
4. Le journal public ne contient jamais « bluff réussi ».
5. Les durées d'attente du serveur ne dépendent jamais de la vérité de l'annonce.
6. Les messages réseau ont **la même forme** pour une vérité et pour un bluff (pas de champ présent dans un cas et absent dans l'autre).

## 2. Menaces et parades

| Menace | Parade proposée |
|---|---|
| Lecture des données réseau par un client modifié | Règles 1 à 6 ci-dessus : aucune donnée secrète n'arrive chez lui |
| Action envoyée hors de son tour ou hors phase | Vérification de la phase, du joueur actif et de l'identifiant de partie à chaque requête |
| Valeur inventée, carte absente | Index de carte vérifié dans la main ; valeur dans la liste autorisée (et parmi les deux proposées en V2b) |
| Requêtes répétées (clics multiples) | Limite de débit (12 / s, comme `CartesMulti`) ; une seule action par phase acceptée, les suivantes ignorées |
| Double récompense | Référence unique `bluff:<partie>:<UserId>` ; liste des versements faits ; garde `finie` ; une animation interrompue ne relance rien |
| Ancien chronomètre qui relance une partie | Tout délai vérifie l'identifiant de partie et la phase (procédé de `CartesMulti`, ligne 417) |
| Deux joueurs sur la dernière place | Attribution atomique (vérification et attribution sans pause, procédé `asseoir`) |
| Abandon | Le croupier joue à sa place (annonce vraie d'une carte, décision « croire ») ; la partie continue à 2 joueurs ou plus |
| Joueur inactif | 20 s pour annoncer, 15 s pour décider (C9) ; coup automatique ; retiré après 2 absences consécutives |
| Déconnexion ou réapparition | Siège libéré ; aucune reprise de la main ; la réapparition (`CharacterAdded`) ne relance rien |
| Entente entre amis (gains) | Une seule récompense par partie ; durée minimale payante ; rendement V2 ([[B0-06 Économie de la table]], § 4) |
| Entente contre un inconnu | Pas de parade technique simple ; à signaler, à observer en essais ; option : statistiques « vous avez souvent joué avec X » (non recommandé) |
| Gonflement de série ou de classement | Série et classement comptés seulement si un adversaire diffère des 3 dernières parties ; plafond quotidien de parties comptées contre le même adversaire (C7) |
| Plusieurs comptes d'une même personne | Les mêmes parades limitent le gain ; Roblox ne permet pas de relier des comptes, on n'essaie pas |
| Partie bloquée ou serveur en erreur | Chaque partie a une durée maximale (≈ 8 min) ; au-delà, elle est annulée sans récompense et la table est nettoyée ; un `pcall` entoure chaque versement ; journal d'erreurs côté serveur |
| Fin de serveur | `BindToClose` : les parties en cours sont annulées sans récompense |
| Nettoyage | À la fin : mains, références et connexions effacées ; table remise à « Libre » |
| Texte libre | Aucun : annonces et réactions choisies dans des listes, rien à filtrer |
| Aile Prestige | Aucune interaction : la table n'appelle aucun de ses modules |

## 3. Essais de sécurité prévus (lots B2, B3, B7)

- Deux clients : vérifier qu'aucun message reçu par le décideur ne diffère entre une vérité crue et un bluff cru (contenu, taille, moment).
- Clics répétés, départs simultanés, dernier siège disputé, ancien décompte, déconnexion pendant une révélation, réapparition, partie au-delà de la durée maximale.
- Versement unique vérifié dans le journal des gains simulés.
