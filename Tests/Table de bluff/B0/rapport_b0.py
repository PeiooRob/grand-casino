"""Met en forme les resultats des simulations B0 en tableaux Markdown (resultats/*.md)."""
import json
import os

ICI = os.path.dirname(os.path.abspath(__file__))
R = os.path.join(ICI, "resultats")
eq = json.load(open(os.path.join(R, "equilibrage.json"), encoding="utf-8"))
ec = json.load(open(os.path.join(R, "economie_frequentation.json"), encoding="utf-8"))
NOMS = eq["profils"]
VAR = {
    "V0_dossier_32": "V0 · règles du dossier (32 cartes)",
    "V0b_paquet_52": "V0b · paquet de 52 cartes",
    "V1_scores_fin": "V1 · scores publics en fin de partie",
    "V2_valeur_imposee": "V2 · valeur imposée par le croupier",
    "V2b_deux_valeurs": "V2b · deux valeurs proposées par le croupier",
    "V2b_deux_valeurs_departage": "V2b + départage",
    "V3_departage": "V3 · règles du dossier + départage",
    "V4_paquet_24": "V4 · paquet réduit de 24 cartes",
    "V6_risque": "V6 · prise de risque (−1 au perdant d'un défi)",
    "V7_imposee_risque": "V7 · valeur imposée + prise de risque",
}


def pc(x):
    return f"{100 * x:.1f} %"


def sortie(nom, lignes):
    with open(os.path.join(R, nom), "w", encoding="utf-8") as f:
        f.write("\n".join(lignes) + "\n")


# ---- 1. synthese par variante
L = ["| Variante | Égalités 2 / 3 / 4 j | Scores 0–0 (2 j) | Durée 2 / 3 / 4 j | Observateur vs moyenne (2 / 3 / 4 j) | Aléatoire (2 / 3 / 4 j) | Expert seul contre 3 aléatoires |",
     "|---|---|---|---|---|---|---|"]
for k, nom in VAR.items():
    v = eq["variantes"][k]
    t = [v[f"tables_{n}"] for n in (2, 3, 4)]
    eg = " / ".join(pc(x["egalites"]) for x in t)
    du = " / ".join(f"{round(x['duree']['moyenne'])} s" for x in t)
    ob = " / ".join(pc(x["profils"]["observateur"]["victoire"]) for x in t)
    al = " / ".join(pc(x["profils"]["aleatoire"]["victoire"]) for x in t)
    ex = pc(v["contre_aleatoires"]["expert"]["4"])
    L.append(f"| {nom} | {eg} | {pc(t[0]['nuls'])} | {du} | {ob} | {al} | {ex} |")
L.append("")
L.append("Part équitable : 50 % à 2 joueurs, 33,3 % à 3, 25 % à 4. « Expert seul contre 3 aléatoires » : part de victoires d'un joueur Expert assis avec 3 joueurs aléatoires (équitable : 25 %).")
sortie("synthese_variantes.md", L)

# ---- 2. profils par variante (tables melangees)
for k in ("V0_dossier_32", "V2b_deux_valeurs_departage", "V2_valeur_imposee", "V6_risque"):
    v = eq["variantes"][k]
    L = [f"**{VAR[k]}** — part de victoires dans des tables aux profils tirés au hasard (ex aequo comptés au prorata)", "",
         "| Profil | 2 joueurs | 3 joueurs | 4 joueurs | Score moyen à 4 |", "|---|---|---|---|---|"]
    for p, nom in NOMS.items():
        t = [v[f"tables_{n}"]["profils"][p] for n in (2, 3, 4)]
        L.append(f"| {nom} | {pc(t[0]['victoire'])} | {pc(t[1]['victoire'])} | {pc(t[2]['victoire'])} | {t[2]['score_moyen']:.2f} |")
    L += ["", "| Places autour de la table (1 = premier à annoncer) | " + " | ".join(f"{n} joueurs" for n in (2, 3, 4)) + " |", "|---|---|---|---|"]
    L.append("| Part de victoires par place | " + " | ".join(" / ".join(pc(x) for x in v[f"tables_{n}"]["places"]) for n in (2, 3, 4)) + " |")
    L += ["", "| Joueur seul contre des joueurs aléatoires | 2 joueurs | 3 joueurs | 4 joueurs |", "|---|---|---|---|"]
    for h, d in v["contre_aleatoires"].items():
        L.append(f"| {NOMS[h]} | {pc(d['2'])} | {pc(d['3'])} | {pc(d['4'])} |")
    L += ["", "| Joueur seul contre des Experts | 2 joueurs | 4 joueurs |", "|---|---|---|"]
    for h, d in v["contre_experts"].items():
        L.append(f"| {NOMS[h]} | {pc(d['2'])} | {pc(d['4'])} |")
    sortie(f"profils_{k}.md", L)

