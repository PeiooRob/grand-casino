import sys
from sim import lancer
from rapide import pc, val
N = int(sys.argv[1]); NC = int(sys.argv[2])
if __name__ == "__main__":
    print("ETAPE 1 bis - sensibilite de l'experimente fixe contre H1 (duel) ; S:bluff:apriori:delta_seuil")
    for ba in (0.33, 0.5, 0.7, 0.9):
        for b0 in (0.15, 0.25, 0.333):
            for de in (0.0, 0.1, 0.2):
                nom = "e1s_%s_%s_%s" % (ba, b0, de)
                lancer(nom, {"joueurs": ["S:%s:%s:%s" % (ba, b0, de), "H1"], "variantes": [("ref", {"n": 2})]}, N)
                lancer(nom + "_vsH5", {"joueurs": ["S:%s:%s:%s" % (ba, b0, de), "H5"], "variantes": [("ref", {"n": 2})]}, N)
                lancer(nom + "_vsP1", {"joueurs": ["S:%s:%s:%s" % (ba, b0, de), "P1"], "variantes": [("ref", {"n": 2})]}, N)
                print("bluff %.2f a priori %.3f delta %.1f | contre H1 %s | contre H5 %s | contre P1 %s" % (ba, b0, de, pc(nom, "ref|joueur0"), pc(nom + "_vsH5", "ref|joueur0"), pc(nom + "_vsP1", "ref|joueur0")))

    print("\\nETAPE 2 - equite des sieges (4 joueurs identiques ou population), %d donnes" % NC)
    for n in (3, 4):
        for pop in ("H5", "pop"):
            for dec in ("fixe", "tournant"):
                for prem in ("fixe", "tours"):
                    nom = "e2_sieges_%d_%s_%s_%s" % (n, pop, dec, prem)
                    lancer(nom, {"joueurs": [pop] * n, "miroir": False, "variantes": [("r", {"n": n, "decideur": dec, "premier": prem})]}, NC)
                    parts = [val(nom, "r|siege%d" % s)["moy"] for s in range(n)]
                    ecart = max(abs(p - 1 / n) for p in parts)
                    print("%dj %-4s decideur %-8s premier %-5s | sieges %s | ecart max %.2f pts | 3 annonces et 3 decisions : %s / %s" % (
                        n, pop, dec, prem, " ".join("%.1f" % (100 * p) for p in parts), 100 * ecart, pc(nom, "r|ann_eq"), pc(nom, "r|dec_eq")))
    for pop in ("H5", "pop"):
        for dec in ("fixe", "tournant"):
            nom = "e2_sieges_2_%s_%s" % (pop, dec)
            lancer(nom, {"joueurs": [pop] * 2, "miroir": False, "variantes": [("r", {"n": 2, "decideur": dec})]}, NC)
            print("2j %-4s premier fixe | siege0 %s siege1 %s" % (pop, pc(nom, "r|siege0"), pc(nom, "r|siege1")))

    print("\\nETAPE 2 - un debutant (H1) a la table, les autres H5 : part de chaque H5 selon sa place apres H1")
    for n in (3, 4):
        for dec in ("fixe", "tournant"):
            nom = "e2_debutant_%d_%s" % (n, dec)
            lancer(nom, {"joueurs": ["H1"] + ["H5"] * (n - 1), "variantes": [("r", {"n": n, "decideur": dec})]}, N)
            parts = [val(nom, "r|joueur%d" % p)["moy"] for p in range(1, n)]
            print("%dj decideur %-8s | H1 %s | H5 places +1..+%d : %s | ecart entre H5 %.1f pts" % (n, dec, pc(nom, "r|joueur0"), n - 1, " ".join("%.1f" % (100 * p) for p in parts), 100 * (max(parts) - min(parts))))

    print("\\nETAPE 2 - paire complice X4 contre inconnu(s) H5 (part de l'inconnu / part equitable)")
    cas = [(3, ["X4", "X4", "H5"], (0, 1), [2]), (4, ["X4", "X4", "H5", "H5"], (0, 1), [2, 3]), (4, ["X4", "H5", "X4", "H5"], (0, 2), [1, 3])]
    for n, lin, cp, inconnus in cas:
        for dec in ("fixe", "tournant"):
            nom = "e2_complices_%d_%s_%s" % (n, "".join(str(x) for x in cp), dec)
            lancer(nom, {"joueurs": lin, "complices": list(cp), "variantes": [("r", {"n": n, "decideur": dec})]}, N)
            parts = [val(nom, "r|joueur%d" % p)["moy"] for p in inconnus]
            m = sum(parts) / len(parts)
            print("%dj complices %s decideur %-8s | inconnu %.1f %% = %.0f %% de sa part equitable | complices %s + %s" % (
                n, "voisins" if cp == (0, 1) else "face a face", dec, 100 * m, 100 * m * n, pc(nom, "r|joueur0"), pc(nom, "r|joueur%d" % cp[1])))

    print("\\nETAPE 3 - expirations : X1 (laisse expirer ses 2 premieres decisions) ; part de X1 contre H5 (temoin H5 contre H5 = 50 %)")
    for n in (2, 3):
        for mode in ("annul", "croire", "forfait", "transmission", "departage"):
            nom = "e3_X1_%d_%s" % (n, mode)
            lancer(nom, {"joueurs": ["X1"] + ["H5"] * (n - 1), "variantes": [("r", {"n": n, "expiration": mode})]}, N)
            print("%dj %-12s | X1 %s (equitable %.1f) | egal. %s | exclusions %s" % (n, mode, pc(nom, "r|joueur0"), 100 / n, pc(nom, "r|egal_apres"), pc(nom, "r|arret")))
    print("\\nETAPE 3 - joueur inactif X6 : frequence d'arret de la partie et presents sans occasion de decider")
    for n in (2, 3, 4):
        for mode in ("annul", "croire", "transmission"):
            nom = "e3_X6_%d_%s" % (n, mode)
            lancer(nom, {"joueurs": ["X6"] + ["H5"] * (n - 1), "variantes": [("r", {"n": n, "expiration": mode})]}, N)
            print("%dj %-12s | partie arretee (un seul actif) %s | presents sans decision %s | expirations/partie %s" % (
                n, mode, pc(nom, "r|arret"), pc(nom, "r|sans_decision"), "%.2f" % val(nom, "r|exp")["moy"]))
