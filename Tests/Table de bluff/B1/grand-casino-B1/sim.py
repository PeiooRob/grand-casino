# -*- coding: utf-8 -*-
"""Lanceur B1 : donnes reproductibles, rotations en miroir, comparaisons appariees, intervalles a 95 %."""
import json
import math
import os
import random
import sys
import time
from collections import defaultdict
from multiprocessing import Pool

from bluff import Regles, donner, jouer, tirer_population, fabrique, Adaptatif

RES = os.path.join(os.path.dirname(os.path.abspath(__file__)), "resultats")


def rotations(n):
    return [[(s + k) % n for s in range(n)] for k in range(n)]


def mesurer(res, n, joueur_du_siege, acc, pref, mains_du_siege=None):
    """Ajoute les mesures d'une partie dans acc (cle -> [somme, nombre])."""
    def add(k, x, w=1.0):
        a = acc[pref + k]
        a[0] += x * w
        a[1] += w
    part = list(res["part"])
    if res["nul"]:
        part = [1.0 / n] * n   # score nul = egalite partagee (victoires + 1/2 egalites)
    for s in range(n):
        add("siege%d" % s, part[s])
        add("joueur%d" % joueur_du_siege[s], part[s])
    add("egal_avant", 1.0 if res["egal_avant"] else 0.0)
    add("egal_apres", 1.0 if res["egal_apres"] else 0.0)
    add("nul", 1.0 if res["nul"] else 0.0)
    if res["ann"]:
        add("taux_defi", res["def"] / res["ann"])
        add("taux_bluff", res["bluff"] / res["ann"])
    add("annonces", res["ann"])
    add("defis", res["def"])
    add("sup", res["sup"])
    add("exp", res["exp"])
    add("forces", res.get("forces", 0))
    pres = [s for s in range(n) if not res["exclu"][s]]
    if res["exp"]:
        add("sans_decision", sum(1.0 for s in pres if res["nb_dec"][s] == 0) / max(1, len(pres)))
    add("arret", 1.0 if res["arret"] else 0.0)
    add("modif_bonus", 1.0 if res["modif_bonus"] else 0.0)
    add("ann_eq", 1.0 if len(set(res["nb_ann"])) == 1 and res["nb_ann"][0] == 3 else 0.0)
    add("dec_eq", 1.0 if len(set(res["nb_dec"])) == 1 and res["nb_dec"][0] == 3 else 0.0)
    # avantage du detenteur des valeurs a l'honneur (mains initiales)
    hs = [h for h in res["honneurs"] if h is not None]
    if hs:
        g2 = [part[s] for s in range(n) if sum(res["orig"][s][h] for h in hs) >= 2]
        g0 = [part[s] for s in range(n) if sum(res["orig"][s][h] for h in hs) == 0]
        if g2 and g0:
            add("detenteur_adv", sum(g2) / len(g2) - sum(g0) / len(g0))
    # retournements : mene strictement apres 2 tours, puis victoire ou egalite
    t2 = res["t2"]
    if t2:
        m = max(t2)
        menes = [s for s in range(n) if t2[s] < m]
        if menes:
            add("retour", sum(1.0 for s in menes if part[s] > 0) / len(menes))
        tops = [s for s in range(n) if t2[s] == m]
        if len(tops) == 1 and m > 0:
            add("meneur_t2_gagne", part[tops[0]])
    # profil par nom
    return part


