# -*- coding: utf-8 -*-
"""B1 ter - 2. Correctif K-64 : comparaison chiffree de plusieurs protections des recompenses partagees.

Usage, depuis le dossier « B1 ter » :   python ter_2_k64.py [N] [H]
  N = parties simulees par scenario honnete (6000 par defaut) ; H = heures simulees par cas (300 par defaut).
Ecrit resultats/k64_protections.json et affiche un journal lisible.

Situations etudiees (demande du 17/12/2026) : egalites legitimes entre joueurs honnetes ; deux amis jouant regulierement
ensemble ; plusieurs comptes complices ; alternance volontaire entre victoires et egalites ; ententes a trois et quatre ;
taux de victoire maintenus sous le seuil de detection ; changement de table, reconnexion et changement de serveur ;
joueurs experimentes affrontant des debutants.

Les seuils du protocole (cible de 6 500 Credits bruts par heure et par compte ; abus <= 1,25 fois le rendement legitime
d'un experimente a la meme table) ne sont pas modifies. Les parametres des protections sont ceux de B1 bis (6 victoires,
90 %, x0,1) ou sont presentes avec leur sensibilite."""
import json
import os
import sys
import time

import eco_ter as E
from bis_sim import RES, pctl

ICI = os.path.dirname(os.path.abspath(__file__))
GR = "150/340/600"
import chemins  # noqa: E402  (B1 quater : fichiers de B1 bis, copie locale ou ../B1 ter/reference/)
with open(os.path.join(chemins.REFERENCE, "economie_bis.json"), encoding="utf-8") as f:
    _eco = json.load(f)
SEUILS = {int(k): v for k, v in _eco["seuils"].items()}        # seuils « anormalement rapide » de B1 bis (inchanges)
VMAX = {int(k): v for k, v in _eco["abus_duree"].items()}      # duree d'une partie a vitesse maximale (B1 bis)

PROTS = [
    E.protection("P0 B + O4r de B1 bis (partages non proteges)", "B", "O4r:6:0.9:0.1", compat=True),
    E.protection("P1 B + O4r etendu aux partages (6 ; 90 % ; x0,1)", "B", "O4r:6:0.9:0.1"),
    E.protection("P2 B + O4r etendu, plus strict (5 ; 85 % ; x0,1)", "B", "O4r:5:0.85:0.1"),
    E.protection("P3 B + O4r progressif (6 ; de 75 a 90 % ; x0,1)", "B", "O4p:6:0.75:0.9:0.1"),
    E.protection("P4 B + avance nette plafonnee (1 500 Credits ; x0,1)", "B", "AN:1500:0.1"),
    E.protection("P5 P1 + plafond de la table (6 500 bruts ; puis x0,1)", "B", "O4r:6:0.9:0.1", plafond=(6500, 0.1)),
    E.protection("P6 P1 + plafond strict de la table (6 500 bruts ; puis 0)", "B", "O4r:6:0.9:0.1", plafond=(6500, 0.0)),
    E.protection("P7 P3 + plafond strict de la table (6 500 bruts ; puis 0)", "B", "O4p:6:0.75:0.9:0.1", plafond=(6500, 0.0)),
]
SANS = E.protection("sans protection", "aucune", "aucune", compat=True)
B_SEUL = E.protection("B seul", "B", "aucune")
SENSIBILITE = [
    E.protection("O4r etendu 6 ; 90 % ; x0,25", "B", "O4r:6:0.9:0.25"),
    E.protection("O4r etendu 8 ; 90 % ; x0,1", "B", "O4r:8:0.9:0.1"),
    E.protection("O4r progressif 6 ; 70-90 %", "B", "O4p:6:0.7:0.9:0.1"),
    E.protection("O4r progressif 6 ; 80-90 %", "B", "O4p:6:0.8:0.9:0.1"),
    E.protection("O4r progressif 6 ; 75-95 %", "B", "O4p:6:0.75:0.95:0.1"),
    E.protection("avance nette 900", "B", "AN:900:0.1"),
    E.protection("avance nette 2 400", "B", "AN:2400:0.1"),
    E.protection("P1 + plafond table 6 000 strict", "B", "O4r:6:0.9:0.1", plafond=(6000, 0.0)),
    E.protection("P1 + plafond table 8 000 strict", "B", "O4r:6:0.9:0.1", plafond=(8000, 0.0)),
]


