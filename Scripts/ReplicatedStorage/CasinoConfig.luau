-- CasinoConfig : TOUS les reglages de l'economie du GRAND CASINO (prix, gains, niveaux, VIP...).
-- Modifiez les valeurs ici : le serveur et l'interface les lisent depuis ce seul fichier.
-- Aucun pari, aucune mise, aucun gain aleatoire : les credits servent a progresser et a acheter des cosmetiques.
local C = {}
-- Economie V2 (01/12/2026) : les parametres economiques centraux (depart, gains, limites, rendement, coffres,
-- heure neon, raretes, propositions) sont dans ReplicatedStorage.EconomieConfig : une seule valeur par parametre.
local E = require(game:GetService("ReplicatedStorage"):WaitForChild("EconomieConfig"))
C.ECONOMIE = E

C.MONNAIE = { Nom = "Crédits", Sigle = "Crédits" }
C.CREDITS_DEPART = E.CREDITS_DEPART   -- 1 000, verses une seule fois a la creation du profil
C.HISTORIQUE_MAX = 100          -- nombre de transactions conservees par joueur

-- (Economie V2) anciens C.GAINS et C.CALENDRIER supprimes : ils n'etaient lus par aucun script actif
-- (calendrier reel : C.CALENDRIER_V2 ; missions : C.MISSIONS). Versions precedentes : ServerStorage.AncienneVersionScripts.

-- Activites de l'arcade : la recompense depend de la PERFORMANCE (ratio de 0 a 1), jamais du hasard
C.ARCADE = {
	categories = E.GAINS_PARTIE,   -- arcade 100-750, memoire 100-500, cartes 100-600, quiz 100-400, defi 60-600 (EconomieConfig)
	jeux = { memoire = "memoire", quiz = "quiz", reflexes = "arcade", calcul = "arcade", mastermind = "arcade", nim = "arcade", puissance4 = "arcade", hanoi = "arcade", huit_americain = "cartes", rami = "cartes", belote = "cartes", rush = "defi", reactor = "defi", heist = "defi", voltage = "defi", beat = "defi", drift = "defi", moto = "defi", hack = "defi", hockey = "defi" },
	noms = { memoire = "Mémoire des fruits", quiz = "Quiz royal", reflexes = "Lanternes du Dragon", calcul = "Navigation galactique", mastermind = "Mastermind des diamants", nim = "Défi du Pharaon", puissance4 = "Puissance 4 du Capitaine", hanoi = "Tour de Hanoï", huit_americain = "Huit américain", rami = "Rami", belote = "Belote", rush = "Credit Rush", chasse_lanternes = "Chasse aux lanternes", labyrinthe = "Labyrinthe des haies", reactor = "Reactor", heist = "Memory Heist", voltage = "High Voltage", beat = "Neon Beat", drift = "Neon Drift", moto = "Cyber Moto", hack = "Hack the Grid", hockey = "Neon Hockey" },
	-- (Economie V2) l'ancien blocage a 6 000 Credits par heure est remplace par le rendement decroissant (EconomieConfig.RENDEMENT)
	XP_PAR_CREDIT = E.XP_PAR_CREDIT,
}
-- Recompense deterministe : ratio <= 0 => rien ; sinon de min a max selon la performance
function C.RecompenseArcade(jeu, ratio)
	local cat = C.ARCADE.categories[C.ARCADE.jeux[jeu] or "arcade"]
	ratio = tonumber(ratio) or 0
	if ratio <= 0 then return 0 end
	ratio = math.clamp(ratio, 0, 1)
	return cat.min + math.floor((cat.max - cat.min) * ratio + 0.5)
end

-- Mode DEFI : meme jeu en version plus difficile. AUCUNE MISE et aucune perte possible :
--  * objectif atteint  => la recompense normale de la performance est multipliee (x2)
--  * objectif manque   => le joueur garde la recompense normale de sa performance (jamais moins)
C.ARCADE.DEFI = {
	multiplicateur = E.DEFI_MULTIPLICATEUR,
	regle = "Aucune mise : si l'objectif n'est pas atteint, vous gardez la récompense normale de votre performance.",
	jeux = {
		memoire = { titre = "Défi mémoire", description = "Les fruits défilent beaucoup plus vite.", objectif = "Atteindre la manche 8" },
		mastermind = { titre = "Défi mastermind", description = "Seulement 6 essais au lieu de 8.", objectif = "Briser le code" },
		reflexes = { titre = "Défi réflexes", description = "Les lanternes apparaissent et s'éteignent plus vite.", objectif = "Marquer 700 points" },
		nim = { titre = "Défi du Pharaon", description = "Des rangées plus grandes (6 à 10 pierres).", objectif = "Prendre la dernière pierre" },
		calcul = { titre = "Défi calcul", description = "8 secondes par calcul au lieu de 12.", objectif = "Au moins 9 bonnes réponses" },
		puissance4 = { titre = "Défi du Capitaine", description = "Le Capitaine réfléchit deux coups plus loin.", objectif = "Gagner la partie" },
		quiz = { titre = "Défi quiz", description = "8 secondes par question au lieu de 15.", objectif = "Au moins 7 bonnes réponses" },
		hanoi = { titre = "Défi hanoï", description = "5 disques au lieu de 4 (minimum 31 coups).", objectif = "Terminer en 40 coups ou moins" },
		huit_americain = { titre = "Défi Huit américain", description = "L'ordinateur compte les cartes déjà jouées et ne se trompe jamais.", objectif = "Gagner la partie" },
		rami = { titre = "Défi Rami", description = "L'ordinateur pose dès qu'il le peut et protège ses combinaisons.", objectif = "Gagner la manche" },
	},
}

