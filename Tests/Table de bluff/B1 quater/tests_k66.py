# -*- coding: utf-8 -*-
"""B1 quater - Tests automatiques K-66 : recompenses, exclusions et arrets anticipes.

Usage, depuis le dossier de la copie de travail :   python tests_k66.py [N]
  N = nombre de parties aleatoires du bloc d'invariants (4000 par defaut). Code de sortie 0 si tout passe, 1 sinon.

Deux etats sont compares :
  - « apres » : modules de la copie de travail (bluff.py, cloture.py, eco_ter.py) ;
  - « avant » : modules de B1 ter inchanges (reference_ter/ dans l'archive, ../B1 ter/ dans le depot), rejoues dans un processus separe (temoin_ter.py).
Regles appliquees : celles deja etablies (voir l'en-tete de cloture.py). Rien n'est valide par ces tests : les seuils
d'admissibilite restent des hypotheses de travail."""
import json
import math
import os
import random
import subprocess
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
os.chdir(ICI)
sys.path.insert(0, ICI)
import bluff as cor  # noqa: E402
import cloture as C  # noqa: E402
import eco_ter as E  # noqa: E402
import ter_2_k64 as K  # noqa: E402
import tests_k65 as T  # noqa: E402  (outils : joueurs scriptes)
import chemins  # noqa: E402  (modules de B1 ter inchanges : copie locale ou ../B1 ter/)

GRILLE = E.GRILLES[K.GR]
RESULTATS = []


def verdict(nom, ok, detail=""):
    RESULTATS.append((nom, bool(ok), detail))
    print("%s  %s%s" % ("OK    " if ok else "ECHEC ", nom, (" | " + detail) if detail else ""), flush=True)


def temoin(cas):
    r = subprocess.run([sys.executable, "-I", "-B", os.path.join(ICI, "temoin_ter.py"), cas],
                       cwd=chemins.REFERENCE_TER, capture_output=True, text=True)
    if r.returncode:
        raise RuntimeError(r.stderr[-800:])
    return json.loads(r.stdout.strip().splitlines()[-1])


def S(base, **kw):
    return T.Scripte(cor, base, **kw)


def partie(n, agents, graine=1, premier=0, num=0, reseau=None, **kw):
    regles = dict(decideur="tournant", premier="tours", expiration="croire", ms="A", exclusion="3t")
    regles.update(kw)
    R = cor.Regles(n=n, **regles)
    p = T.partie_temoin(cor)(R, cor.donner(R, graine), agents, random.Random(graine * 7), random.Random((graine * 7) ^ 0x5EED), num)
    p.reseau = reseau
    for ag in agents:
        ag.partie = p
    return p.jouer(premier), p


def credits(cl, i):
    return C.montant(GRILLE[cl["palier"]], cl["credit"][i])


def xp(cl, i):
    return round(25 * cl["xp"][i], 1)


def bilan(cl, n):
    return "statuts %s ; Credits %s ; XP %s ; series %s" % (cl["statut"], [credits(cl, i) for i in range(n)],
                                                             [xp(cl, i) for i in range(n)], cl["serie"])


