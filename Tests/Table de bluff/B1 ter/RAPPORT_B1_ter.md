# Vérification approfondie et correction des simulations avant B2

> GRAND CASINO · Table de bluff · Étude B1 ter · 17 décembre 2026

Ce rapport contrôle les décisions D-82 à D-99, corrige dans les simulations les deux défauts K-64 et K-65, rejoue une campagne complète dans la configuration de travail et dit ce qui reste à arbitrer. Tout est simulé hors du jeu, en Python. Rien n'a été fait dans Roblox Studio, rien n'a été programmé pour le jeu, et rien n'est validé par ce document.

Simulations hors du jeu · Aucune décision validée par ce rapport · Python 3.13.17 · 563 + 255 études · Tests K-65 : 45 sur 45 · Tests K-64 : 38 sur 38 · B1 et B1 bis conservés intacts

## L'essentiel en une page

Cette première section suffit pour décider. Les suivantes donnent les preuves, pour vous et pour une seconde vérification.

| Indicateur | Valeur | Lecture |
|---|---|---|
| Contrôles automatiques K-65 réussis | **45 / 45** | Plus aucun joueur éliminé n'agit pendant la finale |
| Contrôles automatiques K-64 réussis | **38 / 38** | Les récompenses partagées n'échappent plus à la protection |
| Études de B1 bis identiques après correction | **342 / 359** | Les 17 autres bougent d'au plus 0,28 point |
| Abus K-64 à 4 joueurs, Crédits bruts par heure | **10 800 → 2 430** | Avant puis après la correction (cible du protocole : 6 500) |
| Crédits bruts par heure encore accessibles à un groupe organisé, à 4 | **14 100** | Par une autre manœuvre : la cible n'est pas garantie |
| Habileté, indicateur d'origine (H5 contre H1) | **50,8 %** | Cible 62 à 75 % : zone de rejet |

> **En clair — Ce qu'il faut retenir**
>
> - **K-65 est corrigé et verrouillé.** Dans l'ancien moteur, quand un finaliste était absent pendant la mort subite, sa décision pouvait passer à un joueur déjà éliminé. Cela arrivait dans 0,65 à 4,65 % des parties à 3 ou 4 joueurs dès qu'un joueur avait une connexion instable. Désormais seuls les finalistes agissent.
> - **K-64 est corrigé et verrouillé.** Deux complices qui se partageaient la première place à chaque partie échappaient à la protection contre les ententes : 7 650 Crédits bruts par heure à 3 joueurs, 10 800 à 4. Une fois les partages traités comme des victoires : 1 530 et 2 430.
> - **Les anciens résultats tiennent.** 342 des 359 études de B1 bis sont identiques au chiffre près avec le moteur corrigé ; les 17 autres bougent d'au plus 0,28 point, toujours à l'intérieur de leur marge d'erreur.
> - **La cible de 6 500 Crédits bruts par heure n'est pas tenue par cette seule correction.** Un groupe organisé qui fait gagner un compte « juste sous le seuil » obtient encore 7 800, 11 220 et 14 100 Crédits bruts par heure à 2, 3 et 4 joueurs. Aucune règle fondée sur « qui bat qui » ne ferme cette porte sans punir les bons joueurs honnêtes. Seul un plafond par compte, propre à la table, tient la cible. C'est votre arbitrage principal.
> - **Le jeu récompense l'observation, pas une recette.** Aucun style fixe ne domine : c'est un « pierre-feuille-ciseaux ». L'expert de référence H5 ne bat un débutant prudent que 50,8 fois sur 100. Mais un joueur qui regarde ses adversaires gagne nettement : 59,9 % dès une seule partie, 69,6 % après cinq parties contre le même débutant.
> - **Cliquer au hasard n'est pas une bonne stratégie, mais ce n'est pas non plus une stratégie perdante contre des joueurs inattentifs.** Un joueur au hasard obtient 57,3 % en duel contre la population simulée. Il s'effondre dès qu'un adversaire s'en aperçoit : il ne lui reste que 25,5 % face à un joueur attentif, et 0,7 % face à « dire vrai et défier toujours ».
> - **Un débutant garde de vraies chances** : 43,7 à 48,4 % en duel, 14,0 à 17,4 % à quatre (part équitable : 25 %).
> - **Égalités et durées sont dans les cibles** avec la mort subite A : 7,6, 11,3 et 12,3 % d'égalités ; 108 secondes en moyenne à deux, 197 à quatre.
> - **Trois écarts restent ouverts** : l'équité des sièges à 4 joueurs (jusqu'à 2,99 points), la résistance à une paire de complices à 3 joueurs (44 % de la part équitable), et le retour du joueur mené (7,5 à 12,5 %).

**Les indicateurs du protocole, mesurés dans la configuration de travail**

*Seuils de la transmission C1 à C15 (§ 8.3), repris sans aucune modification. Lecture selon le § 8.4 : « dans la cible » ou « zone de rejet » seulement quand tout l'intervalle de confiance est du même côté.*

| Indicateur | Seuils du protocole | Mesure B1 ter | Lecture |
|---|---|---|---|
| Habileté, indicateur d'origine : H5 contre H1, en duel | cible 62 à 75 % ; rejet sous 58 % ou au-dessus de 80 % | 50,8 % ± 0,7 | ✖ zone de rejet |
| Habileté avec H5s contre H1, en duel (hypothèse de travail n° 6) | cible 62 à 75 % ; rejet sous 58 % ou au-dessus de 80 % | 66,5 % ± 0,6 | ✔ dans la cible |
| Adaptation : H6 contre H1, en duel, parties 6 à 10 | cible 62 à 75 % ; rejet sous 58 % ou au-dessus de 80 % | 69,6 % ± 0,6 | ✔ dans la cible |
| Équité des sièges : écart maximal entre joueurs identiques | cible ≤ 1,5 point ; rejet > 3 points | H5s : 0,58 / 1,55 / 2,99 ; H5 : 0,80 / 3,24 / 2,53 (2 / 3 / 4 joueurs, pire sens) | ○ indéterminé (intervalle à cheval) |
| Entente : part conservée par l'inconnu face à une paire, à 3 joueurs (mesure littérale) | cible ≥ 70 % ; rejet < 50 % | 44 % ± 1,1 (à joueurs égaux : 61 %) | ✖ zone de rejet |
| Poids de la main : excès de « même main gagnante » sur donnes en miroir | cible ≤ 5 points ; rejet > 10 points | au plus 1,69 point ± 0,42 (H5 identiques, 3 joueurs) | ✔ dans la cible |
| Égalités, mort subite A | ≤ 15 % excellent ; 15 à 20 acceptable ; > 25 à revoir | 7,6 / 11,3 / 12,3 % (2 / 3 / 4 joueurs) | ✔ dans la cible |
| Joueur au hasard (H0) contre H5, en duel | au plus 35 % | 29,4 % | ✔ dans la cible |
| Aucun profil pur à 55 % ou plus contre H5, en duel | moins de 55 % | P1 61,5 % ; P2 60,1 % ; P3 32,8 % ; P4 29,5 % | ✖ non respecté (P1 et P2) |
| Retour du mené après deux tours (indicateur secondaire) | 15 à 40 % | 12,5 / 9,6 / 7,5 % (2 / 3 / 4 joueurs) | ▲ sous la cible |
| Durée moyenne d'une partie, rythme typique | ≤ 2 min à deux ; ≤ 3 min 30 à quatre | 108 s à deux ; 197 s à quatre (95 % des parties sous 146 s et 245 s) | ✔ dans la cible |
| Économie : un abus ne rapporte pas plus de 1,25 fois le rendement légitime d'un expérimenté | rapport ≤ 1,25 | P1 : × 1,93 / 2,25 / 2,63 ; avec plafond de table (P6) : × 1,61 / 1,30 / 1,21 (2 / 3 / 4 joueurs) | ✖ non respecté |
| Économie : jamais plus de 6 500 Crédits bruts par heure et par compte | au plus 6 500 bruts | P1 : 7 800 / 11 220 / 14 100 ; avec plafond de table (P6) : 6 500 / 6 500 / 6 500 (2 / 3 / 4 joueurs) | ✖ non garanti sans plafond de table |
| Économie : le duel ne rapporte pas plus de 110 % des tables à 3 et 4 | au plus 110 % | de 59 à 106 % selon le niveau | ✔ respecté |


### Ce qui est testé, simulé, supposé ou non vérifié

| Nature | Ce que cela couvre | Fiabilité |
|---|---|---|
| **Testé automatiquement** | Les 45 contrôles de la finale (K-65) et les 38 contrôles économiques (K-64) : chaque cas demandé est rejoué à chaque lancement du script | Preuve directe, sur le moteur de simulation seulement |
| **Mesuré en simulation** | Parts de victoire, égalités, sièges, ententes, effets des protections : des joueurs simulés jouent des dizaines de milliers de parties | Solide pour comparer deux règles ; dépend des profils de joueurs simulés |
| **Hypothèse de modèle** | Les temps de réflexion (donc les durées et les Crédits par heure), la composition de la population de joueurs, le barème d'XP de participation | Repris de B1 bis sans changement ; jamais chronométré avec de vrais joueurs |
| **Non vérifié** | Le comportement de vrais joueurs, le plaisir de jeu, la compréhension des règles, le réseau réel, tout ce qui touche Roblox Studio | À établir par des essais réels, à partir de B4 |

> **Point d'attention — Aucune validation**
>
> Les neuf points de la configuration de travail restent des hypothèses. Les recommandations de ce rapport sont des recommandations. Aucune n'a été inscrite dans les décisions validées.

## Ce qui demande votre arbitrage

Dix points, classés du plus lourd au plus léger. Pour chacun : le constat chiffré, les options, et une recommandation qui n'engage que moi.

### A. La cible de 6 500 Crédits : repère d'équilibrage ou plafond réel ?

> **Mesuré en simulation — Constat**
>
> La cible de 6 500 est une valeur du protocole, exprimée en Crédits **bruts** par heure et par compte. Aucun code ne l'applique aujourd'hui. Le plafond de l'Économie V2 est autre chose : 9 000 Crédits **versés** sur 60 minutes glissantes, appliqué par le serveur à tout le casino.
>
> Avec la protection corrigée (P1), un groupe organisé obtient encore 7 800 / 11 220 / 14 100 Crédits bruts par heure (2 / 3 / 4 joueurs), soit 6 900 / 8 305 / 9 000 versés. Un plafond propre à la table (P6) ramène tout le monde à 6 500 bruts, soit 6 250 versés.
>
> Mais un très bon joueur honnête et rapide dépasse déjà la cible sans tricher : 6 526 Crédits bruts par heure à 3 joueurs et 7 354 à 4 pour un expert qui s'est adapté à sa table. Avec le plafond de table, il tombe à 6 104 et 6 320.

> **Votre arbitrage — Options**
>
> - **Option 1 — Pas de plafond de table.** La cible reste un repère. Le plafond de 9 000 versés de l'Économie V2 est le seul garde-fou absolu : aucun compte ne reçoit davantage, quelle que soit la manœuvre.
> - **Option 2 — Plafond de table strict à 6 500 bruts par heure et par compte.** La cible devient une règle. Coût : un très bon joueur honnête perd jusqu'à 25,5 % de ses gains de la première heure à la table la plus favorable.
> - **Option 3 — Plafond de table souple** (au-delà de 6 500, gains payés 10 %). Intermédiaire : 6 630 / 6 972 / 7 260 bruts pour un groupe organisé.
>
> Recommandation (non validée) : l'option 2 ou 3 si vous tenez à la cible, car aucune autre mesure ne la garantit. À défaut, dire clairement que 6 500 est un repère et que la limite réelle est celle de l'Économie V2. Dans les deux cas, cela relève de B7 (économie) et demande une autorisation séparée.

### B. L'exclusion pour inactivité : la règle inscrite en D-90 ou l'hypothèse de travail ?

> **Mesuré en simulation — Constat**
>
> D-90 inscrit « 2 expirations consécutives ou 3 cumulées : exclusion ». L'hypothèse de travail n° 2 est « 3 expirations cumulées, avec avertissements ». Un joueur honnête dont la connexion lui fait manquer 10 % de ses décisions est exclu de 2,0 % des parties avec 3 cumulées, contre 5,4 % avec la règle inscrite. À 20 % : 12,8 % contre 21,0 %.
>
> Laisser expirer exprès n'est pas rentable avec 3 cumulées : un joueur qui laisse filer ses deux premières décisions obtient 52,0 / 36,4 / 27,8 % de victoires, contre 54,3 / 44,2 / 36,7 % s'il joue normalement.

> **Votre arbitrage — Options**
>
> - **Garder D-90** tel qu'inscrit.
> - **Modifier D-90** : exclusion à 3 expirations cumulées seulement, avertissement dès la première.
>
> Recommandation (non validée) : modifier D-90. La règle à 3 cumulées exclut nettement moins de joueurs honnêtes (0,3 % contre 1,5 % pour 5 % de décisions manquées) et ne crée pas d'abus rentable. La question Q-13 (compteur commun aux annonces et aux décisions) reste ouverte : les deux règles ont été simulées avec un compteur commun, un compteur séparé n'a pas été simulé.

### C. Comment mesurer l'habileté (arbitrage 6, D-98)

> **Mesuré en simulation — Constat**
>
> L'indicateur d'origine (H5 contre H1 en duel) donne 50,8 % ± 0,7 : zone de rejet. Avec H5s, il donne 66,5 % : dans la cible. Mais H5s perd contre un joueur au hasard (26,0 %) et contre un joueur qui bluffe toujours (15,8 %). Changer d'instrument de mesure produit donc le même effet que déplacer un seuil.

> **Votre arbitrage — Options**
>
> - **Remplacer H5 par H5s** comme mesure officielle (hypothèse de travail n° 6).
> - **Garder l'indicateur d'origine visible et lui ajouter une mesure d'adaptation** : un joueur attentif contre un débutant prudent et contre un joueur au hasard, sur une partie puis sur une série.
>
> Recommandation (non validée) : la seconde. Le résultat honnête est que le jeu ne récompense pas une recette fixe, mais récompense fortement l'attention : 59,9 % en une partie, 69,6 % après cinq parties contre un débutant ; 74,5 % puis 97,6 % contre un joueur au hasard. C'est conforme à « facile à comprendre, difficile à maîtriser », mais ce n'est pas ce que mesurait le seuil d'origine.

### D. Un finaliste absent pendant la mort subite (D-93, K-65)

> **Mesuré en simulation — Constat**
>
> Une fois K-65 corrigé, plus aucun éliminé n'intervient. Reste le cas du finaliste lui-même absent : sur 38 968 finales simulées avec un finaliste absent au moins une fois, le joueur présent gagne dans 32 % des cas, la récompense est partagée dans 56 %, et **l'absent gagne encore dans 11 %** des cas.
>
> J'ai dû retenir une lecture pour le « dernier finaliste encore présent » : il ne gagne que s'il est **strictement en tête** de la mort subite ; sinon il reçoit sa part de partage et le reste n'est pas versé. Cette lecture applique « un joueur qui ne fait que posséder un point ne gagne jamais automatiquement » (D-93). Elle n'est écrite nulle part mot pour mot.

> **Votre arbitrage — Options**
>
> - Confirmer ou corriger la lecture « avance stricte, sinon part de partage ».
> - Pour le finaliste absent : garder la décision par défaut « croire » (simulé ici) ; ou suspendre la finale le temps de la reconnexion prévue par D-93 ; ou déclarer forfait l'absent en finale.
>
> Recommandation (non validée) : confirmer la lecture stricte, et suspendre la finale pendant le délai de reconnexion de D-93 plutôt que de la jouer sans lui. La suspension n'a pas été simulée : en duel, les chiffres ci-dessus décrivent donc le cas le moins favorable.

### E. La série personnelle peut-elle donner une récompense ? (D-88)

> **Mesuré en simulation — Constat**
>
> D-88 dit que la série personnelle « progresse même contre les mêmes adversaires ». Un compte nourri par des complices atteint ainsi 59 victoires de suite en une heure en duel (45 à trois, 36 à quatre), alors que ses Crédits tombent à 1 560 par heure. Si l'on ne compte que les victoires payées plein tarif (hypothèse de travail n° 4), la série s'arrête à 5.

> **Votre arbitrage — Question**
>
> La série personnelle reste-t-elle un simple affichage, sans titre, classement, mission ni récompense ? D-88 réserve déjà les missions de série à la série globale ; il reste à dire que rien d'autre ne s'appuiera sur la série personnelle.
>
> Recommandation (non validée) : oui, affichage seulement. Sinon elle devient le moyen le plus simple de fabriquer un record.

### F. Les faux positifs de la protection contre les ententes

> **Mesuré en simulation — Constat**
>
> La protection O4r réduit à 10 % les gains d'un compte qui a déjà battu 6 fois le même adversaire dans l'heure en gagnant au moins 90 % de leurs parties. Pour les joueurs honnêtes ordinaires, le coût est faible : au plus 0,3 % pour deux amis en duel, 2,9 % pour des habitués d'un serveur peu peuplé, 5,2 % pour un joueur expérimenté face à un débutant.
>
> Mais un joueur qui écrase honnêtement un adversaire très faible est traité comme un tricheur : face à un adversaire qui joue au hasard pendant toute une heure, un expert adapté perd 72 % de ses gains la première heure et 89 % ensuite. Ce défaut existait déjà dans B1 bis ; la correction de K-64 ne l'aggrave pas.

> **Votre arbitrage — Question**
>
> Acceptez-vous ce cas limite ? Le jeu ne peut pas distinguer « je bats toujours ce joueur parce qu'il joue très mal » de « ce compte me laisse gagner ». Les protections plus strictes coûtent davantage aux honnêtes : jusqu'à 23 % pour P2 et 25 % pour P3 la première heure, jusqu'à 81 % pour P4 en régime établi.
>
> Recommandation (non validée) : accepter, à condition d'afficher au joueur un message neutre quand une récompense est réduite (« gains réduits contre le même adversaire, changez de table »). Le multiplicateur de 0,1 peut rester une valeur de travail jusqu'à B7.

### G. L'équité des sièges à 3 et 4 joueurs (arbitrage 9, D-97)

> **Mesuré en simulation — Constat**
>
> Entre joueurs identiques, l'écart à la part équitable atteint 2,99 points ± 0,37 à 4 joueurs (H5s) et 3,24 points à 3 joueurs dans un des deux sens de rotation (H5). La cible est 1,5 point, le rejet au-delà de 3. Dans la population de référence l'écart est faible (0,47 point au plus). Comme le siège de départ change à chaque partie, l'avantage tourne : sur une série de parties à la même table, il se compense.

> **Votre arbitrage — Options**
>
> - **Tolérer** pour le prototype, en gardant la mesure ouverte (choix de travail actuel).
> - **Chercher une autre rotation** en B2, par exemple en changeant le rôle du dernier annonceur.
>
> Recommandation (non validée) : tolérer, mais l'écrire comme un écart connu, pas comme un point acquis.

### H. Relire D-82 à D-98 (Q-14) et préciser le statut de D-86

> **Mesuré en simulation — Constat**
>
> Ces décisions ont été inscrites d'après la transmission du Mac, pas d'après vos mots. Leur contrôle un par un ne montre aucune contradiction avec les simulations, mais quatre d'entre elles portent une réserve : D-86 (le choix C5 est « provisoire » dans son ensemble, et ses principes T1 à T6 portent une marque « ✅ principe » que la légende de la transmission ne définit pas), D-88 (voir E), D-90 (voir B) et D-93 (voir D).

> **Votre arbitrage — Question**
>
> Confirmez-vous D-82 à D-98 telles qu'inscrites, sous réserve des points B, D et E ? Et les principes T1 à T6 de D-86 sont-ils définitifs ?

### I. Où sont gardés les compteurs des protections (🔒 stockage)

> **Mesuré en simulation — Constat**
>
> Si les compteurs suivent le joueur d'un serveur à l'autre, changer de serveur ne sert à rien : 1 425 Crédits bruts par heure en duel pour un nourrissage, 4 680 à quatre. S'ils restent dans la mémoire du serveur, changer de serveur toutes les cinq parties annule toute la protection : 7 500 et 19 800. Changer de complices toutes les cinq parties contourne aussi toutes les règles « qui bat qui » (19 800 à quatre) ; seul le plafond de table résiste (6 500).

> **Votre arbitrage — Question**
>
> Rien à décider maintenant : c'est une réalisation technique soumise à votre autorisation séparée. À retenir pour B3 : les compteurs des protections doivent avoir la même durabilité que l'identifiant unique de partie.

### J. Le joker de défi à 3 joueurs (arbitrage 5)

> **Mesuré en simulation — Constat**
>
> Le joker sert surtout contre une paire de complices : la part du joueur honnête passe de 14,8 à 17,5 % (de 44 à 53 % de sa part équitable). Ailleurs son effet est négligeable : il est joué 0,02 à 0,05 fois par partie par les joueurs simulés, sans effet mesurable sur les égalités ni sur les durées.

> **Votre arbitrage — Options**
>
> Le proposer en option à 3 joueurs (hypothèse de travail de cette étude), le garder en maquette seulement et désactivé par défaut (votre choix de travail précédent, non validé), ou l'abandonner pour garder des règles plus courtes.
>
> Recommandation (non validée) : en maquette seulement, désactivé par défaut, et seulement s'il s'explique en une phrase à la table. Son intérêt réel dépend de vrais joueurs, pas des profils simulés.

## Vérification des décisions D-82 à D-99

Chaque décision a été relue dans la note « Décisions validées » et comparée à la transmission C1 à C15, au rapport B1 bis et aux nouvelles mesures. « Cohérente » veut dire : aucune contradiction trouvée. Cela ne remplace pas votre relecture (Q-14).

| Décision | Objet | Contrôle | Lecture |
|---|---|---|---|
| D-82 | Moteur indépendant `TablesCroupier` | Confirme l'option B de D-81, validée par vous sur le PC. Aucun lien avec les simulations | ✔ cohérente |
| D-83 | Salon des cartes du 2e étage | Emplacement inscrit ; nombre de tables et placement restent ouverts (N5). Déplacements soumis à autorisation | ✔ cohérente |
| D-84 | Entraînement contre Victoria, sans récompense | Confirmée par votre message du 17/12/2026 | ✔ confirmée par vous |
| D-85 | Paquet de 32 cartes | Le complément « 24 cartes et mains échangées écartés » vient du rapport B1 bis, pas d'une phrase de vous | ✔ cohérente, complément à confirmer |
| D-86 | Cadre des récompenses | C5 est « provisoire » dans son ensemble ; seuls les éléments marqués ✅ sont inscrits. Les principes T1 à T6 portent « ✅ principe », marque absente de la légende. L'identifiant de partie y figure déjà | ▲ statut à préciser (point H) |
| D-87 | Égalités : deux critères puis partage | Le moteur applique bien score total, puis bluffs démasqués, puis partage d'une seule récompense. La mort subite n'est pas inscrite (arbitrage 1) | ✔ cohérente |
| D-88 | Séries et statistiques | La série personnelle progresse contre les mêmes adversaires : 59 victoires de suite en une heure par nourrissage | ▲ à préciser (point E) |
| D-89 | Affichage des points, révélation finale | Sans lien direct avec les simulations. Conséquence mesurée : peu d'information en une partie (1,5 carte révélée par adversaire en duel) | ✔ cohérente |
| D-90 | Chronomètre et inactivité | Inscrit « 2 consécutives ou 3 cumulées » ; l'hypothèse de travail est « 3 cumulées ». Compteur commun signalé provisoire (Q-13) | ▲ écart avec l'hypothèse de travail (point B) |
| D-91 | Totem et guidage | Sans lien avec les simulations | ✔ cohérente |
| D-92 | Maîtres de jeu, Victoria | Sans lien avec les simulations | ✔ cohérente |
| D-93 | Déconnexions | « Un joueur qui ne fait que posséder un point ne gagne jamais automatiquement » : appliqué par la correction K-65 avec une lecture stricte. Le finaliste absent gagne encore 11 % des finales concernées | ▲ lecture à confirmer (point D) |
| D-94 | Hasard et conformité | La mort subite se joue, elle ne tire rien au sort. Les réductions de récompense suivent des règles fixes. Aucune mise dans aucun scénario simulé | ✔ cohérente |
| D-95 | Apprentissage | « Aucune probabilité » dans les conseils en partie. Or le savoir-faire qui compte le plus est de défier au bon moment : le tutoriel devra l'enseigner sans chiffres | ✔ cohérente, point d'attention |
| D-96 | Huit valeurs libres | Confirmée par votre message du 17/12/2026 | ✔ confirmée par vous |
| D-97 | Règles et décideur tournant | Règles simulées conformes. Écart de sièges mesuré jusqu'à 2,99 points à 4 joueurs. Mort subite non inscrite | ▲ écart mesuré (point G) |
| D-98 | Méthode de simulation | Seuils conservés : aucun n'a été modifié dans B1 ter. H5 conservé. « Mesurer l'habileté avec H5s » n'est pas inscrit (arbitrage 6) | ✔ cohérente (point C) |
| D-99 | Reprise sur le PC | Vos messages, cités mot pour mot. Dernier commit vérifié sur GitHub avant l'étude, dépôt propre | ✔ vérifiée |

