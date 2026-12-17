# -*- coding: utf-8 -*-
"""B1 ter - 3. Nouvelle campagne de simulations (configuration de travail PROVISOIRE, moteur corrige).

Usage, depuis le dossier « B1 ter » :   python ter_3_campagne.py [echelle] [processus]
  echelle = 1.0 par defaut (taille des echantillons) ; 0.1 pour un essai rapide.

Configuration de travail (hypotheses du 17/12/2026, NON validees) :
  mort subite A (un tour supplementaire) ; exclusion a trois expirations cumulees ; decideur tournant ; premier
  annonceur tournant entre les tours ; decision expiree = « croire » ; joker de defi a 3 joueurs compare a son absence ;
  references H5s (habilete), H6 (adaptation), H5 (comparaison).
Les seuils du protocole (transmission C1-C15, § 8.3) sont repris tels quels : aucun n'est modifie.

Tout est SIMULE hors du jeu (Python). Rien n'est mesure sur de vrais joueurs.
Resultats : resultats/campagne/*.json (une etude par fichier) et resultats/campagne_synthese.json."""
import json
import os
import random
import sys
import time
from collections import defaultdict
from multiprocessing import Pool

import bis_sim
from bis_sim import lancer, w_partie, w_serie, parts
from bluff import Regles, donner, jouer, fabrique, Partie, Complice, Experimente, NV

ICI = os.path.dirname(os.path.abspath(__file__))
SORTIE = os.path.join(ICI, "resultats", "campagne")
HIST = os.path.join(ICI, "..", "B1", "grand-casino-B1", "resultats_bis")   # LU SEULEMENT
REF = dict(decideur="tournant", premier="tours", expiration="croire", ms="A", exclusion="3t")
JOKER = dict(defi3="joker")
DUR = ["typique", "rapide", "lent"]

# Seuils du protocole (transmission C1-C15, § 8.3), repris sans modification.
SEUILS_PROTOCOLE = {
    "habilete_H5_H1": {"cible": [62, 75], "rejet": [58, 80], "unite": "% de victoires de l'experimente contre le debutant prudent, en duel"},
    "sieges": {"cible_max": 1.5, "rejet": 3.0, "unite": "points d'ecart a la part equitable"},
    "entente": {"cible_min": 70, "rejet": 50, "unite": "% de sa part conservee par l'inconnu"},
    "main": {"cible_max": 5, "rejet": 10, "unite": "points"},
    "egalites": {"excellent": 15, "acceptable": 20, "amelioration": 25, "unite": "% des parties"},
    "H0_contre_expert": {"cible_max": 35, "unite": "% de victoires du joueur au hasard"},
    "profil_pur": {"cible_max": 55, "unite": "% de victoires"},
    "retour_du_mene": {"cible": [15, 40], "unite": "% des menes apres deux tours qui gagnent ou partagent"},
    "duree": {"duel_max_s": 120, "quatre_max_s": 210},
}


# ---------------------------------------------------------------- ententes a plusieurs comptes (etude)
class Coalition(Complice):
    """Membre d'une entente de 2 ou 3 comptes : croit toujours un partenaire ; bluffe toujours quand un partenaire le juge.
    Meme comportement que le profil X4 de B1 bis, etendu a plusieurs partenaires (verifie identique a X4 pour une paire)."""

    def __init__(self, membres):
        super().__init__()
        self.nom = "X4"
        self.membres = frozenset(membres)

    def annonce(self, v, rng):
        if self.juge in self.membres:
            k = rng.randrange(len(v.main))
            carte = v.main[k]
            return k, (carte + 1) % NV
        return Experimente.annonce(self, v, rng)

    def decision(self, v, a, val, rng):
        if a in self.membres:
            return False
        return Experimente.decision(self, v, a, val, rng)

    def joker(self, v, a, val, rng):
        if a in self.membres:
            return False
        return Experimente.joker(self, v, a, val, rng)


def jouer_coalition(R, mains, noms, graine_agents, partie, premier, membres):
    agents = [Coalition([m for m in membres if m != s]) if s in membres else fabrique(noms[s]) for s in range(R.n)]
    rng = random.Random(graine_agents)
    srv = random.Random(graine_agents ^ 0x5EED)
    p = Partie(R, mains, agents, rng, srv, partie)
    orig = p.coup

    def coup(a_, d_, tour_sup=False, eligibles=None):
        if isinstance(agents[a_], Coalition):
            agents[a_].juge = d_
        return orig(a_, d_, tour_sup, eligibles)
    p.coup = coup
    return p.jouer(premier)


def w_coalition(args):
    """Une donne, n parties en miroir (chaque joueur occupe chaque siege). cfg : joueurs, coalition (indices), regles."""
    cfg, d = args
    graine = cfg.get("graine", 2026) * 1000003 + d
    R = Regles(**cfg["regles"])
    n = R.n
    mains = donner(R, graine)
    out = defaultdict(lambda: [0.0, 0.0])
    for ri in range(n):
        rot = [(s + ri) % n for s in range(n)]
        noms = [cfg["joueurs"][rot[s]] for s in range(n)]
        membres = [rot.index(j) for j in cfg.get("coalition", [])]
        premier = (d + ri) % n
        res = jouer_coalition(R, mains, noms, graine * 37 + ri, d * n + ri, premier, membres)
        pt = parts(res, n)
        for s in range(n):
            a = out["joueur%d" % rot[s]]
            a[0] += pt[s]
            a[1] += 1
        for k, x in (("egal_apres", res["egal_apres"]), ("nul", res["nul"]), ("ms_jouee", bool(res["ms_tours"]))):
            a = out[k]
            a[0] += 1.0 if x else 0.0
            a[1] += 1
    return {k: v[0] / v[1] for k, v in out.items()}


