# -*- coding: utf-8 -*-
"""Assemble le dossier commun B2 + B3 de la table de bluff en pages hors ligne, puis le ZIP.

Usage : python -I -B -X utf8 construire_dossier_b2_b3.py <dossier_de_travail> <chemin_du_zip>

- lit, sans rien modifier, les notes Obsidian du dépôt et les maquettes de B2 ;
- réutilise le convertisseur Markdown de B0 (../B0/construire_dossier_b0.py), importé sans l'exécuter ;
- écrit les pages dans <dossier_de_travail>/Grand-Casino-Bluff-B2-B3/ ;
- crée le ZIP, l'extrait dans un dossier vide et contrôle : liens relatifs, écrans cités, ressources en ligne,
  données personnelles, identité des fichiers extraits.
Aucune ressource en ligne ; aucun fichier du dépôt n'est modifié ; rien ne touche Roblox Studio.
"""
import hashlib
import html
import importlib.util
import json
import os
import re
import shutil
import sys
import tempfile
import zipfile

sys.dont_write_bytecode = True  # ne rien écrire dans le dossier B0 (aucun __pycache__)

ICI = os.path.dirname(os.path.abspath(__file__))
DEPOT = os.path.abspath(os.path.join(ICI, "..", "..", ".."))
GD = os.path.join(DEPOT, "Documentations", "Game Design")
B23 = os.path.join(GD, "Table de bluff B2-B3")
MAQ = os.path.join(DEPOT, "Assets", "UI", "Table de bluff", "maquettes-B2")
DECISIONS = os.path.join(DEPOT, "Documentations", "Décisions validées", "Décisions validées.md")
NOM = "Grand-Casino-Bluff-B2-B3"

_spec = importlib.util.spec_from_file_location("convertisseur_b0", os.path.join(ICI, "..", "B0", "construire_dossier_b0.py"))
conv = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(conv)

# (note Obsidian, fichier, page, résumé pour l'accueil, groupe)
PAGES = [
    ("Table de bluff - B2 et B3 (dossier commun)", os.path.join(GD, "Table de bluff - B2 et B3 (dossier commun).md"),
     "00-dossier-commun.html", "Statut, contenu, points d'attention, ce qui est testé ou non", "S"),
    ("B2-01 Règles consolidées et cas particuliers", None, "b2-01-regles.html",
     "La règle pour le joueur, la règle de référence, les dix règles de clôture", "B2"),
    ("B2-02 Interfaces et maquettes", None, "b2-02-interfaces.html",
     "Les 32 écrans, téléphone, tablette, manette, réalisation dans Roblox", "B2"),
    ("B2-03 Direction artistique et propositions visuelles", None, "b2-03-direction-artistique.html",
     "Victoria, deuxième maître de jeu, table, cartes, salon", "B2"),
    ("B2-04 Signalétique et guidage", None, "b2-04-signaletique.html",
     "Totem, lutrin, parcours guidé, repères sur place", "B2"),
    ("B2-05 Lexique et noms publics", None, "b2-05-lexique-noms.html",
     "Lexique validé et six propositions de noms", "B2"),
    ("B2-06 Pré-examen de conformité Roblox", None, "b2-06-conformite.html",
     "Sources officielles, risques, mesures prises", "B2"),
    ("B2-07 Après le plafond (proposition Q-25)", None, "b2-07-apres-plafond.html",
     "XP, missions, compagnons, séries, bonus : proposition non validée", "B2"),
    ("B2-08 Différences avec le simulateur et tests ciblés", None, "b2-08-simulateur-tests.html",
     "Écarts volontaires et plan de tests de B4", "B2"),
    ("B3-01 Architecture du moteur TablesCroupier", None, "b3-01-architecture.html",
     "Modules, serveur et client, interface des règles", "B3"),
    ("B3-02 Confidentialité, réseau et protections", None, "b3-02-confidentialite.html",
     "Qui voit quoi, protocole, abus, doubles versements, stockages", "B3"),
    ("B3-03 Déconnexions, erreurs et restauration", None, "b3-03-deconnexions.html",
     "Déconnexions, pannes, retour en arrière", "B3"),
    ("B3-04 Contrat entre le décor et le moteur", None, "b3-04-contrat-decor.html",
     "Noms et repères qu'une table doit porter", "B3"),
    ("B3-05 Performances, modules et exports", None, "b3-05-performances.html",
     "Budget pour 60 à 80 joueurs, organisation, exports", "B3"),
    ("B3-06 Autorisations nécessaires", None, "b3-06-autorisations.html",
     "Liste précise, étape par étape", "D"),
    ("B2-B3 Décisions restantes", None, "b2-b3-decisions-restantes.html",
     "Tous les choix encore ouverts, regroupés, avec une recommandation", "D"),
]
PAGES = [(n, c or os.path.join(B23, n + ".md"), p, d, g) for n, c, p, d, g in PAGES]
PAGE_DECISIONS = "decisions-d116-d120.html"