def resume(a, n, sieges=None):
    sieges = range(n) if sieges is None else sieges
    return {"brut": [round(a["brut"][i], 1) for i in sieges], "ic_brut": [round(a["ic_brut"][i], 1) for i in sieges],
            "verse": [round(a["verse"][i], 1) for i in sieges], "xp": [round(a["xp"][i], 1) for i in sieges],
            "vict": [round(a["vict"][i], 2) for i in sieges], "vict_plein": [round(a["vict_plein"][i], 2) for i in sieges],
            "vict_m1": [round(a["vict_m1"][i], 2) for i in sieges], "vict_m2": [round(a["vict_m2"][i], 2) for i in sieges],
            "serie_max": [round(a["serie_max"][i], 2) for i in sieges], "serie_neutre": [round(a["serie_neutre"][i], 2) for i in sieges],
            "partages": [round(a["partages"][i], 2) for i in sieges], "partages_reduits": [round(a["partages_reduits"][i], 3) for i in sieges],
            "perte_entente": [round(a["perte_entente"][i], 1) for i in sieges], "perte_plafond": [round(a["perte_plafond"][i], 1) for i in sieges],
            "perte_rythme": [round(a["perte_rythme"][i], 1) for i in sieges], "base": [round(a["base"][i], 1) for i in sieges],
            "heures_touchees": [round(a["heures_touchees"][i], 4) for i in sieges], "parties": round(a["parties"], 2)}


# ------------------------------------------------------------------ scenarios honnetes
HONNETES = [
    # cle, libelle, profils, n, complices, serie (joueur adaptatif ayant appris), siege suivi
    ("amis_egaux", "Deux amis de meme niveau (duel)", ["H5s", "H5s"], 2, None, False, 0),
    ("amis_moyens", "Deux amis de niveau moyen (duel)", ["H2", "H4"], 2, None, False, 0),
    ("expert_debutant", "Experimente contre un debutant (duel)", ["H5s", "H1"], 2, None, False, 0),
    ("adaptatif_debutant", "Expert qui s'est adapte contre un debutant (duel)", ["H6", "H1"], 2, None, True, 0),
    ("adaptatif_hasard", "Expert qui s'est adapte contre un joueur qui joue au hasard (duel, cas extreme)", ["H6", "H0"], 2, None, True, 0),
    ("expert_2debutants", "Experimente contre 2 debutants (3 joueurs)", ["H5s", "H1", "H1"], 3, None, False, 0),
    ("adaptatif_2debutants", "Expert adapte contre 2 debutants (3 joueurs)", ["H6", "H1", "H1"], 3, None, True, 0),
    ("expert_3debutants", "Experimente contre 3 debutants (4 joueurs)", ["H5s", "H1", "H1", "H1"], 4, None, False, 0),
    ("adaptatif_3debutants", "Expert adapte contre 3 debutants (4 joueurs)", ["H6", "H1", "H1", "H1"], 4, None, True, 0),
    ("trois_habitues", "Serveur peu peuple : les 3 memes joueurs (3 joueurs)", ["H2", "H4", "H5s"], 3, None, False, 2),
    ("quatre_habitues", "Les 4 memes joueurs de niveaux varies (4 joueurs)", ["H1", "H2", "H4", "H5s"], 4, None, False, 3),
    ("amis_table4", "Deux amis experimentes et deux inconnus (4 joueurs)", ["H5s", "H5s", "H2", "H1"], 4, None, False, 0),
    ("honnete_face_paire", "Joueur honnete (siege 2) face a une paire complice (3 joueurs)", ["X4", "X4", "H5s"], 3, (0, 1), False, 2),
]


