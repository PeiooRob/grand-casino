---

## 16. Résultats et décisions de B1 et B1 bis (16 et 17/12/2026)

> **Où :** tout a été fait sur le Mac, dans le dossier indépendant `grand-casino-B1` (hors dépôt, hors Studio). **B0 n'a pas été utilisé ni recréé.** Aucun changement dans le dépôt GitHub ni dans Roblox Studio, aucune donnée réelle, aucun commit ni push.
> **Détail complet :** `Rapport-B1-bis.html` (autonome, hors ligne ; contient aussi le rapport B1 en annexe et les journaux bruts) et l'archive `Grand-Casino-Bluff-B1-Mac.zip` (scripts, résultats bruts, journaux).
> **Méthode :** simulateur Python (bibliothèque standard), donnes jouées en miroir, intervalles à 95 %, graines enregistrées. **Seuils d'origine du § 8.3 conservés, aucun n'a été modifié.** Non-régression : B1 rejoué à l'identique (2 400 / 2 400). Test de bruit : aucun joueur simulé n'utilise d'information interdite.
> **Fiabilité :** ce sont des **simulations** de joueurs à règles simples (💡 modèles). Rien n'a été essayé avec de vrais joueurs ni dans Studio.

### 16.1 Références expérimentées (H5, H5s, H6) ✅ conservées
- **H5** (référence ✅) est proche de l'équilibre : presque inexploitable (H6 contre H5 : 49 %), mais il n'exploite pas les débutants (51 % contre H1).
- **H5s** exploite le débutant prudent (66,5 % contre H1, dans la cible 62-75 %) mais il est très exploitable par les bluffeurs (P3 : 83 % contre lui).
- **H6** (adaptatif, n'apprend que des cartes révélées par un défi) : 48,5 % contre H1 à la 1re partie, puis 69,9 % sur les parties 6 à 10 ; au moins 88 % contre chaque profil pur ; 97,7 % contre H0. Conclusion identique pour tous ses réglages.
- 💡 **Proposition (à arbitrer, § 16.12) :** seuils inchangés, mais habileté mesurée avec H5s, résistance (H0, profils purs) mesurée avec H6 sur les parties 6 à 10.
- Problème de règle révélé : en 1re partie, un joueur systématique (P1, « toujours vrai, toujours croire ») bat un joueur équilibré (63 %). Un humain, comme H6, s'adapte en quelques parties.

### 16.2 Rotation ✅ validée
- Décideur tournant, premier annonceur tourné entre les tours, siège de départ changé entre les parties, ordre visuel fixe.
- **Cycle complet :** équité exacte par construction (1/n).
- **Partie isolée :** au plus 0,5 point avec des joueurs variés ; entre experts identiques, jusqu'à 3,2 points à 3 et 4 joueurs (indéterminé selon le protocole). Écarts ⏳ acceptés provisoirement par le propriétaire.

### 16.3 Mort subite ⏳ privilégiée (variante à arbitrer)
- Après le 3e tour et la révélation normale, si au moins deux joueurs restent premiers ex æquo après les deux critères (jamais en cas de score nul). Seuls les finalistes jouent leurs cartes restantes ; compteurs à 0 ; décideurs choisis parmi les finalistes ; mêmes points ; une victoire en mort subite est une vraie victoire. Définition complète en 12 points : rapport B1 bis, § 6.1.
- Égalités restantes (2 / 3 / 4 joueurs) : **D sans** 16,5 / 24,0 / 26,1 % ; **A (1 tour)** 7,6 / 11,3 / 12,3 % ; **B (2 tours au plus)** 3,6 / 5,3 / 5,6 % ; C = B à 3 et 4 joueurs seulement.
- Durées moyennes à 4 joueurs : D 185 s, A 197 s, B 201 s ; 95e centile 212 / 245 / 268 s.
- 💡 **Recommandation : A à toutes les tailles** (plus simple, plus courte). Mise en scène étudiée (Victoria, halo doré `LumiereCasino`, mini-révélation), rien créé dans Studio.

### 16.4 Valeur à l'honneur ✅ abandonnée pour la V1
Huit valeurs libres, sans bonus. Résultats de B1 conservés. La variante F (exige B0) n'a pas été simulée.

### 16.5 Forfait ⏳ option C avec prorata, méthode 2a
- Le restant gagne s'il est strictement en tête au dernier état résolu, après 2 tours complets, face à un adversaire humain engagé.
- **2a** retenue de préférence à la méthode 3 : monotone, jamais plus rentable par minute qu'une partie complète (≤ ×1,00). La méthode 3 paie trop peu quand les partants avaient tout annoncé.
- **Un seul restant :** 0 avant 2 tours ; ensuite plancher G(2) × prorata des tours (100 Crédits avec la grille 150).
- **Invariants 1 à 9** : 0 violation sur les modèles (énumération de 93 600 états, constructions, simulation). Rien n'est encore vérifié sur un code réel (B4).
- ⚠️ **Inv. 8 :** l'identifiant de partie doit être écrit **dans le profil, dans la même écriture que les Crédits**. Sinon, 6 séquences de panne sur 14 donnent un double versement (🔒 B3).

### 16.6 Expirations ⏳ « croire » et transmission ; exclusion à arbitrer
- Avec la rotation, un joueur a souvent **deux décisions de suite** : toujours en duel (1 fois par partie), 12 situations sur 18 à 3 joueurs, 16 sur 32 à 4.
- Téléphone lent (10 % d'actions expirées) : exclu dans 5,9 % des parties avec « 2 consécutives ou 3 cumulées », contre 2,5 % avec « 3 cumulées ». Une connexion instable reconnue (C12) n'est jamais exclue.
- « Croire » rend l'expiration non rentable : X1 perd toujours de 1 à 9 points par rapport à sa base.
- 💡 **Proposition :** exclusion à **3 expirations cumulées**, avec avertissements (modifie C9 : à arbitrer). Coût : 10 à 17 s de plus quand un joueur est vraiment inactif.

### 16.7 Économie ⏳ grille 150/340/600 ; protections à arbitrer
- Durées (mort subite B, rythme typique, moyenne / 95e centile) : 110 / 165 s en duel, 157 / 221 s à 3, 201 / 269 s à 4.
- Gains par heure (typique) : 2 097 / 2 377 / 2 483 Crédits ; duel à 86 % des tables à 3 et 4 (limite 110 %). Heures de Bluff seul en duel pour les niveaux 10 / 25 / 35 / 50 : 2,5 / 12,9 / 24,2 / 47,5. La grille 120/300/600 donne 73 % et 2,8 / 14,6 / 27,3 / 53,8 h.
- **Parties éclair :** seule la protection **B** (récompense proportionnelle à la durée sous le seuil « anormalement rapide » : 50 / 68 / 87 s) satisfait les trois exigences : partie rapide légitime jamais touchée, attente non rentable, aucune attente imposée. A, C et D rendent l'attente rentable.
- **Comptes complices :** O1, O2 et O3 pénalisent l'amitié (−23 à −49 % pour deux amis) : écartées. O4 strict se contourne. 💡 **O4r** : à partir de la 6e victoire contre le même adversaire dans l'heure, si elles font au moins 90 % des parties décidées entre eux, victoire payée 10 %.
- Avec **B + O4r** : joueurs honnêtes −0 à −5,4 % ; tous les abus étudiés sous 6 500 bruts par heure (nourrissage déguisé 4 070 ; table de 4 complices 4 187 à 4 860 ; nourrissage à sens unique 1 459). La série globale ne progresse qu'une fois par heure dans tous les cas (registre des 24 h).
- Reste possible : un nourrissage réglé juste sous 90 % (environ 7 500 bruts, 6 760 versés). L'Économie V2 reste le dernier rempart. **Économie V2 non modifiée.**
- 💡 Une victoire payée à tarif réduit par O4r ne compte ni pour les missions, ni pour le bonus du jour, ni pour les séries.

### 16.8 Paquet ✅ 32 cartes définitif
Paquet de 24 et mains échangées écartés (aucun gain mesurable) ; donne encadrée sans effet, non retenue.

### 16.9 Ententes à 3 joueurs ⏳ décideur tournant gardé
- Effet propre d'une paire complice sur l'inconnu (part avec entente ÷ part sans entente) : 60 à 68 % à 3 joueurs (entre le rejet, 50 %, et l'acceptation, 70 %) ; 81 à 92 % à 4 joueurs. Le chiffre de 69 % de B1 valait pour un inconnu H5.
- 💡 **Joker de défi** (un défi hors tour par joueur et par partie) : 67 → 78 % (H5), 60 → 72 % (H5s) ; presque invisible en partie ordinaire (0,02 joker par partie). Sans effet si l'inconnu ne s'en sert pas. Option à arbitrer, éventuellement réservée aux tables de 3.
- **Double décision : écartée** (elle double le taux de défi et efface l'habileté).

### 16.10 Méthodologie
- Poids de la main : nul en duel, avec des joueurs variés ou des débutants. Entre experts H5 identiques à 3 et 4 joueurs, un brelan est un handicap de 6 à 7 points (6 % des mains), entre les seuils 5 et 10. 💡 Résidu proposé comme acceptable.
- Cinq populations (référence, débutants, experts, agressifs, uniforme) : conclusions stables.
- Intervalles : la méthode de B1 est confirmée (trois calculs donnent la même largeur).
- Vérifiabilité avant B4 : aucun double versement ni perte (identifiant dans le profil), échecs d'écriture simulés à chaque étape, total versé ≤ palier, confidentialité des messages réseau, journal de partie côté serveur. Uniquement sur profils de test isolés.

### 16.11 Livrables, limites et B0
- **Dans le dossier `grand-casino-B1` du Mac :** `Rapport-B1-bis.html`, `RAPPORT_B1_bis.md`, `RAPPORT_B1.md`, ce document, scripts, `resultats/` (B1) et `resultats_bis/` (B1 bis), journaux, `README.md`, archive `Grand-Casino-Bluff-B1-Mac.zip`.
- **Limites :** profils simulés et populations supposées ; durées issues d'un modèle ; économie modélisée hors Studio ; ententes par voix non modélisées.
- **À faire avec de vrais joueurs :** compréhension (mort subite, joker), plaisir, vraies durées sur téléphone, actions perdues réelles, perception d'une récompense réduite, fuites d'information, essais à deux clients, téléphone et manette (intervention du propriétaire).
- **Exige toujours B0 :** variante F ; comparaison avec ses simulations ; ses 14 décisions et ses 20 maquettes, à confronter aux recommandations ci-dessus (§ 13).

### 16.12 Arbitrages nécessaires avant B2
1. **Mort subite :** A (recommandée), B ou sans.
2. **Exclusion pour inactivité :** 3 expirations cumulées (recommandée) ou règle actuelle de C9.
3. **Protections économiques :** B + O4r à ×0,1 (recommandé) ou ×0,25 (laisse la table de 4 complices au-dessus de 6 500 bruts).
4. **Victoires réduites par O4r :** neutres pour les missions, le bonus du jour et les séries (recommandé) ?
5. **Joker de défi :** option, plutôt à 3 joueurs, ou pas de joker.
6. **Indicateurs experts :** habileté avec H5s, résistance avec H6 (parties 6 à 10), seuils inchangés ?
7. **Grille :** 150/340/600 (recommandée) ou 120/300/600.
8. **Identifiant de partie écrit dans le profil** (🔒 accord technique séparé, B3/B4).
9. **Résidus acceptés pour la V1 :** sièges entre experts identiques, poids de la main entre experts H5, entente à 3 joueurs.

**Ne pas commencer B2 avant ces arbitrages et l'accord explicite du propriétaire.** Les décisions ✅ ci-dessus restent à inscrire dans [[Décisions validées]] (numéros D-xx), sur le PC et avec son accord.
