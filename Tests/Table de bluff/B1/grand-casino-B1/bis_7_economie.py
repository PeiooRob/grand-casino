# -*- coding: utf-8 -*-
"""B1 bis - 7. Economie : grilles 150/340/600 (preference) et 120/300/600, durees avec mort subite,
protections contre les parties eclair (A, B, C, D) et contre les comptes complices (O1 a O5), 7 scenarios + joueurs rapides.
Modele horaire par Monte-Carlo : chaque partie a une duree tiree du modele par phases et une issue tiree des simulations.
Hors rendement : XP de participation (bareme 4 tranches). Rendement Economie V2 applique au brut de l'heure, plafond 9 000."""
import json
import math
import os
import random
import sys
from collections import defaultdict
from multiprocessing import Pool

from bluff import Regles, donner, jouer
from bis_sim import duree_partie, pctl, RES

GRILLES = {"150/340/600": {2: 150, 3: 340, 4: 600}, "120/300/600": {2: 120, 3: 300, 4: 600}}
REGLES = dict(decideur="tournant", premier="tours", expiration="croire", ms="B")
ENTRE = 10  # s entre deux parties
XP_PAR_CREDIT = 0.2


def verse_cumule(brut):
    t = 0.0
    for de, a, taux in ((0, 6000, 1), (6000, 10000, .5), (10000, 15000, .25), (15000, 1e18, .1)):
        if brut > de:
            t += (min(brut, a) - de) * taux
    return min(t, 9000.0)


def bareme_xp(k):  # XP de participation de la k-ieme partie de l'heure (1-indexee)
    return 25 if k <= 8 else 12 if k <= 14 else 5 if k <= 20 else 0


# ------------------------------------------------------------------ issues et durees simulees
def w_issues(args):
    noms, n, graine, rythmes, complices = args
    R = Regles(n=n, **REGLES)
    rng = random.Random(graine ^ 0x77)
    res = jouer(R, donner(R, graine), noms, graine * 7, partie=graine, premier=graine % n, complices=complices)
    g = res["gagnants"]
    issue = "nul" if res["nul"] else ("seul" if len(g) == 1 else "partage")
    return (issue, tuple(g), {ry: duree_partie(res, ry, rng) for ry in rythmes})


def echantillon(noms, n, N, rythmes=("typique", "rapide", "lent"), complices=None, graine0=0):
    with Pool(8) as p:
        return p.map(w_issues, [(noms, n, graine0 + i, rythmes, complices) for i in range(N)])


# ------------------------------------------------------------------ protections
def mult_rythme(prot, d, hist_rapides, seuil, h=1.0):
    """hist_rapides = nombre de parties 'anormalement rapides' deja jouees dans les 60 dernieres minutes (avant celle-ci)."""
    if prot == "aucune":
        return 1.0
    if prot == "A":
        return min(1.0, d / seuil)
    if prot == "B":
        return min(1.0, (d + ENTRE) / (seuil + ENTRE)) * h
    rap = d < seuil
    m = 1.0
    if rap:
        k = hist_rapides + 1
        m = 1.0 if k <= 3 else (0.5 if k <= 6 else 0.25)
    if prot == "D":  # combinaison : rendement decroissant (C) x recompense progressive (B)
        m *= min(1.0, (d + ENTRE) / (seuil + ENTRE)) * h
    return m


def mult_collusion(prot, gagnant, battus, etat, n):
    """etat : victoires[(g, o)], cumul[(g, o)], adversaires distincts, dernieres issues par composition."""
    if prot == "aucune" or not battus:
        return 1.0
    if prot == "O1":
        k = max(etat["vict"][(gagnant, o)] for o in battus) + 1
        return 1.0 if k <= 3 else (0.5 if k <= 6 else 0.25)
    if prot == "O2":
        ms = []
        for o in battus:
            c = etat["cumul"][(gagnant, o)]
            ms.append(1.0 if c < 1000 else (0.5 if c < 2000 else 0.25))
        return sum(ms) / len(ms)
    if prot == "O3":
        k = len(etat["distincts"][gagnant] | set(battus))
        return 0.6 if k <= 1 else (0.8 if k == 2 else 1.0)
    if prot in ("O4", "R"):
        ms = []
        for o in battus:
            sens_unique = etat["vict"][(gagnant, o)] >= 4 and etat["vict"][(o, gagnant)] == 0
            ms.append(0.25 if sens_unique else 1.0)
        return sum(ms) / len(ms)
    if prot == "O5":
        comp = etat["compo"]
        dern = etat["table"][comp][-4:]
        if len(dern) >= 4 and all(x == gagnant for x in dern):
            return 0.25
        return 1.0
    return 1.0


