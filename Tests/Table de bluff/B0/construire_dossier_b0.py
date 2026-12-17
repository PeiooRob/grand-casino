# -*- coding: utf-8 -*-
"""Assemble le dossier B0 de la table de bluff en pages HTML hors ligne, puis le ZIP.

Usage : python3 -I construire_dossier_b0.py <dossier_de_travail> <chemin_du_zip>
- lit les notes Obsidian du dépôt (lecture seule) et les résultats de simulation ;
- écrit les pages dans <dossier_de_travail>/Grand-Casino-Bluff-B0/ ;
- crée le ZIP, l'extrait dans un dossier temporaire et vérifie chaque lien relatif (href, src).
Aucune ressource en ligne ; aucun fichier du dépôt n'est modifié.
"""
import html
import json
import os
import re
import shutil
import sys
import tempfile
import zipfile

ICI = os.path.dirname(os.path.abspath(__file__))
DEPOT = os.path.abspath(os.path.join(ICI, "..", "..", ".."))
GD = os.path.join(DEPOT, "Documentations", "Game Design")
B0 = os.path.join(GD, "Table de bluff B0")
RES = os.path.join(ICI, "resultats")

# note Obsidian -> page HTML (noms ASCII dans le ZIP)
PAGES = [
    ("Table de bluff - B0 (dossier de conception)", os.path.join(GD, "Table de bluff - B0 (dossier de conception).md"), "00-dossier-b0.html"),
    ("B0-01 Audit technique", os.path.join(B0, "B0-01 Audit technique.md"), "01-audit-technique.html"),
    ("B0-02 Accès aux étages", os.path.join(B0, "B0-02 Accès aux étages.md"), "02-acces-etages.html"),
    ("B0-03 Implantation au 2e étage", os.path.join(B0, "B0-03 Implantation au 2e étage.md"), "03-implantation.html"),
    ("B0-04 Exemples de parties", os.path.join(B0, "B0-04 Exemples de parties.md"), "04-exemples.html"),
    ("B0-05 Équilibrage et profondeur", os.path.join(B0, "B0-05 Équilibrage et profondeur.md"), "05-equilibrage.html"),
    ("B0-06 Économie de la table", os.path.join(B0, "B0-06 Économie de la table.md"), "06-economie.html"),
    ("B0-07 Fréquentation et nombre de tables", os.path.join(B0, "B0-07 Fréquentation et nombre de tables.md"), "07-frequentation.html"),
    ("B0-08 Social et immersion", os.path.join(B0, "B0-08 Social et immersion.md"), "08-social-immersion.html"),
    ("B0-09 Sécurité et informations", os.path.join(B0, "B0-09 Sécurité et informations.md"), "09-securite-informations.html"),
    ("B0-10 Plan technique", os.path.join(B0, "B0-10 Plan technique.md"), "10-plan-technique.html"),
    ("B0-11 Découpage B0 à B7", os.path.join(B0, "B0-11 Découpage B0 à B7.md"), "11-decoupage-b0-b7.html"),
    ("B0-12 Décisions à prendre", os.path.join(B0, "B0-12 Décisions à prendre.md"), "12-decisions.html"),
    ("B0-13 Conformité Roblox", os.path.join(B0, "B0-13 Conformité Roblox.md"), "13-conformite-roblox.html"),
    ("Table de bluff - Audit préalable", os.path.join(GD, "Table de bluff - Audit préalable.md"), "14-audit-prealable.html"),
]
SIMS = [  # (titre, fichiers markdown générés par rapport_b0.py, page)
    ("Simulations — synthèse des variantes", ["synthese_variantes.md", "theorie.md"], "s1-synthese-variantes.html"),
    ("Simulations — profils par variante", ["profils_V0_dossier_32.md", "profils_V2b_deux_valeurs_departage.md", "profils_V2_valeur_imposee.md", "profils_V6_risque.md"], "s2-profils.html"),
    ("Simulations — duels à 2 joueurs (règles du dossier)", ["duels_V0.md"], "s3-duels.html"),
    ("Simulations — économie (15 min à 2 h, ententes)", ["economie.md"], "s4-economie.html"),
    ("Simulations — fréquentation (1 à 80 joueurs)", ["frequentation.md"], "s5-frequentation.html"),
    ("Simulations — parties d'exemple", ["exemples.md"], "s6-exemples.html"),
]
CAPTURES = os.path.join(ICI, "captures")
PLAN = os.path.join(ICI, "plan_etage2.svg")
MAQUETTES = os.path.join(DEPOT, "Assets", "UI", "Table de bluff", "maquettes-B0", "index.html")
LIENS = {nom: page for nom, _, page in PAGES}

