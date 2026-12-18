---
type: game-design
statut: propose
maj: 2026-12-18
source: Décisions validées D-82 à D-120 ; Transmission-C1-C15-actualise-Mac (§ 1, 2, 5 et 6) ; module cloture.py et bluff.py de B1 quater (lecture seule) ; message du propriétaire du 18/12/2026
tags: [grand-casino, game-design, systeme/cartes, multijoueur, regles, statut/propose]
---

# B2-01 — Règles consolidées et cas particuliers

Retour : [[Table de bluff - B2 et B3 (dossier commun)]] · [[Décisions validées]] (D-82 à D-120).

> [!important] Comment lire cette note
> - Elle **rassemble** en un seul endroit les règles décidées de D-82 à D-120. Elle ne décide rien.
> - ✅ validé par le propriétaire · ⏳ provisoire (base de travail) · 💡 rédaction ou proposition de Claude, **non validée** · 🔒 autorisation séparée.
> - Si cette note s'écarte de [[Décisions validées]], ce sont les décisions qui comptent. Toute contradiction est signalée avant d'être interprétée (D-112).
> - Rien n'est programmé. Les montants (Crédits, XP, délais) sont provisoires jusqu'à B7 et aux essais réels.

## 1. La règle pour le joueur (une page) ✅

Les cinq phrases (D-97), reprises telles quelles dans les maquettes :

1. Posez une carte face cachée et annoncez une valeur, vraie ou fausse.
2. Le joueur désigné par Victoria vous croit ou vous défie.
3. Un bluff cru vous rapporte un point secret.
4. Un défi révèle la carte : celui qui avait raison marque un point.
5. Après trois tours, le meilleur total gagne.

| Votre annonce | On vous croit | On vous défie |
|---|---|---|
| Vraie | Personne ne marque. La carte reste cachée | La carte est révélée. **Vous** marquez 1 point public |
| Fausse (bluff) | **Vous** marquez 1 point **secret**. La carte reste cachée | La carte est révélée. **Celui qui vous défie** marque 1 point public |

