# -*- coding: utf-8 -*-
"""Genere le rapport HTML autonome de B1 et B1 bis (aucune ressource externe, fonctionne hors ligne).

Usage (depuis le dossier grand-casino-B1) :  python3 rapport/generer_rapport.py
Entrees : RAPPORT_B1_bis.md (texte), RAPPORT_B1.md (rappel), resultats_bis/*.json, journaux log_bis_*.txt
Sortie  : Rapport-B1-bis.html
Les graphiques sont calcules a partir des fichiers JSON de resultats ; le texte vient du rapport Markdown,
ou les marqueurs <!--GRAPH:nom--> sont remplaces par les graphiques correspondants."""
import io, json, os, re, sys
from html import escape

ICI = os.path.dirname(os.path.abspath(__file__))
RACINE = os.path.dirname(ICI)
sys.path.insert(0, ICI)
import graphiques as G  # noqa: E402

RES = os.path.join(RACINE, "resultats_bis")


def J(nom):
    with io.open(os.path.join(RES, nom + ".json"), encoding="utf-8") as f:
        return json.load(f)


def P(nom, cle, facteur=100.0):
    d = J(nom)[cle]
    return d["moy"] * facteur


# ------------------------------------------------------------------ Markdown minimal -> HTML
def inline(s):
    s = escape(s, quote=False)
    s = re.sub(r"\[\[([^\]]+)\]\]", r"\1", s)
    s = re.sub(r"`([^`]+)`", r"<code>\1</code>", s)
    s = re.sub(r"\*\*(.+?)\*\*", r"<b>\1</b>", s)
    s = re.sub(r"~~(.+?)~~", r"<s>\1</s>", s)
    s = re.sub(r"(?<![\w*])\*(?!\s)(.+?)(?<!\s)\*(?![\w*])", r"<i>\1</i>", s)
    return s


def slug(s, vus):
    b = re.sub(r"[^a-z0-9]+", "-", s.lower().translate(str.maketrans("àâäéèêëîïôöùûüç", "aaaeeeeiioouuuc"))).strip("-")[:60] or "s"
    k, i = b, 2
    while k in vus:
        k, i = "%s-%d" % (b, i), i + 1
    vus.add(k)
    return k


