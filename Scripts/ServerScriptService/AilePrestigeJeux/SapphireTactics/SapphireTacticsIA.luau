-- SapphireTacticsIA : intelligence artificielle de Sapphire Tactics (serveur uniquement).
-- Elle joue avec EXACTEMENT les memes regles, unites et informations que le joueur (tout est visible des deux camps) :
-- aucune triche, aucun deplacement ni statistique supplementaire. Seule la qualite des decisions change :
--   Normal : decisions simples unite par unite, evaluation bruitee et erreurs occasionnelles
--   Avance : choisit a chaque etape la meilleure unite a activer, exploite le terrain, protege ses blesses (menace partielle)
--   Expert : anticipe la riposte (carte des menaces), coordonne ses unites, peut frapper puis se replier
--   Hyper  : recherche en faisceau sur l'ordre et les combinaisons d'actions, objectifs a long terme
-- Le calcul est borne (budget de temps) et etale (pause) pour ne jamais bloquer le serveur.
return function(R, C)
	local IA = {}
	local POIDS = { gardien = 1.0, lancier = 1.1, mage = 1.25, eclaireur = 1.05 }
	local IDEAL = { gardien = 1, lancier = 1.5, mage = 2.5, eclaireur = 1 }
	local manh = R.Manhattan

	local function triCles(t)
		local l = {}
		for k in pairs(t) do l[#l + 1] = k end
		table.sort(l)
		return l
	end

	-- degats que le camp adverse de 'camp' peut infliger a chaque unite de 'camp' au prochain tour (deplacement + attaque)
	local function menaces(st, camp)
		local danger, tueurs = {}, {}
		local occ = R.Occupation(st)
		for _, e in ipairs(R.Vivantes(st, R.Autre(camp))) do
			local best = {}
			for k in pairs((R.Deplacements(st, e.id, occ))) do
				local x, y = k % 16, k // 16
				for _, c in ipairs(R.Cibles(st, e.id, x, y)) do
					if c.degats > (best[c.id] or 0) then best[c.id] = c.degats end
				end
			end
			-- capacite de zone / charge disponible au prochain tour : +30 % de menace sur les cibles deja atteintes
			if (e.rech or 0) <= 1 and (e.type == "mage" or e.type == "lancier") then
				for id, d in pairs(best) do best[id] = math.floor(d * 1.3) end
			end
			for id, d in pairs(best) do danger[id] = (danger[id] or 0) + d; tueurs[id] = (tueurs[id] or 0) + 1 end
		end
		return danger, tueurs
	end
	IA.Menaces = menaces

	local function distMin(st, camp, x, y)
		local m = 99
		for _, u in ipairs(R.Vivantes(st, camp)) do local d = manh(u.x, u.y, x, y); if d < m then m = d end end
		return m
	end

	local function objectifs(st, P, p)
		local O = R.Autre(P)
		local s = 0
		local lt = (p.niveau >= 4) and 1.3 or 1
		if st.objectif == "cristal" then
			local cE, cM = st.cristaux[O], st.cristaux[P]
			local dP, dO = distMin(st, P, cE.x, cE.y), distMin(st, O, cM.x, cM.y)
			s += (-5 * dP + 4 * dO) * lt
			local oE, oM = R.UniteEn(st, cE.x, cE.y), R.UniteEn(st, cM.x, cM.y)
			if oE and oE.camp == P then s += 70 end
			if oM and oM.camp == O then s -= 110 end
			if oM and oM.camp == P then s += 8 end
		elseif st.objectif == "zones" then
			s += (st.points[P] - st.points[O]) * 40
			for _, z in ipairs(st.zones) do
				local o = R.UniteEn(st, z.x, z.y)
				if o then s += (o.camp == P and 1 or -1) * ((o.type == "eclaireur") and 32 or 20) * lt end
				s -= 1.6 * distMin(st, P, z.x, z.y)
			end
		elseif st.objectif == "defense" then
			local restant = math.max(1, st.limite - st.tour + 1)
			local urgence = 1 + 3 / restant
			local att = "I"
			local dm, sur = 99, 0
			for _, u in ipairs(R.Vivantes(st, att)) do
				for _, z in ipairs(st.defense) do
					local d = manh(u.x, u.y, z.x, z.y)
					if d < dm then dm = d end
					if d == 0 then sur += 1 end
				end
			end
			local v = (-6 * dm + 30 * sur + 75 * st.points.I) * urgence * lt
			s += (P == att) and v or -v
			if P ~= att then
				-- le defenseur bloque l'acces : ses unites sur l'autel valent davantage
				for _, u in ipairs(R.Vivantes(st, P)) do
					for _, z in ipairs(st.defense) do if u.x == z.x and u.y == z.y then s += 14 end end
				end
			end
		elseif st.objectif == "priorite" and st.chef then
			local ch = st.unites[st.chef]
			if ch.vivant then
				local d = distMin(st, "J", ch.x, ch.y)
				s += ((P == "I") and 3 or -3) * math.min(d, 6) * lt
			end
		end
		return s
	end

	function IA.Evaluer(st, P, p)
		if st.fini then
			if st.gagnant == P then return 1e6 - st.tour * 10 end
			if st.gagnant == "egal" then return -2000 end
			return -1e6
		end
		local O = R.Autre(P)
		local s = 0
		local ennemisDe = { J = R.Vivantes(st, "I"), I = R.Vivantes(st, "J") }
		for _, id in ipairs(st.ordre) do
			local u = st.unites[id]
			if u.vivant then
				local v = (40 + 60 * u.pv / u.pvMax) * POIDS[u.type]
				if u.chef then v *= 2.5 end
				local t = R.TerrainInfo(st, u.x, u.y)
				if t.protection then v += 6 end
				if t.couvert then v += 3 end
				if t.bonusAtq and (u.type == "mage" or u.type == "lancier") then v += 5 end
				if t.energie and (u.rech or 0) > 0 then v += 4 end
				v += (u.bouclier or 0) * 0.3
				-- engagement : chaque unite cherche sa distance de combat ideale
				local m = 99
				for _, e in ipairs(ennemisDe[u.camp]) do local d = manh(u.x, u.y, e.x, e.y); if d < m then m = d end end
				if m < 99 and not u.chef then v -= math.abs(m - IDEAL[u.type]) * 1.3 end
				s += (u.camp == P) and v or -v
			end
		end
		s += objectifs(st, P, p)
		if (p.menace or 0) > 0 then
			local dg, nb = menaces(st, P)
			for id, d in pairs(dg) do
				local u = st.unites[id]
				local perte = math.min(d, u.pv) / u.pvMax * 60 * POIDS[u.type]
				if d >= u.pv then perte += 40 * POIDS[u.type] end
				if u.chef then perte *= 2.5 end
				s -= p.menace * perte * 0.55
			end
		end
		return s
	end

	-- plans d'une unite : sequence d'actions (deplacement, action, ou action puis deplacement)
	local function plans(st, id, p)
		local u = st.unites[id]
		local l = {}
		local function actionsIci(s2)
			local a = {}
			local uu = s2.unites[id]
			if uu.agi or not uu.vivant then return a end
			for _, c in ipairs(R.Cibles(s2, id)) do a[#a + 1] = { k = "attaquer", u = id, x = c.x, y = c.y } end
			if (uu.rech or 0) == 0 then
				for _, c in ipairs(R.CiblesCapacite(s2, id)) do
					if u.type ~= "eclaireur" or p.niveau >= 2 or #a == 0 then a[#a + 1] = { k = "capacite", u = id, x = c.x, y = c.y } end
				end
			end
			return a
		end
		local dests = {}
		if not u.bouge then
			for _, k in ipairs(triCles((R.Deplacements(st, id)))) do dests[#dests + 1] = k end
		else
			dests[1] = R.Cle(u.x, u.y)
		end
		for _, k in ipairs(dests) do
			local x, y = k % 16, k // 16
			local seq = {}
			if x ~= u.x or y ~= u.y then seq[1] = { k = "deplacer", u = id, x = x, y = y } end
			l[#l + 1] = seq
			local s2 = st
			if #seq > 0 then s2 = R.Copie(st); R.Appliquer(s2, seq[1]) end
			for _, a in ipairs(actionsIci(s2)) do
				local n = table.clone(seq); n[#n + 1] = a
				l[#l + 1] = n
			end
		end
		-- frapper d'abord, puis se replacer (Expert et Hyper)
		if p.agirPuisBouger and not u.bouge and not u.agi then
			for _, a in ipairs(actionsIci(st)) do
				if a.k ~= "capacite" or u.type ~= "eclaireur" then
					local s2 = R.Copie(st)
					if R.Appliquer(s2, a) and s2.unites[id].vivant and not s2.fini then
						for _, k in ipairs(triCles((R.Deplacements(s2, id)))) do
							local x, y = k % 16, k // 16
							if x ~= s2.unites[id].x or y ~= s2.unites[id].y then l[#l + 1] = { a, { k = "deplacer", u = id, x = x, y = y } } end
						end
					end
				end
			end
		end
		return l
	end
	IA.Plans = plans

	local function appliquerPlan(st, plan)
		local s2 = R.Copie(st)
		for _, a in ipairs(plan) do
			if not R.Appliquer(s2, a) then return nil end
			if s2.fini then break end
		end
		return s2
	end

	-- calcule le tour complet du camp actif ; renvoie la liste ordonnee des actions
	-- p : parametres de la difficulte (C.DIFFICULTES[i].ia) ; opt : { rnd = Random, pause = fonction, budget = s }
	function IA.Jouer(st, p, opt)
		opt = opt or {}
		local rnd = opt.rnd or Random.new(1)
		local P = st.camp
		local t0 = os.clock()
		local budget = opt.budget or C.BUDGET_IA
		local evals = 0
		local function pause()
			evals += 1
			if opt.pause and evals % 30 == 0 then opt.pause() end
		end
		local function note(s2)
			pause()
			local v = IA.Evaluer(s2, P, p)
			if (p.bruit or 0) > 0 then v += rnd:NextNumber(-p.bruit, p.bruit) end
			return v
		end
		local largeur = p.faisceau or 1
		local faisceau = { { st = st, actions = {}, faits = {}, score = 0 } }
		local nbUnites = #R.Vivantes(st, P)
		for etape = 1, nbUnites do
			local candidats = {}
			local horsBudget = os.clock() - t0 > budget
			for _, b in ipairs(faisceau) do
				local unites = {}
				for _, id in ipairs(b.st.ordre) do
					local u = b.st.unites[id]
					if u.vivant and u.camp == P and not b.faits[id] then unites[#unites + 1] = id end
				end
				-- Normal : une seule unite a la fois, dans l'ordre (decisions simples)
				if p.niveau <= 1 then unites = { unites[1] } end
				for _, id in ipairs(unites) do
					if b.st.fini then break end
					local liste = {}
					for _, plan in ipairs(plans(b.st, id, p)) do
						local s2 = appliquerPlan(b.st, plan)
						if s2 then liste[#liste + 1] = { plan = plan, st = s2, score = note(s2) } end
						if horsBudget and #liste >= 8 then break end
					end
					table.sort(liste, function(a, c) return a.score > c.score end)
					local choix = liste
					if p.niveau <= 1 and #liste > 1 and rnd:NextNumber() < (p.erreur or 0) then
						-- erreur strategique occasionnelle : un plan correct mais pas le meilleur
						local k = rnd:NextInteger(2, math.min(5, #liste))
						choix = { liste[k] }
					end
					for i = 1, math.min(#choix, largeur) do
						local c = choix[i]
						local faits = table.clone(b.faits); faits[id] = true
						local acts = table.clone(b.actions)
						for _, a in ipairs(c.plan) do acts[#acts + 1] = a end
						candidats[#candidats + 1] = { st = c.st, actions = acts, faits = faits, score = c.score }
					end
				end
			end
			if #candidats == 0 then break end
			table.sort(candidats, function(a, c) return a.score > c.score end)
			faisceau = {}
			local lim = (os.clock() - t0 > budget) and 1 or largeur
			for i = 1, math.min(lim, #candidats) do faisceau[i] = candidats[i] end
			if faisceau[1].st.fini then break end
		end
		IA.dernier = { evals = evals, duree = os.clock() - t0 }
		return faisceau[1].actions, IA.dernier
	end

	return IA
end
