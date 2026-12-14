---
type: bug
statut: verifie
maj: 2026-12-14
source: DOC V2 sections E et F, NOTES_IdeesFutures (audit Rubis), référence de test du 01/12/2026, note de reprise Sapphire Tactics
tags: [grand-casino, bug, systeme/tests]
---

# Registre des tests

Retour : [[Bugs - Index]] · Outils : [[Tests et passerelles Studio]].

> [!important] Règle 🔒
> Seuls les tests **réellement exécutés** figurent comme « réalisés ». Ils ont tous été faits dans **Roblox Studio (Play)**, avec des **profils de test isolés**, sauf mention contraire.

## Économie V2 (01/12/2026)

### Réalisés ✅
- Profil neuf à 1 000 (DataStore simulé en mémoire) ; rechargement sans second versement de départ ; profil existant non modifié.
- Verrou de session : chargement et écriture refusés depuis un autre serveur.
- 6 exemples de tranches : 3 000 → 3 000, 6 000 → 6 000, 8 000 → 7 000, 10 000 → 8 000, 12 000 → 8 500, 14 000 → 9 000.
- Franchissement des seuils 100/50 et 50/25 dans un même versement.
- Plafond de 9 000 : gain et XP à 0.
- Récupération progressive avec l'horloge décalée, à la seconde annoncée. Fenêtre vidée après 62 min.
- Reconnexion et autre serveur : fenêtre conservée. Reprise de l'ancien plafond V1.
- Missions et coffres versés au plafond (sources distinctes).
- Coffres :
  - coffre déjà ouvert refusé ;
  - coffre non marqué ouvert si le versement est impossible, puis versé ;
  - 5 ouvertures simultanées = 1 versement.
- 30 gains simultanés ≤ 9 000. Maximum de catégorie respecté.
- Valeurs NaN, négatives et infinies refusées. 10 000 maximum par opération.
- Achats : double achat, 4 achats simultanés = 1, solde insuffisant, objet indisponible.
- Fortune inchangée pour les types test, remboursement, restauration et admin.
- **Huit américain réel** : victoire 500 via le rendement, défaite 0.
- Interface : pastille, détail, ligne néon.
- Performances : environ 0,05 ms par gain, 0,01 ms par état.
- **Vrai profil identique après les tests.**

### À faire ⏳
- [ ] Abandon d'un jeu d'arcade en vraie partie (la passerelle `TestArcade` ne trouve plus de borne).
- [ ] Défis du Neon District en vraie partie ; heure néon réelle.
- [ ] Cartes à plusieurs avec plusieurs vrais joueurs (règle des 3 coups).
- [ ] Jardin, Vault et Lounge par les vraies invites de proximité.
- [ ] Changement de serveur réel (jeu publié).
- [ ] Écriture du classement « Fortune cumulée » (désactivée en Studio pour les profils de test).
- [ ] Pastille de rendement sur mobile.

## Salon Rubis

### Référence avant l'architecture commune (01/12/2026) ✅
| Test | Résultat |
|---|---|
| Ruby Pulse Normal (bot, entrées réelles) | 2 étoiles : 400 + 800 Cr, 150 + 250 XP ; record 75 320 ; tutoriel marqué ; vitesse de marche restaurée |
| Ruby Prism Normal (1 énigme) | 1 étoile, 400 Cr / 150 XP, record 1 000 ; la partie se termine seule |
| Crimson Code Normal (bot) | 1 étoile, 400 / 150, record 7 782 |
| Accès | 14 étoiles : épreuve refusée ; niveau 10 : refusé ; niveau 1 + Prestige 1 : accepté |
| 15 étoiles | Éveil activé, puis animation cliente jouée une fois |
| Épreuve complète (bot, 186 s) | Victoire avec 3 vies en 149,4 s ; titre Maître Rubis et `aura_rubis` ; 10 000 Cr / 3 000 XP en **une seule** ligne ; cérémonie ; record |
| Profil réel | Crédits 8 691, niveau 16, historique 92, titres inchangés, inventaire vide (seulement +15 XP de temps de jeu passif) |

### Audit du Salon Rubis (01/12/2026) ✅
- 6 bornes : ouverture, partie, libération.
- 15 étoiles obtenues en jouant (bots de test).
- Éveil, épreuve gagnée, cérémonie, récompenses uniques, **rejeu sans doublon**.
- Relecture du DataStore (magasin de test).
- Entrées réseau invalides : aucune erreur serveur.
- Mémoire stable sur 13 parties.
- Déplacements à pied.