STYLE_DOCS = """
.page a{color:var(--champ)}
a.wiki{color:var(--or);text-decoration:none;border-bottom:1px dotted var(--laiton)}
span.wiki{color:var(--champ);font-style:italic}
.page ul,.page ol{padding-left:1.4em}.page li{margin:.2em 0}
.page hr{border:0;border-top:1px solid var(--trait);margin:2em 0}
.callout.important{border-left-color:var(--or)}
.callout ul{margin:.2em 0}
.suite{display:flex;justify-content:space-between;gap:14px;margin-top:3em;font-size:13px}
.suite a{color:var(--laiton);text-decoration:none}.suite a:hover{color:var(--champ2)}
.bandeau{background:#1d1408;border:1px solid #7a5a2a;color:#ffd9a0;border-radius:3px;padding:10px 14px;margin:1em 0}
.page code a{color:inherit}
@media (max-width:640px){.page{padding:22px 16px 56px}.page th,.page td{min-width:8.5em}.page th:first-child,.page td:first-child{min-width:0}}
"""


def entete(racine, ici=""):
    def lien(cle, href, texte):
        classe = ' class="ici"' if cle == ici else ""
        return f'<a href="{href}"{classe}>{texte}</a>'
    return ('<div class="entete"><span class="marque">Grand Casino · Table de bluff · B2 et B3</span>'
            + lien("accueil", f"{racine}/index.html", "Accueil du dossier")
            + lien("maquettes", f"{racine}/maquettes/index.html", "Maquettes")
            + lien("dossier", f"{racine}/documents/00-dossier-commun.html", "Dossier commun")
            + lien("decisions", f"{racine}/documents/b2-b3-decisions-restantes.html", "Décisions restantes")
            + lien("autorisations", f"{racine}/documents/b3-06-autorisations.html", "Autorisations") + "</div>")


def gabarit(titre, corps, racine="..", ici=""):
    return f"""<!doctype html>
<html lang="fr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>{html.escape(titre)} — Table de bluff, B2 et B3</title>
<link rel="stylesheet" href="{racine}/maquettes/gc.css">
<style>{STYLE_DOCS}</style>
</head>
<body>
{entete(racine, ici)}
<div class="page">
{corps}
</div>
</body>
</html>
"""


def lier_maquettes(h):
    """Un nom de page de maquette cité entre accents graves devient un lien vers cette page."""
    # « index.html » seul est ambigu (accueil des maquettes ou accueil de l'archive) : il n'est pas lié
    pages = {f for f in os.listdir(MAQ) if f.endswith(".html") and f != "index.html"}

    def remplacer(m):
        cible = html.unescape(m.group(1))
        fichier = cible.split("#")[0].split("/")[-1]
        if fichier not in pages or ("/" in cible and not cible.startswith("maquettes-B2/")):
            return m.group(0)
        ancre = ("#" + cible.split("#", 1)[1]) if "#" in cible else ""
        return f'<a href="../maquettes/{fichier}{html.escape(ancre)}">{m.group(0)}</a>'
    return re.sub(r"<code>([^<]+?\.html(?:#[^<]*)?)</code>", remplacer, h)


def page_decisions():
    """Lignes D-116 à D-120 de la note « Décisions validées », recopiées telles quelles."""
    lignes = [l for l in open(DECISIONS, encoding="utf-8").read().replace("\r\n", "\n").split("\n")
              if re.match(r"^\| D-1(1[6-9]|20) \|", l)]
    md = "| N° | Date | Décision | Source |\n|---|---|---|---|\n" + "\n".join(lignes)
    return ("<h1>Décisions D-116 à D-120</h1><div class=\"filet\"></div>"
            "<p class=\"chapo\">Décisions du propriétaire du 18/12/2026, recopiées de la note « Décisions validées » du dépôt. "
            "Les citations entre guillemets sont les siennes.</p>" + conv.md_vers_html(md)), len(lignes)


