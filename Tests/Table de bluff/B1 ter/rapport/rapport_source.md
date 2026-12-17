sur: GRAND CASINO · Table de bluff · Étude B1 ter · 17 décembre 2026
titre: Vérification approfondie et correction des simulations avant B2
chapo: Ce rapport contrôle les décisions D-82 à D-99, corrige dans les simulations les deux défauts K-64 et K-65, rejoue une campagne complète dans la configuration de travail et dit ce qui reste à arbitrer. Tout est simulé hors du jeu, en Python. Rien n'a été fait dans Roblox Studio, rien n'a été programmé pour le jeu, et rien n'est validé par ce document.
pastilles: **Simulations hors du jeu** ; **Aucune décision validée** par ce rapport ; Python [[python]] ; [[nb_etudes]] + [[nb_etudes_reflexion]] études ; Tests K-65 : [[t65_ok]] sur [[t65_n]] ; Tests K-64 : [[t64_ok]] sur [[t64_n]] ; B1 et B1 bis conservés intacts
pied: Étude B1 ter du 17/12/2026, faite sur le PC dans une copie de travail distincte (`Tests/Table de bluff/B1 ter/`). Les dossiers historiques B0, B1 et B1 bis ne sont pas modifiés. Tous les chiffres de cette page sont tirés par le script `rapport/construire_rapport.py` des fichiers du dossier `resultats/` ; aucun n'est saisi à la main. Simulations hors du jeu : aucun profil, aucune donnée réelle, aucun changement de l'Économie V2.
---corps---
## L'essentiel en une page {#essentiel}

{chapo} Cette première section suffit pour décider. Les suivantes donnent les preuves, pour vous et pour une seconde vérification.

::tuiles::
- [[t65_ok]] / [[t65_n]] | Contrôles automatiques K-65 réussis | Plus aucun joueur éliminé n'agit pendant la finale
- [[t64_ok]] / [[t64_n]] | Contrôles automatiques K-64 réussis | Les récompenses partagées n'échappent plus à la protection
- [[rejeu_identiques]] / [[rejeu_total]] | Études de B1 bis identiques après correction | Les [[rejeu_changes]] autres bougent d'au plus [[rejeu_ecart]] point
- [[pa2_p0_4]] → [[pa2_p1_4]] | Abus K-64 à 4 joueurs, Crédits bruts par heure | Avant puis après la correction (cible du protocole : 6 500)
- [[ad_p1_4]] | Crédits bruts par heure encore accessibles à un groupe organisé, à 4 | Par une autre manœuvre : la cible n'est pas garantie
- [[h5_h1]] % | Habileté, indicateur d'origine (H5 contre H1) | Cible 62 à 75 % : zone de rejet

> [!simple] Ce qu'il faut retenir
> - **K-65 est corrigé et verrouillé.** Dans l'ancien moteur, quand un finaliste était absent pendant la mort subite, sa décision pouvait passer à un joueur déjà éliminé. Cela arrivait dans [[k65_def_min]] à [[k65_def_max]] % des parties à 3 ou 4 joueurs dès qu'un joueur avait une connexion instable. Désormais seuls les finalistes agissent.
> - **K-64 est corrigé et verrouillé.** Deux complices qui se partageaient la première place à chaque partie échappaient à la protection contre les ententes : [[pa2_p0_3]] Crédits bruts par heure à 3 joueurs, [[pa2_p0_4]] à 4. Une fois les partages traités comme des victoires : [[pa2_p1_3]] et [[pa2_p1_4]].
> - **Les anciens résultats tiennent.** [[rejeu_identiques]] des [[rejeu_total]] études de B1 bis sont identiques au chiffre près avec le moteur corrigé ; les [[rejeu_changes]] autres bougent d'au plus [[rejeu_ecart]] point, toujours à l'intérieur de leur marge d'erreur.
> - **La cible de 6 500 Crédits bruts par heure n'est pas tenue par cette seule correction.** Un groupe organisé qui fait gagner un compte « juste sous le seuil » obtient encore [[ad_p1_2]], [[ad_p1_3]] et [[ad_p1_4]] Crédits bruts par heure à 2, 3 et 4 joueurs. Aucune règle fondée sur « qui bat qui » ne ferme cette porte sans punir les bons joueurs honnêtes. Seul un plafond par compte, propre à la table, tient la cible. C'est votre arbitrage principal.
> - **Le jeu récompense l'observation, pas une recette.** Aucun style fixe ne domine : c'est un « pierre-feuille-ciseaux ». L'expert de référence H5 ne bat un débutant prudent que [[h5_h1]] fois sur 100. Mais un joueur qui regarde ses adversaires gagne nettement : [[iso_h6r_h1_2]] % dès une seule partie, [[h6_h1_2_m]] % après cinq parties contre le même débutant.
> - **Cliquer au hasard n'est pas une bonne stratégie, mais ce n'est pas non plus une stratégie perdante contre des joueurs inattentifs.** Un joueur au hasard obtient [[h0_pop_2]] % en duel contre la population simulée. Il s'effondre dès qu'un adversaire s'en aperçoit : il ne lui reste que [[h0_vs_h6r_2]] % face à un joueur attentif, et [[m_h0_p2]] % face à « dire vrai et défier toujours ».
> - **Un débutant garde de vraies chances** : [[h1_exp_2]] à [[h1_deb_2]] % en duel, [[h1_exp_4]] à [[h1_deb_4]] % à quatre (part équitable : 25 %).
> - **Égalités et durées sont dans les cibles** avec la mort subite A : [[eg_A_2]], [[eg_A_3]] et [[eg_A_4]] % d'égalités ; [[dur_A_2]] secondes en moyenne à deux, [[dur_A_4]] à quatre.
> - **Trois écarts restent ouverts** : l'équité des sièges à 4 joueurs (jusqu'à [[sie_h5s_4_0]] points), la résistance à une paire de complices à 3 joueurs ([[e3_lit]] % de la part équitable), et le retour du joueur mené ([[ret_A_4]] à [[ret_A_2]] %).

::g verdict::

### Ce qui est testé, simulé, supposé ou non vérifié

| Nature | Ce que cela couvre | Fiabilité |
|---|---|---|
| **Testé automatiquement** | Les [[t65_n]] contrôles de la finale (K-65) et les [[t64_n]] contrôles économiques (K-64) : chaque cas demandé est rejoué à chaque lancement du script | Preuve directe, sur le moteur de simulation seulement |
| **Mesuré en simulation** | Parts de victoire, égalités, sièges, ententes, effets des protections : des joueurs simulés jouent des dizaines de milliers de parties | Solide pour comparer deux règles ; dépend des profils de joueurs simulés |
| **Hypothèse de modèle** | Les temps de réflexion (donc les durées et les Crédits par heure), la composition de la population de joueurs, le barème d'XP de participation | Repris de B1 bis sans changement ; jamais chronométré avec de vrais joueurs |
| **Non vérifié** | Le comportement de vrais joueurs, le plaisir de jeu, la compréhension des règles, le réseau réel, tout ce qui touche Roblox Studio | À établir par des essais réels, à partir de B4 |

> [!attention] Aucune validation
> Les neuf points de la configuration de travail restent des hypothèses. Les recommandations de ce rapport sont des recommandations. Aucune n'a été inscrite dans les décisions validées.

## Ce qui demande votre arbitrage {#arbitrages}

{chapo} Dix points, classés du plus lourd au plus léger. Pour chacun : le constat chiffré, les options, et une recommandation qui n'engage que moi.

### A. La cible de 6 500 Crédits : repère d'équilibrage ou plafond réel ?

> [!mesure] Constat
> La cible de 6 500 est une valeur du protocole, exprimée en Crédits **bruts** par heure et par compte. Aucun code ne l'applique aujourd'hui. Le plafond de l'Économie V2 est autre chose : 9 000 Crédits **versés** sur 60 minutes glissantes, appliqué par le serveur à tout le casino.
>
> Avec la protection corrigée (P1), un groupe organisé obtient encore [[ad_p1_2]] / [[ad_p1_3]] / [[ad_p1_4]] Crédits bruts par heure (2 / 3 / 4 joueurs), soit [[ad_p1_2_v]] / [[ad_p1_3_v]] / [[ad_p1_4_v]] versés. Un plafond propre à la table (P6) ramène tout le monde à 6 500 bruts, soit 6 250 versés.
>
> Mais un très bon joueur honnête et rapide dépasse déjà la cible sans tricher : [[eco_h6_3_r]] Crédits bruts par heure à 3 joueurs et [[eco_h6_4_r]] à 4 pour un expert qui s'est adapté à sa table. Avec le plafond de table, il tombe à [[eco_h6_3_r_p6]] et [[eco_h6_4_r_p6]].

