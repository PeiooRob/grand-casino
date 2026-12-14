---
type: feuille-de-route
statut: en-cours
maj: 2026-12-14
source: messages du propriétaire du 14/12/2026 (D-54, D-55, D-56) ; travaux de Claude Code dans Studio et dans le dépôt
tags: [grand-casino, feuille-de-route, azure-network, zone/salon-saphir, interface]
---

# Azure Network — Étape 7 (interface et commandes)

✅ Plan et modification J2-2 validés le 14/12/2026 ([[Décisions validées]], D-55). Maquettes validées et 7c-7d autorisées (D-56). Étapes **7a, 7b, 7c et 7d faites** (version 415) ; **arrêt pour validation** avant le tutoriel de l'étape 8.

## 1. Découpage validé

| Sous-étape | Contenu | État |
|---|---|---|
| 7a | Modification J2-2 du client commun, socle du client Azure (cycle de vie, caméra, sélection, commandes) | ✅ faite |
| 7b | Maquettes HTML de l'interface, sur la vraie capture de la table 404 | ✅ faite, validée (D-56) |
| 7c | Interface réelle dans Studio, prédiction client et correction en cas de refus, transition d'entrée, diagnostic | ✅ faite (version 415), **à valider** |
| 7d | Animations et effets (énergie, phares, réussite, surcharge, transitions Hyper), tests complets | ✅ faite (version 415), **à valider** |

## 2. Étape 7a : ce qui a été modifié

**Client commun `StarterPlayerScripts.ClientAilePrestigeJeux`**
- Archive : `ServerStorage.AncienneVersionScripts.ClientAilePrestigeJeux_AvantEtape7` (désactivée, FNV `f584e949`).
- Retouche A : `azure` ajouté à la condition qui masque le HUD pendant une partie (comme `tactics`).
- Retouche B : exception de **test** pour charger un jeu non actif. Elle vaut seulement si `j.id == "AzureNetwork"`, `RunService:IsStudio()` et `workspace:GetAttribute("AzureNetworkTest") == true`. En production ou sans l'attribut, rien ne change, et aucun autre jeu n'est concerné.
- Nouvelle version : 950 lignes, 52 499 octets, FNV `17cd178f`.

**Module `ReplicatedStorage.AilePrestige.AzureNetworkClient` (init)**
- Archive : `AncienneVersionScripts.AzureNetworkClient_AvantEtape7` (FNV `0f9746a3`).
- Contenu :
  - cycle de vie sur le modèle de Sapphire Tactics : HUD et autres interfaces masqués, flou de profondeur coupé, caméra scriptée, tout est restauré à la fermeture, avec des filets de sécurité ;
  - envoi d'**intentions** au serveur (le serveur reste seul juge) ;
  - sélection par pointage (plan du plateau, sans lancer de rayon) ;
  - zoom limité (0,72), recentrage, désélection ;
  - caméra `CalculerCadrage` : plus petit champ de vision (50 à 64°) qui fait tenir toute la grille et ses pastilles entre 11 % et 87 % de la hauteur de l'écran, caméra gardée sous le plafond de l'Observatoire ;
  - commandes (Input Action System, contexte `AzureNetworkCommandes`) : clavier, manette, tactile, molette et pincement ;
  - passerelle de test `ReplicatedStorage.ANTest` (Studio seulement).
- Version actuelle : 531 lignes, 23 137 octets, FNV `5b8e56b5` (identique dans Studio et dans `Scripts/`).

## 3. Étape 7a : tests

✅ **Testé en Play dans Studio**, avec un profil isolé et l'économie simulée (« registre ») :
- ouverture de la borne, partie normale 5×5 puis Hyper 7×7 ;
- pose par sélection, jauge, refus `fixe` sur une inversion interdite, annulation, retrait, refus `lien_inconnu` ;
- pointage, zoom, curseur et recentrage ;
- fermeture : caméra, champ de vision, HUD et personnage restaurés, contexte d'entrées détruit, aucun reste ; 3 ouvertures successives ; réapparition du personnage en pleine partie ;
- non-régression : Ruby Pulse, Ruby Prism, Crimson Code, Sapphire Tactics et l'Épreuve du Rubis ouverts, lancés et fermés sans défaut. La cinématique d'éveil du Rubis s'est déclenchée à cause des 15 étoiles du profil de test, pas à cause de J2-2 ;
- données : 0 écriture réelle simulée ; photo du vrai profil restaurée, 0 différence.

