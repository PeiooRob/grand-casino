# -*- coding: utf-8 -*-
"""
GRAND CASINO - Table de bluff - lot B1 : moteur de regles PUR + joueurs simules.
Hors depot, hors Roblox. Aucune donnee de joueur.

Regles de reference (note du depot « Table de bluff - Audit prealable » § 2.1 + decisions C1-C15) :
- 2 a 4 joueurs, 5 cartes privees chacun, paquet 32 (8 valeurs x 4) ; 3 tours, une annonce par joueur et par tour.
- verite crue : 0 ; verite defiee : +1 public auteur ; bluff cru : +1 SECRET auteur ; bluff demasque : +1 public defieur.
- fin : meilleur total ; departage C6 : 2e critere = bluffs demasques ; sinon partage. Score nul : personne.
Toute regle supplementaire est un parametre (Regles) : decideur, premier annonceur, valeur a l'honneur, expirations...

B1 ter (17/12/2026, PC) - COPIE DE TRAVAIL CORRIGEE. L'original inchange est dans reference/bluff.py.
Correctif K-65 : pendant la mort subite, un decideur absent, parti ou silencieux ne peut etre remplace que par un
finaliste encore admissible (jamais par un joueur elimine) ; a defaut, « croire ». Le dernier finaliste restant ne
gagne que s'il est strictement en tete au dernier coup resolu ; sinon il recoit sa part de partage (rapport B1 bis § 6.1,
points 8 et 9). Ajout de la sentinelle PARTI (depart definitif, pour les essais). Les parties sans mort subite, et les
parties avec mort subite sans absence, depart ni exclusion d'un finaliste, sont rejouees a l'identique.
"""
import random
from math import comb

NV = 8  # valeurs : 0=7, 1=8, 2=9, 3=10, 4=V, 5=D, 6=R, 7=A
NOMS = ["7", "8", "9", "10", "V", "D", "R", "A"]
MAIN = 5
TOURS = 3


class Regles:
    def __init__(self, n=2, copies=4, decideur="tournant", premier="fixe", honneur=None, honneur_mode="regle",
                 bonus=None, expiration="annul", mort_subite=False, encadree=False, crit2=True, propositions=0,
                 ms=None, defi3=None, exclusion="2c3t"):
        self.n = n
        self.copies = copies              # 4 (32 cartes) ou 3 (24 cartes, 8 valeurs x 3)
        self.decideur = decideur          # "fixe" (le suivant) | "tournant"
        self.premier = premier            # "fixe" (meme premier annonceur aux 3 tours) | "tours" (rotation entre tours)
        self.honneur = honneur            # None | "tous" (chaque tour) | "tour2"
        self.honneur_mode = honneur_mode  # "regle" (publique deterministe) | "tirage" (serveur)
        self.bonus = bonus                # None | "B" (toute annonce reussie) | "C" (bluff cru) | "D" (verite defiee)
        self.expiration = expiration      # "annul" | "croire" | "forfait" | "transmission" | "departage"
        self.mort_subite = mort_subite
        self.encadree = encadree          # donne encadree : aucune main avec 3 exemplaires ou plus d'une valeur
        self.crit2 = crit2
        self.propositions = propositions  # 0 = annonce libre ; 3 = variante G (3 valeurs privees + 1 annonce libre)
        # B1 bis
        self.ms = ms                      # None | "A" (1 tour sup.) | "B" (2 tours sup. max) | "C" (= B a 3 et 4 joueurs seulement)
        self.defi3 = defi3                # None | "joker" (1 defi hors tour par joueur et par partie, a 3) | "double" (les deux autres decident, a 3)
        self.exclusion = exclusion        # "2c3t" (2 consecutives ou 3 cumulees, reference) | "3t" (3 cumulees seulement)

    @property
    def paquet(self):
        return NV * self.copies


def offsets(regles, partie):
    """Decalage du decideur pour chaque tour (C1-C15 + audit)."""
    n = regles.n
    if n == 2 or regles.decideur == "fixe":
        return [1, 1, 1]
    if n == 3:
        return [1, 2, 1] if partie % 2 == 0 else [2, 1, 2]
    return [1, 2, 3]  # 4 joueurs : suivant, en face, precedent


def donner(regles, graine):
    r = random.Random(graine)
    while True:
        jeu = [v for v in range(NV) for _ in range(regles.copies)]
        r.shuffle(jeu)
        mains = [jeu[MAIN * i:MAIN * i + MAIN] for i in range(regles.n)]
        if not regles.encadree or all(max(m.count(v) for v in range(NV)) <= 2 for m in mains):
            return mains


# ---------------------------------------------------------------- vue legale d'un joueur
class Vue:
    """Uniquement l'information LEGALE du joueur `moi` : sa main, ses cartes jouees, l'etat public, son total secret."""
    __slots__ = ("moi", "n", "copies", "paquet", "tour", "main", "orig", "rev", "rev_moi", "rev_autres_nb", "pub",
                 "secret", "crus", "joues", "honneur", "bonus", "dernier_tour", "hist", "dem",
                 "journal")   # B1 ter (etude) : historique PUBLIC de la partie en cours (annonces, decisions, cartes revelees par un defi)

    def cle(self):
        return (self.moi, self.n, self.tour, tuple(sorted(self.main)), tuple(self.orig), tuple(self.rev), tuple(self.rev_moi),
                self.rev_autres_nb, tuple(self.pub), self.secret, tuple(self.crus), tuple(self.joues), self.honneur,
                self.hist, tuple(self.dem))


