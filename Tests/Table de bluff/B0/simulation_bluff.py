"""Simulations d'equilibrage de la table de bluff (GRAND CASINO, lot B0, 16/12/2026).

Simulation hors jeu, en Python : aucun lien avec Roblox Studio, aucun profil, aucune donnee de joueur.
Regles du dossier du proprietaire (section 05) :
  - 2 a 4 joueurs, 5 cartes privees chacun, 3 tours de table, une carte par tour ;
  - l'auteur pose une carte face cachee et annonce une valeur (vraie ou fausse) ;
  - seul le joueur suivant decide : croire ou defier ;
  - verite crue : 0 ; verite defiee : +1 auteur ; bluff cru : +1 auteur (prive) ; bluff defie : +1 defieur ;
  - meilleur total gagnant, premiers ex aequo partagent.
Variantes etudiees (propositions, NON validees) : paquet de 52, scores reveles seulement en fin de partie,
valeur imposee par le croupier, paquet reduit de 24 cartes, 4 tours a deux joueurs, departage.

Usage : python simulation_bluff.py [nb_parties_par_cas]   (resultats dans resultats/)
"""
import json
import math
import os
import random
import statistics
import sys
from itertools import product

ICI = os.path.dirname(os.path.abspath(__file__))
SORTIE = os.path.join(ICI, "resultats")
SEED = 20261216

# --------------------------------------------------------------------------------------------
# Profils de joueurs
# --------------------------------------------------------------------------------------------
# p : tendance a bluffer ; q : tendance a defier ; compte : utilise le comptage des cartes ;
# adaptatif : estime les habitudes de chaque adversaire et y repond ; rang_bluff : "hasard" ou "plausible" ;
# remarque : probabilite de remarquer une annonce impossible (sans comptage complet).
PROFILS = {
    "debutant":    dict(nom="Débutant", p=0.15, q=0.20, compte=False, adaptatif=False, rang_bluff="hasard", remarque=0.5),
    "aleatoire":   dict(nom="Joueur aléatoire", p=0.50, q=0.50, compte=False, adaptatif=False, rang_bluff="hasard", remarque=0.0),
    "prudent":     dict(nom="Joueur prudent", p=0.15, q=0.25, compte=True, adaptatif=False, rang_bluff="plausible", seuil=0.60),
    "agressif":    dict(nom="Joueur agressif", p=0.35, q=0.60, compte=True, adaptatif=False, rang_bluff="hasard", remarque=1.0),
    "bluffeur":    dict(nom="Bluffeur régulier", p=0.70, q=0.30, compte=False, adaptatif=False, rang_bluff="plausible", remarque=0.5),
    "observateur": dict(nom="Observateur adaptatif", p=0.33, q=0.33, compte=True, adaptatif=True, rang_bluff="plausible"),
    "optimal":     dict(nom="Stratégie théorique (1/3, 1/3)", p=1 / 3, q=1 / 3, compte=False, adaptatif=False, rang_bluff="hasard", remarque=0.0),
    "expert":      dict(nom="Expert (équilibre + comptage)", p=1 / 3, q=1 / 3, compte=True, adaptatif=False, rang_bluff="plausible", expert=True),
    "optimal_n":   dict(nom="Équilibre ajusté au nombre de joueurs", p=None, q=None, compte=False, adaptatif=False, rang_bluff="hasard", remarque=0.0, ajuste=True),
}
ORDRE = list(PROFILS)

# --------------------------------------------------------------------------------------------
# Temps (secondes) : modele de duree d'une partie, a mesurer en B7
# --------------------------------------------------------------------------------------------
TEMPS = dict(
    presentation=4.0,       # croupier : presentation des joueurs
    distribution_carte=0.25,  # par carte distribuee
    pose=1.2,               # carte posee face cachee + bulle d'annonce
    croire=1.5,             # resolution "je te crois"
    defi=3.0,               # retournement synchronise + annonce du point
    fin_tour=2.0,           # mise a jour des scores publics
    resultat=8.0,           # ecran de resultat
    annonce_moy=7.0, annonce_max=20.0,   # reflexion de l'auteur (minuteur propose : 20 s)
    decision_moy=5.0, decision_max=15.0,  # reflexion du joueur suivant (minuteur propose : 15 s)
)


