-- Salon Rubis : configuration du salon (lue par le registre de l'Aile Prestige).
-- Les regles, etoiles, difficultes et montants de chaque jeu restent dans leurs propres configurations
-- (RubyPulseConfig, RubyPrismConfig, CrimsonCodeConfig, EpreuveRubisConfig) : rien n'est recopie ici.
return {
	id = "Rubis",
	nom = "Salon Rubis",
	ordre = 1,
	acces = { niveau = 15, prestige = 1 },
	heritage = true,        -- les joueurs qui ont deja joue au Rubis gardent l'acces (portes programmees apres coup)
	etoilesParJeu = 5,
	jeux = {
		{ id = "RubyPulse", config = "RubyPulseConfig", client = "RubyPulseClient", statut = "actif" },
		{ id = "RubyPrism", config = "RubyPrismConfig", client = "RubyPrismClient", statut = "actif" },
		{ id = "CrimsonCode", config = "CrimsonCodeConfig", client = "CrimsonCodeClient", statut = "actif" },
	},
	epreuve = { id = "EpreuveRubis", config = "EpreuveRubisConfig", client = "EpreuveRubisClient", statut = "actif" },
	maitrise = { titre = "Maître Rubis", objet = "aura_rubis" },
	attributs = "Rubis",    -- RubisEtoiles, RubisDetail, RubisEveil, RubisMaitre ... (lus par ClientSanctuaireRubis)
	monde = {
		volume = { x0 = -256, x1 = -170, z0 = 118, z1 = 158.2, y0 = -2, y1 = 24 },
		retour = Vector3.new(-213, 3.2, 166), regard = Vector3.new(0, 0, 1),
		porte = "Porte_Rubis",
	},
	theme = {
		principal = Color3.fromRGB(200, 20, 60), sombre = Color3.fromRGB(70, 8, 24),
		clair = Color3.fromRGB(255, 110, 140), accent = Color3.fromRGB(214, 172, 84),
	},
}