def md2html(texte, graphes, vus, toc=None, prefixe_niveau=0):
    out = []
    lignes = texte.split("\n")
    i = 0
    para = []
    pile = []  # listes ouvertes : (indent, type)

    def fermer_para():
        if para:
            out.append("<p>%s</p>" % inline(" ".join(x.strip() for x in para)))
            para.clear()

    def fermer_listes(jusqua=-1):
        while pile and pile[-1][0] > jusqua:
            out.append("</li></%s>" % pile.pop()[1])

    while i < len(lignes):
        l = lignes[i]
        st = l.strip()
        m_li = re.match(r"^(\s*)([-*]|\d+\.)\s+(.*)$", l)
        if st.startswith("```"):
            fermer_para(); fermer_listes()
            j = i + 1
            bloc = []
            while j < len(lignes) and not lignes[j].strip().startswith("```"):
                bloc.append(lignes[j]); j += 1
            out.append("<pre>%s</pre>" % escape("\n".join(bloc)))
            i = j + 1
            continue
        if st.startswith("<!--GRAPH:"):
            fermer_para(); fermer_listes()
            nom = st[len("<!--GRAPH:"):-3].strip()
            out.append(graphes[nom]())
            i += 1
            continue
        if not st:
            fermer_para()
            if not (pile and i + 1 < len(lignes) and re.match(r"^\s*([-*]|\d+\.)\s+", lignes[i + 1])):
                fermer_listes()
            i += 1
            continue
        if st.startswith("#"):
            fermer_para(); fermer_listes()
            niv = len(st) - len(st.lstrip("#"))
            txt = st[niv:].strip()
            niv = min(6, niv + prefixe_niveau)
            k = slug(txt, vus)
            out.append('<h%d id="%s">%s</h%d>' % (niv, k, inline(txt), niv))
            if toc is not None and niv == 2:
                toc.append((k, txt))
            i += 1
            continue
        if st.startswith("|"):
            fermer_para(); fermer_listes()
            rows = []
            while i < len(lignes) and lignes[i].strip().startswith("|"):
                rows.append(lignes[i].strip()); i += 1
            cells = [[c.strip() for c in r.strip("|").split("|")] for r in rows]
            head, body = cells[0], [c for c in cells[2:]] if len(cells) > 1 and set(cells[1][0]) <= set("-: ") else cells[1:]
            h = "".join("<th>%s</th>" % inline(c) for c in head)
            b = "".join("<tr>%s</tr>" % "".join("<td>%s</td>" % inline(c) for c in r) for r in body)
            out.append('<div class="tab"><table><thead><tr>%s</tr></thead><tbody>%s</tbody></table></div>' % (h, b))
            continue
        if st.startswith(">"):
            fermer_para(); fermer_listes()
            bloc = []
            while i < len(lignes) and lignes[i].strip().startswith(">"):
                bloc.append(lignes[i].strip()[1:].strip()); i += 1
            out.append("<blockquote>%s</blockquote>" % "<br>".join(inline(x) for x in bloc if x))
            continue
        if st == "---":
            fermer_para(); fermer_listes()
            out.append("<hr>")
            i += 1
            continue
        if st.startswith("<"):
            fermer_para(); fermer_listes()
            out.append(st)
            i += 1
            continue
        if m_li:
            fermer_para()
            ind = len(m_li.group(1))
            typ = "ol" if m_li.group(2)[0].isdigit() else "ul"
            if pile and ind == pile[-1][0]:
                out.append("</li><li>")
            elif pile and ind < pile[-1][0]:
                fermer_listes(ind)
                if pile and pile[-1][0] == ind:
                    out.append("</li><li>")
                else:
                    out.append("<%s><li>" % typ); pile.append((ind, typ))
            else:
                out.append("<%s><li>" % typ); pile.append((ind, typ))
            out.append(inline(m_li.group(3)))
            i += 1
            continue
        if pile and l.startswith(" "):  # suite d'un element de liste
            out.append(" " + inline(st))
            i += 1
            continue
        fermer_listes()
        para.append(l)
        i += 1
    fermer_para(); fermer_listes()
    return "\n".join(out)


# ------------------------------------------------------------------ graphiques (calcules depuis les JSON)
FAM_DUEL = ["H0", "H1", "H1a", "H2", "H3", "H4", "H5", "H5p", "H5a", "H5s", "H6", "P1", "P2", "P3", "P4"]
FAM_MULTI = ["H0", "H1", "H1a", "H2", "H4", "H5", "H5s", "H6", "P1", "P2", "P3", "P4", "pop"]
LIB = {"pop": "population"}


def g_experts(n, cle, titre, sous):
    fam = FAM_DUEL if n == 2 else FAM_MULTI
    vals = [[P("x_%s_%d_%s" % (e, n, f), cle) for e in ("H5", "H5s", "H6")] for f in fam]
    ic = [[J("x_%s_%d_%s" % (e, n, f))[cle]["ic95"] * 100 for e in ("H5", "H5s", "H6")] for f in fam]
    return G.points(titre, ["contre " + LIB.get(f, f) for f in fam], ["H5", "H5s", "H6"], vals, 0, 100,
                    ref=100.0 / n, ref_lab="part équitable %.0f %%" % (100.0 / n), sous_titre=sous, ic=ic)


def g_apprentissage():
    adv = ["H1", "H5s", "P1", "P3"]
    xs = list(range(1, 11))
    vals = [[P("x_H6_2_%s" % a, "g%02d" % k) for k in xs] for a in adv]
    return G.courbes("H6 apprend au fil des revanches (duel)", xs, ["contre " + a for a in adv], vals, 30, 100,
                     xlab="partie de la série (1 = première partie)", ylab="part de H6 (%)", ref=50, ref_lab="équitable",
                     sous_titre="Part de victoire de H6 à chaque partie d'une série de 10, mêmes adversaires (5 000 séries).")


