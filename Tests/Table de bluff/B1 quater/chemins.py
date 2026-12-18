# -*- coding: utf-8 -*-
"""B1 quater - Emplacement des fichiers historiques de B1 ter lus par l'etude. Ils ne sont jamais modifies.

Deux dispositions sont prevues, choisies automatiquement :
  - « archive autonome » (dossier et archive ZIP de l'etude, remis le 18/12/2026) : les copies locales
    reference/, reference_ter/ et resultats_ter/ sont presentes et sont utilisees ;
  - « depot » (Tests/Table de bluff/B1 quater/, integre le 18/12/2026, D-106) : ces copies n'existent pas ;
    les memes fichiers, identiques octet pour octet, sont lus dans le dossier voisin ../B1 ter/.

Tous les chemins sont relatifs a ce fichier et construits avec os.path, sans separateur ni lecteur ecrits en dur :
le meme code fonctionne sous Windows, macOS et Linux, quel que soit l'emplacement du depot.
Les empreintes des fichiers lus dans ../B1 ter/ sont controlees par outils_empreintes.py."""
import os

ICI = os.path.dirname(os.path.abspath(__file__))
B1TER = os.path.normpath(os.path.join(ICI, os.pardir, "B1 ter"))
AUTONOME = os.path.isdir(os.path.join(ICI, "reference_ter"))
MODE = "archive autonome" if AUTONOME else "depot"

if AUTONOME:
    REFERENCE = os.path.join(ICI, "reference")            # fichiers de B1 bis, copies par B1 ter
    REFERENCE_TER = os.path.join(ICI, "reference_ter")    # modules de B1 ter inchanges : le temoin « avant »
    RESULTATS_TER = os.path.join(ICI, "resultats_ter")    # resultats de B1 ter reutilises
else:
    REFERENCE = os.path.join(B1TER, "reference")
    REFERENCE_TER = B1TER
    RESULTATS_TER = os.path.join(B1TER, "resultats")
    for _d in (REFERENCE, REFERENCE_TER, RESULTATS_TER):
        if not os.path.isdir(_d):
            raise SystemExit("B1 quater : dossier introuvable : %s\n"
                             "Dans le depot, le dossier « B1 ter » doit etre a cote de « B1 quater ». "
                             "Sinon, utiliser l'archive autonome de l'etude." % _d)

# Fichiers de ../B1 ter/ que l'etude peut lire en disposition « depot » (controles d'empreintes).
MODULES_TER = ("bis_sim.py", "bluff.py", "eco_ter.py", "ter_2_k64.py", "tests_k64.py", "tests_k65.py")


def dependances():
    """Chemins relatifs a ../B1 ter/ des fichiers lus en disposition « depot » ; liste vide en archive autonome."""
    if AUTONOME:
        return []
    out = list(MODULES_TER)
    for sous in ("reference", "resultats"):
        base = os.path.join(B1TER, sous)
        for racine, dossiers, noms in os.walk(base):
            dossiers[:] = sorted(d for d in dossiers if d != "__pycache__")
            for n in sorted(noms):
                out.append(os.path.relpath(os.path.join(racine, n), B1TER).replace("\\", "/"))
    return sorted(out)
