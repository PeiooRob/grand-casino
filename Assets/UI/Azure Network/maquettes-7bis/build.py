"""Maquettes HTML de l'etape 7 bis d'Azure Network : ergonomie et comprehension (14/12/2026).

Source unique des maquettes (ne jamais retoucher les .html generes a la main).
Fond : vraie capture du plateau Normal (Studio, camera de jeu, 1215 x 764), prise le 14/12/2026.
Les positions des noeuds (N) ont ete relevees dans Studio pour cette camera (WorldToViewportPoint).
Direction artistique : GRAND CASINO / theme Saphir (bleu nuit, saphir, or champagne, verre holographique).
Pictogrammes : traces geometriques originaux ecrits ici (aucun pack d'icones, aucune image tierce, aucun emoji).
Ce sont des MAQUETTES : rien n'est programme ; les regles, les cartes et l'economie ne changent pas.

Lancer : python3 build.py            -> pages .html + index.html
         python3 build.py --rendus   -> en plus, images de controle dans rendus/ (Chrome sans fenetre)
"""
import os
import subprocess
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
FOND = "fond_plateau_normal.jpg"
L, H = 1215, 764
# pied des noeuds (h = 0,86 stud) et haut a 5 studs, en pixels de la capture
N = {"A1": [431, 143, 80], "B1": [528, 143, 80], "C1": [625, 143, 80], "D1": [722, 143, 80], "E1": [819, 143, 80],
     "A2": [415, 211, 149], "B2": [521, 211, 149], "C2": [627, 211, 149], "D2": [732, 211, 149], "E2": [838, 211, 149],
     "A3": [396, 293, 234], "B3": [512, 293, 234], "C3": [629, 293, 234], "D3": [745, 293, 234], "E3": [861, 293, 234],
     "A4": [372, 393, 340], "B4": [502, 393, 340], "C4": [631, 393, 340], "D4": [760, 393, 340], "E4": [890, 393, 340],
     "A5": [342, 518, 478], "B5": [488, 518, 478], "C5": [634, 518, 478], "D5": [780, 518, 478], "E5": [926, 518, 478]}
# carte de la capture : G6 en C2 ; phares B2 (2), B4 (1), E4 (1) ; relais E2 (3 ports), C4 (4 ports) ; faille B5 ; budget 14
# badges actuels (a recouvrir) : centre approximatif dans la capture
BADGES = {"C2": (630, 122), "B2": (522, 151), "E2": (862, 157), "C4": (633, 347), "B4": (498, 341), "E4": (941, 341)}
HAUT = {"G": 5.6, "P": 3.6, "R": 3.1}  # hauteur des tours (studs au-dessus du socle), d'apres Monde.luau


def haut(n, h):
    """ordonnee a l'ecran d'un point situe h studs au-dessus du pied du noeud n (interpolation lineaire)"""
    x, yb, yh = N[n]
    return yb - (yb - yh) * (h - 0.86) / (5 - 0.86)


# ================= pictogrammes (SVG, trait 1,6) =================
ICONES = {
    # source : coeur et six rayons qui sortent
    "generateur": '<circle cx="12" cy="12" r="3.4"/><path d="M12 2.5v3.2M12 18.3v3.2M3.8 7.2l2.8 1.6M17.4 15.2l2.8 1.6M3.8 16.8l2.8-1.6M17.4 8.8l2.8-1.6"/>',
    # destination : lanterne avec une fleche qui entre
    "phare": '<path d="M8 8h8v7a4 4 0 0 1-8 0z"/><path d="M9.5 8L12 4l2.5 4"/><path d="M12 10.5v4M10.2 12.8L12 14.6l1.8-1.8"/><path d="M9 21h6"/>',
    # jonction : losange traverse par les flux
    "relais": '<path d="M12 4l6 8-6 8-6-8z"/><path d="M2 12h4M18 12h4M12 1v3M12 20v3"/>',
    "instable": '<path d="M12 6l4 6-4 6-4-6z"/><ellipse cx="12" cy="12" rx="10" ry="4.2" transform="rotate(-20 12 12)"/>',
    "echangeur": '<path d="M12 2v20"/><path d="M2 12h7M15 12h7"/><path d="M9 9.5c1-2 5-2 6 0M9 14.5c1 2 5 2 6 0"/>',
    "faille": '<path d="M4 4l5 6-3 3 6 7M14 3l-2 6 5 3-3 8"/>',
    "simple": '<path d="M4 12h16"/>',
    "double": '<path d="M4 9h16M4 15h16"/>',
    "ok": '<path d="M5 12.5l4.5 4.5L19 7"/>',
    "manque": '<path d="M12 3l10 18H2z"/><path d="M12 10v5M12 18v.5"/>',
    "surplus": '<path d="M12 2l10 10-10 10L2 12z"/><path d="M12 7v6M12 16.5v.5"/>',
    "fleche": '<path d="M5 12h14M13 6l6 6-6 6"/>',
    "souris": '<rect x="6" y="3" width="12" height="18" rx="6"/><path d="M12 3v6"/>',
    "doigt": '<path d="M9 11V5a1.5 1.5 0 0 1 3 0v6M12 10V8.5a1.5 1.5 0 0 1 3 0V11M15 10.5a1.5 1.5 0 0 1 3 0V15a6 6 0 0 1-6 6h-1a6 6 0 0 1-5-2.7L4 15.5a1.5 1.5 0 0 1 2.4-1.8L9 16"/>',
    "oeil": '<path d="M2 12s3.6-6 10-6 10 6 10 6-3.6 6-10 6S2 12 2 12z"/><circle cx="12" cy="12" r="2.6"/>',
    "info": '<circle cx="12" cy="12" r="9"/><path d="M12 11v6M12 7.5v.5"/>',
    "materiel": '<path d="M3 15l6-6M8 20l12-12"/><circle cx="3.5" cy="14.5" r="1.4"/><circle cx="9" cy="9" r="1.4"/><circle cx="8.5" cy="19.5" r="1.4"/><circle cx="20" cy="8" r="1.4"/>',
}


