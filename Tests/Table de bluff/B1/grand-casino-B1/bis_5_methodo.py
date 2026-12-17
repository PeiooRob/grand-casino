# B1 bis - 10. Verifications methodologiques : poids de la main, autres populations, intervalles (miroir, series)
import sys, math, random
from multiprocessing import Pool
from bluff import Regles, donner, jouer, fabrique, Adaptatif
from bis_sim import lancer, w_serie, v, pc, ic
N = int(sys.argv[1]) if len(sys.argv) > 1 else 20000
BASE = dict(decideur="tournant", premier="tours", expiration="croire", ms="B")
CATS = ["brelan+", "deux_paires", "une_paire", "cinq_valeurs"]


def brut_miroir(d):
    """Duel H5s contre H1, deux parties en miroir par donne : parts par partie (pour comparer les methodes d'intervalle)."""
    R = Regles(n=2, **BASE)
    mains = donner(R, 777000 + d)
    out = []
    for ri, noms in enumerate((["H5s", "H1"], ["H1", "H5s"])):
        res = jouer(R, mains, noms, d * 37 + ri, partie=d, premier=d % 2)
        pt = [0.5, 0.5] if res["nul"] else res["part"]
        out.append(pt[noms.index("H5s")])
    return out


def brut_serie(d):
    R = Regles(n=2, **BASE)
    ag = [fabrique("H6"), fabrique("H1")]
    out = []
    for k in range(10):
        res = jouer(R, donner(R, 888000 + d * 11 + k), None, d * 13 + k, partie=k, premier=k % 2, agents=ag)
        ag[0].observer(res["hist"], 0)
        out.append(0.5 if res["nul"] else res["part"][0])
    return out


def bootstrap(groupes, B=1000, graine=1):
    r = random.Random(graine)
    moy = [sum(g) / len(g) for g in groupes]
    bs = []
    for _ in range(B):
        s = [moy[r.randrange(len(moy))] for _ in moy]
        bs.append(sum(s) / len(s))
    bs.sort()
    return bs[int(0.025 * B)], bs[int(0.975 * B)]


if __name__ == "__main__":
    print("== Poids de la main : part de victoire selon la main de depart (joueurs identiques, %d donnes, miroir)" % N)
    for prof in ("H5", "H5s", "H1", "pop"):
        for n in (2, 3, 4):
            nom = "main_%s_%d" % (prof, n)
            lancer(nom, {"joueurs": [prof] * n, "mains": True, "variantes": [("r", dict(BASE, n=n))]}, N)
            print("%-4s %dj | " % (prof, n) + " | ".join("%s %s" % (c, pc(nom, "r|main_" + c)) for c in CATS) + " (equitable %.1f)" % (100 / n), flush=True)
    print("== Stabilite avec d'autres populations (%d donnes)" % (N // 2))
    for pop in ("ref", "debutants", "experts", "agressifs", "uniforme"):
        for n in (2, 3, 4):
            nom = "popu_%s_%d" % (pop, n)
            lancer(nom, {"joueurs": ["pop"] * n, "population": pop, "variantes": [("D", dict(BASE, n=n, ms=None)), ("B", dict(BASE, n=n))]}, N // 2)
            nom2 = "popu_exp_%s_%d" % (pop, n)
            lancer(nom2, {"joueurs": ["H5s"] + ["pop"] * (n - 1), "population": pop, "variantes": [("B", dict(BASE, n=n))]}, N // 2)
            nom3 = "popu_h6_%s_%d" % (pop, n)
            lancer(nom3, {"joueurs": ["H6"] + ["pop"] * (n - 1), "population": pop, "regles": dict(BASE, n=n), "K": 10}, N // 4, fonction=w_serie)
            nom4 = "popu_h5_%s_%d" % (pop, n)
            lancer(nom4, {"joueurs": ["H5"] + ["pop"] * (n - 1), "population": pop, "variantes": [("B", dict(BASE, n=n))]}, N // 2)
            print("%-9s %dj | egal. sans MS %s / avec MS B %s | H5 %s | H5s %s | H6 (10 revanches) %s | equitable %.1f" % (
                pop, n, pc(nom, "D|egal_apres"), pc(nom, "B|egal_apres"), pc(nom4, "B|joueur0"), pc(nom2, "B|joueur0"), pc(nom3, "moy"), 100 / n), flush=True)
    print("== Intervalles de confiance : miroir et series")
    with Pool(8) as p:
        g = p.map(brut_miroir, range(10000))
        s = p.map(brut_serie, range(4000))
    for lab, groupes in (("duel H5s-H1, 2 parties en miroir par donne", g), ("series de 10 revanches H6-H1", s)):
        plat = [x for gr in groupes for x in gr]
        m, h_naif, _ = ic(plat)
        m2, h_unite, _ = ic([sum(gr) / len(gr) for gr in groupes])
        lo, hi = bootstrap(groupes)
        print("%s : moyenne %.2f %% | intervalle naif (parties independantes) ±%.2f | par unite (methode B1) ±%.2f | bootstrap des unites [%.2f ; %.2f] (demi-largeur %.2f)" % (
            lab, 100 * m, 100 * h_naif, 100 * h_unite, 100 * lo, 100 * hi, 50 * (hi - lo)))