# ---------------------------------------------------------------- 1. les deux donnes de la contre-verification
def t_controle_externe():
    avant = temoin("controle")
    a0, a1 = avant
    verdict("AVANT (B1 ter inchange) : le joueur inactif et exclu recoit 25 XP dans les deux donnes",
            a0["exclu"][0] and a1["exclu"][0] and a0["xp"][0] == 25.0 and a1["xp"][0] == 25.0,
            "XP du siege exclu : %s et %s" % (a0["xp"][0], a1["xp"][0]))
    verdict("AVANT : son adversaire recoit la recompense complete apres l'arret anticipe (donne 0)",
            a0["arret"] and a0["brut"][1] == 150.0, "Credits bruts %s ; XP %s" % (a0["brut"], a0["xp"]))
    apres = []
    for d in (0, 1):
        g = 2026 * 1000003 + d
        r = cor.Regles(n=2, **E.REGLES)
        x = cor.jouer(r, cor.donner(r, g), ["X6", "H5s"], g * 37, partie=2 * d, premier=d % 2)
        y = E.issue_de(x, random.Random(1), ["typique"])
        z = E.session(dict(n=2, ech=[y], rythme="typique"), K.GR, K.PROTS[1], random.Random(1), K.SEUILS[2], duree=y[2]["typique"] + 1)
        apres.append((x, y, z, C.cloturer(x)))
    ok = all(x["exclu"][0] and z["brut"][0] == 0 and z["xp"][0] == 0 and cl["statut"][0] == "exclu"
             and cl["serie"][0] == "zero" and not cl["progression"][0] for x, y, z, cl in apres)
    verdict("APRES : le joueur exclu pour inactivite ne recoit aucun Credit, aucune XP, aucune progression (2 donnes)", ok,
            " ; ".join("donne %d : Credits %s, XP %s, statut %s" % (d, z["brut"], z["xp"], cl["statut"][0]) for d, (x, y, z, cl) in enumerate(apres)))
    x, y, z, cl = apres[0]
    verdict("APRES : aucune victoire automatique ni recompense complete pour l'autre joueur (donne 0)",
            z["brut"][1] == 0 and cl["statut"][1] == "restant_neutre" and cl["serie"][1] == "neutre" and not cl["victoire"][1],
            "Credits %s ; statut %s ; serie %s ; tours termines %s ; motif %s" % (z["brut"], cl["statut"][1], cl["serie"][1], cl["tours"], cl["motif"]))
    verdict("APRES : le joueur reste actif garde son admissibilite malgre l'inactivite de l'autre (C9)",
            all(cl["adm_eco"][1] and cl["adm_comp"][1] for _, _, _, cl in apres),
            "actions manuelles / occasions offertes du siege actif : %s" % ["%d/%d" % (cl["manuel"][1], cl["occasions"][1]) for _, _, _, cl in apres])
    same = (apres[0][0]["tot"] == a0["tot"] and apres[0][0]["gagnants"] == a0["gagnants"] and apres[1][0]["nul"] == a1["nul"])
    verdict("le deroulement des deux parties est inchange ; seule la cloture change", same, "scores %s et %s" % (apres[0][0]["tot"], apres[1][0]["tot"]))


