--!optimize 2
-- Generateur (SERVEUR uniquement) d'Azure Network. Etape 2 du plan (09/12/2026).
-- Une carte est entierement definie par (version, difficulte, graine) : seule source de hasard = Random.new(graine),
-- aucune horloge, limites en nombre d'essais et de noeuds (jamais en duree). Meme graine = meme carte, meme minimum.
-- Methode "par croissance" : un reseau TEMOIN pousse branche par branche depuis les generateurs ; les elements
-- sont poses au bout des branches (la carte est donc toujours soluble). Puis jonctions, leurres, failles, echangeurs ;
-- demandes et productions deduites du temoin ; solveur exact (minimum, solutions) ; budget ; filtres de qualite.
local RS = game:GetService("ReplicatedStorage")
local L = require(RS:WaitForChild("AilePrestige"):WaitForChild("AzureNetworkLogique"))
local Solveur = require(script.Parent:WaitForChild("Solveur"))

local G = {}
-- Version 2 (10/12/2026, etape 3) : cartes a pertes necessaires (decision J1-1). Les codes "AN1-..." du 09/12/2026
-- ne sont plus reproductibles (Expert et Hyper ont change ; Normal et Avance donnent les memes cartes).
G.VERSION = 2
local LETTRE = { normal = "N", avance = "A", expert = "E", hyper = "H" }
G.LETTRE = LETTRE

