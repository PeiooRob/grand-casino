"""Maquettes HTML de l'etape 8 d'Azure Network : tutoriel interactif (14/12/2026).

Source unique des maquettes (ne jamais retoucher les .html generes a la main).
Fond : la vraie capture du plateau Normal de l'etape 7 bis (../maquettes-7bis/fond_plateau_normal.jpg, 1215 x 764).
Les cartes du tutoriel reprennent EXACTEMENT les positions de cette capture (G en C2, relais E2 et C4, phares B2, B4, E4,
faille B5) : les tours absentes d'une etape sont masquees sur la maquette (en jeu, elles n'existent pas encore).
Les cinq cartes ont ete verifiees dans Studio (lecture seule) avec les vraies regles partagees (AzureNetworkLogique).
Direction artistique : GRAND CASINO / theme Saphir. Pictogrammes originaux (aucun pack, aucun emoji).
Ce sont des MAQUETTES : rien n'est programme ; regles, graphismes et equilibrage inchanges.

Lancer : python3 build.py            -> pages .html + index.html
         python3 build.py --rendus   -> en plus, images de controle dans rendus/ (Chrome sans fenetre)
"""
import os
import subprocess
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(ICI, "..", "maquettes-7bis"))
sys.dont_write_bytecode = True
import build as B  # noqa: E402  (helpers de l'etape 7 bis : positions, badges, conduits, silhouettes)

FOND = "../maquettes-7bis/fond_plateau_normal.jpg"
N, L, H, DEFS, ico = B.N, B.L, B.H, B.DEFS, B.ico

CSS8 = """
.tuto{position:absolute;left:22px;top:126px;width:350px;border-radius:18px;padding:13px 16px 14px}
.tuto .bt{display:flex;gap:7px;margin-top:12px}.tuto .bt .btn{height:34px;padding:0 11px;font-size:12px}
.capot{position:absolute;background:#070c1c;border-radius:16px}
.tuto .h{display:flex;align-items:center;gap:8px;font-size:10.5px;letter-spacing:.16em;color:var(--orp);white-space:nowrap}
.tuto .h em{margin-left:auto;font-style:normal;letter-spacing:.04em;color:var(--doux)}
.tuto .t{font-size:18px;font-weight:600;margin:6px 0 3px}
.tuto .c{font-size:13.5px;line-height:1.45;color:#dfe6f4}
.tuto .c b{color:#fff}
.barre{display:flex;gap:6px;margin-top:11px}
.barre i{flex:1;height:5px;border-radius:3px;background:rgba(255,255,255,.12)}
.barre i.f{background:linear-gradient(90deg,#c8a66c,#f0dcaa)}
.barre i.e{background:linear-gradient(90deg,#2f6ff0,#56b6ff);box-shadow:0 0 8px rgba(86,182,255,.7)}
.btns{position:absolute;right:22px;bottom:22px;display:flex;gap:8px}
.btn{height:40px;padding:0 16px;border-radius:20px;display:flex;align-items:center;gap:7px;font-size:13px;font-weight:600;letter-spacing:.06em;
 border:1px solid var(--filet);background:rgba(7,13,32,.82);color:#dfe6f4;white-space:nowrap}
.btn.or{background:linear-gradient(180deg,#ecd6a4,#c8a66c);color:#1a1408;border:0}
.btn kbd{font-family:inherit;font-size:11px;padding:1px 6px;border-radius:6px;border:1px solid currentColor;opacity:.75}
.masque{position:absolute;border-radius:50%;background:radial-gradient(closest-side,#0a1228 68%,rgba(10,18,40,.0));}
.main{position:absolute;width:46px;height:46px;transform:translate(-30%,-10%);filter:drop-shadow(0 3px 6px rgba(0,0,0,.7))}
.bulle{position:absolute;border-radius:12px;padding:8px 12px;font-size:13px;line-height:1.4;max-width:260px}
.bulle b{color:#fff}
.fait{position:absolute;display:flex;align-items:center;gap:8px;padding:8px 14px;border-radius:18px;font-size:14px;font-weight:600;
 background:rgba(10,40,34,.88);border:1px solid #8fe3c9;color:#8fe3c9;transform:translateX(-50%)}
"""

ETAPES = ["Découverte", "Première connexion", "Simple ou double", "Relais", "Ressources", "Mise en pratique"]


def carte(k, titre, consigne, faites=None, recommencer=True):
    """carte du tutoriel (a gauche, a la place de l'etat du reseau) : etape k sur 6, consigne, barre, boutons"""
    faites = k - 1 if faites is None else faites
    barre = "".join(f'<i class="{"f" if i < faites else ("e" if i == k - 1 else "")}"></i>' for i in range(6))
    return (f'<div class="verre tuto"><div class="h">{ico("aide", 15, "#e6cc94")}TUTORIEL · {ETAPES[k - 1].upper()}<em>étape {k} sur 6</em></div>'
            f'<div class="t">{titre}</div><div class="c">{consigne}</div><div class="barre">{barre}</div>'
            f'<div class="bt">{boutons_carte(recommencer)}</div></div>' + quitter_tuto())


