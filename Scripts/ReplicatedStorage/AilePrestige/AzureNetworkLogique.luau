--!optimize 2
-- AzureNetworkLogique : regles PARTAGEES d'Azure Network (Salon Saphir, Aile Prestige). Etape 1 du plan (09/12/2026).
-- Utilise par le serveur (seul juge) ET par le client (apercu instantane). Fonctions pures et DETERMINISTES :
-- aucun hasard, aucune horloge, aucun parcours dont l'ordre varie (jamais de pairs sur les donnees de jeu).
-- Reference des regles : note Obsidian "Azure Network", sections 3 a 6.
--
-- CARTE  : { n = 5..7, cases = { [index] = element }, pertes = bool, budget = segments (nil = illimite) }
--   element : { t = "G", p = production } | { t = "P", d = demande } | { t = "R", k = ports }
--           | { t = "U", k = ports, max = debit max } | { t = "X" } (echangeur) | { t = "F" } (faille)
--   index = (y - 1) * n + x ; x = colonne (A = 1), y = ligne (1 = nord)
-- GRAPHE : L.Preparer(carte) -> liens candidats, conflits, voisins (derive, jamais transmis)
-- RESEAU : { [idLien] = { j = 1 | 2, de = index du noeud source } }
local L = {}
L.VERSION = 1
L.SEUIL_PERTE = 4      -- un conduit d'au moins 4 cases perd 1 unite (si carte.pertes)
L.JAUGE_MAX = 2

local NOEUD = { G = true, P = true, R = true, U = true }
L.NOEUD = NOEUD
local DX = { 0, 1, 0, -1 }
local DY = { -1, 0, 1, 0 }
L.DIRS = { "N", "E", "S", "O" }     -- ordre de PRIORITE quand l'energie manque

function L.Index(n, x, y) return (y - 1) * n + x end
function L.XY(n, i) return (i - 1) % n + 1, (i - 1) // n + 1 end
function L.Nom(n, i) local x, y = L.XY(n, i) return string.char(64 + x) .. y end
function L.DepuisNom(n, nom)
	if type(nom) ~= "string" or #nom < 2 then return nil end
	local x = string.byte(string.upper(nom), 1) - 64
	local y = tonumber(string.sub(nom, 2))
	if not y or x < 1 or x > n or y < 1 or y > n then return nil end
	return L.Index(n, x, y)
end
function L.Ports(e)
	if not e then return 0 end
	if e.t == "R" or e.t == "U" then return e.k or 4 end
	if e.t == "G" or e.t == "P" then return 4 end
	return 0
end
local function oppose(d) return (d + 1) % 4 + 1 end

-- ================= GRAPHE DES LIENS POSSIBLES =================
-- Un lien relie deux noeuds alignes ; entre eux, seulement des cases vides ou des echangeurs.
-- Il s'arrete au premier element rencontre (jamais "a travers" un noeud). Interdits : G-G et P-P.
function L.Preparer(carte)
	local n, cases = carte.n, carte.cases
	local g = { carte = carte, n = n, noeuds = {}, liens = {}, parNoeud = {}, entre = {}, conflits = {} }
	for i = 1, n * n do
		local e = cases[i]
		if e and NOEUD[e.t] then table.insert(g.noeuds, i); g.parNoeud[i] = {} end
	end
	for _, a in ipairs(g.noeuds) do
		local ax, ay = L.XY(n, a)
		for _, d in ipairs({ 2, 3 }) do -- Est puis Sud : chaque paire une seule fois
			local x, y, inter = ax + DX[d], ay + DY[d], {}
			while x >= 1 and x <= n and y >= 1 and y <= n do
				local i = L.Index(n, x, y)
				local e = cases[i]
				if e == nil or e.t == "X" then
					table.insert(inter, i)
					x += DX[d]; y += DY[d]
				else
					if NOEUD[e.t] then
						local ta, tb = cases[a].t, e.t
						if not ((ta == "G" and tb == "G") or (ta == "P" and tb == "P")) then
							local fixe = nil
							if ta == "G" or tb == "P" then fixe = a elseif tb == "G" or ta == "P" then fixe = i end
							local long = #inter + 1
							local id = #g.liens + 1
							g.liens[id] = { id = id, a = a, b = i, dirA = d, dirB = oppose(d), L = long, h = (d == 2), inter = inter,
								fixe = fixe, perte = (carte.pertes and long >= L.SEUIL_PERTE) and 1 or 0 }
							g.parNoeud[a][d] = id
							g.parNoeud[i][oppose(d)] = id
							g.entre[math.min(a, i) * 10000 + math.max(a, i)] = id
							g.conflits[id] = {}
						end
					end
					break
				end
			end
		end
	end
	-- conflits : un lien horizontal et un lien vertical qui se coupent sur une case VIDE (pas un echangeur)
	local passeH = {}
	for _, l in ipairs(g.liens) do
		if l.h then for _, c in ipairs(l.inter) do if cases[c] == nil then passeH[c] = l.id end end end
	end
	for _, l in ipairs(g.liens) do
		if not l.h then
			for _, c in ipairs(l.inter) do
				local h = cases[c] == nil and passeH[c]
				if h then table.insert(g.conflits[l.id], h); table.insert(g.conflits[h], l.id) end
			end
		end
	end
	for _, l in ipairs(g.liens) do table.sort(g.conflits[l.id]) end
	return g
