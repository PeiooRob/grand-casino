-- CreditRush : programme d'une partie (quels objets, ou, quand) et calculs de score. Logique PURE.
-- Le serveur genere tout le programme au depart ; le client ne recoit les objets qu'au dernier moment.
local M = {}
local DIRS = { "haut", "bas", "gauche", "droite" }
M.DIRS = DIRS

-- multiplicateur pour le n-ieme bon geste d'affilee
function M.mult(C, serie) return math.min(C.multMax, 1 + (serie - 1) // C.comboPas) end

function M.generer(C, dif, rnd, debut)
	local fin = debut + C.duree
	local objets = {}
	local occupe = {}
	local total = 0
	for _, w in pairs(C.poids) do total += w end
	local t = debut + 0.3
	local id = 0
	while t < fin - 0.5 do
		local avance = math.clamp((t - debut) / C.duree, 0, 1)
		local vie = C.vie[dif] + (C.vieMin[dif] - C.vie[dif]) * avance
		local nb = (rnd:NextNumber() < C.double[dif] * avance) and 2 or 1
		for _ = 1, nb do
			local libres = {}
			for c = 1, C.cols * C.rangs do if (occupe[c] or -1) < t then libres[#libres + 1] = c end end
			if #libres > 0 then
				local case = libres[rnd:NextInteger(1, #libres)]
				local typ
				if rnd:NextNumber() < C.pieges[dif] then typ = "piege"
				else
					local r = rnd:NextNumber() * total
					for _, nom in ipairs({ "piece", "liasse", "lingot", "diamant" }) do
						r -= C.poids[nom]
						if r <= 0 then typ = nom break end
					end
					typ = typ or "piece"
				end
				id += 1
				local o = { id = id, type = typ, case = case, t0 = t, t1 = t + vie * (C.vieType[typ] or 1) }
				if typ == "liasse" then o.dir = DIRS[rnd:NextInteger(1, 4)] end
				objets[#objets + 1] = o
				occupe[case] = o.t1 + 0.2
			end
		end
		local cad = C.cadence[dif] + (C.cadenceMin[dif] - C.cadence[dif]) * avance
		t += cad * rnd:NextNumber(0.8, 1.2)
	end
	return objets, fin
end

-- score parfait : tous les bons objets attrapes, combo jamais casse, aucun piege touche
function M.scoreParfait(C, objets)
	local s, serie = 0, 0
	for _, o in ipairs(objets) do
		if o.type ~= "piege" then serie += 1; s += C.points[o.type] * M.mult(C, serie) end
	end
	return s
end

return M
