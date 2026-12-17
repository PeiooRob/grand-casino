# -*- coding: utf-8 -*-
"""Etapes 4 et 8 : enumeration deterministe des departs (options A-D, prorata, methodes de palier) et modele economique.
Les durees viennent d'un MODELE PAR PHASES (hypotheses ci-dessous), pas d'une mesure."""
import itertools, json, math, os, sys
from rapide import val

GRILLES = {"200/300/400": {2: 200, 3: 300, 4: 400}, "200/400/600": {2: 200, 3: 400, 4: 600},
           "150/340/600": {2: 150, 3: 340, 4: 600}, "120/300/600": {2: 120, 3: 300, 4: 600}}
# ---- modele de duree (hypotheses)
T_INTRO, T_FIN_TOUR, T_REVEL, T_ENTRE = 6, 2, 6, 10
RYTHMES = {"typique": (7, 5), "lent (delais pleins)": (15, 10), "abus (vitesse max)": (1, 1)}
def resolution(defi):  # croire 2 s, defi 4 s (revelation)
    return 2 * (1 - defi) + 4 * defi
def duree(n, rythme, defi, tours=3, revel=True):
    a, d = RYTHMES[rythme]
    if rythme.startswith("abus"):
        defi = 0.0
    return T_INTRO + n * tours * (a + d + resolution(defi)) + tours * T_FIN_TOUR + (T_REVEL if revel else 0)

def G(g, n):
    return GRILLES[g].get(n, 0)

def palier(g, n0, nF, H, k_part, methode):
    """Palier verse au vainqueur quand des joueurs sont partis et qu'au moins 2 restent (T5)."""
    if methode == "1":
        return G(g, nF)
    e = min(max(H / 3, nF), n0)
    bas = int(math.floor(e))
    if methode == "2a":
        return G(g, bas)
    if methode == "2b":
        return G(g, bas) + (e - bas) * (G(g, bas + 1) - G(g, bas)) if bas < n0 else G(g, bas)
    if methode == "3":
        K = G(g, nF + 1) - G(g, nF)
        return G(g, nF) + min(K, k_part * (G(g, n0) - G(g, nF)))

def dernier_restant(g, n0, k, scores, restant, option, prorata):
    """Option quand un seul joueur reste. k = tours complets au gel ; scores = totaux (secrets inclus) au gel.
    Renvoie (victoire, credits)."""
    lead = all(scores[restant] > scores[j] for j in range(n0) if j != restant)
    H = k * n0
    base = palier(g, n0, 2, H, k / 3, "2a")  # palier de reference : methode 2a sur les annonces realisees
    f = (k / 3) if prorata else 1.0
    if option == "A":
        return False, 0
    if option == "B":
        return (k >= 2), (base * f if k >= 2 else 0)
    if option == "C":
        ok = k >= 2 and lead and scores[restant] > 0
        return ok, (base * f if ok else 0)
    if option == "D":  # compensation plafonnee au palier du duel, sans victoire competitive
        return False, (k / 3) * G(g, 2) if k >= 2 else 0

def invariants():
    print("\n== ETAPE 4 : enumeration complete des departs (dernier restant) ; violations par option")
    print("   etats : 2 a 4 joueurs ; gel apres 0, 1 ou 2 tours complets ; totaux 0 a 3 par joueur (secrets inclus) ; restant = chaque siege")
    opts = [("A", False), ("B", False), ("C", False), ("C", True), ("D", True)]
    for g in ("120/300/600",):
        for opt, pr in opts:
            v = {2: 0, 3: 0, 4: 0, 9: 0}
            tot = 0
            for n0 in (2, 3, 4):
                for k in (0, 1, 2):
                    for scores in itertools.product(range(4), repeat=n0):
                        for r in range(n0):
                            tot += 1
                            vic, cr = dernier_restant(g, n0, k, scores, r, opt, pr)
                            lead = all(scores[r] > scores[j] for j in range(n0) if j != r) and scores[r] > 0
                            if k >= 2 and lead and not vic:
                                v[2] += 1   # inv 2 : le depart des menes supprime la victoire d'un meneur present
                            if vic and k < 2:
                                v[3] += 1   # inv 3
                            if cr > G(g, n0) + 1e-9:
                                v[4] += 1   # inv 4
                            if vic and not lead:
                                v[9] += 1   # inv 9 : restant a egalite, a zero ou mene
            print("   option %s%s : inv.2 %4d | inv.3 %d | inv.4 %d | inv.9 %4d   (sur %d etats)" % (opt, " + prorata" if pr else "", v[2], v[3], v[4], v[9], tot))
    print("   inv.1 (partir ne rapporte jamais plus au partant) : respecte par construction (partant : 0 Credit, 0 XP ; rester passivement : XP de participation >= 0)")
    print("   inv.9 (meneur deconnecte) : respecte par construction (seul un present peut gagner)")
    print("\n== ETAPE 4 : methodes de palier quand au moins 2 joueurs restent (inv.4 et exemples)")
    for g in GRILLES:
        pire = 0
        for n0 in (3, 4):
            for m in range(1, n0 - 1):
                nF = n0 - m
                for k in (0, 1, 2):
                    H = m * k + nF * 3
                    for meth in ("1", "2a", "2b", "3"):
                        p = palier(g, n0, nF, H, k / 3, meth)
                        pire = max(pire, p / G(g, n0))
        ex = {meth: palier(g, 4, 2, 10, 2 / 3, meth) for meth in ("1", "2a", "2b", "3")}
        print("   %-12s | exemple 4 joueurs, 2 partent apres 2 annonces : m1 %.0f, 2a %.0f, 2b %.0f, 3 %.0f | max palier/G(n0) = %.2f (inv.4 %s)" % (
            g, ex["1"], ex["2a"], ex["2b"], ex["3"], pire, "respecte" if pire <= 1 else "VIOLE"))

