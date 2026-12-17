import sys
from sim import lancer, serie_adaptative
from rapide import pc, val
N = int(sys.argv[1]); NC = int(sys.argv[2])
REF = dict(decideur="tournant", premier="tours", expiration="croire")
def R(n, **kw):
    d = dict(REF); d.update(kw); d["n"] = n; return d
def ecart(nom, cle, n):
    parts = [val(nom, "%s|siege%d" % (cle, s))["moy"] for s in range(n)]
    return parts, 100 * max(abs(p - 1 / n) for p in parts)
if __name__ == "__main__":
    print("== ETAPE 2 (complements) : sieges avec joueurs identiques, %d donnes, sans miroir" % NC)
    for prof in ("H5", "H5s", "pop"):
        for n in (2, 3, 4):
            for prem in ("fixe", "tours"):
                nom = "e2b_%s_%d_%s" % (prof, n, prem)
                lancer(nom, {"joueurs": [prof] * n, "miroir": False, "variantes": [("r", R(n, premier=prem))]}, NC)
                parts, e = ecart(nom, "r", n)
                print("%-4s %dj premier %-5s | sieges %s | ecart max %.2f pt (ic ~ ±%.2f)" % (prof, n, prem, " ".join("%.1f" % (100 * p) for p in parts), e, 100 * val(nom, "r|siege0")["ic95"]))
    print("\n== ETAPE 2 : debutant H1 + experimentes H5s (decideur tournant, premier tours)")
    for n in (3, 4):
        nom = "e2b_debutant_%d" % n
        lancer(nom, {"joueurs": ["H1"] + ["H5s"] * (n - 1), "variantes": [("r", R(n))]}, N)
        parts = [100 * val(nom, "r|joueur%d" % p)["moy"] for p in range(1, n)]
        print("%dj | H1 %s | H5s : %s | ecart entre H5s %.1f pt" % (n, pc(nom, "r|joueur0"), " ".join("%.1f" % p for p in parts), max(parts) - min(parts)))
    print("\n== ETAPE 2 : paires complices X4 (regle retenue : tournant + premier tours)")
    for n, lin, cp, inc in [(3, ["X4", "X4", "H5"], (0, 1), [2]), (4, ["X4", "X4", "H5", "H5"], (0, 1), [2, 3]), (4, ["X4", "H5", "X4", "H5"], (0, 2), [1, 3]), (4, ["X4", "X4", "X4", "H5"], (0, 1), [3])]:
        nom = "e2b_compl_%d_%s_%d" % (n, "".join(map(str, cp)), lin.count("X4"))
        lancer(nom, {"joueurs": lin, "complices": list(cp), "variantes": [("r", R(n))]}, N)
        m = sum(val(nom, "r|joueur%d" % p)["moy"] for p in inc) / len(inc)
        print("%dj %s | inconnu %.1f %% = %.0f %% de sa part equitable" % (n, "".join(lin), 100 * m, 100 * m * n))

    print("\n== ETAPE 5 : egalites (population), regle de reference = tournant + premier tours + expiration croire")
    for n in (2, 3, 4):
        nom = "e5_pop_%d" % n
        lancer(nom, {"joueurs": ["pop"] * n, "variantes": [("ref", R(n)), ("sans2", R(n, crit2=False)), ("ms", R(n, mort_subite=True)), ("ms_sans2", R(n, mort_subite=True, crit2=False))],
                     "diffs": [("ref|egal_apres", "sans2|egal_apres"), ("ms|egal_apres", "ref|egal_apres")]}, N)
        print("%dj | egal. avant %s | apres (2 criteres) %s | sans 2e critere %s | mort subite %s (annonces sup. %s) | nul %s | defi %s | bluff %s" % (
            n, pc(nom, "ref|egal_avant"), pc(nom, "ref|egal_apres"), pc(nom, "sans2|egal_apres"), pc(nom, "ms|egal_apres"), "%.2f" % val(nom, "ms|sup")["moy"], pc(nom, "ref|nul"), pc(nom, "ref|taux_defi"), pc(nom, "ref|taux_bluff")))
        print("     effet du 2e critere %s ; effet de la mort subite %s ; retour du mene apres 2 tours %s ; meneur seul apres 2 tours gagne %s" % (
            pc(nom, "DIFF ref|egal_apres - sans2|egal_apres"), pc(nom, "DIFF ms|egal_apres - ref|egal_apres"), pc(nom, "ref|retour"), pc(nom, "ref|meneur_t2_gagne")))
    for a in ("H1",):
        nom = "e5_H1H1"
        lancer(nom, {"joueurs": ["H1", "H1"], "variantes": [("ref", R(2)), ("ms", R(2, mort_subite=True))]}, N)
        print("H1 contre H1 | nul %s (mort subite %s) | egal. apres %s" % (pc(nom, "ref|nul"), pc(nom, "ms|nul"), pc(nom, "ref|egal_apres")))
    for p in ("P2", "P4", "H1"):
        nom = "e5_%s_H5" % p
        lancer(nom, {"joueurs": [p, "H5s"], "variantes": [("ref", R(2)), ("sans2", R(2, crit2=False))]}, N)
        print("%s contre H5s | avec 2e critere %s | sans %s" % (p, pc(nom, "ref|joueur0"), pc(nom, "sans2|joueur0")))

    print("\n== ETAPE 6 : valeur a l'honneur (population ; differences appariees sur les memes donnes)")
    V = [("ref", {}), ("des", dict(honneur="tous")), ("Dr", dict(honneur="tous", bonus="D")), ("Dt", dict(honneur="tous", bonus="D", honneur_mode="tirage")),
         ("E", dict(honneur="tour2", bonus="D")), ("B", dict(honneur="tous", bonus="B")), ("C", dict(honneur="tous", bonus="C")), ("G", dict(propositions=3))]
    for n in (2, 3, 4):
        nom = "e6_pop_%d" % n
        diffs = [(v + "|egal_apres", "ref|egal_apres") for v, _ in V[1:]] + [(v + "|detenteur_adv", "des|detenteur_adv") for v, _ in V[2:7]]
        lancer(nom, {"joueurs": ["pop"] * n, "variantes": [(v, R(n, **kw)) for v, kw in V], "diffs": diffs}, N)
        print("%dj" % n)
        for v, _ in V[1:]:
            extra = ""
            if v in ("Dr", "Dt", "E", "B", "C"):
                extra = " | avantage detenteur (vs designation sans bonus) %s | parties modifiees %s" % (pc(nom, "DIFF %s|detenteur_adv - des|detenteur_adv" % v), pc(nom, v + "|modif_bonus"))
            if v == "G":
                extra = " | bluffs forces/partie %.3f" % val(nom, "G|forces")["moy"]
            print("   %-3s egalites %s (diff %s)%s" % (v, pc(nom, v + "|egal_apres"), pc(nom, "DIFF %s|egal_apres - ref|egal_apres" % v), extra))
    for lab, j in (("habilete H5s-H1", ["H5s", "H1"]), ("X2-H5", ["X2", "H5"]), ("X3-H5", ["X3", "H5"]), ("X2-H5s", ["X2", "H5s"]), ("X3-H5s", ["X3", "H5s"])):
        nom = "e6_%s" % lab.replace(" ", "_")
        lancer(nom, {"joueurs": j, "variantes": [(v, R(2, **kw)) for v, kw in V], "diffs": [(v + "|joueur0", "ref|joueur0") for v, _ in V[1:]]}, N)
        print("%-16s " % lab + " ".join("%s %s" % (v, "%.1f" % (100 * val(nom, v + "|joueur0")["moy"])) for v, _ in V) + "   (diff Dr %s, E %s)" % (pc(nom, "DIFF Dr|joueur0 - ref|joueur0"), pc(nom, "DIFF E|joueur0 - ref|joueur0")))

    print("\n== ETAPE 7 : paquet de 24, donne encadree, mains echangees, poids de la main (duel)")
    W = [("p32", {}), ("p24", dict(copies=3)), ("enc", dict(encadree=True))]
    for lab, j in (("pop", ["pop", "pop"]), ("H5s-H1", ["H5s", "H1"]), ("H5-H5", ["H5", "H5"]), ("H5s-H5s", ["H5s", "H5s"]), ("H1-H1", ["H1", "H1"])):
        nom = "e7_%s" % lab
        lancer(nom, {"joueurs": j, "variantes": [(v, R(2, **kw)) for v, kw in W], "poids_main": True, "mains_echangees": True,
                     "diffs": [(v + "|egal_apres", "p32|egal_apres") for v, _ in W[1:]] + [(v + "|joueur0", "p32|joueur0") for v, _ in W[1:]]}, N)
        for v, _ in W:
            print("%-8s %-4s | joueur0 %s | egal. apres %s | nul %s | meme main gagnante %s | serie de 2 a mains echangees : joueur0 %s, egal. %s" % (
                lab, v, pc(nom, v + "|joueur0"), pc(nom, v + "|egal_apres"), pc(nom, v + "|nul"), pc(nom, v + "|meme_main"), pc(nom, v + "|serie2_joueur0"), pc(nom, v + "|serie2_egal")))

    print("\n== ETAPE 9 : robustesse (regle de reference) ")
    for n in (2, 3, 4):
        for x in ("X1", "X6", "P1", "P2", "P3", "P4", "H0"):
            nom = "e9_%s_%d" % (x, n)
            lancer(nom, {"joueurs": [x] + ["H5s"] * (n - 1), "variantes": [("r", R(n))]}, N)
            print("%dj %s contre H5s | part %s (equitable %.1f) | exp/partie %.2f | arret %s" % (n, x, pc(nom, "r|joueur0"), 100 / n, val(nom, "r|exp")["moy"], pc(nom, "r|arret")))
    for adv in ("H0", "H1", "H5", "H5s", "P1", "P2", "P3", "P4"):
        nom = "e9_H6_%s" % adv
        lancer(nom, {"joueurs": ["H6", adv], "variantes": [("r", R(2))]}, N, fonction=serie_adaptative)
        print("H6 (series de 5) contre %-4s %s" % (adv, pc(nom, "H6_serie5")))
