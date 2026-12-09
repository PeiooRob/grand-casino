-- Belote A 4 (deux equipes face a face : joueurs 1 et 3 contre 2 et 4) pour les tables du 3e etage.
-- Logique PURE (aucun reseau). Belote classique, partie en 501 points :
--  * 32 cartes ; 5 cartes chacun puis une carte retournee
--  * 1er tour d'encheres : prendre la couleur de la carte retournee ou passer ;
--    2e tour : choisir une autre couleur ou passer ; si tout le monde passe deux fois, on redonne
--  * le preneur recoit la carte retournee + 2 cartes, les autres 3 cartes (8 chacun)
--  * plis : fournir la couleur demandee ; a l'atout, monter si possible ; sans la couleur, couper
--    (sauf si le partenaire est maitre) et surcouper si possible (on n'est pas oblige de sous-couper)
--  * points : atout V20 9:14 A11 10:10 R4 D3 ; autres A11 10:10 R4 D3 V2 ; dix de der +10 ; capot 252
--  * belote-rebelote (Roi + Dame d'atout dans la meme main) : +20
--  * annonces (comptees automatiquement, seule la meilleure equipe marque) : tierce 20, cinquante 50,
--    cent 100, carre de valets 200, de 9 : 150, d'As/10/Rois/Dames 100
--  * le preneur doit faire plus de points que la defense, sinon il chute (la defense marque 162 + les annonces) ;
--    egalite : les points du preneur sont mis en reserve pour la donne suivante
-- Cartes : identifiants du jeu de 52 (couleur * 13 + valeur), seulement As, 7, 8, 9, 10, V, D, R.
local M = {}

local VALEURS = { 1, 7, 8, 9, 10, 11, 12, 13 }
local NOMS = { [1] = "A", [7] = "7", [8] = "8", [9] = "9", [10] = "10", [11] = "V", [12] = "D", [13] = "R" }
local SYM = { "♠", "♥", "♦", "♣" }
local NOM_COUL = { "pique", "cœur", "carreau", "trèfle" }
local FORCE_ATOUT = { [11] = 8, [9] = 7, [1] = 6, [10] = 5, [13] = 4, [12] = 3, [8] = 2, [7] = 1 }
local FORCE = { [1] = 8, [10] = 7, [13] = 6, [12] = 5, [11] = 4, [9] = 3, [8] = 2, [7] = 1 }
local PTS_ATOUT = { [11] = 20, [9] = 14, [1] = 11, [10] = 10, [13] = 4, [12] = 3, [8] = 0, [7] = 0 }
local PTS = { [1] = 11, [10] = 10, [13] = 4, [12] = 3, [11] = 2, [9] = 0, [8] = 0, [7] = 0 }
local ORDRE_SUITE = { [7] = 1, [8] = 2, [9] = 3, [10] = 4, [11] = 5, [12] = 6, [13] = 7, [1] = 8 }
local CIBLE = 501
M.CIBLE = CIBLE

local function rang(c) return (c - 1) % 13 + 1 end
local function coul(c) return (c - 1) // 13 + 1 end
local function nom(c) return NOMS[rang(c)] .. SYM[coul(c)] end
local function equipe(k) return (k - 1) % 2 + 1 end
local function suivant(k) return k % 4 + 1 end
M.nom, M.equipe = nom, equipe

local function melanger(t, rng)
	for i = #t, 2, -1 do local j = rng:NextInteger(1, i); t[i], t[j] = t[j], t[i] end
	return t
end
local function force(e, c) if coul(c) == e.atout then return 100 + FORCE_ATOUT[rang(c)] end return FORCE[rang(c)] end
local function points(e, c) if coul(c) == e.atout then return PTS_ATOUT[rang(c)] end return PTS[rang(c)] end

-- ===================== annonces =====================
local function annoncesDe(main, atout)
	local liste = {}
	local parRang = {}
	for _, c in ipairs(main) do parRang[rang(c)] = (parRang[rang(c)] or 0) + 1 end
	for r, n in pairs(parRang) do
		if n == 4 and r ~= 7 and r ~= 8 then
			local v = (r == 11) and 200 or ((r == 9) and 150 or 100)
			liste[#liste + 1] = { nom = "carré de " .. ({ [11] = "valets", [9] = "9", [1] = "as", [10] = "10", [13] = "rois", [12] = "dames" })[r], valeur = v, haut = 20 + FORCE_ATOUT[r], atout = false }
		end
	end
	for s = 1, 4 do
		local present = {}
		for _, c in ipairs(main) do if coul(c) == s then present[ORDRE_SUITE[rang(c)]] = true end end
		local o = 1
		while o <= 8 do
			if present[o] then
				local fin = o
				while present[fin + 1] do fin += 1 end
				local long = fin - o + 1
				if long >= 3 then
					local v = (long >= 5) and 100 or ((long == 4) and 50 or 20)
					liste[#liste + 1] = { nom = (long >= 5) and "cent" or ((long == 4) and "cinquante" or "tierce"), valeur = v, haut = fin, atout = (s == atout) }
				end
				o = fin + 1
			else o += 1 end
		end
	end
	local total, meilleure = 0, nil
	for _, a in ipairs(liste) do
		total += a.valeur
		if not meilleure or a.valeur > meilleure.valeur or (a.valeur == meilleure.valeur and (a.haut > meilleure.haut or (a.haut == meilleure.haut and a.atout))) then meilleure = a end
	end
	return liste, total, meilleure
end
M.annoncesDe = annoncesDe

-- ===================== donnes =====================
local function nouvelleDonne(e)
	e.donnes += 1
	local paquet = {}
	for s = 1, 4 do for _, r in ipairs(VALEURS) do paquet[#paquet + 1] = (s - 1) * 13 + r end end
	melanger(paquet, e.rng)
	for k = 1, 4 do e.mains[k] = {} end
	local k = suivant(e.donneur)
	for _ = 1, 4 do
		for _ = 1, 5 do table.insert(e.mains[k], table.remove(paquet)) end
		k = suivant(k)
	end
	e.retournee = table.remove(paquet)
	e.talon = paquet
	e.phase = "enchere1"; e.tourDe = suivant(e.donneur); e.passes = 0
	e.atout = nil; e.preneur = nil; e.encheres = {}
	e.pli = {}; e.dernierPli = nil; e.plis = { 0, 0 }; e.pointsCartes = { 0, 0 }
	e.belote = nil; e.annonces = nil; e.premierPli = true
end

function M.nouveau(n, rng)
	local e = { n = 4, rng = rng, donneur = rng:NextInteger(1, 4), mains = {}, scores = { 0, 0 }, reserve = 0, donnes = 0, fini = false, gagnante = nil, derniereDonne = nil }
	nouvelleDonne(e)
	return e
end

local function distribuerReste(e)
	-- le preneur recoit la retournee + 2 cartes, les autres 3
	table.insert(e.mains[e.preneur], e.retournee)
	local k = suivant(e.donneur)
	for _ = 1, 4 do
		local n = (k == e.preneur) and 2 or 3
		for _ = 1, n do table.insert(e.mains[k], table.remove(e.talon)) end
		k = suivant(k)
	end
	e.retournee = nil
end

local function commencerJeu(e)
	distribuerReste(e)
	e.phase = "jeu"
	e.tourDe = suivant(e.donneur)
	-- belote-rebelote
	for k = 1, 4 do
		local r, d = false, false
		for _, c in ipairs(e.mains[k]) do if coul(c) == e.atout then if rang(c) == 13 then r = true elseif rang(c) == 12 then d = true end end end
		if r and d then e.belote = { k = k, jouees = 0 } end
	end
	-- annonces : seule l'equipe qui a la meilleure annonce marque toutes les siennes
	local parJoueur, meilleures, totaux = {}, {}, { 0, 0 }
	for k = 1, 4 do
		local liste, total, best = annoncesDe(e.mains[k], e.atout)
		parJoueur[k] = liste
		totaux[equipe(k)] += total
		local eq = equipe(k)
		local m = meilleures[eq]
		if best and (not m or best.valeur > m.valeur or (best.valeur == m.valeur and (best.haut > m.haut or (best.haut == m.haut and best.atout)))) then meilleures[eq] = best end
	end
	local gagnante = nil
	local a, b = meilleures[1], meilleures[2]
	if a and not b then gagnante = 1 elseif b and not a then gagnante = 2
	elseif a and b then
		if a.valeur ~= b.valeur then gagnante = (a.valeur > b.valeur) and 1 or 2
		elseif a.haut ~= b.haut then gagnante = (a.haut > b.haut) and 1 or 2
		elseif a.atout ~= b.atout then gagnante = a.atout and 1 or 2 end
	end
	e.annonces = { parJoueur = parJoueur, equipe = gagnante, points = gagnante and totaux[gagnante] or 0 }
end

local function maitre(e)
	local best = nil
	for _, p in ipairs(e.pli) do
		local c = p.c
		if not best then best = p
		else
			local bc = best.c
			if coul(c) == e.atout and coul(bc) ~= e.atout then best = p
			elseif coul(c) == coul(bc) and force(e, c) > force(e, bc) then best = p end
		end
	end
	return best
end

local function legaux(e, k)
	local main = e.mains[k]
	if #e.pli == 0 then return table.clone(main) end
	local dem = coul(e.pli[1].c)
	local function filtre(f) local r = {} for _, c in ipairs(main) do if f(c) then r[#r + 1] = c end end return r end
	local function plusFortAtout()
		local f = 0
		for _, p in ipairs(e.pli) do if coul(p.c) == e.atout then f = math.max(f, FORCE_ATOUT[rang(p.c)]) end end
		return f
	end
	local couleur = filtre(function(c) return coul(c) == dem end)
	if #couleur > 0 then
		if dem == e.atout then
			local f = plusFortAtout()
			local hauts = filtre(function(c) return coul(c) == dem and FORCE_ATOUT[rang(c)] > f end)
			return (#hauts > 0) and hauts or couleur
		end
		return couleur
	end
	local atouts = filtre(function(c) return coul(c) == e.atout end)
	if #atouts == 0 then return table.clone(main) end
	local m = maitre(e)
	if m and equipe(m.k) == equipe(k) then return table.clone(main) end
	local f = plusFortAtout()
	if f > 0 then
		local hauts = filtre(function(c) return coul(c) == e.atout and FORCE_ATOUT[rang(c)] > f end)
		if #hauts > 0 then return hauts end
		return table.clone(main)
	end
	return atouts
end
M.legaux = legaux

-- fin de donne : decompte
local function finDonne(e)
	local P = equipe(e.preneur)
	local D = 3 - P
	local cartes = { e.pointsCartes[1], e.pointsCartes[2] }
	local capot = nil
	for t = 1, 2 do if e.plis[t] == 8 then capot = t; cartes[t] = 252; cartes[3 - t] = 0 end end
	local ann = { 0, 0 }
	if e.annonces and e.annonces.equipe then ann[e.annonces.equipe] = e.annonces.points end
	local bel = { 0, 0 }
	if e.belote then bel[equipe(e.belote.k)] = 20 end
	local total = { cartes[1] + ann[1] + bel[1], cartes[2] + ann[2] + bel[2] }
	local marque = { 0, 0 }
	local issue
	if total[P] > total[D] then
		marque[P] = total[P] + e.reserve; marque[D] = total[D]; e.reserve = 0
		issue = capot == P and "capot" or "fait"
	elseif total[P] < total[D] then
		marque[D] = ((capot == D) and 252 or 162) + ann[1] + ann[2] + bel[D] + e.reserve
		marque[P] = bel[P]
		e.reserve = 0
		issue = "chute"
	else
		marque[D] = total[D]
		e.reserve += total[P]
		issue = "litige"
	end
	e.scores[1] += marque[1]; e.scores[2] += marque[2]
	e.derniereDonne = { preneur = e.preneur, atout = e.atout, issue = issue, marque = marque, cartes = cartes, annonces = ann, belote = bel }
	local txt
	if issue == "chute" then txt = "Donne terminée : le preneur CHUTE !"
	elseif issue == "litige" then txt = "Donne terminée : égalité (litige), points du preneur en réserve."
	elseif issue == "capot" then txt = "Donne terminée : CAPOT !"
	else txt = "Donne terminée : contrat réussi." end
	local textes = { { t = ("%s (%d - %d)"):format(txt, marque[1], marque[2]) } }
	-- fin de partie ?
	if (e.scores[1] >= CIBLE or e.scores[2] >= CIBLE) and e.scores[1] ~= e.scores[2] then
		e.fini = true
		e.gagnante = (e.scores[1] > e.scores[2]) and 1 or 2
		e.phase = "fin"
	else
		e.donneur = suivant(e.donneur)
		nouvelleDonne(e)
	end
	return textes
end

local function jouerCarte(e, k, c)
	local main = e.mains[k]
	table.remove(main, table.find(main, c))
	table.insert(e.pli, { k = k, c = c })
	local textes = { "joue " .. nom(c) }
	-- annonces au premier pli
	if e.premierPli and e.annonces then
		local liste = e.annonces.parJoueur[k]
		if #liste > 0 then
			local noms = {}
			for _, a in ipairs(liste) do noms[#noms + 1] = a.nom end
			local compte = (e.annonces.equipe == equipe(k))
			textes[#textes + 1] = "annonce : " .. table.concat(noms, ", ") .. (compte and " (comptée)" or " (battue)")
		end
	end
	if e.belote and e.belote.k == k and coul(c) == e.atout and (rang(c) == 13 or rang(c) == 12) then
		e.belote.jouees += 1
		textes[#textes + 1] = (e.belote.jouees == 1) and "annonce : Belote !" or "annonce : Rebelote ! (+20)"
	end
	if #e.pli < 4 then
		e.tourDe = suivant(k)
		return textes
	end
	-- pli complet
	local m = maitre(e)
	local t = equipe(m.k)
	local pts = 0
	for _, p in ipairs(e.pli) do pts += points(e, p.c) end
	e.plis[t] += 1
	e.premierPli = false
	e.dernierPli = { cartes = e.pli, gagnant = m.k }
	e.pli = {}
	if #e.mains[1] == 0 then
		pts += 10
		e.pointsCartes[t] += pts
		textes[#textes + 1] = { k = m.k, t = ("remporte le dernier pli (%d points avec le dix de der)"):format(pts) }
		for _, x in ipairs(finDonne(e)) do textes[#textes + 1] = x end
	else
		e.pointsCartes[t] += pts
		textes[#textes + 1] = { k = m.k, t = ("remporte le pli (%d point%s)"):format(pts, pts > 1 and "s" or "") }
		e.tourDe = m.k
	end
	return textes
end

local function prendre(e, k, couleur)
	e.atout = couleur; e.preneur = k
	e.encheres[k] = "prend " .. SYM[couleur]
	commencerJeu(e)
	return { "prend à " .. NOM_COUL[couleur] .. " " .. SYM[couleur] .. " !" }
end
local function passer(e, k)
	e.passes += 1
	e.encheres[k] = "passe"
	local textes = { "passe" }
	if e.passes >= 4 then
		if e.phase == "enchere1" then
			e.phase = "enchere2"; e.passes = 0; e.encheres = {}
			e.tourDe = suivant(e.donneur)
			textes[#textes + 1] = { t = "Personne ne prend : 2e tour, on peut choisir une autre couleur." }
		else
			e.donneur = suivant(e.donneur)
			nouvelleDonne(e)
			textes[#textes + 1] = { t = "Tout le monde passe : on redistribue." }
		end
	else
		e.tourDe = suivant(k)
	end
	return textes
end

-- ===================== interface du moteur =====================
function M.tour(e) if e.fini then return nil end return e.tourDe end
function M.fini(e) return e.fini end

function M.action(e, k, a)
	if e.fini then return false, "fini" end
	if e.tourDe ~= k then return false, "pas_ton_tour" end
	if a.type == "passer" then
		if e.phase ~= "enchere1" and e.phase ~= "enchere2" then return false, "action_inconnue" end
		return true, nil, passer(e, k)
	elseif a.type == "prendre" then
		if e.phase == "enchere1" then return true, nil, prendre(e, k, coul(e.retournee)) end
		if e.phase == "enchere2" then
			local s = a.couleur
			if type(s) ~= "number" or s % 1 ~= 0 or s < 1 or s > 4 or s == coul(e.retournee) then return false, "couleur_interdite" end
			return true, nil, prendre(e, k, s)
		end
		return false, "action_inconnue"
	elseif a.type == "jouer" then
		if e.phase ~= "jeu" then return false, "action_inconnue" end
		local c = a.carte
		if type(c) ~= "number" or c % 1 ~= 0 then return false, "format" end
		if not table.find(e.mains[k], c) then return false, "carte_inconnue" end
		if not table.find(legaux(e, k), c) then return false, "carte_interdite" end
		return true, nil, jouerCarte(e, k, c)
	end
	return false, "action_inconnue"
end

-- ===================== ordinateur =====================
local function evalPrise(main, extra, atout)
	local s = 0
	local cartes = table.clone(main)
	if extra then cartes[#cartes + 1] = extra end
	for _, c in ipairs(cartes) do
		if coul(c) == atout then s += PTS_ATOUT[rang(c)] + 6
		elseif rang(c) == 1 then s += 10
		elseif rang(c) == 10 then s += 3 end
	end
	return s
end
M.evalPrise = evalPrise

local function choisirCarte(e, k)
	local lg = legaux(e, k)
	if #lg == 1 then return lg[1] end
	local function trier(t, f) table.sort(t, f); return t end
	if #e.pli == 0 then
		-- entame
		local atouts = {}
		for _, c in ipairs(lg) do if coul(c) == e.atout then atouts[#atouts + 1] = c end end
		if equipe(k) == equipe(e.preneur) and #atouts >= 2 then
			trier(atouts, function(a, b) return force(e, a) > force(e, b) end)
			if rang(atouts[1]) == 11 or rang(atouts[1]) == 9 then return atouts[1] end
		end
		for _, c in ipairs(lg) do if coul(c) ~= e.atout and rang(c) == 1 then return c end end
		local autres = {}
		for _, c in ipairs(lg) do if coul(c) ~= e.atout then autres[#autres + 1] = c end end
		local liste = (#autres > 0) and autres or lg
		trier(liste, function(a, b) if points(e, a) ~= points(e, b) then return points(e, a) < points(e, b) end return force(e, a) < force(e, b) end)
		return liste[1]
	end
	local m = maitre(e)
	local partenaire = equipe(m.k) == equipe(k)
	local gagnantes = {}
	for _, c in ipairs(lg) do
		table.insert(e.pli, { k = k, c = c })
		if maitre(e).k == k then gagnantes[#gagnantes + 1] = c end
		table.remove(e.pli)
	end
	if partenaire and (#e.pli == 3 or force(e, m.c) >= 107 or (coul(m.c) ~= e.atout and rang(m.c) == 1)) then
		-- le partenaire tient le pli : on charge (carte qui rapporte, hors atout si possible)
		local liste = {}
		for _, c in ipairs(lg) do if coul(c) ~= e.atout then liste[#liste + 1] = c end end
		if #liste == 0 then liste = lg end
		trier(liste, function(a, b) return points(e, a) > points(e, b) end)
		if rang(liste[1]) == 1 and #liste > 1 and coul(liste[1]) ~= coul(e.pli[1].c) then return liste[2] end
		return liste[1]
	end
	if #gagnantes > 0 then
		trier(gagnantes, function(a, b) return force(e, a) < force(e, b) end)
		-- dernier a jouer : la plus faible qui gagne ; sinon on prend avec une carte solide
		if #e.pli == 3 then return gagnantes[1] end
		return gagnantes[#gagnantes]
	end
	trier(lg, function(a, b) if points(e, a) ~= points(e, b) then return points(e, a) < points(e, b) end return force(e, a) < force(e, b) end)
	return lg[1]
end

function M.ia(e, k)
	if e.fini or e.tourDe ~= k then return {} end
	if e.phase == "enchere1" then
		if evalPrise(e.mains[k], e.retournee, coul(e.retournee)) >= 52 then return prendre(e, k, coul(e.retournee)) end
		return passer(e, k)
	elseif e.phase == "enchere2" then
		local best, bs = nil, 0
		for s = 1, 4 do
			if s ~= coul(e.retournee) then
				local v = evalPrise(e.mains[k], e.retournee, s)
				if v > bs then bs = v; best = s end
			end
		end
		if best and bs >= 56 then return prendre(e, k, best) end
		return passer(e, k)
	end
	return jouerCarte(e, k, choisirCarte(e, k))
end
M.auto = M.ia

-- ===================== vues =====================
function M.vue(e, k)
	local nous, eux = equipe(k), 3 - equipe(k)
	local main = table.clone(e.mains[k])
	local ordreC = { 1, 2, 4, 3 } -- alterne noir / rouge
	local posC = {}
	for i, s in ipairs(ordreC) do posC[s] = i end
	table.sort(main, function(a, b)
		local ca, cb = coul(a), coul(b)
		local pa = (ca == e.atout) and 0 or posC[ca]
		local pb = (cb == e.atout) and 0 or posC[cb]
		if pa ~= pb then return pa < pb end
		return force(e, a) > force(e, b)
	end)
	local lg = {}
	if e.phase == "jeu" and e.tourDe == k and not e.fini then lg = legaux(e, k) end
	local function rel(x) return x and (((x - k) % 4) + 1) or nil end -- 1 = moi, 2 = suivant, 3 = partenaire, 4 = precedent
	local pli = {}
	for _, p in ipairs(e.pli) do pli[#pli + 1] = { pos = rel(p.k), c = p.c } end
	local dernier = nil
	if e.dernierPli then
		dernier = { gagnant = rel(e.dernierPli.gagnant), cartes = {} }
		for _, p in ipairs(e.dernierPli.cartes) do dernier.cartes[#dernier.cartes + 1] = { pos = rel(p.k), c = p.c } end
	end
	local dd = nil
	if e.derniereDonne then
		local x = e.derniereDonne
		dd = { issue = x.issue, nous = x.marque[nous], eux = x.marque[eux], preneurNous = equipe(x.preneur) == nous, atout = x.atout }
	end
	local encheres = {}
	for j = 1, 4 do if e.encheres and e.encheres[j] then encheres[tostring(rel(j))] = e.encheres[j] end end
	return {
		phase = e.phase, main = main, legaux = lg, atout = e.atout, retournee = e.retournee,
		preneur = rel(e.preneur), donneur = rel(e.donneur), pli = pli, dernierPli = dernier,
		scores = { nous = e.scores[nous], eux = e.scores[eux] }, cible = CIBLE, plis = { nous = e.plis[nous], eux = e.plis[eux] },
		reserve = e.reserve, derniereDonne = dd, encheres = encheres, donne = e.donnes,
		monTour = (e.tourDe == k and not e.fini),
	}
end
function M.vuePublique(e)
	local r = {}
	for k = 1, 4 do
		local t = (equipe(k) == 1) and "Équipe A" or "Équipe B"
		if e.preneur == k and e.atout then t ..= " · prend " .. SYM[e.atout]
		elseif (e.phase == "enchere1" or e.phase == "enchere2") and e.encheres[k] then t ..= " · " .. e.encheres[k] end
		r[k] = t
	end
	return r
end
function M.dessus(e)
	if #e.pli > 0 then return e.pli[#e.pli].c end
	if e.retournee then return e.retournee end
	return e.dernierPli and e.dernierPli.cartes[#e.dernierPli.cartes].c or nil
end
function M.nbCartes(e) local r = {} for k = 1, 4 do r[k] = #e.mains[k] end return r end
function M.classement(e)
	local g = e.gagnante or 1
	local ordre = {}
	for k = 1, 4 do if equipe(k) == g then ordre[#ordre + 1] = k end end
	for k = 1, 4 do if equipe(k) ~= g then ordre[#ordre + 1] = k end end
	return ordre
end
function M.rangs(e)
	local r = {}
	for k = 1, 4 do r[k] = (equipe(k) == e.gagnante) and 1 or 2 end
	return r
end
function M.infoFin(e)
	local r = {}
	for k = 1, 4 do r[k] = ((equipe(k) == 1) and "Éq. A · " or "Éq. B · ") .. e.scores[equipe(k)] .. " pts" end
	return r
end
function M.resultat(e, k)
	local nous, eux = e.scores[equipe(k)], e.scores[3 - equipe(k)]
	if e.gagnante == equipe(k) then return ("Ton équipe gagne %d à %d !"):format(nous, eux) end
	return ("L'équipe adverse gagne %d à %d."):format(eux, nous)
end

return M
