# -*- coding: utf-8 -*-
"""B1 quater - Tests automatiques K-67 : expirations d'un remplacant, deconnexions et reconnexions (C12).

Usage, depuis le dossier de la copie de travail :   python tests_k67.py [N]
  N = nombre de parties aleatoires par bloc (3000 par defaut). Code de sortie 0 si tout passe, 1 sinon.

Trois moteurs :
  - cor : bluff.py                 (copie de travail B1 quater) ;
  - ter : bluff.py de B1 ter (reference_ter/ dans l'archive, ../B1 ter/ dans le depot ; moteur inchange) : montre le defaut « avant ».
Partie A : regle K-67 sans horloge (joueurs scriptes, comme en B1 ter).
Partie B : couche d'essai C12 (classe Reseau : connexions datees, siege reserve 30 s cumulees, suspension).
Partie C : mesures ciblees (aucune campagne complete relancee).
Les durees et la couche Reseau sont des HYPOTHESES DE TRAVAIL ; rien n'est valide par ces tests."""
import importlib.util
import os
import random
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
os.chdir(ICI)
sys.path.insert(0, ICI)
import bluff as cor  # noqa: E402
import cloture as C  # noqa: E402
import eco_ter as E  # noqa: E402
import tests_k65 as T  # noqa: E402  (outils : joueurs scriptes, table d'egalite)

import chemins  # noqa: E402  (modules de B1 ter inchanges : copie locale ou ../B1 ter/)
_spec = importlib.util.spec_from_file_location("bluff_b1ter", os.path.join(chemins.REFERENCE_TER, "bluff.py"))
ter = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(ter)

GRILLE = E.GRILLES["150/340/600"]
RESULTATS = []


def verdict(nom, ok, detail=""):
    RESULTATS.append((nom, bool(ok), detail))
    print("%s  %s%s" % ("OK    " if ok else "ECHEC ", nom, (" | " + detail) if detail else ""), flush=True)


def partie(m, n, agents, graine=1, premier=0, num=0, reseau=None, **kw):
    regles = dict(decideur="tournant", premier="tours", expiration="croire", ms="A", exclusion="3t")
    regles.update(kw)
    R = m.Regles(n=n, **regles)
    p = T.partie_temoin(m)(R, m.donner(R, graine), agents, random.Random(graine * 7), random.Random((graine * 7) ^ 0x5EED), num)
    if reseau is not None:
        p.reseau = reseau
    for ag in agents:
        ag.partie = p
    return p.jouer(premier), p


def S(base, m=cor, **kw):
    return T.Scripte(m, base, **kw)


def credits(cl, i):
    return C.montant(GRILLE[cl["palier"]], cl["credit"][i])


def pres(a, b, eps=1e-6):
    return abs(a - b) < eps


# =============================================================== A. regle K-67 (sans horloge)
def t_cas_externe():
    """Cas de la contre-verification : trois finalistes ; le decideur est deconnecte ; son remplacant se tait."""
    scripts = {1: {"ms_dec": ["absent"]}, 2: {"ms_dec": ["expire"]}}
    out = {}
    for nom, m, kw in (("avant", ter, {}), ("apres", cor, {}), ("libre", cor, dict(remplacant="libre"))):
        agents = T.table(None, (0, 1, 2), 3, scripts)(m)
        res, p = partie(m, 3, agents, graine=12, **kw)
        out[nom] = (res, p, agents)
    r0, p0, _ = out["avant"]
    r1, p1, a1 = out["apres"]
    r2, p2, _ = out["libre"]
    fin0 = [h[:4] for h in r0["hist"][r0["ms_debut"]:]]
    verdict("AVANT (B1 ter inchange) : le remplacant laisse expirer son delai, aucune expiration n'est comptee",
            p0.exp_t == [0, 0, 0] and r0["exp_dec"] == 0, "expirations par siege %s ; decisions expirees %d ; finale %s" % (p0.exp_t, r0["exp_dec"], fin0))
    verdict("APRES : l'expiration est comptee une fois, au remplacant seul ; rien pour le joueur deconnecte",
            p1.exp_t == [0, 0, 1] and r1["exp_dec"] == 1 and r1["exp_rempl"] == 1 and r1["cloture"]["abs"][1] == 1 and p1.exp_t[1] == 0,
            "expirations par siege %s ; decisions expirees %d ; absences reconnues %s ; sollicitations du remplacant %s" % (
                p1.exp_t, r1["exp_dec"], r1["cloture"]["abs"], a1[2].appels_ms))
    verdict("  le coup reste resolu par « croire » et l'issue de cette partie ne change pas (une seule expiration)",
            r1["hist"] == r0["hist"] and r1["part"] == r0["part"] and not any(r1["exclu"]), "parts %s" % [round(x, 3) for x in r1["part"]])
    verdict("  lecture de comparaison remplacant=\"libre\" : resultat identique a B1 ter",
            p2.exp_t == [0, 0, 0] and r2["hist"] == r0["hist"] and r2["part"] == r0["part"] and r2["exp_rempl_libre"] == 1,
            "expirations par siege %s" % p2.exp_t)