def ico(nom, t=18, c="currentColor", ep=1.7):
    return (f'<svg class="ico" width="{t}" height="{t}" viewBox="0 0 24 24" fill="none" stroke="{c}" '
            f'stroke-width="{ep}" stroke-linecap="round" stroke-linejoin="round">{ICONES[nom]}</svg>')


CSS = """
:root{--nuit:rgba(7,13,32,.74);--nuit2:rgba(9,17,42,.9);--filet:rgba(200,166,108,.45);--or:#c8a66c;--orp:#e6cc94;
--saphir:#2f6ff0;--azur:#56b6ff;--azurp:#b5e2ff;--texte:#eef2fa;--doux:#9fb0cf;--alerte:#ff6f5e;--ambre:#f2b64b;--vert:#8fe3c9;}
*{box-sizing:border-box;margin:0;padding:0}
body{background:#03060d;font-family:"Montserrat","Segoe UI",sans-serif;color:var(--texte)}
.page{display:flex;width:1640px;height:764px}
.scene{position:relative;width:1215px;height:764px;overflow:hidden;background:url(FOND) no-repeat;flex:none}
.notes{width:425px;height:764px;padding:26px 26px;background:linear-gradient(180deg,#0a1230,#060a1a);border-left:1px solid var(--filet);overflow:hidden}
.notes h1{font-size:13px;letter-spacing:.3em;color:var(--orp);font-weight:600}
.notes h2{font-size:21px;font-weight:600;margin:8px 0 14px;line-height:1.25}
.notes ol{list-style:none;counter-reset:n}
.notes li{counter-increment:n;position:relative;padding-left:34px;margin-bottom:12px;font-size:13.2px;line-height:1.45;color:#d6deee}
.notes li::before{content:counter(n);position:absolute;left:0;top:0;width:22px;height:22px;border-radius:50%;border:1px solid var(--or);
 color:var(--orp);font-size:12px;display:flex;align-items:center;justify-content:center;font-weight:600}
.notes li b{color:#fff;font-weight:600}
.notes .pied{position:absolute;bottom:20px;font-size:11.5px;color:var(--doux);width:373px;line-height:1.4}
.abs{position:absolute}
.ico{display:block;flex:none}
.verre{background:var(--nuit);backdrop-filter:blur(12px);-webkit-backdrop-filter:blur(12px);border:1px solid var(--filet);
 box-shadow:0 10px 36px rgba(0,0,0,.45),inset 0 1px 0 rgba(255,255,255,.06)}
.voile{position:absolute;inset:0;background:rgba(2,5,14,.42)}
.num{position:absolute;width:24px;height:24px;border-radius:50%;background:#e6cc94;color:#1a1408;font-size:13px;font-weight:700;
 display:flex;align-items:center;justify-content:center;box-shadow:0 0 0 3px rgba(0,0,0,.55);transform:translate(-50%,-50%);z-index:50}
/* nouveaux badges : la forme dit le role, la couleur dit l'etat */
.bd{position:absolute;transform:translate(-50%,-50%);display:flex;align-items:center;gap:6px;height:34px;padding:0 11px 0 8px;
 font-weight:700;font-size:16px;white-space:nowrap;background:#0a1430;box-shadow:0 0 0 3px #0a1430,0 4px 14px rgba(0,0,0,.6)}
.bd small{font-size:11.5px;font-weight:600;opacity:.85}
.bd.g{color:#1a1408;background:linear-gradient(180deg,#f0dcaa,#c8a66c);box-shadow:0 0 0 3px #0a1430,0 0 18px rgba(230,204,148,.45);
 clip-path:polygon(9px 0,calc(100% - 9px) 0,100% 50%,calc(100% - 9px) 100%,9px 100%,0 50%);padding:0 16px 0 13px}
.bd.p{border-radius:17px;border:2px solid var(--azur);color:var(--azurp)}
.bd.p.ok{border-color:var(--vert);color:var(--vert)}
.bd.p.am{border-color:var(--ambre);color:var(--ambre)}
.bd.p.ro{border-color:var(--alerte);color:var(--alerte);box-shadow:0 0 0 3px #0a1430,0 0 16px rgba(255,111,94,.55)}
.bd.r{border-radius:6px;border:2px solid #6f8fe0;color:#c9d6ff;background:#0b1640}
.bd.r.am{border-color:var(--ambre);color:var(--ambre)}
.bd.r.ro{border-color:var(--alerte);color:var(--alerte)}
.ports{display:flex;gap:3px}.ports i{width:7px;height:7px;transform:rotate(45deg);border:1.5px solid currentColor}.ports i.f{background:currentColor}
.jauge{width:26px;height:26px;border-radius:50%;flex:none}
.fiche{width:300px;border-radius:16px;padding:14px 16px 13px;font-size:13.5px;line-height:1.45}
.fiche h3{font-size:12.5px;letter-spacing:.2em;color:var(--orp);font-weight:600;display:flex;align-items:center;gap:8px}
.fiche h3 em{margin-left:auto;font-style:normal;color:var(--doux);letter-spacing:.06em;font-weight:500}
.fiche p{margin-top:7px}
.fiche .d{color:var(--doux);font-size:12.5px}
.fiche .l{display:flex;justify-content:space-between;margin-top:5px;font-size:13px}
.fiche .l span:first-child{color:var(--doux)}
.fiche hr{border:0;border-top:1px solid rgba(200,166,108,.25);margin:9px 0}
.choix{display:flex;gap:8px;margin-top:9px}
.choix div{flex:1;border:1px solid var(--filet);border-radius:11px;padding:7px 9px;font-size:12.5px}
.choix div.on{background:rgba(86,182,255,.16);border-color:var(--azur)}
.choix b.t{display:flex;align-items:center;gap:6px;font-size:13px;margin-bottom:3px}.choix div{white-space:nowrap}
.ok{color:var(--vert)}.am{color:var(--ambre)}.ro{color:var(--alerte)}.az{color:var(--azurp)}.or{color:var(--orp)}
.tag{display:inline-flex;align-items:center;gap:5px;font-size:11.5px;padding:2px 8px;border-radius:9px;border:1px solid currentColor}
.legende{left:22px;top:128px;width:178px;border-radius:14px;padding:11px 12px;font-size:12px}
.legende .t{font-size:10.5px;letter-spacing:.22em;color:var(--orp);margin-bottom:8px}
.legende .r{display:flex;align-items:center;gap:8px;margin:6px 0;color:#dfe6f4}
.legende .r small{display:block;color:var(--doux);font-size:10.5px}
.astuce{left:50%;top:632px;transform:translateX(-50%);min-width:470px;justify-content:center;font-size:13.5px;color:#dfe6f4;padding:8px 18px;border-radius:18px;display:flex;gap:9px;align-items:center;white-space:nowrap;background:#0a1430 !important}
.cache{position:absolute;background:#081127;border-radius:14px;filter:blur(2px)}
"""