CSS = """
:root{--noir:#0c0b0f;--noir2:#18161c;--laiton:#b89452;--or:#e2ba5c;--champ:#f2deb0;--blanc:#efe9df;--gris:#9a929e}
*{box-sizing:border-box}body{margin:0;background:#0b0a0d;color:var(--blanc);font:15.5px/1.6 "Josefin Sans","Gill Sans","Segoe UI",Helvetica,Arial,sans-serif}
header{background:linear-gradient(180deg,#17141b,#0e0c11);border-bottom:1px solid #2c2830;padding:14px 28px;display:flex;gap:18px;align-items:baseline;flex-wrap:wrap}
header a{color:var(--laiton);text-decoration:none;font-size:13px}header .marque{font-family:"Bodoni 72","Bodoni MT",Didot,Georgia,serif;color:var(--or);font-size:20px;letter-spacing:.05em}
main{max-width:1060px;margin:0 auto;padding:26px 28px 60px}
h1,h2,h3,h4{font-family:"Bodoni 72","Bodoni MT",Didot,Georgia,serif;font-weight:400;color:var(--or);line-height:1.25}
h1{font-size:34px;margin:.2em 0 .4em}h2{font-size:25px;margin:1.6em 0 .5em;border-bottom:1px solid #2c2830;padding-bottom:.2em}h3{font-size:20px;margin:1.3em 0 .4em}
a{color:var(--champ)}a.wiki{color:var(--or);text-decoration:none;border-bottom:1px dotted var(--laiton)}span.wiki{color:var(--champ);font-style:italic}
table{border-collapse:collapse;width:100%;margin:.8em 0 1.2em;font-size:14px;display:block;overflow-x:auto}
th,td{border:1px solid #2f2a34;padding:6px 9px;vertical-align:top;text-align:left}th{background:#1c1920;color:var(--champ);font-weight:600}tr:nth-child(even) td{background:#121015}
code{background:#211d25;color:var(--champ);padding:1px 5px;border-radius:4px;font-size:.9em}pre{background:#141217;border:1px solid #2c2830;border-radius:8px;padding:12px;overflow:auto}pre code{background:none;padding:0}
blockquote{margin:1em 0;padding:.6em 1em;border-left:3px solid var(--laiton);background:#141217;border-radius:0 8px 8px 0}
.callout{margin:1em 0;padding:.7em 1em;border:1px solid #3a3440;border-left:4px solid var(--or);background:#141217;border-radius:6px}
.callout .ct{font-weight:700;color:var(--champ);margin-bottom:.3em}.callout.caution,.callout.warning{border-left-color:#d98a3a}.callout.important{border-left-color:#e2ba5c}.callout.note{border-left-color:#5a8fd0}.callout.question{border-left-color:#9a6ad0}
img{max-width:100%;border-radius:8px;border:1px solid #2c2830}td img{max-width:340px}
ul,ol{padding-left:1.4em}li{margin:.2em 0}del{color:var(--gris)}hr{border:0;border-top:1px solid #2c2830;margin:2em 0}
.meta{color:var(--gris);font-size:13px;margin-bottom:1.2em}.grille{display:grid;grid-template-columns:repeat(auto-fill,minmax(280px,1fr));gap:12px;margin:1em 0}
.tuile{display:block;background:#141217;border:1px solid #2c2830;border-radius:10px;padding:12px 14px;text-decoration:none;color:var(--blanc)}.tuile:hover{border-color:var(--laiton)}.tuile b{color:var(--or);font-family:"Bodoni 72",Didot,Georgia,serif;font-weight:400;font-size:18px}.tuile span{display:block;color:var(--gris);font-size:13px;margin-top:2px}
.bandeau{background:#1d1408;border:1px solid #7a5a2a;color:#ffd9a0;border-radius:8px;padding:10px 14px;margin:1em 0}
"""


