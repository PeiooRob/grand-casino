# -*- coding: utf-8 -*-
"""B1 ter - Tests automatiques de non-regression du correctif K-64 (recompenses partagees et protection anti-entente).

Usage, depuis le dossier « B1 ter » :   python tests_k64.py
Code de sortie 0 si tout passe, 1 sinon.

1. Le defaut est reproduit avec l'ancien modele (reference/), sur les memes parties que la verification externe.
2. Le modele reecrit (eco_ter.py), en mode « B1bis », redonne exactement les chiffres de l'ancien modele.
3. Avec les partages proteges, l'abus reproduit disparait ; les regles de neutralite, de fenetre et de memoire tiennent."""
import importlib.util
import json
import os
import random
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
import eco_ter as E  # noqa: E402
import chemins  # noqa: E402  (B1 quater : fichiers de B1 bis, copie locale ou ../B1 ter/reference/)

RESULTATS = []


def verdict(nom, ok, detail=""):
    RESULTATS.append((nom, bool(ok), detail))
    print("%s  %s%s" % ("OK    " if ok else "ECHEC ", nom, (" | " + detail) if detail else ""), flush=True)


def charger_reference():
    """Charge l'ancien moteur et l'ancien modele economique (dossier reference/) sans toucher aux modules corriges."""
    noms = ["bluff", "bis_sim", "bis_7_economie", "bis_7b_economie_complement"]
    sauve = {k: sys.modules.get(k) for k in noms}
    makedirs = os.makedirs
    os.makedirs = lambda *a, **k: None   # l'ancien lanceur cree son dossier de resultats a l'import : inutile ici
    mods = {}
    try:
        for k in noms:
            spec = importlib.util.spec_from_file_location(k, os.path.join(chemins.REFERENCE, k + ".py"))
            m = importlib.util.module_from_spec(spec)
            sys.modules[k] = m
            spec.loader.exec_module(m)
            mods[k] = m
    finally:
        os.makedirs = makedirs
        for k in noms:
            if sauve[k] is None:
                sys.modules.pop(k, None)
            else:
                sys.modules[k] = sauve[k]
    return mods


REF = charger_reference()
RE = REF["bis_7_economie"]            # ancien modele (O4r ajoute par bis_7b)
RE.REGLES.update(ms="A", exclusion="3t")
with open(os.path.join(chemins.REFERENCE, "economie_bis.json"), encoding="utf-8") as f:
    SEUILS = {int(k): v for k, v in json.load(f)["seuils"].items()}
GR = "150/340/600"
ANCIENNE = E.protection("B1bis", "B", "O4r:6:0.9:0.1", compat=True)
ETENDUE = E.protection("O4r etendu", "B", "O4r:6:0.9:0.1")


def proche(a, b, tol=1e-6):
    return all(abs(x - y) <= tol * max(1.0, abs(y)) for x, y in zip(a, b))