def svg_couche(contenu):
    return f'<svg class="abs" style="left:0;top:0;overflow:visible" width="{L}" height="{H}" viewBox="0 0 {L} {H}">{contenu}</svg>'


DEFS = """<defs>
<filter id="lueur" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="4" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
<filter id="flou8"><feGaussianBlur stdDeviation="8"/></filter>
<marker id="chev" viewBox="0 0 10 10" refX="5" refY="5" markerWidth="7" markerHeight="7" orient="auto"><path d="M1 1l6 4-6 4" fill="none" stroke="#b5e2ff" stroke-width="1.8"/></marker>
</defs>"""


def silhouette(n, t, couleur, ep=2.4, larg=30, opac=1.0, socle=True, pointille=False):
    """contour lumineux de toute la tour (socle compris)"""
    x, yb, _ = N[n]
    yt = haut(n, HAUT[t] + 0.86) - 6
    rx = 58 if yb < 300 else 66
    ry = rx * 0.36
    d = "6 6" if pointille else "none"
    s = ""
    if socle:
        s += f'<ellipse cx="{x}" cy="{yb + 2}" rx="{rx}" ry="{ry:.0f}" fill="none" stroke="{couleur}" stroke-width="{ep}" opacity="{opac}" stroke-dasharray="{d}" filter="url(#lueur)"/>'
    s += (f'<rect x="{x - larg / 2}" y="{yt}" width="{larg}" height="{yb - yt - ry * 0.4:.0f}" rx="{larg / 2}" fill="none" stroke="{couleur}" '
          f'stroke-width="{ep}" opacity="{opac}" stroke-dasharray="{d}" filter="url(#lueur)"/>')
    return s


def jauge(v, tot, coul):
    a = 360 * min(v, tot) / tot if tot else 0
    return (f'<span class="jauge" style="background:conic-gradient({coul} 0 {a}deg,rgba(255,255,255,.14) {a}deg 360deg);'
            f'-webkit-mask:radial-gradient(circle,transparent 7px,#000 8px);mask:radial-gradient(circle,transparent 7px,#000 8px)"></span>')


def badge_g(n, dispo, total):
    x, y = BADGES[n]
    return f'<div class="bd g" style="left:{x + 4}px;top:{y}px">{ico("generateur", 17, "#1a1408", 2)}{dispo}<small>/ {total}</small></div>'


def badge_p(n, recu, dem, etat=""):
    x, y = BADGES[n]
    coul = {"": "#56b6ff", "ok": "#8fe3c9", "am": "#f2b64b", "ro": "#ff6f5e"}[etat]
    sym = {"": "", "ok": ico("ok", 14, coul, 2.4), "am": ico("manque", 14, coul, 2), "ro": ico("surplus", 14, coul, 2)}[etat]
    return (f'<div class="bd p {etat}" style="left:{x + 8}px;top:{y}px">{ico("phare", 17, coul, 1.8)}{jauge(recu, dem, coul)}'
            f'{recu}<small>/ {dem}</small>{sym}</div>')


def badge_r(n, utilises, ports, etat="", texte=""):
    x, y = BADGES[n]
    pts = "".join(f'<i class="{"f" if k < utilises else ""}"></i>' for k in range(ports))
    t = f'<small style="margin-left:2px">{texte}</small>' if texte else ""
    return f'<div class="bd r {etat}" style="left:{x}px;top:{y}px">{ico("relais", 16, "currentColor", 1.8)}<span class="ports">{pts}</span>{t}</div>'


def conduit(a, b, double=False, couleur="#56b6ff", fantome=False, val=None, opac=1):
    xa, ya, _ = N[a]
    xb, yb, _ = N[b]
    ya -= 4; yb -= 4
    dash = "10 8" if fantome else "none"
    s = ""
    if double:
        dx, dy = (0, 4) if ya == yb else (4, 0)
        for k in (-1, 1):
            s += f'<line x1="{xa + dx * k}" y1="{ya + dy * k}" x2="{xb + dx * k}" y2="{yb + dy * k}" stroke="{couleur}" stroke-width="3.2" stroke-dasharray="{dash}" opacity="{opac}" filter="url(#lueur)"/>'
    else:
        s += f'<line x1="{xa}" y1="{ya}" x2="{xb}" y2="{yb}" stroke="{couleur}" stroke-width="3.6" stroke-dasharray="{dash}" opacity="{opac}" filter="url(#lueur)"/>'
    # chevrons du sens
    for f in (0.38, 0.62):
        x, y = xa + (xb - xa) * f, ya + (yb - ya) * f
        x2, y2 = xa + (xb - xa) * (f + 0.01), ya + (yb - ya) * (f + 0.01)
        s += f'<line x1="{x}" y1="{y}" x2="{x2}" y2="{y2}" stroke="transparent" marker-end="url(#chev)"/>'
    if val is not None:
        x, y = (xa + xb) / 2, (ya + yb) / 2
        s += (f'<g><rect x="{x - 15}" y="{y - 12}" width="30" height="22" rx="11" fill="#0a1430" stroke="{couleur}" stroke-width="1.5"/>'
              f'<text x="{x}" y="{y + 4}" text-anchor="middle" font-size="13" font-weight="700" fill="{couleur}" font-family="Montserrat,Segoe UI">{val}</text></g>')
    return s


