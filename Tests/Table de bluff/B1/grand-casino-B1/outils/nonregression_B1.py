# Non-regression : le simulateur etendu (bluff.py) rejoue a l identique les parties de B1 (B1_archive/bluff_B1.py).
# Usage, depuis le dossier grand-casino-B1 : python3 outils/nonregression_B1.py
import sys, json
import os
ICI = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, ICI)
import random
from bluff import Regles, donner, jouer
import importlib.util
spec = importlib.util.spec_from_file_location("b1", os.path.join(ICI, "B1_archive", "bluff_B1.py"))
b1 = importlib.util.module_from_spec(spec); spec.loader.exec_module(b1)
diff = 0; tot = 0
cfgs = [dict(n=2), dict(n=3, decideur="tournant", premier="tours", expiration="croire"), dict(n=4, mort_subite=True),
        dict(n=3, honneur="tous", bonus="D"), dict(n=2, propositions=3), dict(n=4, expiration="transmission")]
noms = {2: ["H5", "H1"], 3: ["X1", "H5s" if False else "H5", "pop" and "H2"], 4: ["H5", "H4", "H1a", "X4"]}
for c in cfgs:
    for g in range(400):
        n = c["n"]
        lin = {2: ["H5", "H1"], 3: ["X1", "H5", "H2"], 4: ["H5", "H4", "H1a", "H0"]}[n]
        r1 = jouer(Regles(**c), donner(Regles(**c), g), lin, g * 7, partie=g, premier=g % n)
        r0 = b1.jouer(b1.Regles(**c), b1.donner(b1.Regles(**c), g), lin, g * 7, partie=g, premier=g % n)
        tot += 1
        if r1["tot"] != r0["tot"] or r1["gagnants"] != r0["gagnants"] or r1["hist"] != r0["hist"]:
            diff += 1
print("non-regression B1 : parties identiques %d / %d" % (tot - diff, tot))
