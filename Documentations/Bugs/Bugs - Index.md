---
type: bug
statut: verifie
maj: 2026-12-14
source: NOTES_IdeesFutures, DOC V2, note de reprise Sapphire Tactics, résumé de conversation (01/12/2026), noms des archives
tags: [grand-casino, bug]
---

# Bugs — Index

Retour : [[Accueil]] · Problèmes ouverts : [[Problèmes connus]] · Tests : [[Registre des tests]].

**Format d'une entrée :**
- **B-xx** : numéro ;
- **Domaine** ;
- **Symptôme** ;
- **Cause** ;
- **Correction** ;
- **Test associé**, avec son statut :
  - ✅ revérifié après correction ;
  - ⚠️ corrigé, non revérifié.

## Sapphire Tactics (01/12/2026)

| N° | Symptôme | Cause | Correction | Test |
|---|---|---|---|---|
| B-01 | Ouvertures répétées : **12 mondes 3D et 12 moteurs** laissés en mémoire, caméra bloquée en `Scriptable` | `ouvrir` du client commun ne fermait pas l'écran précédent | `if etat ~= "ferme" then fermerTout(false) end` au début de `ouvrir(d)` ; un seul moteur Tactics vivant | ✅ **Revérifié le 09/12/2026** en Play : 3 ouvertures → 1 seul monde ; fermeture → 0 monde, caméra `Custom`, HUD rétabli, personnage libre |
| B-02 | Figurines couchées sur le côté | `WorldPivot` mal défini ; rotations des cylindres (casque, bâton) erronées | Pivot et rotations corrigés | ✅ Vérifié visuellement à l'époque |
| B-03 | Le `CasinoHud` réapparaît pendant la partie | Un autre script le réaffiche | Masquage forcé toutes les 0,25 s | ❌ Insuffisant : provoquait un clignotement. Remplacé par **B-11** |
| B-04 | Glyphes manquants (carrés vides) | Caractères absents de la police | Remplacés par 🔮 et 🗡 | ⚠️ Non revérifié |
| B-05 | Éblouissement en vue de dessus | Lustre au-dessus du plateau | Lustre déplacé | ⚠️ Non revérifiable par Claude : les captures en Play ne montrent pas la 3D. **Contrôle visuel par le propriétaire** |
| B-06 | La passerelle de test affichait d'anciennes sessions | Les sessions terminées n'étaient pas filtrées | Sessions terminées ignorées | ⚠️ Non revérifié |
| B-07 | Carte d'unité tronquée, textes de difficulté trop longs | Mise en page | Textes raccourcis | ⚠️ Non revérifié |
| B-08 | Équilibre : le joueur gagnait tous les scénarios « Remparts » | Carte trop favorable | Carte et Commandant modifiés | ✅ **Simulation du 09/12/2026** : le joueur ne gagne plus tout (voir [[Sapphire Tactics]]) |
| B-09 | Équilibre : le Mage dominait les dégâts | Statistiques trop hautes | Mage affaibli (65 PV, 30 d'attaque, Nova en croix de 5 cases à 22) | ✅ Simulations de l'époque |
| B-10 | Équilibre du scénario Défense | Trois règles successives essayées | Règle finale des **3 sceaux** | ✅ Simulations de l'époque |
| B-11 | **Le HUD du casino clignote** au-dessus du plateau 3D pendant Sapphire Tactics (trouvé le 09/12/2026 : alternance visible/masqué mesurée toutes les 0,15 s) | `ClientHud` remet `CasinoHud.Enabled = true` toutes les 0,3 s (il ne connaît que l'arcade et les cartes) ; Tactics le recoupait toutes les 0,25 s. Les écrans du Rubis ne sont pas touchés : leur fond opaque recouvre le HUD | Dans `SapphireTacticsClient` seulement : le cadre `CasinoHud.Racine` est masqué (`Visible = false`) au lieu de couper le ScreenGui, puis rétabli à la fermeture. Archive `SapphireTacticsClient_AvantCorrectifHud`. Version 378 | ✅ 09/12/2026 en Play : HUD invisible sur 40 échantillons (tutoriel + partie), rétabli après fermeture |

## Azure Network (14/12/2026)

| N° | Symptôme | Cause | Correction | Test |
|---|---|---|---|---|
| B-12 | Le menu commun de l'Aile **plantait à l'ouverture de la borne** Azure Network (`ClientAilePrestigeJeux:256`, concaténation d'une valeur nil) | `AzureNetworkConfig` ne fournissait pas `InfoCarte`, attendue par le menu commun. Défaut antérieur à l'étape 7c | `C.InfoCarte(D)` ajoutée dans `AzureNetworkConfig` (archive `AzureNetworkConfig_AvantEtape7c`). Client commun non modifié. Version 415 | ✅ 14/12/2026 en Play : menu ouvert pour Normal, Expert et Hyper, sans erreur |
| B-13 | Pendant l'étape 7c : bouton « Poser » illisible, numéro du diagnostic invisible, astuce et message masquant la grille, zones tactiles de 29 à 40 points, chevauchement au 667×375 | Défauts de la nouvelle interface trouvés en test | Corrigés avant la sauvegarde (voir [[Azure Network - Étape 7 (interface et commandes)]], section 6) | ✅ Revérifiés en Play et par `simulerEcran` |

| B-14 | Texte de l'étoile 4 qui déborde dans le menu (K-21) ; ligne RECORD du menu qui calculait une précision absente d'Azure Network dès qu'un record existait | Texte trop long ; `TexteRecord` absent de la Config | Texte raccourci (règle inchangée) et `C.TexteRecord` ajoutée (archive `AzureNetworkConfig_AvantEtape7Correctifs`). Version 417 | ✅ 14/12/2026 en Play : 325 px sur 392 ; menu rouvert après une victoire, ligne correcte |
| B-15 | Aperçu d'un conduit d'une seule case invisible (K-23) | Brin de 2 studs masqué par la tour | `Flux.Fantome` : trait au sol et arc (archive `Flux_AvantEtape7Correctifs`) | ✅ capture 16 |
| B-16 | Titre « AZURE NETWORK » sous les boutons Roblox ; libellés des compteurs coupés sur téléphone | Écran commun sans marge pour la barre du haut ; pastilles étroites | `Interface` : colonne de gauche sous la barre, libellés courts en mode colonnes (archive `Interface_AvantEtape7Correctifs`) | ✅ position mesurée ; `TextFits` vrai sur Galaxy A06 |
| B-17 | Losange du bilan Azure Network toujours à « - » (K-22) | `res.note` absente du résultat d'Azure | `C.Note` (barème validé D-59) et `note` dans `AzureNetwork.Resultat` (archives `*_AvantEtapeProgressionD58`) | ✅ captures 11 et 14 (`Progression D-58`) |
| B-18 | Chiffres de rangées 1 et 3 cachés sur iPad (K-26) ; ligne de record du menu qui débordait sur téléphone | Pastilles voisines dessinées devant ; ligne « meilleur temps … » trop longue | `Monde` : rangées écartées du bord (archive `Monde_AvantEtapeCorrectifK26`) ; `TexteRecord` raccourcie | ✅ captures 10 et 12 |
| B-19 | Plateau Azure Network non construit pendant un essai (erreur `ZIndexOffset is not a valid member of BillboardGui`) | Erreur introduite par la première version de la correction K-26 (propriété inexistante) | Ligne retirée dans la même session, avant la sauvegarde ; jamais sauvegardée | ✅ plateau construit et affiché sur iPad (capture 10) ; console de cette session non relue |
| B-20 | Vitrine publique des compagnons écrivable depuis un profil de test (K-27) | `sauverVitrine` sans garde | Garde sur les marques de test (archive `Compagnons_AvantEtapeProgressionD58`) | ⚠️ vérifié par lecture du code |

## Économie V2 (01/12/2026)

| N° | Symptôme | Cause | Correction | Test |
|---|---|---|---|---|
| B-20 | L'heure néon était souvent sans effet | Bonus appliqué avant le maximum de catégorie | Appliqué après le maximum, avant le rendement | ✅ Ligne néon visible dans l'interface |
| B-21 | Coffres : double versement possible, ou coffre marqué ouvert sans versement | Pas de verrou ; marque posée avant le paiement | `Recompenses.OuvrirCoffre` avec verrou ; marque après un versement réussi | ✅ 5 ouvertures simultanées = 1 versement |
| B-22 | Un abandon d'arcade donnait une récompense partielle | Ancienne règle | Abandon = 0 | ⚠️ La passerelle de test ne trouve plus de borne : non testé en vraie partie |
| B-23 | Cartes à plusieurs : gains sans vraiment jouer | Pas de minimum de coups | 3 coups joués soi-même minimum (`p.coups`) et 30 s | ⚠️ Non testé à plusieurs |
| B-24 | La fortune cumulée augmentait avec les remboursements et les tests | Aucun filtrage | Types Test, Remboursement, Restauration et Admin exclus | ✅ |
| B-25 | `EtatRendement` créait `d.Rendement` sur le vrai profil à la simple lecture | Écriture lors d'une lecture | Lecture seule | ✅ |
| B-26 | Erreur de documentation : une défaite aux cartes solo « rapportait 250 » | Erreur d'analyse de Claude dans l'audit | Corrigée dans la doc V2 : seules les victoires paient | ✅ |

## Salon Rubis (30/11 et 01/12/2026)

| N° | Symptôme | Cause | Correction | Test |
|---|---|---|---|---|
| B-30 | Commandes envoyées trop vite au serveur | Pas de limite de débit | Limite sur `RF_Commande` : 15 par 2 s | ✅ Audit du 01/12 |
| B-31 | Changement d'appareil (PC, mobile) pendant l'épreuve | Moteur d'épreuve non prévenu | `ER:majAppareil` | ✅ Audit du 01/12 |
| B-32 | Passerelle de test : `prismEtat` en erreur sans énigme | Cas non géré | Garde ajoutée | ✅ |
| B-33 | Ruby Pulse : précision faussée par les appuis dans le vide ; martelage possible | Règles trop permissives | Appuis hors tolérance comptés ; martelage = partie invalide | ✅ Revue `_AvantRevue` |
| B-34 | Boutique : la liste remontait en haut après Équiper ou Retirer | Reconstruction de la liste | Position de défilement conservée (`_AvantDefilementBoutique`) | ⚠️ Non revérifié |

## Interface générale (avant le 22/11/2026, dates inconnues)

| N° | Symptôme | Correction | Test |
|---|---|---|---|
| B-40 | Les boutons du HUD (REBIRTH, INDEX, QUESTS…) ne marchaient plus après une réapparition | `ClientSignauxHud` : signaux rangés dans un ScreenGui jamais réinitialisé | ⚠️ |
| B-41 | Joueurs coincés dans les ascenseurs mobiles | Ascenseurs par téléportation (`AscenseursTeleport`) ; anciens ascenseurs rangés | ⚠️ |
| B-42 | Lumières ignorées par le moteur (plus de 64) | `InitLumieres` et `GestionLumieres`, étiquettes `LumiereCasino` et `LumiereNuit` | ⚠️ |
| B-43 | Ancien défaut de construction : des blocs transformés en cylindres | Table d'options partagée entre plusieurs pièces : toujours la copier | ⚠️ |
| B-44 | Animation figée | Angle non borné : utiliser `(t * vitesse) % (2π)` | ⚠️ |

## Outils (MCP et Luau)

| N° | Problème | Solution |
|---|---|---|
| B-50 | Le saut de ligne en tête d'une chaîne `[==[` supprimait un caractère | Corrigé dans le script de génération |
| B-51 | `]]` dans `[[...]]` cassait l'analyse | Utiliser `[=[ ... ]=]` |
| B-52 | Modifier une table renvoyée par une BindableFunction était sans effet (copie) | Passer par les fonctions du module |
| B-53 | Expiration des appels longs et échecs du classificateur | Travail asynchrone (`task.spawn` et `_G`) |
