# -*- coding: utf-8 -*-
"""B1 ter - Tests automatiques de non-regression du correctif K-65 (mort subite : aucun joueur elimine ne doit
pouvoir influencer la finale).

Usage, depuis le dossier « B1 ter » :   python tests_k65.py [N]
  N = nombre de parties aleatoires par bloc (2000 par defaut). Code de sortie 0 si tout passe, 1 sinon.

Deux moteurs sont charges :
  - cor : bluff.py            (copie de travail corrigee)
  - ref : reference/bluff.py  (moteur de B1 bis, inchange)
Chaque cas reproduit est joue sur les deux. Le moteur corrige doit respecter la regle ; quand le cas montre le
defaut, on verifie aussi que l'ancien moteur le montre bien (preuve que le test detecte le defaut)."""
import importlib.util
import os
import random
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
import bluff as cor  # noqa: E402

import chemins  # noqa: E402  (B1 quater : fichiers de B1 bis, copie locale ou ../B1 ter/reference/)
_spec = importlib.util.spec_from_file_location("bluff_reference", os.path.join(chemins.REFERENCE, "bluff.py"))
ref = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(ref)

NV = cor.NV
RESULTATS = []


def verdict(nom, ok, detail=""):
    RESULTATS.append((nom, bool(ok), detail))
    print("%s  %s%s" % ("OK    " if ok else "ECHEC ", nom, (" | " + detail) if detail else ""), flush=True)


# ---------------------------------------------------------------- outils d'essai
def partie_temoin(m):
    """Partie qui sait si la mort subite est en cours (pour les joueurs scriptes et les temoins)."""
    class PT(m.Partie):
        en_ms = False

        def mort_subite_bis(self, premier):
            self.en_ms = True
            try:
                return super().mort_subite_bis(premier)
            finally:
                self.en_ms = False
    return PT


class Scripte:
    """Joueur scripte. Jeu normal : scripts `ann` / `dec` puis profil de base. Mort subite : scripts `ms_ann` / `ms_dec`
    puis profil de base. Actions : "ok" (profil de base), "vrai", "bluff", "croire", "defier", "expire", "absent", "parti".
    `appels_ms` note chaque sollicitation recue pendant la mort subite."""

    def __init__(self, m, base, ann=(), dec=(), ms_ann=(), ms_dec=()):
        self.m = m
        self.base = m.fabrique(base)
        self.nom = "script(%s)" % base
        self.s = {False: {"ann": list(ann), "dec": list(dec)}, True: {"ann": list(ms_ann), "dec": list(ms_dec)}}
        self.partie = None
        self.appels_ms = []

    def _suivant(self, quoi):
        ms = bool(self.partie.en_ms)
        if ms:
            self.appels_ms.append(quoi)
        liste = self.s[ms][quoi]
        return liste.pop(0) if liste else "ok"

    def _special(self, x):
        if x == "expire":
            return True, None
        if x == "absent":
            return True, self.m.ABSENT
        if x == "parti":
            return True, self.m.PARTI
        return False, None

    def annonce(self, v, rng):
        x = self._suivant("ann")
        sp, val = self._special(x)
        if sp:
            return val
        if x == "vrai":
            return 0, v.main[0]
        if x == "bluff":
            return 0, (v.main[0] + 1) % NV
        return self.base.annonce(v, rng)

    def decision(self, v, a, val, rng):
        x = self._suivant("dec")
        sp, r = self._special(x)
        if sp:
            return r
        if x == "croire":
            return False
        if x == "defier":
            return True
        return self.base.decision(v, a, val, rng)

    def joker(self, v, a, val, rng):
        if self.partie.en_ms:
            self.appels_ms.append("joker")
        return self.base.joker(v, a, val, rng)


class Temoin:
    """Enveloppe un joueur simule quelconque et note ses sollicitations pendant la mort subite."""

    def __init__(self, agent):
        self.agent = agent
        self.nom = agent.nom
        self.partie = None
        self.appels_ms = []

    def annonce(self, v, rng):
        if self.partie.en_ms:
            self.appels_ms.append("ann")
        return self.agent.annonce(v, rng)

    def decision(self, v, a, val, rng):
        if self.partie.en_ms:
            self.appels_ms.append("dec")
        return self.agent.decision(v, a, val, rng)

    def joker(self, v, a, val, rng):
        if self.partie.en_ms:
            self.appels_ms.append("joker")
        return self.agent.joker(v, a, val, rng)


def jouer_t(m, n, agents, graine, ms="A", premier=0, partie=0, exclusion="3t", expiration="croire", defi3=None):
    R = m.Regles(n=n, decideur="tournant", premier="tours", expiration=expiration, ms=ms, exclusion=exclusion, defi3=defi3)
    p = partie_temoin(m)(R, m.donner(R, graine), agents, random.Random(graine * 7), random.Random((graine * 7) ^ 0x5EED), partie)
    for ag in agents:
        ag.partie = p
    res = p.jouer(premier)
    return res, p


def finale(m, n, fabrique_agents, graine, **kw):
    """Joue la meme partie sans puis avec mort subite. Renvoie (finalistes, coups de la finale, resultat, agents)."""
    kw0 = dict(kw)
    kw0["ms"] = None
    base, _ = jouer_t(m, n, fabrique_agents(m), graine, **kw0)
    agents = fabrique_agents(m)
    res, p = jouer_t(m, n, agents, graine, **kw)
    assert res["hist"][:len(base["hist"])] == base["hist"], "le jeu normal doit etre identique avec et sans mort subite"
    fin = list(base["gagnants"]) if (len(base["gagnants"]) > 1 and not base["nul"]) else []
    return fin, res["hist"][len(base["hist"]):], res, agents