def gabarit(titre, corps, racine="..", meta=""):
    return f"""<!DOCTYPE html>
<html lang="fr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>{html.escape(titre)} — Table de bluff B0</title><style>{CSS}</style></head>
<body><header><span class="marque">GRAND CASINO · Table de bluff · B0</span><a href="{racine}/index.html">Accueil du dossier</a><a href="{racine}/maquettes/index.html">Maquettes interactives</a><a href="{racine}/docs/12-decisions.html">Décisions à prendre</a></header>
<main>{meta}{corps}</main></body></html>"""


def inline(t, depuis_docs=True):
    """Conversion des éléments en ligne ; le texte est échappé d'abord."""
    codes = []

    def garde_code(m):
        codes.append(m.group(1))
        return f"\x00{len(codes) - 1}\x00"
    t = re.sub(r"`([^`]+)`", garde_code, t)
    t = html.escape(t, quote=False)
    # images Obsidian ![[fichier]]
    t = re.sub(r"!\[\[([^\]|]+)\]\]", lambda m: f'<img src="../captures/{m.group(1).strip()}" alt="{m.group(1).strip()}">', t)
    # liens Obsidian [[note|alias]] ou [[note]]

    def wiki(m):
        cible, alias = m.group(1).strip(), (m.group(2) or "").strip()
        texte = alias or cible
        if cible in LIENS:
            return f'<a class="wiki" href="{LIENS[cible]}">{texte}</a>'
        return f'<span class="wiki" title="Note du coffre Obsidian (non incluse)">{texte}</span>'
    t = re.sub(r"\[\[([^\]|]+)(?:\|([^\]]+))?\]\]", wiki, t)
    # liens externes [texte](url)
    t = re.sub(r"\[([^\]]+)\]\((https?://[^)\s]+)\)", r'<a href="\2" rel="noopener">\1</a>', t)
    # adresses nues
    t = re.sub(r'(?<!["=>])(https?://[^\s<)]+)', r'<a href="\1" rel="noopener">\1</a>', t)
    t = re.sub(r"\*\*(.+?)\*\*", r"<b>\1</b>", t)
    t = re.sub(r"~~(.+?)~~", r"<del>\1</del>", t)
    t = re.sub(r"(?<![\w*])\*(?!\s)([^*]+?)\*(?![\w*])", r"<i>\1</i>", t)
    t = re.sub(r"\x00(\d+)\x00", lambda m: "<code>" + html.escape(codes[int(m.group(1))], quote=False) + "</code>", t)
    return t


