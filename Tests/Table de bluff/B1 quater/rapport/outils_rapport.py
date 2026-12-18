# -*- coding: utf-8 -*-
"""B1 quater - Outils de mise en page du rapport (mini-Markdown -> HTML, jumeaux Markdown des graphiques).

Fonctions reprises sans changement du generateur du rapport B1 ter (rapport/construire_rapport.py de B1 ter) :
formats, specifications de graphiques, conversion du texte source. Aucun chiffre ici."""
import html
import re

# ------------------------------------------------------------------ formats
def fr(x, d=1):
    if x is None or x != x:
        return "—"
    return ("{:,.%df}" % d).format(x).replace(",", " ").replace(".", ",")


def ent(x):
    return fr(x, 0)



# ------------------------------------------------------------------ graphiques (specifications)
G = {}


def vue(nom, lignes=None, refs=None, **kw):
    v = {"nom": nom}
    if lignes is not None:
        v["lignes"] = lignes
    if refs:
        v["refs"] = refs
    v.update(kw)
    return v


def lig(nom, v, ic=None, info=None):
    r = {"nom": nom, "v": v}
    if ic:
        r["ic"] = ic
    if info:
        r["info"] = info
    return r


# ------------------------------------------------------------------ mini-Markdown -> HTML
ETIQ = {"mesure": "Mesuré en simulation", "hypothese": "Hypothèse de conception", "arbitrage": "Votre arbitrage", "attention": "Point d'attention",
        "simple": "En clair"}
ICONE = {"mesure": "✔", "hypothese": "◇", "arbitrage": "⚖", "attention": "▲", "simple": "❖"}


def en_ligne(t):
    t = html.escape(t, quote=False)
    t = re.sub(r"`([^`]+)`", r"<code>\1</code>", t)
    t = re.sub(r"\*\*([^*]+)\*\*", r"<strong>\1</strong>", t)
    t = re.sub(r"(?<![*\w])\*([^*\n]+)\*(?![*\w])", r"<em>\1</em>", t)
    return t