def t_troisieme_delai():
    """Le remplacant a deja deux expirations : la decision transmise qu'il laisse expirer est sa troisieme."""
    scripts = {1: {"ms_dec": ["absent"]}, 2: {"dec": ["expire", "expire"], "ms_dec": ["expire"]}}
    agents0 = T.table(None, (0, 1, 2), 3, scripts)(ter)
    r0, p0 = partie(ter, 3, agents0, graine=12)
    agents1 = T.table(None, (0, 1, 2), 3, scripts)(cor)
    r1, p1 = partie(cor, 3, agents1, graine=12)
    cl = C.cloturer(r1)
    verdict("AVANT : avec deux expirations deja comptees, le remplacant muet reste finaliste et partage la recompense",
            p0.exp_t == [0, 0, 2] and not r0["exclu"][2] and r0["part"][2] > 0, "expirations %s ; parts %s" % (p0.exp_t, [round(x, 3) for x in r0["part"]]))
    verdict("APRES : troisieme delai expire -> exclu pour inactivite, elimine de la finale, aucune part",
            p1.exp_t == [0, 0, 3] and r1["exclu"][2] and r1["part"][2] == 0 and r1["cloture"]["cause"][2] == "inactif"
            and pres(sum(r1["part"]), 1.0) and r1["part"][0] == r1["part"][1] == 0.5,
            "expirations %s ; exclus %s ; parts %s" % (p1.exp_t, r1["exclu"], [round(x, 3) for x in r1["part"]]))
    verdict("  cloture : l'exclu ne recoit ni Credit, ni XP, ni progression ; les deux autres se partagent le palier",
            cl["statut"] == ["partage", "partage", "exclu"] and credits(cl, 2) == 0 and cl["xp"][2] == 0 and credits(cl, 0) == credits(cl, 1) > 0
            and not C.verifier(r1, cl, GRILLE), "statuts %s ; Credits %s ; palier %d" % (cl["statut"], [credits(cl, i) for i in range(3)], cl["palier"]))
    verdict("  le joueur deconnecte n'est jamais sanctionne pour le silence de son remplacant", p1.exp_t[1] == 0 and not r1["exclu"][1])


