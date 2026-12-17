# -*- coding: utf-8 -*-
"""Produit le document de transmission C1-C15 actualise apres B1 et B1 bis, a partir de la version initiale
(extraite de la conversation). Chaque remplacement doit trouver son texte exactement une fois : sinon arret.
Les statuts depasses sont barres, jamais supprimes. La section 16 (mises a jour) est ajoutee a la fin."""
import sys, io

SRC, DST, SEC16 = sys.argv[1], sys.argv[2], sys.argv[3]
t = io.open(SRC, encoding="utf-8").read()

R = [
 ("Destiné à : vous et à la nouvelle conversation Claude sur le PC Windows. Le document est dans un seul bloc à copier.\n\n````markdown\n", ""),
 ("\n*Fin du document de transmission.*\n````", "\n*Fin du document de transmission.*"),
 ("# GRAND CASINO — Table de bluff : document de transmission Mac → PC\n",
  "# GRAND CASINO — Table de bluff : document de transmission Mac → PC (actualisé après B1 et B1 bis)\n"),
 ("> **Date :** 16/12/2026\n",
  "> **Date :** 16/12/2026 (version initiale) ; **actualisé le 17/12/2026 après B1 (16/12) et B1 bis (16 et 17/12)**.\n"
  "> **Lecture de cette version :** rien n'a été supprimé. Les statuts dépassés sont barrés (`~~…~~`) et la nouvelle valeur suit. Les résultats et décisions de B1 et B1 bis sont regroupés au **§ 16** ; les arbitrages restants avant B2 au **§ 16.12**.\n"
  "> **Emplacement de cette version :** dossier indépendant du Mac `~/Projets Roblox/grand-casino-B1/` (hors dépôt), avec le rapport HTML `Rapport-B1-bis.html` et l'archive `Grand-Casino-Bluff-B1-Mac.zip`.\n"),
 ("- **B1 n'est pas commencé** ; aucune programmation de la table de bluff sans validation.",
  "- ~~**B1 n'est pas commencé**~~ **B1 et B1 bis sont faits** (simulations hors Studio, dans le dossier indépendant du Mac, sans B0) ; **B2 n'est pas commencé** ; aucune programmation de la table de bluff sans validation."),
 ("| Choix du décideur | **Décideur tournant** (§ 1.2) au lieu de « seul le suivant décide » | ⏳ privilégié, comparé au décideur fixe en B1 |",
  "| Choix du décideur | **Décideur tournant** (§ 1.2) au lieu de « seul le suivant décide » | ~~⏳ privilégié, comparé au décideur fixe en B1~~ ✅ validé (B1 bis) |"),
 ("| Fin | Après le 3e tour, le meilleur total gagne. Départage en § 2, C6 | ✅ |",
  "| Fin | Après le 3e tour, le meilleur total gagne. Départage en § 2, C6 ; puis **mort subite** ⏳ (§ 16.3) | ✅ (mort subite ⏳) |"),
 ("### 1.2 Décideur tournant ✅ principe privilégié (comparé en B1)",
  "### 1.2 Décideur tournant ~~✅ principe privilégié (comparé en B1)~~ ✅ VALIDÉ (B1 bis)"),
 ("- **Équité à vérifier en B1 :** sans absence, chaque joueur a exactement 3 annonces et 3 décisions par partie.",
  "- ~~**Équité à vérifier en B1 :**~~ **Vérifié en B1 :** sans absence, chaque joueur a exactement 3 annonces et 3 décisions par partie (100 % des parties). Les écarts résiduels entre experts identiques sont provisoirement acceptés (§ 16.2)."),
 ("- 🧪 B1 compare deux rotations du premier annonceur : entre les tours, et entre les parties.",
  "- ~~🧪 B1 compare deux rotations du premier annonceur : entre les tours, et entre les parties.~~\n- ✅ **Validé (B1 bis) :** le premier annonceur tourne **entre les tours** ; le **siège de départ change entre les parties** ; l'ordre visuel reste fixe."),
 ("- 🧪 Paquet de 24 cartes en duel : **huit valeurs en trois exemplaires** (préférence ✅ du propriétaire).",
  "- ~~🧪 Paquet de 24 cartes en duel : **huit valeurs en trois exemplaires** (préférence ✅ du propriétaire).~~ **Écarté (B1 bis)** : 32 cartes à toutes les tailles de table. Les mains échangées sont écartées aussi."),
 ("### C5 — Récompenses ⏳ PROVISOIRE (recalibrage après B1)",
  "### C5 — Récompenses ⏳ PROVISOIRE (~~recalibrage après B1~~ grille 150/340/600 préférée, B1 bis)"),
 ("Grilles candidates : 200/300/400, 200/400/600, 150/340/600 et **120/300/600 (préférence provisoire)**.",
  "Grilles candidates : ~~200/300/400~~ (éliminée en B1), 200/400/600, 150/340/600 et ~~**120/300/600 (préférence provisoire)**~~ 120/300/600. **Préférence provisoire depuis B1 bis : 150/340/600**, comparée à 120/300/600 (§ 16.7)."),
 ("### C6 — Égalités ✅ DÉFINITIF", "### C6 — Égalités ✅ DÉFINITIF (mort subite ⏳ ajoutée après les deux critères, B1 bis)"),
 ("- 🧪 En B1 : effet du 2e critère sur la fréquence des défis ; mort subite (2 cartes restantes) en variante.",
  "- ~~🧪 En B1 : effet du 2e critère sur la fréquence des défis ; mort subite (2 cartes restantes) en variante.~~\n- ⏳ **Mort subite privilégiée (B1 bis)** entre le 2e critère et le partage : seuls les premiers ex æquo jouent, avec leurs cartes restantes. Définition complète et variante à arbitrer : § 16.3. Le partage reste le dernier recours."),
 ("- **Décision expirée :** 🧪 cinq solutions à comparer (§ 7). Combinaison prioritaire 💡 : « croire » pour un présent silencieux, transmission à un autre humain pour un absent signalé.",
  "- **Décision expirée :** ~~🧪 cinq solutions à comparer (§ 7). Combinaison prioritaire 💡 :~~ ⏳ **validé provisoirement (B1 bis) :** « croire » pour un présent silencieux, transmission à un autre humain pour un absent signalé (« croire » en duel). Annulation et départage écartés. Règle d'exclusion à arbitrer : § 16.6."),
 ("### C15 — Liberté d'annonce ✅ DÉFINITIF (valeur à l'honneur 🧪)",
  "### C15 — Liberté d'annonce ✅ DÉFINITIF (valeur à l'honneur ~~🧪~~ **abandonnée pour la V1**)"),
 ("- **Valeur à l'honneur :** variante expérimentale, non validée.",
  "- **Valeur à l'honneur :** ~~variante expérimentale, non validée.~~ ✅ **abandonnée pour la V1 (B1 bis)** : aucune variante ne passe les seuils de B1. Les huit valeurs restent libres, sans bonus. Les résultats sont conservés (rapport B1, étape 6). Le texte ci-dessous est gardé pour l'historique."),
 ("  - Le scénario s'adapte aux règles retenues après B1 (décideur tournant, valeur à l'honneur éventuelle).",
  "  - Le scénario s'adapte aux règles retenues après B1 (décideur tournant, mort subite ; ~~valeur à l'honneur éventuelle~~ abandonnée)."),
 ("| C | Victoire par forfait si le restant était **strictement en tête** au gel des scores | ⏳ **privilégiée** |",
  "| C | Victoire par forfait si le restant était **strictement en tête** au gel des scores | ~~⏳ **privilégiée**~~ ⏳ **validée provisoirement avec prorata (B1 bis)** |"),
 ("- **aucun gain complet automatique** : 🧪 prorata des tours terminés étudié pour C et D ;",
  "- **aucun gain complet automatique** : ~~🧪 prorata des tours terminés étudié pour C et D~~ ⏳ prorata des tours terminés retenu, méthode de palier 2a privilégiée (§ 16.5) ;"),
 ("### 6.3 Barème d'XP de participation ⏳ (quatre tranches gardées pour les simulations)",
  "### 6.3 Barème d'XP de participation ⏳ (quatre tranches ~~gardées pour les simulations~~ conservées, B1 bis)"),
 ("- 🧪 Comparaison avec une limite simple de 12 parties.",
  "- ~~🧪 Comparaison avec une limite simple de 12 parties.~~ Comparaison faite en B1 (302 contre 300 XP par heure) : **barème à quatre tranches conservé** avec jauge simple (B1 bis)."),
 ("### 6.4 Palier en cas de départs (T5 à décider après B1)",
  "### 6.4 Palier en cas de départs (T5 : ~~à décider après B1~~ méthode 2a privilégiée, B1 bis)"),
 ("- **T5 ⏳ :** méthode de palier après B1.",
  "- **T5 ⏳ :** ~~méthode de palier après B1~~ méthode 2a privilégiée (B1 bis) ; un seul restant : plancher G(2), puis prorata (§ 16.5)."),
 ("## 7. Expirations : cinq solutions 🧪",
  "## 7. Expirations : cinq solutions (~~🧪~~ combinaison prioritaire validée provisoirement, B1 bis)"),
 ("## 8. Protocole B1 complet ✅ (validé avec ajustements)",
  "## 8. Protocole B1 complet ✅ (validé avec ajustements ; exécuté en B1 et B1 bis, seuils d'origine conservés)"),
 ("| **H5** | **Expérimenté** | Comme H4 ; au dernier tour, ±15 points de bluff selon qu'il est mené ou qu'il mène | Estime la probabilité de bluff (formule ci-dessous) ; défie au-dessus du seuil | **Référence expérimentée ✅** |",
  "| **H5** | **Expérimenté** | Comme H4 ; au dernier tour, ±15 points de bluff selon qu'il est mené ou qu'il mène | Estime la probabilité de bluff (formule ci-dessous) ; défie au-dessus du seuil | **Référence expérimentée ✅** (B1 bis : conservée, avec H5s et H6 ; § 16.1) |"),
 ("| H6 | Adaptatif | H5, puis meilleure réponse aux fréquences observées sur 5 parties | Idem | Exploitabilité |",
  "| H6 | Adaptatif | H5, puis meilleure réponse aux fréquences observées ~~sur 5 parties~~ (séries de 10 en B1 bis ; estimation progressive avec a priori) | Idem | Exploitabilité ; **référence adaptative (B1 bis)** |"),
 ("Pas de croisement de toutes les variantes entre elles : environ une centaine de configurations.",
  "Pas de croisement de toutes les variantes entre elles : environ une centaine de configurations.\n\n**État au 17/12/2026 :** étapes 0 à 9 faites en B1 ; compléments demandés faits en B1 bis (§ 16). La variante F de l'étape 6 n'a pas été simulée : elle exige B0."),
 ("| **B1** | Simulations et calculs selon le § 8 ; rapport chiffré avec intervalles ; recommandations | Hors Studio ; résultats dans `Tests/` avec accord | B0 récupéré et comparé à ce document (§ 13), puis accord du propriétaire |",
  "| **B1** | Simulations et calculs selon le § 8 ; rapport chiffré avec intervalles ; recommandations | Hors Studio ; ~~résultats dans `Tests/` avec accord~~ dossier indépendant du Mac | ~~B0 récupéré et comparé à ce document (§ 13), puis accord du propriétaire~~ **fait sur le Mac sans B0, avec l'accord du propriétaire ; complété par B1 bis** |"),
 ("5. **Avant B1**, proposer au propriétaire, sans l'exécuter :",
  "5. ~~**Avant B1**~~ **Avant B2** (B1 et B1 bis sont faits sur le Mac), proposer au propriétaire, sans l'exécuter :"),
 ("6. **Ne lancer B1 qu'après l'accord explicite du propriétaire**, en suivant le § 8 dans l'ordre du § 8.7, sans fichier dans le dépôt avant accord.",
  "6. ~~**Ne lancer B1 qu'après l'accord explicite du propriétaire**, en suivant le § 8 dans l'ordre du § 8.7, sans fichier dans le dépôt avant accord.~~ **Ne commencer B2 qu'après l'accord explicite du propriétaire** et ses arbitrages du § 16.12, sans fichier dans le dépôt avant accord."),
 ("2. Décideur fixe ou tournant : confirmation après l'étape 2 de B1.",
  "2. ~~Décideur fixe ou tournant : confirmation après l'étape 2 de B1.~~ ✅ Tournant validé (B1 bis)."),
 ("3. Solution d'expiration retenue ; admissibilité compétitive d'un joueur sans occasion de décider.",
  "3. ~~Solution d'expiration retenue~~ ⏳ combinaison validée provisoirement ; reste : règle d'exclusion (§ 16.6) et admissibilité compétitive d'un joueur sans occasion de décider."),
 ("4. Forfait tardif : C confirmé ou non ; prorata ; méthode de palier (T5).",
  "4. ~~Forfait tardif : C confirmé ou non ; prorata ; méthode de palier (T5).~~ ⏳ C avec prorata, méthode 2a (B1 bis)."),
 ("5. Grille de Crédits définitive ; barème d'XP (quatre tranches ou limite simple).",
  "5. Grille de Crédits définitive (⏳ 150/340/600 préférée) ; ~~barème d'XP (quatre tranches ou limite simple)~~ barème à quatre tranches conservé ; protections contre les parties éclair et les comptes complices (§ 16.7)."),
 ("6. Valeur à l'honneur : adoptée ou non, sous quelle forme.",
  "6. ~~Valeur à l'honneur : adoptée ou non, sous quelle forme.~~ ✅ Abandonnée pour la V1."),
 ("7. Paquet de 24 en duel ; donne encadrée ; mains échangées ; mort subite.",
  "7. ~~Paquet de 24 en duel~~ ✅ écarté ; donne encadrée (aucun effet mesuré en B1, non retenue) ; ~~mains échangées~~ ✅ écartées ; mort subite ⏳ privilégiée, variante à arbitrer (§ 16.3)."),
]
for a, b in R:
    c = t.count(a)
    if c != 1:
        sys.exit("ECHEC : %d occurrence(s) de : %r" % (c, a[:90]))
    t = t.replace(a, b)

sec16 = io.open(SEC16, encoding="utf-8").read()
t = t.replace("\n*Fin du document de transmission.*", "\n" + sec16.rstrip() + "\n\n*Fin du document de transmission.*")
io.open(DST, "w", encoding="utf-8").write(t)
print("OK :", len(R), "remplacements ;", len(t), "caracteres")
