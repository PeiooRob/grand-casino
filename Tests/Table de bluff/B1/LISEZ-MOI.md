# Table de bluff — copie dans le dépôt des simulations B1 et B1 bis (Mac)

> Copie faite sur le PC le 17/12/2026, à la demande du propriétaire (D-99).
> **Ce sont des simulations hors du jeu** (profils programmés, durées modélisées). Aucune partie réelle, rien dans Roblox Studio, aucune donnée de joueur.
> Notes de synthèse : [[Table de bluff - B1 et B1 bis (simulations)]] et [[B1-01 Réconciliation B0 et B1]].

## D'où viennent ces fichiers

- Le travail a été fait sur le Mac les 16 et 17/12/2026, **hors du dépôt et hors de Studio**, sans le dossier B0 (resté sur le PC).
- Il est arrivé sur le PC dans le dossier de reprise `Grand-Casino-Bluff-Reprise-PC` (bureau Windows). **Les originaux du bureau n'ont pas été modifiés.**
- Ce dossier en est la copie complète : **783 fichiers**.

| Dossier ou fichier | Contenu | Fichiers |
|---|---|---|
| `grand-casino-B1/` | Les 776 fichiers d'origine du Mac : rapports, transmission C1 à C15, simulateur, scripts d'étapes, journaux | 776 |
| `grand-casino-B1/resultats/` | Résultats bruts de B1 (JSON) | 365 |
| `grand-casino-B1/resultats_bis/` | Résultats bruts de B1 bis (JSON) | 361 |
| `verification/` | **Contrôles complémentaires externes** (17/12/2026) : note, script et résultats attendus des deux défauts trouvés dans les simulations | 4 |
| `00-LIRE-AVANT-TOUT.txt`, `01-CLAUDE-MAC.txt`, `02-CLAUDE-PC.txt` | Messages du dossier de reprise. `01-CLAUDE-MAC.txt` est une **proposition** de message : elle ne vaut ni décision ni preuve que B2 a été lancé | 3 |
| `LISEZ-MOI.md`, `EMPREINTES.md` | Ajoutés sur le PC (cette fiche et le manifeste des empreintes) | 2 |

## À lire en premier

1. `grand-casino-B1/Rapport-B1-bis.html` : rapport complet, lisible hors ligne dans un navigateur.
2. `grand-casino-B1/Transmission-C1-C15-actualise-Mac.md` : décisions C1 à C15 et leurs statuts ; arbitrages avant B2 au § 16.12.
3. `grand-casino-B1/RAPPORT_B1.md` et `RAPPORT_B1_bis.md` : textes des rapports.
4. `verification/NOTE.txt` : les deux défauts des simulations (**non corrigés**).
5. `grand-casino-B1/README.md` : commandes pour rejouer les calculs.

## Ce qui diffère des originaux

**780 fichiers sont identiques aux originaux, octet pour octet** (empreintes SHA-256 dans `EMPREINTES.md`).

**3 fichiers sont modifiés**, chacun en un seul endroit : le chemin personnel du Mac `/Users/<compte>/Projets Roblox/` est remplacé par `~/Projets Roblox/` (11 octets de moins par fichier). C'est la convention que le Mac applique lui-même dans son rapport HTML (`rapport/generer_rapport.py`, ligne 428).

| Fichier | Ligne | Raison |
|---|---|---|
| `grand-casino-B1/RAPPORT_B1.md` | 6 | Chemin du dossier de travail du Mac |
| `grand-casino-B1/Transmission-C1-C15-actualise-Mac.md` | 5 | Emplacement de la version du Mac |
| `grand-casino-B1/outils/actualiser_transmission.py` | 18 | Texte que ce script écrit dans la transmission : masqué aussi, pour que le script reproduise la transmission masquée |

`rapport/generer_rapport.py` contient encore la chaîne `/Users/` : c'est l'expression qui masque les chemins, sans aucun nom de compte. Il est inchangé.

## Contrôles faits sur le PC (17/12/2026)

Tous les essais d'exécution ont été faits sur une **copie d'essai hors du dépôt** : aucun fichier de ce dossier n'a été réécrit par un script.

| Contrôle | Résultat |
|---|---|
| Nombre de fichiers, originaux et copie | 783 et 783 |
| Empreintes SHA-256 | 780 identiques, 3 différences attendues (masquage) |
| Chemin personnel restant dans la copie | Aucun |
| Syntaxe des 30 scripts Python (sans exécution) | Aucune erreur |
| `rapport/generer_rapport.py` | Rapport HTML régénéré **identique** à `Rapport-B1-bis.html`, aux fins de ligne près |
| `outils/actualiser_transmission.py` | Transmission régénérée **identique** à la transmission masquée, aux fins de ligne près |
| `outils/nonregression_B1.py` | 2 400 parties identiques sur 2 400, comme dans `log_nonregression.txt` |
| `verification/verification.py` (Python 3.13, Windows) | Sortie **identique** à `verification/resultats.txt` : les deux défauts sont reproduits sur le PC |

**Non refait sur le PC :** les simulations des études (`bis_1` à `bis_7b`, étapes 0 à 9), environ 30 minutes de calcul sur le Mac. Leurs résultats sont ceux du Mac.

## Précautions

- **Ne rien modifier ici.** Les corrections des deux défauts se feront sur une copie, avec les résultats avant et après, sur accord du propriétaire.
- **Les scripts écrivent dans ce dossier** quand on les lance (`resultats/`, `resultats_bis/`, `Rapport-B1-bis.html`). Pour un essai, travailler sur une copie hors du dépôt.
- **Sous Windows, un script qui réécrit un fichier texte le produit avec des fins de ligne CRLF.** Le contenu ne change pas, mais l'empreinte change.
- Lancer les scripts depuis `grand-casino-B1/` ; lancer `verification/verification.py` depuis ce dossier (`python -B verification/verification.py`). Il attend `grand-casino-B1/` à côté de `verification/`.
- Python 3.9 ou plus récent, bibliothèque standard seulement.
- Les résultats JSON, les journaux et le rapport HTML sont exclus de Graphify (`.graphifyignore`). Les rapports et la transmission en Markdown restent analysables.