def boutons_carte(recommencer=True):
    r = f'<div class="btn">{ico("retour", 14)}Recommencer l\'étape</div>' if recommencer else ""
    return f'{r}<div class="btn">Passer l\'étape {ico("fleche", 14)}</div>'


def quitter_tuto():
    """le bouton QUITTER d'Azure devient QUITTER LE TUTORIEL ; la consigne de bas d'ecran laisse place a la carte"""
    return ('<div class="capot" style="left:1080px;top:20px;width:122px;height:48px"></div>'
            '<div class="btn" style="position:absolute;right:22px;top:24px">QUITTER LE TUTORIEL <kbd>Échap</kbd></div>'
            '<div class="capot" style="left:380px;top:634px;width:456px;height:34px;border-radius:17px"></div>')


def boutons(recommencer=True):
    return ""


def masquer(noms):
    s = ""
    for n in noms:
        x, yb, yh = N[n]
        h = (yb - yh) + 120
        s += f'<div class="masque" style="left:{x - 100}px;top:{yh - 80}px;width:200px;height:{h + 20}px"></div>'
    return s


def main_fantome(x, y):
    return (f'<svg class="main" style="left:{x}px;top:{y}px" viewBox="0 0 24 24" fill="#f5efe0" stroke="#1a1408" stroke-width="1.1" '
            f'stroke-linejoin="round">{B.ICONES["doigt"]}</svg>')


def trajet(a, b):
    """trajectoire animee de la main fantome (pointilles or)"""
    xa, ya, _ = N[a]
    xb, yb, _ = N[b]
    return (f'<path d="M{xa} {ya - 30} Q{(xa + xb) / 2} {min(ya, yb) - 90} {xb} {yb - 30}" fill="none" stroke="#e6cc94" stroke-width="2.4" '
            f'stroke-dasharray="3 8" stroke-linecap="round" marker-end="url(#chevor)"/>')


DEFS8 = DEFS.replace("</defs>", '<marker id="chevor" viewBox="0 0 10 10" refX="5" refY="5" markerWidth="8" markerHeight="8" orient="auto">'
                     '<path d="M1 1l6 4-6 4" fill="none" stroke="#e6cc94" stroke-width="2"/></marker></defs>')

B.ICONES["aide"] = '<circle cx="12" cy="12" r="9"/><path d="M9.5 9.3a2.6 2.6 0 0 1 5 .9c0 1.8-2.5 2.2-2.5 3.8M12 17v.4"/>'
B.ICONES["retour"] = '<path d="M4 12a8 8 0 1 0 2.4-5.7"/><path d="M4 4v5h5"/>'
B.ICONES["etoile"] = '<path d="M12 3l2.6 5.6 6.1.7-4.5 4.2 1.2 6L12 16.6 6.6 19.5l1.2-6L3.3 9.3l6.1-.7z"/>'

TOUS = B.TOUS


def page(titre, sur_titre, scene, notes, pied=""):
    css = B.CSS.replace("FOND", FOND) + CSS8
    return (f'<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8"><title>{titre}</title><style>{css}</style></head>'
            f'<body><div class="page"><div class="scene">{scene}</div>'
            f'<div class="notes" style="position:relative"><h1>{sur_titre}</h1><h2>{titre}</h2><ol>{"".join(f"<li>{n}</li>" for n in notes)}</ol>'
            f'<div class="pied">{pied or "Maquette de l&#39;étape 8, sur la vraie capture du plateau Normal. Rien n&#39;est programmé ; règles, graphismes et équilibrage inchangés. Aucune récompense."}</div>'
            f'</div></div></body></html>')