def t_variantes_remplacant():
    # le remplacant decide a la main
    agents = T.table(None, (0, 1, 2), 3, {1: {"ms_dec": ["absent"]}, 2: {"ms_dec": ["croire"]}})(cor)
    r, p = partie(cor, 3, agents, graine=12)
    verdict("remplacant qui decide a la main : aucune expiration, une action manuelle de plus pour lui",
            p.exp_t == [0, 0, 0] and r["k67"] == 0 and r["cloture"]["occ_dec"][2] >= 1 and r["exp_dec"] == 0, "expirations %s" % p.exp_t)
    # le remplacant est lui-meme deconnecte
    agents = T.table(None, (0, 1, 2), 3, {1: {"ms_dec": ["absent"]}, 2: {"ms_dec": ["absent"]}})(cor)
    r, p = partie(cor, 3, agents, graine=12)
    fin = [h[:4] for h in r["hist"][r["ms_debut"]:]]
    verdict("remplacant lui-meme deconnecte (deconnexion reconnue) : « croire », personne n'est sanctionne (regle inchangee, a preciser)",
            p.exp_t == [0, 0, 0] and r["cloture"]["abs"][1] == 1 and r["cloture"]["abs"][2] == 1 and fin[0][3] == "croit",
            "expirations %s ; absences %s ; premier coup de la finale %s" % (p.exp_t, r["cloture"]["abs"], fin[0]))
    # deux finalistes seulement : personne pour remplacer
    agents = T.table(None, (0, 1), 2, {1: {"ms_dec": ["absent"]}})(cor)
    r, p = partie(cor, 2, agents, graine=12)
    verdict("deux finalistes, decideur deconnecte : aucun remplacant possible, « croire », aucune expiration comptee",
            p.exp_t == [0, 0] and r["cloture"]["abs"][1] == 1 and r["exp_dec"] == 0, "expirations %s ; absences %s" % (p.exp_t, r["cloture"]["abs"]))
    # meme regle pendant les trois tours normaux
    r0, p0 = partie(ter, 3, [S("P3", ter), S("P1", ter, dec=["absent"]), S("P1", ter, dec=["expire"])], graine=5)
    r1, p1 = partie(cor, 3, [S("P3"), S("P1", dec=["absent"]), S("P1", dec=["expire"])], graine=5)
    verdict("meme regle pendant les trois tours normaux (decideur deconnecte, remplacant muet)",
            p0.exp_t == [0, 0, 0] and p1.exp_t == [0, 0, 1] and r1["hist"] == r0["hist"], "avant %s ; apres %s" % (p0.exp_t, p1.exp_t))
    # variante « transmission » (decideur present mais muet) : son remplacant muet est compte lui aussi
    kw = dict(expiration="transmission", ms=None)
    r0, p0 = partie(ter, 3, [S("P3", ter), S("P1", ter, dec=["expire"]), S("P1", ter, dec=["expire"])], graine=5, **kw)
    r1, p1 = partie(cor, 3, [S("P3"), S("P1", dec=["expire"]), S("P1", dec=["expire"])], graine=5, **kw)
    verdict("variante « transmission » : le decideur muet ET son remplacant muet sont comptes, chacun pour son propre delai",
            p0.exp_t == [0, 1, 0] and p1.exp_t == [0, 1, 1], "avant %s ; apres %s" % (p0.exp_t, p1.exp_t))


# =============================================================== B. couche d'essai C12 (horloge, connexions datees)
def duel_r(coupures, s0=None, s1=None, **kw):
    """Duel avec horloge. Siege 0 = P3 (bluffe toujours, croit toujours) ; siege 1 = P1 (dit vrai, croit) par defaut."""
    net = cor.Reseau(2, coupures, **{k: kw.pop(k) for k in ("reserve", "susp_inter", "susp_total") if k in kw})
    res, p = partie(cor, 2, [s0 or S("P3"), s1 or S("P1")], reseau=net, **kw)
    return res, p, net


def t_retours():
    # chronologie d'un duel sans incident : 6 coups de 10 s (6 s d'annonce + 4 s de decision)
    res, p, net = duel_r({})
    verdict("duel avec horloge, sans coupure : meme partie que sans horloge, 60 s, aucune suspension",
            pres(p.t, 60.0) and not p.suspensions and res["tot"] == [3, 0] and C.resume(C.cloturer(res)) is None, "duree %.0f s ; scores %s" % (p.t, res["tot"]))
    sans = res
    # retour AVANT la fin de la reservation : 18 s d'absence
    res, p, net = duel_r({1: [(12, 30)]})
    cl = C.cloturer(res)
    verdict("retour AVANT le delai autorise (18 s d'absence) : partie suspendue puis reprise, aucune sanction, meme resultat",
            not any(res["parti"]) and not any(res["exclu"]) and sum(p.exp_t) == 0 and res["hist"] == sans["hist"] and res["tot"] == sans["tot"]
            and len(p.suspensions) == 1 and pres(p.susp_cumul, 14.0) and pres(net.absence(1, 1e9), 18.0) and cl["statut"] == ["victoire", "defaite"],
            "suspension %s ; absence cumulee %.0f s ; duree %.0f s ; statuts %s" % (p.suspensions, net.absence(1, 1e9), p.t, cl["statut"]))
    # retour APRES : 38 s d'absence, le siege est perdu a 30 s
    res, p, net = duel_r({1: [(12, 50)]})
    cl = C.cloturer(res)
    verdict("retour APRES le delai autorise (38 s) : siege perdu a 30 s d'absence, la partie s'arrete avant son retour",
            res["parti"][1] and res["cloture"]["cause"][1] == "deco" and res["arret"] and pres(net.perte[1], 42.0) and p.t < 50
            and res["hist"][-1][3] == "parti" and res["tot"] == [1, 0],
            "siege perdu a t = %.0f s ; fin a t = %.0f s ; dernier coup %s ; scores figes %s" % (net.perte[1], p.t, res["hist"][-1][:4], res["tot"]))
    verdict("  cloture : deconnexion non recuperee (aucun Credit) ; le restant ne gagne pas avant deux tours complets",
            cl["statut"] == ["restant_neutre", "deco_protegee"] and credits(cl, 0) == 0 and credits(cl, 1) == 0 and cl["tours"] == [1, 0],
            "statuts %s ; tours termines %s" % (cl["statut"], cl["tours"]))
    # retour pendant son propre delai de decision (3 joueurs : pas de suspension)
    net = cor.Reseau(3, {1: [(5, 11)]})
    res, p = partie(cor, 3, [S("P3"), S("P1"), S("P1")], reseau=net)
    verdict("retour pendant son propre delai de decision : il decide lui-meme avec le temps qui reste, aucune transmission",
            res["cloture"]["abs"] == [0, 0, 0] and res["hist"][0][2] == 1 and sum(p.exp_t) == 0 and not p.suspensions,
            "premier coup juge par le siege %d ; absences %s" % (res["hist"][0][2], res["cloture"]["abs"]))


