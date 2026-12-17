# B1 bis - 9. Ententes a 3 joueurs : regle actuelle, joker de defi (1 par joueur et par partie), double decision
import sys
from bis_sim import lancer, v, pc
N = int(sys.argv[1]) if len(sys.argv) > 1 else 20000
BASE = dict(decideur="tournant", premier="tours", expiration="croire", ms="B", n=3)
V = [("ref", {}), ("joker", dict(defi3="joker")), ("double", dict(defi3="double"))]
if __name__ == "__main__":
    for inc in ("H5", "H5s", "H4"):
        nom = "ent3_%s" % inc
        lancer(nom, {"joueurs": ["X4", "X4", inc], "complices": [0, 1], "durees": ["typique"],
                     "variantes": [(k, dict(BASE, **kw)) for k, kw in V], "diffs": [(k + "|joueur2", "ref|joueur2") for k, _ in V[1:]]}, N)
        print("inconnu %-4s | " % inc + " | ".join("%s %s (%.0f %% de la part equitable)" % (k, pc(nom, k + "|joueur2"), 300 * v(nom, k + "|joueur2")["moy"]) for k, _ in V), flush=True)
    nom = "ent3_pop"
    lancer(nom, {"joueurs": ["pop"] * 3, "durees": ["typique"], "variantes": [(k, dict(BASE, **kw)) for k, kw in V]}, N)
    for k, _ in V:
        d = v(nom, "DUREE %s|typique" % k)
        print("population 3j %-6s | egal. %s | defi %s | jokers/partie %.2f | duree moy %.0f p95 %.0f" % (k, pc(nom, k + "|egal_apres"), pc(nom, k + "|taux_defi"), v(nom, k + "|jokers")["moy"], d["moy"], d["p95"]))
    for lab, j in (("H5s+2H1", ["H5s", "H1", "H1"]), ("H1+2H5s", ["H1", "H5s", "H5s"]), ("P3+2H5s", ["P3", "H5s", "H5s"]), ("H0+2H5s", ["H0", "H5s", "H5s"])):
        nom = "ent3_%s" % lab.replace("+", "_")
        lancer(nom, {"joueurs": j, "variantes": [(k, dict(BASE, **kw)) for k, kw in V]}, N // 2)
        print("%-8s joueur0 : " % lab + " | ".join("%s %s" % (k, pc(nom, k + "|joueur0")) for k, _ in V), flush=True)
