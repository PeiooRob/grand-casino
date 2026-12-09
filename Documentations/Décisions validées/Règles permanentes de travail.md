---
type: decision
statut: valide
maj: 2026-12-09
source: Règles du propriétaire ; skill « grand-casino-ajout-decor » ; méthode appliquée pendant les sessions de novembre et décembre 2026
tags: [grand-casino, decision, statut/valide]
---

# Règles permanentes de travail

Retour : [[Décisions validées]] · Résumé : [[CLAUDE]].

## 1. Sécurité du projet 🔒

- **Ne rien détruire.**
  - Avant toute modification d'un script, le copier dans `ServerStorage.AncienneVersionScripts`, sous le nom `<Nom>_Avant<Etape>`, avec les attributs `ParentOrigine` et `NomOrigine`.
  - Le décor retiré est **rangé** dans un dossier de `ServerStorage`, jamais supprimé.
- **Ne rien publier.** Sauvegarder la place (« save ») avec une note sobre.
- **Données :**
  - ne jamais réinitialiser un profil ;
  - travailler avec des profils de test isolés (`Profils._isolerTest`) ;
  - ne jamais utiliser le profil réel du propriétaire pour tester ;
  - vérifier après les tests que le profil réel n'a pas changé.
- **Zone de travail :** ne pas modifier les autres bâtiments.
- **Salon Rubis :** toute évolution du moteur commun doit garder le Rubis intact. C'est la priorité absolue.

## 2. Honnêteté des comptes rendus 🔒

- Ne jamais présenter un test fictif ou simulé comme un test réel.
- Toujours séparer : **fait et testé** / **fait mais non testé** / **non testable ici** / **reste à faire**.
- Signaler ses propres erreurs. Exemple : l'audit économique qui a précédé la V2 affirmait à tort qu'une défaite aux cartes rapportait 250 ; c'était le ratio d'une victoire minimale. L'erreur a été corrigée dans la doc V2.
- Comptes rendus en français, courts et sobres.

## 3. Méthode pour ajouter ou retoucher du décor

Elle reprend la skill « grand-casino-ajout-decor » du propriétaire.

1. **Analyser avant de construire.**
   - Lister l'existant avec `GetPartBoundsInBox` et l'inventaire des dossiers de finition, pour éviter les doublons.
   - Attention : les pièces `CanQuery = false` sont ignorées par ces requêtes.
   - Repérer les points d'apparition et garder 5 studs de dégagement.
2. **Construire proprement.**
   - Un dossier dédié et nommé par ajout.
   - `VilleLib` (avec `:Clone()`) et `DecoLib`.
   - Ne jamais partager une table d'options entre plusieurs pièces sans la copier.
   - Décor pur : `CanCollide`, `CanQuery`, `CanTouch` et `CastShadow` à `false`.
   - Peu d'objets, bien placés.
   - Un garde-fou : si le dossier existe déjà, ne pas reconstruire sans accord.
3. **Lumières.**
   - Étiquette `LumiereCasino` ou `LumiereNuit` obligatoire.
   - Préférer le matériau Neon.
   - Éviter l'éblouissement.
   - Pour les angles animés, utiliser `(t * vitesse) % (2π)`.
4. **Vérifier.**
   - Collisions avec `GetPartsInPart`.
   - Passages avec `PathfindingService`, puis un vrai trajet à pied.
   - Garde-fous au bord des vides.
   - Captures de nuit.
5. **Finir.** Arrêter le mode Play, sauvegarder, faire un compte rendu.

## 4. Méthode pour un nouveau système ou mini-jeu

1. Lire la documentation existante : DOC_ dans Studio et ce dépôt.
2. Archiver les scripts qui seront modifiés.
3. Réutiliser l'architecture commune : registre, moteur, configuration. Voir [[Aile Prestige - Architecture technique]].
4. Le serveur décide de tout ; le client n'envoie que des intentions.
5. Faire des **tests réels** en Play, avec des profils isolés et les passerelles de test. Couvrir : victoire, défaite, abandon, limites de temps, triche, double paiement.
6. Vérifier que le Salon Rubis et l'économie ne sont pas affectés.
7. Sauvegarder sans publier. Mettre à jour la documentation (voir [[CLAUDE]], section 4).

## 5. Outils et limites techniques

- Voir [[Tests et passerelles Studio]].
- Long travail : passer par `task.spawn` et des journaux `_G`. Un appel MCP expire après environ 30 s.
- L'identifiant du Studio change : appeler `list_roblox_studios`.

## 6. Organisation conseillée des sessions ⚠️

Recommandation de Claude du 01/12/2026, **non validée formellement** :
- une conversation par grande étape, en s'appuyant sur la documentation ;
- garder le PC allumé, avec l'app Claude et Studio ouverts.