end

function L.Lien(g, a, b)
	if type(a) == "string" then a = L.DepuisNom(g.n, a) end
	if type(b) == "string" then b = L.DepuisNom(g.n, b) end
	if not a or not b then return nil end
	return g.entre[math.min(a, b) * 10000 + math.max(a, b)]
end
function L.Vers(lien, de) return (de == lien.a) and lien.b or lien.a end
function L.SourcePermise(lien, de) if lien.fixe then return de == lien.fixe end return de == lien.a or de == lien.b end

-- ================= RESEAU : POSE ET MODIFICATIONS =================
local function nbConduits(g, r, i, sauf)
	local c = 0
	for d = 1, 4 do local id = g.parNoeud[i][d]; if id and id ~= sauf and r[id] then c += 1 end end
	return c
end
function L.Cout(g, r)
	local c = 0
	for id = 1, #g.liens do local s = r[id]; if s then c += g.liens[id].L * s.j end end
	return c
end
-- Peut-on donner au lien id l'etat (j, de) ? Renvoie ok, code, detail.
function L.Verifier(g, r, id, j, de)
	local lien = g.liens[id]
	if not lien then return false, "lien_inconnu" end
	if j ~= 1 and j ~= 2 then return false, "jauge" end
	if not L.SourcePermise(lien, de) then return false, "sens" end
	for _, c in ipairs(g.conflits[id]) do if r[c] then return false, "croisement", c end end
	local ce = g.carte.cases
	if nbConduits(g, r, lien.a, id) + 1 > L.Ports(ce[lien.a]) then return false, "ports", lien.a end
	if nbConduits(g, r, lien.b, id) + 1 > L.Ports(ce[lien.b]) then return false, "ports", lien.b end
	local budget = g.carte.budget
	if budget then
		local cout = L.Cout(g, r) - (r[id] and lien.L * r[id].j or 0) + lien.L * j
		if cout > budget then return false, "budget", cout end
	end
	return true
end
-- de : noeud de depart choisi par le joueur (ignore si le sens est impose par un generateur ou un phare)
function L.Poser(g, r, id, j, de)
	local lien = g.liens[id]
	if not lien then return false, "lien_inconnu" end
	if r[id] then return false, "existe" end
	j = j or 1
	de = lien.fixe or de or lien.a
	local ok, code, x = L.Verifier(g, r, id, j, de)
	if not ok then return false, code, x end
	r[id] = { j = j, de = de }
	return true
end
function L.Jauge(g, r, id, j)
	local s = r[id]
	if not s then return false, "absent" end
	if s.j == j then return false, "identique" end
	local ok, code, x = L.Verifier(g, r, id, j, s.de)
	if not ok then return false, code, x end
	s.j = j
	return true
end
function L.Inverser(g, r, id)
	local s, lien = r[id], g.liens[id]
	if not s then return false, "absent" end
	if lien.fixe then return false, "fixe" end
	s.de = L.Vers(lien, s.de)
	return true
end
function L.Retirer(g, r, id)
	if not r[id] then return false, "absent" end
	r[id] = nil
	return true
end
function L.Copier(r)
	local c = {}
	for id, s in r do c[id] = { j = s.j, de = s.de } end -- copie : l'ordre n'a pas d'effet
	return c
end
-- format de transport (liste triee, sure pour les RemoteEvents)
function L.Encoder(g, r)
	local t = {}
	for id = 1, #g.liens do local s = r[id]; if s then table.insert(t, { id, s.j, s.de }) end end
	return t
end
function L.Decoder(g, t)
	local r = {}
	if type(t) ~= "table" then return r end
	for _, v in ipairs(t) do
		if type(v) == "table" and g.liens[v[1]] then r[v[1]] = { j = v[2], de = v[3] } end
	end
	return r
end

