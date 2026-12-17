# -*- coding: utf-8 -*-
"""B1 ter - Construction du rapport (HTML autonome + Markdown) a partir des fichiers de resultats.

Usage, depuis le dossier « B1 ter » :   python rapport/construire_rapport.py

Entrees : resultats/*.json, journaux/log_tests_*.txt, rapport/rapport_source.md, rapport/gabarit.html
Sorties : Rapport-B1-ter.html (autonome, hors ligne, sans bibliotheque externe) et RAPPORT_B1_ter.md

Tous les chiffres du texte viennent des fichiers de resultats : le texte source ne contient que des reperes
[[nom]] remplaces ici. Un repere inconnu arrete la construction. Aucun calcul de simulation n'est fait ici."""
import html
import json
import os
import re
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
RACINE = os.path.dirname(ICI)
RES = os.path.join(RACINE, "resultats")


def charge(nom):
    with open(os.path.join(RES, nom), encoding="utf-8") as f:
        return json.load(f)


S = charge("campagne_synthese.json")
K64 = charge("k64_protections.json")
K65 = charge("k65_impact_anciens_resultats.json")
C = charge("complements_ter.json")
E = charge("economie_ter.json")
R = charge("reflexion_ter.json")

P = K64["protections"]
PCOURT = {"B seul": "B seule (sans protection contre les ententes)", P[0]: "P0 · B + O4r de B1 bis (défaut K-64)",
          P[1]: "P1 · O4r étendu aux partages", P[2]: "P2 · O4r plus strict (5 victoires ; 85 %)",
          P[3]: "P3 · O4r progressif (de 75 à 90 %)", P[4]: "P4 · avance nette plafonnée (1 500 Crédits)",
          P[5]: "P5 · P1 + plafond de table souple (6 500, puis 10 %)", P[6]: "P6 · P1 + plafond de table strict (6 500, puis 0)",
          P[7]: "P7 · P3 + plafond de table strict"}
PROFILS = {"H0": "clique au hasard", "H1": "débutant prudent", "H1a": "débutant impulsif", "H2": "joueur occasionnel",
           "H3": "un tiers de bluffs, un tiers de défis, sans regarder", "H4": "joueur régulier, compte les cartes",
           "H5": "expert équilibré", "H5p": "expert très prudent", "H5a": "expert agressif", "H5s": "expert prudent au défi",
           "H6": "expert qui s'adapte entre deux parties", "H6i": "attentif pendant la partie", "H6r": "attentif et réactif",
           "P1": "dit toujours vrai, croit toujours", "P2": "dit toujours vrai, défie toujours",
           "P3": "bluffe toujours, croit toujours", "P4": "bluffe toujours, défie toujours", "pop": "population de référence",
           "M:H5:P2": "annonce en expert, défie toujours"}


def nomp(p):
    return "%s · %s" % (p, PROFILS[p]) if p in PROFILS and p != "pop" else PROFILS.get(p, p)


# ------------------------------------------------------------------ formats
def fr(x, d=1):
    if x is None or x != x:
        return "—"
    return ("{:,.%df}" % d).format(x).replace(",", " ").replace(".", ",")


def ent(x):
    return fr(x, 0)


# Les scripts de simulation ecrivent leurs libelles sans accents (journaux lisibles partout). Pour l'affichage seulement,
# on retablit les accents mot a mot ; les sorties brutes (colonne « Detail observe ») ne sont jamais retouchees.
_MOTS = {"egalite": "égalité", "egalites": "égalités", "generale": "générale", "meme": "même", "memes": "mêmes",
         "experimente": "expérimenté", "experimentes": "expérimentés", "debutant": "débutant", "debutants": "débutants",
         "adapte": "adapté", "extreme": "extrême", "honnete": "honnête", "honnetes": "honnêtes", "siege": "siège",
         "varies": "variés", "variee": "variée", "peuple": "peuplé", "tres": "très", "differents": "différents",
         "role": "rôle", "perpetuelle": "perpétuelle", "quatrieme": "quatrième", "equitable": "équitable",
         "reference": "référence", "deplacement": "déplacement", "series": "séries", "gene": "gêne", "elimine": "éliminé",
         "sollicite": "sollicité", "decideur": "décideur", "deconnexion": "déconnexion", "defaut": "défaut",
         "corrige": "corrigé", "corrigee": "corrigée", "regle": "règle", "consecutives": "consécutives",
         "cumulees": "cumulées", "tete": "tête", "apres": "après", "definitif": "définitif", "depart": "départ",
         "resolu": "résolu", "mene": "mené", "deja": "déjà", "arrete": "arrête", "annule": "annulé", "defi": "défi",
         "propose": "proposé", "expiree": "expirée", "decision": "décision", "aleatoires": "aléatoires",
         "controle": "contrôle", "regression": "régression", "reproductibilite": "reproductibilité",
         "economie": "économie", "recopiee": "recopiée", "reecrit": "réécrit", "modele": "modèle", "fidelite": "fidélité",
         "isole": "isolé", "paye": "payé", "payes": "payés", "reduit": "réduit", "reduite": "réduite",
         "reduites": "réduites", "repetes": "répétés", "detriment": "détriment", "proteges": "protégés",
         "etendu": "étendu", "depasse": "dépasse", "moitie": "moitié", "legitimes": "légitimes",
         "equilibree": "équilibrée", "recompense": "récompense", "verse": "versé", "recoit": "reçoit",
         "fenetre": "fenêtre", "excedent": "excédent", "decide": "décide", "decider": "décider", "equilibre": "équilibré",
         "memoire": "mémoire", "reecrite": "réécrite", "entiere": "entière", "ecart": "écart", "signale": "signalé"}


def acc(s):
    """Retablit les accents d'un libelle issu des resultats (affichage seulement)."""
    def un(m):
        w = m.group(0)
        r = _MOTS.get(w.lower())
        if r is None:
            return w
        return r.upper() if w.isupper() and len(w) > 1 else (r[0].upper() + r[1:] if w[0].isupper() else r)
    s = s.replace("juge par", "jugé par").replace("A EGALITE", "À ÉGALITÉ").replace("jusqu'a ", "jusqu'à ").replace("<=", "≤")
    s = re.sub(r"(?<![\w'’])a(?![\w'’])", "à", s)
    return re.sub(r"[A-Za-z]+", un, s)


# ------------------------------------------------------------------ acces aux resultats
def hab(n, e, a):
    return next(x for x in S["habilete"] if x["n"] == n and x["expert"] == e and x["adversaire"] == a)


def mir(cas):
    return next(x for x in S["habilete_miroir"] if x["cas"] == cas)


def ech(p, n):
    return next(x for x in S["echelle"] if x["profil"] == p and x["n"] == n)


def egd(pop, n, var):
    return next(x for x in S["egalites_durees"] if x["population"] == pop and x["n"] == n and x["variante"] == var)


def entente(n, k, inc, var):
    return next(x for x in S["ententes"] if x["n"] == n and x["complices"] == k and x["inconnu"] == inc and x["variante"] == var)


def sie(p, n, par, var):
    return next(x for x in S["sieges"] if x["profil"] == p and x["n"] == n and x["parite"] == par and x["variante"] == var)


def iso(n, s):
    return next(x for x in R["partie_isolee"] if x["n"] == n and x["suivi"] == s)


def ser(n, adv):
    return next(x for x in R["series"] if x["n"] == n and x["adversaire"] == adv)


def adapt(n, prot, regime="heure1"):
    a = K64["adaptatif"]["%d|%s" % (n, prot)][regime]
    i = a["brut"].index(max(a["brut"]))
    return a["brut_max"], a["verse"][i]


def abus(n, cle, prot, rythme="seuil"):
    x = K64["abus"]["%d|%s|%s" % (n, cle, rythme)][prot]
    i = x["brut"].index(max(x["brut"]))
    return x["brut"][i], x["verse"][i], max(x["serie_max"]), max(x["serie_neutre"])


def niv(prof, n, rythme, prot="P1"):
    return next(x for x in E["niveaux"] if x["profil"] == prof and x["n"] == n and x["rythme"] == rythme)[prot]


def cx(n, mode, p):
    return next(x for x in S["connexions"] if x["n"] == n and x["mode"] == mode and abs(x["p"] - p) < 1e-9)


def abx(n, prof):
    return next(x for x in S["abus_expiration"] if x["n"] == n and x["profil"] == prof)


def tests(nom):
    lignes, bilan = [], None
    with open(os.path.join(RACINE, "journaux", nom), encoding="utf-8") as f:
        for l in f:
            l = l.rstrip("\n")
            m = re.match(r"^(OK|ECHEC)\s+(.*?)(?: \| (.*))?$", l)
            if m:
                lignes.append((m.group(1), m.group(2).strip(), m.group(3) or ""))
            m = re.match(r"^== Bilan : (\d+) controles, (\d+) reussis, (\d+) en echec", l)
            if m:
                bilan = tuple(int(m.group(i)) for i in (1, 2, 3))
    return lignes, bilan


T65, B65 = tests("log_tests_k65.txt")
T64, B64 = tests("log_tests_k64.txt")


# ------------------------------------------------------------------ lecture d'un indicateur (protocole, § 8.4)
def lecture(v, ic, cible, rejet):
    """cible = (bas, haut) ; rejet = (bas, haut) ; None = pas de borne. Accepte ou rejete seulement si tout l'intervalle
    est du meme cote ; sinon « indetermine »."""
    lo, hi = v - ic, v + ic
    cb, ch = cible
    rb, rh = rejet
    if (cb is None or lo >= cb) and (ch is None or hi <= ch):
        return {"s": "bon", "t": "dans la cible"}
    if (rb is not None and hi < rb) or (rh is not None and lo > rh):
        return {"s": "critique", "t": "zone de rejet"}
    dans_cible = (cb is None or v >= cb) and (ch is None or v <= ch)
    hors_rejet = (rb is None or lo >= rb) and (rh is None or hi <= rh)
    if not dans_cible and hors_rejet and ((cb is not None and hi < cb) or (ch is not None and lo > ch)):
        return {"s": "alerte", "t": "entre la cible et le rejet"}
    return {"s": "neutre", "t": "indéterminé (intervalle à cheval)"}


# ------------------------------------------------------------------ graphiques (specifications)
G = {}


def vue(nom, lignes=None, refs=None, **kw):
    v = {"nom": nom}
    if lignes is not None:
        v["lignes"] = lignes
    if refs:
        v["refs"] = refs
    v.update(kw)
    return v


def lig(nom, v, ic=None, info=None):
    r = {"nom": nom, "v": v}
    if ic:
        r["ic"] = ic
    if info:
        r["info"] = info
    return r


EQUI = {2: 50.0, 3: 100.0 / 3, 4: 25.0}
NJ = {2: "2 joueurs", 3: "3 joueurs", 4: "4 joueurs"}


def ref_equi(n):
    return {"v": round(EQUI[n], 1), "nom": "Part équitable"}


