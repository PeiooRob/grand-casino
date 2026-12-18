# Étude « B1 quater » — contre-vérification de B1 ter, corrections ciblées

> Étude du 18/12/2026, faite sur le PC, **hors du jeu** : simulations Python seulement.
> Le nom « B1 quater » et les corrections de K-66 et K-67 dans le simulateur sont **validés** (D-103). L'étude a été **intégrée au dépôt** le 18/12/2026 (D-106).
> Depuis la remise de l'étude, le propriétaire a tranché le point A (plafond, D-104) et le point B (inactivité, D-105). **Le reste n'est pas validé** : franchise, sous-plafonds, seuils d'admissibilité et lectures des règles de clôture ambiguës restent des hypothèses de travail.

## À quoi sert ce dossier

Une contre-vérification indépendante de l'étude B1 ter (table de bluff de GRAND CASINO) a relevé deux problèmes dans le simulateur et proposé une variante économique. Ce dossier :

1. reproduit ces deux problèmes, puis les corrige dans le simulateur (défauts K-66 et K-67) ;
2. ajoute une couche d'essai pour les déconnexions et reconnexions (règle C12) ;
3. présente séparément les indicateurs qui étaient mélangés (K-68) et explique un écart de valeurs (K-69) ;
4. compare à nouveau les protections économiques : P1, P6, la variante « franchise de 3 000 » et une piste supplémentaire (PT) ;
5. fournit un rapport et tout ce qu'il faut pour une nouvelle vérification indépendante.

Commencer par **`Rapport-B1-quater.html`** (à ouvrir dans un navigateur, hors ligne) ou par `RAPPORT_B1_quater.md` (même contenu, en texte). Le rapport décrit l'étude telle qu'elle a été remise ; son encadré d'en-tête indique les décisions prises depuis.

## Ce que ce dossier n'est pas

- Ce n'est **pas un test dans Roblox Studio**. Aucun script du jeu, aucun profil, aucune donnée de joueur n'a été lu ni modifié.
- Ce n'est pas une décision. Franchise, sous-plafonds et seuils d'admissibilité sont des **hypothèses de travail**.
- L'Économie V2 est appliquée telle quelle : ses tranches et son plafond de 9 000 Crédits versés ne changent pas.
- Les dossiers B0, B1 (dont B1 bis) et B1 ter du dépôt ne sont pas modifiés.
- Les campagnes complètes de B1 ter n'ont pas été relancées : leurs résultats sont relus tels quels.

## Deux dispositions : dépôt et archive autonome

L'étude existe sous deux formes, qui donnent les mêmes résultats :

| Disposition | Où | Fichiers de B1 ter |
|---|---|---|
| **Dépôt** (ce dossier, D-106) | `Tests/Table de bluff/B1 quater/` | Lus **sans modification** dans le dossier voisin `../B1 ter/` (modules à sa racine, `reference/`, `resultats/`). Rien n'est dupliqué. |
| **Archive autonome** (remise du 18/12/2026) | dossier et archive ZIP `Grand-Casino-Bluff-B1-quater`, gardés hors du dépôt | Copies locales `reference_ter/`, `reference/` et `resultats_ter/`, identiques octet pour octet. |

`chemins.py` choisit la disposition tout seul (présence de `reference_ter/`). Tous les chemins sont relatifs et construits avec `os.path` : aucun lecteur, aucun séparateur ni aucun chemin personnel n'est écrit en dur. Le même code fonctionne sous Windows et sous macOS, quel que soit l'emplacement du dépôt, à une condition : `B1 ter` et `B1 quater` doivent rester côte à côte dans `Tests/Table de bluff/`.

## Relancer

Python 3 suffit (étude faite avec Python 3.13 sous Windows). Aucune bibliothèque à installer, aucun accès au réseau. Depuis ce dossier :

```
python3 -I -B -X utf8 relancer_tout.py
python3 -I -B -X utf8 rapport/construire_rapport.py
python3 -I -B -X utf8 outils_empreintes.py
```

(sous Windows, `python` au lieu de `python3`.)

- `relancer_tout.py` rejoue les cinq suites de contrôles (173 contrôles), les mesures des phases 3 et 4 et les trois scripts de la contre-vérification, puis écrit `journaux/` et `resultats/`. Compter trois à six minutes. Le code de sortie est 0 si tout réussit. Ce n'est pas une campagne complète : les campagnes de B1 ter sont relues, pas relancées.
- `relancer_tout.py rapide` fait un essai court dans `essai_rapide/`, sans toucher aux résultats de l'étude.
- `rapport/construire_rapport.py` reconstruit le rapport à partir des fichiers de résultats. Le texte source ne contient aucun chiffre mesuré : seulement des repères remplacés à la construction.
- `outils_empreintes.py` contrôle chaque fichier par rapport à `EMPREINTES.md` (empreinte SHA-256). Dans le dépôt, il contrôle aussi les fichiers de B1 ter relus dans `../B1 ter/` : une modification de ces fichiers historiques est signalée. Avec `--ecrire`, il réécrit `EMPREINTES.md` : à faire après une relance, car les durées inscrites dans les journaux et dans deux fichiers de résultats changent.

Les simulations sont déterministes : mêmes graines, mêmes résultats. `qua_4_economie.py` garde ses échantillons dans `resultats/_cache_…/` pour ne pas les recalculer ; ce dossier peut être supprimé sans risque, n'est pas dans l'archive et est exclu de Git. `essai_rapide/` l'est aussi.

