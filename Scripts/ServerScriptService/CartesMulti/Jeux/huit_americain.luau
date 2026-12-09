-- Huit americain A PLUSIEURS (2 a 10 joueurs) pour les tables du 3e etage. Logique PURE (aucun reseau).
-- Regles (les memes qu'au 2e etage) :
--  * on joue une carte de la meme couleur ou de la meme valeur que la carte du dessus
--  * le 8 se joue sur tout et on choisit la nouvelle couleur
--  * le 2 : le joueur suivant pioche 2 cartes, sauf s'il pose lui aussi un 2 (les pioches s'additionnent)
--  * le Valet : le joueur suivant passe son tour (a 2 joueurs, on rejoue)
--  * sans carte jouable on pioche une carte, jusqu'a pouvoir jouer
--  * le premier qui vide sa main gagne ; les autres sont classes par nombre de cartes restantes
-- Cartes : 1..52 (un paquet) ou 1..104 (deux paquets a partir de 6 joueurs). Valeur = ((c-1) % 52) % 13 + 1.
local M = {}

local NOMS_RANG = { "A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "V", "D", "R" }
local SYMBOLES = { "♠", "♥", "♦", "♣" }
local function rang(c) return ((c - 1) % 52) % 13 + 1 end
local function couleur(c) return ((c - 1) % 52) // 13 + 1 end
local function nom(c) return NOMS_RANG[rang(c)] .. SYMBOLES[couleur(c)] end
M.rang, M.couleur, M.nom = rang, couleur, nom

local function melanger(t, rng)
	for i = #t, 2, -1 do local j = rng:NextInteger(1, i); t[i], t[j] = t[j], t[i] end
	return t
end
local function valeurPoints(c)
	local r = rang(c)
	if r == 8 then return 50 elseif r == 1 then return 1 elseif r >= 11 then return 10 end
	return r
end

function M.nouveau(n, rng)
	local paquets = (n >= 6) and 2 or 1
	local pioche = {}
	for c = 1, 52 * paquets do pioche[c] = c end
	melanger(pioche, rng)
	local parMain = (n <= 4) and 7 or ((n <= 7) and 6 or 5)
	local e = { n = n, rng = rng, paquets = paquets, pioche = pioche, defausse = {}, mains = {}, tourDe = rng:NextInteger(1, n),
		imposee = nil, aPiocher = 0, passes = 0, fini = false, gagnant = nil, aPioche = false }
	for k = 1, n do e.mains[k] = {} end
	for _ = 1, parMain do for k = 1, n do table.insert(e.mains[k], table.remove(e.pioche)) end end
	local depart
	repeat
		depart = table.remove(e.pioche)
		local r = rang(depart)
		if r == 8 or r == 2 or r == 11 then table.insert(e.pioche, 1, depart); depart = nil end
	until depart
	e.defausse[1] = depart
	return e
end

local function haut(e) return e.defausse[#e.defausse] end
local function suivant(e, k) return k % e.n + 1 end

local function jouable(e, c)
	if e.aPiocher > 0 then return rang(c) == 2 end
	if rang(c) == 8 then return true end
	if e.imposee then return couleur(c) == e.imposee end
	local t = haut(e)
	return couleur(c) == couleur(t) or rang(c) == rang(t)
end
local function legaux(e, k)
	local r = {}
	for i, c in ipairs(e.mains[k]) do if jouable(e, c) then r[#r + 1] = i end end
	return r
end
local function recharger(e)
	if #e.pioche > 0 then return true end
	if #e.defausse <= 1 then return false end
	local top = table.remove(e.defausse)
	e.pioche = melanger(e.defausse, e.rng)
	e.defausse = { top }
	return true
end
local function tirer(e, k)
	if not recharger(e) then return nil end
	local c = table.remove(e.pioche)
	table.insert(e.mains[k], c)
	return c
end
local function finir(e, gagnant)
	e.fini = true
	e.gagnant = gagnant
end
local function passerLaMain(e, k)
	e.tourDe = suivant(e, k)
	e.aPioche = false
end

-- ===== coups =====
local function jouerIndex(e, k, i, choix)
	local main = e.mains[k]
	local c = main[i]
	local r = rang(c)
	table.remove(main, i)
	table.insert(e.defausse, c)
	e.passes = 0
	e.imposee = (r == 8) and choix or nil
	if r == 2 then e.aPiocher += 2 end
	local txt = "joue " .. nom(c)
	if r == 8 then txt ..= " et choisit " .. SYMBOLES[choix] end
	if #main == 0 then finir(e, k); return txt .. " : plus aucune carte, gagné !" end
	if #main == 1 then txt ..= " (dernière carte !)" end
	local prochain = suivant(e, k)
	if r == 11 then
		prochain = suivant(e, prochain)
		txt ..= (e.n == 2) and " et rejoue" or " : le joueur suivant passe son tour"
	end
	if r == 2 then txt ..= (" : +%d à piocher"):format(e.aPiocher) end
	e.tourDe = prochain
	e.aPioche = false
	return txt
end

local function piocherPour(e, k)
	if e.aPiocher > 0 then
		local n = 0
		for _ = 1, e.aPiocher do if tirer(e, k) then n += 1 end end
		e.aPiocher = 0
		passerLaMain(e, k)
		return ("pioche %d carte%s"):format(n, n > 1 and "s" or "")
	end
	local c = tirer(e, k)
	if not c then
		-- plus rien a piocher : on passe ; si tout le monde passe, on compte les cartes
		e.passes += 1
		passerLaMain(e, k)
		if e.passes >= e.n then
			local best, bk = math.huge, k
			for j = 1, e.n do if #e.mains[j] < best then best = #e.mains[j]; bk = j end end
			finir(e, bk)
		end
		return "ne peut plus piocher et passe son tour"
	end
	e.aPioche = true
	return "pioche une carte", c
end

-- ===== interface du moteur =====
function M.tour(e) if e.fini then return nil end return e.tourDe end
function M.fini(e) return e.fini end

function M.action(e, k, a)
	if e.fini then return false, "fini" end
	if e.tourDe ~= k then return false, "pas_ton_tour" end
	if a.type == "jouer" then
		local id = a.carte
		if type(id) ~= "number" or id % 1 ~= 0 then return false, "format" end
		local i = table.find(e.mains[k], id)
		if not i then return false, "carte_inconnue" end
		if not jouable(e, id) then return false, "carte_interdite" end
		local choix = a.couleur
		if rang(id) == 8 and (type(choix) ~= "number" or choix % 1 ~= 0 or choix < 1 or choix > 4) then return false, "couleur_requise" end
		return true, nil, jouerIndex(e, k, i, choix)
	elseif a.type == "piocher" then
		if e.aPiocher == 0 and #legaux(e, k) > 0 then return false, "coup_possible" end
		local txt = piocherPour(e, k)
		return true, nil, txt
	end
	return false, "action_inconnue"
end

-- ===== ordinateur =====
local function souplesse(main, i)
	local c = main[i]; local r = rang(c)
	if r == 8 then
		local cpt = { 0, 0, 0, 0 }
		for j, x in ipairs(main) do if j ~= i then cpt[couleur(x)] += 1 end end
		return math.max(cpt[1], cpt[2], cpt[3], cpt[4])
	end
	local n = 0
	for j, x in ipairs(main) do if j ~= i and (rang(x) == 8 or couleur(x) == couleur(c) or rang(x) == r) then n += 1 end end
	return n
end
local function meilleureCouleur(e, main, sauf)
	local cpt = { 0, 0, 0, 0 }
	for j, x in ipairs(main) do if j ~= sauf and rang(x) ~= 8 then cpt[couleur(x)] += 1 end end
	local best, sc = 1, -1
	for s = 1, 4 do local v = cpt[s] + e.rng:NextNumber() * 0.4; if v > sc then sc = v; best = s end end
	return best
end
-- un tour complet de l'ordinateur (piocher jusqu'a pouvoir jouer, puis jouer)
function M.ia(e, k)
	local textes = {}
	local nbPioches = 0
	for _ = 1, 60 do
		if e.fini or e.tourDe ~= k then break end
		local main = e.mains[k]
		local lg = legaux(e, k)
		if #lg == 0 then
			local txt = piocherPour(e, k)
			if e.tourDe ~= k or e.fini then
				if nbPioches > 0 then textes[#textes + 1] = ("pioche %d carte%s"):format(nbPioches, nbPioches > 1 and "s" or "") end
				textes[#textes + 1] = txt
				break
			end
			nbPioches += 1
		else
			if nbPioches > 0 then textes[#textes + 1] = ("pioche %d carte%s"):format(nbPioches, nbPioches > 1 and "s" or ""); nbPioches = 0 end
			local prochain = suivant(e, k)
			local menace = #e.mains[prochain] <= 3
			local bestI, bestS = lg[1], -math.huge
			for _, i in ipairs(lg) do
				local c = main[i]; local r = rang(c)
				local s = souplesse(main, i) + e.rng:NextNumber() * 0.6
				if r == 8 then s -= (#main > 2) and 4 or 0 end
				if r == 2 and menace then s += 3 end
				if r == 11 and menace then s += 2 end
				if #main == 2 and r ~= 8 then s += 1 end
				if s > bestS then bestS = s; bestI = i end
			end
			local choix = (rang(main[bestI]) == 8) and meilleureCouleur(e, main, bestI) or nil
			textes[#textes + 1] = jouerIndex(e, k, bestI, choix)
			break
		end
	end
	return textes
end
M.auto = M.ia

-- ===== vues =====
function M.vue(e, k)
	local main = table.clone(e.mains[k])
	table.sort(main, function(a, b)
		local ca, cb = couleur(a), couleur(b)
		if ca ~= cb then return ca < cb end
		if rang(a) ~= rang(b) then return rang(a) < rang(b) end
		return a < b
	end)
	local lg = {}
	if e.tourDe == k and not e.fini then for _, i in ipairs(legaux(e, k)) do lg[#lg + 1] = e.mains[k][i] end end
	return {
		main = main, legaux = lg, haut = haut(e), imposee = e.imposee, aPiocher = e.aPiocher, pioche = #e.pioche,
		peutPiocher = (e.tourDe == k and not e.fini and (e.aPiocher > 0 or #lg == 0)),
		paquets = e.paquets,
	}
end
function M.vuePublique(e)
	local r = {}
	for k = 1, e.n do local n = #e.mains[k]; r[k] = n .. (n > 1 and " cartes" or " carte") end
	return r
end
-- pour l'affichage sur la table en 3D
function M.dessus(e) return haut(e) end
function M.nbCartes(e) local r = {} for k = 1, e.n do r[k] = #e.mains[k] end return r end

function M.classement(e)
	local ordre = {}
	for k = 1, e.n do ordre[k] = k end
	local function pts(k) local s = 0; for _, c in ipairs(e.mains[k]) do s += valeurPoints(c) end; return s end
	table.sort(ordre, function(a, b)
		if a == e.gagnant then return true end
		if b == e.gagnant then return false end
		if #e.mains[a] ~= #e.mains[b] then return #e.mains[a] < #e.mains[b] end
		if pts(a) ~= pts(b) then return pts(a) < pts(b) end
		return a < b
	end)
	return ordre
end
function M.infoFin(e)
	local r = {}
	for k = 1, e.n do local n = #e.mains[k]; r[k] = n .. (n > 1 and " cartes" or " carte") end
	return r
end
function M.resultat(e, k)
	if e.gagnant == k then return "Tu as vidé ta main en premier !" end
	local n = #e.mains[k]
	return ("Il te restait %d carte%s en main."):format(n, n > 1 and "s" or "")
end

return M
