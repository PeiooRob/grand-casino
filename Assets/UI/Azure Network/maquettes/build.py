"""Maquettes HTML de l'interface d'Azure Network (etape 7b, 14/12/2026).

Source unique des maquettes (Skill roblox-ui-maker : ne jamais retoucher les .html generes a la main).
Fond : vraie capture de la table version 404, prise dans Studio avec la camera de jeu de l'etape 7a
(fond_table_v404.jpg, 1215 x 764). Les positions des noeuds (NOEUDS) ont ete relevees dans Studio pour cette camera.
Direction artistique : GRAND CASINO / theme Saphir (bleu nuit, saphir, or champagne, verre translucide).
Pictogrammes : traces geometriques simples ecrits ici (aucun pack d'icones, aucune image tierce, aucun emoji).

Lancer : python3 build.py            -> pages .html + index.html
         python3 build.py --rendus   -> en plus, images de controle dans rendus/ (Chrome sans fenetre)
"""
import os
import subprocess
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
FOND = "fond_table_v404.jpg"
FOND_L, FOND_H = 1215, 764
# positions a l'ecran (pixels de la capture) : releve dans Studio le 14/12/2026
NOEUDS = {"A1": [376, 160], "B1": [453, 160], "C1": [530, 160], "D1": [608, 160], "E1": [685, 160], "F1": [762, 160], "G1": [839, 160], "A2": [362, 216], "B2": [444, 216], "C2": [526, 216], "D2": [608, 216], "E2": [689, 216], "F2": [771, 216], "G2": [853, 216], "A3": [346, 279], "B3": [433, 279], "C3": [520, 279], "D3": [608, 279], "E3": [695, 279], "F3": [782, 279], "G3": [869, 279], "A4": [328, 351], "B4": [421, 351], "C4": [514, 351], "D4": [608, 351], "E4": [701, 351], "F4": [794, 351], "G4": [887, 351], "A5": [307, 434], "B5": [407, 434], "C5": [507, 434], "D5": [608, 434], "E5": [708, 434], "F5": [808, 434], "G5": [908, 434], "A6": [282, 531], "B6": [391, 531], "C6": [499, 531], "D6": [608, 531], "E6": [716, 531], "F6": [824, 531], "G6": [933, 531], "A7": [253, 644], "B7": [371, 644], "C7": [489, 644], "D7": [608, 644], "E7": [726, 644], "F7": [844, 644], "G7": [962, 644]}

# PC : scene 1920 x 1080, fond ajuste a la hauteur (les marges haute et basse reelles de la camera sont conservees) ;
# les bandes laterales sont completees par la meme capture floutee.
K_PC = 1080 / FOND_H
DY_PC = (FOND_H * K_PC - 1080) / 2
DX_PC = (FOND_L * K_PC - 1920) / 2


def P(nom, dy=-8):
    x, y = NOEUDS[nom]
    return round(x * K_PC - DX_PC), round(y * K_PC - DY_PC + dy)