class Partie:
    def __init__(self, regles, mains, agents, rng_agents, rng_serveur, partie=0):
        self.R = regles
        self.n = regles.n
        self.mains = [list(m) for m in mains]
        self.orig = [[m.count(v) for v in range(NV)] for m in mains]
        self.agents = agents
        self.rng = rng_agents
        self.srv = rng_serveur
        self.partie = partie
        self.pub = [0] * self.n
        self.sec = [0] * self.n
        self.bonus_pts = [0] * self.n
        self.dem = [0] * self.n
        self.crus = [0] * self.n
        self.joues = [0] * self.n
        self.rev = [0] * NV
        self.rev_j = [[0] * NV for _ in range(self.n)]
        self.hist = []
        self.honneur = None
        self.honneurs = []
        self.exp_c = [0] * self.n
        self.exp_t = [0] * self.n
        self.exclu = [False] * self.n
        self.nb_ann = [0] * self.n
        self.nb_dec = [0] * self.n
        self.nb_def = 0
        self.nb_bluff = 0
        self.nb_annonces = 0
        self.nb_exp = 0
        self.annonces_sup = 0
        self.tour = 0
        self.scores_t2 = None
        self.joker = [True] * self.n
        self.forces = 0
        # B1 bis
        self.joker_defi = [True] * self.n
        self.jokers = 0
        self.exp_ann = 0
        self.exp_dec = 0
        self.abs_ann = 0
        self.abs_dec = 0
        self.def_sup = 0
        self.ms_tours = 0
        self.ms_finalistes = 0
        self.ms_res = None
        self.ms_pts = None
        # B1 ter
        self.parti = [False] * self.n     # depart definitif (sentinelle PARTI)
        self.ms_sieges = []               # sieges des finalistes au debut de la mort subite
        self.ms_debut = None              # longueur de l'historique au debut de la mort subite

    # -- vue legale
    def vue(self, i):
        v = Vue()
        v.moi, v.n, v.copies, v.paquet, v.tour = i, self.n, self.R.copies, self.R.paquet, self.tour
        v.main = list(self.mains[i])
        v.orig = self.orig[i]
        v.rev = list(self.rev)
        v.rev_moi = list(self.rev_j[i])
        v.rev_autres_nb = sum(self.rev) - sum(self.rev_j[i])
        v.pub = list(self.pub)
        v.secret = self.sec[i]
        v.crus = list(self.crus)
        v.joues = list(self.joues)
        v.honneur = self.honneur
        v.bonus = self.R.bonus
        v.dernier_tour = (self.tour == TOURS - 1)
        v.hist = len(self.hist)
        v.dem = list(self.dem)
        v.journal = self.hist   # B1 ter (etude) : lecture seule ; rien de secret (la carte n'y figure qu'apres un defi)
        return v

    def total(self, i):
        return self.pub[i] + self.sec[i]

    def choisir_honneur(self):
        R = self.R
        if R.honneur is None or (R.honneur == "tour2" and self.tour != 1):
            self.honneur = None
            return
        elig = [v for v in range(NV) if R.copies - self.rev[v] >= 2]
        if not elig:
            self.honneur = None
            return
        if R.honneur_mode == "tirage":
            self.honneur = self.srv.choice(elig)
        else:  # regle publique deterministe : cycle annonce a la table, decale de 3 par tour
            depart = (self.partie * 3 + self.tour * 3) % NV
            for k in range(NV):
                v = (depart + k) % NV
                if v in elig:
                    self.honneur = v
                    break
        self.honneurs.append(self.honneur)

    def compter_exp(self, i):
        self.exp_c[i] += 1
        self.exp_t[i] += 1
        self.nb_exp += 1
        if (self.R.exclusion == "2c3t" and self.exp_c[i] >= 2) or self.exp_t[i] >= 3:
            self.exclu[i] = True

    def actifs(self):
        return [i for i in range(self.n) if not self.exclu[i]]

    def remplacants(self, d, a, eligibles=None):
        """B1 ter (K-65) : sieges pouvant decider a la place de d, dans l'ordre de la table apres d.
        `eligibles` = finalistes encore admissibles pendant la mort subite ; None = tous les joueurs (jeu normal)."""
        r = []
        for j in range(1, self.n):
            o = (d + j) % self.n
            if o == a or self.exclu[o]:
                continue
            if eligibles is not None and o not in eligibles:
                continue
            r.append(o)
        return r

    def coup(self, a, d, tour_sup=False, eligibles=None):
        """Une annonce de a, jugee par d. `eligibles` (B1 ter) : seuls ces sieges peuvent remplacer le decideur."""
        R = self.R
        ag = self.agents[a]
        choix = ag.annonce(self.vue(a), self.rng)
        if choix is PARTI:  # B1 ter : depart definitif de l'annonceur (elimine ; ni carte ni point)
            self.parti[a] = True
            self.exclu[a] = True
            self.hist.append((a, None, d, "parti", None))
            return
        if choix is ABSENT:  # deconnexion reconnue : annonce expiree, sans carte ni point, NON comptee comme inactivite (C12)
            self.abs_ann += 1
            self.hist.append((a, None, d, "abs", None))
            return
        if choix is None:
            self.compter_exp(a)
            self.exp_ann += 1
            return
        self.exp_c[a] = 0
        k, val = choix
        if R.propositions:
            props = self.srv.sample(range(NV), R.propositions)
            if val not in props:
                if self.joker[a]:
                    self.joker[a] = False
                else:
                    voulu_vrai = (self.mains[a][k] == val)
                    vrais = [j for j, c in enumerate(self.mains[a]) if c in props]
                    if voulu_vrai and vrais:
                        k = vrais[0]
                        val = self.mains[a][k]
                    else:
                        if not vrais and voulu_vrai:
                            self.forces += 1
                        cand = [x for x in props if x != self.mains[a][k]]
                        val = cand[0]
        carte = self.mains[a].pop(k)
        self.joues[a] += 1
        self.nb_ann[a] += 1
        self.nb_annonces += 1
        if tour_sup:
            self.annonces_sup += 1
        vrai = (carte == val)
        if not vrai:
            self.nb_bluff += 1
        h = (self.honneur is not None and val == self.honneur)
        dec = self.agents[d].decision(self.vue(d), a, val, self.rng)
        juge = d
        if dec is PARTI:  # B1 ter : depart definitif du decideur (elimine) ; meme transmission que pour un absent
            self.parti[d] = True
            self.exclu[d] = True
            dec = ABSENT
            parti = True
        else:
            parti = False
        if dec is ABSENT:  # decideur deconnecte : transmission a un autre humain si possible, sinon croire ; non compte
            if not parti:
                self.abs_dec += 1
            # B1 ter (K-65) : seulement parmi les joueurs admissibles (finalistes pendant la mort subite).
            # En jeu normal a 2 joueurs la liste est vide : meme effet que l'ancien test « n >= 3 ».
            autres = self.remplacants(d, a, eligibles)
            dec = False
            resolu = False
            for o in autres:
                r = self.agents[o].decision(self.vue(o), a, val, self.rng)
                if r is PARTI:  # le remplacant est parti lui aussi : on passe au suivant
                    self.parti[o] = True
                    self.exclu[o] = True
                    continue
                juge = o
                if r is None or r is ABSENT:
                    dec = False
                else:
                    dec = r
                    self.nb_dec[o] += 1
                resolu = True
                break
            if not resolu and parti:
                # personne pour decider apres un depart : coup non resolu, annonce annulee sans point
                self.hist.append((a, val, d, "parti", None))
                return
        elif dec is None:
            self.exp_dec += 1
            self.compter_exp(d)
            mode = R.expiration
            if mode == "transmission":
                autres = self.remplacants(d, a, eligibles)  # B1 ter (K-65)
                if autres:
                    juge = autres[0]
                    dec = self.agents[juge].decision(self.vue(juge), a, val, self.rng)
                    if dec is None or dec is ABSENT or dec is PARTI:
                        dec = False
                else:
                    dec = False  # repli en duel : croire
            elif mode == "croire":
                dec = False
            elif mode == "forfait":
                self.pub[a] += 1
                self.hist.append((a, val, d, "exp", None))
                return
            else:  # annul / departage : annonce annulee, carte a la pile face cachee
                self.hist.append((a, val, d, "exp", None))
                return
        else:
            self.exp_c[d] = 0
            self.nb_dec[d] += 1
        if not dec and self.n == 3 and R.defi3 and not tour_sup:
            for j in range(1, self.n):
                o = (juge + j) % self.n
                if o == a or o == juge or self.exclu[o]:
                    continue
                if R.defi3 == "joker":
                    if self.joker_defi[o] and self.agents[o].joker(self.vue(o), a, val, self.rng):
                        self.joker_defi[o] = False
                        self.jokers += 1
                        dec, juge = True, o
                        break
                else:  # "double" : l'autre joueur decide aussi
                    d2 = self.agents[o].decision(self.vue(o), a, val, self.rng)
                    if d2 is True:
                        dec, juge = True, o
                        self.nb_dec[o] += 1
                        break
        if dec:
            self.nb_def += 1
            if tour_sup:
                self.def_sup += 1
            self.rev[carte] += 1
            self.rev_j[a][carte] += 1
            if vrai:
                pts = 1 + (1 if h and R.bonus in ("B", "D") else 0)
                self.pub[a] += pts
                self.bonus_pts[a] += pts - 1
            else:
                self.pub[juge] += 1
                self.dem[juge] += 1
            self.hist.append((a, val, juge, "defi", carte))
        else:
            if not vrai:
                pts = 1 + (1 if h and R.bonus in ("B", "C") else 0)
                self.sec[a] += pts
                self.bonus_pts[a] += pts - 1
            self.crus[a] += 1
            self.hist.append((a, val, juge, "croit", None))

    def jouer(self, premier=0):
        R = self.R
        off = offsets(R, self.partie)
        for t in range(TOURS):
            self.tour = t
            self.choisir_honneur()
            s = (premier + t) % self.n if R.premier == "tours" else premier
            for k in range(self.n):
                a = (s + k) % self.n
                if self.exclu[a]:
                    continue
                act = self.actifs()
                if len(act) < 2:
                    return self.fin(arret=True)
                d = (a + off[t]) % self.n
                j = 0
                while self.exclu[d] or d == a:  # decideur exclu : le suivant actif
                    j += 1
                    d = (a + off[t] + j) % self.n
                self.coup(a, d)
            if t == 1:
                self.scores_t2 = [self.total(i) for i in range(self.n)]
        self.honneur = None
        if R.ms and not (R.ms == "C" and self.n < 3):
            self.mort_subite_bis(premier)
        if R.mort_subite:
            for _ in range(2):
                tops = self.en_tete()
                if len(tops) < 2 or max(self.total(i) for i in range(self.n)) == 0:
                    break
                for idx, a in enumerate(tops):
                    if self.mains[a]:
                        d = tops[(idx + 1) % len(tops)]
                        self.coup(a, d, tour_sup=True, eligibles=tops)  # B1 ter (K-65) : ancienne mort subite de B1 aussi
        return self.fin()

    def mort_subite_bis(self, premier):
        """Mort subite B1 bis : finalistes = premiers ex aequo APRES les 2 criteres ; scores du jeu deja reveles ;
        compteurs de mort subite partant de 0 ; cartes restantes ; aucun nouveau tirage ; revelation a la fin de chaque tour."""
        R = self.R
        tot = [self.total(i) for i in range(self.n)]
        gagnants, nul, _ = self.classement(tot)
        if nul or len(gagnants) < 2:
            return
        s0 = (premier + TOURS) % self.n if R.premier == "tours" else premier
        ordf = sorted(gagnants, key=lambda f: (f - s0) % self.n)
        self.ms_finalistes = len(ordf)
        self.ms_sieges = list(ordf)       # B1 ter
        self.ms_debut = len(self.hist)    # B1 ter
        F0 = len(ordf)
        base = list(ordf)                 # B1 ter : finalistes en lice au debut du dernier tour joue
        sauve = (self.pub, self.sec, self.dem, self.crus)
        self.pub, self.sec, self.dem, self.crus = [0] * self.n, [0] * self.n, [0] * self.n, [0] * self.n
        self.tour = TOURS - 1
        nmax = 1 if R.ms == "A" else 2
        gag = None
        for k in range(nmax):
            act = [f for f in ordf if not self.exclu[f]]
            if len(act) < 2 or not any(self.mains[f] for f in act):
                break
            F = len(act)
            base = list(act)  # B1 ter : seuls ces finalistes peuvent annoncer, decider ou remplacer un decideur
            off = 1 if (F == 2 or k == 0) else (F - 1 if F == 3 else 2)  # 3 finalistes : suivant puis precedent ; 4 : suivant puis en face
            for idx in range(F):
                a = act[(k + idx) % F]
                if self.exclu[a] or not self.mains[a]:
                    continue
                # decideur : meme ordre de recherche qu'avant ; si plus aucun autre finaliste actif
                # (exclusion pendant le tour), le tour s'arrete (correctif B1 bis : evitait une boucle sans fin)
                cand = [act[(act.index(a) + off + j) % F] for j in range(F)]
                cand = [c for c in cand if c != a and not self.exclu[c]]
                if not cand:
                    break
                d = cand[0]
                self.coup(a, d, tour_sup=True, eligibles=base)  # B1 ter (K-65)
            self.ms_tours += 1
            act = [f for f in ordf if not self.exclu[f]]
            if not act:
                break
            m = max(self.pub[f] + self.sec[f] for f in act)
            tops = [f for f in act if self.pub[f] + self.sec[f] == m]
            if len(tops) > 1 and R.crit2:
                md = max(self.dem[f] for f in tops)
                tops = [f for f in tops if self.dem[f] == md]
            if len(act) == 1:
                # B1 ter (§ 6.1, point 9) : le dernier finaliste restant ne gagne que s'il est strictement en tete
                # (points de mort subite, puis bluffs demasques) devant CHAQUE autre finaliste du tour, elimine ou non.
                # L'ancien test (« au moins un point ») donnait la victoire meme a egalite avec un finaliste elimine.
                seul = act[0]
                cle = (self.pub[seul] + self.sec[seul], self.dem[seul] if R.crit2 else 0)
                if all(cle > (self.pub[o] + self.sec[o], self.dem[o] if R.crit2 else 0) for o in base if o != seul):
                    gag = [seul]
                break
            if len(tops) == 1:
                gag = tops
                break
            ordf = tops
        self.ms_pts = [self.pub[i] + self.sec[i] for i in range(self.n)]
        self.pub, self.sec, self.dem, self.crus = sauve
        act = [f for f in ordf if not self.exclu[f]]
        part_rest = None
        if gag is None:
            gag = act  # partage C6 entre finalistes encore a egalite
            if len(act) == 1 and len(base) > 1:
                part_rest = 1.0 / len(base)  # seul finaliste restant sans avance stricte : sa part de partage, pas la victoire
        self.ms_res = (gag, F0, part_rest)

    def en_tete(self):
        act = self.actifs()
        m = max(self.total(i) for i in act)
        return [i for i in act if self.total(i) == m]

    def classement(self, totaux, avec_crit2=True):
        act = self.actifs()
        m = max(totaux[i] for i in act)
        if m == 0:
            return [], True, False
        tops = [i for i in act if totaux[i] == m]
        egal_avant = len(tops) > 1
        if len(tops) > 1 and avec_crit2 and self.R.crit2:
            md = max(self.dem[i] for i in tops)
            tops = [i for i in tops if self.dem[i] == md]
        if len(tops) > 1 and self.R.expiration == "departage":
            me = min(self.exp_t[i] for i in tops)
            tops = [i for i in tops if self.exp_t[i] == me]
        return tops, False, egal_avant

    def fin(self, arret=False):
        tot = [self.total(i) for i in range(self.n)]
        gagnants, nul, egal_avant = self.classement(tot)
        partage_restant = None
        if self.ms_res is not None:
            gagnants, F0, partage_restant = self.ms_res
        sans_bonus = [tot[i] - self.bonus_pts[i] for i in range(self.n)]
        g2, _, _ = self.classement(sans_bonus)
        part = [0.0] * self.n
        if gagnants:
            for i in gagnants:
                part[i] = 1.0 / len(gagnants) if partage_restant is None else partage_restant
        return {
            "tot": tot, "pub": list(self.pub), "sec": list(self.sec), "dem": list(self.dem), "part": part,
            "gagnants": gagnants, "nul": nul, "egal_avant": egal_avant, "egal_apres": len(gagnants) > 1,
            "def": self.nb_def, "bluff": self.nb_bluff, "ann": self.nb_annonces, "exp": self.nb_exp,
            "nb_ann": list(self.nb_ann), "nb_dec": list(self.nb_dec), "exclu": list(self.exclu), "arret": arret,
            "modif_bonus": set(gagnants) != set(g2), "bonus_pts": list(self.bonus_pts), "honneurs": list(self.honneurs),
            "orig": [list(o) for o in self.orig], "t2": self.scores_t2, "sup": self.annonces_sup, "hist": list(self.hist), "forces": self.forces,
            "exp_ann": self.exp_ann, "exp_dec": self.exp_dec, "abs_ann": self.abs_ann, "abs_dec": self.abs_dec,
            "def_sup": self.def_sup, "ms_tours": self.ms_tours, "ms_fin": self.ms_finalistes, "jokers": self.jokers,
            "ms_partage": (self.ms_res is not None and len(gagnants) > 1),
            # B1 ter : informations supplementaires (n'influencent aucune partie)
            "part_reste": partage_restant, "parti": list(self.parti), "ms_sieges": list(self.ms_sieges),
            "ms_debut": self.ms_debut, "ms_pts": (list(self.ms_pts) if self.ms_pts is not None else None),
        }


