---
type: idee
statut: propose
maj: 2026-12-19
source: NOTES_IdeesFutures, EconomieConfig (propositions), comptes rendus
tags: [grand-casino, idee, statut/propose]
---

# Idées — Index

Retour : [[Accueil]].

> [!caution] Statut 💡
> **Rien de ce qui figure dans ce dossier n'est validé.** Une idée ne passe dans [[Décisions validées]] qu'avec l'accord explicite du propriétaire, et elle est alors datée. Quand une idée est validée ou abandonnée, on la **barre** ici (`~~texte~~`) avec la date et un lien vers la décision. On ne la supprime pas.

## Par thème

| Note | Contenu |
|---|---|
| [[Idées - Compagnons]] | 11 idées notées le 22/11/2026 (week-end XP ×2, compagnons de Noël, modèles 3D, badges, missions, mode photo…) |
| [[Idées - Aile Prestige]] | Défis quotidiens, indices en Crédits, salons suivants, Salle du Trône, Crown Trials… |
| [[Idées - Économie et boutique]] | Boutique élargie, immobilier, Prestige V2, XP au plafond… |
| [[Idées - Technique et confort]] | Export des scripts vers GitHub, images dans Assets, confort d'interface… |

## Les idées les plus avancées (préparation déjà faite)

- **Casino principal : suites de l'essai du hall S01** (15/12/2026, ~~**non validées**~~ (a) à (d) et (f) **demandées dans D-69 et réalisées** pour le hall, version 460 ; (e) reste une idée) :
  - ~~(a) généraliser le marbre sombre atténué aux autres bandes du niveau 1, aux 8 sous-faces d'escalier, puis aux dalles des niveaux 2 à 5, avec la même variante isolée ;~~ fait (D-69) ;
  - ~~(b) balustrade fine et laiton sur les balcons des 4 niveaux (≈ 1 000 pièces ; variante 1 balustre sur 2) ;~~ fait (D-69, 665 balustres) ;
  - ~~(c) faux plafond orange du hall en crème et or ; carrés néon bleus du niveau 1 en blanc chaud ;~~ fait (D-69 : brun profond, blanc chaud et laiton) ;
  - ~~(d) garde-corps d'escaliers en laiton et verre neutre, repères au sol vers la volée suivante ;~~ garde-corps faits (D-69) ; repères au sol vers la volée suivante **non faits** (idée) ;
  - (e) ranger les 50 scripts `GeneratedLayout` dans `ServerStorage` (K-43) : **conservés** pendant la section 03 ;
  - ~~(f) variante commune « marbre sombre casino », appliquée zone par zone.~~ `CasinoMarbreSombre` créée et appliquée au hall seulement (D-69) ; autres zones : **non validé**.
- **Casino principal : pistes issues de la section 03** (15/12/2026, **non validées**) :
  - (g) cabine d'ascenseur visible à chaque étage, ou garde-corps ouvert devant les portes avec un sas (K-44) : changement structurel, à décider ; **étude des solutions A, B, C et C2 présentée le 15/12/2026** : [[Ascenseurs - Étude cabines fonctionnelles]] (non validée) ;
  - ~~(h) déplacer légèrement le palmier qui masque l'inscription « AILE PRESTIGE » depuis l'allée (K-46) ;~~ fait (D-70, section 03 bis) ;
  - (i) ~~adoucir encore les disques des lustres du rez-de-chaussée~~ (lustres remplacés, D-70) et les projecteurs de la fontaine (K-46) ;
  - (j) relier le totem « Tables ouvertes » aux vraies tables (section 13 du dossier) ;
  - (k) repères au sol vers la volée suivante à chaque étage (reste de (d)).

  Voir [[Hall - Essai visuel S01 et audit]].
- **Casino principal : propositions de la section 03 bis** (15/12/2026, **non validées**, présentées au propriétaire) :
  - (l) statues : maquettes A (le Gardien), B (le Porteur de flambeau), C (le Stratège), ou un personnage par emplacement ;
  - (m) mobilier M1 à M6 (salons rénovés, banquettes en velours, consoles, attentes de la réception et de la boutique, vases d'entrée) et réserve libre R1 ;
  - (n) balustres : option O3 (module de 10 réuni en une union et cloné) seulement si une mesure sur téléphone le justifie ;
  - (o) départs et arrivées d'escalier (pilastres d'about, jonctions avec les balcons), après contrôle visuel.

  Voir [[Hall - Section 03 bis (finitions et identité)]].

