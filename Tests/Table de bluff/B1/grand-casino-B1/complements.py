import sys, json
from sim import lancer
from rapide import pc, val
N = int(sys.argv[1])
REF = dict(decideur="tournant", premier="tours", expiration="croire")
def R(n, **kw):
    d = dict(REF); d.update(kw); d["n"] = n; return d
if __name__ == "__main__":
    st = {"expert": {}, "nul": {}}
    for n in (2, 3, 4):
        nom = "c_expert_%d" % n
        lancer(nom, {"joueurs": ["H5s"] + ["pop"] * (n - 1), "variantes": [("ref", R(n)), ("ms", R(n, mort_subite=True))], "diffs": [("ms|joueur0", "ref|joueur0")]}, N)
        st["expert"][n] = val(nom, "ref|joueur0")["moy"]
        st["nul"][n] = val("e5_pop_%d" % n, "ref|nul")["moy"]
        print("%dj H5s contre population : %s (mort subite %s, diff %s)" % (n, pc(nom, "ref|joueur0"), pc(nom, "ms|joueur0"), pc(nom, "DIFF ms|joueur0 - ref|joueur0")))
    nom = "c_hab_ms"
    lancer(nom, {"joueurs": ["H5s", "H1"], "variantes": [("ref", R(2)), ("ms", R(2, mort_subite=True))], "diffs": [("ms|joueur0", "ref|joueur0")]}, N)
    print("habilete H5s-H1 : ref %s | mort subite %s | diff %s" % (pc(nom, "ref|joueur0"), pc(nom, "ms|joueur0"), pc(nom, "DIFF ms|joueur0 - ref|joueur0")))
    for p in ("P2", "P4", "X1", "H0"):
        nom = "c_ms_%s" % p
        lancer(nom, {"joueurs": [p, "H5s"], "variantes": [("ref", R(2)), ("ms", R(2, mort_subite=True))]}, N)
        print("%s contre H5s : ref %s | mort subite %s" % (p, pc(nom, "ref|joueur0"), pc(nom, "ms|joueur0")))
    for prof in ("H5", "H5s", "pop"):
        nom = "c_sieges_ms_%s" % prof
        lancer(nom, {"joueurs": [prof] * 4, "miroir": False, "variantes": [("ms", R(4, mort_subite=True))]}, 50000)
        parts = [val(nom, "ms|siege%d" % s)["moy"] for s in range(4)]
        print("sieges 4j mort subite %-4s : %s | ecart max %.2f pt" % (prof, " ".join("%.1f" % (100 * x) for x in parts), 100 * max(abs(x - .25) for x in parts)))
    for n in (2, 3, 4):
        nom = "c_ms_def_%d" % n
        print("%dj taux de defi ref %s / mort subite %s" % (n, pc("e5_pop_%d" % n, "ref|taux_defi"), pc("e5_pop_%d" % n, "ms|taux_defi")))
    st["defi"] = val("e5_pop_2", "ref|taux_defi")["moy"]
    st["paire3"] = 1 - val("e2b_compl_3_01_2", "r|joueur2")["moy"]
    st["trio4"] = 1 - val("e2b_compl_4_01_3", "r|joueur3")["moy"]
    print("STATS", json.dumps(st))