> [!arbitrage] Options
> - **Option 1 — Pas de plafond de table.** La cible reste un repère. Le plafond de 9 000 versés de l'Économie V2 est le seul garde-fou absolu : aucun compte ne reçoit davantage, quelle que soit la manœuvre.
> - **Option 2 — Plafond de table strict à 6 500 bruts par heure et par compte.** La cible devient une règle. Coût : un très bon joueur honnête perd jusqu'à [[fp_ada_3deb_r_p6]] % de ses gains de la première heure à la table la plus favorable.
> - **Option 3 — Plafond de table souple** (au-delà de 6 500, gains payés 10 %). Intermédiaire : [[ad_p5_2]] / [[ad_p5_3]] / [[ad_p5_4]] bruts pour un groupe organisé.
>
> Recommandation (non validée) : l'option 2 ou 3 si vous tenez à la cible, car aucune autre mesure ne la garantit. À défaut, dire clairement que 6 500 est un repère et que la limite réelle est celle de l'Économie V2. Dans les deux cas, cela relève de B7 (économie) et demande une autorisation séparée.

### B. L'exclusion pour inactivité : la règle inscrite en D-90 ou l'hypothèse de travail ?

> [!mesure] Constat
> D-90 inscrit « 2 expirations consécutives ou 3 cumulées : exclusion ». L'hypothèse de travail n° 2 est « 3 expirations cumulées, avec avertissements ». Un joueur honnête dont la connexion lui fait manquer 10 % de ses décisions est exclu de [[cx_t_10_2]] % des parties avec 3 cumulées, contre [[cx_c_10_2]] % avec la règle inscrite. À 20 % : [[cx_t_20_2]] % contre [[cx_c_20_2]] %.
>
> Laisser expirer exprès n'est pas rentable avec 3 cumulées : un joueur qui laisse filer ses deux premières décisions obtient [[x1_t_2]] / [[x1_t_3]] / [[x1_t_4]] % de victoires, contre [[x1_base_2]] / [[x1_base_3]] / [[x1_base_4]] % s'il joue normalement.

> [!arbitrage] Options
> - **Garder D-90** tel qu'inscrit.
> - **Modifier D-90** : exclusion à 3 expirations cumulées seulement, avertissement dès la première.
>
> Recommandation (non validée) : modifier D-90. La règle à 3 cumulées exclut nettement moins de joueurs honnêtes ([[cx_t_05_2]] % contre [[cx_c_05_2]] % pour 5 % de décisions manquées) et ne crée pas d'abus rentable. La question Q-13 (compteur commun aux annonces et aux décisions) reste ouverte : les deux règles ont été simulées avec un compteur commun, un compteur séparé n'a pas été simulé.

### C. Comment mesurer l'habileté (arbitrage 6, D-98)

> [!mesure] Constat
> L'indicateur d'origine (H5 contre H1 en duel) donne [[h5_h1]] % ± [[h5_h1_ic]] : zone de rejet. Avec H5s, il donne [[h5s_h1]] % : dans la cible. Mais H5s perd contre un joueur au hasard ([[h5s_h0]] %) et contre un joueur qui bluffe toujours ([[m_h5s_p3]] %). Changer d'instrument de mesure produit donc le même effet que déplacer un seuil.

> [!arbitrage] Options
> - **Remplacer H5 par H5s** comme mesure officielle (hypothèse de travail n° 6).
> - **Garder l'indicateur d'origine visible et lui ajouter une mesure d'adaptation** : un joueur attentif contre un débutant prudent et contre un joueur au hasard, sur une partie puis sur une série.
>
> Recommandation (non validée) : la seconde. Le résultat honnête est que le jeu ne récompense pas une recette fixe, mais récompense fortement l'attention : [[iso_h6r_h1_2]] % en une partie, [[h6_h1_2_m]] % après cinq parties contre un débutant ; [[iso_h6r_h0_2]] % puis [[h6_h0_2_m]] % contre un joueur au hasard. C'est conforme à « facile à comprendre, difficile à maîtriser », mais ce n'est pas ce que mesurait le seuil d'origine.

### D. Un finaliste absent pendant la mort subite (D-93, K-65)

> [!mesure] Constat
> Une fois K-65 corrigé, plus aucun éliminé n'intervient. Reste le cas du finaliste lui-même absent : sur [[abs_total]] finales simulées avec un finaliste absent au moins une fois, le joueur présent gagne dans [[abs_present]] % des cas, la récompense est partagée dans [[abs_partage]] %, et **l'absent gagne encore dans [[abs_absent]] %** des cas.
>
> J'ai dû retenir une lecture pour le « dernier finaliste encore présent » : il ne gagne que s'il est **strictement en tête** de la mort subite ; sinon il reçoit sa part de partage et le reste n'est pas versé. Cette lecture applique « un joueur qui ne fait que posséder un point ne gagne jamais automatiquement » (D-93). Elle n'est écrite nulle part mot pour mot.

> [!arbitrage] Options
> - Confirmer ou corriger la lecture « avance stricte, sinon part de partage ».
> - Pour le finaliste absent : garder la décision par défaut « croire » (simulé ici) ; ou suspendre la finale le temps de la reconnexion prévue par D-93 ; ou déclarer forfait l'absent en finale.
>
> Recommandation (non validée) : confirmer la lecture stricte, et suspendre la finale pendant le délai de reconnexion de D-93 plutôt que de la jouer sans lui. La suspension n'a pas été simulée : en duel, les chiffres ci-dessus décrivent donc le cas le moins favorable.

### E. La série personnelle peut-elle donner une récompense ? (D-88)

> [!mesure] Constat
> D-88 dit que la série personnelle « progresse même contre les mêmes adversaires ». Un compte nourri par des complices atteint ainsi [[sens_serie_2]] victoires de suite en une heure en duel ([[sens_serie_3]] à trois, [[sens_serie_4]] à quatre), alors que ses Crédits tombent à [[sens_p1_2]] par heure. Si l'on ne compte que les victoires payées plein tarif (hypothèse de travail n° 4), la série s'arrête à [[sens_serie_adm_2]].

> [!arbitrage] Question
> La série personnelle reste-t-elle un simple affichage, sans titre, classement, mission ni récompense ? D-88 réserve déjà les missions de série à la série globale ; il reste à dire que rien d'autre ne s'appuiera sur la série personnelle.
>
> Recommandation (non validée) : oui, affichage seulement. Sinon elle devient le moyen le plus simple de fabriquer un record.

### F. Les faux positifs de la protection contre les ententes

> [!mesure] Constat
> La protection O4r réduit à 10 % les gains d'un compte qui a déjà battu 6 fois le même adversaire dans l'heure en gagnant au moins 90 % de leurs parties. Pour les joueurs honnêtes ordinaires, le coût est faible : au plus [[fp_amis_duel]] % pour deux amis en duel, [[fp_habitues]] % pour des habitués d'un serveur peu peuplé, [[fp_exp_deb]] % pour un joueur expérimenté face à un débutant.
>
> Mais un joueur qui écrase honnêtement un adversaire très faible est traité comme un tricheur : face à un adversaire qui joue au hasard pendant toute une heure, un expert adapté perd [[fp_ada_hasard]] % de ses gains la première heure et [[fp_ada_hasard_e]] % ensuite. Ce défaut existait déjà dans B1 bis ; la correction de K-64 ne l'aggrave pas.

> [!arbitrage] Question
> Acceptez-vous ce cas limite ? Le jeu ne peut pas distinguer « je bats toujours ce joueur parce qu'il joue très mal » de « ce compte me laisse gagner ». Les protections plus strictes coûtent davantage aux honnêtes : jusqu'à [[fp_p2_max]] % pour P2 et [[fp_p3_max]] % pour P3 la première heure, jusqu'à [[fp_p4_max]] % pour P4 en régime établi.
>
> Recommandation (non validée) : accepter, à condition d'afficher au joueur un message neutre quand une récompense est réduite (« gains réduits contre le même adversaire, changez de table »). Le multiplicateur de 0,1 peut rester une valeur de travail jusqu'à B7.

### G. L'équité des sièges à 3 et 4 joueurs (arbitrage 9, D-97)

> [!mesure] Constat
> Entre joueurs identiques, l'écart à la part équitable atteint [[sie_h5s_4_0]] points ± [[sie_h5s_4_ic]] à 4 joueurs (H5s) et [[sie_h5_3_1]] points à 3 joueurs dans un des deux sens de rotation (H5). La cible est 1,5 point, le rejet au-delà de 3. Dans la population de référence l'écart est faible ([[sie_pop_max]] point au plus). Comme le siège de départ change à chaque partie, l'avantage tourne : sur une série de parties à la même table, il se compense.