def duree_reflexion(rng, moyenne, maximum, rapide=False):
    if rapide:
        return 1.0 + rng.random() * 1.0
    x = rng.lognormvariate(math.log(moyenne) - 0.18, 0.6)
    return max(1.5, min(maximum, x))


# --------------------------------------------------------------------------------------------
# Moteur d'une partie
# --------------------------------------------------------------------------------------------
class Options:
    def __init__(self, rangs=8, tours=3, revelation="tour", valeur_imposee=False, departage=False, risque=0):
        self.rangs = rangs                  # 8 = paquet de 32 (7 a As) ; 13 = 52 cartes ; 6 = 24 cartes
        self.tours = tours
        self.revelation = revelation        # "tour" (dossier) ou "fin" (scores publics en fin de partie)
        self.valeur_imposee = valeur_imposee
        self.departage = departage          # departage des ex aequo : defis reussis, puis bluffs demasques subis
        self.risque = risque                # 1 : bluff demasque = -1 auteur ; faux defi = -1 defieur (jamais sous 0)


def comb(n, k):
    if k < 0 or n < 0 or k > n:
        return 0
    return math.comb(n, k)


class Joueur:
    def __init__(self, cle, rng, n=2, risque=0):
        self.cle = cle
        self.pf = PROFILS[cle]
        self.rng = rng
        self.main = []
        self.score = 0
        self.joues = []          # cartes jouees par ce joueur (il les connait)
        self.defis_reussis = 0
        self.bluffs_demasques = 0
        # modele des adversaires (observateur) : alpha/beta pour p (bluff) et q (defi)
        self.modele = {}
        self.n = n
        self.risque = risque
        w = 1.0 / (n - 1)          # poids d'un point donne a UN adversaire parmi n-1
        r = risque
        self.q_eq = 1.0 / (2 + w + r + r * w)                 # defi d'equilibre
        self.p_eq = (w + r) / (1 + r + 2 * w + r * w)          # bluff d'equilibre
        self.seuil_defi = self.p_eq                           # defier si P(bluff) depasse ce seuil
        self.seuil_bluff = self.q_eq                          # bluffer si P(defi) est sous ce seuil

    def estime(self, autre, quoi):
        a, b = self.modele.get((autre, quoi), (2.0, 4.0))
        return a / (a + b)

    def apprend(self, autre, quoi, oui):
        a, b = self.modele.get((autre, quoi), (2.0, 4.0))
        self.modele[(autre, quoi)] = (a + (1 if oui else 0), b + (0 if oui else 1))