def hors_finale(fin, coups):
    """Sieges non finalistes ayant annonce ou decide pendant la finale."""
    return sorted(set([c[0] for c in coups if c[0] not in fin] + [c[2] for c in coups if c[2] not in fin]))


def table(m, finalistes, n, scripts=None, espion_dec="defier"):
    """Finalistes = profil P3 (bluffe toujours, croit toujours) : 3 points chacun, donc egalite parfaite.
    Les autres = P1 (dit vrai, croit) : 0 point ; pendant la mort subite, ils DEFIENT si on les sollicite (espions)."""
    scripts = scripts or {}

    def fab(mod):
        ags = []
        for s in range(n):
            kw = dict(scripts.get(s, {}))
            if s in finalistes:
                ags.append(Scripte(mod, "P3", **kw))
            else:
                kw.setdefault("ms_dec", [espion_dec] * 6)
                ags.append(Scripte(mod, "P1", **kw))
        return ags
    return fab


# ---------------------------------------------------------------- 1. cas reproduit par la verification externe
def t_reproduction_graine_12():
    def partie(m, ms):
        R = m.Regles(n=3, decideur="tournant", premier="tours", expiration="croire", exclusion="3t", ms=ms)
        return m.jouer(R, m.donner(R, 12), ["H5s~instable0.1", "H5s", "H5s"], 84, partie=12, premier=0)
    out = {}
    for nom, m in (("ref", ref), ("cor", cor)):
        base, suite = partie(m, None), partie(m, "A")
        extra = suite["hist"][len(base["hist"]):]
        out[nom] = (base["gagnants"], [c[2] for c in extra if c[2] not in base["gagnants"]])
    verdict("K-65 reproduit sur l'ancien moteur (graine 12 : finalistes [0, 2], decideur hors finale [1])",
            out["ref"] == ([0, 2], [1]), "ancien moteur : finalistes %s, decideurs hors finale %s" % out["ref"])
    verdict("graine 12 corrigee : aucun decideur hors finale", out["cor"] == ([0, 2], []),
            "moteur corrige : finalistes %s, decideurs hors finale %s" % out["cor"])


# ---------------------------------------------------------------- 2. deconnexion d'un finaliste
def t_deconnexion_finaliste():
    # 3 joueurs, finalistes 0 et 1, espion au siege 2. Le finaliste 1 est deconnecte (absent) au moment de decider.
    fab = table(None, (0, 1), 3, {1: {"ms_dec": ["absent"]}})
    fin, coups, res, ags = finale(cor, 3, fab, 1)
    ok = (fin == [0, 1] and not ags[2].appels_ms and hors_finale(fin, coups) == [] and coups[0][3] == "croit"
          and coups[0][2] == 1 and not res["exclu"][1])
    verdict("deconnexion d'un finaliste (2 finalistes sur 3) : « croire », aucun elimine sollicite", ok,
            "finalistes %s ; coups de la finale %s ; sollicitations de l'elimine %s" % (fin, [(c[0], c[2], c[3]) for c in coups], ags[2].appels_ms))
    fin0, coups0, _, ags0 = finale(ref, 3, fab, 1)
    verdict("  le meme cas montre le defaut sur l'ancien moteur", bool(ags0[2].appels_ms) and hors_finale(fin0, coups0) == [2],
            "ancien moteur : l'elimine (siege 2) a decide %s" % [(c[0], c[2], c[3]) for c in coups0])

    # 4 joueurs, finalistes 0, 1 et 3, espion au siege 2 (place juste apres le decideur absent).
    fab = table(None, (0, 1, 3), 4, {1: {"ms_dec": ["absent"]}})
    fin, coups, res, ags = finale(cor, 4, fab, 2)
    juges_de_0 = [c[2] for c in coups if c[0] == 0]   # l'annonce du siege 0 devait etre jugee par le siege 1 (absent)
    ok = fin == [0, 1, 3] and not ags[2].appels_ms and hors_finale(fin, coups) == [] and juges_de_0 == [3]
    verdict("deconnexion d'un finaliste (3 finalistes sur 4) : transmission a un AUTRE FINALISTE", ok,
            "coups de la finale %s" % [(c[0], c[2], c[3]) for c in coups])
    fin0, coups0, _, ags0 = finale(ref, 4, fab, 2)
    verdict("  le meme cas montre le defaut sur l'ancien moteur", hors_finale(fin0, coups0) == [2],
            "ancien moteur : %s" % [(c[0], c[2], c[3]) for c in coups0])

    # le finaliste absent au moment d'annoncer : ni carte ni point, pas d'inactivite comptee
    fab = table(None, (0, 1), 3, {1: {"ms_ann": ["absent"]}})
    fin, coups, res, ags = finale(cor, 3, fab, 1)
    ok = not ags[2].appels_ms and coups[1][3] == "abs" and res["exclu"] == [False] * 3 and res["gagnants"] == [0] and res["part"][0] == 1.0
    verdict("finaliste absent a son annonce : ni carte ni point, non exclu, aucun elimine sollicite", ok,
            "coups %s ; gagnants %s ; parts %s" % ([(c[0], c[2], c[3]) for c in coups], res["gagnants"], res["part"]))


