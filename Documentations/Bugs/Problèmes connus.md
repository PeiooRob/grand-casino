---
type: bug
statut: a-faire
maj: 2026-12-14
source: NOTES_IdeesFutures, DOC V2, note de reprise, inventaire Studio (09/12/2026)
tags: [grand-casino, bug, statut/a-faire]
---

# Problèmes connus (non résolus)

Retour : [[Bugs - Index]].

| N° | Problème | Gravité | Notes |
|---|---|---|---|
| ~~K-01~~ | ~~Correctifs de Sapphire Tactics non revérifiés en Play~~ | — | ✅ 09/12/2026 : fuite, caméra et HUD revérifiés (HUD corrigé : B-11). Reste le lustre : voir K-17 |
| ~~K-02~~ | ~~Équilibre du scénario « Remparts » inconnu~~ | — | ✅ Simulé le 09/12/2026 : voir [[Sapphire Tactics]] |
| K-03 | La passerelle **`TestArcade` ne trouve plus de borne** | Faible (outil de test) | Empêche de tester l'abandon d'arcade en vraie partie |
| K-04 | **XP nulle au plafond** de 9 000 Crédits par heure | Conception | À étudier (décision D-18) |
| K-05 | Les tranches de rendement à 25 % (fin) et à 10 % sont **inaccessibles** avec le plafond de 9 000 | Conception | Conséquence connue et acceptée du plafond provisoire |
| K-06 | Mur « Meilleurs du salon » (Rubis) : un trait du décor **barre la 2e ligne** | Cosmétique | Défaut d'origine, volontairement **non modifié** (protection du Rubis) |
| K-07 | Ruby Prism : le bouton **Annuler** ne connaît que les coups joués à l'écran | Faible | Le serveur reste la référence |
| K-08 | **Sons non écoutés** : Salon Rubis, Ruby Prism, Crimson Code | À valider | Choisis dans la bibliothèque pendant des tests automatiques |
| K-09 | Écrans communs de l'Aile **aux couleurs du Rubis** pour Sapphire Tactics | Cosmétique | Thème Saphir facultatif |
| K-10 | `DOC_ArchitectureAilePrestige` (Studio) **ne décrit pas Sapphire Tactics** | Documentation | À mettre à jour à la reprise |
| K-11 | Accès total ou de visite du **propriétaire** (`Zones.estProprio`, `AccesAilePrestige`) | À retirer avant publication | Voir [[Checklist avant publication]] |
| K-12 | Crimson Code : longueurs des séquences Expert et Hyper **indicatives** (7 à 10) | Équilibrage | À régler avec de vrais joueurs |
| K-13 | `CasinoConfig.CLASSEMENTS` met `podium = true` pour « collection », mais le hall n'a que 4 podiums | ⚠️ À vérifier | Non relu dans `PodiumsClassements` |
| K-15 | L'outil MCP `execute_luau` **remet le type de caméra** qu'il avait au début de l'appel (message « The execute_luau changed camera type… ») | Outil de test | Pour tester la caméra, déclencher la fermeture avec `task.delay` puis lire l'état dans un appel séparé. Ce n'est pas un bug du jeu |
| ~~K-16~~ | ~~Studio signale « Assistant plugin version changed… »~~ | — | ✅ 09/12/2026 : Studio redémarré par le propriétaire. Nouvelle session MCP, aucun message depuis |
| K-17 | Éblouissement en vue de dessus de Sapphire Tactics (B-05) | Cosmétique | **Contrôle visuel par le propriétaire** : les captures de Claude en Play n'affichent pas la 3D. 13/12/2026 : en **mode édition**, l'outil `screen_capture` affiche bien la 3D (si la fenêtre n'est pas réduite, voir K-20) ; non réessayé en Play |
| K-20 | Les captures `screen_capture` sont **entièrement blanches** quand la fenêtre de Roblox Studio est **réduite** (Studio ne dessine plus la vue) | Outil de test | Trouvé le 13/12/2026. Contournement : restaurer la fenêtre sans lui donner le focus (`ShowWindow`, `SW_SHOWNOACTIVATE`), capturer, puis la réduire de nouveau. Ce n'est pas un bug du jeu |
| K-18 | Azure Network : modules de test et de campagne (`TestsAzureNetwork`, `CampagneAzureNetwork`, `TestsHyper`, `CampagneHyper`) dans `ServerStorage.AzureNetworkDev` ; passerelle `TestAzureNetwork` et attribut `AzureNetworkTest` (Studio uniquement) | Organisation | ✅ 10/12/2026 : `Solveur`, `Generateur`, `Avaries` et `Partie` sont maintenant sous `AilePrestigeJeux.AzureNetwork` (étape 4). Les modules de test restent à retirer avant publication. La passerelle n'est créée que dans Studio ; vérifier que l'attribut `AzureNetworkTest` est absent de `Workspace` avant toute sauvegarde |
| K-19 | Panneau de progression **Rubis** (`ClientAilePrestigeJeux.majPanneaux`) : il additionne les étoiles de **tous** les jeux de l'Aile, Sapphire Tactics compris (et Azure Network plus tard), sur un total de « / 15 » | Moyenne (affichage) | Trouvé le 10/12/2026 en lisant le code (boucle `for _, p in pairs(jeux)`) ; non reproduit à l'écran. Défaut antérieur à Azure Network. **Non corrigé** : le client commun touche le Rubis, qui est protégé. Proposition J2-1 dans [[Azure Network - Étapes 4 et 5 (intégration au moteur)]]. **13/12/2026 : correction reportée** par le propriétaire (J2-1, D-52), entrée conservée |
| ~~K-21~~ | ~~Azure Network : texte de l'étoile 4 qui déborde~~ | — | ✅ 14/12/2026 : texte raccourci, règle inchangée (version 417). Voir B-14 |
| ~~K-22~~ | ~~Azure Network : dans le bilan, le **losange de rang affiche « - »**~~ | Cosmétique | ✅ **Corrigé le 14/12/2026 (version 421, D-59)** : `res.note` fournie par le module Azure (S = réseau optimal, A = +1, B = +2 ou +3, C = au-delà ; « - » en cas d'abandon ou de défaite). Testé : S affiché après un réseau optimal, « - » après un temps écoulé. Historique : cause trouvée. Le bilan commun affiche `res.note` (note en lettres des jeux du Rubis) ; Azure Network n'en fournit pas. Correction possible dans le module Azure seulement, après choix de la note par le propriétaire |
| ~~K-23~~ | ~~Azure Network : conduit fantôme d'une seule case caché par la tour du générateur~~ | — | ✅ 14/12/2026 : trait au sol et arc (version 417). Voir B-15 |
| ~~K-24~~ | ~~Caméra restée en mode scripté après Ruby Pulse~~ | — | ✅ 14/12/2026 : **non reproduite**. C'était la cinématique du Sanctuaire (environ 9 s, déclenchée par un profil de test à 15 étoiles Rubis), qui rend ensuite la caméra normale |
| K-25 | `ReplicatedStorage.ANTest` (passerelle client de test Azure Network) présent en mode édition | Organisation | Studio uniquement ; à retirer avant publication avec K-18 ; s'y ajoute `ServerScriptService.ModeTestStudio` (Studio uniquement, désactivé par défaut) |
| ~~K-26~~ | ~~Azure Network sur iPad : le chiffre de rangée « 1 » est caché par la pastille « max 2 » d'un élément voisin, et « 3 » est en partie masqué~~ | Cosmétique | ✅ **Corrigé le 14/12/2026 (version 421)** : chiffres de rangées écartés du bord ouest (`Monde`). Vérifié au simulateur iPad Pro 13" sur une carte Avancé : rangées 1 à 6 lisibles. Une première tentative (`ZIndexOffset`, propriété absente des BillboardGui) bloquait la construction du plateau : retirée dans la même session (B-19) |
| ~~K-27~~ | ~~Mode test Studio : la vitrine publique des compagnons (`CompagnonVitrine_v1`) n'est pas neutralisée~~ | Faible | ✅ **Corrigé le 14/12/2026 (version 421)** : `Compagnons.sauverVitrine` n'écrit plus rien pour un joueur marqué `CasinoSansSauvegarde`, `CasinoProfilTest` ou `ModeTestStudio`, ni pour un profil portant la marque `ModeTestStudio` (attributs jamais posés en production). ⚠️ Vérifié par lecture du code ; aucune écriture de vitrine n'a été provoquée en test |
| K-28 | Azure Network sur téléphone : la ligne « Relier les premiers nœuds d'énergie » de la carte NORMAL dépasse très légèrement sa zone (`TextFits = false`) une fois agrandie | Cosmétique | Constaté le 14/12/2026 au simulateur Galaxy A06 ; texte entièrement lisible sur la capture ; antérieur à D-58 ; non corrigé |
| K-14 | Le minimum de 60 Crédits de la catégorie « defi » n'est pas imposé dans `JeuxDefis` (récompense proportionnelle) | Connu | Documenté dans la V2, section B |

Quand un problème est résolu : déplacer l'entrée dans [[Bugs - Index]] avec la correction et le test, puis l'inscrire au [[Journal de développement]].
