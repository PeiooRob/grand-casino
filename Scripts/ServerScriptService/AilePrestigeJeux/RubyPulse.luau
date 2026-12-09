-- RubyPulse (serveur) : regles du mini-jeu Ruby Pulse. Utilise par le noyau AilePrestigeJeux.
--  * la partition est generee ICI (graine aleatoire du serveur) et envoyee au client par petits lots
--  * le client n'envoie que ses appuis / relachements (facette + heure) ; le serveur juge, compte le score et le combo
--  * l'heure annoncee par le client est bornee par l'heure de reception et le ping (pas d'appui "dans le passe")
local RS = game:GetService("ReplicatedStorage")
local C = require(RS:WaitForChild("AilePrestige"):WaitForChild("RubyPulseConfig"))

local M = { ID = C.ID, CONFIG = C, SALON = C.SALON, ATTRIBUT = C.ATTRIBUT_BORNE, NB_ETOILES = #C.ETOILES }
local function maintenant() return workspace:GetServerTimeNow() end

-- ================= GENERATION DE LA PARTITION =================
function M.Generer(diffIndex, rnd, t0)
	-- diffIndex : numero de difficulte, ou reglages complets (epreuve finale du salon)
	local D = (type(diffIndex) == "table") and diffIndex or C.DIFFICULTES[diffIndex]
	local b = 60 / D.bpm
	local notes, libre = {}, { -1e9, -1e9, -1e9, -1e9 }
	local id, groupe, dernierF = 0, 0, 0
	local fin = t0 + D.duree
	local function ajouter(tn, f, k, duree, g)
		id += 1
		local n = { id = id, t = tn, f = f, k = k, g = g }
		if k == "m" then n.fin = tn + duree end
		notes[#notes + 1] = n
		libre[f] = (n.fin or tn) + D.ecartMin
		return n
	end
	local function facette(tn, eviter)
		local cand = {}
		for f = 1, 4 do if libre[f] <= tn + 1e-6 and not (eviter and eviter[f]) then cand[#cand + 1] = f end end
		if #cand == 0 then return nil end
		if #cand > 1 and dernierF ~= 0 and rnd:NextNumber() < 0.75 then
			local c2 = {}
			for _, f in ipairs(cand) do if f ~= dernierF then c2[#c2 + 1] = f end end
			if #c2 > 0 then cand = c2 end
		end
		return cand[rnd:NextInteger(1, #cand)]
	end
	local ORDRE = { "repos", "simple", "double", "maintien", "rafale", "noire" }
	local t = t0 + 2 * b
	while t < fin - 2 * b do
		local p = (t - t0) / D.duree
		local vague = 0.5 + 0.5 * math.sin(p * math.pi * 6)
		local I = math.clamp(p * 0.85 + 0.15 * vague, 0, 1)
		local total, poids = 0, {}
		for _, k in ipairs(ORDRE) do
			local w = D.motifs[k]
			poids[k] = w[1] + (w[2] - w[1]) * I
			total += poids[k]
		end
		local r, choix = rnd:NextNumber() * total, "repos"
		for _, k in ipairs(ORDRE) do r -= poids[k]; if r <= 0 then choix = k break end end
		local avance = b
		if choix == "simple" then
			local f = facette(t)
			if f then ajouter(t, f, "s"); dernierF = f end
		elseif choix == "double" then
			local f1 = facette(t)
			if f1 then
				local f2 = facette(t, { [f1] = true })
				if f2 then groupe += 1; ajouter(t, f1, "s", nil, groupe); ajouter(t, f2, "s", nil, groupe); dernierF = f2
				else ajouter(t, f1, "s"); dernierF = f1 end
			end
		elseif choix == "maintien" then
			local L = rnd:NextInteger(D.maintien[1], D.maintien[2])
			local f = facette(t)
			if f then
				ajouter(t, f, "m", L * b); dernierF = f
				if not D.chevauchement then avance = (L + 1) * b end
			end
		elseif choix == "rafale" then
			local nMax = math.floor(D.rafale.n[1] + (D.rafale.n[2] - D.rafale.n[1]) * I + 0.5)
			local n = rnd:NextInteger(D.rafale.n[1], math.max(D.rafale.n[1], nMax))
			local sub = D.rafale.sub[rnd:NextInteger(1, #D.rafale.sub)]
			local pas = b / sub
			local motif = rnd:NextInteger(1, 3)
			local f0 = facette(t)
			if f0 then
				groupe += 1
				local sens = (motif == 2) and -1 or 1
				local tn = t
				for i = 1, n do
					local fi
					if motif == 3 then fi = (i % 2 == 1) and f0 or ((f0 + 1) % 4 + 1)
					else fi = ((f0 - 1 + sens * (i - 1)) % 4) + 1 end
					if libre[fi] <= tn + 1e-6 then ajouter(tn, fi, "s", nil, groupe); dernierF = fi end
					tn += pas
				end
				avance = math.max(b, math.ceil(n * pas / b - 1e-6) * b)
			end
		elseif choix == "noire" then
			-- fausse impulsion : jamais pres d'une vraie impulsion de la meme facette
			local f = facette(t - 0.3)
			if f then
				local nn = ajouter(t, f, "n")
				libre[f] = t + 0.45
				if rnd:NextNumber() < D.leurre then
					local f2 = facette(t, { [f] = true })
					if f2 then groupe += 1; nn.g = groupe; ajouter(t, f2, "s", nil, groupe); dernierF = f2 end
				end
			end
		end
		t += avance
	end
	table.sort(notes, function(a, c) if a.t == c.t then return a.id < c.id end return a.t < c.t end)
	return notes
end

-- score parfait theorique (sert a l'equilibrage et aux tests)
function M.ScoreParfait(notes)
	local score, combo = 0, 0
	local ev = {}
	for _, n in ipairs(notes) do
		if n.k == "n" then ev[#ev + 1] = { t = n.t, noire = true }
		else
			ev[#ev + 1] = { t = n.t, base = C.POINTS.parfait }
			if n.k == "m" then ev[#ev + 1] = { t = n.fin, base = C.POINTS.queue } end
		end
	end
	table.sort(ev, function(a, b) return a.t < b.t end)
	for _, e in ipairs(ev) do
		if e.noire then score += C.POINTS.noire
		else combo += 1; score += e.base * C.MultPourCombo(combo) end
	end
	return score
end

-- ================= SESSION =================
local function envoyer(s, data) if s.envoyer then s.envoyer(data) end end

local function precision(s)
	local den = s.denom + C.PenaliteVides(s.c.vide, #s.notes)
	return (den > 0) and (s.poids / den * 100) or 100
end

local function etatCommun(s)
	return { score = s.score, combo = s.combo, mult = C.MultPourCombo(s.combo), prec = precision(s) }
end

local function marquerTete(s, n, j, ecart)
	n.j = j
	s.c[j] += 1
	s.combo += 1
	s.comboMax = math.max(s.comboMax, s.combo)
	s.poids += C.POIDS[j]; s.denom += 1
	local pts = C.POINTS[j] * C.MultPourCombo(s.combo)
	s.score += pts
	if ecart then s.ecarts[#s.ecarts + 1] = ecart end
	local e = etatCommun(s)
	e.type = "j"; e.id = n.id; e.j = j; e.pts = pts; e.ecart = ecart
	envoyer(s, e)
end

local function rater(s, n, raison)
	n.j = "rate"
	s.c.rate += 1
	s.combo = 0
	s.denom += 1
	if n.k == "m" then n.queue = "casse"; s.c.queueCassee += 1; s.denom += 1 end
	local e = etatCommun(s)
	e.type = "j"; e.id = n.id; e.j = raison or "rate"
	envoyer(s, e)
end

local function queueReussie(s, n)
	if n.queue then return end
	n.queue = "ok"
	s.c.queue += 1
	s.combo += 1
	s.comboMax = math.max(s.comboMax, s.combo)
	s.poids += 1; s.denom += 1
	local pts = C.POINTS.queue * C.MultPourCombo(s.combo)
	s.score += pts
	if s.actif[n.f] == n then s.actif[n.f] = nil end
	local e = etatCommun(s)
	e.type = "j"; e.id = n.id; e.j = "queue"; e.pts = pts
	envoyer(s, e)
end

local function queueCassee(s, n)
	if n.queue then return end
	n.queue = "casse"
	s.c.queueCassee += 1
	s.combo = 0
	s.denom += 1
	if s.actif[n.f] == n then s.actif[n.f] = nil end
	local e = etatCommun(s)
	e.type = "j"; e.id = n.id; e.j = "relache"
	envoyer(s, e)
end

function M.Demarrer(s)
	local D = s.Dforce or C.DIFFICULTES[s.diff]
	s.D = D
	s.t0 = maintenant() + C.COMPTE_A_REBOURS + 1.4
	s.notes = M.Generer(s.Dforce or s.diff, s.rnd, s.t0)
	s.parId = {}
	for _, n in ipairs(s.notes) do s.parId[n.id] = n end
	local derniere = s.t0
	for _, n in ipairs(s.notes) do derniere = math.max(derniere, n.fin or n.t) end
	s.finPrevue = math.max(s.t0 + D.duree, derniere + 1)
	s.envoye, s.ptr = 0, 1
	s.score, s.combo, s.comboMax, s.poids, s.denom = 0, 0, 0, 0, 0
	s.c = { parfait = 0, bien = 0, juste = 0, rate = 0, noire = 0, noireEvitee = 0, queue = 0, queueCassee = 0, vide = 0 }
	s.ecarts, s.tenus, s.actif = {}, {}, {}
	s.anomalies, s.appuis, s.seq = 0, 0, 0
	s.scoreParfait = M.ScoreParfait(s.notes)
	return { t0 = s.t0, diff = s.diff, bpm = D.bpm, approche = D.approche, fen = D.fen, finPrevue = s.finPrevue, nbNotes = #s.notes, duree = D.duree }
end

-- appelee ~20 fois par seconde : envoi des lots, impulsions manquees, maintiens termines, fin de partie
function M.Maj(s, now)
	local D = s.D
	local lot = {}
	while s.envoye < #s.notes and s.notes[s.envoye + 1].t - D.approche - 1.6 <= now do
		s.envoye += 1
		local n = s.notes[s.envoye]
		lot[#lot + 1] = { id = n.id, t = n.t, f = n.f, k = n.k, fin = n.fin, g = n.g }
	end
	if #lot > 0 then envoyer(s, { type = "notes", liste = lot }) end
	local limite = now - D.fen[3] - C.MARGE_RESEAU
	for i = s.ptr, #s.notes do
		local n = s.notes[i]
		if n.t > limite then break end
		if not n.j then
			if n.k == "n" then
				n.j = "evitee"; s.c.noireEvitee += 1; s.score += C.POINTS.noire
				local e = etatCommun(s); e.type = "j"; e.id = n.id; e.j = "evitee"; e.pts = C.POINTS.noire
				envoyer(s, e)
			else rater(s, n) end
		end
	end
	while s.ptr <= #s.notes and s.notes[s.ptr].j do s.ptr += 1 end
	for f = 1, 4 do
		local n = s.actif[f]
		if n and not n.queue and now > n.fin + C.MARGE_RESEAU then queueReussie(s, n) end
	end
	if s.ptr > #s.notes and next(s.actif) == nil and now > s.finPrevue then
		s.termine = true
		return true
	end
	if now > s.finPrevue + 12 then s.termine = true; return true end
	return false
end

function M.Entree(s, data, ping)
	if type(data) ~= "table" or (data.k ~= "p" and data.k ~= "r") then return end
	local f = data.f
	if type(f) ~= "number" or f ~= math.floor(f) or f < 1 or f > 4 then return end
	local t = data.t
	if type(t) ~= "number" or t ~= t or t == math.huge or t == -math.huge then return end
	local now = maintenant()
	-- heure annoncee : jamais dans le futur, jamais plus ancienne que le ping (+250 ms de tolerance pour les a-coups du reseau)
	if t > now + 0.03 then t = now; s.anomalies += 1
	elseif t < now - (ping + 0.25) then t = now - ping; s.anomalies += 1 end
	if t < s.t0 - 1 then return end
	if data.k == "r" then
		s.tenus[f] = false
		local n = s.actif[f]
		if n and not n.queue then
			if t < n.fin - C.TOLERANCE_RELACHE then queueCassee(s, n) else queueReussie(s, n) end
		end
		return
	end
	if s.tenus[f] then return end
	s.tenus[f] = true
	s.appuis += 1
	local D = s.D
	local fen = D.fen
	local reel, eReel, noire, eNoire = nil, 1e9, nil, 1e9
	for i = s.ptr, #s.notes do
		local n = s.notes[i]
		if n.t > t + fen[3] then break end
		if not n.j and n.f == f then
			local e = math.abs(t - n.t)
			if e <= fen[3] then
				if n.k == "n" then if e < eNoire then noire, eNoire = n, e end
				elseif e < eReel then reel, eReel = n, e end
			end
		end
	end
	if reel and (not noire or eReel <= eNoire) then
		local j = C.Juger(t - reel.t, fen)
		marquerTete(s, reel, j, t - reel.t)
		if reel.k == "m" then s.actif[f] = reel end
	elseif noire then
		noire.j = "noire"
		s.c.noire += 1
		s.combo = 0
		s.denom += 1
		local e = etatCommun(s); e.type = "j"; e.id = noire.id; e.j = "noire"
		envoyer(s, e)
	else
		s.c.vide += 1
		if s.combo > 0 then
			s.combo = 0
			local e = etatCommun(s); e.type = "vide"; e.f = f
			envoyer(s, e)
		end
	end
end

local function ecartType(l)
	if #l < 2 then return 1 end
	local m = 0
	for _, v in ipairs(l) do m += v end
	m /= #l
	local v = 0
	for _, x in ipairs(l) do v += (x - m) ^ 2 end
	return math.sqrt(v / (#l - 1))
end

function M.Resultat(s)
	local den = s.denom + C.PenaliteVides(s.c.vide, #s.notes)
	local prec = (den > 0) and (s.poids / den * 100) or 0
	prec = math.floor(prec * 100 + 0.5) / 100
	local c = s.c
	local sansFaute = c.rate == 0 and c.noire == 0 and c.queueCassee == 0
	-- controle anti-triche : un humain ne tape jamais avec une regularite parfaite a la milliseconde
	local et = ecartType(s.ecarts)
	local martelage = c.vide > math.max(80, C.VIDES.suspect * #s.notes)
	local suspect = (#s.ecarts >= 40 and et < 0.0035) or martelage
	return {
		score = s.score, precision = prec, comboMax = s.comboMax, sansFaute = sansFaute, termine = s.termine == true,
		parfait = c.parfait, bien = c.bien, juste = c.juste, rate = c.rate, noire = c.noire, noireEvitee = c.noireEvitee,
		queue = c.queue, queueCassee = c.queueCassee, vide = c.vide, nbNotes = #s.notes, diff = s.diff,
		note = C.Note(prec), valide = not suspect, martelage = martelage, ecartType = et, anomalies = s.anomalies, scoreParfait = s.scoreParfait,
	}
end

function M.Etoiles(res, diff)
	return C.EtoilesRemplies(res, diff)
end

return M
