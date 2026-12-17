# B1 bis - 5. Forfait et departs : 2a contre 3, palier du dernier restant, invariants 1 a 9 (enumeration et modeles)
import itertools, math
GRILLES = {"150/340/600": {2: 150, 3: 340, 4: 600}, "120/300/600": {2: 120, 3: 300, 4: 600}}


def G(g, n):
    return GRILLES[g][n]


def palier(g, n0, nF, H, f_part, meth):
    """Palier du vainqueur. nF = presents a la fin ; un seul restant -> borne inferieure 2 (les grilles commencent a 2)."""
    nb = max(nF, 2)
    if meth == "2a":
        e = min(max(H / 3.0, nb), n0)
        return G(g, int(math.floor(e + 1e-9)))
    if meth == "3":
        if nb >= n0:
            return G(g, n0)
        K = G(g, nb + 1) - G(g, nb)
        return G(g, nb) + min(K, f_part * (G(g, n0) - G(g, nb)))


def duree(annonces, tours):
    """Modele typique simplifie (s) : 6 intro + 14,5 par annonce (annonce, decision, resolution) + 2 par tour + 6 revelation."""
    return 6 + 14.5 * annonces + 2 * tours + 6


def comparer_2a_3():
    print("== 2a (arrondi inferieur) contre 3 (K = un palier) : m partants apres a annonces chacun (departs tardifs simultanes)")
    print("   colonnes : palier verse au vainqueur [x gain par minute / partie complete]. Un seul restant : option C (prorata des tours termines, 0 avant 2 tours).")
    for g in GRILLES:
        print("-- grille", g)
        for n0 in (3, 4):
            complet = G(g, n0) / duree(3 * n0, 3)
            for m in range(1, n0):
                nF = n0 - m
                cases = []
                prec = {"2a": -1, "3": -1}
                mono = True
                for a in range(0, 4):
                    if nF >= 2:
                        H = m * a + nF * 3
                        t = duree(H, 3)
                        f = a / 3.0
                        pa = {meth: palier(g, n0, nF, H, f, meth) for meth in ("2a", "3")}
                    else:
                        H = n0 * a  # gel au depart : chacun a fait a annonces
                        t = duree(H, a)
                        k = a  # tours complets au gel
                        pa = {meth: (palier(g, n0, 1, H, a / 3.0, meth) * k / 3.0 if k >= 2 else 0.0) for meth in ("2a", "3")}
                    for meth in pa:
                        if pa[meth] + 1e-9 < prec[meth]:
                            mono = False
                        prec[meth] = pa[meth]
                    cases.append("%d ann. : 2a %3.0f [x%.2f] / 3 %3.0f [x%.2f]" % (a, pa["2a"], (pa["2a"] / t) / complet, pa["3"], (pa["3"] / t) / complet))
                print("   %dj, %d partant(s) -> %d restant(s) : %s %s" % (n0, m, nF, " | ".join(cases), "" if mono else "  (NON MONOTONE)"))
    print("   Palier d'un seul restant : les grilles commencent a 2 -> borne inferieure 2 (G(2) au minimum), puis prorata des tours termines.")


# ---------------------------------------------------------------- invariants
def option_C(g, n0, k, scores, r, meth="2a", engage=True, reco_ok=True):
    """Dernier restant r apres gel des scores a la derniere annonce resolue (k tours complets)."""
    lead = all(scores[r] > scores[j] for j in range(n0) if j != r) and scores[r] > 0
    if k >= 2 and lead and engage and reco_ok:
        H = k * n0
        return True, palier(g, n0, 1, H, 2 / 3.0, meth) * (k / 3.0)
    return False, 0.0