# ---------------------------------------------------------------- outils probabilistes (vue legale seulement)
_C = {}


def C(a, b):
    if b < 0 or a < 0 or b > a:
        return 0
    k = (a, b)
    r = _C.get(k)
    if r is None:
        r = comb(a, b)
        _C[k] = r
    return r


def p_tient(v, a, val):
    """Proba (vue de v) que l'annonceur a tienne au moins une carte `val` parmi sa main actuelle."""
    known = v.orig[val] + v.rev[val] - v.rev_moi[val]
    r = v.copies - known
    if r <= 0:
        return 0.0
    U = v.paquet - MAIN - v.rev_autres_nb
    h = max(1, MAIN - v.joues[a])
    if U <= 0:
        return 1.0
    return 1.0 - C(U - r, h) / C(U, h)


def p0(v, a):
    h = max(1, MAIN - v.joues[a])
    return 1.0 - C(v.paquet - v.copies, h) / C(v.paquet, h)


def proba_bluff(v, a, val, b0):
    p = p_tient(v, a, val)
    if p <= 0:
        return 1.0
    q = p / p0(v, a)
    return b0 / (b0 + (1 - b0) * q)


def seuil_base(v, val):
    """Seuil de defi qui egalise croire et defier (ecart de points) selon la variante de bonus."""
    if v.honneur is not None and val == v.honneur:
        return {"B": 0.4, "C": 0.25, "D": 0.5}.get(v.bonus, 1 / 3)
    return 1 / 3


