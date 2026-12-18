# Table de bluff — B2 et B3 : fabrication de l'archive

Ce dossier ne contient **aucune simulation** et **aucun test dans Roblox Studio**. Il contient l'outil qui assemble le dossier commun B2 + B3 en pages lisibles hors ligne (décision D-120 du 18/12/2026).

## Contenu

| Fichier | Rôle |
|---|---|
| `construire_dossier_b2_b3.py` | Assemble les pages, crée le ZIP, l'extrait dans un dossier vide et le contrôle |
| `LISEZ-MOI.md` | Cette page |

## Ce que le script lit (sans rien modifier)

- les 16 notes du dossier : `Documentations/Game Design/Table de bluff - B2 et B3 (dossier commun).md` et `Documentations/Game Design/Table de bluff B2-B3/` ;
- les lignes D-116 à D-120 de `Documentations/Décisions validées/Décisions validées.md` ;
- les maquettes : `Assets/UI/Table de bluff/maquettes-B2/` ;
- le convertisseur Markdown de B0 : `Tests/Table de bluff/B0/construire_dossier_b0.py`, importé sans être exécuté ni modifié.

## Utilisation

```
python -I -B -X utf8 construire_dossier_b2_b3.py <dossier_de_travail> <chemin_du_zip>
```

- `<dossier_de_travail>` : un dossier **hors du dépôt** ; le script y écrit `Grand-Casino-Bluff-B2-B3/`.
- `<chemin_du_zip>` : l'archive à produire. Un fichier du même nom est remplacé.
- La variable d'environnement `B2B3_MOTS_INTERDITS` (mots séparés par `;`) ajoute des mots dont la présence dans l'archive est une erreur. Elle sert à vérifier qu'aucun nom d'utilisateur n'y figure, sans écrire ce nom dans le dépôt.

Le script affiche un bilan et se termine en erreur si un contrôle échoue.

## Contrôles faits après extraction

1. l'archive est lisible et contient `index.html` à sa racine ;
2. chaque fichier extrait est identique au fichier fabriqué (empreinte SHA-256) ;
3. chaque lien relatif (`href`, `src`) mène à un fichier présent ; chaque lien vers un écran (`#ecran=…`) désigne un écran déclaré par les maquettes ;
4. aucune ressource en ligne (feuille de style, script, police, image) ;
5. aucun chemin absolu de l'ordinateur, aucune adresse électronique, aucun mot interdit.

## Dernière fabrication

19/12/2026, sur le PC : 33 fichiers, 24 pages, aucune erreur. L'archive est sur le bureau du PC ; elle n'est pas dans le dépôt, puisque le dépôt en contient toutes les sources.

## Ce que ce dossier ne fait pas

- Il ne modifie ni les notes, ni les maquettes, ni `B0/`, `B1/`, `B1 ter/`, `B1 quater/`.
- Il ne touche ni Roblox Studio, ni les scripts du jeu, ni les profils.
- Il ne lance aucune simulation.