# ================= 0. Proposition a la premiere decouverte =================
def p0():
    corps = '<div class="voile" style="background:rgba(2,5,14,.62)"></div>'
    corps += f"""<div class="abs verre" style="left:50%;top:50%;transform:translate(-50%,-50%);width:560px;border-radius:22px;padding:28px 32px;text-align:center">
<div style="display:flex;justify-content:center">{ico("generateur", 40, "#e6cc94", 1.5)}</div>
<div style="font-size:12px;letter-spacing:.3em;color:var(--orp);margin-top:12px">AZURE NETWORK</div>
<div style="font-size:24px;font-weight:600;margin:8px 0 10px">Première visite</div>
<p style="font-size:15px;line-height:1.55;color:#dfe6f4">Un court tutoriel vous apprend à relier le réseau <b>en jouant</b>, directement sur le plateau.<br>
<span style="color:var(--doux)">Environ 2 minutes · aucun chronomètre · aucune pression</span></p>
<div style="display:flex;gap:12px;justify-content:center;margin-top:22px">
<div class="btn or" style="height:48px;padding:0 26px;font-size:14px">COMMENCER LE TUTORIEL</div>
<div class="btn" style="height:48px;padding:0 22px;font-size:14px">Plus tard</div></div>
<p style="font-size:12.5px;color:var(--doux);margin-top:16px">Vous pourrez le refaire à tout moment : bouton <b style="color:#fff">TUTORIEL</b> du menu, touche <b style="color:#fff">T</b> ou <b style="color:#fff">Y</b> à la manette.</p></div>"""
    notes = [
        "<b>Quand</b> : à la première ouverture du menu d'Azure Network, comme pour les autres jeux de l'Aile (le client commun le fait déjà). Au lieu de démarrer d'office, une carte propose le tutoriel.",
        "<b>Commencer</b> : le tutoriel se lance sur le vrai plateau 3D (environ 2 minutes).",
        "<b>Plus tard</b> : retour au menu. Le tutoriel ne sera plus proposé d'office, mais reste accessible par le bouton TUTORIEL, T ou Y (mémorisation : voir la page 8).",
        "Commandes : clic, toucher ou A (manette) sur Commencer ; Échap, B ou « Plus tard » pour refuser.",
        "<b>Aucune récompense</b> : ni Crédits, ni XP, ni étoile, ni record, ni classement, ni difficulté débloquée.",
    ]
    return page("Proposer le tutoriel, sans l'imposer", "0 · PREMIÈRE DÉCOUVERTE", corps, notes)


# ================= 1. Decouverte =================
def p1():
    s = DEFS8
    s += B.silhouette("C2", "G", "#e6cc94", ep=3.2, larg=36)
    for n, t in (("E2", "R"), ("C4", "R"), ("B2", "P"), ("B4", "P"), ("E4", "P")):
        s += B.silhouette(n, t, "#56b6ff", ep=1.4, larg=28, opac=.35, pointille=True)
    xs, ys, _ = N["C2"]
    s += f'<line x1="{xs}" y1="{ys - 4}" x2="{xs}" y2="{ys - 130}" stroke="#e6cc94" stroke-width="12" opacity=".2" filter="url(#flou8)"/>'
    corps = B.svg_couche(s) + B.cacher_badges(TOUS) + B.badges_neutres()
    corps += carte(1, "Voici le réseau", "Le <b>générateur</b> produit l'énergie : ici <b>6</b> unités. Cliquez dessus pour continuer.", recommencer=False)
    corps += f'<div class="abs verre bulle" style="left:700px;top:150px">{ico("generateur", 16, "#e6cc94")}<b>Générateur C2</b><br>produit 6 · n\'en reçoit jamais</div>'
    corps += main_fantome(xs + 4, ys - 70)
    corps += f"""<div class="abs verre" style="left:22px;top:470px;width:330px;border-radius:14px;padding:12px 14px;font-size:12.5px">
<div style="font-size:10.5px;letter-spacing:.22em;color:var(--orp);margin-bottom:8px">ORDRE DE PRÉSENTATION</div>
<div style="display:flex;gap:8px;align-items:center;margin:5px 0">{ico("ok", 15, "#8fe3c9", 2.4)}<span><b>1.</b> Générateur : produit</span></div>
<div style="display:flex;gap:8px;align-items:center;margin:5px 0;color:var(--doux)">{ico("relais", 15, "#c9d6ff")}<span><b>2.</b> Relais : reçoit puis redistribue</span></div>
<div style="display:flex;gap:8px;align-items:center;margin:5px 0;color:var(--doux)">{ico("phare", 15, "#56b6ff")}<span><b>3.</b> Phare : doit recevoir sa demande exacte</span></div></div>"""
    corps += boutons(recommencer=False)
    corps += B.num(xs - 60, ys - 150, 1) + B.num(22, 126, 2) + B.num(22, 470, 3) + B.num(700, 150, 4)
    notes = [
        "<b>Mise en lumière progressive</b> : un seul élément à la fois s'allume (contour or qui respire et faisceau), les autres restent visibles mais atténués.",
        "<b>Carte du tutoriel</b> en haut : titre, une ou deux phrases, et la <b>barre de progression</b> en 6 segments (or = fait, azur = en cours).",
        "Trois mini-validations : le joueur <b>clique</b> (touche, ou A) le générateur, puis un relais, puis un phare. Il apprend la sélection en même temps que les rôles. La légende des rôles (étape 7 bis) se remplit au fur et à mesure.",
        "Une <b>bulle</b> courte reprend la fiche de 7 bis. Une <b>main fantôme</b> montre le geste, puis disparaît dès que le joueur agit.",
        "Carte : celle de la capture (générateur 6, relais E2 et C4, phares B2, B4, E4). Rien n'est encore relié, aucune erreur n'est possible.",
    ]
    return page("Découvrir les trois rôles", "1 · DÉCOUVERTE", corps, notes)