✅ **Vérifié par calcul** (formats 1920×1080, 844×390, 1024×768 et 1215×764) : grille et pastilles entre 13 et 85 % de la hauteur ; champ de vision de 57 à 58° ; caméra sous le plafond.

⚠️ **Non testé :**
- le nouveau cadrage en Play après sa réinstallation (seulement calculé, plus la capture de fond des maquettes) ;
- les commandes au vrai clavier, à la manette et sur téléphone : seuls des appels directs ont été faits ;
- la prédiction client et sa correction en cas de refus, prévues en 7c ;
- la transition d'entrée, prévue en 7c.

## 4. Étape 7b : maquettes HTML

Dossier `Assets/UI/Azure Network/maquettes/` :
- `index.html` : sommaire ;
- `build.py` : source unique (les pages .html sont générées) ;
- `rendus/` : images de contrôle produites par Chrome sans fenêtre.

Fond : `fond_table_v404.jpg`, vraie capture prise avec la caméra de jeu de 7a. Elle est ajustée à la hauteur pour garder les marges réelles de la caméra ; ses bords latéraux sont complétés par la même capture floutée.

| Page | Écran |
|---|---|
| 1 | PC, partie normale (Expert) |
| 2 | PC, Hyper (phase 2/3, temps faible, prochaine avarie) |
| 3 | Téléphone paysage (844 × 390) |
| 4 | Sélection et conduit fantôme avec son coût |
| 5 | Erreur de connexion (faille) |
| 6 | Réussite |
| 7 | Transition de phase Hyper (avarie) |
| 8 | Diagnostic ouvert |

Pictogrammes tracés à la main dans `build.py` : aucun pack d'icônes, aucune image tierce, aucun emoji. Les données affichées sont des exemples.

## 5. À présenter avant 7c (historique : présenté, puis validé le 14/12/2026, D-56)

- Retouche du serveur, **dans le module AzureNetwork seulement**, pour que le chronomètre (Expert et Hyper) ne compte pas la transition d'entrée.
- Diagnostic sur F (Tab est réservée par Roblox) et sur une touche manette, à ajouter aux commandes.
- Bouton QUITTER : utiliser celui de l'interface Azure et masquer celui du client commun, comme `cacherQuitter` dans Sapphire Tactics. **À vérifier :** si cela demande une modification du client commun, elle sera présentée d'abord (D-55).
- E6-2 : pastilles 3D adaptées à la taille de l'écran.
- Recommencer : deux appuis en 2 s (provisoire), à confirmer.

## 6. Étapes 7c et 7d : ce qui a été fait (14/12/2026, version 415)

Archives créées avant modification (`ServerStorage.AncienneVersionScripts`, scripts seuls, attributs `ParentOrigine` et `NomOrigine`) : `AzureNetwork_AvantEtape7c`, `AzureNetworkConfig_AvantEtape7c`, `Flux_AvantEtape7c`, `AzureNetworkClient_AvantEtape7c`. Une version intermédiaire de l'Interface (créée à cette étape) est gardée sous `Interface_Etape7cIntermediaire`.