def accueil():
    def tuiles(groupe, inverse=False):
        pages = [x for x in PAGES if x[4] == groupe]
        return "".join(f'<a class="tuile" href="documents/{p}"><b>{html.escape(n)}</b><span>{html.escape(d)}</span></a>'
                       for n, _, p, d, g in (reversed(pages) if inverse else pages))
    corps = f"""<h1>Table de bluff — dossier B2 et B3</h1>
<div class="filet"></div>
<p class="chapo">Règles, maquettes, propositions visuelles et architecture de la future table de bluff de GRAND CASINO. Toutes les pages se consultent hors ligne.</p>
<div class="bandeau">Dossier de <b>conception</b> du 18/12/2026 : <b>rien n'est programmé</b>, rien n'est installé dans le jeu, rien n'a été acheté ni téléversé. Les dessins sont des intentions, pas des rendus de Roblox Studio. Les montants et les délais sont provisoires. Chaque proposition attend l'accord du propriétaire.</div>

<h2>Voir le jeu</h2>
<div class="grille">
  <a class="tuile" href="maquettes/maquette.html#ecran=partie-libre&app=pc"><b>Partie jouable</b><span>Une partie complète à quatre, avec les règles du jeu. Les adversaires sont simulés par la maquette : dans le jeu, aucun ordinateur ne joue dans les véritables parties.</span><em>démonstration</em></a>
  <a class="tuile" href="maquettes/maquette.html#ecran=decouverte&app=pc"><b>Les 32 écrans</b><span>De l'arrivée au salon jusqu'à la revanche, incidents et apprentissage compris.</span></a>
  <a class="tuile" href="maquettes/maquette.html#ecran=annonce&app=tel"><b>Sur téléphone</b><span>Cibles de 44 px, actions sous les pouces.</span></a>
  <a class="tuile" href="maquettes/maquette.html#ecran=decision&app=tab"><b>Sur tablette</b><span>Format 4:3, commandes tactiles.</span></a>
  <a class="tuile" href="maquettes/maquette.html#ecran=decision&app=man"><b>À la manette</b><span>Boutons, gâchettes et croix directionnelle.</span></a>
  <a class="tuile" href="maquettes/index.html"><b>Accueil des maquettes</b><span>Moments clés, plein écran, toutes les planches.</span></a>
</div>

<h2>Propositions visuelles</h2>
<div class="grille">
  <a class="tuile" href="maquettes/maitres-de-jeu.html"><b>Maîtres de jeu</b><span>Trois variantes de Victoria, trois personnages pour la deuxième table.</span><em>choix à faire</em></a>
  <a class="tuile" href="maquettes/table-cartes.html"><b>Table et cartes</b><span>Forme de la table, feutre, faces et dos des cartes.</span><em>choix à faire</em></a>
  <a class="tuile" href="maquettes/salon.html"><b>Le salon des cartes</b><span>Aujourd'hui et demain, plans à une et deux tables, niveaux de travaux.</span><em>choix à faire</em></a>
  <a class="tuile" href="maquettes/signaletique.html"><b>Signalétique et guidage</b><span>Les sept états du totem, le parcours, les repères.</span></a>
</div>

<h2>Décider</h2>
<div class="grille">{tuiles("D", inverse=True)}{tuiles("S")}
  <a class="tuile" href="documents/{PAGE_DECISIONS}"><b>Décisions D-116 à D-120</b><span>Ce que le propriétaire a décidé le 18/12/2026, mot pour mot.</span></a>
</div>

<h2>B2 — règles, interfaces, conformité</h2>
<div class="grille">{tuiles("B2")}</div>

<h2>B3 — architecture</h2>
<div class="grille">{tuiles("B3")}</div>

<div class="note"><b class="t">Comment lire ce dossier</b>
✅ validé par le propriétaire · ⏳ provisoire · 💡 proposition non validée · 🔒 autorisation séparée. Les liens en italique renvoient à des notes du coffre Obsidian qui ne sont pas dans cette archive.</div>"""
    return gabarit("Accueil", corps, racine=".", ici="accueil")