# ================= pictogrammes (SVG, trait 1,6) =================
def ico(nom, t=22, c="currentColor"):
    d = {
        "phare": '<path d="M9 3h6l1 3H8zM8 6h8v8a4 4 0 0 1-8 0z"/><path d="M12 18v3M8 21h8"/><path d="M4 9l2 1M20 9l-2 1M5 14l2-1M19 14l-2-1"/>',
        "materiel": '<path d="M3 15l6-6M8 20l12-12"/><circle cx="3.5" cy="14.5" r="1.4"/><circle cx="9" cy="9" r="1.4"/><circle cx="8.5" cy="19.5" r="1.4"/><circle cx="20" cy="8" r="1.4"/>',
        "chrono": '<circle cx="12" cy="13" r="8"/><path d="M12 9v4l3 2M10 2h4"/>',
        "sablier": '<path d="M6 3h12M6 21h12M7 3c0 5 10 6 10 9s-10 4-10 9M17 3c0 5-10 6-10 9s10 4 10 9"/>',
        "phase": '<rect x="3" y="9" width="5" height="6" rx="1"/><rect x="10" y="9" width="5" height="6" rx="1"/><rect x="17" y="9" width="4" height="6" rx="1"/>',
        "modif": '<path d="M4 20l4-1 11-11-3-3L5 16z"/><path d="M14 6l3 3"/>',
        "avarie": '<path d="M13 2L5 13h6l-2 9 9-12h-6z"/>',
        "annuler": '<path d="M9 7H4V2"/><path d="M4 7a9 9 0 1 1-1 6"/>',
        "recommencer": '<path d="M20 4v5h-5"/><path d="M20 9a8 8 0 1 0 1 5"/>',
        "activer": '<path d="M12 2v9"/><path d="M6.3 5.6a8 8 0 1 0 11.4 0"/>',
        "quitter": '<path d="M14 4h5v16h-5M10 8l-4 4 4 4M6 12h10"/>',
        "recentrer": '<circle cx="12" cy="12" r="7"/><path d="M12 2v4M12 18v4M2 12h4M18 12h4"/><circle cx="12" cy="12" r="1.5"/>',
        "diagnostic": '<circle cx="10.5" cy="10.5" r="6.5"/><path d="M15.5 15.5L21 21M8 10.5h5M10.5 8v5"/>',
        "inverser": '<path d="M4 8h14l-3-3M20 16H6l3 3"/>',
        "simple": '<path d="M4 12h16"/>',
        "double": '<path d="M4 9h16M4 15h16"/>',
        "retirer": '<path d="M6 6l12 12M18 6L6 18"/>',
        "ok": '<path d="M5 12.5l4.5 4.5L19 7"/>',
        "non": '<path d="M12 2l10 10-10 10L2 12z"/><path d="M9 9l6 6M15 9l-6 6"/>',
        "attention": '<path d="M12 3l10 18H2z"/><path d="M12 10v5M12 18v.5"/>',
        "info": '<circle cx="12" cy="12" r="9"/><path d="M12 11v6M12 7.5v.5"/>',
        "faille": '<path d="M4 4l5 6-3 3 6 7M14 3l-2 6 5 3-3 8"/>',
        "zoom": '<circle cx="10.5" cy="10.5" r="6.5"/><path d="M15.5 15.5L21 21M8 10.5h5"/>',
    }[nom]
    return (f'<svg class="ico" width="{t}" height="{t}" viewBox="0 0 24 24" fill="none" stroke="{c}" '
            f'stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">{d}</svg>')


