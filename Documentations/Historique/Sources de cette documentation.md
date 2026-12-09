---
type: historique
statut: verifie
maj: 2026-12-09
source: Rédaction du 09/12/2026
tags: [grand-casino, historique]
---

# Sources de cette documentation

Retour : [[Accueil]].

Cette note explique **d'où vient chaque information**. Elle permet de juger sa fiabilité.

## Sources lues directement le 09/12/2026 ✅

Toutes ont été lues **en lecture seule** dans Roblox Studio, sans aucune modification :
- inventaire complet de `ServerScriptService`, `ReplicatedStorage` et `StarterPlayerScripts` (noms, types, nombre de lignes, commentaires d'en-tête) ;
- `ReplicatedStorage.CasinoConfig` (517 lignes) et `ReplicatedStorage.EconomieConfig` (202 lignes), en entier ;
- `ServerStorage.DOC_ArchitectureAilePrestige`, `ServerStorage.DOC_EconomieGrandCasino_V2` et `ServerStorage.NOTES_IdeesFutures`, en entier ;
- configurations des salons (`Salons.Rubis`, `Salons.Saphir`) et des jeux (Ruby Pulse, Ruby Prism, Crimson Code, Épreuve Rubis, Sapphire Tactics, Azure Network, Sapphire Control, Épreuve Saphir) ;
- `ServerScriptService.Profils`, lignes 1 à 90 (profil par défaut, DataStore, verrou) ;
- arborescence de `Workspace` (dossiers principaux) et de `ServerStorage` ;
- liste des 105 scripts archivés, avec leurs suffixes.

## Sources de travail de Claude (dossier temporaire) ✅ / ⚠️

Ces sources ne sont pas dans le dépôt et peuvent disparaître :
- note de conception de Sapphire Tactics (01/12/2026). Certaines valeurs ont été modifiées ensuite : la config lue dans Studio fait foi ;
- note de reprise de Sapphire Tactics (01/12/2026, v373) ;
- référence de test avant l'architecture commune (01/12/2026) ;
- brouillons des documents DOC_ ;
- dates des fichiers et des captures de travail (22/11 au 01/12/2026), qui servent à dater le journal.

## Résumé de conversation ⚠️

La conversation de travail est longue. Elle a été **résumée automatiquement**, ce qui est une perte d'information. Le résumé conserve :
- les règles permanentes et les décisions du propriétaire ;
- les grandes lignes de l'Économie V2 et de Sapphire Tactics ;
- les erreurs corrigées.

**Le texte intégral des échanges antérieurs au 01/12/2026 n'est plus disponible.** Les décisions de cette période ne sont connues qu'à travers les notes Studio et le résumé.

## Ce qui manque

Voir la section « Informations manquantes » du compte rendu du 09/12/2026, reprise ici :
- dates et contenu exact du travail **avant le 22/11/2026** (étapes 1 à 3 et 9 de l'économie, phase 3 des compagnons) ;
- texte intégral des **cahiers des charges** du propriétaire (Économie V2, Sapphire Tactics) et des **3 images de référence** de Tactics ;
- résultat de la **simulation « Remparts »** ;
- numéros de sauvegarde antérieurs à v363 ;
- contenu détaillé non relu de certains scripts (Compagnons, Evenements, PodiumsClassements, Zones, SceneGeneration) ;
- images de travail (plans, captures) : non copiées dans `Assets` ;
- état réel des points de test historiques et des emplacements « à programmer » de l'aile.
