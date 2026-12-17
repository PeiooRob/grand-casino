# -*- coding: utf-8 -*-
"""B1 ter - 3c. La reflexion pendant UNE SEULE partie : que rapporte l'attention, notamment face au hasard ?

Usage, depuis le dossier « B1 ter » :   python ter_3c_reflexion.py [echelle] [processus]

Pourquoi cette etude. Dans B1 et B1 bis, le seul profil qui apprend (H6) n'apprend qu'ENTRE deux parties d'une serie :
dans une partie isolee il joue exactement comme H5. La campagne B1 ter montre qu'un joueur qui clique au hasard (H0)
bat alors les profils fixes. Un joueur reel, lui, voit pendant la partie qui bluffe et qui defie. Cette etude mesure
ce que rapporte cette attention, avec deux profils d'etude ajoutes dans la copie de travail :
  H6i : H6 qui lit aussi l'historique PUBLIC de la partie en cours (meme prudence que H6) ;
  H6r : idem, mais trois fois plus prompt a changer d'avis (« reactif »).
Ils n'utilisent aucune information cachee. Ce sont des HYPOTHESES de comportement, pas des mesures sur de vrais joueurs.

Mesures :
  A. partie isolee, donnes en miroir : part du joueur suivi selon son profil, face a chaque type d'adversaire ;
  B. series de 10 revanches : H6i et H6r compares a H6 ;
  C. quantite d'information disponible pendant une partie (cartes revelees, jugements recus).
Configuration de travail provisoire (mort subite A, 3 expirations cumulees, decideur tournant). Rien n'est mesure en jeu.
Resultats : resultats/reflexion/*.json et resultats/reflexion_ter.json."""
import json
import os
import random
import sys
import time
from collections import defaultdict
from multiprocessing import Pool

import bis_sim
from bis_sim import lancer, w_partie, w_serie
from bluff import Regles, donner, jouer, tirer_population

ICI = os.path.dirname(os.path.abspath(__file__))
SORTIE = os.path.join(ICI, "resultats", "reflexion")
REF = dict(decideur="tournant", premier="tours", expiration="croire", ms="A", exclusion="3t")

SUIVIS = ["H5", "H5s", "H6i", "H6r", "P2", "P4", "M:H5:P2"]
LIBELLES = {"H5": "expert equilibre, sans memoire", "H5s": "expert prudent, sans memoire", "H6i": "attentif pendant la partie",
            "H6r": "attentif et reactif", "P2": "dit vrai, defie toujours", "P4": "bluffe toujours, defie toujours",
            "M:H5:P2": "annonce en expert, defie toujours"}
ADVERSAIRES = ["H0", "H1", "H1a", "H2", "H4", "H5s", "P1", "P3", "P4", "pop"]


class _PoolPartage:
    def __init__(self, pool):
        self.pool = pool

    def __call__(self, n):
        return self

    def __enter__(self):
        return self.pool

    def __exit__(self, *a):
        return False


def w_information(args):
    """Combien d'observations utiles un joueur recoit-il pendant une partie ? cfg : joueurs, regles. Donnes en miroir."""
    cfg, d = args
    graine = cfg.get("graine", 2026) * 1000003 + d
    R = Regles(**cfg["regles"])
    n = R.n
    mains = donner(R, graine)
    rngl = random.Random(graine ^ 0xABCDEF)
    lineup = [tirer_population(rngl) if x == "pop" else x for x in cfg["joueurs"]]
    out = defaultdict(lambda: [0.0, 0.0])
    for ri in range(n):
        rot = [(s + ri) % n for s in range(n)]
        noms = [lineup[rot[s]] for s in range(n)]
        res = jouer(R, mains, noms, graine * 37 + ri, partie=d * n + ri, premier=(d + ri) % n)
        moi = rot.index(0)
        annonces = sum(1 for (a, val, dd, quoi, carte) in res["hist"] if quoi in ("defi", "croit"))
        revelees = sum(1 for (a, val, dd, quoi, carte) in res["hist"] if quoi == "defi" and a != moi)
        juge = sum(1 for (a, val, dd, quoi, carte) in res["hist"] if a == moi and quoi in ("defi", "croit"))
        par_adv = defaultdict(int)
        for (a, val, dd, quoi, carte) in res["hist"]:
            if quoi == "defi" and a != moi:
                par_adv[a] += 1
        for k, x in (("annonces_jugees", annonces), ("cartes_revelees_des_autres", revelees), ("jugements_recus", juge),
                     ("cartes_revelees_par_adversaire", revelees / float(n - 1)),
                     ("aucune_carte_revelee", 1.0 if revelees == 0 else 0.0),
                     ("au_moins_2_cartes_du_meme_adversaire", 1.0 if par_adv and max(par_adv.values()) >= 2 else 0.0)):
            a_ = out[k]
            a_[0] += x
            a_[1] += 1
    return {k: v[0] / v[1] for k, v in out.items()}


def fichier(s):
    return s.replace(":", "-")


def pct(x):
    return None if x is None or x != x else round(100 * x, 2)


