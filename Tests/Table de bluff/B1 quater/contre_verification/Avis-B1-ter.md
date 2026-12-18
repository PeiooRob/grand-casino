# Grand Casino · Contre-vérification de B1 ter
18 décembre 2026 · Simulations hors Roblox · Avis pour la conception

**Verdict.** Les corrections ciblées de K-64 et K-65 sont convaincantes dans les scénarios testés. Je garderais le nom B1 ter et les versions historiques. Je poursuivrais avec les maquettes B2 après des contrôles ciblés sur les exclusions. Garder les montants et la protection économique provisoires.

## 1. Contrôles effectués

- Archive du PC de 1 579 fichiers. Lecture des 1 545 JSON réussie. Les 1 214 fichiers couverts par le manifeste de l’étude correspondent à leurs empreintes. Empreinte SHA-256 du ZIP source `747d1e6e1e1722ee655431cbc24f75c158a410a3d6fe11f54dd04898b459f315`.
- Exécution dans une copie sous Linux et Python 3.12.16. Les 38 tests K-64 et les 45 tests K-65 passent. Le cas de la graine 12 montre que le joueur éliminé ne décide plus.
- Relance des deux campagnes économiques à leur taille d’origine. Les résultats de ter_4 sont identiques hors durée de calcul. Pour ter_2, les écarts numériques concernent le profil adaptatif face à trois débutants. Avec P1 au rythme typique, j’obtiens 4 581 au lieu de 4 579 bruts la première heure, 4 298 au lieu de 4 311 la deuxième. La cause reste à isoler. Les scénarios d’abus enregistrés concordent.
- Recalcul de quatre duels de profils, 20 000 parties par duel, et deux séries de profils, 5 000 séries de dix par profil. Je n’ai pas relancé les 1 183 fichiers de résultats un par un. Les durées et comportements sont modélisés. Aucun essai dans Studio ou avec de vrais joueurs.

## 2. Interpréter les scores

Le calcul de bis_sim.parts attribue une fraction de point aux premiers ex æquo et 1/n à chaque siège si personne ne marque. Il faut nommer ce chiffre « part moyenne de victoire ». Afficher séparément victoires seules, partages, scores nuls, exclusions et forfaits. Un forfait peut se superposer à une autre colonne.

| Duel simulé | Victoires seules | Partages en tête | Scores nuls | Part moyenne |
|---|---:|---:|---:|---:|
| H5 contre H1 | 48,23 % | 5,18 % | 0 % | 50,82 % |
| H5s contre H1 | 60,08 % | 8,14 % | 4,62 % | 66,46 % |
| X6 inactif contre H5s | 0 % | 0 % | 55,59 % | 27,79 % |

Le profil inactif est exclu dans les 20 000 duels. Son indicateur vient des parties classées nulles. Il ne prouve aucun gain. L’indicateur H5 initial reste sous la cible de 62 à 75 %.

### Suivre un même profil pendant dix revanches contre H1

| Profil | Part moyenne à la première | Part moyenne aux parties 6 à 10 | Victoires seules à la première | Victoires seules aux parties 6 à 10 |
|---|---:|---:|---:|---:|
| H6 | 48,81 % | 69,63 % | 46,50 % | 66,63 % |
| H6r | 59,69 % | 71,53 % | 55,90 % | 68,47 % |

Le résumé rapproche 59,9 % en partie isolée avec H6r et 69,6 % avec H6 sur les parties 6 à 10. Les paires du tableau ci-dessus sont comparables. L’adaptation fonctionne contre ce profil programmé. Les tests humains restent nécessaires.

## 3. Deux cas à ajouter aux contrôles

1. **Exclusion et récompenses.** En reliant directement le résultat de bluff.jouer à eco_ter.issue_de puis eco_ter.session, les deux premières donnes X6 contre H5s attribuent chacune 25 XP au siège exclu. La première attribue également 150 Crédits à l’unique joueur actif après un arrêt anticipé, avec zéro annonce manuelle adverse. Le calcul perd les informations d’exclusion et verse l’XP à tous les sièges. Le modèle économique est prévu pour des tables complètes. Ce test complémentaire révèle une limite pour les parties interrompues. Il ne démontre aucun versement dans Roblox ni une erreur générale sur les tables complètes. Conserver l’admissibilité et le motif de fin jusqu’au calcul, vérifier les règles de forfait avant toute victoire et effacer le droit aux gains du joueur exclu.
2. **Remplaçant silencieux.** Pendant une finale à trois, le décideur 1 est absent. Le joueur 2 reçoit la décision puis laisse expirer. Le simulateur enregistre « croire » et zéro expiration. Préciser si l’occasion est obligatoire. Si oui, incrémenter une seule fois le compteur du remplaçant présent, sans sanctionner la déconnexion reconnue. Si la réponse est facultative, la signaler et l’exclure des seuils obligatoires. Tester aussi le passage au troisième délai.

Les données brutes de complements_ter indiquent 4 420 gagnants ayant manqué au moins une action de finale sur 38 968 finales avec ce type d’absence, soit 11,34 %. Le modèle tire les absences action par action. Il n’établit pas que le gagnant est encore déconnecté à l’arrivée. Tester une véritable période de reconnexion.

## 4. Économie et équité

Un plafond commun à toutes les tables de bluff, par compte sur 60 minutes glissantes, limite aussi les changements de table si l’état suit le joueur. Le plafond de 6 500 **bruts** donne 6 250 **versés** selon le modèle, pour un compte sans gain antérieur pendant la fenêtre. La limite existante du casino reste 9 000 versés. Le plafond strict ne résout pas la collusion en jeu ni le critère du rapport de gains inférieur ou égal à 1,25 en duel.

### Variante complémentaire à essayer

