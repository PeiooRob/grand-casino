--!optimize 2
-- Avaries (SERVEUR uniquement) d'Azure Network : mode Hyper evolutif. Etape 3 du plan (10/12/2026).
-- Une partie Hyper = 3 phases sur la MEME carte. Entre deux phases, une avarie ANNONCEE DES LE DEBUT modifie la carte ;
-- le reseau du joueur est transpose (les conduits devenus impossibles sont coupes, sans cout) puis il dispose d'au plus
-- PARAMS.quota modifications (AzureNetworkLogique.Difference) pour le rendre valide.
-- GARANTIES :
--   1. a la generation, un PLAN complet existe (phase 1, 2, 3) qui respecte les quotas et atteint le minimum de chaque phase ;
--   2. a l'activation d'une phase, A.Viable verifie qu'il reste une suite gagnante depuis le reseau du joueur : sinon,
--      l'activation est refusee sans rien reveler. Le reseau de debut de phase etant toujours viable et le decompte etant une
--      difference (on peut revenir au debut de phase), le joueur ne peut jamais se retrouver bloque ; seul le chrono peut echouer ;
--   3. un PIEGE d'anticipation existe toujours : un reseau de phase 1 valide mais non viable, ou optimal mais sans suite optimale ;
--   4. chaque avarie a un EFFET : elle rend invalide TOUT reseau optimal de la phase precedente (il faut toujours reagir).
-- Tout est deterministe (meme graine = memes avaries, meme plan).
local RS = game:GetService("ReplicatedStorage")
local L = require(RS:WaitForChild("AilePrestige"):WaitForChild("AzureNetworkLogique"))
local C = require(RS:WaitForChild("AilePrestige"):WaitForChild("AzureNetworkConfig"))
local Solveur = require(script.Parent:WaitForChild("Solveur"))
local Gen = require(script.Parent:WaitForChild("Generateur"))

local A = {}
-- reglages lus dans AzureNetworkConfig (etape 5) ; valeurs par defaut si la configuration est ancienne
local REG = C.REGLAGES or {}
local VER = C.VERIFICATION or {}
A.PARAMS = {
	quota = REG.QUOTA or 3,                 -- modifications autorisees par transition (valide le 10/12/2026)
	limite = REG.LIMITE_HYPER or 720,       -- chrono PROVISOIRE de 12 min (reglable apres les simulations)
	essaisAvaries = 10,   -- tirages d'avaries pour une meme carte de phase 1
	capPlan = 200,        -- reseaux optimaux de phase 2 examines par reseau optimal de phase 1
	capViable = (VER.principal and VER.principal.capViable) or 5000,           -- au-dela : resultat incertain
	limiteNoeuds = (VER.principal and VER.principal.limiteNoeuds) or 400000,
	secours = VER.secours or { limiteNoeuds = 4000000, capViable = 50000 },   -- verification de secours (JH-3)
	piegesExamines = 40,  -- reseaux valides de phase 1 examines pour mesurer les pieges
}
A.TYPES = { "faille", "demande", "affaibli", "nouveau" }
A.NOMS = { faille = "Faille", demande = "Demande accrue", affaibli = "Generateur affaibli", nouveau = "Nouveau phare" }
local INF = math.huge
local NOEUD = L.NOEUD
local DX = { 0, 1, 0, -1 }
local DY = { -1, 0, 1, 0 }

local function melanger(rnd, t)
	for i = #t, 2, -1 do local j = rnd:NextInteger(1, i); t[i], t[j] = t[j], t[i] end
	return t
end
local function copieCarte(c)
	local cases = {}
	for i = 1, c.n * c.n do local e = c.cases[i]; if e then cases[i] = table.clone(e) end end
	return { n = c.n, cases = cases, pertes = c.pertes }
end
function A.Budget(minimum)
	return math.max(minimum + 1, math.ceil(minimum * (1 + Gen.PROFILS.hyper.marge)))
end

-- ===== Application d'une avarie (la carte d'origine n'est jamais modifiee) =====
-- avarie = { type, case, valeur, avant }
--   faille   : case vide -> faille (les conduits qui la traversent sont coupes)
--   nouveau  : case vide -> phare de demande valeur (les conduits qui la traversent sont coupes)
--   demande  : phare -> demande = valeur
--   affaibli : generateur -> production = valeur
function A.Appliquer(carte, av)
	local c = copieCarte(carte)
	local e = c.cases[av.case]
	if av.type == "faille" then
		assert(e == nil, "faille sur une case occupee"); c.cases[av.case] = { t = "F" }
	elseif av.type == "nouveau" then
		assert(e == nil, "nouveau phare sur une case occupee"); c.cases[av.case] = { t = "P", d = av.valeur }
	elseif av.type == "demande" then
		assert(e and e.t == "P", "demande : pas un phare"); e.d = av.valeur
	elseif av.type == "affaibli" then
		assert(e and e.t == "G", "affaibli : pas un generateur"); e.p = av.valeur
	else error("avarie inconnue : " .. tostring(av.type)) end
	return c
