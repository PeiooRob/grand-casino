# GRAND CASINO — Table de bluff : document de transmission Mac → PC (actualisé après B1 et B1 bis)

> **Date :** 16/12/2026 (version initiale) ; **actualisé le 17/12/2026 après B1 (16/12) et B1 bis (16 et 17/12)**.
> **Lecture de cette version :** rien n'a été supprimé. Les statuts dépassés sont barrés (`~~…~~`) et la nouvelle valeur suit. Les résultats et décisions de B1 et B1 bis sont regroupés au **§ 16** ; les arbitrages restants avant B2 au **§ 16.12**.
> **Emplacement de cette version :** dossier indépendant du Mac `~/Projets Roblox/grand-casino-B1/` (hors dépôt), avec le rapport HTML `Rapport-B1-bis.html` et l'archive `Grand-Casino-Bluff-B1-Mac.zip`.
> **Origine :** conversation Claude Code sur le Mac (VS Code).
> **État du projet au moment de la rédaction :**
> - dépôt local du Mac au commit `7ead537` (« Hall clôturé (v517) et audit de la table de bluff »), identique à GitHub à ce moment ;
> - dernière version Studio connue : **v517**. Studio n'a pas été modifié pendant cette conception ; une seule visite en lecture seule a eu lieu.
>
> **Ce document ne figure pas dans le dépôt.** Le propriétaire a demandé de garder les décisions dans la conversation pour éviter un conflit Git entre ses deux ordinateurs.
>
> **Le dossier B0 original est resté sur le PC.** Rien de son contenu n'est reproduit ici. Les seules informations sur B0 viennent de ce que le propriétaire en a rapporté ; elles sont marquées « rapporté, non revérifié ».

---

## 0. Légende et règles de lecture

| Marque | Sens |
|---|---|
| ✅ **DÉFINITIF** | Validé explicitement par le propriétaire. Ne pas remettre en cause sans sa demande. |
| ⏳ **PROVISOIRE** | Validé comme base de travail, à confirmer ou recalibrer après B1. |
| 🧪 **VARIANTE** | À comparer en simulation. Ce n'est pas une décision. |
| 💡 **HYPOTHÈSE** | Proposition ou modèle de Claude, non validé. |
| 🔒 **AUTORISATION** | Demande une autorisation technique séparée du propriétaire avant toute réalisation. |
| ⚠️ **NON VÉRIFIÉ** | Déduit de la lecture du code ou de la documentation, jamais essayé. |

**Règles permanentes, toujours en vigueur** (voir `CLAUDE.md`) :
- aucun pari, aucune mise, aucun hasard dans les gains ;
- ne rien détruire et archiver avant toute modification ;
- ne rien publier ; aucun commit ni push par Claude ;
- profils de test isolés uniquement ;
- une idée n'est validée qu'avec l'accord explicite du propriétaire ;
- ~~**B1 n'est pas commencé**~~ **B1 et B1 bis sont faits** (simulations hors Studio, dans le dossier indépendant du Mac, sans B0) ; **B2 n'est pas commencé** ; aucune programmation de la table de bluff sans validation.

---

## 1. Les règles du jeu

### 1.1 Cœur du jeu
Source : la note du dépôt `Documentations/Game Design/Table de bluff - Audit préalable.md` § 2.1, qui transcrit le dossier du propriétaire. Ce n'est pas B0.

| Élément | Règle | Statut |
|---|---|---|
| Joueurs | 2 à 4, chacun pour soi | ✅ |
| Paquet | 32 cartes : 7, 8, 9, 10, Valet, Dame, Roi, As (4 exemplaires de chaque) | ✅ (C4) |
| Distribution | 5 cartes privées par joueur ; le reste du paquet n'est jamais révélé | ✅ |
| Durée | 3 tours ; chaque joueur pose 1 carte par tour, donc 3 sur 5 | ✅ |
| Un coup | Le joueur pose une carte face cachée et annonce une valeur parmi les 8, vraie ou fausse | ✅ (C15) |
| Décision | Un seul joueur décide : croire, ou « Tu bluffes ! » | ✅ |
| Choix du décideur | **Décideur tournant** (§ 1.2) au lieu de « seul le suivant décide » | ~~⏳ privilégié, comparé au décideur fixe en B1~~ ✅ validé (B1 bis) |
| Vérité crue | Personne ne marque ; la carte reste cachée | ✅ |
| Vérité défiée | Carte révélée ; **l'auteur** gagne 1 point public | ✅ |
| Bluff cru | **L'auteur** gagne 1 point **secret** ; la carte reste cachée | ✅ |
| Bluff démasqué | Carte révélée ; **le défieur** gagne 1 point public | ✅ |
| Fin | Après le 3e tour, le meilleur total gagne. Départage en § 2, C6 ; puis **mort subite** ⏳ (§ 16.3) | ✅ (mort subite ⏳) |

**Les cinq phrases pour le joueur** (✅ principe) :
1. Posez une carte face cachée et annoncez une valeur, vraie ou fausse.
2. Le joueur désigné par Victoria vous croit ou vous défie.
3. Un bluff cru vous rapporte un point secret.
4. Un défi révèle la carte : celui qui avait raison marque un point.
5. Après trois tours, le meilleur total gagne.

### 1.2 Décideur tournant ~~✅ principe privilégié (comparé en B1)~~ ✅ VALIDÉ (B1 bis)
- **À 4 joueurs :** au tour 1, le suivant décide ; au tour 2, le joueur d'en face ; au tour 3, le précédent. Chaque adversaire juge donc une fois les annonces de chaque joueur.
- **À 3 joueurs :**
  - parties impaires de la table : suivant, précédent, suivant ;
  - parties paires et revanches : précédent, suivant, précédent ;
  - la répartition 2/1 est ainsi compensée sur deux parties.
- **En duel :** l'adversaire décide toujours.
- **Ordre visuel des joueurs fixe** ✅. C'est Victoria qui désigne le décideur, avec un éclairage discret de son siège ✅. Le joueur n'a aucune rotation à apprendre.
- ~~**Équité à vérifier en B1 :**~~ **Vérifié en B1 :** sans absence, chaque joueur a exactement 3 annonces et 3 décisions par partie (100 % des parties). Les écarts résiduels entre experts identiques sont provisoirement acceptés (§ 16.2).

### 1.3 Premier annonceur ✅ principe
- Il est désigné équitablement, puis tourne lors des revanches (C13).
- ~~🧪 B1 compare deux rotations du premier annonceur : entre les tours, et entre les parties.~~
- ✅ **Validé (B1 bis) :** le premier annonceur tourne **entre les tours** ; le **siège de départ change entre les parties** ; l'ordre visuel reste fixe.

### 1.4 Révélation finale ✅ (C8)
- Durée de 5 à 7 s : Victoria, musique baissée, nombre de bluffs réussis de chacun, addition, classement, départage, vainqueur, récompenses.
- Les cartes non défiées restent cachées.

---

## 2. Décisions C1 à C15 actualisées

### C1 — Architecture ✅ DÉFINITIF
- Un moteur indépendant et réutilisable, **`TablesCroupier`**, distinct de `CartesMulti`. Il servira aussi au Contrat secret, au Pli d'or et à la Soirée VIP.
- Le module de règles est pur (sans Roblox) et testable seul.

### C2 — Emplacement ✅ DÉFINITIF
- **Le salon des cartes du 2e étage** (`Niveau2_Salles.SalonCartes`) devient l'espace multijoueur. Il accueillera le Bluff, le Contrat secret, des espaces spectateurs, des zones d'attente et une signalétique visible depuis les ascenseurs et les escaliers.
- Les **4 tables solo du salon** (`TableCartes_huit_americain` ×2, `TableCartes_rami` ×2) iront dans `ServerStorage`, avec restauration possible 🔒.
- Les **20 tables solo de la salle de jeux** (`Niveau2_PokerRoom`) restent en place ✅.
- Les **salons des champions** sont réservés à de futurs contenus ; rien n'est déplacé ✅.
- **Relevé du 2e étage** (Studio v517, lecture seule, 16/12/2026) :
  - salon : x −36 à 36, y 40 à 58, z 55 à 98, zone ouverte sans murs ;
  - tapis rond de 26 studs en (0, 79) ;
  - trajets mesurés (PathfindingService) jusqu'au salon : 123 studs (environ 7,7 s) depuis les ascenseurs, 25 studs depuis le haut de l'escalier nord, 197 studs depuis le haut de l'escalier sud ;
  - les escaliers vers le 3e masquent le salon depuis les ascenseurs.
- **Accès** (décision prise sur le PC, rapportée) ✅ :
  - rez-de-chaussée et étages 1 à 3 ouverts dès la première connexion ;
  - VIP et toit restreints ;
  - le Bluff n'exige plus le niveau 10.
  - ⚠️ La copie `Scripts/` exige encore les niveaux 2, 10 et 35 pour les étages 1, 2 et 3 (`CasinoConfig.ZONES`). Le passage aux nouveaux accès et le retrait des panneaux « NIVEAU 10 » et « DIAMOND CLUB · NIVEAU 35 » demandent une autorisation 🔒.

### C3 — Attente active ✅ DÉFINITIF
- **Affichage** du nombre de joueurs en attente dans le hall et au 2e étage ; invitation d'amis ; règles ; départ libre.
- **Entraînement facultatif contre Victoria, sur un vrai siège :**
  - aucun Crédit, aucune XP, aucune statistique, aucune série, aucune récompense ;
  - Victoria n'utilise que l'information d'un joueur humain, avec des comportements variables ;
  - il n'empêche jamais un vrai joueur de s'asseoir ; une courte transition le termine quand un 2e humain arrive ;
  - la table reste affichée « recherche ».
- **Aucun ordinateur ne complète ni ne remplace un participant dans une vraie partie** ✅.
- **Notification aux joueurs libres** après 30 s d'attente : au plus une toutes les 5 min par joueur et toutes les 2 min par table, désactivable.
- **Désactivation mémorisée** dans un futur système centralisé de réglages 🔒. Aucun réglage existant n'est réutilisable : `DonneesAile.Tuto` appartient à l'Aile Prestige.