def t_budgets():
    res, p, net = duel_r({1: [(12, 26), (40, 54)]})
    verdict("budget C12 : deux coupures de 14 s (28 s cumulees) -> siege conserve",
            net.perte[1] is None and not any(res["parti"]) and pres(net.absence(1, 1e9), 28.0) and sum(p.exp_t) == 0,
            "absence cumulee %.0f s ; suspensions %s" % (net.absence(1, 1e9), p.suspensions))
    res, p, net = duel_r({1: [(12, 32), (60, 80)]})
    verdict("budget C12 : deux coupures de 20 s -> siege perdu pendant la seconde, a 30 s CUMULEES (et non 30 s par coupure)",
            pres(net.perte[1], 70.0) and res["parti"][1] and res["cloture"]["cause"][1] == "deco",
            "siege perdu a t = %.0f s (10 s apres le debut de la seconde coupure)" % net.perte[1])
    res, p, net = duel_r({0: [(5, 25), (70, None)], 1: [(40, 60)]})
    verdict("suspensions : chacune <= 30 s, cumul <= 60 s par partie ; chaque joueur garde son propre budget de 30 s",
            all(d <= 30 + 1e-6 for _, d in p.suspensions) and p.susp_cumul <= 60 + 1e-6 and res["parti"][0] and not res["parti"][1]
            and pres(net.perte[0], 80.0), "suspensions %s ; cumul %.0f s ; siege 0 perdu a t = %.0f s" % (
                [(round(a), round(d)) for a, d in p.suspensions], p.susp_cumul, net.perte[0]))
    # mecanisme du plafond de suspension : reserve portee a 45 s pour l'essai (avec 30 s, le budget du joueur est atteint d'abord)
    res, p, net = duel_r({1: [(12, None)]}, reserve=45.0)
    verdict("mecanisme : suspension epuisee (30 s) avant le retour -> l'absent est traite comme non recupere, la partie se clot",
            res["cloture"]["motif"] == "suspension_epuisee" and pres(p.suspensions[0][1], 30.0) and res["parti"][1],
            "suspension %s ; motif %s (essai avec une reserve de 45 s)" % (p.suspensions, res["cloture"]["motif"]))


def t_remplacant_delai_entier():
    """3 joueurs, 2 restent connectes : pas de suspension. Le decideur absent laisse courir SON delai (10 s),
    puis le remplacant dispose d'un delai entier ; son eventuel silence est compte a lui seul."""
    def jeu(coupures, dec2):
        net = cor.Reseau(3, coupures)
        res, p = partie(cor, 3, [S("P3"), S("P1"), S("P1", dec=[dec2])], reseau=net)
        return res, p
    r0, p0 = jeu({}, "croire")
    r1, p1 = jeu({1: [(3, 20)]}, "croire")
    r2, p2 = jeu({1: [(3, 20)]}, "expire")
    verdict("decideur deconnecte, remplacant qui decide : +10 s (delai de l'absent), puis decision normale ; personne n'est sanctionne",
            pres(p1.t - p0.t, 10.0) and sum(p1.exp_t) == 0 and r1["cloture"]["abs"] == [0, 1, 0] and r1["hist"][0][2] == 2 and not p1.suspensions,
            "duree %.0f s contre %.0f s ; juge du premier coup : siege %d" % (p1.t, p0.t, r1["hist"][0][2]))
    verdict("remplacant muet : il dispose d'un delai ENTIER de 10 s (le retard de l'absent ne lui est pas impute) et lui seul est compte",
            pres(p2.t - p0.t, 16.0) and p2.exp_t == [0, 0, 1] and r2["cloture"]["abs"] == [0, 1, 0] and r2["cloture"]["exp_rempl"] == [0, 0, 1],
            "duree %.0f s contre %.0f s (10 s de l'absent + 10 s du remplacant - 4 s) ; expirations %s" % (p2.t, p0.t, p2.exp_t))