# ---------------------------------------------------------------- 3. exclusion pour inactivite
def t_exclusion_inactivite():
    # le finaliste 1 a deja laisse expirer 2 decisions (« croire », sans effet sur les points) ; 3e expiration en finale.
    fab = table(None, (0, 1), 3, {1: {"dec": ["expire", "expire"], "ms_dec": ["expire"]}})
    fin, coups, res, ags = finale(cor, 3, fab, 3)
    ok = (fin == [0, 1] and res["exclu"][1] and res["gagnants"] == [0] and res["part"] == [1.0, 0.0, 0.0]
          and not ags[2].appels_ms and res["part_reste"] is None)
    verdict("exclusion d'un finaliste (3e expiration) : le restant, strictement en tete, gagne ; elimine jamais sollicite", ok,
            "exclus %s ; gagnants %s ; parts %s ; points de mort subite %s" % (res["exclu"], res["gagnants"], res["part"], res["ms_pts"]))
    # meme cas, mais le restant dit vrai : 0 a 0, il n'est pas strictement en tete -> sa part seulement
    fab = table(None, (0, 1), 3, {0: {"ms_ann": ["vrai"]}, 1: {"dec": ["expire", "expire"], "ms_dec": ["expire"]}})
    fin, coups, res, ags = finale(cor, 3, fab, 3)
    ok = res["exclu"][1] and res["gagnants"] == [0] and res["part"] == [0.5, 0.0, 0.0] and res["part_reste"] == 0.5 and not ags[2].appels_ms
    verdict("exclusion d'un finaliste, restant NON en tete : sa part de partage (1/2), pas la victoire", ok,
            "gagnants %s ; parts %s ; part_reste %s" % (res["gagnants"], res["part"], res["part_reste"]))
    # regle « 2 consecutives ou 3 cumulees » : le finaliste 1 laisse expirer sa decision puis son annonce, en finale
    fab = table(None, (0, 1), 3, {1: {"ms_dec": ["expire"], "ms_ann": ["expire"]}})
    fin, coups, res, ags = finale(cor, 3, fab, 3, exclusion="2c3t")
    verdict("exclusion en finale avec la regle « 2 consecutives ou 3 cumulees » : aucun elimine sollicite",
            fin == [0, 1] and res["exclu"][1] and not ags[2].appels_ms and hors_finale(fin, coups) == [] and res["part"] == [1.0, 0.0, 0.0],
            "exclus %s ; gagnants %s ; parts %s" % (res["exclu"], res["gagnants"], res["part"]))


def t_regle9_egalite_avec_un_elimine():
    # Variante B. Tour 1 : 0 dit vrai, 1 defie (0 : 1 point) ; 1 bluffe, 0 croit (1 : 1 point). Egalite 1 a 1.
    # Tour 2 (ordre 1 puis 0) : l'annonce de 1 expire (sa 3e expiration) -> exclu. Le restant est A EGALITE avec lui.
    sc = {0: {"ms_ann": ["vrai", "vrai"], "ms_dec": ["croire", "croire"]},
          1: {"dec": ["expire", "expire"], "ms_ann": ["bluff", "expire"], "ms_dec": ["defier", "croire"]}}
    fab = table(None, (0, 1), 3, sc)
    fin, coups, res, ags = finale(cor, 3, fab, 4, ms="B")
    ok = res["exclu"][1] and res["gagnants"] == [0] and res["part"] == [0.5, 0.0, 0.0] and res["ms_pts"][:2] == [1, 1] and not ags[2].appels_ms
    verdict("dernier finaliste A EGALITE avec un finaliste exclu (variante B) : sa part, pas la victoire (§ 6.1, point 9)", ok,
            "points de mort subite %s ; gagnants %s ; parts %s" % (res["ms_pts"], res["gagnants"], res["part"]))
    _, _, res0, _ = finale(ref, 3, fab, 4, ms="B")
    verdict("  l'ancien moteur donnait la victoire entiere dans ce cas (ecart signale dans le rapport B1 bis)",
            res0["part"] == [1.0, 0.0, 0.0], "ancien moteur : parts %s" % res0["part"])


# ---------------------------------------------------------------- 4. retour d'un joueur
def t_retour_joueur():
    # le finaliste 1 est absent pour sa decision, puis revient et annonce normalement
    fab = table(None, (0, 1), 3, {1: {"ms_dec": ["absent"], "ms_ann": ["ok"]}})
    fin, coups, res, ags = finale(cor, 3, fab, 5)
    ok = (len(coups) == 2 and coups[0][3] == "croit" and coups[1][0] == 1 and coups[1][2] == 0 and coups[1][3] in ("croit", "defi")
          and not res["exclu"][1] and not ags[2].appels_ms and ags[1].appels_ms == ["dec", "ann"])
    verdict("retour d'un finaliste apres une absence : il reprend sa place, juge par l'autre finaliste", ok,
            "coups %s ; sollicitations du finaliste revenu %s" % ([(c[0], c[2], c[3]) for c in coups], ags[1].appels_ms))
    # un elimine absent pendant le jeu normal, revenu pendant la finale : il reste spectateur
    fab = table(None, (0, 1), 3, {1: {"ms_dec": ["absent"]}, 2: {"ann": ["absent", "absent"], "dec": ["absent"]}})
    fin, coups, res, ags = finale(cor, 3, fab, 5)
    verdict("retour d'un joueur elimine pendant la finale : il reste spectateur", fin == [0, 1] and not ags[2].appels_ms and hors_finale(fin, coups) == [],
            "sollicitations de l'elimine %s" % ags[2].appels_ms)