def g_rotation():
    lignes, vals = [], []
    for prof, lp in (("H5", "H5"), ("H5s", "H5s"), ("pop", "population")):
        for n, par in ((2, 0), (3, 0), (3, 1), (4, 0)):
            lab = "%s, %d j" % (lp, n) + (" (partie %s)" % ("paire" if par == 0 else "impaire") if n == 3 else "")
            row = []
            for ms in ("D", "B"):
                d = J("rot_%s_%s_%d_p%d" % (ms, prof, n, par))
                ps = [d["r|pos%d" % k]["moy"] * 100 for k in range(n)]
                row.append(max(abs(x - 100.0 / n) for x in ps))
            lignes.append(lab); vals.append(row)
    return G.barres("Partie isolée : écart maximal au partage égal selon la position", lignes, ["sans mort subite", "mort subite B"], vals, 4,
                    unite=" pt", sous_titre="Joueurs identiques, 50 000 parties par configuration. Sur un cycle complet de n parties, l'écart vaut 0 par construction.",
                    ref=[(1.5, "1,5 (acceptation)"), (3, "3 (rejet)")], dec=2)


def g_ms_egalites():
    lignes, vals = [], []
    for n in (2, 3, 4):
        d = J("ms_pop_%d" % n)
        lignes.append("%d joueurs" % n)
        vals.append([d["%s|egal_apres" % m]["moy"] * 100 for m in ("D", "A", "B")])
    return G.barres("Égalités restantes (partage) selon la variante de mort subite", lignes, ["D : sans mort subite", "A : 1 tour", "B : 2 tours au plus"], vals, 30,
                    sous_titre="Population de référence, 20 000 donnes en miroir, variantes appariées. C = B à 3 et 4 joueurs, C = D en duel.",
                    ref=[(15, "15 % excellent"), (20, "20 %"), (25, "25 %")])


def g_ms_durees():
    lignes, vals = [], []
    for n in (2, 3, 4):
        d = J("ms_pop_%d" % n)
        for m, lm in (("D", "D"), ("A", "A"), ("B", "B")):
            x = d["DUREE %s|typique" % m]
            lignes.append("%d j, %s" % (n, lm))
            vals.append([x["moy"], x["p95"]])
    return G.barres("Durée d'une partie au rythme typique (modèle par phases)", lignes, ["moyenne", "95e centile"], vals, 300, unite=" s",
                    sous_titre="Secondes, révélations et annonces de Victoria comprises. Repères : 120 s (duel) et 210 s (4 joueurs).",
                    ref=[(120, "120 s"), (210, "210 s")], dec=0)


def g_attente():
    d = J("economie_bis")["courbe_attente"]
    noms = [("aucune", "sans protection"), ("A", "A durée min."), ("B", "B progressive"), ("C", "C rendement décr."), ("D", "D = B × C")]
    xs = [x[0] for x in d["aucune"]]
    vals = [[x[1] for x in d[k]] for k, _ in noms]
    return G.courbes("Attendre rapporte-t-il ? Crédits versés par heure et par compte", xs, [l for _, l in noms], vals, 0, 9000, xlab="durée de chaque partie imposée par les deux comptes (s)",
                     ylab="Crédits versés / h / compte", unite=" Cr", pas_y=1500,
                     sous_titre="Deux comptes d'une même personne qui alternent les victoires en duel, grille 150/340/600, Économie V2 appliquée.")