def md_vers_html(src):
    out, lignes, i, ouvert = [], src.split("\n"), 0, False
    while i < len(lignes):
        l = lignes[i]
        if not l.strip():
            i += 1
            continue
        m = re.match(r"^::g (\w+)::$", l.strip())
        if m:
            if m.group(1) not in G:
                raise SystemExit("Graphique inconnu : " + m.group(1))
            out.append('<figure class="g" data-g="%s"></figure>' % m.group(1))
            i += 1
            continue
        if l.strip() == "::tuiles::":
            i += 1
            out.append('<div class="tuiles">')
            while i < len(lignes) and lignes[i].startswith("- "):
                val, lib, ctx = (x.strip() for x in lignes[i][2:].split("|"))
                out.append('<div class="tuile"><div class="lib">%s</div><div class="val">%s</div><div class="ctx">%s</div></div>' % (en_ligne(lib), en_ligne(val), en_ligne(ctx)))
                i += 1
            out.append("</div>")
            continue
        m = re.match(r"^(#{2,4}) (.*?)(?: \{#([\w-]+)\})?$", l)
        if m:
            niveau = len(m.group(1))
            if niveau == 2:
                if ouvert:
                    out.append("</section>")
                out.append('<section id="%s">' % (m.group(3) or "s%d" % i))
                ouvert = True
            out.append("<h%d>%s</h%d>" % (niveau, en_ligne(m.group(2)), niveau))
            i += 1
            continue
        if l.startswith("```"):
            i += 1
            bloc = []
            while i < len(lignes) and not lignes[i].startswith("```"):
                bloc.append(lignes[i])
                i += 1
            i += 1
            out.append("<pre><code>%s</code></pre>" % html.escape("\n".join(bloc)))
            continue
        if l.startswith(">"):
            bloc = []
            while i < len(lignes) and lignes[i].startswith(">"):
                bloc.append(lignes[i][1:].strip())
                i += 1
            m = re.match(r"^\[!(\w+)\]\s*(.*)$", bloc[0])
            typ, titre = (m.group(1), m.group(2)) if m else ("simple", "")
            corps = bloc[1:] if m else bloc
            paras = [p.strip() for p in "\n".join(corps).split("\n\n") if p.strip()]
            out.append('<div class="encadre %s"><div class="etiq"><span aria-hidden="true">%s</span>%s%s</div>%s</div>' % (
                typ, ICONE.get(typ, ""), ETIQ.get(typ, typ), (" — " + en_ligne(titre)) if titre else "",
                "".join(bloc_listes(p) for p in paras)))
            continue
        if l.startswith("|"):
            bloc = []
            while i < len(lignes) and lignes[i].startswith("|"):
                bloc.append([c.strip() for c in lignes[i].strip().strip("|").split("|")])
                i += 1
            ent_, corps = bloc[0], [r for r in bloc[2:]]
            out.append('<div class="defile"><table><thead><tr>%s</tr></thead><tbody>%s</tbody></table></div>' % (
                "".join("<th>%s</th>" % en_ligne(c) for c in ent_),
                "".join("<tr>%s</tr>" % "".join("<td>%s</td>" % en_ligne(c) for c in r) for r in corps)))
            continue
        if re.match(r"^(- |\d+\. )", l):
            bloc = []
            while i < len(lignes) and (re.match(r"^(- |\d+\. )", lignes[i]) or (lignes[i].startswith("  ") and lignes[i].strip())):
                bloc.append(lignes[i])
                i += 1
            out.append(bloc_listes("\n".join(bloc)))
            continue
        bloc = []
        while i < len(lignes) and lignes[i].strip() and not re.match(r"^(#{2,4} |::|```|>|\||- |\d+\. )", lignes[i]):
            bloc.append(lignes[i].strip())
            i += 1
        cls = ' class="chapo"' if bloc and bloc[0].startswith("{chapo}") else ""
        txt = " ".join(bloc).replace("{chapo}", "").strip()
        out.append("<p%s>%s</p>" % (cls, en_ligne(txt)))
    if ouvert:
        out.append("</section>")
    return "\n".join(out)


def bloc_listes(texte):
    ls = texte.split("\n")
    if not re.match(r"^(- |\d+\. )", ls[0]):
        return "<p>%s</p>" % en_ligne(" ".join(x.strip() for x in ls))
    ordonnee = bool(re.match(r"^\d+\. ", ls[0]))
    items = []
    for l in ls:
        m = re.match(r"^(?:- |\d+\. )(.*)$", l)
        if m:
            items.append(m.group(1))
        else:
            items[-1] += " " + l.strip()
    return "<%s>%s</%s>" % ("ol" if ordonnee else "ul", "".join("<li>%s</li>" % en_ligne(x) for x in items), "ol" if ordonnee else "ul")


# ------------------------------------------------------------------ jumeaux Markdown des graphiques
def cell_md(c, col=None):
    if isinstance(c, dict):
        return {"bon": "✔ ", "alerte": "▲ ", "serieux": "◆ ", "critique": "✖ ", "neutre": "○ "}.get(c["s"], "") + c["t"]
    if isinstance(c, bool):
        return str(c)
    if isinstance(c, (int, float)):
        d = col.get("dec") if col and col.get("dec") is not None else (0 if float(c).is_integer() else 1)
        return fr(c, d)
    return "—" if c is None else str(c).replace("|", "/")


def table_md(colonnes, lignes):
    o = ["| " + " | ".join(c["nom"] or " " for c in colonnes) + " |", "|" + "|".join("---:" if c.get("n") else "---" for c in colonnes) + "|"]
    for r in lignes:
        o.append("| " + " | ".join(cell_md(c, colonnes[j]) for j, c in enumerate(r)) + " |")
    return "\n".join(o)