-- Profils (reglables apres simulations ; deplaces dans AzureNetworkConfig a l'etape 5). {min, max} = tire avec la graine.
-- lmax : longueur max d'une branche du temoin. jonctions : phares alimentes par deux conduits. leurres : relais en plus.
-- marge : budget = minimum x (1 + marge). bande : complexite acceptee (noeuds explores par le solveur).
G.PROFILS = {
	normal = { n = 5, G = { 1, 1 }, P = { 2, 3 }, R = { 1, 1 }, U = { 0, 0 }, X = { 0, 0 }, F = { 0, 2 }, pertes = false, lmax = 4,
		jonctions = { 0, 1 }, leurres = { 1, 2 }, reserve = { 1, 2 }, portsBonus = { 1, 2 }, marge = 0.5,
		minValides = 2, relaisRequis = false, indice = { 8, 11 }, indiceMedian = 9 },
	avance = { n = 6, G = { 2, 2 }, P = { 3, 4 }, R = { 1, 2 }, U = { 0, 0 }, X = { 1, 2 }, F = { 1, 3 }, pertes = false, lmax = 4,
		jonctions = { 1, 2 }, leurres = { 1, 2 }, reserve = { 0, 2 }, portsBonus = { 1, 2 }, marge = 0.25,
		minValides = 3, relaisRequis = true, indice = { 13, 19 }, indiceMedian = 16 },
	expert = { n = 7, G = { 2, 3 }, P = { 4, 6 }, R = { 2, 3 }, U = { 1, 1 }, X = { 1, 2 }, F = { 2, 4 }, pertes = true, lmax = 3,
		jonctions = { 1, 3 }, leurres = { 2, 3 }, reserve = { 0, 2 }, portsBonus = { 0, 2 }, marge = 0.10,
		minValides = 4, relaisRequis = true, piegeRequis = true, maxOpt = 6, indice = { 21, 29 }, indiceMedian = 25,
		-- 0,29 des graines pour ~25 % des cartes PRODUITES (campagne du 10/12/2026 : 20,6 % produites avec 0,25)
		partPerte = 0.29, lPerte = { 4, 6 } },
	hyper = { n = 7, G = { 3, 3 }, P = { 5, 6 }, R = { 3, 3 }, U = { 1, 1 }, X = { 2, 2 }, F = { 2, 4 }, pertes = true, lmax = 3,
		jonctions = { 2, 3 }, leurres = { 2, 3 }, reserve = { 0, 2 }, portsBonus = { 0, 2 }, marge = 0.15,
		minValides = 4, relaisRequis = true, piegeRequis = true, maxOpt = 6, indice = { 24, 31 }, indiceMedian = 27,
		-- 0,35 des graines pour ~25 % des cartes PRODUITES : les cartes a pertes echouent plus souvent a la preparation
		-- des avaries (campagne du 10/12/2026 : 17 % produites avec 0,25)
		partPerte = 0.35, lPerte = { 4, 6 } },
}
-- EQUITE DES CLASSEMENTS : indice de complexite = liens possibles + unites a livrer (campagne du 09/12/2026 :
-- correlation 0,53 a 0,58 avec l'effort du solveur). Seules les cartes entre le 10e et le 90e centile de leur
-- difficulte sont gardees ; le temps de reference du bonus de temps sera ajuste par carte (facteurTemps, 0,85 a 1,15).
-- PERTES NECESSAIRES (J1-1, valide le 10/12/2026) : partPerte = part des graines Expert et Hyper dont la carte doit
-- obliger a gerer une perte. Le temoin recoit une longue branche double (4 a 6 cases) qui ne livre que 1, et la carte
-- n'est gardee que si TOUTES ses solutions optimales utilisent au moins un conduit a perte.
G.ESSAIS_MAX = 80
G.LIMITE_NOEUDS = 400000

local NOEUD = L.NOEUD
local DX = { 0, 1, 0, -1 }
local DY = { -1, 0, 1, 0 }
local function tirer(rnd, ab) return rnd:NextInteger(ab[1], ab[2]) end
local function melanger(rnd, t)
	for i = #t, 2, -1 do local j = rnd:NextInteger(1, i); t[i], t[j] = t[j], t[i] end
	return t
end

-- ===== 1. Construction du reseau temoin et de la carte =====
local function construire(rnd, Pf, modePerte)
	local n = Pf.n
	local cases, occupe = {}, {}          -- occupe[case] = arete du temoin qui la traverse
	local aretes, parent, nbLiens = {}, {}, {}
	local phares, sources = {}, {}
	local nX, maxX = 0, tirer(rnd, Pf.X)
	local function dans(x, y) return x >= 1 and x <= n and y >= 1 and y <= n end
	local function libre(i) return cases[i] == nil and occupe[i] == nil end
	local function casesLibres()
		local t = {}
		for i = 1, n * n do if libre(i) then table.insert(t, i) end end
		return melanger(rnd, t)
	end
	local function voisinNoeud(i)
		local x, y = L.XY(n, i)
		for d = 1, 4 do
			local xx, yy = x + DX[d], y + DY[d]
			if dans(xx, yy) then local e = cases[L.Index(n, xx, yy)]; if e and NOEUD[e.t] then return true end end
		end
		return false
	end
	-- capacite restante sur le chemin d'alimentation d'un noeud (chaque conduit transporte au plus 2)
	local function chemin(q)
		local t = {}
		while cases[q].t ~= "G" do local a = parent[q]; table.insert(t, a); q = aretes[a].a end
		return t
	end
	local function capacite(q)
		local c = 2
		for _, a in ipairs(chemin(q)) do c = math.min(c, 2 - aretes[a].f) end
		return c
	end
	local function ajouterFlux(q, f) for _, a in ipairs(chemin(q)) do aretes[a].f += f end end
	-- cases atteignables en ligne droite depuis a (bouts possibles), avec croisements eventuels a transformer en echangeurs
	local function rayon(a, d, lmin, lmax)
		local res, inter, croise = {}, {}, {}
		local x, y = L.XY(n, a)
		local h = (d == 2 or d == 4)
		for pas = 1, lmax do
			x += DX[d]; y += DY[d]
			if not dans(x, y) then break end
			local i = L.Index(n, x, y)
			local e = cases[i]
			if e and e.t ~= "X" then break end
			if occupe[i] and not e then
				if aretes[occupe[i]].h == h then break end -- jamais le long d'un conduit
				table.insert(croise, i)
			elseif not e and pas >= lmin then
				table.insert(res, { fin = i, inter = table.clone(inter), croise = table.clone(croise) })
			end
			table.insert(inter, i)
		end
		return res
	end
	local function relier(a, b, f, inter, croise, h, perte)
		for _, c in ipairs(croise) do cases[c] = { t = "X" }; nX += 1 end
		table.insert(aretes, { a = a, b = b, f = f, h = h, perte = perte or 0 }) -- arrivee = f - perte (f augmente ensuite)
		local id = #aretes
		for _, c in ipairs(inter) do if not cases[c] then occupe[c] = id end end
		nbLiens[a] = (nbLiens[a] or 0) + 1; nbLiens[b] = (nbLiens[b] or 0) + 1
		return id
	end
	-- generateurs, repartis sur la grille : parmi 6 cases tirees, celle qui est la plus loin des autres generateurs
	for _ = 1, tirer(rnd, Pf.G) do
		local best, bestD = nil, -1
		local t = casesLibres()
		for k = 1, math.min(6, #t) do
			local i = t[k]
			local x, y = L.XY(n, i)
			local dmin = 99
			for _, s in ipairs(sources) do local sx, sy = L.XY(n, s); dmin = math.min(dmin, math.abs(sx - x) + math.abs(sy - y)) end
			-- on evite aussi les bords (moins de directions de croissance)
			local bord = (x == 1 or x == n or y == 1 or y == n) and 1 or 0
			local score = dmin - bord
			if score > bestD then best, bestD = i, score end
		end
		if best then cases[best] = { t = "G", p = 0 }; table.insert(sources, best) end
	end
	local cibleP, cibleR, cibleU = tirer(rnd, Pf.P), tirer(rnd, Pf.R), tirer(rnd, Pf.U)
	local nR, nU = 0, 0
	-- J1-1 : branche a perte plantee en premier (un generateur -> un phare de 1 par un double de 4 a 6 cases)
	local perteOk = true
	if modePerte then
		perteOk = false
		for _ = 1, 60 do
			local tip = sources[rnd:NextInteger(1, #sources)]
			local d = rnd:NextInteger(1, 4)
			if (nbLiens[tip] or 0) < 3 and capacite(tip) >= 2 then
				local cands = rayon(tip, d, Pf.lPerte[1], Pf.lPerte[2])
				if #cands > 0 then
					local c = cands[rnd:NextInteger(1, #cands)]
					if nX + #c.croise <= maxX then
						cases[c.fin] = { t = "P", d = 1 }
						ajouterFlux(tip, 2)
						parent[c.fin] = relier(tip, c.fin, 2, c.inter, c.croise, (d == 2 or d == 4), 1)
						table.insert(phares, c.fin)
						perteOk = true
						break
					end
				end
			end
		end
	end
	-- croissance
	local essais = 0
	while #phares < cibleP and essais < 400 do
		essais += 1
		-- point de depart : deux tirages, on garde celui qui a le moins de conduits (croissance plus etalee)
		local tip = sources[rnd:NextInteger(1, #sources)]
		local tip2 = sources[rnd:NextInteger(1, #sources)]
		if (nbLiens[tip2] or 0) < (nbLiens[tip] or 0) then tip = tip2 end
		local d = rnd:NextInteger(1, 4)
		if (nbLiens[tip] or 0) < 3 then
			local cands = rayon(tip, d, 1, Pf.lmax)
			if #cands > 0 then
				local c = cands[rnd:NextInteger(1, #cands)]
				if nX + #c.croise <= maxX then
					local faireRelais = (nR < cibleR or nU < cibleU) and rnd:NextNumber() < 0.45
					local h = (d == 2 or d == 4)
					if faireRelais then
						if nU < cibleU and (nR >= cibleR or rnd:NextNumber() < 0.5) then cases[c.fin] = { t = "U", k = 4, max = 0 }; nU += 1
						else cases[c.fin] = { t = "R", k = 4 }; nR += 1 end
						parent[c.fin] = relier(tip, c.fin, 0, c.inter, c.croise, h)
						table.insert(sources, c.fin)
					else
						local cap = capacite(tip)
						if cap >= 1 then
							local f = rnd:NextInteger(1, math.min(2, cap))
							cases[c.fin] = { t = "P", d = f }
							ajouterFlux(tip, f)
							parent[c.fin] = relier(tip, c.fin, f, c.inter, c.croise, h)
							table.insert(phares, c.fin)
						end
					end
				end
			end
		end
	end
	-- jonctions : un phare recoit un second conduit d'un autre noeud aligne
	local cibleJ, nJ = tirer(rnd, Pf.jonctions), 0
	for _ = 1, 80 do
		if nJ >= cibleJ or #phares == 0 then break end
		local p = phares[rnd:NextInteger(1, #phares)]
		local d = rnd:NextInteger(1, 4)
		local x, y = L.XY(n, p)
		local h = (d == 2 or d == 4)
		local inter, croise, q = {}, {}, nil
		for _ = 1, n do
			x += DX[d]; y += DY[d]
			if not dans(x, y) then break end
			local i = L.Index(n, x, y)
			local e = cases[i]
			if e and e.t ~= "X" then q = i; break end
			if occupe[i] and not e then
				if aretes[occupe[i]].h == h then break end
				table.insert(croise, i)
			end
			table.insert(inter, i)
		end
		local te = q and cases[q].t
		if q and (te == "G" or te == "R" or te == "U") and #inter + 1 <= Pf.lmax and nX + #croise <= maxX
			and (nbLiens[q] or 0) < 3 and cases[p].d < 4 then
			local deja = false
			for _, a in ipairs(aretes) do if (a.a == q and a.b == p) or (a.a == p and a.b == q) then deja = true end end
			local cap = capacite(q)
			if not deja and cap >= 1 then
				local f = rnd:NextInteger(1, math.min(2, cap, 4 - cases[p].d))
				ajouterFlux(q, f)
				relier(q, p, f, inter, croise, h)
				cases[p].d += f
				nJ += 1
			end
		end
	end
	-- leurres : relais supplementaires alignes avec au moins deux noeuds (autres chemins possibles)
	for _ = 1, tirer(rnd, Pf.leurres) do
		for _, i in ipairs(casesLibres()) do
			local vus = 0
			local x0, y0 = L.XY(n, i)
			for d = 1, 4 do
				local x, y = x0, y0
				for _ = 1, n do
					x += DX[d]; y += DY[d]
					if not dans(x, y) then break end
					local j = L.Index(n, x, y)
					if occupe[j] and not cases[j] then break end
					local e = cases[j]
					if e and e.t ~= "X" then if NOEUD[e.t] then vus += 1 end; break end
				end
			end
			if vus >= 2 and not voisinNoeud(i) then cases[i] = { t = "R", k = rnd:NextInteger(2, 4), leurre = true }; break end
		end
	end
	-- echangeurs manquants : sur une case vide (eventuellement traversee par le temoin) situee entre deux noeuds
	-- horizontalement ET verticalement : un conduit perpendiculaire pourra y croiser
	while nX < maxX do
		local pose = false
		local vides = {}
		for i = 1, n * n do if cases[i] == nil then table.insert(vides, i) end end
		melanger(rnd, vides)
		for _, i in ipairs(vides) do
			local x, y = L.XY(n, i)
			local cote = { false, false, false, false }
			for d = 1, 4 do
				local xx, yy = x, y
				for _ = 1, n do
					xx += DX[d]; yy += DY[d]
					if not dans(xx, yy) then break end
					local e = cases[L.Index(n, xx, yy)]
					if e and e.t ~= "X" then cote[d] = NOEUD[e.t] or false; break end
				end
			end
			if cote[1] and cote[2] and cote[3] and cote[4] then cases[i] = { t = "X" }; nX += 1; pose = true; break end
		end
		if not pose then break end
	end
	-- sinon, echangeur pose ACTIVEMENT sur une branche du temoin : on ajoute de part et d'autre (perpendiculairement)
	-- un relais leurre, ce qui cree une ligne concurrente qui ne peut passer que par l'echangeur
	local function premierLibre(x, y, d)
		for pas = 1, n do
			x += DX[d]; y += DY[d]
			if not dans(x, y) then return nil end
			local i = L.Index(n, x, y)
			local e = cases[i]
			if e and e.t ~= "X" then return (NOEUD[e.t] and "noeud" or nil) end
			if not e and not occupe[i] and pas >= 1 and not voisinNoeud(i) then return i end
			if occupe[i] and not e then return nil end -- on ne traverse pas un autre conduit du temoin
		end
		return nil
	end
	while nX < maxX do
		local pose = false
		local cand = {}
		for i = 1, n * n do if occupe[i] and not cases[i] then table.insert(cand, i) end end
		melanger(rnd, cand)
		for _, i in ipairs(cand) do
			local x, y = L.XY(n, i)
			local h = aretes[occupe[i]].h
			local d1, d2 = (h and 1 or 2), (h and 3 or 4) -- perpendiculaire a la branche
			local c1, c2 = premierLibre(x, y, d1), premierLibre(x, y, d2)
			if c1 and c2 then
				cases[i] = { t = "X" }; nX += 1
				for _, c in ipairs({ c1, c2 }) do
					if c ~= "noeud" then cases[c] = { t = "R", k = rnd:NextInteger(2, 4), leurre = true } end
				end
				pose = true
				break
			end
		end
		if not pose then break end
	end
	-- failles : jamais sur le temoin
	for _ = 1, tirer(rnd, Pf.F) do
		local t = casesLibres()
		if #t > 0 then cases[t[1]] = { t = "F" } end
	end
	-- valeurs deduites du temoin
	local flux, debit = {}, {}
	for _, a in ipairs(aretes) do
		if a.f > 0 then
			flux[a.a] = (flux[a.a] or 0) + a.f
			debit[a.b] = (debit[a.b] or 0) + (a.f - a.perte)
		end
	end
	local utilises = {}
	for _, a in ipairs(aretes) do if a.f > 0 then utilises[a.a] = (utilises[a.a] or 0) + 1; utilises[a.b] = (utilises[a.b] or 0) + 1 end end
	for i = 1, n * n do
		local e = cases[i]
		if e then
			if e.t == "G" then e.p = math.min(6, math.max(1, flux[i] or 0) + tirer(rnd, Pf.reserve))
			elseif e.t == "R" and not e.leurre then e.k = math.clamp(math.max(2, utilises[i] or 0) + tirer(rnd, Pf.portsBonus), 2, 4)
			elseif e.t == "U" then e.max = math.max(1, debit[i] or rnd:NextInteger(1, 2)) end
			e.leurre = nil
		end
	end
	return { n = n, cases = cases, pertes = Pf.pertes }, aretes, #phares, nX, perteOk
end

-- ===== 2. Essai complet : carte, controle du temoin, solveur, filtres =====
local function essayer(rnd, Pf, stats, modePerte)
	local carte, aretes, nbP, nX, perteOk = construire(rnd, Pf, modePerte)
	if not perteOk then stats.echecs.perte += 1; return nil end
	if nbP < Pf.P[1] then stats.echecs.croissance += 1; return nil end
	if nX < Pf.X[1] then stats.echecs.echangeur += 1; return nil end
	local g = L.Preparer(carte)
	local rT, unites = {}, 0
	for _, a in ipairs(aretes) do
		if a.f > 0 then
			local id = L.Lien(g, a.a, a.b)
			if not id then stats.echecs.incoherent += 1; return nil end
			rT[id] = { j = a.f, de = a.a }
			if carte.cases[a.b].t == "P" then unites += a.f - a.perte end
		end
	end
	local ET = L.Evaluer(g, rT)
	if not ET.valide then stats.echecs.incoherent += 1; return nil end
	local S1 = Solveur.Resoudre(g, { limite = G.LIMITE_NOEUDS })
	if not S1.complet or S1.min == math.huge then stats.echecs.solveur += 1; return nil end
	local budget = math.max(S1.min + 1, math.ceil(S1.min * (1 + Pf.marge)))
	carte.budget = budget
	local S2 = Solveur.Resoudre(g, { limite = G.LIMITE_NOEUDS, plafond = budget, capEnum = 500 })
	if not S2.complet or S2.min ~= S1.min then stats.echecs.solveur += 1; return nil end
	if (S2.nbValides or 0) < Pf.minValides then stats.echecs.peuDeSolutions += 1; return nil end
	if Pf.piegeRequis and S2.nbValides <= S2.nbOpt then stats.echecs.piege += 1; return nil end
	if Pf.maxOpt and S2.nbOpt > Pf.maxOpt then stats.echecs.tropOptimales += 1; return nil end
	-- J1-1 : sur une carte "a pertes", AUCUNE solution optimale ne doit pouvoir s'en passer
	if modePerte and (not S2.enumComplet or S2.nbOptSansPerte > 0) then stats.echecs.perte += 1; return nil end
	if Pf.relaisRequis then
		local E = L.Evaluer(g, S1.solution)
		local utilise = false
		for _, i in ipairs(g.noeuds) do
			local t = carte.cases[i].t
			if (t == "R" or t == "U") and E.noeuds[i].ports > 0 then utilise = true end
		end
		if not utilise then stats.echecs.relais += 1; return nil end
	end
	local indice = #g.liens + unites
	if indice < Pf.indice[1] or indice > Pf.indice[2] then stats.echecs.bande += 1; return nil end
	carte.minimum = S1.min
	carte.meta = { nbValides = S2.nbValides, nbOpt = S2.nbOpt, enumComplet = S2.enumComplet, noeudsMin = S1.noeudsMin,
		noeudsEnum = S2.noeudsEnum, coutTemoin = ET.cout, unites = unites, liens = #g.liens, hist = S2.hist,
		indice = indice, facteurTemps = math.clamp(indice / Pf.indiceMedian, 0.85, 1.15),
		modePerte = modePerte or false, nbOptSansPerte = S2.nbOptSansPerte, nbValidesSansPerte = S2.nbValidesSansPerte }
	return carte, g, S1.solution, rT
end

-- Generer(diff, graine) -> carte (avec .minimum et .meta : SERVEUR uniquement), graphe, une solution optimale, temoin, stats
-- ou nil si aucun essai n'aboutit (le serveur passe alors a une autre graine).
-- apres (facultatif) : fonction(rnd, carte, g, sol, stats) -> true pour garder la carte (utilise par le mode Hyper :
-- avaries et plan garanti), avec le MEME tirage aleatoire, donc toujours deterministe.
function G.Generer(diff, graine, apres)
	local Pf = G.PROFILS[diff]
	assert(Pf, "difficulte inconnue : " .. tostring(diff))
	graine = math.floor(graine) % 2147483647
	local rnd = Random.new(graine)
	local stats = { essais = 0, echecs = { croissance = 0, echangeur = 0, incoherent = 0, solveur = 0, peuDeSolutions = 0,
		piege = 0, tropOptimales = 0, relais = 0, bande = 0, perte = 0, hyper = 0 } }
	-- J1-1 : la part de cartes a pertes est tiree une fois par graine (aucun tirage pour Normal et Avance)
	local modePerte = false
	if Pf.partPerte then modePerte = rnd:NextNumber() < Pf.partPerte end
	for _ = 1, G.ESSAIS_MAX do
		stats.essais += 1
		local carte, g, sol, temoinR = essayer(rnd, Pf, stats, modePerte)
		if carte and apres and not apres(rnd, carte, g, sol, stats) then stats.echecs.hyper += 1; carte = nil end
		if carte then
			carte.version, carte.diff, carte.graine = G.VERSION, diff, graine
			carte.code = string.format("AN%d-%s-%08X", G.VERSION, LETTRE[diff], graine)
			carte.meta.essais = stats.essais
			return carte, g, sol, temoinR, stats
		end
	end
	return nil, nil, nil, nil, stats
end

-- Version publique d'une carte (ce que le client recevra) : ni minimum, ni solution, ni statistiques.
function G.Publique(carte)
	local cases = {}
	for i = 1, carte.n * carte.n do
		local e = carte.cases[i]
		if e then cases[#cases + 1] = { i, e.t, e.p or e.d or e.max or e.k or 0, e.k } end
	end
	return { n = carte.n, cases = cases, pertes = carte.pertes, budget = carte.budget, code = carte.code, diff = carte.diff }
end

-- Relecture d'un code de carte ("AN1-E-00A3F2C9") -> difficulte, graine, version
function G.LireCode(code)
	local v, l, h = string.match(tostring(code), "^AN(%d+)%-(%a)%-(%x+)$")
	if not v then return nil end
	for _, diff in ipairs({ "normal", "avance", "expert", "hyper" }) do
		if LETTRE[diff] == l then return diff, tonumber(h, 16), tonumber(v) end
	end
	return nil
end

return G