def cacher_badges(noms):
    return "".join(f'<div class="cache" style="left:{BADGES[n][0] - 26}px;top:{BADGES[n][1] - 19}px;width:{100 if n in ("B2", "B4", "E4") else 60}px;height:38px"></div>' for n in noms)


def num(x, y, k):
    return f'<div class="num" style="left:{x}px;top:{y}px">{k}</div>'


def legende():
    return f"""<div class="abs verre legende"><div class="t">LE RÉSEAU</div>
<div class="r">{ico("generateur", 20, "#e6cc94")}<div><b>Générateur</b><small>produit l'énergie</small></div></div>
<div class="r">{ico("relais", 20, "#c9d6ff")}<div><b>Relais</b><small>reçoit et redistribue</small></div></div>
<div class="r">{ico("phare", 20, "#56b6ff")}<div><b>Phare</b><small>doit recevoir sa demande</small></div></div></div>"""


TOUS = ["C2", "B2", "E2", "C4", "B4", "E4"]


def badges_neutres(sauf=()):
    s = ""
    if "C2" not in sauf: s += badge_g("C2", 6, 6)
    if "B2" not in sauf: s += badge_p("B2", 0, 2)
    if "E2" not in sauf: s += badge_r("E2", 0, 3)
    if "C4" not in sauf: s += badge_r("C4", 0, 4)
    if "B4" not in sauf: s += badge_p("B4", 0, 1)
    if "E4" not in sauf: s += badge_p("E4", 0, 1)
    return s


def page(titre, sur_titre, scene, notes, pied=""):
    return f"""<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8"><title>{titre}</title><style>{CSS.replace("FOND", FOND)}</style></head>
<body><div class="page"><div class="scene">{scene}</div>
<div class="notes" style="position:relative"><h1>{sur_titre}</h1><h2>{titre}</h2><ol>{"".join(f"<li>{n}</li>" for n in notes)}</ol>
<div class="pied">{pied or "Maquette de l'étape 7 bis, sur une vraie capture du plateau Normal. Rien n'est programmé ; règles, cartes, équilibrage, récompenses et progression inchangés."}</div></div></div></body></html>"""


# ================= 1. Selection =================
def p1():
    x, yb, _ = N["C2"]
    yt = haut("C2", HAUT["G"] + 0.86)
    s = DEFS
    s += silhouette("C2", "G", "#b5e2ff", ep=2, larg=34, opac=.9)   # survol
    s += silhouette("C4", "R", "#e6cc94", ep=3, larg=34)            # selection
    # faisceau de selection
    xs, ys, _ = N["C4"]
    s += f'<line x1="{xs}" y1="{ys - 4}" x2="{xs}" y2="{ys - 110}" stroke="#e6cc94" stroke-width="10" opacity=".22" filter="url(#flou8)"/>'
    # zone cliquable (tolerance) en pointille
    s += f'<rect x="{x - 40}" y="{yt - 14}" width="80" height="{yb - yt + 36}" rx="40" fill="rgba(181,226,255,.06)" stroke="#b5e2ff" stroke-width="1.2" stroke-dasharray="5 5"/>'
    # curseur sur le cristal
    cx, cy = x + 6, yt + 12
    s += f'<path d="M{cx} {cy} l0 22 l6 -6 l5 10 l4 -2 l-5 -10 l8 0 z" fill="#fff" stroke="#000" stroke-width="1.2"/>'
    corps = svg_couche(s) + cacher_badges(TOUS) + badges_neutres()
    corps += f'<div class="abs verre fiche" style="left:30px;top:150px;width:270px">' \
             f'<h3>{ico("generateur", 16, "#e6cc94")}GÉNÉRATEUR <em>C2</em></h3>' \
             f'<p>Produit l\'énergie du réseau. Il en envoie, n\'en reçoit jamais.</p>' \
             f'<div class="l"><span>Production</span><b class="or">6</b></div><div class="l"><span>Encore disponible</span><b>6</b></div>' \
             f'<p class="d">Cliquez pour le choisir, puis une destination alignée.</p></div>'
    corps += f'<div class="abs verre astuce">{ico("info", 16, "#b5e2ff")}Relais C4 choisi : touchez une destination alignée en surbrillance.</div>'
    corps += num(x - 52, yt - 6, 1) + num(x + 52, yb + 18, 2) + num(xs - 70, ys - 70, 3) + num(30, 150, 4)
    notes = [
        "<b>Cause mesurée du décalage</b> : le clic utilise la position de l'interface (sans la barre Roblox de 58 px) avec un rayon qui attend la position de l'écran entier. En Studio, viser le pied d'une tour ne sélectionnait <b>rien</b>, et viser la case <b>devant</b> sélectionnait la tour. D'où l'impression de devoir cliquer à côté.",
        "<b>Deuxième cause</b> : le clic est projeté sur le sol. Seul le bas de la tour (jusqu'à environ 2 studs) répond ; le haut et le cristal ne répondent pas, et peuvent viser la tour située <b>derrière</b>.",
        "<b>Correction proposée</b> : toute la tour, du socle au cristal, devient une zone cliquable invisible (rayon réel sur la tour, pas sur le sol), avec une tolérance de quelques pixels. En cas de doute entre deux tours, la plus proche du curseur et la plus en avant l'emporte.",
        "<b>Survol</b> : contour azur léger de toute la tour + petite fiche. <b>Sélection</b> : contour or, anneau au sol et faisceau, avec un petit son. Le pointillé n'apparaît pas en jeu : il montre ici la zone cliquable.",
        "Le même calcul sert au <b>survol</b>, au <b>clic</b> et au <b>toucher</b> (le téléphone avait le même décalage). Un test automatique passera désormais par la vraie position de la souris : nos tests précédents envoyaient directement les bonnes coordonnées, ce qui cachait le défaut.",
    ]
    return page("Sélection fiable de toute la tour", "1 · SÉLECTION", corps, notes)


