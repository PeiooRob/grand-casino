# -*- coding: utf-8 -*-
"""B1 ter - 4. Gains de Credits et d'XP par heure (joueurs honnetes), configuration de travail provisoire.

Usage, depuis le dossier « B1 ter » :   python ter_4_economie.py [N] [H]
  N = parties simulees par table (6000 par defaut) ; H = sessions par moyenne (300 par defaut).

Mesures :
  1. Credits bruts, Credits verses (Economie V2 appliquee telle quelle) et XP par heure, par niveau de joueur, a 2, 3 et
     4 joueurs, aux rythmes typique, rapide et lent ;
  2. sessions de 15 min, 30 min, 1 h, et deuxieme heure d'une session de 2 h ;
  3. avant / apres sur les scenarios S1, S2, S3, S6, S7 et S8 de B1 bis (valeurs publiees, lues dans le dossier historique).
Hypotheses du modele (inchangees depuis B1 bis) : duree des parties par phases, 10 s entre deux parties, XP de
participation a quatre tranches + 0,2 XP par Credit verse. Rien n'est mesure dans le jeu."""
import json
import os
import sys
import time

import eco_ter as E

ICI = os.path.dirname(os.path.abspath(__file__))
GR = "150/340/600"
with open(os.path.join(ICI, "reference", "economie_bis.json"), encoding="utf-8") as f:
    SEUILS = {int(k): v for k, v in json.load(f)["seuils"].items()}
HIST = os.path.join(ICI, "..", "B1", "grand-casino-B1", "resultats_bis", "economie_bis_complement.json")   # LU SEULEMENT

B_SEUL = E.protection("B seul", "B", "aucune")
P0 = E.protection("B + O4r de B1 bis (partages non proteges)", "B", "O4r:6:0.9:0.1", compat=True)
P1 = E.protection("B + O4r etendu aux partages", "B", "O4r:6:0.9:0.1")
P6 = E.protection("B + O4r etendu + plafond de la table 6 500", "B", "O4r:6:0.9:0.1", plafond=(6500, 0.0))
REG_BIS = dict(decideur="tournant", premier="tours", expiration="croire", ms="B")   # regles de B1 bis (comparaison)

NIVEAUX = [("H1", "Debutant prudent"), ("H2", "Joueur occasionnel"), ("H4", "Joueur regulier"), ("H5s", "Joueur experimente"),
           ("H6", "Expert qui s'adapte (apres 5 parties contre les memes joueurs)")]
TABLES = {2: ["H2"], 3: ["H1", "H4"], 4: ["H1", "H2", "H4"]}
# Economie V2 (EconomieConfig.OBJECTIFS_HORAIRES), recopie pour la lecture seulement : objectifs de l'ENSEMBLE du jeu.
OBJECTIFS_V2 = [("Debutant", 2000, 3000), ("Occasionnel", 3000, 4000), ("Regulier", 4000, 5000), ("Experimente", 5000, 6500), ("Expert", 6500, 8000)]


def ligne(a, s):
    return {"brut": round(a["brut"][s], 1), "ic_brut": round(a["ic_brut"][s], 1), "verse": round(a["verse"][s], 1), "xp": round(a["xp"][s], 1),
            "victoires": round(a["vict"][s], 2), "partages": round(a["partages"][s], 2), "parties": round(a["parties"], 2),
            "perte_entente": round(a["perte_entente"][s], 1), "perte_rythme": round(a["perte_rythme"][s], 1), "perte_plafond": round(a["perte_plafond"][s], 1),
            "heures_touchees": round(a["heures_touchees"][s], 4)}