> [!arbitrage] Options
> - **Tolérer** pour le prototype, en gardant la mesure ouverte (choix de travail actuel).
> - **Chercher une autre rotation** en B2, par exemple en changeant le rôle du dernier annonceur.
>
> Recommandation (non validée) : tolérer, mais l'écrire comme un écart connu, pas comme un point acquis.

### H. Relire D-82 à D-98 (Q-14) et préciser le statut de D-86

> [!mesure] Constat
> Ces décisions ont été inscrites d'après la transmission du Mac, pas d'après vos mots. Leur contrôle un par un ne montre aucune contradiction avec les simulations, mais quatre d'entre elles portent une réserve : D-86 (le choix C5 est « provisoire » dans son ensemble, et ses principes T1 à T6 portent une marque « ✅ principe » que la légende de la transmission ne définit pas), D-88 (voir E), D-90 (voir B) et D-93 (voir D).

> [!arbitrage] Question
> Confirmez-vous D-82 à D-98 telles qu'inscrites, sous réserve des points B, D et E ? Et les principes T1 à T6 de D-86 sont-ils définitifs ?

### I. Où sont gardés les compteurs des protections (🔒 stockage)

> [!mesure] Constat
> Si les compteurs suivent le joueur d'un serveur à l'autre, changer de serveur ne sert à rien : [[dep_profil_2]] Crédits bruts par heure en duel pour un nourrissage, [[dep_profil_4]] à quatre. S'ils restent dans la mémoire du serveur, changer de serveur toutes les cinq parties annule toute la protection : [[dep_serveur_2]] et [[dep_serveur_4]]. Changer de complices toutes les cinq parties contourne aussi toutes les règles « qui bat qui » ([[dep_frais_4]] à quatre) ; seul le plafond de table résiste ([[dep_frais_4_p6]]).

> [!arbitrage] Question
> Rien à décider maintenant : c'est une réalisation technique soumise à votre autorisation séparée. À retenir pour B3 : les compteurs des protections doivent avoir la même durabilité que l'identifiant unique de partie.

### J. Le joker de défi à 3 joueurs (arbitrage 5)

> [!mesure] Constat
> Le joker sert surtout contre une paire de complices : la part du joueur honnête passe de [[e3_avec]] à [[e3j_avec]] % (de [[e3_lit]] à [[e3j_lit]] % de sa part équitable). Ailleurs son effet est négligeable : il est joué [[jk_min]] à [[jk_max]] fois par partie par les joueurs simulés, sans effet mesurable sur les égalités ni sur les durées.

> [!arbitrage] Options
> Le proposer en option à 3 joueurs (hypothèse de travail de cette étude), le garder en maquette seulement et désactivé par défaut (votre choix de travail précédent, non validé), ou l'abandonner pour garder des règles plus courtes.
>
> Recommandation (non validée) : en maquette seulement, désactivé par défaut, et seulement s'il s'explique en une phrase à la table. Son intérêt réel dépend de vrais joueurs, pas des profils simulés.

## Vérification des décisions D-82 à D-99 {#decisions}

{chapo} Chaque décision a été relue dans la note « Décisions validées » et comparée à la transmission C1 à C15, au rapport B1 bis et aux nouvelles mesures. « Cohérente » veut dire : aucune contradiction trouvée. Cela ne remplace pas votre relecture (Q-14).

| Décision | Objet | Contrôle | Lecture |
|---|---|---|---|
| D-82 | Moteur indépendant `TablesCroupier` | Confirme l'option B de D-81, validée par vous sur le PC. Aucun lien avec les simulations | ✔ cohérente |
| D-83 | Salon des cartes du 2e étage | Emplacement inscrit ; nombre de tables et placement restent ouverts (N5). Déplacements soumis à autorisation | ✔ cohérente |
| D-84 | Entraînement contre Victoria, sans récompense | Confirmée par votre message du 17/12/2026 | ✔ confirmée par vous |
| D-85 | Paquet de 32 cartes | Le complément « 24 cartes et mains échangées écartés » vient du rapport B1 bis, pas d'une phrase de vous | ✔ cohérente, complément à confirmer |
| D-86 | Cadre des récompenses | C5 est « provisoire » dans son ensemble ; seuls les éléments marqués ✅ sont inscrits. Les principes T1 à T6 portent « ✅ principe », marque absente de la légende. L'identifiant de partie y figure déjà | ▲ statut à préciser (point H) |
| D-87 | Égalités : deux critères puis partage | Le moteur applique bien score total, puis bluffs démasqués, puis partage d'une seule récompense. La mort subite n'est pas inscrite (arbitrage 1) | ✔ cohérente |
| D-88 | Séries et statistiques | La série personnelle progresse contre les mêmes adversaires : [[sens_serie_2]] victoires de suite en une heure par nourrissage | ▲ à préciser (point E) |
| D-89 | Affichage des points, révélation finale | Sans lien direct avec les simulations. Conséquence mesurée : peu d'information en une partie ([[info_rev_2]] carte révélée par adversaire en duel) | ✔ cohérente |
| D-90 | Chronomètre et inactivité | Inscrit « 2 consécutives ou 3 cumulées » ; l'hypothèse de travail est « 3 cumulées ». Compteur commun signalé provisoire (Q-13) | ▲ écart avec l'hypothèse de travail (point B) |
| D-91 | Totem et guidage | Sans lien avec les simulations | ✔ cohérente |
| D-92 | Maîtres de jeu, Victoria | Sans lien avec les simulations | ✔ cohérente |
| D-93 | Déconnexions | « Un joueur qui ne fait que posséder un point ne gagne jamais automatiquement » : appliqué par la correction K-65 avec une lecture stricte. Le finaliste absent gagne encore [[abs_absent]] % des finales concernées | ▲ lecture à confirmer (point D) |
| D-94 | Hasard et conformité | La mort subite se joue, elle ne tire rien au sort. Les réductions de récompense suivent des règles fixes. Aucune mise dans aucun scénario simulé | ✔ cohérente |
| D-95 | Apprentissage | « Aucune probabilité » dans les conseils en partie. Or le savoir-faire qui compte le plus est de défier au bon moment : le tutoriel devra l'enseigner sans chiffres | ✔ cohérente, point d'attention |
| D-96 | Huit valeurs libres | Confirmée par votre message du 17/12/2026 | ✔ confirmée par vous |
| D-97 | Règles et décideur tournant | Règles simulées conformes. Écart de sièges mesuré jusqu'à [[sie_h5s_4_0]] points à 4 joueurs. Mort subite non inscrite | ▲ écart mesuré (point G) |
| D-98 | Méthode de simulation | Seuils conservés : aucun n'a été modifié dans B1 ter. H5 conservé. « Mesurer l'habileté avec H5s » n'est pas inscrit (arbitrage 6) | ✔ cohérente (point C) |
| D-99 | Reprise sur le PC | Vos messages, cités mot pour mot. Dernier commit vérifié sur GitHub avant l'étude, dépôt propre | ✔ vérifiée |

### Q-13 : le compteur d'inactivité commun

La transmission dit « principe validé », le rapport B1 bis dit « provisoire ». B1 ter n'apporte pas de preuve nouvelle : toutes les simulations utilisent un compteur commun aux annonces et aux décisions, et aucune ne compare un compteur séparé. Le point reste ouvert et se règle en même temps que le point B.

### Q-14 : la fidélité des décisions D-82 à D-98

