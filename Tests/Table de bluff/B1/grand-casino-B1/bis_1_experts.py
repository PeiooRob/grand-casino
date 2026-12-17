# B1 bis - 1. References experimentees H5, H5s, H6 : toutes familles, premiere partie, revanches, 2-3-4 joueurs ; parametres de H6
import sys
from bis_sim import lancer, w_serie, v
N = int(sys.argv[1]) if len(sys.argv) > 1 else 5000
REGLES = dict(decideur="tournant", premier="tours", expiration="croire", ms="B")
EXPERTS = ["H5", "H5s", "H6"]
DUEL = ["H0", "H1", "H1a", "H2", "H3", "H4", "H5", "H5p", "H5a", "H5s", "H6", "P1", "P2", "P3", "P4", "X1", "X6"]
MULTI = ["H0", "H1", "H1a", "H2", "H4", "H5", "H5s", "H6", "P1", "P2", "P3", "P4", "pop"]
if __name__ == "__main__":
    for n, fam in ((2, DUEL), (3, MULTI), (4, MULTI)):
        print("== %d joueurs : part de l'expert (1re partie | moyenne des 10 | parties 6 a 10), equitable %.1f %%" % (n, 100 / n))
        for f in fam:
            ligne = "%-4s" % f
            for e in EXPERTS:
                nom = "x_%s_%d_%s" % (e, n, f)
                lancer(nom, {"joueurs": [e] + [f] * (n - 1), "regles": dict(REGLES, n=n), "K": 10}, N, fonction=w_serie)
                ligne += " | %-4s %5.1f %5.1f %5.1f" % (e, 100 * v(nom, "g01")["moy"], 100 * v(nom, "moy")["moy"], 100 * v(nom, "moy_6_10")["moy"])
            print(ligne, flush=True)
    print("== parametres de H6 (duel, series de 10) : force de l'a priori x reponse (bluff si l'adversaire defie peu / beaucoup)")
    for force in (0.5, 1.0, 3.0):
        for bh, bb in ((0.6, 0.15), (0.8, 0.1), (0.45, 0.25)):
            ligne = "force %.1f bluff %.2f/%.2f" % (force, bh, bb)
            for f in ("H0", "H1", "H5", "H5s", "P1", "P3", "H6"):
                nom = "h6p_%s_%s_%s_%s" % (force, bh, bb, f)
                lancer(nom, {"joueurs": ["H6:%s:%s:%s" % (force, bh, bb), f], "regles": dict(REGLES, n=2), "K": 10}, N // 2, fonction=w_serie)
                ligne += " | %s %5.1f" % (f, 100 * v(nom, "moy")["moy"])
            print(ligne, flush=True)