# ================= 2. Identite des tours =================
def p2():
    s = DEFS
    s += silhouette("B2", "P", "#b5e2ff", ep=2, larg=30, opac=.9)
    corps = svg_couche(s) + cacher_badges(TOUS) + badges_neutres() + legende()
    corps += f'<div class="abs verre fiche" style="left:24px;top:300px">' \
             f'<h3>{ico("phare", 16, "#56b6ff")}PHARE <em>B2</em></h3>' \
             f'<p><b>Destination.</b> Il doit recevoir <b>exactement 2</b> unités d\'énergie, ni plus ni moins.</p>' \
             f'<hr><div class="l"><span>Demande</span><b class="az">2</b></div><div class="l"><span>Reçoit actuellement</span><b>0</b></div>' \
             f'<p class="d">Reliez-le à un générateur ou à un relais aligné.</p></div>'
    # vignettes des trois badges
    corps += f"""<div class="abs verre" style="left:300px;top:470px;width:560px;border-radius:16px;padding:14px 16px;font-size:12.5px">
<div style="font-size:10.5px;letter-spacing:.22em;color:var(--orp);margin-bottom:12px">LA FORME DIT LE RÔLE · LA COULEUR DIT L'ÉTAT</div>
<div style="display:flex;gap:16px;align-items:flex-start">
<div style="flex:1;position:relative;height:84px"><div class="bd g" style="left:62px;top:18px">{ico("generateur", 17, "#1a1408", 2)}4<small>/ 6</small></div>
<p style="position:absolute;top:44px;line-height:1.35">Hexagone or : <b>produit</b>.<br><span class="az">4 encore disponibles sur 6</span></p></div>
<div style="flex:1;position:relative;height:84px"><div class="bd r" style="left:56px;top:18px">{ico("relais", 16, "#c9d6ff", 1.8)}<span class="ports"><i class="f"></i><i class="f"></i><i></i></span></div>
<p style="position:absolute;top:44px;line-height:1.35">Losange saphir : <b>transporte</b>.<br><span class="az">ports utilisés : 2 sur 3</span></p></div>
<div style="flex:1;position:relative;height:84px"><div class="bd p" style="left:66px;top:18px">{ico("phare", 17, "#56b6ff", 1.8)}{jauge(1, 2, "#56b6ff")}1<small>/ 2</small></div>
<p style="position:absolute;top:44px;line-height:1.35">Rond azur : <b>reçoit</b>.<br><span class="az">anneau : 1 reçu sur 2</span></p></div>
</div></div>"""
    corps += num(110, 118, 1) + num(498, 112, 2) + num(24, 300, 3) + num(300, 470, 4)
    notes = [
        "<b>Légende permanente et discrète</b> (repliable) : qui produit, qui transporte, qui reçoit. Elle se masque d'une touche, et disparaît par défaut à partir d'Expert.",
        "<b>Nouveaux badges</b> : chaque type a sa forme et son pictogramme originaux. Le chiffre devient une <b>information lisible</b> : « 6 / 6 » disponibles pour un générateur, des ports remplis pour un relais (le chiffre « 3 » ou « 4 » des relais prêtait à confusion avec une demande), « 0 / 2 » avec un anneau pour un phare.",
        "<b>Fiche courte</b> au survol (PC), au toucher long (téléphone) ou avec Y (manette) : rôle en une phrase, puis les chiffres utiles. Elle ne cache jamais la tour choisie.",
        "<b>Informations dynamiques</b> : le générateur décompte ce qu'il lui reste, le relais allume un port par conduit, l'anneau du phare se remplit. L'icône ↓ actuelle, peu claire, disparaît.",
        "Les tours 3D ne changent pas de forme (direction artistique validée) : on renforce seulement leur <b>lumière propre</b> (cœur or pour le générateur, azur pour le phare, saphir pour le relais).",
    ]
    return page("Comprendre chaque élément d'un coup d'œil", "2 · IDENTITÉ DES ÉLÉMENTS", corps, notes)


# ================= 3. Connexions =================
def p3():
    s = DEFS
    s += silhouette("C2", "G", "#e6cc94", ep=3, larg=34)
    for n, t in (("B2", "P"), ("E2", "R"), ("C4", "R")):
        s += silhouette(n, t, "#56b6ff", ep=2.2, larg=30, opac=.95, pointille=(n != "C4"))
    # elements non compatibles assombris
    for n in ("B4", "E4"):
        x, yb, _ = N[n]
        s += f'<ellipse cx="{x}" cy="{yb - 20}" rx="70" ry="60" fill="rgba(2,5,14,.55)"/>'
    s += conduit("C2", "C4", double=False, fantome=True, couleur="#b5e2ff", val=1)
    corps = svg_couche(s) + cacher_badges(TOUS)
    corps += badge_g("C2", 6, 6) + badge_p("B2", 0, 2) + badge_r("E2", 0, 3) + badge_r("C4", 0, 4)
    corps += f'<div style="opacity:.35">{badge_p("B4", 0, 1)}{badge_p("E4", 0, 1)}</div>'
    corps += f"""<div class="abs verre fiche" style="left:24px;top:236px;width:340px">
<h3>{ico("fleche", 15, "#e6cc94")}CONDUIT C2 → C4 <em>2 cases</em></h3>
<div class="choix"><div class="on"><b class="t">{ico("simple", 16, "#b5e2ff", 2.2)}Simple</b>porte <b>1</b> · coût <b>2</b></div>
<div><b class="t">{ico("double", 16, "#b5e2ff", 2.2)}Double</b>porte <b>2</b> · coût <b>4</b></div></div>
<hr><div style="font-size:11px;letter-spacing:.18em;color:var(--orp)">APRÈS LA POSE</div>
<div class="l"><span>Générateur C2</span><b>6 → <span class="az">5</span> disponibles</b></div>
<div class="l"><span>Relais C4</span><b>reçoit <span class="az">1</span>, à redistribuer</b></div>
<div class="l"><span>Matériel</span><b>14 → <span class="az">12</span></b></div>
<p class="d" style="margin-top:8px">Clic : poser en simple · Clic droit ou D : choisir double</p></div>"""
    corps += f'<div class="abs verre astuce">{ico("info", 16, "#b5e2ff")}3 destinations possibles depuis C2. Survolez-en une pour voir le conduit.</div>'
    corps += num(560, 105, 1) + num(600, 300, 2) + num(24, 236, 3) + num(24, 430, 4) + num(470, 375, 5)
    notes = [
        "<b>Destinations compatibles</b> : dès qu'un élément est choisi, seules les tours alignées et joignables s'allument (contour azur qui respire). Les autres s'assombrissent.",
        "<b>Aperçu dynamique</b> : la destination survolée (ou visée au curseur manette) montre le conduit fantôme, son sens (chevrons) et ce qu'il transportera.",
        "<b>Simple ou double expliqué en chiffres réels</b> : capacité (1 ou 2) et coût exact pour cette longueur (cases × capacité), avant de poser.",
        "<b>Conséquences avant confirmation</b> : ce qu'il restera au générateur, ce que recevra la destination, le matériel restant. On affiche des faits, jamais le « bon » choix.",
        "Les éléments impossibles restent visibles mais <b>assombris</b> ; au survol, une phrase dit pourquoi (« pas aligné », « faille sur le chemin », « ports pleins »).",
    ]
    return page("Relier en sachant ce qui va se passer", "3 · CONNEXIONS", corps, notes)


