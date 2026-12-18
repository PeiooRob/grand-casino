---
type: game-design
statut: propose
maj: 2026-12-19
source: D-81 (16/12/2026) ; lot B0 (audits, simulations, maquettes) ; aucune modification du jeu ; états ajoutés le 17/12/2026 (D-82 à D-99)
tags: [grand-casino, game-design, systeme/cartes, multijoueur, statut/propose]
---

# Table de bluff — B0 (dossier de conception)

Retour : [[Feuille de route]] · [[Table de bluff - Audit préalable]] · [[Décisions validées]] (D-81).

> [!caution] Statut 💡 — dossier de conception, rien n'est programmé
> Lot **B0** autorisé le 16/12/2026 (D-81). **Aucun script, objet, profil ni donnée réelle n'a été modifié.** Les chiffres viennent de **simulations** (pas de parties réelles). Toutes les recommandations attendent l'accord du propriétaire, **un choix à la fois**. B1 ne commence pas sans son accord.
> Livrable : `Grand-Casino-Bluff-B0.zip` sur le bureau (pages HTML hors ligne, maquettes interactives, simulations).

> [!warning] Mise à jour du 17/12/2026 — B0 est conservé comme historique
> - Pendant que B0 se faisait sur le PC, le propriétaire a fait faire **B1 et B1 bis sur le Mac**, et y a pris les décisions C1 à C15. Elles sont inscrites en **D-82 à D-98** ; la reprise sur le PC est D-99.
> - B0 a suivi le **dossier d'instructions d'origine**. Plusieurs de ses règles sont remplacées : décideur tournant, points secrets, maîtres de jeu, déconnexions, liberté d'annonce.
> - Ce dossier n'est **pas réécrit**. Le tableau du § 2 porte une colonne « État au 17/12/2026 » ; chaque note concernée porte un renvoi.
> - ~~B1 ne commence pas sans son accord~~ : B1 et B1 bis sont faits. ~~**B2 n'est pas commencé** et attend les arbitrages du propriétaire, puis son accord.~~ **B2 et B3 sont faits** (19/12/2026, D-120), validation attendue : [[Table de bluff - B2 et B3 (dossier commun)]]. Les maquettes de B0 ne sont pas modifiées ; celles de B2 sont dans `Assets/UI/Table de bluff/maquettes-B2/`.
> - Suite : [[Table de bluff - B1 et B1 bis (simulations)]] · [[B1-01 Réconciliation B0 et B1]] · [[B1-02 Décisions C1 à C15 et statuts]] · [[B1-03 Arbitrages avant B2 et défauts des simulations]].

## 1. Ce que le propriétaire a validé (D-81)

- Clôture de la rénovation du hall en version 517 ; essais multijoueurs et matériels gardés dans la [[Checklist avant publication]] ; K-63 documenté pour plus tard.
- Conclusions générales de l'audit préalable ; **lot B0 seulement**.
- **Accès** : étages 0 à 3 libres dès la première connexion ; VIP et toit inchangés. Validé **en conception** : les scripts d'accès ne changent **pas** sans son accord.
- **Option B** en principe : moteur indépendant des anciens jeux de cartes, réutilisable pour les trois nouvelles tables et la soirée VIP.
- Aucun adversaire contrôlé par ordinateur ajouté automatiquement aux parties publiques sans son accord.

## 2. Principales recommandations