# ---------------------------------------------------------------- 5. dernier finaliste encore present
def t_dernier_finaliste():
    # depart definitif du finaliste 1 au moment de decider : coup non resolu, 0 a 0 -> part seulement
    fab = table(None, (0, 1), 3, {1: {"ms_dec": ["parti"]}})
    fin, coups, res, ags = finale(cor, 3, fab, 6)
    ok = (res["parti"][1] and res["gagnants"] == [0] and res["part"] == [0.5, 0.0, 0.0] and not ags[2].appels_ms
          and coups[0][3] == "parti" and res["ms_pts"][0] == 0)
    verdict("depart definitif d'un finaliste avant tout coup resolu : le restant recoit sa part (1/2), pas la victoire", ok,
            "coups %s ; parts %s ; points de mort subite %s" % ([(c[0], c[2], c[3]) for c in coups], res["part"], res["ms_pts"]))
    # 0 dit vrai, 1 defie (0 : 1 point), puis 1 part au moment d'annoncer : 0 strictement en tete -> victoire
    fab = table(None, (0, 1), 3, {0: {"ms_ann": ["vrai"]}, 1: {"ms_dec": ["defier"], "ms_ann": ["parti"]}})
    fin, coups, res, ags = finale(cor, 3, fab, 6)
    ok = res["parti"][1] and res["gagnants"] == [0] and res["part"] == [1.0, 0.0, 0.0] and not ags[2].appels_ms and res["part_reste"] is None
    verdict("depart definitif d'un finaliste, restant strictement en tete au dernier coup resolu : victoire", ok,
            "points de mort subite %s ; parts %s" % (res["ms_pts"], res["part"]))
    # le partant menait (1 a 0) : le restant ne gagne pas
    fab = table(None, (0, 1), 3, {0: {"ms_ann": ["bluff"], "ms_dec": ["parti"]}, 1: {"ms_dec": ["defier"]}})
    fin, coups, res, ags = finale(cor, 3, fab, 6)
    ok = res["parti"][0] and res["gagnants"] == [1] and res["part"] == [0.0, 1.0, 0.0] and not ags[2].appels_ms
    verdict("depart definitif du finaliste mene : l'autre, deja en tete, gagne", ok, "points %s ; parts %s" % (res["ms_pts"], res["part"]))
    fab = table(None, (0, 1), 3, {0: {"ms_ann": ["bluff"]}, 1: {"ms_dec": ["defier"], "ms_ann": ["parti"]}})
    fin, coups, res, ags = finale(cor, 3, fab, 6)
    ok = res["parti"][1] and res["gagnants"] == [0] and res["part"] == [0.5, 0.0, 0.0] and res["ms_pts"][:2] == [0, 1]
    verdict("depart definitif du finaliste qui MENAIT : le restant, mene, ne recoit que sa part", ok, "points %s ; parts %s" % (res["ms_pts"], res["part"]))
    # 3 finalistes sur 4 : le decideur part, un autre finaliste decide ; le partant est elimine
    fab = table(None, (0, 1, 3), 4, {1: {"ms_dec": ["parti"]}})
    fin, coups, res, ags = finale(cor, 4, fab, 7)
    juges_de_0 = [c[2] for c in coups if c[0] == 0]
    ok = res["parti"][1] and juges_de_0 == [3] and not ags[2].appels_ms and 1 not in res["gagnants"] and hors_finale(fin, coups) == []
    verdict("depart d'un finaliste parmi 3 : un autre finaliste decide, l'elimine du jeu normal reste spectateur", ok,
            "coups %s ; gagnants %s" % ([(c[0], c[2], c[3]) for c in coups], res["gagnants"]))


