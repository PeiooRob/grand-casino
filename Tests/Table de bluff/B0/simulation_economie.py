"""Simulations economiques et de frequentation de la table de bluff (GRAND CASINO, lot B0, 16/12/2026).

Hors jeu : aucun lien avec Roblox Studio, aucun profil, aucune donnee de joueur.
Les montants sont des PROPOSITIONS a valider (aucune valeur de l'Economie V2 n'est modifiee).
Parametres repris de ReplicatedStorage.EconomieConfig (lecture de la copie Scripts/, version 517) :
  rendement decroissant (fenetre 60 min, tranches 6000/10000/15000, plafond 9000), XP_PAR_CREDIT 0,2,
  categorie "cartes" 100 a 600, objectifs horaires 2000 a 8000 ; CasinoConfig : XP pour passer un niveau
  100 + 25 x (niveau - 1), XP de temps actif 15 par 5 min (180 par heure au plus), premiere victoire du jour 50.
Durees de partie : resultats de simulation_bluff.py (resultats/equilibrage.json), hors attente.

Usage : python simulation_economie.py
"""
import json
import math
import os
import random
import statistics

ICI = os.path.dirname(os.path.abspath(__file__))
SORTIE = os.path.join(ICI, "resultats")
SEED = 1612

TRANCHES = [(0, 6000, 1.0), (6000, 10000, 0.5), (10000, 15000, 0.25), (15000, math.inf, 0.10)]
PLAFOND = 9000
FENETRE = 3600
XP_PAR_CREDIT = 0.2


def verse_cumule(b):
    t = 0.0
    for de, a, taux in TRANCHES:
        if b <= de:
            break
        t += (min(b, a) - de) * taux
    return t


class Rendement:
    """Fenetre glissante de 60 min (simplifiee a la seconde)."""
    def __init__(self):
        self.e = []   # (temps, brut, verse)

    def verser(self, t, g):
        self.e = [x for x in self.e if t - x[0] < FENETRE]
        B = sum(x[1] for x in self.e)
        V = sum(x[2] for x in self.e)
        theorique = math.floor(verse_cumule(B + g) - verse_cumule(B) + 0.5)
        v = max(0, min(theorique, PLAFOND - V))
        self.e.append((t, g, v))
        return v


def xp_pour_passer(n):
    return 100 + 25 * (n - 1)


def niveau_depuis_xp(xp_total):
    n = 1
    while xp_total >= xp_pour_passer(n) and n < 100:
        xp_total -= xp_pour_passer(n)
        n += 1
    return n


# ---- options de recompense (propositions) ----
OPTIONS = {
    "E1_fixe_300": dict(nom="300 Crédits au vainqueur, quel que soit le nombre de joueurs", credits=lambda n: 300),
    "E2_150_par_joueur": dict(nom="150 Crédits × nombre de joueurs (300, 450, 600)", credits=lambda n: 150 * n),
    "E3_100n_plus_100": dict(nom="100 × joueurs + 100 (300, 400, 500)", credits=lambda n: 100 * n + 100),
}
XP_PARTICIPATION = 10     # par annonce resolue jouee soi-meme (3 par partie complete) : proposition
XP_BONUS_TEMPS_ACTIF = (15, 300, 180)   # 15 XP / 5 min, 180 / h au plus (CasinoConfig.XP_BONUS)


