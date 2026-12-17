import sys
from sim import lancer, serie_adaptative
from rapide import pc
N = int(sys.argv[1])
if __name__ == "__main__":
    print("ETAPE 0 - recette (H3 : bluff 1/3, defi 1/3, decideur = suivant)")
    print("joueurs | egal. avant (exact) | egal. apres (exact) | nul (exact)")
    ex = {2: ("23,3", "17,3", "0,77"), 3: ("32,9", "20,2", "0,07"), 4: ("38,1", "21,3", "0,01")}
    for n in (2, 3, 4):
        nom = "e0_recette_%dj" % n
        lancer(nom, {"joueurs": ["H3"] * n, "variantes": [("ref", {"n": n, "decideur": "fixe"})]}, N)
        print(n, "|", pc(nom, "ref|egal_avant"), "(", ex[n][0], ") |", pc(nom, "ref|egal_apres"), "(", ex[n][1], ") |", pc(nom, "ref|nul", 2), "(", ex[n][2], ")")
    print("\nETAPE 1 - duel, reference. Part de victoire du joueur de gauche (victoires + 1/2 egalites), egalites apres departage, nul")
    paires = [("H5", x) for x in ["H0", "H1", "H1a", "H2", "H3", "H4", "H5", "H5p", "H5a", "P1", "P2", "P3", "P4"]]
    paires += [("H4", "H1"), ("H2", "H1"), ("H1a", "H1"), ("H0", "H1"), ("H1", "H1"), ("H0", "H5")]
    for a, b in paires:
        nom = "e1_%s_vs_%s" % (a, b)
        lancer(nom, {"joueurs": [a, b], "variantes": [("ref", {"n": 2})]}, N)
        print("%-4s contre %-4s | %s | egal. %s | nul %s | defis %s | bluffs %s" % (a, b, pc(nom, "ref|joueur0"), pc(nom, "ref|egal_apres"), pc(nom, "ref|nul"), pc(nom, "ref|taux_defi"), pc(nom, "ref|taux_bluff")))
    print("\nH6 adaptatif, series de 5 parties (memoire)")
    for adv in ["H1", "H1a", "H2", "H4", "H5", "P1", "P2", "P3", "P4"]:
        nom = "e1_H6_vs_%s" % adv
        lancer(nom, {"joueurs": ["H6", adv], "variantes": [("ref", {"n": 2})]}, N // 5, fonction=serie_adaptative)
        print("H6 contre %-4s | %s" % (adv, pc(nom, "H6_serie5")))
