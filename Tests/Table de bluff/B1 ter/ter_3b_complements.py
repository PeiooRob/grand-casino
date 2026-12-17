# -*- coding: utf-8 -*-
"""B1 ter - 3b. Complements de la campagne (configuration de travail provisoire, moteur corrige).

Usage, depuis le dossier « B1 ter » :   python ter_3b_complements.py [N] [processus]

  A. Correctif K-65 dans la configuration de travail : sur les memes parties, ancien moteur (reference/bluff.py) contre
     moteur corrige ; frequence du defaut (decision prise par un joueur hors de la finale) et issues modifiees.
  B. Finaliste absent (deconnexion reconnue, C12) pendant la mort subite : frequence et issue. Avec la regle ecrite
     (§ 6.1, point 8), la decision d'un absent devient « croire » quand il ne reste que deux finalistes.
  C. Poids de la main selon la mesure litterale du protocole (§ 8.3) : exces de « meme main gagnante » sur donnes en miroir.
Resultats : resultats/complements_ter.json. Simulations hors du jeu."""
import importlib.util
import json
import os
import random
import sys
import time
from multiprocessing import Pool

import bluff as cor

ICI = os.path.dirname(os.path.abspath(__file__))
REF = dict(decideur="tournant", premier="tours", expiration="croire", ms="A", exclusion="3t")
_ref = None


def ancien():
    global _ref
    if _ref is None:
        spec = importlib.util.spec_from_file_location("bluff_reference", os.path.join(ICI, "reference", "bluff.py"))
        _ref = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(_ref)
    return _ref


def temoin(m):
    """Partie qui note, pendant la mort subite, qui est sollicite pour decider (ancien ou nouveau moteur)."""
    class PT(m.Partie):
        en_ms = False

        def mort_subite_bis(self, premier):
            self.en_ms = True
            self.finalistes0 = None
            try:
                return super().mort_subite_bis(premier)
            finally:
                self.en_ms = False
    return PT


class Espion:
    """Enveloppe un joueur : note les decisions qui lui sont demandees pendant la mort subite."""

    def __init__(self, agent, siege, journal):
        self.agent, self.siege, self.journal, self.partie = agent, siege, journal, None
        self.nom = agent.nom

    def annonce(self, v, rng):
        x = self.agent.annonce(v, rng)
        if self.partie.en_ms:
            self.journal.append(("ann", self.siege, x is cor.ABSENT or x == "absent", x is None))
        return x

    def decision(self, v, a, val, rng):
        x = self.agent.decision(v, a, val, rng)
        if self.partie.en_ms:
            self.journal.append(("dec", self.siege, x is cor.ABSENT or x == "absent", x is None))
        return x

    def joker(self, v, a, val, rng):
        return self.agent.joker(v, a, val, rng)


def jouer_espion(m, kw, noms, g, n):
    R = m.Regles(n=n, **kw)
    journal = []
    agents = [Espion(m.fabrique(x), s, journal) for s, x in enumerate(noms)]
    p = temoin(m)(R, m.donner(R, g), agents, random.Random(g * 7), random.Random((g * 7) ^ 0x5EED), g)
    for a in agents:
        a.partie = p
    res = p.jouer(g % n)
    return res, journal


def w_k65(args):
    noms, n, g = args
    out = {}
    r1, j1 = jouer_espion(cor, REF, noms, g, n)
    m0 = ancien()
    r0, j0 = jouer_espion(m0, REF, noms, g, n)
    fin1 = set(r1["ms_sieges"])
    ms = bool(fin1)
    out["ms"] = ms
    # ancien moteur : decision demandee a un joueur qui n'est pas finaliste (le defaut K-65)
    out["defaut_ancien"] = ms and any(q == "dec" and s not in fin1 for q, s, _, _ in j0)
    out["defaut_corrige"] = ms and any(q == "dec" and s not in fin1 for q, s, _, _ in j1)
    pa = [1.0 / n] * n if r0["nul"] else list(r0["part"])
    pb = [1.0 / n] * n if r1["nul"] else list(r1["part"])
    out["issue_changee"] = pa != pb
    out["ecart_part"] = max(abs(x - y) for x, y in zip(pa, pb))
    # B. finaliste absent pendant la mort subite (moteur corrige)
    absents = set(s for q, s, ab, _ in j1 if ab and s in fin1)
    out["finaliste_absent"] = bool(absents)
    present_gagne = bool(absents) and len(r1["gagnants"]) == 1 and r1["gagnants"][0] in fin1 and r1["gagnants"][0] not in absents and r1["part_reste"] is None
    out["present_gagne"] = present_gagne
    out["absent_gagne"] = bool(absents) and len(r1["gagnants"]) == 1 and r1["gagnants"][0] in absents
    out["partage_avec_absent"] = bool(absents) and len(r1["gagnants"]) > 1
    return out


def w_main(args):
    """Une donne jouee n fois (chaque joueur a chaque siege ; les mains restent aux sieges). Compte, pour chaque paire
    de parties de la meme donne ayant chacune un seul vainqueur, si le siege gagnant (donc la main gagnante) est le meme."""
    noms, n, g = args
    R = cor.Regles(n=n, **REF)
    mains = cor.donner(R, g)
    gagn = []
    for ri in range(n):
        rot = [(s + ri) % n for s in range(n)]
        res = cor.jouer(R, mains, [noms[rot[s]] for s in range(n)], g * 37 + ri, partie=g * n + ri, premier=(g + ri) % n)
        gagn.append(res["gagnants"][0] if (not res["nul"] and len(res["gagnants"]) == 1) else None)
    paires = meme = 0
    for i in range(n):
        for j in range(i + 1, n):
            if gagn[i] is not None and gagn[j] is not None:
                paires += 1
                meme += gagn[i] == gagn[j]
    cpt = [0] * n
    for x in gagn:
        if x is not None:
            cpt[x] += 1
    return paires, meme, cpt, sum(1 for x in gagn if x is not None)


