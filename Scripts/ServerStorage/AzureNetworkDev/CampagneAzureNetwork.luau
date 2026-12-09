-- CampagneAzureNetwork (Studio uniquement, jamais charge par le jeu) : controles reproductibles du generateur et du solveur.
-- Etape 2 du plan (09/12/2026). Chaque fonction cede la main regulierement (task.wait) : a lancer dans un task.spawn.
--   C.ForceBrute(L, S, nb)          -> solveur compare a l'enumeration complete sur nb petites cartes aleatoires
--   C.Campagne(L, Gen, diff, nb)    -> nb graines : validite, determinisme (100 premieres), budget, fuite de la carte publique, stats
--   C.Miroir(L, S, Gen, diff, nb)   -> minimum et nombre de solutions invariants par miroir et transposition
--   C.Rejouer(L, Gen, code)         -> recree exactement une carte a partir de son code ("AN1-E-00000001")
local C = {}
local H = game:GetService("HttpService")
local function ceder(etat) if os.clock() - etat.t > 0.2 then task.wait(); etat.t = os.clock() end end

function C.ForceBrute(L, S, nb)
	local rnd = Random.new(77)
	local kinds = { "G", "P", "P", "R", "R", "U", "X", "F" }
	local R = { comparees = 0, ecarts = 0, ignorees = 0, solubles = 0, solutionsInvalides = 0 }
	local et = { t = os.clock() }
	for _ = 1, nb do
		local n = rnd:NextInteger(3, 4)
		local c = { n = n, cases = {}, pertes = (n == 4) or rnd:NextNumber() < 0.5 }
		for i = 1, n * n do
			if rnd:NextNumber() < 0.6 then
				local t = kinds[rnd:NextInteger(1, #kinds)]
				if t == "G" then c.cases[i] = { t = "G", p = rnd:NextInteger(1, 4) }
				elseif t == "P" then c.cases[i] = { t = "P", d = rnd:NextInteger(1, 2) }
				elseif t == "R" then c.cases[i] = { t = "R", k = rnd:NextInteger(2, 4) }
				elseif t == "U" then c.cases[i] = { t = "U", k = 4, max = rnd:NextInteger(1, 3) }
				else c.cases[i] = { t = t } end
			end
		end
		local g = L.Preparer(c)
		local bf = S.ForceBrute(L, g, 15000)
		if not bf then R.ignorees += 1 else
			local r = S.Resoudre(g, { plafond = 200, capEnum = 100000 })
			R.comparees += 1
			if r.min ~= bf.min or (bf.min < math.huge and (r.nbOpt ~= bf.nbOpt or r.nbValides ~= bf.nbValides)) then R.ecarts += 1 end
			if r.solution then
				R.solubles += 1
				local E = L.Evaluer(g, r.solution)
				if not E.valide or E.cout ~= r.min then R.solutionsInvalides += 1 end
			end
		end
		ceder(et)
	end
	return R
end

function C.Campagne(L, Gen, diff, nb)
	local Pf = Gen.PROFILS[diff]
	local R = { cartes = 0, sansCarte = 0, solInvalide = 0, temoinHorsBudget = 0, temoinFaux = 0, budgetFaux = 0, horsBande = 0,
		codeFaux = 0, publiqueFuite = 0, rejouees = 0, nonDeterministe = 0, temps = {}, liste = {} }
	local et = { t = os.clock() }
	for graine = 1, nb do
		local t0 = os.clock()
		local carte, g, sol, tem = Gen.Generer(diff, graine)
		table.insert(R.temps, os.clock() - t0)
		if not carte then R.sansCarte += 1 else
			R.cartes += 1
			local m = carte.meta
			local E = L.Evaluer(g, sol)
			if not E.valide or E.cout ~= carte.minimum then R.solInvalide += 1 end
			local ET = L.Evaluer(g, tem)
			if not ET.valide then if ET.cout > carte.budget then R.temoinHorsBudget += 1 else R.temoinFaux += 1 end end
			if carte.budget < carte.minimum + 1 then R.budgetFaux += 1 end
			if m.indice < Pf.indice[1] or m.indice > Pf.indice[2] then R.horsBande += 1 end
			local d2, g2 = Gen.LireCode(carte.code)
			if d2 ~= diff or g2 ~= graine then R.codeFaux += 1 end
			local pub = H:JSONEncode(Gen.Publique(carte))
			if string.find(pub, "minimum") or string.find(pub, "meta") or string.find(pub, "solution") then R.publiqueFuite += 1 end
			if graine <= 100 then
				R.rejouees += 1
				local c2, gg, s2 = Gen.Generer(diff, graine)
				if not c2 or L.Signature(c2) ~= L.Signature(carte) or c2.minimum ~= carte.minimum or c2.budget ~= carte.budget
					or H:JSONEncode(L.Encoder(gg, s2)) ~= H:JSONEncode(L.Encoder(g, sol)) then R.nonDeterministe += 1 end
			end
			table.insert(R.liste, { graine, carte.minimum, carte.budget, m.nbValides, m.nbOpt, m.noeudsMin, m.unites, m.liens, m.essais, m.coutTemoin - carte.minimum, m.indice, m.noeudsEnum })
		end
		ceder(et)
	end
	return R
end

function C.Miroir(L, S, Gen, diff, nb)
	local R = { comparaisons = 0, ecarts = 0 }
	local et = { t = os.clock() }
	for graine = 1, nb do
		local carte = Gen.Generer(diff, graine)
		if carte then
			for _, sym in ipairs({ "miroir", "transpose" }) do
				local n = carte.n
				local c2 = { n = n, cases = {}, pertes = carte.pertes, budget = carte.budget }
				for i = 1, n * n do
					local e = carte.cases[i]
					if e then
						local x, y = L.XY(n, i)
						c2.cases[(sym == "miroir") and L.Index(n, n + 1 - x, y) or L.Index(n, y, x)] = table.clone(e)
					end
				end
				local r = S.Resoudre(L.Preparer(c2), { plafond = carte.budget, capEnum = 500 })
				R.comparaisons += 1
				if r.min ~= carte.minimum or r.nbValides ~= carte.meta.nbValides or r.nbOpt ~= carte.meta.nbOpt then R.ecarts += 1 end
			end
		end
		ceder(et)
	end
	return R
end

function C.Rejouer(L, Gen, code)
	local diff, graine = Gen.LireCode(code)
	if not diff then return nil, "code illisible" end
	local carte, g, sol = Gen.Generer(diff, graine)
	if not carte then return nil, "aucune carte pour cette graine" end
	return carte, L.Texte(carte), L.Encoder(g, sol)
end

return C