def par_minute(defi):
    print("\n== ETAPE 4 / § 5.4 : gain par minute d'une partie ecourtee (tous les comptes de la table sont complices)")
    print("   rapport = (Credits du vainqueur / duree de la partie) / (meme chose pour une partie complete au meme nombre de joueurs) ; puis par compte / duel legitime complet par compte ; meme rythme")
    for rythme in ("typique", "abus (vitesse max)"):
        for g in ("120/300/600", "200/400/600"):
            lignes = []
            for n0 in (2, 3, 4):
                ref = G(g, n0) / duree(n0, rythme, defi)
                duel = G(g, 2) / 2 / duree(2, rythme, defi)  # par compte
                for opt, pr in (("B", False), ("C", False), ("C", True), ("D", True)):
                    vic, cr = dernier_restant(g, n0, 2, [1] + [0] * (n0 - 1), 0, opt, pr)
                    t = duree(n0, rythme, defi, tours=2)
                    lignes.append((n0, opt + ("+prorata" if pr else ""), (cr / t) / ref, (cr / n0 / t) / duel, cr / n0 / t * 60))
                for m in range(1, n0 - 1):
                    nF = n0 - m
                    for meth in ("1", "2a", "2b", "3"):
                        H = m * 2 + nF * 3
                        cr = palier(g, n0, nF, H, 2 / 3, meth)
                        t = T_INTRO + 2 * n0 * sum(RYTHMES[rythme]) + 2 * n0 * resolution(0 if rythme.startswith("abus") else defi) + nF * (sum(RYTHMES[rythme]) + resolution(0 if rythme.startswith("abus") else defi)) + 3 * T_FIN_TOUR + T_REVEL
                        lignes.append((n0, "%d part(ent) apres 2 tours, methode %s" % (m, meth), (cr / t) / ref, (cr / n0 / t) / duel, cr / n0 / t * 60))
            print("   -- rythme %s, grille %s" % (rythme, g))
            for n0, lab, r1, r2, pm in lignes:
                print("      %dj %-38s | x%.2f partie complete | x%.2f duel legitime par compte | %.0f Credits/min par compte" % (n0, lab, r1, r2, pm))