# ================= 2. Premiere connexion =================
def p2():
    s = DEFS8
    s += B.silhouette("C2", "G", "#e6cc94", ep=3, larg=34)
    s += B.silhouette("B2", "P", "#56b6ff", ep=2.4, larg=30)
    s += B.conduit("C2", "B2", couleur="#b5e2ff", fantome=True, val=1)
    s += trajet("C2", "B2")
    corps = B.svg_couche(s) + B.cacher_badges(TOUS) + masquer(["E2", "C4", "B4", "E4"])
    corps += B.badge_g("C2", 6, 6) + B.badge_p("B2", 0, 1)
    corps += carte(2, "Première connexion", "Reliez le <b>générateur</b> au <b>phare</b> : cliquez sur l'un puis sur l'autre, ou glissez de l'un à l'autre.")
    xb, yb, _ = N["B2"]
    corps += main_fantome(xb - 6, yb - 20)
    corps += f'<div class="abs verre bulle" style="left:700px;top:160px">{ico("phare", 16, "#56b6ff")}<b>Phare B2</b> demande <b>1</b>.<br>Un conduit <b>simple</b> porte 1.</div>'
    corps += f"""<div class="fait" style="left:607px;top:560px">{ico("ok", 18, "#8fe3c9", 2.4)}Bravo : le phare reçoit exactement ce qu'il demande.</div>"""
    corps += boutons()
    corps += B.num(22, 126, 1) + B.num(xb - 20, yb - 30, 2) + B.num(700, 160, 3) + B.num(607, 548, 4)
    notes = [
        "<b>Plateau réduit</b> : un générateur (6) et un phare (demande 1), côte à côte. Une seule connexion est possible, donc aucune erreur de choix.",
        "<b>Démonstration</b> : la main fantôme fait le geste en boucle (clic-clic sur PC, glisser au doigt, A-A à la manette). Le conduit fantôme et son coût s'affichent comme en partie (aperçu de 7 bis).",
        "<b>Explications adaptées</b> : la consigne change selon l'appareil (« Cliquez », « Touchez », « Choisissez (A) »), comme les phrases actuelles du jeu.",
        "<b>Validation automatique</b> : dès que le phare B2 reçoit 1, un bandeau vert apparaît, la barre avance, et l'étape suivante démarre après 1,5 s (ou au clic).",
        "Carte vérifiée dans Studio avec les vraies règles : une seule solution, C2 → B2 en simple (coût 1).",
    ]
    return page("Poser son premier conduit", "2 · PREMIÈRE CONNEXION", corps, notes)


# ================= 3. Simple ou double =================
def p3():
    s = DEFS8
    s += B.conduit("C2", "B2", couleur="#f2b64b", val=1)
    xa, ya, _ = N["C2"]
    xb, yb, _ = N["B2"]
    mx, my = (xa + xb) / 2, (ya + yb) / 2 - 4
    s += f'<ellipse cx="{mx}" cy="{my}" rx="64" ry="22" fill="none" stroke="#e6cc94" stroke-width="2.4" filter="url(#lueur)"/>'
    corps = B.svg_couche(s) + B.cacher_badges(TOUS) + masquer(["E2", "C4", "B4", "E4"])
    corps += B.badge_g("C2", 5, 6) + B.badge_p("B2", 1, 2, "am")
    corps += carte(3, "Simple ou double", "Le phare demande maintenant <b>2</b>. Choisissez le conduit, puis passez-le en <b>double</b>.")
    corps += f"""<div class="abs verre fiche" style="left:700px;top:300px;width:330px">
<h3>{ico("fleche", 15, "#e6cc94")}CONDUIT C2 → B2 <em>1 case</em></h3>
<div class="choix"><div><b class="t">{ico("simple", 16, "#b5e2ff", 2.2)}Simple</b>porte <b>1</b> · coût <b>1</b></div>
<div class="on"><b class="t">{ico("double", 16, "#b5e2ff", 2.2)}Double</b>porte <b>2</b> · coût <b>2</b></div></div>
<hr><p class="d" style="margin-top:0">Coût = longueur × capacité. Un double porte plus, mais coûte deux fois plus de matériel.</p></div>"""
    corps += main_fantome(905, 352)
    corps += f'<div class="abs verre bulle" style="left:720px;top:160px">{ico("manque", 15, "#f2b64b", 2)}<b>Phare B2 : 1 / 2</b><br>il en manque 1 : un simple ne suffit plus.</div>'
    corps += boutons()
    corps += B.num(mx, my - 34, 1) + B.num(700, 300, 2) + B.num(720, 160, 3)
    notes = [
        "<b>Suite directe</b> de l'étape 2 : le conduit posé reste, le phare B2 demande désormais 2. Il passe en ambre « 1 / 2 » : c'est la première erreur rencontrée, et elle se lit avec le code couleur de 7 bis.",
        "<b>Geste appris</b> : choisir un conduit existant ouvre sa fiche (Simple / Double, Inverser, Retirer, qui existe déjà). Raccourci affiché : D ou X à la manette.",
        "<b>Capacité et coût en chiffres réels</b> : 1 case, simple = 1, double = 2. La phrase « longueur × capacité » apparaît une seule fois.",
        "Validation : phare B2 à 2 / 2. Si le joueur retire le conduit, la consigne le guide sans le gronder (« Reliez de nouveau C2 et B2, en double cette fois »).",
        "Carte vérifiée : une seule solution, C2 → B2 en double (coût 2).",
    ]
    return page("Capacité et coût d'un conduit", "3 · CONDUITS SIMPLES ET DOUBLES", corps, notes)


