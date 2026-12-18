---
type: game-design
statut: propose
maj: 2026-12-18
source: audit préalable § 11 ; D-81 ; dossier B0 ; états ajoutés le 17/12/2026 d'après D-82 à D-99
tags: [grand-casino, game-design, decisions, statut/propose]
---

# B0-12 — Décisions à prendre

Retour : [[Table de bluff - B0 (dossier de conception)]].

> [!warning] Mise à jour du 17/12/2026 — note conservée comme historique
> - Les choix C1 à C14, et un quinzième (C15, liberté d'annonce), ont été traités **sur le Mac** avec le propriétaire, les 16 et 17/12/2026. Les décisions définitives sont inscrites en **D-82 à D-98**.
> - Les recommandations **barrées** ci-dessous ne doivent plus servir. La colonne « État au 17/12/2026 » dit ce qui les remplace.
> - **Restent à décider** : ~~les neuf arbitrages ([[B1-03 Arbitrages avant B2 et défauts des simulations]]), puis~~ (arbitrages presque tous tranchés le 18/12/2026, D-104 à D-114) N2, N3, N5, N7 et les mots de N8. **18/12/2026** : ces cinq décisions sont présentées au propriétaire avec recommandations : [[Table de bluff - Dernières décisions et organisation de B2 à B7 (proposition)]], § 2.
> - Statuts : ✅ définitif ; ⏳ provisoire ; 💡 recommandation non validée ; 🔒 autorisation technique séparée. Détail : [[B1-02 Décisions C1 à C15 et statuts]] et [[B1-01 Réconciliation B0 et B1]].

> [!important] Méthode
> ~~Les 14 choix sont présentés **un par un** au propriétaire, avec options, exemples, avantages et inconvénients, conséquences, difficulté et recommandation argumentée ; **on attend sa réponse avant le suivant** (D-81, point 12). Les décisions nouvelles (N1 à N8) viennent ensuite, de la même façon.~~ **Rien n'est décidé ici.** Chaque réponse sera inscrite dans [[Décisions validées]].
> **Depuis le 17/12/2026 :** la méthode « un par un » s'applique aux **neuf arbitrages** et aux décisions encore ouvertes.

## Les 14 choix de l'audit (mis à jour après D-81)

| N° | Choix | Options | Recommandation de B0 💡 | Remarque depuis D-81 | État au 17/12/2026 |
|---|---|---|---|---|---|
| C1 | Moteur | A : étendre `CartesMulti` ; B : nouveau moteur `TablesCroupier` | B | **Principe de B validé (D-81)** : reste à confirmer le périmètre (nom, soirée VIP, `CartesMulti` intact) | ✅ **D-82** : B confirmé ; sert aussi au Contrat secret, au Pli d'or et à la Soirée VIP ; `CartesMulti` intact |
| C2 | Emplacement au 2e étage | P1 Salon des cartes ; P2 aile ouest ou est ; P3 couloirs de l'atrium ; P4 salons Champions | P1 ~~(+ P2 en réserve pour les tables suivantes)~~ | Voir [[B0-03 Implantation au 2e étage]] | ✅ **D-83** : P1. Les 20 tables de la salle de jeux restent ; rangement des 4 tables solo du salon 🔒. Place des tables suivantes : ouverte (R2) |
| C3 | Joueur seul | Attendre seulement ; mode Apprentissage séparé sans crédits ; tutoriel animé seul | Attente + ~~mode Apprentissage séparé~~ | Aucun ordinateur dans les parties publiques (D-81) | ✅ **D-84** : attente active ; entraînement facultatif contre Victoria, sur un vrai siège, sans aucune récompense ; confirmé en D-99 |
| C4 | Paquet et annonces | 32 cartes (7 à As) ; 52 cartes | 32 | Simulations : effet faible sur l'équilibre, gain net de lisibilité sur téléphone | ✅ **D-85** : 32 cartes à toutes les tailles de table |
| C5 | Montants et XP | E1 fixe 300 ; E2 150 × joueurs ; E3 100 × joueurs + 100 ; XP de participation ; chemin de versement de l'XP | ~~E2 ; 10 XP par annonce résolue~~ | À confirmer après les mesures de B5 | Cadre ✅ **D-86**. Montants ⏳ **non tranchés** : 150/340/600 et 25 XP par partie préférés sur le Mac (arbitrage 7) |
| C6 | Égalités et 0–0 | Partage égal ; départage ; 0–0 sans crédits | Départage puis partage ; aucun crédit si meilleur total 0 | Lié à N1 | ✅ **D-87** : total, puis bluffs correctement démasqués, puis partage d'une seule récompense ; score nul sans Crédit. Le 2e critère de B0 n'est pas retenu. Mort subite ⏳ (arbitrage 1) |
| C7 | Séries | Ex æquo garde son compteur ; parade contre la série gonflée | Garder ; ~~série comptée si un adversaire diffère des 3 dernières parties~~ | — | ✅ **D-88** : résultat « neutre » ; série personnelle ; série globale avec registre des adversaires sur 24 h (stockages 🔒) |
| C8 | Scores publics | Fin de chaque tour (dossier) ; fin de partie seulement ; fin de tour à 3-4 et fin de partie à 2 | ~~Fin de tour à 3-4 joueurs, **fin de partie à 2**~~ | ~~À 2, la mise à jour de fin de tour révèle le bluff accepté~~ (vrai à toutes les tailles de table) | ✅ **D-89** : points publics visibles ; points secrets connus de leur seul propriétaire ; révélation finale |
| C9 | Délais et absences | 20 s / 15 s ; coup automatique ; retrait après 2 absences | ~~Comme proposé~~ | — | Principes ✅ **D-90** ; plus de coup automatique. Durées **non tranchées** (R3). Décision expirée ⏳. Seuil d'exclusion 💡 (arbitrage 2) |
| C10 | Panneau « Tables ouvertes » | Information seule ; installation directe depuis le hall | Information + bouton « Y aller » qui guide (flèche au sol), sans téléportation | Plus de vérification d'accès nécessaire au 2e étage (D-81) | ✅ **D-91** : totem dynamique, quatre actions, guidage local, sans téléportation (réalisation 🔒) |
| C11 | Croupier | Prénoms, tenue, animations | ~~4 prénoms~~, tenue Art déco, animations propres au jeu | Téléversements sur accord | ✅ **D-92** : un maître de jeu par jeu ; Victoria pour le bluff (ressources 🔒) |
| C12 | Reconnexion | Siège libéré ; siège réservé quelques secondes | ~~Libéré tout de suite~~ | — | ✅ **D-93** : siège réservé 30 s ; aucun ordinateur ne joue à la place d'un absent |
| C13 | Lecture de D-01 | Distribution aléatoire acceptée (comme les jeux de cartes existants) | Accepter | La main ne décide jamais des points | ✅ **D-94** : mélange par le serveur seul ; aucun hasard ailleurs |
| C14 | « Comment jouer ? » | 3 vignettes ; démonstration du croupier ; les deux | Les deux (vignettes dans le panneau, ~~démonstration pendant l'attente~~) | — | ✅ **D-95** : trois niveaux (vignettes ; tutoriel 3D avec Victoria, lancé depuis le totem, hors siège ; entraînement libre) |
| C15 | Liberté d'annonce (choix ajouté sur le Mac) | Huit valeurs libres ; valeurs proposées ; valeur à l'honneur | — (absent de B0) | — | ✅ **D-96** : huit valeurs libres, jamais de bluff forcé ; valeur à l'honneur abandonnée pour la V1 ; confirmé en D-99 |

## Décisions nouvelles apparues pendant B0

| N° | Décision | Options | Recommandation de B0 💡 | État au 17/12/2026 |
|---|---|---|---|---|
| N1 | Variante de règles à essayer en B1 | Dossier (V0) ; V2b « deux valeurs proposées » ; départage seul ; V2b + départage | ~~**V2b + départage**, en gardant V0 comme réglage de secours~~ | ✅ **Écartée** (D-96, D-99) : elle peut forcer un bluff. Archivée comme comparaison historique (variante F) |
| N2 | Application du plan d'accès aux étages (lot A1) | Marque `libre` (réversible) ; `niveau = 1` (irréversible pour les profils) | Marque `libre`, en lot séparé avant B2 | **Ouverte.** Règle confirmée (D-81, D-99) ; application 🔒 : « La modification technique des accès reste soumise à une autorisation séparée. » |
| N3 | Neon District et The Vault | Inchangés ; ouverts aussi | Inchangés | **Ouverte.** La confirmation du 17/12/2026 parle des étages du casino ; ces deux zones restent à confirmer |
| N4 | Parade contre les ententes | Durée minimale payante ; aucune | ~~Durée minimale payante (90 s à 2 joueurs, +30 s par joueur)~~ | Dépassée par l'étude du Mac (elle rend l'attente rentable). 💡 **Arbitrage 3** (protections B + O4r), non validé ; lié au défaut K-64 |
| N5 | Nombre de tables et placement | 1 à 6 tables ; au hasard ; occupées d'abord | 4 tables ; occupées d'abord ; appel discret | **Ouverte** (questions R1 et R2) |
| N6 | Notifications | Aucune ; discrètes, désactivables | Discrètes, désactivables, ~~au plus une toutes les 3 min~~ | ✅ **D-84** : après 30 s d'attente ; au plus une toutes les 5 min par joueur et toutes les 2 min par table |
| N7 | Effets de victoire en vente | Crédits seulement ; crédits et Robux ; aucun | Crédits et Robux, cosmétiques, sans tirage au sort, après B7 | **Ouverte**, bornée par D-94 : aucune offre en Robux à la table ni dans les résultats (R4) |
| N8 | Vocabulaire et présentation | Vocabulaire de casino libre ; vocabulaire de jeu de cartes et de déduction | Jeu de cartes et de déduction : ni jetons, ni pot, ni « mise » ([[B0-13 Conformité Roblox]]) | Principe ✅ **D-94** : ni jeton, ni pot, ni mise ; la conformité repose sur les mécaniques. **Mots à choisir en B2** (R5) |
