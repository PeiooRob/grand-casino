import sys
from sim import lancer
from rapide import pc, val
N = int(sys.argv[1])
ADV = ["H0", "H1", "H1a", "H2", "H4", "H5", "P1", "P2", "P3", "P4"]
if __name__ == "__main__":
    print("Sensibilite exigee par le protocole : b0 0,25 / 1/3 / 0,40 ; seuil 1/3 -0,10 / 0 / +0,10 ; bluff a l'annonce 1/3 (comme H4)")
    print("part de victoire de la variante contre chaque adversaire (duel, %d donnes, miroir)" % N)
    print("%-22s" % "variante" + "".join("%7s" % a for a in ADV) + "   max profil pur")
    for b0 in (0.25, 0.3333, 0.40):
        for de in (-0.1, 0.0, 0.1):
            nomv = "S:0.3333:%s:%s" % (b0, de)
            ligne = "b0 %.2f seuil %.2f   " % (b0, 1 / 3 + de)
            pur = []
            for a in ADV:
                nom = "e1c_%s_%s_%s" % (b0, de, a)
                lancer(nom, {"joueurs": [nomv, a], "variantes": [("ref", {"n": 2})]}, N)
                x = 100 * val(nom, "ref|joueur0")["moy"]
                ligne += "%7.1f" % x
                if a.startswith("P"):
                    pur.append(100 - x)
            print(ligne + "   %5.1f" % max(pur))
