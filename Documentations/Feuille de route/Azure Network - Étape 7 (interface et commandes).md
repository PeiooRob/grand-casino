---
type: feuille-de-route
statut: en-cours
maj: 2026-12-14
source: messages du propriétaire du 14/12/2026 (D-54, D-55) ; travaux de Claude Code dans Studio et dans le dépôt
tags: [grand-casino, feuille-de-route, azure-network, zone/salon-saphir, interface]
---

# Azure Network — Étape 7 (interface et commandes)

✅ Plan et modification J2-2 validés le 14/12/2026 ([[Décisions validées]], D-55). Étapes **7a et 7b faites** ; **7c et 7d attendent l'accord** du propriétaire.

## 1. Découpage validé

| Sous-étape | Contenu | État |
|---|---|---|
| 7a | Modification J2-2 du client commun, socle du client Azure (cycle de vie, caméra, sélection, commandes) | ✅ faite |
| 7b | Maquettes HTML de l'interface, sur la vraie capture de la table 404 | ✅ faite, **à valider** |
| 7c | Interface réelle dans Studio, prédiction client et correction en cas de refus, transition d'entrée, diagnostic | ⏸ sur accord |
| 7d | Animations et effets (énergie, phares, réussite, surcharge, transitions Hyper), tests complets | ⏸ sur accord |

## 2. Étape 7a : ce qui a été modifié

**Client commun `StarterPlayerScripts.ClientAilePrestigeJeux`**
- Archive : `ServerStorage.AncienneVersionScripts.ClientAilePrestigeJeux_AvantEtape7` (désactivée, FNV `f584e949`).
- Retouche A : `azure` ajouté à la condition qui masque le HUD pendant une partie (comme `tactics`).
- Retouche B : exception de **test** pour charger un jeu non actif. Elle vaut seulement si `j.id == "AzureNetwork"`, `RunService:IsStudio()` et `workspace:GetAttribute("AzureNetworkTest") == true`. En production ou sans l'attribut, rien ne change, et aucun autre jeu n'est concerné.
- Nouvelle version : 950 lignes, 52 499 octets, FNV `17cd178f`.

**Module `ReplicatedStorage.AilePrestige.AzureNetworkClient` (init)**
- Archive : `AncienneVersionScripts.AzureNetworkClient_AvantEtape7` (FNV `0f9746a3`).
- Contenu :
  - cycle de vie sur le modèle de Sapphire Tactics : HUD et autres interfaces masqués, flou de profondeur coupé, caméra scriptée, tout est restauré à la fermeture, avec des filets de sécurité ;
  - envoi d'**intentions** au serveur (le serveur reste seul juge) ;
  - sélection par pointage (plan du plateau, sans lancer de rayon) ;
  - zoom limité (0,72), recentrage, désélection ;
  - caméra `CalculerCadrage` : plus petit champ de vision (50 à 64°) qui fait tenir toute la grille et ses pastilles entre 11 % et 87 % de la hauteur de l'écran, caméra gardée sous le plafond de l'Observatoire ;
  - commandes (Input Action System, contexte `AzureNetworkCommandes`) : clavier, manette, tactile, molette et pincement ;
  - passerelle de test `ReplicatedStorage.ANTest` (Studio seulement).
- Version actuelle : 531 lignes, 23 137 octets, FNV `5b8e56b5` (identique dans Studio et dans `Scripts/`).

## 3. Étape 7a : tests

✅ **Testé en Play dans Studio**, avec un profil isolé et l'économie simulée (« registre ») :
- ouverture de la borne, partie normale 5×5 puis Hyper 7×7 ;
- pose par sélection, jauge, refus `fixe` sur une inversion interdite, annulation, retrait, refus `lien_inconnu` ;
- pointage, zoom, curseur et recentrage ;
- fermeture : caméra, champ de vision, HUD et personnage restaurés, contexte d'entrées détruit, aucun reste ; 3 ouvertures successives ; réapparition du personnage en pleine partie ;
- non-régression : Ruby Pulse, Ruby Prism, Crimson Code, Sapphire Tactics et l'Épreuve du Rubis ouverts, lancés et fermés sans défaut. La cinématique d'éveil du Rubis s'est déclenchée à cause des 15 étoiles du profil de test, pas à cause de J2-2 ;
- données : 0 écriture réelle simulée ; photo du vrai profil restaurée, 0 différence.

✅ **Vérifié par calcul** (formats 1920×1080, 844×390, 1024×768 et 1215×764) : grille et pastilles entre 13 et 85 % de la hauteur ; champ de vision de 57 à 58° ; caméra sous le plafond.

⚠️ **Non testé :**
- le nouveau cadrage en Play après sa réinstallation (seulement calculé, plus la capture de fond des maquettes) ;
- les commandes au vrai clavier, à la manette et sur téléphone : seuls des appels directs ont été faits ;
- la prédiction client et sa correction en cas de refus, prévues en 7c ;
- la transition d'entrée, prévue en 7c.

## 4. Étape 7b : maquettes HTML

Dossier `Assets/UI/Azure Network/maquettes/` :
- `index.html` : sommaire ;
- `build.py` : source unique (les pages .html sont générées) ;
- `rendus/` : images de contrôle produites par Chrome sans fenêtre.

Fond : `fond_table_v404.jpg`, vraie capture prise avec la caméra de jeu de 7a. Elle est ajustée à la hauteur pour garder les marges réelles de la caméra ; ses bords latéraux sont complétés par la même capture floutée.

| Page | Écran |
|---|---|
| 1 | PC, partie normale (Expert) |
| 2 | PC, Hyper (phase 2/3, temps faible, prochaine avarie) |
| 3 | Téléphone paysage (844 × 390) |
| 4 | Sélection et conduit fantôme avec son coût |
| 5 | Erreur de connexion (faille) |
| 6 | Réussite |
| 7 | Transition de phase Hyper (avarie) |
| 8 | Diagnostic ouvert |

Pictogrammes tracés à la main dans `build.py` : aucun pack d'icônes, aucune image tierce, aucun emoji. Les données affichées sont des exemples.

## 5. À présenter avant 7c

- Retouche du serveur, **dans le module AzureNetwork seulement**, pour que le chronomètre (Expert et Hyper) ne compte pas la transition d'entrée.
- Diagnostic sur F (Tab est réservée par Roblox) et sur une touche manette, à ajouter aux commandes.
- Bouton QUITTER : utiliser celui de l'interface Azure et masquer celui du client commun, comme `cacherQuitter` dans Sapphire Tactics. **À vérifier :** si cela demande une modification du client commun, elle sera présentée d'abord (D-55).
- E6-2 : pastilles 3D adaptées à la taille de l'écran.
- Recommencer : deux appuis en 2 s (provisoire), à confirmer.
