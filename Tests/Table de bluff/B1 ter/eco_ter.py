# -*- coding: utf-8 -*-
"""B1 ter - Modele economique horaire de la table de bluff (correctif K-64).

Reecriture du modele de B1 bis (reference/bis_7_economie.py + bis_7b_economie_complement.py) :
- memes hypotheses : chaque partie recoit une duree tiree du modele par phases et une issue tiree des simulations ;
  Economie V2 appliquee telle quelle au brut de l'heure (tranches + plafond de versement de 9 000) ; XP de participation
  a quatre tranches ; 10 s entre deux parties ;
- protection « B1bis » (compat=True) : reproduit EXACTEMENT l'ancien modele, defaut K-64 compris (les recompenses
  partagees echappent a O4r) : sert de temoin « avant » ;
- protections nouvelles : les partages sont traites comme les victoires (chaque beneficiaire « bat » chaque joueur
  qui ne recoit rien) ; plusieurs familles sont comparables (O4r etendu, O4r progressif, avance nette plafonnee,
  plafond horaire propre a la table) ;
- fenetre glissante de 60 min (les compteurs expirent), sessions de 1 h ou plus, changement de serveur, rotation
  de comptes nourriciers ;
- victoires « neutres » (arbitrage 4) : compteurs de victoires comptant pour les missions et series neutres.

AUCUNE valeur de l'Economie V2 n'est modifiee : les tranches et le plafond ci-dessous recopient EconomieConfig.
Hors du jeu : aucun acces a Roblox Studio, aucun profil, aucune donnee reelle."""
import math
import random
from collections import defaultdict, deque
from multiprocessing import Pool

from bluff import Regles, donner, jouer, fabrique, Adaptatif
from bis_sim import duree_partie

GRILLES = {"150/340/600": {2: 150, 3: 340, 4: 600}, "120/300/600": {2: 120, 3: 300, 4: 600}}
# configuration de travail du 17/12/2026 (hypotheses, non validees) : mort subite A, exclusion a 3 expirations cumulees
REGLES = dict(decideur="tournant", premier="tours", expiration="croire", ms="A", exclusion="3t")
ENTRE = 10          # s entre deux parties
XP_PAR_CREDIT = 0.2
FENETRE = 3600.0
CIBLE_BRUT = 6500   # cible d'equilibrage du protocole (§ 8.3) : Credits BRUTS par heure et par compte. Ce n'est PAS un plafond applique.
PLAFOND_V2 = 9000   # Economie V2 : plafond de VERSEMENT sur 60 min glissantes (applique par le serveur). Inchange.


def verse_cumule(brut):
    """Economie V2 (inchangee) : rendement decroissant par tranches marginales, puis plafond de versement."""
    t = 0.0
    for de, a, taux in ((0, 6000, 1), (6000, 10000, .5), (10000, 15000, .25), (15000, 1e18, .1)):
        if brut > de:
            t += (min(brut, a) - de) * taux
    return min(t, float(PLAFOND_V2))


def bareme_xp(k):  # XP de participation de la k-ieme partie de l'heure (1-indexee)
    return 25 if k <= 8 else 12 if k <= 14 else 5 if k <= 20 else 0


# ------------------------------------------------------------------ issues et durees simulees (moteur corrige)
def issue_de(res, rng, rythmes):
    g = res["gagnants"]
    issue = "nul" if res["nul"] else ("seul" if len(g) == 1 else "partage")
    return (issue, tuple(g), {ry: duree_partie(res, ry, rng) for ry in rythmes}, res.get("part_reste"))


def w_issue(args):
    noms, n, graine, rythmes, complices, regles = args
    R = Regles(n=n, **regles)
    rng = random.Random(graine ^ 0x77)
    res = jouer(R, donner(R, graine), noms, graine * 7, partie=graine, premier=graine % n, complices=complices)
    return issue_de(res, rng, rythmes)


def w_issues_serie(args):
    """Serie de K revanches avec des joueurs persistants (H6 apprend) ; on garde les parties a partir de `garder`."""
    noms, n, graine, rythmes, regles, K, garder = args
    R = Regles(n=n, **regles)
    rng = random.Random(graine ^ 0x77)
    agents = [fabrique(x) for x in noms]
    out = []
    for k in range(K):
        res = jouer(R, donner(R, graine * 11 + k), None, graine * 13 + k, partie=k, premier=k % n, agents=agents)
        for i, ag in enumerate(agents):
            if isinstance(ag, Adaptatif):
                ag.observer(res["hist"], i)
        if k >= garder:
            out.append(issue_de(res, rng, rythmes))
    return out