def spec_md(spec):
    o = ["**%s**" % spec["titre"], ""]
    if spec.get("sous_titre"):
        o += ["*%s*" % spec["sous_titre"], ""]
    d, u = spec.get("decimales", 1), spec.get("unite", "")
    for v in spec["vues"]:
        if len(spec["vues"]) > 1:
            o += ["*Vue : %s*" % v["nom"], ""]
        if spec["type"] == "table":
            o.append(table_md(v["colonnes"], v["lignes"]))
        elif spec["type"] == "matrice":
            cols = [{"nom": v.get("coin", "")}] + [{"nom": c, "n": 1, "dec": d} for c in v["colonnes"]]
            o.append(table_md(cols, [[l] + v["valeurs"][i] for i, l in enumerate(v["lignes"])]))
            if v.get("infos"):
                o += ["", "Légende : " + " ; ".join("%s = %s" % (k, x) for k, x in v["infos"].items()) + "."]
        elif spec["type"] == "lignes":
            cols = [{"nom": v.get("axe_x", "")}] + [{"nom": s["nom"] + (" (%s)" % u if u else ""), "n": 1, "dec": d} for s in spec["series"]]
            o.append(table_md(cols, [[x] + [v["valeurs"][s["cle"]][i] for s in spec["series"]] for i, x in enumerate(v["x"])]))
        else:
            avec_ic = any(l.get("ic") for l in v["lignes"])
            cols = [{"nom": spec.get("colonne_lignes", "")}] + [{"nom": s["nom"] + (" (%s)" % u if u else ""), "n": 1, "dec": d} for s in spec["series"]]
            if avec_ic:
                cols += [{"nom": "± " + s["nom"], "n": 1, "dec": d} for s in spec["series"]]
            rows = []
            for l in v["lignes"]:
                r = [l["nom"]] + [l["v"].get(s["cle"]) for s in spec["series"]]
                if avec_ic:
                    r += [(l.get("ic") or {}).get(s["cle"]) for s in spec["series"]]
                rows.append(r)
            o.append(table_md(cols, rows))
        if v.get("refs"):
            o += ["", "Repères : " + " ; ".join("%s = %s %s" % (r["nom"], fr(r["v"], d if r["v"] % 1 else 0), u) for r in v["refs"]) + "."]
        o.append("")
    return "\n".join(o)


def md_final(src):
    out = []
    lignes, i = src.split("\n"), 0
    while i < len(lignes):
        l = lignes[i]
        m = re.match(r"^::g (\w+)::$", l.strip())
        if m:
            out.append(spec_md(G[m.group(1)]))
        elif l.strip() == "::tuiles::":
            out += ["| Indicateur | Valeur | Lecture |", "|---|---|---|"]
            i += 1
            while i < len(lignes) and lignes[i].startswith("- "):
                val, lib, ctx = (x.strip() for x in lignes[i][2:].split("|"))
                out.append("| %s | **%s** | %s |" % (lib, val, ctx))
                i += 1
            continue
        elif re.match(r"^#{2,4} ", l):
            out.append(re.sub(r" \{#[\w-]+\}$", "", l))
        elif l.startswith("> [!"):
            m = re.match(r"^> \[!(\w+)\]\s*(.*)$", l)
            out.append("> **%s%s**" % (ETIQ.get(m.group(1), m.group(1)), (" — " + m.group(2)) if m.group(2) else ""))
            out.append(">")
        else:
            out.append(l.replace("{chapo}", "").lstrip() if l.startswith("{chapo}") else l)
        i += 1
    return "\n".join(out)


# ------------------------------------------------------------------ construction
def remplacer(src, V):
    manquants = sorted(set(k for k in re.findall(r"\[\[([\w]+)\]\]", src) if k not in V))
    if manquants:
        raise SystemExit("Reperes inconnus dans le texte source : " + ", ".join(manquants))
    return re.sub(r"\[\[([\w]+)\]\]", lambda m: V[m.group(1)], src)
