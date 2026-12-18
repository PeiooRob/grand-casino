# -*- coding: utf-8 -*-
"""B1 quater - Temoin « avant » : rejoue un cas sur les modules de B1 ter INCHANGES (chemins.REFERENCE_TER :
reference_ter/ dans l'archive autonome, ../B1 ter/ dans le depot).

Lance par les tests dans un processus separe, avec le dossier des modules de B1 ter comme dossier courant (seul
dossier ajoute a sys.path ; rien n'y est ecrit, -B empeche le cache de Python), pour que les deux versions
des modules ne se melangent jamais. Ecrit un objet JSON sur la sortie standard.
Usage : python -I -B temoin_ter.py controle | session"""
import json
import os
import random
import sys

sys.path.insert(0, os.getcwd())


def controle():
    """Les deux donnes du controle de la contre-verification externe (controle.py), a l'identique."""
    import bluff as b
    import eco_ter as E
    import ter_2_k64 as K
    out = []
    for d in (0, 1):
        g = 2026 * 1000003 + d
        r = b.Regles(n=2, **E.REGLES)
        x = b.jouer(r, b.donner(r, g), ["X6", "H5s"], g * 37, partie=2 * d, premier=d % 2)
        y = E.issue_de(x, random.Random(1), ["typique"])
        z = E.session(dict(n=2, ech=[y], rythme="typique"), K.GR, K.PROTS[1], random.Random(1), K.SEUILS[2], duree=y[2]["typique"] + 1)
        out.append(dict(exclu=x["exclu"], arret=x["arret"], tot=x["tot"], gagnants=x["gagnants"], nul=x["nul"],
                        brut=z["brut"], xp=z["xp"], champs=len(y)))
    return out


SCENARIOS = [(("H5s", "H1"), 2, 31000), (("H6", "H1", "H1"), 3, 32000), (("H5s", "H5", "H4", "H1"), 4, 33000),
             (("H5", "H5"), 2, 34000)]


def session(N=300, H=40):
    """Moyennes economiques de quelques tables completes : doivent etre identiques avant et apres (non-regression)."""
    import eco_ter as E
    import ter_2_k64 as K
    out = []
    for noms, n, g0 in SCENARIOS:
        ech = [E.w_issue((list(noms), n, g0 + i, ("typique", "rapide"), None, E.REGLES)) for i in range(N)]
        ligne = dict(noms=noms, n=n, champs=sorted(set(len(e) for e in ech)))
        for ry in ("typique", "rapide"):
            for k in (0, 1, 6):
                m = E.moyenne(dict(n=n, ech=ech, rythme=ry), K.GR, K.PROTS[k], K.SEUILS[n], H=H, graine=1)
                ligne["%s P%d" % (ry, k)] = [repr(m[c]) for c in ("brut", "verse", "xp", "vict", "partages", "serie_max")]
        out.append(ligne)
    return out


INCIDENTS = [("duel_inactif", "Duel : un experimente contre un compte totalement inactif (X6)", ("H5s", "X6"), 2, 41000),
             ("duel_lent", "Duel : un experimente contre un joueur lent (10 % d'actions expirees)", ("H5s", "H5s~lent0.1"), 2, 42000),
             ("table3_inactif", "Table de 3 dont un compte totalement inactif (X6)", ("H5s", "H1", "X6"), 3, 43000),
             ("table4_inactif", "Table de 4 dont un compte totalement inactif (X6)", ("H5s", "H4", "H1", "X6"), 4, 44000),
             ("table4_lent", "Table de 4 dont un joueur lent (10 % d'actions expirees)", ("H5s", "H4", "H1", "H5s~lent0.1"), 4, 45000)]


def incidents(N=600, H=100):
    """Une heure de jeu (rythme typique, protection P1) a des tables ou un joueur est inactif ou lent. La meme fonction
    sert de temoin « avant » (modules de B1 ter) et de mesure « apres » (modules corriges) : memes graines."""
    import eco_ter as E
    import ter_2_k64 as K
    out = []
    for cle, lib, noms, n, g0 in INCIDENTS:
        ech = [E.w_issue((list(noms), n, g0 + i, ("typique",), None, E.REGLES)) for i in range(N)]
        m = E.moyenne(dict(n=n, ech=ech, rythme="typique"), K.GR, K.PROTS[1], K.SEUILS[n], H=H, graine=1)
        lig = dict(cle=cle, libelle=lib, noms=noms, n=n, parties=round(m["parties"], 2),
                   avec_cloture=round(sum(1 for e in ech if len(e) > 4) / float(N), 4))
        for c in ("brut", "verse", "xp", "vict", "partages", "serie_max"):
            lig[c] = [round(v, 1) for v in m[c]]
        out.append(lig)
    return out


if __name__ == "__main__":
    quoi = sys.argv[1]
    print(json.dumps({"controle": controle, "session": session, "incidents": incidents}[quoi]()))
