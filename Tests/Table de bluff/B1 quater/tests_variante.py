# -*- coding: utf-8 -*-
"""B1 quater - Tests automatiques de la variante economique « franchise » et des plafonds de travail.

Usage, depuis le dossier de la copie de travail :   python tests_variante.py
Code de sortie 0 si tout passe, 1 sinon.

La variante vient de la contre-verification externe (variante.py) : protection contre les parties anormalement rapides
conservee ; les 3 000 premiers Credits bruts recus de la table de bluff dans l'heure glissante echappent a la reduction
O4r ; O4r ne s'applique ensuite qu'a la fraction qui depasse ; plafond de travail de 6 500 Credits bruts par compte sur
60 minutes glissantes. Elle est integree au modele economique (eco_ter.py, `franchise=`).

Verification independante : `attendu()` ci-dessous recalcule le gain d'un nourrissage a sens unique par une boucle de
quelques lignes, ecrite a partir de l'enonce de la variante, sans aucun appel au modele economique.
Tous ces parametres sont des hypotheses de travail : ces tests ne valident aucune decision."""
import os
import random
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
os.chdir(ICI)
sys.path.insert(0, ICI)
import eco_ter as E        # noqa: E402
import ter_2_k64 as K      # noqa: E402
import qua_4_economie as Q  # noqa: E402

GRILLE = E.GRILLES[K.GR]
RESULTATS = []
EPS = 1e-6


def verdict(nom, ok, detail=""):
    RESULTATS.append((nom, bool(ok), detail))
    print("%s  %s%s" % ("OK    " if ok else "ECHEC ", nom, (" | " + detail) if detail else ""), flush=True)


def attendu(n, o4r=False, franchise=None, plafond=None, duree=3600.0):
    """Nourrissage a sens unique au seuil de duree, recalcule a la main : le compte principal gagne toutes les parties."""
    G = GRILLE[n]
    d = K.SEUILS[n] + 0.5          # juste au-dessus du seuil : la protection contre les parties rapides ne reduit rien
    t = recu = 0.0
    k = 0
    while t + d <= duree:
        t += d
        k += 1
        m = 0.1 if (o4r and k >= 6) else 1.0      # O4r : a partir de la 6e victoire, 100 % des parties decidees -> x 0,1
        gain = G * m
        if franchise and m < 1.0:
            gain += min(G, max(0.0, franchise - recu)) * (1.0 - m)   # la part encore sous la franchise est payee en entier
        if plafond is not None:
            gain = min(gain, max(0.0, plafond - recu))
        recu += gain
        t += E.ENTRE
    return recu


def sens_unique(n, prot, allure="seuil", **kw):
    return K.jouer_motif(n, [(1, "seul", [(0,)])], prot, allure, **kw)


def t_valeurs_a_la_main():
    cas = [("B seul", Q.B, dict()), ("P1", Q.P1, dict(o4r=True)), ("P6", Q.P6, dict(o4r=True, plafond=6500)),
           ("variante (franchise 3 000)", Q.PV, dict(o4r=True, franchise=3000, plafond=6500)),
           ("franchise 2 000", Q.PV2, dict(o4r=True, franchise=2000, plafond=6500)),
           ("franchise 4 000", Q.PV4, dict(o4r=True, franchise=4000, plafond=6500)),
           ("franchise sans plafond", Q.PF, dict(o4r=True, franchise=3000)),
           ("plafond seul", Q.P9, dict(plafond=6500))]
    ecarts = []
    lus = {}
    for nom, prot, kw in cas:
        for n in (2, 3, 4):
            a = attendu(n, **kw)
            b = sens_unique(n, prot)["brut"][0]
            lus[(nom, n)] = b
            if abs(a - b) > EPS:
                ecarts.append("%s %dj : a la main %.2f, modele %.2f" % (nom, n, a, b))
    verdict("nourrissage a sens unique : 8 protections x 3 tailles de table recalculees a la main = modele economique",
            not ecarts, "; ".join(ecarts) or "24 valeurs identiques")
    v = [lus[("variante (franchise 3 000)", n)] for n in (2, 3, 4)]
    p = [lus[("P1", n)] for n in (2, 3, 4)]
    b = [lus[("B seul", n)] for n in (2, 3, 4)]
    verdict("valeurs de la contre-verification retrouvees : variante 3 585 / 4 230 / 4 860 ; P1 1 560 / 3 060 / 4 860 ; B seul 8 850 / 15 300 / 21 600",
            [round(x) for x in v] == [3585, 4230, 4860] and [round(x) for x in p] == [1560, 3060, 4860] and [round(x) for x in b] == [8850, 15300, 21600],
            "variante %s ; P1 %s ; B seul %s" % ([round(x) for x in v], [round(x) for x in p], [round(x) for x in b]))
    # deuxieme heure d'une session de 2 h : la franchise est deja consommee, O4r s'applique a tout
    for n in (2, 3, 4):
        r = sens_unique(n, Q.PV, duree=7200.0, mesure=3600.0)
        r6 = sens_unique(n, Q.P6, duree=7200.0, mesure=3600.0)
        lus[("h2", n)] = (r["brut"][0], r6["brut"][0])
    verdict("2e heure d'un nourrissage continu : la franchise ne se renouvelle que lorsque l'heure glissante se vide",
            all(lus[("h2", n)][0] <= max(Q.FRANCHISE + GRILLE[n], lus[("h2", n)][1] + Q.FRANCHISE) + EPS for n in (2, 3, 4)),
            " ; ".join("%dj variante %.0f, P6 %.0f" % (n, lus[("h2", n)][0], lus[("h2", n)][1]) for n in (2, 3, 4)))


