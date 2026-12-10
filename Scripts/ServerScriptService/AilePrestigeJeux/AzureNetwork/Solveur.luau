--!optimize 2
--!native
-- Solveur (SERVEUR uniquement) d'Azure Network. Etape 2 du plan (09/12/2026).
-- Recherche exacte avec elagage : minimum de materiel, enumeration des reseaux valides dans le budget,
-- nombre de solutions optimales, mesure de complexite. Jamais envoye au client.
-- Il s'appuie sur une propriete prouvee et testee de AzureNetworkLogique : un reseau est valide si et seulement si
-- les contraintes LOCALES sont exactes quand chaque conduit est plein (phares = demande, relais entree = sortie,
-- generateurs <= production, noeuds instables <= debit) et s'il n'y a aucune boucle.
-- Limites DETERMINISTES (nombre de noeuds explores, jamais une duree) : meme carte = meme resultat.
-- Etape 3 (10/12/2026) : recherche "a distance limitee" d'un reseau de reference (quota de modifications du mode Hyper,
-- meme decompte que AzureNetworkLogique.Difference), collecte des solutions, statistiques d'usage des pertes.
local Solveur = {}
local INF = math.huge
-- Etape 4 (10/12/2026) : point de cession cooperative. Le module de jeu y installe une fonction qui ne cede la main
-- (task.wait) QUE dans ses propres taches de fond (generation, verification de secours) : jamais pendant une action
-- ordinaire d'un joueur. Sans fonction installee (tests, Studio), rien ne change.
Solveur.Ceder = nil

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
local function chercher(S, mode, plafond, limite, capEnum, opts)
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
	-- distance au reseau de reference (mode Hyper) : chaque etat d'un lien coute 0, 1 ou 2 modifications
	opts = opts or {}
	local quotaMax = opts.quota or INF
	local distL, ordreL = nil, nil
	if opts.reference then
		distL, ordreL = {}, {}
		local ref = opts.reference
		for id = 1, nL do
			local s = ref[id]
			local dl, ol = {}, {}
			for si, st in ipairs(doms[id]) do
				local dv
				if st.j == 0 then dv = s and 1 or 0
				elseif not s then dv = 1
				else dv = ((st.j ~= s.j) and 1 or 0) + ((st.de ~= s.de) and 1 or 0) end
				dl[si] = dv
				table.insert(ol, si)
			end
			table.sort(ol, function(x, y) if dl[x] ~= dl[y] then return dl[x] < dl[y] end return x < y end)
			distL[id], ordreL[id] = dl, ol
		end
	end
	local dist = 0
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

	local R = { min = INF, solution = nil, noeuds = 0, complet = true, nbValides = 0, nbOpt = 0, hist = {}, solutions = {}, meta = {} }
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
		if Solveur.Ceder and R.noeuds % 2048 == 0 then Solveur.Ceder() end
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
				local perte = false
				for id2 = 1, nL do local st2 = choix[id2]; if st2 and st2.j > 0 and liens[id2].perte > 0 then perte = true; break end end
				table.insert(R.meta, { cout, perte })
				if opts.collecter and #R.solutions < opts.collecter then table.insert(R.solutions, { cout = cout, r = enregistrer(), perte = perte }) end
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
		for k2 = 1, #d do
			local si = ordreL and ordreL[id][k2] or k2
			local st = d[si]
			local dd = distL and distL[id][si] or 0
			if dist + dd > quotaMax then
				-- etat trop eloigne du reseau de reference : hors quota
			elseif st.j == 0 then
				choix[id] = st; dist += dd
				if faisable(l.a) and faisable(l.b) then dfs(k + 1) end
				choix[id] = nil; dist -= dd
			elseif bloque[id] == 0 then
				choix[id] = st; dist += dd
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
				choix[id] = nil; dist -= dd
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
	local Rm = chercher(S, "min", g.carte.budget, limite, 0, options)
	local res = { min = Rm.min, solution = Rm.solution, complet = Rm.complet, noeudsMin = Rm.noeuds }
	if Rm.min == INF or not Rm.complet then return res end
	if options.plafond then
		local Re = chercher(S, "enum", options.plafond, limite, options.capEnum or 500, options)
		res.nbValides, res.nbOpt, res.hist, res.noeudsEnum, res.enumComplet = Re.nbValides, Re.nbOpt, Re.hist, Re.noeuds, Re.complet
		res.solutions = Re.solutions
		-- usage des pertes : combien de reseaux (valides / optimaux) s'en passent ?
		local sp, vsp = 0, 0
		for _, m in ipairs(Re.meta) do if not m[2] then vsp += 1; if m[1] == Re.min then sp += 1 end end end
		res.nbOptSansPerte, res.nbValidesSansPerte = sp, vsp
	end
	return res
end

-- Enumerer(g, opts) : reseaux valides de cout <= opts.plafond, et a au plus opts.quota modifications de opts.reference.
-- opts : plafond, reference, quota, capEnum (defaut 500), collecter (nombre de reseaux a garder), limite (noeuds)
function Solveur.Enumerer(g, opts)
	local S = preparer(g)
	return chercher(S, "enum", opts.plafond or INF, opts.limite or 400000, opts.capEnum or 500, opts)
end
-- Existe(g, opts) : un reseau valide existe-t-il (memes options) ? -> bool, reseau, certain (false si limite atteinte)
function Solveur.Existe(g, opts)
	local S = preparer(g)
	local R = chercher(S, "enum", opts.plafond or INF, opts.limite or 400000, 1, opts)
	local certain = (R.nbValides > 0) or R.complet
	return R.nbValides > 0, R.solution, certain, R.noeuds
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
