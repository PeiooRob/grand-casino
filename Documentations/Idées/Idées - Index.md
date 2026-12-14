---
type: idee
statut: propose
maj: 2026-12-14
source: NOTES_IdeesFutures, EconomieConfig (propositions), comptes rendus
tags: [grand-casino, idee, statut/propose]
---

# Idées — Index

Retour : [[Accueil]].

> [!caution] Statut 💡
> **Rien de ce qui figure dans ce dossier n'est validé.** Une idée ne passe dans [[Décisions validées]] qu'avec l'accord explicite du propriétaire, et elle est alors datée. Quand une idée est validée ou abandonnée, on la **barre** ici (`~~texte~~`) avec la date et un lien vers la décision. On ne la supprime pas.

## Par thème

| Note | Contenu |
|---|---|
| [[Idées - Compagnons]] | 11 idées notées le 22/11/2026 (week-end XP ×2, compagnons de Noël, modèles 3D, badges, missions, mode photo…) |
| [[Idées - Aile Prestige]] | Défis quotidiens, indices en Crédits, salons suivants, Salle du Trône, Crown Trials… |
| [[Idées - Économie et boutique]] | Boutique élargie, immobilier, Prestige V2, XP au plafond… |
| [[Idées - Technique et confort]] | Export des scripts vers GitHub, images dans Assets, confort d'interface… |

## Les idées les plus avancées (préparation déjà faite)

- **Azure Network, Sapphire Control, Cœur de Saphir** : configurations prêtes, mais **ne pas commencer** sans demande (D-21). Voir [[Salon Saphir]].
- **Progression obligatoire des difficultés dans tous les jeux de l'Aile** (14/12/2026) : règle validée pour Azure Network seulement (D-58), programmée le 14/12/2026 (D-59) avec un module réutilisable (`ProgressionDifficultes` : il suffira d'ajouter `CONFIG.PROGRESSION` à un jeu) ; sa généralisation (Ruby Pulse, Ruby Prism, Crimson Code, Sapphire Tactics, puis Sapphire Control) est **à étudier**. Points ouverts : définition d'une « victoire » propre à chaque jeu, préservation des acquis par lecture des records existants, protection du Salon Rubis. Voir [[Azure Network]], section 7 bis.
- **Azure Network, étape 7 bis : ergonomie et compréhension** (proposée le 14/12/2026, ~~en attente d'accord~~ **validée le 14/12/2026 (D-62)** et réalisée, version 431 : voir [[Décisions validées]] ; reste une idée ici seulement pour l'historique) : sélection de toute la tour (rayon réel, tolérance, survol et sélection visibles) ; badges par rôle (générateur hexagone or « disponible / production », relais losange saphir avec ports, phare rond azur avec anneau « reçu / demande ») ; légende des rôles ; destinations compatibles, aperçu du conduit, coût réel simple et double, conséquences avant la pose ; état du réseau en direct et phrase cause ; assistance réduite avec la difficulté ; téléphone (carte de pose confirmée) et manette (curseur aimanté, LB / RB) ; vue énergie et bilan global. Règles, cartes, équilibrage, récompenses et progression inchangés. Maquettes : `Assets/UI/Azure Network/maquettes-7bis/`.
- **Azure Network, étape 8 : tutoriel interactif** (proposé le 14/12/2026, ~~**en attente d'accord**~~ **validé (D-64) et réalisé**, versions 436 et 437 ; reste ici pour l'historique ; demande du propriétaire : D-63) : carte d'accueil refusable à la première découverte ; six étapes sur le vrai plateau 3D (découverte, première connexion, simple ou double, relais facultatif, erreurs et matériel avec diagnostic, mise en pratique) ; carte de consigne à gauche avec barre de progression, « Recommencer l'étape », « Passer l'étape », « Quitter le tutoriel » ; main fantôme qui montre le geste puis s'efface ; bouton Indice (règle, jamais un conduit) à l'étape 6 ; animation finale réutilisant la vague de victoire ; aucune récompense. Technique : module client `AzureNetworkClient.Tutoriel` et serveur simulé côté client. Mémorisation : option A (champ `Tuto` existant) recommandée, option B (`TutoFini`) non recommandée. Pistes supplémentaires : cartes d'introduction des règles avancées (échangeur, pertes, nœud instable, avaries) à leur première rencontre ; écran « Règles » ; rejouer une seule étape. Maquettes : `Assets/UI/Azure Network/maquettes-8/`.
- **Azure Network, propositions issues de l'étape 8** (14/12/2026, **non validées**, à présenter) : (1) client commun : « Jouer directement » qui lance aussitôt une partie Normal, et bouton « RÈGLES » dans le menu de la borne ; (2) serveur : délai ou message de `MENU_INACTIF` adapté pendant un tutoriel (aujourd'hui contourné côté client, B-54) ; (3) sélection plus facile des conduits d'une case (K-32) ; (4) rejouer une étape précise du tutoriel (reporté, D-64).
- **Prestige V2, raretés, immobilier** : tables documentées dans `EconomieConfig`, non activées. Voir [[Propositions économiques non activées]].