# ---------------------------------------------------------------- 2. cas construits (duel)
def t_forfait_duel():
    # ordre du duel (premier = 0) : tour 1 siege 0 puis 1 ; tour 2 siege 1 puis 0 ; tour 3 siege 0 puis 1
    # siege 0 = restant ; siege 1 = adversaire. « bluff » cru = 1 point secret pour l'annonceur.
    res, _ = partie(2, [S("P1", ann=["bluff", "bluff", "vrai"]), S("P1", dec=["ok", "ok", "parti"])])
    cl = C.cloturer(res)
    verdict("forfait : adversaire engage parti apres 2 tours complets, restant strictement en tete -> victoire au prorata (100 Credits, grille 150)",
            cl["statut"] == ["victoire_forfait", "abandon"] and credits(cl, 0) == 100 and credits(cl, 1) == 0 and xp(cl, 1) == 0
            and abs(cl["xp"][0] - 2 / 3) < 1e-9 and res["tot"] == [2, 0], bilan(cl, 2) + " ; scores %s" % res["tot"])
    verdict("  jamais la recompense complete automatique (150) apres un depart", credits(cl, 0) < GRILLE[2], "verse %d < %d" % (credits(cl, 0), GRILLE[2]))

    res, _ = partie(2, [S("P1"), S("P1", ann=["bluff", "bluff"], dec=["ok", "ok", "parti"])])
    cl = C.cloturer(res)
    verdict("depart du MENEUR : le restant, mene, ne gagne pas ; le meneur parti ne recoit rien",
            cl["statut"] == ["restant_neutre", "abandon"] and credits(cl, 0) == 0 and credits(cl, 1) == 0 and res["tot"] == [0, 2]
            and cl["serie"] == ["neutre", "zero"], bilan(cl, 2) + " ; scores %s" % res["tot"])

    res, _ = partie(2, [S("P1", ann=["bluff", "bluff", "vrai"]), S("P1", ann=["bluff", "bluff"], dec=["ok", "ok", "parti"])])
    cl = C.cloturer(res)
    verdict("depart a EGALITE (2 a 2) : aucune victoire pour le restant", cl["statut"][0] == "restant_neutre" and credits(cl, 0) == 0 and res["tot"] == [2, 2],
            bilan(cl, 2) + " ; scores %s" % res["tot"])

    res, _ = partie(2, [S("P1", ann=["bluff", "bluff"]), S("P1", dec=["ok", "parti"])])
    cl = C.cloturer(res)
    verdict("depart AVANT deux tours complets, restant en tete : ni victoire, ni Credit, ni XP partielle",
            cl["statut"][0] == "restant_neutre" and credits(cl, 0) == 0 and xp(cl, 0) == 0 and cl["tours"] == [1, 2] and res["tot"][0] > res["tot"][1],
            bilan(cl, 2) + " ; tours termines %s ; scores %s" % (cl["tours"], res["tot"]))

    res, _ = partie(2, [S("P1"), S("P1", dec=["ok", "ok", "parti"])])
    cl = C.cloturer(res)
    verdict("depart sur un score nul (0 a 0) : aucune victoire", cl["statut"][0] == "restant_neutre" and credits(cl, 0) == 0 and res["tot"] == [0, 0], bilan(cl, 2))

    # deconnexion non recuperee (meme deroulement que le premier cas, mais le depart est une deconnexion)
    res, _ = partie(2, [S("P1", ann=["bluff", "bluff", "vrai"]), S("P1", dec=["ok", "ok", "parti"])])
    cl1 = C.cloturer(res, depart={1: "deco"}, protege=[True, True])
    cl2 = C.cloturer(res, depart={1: "deco"}, protege=[True, False])
    verdict("deconnexion non recuperee PROTEGEE (1re en 24 h) : neutre, aucun Credit, XP partielle au prorata",
            cl1["statut"][1] == "deco_protegee" and credits(cl1, 1) == 0 and abs(cl1["xp"][1] - 2 / 3) < 1e-9 and cl1["serie"][1] == "neutre", bilan(cl1, 2))
    verdict("deconnexion non recuperee suivante (non protegee) : defaite, series a 0, aucune XP",
            cl2["statut"][1] == "deco_non_protegee" and credits(cl2, 1) == 0 and xp(cl2, 1) == 0 and cl2["serie"][1] == "zero", bilan(cl2, 2))
    verdict("  le restant garde la meme victoire par forfait dans les deux cas", cl1["statut"][0] == cl2["statut"][0] == "victoire_forfait" and credits(cl1, 0) == credits(cl2, 0) == 100)

    # inactif total : exclu ; le restant n'a aucun adversaire engage
    res, _ = partie(2, [S("P3"), S("P1", ann=["expire"] * 3, dec=["expire"] * 3)])
    cl = C.cloturer(res)
    verdict("adversaire totalement inactif (3 delais expires) : exclu sans rien ; le restant, en tete, ne gagne pas (aucun adversaire engage)",
            cl["statut"] == ["restant_neutre", "exclu"] and credits(cl, 0) == 0 and xp(cl, 1) == 0 and res["arret"] and cl["manuel"][1] == 0,
            bilan(cl, 2) + " ; scores %s ; actions manuelles %s" % (res["tot"], cl["manuel"]))
    verdict("  T3 : l'annonce faite a la main compte pour son auteur meme si la decision adverse a expire",
            cl["manuel"][0] == cl["occasions"][0] >= 1 and cl["adm_comp"][0], "siege actif : %d action(s) manuelle(s) sur %d occasion(s) offerte(s)" % (cl["manuel"][0], cl["occasions"][0]))

    # exclusion sur la toute derniere action : la partie est allee au bout
    res, _ = partie(2, [S("P1", ann=["bluff", "bluff", "bluff"]), S("P1", dec=["expire", "expire", "ok"], ann=["ok", "ok", "expire"])])
    cl = C.cloturer(res)
    verdict("adversaire engage exclu a sa toute derniere action, partie allee au bout, restant strictement en tete : victoire complete (3 tours sur 3)",
            cl["statut"] == ["victoire_forfait", "exclu"] and credits(cl, 0) == 150 and xp(cl, 1) == 0 and credits(cl, 1) == 0 and not res["arret"],
            bilan(cl, 2) + " ; tours %s ; scores %s" % (cl["tours"], res["tot"]))