### C4 — Paquet ✅ DÉFINITIF
- 32 cartes.
- **Aide-mémoire public :**
  - discret, Art déco, réductible, mis à jour automatiquement ;
  - limité aux cartes révélées par un défi, remis à zéro à chaque donne ;
  - ni probabilité, ni conseil, ni information privée.
- ~~🧪 Paquet de 24 cartes en duel : **huit valeurs en trois exemplaires** (préférence ✅ du propriétaire).~~ **Écarté (B1 bis)** : 32 cartes à toutes les tailles de table. Les mains échangées sont écartées aussi.

### C5 — Récompenses ⏳ PROVISOIRE (~~recalibrage après B1~~ grille 150/340/600 préférée, B1 bis)
Le détail est au § 6.
- **Crédits de victoire** au seul vainqueur, aucune mise. Grilles candidates : ~~200/300/400~~ (éliminée en B1), 200/400/600, 150/340/600 et ~~**120/300/600 (préférence provisoire)**~~ 120/300/600. **Préférence provisoire depuis B1 bis : 150/340/600**, comparée à 120/300/600 (§ 16.7).
- **XP de participation : 25**, pour les participants admissibles, selon un barème en quatre tranches sur 60 min glissantes (gardé pour les simulations).
- « Rien pour les perdants » vise les Crédits de victoire seulement. Les perdants admissibles gardent leur XP de participation.
- **Inchangés :** Économie V2, 1 000 Crédits de départ, règles des compagnons.

### C6 — Égalités ✅ DÉFINITIF (mort subite ⏳ ajoutée après les deux critères, B1 bis)
- **Départage limité à deux critères avant partage :**
  1. score total ;
  2. bluffs correctement démasqués ;
  3. sinon, partage d'**une seule** récompense, arrondi inférieur ; l'XP de victoire est proportionnelle aux Crédits versés ; rien en plus.
- **Score nul** (tous les présents à 0) : aucun Crédit, XP de participation selon le barème, aucune victoire, séries conservées, message encourageant.
- ~~🧪 En B1 : effet du 2e critère sur la fréquence des défis ; mort subite (2 cartes restantes) en variante.~~
- ⏳ **Mort subite privilégiée (B1 bis)** entre le 2e critère et le partage : seuls les premiers ex æquo jouent, avec leurs cartes restantes. Définition complète et variante à arbitrer : § 16.3. Le partage reste le dernier recours.

### C7 — Séries et statistiques ✅ (stockages 🔒)
- **Un résultat « neutre » ajouté à `Statistiques`** 🔒. Aujourd'hui, toute non-victoire remet la série à 0 (`Statistiques.FinPartie`).
- **Effet de chaque résultat sur les séries :**
  - victoire admissible : séries personnelle et globale en hausse ;
  - défaite : remise à 0 ;
  - 1ers ex æquo après départage : séries conservées ; les suivants ont une défaite ;
  - score nul : séries conservées ;
  - abandon volontaire : défaite ;
  - déconnexion : voir C12 ;
  - dernier joueur restant : voir § 5 (forfait) ;
  - incident imputable au jeu : aucune sanction ;
  - entraînement et tutoriel : aucun effet ;
  - les records ne sont jamais effacés.
- **Série personnelle du Bluff :** elle progresse même contre les mêmes adversaires.
- **Série globale :**
  - partie complète avec au moins 2 humains admissibles ;
  - au moins un adversaire admissible qui n'a pas contribué à sa progression dans les 24 h glissantes, comptées depuis **la dernière progression à laquelle il a contribué** (T6 ✅ principe) ;
  - une seule progression par partie ; sinon série conservée sans hausse ;
  - une vraie défaite la remet à 0.
- **Registre des adversaires** commun à `TablesCroupier`, dans un `MemoryStore` 🔒.
- **Si la vérification est indisponible :** série conservée sans hausse. Jamais de perte due à une panne.
- **Missions :**
  - les vraies victoires comptent ;
  - les missions de série n'utilisent que la série globale admissible ;
  - une première place partagée ne compte ni comme victoire de mission ni pour le bonus du jour (T1 ✅ principe).
- **Étude future :** protéger les séries de `CartesMulti`, sans le modifier pour l'instant.

### C8 — Affichage des points ✅ DÉFINITIF
- Les points publics (issus des défis) sont visibles de tous. Les points secrets ne sont connus que de leur propriétaire ; les adversaires voient « ? ».
- Les spectateurs ne voient que l'information publique. L'ordre visuel des joueurs est fixe.
- **Rien ne doit trahir un bluff accepté :** animations, sons, Victoria, lumières, statistiques, historiques, attributs répliqués, récompenses, missions, solde.
- Les déductions possibles après la partie sont acceptées.
- 🧪 L'option A (scores publics mis à jour à chaque fin de tour) sert de comparaison.

### C9 — Chronomètre et inactivité ✅ (variantes 🧪)
- **Durées :**
  - 15 s pour annoncer, 10 s pour décider ;
  - prolongation de 10 s, une fois par joueur et par partie ;
  - rappel visuel à 5 s ; rappel sonore discret à 3 s, pour le seul joueur concerné ;
  - pas de chronomètre au tutoriel ni à l'entraînement ;
  - chronomètre synchronisé par le serveur, lancé quand le joueur a l'information nécessaire.
- **Principes validés ✅ :**
  - une annonce faite à la main compte pour son auteur, quelle que soit la réponse (T3) ;
  - un joueur ne perd jamais son admissibilité à cause de l'inactivité d'un autre ;
  - le seuil compétitif porte sur les occasions **réellement offertes** (T4) ;
  - **le compteur d'inactivité est commun** aux annonces et aux décisions ;
  - 1re expiration : avertissement ; 2 consécutives ou 3 cumulées : exclusion (défaite, aucun gain, séries à 0) ; le joueur est prévenu avant le seuil ;
  - une déconnexion reconnue relève de C12 ; un incident technique n'entraîne aucune sanction.
- **Annonce expirée :** tour passé, sans carte ni point, rien de privé révélé.
- **Décision expirée :** ~~🧪 cinq solutions à comparer (§ 7). Combinaison prioritaire 💡 :~~ ⏳ **validé provisoirement (B1 bis) :** « croire » pour un présent silencieux, transmission à un autre humain pour un absent signalé (« croire » en duel). Annulation et départage écartés. Règle d'exclusion à arbitrer : § 16.6.
- 🧪 Durées 15/10 contre 20/15, avec et sans prolongation.

### C10 — Totem et guidage ✅ DÉFINITIF (réalisation 🔒)
- **Le totem existant du hall** (`HallS03.Signaletique.TablesOuvertes`) garde son architecture, avec un affichage dynamique 🔒 :
  - jeu, table, étage et emplacement ;
  - participants sur capacité, places, état, conditions d'accès.
- **États :** libre, recherche, dernière place, départ imminent, en cours, résultats et revanche, verrouillé. Les tables qui cherchent des joueurs passent en premier ; seuls les jeux jouables sont affichés.
- **Actions :** « Me guider », « Comment jouer ? » (qui lance aussi le tutoriel, hors siège), « Observer », « Me prévenir ».
  - « Me prévenir » expire après la première alerte ou à la fin de la session, sans profil, avec les limites de fréquence de C3.
- **Guidage local Art déco :**
  - flèches ou jalons dorés ; destination, étage, distance ; annulation et recalcul ;
  - escaliers ou ascenseurs ; tracé suspendu dans l'ascenseur ;
  - fin à l'arrivée ou après 90 s ; tous appareils ; réduction des mouvements respectée.
- **Interdits :** téléportation, déplacement automatique, réservation à distance.
- **Changement en route :** le joueur est prévenu discrètement et on lui propose une autre table, l'espace spectateurs, une alerte ou l'annulation. Jamais de redirection sans son accord.
- Le serveur donne les disponibilités, le client dessine. Aucune information confidentielle sur le totem.

