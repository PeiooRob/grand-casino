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


if __name__ == "__main__":
    for nom, f, taille in (("AzurChevrons", chevrons, 256), ("AzurHalo", halo, 256), ("AzurTrameHolo", trame_holo, 256), ("AzurLueur", lueur, 128)):
        print(vt.draw_texture(nom, f, size=taille))