# ---------------------------------------------------------------- 6. expirations simultanees
def t_expirations_simultanees():
    deja = {"dec": ["expire", "expire"]}
    # les deux finalistes sont inactifs : l'annonce du premier expire (exclu) ; le second reste seul, 0 a 0
    fab = table(None, (0, 1), 3, {0: dict(deja, ms_ann=["expire"]), 1: dict(deja, ms_ann=["expire"], ms_dec=["expire"])})
    fin, coups, res, ags = finale(cor, 3, fab, 8)
    ok = res["exclu"][0] and res["gagnants"] == [1] and res["part"] == [0.0, 0.5, 0.0] and not ags[2].appels_ms and coups == []
    verdict("deux finalistes inactifs en meme temps : aucune victoire, le dernier recoit sa part, l'elimine n'est pas sollicite", ok,
            "exclus %s ; gagnants %s ; parts %s" % (res["exclu"], res["gagnants"], res["part"]))
    # annonceur et decideur expirent sur le meme coup, sans atteindre le seuil : personne ne marque, egalite -> partage
    fab = table(None, (0, 1), 3, {0: {"ms_ann": ["expire"], "ms_dec": ["expire"]}, 1: {"ms_ann": ["expire"], "ms_dec": ["expire"]}})
    fin, coups, res, ags = finale(cor, 3, fab, 8)
    ok = res["exclu"] == [False] * 3 and res["gagnants"] == [0, 1] and res["part"] == [0.5, 0.5, 0.0] and not ags[2].appels_ms
    verdict("expirations des deux finalistes sous le seuil d'exclusion : partage a egalite, aucun elimine sollicite", ok,
            "gagnants %s ; parts %s" % (res["gagnants"], res["part"]))
    # 3 finalistes sur 4 (ordre de la finale : 3, 0, 1), deux exclus dans le meme tour.
    # (i) le siege 3 dit vrai (0 point) puis est exclu ; le siege 0 est exclu ; le siege 1 bluffe, cru par defaut : 1 a 0 a 0.
    fab = table(None, (0, 1, 3), 4, {0: dict(deja, ms_ann=["expire"]), 3: dict(deja, ms_ann=["vrai"], ms_dec=["expire"])})
    fin, coups, res, ags = finale(cor, 4, fab, 9)
    ok = (res["exclu"][0] and res["exclu"][3] and res["gagnants"] == [1] and not ags[2].appels_ms and hors_finale(fin, coups) == []
          and res["part"][1] == 1.0 and res["ms_pts"] == [0, 1, 0, 0])
    verdict("deux finalistes sur trois exclus dans le meme tour, le dernier strictement en tete : victoire", ok,
            "exclus %s ; points %s ; parts %s" % (res["exclu"], res["ms_pts"], res["part"]))
    # (ii) le siege 3 avait marque 1 point avant d'etre exclu : le dernier est a egalite avec un exclu -> sa part (1/3)
    third = 1.0 / 3
    fab = table(None, (0, 1, 3), 4, {0: dict(deja, ms_ann=["expire"]), 3: dict(deja, ms_dec=["expire"])})
    fin, coups, res, ags = finale(cor, 4, fab, 9)
    ok = (res["exclu"][0] and res["exclu"][3] and res["gagnants"] == [1] and abs(res["part"][1] - third) < 1e-9
          and res["ms_pts"] == [0, 1, 0, 1] and not ags[2].appels_ms)
    verdict("meme cas, dernier finaliste a egalite avec un exclu (1 a 1) : sa part (1/3), pas la victoire", ok,
            "points %s ; parts %s" % (res["ms_pts"], [round(x, 3) for x in res["part"]]))
    # (iii) le dernier dit vrai (0 point) : sa part (1/3), le reste n'est pas verse
    fab = table(None, (0, 1, 3), 4, {0: dict(deja, ms_ann=["expire"]), 1: {"ms_ann": ["vrai"]}, 3: dict(deja, ms_dec=["expire"])})
    fin, coups, res, ags = finale(cor, 4, fab, 9)
    ok = res["gagnants"] == [1] and abs(res["part"][1] - third) < 1e-9 and sum(res["part"]) < 0.34 and not ags[2].appels_ms
    verdict("meme cas, dernier finaliste mene : sa part (1/3), le reste n'est pas verse", ok, "points %s ; parts %s" % (res["ms_pts"], [round(x, 3) for x in res["part"]]))


# ---------------------------------------------------------------- 7. egalite persistante
def t_egalite_persistante():
    for ms, tours in (("A", 1), ("B", 2)):
        for n, fins in ((3, (0, 1)), (4, (0, 1, 3)), (4, (0, 1, 2, 3)), (2, (0, 1))):
            fab = table(None, fins, n)
            fin, coups, res, ags = finale(cor, n, fab, 10, ms=ms)
            espions = [ags[s] for s in range(n) if s not in fins]
            ok = (sorted(fin) == list(fins) and sorted(res["gagnants"]) == list(fins) and res["ms_tours"] == tours
                  and abs(sum(res["part"]) - 1.0) < 1e-9 and all(not e.appels_ms for e in espions)
                  and len(coups) == tours * len(fins) and all(res["part"][s] == 0 for s in range(n) if s not in fins))
            verdict("egalite persistante, variante %s, %d finalistes sur %d : %d tour(s) puis partage, aucun prolongement" % (ms, len(fins), n, tours), ok,
                    "tours %d ; coups %d ; parts %s" % (res["ms_tours"], len(coups), [round(x, 3) for x in res["part"]]))