def t_reproduction_et_fidelite():
    attendus = {(3, "abus"): (7647.61, 6823.81), (4, "abus"): (11066.46, 8266.62), (4, "typique"): (4608.0, 4608.0), (3, "typique"): (3202.23, 3202.23)}
    for n in (3, 4):
        profils = ["P3"] * 2 + ["P1"] * (n - 2)
        essais = [RE.w_issues((profils, n, 1700000 + i, ("abus", "typique"), None)) for i in range(2000)]
        partages = sum(x[0] == "partage" for x in essais)
        ech = [(i, g, d, None) for (i, g, d) in essais]
        for rythme in ("abus", "typique"):
            anc = RE.moyenne_heures({"n": n, "ech": essais, "rythme": rythme}, GR, "B", "O4r:6:0.9:0.1", SEUILS[n], H=300, graine=1)
            b, v = attendus[(n, rythme)]
            verdict("K-64 reproduit sur l'ancien modele : %d joueurs, rythme %s" % (n, rythme),
                    partages == 2000 and abs(anc["brut"][0] - b) < 0.01 and abs(anc["verse"][0] - v) < 0.01,
                    "%d partages sur 2000 ; brut %.2f (attendu %.2f) ; verse %.2f (attendu %.2f)" % (partages, anc["brut"][0], b, anc["verse"][0], v))
            sc = {"n": n, "ech": ech, "rythme": rythme}
            neuf = E.moyenne(sc, GR, ANCIENNE, SEUILS[n], H=300, graine=1)
            verdict("  modele reecrit en mode « B1bis » : memes chiffres", proche(neuf["brut"], anc["brut"]) and proche(neuf["verse"], anc["verse"]),
                    "brut %s" % [round(x, 2) for x in neuf["brut"]])
            cor = E.moyenne(sc, GR, ETENDUE, SEUILS[n], H=300, graine=1)
            ok = max(cor["brut"]) < E.CIBLE_BRUT and max(cor["brut"]) < 0.5 * anc["brut"][0] if rythme == "abus" else max(cor["brut"]) <= anc["brut"][0] + 1e-6
            verdict("  partages proteges (O4r etendu) : l'abus reproduit ne depasse plus la cible", ok,
                    "brut par compte %s ; verse %s" % ([round(x) for x in cor["brut"]], [round(x) for x in cor["verse"]]))


def t_fidelite_scenarios_honnetes():
    cas = [("S1 H5s-H5s", ["H5s", "H5s"], 2, None, 11), ("S2 H5s-H1", ["H5s", "H1"], 2, None, 12),
           ("S3 H5s + 3 H1", ["H5s", "H1", "H1", "H1"], 4, None, 13), ("S6 X4 X4 + H5s", ["X4", "X4", "H5s"], 3, (0, 1), 14),
           ("S7 H2 H4 H5s", ["H2", "H4", "H5s"], 3, None, 15)]
    for nom, profils, n, compl, g0 in cas:
        essais = [RE.w_issues((profils, n, g0 * 100000 + i, ("typique", "rapide"), compl)) for i in range(1200)]
        ech = [(i, g, d, None) for (i, g, d) in essais]
        for rythme in ("typique", "rapide"):
            anc = RE.moyenne_heures({"n": n, "ech": essais, "rythme": rythme}, GR, "B", "O4r:6:0.9:0.1", SEUILS[n], H=120, graine=7)
            neuf = E.moyenne({"n": n, "ech": ech, "rythme": rythme}, GR, ANCIENNE, SEUILS[n], H=120, graine=7)
            ok = all(proche(neuf[k], anc[k]) for k in ("brut", "verse", "xp", "vict", "vict_plein", "serie_max", "glob")) and abs(neuf["parties"] - anc["parties"]) < 1e-9
            verdict("fidelite du modele reecrit : %s, rythme %s" % (nom, rythme), ok,
                    "brut %s ; victoires %s" % ([round(x, 1) for x in neuf["brut"]], [round(x, 2) for x in neuf["vict"]]))


def t_economie_v2():
    v = E.verse_cumule
    ok = (v(0) == 0 and v(6000) == 6000 and v(6500) == 6250 and v(10000) == 8000 and v(14000) == 9000 and v(15000) == 9000
          and v(40000) == 9000 and E.PLAFOND_V2 == 9000)
    verdict("Economie V2 recopiee sans changement (6 000 a 100 %, 50 % jusqu'a 10 000, 25 % ensuite, plafond de versement 9 000)", ok,
            "verse(6 500 bruts) = %.0f ; verse(14 000 bruts) = %.0f" % (v(6500), v(14000)))


def session_motif(n, motif, prot, duree_partie=70.0, duree=3600.0, mesure=0.0, saut=None):
    sc = {"n": n, "motif": motif, "duree": duree_partie}
    if saut:
        sc["saut"] = saut
    return E.session(sc, GR, prot, random.Random(1), SEUILS[n], duree, mesure)


