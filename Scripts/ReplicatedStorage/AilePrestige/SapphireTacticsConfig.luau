-- SapphireTacticsConfig : reglages PARTAGES de Sapphire Tactics (Salon Saphir, Aile Prestige). Serveur ET client.
-- Jeu de strategie tactique au tour par tour, SOLO contre une IA. Aucune part de hasard dans les degats ni dans les gains :
-- seules les decisions du joueur comptent. Les recompenses (etoiles) sont UNIQUES et hors rendement (Economie V2).
local C = {}

C.ID = "SapphireTactics"        -- sauvegarde : AilePrestige.Saphir.SapphireTactics
C.SALON = "Saphir"
C.ATTRIBUT_BORNE = "SAPPHIRE_TACTICS"   -- attribut des bornes du pavillon Salle du Conseil
C.JEU_STATS = "sapphiretactics"         -- Statistiques.FinPartie / compagnons
C.TITRE = "SAPPHIRE TACTICS"
C.SOUS_TITRE = "Salle du Conseil  ·  Salon Saphir  ·  Solo"
C.TALENT = "STRATÉGIE"
C.STATUT = "actif"
C.LIBELLE_CARTES = "ADVERSAIRE"

-- ===== difficultes : SEULE la qualite des decisions de l'IA change (memes unites, memes regles, aucune information cachee)
C.DIFFICULTES = {
	{ id = "normal", nom = "NORMAL", texte = "Capitaine prudent, parfois maladroit", couleur = Color3.fromRGB(150, 195, 255),
		ia = { niveau = 1, bruit = 30, erreur = 0.28, menace = 0, faisceau = 1, agirPuisBouger = false } },
	{ id = "avance", nom = "AVANCÉ", texte = "Exploite le terrain, protège ses blessés", couleur = Color3.fromRGB(90, 160, 255),
		ia = { niveau = 2, bruit = 6, erreur = 0, menace = 0.35, faisceau = 1, agirPuisBouger = false } },
	{ id = "expert", nom = "EXPERT", texte = "Anticipe et coordonne ses unités", couleur = Color3.fromRGB(40, 110, 235),
		ia = { niveau = 3, bruit = 0, erreur = 0, menace = 0.8, faisceau = 3, agirPuisBouger = true } },
	{ id = "hyper", nom = "HYPER", texte = "Combinaisons et vision à long terme", couleur = Color3.fromRGB(242, 208, 128),
		ia = { niveau = 4, bruit = 0, erreur = 0, menace = 1.0, faisceau = 6, agirPuisBouger = true } },
}

-- ===== etoiles permanentes (montants Economie V2 inchanges : 500 / 1 000 / 1 800 / 3 000 / 4 800) =====
C.ETOILES = {
	{ texte = "Remporter une partie en Normal (ou plus)", credits = 500, xp = 200 },
	{ texte = "Remporter une partie en Avancé (ou plus)", credits = 1000, xp = 300 },
	{ texte = "Remporter une partie en Expert (ou Hyper)", credits = 1800, xp = 500 },
	{ texte = "Expert ou Hyper : gagner sans perdre d'unité", credits = 3000, xp = 750 },
	{ texte = "Hyper : gagner dans le nombre de tours de référence", credits = 4800, xp = 1200 },
}

-- ===== unites (valeurs equilibrees apres simulations ; aucune unite ne domine) =====
-- portee : { min, max } en distance de Manhattan ; ligne = attaque en ligne droite ; vue = ligne de vue necessaire
C.UNITES = {
	gardien = { nom = "Gardien", pv = 120, atq = 28, mouv = 1, portee = { 1, 1 }, role = "Défense et protection",
		passif = { nom = "Protection", texte = "Les alliés à côté du Gardien subissent 20 % de dégâts en moins." },
		capacite = { nom = "Égide royale", recharge = 3, bouclier = 30, texte = "Bouclier de 30 sur le Gardien et ses alliés au contact (8 cases) jusqu'à son prochain tour." } },
	lancier = { nom = "Lancier", pv = 90, atq = 32, mouv = 2, portee = { 1, 2 }, ligne = true, role = "Attaque et contrôle",
		passif = { nom = "Allonge", texte = "Frappe en ligne droite jusqu'à 2 cases (sans obstacle entre les deux)." },
		capacite = { nom = "Charge repoussante", recharge = 3, degats = 28, choc = 16, texte = "28 dégâts et repousse la cible d'une case ; si elle heurte un obstacle ou une unité : +16 dégâts." } },
	mage = { nom = "Mage", pv = 65, atq = 30, mouv = 2, portee = { 2, 3 }, vue = true, role = "Magie et soutien offensif",
		passif = { nom = "Distance", texte = "Attaque de 2 à 3 cases avec une ligne de vue, mais jamais au contact." },
		capacite = { nom = "Nova de saphir", recharge = 3, degats = 22, portee = 3, texte = "22 dégâts à chaque ennemi touché par une croix de 5 cases (centre à 3 cases maximum, en vue)." } },
	eclaireur = { nom = "Éclaireur", pv = 85, atq = 28, mouv = 3, portee = { 1, 1 }, role = "Contournement et capture",
		passif = { nom = "Agile", texte = "Ignore les terrains difficiles, traverse les unités et frappe +50 % une cible isolée. Capture immédiate et zones comptées double." },
		capacite = { nom = "Bond de l'ombre", recharge = 2, portee = 3, texte = "Saute sur une case libre à 3 cases maximum, par-dessus obstacles et unités." } },
}
C.ORDRE_UNITES = { "gardien", "lancier", "mage", "eclaireur" }

