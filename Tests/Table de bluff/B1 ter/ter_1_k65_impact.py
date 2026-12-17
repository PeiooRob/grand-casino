# -*- coding: utf-8 -*-
"""B1 ter - 1. Consequences du correctif K-65 sur les anciens resultats de B1 bis.

Usage, depuis le dossier « B1 ter » :   python ter_1_k65_impact.py [dossier historique] [processus]
Par defaut, le dossier historique est ../B1/grand-casino-B1/resultats_bis (LU SEULEMENT, jamais modifie).

Chaque fichier de resultats de B1 bis enregistre sa configuration (`_cfg`), son nombre de donnes (`_N`) et sa premiere
donne (`_depart`). On rejoue donc CHAQUE etude avec le moteur corrige, sur les memes donnes et les memes graines, et on
compare chaque indicateur a la valeur historique. Les nouveaux fichiers vont dans resultats/rejeu_b1bis/.
Bilan ecrit dans resultats/k65_impact_anciens_resultats.json."""
import glob
import json
import os
import sys
import time

import bis_sim
from bis_sim import lancer, w_partie, w_serie

ICI = os.path.dirname(os.path.abspath(__file__))
HIST = os.path.join(ICI, "..", "B1", "grand-casino-B1", "resultats_bis")
TOL = 1e-9


def nettoyer(cfg):
    """Le JSON a transforme les tuples en listes : on redonne a la configuration la forme attendue par le lanceur."""
    cfg = dict(cfg)
    if "variantes" in cfg:
        cfg["variantes"] = [(v[0], dict(v[1])) for v in cfg["variantes"]]
    if "diffs" in cfg:
        cfg["diffs"] = [tuple(x) for x in cfg["diffs"]]
    return cfg


def comparer(anc, neuf):
    """Renvoie (cles comparees, cles differentes [(cle, avant, apres, ic)], cles absentes)."""
    diff, absentes, n = [], [], 0
    for k, v in anc.items():
        if k.startswith("_"):
            continue
        if k not in neuf:
            absentes.append(k)
            continue
        if not isinstance(v, dict):
            continue
        for champ in ("moy", "mediane", "p90", "p95", "p99", "max"):
            if champ not in v:
                continue
            a, b = v[champ], neuf[k].get(champ)
            n += 1
            if a != a and b != b:
                continue
            if b is None or abs(a - b) > TOL * max(1.0, abs(a)):
                diff.append((k + ("" if champ == "moy" else " [" + champ + "]"), a, b, v.get("ic95")))
    return n, diff, absentes


if __name__ == "__main__":
    hist = sys.argv[1] if len(sys.argv) > 1 else HIST
    proc = int(sys.argv[2]) if len(sys.argv) > 2 else 12
    sortie = os.path.join(ICI, "resultats", "rejeu_b1bis")
    os.makedirs(sortie, exist_ok=True)
    bis_sim.RES = sortie
    fichiers = sorted(glob.glob(os.path.join(hist, "*.json")))
    t00 = time.time()
    bilan = {"_dossier_historique": "B1/grand-casino-B1/resultats_bis", "fichiers": {}, "non_rejouables": []}
    ident = chang = 0
    for i, p in enumerate(fichiers):
        nom = os.path.splitext(os.path.basename(p))[0]
        with open(p, encoding="utf-8") as f:
            anc = json.load(f)
        cfg = anc.get("_cfg") if isinstance(anc, dict) else None
        if not isinstance(cfg, dict) or not ("variantes" in cfg or "regles" in cfg):
            bilan["non_rejouables"].append(nom)
            continue
        fonction = w_serie if "regles" in cfg else w_partie
        t0 = time.time()
        neuf = lancer(nom, nettoyer(cfg), int(anc["_N"]), fonction=fonction, depart=int(anc.get("_depart", 0)), processus=proc)
        n, diff, absentes = comparer(anc, neuf)
        s = json.dumps(cfg, ensure_ascii=False)
        # ecart le plus grand sur les indicateurs exprimes en part ou en frequence (entre 0 et 1), en points de pourcentage
        fractions = [(k, a, b, ic) for k, a, b, ic in diff if b is not None and not k.startswith("DUREE") and abs(a) <= 1.0 and abs(b) <= 1.0]
        bilan["fichiers"][nom] = {
            "indicateurs": n, "differents": len(diff), "absents": absentes, "N": anc["_N"], "type": "series" if fonction is w_serie else "donnes",
            "ecart_max_points": round(100 * max([abs(a - b) for _, a, b, _ in fractions] or [0.0]), 4),
            "hors_intervalle": sum(1 for _, a, b, ic in fractions if ic is not None and ic == ic and abs(a - b) > ic),
            "mort_subite": ('"ms": "' in s), "absences": ("instable" in s), "expirations": any(x in s for x in ("lent", "X1", "X6")),
            "differences": [{"indicateur": k, "avant": a, "apres": b, "ic95_avant": ic} for k, a, b, ic in diff],
        }
        if diff or absentes:
            chang += 1
            pire = max(diff, key=lambda x: abs(x[1] - x[2]) if x[2] is not None else 0) if diff else None
            print("CHANGE     %-34s %3d indicateur(s) sur %3d ; plus grand ecart : %s %.5f -> %.5f (%.0f s)" % (
                nom, len(diff), n, pire[0] if pire else "-", pire[1] if pire else 0, pire[2] if pire else 0, time.time() - t0), flush=True)
        else:
            ident += 1
            if (i % 20) == 0:
                print("identique  %-34s %3d indicateurs (%.0f s) ... [%d / %d, %.0f s ecoulees]" % (nom, n, time.time() - t0, i + 1, len(fichiers), time.time() - t00), flush=True)
    bilan["_identiques"] = ident
    bilan["_changes"] = chang
    bilan["_python"] = sys.version.split()[0]
    bilan["_ecart_max_points"] = max([f["ecart_max_points"] for f in bilan["fichiers"].values()] or [0.0])
    bilan["_hors_intervalle"] = sum(f["hors_intervalle"] for f in bilan["fichiers"].values())
    bilan["_duree_s"] = round(time.time() - t00, 1)
    with open(os.path.join(ICI, "resultats", "k65_impact_anciens_resultats.json"), "w", encoding="utf-8") as f:
        json.dump(bilan, f, ensure_ascii=False, indent=1)
    print("== Bilan : %d etudes rejouees ; %d identiques ; %d modifiees ; %d fichiers non rejouables (%s) ; %.0f s" % (
        ident + chang, ident, chang, len(bilan["non_rejouables"]), ", ".join(bilan["non_rejouables"]), time.time() - t00))