Aucune contradiction n'a été trouvée entre ces décisions et les mesures. Trois d'entre elles sont définitives sans réserve parce que vous les avez confirmées vous-même (D-84, D-96, et l'accès aux étages rappelé en D-83). Les autres reposent sur la transmission. Les quatre réserves sont listées au point H. Aucune recommandation n'a été transformée en décision.

## Correction de K-65 : la finale réservée aux finalistes {#k65}

{chapo} Règle visée : aucun joueur éliminé ne doit pouvoir influencer la finale.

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

::g k65_defaut::

::g k65_cas::

> [!mesure] Lecture
> En duel le défaut ne pouvait pas se produire. À 3 et 4 joueurs, il touchait [[k65_def_min]] à [[k65_def_max]] % des parties dès qu'un joueur était instable, soit [[k65_defms_min]] à [[k65_defms_max]] % des morts subites. La correction change l'issue d'au plus [[k65_issues_max]] % des parties. Avec des joueurs seulement lents (sans déconnexion), aucun éliminé n'était sollicité ; seule la règle du dernier finaliste change quelques issues (au plus [[k65_issues_lent_max]] % des parties).

### Effet sur les anciens résultats

::g k65_rejeu::

Les [[rejeu_total]] études rejouables de B1 bis ont été relancées avec le moteur corrigé : [[rejeu_identiques]] sont identiques au chiffre près, [[rejeu_changes]] changent. Sur [[rejeu_indic]] indicateurs comparés, [[rejeu_indic_diff]] diffèrent ; le plus grand écart est de [[rejeu_ecart]] point et aucun ne sort de l'intervalle de confiance historique ([[rejeu_hors]]). Les études modifiées sont toutes des études de connexion lente ou instable, là où la finale pouvait être perturbée. Deux fichiers économiques de B1 bis ne sont pas rejouables tels quels ; ils sont traités par la comparaison « avant et après » de la section économie.

> [!attention] Limites de la correction
> - Elle porte sur le moteur de **simulation**. Le futur moteur du jeu (B4) devra reprendre les mêmes contrôles.
> - La suspension de 30 secondes prévue par D-93 quand il ne reste qu'un joueur connecté n'est pas simulée.
> - Un finaliste absent peut encore gagner ([[abs_absent_duel]] % des finales concernées en duel, [[abs_absent_multi]] % à 3 et 4 joueurs) : c'est le point D.

## Correction de K-64 : les récompenses partagées {#k64}

{chapo} Objectif : limiter les abus sans pénaliser excessivement les joueurs honnêtes.

### Le défaut

La protection contre les ententes de B1 bis (appelée O4r) comptait les **victoires** d'un compte contre un même adversaire. Une première place **partagée** n'était pas une victoire : elle échappait au compteur. Deux complices pouvaient donc finir ex æquo à chaque partie pendant qu'un troisième compte perdait, et toucher chacun la moitié de la récompense sans jamais être freinés.

> [!simple] 6 500 et 9 000 : deux chiffres différents
> - **6 500** est une cible du protocole de simulation : « jamais plus de 6 500 Crédits **bruts** par heure et par compte » à la table de bluff. C'est un repère d'équilibrage. Rien ne l'applique dans le jeu.
> - **9 000** est le plafond de l'Économie V2 : au plus 9 000 Crédits **versés** par compte sur 60 minutes glissantes, tous jeux confondus. Le serveur l'applique. Il n'est pas modifié.
> - Entre les deux, l'Économie V2 réduit déjà les gains : 100 % jusqu'à 6 000 bruts, 50 % jusqu'à 10 000, 25 % jusqu'à 15 000. Ainsi 6 500 bruts donnent 6 250 versés, et il faut 14 000 bruts pour atteindre 9 000 versés.

### Les solutions comparées

| Nom | Principe | Réglage simulé |
|---|---|---|
| B seule | Protection de rythme seulement : une partie plus courte que le seuil est payée au prorata de sa durée | Seuils de B1 bis : [[seuil_b_2]] / [[seuil_b_3]] / [[seuil_b_4]] s |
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

::g k64_abus::

> [!mesure] Lecture
> - **Partage à deux (K-64)** : [[pa2_p0_3]] → [[pa2_p1_3]] Crédits bruts par heure à 3 joueurs, [[pa2_p0_4]] → [[pa2_p1_4]] à 4.
> - **Partage à trois, le quatrième perd toujours** : [[pa3_p0]] → [[pa3_p1]].
> - **Alternance volontaire d'une victoire et d'une égalité** : [[ve_p0_3]] → [[ve_p1_3]] à 3 joueurs, [[ve_p0_4]] → [[ve_p1_4]] à 4. En duel elle n'est pas un abus : [[ve_p1_2]].
> - **Nourrissage à sens unique** : déjà arrêté avant la correction ([[sens_b_2]] sans protection, [[sens_p1_2]] avec).
> - **Entente « chacun son tour »** et **égalité perpétuelle entre tous** : [[rot_2]] / [[rot_3]] / [[rot_4]] et [[ptous_p1_2]] / [[ptous_p1_3]] / [[ptous_p1_4]] par compte. Aucune protection ne les distingue d'une table honnête qui joue vite, et elles restent sous la cible.
> - **Taux de victoire maintenu sous le seuil** (8 victoires sur 9) : [[s89_p1_2]] / [[s89_p1_3]] / [[s89_p1_4]]. **Cette manœuvre n'est pas arrêtée par P1.**

### Face à un adversaire qui cherche la meilleure manœuvre

::g k64_max::

Pour chaque protection, [[nb_manoeuvres]] manœuvres ont été essayées (qui gagne, à quelle fréquence, avec combien de partages) et la plus payante est retenue. C'est la mesure la plus sévère : elle suppose un groupe parfaitement organisé qui joue au rythme le plus rapide non pénalisé pendant une heure entière.

> [!mesure] Lecture
> - P1 fait exactement aussi bien que P0 contre cet adversaire ([[ad_p1_2]] / [[ad_p1_3]] / [[ad_p1_4]]) : la meilleure manœuvre n'est plus le partage, c'est de rester juste sous le seuil des 90 %.
> - Durcir le seuil (P2, P3) abaisse le maximum sans atteindre la cible à 3 et 4 joueurs : [[ad_p2_3]] et [[ad_p3_3]] à trois, [[ad_p2_4]] et [[ad_p3_4]] à quatre.
> - L'avance nette plafonnée (P4) fait mieux ([[ad_p4_2]] / [[ad_p4_3]] / [[ad_p4_4]]) mais coûte très cher aux bons joueurs honnêtes.
> - Seul un plafond de table tient la cible : [[ad_p5_2]] / [[ad_p5_3]] / [[ad_p5_4]] en version souple, 6 500 en version stricte.
> - Le critère « un abus ne rapporte pas plus de 1,25 fois le rendement légitime d'un joueur expérimenté » n'est pas atteint : × [[ratio_p1_2]] / [[ratio_p1_3]] / [[ratio_p1_4]] avec P1, × [[ratio_p6_2]] / [[ratio_p6_3]] / [[ratio_p6_4]] avec le plafond strict. En duel il ne l'est avec aucune des solutions.

### Ce que les protections coûtent aux joueurs honnêtes

::g k64_honnetes::

> [!mesure] Lecture
> - **Égalités légitimes entre joueurs honnêtes** : aucune récompense réduite dans une table équilibrée (contrôle automatique).
> - **Deux amis qui jouent régulièrement ensemble** : au plus [[fp_amis_duel]] % de perte en duel, [[fp_amis_table4]] % pour deux amis à une table de quatre.
> - **Habitués d'un serveur peu peuplé** : au plus [[fp_habitues]] %.
> - **Joueur expérimenté contre des débutants** : [[fp_exp_deb]] % en duel, [[fp_exp_3deb]] % contre trois débutants ; pour un expert qui s'est adapté : [[fp_ada_3deb]] % la première heure, [[fp_ada_3deb_e]] % en régime établi.
> - **P1 ne coûte presque rien de plus que P0** aux honnêtes : au plus [[fp_p1_moins_p0]] points de perte en plus, tous scénarios confondus.
> - **Le plafond de table (P6) touche les meilleurs** : [[fp_exp_3deb_r_p6]] % pour un joueur expérimenté rapide contre trois débutants, [[fp_ada_3deb_r_p6]] % pour un expert adapté. Sans aucune protection contre les ententes, ces deux joueurs gagneraient [[leg_exp_3deb_r]] et [[leg_ada_3deb_r]] Crédits bruts par heure : au-dessus de la cible, sans tricher.
> - **P4 est à écarter** : en régime établi, il retire [[fp_p4_min]] à [[fp_p4_max]] % de ses gains à un bon joueur honnête en duel.
> - **Cas extrême** (expert adapté contre un joueur au hasard) : [[fp_ada_hasard]] % puis [[fp_ada_hasard_e]] % de perte, avec toutes les protections. C'est le point F.

### Changer de table, se reconnecter, changer de serveur

::g k64_deplacements::

Changer de table ou se reconnecter sur le même serveur ne change rien : les compteurs sont liés aux comptes, pas aux sièges. Changer de serveur n'a d'effet que si les compteurs restent dans la mémoire du serveur. Changer de complices contourne toutes les règles fondées sur les paires de joueurs.

### Le seuil de durée de la protection B

::g k64_seuil::

Relever le seuil de durée de 30 % ramène la meilleure manœuvre à [[sb130_ad_2]] / [[sb130_ad_3]] / [[sb130_ad_4]] ; de 50 %, à [[sb150_ad_2]] / [[sb150_ad_3]] / [[sb150_ad_4]]. Mais les joueurs honnêtes rapides commencent alors à être payés moins. Je n'ai pas retenu cette piste : elle revient à modifier un seuil, et elle ne suffit pas à 3 et 4 joueurs.

> [!simple] Bilan de K-64
> - Le contournement signalé est fermé (P1), pour un coût très faible chez les joueurs honnêtes, et vérifié par [[t64_n]] contrôles.
> - La cible de 6 500 Crédits bruts n'est garantie par aucune règle « qui bat qui ». Elle l'est par un plafond de table, qui a un coût pour les meilleurs joueurs (point A).
> - Les compteurs doivent suivre le joueur d'un serveur à l'autre (point I).
> - Le plafond de 9 000 Crédits versés de l'Économie V2 reste, dans tous les cas, le garde-fou absolu.

## Nouvelle campagne de simulations {#campagne}

{chapo} Configuration de travail : mort subite A, exclusion à 3 expirations cumulées, décision expirée = « croire », décideur tournant, grille 150 / 340 / 600, protections B et O4r étendue (× 0,1). Ce sont des hypothèses. Aucun seuil du protocole n'a été modifié.

Tailles : [[nb_etudes]] études pour la campagne et [[nb_etudes_reflexion]] pour l'étude sur la réflexion. Les intervalles donnés (±) sont des intervalles de confiance à 95 %. La « population de référence » est celle de B1 bis, inchangée : 25 % de débutants prudents (H1), 10 % de débutants impulsifs (H1a), 25 % de joueurs occasionnels (H2), 20 % de joueurs réguliers (H4), 20 % d'experts (H5, H5p, H5a).

### 1. L'avantage réel de la réflexion sur les décisions aléatoires

::g habilete::

> [!mesure] Les profils fixes
> - L'expert équilibré H5 bat un joueur au hasard ([[h5_h0]] % en duel) mais pas un débutant prudent ([[h5_h1]] %), et il perd contre un joueur qui dit toujours la vérité ([[m_h5_p1]] %).
> - L'expert prudent H5s fait l'inverse : il bat le débutant prudent ([[h5s_h1]] %) mais perd contre le joueur au hasard ([[h5s_h0]] %), parce qu'il défie trop peu un adversaire qui bluffe presque toujours.
> - À 3 et 4 joueurs l'effet s'amplifie : contre des joueurs au hasard, H5s tombe à [[iso_h5s_h0_3]] % et [[iso_h5s_h0_4]] %.

::g reflexion::

> [!mesure] L'attention pendant la partie
> Deux profils d'étude ont été ajoutés pour cette question. Ils lisent l'historique public de la partie en cours (qui a bluffé, qui a défié) et ajustent leurs propres décisions. Ils n'utilisent aucune information cachée.
>
> - Contre des joueurs au hasard, le joueur attentif obtient [[iso_h6r_h0_2]] / [[iso_h6r_h0_3]] / [[iso_h6r_h0_4]] % dès une seule partie (parts équitables : 50 / 33,3 / 25 %). Après cinq parties contre les mêmes joueurs : [[h6_h0_2_m]] / [[h6_h0_3_m]] / [[h6_h0_4_m]] %.
> - Contre des débutants prudents : [[iso_h6r_h1_2]] / [[iso_h6r_h1_3]] / [[iso_h6r_h1_4]] % en une partie, [[h6_h1_2_m]] / [[h6_h1_3_m]] / [[h6_h1_4_m]] % après cinq.
> - Contre la population de référence : [[iso_h6r_pop_2]] / [[iso_h6r_pop_3]] / [[iso_h6r_pop_4]] % en une partie.
> - La recette « dire vrai et défier toujours » écrase un joueur au hasard ([[iso_p2_h0_2]] %) mais perd contre un débutant prudent ([[iso_p2_h1_2]] %) : ce n'est pas une stratégie gagnante, c'est une réponse à un adversaire précis.

::g decomposition::

L'avantage vient d'abord d'ajuster ses fréquences de bluff et de défi à l'adversaire, très peu de la lecture des cartes. Contre un débutant prudent, c'est la décision qui compte : annoncer au hasard et décider en expert donne [[dec_dec_h1]] %, l'inverse [[dec_ann_h1]] %. Contre un joueur au hasard, la même règle de décision échoue ([[dec_dec_h0]] %), parce qu'elle croit trop.

::g information::

Une partie donne peu d'indices : [[info_jug_2]] jugements reçus sur ses propres annonces, et [[info_rev_2]] carte révélée par adversaire en duel ([[info_rev_3]] à trois, [[info_rev_4]] à quatre). Dans [[info_zero_2]] % des duels, aucune carte n'est révélée. C'est pourquoi l'habileté se voit surtout sur plusieurs parties contre les mêmes joueurs.

> [!attention] Réponse à votre exigence de D-81
> « Je veux éviter qu'une stratégie consistant à cliquer aléatoirement soit aussi efficace qu'une véritable réflexion. »
>
> Mesuré : face à la population simulée, cliquer au hasard donne [[h0_pop_2]] / [[h0_pop_3]] / [[h0_pop_4]] %, soit autant ou plus que les experts fixes ([[h5s_pop_2]] / [[h5s_pop_3]] / [[h5s_pop_4]] % pour H5s). La raison est simple : cliquer au hasard, c'est bluffer 7 fois sur 8, et la population simulée défie trop rarement. Face à un joueur attentif, le même joueur au hasard n'obtient plus que [[h0_vs_h6r_2]] % en duel dès la première partie, et presque rien ensuite.
>
> Hypothèse : de vrais joueurs remarqueront plus vite que les profils simulés qu'un adversaire bluffe sans cesse. Cela reste à vérifier en essai réel. Si ce n'est pas le cas, le tutoriel devra l'enseigner (« quelqu'un qui annonce n'importe quoi se défie »).

### 2. L'équité entre les sièges

::g sieges::

Entre joueurs identiques, les écarts restent sous la cible en duel et dans la population de référence. Ils la dépassent à 4 joueurs ([[sie_h5s_4_0]] points pour H5s, [[sie_h5_4_0]] pour H5) et à 3 joueurs dans un des deux sens de rotation pour H5 ([[sie_h5_3_1]] points, contre [[sie_h5_3_0]] dans l'autre). À 4 joueurs, les parts selon la position d'annonce sont [[sie_h5s_4_pos]] % : le deuxième annonceur est avantagé, le dernier désavantagé. La mort subite ne crée pas cet écart : il existe déjà sans elle, et elle le réduit ou l'augmente d'un point au plus selon le cas.

::g sieges_mixte::

À une table mixte, l'écart entre experts identiques atteint [[sie_mixte_max]] points : la place par rapport au joueur le plus faible compte plus que le siège lui-même. C'est un effet de voisinage, attendu dans tout jeu où l'on juge son voisin, et il tourne avec le décideur tournant.

### 3. Les chances de victoire des débutants

::g debutants::

Un débutant prudent (H1) obtient [[h1_deb_2]] / [[h1_deb_3]] / [[h1_deb_4]] % parmi des débutants et [[h1_exp_2]] / [[h1_exp_3]] / [[h1_exp_4]] % parmi des experts. Un joueur occasionnel (H2) obtient [[h2_exp_2]] / [[h2_exp_3]] / [[h2_exp_4]] % parmi des experts. Un débutant n'est donc jamais écrasé : à quatre, il gagne encore une partie sur sept contre trois experts. Le débutant prudent est surtout pénalisé à 3 et 4 joueurs, sans doute parce qu'il bluffe trop peu pour marquer (interprétation, non isolée par une mesure).

### 4. La progression d'un joueur qui apprend

::g apprentissage::

Le profil H6 commence sans rien savoir de ses adversaires et ajuste son jeu d'une partie à l'autre. En duel contre un débutant prudent il passe de [[app_h1_2_d]] à [[app_h1_2_f]] % en vingt parties ; contre la population de référence, de [[app_pop_2_d]] à [[app_pop_2_f]] % ; contre un joueur au hasard, de [[app_h0_2_d]] à [[app_h0_2_f]] %. À 4 joueurs : de [[app_h1_4_d]] à [[app_h1_4_f]] % contre des débutants, de [[app_pop_4_d]] à [[app_pop_4_f]] % dans la population. L'essentiel du progrès se fait en cinq parties. Contre des joueurs occasionnels (H2), dont le jeu est déjà proche de l'équilibre, il n'y a presque rien à apprendre ([[app_h2_3_d]] puis [[app_h2_3_f]] % à trois).

### 5. Stratégies dominantes ou systématiquement rentables

::g matrice::

Aucune ligne n'est entièrement bleue : chaque style a un adversaire qui le bat. Les pires adversaires : [[pire_h5]] % pour H5 (contre [[pire_h5_c]]), [[pire_h5s]] % pour H5s (contre [[pire_h5s_c]]), [[pire_h4]] % pour H4 (contre [[pire_h4_c]]). Le critère « aucun profil pur à 55 % ou plus contre H5 » n'est pas respecté : P1 obtient [[m_p1_h5]] % et P2 [[m_p2_h5]] %.

::g echelle::

> [!mesure] Y a-t-il une stratégie simple qui paie toujours ?
> - **Bluffer toujours et défier toujours (P4)** est le style simple le plus rentable à 3 et 4 joueurs : [[p4_pop_3]] et [[p4_pop_4]] % dans la population de référence, [[p4_h5s_3]] et [[p4_h5s_4]] % contre des experts prudents. Il gagne parce que ces adversaires défient trop peu. Il perd toutes ses parties contre « dire vrai et défier toujours ».
> - **Bluffer toujours et croire toujours (P3)** : [[p3_pop_2]] % en duel dans la population.
> - **Cliquer au hasard (H0)** : [[h0_pop_2]] / [[h0_pop_3]] / [[h0_pop_4]] %.
>
> Aucune n'est dominante au sens strict, mais les styles agressifs sont rentables tant que la table ne réagit pas. La parade existe toujours (défier). Le risque de conception est donc une table où personne ne défie.

### 6. Les risques d'entente

::g ententes::

::g ententes_table::

> [!mesure] Lecture
> Le protocole demande que l'inconnu garde au moins 70 % de sa part équitable face à une paire de complices (rejet sous 50 %). Deux lectures existent : la lecture littérale (part avec entente ÷ part équitable) et la lecture « à joueurs égaux » de B1 bis (part avec entente ÷ part des mêmes joueurs sans entente).
>
> - **3 joueurs, 2 complices** : un inconnu H5s garde [[e3_avec]] %, soit [[e3_lit]] % en lecture littérale (zone de rejet) et [[e3_eff]] % à joueurs égaux. Un inconnu H5 : [[e3h5_lit]] %. Un débutant H1 : [[e3h1_lit]] %.
> - **Avec le joker de défi** : [[e3j_lit]] % pour H5s, [[e3h5j_lit]] % pour H5.
> - **4 joueurs, 2 complices** : [[e4_lit]] % pour H5s, [[e4h5_lit]] % pour H5.
> - **4 joueurs, 3 complices** : [[e43_lit]] % pour H5s, [[e43h5_lit]] % pour H5, [[e43h1_lit]] % pour H1.
>
> L'entente à la table reste donc le risque de jeu le plus net à 3 joueurs. Elle fait perdre des parties au joueur honnête ; elle ne rapporte pas plus de Crédits aux complices que ce que montre la section K-64.

### 7. Les égalités

::g egalites::

Sans mort subite, [[eg_D_2]] / [[eg_D_3]] / [[eg_D_4]] % des parties finissent par un partage (jusqu'à [[eg_D_max]] % selon la population). Avec la mort subite A : [[eg_A_2]] / [[eg_A_3]] / [[eg_A_4]] % (au plus [[eg_A_max]] %). Avec B : [[eg_B_2]] / [[eg_B_3]] / [[eg_B_4]] %. La mort subite est jouée dans [[ms_2]] / [[ms_3]] / [[ms_4]] % des parties. Les valeurs avec A sont identiques à celles de B1 bis : la correction de K-65 ne les déplace pas.

S'y ajoutent les **parties nulles**, où personne n'a marqué le moindre point : [[nul_2]] / [[nul_3]] / [[nul_4]] % des parties dans la population de référence (au plus [[nul_max]] % selon la population). Elles n'ont ni vainqueur ni récompense de victoire, et la mort subite ne s'y joue pas. Dans toutes les parts de victoire de ce rapport, une partie nulle compte pour une part égale à chaque joueur : c'est la convention de B1 bis, gardée telle quelle.

### 8. Les durées moyennes et extrêmes

::g durees::

::g durees_table::

Au rythme typique, une partie dure en moyenne [[dur_A_2]] / [[dur_A_3]] / [[dur_A_4]] secondes ; 95 % des parties durent moins de [[p95_A_2]] / [[p95_A_3]] / [[p95_A_4]] secondes ; la plus longue observée [[max_A_2]] / [[max_A_3]] / [[max_A_4]] secondes. Avec des joueurs lents : [[dur_lent_2]] / [[dur_lent_3]] / [[dur_lent_4]] secondes en moyenne, [[max_lent_2]] / [[max_lent_3]] / [[max_lent_4]] au plus. La mort subite B allonge surtout les extrêmes ([[max_B_2]] / [[max_B_3]] / [[max_B_4]] secondes) pour un gain de quelques points d'égalités.

> [!hypothese] Durées
> Ces durées sortent d'un modèle de temps de réflexion par phase, repris de B1 bis sans changement. Aucune n'a été chronométrée avec de vrais joueurs. Tous les chiffres « par heure » de la section suivante en dépendent.

### 9. Les gains de Crédits et d'XP par heure

::g economie::

::g economie_table::

Au rythme typique, un joueur honnête, du débutant prudent au joueur expérimenté, gagne de [[eco_typ_min]] à [[eco_typ_max]] Crédits bruts par heure selon son niveau et la taille de la table ; au rythme rapide, de [[eco_rap_min]] à [[eco_rap_max]]. Un expert qui s'est adapté à sa table gagne davantage : de [[eco_h6_typ_min]] à [[eco_h6_typ_max]] au rythme typique. L'XP va de [[xp_min]] à [[xp_max]] par heure. Le duel rapporte [[duel_min]] à [[duel_max]] % de la moyenne des tables à 3 et 4 : le critère « au plus 110 % » est respecté. Un débutant prudent gagne de [[eco_h1_3_t]] à [[eco_h1_2_t]] Crédits par heure selon la table : le bas de la fourchette « Débutant » de l'Économie V2 (2 000 à 3 000).

Seul un expert qui s'est adapté à sa table et joue vite dépasse la cible : [[eco_h6_3_r]] bruts à trois et [[eco_h6_4_r]] à quatre ([[ver_h6_3_r]] et [[ver_h6_4_r]] versés). C'est le cas discuté au point A.

::g sessions::

::g avant_apres::

Sur les scénarios honnêtes de B1 bis, le passage à la configuration de travail déplace peu les gains : [[aa_s1_pub]] → [[aa_s1_ter]] pour deux amis en duel, [[aa_s2_pub]] → [[aa_s2_ter]] pour des niveaux très différents, [[aa_s3_pub]] → [[aa_s3_ter]] pour un joueur expérimenté contre trois débutants. La légère hausse vient surtout de parties un peu plus courtes avec la mort subite A qu'avec la B utilisée par B1 bis : il s'en joue une de plus par heure environ.

### 10. Les conséquences des connexions lentes

::g connexions::

::g connexions_table::

Un joueur honnête qui manque 5 % de ses décisions est exclu de [[cx_t_05_2]] % des parties avec la règle à 3 expirations cumulées, contre [[cx_c_05_2]] % avec la règle inscrite en D-90. À 10 % : [[cx_t_10_2]] contre [[cx_c_10_2]] %. À 20 % : [[cx_t_20_2]] contre [[cx_c_20_2]] %. Sa part de victoire baisse aussi parce que ses décisions expirées valent « croire » : [[cx_part_10_2]] % en duel à 10 % de lenteur, [[cx_part_20_2]] % à 20 %. Un débutant qui manque 10 % de ses décisions passe de [[cxd_base_2]] à [[cxd_lent_2]] % en duel. Les absences courtes reconnues comme des déconnexions n'entraînent aucune exclusion, conformément à D-93.

::g abus_expiration::

En duel, la « part » de [[x6_part_2]] % du joueur qui ne joue jamais n'est pas un gain. Elle vient de la convention de comptage des parties nulles : quand il est exclu avant que son adversaire ait marqué (environ [[x6_nul_2]] % de ces duels), la partie est nulle, personne ne reçoit de récompense de victoire, et la statistique la compte pour moitié à chacun. Conséquence pour le joueur honnête : face à un adversaire qui abandonne sans jouer, il ne gagne que s'il a déjà marqué. Cette règle du moteur, inchangée depuis B1 bis, va dans le sens de « un joueur qui ne fait que posséder un point ne gagne jamais automatiquement » (D-93) ; son effet sur le joueur resté seul mérite d'être relu avant B2.

### 11. Les faux positifs des protections économiques

Ils sont mesurés dans la section K-64 (« Ce que les protections coûtent aux joueurs honnêtes »). En résumé : moins de [[fp_amis_table4]] % pour les amis et les habitués, [[fp_exp_deb]] à [[fp_ada_3deb]] % pour un bon joueur face à des débutants la première heure, et un cas extrême à [[fp_ada_hasard]] % (point F).

### 12. Les conséquences des corrections sur les anciens résultats

- K-65 : [[rejeu_identiques]] études sur [[rejeu_total]] identiques ; écart maximal [[rejeu_ecart]] point ; aucun indicateur hors de son intervalle historique.
- K-64 : les scénarios honnêtes de B1 bis ne bougent presque pas (tableau « avant et après » ci-dessus) ; les scénarios d'abus par partage tombent de [[pa2_p0_3]] à [[pa2_p1_3]] et de [[pa2_p0_4]] à [[pa2_p1_4]].
- Les conclusions de B1 bis sur les égalités, les durées et le décideur tournant restent valables. En revanche les protections B et O4r qu'il recommandait ne suffisent pas, même corrigées, à tenir la cible de 6 500 face à un groupe organisé (section K-64).

### Le joker de défi à 3 joueurs

::g joker::

### Le poids de la main de départ

::g main::

La mesure littérale du protocole (la même main gagne-t-elle quel que soit le joueur qui la reçoit ?) donne un excès d'au plus [[main_lit_max]] point : dans la cible de 5 points. La mesure par catégorie de main de B1 bis donne jusqu'à [[main_cat_h5_4]] points pour H5 à 4 joueurs et au plus [[main_cat_h5s_max]] pour H5s. Les deux lectures sont montrées ; la première est celle du texte du protocole.

## Analyse de l'expérience joueur {#experience}

{chapo} Avis critique. Pour chaque thème : ce qui est mesuré, ce qui est une hypothèse de conception, et mon avis. Aucune simulation ne mesure le plaisir.

### Plaisir de jouer et envie de rejouer

> [!mesure] Mesuré
> Une partie dure moins de deux minutes à deux et un peu plus de trois à quatre. Chaque joueur prend 3 annonces et environ 3 décisions par partie. L'adaptation paie d'une partie à l'autre : de [[app_h1_2_d]] à [[app_h1_2_f]] % contre le même débutant.

> [!hypothese] Hypothèse
> La revanche contre les mêmes joueurs est le vrai moteur de la rejouabilité : c'est là que l'on « lit » l'autre. La récompense de Crédits est secondaire.

Avis : le format court est un atout. Le risque est l'inverse d'un jeu trop long : une partie isolée contre des inconnus laisse peu de place à la lecture, puisque [[info_zero_2]] % des duels ne révèlent aucune carte. Le bouton de revanche et la mémoire visuelle de la table (qui a bluffé la dernière fois) comptent donc autant que les règles.

### Compréhension des règles en moins d'une minute

> [!hypothese] Hypothèse
> Les cinq phrases de D-97 et les vignettes de D-95 visent 15 à 30 secondes de lecture. Rien n'a été mesuré.

Avis : le cœur se comprend vite (poser, annoncer, croire ou défier). Trois points demandent plus d'une minute : les points secrets que l'on ne voit pas chez les autres, le fait qu'une vérité crue ne rapporte rien, et la mort subite. Chaque règle ajoutée (joker, mort subite B, avertissements d'inactivité) allonge cette liste. C'est un argument pour la mort subite A et contre le joker.

### Suspense

> [!mesure] Mesuré
> Le joueur mené après deux tours ne revient que dans [[ret_A_2]] / [[ret_A_3]] / [[ret_A_4]] % des cas (cible du protocole : 15 à 40 %). La mort subite est jouée dans [[ms_2]] / [[ms_3]] / [[ms_4]] % des parties.

Avis : avec trois tours et un point par coup, le troisième tour est souvent joué d'avance. Le suspense vient d'ailleurs : des points secrets, que personne ne connaît avant la révélation finale, et de la mort subite, qui arrive une fois sur quatre à quatre joueurs. La révélation finale de 5 à 7 secondes (D-89) porte donc une grande part de l'émotion. L'indicateur « retour du mené » restera probablement sous la cible quelle que soit la variante : il mesure mal un jeu où une partie du score est cachée.

### Intérêt des parties à 2, 3 et 4 joueurs

> [!mesure] Mesuré
> En duel, la lecture de l'adversaire paie le plus et l'équité des sièges est bonne. À 3 joueurs, le risque d'entente est le plus fort ([[e3_lit]] % de la part équitable face à une paire). À 4 joueurs, les styles agressifs sont les plus rentables ([[p4_pop_4]] % pour « bluffer et défier toujours ») et l'écart entre sièges est le plus grand.

Avis : les trois formats sont jouables et n'offrent pas la même expérience. Le duel est le plus « pur ». La table de quatre est la plus vivante mais aussi celle où l'on agit le moins : chaque joueur attend trois annonces sur quatre. Le décideur tournant est ce qui garde tout le monde concerné.

### Frustration liée aux défaites et aux expirations

> [!mesure] Mesuré
> Avec 3 expirations cumulées, un joueur dont 10 % des décisions expirent est exclu de [[cx_t_10_2]] % des parties ; avec la règle inscrite, [[cx_c_10_2]] %. Une décision expirée vaut « croire », ce qui coûte quelques points de victoire. Un débutant gagne encore [[h1_exp_4]] % des parties à quatre contre des experts. En duel, [[nul_2]] % des parties se terminent sans qu'aucun point ait été marqué, donc sans vainqueur ni récompense de victoire ([[nul_3]] % à trois, [[nul_4]] % à quatre).

Avis : la défaite est courte et sans perte de Crédits, donc peu frustrante. Trois sources de frustration existent tout de même : être exclu pour une connexion lente (d'où le point B), voir sa récompense réduite par la protection sans comprendre pourquoi (d'où le message proposé au point F), et perdre une finale contre un absent (point D).

### Interactions sociales

> [!hypothese] Hypothèse
> Aucune simulation ne porte sur les échanges entre joueurs.

Avis : défier quelqu'un en face est en soi un geste social fort. Deux amis peuvent jouer ensemble presque sans frottement avec les protections ([[fp_amis_duel]] % de perte en duel). Le revers est l'entente à trois : deux amis à une table de trois désavantagent le troisième même sans le vouloir, simplement en se connaissant. Mélanger les sièges ou signaler discrètement « ces deux joueurs sont entrés ensemble » sont des pistes pour B2, pas des décisions.

### Intérêt de regarder comme spectateur

> [!hypothese] Hypothèse
> D-89 fixe que les spectateurs ne voient que l'information publique.

Avis : le spectateur voit des annonces, des défis et des cartes retournées, soit environ [[annonces_4]] annonces et un défi sur quatre à une table de quatre. C'est lisible. Ce qui lui manque, c'est l'enjeu caché. La révélation finale est le moment à soigner pour lui aussi. Permettre aux spectateurs de parier entre eux reste exclu par D-01 et D-94.

### Raisons de quitter la table

> [!hypothese] Hypothèse
> Liste raisonnée, non mesurée.

- **Attendre** : une table de quatre qui ne se remplit pas. L'entraînement contre Victoria (D-84) et le totem (D-91) y répondent.
- **Ne pas comprendre** pourquoi on a perdu : les points secrets rendent le résultat opaque jusqu'à la révélation.
- **Tomber sur une paire d'amis** à trois joueurs.
- **Être exclu ou pénalisé** sans faute : connexion lente, récompense réduite.
- **Avoir fait le tour** : sans série, mission ou titre lié au Bluff, la récompense seule ([[eco_typ_min]] à [[eco_typ_max]] Crédits par heure) n'est pas un motif de rester. La progression prévue en D-88 compte.

## Recommandations pour les neuf arbitrages {#neuf}

{chapo} Ce sont des recommandations. Aucune n'est validée. Elles sont à présenter une par une.

| N° | Arbitrage | Hypothèse de travail | Ce que montre B1 ter | Recommandation |
|---|---|---|---|---|
| 1 | Mort subite | A : un tour supplémentaire | Égalités de [[eg_A_2]] à [[eg_A_4]] % (cible ≤ 15). B gagne quelques points mais allonge les extrêmes jusqu'à [[max_B_4]] s | **Garder A**, sous réserve du point D |
| 2 | Exclusion pour inactivité | 3 expirations cumulées, avec avertissements | Moins de joueurs honnêtes exclus ([[cx_t_10_2]] % contre [[cx_c_10_2]] % pour 10 % de décisions manquées) ; aucun abus rentable | **Retenir 3 cumulées**, ce qui modifie D-90 (point B) |
| 3 | Protections économiques | B et O4r, multiplicateur 0,1, à améliorer | K-64 fermé par l'extension aux partages. La cible de 6 500 n'est tenue que par un plafond de table | **Retenir P1** comme correction minimale ; **arbitrer le plafond de table** (point A) ; compteurs attachés au joueur (point I) |
| 4 | Victoires réduites | Neutres : pas de mission, de bonus du jour ni de série | Série personnelle de [[sens_serie_2]] victoires par nourrissage, [[sens_serie_adm_2]] si seules les victoires plein tarif comptent | **Retenir le principe**. Les missions n'ont pas été simulées. Prévoir un message au joueur (point F) |
| 5 | Joker de défi à 3 | Facultatif à 3 joueurs, comparé à son absence | Utile contre une paire ([[e3_lit]] → [[e3j_lit]] %), négligeable ailleurs | **Maquette seulement, désactivé par défaut** ; décider après essais réels (point J) |
| 6 | Mesure de l'habileté | H5s pour l'habileté, H6 pour l'adaptation, H5 en comparaison | H5 : [[h5_h1]] % (rejet). H5s : [[h5s_h1]] % mais [[h5s_h0]] % contre le hasard | **Ne pas remplacer H5 par H5s.** Garder l'indicateur d'origine visible et mesurer l'adaptation (point C) |
| 7 | Grille de Crédits | 150 / 340 / 600 | [[eco_typ_min]] à [[eco_typ_max]] Crédits bruts par heure au rythme typique (jusqu'à [[eco_h6_typ_max]] pour un expert adapté à sa table) ; duel à [[duel_min]]–[[duel_max]] % des autres tables | **Garder provisoirement** jusqu'à B7 |
| 8 | Identifiant unique de partie | Principe uniquement | Déjà inscrit en principe dans D-86 et D-93. Non simulé : c'est une garantie technique | **Retenir le principe** ; même durabilité pour les compteurs des protections ; stockage sur autorisation |
| 9 | Écarts résiduels | À réévaluer avant validation | Sièges à 3 et 4 ; entente à 3 ; retour du mené ; critère des profils purs contre H5 ; rapport 1,25 | **Les inscrire comme écarts connus**, pas comme points acquis (liste ci-dessous) |

### Les écarts résiduels, un par un

- **Sièges** : jusqu'à [[sie_h5s_4_0]] points à 4 joueurs et [[sie_h5_3_1]] à 3 (cible 1,5 ; rejet 3). Compensé sur une série, pas sur une partie.
- **Entente à 3 joueurs** : [[e3_lit]] % en lecture littérale (rejet sous 50), [[e3_eff]] % à joueurs égaux.
- **Entente à 4 joueurs avec trois complices** : [[e43_lit]] % en lecture littérale.
- **Retour du mené** : [[ret_A_2]] / [[ret_A_3]] / [[ret_A_4]] % (cible 15 à 40).
- **Profils purs contre H5** : P1 à [[m_p1_h5]] % et P2 à [[m_p2_h5]] % (seuil 55).
- **Rapport abus / légitime** : × [[ratio_p1_2]] à × [[ratio_p1_4]] sans plafond de table (seuil 1,25).
- **Habileté, indicateur d'origine** : [[h5_h1]] % (cible 62 à 75).

## Décisions N2, N3, N5, N7 et N8 restant à prendre {#n}

{chapo} Ces décisions viennent de B0. B1 ter n'en tranche aucune ; il apporte, quand il le peut, un élément chiffré.

| Décision | Question | État | Ce que B1 ter apporte |
|---|---|---|---|
| N2 | Comment appliquer le plan d'accès aux étages : marquer les zones « libres » (réversible) ou passer leur niveau à 1 (non réversible) | Ouverte, 🔒 autorisation séparée | Rien : hors du champ des simulations |
| N3 | Neon District et The Vault restent-ils inchangés ? | Ouverte | Rien |
| N5 | Nombre de tables de bluff et placement dans le salon des cartes (1 à 6 ; recommandation de B0 : 4 tables, remplir d'abord les tables occupées) | Ouverte | Le duel paie autant que les autres tables ([[duel_min]] à [[duel_max]] %) : rien ne pousse à fuir les grandes tables. Remplir d'abord les tables occupées réduit aussi le risque de table « entre amis » à trois |
| N7 | Effets de victoire en vente : contre des Crédits seulement, contre des Crédits et des Robux, ou pas du tout (borné par D-94) | Ouverte | Rien : aucune dépense de Crédits n'est simulée. À relier à B7 |
| N8 | Vocabulaire : principe validé en D-94, mots à choisir en B2 | Mots ouverts | Le message de réduction de récompense (point F) et les avertissements d'inactivité (point B) font partie des mots à écrire |

## Risques restants {#risques}

- **Tout repose sur des joueurs simulés.** Les profils H0 à H6 sont des modèles. Le taux de défi réel des débutants est l'inconnue qui pèse le plus : s'ils défient très peu, les styles agressifs et le clic au hasard seront rentables plus longtemps que prévu.
- **Les durées sont un modèle.** Tous les chiffres par heure, donc toute la comparaison à la cible de 6 500, en dépendent.
- **La cible de 6 500 n'est garantie que par un plafond de table**, non décidé. Sans lui, la limite réelle est le plafond de 9 000 versés de l'Économie V2.
- **Les comptes complices jetables** contournent toute règle fondée sur des paires de joueurs. Seuls un plafond par compte et les limites propres à Roblox (création de comptes) y répondent.
- **Les compteurs en mémoire de serveur** annuleraient toutes les protections. Leur stockage demande une autorisation séparée.
- **L'entente à la table** (deux amis à trois joueurs) n'est pas réglée par l'économie : elle fausse le jeu, pas les gains.
- **Le faux positif contre un adversaire très faible** n'est pas résolu.
- **Les missions, le bonus du jour et la série globale sur 24 heures n'ont pas été simulés.**
- **Le moteur corrigé est un moteur de simulation.** Le moteur du jeu (B4) devra réussir les mêmes contrôles ; les [[t65_n]] et [[t64_n]] cas sont décrits pour être repris.
- **La suspension de reconnexion de D-93 n'est pas simulée.**
- **Aucun essai réel** : ni deux clients, ni téléphone, ni manette, ni réseau dégradé.

## Méthode, limites et reproductibilité {#methode}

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

Les commandes se lancent depuis le dossier `B1 ter`, avec Python [[python]] et sans aucune bibliothèque externe. Les graines sont fixes : les résultats sont identiques d'un lancement à l'autre. L'ensemble prend environ un quart d'heure sur 12 processus. Le fichier `LISEZ-MOI.md` détaille chaque étape. Le rapport est reconstruit à partir des fichiers de `resultats/` : un chiffre du texte ne peut pas différer d'un fichier de résultats.

### Limites à connaître pour une seconde vérification

- Les profils H6i et H6r, et les profils mixtes de la décomposition, ont été créés pour cette étude. Ils ne font pas partie du protocole.
- La « meilleure manœuvre » de la section K-64 est cherchée parmi [[nb_manoeuvres]] manœuvres paramétrées. Un adversaire plus inventif pourrait faire mieux ; le plafond de table, lui, borne le résultat quelle que soit la manœuvre.
- Les intervalles de confiance supposent des parties indépendantes. Dans les séries de revanches, les parties d'une même série ne le sont pas tout à fait.
- Les joueurs « lents » et « instables » sont tirés au hasard décision par décision. Une vraie coupure de réseau dure plusieurs décisions de suite, ce qui rendrait la règle « 2 consécutives » encore plus sévère que mesuré.
- La lecture « à joueurs égaux » des ententes et la mesure du poids de la main par catégorie viennent de B1 bis. La lecture littérale du protocole est donnée à côté dans les deux cas.
- Une partie nulle (personne n'a marqué) compte pour une part égale à chaque joueur dans les parts de victoire : convention de B1 bis, gardée. Elle rapproche toutes les parts de la part équitable. Si q est le taux de parties nulles, les exclure déplacerait une part de (part − part équitable) × q ÷ (1 − q) : moins d'un point en duel pour q = [[nul_2]] % et une part à moins de 20 points de l'équilibre. Cet effet n'a pas été remesuré table par table. Il explique la « part » non nulle d'un joueur inactif en duel.

### Tests automatiques K-65

::g tests_k65::

### Tests automatiques K-64

::g tests_k64::
