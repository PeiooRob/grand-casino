# -*- coding: utf-8 -*-
"""B1 quater - 4. Nouvelle comparaison economique : P1, P6 et la variante « franchise » de la contre-verification.

Usage, depuis la copie de travail :   python -I -B qua_4_economie.py [N] [H]
  N = parties simulees par scenario (6000 par defaut, comme B1 ter) ; H = heures simulees par cas (300 par defaut).
Ecrit resultats/economie_qua.json et affiche un journal lisible.

Protections comparees (demande du 18/12/2026) :
  B   protection contre les parties anormalement rapides, seule (temoin sans anti-entente) ;
  P1  B + O4r etendu aux partages (6 victoires ; 90 % ; x0,1)                     [B1 ter, inchange] ;
  P6  P1 + plafond strict de 6 500 Credits bruts par compte sur 60 min glissantes [B1 ter, inchange] ;
  PV  variante de la contre-verification : P6 dont les 3 000 premiers Credits bruts de l'heure echappent a O4r ;
  PS  piste supplementaire etudiee ici : PV + sous-plafond selon la taille de la table (voir SOUS) ;
  PT  piste supplementaire complete : PS en duel et a trois joueurs ; a quatre joueurs, plafond seul (sans O4r) ;
  sensibilite : franchise de 2 000 et de 4 000 ; plafond seul (sans O4r) ; franchise sans plafond.

Methode :
  - les echantillons d'issues sont regeneres avec LES MEMES graines que B1 ter (ter_2_k64.py et ter_4_economie.py) :
    B1 ter n'avait garde que les moyennes, pas les issues ; les valeurs B, P1 et P6 recalculees sont comparees une a
    une aux valeurs stockees de B1 ter (controle d'identite) ; la campagne de B1 ter n'est pas relancee ;
  - les seuils du protocole ne changent pas : cible de 6 500 Credits bruts par heure et par compte ; un abus ne doit pas
    rapporter plus de 1,25 fois le rendement legitime d'un experimente a la meme table (reference de B1 ter : H5s au
    rythme rapide sous P1, lue dans economie_ter.json des resultats de B1 ter, voir chemins.py) ;
  - l'Economie V2 est appliquee telle quelle (tranches, plafond de versement de 9 000).
Tous les parametres nouveaux (franchise, sous-plafonds) sont des hypotheses de travail. Hors du jeu."""
import hashlib
import json
import math
import os
import pickle
import subprocess
import sys
import time

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)

import eco_ter as E      # noqa: E402
import ter_2_k64 as K    # noqa: E402

RES = os.path.join(ICI, "resultats")
import chemins          # noqa: E402  (fichiers de B1 ter : copie locale ou ../B1 ter/)
TER = chemins.RESULTATS_TER
GR = K.GR
CAP = 6500
FRANCHISE = 3000
O4R = "O4r:6:0.9:0.1"

with open(os.path.join(TER, "k64_protections.json"), encoding="utf-8") as f:
    K64 = json.load(f)
with open(os.path.join(TER, "economie_ter.json"), encoding="utf-8") as f:
    ECO = json.load(f)

# reference du critere « 1,25 » : celle de B1 ter, inchangee (H5s, rythme rapide, sous P1)
REF = {n: next(x for x in ECO["niveaux"] if x["profil"] == "H5s" and x["n"] == n and x["rythme"] == "rapide")["P1"]["brut"] for n in (2, 3, 4)}
# piste supplementaire : sous-plafond = 1,25 x la reference, arrondi a 50 Credits par defaut, jamais au-dessus de 6 500
SOUS = {n: int(min(CAP, 50 * math.floor(1.25 * REF[n] / 50.0))) for n in (2, 3, 4)}

B = K.B_SEUL
P1 = K.PROTS[1]
P6 = K.PROTS[6]
PV = E.protection("PV P6 + franchise : les 3 000 premiers bruts de l'heure echappent a O4r", "B", O4R, plafond=(CAP, 0.0), franchise=FRANCHISE)
PS = {n: E.protection("PS PV + sous-plafond selon la taille de table (%d a %d joueurs)" % (SOUS[n], n), "B", O4R, plafond=(SOUS[n], 0.0), franchise=FRANCHISE)
      for n in (2, 3, 4)}
