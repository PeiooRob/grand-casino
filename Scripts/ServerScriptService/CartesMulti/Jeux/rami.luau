-- Rami A PLUSIEURS (2 a 6 joueurs) pour les tables du 3e etage. Logique PURE (aucun reseau).
-- Regles (les memes qu'au 2e etage) :
--  * 10 cartes chacun ; a son tour on pioche (pioche ou carte du dessus de la defausse), puis on defausse une carte
--  * on ne peut pas rejeter aussitot la carte qu'on vient de ramasser
--  * combinaisons : brelans/carres (meme valeur) et suites de 3+ cartes de la meme couleur (l'As est bas)
--  * on POSE (fin de manche) en defaussant, si ses cartes isolees valent 10 points ou moins (figures = 10)
--  * classement : points isoles du plus petit au plus grand. Si un adversaire fait aussi bien ou mieux que
--    celui qui pose, celui-ci est "sous-coupe" et finit dernier. Rami sec (0 point) : toujours premier.
--  * plus que 2 cartes dans la pioche : manche nulle, classement aux points isoles
-- Cartes : 1..52 (2 joueurs) ou 1..104 (deux paquets a partir de 3 joueurs).
local M = {}

local NOMS_RANG = { "A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "V", "D", "R" }
local SYMBOLES = { "♠", "♥", "♦", "♣" }
local band, bor, bnot, lshift = bit32.band, bit32.bor, bit32.bnot, bit32.lshift
local function rang(c) return ((c - 1) % 52) % 13 + 1 end
local function couleur(c) return ((c - 1) % 52) // 13 + 1 end
local function nom(c) return NOMS_RANG[rang(c)] .. SYMBOLES[couleur(c)] end
local function valeur(c) local r = rang(c); return r >= 10 and 10 or r end
M.rang, M.couleur, M.nom, M.valeur = rang, couleur, nom, valeur

local function melanger(t, rng)
	for i = #t, 2, -1 do local j = rng:NextInteger(1, i); t[i], t[j] = t[j], t[i] end
	return t
end
local function sansIndex(t, i) local r = {}; for k, v in ipairs(t) do if k ~= i then r[#r + 1] = v end end; return r end

-- Meilleure repartition en combinaisons (minimise les points isoles). Gere les doublons (deux paquets).
function M.analyse(cartes)
	local n = #cartes
	local melds = {}
	-- brelans et carres
	local parRang = {}
	for i, c in ipairs(cartes) do local r = rang(c); parRang[r] = parRang[r] or {}; table.insert(parRang[r], i) end
	for _, idx in pairs(parRang) do
		local m = #idx
		if m >= 3 then
			for a = 1, m do for b = a + 1, m do for c = b + 1, m do
				table.insert(melds, { idx[a], idx[b], idx[c] })
				for d = c + 1, m do table.insert(melds, { idx[a], idx[b], idx[c], idx[d] }) end
			end end end
		end
	end
	-- suites : une carte par valeur, toutes les variantes si une valeur est en double
	local parCouleur = {}
	for i, c in ipairs(cartes) do
		local s, r = couleur(c), rang(c)
		parCouleur[s] = parCouleur[s] or {}
		parCouleur[s][r] = parCouleur[s][r] or {}
		table.insert(parCouleur[s][r], i)
	end
	for _, parR in pairs(parCouleur) do
		local r = 1
		while r <= 13 do
			if parR[r] then
				local fin = r
				while parR[fin + 1] do fin += 1 end
				for a = r, fin do for b = a + 2, fin do
					local combos = { {} }
					for x = a, b do
						local nouv = {}
						for _, cb in ipairs(combos) do for _, ii in ipairs(parR[x]) do local cp = table.clone(cb); cp[#cp + 1] = ii; nouv[#nouv + 1] = cp end end
						combos = nouv
					end
					for _, cb in ipairs(combos) do table.insert(melds, cb) end
				end end
				r = fin + 1
			else r += 1 end
		end
	end
	local masques = {}
	for _, mm in ipairs(melds) do
		local mk = 0
		for _, i in ipairs(mm) do mk = bor(mk, lshift(1, i - 1)) end
		table.insert(masques, { mk = mk, idx = mm })
	end
	local val = {}
	for i, c in ipairs(cartes) do val[i] = valeur(c) end
	local memo, choix = {}, {}
	local function f(mask)
		if mask == 0 then return 0 end
		local v = memo[mask]; if v then return v end
		local i = 1
		while band(mask, lshift(1, i - 1)) == 0 do i += 1 end
		local bit = lshift(1, i - 1)
		local best = val[i] + f(band(mask, bnot(bit)))
		local ch = 0
		for k, mm in ipairs(masques) do
			if band(mm.mk, bit) ~= 0 and band(mm.mk, mask) == mm.mk then
				local r = f(band(mask, bnot(mm.mk)))
				if r < best then best = r; ch = k end
			end
		end
		memo[mask] = best; choix[mask] = ch
		return best
	end
	local plein = (n == 0) and 0 or (lshift(1, n) - 1)
	local dw = f(plein)
	local groupes, reste = {}, {}
	local mask = plein
	while mask ~= 0 do
		local i = 1
		while band(mask, lshift(1, i - 1)) == 0 do i += 1 end
		local ch = choix[mask]
		if ch and ch ~= 0 then
			local g = {}
			for _, ii in ipairs(masques[ch].idx) do g[#g + 1] = cartes[ii] end
			table.sort(g, function(x, y) if rang(x) ~= rang(y) then return rang(x) < rang(y) end return couleur(x) < couleur(y) end)
			table.insert(groupes, g)
			mask = band(mask, bnot(masques[ch].mk))
		else
			reste[#reste + 1] = cartes[i]
			mask = band(mask, bnot(lshift(1, i - 1)))
		end
	end
	return { groupes = groupes, reste = reste, valeurReste = dw }
end
local analyse = M.analyse

function M.nouveau(n, rng)
	local paquets = (n >= 3) and 2 or 1
	local pioche = {}
	for c = 1, 52 * paquets do pioche[c] = c end
	melanger(pioche, rng)
	local e = { n = n, rng = rng, paquets = paquets, pioche = pioche, defausse = {}, mains = {}, tourDe = rng:NextInteger(1, n),
		phase = "piocher", ramassee = nil, fini = false, resultat = nil, ramasses = {} }
	for k = 1, n do e.mains[k] = {}; e.ramasses[k] = {} end
	for _ = 1, 10 do for k = 1, n do table.insert(e.mains[k], table.remove(e.pioche)) end end
	e.defausse[1] = table.remove(e.pioche)
	return e
end

local function haut(e) return e.defausse[#e.defausse] end
local function suivant(e, k) return k % e.n + 1 end

-- fin de manche : classement aux points isoles
local function terminer(e, poseur)
	e.fini = true
	e.phase = "fin"
	local pts, anas = {}, {}
	for k = 1, e.n do anas[k] = analyse(e.mains[k]); pts[k] = anas[k].valeurReste end
	local sousCoupe = false
	if poseur and pts[poseur] > 0 then
		for k = 1, e.n do if k ~= poseur and pts[k] <= pts[poseur] then sousCoupe = true end end
	end
	local ordre = {}
	for k = 1, e.n do ordre[k] = k end
	table.sort(ordre, function(a, b)
		if poseur then
			if a == poseur then return not sousCoupe end
			if b == poseur then return sousCoupe end
		end
		if pts[a] ~= pts[b] then return pts[a] < pts[b] end
		return a < b
	end)
	e.resultat = { poseur = poseur, sec = poseur ~= nil and pts[poseur] == 0, sousCoupe = sousCoupe, nul = poseur == nil, points = pts, ordre = ordre }
end

-- ===== interface du moteur =====
function M.tour(e) if e.fini then return nil end return e.tourDe end
function M.fini(e) return e.fini end

local function piocher(e, k)
	if #e.pioche <= 2 then terminer(e, nil); return "Plus de cartes à piocher : manche nulle." end
	local c = table.remove(e.pioche)
	table.insert(e.mains[k], c)
	e.phase = "defausser"; e.ramassee = nil
	return "pioche une carte", c
end
local function ramasser(e, k)
	local c = table.remove(e.defausse)
	if not c then return nil end
	table.insert(e.mains[k], c)
	table.insert(e.ramasses[k], c)
	e.phase = "defausser"; e.ramassee = c
	return "ramasse " .. nom(c), c
end
local function defausser(e, k, i)
	local c = table.remove(e.mains[k], i)
	table.insert(e.defausse, c)
	e.phase = "piocher"; e.ramassee = nil
	e.tourDe = suivant(e, k)
	return "défausse " .. nom(c)
end
local function poser(e, k, i)
	local c = table.remove(e.mains[k], i)
	table.insert(e.defausse, c)
	terminer(e, k)
	local r = e.resultat
	if r.sec then return "défausse " .. nom(c) .. " et POSE : RAMI SEC !" end
	return ("défausse %s et POSE avec %d point%s isolé%s%s"):format(nom(c), r.points[k], r.points[k] > 1 and "s" or "", r.points[k] > 1 and "s" or "", r.sousCoupe and "... mais se fait sous-couper !" or " !")
end

function M.action(e, k, a)
	if e.fini then return false, "fini" end
	if e.tourDe ~= k then return false, "pas_ton_tour" end
	if a.type == "piocher" then
		if e.phase ~= "piocher" then return false, "deja_pioche" end
		return true, nil, (piocher(e, k))
	elseif a.type == "ramasser" then
		if e.phase ~= "piocher" then return false, "deja_pioche" end
		local txt = ramasser(e, k)
		if not txt then return false, "defausse_vide" end
		return true, nil, txt
	elseif a.type == "defausser" or a.type == "poser" then
		if e.phase ~= "defausser" then return false, "pioche_d_abord" end
		local id = a.carte
		if type(id) ~= "number" or id % 1 ~= 0 then return false, "format" end
		local i = table.find(e.mains[k], id)
		if not i then return false, "carte_inconnue" end
		if id == e.ramassee then return false, "carte_ramassee" end
		if a.type == "defausser" then return true, nil, defausser(e, k, i) end
		if analyse(sansIndex(e.mains[k], i)).valeurReste > 10 then return false, "trop_de_points" end
		return true, nil, poser(e, k, i)
	end
	return false, "action_inconnue"
end

-- ===== ordinateur =====
-- meilleure carte a defausser : points isoles minimaux, puis la plus grosse carte ; evite d'aider le suivant
local function meilleureDefausse(e, k, cartes, interdit)
	local best, bi, bdw = math.huge, nil, nil
	local pris = e.ramasses[suivant(e, k)] or {}
	for i, c in ipairs(cartes) do
		if c ~= interdit then
			local dw = analyse(sansIndex(cartes, i)).valeurReste
			local score = dw * 100 - valeur(c)
			for _, p in ipairs(pris) do
				if rang(p) == rang(c) or (couleur(p) == couleur(c) and math.abs(rang(p) - rang(c)) <= 1) then score += 20 end
			end
			if score < best then best = score; bi = i; bdw = dw end
		end
	end
	return bi, bdw
end
function M.ia(e, k)
	local textes = {}
	if e.fini or e.tourDe ~= k then return textes end
	local main = e.mains[k]
	if e.phase == "piocher" then
		local base = analyse(main).valeurReste
		local top = haut(e)
		local prend = false
		if top then
			local avec = table.clone(main); table.insert(avec, top)
			local _, dwTop = meilleureDefausse(e, k, avec, top)
			if dwTop and base - dwTop >= 3 then prend = true end
		end
		if prend then textes[#textes + 1] = (ramasser(e, k))
		else
			local txt = piocher(e, k)
			textes[#textes + 1] = txt
			if e.fini then return textes end
		end
	end
	local bi, dw = meilleureDefausse(e, k, main, e.ramassee)
	if bi and dw <= 7 then
		-- l'ordinateur ne pose que s'il pense ne pas se faire sous-couper (estimation : 7 points ou moins)
		textes[#textes + 1] = poser(e, k, bi)
		return textes
	end
	textes[#textes + 1] = defausser(e, k, bi)
	return textes
end
M.auto = M.ia

-- ===== vues =====
function M.vue(e, k)
	local main = e.mains[k]
	local ana = analyse(main)
	local reste = table.clone(ana.reste)
	table.sort(reste, function(a, b) if couleur(a) ~= couleur(b) then return couleur(a) < couleur(b) end return rang(a) < rang(b) end)
	local apres = nil
	if e.tourDe == k and e.phase == "defausser" and not e.fini then
		apres = {}
		for i, c in ipairs(main) do
			if c ~= e.ramassee then apres[tostring(c)] = analyse(sansIndex(main, i)).valeurReste end
		end
	end
	return {
		groupes = ana.groupes, reste = reste, points = ana.valeurReste, phase = (e.tourDe == k) and e.phase or "attente",
		haut = haut(e), pioche = #e.pioche, ramassee = e.ramassee, apres = apres, paquets = e.paquets,
	}
end
function M.vuePublique(e)
	local r = {}
	for k = 1, e.n do r[k] = #e.mains[k] .. " cartes" end
	return r
end
function M.dessus(e) return haut(e) end
function M.nbCartes(e) local r = {} for k = 1, e.n do r[k] = #e.mains[k] end return r end
function M.classement(e)
	if e.resultat then return e.resultat.ordre end
	local r = {} for k = 1, e.n do r[k] = k end return r
end
function M.infoFin(e)
	local r = {}
	for k = 1, e.n do
		local p = e.resultat and e.resultat.points[k] or 0
		local t = p .. " pt" .. (p > 1 and "s" or "")
		if e.resultat and e.resultat.poseur == k then t = (e.resultat.sec and "rami sec" or "a posé · " .. t) end
		r[k] = t
	end
	return r
end
function M.resultat(e, k)
	local r = e.resultat
	if not r then return nil end
	local mes = r.points[k]
	local t
	if r.nul then t = "Manche nulle : plus de cartes à piocher."
	elseif r.poseur == k then
		t = r.sec and "Tu as posé un RAMI SEC !" or (r.sousCoupe and "Tu as posé, mais quelqu'un a fait aussi bien : sous-coupe !" or "Tu as posé et tu remportes la manche !")
	else t = r.sousCoupe and "Le joueur qui a posé s'est fait sous-couper." or "Un autre joueur a posé." end
	return ("%s\nTes points isolés : %d."):format(t, mes)
end

return M
