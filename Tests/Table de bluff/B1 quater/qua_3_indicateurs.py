# -*- coding: utf-8 -*-
"""B1 quater - Phase 3 : fiabilite des indicateurs.

La « part moyenne de victoire » de B1 / B1 bis / B1 ter additionne quatre choses differentes : les victoires
individuelles, les premieres places partagees (comptees pour leur fraction), les scores nuls (comptes 1/n pour chaque
siege, meme exclu) et les arrets anticipes. Ce script la conserve telle quelle et presente a cote ses composantes.

Methode : aucune campagne n'est relancee. Pour une SELECTION de fichiers de resultats de B1 ter, on rejoue exactement
les memes parties (meme configuration, memes graines, lues dans le fichier) avec un compteur detaille, et on verifie
que la part moyenne recalculee est egale a la valeur enregistree. Les series H6 / H6r sont lues « a profil constant » :
premiere partie, puis parties 6 a 10, pour le MEME profil.

Les indicateurs et les seuils du protocole ne changent pas. Usage : python qua_3_indicateurs.py [processus]"""
import json
import os
import random
import sys
import time
from collections import defaultdict
from multiprocessing import Pool

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
from bluff import Regles, donner, jouer, fabrique, Adaptatif, tirer_population  # noqa: E402
from bis_sim import parts, ic  # noqa: E402
from cloture import cloturer  # noqa: E402

import chemins  # noqa: E402  (resultats de B1 ter : copie locale ou ../B1 ter/resultats/)
TER = chemins.RESULTATS_TER
COLONNES = ("victoire", "partage", "nul", "defaite", "exclusion", "forfait", "neutre", "autre")
STATUT = {"victoire": "victoire", "partage": "partage", "nul": "nul", "defaite": "defaite", "exclu": "exclusion",
          "victoire_forfait": "forfait", "restant_neutre": "neutre"}

# (dossier, fichier, libelle, variante ou None)
SERIES = [
    ("campagne", "t_x_H5_2_H1", "H5 (expert de reference, sans memoire) contre H1, duel"),
    ("campagne", "t_x_H5s_2_H1", "H5s (expert prudent, sans memoire) contre H1, duel"),
    ("campagne", "t_x_H5_2_H0", "H5 contre H0 (joueur au hasard), duel"),
    ("campagne", "t_x_H5s_3_H1", "H5s contre deux H1, 3 joueurs"),
    ("campagne", "t_x_H5s_4_H1", "H5s contre trois H1, 4 joueurs"),
    ("reflexion", "r_ser_H6_2_H1", "H6 (apprend entre les parties) contre H1, duel"),
    ("reflexion", "r_ser_H6r_2_H1", "H6r (observe aussi pendant la partie) contre H1, duel"),
    ("reflexion", "r_ser_H6_3_H1", "H6 contre deux H1, 3 joueurs"),
    ("reflexion", "r_ser_H6r_3_H1", "H6r contre deux H1, 3 joueurs"),
    ("reflexion", "r_ser_H6_4_H1", "H6 contre trois H1, 4 joueurs"),
    ("reflexion", "r_ser_H6r_4_H1", "H6r contre trois H1, 4 joueurs"),
]
PARTIES = [
    ("campagne", "t_mat_H5_P1", "P1 (toujours vrai, toujours croire) contre H5, duel", "A", "P1"),
    ("campagne", "t_mat_H5_P2", "P2 (toujours vrai, toujours defier) contre H5, duel", "A", "P2"),
    ("campagne", "t_mat_H0_H5", "H0 (au hasard) contre H5, duel", "A", "H0"),
    ("campagne", "t_cx_X6_2", "X6 (totalement inactif), duel", None, "X6"),
    ("campagne", "t_cx_X6_3", "X6 (totalement inactif), 3 joueurs", None, "X6"),
    ("campagne", "t_cx_X6_4", "X6 (totalement inactif), 4 joueurs", None, "X6"),
    ("campagne", "t_cx_X1_2", "X1 (laisse expirer 2 decisions), duel", None, "X1"),
    ("campagne", "t_cx_lent_0.1_2", "joueur lent (10 % d'actions expirees), duel", None, None),
    ("campagne", "t_cx_lent_0.1_4", "joueur lent (10 % d'actions expirees), 4 joueurs", None, None),
    ("campagne", "t_cx_instable_0.1_2", "connexion instable (10 % d'actions manquees), duel", None, None),
    ("campagne", "t_cx_instable_0.1_4", "connexion instable (10 % d'actions manquees), 4 joueurs", None, None),
]


def categorie(res, cl, s):
    return STATUT.get(cl["statut"][s], "autre")