CSS = """
:root{--nuit:rgba(7,13,32,.66);--nuit2:rgba(9,17,42,.82);--filet:rgba(200,166,108,.42);--or:#c8a66c;--orp:#dec490;
--saphir:#2666e8;--azur:#56b6ff;--azurp:#aadeff;--texte:#e9edf7;--doux:#9fb0cf;--alerte:#ff7a66;--ambre:#f2b64b;}
*{box-sizing:border-box;margin:0;padding:0}
body{background:#04070f;font-family:"Montserrat","Gotham","Segoe UI",sans-serif;color:var(--texte)}
.scene{position:relative;width:1920px;height:1080px;overflow:hidden;background:#05091a}
.fond-flou{position:absolute;inset:-30px;background:url(FOND) center/cover;filter:blur(18px) brightness(.5)}
.fond-img{position:absolute;inset:0;background:url(FOND) no-repeat;background-size:SIZE;background-position:POS;
 -webkit-mask-image:linear-gradient(90deg,transparent,#000 4%,#000 96%,transparent);mask-image:linear-gradient(90deg,transparent,#000 4%,#000 96%,transparent)}
.kbd{font-size:11px;font-weight:600;letter-spacing:.04em;padding:2px 7px;border-radius:6px;border:1px solid rgba(170,222,255,.38);color:var(--doux);line-height:1.3;white-space:nowrap}
.activer .kbd{border-color:rgba(26,20,8,.4);color:rgba(26,20,8,.75)}
.verre{background:var(--nuit);backdrop-filter:blur(14px) saturate(120%);-webkit-backdrop-filter:blur(14px);
 border:1px solid var(--filet);box-shadow:0 10px 40px rgba(0,0,0,.35), inset 0 1px 0 rgba(255,255,255,.05)}
.abs{position:absolute}
.ico{display:block;flex:none}
.marque{left:40px;top:30px;display:flex;flex-direction:column;gap:5px}
.marque b{font-weight:600;letter-spacing:.32em;font-size:17px;color:var(--orp)}
.marque span{font-size:13px;letter-spacing:.22em;color:var(--doux)}
.capsule{left:50%;top:22px;transform:translateX(-50%);height:66px;border-radius:33px;display:flex;align-items:center;padding:0 10px}
.stat{display:flex;align-items:center;gap:12px;padding:0 24px;height:44px;color:var(--azurp);white-space:nowrap}
.stat+.stat{border-left:1px solid var(--filet)}
.stat .v{font-size:27px;font-weight:600;color:var(--texte);line-height:1;font-variant-numeric:tabular-nums}
.stat .v small{font-size:17px;color:var(--doux);font-weight:500}
.stat .l{font-size:12.5px;color:var(--doux);letter-spacing:.06em;margin-top:5px}
.stat.or{color:var(--or)}
.stat.alerte .v{color:var(--ambre)} .stat.alerte{color:var(--ambre)}
.pips{display:flex;gap:5px;margin-top:6px}.pips i{width:22px;height:5px;border-radius:3px;background:rgba(170,222,255,.22)}
.pips i.f{background:var(--azur)}.pips i.c{background:var(--orp)}
.quitter{right:36px;top:30px;height:48px;border-radius:24px;padding:0 20px;display:flex;align-items:center;gap:10px;
 font-size:15px;letter-spacing:.08em;color:var(--doux)}
.dock{left:50%;bottom:26px;transform:translateX(-50%);height:84px;border-radius:42px;display:flex;align-items:center;gap:6px;padding:0 12px}
.b,.activer{white-space:nowrap}
.b{height:60px;border-radius:30px;padding:0 20px;display:flex;align-items:center;gap:10px;font-size:16px;color:var(--texte);position:relative}
.b .k{position:absolute;left:50%;transform:translateX(-50%);bottom:-22px;font-size:11px;color:var(--doux);white-space:nowrap;letter-spacing:.04em}
.b.fin{padding:0 16px;color:var(--azurp)}
.sep{width:1px;height:40px;background:var(--filet);margin:0 6px}
.activer{height:62px;border-radius:31px;padding:0 34px;display:flex;align-items:center;gap:12px;font-size:18px;font-weight:600;
 letter-spacing:.12em;color:#1a1408;background:linear-gradient(180deg,#ecd6a4,#c8a66c 55%,#a88648);box-shadow:0 0 0 1px rgba(255,236,190,.5) inset,0 6px 24px rgba(200,166,108,.35);position:relative}
.activer .k{position:absolute;left:50%;transform:translateX(-50%);bottom:-22px;font-size:11px;color:var(--doux);font-weight:500;letter-spacing:.04em}
.activer.off{filter:saturate(.25) brightness(.7)}
.astuce{left:50%;bottom:132px;transform:translateX(-50%);font-size:15px;color:var(--doux);padding:9px 20px;border-radius:20px;display:flex;gap:10px;align-items:center}
.fiche{width:330px;border-radius:18px;padding:16px 18px 14px}
.fiche h3{font-size:14px;letter-spacing:.18em;color:var(--orp);font-weight:600;display:flex;justify-content:space-between}
.fiche h3 em{font-style:normal;color:var(--doux);letter-spacing:.08em}
.fiche p{font-size:14.5px;line-height:1.45;margin-top:8px;color:var(--texte)}
.fiche p.d{color:var(--doux);font-size:13px}
.ligne{display:flex;gap:8px;margin-top:12px}
.seg{display:flex;border:1px solid var(--filet);border-radius:12px;overflow:hidden}
.seg div{padding:8px 12px;font-size:13px;display:flex;gap:7px;align-items:center;color:var(--doux)}
.seg div.on{background:rgba(86,182,255,.18);color:var(--texte)}
.pt{padding:8px 12px;font-size:13px;border:1px solid var(--filet);border-radius:12px;display:flex;gap:7px;align-items:center;color:var(--texte)}
.pt.r{color:var(--alerte);border-color:rgba(255,122,102,.45)}
.ok{color:#8fe3c9}.am{color:var(--ambre)}.ro{color:var(--alerte)}
.anneau{position:absolute;border-radius:50%;transform:translate(-50%,-50%)}
.cout{position:absolute;transform:translate(-50%,-100%);padding:7px 13px;border-radius:14px;font-size:14px;white-space:nowrap;display:flex;gap:8px;align-items:center}
.toast{left:50%;top:112px;transform:translateX(-50%);border-radius:16px;padding:12px 20px;display:flex;gap:12px;align-items:center;font-size:16px}
.toast.err{border-color:rgba(255,122,102,.6)}
.tiroir{right:26px;top:112px;width:410px;border-radius:22px;padding:22px 22px}
.tiroir h2{font-size:15px;letter-spacing:.2em;color:var(--orp);font-weight:600}
.tiroir .res{font-size:14px;color:var(--doux);margin:8px 0 16px}
.pb{display:flex;gap:12px;padding:13px 0;border-top:1px solid rgba(200,166,108,.2)}
.pb .n{width:26px;height:26px;border-radius:13px;border:1px solid currentColor;display:flex;align-items:center;justify-content:center;font-size:13px;flex:none}
.pb b{font-weight:600;font-size:15px} .pb p{font-size:13.5px;color:var(--doux);margin-top:3px;line-height:1.4}
.pb .voir{margin-left:auto;font-size:12px;color:var(--azurp);align-self:center;border:1px solid rgba(170,222,255,.35);padding:5px 10px;border-radius:10px}
.marq{position:absolute;transform:translate(-50%,-50%);width:30px;height:30px;border-radius:15px;display:flex;align-items:center;justify-content:center;font-size:14px;font-weight:600}
.voile{position:absolute;inset:0}
.banniere{left:0;right:0;top:50%;transform:translateY(-50%);height:220px;display:flex;flex-direction:column;align-items:center;justify-content:center;
 background:linear-gradient(90deg,transparent,rgba(7,13,32,.82) 25%,rgba(7,13,32,.82) 75%,transparent);border-top:1px solid var(--filet);border-bottom:1px solid var(--filet)}
.banniere h1{font-size:46px;letter-spacing:.34em;font-weight:500;color:var(--orp)}
.banniere .s{font-size:17px;color:var(--doux);margin-top:12px;letter-spacing:.06em}
.chips{display:flex;gap:12px;margin-top:20px}
.chip{padding:8px 16px;border-radius:16px;font-size:14px;display:flex;gap:8px;align-items:center}
.carte-av{left:40px;top:104px;width:360px;border-radius:16px;padding:14px 16px}
.carte-av h4{font-size:12px;letter-spacing:.2em;color:var(--ambre);display:flex;gap:8px;align-items:center;font-weight:600}
.carte-av p{font-size:14px;margin-top:6px;line-height:1.4}
.legende{position:absolute;left:0;right:0;bottom:-1px}
"""

