-- RubyPulseConfig : regles PARTAGEES de Ruby Pulse (Salon Rubis, Aile Prestige).
-- Lu par le serveur (qui decide de tout) et par le client (affichage, prediction, tutoriel).
-- Aucune donnee secrete ici : la partition est generee par le serveur et envoyee au fur et a mesure.
local C = {}

C.ID = "RubyPulse"             -- identifiant du jeu (sauvegarde : AilePrestige.Rubis.RubyPulse)
C.SALON = "Rubis"
C.ATTRIBUT_BORNE = "RUBY_PULSE" -- attribut Jeu des bornes du salon
C.JEU_STATS = "rubypulse"      -- nom utilise pour Statistiques / missions
C.TITRE = "RUBY PULSE"
C.SOUS_TITRE = "Salon Rubis  ·  Aile Prestige  ·  Solo"

-- facettes du cristal : 1 Haut, 2 Droite, 3 Bas, 4 Gauche
C.FACETTES = {
	{ nom = "HAUT", dx = 0, dy = -1 },
	{ nom = "DROITE", dx = 1, dy = 0 },
	{ nom = "BAS", dx = 0, dy = 1 },
	{ nom = "GAUCHE", dx = -1, dy = 0 },
}

-- difficultes. fen = fenetres de jugement (+/- secondes) : Parfait, Bien, Juste
-- poids des motifs : {debut de partie, fin de partie} (la partie devient de plus en plus dense)
C.DIFFICULTES = {
	{ id = "normal", nom = "NORMAL", bpm = 96, duree = 60, approche = 1.7, fen = { 0.055, 0.10, 0.15 }, ecartMin = 0.34,
		chevauchement = false, maintien = { 1, 2 }, rafale = { n = { 2, 3 }, sub = { 2 } }, leurre = 0.0,
		motifs = { repos = { 0.55, 0.22 }, simple = { 1, 1 }, double = { 0.08, 0.3 }, maintien = { 0.12, 0.18 }, rafale = { 0.0, 0.16 }, noire = { 0.03, 0.12 } },
		texte = "Découvrir le rythme du cristal", couleur = Color3.fromRGB(255, 120, 150) },
	{ id = "avance", nom = "AVANCÉ", bpm = 110, duree = 70, approche = 1.4, fen = { 0.055, 0.10, 0.15 }, ecartMin = 0.28,
		chevauchement = true, maintien = { 1, 2 }, rafale = { n = { 3, 4 }, sub = { 2 } }, leurre = 0.35,
		motifs = { repos = { 0.4, 0.14 }, simple = { 1, 1 }, double = { 0.22, 0.4 }, maintien = { 0.16, 0.22 }, rafale = { 0.12, 0.3 }, noire = { 0.1, 0.18 } },
		texte = "Doubles, maintiens et premières rafales", couleur = Color3.fromRGB(255, 80, 110) },
	{ id = "expert", nom = "EXPERT", bpm = 124, duree = 80, approche = 1.15, fen = { 0.05, 0.09, 0.135 }, ecartMin = 0.22,
		chevauchement = true, maintien = { 1, 3 }, rafale = { n = { 3, 5 }, sub = { 2, 2, 3 } }, leurre = 0.55,
		motifs = { repos = { 0.28, 0.08 }, simple = { 1, 1 }, double = { 0.3, 0.5 }, maintien = { 0.2, 0.26 }, rafale = { 0.25, 0.45 }, noire = { 0.15, 0.24 } },
		texte = "Rafales rapides et fausses impulsions", couleur = Color3.fromRGB(230, 30, 70) },
	{ id = "hyper", nom = "HYPER", bpm = 138, duree = 90, approche = 0.95, fen = { 0.045, 0.085, 0.125 }, ecartMin = 0.18,
		chevauchement = true, maintien = { 1, 3 }, rafale = { n = { 4, 6 }, sub = { 2, 3, 3 } }, leurre = 0.7,
		motifs = { repos = { 0.2, 0.05 }, simple = { 1, 1 }, double = { 0.36, 0.55 }, maintien = { 0.22, 0.28 }, rafale = { 0.32, 0.6 }, noire = { 0.2, 0.3 } },
		texte = "Pour les réflexes d'exception", couleur = Color3.fromRGB(255, 200, 90) },
}