### C11 — Maîtres de jeu ✅ DÉFINITIF
- **Personnages attitrés :** Victoria (Bluff, bordeaux), Édouard (Contrat secret, bleu nuit), Céleste (Pli d'or, vert émeraude), Alexander (Soirée VIP, noir et or). **Seule Victoria est développée.**
- **Nom affiché : « Victoria — Maîtresse de jeu »** ✅. Le titre des trois autres reste à choisir.
- **Apparence :** avatar R15, chemise blanche, gilet bordeaux, pantalon noir, nœud papillon, boutons dorés, badge nominatif, monogramme GC, cheveux bruns attachés, montre discrète ; plaque nominative Art déco à la table.
- **Création :** propositions visuelles d'abord. Une maquette avec des ressources autorisées est possible. **Aucun téléversement, achat ni Robux sans accord.**
- **Animations :**
  - gestes calculés en direct (`IKControl`) avec une animation de repos ;
  - respiration, accueil, mélange, distribution, regard vers le joueur actif, désignation du décideur, retournement, ramassage, révélation, félicitations ;
  - aucune traversée d'objets ; niveau de détail selon la distance et l'appareil.
- **Dialogues :** bulles en français, sans voix de synthèse, catalogue varié, anti-répétition, fréquence maîtrisée.
- **Confidentialité :**
  - aucune variation selon la vérité d'une annonce acceptée ;
  - une carte cachée n'a pas de face chez les autres clients ;
  - à l'entraînement, Victoria ne reçoit que la vue d'un joueur.

### C12 — Déconnexions ✅ (stockages 🔒)
- **Siège :**
  - réservé 30 s au plus, avec un budget de 30 s cumulées par joueur et par partie ;
  - aucun ordinateur ne joue à sa place ; ses cartes restent sur le serveur ;
  - les délais consommés ne sont pas remis à zéro et les prolongations utilisées ne sont pas rendues ;
  - les expirations dues à une déconnexion reconnue ne comptent pas comme inactivité ;
  - en salle d'attente et à l'entraînement, le siège est libéré tout de suite.
- **Nombre de joueurs :**
  - 2 connectés ou plus : la partie continue ;
  - 1 seul connecté : suspension de 30 s au plus par interruption, **60 s cumulées par partie**, avec message et temps restant ;
  - tous partis : clôture propre et libération vérifiée des ressources.
- **« Terminer maintenant »** est **supprimé tant qu'un délai de reconnexion adverse est actif** ✅.
- **Reconnexion :**
  - sur le **même serveur** dans la première version ✅ ;
  - entre serveurs, reportée après la mesure des vrais délais (registre, `TeleportOptions.ServerInstanceId`, aucune carte dans les données de téléportation).
- **Protection des séries** (commune à `TablesCroupier`) 🔒 :
  - une déconnexion non récupérée par 24 h glissantes : neutre, aucun Crédit, XP partielle ;
  - les suivantes : défaite et séries à 0 ;
  - une reconnexion réussie et un incident du jeu ne consomment rien ;
  - « Quitter » vaut défaite immédiate, après confirmation.
- **Partie finie pendant la réservation d'un absent :** classement des présents selon les règles d'admissibilité ; l'absent reçoit le traitement « non récupérée » ; la protection est consommée même s'il revient après la fin.
- **Fiabilité de la sauvegarde 🔒 :**
  - file durable de résultats en attente ;
  - identifiant unique de partie ;
  - aucun double versement ni double sanction ;
  - ordre chronologique respecté, y compris entre serveurs ;
  - `MessagingService` accélère seulement, il ne garantit rien.

### C13 — Hasard et conformité ✅ DÉFINITIF
- **Mélange** fait par le serveur seul, indépendant à chaque partie. Aucune influence du niveau, des achats, des résultats ni du profil ; aucune aide cachée.
- **Aucun hasard ailleurs :** pas de départage aléatoire, pas de montant aléatoire, aucune mise, aucune perte de Crédits.
- **Lecture de D-01 validée pour les simulations :** la donne influence la stratégie ; les récompenses suivent uniquement les règles fixées.
- **Conformité, ajustements validés :**
  - aucune mise, aucune perte, aucun jeton, aucun pot, aucune mécanique de pari ;
  - aucun achat améliorant les chances, aucune offre en Robux à la table ni dans les résultats ;
  - aucun montant aléatoire, aucun échange de valeur entre joueurs ;
  - une table originale de jeu de société haut de gamme ; une remise de récompense sobre ;
  - luxe et identité visuelle conservés ;
  - **la conformité repose sur les mécaniques, jamais sur le vocabulaire.**
- **Récompenses potentielles** affichées dans une zone d'information discrète avec leurs conditions, et **pas** en affichage permanent évoquant une mise ou un pot ✅.

### C14 — Apprentissage ✅ DÉFINITIF
- **Niveau 1 :** 3 à 5 vignettes avec les vraies cartes, lisibles en 15 à 30 s, depuis le totem, la table et l'interface, avec un lien vers les règles complètes.
- **Niveau 2 :** tutoriel 3D interactif avec Victoria.
  - **Lancé depuis le totem, hors siège** ✅ ; ne bloque jamais la vraie table ;
  - 1 à 2 min, facultatif, sans limite de temps ; on peut le passer, le quitter, le recommencer ou revoir une étape ;
  - aucun Crédit, XP, statistique, mission ni effet sur les séries.
  - Huit situations jouées par le joueur :
    - annoncer une vraie valeur ;
    - réussir un bluff « 8 annoncé Roi » ;
    - démasquer Victoria ;
    - défier une annonce vraie ;
    - comprendre les points publics et secrets ;
    - utiliser l'aide-mémoire ;
    - comprendre le chronomètre et la prolongation ;
    - découvrir la révélation et le départage.
  - Le scénario s'adapte aux règles retenues après B1 (décideur tournant, mort subite ; ~~valeur à l'honneur éventuelle~~ abandonnée).
- **Niveau 3 :** entraînement libre (C3), guidage (C10), nouvelle explication ou retour libre au casino.
- **Conseils pendant les 3 premières vraies parties :**
  - désactivables ;
  - aucun conseil personnalisé, aucune analyse de main, aucune probabilité ;
  - aucun indice de bluff, aucun avantage ;
  - ne masquent jamais rien ; présentation Art déco discrète.
- **Mémorisation :** permanente plus tard 🔒 ; en attendant, mémoire de session uniquement.
- **Appareils :** ordinateur, téléphone, tablette et manette ; réduction des mouvements ; affichage progressif pour ne pas surcharger l'écran.
- **Spectateurs :** sans siège.

### C15 — Liberté d'annonce ✅ DÉFINITIF (valeur à l'honneur ~~🧪~~ **abandonnée pour la V1**)
- **Huit valeurs libres :** jamais de bluff forcé par un tirage ; accès facile sur tous les appareils.
- **Valeur à l'honneur :** ~~variante expérimentale, non validée.~~ ✅ **abandonnée pour la V1 (B1 bis)** : aucune variante ne passe les seuils de B1. Les huit valeurs restent libres, sans bonus. Les résultats sont conservés (rapport B1, étape 6). Le texte ci-dessous est gardé pour l'historique.
  - Commune à tous ; jamais dépendante des mains privées ; ni mise, ni multiplicateur de Crédits, ni récompense aléatoire.
  - Ordre de priorité ✅ :
    1. huit valeurs sans bonus ;
    2. D avec règle publique déterministe ;
    3. D avec tirage indépendant ;
    4. E (seulement au 2e tour) ;
    5. B et C en comparaison ;
    6. F et G en témoins.
  - **Variante D :** +1 seulement quand une annonce **vraie** de la valeur à l'honneur est **défiée à tort**.
  - **Si aucune variante n'améliore réellement le jeu, on garde les huit valeurs classiques** ✅.
  - **La qualité stratégique et l'équité passent avant les effets visuels** ✅. Présentation souhaitée : carte dans un cadre Art déco, léger éclat doré, courte intervention de Victoria, rappel discret, sans ralentir la partie.
- **Règle anti-fuite ✅ :** aucune donnée produite par le système (proposition, animation, délai, son, attribut répliqué) ne dépend d'une main privée. Seuls les choix des joueurs peuvent révéler quelque chose.

---

## 3. Conclusions de l'audit indépendant (Fable, 16/12/2026)

**Verdict :** le cœur du jeu est solide et déjà écrit. Quatre règles manquaient ou se retournaient contre le jeu. Elles sont maintenant traitées par les décisions ci-dessus et par les variantes de B1.

| # | Problème | Décision qui en découle |
|---|---|---|
| 1 | À 3 et 4 joueurs, un décideur fixe (le suivant) favorise certains sièges et rend l'entente triviale | Décideur tournant ✅ privilégié, comparé en B1 |
| 2 | Laisser expirer une décision (annulation sans point) est un coup gratuit qui retire 1/3 de point à l'annonceur | Annonce manuelle acquise ✅ ; cinq solutions 🧪 |
| 3 | Le perdant peut priver le gagnant de sa victoire en partant ; « Terminer maintenant » permet au mené de s'en sortir | Forfait tardif C privilégié ⏳ ; bouton supprimé pendant les délais ✅ |
| 4 | La valeur à l'honneur B donne +0,78 point d'écart à celui qui tient la valeur, soit près de la moitié du score moyen | B rétrogradée ; D en tête ✅ |
| 5 | « Résultat figé » ne doit pas vouloir dire « versé » : le solde et la série sont des attributs visibles de tous | Quatre étapes séparées ✅ (§ 6.6) |

**Constats tirés du code** (copie `Scripts/`, ⚠️ non revérifiés dans Studio) :
- `Recompenses.Donner` n'impose **aucun minimum de versement**. Un partage à 60 Crédits passe. Le `min = 100` de la catégorie `cartes` ne sert qu'à la formule des autres jeux.
- Le Bluff devra être déclaré dans la catégorie `cartes`, sinon le plafond de l'arcade (750) s'applique.
- `Missions` ne reconnaît que `rami`, `huit_americain` et `belote` comme jeux de cartes (`JEUX_CARTES`).
- Au plafond horaire, le gagnant reçoit 0 Crédit, donc 0 XP de victoire (`XP_PROPORTIONNELLE`).
- Le bonus de première victoire (50 XP) est accordé **par jeu et par jour UTC** (`Statistiques.FinPartie`), pas à l'heure de Paris.
- `CasinoCredits`, `CasinoXP`, `CasinoNiveau` et `CasinoSerie` sont des **attributs du joueur, visibles de tous les clients**.
- `Profils` : au départ d'un joueur, le profil est sauvegardé puis retiré de la mémoire tout de suite. Un versement pendant le départ peut être perdu sans erreur ⚠️. Un retour très rapide sur le même serveur pourrait recharger un profil un peu ancien ⚠️. Entre deux serveurs, l'attente du verrou va jusqu'à 6 × 4 s, puis le joueur est renvoyé du jeu.

**Interface ✅ :**
- aucun préremplissage de la valeur annoncée selon la carte choisie ;
- aucune animation qui révèle la position d'une carte dans une main triée ;
- état public construit séparément ;
- spectateurs et joueurs reconnectés protégés.

---

## 4. Corrections mathématiques (à ne pas réintroduire)