def page(titre, corps, fond_size=None, fond_pos=None, largeur=1920, hauteur=1080, extra_css="", avec_fond=True):
    fond = '<div class="fond-flou"></div><div class="fond-img"></div>' if avec_fond else ""
    size = fond_size or f"{round(FOND_L*K_PC)}px {round(FOND_H*K_PC)}px"
    pos = fond_pos or f"{-round(DX_PC)}px {-round(DY_PC)}px"
    css = CSS.replace("FOND", FOND).replace("SIZE", size).replace("POS", pos)
    return f"""<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8"><title>{titre}</title>
<style>{css}{extra_css}</style></head><body><div class="scene" style="width:{largeur}px;height:{hauteur}px">{fond}{corps}</div></body></html>"""


def svg_calque(contenu):
    return f'<svg class="abs" style="left:0;top:0" width="1920" height="1080" viewBox="0 0 1920 1080">{contenu}</svg>'


# ================= composants =================
def marque(diff, code="AN2-E-7F3A01C2"):
    return f'<div class="abs marque"><b>AZURE NETWORK</b><span>{diff} · CARTE {code}</span></div>'


def capsule(stats):
    return f'<div class="abs capsule verre">{"".join(stats)}</div>'


def stat(icone, v, l, cls="", pips=None):
    p = ""
    if pips:
        p = '<div class="pips">' + "".join(f'<i class="{c}"></i>' for c in pips) + "</div>"
    return f'<div class="stat {cls}">{ico(icone, 24)}<div><div class="v">{v}</div><div class="l">{l}</div>{p}</div></div>'


def quitter():
    return f'<div class="abs quitter verre">{ico("quitter", 18)}QUITTER</div>'


def dock(activer_off=False, touches=True):
    def kb(k):
        return f'<span class="kbd">{k}</span>' if touches else ""

    def b(i, t, k, cls="b"):
        return f'<div class="{cls}">{ico(i, 20)}{t}{kb(k)}</div>'
    a = "activer off" if activer_off else "activer"
    return (f'<div class="abs dock verre">{b("annuler", "Annuler", "Ctrl+Z")}{b("recommencer", "Recommencer", "R ×2")}'
            f'<div class="sep"></div><div class="{a}">{ico("activer", 22)}ACTIVER LE RÉSEAU{kb("Entrée")}</div><div class="sep"></div>'
            f'{b("recentrer", "", "C", "b fin")}{b("diagnostic", "", "F", "b fin")}</div>')


def anneau(nom, d=86, couleur="var(--orp)", style="solid", glow="rgba(222,196,144,.5)"):
    x, y = P(nom)
    return f'<div class="anneau" style="left:{x}px;top:{y}px;width:{d}px;height:{d * 0.55}px;border:2px {style} {couleur};box-shadow:0 0 18px {glow}"></div>'


