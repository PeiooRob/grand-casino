from sim import lancer
from rapide import pc, val
REF = dict(decideur="tournant", premier="tours", expiration="croire")
if __name__ == "__main__":
    d = dict(REF); d["n"] = 3
    lancer("r_compl3", {"joueurs": ["X4", "X4", "H5"], "complices": [0, 1], "variantes": [("r", d)], "graine": 7777}, 40000, depart=10**6)
    m = val("r_compl3", "r|joueur2")
    print("paire X4 contre 1 inconnu H5 (3j), 40 000 nouvelles donnes : inconnu %.2f %% ± %.2f = %.1f %% de sa part equitable (intervalle %.1f a %.1f %%)" % (
        100 * m["moy"], 100 * m["ic95"], 300 * m["moy"], 300 * (m["moy"] - m["ic95"]), 300 * (m["moy"] + m["ic95"])))
    for prof in ("H5", "H5s"):
        lancer("r_sieges3_" + prof, {"joueurs": [prof] * 3, "miroir": False, "variantes": [("r", d)], "graine": 8888}, 200000, depart=10**6)
        parts = [val("r_sieges3_" + prof, "r|siege%d" % s) for s in range(3)]
        print("sieges 3j %s, 200 000 nouvelles donnes : %s | ecart max %.2f pt (ic ±%.2f)" % (prof, " ".join("%.2f" % (100 * p["moy"]) for p in parts), 100 * max(abs(p["moy"] - 1 / 3) for p in parts), 100 * parts[0]["ic95"]))
