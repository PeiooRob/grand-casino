import json, os, sys
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "resultats")
def val(nom, cle):
    d = json.load(open(os.path.join(R, nom + ".json"), encoding="utf-8"))
    v = d.get(cle)
    return v
def pc(nom, cle, dec=1):
    v = val(nom, cle)
    if not v or v["moy"] != v["moy"]: return "—"
    return ("%." + str(dec) + "f ± %." + str(dec) + "f") % (100 * v["moy"], 100 * v["ic95"])
