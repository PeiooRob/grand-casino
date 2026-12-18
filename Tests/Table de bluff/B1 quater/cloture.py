# -*- coding: utf-8 -*-
"""B1 quater - Cloture d'une partie : liaison entre le moteur (bluff.py) et le calcul des recompenses (eco_ter.py).

Defaut corrige (K-66, signale par la contre-verification externe du 18/12/2026) : le modele economique de B1 ter ne
gardait d'une partie que « qui gagne » et « en combien de temps ». Il perdait les exclusions, les departs, le motif
d'arret et les tours joues. Consequences : un joueur exclu pour inactivite recevait l'XP de participation, et son
adversaire recevait la recompense complete apres un arret anticipe.

Ce module applique, sans rien inventer, les regles deja etablies (Transmission-C1-C15-actualise-Mac.md) :
- C9   : exclusion pour inactivite = defaite, aucun gain, series a 0 ; « un joueur ne perd jamais son admissibilite a
         cause de l'inactivite d'un autre » ; seuil competitif sur les occasions reellement offertes (T4) ;
- C12  : deconnexion non recuperee = neutre, aucun Credit, XP partielle (une fois par 24 h) ; les suivantes = defaite ;
         « Quitter » = defaite immediate ; partie finie pendant la reservation d'un absent = classement des presents ;
- § 5.2 et § 16.5 (forfait, option C, provisoire) : le dernier restant gagne seulement s'il est STRICTEMENT en tete au
         dernier etat resolu, apres 2 tours complets, face a un adversaire humain engage ; aucun gain complet
         automatique : palier 2a x prorata des tours ; aucune victoire sur un score nul ;
- § 6.1 du rapport B1 bis (mort subite, points 9 et 10) : le dernier finaliste ne gagne que s'il est strictement en
         tete, sinon il recoit sa part ; la part d'un absent n'est pas versee ;
- § 6.2 et § 6.5 : XP partielle au prorata des tours termines, a partir de 2 tours ; presents 25, partants 0.

HYPOTHESES DE TRAVAIL (les regles parlent de « seuils d'admissibilite » sans les chiffrer) : voir HYPOTHESES ci-dessous.
Elles ne modifient aucun chiffre economique publie (aucun profil des scenarios economiques n'expire ni ne part).
Hors du jeu : aucun acces a Roblox Studio, aucun profil, aucune donnee reelle."""
import math

HYPOTHESES = dict(
    engage_min=1,     # « engage » (admissibilite economique) : au moins une action faite a la main. NON chiffre dans les regles.
    seuil_comp=0.5,   # admissibilite competitive : part d'actions manuelles sur les occasions REELLEMENT offertes (T4). NON chiffre.
    tours_min=2,      # forfait et XP partielle : a partir de 2 tours (Transmission § 5.2, § 6.2, § 16.5). Etabli.
)

PRESENTS = ("victoire", "victoire_forfait", "partage", "nul", "defaite", "restant_neutre", "non_admissible")
ABSENTS = ("exclu", "abandon", "deco_protegee", "deco_non_protegee")


def montant(G, fraction):
    """Credits bruts de base : palier x fraction, arrondi a l'entier inferieur (tolerance d'arrondi : 150 x 2/3 = 100)."""
    return int(math.floor(G * fraction + 1e-6))


def palier_2a(n0, nF, H):
    """Methode 2a (Transmission § 16.5, bis_6_forfait.py) : nombre de joueurs retenu pour la grille."""
    return int(math.floor(min(max(H / 3.0, max(nF, 2)), n0) + 1e-9))