# ================= 4. Relais =================
def p4():
    s = DEFS8
    s += B.conduit("C2", "B2", double=True, couleur="#8fe3c9", val=2)
    s += B.conduit("C2", "C4", double=True, couleur="#56b6ff", val=2)
    s += B.conduit("C4", "B4", couleur="#8fe3c9", val=1)
    s += B.silhouette("C4", "R", "#e6cc94", ep=3, larg=34)
    s += B.silhouette("E4", "P", "#56b6ff", ep=2.2, larg=30, pointille=True)
    s += B.silhouette("E2", "R", "#9fb0cf", ep=1.6, larg=28, opac=.6, pointille=True)
    s += B.conduit("C4", "E4", couleur="#b5e2ff", fantome=True, val=1)
    corps = B.svg_couche(s) + B.cacher_badges(TOUS)
    corps += (B.badge_g("C2", 2, 6) + B.badge_p("B2", 2, 2, "ok") + B.badge_r("E2", 0, 3) + B.badge_r("C4", 2, 4, "am", "1 à envoyer")
              + B.badge_p("B4", 1, 1, "ok") + B.badge_p("E4", 0, 1))
    corps += carte(4, "Le relais redistribue", "Le relais C4 reçoit <b>2</b> et en envoie <b>1</b>. Il doit tout renvoyer : alimentez aussi le phare <b>E4</b>.")
    corps += f'<div class="abs verre bulle" style="left:940px;top:150px">{ico("relais", 15, "#c9d6ff")}<b>Relais E2</b><br>inutile ici : <b>certains relais sont facultatifs</b>.</div>'
    corps += f'<div class="abs verre bulle" style="left:690px;top:430px">{ico("info", 15, "#b5e2ff")}Ce qui <b>entre</b> dans un relais doit <b>tout ressortir</b> : ni plus, ni moins.</div>'
    corps += boutons()
    corps += B.num(600, 300, 1) + B.num(940, 150, 2) + B.num(690, 430, 3)
    notes = [
        "<b>Carte complète de la capture</b> : générateur 6, relais E2 et C4, phares B2 (2), B4 (1), E4 (1). Les conduits déjà vus restent ; le joueur ajoute ce qui manque.",
        "<b>Règle du relais</b> mise en lumière : l'anneau de ports et « 1 à envoyer » (7 bis) montrent qu'un relais doit tout redistribuer.",
        "<b>Relais facultatif</b> : la carte a deux solutions vérifiées, l'une passe par E2, l'autre l'ignore. Les deux sont acceptées. La bulle le dit quand le joueur termine sans E2 ; s'il passe par E2, elle dit « Vous auriez aussi pu vous en passer ».",
        "<b>Autonomie croissante</b> : la main fantôme n'apparaît plus qu'après 12 s sans action, et le joueur choisit lui-même sa destination.",
        "Validation : tous les phares satisfaits, aucun relais en déficit ou en fuite (la vraie évaluation du jeu). Solutions vérifiées : coût 9 dans les deux cas.",
    ]
    return page("Comprendre les relais", "4 · RELAIS", corps, notes)


