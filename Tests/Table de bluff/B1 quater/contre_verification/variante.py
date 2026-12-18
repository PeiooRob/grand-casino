"""Depuis le dossier B1 ter, utiliser python -B chemin/vers/variante.py"""
import os,sys
sys.path.insert(0,os.getcwd())
import eco_ter as E
import ter_2_k64 as K
# Variante de comparaison uniquement, en mémoire. Les montants avant protection sont
# calculés dans la boucle d'origine, pour appliquer la franchise après le rythme.
import math
from collections import deque
from eco_ter import GRILLES, CLES, Etat, FENETRE, ENTRE, XP_PAR_CREDIT, mult_rythme, mult_entente, verse_cumule, bareme_xp
# Extrait de eco_ter.session avec une adaptation sur le brut uniquement.
# Les autres indicateurs, notamment la perte attribuée aux protections et les séries, ne sont pas interprétés pour cette variante.
def session(sc, grille, prot, rng, seuil, duree=3600.0, mesure=0.0):
    """Simule `duree` secondes ; les resultats portent sur les parties terminees apres `mesure` (regime etabli).
    Sieges 0..n-1. Renvoie un dictionnaire de listes par siege."""
    n = sc["n"]
    G = GRILLES[grille][n]
    t = 0.0
    r = {k: [0.0] * n for k in CLES}
    serie = [0] * n
    serie_n = [0] * n
    contributeurs = [set() for _ in range(n)]
    etat = Etat()
    comptes = list(range(n))   # identifiant du compte assis a chaque siege
    prochain = n
    instants = deque()         # instants des parties (XP de participation sur 60 min glissantes)
    nparties = 0
    jouees = 0
    touche = [False] * n
    motif = sc.get("motif")
    ech = sc.get("ech")
    saut = sc.get("saut")
    compat = prot["compat"]
    while True:
        if motif is not None:
            issue, gag, frac = motif[jouees % len(motif)]
            d = sc["duree"]
        else:
            issue, gag, dur, frac = ech[rng.randrange(len(ech))]
            d = dur[sc["rythme"]]
        if sc.get("attente"):
            d = max(d, sc["attente"])
        if t + d > duree:
            break
        t += d
        jouees += 1
        on = t > mesure
        while instants and instants[0] <= t - FENETRE:
            instants.popleft()
        instants.append(t)
        if on:
            nparties += 1
            for i in range(n):
                r["xp"][i] += bareme_xp(len(instants))
        gag = [sc["map"][x] for x in gag] if sc.get("map") else list(gag)
        m_r = mult_rythme(prot["rythme"], d, seuil)
        if issue == "seul" and (frac is None or compat):
            w = gag[0]
            battus = [o for o in range(n) if o != w]
            idw = comptes[w]
            ids = [comptes[o] for o in battus]
            m_c = mult_entente(prot["entente"], etat, t, idw, ids, float(G))
            gain = G * m_r * m_c
            if prot.get("franchise") and m_c < 1:
                plein = min(G * m_r, max(0,prot["franchise"]-etat.table(idw,t)))
                gain += plein * (1-m_c)
            m_p = 1.0
            if prot["plafond"]:
                T, mp = prot["plafond"]
                deja = etat.table(idw, t)
                plein = max(0.0, min(gain, T - deja))
                paye = plein + mp * (gain - plein)
                m_p = paye / gain if gain else 1.0
                gain = paye
            for o in ids:
                etat.ev[(idw, o)].append((t, G / len(ids)))
            etat.tab[idw].append((t, gain))
            reduit = m_c < 1.0 or m_p < 1.0
            serie[w] += 1
            if not reduit:
                serie_n[w] += 1
            for o in battus:
                serie[o] = 0
                serie_n[o] = 0
            nouveau = any(o not in contributeurs[w] for o in ids)
            contributeurs[w] |= set(ids)
            if on:
                r["brut"][w] += gain
                r["base"][w] += G
                r["vict"][w] += 1
                if m_r * m_c * m_p >= 1.0:
                    r["vict_plein"][w] += 1
                if not reduit:
                    r["vict_m1"][w] += 1
                    if m_r >= 1.0:
                        r["vict_m2"][w] += 1
                r["perte_rythme"][w] += G * (1 - m_r)
                r["perte_entente"][w] += G * m_r * (1 - m_c)
                r["perte_plafond"][w] += G * m_r * m_c * (1 - m_p)
                r["serie_max"][w] = max(r["serie_max"][w], serie[w])
                r["serie_neutre"][w] = max(r["serie_neutre"][w], serie_n[w])
                if nouveau:
                    r["glob"][w] += 1
                if reduit:
                    touche[w] = True
        elif issue in ("partage", "seul"):
            # recompense partagee (ou part du dernier finaliste, § 6.1 point 9) : jamais une victoire (T1)
            if issue == "seul":
                part = math.floor(G * frac)
            else:
                part = math.floor(G / len(gag)) if gag else 0
            perdants = [o for o in range(n) if o not in gag]
            ids_p = [comptes[o] for o in perdants]
            for w in gag:
                idw = comptes[w]
                m_c = 1.0
                if prot["partages"]:
                    m_c = mult_entente(prot["entente"], etat, t, idw, ids_p, float(part))
                gain = part * m_r * m_c
                if prot.get("franchise") and m_c < 1:
                    plein = min(part * m_r, max(0,prot["franchise"]-etat.table(idw,t)))
                    gain += plein * (1-m_c)
                m_p = 1.0
                if prot["plafond"]:
                    T, mp = prot["plafond"]
                    deja = etat.table(idw, t)
                    plein = max(0.0, min(gain, T - deja))
                    paye = plein + mp * (gain - plein)
                    m_p = paye / gain if gain else 1.0
                    gain = paye
                etat.tab[idw].append((t, gain))
                if on:
                    r["brut"][w] += gain
                    r["base"][w] += part
                    r["partages"][w] += 1
                    r["perte_rythme"][w] += part * (1 - m_r)
                    r["perte_entente"][w] += part * m_r * (1 - m_c)
                    r["perte_plafond"][w] += part * m_r * m_c * (1 - m_p)
                    if m_c < 1.0 or m_p < 1.0:
                        r["partages_reduits"][w] += 1
                        touche[w] = True
            if prot["partages"] and ids_p:
                for w in gag:  # enregistrement apres le calcul : tous les beneficiaires sont juges sur le meme etat
                    for o in ids_p:
                        etat.ev[(comptes[w], o)].append((t, part / len(ids_p)))
            for o in perdants:
                serie[o] = 0
                serie_n[o] = 0
        t += ENTRE
        if saut and jouees % saut["toutes"] == 0:
            t += saut["cout"]
            if saut["quoi"] == "serveur":
                if prot["memoire"] == "serveur":
                    etat = Etat()
            else:  # rotation : les sieges nourriciers recoivent de nouveaux comptes
                for s in saut["sieges"]:
                    comptes[s] = prochain
                    prochain += 1
    r["verse"] = [verse_cumule(b) for b in r["brut"]]
    r["xp"] = [r["xp"][i] + XP_PAR_CREDIT * r["verse"][i] for i in range(n)]
    r["parties"] = nparties
    r["touche"] = touche
    return r