def t_dernier_finaliste_connecte():
    """3 joueurs ; finalistes 0 et 1 (3 points chacun) ; le siege 2, non finaliste, reste connecte.
    Mort subite a partir de t = 90 s : le siege 0 annonce (90-96), le siege 1 decide (96-100), puis l'inverse."""
    def jeu(coupures, protege=None):
        agents = T.table(None, (0, 1), 3)(cor)
        net = cor.Reseau(3, coupures)
        res, p = partie(cor, 3, agents, graine=12, reseau=net)
        return res, p, agents, C.cloturer(res, protege=protege)
    res, p, ag, cl = jeu({})
    verdict("temoin sans coupure : egalite persistante en mort subite, partage a deux",
            res["part"] == [0.5, 0.5, 0.0] and pres(p.t, 110.0), "parts %s ; duree %.0f s" % (res["part"], p.t))
    # (i) le finaliste 1 se deconnecte APRES le premier coup resolu : le siege 0 a 1 point de mort subite
    res, p, ag, cl = jeu({1: [(101, None)]})
    verdict("dernier finaliste connecte, strictement en tete au dernier coup resolu : victoire",
            res["gagnants"] == [0] and res["part"] == [1.0, 0.0, 0.0] and res["parti"][1] and res["ms_pts"][0] == 1 and ag[2].appels_ms == []
            and len(p.suspensions) == 1 and p.suspensions[0][1] <= 30 + 1e-6 and cl["statut"] == ["victoire", "deco_protegee", "defaite"],
            "points de mort subite %s ; suspension %s ; statuts %s ; non-finaliste sollicite : %s" % (
                res["ms_pts"], [(round(a), round(d)) for a, d in p.suspensions], cl["statut"], ag[2].appels_ms))
    # (ii) il se deconnecte AVANT de decider : l'annonce du siege 0 reste sans resolution
    res, p, ag, cl = jeu({1: [(91, None)]})
    verdict("dernier finaliste connecte SANS avance au dernier coup resolu : sa part seulement (1/2), le reste n'est pas verse",
            res["gagnants"] == [0] and res["part"] == [0.5, 0.0, 0.0] and res["ms_pts"][0] == 0 and ag[2].appels_ms == []
            and cl["statut"] == ["partage", "deco_protegee", "defaite"] and credits(cl, 0) == 170 and credits(cl, 1) == 0,
            "points de mort subite %s ; parts %s ; Credits %s (palier %d)" % (res["ms_pts"], res["part"], [credits(cl, i) for i in range(3)], cl["palier"]))
    verdict("  gel des scores : l'annonce non resolue ne rapporte rien (ni point de mort subite, ni point de partie)",
            res["tot"] == [3, 3, 0] and res["hist"][-1][3] == "parti", "scores %s ; dernier coup %s" % (res["tot"], res["hist"][-1][:4]))
    # (iii) il revient a temps : la finale reprend
    res, p, ag, cl = jeu({1: [(91, 115)]})
    verdict("finaliste revenu avant la fin de sa reservation (24 s) : la finale reprend, meme issue que sans coupure",
            res["part"] == [0.5, 0.5, 0.0] and not any(res["parti"]) and sum(p.exp_t) == 0 and len(p.suspensions) == 1,
            "parts %s ; suspension %s" % (res["part"], [(round(a), round(d)) for a, d in p.suspensions]))