| Erreur | Correction |
|---|---|
| Défi à l'équilibre du duel = 1/2 | **1/3.** Matrice de l'écart de points (annonceur moins décideur) : vérité crue 0, vérité défiée +1, bluff cru +1, bluff démasqué −1. Indifférences : c = 1/3 et b = 1/3 ; valeur +1/3 par annonce pour l'auteur. Ne vaut pas tel quel à 3 et 4 joueurs. |
| « 68 % des parties » avec au moins un bluff forcé (2 valeurs proposées) | **68 % des joueurs** (un joueur, 3 annonces). Par partie : 89,6 % à 2, 96,8 % à 3, 99,0 % à 4. Avec 3 valeurs : 63,9 %, 78,1 %, 86,8 %. Hypothèses : 5 cartes, 3 annonces, valeurs uniformes et propres à chaque joueur, vérité dite dès que possible. |
| Annonce libre avec propositions publiques classée comme fuite | C'est une **déduction sur le choix du joueur**, pas une fuite du système. Les vraies fuites : propositions garanties (publiques : fait certain ; privées : 51 % → 64 %). |
| Palier de 300 pour 10 annonces sur 12 avec 120/300/600 | 300 correspond à l'**arrondi inférieur** (2a). L'**interpolation** (2b) donne **400**. Voir § 6.4. |
| Marges statistiques annoncées (0,7 et 0,3 point) | Pour une proportion proche de 50 %, à 95 %, observations indépendantes : **±0,98 point pour 10 000, ±0,44 pour 50 000, ±0,31 pour 100 000.** Les parties en miroir sur les mêmes donnes ne sont pas indépendantes. |
| Objectif « score nul entre deux H1 ≤ 10 % » | Théorie : 0,85¹² ≈ **14,22 %** en duel. C'est un **objectif d'amélioration**, pas un seuil atteignable avec les règles de référence. |
| Valeur à l'honneur B présentée comme prioritaire | Avantage du détenteur +0,78 point (modèle à une annonce). D : 0 au premier tour, jusqu'à +0,33 ensuite. C : +0,22. |
| Baisse des égalités de B0 (24-35 % → 7-13 %) attribuée au départage | Elle mélange plusieurs changements. Ces chiffres ne se comparent pas terme à terme. |
| Exemple « 4 annoncé Roi » | Impossible avec 32 cartes. Remplacé par « **8 annoncé Roi** ». |
| Audit préalable (dépôt) | Trois inexactitudes : la fuite des bluffs en fin de tour existe à toutes les tailles de table ; les tables solo ne sont pas dans `ServerStorage` ; Vincent (`BoutiquePNJ`) et Alfred (`LoungeVIP`) existent. |

**Valeurs exactes de référence pour la recette du simulateur** (étape 0 de B1) :
- paire ou mieux dans 5 cartes sur 32 : 71,5 % ;
- un adversaire de 5 cartes tient la valeur annoncée si j'en tiens k = 0, 1, 2, 3 : 58,3 %, 47,4 %, 34,2 %, 18,5 % ;
- tenir une valeur donnée avec 5, 4 ou 3 cartes : 51,2 %, 43,1 %, 34,0 % ;
- **égalités à l'équilibre simple** (b = c = 1/3, décideur suivant, annonces indépendantes) :

| Joueurs | Égalité en tête avant départage | Après le 2e critère | Score nul général |
|---|---|---|---|
| 2 | 23,3 % | 17,3 % | 0,77 % |
| 3 | 32,9 % | 20,2 % | 0,07 % |
| 4 | 38,1 % | 21,3 % | 0,01 % |

- joueurs prudents (b = c = 15 %) en duel : score nul 14,2 %, égalité 20,4 %, 18,1 % après départage.

---

## 5. Forfait tardif et départs

### 5.1 Options
| Option | Contenu | Statut |
|---|---|---|
| A | Dernier joueur restant : neutre, XP partielle | 🧪 essai principal |
| B | Victoire par forfait après deux tours complets | 🧪 référence théorique seulement : elle donne la victoire au mené si le meneur se déconnecte |
| C | Victoire par forfait si le restant était **strictement en tête** au gel des scores | ~~⏳ **privilégiée**~~ ⏳ **validée provisoirement avec prorata (B1 bis)** |
| D | Compensation plafonnée selon la progression, sans victoire compétitive | 🧪 essai principal |

### 5.2 Conditions de l'option C (✅ conditions de travail)
- au moins deux tours complets ;
- participation humaine suffisante (seuils d'admissibilité) ;
- scores figés à la **dernière annonce entièrement résolue** ;
- restant **strictement** en tête, vérifié par le serveur **avec les points secrets** ;
- **aucun gain complet automatique** : ~~🧪 prorata des tours terminés étudié pour C et D~~ ⏳ prorata des tours terminés retenu, méthode de palier 2a privilégiée (§ 16.5) ;
- aucune victoire en cas de score nul ;
- respect du délai de reconnexion (30 s) ;
- aucun avantage tiré d'une déconnexion tactique.

**Rappel :** un joueur qui ne fait que posséder un point ne gagne jamais automatiquement ✅. Un meneur déconnecté ne reçoit pas la victoire.

### 5.3 Cas à étudier séparément 🧪
- abandon volontaire ;
- déconnexion protégée ;
- déconnexions répétées ;
- exclusion pour inactivité ;
- incident imputable au jeu ;
- départ simultané de plusieurs participants ;
- arrangements entre comptes ;
- départ du meneur ;
- départ du dernier.

### 5.4 Contrôle économique (exigé par le propriétaire)
- Comparer le gain **par minute** d'une partie écourtée à celui d'une partie complète **et d'un duel légitime**, en tenant compte du **nombre de comptes** impliqués.
- L'interpolation n'est **pas** réputée sûre parce que 400 représente 67 % de 600.

---

## 6. Règles économiques

### 6.1 Cadre inchangé ✅
- Économie V2 : rendement décroissant sur 60 min glissantes (0-6 000 à 100 %, 6 000-10 000 à 50 %, 10 000-15 000 à 25 %, au-delà à 10 %), plafond de sécurité provisoire de 9 000 ;
- `XP_PAR_CREDIT` = 0,2, XP proportionnelle au versé ;
- 1 000 Crédits de départ.
- **Aucune modification des Crédits, de l'XP ni des récompenses sans validation séparée.**

### 6.2 Versements ⏳
- Victoire : `Recompenses.Donner` (raison `arcade:<id>`, catégorie `cartes`), soumis au rendement.
- XP de participation : `Recompenses.DonnerDistinct(player, 0, xp, ...)`, hors rendement.
- Rien à l'entraînement, au tutoriel ni pour un abandon volontaire.
- XP partielle au prorata des tours terminés, à partir de 2 tours. Une partie à XP partielle compte dans le compteur d'XP.

### 6.3 Barème d'XP de participation ⏳ (quatre tranches ~~gardées pour les simulations~~ conservées, B1 bis)
- Sur 60 min glissantes : parties 1 à 8 : 25 XP ; 9 à 14 : 12 XP ; 15 à 20 : 5 XP ; au-delà : 0. Soit 302 XP au plus par heure.
- Compteur commun à `TablesCroupier`, stocké sous forme d'horodatages dans le profil 🔒.
- Affichage par une **jauge simple** ✅.
- ~~🧪 Comparaison avec une limite simple de 12 parties.~~ Comparaison faite en B1 (302 contre 300 XP par heure) : **barème à quatre tranches conservé** avec jauge simple (B1 bis).

### 6.4 Palier en cas de départs (T5 : ~~à décider après B1~~ méthode 2a privilégiée, B1 bis)
Notation : G(n) = grille ; n0 = joueurs au départ ; nF = présents à la fin ; H = annonces humaines réalisées.
- **Méthode 1 :** gain = G(nF).
- **Méthode 2 :** joueurs équivalents e = H / 3, borné entre nF et n0.
  - **2a, arrondi inférieur :** gain = G(partie entière de e) ;
  - **2b, interpolation :** gain = G(bas) + (e − bas) × (G(bas + 1) − G(bas)).
- **Méthode 3 :** gain = G(nF) + min(K, f × (G(n0) − G(nF))), avec f la part de partie jouée par les partants et K le plafond.

Exemple : 4 joueurs, 2 partent après 2 annonces chacun (H = 10, e = 3,33).

| Méthode | 200/300/400 | 200/400/600 | 150/340/600 | 120/300/600 |
|---|---|---|---|---|
| 1 | 200 | 200 | 150 | 120 |
| 2a | 300 | 400 | 340 | 300 |
| 2b | 333 | 466 | 426 | **400** |
| 3 (K = un palier) | 300 | 400 | 340 | 300 |

### 6.5 Cas limites (T1 à T6)
- **T1 ✅ principe :** une 1re place partagée ne compte ni comme victoire de mission ni pour le bonus du jour.
- **T2 ✅ principe :** score nul = tous les présents à 0 ; la partie compte dans le barème d'XP.
- **T3 ✅ principe :** une annonce validée à la main compte pour son auteur.
- **T4 ✅ principe :** le seuil compétitif porte sur les occasions réellement offertes.
- **T5 ⏳ :** ~~méthode de palier après B1~~ méthode 2a privilégiée (B1 bis) ; un seul restant : plancher G(2), puis prorata (§ 16.5).
- **T6 ✅ principe :** les 24 h courent depuis la dernière progression à laquelle l'adversaire a contribué.
- Les cas particuliers restent à préciser par écrit avant B4.

| Cas | Classement et palier | Crédits | XP | Séries | Missions et bonus du jour |
|---|---|---|---|---|---|
| Deux 1ers ex æquo à 3 joueurs | Palier 3, partagé | Moitié chacun (arrondi inférieur) | 25 + victoire proportionnelle | Ex æquo conservées ; 3e à 0 | Pas de victoire (T1) |
| Score nul général | Aucun | 0 | Participation | Conservées | Partie comptée ; pas de victoire |
| Décision adverse expirée | — | — | — | — | L'annonceur garde son admissibilité (T3) |
| Annonce expirée, décideur sans réponse possible | — | — | — | — | Seuil sur les occasions offertes (T4) |
| Deux départs sur quatre | Selon T5 | Selon T5 | Présents 25 ; partants 0 | Vainqueur en hausse si admissible | Victoire comptée |
| Victoire contre le même ami en 24 h | Palier 2 | Entiers | 25 + victoire | Personnelle +1 ; globale conservée (T6) | Victoire comptée |
| Coupure juste après le résultat | Inchangé | Dus | Dus | Selon le résultat | Selon le résultat |

### 6.6 Chronologie du résultat ✅
1. **Calcul définitif** à la dernière action résolue. Le résultat est immuable et porte l'identifiant de partie.
2. **Enregistrement sécurisé en attente.**
3. **Application** au profil au moment où Victoria nomme le vainqueur.
4. **Affichage** synchronisé avec la révélation.

**Départ pendant la révélation 💡** (le propriétaire a signalé le risque de fuite) :
- rien n'est appliqué au partant pendant la scène ;
- son résultat va dans la file durable avec une heure « pas avant » égale à la fin de la révélation ;
- Victoria nomme le vainqueur même absent ;
- l'identifiant interdit tout double versement.
- **Limite :** un arrêt du serveur entre le calcul et l'écriture perd le résultat, sans gain ni sanction. Écrire tous les résultats dès le calcul supprime ce cas (deux écritures par joueur). C'est à trancher en B3.

**Principe de la file 💡 :**
- un statut final unique par joueur et par partie ;
- la liste des parties appliquées est écrite dans la même sauvegarde que leurs effets ;
- la file est vidée avant de s'asseoir à une table.
- **Limites :** les écritures sur deux clés ne sont pas atomiques, d'où l'idempotence ; l'ordre exact entre serveurs ne peut pas être garanti sans toucher `Statistiques` ; les horloges des serveurs diffèrent légèrement.

---

## 7. Expirations : cinq solutions (~~🧪~~ combinaison prioritaire validée provisoirement, B1 bis)

| Solution | En duel | À plusieurs | Abus |
|---|---|---|---|
| Annulation sans point | Coup gratuit pour le décideur | Vise un joueur précis | Fort |
| Croire automatiquement | Se taire n'apporte rien | Un absent signalé devient une cible | Limité pour un présent |
| Point de forfait | Dissuasif | Punit la lenteur d'un téléphone | Faible, dur pour les débutants |
| Transmission à un autre humain | Impossible, il faut une règle de repli | +10 s ; une occasion de plus au receveur | Ralentissement volontaire |
| Départage par les expirations | N'agit qu'en cas d'égalité | Idem | Ne supprime pas le coup gratuit |

- **Combinaison prioritaire 💡 :** « croire » pour un présent silencieux, transmission pour un absent signalé.
- **Cas signalé par le propriétaire :** un joueur annonce à la main mais laisse expirer toutes ses décisions. Les annonces manuelles interrompent les expirations « consécutives ». Il peut donc laisser passer 2 décisions sur 3 avant l'exclusion à la 3e (3 cumulées). Avec l'annulation, il gagne ainsi jusqu'à 2/3 de point d'écart. Avec « croire », il ne gagne rien. À mesurer en B1 (profil X1).
- **Joueur actif sans aucune occasion de décider :**
  - 💡 côté économique, le seuil sur les décisions est réputé atteint ;
  - côté compétitif, admissibilité à étudier séparément, avec ses risques d'exploitation (par exemple faire expirer les annonces d'un complice).