def session(minutes, n, p_victoire, opt, duree_partie, attente, rng, entente=False):
    """Une session continue a une table de n joueurs. Renvoie credits verses, bruts, XP, parties."""
    rd = Rendement()
    t = 0.0
    credits = brut = xp = parties = victoires = 0
    xp_temps = 0
    while True:
        d = duree_partie + attente
        if t + d > minutes * 60:
            break
        t += d
        parties += 1
        r = opt["credits"](n)
        gagne = rng.random() < p_victoire
        xp += 3 * XP_PARTICIPATION
        if gagne:
            victoires += 1
            # egalites : integrees dans p_victoire (part moyenne) ; on verse la part entiere ici
            brut += r
            v = rd.verser(t, r)
            credits += v
            xp += math.floor(r * XP_PAR_CREDIT * (v / r if r else 0) + 0.5)
    xp_temps = min(int(minutes * 60 // XP_BONUS_TEMPS_ACTIF[1]) * XP_BONUS_TEMPS_ACTIF[0], math.ceil(minutes / 60) * XP_BONUS_TEMPS_ACTIF[2])
    xp += xp_temps + (50 if victoires else 0)
    return dict(credits=credits, brut=brut, xp=xp, parties=parties, victoires=victoires)


def campagne_economie(eq):
    rng = random.Random(SEED)
    V0 = eq["variantes"]["V0_dossier_32"]
    durees = {n: V0[f"tables_{n}"]["duree"]["moyenne"] for n in (2, 3, 4)}
    rapides = {int(k): v for k, v in eq["durees_rapides"].items()}
    profils = {
        "moyen": {n: 1.0 / n for n in (2, 3, 4)},
        "fort (observateur)": {n: V0[f"tables_{n}"]["profils"]["observateur"]["victoire"] for n in (2, 3, 4)},
        "débutant": {n: V0[f"tables_{n}"]["profils"]["debutant"]["victoire"] for n in (2, 3, 4)},
    }
    ATTENTE = 20.0   # entre deux parties a la meme table (Rejouer, Pret, decompte) : hypothese
    res = {"durees_partie": durees, "attente_entre_parties": ATTENTE, "options": {}}
    for ok, opt in OPTIONS.items():
        tab = {}
        for pn, pv in profils.items():
            for n in (2, 3, 4):
                for minutes in (15, 30, 60, 120):
                    xs = [session(minutes, n, pv[n], opt, durees[n], ATTENTE, rng) for _ in range(400)]
                    cr = sorted(x["credits"] for x in xs)
                    xp = statistics.mean(x["xp"] for x in xs)
                    tab[f"{pn}|{n}|{minutes}"] = dict(
                        credits_moy=round(statistics.mean(cr)), credits_p10=cr[len(cr) // 10], credits_p90=cr[9 * len(cr) // 10],
                        xp_moy=round(xp), niveau_depuis_1=niveau_depuis_xp(xp), parties=round(statistics.mean(x["parties"] for x in xs), 1))
        res["options"][ok] = dict(nom=opt["nom"], tableau=tab)
    # ententes entre amis (deux comptes qui se laissent gagner a tour de role, parties les plus rapides)
    ent = {}
    for ok, opt in OPTIONS.items():
        for n in (2, 4):
            d = rapides[n]
            for mit, (dmin, nom) in {"aucune": (0, "aucune mesure"), "duree_min": (90 + 30 * (n - 2), "durée minimale payante de 90 s à 2 joueurs (+30 s par joueur)")}.items():
                xs = [session(60, n, 1.0 / n, opt, max(d, dmin), 8.0, rng, entente=True) for _ in range(300)]
                ent[f"{ok}|{n}|{mit}"] = dict(credits=round(statistics.mean(x["credits"] for x in xs)),
                                              brut=round(statistics.mean(x["brut"] for x in xs)),
                                              parties=round(statistics.mean(x["parties"] for x in xs)), mesure=nom)
    res["ententes_1h"] = ent
    # reference : jeu honnete a 2, 1 h, moyen
    return res


# --------------------------------------------------------------------------------------------
# Frequentation : simulation a evenements (pas de 1 s) sur 8 h
# --------------------------------------------------------------------------------------------
def campagne_frequentation(durees):
    rng = random.Random(SEED + 1)
    res = {}
    for N in (1, 2, 5, 10, 20, 40, 60, 80):
        for f in (0.10, 0.25):
            for T in (1, 2, 3, 4, 6):
                for pol in ("dispersion", "priorite"):
                    for notif in (False, True):
                        if pol == "dispersion" and notif:
                            continue
                        r = frequentation(N, f, T, pol, notif, durees, rng)
                        res[f"{N}|{f}|{T}|{pol}|{int(notif)}"] = r
    return res


def frequentation(N, f, T, politique, notification, durees, rng, heures=8):
    # chaque joueur alterne "ailleurs" et "session de bluff" ; f = part du temps qu'il souhaite passer au bluff
    SESSION_MOY = 3.0      # parties par session (rejouer avec probabilite 2/3)
    duree_session = SESSION_MOY * 180
    taux = f / ((1 - f) * duree_session)   # entrees par seconde depuis "ailleurs"
    PATIENCE = 120.0       # attente moyenne tolérée seul à une table
    etat = ["ailleurs"] * N
    table_de = [None] * N
    tables = [dict(assis=[], phase="attente", fin=0.0, pret={}, decompte=None) for _ in range(T)]
    attente_debut = [0.0] * N
    patience = [0.0] * N
    attentes, abandons, parties, joueurs_partie, seul_temps = [], 0, 0, [], 0.0
    dernier_appel = -999.0
    total = heures * 3600
    t = 0.0
    while t < total:
        t += 1.0
        # notification discrete : une table attend depuis plus de 20 s avec 1 joueur
        bonus = 1.0
        if notification:
            for tb in tables:
                if tb["phase"] == "attente" and len(tb["assis"]) == 1 and t - attente_debut[tb["assis"][0]] > 20 and t - dernier_appel > 180:
                    dernier_appel = t
            if t - dernier_appel < 30:
                bonus = 3.0
        for i in range(N):
            if etat[i] == "ailleurs" and rng.random() < taux * bonus:
                # choisir une table
                libres = [k for k, tb in enumerate(tables) if tb["phase"] != "jeu" and len(tb["assis"]) < 4]
                if not libres:
                    continue
                if politique == "priorite":
                    occ = [k for k in libres if tables[k]["assis"]]
                    k = max(occ, key=lambda k: len(tables[k]["assis"])) if occ else libres[0]
                else:
                    k = rng.choice(libres)
                tables[k]["assis"].append(i)
                etat[i] = "assis"
                table_de[i] = k
                attente_debut[i] = t
                patience[i] = rng.expovariate(1.0 / PATIENCE)
                tables[k]["pret"][i] = t + rng.uniform(4, 15)
        for k, tb in enumerate(tables):
            n = len(tb["assis"])
            if tb["phase"] == "jeu":
                if t >= tb["fin"]:
                    parties += 1
                    joueurs_partie.append(len(tb["assis"]))
                    restent = []
                    for i in tb["assis"]:
                        if rng.random() < 2 / 3:
                            restent.append(i)
                            attente_debut[i] = t
                            patience[i] = rng.expovariate(1.0 / PATIENCE)
                            tb["pret"][i] = t + rng.uniform(4, 15)
                        else:
                            etat[i] = "ailleurs"
                            table_de[i] = None
                    tb["assis"] = restent
                    tb["phase"] = "attente"
                    tb["decompte"] = None
                continue
            if n == 1:
                seul_temps += 1
                i = tb["assis"][0]
                if t - attente_debut[i] > patience[i]:
                    abandons += 1
                    tb["assis"] = []
                    etat[i] = "ailleurs"
                    table_de[i] = None
                    tb["pret"].pop(i, None)
                continue
            if n >= 2:
                tous_prets = all(tb["pret"].get(i, 1e9) <= t for i in tb["assis"])
                if n == 4 and tb["decompte"] is None:
                    tb["decompte"] = t + 10
                if tous_prets or (n == 4 and tb["decompte"] is not None and t >= tb["decompte"]):
                    for i in tb["assis"]:
                        attentes.append(t - attente_debut[i])
                        etat[i] = "jeu"
                    tb["phase"] = "jeu"
                    tb["fin"] = t + durees[n] + 8
    jph = parties / heures
    return dict(
        parties_par_heure=round(jph, 1),
        attente_moy=round(statistics.mean(attentes), 1) if attentes else None,
        attente_p90=round(sorted(attentes)[9 * len(attentes) // 10], 1) if attentes else None,
        abandons_par_heure=round(abandons / heures, 1),
        joueurs_par_partie=round(statistics.mean(joueurs_partie), 2) if joueurs_partie else None,
        part_temps_seul=round(seul_temps / (total * T), 3),
    )


def main():
    with open(os.path.join(SORTIE, "equilibrage.json"), encoding="utf-8") as fh:
        eq = json.load(fh)
    res = campagne_economie(eq)
    durees = {n: eq["variantes"]["V0_dossier_32"][f"tables_{n}"]["duree"]["moyenne"] for n in (2, 3, 4)}
    print("economie ok", flush=True)
    res["frequentation"] = campagne_frequentation(durees)
    with open(os.path.join(SORTIE, "economie_frequentation.json"), "w", encoding="utf-8") as fh:
        json.dump(res, fh, ensure_ascii=False, indent=1)
    print("ok", os.path.join(SORTIE, "economie_frequentation.json"))


if __name__ == "__main__":
    main()
