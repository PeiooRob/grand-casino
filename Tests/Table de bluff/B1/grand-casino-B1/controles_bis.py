# -*- coding: utf-8 -*-
"""Controles B1 bis : (1) regles de la mort subite par assertions ; (2) test de bruit du protocole 8.1 :
toute donnee qu'un joueur ne doit pas connaitre est remplacee par du bruit au moment ou il agit ;
les parties doivent rester identiques coup pour coup (H5, H5s, H6 en series) ; (3) historique observe par H6 = public."""
import random
from bluff import Regles, donner, jouer, Partie, fabrique, Adaptatif, TOURS, NV
import bluff

# ---------------------------------------------------------------- 1. mort subite
def verifier_ms(n_parties=20000):
    erreurs = 0; jouees = 0; vues = 0
    for g in range(n_parties):
        n = 2 + g % 3
        for ms in ("A", "B", "C"):
            R = Regles(n=n, decideur="tournant", premier="tours", expiration="croire", ms=ms)
            mains = donner(R, g)
            noms = [random.Random(g).choice(["H1", "H1a", "H2", "H4", "H5", "H5s"]) for _ in range(n)]
            agents = [fabrique(x) for x in noms]
            p = Partie(R, mains, agents, random.Random(g * 3), random.Random(g * 5), g)
            # etat juste avant la mort subite : on rejoue a l'identique sans ms pour connaitre les ex aequo
            R0 = Regles(n=n, decideur="tournant", premier="tours", expiration="croire")
            r0 = Partie(R0, mains, [fabrique(x) for x in noms], random.Random(g * 3), random.Random(g * 5), g).jouer(g % n)
            res = p.jouer(g % n)
            fin_attendus = r0["gagnants"] if (len(r0["gagnants"]) > 1 and not r0["nul"]) else []
            if ms == "C" and n == 2:
                fin_attendus = []
            vues += 1
            if res["ms_fin"] != len(fin_attendus):
                erreurs += 1
            if res["ms_fin"]:
                jouees += 1
                if not set(res["gagnants"]) <= set(fin_attendus): erreurs += 1           # vainqueur parmi les finalistes
                if res["ms_tours"] > (1 if ms == "A" else 2): erreurs += 1               # nombre de tours
                if res["sup"] > res["ms_tours"] * len(fin_attendus): erreurs += 1       # une annonce par finaliste et par tour
                if res["tot"] != r0["tot"]: erreurs += 1                                 # scores du jeu inchanges (compteurs separes)
                sups = [h for h in res["hist"][len(r0["hist"]):]]
                if any(h[0] not in fin_attendus or (h[2] not in fin_attendus) for h in sups): erreurs += 1  # seuls les finalistes annoncent et decident
            else:
                if res["gagnants"] != r0["gagnants"] or res["sup"]: erreurs += 1
    print("mort subite : %d parties x 3 variantes ; %d avec mort subite ; erreurs %d" % (n_parties, jouees, erreurs))

# ---------------------------------------------------------------- 2. test de bruit
class PartieBruit(Partie):
    """Au moment de construire la vue du joueur i, les donnees cachees des autres sont remplacees par du bruit."""
    bruit = random.Random(99)

    def vue(self, i):
        sauve = ([list(m) for m in self.mains], [list(o) for o in self.orig], list(self.sec))
        for j in range(self.n):
            if j != i:
                self.mains[j] = [self.bruit.randrange(NV) for _ in self.mains[j]]
                self.orig[j] = [self.bruit.randrange(3) for _ in range(NV)]
                self.sec[j] = self.bruit.randrange(5)
        v = Partie.vue(self, i)
        self.mains, self.orig, self.sec = sauve
        return v


def serie(cls, R, noms, graine, K=6):
    agents = [fabrique(x) for x in noms]
    traces = []
    for k in range(K):
        mains = donner(R, graine * 11 + k)
        p = cls(R, mains, agents, random.Random(graine * 13 + k), random.Random((graine * 13 + k) ^ 0x5EED), k)
        res = p.jouer(k % R.n)
        for i, ag in enumerate(agents):
            if isinstance(ag, Adaptatif):
                # 3. l'historique observe ne contient une carte que pour les defis (cartes revelees a tous)
                for (a, val, d, quoi, carte) in res["hist"]:
                    if quoi != "defi" and carte is not None:
                        raise AssertionError("carte non publique dans l'historique")
                ag.observer(res["hist"], i)
        traces.append((res["tot"], res["gagnants"], res["hist"]))
    return traces


def test_bruit(n_series=1500):
    diff = 0; tot = 0
    for g in range(n_series):
        n = 2 + g % 3
        R = Regles(n=n, decideur="tournant", premier="tours", expiration="croire", ms="B")
        for exp in ("H5", "H5s", "H6"):
            opp = random.Random(g).choice(["H1", "H1a", "H0", "P1", "P3", "H5", "H6", "H2"])
            noms = [exp] + [opp] * (n - 1)
            a = serie(Partie, R, noms, g)
            b = serie(PartieBruit, R, noms, g)
            tot += len(a)
            diff += sum(1 for x, y in zip(a, b) if x != y)
    print("test de bruit : %d parties (series de 6 revanches, H5 / H5s / H6) ; parties differentes : %d" % (tot, diff))


if __name__ == "__main__":
    verifier_ms()
    test_bruit()