# ---------------------------------------------------------------- 3. cas construits (3 et 4 joueurs)
def t_tables():
    res, _ = partie(3, [S("P3"), S("P1"), S("P1", ann=["expire"] * 3, dec=["expire"] * 3)])
    cl = C.cloturer(res)
    verdict("3 joueurs, un inactif exclu, deux terminent : classement des presents, palier 2a ramene a 2 joueurs, exclu sans rien",
            cl["statut"] == ["victoire", "defaite", "exclu"] and cl["palier"] == 2 and credits(cl, 0) == 150 and xp(cl, 0) == 25 and xp(cl, 1) == 25
            and xp(cl, 2) == 0 and credits(cl, 2) == 0 and not res["arret"], bilan(cl, 3) + " ; palier %d" % cl["palier"])

    res, _ = partie(4, [S("P3"), S("P1"), S("P1", ann=["ok", "parti"]), S("P1", ann=["ok", "parti"])])
    cl = C.cloturer(res)
    verdict("4 joueurs, deux departs apres un tour, deux terminent : presents 25 XP, partants 0, palier 2a (8 annonces -> 2 joueurs)",
            cl["statut"] == ["victoire", "defaite", "abandon", "abandon"] and cl["palier"] == 2 and [xp(cl, i) for i in range(4)] == [25, 25, 0, 0]
            and credits(cl, 0) == 150, bilan(cl, 4) + " ; palier %d" % cl["palier"])

    res, _ = partie(4, [S("P3"), S("P1"), S("P1"), S("P1", ann=["ok", "ok", "parti"])])
    cl = C.cloturer(res)
    verdict("4 joueurs, un depart tardif (2 annonces faites), trois terminent : palier 2a a 3 joueurs (11 annonces)",
            cl["palier"] == 3 and credits(cl, 0) == 340 and cl["statut"][3] == "abandon", bilan(cl, 4) + " ; palier %d" % cl["palier"])

    # table complete sans incident : aucune cloture particuliere
    res, _ = partie(3, [S("P3"), S("P1"), S("P1")])
    cl = C.cloturer(res)
    verdict("table complete sans incident : la cloture ne signale rien (chemin de calcul historique)",
            C.resume(cl) is None and cl["statut"] == ["victoire", "defaite", "defaite"] and cl["palier"] == 3, bilan(cl, 3))


# ---------------------------------------------------------------- 4. invariants sur des parties aleatoires
PROFILS = ["H1", "H2", "H4", "H5", "H5s", "H6", "X1", "X6", "P1", "P3"]


def tirage(g):
    r = random.Random(g * 104729 + 7)
    n = r.choice((2, 2, 3, 4))
    noms = []
    for _ in range(n):
        base = r.choice(PROFILS)
        x = r.random()
        if base not in ("X1", "X6"):
            if x < 0.25:
                base += "~instable%s" % r.choice((0.1, 0.3))
            elif x < 0.55:
                base += "~lent%s" % r.choice((0.2, 0.4))
        noms.append(base)
    return n, noms, dict(ms=r.choice(("A", "A", "B")), exclusion=r.choice(("3t", "3t", "2c3t"))), r


class Fugueur:
    """Enveloppe un joueur simule : il quitte la partie (sentinelle PARTI) a sa k-ieme sollicitation."""

    def __init__(self, agent, k):
        self.agent, self.k, self.nom, self.vu = agent, k, agent.nom + "+fugue", 0

    def _x(self):
        self.vu += 1
        return self.vu >= self.k

    def annonce(self, v, rng):
        return cor.PARTI if self._x() else self.agent.annonce(v, rng)

    def decision(self, v, a, val, rng):
        return cor.PARTI if self._x() else self.agent.decision(v, a, val, rng)

    def joker(self, v, a, val, rng):
        return self.agent.joker(v, a, val, rng)


def t_invariants(N):
    viol = []
    stat = {}
    faux_xp = faux_credit = incidents = 0
    for g in range(N):
        n, noms, kw, r = tirage(g)
        agents = [cor.fabrique(x) for x in noms]
        depart = {}
        if r.random() < 0.35:
            s = r.randrange(n)
            agents[s] = Fugueur(agents[s], r.randrange(1, 9))
            depart[s] = r.choice(("quitter", "deco"))
        R = cor.Regles(n=n, decideur="tournant", premier="tours", expiration="croire", **kw)
        res = cor.jouer(R, cor.donner(R, g), None, g * 7, partie=g, premier=g % n, agents=agents)
        protege = [r.random() < 0.7 for _ in range(n)]
        cl = C.cloturer(res, protege=protege, depart=depart)
        pb = C.verifier(res, cl, GRILLE)
        # depart : jamais plus qu'en restant (0 Credit ; XP partielle seulement pour une deconnexion protegee apres 2 tours)
        for i in range(n):
            if res["parti"][i] and (cl["credit"][i] > 0 or (cl["xp"][i] > 0 and not (cl["statut"][i] == "deco_protegee" and cl["tours"][i] >= 2))):
                pb.append("depart recompense")
            if res["exclu"][i] and not res["parti"][i] and (cl["xp"][i] > 0 or cl["credit"][i] > 0):
                pb.append("exclu recompense")
        if pb:
            viol.append((g, noms, pb[:2]))
        for s in cl["statut"]:
            stat[s] = stat.get(s, 0) + 1
        if cl["incident"]:
            incidents += 1
            # ce que payait l'ancienne liaison (B1 ter) : XP a tous les sieges, recompense complete au « gagnant »
            if any(res["exclu"][i] and not res["parti"][i] for i in range(n)):
                faux_xp += 1
            if res["arret"] and res["gagnants"] and credits(cl, res["gagnants"][0]) < GRILLE[n]:
                faux_credit += 1
    verdict("invariants de cloture sur %d parties aleatoires (2 a 4 joueurs ; inactifs, lents, instables, departs)" % N, not viol,
            "%d violation(s)%s ; %d parties avec incident ; statuts : %s" % (
                len(viol), (" ; exemples %s" % viol[:2]) if viol else "", incidents, ", ".join("%s %d" % kv for kv in sorted(stat.items()))))
    verdict("  les memes parties montrent le defaut de l'ancienne liaison", faux_xp > 0 and faux_credit > 0,
            "%d parties ou un exclu aurait recu l'XP de participation ; %d arrets anticipes ou le restant aurait recu la recompense complete" % (faux_xp, faux_credit))