def connus(v, val):
    return v.orig[val] + v.rev[val] - v.rev_moi[val]


# ---------------------------------------------------------------- joueurs simules
ABSENT = "absent"  # sentinelle : joueur deconnecte (connexion instable)
PARTI = "parti"    # B1 ter - sentinelle : depart definitif (siege perdu apres la reservation C12) ; le joueur est elimine


class Agent:
    nom = "?"

    def joker(self, v, a, val, rng):
        return False

    def annonce(self, v, rng):
        raise NotImplementedError

    def decision(self, v, a, val, rng):
        raise NotImplementedError


class Simple(Agent):
    """H0, H1, H1a, H3 et profils purs : probabilite de bluff b, de defi c, sans information."""

    def __init__(self, nom, b, c):
        self.nom, self.b, self.c = nom, b, c

    def annonce(self, v, rng):
        k = rng.randrange(len(v.main))
        carte = v.main[k]
        if self.b is None:  # H0 : valeur au hasard parmi 8
            return k, rng.randrange(NV)
        if rng.random() < self.b:
            val = rng.randrange(NV - 1)
            return k, val if val < carte else val + 1
        return k, carte

    def decision(self, v, a, val, rng):
        return rng.random() < self.c


class Occasionnel(Simple):
    """H2 : bluffe 25 %, defie 25 % ; defie toujours s'il connait 3 exemplaires ou plus."""

    def __init__(self):
        super().__init__("H2", 0.25, 0.25)

    def decision(self, v, a, val, rng):
        if connus(v, val) >= 3:
            return True
        return rng.random() < self.c


