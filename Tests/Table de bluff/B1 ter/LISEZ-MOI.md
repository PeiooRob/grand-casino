# Table de bluff — étude B1 ter (17/12/2026)

> Vérification approfondie et correction des simulations avant B2.
> **Tout est simulé hors du jeu, en Python.** Rien n'a été fait dans Roblox Studio, aucun script du jeu n'a été modifié, aucun profil ni donnée réelle n'a été utilisé, l'Économie V2 n'a pas été modifiée.
> **Rien n'est validé par cette étude.** Les neuf points de la configuration de travail sont des hypothèses, pas des décisions. « B1 ter » est un nom de travail.

## Par où commencer

| Vous voulez… | Ouvrez |
|---|---|
| Lire le bilan | `Rapport-B1-ter.html` (double-clic ; fonctionne hors ligne, thème sombre ou clair) |
| Le même contenu en texte | `RAPPORT_B1_ter.md` |
| Vérifier un chiffre | le fichier de `resultats/` cité dans le rapport, ou le journal du script dans `journaux/` |
| Tout rejouer | la section « Reproduire » ci-dessous |

## Ce que contient le dossier

| Élément | Rôle |
|---|---|
| `bluff.py` | Moteur de simulation **corrigé** (K-65, règle du dernier finaliste, somme de gauche à droite, profils d'étude H6i et H6r, profils mixtes) |
| `bis_sim.py` | Outils de campagne de B1 bis (parties en miroir, intervalles de confiance), repris tels quels à une ligne près : le dossier de résultats, distinct de celui de B1 bis |
| `eco_ter.py` | Modèle économique réécrit : reproduit d'abord B1 bis au chiffre près, défaut K-64 compris, puis ajoute les protections P1 à P7 |
| `tests_k65.py` | 45 contrôles automatiques de la finale (mort subite) |
| `tests_k64.py` | 38 contrôles automatiques des protections économiques |
| `ter_1_k65_impact.py` | Rejoue les 359 études de B1 bis avec le moteur corrigé et mesure les écarts |
| `ter_2_k64.py` | Compare les protections P0 à P7 : abus, joueurs honnêtes, déplacements, seuils |
| `ter_3_campagne.py` | Nouvelle campagne (563 études) dans la configuration de travail |
| `ter_3b_complements.py` | Poids de la main (mesure littérale), information révélée, finaliste absent |
| `ter_3c_reflexion.py` | Réflexion contre hasard (255 études) : profils attentifs, séries de revanches |
| `ter_4_economie.py` | Crédits et XP par heure, durées de session, avant et après |
| `reference/` | Copies **inchangées** des fichiers d'origine de B1 bis utilisés pour les comparaisons |
| `resultats/` | Résultats bruts (JSON) : un fichier par étude, plus six synthèses |
| `journaux/` | Sortie complète de chaque script |
| `rapport/` | Source du rapport (`rapport_source.md`), gabarit HTML et générateur |
| `EMPREINTES.md`, `outils_empreintes.py` | Empreintes SHA-256 de tous les fichiers, et leur contrôle |

## Reproduire

Depuis ce dossier, avec Python 3 (étude faite avec Python 3.13.17 sous Windows) et **sans aucune bibliothèque externe** :

```
python tests_k65.py 2000
python tests_k64.py
python ter_1_k65_impact.py
python ter_2_k64.py 6000 300
python ter_3_campagne.py 1.0
python ter_3b_complements.py 40000
python ter_3c_reflexion.py 1.0
python ter_4_economie.py 6000 300
python rapport/construire_rapport.py
python outils_empreintes.py
```

- **Durée** : environ un quart d'heure sur 12 processus (campagne 6 min, rejeu de B1 bis 6 min, le reste 4 min).
- **Graines fixes** : chaque lancement redonne les mêmes fichiers. Les sommes sont faites de gauche à droite pour ne pas dépendre de la version de Python.
- **Nombre de processus** : dernier argument des scripts `ter_1`, `ter_3`, `ter_3b` et `ter_3c` (12 par défaut). Il ne change pas les résultats.
- **Dossier historique** : `ter_1_k65_impact.py`, `ter_3_campagne.py` et `ter_4_economie.py` **lisent** les résultats de B1 bis dans `../B1/grand-casino-B1/resultats_bis/`. Ils n'y écrivent rien. `ter_1` accepte un autre chemin en premier argument.
- **Attention** : relancer un script réécrit ses fichiers dans `resultats/`. Aux tailles ci-dessus, il les réécrit à l'identique. Pour un essai rapide à taille réduite (par exemple `python ter_3_campagne.py 0.05 2`), travailler sur une copie du dossier.
- `python outils_empreintes.py` compare les fichiers à `EMPREINTES.md` et signale tout écart.

## Pour une seconde vérification

Les points que je conseille de contrôler en priorité :

1. **K-65** : `tests_k65.py` rejoue le défaut sur l'ancien moteur (`reference/bluff.py`, graine 12) puis vérifie sur 2 000 parties aléatoires qu'aucun joueur hors finale n'annonce, ne décide ni ne remplace un décideur. La règle retenue pour le dernier finaliste encore présent (avance stricte, sinon part de partage) est **une lecture**, signalée comme telle au point D du rapport.
2. **K-64** : `tests_k64.py` reproduit d'abord les chiffres publiés de B1 bis (7 647,61 Crédits bruts par heure pour le partage à deux à 3 joueurs), puis montre l'effet de la correction. La distinction entre la cible de 6 500 Crédits **bruts** (protocole) et le plafond de 9 000 Crédits **versés** (Économie V2) est contrôlée par un test.
3. **Seuils** : aucun seuil du protocole n'a été modifié. Ils sont recopiés dans `resultats/campagne_synthese.json` (`_seuils_protocole`) et comparés tels quels.
4. **Limites** : la section « Méthode, limites et reproductibilité » du rapport liste ce qui n'est pas mesuré (durées modélisées, profils simulés, missions et série globale non simulées, suspension de reconnexion non simulée, aucun essai réel).

## Ce qui n'a pas été touché

- Le dossier historique `Tests/Table de bluff/B1/` (B1 et B1 bis) et `Tests/Table de bluff/B0/`.
- Roblox Studio, les scripts du jeu, les profils, l'Économie V2, l'Aile Prestige.
- Aucun commit, aucun push, aucune publication, aucun téléversement, aucune analyse Graphify.