def construire(dest):
    racine = os.path.join(dest, NOM)
    if os.path.isdir(racine):
        shutil.rmtree(racine)
    os.makedirs(os.path.join(racine, "documents"))
    # 1) maquettes : copie, puis lien de retour vers l'accueil du dossier
    shutil.copytree(MAQ, os.path.join(racine, "maquettes"))
    for f in os.listdir(os.path.join(racine, "maquettes")):
        if not f.endswith(".html"):
            continue
        p = os.path.join(racine, "maquettes", f)
        t = open(p, encoding="utf-8").read()
        t = t.replace("<!--RACINE-->", '<a href="../index.html">Accueil du dossier</a>')
        t = t.replace('<a class="retour" href="index.html">← Accueil des maquettes</a>',
                      '<a class="retour" href="index.html">← Accueil des maquettes</a>'
                      '<a class="retour" href="../index.html">← Accueil du dossier</a>')
        open(p, "w", encoding="utf-8", newline="\n").write(t)
    # 2) documents : notes Obsidian converties
    conv.LIENS = {n: p for n, _, p, _, _ in PAGES}
    for i, (nom, chemin, page, _, _) in enumerate(PAGES):
        texte = open(chemin, encoding="utf-8").read()
        maj = re.search(r"^maj:\s*(.+)$", texte, re.M)
        statut = re.search(r"^statut:\s*(.+)$", texte, re.M)
        meta = (f'<p class="meta">Note du coffre : « {html.escape(nom)} » · mise à jour {maj.group(1) if maj else "?"}'
                f' · statut de la note : {statut.group(1) if statut else "?"}</p>')
        avant = f'<a href="{PAGES[i - 1][2]}">← {html.escape(PAGES[i - 1][0])}</a>' if i else "<span></span>"
        apres = f'<a href="{PAGES[i + 1][2]}">{html.escape(PAGES[i + 1][0])} →</a>' if i + 1 < len(PAGES) else "<span></span>"
        corps = meta + lier_maquettes(conv.md_vers_html(texte)) + f'<div class="suite">{avant}{apres}</div>'
        ici = {"00-dossier-commun.html": "dossier", "b2-b3-decisions-restantes.html": "decisions",
               "b3-06-autorisations.html": "autorisations"}.get(page, "")
        open(os.path.join(racine, "documents", page), "w", encoding="utf-8", newline="\n").write(gabarit(nom, corps, ici=ici))
    corps, nb = page_decisions()
    if nb != 5:
        raise SystemExit(f"Décisions D-116 à D-120 : {nb} lignes trouvées au lieu de 5")
    open(os.path.join(racine, "documents", PAGE_DECISIONS), "w", encoding="utf-8", newline="\n").write(gabarit("Décisions D-116 à D-120", corps))
    open(os.path.join(racine, "index.html"), "w", encoding="utf-8", newline="\n").write(accueil())
    open(os.path.join(racine, "LISEZ-MOI.txt"), "w", encoding="utf-8", newline="\r\n").write(
        "GRAND CASINO - Table de bluff - dossier commun B2 et B3 (18/12/2026)\n\n"
        "Ouvrir index.html dans un navigateur.\n"
        "Toutes les pages fonctionnent hors ligne (aucune ressource en ligne).\n\n"
        "maquettes/   ecrans interactifs (32 ecrans, ordinateur, telephone, tablette, manette) et planches de propositions\n"
        "documents/   notes de B2 et B3, converties depuis le depot\n\n"
        "Rien n'est programme dans le jeu : propositions a valider, montants et delais provisoires.\n"
        "Les dessins sont des intentions, pas des rendus de Roblox Studio.\n"
        "Dans la partie jouable, les adversaires sont simules par la page de demonstration.\n")
    return racine


def zipper(racine, zip_path):
    if os.path.exists(zip_path):
        os.remove(zip_path)
    base = os.path.dirname(racine)
    with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as z:
        for d, ds, fs in os.walk(racine):
            ds.sort()
            for f in sorted(fs):
                p = os.path.join(d, f)
                z.write(p, os.path.relpath(p, base).replace(os.sep, "/"))


def empreinte(p):
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for bloc in iter(lambda: f.read(1 << 16), b""):
            h.update(bloc)
    return h.hexdigest()


PERSONNEL = re.compile(r"[A-Za-z]:\\\\?Users|/Users/|/home/[a-z]|Documents[\\/]+GitHub|[\w.+-]+@[\w-]+\.[a-z]{2,}", re.I)


