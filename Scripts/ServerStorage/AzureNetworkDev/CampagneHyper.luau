-- CampagneHyper (Studio uniquement, jamais charge par le jeu) : campagne reproductible du mode Hyper (etape 3, 10/12/2026).
-- C.Lancer(L, S, Gen, A, P, T, debut, fin, etat) remplit etat (a lancer dans un task.spawn ; cede la main regulierement).
local H = game:GetService("HttpService")
local C = {}

-- Controle INDEPENDANT de la viabilite : enumeration SANS la recherche a distance du solveur, puis filtre par
-- AzureNetworkLogique.Difference. Renvoie ok, certain.
local function viableIndependant(L, S, A, def, k, r, cache)
	local ph = def.phases
	if k >= #ph then return true, true end
	local suivant = ph[k + 1]
	local ref = A.Transposer(ph[k].g, r, suivant.g)
	cache[k + 1] = cache[k + 1] or S.Enumerer(suivant.g, { plafond = suivant.budget, capEnum = 4000, collecter = 4000 })
	local E = cache[k + 1]
	local certain = E.complet
	for _, s in ipairs(E.solutions) do
		if L.Difference(suivant.g, ref, s.r) <= def.quota then
			local ok, c2 = viableIndependant(L, S, A, def, k + 1, s.r, cache)
			if ok then return true, true end
			if not c2 then certain = false end
		end
	end
	return false, certain
end
C.ViableIndependant = viableIndependant

function C.Lancer(L, S, Gen, A, P, T, debut, fin, st)
	st.cartes, st.sansCarte, st.erreurs = 0, 0, {}
	st.temps, st.tViable1, st.tViable2 = {}, {}, {}
	st.planInvalide, st.planHorsQuota, st.planNonOptimal = 0, 0, 0
	st.rejeuVictoire, st.rejeuEtoiles5, st.rejeuEcart0 = 0, 0, 0
	st.piegeTeste, st.piegeRefuse, st.piegeMalRefuse = 0, 0, 0
	st.viablesTestes, st.indepCompares, st.indepEcarts, st.indepIncertains = 0, 0, 0, 0
	st.incertains, st.nonDeterministe, st.rejouees = 0, 0, 0
	st.types, st.perte, st.liste = {}, 0, {}
	st.modifsPlan = {}
	local tw = os.clock()
	local function ceder() if os.clock() - tw > 0.2 then task.wait(); tw = os.clock() end end
	for graine = debut, fin do
		st.enCours = graine
		local t0 = os.clock()
		local okG, def = pcall(A.Generer, graine)
		local dt = os.clock() - t0
		table.insert(st.temps, dt)
		if not okG then table.insert(st.erreurs, graine .. " : " .. tostring(def)); def = nil end
		if not def then st.sansCarte += 1 else
			st.cartes += 1
			local ph = def.phases
			if def.meta.modePerte then st.perte += 1 end
			for _, av in ipairs(def.avaries) do st.types[av.type] = (st.types[av.type] or 0) + 1 end
			-- 1. le plan est valide, optimal et dans les quotas
			local mods = {}
			for k = 1, 3 do
				local E = L.Evaluer(ph[k].g, def.plan[k])
				if not E.valide then st.planInvalide += 1 end
				if E.cout ~= ph[k].minimum then st.planNonOptimal += 1 end
				if k > 1 then
					local m = L.Difference(ph[k].g, (A.Transposer(ph[k - 1].g, def.plan[k - 1], ph[k].g)), def.plan[k])
					if m > def.quota then st.planHorsQuota += 1 end
					table.insert(mods, m)
				end
			end
			table.insert(st.modifsPlan, mods)
			-- 2. rejeu du plan par de vraies intentions dans une partie serveur
			local p = P.Nouvelle(def, 0)
			local tt = 0
			local okR = true
			for k = 1, 3 do
				for _, it in ipairs(T.Intentions(ph[k].g, p.reseau, def.plan[k])) do
					tt += 1
					if not P.Action(p, it, tt) then okR = false end
				end
				tt += 10
				local ok = P.Action(p, { action = "activer" }, tt)
				if not ok then okR = false; break end
			end
			local R = P.Resultat(p)
			if okR and R.reussi then st.rejeuVictoire += 1 end
			if R.ecartTotal == 0 and R.reussi then st.rejeuEcart0 += 1 end
			if table.concat(R.etoiles, ",") == "1,2,3,4,5" then st.rejeuEtoiles5 += 1 end
			ceder()
			-- 3. reseaux valides de phase 1 : temps de viabilite, pieges refuses, controle independant
			local E1 = S.Enumerer(ph[1].g, { plafond = ph[1].budget, capEnum = 500, collecter = 40 })
			local cache = {}
			for i, s in ipairs(E1.solutions) do
				local tv = os.clock()
				local ok, phEchec, certain = A.Viable(def, 1, s.r)
				table.insert(st.tViable1, os.clock() - tv)
				st.viablesTestes += 1
				if not certain then st.incertains += 1 end
				if i <= 12 then
					local okI, certI = viableIndependant(L, S, A, def, 1, s.r, cache)
					if certI then
						st.indepCompares += 1
						if okI ~= ok then st.indepEcarts += 1; table.insert(st.erreurs, def.code .. " ecart viabilite reseau " .. i) end
					else st.indepIncertains += 1 end
				end
				if not ok and st.piegeTeste < 400 then
					-- un joueur qui construit ce reseau puis active doit etre refuse
					st.piegeTeste += 1
					local pp = P.Nouvelle(def, 0)
					for _, it in ipairs(T.Intentions(ph[1].g, {}, s.r)) do P.Action(pp, it, 1) end
					local okA, code, info = P.Action(pp, { action = "activer" }, 2)
					if not okA and code == "non_viable" and info == phEchec then st.piegeRefuse += 1 else st.piegeMalRefuse += 1 end
				end
				ceder()
			end
			-- 4. viabilite en phase 2 : reseaux valides proches du debut de phase 2 du plan
			local S2 = A.Transposer(ph[1].g, def.plan[1], ph[2].g)
			local E2 = S.Enumerer(ph[2].g, { plafond = ph[2].budget, reference = S2, quota = def.quota, capEnum = 200, collecter = 15 })
			for _, s in ipairs(E2.solutions) do
				local tv = os.clock()
				local _, _, certain = A.Viable(def, 2, s.r)
				table.insert(st.tViable2, os.clock() - tv)
				if not certain then st.incertains += 1 end
			end
			-- 5. determinisme (30 premieres graines)
			if graine - debut < 30 then
				st.rejouees += 1
				local d2 = A.Generer(graine)
				local same = d2 and d2.code == def.code and L.Signature(d2.phases[3].carte) == L.Signature(ph[3].carte)
					and H:JSONEncode(L.Encoder(ph[3].g, d2.plan[3])) == H:JSONEncode(L.Encoder(ph[3].g, def.plan[3]))
				if not same then st.nonDeterministe += 1 end
			end
			table.insert(st.liste, { graine, ph[1].minimum, ph[2].minimum, ph[3].minimum, ph[1].budget, ph[2].budget, ph[3].budget,
				def.avaries[1].type, def.avaries[2].type, mods[1], mods[2], def.pieges.valides, def.pieges.nonViables, def.pieges.optimaux,
				def.pieges.optSansPlan, def.meta.modePerte and 1 or 0, def.meta.indice, math.floor(dt * 1000 + 0.5) })
		end
		ceder()
	end
	st.fini = true
end

return C
