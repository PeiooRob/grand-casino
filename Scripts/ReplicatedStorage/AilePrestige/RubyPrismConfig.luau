-- RubyPrismConfig : reglages PARTAGES de Ruby Prism (Salon Rubis, Aile Prestige).
-- Lu par le serveur (generation, controle, recompenses) et par le client (affichage).
local C = {}

C.ID = "RubyPrism"              -- sauvegarde : AilePrestige.Rubis.RubyPrism
C.SALON = "Rubis"
C.ATTRIBUT_BORNE = "RUBY_PRISM"
C.JEU_STATS = "rubyprism"
C.TITRE = "RUBY PRISM"
C.SOUS_TITRE = "Salon Rubis  ·  Aile Prestige  ·  Solo"

-- couleurs (masque : 1 rouge, 2 vert, 4 bleu)
C.COULEURS = {
	[1] = { nom = "Rubis", couleur = Color3.fromRGB(255, 36, 72) },
	[2] = { nom = "Émeraude", couleur = Color3.fromRGB(40, 230, 120) },
	[3] = { nom = "Topaze", couleur = Color3.fromRGB(255, 196, 50) },
	[4] = { nom = "Saphir", couleur = Color3.fromRGB(60, 130, 255) },
	[5] = { nom = "Améthyste", couleur = Color3.fromRGB(196, 70, 255) },
	[6] = { nom = "Aigue-marine", couleur = Color3.fromRGB(60, 235, 235) },
	[7] = { nom = "Diamant", couleur = Color3.fromRGB(255, 250, 238) },
}

-- difficultes : parametres du generateur procedural (verifie par le solveur)
--   tours = virages par rayon, par = nombre de mouvements minimal exige, frac = part maximale des positions gagnantes
C.DIFFICULTES = {
	{ id = "normal", nom = "NORMAL", taille = 5, texte = "Miroirs et premiers rayons", couleur = Color3.fromRGB(255, 120, 150),
		sources = { 1, 1 }, couleursSources = { 1 }, obstacles = { 1, 2 }, tours = { 2, 4 }, pTour = 0.5, prismes = { 0, 0 }, filtres = { 0, 0 },
		cristaux = { 1, 2 }, melange = false, sceaux = { 0, 0 }, pFixe = 0.1, leurres = { 1, 1 },
		mobilesMin = 3, mobilesMax = 6, parMin = 2, parMax = 4, fracMax = 0.13, essentielsMin = 2, tempsRef = 60, base = 1000 },
	{ id = "avance", nom = "AVANCÉ", taille = 7, texte = "Plusieurs cristaux, prismes et obsidienne", couleur = Color3.fromRGB(255, 80, 110),
		sources = { 2, 2 }, couleursSources = { 1, 4 }, obstacles = { 3, 5 }, tours = { 3, 4 }, pTour = 0.45, prismes = { 0, 1 }, filtres = { 0, 0 },
		cristaux = { 2, 3 }, melange = false, sceaux = { 0, 0 }, pFixe = 0.15, leurres = { 1, 2 },
		mobilesMin = 5, mobilesMax = 10, parMin = 3, parMax = 6, fracMax = 0.08, essentielsMin = 3, tempsRef = 120, base = 2000 },
	{ id = "expert", nom = "EXPERT", taille = 8, texte = "Filtres, prismes et couleurs mélangées", couleur = Color3.fromRGB(230, 30, 70),
		sources = { 2, 2 }, couleursSources = { 7, 1, 4 }, obstacles = { 4, 6 }, tours = { 3, 5 }, pTour = 0.5, prismes = { 1, 2 }, filtres = { 1, 2 },
		cristaux = { 3, 4 }, melange = true, sceaux = { 0, 0 }, pFixe = 0.15, leurres = { 2, 3 },
		mobilesMin = 8, mobilesMax = 14, parMin = 5, parMax = 9, fracMax = 0.03, essentielsMin = 6, tempsRef = 180, base = 3500 },
	{ id = "hyper", nom = "HYPER", taille = 8, texte = "3 énigmes d'affilée, sceaux noirs et chrono", couleur = Color3.fromRGB(255, 200, 90),
		sources = { 2, 3 }, couleursSources = { 7, 1, 4, 2 }, obstacles = { 4, 7 }, tours = { 4, 6 }, pTour = 0.5, prismes = { 1, 3 }, filtres = { 1, 2 },
		cristaux = { 4, 5 }, melange = true, sceaux = { 1, 2 }, pFixe = 0.12, leurres = { 2, 3 },
		mobilesMin = 9, mobilesMax = 16, parMin = 7, parMax = 11, fracMax = 0.02, essentielsMin = 7, tempsRef = 140, base = 5000,
		serie = 3, limite = 480 },
}