# ---------------------------------------------------------------- 5. liaison avec le modele economique
def t_liaison_economie():
    R = cor.Regles(n=2, **E.REGLES)
    ech = []
    for i in range(300):
        g = 910000 + i
        x = cor.jouer(R, cor.donner(R, g), ["X6", "H5s"], g * 7, partie=g, premier=g % 2)
        ech.append(E.issue_de(x, random.Random(g), ("typique",)))
    m = E.moyenne(dict(n=2, ech=ech, rythme="typique"), K.GR, K.PROTS[1], K.SEUILS[2], H=40, graine=1)
    verdict("une heure de duels contre un compte inactif (X6) : aucun Credit ni XP pour personne",
            m["brut"] == [0.0, 0.0] and m["xp"] == [0.0, 0.0] and all(len(e) == 5 for e in ech),
            "Credits bruts %s ; XP %s ; %.0f parties par heure" % (m["brut"], m["xp"], m["parties"]))

    R3 = cor.Regles(n=3, **E.REGLES)
    ech = []
    for i in range(300):
        g = 920000 + i
        x = cor.jouer(R3, cor.donner(R3, g), ["H5s", "H1", "X6"], g * 7, partie=g, premier=g % 3)
        ech.append(E.issue_de(x, random.Random(g), ("typique",)))
    m = E.moyenne(dict(n=3, ech=ech, rythme="typique"), K.GR, K.PROTS[0], K.SEUILS[3], H=40, graine=1)
    paliers = sorted(set(e[4]["palier"] for e in ech if len(e) == 5))
    verdict("table de 3 avec un compte inactif : il ne recoit rien ; les deux autres jouent pour le palier de 2 joueurs",
            m["brut"][2] == 0 and m["xp"][2] == 0 and m["brut"][0] > 0 and paliers == [2],
            "Credits bruts %s ; XP %s ; paliers %s" % ([round(v) for v in m["brut"]], [round(v) for v in m["xp"]], paliers))

    # non-regression : tables completes sans incident, memes nombres qu'avec les modules de B1 ter
    avant = temoin("session")
    import temoin_ter
    apres = json.loads(json.dumps(temoin_ter.session()))
    diff = [(a["noms"], k) for a, b in zip(avant, apres) for k in a if a[k] != b[k]]
    verdict("non-regression economique : %d tables completes x 2 rythmes x 3 protections, memes nombres au bit pres qu'en B1 ter" % len(avant),
            not diff and all(a["champs"] == [4] for a in apres), "%d ecart(s)%s" % (len(diff), (" : %s" % diff[:3]) if diff else ""))

    # les profils des scenarios economiques de B1 ter ne declenchent aucune cloture particuliere
    autres = 0
    tot = 0
    for i, sc in enumerate(K.HONNETES):
        noms, n = list(sc[2]), sc[3]
        for j in range(120):
            e = E.w_issue((noms, n, 600000 + 10000 * i + j, ("typique",), sc[4], E.REGLES))
            tot += 1
            autres += len(e) != 4
    verdict("les 13 scenarios economiques honnetes de B1 ter ne contiennent aucune partie avec incident : leurs chiffres publies ne dependent pas de K-66",
            autres == 0, "%d parties rejouees ; %d avec incident" % (tot, autres))


if __name__ == "__main__":
    N = int(sys.argv[1]) if len(sys.argv) > 1 else 4000
    print("== Tests K-66 (apres : copie de travail ; avant : modules de B1 ter inchanges, %s)" % chemins.MODE)
    t_controle_externe()
    t_forfait_duel()
    t_tables()
    t_invariants(N)
    t_liaison_economie()
    echecs = [r for r in RESULTATS if not r[1]]
    print("== Bilan : %d controles, %d reussis, %d en echec" % (len(RESULTATS), len(RESULTATS) - len(echecs), len(echecs)))
    sys.exit(1 if echecs else 0)
