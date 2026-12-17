# -*- coding: utf-8 -*-
"""Graphiques SVG autonomes (aucune ressource externe) pour le rapport B1 / B1 bis.
Couleurs : palette de reference validee (dataviz) ; texte en encres de texte, jamais en couleur de serie."""
from html import escape

SERIES = ["var(--s1)", "var(--s2)", "var(--s3)", "var(--s4)", "var(--s5)", "var(--s6)", "var(--s7)", "var(--s8)"]


def _refs(ref, lab):
    if ref is None:
        return []
    if isinstance(ref, (list, tuple)):
        return list(ref)
    return [(ref, lab)]


def _f(x, d=1):
    s = ("%." + str(d) + "f") % x
    signe, s = ("-", s[1:]) if s.startswith("-") else ("", s)
    ent, _, dec = s.partition(".")
    if len(ent) > 3:  # separateur des milliers : espace
        ent = " ".join([ent[max(0, i - 3):i] for i in range(len(ent), 0, -3)][::-1])
    return signe + ent + ("," + dec if dec else "")


def _pas(etendue, max_graduations=8):
    for p in (0.1, 0.2, 0.25, 0.5, 1, 2, 5, 10, 20, 25, 50, 100, 200, 250, 500, 1000, 1500, 2000, 2500, 5000, 10000):
        if etendue / p <= max_graduations:
            return p
    return etendue / max_graduations


def _marge(libelles, mini=110):
    return max(mini, int(6.6 * max(len(l) for l in libelles)) + 18)


def legende(noms, couleurs=None):
    couleurs = couleurs or SERIES
    items = "".join('<span class="lg"><svg width="12" height="12" aria-hidden="true"><rect width="12" height="12" rx="3" fill="%s"/></svg>%s</span>' % (couleurs[i], escape(n)) for i, n in enumerate(noms))
    return '<div class="legende">%s</div>' % items


def points(titre, lignes, series, valeurs, xmin=0, xmax=100, ref=None, ref_lab="", unite=" %", largeur=720, sous_titre="", ic=None):
    """Graphique a points : une ligne par categorie, un point par serie (<= 3 series)."""
    h_ligne = 26
    marge_g, marge_d, marge_h, marge_b = _marge(lignes), 24, 30, 34
    H = marge_h + h_ligne * len(lignes) + marge_b
    W = largeur
    pw = W - marge_g - marge_d

    def X(x):
        return marge_g + (x - xmin) / (xmax - xmin) * pw
    s = ['<svg viewBox="0 0 %d %d" class="graph" role="img" aria-label="%s">' % (W, H, escape(titre))]
    for t in range(int(xmin), int(xmax) + 1, 10 if xmax - xmin > 40 else 5):
        s.append('<line x1="%.1f" y1="%d" x2="%.1f" y2="%d" class="grille"/>' % (X(t), marge_h - 8, X(t), H - marge_b + 4))
        s.append('<text x="%.1f" y="%d" class="axe" text-anchor="middle">%d</text>' % (X(t), H - marge_b + 20, t))
    for rv, rl in _refs(ref, ref_lab):
        s.append('<line x1="%.1f" y1="%d" x2="%.1f" y2="%d" class="ref"/>' % (X(rv), marge_h - 12, X(rv), H - marge_b + 4))
        s.append('<text x="%.1f" y="%d" class="axe" text-anchor="middle">%s</text>' % (X(rv), marge_h - 16, escape(rl)))
    for i, lab in enumerate(lignes):
        y = marge_h + h_ligne * i + h_ligne / 2
        s.append('<text x="%d" y="%.1f" class="lib" text-anchor="end" dominant-baseline="middle">%s</text>' % (marge_g - 10, y, escape(lab)))
        s.append('<line x1="%d" y1="%.1f" x2="%d" y2="%.1f" class="rail"/>' % (marge_g, y, W - marge_d, y))
        for j, ser in enumerate(series):
            x = valeurs[i][j]
            if x is None:
                continue
            tip = "%s — %s : %s%s" % (lab, ser, _f(x), unite)
            if ic and ic[i][j] is not None:
                tip += " (± %s)" % _f(ic[i][j])
            s.append('<g class="pt"><circle cx="%.1f" cy="%.1f" r="5.5" fill="%s" class="anneau"/><circle cx="%.1f" cy="%.1f" r="11" fill="transparent"><title>%s</title></circle></g>' % (
                X(x), y, SERIES[j], X(x), y, escape(tip)))
    s.append("</svg>")
    return '<figure><figcaption><b>%s</b>%s</figcaption>%s%s</figure>' % (escape(titre), ("<br><span class=\"sous\">%s</span>" % escape(sous_titre)) if sous_titre else "", legende(series), "".join(s))