def economie(stats):
    print("\n== ETAPE 8 : economie (modele de duree par phases ; parts de victoire issues des simulations)")
    defi = stats["defi"]
    for rythme in ("typique", "lent (delais pleins)", "abus (vitesse max)"):
        print("   duree %-22s : duel %.0f s, 3 joueurs %.0f s, 4 joueurs %.0f s (+%d s entre deux parties)" % (rythme, duree(2, rythme, defi), duree(3, rythme, defi), duree(4, rythme, defi), T_ENTRE))
    print("   seuils de duree : <= 120 s a deux, <= 210 s a quatre (rythme typique)")
    xp_niv = {L: sum(100 + 25 * (n - 1) for n in range(1, L)) for L in (10, 25, 35, 50)}
    print("   XP cumulee pour atteindre les niveaux 10/25/35/50 : %s" % xp_niv)
    def bareme(gph):
        g = int(gph); xs = 0
        for i in range(1, g + 1):
            xs += 25 if i <= 8 else 12 if i <= 14 else 5 if i <= 20 else 0
        return xs
    def verse(brut):
        t = 0
        for de, a, taux in ((0, 6000, 1), (6000, 10000, .5), (10000, 15000, .25), (15000, 1e18, .1)):
            if brut > de:
                t += (min(brut, a) - de) * taux
        return min(t, 9000)
    for g in GRILLES:
        print("   -- grille %s" % g)
        moy = {}
        for n in (2, 3, 4):
            gph = 3600 / (duree(n, "typique", defi) + T_ENTRE)
            nul = stats["nul"][n]
            moyen = gph * G(g, n) / n * (1 - nul)
            expert = gph * G(g, n) * stats["expert"][n]
            moy[n] = moyen
            xp_m = 0.2 * verse(moyen) + bareme(gph)
            xp_12 = 0.2 * verse(moyen) + 25 * min(12, int(gph))
            heures = {L: xp_niv[L] / xp_m for L in xp_niv}
            print("      %dj : %.1f parties/h | joueur moyen %.0f Cr/h | experimente (part %.1f %%) %.0f Cr/h | XP/h moyen %.0f (bareme 4 tranches) ou %.0f (limite 12) | heures pour niv. 10/25/35/50 : %s" % (
                n, gph, moyen, 100 * stats["expert"][n], expert, xp_m, xp_12, "/".join("%.1f" % heures[L] for L in (10, 25, 35, 50))))
        r = moy[2] / ((moy[3] + moy[4]) / 2)
        print("      duel / moyenne des tables a 3 et 4 = %.0f %% (seuil <= 110 %%) -> %s" % (100 * r, "respecte" if r <= 1.10 else "DEPASSE"))
        # abus
        gph_abus = {n: 3600 / (duree(n, "abus (vitesse max)", defi) + T_ENTRE) for n in (2, 3, 4)}
        leg = gph_abus  # noqa
        exp_duel = 3600 / (duree(2, "typique", defi) + T_ENTRE) * G(g, 2) * stats["expert"][2]
        sc = []
        b = gph_abus[2] * G(g, 2); sc.append(("duel alterne, vitesse max (2 comptes)", b / 2, b / 2, exp_duel))
        sc.append(("defaite volontaire a sens unique (compte principal)", b, b / 2, exp_duel))
        b4 = gph_abus[4] * G(g, 4)
        exp4 = 3600 / (duree(4, "typique", defi) + T_ENTRE) * G(g, 4) * stats["expert"][4]
        sc.append(("table de 4 comptes d'appoint, vitesse max (principal)", b4, b4 / 4, exp4))
        gph3 = 3600 / (duree(3, "typique", defi) + T_ENTRE)
        exp3 = gph3 * G(g, 3) * stats["expert"][3]
        sc.append(("paire X4 contre 1 inconnu (3j, rythme typique, par compte)", gph3 * G(g, 3) * stats["paire3"] / 2, gph3 * G(g, 3) * stats["paire3"] / 2, exp3))
        gph4 = 3600 / (duree(4, "typique", defi) + T_ENTRE)
        sc.append(("3 complices X4 contre 1 inconnu (4j, typique, par compte)", gph4 * G(g, 4) * stats["trio4"] / 3, gph4 * G(g, 4) * stats["trio4"] / 3, exp4))
        for lab, brut_principal, par_compte, legit in sc:
            print("      abus : %-58s | brut principal %6.0f/h (verse %5.0f) | par compte %6.0f/h | x%.2f l'experimente legitime | %s" % (
                lab, brut_principal, verse(brut_principal), par_compte, par_compte / legit, "OK" if par_compte <= 1.25 * legit and brut_principal <= 6500 else "AU-DELA DES SEUILS"))
        # duree minimale qui ramenerait le duel alterne a 1,25 x l'experimente
        for mult in (1.25,):
            gph_max = mult * exp_duel / (G(g, 2) / 2)
            print("      duree minimale d'un duel pour que le duel alterne reste <= 1,25 x l'experimente : %.0f s (entre-deux compris)" % (3600 / gph_max))
        print("      parties nulles eclair : 0 Credit ; XP plafonnee par le bareme a 302/h (limite 12 : 300/h)")

if __name__ == "__main__":
    st = json.loads(sys.argv[1]) if len(sys.argv) > 1 else None
    invariants()
    defi = st["defi"] if st else 0.3
    par_minute(defi)
    if st:
        st["nul"] = {int(k): v for k, v in st["nul"].items()}
        st["expert"] = {int(k): v for k, v in st["expert"].items()}
        economie(st)