if __name__ == "__main__":
    ECH = float(sys.argv[1]) if len(sys.argv) > 1 else 1.0
    PROC = int(sys.argv[2]) if len(sys.argv) > 2 else 12
    N = max(50, int(6000 * ECH))
    NS = max(50, int(5000 * ECH))
    os.makedirs(SORTIE, exist_ok=True)
    bis_sim.RES = SORTIE
    t00 = time.time()
    S = {"_configuration": REF, "_python": sys.version.split()[0], "_echelle": ECH, "_tailles": {"donnes": N, "series": NS},
         "_libelles": LIBELLES,
         "_note": "Simulations hors du jeu. H6i et H6r sont des profils d'etude (hypotheses de comportement), pas des mesures humaines."}
    with Pool(PROC) as pool:
        bis_sim.Pool = _PoolPartage(pool)

        print("== A. Partie isolee (%d donnes en miroir) : part du joueur suivi, selon son profil, face a chaque type d'adversaire" % N, flush=True)
        iso = []
        for n in (2, 3, 4):
            print("   %d joueurs (part equitable %.1f) | %s" % (n, 100.0 / n, " ".join("%7s" % a for a in ADVERSAIRES)), flush=True)
            for s in SUIVIS:
                lig = {"n": n, "suivi": s, "libelle": LIBELLES[s]}
                for adv in ADVERSAIRES:
                    r = lancer("r_iso_%s_%d_%s" % (fichier(s), n, adv), {"joueurs": [s] + [adv] * (n - 1), "variantes": [("A", dict(REF, n=n))]},
                               N, fonction=w_partie, processus=PROC)
                    lig[adv] = pct(r["A|joueur0"]["moy"])
                    lig[adv + "_ic"] = pct(r["A|joueur0"]["ic95"])
                iso.append(lig)
                print("   %-8s %-34s | %s" % (s, LIBELLES[s], " ".join("%7.1f" % lig[a] for a in ADVERSAIRES)), flush=True)
        S["partie_isolee"] = iso

        print("== B. Series de 10 revanches (%d series) : 1re partie, moyenne des 10, parties 6 a 10" % NS, flush=True)
        ser = []
        for n in (2, 3, 4):
            for adv in ("H0", "H1", "pop", "H5s"):
                lig = {"n": n, "adversaire": adv}
                for s in ("H6", "H6i", "H6r"):
                    r = lancer("r_ser_%s_%d_%s" % (s, n, adv), {"joueurs": [s] + [adv] * (n - 1), "regles": dict(REF, n=n), "K": 10},
                               NS, fonction=w_serie, processus=PROC)
                    lig[s] = {"g01": pct(r["g01"]["moy"]), "g01_ic": pct(r["g01"]["ic95"]), "moy": pct(r["moy"]["moy"]),
                              "m610": pct(r["moy_6_10"]["moy"]), "m610_ic": pct(r["moy_6_10"]["ic95"]),
                              "parties": [pct(r["g%02d" % k]["moy"]) for k in range(1, 11)]}
                ser.append(lig)
                print("   %dj contre %-4s | %s" % (n, adv, " | ".join("%s %5.1f %5.1f %5.1f" % (s, lig[s]["g01"], lig[s]["moy"], lig[s]["m610"])
                                                                   for s in ("H6", "H6i", "H6r"))), flush=True)
        S["series"] = ser

        print("== C. Information disponible pendant une partie (%d donnes en miroir) : moyennes par partie pour le joueur suivi" % N, flush=True)
        info = []
        for n in (2, 3, 4):
            for nom, joueurs in (("population de reference", ["H5"] + ["pop"] * (n - 1)), ("adversaires au hasard", ["H5"] + ["H0"] * (n - 1)),
                                 ("debutants prudents", ["H5"] + ["H1"] * (n - 1))):
                r = lancer("r_info_%d_%s" % (n, nom.replace(" ", "_")), {"joueurs": joueurs, "regles": dict(REF, n=n)}, N,
                           fonction=w_information, processus=PROC)
                lig = {"n": n, "table": nom, "annonces_jugees": round(r["annonces_jugees"]["moy"], 2),
                       "cartes_revelees_des_autres": round(r["cartes_revelees_des_autres"]["moy"], 2),
                       "cartes_revelees_par_adversaire": round(r["cartes_revelees_par_adversaire"]["moy"], 2),
                       "jugements_recus": round(r["jugements_recus"]["moy"], 2),
                       "aucune_carte_revelee_pct": pct(r["aucune_carte_revelee"]["moy"]),
                       "au_moins_2_cartes_du_meme_adversaire_pct": pct(r["au_moins_2_cartes_du_meme_adversaire"]["moy"])}
                info.append(lig)
                print("   %dj %-24s | annonces jugees %.1f | cartes revelees des autres %.2f (%.2f par adversaire) | jugements recus %.2f | "
                      "parties sans aucune carte revelee %.1f %% | au moins 2 cartes du meme adversaire %.1f %%" % (
                          n, nom, lig["annonces_jugees"], lig["cartes_revelees_des_autres"], lig["cartes_revelees_par_adversaire"],
                          lig["jugements_recus"], lig["aucune_carte_revelee_pct"], lig["au_moins_2_cartes_du_meme_adversaire_pct"]), flush=True)
        S["information"] = info

    S["_duree_s"] = round(time.time() - t00, 1)
    with open(os.path.join(ICI, "resultats", "reflexion_ter.json"), "w", encoding="utf-8") as f:
        json.dump(S, f, ensure_ascii=False, indent=1)
    print("== Termine en %.0f s : resultats/reflexion_ter.json" % (time.time() - t00), flush=True)
