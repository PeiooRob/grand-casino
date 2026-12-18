# -*- coding: utf-8 -*-
"""B1 quater - Empreintes SHA-256 des fichiers de l'etude.

    python -I -B outils_empreintes.py            controle les fichiers par rapport a EMPREINTES.md
    python -I -B outils_empreintes.py --ecrire   reecrit EMPREINTES.md

Les fins de ligne sont ramenees a LF avant le calcul pour les fichiers texte : l'empreinte ne change donc pas
quand un outil convertit les fins de ligne entre Windows et macOS. Aucun fichier n'est modifie par le controle.
Ne sont pas comptes : les caches (__pycache__, resultats/_cache_...) et le dossier d'essai court (essai_rapide).

Dans le depot (integration D-106), l'etude relit des fichiers de B1 ter dans le dossier voisin ../B1 ter/ : leurs
empreintes sont aussi enregistrees (seconde table, chemins commencant par ../B1 ter/) et controlees. Un changement
d'un de ces fichiers historiques est donc signale. Dans l'archive autonome du bureau, ces fichiers sont des copies
locales (reference/, reference_ter/, resultats_ter/) comptees dans la premiere table.
"""
import hashlib
import os
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
import chemins  # noqa: E402

MANIFESTE = os.path.join(ICI, "EMPREINTES.md")
TEXTE = (".py", ".md", ".json", ".txt", ".html", ".log")
EXCLUS = {"__pycache__", "essai_rapide"}
PREFIXE_DEP = "../B1 ter/"


def fichiers():
    out = []
    for racine, dossiers, noms in os.walk(ICI):
        dossiers[:] = sorted(d for d in dossiers if d not in EXCLUS and not d.startswith("_cache_"))
        for n in sorted(noms):
            chemin = os.path.join(racine, n)
            if os.path.abspath(chemin) == MANIFESTE:
                continue
            out.append(os.path.relpath(chemin, ICI).replace("\\", "/"))
    return sorted(out)


def dependances():
    """Fichiers de B1 ter lus par l'etude dans le depot, sous la forme ../B1 ter/<chemin> ; vide dans l'archive."""
    return [PREFIXE_DEP + rel for rel in chemins.dependances()]


def empreinte(rel):
    with open(os.path.join(ICI, *rel.split("/")), "rb") as f:
        data = f.read()
    if rel.lower().endswith(TEXTE):
        data = data.replace(b"\r\n", b"\n")
    return hashlib.sha256(data).hexdigest(), len(data)


def ecrire():
    lignes = ["# Empreintes SHA-256 de l'étude « B1 quater »", "",
              "Calculées par `python -I -B outils_empreintes.py --ecrire`. Fins de ligne ramenées à LF pour les fichiers texte.",
              "Contrôle : `python -I -B outils_empreintes.py`. Disposition au moment du calcul : %s." % chemins.MODE, "",
              "## Fichiers propres à B1 quater", "", "| Fichier | Octets (LF) | SHA-256 |", "|---|---|---|"]
    liste = fichiers()
    for rel in liste:
        h, t = empreinte(rel)
        lignes.append("| `%s` | %d | `%s` |" % (rel, t, h))
    deps = dependances()
    if deps:
        lignes += ["", "## Fichiers de B1 ter relus par B1 quater (dossier voisin, non modifiés)", "",
                   "| Fichier | Octets (LF) | SHA-256 |", "|---|---|---|"]
        for rel in deps:
            h, t = empreinte(rel)
            lignes.append("| `%s` | %d | `%s` |" % (rel, t, h))
    with open(MANIFESTE, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(lignes) + "\n")
    print("EMPREINTES.md : %d fichiers propres ; %d dependances de B1 ter" % (len(liste), len(deps)))


def controler():
    attendu = {}
    with open(MANIFESTE, encoding="utf-8") as f:
        for ligne in f:
            p = [x.strip().strip("`") for x in ligne.strip().strip("|").split("|")]
            if len(p) == 3 and len(p[2]) == 64:
                attendu[p[0]] = p[2]
    presents = fichiers() + dependances()
    differents = [r for r in presents if r in attendu and empreinte(r)[0] != attendu[r]]
    nouveaux = [r for r in presents if r not in attendu]
    absents = [r for r in attendu if r not in presents]
    n_dep = sum(1 for r in presents if r.startswith(PREFIXE_DEP))
    print("%d fichiers controles (dont %d dependances de B1 ter) ; %d identiques ; %d differents ; %d nouveaux ; %d absents" % (
        len(presents), n_dep, len(presents) - len(differents) - len(nouveaux), len(differents), len(nouveaux), len(absents)))
    for titre, liste in (("DIFFERENT", differents), ("NOUVEAU", nouveaux), ("ABSENT", absents)):
        for r in liste[:40]:
            print("  %s  %s" % (titre, r))
    return 0 if not (differents or nouveaux or absents) else 1


if __name__ == "__main__":
    if "--ecrire" in sys.argv:
        ecrire()
    else:
        sys.exit(controler())