def invariants():
    print("== Invariants (methode de verification entre crochets)")
    res = {}
    # 2, 3, 4, 9 : enumeration complete du dernier restant
    v2 = v2_sub = v3 = v4 = v9 = tot = 0
    for g in GRILLES:
        for meth in ("2a", "3"):
            for n0 in (2, 3, 4):
                for k in (0, 1, 2, 3):
                    for scores in itertools.product(range(5), repeat=n0):
                        for r in range(n0):
                            for engage in (True, False):
                                tot += 1
                                vic, cr = option_C(g, n0, k, scores, r, meth, engage)
                                lead = all(scores[r] > scores[j] for j in range(n0) if j != r) and scores[r] > 0
                                if lead and engage and not vic:
                                    if k >= 2:
                                        v2 += 1
                                    else:
                                        v2_sub += 1
                                if vic and (k < 2 or not engage):
                                    v3 += 1
                                if cr > G(g, n0) + 1e-9:
                                    v4 += 1
                                if vic and not lead:
                                    v9 += 1
    print("[enumeration, %d etats ; option C + prorata ; 2a et 3 ; 2 grilles]" % tot)
    print("   inv.2 : %d violation (apres 2 tours) ; %d etats ou un meneur perd la victoire parce que l'adversaire part AVANT 2 tours (subordonne a l'inv.3, voulu)" % (v2, v2_sub))
    print("   inv.3 : %d violation ; inv.4 : %d violation ; inv.9 : %d violation" % (v3, v4, v9))
    # 4 aussi quand plusieurs restent (methodes) + partage
    v4b = 0; n4 = 0
    for g in GRILLES:
        for meth in ("2a", "3"):
            for n0 in (3, 4):
                for nF in range(2, n0 + 1):
                    m = n0 - nF
                    for a in itertools.product(range(4), repeat=m):
                        H = sum(a) + 3 * nF
                        f = (sum(a) / (3.0 * m)) if m else 1.0
                        p = palier(g, n0, nF, H, f, meth)
                        for nb_ex in range(1, nF + 1):
                            n4 += 1
                            verse = nb_ex * math.floor(p / nb_ex)
                            if verse > G(g, n0):
                                v4b += 1
    print("   inv.4 (plusieurs restants, partage a l'arrondi inferieur) : %d violation sur %d etats [enumeration]" % (v4b, n4))
    # 1 : partir ne rapporte jamais plus au partant que rester passivement
    v1 = 0; n1 = 0
    for n0 in (2, 3, 4):
        for k in (0, 1, 2, 3):
            for type_depart in ("quitter", "deco_protegee", "deco_non_protegee", "exclusion"):
                n1 += 1
                xp_part = 25 * (k / 3.0) if (type_depart == "deco_protegee" and k >= 2) else 0
                cr_part = 0
                xp_passif, cr_passif = 25, 0  # rester, annoncer la verite et croire : admissible, XP de participation, gain >= 0
                if cr_part > cr_passif or xp_part > xp_passif:
                    v1 += 1
    print("   inv.1 : %d violation sur %d cas [enumeration sur les regles C7/C12 : partant 0 Credit ; XP partielle seulement pour une deconnexion protegee apres 2 tours, <= 25]" % (v1, n1))
    print("   inv.9 (meneur deconnecte) : [construction] seul un present peut gagner ; [enumeration] 0 victoire attribuee a un absent (ci-dessus)")
    # 5 : un joueur actif a 100 % est toujours admissible (T4 : seuil sur les occasions reellement offertes)
    print("   inv.5 : [construction : definition T4] ratio actions/occasions offertes = 1 pour un joueur sans expiration ; [simulation] voir bis_3 : aucun joueur sans expiration exclu ni prive d'occasion (sans_decision = 0 a 3 et 4 joueurs) ; [implementation] compteur reel a verifier en B4")
    # 6 : un seul statut final par joueur : la table de decision couvre tous les cas sans chevauchement
    regles = [
        ("abandon", lambda e: e["depart"] == "quitter"),
        ("exclusion", lambda e: e["depart"] == "exclusion"),
        ("deco_neutre", lambda e: e["depart"] == "deco" and e["protection"] and not e["incident"]),
        ("deco_defaite", lambda e: e["depart"] == "deco" and not e["protection"] and not e["incident"]),
        ("incident_neutre", lambda e: e["depart"] == "deco" and e["incident"]),
        ("victoire", lambda e: e["depart"] == "aucun" and e["rang"] == "seul_premier"),
        ("ex_aequo", lambda e: e["depart"] == "aucun" and e["rang"] == "premier_partage"),
        ("nul", lambda e: e["depart"] == "aucun" and e["rang"] == "nul"),
        ("defaite", lambda e: e["depart"] == "aucun" and e["rang"] == "battu"),
    ]
    n6 = v6 = 0
    for dep in ("aucun", "quitter", "exclusion", "deco"):
        for prot in (True, False):
            for inc in (True, False):
                for rang in ("seul_premier", "premier_partage", "nul", "battu"):
                    e = {"depart": dep, "protection": prot, "incident": inc, "rang": rang}
                    n6 += 1
                    if sum(1 for _, c in regles if c(e)) != 1:
                        v6 += 1
    print("   inv.6 : %d cas sans statut unique sur %d combinaisons [enumeration de la table de decision ; implementation a verifier en B4]" % (v6, n6))
    # 7 : protection au plus une fois par 24 h glissantes, jamais sur incident ni retour reussi
    instants = (0, 6, 23.9, 24.0, 24.1, 30, 47.9, 48.1)
    types = ("deco_non_recup", "retour_reussi", "incident")
    v7 = n7 = 0
    for L in (1, 2, 3, 4):
        for ev in itertools.product(types, repeat=L):
            for ts in itertools.combinations(instants, L):
                n7 += 1
                derniere = None
                conso = []
                for t, e in zip(ts, ev):
                    if e == "deco_non_recup" and (derniere is None or t - derniere >= 24):
                        derniere = t
                        conso.append((t, e))
                if any(e != "deco_non_recup" for _, e in conso):
                    v7 += 1
                for i in range(len(conso)):
                    for j in range(i + 1, len(conso)):
                        if conso[j][0] - conso[i][0] < 24:
                            v7 += 1
    print("   inv.7 : %d violation sur %d sequences [enumeration d'un modele de la regle C12 ; stockage reel a verifier en B4]" % (v7, n7))
    # 8 : rejouer deux fois la cloture ne verse rien de plus -- deux conceptions comparees
    def versements(conception, sequence):
        profil = {"credits": 0, "appliquees": set()}
        file = {"p1": "en_attente"}
        for evt in sequence:
            if evt == "appliquer" or evt == "appliquer_crash":
                if conception == "id_dans_profil":
                    if "p1" not in profil["appliquees"]:
                        profil["credits"] += 100
                        profil["appliquees"].add("p1")      # meme ecriture atomique du profil
                    if evt == "appliquer":
                        file["p1"] = "appliquee"
                else:  # marque seulement dans la file (2e cle) : ecriture separee
                    if file["p1"] != "appliquee":
                        profil["credits"] += 100
                        if evt == "appliquer":
                            file["p1"] = "appliquee"           # le crash survient entre les deux ecritures
        return profil["credits"]
    seqs = [s for L in (1, 2, 3) for s in itertools.product(("appliquer", "appliquer_crash"), repeat=L)]
    for conc in ("id_dans_profil", "marque_dans_la_file"):
        doubles = sum(1 for s in seqs if versements(conc, s) > 100)
        print("   inv.8 [modele] conception '%s' : %d sequence(s) avec double versement sur %d (rejeux et pannes entre deux ecritures)" % (conc, doubles, len(seqs)))


if __name__ == "__main__":
    comparer_2a_3()
    invariants()