---

## 8. Protocole B1 complet ✅ (validé avec ajustements ; exécuté en B1 et B1 bis, seuils d'origine conservés)

### 8.1 Principes
- **Référence :** 32 cartes, 5 en main, 3 tours, huit valeurs libres, barème du dossier, départage C6, décideur tournant (après l'étape 2).
- **Une seule règle changée à la fois**, par rapport à la référence ou à la règle retenue à l'étape précédente.
- **Donnes en miroir :** chaque donne est rejouée sur tous les sièges, avec des graines reproductibles enregistrées.
- **Comparaisons appariées** entre variantes sur les mêmes donnes.
- **Confirmation obligatoire sur de nouvelles donnes.**
- **Information légale seulement :** chaque joueur simulé reçoit une vue identique à celle d'un humain (sa main, l'aide-mémoire, les scores publics, son total secret, l'historique public, le décideur désigné). **Jamais** les points secrets adverses, les mains adverses ni les décisions futures.
- **Contrôle d'information :** relancer H5 et H6 en remplaçant toute donnée qu'ils ne devraient pas avoir par du bruit. Si leur performance change, il y a une fuite dans le simulateur.

### 8.2 Profils de joueurs simulés
Les définitions chiffrées sont 💡 des hypothèses de comportement à calibrer.

| Code | Profil | Annonce | Décision | Rôle |
|---|---|---|---|---|
| H0 | Hasard | Carte et valeur au hasard | Défie 50 % | Plancher |
| **H1** | **Débutant prudent** | Vrai 85 % ; sinon une des 7 autres valeurs au hasard | Défie 15 %, ignore ses cartes | **Référence débutante ✅** |
| H1a | Débutant agressif | Bluffe 50 % | Défie 50 %, ignore ses cartes | Complément |
| H2 | Occasionnel | Bluffe 25 % | Défie 25 % ; défie toujours s'il tient 3 ou 4 exemplaires | Complément |
| H3 | Mixte fixe | Bluffe 1/3 | Défie 1/3 | Recette et repère théorique |
| H4 | Intermédiaire | Bluffe 1/3 avec une valeur qu'il tient ; dit vrai avec la carte dont le plus d'exemplaires sont révélés | 3 ou 4 exemplaires connus : défie ; 2 : défie 1/3 ; sinon croit | Complément |
| **H5** | **Expérimenté** | Comme H4 ; au dernier tour, ±15 points de bluff selon qu'il est mené ou qu'il mène | Estime la probabilité de bluff (formule ci-dessous) ; défie au-dessus du seuil | **Référence expérimentée ✅** (B1 bis : conservée, avec H5s et H6 ; § 16.1) |
| H5p | Expérimenté prudent | b0 = 0,25 | Seuil 0,40 | Complément |
| H5a | Expérimenté agressif | b0 = 0,40 | Seuil 0,28 | Complément |
| H6 | Adaptatif | H5, puis meilleure réponse aux fréquences observées ~~sur 5 parties~~ (séries de 10 en B1 bis ; estimation progressive avec a priori) | Idem | Exploitabilité ; **référence adaptative (B1 bis)** |
| P1-P4 | Profils purs | Toujours vrai ou toujours bluff | Toujours croire ou toujours défier | Stratégies dominantes |
| X1-X7 | Exploitants | Voir § 8.5 | | Abus |

- **Estimation de H5 💡 :** probabilité de bluff = b0 / (b0 + (1 − b0) × p / p0), avec b0 = 1/3. p est la probabilité que l'annonceur tienne la valeur compte tenu des cartes connues ; p0 la même sans information.
  - Seuil de défi : 1/3 en référence, 1/2 sur la valeur à l'honneur en variante D.
  - Au dernier tour, le seuil varie de ±10 points selon le score connu.
- **Sensibilité exigée :** b0 de 0,25 à 0,40, seuils ±0,10. Les résultats sont présentés pour chaque réglage, avec les limites du modèle.

### 8.3 Indicateurs et seuils ✅ (objectifs expérimentaux à confronter aux résultats)

| Indicateur | Mesure | Acceptation | Rejet |
|---|---|---|---|
| Habileté | Part de victoire de H5 contre H1 en duel (victoires + ½ égalités) | 62 à 75 % (cible 65-70 %) | < 58 % ou > 80 % |
| Équité des sièges | Joueurs identiques : écart au partage égal | ≤ 1,5 point | > 3 points |
| Entente | Part de victoire de l'inconnu face à une paire X4 | ≥ 70 % de sa part équitable | < 50 % |
| Poids de la main | Excès de « même main gagnante » sur donnes en miroir | ≤ 5 points | > 10 points |
| Égalités après départage | Égalité en tête | ≤ 15 % excellent ; 15-20 % acceptable ; 20-25 % amélioration nécessaire ; > 25 % variante à revoir | — |

- **Le propriétaire refuse de sacrifier l'équité, la réflexion ou la liberté de bluffer pour réduire les égalités** ✅.
- La référence est attendue autour de 17 à 21 % après départage (calcul exact du § 4), soit « acceptable » ou « amélioration nécessaire ».

**Indicateurs secondaires :**
- H0 contre H5 : ≤ 35 % en duel ;
- aucun profil pur à 55 % ou plus contre H5 ;
- score nul entre deux H1 : **objectif d'amélioration** (14,22 % en théorie avec les règles de référence) ;
- victoire ou égalité du joueur mené après 2 tours : entre 15 et 40 % ;
- durée : ≤ 2 min à deux, ≤ 3 min 30 à quatre ;
- nombre d'annonces et de décisions par joueur : exactement 3 et 3 sans absence.

**Seuils économiques :**
- un abus ne rapporte pas plus de 1,25 fois le rendement légitime d'un expérimenté à la même table ;
- jamais plus de 6 500 Crédits bruts par heure et par compte (bas de la tranche « Expert » de `EconomieConfig.OBJECTIFS_HORAIRES`) ;
- le duel ne rapporte pas plus de 110 % du rendement moyen des tables à 3 et 4.

**Seuils de la valeur à l'honneur :**
- avantage du détenteur sur la victoire finale : ≤ 3 points (rejet au-delà de 6) ;
- parties dont le résultat est modifié par le bonus : entre 5 et 20 % ;
- égalités en baisse d'au moins 3 points ;
- habileté réduite d'au plus 1 point ;
- X2 et X3 sous 55 % contre H5.

**Règle d'adoption d'une variante :** elle passe tous les seuils décisifs **et** améliore au moins un indicateur au-delà de l'intervalle de confiance. Sinon, la référence reste.

### 8.4 Précision statistique ✅
- **Marges à 95 %** (proportion proche de 50 %, observations indépendantes) : ±0,98 point pour 10 000 ; ±0,44 pour 50 000 ; ±0,31 pour 100 000. Pour un événement autour de 1 % : environ ±0,06 point pour 100 000.
- **Les parties en miroir d'une même donne sont corrélées.** L'unité statistique est la donne, avec un intervalle par rééchantillonnage des donnes. Les différences entre variantes se calculent en appariant les mêmes donnes.
- **Tri :** 10 000 donnes par configuration.
- **Confirmation :** 50 000 **nouvelles** donnes. C'est nécessaire pour tout seuil à 1 ou 1,5 point (sièges, valeur à l'honneur).
- **Événements rares :** 100 000 donnes.
- **Verdict :**
  - accepté ou rejeté seulement si tout l'intervalle est du même côté du seuil ;
  - sinon « **indéterminé** », avec une seule relance à taille quadruple ;
  - puis décision du propriétaire.
