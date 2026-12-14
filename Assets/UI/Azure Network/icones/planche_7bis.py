"""Planche de pictogrammes de l'etape 7 bis d'Azure Network (ergonomie, 14/12/2026).

Dessins geometriques originaux (memes traces que les maquettes validees ../maquettes-7bis/build.py), aucun pack,
aucun emoji. L'eclair du generateur a ete demande par le proprietaire a la validation des maquettes.
Sortie : planche_7bis.png, 8 colonnes x 3 lignes de 128 px, blanc sur fond transparent (couleur appliquee dans le
jeu par ImageColor3). Formes pleines (fond des badges) et contours separes. Rendu par Chrome sans fenetre.
L'ordre de PICTOS donne les positions (ImageRectOffset) utilisees par AzureNetworkClient.Aides.
"""
import os
import subprocess

ICI = os.path.dirname(os.path.abspath(__file__))
HEXA = "12,1.6 21.2,6.8 21.2,17.2 12,22.4 2.8,17.2 2.8,6.8"
LOSANGE = "12,1.4 22.6,12 12,22.6 1.4,12"
PLEIN = 'fill="#fff" stroke="none"'
PICTOS = [
    # 0 eclair du generateur (plein)
    ("eclair", f'<path {PLEIN} d="M13.6 1.8 4.8 13.4h6.1l-1.6 8.8 9.1-12.1h-6.2z"/>'),
    ("hexa_plein", f'<polygon {PLEIN} points="{HEXA}"/>'),
    ("hexa_contour", f'<polygon points="{HEXA}" stroke-width="1.6"/>'),
    ("losange_plein", f'<polygon {PLEIN} points="{LOSANGE}"/>'),
    ("losange_contour", f'<polygon points="{LOSANGE}" stroke-width="1.6"/>'),
    ("rond_plein", f'<circle {PLEIN} cx="12" cy="12" r="10.6"/>'),
    ("rond_contour", '<circle cx="12" cy="12" r="10.4" stroke-width="1.4"/>'),
    ("anneau", '<circle cx="12" cy="12" r="10.2" stroke-width="2.6"/>'),
    # 8.. pictogrammes de role et d'etat
    ("phare", '<path d="M8 8h8v7a4 4 0 0 1-8 0z"/><path d="M9.5 8L12 4l2.5 4"/><path d="M12 10.5v4M10.2 12.8L12 14.6l1.8-1.8"/><path d="M9 21h6"/>'),
    ("relais", '<path d="M12 5.5l5 6.5-5 6.5-5-6.5z"/><path d="M2 12h4M18 12h4M12 1.5v3M12 19.5v3"/>'),
    ("instable", '<path d="M12 6l4 6-4 6-4-6z"/><ellipse cx="12" cy="12" rx="10" ry="4.2" transform="rotate(-20 12 12)"/>'),
    ("echangeur", '<path d="M12 2v20"/><path d="M2 12h7M15 12h7"/><path d="M9 9.5c1-2 5-2 6 0M9 14.5c1 2 5 2 6 0"/>'),
    ("faille", '<path d="M4 4l5 6-3 3 6 7M14 3l-2 6 5 3-3 8"/>'),
    ("oeil", '<path d="M2 12s3.6-6 10-6 10 6 10 6-3.6 6-10 6S2 12 2 12z"/><circle cx="12" cy="12" r="2.6"/>'),
    ("surplus", '<path d="M12 2l10 10-10 10L2 12z"/><path d="M12 7v6M12 16.5v.5"/>'),
    ("manque", '<path d="M12 3l10 18H2z"/><path d="M12 10v5M12 18v.5"/>'),
    ("ok", '<path d="M5 12.5l4.5 4.5L19 7"/>'),
    ("fleche", '<path d="M5 12h14M13 6l6 6-6 6"/>'),
    ("aide", '<circle cx="12" cy="12" r="9.5"/><path d="M9.3 9.4a2.8 2.8 0 1 1 3.9 2.6c-.8.4-1.2 1-1.2 1.9v.6M12 17.4v.4"/>'),
    ("doigt", '<path d="M9 11V5a1.5 1.5 0 0 1 3 0v6M12 10V8.5a1.5 1.5 0 0 1 3 0V11M15 10.5a1.5 1.5 0 0 1 3 0V15a6 6 0 0 1-6 6h-1a6 6 0 0 1-5-2.7L4 15.5a1.5 1.5 0 0 1 2.4-1.8L9 16"/>'),
    ("source", '<circle cx="12" cy="12" r="3.4"/><path d="M12 2.5v3.2M12 18.3v3.2M3.8 7.2l2.8 1.6M17.4 15.2l2.8 1.6M3.8 16.8l2.8-1.6M17.4 8.8l2.8-1.6"/>'),
    ("bloque", '<rect x="5" y="10" width="14" height="10" rx="2"/><path d="M8 10V7.5a4 4 0 0 1 8 0V10"/>'),
]
CASE, COLS = 128, 8


def main():
    lignes = (len(PICTOS) + COLS - 1) // COLS
    cases = []
    for k, (_, trace) in enumerate(PICTOS):
        x, y = (k % COLS) * CASE, (k // COLS) * CASE
        cases.append(f'<svg style="position:absolute;left:{x + 6}px;top:{y + 6}px" width="{CASE - 12}" height="{CASE - 12}" '
                     f'viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.9" stroke-linecap="round" '
                     f'stroke-linejoin="round">{trace}</svg>')
    html = (f'<!DOCTYPE html><html><head><style>html,body{{margin:0;background:transparent}}</style></head><body>'
            f'<div style="position:relative;width:{COLS * CASE}px;height:{lignes * CASE}px">{"".join(cases)}</div></body></html>')
    page = os.path.join(ICI, "planche_7bis.html")
    open(page, "w", encoding="utf-8").write(html)
    sortie = os.path.join(ICI, "planche_7bis.png")
    chrome = r"C:\Program Files\Google\Chrome\Application\chrome.exe"
    subprocess.run([chrome, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--default-background-color=00000000",
                    f"--screenshot={sortie}", f"--window-size={COLS * CASE},{lignes * CASE}", "--force-device-scale-factor=1",
                    "file:///" + page.replace("\\", "/")], check=False, capture_output=True, timeout=60)
    print(sortie, os.path.exists(sortie))
    print({n: k for k, (n, _) in enumerate(PICTOS)})


if __name__ == "__main__":
    main()