def t_franchise_et_o4r():
    # avant d'avoir recu 3 000 Credits bruts, O4r ne reduit rien ; P1 reduit deja
    r = sens_unique(2, Q.PV, duree=900.0)
    b = sens_unique(2, Q.B, duree=900.0)
    p = sens_unique(2, Q.P1, duree=900.0)
    verdict("sous la franchise (15 min de duel, moins de 3 000 Credits) : aucune reduction d'entente avec la variante, alors que P1 reduit",
            abs(r["brut"][0] - b["brut"][0]) < EPS and b["brut"][0] < 3000 and p["brut"][0] < b["brut"][0] - 1 and r["perte_entente"][0] == 0,
            "B seul %.0f ; variante %.0f ; P1 %.0f" % (b["brut"][0], r["brut"][0], p["brut"][0]))
    # au-dela de la franchise, seule la fraction qui depasse est reduite (x 0,1)
    n = 3
    G = GRILLE[n]
    r = sens_unique(n, Q.PV)
    parties = r["parties"]
    plein = Q.FRANCHISE + (parties * G - Q.FRANCHISE) * 0.1
    verdict("au-dela de la franchise : seule la fraction qui depasse 3 000 est reduite (x 0,1), a 3 joueurs",
            abs(r["brut"][0] - plein) < EPS, "%d victoires de %d : 3 000 + 0,1 x %d = %.0f ; modele %.0f" % (parties, G, parties * G - Q.FRANCHISE, plein, r["brut"][0]))
    # une franchise immense sans plafond revient a ne pas avoir d'anti-entente
    geante = E.protection("franchise immense", "B", Q.O4R, franchise=10 ** 9)
    ok = all(abs(sens_unique(n, geante)["brut"][0] - sens_unique(n, Q.B)["brut"][0]) < EPS for n in (2, 3, 4))
    verdict("franchise immense et sans plafond = protection B seule (la franchise ne touche qu'a O4r)", ok)
    # sans franchise, le chemin de calcul est celui de B1 ter
    sans = E.protection("P6 bis", "B", Q.O4R, plafond=(6500, 0.0), franchise=None)
    ok = all(sens_unique(n, sans)["brut"] == sens_unique(n, Q.P6)["brut"] for n in (2, 3, 4))
    verdict("franchise absente : resultat identique a P6 (aucun effet de bord)", ok)


