-- AscenseursConfig (J2 D-77, J3) : parametres des ascenseurs collectifs (option C), valides par le proprietaire (D-76).
-- Partage par le serveur (AscenseursCabines et son Ordonnanceur) et les clients (ClientAscenseursCabines, J3).
return {
	-- valeurs validees (D-76)
	ANNONCE = 2.5, -- annonce du depart apres le premier choix (jamais relancee)
	TRAJET_BASE = 1.5, -- trajet : 1,5 s + 0,6 s par etage
	TRAJET_ETAGE = 0.6,
	CAPACITE = 9, -- places par cabine (3 x 3)
	INACTIF_AVERT = 45, -- avertissement d'inactivite dans une cabine
	INACTIF_MAX = 60, -- puis placement doux sur le palier
	VIBRATION = { amplitude = 0.03, duree = 0.4 }, -- client (J3), coupee si la reduction des mouvements est active

	-- portes et arrivees
	PORTES_ANIM = 0.8, -- ouverture ou fermeture
	OUVERT_VIDE = 8, -- portes ouvertes sur une cabine vide avant de se refermer
	OUVERT_ARRIVEE = 4, -- portes ouvertes au moins 4 s apres une arrivee
	DELAI_REFERMETURE = 1.0, -- apres une reouverture, avant une nouvelle fermeture
	REOUVERTURES_MAX = 2, -- puis le joueur du seuil est replace hors du passage
	ANTI_BLOCAGE = 10, -- pendant 10 s, ce joueur ne provoque plus de reouverture
	ATTENTE_ARRIVEE_MAX = 4, -- cabine d'arrivee indisponible : 4 s au plus, puis le palier
	MARGE_SECOURS = 6, -- chien de garde : echeance d'un trajet = duree + 4 + 6 s

	-- cabines de transit (reserve dynamique)
	TRANSIT_INITIAUX = 4, -- construits d'avance, par ascenseur
	TRANSIT_MAX = 24, -- plafond par ascenseur (5 cabines x 4 destinations + 4 de marge)
	TRANSIT_GARDE = 60, -- un transit supplementaire libre depuis 60 s est retire

	-- demandes
	DEMANDE_MIN = 0.3, -- entre deux demandes d'un joueur
	CHANGEMENTS_MAX = 10, -- changements de destination par entree en cabine

	-- client (J3) : sons des bibliotheques sous licence de Roblox (APM Music, Pro Sound Effects), volumes sous la musique
	SONS = {
		carillon = { id = "rbxassetid://1840084286", volume = 0.32, distance = 45 }, -- APM « Musical Doorbell (d) »
		moteur = { id = "rbxassetid://9125446543", volume = 0.10, vitesse = 0.75 }, -- PSE « Command Room Tone… Hum 1 »
		choix = { id = "rbxassetid://9114213189", volume = 0.22, debut = 0, duree = 0.18 }, -- PSE « Dvd Player Button 2 »
	},
	TABLEAU_DISTANCE = 12, -- le tableau mural n'est dessine qu'a moins de 12 studs
	ARRIVEE_FLECHE = { avant = 2.5, apres = 3.5 }, -- fleche d'arrivee du palier autour de l'instant d'arrivee

	NIVEAU_MAX = 4,
	HAUTEUR = 20,
	PERIODE = 0.1, -- pas du serveur
	FILET_PERIODE = 0.5, -- filet de securite
}
