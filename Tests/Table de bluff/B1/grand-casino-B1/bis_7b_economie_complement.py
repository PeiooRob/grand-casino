# -*- coding: utf-8 -*-
"""B1 bis - 7 (complement) : O4 se contourne en rendant une victoire de temps en temps, et les protections de rythme
rendent l'attente rentable juste au-dessus du seuil. On teste O4r (sens unique RELATIF : a partir de la 5e victoire contre
un meme adversaire dans l'heure, si elle represente au moins 85 % des parties decidees entre eux -> x0,25), le contournement
(S10 : nourrissage a 90 %), et les faux positifs sur les joueurs honnetes. Reutilise le modele de bis_7_economie."""
import json, os, random, sys
import bis_7_economie as E

_orig = E.mult_collusion


def mult_collusion(prot, gagnant, battus, etat, n):
    if prot.startswith("O4r") and battus:  # "O4r:k:r" : a partir de la k-ieme victoire, si elles font >= r des parties decidees
        parts = prot.split(":")
        k, r = int(parts[1]), float(parts[2])
        mult = float(parts[3]) if len(parts) > 3 else 0.25
        ms = []
        for o in battus:
            w = etat["vict"][(gagnant, o)] + 1  # cette victoire comprise
            l = etat["vict"][(o, gagnant)]
            ms.append(mult if (w >= k and w / (w + l) >= r) else 1.0)
        return sum(ms) / len(ms)
    return _orig(prot, gagnant, battus, etat, n)


E.mult_collusion = mult_collusion

