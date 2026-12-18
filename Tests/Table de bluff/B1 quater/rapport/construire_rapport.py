# -*- coding: utf-8 -*-
"""B1 quater - Construction du rapport (HTML autonome + Markdown) a partir des fichiers de resultats.

Usage, depuis la copie de travail :   python -I -B rapport/construire_rapport.py

Entrees : resultats/*.json, journaux/*.txt, rapport/rapport_source.md, rapport/gabarit.html
Sorties : Rapport-B1-quater.html (autonome, hors ligne, sans bibliotheque externe) et RAPPORT_B1_quater.md

Tous les chiffres du texte viennent des fichiers de resultats : le texte source ne contient que des reperes
[[nom]] remplaces ici. Un repere inconnu arrete la construction. Aucun calcul de simulation n'est fait ici."""
import json
import os
import re
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
RACINE = os.path.dirname(ICI)
sys.path.insert(0, ICI)
from outils_rapport import G, vue, lig, fr, ent, en_ligne, md_vers_html, md_final, remplacer  # noqa: E402

RES = os.path.join(RACINE, "resultats")
JOU = os.path.join(RACINE, "journaux")


def charge(nom):
    with open(os.path.join(RES, nom), encoding="utf-8") as f:
        return json.load(f)


EQ = charge("economie_qua.json")
FT = charge("franchise_taille_qua.json")
IN = charge("indicateurs_qua.json")
K67 = charge("k67_mesures.json")
RP = charge("reproduction_contre_verification.json")
BC = charge("bilan_controles.json")


def journal(nom):
    with open(os.path.join(JOU, nom), encoding="utf-8") as f:
        return f.read()


def tests(nom):
    lignes, section = [], ""
    for l in journal(nom).split("\n"):
        m = re.match(r"^-- (.*)$", l)
        if m:
            section = m.group(1)
            continue
        m = re.match(r"^(OK|ECHEC)(\s+)(.*?)(?: \| (.*))?$", l)
        if m:
            lignes.append({"ok": m.group(1) == "OK", "sous": len(m.group(2)) > 6, "nom": m.group(3).strip(), "detail": m.group(4) or "", "section": section})
    return lignes


def st(s, t):
    return {"s": s, "t": t}


NJ = {2: "2 joueurs", 3: "3 joueurs", 4: "4 joueurs"}
NJC = {2: "Duel", 3: "3 joueurs", 4: "4 joueurs"}
PROT = {"B": "Rythme seul (aucune protection contre les ententes)", "P1": "P1 · O4r étendu aux partages (protection actuelle)",
        "P6": "P6 · P1 + plafond strict de 6 500", "PV": "Variante · franchise de 3 000 + plafond de 6 500",
        "PS": "PS · variante + sous-plafonds des petites tables", "PT": "PT · réglage par taille de table",
        "P9": "Plafond de 6 500 seul (sans O4r)", "PF": "Franchise de 3 000 sans plafond",
        "PV2000": "Variante avec franchise de 2 000", "PV4000": "Variante avec franchise de 4 000"}
COURT = {"B": "Rythme seul", "P1": "P1", "P6": "P6", "PV": "Variante", "PT": "PT", "P9": "Plafond seul"}
HON = {  # cle : (libelle, famille)
    "debutants_duel": ("Deux débutants (duel)", "Débutants"),
    "debutants_table4": ("Quatre débutants ou occasionnels (4 joueurs)", "Débutants"),
    "amis_moyens": ("Deux amis de niveau moyen (duel)", "Amis réguliers"),
    "amis_egaux": ("Deux amis expérimentés de même niveau (duel)", "Amis réguliers"),
    "trois_habitues": ("Les 3 mêmes habitués, niveaux variés (3 joueurs)", "Amis réguliers"),
    "quatre_habitues": ("Les 4 mêmes habitués, niveaux variés (4 joueurs)", "Amis réguliers"),
    "amis_table4": ("Deux amis expérimentés et deux inconnus (4 joueurs)", "Amis réguliers"),
    "expert_debutant": ("Expérimenté contre un débutant (duel)", "Expérimenté dominant"),
    "adaptatif_debutant": ("Expert qui s'est adapté, contre un débutant (duel)", "Expérimenté dominant"),
    "expert_2debutants": ("Expérimenté contre 2 débutants (3 joueurs)", "Expérimenté dominant"),
    "adaptatif_2debutants": ("Expert adapté contre 2 débutants (3 joueurs)", "Expérimenté dominant"),
    "expert_3debutants": ("Expérimenté contre 3 débutants (4 joueurs)", "Expérimenté dominant"),
    "adaptatif_3debutants": ("Expert adapté contre 3 débutants (4 joueurs)", "Expérimenté dominant"),
    "adaptatif_hasard": ("Expert adapté contre un joueur qui clique au hasard (duel, cas extrême)", "Cas extrême"),
    "honnete_face_paire": ("Joueur honnête face à une paire de complices (3 joueurs)", "Face à des complices"),
}
ABUS = {"sens_unique": "Nourrissage à sens unique : le compte principal gagne tout",
        "victoires_egalites": "Alternance : une victoire du principal, une égalité avec un complice",
        "victoires_egalites_tous": "Alternance : une victoire du principal, une égalité générale",
        "partage_a_deux": "Égalité perpétuelle entre deux comptes, les autres perdent toujours",
        "partage_a_trois": "Égalité perpétuelle entre trois comptes, le quatrième perd toujours",
        "deux_principaux": "Deux comptes principaux gagnent à tour de rôle",
        "trois_principaux": "Trois comptes gagnent à tour de rôle, le quatrième perd toujours",
        "sous_seuil_80": "Nourrissage à 80 % : 4 parties sur 5 pour le principal",
        "sous_seuil_89": "Nourrissage juste sous 90 % : 8 parties sur 9 (manœuvre informée)",
        "rotation_equitable": "Entente « équitable » : chacun gagne à tour de rôle",
        "partage_tous": "Égalité perpétuelle entre tous les joueurs"}
PROFIL = {"H0": "clique au hasard", "H1": "débutant prudent", "H2": "joueur occasionnel", "H4": "joueur régulier", "H5": "expert de référence",
          "H5s": "expérimenté", "H6": "expert qui apprend entre les parties", "H6i": "expert attentif pendant la partie",
          "H6r": "expert attentif et réactif", "X6": "compte totalement inactif", "X1": "laisse expirer deux décisions",
          "H5s~lent0.1": "joueur lent (10 % d'actions expirées)", "H5s~instable0.1": "connexion instable (10 % d'actions manquées)",
          "P1": "dit toujours vrai, croit toujours", "P2": "dit toujours vrai, défie toujours", "pop": "population mélangée"}