-- ================= MODE HYPER : MODIFICATIONS =================
-- Difference entre le reseau de debut de phase (apres l'avarie) et le reseau actuel. Par conduit :
--   ajout = 1 ; suppression = 1 ; changement de jauge = 1 ; inversion du sens = 1 (jauge + sens = 2).
-- Retirer puis reposer un conduit identique = 0 : annuler rend toujours la modification.
function L.Difference(g, r1, r2)
	local total, detail = 0, {}
	for id = 1, #g.liens do
		local a, b = r1[id], r2[id]
		if a and not b then total += 1; table.insert(detail, { id = id, type = "suppression" })
		elseif b and not a then total += 1; table.insert(detail, { id = id, type = "ajout" })
		elseif a and b then
			if a.j ~= b.j then total += 1; table.insert(detail, { id = id, type = "jauge" }) end
			if a.de ~= b.de then total += 1; table.insert(detail, { id = id, type = "inversion" }) end
		end
	end
	return total, detail
end

-- ================= CIRCULATION DE L'ENERGIE =================
-- 1. ordre amont -> aval (tri topologique ; a egalite, plus petit index d'abord), puis les noeuds bloques par une boucle ;
-- 2. disponible = production (generateur) ou somme des arrivees (relais) ; un phare ne renvoie rien ;
-- 3. les conduits sortants sont servis dans l'ordre N, E, S, O : chacun recoit min(jauge, reste) ;
-- 4. arrivee = recu - perte (minimum 0).
-- Un noeud ne distribue JAMAIS plus que ce qu'il a recu (ou produit) : aucune energie n'est creee en route.
-- Une boucle est invalide : sinon des relais "equilibres" pourraient faire circuler une energie venue de nulle part.
function L.Evaluer(g, r)
	local ce = g.carte.cases
	local E = { noeuds = {}, liens = {}, problemes = {}, boucle = false, cout = L.Cout(g, r) }
	local sortants, entrants, degre = {}, {}, {}
	for _, i in ipairs(g.noeuds) do
		sortants[i], entrants[i], degre[i] = {}, {}, 0
		E.noeuds[i] = { entree = 0, sortie = 0, demande = 0 }
	end
	for _, i in ipairs(g.noeuds) do
		for d = 1, 4 do
			local id = g.parNoeud[i][d]
			local s = id and r[id]
			if s then
				if s.de == i then table.insert(sortants[i], id)
				else table.insert(entrants[i], id); degre[i] += 1 end
			end
		end
	end
	local ordre, fait = {}, {}
	while true do
		local pick
		for _, i in ipairs(g.noeuds) do if not fait[i] and degre[i] == 0 then pick = i; break end end
		if not pick then break end
		fait[pick] = true; table.insert(ordre, pick)
		for _, id in ipairs(sortants[pick]) do local b = L.Vers(g.liens[id], pick); degre[b] -= 1 end
	end
	-- noeuds restants : sur une boucle ou en aval d'une boucle. Coeur des boucles = on retire ceux sans sortie vers le reste.
	local reste = {}
	for _, i in ipairs(g.noeuds) do if not fait[i] then reste[i] = true; table.insert(ordre, i); E.boucle = true end end
	if E.boucle then
		local change = true
		while change do
			change = false
			for _, i in ipairs(g.noeuds) do
				if reste[i] then
					local sort = false
					for _, id in ipairs(sortants[i]) do if reste[L.Vers(g.liens[id], i)] then sort = true; break end end
					if not sort then reste[i] = nil; change = true end
				end
			end
		end
	end
	for _, i in ipairs(ordre) do
		local e, N = ce[i], E.noeuds[i]
		local dispo = (e.t == "G") and e.p or N.entree
		for _, id in ipairs(sortants[i]) do
			local lien, s = g.liens[id], r[id]
			N.demande += s.j
			local recu = math.min(s.j, dispo)
			dispo -= recu
			local arrivee = math.max(0, recu - lien.perte)
			N.sortie += recu
			local b = L.Vers(lien, i)
			E.noeuds[b].entree += arrivee
			E.liens[id] = { recu = recu, arrivee = arrivee, perdu = recu - arrivee, de = i, vers = b, j = s.j,
				etat = (recu == s.j) and "plein" or ((recu > 0) and "partiel" or "vide"),
				boucle = (reste[i] and reste[b]) and true or false }
		end
	end
	local P = E.problemes
	local allumes, total = 0, 0
	local bilan = { production = 0, emis = 0, livre = 0, pertes = 0, fuites = 0 }
	for _, i in ipairs(g.noeuds) do
		local e, N = ce[i], E.noeuds[i]
		N.ports = #sortants[i] + #entrants[i]
		if e.t == "P" then
			total += 1
			N.ecart = N.entree - e.d
			N.etat = (N.ecart == 0) and "ok" or ((N.ecart < 0) and "manque" or "trop")
			if N.etat == "ok" then allumes += 1 else table.insert(P, { code = "phare_" .. N.etat, i = i, v = N.entree, d = e.d }) end
			bilan.livre += N.entree
		elseif e.t == "G" then
			bilan.production += e.p
			bilan.emis += N.sortie
			N.reserve = e.p - N.sortie
			N.ecart = N.demande - e.p
			N.etat = (N.ecart > 0) and "trop" or "ok"
			if N.ecart > 0 then table.insert(P, { code = "surregime", i = i, v = N.demande, d = e.p }) end
		else
			N.ecart = N.entree - N.demande
			N.fuite = N.entree - N.sortie -- energie entree mais non redistribuee (toujours >= 0)
			bilan.fuites += N.fuite
			N.etat = (N.ecart == 0) and "ok" or ((N.ecart < 0) and "manque" or "trop")
			if N.ecart < 0 then table.insert(P, { code = "deficit", i = i, v = N.entree, d = N.demande })
			elseif N.ecart > 0 then table.insert(P, { code = "fuite", i = i, v = N.entree, d = N.demande }) end
			if e.t == "U" and N.entree > e.max then
				N.surchauffe = true; N.etat = "trop"
				table.insert(P, { code = "surchauffe", i = i, v = N.entree, d = e.max })
			end
		end
		if N.ports > L.Ports(e) then N.etat = "trop"; table.insert(P, { code = "ports", i = i, v = N.ports, d = L.Ports(e) }) end
	end
	for id = 1, #g.liens do
		local x = E.liens[id]
		if x then
			bilan.pertes += x.perdu
			for _, c in ipairs(g.conflits[id]) do
				if c > id and r[c] then table.insert(P, { code = "croisement", lien = id, autre = c }) end
			end
		end
	end
	if E.boucle then table.insert(P, { code = "boucle" }) end
	local budget = g.carte.budget
	if budget and E.cout > budget then table.insert(P, { code = "budget", v = E.cout, d = budget }) end
	bilan.reserve = bilan.production - bilan.emis
	E.bilan = bilan
	E.phares = { allumes = allumes, total = total }
	E.valide = (#P == 0)
	return E
end

-- ================= OUTILS =================
function L.Signature(carte)
	local t = { tostring(carte.n), carte.pertes and "p" or "-" }
	for i = 1, carte.n * carte.n do
		local e = carte.cases[i]
		t[#t + 1] = e and (e.t .. (e.p or e.d or e.max or e.k or "")) or "."
	end
	return table.concat(t, ",")
end
-- Carte depuis du texte (tests, rapports) : une ligne par rangee, cases separees par des espaces.
-- "." vide, "#" faille, "X" echangeur, "G3" generateur 3, "P2" phare 2, "R3" relais 3 ports, "U3" noeud instable (debit max 3, 4 ports)
function L.DepuisTexte(lignes, pertes, budget)
	local n = #lignes
	local carte = { n = n, cases = {}, pertes = pertes and true or false, budget = budget }
	for y, ligne in ipairs(lignes) do
		local x = 0
		for tok in string.gmatch(ligne, "%S+") do
			x += 1
			local i = L.Index(n, x, y)
			local c, v = string.sub(tok, 1, 1), tonumber(string.sub(tok, 2))
			if c == "#" then carte.cases[i] = { t = "F" }
			elseif c == "X" then carte.cases[i] = { t = "X" }
			elseif c == "G" then carte.cases[i] = { t = "G", p = v }
			elseif c == "P" then carte.cases[i] = { t = "P", d = v }
			elseif c == "R" then carte.cases[i] = { t = "R", k = v }
			elseif c == "U" then carte.cases[i] = { t = "U", k = 4, max = v } end
		end
		assert(x == n, "ligne " .. y .. " : " .. x .. " cases au lieu de " .. n)
	end
	return carte
end
function L.Texte(carte)
	local out = {}
	for y = 1, carte.n do
		local t = {}
		for x = 1, carte.n do
			local e = carte.cases[L.Index(carte.n, x, y)]
			local s = "."
			if e then
				if e.t == "F" then s = "#" elseif e.t == "X" then s = "X"
				else s = e.t .. tostring(e.p or e.d or e.max or e.k) end
			end
			t[x] = string.format("%-3s", s)
		end
		out[y] = table.concat(t)
	end
	return table.concat(out, "\n")
end

return L