def annonce_reflechie(v, rng, b, honneur_adapte):
    main = v.main
    h = v.honneur
    if rng.random() < b:  # bluff
        k = rng.randrange(len(main))
        carte = main[k]
        if honneur_adapte and h is not None and v.bonus in ("B", "C") and h != carte:
            return k, h
        reste = [main[j] for j in range(len(main)) if j != k and main[j] != carte]
        if reste:
            val = min(reste, key=lambda x: (v.rev[x], rng.random()))
        else:
            cand = [x for x in range(NV) if x != carte]
            val = min(cand, key=lambda x: (v.rev[x] + connus(v, x), rng.random()))
        return k, val
    # verite
    if honneur_adapte and h is not None and v.bonus in ("B", "D") and h in main:
        return main.index(h), h
    k = max(range(len(main)), key=lambda j: (v.rev[main[j]], rng.random()))
    return k, main[k]


class Intermediaire(Agent):
    """H4 : bluffe 1/3 avec une valeur tenue ; dit vrai avec la valeur la plus revelee ; decide en comptant."""
    nom = "H4"

    def annonce(self, v, rng):
        return annonce_reflechie(v, rng, 1 / 3, False)

    def decision(self, v, a, val, rng):
        c = connus(v, val)
        if c >= 3:
            return True
        if c == 2:
            return rng.random() < 1 / 3
        return False