def t_rythme_conserve():
    # protection contre les parties anormalement rapides : identique avec ou sans la variante
    ok = True
    det = []
    for n in (2, 3, 4):
        rot = [(1, "seul", [(s,) for s in range(n)])]   # chacun gagne a tour de role : O4r ne se declenche jamais
        v = K.jouer_motif(n, rot, Q.PV, "vmax", duree=1500.0)
        b = K.jouer_motif(n, rot, Q.B, "vmax", duree=1500.0)
        s = K.jouer_motif(n, rot, K.SANS, "vmax", duree=1500.0)
        ok = ok and v["brut"] == b["brut"] and max(b["brut"]) < max(s["brut"]) and sum(v["perte_rythme"]) > 0
        det.append("%dj sans protection %.0f, B %.0f, variante %.0f" % (n, max(s["brut"]), max(b["brut"]), max(v["brut"])))
    verdict("parties a vitesse maximale : la variante garde exactement la reduction de la protection B", ok, " ; ".join(det))


def t_plafond_glissant():
    viol = []
    pire = 0.0
    for n in (2, 3, 4):
        motifs = K.abus_nommes(n)
        for c, p in (("P6", Q.P6), ("PV", Q.PV), ("PS", Q.PS[n]), ("P9", Q.P9)):
            cap = p["plafond"][0]
            for cle in ("sens_unique", "sous_seuil_89", "sous_seuil_80", "rotation_equitable", "partage_tous"):
                for allure in ("seuil", "vmax"):
                    for mesure in range(0, 3601, 300):
                        r = K.jouer_motif(n, motifs[cle][1], p, allure, duree=mesure + 3600.0, mesure=float(mesure))
                        x = max(r["brut"])
                        pire = max(pire, x - cap)
                        if x > cap + EPS:
                            viol.append("%s %dj %s %s a %d s : %.1f" % (c, n, cle, allure, mesure, x))
    verdict("plafond de travail respecte sur toute heure glissante (13 fenetres decalees de 5 min ; 5 motifs x 2 allures x 3 tailles x 4 protections)",
            not viol, "; ".join(viol[:4]) or "depassement maximal %.4f" % pire)
    # joueurs honnetes tres au-dessus du plafond sans protection : aucune heure au-dessus du plafond
    ech = [E.w_issue((["H5s", "H1", "H1", "H1"], 4, 97000 + i, ("rapide",), None, E.REGLES)) for i in range(300)]
    rng = random.Random(4)
    hauts = 0
    maxi = 0.0
    for _ in range(200):
        b = E.session(dict(n=4, ech=ech, rythme="rapide"), K.GR, Q.B, rng, K.SEUILS[4])
        hauts += b["brut"][0] > 6500
    rng = random.Random(4)
    for _ in range(200):
        v = E.session(dict(n=4, ech=ech, rythme="rapide"), K.GR, Q.PV, rng, K.SEUILS[4])
        maxi = max(maxi, max(v["brut"]))
    verdict("experimente rapide contre 3 debutants : aucune heure au-dessus de 6 500 bruts avec la variante",
            maxi <= 6500 + EPS and hauts > 0, "sans plafond, %d heures sur 200 depassent 6 500 ; avec la variante, maximum %.0f" % (hauts, maxi))


def t_ordre_des_protections():
    """Sur les memes parties (meme graine), siege par siege : P6 <= variante <= plafond seul <= B seul."""
    viol = []
    cas = 0
    for noms, n, g0 in ((["H5s", "H1"], 2, 91000), (["H5s", "H5s"], 2, 92000), (["H5s", "H1", "H1"], 3, 93000), (["H2", "H4", "H5s"], 3, 94000),
                        (["H5s", "H1", "H1", "H1"], 4, 95000), (["H1", "H2", "H4", "H5s"], 4, 96000)):
        ech = [E.w_issue((noms, n, g0 + i, ("typique", "rapide"), None, E.REGLES)) for i in range(250)]
        for rythme in ("typique", "rapide"):
            sc = dict(n=n, ech=ech, rythme=rythme)
            m = {c: E.moyenne(sc, K.GR, p, K.SEUILS[n], H=60, graine=7) for c, p in (("B", Q.B), ("P1", Q.P1), ("P6", Q.P6), ("PV", Q.PV), ("P9", Q.P9), ("PS", Q.PS[n]))}
            for i in range(n):
                cas += 1
                if not (m["P6"]["brut"][i] <= m["PV"]["brut"][i] + EPS <= m["P9"]["brut"][i] + 2 * EPS <= m["B"]["brut"][i] + 3 * EPS):
                    viol.append("%s %s siege %d : P6 %.1f PV %.1f P9 %.1f B %.1f" % (noms, rythme, i, m["P6"]["brut"][i], m["PV"]["brut"][i], m["P9"]["brut"][i], m["B"]["brut"][i]))
                if m["PS"]["brut"][i] > m["PV"]["brut"][i] + EPS or m["P6"]["brut"][i] > m["P1"]["brut"][i] + EPS:
                    viol.append("%s %s siege %d : PS > PV ou P6 > P1" % (noms, rythme, i))
    verdict("ordre des protections sur les memes parties : P6 <= variante <= plafond seul <= B seul ; PS <= variante ; P6 <= P1",
            not viol, "; ".join(viol[:3]) or "%d sieges compares" % cas)