def w_serie(args):
    """Meme deroulement que bis_sim.w_serie (memes graines), avec le detail des issues du joueur suivi."""
    cfg, d = args
    graine = cfg.get("graine", 2026) * 1000003 + d
    rngl = random.Random(graine ^ 0x5E51E)
    kw = cfg["regles"]
    n = kw["n"]
    K = cfg.get("K", 10)
    R = Regles(**kw)
    base = [tirer_population(rngl, cfg.get("population")) if x == "pop" else x for x in cfg["joueurs"]]
    dec = d % n
    noms = [base[(s - dec) % n] for s in range(n)]
    agents = [fabrique(x) for x in noms]
    suivi = dec
    out = {}
    for k in range(K):
        mains = donner(R, graine * 11 + k)
        res = jouer(R, mains, None, graine * 13 + k, partie=k, premier=k % n, agents=agents)
        pt = parts(res, n)
        cl = cloturer(res)
        for i, ag in enumerate(agents):
            if isinstance(ag, Adaptatif):
                ag.observer(res["hist"], i)
        out[k] = (pt[suivi], categorie(res, cl, suivi), res["k67"])
    return out


def w_partie(args):
    """Meme deroulement que bis_sim.w_partie (memes graines, donnes en miroir), avec le detail par profil."""
    cfg, d, vsel = args
    out = defaultdict(lambda: defaultdict(float))
    graine = cfg.get("graine", 2026) * 1000003 + d
    rngl = random.Random(graine ^ 0xABCDEF)
    pop = cfg.get("population")
    variantes = cfg["variantes"]
    n = variantes[0][1]["n"]
    lineup = [tirer_population(rngl, pop) if x == "pop" else x for x in cfg["joueurs"]]
    rots = [[(s + k) % n for s in range(n)] for k in range(n)] if cfg.get("miroir", True) else [list(range(n))]
    for vnom, kw in variantes:
        if vsel is not None and vnom != vsel:
            continue
        R = Regles(**kw)
        mains = donner(R, graine)
        for ri, rot in enumerate(rots):
            noms = [lineup[rot[s]] for s in range(n)]
            compl = None
            if cfg.get("complices"):
                a, b = cfg["complices"]
                compl = (rot.index(a), rot.index(b))
            prem = cfg.get("premier", "rot")
            premier = (d + ri) % n if prem == "rot" else int(prem)
            pa = cfg.get("partie", "d")
            partie = (d * len(rots) + ri) if pa == "d" else int(pa)
            res = jouer(R, mains, noms, graine * 37 + ri, partie=partie, premier=premier, complices=compl)
            pt = parts(res, n)
            cl = cloturer(res)
            for s in range(n):
                o = out[vnom + "|" + noms[s]]
                o["n"] += 1
                o["part"] += pt[s]
                o[categorie(res, cl, s)] += 1
    # meme agregation que bis_sim : une moyenne par donne, puis la moyenne des donnes
    return {k: {c: v[c] / v["n"] for c in v if c != "n"} for k, v in out.items()}


def charger(dossier, nom):
    with open(os.path.join(TER, dossier, nom + ".json"), encoding="utf-8") as f:
        return json.load(f)


def pct(x, dec=1):
    return ("%." + str(dec) + "f") % (100.0 * x)


def etude_series(pool):
    lignes = []
    for dossier, nom, lib in SERIES:
        ref = charger(dossier, nom)
        cfg, N, dep = ref["_cfg"], ref["_N"], ref["_depart"]
        K = cfg.get("K", 10)
        recs = pool.map(w_serie, [(cfg, d) for d in range(dep, dep + N)], chunksize=64)
        blocs = {"partie 1": [0], "parties 1 a 5": list(range(5)), "parties 6 a 10": list(range(5, 10))}
        ligne = dict(fichier=nom, libelle=lib, N=N, K=K, n=cfg["regles"]["n"], blocs={})
        for b, ks in blocs.items():
            m, h, _ = ic([sum(r[k][0] for k in ks) / len(ks) for r in recs])
            comp = {c: sum(1.0 for r in recs for k in ks if r[k][1] == c) / (len(recs) * len(ks)) for c in COLONNES}
            ligne["blocs"][b] = dict(part=m, ic95=h, **comp)
        # controle : la part recalculee est celle du fichier de B1 ter
        attendu = {"partie 1": ref["g01"]["moy"], "parties 1 a 5": ref["moy_1_5"]["moy"],
                   "parties 6 a 10": (sum(ref["g%02d" % (k + 1)]["moy"] for k in range(5, 10)) / 5.0)}
        ligne["ecart_max"] = max(abs(ligne["blocs"][b]["part"] - attendu[b]) for b in blocs)
        ligne["k67"] = sum(1 for r in recs for k in r if r[k][2])
        lignes.append(ligne)
        for b in blocs:
            x = ligne["blocs"][b]
            print("%-58s %-15s part %5s ± %-4s | seule %5s  partagee %5s  nul %5s  defaite %5s  exclu %4s  forfait %4s" % (
                lib if b == "partie 1" else "", b, pct(x["part"]), pct(x["ic95"]), pct(x["victoire"]), pct(x["partage"]), pct(x["nul"]),
                pct(x["defaite"]), pct(x["exclusion"]), pct(x["forfait"])), flush=True)
        print("%-58s controle : ecart maximal avec le fichier de B1 ter %.2e" % ("", ligne["ecart_max"]), flush=True)
    return lignes