def jouer_partie(cles, opts, rng, rapide=False, depart=0):
    n = len(cles)
    R = opts.rangs
    paquet = [r for r in range(R) for _ in range(4)]
    rng.shuffle(paquet)
    js = [Joueur(c, rng, n, opts.risque) for c in cles]
    for i, j in enumerate(js):
        j.main = paquet[i * 5:(i + 1) * 5]
    reveles = []                         # rangs reveles publiquement (defis)
    duree = TEMPS["presentation"] + TEMPS["distribution_carte"] * 5 * n
    evenements = []
    imposee = rng.randrange(R)
    for tour in range(opts.tours):
        acceptes_tour = []               # (auteur, etait_bluff) des annonces crues ce tour
        for k in range(n):
            ia = (depart + k) % n
            idd = (ia + 1) % n
            A, D = js[ia], js[idd]
            # ---- annonce
            carte_i, annonce, bluff = choisir_annonce(A, D, ia, idd, js, reveles, opts, imposee)
            carte = A.main.pop(carte_i)
            A.joues.append(carte)
            duree += duree_reflexion(rng, TEMPS["annonce_moy"], TEMPS["annonce_max"], rapide) + TEMPS["pose"]
            # ---- decision
            defi = choisir_decision(D, A, ia, idd, annonce, js, reveles, opts)
            duree += duree_reflexion(rng, TEMPS["decision_moy"], TEMPS["decision_max"], rapide)
            if defi:
                reveles.append(carte)
                duree += TEMPS["defi"]
                if bluff:
                    D.score += 1
                    D.defis_reussis += 1
                    A.bluffs_demasques += 1
                    A.score = max(0, A.score - opts.risque)
                else:
                    A.score += 1
                    D.score = max(0, D.score - opts.risque)
                # tout le monde observe le resultat d'un defi
                for o in js:
                    if o is not A:
                        o.apprend(ia, "p", bluff)
            else:
                duree += TEMPS["croire"]
                if bluff:
                    A.score += 1
                acceptes_tour.append((ia, bluff))
            for o in js:
                if o is not D:
                    o.apprend(idd, "q", defi)
            evenements.append((tour, ia, idd, carte, annonce, bluff, defi))
            if opts.valeur_imposee:
                imposee = (imposee + 1) % R
        duree += TEMPS["fin_tour"]
        # revelation des scores publics en fin de tour : chaque auteur annonce une fois par tour,
        # donc l'ecart de score revele si son annonce crue etait un bluff
        if opts.revelation == "tour":
            for (ia, bl) in acceptes_tour:
                for o in js:
                    if js.index(o) != ia:
                        o.apprend(ia, "p", bl)
    duree += TEMPS["resultat"]
    scores = [j.score for j in js]
    meilleur = max(scores)
    gagnants = [i for i, s in enumerate(scores) if s == meilleur]
    if opts.departage and len(gagnants) > 1:
        cle1 = max(js[i].defis_reussis for i in gagnants)
        gagnants = [i for i in gagnants if js[i].defis_reussis == cle1]
        if len(gagnants) > 1:
            cle2 = min(js[i].bluffs_demasques for i in gagnants)
            gagnants = [i for i in gagnants if js[i].bluffs_demasques == cle2]
    return dict(scores=scores, gagnants=gagnants, duree=duree, evenements=evenements, nul=(meilleur == 0))


def inconnues_pour(obs, js, reveles, R):
    """Nombre de copies de chaque rang que l'observateur ne peut pas localiser."""
    m = [4] * R
    for c in obs.main:
        m[c] -= 1
    # cartes connues de l'observateur : les siennes deja jouees, plus les cartes revelees des autres
    # (une carte revelee qu'il a lui-meme jouee n'est comptee qu'une fois)
    connues = list(obs.joues)
    reste = list(reveles)
    for c in obs.joues:
        if c in reste:
            reste.remove(c)
    for c in connues + reste:
        m[c] -= 1
    return [max(0, x) for x in m]


def inconnues_publiques(reveles, R):
    m = [4] * R
    for c in reveles:
        m[c] -= 1
    return m


def proba_bluff(obs, auteur_i, annonce, js, reveles, opts, p_prior):
    R = opts.rangs
    m = inconnues_pour(obs, js, reveles, R)
    U = sum(m)
    if m[annonce] <= 0:
        return 1.0
    if U <= 0:
        return p_prior
    if opts.valeur_imposee:
        # l'auteur doit annoncer la valeur imposee : verite seulement s'il la possede
        h = len(js[auteur_i].main) + 1
        p_tient = 1 - comb(U - m[annonce], h) / max(1, comb(U, h))
        # s'il la tient, il dit vrai (sauf bluff volontaire rare) ; sinon il bluffe forcement
        return max(0.0, min(1.0, 1 - p_tient * (1 - 0.1)))
    vrai = (1 - p_prior) * m[annonce] / U
    faux = p_prior / (R - 1)
    return faux / (faux + vrai)