def cloturer(res, protege=None, depart=None, hyp=None):
    """Statut final, recompenses et progression de chaque siege.

    res      : resultat du moteur (cle « cloture » ajoutee en B1 quater).
    protege  : par siege, True si sa deconnexion non recuperee est la premiere en 24 h (protection C12). Defaut : True.
    depart   : par siege, nature d'un depart definitif signale par la sentinelle PARTI : "quitter" (defaut) ou "deco".
    Renvoie un dictionnaire ; les listes sont indexees par siege :
      statut     un seul statut final par siege (PRESENTS ou ABSENTS)
      credit     fraction du palier versee en Credits bruts (0 a 1) ; le montant est grille[palier] x fraction
      xp         fraction de l'XP de participation (0 a 1)
      serie      "hausse" | "zero" | "neutre"
      progression  la partie compte-t-elle pour ses missions et statistiques
      victoire   victoire comptee (competitive)
      adm_eco, adm_comp, ratio   admissibilite economique, competitive, part d'actions manuelles
      palier, tours, motif, incident"""
    hyp = HYPOTHESES if hyp is None else hyp
    c = res["cloture"]
    tot = res["tot"]
    n = len(tot)
    protege = [True] * n if protege is None else protege
    depart = depart or {}
    man = [c["man_ann"][i] + c["man_dec"][i] for i in range(n)]
    occ = [c["occ_ann"][i] + c["occ_dec"][i] for i in range(n)]
    ratio = [min(1.0, man[i] / occ[i]) if occ[i] else None for i in range(n)]
    engage = [man[i] >= hyp["engage_min"] for i in range(n)]
    tours = [min(3, x) for x in c["tours_s"]]
    tmin = hyp["tours_min"]

    statut = [None] * n
    credit = [0.0] * n
    xp = [0.0] * n
    serie = ["neutre"] * n
    progression = [False] * n
    victoire = [False] * n

    # ---- 1. sieges hors classement : exclus, partis, absents au resultat
    presents = []
    for i in range(n):
        cause = c["cause"][i]
        if cause == "inactif":
            statut[i], serie[i] = "exclu", "zero"                    # C9 : defaite, aucun gain, series a 0
        elif cause == "depart" and depart.get(i, "quitter") == "quitter":
            statut[i], serie[i] = "abandon", "zero"                  # C12 : « Quitter » vaut defaite immediate
        elif cause in ("depart", "deco") or c["absent_fin"][i]:
            if protege[i]:                                           # C12 : neutre, aucun Credit, XP partielle
                statut[i] = "deco_protegee"
                xp[i] = tours[i] / 3.0 if (tours[i] >= tmin and engage[i]) else 0.0
            else:                                                    # C12 : les suivantes = defaite et series a 0
                statut[i], serie[i] = "deco_non_protegee", "zero"
        else:
            presents.append(i)

    adm_eco = [(i in presents) and engage[i] for i in range(n)]
    adm_comp = [adm_eco[i] and (ratio[i] is None or ratio[i] >= hyp["seuil_comp"]) for i in range(n)]
    H = sum(c["ann_jeu"])
    palier = palier_2a(n, len(presents), H)
    # un adversaire « engage ayant termine deux tours » (invariant 3), present ou non a la fin
    def adversaires(r):
        return [o for o in range(n) if o != r and engage[o] and tours[o] >= tmin]

    if len(presents) >= 2 or (c["ms"] and presents):
        # ---- 2. classement des presents (resultat du moteur ; mort subite : § 6.1, points 9 et 10)
        gag = [g for g in res["gagnants"] if g in presents]
        for i in presents:
            progression[i] = True
            if not adm_eco[i]:
                statut[i], progression[i] = "non_admissible", False
                continue
            xp[i] = 1.0                                              # § 6.5 : « Presents 25 »
            if res["nul"] or not gag:
                statut[i] = "nul"                                    # aucun Credit, series conservees, partie comptee
            elif i in gag:
                part = res["part"][i]
                if not adversaires(i):
                    statut[i] = "restant_neutre"                     # invariant 3 : aucune victoire sans adversaire engage
                elif part >= 1.0 - 1e-9:
                    statut[i], credit[i], serie[i] = "victoire", 1.0, "hausse"
                    victoire[i] = adm_comp[i]
                else:
                    statut[i], credit[i] = "partage", part           # T1 : une recompense partagee n'est pas une victoire
            else:
                statut[i], serie[i] = "defaite", "zero"
    elif len(presents) == 1:
        # ---- 3. un seul restant, hors mort subite : forfait, option C (§ 5.2, § 16.5)
        r = presents[0]
        opp = adversaires(r)
        k_f = min(tours[r], max(tours[o] for o in opp)) if opp else 0
        k_x = min(tours[r], max(tours[o] for o in range(n) if o != r))
        lead = tot[r] > 0 and all(tot[r] > tot[j] for j in range(n) if j != r)   # strictement en tete, points secrets compris
        reco_ok = not any(c["absent_fin"])                                       # aucune reservation encore en cours
        if not adm_eco[r]:
            statut[r] = "non_admissible"
        else:
            xp[r] = k_x / 3.0 if k_x >= tmin else 0.0                # § 6.2 : prorata des tours termines, a partir de 2 tours
            if k_f >= tmin and lead and reco_ok:
                statut[r], serie[r], progression[r] = "victoire_forfait", "hausse", True
                palier = palier_2a(n, 1, k_f * n)                    # plancher G(2), puis prorata des tours
                credit[r] = k_f / 3.0
                victoire[r] = adm_comp[r]
            else:
                statut[r] = "restant_neutre"                         # ni victoire ni defaite ; aucun Credit
    incident = bool(c["arret"] or any(c["cause"]) or any(c["absent_fin"]) or any(s == "non_admissible" for s in statut))
    return dict(statut=statut, credit=credit, xp=xp, serie=serie, progression=progression, victoire=victoire,
                adm_eco=adm_eco, adm_comp=adm_comp, ratio=ratio, engage=engage, palier=palier, tours=tours,
                tours_complets=c["tours_complets"], motif=c["motif"], arret=c["arret"], incident=incident,
                presents=presents, manuel=man, occasions=occ)