def une_donne(args):
    cfg, d = args
    out = defaultdict(lambda: [0.0, 0.0])
    graine = cfg.get("graine", 2026) * 1000003 + d
    variantes = cfg["variantes"]  # liste de (nom, regles_kw)
    n = variantes[0][1].get("n", 2)
    rngl = random.Random(graine ^ 0xABCDEF)
    lineup = [tirer_population(rngl) if x == "pop" else x for x in cfg["joueurs"]]
    rots = rotations(n) if cfg.get("miroir", True) else [list(range(n))]
    for vnom, kw in variantes:
        R = Regles(**kw)
        mains = donner(R, graine)
        pref = vnom + "|"
        for ri, rot in enumerate(rots):
            # rot[s] = joueur assis au siege s
            noms = [lineup[rot[s]] for s in range(n)]
            compl = None
            if cfg.get("complices"):
                a, b = cfg["complices"]
                compl = (rot.index(a), rot.index(b))
            partie = (d * len(rots) + ri) if cfg.get("partie_var", True) else 0
            res = jouer(R, mains, noms, graine * 37 + ri, partie=partie, premier=cfg.get("premier", 0), complices=compl)
            part = mesurer(res, n, rot, out, pref)
            for s in range(n):
                a = out[pref + "profil_" + noms[s]]
                a[0] += part[s]
                a[1] += 1
        # poids de la main : mains tournees entre sieges, joueurs identiques (rotation 0 contre rotation 1)
        if cfg.get("poids_main"):
            gagn = []
            for k in range(2):
                m2 = [mains[(s + k) % n] for s in range(n)]
                res = jouer(R, m2, [lineup[0]] * n, graine * 53 + k, partie=0)
                g = res["gagnants"]
                gagn.append((g[0] + k) % n if len(g) == 1 else None)  # indice de la MAIN gagnante
            if gagn[0] is not None and gagn[1] is not None:
                a = out[pref + "meme_main"]
                a[0] += 1.0 if gagn[0] == gagn[1] else 0.0
                a[1] += 1
        # revanche a mains echangees (duel) : vainqueur sur la somme des deux parties
        if cfg.get("mains_echangees") and n == 2:
            tot = [0, 0]
            dem = [0, 0]
            for k in range(2):
                m2 = [mains[(s + k) % 2] for s in range(2)]
                res = jouer(R, m2, [lineup[0], lineup[1]], graine * 71 + k, partie=k)
                for s in range(2):
                    tot[s] += res["tot"][s]
                    dem[s] += res["dem"][s]
            if tot[0] != tot[1]:
                w = [1.0, 0.0] if tot[0] > tot[1] else [0.0, 1.0]
            elif dem[0] != dem[1]:
                w = [1.0, 0.0] if dem[0] > dem[1] else [0.0, 1.0]
            else:
                w = [0.5, 0.5]
            a = out[pref + "serie2_joueur0"]
            a[0] += w[0]
            a[1] += 1
            a = out[pref + "serie2_egal"]
            a[0] += 1.0 if w[0] == 0.5 else 0.0
            a[1] += 1
    # valeurs moyennes par donne
    return {k: (v[0] / v[1]) for k, v in out.items() if v[1] > 0}


def serie_adaptative(args):
    """H6 (siege 0) contre un profil (siege 1) en series de 5 parties : memoire conservee, premier annonceur alterne."""
    cfg, d = args
    graine = cfg.get("graine", 2026) * 1000003 + d
    R = Regles(**cfg["variantes"][0][1])
    h6 = Adaptatif()
    adv = cfg["joueurs"][1]
    s = 0.0
    for k in range(5):
        mains = donner(R, graine * 11 + k)
        res = jouer(R, mains, None, graine * 13 + k, partie=k, premier=k % 2, agents=[h6, fabrique(adv)])
        s += res["part"][0]
        h6.observer(res["hist"], 0)
    return {"H6_serie5": s / 5}


def ic(valeurs):
    v = [x for x in valeurs if x == x]
    N = len(v)
    if N < 2:
        return (float("nan"), float("nan"), N)
    m = sum(v) / N
    var = sum((x - m) ** 2 for x in v) / (N - 1)
    return (m, 1.96 * math.sqrt(var / N), N)


def lancer(nom, cfg, N, depart=0, fonction=une_donne, processus=8):
    t0 = time.time()
    taches = [(cfg, d) for d in range(depart, depart + N)]
    with Pool(processus) as pool:
        recs = pool.map(fonction, taches, chunksize=max(1, N // (processus * 8)))
    cles = sorted(set(k for r in recs for k in r))
    resume = {}
    for k in cles:
        m, h, n_ = ic([r.get(k, float("nan")) for r in recs])
        resume[k] = {"moy": m, "ic95": h, "N": n_}
    # differences appariees demandees : (cle_a, cle_b)
    for (ka, kb) in cfg.get("diffs", []):
        vals = [r[ka] - r[kb] for r in recs if ka in r and kb in r]
        m, h, n_ = ic(vals)
        resume["DIFF " + ka + " - " + kb] = {"moy": m, "ic95": h, "N": n_}
    resume["_duree_s"] = round(time.time() - t0, 1)
    resume["_N_donnes"] = N
    resume["_cfg"] = {k: v for k, v in cfg.items()}
    with open(os.path.join(RES, nom + ".json"), "w", encoding="utf-8") as f:
        json.dump(resume, f, ensure_ascii=False, indent=1, default=str)
    return resume


def afficher(nom, resume, filtre=None):
    print("==", nom, "(%s donnes, %s s)" % (resume["_N_donnes"], resume["_duree_s"]))
    for k, v in resume.items():
        if k.startswith("_"):
            continue
        if filtre and not any(f in k for f in filtre):
            continue
        print("  %-46s %8.2f %%  ±%.2f  (N=%d)" % (k, 100 * v["moy"], 100 * v["ic95"], v["N"]) if v["moy"] == v["moy"] and abs(v["moy"]) <= 1.5 and "annonces" not in k and "defis" not in k and "sup" not in k and k.split("|")[-1] != "exp"
              else "  %-46s %8.3f    ±%.3f  (N=%d)" % (k, v["moy"], v["ic95"], v["N"]))