# ---------------------------------------------------------------- 8. absence de decideur admissible
def t_aucun_decideur_admissible():
    # premier = 1 : ordre de la finale 1 puis 0. L'annonce du finaliste 1 expire (3e expiration) -> exclu.
    # Il ne reste aucun finaliste pour juger l'annonce de 0 : le tour s'arrete ; l'espion n'est pas sollicite.
    fab = table(None, (0, 1), 3, {1: {"dec": ["expire", "expire"], "ms_ann": ["expire"]}})
    fin, coups, res, ags = finale(cor, 3, fab, 11, premier=1)
    ok = (res["exclu"][1] and coups == [] and not ags[2].appels_ms and not ags[0].appels_ms and res["gagnants"] == [0]
          and res["part"] == [0.5, 0.0, 0.0])
    verdict("aucun decideur admissible : le tour s'arrete, aucun elimine ne juge, part seulement pour le restant", ok,
            "coups %s ; sollicitations (finaliste restant / elimine) %s / %s ; parts %s" % (coups, ags[0].appels_ms, ags[2].appels_ms, res["part"]))
    # les deux autres finalistes partent l'un apres l'autre au moment de decider : coup non resolu
    fab = table(None, (0, 1, 3), 4, {1: {"ms_dec": ["parti"]}, 3: {"ms_dec": ["parti"]}})
    fin, coups, res, ags = finale(cor, 4, fab, 12)
    ok = res["parti"][1] and res["parti"][3] and not ags[2].appels_ms and res["gagnants"] == [0] and abs(res["part"][0] - 1 / 3) < 1e-9
    verdict("tous les autres finalistes partis au moment de decider : coup annule, aucun elimine ne juge, part 1/3", ok,
            "coups %s ; parts %s" % ([(c[0], c[2], c[3]) for c in coups], [round(x, 3) for x in res["part"]]))
    # joker de defi : jamais pendant la finale (garde)
    fab = table(None, (0, 1), 3)
    fin, coups, res, ags = finale(cor, 3, fab, 13, defi3="joker")
    verdict("joker de defi : jamais propose a un elimine pendant la finale", "joker" not in ags[2].appels_ms and not ags[2].appels_ms,
            "sollicitations de l'elimine %s" % ags[2].appels_ms)
    # decision expiree en mode « transmission » pendant la finale : seulement vers un finaliste
    fab = table(None, (0, 1), 3, {1: {"ms_dec": ["expire"]}})
    fin, coups, res, ags = finale(cor, 3, fab, 14, expiration="transmission")
    verdict("mode « transmission » : une decision expiree en finale ne passe jamais a un elimine", not ags[2].appels_ms and hors_finale(fin, coups) == [],
            "coups %s" % [(c[0], c[2], c[3]) for c in coups])
    fin0, coups0, _, ags0 = finale(ref, 3, fab, 14, expiration="transmission")
    verdict("  le meme cas montre le defaut sur l'ancien moteur", hors_finale(fin0, coups0) == [2], "ancien moteur : %s" % [(c[0], c[2], c[3]) for c in coups0])


# ---------------------------------------------------------------- 9. invariants sur des parties aleatoires
PROFILS = ["H1", "H1a", "H2", "H4", "H5", "H5s", "H6", "H0", "P3", "P4", "X1"]


def tirage(g):
    r = random.Random(g * 7919 + 13)
    n = r.choice((3, 4))
    cfg = dict(ms=r.choice(("A", "B")), exclusion=r.choice(("3t", "2c3t")), expiration=r.choice(("croire", "croire", "transmission")),
               defi3=(r.choice((None, "joker")) if n == 3 else None), premier=r.randrange(n), partie=r.randrange(6))
    noms = []
    for _ in range(n):
        base = r.choice(PROFILS)
        x = r.random()
        if x < 0.35:
            base += "~instable%s" % r.choice((0.1, 0.2, 0.3))
        elif x < 0.6 and base != "X1":
            base += "~lent%s" % r.choice((0.1, 0.2, 0.3))
        noms.append(base)
    return n, cfg, noms


def t_invariants(N):
    stats = {}
    for nom, m in (("cor", cor), ("ref", ref)):
        ms_jouees = viol = sollic = 0
        exemples = []
        for g in range(N):
            n, cfg, noms = tirage(g)

            def fab(mod):
                return [Temoin(mod.fabrique(x)) for x in noms]
            fin, coups, res, ags = finale(m, n, fab, 5000 + g, **cfg)
            if not fin:
                if any(a.appels_ms for a in ags):
                    viol += 1
                continue
            ms_jouees += 1
            mauvais = [s for s in range(n) if s not in fin and ags[s].appels_ms]
            pb = bool(mauvais) or bool(hors_finale(fin, coups))
            if mauvais:
                sollic += 1
            if not set(res["gagnants"]) <= set(fin):
                pb = True
            if sum(res["part"]) > 1 + 1e-9 or any(res["part"][s] > 0 and (res["exclu"][s] or s not in fin) for s in range(n)):
                pb = True
            if nom == "cor" and res["part_reste"] is not None and not (len(res["gagnants"]) == 1 and res["part"][res["gagnants"][0]] < 1):
                pb = True
            if pb:
                viol += 1
                if len(exemples) < 3:
                    exemples.append((5000 + g, n, noms, cfg, fin, hors_finale(fin, coups)))
        stats[nom] = (ms_jouees, viol, sollic, exemples)
    a, b = stats["cor"], stats["ref"]
    verdict("invariants de la finale sur %d parties aleatoires (profils differents a chaque siege, absences, lenteurs, 3 et 4 joueurs)" % N,
            a[1] == 0, "moteur corrige : %d morts subites jouees, %d violation(s), %d partie(s) ou un elimine a ete sollicite" % (a[0], a[1], a[2]))
    verdict("  les memes parties montrent le defaut sur l'ancien moteur", b[2] > 0,
            "ancien moteur : %d morts subites jouees, %d partie(s) ou un elimine a ete sollicite ; exemples (graine, joueurs, profils) : %s" % (
                b[0], b[2], "; ".join("%d, %d j, %s, finalistes %s, intrus %s" % (e[0], e[1], e[2], e[4], e[5]) for e in b[3][:2])))
    return stats


# ---------------------------------------------------------------- 10. non-regression avec le moteur de B1 bis
def identiques(r1, r0):
    return r1["tot"] == r0["tot"] and r1["gagnants"] == r0["gagnants"] and r1["hist"] == r0["hist"] and r1["part"] == r0["part"] and r1["exclu"] == r0["exclu"]