### Q-13 : le compteur d'inactivité commun

La transmission dit « principe validé », le rapport B1 bis dit « provisoire ». B1 ter n'apporte pas de preuve nouvelle : toutes les simulations utilisent un compteur commun aux annonces et aux décisions, et aucune ne compare un compteur séparé. Le point reste ouvert et se règle en même temps que le point B.

### Q-14 : la fidélité des décisions D-82 à D-98

Aucune contradiction n'a été trouvée entre ces décisions et les mesures. Trois d'entre elles sont définitives sans réserve parce que vous les avez confirmées vous-même (D-84, D-96, et l'accès aux étages rappelé en D-83). Les autres reposent sur la transmission. Les quatre réserves sont listées au point H. Aucune recommandation n'a été transformée en décision.

## Correction de K-65 : la finale réservée aux finalistes

Règle visée : aucun joueur éliminé ne doit pouvoir influencer la finale.

### Le défaut

La mort subite oppose les seuls ex æquo. Dans l'ancien moteur, quand le finaliste qui devait décider était absent ou laissait expirer son temps, la décision était transmise « au joueur suivant » sans vérifier que ce joueur était lui-même finaliste. Un joueur éliminé pouvait alors défier et faire basculer la finale. Le défaut est reproduit sur l'ancien moteur avec une graine précise (graine 12), puis sur 2 000 parties tirées au hasard : 53 parties où un éliminé est sollicité.

### La correction

- Pendant la mort subite, un décideur absent, parti ou silencieux ne peut être remplacé que par **un autre finaliste**.
- S'il n'y a aucun autre finaliste disponible, la décision par défaut de la configuration de travail s'applique (« croire ») ; si plus personne ne peut juger, le coup est annulé et le tour s'arrête.
- Le joker de défi n'est jamais proposé à un joueur éliminé.
- Un joueur éliminé qui revient reste spectateur.
- Le dernier finaliste encore présent ne gagne que s'il est strictement en tête ; sinon il reçoit sa part de partage (lecture à confirmer, point D).

### Les sept cas demandés

| Cas demandé | Comportement du moteur corrigé | Preuve |
|---|---|---|
| Déconnexion d'un finaliste | À deux finalistes : décision par défaut « croire ». À trois : un autre finaliste décide. Absent à sa propre annonce : ni carte, ni point, pas d'exclusion | 5 contrôles, dont 2 qui montrent le défaut sur l'ancien moteur |
| Exclusion pour inactivité | Le finaliste restant gagne s'il est strictement en tête ; sinon il reçoit sa part. Vrai aussi avec la règle « 2 consécutives ou 3 cumulées » | 5 contrôles |
| Retour d'un joueur | Un finaliste qui revient reprend sa place. Un éliminé qui revient reste spectateur | 2 contrôles |
| Dernier finaliste encore présent | Victoire seulement avec une avance stricte ; sinon sa part, le reste n'est pas versé | 5 contrôles (départs définitifs) |
| Expirations simultanées | Sous le seuil d'exclusion : partage à égalité. Deux finalistes exclus en même temps : le dernier reçoit sa part ou gagne selon son avance | 5 contrôles |
| Égalité persistante | Mort subite A : un tour, puis partage. Mort subite B : deux tours, puis partage. Jamais de prolongement | 8 contrôles (2, 3 et 4 finalistes) |
| Absence de décideur admissible | Le tour s'arrête, le coup est annulé, aucun éliminé ne juge | 2 contrôles |

S'y ajoutent : le joker, le mode « transmission », les invariants sur 2 000 parties aléatoires (0 violation), cinq contrôles de non-régression et un contrôle de reproductibilité. Le détail ligne par ligne est en fin de rapport.

**K-65 : parties où un joueur éliminé prenait une décision pendant la finale**

*Mêmes parties jouées avec l'ancien moteur et avec le moteur corrigé (40 000 parties par cas, configuration de travail). En duel le défaut est impossible : les deux joueurs sont toujours finalistes.*

*Vue : 3 joueurs*

| Cas | Ancien moteur (% des parties) | Moteur corrigé (% des parties) |
|---|---:|---:|
| Un joueur instable 5 % | 0,77 | 0,00 |
| Un joueur instable 10 % | 1,49 | 0,00 |
| Un joueur instable 20 % | 2,61 | 0,00 |
| Tous instables 10 % | 4,22 | 0,00 |
| Un joueur lent 10 % | 0,00 | 0,00 |
| Un joueur lent 20 % | 0,00 | 0,00 |
| Table variée, un instable 10 % | 1,27 | 0,00 |
| Table sans gêne | 0,00 | 0,00 |

*Vue : 4 joueurs*

| Cas | Ancien moteur (% des parties) | Moteur corrigé (% des parties) |
|---|---:|---:|
| Un joueur instable 5 % | 0,65 | 0,00 |
| Un joueur instable 10 % | 1,24 | 0,00 |
| Un joueur instable 20 % | 2,19 | 0,00 |
| Tous instables 10 % | 4,65 | 0,00 |
| Un joueur lent 10 % | 0,00 | 0,00 |
| Un joueur lent 20 % | 0,00 | 0,00 |
| Table variée, un instable 10 % | 0,91 | 0,00 |
| Table sans gêne | 0,00 | 0,00 |


**K-65 : détail par cas, ancien moteur contre moteur corrigé**

*« Finaliste absent » : morts subites où un finaliste était absent (déconnexion simulée) pour au moins un coup, et leur issue avec le moteur corrigé.*

| Table | Cas | Mort subite (% des parties) | Défaut, ancien moteur (% des parties) | Défaut (% des morts subites) | Issues modifiées (% des parties) | Finales avec un finaliste absent | Le présent gagne (%) | Partage (%) | L'absent gagne (%) |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 2 joueurs | un joueur instable 5 % | 28,5 | 0,00 | 0,00 | 0,000 | 1 120 | 30,9 | 55,6 | 13,5 |
| 2 joueurs | un joueur instable 10 % | 28,4 | 0,00 | 0,00 | 0,000 | 2 147 | 30,7 | 56,5 | 12,7 |
| 2 joueurs | un joueur instable 20 % | 27,8 | 0,00 | 0,00 | 0,000 | 3 874 | 30,2 | 58,0 | 11,8 |
| 2 joueurs | tous instables 10 % | 28,5 | 0,00 | 0,00 | 0,000 | 4 013 | 28,2 | 58,7 | 13,1 |
| 2 joueurs | un joueur lent 10 % | 28,1 | 0,00 | 0,00 | 0,013 | 0 | — | — | — |
| 2 joueurs | un joueur lent 20 % | 25,4 | 0,00 | 0,00 | 0,090 | 0 | — | — | — |
| 2 joueurs | table variée, un instable 10 % | 19,8 | 0,00 | 0,00 | 0,000 | 1 545 | 20,5 | 64,5 | 15,0 |
| 2 joueurs | table sans gêne | 20,3 | 0,00 | 0,00 | 0,000 | 0 | — | — | — |
| 3 joueurs | un joueur instable 5 % | 34,8 | 0,77 | 2,22 | 0,060 | 1 033 | 32,7 | 55,9 | 11,4 |
| 3 joueurs | un joueur instable 10 % | 35,1 | 1,49 | 4,25 | 0,125 | 1 982 | 33,7 | 55,0 | 11,3 |
| 3 joueurs | un joueur instable 20 % | 35,2 | 2,61 | 7,43 | 0,220 | 3 458 | 35,6 | 54,6 | 9,8 |
| 3 joueurs | tous instables 10 % | 35,5 | 4,22 | 11,87 | 1,317 | 5 520 | 32,1 | 56,5 | 11,4 |
| 3 joueurs | un joueur lent 10 % | 35,3 | 0,00 | 0,00 | 0,010 | 0 | — | — | — |
| 3 joueurs | un joueur lent 20 % | 35,1 | 0,00 | 0,00 | 0,062 | 0 | — | — | — |
| 3 joueurs | table variée, un instable 10 % | 26,5 | 1,27 | 4,78 | 0,325 | 1 402 | 33,5 | 53,9 | 12,6 |
| 3 joueurs | table sans gêne | 27,0 | 0,00 | 0,00 | 0,000 | 0 | — | — | — |
| 4 joueurs | un joueur instable 5 % | 38,5 | 0,65 | 1,68 | 0,052 | 903 | 34,1 | 55,6 | 10,3 |
| 4 joueurs | un joueur instable 10 % | 38,3 | 1,24 | 3,24 | 0,117 | 1 702 | 35,9 | 53,7 | 10,4 |
| 4 joueurs | un joueur instable 20 % | 38,2 | 2,19 | 5,73 | 0,182 | 2 954 | 36,9 | 54,6 | 8,5 |
| 4 joueurs | tous instables 10 % | 38,0 | 4,65 | 12,24 | 1,272 | 6 307 | 34,0 | 55,5 | 10,6 |
| 4 joueurs | un joueur lent 10 % | 38,6 | 0,00 | 0,00 | 0,003 | 0 | — | — | — |
| 4 joueurs | un joueur lent 20 % | 38,7 | 0,00 | 0,00 | 0,025 | 0 | — | — | — |
| 4 joueurs | table variée, un instable 10 % | 28,0 | 0,91 | 3,24 | 0,247 | 1 008 | 39,7 | 49,6 | 10,7 |
| 4 joueurs | table sans gêne | 27,7 | 0,00 | 0,00 | 0,000 | 0 | — | — | — |


> **Mesuré en simulation — Lecture**
>
> En duel le défaut ne pouvait pas se produire. À 3 et 4 joueurs, il touchait 0,65 à 4,65 % des parties dès qu'un joueur était instable, soit 1,7 à 12,2 % des morts subites. La correction change l'issue d'au plus 1,32 % des parties. Avec des joueurs seulement lents (sans déconnexion), aucun éliminé n'était sollicité ; seule la règle du dernier finaliste change quelques issues (au plus 0,09 % des parties).

### Effet sur les anciens résultats

**Anciens résultats de B1 bis rejoués avec le moteur corrigé : les 17 études modifiées sur 359**

*Plus grand écart, en points de pourcentage, entre la valeur historique et la valeur rejouée d'un même indicateur. Aucun indicateur ne sort de l'intervalle de confiance historique.*

| Étude de B1 bis | Écart maximal (pt) |
|---|---:|
| Joueur lent : 20 % des décisions, 2 joueurs | 0,285 |
| Joueur instable (absences) : 20 % des décisions, 4 joueurs | 0,128 |
| Joueur lent : 20 % des décisions, 3 joueurs | 0,118 |
| Joueur lent : 10 % des décisions, 2 joueurs | 0,092 |
| Joueur instable (absences) : 20 % des décisions, 3 joueurs | 0,083 |
| Joueur instable (absences) : 10 % des décisions, 4 joueurs | 0,083 |
| Joueur lent : 20 % des décisions, 4 joueurs | 0,054 |
| Joueur instable (absences) : 5 % des décisions, 4 joueurs | 0,052 |
| Joueur instable (absences) : 10 % des décisions, 3 joueurs | 0,039 |
| Joueur instable (absences) : 2 % des décisions, 4 joueurs | 0,037 |
| Joueur lent : 10 % des décisions, 3 joueurs | 0,033 |
| Joueur instable (absences) : 5 % des décisions, 3 joueurs | 0,027 |
| Joueur lent : 10 % des décisions, 4 joueurs | 0,021 |
| Joueur instable (absences) : 2 % des décisions, 3 joueurs | 0,020 |
| Joueur lent : 5 % des décisions, 2 joueurs | 0,018 |
| Joueur lent : 5 % des décisions, 3 joueurs | 0,010 |
| Joueur lent : 5 % des décisions, 4 joueurs | 0,006 |


Les 359 études rejouables de B1 bis ont été relancées avec le moteur corrigé : 342 sont identiques au chiffre près, 17 changent. Sur 11 260 indicateurs comparés, 565 diffèrent ; le plus grand écart est de 0,28 point et aucun ne sort de l'intervalle de confiance historique (0). Les études modifiées sont toutes des études de connexion lente ou instable, là où la finale pouvait être perturbée. Deux fichiers économiques de B1 bis ne sont pas rejouables tels quels ; ils sont traités par la comparaison « avant et après » de la section économie.

> **Point d'attention — Limites de la correction**
>
> - Elle porte sur le moteur de **simulation**. Le futur moteur du jeu (B4) devra reprendre les mêmes contrôles.
> - La suspension de 30 secondes prévue par D-93 quand il ne reste qu'un joueur connecté n'est pas simulée.
> - Un finaliste absent peut encore gagner (13 % des finales concernées en duel, 11 % à 3 et 4 joueurs) : c'est le point D.

## Correction de K-64 : les récompenses partagées

Objectif : limiter les abus sans pénaliser excessivement les joueurs honnêtes.

### Le défaut

La protection contre les ententes de B1 bis (appelée O4r) comptait les **victoires** d'un compte contre un même adversaire. Une première place **partagée** n'était pas une victoire : elle échappait au compteur. Deux complices pouvaient donc finir ex æquo à chaque partie pendant qu'un troisième compte perdait, et toucher chacun la moitié de la récompense sans jamais être freinés.

> **En clair — 6 500 et 9 000 : deux chiffres différents**
>
> - **6 500** est une cible du protocole de simulation : « jamais plus de 6 500 Crédits **bruts** par heure et par compte » à la table de bluff. C'est un repère d'équilibrage. Rien ne l'applique dans le jeu.
> - **9 000** est le plafond de l'Économie V2 : au plus 9 000 Crédits **versés** par compte sur 60 minutes glissantes, tous jeux confondus. Le serveur l'applique. Il n'est pas modifié.
> - Entre les deux, l'Économie V2 réduit déjà les gains : 100 % jusqu'à 6 000 bruts, 50 % jusqu'à 10 000, 25 % jusqu'à 15 000. Ainsi 6 500 bruts donnent 6 250 versés, et il faut 14 000 bruts pour atteindre 9 000 versés.

### Les solutions comparées

| Nom | Principe | Réglage simulé |
|---|---|---|
| B seule | Protection de rythme seulement : une partie plus courte que le seuil est payée au prorata de sa durée | Seuils de B1 bis : 50 / 68 / 87 s |
| P0 | B et O4r de B1 bis : **témoin « avant »**, les partages lui échappent | 6 victoires ; 90 % ; gains × 0,1 |
| P1 | O4r étendu : un partage compte comme une victoire de chaque bénéficiaire contre chaque joueur qui ne reçoit rien | 6 ; 90 % ; × 0,1 |
| P2 | P1 plus strict | 5 ; 85 % ; × 0,1 |
| P3 | P1 progressif, sans effet de seuil | réduction linéaire de 75 à 90 % |
| P4 | Avance nette plafonnée contre un même adversaire | 1 500 Crédits d'avance par heure, puis × 0,1 |
| P5 | P1 et plafond de table souple | 6 500 bruts par heure, puis × 0,1 |
| P6 | P1 et plafond de table strict | 6 500 bruts par heure, puis 0 |
| P7 | P3 et plafond de table strict | — |

Tous les compteurs portent sur 60 minutes glissantes. En duel, un partage n'a aucun perdant : il n'est jamais réduit.

### Avant et après sur les abus nommés

**K-64 avant et après : les abus nommés, compte le mieux payé**

*Crédits bruts par heure. P0 = protection de B1 bis (les partages lui échappaient) ; P1 = partages traités comme des victoires ; P6 = P1 et plafond de table.*

*Vue : 2 joueurs*

| Manœuvre | Avant (P0) (Crédits) | Après (P1) (Crédits) | Après, avec plafond de table (P6) (Crédits) |
|---|---:|---:|---:|
| Nourrissage à sens unique : le compte principal gagne tout | 1 560 | 1 560 | 1 560 |
| Entente « équitable » : chacun gagne à tour de rôle | 4 500 | 4 500 | 4 500 |
| Égalité perpétuelle entre tous les joueurs | 4 425 | 4 425 | 4 425 |
| Nourrissage juste sous 90 % : le principal gagne 8 parties sur 9 contre chaque complice | 7 800 | 7 800 | 6 500 |
| Nourrissage à 80 % contre chaque complice | 7 050 | 7 050 | 6 500 |
| Alternance : une victoire du principal, une égalité du principal avec un complice | 3 300 | 3 300 | 3 300 |

Repères : Cible du protocole (Crédits bruts) = 6 500 Crédits.

*Vue : 3 joueurs*

| Manœuvre | Avant (P0) (Crédits) | Après (P1) (Crédits) | Après, avec plafond de table (P6) (Crédits) |
|---|---:|---:|---:|
| Nourrissage à sens unique : le compte principal gagne tout | 3 060 | 3 060 | 3 060 |
| Entente « équitable » : chacun gagne à tour de rôle | 5 100 | 5 100 | 5 100 |
| Égalité perpétuelle entre tous les joueurs | 5 085 | 5 085 | 5 085 |
| Nourrissage juste sous 90 % : le principal gagne 8 parties sur 9 contre chaque complice | 10 710 | 10 710 | 6 500 |
| Nourrissage à 80 % contre chaque complice | 10 200 | 10 200 | 6 500 |
| Alternance : une victoire du principal, une égalité du principal avec un complice | 6 052 | 2 686 | 2 686 |
| K-64 : égalité perpétuelle entre deux comptes, les autres perdent toujours | 7 650 | 1 530 | 1 530 |
| Deux comptes principaux gagnent à tour de rôle, les autres perdent toujours | 5 066 | 5 066 | 5 066 |
| Alternance : une victoire du principal, une égalité générale | 4 798 | 4 798 | 4 798 |

Repères : Cible du protocole (Crédits bruts) = 6 500 Crédits.

*Vue : 4 joueurs*

| Manœuvre | Avant (P0) (Crédits) | Après (P1) (Crédits) | Après, avec plafond de table (P6) (Crédits) |
|---|---:|---:|---:|
| Nourrissage à sens unique : le compte principal gagne tout | 4 860 | 4 860 | 4 860 |
| Entente « équitable » : chacun gagne à tour de rôle | 5 400 | 5 400 | 5 400 |
| Égalité perpétuelle entre tous les joueurs | 5 400 | 5 400 | 5 400 |
| Nourrissage juste sous 90 % : le principal gagne 8 parties sur 9 contre chaque complice | 13 440 | 13 440 | 6 500 |
| Nourrissage à 80 % contre chaque complice | 12 000 | 12 000 | 6 500 |
| Alternance : une victoire du principal, une égalité du principal avec un complice | 9 180 | 4 050 | 4 050 |
| K-64 : égalité perpétuelle entre deux comptes, les autres perdent toujours | 10 800 | 2 430 | 2 430 |
| Deux comptes principaux gagnent à tour de rôle, les autres perdent toujours | 6 120 | 6 120 | 6 120 |
| Alternance : une victoire du principal, une égalité générale | 6 480 | 6 480 | 6 480 |
| Égalité perpétuelle entre trois comptes, le quatrième perd toujours | 7 200 | 1 620 | 1 620 |
| Trois comptes gagnent à tour de rôle, le quatrième perd toujours | 5 940 | 5 940 | 5 940 |

Repères : Cible du protocole (Crédits bruts) = 6 500 Crédits.


> **Mesuré en simulation — Lecture**
>
> - **Partage à deux (K-64)** : 7 650 → 1 530 Crédits bruts par heure à 3 joueurs, 10 800 → 2 430 à 4.
> - **Partage à trois, le quatrième perd toujours** : 7 200 → 1 620.
> - **Alternance volontaire d'une victoire et d'une égalité** : 6 052 → 2 686 à 3 joueurs, 9 180 → 4 050 à 4. En duel elle n'est pas un abus : 3 300.
> - **Nourrissage à sens unique** : déjà arrêté avant la correction (8 850 sans protection, 1 560 avec).
> - **Entente « chacun son tour »** et **égalité perpétuelle entre tous** : 4 500 / 5 100 / 5 400 et 4 425 / 5 085 / 5 400 par compte. Aucune protection ne les distingue d'une table honnête qui joue vite, et elles restent sous la cible.
> - **Taux de victoire maintenu sous le seuil** (8 victoires sur 9) : 7 800 / 10 710 / 13 440. **Cette manœuvre n'est pas arrêtée par P1.**

### Face à un adversaire qui cherche la meilleure manœuvre

**K-64 : ce que peut obtenir en une heure le compte le mieux payé d'un groupe organisé**

*Adversaire qui cherche la meilleure manœuvre contre chaque protection (394 manœuvres essayées par cas), parties au rythme le plus rapide non pénalisé, première heure.*

*Vue : 2 joueurs*

| Protection | Crédits bruts (Crédits) | Crédits versés après l'Économie V2 (Crédits) |
|---|---:|---:|
| B seule (sans protection contre les ententes) | 8 850 | 7 425 |
| P0 · B + O4r de B1 bis (défaut K-64) | 7 800 | 6 900 |
| P1 · O4r étendu aux partages | 7 800 | 6 900 |
| P2 · O4r plus strict (5 victoires ; 85 %) | 7 350 | 6 675 |
| P3 · O4r progressif (de 75 à 90 %) | 6 600 | 6 300 |
| P4 · avance nette plafonnée (1 500 Crédits) | 5 115 | 5 115 |
| P5 · P1 + plafond de table souple (6 500, puis 10 %) | 6 630 | 6 315 |
| P6 · P1 + plafond de table strict (6 500, puis 0) | 6 500 | 6 250 |
| P7 · P3 + plafond de table strict | 6 500 | 6 250 |

Repères : Cible du protocole (Crédits bruts) = 6 500 Crédits ; Plafond de l'Économie V2 (Crédits versés) = 9 000 Crédits.

*Vue : 3 joueurs*

| Protection | Crédits bruts (Crédits) | Crédits versés après l'Économie V2 (Crédits) |
|---|---:|---:|
| B seule (sans protection contre les ententes) | 15 300 | 9 000 |
| P0 · B + O4r de B1 bis (défaut K-64) | 11 220 | 8 305 |
| P1 · O4r étendu aux partages | 11 220 | 8 305 |
| P2 · O4r plus strict (5 victoires ; 85 %) | 10 234 | 8 058 |
| P3 · O4r progressif (de 75 à 90 %) | 9 183 | 7 592 |
| P4 · avance nette plafonnée (1 500 Crédits) | 7 083 | 6 542 |
| P5 · P1 + plafond de table souple (6 500, puis 10 %) | 6 972 | 6 486 |
| P6 · P1 + plafond de table strict (6 500, puis 0) | 6 500 | 6 250 |
| P7 · P3 + plafond de table strict | 6 500 | 6 250 |

Repères : Cible du protocole (Crédits bruts) = 6 500 Crédits ; Plafond de l'Économie V2 (Crédits versés) = 9 000 Crédits.

*Vue : 4 joueurs*

| Protection | Crédits bruts (Crédits) | Crédits versés après l'Économie V2 (Crédits) |
|---|---:|---:|
| B seule (sans protection contre les ententes) | 21 600 | 9 000 |
| P0 · B + O4r de B1 bis (défaut K-64) | 14 100 | 9 000 |
| P1 · O4r étendu aux partages | 14 100 | 9 000 |
| P2 · O4r plus strict (5 victoires ; 85 %) | 12 060 | 8 515 |
| P3 · O4r progressif (de 75 à 90 %) | 11 074 | 8 268 |
| P4 · avance nette plafonnée (1 500 Crédits) | 8 610 | 7 305 |
| P5 · P1 + plafond de table souple (6 500, puis 10 %) | 7 260 | 6 630 |
| P6 · P1 + plafond de table strict (6 500, puis 0) | 6 500 | 6 250 |
| P7 · P3 + plafond de table strict | 6 500 | 6 250 |

Repères : Cible du protocole (Crédits bruts) = 6 500 Crédits ; Plafond de l'Économie V2 (Crédits versés) = 9 000 Crédits.


Pour chaque protection, 394 manœuvres ont été essayées (qui gagne, à quelle fréquence, avec combien de partages) et la plus payante est retenue. C'est la mesure la plus sévère : elle suppose un groupe parfaitement organisé qui joue au rythme le plus rapide non pénalisé pendant une heure entière.

> **Mesuré en simulation — Lecture**
>
> - P1 fait exactement aussi bien que P0 contre cet adversaire (7 800 / 11 220 / 14 100) : la meilleure manœuvre n'est plus le partage, c'est de rester juste sous le seuil des 90 %.
> - Durcir le seuil (P2, P3) abaisse le maximum sans atteindre la cible à 3 et 4 joueurs : 10 234 et 9 183 à trois, 12 060 et 11 074 à quatre.
> - L'avance nette plafonnée (P4) fait mieux (5 115 / 7 083 / 8 610) mais coûte très cher aux bons joueurs honnêtes.
> - Seul un plafond de table tient la cible : 6 630 / 6 972 / 7 260 en version souple, 6 500 en version stricte.
> - Le critère « un abus ne rapporte pas plus de 1,25 fois le rendement légitime d'un joueur expérimenté » n'est pas atteint : × 1,93 / 2,25 / 2,63 avec P1, × 1,61 / 1,30 / 1,21 avec le plafond strict. En duel il ne l'est avec aucune des solutions.

### Ce que les protections coûtent aux joueurs honnêtes

**Ce que les protections coûtent aux joueurs honnêtes**

*Perte de Crédits bruts par heure du joueur suivi, en % de ce qu'il gagne avec la seule protection B. 0 = la protection ne le touche pas.*

*Vue : Première heure*

| Joueur honnête suivi | P0 | P1 | P2 | P3 | P4 | P5 | P6 |
|---|---:|---:|---:|---:|---:|---:|---:|
| Deux amis de même niveau (duel) — rythme typique | 0,1 | 0,1 | 0,6 | 0,7 | 0,2 | 0,1 | 0,1 |
| Deux amis de même niveau (duel) — rythme rapide | 0,3 | 0,3 | 0,7 | 0,9 | 1,9 | 0,3 | 0,3 |
| Deux amis de niveau moyen (duel) — rythme typique | 0,1 | 0,1 | 0,3 | 0,3 | 0,0 | 0,1 | 0,1 |
| Deux amis de niveau moyen (duel) — rythme rapide | 0,0 | 0,0 | 0,2 | 0,2 | 0,1 | 0,0 | 0,0 |
| Expérimenté contre un débutant (duel) — rythme typique | 5,2 | 5,2 | 11,7 | 14,9 | 15,9 | 5,2 | 5,2 |
| Expérimenté contre un débutant (duel) — rythme rapide | 3,1 | 3,1 | 7,9 | 11,1 | 30,9 | 3,1 | 3,1 |
| Expert qui s'est adapté contre un débutant (duel) — rythme typique | 5,2 | 5,2 | 11,6 | 15,2 | 21,1 | 5,2 | 5,2 |
| Expert qui s'est adapté contre un débutant (duel) — rythme rapide | 3,3 | 3,3 | 8,3 | 12,4 | 38,9 | 3,3 | 3,3 |
| Expert qui s'est adapté contre un joueur qui joue au hasard (duel, cas extrême) — rythme typique | 71,9 | 71,9 | 77,1 | 74,0 | 58,5 | 71,9 | 71,9 |
| Expert qui s'est adapté contre un joueur qui joue au hasard (duel, cas extrême) — rythme rapide | 77,2 | 77,2 | 80,9 | 79,0 | 68,6 | 77,2 | 77,2 |
| Expérimenté contre 2 débutants (3 joueurs) — rythme typique | 5,6 | 6,3 | 13,1 | 14,6 | 5,6 | 6,3 | 6,3 |
| Expérimenté contre 2 débutants (3 joueurs) — rythme rapide | 5,0 | 4,8 | 11,7 | 15,0 | 20,1 | 6,7 | 6,9 |
| Expert adapté contre 2 débutants (3 joueurs) — rythme typique | 10,4 | 10,7 | 20,7 | 22,8 | 12,4 | 10,7 | 10,7 |
| Expert adapté contre 2 débutants (3 joueurs) — rythme rapide | 8,7 | 8,0 | 18,1 | 23,2 | 32,9 | 13,3 | 13,8 |
| Expérimenté contre 3 débutants (4 joueurs) — rythme typique | 4,2 | 6,4 | 15,8 | 14,1 | 2,8 | 6,4 | 6,4 |
| Expérimenté contre 3 débutants (4 joueurs) — rythme rapide | 5,8 | 6,9 | 14,2 | 16,1 | 13,7 | 14,5 | 15,3 |
| Expert adapté contre 3 débutants (4 joueurs) — rythme typique | 9,8 | 10,9 | 20,7 | 19,6 | 7,0 | 10,9 | 10,9 |
| Expert adapté contre 3 débutants (4 joueurs) — rythme rapide | 12,4 | 12,3 | 22,7 | 25,3 | 24,8 | 24,2 | 25,5 |
| Serveur peu peuplé : les 3 mêmes joueurs (3 joueurs) — rythme typique | 1,2 | 1,7 | 4,1 | 4,2 | 0,7 | 1,7 | 1,7 |
| Serveur peu peuplé : les 3 mêmes joueurs (3 joueurs) — rythme rapide | 0,9 | 0,9 | 3,1 | 3,9 | 3,8 | 1,1 | 1,1 |
| Les 4 mêmes joueurs de niveaux variés (4 joueurs) — rythme typique | 1,7 | 2,6 | 8,2 | 6,8 | 0,6 | 2,6 | 2,6 |
| Les 4 mêmes joueurs de niveaux variés (4 joueurs) — rythme rapide | 1,9 | 2,9 | 7,1 | 7,8 | 4,2 | 5,4 | 5,7 |
| Deux amis expérimentés et deux inconnus (4 joueurs) — rythme typique | 2,0 | 3,1 | 8,1 | 6,3 | 0,8 | 3,1 | 3,1 |
| Deux amis expérimentés et deux inconnus (4 joueurs) — rythme rapide | 2,1 | 3,4 | 7,8 | 8,1 | 3,5 | 4,6 | 4,7 |
| Joueur honnête (siège 2) face à une paire complice (3 joueurs) — rythme typique | 0,0 | 0,1 | 0,2 | 0,1 | 0,0 | 0,1 | 0,1 |
| Joueur honnête (siège 2) face à une paire complice (3 joueurs) — rythme rapide | 0,0 | 0,0 | 0,1 | 0,0 | 0,0 | 0,0 | 0,0 |

Légende : P0 = P0 · B + O4r de B1 bis (défaut K-64) ; P1 = P1 · O4r étendu aux partages ; P2 = P2 · O4r plus strict (5 victoires ; 85 %) ; P3 = P3 · O4r progressif (de 75 à 90 %) ; P4 = P4 · avance nette plafonnée (1 500 Crédits) ; P5 = P5 · P1 + plafond de table souple (6 500, puis 10 %) ; P6 = P6 · P1 + plafond de table strict (6 500, puis 0).

*Vue : Régime établi (2e heure et suivantes)*

| Joueur honnête suivi | P0 | P1 | P2 | P3 | P4 | P5 | P6 |
|---|---:|---:|---:|---:|---:|---:|---:|
| Deux amis de même niveau (duel) — rythme typique | 0,0 | 0,0 | 0,1 | 0,2 | 2,5 | 0,0 | 0,0 |
| Deux amis de même niveau (duel) — rythme rapide | 0,0 | 0,0 | 0,0 | 0,1 | 5,9 | 0,0 | 0,0 |
| Expérimenté contre un débutant (duel) — rythme typique | 0,3 | 0,3 | 3,6 | 8,7 | 49,2 | 0,3 | 0,3 |
| Expérimenté contre un débutant (duel) — rythme rapide | 0,2 | 0,2 | 1,5 | 6,5 | 72,8 | 0,2 | 0,2 |
| Expert qui s'est adapté contre un débutant (duel) — rythme typique | 0,7 | 0,7 | 3,5 | 11,2 | 64,7 | 0,7 | 0,7 |
| Expert qui s'est adapté contre un débutant (duel) — rythme rapide | 0,1 | 0,1 | 1,4 | 7,0 | 80,9 | 0,1 | 0,1 |
| Expert qui s'est adapté contre un joueur qui joue au hasard (duel, cas extrême) — rythme typique | 89,2 | 89,2 | 89,8 | 89,7 | 89,8 | 89,2 | 89,2 |
| Expert qui s'est adapté contre un joueur qui joue au hasard (duel, cas extrême) — rythme rapide | 89,7 | 89,7 | 89,8 | 89,8 | 89,8 | 89,7 | 89,7 |
| Expérimenté contre 3 débutants (4 joueurs) — rythme typique | 8,8 | 9,5 | 14,7 | 21,6 | 12,9 | 9,6 | 9,6 |
| Expérimenté contre 3 débutants (4 joueurs) — rythme rapide | 4,0 | 3,2 | 10,0 | 16,2 | 43,0 | 21,5 | 21,6 |
| Expert adapté contre 3 débutants (4 joueurs) — rythme typique | 17,4 | 16,9 | 23,7 | 33,3 | 31,1 | 17,6 | 17,6 |
| Expert adapté contre 3 débutants (4 joueurs) — rythme rapide | 8,1 | 7,8 | 18,8 | 27,5 | 68,3 | 29,6 | 29,5 |

Légende : P0 = P0 · B + O4r de B1 bis (défaut K-64) ; P1 = P1 · O4r étendu aux partages ; P2 = P2 · O4r plus strict (5 victoires ; 85 %) ; P3 = P3 · O4r progressif (de 75 à 90 %) ; P4 = P4 · avance nette plafonnée (1 500 Crédits) ; P5 = P5 · P1 + plafond de table souple (6 500, puis 10 %) ; P6 = P6 · P1 + plafond de table strict (6 500, puis 0).


> **Mesuré en simulation — Lecture**
>
> - **Égalités légitimes entre joueurs honnêtes** : aucune récompense réduite dans une table équilibrée (contrôle automatique).
> - **Deux amis qui jouent régulièrement ensemble** : au plus 0,3 % de perte en duel, 3,4 % pour deux amis à une table de quatre.
> - **Habitués d'un serveur peu peuplé** : au plus 2,9 %.
> - **Joueur expérimenté contre des débutants** : 5,2 % en duel, 6,4 % contre trois débutants ; pour un expert qui s'est adapté : 10,9 % la première heure, 16,9 % en régime établi.
> - **P1 ne coûte presque rien de plus que P0** aux honnêtes : au plus 2,2 points de perte en plus, tous scénarios confondus.
> - **Le plafond de table (P6) touche les meilleurs** : 15,3 % pour un joueur expérimenté rapide contre trois débutants, 25,5 % pour un expert adapté. Sans aucune protection contre les ententes, ces deux joueurs gagneraient 7 233 et 8 513 Crédits bruts par heure : au-dessus de la cible, sans tricher.
> - **P4 est à écarter** : en régime établi, il retire 49 à 81 % de ses gains à un bon joueur honnête en duel.
> - **Cas extrême** (expert adapté contre un joueur au hasard) : 72 % puis 89 % de perte, avec toutes les protections. C'est le point F.

### Changer de table, se reconnecter, changer de serveur

**Changer de table, se reconnecter, changer de serveur, changer de complices**

*Crédits bruts par heure du compte principal d'un nourrissage à sens unique, selon l'endroit où le jeu garde ses compteurs. Changer de table ou se reconnecter sur le même serveur équivaut à « aucun déplacement ».*

| Table | Manœuvre | Protection | Compteurs attachés au joueur (bruts/h) | Compteurs dans la mémoire du serveur (bruts/h) | … versés |
|---|---|---|---:|---:|---:|
| 2 joueurs | Aucun déplacement | P1 | 1 560 | 1 560 | 1 560 |
| 2 joueurs | Aucun déplacement | P3 | 1 560 | 1 560 | 1 560 |
| 2 joueurs | Aucun déplacement | P4 | 2 235 | 2 235 | 2 235 |
| 2 joueurs | Aucun déplacement | P6 | 1 560 | 1 560 | 1 560 |
| 2 joueurs | Changement de serveur toutes les 5 parties (60 s perdues) | P1 | 1 425 | 7 500 | 6 750 |
| 2 joueurs | Changement de serveur toutes les 5 parties (60 s perdues) | P3 | 1 425 | 7 500 | 6 750 |
| 2 joueurs | Changement de serveur toutes les 5 parties (60 s perdues) | P4 | 2 100 | 7 500 | 6 750 |
| 2 joueurs | Changement de serveur toutes les 5 parties (60 s perdues) | P6 | 1 425 | 7 500 | 6 750 |
| 2 joueurs | Nouveaux comptes complices toutes les 5 parties (60 s perdues) | P1 | 7 500 | 7 500 | 6 750 |
| 2 joueurs | Nouveaux comptes complices toutes les 5 parties (60 s perdues) | P3 | 7 500 | 7 500 | 6 750 |
| 2 joueurs | Nouveaux comptes complices toutes les 5 parties (60 s perdues) | P4 | 7 500 | 7 500 | 6 750 |
| 2 joueurs | Nouveaux comptes complices toutes les 5 parties (60 s perdues) | P6 | 6 500 | 6 500 | 6 250 |
| 4 joueurs | Aucun déplacement | P1 | 4 860 | 4 860 | 4 860 |
| 4 joueurs | Aucun déplacement | P3 | 4 860 | 4 860 | 4 860 |
| 4 joueurs | Aucun déplacement | P4 | 6 210 | 6 210 | 6 105 |
| 4 joueurs | Aucun déplacement | P6 | 4 860 | 4 860 | 4 860 |
| 4 joueurs | Changement de serveur toutes les 5 parties (60 s perdues) | P1 | 4 680 | 19 800 | 9 000 |
| 4 joueurs | Changement de serveur toutes les 5 parties (60 s perdues) | P3 | 4 680 | 19 800 | 9 000 |
| 4 joueurs | Changement de serveur toutes les 5 parties (60 s perdues) | P4 | 6 030 | 19 800 | 9 000 |
| 4 joueurs | Changement de serveur toutes les 5 parties (60 s perdues) | P6 | 4 680 | 19 800 | 9 000 |
| 4 joueurs | Nouveaux comptes complices toutes les 5 parties (60 s perdues) | P1 | 19 800 | 19 800 | 9 000 |
| 4 joueurs | Nouveaux comptes complices toutes les 5 parties (60 s perdues) | P3 | 19 800 | 19 800 | 9 000 |
| 4 joueurs | Nouveaux comptes complices toutes les 5 parties (60 s perdues) | P4 | 19 800 | 19 800 | 9 000 |
| 4 joueurs | Nouveaux comptes complices toutes les 5 parties (60 s perdues) | P6 | 6 500 | 6 500 | 6 250 |


Changer de table ou se reconnecter sur le même serveur ne change rien : les compteurs sont liés aux comptes, pas aux sièges. Changer de serveur n'a d'effet que si les compteurs restent dans la mémoire du serveur. Changer de complices contourne toutes les règles fondées sur les paires de joueurs.

### Le seuil de durée de la protection B

**Sensibilité au seuil de durée de la protection B (avec P1)**

*× 1,00 = seuil de B1 bis. Relever le seuil freine les groupes organisés, mais commence à réduire les gains des joueurs honnêtes rapides.*

| Seuil | Table | Durée seuil (s) | Entente « chacun son tour » (Crédits bruts/h par compte) | Meilleure manœuvre (Crédits bruts/h) | Joueurs honnêtes rapides (Crédits bruts/h) | Joueurs honnêtes au rythme typique |
|---|---|---:|---:|---:|---:|---:|
| × 1,00 | 2 joueurs | 49,7 | 4 500 | 7 800 | 3 325 à 4 409 | 2 159 à 2 817 |
| × 1,00 | 3 joueurs | 68,3 | 5 100 | 11 220 | 4 509 à 5 779 | 2 761 à 3 487 |
| × 1,00 | 4 joueurs | 87,1 | 5 400 | 14 100 | 5 541 à 6 736 | 3 355 à 4 084 |
| × 1,15 | 2 joueurs | 57,2 | 4 050 | 7 050 | 3 311 à 4 390 | 2 159 à 2 817 |
| × 1,15 | 3 joueurs | 78,5 | 4 760 | 10 047 | 4 491 à 5 754 | 2 761 à 3 487 |
| × 1,15 | 4 joueurs | 100,1 | 4 800 | 12 420 | 5 522 à 6 706 | 3 355 à 4 084 |
| × 1,30 | 2 joueurs | 64,6 | 3 600 | 6 300 | 3 198 à 4 228 | 2 159 à 2 817 |
| × 1,30 | 3 joueurs | 88,8 | 4 080 | 9 027 | 4 343 à 5 530 | 2 761 à 3 487 |
| × 1,30 | 4 joueurs | 113,2 | 4 800 | 11 220 | 5 332 à 6 433 | 3 355 à 4 084 |
| × 1,50 | 2 joueurs | 74,6 | 3 150 | 5 550 | 2 955 à 3 859 | 2 159 à 2 816 |
| × 1,50 | 3 joueurs | 102,4 | 3 740 | 7 667 | 4 006 à 5 064 | 2 761 à 3 487 |
| × 1,50 | 4 joueurs | 130,6 | 4 200 | 9 480 | 4 912 à 5 883 | 3 355 à 4 084 |


Relever le seuil de durée de 30 % ramène la meilleure manœuvre à 6 300 / 9 027 / 11 220 ; de 50 %, à 5 550 / 7 667 / 9 480. Mais les joueurs honnêtes rapides commencent alors à être payés moins. Je n'ai pas retenu cette piste : elle revient à modifier un seuil, et elle ne suffit pas à 3 et 4 joueurs.

> **En clair — Bilan de K-64**
>
> - Le contournement signalé est fermé (P1), pour un coût très faible chez les joueurs honnêtes, et vérifié par 38 contrôles.
> - La cible de 6 500 Crédits bruts n'est garantie par aucune règle « qui bat qui ». Elle l'est par un plafond de table, qui a un coût pour les meilleurs joueurs (point A).
> - Les compteurs doivent suivre le joueur d'un serveur à l'autre (point I).
> - Le plafond de 9 000 Crédits versés de l'Économie V2 reste, dans tous les cas, le garde-fou absolu.

## Nouvelle campagne de simulations

Configuration de travail : mort subite A, exclusion à 3 expirations cumulées, décision expirée = « croire », décideur tournant, grille 150 / 340 / 600, protections B et O4r étendue (× 0,1). Ce sont des hypothèses. Aucun seuil du protocole n'a été modifié.

Tailles : 563 études pour la campagne et 255 pour l'étude sur la réflexion. Les intervalles donnés (±) sont des intervalles de confiance à 95 %. La « population de référence » est celle de B1 bis, inchangée : 25 % de débutants prudents (H1), 10 % de débutants impulsifs (H1a), 25 % de joueurs occasionnels (H2), 20 % de joueurs réguliers (H4), 20 % d'experts (H5, H5p, H5a).

### 1. L'avantage réel de la réflexion sur les décisions aléatoires

**Ce que gagne un joueur expérimenté selon ses adversaires**

*Part de victoire du joueur suivi face à n − 1 adversaires du même type (séries de 10 revanches, 5 000 séries par point). H5s et H5 sont des profils fixes ; H6 apprend d'une partie à l'autre.*

*Vue : 2 joueurs*

| Adversaires | H5s · expert prudent au défi (moyenne des 10 parties) (%) | H6 · expert qui s'adapte (parties 6 à 10) (%) | H5 · expert équilibré (moyenne des 10 parties) (%) | ± H5s · expert prudent au défi (moyenne des 10 parties) | ± H6 · expert qui s'adapte (parties 6 à 10) | ± H5 · expert équilibré (moyenne des 10 parties) |
|---|---:|---:|---:|---:|---:|---:|
| contre H0 · clique au hasard | 26,0 | 97,6 | 70,0 | 0,4 | 0,2 | 0,4 |
| contre H1 · débutant prudent | 66,3 | 69,6 | 50,3 | 0,4 | 0,6 | 0,4 |
| contre H1a · débutant impulsif | 45,0 | 70,0 | 63,3 | 0,4 | 0,6 | 0,4 |
| contre H2 · joueur occasionnel | 59,3 | 56,4 | 55,7 | 0,4 | 0,6 | 0,4 |
| contre H3 · un tiers de bluffs, un tiers de défis, sans regarder | 54,0 | 54,3 | 59,3 | 0,4 | 0,6 | 0,4 |
| contre H4 · joueur régulier, compte les cartes | 53,7 | 73,9 | 57,4 | 0,4 | 0,5 | 0,4 |
| contre H5 · expert équilibré | 46,2 | 48,9 | 50,0 | 0,4 | 0,6 | 0,4 |
| contre H5p · expert très prudent | 59,2 | 78,9 | 49,4 | 0,4 | 0,5 | 0,4 |
| contre H5a · expert agressif | 40,8 | 67,3 | 46,4 | 0,4 | 0,6 | 0,4 |
| contre H5s · expert prudent au défi | 50,1 | 66,3 | 53,7 | 0,4 | 0,6 | 0,4 |
| contre P1 · dit toujours vrai, croit toujours | 78,1 | 94,2 | 37,7 | 0,3 | 0,2 | 0,4 |
| contre P2 · dit toujours vrai, défie toujours | 59,2 | 88,0 | 39,6 | 0,4 | 0,4 | 0,4 |
| contre P3 · bluffe toujours, croit toujours | 16,6 | 100,0 | 66,3 | 0,3 | 0,0 | 0,4 |
| contre P4 · bluffe toujours, défie toujours | 27,0 | 100,0 | 70,5 | 0,3 | 0,0 | 0,3 |

Repères : Part équitable = 50 %.

*Vue : 3 joueurs*

| Adversaires | H5s · expert prudent au défi (moyenne des 10 parties) (%) | H6 · expert qui s'adapte (parties 6 à 10) (%) | H5 · expert équilibré (moyenne des 10 parties) (%) | ± H5s · expert prudent au défi (moyenne des 10 parties) | ± H6 · expert qui s'adapte (parties 6 à 10) | ± H5 · expert équilibré (moyenne des 10 parties) |
|---|---:|---:|---:|---:|---:|---:|
| contre H0 · clique au hasard | 8,1 | 89,9 | 39,5 | 0,2 | 0,4 | 0,4 |
| contre H1 · débutant prudent | 51,6 | 58,5 | 45,4 | 0,4 | 0,6 | 0,4 |
| contre H1a · débutant impulsif | 20,1 | 52,4 | 39,5 | 0,3 | 0,7 | 0,4 |
| contre H2 · joueur occasionnel | 39,2 | 40,8 | 43,6 | 0,4 | 0,6 | 0,4 |
| contre H4 · joueur régulier, compte les cartes | 38,2 | 65,0 | 49,0 | 0,4 | 0,6 | 0,4 |
| contre H5 · expert équilibré | 23,9 | 29,9 | 33,5 | 0,4 | 0,6 | 0,4 |
| contre H5s · expert prudent au défi | 33,3 | 55,9 | 44,3 | 0,4 | 0,6 | 0,4 |
| contre P1 · dit toujours vrai, croit toujours | 77,2 | 92,2 | 48,4 | 0,3 | 0,3 | 0,4 |
| contre P2 · dit toujours vrai, défie toujours | 28,7 | 61,3 | 21,2 | 0,4 | 0,6 | 0,4 |
| contre P3 · bluffe toujours, croit toujours | 6,4 | 100,0 | 46,6 | 0,2 | 0,0 | 0,4 |
| contre P4 · bluffe toujours, défie toujours | 4,9 | 100,0 | 34,1 | 0,2 | 0,0 | 0,4 |
| contre population de référence | 35,8 | 48,3 | 42,1 | 0,5 | 0,7 | 0,4 |

Repères : Part équitable = 33,3 %.

*Vue : 4 joueurs*

| Adversaires | H5s · expert prudent au défi (moyenne des 10 parties) (%) | H6 · expert qui s'adapte (parties 6 à 10) (%) | H5 · expert équilibré (moyenne des 10 parties) (%) | ± H5s · expert prudent au défi (moyenne des 10 parties) | ± H6 · expert qui s'adapte (parties 6 à 10) | ± H5 · expert équilibré (moyenne des 10 parties) |
|---|---:|---:|---:|---:|---:|---:|
| contre H0 · clique au hasard | 2,9 | 82,0 | 22,7 | 0,1 | 0,5 | 0,4 |
| contre H1 · débutant prudent | 42,5 | 51,7 | 41,6 | 0,4 | 0,6 | 0,4 |
| contre H1a · débutant impulsif | 9,4 | 40,9 | 26,2 | 0,2 | 0,6 | 0,4 |
| contre H2 · joueur occasionnel | 28,4 | 32,5 | 35,7 | 0,4 | 0,6 | 0,4 |
| contre H4 · joueur régulier, compte les cartes | 29,1 | 58,6 | 41,0 | 0,4 | 0,6 | 0,4 |
| contre H5 · expert équilibré | 14,4 | 21,2 | 25,1 | 0,3 | 0,5 | 0,4 |
| contre H5s · expert prudent au défi | 25,1 | 49,9 | 36,8 | 0,4 | 0,6 | 0,4 |
| contre P1 · dit toujours vrai, croit toujours | 77,2 | 92,2 | 60,4 | 0,3 | 0,3 | 0,4 |
| contre P2 · dit toujours vrai, défie toujours | 24,3 | 61,5 | 15,8 | 0,4 | 0,6 | 0,3 |
| contre P3 · bluffe toujours, croit toujours | 5,5 | 96,0 | 33,8 | 0,2 | 0,3 | 0,4 |
| contre P4 · bluffe toujours, défie toujours | 5,3 | 100,0 | 36,0 | 0,2 | 0,0 | 0,4 |
| contre population de référence | 25,2 | 38,1 | 33,5 | 0,4 | 0,7 | 0,4 |

Repères : Part équitable = 25 %.


> **Mesuré en simulation — Les profils fixes**
>
> - L'expert équilibré H5 bat un joueur au hasard (70,1 % en duel) mais pas un débutant prudent (50,8 %), et il perd contre un joueur qui dit toujours la vérité (38,5 %).
> - L'expert prudent H5s fait l'inverse : il bat le débutant prudent (66,5 %) mais perd contre le joueur au hasard (26,0 %), parce qu'il défie trop peu un adversaire qui bluffe presque toujours.
> - À 3 et 4 joueurs l'effet s'amplifie : contre des joueurs au hasard, H5s tombe à 8,2 % et 2,9 %.

**Réflexion contre hasard : ce que rapporte l'attention pendant une seule partie**

*Part de victoire du joueur suivi, selon sa façon de jouer, face à des adversaires qui cliquent au hasard, à des débutants prudents et à la population de référence (6 000 donnes en miroir par barre ; H6i et H6r sont des profils d'étude).*

*Vue : 2 joueurs*

| Joueur suivi | contre des joueurs au hasard (H0) (%) | contre des débutants prudents (H1) (%) | contre la population de référence (%) | ± contre des joueurs au hasard (H0) | ± contre des débutants prudents (H1) | ± contre la population de référence |
|---|---:|---:|---:|---:|---:|---:|
| H5s · expert prudent au défi — partie isolée | 25,9 | 66,2 | 56,4 | 0,7 | 0,8 | 0,8 |
| H5 · expert équilibré — partie isolée | 70,2 | 50,6 | 55,0 | 0,8 | 0,9 | 0,9 |
| H6i · attentif pendant la partie — partie isolée | 75,0 | 52,1 | 55,9 | 0,8 | 0,9 | 0,9 |
| H6r · attentif et réactif — partie isolée | 74,5 | 59,9 | 59,3 | 0,8 | 0,8 | 0,9 |
| H6 · après 5 parties contre les mêmes joueurs | 97,6 | 69,6 | 65,5 | 0,2 | 0,6 | — |
| P2 · dit vrai et défie toujours (recette connue d'avance) | 99,3 | 18,3 | 40,8 | — | — | — |

Repères : Part équitable = 50 %.

*Vue : 3 joueurs*

| Joueur suivi | contre des joueurs au hasard (H0) (%) | contre des débutants prudents (H1) (%) | contre la population de référence (%) | ± contre des joueurs au hasard (H0) | ± contre des débutants prudents (H1) | ± contre la population de référence |
|---|---:|---:|---:|---:|---:|---:|
| H5s · expert prudent au défi — partie isolée | 8,2 | 51,6 | 36,2 | 0,4 | 0,7 | 0,7 |
| H5 · expert équilibré — partie isolée | 39,3 | 45,0 | 42,4 | 0,7 | 0,7 | 0,7 |
| H6i · attentif pendant la partie — partie isolée | 53,9 | 45,1 | 42,7 | 0,7 | 0,7 | 0,7 |
| H6r · attentif et réactif — partie isolée | 59,2 | 49,6 | 43,1 | 0,7 | 0,7 | 0,7 |
| H6 · après 5 parties contre les mêmes joueurs | 89,9 | 58,5 | 48,3 | 0,4 | 0,6 | — |
| P2 · dit vrai et défie toujours (recette connue d'avance) | 93,9 | 22,4 | 39,8 | — | — | — |

Repères : Part équitable = 33,3 %.

*Vue : 4 joueurs*

| Joueur suivi | contre des joueurs au hasard (H0) (%) | contre des débutants prudents (H1) (%) | contre la population de référence (%) | ± contre des joueurs au hasard (H0) | ± contre des débutants prudents (H1) | ± contre la population de référence |
|---|---:|---:|---:|---:|---:|---:|
| H5s · expert prudent au défi — partie isolée | 2,9 | 42,4 | 25,6 | 0,2 | 0,6 | 0,6 |
| H5 · expert équilibré — partie isolée | 23,3 | 41,1 | 33,7 | 0,5 | 0,6 | 0,6 |
| H6i · attentif pendant la partie — partie isolée | 38,9 | 39,6 | 33,2 | 0,6 | 0,6 | 0,6 |
| H6r · attentif et réactif — partie isolée | 46,7 | 44,6 | 34,6 | 0,6 | 0,6 | 0,6 |
| H6 · après 5 parties contre les mêmes joueurs | 82,0 | 51,7 | 38,1 | 0,5 | 0,6 | — |
| P2 · dit vrai et défie toujours (recette connue d'avance) | 87,1 | 22,9 | 35,6 | — | — | — |

Repères : Part équitable = 25 %.


> **Mesuré en simulation — L'attention pendant la partie**
>
> Deux profils d'étude ont été ajoutés pour cette question. Ils lisent l'historique public de la partie en cours (qui a bluffé, qui a défié) et ajustent leurs propres décisions. Ils n'utilisent aucune information cachée.
>
> - Contre des joueurs au hasard, le joueur attentif obtient 74,5 / 59,2 / 46,7 % dès une seule partie (parts équitables : 50 / 33,3 / 25 %). Après cinq parties contre les mêmes joueurs : 97,6 / 89,9 / 82,0 %.
> - Contre des débutants prudents : 59,9 / 49,6 / 44,6 % en une partie, 69,6 / 58,5 / 51,7 % après cinq.
> - Contre la population de référence : 59,3 / 43,1 / 34,6 % en une partie.
> - La recette « dire vrai et défier toujours » écrase un joueur au hasard (99,3 %) mais perd contre un débutant prudent (18,3 %) : ce n'est pas une stratégie gagnante, c'est une réponse à un adversaire précis.

**D'où vient l'avantage : de l'annonce ou de la décision ?**

*Duel, part de victoire (%) du joueur de la ligne contre l'adversaire de la colonne. Profils mixtes d'étude.*

| Joueur | contre H0 | contre H1 | contre H2 | contre H5s |
|---|---:|---:|---:|---:|
| H0 · tout au hasard | 49,5 | 64,1 | 53,2 | 73,8 |
| annonce en expert, décide au hasard | 70,1 | 45,6 | 49,9 | 53,0 |
| annonce au hasard, décide en expert | 17,8 | 77,2 | 59,1 | 76,9 |
| H5s · tout en expert | 25,9 | 66,2 | 59,9 | 50,4 |
| annonce en expert, décide en débutant | 31,9 | 61,4 | 55,3 | 50,3 |
| annonce en débutant, décide en expert | 28,4 | 55,4 | 55,4 | 34,1 |
| H1 · tout en débutant | 36,3 | 50,3 | 49,7 | 33,4 |


L'avantage vient d'abord d'ajuster ses fréquences de bluff et de défi à l'adversaire, très peu de la lecture des cartes. Contre un débutant prudent, c'est la décision qui compte : annoncer au hasard et décider en expert donne 77,2 %, l'inverse 45,6 %. Contre un joueur au hasard, la même règle de décision échoue (17,8 %), parce qu'elle croit trop.

**Ce qu'un joueur peut observer pendant une partie**

*Moyennes par partie pour le joueur suivi. Une carte n'est révélée que par un défi.*

| Table | Adversaires | Annonces jugées dans la partie | Cartes révélées chez les autres | … par adversaire | Jugements reçus sur ses annonces | Parties sans aucune carte révélée (%) | Au moins 2 cartes révélées chez un même adversaire (%) |
|---|---|---:|---:|---:|---:|---:|---:|
| 2 joueurs | population de référence | 6,3 | 1,46 | 1,46 | 3,15 | 18,2 | 51,0 |
| 2 joueurs | adversaires au hasard | 6,2 | 1,39 | 1,39 | 3,12 | 12,1 | 46,7 |
| 2 joueurs | débutants prudents | 6,3 | 1,50 | 1,50 | 3,14 | 18,6 | 53,9 |
| 3 joueurs | population de référence | 9,5 | 2,25 | 1,12 | 3,17 | 8,0 | 56,2 |
| 3 joueurs | adversaires au hasard | 9,4 | 3,00 | 1,50 | 3,14 | 1,4 | 75,5 |
| 3 joueurs | débutants prudents | 9,5 | 1,94 | 0,97 | 3,19 | 10,9 | 48,8 |
| 4 joueurs | population de référence | 12,6 | 2,94 | 0,98 | 3,17 | 4,2 | 58,2 |
| 4 joueurs | adversaires au hasard | 12,4 | 4,45 | 1,48 | 3,11 | 0,1 | 87,8 |
| 4 joueurs | débutants prudents | 12,7 | 2,31 | 0,77 | 3,21 | 7,0 | 44,9 |


Une partie donne peu d'indices : 3,1 jugements reçus sur ses propres annonces, et 1,5 carte révélée par adversaire en duel (1,1 à trois, 1,0 à quatre). Dans 18 % des duels, aucune carte n'est révélée. C'est pourquoi l'habileté se voit surtout sur plusieurs parties contre les mêmes joueurs.

> **Point d'attention — Réponse à votre exigence de D-81**
>
> « Je veux éviter qu'une stratégie consistant à cliquer aléatoirement soit aussi efficace qu'une véritable réflexion. »
>
> Mesuré : face à la population simulée, cliquer au hasard donne 57,3 / 51,6 / 45,9 %, soit autant ou plus que les experts fixes (56,6 / 36,3 / 25,6 % pour H5s). La raison est simple : cliquer au hasard, c'est bluffer 7 fois sur 8, et la population simulée défie trop rarement. Face à un joueur attentif, le même joueur au hasard n'obtient plus que 25,5 % en duel dès la première partie, et presque rien ensuite.
>
> Hypothèse : de vrais joueurs remarqueront plus vite que les profils simulés qu'un adversaire bluffe sans cesse. Cela reste à vérifier en essai réel. Si ce n'est pas le cas, le tutoriel devra l'enseigner (« quelqu'un qui annonce n'importe quoi se défie »).

### 2. L'équité entre les sièges

**Équité entre les sièges : écart maximal à la part équitable entre joueurs identiques**

*Partie isolée, 50 000 parties par ligne. À 3 joueurs, le décideur tourne dans un sens aux parties impaires et dans l'autre aux parties paires.*

| Joueurs identiques | Mort subite A (configuration de travail) (pt) | Sans mort subite (pt) | ± Mort subite A (configuration de travail) | ± Sans mort subite |
|---|---:|---:|---:|---:|
| H5s · 2 joueurs | 0,58 | 1,20 | 0,40 | 0,36 |
| H5s · 3 joueurs (1er sens) | 1,46 | 2,69 | 0,39 | 0,36 |
| H5s · 3 joueurs (2e sens) | 1,55 | 1,62 | 0,39 | 0,35 |
| H5s · 4 joueurs | 2,99 | 2,30 | 0,37 | 0,33 |
| H5 · 2 joueurs | 0,80 | 0,73 | 0,42 | 0,39 |
| H5 · 3 joueurs (1er sens) | 0,63 | 0,82 | 0,40 | 0,39 |
| H5 · 3 joueurs (2e sens) | 3,24 | 2,92 | 0,41 | 0,38 |
| H5 · 4 joueurs | 2,53 | 2,41 | 0,38 | 0,36 |
| Population · 2 joueurs | 0,27 | 0,27 | 0,41 | 0,39 |
| Population · 3 joueurs (1er sens) | 0,14 | 0,18 | 0,39 | 0,37 |
| Population · 3 joueurs (2e sens) | 0,47 | 0,35 | 0,39 | 0,37 |
| Population · 4 joueurs | 0,03 | 0,13 | 0,36 | 0,34 |
| H1 · 2 joueurs | 0,20 | 0,15 | 0,38 | 0,36 |
| H1 · 3 joueurs (1er sens) | 0,13 | 0,03 | 0,37 | 0,35 |
| H1 · 3 joueurs (2e sens) | 0,15 | 0,21 | 0,37 | 0,35 |
| H1 · 4 joueurs | 0,20 | 0,18 | 0,35 | 0,32 |

Repères : Cible du protocole = 1,50 pt ; Seuil de rejet = 3 pt.


Entre joueurs identiques, les écarts restent sous la cible en duel et dans la population de référence. Ils la dépassent à 4 joueurs (2,99 points pour H5s, 2,53 pour H5) et à 3 joueurs dans un des deux sens de rotation pour H5 (3,24 points, contre 0,63 dans l'autre). À 4 joueurs, les parts selon la position d'annonce sont 25,2 / 28,0 / 24,7 / 22,0 % : le deuxième annonceur est avantagé, le dernier désavantagé. La mort subite ne crée pas cet écart : il existe déjà sans elle, et elle le réduit ou l'augmente d'un point au plus selon le cas.

**Table mixte : un débutant (H1) parmi des experts identiques (H5s)**

*La place du joueur faible avantage l'expert qui le juge le plus souvent.*

| Table | Position du débutant | Part du débutant (%) | Parts des experts (%) | Écart entre experts (points) |
|---|---|---:|---:|---:|
| 3 joueurs | 1re | 20,8 | 38,9 / 40,3 | 1,34 |
| 3 joueurs | 2e | 18,8 | 40,5 / 40,7 | 0,25 |
| 3 joueurs | 3e | 19,9 | 37,7 / 42,5 | 4,77 |
| 4 joueurs | 1re | 14,0 | 30,1 / 29,3 / 26,7 | 3,42 |
| 4 joueurs | 2e | 14,5 | 30,2 / 27,1 / 28,2 | 3,07 |
| 4 joueurs | 3e | 15,4 | 28,9 / 29,9 / 25,7 | 4,11 |
| 4 joueurs | 4e | 13,8 | 27,1 / 30,2 / 28,8 | 3,12 |


À une table mixte, l'écart entre experts identiques atteint 4,8 points : la place par rapport au joueur le plus faible compte plus que le siège lui-même. C'est un effet de voisinage, attendu dans tout jeu où l'on juge son voisin, et il tourne avec le décideur tournant.

### 3. Les chances de victoire des débutants

**Chances de victoire d'un débutant selon la table où il s'assoit**

*Part de victoire du joueur suivi (partie isolée, 5 000 donnes en miroir par barre).*

*Vue : 2 joueurs*

| Joueur suivi | parmi des débutants (%) | dans la population de référence (%) | parmi des experts (%) | ± parmi des débutants | ± dans la population de référence | ± parmi des experts |
|---|---:|---:|---:|---:|---:|---:|
| H1 · débutant prudent | 48,4 | 47,0 | 43,7 | 0,9 | 0,9 | 0,9 |
| H2 · joueur occasionnel | 49,8 | 48,5 | 43,8 | 0,9 | 0,9 | 0,9 |
| H0 · clique au hasard | 53,9 | 57,3 | 53,8 | 1,0 | 1,0 | 1,1 |

Repères : Part équitable = 50 %.

*Vue : 3 joueurs*

| Joueur suivi | parmi des débutants (%) | dans la population de référence (%) | parmi des experts (%) | ± parmi des débutants | ± dans la population de référence | ± parmi des experts |
|---|---:|---:|---:|---:|---:|---:|
| H1 · débutant prudent | 26,3 | 26,6 | 23,2 | 0,7 | 0,7 | 0,6 |
| H2 · joueur occasionnel | 32,1 | 32,3 | 27,2 | 0,7 | 0,7 | 0,7 |
| H0 · clique au hasard | 47,4 | 51,6 | 44,1 | 0,8 | 0,9 | 1,0 |

Repères : Part équitable = 33,3 %.

*Vue : 4 joueurs*

| Joueur suivi | parmi des débutants (%) | dans la population de référence (%) | parmi des experts (%) | ± parmi des débutants | ± dans la population de référence | ± parmi des experts |
|---|---:|---:|---:|---:|---:|---:|
| H1 · débutant prudent | 17,4 | 17,5 | 14,0 | 0,5 | 0,5 | 0,5 |
| H2 · joueur occasionnel | 23,7 | 23,9 | 19,8 | 0,6 | 0,6 | 0,6 |
| H0 · clique au hasard | 42,3 | 45,9 | 39,7 | 0,7 | 0,8 | 0,9 |

Repères : Part équitable = 25 %.


Un débutant prudent (H1) obtient 48,4 / 26,3 / 17,4 % parmi des débutants et 43,7 / 23,2 / 14,0 % parmi des experts. Un joueur occasionnel (H2) obtient 43,8 / 27,2 / 19,8 % parmi des experts. Un débutant n'est donc jamais écrasé : à quatre, il gagne encore une partie sur sept contre trois experts. Le débutant prudent est surtout pénalisé à 3 et 4 joueurs, sans doute parce qu'il bluffe trop peu pour marquer (interprétation, non isolée par une mesure).

### 4. La progression d'un joueur qui apprend

**Progression d'un joueur qui apprend (H6), partie après partie**

*Part de victoire de H6 sur 20 revanches contre les mêmes adversaires (2 500 séries par courbe).*

*Vue : 2 joueurs*

| Numéro de la partie contre les mêmes adversaires | contre des débutants prudents (H1) (%) | contre des joueurs occasionnels (H2) (%) | contre la population de référence (%) | contre des experts prudents (H5s) (%) | contre des joueurs au hasard (H0) (%) |
|---|---:|---:|---:|---:|---:|
| 1 | 48,4 | 54,8 | 52,8 | 51,6 | 67,6 |
| 2 | 59,5 | 54,3 | 60,5 | 61,4 | 90,1 |
| 3 | 65,2 | 57,0 | 63,3 | 63,4 | 94,5 |
| 4 | 66,2 | 55,5 | 64,4 | 64,7 | 96,9 |
| 5 | 67,0 | 54,6 | 65,1 | 65,5 | 97,3 |
| 6 | 68,3 | 55,5 | 65,6 | 66,7 | 97,2 |
| 7 | 68,4 | 56,8 | 65,9 | 66,3 | 97,4 |
| 8 | 69,0 | 56,0 | 64,2 | 66,7 | 97,2 |
| 9 | 69,4 | 57,6 | 67,2 | 65,2 | 97,7 |
| 10 | 71,1 | 56,8 | 66,6 | 67,0 | 98,0 |
| 11 | 72,5 | 56,2 | 65,1 | 68,5 | 97,9 |
| 12 | 72,2 | 57,5 | 66,9 | 68,6 | 98,1 |
| 13 | 70,6 | 56,1 | 66,0 | 68,5 | 98,3 |
| 14 | 71,3 | 57,1 | 67,6 | 65,1 | 97,8 |
| 15 | 70,7 | 56,2 | 65,7 | 67,4 | 97,8 |
| 16 | 72,6 | 57,6 | 68,1 | 67,3 | 98,4 |
| 17 | 72,8 | 58,0 | 67,1 | 68,1 | 98,4 |
| 18 | 72,9 | 57,1 | 65,4 | 67,8 | 98,0 |
| 19 | 72,4 | 57,3 | 68,0 | 68,3 | 98,4 |
| 20 | 72,4 | 57,7 | 66,1 | 66,0 | 98,5 |

Repères : Part équitable = 50 %.

*Vue : 3 joueurs*

| Numéro de la partie contre les mêmes adversaires | contre des débutants prudents (H1) (%) | contre des joueurs occasionnels (H2) (%) | contre la population de référence (%) | contre des experts prudents (H5s) (%) | contre des joueurs au hasard (H0) (%) |
|---|---:|---:|---:|---:|---:|
| 1 | 42,7 | 43,8 | 41,9 | 42,0 | 39,9 |
| 2 | 53,5 | 43,1 | 46,2 | 54,2 | 74,6 |
| 3 | 50,0 | 41,0 | 46,9 | 49,2 | 85,5 |
| 4 | 52,8 | 40,3 | 45,9 | 53,1 | 88,8 |
| 5 | 56,9 | 43,0 | 47,7 | 54,6 | 89,6 |
| 6 | 56,7 | 40,5 | 47,4 | 55,2 | 88,9 |
| 7 | 58,1 | 41,5 | 48,7 | 53,7 | 89,7 |
| 8 | 59,9 | 41,0 | 50,8 | 55,6 | 90,6 |
| 9 | 58,6 | 39,8 | 48,1 | 55,4 | 90,2 |
| 10 | 58,9 | 39,7 | 48,1 | 57,4 | 89,8 |
| 11 | 61,0 | 41,6 | 50,0 | 54,4 | 89,1 |
| 12 | 59,7 | 41,0 | 49,3 | 55,5 | 91,2 |
| 13 | 61,3 | 43,1 | 50,5 | 54,9 | 91,1 |
| 14 | 60,0 | 39,7 | 49,5 | 56,8 | 91,0 |
| 15 | 62,5 | 41,5 | 50,1 | 55,8 | 90,8 |
| 16 | 63,1 | 40,9 | 50,2 | 58,1 | 91,3 |
| 17 | 62,2 | 40,6 | 50,0 | 54,7 | 90,4 |
| 18 | 62,1 | 42,9 | 49,9 | 57,0 | 90,7 |
| 19 | 61,1 | 39,6 | 49,3 | 56,0 | 90,8 |
| 20 | 61,6 | 39,4 | 48,1 | 57,0 | 91,5 |

Repères : Part équitable = 33,3 %.

*Vue : 4 joueurs*

| Numéro de la partie contre les mêmes adversaires | contre des débutants prudents (H1) (%) | contre des joueurs occasionnels (H2) (%) | contre la population de référence (%) | contre des experts prudents (H5s) (%) | contre des joueurs au hasard (H0) (%) |
|---|---:|---:|---:|---:|---:|
| 1 | 37,0 | 34,2 | 32,2 | 34,5 | 22,7 |
| 2 | 38,7 | 31,6 | 31,7 | 33,4 | 58,7 |
| 3 | 43,4 | 34,0 | 35,1 | 43,6 | 72,7 |
| 4 | 48,7 | 33,1 | 38,0 | 47,3 | 78,4 |
| 5 | 50,2 | 32,2 | 36,0 | 49,5 | 79,8 |
| 6 | 49,2 | 31,8 | 37,8 | 48,7 | 81,2 |
| 7 | 50,4 | 33,3 | 37,6 | 49,4 | 82,2 |
| 8 | 52,9 | 32,1 | 38,7 | 49,8 | 83,2 |
| 9 | 52,7 | 32,2 | 38,3 | 50,9 | 81,7 |
| 10 | 53,0 | 33,6 | 38,7 | 51,2 | 82,1 |
| 11 | 54,0 | 32,7 | 40,1 | 50,5 | 81,2 |
| 12 | 53,4 | 32,4 | 38,6 | 49,9 | 82,2 |
| 13 | 55,0 | 33,2 | 39,6 | 51,7 | 82,7 |
| 14 | 52,9 | 31,8 | 40,5 | 48,9 | 82,4 |
| 15 | 53,5 | 32,0 | 39,9 | 51,5 | 82,5 |
| 16 | 54,8 | 32,2 | 37,8 | 50,7 | 83,6 |
| 17 | 55,0 | 32,8 | 40,4 | 50,6 | 83,6 |
| 18 | 55,8 | 33,3 | 40,7 | 49,5 | 83,5 |
| 19 | 55,0 | 32,7 | 39,3 | 51,5 | 82,4 |
| 20 | 55,1 | 33,3 | 39,7 | 52,0 | 84,7 |

Repères : Part équitable = 25 %.


Le profil H6 commence sans rien savoir de ses adversaires et ajuste son jeu d'une partie à l'autre. En duel contre un débutant prudent il passe de 48 à 73 % en vingt parties ; contre la population de référence, de 53 à 67 % ; contre un joueur au hasard, de 68 à 98 %. À 4 joueurs : de 37 à 55 % contre des débutants, de 32 à 40 % dans la population. L'essentiel du progrès se fait en cinq parties. Contre des joueurs occasionnels (H2), dont le jeu est déjà proche de l'équilibre, il n'y a presque rien à apprendre (44 puis 41 % à trois).

### 5. Stratégies dominantes ou systématiquement rentables

**Matrice des duels : aucun style fixe ne domine tous les autres**

*Part de victoire (%) du profil de la ligne contre le profil de la colonne, en duel (6 000 donnes en miroir par case). Bleu : la ligne gagne ; rouge : la ligne perd.*

| Ligne contre colonne | H0 | H1 | H1a | H2 | H3 | H4 | H5 | H5p | H5a | H5s | P1 | P2 | P3 | P4 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| H0 | 50 | 64 | 36 | 53 | 47 | 83 | 29 | 87 | 4 | 74 | 88 | 1 | 93 | 12 |
| H1 | 36 | 50 | 50 | 50 | 50 | 33 | 49 | 34 | 68 | 33 | 50 | 82 | 18 | 50 |
| H1a | 64 | 50 | 50 | 49 | 50 | 62 | 36 | 58 | 29 | 54 | 50 | 16 | 83 | 51 |
| H2 | 47 | 50 | 51 | 50 | 50 | 42 | 43 | 41 | 54 | 39 | 50 | 59 | 41 | 51 |
| H3 | 53 | 50 | 50 | 50 | 50 | 50 | 41 | 48 | 44 | 46 | 50 | 42 | 58 | 50 |
| H4 | 17 | 67 | 38 | 58 | 50 | 50 | 43 | 57 | 36 | 47 | 83 | 71 | 10 | 15 |
| H5 | 71 | 51 | 64 | 57 | 59 | 57 | 50 | 50 | 47 | 54 | 38 | 40 | 67 | 71 |
| H5p | 13 | 66 | 42 | 59 | 52 | 43 | 50 | 50 | 54 | 41 | 82 | 78 | 2 | 19 |
| H5a | 96 | 32 | 71 | 46 | 56 | 64 | 53 | 46 | 50 | 59 | 3 | 10 | 100 | 98 |
| H5s | 26 | 67 | 46 | 61 | 54 | 53 | 46 | 59 | 41 | 50 | 78 | 59 | 16 | 26 |
| P1 | 12 | 50 | 50 | 50 | 50 | 17 | 62 | 18 | 97 | 22 | 50 | 100 | 0 | 50 |
| P2 | 99 | 18 | 84 | 41 | 58 | 29 | 60 | 22 | 90 | 41 | 0 | 50 | 100 | 100 |
| P3 | 7 | 82 | 17 | 59 | 42 | 90 | 33 | 98 | 0 | 84 | 100 | 0 | 50 | 0 |
| P4 | 88 | 50 | 49 | 49 | 50 | 85 | 29 | 81 | 2 | 74 | 50 | 0 | 100 | 50 |

Légende : H0 = clique au hasard ; H1 = débutant prudent ; H1a = débutant impulsif ; H2 = joueur occasionnel ; H3 = un tiers de bluffs, un tiers de défis, sans regarder ; H4 = joueur régulier, compte les cartes ; H5 = expert équilibré ; H5p = expert très prudent ; H5a = expert agressif ; H5s = expert prudent au défi ; P1 = dit toujours vrai, croit toujours ; P2 = dit toujours vrai, défie toujours ; P3 = bluffe toujours, croit toujours ; P4 = bluffe toujours, défie toujours.


Aucune ligne n'est entièrement bleue : chaque style a un adversaire qui le bat. Les pires adversaires : 38,5 % pour H5 (contre P1), 15,8 % pour H5s (contre P3), 9,6 % pour H4 (contre P3). Le critère « aucun profil pur à 55 % ou plus contre H5 » n'est pas respecté : P1 obtient 61,5 % et P2 60,1 %.

**Stratégies systématiquement rentables : chaque style seul face à trois milieux**

*Part de victoire du profil suivi, seul de son espèce à la table (partie isolée, 5 000 donnes en miroir par point).*

*Vue : 2 joueurs*

| Profil suivi | face à la population de référence (%) | face à des experts prudents (H5s) (%) | face à des débutants prudents (H1) (%) | ± face à la population de référence | ± face à des experts prudents (H5s) | ± face à des débutants prudents (H1) |
|---|---:|---:|---:|---:|---:|---:|
| H0 · clique au hasard | 57,3 | 73,8 | 64,1 | 1,0 | 0,8 | 0,9 |
| H1 · débutant prudent | 47,0 | 33,4 | 50,3 | 0,9 | 0,9 | 0,8 |
| H1a · débutant impulsif | 50,4 | 54,2 | 49,6 | 0,9 | 0,9 | 0,9 |
| H2 · joueur occasionnel | 48,5 | 39,5 | 50,6 | 0,9 | 0,9 | 0,9 |
| H3 · un tiers de bluffs, un tiers de défis, sans regarder | 49,2 | 45,6 | 50,4 | 0,9 | 0,9 | 0,9 |
| H4 · joueur régulier, compte les cartes | 53,8 | 46,5 | 66,4 | 0,9 | 0,9 | 0,8 |
| H5 · expert équilibré | 55,0 | 54,2 | 50,5 | 1,0 | 0,9 | 1,0 |
| H5p · expert très prudent | 53,9 | 40,5 | 65,7 | 0,9 | 0,8 | 0,8 |
| H5a · expert agressif | 49,6 | 58,9 | 32,5 | 1,0 | 0,9 | 0,9 |
| H5s · expert prudent au défi | 56,6 | 50,4 | 66,2 | 0,9 | 0,9 | 0,9 |
| P1 · dit toujours vrai, croit toujours | 46,8 | 21,1 | 51,3 | 0,9 | 0,7 | 0,7 |
| P2 · dit toujours vrai, défie toujours | 41,0 | 40,5 | 18,5 | 1,1 | 1,0 | 0,8 |
| P3 · bluffe toujours, croit toujours | 63,3 | 83,6 | 81,6 | 1,1 | 0,7 | 0,8 |
| P4 · bluffe toujours, défie toujours | 53,8 | 73,1 | 49,7 | 0,9 | 0,7 | 0,8 |

Repères : Part équitable = 50 %.

*Vue : 3 joueurs*

| Profil suivi | face à la population de référence (%) | face à des experts prudents (H5s) (%) | face à des débutants prudents (H1) (%) | ± face à la population de référence | ± face à des experts prudents (H5s) | ± face à des débutants prudents (H1) |
|---|---:|---:|---:|---:|---:|---:|
| H0 · clique au hasard | 51,6 | 70,0 | 65,6 | 0,9 | 0,7 | 0,7 |
| H1 · débutant prudent | 26,6 | 20,4 | 33,6 | 0,7 | 0,6 | 0,7 |
| H1a · débutant impulsif | 42,2 | 48,6 | 48,0 | 0,8 | 0,8 | 0,8 |
| H2 · joueur occasionnel | 32,3 | 28,9 | 38,6 | 0,7 | 0,7 | 0,7 |
| H3 · un tiers de bluffs, un tiers de défis, sans regarder | 36,1 | 35,8 | 42,2 | 0,8 | 0,7 | 0,7 |
| H4 · joueur régulier, compte les cartes | 33,1 | 28,7 | 49,0 | 0,7 | 0,7 | 0,7 |
| H5 · expert équilibré | 42,5 | 44,3 | 44,8 | 0,8 | 0,8 | 0,8 |
| H5p · expert très prudent | 29,8 | 22,1 | 46,4 | 0,7 | 0,6 | 0,7 |
| H5a · expert agressif | 50,1 | 58,7 | 40,4 | 0,8 | 0,8 | 0,8 |
| H5s · expert prudent au défi | 36,3 | 33,4 | 51,6 | 0,8 | 0,7 | 0,8 |
| P1 · dit toujours vrai, croit toujours | 18,0 | 6,2 | 24,9 | 0,6 | 0,3 | 0,6 |
| P2 · dit toujours vrai, défie toujours | 39,7 | 38,7 | 22,6 | 0,8 | 0,8 | 0,7 |
| P3 · bluffe toujours, croit toujours | 50,8 | 72,8 | 75,5 | 1,0 | 0,7 | 0,7 |
| P4 · bluffe toujours, défie toujours | 57,6 | 80,4 | 64,9 | 0,9 | 0,6 | 0,7 |

Repères : Part équitable = 33,3 %.

*Vue : 4 joueurs*

| Profil suivi | face à la population de référence (%) | face à des experts prudents (H5s) (%) | face à des débutants prudents (H1) (%) | ± face à la population de référence | ± face à des experts prudents (H5s) | ± face à des débutants prudents (H1) |
|---|---:|---:|---:|---:|---:|---:|
| H0 · clique au hasard | 45,9 | 69,8 | 64,1 | 0,8 | 0,6 | 0,6 |
| H1 · débutant prudent | 17,5 | 14,2 | 25,1 | 0,5 | 0,5 | 0,6 |
| H1a · débutant impulsif | 36,4 | 46,2 | 44,9 | 0,7 | 0,7 | 0,7 |
| H2 · joueur occasionnel | 23,9 | 23,2 | 31,7 | 0,6 | 0,6 | 0,6 |
| H3 · un tiers de bluffs, un tiers de défis, sans regarder | 28,2 | 30,7 | 36,2 | 0,6 | 0,6 | 0,6 |
| H4 · joueur régulier, compte les cartes | 22,2 | 20,9 | 39,0 | 0,6 | 0,5 | 0,6 |
| H5 · expert équilibré | 33,7 | 36,7 | 41,3 | 0,6 | 0,6 | 0,7 |
| H5p · expert très prudent | 19,3 | 14,7 | 35,9 | 0,5 | 0,4 | 0,6 |
| H5a · expert agressif | 45,6 | 56,2 | 41,4 | 0,7 | 0,7 | 0,7 |
| H5s · expert prudent au défi | 25,6 | 25,1 | 42,7 | 0,6 | 0,6 | 0,6 |
| P1 · dit toujours vrai, croit toujours | 7,8 | 2,9 | 14,9 | 0,3 | 0,2 | 0,4 |
| P2 · dit toujours vrai, défie toujours | 35,5 | 35,9 | 22,9 | 0,7 | 0,7 | 0,6 |
| P3 · bluffe toujours, croit toujours | 42,9 | 71,3 | 73,4 | 0,9 | 0,6 | 0,6 |
| P4 · bluffe toujours, défie toujours | 56,7 | 85,3 | 67,2 | 0,8 | 0,5 | 0,6 |

Repères : Part équitable = 25 %.


> **Mesuré en simulation — Y a-t-il une stratégie simple qui paie toujours ?**
>
> - **Bluffer toujours et défier toujours (P4)** est le style simple le plus rentable à 3 et 4 joueurs : 57,6 et 56,7 % dans la population de référence, 80,4 et 85,3 % contre des experts prudents. Il gagne parce que ces adversaires défient trop peu. Il perd toutes ses parties contre « dire vrai et défier toujours ».
> - **Bluffer toujours et croire toujours (P3)** : 63,3 % en duel dans la population.
> - **Cliquer au hasard (H0)** : 57,3 / 51,6 / 45,9 %.
>
> Aucune n'est dominante au sens strict, mais les styles agressifs sont rentables tant que la table ne réagit pas. La parade existe toujours (défier). Le risque de conception est donc une table où personne ne défie.

### 6. Les risques d'entente

**Ententes : ce qu'il reste au joueur honnête face à des complices**

*Part de victoire du joueur inconnu, avec des complices à la table puis avec les mêmes joueurs sans entente (10 000 donnes en miroir).*

*Vue : 3 joueurs · 2 complices*

| Joueur honnête | avec l'entente (%) | sans entente (mêmes joueurs) (%) | ± avec l'entente | ± sans entente (mêmes joueurs) |
|---|---:|---:|---:|---:|
| Inconnu H5s · expert prudent au défi | 14,8 | 24,1 | 0,4 | — |
| Inconnu H5s · expert prudent au défi — avec joker de défi | 17,5 | 23,9 | 0,4 | — |
| Inconnu H5 · expert équilibré | 22,5 | 33,5 | 0,5 | — |
| Inconnu H5 · expert équilibré — avec joker de défi | 26,1 | 33,4 | 0,5 | — |
| Inconnu H4 · joueur régulier, compte les cartes | 14,1 | 20,8 | 0,4 | — |
| Inconnu H4 · joueur régulier, compte les cartes — avec joker de défi | 14,1 | 20,4 | 0,4 | — |
| Inconnu H1 · débutant prudent | 17,9 | 24,4 | 0,4 | — |
| Inconnu H1 · débutant prudent — avec joker de défi | 17,9 | 23,9 | 0,4 | — |

Repères : Part équitable = 33,3 %.

*Vue : 4 joueurs · 2 complices*

| Joueur honnête | avec l'entente (%) | sans entente (mêmes joueurs) (%) | ± avec l'entente | ± sans entente (mêmes joueurs) |
|---|---:|---:|---:|---:|
| Inconnu H5s · expert prudent au défi | 15,1 | 17,9 | 0,3 | — |
| Inconnu H5 · expert équilibré | 23,0 | 24,9 | 0,4 | — |
| Inconnu H4 · joueur régulier, compte les cartes | 12,9 | 15,8 | 0,3 | — |
| Inconnu H1 · débutant prudent | 14,9 | 16,9 | 0,3 | — |

Repères : Part équitable = 25 %.

*Vue : 4 joueurs · 3 complices*

| Joueur honnête | avec l'entente (%) | sans entente (mêmes joueurs) (%) | ± avec l'entente | ± sans entente (mêmes joueurs) |
|---|---:|---:|---:|---:|
| Inconnu H5s · expert prudent au défi | 8,6 | 14,9 | 0,2 | — |
| Inconnu H5 · expert équilibré | 18,8 | 25,3 | 0,4 | — |
| Inconnu H4 · joueur régulier, compte les cartes | 7,8 | 12,5 | 0,2 | — |
| Inconnu H1 · débutant prudent | 11,0 | 14,6 | 0,3 | — |

Repères : Part équitable = 25 %.


**Ententes : les deux lectures de l'indicateur**

*« Littéral » = part avec entente ÷ part équitable (texte du protocole). « À joueurs égaux » = part avec entente ÷ part sans entente (lecture de B1 bis).*

| Table | Complices | Inconnu | Variante | Part avec entente (%) | Part sans entente (%) | Part équitable (%) | Littéral (%) | À joueurs égaux (%) | Part de chaque complice (%) |
|---|---:|---|---|---:|---:|---:|---:|---:|---:|
| 3 joueurs | 2 | H5s · expert prudent au défi | sans joker | 14,8 | 24,1 | 33,3 | 44 | 61 | 44,9 |
| 3 joueurs | 2 | H5s · expert prudent au défi | avec joker | 17,5 | 23,9 | 33,3 | 53 | 73 | 43,4 |
| 3 joueurs | 2 | H5 · expert équilibré | sans joker | 22,5 | 33,5 | 33,3 | 68 | 67 | 39,9 |
| 3 joueurs | 2 | H5 · expert équilibré | avec joker | 26,1 | 33,4 | 33,3 | 78 | 78 | 38,1 |
| 3 joueurs | 2 | H4 · joueur régulier, compte les cartes | sans joker | 14,1 | 20,8 | 33,3 | 42 | 68 | 45,8 |
| 3 joueurs | 2 | H4 · joueur régulier, compte les cartes | avec joker | 14,1 | 20,4 | 33,3 | 42 | 69 | 45,8 |
| 3 joueurs | 2 | H1 · débutant prudent | sans joker | 17,9 | 24,4 | 33,3 | 54 | 73 | 42,5 |
| 3 joueurs | 2 | H1 · débutant prudent | avec joker | 17,9 | 23,9 | 33,3 | 54 | 75 | 42,5 |
| 4 joueurs | 2 | H5s · expert prudent au défi | sans joker | 15,1 | 17,9 | 25,0 | 60 | 84 | 39,5 |
| 4 joueurs | 2 | H5 · expert équilibré | sans joker | 23,0 | 24,9 | 25,0 | 92 | 93 | 29,6 |
| 4 joueurs | 2 | H4 · joueur régulier, compte les cartes | sans joker | 12,9 | 15,8 | 25,0 | 52 | 81 | 40,8 |
| 4 joueurs | 2 | H1 · débutant prudent | sans joker | 14,9 | 16,9 | 25,0 | 60 | 88 | 36,8 |
| 4 joueurs | 3 | H5s · expert prudent au défi | sans joker | 8,6 | 14,9 | 25,0 | 35 | 58 | 32,5 |
| 4 joueurs | 3 | H5 · expert équilibré | sans joker | 18,8 | 25,3 | 25,0 | 75 | 74 | 27,4 |
| 4 joueurs | 3 | H4 · joueur régulier, compte les cartes | sans joker | 7,8 | 12,5 | 25,0 | 31 | 63 | 31,3 |
| 4 joueurs | 3 | H1 · débutant prudent | sans joker | 11,0 | 14,6 | 25,0 | 44 | 76 | 28,7 |


> **Mesuré en simulation — Lecture**
>
> Le protocole demande que l'inconnu garde au moins 70 % de sa part équitable face à une paire de complices (rejet sous 50 %). Deux lectures existent : la lecture littérale (part avec entente ÷ part équitable) et la lecture « à joueurs égaux » de B1 bis (part avec entente ÷ part des mêmes joueurs sans entente).
>
> - **3 joueurs, 2 complices** : un inconnu H5s garde 14,8 %, soit 44 % en lecture littérale (zone de rejet) et 61 % à joueurs égaux. Un inconnu H5 : 68 %. Un débutant H1 : 54 %.
> - **Avec le joker de défi** : 53 % pour H5s, 78 % pour H5.
> - **4 joueurs, 2 complices** : 60 % pour H5s, 92 % pour H5.
> - **4 joueurs, 3 complices** : 35 % pour H5s, 75 % pour H5, 44 % pour H1.
>
> L'entente à la table reste donc le risque de jeu le plus net à 3 joueurs. Elle fait perdre des parties au joueur honnête ; elle ne rapporte pas plus de Crédits aux complices que ce que montre la section K-64.

### 7. Les égalités

**Égalités en fin de partie, selon la mort subite**

*Part des parties qui finissent par un partage, sur les mêmes donnes (20 000 donnes en miroir).*

*Vue : Population de référence*

| Table | Sans mort subite (%) | Mort subite A (un tour) (%) | Mort subite B (deux tours au plus) (%) | ± Sans mort subite | ± Mort subite A (un tour) | ± Mort subite B (deux tours au plus) |
|---|---:|---:|---:|---:|---:|---:|
| 2 joueurs | 16,5 | 7,6 | 3,6 | 0,4 | 0,3 | 0,2 |
| 3 joueurs | 24,0 | 11,3 | 5,3 | 0,3 | 0,3 | 0,2 |
| 4 joueurs | 26,1 | 12,3 | 5,6 | 0,3 | 0,2 | 0,2 |

Repères : Excellent jusqu'à = 15 % ; Acceptable jusqu'à = 20 % ; À revoir au-delà de = 25 %.

*Vue : Débutants*

| Table | Sans mort subite (%) | Mort subite A (un tour) (%) | Mort subite B (deux tours au plus) (%) | ± Sans mort subite | ± Mort subite A (un tour) | ± Mort subite B (deux tours au plus) |
|---|---:|---:|---:|---:|---:|---:|
| 2 joueurs | 17,8 | 8,4 | 4,0 | 0,5 | 0,4 | 0,3 |
| 3 joueurs | 23,0 | 10,8 | 5,2 | 0,5 | 0,4 | 0,3 |
| 4 joueurs | 23,6 | 11,1 | 5,2 | 0,4 | 0,3 | 0,2 |

Repères : Excellent jusqu'à = 15 % ; Acceptable jusqu'à = 20 % ; À revoir au-delà de = 25 %.

*Vue : Experts*

| Table | Sans mort subite (%) | Mort subite A (un tour) (%) | Mort subite B (deux tours au plus) (%) | ± Sans mort subite | ± Mort subite A (un tour) | ± Mort subite B (deux tours au plus) |
|---|---:|---:|---:|---:|---:|---:|
| 2 joueurs | 18,7 | 8,3 | 3,6 | 0,6 | 0,4 | 0,3 |
| 3 joueurs | 22,9 | 10,5 | 5,0 | 0,5 | 0,4 | 0,2 |
| 4 joueurs | 26,5 | 12,3 | 5,9 | 0,5 | 0,3 | 0,2 |

Repères : Excellent jusqu'à = 15 % ; Acceptable jusqu'à = 20 % ; À revoir au-delà de = 25 %.

*Vue : Joueurs agressifs*

| Table | Sans mort subite (%) | Mort subite A (un tour) (%) | Mort subite B (deux tours au plus) (%) | ± Sans mort subite | ± Mort subite A (un tour) | ± Mort subite B (deux tours au plus) |
|---|---:|---:|---:|---:|---:|---:|
| 2 joueurs | 16,4 | 7,7 | 4,1 | 0,5 | 0,4 | 0,3 |
| 3 joueurs | 14,4 | 6,0 | 2,6 | 0,4 | 0,3 | 0,2 |
| 4 joueurs | 16,8 | 6,9 | 2,9 | 0,4 | 0,2 | 0,2 |

Repères : Excellent jusqu'à = 15 % ; Acceptable jusqu'à = 20 % ; À revoir au-delà de = 25 %.

*Vue : Mélange uniforme*

| Table | Sans mort subite (%) | Mort subite A (un tour) (%) | Mort subite B (deux tours au plus) (%) | ± Sans mort subite | ± Mort subite A (un tour) | ± Mort subite B (deux tours au plus) |
|---|---:|---:|---:|---:|---:|---:|
| 2 joueurs | 16,0 | 6,8 | 3,0 | 0,5 | 0,3 | 0,2 |
| 3 joueurs | 20,5 | 9,0 | 4,1 | 0,5 | 0,3 | 0,2 |
| 4 joueurs | 21,8 | 9,9 | 4,2 | 0,4 | 0,3 | 0,2 |

Repères : Excellent jusqu'à = 15 % ; Acceptable jusqu'à = 20 % ; À revoir au-delà de = 25 %.


Sans mort subite, 16,5 / 24,0 / 26,1 % des parties finissent par un partage (jusqu'à 26,5 % selon la population). Avec la mort subite A : 7,6 / 11,3 / 12,3 % (au plus 12,3 %). Avec B : 3,6 / 5,3 / 5,6 %. La mort subite est jouée dans 16,5 / 24,0 / 26,1 % des parties. Les valeurs avec A sont identiques à celles de B1 bis : la correction de K-65 ne les déplace pas.

S'y ajoutent les **parties nulles**, où personne n'a marqué le moindre point : 4,5 / 0,8 / 0,2 % des parties dans la population de référence (au plus 4,5 % selon la population). Elles n'ont ni vainqueur ni récompense de victoire, et la mort subite ne s'y joue pas. Dans toutes les parts de victoire de ce rapport, une partie nulle compte pour une part égale à chaque joueur : c'est la convention de B1 bis, gardée telle quelle.

### 8. Les durées moyennes et extrêmes

**Durée des parties : moyenne et extrêmes (mort subite A)**

*Population de référence. Les durées viennent d'un modèle de temps de réflexion par phase (hypothèse de B1 bis, inchangée), pas d'un chronométrage en jeu.*

*Vue : 2 joueurs*

| Rythme | Moyenne (s) | 95 % des parties sont plus courtes que (s) | Partie la plus longue (s) |
|---|---:|---:|---:|
| Rythme rapide | 68 | 92 | 116 |
| Rythme typique | 108 | 146 | 192 |
| Rythme lent | 135 | 181 | 220 |

Repères : Cible du protocole à deux = 120 s.

*Vue : 3 joueurs*

| Rythme | Moyenne (s) | 95 % des parties sont plus courtes que (s) | Partie la plus longue (s) |
|---|---:|---:|---:|
| Rythme rapide | 93 | 119 | 150 |
| Rythme typique | 154 | 198 | 256 |
| Rythme lent | 194 | 246 | 298 |

*Vue : 4 joueurs*

| Rythme | Moyenne (s) | 95 % des parties sont plus courtes que (s) | Partie la plus longue (s) |
|---|---:|---:|---:|
| Rythme rapide | 117 | 145 | 181 |
| Rythme typique | 197 | 245 | 310 |
| Rythme lent | 251 | 307 | 380 |

Repères : Cible du protocole à quatre = 210 s.


**Égalités, retour du mené et durées selon la variante de mort subite**

*Population de référence, variantes jouées sur les mêmes donnes.*

| Table | Variante | Égalités (%) | Mort subite jouée (%) | Retour du mené (%) | Durée moyenne (s) | Médiane (s) | 95e centile (s) | 99e centile (s) | Maximum (s) | Moyenne, rythme rapide (s) | Moyenne, rythme lent (s) | Maximum, rythme lent (s) |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2 joueurs | sans mort subite | 16,5 | 0,0 | 15,2 | 102 | 101 | 121 | 129 | 151 | 64 | 127 | 171 |
| 2 joueurs | mort subite A | 7,6 | 16,5 | 12,5 | 108 | 104 | 146 | 160 | 192 | 68 | 135 | 220 |
| 2 joueurs | mort subite B | 3,6 | 16,5 | 11,2 | 110 | 104 | 165 | 187 | 219 | 69 | 138 | 270 |
| 3 joueurs | sans mort subite | 24,0 | 0,0 | 12,6 | 143 | 143 | 167 | 177 | 208 | 86 | 182 | 243 |
| 3 joueurs | mort subite A | 11,3 | 24,0 | 9,6 | 154 | 149 | 198 | 214 | 256 | 93 | 194 | 298 |
| 3 joueurs | mort subite B | 5,3 | 24,0 | 8,4 | 157 | 149 | 219 | 242 | 299 | 95 | 199 | 354 |
| 4 joueurs | sans mort subite | 26,1 | 0,0 | 10,3 | 185 | 185 | 212 | 224 | 257 | 109 | 237 | 302 |
| 4 joueurs | mort subite A | 12,3 | 26,1 | 7,5 | 197 | 192 | 245 | 264 | 310 | 117 | 251 | 380 |
| 4 joueurs | mort subite B | 5,6 | 26,1 | 6,5 | 201 | 192 | 268 | 294 | 368 | 119 | 256 | 443 |


Au rythme typique, une partie dure en moyenne 108 / 154 / 197 secondes ; 95 % des parties durent moins de 146 / 198 / 245 secondes ; la plus longue observée 192 / 256 / 310 secondes. Avec des joueurs lents : 135 / 194 / 251 secondes en moyenne, 220 / 298 / 380 au plus. La mort subite B allonge surtout les extrêmes (219 / 299 / 368 secondes) pour un gain de quelques points d'égalités.

> **Hypothèse de conception — Durées**
>
> Ces durées sortent d'un modèle de temps de réflexion par phase, repris de B1 bis sans changement. Aucune n'a été chronométrée avec de vrais joueurs. Tous les chiffres « par heure » de la section suivante en dépendent.

### 9. Les gains de Crédits et d'XP par heure

**Crédits bruts par heure d'un joueur honnête, selon son niveau et son rythme**

*Grille 150 / 340 / 600, protection P1, adversaires de niveaux variés (6 000 parties simulées par table, 300 heures par moyenne).*

*Vue : 2 joueurs*

| Joueur suivi | Rythme lent (Crédits) | Rythme typique (Crédits) | Rythme rapide (Crédits) | ± Rythme lent | ± Rythme typique | ± Rythme rapide |
|---|---:|---:|---:|---:|---:|---:|
| Débutant prudent (H1) | 1 639 | 2 013 | 3 114 | 40 | 42 | 51 |
| Joueur occasionnel (H2) | 1 798 | 2 226 | 3 417 | 38 | 44 | 51 |
| Joueur régulier (H4) | 1 996 | 2 434 | 3 781 | 37 | 42 | 54 |
| Joueur expérimenté (H5s) | 2 100 | 2 612 | 4 046 | 38 | 42 | 54 |
| Expert qui s'est adapté (H6) | 2 031 | 2 514 | 3 843 | 38 | 44 | 55 |

Repères : Cible du protocole (Crédits bruts) = 6 500 Crédits.

*Vue : 3 joueurs*

| Joueur suivi | Rythme lent (Crédits) | Rythme typique (Crédits) | Rythme rapide (Crédits) | ± Rythme lent | ± Rythme typique | ± Rythme rapide |
|---|---:|---:|---:|---:|---:|---:|
| Débutant prudent (H1) | 1 420 | 1 853 | 2 958 | 64 | 71 | 88 |
| Joueur occasionnel (H2) | 2 032 | 2 527 | 4 129 | 69 | 79 | 96 |
| Joueur régulier (H4) | 2 144 | 2 716 | 4 461 | 56 | 67 | 92 |
| Joueur expérimenté (H5s) | 2 446 | 3 088 | 4 998 | 63 | 71 | 100 |
| Expert qui s'est adapté (H6) | 3 155 | 4 077 | 6 526 | 56 | 76 | 115 |

Repères : Cible du protocole (Crédits bruts) = 6 500 Crédits.

*Vue : 4 joueurs*

| Joueur suivi | Rythme lent (Crédits) | Rythme typique (Crédits) | Rythme rapide (Crédits) | ± Rythme lent | ± Rythme typique | ± Rythme rapide |
|---|---:|---:|---:|---:|---:|---:|
| Débutant prudent (H1) | 1 532 | 1 937 | 3 232 | 94 | 107 | 140 |
| Joueur occasionnel (H2) | 2 197 | 2 745 | 4 614 | 105 | 114 | 146 |
| Joueur régulier (H4) | 2 331 | 2 933 | 4 900 | 101 | 104 | 139 |
| Joueur expérimenté (H5s) | 2 527 | 3 206 | 5 351 | 96 | 110 | 140 |
| Expert qui s'est adapté (H6) | 3 549 | 4 404 | 7 354 | 89 | 95 | 142 |

Repères : Cible du protocole (Crédits bruts) = 6 500 Crédits.


**Crédits et XP par heure : tableau complet**

*Compte suivi. « Sans anti-entente » = protection B seule ; « avec plafond de table » = P6.*

| Niveau | Table | Rythme | Victoires (%) | Partages (%) | Parties par heure | Crédits bruts/h (P1) | ± | Crédits versés/h | XP/h | Bruts sans anti-entente | Bruts avec plafond de table |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Débutant prudent | 2 joueurs | typique | 40,9 | 10,2 | 29,9 | 2 013 | 42 | 2 013 | 705 | 2 017 | 2 013 |
| Débutant prudent | 2 joueurs | rapide | 40,9 | 10,2 | 45,7 | 3 114 | 51 | 3 114 | 925 | 3 120 | 3 114 |
| Débutant prudent | 2 joueurs | lent | 40,9 | 10,2 | 24,2 | 1 639 | 40 | 1 639 | 630 | 1 643 | 1 639 |
| Débutant prudent | 3 joueurs | typique | 21,0 | 9,3 | 21,8 | 1 853 | 71 | 1 853 | 672 | 1 863 | 1 853 |
| Débutant prudent | 3 joueurs | rapide | 21,0 | 9,3 | 35,1 | 2 958 | 88 | 2 958 | 894 | 2 958 | 2 958 |
| Débutant prudent | 3 joueurs | lent | 21,0 | 9,3 | 17,2 | 1 420 | 64 | 1 420 | 572 | 1 425 | 1 420 |
| Débutant prudent | 4 joueurs | typique | 15,7 | 8,2 | 17,1 | 1 937 | 107 | 1 937 | 675 | 1 946 | 1 937 |
| Débutant prudent | 4 joueurs | rapide | 15,7 | 8,2 | 28,2 | 3 232 | 140 | 3 226 | 947 | 3 254 | 3 228 |
| Débutant prudent | 4 joueurs | lent | 15,7 | 8,2 | 13,4 | 1 532 | 94 | 1 532 | 571 | 1 535 | 1 532 |
| Joueur occasionnel | 2 joueurs | typique | 45,5 | 8,3 | 29,8 | 2 226 | 44 | 2 226 | 747 | 2 243 | 2 226 |
| Joueur occasionnel | 2 joueurs | rapide | 45,5 | 8,3 | 45,4 | 3 417 | 51 | 3 417 | 985 | 3 430 | 3 417 |
| Joueur occasionnel | 2 joueurs | lent | 45,5 | 8,3 | 24,1 | 1 798 | 38 | 1 798 | 662 | 1 810 | 1 798 |
| Joueur occasionnel | 3 joueurs | typique | 30,1 | 9,4 | 21,6 | 2 527 | 79 | 2 527 | 807 | 2 582 | 2 527 |
| Joueur occasionnel | 3 joueurs | rapide | 30,1 | 9,4 | 34,8 | 4 129 | 96 | 4 124 | 1 127 | 4 189 | 4 125 |
| Joueur occasionnel | 3 joueurs | lent | 30,1 | 9,4 | 17,2 | 2 032 | 69 | 2 032 | 694 | 2 072 | 2 032 |
| Joueur occasionnel | 4 joueurs | typique | 24,3 | 7,5 | 17,0 | 2 745 | 114 | 2 745 | 836 | 2 767 | 2 745 |
| Joueur occasionnel | 4 joueurs | rapide | 24,3 | 7,5 | 28,3 | 4 614 | 146 | 4 566 | 1 215 | 4 672 | 4 571 |
| Joueur occasionnel | 4 joueurs | lent | 24,3 | 7,5 | 13,4 | 2 197 | 105 | 2 197 | 704 | 2 213 | 2 197 |
| Joueur régulier | 2 joueurs | typique | 50,5 | 8,0 | 30,4 | 2 434 | 42 | 2 434 | 789 | 2 482 | 2 434 |
| Joueur régulier | 2 joueurs | rapide | 50,5 | 8,0 | 46,7 | 3 781 | 54 | 3 781 | 1 058 | 3 814 | 3 781 |
| Joueur régulier | 2 joueurs | lent | 50,5 | 8,0 | 24,6 | 1 996 | 37 | 1 996 | 701 | 2 026 | 1 996 |
| Joueur régulier | 3 joueurs | typique | 31,9 | 13,8 | 21,9 | 2 716 | 67 | 2 716 | 845 | 2 779 | 2 716 |
| Joueur régulier | 3 joueurs | rapide | 31,9 | 13,8 | 35,4 | 4 461 | 92 | 4 455 | 1 193 | 4 569 | 4 457 |
| Joueur régulier | 3 joueurs | lent | 31,9 | 13,8 | 17,3 | 2 144 | 56 | 2 144 | 718 | 2 198 | 2 144 |
| Joueur régulier | 4 joueurs | typique | 24,3 | 11,0 | 17,0 | 2 933 | 104 | 2 933 | 874 | 3 010 | 2 933 |
| Joueur régulier | 4 joueurs | rapide | 24,3 | 11,0 | 28,4 | 4 900 | 139 | 4 834 | 1 269 | 5 017 | 4 840 |
| Joueur régulier | 4 joueurs | lent | 24,3 | 11,0 | 13,3 | 2 331 | 101 | 2 331 | 730 | 2 365 | 2 331 |
| Joueur expérimenté | 2 joueurs | typique | 54,4 | 8,2 | 30,1 | 2 612 | 42 | 2 612 | 824 | 2 652 | 2 612 |
| Joueur expérimenté | 2 joueurs | rapide | 54,4 | 8,2 | 46,2 | 4 046 | 54 | 4 046 | 1 111 | 4 065 | 4 046 |
| Joueur expérimenté | 2 joueurs | lent | 54,4 | 8,2 | 24,4 | 2 100 | 38 | 2 100 | 722 | 2 147 | 2 100 |
| Joueur expérimenté | 3 joueurs | typique | 37,9 | 13,0 | 21,6 | 3 088 | 71 | 3 088 | 920 | 3 268 | 3 088 |
| Joueur expérimenté | 3 joueurs | rapide | 37,9 | 13,0 | 35,0 | 4 998 | 100 | 4 968 | 1 296 | 5 232 | 4 980 |
| Joueur expérimenté | 3 joueurs | lent | 37,9 | 13,0 | 17,1 | 2 446 | 63 | 2 446 | 777 | 2 586 | 2 446 |
| Joueur expérimenté | 4 joueurs | typique | 27,9 | 11,2 | 16,9 | 3 206 | 110 | 3 206 | 928 | 3 280 | 3 206 |
| Joueur expérimenté | 4 joueurs | rapide | 27,9 | 11,2 | 28,2 | 5 351 | 140 | 5 233 | 1 349 | 5 487 | 5 233 |
| Joueur expérimenté | 4 joueurs | lent | 27,9 | 11,2 | 13,3 | 2 527 | 96 | 2 527 | 769 | 2 564 | 2 527 |
| Expert qui s'est adapté | 2 joueurs | typique | 52,3 | 5,5 | 30,4 | 2 514 | 44 | 2 514 | 805 | 2 526 | 2 514 |
| Expert qui s'est adapté | 2 joueurs | rapide | 52,3 | 5,5 | 46,3 | 3 843 | 55 | 3 843 | 1 071 | 3 860 | 3 843 |
| Expert qui s'est adapté | 2 joueurs | lent | 52,3 | 5,5 | 24,6 | 2 031 | 38 | 2 031 | 708 | 2 045 | 2 031 |
| Expert qui s'est adapté | 3 joueurs | typique | 57,8 | 8,6 | 22,1 | 4 077 | 76 | 4 077 | 1 118 | 4 613 | 4 077 |
| Expert qui s'est adapté | 3 joueurs | rapide | 57,8 | 8,6 | 35,6 | 6 526 | 115 | 6 158 | 1 534 | 7 456 | 6 104 |
| Expert qui s'est adapté | 3 joueurs | lent | 57,8 | 8,6 | 17,5 | 3 155 | 56 | 3 155 | 920 | 3 692 | 3 155 |
| Expert qui s'est adapté | 4 joueurs | typique | 42,4 | 7,7 | 17,2 | 4 404 | 95 | 4 402 | 1 168 | 4 740 | 4 404 |
| Expert qui s'est adapté | 4 joueurs | rapide | 42,4 | 7,7 | 28,6 | 7 354 | 142 | 6 635 | 1 629 | 7 980 | 6 320 |
| Expert qui s'est adapté | 4 joueurs | lent | 42,4 | 7,7 | 13,5 | 3 549 | 89 | 3 549 | 976 | 3 757 | 3 549 |


Au rythme typique, un joueur honnête, du débutant prudent au joueur expérimenté, gagne de 1 853 à 3 206 Crédits bruts par heure selon son niveau et la taille de la table ; au rythme rapide, de 2 958 à 5 351. Un expert qui s'est adapté à sa table gagne davantage : de 2 514 à 4 404 au rythme typique. L'XP va de 571 à 1 629 par heure. Le duel rapporte 59 à 106 % de la moyenne des tables à 3 et 4 : le critère « au plus 110 % » est respecté. Un débutant prudent gagne de 1 853 à 2 013 Crédits par heure selon la table : le bas de la fourchette « Débutant » de l'Économie V2 (2 000 à 3 000).

Seul un expert qui s'est adapté à sa table et joue vite dépasse la cible : 6 526 bruts à trois et 7 354 à quatre (6 158 et 6 635 versés). C'est le cas discuté au point A.

**Durée de session : Crédits versés et XP cumulés (rythme typique)**

*L'XP de la deuxième heure est plus basse : les tranches d'XP de participation sont dégressives (hypothèse de B1 bis, inchangée).*

| Niveau | Table | Parties en 15 min | Crédits, 15 min | XP, 15 min | Crédits, 30 min | XP, 30 min | Crédits, 1 h | XP, 1 h | Crédits, 2e heure | XP, 2e heure |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Débutant prudent | 2 joueurs | 7,1 | 512 | 281 | 1 034 | 482 | 2 067 | 715 | 2 109 | 422 |
| Débutant prudent | 3 joueurs | 5,1 | 446 | 216 | 958 | 424 | 1 879 | 678 | 1 927 | 386 |
| Débutant prudent | 4 joueurs | 4,0 | 427 | 184 | 910 | 385 | 1 877 | 662 | 1 986 | 484 |
| Joueur occasionnel | 2 joueurs | 7,2 | 510 | 281 | 1 066 | 488 | 2 198 | 742 | 2 218 | 444 |
| Joueur occasionnel | 3 joueurs | 5,1 | 622 | 252 | 1 218 | 475 | 2 524 | 807 | 2 589 | 518 |
| Joueur occasionnel | 4 joueurs | 3,9 | 617 | 222 | 1 360 | 475 | 2 823 | 852 | 2 782 | 644 |
| Joueur régulier | 2 joueurs | 7,3 | 576 | 298 | 1 187 | 514 | 2 446 | 791 | 2 515 | 503 |
| Joueur régulier | 3 joueurs | 5,1 | 720 | 272 | 1 414 | 515 | 2 823 | 866 | 2 860 | 572 |
| Joueur régulier | 4 joueurs | 4,0 | 719 | 242 | 1 454 | 494 | 2 918 | 871 | 2 970 | 682 |
| Joueur expérimenté | 2 joueurs | 7,2 | 619 | 304 | 1 274 | 531 | 2 576 | 817 | 2 691 | 538 |
| Joueur expérimenté | 3 joueurs | 5,1 | 756 | 278 | 1 554 | 541 | 3 130 | 928 | 3 231 | 647 |
| Joueur expérimenté | 4 joueurs | 3,9 | 801 | 259 | 1 632 | 530 | 3 224 | 932 | 3 396 | 766 |
| Expert qui s'est adapté | 2 joueurs | 7,3 | 595 | 302 | 1 234 | 524 | 2 510 | 804 | 2 558 | 512 |
| Expert qui s'est adapté | 3 joueurs | 5,1 | 1 059 | 340 | 2 051 | 644 | 3 971 | 1 096 | 4 246 | 849 |
| Expert qui s'est adapté | 4 joueurs | 4,0 | 1 106 | 321 | 2 293 | 663 | 4 336 | 1 155 | 4 219 | 932 |


**Avant et après sur les scénarios économiques de B1 bis (joueurs honnêtes)**

*Crédits bruts par heure du compte suivi. Étapes : valeur publiée par B1 bis ; même modèle rejoué ici ; passage à la mort subite A et à 3 expirations ; partages protégés (P1) ; plafond de table (P6).*

| Scénario | B1 bis publié | Même modèle rejoué | + mort subite A | + partages protégés (P1) | … versés | … XP | + plafond de table (P6) |
|---|---:|---:|---:|---:|---:|---:|---:|
| S1 deux amis honnêtes (duel) | 2 083 | 2 068 | 2 145 | 2 145 | 2 145 | 731 | 2 145 |
| S2 niveaux très différents (H5s-H1) | 2 700 | 2 846 | 2 900 | 2 900 | 2 900 | 882 | 2 900 |
| S3 expérimenté contre 3 débutants (4j) | 4 107 | 4 165 | 4 195 | 4 126 | 4 126 | 1 113 | 4 126 |
| S6 joueur honnête (compte 2) face à une paire complice (3j) | — | 978 | 1 054 | 1 054 | 1 054 | 513 | 1 054 |
| S7 serveur peu peuplé : les 3 mêmes joueurs (3j) | 2 195 | 2 186 | 2 262 | 2 270 | 2 270 | 756 | 2 270 |
| S8 deux joueurs honnêtes RAPIDES | 3 257 | 3 262 | 3 389 | 3 389 | 3 389 | 980 | 3 389 |


Sur les scénarios honnêtes de B1 bis, le passage à la configuration de travail déplace peu les gains : 2 083 → 2 145 pour deux amis en duel, 2 700 → 2 900 pour des niveaux très différents, 4 107 → 4 126 pour un joueur expérimenté contre trois débutants. La légère hausse vient surtout de parties un peu plus courtes avec la mort subite A qu'avec la B utilisée par B1 bis : il s'en joue une de plus par heure environ.

### 10. Les conséquences des connexions lentes

**Connexions lentes : part des parties où un joueur honnête est exclu**

*Joueur honnête gêné face à des joueurs sans gêne (10 000 donnes en miroir par point).*

*Vue : 2 joueurs*

| Part des décisions qu'un joueur honnête laisse expirer (connexion lente) | Exclusion à 3 expirations cumulées (hypothèse de travail) (%) | Exclusion à 2 consécutives ou 3 cumulées (règle inscrite, D-90) (%) |
|---|---:|---:|
| 2 % | 0,0 | 0,2 |
| 5 % | 0,3 | 1,5 |
| 10 % | 2,0 | 5,4 |
| 20 % | 12,8 | 21,0 |

*Vue : 3 joueurs*

| Part des décisions qu'un joueur honnête laisse expirer (connexion lente) | Exclusion à 3 expirations cumulées (hypothèse de travail) (%) | Exclusion à 2 consécutives ou 3 cumulées (règle inscrite, D-90) (%) |
|---|---:|---:|
| 2 % | 0,0 | 0,2 |
| 5 % | 0,3 | 1,4 |
| 10 % | 2,0 | 5,5 |
| 20 % | 12,1 | 20,1 |

*Vue : 4 joueurs*

| Part des décisions qu'un joueur honnête laisse expirer (connexion lente) | Exclusion à 3 expirations cumulées (hypothèse de travail) (%) | Exclusion à 2 consécutives ou 3 cumulées (règle inscrite, D-90) (%) |
|---|---:|---:|
| 2 % | 0,0 | 0,2 |
| 5 % | 0,3 | 1,4 |
| 10 % | 2,1 | 5,5 |
| 20 % | 11,8 | 19,8 |


**Connexions lentes ou instables : exclusions, part de victoire et durées**

*Le joueur gêné a le même niveau que les autres (H5s) : sa part équitable est celle de la table.*

| Table | Gêne | Décisions touchées (%) | Exclu, 3 cumulées (%) | Exclu, 2 consécutives ou 3 cumulées (%) | Part, 3 cumulées (%) | Part, 2 consécutives (%) | Part équitable (%) | Durée moyenne (s) | Durée maximale (s) |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 2 joueurs | lenteur (décisions expirées) | 2 | 0,01 | 0,24 | 49,5 | 49,5 | 50,0 | 111 | 184 |
| 2 joueurs | lenteur (décisions expirées) | 5 | 0,28 | 1,46 | 48,3 | 48,1 | 50,0 | 112 | 187 |
| 2 joueurs | lenteur (décisions expirées) | 10 | 2,05 | 5,38 | 46,5 | 45,9 | 50,0 | 112 | 187 |
| 2 joueurs | lenteur (décisions expirées) | 20 | 12,75 | 20,96 | 40,4 | 39,5 | 50,0 | 112 | 188 |
| 2 joueurs | instabilité (absences courtes) | 2 | 0,00 | 0,00 | 49,5 | 49,5 | 50,0 | 112 | 193 |
| 2 joueurs | instabilité (absences courtes) | 5 | 0,00 | 0,00 | 48,4 | 48,4 | 50,0 | 114 | 207 |
| 2 joueurs | instabilité (absences courtes) | 10 | 0,00 | 0,00 | 46,9 | 46,9 | 50,0 | 118 | 219 |
| 2 joueurs | instabilité (absences courtes) | 20 | 0,00 | 0,00 | 43,1 | 43,1 | 50,0 | 125 | 228 |
| 3 joueurs | lenteur (décisions expirées) | 2 | 0,02 | 0,23 | 32,7 | 32,7 | 33,3 | 156 | 252 |
| 3 joueurs | lenteur (décisions expirées) | 5 | 0,28 | 1,36 | 31,6 | 31,3 | 33,3 | 157 | 252 |
| 3 joueurs | lenteur (décisions expirées) | 10 | 2,02 | 5,47 | 29,4 | 28,6 | 33,3 | 158 | 252 |
| 3 joueurs | lenteur (décisions expirées) | 20 | 12,05 | 20,13 | 24,0 | 22,3 | 33,3 | 159 | 257 |
| 3 joueurs | instabilité (absences courtes) | 2 | 0,00 | 0,00 | 32,6 | 32,6 | 33,3 | 157 | 262 |
| 3 joueurs | instabilité (absences courtes) | 5 | 0,00 | 0,00 | 31,4 | 31,4 | 33,3 | 159 | 262 |
| 3 joueurs | instabilité (absences courtes) | 10 | 0,00 | 0,00 | 29,4 | 29,4 | 33,3 | 163 | 264 |
| 3 joueurs | instabilité (absences courtes) | 20 | 0,00 | 0,00 | 25,6 | 25,6 | 33,3 | 170 | 284 |
| 4 joueurs | lenteur (décisions expirées) | 2 | 0,01 | 0,21 | 24,3 | 24,2 | 25,0 | 200 | 308 |
| 4 joueurs | lenteur (décisions expirées) | 5 | 0,33 | 1,35 | 23,1 | 23,0 | 25,0 | 200 | 308 |
| 4 joueurs | lenteur (décisions expirées) | 10 | 2,13 | 5,54 | 21,2 | 20,8 | 25,0 | 201 | 316 |
| 4 joueurs | lenteur (décisions expirées) | 20 | 11,85 | 19,80 | 16,9 | 15,7 | 25,0 | 202 | 310 |
| 4 joueurs | instabilité (absences courtes) | 2 | 0,00 | 0,00 | 24,2 | 24,2 | 25,0 | 200 | 313 |
| 4 joueurs | instabilité (absences courtes) | 5 | 0,00 | 0,00 | 23,0 | 23,0 | 25,0 | 203 | 324 |
| 4 joueurs | instabilité (absences courtes) | 10 | 0,00 | 0,00 | 21,2 | 21,2 | 25,0 | 206 | 326 |
| 4 joueurs | instabilité (absences courtes) | 20 | 0,00 | 0,00 | 17,7 | 17,7 | 25,0 | 213 | 344 |


Un joueur honnête qui manque 5 % de ses décisions est exclu de 0,3 % des parties avec la règle à 3 expirations cumulées, contre 1,5 % avec la règle inscrite en D-90. À 10 % : 2,0 contre 5,4 %. À 20 % : 12,8 contre 21,0 %. Sa part de victoire baisse aussi parce que ses décisions expirées valent « croire » : 46,5 % en duel à 10 % de lenteur, 40,4 % à 20 %. Un débutant qui manque 10 % de ses décisions passe de 47,0 à 44,8 % en duel. Les absences courtes reconnues comme des déconnexions n'entraînent aucune exclusion, conformément à D-93.

**Abus du chronomètre : laisser expirer volontairement**

*X1 annonce comme H5 puis laisse expirer ses deux premières décisions ; X6 ne joue jamais. Adversaires : H5s.*

| Table | Profil | Part, 3 cumulées (%) | Part, 2 consécutives (%) | Part équitable (%) | Exclu, 3 cumulées (%) | Exclu, 2 consécutives (%) | Durée moyenne (s) |
|---|---|---:|---:|---:|---:|---:|---:|
| 2 joueurs | X1 (laisse expirer ses 2 premières décisions) | 52,0 | 36,6 | 50,0 | 0 | 50 | 122 |
| 2 joueurs | X6 (ne joue jamais) | 27,8 | 33,4 | 50,0 | 100 | 100 | 69 |
| 3 joueurs | X1 (laisse expirer ses 2 premières décisions) | 36,4 | 24,1 | 33,3 | 0 | 33 | 166 |
| 3 joueurs | X6 (ne joue jamais) | 0,6 | 0,6 | 33,3 | 100 | 100 | 141 |
| 4 joueurs | X1 (laisse expirer ses 2 premières décisions) | 27,8 | 20,6 | 25,0 | 0 | 25 | 210 |
| 4 joueurs | X6 (ne joue jamais) | 0,0 | 0,0 | 25,0 | 100 | 100 | 187 |


En duel, la « part » de 27,8 % du joueur qui ne joue jamais n'est pas un gain. Elle vient de la convention de comptage des parties nulles : quand il est exclu avant que son adversaire ait marqué (environ 56 % de ces duels), la partie est nulle, personne ne reçoit de récompense de victoire, et la statistique la compte pour moitié à chacun. Conséquence pour le joueur honnête : face à un adversaire qui abandonne sans jouer, il ne gagne que s'il a déjà marqué. Cette règle du moteur, inchangée depuis B1 bis, va dans le sens de « un joueur qui ne fait que posséder un point ne gagne jamais automatiquement » (D-93) ; son effet sur le joueur resté seul mérite d'être relu avant B2.

### 11. Les faux positifs des protections économiques

Ils sont mesurés dans la section K-64 (« Ce que les protections coûtent aux joueurs honnêtes »). En résumé : moins de 3,4 % pour les amis et les habitués, 5,2 à 10,9 % pour un bon joueur face à des débutants la première heure, et un cas extrême à 72 % (point F).

### 12. Les conséquences des corrections sur les anciens résultats

- K-65 : 342 études sur 359 identiques ; écart maximal 0,28 point ; aucun indicateur hors de son intervalle historique.
- K-64 : les scénarios honnêtes de B1 bis ne bougent presque pas (tableau « avant et après » ci-dessus) ; les scénarios d'abus par partage tombent de 7 650 à 1 530 et de 10 800 à 2 430.
- Les conclusions de B1 bis sur les égalités, les durées et le décideur tournant restent valables. En revanche les protections B et O4r qu'il recommandait ne suffisent pas, même corrigées, à tenir la cible de 6 500 face à un groupe organisé (section K-64).

### Le joker de défi à 3 joueurs

**Joker de défi à 3 joueurs, comparé à son absence**

*Part de victoire du premier joueur cité, variantes jouées sur les mêmes donnes (10 000 donnes en miroir).*

| Table (joueur suivi + adversaires) | Part sans joker (%) | Part avec joker (%) | Différence (points) | ± | Jokers joués par partie | Égalités sans (%) | Égalités avec (%) | Durée sans (s) | Durée avec (s) |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| H5s+2H1 | 51,2 | 51,4 | 0,23 | 0,09 | 0,018 | 13,5 | 13,5 | 153 | 153 |
| H5s+2pop | 35,8 | 35,9 | 0,12 | 0,10 | 0,035 | 12,2 | 12,1 | 154 | 154 |
| H1+2H5s | 20,1 | 20,0 | -0,10 | 0,09 | 0,037 | 15,3 | 15,2 | 154 | 154 |
| H0+2H5s | 70,1 | 68,6 | -1,54 | 0,14 | 0,043 | 10,0 | 9,9 | 152 | 152 |
| P3+2H5s | 73,0 | 70,8 | -2,19 | 0,17 | 0,049 | 3,6 | 3,8 | 144 | 144 |
| P1+2H5s | 6,0 | 6,1 | 0,14 | 0,06 | 0,037 | 18,1 | 18,2 | 154 | 154 |
| H1+2pop | 26,4 | 26,3 | -0,07 | 0,06 | 0,017 | 12,8 | 12,8 | 154 | 154 |
| 3H5s | 33,5 | 33,5 | 0,02 | 0,12 | 0,048 | 17,3 | 17,3 | 156 | 156 |


### Le poids de la main de départ

**Poids de la main de départ**

*Mesure littérale du protocole (la même main gagne-t-elle quel que soit le joueur qui la reçoit ?) et mesure par catégorie de main (lecture de B1 bis).*

| Joueurs | Table | Même main gagnante (%) | Attendu sans effet de la main (%) | Excès (points) | ± | Écart maximal par catégorie (points) | Part avec un brelan ou mieux (%) | Part avec cinq valeurs différentes (%) |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| H5s identiques | 2 joueurs | 49,27 | 50,00 | -0,73 | 0,82 | 1,3 | 48,7 | 49,8 |
| H5s identiques | 3 joueurs | 33,82 | 33,34 | 0,49 | 0,46 | 2,9 | 30,4 | 33,1 |
| H5s identiques | 4 joueurs | 25,71 | 25,00 | 0,71 | 0,31 | 2,4 | 22,6 | 24,3 |
| H5 identiques | 2 joueurs | 50,42 | 50,00 | 0,42 | 0,76 | 3,7 | 46,3 | 50,4 |
| H5 identiques | 3 joueurs | 35,03 | 33,33 | 1,69 | 0,42 | 6,1 | 27,2 | 36,5 |
| H5 identiques | 4 joueurs | 26,47 | 25,00 | 1,47 | 0,28 | 7,1 | 17,9 | 27,8 |
| H1 identiques | 2 joueurs | 49,42 | 50,01 | -0,59 | 0,92 | 0,8 | 49,2 | 50,4 |
| H1 identiques | 3 joueurs | 33,16 | 33,33 | -0,17 | 0,49 | 0,2 | 33,1 | 33,3 |
| H1 identiques | 4 joueurs | 25,18 | 25,00 | 0,18 | 0,31 | 0,8 | 24,5 | 25,2 |
| table variée | 2 joueurs | 49,93 | 50,00 | -0,08 | 0,84 | 0,5 | 50,4 | 50,1 |
| table variée | 3 joueurs | 32,46 | 33,33 | -0,87 | 0,44 | 0,6 | 32,9 | 33,4 |
| table variée | 4 joueurs | 23,62 | 25,00 | -1,38 | 0,27 | 0,6 | 25,6 | 25,0 |


La mesure littérale du protocole (la même main gagne-t-elle quel que soit le joueur qui la reçoit ?) donne un excès d'au plus 1,69 point : dans la cible de 5 points. La mesure par catégorie de main de B1 bis donne jusqu'à 7,1 points pour H5 à 4 joueurs et au plus 2,9 pour H5s. Les deux lectures sont montrées ; la première est celle du texte du protocole.

## Analyse de l'expérience joueur

Avis critique. Pour chaque thème : ce qui est mesuré, ce qui est une hypothèse de conception, et mon avis. Aucune simulation ne mesure le plaisir.

### Plaisir de jouer et envie de rejouer

> **Mesuré en simulation — Mesuré**
>
> Une partie dure moins de deux minutes à deux et un peu plus de trois à quatre. Chaque joueur prend 3 annonces et environ 3 décisions par partie. L'adaptation paie d'une partie à l'autre : de 48 à 73 % contre le même débutant.

> **Hypothèse de conception — Hypothèse**
>
> La revanche contre les mêmes joueurs est le vrai moteur de la rejouabilité : c'est là que l'on « lit » l'autre. La récompense de Crédits est secondaire.

Avis : le format court est un atout. Le risque est l'inverse d'un jeu trop long : une partie isolée contre des inconnus laisse peu de place à la lecture, puisque 18 % des duels ne révèlent aucune carte. Le bouton de revanche et la mémoire visuelle de la table (qui a bluffé la dernière fois) comptent donc autant que les règles.

### Compréhension des règles en moins d'une minute

> **Hypothèse de conception — Hypothèse**
>
> Les cinq phrases de D-97 et les vignettes de D-95 visent 15 à 30 secondes de lecture. Rien n'a été mesuré.

Avis : le cœur se comprend vite (poser, annoncer, croire ou défier). Trois points demandent plus d'une minute : les points secrets que l'on ne voit pas chez les autres, le fait qu'une vérité crue ne rapporte rien, et la mort subite. Chaque règle ajoutée (joker, mort subite B, avertissements d'inactivité) allonge cette liste. C'est un argument pour la mort subite A et contre le joker.

### Suspense

> **Mesuré en simulation — Mesuré**
>
> Le joueur mené après deux tours ne revient que dans 12,5 / 9,6 / 7,5 % des cas (cible du protocole : 15 à 40 %). La mort subite est jouée dans 16,5 / 24,0 / 26,1 % des parties.

Avis : avec trois tours et un point par coup, le troisième tour est souvent joué d'avance. Le suspense vient d'ailleurs : des points secrets, que personne ne connaît avant la révélation finale, et de la mort subite, qui arrive une fois sur quatre à quatre joueurs. La révélation finale de 5 à 7 secondes (D-89) porte donc une grande part de l'émotion. L'indicateur « retour du mené » restera probablement sous la cible quelle que soit la variante : il mesure mal un jeu où une partie du score est cachée.

### Intérêt des parties à 2, 3 et 4 joueurs

> **Mesuré en simulation — Mesuré**
>
> En duel, la lecture de l'adversaire paie le plus et l'équité des sièges est bonne. À 3 joueurs, le risque d'entente est le plus fort (44 % de la part équitable face à une paire). À 4 joueurs, les styles agressifs sont les plus rentables (56,7 % pour « bluffer et défier toujours ») et l'écart entre sièges est le plus grand.

Avis : les trois formats sont jouables et n'offrent pas la même expérience. Le duel est le plus « pur ». La table de quatre est la plus vivante mais aussi celle où l'on agit le moins : chaque joueur attend trois annonces sur quatre. Le décideur tournant est ce qui garde tout le monde concerné.

### Frustration liée aux défaites et aux expirations

> **Mesuré en simulation — Mesuré**
>
> Avec 3 expirations cumulées, un joueur dont 10 % des décisions expirent est exclu de 2,0 % des parties ; avec la règle inscrite, 5,4 %. Une décision expirée vaut « croire », ce qui coûte quelques points de victoire. Un débutant gagne encore 14,0 % des parties à quatre contre des experts. En duel, 4,5 % des parties se terminent sans qu'aucun point ait été marqué, donc sans vainqueur ni récompense de victoire (0,8 % à trois, 0,2 % à quatre).

Avis : la défaite est courte et sans perte de Crédits, donc peu frustrante. Trois sources de frustration existent tout de même : être exclu pour une connexion lente (d'où le point B), voir sa récompense réduite par la protection sans comprendre pourquoi (d'où le message proposé au point F), et perdre une finale contre un absent (point D).

### Interactions sociales

> **Hypothèse de conception — Hypothèse**
>
> Aucune simulation ne porte sur les échanges entre joueurs.

Avis : défier quelqu'un en face est en soi un geste social fort. Deux amis peuvent jouer ensemble presque sans frottement avec les protections (0,3 % de perte en duel). Le revers est l'entente à trois : deux amis à une table de trois désavantagent le troisième même sans le vouloir, simplement en se connaissant. Mélanger les sièges ou signaler discrètement « ces deux joueurs sont entrés ensemble » sont des pistes pour B2, pas des décisions.

### Intérêt de regarder comme spectateur

> **Hypothèse de conception — Hypothèse**
>
> D-89 fixe que les spectateurs ne voient que l'information publique.

Avis : le spectateur voit des annonces, des défis et des cartes retournées, soit environ 12,6 annonces et un défi sur quatre à une table de quatre. C'est lisible. Ce qui lui manque, c'est l'enjeu caché. La révélation finale est le moment à soigner pour lui aussi. Permettre aux spectateurs de parier entre eux reste exclu par D-01 et D-94.

### Raisons de quitter la table

> **Hypothèse de conception — Hypothèse**
>
> Liste raisonnée, non mesurée.

- **Attendre** : une table de quatre qui ne se remplit pas. L'entraînement contre Victoria (D-84) et le totem (D-91) y répondent.
- **Ne pas comprendre** pourquoi on a perdu : les points secrets rendent le résultat opaque jusqu'à la révélation.
- **Tomber sur une paire d'amis** à trois joueurs.
- **Être exclu ou pénalisé** sans faute : connexion lente, récompense réduite.
- **Avoir fait le tour** : sans série, mission ou titre lié au Bluff, la récompense seule (1 853 à 3 206 Crédits par heure) n'est pas un motif de rester. La progression prévue en D-88 compte.

## Recommandations pour les neuf arbitrages

Ce sont des recommandations. Aucune n'est validée. Elles sont à présenter une par une.

| N° | Arbitrage | Hypothèse de travail | Ce que montre B1 ter | Recommandation |
|---|---|---|---|---|
| 1 | Mort subite | A : un tour supplémentaire | Égalités de 7,6 à 12,3 % (cible ≤ 15). B gagne quelques points mais allonge les extrêmes jusqu'à 368 s | **Garder A**, sous réserve du point D |
| 2 | Exclusion pour inactivité | 3 expirations cumulées, avec avertissements | Moins de joueurs honnêtes exclus (2,0 % contre 5,4 % pour 10 % de décisions manquées) ; aucun abus rentable | **Retenir 3 cumulées**, ce qui modifie D-90 (point B) |
| 3 | Protections économiques | B et O4r, multiplicateur 0,1, à améliorer | K-64 fermé par l'extension aux partages. La cible de 6 500 n'est tenue que par un plafond de table | **Retenir P1** comme correction minimale ; **arbitrer le plafond de table** (point A) ; compteurs attachés au joueur (point I) |
| 4 | Victoires réduites | Neutres : pas de mission, de bonus du jour ni de série | Série personnelle de 59 victoires par nourrissage, 5 si seules les victoires plein tarif comptent | **Retenir le principe**. Les missions n'ont pas été simulées. Prévoir un message au joueur (point F) |
| 5 | Joker de défi à 3 | Facultatif à 3 joueurs, comparé à son absence | Utile contre une paire (44 → 53 %), négligeable ailleurs | **Maquette seulement, désactivé par défaut** ; décider après essais réels (point J) |
| 6 | Mesure de l'habileté | H5s pour l'habileté, H6 pour l'adaptation, H5 en comparaison | H5 : 50,8 % (rejet). H5s : 66,5 % mais 26,0 % contre le hasard | **Ne pas remplacer H5 par H5s.** Garder l'indicateur d'origine visible et mesurer l'adaptation (point C) |
| 7 | Grille de Crédits | 150 / 340 / 600 | 1 853 à 3 206 Crédits bruts par heure au rythme typique (jusqu'à 4 404 pour un expert adapté à sa table) ; duel à 59–106 % des autres tables | **Garder provisoirement** jusqu'à B7 |
| 8 | Identifiant unique de partie | Principe uniquement | Déjà inscrit en principe dans D-86 et D-93. Non simulé : c'est une garantie technique | **Retenir le principe** ; même durabilité pour les compteurs des protections ; stockage sur autorisation |
| 9 | Écarts résiduels | À réévaluer avant validation | Sièges à 3 et 4 ; entente à 3 ; retour du mené ; critère des profils purs contre H5 ; rapport 1,25 | **Les inscrire comme écarts connus**, pas comme points acquis (liste ci-dessous) |

### Les écarts résiduels, un par un

- **Sièges** : jusqu'à 2,99 points à 4 joueurs et 3,24 à 3 (cible 1,5 ; rejet 3). Compensé sur une série, pas sur une partie.
- **Entente à 3 joueurs** : 44 % en lecture littérale (rejet sous 50), 61 % à joueurs égaux.
- **Entente à 4 joueurs avec trois complices** : 35 % en lecture littérale.
- **Retour du mené** : 12,5 / 9,6 / 7,5 % (cible 15 à 40).
- **Profils purs contre H5** : P1 à 61,5 % et P2 à 60,1 % (seuil 55).
- **Rapport abus / légitime** : × 1,93 à × 2,63 sans plafond de table (seuil 1,25).
- **Habileté, indicateur d'origine** : 50,8 % (cible 62 à 75).

## Décisions N2, N3, N5, N7 et N8 restant à prendre

Ces décisions viennent de B0. B1 ter n'en tranche aucune ; il apporte, quand il le peut, un élément chiffré.

| Décision | Question | État | Ce que B1 ter apporte |
|---|---|---|---|
| N2 | Comment appliquer le plan d'accès aux étages : marquer les zones « libres » (réversible) ou passer leur niveau à 1 (non réversible) | Ouverte, 🔒 autorisation séparée | Rien : hors du champ des simulations |
| N3 | Neon District et The Vault restent-ils inchangés ? | Ouverte | Rien |
| N5 | Nombre de tables de bluff et placement dans le salon des cartes (1 à 6 ; recommandation de B0 : 4 tables, remplir d'abord les tables occupées) | Ouverte | Le duel paie autant que les autres tables (59 à 106 %) : rien ne pousse à fuir les grandes tables. Remplir d'abord les tables occupées réduit aussi le risque de table « entre amis » à trois |
| N7 | Effets de victoire en vente : contre des Crédits seulement, contre des Crédits et des Robux, ou pas du tout (borné par D-94) | Ouverte | Rien : aucune dépense de Crédits n'est simulée. À relier à B7 |
| N8 | Vocabulaire : principe validé en D-94, mots à choisir en B2 | Mots ouverts | Le message de réduction de récompense (point F) et les avertissements d'inactivité (point B) font partie des mots à écrire |

## Risques restants

- **Tout repose sur des joueurs simulés.** Les profils H0 à H6 sont des modèles. Le taux de défi réel des débutants est l'inconnue qui pèse le plus : s'ils défient très peu, les styles agressifs et le clic au hasard seront rentables plus longtemps que prévu.
- **Les durées sont un modèle.** Tous les chiffres par heure, donc toute la comparaison à la cible de 6 500, en dépendent.
- **La cible de 6 500 n'est garantie que par un plafond de table**, non décidé. Sans lui, la limite réelle est le plafond de 9 000 versés de l'Économie V2.
- **Les comptes complices jetables** contournent toute règle fondée sur des paires de joueurs. Seuls un plafond par compte et les limites propres à Roblox (création de comptes) y répondent.
- **Les compteurs en mémoire de serveur** annuleraient toutes les protections. Leur stockage demande une autorisation séparée.
- **L'entente à la table** (deux amis à trois joueurs) n'est pas réglée par l'économie : elle fausse le jeu, pas les gains.
- **Le faux positif contre un adversaire très faible** n'est pas résolu.
- **Les missions, le bonus du jour et la série globale sur 24 heures n'ont pas été simulés.**
- **Le moteur corrigé est un moteur de simulation.** Le moteur du jeu (B4) devra réussir les mêmes contrôles ; les 45 et 38 cas sont décrits pour être repris.
- **La suspension de reconnexion de D-93 n'est pas simulée.**
- **Aucun essai réel** : ni deux clients, ni téléphone, ni manette, ni réseau dégradé.

## Méthode, limites et reproductibilité

### Ce qui a été fait

- Copie de travail distincte : `Tests/Table de bluff/B1 ter/`. Le dossier historique `Tests/Table de bluff/B1/` n'a pas été modifié ; les fichiers d'origine utiles sont recopiés tels quels dans `reference/`.
- Moteur corrigé : `bluff.py` (K-65, règle du dernier finaliste, addition de gauche à droite pour être reproductible quelle que soit la version de Python, profils d'étude).
- Modèle économique réécrit : `eco_ter.py`. Il reproduit d'abord exactement les chiffres de B1 bis, défaut compris, puis ajoute les nouvelles protections.
- Aucun seuil du protocole n'a été modifié. Aucune valeur de l'Économie V2 n'a été modifiée : ses tranches et son plafond sont recopiés et contrôlés par un test.

### Pour tout rejouer

```
python tests_k65.py 2000
python tests_k64.py
python ter_1_k65_impact.py [dossier historique de B1]
python ter_2_k64.py 6000 300
python ter_3_campagne.py 1.0
python ter_3b_complements.py 40000
python ter_3c_reflexion.py 1.0
python ter_4_economie.py 6000 300
python rapport/construire_rapport.py
```

Les commandes se lancent depuis le dossier `B1 ter`, avec Python 3.13.17 et sans aucune bibliothèque externe. Les graines sont fixes : les résultats sont identiques d'un lancement à l'autre. L'ensemble prend environ un quart d'heure sur 12 processus. Le fichier `LISEZ-MOI.md` détaille chaque étape. Le rapport est reconstruit à partir des fichiers de `resultats/` : un chiffre du texte ne peut pas différer d'un fichier de résultats.

### Limites à connaître pour une seconde vérification

- Les profils H6i et H6r, et les profils mixtes de la décomposition, ont été créés pour cette étude. Ils ne font pas partie du protocole.
- La « meilleure manœuvre » de la section K-64 est cherchée parmi 394 manœuvres paramétrées. Un adversaire plus inventif pourrait faire mieux ; le plafond de table, lui, borne le résultat quelle que soit la manœuvre.
- Les intervalles de confiance supposent des parties indépendantes. Dans les séries de revanches, les parties d'une même série ne le sont pas tout à fait.
- Les joueurs « lents » et « instables » sont tirés au hasard décision par décision. Une vraie coupure de réseau dure plusieurs décisions de suite, ce qui rendrait la règle « 2 consécutives » encore plus sévère que mesuré.
- La lecture « à joueurs égaux » des ententes et la mesure du poids de la main par catégorie viennent de B1 bis. La lecture littérale du protocole est donnée à côté dans les deux cas.
- Une partie nulle (personne n'a marqué) compte pour une part égale à chaque joueur dans les parts de victoire : convention de B1 bis, gardée. Elle rapproche toutes les parts de la part équitable. Si q est le taux de parties nulles, les exclure déplacerait une part de (part − part équitable) × q ÷ (1 − q) : moins d'un point en duel pour q = 4,5 % et une part à moins de 20 points de l'équilibre. Cet effet n'a pas été remesuré table par table. Il explique la « part » non nulle d'un joueur inactif en duel.

### Tests automatiques K-65

**Tests automatiques de non-régression K-65 : 45 contrôles**

*Sortie du script de tests, ligne par ligne. Le détail observé est la sortie brute du script (écrite sans accents).*

| Résultat | Contrôle | Détail observé (sortie brute) |
|---|---|---|
| ✔ réussi | K-65 reproduit sur l'ancien moteur (graine 12 : finalistes [0, 2], décideur hors finale [1]) | ancien moteur : finalistes [0, 2], decideurs hors finale [1] |
| ✔ réussi | graine 12 corrigée : aucun décideur hors finale | moteur corrige : finalistes [0, 2], decideurs hors finale [] |
| ✔ réussi | déconnexion d'un finaliste (2 finalistes sur 3) : « croire », aucun éliminé sollicité | finalistes [0, 1] ; coups de la finale [(0, 1, 'croit'), (1, 0, 'croit')] ; sollicitations de l'elimine [] |
| ✔ réussi | le même cas montre le défaut sur l'ancien moteur | ancien moteur : l'elimine (siege 2) a decide [(0, 2, 'defi'), (1, 0, 'croit')] |
| ✔ réussi | déconnexion d'un finaliste (3 finalistes sur 4) : transmission à un AUTRE FINALISTE | coups de la finale [(3, 0, 'croit'), (0, 3, 'croit'), (1, 3, 'croit')] |
| ✔ réussi | le même cas montre le défaut sur l'ancien moteur | ancien moteur : [(3, 0, 'croit'), (0, 2, 'defi'), (1, 3, 'croit')] |
| ✔ réussi | finaliste absent à son annonce : ni carte ni point, non exclu, aucun éliminé sollicité | coups [(0, 1, 'croit'), (1, 0, 'abs')] ; gagnants [0] ; parts [1.0, 0.0, 0.0] |
| ✔ réussi | exclusion d'un finaliste (3e expiration) : le restant, strictement en tête, gagne ; éliminé jamais sollicité | exclus [False, True, False] ; gagnants [0] ; parts [1.0, 0.0, 0.0] ; points de mort subite [1, 0, 0] |
| ✔ réussi | exclusion d'un finaliste, restant NON en tête : sa part de partage (1/2), pas la victoire | gagnants [0] ; parts [0.5, 0.0, 0.0] ; part_reste 0.5 |
| ✔ réussi | exclusion en finale avec la règle « 2 consécutives ou 3 cumulées » : aucun éliminé sollicité | exclus [False, True, False] ; gagnants [0] ; parts [1.0, 0.0, 0.0] |
| ✔ réussi | dernier finaliste À ÉGALITÉ avec un finaliste exclu (variante B) : sa part, pas la victoire (§ 6.1, point 9) | points de mort subite [1, 1, 0] ; gagnants [0] ; parts [0.5, 0.0, 0.0] |
| ✔ réussi | l'ancien moteur donnait la victoire entière dans ce cas (écart signalé dans le rapport B1 bis) | ancien moteur : parts [1.0, 0.0, 0.0] |
| ✔ réussi | retour d'un finaliste après une absence : il reprend sa place, jugé par l'autre finaliste | coups [(0, 1, 'croit'), (1, 0, 'croit')] ; sollicitations du finaliste revenu ['dec', 'ann'] |
| ✔ réussi | retour d'un joueur éliminé pendant la finale : il reste spectateur | sollicitations de l'elimine [] |
| ✔ réussi | départ définitif d'un finaliste avant tout coup résolu : le restant reçoit sa part (1/2), pas la victoire | coups [(0, 1, 'parti')] ; parts [0.5, 0.0, 0.0] ; points de mort subite [0, 0, 0] |
| ✔ réussi | départ définitif d'un finaliste, restant strictement en tête au dernier coup résolu : victoire | points de mort subite [1, 0, 0] ; parts [1.0, 0.0, 0.0] |
| ✔ réussi | départ définitif du finaliste mené : l'autre, déjà en tête, gagne | points [0, 1, 0] ; parts [0.0, 1.0, 0.0] |
| ✔ réussi | départ définitif du finaliste qui MENAIT : le restant, mené, ne reçoit que sa part | points [0, 1, 0] ; parts [0.5, 0.0, 0.0] |
| ✔ réussi | départ d'un finaliste parmi 3 : un autre finaliste décide, l'éliminé du jeu normal reste spectateur | coups [(3, 0, 'croit'), (0, 3, 'croit')] ; gagnants [3, 0] |
| ✔ réussi | deux finalistes inactifs en même temps : aucune victoire, le dernier reçoit sa part, l'éliminé n'est pas sollicité | exclus [True, False, False] ; gagnants [1] ; parts [0.0, 0.5, 0.0] |
| ✔ réussi | expirations des deux finalistes sous le seuil d'exclusion : partage à égalité, aucun éliminé sollicité | gagnants [0, 1] ; parts [0.5, 0.5, 0.0] |
| ✔ réussi | deux finalistes sur trois exclus dans le même tour, le dernier strictement en tête : victoire | exclus [True, False, False, True] ; points [0, 1, 0, 0] ; parts [0.0, 1.0, 0.0, 0.0] |
| ✔ réussi | même cas, dernier finaliste à égalité avec un exclu (1 à 1) : sa part (1/3), pas la victoire | points [0, 1, 0, 1] ; parts [0.0, 0.333, 0.0, 0.0] |
| ✔ réussi | même cas, dernier finaliste mené : sa part (1/3), le reste n'est pas versé | points [0, 0, 0, 1] ; parts [0.0, 0.333, 0.0, 0.0] |
| ✔ réussi | égalité persistante, variante A, 2 finalistes sur 3 : 1 tour(s) puis partage, aucun prolongement | tours 1 ; coups 2 ; parts [0.5, 0.5, 0.0] |
| ✔ réussi | égalité persistante, variante A, 3 finalistes sur 4 : 1 tour(s) puis partage, aucun prolongement | tours 1 ; coups 3 ; parts [0.333, 0.333, 0.0, 0.333] |
| ✔ réussi | égalité persistante, variante A, 4 finalistes sur 4 : 1 tour(s) puis partage, aucun prolongement | tours 1 ; coups 4 ; parts [0.25, 0.25, 0.25, 0.25] |
| ✔ réussi | égalité persistante, variante A, 2 finalistes sur 2 : 1 tour(s) puis partage, aucun prolongement | tours 1 ; coups 2 ; parts [0.5, 0.5] |
| ✔ réussi | égalité persistante, variante B, 2 finalistes sur 3 : 2 tour(s) puis partage, aucun prolongement | tours 2 ; coups 4 ; parts [0.5, 0.5, 0.0] |
| ✔ réussi | égalité persistante, variante B, 3 finalistes sur 4 : 2 tour(s) puis partage, aucun prolongement | tours 2 ; coups 6 ; parts [0.333, 0.333, 0.0, 0.333] |
| ✔ réussi | égalité persistante, variante B, 4 finalistes sur 4 : 2 tour(s) puis partage, aucun prolongement | tours 2 ; coups 8 ; parts [0.25, 0.25, 0.25, 0.25] |
| ✔ réussi | égalité persistante, variante B, 2 finalistes sur 2 : 2 tour(s) puis partage, aucun prolongement | tours 2 ; coups 4 ; parts [0.5, 0.5] |
| ✔ réussi | aucun décideur admissible : le tour s'arrête, aucun éliminé ne juge, part seulement pour le restant | coups [] ; sollicitations (finaliste restant / elimine) [] / [] ; parts [0.5, 0.0, 0.0] |
| ✔ réussi | tous les autres finalistes partis au moment de décider : coup annulé, aucun éliminé ne juge, part 1/3 | coups [(3, 0, 'croit'), (0, 1, 'parti')] ; parts [0.333, 0.0, 0.0, 0.0] |
| ✔ réussi | joker de défi : jamais proposé à un éliminé pendant la finale | sollicitations de l'elimine [] |
| ✔ réussi | mode « transmission » : une décision expirée en finale ne passe jamais à un éliminé | coups [(0, 1, 'croit'), (1, 0, 'croit')] |
| ✔ réussi | le même cas montre le défaut sur l'ancien moteur | ancien moteur : [(0, 2, 'defi'), (1, 0, 'croit')] |
| ✔ réussi | invariants de la finale sur 2000 parties aléatoires (profils différents à chaque siège, absences, lenteurs, 3 et 4 joueurs) | moteur corrige : 393 morts subites jouees, 0 violation(s), 0 partie(s) ou un elimine a ete sollicite |
| ✔ réussi | les mêmes parties montrent le défaut sur l'ancien moteur | ancien moteur : 392 morts subites jouees, 53 partie(s) ou un elimine a ete sollicite ; exemples (graine, joueurs, profils) : 5064, 4 j, ['H4~lent0.2', 'P3', 'H0~instable0.1', 'P4~lent0.2'], finalistes [2, 3], intrus [1]; 5072, 4 j, ['H5s~lent0.2', 'H5', 'H1a~lent0.3', 'H5~instable0.1'], finalistes [0, 3], intrus [1] |
| ✔ réussi | non-régression : les 6 configurations de contrôle de B1 (2 400 parties) | identiques 2400 / 2400 |
| ✔ réussi | non-régression : parties sans absence ni expiration, avec et sans mort subite | identiques 10667 / 10667 (dont 1474 avec mort subite) |
| ✔ réussi | non-régression : SANS mort subite, avec absences et expirations (3 et 4 joueurs) | identiques 4000 / 4000 |
| ✔ réussi | non-régression : duel avec mort subite, absences et lenteurs ; seule la règle du dernier finaliste change des issues | 8000 parties ; 15 issue(s) changee(s) par la regle du dernier finaliste ; 0 difference(s) d'une autre nature |
| ✔ réussi | non-régression : 3 et 4 joueurs avec mort subite et lenteurs, sans absence ; même constat | 8000 parties ; 18 issue(s) changee(s) par la regle du dernier finaliste ; 0 difference(s) d'une autre nature |
| ✔ réussi | reproductibilité : séries H6 à 4 joueurs identiques à l'ancien moteur muni de la somme de gauche à droite | 200 series de 10 parties ; 0 differente(s) ; face a l'ancien moteur tel quel sous Python 3.13.17 : 4 differente(s) (information) |


### Tests automatiques K-64

**Tests automatiques K-64 : 38 contrôles**

*Sortie du script de tests, ligne par ligne. Le détail observé est la sortie brute du script (écrite sans accents).*

| Résultat | Contrôle | Détail observé (sortie brute) |
|---|---|---|
| ✔ réussi | Économie V2 recopiée sans changement (6 000 à 100 %, 50 % jusqu'à 10 000, 25 % ensuite, plafond de versement 9 000) | verse(6 500 bruts) = 6250 ; verse(14 000 bruts) = 9000 |
| ✔ réussi | K-64 reproduit sur l'ancien modèle : 3 joueurs, rythme abus | 2000 partages sur 2000 ; brut 7647.61 (attendu 7647.61) ; verse 6823.81 (attendu 6823.81) |
| ✔ réussi | modèle réécrit en mode « B1bis » : mêmes chiffres | brut [7647.61, 7647.61, 0.0] |
| ✔ réussi | partages protégés (O4r étendu) : l'abus reproduit ne dépasse plus la cible | brut par compte [1530, 1530, 0] ; verse [1530, 1530, 0] |
| ✔ réussi | K-64 reproduit sur l'ancien modèle : 3 joueurs, rythme typique | 2000 partages sur 2000 ; brut 3202.23 (attendu 3202.23) ; verse 3202.23 (attendu 3202.23) |
| ✔ réussi | modèle réécrit en mode « B1bis » : mêmes chiffres | brut [3202.23, 3202.23, 0.0] |
| ✔ réussi | partages protégés (O4r étendu) : l'abus reproduit ne dépasse plus la cible | brut par compte [1085, 1085, 0] ; verse [1085, 1085, 0] |
| ✔ réussi | K-64 reproduit sur l'ancien modèle : 4 joueurs, rythme abus | 2000 partages sur 2000 ; brut 11066.46 (attendu 11066.46) ; verse 8266.62 (attendu 8266.62) |
| ✔ réussi | modèle réécrit en mode « B1bis » : mêmes chiffres | brut [11066.46, 11066.46, 0.0, 0.0] |
| ✔ réussi | partages protégés (O4r étendu) : l'abus reproduit ne dépasse plus la cible | brut par compte [2352, 2352, 0, 0] ; verse [2352, 2352, 0, 0] |
| ✔ réussi | K-64 reproduit sur l'ancien modèle : 4 joueurs, rythme typique | 2000 partages sur 2000 ; brut 4608.00 (attendu 4608.00) ; verse 4608.00 (attendu 4608.00) |
| ✔ réussi | modèle réécrit en mode « B1bis » : mêmes chiffres | brut [4608.0, 4608.0, 0.0, 0.0] |
| ✔ réussi | partages protégés (O4r étendu) : l'abus reproduit ne dépasse plus la cible | brut par compte [1811, 1811, 0, 0] ; verse [1811, 1811, 0, 0] |
| ✔ réussi | fidélité du modèle réécrit : S1 H5s-H5s, rythme typique | brut [2234.4, 2096.8] ; victoires [13.28, 12.28] |
| ✔ réussi | fidélité du modèle réécrit : S1 H5s-H5s, rythme rapide | brut [3407.5, 3292.0] ; victoires [19.97, 19.15] |
| ✔ réussi | fidélité du modèle réécrit : S2 H5s-H1, rythme typique | brut [2852.8, 1444.4] ; victoires [18.17, 8.35] |
| ✔ réussi | fidélité du modèle réécrit : S2 H5s-H1, rythme rapide | brut [4372.9, 2225.6] ; victoires [27.91, 12.93] |
| ✔ réussi | fidélité du modèle réécrit : S3 H5s + 3 H1, rythme typique | brut [4262.8, 2320.3, 1631.7, 1732.2] ; victoires [6.4, 3.29, 2.23, 2.3] |
| ✔ réussi | fidélité du modèle réécrit : S3 H5s + 3 H1, rythme rapide | brut [6749.3, 3771.3, 2775.0, 2980.3] ; victoires [10.46, 5.38, 3.71, 4.08] |
| ✔ réussi | fidélité du modèle réécrit : S6 X4 X4 + H5s, rythme typique | brut [3009.3, 2875.9, 1184.7] ; victoires [6.88, 6.63, 2.59] |
| ✔ réussi | fidélité du modèle réécrit : S6 X4 X4 + H5s, rythme rapide | brut [4862.3, 4612.3, 1809.8] ; victoires [11.4, 10.73, 3.95] |
| ✔ réussi | fidélité du modèle réécrit : S7 H2 H4 H5s, rythme typique | brut [2163.1, 2277.7, 2845.5] ; victoires [5.49, 5.62, 7.28] |
| ✔ réussi | fidélité du modèle réécrit : S7 H2 H4 H5s, rythme rapide | brut [3464.1, 3722.0, 4553.1] ; victoires [8.87, 9.18, 11.57] |
| ✔ réussi | un partage isolé entre joueurs sans historique est payé en entier | brut [170.0, 170.0, 0.0] |
| ✔ réussi | duel : le partage (aucun perdant) n'est jamais réduit par la protection anti-entente | 51 partages ; brut [3825.0, 3825.0] |
| ✔ réussi | partages répétés au détriment du même joueur : pleins 5 fois, puis payés 10 % | 45 parties ; brut 1530 (attendu 1530) |
| ✔ réussi | l'ancien modèle payait tous ces partages en entier (défaut K-64) | brut 7650 |
| ✔ réussi | alternance de victoires et d'égalités : un seul compteur, chaque complice perd plus de la moitié de son gain | avant [6052, 3740, 0] ; apres [2686, 1139, 0] |
| ✔ réussi | égalités légitimes dans une table équilibrée : aucune récompense réduite | partages [7.0, 7.0, 8.0] ; reduits [0.0, 0.0, 0.0] |
| ✔ réussi | total versé ≤ palier : 4 joueurs, ('partage', (0, 1, 2)) | base distribuee [200.0, 200.0, 200.0, 0.0] sur 600 |
| ✔ réussi | total versé ≤ palier : 3 joueurs, ('partage', (0, 1)) | base distribuee [170.0, 170.0, 0.0] sur 340 |
| ✔ réussi | total versé ≤ palier : 4 joueurs, ('seul', (2,)) | base distribuee [0.0, 0.0, 200.0, 0.0] sur 600 |
| ✔ réussi | total versé ≤ palier : 3 joueurs, ('seul', (0,)) | base distribuee [170.0, 0.0, 0.0] sur 340 |
| ✔ réussi | dernier finaliste sans avance stricte : sa part (170), pas une victoire | brut [170.0, 0.0, 0.0] ; victoires [0.0, 0.0, 0.0] |
| ✔ réussi | victoires réduites neutres : missions et séries n'avancent que sur les victoires à plein tarif | 30 victoires ; 5 comptent pour les missions ; serie brute 30 ; serie neutre 5 |
| ✔ réussi | fenêtre glissante de 60 min : les victoires de plus d'une heure ne comptent plus | 6 victoires en 10 min : 6 comptees a 10 min, 4 a 61 min 40 s, 0 a 70 min |
| ✔ réussi | changement de serveur toutes les 5 parties : sans effet si les compteurs suivent le joueur, contournement complet sinon | compteurs dans le profil : brut 1425 ; dans la memoire du serveur : brut 7500 |
| ✔ réussi | plafond horaire de la table (6 500 bruts, puis 10 %) : le compte ne dépasse la cible que de 10 % de l'excédent | base gagnee 16200 ; brut 6966 |



---

*Étude B1 ter du 17/12/2026, faite sur le PC dans une copie de travail distincte (`Tests/Table de bluff/B1 ter/`). Les dossiers historiques B0, B1 et B1 bis ne sont pas modifiés. Tous les chiffres de cette page sont tirés par le script `rapport/construire_rapport.py` des fichiers du dossier `resultats/` ; aucun n'est saisi à la main. Simulations hors du jeu : aucun profil, aucune donnée réelle, aucun changement de l'Économie V2.*