## Contenu

| Élément | Rôle | Origine |
|---|---|---|
| `chemins.py` | Emplacement des fichiers de B1 ter (dépôt ou archive) | **Nouveau** (intégration, D-106) |
| `bluff.py` | Moteur de partie | B1 ter, **modifié** : données de clôture (K-66), remplaçant compté (K-67), couche de reconnexion C12 |
| `cloture.py` | Statut, admissibilité et récompense de chaque joueur à la fin d'une partie | **Nouveau** |
| `eco_ter.py` | Modèle économique | B1 ter, **modifié** : lit la clôture ; option « franchise » |
| `bis_sim.py` | Profils de joueurs | B1 ter, inchangé (gardé ici car il s'appuie sur le `bluff.py` corrigé) |
| `ter_2_k64.py`, `tests_k64.py` | Scénarios économiques et contrôles K-64 de B1 ter | B1 ter ; seule la ligne qui situe les fichiers de B1 bis passe par `chemins.py` |
| `tests_k65.py` | Contrôles K-65 | B1 ter, bloc (c) **adapté** à K-67 ; fichiers de B1 bis situés par `chemins.py` |
| `tests_k66.py`, `tests_k67.py`, `tests_variante.py` | Contrôles des corrections et de la variante | **Nouveaux** |
| `qua_3_indicateurs.py` | Phase 3 : indicateurs séparés, progression à profil constant | **Nouveau** |
| `qua_4_economie.py`, `qua_4b_franchise_taille.py` | Phase 4 : comparaison économique | **Nouveaux** |
| `temoin_ter.py` | Rejoue le même calcul sur les modules « avant » et « après » | **Nouveau** |
| `relancer_tout.py` | Lanceur unique | **Nouveau** |
| `contre_verification/` | Avis, scripts et journaux de la contre-vérification, **tels que reçus** | Tiers |
| `resultats/` | Résultats de cette étude (JSON) | Produits ici |
| `journaux/` | Sorties des contrôles et des mesures (UTF-8) | Produits ici |
| `rapport/` | Texte source, gabarit et constructeur du rapport | Produits ici |
| `EMPREINTES.md` | Empreinte SHA-256 et taille de chaque fichier, et des fichiers de B1 ter relus | Produit ici |
| `../B1 ter/` (racine) | Modules de B1 ter **inchangés** : le témoin « avant » | Dossier voisin, lu seulement |
| `../B1 ter/reference/` | Modules de B1 bis, utilisés par les contrôles de non-régression | Dossier voisin, lu seulement |
| `../B1 ter/resultats/` | Résultats de B1 ter réutilisés | Dossier voisin, lu seulement |

Pour voir exactement ce qui a changé dans le simulateur, comparer `bluff.py` et `eco_ter.py` avec leurs versions de `../B1 ter/`.

## Hypothèses de travail

| Hypothèse | Valeur | Où | Statut |
|---|---|---|---|
| Participation minimale pour une récompense | au moins une action faite à la main | `cloture.py`, `HYPOTHESES` | hypothèse |
| Seuil compétitif | au moins 50 % des occasions offertes | `cloture.py` | hypothèse |
| Tours complets pour un forfait ou une XP partielle | 2 | `cloture.py` | hypothèse |
| Décision transmise à un remplaçant | obligatoire : son expiration est comptée pour lui | `bluff.py`, `Regles(remplacant="compte")` | **validé** depuis (D-105) |
| Durées de la couche de reconnexion | 15 s pour annoncer, 10 s pour décider, 30 s de siège réservé, suspension de 30 s et 60 s au total | `bluff.py`, `Reseau` | provisoires jusqu'aux essais réels (D-105 pour 15 s et 10 s) |
| Franchise de la variante | 3 000 Crédits bruts par heure | `qua_4_economie.py` | hypothèse privilégiée (D-104), non validée |
| Plafond de travail | 6 500 Crédits bruts par compte sur 60 minutes glissantes | `qua_4_economie.py` | principe retenu, montant provisoire (D-104) |
| Sous-plafonds de la piste PT | 5 050 en duel, 6 200 à trois joueurs | `qua_4_economie.py` | non validés (D-104) |

Les seuils d'évaluation du protocole (cible de 6 500 Crédits bruts par heure, rapport de 1,25 entre abus et jeu légitime) sont ceux de B1 ter, **inchangés**.

## Limites

- Les joueurs sont des profils programmés. De vrais joueurs se comportent autrement.
- Les durées de partie viennent d'un modèle par phases, jamais chronométré : tous les « Crédits par heure » en dépendent.
- La couche de reconnexion utilise une horloge simulée. Elle vérifie la logique des règles, pas un vrai réseau.
- La fréquence réelle des départs, des coupures et de l'inactivité n'est pas connue : les incidents sont vérifiés cas par cas, pas pondérés dans les gains horaires.
- Dix règles de clôture restent ambiguës dans les documents de référence ; la simulation a dû choisir une lecture pour chacune. Elles sont listées dans le rapport.
- Le fonctionnement sous macOS a été vérifié par analyse des chemins et par une copie déplacée sur le PC, pas sur un Mac.

## Confidentialité

Ce dossier ne contient ni donnée de joueur, ni profil, ni nom d'utilisateur, ni chemin personnel, ni adresse. Il n'a fait l'objet d'aucun envoi externe.