VUES_H = [("h1", "typique", "1re heure, rythme typique"), ("h1", "rapide", "1re heure, rythme rapide"),
          ("h2", "typique", "2e heure, rythme typique"), ("h2", "rapide", "2e heure, rythme rapide")]


def hon(h, cle, rythme):
    return EQ["honnetes" if h == "h1" else "honnetes_2e_heure"]["%s|%s" % (cle, rythme)]


def brut(h, cle, rythme, c):
    x = hon(h, cle, rythme)
    return x[c]["brut"][x["suivi"]]


def verse(h, cle, rythme, c):
    x = hon(h, cle, rythme)
    return x[c]["verse"][x["suivi"]]


def perte(h, cle, rythme, c):
    b = brut(h, cle, rythme, "B")
    return max(0.0, 100.0 * (1.0 - brut(h, cle, rythme, c) / b)) if b else 0.0


def touche(h, cle, rythme, c):
    x = hon(h, cle, rythme)
    return 100.0 * x[c]["heures_touchees"][x["suivi"]]


def construire_graphiques():
    # ---------- controles automatiques
    objet = {"tests_k64": "K-64 : protections économiques de B1 ter (non-régression)", "tests_k65": "K-65 : finale et joueurs éliminés (non-régression, adaptée à K-67)",
             "tests_k66": "K-66 : récompenses, exclusions, forfaits, arrêts anticipés", "tests_k67": "K-67 : remplaçant, expirations, reconnexions (C12)",
             "tests_variante": "Variante économique : franchise, plafonds, pistes PS et PT"}
    lg = [[objet[k], s["controles"], s["reussis"], s["echecs"], st("bon", "tous réussis") if s["echecs"] == 0 and s["code"] == 0 else st("critique", "échec")]
          for k, s in BC["suites"].items()]
    t = BC["total"]
    lg.append(["Total", t["controles"], t["reussis"], t["echecs"], st("bon", "tous réussis") if t["echecs"] == 0 else st("critique", "échec")])
    G["controles"] = {"type": "table", "titre": "Contrôles automatiques rejoués sur l'état final du code", "triable": False,
                      "sous_titre": "Chaque contrôle rejoue un cas précis et compare le résultat à ce qui est attendu. Un seul échec arrête la suite avec un code d'erreur.",
                      "vues": [vue("", colonnes=[{"nom": "Suite de contrôles"}, {"nom": "Contrôles", "n": 1, "dec": 0}, {"nom": "Réussis", "n": 1, "dec": 0},
                                                 {"nom": "En échec", "n": 1, "dec": 0}, {"nom": "Lecture"}], lignes=lg)]}
    lg = []
    quoi = {"controle.py": "Les deux cas limites (exclusion et récompenses ; remplaçant silencieux)", "variante.py": "La variante « franchise de 3 000 »",
            "audit.py": "Duels, revanches et variantes exploratoires"}
    for k in ("controle.py", "variante.py", "audit.py"):
        r = RP[k]
        ok = r["identiques"] == r["lignes_contre_verification"] == r["lignes_ici"]
        lg.append([k, quoi[k], r["lignes_contre_verification"], r["identiques"],
                   st("bon", "sortie identique") if ok else st("alerte", "%d ligne(s) différente(s)" % (r["lignes_contre_verification"] - r["identiques"]))])
    G["repro"] = {"type": "table", "titre": "Les trois scripts de la contre-vérification, rejoués sans changement sur les modules de B1 ter inchangés", "triable": False,
                  "sous_titre": "Comparaison ligne à ligne avec les journaux fournis (Linux, Python 3.12 chez le contre-vérificateur ; Windows, Python %s ici)." % BC["python"],
                  "vues": [vue("", colonnes=[{"nom": "Script"}, {"nom": "Ce qu'il mesure"}, {"nom": "Lignes de son journal", "n": 1, "dec": 0},
                                             {"nom": "Lignes identiques ici", "n": 1, "dec": 0}, {"nom": "Lecture"}], lignes=lg)]}

    # ---------- K-66 : une heure a une table avec un joueur inactif ou lent
    lg = []
    for x in EQ["incidents_avant_apres"]:
        a, b = x["avant"], x["apres"]
        for i, nom in enumerate(x["noms"]):
            lg.append([re.sub(r" \(X6\)", "", x["libelle"]).replace("experimente", "expérimenté").replace("expirees", "expirées"),
                       "%s (%s)" % (PROFIL.get(nom, nom), nom.split("~")[0]), a["brut"][i], b["brut"][i], a["xp"][i], b["xp"][i]])
    G["k66_heure"] = {"type": "table", "titre": "K-66, effet sur une heure de jeu : tables où un joueur est inactif ou lent", "triable": False,
                      "sous_titre": "Mêmes parties (mêmes graines), protection P1, rythme typique. « Avant » : modules de B1 ter inchangés. « Après » : copie corrigée. "
                                    "Un compte inactif ne reçoit plus rien ; il ne fait plus monter le palier de récompense des autres.",
                      "vues": [vue("", colonnes=[{"nom": "Table"}, {"nom": "Joueur"}, {"nom": "Crédits bruts par heure, avant", "n": 1, "dec": 0},
                                                 {"nom": "Crédits bruts par heure, après", "n": 1, "dec": 0}, {"nom": "XP par heure, avant", "n": 1, "dec": 0},
                                                 {"nom": "XP par heure, après", "n": 1, "dec": 0}], lignes=lg)]}

    # ---------- K-67 : cout pour les joueurs lents ; couche C12
    lg = []
    for n in ("3", "4"):
        x = K67["mesures"]["lents"][n]
        lg.append(["%s joueurs" % n, x["parties"], 100.0 * x["regle_appliquee"] / x["parties"], 100.0 * x["exclus_avant"] / x["sieges_lents"],
                   100.0 * x["exclus_apres"] / x["sieges_lents"]])
    G["k67_cout"] = {"type": "table", "titre": "K-67 : ce que la règle coûte à des joueurs lents assis avec un joueur à la connexion instable", "triable": False,
                     "sous_titre": "Joueurs lents : 10 % d'actions expirées. Joueur instable : 20 % d'actions manquées pour déconnexion reconnue. "
                                   "« Avant » : l'expiration d'un remplaçant n'était pas comptée.",
                     "vues": [vue("", colonnes=[{"nom": "Table"}, {"nom": "Parties", "n": 1, "dec": 0}, {"nom": "Parties où la règle s'applique (%)", "n": 1, "dec": 1},
                                                {"nom": "Joueurs lents exclus, avant (%)", "n": 1, "dec": 2}, {"nom": "Joueurs lents exclus, après (%)", "n": 1, "dec": 2}],
                                  lignes=lg)]}

    # ---------- indicateurs : progression a profil constant
    vs = []
    for n in (2, 3, 4):
        ls = []
        for prof in ("H6", "H6r", "H6i"):
            for adv in ("H1", "H0", "H5s", "pop"):
                x = next(y for y in IN["profil_constant"] if y["profil"] == prof and y["n"] == n and y["adversaire"] == adv)
                ls.append(lig("%s contre %s" % (prof, "la population mélangée" if adv == "pop" else "%s (%s)" % (adv, PROFIL[adv])),
                              {"p1": round(100 * x["partie1"], 1), "p610": round(100 * x["parties_6_10"], 1)},
                              {"p1": round(100 * x["ic1"], 1), "p610": round(100 * x["ic_6_10"], 1)},
                              info="%s : %s. Séries de 10 revanches contre les mêmes adversaires ; %s séries." % (prof, PROFIL[prof], ent(x["N"]))))
        vs.append(vue(NJ[n], ls, max=100))
    G["progression"] = {"type": "points", "titre": "Progression à profil constant : le même joueur, de sa première partie à ses parties 6 à 10",
                        "sous_titre": "Part moyenne de victoire (une première place partagée compte pour une fraction, un score nul pour 1/n). "
                                      "Valeurs de B1 ter relues, sans nouvelle simulation. Le trait horizontal relie les deux mesures d'un même profil.",
                        "unite": "%", "decimales": 1, "colonne_lignes": "Profil suivi et adversaires",
                        "series": [{"cle": "p1", "nom": "Première partie"}, {"cle": "p610", "nom": "Parties 6 à 10"}], "vues": vs}

    # ---------- indicateurs : decomposition
    cols = [{"nom": "Situation"}, {"nom": "Parties observées"}, {"nom": "Part moyenne historique (%)", "n": 1, "dec": 1}, {"nom": "± (95 %)", "n": 1, "dec": 1},
            {"nom": "Victoires individuelles (%)", "n": 1, "dec": 1}, {"nom": "Premières places partagées (%)", "n": 1, "dec": 1},
            {"nom": "Scores nuls (%)", "n": 1, "dec": 1}, {"nom": "Défaites (%)", "n": 1, "dec": 1}, {"nom": "Exclusions (%)", "n": 1, "dec": 1},
            {"nom": "Forfaits : victoire par forfait (%)", "n": 1, "dec": 1}]

    def acc_lib(s):
        for a, b in (("reference", "référence"), ("memoire", "mémoire"), ("apprend entre", "apprend entre"), ("observe aussi", "observe aussi"),
                     ("totalement inactif", "totalement inactif"), ("decisions", "décisions"), ("expirees", "expirées"), ("manquees", "manquées"),
                     ("toujours defier", "toujours défier"), ("sans memoire", "sans mémoire")):
            s = s.replace(a, b)
        return s
    lg = []
    for x in IN["series"]:
        for bloc, nomb in (("partie 1", "première partie"), ("parties 6 a 10", "parties 6 à 10")):
            b = x["blocs"][bloc]
            lg.append([acc_lib(x["libelle"]), nomb, 100 * b["part"], 100 * b["ic95"], 100 * b["victoire"], 100 * b["partage"], 100 * b["nul"],
                       100 * b["defaite"], 100 * b["exclusion"], 100 * b["forfait"]])
    G["ind_series"] = {"type": "table", "titre": "Indicateurs détaillés : séries de 10 revanches (joueur suivi)",
                       "sous_titre": "Mêmes parties que B1 ter, rejouées avec les mêmes graines ; la « part moyenne » recalculée est identique à la valeur stockée "
                                     "(écart maximal : %.0e). Les six colonnes de droite décrivent ce qui s'est réellement passé." % max(x["ecart_max"] for x in IN["series"]),
                       "vues": [vue("", colonnes=cols, lignes=lg)]}
    cols2 = [{"nom": "Situation"}, {"nom": "Joueur"}] + cols[2:] + [{"nom": "Resté seul, sans victoire (%)", "n": 1, "dec": 1}]
    lg = []
    for x in IN["parties"]:
        ordre = [x["focal"]] + [p for p in x["profils"] if p != x["focal"]]
        for p in ordre:
            b = x["profils"][p]
            lg.append([acc_lib(x["libelle"]), "%s · %s" % (p.split("~")[0] if "~" in p else p, PROFIL.get(p, p)), 100 * b["part"], 100 * b["ic95"], 100 * b["victoire"],
                       100 * b["partage"], 100 * b["nul"], 100 * b["defaite"], 100 * b["exclusion"], 100 * b["forfait"], 100 * b["neutre"]])
    G["ind_parties"] = {"type": "table", "titre": "Indicateurs détaillés : parties isolées, dont joueurs inactifs, lents ou instables",
                        "sous_titre": "Un compte totalement inactif garde une « part moyenne » non nulle dans l'ancien indicateur alors qu'il ne gagne jamais : "
                                      "il est exclu dans 100 % des parties. Son adversaire n'obtient pas de victoire pour autant. "
                                      "Quand plusieurs sièges ont le même profil, la ligne donne leur moyenne : l'intervalle (±) est alors très étroit par construction.",
                        "vues": [vue("", colonnes=cols2, lignes=lg)]}

    # ---------- economie : joueurs honnetes
    vs = []
    for h, ry, nomv in VUES_H:
        ls = []
        for cle, (lib, fam) in HON.items():
            if cle == "adaptatif_hasard":
                continue        # hors echelle : tableau eco_extreme
            ls.append(lig(lib, {c.lower(): round(perte(h, cle, ry, c), 1) for c in ("P1", "P6", "PV", "PT")},
                          info="Sans protection contre les ententes : %s Crédits bruts. P1 : %s ; P6 : %s ; variante : %s ; PT : %s. Heures où une récompense est réduite : "
                               "P6 %s %%, variante %s %%, PT %s %%." % (ent(brut(h, cle, ry, "B")), ent(brut(h, cle, ry, "P1")), ent(brut(h, cle, ry, "P6")),
                                                                      ent(brut(h, cle, ry, "PV")), ent(brut(h, cle, ry, "PT")), fr(touche(h, cle, ry, "P6"), 0),
                                                                      fr(touche(h, cle, ry, "PV"), 0), fr(touche(h, cle, ry, "PT"), 0))))
        haut = max(max(l["v"].values()) for l in ls)
        vs.append(vue(nomv, ls, max=max(30, 10 * int(-(-haut // 10)))))
    # cas extreme, a part : il ecraserait l'echelle du graphique
    lg = []
    for h, ry, nomv in VUES_H:
        x = hon(h, "adaptatif_hasard", ry)

        def pc(c):
            return ("%s %%" % fr(perte(h, "adaptatif_hasard", ry, c), 1)) if c in x else "—"
        lg.append([nomv, brut(h, "adaptatif_hasard", ry, "B")] + [pc(c) for c in ("P1", "P6", "PV2000", "PV", "PV4000", "P9")] +
                  [brut(h, "adaptatif_hasard", ry, "PV")])
    G["eco_extreme"] = {"type": "table", "titre": "Le cas extrême : expert adapté contre un joueur qui clique au hasard, en duel", "triable": False,
                        "sous_titre": "Perte de Crédits bruts du joueur honnête, en % de ce qu'il gagnerait avec la seule protection contre les parties trop rapides. "
                                      "Les franchises de 2 000 et de 4 000 ne sont mesurées qu'en première heure (sensibilité). "
                                      "« — » : non mesuré.",
                        "vues": [vue("", colonnes=[{"nom": "Vue"}, {"nom": "Rythme seul : Crédits bruts", "n": 1, "dec": 0}, {"nom": "P1 (actuelle)", "n": 1},
                                                   {"nom": "P6 (plafond strict)", "n": 1}, {"nom": "Franchise 2 000", "n": 1}, {"nom": "Variante (3 000)", "n": 1},
                                                   {"nom": "Franchise 4 000", "n": 1}, {"nom": "Plafond seul", "n": 1},
                                                   {"nom": "Variante : Crédits bruts", "n": 1, "dec": 0}], lignes=lg)]}
    G["eco_honnetes"] = {"type": "points", "titre": "Ce que chaque protection retire à un joueur honnête",
                         "sous_titre": "Perte de Crédits bruts du compte suivi, en %% de ce qu'il gagnerait avec la seule protection contre les parties trop rapides. "
                                       "0 = aucune perte. Quand deux protections donnent le même résultat, leurs points se superposent (P1 et P6 au rythme typique ; variante et PT en duel) : "
                                       "le tableau donne chaque valeur. Le cas extrême est hors échelle : il est dans le tableau suivant. %s parties simulées par situation, %s heures simulées par point." % (ent(EQ["_N"]), ent(EQ["_H"])),
                         "unite": "% de perte", "decimales": 1, "colonne_lignes": "Situation",
                         "series": [{"cle": "p1", "nom": "P1 (actuelle)"}, {"cle": "p6", "nom": "P6 (plafond strict)"}, {"cle": "pv", "nom": "Variante (franchise)"},
                                    {"cle": "pt", "nom": "PT (par taille de table)"}], "vues": vs}
    vs = []
    for h, ry, nomv in VUES_H:
        lg = []
        for cle, (lib, fam) in HON.items():
            r = [lib, fam]
            for c in ("B", "P1", "P6", "PV", "PT"):
                r += [brut(h, cle, ry, c), verse(h, cle, ry, c)]
            lg.append(r)
        cols = [{"nom": "Situation"}, {"nom": "Famille"}]
        for c in ("B", "P1", "P6", "PV", "PT"):
            cols += [{"nom": "%s : bruts" % COURT[c], "n": 1, "dec": 0}, {"nom": "%s : versés" % COURT[c], "n": 1, "dec": 0}]
        vs.append(vue(nomv, colonnes=cols, lignes=lg))
    G["eco_table"] = {"type": "table", "titre": "Crédits bruts et Crédits réellement versés par heure, compte suivi",
                      "sous_titre": "« Versés » : après l'Économie V2, appliquée telle quelle (au-delà de 6 000 bruts dans l'heure, la tranche suivante est versée à 50 %). "
                                    "Sous 6 000 bruts, versé = brut.", "vues": vs}
    vs = []
    for ry in ("typique", "rapide"):
        lg = []
        for cle, (lib, fam) in HON.items():
            x = hon("h1", cle, ry)
            s = x["suivi"]
            lg.append([lib] + [touche("h1", cle, ry, c) for c in ("P1", "P6", "PV", "PT")] + [x["B"]["partages"][s]] +
                      [100.0 * x[c]["partages_reduits"][s] / x[c]["partages"][s] if x[c]["partages"][s] else 0.0 for c in ("P1", "P6", "PV", "PT")])
        vs.append(vue("1re heure, rythme %s" % ry, colonnes=[{"nom": "Situation"}] + [{"nom": "Heures touchées, %s (%%)" % COURT[c], "n": 1, "dec": 1} for c in ("P1", "P6", "PV", "PT")] +
                      [{"nom": "Récompenses partagées par heure", "n": 1, "dec": 1}] +
                      [{"nom": "Partages réduits, %s (%%)" % COURT[c], "n": 1, "dec": 1} for c in ("P1", "P6", "PV", "PT")], lignes=lg))
    G["eco_fp"] = {"type": "table", "titre": "Faux positifs : heures de joueurs honnêtes touchées, et égalités légitimes réduites",
                   "sous_titre": "« Heure touchée » : heure pendant laquelle au moins une récompense du compte suivi a été réduite (par O4r ou par un plafond). "
                                 "« Partages réduits » : part des récompenses partagées légitimes qui ont été réduites.", "vues": vs}

    # ---------- economie : par niveau
    vs = []
    for ry in ("typique", "rapide"):
        lg = []
        for x in EQ["niveaux"]:
            if x["rythme"] != ry:
                continue
            lg.append(["%s (%s)" % (x["niveau"].replace("Debutant", "Débutant").replace("regulier", "régulier").replace("experimente", "expérimenté")
                                    .replace("apres", "après").replace("memes", "mêmes"), x["profil"]), NJC[x["n"]]] +
                      [x[c]["brut"] for c in ("B", "P1", "P6", "PV", "PT")] + [x["PV"]["verse"]] + [100 * x[c]["heures_touchees"] for c in ("P6", "PV", "PT")])
        vs.append(vue("Rythme %s" % ry, colonnes=[{"nom": "Niveau du compte suivi"}, {"nom": "Table"}] +
                      [{"nom": "%s : bruts" % COURT[c], "n": 1, "dec": 0} for c in ("B", "P1", "P6", "PV", "PT")] + [{"nom": "Variante : versés", "n": 1, "dec": 0}] +
                      [{"nom": "Heures touchées, %s (%%)" % COURT[c], "n": 1, "dec": 1} for c in ("P6", "PV", "PT")], lignes=lg))
    G["eco_niveaux"] = {"type": "table", "titre": "Par niveau de joueur : Crédits bruts par heure face à une population mélangée (1re heure)",
                        "sous_titre": "Tables de B1 ter (ter_4_economie.py) rejouées avec les mêmes graines : les colonnes Rythme seul, P1 et P6 sont identiques aux valeurs stockées.",
                        "vues": vs}

    # ---------- economie : complices
    vs = []
    for n in (2, 3, 4):
        ls = []
        for cle, lib in ABUS.items():
            k = "%d|%s|seuil" % (n, cle)
            if k not in EQ["abus"]:
                continue
            x = EQ["abus"][k]
            ls.append(lig(lib, {c.lower(): max(x[c]["brut"]) for c in ("P1", "P6", "PV", "PT")},
                          info="Sans protection contre les ententes : %s bruts pour le compte le mieux payé. Total du groupe : P1 %s ; P6 %s ; variante %s ; PT %s. "
                               "Versés au compte le mieux payé avec la variante : %s." % (ent(max(x["B"]["brut"])), ent(sum(x["P1"]["brut"])), ent(sum(x["P6"]["brut"])),
                                                                                         ent(sum(x["PV"]["brut"])), ent(sum(x["PT"]["brut"])), ent(max(x["PV"]["verse"])))))
        vs.append(vue(NJ[n], ls, [{"v": 6500, "nom": "Cible du protocole (Crédits bruts)"}, {"v": round(1.25 * EQ["reference_125"][str(n)]), "nom": "1,25 × le rendement légitime de référence"}]))
    G["eco_abus"] = {"type": "barres", "titre": "Comptes complices : ce que rapporte chaque manœuvre au compte le mieux payé",
                     "sous_titre": "Crédits bruts en une heure, parties jouées au rythme le plus rapide non pénalisé. Les manœuvres « naïves » sont en haut ; "
                                   "les manœuvres informées (juste sous le seuil de détection) en bas.",
                     "unite": "Crédits", "decimales": 0, "colonne_lignes": "Manœuvre",
                     "series": [{"cle": "p1", "nom": "P1 (actuelle)"}, {"cle": "p6", "nom": "P6 (plafond strict)"}, {"cle": "pv", "nom": "Variante (franchise)"},
                                {"cle": "pt", "nom": "PT (par taille de table)"}], "vues": vs}
    lg = []
    for n in (2, 3, 4):
        for c in ("B", "P1", "P6", "PV", "PT", "P9"):
            a = EQ["adaptatif"]["%d|%s" % (n, c)]
            r = a["heure1"]["rapport_125"]
            i = a["heure1"]["brut"].index(max(a["heure1"]["brut"]))
            lg.append([NJC[n], PROT[c], a["heure1"]["brut_max"], a["heure1"]["verse"][i], a["etabli"]["brut_max"], r,
                       st("bon", "≤ 1,25 : respecté") if r <= 1.25 + 1e-9 else st("critique", "> 1,25 : non respecté"),
                       st("bon", "≤ 6 500") if a["heure1"]["brut_max"] <= 6500 else st("critique", "> 6 500"), a["groupe_heure1"]["total"]])
    G["eco_adaptatif"] = {"type": "table", "titre": "Groupe complice qui choisit sa meilleure manœuvre contre chaque protection", "triable": False,
                          "sous_titre": "%s à %s manœuvres essayées par cas (grille de B1 ter, inchangée). Référence du rapport : rendement d'un expérimenté au rythme rapide dans B1 ter "
                                        "(%s en duel, %s à trois, %s à quatre Crédits bruts par heure), inchangée." % (
                                            ent(EQ["adaptatif"]["2|P1"]["strategies"]), ent(EQ["adaptatif"]["4|P1"]["strategies"]),
                                            ent(EQ["reference_125"]["2"]), ent(EQ["reference_125"]["3"]), ent(EQ["reference_125"]["4"])),
                          "vues": [vue("", colonnes=[{"nom": "Table"}, {"nom": "Protection"}, {"nom": "Compte le mieux payé : bruts, 1re heure", "n": 1, "dec": 0},
                                                     {"nom": "Versés", "n": 1, "dec": 0}, {"nom": "Bruts, 2e heure", "n": 1, "dec": 0},
                                                     {"nom": "Rapport à la référence (×)", "n": 1, "dec": 2}, {"nom": "Critère du rapport"}, {"nom": "Critère des 6 500"},
                                                     {"nom": "Total du groupe : bruts", "n": 1, "dec": 0}], lignes=lg)]}
    vs = []
    for mem, nomv in (("profil", "Compteurs gardés avec le joueur (dans son profil)"), ("serveur", "Compteurs perdus en changeant de serveur")):
        lg = []
        for n in (2, 3, 4):
            for cas, nomc in (("aucun deplacement", "Reste à la même table"), ("changement de serveur toutes les 5 parties (60 s perdues)", "Change de serveur toutes les 5 parties"),
                              ("nouveaux comptes complices toutes les 5 parties (60 s perdues)", "Nouveaux comptes nourriciers toutes les 5 parties")):
                lg.append([NJC[n], nomc] + [EQ["deplacements_complices"]["%d|%s|%s|%s" % (n, cas, c, mem)]["brut0"] for c in ("P1", "P6", "PV", "PT")])
        vs.append(vue(nomv, colonnes=[{"nom": "Table"}, {"nom": "Manœuvre (nourrissage à sens unique)"}] + [{"nom": "%s : bruts du compte principal" % COURT[c], "n": 1, "dec": 0}
                                                                                                     for c in ("P1", "P6", "PV", "PT")], lignes=lg))
    G["eco_dep"] = {"type": "table", "titre": "Changements de table, de serveur et de comptes par un groupe complice", "triable": False,
                    "sous_titre": "Crédits bruts du compte principal en une heure. Chaque déplacement coûte 60 secondes. "
                                  "Le plafond ne tient que si le compteur horaire suit le joueur d'un serveur à l'autre.", "vues": vs}
    lg = []
    for k, x in EQ["honnetes_deplacements"].items():
        cle, ry = k.split("|")
        lg.append([HON[cle][0], ry] + [x["reste|" + c]["brut"] for c in ("B", "P6", "PV", "PT")] + [x["change|" + c]["brut"] for c in ("B", "P6", "PV", "PT")])
    G["eco_change"] = {"type": "table", "titre": "Joueur honnête dominant : rester à la même table ou changer d'adversaires toutes les 3 parties",
                       "sous_titre": "Crédits bruts par heure. Changer d'adversaires coûte 60 secondes à chaque fois et remet à zéro la réduction pour domination répétée, "
                                     "mais pas le plafond. À profil d'adversaire égal.",
                       "vues": [vue("", colonnes=[{"nom": "Situation"}, {"nom": "Rythme"}] + [{"nom": "Reste : %s" % COURT[c], "n": 1, "dec": 0} for c in ("B", "P6", "PV", "PT")] +
                                    [{"nom": "Change : %s" % COURT[c], "n": 1, "dec": 0} for c in ("B", "P6", "PV", "PT")], lignes=lg)]}

    # ---------- franchise selon la taille de table
    nivs = FT["niveaux_franchise"]
    nomf = {"P6 (franchise 0)": "P6 (franchise 0)", "franchise 2000": "Franchise 2 000", "franchise 3000": "Franchise 3 000 (variante)",
            "franchise 4000": "Franchise 4 000", "franchise 5000": "Franchise 5 000", "plafond seul": "Plafond seul (sans O4r)"}
    vs = []
    for n in (2, 3, 4):
        lg = []
        for cle, (lib, fam) in HON.items():
            if cle not in FT["honnetes"] or hon("h1", cle, "typique")["n"] != n:
                continue
            for k, nomk in (("h1|typique", "perte en 1re heure, rythme typique"), ("h2|typique", "perte en 2e heure, rythme typique"),
                            ("h1|rapide", "perte en 1re heure, rythme rapide")):
                lg.append(["Honnête — %s : %s" % (lib, nomk)] + [fr(max(0.0, -FT["honnetes"][cle][f][k]["ecart_pct"]), 1) + " %" for f in nivs])
        for cle, lib in ABUS.items():
            if "%d|%s" % (n, cle) in FT["abus"]:
                lg.append(["Complices — %s : compte le mieux payé" % lib] + [ent(FT["abus"]["%d|%s" % (n, cle)][f]["max"]) + " Crédits" for f in nivs])
        vs.append(vue(NJ[n], colonnes=[{"nom": "Mesure"}] + [{"nom": nomf[f], "n": 1} for f in nivs], lignes=lg))
    G["franchise"] = {"type": "table", "titre": "Sensibilité : niveau de la franchise selon la taille de la table", "triable": False,
                      "sous_titre": "Plafond de 6 500 dans toutes les colonnes. De gauche à droite, la protection contre la domination répétée (O4r) intervient de plus en plus tard. "
                                    "Lignes « Honnête » : perte en % (plus petit = mieux). Lignes « Complices » : Crédits bruts (plus petit = mieux).", "vues": vs}

    # ---------- annexes : details des controles
    for cle, fichier, titre in (("t_k66", "log_tests_k66.txt", "Les contrôles K-66 : récompenses, exclusions, forfaits"),
                                ("t_k67", "log_tests_k67.txt", "Les contrôles K-67 : remplaçant, expirations, reconnexions"),
                                ("t_var", "log_tests_variante.txt", "Les contrôles de la variante économique")):
        lg = [[st("bon", "réussi") if t["ok"] else st("critique", "ÉCHEC"), ("↳ " if t["sous"] else "") + t["nom"], t["detail"] or "—"] for t in tests(fichier)]
        G[cle] = {"type": "table", "titre": titre, "triable": False,
                  "sous_titre": "Sorties brutes du script (libellés sans accents). « Avant » : modules de B1 ter inchangés ; « après » : copie corrigée.",
                  "vues": [vue("", colonnes=[{"nom": "Résultat"}, {"nom": "Contrôle"}, {"nom": "Détail observé"}], lignes=lg)]}


def construire_valeurs():
    V = {"python": BC["python"]}
    t = BC["total"]
    V["ctl_n"], V["ctl_ok"], V["ctl_ko"] = ent(t["controles"]), ent(t["reussis"]), ent(t["echecs"])
    for k, s in BC["suites"].items():
        V["n_" + k.replace("tests_", "")] = ent(s["controles"])
    V["duree_tout"] = ent(BC["duree_s"] / 60.0)
    V["duree_tout_s"] = ent(BC["duree_s"])
    c = EQ["controle_identite_B1ter"]
    V["ident_ok"], V["ident_ko"], V["ident_n"] = ent(c["identiques"]), ent(c["differents"]), ent(c["identiques"] + c["differents"])
    V["N"], V["H"] = ent(EQ["_N"]), ent(EQ["_H"])
    for n in (2, 3, 4):
        V["ref_%d" % n] = ent(EQ["reference_125"][str(n)])
        V["sous_%d" % n] = ent(EQ["sous_plafonds_PS"][str(n)])
        for c in ("B", "P1", "P6", "PV", "PT", "P9"):
            a = EQ["adaptatif"]["%d|%s" % (n, c)]
            V["ad_%d_%s" % (n, c)] = ent(a["heure1"]["brut_max"])
            V["adr_%d_%s" % (n, c)] = fr(a["heure1"]["rapport_125"], 2)
            V["adg_%d_%s" % (n, c)] = ent(a["groupe_heure1"]["total"])
        for cle in ABUS:
            k = "%d|%s|seuil" % (n, cle)
            if k in EQ["abus"]:
                for c in ("B", "P1", "P6", "PV", "PT", "P9"):
                    V["ab_%d_%s_%s" % (n, cle, c)] = ent(max(EQ["abus"][k][c]["brut"]))
                    V["abg_%d_%s_%s" % (n, cle, c)] = ent(sum(EQ["abus"][k][c]["brut"]))
        for cas, court in (("changement de serveur toutes les 5 parties (60 s perdues)", "serveur"), ("nouveaux comptes complices toutes les 5 parties (60 s perdues)", "comptes")):
            for c in ("P1", "P6", "PV", "PT"):
                for mem in ("profil", "serveur"):
                    V["dep_%d_%s_%s_%s" % (n, court, c, mem)] = ent(EQ["deplacements_complices"]["%d|%s|%s|%s" % (n, cas, c, mem)]["brut0"])
    for h, ry, _ in VUES_H:
        r = ry[:3]
        for cle in HON:
            for c in ("B", "P1", "P6", "PV", "PS", "PT", "P9"):
                if c in hon(h, cle, ry):
                    V["b_%s_%s_%s_%s" % (h, r, cle, c)] = ent(brut(h, cle, ry, c))
                    V["v_%s_%s_%s_%s" % (h, r, cle, c)] = ent(verse(h, cle, ry, c))
                    V["p_%s_%s_%s_%s" % (h, r, cle, c)] = fr(perte(h, cle, ry, c), 1)
                    V["t_%s_%s_%s_%s" % (h, r, cle, c)] = fr(touche(h, cle, ry, c), 0)
                    vb = verse(h, cle, ry, "B")   # perte en Credits reellement verses (apres l'Economie V2, inchangee)
                    V["pv_%s_%s_%s_%s" % (h, r, cle, c)] = fr(max(0.0, 100.0 * (1.0 - verse(h, cle, ry, c) / vb)) if vb else 0.0, 1)
                    x = hon(h, cle, ry)
                    if "partages_reduits" in x[c]:   # part des recompenses partagees legitimes qui ont ete reduites
                        s = x["suivi"]
                        V["pr_%s_%s_%s_%s" % (h, r, cle, c)] = fr(100.0 * x[c]["partages_reduits"][s] / x[c]["partages"][s] if x[c]["partages"][s] else 0.0, 1)
    for k, x in EQ["honnetes_deplacements"].items():   # joueur honnete dominant : rester ou changer d'adversaires
        cle, ry = k.split("|")
        for c in ("B", "P1", "P6", "PV", "PT"):
            V["chg_%s_%s_reste_%s" % (cle, ry[:3], c)] = ent(x["reste|" + c]["brut"])
            V["chg_%s_%s_change_%s" % (cle, ry[:3], c)] = ent(x["change|" + c]["brut"])
    for c in ("PV2000", "PV4000"):
        x = EQ["synthese"]["cas_extreme_typique_h1"][c]
        V["p_ext_" + c] = fr(-x["ecart_pct"], 1)
    s = EQ["synthese"]["cout_honnetes_h1"]
    for c in ("P1", "P6", "PV", "PT", "P9"):
        V["med_" + c] = fr(-s[c]["mediane"], 1)
        V["nb5_" + c] = ent(len(s[c]["scenarios_au_dela_de_5pct"]))
        V["pire_" + c] = fr(-s[c]["pire"][0], 1)
    V["nb_cas"] = ent(2 * len(HON))
    # franchise selon la taille
    for n in (2, 3, 4):
        for f, court in (("P6 (franchise 0)", "f0"), ("franchise 3000", "f3"), ("franchise 5000", "f5"), ("plafond seul", "fs")):
            V["ftm_%d_%s" % (n, court)] = fr(-FT["moyenne_%dj" % n][f][0], 1)
            V["ftm2_%d_%s" % (n, court)] = fr(-FT["moyenne_%dj" % n][f][2], 1)
    # K-66 / K-67 : chiffres des journaux
    j66 = journal("log_tests_k66.txt")
    m = re.search(r"invariants de cloture sur (\d+) parties.*?\| (\d+) violation\(s\) ; (\d+) parties avec incident", j66)
    V["inv_n"], V["inv_viol"], V["inv_inc"] = ent(int(m.group(1))), m.group(2), ent(int(m.group(3)))
    m = re.search(r"(\d+) parties ou un exclu aurait recu l'XP de participation ; (\d+) arrets anticipes", j66)
    V["inv_xp"], V["inv_arret"] = ent(int(m.group(1))), ent(int(m.group(2)))
    m = re.search(r"(\d+) parties rejouees ; (\d+) avec incident", j66)
    V["hon_rejouees"], V["hon_incidents"] = ent(int(m.group(1))), m.group(2)
    m = re.search(r"regle K-67.*?\| (\d+) parties ; regle appliquee dans (\d+) ; (\d+) issue\(s\) ou historique\(s\) change\(s\) ; (\d+) difference\(s\) d'une autre nature",
                  journal("log_tests_k65.txt"))
    V["k65_n"], V["k65_app"], V["k65_chg"], V["k65_autre"] = ent(int(m.group(1))), ent(int(m.group(2))), ent(int(m.group(3))), m.group(4)
    # sorties de controle.py (contre-verification) : Credits et XP par siege, expirations
    def cas_controle(lignes):
        d = {}
        for l in lignes:
            m = re.match(r"^Donne (\d) .* \[([\d., ]+)\] \[([\d., ]+)\]$", l)
            if m:
                d["donne" + m.group(1)] = ([float(x) for x in m.group(2).split(",")], [float(x) for x in m.group(3).split(",")])
            m = re.search(r"expirations par siege \[([\d, ]+)\] decisions expirees (\d+)", l)
            if m:
                d["expirations"] = ([int(x) for x in m.group(1).split(",")], int(m.group(2)))
        return d
    av = cas_controle(journal("repro_controle_sur_B1ter.txt").strip().split("\n"))
    ap = cas_controle(RP["controle.py sur la copie corrigee"]["sortie"])
    for nom, d in (("avant", av), ("apres", ap)):
        V["cv_xp_exclu_" + nom] = ent(d["donne0"][1][0])
        V["cv_cr_adv_" + nom] = ent(d["donne0"][0][1])
        V["cv_xp_adv_" + nom] = ent(d["donne0"][1][1])
        V["cv_xp_exclu_nul_" + nom] = ent(d["donne1"][1][0])
        V["cv_xp_adv_nul_" + nom] = ent(d["donne1"][1][1])
        V["cv_exp_" + nom] = ent(d["expirations"][0][2])
        V["cv_dec_exp_" + nom] = ent(d["expirations"][1])
    ident = EQ["controle_identite_B1ter"]
    V["k69_ecart"] = fr(100.0 * ident["ecart_relatif_max_credits"], 2)
    V["k69_exemple_calcule"], V["k69_exemple_stocke"] = ent(ident["exemple_credits"]["calcule"]), ent(ident["exemple_credits"]["stocke"])
    V["k69_exemple2_calcule"], V["k69_exemple2_stocke"] = ent(ident["exemple_credits_2e_heure"]["calcule"]), ent(ident["exemple_credits_2e_heure"]["stocke"])
    a = K67["mesures"]["absences_finales"]
    V["fin_n"], V["fin_manq"] = ent(a["finales"]), ent(a["avec_action_manquee"])
    V["fin_vs"], V["fin_vs_pct"] = ent(a["victoire_seule_ayant_manque"]), fr(100.0 * a["victoire_seule_ayant_manque"] / a["avec_action_manquee"], 1)
    V["fin_vsa"], V["fin_vsa_pct"] = ent(a["victoire_seule_derniere_absence"]), fr(100.0 * a["victoire_seule_derniere_absence"] / a["avec_action_manquee"], 1)
    r = K67["mesures"]["reseau"]
    for k in r:
        V["res_" + k] = ent(r[k])
    for n in ("3", "4"):
        x = K67["mesures"]["lents"][n]
        V["k67_app_" + n] = fr(100.0 * x["regle_appliquee"] / x["parties"], 1)
        V["k67_av_" + n] = fr(100.0 * x["exclus_avant"] / x["sieges_lents"], 2)
        V["k67_ap_" + n] = fr(100.0 * x["exclus_apres"] / x["sieges_lents"], 2)
    # indicateurs
    def bloc(fichier, b):
        return next(x for x in IN["series"] if x["fichier"] == fichier)["blocs"][b]
    for prof, f in (("h6", "r_ser_H6_2_H1"), ("h6r", "r_ser_H6r_2_H1"), ("h5", "t_x_H5_2_H1"), ("h5s", "t_x_H5s_2_H1")):
        for b, court in (("partie 1", "1"), ("parties 6 a 10", "610")):
            x = bloc(f, b)
            V["%s_part_%s" % (prof, court)] = fr(100 * x["part"], 1)
            V["%s_vic_%s" % (prof, court)] = fr(100 * x["victoire"], 1)
            V["%s_par_%s" % (prof, court)] = fr(100 * x["partage"], 1)
            V["%s_nul_%s" % (prof, court)] = fr(100 * x["nul"], 1)
    x6 = next(x for x in IN["parties"] if x["fichier"] == "t_cx_X6_2")["profils"]
    V["x6_part"], V["x6_excl"], V["x6_adv_part"], V["x6_adv_neutre"] = fr(100 * x6["X6"]["part"], 1), fr(100 * x6["X6"]["exclusion"], 0), fr(100 * x6["H5s"]["part"], 1), fr(100 * x6["H5s"]["neutre"], 0)
    V["ind_fichiers"] = ent(len(IN["series"]) + len(IN["parties"]))
    lent = next(x for x in IN["parties"] if x["n"] == 2 and "lent" in x["focal"])["profils"]
    V["lent_excl"] = fr(100 * lent[next(p for p in lent if "lent" in p)]["exclusion"], 1)
    adv = lent[next(p for p in lent if "lent" not in p)]
    V["lent_adv_forfait"], V["lent_adv_neutre"] = fr(100 * adv["forfait"], 1), fr(100 * adv["neutre"], 1)
    # incidents avant / apres
    for x in EQ["incidents_avant_apres"]:
        for i in range(x["n"]):
            for quand in ("avant", "apres"):
                V["inc_%s_%s_c%d" % (x["cle"], quand, i)] = ent(x[quand]["brut"][i])
                V["inc_%s_%s_x%d" % (x["cle"], quand, i)] = ent(x[quand]["xp"][i])
    # sorties brutes de controle.py (contre-verification), avant et apres
    V["controle_avant"] = journal("repro_controle_sur_B1ter.txt").strip()
    V["controle_apres"] = "\n".join(RP["controle.py sur la copie corrigee"]["sortie"])
    for k in ("controle.py", "variante.py", "audit.py"):
        V["rp_%s_ok" % k[:-3]] = ent(RP[k]["identiques"])
        V["rp_%s_n" % k[:-3]] = ent(RP[k]["lignes_contre_verification"])
    return V


def construire_defauts(V):
    """Tableau de synthese des defauts : construit apres les reperes, pour ne reprendre que des valeurs mesurees."""
    lg = [["K-66", "Récompenses versées malgré une exclusion pour inactivité ou un arrêt anticipé",
           "Exclu : %s XP. Adversaire : %s Crédits, %s XP" % (V["cv_xp_exclu_avant"], V["cv_cr_adv_avant"], V["cv_xp_adv_avant"]),
           "Exclu : %s Crédit, %s XP. Adversaire : neutre, %s Crédit" % (V["cv_cr_adv_apres"], V["cv_xp_exclu_apres"], V["cv_cr_adv_apres"]),
           st("bon", "corrigé · %s contrôles" % V["n_k66"])],
          ["K-67", "Expiration d'un remplaçant non comptée pendant la mort subite",
           "%s expiration comptée" % V["cv_exp_avant"], "%s expiration comptée, au remplaçant seul ; exclusion au troisième délai" % V["cv_exp_apres"],
           st("bon", "corrigé · %s contrôles" % V["n_k67"])],
          ["K-68", "Indicateur « part de victoire » mélangeant victoires, partages et scores nuls ; progression lue sur deux profils",
           "Un seul chiffre ; 59,9 % → 69,6 % (deux profils)",
           "Six colonnes séparées ; H6 : %s → %s %% ; H6r : %s → %s %%" % (V["h6_part_1"], V["h6_part_610"], V["h6r_part_1"], V["h6r_part_610"]),
           st("bon", "présentation corrigée")],
          ["K-69", "Valeurs périmées dans un fichier de résultats de B1 ter (un seul scénario)",
           "%s valeurs stockées avant la dernière retouche du moteur" % V["ident_ko"], "Cause isolée ; écart de %s %% au plus sur les Crédits" % V["k69_ecart"],
           st("neutre", "expliqué · fichier historique non modifié")]]
    G["defauts"] = {"type": "table", "titre": "Les défauts traités dans cette étude", "triable": False,
                    "sous_titre": "K-66 et K-67 viennent de la contre-vérification de ChatGPT ; K-68 de ses remarques sur les indicateurs ; K-69 de l'écart qu'il avait relevé. "
                                  "Numéros proposés, à inscrire dans le registre du projet.",
                    "vues": [vue("", colonnes=[{"nom": "Défaut"}, {"nom": "Ce qui n'allait pas"}, {"nom": "Avant"}, {"nom": "Après"}, {"nom": "État"}], lignes=lg)]}


if __name__ == "__main__":
    construire_graphiques()
    V = construire_valeurs()
    construire_defauts(V)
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
    with open(os.path.join(RACINE, "Rapport-B1-quater.html"), "w", encoding="utf-8", newline="\n") as f:
        f.write(page)
    md = "# %s\n\n> %s\n\n%s\n\n%s\n\n---\n\n*%s*\n" % (meta["titre"], meta["sur"], meta["chapo"],
                                                      " · ".join(x.strip().replace("**", "") for x in meta["pastilles"].split(";")), meta["pied"])
    md = md.replace("\n\n---\n\n*", "\n\n" + md_final(corps) + "\n\n---\n\n*", 1)
    with open(os.path.join(RACINE, "RAPPORT_B1_quater.md"), "w", encoding="utf-8", newline="\n") as f:
        f.write(md)
    print("Rapport-B1-quater.html : %d Ko ; RAPPORT_B1_quater.md : %d Ko ; %d graphiques et tableaux ; %d reperes chiffres disponibles" % (
        len(page.encode("utf-8")) // 1024, len(md.encode("utf-8")) // 1024, len(utilises), len(V)))