-- ===== terrains (code de carte) =====
C.TERRAINS = {
	["."] = { id = "plaine", nom = "Dalle", texte = "Aucun effet." },
	["#"] = { id = "obstacle", nom = "Obstacle", texte = "Infranchissable et bloque la ligne de vue.", bloque = true, vue = true },
	["~"] = { id = "vide", nom = "Vide", texte = "Infranchissable, mais ne bloque pas la vue.", bloque = true },
	["^"] = { id = "hauteur", nom = "Hauteur", texte = "Y entrer coûte 2 mouvements ; +25 % de dégâts infligés depuis cette case.", cout = 2, bonusAtq = 0.25 },
	["*"] = { id = "couvert", nom = "Couvert", texte = "−25 % de dégâts reçus des attaques à distance (2 cases ou plus).", couvert = 0.25 },
	["+"] = { id = "energie", nom = "Case énergétique", texte = "Au début de ton tour : capacité rechargée d'un tour et +10 PV.", energie = true },
	["o"] = { id = "sanctuaire", nom = "Zone protectrice", texte = "−30 % de dégâts reçus.", protection = 0.30 },
	["="] = { id = "glace", nom = "Glace", texte = "Y entrer coûte 2 mouvements.", cout = 2 },
}
C.MODIFICATEURS = { encerclement = 0.15, embuscade = 0.50, protectionGardien = 0.20 }
C.ENERGIE_SOIN = 10

-- ===== objectifs =====
C.OBJECTIFS = {
	elimination = { nom = "Élimination", texte = "Élimine toutes les unités adverses." },
	cristal = { nom = "Cristal ennemi", texte = "Capture le cristal adverse (l'Éclaireur le prend aussitôt, les autres doivent tenir jusqu'à ton tour suivant) ou élimine l'armée ennemie. Protège ton propre cristal." },
	defense = { nom = "Défense", texte = "L'autel porte 3 sceaux. Chaque fois qu'une unité ennemie termine son tour sur l'autel, un sceau se brise. Garde au moins un sceau jusqu'à la fin du tour limite (occupe l'autel pour en bloquer l'accès)." },
	priorite = { nom = "Cible prioritaire", texte = "Élimine le Commandant ennemi (couronne dorée) avant la limite de tours." },
	zones = { nom = "Zones stratégiques", texte = "À la fin de chaque tour, chaque zone occupée rapporte 1 point (2 pour un Éclaireur). Le premier à atteindre l'objectif l'emporte." },
}

-- ===== environnements (decor ET particularites tactiques) =====
C.ENVIRONNEMENTS = {
	forteresse = { nom = "Forteresse royale", texte = "Remparts en hauteur, tours de garde et zones protectrices." },
	glace = { nom = "Citadelle de glace", texte = "La glace ralentit les déplacements ; seul l'Éclaireur y court librement." },
	temple = { nom = "Temple ancien", texte = "Piliers, autels d'énergie et estrades sacrées." },
	cristaux = { nom = "Vallée des cristaux", texte = "Cristaux géants qui coupent la vue, bosquets de cristal pour se couvrir." },
	iles = { nom = "Îles suspendues", texte = "Le vide coupe les chemins mais laisse passer la magie et les regards." },
}

