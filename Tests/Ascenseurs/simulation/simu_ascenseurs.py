"""Simulation a evenements discrets des ascenseurs collectifs (option C) - modele, pas un essai reel.
Regles du plan (D-76) : 2 ascenseurs, une cabine par etage (0..4), 9 places, annonce 2,5 s apres le
premier choix, fermeture 0,8 s, depart instantane vers le transit (un transit par destination),
trajet 1,5 s + 0,6 s par etage, arrivee : attente au plus 4 s si la cabine d'arrivee est pleine, puis
repli sur le palier ; reouverture 0,8 s. Hypotheses de comportement : entree dans la cabine 0,5 s par
joueur (une file par porte), choix 1 a 3 s apres l'entree, sortie de la cabine d'arrivee 1,5 a 3 s.
"""
import random, statistics, heapq, sys

OUVERTURE, ANNONCE, FERMETURE, ARRIVEE = 0.8, 2.5, 0.8, 0.3
CAP, ATTENTE_MAX = 9, 4.0

def trajet(a, b):
    return 1.5 + 0.6 * abs(a - b)

def simuler(n_bas, n_haut=0, seed=0, refus=0.10, poids=(0.40, 0.25, 0.20, 0.15)):
    rnd = random.Random(seed)
    joueurs = []
    for i in range(n_bas):
        dest = rnd.choices([1, 2, 3, 4], poids)[0]
        joueurs.append(dict(dep=0, dest=dest, asc=i % 2, refuse=rnd.random() < refus, t0=0.0))
    for i in range(n_haut):
        dep = rnd.choice([1, 2, 3, 4])
        joueurs.append(dict(dep=dep, dest=0, asc=i % 2, refuse=False, t0=0.0))
    # file d'attente par cabine (asc, niveau)
    files = {}
    for j in joueurs:
        files.setdefault((j["asc"], j["dep"]), []).append(j)
    occupants_arrivee = {}   # (asc, niv) -> liste d'heures de sortie des arrivants
    transits_actifs = {0: [], 1: []}  # heures de fin par ascenseur
    max_transits = {0: 0, 1: 0}
    replis, livres, refuses = 0, [], 0
    evenements = []  # (heure, type, donnees)

    def place_libre(asc, niv, t):
        occ = [1 for (a, b) in occupants_arrivee.get((asc, niv), []) if a <= t < b]
        return CAP - len(occ)

    # cycle de chaque cabine de depart, simule sequentiellement (cabines independantes)
    for (asc, niv), file in files.items():
        t = 0.0
        file = list(file)
        while file:
            t += OUVERTURE
            groupe = file[:CAP]
            entrees = [t + 0.5 * (k + 1) for k in range(len(groupe))]
            choix = [e + rnd.uniform(1, 3) for e in entrees]
            premier = min(choix)
            fermeture_debut = premier + ANNONCE
            partants = []
            for g, c in zip(groupe, choix):
                if c <= fermeture_debut + FERMETURE:   # choix possible jusqu'a la fermeture effective
                    if g["refuse"]:
                        refuses += 1
                        file.remove(g)          # refuse : reste au depart, sort de la file (message)
                    else:
                        partants.append(g)
            depart = fermeture_debut + FERMETURE
            occ = occupants_arrivee.setdefault((asc, niv), [])
            for g, e in zip(groupe, entrees):
                # embarquement : occupe la cabine de l'entree au depart (refuses : 2 s de plus pour ressortir)
                occ.append((e, depart + (2.0 if g in file and g not in partants else 0.0)))
            for g in partants:
                file.remove(g)
            # un transit par destination
            par_dest = {}
            for g in partants:
                par_dest.setdefault(g["dest"], []).append(g)
            for dest, gs in par_dest.items():
                fin = depart + trajet(niv, dest)
                evenements.append((fin, asc, dest, gs, depart))
            t = depart  # la cabine de depart est libre tout de suite ; reouverture au tour suivant
    evenements.sort(key=lambda e: e[0])
    for fin, asc, dest, gs, depart in evenements:
        # concurrence des transits : intervalles [depart, fin + attente]
        t_arr = fin
        attente = 0.0
        while place_libre(asc, dest, t_arr) < len(gs) and attente < ATTENTE_MAX:
            t_arr += 0.1; attente += 0.1
        libres = place_libre(asc, dest, t_arr)
        dans_cabine = gs[:max(libres, 0)]
        sur_palier = gs[max(libres, 0):]
        replis += len(sur_palier)
        sorties = occupants_arrivee.setdefault((asc, dest), [])
        for g in dans_cabine:
            sorties.append((t_arr, t_arr + ARRIVEE + OUVERTURE + rnd.uniform(1.5, 3.0)))
        for g in gs:
            livres.append(t_arr + ARRIVEE + OUVERTURE)
        transits_actifs[asc].append((depart, t_arr + ARRIVEE))
    # nombre maximal de transits simultanes par ascenseur
    for asc in (0, 1):
        iv = transits_actifs[asc]
        pts = sorted([(a, 1) for a, b in iv] + [(b, -1) for a, b in iv])
        cur = 0
        for _, d in pts:
            cur += d
            max_transits[asc] = max(max_transits[asc], cur)
    return dict(fin=max(livres) if livres else 0, moy=statistics.mean(livres) if livres else 0,
                replis=replis, refuses=refuses, max_transits=max(max_transits.values()), livres=len(livres))

def campagne(n_bas, n_haut=0, runs=500):
    res = [simuler(n_bas, n_haut, seed=s) for s in range(runs)]
    def q(k, p):
        v = sorted(r[k] for r in res)
        return v[int(p * (len(v) - 1))]
    print(f"{n_bas:>3} depuis le RDC + {n_haut:>2} vers le RDC | dernier arrive : mediane {q('fin',.5):5.1f} s, 95e centile {q('fin',.95):5.1f} s, pire {q('fin',1):5.1f} s"
          f" | arrivee moyenne {statistics.mean(r['moy'] for r in res):4.1f} s | transits simultanes par ascenseur : max {q('max_transits',1)}"
          f" (95e c. {q('max_transits',.95)}) | replis palier : moyenne {statistics.mean(r['replis'] for r in res):.2f}, max {q('replis',1)}")

if __name__ == "__main__":
    for n in (20, 30, 40):
        campagne(n)
    for n in (20, 40):
        campagne(n, 16)