def courbes(titre, xs, series, valeurs, ymin, ymax, xlab="", ylab="", ref=None, ref_lab="", unite=" %", largeur=720, hauteur=300, sous_titre="", pas_y=10):
    fin_lab = [escape(ser) + " " + _f(valeurs[j][-1], 0) for j, ser in enumerate(series)]
    finale_commune = len(series) > 1 and max(v[-1] for v in valeurs) - min(v[-1] for v in valeurs) <= 0.01 * max(abs(v[-1]) for v in valeurs)
    if finale_commune:
        fin_lab = ["toutes : " + _f(valeurs[0][-1], 0)]
    marge_g, marge_d, marge_h, marge_b = 56, max(120, int(6.4 * max(len(l) for l in fin_lab + [ref_lab or ""])) + 18), 20, 44
    W, H = largeur, hauteur
    pw, ph = W - marge_g - marge_d, H - marge_h - marge_b

    def X(i):
        return marge_g + (xs[i] - xs[0]) / (xs[-1] - xs[0]) * pw

    def Y(y):
        return marge_h + (1 - (y - ymin) / (ymax - ymin)) * ph
    s = ['<svg viewBox="0 0 %d %d" class="graph" role="img" aria-label="%s">' % (W, H, escape(titre))]
    y = ymin
    while y <= ymax + 1e-9:
        s.append('<line x1="%d" y1="%.1f" x2="%d" y2="%.1f" class="grille"/>' % (marge_g, Y(y), W - marge_d, Y(y)))
        s.append('<text x="%d" y="%.1f" class="axe" text-anchor="end" dominant-baseline="middle">%s</text>' % (marge_g - 8, Y(y), ("{:,}".format(int(y)).replace(",", " ")) if y == int(y) else _f(y)))
        y += pas_y
    for i, x in enumerate(xs):
        s.append('<text x="%.1f" y="%d" class="axe" text-anchor="middle">%s</text>' % (X(i), H - marge_b + 18, x))
    s.append('<text x="%.1f" y="%d" class="axe" text-anchor="middle">%s</text>' % (marge_g + pw / 2, H - 6, escape(xlab)))
    if ylab:
        s.append('<text x="12" y="%.1f" class="axe" transform="rotate(-90 12 %.1f)" text-anchor="middle">%s</text>' % (marge_h + ph / 2, marge_h + ph / 2, escape(ylab)))
    if ref is not None:
        s.append('<line x1="%d" y1="%.1f" x2="%d" y2="%.1f" class="ref"/>' % (marge_g, Y(ref), W - marge_d, Y(ref)))
        s.append('<text x="%d" y="%.1f" class="axe" dominant-baseline="middle">%s</text>' % (W - marge_d + 6, Y(ref), escape(ref_lab)))
    fins = []
    for j, ser in enumerate(series):
        pts = " ".join("%.1f,%.1f" % (X(i), Y(valeurs[j][i])) for i in range(len(xs)))
        s.append('<polyline points="%s" fill="none" stroke="%s" stroke-width="2" stroke-linejoin="round" stroke-linecap="round"/>' % (pts, SERIES[j]))
        for i in range(len(xs)):
            s.append('<g class="pt"><circle cx="%.1f" cy="%.1f" r="4" fill="%s" class="anneau"/><circle cx="%.1f" cy="%.1f" r="10" fill="transparent"><title>%s — %s : %s%s</title></circle></g>' % (
                X(i), Y(valeurs[j][i]), SERIES[j], X(i), Y(valeurs[j][i]), escape(ser), xs[i], _f(valeurs[j][i]), unite))
        fins.append([Y(valeurs[j][-1]), ser, valeurs[j][-1]])
    if finale_commune:
        fins = [[fins[0][0], "toutes :", fins[0][2]]]
    fins.sort()
    for k in range(1, len(fins)):
        if fins[k][0] - fins[k - 1][0] < 13:
            fins[k][0] = fins[k - 1][0] + 13
    for yv, ser, val in fins:
        s.append('<text x="%d" y="%.1f" class="lib" dominant-baseline="middle">%s %s</text>' % (W - marge_d + 8, yv, escape(ser), _f(val, 0)))
    s.append("</svg>")
    return '<figure><figcaption><b>%s</b>%s</figcaption>%s%s</figure>' % (escape(titre), ("<br><span class=\"sous\">%s</span>" % escape(sous_titre)) if sous_titre else "", legende(series), "".join(s))