# ================= 4. Erreurs =================
def p4():
    s = DEFS
    s += conduit("C2", "B2", double=True, couleur="#8fe3c9", val=2)
    s += conduit("C2", "E2", double=True, couleur="#56b6ff", val=2)
    s += conduit("E2", "E4", double=True, couleur="#ff6f5e", val=2)
    s += conduit("C2", "C4", double=False, couleur="#56b6ff", val=1)
    # halo d'alerte
    for n, c in (("E4", "#ff6f5e"), ("C4", "#f2b64b"), ("B4", "#f2b64b")):
        x, yb, _ = N[n]
        s += f'<ellipse cx="{x}" cy="{yb + 2}" rx="66" ry="24" fill="none" stroke="{c}" stroke-width="2.6" filter="url(#lueur)"/>'
    corps = svg_couche(s) + cacher_badges(TOUS)
    corps += badge_g("C2", 1, 6) + badge_p("B2", 2, 2, "ok") + badge_r("E2", 2, 3) + badge_r("C4", 1, 4, "am", "1 à envoyer")
    corps += badge_p("B4", 0, 1, "am") + badge_p("E4", 2, 1, "ro")
    corps += f"""<div class="abs verre fiche" style="left:960px;top:400px;width:236px;padding:12px 14px">
<h3>{ico("surplus", 15, "#ff6f5e", 2)}<span class="ro">TROP D'ÉNERGIE</span></h3>
<p>Phare E4 reçoit <b class="ro">2</b> pour une demande de <b>1</b>.</p><p class="d">Un conduit double porte toujours 2.</p></div>"""
    corps += f"""<div class="abs verre" style="left:22px;top:128px;width:250px;border-radius:14px;padding:12px 14px;font-size:12.5px">
<div style="font-size:10.5px;letter-spacing:.22em;color:var(--orp);margin-bottom:8px">ÉTAT DU RÉSEAU · 3 POINTS</div>
<div style="display:flex;gap:8px;align-items:center;margin:6px 0" class="ro">{ico("surplus", 15, "#ff6f5e", 2)}<span>Phare E4 : 2 / 1, trop</span></div>
<div style="display:flex;gap:8px;align-items:center;margin:6px 0" class="am">{ico("manque", 15, "#f2b64b", 2)}<span>Phare B4 : 0 / 1, manque 1</span></div>
<div style="display:flex;gap:8px;align-items:center;margin:6px 0" class="am">{ico("manque", 15, "#f2b64b", 2)}<span>Relais C4 : reçoit 1, n'envoie rien</span></div>
<div style="display:flex;gap:8px;align-items:center;margin:6px 0" class="ok">{ico("ok", 15, "#8fe3c9", 2.4)}<span>Phare B2 : 2 / 2</span></div>
<div style="margin-top:9px;padding-top:8px;border-top:1px solid rgba(200,166,108,.25);color:var(--doux)">Énergie : 6 produite · 5 envoyée · 4 attendue</div></div>"""
    corps += num(22, 128, 1) + num(940, 330, 2) + num(600, 330, 3) + num(960, 400, 4) + num(560, 175, 5)
    notes = [
        "<b>État du réseau en direct</b> (Normal et Avancé), en phrases simples. Toucher une ligne recentre la vue sur l'élément. C'est la version « toujours visible » du diagnostic actuel.",
        "<b>Rouge avec losange</b> = trop d'énergie (surcharge). <b>Ambre avec triangle</b> = il en manque. <b>Vert avec coche</b> = satisfait. Toujours un symbole en plus de la couleur (daltonisme) : code déjà validé en D-56.",
        "Le <b>relais</b> indique ce qu'il doit encore redistribuer (« 1 à envoyer ») : c'est souvent là que les joueurs se perdent.",
        "Au survol d'un élément en erreur, une <b>phrase cause</b> courte (« un conduit double porte toujours 2 ») : elle explique la règle sans dire quel conduit poser.",
        "<b>Bilan d'énergie</b> d'une ligne : produite, envoyée, attendue. On voit d'un coup d'œil s'il en manque ou s'il y en a trop.",
    ]
    return page("Voir et comprendre les erreurs", "4 · SURCHARGES ET MANQUES", corps, notes)