def resume(cl):
    """Forme compacte, transportable entre processus : None pour une table complete sans incident."""
    if not cl["incident"]:
        return None
    return dict(statut=tuple(cl["statut"]), credit=tuple(cl["credit"]), xp=tuple(cl["xp"]), serie=tuple(cl["serie"]),
                progression=tuple(cl["progression"]), victoire=tuple(cl["victoire"]), palier=cl["palier"], motif=cl["motif"])


def verifier(res, cl, grille):
    """Invariants de cloture (Transmission § 8.6). Renvoie la liste des violations (vide si tout est respecte)."""
    v = []
    c = res["cloture"]
    n = len(res["tot"])
    G = lambda k: grille[k]
    if any(s is None for s in cl["statut"]):
        v.append("statut manquant")
    for i in range(n):
        s = cl["statut"][i]
        if s in ABSENTS and cl["credit"][i] > 0:
            v.append("Credits verses a un siege %s" % s)
        if s in ("exclu", "abandon", "deco_non_protegee") and (cl["xp"][i] > 0 or cl["progression"][i] or cl["serie"][i] != "zero"):
            v.append("XP ou progression pour un siege %s" % s)
        if c["absent_fin"][i] and (cl["credit"][i] > 0 or cl["victoire"][i]):
            v.append("un absent au resultat gagne")
        if cl["xp"][i] > 1 + 1e-9:
            v.append("XP au-dela de la participation")
        if cl["credit"][i] > 0 or cl["victoire"][i]:
            adv = [o for o in range(n) if o != i and cl["engage"][o] and cl["tours"][o] >= 2]
            if not adv:
                v.append("recompense sans adversaire engage ayant termine deux tours")
        # un joueur actif a 100 % et present est toujours admissible (inv. 5)
        if s in PRESENTS and cl["occasions"][i] and cl["manuel"][i] >= cl["occasions"][i] and not cl["adm_comp"][i]:
            v.append("joueur actif a 100 % non admissible")
    verse = sum(montant(G(cl["palier"]), f) for f in cl["credit"])
    if verse > G(n) + 1e-9:
        v.append("total verse au-dela du palier de depart")
    if sum(1 for s in cl["statut"] if s in ("victoire", "victoire_forfait")) > 1:
        v.append("plusieurs vainqueurs")
    return v
