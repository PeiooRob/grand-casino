-- RubyPrismLogique : regles PARTAGEES de Ruby Prism (trace des rayons).
-- Utilise par le serveur (seul juge) et par le client (affichage instantane, tutoriel).
-- Grille : x de 0 a n-1 (gauche -> droite), y de 0 a n-1 (haut -> bas).
-- Directions : 0 = haut, 1 = droite, 2 = bas, 3 = gauche.
-- Couleurs : masque de bits (1 rouge, 2 vert, 4 bleu) ; 7 = blanc.
local L = {}

L.DX = { [0] = 0, 1, 0, -1 }
L.DY = { [0] = -1, 0, 1, 0 }
-- miroir "/" (o = 0) et "\" (o = 1)
L.REFLET = {
	[0] = { [0] = 1, [1] = 0, [2] = 3, [3] = 2 },
	[1] = { [0] = 3, [1] = 2, [2] = 1, [3] = 0 },
}
L.MAX_SEGMENTS = 800       -- garde-fou : un rayon ne peut jamais tourner en rond indefiniment

-- index de cellule
function L.Cle(p, x, y) return y * p.n + x end

-- prepare les tables de recherche d'une enigme (a appeler une fois)
function L.Preparer(p)
	p.parCase = {}
	p.mobiles = {}
	for i, e in ipairs(p.elements) do
		e.id = i
		p.parCase[L.Cle(p, e.x, e.y)] = i
		if e.m then p.mobiles[#p.mobiles + 1] = i end
	end
	return p
end

-- orientation effective d'un element (mobile : etat du joueur ; fixe : orientation d'origine)
local function orientation(p, etat, e)
	if e.m then return etat[e.id] end
	return e.o
end

-- Trace tous les rayons. etat[i] = orientation des elements mobiles (0 ou 1).
-- partiel = true : s'arrete au premier element mobile sans orientation (utilise par le solveur)
-- renvoie { segments, recu, touches, cristaux, cristauxOk, sceauTouche, resolu } ou { besoin = i }
function L.Tracer(p, etat, partiel)
	local n = p.n
	local segments, recu, touches = {}, {}, {}
	local vus = {}
	local file, tete = {}, 1
	for _, e in ipairs(p.elements) do
		if e.t == "source" then file[#file + 1] = { e.x, e.y, e.d, e.c, e.id } end
	end
	local nbSeg = 0
	local function ajouterSeg(x1, y1, x2, y2, c, fin)
		nbSeg += 1
		segments[nbSeg] = { x1, y1, x2, y2, c, fin }
	end
	while tete <= #file do
		local r = file[tete]; tete += 1
		local x, y, d, c = r[1], r[2], r[3], r[4]
		local cle = ((L.Cle(p, x, y) * 4 + d) * 8) + c
		if not vus[cle] then
			vus[cle] = true
			local x0, y0 = x, y
			while true do
				if nbSeg >= L.MAX_SEGMENTS then break end
				local nx, ny = x + L.DX[d], y + L.DY[d]
				if nx < 0 or ny < 0 or nx >= n or ny >= n then
					ajouterSeg(x0, y0, x + L.DX[d] * 0.5, y + L.DY[d] * 0.5, c, "bord")
					break
				end
				local i = p.parCase[L.Cle(p, nx, ny)]
				if not i then
					x, y = nx, ny
				else
					local e = p.elements[i]
					local t = e.t
					touches[i] = true
					if t == "miroir" or t == "prisme" then
						local o = orientation(p, etat, e)
						if o == nil then
							if partiel then return { besoin = i } end
							o = e.o or 0
						end
						ajouterSeg(x0, y0, nx, ny, c, t)
						local nd = L.REFLET[o][d]
						file[#file + 1] = { nx, ny, nd, c }
						if t == "prisme" then file[#file + 1] = { nx, ny, d, c } end
						break
					elseif t == "filtre" then
						local c2 = bit32.band(c, e.c)
						if c2 == c then
							x, y = nx, ny
						else
							ajouterSeg(x0, y0, nx, ny, c, "filtre")
							if c2 ~= 0 then file[#file + 1] = { nx, ny, d, c2 } end
							break
						end
					elseif t == "cristal" or t == "sceau" then
						ajouterSeg(x0, y0, nx, ny, c, t)
						recu[i] = bit32.bor(recu[i] or 0, c)
						break
					else -- obsidienne, source : le rayon est absorbe contre la face
						ajouterSeg(x0, y0, nx - L.DX[d] * 0.32, ny - L.DY[d] * 0.32, c, t)
						break
					end
				end
			end
		end
	end
	local total, ok, sceau = 0, 0, false
	for i, e in ipairs(p.elements) do
		if e.t == "cristal" then
			total += 1
			if (recu[i] or 0) == e.c then ok += 1 end
		elseif e.t == "sceau" and (recu[i] or 0) ~= 0 then
			sceau = true
		end
	end
	return { segments = segments, recu = recu, touches = touches, cristaux = total, cristauxOk = ok, sceauTouche = sceau,
		resolu = total > 0 and ok == total and not sceau }
end

-- orientation d'un miroir qui transforme la direction d en nd (nil si impossible)
function L.OrientationPour(d, nd)
	for o = 0, 1 do if L.REFLET[o][d] == nd then return o end end
	return nil
end

-- copie "publique" d'une enigme pour le client (sans la solution)
function L.Publique(p)
	local els = {}
	for i, e in ipairs(p.elements) do
		els[i] = { t = e.t, x = e.x, y = e.y, d = e.d, c = e.c, o = (not e.m) and e.o or nil, m = e.m or nil }
	end
	return { n = p.n, elements = els, par = p.par, diff = p.diff, num = p.num }
end

return L