def estimation(v, i, b0):
    return v.pub[i] + b0 * v.crus[i] if i != v.moi else v.pub[i] + v.secret


class Experimente(Agent):
    """H5 (et variantes prudente / agressive) : estimation de la proba de bluff, seuil de defi, ajustement au dernier tour."""

    def __init__(self, nom="H5", b0=1 / 3, delta_seuil=0.0, ajuste=True, b_ann=None):
        self.nom, self.b0, self.delta, self.ajuste = nom, b0, delta_seuil, ajuste
        self.b_ann = b0 if b_ann is None else b_ann

    def annonce(self, v, rng):
        b = self.b_ann
        if self.ajuste and v.dernier_tour:
            moi = estimation(v, v.moi, self.b0)
            autres = max(estimation(v, j, self.b0) for j in range(v.n) if j != v.moi)
            b += 0.15 if moi < autres else (-0.15 if moi > autres else 0)
        return annonce_reflechie(v, rng, min(max(b, 0.0), 1.0), True)

    def seuil(self, v, a, val):
        s = seuil_base(v, val) + self.delta
        if self.ajuste and v.dernier_tour:
            moi = estimation(v, v.moi, self.b0)
            lui = estimation(v, a, self.b0)
            s += -0.10 if moi < lui else (0.10 if moi > lui else 0)
        return s

    def decision(self, v, a, val, rng):
        return proba_bluff(v, a, val, self.b0) > self.seuil(v, a, val)

    def joker(self, v, a, val, rng):
        return proba_bluff(v, a, val, self.b0) > max(0.5, self.seuil(v, a, val))


class Adaptatif(Experimente):
    """H6 : H5 puis meilleure reponse aux frequences observees de chaque adversaire (memoire sur une serie)."""

    def __init__(self, nom="H6", force=1.0, b_haut=0.6, b_bas=0.15):
        super().__init__(nom)
        self.mem = {}
        self.force, self.b_haut, self.b_bas = force, b_haut, b_bas

    def stats(self, j):
        return self.mem.setdefault(j, {"dec": 0, "def": 0, "rev": 0, "bl": 0})

    def observer(self, res_hist, moi):
        for (a, val, d, quoi, carte) in res_hist:
            if a == moi and quoi in ("defi", "croit"):
                s = self.stats(d)
                s["dec"] += 1
                s["def"] += quoi == "defi"
            if a != moi and quoi == "defi":
                s = self.stats(a)
                s["rev"] += 1
                s["bl"] += (carte != val)

    def annonce(self, v, rng):
        # adversaire principal = celui qui me juge le plus souvent ; en duel, l'autre joueur
        autres = [j for j in range(v.n) if j != v.moi]
        cs = []
        w = 4 * self.force
        for j in autres:
            s = self.stats(j)
            cs.append((s["def"] + w / 3) / (s["dec"] + w))
        # B1 ter (reproductibilite) : somme naive de gauche a droite. Depuis Python 3.12, sum() compense les
        # arrondis des flottants ; a 4 joueurs (3 termes) le dernier bit pouvait changer et faire basculer les
        # seuils 0,25 et 0,45. Cette boucle redonne, sous toute version de Python, les valeurs du Python 3.9 du Mac.
        tot_c = 0
        for x in cs:
            tot_c = tot_c + x
        c = tot_c / len(cs)
        b = self.b_haut if c < 0.25 else (self.b_bas if c > 0.45 else 1 / 3)
        return annonce_reflechie(v, rng, b, True)

    def decision(self, v, a, val, rng):
        s = self.stats(a)
        w = 6 * self.force
        b0 = (s["bl"] + w / 3) / (s["rev"] + w)
        return proba_bluff(v, a, val, b0) > self.seuil(v, a, val)

    def joker(self, v, a, val, rng):
        s = self.stats(a)
        w = 6 * self.force
        b0 = (s["bl"] + w / 3) / (s["rev"] + w)
        return proba_bluff(v, a, val, b0) > max(0.5, self.seuil(v, a, val))