def t_egalites_legitimes():
    ech = [E.w_issue((["H5s", "H5s"], 2, 98000 + i, ("typique",), None, E.REGLES)) for i in range(300)]
    a = E.moyenne(dict(n=2, ech=ech, rythme="typique"), K.GR, Q.PV, K.SEUILS[2], H=80, graine=5)
    b = E.moyenne(dict(n=2, ech=ech, rythme="typique"), K.GR, Q.B, K.SEUILS[2], H=80, graine=5)
    verdict("deux amis de meme niveau (duel) : egalites legitimes jamais reduites par la variante",
            sum(a["partages_reduits"]) == 0 and sum(a["perte_entente"]) == 0 and a["brut"] == b["brut"] and sum(a["partages"]) > 0,
            "%.1f recompenses partagees par heure et par joueur ; aucune reduite" % a["partages"][0])
    # egalite perpetuelle entre complices : toujours reduite au-dela de la franchise
    for n in (3, 4):
        fr = K.abus_nommes(n)["partage_a_deux"][1]
        v = K.jouer_motif(n, fr, Q.PV, "seuil")
        b = K.jouer_motif(n, fr, Q.B, "seuil")
        verdict("egalite perpetuelle entre deux comptes complices a %d joueurs : reduite au-dela de la franchise" % n,
                max(v["brut"]) < max(b["brut"]) - 1 and max(v["brut"]) >= Q.FRANCHISE - EPS and v["partages_reduits"][0] > 0,
                "B seul %.0f par compte ; variante %.0f" % (max(b["brut"]), max(v["brut"])))


def t_memoire_et_deplacements():
    saut = {"toutes": 5, "cout": 60.0, "quoi": "serveur"}
    lim = []
    ok_profil = True
    for n in (2, 3, 4):
        p = sens_unique(n, dict(Q.PV, memoire="profil"), saut=saut)["brut"][0]
        s = sens_unique(n, dict(Q.PV, memoire="serveur"), saut=saut)["brut"][0]
        ok_profil = ok_profil and p <= 6500 + EPS
        lim.append((n, p, s))
    verdict("changement de serveur : compteurs gardes dans le profil -> plafond et franchise tiennent", ok_profil,
            " ; ".join("%dj %.0f" % (n, p) for n, p, s in lim))
    verdict("LIMITE documentee : si les compteurs etaient perdus en changeant de serveur, le plafond serait contourne",
            all(s > 6500 for n, p, s in lim), " ; ".join("%dj %.0f" % (n, s) for n, p, s in lim))
    rot = {}
    for n in (2, 3, 4):
        saut = {"toutes": 5, "cout": 60.0, "quoi": "comptes", "sieges": list(range(1, n))}
        rot[n] = (sens_unique(n, Q.P1, saut=saut)["brut"][0], sens_unique(n, Q.PV, saut=saut)["brut"][0])
    verdict("rotation de comptes nourriciers : O4r seul est contourne, le plafond par compte tient",
            all(rot[n][0] > 6500 and rot[n][1] <= 6500 + EPS for n in rot),
            " ; ".join("%dj P1 %.0f, variante %.0f" % (n, rot[n][0], rot[n][1]) for n in rot))