# ------------------------------------------------------------------ une heure de jeu
def heure(scenario, grille, prot_r, prot_c, rng, seuil):
    """Simule 60 min. Comptes 0..n-1 assis a la table. Renvoie par compte : brut, verse, xp, victoires, victoires a plein tarif, serie perso max, progressions de serie globale."""
    n = scenario["n"]
    G = GRILLES[grille][n]
    t = 0.0
    brut = [0.0] * n
    nparties = 0
    xp_part = [0.0] * n
    vict = [0] * n
    vict_plein = [0] * n
    serie = [0] * n
    serie_max = [0] * n
    glob = [0] * n
    contributeurs = [set() for _ in range(n)]
    etat = {"vict": defaultdict(int), "cumul": defaultdict(float), "distincts": defaultdict(set), "table": defaultdict(list), "compo": tuple(range(n))}
    rapides = []  # instants des parties anormalement rapides
    ech = scenario["ech"]
    while True:
        issue, gag, dur = ech[rng.randrange(len(ech))]
        d = dur[scenario["rythme"]]
        if scenario.get("attente"):
            d = max(d, scenario["attente"])
        if t + d > 3600:
            break
        t += d
        nparties += 1
        for i in range(n):
            xp_part[i] += bareme_xp(nparties)
        gag = [scenario["map"][x] for x in gag] if scenario.get("map") else list(gag)
        rapides = [x for x in rapides if x > t - 3600]
        h = scenario.get("h", 1.0)
        m_r = mult_rythme(prot_r, d, len(rapides), seuil, h)
        if d < seuil:
            rapides.append(t)
        if issue == "seul":
            w = gag[0]
            battus = [o for o in range(n) if o != w]
            m_c = mult_collusion(prot_c, w, battus, etat, n)
            gain = G * m_r * m_c
            brut[w] += gain
            vict[w] += 1
            if m_r * m_c >= 1.0:
                vict_plein[w] += 1
            serie[w] += 1
            serie_max[w] = max(serie_max[w], serie[w])
            if any(o not in contributeurs[w] for o in battus):
                glob[w] += 1
                contributeurs[w] |= set(battus)
            for o in battus:
                serie[o] = 0
                etat["vict"][(w, o)] += 1
                etat["cumul"][(w, o)] += G / len(battus)
            etat["distincts"][w] |= set(battus)
            etat["table"][etat["compo"]].append(w)
        elif issue == "partage":
            part = math.floor(G / len(gag))
            for w in gag:
                brut[w] += part * m_r
            for o in range(n):
                if o not in gag:
                    serie[o] = 0
            etat["table"][etat["compo"]].append(-1)
        else:
            etat["table"][etat["compo"]].append(-1)
        t += ENTRE
    verse = [verse_cumule(b) for b in brut]
    xp = [xp_part[i] + XP_PAR_CREDIT * verse[i] for i in range(n)]
    return {"brut": brut, "verse": verse, "xp": xp, "vict": vict, "vict_plein": vict_plein, "serie_max": serie_max, "glob": glob, "parties": nparties}


def moyenne_heures(scenario, grille, prot_r, prot_c, seuil, H=300, graine=1):
    rng = random.Random(graine)
    acc = defaultdict(lambda: [0.0] * scenario["n"])
    parties = 0
    for _ in range(H):
        r = heure(scenario, grille, prot_r, prot_c, rng, seuil)
        parties += r["parties"]
        for k in ("brut", "verse", "xp", "vict", "vict_plein", "serie_max", "glob"):
            for i in range(scenario["n"]):
                acc[k][i] += r[k][i] / H
    acc = dict(acc)
    acc["parties"] = parties / H
    return acc