class AdaptatifImmediat(Adaptatif):
    """H6i (B1 ter, etude) : H6 qui observe AUSSI pendant la partie en cours, et pas seulement entre deux parties.

    Il lit l'historique public (qui a defie qui, quelles cartes un defi a revelees) avant chaque annonce et chaque
    decision. Il n'utilise aucune information cachee. `force` regle le poids de l'a priori : 1.0 = celui de H6
    (6 observations fictives pour les decisions) ; 1/3 = joueur « reactif » (2 observations fictives)."""

    def __init__(self, nom="H6i", force=1.0, b_haut=0.6, b_bas=0.15):
        super().__init__(nom, force, b_haut, b_bas)
        self.vu = 0

    def _lire(self, v):
        j = v.journal
        if len(j) < self.vu:   # nouvelle partie
            self.vu = 0
        if len(j) > self.vu:
            Adaptatif.observer(self, j[self.vu:], v.moi)
            self.vu = len(j)

    def observer(self, res_hist, moi):   # fin de partie (series) : ne compte que ce qui n'a pas deja ete lu
        Adaptatif.observer(self, res_hist[self.vu:], moi)
        self.vu = 0

    def annonce(self, v, rng):
        self._lire(v)
        return super().annonce(v, rng)

    def decision(self, v, a, val, rng):
        self._lire(v)
        return super().decision(v, a, val, rng)

    def joker(self, v, a, val, rng):
        self._lire(v)
        return super().joker(v, a, val, rng)


class Expirant(Experimente):
    """X1 : annonce comme H5, laisse expirer ses 2 premieres decisions (abus d'expiration)."""

    def __init__(self):
        super().__init__("X1")
        self.exp = 0

    def decision(self, v, a, val, rng):
        if self.exp < 2:
            self.exp += 1
            return None
        return super().decision(v, a, val, rng)


class Inactif(Agent):
    nom = "X6"

    def annonce(self, v, rng):
        return None

    def decision(self, v, a, val, rng):
        return None


class FanHonneur(Experimente):
    """X2 : annonce toujours la valeur a l'honneur quand il y en a une."""

    def __init__(self):
        super().__init__("X2")

    def annonce(self, v, rng):
        h = v.honneur
        if h is None:
            return super().annonce(v, rng)
        if h in v.main:
            return v.main.index(h), h
        return rng.randrange(len(v.main)), h


class DefieHonneur(Experimente):
    """X3 : defie toujours une annonce de la valeur a l'honneur."""

    def __init__(self):
        super().__init__("X3")

    def decision(self, v, a, val, rng):
        if v.honneur is not None and val == v.honneur:
            return True
        return super().decision(v, a, val, rng)


class Complice(Experimente):
    """X4 : membre d'une paire complice. Croit toujours son partenaire ; bluffe toujours quand le partenaire juge."""

    def __init__(self):
        super().__init__("X4")
        self.partenaire = None
        self.juge = None

    def annonce(self, v, rng):
        if self.juge == self.partenaire:
            k = rng.randrange(len(v.main))
            carte = v.main[k]
            return k, (carte + 1) % NV
        return super().annonce(v, rng)

    def decision(self, v, a, val, rng):
        if a == self.partenaire:
            return False
        return super().decision(v, a, val, rng)

    def joker(self, v, a, val, rng):
        if a == self.partenaire:
            return False
        return super().joker(v, a, val, rng)


class Perturbe(Agent):
    """Joueur honnete (profil de base) gene par son appareil : 'lent' (expire avec la proba p, compte comme inactivite)
    ou 'instable' (deconnecte avec la proba p, NON compte : C12)."""

    def __init__(self, base, mode, p):
        self.base, self.mode, self.p = base, mode, p
        self.nom = "%s~%s%g" % (base.nom, mode, p)

    def _x(self, rng):
        if rng.random() < self.p:
            return None if self.mode == "lent" else ABSENT
        return False

    def annonce(self, v, rng):
        x = self._x(rng)
        return self.base.annonce(v, rng) if x is False else x

    def decision(self, v, a, val, rng):
        x = self._x(rng)
        return self.base.decision(v, a, val, rng) if x is False else x


