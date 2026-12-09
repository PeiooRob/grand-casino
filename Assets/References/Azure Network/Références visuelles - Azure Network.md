---
type: reference-visuelle
statut: valide
maj: 2026-12-09
source: images fournies par le propriétaire le 09/12/2026 à 17 h 56
tags: [grand-casino, assets, reference, zone/salon-saphir, azure-network]
---

# Références visuelles — Azure Network

Retour : [[Azure Network]] · Plan : [[Azure Network - Plan de réalisation]] · Décision : D-44 dans [[Décisions validées]]

> [!important] Consigne du propriétaire (09/12/2026)
> **S'inspirer** de l'ambiance de ces images : cristaux lumineux, flux d'énergie, table holographique, détails futuristes luxueux.
> **Ne pas les reproduire à l'identique.** Adapter leur style à GRAND CASINO, au Salon Saphir et aux capacités de Roblox Studio.
> **Priorités : lisibilité du jeu, fluidité, compatibilité avec les téléphones.**

> [!warning] Droits
> Certaines images semblent être des captures ou des illustrations de tiers. Elles servent de **références internes uniquement**. Ne les utiliser ni dans le jeu, ni comme texture, ni dans un support public.
> **Gardées en local uniquement** (décision D-46) : le `.gitignore` exclut les images de `Assets/References/` de GitHub. Cette note, elle, est versionnée.

## AN-ref-01 — Tables holographiques
![[AN-ref-01 Tables holographiques.png]]

**À retenir :**
- Marine nuit et filets d'or. Plateformes octogonales bordées d'or.
- Cristal central sur un socle circulaire, c'est-à-dire un nœud principal qui attire le regard.
- **Chevrons lumineux le long des chemins pour montrer le sens du flux.** C'est la solution retenue pour la direction des conduits.
- Pastilles rondes or et bleu aux jonctions, comme des relais.
- Vue en 3/4 plongeante, proche de la caméra prévue.

**À ne pas reprendre :**
- Plantes, quatre tables séparées, densité de détails. Sur téléphone, c'est trop chargé.

## AN-ref-02 — Flux isométriques
![[AN-ref-02 Flux isometriques.png]]

**À retenir :**
- **Lisibilité :** traits fins et lumineux sur un fond très sombre.
- Tracés **orthogonaux** avec de petits repères aux coudes. C'est la même géométrie que la grille d'Azure Network.
- Cibles = cristaux colorés posés sur des **anneaux lumineux** au sol.
- Obélisques de cristal sombres, qui ressemblent à des relais.

**À adapter :**
- Ici, chaque circuit a sa couleur. Chez nous, les flux se rejoignent : on garde **une seule couleur de flux (azur)**. La quantité se lit à l'épaisseur (1 ou 2 brins) et aux chiffres. Le rouge et l'ambre sont réservés aux alertes.
- Ici, les traits se croisent librement. Chez nous, le croisement n'est permis **que sur un échangeur**.

## AN-ref-03 — Faisceaux et cristaux
![[AN-ref-03 Faisceaux et cristaux.png]]

**À retenir :**
- **Halo intense à la source.** Le générateur « rayonne ».
- Relais en **cristaux taillés** au milieu des faisceaux.
- Récepteurs qui **s'épanouissent** quand ils sont alimentés : le phare s'ouvre et s'illumine.
- Petit compteur rond dans un coin, comme le badge de matériel.

**À adapter :**
- Ici, les faisceaux sont en diagonale. Chez nous, ils restent horizontaux et verticaux.
- Fond rouge et violet très chargé : pour le Salon Saphir, on garde marine, or et azur.
- L'éclat est fort. On le limite pour éviter l'éblouissement déjà vu dans Sapphire Tactics (B-05).

## Traduction pour Roblox (synthèse)

| Idée des références | Réalisation prévue dans Roblox |
|---|---|
| Flux lumineux animés | `Beam` entre deux `Attachment`, texture de chevrons qui défile (`TextureSpeed`). C'est animé par le moteur, sans code à chaque image |
| Quantité du flux | 1 brin (simple) ou 2 brins parallèles (double), chiffre au milieu du conduit |
| Cristaux lumineux | Pièces `Neon` ou `Glass` taillées en facettes, peu nombreuses, sans vraie lumière |
| Table holographique | Plateau de marbre nuit, grille or, léger voile de verre bleuté. Construit localement comme la table de Sapphire Tactics |
| Ambiance luxueuse | Filets d'or, socles octogonaux, typographie et couleurs du thème Saphir (`Salons.Saphir.theme`) |
| Lueur générale | Surfaces `Neon` au lieu de `PointLight` (limite d'environ 64 lumières, étiquette `LumiereCasino` si une vraie lumière est indispensable) |