def construire_graphiques():
    # ---------- verdict
    lg = []
    seuil_hab = "cible 62 à 75 % ; rejet sous 58 % ou au-dessus de 80 %"
    m = mir("H5-H1")
    lg.append(["Habileté, indicateur d'origine : H5 contre H1, en duel", seuil_hab, "%s %% ± %s" % (fr(m["A"]), fr(m["A_ic"])),
               lecture(m["A"], m["A_ic"], (62, 75), (58, 80))])
    m = mir("H5s-H1")
    lg.append(["Habileté avec H5s contre H1, en duel (hypothèse de travail n° 6)", seuil_hab, "%s %% ± %s" % (fr(m["A"]), fr(m["A_ic"])),
               lecture(m["A"], m["A_ic"], (62, 75), (58, 80))])
    h = hab(2, "H6", "H1")
    lg.append(["Adaptation : H6 contre H1, en duel, parties 6 à 10", seuil_hab, "%s %% ± %s" % (fr(h["m610"]), fr(h["m610_ic"])),
               lecture(h["m610"], h["m610_ic"], (62, 75), (58, 80))])
    pire = max((x for x in S["sieges"] if x["variante"] == "A" and x["profil"] in ("H5", "H5s")), key=lambda x: x["ecart_max"])
    lg.append(["Équité des sièges : écart maximal entre joueurs identiques", "cible ≤ 1,5 point ; rejet > 3 points",
               "H5s : %s / %s / %s ; H5 : %s / %s / %s (2 / 3 / 4 joueurs, pire sens)" % (
                   fr(sie("H5s", 2, 0, "A")["ecart_max"], 2), fr(max(sie("H5s", 3, 0, "A")["ecart_max"], sie("H5s", 3, 1, "A")["ecart_max"]), 2),
                   fr(sie("H5s", 4, 0, "A")["ecart_max"], 2), fr(sie("H5", 2, 0, "A")["ecart_max"], 2),
                   fr(max(sie("H5", 3, 0, "A")["ecart_max"], sie("H5", 3, 1, "A")["ecart_max"]), 2), fr(sie("H5", 4, 0, "A")["ecart_max"], 2)),
               lecture(pire["ecart_max"], pire["ic"], (None, 1.5), (None, 3.0))])
    e3 = entente(3, 2, "H5s", "A")
    ic_lit = 100 * e3["avec_ic"] / e3["equitable"]
    lg.append(["Entente : part conservée par l'inconnu face à une paire, à 3 joueurs (mesure littérale)", "cible ≥ 70 % ; rejet < 50 %",
               "%s %% ± %s (à joueurs égaux : %s %%)" % (fr(e3["litteral"], 0), fr(ic_lit), fr(e3["effet_propre"], 0)),
               lecture(e3["litteral"], ic_lit, (70, None), (50, None))])
    pm = max(C["poids_main_litteral"], key=lambda x: x["exces_points"])
    lg.append(["Poids de la main : excès de « même main gagnante » sur donnes en miroir", "cible ≤ 5 points ; rejet > 10 points",
               "au plus %s point ± %s (%s, %d joueurs)" % (fr(pm["exces_points"], 2), fr(pm["ic"], 2), pm["cas"], pm["n"]),
               lecture(pm["exces_points"], pm["ic"], (None, 5), (None, 10))])
    eg = [egd("ref", n, "A") for n in (2, 3, 4)]
    lg.append(["Égalités, mort subite A", "≤ 15 % excellent ; 15 à 20 acceptable ; > 25 à revoir",
               " / ".join(fr(x["egalites"]) for x in eg) + " % (2 / 3 / 4 joueurs)",
               lecture(max(x["egalites"] for x in eg), max(x["egalites_ic"] for x in eg), (None, 15), (None, 25))])
    h0 = S["matrice_duels"]["parts"]["H0"]["H5"]
    lg.append(["Joueur au hasard (H0) contre H5, en duel", "au plus 35 %", "%s %%" % fr(h0), lecture(h0, 1.0, (None, 35), (None, None))])
    purs = {p: S["matrice_duels"]["parts"][p]["H5"] for p in ("P1", "P2", "P3", "P4")}
    lg.append(["Aucun profil pur à 55 % ou plus contre H5, en duel", "moins de 55 %",
               " ; ".join("%s %s %%" % (p, fr(v)) for p, v in purs.items()),
               {"s": "critique", "t": "non respecté (P1 et P2)"} if max(purs.values()) >= 55 else {"s": "bon", "t": "respecté"}])
    lg.append(["Retour du mené après deux tours (indicateur secondaire)", "15 à 40 %",
               " / ".join(fr(x["retour"]) for x in eg) + " % (2 / 3 / 4 joueurs)",
               {"s": "alerte", "t": "sous la cible"} if max(x["retour"] for x in eg) < 15 else {"s": "bon", "t": "dans la cible"}])
    d2, d4 = egd("ref", 2, "A"), egd("ref", 4, "A")
    lg.append(["Durée moyenne d'une partie, rythme typique", "≤ 2 min à deux ; ≤ 3 min 30 à quatre",
               "%s s à deux ; %s s à quatre (95 %% des parties sous %s s et %s s)" % (
                   ent(d2["duree_typique"]["moy"]), ent(d4["duree_typique"]["moy"]), ent(d2["duree_typique"]["p95"]), ent(d4["duree_typique"]["p95"])),
               {"s": "bon", "t": "dans la cible"} if d2["duree_typique"]["moy"] <= 120 and d4["duree_typique"]["moy"] <= 210 else {"s": "alerte", "t": "dépassé"}])
    rat1 = [adapt(n, P[1])[0] / niv("H5s", n, "rapide")["brut"] for n in (2, 3, 4)]
    rat6 = [adapt(n, P[6])[0] / niv("H5s", n, "rapide")["brut"] for n in (2, 3, 4)]
    lg.append(["Économie : un abus ne rapporte pas plus de 1,25 fois le rendement légitime d'un expérimenté", "rapport ≤ 1,25",
               "P1 : × %s ; avec plafond de table (P6) : × %s (2 / 3 / 4 joueurs)" % (
                   " / ".join(fr(x, 2) for x in rat1), " / ".join(fr(x, 2) for x in rat6)),
               {"s": "critique", "t": "non respecté"} if max(rat6) > 1.25 else {"s": "bon", "t": "respecté"}])
    lg.append(["Économie : jamais plus de 6 500 Crédits bruts par heure et par compte", "au plus 6 500 bruts",
               "P1 : %s ; avec plafond de table (P6) : %s (2 / 3 / 4 joueurs)" % (
                   " / ".join(ent(adapt(n, P[1])[0]) for n in (2, 3, 4)), " / ".join(ent(adapt(n, P[6])[0]) for n in (2, 3, 4))),
               {"s": "critique", "t": "non garanti sans plafond de table"}])
    duel = []
    for prof in ("H1", "H2", "H4", "H5s", "H6"):
        duel.append(100 * niv(prof, 2, "typique")["brut"] / ((niv(prof, 3, "typique")["brut"] + niv(prof, 4, "typique")["brut"]) / 2))
    lg.append(["Économie : le duel ne rapporte pas plus de 110 % des tables à 3 et 4", "au plus 110 %",
               "de %s à %s %% selon le niveau" % (fr(min(duel), 0), fr(max(duel), 0)),
               {"s": "bon", "t": "respecté"} if max(duel) <= 110 else {"s": "alerte", "t": "dépassé"}])
    G["verdict"] = {"type": "table", "titre": "Les indicateurs du protocole, mesurés dans la configuration de travail",
                    "sous_titre": "Seuils de la transmission C1 à C15 (§ 8.3), repris sans aucune modification. Lecture selon le § 8.4 : "
                                  "« dans la cible » ou « zone de rejet » seulement quand tout l'intervalle de confiance est du même côté.",
                    "triable": False,
                    "vues": [vue("", colonnes=[{"nom": "Indicateur"}, {"nom": "Seuils du protocole"}, {"nom": "Mesure B1 ter"}, {"nom": "Lecture"}], lignes=lg)]}

    # ---------- K-65
    vs = []
    for n in (3, 4):
        ls = [lig(acc(x["cas"]).capitalize(), {"ancien": x["defaut_ancien_pct_parties"], "corrige": float(x["defaut_corrige"])},
                  info="Mort subite jouée dans %s %% des parties ; issues modifiées par la correction : %s %% des parties" % (fr(x["ms_pct"]), fr(x["issues_changees_pct"], 3)))
              for x in C["k65_configuration_de_travail"] if x["n"] == n]
        vs.append(vue(NJ[n], ls))
    G["k65_defaut"] = {"type": "barres", "titre": "K-65 : parties où un joueur éliminé prenait une décision pendant la finale",
                       "sous_titre": "Mêmes parties jouées avec l'ancien moteur et avec le moteur corrigé (%s parties par cas, configuration de travail). "
                                     "En duel le défaut est impossible : les deux joueurs sont toujours finalistes." % ent(C["_N"]),
                       "unite": "% des parties", "decimales": 2, "colonne_lignes": "Cas",
                       "series": [{"cle": "ancien", "nom": "Ancien moteur"}, {"cle": "corrige", "nom": "Moteur corrigé"}], "vues": vs}
    lg = []
    for x in C["k65_configuration_de_travail"]:
        fa = x["finaliste_absent"]
        lg.append([NJ[x["n"]], acc(x["cas"]), x["ms_pct"], x["defaut_ancien_pct_parties"], x["defaut_ancien_pct_ms"], x["issues_changees_pct"],
                   fa, (100.0 * x["present_gagne"] / fa) if fa else None, (100.0 * x["partage_avec_absent"] / fa) if fa else None,
                   (100.0 * x["absent_gagne"] / fa) if fa else None])
    G["k65_cas"] = {"type": "table", "titre": "K-65 : détail par cas, ancien moteur contre moteur corrigé",
                    "sous_titre": "« Finaliste absent » : morts subites où un finaliste était absent (déconnexion simulée) pour au moins un coup, et leur issue avec le moteur corrigé.",
                    "vues": [vue("", colonnes=[{"nom": "Table"}, {"nom": "Cas"}, {"nom": "Mort subite (% des parties)", "n": 1, "dec": 1},
                                               {"nom": "Défaut, ancien moteur (% des parties)", "n": 1, "dec": 2}, {"nom": "Défaut (% des morts subites)", "n": 1, "dec": 2},
                                               {"nom": "Issues modifiées (% des parties)", "n": 1, "dec": 3}, {"nom": "Finales avec un finaliste absent", "n": 1, "dec": 0},
                                               {"nom": "Le présent gagne (%)", "n": 1, "dec": 1}, {"nom": "Partage (%)", "n": 1, "dec": 1},
                                               {"nom": "L'absent gagne (%)", "n": 1, "dec": 1}], lignes=lg)]}

    def nom_etude(s):
        m = re.match(r"exb_(lent|instable)_([0-9.]+)_(\d)", s)
        if not m:
            return s
        return "%s : %s %% des décisions, %s joueurs" % ("Joueur lent" if m.group(1) == "lent" else "Joueur instable (absences)",
                                                         fr(100 * float(m.group(2)), 0), m.group(3))
    ch = sorted(((f["ecart_max_points"], n, f) for n, f in K65["fichiers"].items() if f["differents"]), reverse=True)
    G["k65_rejeu"] = {"type": "barres", "titre": "Anciens résultats de B1 bis rejoués avec le moteur corrigé : les %d études modifiées sur %d" % (
        K65["_changes"], K65["_changes"] + K65["_identiques"]),
                      "sous_titre": "Plus grand écart, en points de pourcentage, entre la valeur historique et la valeur rejouée d'un même indicateur. "
                                    "Aucun indicateur ne sort de l'intervalle de confiance historique.",
                      "unite": "pt", "decimales": 3, "colonne_lignes": "Étude de B1 bis",
                      "series": [{"cle": "e", "nom": "Écart maximal"}],
                      "vues": [vue("", [lig(nom_etude(n), {"e": e}, info="%d indicateur(s) différent(s) sur %d (%s)" % (f["differents"], f["indicateurs"], n)) for e, n, f in ch])]}

    # ---------- K-64
    ordre = ["B seul"] + P
    vs = []
    for n in (2, 3, 4):
        ls = []
        for p in ordre:
            b, v = adapt(n, p)
            be, ve = adapt(n, p, "etabli")
            st = K64["adaptatif"]["%d|%s" % (n, p)]["heure1"]["strategie"]
            ls.append(lig(PCOURT[p], {"brut": b, "verse": v},
                          info="Régime établi : %s bruts, %s versés. Meilleure manœuvre trouvée : le compte principal gagne %s %% des parties."
                               % (ent(be), ent(ve), fr(100 * st["principal"], 0))))
        vs.append(vue(NJ[n], ls, [{"v": 6500, "nom": "Cible du protocole (Crédits bruts)"}, {"v": 9000, "nom": "Plafond de l'Économie V2 (Crédits versés)"}]))
    G["k64_max"] = {"type": "barres", "titre": "K-64 : ce que peut obtenir en une heure le compte le mieux payé d'un groupe organisé",
                    "sous_titre": "Adversaire qui cherche la meilleure manœuvre contre chaque protection (%s manœuvres essayées par cas), parties au rythme le plus rapide non pénalisé, première heure."
                                  % ent(K64["adaptatif"]["3|" + P[1]]["strategies"]),
                    "unite": "Crédits", "decimales": 0, "colonne_lignes": "Protection",
                    "series": [{"cle": "brut", "nom": "Crédits bruts"}, {"cle": "verse", "nom": "Crédits versés après l'Économie V2"}], "vues": vs}
    vs = []
    for n in (2, 3, 4):
        ls = []
        for k, e in K64["abus"].items():
            nn, cle, ry = k.split("|")
            if int(nn) != n or ry != "seuil":
                continue
            ls.append(lig(acc(e["libelle"]), {"p0": abus(n, cle, P[0])[0], "p1": abus(n, cle, P[1])[0], "p6": abus(n, cle, P[6])[0]},
                          info="Sans protection contre les ententes : %s bruts. Série personnelle la plus longue : %s victoires ; série admissible (victoires à plein tarif) : %s."
                               % (ent(abus(n, cle, "B seul")[0]), ent(abus(n, cle, P[1])[2]), ent(abus(n, cle, P[1])[3]))))
        vs.append(vue(NJ[n], ls, [{"v": 6500, "nom": "Cible du protocole (Crédits bruts)"}]))
    G["k64_abus"] = {"type": "barres", "titre": "K-64 avant et après : les abus nommés, compte le mieux payé",
                     "sous_titre": "Crédits bruts par heure. P0 = protection de B1 bis (les partages lui échappaient) ; P1 = partages traités comme des victoires ; P6 = P1 et plafond de table.",
                     "unite": "Crédits", "decimales": 0, "colonne_lignes": "Manœuvre",
                     "series": [{"cle": "p0", "nom": "Avant (P0)"}, {"cle": "p1", "nom": "Après (P1)"}, {"cle": "p6", "nom": "Après, avec plafond de table (P6)"}], "vues": vs}

    def matrice_honnetes(src, nom):
        lignes, vals = [], []
        for k, e in src.items():
            s = e["suivi"]
            b = e["B seul"]["brut"][s]
            lignes.append("%s — rythme %s" % (acc(e["libelle"]), k.split("|")[1]))
            vals.append([round(max(0.0, 100.0 * (b - e[p]["brut"][s]) / b), 1) if p in e else None for p in P[:7]])
        return vue(nom, lignes=lignes, colonnes=["P%d" % i for i in range(7)], valeurs=vals, mode="sequentiel", min=0, max=90,
                   legende_min="0 % (aucune perte)", legende_max="90 % de perte", mesure="Perte par rapport à B seule",
                   gabarit_bulle="{l} / {c}", infos={("P%d" % i): PCOURT[P[i]] for i in range(7)}, coin="Joueur honnête suivi")
    G["k64_honnetes"] = {"type": "matrice", "titre": "Ce que les protections coûtent aux joueurs honnêtes",
                         "sous_titre": "Perte de Crédits bruts par heure du joueur suivi, en % de ce qu'il gagne avec la seule protection B. "
                                       "0 = la protection ne le touche pas.",
                         "unite": "%", "decimales": 1,
                         "vues": [matrice_honnetes(K64["honnetes"], "Première heure"), matrice_honnetes(K64["honnetes_regime_etabli"], "Régime établi (2e heure et suivantes)")]}
    lg = []
    for k, x in K64["sensibilite_seuil_B"].items():
        f, n = k.split("|")
        rap = sorted(v for kk, v in x["honnetes"].items() if kk.endswith("|rapide"))
        typ = sorted(v for kk, v in x["honnetes"].items() if kk.endswith("|typique"))
        lg.append(["× " + fr(float(f), 2), NJ[int(n)], x["seuil_s"], x["rotation_equitable"], x["adaptatif_max"],
                   " à ".join(ent(v) for v in (rap[0], rap[-1])) if rap else "—", " à ".join(ent(v) for v in (typ[0], typ[-1])) if typ else "—"])
    G["k64_seuil"] = {"type": "table", "titre": "Sensibilité au seuil de durée de la protection B (avec P1)",
                      "sous_titre": "× 1,00 = seuil de B1 bis. Relever le seuil freine les groupes organisés, mais commence à réduire les gains des joueurs honnêtes rapides.",
                      "vues": [vue("", colonnes=[{"nom": "Seuil"}, {"nom": "Table"}, {"nom": "Durée seuil (s)", "n": 1, "dec": 1},
                                                 {"nom": "Entente « chacun son tour » (Crédits bruts/h par compte)", "n": 1, "dec": 0},
                                                 {"nom": "Meilleure manœuvre (Crédits bruts/h)", "n": 1, "dec": 0},
                                                 {"nom": "Joueurs honnêtes rapides (Crédits bruts/h)", "n": 1}, {"nom": "Joueurs honnêtes au rythme typique", "n": 1}], lignes=lg)]}
    lg = []
    vus = {}
    for k, x in K64["deplacements"].items():
        n, man, prot, stock = k.split("|")
        vus.setdefault((n, man, prot), {})[stock] = x
    for (n, man, prot), d in vus.items():
        lg.append([NJ[int(n)], acc(man).capitalize(), PCOURT[prot].split(" · ")[0], d["profil"]["brut0"], d["serveur"]["brut0"], d["serveur"]["verse0"]])
    G["k64_deplacements"] = {"type": "table", "titre": "Changer de table, se reconnecter, changer de serveur, changer de complices",
                             "sous_titre": "Crédits bruts par heure du compte principal d'un nourrissage à sens unique, selon l'endroit où le jeu garde ses compteurs. "
                                           "Changer de table ou se reconnecter sur le même serveur équivaut à « aucun déplacement ».",
                             "vues": [vue("", colonnes=[{"nom": "Table"}, {"nom": "Manœuvre"}, {"nom": "Protection"},
                                                        {"nom": "Compteurs attachés au joueur (bruts/h)", "n": 1, "dec": 0},
                                                        {"nom": "Compteurs dans la mémoire du serveur (bruts/h)", "n": 1, "dec": 0},
                                                        {"nom": "… versés", "n": 1, "dec": 0}], lignes=lg)]}

    # ---------- habilete
    advs = {2: ["H0", "H1", "H1a", "H2", "H3", "H4", "H5", "H5p", "H5a", "H5s", "P1", "P2", "P3", "P4"],
            3: ["H0", "H1", "H1a", "H2", "H4", "H5", "H5s", "P1", "P2", "P3", "P4", "pop"], 4: ["H0", "H1", "H1a", "H2", "H4", "H5", "H5s", "P1", "P2", "P3", "P4", "pop"]}
    vs = []
    for n in (2, 3, 4):
        ls = []
        for a in advs[n]:
            x5s, x6, x5 = hab(n, "H5s", a), hab(n, "H6", a), hab(n, "H5", a)
            ls.append(lig("contre " + nomp(a), {"h5s": x5s["moy"], "h6": x6["m610"], "h5": x5["moy"]},
                          {"h5s": x5s["moy_ic"], "h6": x6["m610_ic"], "h5": x5["moy_ic"]},
                          info="H6 à la 1re partie : %s %%. Part équitable : %s %%." % (fr(x6["g01"]), fr(EQUI[n]))))
        vs.append(vue(NJ[n], ls, [ref_equi(n)], min=0, max=100))
    G["habilete"] = {"type": "points", "titre": "Ce que gagne un joueur expérimenté selon ses adversaires",
                     "sous_titre": "Part de victoire du joueur suivi face à n − 1 adversaires du même type (séries de 10 revanches, %s séries par point). "
                                   "H5s et H5 sont des profils fixes ; H6 apprend d'une partie à l'autre." % ent(S["_tailles"]["series"]),
                     "unite": "%", "decimales": 1, "colonne_lignes": "Adversaires",
                     "series": [{"cle": "h5s", "nom": "H5s · expert prudent au défi (moyenne des 10 parties)"},
                                {"cle": "h6", "nom": "H6 · expert qui s'adapte (parties 6 à 10)"},
                                {"cle": "h5", "nom": "H5 · expert équilibré (moyenne des 10 parties)"}], "vues": vs}
    vs = []
    for n in (2, 3, 4):
        ls = []
        for s in ("H5s", "H5", "H6i", "H6r"):
            x = iso(n, s)
            ls.append(lig("%s · %s — partie isolée" % (s, PROFILS[s]), {"h0": x["H0"], "h1": x["H1"], "pop": x["pop"]},
                          {"h0": x["H0_ic"], "h1": x["H1_ic"], "pop": x["pop_ic"]}))
        ls.append(lig("H6 · après 5 parties contre les mêmes joueurs", {a.lower(): ser(n, A)["H6"]["m610"] for a, A in (("h0", "H0"), ("h1", "H1"), ("pop", "pop"))},
                      {a.lower(): ser(n, A)["H6"]["m610_ic"] for a, A in (("h0", "H0"), ("h1", "H1"))}))
        x = iso(n, "P2")
        ls.append(lig("P2 · dit vrai et défie toujours (recette connue d'avance)", {"h0": x["H0"], "h1": x["H1"], "pop": x["pop"]}))
        vs.append(vue(NJ[n], ls, [ref_equi(n)], min=0, max=100))
    G["reflexion"] = {"type": "barres", "titre": "Réflexion contre hasard : ce que rapporte l'attention pendant une seule partie",
                      "sous_titre": "Part de victoire du joueur suivi, selon sa façon de jouer, face à des adversaires qui cliquent au hasard, à des débutants prudents "
                                    "et à la population de référence (%s donnes en miroir par barre ; H6i et H6r sont des profils d'étude)." % ent(R["_tailles"]["donnes"]),
                      "unite": "%", "decimales": 1, "colonne_lignes": "Joueur suivi",
                      "series": [{"cle": "h0", "nom": "contre des joueurs au hasard (H0)"}, {"cle": "h1", "nom": "contre des débutants prudents (H1)"},
                                 {"cle": "pop", "nom": "contre la population de référence"}], "vues": vs}
    vs = []
    for n in (2, 3, 4):
        vals = {}
        for a in ("H1", "H2", "pop", "H5s", "H0"):
            x = next(y for y in S["apprentissage"] if y["n"] == n and y["adversaire"] == a)
            vals[a] = x["parties"]
        vs.append(vue(NJ[n], None, [ref_equi(n)], x=[str(i) for i in range(1, 21)], valeurs=vals, axe_x="Numéro de la partie contre les mêmes adversaires",
                      prefixe_x="Partie ", min=0, max=100))
    G["apprentissage"] = {"type": "lignes", "titre": "Progression d'un joueur qui apprend (H6), partie après partie",
                          "sous_titre": "Part de victoire de H6 sur 20 revanches contre les mêmes adversaires (%s séries par courbe)." % ent(S["_tailles"]["series"] // 2),
                          "unite": "%", "decimales": 1,
                          "series": [{"cle": "H1", "nom": "contre des débutants prudents (H1)"}, {"cle": "H2", "nom": "contre des joueurs occasionnels (H2)"},
                                     {"cle": "pop", "nom": "contre la population de référence"}, {"cle": "H5s", "nom": "contre des experts prudents (H5s)"},
                                     {"cle": "H0", "nom": "contre des joueurs au hasard (H0)"}], "vues": vs}
    lg = [[NJ[x["n"]], acc(x["table"]), x["annonces_jugees"], x["cartes_revelees_des_autres"], x["cartes_revelees_par_adversaire"], x["jugements_recus"],
           x["aucune_carte_revelee_pct"], x["au_moins_2_cartes_du_meme_adversaire_pct"]] for x in R["information"]]
    G["information"] = {"type": "table", "titre": "Ce qu'un joueur peut observer pendant une partie",
                        "sous_titre": "Moyennes par partie pour le joueur suivi. Une carte n'est révélée que par un défi.",
                        "vues": [vue("", colonnes=[{"nom": "Table"}, {"nom": "Adversaires"}, {"nom": "Annonces jugées dans la partie", "n": 1, "dec": 1},
                                                   {"nom": "Cartes révélées chez les autres", "n": 1, "dec": 2}, {"nom": "… par adversaire", "n": 1, "dec": 2},
                                                   {"nom": "Jugements reçus sur ses annonces", "n": 1, "dec": 2}, {"nom": "Parties sans aucune carte révélée (%)", "n": 1, "dec": 1},
                                                   {"nom": "Au moins 2 cartes révélées chez un même adversaire (%)", "n": 1, "dec": 1}], lignes=lg)]}
    noms_dec = {"H0": "H0 · tout au hasard", "M:H5s:H0": "annonce en expert, décide au hasard", "M:H0:H5s": "annonce au hasard, décide en expert",
                "H5s": "H5s · tout en expert", "M:H5s:H1": "annonce en expert, décide en débutant", "M:H1:H5s": "annonce en débutant, décide en expert",
                "H1": "H1 · tout en débutant"}
    G["decomposition"] = {"type": "table", "titre": "D'où vient l'avantage : de l'annonce ou de la décision ?",
                          "sous_titre": "Duel, part de victoire (%) du joueur de la ligne contre l'adversaire de la colonne. Profils mixtes d'étude.",
                          "vues": [vue("", colonnes=[{"nom": "Joueur"}] + [{"nom": "contre " + a, "n": 1, "dec": 1} for a in ("H0", "H1", "H2", "H5s")],
                                       lignes=[[noms_dec[x["profil"]], x["H0"], x["H1"], x["H2"], x["H5s"]] for x in S["decomposition"]])]}

    # ---------- matrice, echelle
    pr = S["matrice_duels"]["profils"]
    G["matrice"] = {"type": "matrice", "titre": "Matrice des duels : aucun style fixe ne domine tous les autres",
                    "sous_titre": "Part de victoire (%%) du profil de la ligne contre le profil de la colonne, en duel (%s donnes en miroir par case). "
                                  "Bleu : la ligne gagne ; rouge : la ligne perd." % ent(S["_tailles"]["matrice"]),
                    "unite": "%", "decimales": 0,
                    "vues": [vue("", lignes=pr, colonnes=pr, valeurs=[[S["matrice_duels"]["parts"][a][b] for b in pr] for a in pr], mode="divergent",
                                 milieu=50, min=0, max=100, legende_min="0 % (la ligne perd)", legende_max="100 % (la ligne gagne)",
                                 mesure="Part de victoire de la ligne", gabarit_bulle="{l} contre {c}", infos={p: PROFILS[p] for p in pr}, coin="Ligne contre colonne")]}
    vs = []
    for n in (2, 3, 4):
        ls = [lig(nomp(x["profil"]), {"pop": x["pop"], "H5s": x["H5s"], "H1": x["H1"]}, {"pop": x["pop_ic"], "H5s": x["H5s_ic"], "H1": x["H1_ic"]})
              for x in S["echelle"] if x["n"] == n]
        vs.append(vue(NJ[n], ls, [ref_equi(n)], min=0, max=100))
    G["echelle"] = {"type": "points", "titre": "Stratégies systématiquement rentables : chaque style seul face à trois milieux",
                    "sous_titre": "Part de victoire du profil suivi, seul de son espèce à la table (partie isolée, %s donnes en miroir par point)." % ent(S["_tailles"]["donnes"] // 4),
                    "unite": "%", "decimales": 1, "colonne_lignes": "Profil suivi",
                    "series": [{"cle": "pop", "nom": "face à la population de référence"}, {"cle": "H5s", "nom": "face à des experts prudents (H5s)"},
                               {"cle": "H1", "nom": "face à des débutants prudents (H1)"}], "vues": vs}

    # ---------- sieges
    ls = []
    for prof in ("H5s", "H5", "pop", "H1"):
        for n, par in ((2, 0), (3, 0), (3, 1), (4, 0)):
            a, d = sie(prof, n, par, "A"), sie(prof, n, par, "D")
            nom = "%s · %d joueurs%s" % ("Population" if prof == "pop" else prof, n, (" (1er sens)" if par == 0 else " (2e sens)") if n == 3 else "")
            ls.append(lig(nom, {"A": a["ecart_max"], "D": d["ecart_max"]}, {"A": a["ic"], "D": d["ic"]},
                          info="Parts selon la position (du 1er annonceur au dernier), mort subite A : %s %%" % " / ".join(fr(x) for x in a["positions"])))
    G["sieges"] = {"type": "barres", "titre": "Équité entre les sièges : écart maximal à la part équitable entre joueurs identiques",
                   "sous_titre": "Partie isolée, %s parties par ligne. À 3 joueurs, le décideur tourne dans un sens aux parties impaires et dans l'autre aux parties paires."
                                 % ent(S["_tailles"]["parties_isolees"]),
                   "unite": "pt", "decimales": 2, "colonne_lignes": "Joueurs identiques",
                   "series": [{"cle": "A", "nom": "Mort subite A (configuration de travail)"}, {"cle": "D", "nom": "Sans mort subite"}],
                   "vues": [vue("", ls, [{"v": 1.5, "nom": "Cible du protocole"}, {"v": 3.0, "nom": "Seuil de rejet"}])]}
    lg = [[NJ[x["n"]], "%de" % (x["position_debutant"] + 1) if x["position_debutant"] else "1re", x["debutant"],
           " / ".join(fr(v) for v in x["experts"]), x["ecart_experts"]] for x in S["sieges_table_mixte"]]
    G["sieges_mixte"] = {"type": "table", "titre": "Table mixte : un débutant (H1) parmi des experts identiques (H5s)",
                         "sous_titre": "La place du joueur faible avantage l'expert qui le juge le plus souvent.",
                         "vues": [vue("", colonnes=[{"nom": "Table"}, {"nom": "Position du débutant"}, {"nom": "Part du débutant (%)", "n": 1, "dec": 1},
                                                    {"nom": "Parts des experts (%)", "n": 1}, {"nom": "Écart entre experts (points)", "n": 1, "dec": 2}], lignes=lg)]}

    # ---------- debutants
    vs = []
    for n in (2, 3, 4):
        ls = []
        for prof in ("H1", "H2", "H0"):
            d = {x["milieu"]: x for x in S["debutants"] if x["profil"] == prof and x["n"] == n}
            e_ = ech(prof, n)
            ls.append(lig(nomp(prof), {"deb": d["debutants"]["part"], "pop": e_["pop"], "exp": d["experts"]["part"]},
                          {"deb": d["debutants"]["ic"], "pop": e_["pop_ic"], "exp": d["experts"]["ic"]}))
        vs.append(vue(NJ[n], ls, [ref_equi(n)]))
    G["debutants"] = {"type": "barres", "titre": "Chances de victoire d'un débutant selon la table où il s'assoit",
                      "sous_titre": "Part de victoire du joueur suivi (partie isolée, %s donnes en miroir par barre)." % ent(S["_tailles"]["donnes"] // 4),
                      "unite": "%", "decimales": 1, "colonne_lignes": "Joueur suivi",
                      "series": [{"cle": "deb", "nom": "parmi des débutants"}, {"cle": "pop", "nom": "dans la population de référence"},
                                 {"cle": "exp", "nom": "parmi des experts"}], "vues": vs}

    # ---------- ententes
    vs = []
    for (n, k, nomv) in ((3, 2, "3 joueurs · 2 complices"), (4, 2, "4 joueurs · 2 complices"), (4, 3, "4 joueurs · 3 complices")):
        ls = []
        for x in S["ententes"]:
            if x["n"] == n and x["complices"] == k:
                ls.append(lig("Inconnu %s%s" % (nomp(x["inconnu"]), " — avec joker de défi" if x["variante"] == "AJ" else ""),
                              {"avec": x["avec"], "sans": x["sans"]}, {"avec": x["avec_ic"]},
                              info="Mesure littérale : %s %% de sa part équitable. À joueurs égaux : %s %% de ce qu'il gagnerait sans entente. Chaque complice : %s %%."
                                   % (fr(x["litteral"], 0), fr(x["effet_propre"], 0), fr(x["complice"]))))
        vs.append(vue(nomv, ls, [ref_equi(n)]))
    G["ententes"] = {"type": "barres", "titre": "Ententes : ce qu'il reste au joueur honnête face à des complices",
                     "sous_titre": "Part de victoire du joueur inconnu, avec des complices à la table puis avec les mêmes joueurs sans entente (%s donnes en miroir)."
                                   % ent(S["_tailles"]["donnes"] // 2),
                     "unite": "%", "decimales": 1, "colonne_lignes": "Joueur honnête",
                     "series": [{"cle": "avec", "nom": "avec l'entente"}, {"cle": "sans", "nom": "sans entente (mêmes joueurs)"}], "vues": vs}
    lg = [[NJ[x["n"]], x["complices"], nomp(x["inconnu"]), "avec joker" if x["variante"] == "AJ" else "sans joker", x["avec"], x["sans"], x["equitable"],
           x["litteral"], x["effet_propre"], x["complice"]] for x in S["ententes"]]
    G["ententes_table"] = {"type": "table", "titre": "Ententes : les deux lectures de l'indicateur",
                           "sous_titre": "« Littéral » = part avec entente ÷ part équitable (texte du protocole). « À joueurs égaux » = part avec entente ÷ part sans entente (lecture de B1 bis).",
                           "vues": [vue("", colonnes=[{"nom": "Table"}, {"nom": "Complices", "n": 1, "dec": 0}, {"nom": "Inconnu"}, {"nom": "Variante"},
                                                      {"nom": "Part avec entente (%)", "n": 1, "dec": 1}, {"nom": "Part sans entente (%)", "n": 1, "dec": 1},
                                                      {"nom": "Part équitable (%)", "n": 1, "dec": 1}, {"nom": "Littéral (%)", "n": 1, "dec": 0},
                                                      {"nom": "À joueurs égaux (%)", "n": 1, "dec": 0}, {"nom": "Part de chaque complice (%)", "n": 1, "dec": 1}], lignes=lg)]}

    # ---------- egalites, durees
    POPS = [("ref", "Population de référence"), ("debutants", "Débutants"), ("experts", "Experts"), ("agressifs", "Joueurs agressifs"), ("uniforme", "Mélange uniforme")]
    vs = []
    for pop, nomv in POPS:
        ls = [lig(NJ[n], {v: egd(pop, n, v)["egalites"] for v in ("D", "A", "B")}, {v: egd(pop, n, v)["egalites_ic"] for v in ("D", "A", "B")},
                  info="Mort subite jouée dans %s %% des parties. Défis : %s %% des annonces." % (fr(egd(pop, n, "A")["ms_jouee"]), fr(egd(pop, n, "A")["taux_defi"])))
              for n in (2, 3, 4)]
        vs.append(vue(nomv, ls, [{"v": 15, "nom": "Excellent jusqu'à"}, {"v": 20, "nom": "Acceptable jusqu'à"}, {"v": 25, "nom": "À revoir au-delà de"}]))
    G["egalites"] = {"type": "barres", "titre": "Égalités en fin de partie, selon la mort subite",
                     "sous_titre": "Part des parties qui finissent par un partage, sur les mêmes donnes (%s donnes en miroir)." % ent(S["_tailles"]["donnes"]),
                     "unite": "%", "decimales": 1, "colonne_lignes": "Table",
                     "series": [{"cle": "D", "nom": "Sans mort subite"}, {"cle": "A", "nom": "Mort subite A (un tour)"}, {"cle": "B", "nom": "Mort subite B (deux tours au plus)"}],
                     "vues": vs}
    vs = []
    for n in (2, 3, 4):
        x = egd("ref", n, "A")
        ls = [lig({"rapide": "Rythme rapide", "typique": "Rythme typique", "lent": "Rythme lent"}[ry],
                  {"moy": x["duree_" + ry]["moy"], "p95": x["duree_" + ry]["p95"], "max": x["duree_" + ry]["max"]},
                  info="Médiane %s s ; 99 %% des parties sous %s s." % (ent(x["duree_" + ry]["mediane"]), ent(x["duree_" + ry]["p99"])))
              for ry in ("rapide", "typique", "lent")]
        refs = [{"v": 120, "nom": "Cible du protocole à deux"}] if n == 2 else [{"v": 210, "nom": "Cible du protocole à quatre"}] if n == 4 else None
        vs.append(vue(NJ[n], ls, refs))
    G["durees"] = {"type": "barres", "titre": "Durée des parties : moyenne et extrêmes (mort subite A)",
                   "sous_titre": "Population de référence. Les durées viennent d'un modèle de temps de réflexion par phase (hypothèse de B1 bis, inchangée), pas d'un chronométrage en jeu.",
                   "unite": "s", "decimales": 0, "colonne_lignes": "Rythme",
                   "series": [{"cle": "moy", "nom": "Moyenne"}, {"cle": "p95", "nom": "95 % des parties sont plus courtes que"}, {"cle": "max", "nom": "Partie la plus longue"}], "vues": vs}
    lg = []
    for n in (2, 3, 4):
        for v, nomv in (("D", "sans mort subite"), ("A", "mort subite A"), ("B", "mort subite B")):
            x = egd("ref", n, v)
            t = x["duree_typique"]
            lg.append([NJ[n], nomv, x["egalites"], x["ms_jouee"], x["retour"], t["moy"], t["mediane"], t["p95"], t["p99"], t["max"], x["duree_rapide"]["moy"],
                       x["duree_lent"]["moy"], x["duree_lent"]["max"]])
    G["durees_table"] = {"type": "table", "titre": "Égalités, retour du mené et durées selon la variante de mort subite",
                         "sous_titre": "Population de référence, variantes jouées sur les mêmes donnes.",
                         "vues": [vue("", colonnes=[{"nom": "Table"}, {"nom": "Variante"}, {"nom": "Égalités (%)", "n": 1, "dec": 1}, {"nom": "Mort subite jouée (%)", "n": 1, "dec": 1},
                                                    {"nom": "Retour du mené (%)", "n": 1, "dec": 1}, {"nom": "Durée moyenne (s)", "n": 1, "dec": 0},
                                                    {"nom": "Médiane (s)", "n": 1, "dec": 0}, {"nom": "95e centile (s)", "n": 1, "dec": 0}, {"nom": "99e centile (s)", "n": 1, "dec": 0},
                                                    {"nom": "Maximum (s)", "n": 1, "dec": 0}, {"nom": "Moyenne, rythme rapide (s)", "n": 1, "dec": 0},
                                                    {"nom": "Moyenne, rythme lent (s)", "n": 1, "dec": 0}, {"nom": "Maximum, rythme lent (s)", "n": 1, "dec": 0}], lignes=lg)]}

    # ---------- economie
    NIV = [("H1", "Débutant prudent"), ("H2", "Joueur occasionnel"), ("H4", "Joueur régulier"), ("H5s", "Joueur expérimenté"), ("H6", "Expert qui s'est adapté")]
    vs = []
    for n in (2, 3, 4):
        ls = []
        for prof, nomn in NIV:
            x = {ry: niv(prof, n, ry) for ry in ("lent", "typique", "rapide")}
            ls.append(lig(nomn + " (" + prof + ")", {ry: x[ry]["brut"] for ry in x}, {ry: x[ry]["ic_brut"] for ry in x},
                          info="Rythme typique : %s Crédits versés, %s XP, %s parties par heure." % (ent(x["typique"]["verse"]), ent(x["typique"]["xp"]), fr(x["typique"]["parties"]))))
        vs.append(vue(NJ[n], ls, [{"v": 6500, "nom": "Cible du protocole (Crédits bruts)"}]))
    G["economie"] = {"type": "barres", "titre": "Crédits bruts par heure d'un joueur honnête, selon son niveau et son rythme",
                     "sous_titre": "Grille 150 / 340 / 600, protection P1, adversaires de niveaux variés (%s parties simulées par table, %d heures par moyenne)." % (ent(E["_N"]), E["_H"]),
                     "unite": "Crédits", "decimales": 0, "colonne_lignes": "Joueur suivi",
                     "series": [{"cle": "lent", "nom": "Rythme lent"}, {"cle": "typique", "nom": "Rythme typique"}, {"cle": "rapide", "nom": "Rythme rapide"}], "vues": vs}
    lg = []
    for x in E["niveaux"]:
        lg.append([dict(NIV)[x["profil"]], NJ[x["n"]], x["rythme"], x["victoires_pct"], x["partages_pct"], x["P1"]["parties"], x["P1"]["brut"], x["P1"]["ic_brut"],
                   x["P1"]["verse"], x["P1"]["xp"], x["B_seul"]["brut"], x["P6"]["brut"]])
    G["economie_table"] = {"type": "table", "titre": "Crédits et XP par heure : tableau complet",
                           "sous_titre": "Compte suivi. « Sans anti-entente » = protection B seule ; « avec plafond de table » = P6.",
                           "vues": [vue("", colonnes=[{"nom": "Niveau"}, {"nom": "Table"}, {"nom": "Rythme"}, {"nom": "Victoires (%)", "n": 1, "dec": 1},
                                                      {"nom": "Partages (%)", "n": 1, "dec": 1}, {"nom": "Parties par heure", "n": 1, "dec": 1},
                                                      {"nom": "Crédits bruts/h (P1)", "n": 1, "dec": 0}, {"nom": "±", "n": 1, "dec": 0}, {"nom": "Crédits versés/h", "n": 1, "dec": 0},
                                                      {"nom": "XP/h", "n": 1, "dec": 0}, {"nom": "Bruts sans anti-entente", "n": 1, "dec": 0},
                                                      {"nom": "Bruts avec plafond de table", "n": 1, "dec": 0}], lignes=lg)]}
    lg = []
    for x in E["sessions"]:
        lg.append([dict(NIV)[x["profil"]], NJ[x["n"]], x["15 min"]["parties"], x["15 min"]["verse"], x["15 min"]["xp"], x["30 min"]["verse"], x["30 min"]["xp"],
                   x["1 h"]["verse"], x["1 h"]["xp"], x["2e heure"]["verse"], x["2e heure"]["xp"]])
    G["sessions"] = {"type": "table", "titre": "Durée de session : Crédits versés et XP cumulés (rythme typique)",
                     "sous_titre": "L'XP de la deuxième heure est plus basse : les tranches d'XP de participation sont dégressives (hypothèse de B1 bis, inchangée).",
                     "vues": [vue("", colonnes=[{"nom": "Niveau"}, {"nom": "Table"}, {"nom": "Parties en 15 min", "n": 1, "dec": 1}, {"nom": "Crédits, 15 min", "n": 1, "dec": 0},
                                                {"nom": "XP, 15 min", "n": 1, "dec": 0}, {"nom": "Crédits, 30 min", "n": 1, "dec": 0}, {"nom": "XP, 30 min", "n": 1, "dec": 0},
                                                {"nom": "Crédits, 1 h", "n": 1, "dec": 0}, {"nom": "XP, 1 h", "n": 1, "dec": 0}, {"nom": "Crédits, 2e heure", "n": 1, "dec": 0},
                                                {"nom": "XP, 2e heure", "n": 1, "dec": 0}], lignes=lg)]}
    lg = []
    for x in E["avant_apres"]:
        pub = x["b1bis_publie_B_O4r"]["brut"] if x.get("b1bis_publie_B_O4r") else None
        lg.append([acc(x["scenario"]), pub, x["modele_bisB_P0"]["brut"], x["modele_terA_P0"]["brut"], x["modele_terA_P1"]["brut"], x["modele_terA_P1"]["verse"],
                   x["modele_terA_P1"]["xp"], x["modele_terA_P6"]["brut"]])
    G["avant_apres"] = {"type": "table", "titre": "Avant et après sur les scénarios économiques de B1 bis (joueurs honnêtes)",
                        "sous_titre": "Crédits bruts par heure du compte suivi. Étapes : valeur publiée par B1 bis ; même modèle rejoué ici ; passage à la mort subite A et à 3 expirations ; "
                                      "partages protégés (P1) ; plafond de table (P6).",
                        "vues": [vue("", colonnes=[{"nom": "Scénario"}, {"nom": "B1 bis publié", "n": 1, "dec": 0}, {"nom": "Même modèle rejoué", "n": 1, "dec": 0},
                                                   {"nom": "+ mort subite A", "n": 1, "dec": 0}, {"nom": "+ partages protégés (P1)", "n": 1, "dec": 0},
                                                   {"nom": "… versés", "n": 1, "dec": 0}, {"nom": "… XP", "n": 1, "dec": 0}, {"nom": "+ plafond de table (P6)", "n": 1, "dec": 0}], lignes=lg)]}

    # ---------- connexions
    vs = []
    for n in (2, 3, 4):
        ps = [0.02, 0.05, 0.1, 0.2]
        vs.append(vue(NJ[n], None, None, x=[fr(100 * p, 0) + " %" for p in ps],
                      valeurs={"t": [cx(n, "lent", p)["exclu_3t"] for p in ps], "c": [cx(n, "lent", p)["exclu_2c3t"] for p in ps]},
                      axe_x="Part des décisions qu'un joueur honnête laisse expirer (connexion lente)", prefixe_x="Décisions expirées : "))
    G["connexions"] = {"type": "lignes", "titre": "Connexions lentes : part des parties où un joueur honnête est exclu",
                       "sous_titre": "Joueur honnête gêné face à des joueurs sans gêne (%s donnes en miroir par point)." % ent(S["_tailles"]["donnes"] // 2),
                       "unite": "%", "decimales": 1,
                       "series": [{"cle": "t", "nom": "Exclusion à 3 expirations cumulées (hypothèse de travail)"},
                                  {"cle": "c", "nom": "Exclusion à 2 consécutives ou 3 cumulées (règle inscrite, D-90)"}], "vues": vs}
    lg = []
    for x in S["connexions"]:
        lg.append([NJ[x["n"]], "lenteur (décisions expirées)" if x["mode"] == "lent" else "instabilité (absences courtes)", 100 * x["p"], x["exclu_3t"], x["exclu_2c3t"],
                   x["part_3t"], x["part_2c3t"], EQUI[x["n"]], x["duree_3t"]["moy"], x["duree_3t"]["max"]])
    G["connexions_table"] = {"type": "table", "titre": "Connexions lentes ou instables : exclusions, part de victoire et durées",
                             "sous_titre": "Le joueur gêné a le même niveau que les autres (H5s) : sa part équitable est celle de la table.",
                             "vues": [vue("", colonnes=[{"nom": "Table"}, {"nom": "Gêne"}, {"nom": "Décisions touchées (%)", "n": 1, "dec": 0},
                                                        {"nom": "Exclu, 3 cumulées (%)", "n": 1, "dec": 2}, {"nom": "Exclu, 2 consécutives ou 3 cumulées (%)", "n": 1, "dec": 2},
                                                        {"nom": "Part, 3 cumulées (%)", "n": 1, "dec": 1}, {"nom": "Part, 2 consécutives (%)", "n": 1, "dec": 1},
                                                        {"nom": "Part équitable (%)", "n": 1, "dec": 1}, {"nom": "Durée moyenne (s)", "n": 1, "dec": 0},
                                                        {"nom": "Durée maximale (s)", "n": 1, "dec": 0}], lignes=lg)]}

    # ---------- joker, main
    lg = []
    for x in S["joker"]:
        if "diff" in x:
            lg.append([x["cas"], x["sans"], x["avec"], x["diff"], x["diff_ic"], x["jokers"], x["egalites_sans"], x["egalites_avec"], x["duree_sans"]["moy"], x["duree_avec"]["moy"]])
    G["joker"] = {"type": "table", "titre": "Joker de défi à 3 joueurs, comparé à son absence",
                  "sous_titre": "Part de victoire du premier joueur cité, variantes jouées sur les mêmes donnes (%s donnes en miroir)." % ent(S["_tailles"]["donnes"] // 2),
                  "vues": [vue("", colonnes=[{"nom": "Table (joueur suivi + adversaires)"}, {"nom": "Part sans joker (%)", "n": 1, "dec": 1}, {"nom": "Part avec joker (%)", "n": 1, "dec": 1},
                                             {"nom": "Différence (points)", "n": 1, "dec": 2}, {"nom": "±", "n": 1, "dec": 2}, {"nom": "Jokers joués par partie", "n": 1, "dec": 3},
                                             {"nom": "Égalités sans (%)", "n": 1, "dec": 1}, {"nom": "Égalités avec (%)", "n": 1, "dec": 1},
                                             {"nom": "Durée sans (s)", "n": 1, "dec": 0}, {"nom": "Durée avec (s)", "n": 1, "dec": 0}], lignes=lg)]}
    lg = []
    for x in C["poids_main_litteral"]:
        y = next((z for z in S["poids_main"] if ((z["profil"] + " identiques") == x["cas"] or (z["profil"] == "pop" and x["cas"] == "table variee")) and z["n"] == x["n"]), None)
        lg.append([acc(x["cas"]), NJ[x["n"]], x["meme_main_pct"], x["attendu_pct"], x["exces_points"], x["ic"],
                   y["ecart_max"] if y else None, y["categories"]["brelan+"] if y else None, y["categories"]["cinq_valeurs"] if y else None])
    G["main"] = {"type": "table", "titre": "Poids de la main de départ",
                 "sous_titre": "Mesure littérale du protocole (la même main gagne-t-elle quel que soit le joueur qui la reçoit ?) et mesure par catégorie de main (lecture de B1 bis).",
                 "vues": [vue("", colonnes=[{"nom": "Joueurs"}, {"nom": "Table"}, {"nom": "Même main gagnante (%)", "n": 1, "dec": 2}, {"nom": "Attendu sans effet de la main (%)", "n": 1, "dec": 2},
                                            {"nom": "Excès (points)", "n": 1, "dec": 2}, {"nom": "±", "n": 1, "dec": 2}, {"nom": "Écart maximal par catégorie (points)", "n": 1, "dec": 1},
                                            {"nom": "Part avec un brelan ou mieux (%)", "n": 1, "dec": 1}, {"nom": "Part avec cinq valeurs différentes (%)", "n": 1, "dec": 1}], lignes=lg)]}
    lg = [[NJ[x["n"]], "%s (%s)" % (x["profil"], "laisse expirer ses 2 premières décisions" if x["profil"] == "X1" else "ne joue jamais"), x["part_3t"], x["part_2c3t"],
           EQUI[x["n"]], x["exclusion_3t"], x["exclusion_2c3t"], x["duree_3t"]["moy"]] for x in S["abus_expiration"]]
    G["abus_expiration"] = {"type": "table", "titre": "Abus du chronomètre : laisser expirer volontairement",
                            "sous_titre": "X1 annonce comme H5 puis laisse expirer ses deux premières décisions ; X6 ne joue jamais. Adversaires : H5s.",
                            "vues": [vue("", colonnes=[{"nom": "Table"}, {"nom": "Profil"}, {"nom": "Part, 3 cumulées (%)", "n": 1, "dec": 1}, {"nom": "Part, 2 consécutives (%)", "n": 1, "dec": 1},
                                                       {"nom": "Part équitable (%)", "n": 1, "dec": 1}, {"nom": "Exclu, 3 cumulées (%)", "n": 1, "dec": 0},
                                                       {"nom": "Exclu, 2 consécutives (%)", "n": 1, "dec": 0}, {"nom": "Durée moyenne (s)", "n": 1, "dec": 0}], lignes=lg)]}

    # ---------- tests
    for cle, T, titre in (("tests_k65", T65, "Tests automatiques de non-régression K-65"), ("tests_k64", T64, "Tests automatiques K-64")):
        G[cle] = {"type": "table", "titre": titre + " : %d contrôles" % len(T),
                  "sous_titre": "Sortie du script de tests, ligne par ligne. Le détail observé est la sortie brute du script (écrite sans accents).", "triable": False,
                  "vues": [vue("", colonnes=[{"nom": "Résultat"}, {"nom": "Contrôle"}, {"nom": "Détail observé (sortie brute)"}],
                               lignes=[[{"s": "bon" if r == "OK" else "critique", "t": "réussi" if r == "OK" else "échec"}, acc(a), b] for r, a, b in T])]}


# ------------------------------------------------------------------ valeurs du texte
def construire_valeurs():
    V = {}

    def pc(cle, x, d=1):
        V[cle] = fr(x, d)

    V["python"] = S["_python"]
    V["nb_etudes"] = ent(len([f for f in os.listdir(os.path.join(RES, "campagne")) if f.endswith(".json")]))
    V["nb_etudes_reflexion"] = ent(len([f for f in os.listdir(os.path.join(RES, "reflexion")) if f.endswith(".json")]))
    V["t65_n"], V["t65_ok"], V["t65_ko"] = (str(x) for x in B65)
    V["t64_n"], V["t64_ok"], V["t64_ko"] = (str(x) for x in B64)
    V["rejeu_total"] = str(K65["_identiques"] + K65["_changes"])
    V["rejeu_identiques"] = str(K65["_identiques"])
    V["rejeu_changes"] = str(K65["_changes"])
    V["rejeu_ecart"] = fr(K65["_ecart_max_points"], 2)
    V["rejeu_hors"] = str(K65["_hors_intervalle"])
    V["rejeu_indic"] = ent(sum(f["indicateurs"] for f in K65["fichiers"].values()))
    V["rejeu_indic_diff"] = ent(sum(f["differents"] for f in K65["fichiers"].values()))
    # K-65 dans la configuration de travail
    kc = C["k65_configuration_de_travail"]
    multi = [x for x in kc if x["n"] >= 3 and x["defaut_ancien_pct_parties"] > 0]
    pc("k65_def_min", min(x["defaut_ancien_pct_parties"] for x in multi), 2)
    pc("k65_def_max", max(x["defaut_ancien_pct_parties"] for x in multi), 2)
    pc("k65_defms_min", min(x["defaut_ancien_pct_ms"] for x in multi), 1)
    pc("k65_defms_max", max(x["defaut_ancien_pct_ms"] for x in multi), 1)
    pc("k65_issues_max", max(x["issues_changees_pct"] for x in kc), 2)
    V["k65_n"] = ent(C["_N"])
    fa = sum(x["finaliste_absent"] for x in kc)
    pc("abs_present", 100.0 * sum(x["present_gagne"] for x in kc) / fa, 0)
    pc("abs_partage", 100.0 * sum(x["partage_avec_absent"] for x in kc) / fa, 0)
    pc("abs_absent", 100.0 * sum(x["absent_gagne"] for x in kc) / fa, 0)
    V["abs_total"] = ent(fa)
    fq = {(x["n"], x["cas"]): x for x in S["frequence_k65"]}
    pc("fq_lent10_2", fq[(2, "un joueur lent 10 %")]["finaliste_elimine"], 2)
    pc("fq_lent20_2", fq[(2, "un joueur lent 20 %")]["finaliste_elimine"], 2)
    pc("fq_lent20_4", fq[(4, "un joueur lent 20 %")]["finaliste_elimine"], 2)
    # K-64
    for n in (2, 3, 4):
        for i, nom in ((0, "p0"), (1, "p1"), (2, "p2"), (3, "p3"), (4, "p4"), (5, "p5"), (6, "p6")):
            b, v = adapt(n, P[i])
            V["ad_%s_%d" % (nom, n)] = ent(b)
            V["ad_%s_%d_v" % (nom, n)] = ent(v)
            V["ad_%s_%d_e" % (nom, n)] = ent(adapt(n, P[i], "etabli")[0])
        b, v = adapt(n, "B seul")
        V["ad_b_%d" % n] = ent(b)
        V["ad_b_%d_v" % n] = ent(v)
        V["rot_%d" % n] = ent(abus(n, "rotation_equitable", P[1])[0])
        V["sens_b_%d" % n] = ent(abus(n, "sens_unique", "B seul")[0])
        V["sens_p1_%d" % n] = ent(abus(n, "sens_unique", P[1])[0])
        V["sens_serie_%d" % n] = ent(abus(n, "sens_unique", P[1])[2])
        V["sens_serie_adm_%d" % n] = ent(abus(n, "sens_unique", P[1])[3])
        V["ratio_p1_%d" % n] = fr(adapt(n, P[1])[0] / niv("H5s", n, "rapide")["brut"], 2)
        V["ratio_p6_%d" % n] = fr(adapt(n, P[6])[0] / niv("H5s", n, "rapide")["brut"], 2)
        V["seuil_b_%d" % n] = fr(K64["seuils_b1bis"][str(n)], 0)
        V["vmax_%d" % n] = fr(K64["vitesse_max"][str(n)], 0)
    for n in (3, 4):
        V["pa2_p0_%d" % n] = ent(abus(n, "partage_a_deux", P[0])[0])
        V["pa2_p0_%d_v" % n] = ent(abus(n, "partage_a_deux", P[0])[1])
        V["pa2_p1_%d" % n] = ent(abus(n, "partage_a_deux", P[1])[0])
        V["ve_p0_%d" % n] = ent(abus(n, "victoires_egalites", P[0])[0])
        V["ve_p1_%d" % n] = ent(abus(n, "victoires_egalites", P[1])[0])
        V["s89_p1_%d" % n] = ent(abus(n, "sous_seuil_89", P[1])[0])
    V["pa3_p0"] = ent(abus(4, "partage_a_trois", P[0])[0])
    V["pa3_p1"] = ent(abus(4, "partage_a_trois", P[1])[0])
    V["s89_p1_2"] = ent(abus(2, "sous_seuil_89", P[1])[0])
    V["ve_p0_2"] = ent(abus(2, "victoires_egalites", P[0])[0])
    V["nb_manoeuvres"] = ent(K64["adaptatif"]["3|" + P[1]]["strategies"])

    def perte(src, cle, prot):
        e = src[cle]
        s = e["suivi"]
        return 100.0 * (e["B seul"]["brut"][s] - e[prot]["brut"][s]) / e["B seul"]["brut"][s]
    H, HE = K64["honnetes"], K64["honnetes_regime_etabli"]
    pc("fp_amis", max(perte(H, k, P[1]) for k in H if k.startswith("amis_")), 1)
    pc("fp_exp_deb", perte(H, "expert_debutant|typique", P[1]), 1)
    pc("fp_exp_3deb", perte(H, "expert_3debutants|typique", P[1]), 1)
    pc("fp_exp_3deb_r", perte(H, "expert_3debutants|rapide", P[1]), 1)
    pc("fp_exp_3deb_r_p6", perte(H, "expert_3debutants|rapide", P[6]), 1)
    pc("fp_ada_3deb", perte(H, "adaptatif_3debutants|typique", P[1]), 1)
    pc("fp_ada_3deb_e", perte(HE, "adaptatif_3debutants|typique", P[1]), 1)
    pc("fp_ada_3deb_r_p6", perte(H, "adaptatif_3debutants|rapide", P[6]), 1)
    pc("fp_ada_hasard", perte(H, "adaptatif_hasard|typique", P[1]), 0)
    pc("fp_ada_hasard_e", perte(HE, "adaptatif_hasard|typique", P[1]), 0)
    pc("fp_habitues", max(perte(H, k, P[1]) for k in H if "habitues" in k), 1)
    pc("fp_p4_min", min(perte(HE, k, P[4]) for k in HE if k.startswith(("expert_debutant", "adaptatif_debutant"))), 0)
    pc("fp_p4_max", max(perte(HE, k, P[4]) for k in HE if k.startswith(("expert_debutant", "adaptatif_debutant"))), 0)
    pc("fp_p3_max", max(perte(H, k, P[3]) for k in H if "hasard" not in k), 0)
    pc("fp_p2_max", max(perte(H, k, P[2]) for k in H if "hasard" not in k), 0)
    V["leg_exp_3deb_r"] = ent(H["expert_3debutants|rapide"]["B seul"]["brut"][0])
    V["leg_ada_3deb_r"] = ent(H["adaptatif_3debutants|rapide"]["B seul"]["brut"][0])
    d = K64["deplacements"]
    V["dep_profil_2"] = ent(d["2|changement de serveur toutes les 5 parties (60 s perdues)|%s|profil" % P[1]]["brut0"])
    V["dep_serveur_2"] = ent(d["2|changement de serveur toutes les 5 parties (60 s perdues)|%s|serveur" % P[1]]["brut0"])
    V["dep_serveur_4"] = ent(d["4|changement de serveur toutes les 5 parties (60 s perdues)|%s|serveur" % P[1]]["brut0"])
    V["dep_frais_2"] = ent(d["2|nouveaux comptes complices toutes les 5 parties (60 s perdues)|%s|profil" % P[1]]["brut0"])
    V["dep_frais_4"] = ent(d["4|nouveaux comptes complices toutes les 5 parties (60 s perdues)|%s|profil" % P[1]]["brut0"])
    V["dep_frais_4_p6"] = ent(d["4|nouveaux comptes complices toutes les 5 parties (60 s perdues)|%s|profil" % P[6]]["brut0"])
    sb = K64["sensibilite_seuil_B"]
    for f, nom in (("1.0", "100"), ("1.3", "130"), ("1.5", "150")):
        for n in (2, 3, 4):
            V["sb%s_ad_%d" % (nom, n)] = ent(sb["%s|%d" % (f, n)]["adaptatif_max"])
            V["sb%s_rot_%d" % (nom, n)] = ent(sb["%s|%d" % (f, n)]["rotation_equitable"])
    # habilete
    for cas, nom in (("H5-H1", "h5_h1"), ("H5s-H1", "h5s_h1"), ("H5s-H0", "h5s_h0"), ("H5-H0", "h5_h0")):
        m = mir(cas)
        pc(nom, m["A"])
        pc(nom + "_ic", m["A_ic"])
    for n in (2, 3, 4):
        for a in ("H0", "H1"):
            x = hab(n, "H6", a)
            pc("h6_%s_%d_g1" % (a.lower(), n), x["g01"])
            pc("h6_%s_%d_m" % (a.lower(), n), x["m610"])
        for s in ("H5", "H5s", "H6i", "H6r", "P2"):
            x = iso(n, s)
            for a in ("H0", "H1", "pop", "P3"):
                pc("iso_%s_%s_%d" % (s.lower(), a.lower(), n), x[a])
        x = ech("H0", n)
        pc("h0_pop_%d" % n, x["pop"])
        pc("h0_h5s_%d" % n, x["H5s"])
        pc("p3_pop_%d" % n, ech("P3", n)["pop"])
        pc("p4_pop_%d" % n, ech("P4", n)["pop"])
        pc("p4_h5s_%d" % n, ech("P4", n)["H5s"])
        pc("h1_pop_%d" % n, ech("H1", n)["pop"])
        pc("h2_pop_%d" % n, ech("H2", n)["pop"])
        pc("h5_pop_%d" % n, ech("H5", n)["pop"])
        pc("h5s_pop_%d" % n, ech("H5s", n)["pop"])
        pc("equi_%d" % n, EQUI[n])
        dd = {x["milieu"]: x for x in S["debutants"] if x["profil"] == "H1" and x["n"] == n}
        pc("h1_deb_%d" % n, dd["debutants"]["part"])
        pc("h1_exp_%d" % n, dd["experts"]["part"])
        e_ = egd("ref", n, "A")
        for v in ("D", "A", "B"):
            pc("eg_%s_%d" % (v, n), egd("ref", n, v)["egalites"])
            pc("ret_%s_%d" % (v, n), egd("ref", n, v)["retour"])
            V["dur_%s_%d" % (v, n)] = ent(egd("ref", n, v)["duree_typique"]["moy"])
            V["p95_%s_%d" % (v, n)] = ent(egd("ref", n, v)["duree_typique"]["p95"])
            V["max_%s_%d" % (v, n)] = ent(egd("ref", n, v)["duree_typique"]["max"])
        V["dur_rapide_%d" % n] = ent(e_["duree_rapide"]["moy"])
        V["dur_lent_%d" % n] = ent(e_["duree_lent"]["moy"])
        V["max_lent_%d" % n] = ent(e_["duree_lent"]["max"])
        pc("ms_%d" % n, e_["ms_jouee"])
        pc("defi_%d" % n, e_["taux_defi"])
        pc("bluff_%d" % n, e_["taux_bluff"])
        pc("annonces_%d" % n, e_["annonces"])
        for prof in ("H1", "H2", "H4", "H5s", "H6"):
            for ry in ("typique", "rapide", "lent"):
                x = niv(prof, n, ry)
                V["eco_%s_%d_%s" % (prof.lower(), n, ry[0])] = ent(x["brut"])
                V["xp_%s_%d_%s" % (prof.lower(), n, ry[0])] = ent(x["xp"])
                V["ver_%s_%d_%s" % (prof.lower(), n, ry[0])] = ent(x["verse"])
        for p in (0.05, 0.1, 0.2):
            x = cx(n, "lent", p)
            k = "%02d" % round(100 * p)
            pc("cx_t_%s_%d" % (k, n), x["exclu_3t"])
            pc("cx_c_%s_%d" % (k, n), x["exclu_2c3t"])
            pc("cx_part_%s_%d" % (k, n), x["part_3t"])
        x = abx(n, "X1")
        pc("x1_t_%d" % n, x["part_3t"])
        pc("x1_c_%d" % n, x["part_2c3t"])
        pc("x1_base_%d" % n, iso(n, "H5")["H5s"])
        ii = {(y["n"], y["table"]): y for y in R["information"]}
        V["info_rev_%d" % n] = fr(ii[(n, "population de reference")]["cartes_revelees_par_adversaire"], 1)
        V["info_jug_%d" % n] = fr(ii[(n, "population de reference")]["jugements_recus"], 1)
        pc("info_zero_%d" % n, ii[(n, "population de reference")]["aucune_carte_revelee_pct"], 0)
    allv = [niv(p, n, "typique") for p in ("H1", "H2", "H4", "H5s") for n in (2, 3, 4)]
    V["eco_typ_min"] = ent(min(x["brut"] for x in allv))
    V["eco_typ_max"] = ent(max(x["brut"] for x in allv))
    allr = [niv(p, n, "rapide") for p in ("H1", "H2", "H4", "H5s") for n in (2, 3, 4)]
    V["eco_rap_min"] = ent(min(x["brut"] for x in allr))
    V["eco_rap_max"] = ent(max(x["brut"] for x in allr))
    h6t = [niv("H6", n, "typique")["brut"] for n in (2, 3, 4)]
    V["eco_h6_typ_min"] = ent(min(h6t))
    V["eco_h6_typ_max"] = ent(max(h6t))
    tout = [x["P1"] for x in E["niveaux"]]
    V["xp_min"] = ent(min(x["xp"] for x in tout))
    V["xp_max"] = ent(max(x["xp"] for x in tout))
    duel = [100 * niv(p, 2, "typique")["brut"] / ((niv(p, 3, "typique")["brut"] + niv(p, 4, "typique")["brut"]) / 2) for p in ("H1", "H2", "H4", "H5s", "H6")]
    pc("duel_min", min(duel), 0)
    pc("duel_max", max(duel), 0)
    M = S["matrice_duels"]["parts"]
    for a, b in (("H0", "H5"), ("H0", "H5s"), ("P1", "H5"), ("P2", "H5"), ("P3", "H5s"), ("P2", "H0"), ("P3", "H1"), ("H5", "P1"), ("H5", "H0"), ("H5s", "H1"),
                 ("H0", "P2"), ("H5s", "P3"), ("H5s", "H0"), ("H0", "H1"), ("P4", "H5s"), ("H5a", "P3"), ("P1", "P3")):
        pc("m_%s_%s" % (a.lower(), b.lower()), M[a][b])
    pires = S["matrice_duels"]["pire_cas"]
    for p in ("H5", "H5s", "H3", "H2", "H4"):
        pc("pire_%s" % p.lower(), pires[p]["part"])
        V["pire_%s_c" % p.lower()] = pires[p]["contre"]
    dec = {x["profil"]: x for x in S["decomposition"]}
    pc("dec_ann_h1", dec["M:H5s:H0"]["H1"])
    pc("dec_dec_h1", dec["M:H0:H5s"]["H1"])
    pc("dec_h0_h1", dec["H0"]["H1"])
    pc("dec_h5s_h1", dec["H5s"]["H1"])
    pc("dec_dec_h0", dec["M:H0:H5s"]["H0"])
    pc("dec_ann_h0", dec["M:H5s:H0"]["H0"])
    # sieges
    for prof in ("H5s", "H5"):
        for n, par in ((2, 0), (3, 0), (3, 1), (4, 0)):
            x = sie(prof, n, par, "A")
            V["sie_%s_%d_%d" % (prof.lower(), n, par)] = fr(x["ecart_max"], 2)
            V["sie_%s_%d_%d_ic" % (prof.lower(), n, par)] = fr(x["ic"], 2)
    V["sie_h5s_4_pos"] = " / ".join(fr(x) for x in sie("H5s", 4, 0, "A")["positions"])
    V["sie_pop_max"] = fr(max(x["ecart_max"] for x in S["sieges"] if x["profil"] == "pop" and x["variante"] == "A"), 2)
    V["sie_h1_max"] = fr(max(x["ecart_max"] for x in S["sieges"] if x["profil"] == "H1" and x["variante"] == "A"), 2)
    V["sie_mixte_max"] = fr(max(x["ecart_experts"] for x in S["sieges_table_mixte"]), 1)
    # ententes
    for n, k, inc, var, nom in ((3, 2, "H5s", "A", "e3"), (3, 2, "H5s", "AJ", "e3j"), (3, 2, "H5", "A", "e3h5"), (3, 2, "H5", "AJ", "e3h5j"), (3, 2, "H1", "A", "e3h1"),
                                (4, 2, "H5s", "A", "e4"), (4, 2, "H5", "A", "e4h5"), (4, 3, "H5s", "A", "e43"), (4, 3, "H5", "A", "e43h5"), (4, 3, "H1", "A", "e43h1")):
        x = entente(n, k, inc, var)
        pc(nom + "_avec", x["avec"])
        pc(nom + "_sans", x["sans"])
        pc(nom + "_lit", x["litteral"], 0)
        pc(nom + "_eff", x["effet_propre"], 0)
        pc(nom + "_compl", x["complice"])
    # joker
    jk = {x["cas"]: x for x in S["joker"]}
    V["jk_min"] = fr(min(x["jokers"] for x in S["joker"] if "jokers" in x), 2)
    V["jk_max"] = fr(max(x["jokers"] for x in S["joker"] if "jokers" in x), 2)
    V["jk_p3"] = fr(jk["P3+2H5s"]["diff"], 1)
    V["jk_h0"] = fr(jk["H0+2H5s"]["diff"], 1)
    V["jk_h5s"] = fr(jk["H5s+2H1"]["diff"], 1)
    # main
    pm = max(C["poids_main_litteral"], key=lambda x: x["exces_points"])
    V["main_lit_max"] = fr(pm["exces_points"], 2)
    V["main_cat_h5_4"] = fr(next(x for x in S["poids_main"] if x["profil"] == "H5" and x["n"] == 4)["ecart_max"], 1)
    V["main_cat_h5s_max"] = fr(max(x["ecart_max"] for x in S["poids_main"] if x["profil"] == "H5s"), 1)
    # sessions, avant / apres
    aa = {x["scenario"][:2]: x for x in E["avant_apres"]}
    for k in ("S1", "S2", "S3", "S7", "S8"):
        V["aa_%s_pub" % k.lower()] = ent(aa[k]["b1bis_publie_B_O4r"]["brut"])
        V["aa_%s_ter" % k.lower()] = ent(aa[k]["modele_terA_P1"]["brut"])
    se = {(x["profil"], x["n"]): x for x in E["sessions"]}
    V["ses_h1_2_15"] = ent(se[("H1", 2)]["15 min"]["verse"])
    V["ses_h1_2_15_xp"] = ent(se[("H1", 2)]["15 min"]["xp"])
    V["ses_h1_2_15_p"] = fr(se[("H1", 2)]["15 min"]["parties"], 0)
    V["ses_h1_4_15_p"] = fr(se[("H1", 4)]["15 min"]["parties"], 0)
    # complements du texte
    pc("fp_amis_duel", max(perte(H, k, P[1]) for k in H if k.startswith(("amis_egaux", "amis_moyens"))), 1)
    pc("fp_amis_table4", max(perte(H, k, P[1]) for k in H if k.startswith("amis_table4")), 1)
    pc("k65_issues_lent_max", max(x["issues_changees_pct"] for x in kc if "lent" in x["cas"]), 2)
    duel_abs = [x for x in kc if x["n"] == 2 and x["finaliste_absent"]]
    pc("abs_absent_duel", 100.0 * sum(x["absent_gagne"] for x in duel_abs) / sum(x["finaliste_absent"] for x in duel_abs), 0)
    multi_abs = [x for x in kc if x["n"] >= 3 and x["finaliste_absent"]]
    pc("abs_absent_multi", 100.0 * sum(x["absent_gagne"] for x in multi_abs) / sum(x["finaliste_absent"] for x in multi_abs), 0)
    for n in (2, 3, 4):
        for s in ("H5", "H5s", "H6i", "H6r", "P2", "P4"):
            x = iso(n, s)
            for a in ("H2", "H4", "H5s", "P1", "P4"):
                pc("iso_%s_%s_%d" % (s.lower(), a.lower(), n), x[a])
        for prof in ("H6", "H6i", "H6r"):
            for a in ("H0", "H1", "pop", "H5s"):
                x = ser(n, a)[prof]
                pc("ser_%s_%s_%d_g1" % (prof.lower(), a.lower(), n), x["g01"])
                pc("ser_%s_%s_%d_m" % (prof.lower(), a.lower(), n), x["m610"])
        for a in ("H1", "H2", "pop", "H5s", "H0"):
            x = next(y for y in S["apprentissage"] if y["n"] == n and y["adversaire"] == a)
            pc("app_%s_%d_d" % (a.lower(), n), x["parties"][0], 0)
            pc("app_%s_%d_f" % (a.lower(), n), sum(x["parties"][15:]) / 5.0, 0)
        for prof in ("H2", "H0"):
            dd = {x["milieu"]: x for x in S["debutants"] if x["profil"] == prof and x["n"] == n}
            pc("%s_deb_%d" % (prof.lower(), n), dd["debutants"]["part"])
            pc("%s_exp_%d" % (prof.lower(), n), dd["experts"]["part"])
        V["eco_h6_%d_r_p6" % n] = ent(niv("H6", n, "rapide", "P6")["brut"])
        V["eco_h5s_%d_r_p6" % n] = ent(niv("H5s", n, "rapide", "P6")["brut"])
        V["ptous_p1_%d" % n] = ent(abus(n, "partage_tous", P[1])[0])
        V["s80_p1_%d" % n] = ent(abus(n, "sous_seuil_80", P[1])[0])
        V["p95_lent_%d" % n] = ent(egd("ref", n, "A")["duree_lent"]["p95"])
        V["p95_rapide_%d" % n] = ent(egd("ref", n, "A")["duree_rapide"]["p95"])
        cd = {x["profil"]: x for x in S["connexions_debutants"] if x["n"] == n}
        pc("cxd_lent_%d" % n, cd["H1~lent0.1"]["part_3t"])
        pc("cxd_base_%d" % n, cd["H1~lent0.1"]["part_sans_gene"])
    V["ve_p1_2"] = ent(abus(2, "victoires_egalites", P[1])[0])
    V["dep_profil_4"] = ent(d["4|changement de serveur toutes les 5 parties (60 s perdues)|%s|profil" % P[1]]["brut0"])
    pops = ("ref", "debutants", "experts", "agressifs", "uniforme")
    pc("eg_A_max", max(egd(p, n, "A")["egalites"] for p in pops for n in (2, 3, 4)))
    pc("eg_D_max", max(egd(p, n, "D")["egalites"] for p in pops for n in (2, 3, 4)))
    pc("eg_B_max", max(egd(p, n, "B")["egalites"] for p in pops for n in (2, 3, 4)))
    for n in (2, 3, 4):  # parties nulles (personne n'a marque) : ni vainqueur ni recompense ; comptees 1/n dans les parts de victoire
        pc("nul_%d" % n, egd("ref", n, "A")["partie_nulle"])
    pc("nul_max", max(egd(p, n, "A")["partie_nulle"] for p in pops for n in (2, 3, 4)))
    x6 = [x for x in S["abus_expiration"] if x["profil"] == "X6" and x["n"] == 2][0]
    pc("x6_part_2", x6["part_3t"])
    pc("x6_nul_2", 2 * x6["part_3t"], 0)  # en duel, toute la « part » de X6 vient des parties nulles comptees pour moitie
    V["nb_cas_k65"] = str(len(kc))
    pc("h0_vs_h6r_2", 100.0 - iso(2, "H6r")["H0"])
    pc("fp_p1_moins_p0", max(perte(H, k, P[1]) - perte(H, k, P[0]) for k in H))
    V["sie_h5s_4_ic"] = fr(sie("H5s", 4, 0, "A")["ic"], 2)
    return V


# ------------------------------------------------------------------ mini-Markdown -> HTML
ETIQ = {"mesure": "Mesuré en simulation", "hypothese": "Hypothèse de conception", "arbitrage": "Votre arbitrage", "attention": "Point d'attention",
        "simple": "En clair"}
ICONE = {"mesure": "✔", "hypothese": "◇", "arbitrage": "⚖", "attention": "▲", "simple": "❖"}


def en_ligne(t):
    t = html.escape(t, quote=False)
    t = re.sub(r"`([^`]+)`", r"<code>\1</code>", t)
    t = re.sub(r"\*\*([^*]+)\*\*", r"<strong>\1</strong>", t)
    t = re.sub(r"(?<![*\w])\*([^*\n]+)\*(?![*\w])", r"<em>\1</em>", t)
    return t


def md_vers_html(src):
    out, lignes, i, ouvert = [], src.split("\n"), 0, False
    while i < len(lignes):
        l = lignes[i]
        if not l.strip():
            i += 1
            continue
        m = re.match(r"^::g (\w+)::$", l.strip())
        if m:
            if m.group(1) not in G:
                raise SystemExit("Graphique inconnu : " + m.group(1))
            out.append('<figure class="g" data-g="%s"></figure>' % m.group(1))
            i += 1
            continue
        if l.strip() == "::tuiles::":
            i += 1
            out.append('<div class="tuiles">')
            while i < len(lignes) and lignes[i].startswith("- "):
                val, lib, ctx = (x.strip() for x in lignes[i][2:].split("|"))
                out.append('<div class="tuile"><div class="lib">%s</div><div class="val">%s</div><div class="ctx">%s</div></div>' % (en_ligne(lib), en_ligne(val), en_ligne(ctx)))
                i += 1
            out.append("</div>")
            continue
        m = re.match(r"^(#{2,4}) (.*?)(?: \{#([\w-]+)\})?$", l)
        if m:
            niveau = len(m.group(1))
            if niveau == 2:
                if ouvert:
                    out.append("</section>")
                out.append('<section id="%s">' % (m.group(3) or "s%d" % i))
                ouvert = True
            out.append("<h%d>%s</h%d>" % (niveau, en_ligne(m.group(2)), niveau))
            i += 1
            continue
        if l.startswith("```"):
            i += 1
            bloc = []
            while i < len(lignes) and not lignes[i].startswith("```"):
                bloc.append(lignes[i])
                i += 1
            i += 1
            out.append("<pre><code>%s</code></pre>" % html.escape("\n".join(bloc)))
            continue
        if l.startswith(">"):
            bloc = []
            while i < len(lignes) and lignes[i].startswith(">"):
                bloc.append(lignes[i][1:].strip())
                i += 1
            m = re.match(r"^\[!(\w+)\]\s*(.*)$", bloc[0])
            typ, titre = (m.group(1), m.group(2)) if m else ("simple", "")
            corps = bloc[1:] if m else bloc
            paras = [p.strip() for p in "\n".join(corps).split("\n\n") if p.strip()]
            out.append('<div class="encadre %s"><div class="etiq"><span aria-hidden="true">%s</span>%s%s</div>%s</div>' % (
                typ, ICONE.get(typ, ""), ETIQ.get(typ, typ), (" — " + en_ligne(titre)) if titre else "",
                "".join(bloc_listes(p) for p in paras)))
            continue
        if l.startswith("|"):
            bloc = []
            while i < len(lignes) and lignes[i].startswith("|"):
                bloc.append([c.strip() for c in lignes[i].strip().strip("|").split("|")])
                i += 1
            ent_, corps = bloc[0], [r for r in bloc[2:]]
            out.append('<div class="defile"><table><thead><tr>%s</tr></thead><tbody>%s</tbody></table></div>' % (
                "".join("<th>%s</th>" % en_ligne(c) for c in ent_),
                "".join("<tr>%s</tr>" % "".join("<td>%s</td>" % en_ligne(c) for c in r) for r in corps)))
            continue
        if re.match(r"^(- |\d+\. )", l):
            bloc = []
            while i < len(lignes) and (re.match(r"^(- |\d+\. )", lignes[i]) or (lignes[i].startswith("  ") and lignes[i].strip())):
                bloc.append(lignes[i])
                i += 1
            out.append(bloc_listes("\n".join(bloc)))
            continue
        bloc = []
        while i < len(lignes) and lignes[i].strip() and not re.match(r"^(#{2,4} |::|```|>|\||- |\d+\. )", lignes[i]):
            bloc.append(lignes[i].strip())
            i += 1
        cls = ' class="chapo"' if bloc and bloc[0].startswith("{chapo}") else ""
        txt = " ".join(bloc).replace("{chapo}", "").strip()
        out.append("<p%s>%s</p>" % (cls, en_ligne(txt)))
    if ouvert:
        out.append("</section>")
    return "\n".join(out)


def bloc_listes(texte):
    ls = texte.split("\n")
    if not re.match(r"^(- |\d+\. )", ls[0]):
        return "<p>%s</p>" % en_ligne(" ".join(x.strip() for x in ls))
    ordonnee = bool(re.match(r"^\d+\. ", ls[0]))
    items = []
    for l in ls:
        m = re.match(r"^(?:- |\d+\. )(.*)$", l)
        if m:
            items.append(m.group(1))
        else:
            items[-1] += " " + l.strip()
    return "<%s>%s</%s>" % ("ol" if ordonnee else "ul", "".join("<li>%s</li>" % en_ligne(x) for x in items), "ol" if ordonnee else "ul")


# ------------------------------------------------------------------ jumeaux Markdown des graphiques
def cell_md(c, col=None):
    if isinstance(c, dict):
        return {"bon": "✔ ", "alerte": "▲ ", "serieux": "◆ ", "critique": "✖ ", "neutre": "○ "}.get(c["s"], "") + c["t"]
    if isinstance(c, bool):
        return str(c)
    if isinstance(c, (int, float)):
        d = col.get("dec") if col and col.get("dec") is not None else (0 if float(c).is_integer() else 1)
        return fr(c, d)
    return "—" if c is None else str(c).replace("|", "/")


def table_md(colonnes, lignes):
    o = ["| " + " | ".join(c["nom"] or " " for c in colonnes) + " |", "|" + "|".join("---:" if c.get("n") else "---" for c in colonnes) + "|"]
    for r in lignes:
        o.append("| " + " | ".join(cell_md(c, colonnes[j]) for j, c in enumerate(r)) + " |")
    return "\n".join(o)


def spec_md(spec):
    o = ["**%s**" % spec["titre"], ""]
    if spec.get("sous_titre"):
        o += ["*%s*" % spec["sous_titre"], ""]
    d, u = spec.get("decimales", 1), spec.get("unite", "")
    for v in spec["vues"]:
        if len(spec["vues"]) > 1:
            o += ["*Vue : %s*" % v["nom"], ""]
        if spec["type"] == "table":
            o.append(table_md(v["colonnes"], v["lignes"]))
        elif spec["type"] == "matrice":
            cols = [{"nom": v.get("coin", "")}] + [{"nom": c, "n": 1, "dec": d} for c in v["colonnes"]]
            o.append(table_md(cols, [[l] + v["valeurs"][i] for i, l in enumerate(v["lignes"])]))
            if v.get("infos"):
                o += ["", "Légende : " + " ; ".join("%s = %s" % (k, x) for k, x in v["infos"].items()) + "."]
        elif spec["type"] == "lignes":
            cols = [{"nom": v.get("axe_x", "")}] + [{"nom": s["nom"] + (" (%s)" % u if u else ""), "n": 1, "dec": d} for s in spec["series"]]
            o.append(table_md(cols, [[x] + [v["valeurs"][s["cle"]][i] for s in spec["series"]] for i, x in enumerate(v["x"])]))
        else:
            avec_ic = any(l.get("ic") for l in v["lignes"])
            cols = [{"nom": spec.get("colonne_lignes", "")}] + [{"nom": s["nom"] + (" (%s)" % u if u else ""), "n": 1, "dec": d} for s in spec["series"]]
            if avec_ic:
                cols += [{"nom": "± " + s["nom"], "n": 1, "dec": d} for s in spec["series"]]
            rows = []
            for l in v["lignes"]:
                r = [l["nom"]] + [l["v"].get(s["cle"]) for s in spec["series"]]
                if avec_ic:
                    r += [(l.get("ic") or {}).get(s["cle"]) for s in spec["series"]]
                rows.append(r)
            o.append(table_md(cols, rows))
        if v.get("refs"):
            o += ["", "Repères : " + " ; ".join("%s = %s %s" % (r["nom"], fr(r["v"], d if r["v"] % 1 else 0), u) for r in v["refs"]) + "."]
        o.append("")
    return "\n".join(o)


def md_final(src):
    out = []
    lignes, i = src.split("\n"), 0
    while i < len(lignes):
        l = lignes[i]
        m = re.match(r"^::g (\w+)::$", l.strip())
        if m:
            out.append(spec_md(G[m.group(1)]))
        elif l.strip() == "::tuiles::":
            out += ["| Indicateur | Valeur | Lecture |", "|---|---|---|"]
            i += 1
            while i < len(lignes) and lignes[i].startswith("- "):
                val, lib, ctx = (x.strip() for x in lignes[i][2:].split("|"))
                out.append("| %s | **%s** | %s |" % (lib, val, ctx))
                i += 1
            continue
        elif re.match(r"^#{2,4} ", l):
            out.append(re.sub(r" \{#[\w-]+\}$", "", l))
        elif l.startswith("> [!"):
            m = re.match(r"^> \[!(\w+)\]\s*(.*)$", l)
            out.append("> **%s%s**" % (ETIQ.get(m.group(1), m.group(1)), (" — " + m.group(2)) if m.group(2) else ""))
            out.append(">")
        else:
            out.append(l.replace("{chapo}", "").lstrip() if l.startswith("{chapo}") else l)
        i += 1
    return "\n".join(out)


# ------------------------------------------------------------------ construction
def remplacer(src, V):
    manquants = sorted(set(k for k in re.findall(r"\[\[([\w]+)\]\]", src) if k not in V))
    if manquants:
        raise SystemExit("Reperes inconnus dans le texte source : " + ", ".join(manquants))
    return re.sub(r"\[\[([\w]+)\]\]", lambda m: V[m.group(1)], src)


if __name__ == "__main__":
    construire_graphiques()
    V = construire_valeurs()
    with open(os.path.join(ICI, "rapport_source.md"), encoding="utf-8") as f:
        src = f.read()
    entete, _, corps = src.partition("\n---corps---\n")
    meta = dict(l.split(":", 1) for l in entete.strip().split("\n") if ":" in l)
    meta = {k.strip(): remplacer(v.strip(), V) for k, v in meta.items()}
    corps = remplacer(corps, V)
    utilises = set(re.findall(r"^::g (\w+)::$", corps, flags=re.M))
    inutiles = sorted(set(G) - utilises)
    if inutiles:
        print("Graphiques construits mais non places dans le texte : " + ", ".join(inutiles))
    with open(os.path.join(ICI, "gabarit.html"), encoding="utf-8") as f:
        gab = f.read()
    tete = ('<header class="tete"><div class="filet"></div><div class="sur">%s</div><h1>%s</h1><p>%s</p><div class="pastilles">%s</div></header>' % (
        en_ligne(meta["sur"]), en_ligne(meta["titre"]), en_ligne(meta["chapo"]),
        "".join('<span class="pastille">%s</span>' % en_ligne(x.strip()) for x in meta["pastilles"].split(";"))))
    donnees = json.dumps({"g": {k: G[k] for k in sorted(utilises)}}, ensure_ascii=False, separators=(",", ":")).replace("</", "<\\/")
    page = gab.replace("<!--CORPS-->", tete + "\n" + md_vers_html(corps)).replace("<!--PIED-->", en_ligne(meta["pied"])).replace("/*DONNEES*/", donnees)
    with open(os.path.join(RACINE, "Rapport-B1-ter.html"), "w", encoding="utf-8", newline="\n") as f:
        f.write(page)
    md = "# %s\n\n> %s\n\n%s\n\n%s\n\n---\n\n*%s*\n" % (meta["titre"], meta["sur"], meta["chapo"],
                                                      " · ".join(x.strip().replace("**", "") for x in meta["pastilles"].split(";")), meta["pied"])
    md = md.replace("\n\n---\n\n*", "\n\n" + md_final(corps) + "\n\n---\n\n*", 1)
    with open(os.path.join(RACINE, "RAPPORT_B1_ter.md"), "w", encoding="utf-8", newline="\n") as f:
        f.write(md)
    print("Rapport-B1-ter.html : %d Ko ; RAPPORT_B1_ter.md : %d Ko ; %d graphiques et tableaux ; %d reperes chiffres" % (
        len(page.encode("utf-8")) // 1024, len(md.encode("utf-8")) // 1024, len(utilises), len(V)))
