# B1 bis - 6. Expirations : decisions successives (enumeration), joueurs honnetes lents ou instables, regle d'exclusion, abus X1/X6
import sys
from bluff import Regles, offsets, TOURS
from bis_sim import lancer, v, pc
N = int(sys.argv[1]) if len(sys.argv) > 1 else 10000
BASE = dict(decideur="tournant", premier="tours", expiration="croire", ms="B")


def sequence(n, premier, partie):
    R = Regles(n=n, **{k: BASE[k] for k in ("decideur", "premier")})
    off = offsets(R, partie)
    seq = []
    for t in range(TOURS):
        s = (premier + t) % n
        for k in range(n):
            a = (s + k) % n
            seq.append((a, "A"))
            seq.append(((a + off[t]) % n, "D"))
    return seq


def enumerer():
    print("== Decisions successives (enumeration des sequences, regle retenue, sans mort subite)")
    for n in (2, 3, 4):
        cas = 0; joueurs_dd = 0; immediats = 0; total = 0
        for premier in range(n):
            for partie in (0, 1):
                seq = sequence(n, premier, partie)
                for j in range(n):
                    propres = [x[1] for x in seq if x[0] == j]
                    total += 1
                    dd = sum(1 for i in range(1, len(propres)) if propres[i] == "D" and propres[i - 1] == "D")
                    if dd:
                        joueurs_dd += 1
                    cas += dd
                for i in range(1, len(seq)):
                    if seq[i][1] == "D" and seq[i - 2 if i >= 2 else 0][1] == "D" and seq[i][0] == seq[i - 2][0] and i >= 2:
                        immediats += 1
        print("%dj : joueurs ayant au moins deux decisions de suite (sans annonce entre) : %d / %d situations ; paires D-D par partie et par joueur : %.2f ; meme decideur sur deux annonces consecutives : %d sur %d parties" % (
            n, joueurs_dd, total, cas / total, immediats, 2 * n))


if __name__ == "__main__":
    enumerer()
    print("== Joueur honnete perturbe (base H5s) contre H5s : exclusion, part de victoire, duree (regle 2c3t = 2 consecutives ou 3 cumulees ; 3t = 3 cumulees)")
    for n in (2, 3, 4):
        ref = "exb_ref_%d" % n
        lancer(ref, {"joueurs": ["H5s"] * n, "durees": ["typique"], "variantes": [("r", dict(BASE, n=n))]}, N)
        print("%dj reference : part %s | duree moy %.0f s p95 %.0f s" % (n, pc(ref, "r|joueur0"), v(ref, "DUREE r|typique")["moy"], v(ref, "DUREE r|typique")["p95"]))
        for mode in ("lent", "instable"):
            for p in (0.02, 0.05, 0.10, 0.20):
                nom = "exb_%s_%s_%d" % (mode, p, n)
                lancer(nom, {"joueurs": ["H5s~%s%s" % (mode, p)] + ["H5s"] * (n - 1), "durees": ["typique"],
                             "variantes": [("c", dict(BASE, n=n)), ("t", dict(BASE, n=n, exclusion="3t"))]}, N)
                print("%dj %-8s %4.0f %% | exclu 2c3t %s / 3t %s | part 2c3t %s / 3t %s (equitable %.1f) | duree p95 %.0f s" % (
                    n, mode, 100 * p, pc(nom, "c|exclu_perturbe"), pc(nom, "t|exclu_perturbe"), pc(nom, "c|joueur0"), pc(nom, "t|joueur0"), 100 / n,
                    v(nom, "DUREE c|typique")["p95"]), flush=True)
    print("== Abus : X1 (laisse expirer ses 2 premieres decisions) et X6 (inactif), regle 2c3t contre 3t")
    for n in (2, 3, 4):
        for x in ("X1", "X6"):
            nom = "exb_%s_%d" % (x, n)
            lancer(nom, {"joueurs": [x] + ["H5s"] * (n - 1), "durees": ["typique"],
                         "variantes": [("c", dict(BASE, n=n)), ("t", dict(BASE, n=n, exclusion="3t"))]}, N)
            print("%dj %s | part 2c3t %s / 3t %s | exclusion %s / %s | expirations par partie %.2f / %.2f | duree moy %.0f / %.0f s" % (
                n, x, pc(nom, "c|joueur0"), pc(nom, "t|joueur0"), pc(nom, "c|exclusion"), pc(nom, "t|exclusion"),
                v(nom, "c|exp")["moy"], v(nom, "t|exp")["moy"], v(nom, "DUREE c|typique")["moy"], v(nom, "DUREE t|typique")["moy"]), flush=True)
