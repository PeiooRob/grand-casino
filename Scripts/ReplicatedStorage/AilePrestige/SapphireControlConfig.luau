-- SapphireControlConfig : reglages PARTAGES de Sapphire Control (Salon Saphir, Aile Prestige) - PREPARATION.
-- Jeu NON PROGRAMME : identite, sauvegarde, difficultes, etoiles (provisoires) et recompenses seulement.
local C = {}

C.ID = "SapphireControl"        -- sauvegarde : AilePrestige.Saphir.SapphireControl
C.SALON = "Saphir"
C.ATTRIBUT_BORNE = "SAPPHIRE_CONTROL"   -- = attribut JeuPrevu des bornes de l'Arene de la Sphere
C.JEU_STATS = "sapphirecontrol"
C.TITRE = "SAPPHIRE CONTROL"
C.SOUS_TITRE = "Arène de la Sphère  ·  Salon Saphir  ·  Solo"
C.TALENT = "MAÎTRISE"
C.STATUT = "a_programmer"

C.DIFFICULTES = {
	{ id = "normal", nom = "NORMAL", texte = "Stabiliser la sphère d'énergie", couleur = Color3.fromRGB(160, 190, 255) },
	{ id = "avance", nom = "AVANCÉ", texte = "Anneaux plus rapides, perturbations", couleur = Color3.fromRGB(100, 150, 255) },
	{ id = "expert", nom = "EXPERT", texte = "Trois anneaux indépendants", couleur = Color3.fromRGB(60, 100, 240) },
	{ id = "hyper", nom = "HYPER", texte = "Gyroscope complet, tolérance minimale", couleur = Color3.fromRGB(242, 208, 128) },
}

C.ETOILES = {
	{ texte = "Terminer une partie (40 % de stabilité minimum)", credits = 500, xp = 200 },
	{ texte = "Atteindre 75 000 points", credits = 1000, xp = 300 },
	{ texte = "85 % de stabilité en Avancé ou plus", credits = 1800, xp = 500 },
	{ texte = "Expert ou Hyper : aucune perte de contrôle", credits = 3000, xp = 750 },
	{ texte = "Terminer Hyper avec 92 % de stabilité", credits = 4800, xp = 1200 },
}

C.RECORD = { valeur = "score", sens = "max", unite = "points", secondaires = { "stabilite", "combo" } }

return C