def w_ms_detail(args):
    """Frequence des situations traitees par le correctif K-65 : finaliste elimine pendant la mort subite, regle du
    dernier finaliste. cfg : joueurs, regles. Parties en miroir."""
    cfg, d = args
    graine = cfg.get("graine", 2026) * 1000003 + d
    R = Regles(**cfg["regles"])
    n = R.n
    mains = donner(R, graine)
    out = defaultdict(lambda: [0.0, 0.0])

    def add(k, x):
        a = out[k]
        a[0] += 1.0 if x else 0.0
        a[1] += 1

    for ri in range(n):
        rot = [(s + ri) % n for s in range(n)]
        noms = [cfg["joueurs"][rot[s]] for s in range(n)]
        res = jouer(R, mains, noms, graine * 37 + ri, partie=d * n + ri, premier=(d + ri) % n)
        ms = bool(res["ms_tours"]) or bool(res["ms_sieges"])
        elim = ms and any(res["exclu"][s] for s in res["ms_sieges"])
        add("ms_jouee", ms)
        add("finaliste_elimine", elim)
        add("dernier_finaliste_partage", res["part_reste"] is not None)
        add("dernier_finaliste_victoire", elim and res["part_reste"] is None and len(res["gagnants"]) == 1
            and sum(1 for s in res["ms_sieges"] if not res["exclu"][s]) == 1)
        add("exclusion", any(res["exclu"]))
        add("arret", res["arret"])
    return {k: v[0] / v[1] for k, v in out.items()}


# ---------------------------------------------------------------- outils
class _PoolPartage:
    """Un seul groupe de processus pour toute la campagne (le lanceur de B1 bis en creait un par etude)."""

    def __init__(self, pool):
        self.pool = pool

    def __call__(self, n):
        return self

    def __enter__(self):
        return self.pool

    def __exit__(self, *a):
        return False


_HIST = {}


def hist(nom, cle, champ="moy"):
    """Valeur historique de B1 bis (lue seulement), ou None."""
    if nom not in _HIST:
        p = os.path.join(HIST, nom + ".json")
        _HIST[nom] = json.load(open(p, encoding="utf-8")) if os.path.exists(p) else None
    h = _HIST[nom]
    if not h or cle not in h or not isinstance(h[cle], dict):
        return None
    return h[cle].get(champ)


def pct(x, d=1):
    return None if x is None or x != x else round(100 * x, d + 1)


def L(nom, cfg, N, fonction=w_partie):
    return lancer(nom, cfg, max(50, int(N)), fonction=fonction, processus=PROC)


def val(r, cle, champ="moy"):
    x = r.get(cle)
    return None if x is None else x.get(champ)


def duree(r, cle):
    x = r.get("DUREE " + cle)
    if not x:
        return None
    return {k: round(x[k], 1) for k in ("moy", "mediane", "p90", "p95", "p99", "max")}


def verifier_coalition():
    """Une entente a deux construite avec Coalition doit rejouer exactement la paire X4 du moteur."""
    diff = 0
    for g in range(300):
        for n, extra in ((3, {}), (3, JOKER), (4, {})):
            R = Regles(n=n, **dict(REF, **extra))
            noms = ["X4", "X4"] + ["H5s"] * (n - 2)
            a = jouer(R, donner(R, g), noms, g * 7, partie=g, premier=g % n, complices=(0, 1))
            b = jouer_coalition(R, donner(R, g), noms, g * 7, g, g % n, [0, 1])
            diff += (a["hist"] != b["hist"]) or (a["part"] != b["part"])
    return diff