def echantillon(noms, n, N, rythmes=("typique", "rapide", "lent"), complices=None, graine0=0, regles=None, processus=12):
    regles = REGLES if regles is None else regles
    with Pool(processus) as p:
        return p.map(w_issue, [(noms, n, graine0 + i, rythmes, complices, regles) for i in range(N)], chunksize=64)


def echantillon_series(noms, n, N, rythmes=("typique", "rapide"), graine0=0, regles=None, K=10, garder=5, processus=12):
    """N series ; renvoie les issues des parties `garder`+1 a K (joueur adaptatif ayant deja appris)."""
    regles = REGLES if regles is None else regles
    with Pool(processus) as p:
        blocs = p.map(w_issues_serie, [(noms, n, graine0 + i, rythmes, regles, K, garder) for i in range(N)], chunksize=16)
    return [x for b in blocs for x in b]


# ------------------------------------------------------------------ etat glissant sur 60 min
class Etat:
    def __init__(self):
        self.ev = defaultdict(deque)    # (beneficiaire, perdant) -> (instant, Credits de base attribues « contre » ce perdant)
        self.tab = defaultdict(deque)   # compte -> (instant, Credits bruts recus de la table)

    @staticmethod
    def _p(dq, t):
        while dq and dq[0][0] <= t - FENETRE:
            dq.popleft()
        return dq

    def v(self, w, o, t):
        return len(self._p(self.ev[(w, o)], t))

    def cred(self, w, o, t):
        return sum(x[1] for x in self._p(self.ev[(w, o)], t))

    def table(self, w, t):
        return sum(x[1] for x in self._p(self.tab[w], t))


# ------------------------------------------------------------------ protections
def mult_rythme(prot, d, seuil):
    """Protection B : la recompense d'une partie plus courte que le seuil est proportionnelle a sa duree."""
    if prot == "aucune":
        return 1.0
    if prot == "A":
        return min(1.0, d / seuil)
    if prot == "B":
        return min(1.0, (d + ENTRE) / (seuil + ENTRE)) * 1.0
    raise ValueError(prot)


def mult_entente(spec, etat, t, w, perdants, g_w):
    """Multiplicateur anti-entente du beneficiaire w face aux joueurs qui ne recoivent rien.
    spec : "aucune" | "O4r:k:r:m" | "O4p:k:r1:r2:m" | "AN:X:m" (voir le rapport B1 ter, § K-64)."""
    if spec == "aucune" or not perdants:
        return 1.0
    ps = spec.split(":")
    kind = ps[0]
    if kind == "O4r":  # sens unique relatif : a partir de la k-ieme victoire, si elles font >= r des parties decidees -> x m
        k, r = int(ps[1]), float(ps[2])
        m = float(ps[3]) if len(ps) > 3 else 0.25
        ms = []
        for o in perdants:
            vw = etat.v(w, o, t) + 1  # cette recompense comprise
            vl = etat.v(o, w, t)
            ms.append(m if (vw >= k and vw / (vw + vl) >= r) else 1.0)
        return sum(ms) / len(ms)
    if kind == "O4p":  # sens unique progressif : meme principe, sans falaise (lineaire de 1 a m entre r1 et r2)
        k, r1, r2, m = int(ps[1]), float(ps[2]), float(ps[3]), float(ps[4])
        ms = []
        for o in perdants:
            vw = etat.v(w, o, t) + 1
            vl = etat.v(o, w, t)
            f = 1.0
            if vw >= k:
                rr = vw / (vw + vl)
                f = 1.0 if rr <= r1 else (m if rr >= r2 else 1.0 - (1.0 - m) * (rr - r1) / (r2 - r1))
            ms.append(f)
        return sum(ms) / len(ms)
    if kind == "AN":  # avance nette plafonnee : au-dela de X Credits d'avance sur un meme adversaire dans l'heure -> x m
        X, m = float(ps[1]), float(ps[2])
        comp = g_w / len(perdants)
        paye = 0.0
        for o in perdants:
            avance = etat.cred(w, o, t) - etat.cred(o, w, t)
            plein = max(0.0, min(comp, X - avance))
            paye += plein + m * (comp - plein)
        return paye / g_w if g_w else 1.0
    raise ValueError(spec)