def md_vers_html(texte):
    texte = texte.replace("\r\n", "\n")
    if texte.startswith("---\n"):
        fin = texte.find("\n---", 4)
        if fin > 0:
            texte = texte[fin + 4:]
    lignes = texte.split("\n")
    out, i = [], 0
    while i < len(lignes):
        l = lignes[i]
        s = l.strip()
        if not s:
            i += 1
            continue
        if s.startswith("```"):
            bloc = []
            i += 1
            while i < len(lignes) and not lignes[i].strip().startswith("```"):
                bloc.append(lignes[i])
                i += 1
            i += 1
            out.append("<pre><code>" + html.escape("\n".join(bloc), quote=False) + "</code></pre>")
            continue
        m = re.match(r"^(#{1,4})\s+(.*)$", s)
        if m:
            n = len(m.group(1))
            out.append(f"<h{n}>{inline(m.group(2))}</h{n}>")
            i += 1
            continue
        if s.startswith(">"):
            bloc = []
            while i < len(lignes) and lignes[i].strip().startswith(">"):
                bloc.append(re.sub(r"^\s*>\s?", "", lignes[i]))
                i += 1
            m = re.match(r"^\[!(\w+)\]\s*(.*)$", bloc[0].strip())
            if m:
                genre, titre = m.group(1).lower(), m.group(2)
                corps = md_vers_html("\n".join(bloc[1:]))
                out.append(f'<div class="callout {genre}"><div class="ct">{inline(titre)}</div>{corps}</div>')
            else:
                out.append("<blockquote>" + md_vers_html("\n".join(bloc)) + "</blockquote>")
            continue
        if s.startswith("|"):
            rangees = []
            while i < len(lignes) and lignes[i].strip().startswith("|"):
                rangees.append(lignes[i].strip())
                i += 1

            def cellules(r):
                r = r.strip().strip("|")
                parts, cur, dans_code = [], "", False
                for ch in r:
                    if ch == "`":
                        dans_code = not dans_code
                    if ch == "|" and not dans_code:
                        parts.append(cur)
                        cur = ""
                    else:
                        cur += ch
                parts.append(cur)
                return [p.strip() for p in parts]
            tete = cellules(rangees[0])
            corps = [cellules(r) for r in rangees[2:]] if len(rangees) > 1 and re.match(r"^\|?\s*:?-", rangees[1]) else [cellules(r) for r in rangees[1:]]
            h = "<table><thead><tr>" + "".join(f"<th>{inline(c)}</th>" for c in tete) + "</tr></thead><tbody>"
            for r in corps:
                h += "<tr>" + "".join(f"<td>{inline(c)}</td>" for c in r) + "</tr>"
            out.append(h + "</tbody></table>")
            continue
        if re.match(r"^\s*([-*]|\d+\.)\s+", l):
            bloc = []
            while i < len(lignes) and (re.match(r"^\s*([-*]|\d+\.)\s+", lignes[i]) or (lignes[i].startswith("  ") and lignes[i].strip())):
                bloc.append(lignes[i])
                i += 1
            out.append(liste(bloc))
            continue
        if re.match(r"^-{3,}$", s):
            out.append("<hr>")
            i += 1
            continue
        para = [s]
        i += 1
        while i < len(lignes) and lignes[i].strip() and not re.match(r"^(#|>|\||```|\s*([-*]|\d+\.)\s)", lignes[i].strip()):
            para.append(lignes[i].strip())
            i += 1
        out.append("<p>" + inline(" ".join(para)) + "</p>")
    return "\n".join(out)


def liste(bloc):
    """Listes imbriquées (indentation de 2 espaces ou plus)."""
    def niveau(l):
        return (len(l) - len(l.lstrip(" "))) // 2
    html_out, pile = [], []
    for l in bloc:
        m = re.match(r"^(\s*)([-*]|\d+\.)\s+(.*)$", l)
        if not m:
            html_out.append(" " + inline(l.strip()))
            continue
        n = niveau(l)
        balise = "ol" if m.group(2)[0].isdigit() else "ul"
        while len(pile) > n + 1:
            html_out.append(f"</li></{pile.pop()}>")
        if len(pile) < n + 1:
            while len(pile) < n + 1:
                html_out.append(f"<{balise}>")
                pile.append(balise)
        else:
            html_out.append("</li>")
        html_out.append("<li>" + inline(m.group(3)))
    while pile:
        html_out.append(f"</li></{pile.pop()}>")
    return "".join(html_out).replace("<ul></li>", "<ul>").replace("<ol></li>", "<ol>")