# ================= 5. Gestion des ressources =================
def p5():
    s = DEFS8
    s += B.conduit("C2", "B2", double=True, couleur="#8fe3c9", val=2)
    s += B.conduit("C2", "C4", double=True, couleur="#56b6ff", val=2)
    s += B.conduit("C4", "B4", couleur="#8fe3c9", val=1)
    s += B.conduit("C4", "E4", double=True, couleur="#ff6f5e", val=2)
    for n, c in (("E4", "#ff6f5e"), ("C4", "#f2b64b")):
        x, yb, _ = N[n]
        s += f'<ellipse cx="{x}" cy="{yb + 2}" rx="66" ry="24" fill="none" stroke="{c}" stroke-width="2.6" filter="url(#lueur)"/>'
    corps = B.svg_couche(s) + B.cacher_badges(TOUS)
    corps += (B.badge_g("C2", 2, 6) + B.badge_p("B2", 2, 2, "ok") + B.badge_r("E2", 0, 3) + B.badge_r("C4", 3, 4, "ro", "envoie 3, reçoit 2")
              + B.badge_p("B4", 1, 1, "ok") + B.badge_p("E4", 2, 1, "ro"))
    corps += carte(5, "Erreurs et matériel", "Ce conduit double vers E4 est une erreur volontaire. Ouvrez le <b>diagnostic</b> (F) et corrigez-la.")
    corps += f"""<div class="abs verre" style="left:22px;top:372px;width:300px;border-radius:14px;padding:12px 14px;font-size:12.5px">
<div style="font-size:10.5px;letter-spacing:.22em;color:var(--orp);margin-bottom:8px">DIAGNOSTIC · 2 POINTS</div>
<div style="display:flex;gap:8px;align-items:center;margin:6px 0" class="ro">{ico("surplus", 15, "#ff6f5e", 2)}<span>Phare E4 : 2 / 1, trop</span><span class="tag" style="margin-left:auto">{ico("oeil", 12)}Voir</span></div>
<div style="display:flex;gap:8px;align-items:center;margin:6px 0" class="am">{ico("manque", 15, "#f2b64b", 2)}<span>Relais C4 : reçoit 2, envoie 3</span></div>
<div style="margin-top:9px;padding-top:8px;border-top:1px solid rgba(200,166,108,.25);color:var(--doux)">Matériel <b style="color:#fff">11 / 12</b> · Énergie : 6 produite · <b class="am">2 non envoyée</b></div></div>"""
    corps += f"""<div class="abs verre bulle" style="left:840px;top:440px;max-width:330px">{ico("info", 15, "#b5e2ff")}<b>Bon à savoir</b> : il est <b>inutile</b> de distribuer toute l'énergie. Le générateur peut garder une réserve : seuls les phares doivent être exacts.</div>"""
    corps += boutons()
    corps += B.num(22, 372, 1) + B.num(940, 330, 2) + B.num(840, 440, 3) + B.num(22, 126, 4)
    notes = [
        "<b>Erreur provoquée et sans risque</b> : la consigne demande d'abord de poser C4 → E4 en double (coût 11 sur 12 de matériel). Le phare E4 passe en rouge « trop 2 / 1 », le relais C4 en déficit.",
        "<b>Diagnostic</b> : le joueur l'ouvre (F, bouton Diagnostic, ou Y), touche « Voir » : la caméra montre la tour, comme en partie. Explication bienveillante (« Un conduit double porte toujours 2 ») sans jamais dire où cliquer.",
        "<b>Matériel limité</b> : budget 12. Une tentative trop chère est refusée avec le vrai message du jeu (« Matériel insuffisant… »), présenté comme une information et non comme un échec.",
        "<b>Énergie non envoyée</b> : une fois corrigé, le bilan affiche « 2 non envoyée » en ambre doux. La bulle précise qu'il est <b>inutile de tout distribuer</b>. Le surrégime (envoyer plus que produit) est expliqué s'il survient.",
        "Validation : réseau valide (mêmes deux solutions qu'à l'étape 4, coût 9). Le diagnostic doit avoir été ouvert une fois.",
    ]
    return page("Erreurs, matériel et diagnostic", "5 · GESTION DES RESSOURCES", corps, notes)


# ================= 6. Mise en pratique =================
def p6():
    s = DEFS8
    corps = B.svg_couche(s) + B.cacher_badges(TOUS)
    corps += (B.badge_g("C2", 5, 5) + B.badge_p("B2", 0, 1) + B.badge_r("E2", 0, 3) + B.badge_r("C4", 0, 4)
              + B.badge_p("B4", 0, 2) + B.badge_p("E4", 0, 2))
    corps += carte(6, "À vous de jouer", "Alimentez les trois phares avec <b>16</b> de matériel, puis <b>activez le réseau</b>. Aucune aide imposée.")
    corps += f"""<div class="abs verre" style="left:22px;top:350px;width:280px;border-radius:14px;padding:12px 14px;font-size:12.5px">
<div style="font-size:10.5px;letter-spacing:.22em;color:var(--orp);margin-bottom:8px">AIDE À LA DEMANDE</div>
<div style="margin:5px 0">{ico("aide", 15, "#b5e2ff")}</div>
<div style="color:#dfe6f4;line-height:1.5">Bouton <b>Indice</b> (H) : rappelle une règle, jamais un conduit.<br><span style="color:var(--doux)">Après 30 s sans action, il brille doucement.</span></div></div>"""
    corps += (f'<svg class="abs" style="left:0;top:0" width="{L}" height="{H}"><ellipse cx="625" cy="711" rx="138" ry="32" fill="none" '
              f'stroke="#e6cc94" stroke-width="2.4" stroke-dasharray="5 6"/></svg>')
    corps += B.num(22, 350, 1) + B.num(487, 690, 2)
    notes = [
        "<b>Petit puzzle complet</b> : générateur 5, phares B2 (1), B4 (2), E4 (2), relais E2 et C4, matériel 16. Il réutilise tout ce qui a été vu : simple et double, relais, matériel limité.",
        "<b>Autonomie</b> : plus de main fantôme. Un bouton <b>Indice</b> rappelle au choix une règle utile (« Un relais doit tout renvoyer », « Un phare veut sa demande exacte ») selon la vraie évaluation du réseau, jamais un conduit à poser.",
        "<b>Activation</b> : le joueur appuie sur ACTIVER, comme en partie. Si le réseau n'est pas valide, le diagnostic s'ouvre avec ses phrases habituelles.",
        "Carte vérifiée dans Studio : une <b>seule solution</b> (coût 15 sur 16) : C2 → B2 simple, C2 → E2 double, C2 → C4 double, E2 → E4 double, C4 → B4 double. Le relais E2 devient ici indispensable, ce qui complète l'étape 4.",
        "Aucun chronomètre, aucune limite de modifications, aucun score.",
    ]
    return page("Mise en pratique", "6 · MISE EN PRATIQUE", corps, notes)