def echantillons(N):
    ech = {}
    for i, (cle, lib, profils, n, compl, serie, suivi) in enumerate(HONNETES):
        t0 = time.time()
        if serie:
            e = E.echantillon_series(profils, n, max(200, N // 5), graine0=700000 + 10000 * i)
        else:
            e = E.echantillon(profils, n, N, rythmes=("typique", "rapide"), complices=compl, graine0=600000 + 10000 * i)
        ech[cle] = e
        seul = [x for x in e if x[0] == "seul" and x[3] is None]
        part = sum(1 for x in e if x[0] == "partage") / len(e)
        nul = sum(1 for x in e if x[0] == "nul") / len(e)
        reste = sum(1 for x in e if x[0] == "seul" and x[3] is not None)
        vic = [sum(1 for x in seul if x[1][0] == s) / len(e) for s in range(n)]
        print("   %-22s %5d parties (%4.0f s) | victoires par siege %s | partages %4.1f %% | nuls %4.1f %% | part du dernier finaliste : %d" % (
            cle, len(e), time.time() - t0, " ".join("%4.1f" % (100 * v) for v in vic), 100 * part, 100 * nul, reste), flush=True)
    return ech


# ------------------------------------------------------------------ scenarios d'abus (issues choisies par les complices)
def abus_nommes(n):
    """Motifs deterministes. Siege 0 = compte principal ; les autres comptes appartiennent au meme groupe."""
    autres = [(s,) for s in range(1, n)]
    tous = [tuple(range(n))]
    m = {}
    m["sens_unique"] = ("Nourrissage a sens unique : le compte principal gagne tout", [(1, "seul", [(0,)])])
    m["rotation_equitable"] = ("Entente « equitable » : chacun gagne a tour de role", [(1, "seul", [(s,) for s in range(n)])])
    m["partage_tous"] = ("Egalite perpetuelle entre tous les joueurs", [(1, "partage", tous)])
    m["sous_seuil_89"] = ("Nourrissage juste sous 90 % : le principal gagne 8 parties sur 9 contre chaque complice",
                          [(8, "seul", [(0,)]), (n - 1, "seul", autres)])
    m["sous_seuil_80"] = ("Nourrissage a 80 % contre chaque complice", [(4, "seul", [(0,)]), (n - 1, "seul", autres)])
    m["victoires_egalites"] = ("Alternance : une victoire du principal, une egalite du principal avec un complice",
                               [(1, "seul", [(0,)]), (1, "partage", [(0, s) for s in range(1, n)])])
    if n >= 3:
        m["partage_a_deux"] = ("K-64 : egalite perpetuelle entre deux comptes, les autres perdent toujours", [(1, "partage", [(0, 1)])])
        m["deux_principaux"] = ("Deux comptes principaux gagnent a tour de role, les autres perdent toujours", [(1, "seul", [(0,), (1,)])])
        m["victoires_egalites_tous"] = ("Alternance : une victoire du principal, une egalite generale", [(1, "seul", [(0,)]), (1, "partage", tous)])
    if n == 4:
        m["partage_a_trois"] = ("Egalite perpetuelle entre trois comptes, le quatrieme perd toujours", [(1, "partage", [(0, 1, 2)])])
        m["trois_principaux"] = ("Trois comptes gagnent a tour de role, le quatrieme perd toujours", [(1, "seul", [(0,), (1,), (2,)])])
    return m


def grille_adaptative(n):
    """Famille de strategies d'un groupe de n comptes qui veut enrichir le siege 0 (et eventuellement le siege 1).
    Proportions : victoires seules du principal, egalites du principal avec un complice, egalites generales,
    victoires d'un second principal ; le reste = victoires rendues par les complices a tour de role."""
    # pas de 5 %, plus des points juste sous les seuils des protections (90 %, 85 % et 75 % contre chaque complice)
    pas = sorted(set([i / 20.0 for i in range(21)] + [0.74, 0.81, 0.84, 0.89, 0.66, 0.72]))
    autres = [(s,) for s in range(1, n)]
    out = []
    for p in pas:
        for s2 in (0.0, 0.1, 0.2, 0.3, 0.5, 0.7, 1.0):
            for sa in ((0.0, 0.2, 0.4) if n >= 3 else (0.0,)):
                for q in ((0.0, 0.25, 0.5) if n >= 3 else (0.0,)):
                    f = 1.0 - p - s2 - sa - q
                    if f < -1e-9:
                        continue
                    fr = []
                    if p > 0:
                        fr.append((p, "seul", [(0,)]))
                    if s2 > 0:
                        fr.append((s2, "partage", [(0, s) for s in range(1, n)]))
                    if sa > 0:
                        fr.append((sa, "partage", [tuple(range(n))]))
                    if q > 0:
                        fr.append((q, "seul", [(1,)]))
                    if f > 1e-9:
                        fr.append((f, "seul", autres if q == 0 else ([(s,) for s in range(2, n)] or autres)))
                    out.append(({"principal": p, "egalite_a_deux": s2, "egalite_generale": sa, "second": q, "rendues": round(max(f, 0.0), 2)}, fr))
    return out


def jouer_motif(n, fractions, prot, allure, duree=3600.0, mesure=0.0, saut=None, facteur=1.0):
    """`facteur` multiplie le seuil de duree de la protection B (etude de sensibilite seulement)."""
    seuil = SEUILS[n] * facteur
    d = seuil + 0.5 if allure == "seuil" else VMAX[n]
    sc = {"n": n, "motif": E.motif_fractions(n, fractions, 360), "duree": d}
    if saut:
        sc["saut"] = saut
    import random
    return E.session(sc, GR, prot, random.Random(1), seuil, duree, mesure)


if __name__ == "__main__":
    N = int(sys.argv[1]) if len(sys.argv) > 1 else 6000
    H = int(sys.argv[2]) if len(sys.argv) > 2 else 300
    t00 = time.time()
    out = {"_N": N, "_H": H, "seuils_b1bis": SEUILS, "vitesse_max": VMAX, "cible_brut": E.CIBLE_BRUT, "plafond_v2": E.PLAFOND_V2,
           "protections": [p["nom"] for p in PROTS], "regles": E.REGLES, "grille": GR}
    print("== Seuils « anormalement rapide » de B1 bis (inchanges) : %s ; vitesse maximale : %s" % (
        ", ".join("%d j %.1f s" % (n, SEUILS[n]) for n in SEUILS), ", ".join("%d j %.1f s" % (n, VMAX[n]) for n in VMAX)))
    # controle : la meme regle (90 % du 5e centile du rythme rapide legitime) recalculee avec la mort subite A
    recalc = {}
    for n in (2, 3, 4):
        e = E.echantillon(["H2", "H4", "H5s", "H1"][:n], n, N, graine0=50000 * n)
        xs = [x[2]["rapide"] for x in e]
        ty = [x[2]["typique"] for x in e]
        recalc[n] = {"seuil": 0.9 * pctl(xs, .05), "rapide_moy": sum(xs) / len(xs), "typique_moy": sum(ty) / len(ty), "typique_p95": pctl(ty, .95)}
    out["seuils_recalcules_ms_A"] = recalc
    print("   meme regle recalculee avec la mort subite A : %s (ecart < 1 s : les seuils de B1 bis sont gardes)" % ", ".join("%d j %.1f s" % (n, recalc[n]["seuil"]) for n in recalc))

    print("== 1. Scenarios honnetes : issues simulees (moteur corrige, mort subite A, exclusion a 3 expirations)")
    ech = echantillons(N)
    print("== 2. Joueurs honnetes : Credits bruts par heure du compte suivi, sans protection anti-entente (B seul) puis avec chaque protection")
    hon = {}
    for cle, lib, profils, n, compl, serie, suivi in HONNETES:
        for rythme in ("typique", "rapide"):
            sc = {"n": n, "ech": ech[cle], "rythme": rythme}
            ref = E.moyenne(sc, GR, B_SEUL, SEUILS[n], H=H, graine=1)
            sans = E.moyenne(sc, GR, SANS, SEUILS[n], H=H, graine=1)
            ligne = {"libelle": lib, "n": n, "suivi": suivi, "profils": profils, "sans": resume(sans, n), "B seul": resume(ref, n)}
            txt = []
            for p in PROTS + SENSIBILITE:
                a = E.moyenne(sc, GR, p, SEUILS[n], H=H, graine=1)
                ligne[p["nom"]] = resume(a, n)
                if p in PROTS:
                    b0 = ref["brut"][suivi]
                    txt.append("%s %5.0f (%+5.1f %%)" % (p["nom"][:2], a["brut"][suivi], 100 * (a["brut"][suivi] / b0 - 1) if b0 else 0))
            hon["%s|%s" % (cle, rythme)] = ligne
            print("   %-22s %-7s B seul %5.0f ± %3.0f | %s" % (cle, rythme, ref["brut"][suivi], ref["ic_brut"][suivi], " | ".join(txt)), flush=True)
    out["honnetes"] = hon

    print("== 3. Regime etabli (2e heure d'une session de 2 h) pour les joueurs honnetes les plus exposes")
    etabli = {}
    for cle in ("amis_egaux", "expert_debutant", "adaptatif_debutant", "adaptatif_hasard", "expert_3debutants", "adaptatif_3debutants"):
        lib, profils, n, suivi = [(x[1], x[2], x[3], x[6]) for x in HONNETES if x[0] == cle][0]
        for rythme in ("typique", "rapide"):
            sc = {"n": n, "ech": ech[cle], "rythme": rythme}
            ref = E.moyenne(sc, GR, B_SEUL, SEUILS[n], H=H, graine=2, duree=7200.0, mesure=3600.0)
            ligne = {"libelle": lib, "n": n, "suivi": suivi, "B seul": resume(ref, n)}
            txt = []
            for p in PROTS:
                a = E.moyenne(sc, GR, p, SEUILS[n], H=H, graine=2, duree=7200.0, mesure=3600.0)
                ligne[p["nom"]] = resume(a, n)
                txt.append("%s %+5.1f %%" % (p["nom"][:2], 100 * (a["brut"][suivi] / ref["brut"][suivi] - 1)))
            etabli["%s|%s" % (cle, rythme)] = ligne
            print("   %-22s %-7s B seul %5.0f | %s" % (cle, rythme, ref["brut"][suivi], " | ".join(txt)), flush=True)
    out["honnetes_regime_etabli"] = etabli

    print("== 4. Abus nommes : Credits bruts par heure (compte le mieux paye / total de la table), 1re heure, au seuil de duree puis a vitesse maximale")
    ab = {}
    for n in (2, 3, 4):
        for cle, (lib, fr) in abus_nommes(n).items():
            for allure in ("seuil", "vmax"):
                ligne = {"libelle": lib, "n": n}
                txt = []
                for p in [SANS, B_SEUL] + PROTS + SENSIBILITE:
                    r = jouer_motif(n, fr, p, allure)
                    r2 = jouer_motif(n, fr, p, allure, duree=7200.0, mesure=3600.0)
                    ligne[p["nom"]] = {"brut": [round(x, 1) for x in r["brut"]], "verse": [round(x, 1) for x in r["verse"]], "parties": r["parties"],
                                       "vict": r["vict"], "vict_m1": r["vict_m1"], "vict_m2": r["vict_m2"], "serie_max": r["serie_max"],
                                       "serie_neutre": r["serie_neutre"], "xp": [round(x, 1) for x in r["xp"]],
                                       "brut_etabli": [round(x, 1) for x in r2["brut"]], "verse_etabli": [round(x, 1) for x in r2["verse"]]}
                    if p in PROTS:
                        txt.append("%s %5.0f/%5.0f" % (p["nom"][:2], max(r["brut"]), sum(r["brut"])))
                ab["%d|%s|%s" % (n, cle, allure)] = ligne
                print("   %dj %-24s %-5s sans %5.0f | B %5.0f | %s" % (n, cle, allure, max(ligne["sans protection"]["brut"]), max(ligne["B seul"]["brut"]), " | ".join(txt)), flush=True)
    out["abus"] = ab

    print("== 5. Adversaire adaptatif : meilleur gain du compte le mieux paye, pour chaque protection, sur une grille de strategies (au seuil de duree)")
    adapt = {}
    for n in (2, 3, 4):
        gr = grille_adaptative(n)
        for p in [B_SEUL] + PROTS + SENSIBILITE:
            best = None
            best2 = None
            for desc, fr in gr:
                r = jouer_motif(n, fr, p, "seuil")
                x = max(r["brut"])
                if best is None or x > best[0] + 1e-9:
                    best = (x, desc, [round(v) for v in r["brut"]], [round(v) for v in r["verse"]])
                r2 = jouer_motif(n, fr, p, "seuil", duree=7200.0, mesure=3600.0)
                x2 = max(r2["brut"])
                if best2 is None or x2 > best2[0] + 1e-9:
                    best2 = (x2, desc, [round(v) for v in r2["brut"]], [round(v) for v in r2["verse"]])
            adapt["%d|%s" % (n, p["nom"])] = {"heure1": {"brut_max": round(best[0]), "strategie": best[1], "brut": best[2], "verse": best[3]},
                                              "etabli": {"brut_max": round(best2[0]), "strategie": best2[1], "brut": best2[2], "verse": best2[3]},
                                              "strategies": len(gr)}
            print("   %dj %-58s 1re heure %6.0f bruts (verse %5.0f) %s | regime etabli %6.0f (verse %5.0f)" % (
                n, p["nom"], best[0], max(best[3]), {k: v for k, v in best[1].items() if v}, best2[0], max(best2[3])), flush=True)
    out["adaptatif"] = adapt

    print("== 6. Changement de serveur, reconnexion et rotation de comptes (nourrissage a sens unique, au seuil de duree)")
    dep = {}
    for n in (2, 4):
        fr = [(1, "seul", [(0,)])]
        cas = {"aucun deplacement": None,
               "changement de serveur toutes les 5 parties (60 s perdues)": {"toutes": 5, "cout": 60.0, "quoi": "serveur"},
               "nouveaux comptes complices toutes les 5 parties (60 s perdues)": {"toutes": 5, "cout": 60.0, "quoi": "comptes", "sieges": list(range(1, n))}}
        for nom_cas, saut in cas.items():
            for p in [PROTS[1], PROTS[3], PROTS[4], PROTS[6]]:
                for mem in ("profil", "serveur"):
                    q = dict(p, memoire=mem)
                    r = jouer_motif(n, fr, q, "seuil", saut=saut)
                    dep["%d|%s|%s|%s" % (n, nom_cas, p["nom"], mem)] = {"brut0": round(r["brut"][0]), "verse0": round(r["verse"][0]), "parties": r["parties"]}
                    print("   %dj %-62s %-52s compteurs : %-7s -> %6.0f bruts (verse %5.0f), %d parties" % (n, nom_cas, p["nom"][:52], mem, r["brut"][0], r["verse"][0], r["parties"]), flush=True)
    out["deplacements"] = dep

    print("== 7. Sensibilite au seuil de duree de la protection B (P1 ; le seuil de B1 bis est multiplie par un facteur ; etude seulement)")
    sens = {}
    p1 = PROTS[1]
    for facteur in (1.0, 1.15, 1.3, 1.5):
        for n in (2, 3, 4):
            rot = jouer_motif(n, [(1, "seul", [(s,) for s in range(n)])], p1, "seuil", facteur=facteur)
            best = 0.0
            for desc, fr in grille_adaptative(n):
                best = max(best, max(jouer_motif(n, fr, p1, "seuil", facteur=facteur)["brut"]))
            lig = {"seuil_s": round(SEUILS[n] * facteur, 1), "rotation_equitable": round(max(rot["brut"])), "adaptatif_max": round(best), "honnetes": {}}
            for cle in ("amis_egaux", "expert_debutant", "expert_2debutants", "expert_3debutants", "quatre_habitues", "trois_habitues"):
                lib, profils, nn, suivi = [(x[1], x[2], x[3], x[6]) for x in HONNETES if x[0] == cle][0]
                if nn != n:
                    continue
                for rythme in ("typique", "rapide"):
                    a = E.moyenne({"n": n, "ech": ech[cle], "rythme": rythme}, GR, p1, SEUILS[n] * facteur, H=H, graine=1)
                    lig["honnetes"]["%s|%s" % (cle, rythme)] = round(a["brut"][suivi], 1)
            sens["%s|%d" % (facteur, n)] = lig
            print("   seuil x %.2f, %d j (%.0f s) : rotation equitable %5.0f par compte ; adversaire adaptatif %6.0f ; honnetes %s" % (
                facteur, n, SEUILS[n] * facteur, lig["rotation_equitable"], best, " ; ".join("%s %.0f" % (k, v) for k, v in lig["honnetes"].items())), flush=True)
    out["sensibilite_seuil_B"] = sens

    out["_duree_s"] = round(time.time() - t00, 1)
    with open(os.path.join(RES, "k64_protections.json"), "w", encoding="utf-8") as f:
        json.dump(out, f, ensure_ascii=False, indent=1, default=str)
    print("== Termine en %.0f s : resultats/k64_protections.json" % (time.time() - t00))