if __name__ == "__main__":
    N = int(sys.argv[1]) if len(sys.argv) > 1 else 6000
    H = int(sys.argv[2]) if len(sys.argv) > 2 else 300
    t00 = time.time()
    out = {"_N": N, "_H": H, "grille": GR, "regles": E.REGLES, "seuils_duree": SEUILS, "cible_brut_protocole": E.CIBLE_BRUT, "plafond_versement_v2": E.PLAFOND_V2,
           "objectifs_horaires_v2": OBJECTIFS_V2,
           "_note": "Simulations hors du jeu ; configuration de travail provisoire ; Economie V2 lue et appliquee sans modification."}

    print("== 1. Credits et XP par heure selon le niveau (compte suivi = siege 0) ; protection : B + O4r etendu aux partages")
    ech = {}
    niv = []
    for i, (prof, lib) in enumerate(NIVEAUX):
        for n in (2, 3, 4):
            profils = [prof] + TABLES[n]
            if prof == "H6":
                e = E.echantillon_series(profils, n, max(200, N // 5), rythmes=("typique", "rapide", "lent"), graine0=810000 + 1000 * (10 * i + n))
            else:
                e = E.echantillon(profils, n, N, graine0=800000 + 1000 * (10 * i + n))
            ech[(prof, n)] = e
            vic = sum(1 for x in e if x[0] == "seul" and x[3] is None and x[1][0] == 0) / len(e)
            par = sum(1 for x in e if x[0] == "partage" and 0 in x[1]) / len(e)
            for rythme in ("typique", "rapide", "lent"):
                sc = {"n": n, "ech": e, "rythme": rythme}
                a = E.moyenne(sc, GR, P1, SEUILS[n], H=H, graine=3)
                b = E.moyenne(sc, GR, B_SEUL, SEUILS[n], H=H, graine=3)
                c = E.moyenne(sc, GR, P6, SEUILS[n], H=H, graine=3)
                lig = {"profil": prof, "niveau": lib, "n": n, "table": profils, "rythme": rythme, "victoires_pct": round(100 * vic, 1), "partages_pct": round(100 * par, 1),
                       "P1": ligne(a, 0), "B_seul": ligne(b, 0), "P6": ligne(c, 0)}
                niv.append(lig)
                print("   %-3s %dj %-7s | victoires %4.1f %% partages %4.1f %% | %4.1f parties/h | bruts %5.0f ±%3.0f | verses %5.0f | XP %4.0f | sans anti-entente %5.0f | avec plafond de table %5.0f" % (
                    prof, n, rythme, 100 * vic, 100 * par, a["parties"], a["brut"][0], a["ic_brut"][0], a["verse"][0], a["xp"][0], b["brut"][0], c["brut"][0]), flush=True)
    out["niveaux"] = niv

    print("== 2. Durees de session (rythme typique, protection B + O4r etendu) : Credits verses et XP cumules du compte suivi")
    ses = []
    for prof, lib in NIVEAUX:
        for n in (2, 3, 4):
            sc = {"n": n, "ech": ech[(prof, n)], "rythme": "typique"}
            lig = {"profil": prof, "niveau": lib, "n": n}
            for nom, duree, mesure in (("15 min", 900.0, 0.0), ("30 min", 1800.0, 0.0), ("1 h", 3600.0, 0.0), ("2e heure", 7200.0, 3600.0)):
                a = E.moyenne(sc, GR, P1, SEUILS[n], H=H, graine=4, duree=duree, mesure=mesure)
                lig[nom] = {"brut": round(a["brut"][0], 1), "verse": round(a["verse"][0], 1), "xp": round(a["xp"][0], 1), "parties": round(a["parties"], 2)}
            ses.append(lig)
            print("   %-3s %dj | 15 min %4.0f Credits %3.0f XP (%.1f parties) | 30 min %4.0f / %3.0f | 1 h %5.0f / %4.0f | 2e heure %5.0f / %4.0f" % (
                prof, n, lig["15 min"]["verse"], lig["15 min"]["xp"], lig["15 min"]["parties"], lig["30 min"]["verse"], lig["30 min"]["xp"],
                lig["1 h"]["verse"], lig["1 h"]["xp"], lig["2e heure"]["verse"], lig["2e heure"]["xp"]), flush=True)
    out["sessions"] = ses

    print("== 3. Avant / apres sur les scenarios de B1 bis (compte suivi)")
    with open(HIST, encoding="utf-8") as f:
        hist = json.load(f)
    SC = [
        ("S1 deux amis honnetes (duel)", ["H5s", "H5s"], 2, None, "typique", 0),
        ("S2 niveaux tres differents (H5s-H1)", ["H5s", "H1"], 2, None, "typique", 0),
        ("S3 experimente contre 3 debutants (4j)", ["H5s", "H1", "H1", "H1"], 4, None, "typique", 0),
        ("S6 joueur honnete (compte 2) face a une paire complice (3j)", ["X4", "X4", "H5s"], 3, (0, 1), "typique", 2),
        ("S7 serveur peu peuple : les 3 memes joueurs (3j)", ["H2", "H4", "H5s"], 3, None, "typique", 0),
        ("S8 deux joueurs honnetes RAPIDES", ["H5s", "H5s"], 2, None, "rapide", 0),
    ]
    av = []
    for i, (nom, profils, n, compl, rythme, suivi) in enumerate(SC):
        # valeurs publiees de B1 bis : colonne « 0 » de son tableau = siege 0 ; on ne les reprend que si le compte suivi est le siege 0
        h_sans = hist.get(nom + "|B") if suivi == 0 else None
        h_o4r = hist.get(nom + "|B+O4r:6:0.9:0.1") if suivi == 0 else None
        e_bis = E.echantillon(profils, n, N, complices=compl, graine0=900000 + 10000 * i, regles=REG_BIS)
        e_ter = E.echantillon(profils, n, N, complices=compl, graine0=900000 + 10000 * i)
        r = {}
        for cle, e, prot in (("modele_bisB_P0", e_bis, P0), ("modele_terA_P0", e_ter, P0), ("modele_terA_P1", e_ter, P1), ("modele_terA_Bseul", e_ter, B_SEUL), ("modele_terA_P6", e_ter, P6)):
            a = E.moyenne({"n": n, "ech": e, "rythme": rythme}, GR, prot, SEUILS[n], H=H, graine=5)
            r[cle] = ligne(a, suivi)
        lig ={"scenario": nom, "n": n, "rythme": rythme, "suivi": suivi,
               "b1bis_publie_B": ({"brut": round(h_sans["brut0"], 1), "verse": round(h_sans["verse0"], 1), "xp": round(h_sans["xp0"], 1)} if h_sans else None),
               "b1bis_publie_B_O4r": ({"brut": round(h_o4r["brut0"], 1), "verse": round(h_o4r["verse0"], 1), "xp": round(h_o4r["xp0"], 1)} if h_o4r else None)}
        lig.update(r)
        av.append(lig)
        print("   %-58s | B1 bis publie (B + O4r) %s | meme modele rejoue ici %5.0f | mort subite A %5.0f | + partages proteges %5.0f (verse %5.0f, XP %4.0f) | + plafond de table %5.0f" % (
            nom, ("%5.0f" % h_o4r["brut0"]) if h_o4r else "  -  ", r["modele_bisB_P0"]["brut"], r["modele_terA_P0"]["brut"], r["modele_terA_P1"]["brut"],
            r["modele_terA_P1"]["verse"], r["modele_terA_P1"]["xp"], r["modele_terA_P6"]["brut"]), flush=True)
    out["avant_apres"] = av

    out["_duree_s"] = round(time.time() - t00, 1)
    with open(os.path.join(ICI, "resultats", "economie_ter.json"), "w", encoding="utf-8") as f:
        json.dump(out, f, ensure_ascii=False, indent=1)
    print("== Termine en %.0f s : resultats/economie_ter.json" % (time.time() - t00))
