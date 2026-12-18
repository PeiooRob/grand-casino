# -*- coding: utf-8 -*-
"""B1 quater - Relance tout ce qui est verifiable, dans l'ordre, et ecrit les journaux (UTF-8).

Usage, depuis la copie de travail :   python -I -B relancer_tout.py [rapide]
  « rapide » : echantillons reduits pour un essai (N = 600, H = 30) ; les journaux et resultats sont alors ecrits
  dans essai_rapide/ et ceux de l'etude ne sont pas touches.

Etapes (environ 6 minutes sur le PC de l'etude) :
  1. les cinq suites de controles automatiques (K-64, K-65, K-66, K-67, variante economique) ;
  2. les indicateurs detailles (phase 3) et la comparaison economique (phase 4) ;
  3. les trois scripts de la contre-verification externe, inchanges, rejoues sur les modules de B1 ter inchanges
     (voir chemins.py) puis, pour controle.py, sur la copie corrigee ; chaque sortie est comparee ligne a ligne au
     journal fourni par la contre-verification.
Ecrit resultats/reproduction_contre_verification.json et resultats/bilan_controles.json.
Rien n'est ecrit hors de ce dossier. Dans l'archive autonome, rien n'est lu hors de ce dossier ; dans le depot
(integration D-106), les fichiers de B1 ter sont lus, sans etre modifies, dans le dossier voisin ../B1 ter/.
Aucun acces au jeu, a Roblox Studio ni au reseau."""
import json
import os
import re
import subprocess
import sys
import time

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
import chemins  # noqa: E402  (archive autonome : copies locales ; depot : ../B1 ter/, lu sans modification)
RAPIDE = len(sys.argv) > 1 and sys.argv[1] == "rapide"
JOU = os.path.join(ICI, "essai_rapide" if RAPIDE else "journaux")
RES = os.path.join(ICI, "resultats")
CV = os.path.join(ICI, "contre_verification")
ENV = dict(os.environ, PYTHONIOENCODING="utf-8", PYTHONDONTWRITEBYTECODE="1")


def texte_de(octets):
    """Sortie d'un script en texte. Avec -I, Python ignore PYTHONIOENCODING : -X utf8 impose l'UTF-8 ;
    le repli cp1252 couvre un script qui ecrirait quand meme dans l'encodage de Windows."""
    try:
        return octets.decode("utf-8").replace("\r\n", "\n")
    except UnicodeDecodeError:
        return octets.decode("cp1252", "replace").replace("\r\n", "\n")


def lancer(nom, args, cwd, journal):
    t0 = time.time()
    r = subprocess.run([sys.executable, "-I", "-B", "-X", "utf8"] + args, cwd=cwd, capture_output=True, env=ENV)
    texte = texte_de(r.stdout)
    if r.stderr.strip():
        texte += "\n[sortie d'erreur]\n" + texte_de(r.stderr)
    os.makedirs(JOU, exist_ok=True)
    with open(os.path.join(JOU, journal), "w", encoding="utf-8", newline="\n") as f:
        f.write(texte)
    print("%-34s code %d  %5.0f s  -> %s" % (nom, r.returncode, time.time() - t0, journal), flush=True)
    return r.returncode, texte


def lignes_utiles(texte):
    return [re.sub(r"\s+", " ", l).strip() for l in texte.split("\n") if l.strip()]


def lire_journal_externe(nom):
    with open(os.path.join(CV, nom), "rb") as f:
        b = f.read()
    for enc in ("utf-8-sig", "cp1252"):
        try:
            return b.decode(enc)
        except UnicodeDecodeError:
            pass
    return b.decode("utf-8", "replace")


if __name__ == "__main__":
    t00 = time.time()
    print("== Disposition : %s (modules de B1 ter inchanges lus dans %s)" % (chemins.MODE, os.path.relpath(chemins.REFERENCE_TER, ICI)), flush=True)
    bilan = {"python": sys.version.split()[0], "suites": {}, "rapide": RAPIDE}
    echec = False
    # ---- 1. controles automatiques
    for nom, args in (("tests_k64", []), ("tests_k65", []), ("tests_k66", []), ("tests_k67", []), ("tests_variante", [])):
        code, texte = lancer(nom, [os.path.join(ICI, nom + ".py")] + args, ICI, "log_%s.txt" % nom)
        ok = len(re.findall(r"^OK ", texte, flags=re.M))
        ko = len(re.findall(r"^ECHEC", texte, flags=re.M))
        bilan["suites"][nom] = {"controles": ok + ko, "reussis": ok, "echecs": ko, "code": code}
        echec = echec or code != 0 or ko > 0
    bilan["total"] = {"controles": sum(s["controles"] for s in bilan["suites"].values()), "reussis": sum(s["reussis"] for s in bilan["suites"].values()),
                      "echecs": sum(s["echecs"] for s in bilan["suites"].values())}
    # ---- 2. mesures
    taille = ["600", "30"] if RAPIDE else ["6000", "300"]
    if not RAPIDE:
        code, _ = lancer("qua_3_indicateurs", [os.path.join(ICI, "qua_3_indicateurs.py")], ICI, "log_qua_3_indicateurs.txt")
        echec = echec or code != 0
        code, _ = lancer("qua_4_economie", [os.path.join(ICI, "qua_4_economie.py")] + taille, ICI, "log_qua_4_economie.txt")
        echec = echec or code != 0
        code, _ = lancer("qua_4b_franchise_taille", [os.path.join(ICI, "qua_4b_franchise_taille.py")] + taille, ICI, "log_qua_4b_franchise_taille.txt")
        echec = echec or code != 0
    # ---- 3. scripts de la contre-verification externe, inchanges
    repro = {}
    ref = chemins.REFERENCE_TER
    for script, externe in (("controle.py", "controle.log"), ("variante.py", "variante.log"), ("audit.py", "audit.log")):
        code, texte = lancer("contre-verification " + script, [os.path.join(CV, script)], ref, "repro_%s_sur_B1ter.txt" % script[:-3])
        a, b = lignes_utiles(texte), lignes_utiles(lire_journal_externe(externe))
        diff = [{"ligne": i + 1, "ici": x, "contre_verification": y} for i, (x, y) in enumerate(zip(a, b)) if x != y]
        repro[script] = {"code": code, "lignes_ici": len(a), "lignes_contre_verification": len(b), "identiques": sum(1 for x, y in zip(a, b) if x == y),
                         "differentes": diff}
        echec = echec or code != 0
    code, texte = lancer("controle.py sur la copie corrigee", [os.path.join(CV, "controle.py")], ICI, "repro_controle_sur_copie_corrigee.txt")
    repro["controle.py sur la copie corrigee"] = {"code": code, "sortie": lignes_utiles(texte)}
    if not RAPIDE:
        with open(os.path.join(RES, "reproduction_contre_verification.json"), "w", encoding="utf-8", newline="\n") as f:
            json.dump(repro, f, ensure_ascii=False, indent=1)
        bilan["duree_s"] = round(time.time() - t00)
        with open(os.path.join(RES, "bilan_controles.json"), "w", encoding="utf-8", newline="\n") as f:
            json.dump(bilan, f, ensure_ascii=False, indent=1)
    print("== %d controles automatiques : %d reussis, %d en echec ; reproduction externe : %s ; %0.f s" % (
        bilan["total"]["controles"], bilan["total"]["reussis"], bilan["total"]["echecs"],
        " ; ".join("%s %d/%d lignes identiques" % (k, v["identiques"], v["lignes_contre_verification"]) for k, v in repro.items() if "identiques" in v),
        time.time() - t00))
    sys.exit(1 if echec else 0)