### Non testable dans Studio
- Vraie manette, vrai écran tactile.
- Deux joueurs simultanés.
- Vrai Rebirth (effets simulés sur une copie).
- Écriture du classement mondial réel.

## Azure Network, étape 6 : table holographique (13/12/2026)

Tests faits dans **Roblox Studio en mode édition** (aucun joueur, aucun profil, aucune donnée concernés). Détail : [[Azure Network - Étape 6 (table holographique)]].

### Réalisés ✅
- **Construction** de la maquette sans erreur ; les **9 conduits** de démonstration sont acceptés par `AzureNetworkLogique.Poser`.
- **Comptage** : 533 pièces, 24 faisceaux, 1 lumière (étiquetée `LumiereCasino`), 0 particule, 56 billboards.
- **Captures** en mode édition : vue du joueur, vue générale, gros plans des 6 éléments, pied de la table.
- **Sens des chevrons** : pointe vers la destination (vérifié sur captures) ; défilement vers la destination estimé par deux captures à 2,5 s d'écart (⚠️ mesure approximative).
- **Non-régression** : 126 scripts existants identiques (empreinte FNV-1a), `STATUT = "a_programmer"`, attribut `AzureNetworkTest` absent avant la sauvegarde.
- **Export** des 5 nouveaux modules : taille, lignes et FNV-1a identiques à Studio.

### Non testés ⚠️
- Le monde en **mode Play** (pas encore branché : étape 7).
- **Vrai téléphone** et images par seconde : seule une simulation calculée a été faite.
- Validation visuelle du propriétaire (jalon 2). → ✅ Direction artistique et structure validées le 14/12/2026 (D-53), finition demandée.

### Étape 7a (14/12/2026, D-55)
**Réalisés ✅** (Play dans Studio, profil isolé, économie simulée « registre »)
- Partie normale 5×5 et Hyper 7×7 ouvertes par la borne. Pose, jauge, annulation et retrait acceptés. Refus attendus `fixe` et `lien_inconnu` reçus.
- Pointage, zoom plafonné, curseur, recentrage.
- Fermeture : caméra, champ de vision 70, HUD, personnage restaurés ; aucun reste ; 3 ouvertures successives ; réapparition en pleine partie.
- Non-régression du client commun : Ruby Pulse, Ruby Prism, Crimson Code, Sapphire Tactics, Épreuve du Rubis.
- Données : 0 écriture réelle ; photo du vrai profil restaurée, 0 différence.
- Cadrage `CalculerCadrage` **calculé** pour 4 formats d'écran (grille entre 13 et 85 % de la hauteur).

**Non testés ⚠️**
- Le nouveau cadrage en Play après réinstallation.
- Vrai clavier, manette et téléphone : seuls des appels directs ont été faits.
- Prédiction client corrigée en cas de refus, et transition d'entrée (prévues en 7c).

### Finition visuelle (14/12/2026, D-53)
**Réalisés ✅**
- **Reconstruction** de la maquette sans erreur ; les 9 conduits sont acceptés.
- **Comptage :** 651 pièces, 24 faisceaux, 1 lumière, 0 particule, 56 billboards, 18 textures.
- **Captures** AN-E6F-1 à 7 : joueur, vue générale, mur, voûte, générateur, relais, faille.
  - Première série : la vue générale était placée hors des murs, et la texture du mur n'était pas encore chargée.
  - Les deux ont été refaites.
- **Vérifié :** `STATUT = "a_programmer"`, attribut `AzureNetworkTest` absent avant la sauvegarde. Export de `Monde.luau` identique à Studio (FNV `5b9f9c4f`, 26 839 octets, 535 lignes).