Garder la réduction des parties très rapides. Décompter les 3 000 premiers Crédits bruts de bluff de la fenêtre sans réduction pour domination répétée. Sur le dépassement, appliquer la protection habituelle si le rapport entre adversaires le justifie. Limiter le total à 6 500. Il s’agit d’un paramètre exploratoire choisi pour cette comparaison. Aucun réglage du jeu n’a changé.

| Scénario, première heure | Rythme seul | P1 actuel | P6 avec plafond strict | Variante 3 000 + plafond |
|---|---:|---:|---:|---:|
| Amis de niveau égal, rythme typique | 2 161 | 2 159 | 2 159 | 2 161 |
| Expert adaptatif contre débutant prudent | 3 216 | 3 049 | 3 049 | 3 202 |
| Expert adaptatif contre adversaire aléatoire | 4 412 | 1 239 | 1 239 | 3 164 |
| Même duel au rythme rapide | 6 541 | 1 494 | 1 494 | 3 383 |
| Partage systématique entre deux à quatre joueurs | 10 800 | 2 430 | 2 430 | 3 780 |
| Victoires systématiques du même joueur en duel | 8 850 | 1 560 | 1 560 | 3 585 |

Les quatre premières lignes sont des moyennes de 300 heures simulées par configuration, avec 6 000 parties sources par scénario. Les deux dernières utilisent des séquences déterministes au seuil de durée de l’étude. Montants bruts d’un compte, arrondis au Crédit.

**Compromis.** La variante réduit la perte du duel atypique de 71,9 % à 28,3 %. Elle laisse davantage de gains aux complices dans certains scénarios. Ne pas l’adopter sans comparer la fréquence de ces cas, l’effet sur la deuxième heure et les changements d’adversaire. Dans le modèle, la deuxième heure du duel atypique passe de 475 à 3 012 contre 4 484 avec la seule protection de rythme. Les deux autres variantes de audit.py sont des comparaisons exploratoires, pas des recommandations.

## 5. Arbitrages recommandés

| Point | Proposition |
|---|---|
| A | Tester le plafond de 6 500 bruts commun au Bluff sur 60 min glissantes. Prévenir avant saturation, montrer le gain réel et le délai de retour. Aucun changement de l’Économie V2. |
| B | Trois expirations cumulées par partie, annonces et décisions obligatoires réunies. Avertir dès la première et avant l’exclusion. La déconnexion reconnue suit C12. Le compteur séparé reste à comparer. |
| C | Garder le critère H5 et ses seuils, montrer H5s à côté et mesurer l’adaptation à profil constant. |
| D | Une mort subite d’un tour. Suspendre quand il ne reste qu’un finaliste connecté, dans le budget de 30 s par joueur et 60 s cumulées par partie. Figer les scores sur la dernière annonce résolue. Avance stricte requise pour le dernier finaliste admissible, sinon sa seule part, sans victoire. Vérifier les autres conditions de forfait. |
| E | Série personnelle visible sans récompense, titre, podium ou mission. Les victoires réduites par O4r restent neutres pour la progression du gagnant. |
| F | Ne pas accepter les pertes extrêmes comme règle définitive. Comparer les variantes et distinguer limitation horaire et réduction pour répétition. |
| G | Tolérer la rotation pour le prototype. À trois, 3,24 points dépassent le seuil de rejet de 3. À quatre, 2,99 ± 0,37 ne suffit pas pour conclure. Prévoir des essais sur parties isolées et cycles. |
| H | Relire D-82 à D-98 sans confirmation globale. Conserver le paquet de 32 cartes et la grille provisoire 150 / 340 / 600. T1 à T4 et T6 peuvent être retenus comme principes. T5 et le calcul des forfaits restent provisoires. Faire apparaître la mort subite dans D-87 et D-97 si retenue. |
| I | Prévoir des compteurs propres au joueur entre serveurs et un identifiant unique enregistré avec le gain. Prévoir reprise après panne. Aucune écriture de profil autorisée ici. |
| J | Joker à trois en maquette, désactivé par défaut. Mesurer sa compréhension et la protection du troisième joueur. |

Pour N2, privilégier la marque réversible « libre » uniquement pour le RDC et les étages 1 à 3. Pour N3, garder Neon District et The Vault inchangés. Pour N5, comparer deux tables actives au démarrage et quatre emplacements prévus, en préservant la place du Contrat secret. Orienter vers les tables déjà occupées. Pour N7, reporter les ventes et garder les offres hors de la table et des résultats. Pour N8, employer « Annoncer », « Croire », « Défier », « Points visibles », « Bluffs réussis » et « Récompense partagée ».

## 6. Reproduction

Dans une copie extraite du ZIP de l’étude, ouvrir le dossier B1 ter contenant bluff.py. Extraire les scripts de cette vérification dans un dossier distinct. Depuis B1 ter, exécuter avec Python 3 en donnant le chemin réel de chaque script.

- `python -B chemin/controle.py` reproduit les deux cas limites.
- `python -B chemin/audit.py` compare les duels, les revanches et deux variantes supplémentaires. P8 conserve 75 % de la part touchée et P9 supprime la réduction entre adversaires. Les deux ont le plafond strict.
- `python -B chemin/variante.py` compare la franchise de 3 000 avec les références. Seuls les bruts sont pertinents pour la variante. Les autres indicateurs internes ne sont pas adaptés à sa logique.

Les journaux joints donnent mes résultats. Les quatre commandes d’origine pour les contrôles K-64, K-65 et les campagnes économiques sont dans le LISEZ-MOI de B1 ter. Les campagnes réécrivent leurs résultats, à exécuter dans une copie. Les 359 anciennes études n’ont pas toutes été rejouées dans ce second avis.
