--!optimize 2
--!native
-- Solveur (SERVEUR uniquement) d'Azure Network. Etape 2 du plan (09/12/2026).
-- Recherche exacte avec elagage : minimum de materiel, enumeration des reseaux valides dans le budget,
-- nombre de solutions optimales, mesure de complexite. Jamais envoye au client.
-- Il s'appuie sur une propriete prouvee et testee de AzureNetworkLogique : un reseau est valide si et seulement si
-- les contraintes LOCALES sont exactes quand chaque conduit est plein (phares = demande, relais entree = sortie,
-- generateurs <= production, noeuds instables <= debit) et s'il n'y a aucune boucle.
-- Limites DETERMINISTES (nombre de noeuds explores, jamais une duree) : meme carte = meme resultat.
local Solveur = {}
local INF = math.huge

-- Prepare les structures de recherche pour un graphe (L.Preparer)
local function preparer(g)
	local ce, liens = g.carte.cases, g.liens
	local S = { g = g, nL = #liens, doms = {}, pin = {}, pout = {}, uc = {}, ordre = {} }
	for id, l in ipairs(liens) do
		local d = { { j = 0, cout = 0 } }
		local sources = l.fixe and { l.fixe } or { l.a, l.b }
		for j = 1, 2 do
			for _, s in ipairs(sources) do
				table.insert(d, { j = j, de = s, vers = (s == l.a) and l.b or l.a, arr = math.max(0, j - l.perte), cout = l.L * j })
			end
		end
		S.doms[id] = d
		-- potentiel maximal d'arrivee / d'envoi de ce lien pour chacune de ses extremites
		local pin, pout = { [l.a] = 0, [l.b] = 0 }, { [l.a] = 0, [l.b] = 0 }
		for _, st in ipairs(d) do
			if st.j > 0 then
				pin[st.vers] = math.max(pin[st.vers], st.arr)
				pout[st.de] = math.max(pout[st.de], st.j)
			end
		end
		S.pin[id], S.pout[id] = pin, pout
		S.uc[id] = (l.perte > 0) and (2 * l.L) or l.L -- cout minimal par unite livree
	end
	-- ordre statique : phares d'abord (les plus contraints), puis noeuds instables, relais, generateurs
	local rang = { P = 1, U = 2, R = 3, G = 4 }
	local nb = {}
	for _, i in ipairs(g.noeuds) do
		local c = 0
		for d = 1, 4 do if g.parNoeud[i][d] then c += 1 end end
		nb[i] = c
	end
	local nds = table.clone(g.noeuds)
	table.sort(nds, function(a, b)
		local ra, rb = rang[ce[a].t], rang[ce[b].t]
		if ra ~= rb then return ra < rb end
		if nb[a] ~= nb[b] then return nb[a] < nb[b] end
		return a < b
	end)
	local vu = {}
	for _, i in ipairs(nds) do
		for d = 1, 4 do
			local id = g.parNoeud[i][d]
			if id and not vu[id] then vu[id] = true; table.insert(S.ordre, id) end
		end
	end
	return S
end

-- Recherche. mode "min" : cherche le minimum (elague a cout >= meilleur).
-- mode "enum" : enumere les reseaux valides de cout <= plafond (elague a cout > plafond), jusqu'a capEnum.
local function chercher(S, mode, plafond, limite, capEnum)
	local g = S.g
	local ce, liens = g.carte.cases, g.liens
	local nL, ordre, doms, pinL, poutL, uc = S.nL, S.ordre, S.doms, S.pin, S.pout, S.uc
	local conflits = g.conflits
	local inN, outN, potIn, potOut, used, ports, cap, typ = {}, {}, {}, {}, {}, {}, {}, {}
	local phares, relais = {}, {}
	for _, i in ipairs(g.noeuds) do
		local e = ce[i]
		inN[i], outN[i], potIn[i], potOut[i], used[i] = 0, 0, 0, 0, 0
		typ[i] = e.t
		ports[i] = (e.t == "R" or e.t == "U") and (e.k or 4) or 4
		cap[i] = (e.t == "P" and e.d) or (e.t == "G" and e.p) or (e.t == "U" and e.max) or 0
		if e.t == "P" then table.insert(phares, i) elseif e.t == "R" or e.t == "U" then table.insert(relais, i) end
	end
	local choix, bloque = {}, {}
	for id = 1, nL do
		bloque[id] = 0
		local l = liens[id]
		potIn[l.a] += pinL[id][l.a]; potIn[l.b] += pinL[id][l.b]
		potOut[l.a] += poutL[id][l.a]; potOut[l.b] += poutL[id][l.b]
	end
	local function retirerPot(id)
		local l = liens[id]
		potIn[l.a] -= pinL[id][l.a]; potIn[l.b] -= pinL[id][l.b]
		potOut[l.a] -= poutL[id][l.a]; potOut[l.b] -= poutL[id][l.b]
	end
	local function remettrePot(id)
		local l = liens[id]
		potIn[l.a] += pinL[id][l.a]; potIn[l.b] += pinL[id][l.b]
		potOut[l.a] += poutL[id][l.a]; potOut[l.b] += poutL[id][l.b]
	end
	local function faisable(i)
		if used[i] > ports[i] then return false end
		local t = typ[i]
		if t == "P" then return inN[i] <= cap[i] and inN[i] + potIn[i] >= cap[i]
		elseif t == "G" then return outN[i] <= cap[i]
		else
			if inN[i] > outN[i] + potOut[i] or outN[i] > inN[i] + potIn[i] then return false end
			if t == "U" and inN[i] > cap[i] then return false end
			return true
		end
	end
	-- minorant du cout restant : chaque unite manquante d'un phare (ou d'un relais en deficit) arrive par un lien encore libre
	local function borne()
		local lb = 0
		for _, i in ipairs(phares) do
			local besoin = cap[i] - inN[i]
			if besoin > 0 then
				local m = INF
				for d = 1, 4 do
					local id = g.parNoeud[i][d]
					if id and choix[id] == nil and bloque[id] == 0 and uc[id] < m then m = uc[id] end
				end
				if m == INF then return INF end
				lb += besoin * m
			end
		end
		for _, i in ipairs(relais) do
			local besoin = outN[i] - inN[i]
			if besoin > 0 then
				local m = INF
				for d = 1, 4 do
					local id = g.parNoeud[i][d]
					if id and choix[id] == nil and bloque[id] == 0 and pinL[id][i] > 0 and uc[id] < m then m = uc[id] end
				end
				if m == INF then return INF end
				lb += besoin * m
			end
		end
		return lb
	end
	local function acyclique()
		-- seuls les liens relais-relais a sens libre peuvent former une boucle
		local etat = {}
		local function visite(i)
			etat[i] = 1
			for d = 1, 4 do
				local id = g.parNoeud[i][d]
				local st = id and choix[id]
				if st and st.j > 0 and st.de == i then
					local b = st.vers
					if etat[b] == 1 then return false end
					if etat[b] == nil and not visite(b) then return false end
				end
			end
			etat[i] = 2
			return true
		end
		for _, i in ipairs(relais) do if etat[i] == nil and not visite(i) then return false end end
		return true
	end

	local R = { min = INF, solution = nil, noeuds = 0, complet = true, nbValides = 0, nbOpt = 0, hist = {} }
	local meilleur = (mode == "min") and (plafond and plafond + 1 or INF) or plafond
	local cout = 0
	local function enregistrer()
		local r = {}
		for id = 1, nL do local st = choix[id]; if st and st.j > 0 then r[id] = { j = st.j, de = st.de } end end
		return r
	end
	local arret = false
	local function dfs(k)
		R.noeuds += 1
		if R.noeuds > limite then R.complet = false; arret = true; return end
		local lb = borne()
		if mode == "min" then
			if cout + lb >= meilleur then return end
		else
			if cout + lb > meilleur then return end
		end
		if k > nL then
			for _, i in ipairs(g.noeuds) do
				local t = typ[i]
				if t == "P" and inN[i] ~= cap[i] then return end
				if (t == "R" or t == "U") and inN[i] ~= outN[i] then return end
			end
			if not acyclique() then return end
			if mode == "min" then
				meilleur = cout; R.min = cout; R.solution = enregistrer()
			else
				R.nbValides += 1
				R.hist[cout] = (R.hist[cout] or 0) + 1
				if cout < R.min then R.min = cout; R.nbOpt = 0; R.solution = enregistrer() end
				if cout == R.min then R.nbOpt += 1 end
				if R.nbValides >= capEnum then R.complet = false; arret = true end
			end
			return
		end
		local id = ordre[k]
		local l = liens[id]
		local d = doms[id]
		local dejaRetire = bloque[id] > 0 -- un lien bloque par un croisement a deja perdu son potentiel
		if not dejaRetire then retirerPot(id) end
		for si = 1, #d do
			local st = d[si]
			if st.j == 0 then
				choix[id] = st
				if faisable(l.a) and faisable(l.b) then dfs(k + 1) end
				choix[id] = nil
			elseif bloque[id] == 0 then
				choix[id] = st
				inN[st.vers] += st.arr; outN[st.de] += st.j
				used[l.a] += 1; used[l.b] += 1
				cout += st.cout
				local touches = nil
				for _, c in ipairs(conflits[id]) do
					bloque[c] += 1
					if bloque[c] == 1 and choix[c] == nil then
						retirerPot(c)
						touches = touches or {}
						table.insert(touches, c)
					end
				end
				local ok = faisable(l.a) and faisable(l.b)
				if ok and touches then
					for _, c in ipairs(touches) do
						local lc = liens[c]
						if not (faisable(lc.a) and faisable(lc.b)) then ok = false; break end
					end
				end
				if ok then dfs(k + 1) end
				for _, c in ipairs(conflits[id]) do
					bloque[c] -= 1
					if bloque[c] == 0 and choix[c] == nil then remettrePot(c) end
				end
				cout -= st.cout
				used[l.a] -= 1; used[l.b] -= 1
				inN[st.vers] -= st.arr; outN[st.de] -= st.j
				choix[id] = nil
			end
			if arret then break end
		end
		if not dejaRetire then remettrePot(id) end
	end
	-- controle initial (phare sans aucun lien, etc.)
	for _, i in ipairs(g.noeuds) do if not faisable(i) then return R end end
	dfs(1)
	if mode == "enum" and R.min == INF then R.nbOpt = 0 end
	return R
