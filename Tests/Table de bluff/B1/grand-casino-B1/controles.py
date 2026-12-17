# Controles prealables (etape 0 partielle) : probabilites exactes et vue legale
import random
from bluff import *
R = Regles(n=2)
# 1. p_tient reproduit l'hypergeometrique (adversaire 5 cartes parmi 27 ; j'en tiens k)
class V: pass
for k in range(4):
    v = Vue(); v.moi=0; v.n=2; v.copies=4; v.paquet=32
    v.orig=[0]*NV; v.orig[6]=k; v.rev=[0]*NV; v.rev_moi=[0]*NV; v.rev_autres_nb=0; v.joues=[0,0]
    print("k=%d  p_tient=%.1f %%" % (k, 100*p_tient(v,1,6)))
# 2. vue legale : echanger des cartes cachees entre adversaires ne change pas la vue d'un joueur
rng = random.Random(7); diffs = 0; essais = 0
for essai in range(2000):
    n = rng.choice([2,3,4]); Rn = Regles(n=n)
    mains = donner(Rn, essai)
    p = Partie(Rn, mains, [fabrique("H5") for _ in range(n)], random.Random(essai), random.Random(essai+1))
    # jouer quelques coups
    off = offsets(Rn, 0)
    for t in range(rng.randrange(0,3)):
        p.tour=t
        for a in range(n): p.coup(a,(a+off[t])%n)
    i = rng.randrange(n); autres=[j for j in range(n) if j!=i]
    if n < 3: 
        # en duel : remplacer la main cachee de l'adversaire par une autre compatible (meme taille, cartes non vues)
        pass
    else:
        x, y = rng.sample(autres, 2)
        if p.mains[x] and p.mains[y]:
            essais += 1
            avant = p.vue(i).cle()
            ix, iy = rng.randrange(len(p.mains[x])), rng.randrange(len(p.mains[y]))
            p.mains[x][ix], p.mains[y][iy] = p.mains[y][iy], p.mains[x][ix]
            # le secret des autres change aussi selon la verite : on modifie leurs points secrets
            p.sec[x] += 1
            if p.vue(i).cle() != avant: diffs += 1
print("vues identiques apres echange de cartes cachees et de points secrets adverses :", essais-diffs, "/", essais)