-- ===== scenarios (cartes de la ligne 7 = camp ennemi a la ligne 1 = ton camp) =====
-- unites : { type, x, y [, chef] } ; cartes symetriques pour les objectifs symetriques (verifiees par simulation)
local function formation(gx, gy, lx, ly, mx, my, ex, ey)
	return { { "gardien", gx, gy }, { "lancier", lx, ly }, { "mage", mx, my }, { "eclaireur", ex, ey } }
end
local function miroir(f) local r = {} for i, u in ipairs(f) do r[i] = { u[1], 8 - u[2], 8 - u[3], u[4] } end return r end
local STD = formation(4, 2, 3, 2, 4, 1, 5, 2)
C.SCENARIOS = {
	{ id = "cour", nom = "La Cour d'honneur", env = "forteresse", objectif = "elimination", limite = 16, ref = 9,
		carte = { ".^...^.", ".#...#.", "...o...", "*.#+#.*", "...o...", ".#...#.", ".^...^." },
		joueur = STD, ia = miroir(STD) },
	{ id = "remparts", nom = "Les Remparts", env = "forteresse", objectif = "priorite", limite = 12, ref = 8,
		carte = { "#.....#", "..#.#..", "..^o^..", ".*...*.", "..+.+..", ".......", "......." },
		joueur = formation(4, 2, 3, 1, 4, 1, 6, 1), ia = { { "gardien", 4, 7, true }, { "lancier", 4, 6 }, { "mage", 2, 6 }, { "eclaireur", 6, 6 } } },
	{ id = "lac", nom = "Le Lac gelé", env = "glace", objectif = "cristal", limite = 16, ref = 9,
		carte = { "..#.#..", "=.....=", ".==.==.", "+..#..+", ".==.==.", "=.....=", "..#.#.." },
		cristaux = { J = { 4, 1 }, I = { 4, 7 } },
		joueur = formation(4, 2, 3, 2, 2, 1, 6, 1), ia = miroir(formation(4, 2, 3, 2, 2, 1, 6, 1)) },
	{ id = "glaciers", nom = "Les Glaciers", env = "glace", objectif = "zones", limite = 12, ref = 8, points = 8,
		carte = { ".......", ".=#.#=.", "=..*..=", "..=.=..", "=..*..=", ".=#.#=.", "......." },
		zones = { { 1, 4 }, { 4, 4 }, { 7, 4 } },
		joueur = formation(4, 1, 3, 1, 5, 1, 4, 2), ia = miroir(formation(4, 1, 3, 1, 5, 1, 4, 2)) },
	{ id = "autel", nom = "L'Autel du Temple", env = "temple", objectif = "defense", limite = 7, ref = 7, points = 3,
		carte = { "...^...", ".#...#.", "..+.+..", "#.*.*.#", "...o...", ".#...#.", "......." },
		defense = { { 3, 2 }, { 4, 2 }, { 5, 2 } },
		joueur = STD, ia = formation(4, 6, 3, 6, 4, 7, 5, 6) },
	{ id = "colonnades", nom = "Les Colonnades", env = "temple", objectif = "elimination", limite = 16, ref = 9,
		carte = { "..#.#..", "+.....+", ".#.^.#.", "..o.o..", ".#.^.#.", "+.....+", "..#.#.." },
		joueur = STD, ia = miroir(STD) },
	{ id = "faille", nom = "La Faille de cristal", env = "cristaux", objectif = "zones", limite = 12, ref = 8, points = 8,
		carte = { "...*...", ".#.+.#.", "*..#..*", ".......", "*..#..*", ".#.+.#.", "...*..." },
		zones = { { 2, 4 }, { 4, 4 }, { 6, 4 } },
		joueur = STD, ia = miroir(STD) },
	{ id = "prismes", nom = "Le Jardin des prismes", env = "cristaux", objectif = "cristal", limite = 16, ref = 9,
		carte = { "*.....*", ".#*.*#.", "...+...", ".#.#.#.", "...+...", ".#*.*#.", "*.....*" },
		cristaux = { J = { 4, 1 }, I = { 4, 7 } },
		joueur = formation(4, 2, 3, 1, 5, 1, 2, 1), ia = miroir(formation(4, 2, 3, 1, 5, 1, 2, 1)) },
	{ id = "ponts", nom = "Les Ponts suspendus", env = "iles", objectif = "elimination", limite = 16, ref = 9,
		carte = { "...^...", ".~...~.", ".~.+.~.", "~..~..~", ".~.+.~.", ".~...~.", "...^..." },
		joueur = STD, ia = miroir(STD) },
	{ id = "archipel", nom = "L'Archipel", env = "iles", objectif = "priorite", limite = 12, ref = 8,
		carte = { "~.^.^.~", "~..o..~", "..~.~..", "+.....+", "..~.~..", ".......", "~.....~" },
		joueur = STD, ia = { { "lancier", 4, 7, true }, { "gardien", 4, 6 }, { "mage", 3, 7 }, { "eclaireur", 5, 7 } } },
}
-- tutoriel interactif (joue localement, sans aucune recompense) : deux mannequins, un cristal a capturer
C.TUTORIEL = { id = "tutoriel", nom = "Leçon du Conseil", env = "forteresse", objectif = "cristal", limite = 99, ref = 99,
	carte = { ".......", ".#...#.", ".......", "....+..", ".......", ".......", "......." },
	cristaux = { J = { 4, 1 }, I = { 5, 7 } },
	joueur = { { "gardien", 5, 1 }, { "lancier", 3, 3 }, { "mage", 4, 2 }, { "eclaireur", 6, 2 } },
	ia = { { "gardien", 3, 5 }, { "lancier", 5, 5 } } }