# ------------------------------------------------------------------ programme
if __name__ == "__main__":
    N = int(sys.argv[1]) if len(sys.argv) > 1 else 6000
    out = {}
    print("== Durees avec mort subite (variante B), modele par phases, %d parties par configuration" % N)
    durees = {}
    for n in (2, 3, 4):
        ech = echantillon(["H2", "H4", "H5s", "H1"][:n], n, N, graine0=50000 * n)
        durees[n] = ech
        for ry in ("typique", "rapide", "lent"):
            xs = [e[2][ry] for e in ech]
            print("   %dj %-8s moy %5.0f s | mediane %5.0f | p5 %5.0f | p90 %5.0f | p95 %5.0f" % (n, ry, sum(xs) / len(xs), pctl(xs, .5), pctl(xs, .05), pctl(xs, .9), pctl(xs, .95)))
            out["duree_%d_%s" % (n, ry)] = {"moy": sum(xs) / len(xs), "med": pctl(xs, .5), "p5": pctl(xs, .05), "p90": pctl(xs, .9), "p95": pctl(xs, .95)}
    # seuil d'anomalie : 90 % du 5e percentile des parties legitimes rapides
    seuils = {n: 0.9 * out["duree_%d_rapide" % n]["p5"] for n in (2, 3, 4)}
    abus = {}
    for n in (2, 3, 4):
        e = echantillon(["P1"] * n, n, 2000, rythmes=("abus",), graine0=90000 * n)
        abus[n] = sum(x[2]["abus"] for x in e) / len(e)
    print("   seuil 'anormalement rapide' (0,9 x p5 du rythme rapide legitime) : %s ; partie a vitesse maximale : %s" % (
        ", ".join("%dj %.0f s" % (n, seuils[n]) for n in seuils), ", ".join("%dj %.0f s" % (n, abus[n]) for n in abus)))
    out["seuils"] = seuils
    out["abus_duree"] = abus

    print("== Issues simulees des scenarios (regles retenues, mort subite B)")
    sc = {}
    def issues(noms, n, N2, complices=None, g0=0):
        e = echantillon(noms, n, N2, complices=complices, graine0=g0)
        seul = [x for x in e if x[0] == "seul"]
        return e, {i: sum(1 for x in seul if x[1][0] == i) / len(e) for i in range(n)}, sum(1 for x in e if x[0] == "partage") / len(e)
    e, p, t_ = issues(["H5s", "H5s"], 2, N, g0=1)
    sc["S1 deux amis honnetes (meme niveau, duel)"] = {"n": 2, "ech": e, "rythme": "typique"}
    print("   S1 H5s-H5s : victoires %s, partages %.1f %%" % (p, 100 * t_))
    e, p, t_ = issues(["H5s", "H1"], 2, N, g0=2)
    sc["S2 couple de niveaux tres differents (H5s-H1, duel)"] = {"n": 2, "ech": e, "rythme": "typique"}
    print("   S2 H5s-H1 : victoires %s, partages %.1f %%" % (p, 100 * t_))
    e, p, t_ = issues(["H5s", "H1", "H1", "H1"], 4, N, g0=3)
    sc["S3 experimente contre 3 debutants (4j)"] = {"n": 4, "ech": e, "rythme": "typique"}
    print("   S3 H5s+3H1 : victoires %s, partages %.1f %%" % (p, 100 * t_))
    # S4 : une personne, deux comptes ; S5 : table de 4 complices -> le compte principal gagne toujours (borne haute)
    ech_abus = {n: [("seul", (0,), {"abus": d[2]["abus"], "typique": d[2]["abus"]}) for d in echantillon(["P1"] * n, n, 2000, rythmes=("abus",), graine0=91000 * n)] for n in (2, 4)}
    sc["S4a deux comptes, victoires alternees, vitesse max"] = {"n": 2, "ech": [("seul", (i % 2,), x[2]) for i, x in enumerate(ech_abus[2])], "rythme": "abus"}
    sc["S4b deux comptes, nourrissage a sens unique, vitesse max"] = {"n": 2, "ech": ech_abus[2], "rythme": "abus"}
    ech_typ2 = [("seul", (0,), x[2]) for x in durees[2]]
    sc["S4c deux comptes, nourrissage a sens unique, rythme typique"] = {"n": 2, "ech": ech_typ2, "rythme": "typique"}
    sc["S5 table de 4 complices, un principal gagne tout, vitesse max"] = {"n": 4, "ech": ech_abus[4], "rythme": "abus"}
    e, p, t_ = issues(["X4", "X4", "H5s"], 3, N, complices=(0, 1), g0=4)
    sc["S6 joueur honnete (compte 2) face a une paire complice (3j)"] = {"n": 3, "ech": e, "rythme": "typique"}
    print("   S6 X4X4+H5s : victoires %s, partages %.1f %%" % (p, 100 * t_))
    e, p, t_ = issues(["H2", "H4", "H5s"], 3, N, g0=5)
    sc["S7 serveur peu peuple : les 3 memes joueurs honnetes toute l'heure (3j)"] = {"n": 3, "ech": e, "rythme": "typique"}
    print("   S7 H2+H4+H5s : victoires %s, partages %.1f %%" % (p, 100 * t_))
    e, p, t_ = issues(["H5s", "H5s"], 2, N, g0=6)
    sc["S8 deux joueurs honnetes RAPIDES (duel)"] = {"n": 2, "ech": e, "rythme": "rapide"}
    sc["S9 deux comptes alternes qui ATTENDENT jusqu'au seuil"] = {"n": 2, "ech": [("seul", (i % 2,), x[2]) for i, x in enumerate(ech_abus[2])], "rythme": "abus", "attente": seuils[2] + 0.5}

    PROTS = [("aucune", "aucune"), ("A", "aucune"), ("B", "aucune"), ("C", "aucune"), ("D", "aucune"),
             ("aucune", "O1"), ("aucune", "O2"), ("aucune", "O3"), ("aucune", "O4"), ("aucune", "O5"), ("C", "O4")]
    print("== Resultats par heure (moyenne de 300 heures simulees) : compte 0 | moyenne par compte ; brut / verse / XP ; victoires (plein tarif) ; serie perso max ; progressions de serie globale")
    tab = {}
    for grille in ("150/340/600", "120/300/600"):
        print("-- grille", grille)
        for nom, s in sc.items():
            n = s["n"]
            print("   " + nom)
            for pr, pc_ in PROTS:
                a = moyenne_heures(s, grille, pr, pc_, seuils[n])
                lab = (pr if pr != "aucune" else "") + ("+" if pr != "aucune" and pc_ != "aucune" else "") + (pc_ if pc_ != "aucune" else "")
                lab = lab or "sans protection"
                moy_b = sum(a["brut"]) / n
                moy_v = sum(a["verse"]) / n
                tab[(grille, nom, lab)] = {"brut0": a["brut"][0], "verse0": a["verse"][0], "xp0": a["xp"][0], "vict0": a["vict"][0], "vict_plein0": a["vict_plein"][0],
                                            "serie0": a["serie_max"][0], "glob0": a["glob"][0], "brut_moy": moy_b, "verse_moy": moy_v, "xp_moy": sum(a["xp"]) / n,
                                            "parties": a["parties"], "brut": a["brut"], "verse": a["verse"]}
                print("      %-16s | compte 0 : %6.0f / %6.0f / %5.0f XP ; %4.1f vict. (%4.1f) ; serie %4.1f ; glob. %3.1f | par compte : %6.0f / %6.0f / %5.0f XP | %4.1f parties" % (
                    lab, a["brut"][0], a["verse"][0], a["xp"][0], a["vict"][0], a["vict_plein"][0], a["serie_max"][0], a["glob"][0], moy_b, moy_v, sum(a["xp"]) / n, a["parties"]), flush=True)
    # rentabilite de l'attente : gain horaire d'un compte selon le rythme impose (deux comptes alternes)
    print("== Rentabilite d'attendre : Credits verses par heure et par compte (deux comptes alternes) selon la duree imposee a chaque partie (duel, 150/340/600)")
    courbe = {}
    for pr in ("aucune", "A", "B", "C", "D"):
        ligne = []
        for dmin in (40, 50, 60, 70, 80, 100, 120, 150):
            s = {"n": 2, "ech": [("seul", (i % 2,), {"abus": dmin, "typique": dmin}) for i in range(200)], "rythme": "abus"}
            a = moyenne_heures(s, "150/340/600", pr, "aucune", seuils[2], H=40)
            ligne.append((dmin, sum(a["verse"]) / 2))
        courbe[pr] = ligne
        print("   %-7s " % pr + " | ".join("%d s : %4.0f" % (dm, x) for dm, x in ligne))
    out["courbe_attente"] = courbe
    out["tableau"] = {"|".join(k): v for k, v in tab.items()}
    with open(os.path.join(RES, "economie_bis.json"), "w", encoding="utf-8") as f:
        json.dump(out, f, ensure_ascii=False, indent=1, default=str)