# ================= 5. Assistance progressive =================
def p5():
    lignes = [
        ("Destinations compatibles en surbrillance", "●", "●", "●", "○ à la demande"),
        ("Aperçu du conduit et de son coût", "●", "●", "●", "●"),
        ("Conséquences avant la pose", "● complètes", "● complètes", "◐ matériel seul", "○"),
        ("Badges dynamiques (disponible, ports, anneau)", "●", "●", "●", "●"),
        ("État du réseau en direct", "● phrases", "● phrases", "◐ symboles", "○ diagnostic F"),
        ("Phrase cause sur une erreur", "●", "●", "○", "○"),
        ("Légende des rôles", "● ouverte", "◐ repliée", "○", "○"),
        ("Bilan d'énergie (produite / attendue)", "●", "●", "●", "○"),
        ("Rappel après 60 s sans action", "● douce", "○", "○", "○"),
    ]
    tr = "".join(f'<tr><td>{a}</td><td>{b}</td><td>{c}</td><td>{d}</td><td>{e}</td></tr>' for a, b, c, d, e in lignes)
    corps = f"""<div class="voile" style="background:rgba(2,5,14,.78)"></div>
<div class="abs verre" style="left:60px;top:60px;width:1095px;border-radius:20px;padding:26px 30px">
<div style="font-size:12px;letter-spacing:.26em;color:var(--orp)">ASSISTANCE VISUELLE PAR DIFFICULTÉ</div>
<p style="font-size:14px;color:var(--doux);margin:8px 0 18px">Les aides montrent des <b style="color:#fff">faits</b> (ce qui est relié, ce qui manque), jamais la solution. Elles se réduisent avec la difficulté.</p>
<table style="width:100%;border-collapse:collapse;font-size:14px">
<thead><tr style="color:var(--orp);font-size:12.5px;letter-spacing:.14em;text-align:left"><th style="padding:8px 6px">AIDE</th><th>NORMAL</th><th>AVANCÉ</th><th>EXPERT</th><th>HYPER</th></tr></thead>
<tbody>{tr}</tbody></table>
<p style="font-size:12.5px;color:var(--doux);margin-top:16px">● active · ◐ réduite · ○ absente. Le diagnostic complet reste accessible partout (touche F, bouton Diagnostic). Option du joueur « Aides visuelles : automatiques / toujours / réduites », sans effet sur le score ni les étoiles.</p></div>
<style>td{{padding:9px 6px;border-top:1px solid rgba(200,166,108,.18)}} td:not(:first-child){{color:var(--azurp)}}</style>"""
    notes = [
        "<b>Normal</b> : tout est montré pour apprendre la logique (qui produit, transporte, reçoit), y compris une phrase douce après 60 s sans action (« Le phare B4 attend encore 1 »).",
        "<b>Avancé</b> : mêmes aides, légende repliée, plus de rappel.",
        "<b>Expert</b> : les conséquences se limitent au matériel ; l'état du réseau devient une série de symboles sans phrases.",
        "<b>Hyper</b> : seuls l'aperçu, les badges et le diagnostic à la demande restent ; la surbrillance des destinations s'obtient en maintenant une touche.",
        "<b>Rien n'indique quel conduit poser</b> : aucune aide ne résout la carte. Les réglages restent dans la configuration d'Azure Network (aucun autre jeu touché), pour un ajustement après vos essais.",
    ]
    return page("Assistance progressive, sans donner la solution", "5 · ASSISTANCE", corps, notes)


# ================= 6. Telephone et manette =================
def p6():
    k = 390 / H
    w = L * k
    corps = f"""<div class="voile" style="background:rgba(2,5,14,.86)"></div>
<div class="abs" style="left:40px;top:60px;width:860px;height:406px;border-radius:44px;background:#000;box-shadow:0 0 0 3px #222,0 20px 60px rgba(0,0,0,.7);padding:8px">
<div style="position:relative;width:844px;height:390px;border-radius:36px;overflow:hidden;background:url({FOND}) center/{w:.0f}px 390px no-repeat,#05091a">
<svg class="abs" style="left:{(844 - w) / 2:.0f}px;top:0" width="{w:.0f}" height="390" viewBox="0 0 {L} {H}">{DEFS}{silhouette("C2", "G", "#e6cc94", ep=4, larg=40)}
{silhouette("C4", "R", "#56b6ff", ep=3.4, larg=36)}{conduit("C2", "C4", fantome=True, couleur="#b5e2ff", val=1)}</svg>
<div class="abs verre" style="left:520px;top:150px;width:300px;border-radius:16px;padding:10px 12px;font-size:12px">
<div style="display:flex;justify-content:space-between;color:var(--orp);font-size:10.5px;letter-spacing:.16em">C2 → C4 · 2 CASES<span style="color:var(--doux)">matériel 14 → 12</span></div>
<div class="choix" style="margin-top:7px"><div class="on" style="padding:9px"><b class="t">{ico("simple", 15, "#b5e2ff", 2.2)}Simple</b>porte 1 · coût 2</div>
<div style="padding:9px"><b class="t">{ico("double", 15, "#b5e2ff", 2.2)}Double</b>porte 2 · coût 4</div></div>
<div style="margin-top:8px;height:40px;border-radius:20px;background:linear-gradient(180deg,#ecd6a4,#c8a66c);color:#1a1408;font-weight:700;display:flex;align-items:center;justify-content:center;letter-spacing:.1em">POSER</div></div>
</div></div>
<div class="abs verre" style="left:930px;top:60px;width:255px;border-radius:18px;padding:16px;font-size:13px;line-height:1.5">
<div style="font-size:10.5px;letter-spacing:.22em;color:var(--orp);margin-bottom:10px">MANETTE</div>
<div style="display:grid;grid-template-columns:34px 1fr;gap:8px 8px;align-items:center">
<span class="tag az" style="justify-content:center">A</span><span>choisir · poser</span>
<span class="tag az" style="justify-content:center">B</span><span>annuler le choix</span>
<span class="tag az" style="justify-content:center">X</span><span>simple ↔ double</span>
<span class="tag az" style="justify-content:center">Y</span><span>fiche de l'élément</span>
<span class="tag az" style="justify-content:center">LB RB</span><span>destination compatible précédente / suivante</span>
<span class="tag az" style="justify-content:center">◀▶</span><span>curseur aimanté d'une tour à l'autre</span></div>
<p style="color:var(--doux);font-size:12px;margin-top:10px">Le curseur ne s'arrête jamais sur une case vide : il saute de tour en tour.</p></div>
<div class="abs verre" style="left:40px;top:500px;width:1145px;border-radius:18px;padding:14px 18px;font-size:13px;display:flex;gap:26px">
<div style="flex:1"><b class="or">Téléphone</b><br>Toucher = choisir ; les destinations compatibles s'allument ; toucher la destination ouvre la carte de pose (Simple / Double / Poser) : <b>aucune pose sans confirmation</b>, donc aucune erreur de doigt.</div>
<div style="flex:1"><b class="or">Zones tactiles</b><br>Toute la tour + 12 px de tolérance, au moins 44 points ; en cas de doute entre deux tours voisines, rien n'est posé et les deux s'allument pour choisir.</div>
<div style="flex:1"><b class="or">Toucher long</b><br>Ouvre la fiche de l'élément (rôle et chiffres), à la place du survol de la souris.</div></div>
{num(560, 140, 1)}{num(930, 60, 2)}{num(40, 500, 3)}"""
    notes = [
        "<b>Carte de pose compacte</b> sur téléphone : le choix simple ou double et son coût réel tiennent sur une ligne, avec un bouton POSER de 40 points. Elle se place du côté opposé à la tour choisie.",
        "<b>Manette</b> : le curseur saute d'une tour à l'autre, et LB / RB parcourent seulement les destinations compatibles. Plus besoin de viser.",
        "<b>Doigt imprécis</b> : en cas de doute entre deux tours, on demande au lieu de deviner. Aucune pose n'est faite sans confirmation sur téléphone.",
        "Ces commandes complètent celles de l'étape 7 (déjà branchées sur le système d'actions de Roblox), sans les remplacer.",
    ]
    return page("Téléphone et manette", "6 · APPAREILS", corps, notes)