def t_meneur_et_gel():
    # siege 1 = meneur (P3), siege 0 = mene (P1). Le meneur se deconnecte a t = 45 s et ne revient pas.
    res, p, net = duel_r({1: [(45, None)]}, s0=S("P1"), s1=S("P3"))
    cl1 = C.cloturer(res, protege=[True, True])
    cl2 = C.cloturer(res, protege=[True, False])
    verdict("depart du MENEUR par deconnexion : il ne recoit pas la victoire ; le restant, mene, ne gagne pas non plus",
            res["tot"] == [0, 2] and cl1["statut"] == ["restant_neutre", "deco_protegee"] and credits(cl1, 0) == 0 and credits(cl1, 1) == 0
            and not any(cl1["victoire"]), "scores figes %s ; statuts %s ; XP %s" % (res["tot"], cl1["statut"], [round(25 * x, 1) for x in cl1["xp"]]))
    verdict("  deconnexion suivante (non protegee) : defaite, series a 0, aucune XP",
            cl2["statut"][1] == "deco_non_protegee" and cl2["xp"][1] == 0 and cl2["serie"][1] == "zero")
    # siege 0 = meneur (P3) reste ; le mene se deconnecte : forfait au prorata, scores geles
    res, p, net = duel_r({1: [(45, None)]})
    cl = C.cloturer(res)
    verdict("depart du MENE apres deux tours : victoire par forfait au prorata (100), scores geles au dernier coup resolu",
            res["tot"] == [2, 0] and res["hist"][-1][3] == "parti" and cl["statut"] == ["victoire_forfait", "deco_protegee"] and credits(cl, 0) == 100
            and res["cloture"]["gel"] == len(res["hist"]) - 1,
            "scores %s (le bluff annonce pendant la coupure n'est pas compte) ; Credits %s" % (res["tot"], [credits(cl, 0), credits(cl, 1)]))


def t_action_manquee_ou_absence_finale():
    """3 joueurs : siege 2 = meneur (P3) ; siege 0 a 1 point ; siege 1 a 0."""
    def jeu(coupures):
        net = cor.Reseau(3, coupures)
        res, p = partie(cor, 3, [S("P1", ann=["bluff"]), S("P1"), S("P3")], reseau=net)
        return res, p, C.cloturer(res)
    res, p, cl = jeu({2: [(35, 62)]})
    verdict("ACTION MANQUEE (27 s de coupure en cours de partie, revenu avant la fin) : present au resultat, il gagne normalement",
            res["cloture"]["abs"][2] == 1 and not res["cloture"]["absent_fin"][2] and res["gagnants"] == [2] and cl["statut"][2] == "victoire"
            and sum(p.exp_t) == 0 and not p.suspensions,
            "actions manquees %s ; scores %s ; statuts %s" % (res["cloture"]["abs"], res["tot"], cl["statut"]))
    res, p, cl = jeu({2: [(87, None)]})
    verdict("ABSENCE AU RESULTAT (deconnecte 3 s avant la fin, siege encore reserve) : le meneur absent ne gagne pas ; classement des presents",
            res["cloture"]["absent_fin"] == [False, False, True] and res["tot"] == [1, 0, 3] and res["gagnants"] == [0]
            and cl["statut"] == ["victoire", "defaite", "deco_protegee"] and credits(cl, 2) == 0 and credits(cl, 0) == 340,
            "scores %s ; gagnant %s ; statuts %s ; Credits %s" % (res["tot"], res["gagnants"], cl["statut"], [credits(cl, i) for i in range(3)]))
    verdict("  aucune action manquee n'est comptee comme inactivite dans ces deux parties", sum(p.exp_t) == 0)


# =============================================================== C. mesures ciblees
class Note:
    """Note, pour un joueur simule, ses reponses pendant la mort subite."""

    def __init__(self, agent):
        self.agent, self.nom, self.partie, self.ms = agent, agent.nom, None, []

    def _n(self, r):
        if self.partie.en_ms:
            self.ms.append(r is cor.ABSENT)
        return r

    def annonce(self, v, rng):
        return self._n(self.agent.annonce(v, rng))

    def decision(self, v, a, val, rng):
        return self._n(self.agent.decision(v, a, val, rng))

    def joker(self, v, a, val, rng):
        return self.agent.joker(v, a, val, rng)


