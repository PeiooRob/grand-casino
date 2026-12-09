-- CartesRegles : regles et IA des jeux de cartes (Huit americain, Rami). Logique PURE : aucun acces joueur ni reseau.
-- Cartes : entiers 1..52. Couleur 1=pique 2=coeur 3=carreau 4=trefle ; rang 1=As ... 11=Valet 12=Dame 13=Roi.
local M = {}
local band, bor, bnot, lshift = bit32.band, bit32.bor, bit32.bnot, bit32.lshift

function M.rang(c) return (c - 1) % 13 + 1 end
function M.couleur(c) return (c - 1) // 13 + 1 end
local rang, couleur = M.rang, M.couleur
local NOMS_RANG = { "A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "V", "D", "R" }
local SYMBOLES = { "♠", "♥", "♦", "♣" }
function M.nom(c) return NOMS_RANG[rang(c)] .. SYMBOLES[couleur(c)] end
function M.nomCouleur(s) return SYMBOLES[s] end

local function melanger(t, rng)
	for i = #t, 2, -1 do local j = rng:NextInteger(1, i); t[i], t[j] = t[j], t[i] end
	return t
end
function M.paquet(rng) local t = {}; for c = 1, 52 do t[c] = c end; return melanger(t, rng) end
local function autre(qui) return (qui == "joueur") and "ia" or "joueur" end
local function copie(t) local r = {}; for i, v in ipairs(t) do r[i] = v end; return r end
local function sansIndex(t, i) local r = {}; for k, v in ipairs(t) do if k ~= i then r[#r + 1] = v end end; return r end

-- =====================================================================================
-- HUIT AMERICAIN (2 joueurs : le joueur contre l'ordinateur)
--  * on joue une carte de la meme couleur ou du meme rang que la defausse
--  * le 8 est un joker : on choisit la couleur suivante
--  * le 2 : l'adversaire pioche 2 cartes, sauf s'il pose lui aussi un 2 (les pioches s'additionnent)
--  * le Valet : l'adversaire passe son tour (on rejoue)
--  * sans carte jouable on pioche jusqu'a pouvoir jouer ; le premier a vider sa main gagne
-- =====================================================================================
local Huit = {}
M.Huit = Huit

function Huit.nouveau(rng, defi)
	local e = {
		jeu = "huit_americain", rng = rng, defi = defi and true or false,
		pioche = M.paquet(rng), defausse = {}, mains = { joueur = {}, ia = {} },
		tour = "joueur", imposee = nil, aPiocher = 0, fini = false, gagnant = nil, passes = 0,
		joueurSans = {},   -- couleurs que le joueur n'avait pas la derniere fois qu'il a du piocher (l'IA le retient)
	}
	for _ = 1, 7 do
		table.insert(e.mains.joueur, table.remove(e.pioche))
		table.insert(e.mains.ia, table.remove(e.pioche))
	end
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
Huit.haut = haut

function Huit.jouable(e, c)
	if e.aPiocher > 0 then return rang(c) == 2 end
	if rang(c) == 8 then return true end
	if e.imposee then return couleur(c) == e.imposee end
	local t = haut(e)
	return couleur(c) == couleur(t) or rang(c) == rang(t)
end

function Huit.coupsLegaux(e, qui)
	local r = {}
	for i, c in ipairs(e.mains[qui]) do if Huit.jouable(e, c) then r[#r + 1] = i end end
	return r
end

local function recharger(e)
	if #e.pioche > 0 then return true end
	if #e.defausse <= 1 then return false end
	local top = table.remove(e.defausse)
	local reste = e.defausse
	e.defausse = { top }
	e.pioche = melanger(reste, e.rng)
	return true
end
local function tirer(e, qui)
	if not recharger(e) then return nil end
	local c = table.remove(e.pioche)
	table.insert(e.mains[qui], c)
	return c
end

local function finParComptage(e)
	e.fini = true
	e.gagnant = (#e.mains.joueur < #e.mains.ia) and "joueur" or "ia"
end

-- Joue la carte a l'indice `index` de la main de `qui`. `choix` = couleur choisie (obligatoire pour un 8).
function Huit.jouer(e, qui, index, choix)
	if e.fini then return false, "fini" end
	if e.tour ~= qui then return false, "pas_ton_tour" end
	local main = e.mains[qui]
	local c = main[index]
	if not c then return false, "carte_inconnue" end
	if not Huit.jouable(e, c) then return false, "carte_interdite" end
	local r = rang(c)
	if r == 8 and (type(choix) ~= "number" or choix < 1 or choix > 4 or choix % 1 ~= 0) then return false, "couleur_requise" end
	table.remove(main, index)
	table.insert(e.defausse, c)
	e.passes = 0
	e.imposee = (r == 8) and choix or nil
	if qui == "joueur" then e.joueurSans[couleur(c)] = nil end
	if r == 2 then e.aPiocher += 2 end
	if #main == 0 then e.fini = true; e.gagnant = qui; return true, "gagne" end
	if r ~= 11 then e.tour = autre(qui) end
	return true, (r == 11) and "rejoue" or "ok"
end

-- Pioche : forcee si un 2 est en attente ; sinon seulement quand aucune carte n'est jouable.
function Huit.piocher(e, qui)
	if e.fini then return false, "fini" end
	if e.tour ~= qui then return false, "pas_ton_tour" end
	if e.aPiocher > 0 then
		local tires = 0
		for _ = 1, e.aPiocher do if tirer(e, qui) then tires += 1 end end
		e.aPiocher = 0
		e.tour = autre(qui)
		return true, "penalite", tires
	end
	if #Huit.coupsLegaux(e, qui) > 0 then return false, "coup_possible" end
	local c = tirer(e, qui)
	if qui == "joueur" then e.joueurSans[e.imposee or couleur(haut(e))] = true end
	if not c then
		e.passes += 1
		e.tour = autre(qui)
		if e.passes >= 2 then finParComptage(e) end
		return true, "passe"
	end
	return true, "pioche", c
end

-- souplesse : combien de cartes restantes pourront suivre apres ce coup (plus c'est haut, moins on risque de piocher)
local function flexIA(main, i)
	local c = main[i]; local r = rang(c)
	if r == 8 then
		local comptes = { 0, 0, 0, 0 }
		for k, x in ipairs(main) do if k ~= i then comptes[couleur(x)] += 1 end end
		return math.max(comptes[1], comptes[2], comptes[3], comptes[4])
	end
	local n = 0
	for k, x in ipairs(main) do
		if k ~= i and (rang(x) == 8 or couleur(x) == couleur(c) or rang(x) == r) then n += 1 end
	end
	return n
end

local function choisirCouleur(e, indexCarte)
	local comptes = { 0, 0, 0, 0 }
	for k, c in ipairs(e.mains.ia) do if k ~= indexCarte then comptes[couleur(c)] += 1 end end
	local best, sc = 1, -1
	for s = 1, 4 do
		local v = comptes[s] + e.rng:NextNumber() * 0.4
		if e.defi and e.joueurSans[s] then v += 2 end
		if v > sc then sc = v; best = s end
	end
	return best
end

-- cartes que l'ordinateur ne connait pas : ni dans sa main, ni dans la defausse (donc pioche + main du joueur)
local function inconnues(e)
	local vu = {}
	for _, c in ipairs(e.mains.ia) do vu[c] = true end
	for _, c in ipairs(e.defausse) do vu[c] = true end
	local t = {}
	for c = 1, 52 do if not vu[c] then t[#t + 1] = c end end
	return t
end
-- probabilite (estimee) que le joueur n'ait AUCUNE reponse apres ce coup : il devra piocher
local function pBloque(inc, nbJ, c, couleurChoisie)
	local total = #inc
	if total == 0 then return 0 end
	local r = rang(c)
	local m = 0
	for _, u in ipairs(inc) do
		local ru = rang(u)
		if r == 2 then
			if ru == 2 then m += 1 end
		elseif r == 8 then
			if couleur(u) == couleurChoisie or ru == 8 then m += 1 end
		elseif couleur(u) == couleur(c) or ru == r or ru == 8 then
			m += 1
		end
	end
	return (1 - m / total) ^ nbJ
end

-- Une action de l'ordinateur. Retourne { type="jouer"|"piocher", ... } deja appliquee, avec le resultat.
function Huit.etapeIA(e)
	local main = e.mains.ia
	local legaux = Huit.coupsLegaux(e, "ia")
	if #legaux == 0 then
		local ok, code, extra = Huit.piocher(e, "ia")
		return { type = "piocher", code = code, extra = extra }
	end
	local rng = e.rng
	local nbJ = #e.mains.joueur
	local choisi, couleurPour
	if not e.defi and e.aPiocher == 0 and rng:NextNumber() < 0.12 then
		choisi = legaux[rng:NextInteger(1, #legaux)]         -- le niveau normal se trompe parfois
	else
		local inc = inconnues(e)
		local comptes = { 0, 0, 0, 0 }
		for _, c in ipairs(main) do comptes[couleur(c)] += 1 end
		local scoreMax = -1e9
		for _, i in ipairs(legaux) do
			local c = main[i]; local r = rang(c)
			local s = (e.defi and 1.0 or 0.6) * flexIA(main, i) + 0.1 * comptes[couleur(c)]
			local pour = nil
			if r == 8 then
				-- choisir la couleur qui bloque le plus le joueur tout en gardant de la souplesse
				local meilleur = -1e9
				for cs = 1, 4 do
					local autres = 0
					for k, x in ipairs(main) do if k ~= i and couleur(x) == cs then autres += 1 end end
					local v = (e.defi and 7 or 2) * pBloque(inc, nbJ, c, cs) + 0.6 * autres + rng:NextNumber() * 0.3
					if v > meilleur then meilleur = v; pour = cs end
				end
				s += meilleur
				s += (#main <= 2) and 8 or -5
			else
				s += (e.defi and 7 or 2) * pBloque(inc, nbJ, c, nil)
				if r == 2 then s += (nbJ <= 3) and 6 or 3 end
				if r == 11 then s += 3 end
			end
			if e.aPiocher > 0 and r == 2 then s += 10 end
			if e.defi then
				if e.joueurSans[couleur(c)] and r ~= 8 then s += 3 end
				if nbJ <= 2 and (r == 2 or r == 11) then s += 5 end
			end
			s += rng:NextNumber() * 0.4
			if s > scoreMax then scoreMax = s; choisi = i; couleurPour = pour end
		end
	end
	local c = main[choisi]
	local choix = nil
	if rang(c) == 8 then choix = couleurPour or choisirCouleur(e, choisi) end
	local ok, code = Huit.jouer(e, "ia", choisi, choix)
	return { type = "jouer", carte = c, choix = choix, code = code }
end

-- =====================================================================================
-- RAMI (variante "gin" a 2 joueurs, une seule donne)
--  * 10 cartes chacun ; on pioche (pioche ou defausse) puis on defausse une carte
--  * combinaisons : brelan/carre (meme rang) ou suite (3+ cartes d'une couleur, As bas)
--  * on peut "poser" (finir la manche) en defaussant, si les cartes isolees valent 10 points ou moins
--  * le plus petit total de cartes isolees gagne ; Gin (0 point) = +20, "sous-coupe" = +10 pour l'adversaire
-- =====================================================================================
local Rami = {}
M.Rami = Rami
local function valeur(c) local r = rang(c); return r >= 10 and 10 or r end
Rami.valeur = valeur

-- Meilleure repartition des cartes en combinaisons (minimise les points des cartes isolees).
function Rami.analyse(cartes)
	local n = #cartes
	local melds = {}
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
	local parCouleur = {}
	for i, c in ipairs(cartes) do local s = couleur(c); parCouleur[s] = parCouleur[s] or {}; table.insert(parCouleur[s], { r = rang(c), i = i }) end
	for _, lst in pairs(parCouleur) do
		table.sort(lst, function(a, b) return a.r < b.r end)
		local k = 1
		while k <= #lst do
			local j = k
			while j + 1 <= #lst and lst[j + 1].r == lst[j].r + 1 do j += 1 end
			for a = k, j do for b = a + 2, j do
				local mm = {}
				for t = a, b do mm[#mm + 1] = lst[t].i end
				table.insert(melds, mm)
			end end
			k = j + 1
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
			table.insert(groupes, g)
			mask = band(mask, bnot(masques[ch].mk))
		else
			reste[#reste + 1] = cartes[i]
			mask = band(mask, bnot(lshift(1, i - 1)))
		end
	end
	return { groupes = groupes, reste = reste, valeurReste = dw }
end
local analyse = Rami.analyse

function Rami.nouveau(rng, defi)
	local e = {
		jeu = "rami", rng = rng, defi = defi and true or false,
		pioche = M.paquet(rng), defausse = {}, mains = { joueur = {}, ia = {} },
		tour = "joueur", phase = "piocher", fini = false, gagnant = nil, resultat = nil,
		ramassee = nil,        -- carte prise dans la defausse ce tour (interdit de la rejeter aussitot)
		ramasseJoueur = {},    -- cartes que le joueur a prises dans la defausse (l'IA du defi s'en sert)
	}
	for _ = 1, 10 do
		table.insert(e.mains.joueur, table.remove(e.pioche))
		table.insert(e.mains.ia, table.remove(e.pioche))
	end
	e.defausse[1] = table.remove(e.pioche)
	return e
end

local function hautR(e) return e.defausse[#e.defausse] end
Rami.haut = hautR

local function finNul(e)
	e.fini = true; e.gagnant = nil
	e.resultat = { nul = true, texte = "Plus de cartes à piocher : manche nulle." }
end

function Rami.piocher(e, qui)
	if e.fini then return false, "fini" end
	if e.tour ~= qui or e.phase ~= "piocher" then return false, "pas_ton_tour" end
	if #e.pioche <= 2 then finNul(e); return true, "nul" end
	local c = table.remove(e.pioche)
	table.insert(e.mains[qui], c)
	e.phase = "defausser"; e.ramassee = nil
	return true, "pioche", c
end

function Rami.ramasser(e, qui)
	if e.fini then return false, "fini" end
	if e.tour ~= qui or e.phase ~= "piocher" then return false, "pas_ton_tour" end
	local c = table.remove(e.defausse)
	if not c then return false, "defausse_vide" end
	table.insert(e.mains[qui], c)
	e.phase = "defausser"; e.ramassee = c
	if qui == "joueur" then table.insert(e.ramasseJoueur, c) end
	return true, "ramasse", c
end

function Rami.defausser(e, qui, index)
	if e.fini then return false, "fini" end
	if e.tour ~= qui or e.phase ~= "defausser" then return false, "pas_ton_tour" end
	local main = e.mains[qui]
	local c = main[index]
	if not c then return false, "carte_inconnue" end
	if c == e.ramassee then return false, "carte_interdite" end
	table.remove(main, index)
	table.insert(e.defausse, c)
	e.phase = "piocher"; e.ramassee = nil
	e.tour = autre(qui)
	return true, "defausse", c
end

-- Points des cartes isolees si on retire la carte `index` (pour afficher / decider)
function Rami.pointsApres(e, qui, index)
	return analyse(sansIndex(e.mains[qui], index)).valeurReste
end

-- Poser : defausser la carte `index` et terminer la manche (autorise si <= 10 points isoles)
function Rami.poser(e, qui, index)
	if e.fini then return false, "fini" end
	if e.tour ~= qui or e.phase ~= "defausser" then return false, "pas_ton_tour" end
	local main = e.mains[qui]
	local c = main[index]
	if not c then return false, "carte_inconnue" end
	if c == e.ramassee then return false, "carte_interdite" end
	local reste = sansIndex(main, index)
	local anaP = analyse(reste)
	if anaP.valeurReste > 10 then return false, "trop_de_points" end
	table.remove(main, index)
	table.insert(e.defausse, c)
	local adv = autre(qui)
	local anaA = analyse(e.mains[adv])
	local gin = (anaP.valeurReste == 0)
	local gagnant, points, sousCoupe
	if anaP.valeurReste < anaA.valeurReste then
		gagnant = qui; points = anaA.valeurReste - anaP.valeurReste + (gin and 20 or 0)
	else
		gagnant = adv; points = anaP.valeurReste - anaA.valeurReste + 10; sousCoupe = true
	end
	e.fini = true; e.gagnant = gagnant
	e.resultat = {
		poseur = qui, gin = gin, sousCoupe = sousCoupe or false, points = points,
		pointsPoseur = anaP.valeurReste, pointsAdversaire = anaA.valeurReste,
		groupesJoueur = (qui == "joueur") and anaP.groupes or anaA.groupes, resteJoueur = (qui == "joueur") and anaP.reste or anaA.reste,
		groupesIA = (qui == "ia") and anaP.groupes or anaA.groupes, resteIA = (qui == "ia") and anaP.reste or anaA.reste,
	}
	e.phase = "fin"
	return true, "pose", c
end

-- meilleure carte a defausser dans `cartes` (11 cartes) : points isoles minimaux, puis la plus grosse carte
local function meilleureDefausse(e, cartes, interdit, defi)
	local best, bi, bdw = 1e9, nil, nil
	for i, c in ipairs(cartes) do
		if c ~= interdit then
			local dw = analyse(sansIndex(cartes, i)).valeurReste
			local score = dw * 100 - valeur(c)
			if defi then
				for _, p in ipairs(e.ramasseJoueur) do
					if rang(p) == rang(c) or (couleur(p) == couleur(c) and math.abs(rang(p) - rang(c)) <= 1) then score += 30 end
				end
			end
			if score < best then best = score; bi = i; bdw = dw end
		end
	end
	return bi, bdw
end

-- Un tour complet de l'ordinateur (piocher puis defausser ou poser). Retourne une liste d'evenements.
function Rami.tourIA(e)
	local ev = {}
	local main = e.mains.ia
	local base = analyse(main).valeurReste
	local top = hautR(e)
	local seuilRamasse = e.defi and 2 or 3
	local seuilPose = e.defi and 10 or 7
	local prendDefausse = false
	if top then
		local avec = copie(main); table.insert(avec, top)
		local _, dwTop = meilleureDefausse(e, avec, top, false)
		if dwTop and base - dwTop >= seuilRamasse then prendDefausse = true end
	end
	if prendDefausse then
		local ok, code, c = Rami.ramasser(e, "ia"); ev[#ev + 1] = { type = "ramasse", carte = c }
	else
		local ok, code, c = Rami.piocher(e, "ia")
		if code == "nul" then ev[#ev + 1] = { type = "nul" }; return ev end
		ev[#ev + 1] = { type = "pioche" }
	end
	local bi, dw = meilleureDefausse(e, main, e.ramassee, e.defi)
	if dw <= seuilPose or dw == 0 then
		local ok, code, c = Rami.poser(e, "ia", bi)
		if ok then ev[#ev + 1] = { type = "pose", carte = c }; return ev end
	end
	local ok, code, c = Rami.defausser(e, "ia", bi)
	ev[#ev + 1] = { type = "defausse", carte = c }
	return ev
end

return M