# PT : reglage par taille de table. Duel et 3 joueurs : comme PS ; 4 joueurs : plafond de 6 500 seul, sans O4r.
PT = {2: dict(PS[2], nom="PT reglage par taille de table (2 joueurs : franchise 3 000 + sous-plafond %d)" % SOUS[2]),
      3: dict(PS[3], nom="PT reglage par taille de table (3 joueurs : franchise 3 000 + sous-plafond %d)" % SOUS[3]),
      4: E.protection("PT reglage par taille de table (4 joueurs : plafond de 6 500 seul, sans O4r)", "B", "aucune", plafond=(CAP, 0.0))}
PV2 = E.protection("PV avec franchise de 2 000", "B", O4R, plafond=(CAP, 0.0), franchise=2000)
PV4 = E.protection("PV avec franchise de 4 000", "B", O4R, plafond=(CAP, 0.0), franchise=4000)
P9 = E.protection("P9 plafond strict seul (6 500), sans O4r", "B", "aucune", plafond=(CAP, 0.0))
PF = E.protection("PF franchise sans plafond (P1 + franchise de 3 000)", "B", O4R, franchise=FRANCHISE)
COURTS = ["B", "P1", "P6", "PV", "PS", "PT", "PV2000", "PV4000", "P9", "PF"]
PRINCIPALES = ["B", "P1", "P6", "PV", "PS", "PT"]


def prots(n, lesquelles=COURTS):
    tous = {"B": B, "P1": P1, "P6": P6, "PV": PV, "PS": PS[n], "PT": PT[n], "PV2000": PV2, "PV4000": PV4, "P9": P9, "PF": PF}
    return [(c, tous[c]) for c in lesquelles]


HON = list(K.HONNETES) + [
    # scenarios ajoutes pour les debutants (a la suite : les 13 premiers gardent leurs graines de B1 ter)
    ("debutants_duel", "Deux debutants (duel)", ["H1", "H2"], 2, None, False, 0),
    ("debutants_table4", "Quatre debutants ou occasionnels (4 joueurs)", ["H1", "H1", "H2", "H0"], 4, None, False, 0),
]
NIVEAUX = [("H1", "Debutant prudent"), ("H2", "Joueur occasionnel"), ("H4", "Joueur regulier"), ("H5s", "Joueur experimente"),
           ("H6", "Expert qui s'adapte (apres 5 parties contre les memes joueurs)")]
TABLES = {2: ["H2"], 3: ["H1", "H4"], 4: ["H1", "H2", "H4"]}


# ------------------------------------------------------------------ cache local des echantillons (non archive)
def _empreinte_modules():
    h = hashlib.sha256()
    for nom in ("bluff.py", "eco_ter.py", "cloture.py", "bis_sim.py"):
        with open(os.path.join(ICI, nom), "rb") as f:
            h.update(f.read())
    return h.hexdigest()[:12]


def en_cache(cle, fabriquer):
    """Les echantillons dependent seulement des modules et des graines : on les garde entre deux lancements."""
    d = os.path.join(RES, "_cache_" + _empreinte_modules())
    os.makedirs(d, exist_ok=True)
    chemin = os.path.join(d, cle + ".pkl")
    if os.path.exists(chemin):
        with open(chemin, "rb") as f:
            return pickle.load(f)
    x = fabriquer()
    with open(chemin, "wb") as f:
        pickle.dump(x, f)
    return x