def t_economie_v2_inchangee():
    pts = {0: 0, 3000: 3000, 6000: 6000, 6500: 6250, 8000: 7000, 10000: 8000, 12000: 8500, 15000: 9000, 21600: 9000, 50000: 9000}
    ok = all(abs(E.verse_cumule(b) - v) < EPS for b, v in pts.items()) and E.PLAFOND_V2 == 9000 and E.CIBLE_BRUT == 6500
    verdict("Economie V2 appliquee telle quelle : tranches (100 %, 50 %, 25 %, 10 %) et plafond de versement de 9 000 inchanges", ok,
            "6 500 bruts -> %d verses" % E.verse_cumule(6500))
    r = sens_unique(4, Q.PV)
    verdict("la variante ne verse jamais plus que ce que l'Economie V2 verse pour le meme brut",
            all(abs(r["verse"][i] - E.verse_cumule(r["brut"][i])) < EPS for i in range(4)) and max(r["verse"]) <= 6250 + EPS)
    with open(os.path.join(ICI, "eco_ter.py"), encoding="utf-8") as f:
        a = f.read()
    with open(os.path.join(Q.chemins.REFERENCE_TER, "eco_ter.py"), encoding="utf-8") as f:
        b = f.read()

    def bloc(src):
        i = src.index("def verse_cumule")
        return src[i:src.index("def bareme_xp")], src[src.index("def bareme_xp"):src.index("# -----", src.index("def bareme_xp"))]
    verdict("fonctions de versement et bareme d'XP : texte identique a celui de B1 ter", bloc(a) == bloc(b))


def t_piste_sous_plafonds():
    ok = True
    det = []
    for n in (2, 3, 4):
        best = 0.0
        for desc, fr in K.grille_adaptative(n):
            best = max(best, max(K.jouer_motif(n, fr, Q.PS[n], "seuil")["brut"]))
        ok = ok and best <= Q.SOUS[n] + EPS and best <= 1.25 * Q.REF[n] + EPS
        det.append("%dj %.0f (sous-plafond %d ; 1,25 x reference = %.0f)" % (n, best, Q.SOUS[n], 1.25 * Q.REF[n]))
    verdict("piste PS : le meilleur abus de la grille adaptative reste sous 1,25 fois la reference de B1 ter", ok, " ; ".join(det))
    ok = True
    det = []
    for n in (2, 3, 4):
        best = 0.0
        for desc, fr in K.grille_adaptative(n):
            best = max(best, max(K.jouer_motif(n, fr, Q.PT[n], "seuil")["brut"]))
        ok = ok and best <= 6500 + EPS and best <= 1.25 * Q.REF[n] + EPS
        det.append("%dj %.0f (x %.2f)" % (n, best, best / Q.REF[n]))
    verdict("piste PT (reglage par taille de table) : plafond de 6 500 et rapport de 1,25 respectes aux trois tailles de table", ok, " ; ".join(det))
    # a quatre joueurs, PT n'applique plus O4r : un expert honnete n'y perd que ce qui depasse le plafond
    ech = [E.w_issue((["H5s", "H1", "H1", "H1"], 4, 99000 + i, ("typique",), None, E.REGLES)) for i in range(300)]
    sc = dict(n=4, ech=ech, rythme="typique")
    b = E.moyenne(sc, K.GR, Q.B, K.SEUILS[4], H=80, graine=9)
    v = E.moyenne(sc, K.GR, Q.PV, K.SEUILS[4], H=80, graine=9)
    t = E.moyenne(sc, K.GR, Q.PT[4], K.SEUILS[4], H=80, graine=9)
    verdict("piste PT a 4 joueurs : aucune reduction d'entente pour un experimente honnete (seul le plafond peut jouer)",
            t["perte_entente"][0] == 0 and v["perte_entente"][0] > 0 and v["brut"][0] <= t["brut"][0] + EPS <= b["brut"][0] + 2 * EPS,
            "B seul %.0f ; variante %.0f ; PT %.0f" % (b["brut"][0], v["brut"][0], t["brut"][0]))


if __name__ == "__main__":
    t_valeurs_a_la_main()
    t_franchise_et_o4r()
    t_rythme_conserve()
    t_plafond_glissant()
    t_ordre_des_protections()
    t_egalites_legitimes()
    t_memoire_et_deplacements()
    t_economie_v2_inchangee()
    t_piste_sous_plafonds()
    ko = [r for r in RESULTATS if not r[1]]
    print("\n== %d controles ; %d reussis ; %d en echec" % (len(RESULTATS), len(RESULTATS) - len(ko), len(ko)))
    sys.exit(1 if ko else 0)