# ================= 7. Fin, appareils =================
def p7():
    s = DEFS8
    s += f'<rect x="0" y="0" width="{L}" height="{H}" fill="rgba(2,6,18,.35)"/>'
    for a, b, d in (("C2", "B2", False), ("C2", "E2", True), ("C2", "C4", True), ("E2", "E4", True), ("C4", "B4", True)):
        s += B.conduit(a, b, double=d, couleur="#8fe3c9")
    for n in ("B2", "B4", "E4"):
        x, yb, _ = N[n]
        s += f'<ellipse cx="{x}" cy="{yb + 2}" rx="70" ry="26" fill="none" stroke="#8fe3c9" stroke-width="2.6" filter="url(#lueur)"/>'
    corps = B.svg_couche(s) + B.cacher_badges(TOUS)
    corps += (B.badge_g("C2", 0, 5) + B.badge_p("B2", 1, 1, "ok") + B.badge_r("E2", 2, 3) + B.badge_r("C4", 2, 4)
              + B.badge_p("B4", 2, 2, "ok") + B.badge_p("E4", 2, 2, "ok"))
    corps += f"""<div class="abs verre" style="left:50%;top:430px;transform:translateX(-50%);width:520px;border-radius:20px;padding:18px 24px;text-align:center">
<div style="font-size:11px;letter-spacing:.3em;color:var(--orp)">TUTORIEL TERMINÉ</div>
<div style="font-size:22px;font-weight:600;margin:6px 0">Réseau activé : vous êtes prêt</div>
<div class="barre" style="margin:10px 0 12px">{"".join('<i class="f"></i>' for _ in range(6))}</div>
<p style="font-size:13.5px;color:#dfe6f4">Conseil : commencez par la difficulté Normal. Le tutoriel reste disponible dans le menu.</p>
<div style="display:flex;gap:10px;justify-content:center;margin-top:14px"><div class="btn or" style="height:44px;padding:0 24px">JOUER</div><div class="btn" style="height:44px">Revoir le tutoriel</div></div></div>"""
    corps += f"""<div class="abs verre" style="left:22px;top:130px;width:250px;border-radius:14px;padding:12px 14px;font-size:12px;line-height:1.5">
<div style="font-size:10.5px;letter-spacing:.22em;color:var(--orp);margin-bottom:6px">APPAREILS</div>
<b class="or">PC</b> clic, glisser, D, F, Échap<br><b class="or">Téléphone</b> toucher, glisser, carte de pose<br>
<b class="or">Manette</b> A, B, X, Y, LB / RB<br><span style="color:var(--doux)">La consigne et la main fantôme s'adaptent à l'appareil utilisé à l'instant.</span></div>"""
    corps += B.num(600, 200, 1) + B.num(350, 430, 2) + B.num(22, 130, 3)
    notes = [
        "<b>Animation finale</b> : la vague de victoire existante parcourt les conduits, les trois phares s'allument en vert, puis un bandeau « Tutoriel terminé » apparaît. Le son de réussite du jeu est réutilisé.",
        "<b>Aucune récompense</b> : pas de Crédits, d'XP, d'étoiles, de record, de classement ni de difficulté débloquée. Le bouton JOUER ramène au menu d'Azure Network.",
        "<b>Appareils</b> : la consigne et la main fantôme suivent l'appareil réellement utilisé (souris, doigt, manette), avec la même détection qu'en partie.",
        "<b>Téléphone</b> : la carte du tutoriel passe en bas, sur deux lignes, et les boutons Passer et Quitter deviennent des pastilles de 44 points. La carte de pose de 7 bis reste la même.",
    ]
    return page("Fin du tutoriel et appareils", "7 · FIN ET APPAREILS", corps, notes)