| # | Sujet | Recommandation de B0 💡 | Détail | État au 17/12/2026 |
|---|---|---|---|---|
| 1 | Accès aux étages | Marque `libre = true` dans `CasinoConfig.ZONES` (réversible, aucun profil modifié), en lot séparé A1 ; ne pas oublier la boucle de position de `Zones` | [[B0-02 Accès aux étages]] | Règle ✅ confirmée (D-81, D-99). Application 🔒 : autorisation technique séparée ; rien de modifié |
| 2 | Règles | Garder le cœur du dossier ; ~~**essayer en B1 la variante « deux valeurs proposées » + départage** : égalités 13 / 8,5 / 7,3 % au lieu de 24 / 30 / 35 %, et le clic au hasard passe sous sa part équitable~~ | [[B0-05 Équilibrage et profondeur]] | Variante **écartée** : huit valeurs libres, sans bluff forcé (✅ D-96, D-99). Décideur tournant (✅ D-97). Mort subite ⏳ (arbitrage 1) |
| 3 | Hypothèse des 33 % | Juste à 2 joueurs, fausse à 3 et 4 (bluff 20-25 %, défi 40-43 %) | [[B0-05 Équilibrage et profondeur]] | Constat concordant avec le Mac |
| 4 | Scores publics | ~~Fin de tour à 3-4 joueurs, **fin de partie à 2** (sinon le bluff accepté se devine)~~ | C8 | Remplacée (✅ D-89) : points secrets connus de leur seul propriétaire ; la fuite existait à toutes les tailles de table |
| 5 | Récompense | ~~**150 crédits × nombre de joueurs** au vainqueur (300 / 450 / 600, dans la catégorie `cartes`) ; 10 XP par annonce résolue pour tous~~ ; aucun crédit si le meilleur total est 0 | [[B0-06 Économie de la table]] | Cadre ✅ D-86 ; score nul ✅ D-87. Montants ⏳ **non tranchés** (arbitrage 7) |
| 6 | Ententes | ~~Durée minimale payante (90 s à 2, +30 s par joueur) ; série comptée seulement si un adversaire change~~ | [[B0-06 Économie de la table]] | Séries : ✅ D-88. Protections : 💡 arbitrage 3, non validé (défaut K-64 à corriger d'abord) |
| 7 | Tables | 4 tables au total ; « tables occupées d'abord » + appel discret ; ~~mode Apprentissage séparé, sans crédits, pour les serveurs peu peuplés~~ | [[B0-07 Fréquentation et nombre de tables]] | Nombre de tables : **ouvert** (R1, R2). Joueur seul : entraînement facultatif contre Victoria (✅ D-84) |
| 8 | Emplacement | 1re table au **centre du Salon des cartes** ; ~~tables suivantes dans l'aile ouest~~ ; aile est gardée pour le Contrat secret et le Pli d'or | [[B0-03 Implantation au 2e étage]] | Salon des cartes ✅ D-83 ; les 20 tables de la salle de jeux restent ; suite à revoir (R2) |
| 9 | Architecture | Moteur `TablesCroupier` : règles pures, partie, sièges, diffusion, croupier, récompenses, statistiques, diagnostic ; client séparé | [[B0-10 Plan technique]] | ✅ D-82 ; base pour le lot B3 |
| 10 | Confidentialité | Aucune donnée secrète envoyée hors de son propriétaire ; « croire » identique en tout point pour vérité et bluff | [[B0-09 Sécurité et informations]] | ✅ D-89, D-96 (règle anti-fuite) |
| 11 | Présentation | « Jeu de cartes de déduction, sans mise » ; ni jetons, ni pot, ni « mise » ; questionnaire de maturité : thème casino → 13 ans et plus | [[B0-13 Conformité Roblox]] | Principe ✅ D-94 (les mécaniques priment sur le vocabulaire). Mots à choisir en B2 (R5) |
| 12 | Immersion | ~~Croupier nommé~~ et animé, cartes physiques, réflexion et révélation sans fuite, réactions prédéfinies, effets de victoire cosmétiques sans tirage | [[B0-08 Social et immersion]] | Victoria, maîtresse de jeu (✅ D-92). Aucune offre en Robux à la table (✅ D-94) |

## 3. Les documents du dossier

| Document | Contenu |
|---|---|
| [[B0-01 Audit technique]] | Systèmes réutilisables, contraintes, **contradictions avec le cahier des charges** |
| [[B0-02 Accès aux étages]] | Audit complet de l'accès, plan détaillé, fichiers, risques |
| [[B0-03 Implantation au 2e étage]] | Relevé, captures, 5 emplacements comparés, capacité, performances |
| [[B0-04 Exemples de parties]] | Parties complètes à 2, 3 et 4 joueurs |
| [[B0-05 Équilibrage et profondeur]] | 9 profils, 10 variantes, vérification des 33 %, propositions |
| [[B0-06 Économie de la table]] | Gains en 15 min, 30 min, 1 h, 2 h ; ententes ; séries ; maîtrise |
| [[B0-07 Fréquentation et nombre de tables]] | Serveurs de 1 à 80 joueurs ; nombre de tables ; remplissage |
| [[B0-08 Social et immersion]] | Croupier, joueurs, spectateurs, caméra, sons ; prévu ou nouvelle idée |
| [[B0-09 Sécurité et informations]] | Qui voit quoi ; menaces et parades |
| [[B0-10 Plan technique]] | Modules, réseau, machine à états, bonnes pratiques Roblox |
| [[B0-11 Découpage B0 à B7]] | Objectifs, fichiers, dépendances, difficulté, risques, validation, retour arrière |
| [[B0-12 Décisions à prendre]] | Les 14 choix + 8 décisions nouvelles |
| [[B0-13 Conformité Roblox]] | Règles officielles consultées, sources, risques |

Fichiers associés (hors notes) :

- simulations : `Tests/Table de bluff/B0/` (`simulation_bluff.py`, `simulation_economie.py`, `rapport_b0.py`, `resultats/`) ;
- captures du 2e étage et plan : `Tests/Table de bluff/B0/captures/`, `plan_etage2.svg` ;
- maquettes interactives : `Assets/UI/Table de bluff/maquettes-B0/` (20 situations, ordinateur, téléphone, tablette, manette).

## 4. Testé, simulé, non vérifié

- ✅ **Lu et relevé** : dossier (texte), Économie V2, décisions, scripts concernés (copie `Scripts/`), 2e étage dans Studio (lecture seule, 8 captures en mode Édition).
- 🧮 **Simulé** (jamais présenté comme réel) : 6 000 parties par cas et par variante ; 400 sessions par case économique ; 8 h d'affluence par case.
- ⚠️ **Non vérifié** : version PDF du dossier ; vraies parties entre humains ; durées réelles ; rendu des maquettes dans Roblox ; page du centre d'aide Roblox (403) ; trajets à pied au 2e étage.
- **Rien n'a été modifié** dans Studio, les scripts, les profils ou l'Aile Prestige. Graphify n'a pas été relancé.
