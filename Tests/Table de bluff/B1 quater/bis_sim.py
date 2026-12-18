# -*- coding: utf-8 -*-
"""B1 bis : lanceur des simulations ciblees (series de revanches, equite d'une partie isolee, mort subite,
duree par phases avec percentiles, categories de mains, autres populations).
Python 3.9, bibliotheque standard seulement. Resultats ecrits dans resultats_bis/."""
import json
import math
import os
import random
import time
from collections import defaultdict
from multiprocessing import Pool

from bluff import Regles, donner, jouer, tirer_population, fabrique, Adaptatif, NV

RES = os.path.join(os.path.dirname(os.path.abspath(__file__)), "resultats")  # B1 ter : dossier de resultats distinct
os.makedirs(RES, exist_ok=True)

# ------------------------------------------------------------------ modele de duree par phases (HYPOTHESES)
PHASES = {"intro": 6, "fin_tour": 2, "revel": 6, "croire": 2, "defi": 4,
          "ms_intro": 5, "ms_revel_tour": 3, "ms_final": 3, "absent": 20, "max_annonce": 15, "max_decision": 10}
# mediane annonce (s), mediane decision (s), dispersion log-normale
RYTHMES = {"typique": (6.0, 4.0, 0.6), "rapide": (2.5, 2.0, 0.5), "lent": (9.0, 6.0, 0.5), "abus": (0.8, 0.8, 0.1)}


def t_action(rng, med, sigma, cap):
    return min(cap, rng.lognormvariate(math.log(med), sigma))


def duree_partie(res, rythme, rng):
    ma, md, sg = RYTHMES[rythme]
    P = PHASES
    t = P["intro"] + P["revel"] + 3 * P["fin_tour"]
    faites = res["ann"]
    for _ in range(faites):
        t += t_action(rng, ma, sg, P["max_annonce"])
    t += res.get("exp_ann", 0) * P["max_annonce"] + res.get("abs_ann", 0) * P["absent"]
    dec_normales = faites - res.get("exp_dec", 0) - res.get("abs_dec", 0)
    for _ in range(max(0, dec_normales)):
        t += t_action(rng, md, sg, P["max_decision"])
    t += res.get("exp_dec", 0) * P["max_decision"] + res.get("abs_dec", 0) * P["absent"]
    t += res["def"] * P["defi"] + (faites - res["def"]) * P["croire"]
    if res.get("ms_tours", 0):
        t += P["ms_intro"] + res["ms_tours"] * P["ms_revel_tour"] + P["ms_final"]
    return t


def categorie_main(orig):
    m = max(orig)
    paires = sum(1 for c in orig if c == 2)
    if m >= 3:
        return "brelan+"
    if paires >= 2:
        return "deux_paires"
    if paires == 1:
        return "une_paire"
    return "cinq_valeurs"


def parts(res, n):
    if res["nul"]:
        return [1.0 / n] * n
    return list(res["part"])


# ------------------------------------------------------------------ une donne (parties en miroir ou non)
def w_partie(args):
    cfg, d = args
    out = defaultdict(lambda: [0.0, 0.0])
    durees = defaultdict(list)

    def add(k, x, w=1.0):
        a = out[k]
        a[0] += x * w
        a[1] += w

    graine = cfg.get("graine", 2026) * 1000003 + d
    rngl = random.Random(graine ^ 0xABCDEF)
    rngd = random.Random(graine ^ 0xD00D)
    pop = cfg.get("population")
    variantes = cfg["variantes"]
    n = variantes[0][1]["n"]
    lineup = [tirer_population(rngl, pop) if x == "pop" else x for x in cfg["joueurs"]]
    rots = [[(s + k) % n for s in range(n)] for k in range(n)] if cfg.get("miroir", True) else [list(range(n))]
    for vnom, kw in variantes:
        R = Regles(**kw)
        mains = donner(R, graine)
        pref = vnom + "|"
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
            for s in range(n):
                add(pref + "siege%d" % s, pt[s])
                add(pref + "pos%d" % ((s - premier) % n), pt[s])   # position relative au premier annonceur de la partie
                add(pref + "joueur%d" % rot[s], pt[s])
                add(pref + "profil_" + noms[s], pt[s])
                if cfg.get("focal") is not None:  # part de chaque profil selon sa position, connaissant la position du joueur suivi
                    pf = (rot.index(cfg["focal"]) - premier) % n
                    add(pref + "pp_%s_%d_%d" % (noms[s], (s - premier) % n, pf), pt[s])
                if cfg.get("mains"):
                    add(pref + "main_" + categorie_main(res["orig"][s]), pt[s])
            add(pref + "egal_apres", 1.0 if res["egal_apres"] else 0.0)
            add(pref + "egal_avant", 1.0 if res["egal_avant"] else 0.0)
            add(pref + "nul", 1.0 if res["nul"] else 0.0)
            add(pref + "ms_jouee", 1.0 if res.get("ms_tours", 0) else 0.0)
            add(pref + "ms_tours", res.get("ms_tours", 0))
            add(pref + "ms2", 1.0 if res.get("ms_tours", 0) >= 2 else 0.0)
            add(pref + "ms_partage", 1.0 if res.get("ms_partage") else 0.0)
            add(pref + "sup", res["sup"])
            add(pref + "annonces", res["ann"])
            if res["ann"]:
                add(pref + "taux_defi", res["def"] / res["ann"])
                add(pref + "taux_bluff", res["bluff"] / res["ann"])
            add(pref + "exclusion", 1.0 if any(res["exclu"]) else 0.0)
            add(pref + "arret", 1.0 if res["arret"] else 0.0)
            add(pref + "jokers", res.get("jokers", 0))
            add(pref + "exp", res["exp"])
            add(pref + "abs", res.get("abs_ann", 0) + res.get("abs_dec", 0))
            for s in range(n):
                if "~" in noms[s]:
                    add(pref + "exclu_perturbe", 1.0 if res["exclu"][s] else 0.0)
            t2 = res["t2"]
            if t2:
                m = max(t2)
                menes = [s for s in range(n) if t2[s] < m]
                if menes:
                    add(pref + "retour", sum(1.0 for s in menes if pt[s] > 0) / len(menes))
            if cfg.get("durees"):
                for ry in cfg["durees"]:
                    durees[pref + ry].append(round(duree_partie(res, ry, rngd), 2))
    r = {k: (v[0] / v[1]) for k, v in out.items() if v[1] > 0}
    if durees:
        r["_durees"] = dict(durees)
    return r