end

-- Resoudre(g, options) -> { min, solution, complet, noeudsMin, nbValides, nbOpt, hist, noeudsEnum, enumComplet }
-- options : limite (noeuds, defaut 400 000), plafond (budget pour l'enumeration), capEnum (defaut 500)
function Solveur.Resoudre(g, options)
	options = options or {}
	local S = preparer(g)
	local limite = options.limite or 400000
	local Rm = chercher(S, "min", g.carte.budget, limite, 0)
	local res = { min = Rm.min, solution = Rm.solution, complet = Rm.complet, noeudsMin = Rm.noeuds }
	if Rm.min == INF or not Rm.complet then return res end
	if options.plafond then
		local Re = chercher(S, "enum", options.plafond, limite, options.capEnum or 500)
		res.nbValides, res.nbOpt, res.hist, res.noeudsEnum, res.enumComplet = Re.nbValides, Re.nbOpt, Re.hist, Re.noeuds, Re.complet
	end
	return res
end

-- Verification independante (tests) : toutes les affectations, sans elagage de cout, validees par L.Evaluer.
-- Reserve aux petites cartes (5^liens combinaisons).
function Solveur.ForceBrute(L, g, maxCombi)
	local S = preparer(g)
	local nL = S.nL
	local total = 1
	for id = 1, nL do total *= #S.doms[id] end
	if total > (maxCombi or 200000) then return nil, total end
	local idx = {}
	for id = 1, nL do idx[id] = 1 end
	local best, nbOpt, nbVal = INF, 0, 0
	for _ = 1, total do
		local r = {}
		for id = 1, nL do local st = S.doms[id][idx[id]]; if st.j > 0 then r[id] = { j = st.j, de = st.de } end end
		local E = L.Evaluer(g, r)
		if E.valide then
			nbVal += 1
			if E.cout < best then best = E.cout; nbOpt = 1 elseif E.cout == best then nbOpt += 1 end
		end
		for id = 1, nL do
			idx[id] += 1
			if idx[id] <= #S.doms[id] then break end
			idx[id] = 1
		end
	end
	return { min = best, nbOpt = nbOpt, nbValides = nbVal }, total
end

return Solveur
