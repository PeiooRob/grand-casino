"""Textures originales d'Azure Network (etape 6, 13/12/2026).

Dessinees avec numpy (Skill roblox-vfx, bibliotheque vfxtex). Aucune image de reference n'est utilisee.
Lancer : python3 textures_azure_network.py  -> ecrit les PNG dans ./textures
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.join(os.path.expanduser("~"), ".claude", "skills", "roblox-vfx", "scripts"))
import vfxtex as vt  # noqa: E402

vt.OUTPUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "textures")


def dist_segment(x, y, a, b):
    """Distance de chaque pixel au segment a-b."""
    ax, ay = a
    bx, by = b
    dx, dy = bx - ax, by - ay
    t = np.clip(((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy), 0.0, 1.0)
    return np.hypot(x - (ax + t * dx), y - (ay + t * dy))


def chevrons(size):
    """Bande verticale (la hauteur de l'image suit la longueur du faisceau) : un chevron qui pointe vers le BAS
    de l'image, c'est-a-dire vers Attachment1 (destination du flux ; verifie dans Studio le 13/12/2026),
    un trait central continu et un halo doux. Blanc : la couleur du Beam la teinte."""
    x, y = vt.tex_coords(size)
    d = np.minimum(dist_segment(x, y, (-0.78, 0.42), (0.0, -0.30)), dist_segment(x, y, (0.0, -0.30), (0.78, 0.42)))
    trait = 1.0 - vt.tex_edge(d, at=0.11, soft=0.05)          # chevron net
    lueur = np.clip(1.0 - d / 0.42, 0.0, 1.0) ** 2 * 0.55    # halo du chevron
    coeur = (1.0 - vt.tex_edge(np.abs(x), at=0.05, soft=0.04)) * 0.45   # fil continu au centre
    bord = np.clip(1.0 - np.abs(x) / 0.35, 0.0, 1.0) ** 2 * 0.18        # voile le long du fil
    alpha = np.clip(np.maximum.reduce([trait, lueur, coeur, bord]), 0.0, 1.0)
    return alpha


def halo(size):
    """Halo rond, tres doux, sans bord visible."""
    x, y = vt.tex_coords(size)
    r = np.hypot(x, y)
    alpha = np.clip(1.0 - r, 0.0, 1.0) ** 2.4 * 0.85 + 0.12 * np.exp(-(r / 0.22) ** 2)
    return np.clip(alpha, 0.0, 1.0)


def trame_holo(size):
    """Trame holographique raccordable : lignes de balayage fines et quadrillage tres discret."""
    pix = np.arange(size)
    yy, xx = np.meshgrid(pix, pix, indexing="ij")
    balayage = np.clip(1.0 - np.abs(((yy + 0.5) % 16) - 8) / 1.2, 0.0, 1.0) * 0.30
    grille_v = np.clip(1.0 - np.abs(((xx + 0.5) % 64) - 32) / 0.9, 0.0, 1.0) * 0.16
    grille_h = np.clip(1.0 - np.abs(((yy + 0.5) % 64) - 32) / 0.9, 0.0, 1.0) * 0.16
    return np.clip(np.maximum.reduce([balayage, grille_v, grille_h]), 0.0, 1.0)


def lueur(size):
    """Bande verticale uniforme sur la longueur, douce sur la largeur : aura sous les faisceaux."""
    x, _ = vt.tex_coords(size)
    return np.clip(1.0 - np.abs(x), 0.0, 1.0) ** 2.2


def constellations(size):
    """Finition (14/12/2026). Constellations inventees, raccordables : etoiles douces de tailles variees,
    reliees par des traits tres fins. Tirage fixe (graine 7) pour pouvoir redessiner a l'identique."""
    rng = np.random.default_rng(7)
    pix = (np.arange(size) + 0.5) / size
    y, x = np.meshgrid(pix, pix, indexing="ij")
    alpha = np.zeros((size, size))

    def tore(px, py):  # distance raccordable (la texture se repete)
        dx = np.abs(x - px); dx = np.minimum(dx, 1 - dx)
        dy = np.abs(y - py); dy = np.minimum(dy, 1 - dy)
        return dx, dy

    # poussiere d'etoiles
    for _ in range(70):
        px, py = rng.random(2)
        dx, dy = tore(px, py)
        r = np.hypot(dx, dy) * size
        alpha = np.maximum(alpha, np.exp(-(r / rng.uniform(0.7, 1.3)) ** 2) * rng.uniform(0.25, 0.55))
    # 4 constellations : 4 a 6 etoiles brillantes reliees
    for cx, cy in ((0.22, 0.25), (0.72, 0.2), (0.3, 0.74), (0.78, 0.7)):
        pts = [(cx + rng.uniform(-0.14, 0.14), cy + rng.uniform(-0.12, 0.12)) for _ in range(rng.integers(4, 7))]
        pts.sort()
        for (ax, ay), (bx, by) in zip(pts, pts[1:]):
            d = dist_segment(x, y, (ax, ay), (bx, by)) * size
            alpha = np.maximum(alpha, np.clip(1.0 - d / 0.9, 0.0, 1.0) * 0.32)
        for px, py in pts:
            dx, dy = tore(px, py)
            r = np.hypot(dx, dy) * size
            eclat = np.exp(-(r / 2.2) ** 2) + 0.5 * np.exp(-(r / 6.0) ** 2)
            croix = (np.exp(-(dx * size / 0.8) ** 2) * np.exp(-(dy * size / 9.0) ** 2)
                     + np.exp(-(dy * size / 0.8) ** 2) * np.exp(-(dx * size / 9.0) ** 2)) * 0.6
            alpha = np.maximum(alpha, np.clip(eclat + croix, 0.0, 1.0))
    return np.clip(alpha, 0.0, 1.0)


def art_deco(size):
    """Finition (14/12/2026). Panneau Art deco original (un mur entier) : arche a gradins, eventail de rayons
    au-dessus du medaillon et filets paralleles. Traits fins blancs, la couleur de la Texture les dore."""
    x, y = vt.tex_coords(size)
    y = -y                              # tex_coords : y vers le haut ; ici y vers le bas de l'image
    traits = []
    # cadre a gradins (3 marches de chaque cote)
    for k, (demi, haut) in enumerate(((0.62, -0.78), (0.52, -0.86), (0.42, -0.93))):
        bas = 0.92
        cote = np.where((y > haut) & (y < bas), np.abs(np.abs(x) - demi), 9.0)
        sommet = np.where(np.abs(x) < demi, np.abs(y - haut), 9.0)
        traits.append(np.minimum(cote, sommet))
    # eventail de 13 rayons au-dessus du medaillon (centre ~ y = 0.0)
    cy = 0.02
    ang = np.arctan2(-(y - cy), x)
    r = np.hypot(x, y - cy)
    rayons = np.abs(((ang - np.pi / 2) / (np.pi / 14) + 0.5) % 1.0 - 0.5) * (np.pi / 14) * r
    rayons = np.where((r > 0.34) & (r < 0.72) & (ang > np.pi / 2 - 0.47 * np.pi) & (ang < np.pi / 2 + 0.47 * np.pi), rayons, 9.0)
    traits.append(rayons)
    arcs = np.minimum(np.abs(r - 0.34), np.abs(r - 0.74))
    traits.append(np.where(y < cy + 0.01, arcs, 9.0))
    # filets horizontaux bas et chevrons de soubassement
    for yy in (0.62, 0.66):
        traits.append(np.where(np.abs(x) < 0.62, np.abs(y - yy), 9.0))
    zig = np.abs(((x * 6) % 1.0) - 0.5) * 0.2 + 0.74
    traits.append(np.where(np.abs(x) < 0.62, np.abs(y - zig), 9.0))
    d = np.minimum.reduce(traits)
    alpha = 1.0 - vt.tex_edge(d, at=0.006, soft=0.006)
    return np.clip(alpha * 0.9, 0.0, 1.0)


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "finition":
        for nom, f, taille in (("AzurConstellations", constellations, 512), ("AzurArtDeco", art_deco, 1024)):
            print(vt.draw_texture(nom, f, size=taille))
        sys.exit(0)
    for nom, f, taille in (("AzurChevrons", chevrons, 256), ("AzurHalo", halo, 256), ("AzurTrameHolo", trame_holo, 256), ("AzurLueur", lueur, 128)):
        print(vt.draw_texture(nom, f, size=taille))