# ---- 3. duels 2 joueurs (V0)
v = eq["variantes"]["V0_dossier_32"]["duels"]
ks = list(NOMS)
L = ["| Ligne contre colonne | " + " | ".join(NOMS[c].split(" (")[0] for c in ks) + " |", "|---" * (len(ks) + 1) + "|"]
for a in ks:
    L.append(f"| {NOMS[a].split(' (')[0]} | " + " | ".join(pc(v[f'{a}|{b}']['victoire']) for b in ks) + " |")
sortie("duels_V0.md", L)

# ---- 4. theorie
th = eq["theorie"]
L = ["| Joueurs | Prise de risque | Bluff d'équilibre | Défi d'équilibre |", "|---|---|---|---|"]
for e in th["equilibres"]:
    L.append(f"| {e['joueurs']} | {'oui' if e['risque'] else 'non'} | {pc(e['bluff'])} | {pc(e['defi'])} |")
L += ["", "| Bluff p | Défi q | Écart moyen gagné par l'auteur à 2 joueurs |", "|---|---|---|"]
for e in th["deux_joueurs"]:
    L.append(f"| {e['p']} | {e['q']} | {e['ecart_moyen_auteur']:+.3f} |")
sortie("theorie.md", L)

# ---- 5. economie
L = []
for ok, o in ec["options"].items():
    L += [f"**{o['nom']}**", "", "| Profil | Joueurs | 15 min | 30 min | 1 h | 2 h | XP en 1 h | Niveau atteint en 2 h (depuis 1) |", "|---|---|---|---|---|---|---|---|"]
    tab = o["tableau"]
    for pn in ("débutant", "moyen", "fort (observateur)"):
        for n in (2, 3, 4):
            c = [tab[f"{pn}|{n}|{m}"] for m in (15, 30, 60, 120)]
            L.append(f"| {pn} | {n} | {c[0]['credits_moy']} | {c[1]['credits_moy']} | {c[2]['credits_moy']} ({c[2]['credits_p10']}–{c[2]['credits_p90']}) | {c[3]['credits_moy']} | {c[2]['xp_moy']} | {c[3]['niveau_depuis_1']} |")
    L.append("")
L += ["**Ententes entre deux amis (1 h, parties les plus rapides, victoires alternées)**", "",
      "| Option | Joueurs | Mesure | Parties | Brut | Versé après rendement |", "|---|---|---|---|---|---|"]
for k, x in ec["ententes_1h"].items():
    ok, n, mit = k.split("|")
    L.append(f"| {ok} | {n} | {x['mesure']} | {x['parties']} | {x['brut']} | {x['credits']} |")
sortie("economie.md", L)

# ---- 6. frequentation
fq = ec["frequentation"]
L = []
for f in ("0.1", "0.25"):
    L += [f"**Part du temps que chaque joueur souhaite passer au bluff : {int(float(f) * 100)} %**", "",
          "| Joueurs sur le serveur | Tables | Placement | Parties / h | Attente moyenne avant la partie | Abandons / h | Joueurs par partie |", "|---|---|---|---|---|---|---|"]
    for N in ("1", "2", "5", "10", "20", "40", "60", "80"):
        for T in ("1", "2", "3", "4", "6"):
            for pol, no, nom in (("dispersion", "0", "au hasard"), ("priorite", "1", "tables occupées d'abord + appel discret")):
                x = fq[f"{N}|{f}|{T}|{pol}|{no}"]
                att = "—" if x["attente_moy"] is None else f"{x['attente_moy']} s"
                jp = "—" if x["joueurs_par_partie"] is None else x["joueurs_par_partie"]
                L.append(f"| {N} | {T} | {nom} | {x['parties_par_heure']} | {att} | {x['abandons_par_heure']} | {jp} |")
    L.append("")
sortie("frequentation.md", L)

# ---- 7. exemples
noms_r = {True: "bluff", False: "vérité"}
L = []
for ex in eq["exemples"]:
    L += [f"**Partie à {len(ex['joueurs'])} joueurs** — " + ", ".join(f"J{i + 1} {n}" for i, n in enumerate(ex["joueurs"])), "",
          "| Tour | Auteur | Carte posée | Annonce | Suivant | Décision | Point |", "|---|---|---|---|---|---|---|"]
    for c in ex["coups"]:
        if c["defi"]:
            point = f"J{c['suivant'] + 1} (bluff démasqué)" if c["bluff"] else f"J{c['auteur'] + 1} (vérité défiée)"
        else:
            point = f"J{c['auteur'] + 1} en privé (bluff cru)" if c["bluff"] else "aucun"
        L.append(f"| {c['tour']} | J{c['auteur'] + 1} | {c['carte']} | {c['annonce']} | J{c['suivant'] + 1} | {'défie' if c['defi'] else 'croit'} | {point} |")
    g = ", ".join(f"J{i + 1}" for i in ex["gagnants"])
    L += ["", f"Scores : " + " · ".join(f"J{i + 1} {s}" for i, s in enumerate(ex["scores"])) + f" — gagnant(s) : {g} — durée simulée {ex['duree']} s", ""]
sortie("exemples.md", L)
print("rapports ecrits dans", R)
