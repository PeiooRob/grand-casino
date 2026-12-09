-- SapphireTacticsRegles : regles DETERMINISTES de Sapphire Tactics, partagees par le serveur (seul juge) et le client
-- (previsualisation des deplacements, des cibles et des degats). Aucun hasard. Plateau 7 x 7 : x de 1 a 7 (gauche -> droite
-- vu du joueur), y = 1 ligne du joueur, y = 7 ligne adverse. Camps : "J" (joueur) et "I" (IA).
local C = require(script.Parent:WaitForChild("SapphireTacticsConfig"))
local R = {}
local W, H = 7, 7
R.W, R.H = W, H
local DIRS = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
R.DIRS = DIRS

local function cle(x, y) return y * 16 + x end
R.Cle = cle
function R.DeCle(k) return k % 16, k // 16 end
local function manh(ax, ay, bx, by) return math.abs(ax - bx) + math.abs(ay - by) end
R.Manhattan = manh
local function autre(camp) return camp == "J" and "I" or "J" end
R.Autre = autre

-- ===================== terrain =====================
function R.Code(st, x, y)
	if x < 1 or y < 1 or x > W or y > H then return nil end
	return st.terrain[y][x]
end
local function T(st, x, y) local c = R.Code(st, x, y); return c and C.TERRAINS[c] end
R.TerrainInfo = T
function R.Franchissable(st, x, y) local t = T(st, x, y); return t ~= nil and not t.bloque end

-- ===================== creation / copie =====================
function R.Nouvelle(scenId)
	local sc = (type(scenId) == "table" and scenId) or C.PAR_ID[scenId] or (scenId == "tutoriel" and C.TUTORIEL) or C.SCENARIOS[1]
	local st = { scenario = sc.id, objectif = sc.objectif, limite = sc.limite, ref = sc.ref, env = sc.env,
		terrain = {}, unites = {}, ordre = {}, tour = 1, camp = "J", fini = false, gagnant = nil, raison = nil,
		points = { J = 0, I = 0 }, objectifPoints = sc.points, attente = {}, actions = 0 }
	for y = 1, H do
		st.terrain[y] = {}
		local ligne = sc.carte[H + 1 - y]
		for x = 1, W do st.terrain[y][x] = ligne:sub(x, x) end
	end
	if sc.cristaux then st.cristaux = { J = { x = sc.cristaux.J[1], y = sc.cristaux.J[2] }, I = { x = sc.cristaux.I[1], y = sc.cristaux.I[2] } } end
	if sc.zones then st.zones = {} for i, z in ipairs(sc.zones) do st.zones[i] = { x = z[1], y = z[2] } end end
	if sc.defense then st.defense = {} for i, z in ipairs(sc.defense) do st.defense[i] = { x = z[1], y = z[2] } end end
	for _, camp in ipairs({ "J", "I" }) do
		for _, u in ipairs(camp == "J" and sc.joueur or sc.ia) do
			local D = C.UNITES[u[1]]
			local id = camp .. u[1]
			st.unites[id] = { id = id, camp = camp, type = u[1], x = u[2], y = u[3], pv = D.pv, pvMax = D.pv, rech = 0,
				bouge = false, agi = false, bouclier = 0, chef = (u[4] == true) or nil, vivant = true }
			table.insert(st.ordre, id)
			if u[4] then st.chef = id end
		end
	end
	return st
end

function R.Copie(st)
	local n = table.clone(st)
	n.unites = {}
	for id, u in pairs(st.unites) do n.unites[id] = table.clone(u) end
	n.points = table.clone(st.points)
	n.attente = table.clone(st.attente)
	return n
end