| Module | Changement | Lignes, octets, FNV |
|---|---|---|
| `AilePrestigeJeux.AzureNetwork` (serveur) | Départ officiel décidé par le serveur (transition de 2,5 s, réglage `TRANSITION_ENTREE`, désactivable à 0) ; le chrono part du départ ; intention `passer` acceptée **une seule fois**, seulement **avant** le départ, et qui ne fait qu'**avancer** le départ ; toute autre action avant le départ est refusée (code `depart`) ; reste du chrono borné à la limite | 352, 15 860, `375069ef` |
| `AzureNetworkConfig` | `C.InfoCarte` (ligne d'information du menu commun) et `C.LignesResultats` (lignes du bilan commun : matériel, réseau optimal, temps, phases, code de carte). Affichage seul : étoiles, montants, records et barème **inchangés** | 96, 5 422, `851c9f85` |
| `AzureNetworkClient.Flux` | Teinte des conduits selon l'état (azur plein, ambre partiel, brun vide, rouge boucle), conduit fantôme en tirets, éclat de victoire | 150, 7 244, `af735073` |
| `AzureNetworkClient.Interface` (**nouveau**) | Interface 2D : compteurs animés, barre ou colonnes d'actions avec touches affichées, fiche, diagnostic, messages, bannières, confirmation, transition. Mode « barres » (PC, tablette) ou « colonnes » (téléphone). Zones tactiles d'au moins 56 unités (environ 45 points). Planche d'icônes originale `rbxassetid://118715633970357` | 699, 42 098, `4e32f55b` |
| `AzureNetworkClient` (init) | Prédiction locale corrigée par le serveur ; aperçu avant pose (coût, effet) ; explication immédiate des actions impossibles ; diagnostic (F, Select) avec numéros sur le plateau ; symboles d'état (ambre manque, rouge surcharge, azur correct) ; phares qui s'ouvrent ; transition d'entrée avec Passer et « Ne plus afficher l'introduction » (session seulement) ; chronomètre (Expert : écoulé ; Hyper : restant, ambre sous 2 min, signal à 60 et 30 s) ; carte de la prochaine avarie et bannière de phase (Hyper) ; contrôle de cohérence avarie annoncée / carte ; vague lumineuse et cristaux à la victoire ; un seul QUITTER (celui du client commun est masqué) avec confirmation ; cadrage qui tient compte des panneaux, des lettres et des chiffres de coordonnées ; E6-2 (pastilles adaptées à l'écran) | 1 591, 74 321, `59a248cd` |

**Inchangés (vérifiés par empreinte) :** client commun `ClientAilePrestigeJeux` (`17cd178f`), `AzureNetworkLogique`, `Monde`, `Partie`, économie, autres jeux.

**Défaut antérieur corrigé :** le menu commun plantait à l'ouverture de la borne Azure (`ClientAilePrestigeJeux:256`, « attempt to concatenate nil »), parce que la Config n'avait ni `InfoCarte` ni les champs `bpm` et `duree`. Défaut invisible jusqu'ici, le jeu étant caché. Corrigé par `C.InfoCarte`, sans toucher au client commun.

## 7. Étapes 7c et 7d : tests

✅ **Testé en Play dans Studio**, profil isolé, économie simulée « registre », photo du vrai profil restaurée après chaque session (0 différence à chaque fois) :
- menu commun de la borne : s'ouvre ; partie lancée par le vrai chemin du client (`commencerPartie`) ;
- **Normal (5×5)** jusqu'à la victoire : sélection, aperçu, jauge (D), pose (Choisir), prédiction affichée tout de suite, puis confirmée par le serveur (0 intention en attente, 0 anomalie) ; diagnostic à l'activation d'un réseau incomplet ; vague, phares, bannière ; bilan commun (score 2 500, lignes Azure, code de carte, distinction, premier record, étoile 1 +500 crédits +200 XP) ; **1 seule** inscription au registre ;
- **Hyper (7×7), 3 phases** jusqu'à la victoire : transition, prochaine avarie, bannières de phase, conduit coupé, faille signalée, cohérence avarie/carte **vraie** aux phases 2 et 3, chronomètre figé à la victoire (10:24, temps du bilan 01:36) ; 5 étoiles inscrites **une fois chacune** au registre, montants inchangés ;
- **Expert** : chronomètre « temps écoulé » ; abandon par QUITTER puis confirmation : aucune étoile, aucun record, bilan « Partie abandonnée » ;
- **Avancé (6×6)** : ouverture et cadrage ;
- refus du serveur, chacun avec son explication : `existe`, `fixe`, `jauge`, `passer_refuse` ; refus locaux : éléments non alignés, sélection d'un phare (fiche) ;
- **passer** : accepté une fois avant le départ (départ avancé de 2,4 s, `t0` = départ) ; deux autres essais refusés, départ et `t0` **inchangés** ; « passer » envoyé après le départ : refusé, rien ne change ; action envoyée avant le départ : bloquée par le client ;
- « Ne plus afficher l'introduction » : la partie suivante démarre sans transition (passer envoyé tout seul) ;
- QUITTER : celui du client commun est masqué ; confirmation ouverte au bouton, fermée par Retour, rouverte par Q, confirmée par Entrée ;
- parcours **tactile** par appuis à l'écran : générateur, premier appui sur la cible (aperçu), second appui (pose), appui sur le conduit (fiche du conduit) ; les touches clavier ne s'affichent plus au toucher ;
- fermeture : caméra (Custom, FOV 70), HUD, personnage restaurés ; monde 3D et contexte de commandes supprimés ; ouvertures et fermetures répétées (plus de 6 dans les sessions) ;
- **autres jeux de l'Aile** : Ruby Pulse, Crimson Code, Ruby Prism, l'Épreuve du Rubis et Sapphire Tactics ouverts, joués et fermés sans erreur.

✅ **Vérifié par calcul** (commande de test `simulerEcran` : l'interface réelle est construite pour l'écran donné dans un calque invisible, et le cadrage réel de la caméra est calculé) — cartes 6×6 et 7×7, formats 844×390, 667×375, 740×360 (téléphones, tactile), 1024×768 (tablette), 1366×768, 1920×1080 et 1280×720 : **aucun élément hors de l'écran, aucun élément ni repère sous un panneau** ; zones tactiles d'au moins 44 points (fiche, diagnostic et confirmation compris).

⚠️ **Non testé :**
- un **vrai téléphone** ou le simulateur d'appareils de Studio : le mobile n'est vérifié que par calcul ;
- un vrai clavier, une vraie souris, une vraie manette : les commandes passent par les mêmes fonctions (commandes et appuis simulés), mais aucune touche n'a été pressée physiquement ;
- les sons, à écouter ;
- le refus de quota Hyper (`quota`) : le cas essayé annulait un ajout de la même phase, ce qui est permis ; le refus lui-même n'a pas été provoqué ;
- le temps écoulé en Hyper (fin par le temps) et les signaux de 60 s et 30 s.

## 8. Performances mesurées (Play dans Studio, Hyper 7×7)

| Mesure | Valeur |
|---|---|
| Temps de rendu CPU par image | 7,4 ms en partie, contre 7,2 ms dans le casino sans le jeu (+0,2 ms) |
| Mémoire Lua | +1 Mo (857 contre 856 Mo pour toute la session Studio) |
| Monde 3D | 1 017 instances : 683 pièces, 68 billboards, 1 lumière (déjà étiquetée), 0 particule, 0 faisceau (sans conduit posé) |
| Nouvelles lumières | aucune |
| Mises à jour | chronomètre et survol à 10 Hz ; conduits redessinés seulement quand ils changent |

⚠️ Les images par seconde de Studio (15) ne mesurent rien ici : Studio bride l'affichage quand sa fenêtre n'a pas le focus (15 aussi sans le jeu). GPU non mesuré.

## 9. Problèmes restants

- ⚠️ Mobile vérifié par calcul seulement (voir section 7).
- 💡 Sur le plus petit téléphone testé (667×375), le champ de vision monte à 75° pour tout faire tenir : nœuds espacés de 31 à 36 points (zoom par pincement disponible).
- ⚠️ Menu commun : le texte de l'étoile 4 d'Azure (« Matériel minimal : exact en Expert, écart d'au plus 1 en Hyper ») déborde légèrement de son cadre. Texte de la Config, non modifié (libellés validés).
- ⚠️ Le losange de rang du bilan commun affiche « - » pour Azure (le jeu ne définit pas de rang). Comportement du bilan commun, non modifié.
- ⚠️ Le conduit fantôme d'un lien d'une seule case est en partie caché par la tour d'un générateur.
- ⚠️ Pendant les tests, la caméra est restée une fois en mode scripté après Ruby Pulse (cinématique du Sanctuaire déclenchée par le profil de test à 15 étoiles). L'outil MCP remettant lui-même le type de caméra après chaque appel, **ce n'est pas confirmé** ; rien n'a changé dans ces scripts.
- `ReplicatedStorage.ANTest` (passerelle de test, Studio seulement) existe aussi dans la place en mode édition, sans effet hors Studio. Laissé en place (rien n'est supprimé), à retirer avant publication avec les autres outils de test (K-18).

## 10. Procédure : jouer soi-même depuis le Salon Saphir (Studio)

1. Dans Studio, **mode édition**. Barre de commande :
   `workspace:SetAttribute("AzureNetworkTest", true)`
2. Lancer **Play** (F5).
3. **Recommandé, pour ne pas toucher au vrai profil :** dans la barre de commande, contexte **Serveur**, exécuter :
   `local P = game.Players:GetPlayers()[1]; local T = game.ServerStorage.TestAilePrestige; _G.Photo = T:Invoke("photo", P); T:Invoke("economieSimulee", "registre"); T:Invoke("profilTest", P, { niveau = 60, prestige = 2, acces = { Saphir = 1 } })`
4. Aller au **Salon Saphir**, Observatoire des Flux, borne **AzureNetwork_1** (ou `_2`). Ouvrir la borne, choisir la difficulté, **Jouer**.
5. Commandes :
   - souris : clic sur un générateur puis sur un élément aligné (le survol montre l'aperçu) ; clic droit ou Retour arrière : désélectionner ; molette : zoom ;
   - clavier : Entrée activer, Ctrl+Z annuler, R recommencer, D simple ou double, I inverser, Suppr retirer, C recentrer, F diagnostic, Q quitter, flèches : curseur, Espace : choisir ou passer l'introduction ;
   - manette : A choisir ou passer, B désélectionner ou quitter, X jauge, Y inverser ou recommencer, LB annuler, RB activer, Select diagnostic, L3 recentrer, R3 retirer, gâchettes zoom ;
   - téléphone : un appui pour choisir, un premier appui sur la cible pour l'aperçu et un second pour poser, pincement pour zoomer.
6. Pour essayer l'interface téléphone : Studio, onglet **Test**, **Device** (simulateur d'appareils), choisir un téléphone en paysage, puis relancer Play.
7. Fin : contexte Serveur, `local P = game.Players:GetPlayers()[1]; local T = game.ServerStorage.TestAilePrestige; T:Invoke("profilTest", P, false); T:Invoke("restaurer", P, _G.Photo)`, puis arrêter Play.
8. En mode édition, **avant toute sauvegarde** : `workspace:SetAttribute("AzureNetworkTest", nil)`.

Sans l'étape 3, une partie gagnée est traitée comme pour les autres jeux : étoiles, Crédits et records iraient sur ton profil réel (et seraient sauvegardés si l'accès aux API est activé dans Studio — non vérifié).

> [!note] La procédure de la section 10 reste valable, mais elle est remplacée, pour les tests personnels, par le **mode test Studio** de la section 12 (14/12/2026).

## 11. Passe de corrections avant l'étape 8 (14/12/2026, version 417)

Demande du propriétaire : corriger les problèmes connus, vérifier les tests manquants, simplifier ses tests personnels, sans commencer l'étape 8 ni modifier l'équilibrage ou l'économie.

### 11.1 Corrections (archives `*_AvantEtape7Correctifs`)
| Problème | Cause | Correction | Vérifié |
|---|---|---|---|
| K-21 texte de l'étoile 4 qui déborde | 62 caractères pour une ligne de 392 px | Texte raccourci, règle inchangée : « Matériel minimal en Expert (Hyper : à 1 près) » | ✅ 325 px sur 392 (étoile 5 : 386 sur 392) |
| Ligne RECORD du menu (défaut trouvé pendant la passe) | Sans `TexteRecord`, le menu commun calcule un pourcentage de précision (`K.pourcent(nil)`) dès qu'un record existe : erreur probable | `C.TexteRecord` dans `AzureNetworkConfig` : score, meilleur temps, écart ou « réseau optimal » | ✅ menu rouvert après une victoire : « 2 500 · meilleur temps 01:54 · réseau optimal » |
| K-23 aperçu d'un conduit d'une seule case caché | Brin de 2 studs entre deux socles, masqué par la tour | `Flux.Fantome` : trait lumineux au sol sur toute la longueur, et arc au-dessus des socles pour une seule case | ✅ capture 16 (le trait au sol est net ; l'arc reste discret) |
| Titre « AZURE NETWORK » sous les boutons Roblox (trouvé pendant la passe) | L'écran commun ignore la barre du haut (`IgnoreGuiInset`) | `Interface` : la colonne de gauche descend sous la barre (`GuiService.TopbarInset`) | ✅ position mesurée sous la barre |
| Libellés des compteurs coupés sur téléphone (trouvé au simulateur) | Pastilles étroites du mode colonnes | Libellés courts en mode colonnes (« phares », « matériel », « modifications », « temps restant ») | ✅ `TextFits` vrai pour tous, Galaxy A06 |

### 11.2 Vérifications
- **K-22 losange « - » :** le bilan commun affiche `res.note`, une note en lettres que les jeux du Rubis fournissent. Azure Network n'en fournit pas. **Non corrigé** : choisir une note est une décision de présentation (proposition dans le compte rendu).
- **K-24 caméra après Ruby Pulse :** **non reproduite**. Sans étoile Rubis : caméra normale pendant et après la partie. Avec les 15 étoiles du Rubis : caméra scriptée pendant environ 9 s **dès l'activation du profil**, avant même la partie (cinématique du Sanctuaire), puis retour automatique en mode normal. Les mesures ont évité l'effet de l'outil (K-15).
- **Signaux 60 s et 30 s :** déclenchés une fois chacun (compteur ajouté dans le client) ; une pulsation par seconde sous 30 s. Le son lui-même n'a pas été écouté.
- **Défaite par le temps :** bilan « Temps écoulé », 1 phase sur 3, aucune étoile, aucun record, registre vide.
- **Quota Hyper :** la 4ᵉ modification est bloquée par le client avec un message ; envoyée brute au serveur, elle est refusée (`quota`) ; coût et modifications identiques entre client et serveur (8, puis 9 après annulation ; 0 anomalie).
- **Synchronisation après refus :** aucune prédiction en attente après chaque refus ; deux intentions à moins de 0,06 s : une seule appliquée, client et serveur identiques.
- **Simulateur d'appareils (Play) :** Galaxy A06 (705×338), iPhone 17 Pro (750×381), iPad Pro 13 pouces (1375×1032), Hyper 7×7 : 0 élément hors écran, 0 sous un panneau.

## 12. Mode test Studio (nouveau, 14/12/2026)

Script `ServerScriptService.ModeTestStudio`, **désactivé par défaut**. Aucun système commun modifié (empreintes de `Profils`, `AilePrestigeJeux` et `ClientAilePrestigeJeux` inchangées).

**Utilisation :** cocher `Enabled` du script, lancer Play ; décocher pour revenir au fonctionnement normal.

**Ce qu'il fait au lancement de Play :**
1. Remplace, pour cette session seulement, le magasin des profils par un magasin en mémoire (`Profils._utiliserStore`, prévu pour les tests) : le vrai profil n'est **ni lu ni écrit**, pas même son verrou.
2. Donne un profil de test : niveau 60, prestige 2, 50 000 Crédits de test, accès au Salon Saphir ; jamais sauvegardé.
3. Active le profil de test isolé de l'Aile (`profilTest`) : étoiles, records et récompenses vont dans un profil temporaire.
4. Classements : attribut `CasinoSansSauvegarde` ; le journal d'économie et le tournoi de la semaine sont neutralisés en mémoire pour la session.
5. Charge Azure Network en mode test : le module serveur reconnaît le script actif ; l'attribut `AzureNetworkTest` n'est posé **que pendant Play** et disparaît à l'arrêt.
6. Place le joueur devant la borne `AzureNetwork_1` ; un bandeau « MODE TEST · profil isolé » s'affiche hors des jeux.

**Refus :** si le profil n'a pas été chargé depuis le magasin en mémoire, ou si le profil de test de l'Aile ne s'active pas, le joueur est renvoyé avec un message avant toute partie. Hors de Studio, le script ne fait rien.

**Vérifié en Play :** le profil est chargé seulement par le magasin en mémoire (1 appel, clé `J_<id>`, marque présente) ; profil de test de l'Aile actif ; Azure Network en service ; joueur à 3,9 studs du poste ; récompense de l'étoile 1 notée `test=true` dans le profil temporaire.

**Limites connues :** la vitrine des compagnons (`CompagnonVitrine_v1`) pourrait être écrite si un compagnon était obtenu pendant le test (non neutralisée) ; le bandeau est masqué pendant les jeux de l'Aile.