def t_regles_du_correctif():
    # un partage sans historique est paye en entier ; a 2 joueurs (aucun perdant) il n'est jamais reduit
    r = session_motif(3, [("partage", (0, 1), None)], ETENDUE, duree=85.0)
    verdict("un partage isole entre joueurs sans historique est paye en entier", r["brut"][0] == 170 and r["partages_reduits"][0] == 0, "brut %s" % r["brut"])
    r = session_motif(2, [("partage", (0, 1), None)], ETENDUE, duree_partie=60.0)
    verdict("duel : le partage (aucun perdant) n'est jamais reduit par la protection anti-entente",
            r["partages_reduits"] == [0, 0] and r["perte_entente"] == [0, 0] and abs(r["brut"][0] - 75 * r["parties"]) < 1e-6,
            "%d partages ; brut %s" % (r["parties"], r["brut"]))
    # partages repetes entre les deux memes joueurs au detriment du meme perdant : reduits a partir du 6e
    r = session_motif(3, [("partage", (0, 1), None)], ETENDUE)
    k = int(r["parties"])
    att = 170 * 5 + 17 * (k - 5)
    verdict("partages repetes au detriment du meme joueur : pleins 5 fois, puis payes 10 %", abs(r["brut"][0] - att) < 1e-6 and r["partages_reduits"][0] == k - 5,
            "%d parties ; brut %.0f (attendu %.0f)" % (k, r["brut"][0], att))
    # l'ancien modele les payait tous
    r0 = session_motif(3, [("partage", (0, 1), None)], ANCIENNE)
    verdict("  l'ancien modele payait tous ces partages en entier (defaut K-64)", abs(r0["brut"][0] - 170 * k) < 1e-6, "brut %.0f" % r0["brut"][0])
    # alternance victoire / egalite : le compteur est commun aux victoires et aux partages
    r = session_motif(3, [("seul", (0,), None), ("partage", (0, 1), None)], ETENDUE)
    r0 = session_motif(3, [("seul", (0,), None), ("partage", (0, 1), None)], ANCIENNE)
    verdict("alternance de victoires et d'egalites : un seul compteur, chaque complice perd plus de la moitie de son gain",
            r["brut"][0] < 0.5 * r0["brut"][0] and r["brut"][1] < 0.5 * r0["brut"][1] and max(r["brut"]) < E.CIBLE_BRUT,
            "avant %s ; apres %s" % ([round(x) for x in r0["brut"]], [round(x) for x in r["brut"]]))
    # egalites legitimes : issues equilibrees, personne n'est reduit
    motif = [("seul", (0,), None), ("partage", (1, 2), None), ("seul", (1,), None), ("partage", (0, 2), None), ("seul", (2,), None), ("partage", (0, 1), None)]
    r = session_motif(3, motif, ETENDUE, duree_partie=150.0)
    verdict("egalites legitimes dans une table equilibree : aucune recompense reduite", sum(r["partages_reduits"]) == 0 and sum(r["perte_entente"]) == 0,
            "partages %s ; reduits %s" % (r["partages"], r["partages_reduits"]))
    # total verse par partie <= palier
    for n, motif in ((4, [("partage", (0, 1, 2), None)]), (3, [("partage", (0, 1), None)]), (4, [("seul", (2,), 1.0 / 3)]), (3, [("seul", (0,), 0.5)])):
        r = session_motif(n, motif, ETENDUE, duree_partie=200.0, duree=215.0)
        G = E.GRILLES[GR][n]
        verdict("total verse <= palier : %d joueurs, %s" % (n, motif[0][:2]), sum(r["base"]) <= G and r["parties"] == 1, "base distribuee %s sur %d" % (r["base"], G))
    r = session_motif(3, [("seul", (0,), 0.5)], ETENDUE, duree_partie=200.0, duree=215.0)
    verdict("dernier finaliste sans avance stricte : sa part (170), pas une victoire", r["brut"][0] == 170 and r["vict"][0] == 0 and r["partages"][0] == 1, "brut %s ; victoires %s" % (r["brut"], r["vict"]))