- **Présentation :** valeur, intervalle à 95 %, nombre de donnes, graines.

### 8.5 Ententes et abus
- **Profils d'abus :**
  - X1 expiration stratégique (dont le cas « annonce mais ne décide jamais ») ;
  - X2 annonce toujours la valeur à l'honneur ;
  - X3 la défie toujours ;
  - X4 paire complice (ne se défient jamais, se nourrissent en points) ;
  - X5 partant qui se juge perdant ;
  - X6 inactif ;
  - X7 compte d'appoint.
- **Scénarios :**
  - duel alterné à vitesse maximale ;
  - défaite volontaire à sens unique ;
  - paire contre 1 inconnu, paire contre 2 (voisins ou face à face) ;
  - 3 complices contre 1 ;
  - table entière de comptes d'appoint ;
  - départ après deux tours (A, C, D, méthodes 1, 2a, 2b, 3) ;
  - parties nulles éclair ;
  - déconnexion tactique une fois par 24 h ;
  - égalités arrangées.
- **Mesures :** Crédits bruts et versés et XP par heure **et par compte**, comparés au duel légitime.

### 8.6 Départs et déconnexions (énumération complète, sans tirage)
On croise le moment du départ, le type de départ, les options A, C, D (et B pour référence) et les méthodes de palier, sur des états de score représentatifs.

**Invariants :**
1. Partir ne rapporte jamais plus au partant que rester et jouer passivement.
2. Le départ d'un mené ne supprime pas la victoire d'un meneur présent.
3. Aucune victoire sans un adversaire admissible ayant terminé deux tours.
4. Le total versé ne dépasse jamais le palier de départ.
5. Un joueur actif à 100 % est toujours admissible.
6. Un seul statut final par joueur.
7. La protection est consommée au plus une fois par 24 h, jamais sur un incident ni sur un retour réussi.
8. Rejouer deux fois la clôture d'une partie ne verse rien de plus.
9. Un meneur déconnecté ne reçoit pas la victoire ; un restant à égalité ou à zéro non plus.

