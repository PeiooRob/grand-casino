---
type: bug
statut: verifie
maj: 2026-12-09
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