- **Casino principal : table de bluff multijoueur** (16/12/2026, D-80 : **audit en lecture seule, rien de programmé, non validé** ; D-81 : audit validé dans ses conclusions générales, option B validée en principe, **lot B0 fait** — propositions détaillées, ~~variante de règles « deux valeurs + départage »~~ (écartée, D-96, D-99 ; archivée comme comparaison historique), montants, 4 tables, ~~mode Apprentissage~~ (remplacé par l'entraînement contre Victoria, D-84), effets de victoire cosmétiques : **non validées**, voir [[Table de bluff - B0 (dossier de conception)]] et [[B0-12 Décisions à prendre]]) : moteur commun `TablesCroupier` distinct de `CartesMulti` (recommandé), emplacement au 2e étage, table sans ordinateur, paquet de 32 cartes, scores publics différés, traitement du 0–0, des ex æquo et des séries, délais et coups automatiques, panneau « Tables ouvertes », croupier animé ; choix C1 à C14 et lots B0 à B7. Voir [[Table de bluff - Audit préalable]].
  - **17/12/2026 (D-99)** : une grande partie de ces idées est **devenue décision** sur le Mac (D-82 à D-98 : moteur, salon des cartes, 32 cartes, points secrets, maîtres de jeu, déconnexions, huit valeurs libres, décideur tournant…). Elles ne sont plus des idées : voir [[Décisions validées]] et [[B1-02 Décisions C1 à C15 et statuts]].
  - **Restent des propositions non validées** (études du Mac, B1 bis) :
    - (a) mort subite d'un tour entre premiers ex æquo, avec sa mise en scène (Victoria, halo doré, mini-révélation) ;
    - (b) exclusion après 3 expirations cumulées ;
    - (c) protections économiques : récompense proportionnelle à la durée d'une partie anormalement rapide (B) et réduction contre les victoires répétées sur le même adversaire (O4r) ;
    - (d) victoires réduites comptées comme neutres ;
    - (e) joker de défi, en option, plutôt à 3 joueurs ;
    - (f) grille de Crédits 150 / 340 / 600 et 25 XP de participation ;
    - (g) identifiant de partie écrit dans le profil ;
    - (h) vente d'effets de victoire cosmétiques **hors de la table** (aucune offre en Robux à la table, D-94).

    Voir [[B1-03 Arbitrages avant B2 et défauts des simulations]] et [[B1-01 Réconciliation B0 et B1]], § 6.
  - **17/12/2026 (D-100) : propositions nées de l'étude B1 ter, non validées** (simulations seulement) :
    - (i) étendre O4r aux récompenses partagées (protection « P1 ») : c'est la correction de K-64 dans les simulations ; sa reprise dans le jeu reste à décider ;
    - (j) plafond de Crédits **propre à la table**, strict (P6 : rien au-delà de 6 500 bruts par heure) ou souple (P5 : 10 % au-delà) ; seule mesure qui tient la cible de 6 500 ;
    - (k) pistes écartées par les mesures : seuil d'O4r durci ou progressif (P2, P3), plafond de l'avance nette (P4) ;
    - (l) compteurs des protections attachés au joueur, avec la même durabilité que l'identifiant de partie ;
    - (m) seules les victoires à plein tarif font avancer la série personnelle ;
    - (n) message au joueur quand sa récompense est réduite ;
    - (o) suspendre la mort subite pendant le délai de reconnexion d'un finaliste absent ;
    - (p) mesurer l'adaptation d'un joueur attentif plutôt que remplacer H5 par H5s ;
    - (q) mélanger les sièges, ou signaler discrètement que deux joueurs sont entrés ensemble, contre l'entente à 3.

    Voir [[Table de bluff - B1 ter (vérification et corrections)]] et [[RAPPORT_B1_ter]].

  - **18/12/2026 (D-102) : propositions nées de la contre-vérification et de l'étude B1 quater, non validées** (simulations seulement) :
    - (r) **franchise** : les 3 000 premiers Crédits bruts de l'heure échappent à la réduction pour domination (O4r), qui ne porte plus que sur ce qui dépasse — proposition de ChatGPT ; mesurée : aide surtout en duel ;
    - (s) plafond de 6 500 Crédits bruts par compte sur 60 minutes glissantes, **commun à toutes les tables de bluff** et enregistré avec le joueur (précise l'idée j) ;
    - (t) piste « PT » de Claude, réglée selon la taille de la table : sous-plafond de 5 050 en duel et de 6 200 à trois joueurs ; à quatre, plafond de 6 500 seul, sans O4r ;
    - (u) prévenir le joueur avant la saturation du plafond, lui montrer le gain réel et le délai de retour — proposition de ChatGPT, à étudier dans les maquettes de B2 ;
    - (v) règles de clôture : un joueur exclu pour inactivité ne reçoit rien ; le joueur resté seul ne gagne que par forfait (deux tours complets, avance stricte, prorata) ; l'expiration d'un remplaçant lui est comptée — lectures appliquées dans la simulation, à écrire en B2 ;
    - (w) présenter six indicateurs séparés (victoires, partages, scores nuls, exclusions, forfaits, part moyenne) au lieu d'un seul.

    **18/12/2026 (D-104)** : (s) **retenue en principe** (plafond réel de 6 500 bruts, commun aux tables de bluff, montant provisoire) et (r) **retenue comme hypothèse privilégiée** : ces deux points sont désormais dans [[Décisions validées]] ; (t) sous-plafonds **non validés**, à réévaluer après les essais réels ; (u) devenue une **exigence** de D-104 (avertissement discret, rendement connu avant la partie, temps avant le retour des gains, explication sans accusation, affichage Art déco).

    **18/12/2026 (D-105)** : dans (v), « l'expiration d'un remplaçant lui est comptée » est **validée** (décision obligatoire, comptée dans son propre compteur) ; le reste de (v) reste une lecture de travail (Q-22).

    Voir [[Table de bluff - B1 quater (contre-vérification et corrections)]].

  - **Dernières décisions avant B2 et organisation de B2 à B7** (18/12/2026, proposition de Claude, ~~**non validée**~~, D-115 ; **validée le 18/12/2026 par D-116 à D-120**, avec deux écarts : un personnage distinct pour la deuxième table, et une annonce neutralisée pour la règle 3) : recommandations pour N2 (marque `libre`, avant les essais réels), N3 (Neon et Vault inchangés), N5 (une table au premier jalon, deux avant la publication), N7 (aucun effet en vente en V1), N8 (lexique de travail) ; dix règles de clôture (changement recommandé pour la n° 2) ; organisation « jouable d'abord, récompenses ensuite » avec moteur et décor en parallèle. Voir [[Table de bluff - Dernières décisions et organisation de B2 à B7 (proposition)]].

  - **Dossier B2 et B3** (19/12/2026, propositions de Claude, **non validées**) :
    - noms publics : « Sur Parole » (recommandé), « Le Grand Bluff », « Double Jeu », « Parole d'or », « Vrai ou Bluff », « Bluff Royal » ;
    - trois variantes de Victoria ; trois personnages pour la deuxième table (Gabriel, recommandé ; Hélène ; Auguste) ;
    - table ronde, octogonale ou en demi-lune ; feutre bordeaux profond, vert bouteille ou anthracite ; cartes à enseignes discrètes ou cartes « maison » ;
    - trois niveaux de travaux pour le salon des cartes ; sept états pour le totem du hall ;
    - précisions de règles R1 à R8 (départ, décompte, revanche, retour après une déconnexion, durée maximale…) ;
    - après le plafond (Q-25) : Crédits en pause, XP de victoire à demi-taux et plafonnée, le reste inchangé ;
    - architecture détaillée de `TablesCroupier`, contrat entre le décor et le moteur, interrupteur de retour en arrière.

    Voir [[B2-B3 Décisions restantes]] et [[Table de bluff - B2 et B3 (dossier commun)]].

- **Azure Network, Sapphire Control, Cœur de Saphir** : configurations prêtes, mais **ne pas commencer** sans demande (D-21). Voir [[Salon Saphir]].
- **Progression obligatoire des difficultés dans tous les jeux de l'Aile** (14/12/2026) : règle validée pour Azure Network seulement (D-58), programmée le 14/12/2026 (D-59) avec un module réutilisable (`ProgressionDifficultes` : il suffira d'ajouter `CONFIG.PROGRESSION` à un jeu) ; sa généralisation (Ruby Pulse, Ruby Prism, Crimson Code, Sapphire Tactics, puis Sapphire Control) est **à étudier**. Points ouverts : définition d'une « victoire » propre à chaque jeu, préservation des acquis par lecture des records existants, protection du Salon Rubis. Voir [[Azure Network]], section 7 bis.
- **Azure Network, étape 7 bis : ergonomie et compréhension** (proposée le 14/12/2026, ~~en attente d'accord~~ **validée le 14/12/2026 (D-62)** et réalisée, version 431 : voir [[Décisions validées]] ; reste une idée ici seulement pour l'historique) : sélection de toute la tour (rayon réel, tolérance, survol et sélection visibles) ; badges par rôle (générateur hexagone or « disponible / production », relais losange saphir avec ports, phare rond azur avec anneau « reçu / demande ») ; légende des rôles ; destinations compatibles, aperçu du conduit, coût réel simple et double, conséquences avant la pose ; état du réseau en direct et phrase cause ; assistance réduite avec la difficulté ; téléphone (carte de pose confirmée) et manette (curseur aimanté, LB / RB) ; vue énergie et bilan global. Règles, cartes, équilibrage, récompenses et progression inchangés. Maquettes : `Assets/UI/Azure Network/maquettes-7bis/`.
- **Azure Network, étape 8 : tutoriel interactif** (proposé le 14/12/2026, ~~**en attente d'accord**~~ **validé (D-64) et réalisé**, versions 436 et 437 ; reste ici pour l'historique ; demande du propriétaire : D-63) : carte d'accueil refusable à la première découverte ; six étapes sur le vrai plateau 3D (découverte, première connexion, simple ou double, relais facultatif, erreurs et matériel avec diagnostic, mise en pratique) ; carte de consigne à gauche avec barre de progression, « Recommencer l'étape », « Passer l'étape », « Quitter le tutoriel » ; main fantôme qui montre le geste puis s'efface ; bouton Indice (règle, jamais un conduit) à l'étape 6 ; animation finale réutilisant la vague de victoire ; aucune récompense. Technique : module client `AzureNetworkClient.Tutoriel` et serveur simulé côté client. Mémorisation : option A (champ `Tuto` existant) recommandée, option B (`TutoFini`) non recommandée. Pistes supplémentaires : cartes d'introduction des règles avancées (échangeur, pertes, nœud instable, avaries) à leur première rencontre ; écran « Règles » ; rejouer une seule étape. Maquettes : `Assets/UI/Azure Network/maquettes-8/`.
- **Azure Network, propositions issues de l'étape 8** (14/12/2026, ~~**non validées**, à présenter~~ (1) et (2) validées et réalisées le 15/12/2026, D-66) : (1) client commun : « Jouer directement » qui lance aussitôt une partie Normal, et bouton « RÈGLES » dans le menu de la borne ; (2) serveur : délai ou message de `MENU_INACTIF` adapté pendant un tutoriel (aujourd'hui contourné côté client, B-54) ; ~~(3) sélection plus facile des conduits d'une case (K-32)~~ faite le 15/12/2026 (B-59) ; (4) rejouer une étape précise du tutoriel (reporté, D-64).
- **Azure Network, suites de D-66** (15/12/2026 ; (f) et (g) **validées (D-67) et réalisées**, version 447 ; (e) reste une idée, prévue pour l'étape 10) : (e) K-36 : accéder aux conduits masqués **depuis la fiche d'une tour** (liste des conduits de la tour, cliquables), à étudier plus tard (demande du propriétaire, D-66) ; (f) K-37, Crimson Code : ne pas attendre `1.4 + 0.45 × nb` s avant de revenir au menu quand le tutoriel est passé ; (g) K-38, Épreuve Rubis : accepter Retour arrière (abandon) pendant les cinématiques. (f) et (g) touchent des jeux du Salon Rubis : ~~**accord nécessaire**~~ accord donné (D-67). (h) K-40 : confirmation d'abandon pour le bouton QUITTER commun (client commun), **non proposée en détail**.
- **Azure Network, finalisation de l'étape 8** (15/12/2026, ~~**présentées, non validées**~~ (a), (b) et (c) **validées (D-66) et réalisées**, version 444 ; (d) remplacée par (e) ci-dessus) : (a) client commun : options réutilisables `TUTO_JOUER_DIRECT` (la fin « Jouer directement » d'un tutoriel propre lance une vraie partie de la difficulté indiquée, contrôlée par le serveur comme toute autre) et `BOUTON_REGLES` (bouton RÈGLES et touche H au menu, si le moteur du jeu fournit `AfficherRegles`), activées dans `AzureNetworkConfig` seulement ; (b) serveur : mode « tutoriel » du menu (commande `tutoDebut`, activité réelle signalée au plus toutes les 20 s, fermeture après 5 min sans activité ou 30 min au total, distance inchangée ; jamais pendant une partie), qui remplace le maintien par `profil` (B-54) ; (c) K-35 : entrée « Toutes les règles » dans la pause du tutoriel (module `Tutoriel` seul) ; (d) K-36 : chiffre d'un conduit court toujours visible, à étudier.
- **Prestige V2, raretés, immobilier** : tables documentées dans `EconomieConfig`, non activées. Voir [[Propositions économiques non activées]].