def verifier(zip_path, racine_source, interdits=()):
    """Extrait l'archive dans un dossier vide et contrôle son contenu."""
    tmp = tempfile.mkdtemp(prefix="verif_b2b3_")
    with zipfile.ZipFile(zip_path) as z:
        mauvais = z.testzip()
        noms = z.namelist()
        z.extractall(tmp)
    base = os.path.join(tmp, NOM)
    err, nb_liens, nb_pages, nb_ecrans = [], 0, 0, 0
    if mauvais:
        err.append(f"archive corrompue : {mauvais}")
    if not os.path.isfile(os.path.join(base, "index.html")):
        err.append("index.html absent à la racine")
    # écrans déclarés par les maquettes
    ecrans = set()
    for f in ("ecrans.js", "partie.js"):
        ecrans |= set(re.findall(r"ecran\('([^']+)'", open(os.path.join(base, "maquettes", f), encoding="utf-8").read()))
    for d, _, fs in os.walk(base):
        for f in fs:
            p = os.path.join(d, f)
            rel = os.path.relpath(p, tmp).replace(os.sep, "/")
            if not f.endswith((".html", ".js", ".css", ".txt")):
                continue
            t = open(p, encoding="utf-8").read()
            m = PERSONNEL.search(t)
            if m:
                err.append(f"{rel} : donnée personnelle ou chemin absolu possible ({m.group(0)})")
            for mot in interdits:
                if mot and mot.lower() in t.lower():
                    err.append(f"{rel} : mot interdit trouvé")
            if re.search(r'(?:src|href)=["\']https?://[^"\']+\.(?:css|js|woff2?|ttf|otf|png|jpe?g|gif|svg|webp)\b', t) \
                    or re.search(r"@import|url\(\s*['\"]?https?://", t):
                err.append(f"{rel} : ressource en ligne")
            if not f.endswith((".html", ".js")):
                continue
            if f.endswith(".html"):
                nb_pages += 1
            for mm in re.finditer(r'(?:href|src)=\\?["\']([^"\'\\]+)', t):
                u = mm.group(1)
                if u.startswith(("http://", "https://", "mailto:", "#", "data:", "javascript:")) or "${" in u or "+" in u:
                    continue
                if f.endswith(".js") and not re.search(r"\.(html|css|js|jpg|png|svg)([#?]|$)", u):
                    continue
                nb_liens += 1
                chemin = u.split("#")[0].split("?")[0]
                cible = os.path.normpath(os.path.join(d, chemin)) if chemin else p
                if not os.path.exists(cible):
                    err.append(f"{rel} -> {u}")
                    continue
                me = re.search(r"#ecran=([\w-]+)", u)
                if me:
                    nb_ecrans += 1
                    if me.group(1) not in ecrans:
                        err.append(f"{rel} -> écran inconnu « {me.group(1)} »")
    # identité avec le dossier fabriqué
    nb_identiques = 0
    for d, _, fs in os.walk(racine_source):
        for f in fs:
            src = os.path.join(d, f)
            dst = os.path.join(base, os.path.relpath(src, racine_source))
            if not os.path.isfile(dst) or empreinte(src) != empreinte(dst):
                err.append(f"fichier différent après extraction : {os.path.relpath(src, racine_source)}")
            else:
                nb_identiques += 1
    nb_extraits = sum(len(fs) for _, _, fs in os.walk(base))
    shutil.rmtree(tmp, ignore_errors=True)
    return dict(fichiers_archive=len(noms), fichiers_extraits=nb_extraits, identiques=nb_identiques, pages=nb_pages,
                liens_controles=nb_liens, liens_vers_un_ecran=nb_ecrans, ecrans_declares=len(ecrans), erreurs=err)


if __name__ == "__main__":
    travail, zip_path = sys.argv[1], sys.argv[2]
    interdits = [m for m in os.environ.get("B2B3_MOTS_INTERDITS", "").split(";") if m]
    racine = construire(travail)
    zipper(racine, zip_path)
    r = verifier(zip_path, racine, interdits)
    r["taille_zip"] = os.path.getsize(zip_path)
    print(json.dumps(r, ensure_ascii=False, indent=1))
    sys.exit(1 if r["erreurs"] else 0)
