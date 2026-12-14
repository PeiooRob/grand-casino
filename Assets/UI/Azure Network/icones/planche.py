"""Planche d'icones d'Azure Network (etape 7c, 14/12/2026).

Memes traces que les maquettes (../maquettes/build.py) : dessins geometriques originaux, aucun pack, aucun emoji.
Sortie : planche_icones.png, 8 colonnes x 3 lignes de 96 px, traits blancs sur fond transparent
(la couleur est appliquee dans le jeu par ImageColor3). Rendu par Chrome sans fenetre.
L'ordre de ICONES donne les positions (ImageRectOffset) utilisees par AzureNetworkClient.Interface.
"""
import os
import subprocess
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(ICI, "..", "maquettes"))
import build  # noqa: E402  (dictionnaire des traces)

EXTRA = {
    "manque": '<circle cx="12" cy="12" r="9"/><path d="M12 7v8M8.5 12l3.5 3.5 3.5-3.5"/>',
    "passer": '<path d="M5 6l6 6-6 6M12 6l6 6-6 6"/>',
}
ICONES = ["phare", "materiel", "chrono", "sablier", "phase", "modif", "avarie", "annuler",
          "recommencer", "activer", "quitter", "recentrer", "diagnostic", "inverser", "simple", "double",
          "retirer", "ok", "non", "attention", "info", "zoom", "manque", "passer"]
CASE, COLS = 96, 8


def trace(nom):
    if nom in EXTRA:
        return EXTRA[nom]
    s = build.ico(nom, 24, "#fff")
    return s[s.index(">") + 1:s.rindex("</svg>")]


def main():
    lignes = (len(ICONES) + COLS - 1) // COLS
    cases = []
    for k, nom in enumerate(ICONES):
        x, y = (k % COLS) * CASE, (k // COLS) * CASE
        cases.append(f'<svg style="position:absolute;left:{x + 8}px;top:{y + 8}px" width="{CASE - 16}" height="{CASE - 16}" '
                     f'viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width="1.9" stroke-linecap="round" '
                     f'stroke-linejoin="round">{trace(nom)}</svg>')
    html = (f'<!DOCTYPE html><html><head><style>html,body{{margin:0;background:transparent}}</style></head><body>'
            f'<div style="position:relative;width:{COLS * CASE}px;height:{lignes * CASE}px">{"".join(cases)}</div></body></html>')
    page = os.path.join(ICI, "planche.html")
    open(page, "w", encoding="utf-8").write(html)
    sortie = os.path.join(ICI, "planche_icones.png")
    chrome = r"C:\Program Files\Google\Chrome\Application\chrome.exe"
    subprocess.run([chrome, "--headless=new", "--disable-gpu", "--hide-scrollbars", "--default-background-color=00000000",
                    f"--screenshot={sortie}", f"--window-size={COLS * CASE},{lignes * CASE}", "--force-device-scale-factor=1",
                    "file:///" + page.replace("\\", "/")], check=False, capture_output=True, timeout=60)
    print(sortie, os.path.exists(sortie))


if __name__ == "__main__":
    main()