def accueil(base):
    tuiles_docs = "".join(f'<a class="tuile" href="docs/{p}"><b>{html.escape(n)}</b><span>{desc}</span></a>' for (n, _, p), desc in zip(PAGES, [
        "Synthèse, recommandations, statut", "Systèmes réutilisables, contraintes, contradictions avec le cahier des charges",
        "Audit complet de l'accès et plan détaillé (D-81)", "2e étage : relevé, captures, 5 emplacements comparés",
        "Parties complètes à 2, 3 et 4 joueurs", "9 profils, 10 variantes, hypothèse des 33 %, propositions",
        "15 min à 2 h, ententes, séries, maîtrise", "Serveurs de 1 à 80 joueurs, nombre de tables",
        "Croupier, spectateurs, caméra, sons — prévu ou nouvelle idée", "Qui voit quoi ; menaces et parades",
        "Moteur TablesCroupier, modules, réseau", "Lots A1 et B0 à B7 en détail", "Les 14 choix et 8 décisions nouvelles",
        "Règles officielles Roblox consultées, sources, risques", "Audit validé dans ses conclusions générales (D-81)"]))
    tuiles_sims = "".join(f'<a class="tuile" href="docs/{p}"><b>{html.escape(t)}</b><span>Tableaux générés par les scripts</span></a>' for t, _, p in SIMS)
    principal = md_vers_html(open(PAGES[0][1], encoding="utf-8").read())
    m = re.search(r"(<h2>2\. Principales recommandations</h2>.*?</table>)", principal, re.S)
    reco = m.group(1).replace('href="', 'href="docs/') if m else ""
    corps = f"""<h1>Table de bluff — dossier B0</h1>
<p class="meta">GRAND CASINO · lot B0 (D-81) · 16/12/2026 · pages hors ligne, aucune ressource en ligne</p>
<div class="bandeau">Dossier de conception : <b>rien n'est programmé</b>. Aucun script, objet, profil ni donnée réelle n'a été modifié. Les chiffres viennent de <b>simulations</b>, pas de parties réelles. Chaque recommandation attend l'accord du propriétaire, un choix à la fois.</div>
<h2>Maquettes interactives</h2>
<div class="grille"><a class="tuile" href="maquettes/index.html"><b>Les 20 situations de jeu</b><span>Ordinateur, téléphone, tablette · souris, tactile, manette · règles du dossier ou variante proposée</span></a></div>
{reco}
<h2>Documents</h2><div class="grille">{tuiles_docs}</div>
<h2>Résultats de simulation</h2><div class="grille">{tuiles_sims}<a class="tuile" href="simulations/LISEZMOI.html"><b>Scripts et données brutes</b><span>Python, JSON — pour refaire les calculs</span></a></div>
<h2>Captures du 2e étage</h2><div class="grille">{''.join(f'<a class="tuile" href="captures/{c}"><b>{c[3:-4].replace("_", " ")}</b><span>{c}</span></a>' for c in sorted(os.listdir(CAPTURES)) if c.endswith('.jpg'))}<a class="tuile" href="captures/plan_etage2.svg"><b>Plan schématique</b><span>plan_etage2.svg</span></a></div>"""
    return gabarit("Accueil", corps, racine=".")