if __name__ == "__main__":
    N = int(sys.argv[1]) if len(sys.argv) > 1 else 6000
    eco = json.load(open(os.path.join(E.RES, "economie_bis.json"), encoding="utf-8"))
    seuils = {int(k): v for k, v in eco["seuils"].items()}
    ech2 = E.echantillon(["H2", "H4", "H5s", "H1"][:2], 2, N, graine0=100000)
    abus2 = E.echantillon(["P1"] * 2, 2, 2000, rythmes=("abus",), graine0=91000 * 2)
    sc = {}
    e = E.echantillon(["H5s", "H5s"], 2, N, graine0=1); sc["S1 deux amis honnetes (duel)"] = {"n": 2, "ech": e, "rythme": "typique"}
    e = E.echantillon(["H5s", "H1"], 2, N, graine0=2); sc["S2 niveaux tres differents (H5s-H1)"] = {"n": 2, "ech": e, "rythme": "typique"}
    e = E.echantillon(["H6", "H1"], 2, N, graine0=7); sc["S2b niveaux tres differents (H6-H1, 1re partie)"] = {"n": 2, "ech": e, "rythme": "typique"}
    e = E.echantillon(["H5s", "H1", "H1", "H1"], 4, N, graine0=3); sc["S3 experimente contre 3 debutants (4j)"] = {"n": 4, "ech": e, "rythme": "typique"}
    e = E.echantillon(["H5s", "H5s"], 2, N, graine0=6); sc["S8 deux joueurs honnetes RAPIDES"] = {"n": 2, "ech": e, "rythme": "rapide"}
    r = random.Random(4242)
    f90 = [("seul", ((0,) if r.random() < 0.9 else (1,)), x[2]) for x in abus2]
    sc["S10 nourrissage deguise (90 %), juste au-dessus du seuil"] = {"n": 2, "ech": f90, "rythme": "abus", "attente": seuils[2] + 0.5}
    f90t = [("seul", ((0,) if r.random() < 0.9 else (1,)), x[2]) for x in ech2]
    sc["S10b nourrissage deguise (90 %), rythme typique"] = {"n": 2, "ech": f90t, "rythme": "typique"}
    sc["S4b nourrissage a sens unique, vitesse max"] = {"n": 2, "ech": [("seul", (0,), {"abus": x[2]["abus"], "typique": x[2]["abus"]}) for x in abus2], "rythme": "abus"}
    sc["S9 deux comptes alternes qui attendent jusqu'au seuil"] = {"n": 2, "ech": [("seul", (i % 2,), x[2]) for i, x in enumerate(abus2)], "rythme": "abus", "attente": seuils[2] + 0.5}
    abus4 = E.echantillon(["P1"] * 4, 4, 2000, rythmes=("abus",), graine0=91000 * 4)
    sc["S5 table de 4 complices, un principal gagne tout, vitesse max"] = {"n": 4, "ech": [("seul", (0,), {"abus": x[2]["abus"], "typique": x[2]["abus"]}) for x in abus4], "rythme": "abus"}
    sc["S5b table de 4 complices, principal, juste au-dessus du seuil"] = {"n": 4, "ech": [("seul", (0,), {"abus": x[2]["abus"], "typique": x[2]["abus"]}) for x in abus4], "rythme": "abus", "attente": seuils[4] + 0.5}
    e = E.echantillon(["X4", "X4", "H5s"], 3, N, complices=(0, 1), graine0=4); sc["S6 joueur honnete (compte 2) face a une paire complice (3j)"] = {"n": 3, "ech": e, "rythme": "typique"}
    e = E.echantillon(["H2", "H4", "H5s"], 3, N, graine0=5); sc["S7 serveur peu peuple : les 3 memes joueurs (3j)"] = {"n": 3, "ech": e, "rythme": "typique"}
    PROTS = [("aucune", "aucune"), ("B", "aucune"), ("C", "aucune"), ("C", "O4"), ("B", "O4r:5:0.85"), ("B", "O4r:6:0.9"), ("B", "O4r:8:0.9"), ("C", "O4r:6:0.9"), ("B", "O4r:6:0.9:0.1")]
    out = {}
    print("== Grille 150/340/600 : compte 0 brut / verse / XP ; victoires (plein tarif) ; serie perso max | moyenne par compte brut / verse")
    for nom, s in sc.items():
        print("   " + nom)
        for pr, pc_ in PROTS:
            a = E.moyenne_heures(s, "150/340/600", pr, pc_, seuils[s["n"]])
            lab = "+".join(x for x in (pr, pc_) if x != "aucune") or "sans protection"
            nn = s["n"]
            out["%s|%s" % (nom, lab)] = {"brut0": a["brut"][0], "verse0": a["verse"][0], "xp0": a["xp"][0], "vict0": a["vict"][0],
                                         "vict_plein0": a["vict_plein"][0], "serie0": a["serie_max"][0], "brut_moy": sum(a["brut"]) / nn,
                                         "verse_moy": sum(a["verse"]) / nn, "parties": a["parties"]}
            print("      %-16s | %6.0f / %6.0f / %5.0f XP ; %4.1f vict. (%4.1f) ; serie %4.1f | par compte %6.0f / %6.0f | %4.1f parties" % (
                lab, a["brut"][0], a["verse"][0], a["xp"][0], a["vict"][0], a["vict_plein"][0], a["serie_max"][0], sum(a["brut"]) / nn, sum(a["verse"]) / nn, a["parties"]), flush=True)
    print("== Rentabilite d'attendre (nourrissage deguise a 90 %, compte principal, Credits verses par heure)")
    courbe = {}
    for pr, pc_ in (("aucune", "aucune"), ("B", "aucune"), ("C", "O4"), ("C", "O4r:6:0.9"), ("B", "O4r:6:0.9"), ("B", "O4r:6:0.9:0.1")):
        lab = "+".join(x for x in (pr, pc_) if x != "aucune") or "sans protection"
        ligne = []
        rr = random.Random(99)
        for dmin in (40, 50, 60, 70, 80, 100, 120, 150):
            s = {"n": 2, "ech": [("seul", ((0,) if rr.random() < 0.9 else (1,)), {"abus": dmin, "typique": dmin}) for _ in range(400)], "rythme": "abus"}
            a = E.moyenne_heures(s, "150/340/600", pr, pc_, seuils[2], H=200)
            ligne.append((dmin, a["verse"][0]))
        courbe[lab] = ligne
        print("   %-16s " % lab + " | ".join("%d s : %5.0f" % (dm, x) for dm, x in ligne), flush=True)
    out["courbe_nourrissage90"] = courbe
    with open(os.path.join(E.RES, "economie_bis_complement.json"), "w", encoding="utf-8") as f:
        json.dump(out, f, ensure_ascii=False, indent=1, default=str)