def choisir_annonce(A, D, ia, idd, js, reveles, opts, imposee):
    rng, pf, R = A.rng, A.pf, opts.rangs
    main = A.main
    if opts.valeur_imposee == 2:
        # variante V2b : le croupier propose deux valeurs, l'auteur annonce l'une des deux
        choix = [imposee, (imposee + 1) % R]
        pub = inconnues_publiques(reveles, R)
        idx = [i for i, c in enumerate(main) if c in choix]
        p = pf["p"] if pf["p"] is not None else A.p_eq
        if idx and rng.random() >= p * 0.6:
            i = idx[0]
            if pf.get("compte"):
                # verite avec la valeur qui parait la moins probable (appat a defi)
                i = min(idx, key=lambda k: pub[main[k]])
            return i, main[i], False
        autres = [i for i, c in enumerate(main) if c not in choix] or list(range(len(main)))
        i = rng.choice(autres)
        if pf["rang_bluff"] == "plausible":
            annonce = max(choix, key=lambda r: (pub[r] - main.count(r), rng.random()))
        else:
            annonce = rng.choice(choix)
        return i, annonce, main[i] != annonce
    if opts.valeur_imposee:
        idx = [i for i, c in enumerate(main) if c == imposee]
        if idx:
            # verite possible ; un bluffeur peut quand meme jouer une autre carte
            if rng.random() < (pf["p"] if pf["p"] is not None else A.p_eq) * 0.3:
                autres = [i for i, c in enumerate(main) if c != imposee]
                if autres:
                    return rng.choice(autres), imposee, True
            return idx[0], imposee, False
        return rng.randrange(len(main)), imposee, True
    # tendance a bluffer
    p = pf["p"]
    if pf.get("ajuste") or pf.get("expert"):
        p = A.p_eq
    if pf.get("adaptatif"):
        q_est = A.estime(idd, "q")
        p = 0.85 if q_est < A.seuil_bluff - 0.04 else (0.10 if q_est > A.seuil_bluff + 0.06 else A.p_eq)
        if rng.random() < 0.10:
            p = 0.5
    bluff = rng.random() < p
    pub = inconnues_publiques(reveles, R)
    if not bluff:
        if pf.get("adaptatif") or pf.get("expert"):
            # verite : jouer la carte dont la valeur parait la moins probable (appat a defi)
            i = min(range(len(main)), key=lambda i: (pub[main[i]], rng.random()))
            if A.estime(idd, "q") < A.seuil_bluff or pf.get("expert"):
                i = rng.randrange(len(main))
        else:
            i = rng.randrange(len(main))
        return i, main[i], False
    i = rng.randrange(len(main))
    carte = main[i]
    candidats = [r for r in range(R) if r != carte]
    if pf["rang_bluff"] == "plausible":
        # eviter une valeur que le joueur suivant pourrait savoir impossible (vue publique + propre main)
        mien = [4 - pub[r] for r in range(R)]
        poids = []
        for r in candidats:
            visibles = pub[r] - main.count(r)
            poids.append(max(0, visibles) ** 2 + 0.01)
        annonce = rng.choices(candidats, weights=poids)[0]
    else:
        annonce = rng.choice(candidats)
    return i, annonce, True


def choisir_decision(D, A, ia, idd, annonce, js, reveles, opts):
    rng, pf = D.rng, D.pf
    m = inconnues_pour(D, js, reveles, opts.rangs)
    certain = m[annonce] <= 0
    if certain:
        if pf.get("compte") or rng.random() < pf.get("remarque", 0.0):
            return True
    if pf.get("adaptatif"):
        p_est = D.estime(ia, "p")
        pb = proba_bluff(D, ia, annonce, js, reveles, opts, p_est)
        if rng.random() < 0.05:
            return rng.random() < 0.5
        return pb > D.seuil_defi
    if pf.get("expert"):
        pb = proba_bluff(D, ia, annonce, js, reveles, opts, D.p_eq)
        # meme frequence moyenne de defi que l'equilibre, mais orientee par le comptage
        return rng.random() < min(1.0, D.q_eq * pb / max(0.05, D.p_eq))
    if pf.get("seuil"):
        pb = proba_bluff(D, ia, annonce, js, reveles, opts, 0.30)
        return pb > pf["seuil"]
    if pf.get("ajuste"):
        return rng.random() < D.q_eq
    return rng.random() < pf["q"]