if __name__ == "__main__":
    N = int(sys.argv[1]) if len(sys.argv) > 1 else 40000
    PROC = int(sys.argv[2]) if len(sys.argv) > 2 else 12
    t00 = time.time()
    out = {"_N": N, "_python": sys.version.split()[0], "regles": REF, "_note": "Simulations hors du jeu ; configuration de travail provisoire."}
    with Pool(PROC) as pool:
        print("== A et B. Correctif K-65 dans la configuration de travail (mort subite A, 3 expirations cumulees) ; %d parties par cas" % N, flush=True)
        k65 = []
        for n in (2, 3, 4):
            for lab, noms in (("un joueur instable 5 %", ["H5s~instable0.05"] + ["H5s"] * (n - 1)), ("un joueur instable 10 %", ["H5s~instable0.1"] + ["H5s"] * (n - 1)),
                              ("un joueur instable 20 %", ["H5s~instable0.2"] + ["H5s"] * (n - 1)), ("tous instables 10 %", ["H5s~instable0.1"] * n),
                              ("un joueur lent 10 %", ["H5s~lent0.1"] + ["H5s"] * (n - 1)), ("un joueur lent 20 %", ["H5s~lent0.2"] + ["H5s"] * (n - 1)),
                              ("table variee, un instable 10 %", (["H2~instable0.1", "H1", "H4", "H5"])[:n]), ("table sans gene", ["H2", "H1", "H4", "H5"][:n])):
                recs = pool.map(w_k65, [(noms, n, 3000000 + g) for g in range(N)], chunksize=200)
                T = float(len(recs))
                nms = sum(r["ms"] for r in recs)
                lig = {"n": n, "cas": lab, "joueurs": noms, "parties": len(recs), "ms_pct": round(100 * nms / T, 2),
                       "defaut_ancien_pct_parties": round(100 * sum(r["defaut_ancien"] for r in recs) / T, 3),
                       "defaut_ancien_pct_ms": round(100 * sum(r["defaut_ancien"] for r in recs) / max(1, nms), 2),
                       "defaut_corrige": sum(r["defaut_corrige"] for r in recs),
                       "issues_changees_pct": round(100 * sum(r["issue_changee"] for r in recs) / T, 3),
                       "issues_changees": sum(r["issue_changee"] for r in recs),
                       "finaliste_absent_pct_ms": round(100 * sum(r["finaliste_absent"] for r in recs) / max(1, nms), 2),
                       "finaliste_absent": sum(r["finaliste_absent"] for r in recs),
                       "present_gagne": sum(r["present_gagne"] for r in recs), "absent_gagne": sum(r["absent_gagne"] for r in recs),
                       "partage_avec_absent": sum(r["partage_avec_absent"] for r in recs)}
                k65.append(lig)
                print("%dj %-30s | mort subite %5.2f %% | ancien moteur : decision hors finale dans %.3f %% des parties (%.2f %% des morts subites) ; corrige : %d | issues modifiees %.3f %% (%d) | finaliste absent : %d (present gagne %d, absent gagne %d, partage %d)" % (
                    n, lab, lig["ms_pct"], lig["defaut_ancien_pct_parties"], lig["defaut_ancien_pct_ms"], lig["defaut_corrige"], lig["issues_changees_pct"], lig["issues_changees"],
                    lig["finaliste_absent"], lig["present_gagne"], lig["absent_gagne"], lig["partage_avec_absent"]), flush=True)
        out["k65_configuration_de_travail"] = k65

        print("== C. Poids de la main, mesure litterale du protocole : exces de « meme main gagnante » sur donnes en miroir (%d donnes)" % (N // 2), flush=True)
        pm = []
        for lab, base in (("H5s identiques", ["H5s"] * 4), ("H5 identiques", ["H5"] * 4), ("H1 identiques", ["H1"] * 4), ("table variee", ["H2", "H1", "H4", "H5"])):
            for n in (2, 3, 4):
                noms = base[:n]
                recs = pool.map(w_main, [(noms, n, 5000000 + g) for g in range(N // 2)], chunksize=200)
                paires = sum(r[0] for r in recs)
                meme = sum(r[1] for r in recs)
                cpt = [sum(r[2][s] for r in recs) for s in range(n)]
                tot = float(sum(cpt))
                attendu = sum((c / tot) ** 2 for c in cpt)   # si la main ne pesait pas : sieges gagnants independants d'une partie a l'autre
                obs = meme / float(paires)
                ic = 1.96 * (obs * (1 - obs) / paires) ** 0.5
                pm.append({"cas": lab, "n": n, "paires": paires, "meme_main_pct": round(100 * obs, 2), "attendu_pct": round(100 * attendu, 2),
                           "exces_points": round(100 * (obs - attendu), 2), "ic": round(100 * ic, 2)})
                print("%-15s %dj | meme main gagnante %.2f %% (attendu sans effet de la main %.2f %%) | exces %+.2f pt (ic ±%.2f ; %d paires de parties)" % (
                    lab, n, 100 * obs, 100 * attendu, 100 * (obs - attendu), 100 * ic, paires), flush=True)
        out["poids_main_litteral"] = pm

    out["_duree_s"] = round(time.time() - t00, 1)
    with open(os.path.join(ICI, "resultats", "complements_ter.json"), "w", encoding="utf-8") as f:
        json.dump(out, f, ensure_ascii=False, indent=1)
    print("== Termine en %.0f s : resultats/complements_ter.json" % (time.time() - t00))