def g_eco(grille, prots):
    t = J("economie_bis")["tableau"]
    scen = sorted(set(k.split("|")[1] for k in t if k.startswith(grille)))
    lignes, vals = [], []
    for s in scen:
        lignes.append(s.split(" ")[0])
        vals.append([t["%s|%s|%s" % (grille, s, p)]["brut0"] for p in prots])
    xmax = max(5000, 5000 * (int(max(max(r) for r in vals) * 1.08) // 5000 + 1))
    return G.barres("Crédits bruts par heure du compte 0, grille %s" % grille, lignes, [("sans protection" if p == "sans protection" else "protection " + p) for p in prots], vals, xmax, unite=" Cr",
                    sous_titre="Moyenne de 300 heures simulées. Le compte 0 est le compte suivi (le principal dans les abus). Repère : 6 500 bruts par heure.",
                    ref=[(6500, "6 500")], dec=0)


def g_perturbe(n):
    ps = [0, 2, 5, 10, 20]
    series, vals = [], []
    for mode, regle, lab in (("lent", "c", "lent, règle 2c3t"), ("lent", "t", "lent, règle 3t"), ("instable", "c", "instable (déconnexions)")):
        row = [P("exb_ref_%d" % n, "r|joueur0")]
        for p in (0.02, 0.05, 0.1, 0.2):
            row.append(P("exb_%s_%s_%d" % (mode, p, n), "%s|joueur0" % regle))
        series.append(lab); vals.append(row)
    return G.courbes("Joueur honnête gêné par son appareil, %d joueurs" % n, ps, series, vals, 0, 60 if n == 2 else 40, xlab="part des actions perdues (%)",
                     ylab="part de victoire (%)", ref=100.0 / n, ref_lab="équitable", pas_y=10,
                     sous_titre="Base H5s contre H5s. « lent » : expire (compte comme inactivité) ; « instable » : déconnexion reconnue (ne compte pas, C12).")


def g_ententes():
    lignes, vals = [], []
    for n, k, lab in ((3, "ref", "3 joueurs, règle actuelle"), (3, "joker", "3 joueurs, joker de défi"), (4, "ref", "4 joueurs, règle actuelle")):
        row = []
        for inc in ("H5", "H5s", "H4"):
            da, ds = J("entb_avec_%s_%d" % (inc, n)), J("entb_sans_%s_%d" % (inc, n))
            a = sum(da["%s|joueur%d" % (k, s)]["moy"] for s in range(2, n)) / (n - 2)
            b = sum(ds["%s|joueur%d" % (k, s)]["moy"] for s in range(2, n)) / (n - 2)
            row.append(100.0 * a / b)
        lignes.append(lab); vals.append(row)
    return G.barres("Effet propre d'une paire complice sur l'inconnu", lignes, ["inconnu H5", "inconnu H5s", "inconnu H4"], vals, 100,
                    unite=" %", sous_titre="Part de l'inconnu face à la paire complice, rapportée à sa part face aux mêmes joueurs sans entente (deux H5). 20 000 donnes en miroir à 3 joueurs, 10 000 à 4.",
                    ref=[(50, "50 % rejet"), (70, "70 % acceptation")], dec=0)


ECO_LIB = [("S1 ", "S1 deux amis (duel)"), ("S2 ", "S2 niveaux différents"), ("S2b", "S2b H6 contre H1"), ("S3 ", "S3 expert + 3 débutants"),
           ("S8 ", "S8 honnêtes rapides"), ("S6 ", "S6 honnête face à une paire"), ("S7 ", "S7 serveur peu peuplé"),
           ("S9 ", "S9 comptes alternés au seuil"), ("S10 ", "S10 nourrissage 90 %, au seuil"), ("S10b", "S10b nourrissage 90 %, typique"),
           ("S4b", "S4b nourrissage, vitesse max."), ("S5 ", "S5 4 complices, vitesse max."), ("S5b", "S5b 4 complices, au seuil")]


def g_eco_reco():
    t = J("economie_bis_complement")
    scen = sorted(set(k.split("|")[0] for k in t if "|" in k))
    lignes, vals = [], []
    for pre, lab in ECO_LIB:
        s = [x for x in scen if x.startswith(pre)]
        assert len(s) == 1, (pre, s)
        lignes.append(lab)
        vals.append([t["%s|%s" % (s[0], p)]["brut0"] for p in ("B+O4r:6:0.9", "B+O4r:6:0.9:0.1")])
    return G.barres("Crédits bruts par heure du compte suivi, avec protection", lignes, ["B + O4r, victoires réduites à 25 %", "B + O4r, victoires réduites à 10 % (recommandée)"], vals, 10000,
                    unite=" Cr", sous_titre="Grille 150/340/600, moyenne de 300 heures simulées. Joueurs honnêtes en haut, abus en bas. Sans protection, les abus atteignent 8 000 à 30 000 (tableau ci-dessous). Repère : 6 500 bruts par heure.",
                    ref=[(6500, "6 500")], dec=0)


def g_mains():
    cats = [("brelan+", "brelan ou mieux"), ("deux_paires", "deux paires"), ("une_paire", "une paire"), ("cinq_valeurs", "cinq valeurs")]
    lignes, vals = [], []
    for prof in ("H5s", "H1", "pop"):
        for n in (2, 3, 4):
            d = J("main_%s_%d" % (prof, n))
            lignes.append("%s, %d j" % (LIB.get(prof, prof), n))
            vals.append([d["r|main_" + c]["moy"] * 100 - 100.0 / n for c, _ in cats])
    rows = [[l] + ["%+.1f" % x for x in r] for l, r in zip(lignes, vals)]
    return G.tableau(["Table"] + [lc for _, lc in cats], rows) + '<p class="note">Écart à la part équitable, en points (joueurs identiques, 20 000 donnes en miroir).</p>'


GRAPHES = {
    "experts_duel_1": lambda: g_experts(2, "g01", "Duel : première partie contre chaque profil", "Part de victoire de l'expert sur la 1re partie d'une série (5 000 séries). Survoler un point pour l'intervalle."),
    "experts_duel_610": lambda: g_experts(2, "moy_6_10", "Duel : après plusieurs revanches (parties 6 à 10)", "Même série, moyenne des parties 6 à 10 : seul H6 change de comportement."),
    "experts_3": lambda: g_experts(3, "moy", "3 joueurs : moyenne des 10 parties", "L'expert contre deux adversaires du même profil (5 000 séries)."),
    "experts_4": lambda: g_experts(4, "moy", "4 joueurs : moyenne des 10 parties", "L'expert contre trois adversaires du même profil (5 000 séries)."),
    "apprentissage": g_apprentissage,
    "rotation": g_rotation,
    "ms_egalites": g_ms_egalites,
    "ms_durees": g_ms_durees,
    "attente": g_attente,
    "eco_reco": g_eco_reco,
    "perturbe_2": lambda: g_perturbe(2),
    "perturbe_4": lambda: g_perturbe(4),
    "ententes": g_ententes,
    "mains": g_mains,
}

CSS = """
:root{--page:#f9f9f9;--surf:#ffffff;--ink:#191919;--ink2:#666666;--grille:#e7e7e7;--axe:#c2c2c2;--accent:#7a1f2b;--or:#a8812a;
--s1:#257de0;--s2:#f47230;--s3:#00b894;--s4:#f2a600;--s5:#ee7fac;--s6:#008a17;--s7:#6a4ce2;--s8:#ec4647;--bord:#e2ddd3;--code:#f1eee8}
@media (prefers-color-scheme:dark){:root:not([data-theme=light]){--page:#0b0b0b;--surf:#191919;--ink:#efefef;--ink2:#9c9c9c;--grille:#303030;--axe:#474747;--accent:#d98a96;--or:#d6b25e;
--s1:#338ced;--s2:#e76624;--s3:#00a888;--s4:#d28e05;--s5:#e24d8b;--s6:#0aac23;--s7:#9887ef;--s8:#eb6263;--bord:#333;--code:#242424}}
:root[data-theme=dark]{--page:#0b0b0b;--surf:#191919;--ink:#efefef;--ink2:#9c9c9c;--grille:#303030;--axe:#474747;--accent:#d98a96;--or:#d6b25e;
--s1:#338ced;--s2:#e76624;--s3:#00a888;--s4:#d28e05;--s5:#e24d8b;--s6:#0aac23;--s7:#9887ef;--s8:#eb6263;--bord:#333;--code:#242424;color-scheme:dark}
*{box-sizing:border-box}
html{scroll-behavior:smooth}
body{margin:0;background:var(--page);color:var(--ink);font:16px/1.55 -apple-system,BlinkMacSystemFont,"Segoe UI",system-ui,sans-serif}
header.titre{background:var(--surf);border-bottom:3px solid var(--or);padding:28px 24px 18px}
header.titre .in{max-width:1100px;margin:0 auto}
header.titre h1{margin:0 0 6px;font-size:28px;letter-spacing:.01em;color:var(--accent)}
header.titre p{margin:2px 0;color:var(--ink2)}
.bouton{float:right;border:1px solid var(--bord);background:var(--surf);color:var(--ink);border-radius:8px;padding:6px 12px;cursor:pointer;font:inherit;font-size:14px}
.cadre{display:flex;max-width:1100px;margin:0 auto;gap:28px;padding:0 24px}
nav.toc{position:sticky;top:0;align-self:flex-start;width:250px;flex:none;max-height:100vh;overflow:auto;padding:22px 0;font-size:14px}
nav.toc a{display:block;color:var(--ink2);text-decoration:none;padding:3px 8px;border-left:2px solid transparent}
nav.toc a:hover{color:var(--ink);border-left-color:var(--or)}
main{flex:1;min-width:0;padding:10px 0 60px}
h2{margin:42px 0 12px;padding-top:10px;border-top:1px solid var(--bord);font-size:23px;color:var(--accent)}
h3{margin:26px 0 8px;font-size:18px}
h4{margin:18px 0 6px;font-size:16px;color:var(--ink2)}
p,li{max-width:80ch}
code{background:var(--code);padding:1px 5px;border-radius:4px;font-size:.92em}
pre{background:var(--code);padding:12px;border-radius:8px;overflow:auto;font-size:12.5px;line-height:1.45}
blockquote{margin:12px 0;padding:10px 14px;border-left:4px solid var(--or);background:var(--surf);border-radius:0 8px 8px 0}
.tab{overflow-x:auto;margin:10px 0 16px}
table{border-collapse:collapse;font-size:14px;background:var(--surf)}
th,td{border:1px solid var(--bord);padding:6px 9px;text-align:left;vertical-align:top}
th{background:var(--code)}
figure{margin:18px 0 24px;background:var(--surf);border:1px solid var(--bord);border-radius:10px;padding:14px 14px 8px}
figcaption{font-size:15px;margin-bottom:6px}
figcaption .sous{color:var(--ink2);font-size:13px}
.legende{display:flex;flex-wrap:wrap;gap:14px;font-size:13px;color:var(--ink2);margin:4px 0 6px}
.lg{display:inline-flex;align-items:center;gap:6px}
svg.graph{width:100%;height:auto;display:block}
svg .grille{stroke:var(--grille);stroke-width:1}
svg .rail{stroke:var(--grille);stroke-width:1}
svg .ref{stroke:var(--ink2);stroke-width:1.5;stroke-dasharray:4 4}
svg .axe{fill:var(--ink2);font-size:11px}
svg .lib{fill:var(--ink);font-size:12px}
svg .val{fill:var(--ink2);font-size:11px;paint-order:stroke;stroke:var(--surf);stroke-width:3px;stroke-linejoin:round}
svg .axe,svg .lib{paint-order:stroke;stroke:var(--surf);stroke-width:3px;stroke-linejoin:round}
svg .anneau{stroke:var(--surf);stroke-width:2}
svg .pt:hover circle.anneau{stroke:var(--ink)}
details{margin:10px 0;background:var(--surf);border:1px solid var(--bord);border-radius:8px;padding:8px 12px}
summary{cursor:pointer;color:var(--ink2)}
.note{color:var(--ink2);font-size:13px}
@media (max-width:860px){nav.toc{display:none}.cadre{padding:0 14px}}
@media print{nav.toc,.bouton{display:none}body{background:#fff}}
"""

JS = """
(function(){var b=document.getElementById('theme');if(!b)return;b.addEventListener('click',function(){
var r=document.documentElement,c=r.getAttribute('data-theme');
var sombre=c?c==='dark':window.matchMedia('(prefers-color-scheme: dark)').matches;
r.setAttribute('data-theme',sombre?'light':'dark');});})();
"""


def lire(nom):
    with io.open(os.path.join(RACINE, nom), encoding="utf-8") as f:
        return f.read()


def main():
    vus, toc = set(), []
    corps = md2html(lire("RAPPORT_B1_bis.md"), GRAPHES, vus, toc)
    b1 = lire("RAPPORT_B1.md")
    b1 = re.sub(r"^# .*\n", "", b1, count=1)
    k = slug("rappel-b1", vus)
    toc.append((k, "Annexe A — Rapport B1 (rappel intégral)"))
    annexe_b1 = '<h2 id="%s">Annexe A — Rapport B1 (rappel intégral)</h2>\n' % k + md2html(b1, GRAPHES, vus, None, prefixe_niveau=1)
    k2 = slug("journaux", vus)
    toc.append((k2, "Annexe B — Journaux bruts de B1 bis"))
    journaux = ['<h2 id="%s">Annexe B — Journaux bruts de B1 bis</h2>' % k2,
                '<p>Sorties exactes des scripts, sans retouche. Elles contiennent toutes les valeurs citées.</p>']
    for nom, titre in (("log_bis_1.txt", "bis_1 — références expérimentées"), ("log_bis_2.txt", "bis_2 — rotation et mort subite"),
                       ("log_bis_3.txt", "bis_3 — expirations"), ("log_bis_4.txt", "bis_4 — ententes à 3 joueurs"),
                       ("log_bis_4b.txt", "bis_4b — effet propre de l'entente, 3 et 4 joueurs"),
                       ("log_bis_5.txt", "bis_5 — méthodologie"), ("log_bis_6.txt", "bis_6 — forfait et invariants"),
                       ("log_bis_7.txt", "bis_7 — économie"), ("log_bis_7b.txt", "bis_7b — économie, complément (O4r, nourrissage déguisé)"),
                       ("log_controles_bis.txt", "contrôles (mort subite, test de bruit, historique de H6)"),
                       ("log_nonregression.txt", "non-régression avec B1 (2 400 parties)")):
        if os.path.exists(os.path.join(RACINE, nom)):
            journaux.append("<details><summary>%s (%s)</summary><pre>%s</pre></details>" % (escape(titre), nom, escape(lire(nom))))
    nav = "".join('<a href="#%s">%s</a>' % (k_, inline(t)) for k_, t in toc)
    html = """<!DOCTYPE html>
<html lang="fr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>GRAND CASINO — Table de bluff : rapport B1 et B1 bis</title>
<style>%s</style></head>
<body>
<header class="titre"><div class="in"><button class="bouton" id="theme" type="button" aria-label="Basculer clair ou sombre">Clair / sombre</button>
<h1>GRAND CASINO — Table de bluff</h1>
<p><b>Rapport des simulations B1 et B1 bis</b> · 16 et 17/12/2026 · dossier indépendant du Mac, hors dépôt et hors Studio</p>
<p>Document autonome : aucune ressource externe, lisible hors ligne. Les graphiques sont calculés à partir des résultats bruts joints.</p>
</div></header>
<div class="cadre"><nav class="toc" aria-label="Sommaire">%s</nav>
<main>
%s
%s
%s
</main></div>
<script>%s</script>
</body></html>
""" % (CSS, nav, corps, annexe_b1, "\n".join(journaux), JS)
    html = re.sub(r"/Users/[^/\s<]+/", "~/", html)  # aucun chemin absolu ni nom de compte dans le rapport publie
    with io.open(os.path.join(RACINE, "Rapport-B1-bis.html"), "w", encoding="utf-8") as f:
        f.write(html)
    print("Rapport-B1-bis.html :", len(html), "caracteres ;", len(toc), "sections")


if __name__ == "__main__":
    main()
