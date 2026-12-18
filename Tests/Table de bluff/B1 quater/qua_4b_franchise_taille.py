# -*- coding: utf-8 -*-
"""B1 quater - 4b. Sensibilite de la franchise selon la taille de la table.

Usage, depuis la copie de travail :   python -I -B qua_4b_franchise_taille.py [N] [H]
Ecrit resultats/franchise_taille_qua.json.

Constat de qua_4_economie.py : une franchise fixe de 3 000 Credits vaut 20 victoires en duel, 8,8 a trois joueurs et
5 a quatre. Elle corrige donc surtout le duel. On mesure ici, pour chaque taille de table, ce que coutent aux joueurs
honnetes et ce que rapportent aux complices « naifs » plusieurs niveaux de franchise, du plus strict (0 = P6) au plus
large (plafond seul, sans O4r). Le plafond de travail reste a 6 500 dans tous les cas : un groupe complice informe y
arrive quelle que soit la franchise (voir qua_4_economie.py, section 5).
Memes echantillons et memes graines que qua_4_economie.py. Hypotheses de travail : rien n'est valide."""
import json
import os
import sys
import time

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)

import eco_ter as E          # noqa: E402
import ter_2_k64 as K        # noqa: E402
import qua_4_economie as Q   # noqa: E402

NIVEAUX_F = [0, 2000, 3000, 4000, 5000, None]     # None = plafond seul (aucun O4r)


def prot(F):
    if F is None:
        return Q.P9
    if F == 0:
        return Q.P6
    return E.protection("franchise %d + plafond 6 500" % F, "B", Q.O4R, plafond=(Q.CAP, 0.0), franchise=F)


def nom(F):
    return "plafond seul" if F is None else ("P6 (franchise 0)" if F == 0 else "franchise %d" % F)


if __name__ == "__main__":
    N = int(sys.argv[1]) if len(sys.argv) > 1 else 6000
    H = int(sys.argv[2]) if len(sys.argv) > 2 else 300
    t00 = time.time()
    out = {"_N": N, "_H": H, "niveaux_franchise": [nom(F) for F in NIVEAUX_F], "plafond_travail": Q.CAP,
           "_note": "Hypotheses de travail. Ecarts en % par rapport a la protection B seule (sans anti-entente)."}
    ech = {x[0]: Q.ech_honnete(i, N) for i, x in enumerate(Q.HON)}
    hon = {}
    abus = {}
    for n in (2, 3, 4):
        print("== Tables de %d joueurs" % n)
        print("   Joueurs honnetes : ecart du compte suivi avec B seul (1re heure typique / 1re heure rapide / 2e heure typique / 2e heure rapide)")
        print("   %-24s %s" % ("", " | ".join("%-25s" % nom(F) for F in NIVEAUX_F)))
        moy = {nom(F): [] for F in NIVEAUX_F}
        for cle, lib, profils, nn, compl, serie, suivi in Q.HON:
            if nn != n:
                continue
            ref = {}
            for ry in ("typique", "rapide"):
                sc = {"n": n, "ech": ech[cle], "rythme": ry}
                ref[("h1", ry)] = E.moyenne(sc, Q.GR, Q.B, K.SEUILS[n], H=H, graine=1)["brut"][suivi]
                ref[("h2", ry)] = E.moyenne(sc, Q.GR, Q.B, K.SEUILS[n], H=H, graine=2, duree=7200.0, mesure=3600.0)["brut"][suivi]
            lig = {"libelle": lib, "B": {"%s|%s" % k: round(v, 1) for k, v in ref.items()}}
            txt = []
            for F in NIVEAUX_F:
                p = prot(F)
                v = {}
                for ry in ("typique", "rapide"):
                    sc = {"n": n, "ech": ech[cle], "rythme": ry}
                    a1 = E.moyenne(sc, Q.GR, p, K.SEUILS[n], H=H, graine=1)
                    a2 = E.moyenne(sc, Q.GR, p, K.SEUILS[n], H=H, graine=2, duree=7200.0, mesure=3600.0)
                    v["h1|" + ry] = {"brut": round(a1["brut"][suivi], 1), "ecart_pct": round(Q.pct(a1["brut"][suivi], ref[("h1", ry)]), 2),
                                     "heures_touchees": round(a1["heures_touchees"][suivi], 4)}
                    v["h2|" + ry] = {"brut": round(a2["brut"][suivi], 1), "ecart_pct": round(Q.pct(a2["brut"][suivi], ref[("h2", ry)]), 2),
                                     "heures_touchees": round(a2["heures_touchees"][suivi], 4)}
                lig[nom(F)] = v
                e = [v[k]["ecart_pct"] for k in ("h1|typique", "h1|rapide", "h2|typique", "h2|rapide")]
                moy[nom(F)].append(e)
                txt.append("%5.1f %5.1f %5.1f %5.1f  " % tuple(e))
            hon[cle] = lig
            print("   %-24s %s" % (cle, " | ".join(txt)), flush=True)
        # moyenne simple des ecarts sur les scenarios de cette taille (lecture d'ensemble, pas une ponderation de population)
        m = {k: [round(sum(x[j] for x in v) / len(v), 2) for j in range(4)] for k, v in moy.items()}
        pire = {k: round(min(min(x) for x in v), 1) for k, v in moy.items()}
        out["moyenne_%dj" % n] = m
        out["pire_%dj" % n] = pire
        print("   %-24s %s" % ("moyenne simple", " | ".join("%5.1f %5.1f %5.1f %5.1f  " % tuple(m[nom(F)]) for F in NIVEAUX_F)))
        print("   %-24s %s" % ("pire cas", " | ".join("%-25s" % ("%5.1f" % pire[nom(F)]) for F in NIVEAUX_F)))
        print("   Complices « naifs » (au seuil de duree, 1re heure) : compte le mieux paye / total du groupe")
        motifs = K.abus_nommes(n)
        for cle in ("sens_unique", "victoires_egalites", "partage_a_deux", "partage_a_trois", "deux_principaux", "sous_seuil_89"):
            if cle not in motifs:
                continue
            lig = {"libelle": motifs[cle][0]}
            txt = []
            for F in NIVEAUX_F:
                r = K.jouer_motif(n, motifs[cle][1], prot(F), "seuil")
                lig[nom(F)] = {"max": round(max(r["brut"])), "groupe": round(sum(r["brut"])), "rapport_125": round(max(r["brut"]) / Q.REF[n], 2)}
                txt.append("%5.0f /%6.0f (x%.2f)    " % (max(r["brut"]), sum(r["brut"]), max(r["brut"]) / Q.REF[n]))
            abus["%d|%s" % (n, cle)] = lig
            print("   %-24s %s" % (cle, " | ".join(txt)), flush=True)
    out["honnetes"] = hon
    out["abus"] = abus
    out["_duree_s"] = round(time.time() - t00, 1)
    with open(os.path.join(Q.RES, "franchise_taille_qua.json"), "w", encoding="utf-8") as f:
        json.dump(out, f, ensure_ascii=False, indent=1)
    print("== Termine en %.0f s : resultats/franchise_taille_qua.json" % (time.time() - t00))
