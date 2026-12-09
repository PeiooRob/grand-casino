-- CrimsonCodeConfig : reglages PARTAGES de Crimson Code (Salon Rubis, Aile Prestige).
-- Lu par le serveur (generation des manches, controle, recompenses) et par le client (affichage, tutoriel).
local C = {}

C.ID = "CrimsonCode"            -- sauvegarde : AilePrestige.Rubis.CrimsonCode
C.SALON = "Rubis"
C.ATTRIBUT_BORNE = "CRIMSON_CODE"
C.JEU_STATS = "crimsoncode"
C.TITRE = "CRIMSON CODE"
C.SOUS_TITRE = "Salon Rubis  ·  Aile Prestige  ·  Solo"

-- difficultes
--   allume / pause : duree d'allumage d'une rune et silence entre deux runes (s), reduits de "acceleration" a chaque manche
--   limite d'une reponse : limiteBase + limiteParRune x runes a toucher (+ bonusMiroir en mode miroir)
--   manches : n = runes rouges a retenir ; inverse ; miroir ; dorees = leurres dores ; melange = true | "leger"
C.DIFFICULTES = {
	{ id = "normal", nom = "NORMAL", texte = "Observer, retenir, reproduire", couleur = Color3.fromRGB(255, 120, 150),
		taille = 3, vies = 3, erreursManche = 3, allume = 0.8, pause = 0.35, acceleration = 0.03,
		limiteBase = 6, limiteParRune = 1.8, bonusMiroir = 0, mult = 1,
		manches = {
			{ n = 3 }, { n = 3 }, { n = 4 }, { n = 4, melange = "leger" }, { n = 5 },
		} },
	{ id = "avance", nom = "AVANCÉ", texte = "Plaques mélangées et ordre inverse", couleur = Color3.fromRGB(255, 80, 110),
		taille = 3, vies = 3, erreursManche = 3, allume = 0.7, pause = 0.3, acceleration = 0.03,
		limiteBase = 5, limiteParRune = 1.5, bonusMiroir = 0, mult = 1.6,
		manches = {
			{ n = 5 }, { n = 5, melange = true }, { n = 5, inverse = true }, { n = 6, melange = true },
			{ n = 6, inverse = true, melange = "leger" }, { n = 7, melange = true },
		} },
	{ id = "expert", nom = "EXPERT", texte = "Miroir, leurres dorés et inverse", couleur = Color3.fromRGB(230, 30, 70),
		taille = 4, vies = 3, erreursManche = 3, allume = 0.62, pause = 0.26, acceleration = 0.025,
		limiteBase = 5, limiteParRune = 1.3, bonusMiroir = 3, mult = 2.4,
		manches = {
			{ n = 7, melange = true }, { n = 7, inverse = true }, { n = 7, dorees = 3 }, { n = 6, miroir = true },
			{ n = 8, melange = true, dorees = 3 }, { n = 7, inverse = true, melange = true }, { n = 9, melange = true },
		} },
	{ id = "hyper", nom = "HYPER", texte = "8 manches, règles combinées, chrono serré", couleur = Color3.fromRGB(255, 196, 90),
		taille = 4, vies = 3, erreursManche = 2, allume = 0.52, pause = 0.2, acceleration = 0.03,
		limiteBase = 4, limiteParRune = 1.1, bonusMiroir = 3, mult = 3.5,
		manches = {
			{ n = 9, melange = true }, { n = 8, inverse = true, melange = true }, { n = 9, dorees = 4, melange = true },
			{ n = 7, miroir = true, melange = true }, { n = 9, inverse = true, dorees = 3 }, { n = 7, miroir = true, inverse = true },
			{ n = 10, melange = true, dorees = 4 }, { n = 10, inverse = true, melange = true },
		} },
}

-- etoiles permanentes (une difficulte superieure valide aussi les etoiles des difficultes inferieures)
C.ETOILES = {
	{ texte = "Terminer une partie Normal ou plus", credits = 400, xp = 150 },
	{ texte = "Terminer une partie Avancé ou plus", credits = 800, xp = 250 },
	{ texte = "Terminer une partie Expert ou Hyper", credits = 1500, xp = 400 },
	{ texte = "Expert ou Hyper : aucune erreur", credits = 2500, xp = 600 },
	{ texte = "Hyper : terminer avec 90 % de précision", credits = 4000, xp = 1000 },
}

-- calendrier d'une manche (secondes)
C.ANNONCE = 2.6              -- carte de la regle avant les runes
C.ANNONCE_NOUVELLE = 4.2     -- premiere apparition d'une regle dans la partie : un peu plus de temps pour la lire
C.MELANGE = 1.6
C.MELANGE_LEGER = 1.2
C.BILAN_REUSSI = 1.9
C.BILAN_RATE = 1.4           -- puis la solution est rejouee (0,45 s par rune)
C.FINALE = 3.2
C.FINALE_PARFAITE = 4.8

function C.Rythme(D, numero)
	local k = math.max(0.6, 1 - D.acceleration * (numero - 1))
	return D.allume * k, (D.allume + D.pause) * k
end

function C.Limite(D, spec, nb)
	return D.limiteBase + D.limiteParRune * nb + ((spec.miroir and D.bonusMiroir) or 0)
end

-- points
function C.PointsRune(D, serie) return math.floor(100 * D.mult * (1 + 0.05 * math.min(serie, 10)) + 0.5) end
function C.BonusManche(D, parfaite, fractionRestante)
	return math.floor(D.mult * (300 + (parfaite and 200 or 0) + 250 * math.clamp(fractionRestante, 0, 1)) + 0.5)
end

function C.Note(res)
	if not res.termine then return "D" end
	local p = res.precision or 0
	if p >= 0.9999 then return "S+" end
	if p >= 0.95 then return "S" end
	if p >= 0.88 then return "A" end
	if p >= 0.78 then return "B" end
	return "C"
end

-- etoiles remplies par une partie (verifie par le serveur)
function C.EtoilesRemplies(res, diff)
	local ok = res.valide ~= false and res.termine == true
	return {
		ok and diff >= 1,
		ok and diff >= 2,
		ok and diff >= 3,
		ok and diff >= 3 and (res.erreurs or 1) == 0,
		ok and diff == 4 and (res.precision or 0) >= 0.9,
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
local function pct(p) return (tostring(math.floor((p or 0) * 1000 + 0.5) / 10):gsub("%.", ",")) .. " %" end
C.Pourcent = pct

-- affichage du menu et des resultats (ecran commun des jeux de l'Aile)
function C.InfoCarte(D)
	return D.taille .. " × " .. D.taille .. "   ·   " .. #D.manches .. " manches   ·   " .. D.vies .. " vies"
end
function C.TexteRecord(r)
	if not r then return nil end
	return milliers(r.score or 0), pct(r.precision) .. "   ·   " .. (r.manches or 0) .. " manches   ·   " .. (r.note or "")
end
function C.LignesResultats(res)
	return {
		{ "MANCHES RÉUSSIES", (res.manches or 0) .. " / " .. (res.nbManches or 0) },
		{ "PRÉCISION", pct(res.precision) },
		{ "BONNES RUNES  ·  ERREURS", (res.bons or 0) .. "  ·  " .. (res.erreurs or 0) },
		{ "MANCHES PARFAITES  ·  VIES", (res.parfaites or 0) .. "  ·  " .. (res.vies or 0) .. " / " .. (res.viesMax or 0) },
		{ "MEILLEURE SÉRIE  ·  TEMPS DE RÉPONSE", (res.comboMax or 0) .. "  ·  " .. C.Temps(res.temps or 0) },
	}
end

return C