# ================= 8. Memorisation (choix a valider) =================
def p8():
    corps = '<div class="voile" style="background:rgba(2,5,14,.82)"></div>'
    corps += f"""<div class="abs verre" style="left:50px;top:50px;width:1115px;border-radius:20px;padding:24px 30px;font-size:14px;line-height:1.5">
<div style="font-size:12px;letter-spacing:.26em;color:var(--orp)">MÉMORISER L'ACCOMPLISSEMENT : DEUX POSSIBILITÉS</div>
<div style="display:flex;gap:22px;margin-top:16px">
<div style="flex:1;border:1px solid var(--azur);border-radius:14px;padding:16px;background:rgba(86,182,255,.08)">
<b class="az" style="font-size:16px">A · Recommandée : le champ « Tuto » existant</b>
<p style="margin-top:8px">Le profil possède déjà <b>AilePrestige.Saphir.AzureNetwork.Tuto</b> (vrai / faux), écrit par la commande serveur existante « tuto » : une seule écriture, sans aucune récompense, limitée en fréquence.</p>
<p style="margin-top:8px" class="ok">Aucune modification du profil, du serveur ni du client commun · aucune migration.</p>
<p style="margin-top:8px;color:var(--doux)">Limite : « terminé » et « refusé » ne se distinguent pas. Fermer le jeu en cours de route ne marque rien : il sera reproposé.</p></div>
<div style="flex:1;border:1px solid var(--filet);border-radius:14px;padding:16px">
<b class="or" style="font-size:16px">B · Un nouveau champ « TutoFini »</b>
<p style="margin-top:8px">Distingue « terminé » de « refusé » (pour reproposer le tutoriel à qui l'a refusé, ou pour des statistiques).</p>
<p style="margin-top:8px" class="am">Modifie le schéma des profils (DonneesAile), le serveur commun (nouvelle commande) et le client commun.</p>
<p style="margin-top:8px;color:var(--doux)">À envisager seulement si le besoin apparaît, sur décision séparée.</p></div></div>
<p style="margin-top:16px;color:var(--doux);font-size:13px">Dans les deux cas : aucun Crédit, aucune XP, aucun effet sur les étoiles, les records, les classements ou les difficultés. En mode test Studio, le profil reste en mémoire : la proposition réapparaît à chaque essai (normal).</p></div>"""
    notes = [
        "<b>Ce qui existe déjà</b> : chaque jeu de l'Aile a un champ « Tuto » dans le profil. Le client commun lance le tutoriel à la première ouverture, puis envoie « tuto » à la fin ou si le joueur passe.",
        "<b>Option A</b> (recommandée) : on garde exactement ce mécanisme. « Plus tard », « Quitter » et « Terminé » marquent tous le champ ; le tutoriel n'est plus proposé d'office, mais reste accessible.",
        "<b>Option B</b> : plus précise, mais elle touche les profils et deux fichiers communs. Je ne la propose pas pour l'étape 8.",
        "Aucune modification des profils ne sera faite sans votre accord explicite sur l'une des deux options.",
    ]
    return page("Mémoriser le tutoriel", "8 · PROFIL (À VALIDER)", corps, notes)


PAGES = [("0-proposition.html", p0), ("1-decouverte.html", p1), ("2-premiere-connexion.html", p2), ("3-simple-double.html", p3),
         ("4-relais.html", p4), ("5-ressources.html", p5), ("6-mise-en-pratique.html", p6), ("7-fin-appareils.html", p7),
         ("8-memorisation.html", p8)]

if __name__ == "__main__":
    liens = []
    for f, fn in PAGES:
        with open(os.path.join(ICI, f), "w", encoding="utf-8") as h:
            h.write(fn())
        liens.append(f'<li><a href="{f}">{f}</a></li>')
    with open(os.path.join(ICI, "index.html"), "w", encoding="utf-8") as h:
        h.write('<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8"><title>Azure Network · étape 8</title></head>'
                '<body style="background:#060a1a;color:#eee;font-family:Segoe UI;padding:30px"><h1>Azure Network · étape 8, tutoriel (maquettes)</h1><ul>'
                + "".join(liens) + "</ul></body></html>")
    if "--rendus" in sys.argv:
        chrome = r"C:\Program Files\Google\Chrome\Application\chrome.exe"
        os.makedirs(os.path.join(ICI, "rendus"), exist_ok=True)
        for f, _ in PAGES:
            sortie = os.path.join(ICI, "rendus", f[:-5] + ".png")
            subprocess.run([chrome, "--headless=new", "--disable-gpu", "--hide-scrollbars", f"--screenshot={sortie}",
                            "--window-size=1640,764", "--force-device-scale-factor=1", "--allow-file-access-from-files",
                            "file:///" + os.path.join(ICI, f).replace("\\", "/")],
                           check=False, capture_output=True, timeout=60)
            print(sortie, os.path.exists(sortie))
