import os,sys,random,json
from pathlib import Path
sys.path.insert(0,os.getcwd())
import eco_ter as E,bluff as b,ter_2_k64 as K
for d in range(2):
 g=2026*1000003+d
 r=b.Regles(n=2,**E.REGLES)
 x=b.jouer(r,b.donner(r,g),['X6','H5s'],g*37,partie=2*d,premier=d%2)
 y=E.issue_de(x,random.Random(1),['typique'])
 z=E.session(dict(n=2,ech=[y],rythme="typique"),K.GR,K.PROTS[1],random.Random(1),K.SEUILS[2],duree=y[2]['typique']+1)
 print('Donne',d,{k:x[k] for k in ('exclu','arret','tot','nb_ann','nb_dec','part','gagnants','nul')},y,z["parties"],z["brut"],z["xp"])
import tests_k65 as tests
fab=tests.table(None,(0,1,2),3,{1:{"ms_dec":["absent"]},2:{"ms_dec":["expire"]}})
agents=fab(b)
res,p=tests.jouer_t(b,3,agents,12,ms='A',exclusion="3t")
print('Finalistes',res['ms_sieges'],'historique finale',res['hist'][res['ms_debut']:],'sollicitations remplacant',agents[2].appels_ms,'script non consomme',agents[2].s[True]['dec'],'expirations par siege',p.exp_t,'decisions expirees',res['exp_dec'])
