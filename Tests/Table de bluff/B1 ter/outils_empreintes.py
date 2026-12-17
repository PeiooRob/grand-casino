# -*- coding: utf-8 -*-
"""B1 ter - Empreintes SHA-256 des fichiers de l'etude.

    python outils_empreintes.py            controle les fichiers par rapport a EMPREINTES.md
    python outils_empreintes.py --ecrire   reecrit EMPREINTES.md

Les fins de ligne sont ramenees a LF avant le calcul pour les fichiers texte : l'empreinte ne change donc pas
quand Git convertit les fins de ligne entre Windows et macOS. Aucun fichier n'est modifie par le controle.
"""
import hashlib
import os
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
MANIFESTE = os.path.join(ICI, "EMPREINTES.md")
TEXTE = (".py", ".md", ".json", ".txt", ".html")
EXCLUS = {"__pycache__"}


def fichiers():
    out = []
    for racine, dossiers, noms in os.walk(ICI):
        dossiers[:] = sorted(d for d in dossiers if d not in EXCLUS)
        for n in sorted(noms):
            chemin = os.path.join(racine, n)
            if os.path.abspath(chemin) == MANIFESTE:
                continue
            out.append(os.path.relpath(chemin, ICI).replace("\\", "/"))
    return sorted(out)


def empreinte(rel):
    with open(os.path.join(ICI, rel), "rb") as f:
        data = f.read()
    if rel.lower().endswith(TEXTE):
        data = data.replace(b"\r\n", b"\n")
    return hashlib.sha256(data).hexdigest(), len(data)


def ecrire():
    lignes = ["# Empreintes SHA-256 de l'étude B1 ter", "",
              "Calculées par `python outils_empreintes.py --ecrire`. Fins de ligne ramenées à LF pour les fichiers texte.",
              "Contrôle : `python outils_empreintes.py`.", "", "| Fichier | Octets (LF) | SHA-256 |", "|---|---|---|"]
    liste = fichiers()
    for rel in liste:
        h, t = empreinte(rel)
        lignes.append("| `%s` | %d | `%s` |" % (rel, t, h))
    with open(MANIFESTE, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lignes) + "\n")
    print("EMPREINTES.md : %d fichiers" % len(liste))


def controler():
    attendu = {}
    with open(MANIFESTE, encoding="utf-8") as f:
        for ligne in f:
            p = [x.strip().strip("`") for x in ligne.strip().strip("|").split("|")]
            if len(p) == 3 and len(p[2]) == 64:
                attendu[p[0]] = p[2]
    presents = fichiers()
    differents = [r for r in presents if r in attendu and empreinte(r)[0] != attendu[r]]
    nouveaux = [r for r in presents if r not in attendu]
    absents = [r for r in attendu if r not in presents]
    print("%d fichiers controles ; %d identiques ; %d differents ; %d nouveaux ; %d absents" % (
        len(presents), len(presents) - len(differents) - len(nouveaux), len(differents), len(nouveaux), len(absents)))
    for titre, liste in (("DIFFERENT", differents), ("NOUVEAU", nouveaux), ("ABSENT", absents)):
        for r in liste[:40]:
            print("  %s  %s" % (titre, r))
    return 0 if not (differents or nouveaux or absents) else 1


if __name__ == "__main__":
    if "--ecrire" in sys.argv:
        ecrire()
    else:
        sys.exit(controler())
