-- AzureNetworkConfig : reglages PARTAGES d'Azure Network (Salon Saphir, Aile Prestige) - PREPARATION.
-- Jeu NON PROGRAMME : identite, sauvegarde, difficultes, etoiles (provisoires) et recompenses seulement.
local C = {}

C.ID = "AzureNetwork"           -- sauvegarde : AilePrestige.Saphir.AzureNetwork
C.SALON = "Saphir"
C.ATTRIBUT_BORNE = "AZURE_NETWORK"      -- = attribut JeuPrevu des bornes de l'Observatoire des Flux
C.JEU_STATS = "azurenetwork"
C.TITRE = "AZURE NETWORK"
C.SOUS_TITRE = "Observatoire des Flux  ·  Salon Saphir  ·  Solo"
C.TALENT = "LOGIQUE"
C.STATUT = "a_programmer"

C.DIFFICULTES = {
	{ id = "normal", nom = "NORMAL", texte = "Relier les premiers nœuds d'énergie", couleur = Color3.fromRGB(140, 235, 255) },
	{ id = "avance", nom = "AVANCÉ", texte = "Flux croisés et relais", couleur = Color3.fromRGB(70, 220, 255) },
	{ id = "expert", nom = "EXPERT", texte = "Générateurs multiples, pertes d'énergie", couleur = Color3.fromRGB(40, 150, 240) },
	{ id = "hyper", nom = "HYPER", texte = "Trois réseaux d'affilée, chrono serré", couleur = Color3.fromRGB(242, 208, 128) },
}

C.ETOILES = {
	{ texte = "Rétablir un réseau Normal ou plus", credits = 500, xp = 200 },
	{ texte = "Rétablir un réseau Avancé ou plus", credits = 1000, xp = 300 },
	{ texte = "Rétablir un réseau Expert ou Hyper", credits = 1800, xp = 500 },
	{ texte = "Expert ou Hyper : connexions de référence", credits = 3000, xp = 750 },
	{ texte = "Hyper : trois réseaux d'affilée en moins de 8 min", credits = 4800, xp = 1200 },
}

C.RECORD = { valeur = "score", sens = "max", unite = "points", secondaires = { "temps", "connexions" } }

return C