def fantome(a, b, couleur="#aadeff", tirets="10 8", largeur=5):
    (x1, y1), (x2, y2) = P(a, -14), P(b, -14)
    return (f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{couleur}" stroke-opacity=".25" stroke-width="{largeur * 4}" stroke-linecap="round"/>'
            f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{couleur}" stroke-width="{largeur}" stroke-dasharray="{tirets}" stroke-linecap="round"/>')


# ================= ecrans =================
ECRANS = []


def ecran(fichier, titre, note):
    def deco(f):
        ECRANS.append((fichier, titre, note, f))
        return f
    return deco


STATS_EXPERT = [stat("phare", '3 <small>/ 6</small>', "phares alimentés", "or"), stat("materiel", '16 <small>/ 25</small>', "matériel utilisé"), stat("chrono", "04:32", "temps écoulé")]


@ecran("1-pc-partie.html", "PC · partie normale (Expert)",
       "Rien de permanent hors du bandeau et des boutons. L'astuce du bas disparaît après la première pose.")
def e1():
    return (marque("EXPERT") + capsule(STATS_EXPERT) + quitter() + dock(activer_off=True)
            + f'<div class="abs astuce verre">{ico("info", 18)}Touchez un générateur, puis un élément aligné, pour poser un conduit.</div>')


@ecran("2-pc-hyper.html", "PC · mode Hyper (phase 2 / 3, temps presque écoulé)",
       "Phase, modifications restantes et compte à rebours dans le bandeau. Sous 2 min, le chrono passe en ambre avec un sablier (forme + couleur).")
def e2():
    s = [stat("phare", '4 <small>/ 6</small>', "phares alimentés", "or"), stat("materiel", '21 <small>/ 27</small>', "matériel utilisé"),
         stat("phase", "2 <small>/ 3</small>", "phase", pips=["f", "c", ""]), stat("modif", '1 <small>/ 3</small>', "modifications restantes"),
         stat("sablier", "01:48", "temps restant", "alerte")]
    av = (f'<div class="abs carte-av verre"><h4>{ico("avarie", 16)}PROCHAINE AVARIE · PHASE 3</h4>'
          '<p>Demande accrue en <b>G1</b> : 1 → 2 unités.</p></div>')
    return marque("HYPER", "AN2-H-43668BA0") + capsule(s) + quitter() + av + dock()


@ecran("4-selection-fantome.html", "Sélection et prévisualisation d'un conduit",
       "Le générateur choisi est cerclé d'or ; les cibles possibles sont pointées ; le conduit fantôme montre son coût et son effet avant toute pose.")
def e4():
    calque = svg_calque(fantome("A7", "A5"))
    cibles = "".join(anneau(n, 54, "rgba(170,222,255,.75)", "dashed", "rgba(86,182,255,.35)") for n in ("A5", "C7"))
    x, y = P("A6", -30)
    cout = (f'<div class="cout verre" style="left:{x + 150}px;top:{y}px">{ico("materiel", 17)}<b>+2</b>&nbsp;matériel'
            f'<span style="color:var(--doux)">·&nbsp;16 → 18 / 25</span>{ico("ok", 17, "#8fe3c9")}</div>')
    fx, fy = P("A5")
    fiche = (f'<div class="abs fiche verre" style="left:{fx - 485}px;top:{fy - 150}px">'
             f'<h3>NOUVEAU CONDUIT <em>A7 → A5</em></h3>'
             f'<p>Générateur A7 (reste 1 unité) vers le phare A5.</p>'
             f'<div class="ligne"><div class="seg"><div class="on">{ico("simple", 16)}Simple · 1</div><div>{ico("double", 16)}Double · 2</div></div></div>'
             f'<p class="am" style="display:flex;gap:8px;align-items:flex-start">{ico("attention", 18, "#f2b64b")}<span>A5 recevrait 2 unités pour une demande de 1.</span></p>'
             f'<div class="ligne"><div class="pt" style="border-color:rgba(170,222,255,.5)">{ico("ok", 16)}Poser · touchez A5</div><div class="pt">Annuler · ailleurs</div></div></div>')
    return marque("EXPERT") + capsule(STATS_EXPERT) + quitter() + calque + anneau("A7", 92) + cibles + cout + fiche + dock()


@ecran("5-erreur.html", "Erreur de connexion",
       "Message court, au plus près de l'action, avec un pictogramme (losange barré) et l'obstacle désigné sur le plateau. Le rouge reste réservé aux erreurs.")
def e5():
    calque = svg_calque(fantome("C2", "E2", "#ff7a66", "6 10", 4))
    x, y = P("D2", -14)
    barre = f'<div class="marq" style="left:{x}px;top:{y}px;background:rgba(40,8,8,.8);border:2px solid var(--alerte);color:var(--alerte)">{ico("non", 18, "#ff7a66")}</div>'
    toast = (f'<div class="abs toast verre err">{ico("non", 22, "#ff7a66")}<span><b>Passage impossible :</b> la faille en D2 coupe la ligne entre C2 et E2.</span>'
             f'<span style="color:var(--doux);font-size:13px;margin-left:6px">Contournez-la par une autre rangée.</span></div>')
    return marque("EXPERT") + capsule(STATS_EXPERT) + quitter() + calque + anneau("C2", 92) + anneau("D2", 80, "var(--alerte)", "dashed", "rgba(255,122,102,.45)") + barre + toast + dock()


@ecran("6-reussite.html", "Réussite",
       "Moment bref (2,5 s, avant le bilan) : bandeau doré, puis le bilan commun de l'Aile s'affiche.")
def e6():
    chips = (f'<div class="chips"><div class="chip verre">{ico("phare", 18, "#c8a66c")}6 / 6 phares alimentés</div>'
             f'<div class="chip verre">{ico("materiel", 18, "#aadeff")}Matériel 18 · minimum 18</div>'
             f'<div class="chip verre">{ico("chrono", 18, "#aadeff")}05:12</div></div>')
    voile = '<div class="voile" style="background:radial-gradient(ellipse at 50% 50%,rgba(86,182,255,.10),rgba(4,8,20,.45) 70%)"></div>'
    return (marque("EXPERT") + voile + f'<div class="abs banniere"><h1>RÉSEAU RÉTABLI</h1>'
            f'<div class="s">Toute la demande est servie, sans perte inutile.</div>{chips}</div>')


@ecran("7-transition-phase.html", "Transition de phase (Hyper)",
       "Balayage holographique et bandeau bref (environ 2 s, il s'efface seul) ; l'avarie reste ensuite cerclée d'ambre sur le plateau. Les commandes restent visibles.")
def e7():
    x, y = P("G5", -14)
    cible = (anneau("G5", 110, "var(--ambre)", "solid", "rgba(242,182,75,.55)")
             + f'<div class="marq" style="left:{x}px;top:{y - 70}px;background:rgba(40,28,6,.85);border:2px solid var(--ambre)">{ico("avarie", 17, "#f2b64b")}</div>')
    voile = '<div class="voile" style="background:linear-gradient(180deg,rgba(86,182,255,0) 30%,rgba(86,182,255,.08) 48%,rgba(86,182,255,0) 66%)"></div>'
    s = [stat("phare", '3 <small>/ 6</small>', "phares alimentés", "or"), stat("materiel", '21 <small>/ 27</small>', "matériel utilisé"),
         stat("phase", "2 <small>/ 3</small>", "phase", pips=["f", "c", ""]), stat("modif", '3 <small>/ 3</small>', "modifications restantes"),
         stat("sablier", "06:40", "temps restant")]
    ban = (f'<div class="abs banniere" style="top:40%"><h1 style="font-size:40px">PHASE 2 / 3</h1>'
           f'<div class="s" style="display:flex;gap:10px;align-items:center;color:var(--ambre)">{ico("avarie", 18, "#f2b64b")}Avarie : générateur affaibli en G5 · production 6 → 4</div>'
           f'<div class="s">Adaptez le réseau : 3 modifications autorisées.</div></div>')
    return marque("HYPER", "AN2-H-43668BA0") + voile + capsule(s) + quitter() + ban + cible + dock()


@ecran("8-diagnostic.html", "Diagnostic ouvert",
       "Tiroir étroit à droite ; chaque problème est numéroté sur le plateau. « Voir » centre la caméra sur l'élément.")
def e8():
    marques = ""
    for k, (n, coul, fond, dx) in enumerate([("G1", "var(--alerte)", "rgba(40,8,8,.85)", 52), ("A5", "var(--ambre)", "rgba(40,28,6,.85)", 0)], 1):
        x, y = P(n, -60)
        x += dx
        marques += anneau(n, 70, coul, "dashed", "rgba(0,0,0,0)") + f'<div class="marq" style="left:{x}px;top:{y}px;background:{fond};border:2px solid {coul};color:{coul}">{k}</div>'
    t = (f'<div class="abs tiroir verre"><h2>DIAGNOSTIC DU RÉSEAU</h2><div class="res">2 problèmes empêchent l\'activation.</div>'
         f'<div class="pb ro"><div class="n">1</div><div><b>Phare G1 sans énergie</b><p>Reçoit 0, demande 1. Aucun conduit ne l\'atteint.</p></div><div class="voir">Voir</div></div>'
         f'<div class="pb am"><div class="n">2</div><div><b>Phare A5 surchargé</b><p>Reçoit 2, demande exactement 1. Retirez une unité.</p></div><div class="voir">Voir</div></div>'
         f'<div class="pb ok"><div class="n">{ico("ok", 14, "#8fe3c9")}</div><div><b style="color:var(--texte)">Matériel dans le budget</b><p>18 utilisés sur 25.</p></div></div>'
         f'<div class="pb" style="color:var(--azurp)"><div class="n">{ico("info", 14)}</div><div><b style="color:var(--texte)">Règle</b><p>Chaque phare doit recevoir exactement sa demande : ni moins, ni plus.</p></div></div></div>')
    return marque("EXPERT") + capsule(STATS_EXPERT) + quitter() + marques + t + dock(activer_off=True)


# ================= mobile (844 x 390, presente dans un cadre de telephone) =================
CSS_MOBILE = """
.tel{position:absolute;left:50%;top:50%;transform:translate(-50%,-50%) scale(1.9);width:892px;height:438px;border-radius:58px;background:#0b0d12;
 box-shadow:0 0 0 2px #2a2f3a,0 30px 80px rgba(0,0,0,.6)}
.ecr{position:absolute;left:24px;top:24px;width:844px;height:390px;border-radius:36px;overflow:hidden;background:#05091a}
.ecr .flou{position:absolute;inset:-20px;background:url(FOND) center/cover;filter:blur(14px) brightness(.55)}
.ecr .img{position:absolute;left:112px;top:0;width:620px;height:390px;background:url(FOND) center/cover}
.m-stats{left:12px;top:10px;height:40px;border-radius:20px;display:flex;align-items:center;padding:0 6px}
.m-stat{display:flex;align-items:center;gap:6px;padding:0 10px;font-size:15px;font-weight:600}
.m-stat small{font-size:11px;color:var(--doux);font-weight:500}
.m-stat+.m-stat{border-left:1px solid var(--filet)}
.m-q{right:12px;top:10px;width:44px;height:44px;border-radius:22px;display:flex;align-items:center;justify-content:center;color:var(--doux)}
.m-dock{left:50%;transform:translateX(-50%);bottom:10px;height:56px;border-radius:28px;display:flex;align-items:center;gap:4px;padding:0 6px}
.m-b{width:48px;height:48px;border-radius:24px;display:flex;align-items:center;justify-content:center;color:var(--azurp)}
.m-act{height:46px;border-radius:23px;padding:0 18px;display:flex;align-items:center;gap:8px;font-size:13px;font-weight:700;letter-spacing:.1em;color:#1a1408;
 background:linear-gradient(180deg,#ecd6a4,#c8a66c 55%,#a88648)}
.m-fiche{right:12px;top:60px;width:230px;border-radius:14px;padding:10px 12px}
.m-fiche h3{font-size:11px;letter-spacing:.16em;color:var(--orp);display:flex;justify-content:space-between}
.m-fiche p{font-size:12px;margin-top:5px;color:var(--texte);line-height:1.35}
.m-fiche .ligne{gap:6px;margin-top:8px}
.m-fiche .seg div,.m-fiche .pt{padding:7px 8px;font-size:11.5px}
.note{position:absolute;left:40px;bottom:30px;right:40px;font-size:15px;color:var(--doux)}
"""


def page_mobile():
    k = 390 / FOND_H

    def pm(n, dy=-4):
        x, y = NOEUDS[n]
        return round(x * k + 112), round(y * k + dy)
    (x1, y1), (x2, y2) = pm("A2", -7), pm("C2", -7)
    sel = (f'<svg class="abs" style="left:0;top:0" width="844" height="390"><line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="#dec490" stroke-width="10" stroke-opacity=".35" stroke-linecap="round"/></svg>')
    corps = (f'<div class="tel"><div class="ecr"><div class="flou"></div><div class="img"></div>{sel}'
             f'<div class="abs m-stats verre"><div class="m-stat" style="color:var(--or)">{ico("phare", 17)}3<small>/6</small></div>'
             f'<div class="m-stat" style="color:var(--azurp)">{ico("materiel", 17)}16<small>/25</small></div>'
             f'<div class="m-stat" style="color:var(--azurp)">{ico("chrono", 17)}04:32</div></div>'
             f'<div class="abs m-q verre">{ico("quitter", 18)}</div>'
             f'<div class="abs m-fiche verre"><h3>CONDUIT <span style="color:var(--doux)">A2 → C2</span></h3><p>Double : 2 unités, coût 4.</p>'
             f'<div class="ligne"><div class="seg"><div>{ico("simple", 14)}1</div><div class="on">{ico("double", 14)}2</div></div>'
             f'<div class="pt">{ico("inverser", 14)}</div><div class="pt r">{ico("retirer", 14, "#ff7a66")}</div></div></div>'
             f'<div class="abs m-dock verre"><div class="m-b">{ico("annuler", 20)}</div><div class="m-b">{ico("recommencer", 20)}</div>'
             f'<div class="m-act">{ico("activer", 16)}ACTIVER</div><div class="m-b">{ico("recentrer", 20)}</div><div class="m-b">{ico("diagnostic", 20)}</div></div>'
             f'</div></div>'
             '<div class="note">Téléphone paysage 844 × 390 points (cadre agrandi pour la lecture). Zones de toucher de 44 à 48 points ; '
             'fiche compacte à droite, hors de la grille. Les bords flous complètent la capture (prise au format de l\'écran de Studio) : '
             'en jeu, ils montrent l\'Observatoire. Les pastilles 3D de la capture sont encore à l\'échelle PC : elles seront adaptées à l\'écran à l\'étape 7c (E6-2).</div>')
    css = CSS_MOBILE.replace("FOND", FOND)
    return page("Mobile", corps, extra_css=css, avec_fond=False).replace('class="scene" style="', 'class="scene" style="background:#04070f;')


INDEX_CSS = """body{padding:40px;font-family:"Segoe UI",sans-serif;background:#05080f;color:#e9edf7}
h1{font-weight:500;letter-spacing:.2em;color:#dec490;font-size:22px}p.i{color:#9fb0cf;max-width:1100px;line-height:1.5;margin:10px 0 30px}
.g{display:grid;grid-template-columns:repeat(2,1fr);gap:28px}a{color:inherit;text-decoration:none}
.c{border:1px solid rgba(200,166,108,.35);border-radius:14px;overflow:hidden;background:#0a1020}
.c img{width:100%;display:block}.c div{padding:12px 16px}.c b{color:#dec490;font-weight:500}.c span{display:block;color:#9fb0cf;font-size:14px;margin-top:4px}"""


def main():
    fichiers = []
    for f, titre, note, fn in ECRANS:
        open(os.path.join(ICI, f), "w", encoding="utf-8").write(page(titre, fn()))
        fichiers.append((f, titre, note))
    open(os.path.join(ICI, "3-mobile.html"), "w", encoding="utf-8").write(page_mobile())
    fichiers.insert(2, ("3-mobile.html", "Téléphone (paysage)", "Mêmes informations, en pastilles compactes ; boutons de 48 points ; fiche à droite."))
    cartes = "".join(f'<a class="c" href="{f}"><img src="rendus/{f[:-5]}.png" alt=""><div><b>{t}</b><span>{n}</span></div></a>' for f, t, n in fichiers)
    open(os.path.join(ICI, "index.html"), "w", encoding="utf-8").write(
        f'<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8"><title>Azure Network · maquettes de l\'interface (7b)</title><style>{INDEX_CSS}</style></head><body>'
        '<h1>AZURE NETWORK · INTERFACE · MAQUETTES 7b</h1><p class="i">Fond : vraie capture de la table version 404, prise dans Studio avec la caméra de jeu de l\'étape 7a ; '
        'la capture est ajustée à la hauteur pour garder les marges réelles de la caméra, et ses bords latéraux flous complètent le format 16/9. Les données affichées sont des exemples. Cliquez sur une maquette pour l\'ouvrir en taille réelle (1920 × 1080).</p>'
        f'<div class="g">{cartes}</div></body></html>')
    print(len(fichiers), "pages")
    if "--rendus" in sys.argv:
        chrome = r"C:\Program Files\Google\Chrome\Application\chrome.exe"
        os.makedirs(os.path.join(ICI, "rendus"), exist_ok=True)
        for f, _, _ in fichiers:
            sortie = os.path.join(ICI, "rendus", f[:-5] + ".png")
            subprocess.run([chrome, "--headless=new", "--disable-gpu", "--hide-scrollbars", f"--screenshot={sortie}",
                            "--window-size=1920,1080", "--force-device-scale-factor=1", "file:///" + os.path.join(ICI, f).replace("\\", "/")],
                           check=False, capture_output=True, timeout=60)
            print(sortie, os.path.exists(sortie))


if __name__ == "__main__":
    main()