def construire(dest):
    racine = os.path.join(dest, "Grand-Casino-Bluff-B0")
    if os.path.isdir(racine):
        shutil.rmtree(racine)
    for d in ("docs", "maquettes", "captures", "simulations/resultats"):
        os.makedirs(os.path.join(racine, d), exist_ok=True)
    for nom, chemin, page in PAGES:
        texte = open(chemin, encoding="utf-8").read()
        maj = re.search(r"^maj:\s*(.+)$", texte, re.M)
        meta = f'<p class="meta">Note du coffre : « {html.escape(nom)} » · mise à jour {maj.group(1) if maj else "?"}</p>'
        open(os.path.join(racine, "docs", page), "w", encoding="utf-8").write(gabarit(nom, md_vers_html(texte), meta=meta))
    for titre, fichiers, page in SIMS:
        corps = f"<h1>{html.escape(titre)}</h1><div class=\"bandeau\">Résultats de <b>simulations</b> (profils programmés, durées modélisées) — pas des parties réelles.</div>"
        for f in fichiers:
            corps += f"<h2>{html.escape(f[:-3].replace('_', ' '))}</h2>" + md_vers_html(open(os.path.join(RES, f), encoding="utf-8").read())
        open(os.path.join(racine, "docs", page), "w", encoding="utf-8").write(gabarit(titre, corps))
    shutil.copy(MAQUETTES, os.path.join(racine, "maquettes", "index.html"))
    for c in os.listdir(CAPTURES):
        shutil.copy(os.path.join(CAPTURES, c), os.path.join(racine, "captures", c))
    shutil.copy(PLAN, os.path.join(racine, "captures", "plan_etage2.svg"))
    for f in ("simulation_bluff.py", "simulation_economie.py", "rapport_b0.py", "construire_dossier_b0.py"):
        shutil.copy(os.path.join(ICI, f), os.path.join(racine, "simulations", f))
    for f in os.listdir(RES):
        if f.endswith((".json", ".md")):
            shutil.copy(os.path.join(RES, f), os.path.join(racine, "simulations", "resultats", f))
    lis = """<h1>Scripts et données des simulations</h1>
<p>Les scripts Python ont produit tous les chiffres du dossier. Ils n'utilisent que la bibliothèque standard.</p>
<ul><li><a href="simulation_bluff.py">simulation_bluff.py</a> — règles, profils, variantes, campagnes (6 000 parties par cas, graine fixe)</li>
<li><a href="simulation_economie.py">simulation_economie.py</a> — sessions de 15 min à 2 h avec le rendement de l'Économie V2, ententes, fréquentation</li>
<li><a href="rapport_b0.py">rapport_b0.py</a> — tableaux Markdown à partir des résultats</li>
<li><a href="construire_dossier_b0.py">construire_dossier_b0.py</a> — fabrication de ce dossier et vérification des liens</li>
<li><a href="resultats/equilibrage.json">resultats/equilibrage.json</a> et <a href="resultats/economie_frequentation.json">resultats/economie_frequentation.json</a> — données brutes</li></ul>
<p>Pour refaire les calculs : <code>python3 simulation_bluff.py</code>, <code>python3 simulation_economie.py</code>, puis <code>python3 rapport_b0.py</code>.</p>"""
    open(os.path.join(racine, "simulations", "LISEZMOI.html"), "w", encoding="utf-8").write(gabarit("Scripts et données", lis))
    open(os.path.join(racine, "index.html"), "w", encoding="utf-8").write(accueil(racine))
    open(os.path.join(racine, "LISEZMOI.txt"), "w", encoding="utf-8").write(
        "GRAND CASINO - Table de bluff - dossier B0 (16/12/2026)\r\n\r\nOuvrir index.html dans un navigateur.\r\n"
        "Toutes les pages fonctionnent hors ligne (aucune ressource en ligne).\r\n"
        "Rien n'est programme dans le jeu : propositions a valider, chiffres simules.\r\n")
    return racine


def zipper(racine, zip_path):
    if os.path.exists(zip_path):
        os.remove(zip_path)
    base = os.path.dirname(racine)
    with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as z:
        for d, _, fs in os.walk(racine):
            for f in sorted(fs):
                p = os.path.join(d, f)
                z.write(p, os.path.relpath(p, base).replace(os.sep, "/"))


def verifier(zip_path):
    tmp = tempfile.mkdtemp(prefix="verif_b0_")
    with zipfile.ZipFile(zip_path) as z:
        noms = z.namelist()
        z.extractall(tmp)
    erreurs, nb_liens, nb_pages = [], 0, 0
    for d, _, fs in os.walk(tmp):
        for f in fs:
            if not f.endswith(".html"):
                continue
            nb_pages += 1
            p = os.path.join(d, f)
            t = open(p, encoding="utf-8").read()
            for m in re.finditer(r'(?:href|src)="([^"]+)"', t):
                u = m.group(1)
                if u.startswith(("http://", "https://", "mailto:", "#", "data:", "javascript:")) or "${" in u:
                    continue
                nb_liens += 1
                cible = os.path.normpath(os.path.join(d, u.split("#")[0].split("?")[0]))
                if not os.path.exists(cible):
                    erreurs.append(f"{os.path.relpath(p, tmp)} -> {u}")
            if re.search(r'(?:href|src)="https?://[^"]+\.(?:css|js|woff2?|ttf|png|jpg|svg)"', t):
                erreurs.append(f"{os.path.relpath(p, tmp)} : ressource en ligne")
    shutil.rmtree(tmp, ignore_errors=True)
    return dict(fichiers=len(noms), pages=nb_pages, liens=nb_liens, erreurs=erreurs)


if __name__ == "__main__":
    travail, zip_path = sys.argv[1], sys.argv[2]
    racine = construire(travail)
    zipper(racine, zip_path)
    r = verifier(zip_path)
    print(json.dumps(r, ensure_ascii=False, indent=1))
    print("taille", os.path.getsize(zip_path))