def preparer():
    E.session=session

def simuler():
    preparer()
    alt=dict(K.PROTS[6],franchise=3000)
    ps=[K.B_SEUL,K.PROTS[1],K.PROTS[6],alt]
    print('Brut par compte suivi, B seul / P1 / P6 / franchise 3000 + P6. Comparaison des gains uniquement.')
    for i,(cle,lib,profils,n,compl,serie,s) in enumerate(K.HONNETES):
        if cle not in ['amis_egaux','adaptatif_hasard','adaptatif_debutant','adaptatif_2debutants','adaptatif_3debutants','quatre_habitues']:continue
        if serie:e=E.echantillon_series(profils,n,1200,graine0=700000+10000*i,processus=4)
        else:e=E.echantillon(profils,n,6000,rythmes=('typique','rapide'),complices=compl,graine0=600000+10000*i,processus=4)
        for ry in ['typique','rapide']:
            sc={'n':n,'ech':e,'rythme':ry}
            for h in [1,2]:
                print(cle,ry,h,[round(E.moyenne(sc,K.GR,p,K.SEUILS[n],H=300,graine=1,duree=h*3600,mesure=(h-1)*3600)['brut'][s],2) for p in ps],flush=True)
    for n in (2,3,4):
        for motif in ('sens_unique','sous_seuil_89','partage_a_deux'):
            if motif not in K.abus_nommes(n):continue
            print(n,motif,[round(K.jouer_motif(n,K.abus_nommes(n)[motif][1],p,'seuil')['brut'][0],1) for p in ps],flush=True)
if __name__=='__main__':simuler()