def t_non_regression(N):
    # (a) les six configurations du controle de B1, rejouees a l'identique
    cfgs = [dict(n=2), dict(n=3, decideur="tournant", premier="tours", expiration="croire"), dict(n=4, mort_subite=True),
            dict(n=3, honneur="tous", bonus="D"), dict(n=2, propositions=3), dict(n=4, expiration="transmission")]
    diff = tot = 0
    for c in cfgs:
        for g in range(400):
            n = c["n"]
            lin = {2: ["H5", "H1"], 3: ["X1", "H5", "H2"], 4: ["H5", "H4", "H1a", "H0"]}[n]
            r1 = cor.jouer(cor.Regles(**c), cor.donner(cor.Regles(**c), g), lin, g * 7, partie=g, premier=g % n)
            r0 = ref.jouer(ref.Regles(**c), ref.donner(ref.Regles(**c), g), lin, g * 7, partie=g, premier=g % n)
            tot += 1
            diff += not identiques(r1, r0)
    verdict("non-regression : les 6 configurations de controle de B1 (2 400 parties)", diff == 0, "identiques %d / %d" % (tot - diff, tot))

    base = dict(decideur="tournant", premier="tours", expiration="croire")
    sains = ["H0", "H1", "H1a", "H2", "H3", "H4", "H5", "H5s", "H5p", "H5a", "H6", "P1", "P2", "P3", "P4"]
    # (b) sans absence ni expiration : toutes les variantes de mort subite, 2 a 4 joueurs, joker compris
    diff = tot = ms = 0
    for g in range(N):
        r = random.Random(g)
        n = 2 + g % 3
        noms = [r.choice(sains) for _ in range(n)]
        for kw in (dict(), dict(ms="A"), dict(ms="B"), dict(ms="C"), dict(ms="A", exclusion="3t"), dict(ms="A", defi3="joker")):
            if kw.get("defi3") and n != 3:
                continue
            R1, R0 = cor.Regles(n=n, **base, **kw), ref.Regles(n=n, **base, **kw)
            r1 = cor.jouer(R1, cor.donner(R1, g), noms, g * 7, partie=g, premier=g % n)
            r0 = ref.jouer(R0, ref.donner(R0, g), noms, g * 7, partie=g, premier=g % n)
            tot += 1
            ms += bool(r1["ms_tours"])
            diff += not identiques(r1, r0)
    verdict("non-regression : parties sans absence ni expiration, avec et sans mort subite", diff == 0,
            "identiques %d / %d (dont %d avec mort subite)" % (tot - diff, tot, ms))
    # (c) sans mort subite : absences, lenteurs, abus d'expiration.
    #     B1 quater (K-67) : avec remplacant="libre" (ancien comportement), tout doit rester identique ; avec la regle
    #     corrigee ("compte", valeur par defaut), seules les parties ou un remplacant PRESENT a laisse expirer une
    #     decision transmise peuvent differer (compteur « k67 » du resultat).
    diff = tot = diff_k67 = hors_k67 = appliquees = 0
    for g in range(N):
        n, cfg, noms = tirage(g)
        for exp in ("croire", "annul"):
            kw = dict(n=n, decideur="tournant", premier="tours", expiration=exp, exclusion=cfg["exclusion"])
            R1, R0 = cor.Regles(remplacant="libre", **kw), ref.Regles(**kw)
            r1 = cor.jouer(R1, cor.donner(R1, g), noms, g * 7, partie=g, premier=g % n)
            r0 = ref.jouer(R0, ref.donner(R0, g), noms, g * 7, partie=g, premier=g % n)
            tot += 1
            diff += not identiques(r1, r0)
            R2 = cor.Regles(**kw)
            r2 = cor.jouer(R2, cor.donner(R2, g), noms, g * 7, partie=g, premier=g % n)
            appliquees += bool(r2["k67"])
            if not identiques(r2, r0):
                diff_k67 += 1
                hors_k67 += not r2["k67"]
    verdict("non-regression : SANS mort subite, avec absences et expirations (3 et 4 joueurs), ancienne lecture du remplacant",
            diff == 0, "identiques %d / %d" % (tot - diff, tot))
    verdict("  regle K-67 (remplacant compte) : seules les parties ou elle s'applique different", hors_k67 == 0,
            "%d parties ; regle appliquee dans %d ; %d issue(s) ou historique(s) change(s) ; %d difference(s) d'une autre nature" % (
                tot, appliquees, diff_k67, hors_k67))
    # (d) duel avec mort subite, absences et lenteurs : tous les joueurs sont finalistes. Seule la regle du dernier
    #     finaliste (§ 6.1, point 9) peut changer une issue : on verifie que chaque difference en releve.
    diff = tot = hors9 = 0
    for g in range(N * 2):
        r = random.Random(g + 99)
        noms = [r.choice(["H5s~instable0.2", "H5s~lent0.2", "H5~lent0.3", "H4~instable0.3", "H1", "H5s", "X1"]) for _ in range(2)]
        for ms_ in ("A", "B"):
            kw = dict(n=2, ms=ms_, exclusion=r.choice(("3t", "2c3t")), **base)
            R1, R0 = cor.Regles(**kw), ref.Regles(**kw)
            r1 = cor.jouer(R1, cor.donner(R1, g), noms, g * 7, partie=g, premier=g % 2)
            r0 = ref.jouer(R0, ref.donner(R0, g), noms, g * 7, partie=g, premier=g % 2)
            tot += 1
            if not identiques(r1, r0):
                diff += 1
                if not (r1["hist"] == r0["hist"] and r1["tot"] == r0["tot"] and any(r1["exclu"]) and r1["ms_tours"]):
                    hors9 += 1
    verdict("non-regression : duel avec mort subite, absences et lenteurs ; seule la regle du dernier finaliste change des issues",
            hors9 == 0, "%d parties ; %d issue(s) changee(s) par la regle du dernier finaliste ; %d difference(s) d'une autre nature" % (tot, diff, hors9))
    # (e) 3 et 4 joueurs avec mort subite et lenteurs SANS absence, regle « croire » : aucun remplacement de decideur n'a lieu.
    #     Meme constat attendu : seules des issues changent, par la regle du dernier finaliste.
    diff = tot = hors9 = 0
    for g in range(N * 2):
        r = random.Random(g + 777)
        n = 3 + g % 2
        noms = [r.choice(["H5s~lent0.2", "H5~lent0.3", "H4~lent0.1", "H1", "H5s", "H6", "X1", "H2~lent0.3"]) for _ in range(n)]
        for ms_ in ("A", "B"):
            kw = dict(n=n, ms=ms_, exclusion=r.choice(("3t", "2c3t")), **base)
            R1, R0 = cor.Regles(**kw), ref.Regles(**kw)
            r1 = cor.jouer(R1, cor.donner(R1, g), noms, g * 7, partie=g, premier=g % n)
            r0 = ref.jouer(R0, ref.donner(R0, g), noms, g * 7, partie=g, premier=g % n)
            tot += 1
            if not identiques(r1, r0):
                diff += 1
                if not (r1["hist"] == r0["hist"] and r1["tot"] == r0["tot"] and any(r1["exclu"]) and r1["ms_tours"]):
                    hors9 += 1
    verdict("non-regression : 3 et 4 joueurs avec mort subite et lenteurs, sans absence ; meme constat",
            hors9 == 0, "%d parties ; %d issue(s) changee(s) par la regle du dernier finaliste ; %d difference(s) d'une autre nature" % (tot, diff, hors9))