end

-- ===== Transposition d'un reseau d'une phase a la suivante =====
-- Un conduit est garde (meme jauge, meme sens) si le lien entre les memes extremites existe encore ; sinon il est coupe.
function A.Transposer(gA, r, gB)
	local r2, coupes = {}, {}
	for id = 1, #gA.liens do
		local s = r[id]
		if s then
			local l = gA.liens[id]
			local nid = L.Lien(gB, l.a, l.b)
			if nid then r2[nid] = { j = s.j, de = s.de } else table.insert(coupes, { a = l.a, b = l.b, j = s.j }) end
		end
	end
	return r2, coupes
end

-- ===== Viabilite : reste-t-il une suite gagnante depuis le reseau r de la phase k ? =====
-- Renvoie ok, phaseEnEchec (la premiere phase qu'on ne pourra pas reussir), certain (false si une limite a ete atteinte).
-- lim (facultatif) = { limiteNoeuds, capViable } : limites de calcul (secours : limites elargies).
function A.Viable(def, k, r, lim)
	local ph = def.phases
	if k >= #ph then return true, nil, true end
	local P = A.PARAMS
	lim = lim or { limiteNoeuds = P.limiteNoeuds, capViable = P.capViable }
	local suivant = ph[k + 1]
	local S = A.Transposer(ph[k].g, r, suivant.g)
	if k + 1 == #ph then
		local ok, _, certain = Solveur.Existe(suivant.g, { plafond = suivant.budget, reference = S, quota = def.quota, limite = lim.limiteNoeuds })
		return ok, (not ok) and (k + 1) or nil, certain
	end
	local E = Solveur.Enumerer(suivant.g, { plafond = suivant.budget, reference = S, quota = def.quota, capEnum = lim.capViable,
		collecter = lim.capViable, limite = lim.limiteNoeuds })
	if E.nbValides == 0 then return false, k + 1, E.complet end
	local certainTout = E.complet
	for _, s in ipairs(E.solutions) do
		local ok, _, certain = A.Viable(def, k + 1, s.r, lim)
		if ok then return true, nil, true end
		if not certain then certainTout = false end
	end
	return false, k + 2, certainTout
end

-- Verification de secours PAR LE PLAN (certaine quand elle repond oui) : depuis le reseau r de la phase k, le reseau du
-- plan garanti de la phase suivante est-il atteignable dans le quota ? (le plan continue ensuite jusqu'a la phase 3).
function A.VersPlan(def, k, r)
	if not def.plan or k >= #def.phases then return false end
	local S = A.Transposer(def.phases[k].g, r, def.phases[k + 1].g)
	return L.Difference(def.phases[k + 1].g, S, def.plan[k + 1]) <= def.quota
end

-- ===== Choix des avaries (elles doivent toucher le reseau attendu) =====
local function casesTraversees(c, g, reseaux)
	local vu, t = {}, {}
	for _, r in ipairs(reseaux) do
		for id = 1, #g.liens do
			if r[id] then
				for _, x in ipairs(g.liens[id].inter) do
					if c.cases[x] == nil and not vu[x] then vu[x] = true; table.insert(t, x) end
				end
			end
		end
	end
	table.sort(t)
	return t
end
local function alignements(c, i)
	local n = c.n
	local x0, y0 = L.XY(n, i)
	local vus = 0
	for d = 1, 4 do
		local x, y = x0, y0
		for _ = 1, n do
			x += DX[d]; y += DY[d]
			if x < 1 or x > n or y < 1 or y > n then break end
			local e = c.cases[L.Index(n, x, y)]
			if e and e.t ~= "X" then if NOEUD[e.t] and e.t ~= "P" then vus += 1 end; break end
		end
	end
	return vus
end
local function choisir(rnd, typ, c, g, reseaux)
	local n = c.n
	if typ == "faille" then
		local t = casesTraversees(c, g, reseaux)
		if #t == 0 then return nil end
		return { type = "faille", case = t[rnd:NextInteger(1, #t)] }
	elseif typ == "nouveau" then
		-- case vide alignee avec au moins un noeud qui peut l'alimenter ; une fois sur deux, sur le trajet d'un conduit
		local base
		if rnd:NextNumber() < 0.5 then base = casesTraversees(c, g, reseaux)
		else base = {}; for i = 1, n * n do if c.cases[i] == nil then table.insert(base, i) end end end
		local cands = {}
		for _, i in ipairs(base) do if alignements(c, i) >= 1 then table.insert(cands, i) end end
		if #cands == 0 then return nil end
		return { type = "nouveau", case = cands[rnd:NextInteger(1, #cands)], valeur = rnd:NextInteger(1, 2) }
	elseif typ == "demande" then
		local t = {}
		for i = 1, n * n do local e = c.cases[i]; if e and e.t == "P" and e.d < 4 then table.insert(t, i) end end
		if #t == 0 then return nil end
		local i = t[rnd:NextInteger(1, #t)]
		return { type = "demande", case = i, avant = c.cases[i].d, valeur = c.cases[i].d + 1 }
	elseif typ == "affaibli" then
		-- un generateur qui emet vraiment dans le reseau attendu
		local t = {}
		for i = 1, n * n do
			local e = c.cases[i]
			if e and e.t == "G" and e.p >= 2 then
				local emet = false
				for _, r in ipairs(reseaux) do
					for d = 1, 4 do local id = g.parNoeud[i][d]; if id and r[id] then emet = true end end
				end
				if emet then table.insert(t, i) end
			end
		end
		if #t == 0 then return nil end
		local i = t[rnd:NextInteger(1, #t)]
		local p = c.cases[i].p
		local delta = (p >= 4) and rnd:NextInteger(1, 2) or 1
		return { type = "affaibli", case = i, avant = p, valeur = p - delta }
	end
	return nil
end

-- ===== Plan optimal : N1 (min 1) -> N2 (min 2, <= quota) -> N3 (min 3, <= quota) =====
local function chercherPlan(phases, departs, quota)
	local P = A.PARAMS
	for _, r1 in ipairs(departs) do
		local S2 = A.Transposer(phases[1].g, r1, phases[2].g)
		local E2 = Solveur.Enumerer(phases[2].g, { plafond = phases[2].minimum, reference = S2, quota = quota,
			capEnum = P.capPlan, collecter = P.capPlan, limite = P.limiteNoeuds })
		for _, s2 in ipairs(E2.solutions) do
			local S3 = A.Transposer(phases[2].g, s2.r, phases[3].g)
			local ok, r3 = Solveur.Existe(phases[3].g, { plafond = phases[3].minimum, reference = S3, quota = quota, limite = P.limiteNoeuds })
			if ok then return { r1, s2.r, r3 } end
		end
	end
	return nil
end
A.ChercherPlan = chercherPlan

-- Vrai si l'avarie casse chacun des reseaux donnes (une fois transposes, aucun n'est plus valide).
local function casseTout(gA, reseaux, gB)
	for _, r in ipairs(reseaux) do
		if L.Evaluer(gB, (A.Transposer(gA, r, gB))).valide then return false end
	end
	return true
end

-- Prepare les phases 2 et 3 d'une carte de phase 1 deja generee (meme tirage aleatoire). nil si rien ne convient.
local function preparerHyper(rnd, carte, g, stats)
	local P = A.PARAMS
	local E1 = Solveur.Enumerer(g, { plafond = carte.budget, capEnum = 500, collecter = 500, limite = P.limiteNoeuds })
	if not E1.complet then stats.hyper.enumeration += 1; return nil end
	local opt1, val1 = {}, {}
	for _, s in ipairs(E1.solutions) do
		if s.cout == carte.minimum then table.insert(opt1, s.r) end
		table.insert(val1, s.r)
	end
	local p1 = { carte = carte, g = g, minimum = carte.minimum, budget = carte.budget }
	for _ = 1, P.essaisAvaries do
		local types = melanger(rnd, table.clone(A.TYPES))
		local av2 = choisir(rnd, types[1], carte, g, opt1)
		if not av2 then stats.hyper.choix += 1; continue end
		av2.phase = 2
		local c2 = A.Appliquer(carte, av2)
		local g2 = L.Preparer(c2)
		local R2 = Solveur.Resoudre(g2, { limite = P.limiteNoeuds })
		if not R2.complet or R2.min == INF then stats.hyper.insoluble += 1; continue end
		c2.minimum, c2.budget = R2.min, A.Budget(R2.min)
		if not casseTout(g, opt1, g2) then stats.hyper.sansEffet += 1; continue end
		local E2o = Solveur.Enumerer(g2, { plafond = R2.min, capEnum = 200, collecter = 200, limite = P.limiteNoeuds })
		local opt2 = {}
		for _, s in ipairs(E2o.solutions) do table.insert(opt2, s.r) end
		local av3 = choisir(rnd, types[2], c2, g2, opt2)
		if not av3 then stats.hyper.choix += 1; continue end
		av3.phase = 3
		local c3 = A.Appliquer(c2, av3)
		local g3 = L.Preparer(c3)
		local R3 = Solveur.Resoudre(g3, { limite = P.limiteNoeuds })
		if not R3.complet or R3.min == INF then stats.hyper.insoluble += 1; continue end
		c3.minimum, c3.budget = R3.min, A.Budget(R3.min)
		if not E2o.complet or not casseTout(g2, opt2, g3) then stats.hyper.sansEffet += 1; continue end
		local phases = { p1, { carte = c2, g = g2, minimum = R2.min, budget = c2.budget, solution = R2.solution },
			{ carte = c3, g = g3, minimum = R3.min, budget = c3.budget, solution = R3.solution } }
		local plan = chercherPlan(phases, opt1, P.quota)
		if not plan then stats.hyper.sansPlan += 1; continue end
		-- pieges d'anticipation
		local defT = { phases = phases, quota = P.quota }
		local nonViables, examines, incertains = 0, 0, 0
		for i, r in ipairs(val1) do
			if i > P.piegesExamines then break end
			examines += 1
			local ok, _, certain = A.Viable(defT, 1, r)
			if not certain then incertains += 1 end
			if not ok then nonViables += 1 end
		end
		local optSansPlan = 0
		for _, r in ipairs(opt1) do if not chercherPlan(phases, { r }, P.quota) then optSansPlan += 1 end end
		if nonViables + optSansPlan == 0 then stats.hyper.sansPiege += 1; continue end
		return {
			phases = phases,
			avaries = { av2, av3 },
			plan = plan,
			pieges = { valides = #val1, examines = examines, nonViables = nonViables, optimaux = #opt1, optSansPlan = optSansPlan,
				incertains = incertains },
		}
	end
	return nil
end

-- ===== Definitions de partie =====
-- def = { diff, code, graine, quota, limite, facteurTemps, phases = { {carte, g, minimum, budget, solution} },
--         avaries (Hyper), plan (Hyper), pieges (Hyper), meta } : SERVEUR uniquement
function A.Generer(graine)
	local hyper
	local carte, g, sol, _, stats = Gen.Generer("hyper", graine, function(rnd, c, gg, s, st)
		st.hyper = st.hyper or { enumeration = 0, choix = 0, insoluble = 0, sansEffet = 0, sansPlan = 0, sansPiege = 0 }
		hyper = preparerHyper(rnd, c, gg, st)
		return hyper ~= nil
	end)
	if not carte then return nil, stats end
	hyper.phases[1].solution = sol
	return {
		diff = "hyper", code = carte.code, graine = carte.graine, quota = A.PARAMS.quota, limite = A.PARAMS.limite,
		facteurTemps = carte.meta.facteurTemps, phases = hyper.phases, avaries = hyper.avaries, plan = hyper.plan,
		pieges = hyper.pieges, meta = carte.meta,
	}, stats
end
function A.Definition(diff, graine)
	if diff == "hyper" then return A.Generer(graine) end
	local carte, g, sol, _, stats = Gen.Generer(diff, graine)
	if not carte then return nil, stats end
	return { diff = diff, code = carte.code, graine = carte.graine, facteurTemps = carte.meta.facteurTemps, meta = carte.meta,
		phases = { { carte = carte, g = g, minimum = carte.minimum, budget = carte.budget, solution = sol } } }, stats
end
-- Definition construite a la main (tests) : carte de phase 1 + avaries ; minimums et budgets calcules.
function A.DefinitionManuelle(carte1, avaries, quota)
	local phases = {}
	local c = carte1
	for k = 1, #avaries + 1 do
		if k > 1 then c = A.Appliquer(c, avaries[k - 1]) end
		local g = L.Preparer(c)
		local R = Solveur.Resoudre(g, {})
		c.minimum = R.min
		c.budget = c.budget or ((R.min < INF) and A.Budget(R.min) or 99)
		phases[k] = { carte = c, g = g, minimum = R.min, budget = c.budget, solution = R.solution }
	end
	return { diff = "hyper", code = "MANUEL", quota = quota or A.PARAMS.quota, limite = A.PARAMS.limite, facteurTemps = 1,
		phases = phases, avaries = avaries }
end

-- Bulletin d'avaries PUBLIC (annonce des le debut) : ni minimum, ni plan.
function A.Bulletin(def)
	local t = {}
	if not def.avaries then return t end
	local n = def.phases[1].carte.n
	for k, av in ipairs(def.avaries) do
		table.insert(t, { phase = k + 1, type = av.type, nom = A.NOMS[av.type], case = av.case, coord = L.Nom(n, av.case),
			avant = av.avant, valeur = av.valeur, budget = def.phases[k + 1].budget })
	end
	return t
end

return A