def protection(nom, rythme="B", entente="aucune", partages=True, plafond=None, memoire="profil", compat=False):
    """plafond = (T, m) : au-dela de T Credits bruts recus de la table dans l'heure, les gains de la table sont multiplies par m.
    memoire : "profil" (les compteurs suivent le joueur) ou "serveur" (perdus en changeant de serveur).
    compat : reproduit l'ancien modele de B1 bis (partages hors protection ; dernier finaliste paye comme un vainqueur)."""
    return dict(nom=nom, rythme=rythme, entente=entente, partages=(partages and not compat), plafond=plafond, memoire=memoire, compat=compat)


# ------------------------------------------------------------------ une session de jeu
CLES = ("brut", "verse", "xp", "vict", "vict_plein", "vict_m1", "vict_m2", "serie_max", "serie_neutre", "glob", "partages",
        "partages_reduits", "perte_entente", "perte_plafond", "perte_rythme", "base")


def session(sc, grille, prot, rng, seuil, duree=3600.0, mesure=0.0):
    """Simule `duree` secondes ; les resultats portent sur les parties terminees apres `mesure` (regime etabli).
    Sieges 0..n-1. Renvoie un dictionnaire de listes par siege."""
    n = sc["n"]
    G = GRILLES[grille][n]
    t = 0.0
    r = {k: [0.0] * n for k in CLES}
    serie = [0] * n
    serie_n = [0] * n
    contributeurs = [set() for _ in range(n)]
    etat = Etat()
    comptes = list(range(n))   # identifiant du compte assis a chaque siege
    prochain = n
    instants = deque()         # instants des parties (XP de participation sur 60 min glissantes)
    nparties = 0
    jouees = 0
    touche = [False] * n
    motif = sc.get("motif")
    ech = sc.get("ech")
    saut = sc.get("saut")
    compat = prot["compat"]
    while True:
        if motif is not None:
            issue, gag, frac = motif[jouees % len(motif)]
            d = sc["duree"]
        else:
            issue, gag, dur, frac = ech[rng.randrange(len(ech))]
            d = dur[sc["rythme"]]
        if sc.get("attente"):
            d = max(d, sc["attente"])
        if t + d > duree:
            break
        t += d
        jouees += 1
        on = t > mesure
        while instants and instants[0] <= t - FENETRE:
            instants.popleft()
        instants.append(t)
        if on:
            nparties += 1
            for i in range(n):
                r["xp"][i] += bareme_xp(len(instants))
        gag = [sc["map"][x] for x in gag] if sc.get("map") else list(gag)
        m_r = mult_rythme(prot["rythme"], d, seuil)
        if issue == "seul" and (frac is None or compat):
            w = gag[0]
            battus = [o for o in range(n) if o != w]
            idw = comptes[w]
            ids = [comptes[o] for o in battus]
            m_c = mult_entente(prot["entente"], etat, t, idw, ids, float(G))
            gain = G * m_r * m_c
            m_p = 1.0
            if prot["plafond"]:
                T, mp = prot["plafond"]
                deja = etat.table(idw, t)
                plein = max(0.0, min(gain, T - deja))
                paye = plein + mp * (gain - plein)
                m_p = paye / gain if gain else 1.0
                gain = paye
            for o in ids:
                etat.ev[(idw, o)].append((t, G / len(ids)))
            etat.tab[idw].append((t, gain))
            reduit = m_c < 1.0 or m_p < 1.0
            serie[w] += 1
            if not reduit:
                serie_n[w] += 1
            for o in battus:
                serie[o] = 0
                serie_n[o] = 0
            nouveau = any(o not in contributeurs[w] for o in ids)
            contributeurs[w] |= set(ids)
            if on:
                r["brut"][w] += gain
                r["base"][w] += G
                r["vict"][w] += 1
                if m_r * m_c * m_p >= 1.0:
                    r["vict_plein"][w] += 1
                if not reduit:
                    r["vict_m1"][w] += 1
                    if m_r >= 1.0:
                        r["vict_m2"][w] += 1
                r["perte_rythme"][w] += G * (1 - m_r)
                r["perte_entente"][w] += G * m_r * (1 - m_c)
                r["perte_plafond"][w] += G * m_r * m_c * (1 - m_p)
                r["serie_max"][w] = max(r["serie_max"][w], serie[w])
                r["serie_neutre"][w] = max(r["serie_neutre"][w], serie_n[w])
                if nouveau:
                    r["glob"][w] += 1
                if reduit:
                    touche[w] = True
        elif issue in ("partage", "seul"):
            # recompense partagee (ou part du dernier finaliste, § 6.1 point 9) : jamais une victoire (T1)
            if issue == "seul":
                part = math.floor(G * frac)
            else:
                part = math.floor(G / len(gag)) if gag else 0
            perdants = [o for o in range(n) if o not in gag]
            ids_p = [comptes[o] for o in perdants]
            for w in gag:
                idw = comptes[w]
                m_c = 1.0
                if prot["partages"]:
                    m_c = mult_entente(prot["entente"], etat, t, idw, ids_p, float(part))
                gain = part * m_r * m_c
                m_p = 1.0
                if prot["plafond"]:
                    T, mp = prot["plafond"]
                    deja = etat.table(idw, t)
                    plein = max(0.0, min(gain, T - deja))
                    paye = plein + mp * (gain - plein)
                    m_p = paye / gain if gain else 1.0
                    gain = paye
                etat.tab[idw].append((t, gain))
                if on:
                    r["brut"][w] += gain
                    r["base"][w] += part
                    r["partages"][w] += 1
                    r["perte_rythme"][w] += part * (1 - m_r)
                    r["perte_entente"][w] += part * m_r * (1 - m_c)
                    r["perte_plafond"][w] += part * m_r * m_c * (1 - m_p)
                    if m_c < 1.0 or m_p < 1.0:
                        r["partages_reduits"][w] += 1
                        touche[w] = True
            if prot["partages"] and ids_p:
                for w in gag:  # enregistrement apres le calcul : tous les beneficiaires sont juges sur le meme etat
                    for o in ids_p:
                        etat.ev[(comptes[w], o)].append((t, part / len(ids_p)))
            for o in perdants:
                serie[o] = 0
                serie_n[o] = 0
        t += ENTRE
        if saut and jouees % saut["toutes"] == 0:
            t += saut["cout"]
            if saut["quoi"] == "serveur":
                if prot["memoire"] == "serveur":
                    etat = Etat()
            else:  # rotation : les sieges nourriciers recoivent de nouveaux comptes
                for s in saut["sieges"]:
                    comptes[s] = prochain
                    prochain += 1
    r["verse"] = [verse_cumule(b) for b in r["brut"]]
    r["xp"] = [r["xp"][i] + XP_PAR_CREDIT * r["verse"][i] for i in range(n)]
    r["parties"] = nparties
    r["touche"] = touche
    return r