C.PAR_ID = {}
for i, sc in ipairs(C.SCENARIOS) do sc.index = i; C.PAR_ID[sc.id] = sc end

-- ===== partie =====
C.TOUR_JOUEUR_MAX = 150        -- secondes : au-dela, le tour se termine tout seul (situation bloquee / absence)
C.INACTIF_MAX = 3              -- tours termines d'office d'affilee => la partie s'arrete (defaite)
C.DUREE_MAX = 35 * 60          -- duree maximale d'une partie (s) : egalite au-dela
C.ACTION_IA = 1.15             -- duree d'animation d'une action de l'IA (s)
C.BUDGET_IA = 2.5              -- temps de calcul maximal de l'IA par tour (s), calcul etale pour ne pas ralentir le serveur

-- ===== score (comparable entre scenarios : la vitesse est mesuree par rapport au nombre de tours de reference) =====
C.SCORE = { base = { 1000, 1500, 2200, 3000 }, survivant = 150, pv = 300, tourGagne = 100, eliminee = 40 }
function C.Note(res)
	if not res.victoire then return res.egalite and "=" or "—" end
	local p = 0
	if res.pertes == 0 then p += 2 elseif res.pertes == 1 then p += 1 end
	if res.tours <= res.ref then p += 1 end
	if res.pvPourcent >= 0.6 then p += 1 end
	return ({ [0] = "C", [1] = "B", [2] = "A", [3] = "A+", [4] = "S", [5] = "S" })[p] or "C"
end
-- epreuve finale (preparation) : energie disponible dans Azure Network selon les unites survivantes de Sapphire Tactics
C.EPREUVE = { energieBase = 0, energieParSurvivant = 25 }
C.RECORD = { valeur = "score", sens = "max", unite = "points", secondaires = { "tours", "survivants" } }

-- ===== textes de l'interface commune (menu, resultats) =====
function C.InfoCarte(D)
	local t = { normal = "Idéal pour apprendre", avance = "Terrain et capacités maîtrisés", expert = "Anticipation sur un coup", hyper = "Recherche de combinaisons" }
	return t[D.id] or ""
end
function C.TexteRecord(r)
	return (r.score and tostring(r.score) or "—"), ((r.victoires or 0) .. " victoire(s)" .. (r.meilleursTours and ("   ·   " .. r.meilleursTours .. " tours") or ""))
end
function C.LignePrincipale(res)
	if res.abandon then return "PARTIE", "ABANDONNÉE" end
	return (res.victoire and "VICTOIRE" or (res.egalite and "ÉGALITÉ" or "DÉFAITE")) .. "  ·  SCORE", tostring(res.score or 0)
end
function C.LignesResultats(res)
	return {
		{ "SCÉNARIO", (res.scenarioNom or "?") },
		{ "OBJECTIF", (C.OBJECTIFS[res.objectif] and C.OBJECTIFS[res.objectif].nom or "?") },
		{ "TOURS  (référence)", (res.tours or 0) .. "  (" .. (res.ref or 0) .. ")" },
		{ "UNITÉS SURVIVANTES", (res.survivants or 0) .. " / 4" },
		{ "UNITÉS ENNEMIES ÉLIMINÉES", (res.eliminees or 0) .. " / 4" },
	}
end

return C