-- les cinq etoiles permanentes (recompenses versees une seule fois par etoile)
-- repartition minimale des elements sur le plateau (part lignes x colonnes utilisees), verifiee par le generateur
C.DIFFICULTES[2].couvertureMin = 0.35
C.DIFFICULTES[3].couvertureMin = 0.45
C.DIFFICULTES[4].couvertureMin = 0.55

C.ETOILES = {
	{ texte = "Résoudre une énigme Normal ou plus", credits = 400, xp = 150 },
	{ texte = "Résoudre une énigme Avancé ou plus", credits = 800, xp = 250 },
	{ texte = "Résoudre une énigme Expert ou Hyper", credits = 1500, xp = 400 },
	{ texte = "Expert ou Hyper : mouvements de référence", credits = 2500, xp = 600 },
	{ texte = "Hyper : 3 énigmes d'affilée en moins de 8 min", credits = 4000, xp = 1000 },
}

-- score d'une enigme resolue
function C.ScoreEnigme(D, coups, par, temps)
	local efficacite = par / math.max(par, coups)
	local bonusTemps = math.max(0, 1 - temps / D.tempsRef) * 0.5
	return math.floor(D.base * (efficacite + bonusTemps) + 0.5)
end

function C.Note(coups, par, temps, D, resolu)
	if not resolu then return "D" end
	if coups <= par and temps <= D.tempsRef * 0.4 then return "S+" end
	if coups <= par then return "S" end
	if coups <= par * 1.5 then return "A" end
	if coups <= par * 2 then return "B" end
	return "C"
end

-- etoiles remplies par un resultat (la verification finale est faite par le serveur)
function C.EtoilesRemplies(res, diff)
	local ok = res.valide ~= false and (res.resolues or 0) >= 1
	return {
		ok and diff >= 1,
		ok and diff >= 2,
		ok and diff >= 3,
		ok and diff >= 3 and res.parAtteint == true,
		ok and diff == 4 and res.termine == true and (res.resolues or 0) >= 3 and res.dansLeTemps == true,
	}
end

function C.Temps(s)
	s = math.max(0, math.floor(s))
	return string.format("%d:%02d", s // 60, s % 60)
end

local function milliers(n)
	local s = tostring(math.floor(n))
	local r = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (r:gsub("^ ", ""))
end
C.Milliers = milliers

-- affichage du menu et des resultats (utilise par l'ecran commun des jeux de l'Aile)
function C.InfoCarte(D)
	if D.serie then return D.taille .. " × " .. D.taille .. "   ·   " .. D.serie .. " énigmes   ·   " .. C.Temps(D.limite) end
	return D.taille .. " × " .. D.taille .. "   ·   1 énigme"
end
function C.TexteRecord(r)
	if not r then return nil end
	return milliers(r.score or 0), C.Temps(r.temps or 0) .. "   ·   " .. (r.coups or 0) .. " mouv.   ·   " .. (r.note or "")
end
function C.LignesResultats(res)
	local l = {
		{ "ÉNIGMES RÉSOLUES", (res.resolues or 0) .. " / " .. (res.nbEnigmes or 1) },
		{ "TEMPS", C.Temps(res.temps or 0) },
		{ "MOUVEMENTS  ·  RÉFÉRENCE", (res.coups or 0) .. "  ·  " .. (res.par or 0) },
		{ "ANNULATIONS  ·  RECOMMENCEMENTS", (res.annulations or 0) .. "  ·  " .. (res.recommencements or 0) },
	}
	if res.serie then l[#l + 1] = { "SÉRIE HYPER", res.dansLeTemps and "dans le temps ✓" or "temps dépassé" } end
	return l
end

return C
