# Etape 0 (recette) et etape 1 (reference en duel)
import sys, time
from sim import lancer, afficher, serie_adaptative
N = int(sys.argv[1]) if len(sys.argv) > 1 else 10000
if __name__ == "__main__":
    # --- Etape 0 : recette contre le calcul exact (H3 = bluff 1/3, defi 1/3, decideur = suivant)
    for n in (2, 3, 4):
        r = lancer("e0_recette_%dj" % n, {"joueurs": ["H3"] * n, "variantes": [("ref", {"n": n, "decideur": "fixe"})]}, N)
        afficher("Recette %d joueurs (attendu : egalite avant 23,3/32,9/38,1 ; apres 17,3/20,2/21,3 ; nul 0,77/0,07/0,01)" % n, r,
                 ["egal_avant", "egal_apres", "nul", "taux_defi", "taux_bluff"])
    # --- Etape 1 : echelle des profils en duel (reference : 8 valeurs libres, tournant = suivant en duel)
    for adv in ["H0", "H1", "H1a", "H2", "H3", "H4", "H5p", "H5a", "P1", "P2", "P3", "P4"]:
        r = lancer("e1_H5_vs_%s" % adv, {"joueurs": ["H5", adv], "variantes": [("ref", {"n": 2})]}, N)
        afficher("H5 contre %s (part de victoire de H5 = joueur0)" % adv, r, ["joueur0", "egal_apres", "nul", "taux_defi", "taux_bluff"])
    for a, b in [("H4", "H1"), ("H2", "H1"), ("H1a", "H1"), ("H1", "H1"), ("H0", "H1")]:
        r = lancer("e1_%s_vs_%s" % (a, b), {"joueurs": [a, b], "variantes": [("ref", {"n": 2})]}, N)
        afficher("%s contre %s" % (a, b), r, ["joueur0", "egal_apres", "nul"])
    for adv in ["H1", "H1a", "H2", "H4", "H5"]:
        r = lancer("e1_H6_vs_%s" % adv, {"joueurs": ["H6", adv], "variantes": [("ref", {"n": 2})]}, N // 5, fonction=serie_adaptative)
        afficher("H6 adaptatif (series de 5) contre %s" % adv, r)
    # sensibilite de H5 contre H1 : reglages b0 et seuil