# --------------------------------------------------------------------------------------------
# Campagnes
# --------------------------------------------------------------------------------------------
def campagne_duels(opts, N, rng, profils=ORDRE):
    """Duels a 2 joueurs, chaque profil contre chaque profil, places alternees."""
    tab = {}
    for a in profils:
        for b in profils:
            pa = 0.0
            nuls = 0
            egal = 0
            for g in range(N):
                cles = [a, b] if g % 2 == 0 else [b, a]
                r = jouer_partie(cles, opts, rng, depart=0)
                ia = 0 if g % 2 == 0 else 1
                if ia in r["gagnants"]:
                    pa += 1 / len(r["gagnants"])
                if len(r["gagnants"]) > 1:
                    egal += 1
                if r["nul"]:
                    nuls += 1
            tab[(a, b)] = dict(victoire=pa / N, egalites=egal / N, nuls=nuls / N)
    return tab


def campagne_tables(opts, n, N, rng, profils=ORDRE):
    """Tables de n joueurs aux profils tires au hasard ; resultats par profil et par place."""
    par_profil = {p: dict(parties=0, part=0.0, seul=0, score=0) for p in profils}
    par_place = [dict(part=0.0, parties=0) for _ in range(n)]
    egal, nuls, durees, scores_max = 0, 0, [], []
    for g in range(N):
        cles = [rng.choice(profils) for _ in range(n)]
        r = jouer_partie(cles, opts, rng, depart=0)
        durees.append(r["duree"])
        scores_max.append(max(r["scores"]))
        if len(r["gagnants"]) > 1:
            egal += 1
        if r["nul"]:
            nuls += 1
        for i, c in enumerate(cles):
            d = par_profil[c]
            d["parties"] += 1
            d["score"] += r["scores"][i]
            if i in r["gagnants"]:
                d["part"] += 1 / len(r["gagnants"])
                if len(r["gagnants"]) == 1:
                    d["seul"] += 1
            par_place[i]["parties"] += 1
            if i in r["gagnants"]:
                par_place[i]["part"] += 1 / len(r["gagnants"])
    return dict(
        profils={p: dict(victoire=v["part"] / max(1, v["parties"]), victoire_seul=v["seul"] / max(1, v["parties"]),
                         score_moyen=v["score"] / max(1, v["parties"]), parties=v["parties"]) for p, v in par_profil.items()},
        places=[v["part"] / max(1, v["parties"]) for v in par_place],
        egalites=egal / N, nuls=nuls / N,
        duree=dict(moyenne=statistics.mean(durees), p10=sorted(durees)[N // 10], p90=sorted(durees)[9 * N // 10]),
        score_gagnant_moyen=statistics.mean(scores_max),
    )


def campagne_seul_contre(opts, n, N, rng, heros, adversaire):
    """Un joueur 'heros' contre n-1 joueurs du profil 'adversaire' ; place du heros tournante."""
    part = 0.0
    for g in range(N):
        place = g % n
        cles = [adversaire] * n
        cles[place] = heros
        r = jouer_partie(cles, opts, rng, depart=0)
        if place in r["gagnants"]:
            part += 1 / len(r["gagnants"])
    return part / N


def durees_rapides(opts, n, N, rng):
    d = [jouer_partie(["aleatoire"] * n, opts, rng, rapide=True)["duree"] for _ in range(N)]
    return statistics.mean(d)


def theorie():
    """Verification analytique du taux 1/3 (jeu a somme nulle sur l'ecart de points entre auteur et suivant)."""
    # gain relatif de l'auteur : verite -> q ; bluff -> (1-q) - q
    # equilibre : q = 1 - 2q -> q = 1/3 ; cote suivant : -p = 2p - 1 -> p = 1/3 ; valeur = +1/3 par annonce
    lignes = []
    for p, q in [(1 / 3, 1 / 3), (0.5, 0.5), (0.15, 0.2), (0.7, 0.3), (1 / 3, 0.5), (0.5, 1 / 3)]:
        ev = (1 - p) * q + p * (1 - 2 * q)
        lignes.append(dict(p=round(p, 3), q=round(q, 3), ecart_moyen_auteur=round(ev, 4)))
    # equilibre quand un point donne au joueur suivant ne pese que w = 1/(n-1) (un adversaire parmi n-1)
    equilibres = []
    for n in (2, 3, 4):
        for r in (0, 1):
            w = 1.0 / (n - 1)
            q = 1.0 / (2 + w + r + r * w)
            p = (w + r) / (1 + r + 2 * w + r * w)
            # points moyens gagnes par un auteur qui bluffe une fois sur deux, quel que soit le suivant (r = 0)
            equilibres.append(dict(joueurs=n, risque=r, bluff=round(p, 3), defi=round(q, 3)))
    return dict(deux_joueurs=lignes, equilibres=equilibres)


def exemples(rng):
    """Parties completes commentees (2, 3 et 4 joueurs)."""
    noms_rangs = ["7", "8", "9", "10", "Valet", "Dame", "Roi", "As"]
    sortie = []
    for cles in (["observateur", "bluffeur"], ["prudent", "agressif", "observateur"], ["debutant", "bluffeur", "observateur", "expert"]):
        r = jouer_partie(cles, Options(), rng)
        lignes = []
        for (tour, ia, idd, carte, annonce, bluff, defi) in r["evenements"]:
            lignes.append(dict(tour=tour + 1, auteur=ia, suivant=idd, carte=noms_rangs[carte], annonce=noms_rangs[annonce],
                               bluff=bluff, defi=defi))
        sortie.append(dict(joueurs=[PROFILS[c]["nom"] for c in cles], coups=lignes, scores=r["scores"],
                           gagnants=r["gagnants"], duree=round(r["duree"])))
    return sortie


def main():
    N = int(sys.argv[1]) if len(sys.argv) > 1 else 3000
    rng = random.Random(SEED)
    os.makedirs(SORTIE, exist_ok=True)
    res = dict(N=N, graine=SEED, profils={k: v["nom"] for k, v in PROFILS.items()}, temps=TEMPS, theorie=theorie())
    variantes = {
        "V0_dossier_32": Options(),
        "V0b_paquet_52": Options(rangs=13),
        "V1_scores_fin": Options(revelation="fin"),
        "V2_valeur_imposee": Options(valeur_imposee=True),
        "V3_departage": Options(departage=True),
        "V4_paquet_24": Options(rangs=6),
        "V6_risque": Options(risque=1),
        "V7_imposee_risque": Options(valeur_imposee=True, risque=1),
        "V2b_deux_valeurs": Options(valeur_imposee=2),
        "V2b_deux_valeurs_departage": Options(valeur_imposee=2, departage=True),
    }
    res["variantes"] = {}
    for nom, o in variantes.items():
        print("variante", nom, flush=True)
        v = {}
        duels = campagne_duels(o, max(200, N // 5), rng)
        v["duels"] = {f"{a}|{b}": x for (a, b), x in duels.items()}
        for n in (2, 3, 4):
            v[f"tables_{n}"] = campagne_tables(o, n, N, rng)
        v["contre_aleatoires"] = {h: {n: campagne_seul_contre(o, n, max(300, N // 4), rng, h, "aleatoire") for n in (2, 3, 4)}
                                  for h in ("aleatoire", "optimal", "optimal_n", "expert", "observateur", "prudent", "debutant", "bluffeur", "agressif")}
        v["contre_experts"] = {h: {n: campagne_seul_contre(o, n, max(300, N // 4), rng, h, "expert") for n in (2, 4)}
                               for h in ("aleatoire", "observateur", "optimal", "optimal_n")}
        res["variantes"][nom] = v
    # 4 tours a deux joueurs (proposition)
    o4 = Options(tours=4)
    res["V5_quatre_tours_2j"] = campagne_tables(o4, 2, N, rng)
    res["durees_rapides"] = {n: durees_rapides(Options(), n, 500, rng) for n in (2, 3, 4)}
    res["exemples"] = exemples(random.Random(SEED + 7))
    with open(os.path.join(SORTIE, "equilibrage.json"), "w", encoding="utf-8") as f:
        json.dump(res, f, ensure_ascii=False, indent=1)
    print("ok", os.path.join(SORTIE, "equilibrage.json"))


if __name__ == "__main__":
    main()