# ================= 7. Idees supplementaires : vue energie =================
def p7():
    s = DEFS
    s += f'<rect x="0" y="0" width="{L}" height="{H}" fill="rgba(2,6,18,.62)"/>'
    s += conduit("C2", "B2", double=True, couleur="#8fe3c9", val=2)
    s += conduit("C2", "C4", double=False, couleur="#56b6ff", val=1)
    corps = svg_couche(s) + cacher_badges(TOUS)
    corps += badge_g("C2", 3, 6) + badge_p("B2", 2, 2, "ok") + badge_r("E2", 0, 3) + badge_r("C4", 1, 4, "am", "1 à envoyer")
    corps += badge_p("B4", 0, 1, "am") + badge_p("E4", 0, 1, "am")
    corps += f"""<div class="abs verre" style="left:50%;top:92px;transform:translateX(-50%);border-radius:22px;padding:9px 20px;display:flex;gap:18px;align-items:center;font-size:13.5px;white-space:nowrap">
{ico("oeil", 18, "#b5e2ff")}<b>VUE ÉNERGIE</b><span style="color:var(--doux)">maintenir Tab · bouton œil sur téléphone</span>
<span style="width:1px;height:20px;background:var(--filet)"></span>
<span>Produite <b class="or">6</b></span><span>Attendue <b class="az">4</b></span><span>Encore à livrer <b class="am">2</b></span></div>"""
    corps += num(390, 92, 1) + num(560, 175, 2)
    notes = [
        "<b>Vue énergie</b> (idée nouvelle) : en maintenant une touche, le décor s'assombrit et il ne reste que les nombres, les conduits et leurs flux. Le plateau reste sobre le reste du temps.",
        "<b>Bilan global</b> : produite, attendue, encore à livrer. Il indique si l'objectif est atteignable et ce qu'il reste à faire, sans dire comment.",
        "<b>Autres pistes à étudier</b> : relier en <b>glissant</b> d'une tour à l'autre (souris et doigt), en plus du clic ; un son propre à chaque type de tour au survol ; numéroter les rangées et colonnes sur les fiches pour retrouver un élément cité par le diagnostic.",
        "<b>Première partie</b> en Normal : afficher la légende ouverte et une seule phrase guidée, en attendant le vrai tutoriel de l'étape 8 (qui reste soumis à votre accord).",
    ]
    return page("Idées supplémentaires", "7 · PISTES NOUVELLES", corps, notes)


PAGES = [("1-selection.html", p1), ("2-identite.html", p2), ("3-connexions.html", p3), ("4-erreurs.html", p4),
         ("5-assistance.html", p5), ("6-telephone-manette.html", p6), ("7-vue-energie.html", p7)]

if __name__ == "__main__":
    liens = []
    for f, fn in PAGES:
        with open(os.path.join(ICI, f), "w", encoding="utf-8") as h:
            h.write(fn())
        liens.append(f'<li><a href="{f}">{f}</a></li>')
    with open(os.path.join(ICI, "index.html"), "w", encoding="utf-8") as h:
        h.write('<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8"><title>Azure Network · étape 7 bis</title></head>'
                '<body style="background:#060a1a;color:#eee;font-family:Segoe UI;padding:30px"><h1>Azure Network · étape 7 bis (maquettes)</h1><ul>'
                + "".join(liens) + "</ul></body></html>")
    if "--rendus" in sys.argv:
        chrome = r"C:\Program Files\Google\Chrome\Application\chrome.exe"
        os.makedirs(os.path.join(ICI, "rendus"), exist_ok=True)
        for f, _ in PAGES:
            sortie = os.path.join(ICI, "rendus", f[:-5] + ".png")
            subprocess.run([chrome, "--headless=new", "--disable-gpu", "--hide-scrollbars", f"--screenshot={sortie}",
                            "--window-size=1640,764", "--force-device-scale-factor=1", "file:///" + os.path.join(ICI, f).replace("\\", "/")],
                           check=False, capture_output=True, timeout=60)
            print(sortie, os.path.exists(sortie))