- Vos points secrets ne sont connus que de vous. Les autres voient « ? » jusqu'à la révélation finale.
- Rien à miser, rien à perdre : on ne joue pas de Crédits (D-94).
- Une partie dure environ 2 à 3 minutes et demie (durées d'un modèle : 110 s en duel, 157 s à trois, 201 s à quatre ; **pas une mesure**).

## 2. Règle de référence

### 2.1 Matériel et mise en place ✅

| Élément | Règle | Réf. |
|---|---|---|
| Joueurs | 2 à 4 humains, chacun pour soi. Aucun ordinateur dans une vraie partie | D-84, D-99 |
| Paquet | 32 cartes : 7, 8, 9, 10, Valet, Dame, Roi, As, quatre exemplaires de chaque, à toutes les tailles de table | D-85 |
| Mélange | Par le serveur seul, indépendant à chaque partie, sans aucune influence du niveau, des achats ou du profil | D-94 |
| Distribution | 5 cartes privées par joueur. Le reste du paquet n'est jamais révélé | D-97 |
| Durée | 3 tours. Chaque joueur pose une carte par tour, donc 3 cartes sur 5 | D-97 |
| Maîtresse de jeu | Victoria distribue, désigne le décideur, retourne les cartes défiées et annonce le résultat. Elle ne joue pas | D-92 |

### 2.2 Un coup ✅

1. Le joueur dont c'est le tour **choisit une carte** de sa main et **une valeur** parmi les huit. Aucune valeur n'est préremplie (D-97).
2. Il confirme. La carte est posée face cachée ; Victoria répète l'annonce.
3. Victoria désigne **un seul** décideur. Il répond « Je te crois » ou « Tu bluffes ! ».
4. Le serveur résout le coup (tableau du § 1). En cas de défi, la carte est retournée devant tous.

Une annonce validée à la main est acquise à son auteur, quelle que soit la suite (T3, D-90).

### 2.3 Qui annonce, qui décide ✅ (D-97)

- **Premier annonceur** : il tourne **entre les tours** ; le **siège de départ change entre les parties** ; l'ordre visuel des joueurs reste fixe.
- **Décideur tournant** :

| Joueurs | Tour 1 | Tour 2 | Tour 3 |
|---|---|---|---|
| 4 | Le suivant | Celui d'en face | Le précédent |
| 3, parties impaires de la table | Le suivant | Le précédent | Le suivant |
| 3, parties paires et revanches | Le précédent | Le suivant | Le précédent |
| 2 | L'adversaire | L'adversaire | L'adversaire |

Le joueur n'a aucune rotation à apprendre : Victoria désigne le décideur, et son siège s'éclaire discrètement.

Écarts connus et acceptés pour le prototype (D-111) : entre experts identiques, un léger avantage de siège à trois et quatre joueurs sur une partie isolée. À vérifier avec de vrais joueurs.

### 2.4 Fin de partie et départage ✅ (D-87, D-108)

Après le troisième tour, la révélation finale additionne points publics et points secrets. On départage dans cet ordre :

1. **le total** ;
2. **les bluffs correctement démasqués** (points gagnés en défiant un bluff) ;
3. **la mort subite** (§ 2.5), si au moins deux joueurs restent premiers ex æquo ;
4. **le partage d'une seule récompense**, arrondie à l'entier inférieur, en dernier recours.

Jamais de tirage au sort (D-94).

**Score nul** (tous les présents à 0) : aucun Crédit, XP de participation selon le barème, aucune victoire, séries conservées, message encourageant. Pas de mort subite sur un score nul (T2).

### 2.5 Mort subite A ✅ (D-108)

- **Un seul tour supplémentaire**, entre les seuls finalistes, avec leurs cartes restantes.
- Les compteurs de la mort subite partent de zéro ; les décideurs sont choisis parmi les finalistes.
- Il faut une **avance stricte** pour gagner. Sinon, les finalistes encore à égalité partagent (chacun reçoit sa seule part).
- Les scores sont gelés à la dernière annonce entièrement résolue.
- Le compteur d'inactivité de la partie continue (D-105).
- Si un seul finaliste reste connecté : suspension, dans le budget de D-93 (règle 6 du § 5).
- Une victoire en mort subite est une vraie victoire.
- Mise en scène 💡 : Victoria dit « Mort subite : chacun joue une dernière carte. » ; halo doré sur les finalistes ; mini-révélation d'environ 3 s.

### 2.6 Révélation finale ✅ (D-89)

- 5 à 7 secondes : nombre de bluffs réussis de chacun, addition, classement, départage, vainqueur, récompenses.
- Les cartes jamais défiées **restent cachées**.
- Un seul effet de victoire, sobre et identique pour tous. Aucun effet payant en V1 (D-116) ; l'emplacement est prévu pour en ajouter plus tard.

## 3. Chronomètre et inactivité

| Élément | Règle | État |
|---|---|---|
| Délais | 15 s pour annoncer, 10 s pour décider | ⏳ D-105 |
| Prolongation | 10 s, une fois par joueur et par partie | ⏳ D-105 |
| Rappels | Visuel à 5 s ; sonore discret à 3 s, pour le seul joueur concerné | ⏳ |
| Horloge | Celle du serveur. Le délai part quand le joueur a l'information nécessaire | ✅ D-90 |
| Tutoriel, entraînement | Aucun chronomètre | ✅ D-95 |
| Annonce expirée | Tour passé : ni carte, ni point, rien de privé révélé | ⏳ |
| Décision expirée, joueur présent | Vaut « Je te crois » | ⏳ |
| Décision d'un joueur déconnecté | Transmise à un autre humain (§ 5, règles 3 à 5) | ⏳, D-118 |
| Compteur | Commun aux annonces et aux décisions ; remis à zéro à chaque partie | ✅ D-105 |
| Exclusion | À la **troisième** expiration cumulée de la partie | ✅ D-105 |
| Remplaçant | Une décision transmise qu'il laisse expirer compte dans **son** compteur, une seule fois | ✅ D-105 |
| Ce qui ne compte pas | Une expiration due à une déconnexion reconnue ; un incident technique du jeu ; un joueur qui n'a pas réellement pu agir | ✅ D-93, D-105 |

**Conséquences de l'exclusion** ✅ : défaite ; aucun Crédit ni XP ; aucune progression de mission ; séries en cours remises à zéro ; records conservés. Le siège est libéré.

**Affichage** ✅ (D-105) : trois petits indicateurs Art déco près du chronomètre, visibles du seul joueur concerné ; premier avertissement discret ; deuxième avertissement explicite (« le prochain temps écoulé vous retire de la partie ») ; jamais par la seule couleur. Maquettes : écrans « Premier temps écoulé », « Deuxième temps écoulé », « Retrait pour inactivité ».

## 4. Déconnexions, suspensions, départs ✅ (D-93, D-117)

| Situation | Règle |
|---|---|
| Un joueur perd la connexion | Son siège est réservé **30 s au plus**, avec un budget de **30 s cumulées** par joueur et par partie. Ses cartes restent sur le serveur. Personne ne joue à sa place |
| Deux connectés ou plus | La partie continue |
| Un seul connecté | Suspension de **30 s au plus par interruption**, **60 s cumulées** par partie, avec message et temps restant. « Terminer maintenant » n'existe pas tant qu'un délai de reconnexion adverse court |
| Tous partis | Clôture propre, ressources libérées |
| Retour | Sur le **même serveur** en première version. Le siège reste lié au serveur d'origine ; les **compteurs de protection** (plafond, O4r, registre de 24 h, déconnexions, identifiant de partie) suivent le joueur entre les serveurs 🔒 |
| « Quitter » | Défaite immédiate, après confirmation |
| Déconnexion non récupérée | La première par 24 h glissantes est **neutre** : aucun Crédit, XP partielle. Les suivantes : défaite et séries à zéro. Une reconnexion réussie et un incident du jeu ne consomment rien |
| Partie finie pendant la réservation d'un absent | Classement des présents ; l'absent reçoit le traitement « non récupérée », même s'il revient après la fin |
| Salle d'attente, entraînement | Le siège est libéré tout de suite |

Les délais consommés ne sont pas remis à zéro, et la prolongation utilisée n'est pas rendue.

## 5. Les dix règles de clôture ✅ (D-118)

| N° | Règle écrite | État |
|---|---|---|
| 1 | **Seuils d'admissibilité.** Admissibilité économique (« joueur engagé ») : au moins une action faite à la main. Admissibilité compétitive : au moins 50 % d'actions manuelles sur les occasions **réellement offertes** (T4). Forfait et XP partielle : à partir de deux tours complets | ✅ retenus, valeurs ⏳ |
| 2 | **Joueur honnête resté seul avant deux tours complets.** Il reçoit l'XP de participation **au prorata des tours joués**, sans Crédits ni victoire ; résultat neutre pour les séries | ✅ **changée** par rapport au simulateur |
| 3 | **Remplaçant lui-même déconnecté.** On cherche un autre décideur humain admissible. S'il n'y en a aucun : **aucune décision automatique**. L'annonce est **neutralisée** : sans point, sans révélation, sans pénaliser l'auteur dans ses critères de participation | ✅ **changée** (exception du propriétaire) |
| 4 | **En duel**, quand l'adversaire est absent : la **suspension** (D-93) passe d'abord ; on ne « croit » pas à sa place | ✅ |
| 5 | **Moment de la transmission.** La décision passe au remplaçant à la fin du délai de décision de l'absent (10 s ⏳). Le remplaçant dispose ensuite d'un délai entier ; le retard de l'absent ne lui est jamais imputé | ✅, à revoir aux essais si l'attente paraît longue |
| 6 | **Suspension en mort subite** : jugée sur les finalistes, pas sur la table | ✅ D-108 |
| 7 | **Coupures en relais.** Si les coupures s'enchaînent au point de dépasser la limite de 30 s par interruption ou les 60 s cumulées, la partie est **close proprement** (classement des présents, § 6) | ✅, cas rare à observer |
| 8 | **Seul présent mené par un absent** : pas de victoire sans avance stricte | ✅ D-108 |
| 9 | **Nature d'un départ.** « Quitter » confirmé = départ volontaire. Perte de connexion non récupérée = déconnexion. Le compteur de 24 h suit le joueur 🔒 | ✅ |
| 10 | **Palier après une exclusion.** L'exclu compte comme un départ pour les autres : le palier de la récompense suit la méthode 2a (T5) | ✅, palier ⏳ |

### Précisions d'écriture 💡 (à confirmer, voir [[B2-B3 Décisions restantes]])

- **Règle 2, formule.** XP = partie entière de (XP de participation × tours entamés où le joueur a agi à la main ÷ 3). Avec 25 XP : 8 XP pour un tour, 16 XP pour deux. Zéro si la partie s'arrête avant sa première action.
- **Règle 3, ordre de recherche.** Les remplaçants sont essayés dans l'ordre des sièges après le décideur désigné, sans l'auteur ni les exclus (c'est l'ordre du simulateur). Un remplaçant déjà marqué absent est sauté tout de suite. À trois joueurs, il n'y a qu'un remplaçant possible : s'il est absent, l'annonce est neutralisée. À quatre, on essaie le dernier adversaire avant de neutraliser.
- **Règle 3, carte neutralisée.** La carte posée est ramassée face cachée et n'est pas rendue : chaque joueur garde ainsi le même nombre de cartes. L'annonce compte comme une action manuelle de son auteur (T3).
- **Règle 3, discrétion.** Le message de neutralisation est le même pour une vérité et pour un bluff.

Les écarts entre ces règles et le simulateur, et les tests à prévoir, sont dans [[B2-08 Différences avec le simulateur et tests ciblés]].

## 6. Statut final de chaque joueur

Un seul statut par joueur et par partie (D-86). Les Crédits et l'XP **ne seront branchés qu'en B7** ; de B4 à B6, la table calcule ces statuts sans rien verser.

| Statut | Quand | Crédits ⏳ | XP de participation ⏳ | Séries | Missions, bonus du jour |
|---|---|---|---|---|---|
| Victoire | Seul premier après départage ou mort subite | Palier entier | Entière, plus l'XP de victoire | Hausse (série globale : selon le registre de 24 h, T6 🔒) | Victoire comptée, si l'admissibilité compétitive est atteinte |
| Victoire réduite par O4r | Victoire au-delà de la franchise, contre un adversaire dominé à répétition | Réduits sur la fraction concernée | Entière ; l'XP de victoire suit la réduction (D-117) | **Neutre** (D-119) | **Neutre** (D-119) |
| Partage | Premiers ex æquo après la mort subite | Sa part d'une seule récompense, arrondi inférieur | Entière, plus l'XP de victoire proportionnelle | Conservées | Pas une victoire (T1) |
| Défaite | Classé derrière le ou les premiers | 0 | Entière | Remises à zéro | Partie comptée |
| Score nul | Tous les présents à 0 | 0 | Entière | Conservées | Partie comptée, pas de victoire |
| Victoire par forfait | Seul restant, **après deux tours complets**, **strictement en tête** au dernier état résolu (points secrets compris), face à un adversaire engagé, sans réservation de siège encore en cours | Plancher du palier de duel × tours ÷ 3 (100 pour 2 tours avec 150) | Au prorata des tours | Hausse | Victoire comptée |
| Resté seul, neutre | Seul restant sans remplir ces conditions | 0 | Au prorata des tours joués (règle 2) | Neutre | Ni victoire ni défaite |
| Non admissible | Présent sans aucune action manuelle | 0 | 0 | Neutre | Partie non comptée |
| Exclu pour inactivité | Troisième expiration | 0 | 0 | Remises à zéro | Aucune progression |
| Abandon | « Quitter » confirmé | 0 | 0 | Remises à zéro | Aucune progression |
| Déconnexion protégée | Première non récupérée en 24 h | 0 | Partielle, à partir de deux tours | Neutre | Aucune progression |
| Déconnexion non protégée | Les suivantes | 0 | 0 | Remises à zéro | Aucune progression |

Règles communes ✅ :
- un absent au moment du résultat ne gagne jamais ; un meneur déconnecté ne reçoit pas la victoire ;
- aucune récompense sans adversaire engagé ayant terminé deux tours ;
- le total versé à une table ne dépasse jamais le palier de départ ; il n'y a jamais deux vainqueurs ;
- un incident imputable au jeu n'entraîne aucune sanction ;
- les records ne sont jamais effacés (D-88) ;
- la série personnelle du Bluff est un simple affichage (D-109).

Montants provisoires ⏳ : Crédits de victoire 150 / 340 / 600 à 2, 3 et 4 joueurs ; XP de participation 25, avec un barème dégressif sur 60 minutes ; plafond de 6 500 Crédits bruts par heure et franchise de 3 000 (D-104, D-110). L'Économie V2 ne change pas. Ce qui se passe **après le plafond** est une proposition : [[B2-07 Après le plafond (proposition Q-25)]].

**Résultat en quatre étapes** ✅ (D-86) : calcul définitif à la dernière action résolue, avec l'identifiant de partie ; enregistrement en attente ; application quand Victoria nomme le vainqueur ; affichage synchronisé avec la révélation. Détail technique : [[B3-02 Confidentialité, réseau et protections]].

## 7. Avant et après la partie

| Moment | Règle | État |
|---|---|---|
| S'asseoir | Le joueur marche jusqu'à la table et s'assoit. Ni téléportation, ni réservation à distance | ✅ D-91 |
| Attente | Places libres visibles, invitation d'amis, règles, départ libre | ✅ D-84 |
| Départ de la partie | Dès que **tous les joueurs assis sont prêts** (2 au moins) | 💡 proposition de B2 |
| Décompte | 3 s, pendant lesquelles un joueur peut encore se retirer | 💡 proposition de B2 |
| Revanche | 12 s pour rester assis ou libérer sa place ; à trois, la rotation s'inverse | 💡 délai proposé ; rotation ✅ D-97 |
| Rendement | Le joueur connaît son rendement **avant** la partie ; l'indication ne change jamais pendant une partie | ✅ D-104, D-89 (à partir de B7) |
| Placement | Les tables déjà occupées sont favorisées, sans rien imposer | ✅ D-116 |

## 8. États d'une table

```text
Libre → Attente (1 joueur ou plus) → Départ imminent (tous prêts, décompte)
     → Distribution
     → [ Annonce → Décision → (Révélation de la carte) ] × joueurs × 3 tours
     → (Mort subite : un tour entre finalistes)
     → Révélation finale → Résultat → Revanche → Attente ou Libre

À tout moment de la partie :
  déconnexion d'un joueur  → siège réservé (30 s) ; la partie continue à 2 connectés ou plus
  un seul connecté         → Suspension (30 s par interruption, 60 s cumulées)
  troisième expiration     → joueur exclu ; la partie continue s'il reste 2 joueurs
  moins de 2 joueurs       → clôture (§ 6)
  durée maximale dépassée  → annulation sans récompense, table nettoyée
```

Pour le totem et le lutrin, ces états se résument en sept affichages (D-91) : libre, recherche, dernière place, départ imminent, en cours, résultats et revanche, verrouillé. Voir [[B2-04 Signalétique et guidage]].

## 9. Ce que chacun voit ✅ (D-89, D-96)

| Information | Son propriétaire | Autres joueurs | Spectateurs |
|---|---|---|---|
| Main | Oui | Dos seulement | Dos seulement |
| Carte posée | Oui | Seulement après un défi | Seulement après un défi |
| Points publics | Oui | Oui | Oui |
| Points secrets | Oui | « ? » jusqu'à la révélation finale | « ? » |
| Aide-mémoire | Cartes révélées par un défi, remises à zéro à chaque donne | Idem | Idem |

- **Rien ne trahit un bluff accepté** : animations, sons, Victoria, lumières, statistiques, journaux, attributs répliqués, récompenses, missions, solde.
- Règle anti-fuite (D-96) : rien de ce que produit le système ne dépend d'une main privée.
- L'aide-mémoire ne donne ni probabilité, ni conseil (D-85).

Détail technique : [[B3-02 Confidentialité, réseau et protections]].

## 10. Apprendre et s'entraîner ✅ (D-84, D-95) — après le deuxième jalon

Ces trois éléments sont **prévus après le jalon 2** (D-120) ; ils ne sont pas oubliés.

- **Vignettes « Comment jouer ? »** : 3 à 5 vignettes, lisibles en 15 à 30 s. (Les vignettes simples font partie de B6.)
- **Tutoriel 3D avec Victoria** : lancé depuis le totem, hors siège, 1 à 2 minutes, huit situations dont « 8 annoncé Roi », aucune récompense, aucun chronomètre.
- **Entraînement facultatif contre Victoria** : sur un vrai siège, sans aucune récompense, aucune statistique, aucune série. Il ne bloque jamais un vrai joueur : une courte transition le termine quand un deuxième humain arrive. Victoria n'y reçoit que la vue d'un joueur.
- **Conseils** pendant les trois premières vraies parties : désactivables, jamais personnalisés, sans analyse de main.

## 11. Joker de défi — maquette seulement ✅ (D-114, D-119)

« Un défi hors tour par joueur et par partie, en option » : à trois joueurs seulement, hors mort subite, **désactivé par défaut**. Il n'est pas programmé dans la première table. Le détail de sa résolution (qui marque, que devient la décision du décideur désigné) reste à écrire avant tout essai.

## 12. Ce qui reste provisoire ou à confirmer

| Sujet | État |
|---|---|
| Délais 15 s, 10 s, prolongation de 10 s | ⏳ jusqu'aux essais réels (D-105) |
| Seuils d'admissibilité (1 action, 50 %, 2 tours) | ⏳ (D-118, règle 1) |
| Palier 2a, forfait avec prorata | ⏳ (T5, D-112) |
| Grille 150 / 340 / 600, XP 25, plafond 6 500, franchise 3 000 | ⏳ jusqu'à B7 (D-110, D-112) |
| Départ « tous prêts », décompte de 3 s, revanche de 12 s | 💡 propositions de B2 |
| Formule de la règle 2 ; ordre et carte de la règle 3 | 💡 précisions d'écriture |
| Après le plafond : XP, missions, compagnons, séries | 💡 [[B2-07 Après le plafond (proposition Q-25)]] |
| Entente à trois joueurs ; critère de 1,25 | Risque connu et indicateur de surveillance, non bloquants (D-119) |
