"""Depuis le dossier B1 ter, utiliser python -B chemin/vers/audit.py"""
import os,sys,random,json
from collections import Counter
sys.path.insert(0,os.getcwd())
import bluff as b
import bis_sim
import eco_ter as E
import ter_2_k64 as K
def score(r,s):
    if r["nul"]:return "nul"
    if r["part_reste"] is not None:return "reste"
    if s not in r["gagnants"]:return "perdu"
    return "gagne" if len(r["gagnants"])==1 else "partage"
def stats(c):
    return {f:round(100*x/c['N'],3) for f,x in sorted(c.items()) if f!='N'}
def duels(pair):
    c=Counter()
    for i in range(10000):
        g=2026*1000003+i
        R=b.Regles(n=2,**E.REGLES)
        mains=b.donner(R,g)
        for j in (0,1):
            r=b.jouer(R,mains,pair[::1-2*j],g*37+j,partie=2*i+j,premier=(i+j)%2)
            c[score(r,j)]+=1
            c["indicateur"]+=bis_sim.parts(r,2)[j]
            c["exclus"]+=r["exclu"][j]
            c["N"]+=1
    print(pair,stats(c),flush=True)
def series(profile):
    cs=[Counter(),Counter()]
    for d in range(5000):
        g=2026*1000003+d
        s=d%2
        R=b.Regles(n=2,**E.REGLES)
        ag=[b.fabrique(x) for x in [profile,'H1'][::1-2*s]]
        for k in range(10):
            r=b.jouer(R,b.donner(R,g*11+k),None,g*13+k,partie=k,premier=k%2,agents=ag)
            for i,a in enumerate(ag):
                if isinstance(a,b.Adaptatif):a.observer(r['hist'],i)
            if k==0 or k>=5:
                c=cs[int(k>=5)]
                c[score(r,s)]+=1
                c['indicateur']+=bis_sim.parts(r,2)[s]
                c['N']+=1
    print(profile, [stats(c) for c in cs],flush=True)
def economie():
    ps=[K.B_SEUL,K.PROTS[1],K.PROTS[6],E.protection("P8","B","O4r:6:0.9:0.75",plafond=(6500,0)),E.protection("P9","B","aucune",plafond=(6500,0))]
    print('Crédits bruts moyens, ordre B seul, P1, P6, P8, P9')
    for i,(cle,lib,profils,n,compl,serie,s) in enumerate(K.HONNETES):
        if cle not in ['amis_egaux','adaptatif_hasard','adaptatif_debutant','adaptatif_2debutants','adaptatif_3debutants','quatre_habitues']:continue
        if serie:e=E.echantillon_series(profils,n,1200,graine0=700000+10000*i,processus=4)
        else:e=E.echantillon(profils,n,6000,rythmes=('typique','rapide'),complices=compl,graine0=600000+10000*i,processus=4)
        for ry in ['typique','rapide']:
            sc={'n':n,'ech':e,'rythme':ry}
            print(cle,ry,[round(E.moyenne(sc,K.GR,p,K.SEUILS[n],H=300,graine=1)['brut'][s],2) for p in ps],flush=True)
    for n in (2,3,4):
        for motif in ('sens_unique','sous_seuil_89','partage_a_deux'):
            if motif not in K.abus_nommes(n):continue
            print(n,motif,[round(K.jouer_motif(n,K.abus_nommes(n)[motif][1],p,'seuil')['brut'][0],1) for p in ps],flush=True)
if __name__=='__main__':
    for pair in [['X6','H5s'],['H5','H1'],['H5s','H1'],['H6r','H1']]:duels(pair)
    for x in ('H6','H6r'):series(x)
    economie()