def barres(titre, lignes, series, valeurs, xmax, unite=" %", largeur=720, sous_titre="", ref=None, ref_lab="", dec=1):
    """Barres horizontales groupees (<= 4 series), etiquette de valeur au bout."""
    nb = len(series)
    eb = 14 if nb > 1 else 18
    h_ligne = nb * (eb + 2) + 12
    marge_g, marge_d, marge_h, marge_b = _marge(lignes, 120), 64, 24, 28
    H = marge_h + h_ligne * len(lignes) + marge_b
    W = largeur
    pw = W - marge_g - marge_d

    def X(x):
        return marge_g + max(0.0, x) / xmax * pw
    s = ['<svg viewBox="0 0 %d %d" class="graph" role="img" aria-label="%s">' % (W, H, escape(titre))]
    pas = _pas(xmax)
    k = 0
    while k * pas <= xmax + 1e-9:
        t = k * pas
        s.append('<line x1="%.1f" y1="%d" x2="%.1f" y2="%d" class="grille"/>' % (X(t), marge_h - 6, X(t), H - marge_b))
        s.append('<text x="%.1f" y="%d" class="axe" text-anchor="middle">%s</text>' % (X(t), H - marge_b + 16, ("{:,}".format(int(t)).replace(",", " ")) if t == int(t) else _f(t, 2 if pas < 0.5 else 1)))
        k += 1
    for rv, rl in _refs(ref, ref_lab):
        s.append('<line x1="%.1f" y1="%d" x2="%.1f" y2="%d" class="ref"/>' % (X(rv), marge_h - 10, X(rv), H - marge_b))
        s.append('<text x="%.1f" y="%d" class="axe" text-anchor="middle">%s</text>' % (X(rv), marge_h - 12, escape(rl)))
    for i, lab in enumerate(lignes):
        y0 = marge_h + h_ligne * i + 6
        s.append('<text x="%d" y="%.1f" class="lib" text-anchor="end" dominant-baseline="middle">%s</text>' % (marge_g - 10, y0 + nb * (eb + 2) / 2 - 1, escape(lab)))
        for j, ser in enumerate(series):
            x = valeurs[i][j]
            if x is None:
                continue
            y = y0 + j * (eb + 2)
            w = max(1.0, X(x) - marge_g)
            r = min(4, w / 2)
            d = "M%.1f,%.1f h%.1f a%.1f,%.1f 0 0 1 %.1f,%.1f v%.1f a%.1f,%.1f 0 0 1 %.1f,%.1f h%.1f z" % (
                marge_g, y, w - r, r, r, r, r, eb - 2 * r, r, r, -r, r, -(w - r))
            s.append('<path d="%s" fill="%s"><title>%s — %s : %s%s</title></path>' % (d, SERIES[j], escape(lab), escape(ser), _f(x, dec), unite))
            s.append('<text x="%.1f" y="%.1f" class="val" dominant-baseline="middle">%s</text>' % (marge_g + w + 5, y + eb / 2, _f(x, dec)))
    s.append("</svg>")
    leg = legende(series) if nb > 1 else ""
    return '<figure><figcaption><b>%s</b>%s</figcaption>%s%s</figure>' % (escape(titre), ("<br><span class=\"sous\">%s</span>" % escape(sous_titre)) if sous_titre else "", leg, "".join(s))


def tableau(entetes, lignes, classe="", repli=None):
    h = "<tr>%s</tr>" % "".join("<th>%s</th>" % e for e in entetes)
    b = "".join("<tr>%s</tr>" % "".join("<td>%s</td>" % c for c in l) for l in lignes)
    t = '<div class="tab"><table class="%s"><thead>%s</thead><tbody>%s</tbody></table></div>' % (classe, h, b)
    if repli:
        return "<details><summary>%s</summary>%s</details>" % (escape(repli), t)
    return t