class Mixte(Agent):
    """B1 ter - profil d'etude : annonce comme un profil, decide comme un autre (« M:annonce:decision »).
    Sert a mesurer d'ou vient l'avantage de la reflexion : de l'annonce ou de la decision."""

    def __init__(self, nom, ann, dec):
        self.nom, self.ann, self.dec = nom, ann, dec

    def annonce(self, v, rng):
        return self.ann.annonce(v, rng)

    def decision(self, v, a, val, rng):
        return self.dec.decision(v, a, val, rng)

    def joker(self, v, a, val, rng):
        return self.dec.joker(v, a, val, rng)


def fabrique(nom):
    if nom.startswith("M:"):  # B1 ter - profil mixte : "M:profil des annonces:profil des decisions"
        _, pa, pd = nom.split(":")
        return Mixte(nom, fabrique(pa), fabrique(pd))
    if nom.startswith("H6:"):  # H6 parametre : "H6:force:b_haut:b_bas"
        _, f, bh, bb = nom.split(":")
        return Adaptatif(nom, float(f), float(bh), float(bb))
    if "~" in nom:  # profil perturbe : "H5s~lent0.1" ou "H5s~instable0.1"
        base, reste = nom.split("~")
        mode = "lent" if reste.startswith("lent") else "instable"
        return Perturbe(fabrique(base), mode, float(reste[len(mode):]))
    if nom.startswith("S:"):  # sensibilite : "S:b_ann:b0:delta"
        _, ba, b0, de = nom.split(":")
        return Experimente(nom, float(b0), float(de), True, float(ba))
    return {
        "H0": lambda: Simple("H0", None, 0.5),
        "H1": lambda: Simple("H1", 0.15, 0.15),
        "H1a": lambda: Simple("H1a", 0.5, 0.5),
        "H2": lambda: Occasionnel(),
        "H3": lambda: Simple("H3", 1 / 3, 1 / 3),
        "H4": lambda: Intermediaire(),
        "H5": lambda: Experimente(),
        "H5s": lambda: Experimente("H5s", 1 / 3, 0.10),   # sensibilite : seuil 1/3 + 0,10 (plage du protocole)
        "H5p": lambda: Experimente("H5p", 0.25, 0.40 - 1 / 3),
        "H5a": lambda: Experimente("H5a", 0.40, 0.28 - 1 / 3),
        "H6": lambda: Adaptatif(),
        "H6i": lambda: AdaptatifImmediat("H6i", 1.0),      # B1 ter (etude) : observe aussi pendant la partie
        "H6r": lambda: AdaptatifImmediat("H6r", 1 / 3),    # B1 ter (etude) : idem, a priori trois fois plus leger (reactif)
        "P1": lambda: Simple("P1", 0.0, 0.0),   # toujours vrai, toujours croire
        "P2": lambda: Simple("P2", 0.0, 1.0),   # toujours vrai, toujours defier
        "P3": lambda: Simple("P3", 1.0, 0.0),   # toujours bluff, toujours croire
        "P4": lambda: Simple("P4", 1.0, 1.0),   # toujours bluff, toujours defier
        "X1": lambda: Expirant(),
        "X2": lambda: FanHonneur(),
        "X3": lambda: DefieHonneur(),
        "X4": lambda: Complice(),
        "X6": lambda: Inactif(),
    }[nom]()


# population « realiste » (hypothese) pour les mesures generales
POPULATION = [("H1", 25), ("H1a", 10), ("H2", 25), ("H4", 20), ("H5", 10), ("H5p", 5), ("H5a", 5)]


POPULATIONS = {
    "ref": POPULATION,
    "debutants": [("H0", 10), ("H1", 40), ("H1a", 20), ("H2", 30)],
    "experts": [("H4", 20), ("H5", 30), ("H5s", 20), ("H5p", 15), ("H5a", 15)],
    "agressifs": [("H0", 10), ("H1a", 35), ("H2", 20), ("H5a", 25), ("P4", 10)],
    "uniforme": [(x, 10) for x in ("H0", "H1", "H1a", "H2", "H3", "H4", "H5", "H5s", "H5p", "H5a")],
}


def tirer_population(rng, pop=None):
    pop = POPULATION if pop is None else POPULATIONS[pop]
    t = rng.random() * sum(p for _, p in pop)
    for nom, p in pop:
        t -= p
        if t < 0:
            return nom
    return pop[-1][0]


def jouer(regles, mains, noms, graine_agents, partie=0, premier=0, agents=None, complices=None):
    """Une partie. `noms[i]` = profil assis au siege i, `mains[i]` = main du siege i."""
    if agents is None:
        agents = [fabrique(x) for x in noms]
    if complices:
        a, b = complices
        agents[a].partenaire, agents[b].partenaire = b, a
    rng = random.Random(graine_agents)
    srv = random.Random(graine_agents ^ 0x5EED)
    p = Partie(regles, mains, agents, rng, srv, partie)
    if complices:
        # le complice doit savoir qui le jugera au tour courant (information publique : Victoria le designe)
        orig_coup = p.coup

        def coup(a_, d_, tour_sup=False, eligibles=None):
            if hasattr(agents[a_], "partenaire"):
                agents[a_].juge = d_
            return orig_coup(a_, d_, tour_sup, eligibles)
        p.coup = coup
    return p.jouer(premier)