-- instantane envoye au client (aucune information cachee n'existe : tout est visible des deux camps)
function R.Instantane(st)
	local u = {}
	for i, id in ipairs(st.ordre) do
		local x = st.unites[id]
		u[i] = { id = x.id, camp = x.camp, type = x.type, x = x.x, y = x.y, pv = x.pv, pvMax = x.pvMax, rech = x.rech,
			bouge = x.bouge, agi = x.agi, bouclier = x.bouclier, chef = x.chef, vivant = x.vivant }
	end
	return { scenario = st.scenario, tour = st.tour, camp = st.camp, points = table.clone(st.points), fini = st.fini,
		gagnant = st.gagnant, raison = st.raison, unites = u, attente = table.clone(st.attente) }
end
function R.DepuisInstantane(snap)
	local st = R.Nouvelle(snap.scenario)
	st.tour, st.camp, st.points, st.fini, st.gagnant, st.raison = snap.tour, snap.camp, table.clone(snap.points), snap.fini, snap.gagnant, snap.raison
	st.attente = table.clone(snap.attente or {})
	for _, x in ipairs(snap.unites) do
		local u = st.unites[x.id]
		if u then for k, v in pairs(x) do u[k] = v end end
	end
	return st
end

-- ===================== occupation =====================
function R.UniteEn(st, x, y)
	for _, id in ipairs(st.ordre) do
		local u = st.unites[id]
		if u.vivant and u.x == x and u.y == y then return u end
	end
	return nil
end
local function occupation(st)
	local o = {}
	for _, id in ipairs(st.ordre) do local u = st.unites[id]; if u.vivant then o[cle(u.x, u.y)] = u end end
	return o
end
R.Occupation = occupation
function R.Vivantes(st, camp)
	local l = {}
	for _, id in ipairs(st.ordre) do local u = st.unites[id]; if u.vivant and (not camp or u.camp == camp) then l[#l + 1] = u end end
	return l
end

-- ===================== deplacements (Dijkstra, couts du terrain) =====================
-- renvoie dist[cle] (cases d'arrivee possibles, case de depart comprise) et prec[cle] (pour le chemin)
function R.Deplacements(st, id, occ)
	local u = st.unites[id]
	if not u or not u.vivant then return {}, {} end
	occ = occ or occupation(st)
	local mouv = C.UNITES[u.type].mouv
	local agile = u.type == "eclaireur"
	local depart = cle(u.x, u.y)
	local dist, prec, fait = { [depart] = 0 }, {}, {}
	while true do
		local best, bk = nil, nil
		for k, d in pairs(dist) do if not fait[k] and (best == nil or d < best or (d == best and k < bk)) then best, bk = d, k end end
		if not bk then break end
		fait[bk] = true
		local bx, by = bk % 16, bk // 16
		for _, dv in ipairs(DIRS) do
			local nx, ny = bx + dv[1], by + dv[2]
			local t = T(st, nx, ny)
			if t and not t.bloque then
				local o = occ[cle(nx, ny)]
				if not o or o.camp == u.camp or agile then
					local nd = best + (agile and 1 or (t.cout or 1))
					local nk = cle(nx, ny)
					if nd <= mouv and (dist[nk] == nil or nd < dist[nk]) then dist[nk] = nd; prec[nk] = bk end
				end
			end
		end
	end
	local res = {}
	for k, d in pairs(dist) do
		local o = occ[k]
		if not o or o.id == id then res[k] = d end
	end
	return res, prec
end
function R.Chemin(prec, depart, arrivee)
	local l, k, garde = {}, arrivee, 0
	while k and k ~= depart and garde < 60 do
		table.insert(l, 1, { k % 16, k // 16 })
		k = prec[k]; garde += 1
	end
	table.insert(l, 1, { depart % 16, depart // 16 })
	return l
end

-- ===================== ligne de vue (echantillonnage symetrique, jamais sur une frontiere de case) =====================
function R.Vue(st, x1, y1, x2, y2)
	local N = 24
	for i = 0, N - 1 do
		local t = (i + 0.5) / N
		local cx = math.floor(x1 + (x2 - x1) * t + 0.5)
		local cy = math.floor(y1 + (y2 - y1) * t + 0.5)
		if not ((cx == x1 and cy == y1) or (cx == x2 and cy == y2)) then
			local tt = T(st, cx, cy)
			if tt and tt.vue then return false end
		end
	end
	return true
end

-- ===================== attaques =====================
-- l'unite u, placee en (ax, ay), peut-elle frapper la case (cx, cy) ?
function R.Portee(st, u, ax, ay, cx, cy)
	local D = C.UNITES[u.type]
	local d = manh(ax, ay, cx, cy)
	if d < D.portee[1] or d > D.portee[2] then return false, d end
	if D.ligne then
		if ax ~= cx and ay ~= cy then return false, d end
		if d == 2 then
			local t = T(st, (ax + cx) // 2, (ay + cy) // 2)
			if not t or t.vue then return false, d end
		end
	end
	if D.vue and not R.Vue(st, ax, ay, cx, cy) then return false, d end
	return true, d
end

local function protegeParGardien(st, c)
	for _, id in ipairs(st.ordre) do
		local v = st.unites[id]
		if v.vivant and v.camp == c.camp and v.type == "gardien" and v.id ~= c.id and manh(v.x, v.y, c.x, c.y) == 1 then return true end
	end
	return false
end
function R.Isolee(st, c)
	for _, id in ipairs(st.ordre) do
		local v = st.unites[id]
		if v.vivant and v.camp == c.camp and v.id ~= c.id and manh(v.x, v.y, c.x, c.y) == 1 then return false end
	end
	return true
end
-- degats de l'unite a (placee en ax, ay) sur c : renvoie degats subis (apres bouclier), absorbe, brut, details
function R.Degats(st, a, c, base, ax, ay)
	ax, ay = ax or a.x, ay or a.y
	local M = C.MODIFICATEURS
	local m, det = 1, {}
	local ta = T(st, ax, ay)
	if ta and ta.bonusAtq then m *= 1 + ta.bonusAtq; det[#det + 1] = "hauteur +25 %" end
	for _, id in ipairs(st.ordre) do
		local v = st.unites[id]
		if v.vivant and v.camp == a.camp and v.id ~= a.id and manh(v.x, v.y, c.x, c.y) == 1 then
			m *= 1 + M.encerclement; det[#det + 1] = "encerclement +15 %"; break
		end
	end
	if a.type == "eclaireur" and R.Isolee(st, c) then m *= 1 + M.embuscade; det[#det + 1] = "embuscade +50 %" end
	local tc = T(st, c.x, c.y)
	if tc.couvert and manh(ax, ay, c.x, c.y) >= 2 then m *= 1 - tc.couvert; det[#det + 1] = "couvert −25 %" end
	if tc.protection then m *= 1 - tc.protection; det[#det + 1] = "zone protectrice −30 %" end
	if protegeParGardien(st, c) then m *= 1 - M.protectionGardien; det[#det + 1] = "protection du Gardien −20 %" end
	local brut = math.max(1, math.floor(base * m + 0.5))
	local absorbe = math.min(c.bouclier or 0, brut)
	if absorbe > 0 then det[#det + 1] = "bouclier −" .. absorbe end
	return brut - absorbe, absorbe, brut, det
end

-- cibles d'attaque depuis (ax, ay) (par defaut la position actuelle)
function R.Cibles(st, id, ax, ay)
	local u = st.unites[id]
	local l = {}
	if not u or not u.vivant then return l end
	ax, ay = ax or u.x, ay or u.y
	for _, oid in ipairs(st.ordre) do
		local c = st.unites[oid]
		if c.vivant and c.camp ~= u.camp and R.Portee(st, u, ax, ay, c.x, c.y) then
			local d = R.Degats(st, u, c, C.UNITES[u.type].atq, ax, ay)
			l[#l + 1] = { id = c.id, x = c.x, y = c.y, degats = d, mortel = d >= c.pv }
		end
	end
	return l
end

-- cases cibles de la capacite depuis (ax, ay) ; chaque entree : { x, y, effets = { { id, degats, absorbe? } }, ... }
function R.CiblesCapacite(st, id, ax, ay)
	local u = st.unites[id]
	local l = {}
	if not u or not u.vivant or (u.rech or 0) > 0 then return l end
	ax, ay = ax or u.x, ay or u.y
	local cap = C.UNITES[u.type].capacite
	if u.type == "gardien" then
		local cibles = {}
		for _, oid in ipairs(st.ordre) do
			local v = st.unites[oid]
			local vx, vy = v.x, v.y
			if v.id == u.id then vx, vy = ax, ay end
			if v.vivant and v.camp == u.camp and math.max(math.abs(vx - ax), math.abs(vy - ay)) <= 1 then cibles[#cibles + 1] = { id = v.id, bouclier = cap.bouclier } end
		end
		l[1] = { x = ax, y = ay, effets = cibles }
	elseif u.type == "lancier" then
		for _, oid in ipairs(st.ordre) do
			local c = st.unites[oid]
			if c.vivant and c.camp ~= u.camp and R.Portee(st, u, ax, ay, c.x, c.y) then
				local sx, sy = math.sign(c.x - ax), math.sign(c.y - ay)
				local px, py = c.x + sx, c.y + sy
				local bloque = not R.Franchissable(st, px, py) or (R.UniteEn(st, px, py) ~= nil and not (px == u.x and py == u.y and (ax ~= u.x or ay ~= u.y)))
				local base = cap.degats + (bloque and cap.choc or 0)
				local d, ab = R.Degats(st, u, c, base, ax, ay)
				l[#l + 1] = { x = c.x, y = c.y, effets = { { id = c.id, degats = d, absorbe = ab, mortel = d >= c.pv } }, recul = (not bloque) and { px, py } or nil, choc = bloque }
			end
		end
	elseif u.type == "mage" then
		for cy = 1, H do for cx = 1, W do
			local d = manh(ax, ay, cx, cy)
			if d >= 1 and d <= cap.portee and T(st, cx, cy) and not T(st, cx, cy).vue and R.Vue(st, ax, ay, cx, cy) then
				local eff = {}
				for _, oid in ipairs(st.ordre) do
					local c = st.unites[oid]
					if c.vivant and c.camp ~= u.camp and manh(c.x, c.y, cx, cy) <= 1 then
						local dg, ab = R.Degats(st, u, c, cap.degats, ax, ay)
						eff[#eff + 1] = { id = c.id, degats = dg, absorbe = ab, mortel = dg >= c.pv }
					end
				end
				if #eff > 0 then l[#l + 1] = { x = cx, y = cy, effets = eff } end
			end
		end end
	elseif u.type == "eclaireur" then
		local occ = occupation(st)
		for cy = 1, H do for cx = 1, W do
			local d = manh(ax, ay, cx, cy)
			local o = occ[cle(cx, cy)]
			if d >= 1 and d <= cap.portee and R.Franchissable(st, cx, cy) and (not o or o.id == u.id) and not (cx == ax and cy == ay) then
				l[#l + 1] = { x = cx, y = cy, effets = {}, saut = true }
			end
		end end
	end
	return l
end

-- ===================== application des actions (seule source de verite cote serveur) =====================
local function blesser(st, c, degats, absorbe, eff)
	c.bouclier = math.max(0, (c.bouclier or 0) - (absorbe or 0))
	c.pv = math.max(0, c.pv - degats)
	local mort = c.pv <= 0
	if mort then c.vivant = false; c.bouclier = 0 end
	eff[#eff + 1] = { t = "degats", id = c.id, degats = degats, absorbe = absorbe or 0, pv = c.pv, mort = mort }
	return mort
end

-- action : { k = "deplacer" | "attaquer" | "capacite", u = id, x, y } ; renvoie ok, erreur | ok, effets
function R.Appliquer(st, a)
	if st.fini then return false, "fini" end
	if type(a) ~= "table" or type(a.u) ~= "string" then return false, "format" end
	local u = st.unites[a.u]
	if not u or not u.vivant then return false, "unite" end
	if u.camp ~= st.camp then return false, "camp" end
	local x, y = tonumber(a.x), tonumber(a.y)
	if not x or not y or x ~= math.floor(x) or y ~= math.floor(y) or x < 1 or x > W or y < 1 or y > H then return false, "case" end
	local eff = {}
	if a.k == "deplacer" then
		if u.bouge then return false, "deja_bouge" end
		local dist, prec = R.Deplacements(st, u.id)
		local k = cle(x, y)
		if not dist[k] or (x == u.x and y == u.y) then return false, "hors_portee" end
		local chemin = R.Chemin(prec, cle(u.x, u.y), k)
		u.x, u.y = x, y
		u.bouge = true
		eff[#eff + 1] = { t = "deplacement", id = u.id, chemin = chemin }
	elseif a.k == "attaquer" then
		if u.agi then return false, "deja_agi" end
		local c = R.UniteEn(st, x, y)
		if not c or c.camp == u.camp then return false, "cible" end
		if not R.Portee(st, u, u.x, u.y, c.x, c.y) then return false, "hors_portee" end
		local d, ab = R.Degats(st, u, c, C.UNITES[u.type].atq)
		u.agi = true
		eff[#eff + 1] = { t = "attaque", id = u.id, cible = c.id, x = c.x, y = c.y }
		blesser(st, c, d, ab, eff)
	elseif a.k == "capacite" then
		if u.agi then return false, "deja_agi" end
		if (u.rech or 0) > 0 then return false, "recharge" end
		local choix
		for _, c in ipairs(R.CiblesCapacite(st, u.id)) do if c.x == x and c.y == y then choix = c break end end
		if not choix then return false, "cible" end
		local cap = C.UNITES[u.type].capacite
		u.agi = true
		u.rech = cap.recharge
		eff[#eff + 1] = { t = "capacite", id = u.id, type = u.type, x = x, y = y }
		if u.type == "gardien" then
			for _, e in ipairs(choix.effets) do
				local v = st.unites[e.id]
				v.bouclier = math.max(v.bouclier or 0, e.bouclier)
				eff[#eff + 1] = { t = "bouclier", id = v.id, valeur = v.bouclier }
			end
		elseif u.type == "lancier" then
			local e = choix.effets[1]
			local c = st.unites[e.id]
			local mort = blesser(st, c, e.degats, e.absorbe, eff)
			if not mort and choix.recul then
				local de = { c.x, c.y }
				c.x, c.y = choix.recul[1], choix.recul[2]
				eff[#eff + 1] = { t = "recul", id = c.id, de = de, vers = { c.x, c.y } }
			elseif choix.choc then
				eff[#eff + 1] = { t = "choc", id = c.id }
			end
		elseif u.type == "mage" then
			for _, e in ipairs(choix.effets) do blesser(st, st.unites[e.id], e.degats, e.absorbe, eff) end
		elseif u.type == "eclaireur" then
			local de = { u.x, u.y }
			u.x, u.y = x, y
			eff[#eff + 1] = { t = "saut", id = u.id, de = de, vers = { x, y } }
		end
	else
		return false, "action"
	end
	st.actions += 1
	R.Verifier(st, eff)
	return true, eff
end

-- ===================== conditions de victoire immediates =====================
local function finir(st, gagnant, raison, eff)
	if st.fini then return end
	st.fini = true; st.gagnant = gagnant; st.raison = raison
	if eff then eff[#eff + 1] = { t = "fin", gagnant = gagnant, raison = raison } end
end
R.Finir = finir
function R.Verifier(st, eff)
	if st.fini then return end
	local nJ, nI = #R.Vivantes(st, "J"), #R.Vivantes(st, "I")
	if nI == 0 and nJ == 0 then return finir(st, "egal", "Les deux armées sont tombées", eff) end
	if nI == 0 then return finir(st, "J", "Armée ennemie éliminée", eff) end
	if nJ == 0 then return finir(st, "I", "Ton armée a été éliminée", eff) end
	if st.objectif == "priorite" and st.chef and not st.unites[st.chef].vivant then return finir(st, "J", "Le Commandant ennemi est tombé", eff) end
	if st.objectif == "cristal" then
		for _, camp in ipairs({ "J", "I" }) do
			local cr = st.cristaux[autre(camp)]
			for _, u in ipairs(R.Vivantes(st, camp)) do
				if u.type == "eclaireur" and u.x == cr.x and u.y == cr.y then
					return finir(st, camp, camp == "J" and "Ton Éclaireur s'est emparé du cristal ennemi" or "L'Éclaireur ennemi s'est emparé de ton cristal", eff)
				end
			end
		end
	end
end

-- ===================== fin de tour / debut de tour =====================
local function debutTour(st, camp, eff)
	-- boucliers du camp : ils expirent au debut de son propre tour
	for _, u in ipairs(R.Vivantes(st, camp)) do
		if (u.bouclier or 0) > 0 then u.bouclier = 0; eff[#eff + 1] = { t = "bouclierFin", id = u.id } end
		u.bouge, u.agi = false, false
		if (u.rech or 0) > 0 then u.rech -= 1 end
		local t = T(st, u.x, u.y)
		if t.energie then
			if (u.rech or 0) > 0 then u.rech -= 1 end
			local avant = u.pv
			u.pv = math.min(u.pvMax, u.pv + C.ENERGIE_SOIN)
			eff[#eff + 1] = { t = "energie", id = u.id, soin = u.pv - avant }
		end
	end
	-- cristal : une unite (hors Eclaireur) restee sur le cristal ennemi depuis la fin de son tour precedent
	if st.objectif == "cristal" and st.attente[camp] then
		local u = st.unites[st.attente[camp]]
		local cr = st.cristaux[autre(camp)]
		st.attente[camp] = nil
		if u and u.vivant and u.x == cr.x and u.y == cr.y then
			return finir(st, camp, camp == "J" and "Ton unité a tenu le cristal ennemi : il est capturé" or "L'ennemi a tenu ton cristal : il est capturé", eff)
		end
	end
	-- zones : le camp marque les zones qu'il occupe encore au debut de son tour (il les a tenues pendant le tour adverse)
	if st.objectif == "zones" then
		local gain = 0
		for _, z in ipairs(st.zones) do
			local o = R.UniteEn(st, z.x, z.y)
			if o and o.camp == camp then gain += (o.type == "eclaireur") and 2 or 1 end
		end
		if gain > 0 then
			st.points[camp] += gain
			eff[#eff + 1] = { t = "points", camp = camp, gain = gain, total = st.points[camp] }
			if st.points[camp] >= st.objectifPoints then
				return finir(st, camp, camp == "J" and "Tes zones t'ont donné la victoire" or "L'ennemi a contrôlé les zones", eff)
			end
		end
	end
end

-- fin du tour du camp actif ; renvoie les effets (debut du tour suivant compris)
function R.FinDeTour(st)
	local eff = {}
	if st.fini then return eff end
	local camp = st.camp
	-- cristal : une unite non Eclaireur qui finit son tour sur le cristal ennemi le capturera si elle y est encore
	if st.objectif == "cristal" then
		local cr = st.cristaux[autre(camp)]
		local o = R.UniteEn(st, cr.x, cr.y)
		st.attente[camp] = (o and o.camp == camp) and o.id or nil
		if st.attente[camp] then eff[#eff + 1] = { t = "captureEnCours", id = o.id, camp = camp } end
	end
	-- defense : l'autel porte des sceaux ; chaque fin de tour ennemi avec une unite ennemie sur l'autel en brise un
	if st.objectif == "defense" and camp == "I" then
		local sur = nil
		for _, u in ipairs(R.Vivantes(st, "I")) do
			for _, z in ipairs(st.defense) do if u.x == z.x and u.y == z.y then sur = u end end
		end
		if sur then
			st.points.I += 1
			local restant = (st.objectifPoints or 3) - st.points.I
			eff[#eff + 1] = { t = "sceau", id = sur.id, restant = restant }
			if restant <= 0 then finir(st, "I", "L'ennemi a brisé tous les sceaux de l'autel", eff); return eff end
		end
	end
	eff[#eff + 1] = { t = "finTour", camp = camp }
	if camp == "J" then
		st.camp = "I"
	else
		-- fin d'un tour complet
		if st.tour >= st.limite then
			local o = st.objectif
			if o == "defense" then finir(st, "J", "L'autel a tenu jusqu'au bout", eff)
			elseif o == "priorite" then finir(st, "I", "Le Commandant ennemi a survécu", eff)
			elseif o == "zones" then
				if st.points.J > st.points.I then finir(st, "J", "Plus de points de zones à la limite de tours", eff)
				elseif st.points.I > st.points.J then finir(st, "I", "L'ennemi a plus de points de zones", eff)
				else finir(st, "egal", "Égalité de points à la limite de tours", eff) end
			else finir(st, "egal", "Limite de tours atteinte", eff) end
			return eff
		end
		st.tour += 1
		st.camp = "J"
	end
	eff[#eff + 1] = { t = "debutTour", camp = st.camp, tour = st.tour }
	debutTour(st, st.camp, eff)
	return eff
end

-- le camp peut-il encore faire quelque chose ce tour-ci ?
function R.PeutAgir(st, camp)
	camp = camp or st.camp
	local occ = occupation(st)
	for _, u in ipairs(R.Vivantes(st, camp)) do
		if not u.agi then
			if #R.Cibles(st, u.id) > 0 then return true end
			if (u.rech or 0) == 0 and #R.CiblesCapacite(st, u.id) > 0 then return true end
		end
		if not u.bouge then
			local n = 0
			for _ in pairs((R.Deplacements(st, u.id, occ))) do n += 1; if n > 1 then return true end end
		end
	end
	return false
end

-- liste de toutes les actions legales d'une unite (pour l'IA et les tests)
function R.ActionsUnite(st, id)
	local u = st.unites[id]
	local l = {}
	if not u or not u.vivant or u.camp ~= st.camp then return l end
	if not u.bouge then
		for k in pairs((R.Deplacements(st, id))) do
			local x, y = k % 16, k // 16
			if x ~= u.x or y ~= u.y then l[#l + 1] = { k = "deplacer", u = id, x = x, y = y } end
		end
	end
	if not u.agi then
		for _, c in ipairs(R.Cibles(st, id)) do l[#l + 1] = { k = "attaquer", u = id, x = c.x, y = c.y } end
		if (u.rech or 0) == 0 then for _, c in ipairs(R.CiblesCapacite(st, id)) do l[#l + 1] = { k = "capacite", u = id, x = c.x, y = c.y } end end
	end
	return l
end

return R