C.POINTS = { parfait = 300, bien = 180, juste = 80, queue = 150, noire = 50 }
C.POIDS = { parfait = 1, bien = 0.7, juste = 0.4 }
-- multiplicateur selon le combo : {combo minimum, multiplicateur}
C.MULT = { { 0, 1 }, { 10, 2 }, { 25, 3 }, { 50, 4 }, { 100, 5 } }
C.TOLERANCE_RELACHE = 0.12   -- un maintien peut etre relache jusqu'a 0,12 s avant sa fin
C.MARGE_RESEAU = 0.3         -- delai accorde au reseau avant de declarer une impulsion manquee
C.COMPTE_A_REBOURS = 3

C.OBJECTIF_SCORE = 75000
-- une partie ne compte comme "terminee" que si le joueur a vraiment joue (pas de partie laissee tourner sans toucher)
C.PRECISION_MIN_TERMINEE = 40
-- appuis dans le vide : quelques-uns sont toleres, au-dela ils pesent sur la precision (anti-martelage)
C.VIDES = { libres = 5, partNotes = 0.05, poids = 0.2, suspect = 3 }

local function milliers(n)
	local s = tostring(math.floor(n))
	local r = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (r:gsub("^ ", ""))
end
C.Milliers = milliers

-- les cinq etoiles permanentes (les recompenses ne sont versees qu'une fois par etoile)
C.ETOILES = {
	{ texte = "Terminer une partie (40 % de précision minimum)", credits = 400, xp = 150 },
	{ texte = "Atteindre " .. milliers(C.OBJECTIF_SCORE) .. " points", credits = 800, xp = 250 },
	{ texte = "85 % de précision en Avancé ou plus", credits = 1500, xp = 400 },
	{ texte = "Sans-faute en Expert (ou Hyper)", credits = 2500, xp = 600 },
	{ texte = "Terminer Hyper avec 92 % de précision", credits = 4000, xp = 1000 },
}

function C.MultPourCombo(combo)
	local m = 1
	for _, p in ipairs(C.MULT) do if combo >= p[1] then m = p[2] end end
	return m
end

-- prochain palier de multiplicateur (pour l'anneau de progression)
function C.Palier(combo)
	for i, p in ipairs(C.MULT) do
		if combo < p[1] then local prec = C.MULT[i - 1][1]; return (combo - prec) / (p[1] - prec), p[2] end
	end
	return 1, nil
end

-- poids des appuis dans le vide au-dela de la tolerance (ajoute au denominateur de la precision)
function C.PenaliteVides(vides, nbNotes)
	local libres = C.VIDES.libres + C.VIDES.partNotes * (nbNotes or 0)
	return math.max(0, (vides or 0) - libres) * C.VIDES.poids
end

function C.Juger(ecart, fen)
	local a = math.abs(ecart)
	if a <= fen[1] then return "parfait" end
	if a <= fen[2] then return "bien" end
	if a <= fen[3] then return "juste" end
	return nil
end

function C.Note(precision)
	if precision >= 98 then return "S+" end
	if precision >= 95 then return "S" end
	if precision >= 90 then return "A" end
	if precision >= 80 then return "B" end
	if precision >= 70 then return "C" end
	return "D"
end

-- etoiles remplies par un resultat (la verification finale est faite par le serveur)
function C.EtoilesRemplies(res, diff)
	local ok = res.termine == true and res.valide ~= false and (res.precision or 0) >= C.PRECISION_MIN_TERMINEE
	return {
		ok,
		ok and res.score >= C.OBJECTIF_SCORE,
		ok and diff >= 2 and res.precision >= 85,
		ok and diff >= 3 and res.sansFaute == true,
		ok and diff == 4 and res.precision >= 92,
	}
end

return C