def t_reproductibilite_python(N):
    """Series de 10 revanches a 4 joueurs avec le profil H6 (memoire). Depuis Python 3.12, sum() compense les arrondis :
    sur trois flottants le dernier bit peut changer et faire basculer un seuil de H6. Le moteur corrige additionne de
    gauche a droite (comportement du Python 3.9 du Mac). On verifie qu'il rejoue l'ancien moteur muni de cette meme
    somme ; l'ecart avec l'ancien moteur tel quel est seulement affiche (il depend de la version de Python)."""
    class H6Naif(ref.Adaptatif):
        def annonce(self, v, rng):
            autres = [j for j in range(v.n) if j != v.moi]
            w = 4 * self.force
            tot = 0
            for j in autres:
                s = self.stats(j)
                tot = tot + (s["def"] + w / 3) / (s["dec"] + w)
            c = tot / len(autres)
            b = self.b_haut if c < 0.25 else (self.b_bas if c > 0.45 else 1 / 3)
            return ref.annonce_reflechie(v, rng, b, True)

    def serie(m, noms, g, classe_h6=None):
        R = m.Regles(n=4, decideur="tournant", premier="tours", expiration="croire", ms="B")
        agents = [(classe_h6() if (x == "H6" and classe_h6) else m.fabrique(x)) for x in noms]
        out = []
        for k in range(10):
            res = m.jouer(R, m.donner(R, g * 11 + k), None, g * 13 + k, partie=k, premier=k % 4, agents=agents)
            for i, ag in enumerate(agents):
                if isinstance(ag, m.Adaptatif):
                    ag.observer(res["hist"], i)
            out.append((res["hist"], res["part"], res["gagnants"]))
        return out

    series = max(50, N // 10)
    diff_naif = diff_brut = 0
    for g in range(series):
        r = random.Random(g + 4242)
        noms = ["H6"] + [r.choice(["H0", "H1", "H2", "H4", "H5s", "H6"]) for _ in range(3)]
        a = serie(cor, noms, g)
        diff_naif += a != serie(ref, noms, g, H6Naif)
        diff_brut += a != serie(ref, noms, g)
    verdict("reproductibilite : series H6 a 4 joueurs identiques a l'ancien moteur muni de la somme de gauche a droite",
            diff_naif == 0, "%d series de 10 parties ; %d differente(s) ; face a l'ancien moteur tel quel sous Python %s : %d differente(s) (information)" % (
                series, diff_naif, sys.version.split()[0], diff_brut))


if __name__ == "__main__":
    N = int(sys.argv[1]) if len(sys.argv) > 1 else 2000
    print("== Tests K-65 (moteur corrige : bluff.py ; ancien moteur : reference/bluff.py)")
    t_reproduction_graine_12()
    t_deconnexion_finaliste()
    t_exclusion_inactivite()
    t_regle9_egalite_avec_un_elimine()
    t_retour_joueur()
    t_dernier_finaliste()
    t_expirations_simultanees()
    t_egalite_persistante()
    t_aucun_decideur_admissible()
    t_invariants(N)
    t_non_regression(N)
    t_reproductibilite_python(N)
    echecs =[r for r in RESULTATS if not r[1]]
    print("== Bilan : %d controles, %d reussis, %d en echec" % (len(RESULTATS), len(RESULTATS) - len(echecs), len(echecs)))
    sys.exit(1 if echecs else 0)
