# GRAND CASINO — Table de bluff : simulations B1 et B1 bis (Mac)

Dossier de travail **indépendant** du dépôt `grand-casino` et de Roblox Studio. Il ne contient aucune donnée de joueur, aucun contenu de B0 et aucun fichier du dépôt.

## À lire en premier
| Fichier | Contenu |
|---|---|
| `Rapport-B1-bis.html` | **Rapport complet**, autonome et lisible hors ligne : synthèse, règles recommandées, graphiques, résultats et intervalles, limites, arbitrages, rappel intégral de B1, journaux bruts. |
| `RAPPORT_B1_bis.md` | Texte du rapport B1 bis (source du HTML). |
| `RAPPORT_B1.md` | Rapport B1 (16/12/2026), inchangé. |
| `Transmission-C1-C15-actualise-Mac.md` | Document de transmission C1 à C15, actualisé après B1 et B1 bis. Les statuts dépassés sont barrés, rien n'est supprimé. |

## Reproduire les résultats
- **Python 3.9 ou plus récent, bibliothèque standard seulement.** Aucune installation n'est nécessaire.
- Les calculs utilisent 8 processus (`multiprocessing`). Lancer chaque script depuis ce dossier.
- **Graines :** la donne d utilise la graine `graine × 1 000 003 + d`, avec `graine = 2026` par défaut (B1 : relances avec les graines 7777 et 8888, à partir de la donne 1 000 000). Chaque fichier JSON de résultats enregistre sa configuration (`_cfg`), son nombre de donnes (`_N`) et sa première donne (`_depart`). Les scripts qui tirent leurs donnes eux-mêmes (`bis_5_methodo.py`, `bis_7_economie.py`) fixent leurs graines dans le code. Les résultats sont donc rejouables à l'identique.

### B1 (rappel)
| Script | Rôle |
|---|---|
| `bluff.py` | Moteur de règles pur et joueurs simulés (étendu en B1 bis, compatible avec B1) |
| `sim.py` | Lanceur de B1 (donnes en miroir, comparaisons appariées, intervalles) |
| `controles.py` | Probabilités exactes et vue légale |
| `etape0_1.py`, `etape0_1b.py` | Recette et duel de référence |
| `etape1s_2_3.py`, `etape1c.py` | Sensibilité de H5, rotation, expirations |
| `etape2b_5_6_7_9.py` | Sièges, égalités, valeur à l'honneur, paquet, robustesse |
| `etape4_8.py` | Départs (énumération) et économie |
| `complements.py`, `relances.py`, `rapide.py` | Compléments, relances sur de nouvelles donnes, lecture rapide |
| `resultats/` | 365 fichiers JSON de résultats bruts de B1 |
| `resultats_etapes_2b_9.txt`, `resultats_etapes_4_8.txt` | Sorties texte de B1 |
| `B1_archive/` | Copie du simulateur de B1 avant extension (référence de non-régression) |

### B1 bis
```
python3 outils/nonregression_B1.py         # B1 rejoué à l'identique : 2 400 / 2 400
python3 controles_bis.py                    # mort subite, test de bruit, historique public de H6
python3 bis_1_experts.py 5000               # H5, H5s, H6 : familles, revanches, 2-3-4 joueurs, paramètres de H6
python3 bis_2_rotation_ms.py 50000 20000    # partie isolée / cycle ; mort subite A, B, C, D
python3 bis_3_expirations.py 10000          # décisions successives, téléphone lent, connexion instable, X1, X6
python3 bis_4_ententes3.py 20000            # paire complice à 3 joueurs : règle actuelle, joker, double décision
python3 bis_4b_ententes_base.py 20000       # effet propre de l'entente (avec / sans), 3 et 4 joueurs
python3 bis_5_methodo.py 20000              # poids de la main, 5 populations, intervalles (miroir, séries)
python3 bis_7_economie.py 6000              # durées avec mort subite, scénarios, protections, rentabilité de l'attente
python3 bis_7b_economie_complement.py       # protection O4r, nourrissage déguisé, scénarios S1 à S10, courbe d'attente
python3 bis_6_forfait.py                    # forfait : méthodes 2a et 3, invariants 1 à 9
python3 rapport/generer_rapport.py          # régénère Rapport-B1-bis.html à partir des résultats
```
- Chaque sortie est enregistrée dans un journal par redirection, par exemple `python3 bis_1_experts.py 5000 > log_bis_1.txt` (`log_bis_4b.txt` pour `bis_4b`, `log_bis_7b.txt` pour `bis_7b`, `log_nonregression.txt` et `log_controles_bis.txt` pour les contrôles).
- `bis_sim.py` : lanceur de B1 bis (parties, séries de revanches, durées par phases, intervalles).
- `resultats_bis/` : résultats bruts de B1 bis en JSON. `economie_bis.json` contient les tableaux de l'économie ; `economie_bis_complement.json` ceux du complément (O4r).
- `log_bis_*.txt`, `log_controles_bis.txt`, `log_nonregression.txt` : sorties exactes des scripts.
- Durée totale sur ce Mac : environ 30 minutes.
- `bis_7b_economie_complement.py` réutilise le modèle de `bis_7_economie.py` et lui ajoute la protection O4r (sens unique relatif) ; il ne modifie pas ce fichier.
- `outils/nonregression_B1.py` rejoue 2 400 parties de B1 avec le simulateur actuel et la copie archivée, et vérifie qu'elles sont identiques.
- `outils/actualiser_transmission.py` produit le document de transmission actualisé à partir de la version initiale (`outils/transmission_initiale_16-12-2026.md`) et de la section 16 (`outils/transmission_section16.md`).

## Corrections faites pendant B1 bis
- **Mort subite :** une boucle sans fin pouvait se produire quand un finaliste était exclu pendant un tour supplémentaire. Le décideur est maintenant cherché parmi les finalistes encore actifs, et le tour s'arrête s'il n'en reste aucun. Le cas n'existait qu'avec des expirations ; les études 1 et 2 sont identiques avant et après.
- **Économie :** la protection D (combinaison) valait C seul. Elle vaut maintenant B × C. Corrigé avant le calcul.

## Ce qui n'est pas ici
- **B0**, resté sur le PC Windows. Rien n'en a été recréé. La variante F (« deux valeurs proposées par Victoria ») n'a pas pu être simulée.
- Aucun fichier du dépôt, aucune donnée de Studio, aucun profil.