-- Niveaux : 100 niveaux. XP necessaire pour passer du niveau n au niveau n+1.
C.NIVEAU_MAX = 100
function C.XpPourPasser(niveau) return 100 + 25 * (niveau - 1) end

-- Statuts VIP (niveau minimum)
-- Rangs de niveau (titres affiches). Independants du futur VIP payant.
C.RANGS = {
	{ Nom = "Rookie", Niveau = 1, Couleur = Color3.fromRGB(190, 196, 206) },
	{ Nom = "Regular", Niveau = 5, Couleur = Color3.fromRGB(120, 200, 140) },
	{ Nom = "High Roller", Niveau = 10, Couleur = Color3.fromRGB(80, 170, 230) },
	{ Nom = "Elite", Niveau = 20, Couleur = Color3.fromRGB(170, 120, 240) },
	{ Nom = "Diamond", Niveau = 35, Couleur = Color3.fromRGB(110, 225, 235) },
	{ Nom = "Legend", Niveau = 50, Couleur = Color3.fromRGB(240, 120, 90) },
	{ Nom = "Master", Niveau = 75, Couleur = Color3.fromRGB(230, 90, 170) },
	{ Nom = "Grand Master", Niveau = 100, Couleur = Color3.fromRGB(236, 206, 128) },
}
-- XP hors parties (aucune n'est liee aux Credits depenses)
C.XP_BONUS = { TEMPS_ACTIF = 15, PAS_TEMPS_ACTIF = 300, PLAFOND_TEMPS_ACTIF_HEURE = 180, PREMIERE_VICTOIRE_JOUR = 50, DEFI_MULTIPLICATEUR = 1.25 }
-- (Economie V2) ancien C.VIP (statut par niveau) supprime : lu par aucun script actif ; remplace par C.RANGS.

-- Boutique (prix modifiables). Categorie : Accessoire, Vetement, Animation, Effet, Espace
C.BOUTIQUE = {
	{ Id = "lunettes", Nom = "Lunettes", Prix = 1000, Categorie = "Accessoire", Description = "Lunettes noires cerclées d'or, portées sur le visage.", Disponible = true },
	{ Id = "costume_elegant", Nom = "Costume élégant", Prix = 3000, Categorie = "Vetement", Description = "Veste noire, col blanc et cravate dorée.", Disponible = true },
	{ Id = "costume_premium", Nom = "Costume premium", Prix = 10000, Categorie = "Vetement", Description = "Costume noir à revers et liseré dorés.", Disponible = true },
	{ Id = "animation_speciale", Nom = "Animation spéciale", Prix = 5000, Categorie = "Animation", Description = "Une danse exclusive : appuyez sur G.", Disponible = true },
	{ Id = "effet_lumineux", Nom = "Effet lumineux", Prix = 7500, Categorie = "Effet", Description = "Étincelles dorées autour de votre personnage.", Disponible = true },
	{ Id = "montre_luxe", Nom = "Montre de luxe", Prix = 12000, Categorie = "Accessoire", Description = "Montre en or portée au poignet.", Disponible = true },
	{ Id = "aura_rubis", Nom = "Aura de Rubis", Prix = 0, Categorie = "Effet", Description = "Fragments de rubis en orbite. Exclusif : réussir l'épreuve du Cœur de Rubis.", Disponible = false, Exclusif = true },
	{ Id = "aura_saphir", Nom = "Aura de Saphir", Prix = 0, Categorie = "Effet", Description = "Éclats de saphir et halo d'azur. Exclusif : réussir l'épreuve du Cœur de Saphir.", Disponible = false, Exclusif = true },
	{ Id = "appartement_prive", Nom = "Appartement privé", Prix = 30000, Categorie = "Espace", Description = "Votre appartement privé dans le casino.", Disponible = false },
	{ Id = "suite_presidentielle", Nom = "Suite présidentielle", Prix = 100000, Categorie = "Espace", Description = "La suite la plus prestigieuse du casino.", Disponible = false },
}

-- Securite
C.LIMITES = E.LIMITES   -- 10 000 par operation, solde maximum 1 milliard (EconomieConfig)

-- ===== Missions (etape 4) =====
-- type : parties, victoires, defi, victoireCartes, record, serie, actif (secondes), zones, ami, labyrinthe
C.MISSIONS = {
	QUOTIDIENNES_SIMPLES = {
		{ id = "jouer3", texte = "Jouer 3 parties", type = "parties", but = 3, credits = 100, xp = 40 },
		{ id = "gagner1", texte = "Gagner 1 partie", type = "victoires", but = 1, credits = 100, xp = 40 },
		{ id = "zones3", texte = "Visiter 3 zones du casino", type = "zones", but = 3, credits = 80, xp = 30 },
		{ id = "actif10", texte = "Jouer 10 minutes", type = "actif", but = 600, credits = 80, xp = 30 },
		{ id = "ami", texte = "Jouer avec un ami présent sur le serveur", type = "ami", but = 1, credits = 120, xp = 50 },
	},
	QUOTIDIENNES_DIFFICILES = {
		{ id = "serie3", texte = "Faire une série de 3 victoires", type = "serie", but = 3, credits = 250, xp = 120 },
		{ id = "defi1", texte = "Réussir 1 Défi ×2", type = "defi", but = 1, credits = 250, xp = 120 },
		{ id = "cartes1", texte = "Gagner une partie de cartes", type = "victoireCartes", but = 1, credits = 200, xp = 100 },
		{ id = "record", texte = "Battre ton record dans un jeu", type = "record", but = 1, credits = 200, xp = 100 },
		{ id = "labyrinthe", texte = "Trouver le coffre du labyrinthe", type = "labyrinthe", but = 1, credits = 200, xp = 100 },
	},
	HEBDOMADAIRES = {
		{ id = "h_parties", texte = "Jouer 30 parties", type = "parties", but = 30, credits = 600, xp = 300 },
		{ id = "h_victoires", texte = "Gagner 15 parties", type = "victoires", but = 15, credits = 600, xp = 300 },
		{ id = "h_defis", texte = "Réussir 5 Défis ×2", type = "defi", but = 5, credits = 700, xp = 350 },
		{ id = "h_actif", texte = "Jouer 2 heures", type = "actif", but = 7200, credits = 500, xp = 250 },
	},
	NB_SIMPLES = 2, NB_DIFFICILES = 1, NB_HEBDOMADAIRES = 3,
	COFFRE_JOUR = { credits = 200, xp = 100 },   -- contenu fixe, affiche d'avance
	-- succes permanents (generes : premiere victoire dans chaque jeu + paliers)
	SUCCES_PALIERS = {
		{ id = "niv10", texte = "Atteindre le niveau 10", type = "niveau", but = 10, credits = 300, xp = 0 },
		{ id = "niv20", texte = "Atteindre le niveau 20", type = "niveau", but = 20, credits = 500, xp = 0 },
		{ id = "niv35", texte = "Atteindre le niveau 35", type = "niveau", but = 35, credits = 800, xp = 0 },
		{ id = "niv50", texte = "Atteindre le niveau 50", type = "niveau", but = 50, credits = 1200, xp = 0 },
		{ id = "niv75", texte = "Atteindre le niveau 75", type = "niveau", but = 75, credits = 1600, xp = 0 },
		{ id = "niv100", texte = "Atteindre le niveau 100", type = "niveau", but = 100, credits = 2500, xp = 0 },
		{ id = "parties100", texte = "Jouer 100 parties", type = "totalParties", but = 100, credits = 500, xp = 200 },
		{ id = "parties500", texte = "Jouer 500 parties", type = "totalParties", but = 500, credits = 1500, xp = 600 },
		{ id = "victoires50", texte = "Gagner 50 parties", type = "totalVictoires", but = 50, credits = 600, xp = 250 },
		{ id = "victoires250", texte = "Gagner 250 parties", type = "totalVictoires", but = 250, credits = 2000, xp = 800 },
		{ id = "actif5h", texte = "Jouer 5 heures", type = "totalActif", but = 18000, credits = 600, xp = 250 },
		{ id = "actif20h", texte = "Jouer 20 heures", type = "totalActif", but = 72000, credits = 2000, xp = 800 },
	},
	SUCCES_PREMIERE_VICTOIRE = { credits = 100, xp = 50 },
}

-- zones du casino (pour la mission "visiter 3 zones")
C.VOLUME_NEON = { x0 = 130.3, x1 = 254.5, z0 = -90, z1 = 90, y1 = 30 }
function C.DansNeon(pos)
	local v = C.VOLUME_NEON
	return pos.X > v.x0 and pos.X < v.x1 and pos.Z > v.z0 and pos.Z < v.z1 and pos.Y > -2 and pos.Y < v.y1
end
C.VOLUME_VAULT = { x0 = -41, x1 = 41, z0 = -31, z1 = 31, y0 = -62, y1 = -34 }
function C.DansVault(pos)
	local v = C.VOLUME_VAULT
	return pos.X > v.x0 and pos.X < v.x1 and pos.Z > v.z0 and pos.Z < v.z1 and pos.Y > v.y0 and pos.Y < v.y1
end
C.VOLUME_PALACE = { x0 = -121, x1 = 121, z0 = -101, z1 = 101, y0 = 99.5, y1 = 140 }
function C.DansPalace(pos)
	local v = C.VOLUME_PALACE
	return pos.X > v.x0 and pos.X < v.x1 and pos.Z > v.z0 and pos.Z < v.z1 and pos.Y > v.y0 and pos.Y < v.y1
end
function C.ZonePour(pos)
	if C.DansPalace(pos) then return "Grand Palace" end
	if C.DansNeon(pos) then return "Neon District" end
	if C.DansVault(pos) then return "The Vault" end
	if math.abs(pos.X) < 120 and math.abs(pos.Z) < 100 and pos.Y > -2 and pos.Y < 101 then
		if pos.Y < 18 then return "Hall" elseif pos.Y < 38 then return "Arcade" elseif pos.Y < 58 then return "Salles de jeux" elseif pos.Y < 78 then return "Salle des cartes" else return "Étage VIP" end
	end
	if pos.X > -311 and pos.X < -161 and pos.Z > -204 and pos.Z < 99 then return "Jardin du casino" end
	if math.abs(pos.X) < 70 and pos.Z > -330 and pos.Z < -100 then return "Esplanade" end
	return nil
end

-- heure francaise (heure d'ete : du dernier dimanche de mars au dernier dimanche d'octobre, a 1 h UTC)
local function dernierDimanche(annee, mois)
	local t = os.time({ year = annee, month = mois + 1, day = 1, hour = 1 }) - 86400
	local d = os.date("!*t", t)
	return t - ((d.wday - 1) * 86400)
end
function C.DecalageParis(t)
	t = t or os.time()
	local a = os.date("!*t", t).year
	local debut, fin = dernierDimanche(a, 3), dernierDimanche(a, 10)
	return (t >= debut and t < fin) and 7200 or 3600
end
function C.JourParis(t)
	t = t or os.time()
	return math.floor((t + C.DecalageParis(t)) / 86400)
end
function C.SemaineParis(t)
	return math.floor((C.JourParis(t) + 3) / 7)    -- semaines du lundi au dimanche
end
function C.SecondesAvantMinuitParis(t)
	t = t or os.time()
	local l = t + C.DecalageParis(t)
	return 86400 - (l % 86400)
end

-- ===== Calendrier de connexion (etape 4) : non punitif, recompenses variees =====
C.CALENDRIER_V2 = {
	{ type = "credits", valeur = 200, grand = "200", petit = "Crédits" },
	{ type = "xp", valeur = 150, grand = "150", petit = "XP" },
	{ type = "emote", valeur = "applaudir", grand = "Emote", petit = "Applaudir (B)", remplacement = 300 },
	{ type = "credits", valeur = 400, grand = "400", petit = "Crédits" },
	{ type = "trainee", valeur = 86400, grand = "24 h", petit = "Traînée dorée" },
	{ type = "badge", valeur = 86400, grand = "24 h", petit = "Badge doré" },
	{ type = "titre", valeur = "Fidèle", credits = 1000, grand = "Titre", petit = "« Fidèle » + 1 000", remplacement = 500 },
}

-- ===== Classements (etape 5) =====
C.CLASSEMENTS = {
	CATEGORIES = {
		-- Economie V2 : solde actuel (baisse quand on achete ou apres un Rebirth) distinct de la fortune cumulee
		-- (Credits reellement gagnes, jamais diminuee : aucun joueur n'est penalise pour un achat ou un Rebirth)
		{ id = "richesse", nom = "Solde actuel", unite = "Crédits", podium = true },
		{ id = "fortune", nom = "Fortune cumulée", unite = "Crédits gagnés" },
		{ id = "niveau", nom = "Niveau", unite = "XP", podium = true },
		{ id = "serie", nom = "Meilleure série", unite = "victoires", podium = true },
		{ id = "temps", nom = "Temps de jeu", unite = "heures", podium = true },
		{ id = "prestige", nom = "Prestige", unite = "rebirths" },
		{ id = "collection", nom = "Collectionneurs", unite = "points", podium = true },
	},
	-- un classement par jeu (meilleur score) : identifiants "jeu_<id>"
	TAILLE = 100,
	ECRITURE_SECONDES = 120,   -- au plus une ecriture par joueur et par classement toutes les 2 min
	LECTURE_SECONDES = 300,    -- chaque serveur relit les classements toutes les 5 min
}

-- ===== Zones a debloquer (etape 6) =====
-- etage : niveau du batiment (0 = hall ... 4 = VIP) ; existe = false : salle pas encore construite (affichee "Bientot")
C.ZONES = {
	{ id = "hall", nom = "Main Hall", etage = 0, niveau = 1, couleur = Color3.fromRGB(226, 186, 92),
		description = "Le grand hall du casino : accueil, salons, fontaine et classements.",
		jeux = { "Bornes d'arcade du hall", "DJ" }, avantages = "Accès libre pour tous." },
	{ id = "arcade", nom = "Arcade", etage = 1, niveau = 2, couleur = Color3.fromRGB(80, 160, 240),
		description = "Plus de 500 bornes de jeux d'adresse et de réflexion.",
		jeux = { "Mémoire des fruits", "Lanternes du Dragon", "Quiz royal", "Mastermind des diamants", "Défi du Pharaon", "Navigation galactique", "Puissance 4", "Tour de Hanoï" }, avantages = "Défis ×2, records et classements par jeu." },
	{ id = "highroller", nom = "High Roller Lounge", etage = 2, niveau = 10, couleur = Color3.fromRGB(60, 190, 120),
		description = "Les salles de jeux et le salon des cartes.",
		jeux = { "Rami", "Huit américain" }, avantages = "Parties de cartes contre l'ordinateur, salons feutrés." },
	{ id = "neon", nom = "Neon District", niveau = 20, couleur = Color3.fromRGB(230, 60, 200), aile = true,
		description = "L'aile futuriste aux néons : Cyber arcade et Salle des défis.", jeux = { "50 bornes néon", "Nouveaux jeux (étape 7)" }, avantages = "Ambiance néon, défis exclusifs à venir." },
	{ id = "vault", nom = "The Vault", niveau = 25, couleur = Color3.fromRGB(150, 160, 175), aile = true,
		description = "La salle des coffres secrète, sous le casino. Son entrée est cachée quelque part dans le hall...", jeux = { "Mastermind des diamants", "Défi du Pharaon", "Tour de Hanoï", "Coffre secret quotidien" }, avantages = "Un coffre secret à ouvrir chaque jour." },
	{ id = "diamond", nom = "Diamond Club", etage = 3, niveau = 35, couleur = Color3.fromRGB(110, 220, 235),
		description = "La salle des cartes à plusieurs, réservée aux joueurs confirmés.",
		jeux = { "Belote", "Rami à plusieurs", "Huit américain à plusieurs" }, avantages = "Jouer aux cartes avec d'autres joueurs, sans mise." },
	{ id = "vip", nom = "VIP Lounge", etage = 4, niveau = 50, vipPayant = true, couleur = Color3.fromRGB(236, 200, 110),
		description = "Le salon le plus luxueux du casino : plafonds dorés, salon de jeu privé, bar VIP, suites et terrasse panoramique.",
		jeux = { "Salons privés" }, avantages = "Coffre doré chaque jour (+600 Crédits, +200 XP), boost XP +25 % offert par Alfred le majordome, titre « Habitué du Lounge ». Accès aussi avec le statut VIP (bientôt)." },
	{ id = "palace", nom = "Grand Palace", prestige = 1, couleur = Color3.fromRGB(255, 230, 160), aile = true,
		description = "Le sommet du casino : pavillon de luxe et terrasses sur le toit. Ascenseur privé au 4e étage.", jeux = { "Salons privés", "Mur des légendes", "Tables réservées" }, avantages = "Réservé aux joueurs Prestige : la vue, le calme et la gloire." },
}

-- ===== Nouveaux jeux du Neon District (etape 7) =====
-- Aucune mise : rater ne coute rien, la recompense depend du score, de la difficulte et de la serie de victoires.
C.DEFIS = {
	DIFFICULTES = {
		{ nom = "Facile", mult = 0.6, couleur = Color3.fromRGB(90, 200, 120) },
		{ nom = "Difficile", mult = 1.0, couleur = Color3.fromRGB(80, 170, 240) },
		{ nom = "Extrême", mult = 1.5, couleur = Color3.fromRGB(230, 120, 60) },
		{ nom = "Cauchemar", mult = 2.0, couleur = Color3.fromRGB(220, 50, 90) },
	},
	-- bonus de serie (victoires d'affilee AVANT la partie) : x1.2 des 1, x1.5 des 3, x2 des 5
	SERIE = { { min = 5, mult = 2.0 }, { min = 3, mult = 1.5 }, { min = 1, mult = 1.2 } },
	BASE_CREDITS = 300,      -- credits pour un score parfait en difficulte "Difficile", avant bonus
	XP_PAR_CREDIT = 0.4,
	-- CREDIT RUSH : plateau 6 x 4, objets a attraper avec le bon geste, 45 s, combo jusqu'a x4
	RUSH = {
		duree = 45, cols = 6, rangs = 4, compteARebours = 3,
		vie = { 2.0, 1.6, 1.3, 1.1 },          -- duree de vie d'un objet au debut (s)
		vieMin = { 1.4, 1.1, 0.9, 0.75 },      -- ... et a la fin de la partie
		cadence = { 0.85, 0.7, 0.58, 0.5 },    -- secondes entre deux apparitions au debut
		cadenceMin = { 0.55, 0.45, 0.36, 0.3 },
		double = { 0.25, 0.4, 0.55, 0.7 },     -- chance (en fin de partie) que 2 objets apparaissent ensemble
		pieges = { 0.08, 0.12, 0.16, 0.2 },    -- part de faux jetons
		poids = { piece = 50, liasse = 22, lingot = 18, diamant = 10 },
		vieType = { piece = 1, liasse = 1.1, lingot = 1.35, diamant = 1, piege = 1.2 },
		points = { piece = 10, liasse = 20, lingot = 25, diamant = 40, piege = -30 },
		maintien = 0.6, doubleClic = 0.4,      -- lingot : appui de 0,6 s ; diamant : 2 clics en 0,4 s
		comboPas = 5, multMax = 4,             -- +1 au multiplicateur tous les 5 bons gestes d'affilee
		objectif = { 0.45, 0.42, 0.38, 0.32 },  -- part du score parfait a atteindre pour gagner (simulations : un joueur moyen gagne en Facile/Difficile)
		reference = 0.8,                        -- score de reference pour la recompense : 80 % du score parfait = recompense maximale
	},
	REACTOR = {
		manches = 10, erreursMax = 3,
		vitesse = { 0.45, 0.6, 0.75, 0.9 },      -- allers-retours du curseur par seconde (manche 1)
		demiZone = { 0.11, 0.085, 0.065, 0.05 },  -- demi-largeur de la zone parfaite (jauge de 0 a 1)
		acceleration = 0.09, retrecissement = 0.94,
		inversion = { false, false, true, true }, -- sens du curseur au hasard a chaque manche
	},
	HEIST = {
		manches = 8, erreursMax = 3,
		depart = { 3, 4, 5, 6 },                  -- longueur du premier code
		intervalle = { 0.75, 0.6, 0.5, 0.42 },    -- secondes entre deux allumages
		leurres = { false, false, true, true },   -- faux signaux rouges a ignorer
		cache = { false, false, false, true },    -- symboles caches pendant la saisie
		tempsParAppui = 1.6,                      -- temps de saisie accorde par element (+3 s)
	},
	VOLTAGE = {
		signaux = 15, erreursMax = 3,
		fenetre = { 1.0, 0.8, 0.65, 0.5 },        -- secondes pour frapper un vrai signal (phase 1)
		phase = { 1, 0.85, 0.7 },                 -- reduction de la fenetre aux phases 2 et 3
		pieges = { 0.25, 0.3, 0.38, 0.45 },       -- proportion de faux signaux
		reactionMin = 0.11,                       -- en dessous : anticipation, refusee
	},
	BEAT = {
		notes = { 40, 55, 70, 90 }, bpm = { 100, 120, 140, 160 },
		approche = { 1.7, 1.45, 1.2, 1.0 },      -- secondes de chute d'une fleche
		demiTemps = { 0, 0.25, 0.4, 0.5 },        -- proportion de notes sur les demi-temps
		accords = { 0, 0, 0.08, 0.18 },           -- proportion de doubles fleches
		fenetre = { parfait = 0.05, bien = 0.10, ok = 0.15 },
		energie = { rate = 9, gain = 2 },
	},
	DRIFT = {
		obstacles = { 35, 50, 65, 80 },
		intervalle = { 1.15, 1.0, 0.85, 0.72 },   -- secondes entre deux obstacles au depart
		acceleration = 0.985,                     -- l'intervalle diminue a chaque obstacle
		intervalleMin = { 0.6, 0.5, 0.42, 0.36 },
		double = { 0.15, 0.3, 0.45, 0.6 },        -- proportion de barrages sur deux voies
		approche = { 1.7, 1.45, 1.25, 1.05 },     -- secondes de visibilite d'un obstacle
		boost = 0.35, crashsMax = 3,
	},
	MOTO = {
		obstacles = { 30, 45, 60, 75 },
		intervalle = { 1.25, 1.05, 0.9, 0.78 },
		intervalleMin = { 0.75, 0.62, 0.52, 0.44 },
		acceleration = 0.985,
		ouverture = { 2, 2, 1, 1 },               -- largeur de l'ouverture des murs (voies)
		lasers = { 0.3, 0.38, 0.45, 0.5 },        -- proportion de lasers (sol ou hauteur)
		combos = { 0, 0.1, 0.2, 0.3 },            -- mur + laser en meme temps
		approche = { 1.8, 1.55, 1.35, 1.15 },
		fenetreGeste = 0.55,                      -- duree d'un saut / d'un baisse
		vies = 3,
	},
	HACK = {
		taille = { 4, 5, 6, 7 },
		grilles = 3,
		temps = { 60, 55, 50, 45 },             -- secondes par grille
		virus = { 0, 0, 2, 3 },
		penaliteVirus = 6,
	},
	HOCKEY = {
		buts = 5, dureeMax = 240,
		vitesseIA = { 1.3, 1.9, 2.6, 3.3 },       -- vitesse max du poussoir de l'ordinateur
		erreurIA = { 0.22, 0.14, 0.07, 0.03 },    -- imprecision de visee de l'ordinateur
		vitesseJoueur = 4.5, vitessePaletMax = 3.4, frottement = 0.996,
		attenteDuel = 45,
	},}
function C.MultSerie(serie)
	for _, s in ipairs(C.DEFIS.SERIE) do if (serie or 0) >= s.min then return s.mult end end
	return 1
end

-- ===== Rebirth / Prestige (etape 8) =====
C.PRESTIGE = {
	PALIERS = {
		{ niveau = 50, credits = 250000 },
		{ niveau = 75, credits = 1000000 },
		{ niveau = 100, credits = 5000000 },   -- puis les memes conditions pour les prestiges suivants
	},
	MAX = 10,
	GARDE_CREDITS = 0.25,                 -- part des Credits conservee
	BONUS_XP_PAR_PRESTIGE = 0.10, BONUS_XP_MAX = 0.30,
	CHIFFRES = { "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X" },
	AURAS = { Color3.fromRGB(150, 200, 255), Color3.fromRGB(190, 120, 255), Color3.fromRGB(255, 120, 200), Color3.fromRGB(110, 240, 220) },
}
function C.PalierPrestige(p)   -- conditions pour passer du prestige p au prestige p+1
	local P = C.PRESTIGE.PALIERS
	return P[math.min(p + 1, #P)]
end
function C.BonusXpPrestige(p)
	return math.min((p or 0) * C.PRESTIGE.BONUS_XP_PAR_PRESTIGE, C.PRESTIGE.BONUS_XP_MAX)
end

-- ===== Evenements et tournois (etape 10) : heure francaise, aucune mise, recompenses fixes =====
C.EVENEMENTS = {
	WEEKEND_XP = 1.5,                                  -- samedi et dimanche
	HEURE_NEON = E.HEURE_NEON, -- bonus de Credits sur les jeux du Neon District
	COMMUNAUTE = { but = 2000, minParties = 5, credits = 1000, titre = "Bâtisseur" },
	TOURNOI = {
		jeux = { "reactor", "heist", "voltage" },     -- jeu du tournoi, change chaque semaine
		prix = { 5000, 3000, 2000 }, prixTop10 = 1000, participation = 200, titre = "Champion",
	},
}
function C.HeureParis(t)
	t = t or os.time()
	local l = t + C.DecalageParis(t)
	return math.floor((l % 86400) / 3600), l
end
function C.EstWeekend(t)
	t = t or os.time()
	local l = t + C.DecalageParis(t)
	local jours = math.floor(l / 86400)
	local js = (jours + 3) % 7     -- 0 = lundi ... 5 = samedi, 6 = dimanche
	return js >= 5
end
function C.FinWeekend(t)   -- secondes avant lundi 00:00 (Paris)
	t = t or os.time()
	local l = t + C.DecalageParis(t)
	local jours = math.floor(l / 86400)
	local js = (jours + 3) % 7
	return (7 - js) * 86400 - (l % 86400)
end
function C.JeuTournoi(semaine)
	local j = C.EVENEMENTS.TOURNOI.jeux
	return j[(semaine % #j) + 1]
end
function C.FinSemaine(t)
	return C.FinWeekend(t)
end


-- Taille des personnages (1 = taille Roblox standard). Le decor du casino est a grande echelle.
C.TAILLE_PERSO = 1.35

-- ===== Compagnons de richesse =====
-- Gagnes par la FORTUNE CUMULEE (total des Credits gagnes, ne baisse jamais), a partir du niveau 10.
-- Purement cosmetiques. Les exclusifs se vendent en Robux a prix fixe (produits a creer : produit = nil tant qu'ils n'existent pas).
C.COMPAGNONS = {
	niveau = 1,
	RARETES = {
		Commun = Color3.fromRGB(200, 200, 210), Rare = Color3.fromRGB(80, 170, 255), ["Épique"] = Color3.fromRGB(180, 90, 255),
		["Légendaire"] = Color3.fromRGB(255, 196, 60), Mythique = Color3.fromRGB(255, 70, 90), Exclusif = Color3.fromRGB(80, 255, 200),
	},
	liste = {
		{ id = "jeton", nom = "Jeton doré", rarete = "Commun", fortune = 5000, nomEvo = "Jeton impérial" },
		{ id = "de", nom = "Dé porte-bonheur", rarete = "Commun", fortune = 10000, nomEvo = "Dé royal" },
		{ id = "chat", nom = "Chat porte-bonheur", rarete = "Commun", fortune = 20000, nomEvo = "Chat royal" },
		{ id = "grenouille", nom = "Grenouille couronnée", rarete = "Commun", fortune = 35000, nomEvo = "Grenouille souveraine" },
		{ id = "slime_dore", nom = "Slime doré", rarete = "Rare", fortune = 60000, nomEvo = "Slime solaire" },
		{ id = "hibou", nom = "Hibou de nuit", rarete = "Rare", fortune = 100000, nomEvo = "Hibou astral" },
		{ id = "lapin", nom = "Lapin de jade", rarete = "Rare", fortune = 160000, nomEvo = "Lapin céleste" },
		{ id = "pingouin", nom = "Pingouin en smoking", rarete = "Rare", fortune = 250000, nomEvo = "Pingouin de gala" },
		{ id = "renard", nom = "Renard d'or", rarete = "Épique", fortune = 400000, nomEvo = "Renard solaire" },
		{ id = "panda", nom = "Panda VIP", rarete = "Épique", fortune = 650000, nomEvo = "Panda empereur" },
		{ id = "dragonnet", nom = "Dragonnet néon", rarete = "Épique", fortune = 1000000, nomEvo = "Dragon néon Alpha" },
		{ id = "meduse", nom = "Méduse holographique", rarete = "Épique", fortune = 1600000, nomEvo = "Méduse prismatique" },
		{ id = "lion", nom = "Lion doré", rarete = "Légendaire", fortune = 2500000, nomEvo = "Lion impérial" },
		{ id = "phenix", nom = "Phénix", rarete = "Légendaire", fortune = 4000000, nomEvo = "Phénix éternel" },
		{ id = "licorne", nom = "Licorne de cristal", rarete = "Légendaire", fortune = 6500000, nomEvo = "Licorne céleste" },
		{ id = "tigre", nom = "Tigre de diamant", rarete = "Mythique", fortune = 10000000, nomEvo = "Tigre astral" },
		{ id = "dragon_imperial", nom = "Dragon impérial", rarete = "Mythique", fortune = 25000000, nomEvo = "Dragon impérial suprême" },
		{ id = "roi_slime", nom = "Roi Slime de diamant", rarete = "Mythique", fortune = 50000000, nomEvo = "Roi Slime céleste" },
	},
	-- oeufs : un oeuf par palier de fortune, eclosion en temps reel (secondes), taux par rarete (en %)
	-- XP des compagnons equipes (bareme valide par le createur) : evolution finale a 2 000 XP
	xp = { partie = 5, victoire = 20, record = 10, tournoi = 50, evolution = 2000, dureeMin = 15, delai = 60 },
	-- Recompenses de collection (18 compagnons officiels, exclusifs non comptes) : titres, trophee des 18, aura doree
	collection = {
		{ compagnons = 6, titre = "Collectionneur débutant" },
		{ compagnons = 12, titre = "Collectionneur expert" },
		{ compagnons = 18, titre = "Collectionneur impérial", trophee = true, aura = true },
		{ evolues = 18, titre = "Maître des évolutions" },
	},
	brillantDoublons = 3,
	oeufs = {
		bronze = { nom = "Œuf de bronze", couleur = Color3.fromRGB(205, 127, 50), duree = 300, taux = { Commun = 70, Rare = 25, ["Épique"] = 5 } },
		argent = { nom = "Œuf d'argent", couleur = Color3.fromRGB(200, 205, 215), duree = 900, taux = { Commun = 35, Rare = 45, ["Épique"] = 17, ["Légendaire"] = 3 } },
		["or"] = { nom = "Œuf d'or", couleur = Color3.fromRGB(240, 190, 60), duree = 1800, taux = { Rare = 35, ["Épique"] = 45, ["Légendaire"] = 17, Mythique = 3 } },
		platine = { nom = "Œuf de platine", couleur = Color3.fromRGB(170, 230, 230), duree = 3600, taux = { ["Épique"] = 40, ["Légendaire"] = 45, Mythique = 15 } },
		diamant = { nom = "Œuf de diamant", couleur = Color3.fromRGB(140, 200, 255), duree = 7200, taux = { ["Légendaire"] = 55, Mythique = 45 } },
	},
	-- incubateur : 10 oeufs maximum ; au-dela, les oeufs gratuits attendent dans une file sauvegardee (aucun oeuf perdu)
	maxOeufs = 10,
	-- boutique : achat direct et garanti d'un compagnon choisi (aucun hasard), une seule fois par compagnon
	boutique = {
		Commun = { prix = 7500, niveau = 10 },
		Rare = { prix = 25000, niveau = 15 },
		["Épique"] = { prix = 75000, niveau = 25 },
		["Légendaire"] = { prix = 200000, niveau = 35 },
		Mythique = { prix = 500000, niveau = 50 },
	},
	-- les oeufs ne se vendent plus : ce reglage reste pour le jour ou des Credits se vendraient en Robux
	creditsVendusEnRobux = false,
	ordreOeufs = { "bronze", "argent", "or", "platine", "diamant" },
	paliers = {
		{ fortune = 5000, oeuf = "bronze" }, { fortune = 10000, oeuf = "bronze" }, { fortune = 20000, oeuf = "bronze" }, { fortune = 35000, oeuf = "bronze" },
		{ fortune = 60000, oeuf = "argent" }, { fortune = 100000, oeuf = "argent" }, { fortune = 160000, oeuf = "argent" }, { fortune = 250000, oeuf = "argent" },
		{ fortune = 400000, oeuf = "or" }, { fortune = 650000, oeuf = "or" }, { fortune = 1000000, oeuf = "or" }, { fortune = 1600000, oeuf = "or" },
		{ fortune = 2000000, oeuf = "platine" }, { fortune = 2500000, oeuf = "platine" }, { fortune = 3000000, oeuf = "platine" },
		{ fortune = 4000000, oeuf = "diamant" }, { fortune = 6000000, oeuf = "diamant" }, { fortune = 8000000, oeuf = "diamant" },
	},
	exclusifs = {
		{ id = "lion_arcenciel", nom = "Lion arc-en-ciel", rarete = "Exclusif", prix = 399, produit = nil },
		{ id = "slime_galaxie", nom = "Slime galaxie", rarete = "Exclusif", prix = 149, produit = nil },
		{ id = "dragon_ombre", nom = "Dragon de l'ombre", rarete = "Exclusif", prix = 299, produit = nil },
		{ id = "phenix_glace", nom = "Phénix de glace", rarete = "Exclusif", prix = 249, produit = nil },
	},
}
-- ===== Titres (affiches au-dessus de la tete) =====
-- Titres payants : un pass de jeu chacun, purement cosmetique. pass = identifiant du pass (Creator Dashboard), nil tant qu'il n'existe pas.
-- La possession n'est jamais sauvegardee : elle est verifiee aupres de Roblox a chaque connexion (essais gratuits, remboursements).
-- Classement des collectionneurs : 18 compagnons officiels (exclusifs Robux non comptes)
C.SCORE_COLLECTION = { compagnon = 10, evolue = 5, brillant = 5 }

C.TITRES = {
	payants = {
		{ id = "jet_setteur", nom = "Jet-setteur", prix = 99, style = "argent", pass = nil },
		{ id = "millionnaire", nom = "Millionnaire", prix = 149, style = "or", pass = nil },
		{ id = "baron", nom = "Baron du Casino", prix = 249, style = "baron", pass = nil },
		{ id = "magnat", nom = "Magnat", prix = 349, style = "magnat", pass = nil },
		{ id = "richissime", nom = "Richissime", prix = 499, style = "richissime", pass = nil },
		{ id = "roi", nom = "Roi du Casino", prix = 799, style = "roi", pass = nil },
	},
	styles = {
		argent = { haut = Color3.fromRGB(250, 252, 255), bas = Color3.fromRGB(160, 168, 186), contour = Color3.fromRGB(30, 32, 42) },
		["or"] = { haut = Color3.fromRGB(255, 236, 160), bas = Color3.fromRGB(205, 145, 40), contour = Color3.fromRGB(60, 36, 8) },
		baron = { haut = Color3.fromRGB(255, 230, 150), bas = Color3.fromRGB(190, 40, 60), contour = Color3.fromRGB(50, 8, 16) },
		magnat = { haut = Color3.fromRGB(255, 248, 200), bas = Color3.fromRGB(235, 160, 25), contour = Color3.fromRGB(70, 40, 4) },
		richissime = { haut = Color3.fromRGB(255, 250, 215), bas = Color3.fromRGB(235, 155, 25), contour = Color3.fromRGB(60, 30, 4), anime = true },
		roi = { haut = Color3.fromRGB(255, 250, 215), bas = Color3.fromRGB(235, 155, 25), contour = Color3.fromRGB(70, 10, 14), anime = true, prefixe = "👑 " },
	},
	-- titres gagnes en jouant : comment les obtenir (affiche dans la fenetre MES TITRES)
	gagnes = {
		{ nom = "Maître Rubis", comment = "Réussir l'épreuve du Cœur de Rubis (Salon Rubis, Aile Prestige)" },
		{ nom = "Maître Saphir", comment = "Réussir l'épreuve du Cœur de Saphir (Salon Saphir, Aile Prestige)" },
		{ nom = "Fidèle", comment = "Calendrier de connexion : 7e jour" },
		{ nom = "Habitué du Lounge", comment = "Parler à Alfred au VIP Lounge (niveau 50)" },
		{ nom = "Bâtisseur", comment = "Réussir le défi communautaire (5 parties minimum)" },
		{ nom = "Champion", comment = "Finir 1er du tournoi de la semaine" },
		{ nom = "Collectionneur débutant", comment = "Posséder 6 compagnons différents" },
		{ nom = "Collectionneur expert", comment = "Posséder 12 compagnons différents" },
		{ nom = "Collectionneur impérial", comment = "Posséder les 18 compagnons" },
		{ nom = "Maître des évolutions", comment = "Faire évoluer les 18 compagnons" },
	},
}
return C