def t_mesure_absences_finales(N):
    """Modele sans horloge (celui des campagnes) : les absences sont tirees action par action. On separe les joueurs
    recompenses ayant seulement manque une action de la finale de ceux dont la DERNIERE sollicitation etait une absence
    (seule approximation possible, dans ce modele, d'une absence au moment du resultat)."""
    st = dict(finales=0, avec_action_manquee=0, victoire_seule_ayant_manque=0, part_ayant_manque=0,
              victoire_seule_derniere_absence=0, part_derniere_absence=0)
    profils = ["H5s~instable0.2", "H5~instable0.1", "H4~instable0.3", "H5s", "H1"]
    for g in range(N * 4):
        r = random.Random(g + 31)
        n = r.choice((2, 2, 3))
        noms = [r.choice(profils) for _ in range(n)]
        agents = [Note(cor.fabrique(x)) for x in noms]
        res, p = partie(cor, n, agents, graine=g, premier=g % n, num=g)
        if not res["ms_fin"]:
            continue
        st["finales"] += 1
        manque = [any(a.ms) for a in agents]
        if not any(manque[f] for f in res["ms_sieges"]):
            continue
        st["avec_action_manquee"] += 1
        gag = [w for w in res["gagnants"] if manque[w]]
        if not gag:
            continue
        seul = len(res["gagnants"]) == 1 and res["part"][res["gagnants"][0]] >= 1.0
        st["victoire_seule_ayant_manque" if seul else "part_ayant_manque"] += 1
        if any(res["cloture"]["dern_abs"][w] for w in gag):
            st["victoire_seule_derniere_absence" if seul else "part_derniere_absence"] += 1
    A = max(1, st["avec_action_manquee"])
    verdict("mesure (modele sans horloge) : une action manquee en finale n'est pas une absence au resultat",
            st["finales"] > 0 and st["avec_action_manquee"] > 0,
            "%d finales, %d avec au moins une action manquee ; victoire seule d'un joueur qui en a manque une : %d (%.1f %%), dont derniere sollicitation absente : %d (%.1f %%) ; part de partage a un tel joueur : %d (%.1f %%), dont derniere sollicitation absente : %d (%.1f %%)" % (
                st["finales"], st["avec_action_manquee"], st["victoire_seule_ayant_manque"], 100.0 * st["victoire_seule_ayant_manque"] / A,
                st["victoire_seule_derniere_absence"], 100.0 * st["victoire_seule_derniere_absence"] / A,
                st["part_ayant_manque"], 100.0 * st["part_ayant_manque"] / A, st["part_derniere_absence"], 100.0 * st["part_derniere_absence"] / A))
    return st


def t_reseau_aleatoire(N):
    viol = []
    st = dict(parties=0, suspensions=0, sieges_perdus=0, absents_resultat=0, finales=0, finales_ecourtees=0, coupures=0,
              clos_par_suspension=0)
    sains = ["H1", "H2", "H4", "H5", "H5s", "P3", "P1"]
    for g in range(N):
        r = random.Random(g * 7 + 5)
        n = r.choice((2, 3, 3, 4))
        noms = [r.choice(sains) for _ in range(n)]
        coup = {}
        for i in range(n):
            if r.random() < 0.3:
                a = r.uniform(0, 30.0 * n + 20)
                d = r.choice((4, 9, 14, 22, 28, 36, None))
                coup[i] = [(a, None if d is None else a + d)]
                if d is not None and d < 20 and r.random() < 0.3:
                    b = a + d + r.uniform(5, 30)
                    coup[i].append((b, b + r.choice((6, 12, 25))))
                st["coupures"] += 1
        net = cor.Reseau(n, coup)
        R = cor.Regles(n=n, decideur="tournant", premier="tours", expiration="croire", ms=r.choice(("A", "A", "B")), exclusion="3t")
        res = cor.jouer(R, cor.donner(R, g), noms, g * 7, partie=g, premier=g % n, reseau=net)
        c = res["cloture"]
        cl = C.cloturer(res, protege=[r.random() < 0.7 for _ in range(n)])
        pb = C.verifier(res, cl, GRILLE)
        fin = c["duree"]
        if sum(res["exp_t"]) != 0:
            pb.append("une absence a ete comptee comme inactivite")
        if sum(res["part"]) > 1 + 1e-9:
            pb.append("parts > 1")
        for i in range(n):
            if (res["parti"][i] or c["absent_fin"][i]) and (res["part"][i] > 0 or cl["credit"][i] > 0):
                pb.append("un siege perdu ou absent au resultat est recompense")
            perdu = net.perte[i] is not None and net.perte[i] <= fin + 1e-6
            if perdu and not res["parti"][i]:
                pb.append("siege conserve apres 30 s d'absence cumulee")
            if res["parti"][i] and not perdu:
                # seul autre cas admis : la suspension de 30 s s'est epuisee alors que ce joueur etait absent
                if c["susp_epuisee"] and not net.connecte(i, fin):
                    st["clos_par_suspension"] += 1
                else:
                    pb.append("siege perdu sans avoir epuise 30 s d'absence cumulee")
            if not res["parti"][i] and net.absence(i, fin) >= 30 + 1e-6:
                pb.append("siege conserve au-dela de 30 s d'absence")
        if any(d > 30 + 1e-6 for _, d in c["suspensions"]) or c["susp_cumul"] > 60 + 1e-6:
            pb.append("suspension hors budget")
        if pb:
            viol.append((g, n, noms, coup, pb[:2]))
        st["parties"] += 1
        st["suspensions"] += len(c["suspensions"])
        st["sieges_perdus"] += sum(res["parti"])
        st["absents_resultat"] += sum(c["absent_fin"])
        if c["ms"]:
            st["finales"] += 1
            st["finales_ecourtees"] += any(res["parti"][f] for f in res["ms_sieges"])
    verdict("couche C12 sur %d parties aleatoires avec coupures (2 a 4 joueurs) : budgets, presence au resultat, aucune absence comptee comme inactivite" % N,
            not viol, "%d violation(s)%s ; %s" % (len(viol), (" ; exemple %s" % (viol[0],)) if viol else "", ", ".join("%s %d" % kv for kv in st.items())))
    return st


