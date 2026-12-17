# B1 bis - 9 (complement) : effet propre de l'entente = part de l'inconnu face a la paire complice X4
# rapportee a sa part face aux memes joueurs SANS entente (H5, base des complices). 3 et 4 joueurs.
import sys
from bis_sim import lancer, v, pc
N = int(sys.argv[1]) if len(sys.argv) > 1 else 20000
BASE = dict(decideur="tournant", premier="tours", expiration="croire", ms="B")
if __name__ == "__main__":
    print("== Part de l'inconnu : avec paire complice X4 / sans entente (deux H5) ; rapport = effet propre de l'entente")
    for n in (3, 4):
        for inc in ("H5", "H5s", "H4"):
            j_avec = ["X4", "X4"] + [inc] * (n - 2)
            j_sans = ["H5", "H5"] + [inc] * (n - 2)
            va = [("ref", dict(BASE, n=n))] + ([("joker", dict(BASE, n=n, defi3="joker"))] if n == 3 else [])
            na, ns = "entb_avec_%s_%d" % (inc, n), "entb_sans_%s_%d" % (inc, n)
            lancer(na, {"joueurs": j_avec, "complices": [0, 1], "variantes": va}, N if n == 3 else N // 2)
            lancer(ns, {"joueurs": j_sans, "variantes": va}, N if n == 3 else N // 2)
            for k, _ in va:
                a = sum(v(na, "%s|joueur%d" % (k, s))["moy"] for s in range(2, n)) / (n - 2)
                b = sum(v(ns, "%s|joueur%d" % (k, s))["moy"] for s in range(2, n)) / (n - 2)
                print("%dj inconnu %-4s %-5s | avec entente %.1f %% | sans entente %.1f %% | equitable %.1f %% | litteral %.0f %% | effet propre %.0f %%" % (
                    n, inc, k, 100 * a, 100 * b, 100 / n, 100 * a * n, 100 * a / b), flush=True)