### 8.7 Ordre des simulations
| Étape | Contenu | Dépend de B0 |
|---|---|---|
| 0 | Recette : valeurs exactes du § 4 | Non |
| 1 | Référence en duel : H0 à H6, P1-P4, sensibilité de H5 | Non |
| 2 | Décideur fixe ou tournant ; premier annonceur tourné entre tours ou entre parties ; débutant à chaque siège ; paire complice → une règle retenue | Non |
| 3 | Expirations : cinq solutions + combinaison prioritaire, avec X1 et X6 | Non |
| 4 | Départs : A, C, D (B en référence), prorata, méthodes de palier | Non |
| 5 | Égalités : 2e critère, mort subite | Non |
| 6 | Valeur à l'honneur, dans l'ordre : D règle publique → D tirage (seulement si la première passe l'avantage du détenteur) → E sur la meilleure → B et C en tri → F et G en témoins | F : oui |
| 7 | Paquet de 24 (8 × 3), donne encadrée, mains échangées en duel, sur les règles retenues | Non |
| 8 | Économie : 4 grilles, barème d'XP contre limite de 12, scénarios d'abus | Non |
| 9 | Robustesse : configuration finale contre tous les X, sensibilité aux profils | Non |

Pas de croisement de toutes les variantes entre elles : environ une centaine de configurations.

**État au 17/12/2026 :** étapes 0 à 9 faites en B1 ; compléments demandés faits en B1 bis (§ 16). La variante F de l'étape 6 n'a pas été simulée : elle exige B0.

### 8.8 Limites des simulations
- Les résultats dépendent des profils simulés. « 65-70 % » mesure H5 contre H1, pas de vrais joueurs.
- L'équilibre à 3 et 4 joueurs est seulement approché.
- Les ententes par voix ou messagerie externe ne sont pas modélisables.
- Les taux réels d'abandon et de déconnexion sont inconnus (ce sont des hypothèses).
- Les durées viennent d'un modèle par phases, pas d'une mesure.

### 8.9 Ce qui exige de vrais joueurs
- compréhension des règles ; abandon du tutoriel ; erreurs des premières parties ;
- plaisir, rejouabilité, attrait de la valeur à l'honneur ;
- suffisance des délais de 15 s et 10 s sur téléphone ; fluidité ; coût de la table virtuelle et des animations ;
- indices involontaires (hésitation, gestes) ;
- comportement réel face à la défaite ; vrais délais de reconnexion ;
- absence de fuite sur de vrais clients ;
- perception au regard des règles de Roblox.

---

## 9. Conformité Roblox

**Pages officielles relues le 16/12/2026 :**
- https://about.roblox.com/community-standards
- https://create.roblox.com/docs/production/promotion/content-ratings
- Annonce du 20/06/2023 : https://devforum.roblox.com/t/create-experiences-for-people-17-and-older-on-roblox/2432184
- Non lue (accès refusé, erreur 403) : https://en.help.roblox.com/hc/en-us/articles/8862768451604-Content-Maturity-Ratings

**Règles explicites :**
- « we prohibit both simulated and actual gambling activities on the platform » ;
- « No real money, Robux, or in-game items of value may be exchanged in connection with any gambling activities » ;
- définition : « exchanging real world money, Robux, or in-game items of value for a game of chance » ;
- jouable et interdit : « Games with betting, wagering, or casino-style mechanics », « Interactive slot machines » ;
- non jouable et autorisé : « Games with casinos or gambling settings », objets 3D (jetons, machines à sous, roulettes), « showing a casino or people playing cards that players cannot bet on or play » ;
- contenu non jouable réservé à 13 ans et plus ; réponse « oui » à la première question du questionnaire en cas de thème de jeux d'argent.

**Interprétation 💡 :** le Bluff ne comporte aucun échange de valeur, donc il ne répond pas à la définition.

**Incertitudes ⚠️ :**
- « casino-style mechanics » n'est défini nulle part ;
- « cannot bet on **or play** » : lu à la lettre, des cartes **jouables** dans un casino sortent du « non jouable ». C'est le point le plus sérieux, et il vise aussi les tables de cartes existantes ;
- aucun texte ne traite les jeux de cartes sans mise ni les gains en monnaie non achetable ;
- l'annonce de 2023 tolérait les jeux de chance « not casino or gambling based » ; cette exception n'apparaît plus dans les règles actuelles ;
- contradiction sur l'âge : la section jeux d'argent dit 13 ans et plus, alors que le niveau « Moderate » est ouvert à Roblox Select (9-15 ans) et aux 16 ans et plus ;
- seul Roblox peut trancher.

**Risque lié à la valeur à l'honneur :** une valeur **tirée au sort** avec éclat doré ressemble à un tirage. La règle publique déterministe réduit ce risque.

**Organisation ✅ :**
- pré-examen de conformité du Bluff **dès B2** ;
- audit du casino complet avant publication **et avant d'engager les créations concernées** : jeux existants, futures tables, décor interactif (machines à sous ou roulettes avec invite), récompenses et économie, achats en Robux, restrictions d'âge, questionnaire.
- Chaque point distingue règle officielle, interprétation, incertitude et correction.
- La conformité n'est jamais considérée comme définitivement acquise.

---

## 10. Risques

**Techniques**
- Fuite par la réplication : attributs `Casino*` visibles de tous, noms d'objets, délais, animations, préremplissage.
- Verrou de session : retour rapide, versement perdu pendant un départ, attente du verrou entre serveurs.
- Quotas de `MemoryStore` et `DataStore` ; pannes ; arrêt du serveur (environ 30 s, dont 25 s déjà prises par `Profils`).
- Coût sur téléphone : table virtuelle du tutoriel, gestes de Victoria, effets dorés.
- Nettoyage incomplet après les déconnexions.

**Économiques**
- Duels répétés, comptes d'appoint, ententes, départs organisés.
- Rendement du duel trop élevé.
- Exploitation des seuils d'admissibilité, des expirations et du forfait.

**Conformité**
- Lecture de « casino-style mechanics » et de « cannot bet on or play ».
- Âge minimum ; questionnaire ; audit complet non fait.

**Produit**
- **Tables vides** faute de joueurs connectés en même temps : c'est le risque principal du multijoueur.
- Égalités fréquentes.
- **Complexité périphérique :** deux seuils, registre sur 24 h, barème, protection, rotation, palier. Le joueur ne voit que les cinq phrases et des explications contextuelles (« Pourquoi ? »).

---

## 11. Autorisations techniques encore nécessaires 🔒
1. Règles d'accès (étages 1 à 3 libres, Bluff sans niveau 10), panneaux de niveau, **mise à jour de `CLAUDE.md`** (section 12 bis : « ne modifier ni … les règles d'accès ») et des [[Décisions validées]].
2. Rangement des 4 tables du salon ; aménagement du 2e étage (salon, signalétique, spectateurs, attente).
3. Affichage dynamique du totem du hall (esthétique du hall définitive, D-79 : justification fonctionnelle).
4. Résultat neutre dans `Statistiques`.
5. Modifications de `Profils` : application de la file, retours rapides, interdiction de verser pendant un départ.
6. Nouveaux champs du profil : horodatages d'XP, protection sur 24 h, parties appliquées, identifiants d'adversaires (données personnelles), réglages centralisés, tutoriel.
7. Nouveaux stockages : file de résultats (`DataStore`, clé contenant l'identifiant Roblox), registre des adversaires (`MemoryStore`), plus tard registre de reconnexion.
8. Missions : ajout du Bluff aux jeux de cartes, série globale admissible, parties nulles.
9. Victoria : avatar, ressources, animations. Aucun téléversement, achat ni Robux sans accord.
10. Grille économique et barème d'XP définitifs.
11. Essais à plusieurs vrais clients, sur téléphone et à la manette (intervention du propriétaire).
12. Questionnaire de classification de Roblox (propriétaire seul).
13. Toute modification du jeu existant liée à l'audit de conformité.

---

## 12. Découpage des lots (chaque lot sur accord séparé)

| Lot | Contenu | Où | Condition de départ |
|---|---|---|---|
| **B1** | Simulations et calculs selon le § 8 ; rapport chiffré avec intervalles ; recommandations | Hors Studio ; ~~résultats dans `Tests/` avec accord~~ dossier indépendant du Mac | ~~B0 récupéré et comparé à ce document (§ 13), puis accord du propriétaire~~ **fait sur le Mac sans B0, avec l'accord du propriétaire ; complété par B1 bis** |
| **B2** | Règles définitives ; spécification ; maquettes HTML (table, choix des 8 valeurs, décideur désigné, aide-mémoire, révélation, totem, tutoriel, conseils, zone d'information des récompenses) ; propositions visuelles de Victoria ; **pré-examen de conformité du Bluff** | Documents et maquettes | Résultats de B1 validés |
| **B3** | Architecture et dossier d'autorisations (moteur, réseau, confidentialité, stockages, `Profils`, `Statistiques`, accès) ; plan d'essais | Documents | B2 validé |
| **B4** | Moteur `TablesCroupier` et règles côté serveur, sans décor ; clients simulés ; audit des fuites ; **premiers essais de la sauvegarde et des résultats différés sur profils isolés** | Studio | Autorisations de B3 |
| **B5** | Salon du 2e étage ; rangement des 4 tables ; table 3D ; Victoria (maquette) ; signalétique ; totem dynamique ; guidage | Studio | Validation visuelle de B2 et autorisations |
| **B6** | Interfaces ; tutoriel en 3 niveaux ; entraînement ; notifications ; accessibilité ; téléphone et manette | Studio | B4 et B5 validés |
| **B7** | Branchement de l'économie, des séries, des missions et de la file ; déconnexions ; essais à plusieurs vrais clients ; audit de conformité ; [[Checklist avant publication]] | Studio, puis essais du propriétaire | B6 validé |

- **Essais multijoueurs dès que le moteur le permet** ✅.
- ⚠️ La note d'audit du dépôt contient un **ancien découpage** (B0 = maquettes HTML et plan technique ; B2 = moteur, etc.) qui ne correspond pas à ces lots. Il faut réconcilier les numéros avec le contenu réel de B0.

---

## 13. Éléments de B0 à retrouver sur le PC
Aucun nom de fichier n'est connu sur le Mac. Ne rien deviner : demander au propriétaire l'emplacement du dossier.
1. **Le texte des règles** et ses écarts éventuels avec le § 1 (décideur, barème, expirations, fin).
2. **Les règles exactes des « deux valeurs proposées par Victoria »** (variante F).
3. **Les simulations :** scripts, paramètres, stratégies des joueurs simulés, nombre de parties, définition d'une égalité, données brutes (dont les 24-35 % et 7-13 % rapportés).
4. **Les 14 décisions de B0**, à comparer à C1-C15.
5. **Les 20 maquettes**, à contrôler :
   - 32 cartes ;
   - aucun jeton ni pot ;
   - nom « Maîtresse de jeu » ;
   - choix des 8 valeurs sur téléphone ;
   - pas de préremplissage ;
   - aide-mémoire, chronomètre, révélation ;
   - exemple « 4 annoncé Roi » à corriger.
6. **Le plan technique** et les **durées** éventuellement mesurées.
7. Le contenu attendu du ZIP `Grand-Casino-Bluff-B0.zip` (bureau), à ne constituer qu'avec l'accord du propriétaire.

---

## 14. Instructions de reprise sur le PC Windows

**À faire par le propriétaire avant d'ouvrir la conversation :**
1. Dans GitHub Desktop, **récupérer la dernière version** du dépôt (Fetch, puis Pull). Vérifier que le commit `7ead537` ou un plus récent est présent.
2. Fermer toute session Claude qui pilote Studio sur le Mac. Il ne faut **jamais piloter Studio depuis deux applications à la fois**.
3. Ouvrir une nouvelle conversation Claude (Claude Desktop ou Claude Code) sur le dossier du dépôt et **coller ce document en entier**.

**Consignes pour Claude sur le PC :**
1. Lire `CLAUDE.md` puis ce document. **Les décisions marquées ✅ sont acquises** ; les ⏳ et 🧪 ne le sont pas.
2. Ne pas toucher à Studio, aux profils, au dépôt ni à Git sans accord explicite. Aucun commit ni push.
3. Demander l'emplacement du dossier B0. Le lire **en lecture seule**, puis le comparer point par point au § 13. Présenter les écarts **sans rien corriger**.
4. Ne rien reconstituer ni inventer de B0.
5. ~~**Avant B1**~~ **Avant B2** (B1 et B1 bis sont faits sur le Mac), proposer au propriétaire, sans l'exécuter :
   - où enregistrer ce document dans le dépôt, par exemple une note dans `Documentations/Game Design/` ;
   - les entrées à ajouter dans [[Décisions validées]] (numéros D-xx à attribuer avec lui) ;
   - les mises à jour de la [[Feuille de route]], du [[Tableau Kanban]] et du [[Journal de développement]].
6. ~~**Ne lancer B1 qu'après l'accord explicite du propriétaire**, en suivant le § 8 dans l'ordre du § 8.7, sans fichier dans le dépôt avant accord.~~ **Ne commencer B2 qu'après l'accord explicite du propriétaire** et ses arbitrages du § 16.12, sans fichier dans le dépôt avant accord.
7. Répondre en français, sobrement, et séparer ce qui est testé, vérifié, supposé et non vérifié.
8. Fournir les comptes rendus **dans un bloc unique facile à copier** (préférence du propriétaire).

**Fichiers temporaires du Mac (sans importance) :** deux scripts de calcul de probabilités dans le dossier de travail temporaire de la session Mac. Ils ne sont pas dans le dépôt et ne sont pas nécessaires.

---

## 15. Points encore ouverts
1. Contenu exact de B0 et écarts avec ce document.
2. ~~Décideur fixe ou tournant : confirmation après l'étape 2 de B1.~~ ✅ Tournant validé (B1 bis).
3. ~~Solution d'expiration retenue~~ ⏳ combinaison validée provisoirement ; reste : règle d'exclusion (§ 16.6) et admissibilité compétitive d'un joueur sans occasion de décider.
4. ~~Forfait tardif : C confirmé ou non ; prorata ; méthode de palier (T5).~~ ⏳ C avec prorata, méthode 2a (B1 bis).
5. Grille de Crédits définitive (⏳ 150/340/600 préférée) ; ~~barème d'XP (quatre tranches ou limite simple)~~ barème à quatre tranches conservé ; protections contre les parties éclair et les comptes complices (§ 16.7).
6. ~~Valeur à l'honneur : adoptée ou non, sous quelle forme.~~ ✅ Abandonnée pour la V1.
7. ~~Paquet de 24 en duel~~ ✅ écarté ; donne encadrée (aucun effet mesuré en B1, non retenue) ; ~~mains échangées~~ ✅ écartées ; mort subite ⏳ privilégiée, variante à arbitrer (§ 16.3).
8. Durées 15/10 ou 20/15 ; prolongation.
9. Écriture des résultats dès le calcul ou à la révélation (B3).
10. Reprise entre serveurs, après mesure des vrais délais.
11. Titres d'Édouard, Céleste et Alexander ; apparence finale de Victoria.
12. Réconciliation des numéros de lots entre la note d'audit du dépôt, B0 et ce document.
13. Réponses au questionnaire de classification ; suites de l'audit de conformité du casino.
14. Inscription officielle des décisions dans le dépôt (numéros D-xx), à faire sur le PC avec l'accord du propriétaire.

---

## 16. Résultats et décisions de B1 et B1 bis (16 et 17/12/2026)

> **Où :** tout a été fait sur le Mac, dans le dossier indépendant `grand-casino-B1` (hors dépôt, hors Studio). **B0 n'a pas été utilisé ni recréé.** Aucun changement dans le dépôt GitHub ni dans Roblox Studio, aucune donnée réelle, aucun commit ni push.
> **Détail complet :** `Rapport-B1-bis.html` (autonome, hors ligne ; contient aussi le rapport B1 en annexe et les journaux bruts) et l'archive `Grand-Casino-Bluff-B1-Mac.zip` (scripts, résultats bruts, journaux).
> **Méthode :** simulateur Python (bibliothèque standard), donnes jouées en miroir, intervalles à 95 %, graines enregistrées. **Seuils d'origine du § 8.3 conservés, aucun n'a été modifié.** Non-régression : B1 rejoué à l'identique (2 400 / 2 400). Test de bruit : aucun joueur simulé n'utilise d'information interdite.
> **Fiabilité :** ce sont des **simulations** de joueurs à règles simples (💡 modèles). Rien n'a été essayé avec de vrais joueurs ni dans Studio.

### 16.1 Références expérimentées (H5, H5s, H6) ✅ conservées
- **H5** (référence ✅) est proche de l'équilibre : presque inexploitable (H6 contre H5 : 49 %), mais il n'exploite pas les débutants (51 % contre H1).
- **H5s** exploite le débutant prudent (66,5 % contre H1, dans la cible 62-75 %) mais il est très exploitable par les bluffeurs (P3 : 83 % contre lui).
- **H6** (adaptatif, n'apprend que des cartes révélées par un défi) : 48,5 % contre H1 à la 1re partie, puis 69,9 % sur les parties 6 à 10 ; au moins 88 % contre chaque profil pur ; 97,7 % contre H0. Conclusion identique pour tous ses réglages.
- 💡 **Proposition (à arbitrer, § 16.12) :** seuils inchangés, mais habileté mesurée avec H5s, résistance (H0, profils purs) mesurée avec H6 sur les parties 6 à 10.
- Problème de règle révélé : en 1re partie, un joueur systématique (P1, « toujours vrai, toujours croire ») bat un joueur équilibré (63 %). Un humain, comme H6, s'adapte en quelques parties.

### 16.2 Rotation ✅ validée
- Décideur tournant, premier annonceur tourné entre les tours, siège de départ changé entre les parties, ordre visuel fixe.
- **Cycle complet :** équité exacte par construction (1/n).
- **Partie isolée :** au plus 0,5 point avec des joueurs variés ; entre experts identiques, jusqu'à 3,2 points à 3 et 4 joueurs (indéterminé selon le protocole). Écarts ⏳ acceptés provisoirement par le propriétaire.

### 16.3 Mort subite ⏳ privilégiée (variante à arbitrer)
- Après le 3e tour et la révélation normale, si au moins deux joueurs restent premiers ex æquo après les deux critères (jamais en cas de score nul). Seuls les finalistes jouent leurs cartes restantes ; compteurs à 0 ; décideurs choisis parmi les finalistes ; mêmes points ; une victoire en mort subite est une vraie victoire. Définition complète en 12 points : rapport B1 bis, § 6.1.
- Égalités restantes (2 / 3 / 4 joueurs) : **D sans** 16,5 / 24,0 / 26,1 % ; **A (1 tour)** 7,6 / 11,3 / 12,3 % ; **B (2 tours au plus)** 3,6 / 5,3 / 5,6 % ; C = B à 3 et 4 joueurs seulement.
- Durées moyennes à 4 joueurs : D 185 s, A 197 s, B 201 s ; 95e centile 212 / 245 / 268 s.
- 💡 **Recommandation : A à toutes les tailles** (plus simple, plus courte). Mise en scène étudiée (Victoria, halo doré `LumiereCasino`, mini-révélation), rien créé dans Studio.

### 16.4 Valeur à l'honneur ✅ abandonnée pour la V1
Huit valeurs libres, sans bonus. Résultats de B1 conservés. La variante F (exige B0) n'a pas été simulée.

### 16.5 Forfait ⏳ option C avec prorata, méthode 2a
- Le restant gagne s'il est strictement en tête au dernier état résolu, après 2 tours complets, face à un adversaire humain engagé.
- **2a** retenue de préférence à la méthode 3 : monotone, jamais plus rentable par minute qu'une partie complète (≤ ×1,00). La méthode 3 paie trop peu quand les partants avaient tout annoncé.
- **Un seul restant :** 0 avant 2 tours ; ensuite plancher G(2) × prorata des tours (100 Crédits avec la grille 150).
- **Invariants 1 à 9** : 0 violation sur les modèles (énumération de 93 600 états, constructions, simulation). Rien n'est encore vérifié sur un code réel (B4).
- ⚠️ **Inv. 8 :** l'identifiant de partie doit être écrit **dans le profil, dans la même écriture que les Crédits**. Sinon, 6 séquences de panne sur 14 donnent un double versement (🔒 B3).

### 16.6 Expirations ⏳ « croire » et transmission ; exclusion à arbitrer
- Avec la rotation, un joueur a souvent **deux décisions de suite** : toujours en duel (1 fois par partie), 12 situations sur 18 à 3 joueurs, 16 sur 32 à 4.
- Téléphone lent (10 % d'actions expirées) : exclu dans 5,9 % des parties avec « 2 consécutives ou 3 cumulées », contre 2,5 % avec « 3 cumulées ». Une connexion instable reconnue (C12) n'est jamais exclue.
- « Croire » rend l'expiration non rentable : X1 perd toujours de 1 à 9 points par rapport à sa base.
- 💡 **Proposition :** exclusion à **3 expirations cumulées**, avec avertissements (modifie C9 : à arbitrer). Coût : 10 à 17 s de plus quand un joueur est vraiment inactif.

### 16.7 Économie ⏳ grille 150/340/600 ; protections à arbitrer
- Durées (mort subite B, rythme typique, moyenne / 95e centile) : 110 / 165 s en duel, 157 / 221 s à 3, 201 / 269 s à 4.
- Gains par heure (typique) : 2 097 / 2 377 / 2 483 Crédits ; duel à 86 % des tables à 3 et 4 (limite 110 %). Heures de Bluff seul en duel pour les niveaux 10 / 25 / 35 / 50 : 2,5 / 12,9 / 24,2 / 47,5. La grille 120/300/600 donne 73 % et 2,8 / 14,6 / 27,3 / 53,8 h.
- **Parties éclair :** seule la protection **B** (récompense proportionnelle à la durée sous le seuil « anormalement rapide » : 50 / 68 / 87 s) satisfait les trois exigences : partie rapide légitime jamais touchée, attente non rentable, aucune attente imposée. A, C et D rendent l'attente rentable.
- **Comptes complices :** O1, O2 et O3 pénalisent l'amitié (−23 à −49 % pour deux amis) : écartées. O4 strict se contourne. 💡 **O4r** : à partir de la 6e victoire contre le même adversaire dans l'heure, si elles font au moins 90 % des parties décidées entre eux, victoire payée 10 %.
- Avec **B + O4r** : joueurs honnêtes −0 à −5,4 % ; tous les abus étudiés sous 6 500 bruts par heure (nourrissage déguisé 4 070 ; table de 4 complices 4 187 à 4 860 ; nourrissage à sens unique 1 459). La série globale ne progresse qu'une fois par heure dans tous les cas (registre des 24 h).
- Reste possible : un nourrissage réglé juste sous 90 % (environ 7 500 bruts, 6 760 versés). L'Économie V2 reste le dernier rempart. **Économie V2 non modifiée.**
- 💡 Une victoire payée à tarif réduit par O4r ne compte ni pour les missions, ni pour le bonus du jour, ni pour les séries.

### 16.8 Paquet ✅ 32 cartes définitif
Paquet de 24 et mains échangées écartés (aucun gain mesurable) ; donne encadrée sans effet, non retenue.

### 16.9 Ententes à 3 joueurs ⏳ décideur tournant gardé
- Effet propre d'une paire complice sur l'inconnu (part avec entente ÷ part sans entente) : 60 à 68 % à 3 joueurs (entre le rejet, 50 %, et l'acceptation, 70 %) ; 81 à 92 % à 4 joueurs. Le chiffre de 69 % de B1 valait pour un inconnu H5.
- 💡 **Joker de défi** (un défi hors tour par joueur et par partie) : 67 → 78 % (H5), 60 → 72 % (H5s) ; presque invisible en partie ordinaire (0,02 joker par partie). Sans effet si l'inconnu ne s'en sert pas. Option à arbitrer, éventuellement réservée aux tables de 3.
- **Double décision : écartée** (elle double le taux de défi et efface l'habileté).

### 16.10 Méthodologie
- Poids de la main : nul en duel, avec des joueurs variés ou des débutants. Entre experts H5 identiques à 3 et 4 joueurs, un brelan est un handicap de 6 à 7 points (6 % des mains), entre les seuils 5 et 10. 💡 Résidu proposé comme acceptable.
- Cinq populations (référence, débutants, experts, agressifs, uniforme) : conclusions stables.
- Intervalles : la méthode de B1 est confirmée (trois calculs donnent la même largeur).
- Vérifiabilité avant B4 : aucun double versement ni perte (identifiant dans le profil), échecs d'écriture simulés à chaque étape, total versé ≤ palier, confidentialité des messages réseau, journal de partie côté serveur. Uniquement sur profils de test isolés.

### 16.11 Livrables, limites et B0
- **Dans le dossier `grand-casino-B1` du Mac :** `Rapport-B1-bis.html`, `RAPPORT_B1_bis.md`, `RAPPORT_B1.md`, ce document, scripts, `resultats/` (B1) et `resultats_bis/` (B1 bis), journaux, `README.md`, archive `Grand-Casino-Bluff-B1-Mac.zip`.
- **Limites :** profils simulés et populations supposées ; durées issues d'un modèle ; économie modélisée hors Studio ; ententes par voix non modélisées.
- **À faire avec de vrais joueurs :** compréhension (mort subite, joker), plaisir, vraies durées sur téléphone, actions perdues réelles, perception d'une récompense réduite, fuites d'information, essais à deux clients, téléphone et manette (intervention du propriétaire).
- **Exige toujours B0 :** variante F ; comparaison avec ses simulations ; ses 14 décisions et ses 20 maquettes, à confronter aux recommandations ci-dessus (§ 13).

### 16.12 Arbitrages nécessaires avant B2
1. **Mort subite :** A (recommandée), B ou sans.
2. **Exclusion pour inactivité :** 3 expirations cumulées (recommandée) ou règle actuelle de C9.
3. **Protections économiques :** B + O4r à ×0,1 (recommandé) ou ×0,25 (laisse la table de 4 complices au-dessus de 6 500 bruts).
4. **Victoires réduites par O4r :** neutres pour les missions, le bonus du jour et les séries (recommandé) ?
5. **Joker de défi :** option, plutôt à 3 joueurs, ou pas de joker.
6. **Indicateurs experts :** habileté avec H5s, résistance avec H6 (parties 6 à 10), seuils inchangés ?
7. **Grille :** 150/340/600 (recommandée) ou 120/300/600.
8. **Identifiant de partie écrit dans le profil** (🔒 accord technique séparé, B3/B4).
9. **Résidus acceptés pour la V1 :** sièges entre experts identiques, poids de la main entre experts H5, entente à 3 joueurs.

**Ne pas commencer B2 avant ces arbitrages et l'accord explicite du propriétaire.** Les décisions ✅ ci-dessus restent à inscrire dans [[Décisions validées]] (numéros D-xx), sur le PC et avec son accord.

*Fin du document de transmission.*