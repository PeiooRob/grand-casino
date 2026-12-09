-- Salon Saphir : configuration du salon (lue par le registre de l'Aile Prestige).
-- Sapphire Tactics est ACTIF (01/12/2026) ; Azure Network, Sapphire Control et l'epreuve finale ne sont PAS encore programmes :
-- leurs configurations (etoiles, difficultes, recompenses, records) sont pretes dans
-- SapphireTacticsConfig, AzureNetworkConfig, SapphireControlConfig et EpreuveSaphirConfig.
-- Pour activer un jeu : ajouter son module de regles dans ServerScriptService.AilePrestigeJeux (ATTRIBUT = ATTRIBUT_BORNE
-- de sa config), son client <Jeu>Client, puis passer son statut a "actif". Les bornes (attribut JeuPrevu) se branchent seules.
return {
	id = "Saphir",
	nom = "Salon Saphir",
	ordre = 2,
	acces = { niveau = 25, prestige = 1, maitrise = "Rubis" },   -- (niveau 25 OU prestige 1) ET titre Maitre Rubis
	heritage = false,
	etoilesParJeu = 5,
	jeux = {
		{ id = "SapphireTactics", config = "SapphireTacticsConfig", client = "SapphireTacticsClient", statut = "actif", pavillon = "Tactics" },
		{ id = "AzureNetwork", config = "AzureNetworkConfig", client = "AzureNetworkClient", statut = "a_programmer", pavillon = "Network" },
		{ id = "SapphireControl", config = "SapphireControlConfig", client = "SapphireControlClient", statut = "a_programmer", pavillon = "Control" },
	},
	epreuve = { id = "EpreuveSaphir", config = "EpreuveSaphirConfig", client = "EpreuveSaphirClient", statut = "a_programmer" },
	maitrise = { titre = "Maître Saphir", objet = "aura_saphir" },
	attributs = "Saphir",   -- SaphirEtoiles, SaphirDetail, SaphirEveil, SaphirMaitre ...
	monde = {
		volume = { x0 = -256, x1 = -170, z0 = 181.8, z1 = 230, y0 = -2, y1 = 24 },
		retour = Vector3.new(-213, 3.2, 173), regard = Vector3.new(0, 0, -1),
		porte = "Porte_Saphir",
	},
	theme = {
		principal = Color3.fromRGB(36, 96, 230), sombre = Color3.fromRGB(10, 20, 58),
		clair = Color3.fromRGB(170, 210, 255), accent = Color3.fromRGB(214, 172, 84),
	},
}
