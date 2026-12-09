-- Generateur (serveur) : creation procedurale des enigmes de Ruby Prism + solveur exact.
--  1) construction : des rayons sont traces depuis les sources ; des miroirs / prismes / filtres sont poses sur leur trajet,
--     puis les cristaux sont places sur les rayons (l'orientation de construction est donc toujours une solution)
--  2) solveur : exploration en profondeur des seuls elements reellement touches par les rayons
--     -> toutes les solutions, part des positions gagnantes, elements indispensables
--  3) position de depart melangee : distance minimale a une solution = nombre de mouvements de reference (par)
--  Rejet si : impossible, trop simple, trop de solutions, ou trop complexe a verifier.
local RS = game:GetService("ReplicatedStorage")
local AP = RS:WaitForChild("AilePrestige")
local L = require(AP:WaitForChild("RubyPrismLogique"))
local G = {}

local LIMITE_FEUILLES = 30000

local function entre(rnd, r) return rnd:NextInteger(r[1], math.max(r[1], r[2])) end
local function melanger(rnd, t) for i = #t, 2, -1 do local j = rnd:NextInteger(1, i); t[i], t[j] = t[j], t[i] end return t end

-- ================= SOLVEUR =================
-- renvoie { solutions = { {assign} }, feuilles, poidsGagnant (0..1), essentiels = {i}, abandon }
function G.Resoudre(p, cederTous)
	local assign = {}
	local solutions, feuilles, poids = {}, 0, 0
	local m = #p.mobiles
	local abandon = false
	local profondeur = 0
	local function explorer()
		if abandon then return end
		local r = L.Tracer(p, assign, true)
		if r.besoin then
			profondeur += 1
			for o = 0, 1 do
				assign[r.besoin] = o
				explorer()
			end
			assign[r.besoin] = nil
			profondeur -= 1
			return
		end
		feuilles += 1
		if feuilles > LIMITE_FEUILLES then abandon = true return end
		if cederTous and feuilles % cederTous == 0 then task.wait() end
		if r.resolu then
			local copie, k = {}, 0
			for i, o in pairs(assign) do copie[i] = o; k += 1 end
			solutions[#solutions + 1] = copie
			poids += 2 ^ (m - k)
		end
	end
	explorer()
	local ess = {}
	if #solutions > 0 then
		for _, i in ipairs(p.mobiles) do
			local v = solutions[1][i]
			local force = v ~= nil
			for s = 2, #solutions do if solutions[s][i] ~= v then force = false break end end
			if force then ess[#ess + 1] = i end
		end
	end
	return { solutions = solutions, feuilles = feuilles, poidsGagnant = poids / (2 ^ m), essentiels = ess, abandon = abandon }
end

-- distance minimale (en rotations) entre un etat et l'ensemble des solutions
function G.Distance(solutions, etat)
	local best = math.huge
	for _, s in ipairs(solutions) do
		local d = 0
		for i, o in pairs(s) do if etat[i] ~= o then d += 1 end end
		if d < best then best = d end
	end
	return best
end

-- ================= CONSTRUCTION =================
local function construire(D, rnd)
	local n = D.taille
	local p = { n = n, elements = {}, parCase = {} }
	local occ = {}
	local function cle(x, y) return y * n + x end
	local function dedans(x, y) return x >= 0 and y >= 0 and x < n and y < n end
	local function libre(x, y) return dedans(x, y) and not occ[cle(x, y)] end
	local function poser(e)
		p.elements[#p.elements + 1] = e
		occ[cle(e.x, e.y)] = e
		return e
	end
	-- sources sur le bord, tournees vers l'interieur
	local nbS = entre(rnd, D.sources)
	local bords = {}
	for k = 1, n - 2 do
		bords[#bords + 1] = { k, 0, 2 }; bords[#bords + 1] = { k, n - 1, 0 }
		bords[#bords + 1] = { 0, k, 1 }; bords[#bords + 1] = { n - 1, k, 3 }
	end
	melanger(rnd, bords)
	local couleurs = melanger(rnd, table.clone(D.couleursSources))
	local sources = {}
	for _, b in ipairs(bords) do
		if #sources >= nbS then break end
		local ok = libre(b[1], b[2])
		for _, s in ipairs(sources) do
			-- pas deux sources sur la meme ligne face a face, ni cote a cote
			if math.abs(s.x - b[1]) + math.abs(s.y - b[2]) <= 2 then ok = false end
		end
		if ok then
			sources[#sources + 1] = poser({ t = "source", x = b[1], y = b[2], d = b[3], c = couleurs[(#sources % #couleurs) + 1] })
		end
	end
	-- obstacles (pas sur le bord, pas juste devant une source)
	local nbO = entre(rnd, D.obstacles)
	local essais = 0
	while nbO > 0 and essais < 200 do
		essais += 1
		local x, y = rnd:NextInteger(1, n - 2), rnd:NextInteger(1, n - 2)
		local devant = false
		for _, s in ipairs(sources) do if s.x + L.DX[s.d] == x and s.y + L.DY[s.d] == y then devant = true end end
		if libre(x, y) and not devant then poser({ t = "obsidienne", x = x, y = y }); nbO -= 1 end
	end
	-- marche des rayons : pose des miroirs / prismes / filtres de la solution
	local prismesRestants = entre(rnd, D.prismes)
	local filtresRestants = entre(rnd, D.filtres)
	local surChemin = {}
	local marches = {}
	for _, s in ipairs(sources) do marches[#marches + 1] = { s.x, s.y, s.d, s.c, entre(rnd, D.tours) } end
	local im = 1
	while im <= #marches and im <= 12 do
		local x, y, d, c, tours = table.unpack(marches[im])
		im += 1
		local pas, depuisVirage = 0, 0
		while pas < n * 3 do
			local nx, ny = x + L.DX[d], y + L.DY[d]
			if not dedans(nx, ny) or occ[cle(nx, ny)] then break end
			pas += 1; depuisVirage += 1
			surChemin[cle(nx, ny)] = true
			local action = nil
			if tours > 0 and depuisVirage >= 1 and rnd:NextNumber() < D.pTour + (depuisVirage >= 3 and 0.25 or 0) then action = "virage"
			elseif filtresRestants > 0 and c ~= 1 and c ~= 2 and c ~= 4 and rnd:NextNumber() < 0.35 then action = "filtre" end
			if action == "virage" then
				local cands = melanger(rnd, { (d + 1) % 4, (d + 3) % 4 })
				local fait = false
				for _, nd in ipairs(cands) do
					local ax, ay = nx + L.DX[nd], ny + L.DY[nd]
					if libre(ax, ay) then
						local t = "miroir"
						if prismesRestants > 0 and rnd:NextNumber() < 0.45 then t = "prisme"; prismesRestants -= 1 end
						poser({ t = t, x = nx, y = ny, o = L.OrientationPour(d, nd), m = true })
						if t == "prisme" then marches[#marches + 1] = { nx, ny, d, c, math.max(1, tours - 1) } end
						d = nd; tours -= 1; depuisVirage = 0; fait = true
						break
					end
				end
				x, y = nx, ny
				if not fait and false then break end
			elseif action == "filtre" then
				local choix = {}
				for f = 1, 6 do if bit32.band(c, f) ~= 0 and bit32.band(c, f) ~= c then choix[#choix + 1] = f end end
				if #choix > 0 then
					local f = choix[rnd:NextInteger(1, #choix)]
					poser({ t = "filtre", x = nx, y = ny, c = f })
					c = bit32.band(c, f); filtresRestants -= 1
				end
				x, y = nx, ny
			else
				x, y = nx, ny
			end
		end
	end
	L.Preparer(p)
	local sol = {}
	for _, e in ipairs(p.elements) do if e.m then sol[e.id] = e.o end end
	-- cristaux : places un par un sur les rayons encore vivants
	local nbC = entre(rnd, D.cristaux)
	for k = 1, nbC do
		local r = L.Tracer(p, sol, false)
		local cases = {}
		for _, sg in ipairs(r.segments) do
			local x1, y1, x2, y2, c = sg[1], sg[2], sg[3], sg[4], sg[5]
			local dx, dy = (x2 > x1 and 1) or (x2 < x1 and -1) or 0, (y2 > y1 and 1) or (y2 < y1 and -1) or 0
			local x, y = x1, y1
			local long = math.max(math.abs(x2 - x1), math.abs(y2 - y1))
			for s = 1, math.floor(long + 1e-6) do
				x += dx; y += dy
				local xi, yi = math.floor(x + 0.5), math.floor(y + 0.5)
				if dedans(xi, yi) and not occ[cle(xi, yi)] then
					local cc = cle(xi, yi)
					local info = cases[cc] or { x = xi, y = yi, c = 0, n = 0, rang = 0 }
					info.c = bit32.bor(info.c, c); info.n += 1; info.rang = math.max(info.rang, s)
					cases[cc] = info
				end
			end
		end
		local liste, total = {}, 0
		for _, info in pairs(cases) do
			local w = 1 + info.rang * 0.4
			if D.melange and info.n >= 2 and info.c ~= 1 and info.c ~= 2 and info.c ~= 4 then w *= 6 end
			-- pas collee a une source
			for _, s in ipairs(sources) do if math.abs(s.x - info.x) + math.abs(s.y - info.y) <= 1 then w *= 0.05 end end
			liste[#liste + 1] = { info, w }; total += w
		end
		if #liste == 0 then break end
		local tirage = rnd:NextNumber() * total
		local choisi = liste[#liste][1]
		for _, l in ipairs(liste) do tirage -= l[2]; if tirage <= 0 then choisi = l[1] break end end
		poser({ t = "cristal", x = choisi.x, y = choisi.y, c = 0 })
		L.Preparer(p)
	end
	local r = L.Tracer(p, sol, false)
	local nbCristaux = 0
	for i, e in ipairs(p.elements) do
		if e.t == "cristal" then
			e.c = r.recu[i] or 0
			if e.c == 0 then return nil end
			nbCristaux += 1
		end
	end
	if nbCristaux < D.cristaux[1] then return nil end
	-- cases eclairees dans la solution (pour placer sceaux et leurres hors des rayons)
	local eclaire = {}
	for _, sg in ipairs(r.segments) do
		local x1, y1, x2, y2 = sg[1], sg[2], sg[3], sg[4]
		local dx, dy = (x2 > x1 and 1) or (x2 < x1 and -1) or 0, (y2 > y1 and 1) or (y2 < y1 and -1) or 0
		local x, y = x1, y1
		eclaire[cle(math.floor(x + 0.5), math.floor(y + 0.5))] = true
		for s = 1, math.floor(math.max(math.abs(x2 - x1), math.abs(y2 - y1)) + 1e-6) do
			x += dx; y += dy
			eclaire[cle(math.floor(x + 0.5), math.floor(y + 0.5))] = true
		end
	end
	local function voisinRayon(x, y)
		for d = 0, 3 do if eclaire[cle(x + L.DX[d], y + L.DY[d])] then return true end end
		return false
	end
	local function caseHorsRayon(pres)
		for essai = 1, 80 do
			local x, y = rnd:NextInteger(0, n - 1), rnd:NextInteger(0, n - 1)
			if libre(x, y) and not eclaire[cle(x, y)] and (not pres or voisinRayon(x, y)) then return x, y end
		end
	end
	-- sceaux noirs : a cote des rayons (une mauvaise rotation peut les eclairer)
	for k = 1, entre(rnd, D.sceaux) do
		local x, y = caseHorsRayon(true)
		if x then poser({ t = "sceau", x = x, y = y }) end
	end
	-- leurres : miroirs ou prismes hors du trajet de la solution
	for k = 1, entre(rnd, D.leurres) do
		local x, y = caseHorsRayon(true)
		if x then poser({ t = (rnd:NextNumber() < 0.25 and D.prismes[2] > 0) and "prisme" or "miroir", x = x, y = y, o = rnd:NextInteger(0, 1), m = true }) end
	end
	-- quelques elements fixes (deja bien orientes, rives d'or)
	for _, e in ipairs(p.elements) do
		if e.m and rnd:NextNumber() < D.pFixe then e.m = nil end
	end
	L.Preparer(p)
	if #p.mobiles < D.mobilesMin or #p.mobiles > D.mobilesMax then return nil end
	return p
end

function G.Signature(p)
	local t = {}
	for _, e in ipairs(p.elements) do t[#t + 1] = e.t:sub(1, 2) .. e.x .. "," .. e.y .. (e.c or "") end
	table.sort(t)
	return p.n .. ":" .. table.concat(t, ";")
end

-- genere une enigme valide pour la difficulte D. ceder = nombre de feuilles entre deux task.wait (serveur)
-- part du plateau occupee par les elements actifs (lignes x colonnes utilisees) : evite les enigmes tassees dans un coin
local function couverture(p, n)
	local lignes, colonnes, nl, nc = {}, {}, 0, 0
	for _, e in ipairs(p.elements) do
		if e.t ~= "obsidienne" then
			if not lignes[e.y] then lignes[e.y] = true; nl += 1 end
			if not colonnes[e.x] then colonnes[e.x] = true; nc += 1 end
		end
	end
	return (nl * nc) / (n * n)
end
G.Couverture = couverture

function G.Generer(D, rnd, ceder, dejaVues)
	local stats = { essais = 0, rejets = {} }
	local function rejet(r) stats.rejets[r] = (stats.rejets[r] or 0) + 1 end
	for essai = 1, 400 do
		stats.essais = essai
		if ceder and essai % 4 == 0 then task.wait() end
		local p = construire(D, rnd)
		if not p then rejet("construction")
		elseif essai < 300 and D.couvertureMin and couverture(p, D.taille) < D.couvertureMin then rejet("trop groupe")
		elseif dejaVues and dejaVues[G.Signature(p)] then rejet("deja vue")
		else
			local s = G.Resoudre(p, ceder)
			if s.abandon then rejet("trop complexe")
			elseif #s.solutions == 0 then rejet("impossible")
			elseif s.poidsGagnant > D.fracMax then rejet("trop de solutions")
			elseif #s.essentiels < D.essentielsMin then rejet("trop peu d'elements utiles")
			else
				-- position de depart : on part d'une solution et on derange des elements indispensables
				local meilleure = nil
				for k = 1, 40 do
					local etat = {}
					for _, i in ipairs(p.mobiles) do etat[i] = rnd:NextInteger(0, 1) end
					local base = s.solutions[rnd:NextInteger(1, #s.solutions)]
					for i, o in pairs(base) do etat[i] = o end
					local ess = melanger(rnd, table.clone(s.essentiels))
					local cible = rnd:NextInteger(D.parMin, math.max(D.parMin, math.min(D.parMax, #ess)))
					for j = 1, math.min(cible, #ess) do etat[ess[j]] = 1 - etat[ess[j]] end
					local d = G.Distance(s.solutions, etat)
					if d >= D.parMin and d <= D.parMax and not L.Tracer(p, etat, false).resolu then meilleure = { etat = etat, par = d } break end
				end
				if not meilleure then rejet("depart")
				else
					p.depart = meilleure.etat
					p.par = meilleure.par
					p.infoSolveur = { solutions = #s.solutions, feuilles = s.feuilles, part = s.poidsGagnant, essentiels = #s.essentiels, mobiles = #p.mobiles }
					p.solutions = s.solutions
					stats.ok = true
					return p, stats
				end
			end
		end
	end
	return nil, stats
end

return G