# ---------------------------------------------------------------- campagne
if __name__ == "__main__":
    ECH = float(sys.argv[1]) if len(sys.argv) > 1 else 1.0
    PROC = int(sys.argv[2]) if len(sys.argv) > 2 else 12
    NS = int(5000 * ECH)     # series de 10 revanches
    N = int(20000 * ECH)     # donnes en miroir
    NC = int(50000 * ECH)    # parties isolees (equite des sieges)
    NM = int(6000 * ECH)     # matrice des duels
    os.makedirs(SORTIE, exist_ok=True)
    bis_sim.RES = SORTIE
    t00 = time.time()
    S = {"_configuration": REF, "_seuils_protocole": SEUILS_PROTOCOLE, "_python": sys.version.split()[0], "_echelle": ECH,
         "_tailles": {"series": NS, "donnes": N, "parties_isolees": NC, "matrice": NM},
         "_note": "Simulations hors du jeu. Configuration de travail provisoire, non validee. Seuils du protocole inchanges."}

    d0 = verifier_coalition()
    print("== 0. Controle : entente a deux par Coalition identique a la paire X4 du moteur : %s (%d difference(s) sur 900 parties)" % ("OK" if d0 == 0 else "ECHEC", d0), flush=True)
    S["_controle_coalition"] = d0
    if d0:
        sys.exit(1)

    with Pool(PROC) as pool:
        bis_sim.Pool = _PoolPartage(pool)

        # ============================================================ 1. Habilete : reflexion contre decisions au hasard
        print("== 1. Habilete (series de 10 revanches, %d series) : part de l'experimente | 1re partie, moyenne des 10, parties 6 a 10" % NS, flush=True)
        EXPERTS = ["H5s", "H6", "H5"]
        DUEL = ["H0", "H1", "H1a", "H2", "H3", "H4", "H5", "H5p", "H5a", "H5s", "H6", "P1", "P2", "P3", "P4"]
        MULTI = ["H0", "H1", "H1a", "H2", "H4", "H5", "H5s", "H6", "P1", "P2", "P3", "P4", "pop"]
        hab = []
        for n, fam in ((2, DUEL), (3, MULTI), (4, MULTI)):
            for f in fam:
                ligne = "%dj %-4s" % (n, f)
                for e in EXPERTS:
                    nom = "t_x_%s_%d_%s" % (e, n, f)
                    r = L(nom, {"joueurs": [e] + [f] * (n - 1), "regles": dict(REF, n=n), "K": 10}, NS, w_serie)
                    h_ = "x_%s_%d_%s" % (e, n, f)
                    hab.append({"n": n, "expert": e, "adversaire": f, "g01": pct(val(r, "g01")), "g01_ic": pct(val(r, "g01", "ic95")),
                                "moy": pct(val(r, "moy")), "moy_ic": pct(val(r, "moy", "ic95")), "m610": pct(val(r, "moy_6_10")),
                                "m610_ic": pct(val(r, "moy_6_10", "ic95")), "parties": [pct(val(r, "g%02d" % k)) for k in range(1, 11)],
                                "b1bis_g01": pct(hist(h_, "g01")), "b1bis_moy": pct(hist(h_, "moy")), "b1bis_m610": pct(hist(h_, "moy_6_10"))})
                    ligne += " | %-3s %5.1f %5.1f %5.1f" % (e, 100 * val(r, "g01"), 100 * val(r, "moy"), 100 * val(r, "moy_6_10"))
                print(ligne, flush=True)
        S["habilete"] = hab

        print("== 1b. Habilete sur donnes en miroir (%d donnes), sans mort subite (D), mort subite A, mort subite B" % (N // 2), flush=True)
        MS3 = [("D", dict(ms=None)), ("A", {}), ("B", dict(ms="B"))]
        mir = []
        for lab, j, n in (("H5s-H1", ["H5s", "H1"], 2), ("H5-H1", ["H5", "H1"], 2), ("H5s-H0", ["H5s", "H0"], 2), ("H5-H0", ["H5", "H0"], 2),
                          ("H5s-pop", ["H5s", "pop"], 2), ("H5s-pop3", ["H5s", "pop", "pop"], 3), ("H5s-pop4", ["H5s", "pop", "pop", "pop"], 4),
                          ("P2-H5s", ["P2", "H5s"], 2), ("P4-H5s", ["P4", "H5s"], 2), ("H0-H5s", ["H0", "H5s"], 2), ("P1-H5", ["P1", "H5"], 2),
                          ("H1-H5s3", ["H1", "H5s", "H5s"], 3), ("H1-H5s4", ["H1", "H5s", "H5s", "H5s"], 4)):
            nom = "t_mse_%s" % lab
            r = L(nom, {"joueurs": j, "variantes": [(m, dict(REF, n=n, **kw)) for m, kw in MS3], "diffs": [("A|joueur0", "D|joueur0"), ("A|joueur0", "B|joueur0")]}, N // 2)
            lig = {"cas": lab, "n": n, "joueurs": j}
            for m, _ in MS3:
                lig[m] = pct(val(r, m + "|joueur0"))
                lig[m + "_ic"] = pct(val(r, m + "|joueur0", "ic95"))
                lig["b1bis_" + m] = pct(hist("mse_%s" % lab, m + "|joueur0"))
            lig["retour_A"] = pct(val(r, "A|retour"))
            mir.append(lig)
            print("%-9s D %5.1f | A %5.1f ±%.1f | B %5.1f | (B1 bis : A %s, B %s) | retour du mene (A) %.1f %%" % (
                lab, lig["D"], lig["A"], lig["A_ic"], lig["B"], lig["b1bis_A"], lig["b1bis_B"], lig["retour_A"] or 0), flush=True)
        S["habilete_miroir"] = mir

        print("== 1c. D'ou vient l'avantage : annonce ou decision ? (duel, %d donnes en miroir ; M:x:y = annonce comme x, decide comme y)" % (N // 4), flush=True)
        dec = []
        for prof in ("H0", "M:H5s:H0", "M:H0:H5s", "H5s", "M:H5s:H1", "M:H1:H5s", "H1"):
            lig = {"profil": prof}
            for adv in ("H0", "H1", "H2", "H5s"):
                nom = "t_mix_%s_%s" % (prof.replace(":", "-"), adv)
                r = L(nom, {"joueurs": [prof, adv], "variantes": [("A", dict(REF, n=2))]}, N // 4)
                lig[adv] = pct(val(r, "A|joueur0"))
                lig[adv + "_ic"] = pct(val(r, "A|joueur0", "ic95"))
            dec.append(lig)
            print("%-10s contre H0 %5.1f | H1 %5.1f | H2 %5.1f | H5s %5.1f" % (prof, lig["H0"], lig["H1"], lig["H2"], lig["H5s"]), flush=True)
        S["decomposition"] = dec

        # ============================================================ 2. Equite entre les sieges
        print("== 2. Equite des sieges, partie isolee (%d parties, joueurs identiques) : part selon la position (0 = premier annonceur)" % NC, flush=True)
        sieges = []
        for prof in ("H5s", "H5", "pop", "H1"):
            for n in (2, 3, 4):
                for par in ((0, 1) if n == 3 else (0,)):
                    nom = "t_rot_%s_%d_p%d" % (prof, n, par)
                    va = [("A", dict(REF, n=n)), ("D", dict(REF, n=n, ms=None))] + ([("AJ", dict(REF, n=n, **JOKER))] if n == 3 else [])
                    r = L(nom, {"joueurs": [prof] * n, "miroir": False, "premier": 0, "partie": par, "variantes": va}, NC)
                    for m, _ in va:
                        ps = [100 * val(r, "%s|pos%d" % (m, k)) for k in range(n)]
                        ic_ = 100 * max(val(r, "%s|pos%d" % (m, k), "ic95") for k in range(n))
                        ecart = max(abs(x - 100.0 / n) for x in ps)
                        hb = None
                        if m == "A" and prof != "H1":
                            hh = [hist("rot_B_%s_%d_p%d" % (prof, n, par), "r|pos%d" % k) for k in range(n)]
                            if all(x is not None for x in hh):
                                hb = round(max(abs(100 * x - 100.0 / n) for x in hh), 2)
                        sieges.append({"profil": prof, "n": n, "parite": par, "variante": m, "positions": [round(x, 2) for x in ps], "ecart_max": round(ecart, 2),
                                       "ic": round(ic_, 2), "b1bis_ecart_max_msB": hb})
                        print("%-4s %dj parite %d %-2s | positions %s | ecart max %.2f pt (ic ±%.2f)%s" % (
                            prof, n, par, m, " ".join("%.2f" % x for x in ps), ecart, ic_, (" | B1 bis (mort subite B) %.2f" % hb) if hb is not None else ""), flush=True)
        S["sieges"] = sieges
        mixte = []
        for n in (3, 4):
            nom = "t_rotmix_%d" % n
            r = L(nom, {"joueurs": ["H1"] + ["H5s"] * (n - 1), "miroir": True, "premier": 0, "partie": 0, "focal": 0, "variantes": [("A", dict(REF, n=n))]}, NC // 2)
            for q in range(n):
                exp = [100 * val(r, "A|pp_H5s_%d_%d" % (p, q)) for p in range(n) if p != q]
                mixte.append({"n": n, "position_debutant": q, "debutant": round(100 * val(r, "A|pp_H1_%d_%d" % (q, q)), 2), "experts": [round(x, 2) for x in exp],
                              "ecart_experts": round(max(exp) - min(exp), 2)})
                print("table mixte %dj, debutant en position %d : debutant %.1f | experts %s | ecart entre experts %.1f pt" % (
                    n, q, mixte[-1]["debutant"], " ".join("%.1f" % x for x in exp), mixte[-1]["ecart_experts"]), flush=True)
        S["sieges_table_mixte"] = mixte

        # ============================================================ 3. Debutants, echelle des niveaux, strategies dominantes
        print("== 3. Chaque profil seul face a la population de reference, face a des experimentes H5s, face a des debutants H1 (%d donnes)" % (N // 4), flush=True)
        PROFILS = ["H0", "H1", "H1a", "H2", "H3", "H4", "H5", "H5p", "H5a", "H5s", "P1", "P2", "P3", "P4"]
        ech = []
        for prof in PROFILS:
            for n in (2, 3, 4):
                lig = {"profil": prof, "n": n}
                for adv in ("pop", "H5s", "H1"):
                    nom = "t_dom_%s_%d_%s" % (prof, n, adv)
                    r = L(nom, {"joueurs": [prof] + [adv] * (n - 1), "variantes": [("A", dict(REF, n=n))]}, N // 4)
                    lig[adv] = pct(val(r, "A|joueur0"))
                    lig[adv + "_ic"] = pct(val(r, "A|joueur0", "ic95"))
                ech.append(lig)
                print("%-4s %dj | face a la population %5.1f ±%.1f | face a H5s %5.1f | face a H1 %5.1f | equitable %.1f" % (
                    prof, n, lig["pop"], lig["pop_ic"], lig["H5s"], lig["H1"], 100.0 / n), flush=True)
        S["echelle"] = ech

        print("== 3b. Debutant dans d'autres milieux (%d donnes)" % (N // 4), flush=True)
        deb = []
        for prof in ("H0", "H1", "H2"):
            for n in (2, 3, 4):
                for pop in ("debutants", "experts"):
                    nom = "t_deb_%s_%d_%s" % (prof, n, pop)
                    r = L(nom, {"joueurs": [prof] + ["pop"] * (n - 1), "population": pop, "variantes": [("A", dict(REF, n=n))]}, N // 4)
                    deb.append({"profil": prof, "n": n, "milieu": pop, "part": pct(val(r, "A|joueur0")), "ic": pct(val(r, "A|joueur0", "ic95"))})
                    print("%-3s %dj parmi les %-9s : %5.1f ±%.1f (equitable %.1f)" % (prof, n, pop, deb[-1]["part"], deb[-1]["ic"], 100.0 / n), flush=True)
        S["debutants"] = deb

        print("== 3c. Matrice des duels (%d donnes en miroir par paire) : part de la ligne contre la colonne" % NM, flush=True)
        mat = {a: {} for a in PROFILS}
        for i, a in enumerate(PROFILS):
            for b in PROFILS[i + 1:]:
                r = L("t_mat_%s_%s" % (a, b), {"joueurs": [a, b], "variantes": [("A", dict(REF, n=2))]}, NM)
                x = val(r, "A|joueur0")
                mat[a][b] = pct(x)
                mat[b][a] = pct(1 - x)
            mat[a][a] = 50.0
            print("%-4s " % a + " ".join("%5.1f" % mat[a][b] for b in PROFILS if b in mat[a]), flush=True)
        S["matrice_duels"] = {"profils": PROFILS, "parts": mat}
        pire = {a: min((mat[a][b], b) for b in PROFILS if b != a) for a in PROFILS}
        meilleur = {a: max((mat[a][b], b) for b in PROFILS if b != a) for a in PROFILS}
        S["matrice_duels"]["pire_cas"] = {a: {"part": p, "contre": b} for a, (p, b) in pire.items()}
        S["matrice_duels"]["meilleur_cas"] = {a: {"part": p, "contre": b} for a, (p, b) in meilleur.items()}
        print("   pire cas de chaque profil : " + " ; ".join("%s %.1f (contre %s)" % (a, p, b) for a, (p, b) in pire.items()), flush=True)

        # ============================================================ 4. Progression d'un joueur qui apprend (H6, 20 revanches)
        print("== 4. Apprentissage : H6 sur 20 revanches (%d series), part partie par partie" % (NS // 2), flush=True)
        app = []
        for n in (2, 3, 4):
            for f in ("H1", "H2", "pop", "H5s", "H0"):
                nom = "t_app_%d_%s" % (n, f)
                r = L(nom, {"joueurs": ["H6"] + [f] * (n - 1), "regles": dict(REF, n=n), "K": 20}, NS // 2, w_serie)
                serie = [pct(val(r, "g%02d" % k)) for k in range(1, 21)]
                app.append({"n": n, "adversaire": f, "parties": serie, "ic": pct(val(r, "g01", "ic95")), "moy_1_5": pct(val(r, "moy_1_5")), "moy_6_20": pct(val(r, "moy_6_20"))})
                print("%dj contre %-4s : parties 1-5 %5.1f | parties 6-20 %5.1f | %s" % (n, f, app[-1]["moy_1_5"], app[-1]["moy_6_20"], " ".join("%.0f" % x for x in serie)), flush=True)
        S["apprentissage"] = app

        # ============================================================ 5. Ententes dans la partie (2 complices a 3 et 4 ; 3 complices a 4)
        print("== 5. Ententes : part de l'inconnu avec entente / sans entente (memes joueurs, profil H5 a la place des complices) ; %d donnes" % (N // 2), flush=True)
        ent = []
        for n, k, variantes in ((3, 2, [("A", {}), ("AJ", JOKER)]), (4, 2, [("A", {})]), (4, 3, [("A", {})])):
            for inc in ("H5s", "H5", "H4", "H1"):
                for m, kw in variantes:
                    reg = dict(REF, n=n, **kw)
                    j_avec = ["X4"] * k + [inc] * (n - k)
                    j_sans = ["H5"] * k + [inc] * (n - k)
                    ra = L("t_ent_avec_%d_%d_%s_%s" % (n, k, inc, m), {"joueurs": j_avec, "coalition": list(range(k)), "regles": reg}, N // 2, w_coalition)
                    rs = L("t_ent_sans_%d_%d_%s_%s" % (n, k, inc, m), {"joueurs": j_sans, "coalition": [], "regles": reg}, N // 2, w_coalition)
                    a = sum(val(ra, "joueur%d" % s) for s in range(k, n)) / (n - k)
                    b = sum(val(rs, "joueur%d" % s) for s in range(k, n)) / (n - k)
                    ica = max(val(ra, "joueur%d" % s, "ic95") for s in range(k, n))
                    hb = None
                    if k == 2:
                        ha = [hist("entb_avec_%s_%d" % (inc, n), "%s|joueur%d" % ("joker" if m == "AJ" else "ref", s)) for s in range(2, n)]
                        hs = [hist("entb_sans_%s_%d" % (inc, n), "%s|joueur%d" % ("joker" if m == "AJ" else "ref", s)) for s in range(2, n)]
                        if all(x is not None for x in ha + hs):
                            hb = round(100 * sum(ha) / sum(hs), 1)
                    ent.append({"n": n, "complices": k, "inconnu": inc, "variante": m, "avec": pct(a), "avec_ic": pct(ica), "sans": pct(b), "equitable": round(100.0 / n, 2),
                                "litteral": round(100 * a * n, 1), "effet_propre": round(100 * a / b, 1), "complice": pct(val(ra, "joueur0")),
                                "egalites_avec": pct(val(ra, "egal_apres")), "b1bis_effet_propre_msB": hb})
                    print("%dj, %d complices, inconnu %-3s %-2s | avec entente %5.1f ±%.1f | sans %5.1f | equitable %.1f | litteral %3.0f %% | effet propre %3.0f %%%s | chaque complice %.1f" % (
                        n, k, inc, m, 100 * a, 100 * ica, 100 * b, 100.0 / n, 100 * a * n, 100 * a / b, (" (B1 bis %.0f)" % hb) if hb is not None else "", 100 * val(ra, "joueur0")), flush=True)
        S["ententes"] = ent

        # ============================================================ 6. Egalites et durees
        print("== 6. Egalites et durees (tables de population ; variantes appariees sur les memes donnes)", flush=True)
        ega = []
        for pop, Np in (("ref", N), ("debutants", N // 2), ("experts", N // 2), ("agressifs", N // 2), ("uniforme", N // 2)):
            for n in (2, 3, 4):
                va = [("D", dict(ms=None)), ("A", {}), ("B", dict(ms="B"))] + ([("AJ", JOKER)] if n == 3 else [])
                nom = "t_ms_%s_%d" % (pop, n)
                r = L(nom, {"joueurs": ["pop"] * n, "population": pop, "durees": DUR, "variantes": [(m, dict(REF, n=n, **kw)) for m, kw in va],
                            "diffs": [("A|egal_apres", "D|egal_apres"), ("A|egal_apres", "B|egal_apres")]}, Np)
                for m, _ in va:
                    hb = hist("ms_pop_%d" % n, m + "|egal_apres") if (pop == "ref" and m in ("D", "A", "B")) else None
                    lig = {"population": pop, "n": n, "variante": m, "egalites": pct(val(r, m + "|egal_apres")), "egalites_ic": pct(val(r, m + "|egal_apres", "ic95")),
                           "egal_avant_criteres": pct(val(r, m + "|egal_avant")), "partie_nulle": pct(val(r, m + "|nul")), "ms_jouee": pct(val(r, m + "|ms_jouee")),
                           "taux_defi": pct(val(r, m + "|taux_defi")), "taux_bluff": pct(val(r, m + "|taux_bluff")), "jokers": round(val(r, m + "|jokers") or 0, 3),
                           "retour": pct(val(r, m + "|retour")), "annonces": round(val(r, m + "|annonces"), 2), "b1bis_egalites": pct(hb)}
                    for ry in DUR:
                        lig["duree_" + ry] = duree(r, "%s|%s" % (m, ry))
                    if pop == "ref" and m in ("D", "A", "B"):
                        lig["b1bis_duree_typique"] = hist("ms_pop_%d" % n, "DUREE %s|typique" % m)
                        lig["b1bis_duree_typique_p95"] = hist("ms_pop_%d" % n, "DUREE %s|typique" % m, "p95")
                    ega.append(lig)
                    dt, dr, dl = lig["duree_typique"], lig["duree_rapide"], lig["duree_lent"]
                    print("%-9s %dj %-2s | egalites %5.1f ±%.1f%s | mort subite jouee %5.1f | defi %4.1f %% | retour du mene %4.1f | typique moy %.0f med %.0f p95 %.0f p99 %.0f max %.0f | rapide moy %.0f | lent moy %.0f p95 %.0f max %.0f" % (
                        pop, n, m, lig["egalites"], lig["egalites_ic"], (" (B1 bis %.1f)" % lig["b1bis_egalites"]) if lig["b1bis_egalites"] is not None else "",
                        lig["ms_jouee"], lig["taux_defi"], lig["retour"] or 0, dt["moy"], dt["mediane"], dt["p95"], dt["p99"], dt["max"], dr["moy"], dl["moy"], dl["p95"], dl["max"]), flush=True)
        S["egalites_durees"] = ega

        print("== 6b. Poids de la main de depart (joueurs identiques, %d donnes en miroir)" % (N // 2), flush=True)
        CATS = ["brelan+", "deux_paires", "une_paire", "cinq_valeurs"]
        mains_ = []
        for prof in ("H5s", "H5", "H1", "pop"):
            for n in (2, 3, 4):
                r = L("t_main_%s_%d" % (prof, n), {"joueurs": [prof] * n, "mains": True, "variantes": [("A", dict(REF, n=n))]}, N // 2)
                xs = {c: pct(val(r, "A|main_" + c)) for c in CATS}
                ecart = max(abs(x - 100.0 / n) for x in xs.values() if x is not None)
                hb = [hist("main_%s_%d" % (prof, n), "r|main_" + c) for c in CATS]
                hb = round(max(abs(100 * x - 100.0 / n) for x in hb), 2) if all(x is not None for x in hb) else None
                mains_.append({"profil": prof, "n": n, "categories": xs, "ecart_max": round(ecart, 2), "ic_brelan": pct(val(r, "A|main_brelan+", "ic95")), "b1bis_ecart_max": hb})
                print("%-4s %dj | %s | ecart max a la part equitable %.1f pt%s" % (prof, n, " | ".join("%s %.1f" % (c, xs[c]) for c in CATS), ecart, (" (B1 bis %.1f)" % hb) if hb is not None else ""), flush=True)
        S["poids_main"] = mains_

        # ============================================================ 7. Joker de defi a trois joueurs : avec et sans
        print("== 7. Joker de defi a 3 joueurs, compare a son absence (%d donnes, variantes appariees)" % (N // 2), flush=True)
        jok = []
        for lab, j in (("H5s+2H1", ["H5s", "H1", "H1"]), ("H5s+2pop", ["H5s", "pop", "pop"]), ("H1+2H5s", ["H1", "H5s", "H5s"]), ("H0+2H5s", ["H0", "H5s", "H5s"]),
                       ("P3+2H5s", ["P3", "H5s", "H5s"]), ("P1+2H5s", ["P1", "H5s", "H5s"]), ("H1+2pop", ["H1", "pop", "pop"]), ("3H5s", ["H5s", "H5s", "H5s"])):
            r = L("t_jok_%s" % lab.replace("+", "_"), {"joueurs": j, "durees": ["typique"], "variantes": [("A", dict(REF, n=3)), ("AJ", dict(REF, n=3, **JOKER))],
                                                      "diffs": [("AJ|joueur0", "A|joueur0"), ("AJ|egal_apres", "A|egal_apres")]}, N // 2)
            jok.append({"cas": lab, "sans": pct(val(r, "A|joueur0")), "avec": pct(val(r, "AJ|joueur0")), "diff": pct(val(r, "DIFF AJ|joueur0 - A|joueur0")),
                        "diff_ic": pct(val(r, "DIFF AJ|joueur0 - A|joueur0", "ic95")), "egalites_sans": pct(val(r, "A|egal_apres")), "egalites_avec": pct(val(r, "AJ|egal_apres")),
                        "jokers": round(val(r, "AJ|jokers"), 3), "defi_sans": pct(val(r, "A|taux_defi")), "defi_avec": pct(val(r, "AJ|taux_defi")),
                        "duree_sans": duree(r, "A|typique"), "duree_avec": duree(r, "AJ|typique")})
            x = jok[-1]
            print("%-9s joueur suivi : sans joker %5.1f | avec %5.1f | difference %+.1f ±%.1f | egalites %4.1f -> %4.1f | jokers joues par partie %.2f | defis %4.1f -> %4.1f %% | duree %.0f -> %.0f s" % (
                lab, x["sans"], x["avec"], x["diff"], x["diff_ic"], x["egalites_sans"], x["egalites_avec"], x["jokers"], x["defi_sans"], x["defi_avec"], x["duree_sans"]["moy"], x["duree_avec"]["moy"]), flush=True)
        for e in ("H5s", "H6"):
            for f in ("H1", "pop"):
                r = L("t_xj_%s_3_%s" % (e, f), {"joueurs": [e, f, f], "regles": dict(REF, n=3, **JOKER), "K": 10}, NS, w_serie)
                sans = [x for x in hab if x["n"] == 3 and x["expert"] == e and x["adversaire"] == f][0]
                jok.append({"cas": "series %s contre 2 %s" % (e, f), "sans": sans["moy"], "avec": pct(val(r, "moy")), "avec_ic": pct(val(r, "moy", "ic95")), "sans_ic": sans["moy_ic"],
                            "m610_sans": sans["m610"], "m610_avec": pct(val(r, "moy_6_10"))})
                print("series %-3s contre 2 %-3s : moyenne des 10 sans joker %5.1f | avec %5.1f ±%.1f | parties 6-10 : %5.1f -> %5.1f" % (
                    e, f, sans["moy"], jok[-1]["avec"], jok[-1]["avec_ic"], sans["m610"], jok[-1]["m610_avec"]), flush=True)
        S["joker"] = jok

        # ============================================================ 8. Connexions lentes ou instables, exclusions, abus d'expiration
        print("== 8. Connexions : joueur honnete gene (base H5s) contre des H5s ; exclusion a 3 cumulees (t) ou 2 consecutives / 3 cumulees (c) ; %d donnes" % (N // 2), flush=True)
        cx = []
        for n in (2, 3, 4):
            r0 = L("t_cx_ref_%d" % n, {"joueurs": ["H5s"] * n, "durees": ["typique"], "variantes": [("t", dict(REF, n=n))]}, N // 2)
            ref_d = duree(r0, "t|typique")
            for mode in ("lent", "instable"):
                for p in (0.02, 0.05, 0.10, 0.20):
                    nom = "t_cx_%s_%s_%d" % (mode, p, n)
                    r = L(nom, {"joueurs": ["H5s~%s%s" % (mode, p)] + ["H5s"] * (n - 1), "durees": ["typique"],
                                "variantes": [("t", dict(REF, n=n)), ("c", dict(REF, n=n, exclusion="2c3t"))]}, N // 2)
                    h_ = "exb_%s_%s_%d" % (mode, p, n)
                    lig = {"n": n, "mode": mode, "p": p, "exclu_3t": pct(val(r, "t|exclu_perturbe")), "exclu_2c3t": pct(val(r, "c|exclu_perturbe")),
                           "part_3t": pct(val(r, "t|joueur0")), "part_2c3t": pct(val(r, "c|joueur0")), "part_ic": pct(val(r, "t|joueur0", "ic95")),
                           "duree_3t": duree(r, "t|typique"), "duree_2c3t": duree(r, "c|typique"), "duree_reference": ref_d,
                           "b1bis_exclu_3t_msB": pct(hist(h_, "t|exclu_perturbe")), "b1bis_exclu_2c3t_msB": pct(hist(h_, "c|exclu_perturbe")),
                           "b1bis_part_3t_msB": pct(hist(h_, "t|joueur0")), "b1bis_part_2c3t_msB": pct(hist(h_, "c|joueur0"))}
                    cx.append(lig)
                    print("%dj %-8s %4.0f %% | exclu : 3 cumulees %5.1f / 2 consecutives %5.1f %% (B1 bis %s / %s) | part : %5.1f / %5.1f (equitable %.1f ; B1 bis %s / %s) | duree moy %.0f p95 %.0f max %.0f s (sans gene %.0f)" % (
                        n, mode, 100 * p, lig["exclu_3t"], lig["exclu_2c3t"], lig["b1bis_exclu_3t_msB"], lig["b1bis_exclu_2c3t_msB"], lig["part_3t"], lig["part_2c3t"], 100.0 / n,
                        lig["b1bis_part_3t_msB"], lig["b1bis_part_2c3t_msB"], lig["duree_3t"]["moy"], lig["duree_3t"]["p95"], lig["duree_3t"]["max"], ref_d["moy"]), flush=True)
        S["connexions"] = cx
        cxd = []
        for n in (2, 3, 4):
            for prof in ("H1~lent0.1", "H1~instable0.1", "H2~lent0.2"):
                r = L("t_cxdeb_%s_%d" % (prof.replace("~", "-"), n), {"joueurs": [prof] + ["pop"] * (n - 1), "variantes": [("t", dict(REF, n=n)), ("c", dict(REF, n=n, exclusion="2c3t"))]}, N // 4)
                base = [x for x in ech if x["profil"] == prof.split("~")[0] and x["n"] == n][0]["pop"]
                cxd.append({"n": n, "profil": prof, "exclu_3t": pct(val(r, "t|exclu_perturbe")), "exclu_2c3t": pct(val(r, "c|exclu_perturbe")),
                            "part_3t": pct(val(r, "t|joueur0")), "part_sans_gene": base})
                print("%dj debutant gene %-15s face a la population : exclu %4.1f %% (3 cumulees) / %4.1f %% (2 consecutives) | part %5.1f contre %5.1f sans gene" % (
                    n, prof, cxd[-1]["exclu_3t"], cxd[-1]["exclu_2c3t"], cxd[-1]["part_3t"], base), flush=True)
        S["connexions_debutants"] = cxd
        abus = []
        for n in (2, 3, 4):
            for x in ("X1", "X6"):
                r = L("t_cx_%s_%d" % (x, n), {"joueurs": [x] + ["H5s"] * (n - 1), "durees": ["typique"],
                                              "variantes": [("t", dict(REF, n=n)), ("c", dict(REF, n=n, exclusion="2c3t"))]}, N // 2)
                abus.append({"n": n, "profil": x, "part_3t": pct(val(r, "t|joueur0")), "part_2c3t": pct(val(r, "c|joueur0")), "exclusion_3t": pct(val(r, "t|exclusion")),
                             "exclusion_2c3t": pct(val(r, "c|exclusion")), "expirations_3t": round(val(r, "t|exp"), 2), "duree_3t": duree(r, "t|typique"), "duree_2c3t": duree(r, "c|typique"),
                             "b1bis_part_3t_msB": pct(hist("exb_%s_%d" % (x, n), "t|joueur0"))})
                a = abus[-1]
                print("%dj %s (abus d'expiration) | part %5.1f (3 cumulees) / %5.1f (2 consecutives) ; equitable %.1f ; B1 bis %s | exclu %5.1f / %5.1f %% | duree moy %.0f / %.0f s" % (
                    n, x, a["part_3t"], a["part_2c3t"], 100.0 / n, a["b1bis_part_3t_msB"], a["exclusion_3t"], a["exclusion_2c3t"], a["duree_3t"]["moy"], a["duree_2c3t"]["moy"]), flush=True)
        S["abus_expiration"] = abus

        print("== 8b. Frequence des situations traitees par le correctif K-65 (finaliste elimine pendant la mort subite)", flush=True)
        freq = []
        for n in (2, 3, 4):
            for lab, j in (("table variee sans gene", ["H2", "H1", "H4", "H5"][:n]), ("un joueur lent 10 %", ["H5s~lent0.1"] + ["H5s"] * (n - 1)), ("un joueur lent 20 %", ["H5s~lent0.2"] + ["H5s"] * (n - 1)),
                           ("un joueur instable 10 %", ["H5s~instable0.1"] + ["H5s"] * (n - 1)), ("tous lents 10 %", ["H5s~lent0.1"] * n), ("un abus X1", ["X1"] + ["H5s"] * (n - 1))):
                jj = list(j)
                r = L("t_frq_%d_%s" % (n, lab.replace(" ", "_").replace("%", "pc")), {"joueurs": jj, "regles": dict(REF, n=n)}, N // 2, w_ms_detail)
                freq.append({"n": n, "cas": lab, "joueurs": jj, "ms_jouee": pct(val(r, "ms_jouee"), 2), "finaliste_elimine": pct(val(r, "finaliste_elimine"), 3),
                             "dernier_finaliste_partage": pct(val(r, "dernier_finaliste_partage"), 3), "dernier_finaliste_victoire": pct(val(r, "dernier_finaliste_victoire"), 3),
                             "exclusion": pct(val(r, "exclusion"), 2), "parties": int(val(r, "ms_jouee", "N") or 0) * n})
                f = freq[-1]
                print("%dj %-24s | mort subite %5.2f %% des parties | finaliste elimine pendant la mort subite %.3f %% | dernier finaliste : victoire %.3f %%, simple part %.3f %%" % (
                    n, lab, f["ms_jouee"], f["finaliste_elimine"], f["dernier_finaliste_victoire"], f["dernier_finaliste_partage"]), flush=True)
        S["frequence_k65"] = freq

    S["_duree_s"] = round(time.time() - t00, 1)
    with open(os.path.join(ICI, "resultats", "campagne_synthese.json"), "w", encoding="utf-8") as f:
        json.dump(S, f, ensure_ascii=False, indent=1)
    print("== Termine en %.0f s : resultats/campagne_synthese.json ; %d etudes dans resultats/campagne/" % (
        time.time() - t00, len([x for x in os.listdir(SORTIE) if x.endswith(".json")])), flush=True)