def t_neutralite():
    # arbitrage 4 (hypothese de travail) : une victoire reduite par la protection anti-entente ne fait progresser ni les
    # victoires de mission, ni la serie « neutre ». Les 5 premieres sont pleines.
    r = session_motif(2, [("seul", (0,), None)], ETENDUE, duree_partie=110.0)
    k = int(r["vict"][0])
    verdict("victoires reduites neutres : missions et series n'avancent que sur les victoires a plein tarif",
            r["vict_m1"][0] == 5 and r["serie_neutre"][0] == 5 and r["serie_max"][0] == k and k > 5,
            "%d victoires ; %d comptent pour les missions ; serie brute %d ; serie neutre %d" % (k, r["vict_m1"][0], r["serie_max"][0], r["serie_neutre"][0]))


def t_fenetre_et_memoire():
    # fenetre glissante : apres 60 min sans jouer contre lui, les compteurs sont revenus a zero
    e = E.Etat()
    for i in range(6):
        e.ev[(0, 1)].append((100.0 * i, 150.0))
    a, b, c = e.v(0, 1, 600.0), e.v(0, 1, 3700.0), e.v(0, 1, 4200.0)
    verdict("fenetre glissante de 60 min : les victoires de plus d'une heure ne comptent plus",
            (a, b, c) == (6, 4, 0), "6 victoires en 10 min : %d comptees a 10 min, %d a 61 min 40 s, %d a 70 min" % (a, b, c))
    # changement de serveur : compteurs dans le profil (suivent le joueur) ou dans la memoire du serveur (perdus)
    saut = {"toutes": 5, "cout": 60.0, "quoi": "serveur"}
    profil = session_motif(2, [("seul", (0,), None)], ETENDUE, duree_partie=50.3, saut=saut)
    serveur = session_motif(2, [("seul", (0,), None)], E.protection("O4r etendu, memoire du serveur", "B", "O4r:6:0.9:0.1", memoire="serveur"), duree_partie=50.3, saut=saut)
    verdict("changement de serveur toutes les 5 parties : sans effet si les compteurs suivent le joueur, contournement complet sinon",
            profil["vict_plein"][0] == 5 and serveur["vict_plein"][0] == serveur["vict"][0] and serveur["brut"][0] > 3 * profil["brut"][0],
            "compteurs dans le profil : brut %.0f ; dans la memoire du serveur : brut %.0f" % (profil["brut"][0], serveur["brut"][0]))
    # plafond horaire propre a la table
    pt = E.protection("plafond table", "B", "O4r:6:0.9:0.1", plafond=(6500, 0.1))
    r = session_motif(4, E.motif_fractions(4, [(3, "seul", [(0,)]), (1, "seul", [(1,), (2,), (3,)])]), pt, duree_partie=87.6)
    verdict("plafond horaire de la table (6 500 bruts, puis 10 %) : le compte ne depasse la cible que de 10 % de l'excedent",
            6500 <= r["brut"][0] <= 6500 + 0.1 * (r["base"][0] - 6500) + 1e-6, "base gagnee %.0f ; brut %.0f" % (r["base"][0], r["brut"][0]))


if __name__ == "__main__":
    print("== Tests K-64 (modele corrige : eco_ter.py ; ancien modele : reference/bis_7_economie.py)")
    t_economie_v2()
    t_reproduction_et_fidelite()
    t_fidelite_scenarios_honnetes()
    t_regles_du_correctif()
    t_neutralite()
    t_fenetre_et_memoire()
    echecs = [r for r in RESULTATS if not r[1]]
    print("== Bilan : %d controles, %d reussis, %d en echec" % (len(RESULTATS), len(RESULTATS) - len(echecs), len(echecs)))
    sys.exit(1 if echecs else 0)