def etude_parties(pool):
    lignes = []
    for dossier, nom, lib, vsel, focal in PARTIES:
        ref = charger(dossier, nom)
        cfg, N, dep = ref["_cfg"], ref["_N"], ref["_depart"]
        if vsel is None:
            vsel = cfg["variantes"][0][0]
        recs = pool.map(w_partie, [(cfg, d, vsel) for d in range(dep, dep + N)], chunksize=64)
        profils = sorted(set(k for r in recs for k in r))
        if focal is None:
            focal = cfg["joueurs"][0]
        ligne = dict(fichier=nom, libelle=lib, N=N, n=cfg["variantes"][0][1]["n"], variante=vsel, focal=focal, profils={})
        for cle in profils:
            vals = [r[cle] for r in recs if cle in r]
            m, h, _ = ic([v["part"] for v in vals])
            comp = {c: sum(v.get(c, 0.0) for v in vals) / len(vals) for c in COLONNES}
            ligne["profils"][cle.split("|", 1)[1]] = dict(part=m, ic95=h, donnes=len(vals), **comp)
        cle_ref = "%s|profil_%s" % (vsel, focal)
        ligne["ecart"] = abs(ligne["profils"][focal]["part"] - ref[cle_ref]["moy"]) if cle_ref in ref else None
        lignes.append(ligne)
        montres = [focal] + [p for p in ligne["profils"] if p != focal and len(ligne["profils"]) <= 3]
        for p in montres:
            x = ligne["profils"][p]
            print("%-58s %-18s part %5s ± %-4s | seule %5s  partagee %5s  nul %5s  defaite %5s  exclu %5s  forfait %4s  neutre %5s" % (
                lib if p == focal else "", p, pct(x["part"]), pct(x["ic95"]), pct(x["victoire"]), pct(x["partage"]), pct(x["nul"]),
                pct(x["defaite"]), pct(x["exclusion"]), pct(x["forfait"]), pct(x["neutre"])), flush=True)
        print("%-58s controle : ecart avec le fichier de B1 ter %s" % ("", "%.2e" % ligne["ecart"] if ligne["ecart"] is not None else "(cle absente)"), flush=True)
    return lignes


def profil_constant():
    """Lecture des fichiers de B1 ter, sans aucun calcul : premiere partie et parties 6 a 10 du MEME profil."""
    out = []
    print("== Progression a profil constant (valeurs de B1 ter relues, part moyenne en %)")
    for prof in ("H6", "H6i", "H6r"):
        for n in (2, 3, 4):
            for adv in ("H1", "H0", "H5s", "pop"):
                try:
                    r = charger("reflexion", "r_ser_%s_%d_%s" % (prof, n, adv))
                except OSError:
                    continue
                g1 = r["g01"]
                m610 = sum(r["g%02d" % k]["moy"] for k in range(6, 11)) / 5.0
                out.append(dict(profil=prof, n=n, adversaire=adv, partie1=g1["moy"], ic1=g1["ic95"], parties_1_5=r["moy_1_5"]["moy"],
                                parties_6_10=m610, ic_6_10=r["moy_6_10"]["ic95"] if "moy_6_10" in r else None, N=r["_N"]))
                print("   %-4s %dj contre %-4s : partie 1 %5s ± %-4s -> parties 6 a 10 %5s" % (prof, n, adv, pct(g1["moy"]), pct(g1["ic95"]), pct(m610)))
    return out


if __name__ == "__main__":
    proc = int(sys.argv[1]) if len(sys.argv) > 1 else 8
    t0 = time.time()
    constant = profil_constant()
    with Pool(proc) as pool:
        print("== Series de 10 revanches rejouees avec le detail des issues (joueur suivi ; % des parties)")
        series = etude_series(pool)
        print("== Parties isolees rejouees avec le detail des issues (% des parties du profil)")
        isolees = etude_parties(pool)
    os.makedirs(os.path.join(ICI, "resultats"), exist_ok=True)
    with open(os.path.join(ICI, "resultats", "indicateurs_qua.json"), "w", encoding="utf-8") as f:
        json.dump(dict(profil_constant=constant, series=series, parties=isolees, colonnes=COLONNES), f, ensure_ascii=False, indent=1)
    ecarts = [x["ecart_max"] for x in series] + [x["ecart"] for x in isolees if x["ecart"] is not None]
    print("== Controle global : %d fichiers rejoues ; ecart maximal de part moyenne avec B1 ter : %.2e ; %.0f s" % (
        len(series) + len(isolees), max(ecarts), time.time() - t0))