def moyenne(sc, grille, prot, seuil, H=300, graine=1, duree=3600.0, mesure=0.0):
    """Moyenne de H sessions. Renvoie les moyennes par siege, l'intervalle a 95 % du brut, et la part d'heures touchees."""
    rng = random.Random(graine)
    n = sc["n"]
    acc = {k: [0.0] * n for k in CLES}
    carres = [0.0] * n
    touche = [0] * n
    parties = 0
    for _ in range(H):
        x = session(sc, grille, prot, rng, seuil, duree, mesure)
        parties += x["parties"]
        for k in CLES:
            for i in range(n):
                acc[k][i] += x[k][i]
        for i in range(n):
            carres[i] += x["brut"][i] ** 2
            touche[i] += x["touche"][i]
    out = {k: [v / H for v in acc[k]] for k in CLES}
    out["ic_brut"] = [1.96 * math.sqrt(max(0.0, carres[i] / H - out["brut"][i] ** 2) / H) if H > 1 else 0.0 for i in range(n)]
    out["heures_touchees"] = [touche[i] / H for i in range(n)]
    out["parties"] = parties / H
    return out


# ------------------------------------------------------------------ motifs d'abus (issues choisies par les complices)
def motif_fractions(n, fractions, longueur=120):
    """Suite deterministe d'issues respectant des proportions. `fractions` : liste de (poids, issue, beneficiaires) ou
    beneficiaires est une liste de tuples parcourue a tour de role. Les issues les moins frequentes passent en premier
    (un complice qui veut rester sous un taux rend des victoires AVANT d'en prendre)."""
    tot = float(sum(f[0] for f in fractions))
    cpt = [0] * len(fractions)
    tour = [0] * len(fractions)
    out = []
    ordre = sorted(range(len(fractions)), key=lambda i: fractions[i][0])  # de la plus rare a la plus frequente
    for k in range(1, longueur + 1):
        best = ordre[-1]
        for i in ordre[:-1]:  # une issue rare est jouee des qu'elle est « due » : le taux du principal ne depasse jamais sa cible
            if fractions[i][0] > 0 and cpt[i] < math.ceil(fractions[i][0] / tot * k - 1e-9):
                best = i
                break
        cpt[best] += 1
        _, issue, benefs = fractions[best]
        g = benefs[tour[best] % len(benefs)]
        tour[best] += 1
        out.append((issue, tuple(g), None))
    return out