def ech_honnete(i, N):
    cle, lib, profils, n, compl, serie, suivi = HON[i]
    if serie:
        return en_cache("hon_%s_%d" % (cle, N), lambda: E.echantillon_series(profils, n, max(200, N // 5), graine0=700000 + 10000 * i))
    return en_cache("hon_%s_%d" % (cle, N), lambda: E.echantillon(profils, n, N, rythmes=("typique", "rapide"), complices=compl, graine0=600000 + 10000 * i))


def ech_niveau(i, n, N):
    prof = NIVEAUX[i][0]
    profils = [prof] + TABLES[n]
    if prof == "H6":
        return en_cache("niv_%s_%d_%d" % (prof, n, N), lambda: E.echantillon_series(profils, n, max(200, N // 5), rythmes=("typique", "rapide", "lent"),
                                                                                    graine0=810000 + 1000 * (10 * i + n)))
    return en_cache("niv_%s_%d_%d" % (prof, n, N), lambda: E.echantillon(profils, n, N, graine0=800000 + 1000 * (10 * i + n)))


def ligne(a, s):   # meme forme que ter_4_economie.py (comparaison directe avec economie_ter.json)
    return {"brut": round(a["brut"][s], 1), "ic_brut": round(a["ic_brut"][s], 1), "verse": round(a["verse"][s], 1), "xp": round(a["xp"][s], 1),
            "victoires": round(a["vict"][s], 2), "partages": round(a["partages"][s], 2), "parties": round(a["parties"], 2),
            "perte_entente": round(a["perte_entente"][s], 1), "perte_rythme": round(a["perte_rythme"][s], 1), "perte_plafond": round(a["perte_plafond"][s], 1),
            "heures_touchees": round(a["heures_touchees"][s], 4)}


class Controle:
    """Compare les valeurs recalculees a celles de B1 ter (resultats de B1 ter, non modifies ; voir chemins.py)."""

    def __init__(self):
        self.ok = 0
        self.ecarts = []

    def voir(self, ou, calcule, stocke):
        if calcule == stocke:
            self.ok += 1
        else:
            self.ecarts.append({"ou": ou, "calcule": calcule, "stocke": stocke})

    def bilan(self):
        par = {}
        for e in self.ecarts:
            par.setdefault(e["ou"].split("|")[1] if "|" in e["ou"] else e["ou"], 0)
            par[e["ou"].split("|")[1] if "|" in e["ou"] else e["ou"]] += 1
        def relatif(e):
            a, b = e["calcule"], e["stocke"]
            if not (isinstance(a, list) and isinstance(b, list)):
                return 0.0
            return max((abs(x - y) / abs(y) for x, y in zip(a, b) if isinstance(x, (int, float)) and isinstance(y, (int, float)) and y), default=0.0)

        def exemple(ou):
            e = next((e for e in self.ecarts if e["ou"] == ou), None)
            return {"ou": ou, "calcule": e["calcule"][0], "stocke": e["stocke"][0]} if e else None

        credits = [e for e in self.ecarts if e["ou"].split("|")[-1] in ("brut", "verse")]
        return {"identiques": self.ok, "differents": len(self.ecarts), "par_scenario": par, "exemples": self.ecarts[:12],
                # K-69 : ecart relatif maximal sur les Credits (bruts ou verses) et deux exemples (compte suivi, protection P1)
                "ecart_relatif_max_credits": max((relatif(e) for e in credits), default=0.0),
                "exemple_credits": exemple("honnetes|adaptatif_3debutants|typique|P1|brut"),
                "exemple_credits_2e_heure": exemple("etabli|adaptatif_3debutants|typique|P1|brut"),
                "ecarts": self.ecarts}


def pct(a, b):
    return 100.0 * (a / b - 1.0) if b else 0.0


if __name__ == "__main__":
    N = int(sys.argv[1]) if len(sys.argv) > 1 else 6000
    H = int(sys.argv[2]) if len(sys.argv) > 2 else 300
    t00 = time.time()
    complet = (N == K64["_N"] and H == K64["_H"])
    out = {"_N": N, "_H": H, "grille": GR, "regles": E.REGLES, "seuils_duree": K.SEUILS, "vitesse_max": K.VMAX, "cible_brut_protocole": E.CIBLE_BRUT,
           "plafond_versement_v2": E.PLAFOND_V2, "franchise": FRANCHISE, "plafond_travail": CAP, "reference_125": REF, "sous_plafonds_PS": SOUS,
           "protections": {c: p["nom"] for c, p in prots(2)},
           "_note": "Simulations hors du jeu. Franchise, plafond de travail et sous-plafonds : hypotheses de travail, rien de valide. "
                    "Economie V2 lue et appliquee sans modification."}
    out["protections"]["PT"] = "PT reglage par taille de table : 2 et 3 joueurs comme PS ; 4 joueurs : plafond de 6 500 seul, sans O4r"
    out["protections"]["PS"] = "PS PV + sous-plafond selon la taille de table (%s)" % ", ".join("%d joueurs : %d" % (n, SOUS[n]) for n in (2, 3, 4))
    print("== Reference du critere 1,25 (B1 ter, inchangee) : %s ; sous-plafonds de la piste PS : %s" % (
        ", ".join("%d j %.0f" % (n, REF[n]) for n in REF), ", ".join("%d j %d" % (n, SOUS[n]) for n in SOUS)))
    ctl = Controle()

    # ------------------------------------------------------------------ 1. joueurs honnetes, premiere heure
    print("== 1. Joueurs honnetes, 1re heure : Credits bruts du compte suivi (ecart avec B seul ; part des heures ou une recompense est reduite)")
    ech = {}
    for i, x in enumerate(HON):
        t0 = time.time()
        ech[x[0]] = ech_honnete(i, N)
        inc = sum(1 for e in ech[x[0]] if len(e) > 4)
        print("   echantillon %-22s %5d parties (%3.0f s) ; parties avec incident de cloture : %d" % (x[0], len(ech[x[0]]), time.time() - t0, inc), flush=True)
    hon = {}
    for cle, lib, profils, n, compl, serie, suivi in HON:
        for rythme in ("typique", "rapide"):
            sc = {"n": n, "ech": ech[cle], "rythme": rythme}
            lig = {"libelle": lib, "n": n, "suivi": suivi, "profils": profils}
            txt = []
            for c, p in prots(n):
                a = E.moyenne(sc, GR, p, K.SEUILS[n], H=H, graine=1)
                lig[c] = K.resume(a, n)
                if c in PRINCIPALES and c != "B":
                    txt.append("%s %5.0f (%+5.1f %% ; %4.1f %% h)" % (c, a["brut"][suivi], pct(a["brut"][suivi], lig["B"]["brut"][suivi]), 100 * a["heures_touchees"][suivi]))
            if complet and ("%s|%s" % (cle, rythme)) in K64["honnetes"]:
                st = K64["honnetes"]["%s|%s" % (cle, rythme)]
                for c, p in (("B", "B seul"), ("P1", P1["nom"]), ("P6", P6["nom"])):
                    for champ in ("brut", "verse", "xp", "vict", "partages", "partages_reduits", "heures_touchees"):
                        ctl.voir("honnetes|%s|%s|%s|%s" % (cle, rythme, c, champ), lig[c][champ], st[p][champ])
            hon["%s|%s" % (cle, rythme)] = lig
            print("   %-22s %-7s B %5.0f ± %3.0f | %s" % (cle, rythme, lig["B"]["brut"][suivi], lig["B"]["ic_brut"][suivi], " | ".join(txt)), flush=True)
    out["honnetes"] = hon

    # ------------------------------------------------------------------ 2. deuxieme heure
    print("== 2. Joueurs honnetes, 2e heure d'une session de 2 h (compteurs deja charges)")
    h2 = {}
    for cle, lib, profils, n, compl, serie, suivi in HON:
        for rythme in ("typique", "rapide"):
            sc = {"n": n, "ech": ech[cle], "rythme": rythme}
            lig = {"libelle": lib, "n": n, "suivi": suivi}
            txt = []
            for c, p in prots(n, ["B", "P1", "P6", "PV", "PS", "PT", "P9"]):
                a = E.moyenne(sc, GR, p, K.SEUILS[n], H=H, graine=2, duree=7200.0, mesure=3600.0)
                lig[c] = K.resume(a, n)
                if c != "B":
                    txt.append("%s %5.0f (%+5.1f %%)" % (c, a["brut"][suivi], pct(a["brut"][suivi], lig["B"]["brut"][suivi])))
            if complet and ("%s|%s" % (cle, rythme)) in K64["honnetes_regime_etabli"]:
                st = K64["honnetes_regime_etabli"]["%s|%s" % (cle, rythme)]
                for c, p in (("B", "B seul"), ("P1", P1["nom"]), ("P6", P6["nom"])):
                    for champ in ("brut", "verse", "heures_touchees"):
                        ctl.voir("etabli|%s|%s|%s|%s" % (cle, rythme, c, champ), lig[c][champ], st[p][champ])
            h2["%s|%s" % (cle, rythme)] = lig
            print("   %-22s %-7s B %5.0f | %s" % (cle, rythme, lig["B"]["brut"][suivi], " | ".join(txt)), flush=True)
    out["honnetes_2e_heure"] = h2

    # ------------------------------------------------------------------ 3. par niveau de joueur
    print("== 3. Par niveau de joueur (tables de B1 ter : le compte suivi affronte une population melangee)")
    niv = []
    for i, (prof, lib) in enumerate(NIVEAUX):
        for n in (2, 3, 4):
            e = ech_niveau(i, n, N)
            for rythme in ("typique", "rapide"):
                sc = {"n": n, "ech": e, "rythme": rythme}
                lig = {"profil": prof, "niveau": lib, "n": n, "rythme": rythme}
                txt = []
                for c, p in prots(n, ["B", "P1", "P6", "PV", "PS", "PT", "P9"]):
                    a = E.moyenne(sc, GR, p, K.SEUILS[n], H=H, graine=3)
                    lig[c] = ligne(a, 0)
                    txt.append("%s %5.0f" % (c, a["brut"][0]))
                if complet:
                    st = next(x for x in ECO["niveaux"] if x["profil"] == prof and x["n"] == n and x["rythme"] == rythme)
                    for c, p in (("B", "B_seul"), ("P1", "P1"), ("P6", "P6")):
                        ctl.voir("niveaux|%s %dj|%s|%s" % (prof, n, rythme, c), lig[c], st[p])
                niv.append(lig)
                print("   %-3s %dj %-7s | %s | verse PV %5.0f | heures touchees P1 %4.1f %% PV %4.1f %% PS %4.1f %%" % (
                    prof, n, rythme, " | ".join(txt), lig["PV"]["verse"], 100 * lig["P1"]["heures_touchees"], 100 * lig["PV"]["heures_touchees"],
                    100 * lig["PS"]["heures_touchees"]), flush=True)
    out["niveaux"] = niv

    # ------------------------------------------------------------------ 4. abus nommes
    print("== 4. Comptes complices, motifs nommes : compte le mieux paye / total du groupe (bruts, 1re heure), au seuil de duree puis a vitesse maximale")
    ab = {}
    for n in (2, 3, 4):
        for cle, (lib, fr) in K.abus_nommes(n).items():
            for allure in ("seuil", "vmax"):
                lig = {"libelle": lib, "n": n}
                txt = []
                for c, p in prots(n):
                    r = K.jouer_motif(n, fr, p, allure)
                    r2 = K.jouer_motif(n, fr, p, allure, duree=7200.0, mesure=3600.0)
                    lig[c] = {"brut": [round(x, 1) for x in r["brut"]], "verse": [round(x, 1) for x in r["verse"]], "parties": r["parties"],
                              "xp": [round(x, 1) for x in r["xp"]], "brut_etabli": [round(x, 1) for x in r2["brut"]],
                              "verse_etabli": [round(x, 1) for x in r2["verse"]]}
                    if c in PRINCIPALES:
                        txt.append("%s %5.0f/%5.0f" % (c, max(r["brut"]), sum(r["brut"])))
                if complet:
                    st = K64["abus"]["%d|%s|%s" % (n, cle, allure)]
                    for c, p in (("B", "B seul"), ("P1", P1["nom"]), ("P6", P6["nom"])):
                        for champ in ("brut", "verse", "brut_etabli"):
                            ctl.voir("abus|%dj %s %s|%s|%s" % (n, cle, allure, c, champ), lig[c][champ], st[p][champ])
                ab["%d|%s|%s" % (n, cle, allure)] = lig
                print("   %dj %-24s %-5s %s" % (n, cle, allure, " | ".join(txt)), flush=True)
    out["abus"] = ab

    # ------------------------------------------------------------------ 5. adversaire adaptatif
    print("== 5. Groupe complice qui choisit sa meilleure strategie (grille de B1 ter, au seuil de duree) : compte le mieux paye, et total du groupe")
    adapt = {}
    for n in (2, 3, 4):
        gr = K.grille_adaptative(n)
        for c, p in prots(n):
            best = best2 = tot = tot2 = None
            for desc, fr in gr:
                r = K.jouer_motif(n, fr, p, "seuil")
                x = max(r["brut"])
                if best is None or x > best[0] + 1e-9:
                    best = (x, desc, [round(v) for v in r["brut"]], [round(v) for v in r["verse"]])
                if tot is None or sum(r["brut"]) > tot[0] + 1e-9:
                    tot = (sum(r["brut"]), desc, [round(v) for v in r["brut"]], [round(v) for v in r["verse"]])
                r2 = K.jouer_motif(n, fr, p, "seuil", duree=7200.0, mesure=3600.0)
                x2 = max(r2["brut"])
                if best2 is None or x2 > best2[0] + 1e-9:
                    best2 = (x2, desc, [round(v) for v in r2["brut"]], [round(v) for v in r2["verse"]])
                if tot2 is None or sum(r2["brut"]) > tot2[0] + 1e-9:
                    tot2 = (sum(r2["brut"]), desc, [round(v) for v in r2["brut"]], [round(v) for v in r2["verse"]])
            adapt["%d|%s" % (n, c)] = {
                "heure1": {"brut_max": round(best[0]), "strategie": best[1], "brut": best[2], "verse": best[3], "rapport_125": round(best[0] / REF[n], 3)},
                "etabli": {"brut_max": round(best2[0]), "strategie": best2[1], "brut": best2[2], "verse": best2[3], "rapport_125": round(best2[0] / REF[n], 3)},
                "groupe_heure1": {"total": round(tot[0]), "strategie": tot[1], "brut": tot[2], "verse": tot[3]},
                "groupe_etabli": {"total": round(tot2[0]), "strategie": tot2[1], "brut": tot2[2], "verse": tot2[3]},
                "strategies": len(gr)}
            if complet and c in ("B", "P1", "P6"):
                st = K64["adaptatif"]["%d|%s" % (n, {"B": "B seul", "P1": P1["nom"], "P6": P6["nom"]}[c])]
                ctl.voir("adaptatif|%dj|%s|heure1" % (n, c), [round(best[0]), best[2]], [st["heure1"]["brut_max"], st["heure1"]["brut"]])
                ctl.voir("adaptatif|%dj|%s|etabli" % (n, c), [round(best2[0]), best2[2]], [st["etabli"]["brut_max"], st["etabli"]["brut"]])
            print("   %dj %-6s compte le mieux paye %6.0f bruts (verse %5.0f) = x %.2f la reference %s | 2e heure %6.0f | total du groupe %6.0f (verse %5.0f)" % (
                n, c, best[0], max(best[3]), best[0] / REF[n], {k: v for k, v in best[1].items() if v}, best2[0], tot[0], sum(tot[3])), flush=True)
    out["adaptatif"] = adapt

    # ------------------------------------------------------------------ 6. changements de table, de serveur, de comptes (complices)
    print("== 6. Comptes complices qui se deplacent (nourrissage a sens unique, au seuil de duree) : bruts du compte principal")
    dep = {}
    for n in (2, 3, 4):
        fr = [(1, "seul", [(0,)])]
        cas = {"aucun deplacement": None,
               "changement de serveur toutes les 5 parties (60 s perdues)": {"toutes": 5, "cout": 60.0, "quoi": "serveur"},
               "nouveaux comptes complices toutes les 5 parties (60 s perdues)": {"toutes": 5, "cout": 60.0, "quoi": "comptes", "sieges": list(range(1, n))}}
        for nom_cas, saut in cas.items():
            for c, p in prots(n, ["P1", "P6", "PV", "PS", "PT", "P9"]):
                for mem in ("profil", "serveur"):
                    q = dict(p, memoire=mem)
                    r = K.jouer_motif(n, fr, q, "seuil", saut=saut)
                    dep["%d|%s|%s|%s" % (n, nom_cas, c, mem)] = {"brut0": round(r["brut"][0]), "verse0": round(r["verse"][0]), "parties": r["parties"]}
                    if complet and c in ("P1", "P6") and n in (2, 4):
                        st = K64["deplacements"]["%d|%s|%s|%s" % (n, nom_cas, p["nom"], mem)]
                        ctl.voir("deplacements|%dj %s|%s|%s" % (n, nom_cas, c, mem), dep["%d|%s|%s|%s" % (n, nom_cas, c, mem)], st)
            print("   %dj %-62s %s" % (n, nom_cas, " | ".join("%s %s" % (c, "/".join("%5d" % dep["%d|%s|%s|%s" % (n, nom_cas, c, mem)]["brut0"] for mem in ("profil", "serveur")))
                                                           for c in ("P1", "P6", "PV", "PS", "PT", "P9"))), flush=True)
    print("      (premiere valeur : compteurs gardes dans le profil ; seconde : compteurs perdus en changeant de serveur)")
    out["deplacements_complices"] = dep

    # ------------------------------------------------------------------ 7. joueurs honnetes qui changent de table
    print("== 7. Joueur honnete dominant qui change d'adversaires toutes les 3 parties (60 s perdues) ou qui reste a la meme table")
    hd = {}
    for cle in ("expert_debutant", "adaptatif_debutant", "adaptatif_hasard", "expert_3debutants", "adaptatif_3debutants"):
        lib, profils, n, suivi = [(x[1], x[2], x[3], x[6]) for x in HON if x[0] == cle][0]
        for rythme in ("typique", "rapide"):
            lig = {"libelle": lib, "n": n}
            txt = []
            for nom_cas, saut in (("reste", None), ("change", {"toutes": 3, "cout": 60.0, "quoi": "comptes", "sieges": list(range(1, n))})):
                sc = {"n": n, "ech": ech[cle], "rythme": rythme}
                if saut:
                    sc["saut"] = saut
                for c, p in prots(n, ["B", "P1", "P6", "PV", "PS", "PT"]):
                    a = E.moyenne(sc, GR, p, K.SEUILS[n], H=H, graine=6)
                    lig["%s|%s" % (nom_cas, c)] = {"brut": round(a["brut"][suivi], 1), "verse": round(a["verse"][suivi], 1),
                                                    "heures_touchees": round(a["heures_touchees"][suivi], 4), "parties": round(a["parties"], 2)}
                txt.append("%s : %s" % (nom_cas, " ".join("%s %5.0f" % (c, lig[nom_cas + "|" + c]["brut"]) for c in ("B", "P1", "P6", "PV", "PS", "PT"))))
            hd["%s|%s" % (cle, rythme)] = lig
            print("   %-22s %-7s %s" % (cle, rythme, " || ".join(txt)), flush=True)
    out["honnetes_deplacements"] = hd

    # ------------------------------------------------------------------ 8. tables avec un joueur inactif ou lent : avant / apres K-66
    print("== 8. Une heure a une table ou un joueur est inactif ou lent (P1, rythme typique) : avant (modules de B1 ter) et apres (K-66, K-67)")
    r = subprocess.run([sys.executable, "-I", "-B", os.path.join(ICI, "temoin_ter.py"), "incidents"], cwd=chemins.REFERENCE_TER,
                       capture_output=True, text=True, env=dict(os.environ, PYTHONDONTWRITEBYTECODE="1"))
    if r.returncode != 0:
        raise SystemExit("temoin B1 ter en echec :\n" + r.stderr)
    avant = json.loads(r.stdout.strip().splitlines()[-1])
    import temoin_ter
    apres = json.loads(json.dumps(temoin_ter.incidents()))
    inc = []
    for a, b in zip(avant, apres):
        inc.append({"cle": a["cle"], "libelle": a["libelle"], "noms": a["noms"], "n": a["n"], "avant": a, "apres": b})
        print("   %-16s %s" % (a["cle"], " ".join(a["noms"])))
        print("      avant : Credits bruts %s | XP %s | victoires %s | %.1f parties/h" % (a["brut"], a["xp"], a["vict"], a["parties"]))
        print("      apres : Credits bruts %s | XP %s | victoires %s | %.1f parties/h | parties closes avec incident : %.1f %%" % (
            b["brut"], b["xp"], b["vict"], b["parties"], 100 * b["avec_cloture"]), flush=True)
    out["incidents_avant_apres"] = inc

    # ------------------------------------------------------------------ 9. synthese
    print("== 9. Synthese")
    syn = {}
    x = hon["adaptatif_hasard|typique"]
    syn["cas_extreme_typique_h1"] = {c: {"brut": x[c]["brut"][0], "verse": x[c]["verse"][0], "ecart_pct": round(pct(x[c]["brut"][0], x["B"]["brut"][0]), 1)} for c in COURTS}
    x = hon["adaptatif_hasard|rapide"]
    syn["cas_extreme_rapide_h1"] = {c: {"brut": x[c]["brut"][0], "verse": x[c]["verse"][0], "ecart_pct": round(pct(x[c]["brut"][0], x["B"]["brut"][0]), 1)} for c in COURTS}
    x = h2["adaptatif_hasard|typique"]
    syn["cas_extreme_typique_h2"] = {c: {"brut": x[c]["brut"][0], "ecart_pct": round(pct(x[c]["brut"][0], x["B"]["brut"][0]), 1)} for c in ("B", "P1", "P6", "PV", "PS", "PT", "P9")}
    print("   cas extreme (expert adapte contre un joueur au hasard, duel, typique, 1re heure) : %s" % " | ".join(
        "%s %.0f (%+.1f %%)" % (c, v["brut"], v["ecart_pct"]) for c, v in syn["cas_extreme_typique_h1"].items()))
    print("   meme cas, 2e heure : %s" % " | ".join("%s %.0f (%+.1f %%)" % (c, v["brut"], v["ecart_pct"]) for c, v in syn["cas_extreme_typique_h2"].items()))
    syn["rapport_125"] = {c: [adapt["%d|%s" % (n, c)]["heure1"]["rapport_125"] for n in (2, 3, 4)] for c in COURTS}
    syn["abus_max"] = {c: [adapt["%d|%s" % (n, c)]["heure1"]["brut_max"] for n in (2, 3, 4)] for c in COURTS}
    for c in COURTS:
        print("   %-6s meilleur abus %s bruts ; rapport a la reference %s (seuil 1,25) %s" % (
            c, " / ".join("%5d" % v for v in syn["abus_max"][c]), " / ".join("%.2f" % v for v in syn["rapport_125"][c]),
            "respecte" if max(syn["rapport_125"][c]) <= 1.25 + 1e-9 else "NON respecte"))
    # cout pour les joueurs honnetes : perte moyenne ponderee simple sur les scenarios, et pire cas
    cout = {}
    for c in COURTS:
        if c == "B":
            continue
        pertes = []
        for k, lig in hon.items():
            s = lig["suivi"]
            pertes.append((round(pct(lig[c]["brut"][s], lig["B"]["brut"][s]), 2), k, lig[c]["heures_touchees"][s]))
        pertes.sort()
        cout[c] = {"pire": pertes[0], "mediane": pertes[len(pertes) // 2][0], "scenarios_au_dela_de_5pct": [p[1] for p in pertes if p[0] < -5.0],
                   "heures_touchees_max": max(p[2] for p in pertes)}
        print("   %-6s joueurs honnetes (%d cas, 1re heure) : pire ecart %+.1f %% (%s) ; ecart median %+.1f %% ; cas a plus de 5 %% de perte : %d" % (
            c, len(pertes), pertes[0][0], pertes[0][1], cout[c]["mediane"], len(cout[c]["scenarios_au_dela_de_5pct"])))
    syn["cout_honnetes_h1"] = cout
    out["synthese"] = syn

    out["controle_identite_B1ter"] = ctl.bilan() if complet else {"_note": "N ou H differents de B1 ter : controle d'identite non applicable"}
    if complet:
        b = out["controle_identite_B1ter"]
        print("== Controle d'identite avec les valeurs stockees de B1 ter (B seul, P1, P6) : %d valeurs identiques, %d differentes %s" % (
            b["identiques"], b["differents"], b["par_scenario"] if b["differents"] else ""))
    out["_duree_s"] = round(time.time() - t00, 1)
    with open(os.path.join(RES, "economie_qua.json"), "w", encoding="utf-8") as f:
        json.dump(out, f, ensure_ascii=False, indent=1, default=str)
    print("== Termine en %.0f s : resultats/economie_qua.json" % (time.time() - t00))
