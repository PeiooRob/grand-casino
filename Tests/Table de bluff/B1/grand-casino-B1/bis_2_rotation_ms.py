# B1 bis - 2. Equite d'une partie isolee / d'un cycle ; 3. mort subite A, B, C, D (egalites, durees, effets)
import sys
from bis_sim import lancer, v, pc
NC = int(sys.argv[1]) if len(sys.argv) > 1 else 50000
N = int(sys.argv[2]) if len(sys.argv) > 2 else 20000
BASE = dict(decideur="tournant", premier="tours", expiration="croire")
MS = [("D", {}), ("A", dict(ms="A")), ("B", dict(ms="B")), ("C", dict(ms="C"))]
DUR = ["typique", "rapide", "lent"]
if __name__ == "__main__":
    print("== 2. Partie isolee : part selon la position (0 = premier annonceur de la partie), joueurs identiques, %d parties" % NC)
    for msn, mskw in (("D", {}), ("B", dict(ms="B"))):
        for prof in ("H5", "H5s", "pop"):
            for n in (2, 3, 4):
                for par in ((0, 1) if n == 3 else (0,)):
                    nom = "rot_%s_%s_%d_p%d" % (msn, prof, n, par)
                    lancer(nom, {"joueurs": [prof] * n, "miroir": False, "premier": 0, "partie": par,
                                 "variantes": [("r", dict(BASE, n=n, **mskw))]}, NC)
                    ps = [100 * v(nom, "r|pos%d" % k)["moy"] for k in range(n)]
                    print("mort subite %s | %-4s %dj parite %d | positions %s | ecart max %.2f pt (ic ±%.2f)" % (
                        msn, prof, n, par, " ".join("%.2f" % x for x in ps), max(abs(x - 100 / n) for x in ps), 100 * v(nom, "r|pos0")["ic95"]), flush=True)
    print("   cycle complet (n parties, 6 a 3 joueurs) : chaque joueur occupe chaque position une fois -> part = moyenne des positions = 1/n exactement (somme des parts = 1)")
    print("== 2. Table mixte (1 debutant H1 + experts H5s) : partie isolee selon la position du debutant / cycle")
    for msn, mskw in (("D", {}), ("B", dict(ms="B"))):
        for n in (3, 4):
            nom = "rotmix_%s_%d" % (msn, n)
            lancer(nom, {"joueurs": ["H1"] + ["H5s"] * (n - 1), "miroir": True, "premier": 0, "partie": 0, "focal": 0,
                         "variantes": [("r", dict(BASE, n=n, **mskw))]}, NC // 2)
            for q in range(n):
                exp = [100 * v(nom, "r|pp_H5s_%d_%d" % (p, q))["moy"] for p in range(n) if p != q]
                print("mort subite %s %dj debutant en position %d : H1 %.1f | experts %s | ecart entre experts %.1f pt" % (
                    msn, n, q, 100 * v(nom, "r|pp_H1_%d_%d" % (q, q))["moy"], " ".join("%.1f" % x for x in exp), max(exp) - min(exp)))
            print("   cycle : H1 %s | experts %s" % (pc(nom, "r|joueur0"), " ".join(pc(nom, "r|joueur%d" % k) for k in range(1, n))), flush=True)

    print("== 3. Mort subite : population, variantes appariees sur les memes donnes (%d donnes, miroir)" % N)
    for n in (2, 3, 4):
        nom = "ms_pop_%d" % n
        lancer(nom, {"joueurs": ["pop"] * n, "durees": DUR, "variantes": [(m, dict(BASE, n=n, **kw)) for m, kw in MS],
                     "diffs": [(m + "|egal_apres", "D|egal_apres") for m, _ in MS[1:]]}, N)
        for m, _ in MS:
            d = v(nom, "DUREE %s|typique" % m)
            dr = v(nom, "DUREE %s|rapide" % m)
            dl = v(nom, "DUREE %s|lent" % m)
            print("%dj %s | egal. %s | mort subite jouee %s (2 tours %s) | partage final %s | annonces sup %.2f | duree typique moy %.0f med %.0f p90 %.0f p95 %.0f | rapide p95 %.0f | lent moy %.0f p95 %.0f" % (
                n, m, pc(nom, m + "|egal_apres"), pc(nom, m + "|ms_jouee"), pc(nom, m + "|ms2"), pc(nom, m + "|ms_partage"), v(nom, m + "|sup")["moy"],
                d["moy"], d["mediane"], d["p90"], d["p95"], dr["p95"], dl["moy"], dl["p95"]), flush=True)
    print("== 3. Effets de la mort subite sur l'habilete, l'expert face a la population, les exploitants")
    for lab, j, n in (("H5s-H1", ["H5s", "H1"], 2), ("H5-H1", ["H5", "H1"], 2), ("H5s-pop", ["H5s", "pop"], 2), ("H5s-pop3", ["H5s", "pop", "pop"], 3),
                      ("H5s-pop4", ["H5s", "pop", "pop", "pop"], 4), ("P2-H5s", ["P2", "H5s"], 2), ("P4-H5s", ["P4", "H5s"], 2), ("H0-H5s", ["H0", "H5s"], 2),
                      ("P1-H5", ["P1", "H5"], 2), ("H1-H5s3", ["H1", "H5s", "H5s"], 3), ("H1-H5s4", ["H1", "H5s", "H5s", "H5s"], 4)):
        nom = "mse_%s" % lab
        lancer(nom, {"joueurs": j, "variantes": [(m, dict(BASE, n=n, **kw)) for m, kw in MS], "diffs": [(m + "|joueur0", "D|joueur0") for m, _ in MS[1:]]}, N // 2)
        print("%-9s " % lab + " | ".join("%s %s" % (m, pc(nom, m + "|joueur0")) for m, _ in MS), flush=True)