# ------------------------------------------------------------------ series de revanches (agents persistants)
def w_serie(args):
    cfg, d = args
    graine = cfg.get("graine", 2026) * 1000003 + d
    rngl = random.Random(graine ^ 0x5E51E)
    kw = cfg["regles"]
    n = kw["n"]
    K = cfg.get("K", 10)
    R = Regles(**kw)
    base = [tirer_population(rngl, cfg.get("population")) if x == "pop" else x for x in cfg["joueurs"]]
    dec = d % n  # siege de la personne suivie (indice 0 de la liste) : tourne d'une serie a l'autre
    noms = [base[(s - dec) % n] for s in range(n)]
    agents = [fabrique(x) for x in noms]
    compl = None
    if cfg.get("complices"):
        a, b = cfg["complices"]
        compl = ((a + dec) % n, (b + dec) % n)
    suivi = dec  # siege du joueur 0 de la liste
    out = {}
    tot = 0.0
    for k in range(K):
        mains = donner(R, graine * 11 + k)
        premier = k % n  # siege de depart tourne d'une partie a l'autre
        res = jouer(R, mains, None, graine * 13 + k, partie=k, premier=premier, agents=agents, complices=compl)
        pt = parts(res, n)
        for i, ag in enumerate(agents):
            if isinstance(ag, Adaptatif):
                ag.observer(res["hist"], i)
        out["g%02d" % (k + 1)] = pt[suivi]
        tot += pt[suivi]
        if k == 4:
            out["moy_1_5"] = tot / 5
    out["moy"] = tot / K
    out["moy_6_%d" % K] = (tot - out.get("moy_1_5", 0) * 5) / (K - 5) if K > 5 else float("nan")
    return out


# ------------------------------------------------------------------ agregation
def ic(valeurs):
    v = [x for x in valeurs if x == x]
    N = len(v)
    if N < 2:
        return (float("nan"), float("nan"), N)
    m = sum(v) / N
    var = sum((x - m) ** 2 for x in v) / (N - 1)
    return (m, 1.96 * math.sqrt(var / N), N)


def pctl(xs, p):
    xs = sorted(xs)
    if not xs:
        return float("nan")
    k = (len(xs) - 1) * p
    f = math.floor(k)
    c = min(f + 1, len(xs) - 1)
    return xs[f] + (xs[c] - xs[f]) * (k - f)


def lancer(nom, cfg, N, fonction=w_partie, depart=0, processus=8):
    t0 = time.time()
    taches = [(cfg, d) for d in range(depart, depart + N)]
    with Pool(processus) as pool:
        recs = pool.map(fonction, taches, chunksize=max(1, N // (processus * 8)))
    cles = sorted(set(k for r in recs for k in r if not k.startswith("_")))
    resume = {}
    for k in cles:
        m, h, n_ = ic([r.get(k, float("nan")) for r in recs])
        resume[k] = {"moy": m, "ic95": h, "N": n_}
    for (ka, kb) in cfg.get("diffs", []):
        vals = [r[ka] - r[kb] for r in recs if ka in r and kb in r]
        m, h, n_ = ic(vals)
        resume["DIFF " + ka + " - " + kb] = {"moy": m, "ic95": h, "N": n_}
    dur = defaultdict(list)
    for r in recs:
        for k, xs in r.get("_durees", {}).items():
            dur[k].extend(xs)
    for k, xs in dur.items():
        m, h, n_ = ic(xs)
        resume["DUREE " + k] = {"moy": m, "ic95": h, "N": n_, "mediane": pctl(xs, .5), "p90": pctl(xs, .9), "p95": pctl(xs, .95),
                                "p99": pctl(xs, .99), "max": max(xs)}
    resume["_duree_s"] = round(time.time() - t0, 1)
    resume["_N"] = N
    resume["_depart"] = depart
    resume["_cfg"] = cfg
    with open(os.path.join(RES, nom + ".json"), "w", encoding="utf-8") as f:
        json.dump(resume, f, ensure_ascii=False, indent=1, default=str)
    return resume


def charger(nom):
    with open(os.path.join(RES, nom + ".json"), encoding="utf-8") as f:
        return json.load(f)


def v(nom, cle):
    return charger(nom).get(cle)


def pc(nom, cle, dec=1, facteur=100):
    x = v(nom, cle)
    if not x or x["moy"] != x["moy"]:
        return "—"
    return ("%." + str(dec) + "f ± %." + str(dec) + "f") % (facteur * x["moy"], facteur * x["ic95"])
