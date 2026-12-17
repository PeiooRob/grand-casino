"""Contrôles supplémentaires. Exécuter sur une copie du dossier de simulations."""
from pathlib import Path
import json
import os
import sys
from statistics import mean

ROOT = Path(__file__).resolve().parents[1] / "grand-casino-B1"
sys.path.insert(0, str(ROOT))
import bis_7b_economie_complement  # enregistre O4r dans le modèle fourni
import bis_7_economie as eco
from bluff import Regles, donner, jouer


def verifier_partages(n):
    eco.REGLES.update(ms="A", exclusion="3t")
    with (ROOT / "resultats_bis" / "economie_bis.json").open(encoding="utf-8") as f:
        seuil = json.load(f)["seuils"][str(n)]
    # Même processus sur Windows et Mac pour conserver la configuration A + 3t.
    profils = ["P3"] * 2 + ["P1"] * (n - 2)
    rythmes = ("abus", "typique")
    essais = [eco.w_issues((profils, n, 1700000+i, rythmes, None)) for i in range(2000)]
    print(n, "joueurs,", sum(x[0] == "partage" for x in essais), "partages sur 2000")
    for rythme in rythmes:
        modele = {"n": n, "ech": essais, "rythme": rythme}
        r = eco.moyenne_heures(modele, "150/340/600", "B", "O4r:6:0.9:0.1", seuil, H=300, graine=1)
        print(rythme, "duree moyenne s", round(mean(x[2][rythme] for x in essais), 2))
        for cle in ("brut", "verse"):
            print(cle, [round(x, 2) for x in r[cle]])


def verifier_finalistes():
    opts = dict(n=3, decideur="tournant", premier="tours", expiration="croire", exclusion="3t")
    def partie(ms):
        regles = Regles(ms=ms, **opts)
        return jouer(regles, donner(regles, 12), ["H5s~instable0.1", "H5s", "H5s"],
                     84, partie=12, premier=0)
    base, suite = partie(None), partie("A")
    assert suite["hist"][:len(base["hist"])] == base["hist"]
    extra = suite["hist"][len(base["hist"]):]
    print("Finalistes", base["gagnants"], "decideurs hors finale",
          [c[2] for c in extra if c[2] not in base["gagnants"]])


if __name__ == "__main__":
    os.chdir(ROOT)
    for taille in (3, 4):
        verifier_partages(taille)
    verifier_finalistes()
