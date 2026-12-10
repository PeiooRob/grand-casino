-- AzureNetworkConfig : reglages PARTAGES d'Azure Network (Salon Saphir, Aile Prestige).
-- Etape 5 du plan (10/12/2026) : difficultes, etoiles, bareme et reglages definitifs de la premiere version.
-- Les montants des etoiles sont INCHANGES (D-42, AN-8). Le jeu reste INVISIBLE tant que STATUT ~= "actif" (etape 12).
-- Archive de la version precedente : ServerStorage.AncienneVersionScripts.AzureNetworkConfig_AvantAzureNetwork.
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
	{ id = "avance", nom = "AVANCÉ", texte = "Flux croisés, relais et échangeurs", couleur = Color3.fromRGB(70, 220, 255) },
	{ id = "expert", nom = "EXPERT", texte = "Pertes d'énergie et nœuds instables", couleur = Color3.fromRGB(40, 150, 240) },
	{ id = "hyper", nom = "HYPER", texte = "Trois phases, avaries annoncées, 12 min", couleur = Color3.fromRGB(242, 208, 128) },
}

C.ETOILES = {
	{ texte = "Rétablir un réseau Normal ou plus", credits = 500, xp = 200 },
	{ texte = "Rétablir un réseau Avancé ou plus", credits = 1000, xp = 300 },
	{ texte = "Rétablir un réseau Expert ou Hyper", credits = 1800, xp = 500 },
	{ texte = "Matériel minimal : exact en Expert, écart d'au plus 1 en Hyper", credits = 3000, xp = 750 },
	{ texte = "Hyper : rétablir les trois phases dans le temps imparti", credits = 4800, xp = 1200 },
}

-- record par difficulte : meilleur score ; a part, meilleur temps et plus petit ecart de materiel
C.RECORD = { valeur = "score", sens = "max", unite = "points", secondaires = { "temps", "ecart" } }

-- Reglages du serveur. PROVISOIRES et reglables apres les simulations et les essais reels (D-46, D-47) : limite Hyper, bareme.
C.REGLAGES = {
	QUOTA = 3,                -- modifications autorisees par transition (mode Hyper)
	LIMITE_HYPER = 720,       -- chrono Hyper : 12 min
	TAILLE_RESERVE = 3,       -- cartes preparees a l'avance, par difficulte
	DUREE_MAX = 1800,         -- une partie ne peut pas durer plus de 30 min (toutes difficultes)
	CELEBRATION = 2.5,        -- s apres la victoire avant le bilan
	INTERVALLE_MIN = 0.06,    -- s entre deux intentions acceptees (anti-script)
	TRANCHE_CALCUL = 0.008,   -- s de calcul au plus avant de ceder la main (taches de fond)
	TEMPS_HUMAIN_PAR_ACTION = 0.15, -- reussite plus rapide que 0,15 s par action + 1 s : partie non validee
	ANOMALIES_MAX = 60,       -- intentions malformees au-dela desquelles la partie n'est pas validee
}
-- Bareme PROVISOIRE du score (etape 11 : reglage final)
C.BAREME = {
	base = { normal = 1000, avance = 1500, expert = 2200, hyper = 3000 },
	materielMax = 1500, materielPas = 250, -- 1 500 si materiel minimal, -250 par segment d'ecart
	tempsMax = 1000,                      -- Expert et Hyper seulement
	tRefExpert = 480,                     -- 8 min, ajuste par le facteurTemps de la carte
}
-- Controle de faisabilite (mode Hyper) : principal, puis secours si le principal ne conclut pas (JH-3, 10/12/2026)
C.VERIFICATION = {
	principal = { limiteNoeuds = 400000, capViable = 5000 },
	secours = { limiteNoeuds = 4000000, capViable = 50000 },
}

return C