def t_cout_pour_les_lents(N):
    """Ce que la regle K-67 change pour des joueurs lents (10 % d'actions expirees) quand un autre joueur a une
    connexion instable (20 % d'actions manquees, deconnexion reconnue) : exclusions pour inactivite, avant et apres."""
    out = {}
    for n in (3, 4):
        noms = ["H5s~instable0.2"] + ["H5s~lent0.1"] * (n - 1)
        ex = {"libre": 0, "compte": 0}
        appl = 0
        for g in range(N):
            for mode in ("libre", "compte"):
                R = cor.Regles(n=n, decideur="tournant", premier="tours", expiration="croire", ms="A", exclusion="3t", remplacant=mode)
                res = cor.jouer(R, cor.donner(R, g), noms, g * 7, partie=g, premier=g % n)
                ex[mode] += sum(res["exclu"][1:])
                if mode == "compte":
                    appl += bool(res["k67"])
        tot = N * (n - 1)
        out[n] = dict(parties=N, regle_appliquee=appl, exclus_avant=ex["libre"], exclus_apres=ex["compte"], sieges_lents=tot)
    verdict("mesure : cout de la regle K-67 pour des joueurs lents assis avec un joueur a la connexion instable",
            all(o["exclus_apres"] >= o["exclus_avant"] for o in out.values()),
            " ; ".join("%d joueurs : regle appliquee dans %.1f %% des parties ; joueurs lents exclus %.2f %% -> %.2f %%" % (
                n, 100.0 * o["regle_appliquee"] / o["parties"], 100.0 * o["exclus_avant"] / o["sieges_lents"], 100.0 * o["exclus_apres"] / o["sieges_lents"])
                for n, o in sorted(out.items())))
    return out


if __name__ == "__main__":
    import json
    N = int(sys.argv[1]) if len(sys.argv) > 1 else 3000
    print("== Tests K-67 (apres : bluff.py de la copie de travail ; avant : bluff.py de B1 ter inchange, %s)" % chemins.MODE)
    print("-- A. regle K-67, sans horloge")
    t_cas_externe()
    t_troisieme_delai()
    t_variantes_remplacant()
    print("-- B. couche d'essai C12 (horloge : 6 s pour annoncer, 4 s pour decider ; delais 15 s et 10 s ; reserve 30 s)")
    t_retours()
    t_budgets()
    t_remplacant_delai_entier()
    t_dernier_finaliste_connecte()
    t_meneur_et_gel()
    t_action_manquee_ou_absence_finale()
    print("-- C. mesures ciblees")
    mesures = dict(absences_finales=t_mesure_absences_finales(N), reseau=t_reseau_aleatoire(N), lents=t_cout_pour_les_lents(N))
    os.makedirs(os.path.join(ICI, "resultats"), exist_ok=True)
    with open(os.path.join(ICI, "resultats", "k67_mesures.json"), "w", encoding="utf-8") as f:
        json.dump(dict(N=N, mesures=mesures, controles=[dict(nom=a, ok=b, detail=c) for a, b, c in RESULTATS]), f, ensure_ascii=False, indent=1)
    echecs = [r for r in RESULTATS if not r[1]]
    print("== Bilan : %d controles, %d reussis, %d en echec" % (len(RESULTATS), len(RESULTATS) - len(echecs), len(echecs)))
    sys.exit(1 if echecs else 0)