**Non testés ⚠️**
- Le **contrôle complet des 126 empreintes n'a pas été refait**. Seul `Monde` a été modifié ; `Flux` et `MaquetteAzureNetwork` ont été vérifiés inchangés.
- Le mode Play, un vrai téléphone, les images par seconde, la simulation mobile (reportée à l'étape 7, E6-2).
- La validation des nouvelles captures par le propriétaire.

## Azure Network, étapes 4 et 5 : intégration au moteur (10/12/2026)

Tests faits dans **Roblox Studio**, en mode édition puis en mode Play. Conditions :
- **profil de test isolé** ;
- économie simulée en **registre** : aucun Credit réel versé ;
- intentions envoyées par le vrai `RemoteEvent` du client.

Le détail est dans [[Azure Network - Étapes 4 et 5 (intégration au moteur)]].

### Réalisés ✅
- **Mode édition :**
  - 76 tests sur 76 pour les règles ;
  - 65 tests sur 65 pour `TestsHyper`, dont 11 tests de la **vérification de secours** (JH-3) : secours par le plan, secours élargi, `non_confirme` sans pénalité, chrono rendu, actions bloquées pendant la vérification.
- **Jeu invisible**, vérifié en Play avant et après les tests : 9 bornes, Azure non branché, aucune génération, console propre.
- **Avec le drapeau de test :**
  - 11 bornes ; réserve de 3 cartes par difficulté en environ 14 s ;
  - partie tirée de la réserve par le vrai `RemoteFunction` ; anti-répétition vérifié.
- **Parties :**
  - Normal réussie, puis **seconde** Normal réussie : aucune double récompense ;
  - Expert réussie : étoiles 2 à 4 ;
  - Hyper en 3 phases : seule l'étoile 5 est nouvelle ;
  - bilan : **5 versements pour 5 étoiles**.
- **Hyper :**
  - piège refusé `non_viable`, avec la phase annoncée ;
  - 4e modification refusée `quota` ;
  - chrono dépassé : aucune étoile.
- **Triche :**
  - 16 envois piégés et une rafale de 150 envois : champs étrangers ignorés, 93 anomalies comptées ;
  - réussite d'un robot en 0,79 s : **non validée** (aucune étoile, aucun versement, aucun record, aucune solution).
- **Fins de partie :** abandon (bouton), mort du personnage et déconnexion : aucun versement, aucune solution, session supprimée.
- **Solution :** jamais dans l'état public ; envoyée seulement après la clôture.
- **Autres jeux de l'Aile :**
  - Ruby Pulse, Ruby Prism, Crimson Code, Sapphire Tactics : démarrage et abandon sans versement ;
  - Épreuve du Cœur de Rubis : refusée sans étoiles ; démarrage avec un profil de test à 15 étoiles.

### Non testés ⏳
- **Écriture du classement mondial :** interdite dans Studio et pour les profils de test, afin de protéger les vraies données.
- **Plusieurs joueurs simultanés :** un seul joueur est possible dans Studio.
- **Interface du joueur** (étape 7) et **parties humaines** (étape 10).
- **Vrai serveur Roblox.**

## Azure Network, étape 3 : mode Hyper (10/12/2026)

Ces tests ont été exécutés dans **Roblox Studio en mode édition** (aucun joueur ni profil concerné), sauf le dernier, fait en mode Play. Le détail est dans [[Azure Network - Jalon 1 bis (étape 3)]].

### Réalisés ✅
- **54 tests** de `TestsHyper`, tous réussis : avaries, transposition, faisabilité, transitions, quota (4e modification refusée), annuler et recommencer, chrono de 720 s, 11 intentions invalides, étoiles et score, solution seulement après la clôture, état public sans fuite.
- **Campagne Hyper (300 graines, 250 cartes) :**
  - plan valide, optimal et dans le quota pour 250 cartes sur 250 ;
  - plan **rejoué par intentions** : 250 victoires, avec les 5 étoiles ;
  - 400 réseaux condamnés sur 400 refusés à l'activation ;
  - viabilité : 0 écart sur 1 833 comparaisons avec un contrôle indépendant, 0 résultat incertain ;
  - déterminisme vérifié ;
  - viabilité en 2,7 ms au pire, génération en 472 ms au pire.
- **J1-1 :** Expert 25,2 % et Hyper 27,2 % de cartes à pertes. Aucune solution optimale sans perte sur ces cartes (contrôle indépendant en Expert).
- **Non-régression :**
  - 76 tests des règles, force brute et symétries (0 écart) ;
  - Normal et Avancé identiques à l'étape 2 ;
  - Expert : 0 anomalie.
- **Mode Play :** aucune erreur, bornes `a_programmer`.

### Non testés ⏳
- Un vrai serveur Roblox.
- Le moteur commun : versement unique des étoiles, records, classement (étape 4).
- Toute partie humaine : il n'y a encore ni client ni interface.

## Azure Network, étapes 1 et 2 (09/12/2026)

Ces tests ont été exécutés dans **Roblox Studio en mode édition** (modules appelés directement, aucun joueur ni profil concerné), sauf le dernier, fait en mode Play. Le détail est dans [[Azure Network - Jalon 1 (étapes 0 à 2)]].

### Réalisés ✅
- **76 tests unitaires** de `AzureNetworkLogique`, tous réussis :
  - liens possibles, pose, ports, budget, sens ;
  - circulation et priorité N-E-S-O ;
  - bifurcations, jonctions, fuites, déficits, pertes, boucles, surchauffe ;
  - définition des modifications Hyper ;
  - transport réseau ;
  - 400 réseaux aléatoires (conservation, équivalence entre validité et contraintes locales) ;
  - performance : 0,018 ms par évaluation 7×7.
- **Solveur comparé à l'énumération complète** sur 254 petites cartes : 0 écart (minimum, nombre de solutions optimales, nombre de réseaux valides).
- **Solveur et symétries** (miroir, transposition) sur des cartes générées : 0 écart sur 1 180 comparaisons.
- **Campagne de 500 graines par difficulté** : 1 970 cartes.
  - 0 solution invalide ; 0 fuite dans la carte publique ; codes de carte justes.
  - Déterminisme : 393 cartes regénérées à l'identique.
  - Bande de complexité respectée.
  - Au plus 75,5 ms par carte (Expert).
- **Recréation d'une carte par son code** (`AN1-E-00000001`) : identique.
- **Mode Play** : démarrage sans erreur, bornes Azure Network toujours `a_programmer`, nombre de bornes actives de l'Aile inchangé (9).

### Non testés ⏳
- Génération sur un vrai serveur Roblox.
- Mode Hyper complet (étape 3).
- Toute partie jouée : le module serveur, le client et l'interface n'existent pas encore.

## Sapphire Tactics (01/12/2026)

### Réalisés ✅
- 25 tests de règles.
- Tutoriel complet (8 étapes).
- Parties complètes en Normal, Avancé, Expert et Hyper.
- 5 étoiles = 11 100 Crédits, une seule fois.
- Égalité à la limite, défaite, abandon (arrêt de l'IA), 3 temps dépassés = défaite, durée maximale = égalité, blocage = égalité.
- Triche refusée et comptée en anomalies.
- Caméra restaurée après les résultats.

### Réalisés le 09/12/2026 ✅
Tests en Play, profil de test isolé (niveau 25, Maître Rubis), vitesse de l'IA ×0,15 :
- **Ouvertures répétées** (B-01) : 3 ouvertures de la borne `SapphireTactics_1` → 1 seul monde 3D.
- **Fermeture en cours de partie :**
  - 0 monde, caméra `Custom`, HUD rétabli, personnage libre, souris rendue ;
  - côté serveur : session close, borne libérée, partie notée abandon, aucune récompense.
- **HUD** (B-11) : invisible sur 15 échantillons pendant le tutoriel et 25 pendant la partie (avant correctif : `01010000`, clignotement), rétabli après fermeture.
- **Tutoriel → menu** : monde détruit, caméra `Custom`.
- **Simulation d'équilibre**, 96 parties IA contre IA, en mémoire :
  - le « joueur » est joué par l'IA de niveau 2 ou 3 ;
  - 4 parties par configuration ;
  - budget de réflexion de 0,35 s (plus faible que les 2,5 s du jeu réel : HYPER y est sous-estimé).
  - Voir [[Sapphire Tactics]].
- Console : aucune erreur du jeu.

### À faire ⏳
- [ ] Contrôle visuel de l'éblouissement en vue de dessus (B-05), par le propriétaire.
- [ ] Deux joueurs réels sur les 2 bornes ; mobile et manette physiques ; classement mondial.

## Systèmes antérieurs (avant le 22/11/2026)

⚠️ Les tests des étapes 1 à 10 de l'économie d'origine et des phases des compagnons ne sont **pas documentés** dans les sources disponibles.

À faire avant l'ouverture : test à deux joueurs (compagnons, aura, célébrations) et test sur téléphone.

## Cartes à plusieurs (23/11/2026)

- ✅ Captures de parties de test : salle d'attente, huit américain à 10, rami, belote, salon privé, gains (simulations et bots).
- ⏳ **Test réel à 2 joueurs jamais fait** : invitation, refus d'un non-ami, gains réels.
