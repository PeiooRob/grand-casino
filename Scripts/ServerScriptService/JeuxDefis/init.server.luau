-- JeuxDefis : nouveaux jeux du Neon District (etape 7). Base commune + jeux enregistres dans JEUX.
--  * le serveur decide de tout : parametres, chronometrage, score, recompense (aucune mise, rater ne coute rien)
--  * difficulte choisie avant la partie (x0.6 a x2), bonus de serie de victoires (x1.2 a x2)
--  * recompenses via Recompenses (plafond horaire de l'arcade), statistiques, records, classements, missions
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local CFG = require(RS:WaitForChild("CasinoConfig"))
local Profils = require(script.Parent:WaitForChild("Profils"))
local Recompenses = require(script.Parent:WaitForChild("Recompenses"))
local Statistiques = require(script.Parent:WaitForChild("Statistiques"))
local D = CFG.DEFIS

local remotes = RS:FindFirstChild("DefisRemotes") or Instance.new("Folder")
remotes.Name = "DefisRemotes"; remotes.Parent = RS
local function remote(c, n) local r = remotes:FindFirstChild(n) or Instance.new(c); r.Name = n; r.Parent = remotes; return r end
local RE_Ouvrir = remote("RemoteEvent", "Ouvrir")
local RF_Commencer = remote("RemoteFunction", "Commencer")
local RE_Action = remote("RemoteEvent", "Action")
local RE_Etat = remote("RemoteEvent", "Etat")
local RE_Quitter = remote("RemoteEvent", "Quitter")

local sessions = {}
local gainsSimules = false   -- Studio uniquement (TestDefis) : calcule la recompense sans la verser ni toucher au profil
local vieTest = 1            -- Studio uniquement (TestDefis) : allonge la duree de vie des objets de Credit Rush pour tester a la souris
local function maintenant() return workspace:GetServerTimeNow() end

local function geler(player, gel)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	if gel then
		if player:GetAttribute("DefiWS") == nil then player:SetAttribute("DefiWS", hum.WalkSpeed); player:SetAttribute("DefiJP", hum.JumpPower); player:SetAttribute("DefiJH", hum.JumpHeight) end
		hum.WalkSpeed = 0; hum.JumpPower = 0; hum.JumpHeight = 0
	else
		local ws = player:GetAttribute("DefiWS")
		if ws ~= nil then
			hum.WalkSpeed = ws; hum.JumpPower = player:GetAttribute("DefiJP") or 50; hum.JumpHeight = player:GetAttribute("DefiJH") or 7.2
			player:SetAttribute("DefiWS", nil); player:SetAttribute("DefiJP", nil); player:SetAttribute("DefiJH", nil)
		end
	end
end

local function envoyer(s, data) data.jeu = s.jeu; if s.player.Parent then RE_Etat:FireClient(s.player, data) end end

-- fin de partie commune : score -> recompense
local function terminer(s, victoire, abandon)
	if s.fini then return end
	s.fini = true
	sessions[s.player] = nil
	local diff = D.DIFFICULTES[s.diff] or D.DIFFICULTES[3]
	local d = Profils.Donnees(s.player)
	local stats = d and d.Stats or {}
	local j = stats.Jeux and stats.Jeux[s.jeu] or {}
	local serieAvant = j.serie or 0
	local ancienRecord = j.rec or 0
	local ratio = math.clamp(s.score / math.max(s.scoreMax, 1), 0, 1)
	local multSerie = victoire and CFG.MultSerie(serieAvant) or 1
	local multNeon = 1
	pcall(function() multNeon = require(script.Parent:WaitForChild("Evenements")).MultCreditsNeon() end)
	-- Economie V2 : l'heure neon n'est plus appliquee ici (elle etait souvent annulee par le maximum de categorie) :
	-- elle est transmise a Recompenses.Donner qui l'applique APRES ce maximum, avant le rendement et le plafond de securite.
	local credits = abandon and 0 or math.floor(D.BASE_CREDITS * ratio * diff.mult * multSerie + 0.5)
	local xp = math.floor(credits * D.XP_PAR_CREDIT + 0.5)
	local defi = s.diff >= 3 and s.diff <= 4
	local donne, xpDonne = 0, 0
	if gainsSimules then
		donne, xpDonne = credits, xp
	elseif credits > 0 then
		local ok, a, b = pcall(Recompenses.Donner, s.player, credits, xp, "arcade:" .. s.jeu .. (defi and ":defi" or ""), { bonus = multNeon })
		if ok then donne, xpDonne = a or 0, b or 0 end
	end
	if not abandon and not gainsSimules then pcall(Statistiques.FinPartie, s.player, s.jeu, victoire, s.score, defi) end
	-- XP des compagnons equipes (partie validee par le systeme des compagnons : duree, identifiant unique, delai)
	if not abandon and not gainsSimules then pcall(function()
		local sig = game.ServerStorage:FindFirstChild("CompagnonsGagnerXP")
		if sig then sig:Fire(s.player, { id = s.id, jeu = s.jeu, victoire = victoire == true, record = (s.score > ancienRecord and ancienRecord > 0), duree = os.clock() - (s.debut or os.clock()) }) end
	end) end
	geler(s.player, false)
	envoyer(s, { type = "fin", victoire = victoire, abandon = abandon, score = s.score, scoreMax = s.scoreMax, record = math.max(ancienRecord, s.score), nouveauRecord = (s.score > ancienRecord and ancienRecord > 0),
		credits = donne, xp = xpDonne, multSerie = multSerie, serie = victoire and (serieAvant + 1) or 0, difficulte = diff.nom })
end

-- ===================== JEUX =====================
local JEUX = {}

-- REACTOR : arreter le curseur dans la zone parfaite, 10 manches, 3 erreurs
JEUX.reactor = {
	titre = "Reactor",
	demarrer = function(s)
		local R = D.REACTOR
		s.scoreMax = R.manches * 100
		s.erreurs, s.manche = 0, 0
		local function position(m, t)
			local u = ((t - m.t0) * m.vitesse * 2 + m.phase * 2) % 2
			local p = (u <= 1) and u or (2 - u)
			return (m.sens == -1) and (1 - p) or p
		end
		s.position = position
		local function manche()
			if s.fini then return end
			s.manche += 1
			local k = s.manche - 1
			local m = {
				n = s.manche,
				vitesse = R.vitesse[s.diff] * (1 + R.acceleration * k),
				demi = R.demiZone[s.diff] * (R.retrecissement ^ k),
				centre = s.rnd:NextNumber(0.2, 0.8),
				phase = s.rnd:NextNumber(0, 1),
				sens = (R.inversion[s.diff] and s.rnd:NextNumber() < 0.5) and -1 or 1,
				t0 = maintenant() + 0.9,
			}
			m.limite = m.t0 + math.max(3 / m.vitesse, 3.5)
			s.m = m
			envoyer(s, { type = "manche", manche = m.n, total = R.manches, vitesse = m.vitesse, demi = m.demi, centre = m.centre, phase = m.phase, sens = m.sens, t0 = m.t0, limite = m.limite, score = s.score, erreurs = s.erreurs, erreursMax = R.erreursMax })
			local id = m
			task.delay(m.limite - maintenant() + 0.05, function()
				if s.m == id and not id.repondu and not s.fini then
					id.repondu = true
					s.erreurs += 1
					envoyer(s, { type = "resultat", ok = false, points = 0, message = "TROP TARD", score = s.score, erreurs = s.erreurs })
					s.suite()
				end
			end)
		end
		s.suite = function()
			task.delay(0.9, function()
				if s.fini then return end
				if s.erreurs >= D.REACTOR.erreursMax then terminer(s, false) return end
				if s.manche >= D.REACTOR.manches then terminer(s, true) return end
				manche()
			end)
		end
		manche()
	end,
	action = function(s, data)
		local m = s.m
		if not m or m.repondu or type(data) ~= "table" or data.manche ~= m.n then return end
		local ping = math.clamp(s.player:GetNetworkPing(), 0, 0.3)
		local t = maintenant() - ping
		if t < m.t0 - 0.05 then return end   -- avant le depart : ignore
		m.repondu = true
		local p = s.position(m, t)
		local dist = math.abs(p - m.centre)
		local ok = dist <= m.demi
		local pts = 0
		local msg = "RATÉ"
		if ok then
			pts = math.floor(50 + 50 * (1 - dist / m.demi) + 0.5)
			msg = (pts >= 90) and "PARFAIT" or ((pts >= 70) and "TRÈS BIEN" or "BIEN")
		else s.erreurs += 1 end
		s.score += pts
		envoyer(s, { type = "resultat", ok = ok, points = pts, message = msg, position = p, score = s.score, erreurs = s.erreurs })
		s.suite()
	end,
}

-- MEMORY HEIST : rejouer le code du coffre (grille de 9), le code s'allonge a chaque reussite
JEUX.heist = {
	titre = "Memory Heist",
	demarrer = function(s)
		local H = D.HEIST
		s.scoreMax = 0
		for r = 0, H.manches - 1 do s.scoreMax += 50 + 8 * (H.depart[s.diff] + r) end
		s.erreurs, s.manche, s.reussites = 0, 0, 0
		local function manche()
			if s.fini then return end
			s.manche += 1
			local long = H.depart[s.diff] + s.reussites
			local seq, prec = {}, nil
			for i = 1, long do
				local c
				repeat c = s.rnd:NextInteger(1, 9) until c ~= prec
				seq[i] = c; prec = c
			end
			-- affichage : la sequence, avec des leurres rouges en Extreme et Cauchemar
			local aff = {}
			for i, c in ipairs(seq) do
				aff[#aff + 1] = { cell = c }
				if H.leurres[s.diff] and i < long and s.rnd:NextNumber() < 0.34 then aff[#aff + 1] = { cell = s.rnd:NextInteger(1, 9), leurre = true } end
			end
			local inter = H.intervalle[s.diff]
			local t0 = maintenant() + 1.0
			local saisie = t0 + #aff * inter + 0.35
			local m = { n = s.manche, seq = seq, pos = 0, saisie = saisie, limite = saisie + long * H.tempsParAppui + 3, dernier = 0, long = long }
			s.m = m
			envoyer(s, { type = "heist_montre", manche = m.n, total = H.manches, affichage = aff, intervalle = inter, t0 = t0, saisie = saisie, limite = m.limite,
				cache = H.cache[s.diff], longueur = long, score = s.score, erreurs = s.erreurs, erreursMax = H.erreursMax })
			task.delay(m.limite - maintenant() + 0.05, function()
				if s.m == m and not m.fini and not s.fini then
					m.fini = true; s.erreurs += 1
					envoyer(s, { type = "resultat", ok = false, points = 0, message = "TEMPS ÉCOULÉ", bonne = seq, score = s.score, erreurs = s.erreurs })
					s.suite()
				end
			end)
		end
		s.suite = function()
			task.delay(1.4, function()
				if s.fini then return end
				if s.erreurs >= D.HEIST.erreursMax then terminer(s, false) return end
				if s.manche >= D.HEIST.manches then terminer(s, true) return end
				manche()
			end)
		end
		manche()
	end,
	action = function(s, data)
		local m = s.m
		if not m or m.fini or type(data) ~= "table" or data.manche ~= m.n then return end
		local t = maintenant()
		if t < m.saisie - 0.15 then return end            -- pendant l'affichage : ignore
		if t - m.dernier < 0.1 then return end             -- appuis trop rapides pour un humain
		local cell = tonumber(data.cell)
		if not cell or cell < 1 or cell > 9 then return end
		m.dernier = t
		m.pos += 1
		if cell == m.seq[m.pos] then
			envoyer(s, { type = "heist_clic", ok = true, cell = cell, pos = m.pos, longueur = m.long })
			if m.pos == #m.seq then
				m.fini = true
				local pts = 50 + 8 * m.long
				s.score += pts; s.reussites += 1
				envoyer(s, { type = "resultat", ok = true, points = pts, message = "COFFRE OUVERT", score = s.score, erreurs = s.erreurs })
				s.suite()
			end
		else
			m.fini = true; s.erreurs += 1
			envoyer(s, { type = "heist_clic", ok = false, cell = cell, pos = m.pos })
			envoyer(s, { type = "resultat", ok = false, points = 0, message = "MAUVAIS CODE", bonne = m.seq, score = s.score, erreurs = s.erreurs })
			s.suite()
		end
	end,
}

-- HIGH VOLTAGE : frapper seulement sur le vrai signal (eclair vert "GO"), ignorer les pieges
JEUX.voltage = {
	titre = "High Voltage",
	demarrer = function(s)
		local VV = D.VOLTAGE
		s.erreurs, s.tour = 0, 0
		-- plan des 15 signaux (vrais ou pieges) decide d'avance cote serveur
		s.plan = {}
		s.scoreMax = 0
		for i = 1, VV.signaux do
			local piege = i > 1 and s.rnd:NextNumber() < VV.pieges[s.diff]
			local style = "vrai"
			if piege then
				local choix = { "rouge", "orange" }
				if s.diff >= 3 then table.insert(choix, "stopvert") end
				if s.diff >= 4 then table.insert(choix, "fauxsymbole") end
				style = choix[s.rnd:NextInteger(1, #choix)]
			end
			s.plan[i] = style
			s.scoreMax += piege and 20 or 100
		end
		local function tour()
			if s.fini then return end
			s.tour += 1
			local phase = (s.tour <= 5) and 1 or ((s.tour <= 10) and 2 or 3)
			local style = s.plan[s.tour]
			local attente = s.rnd:NextNumber(0.9, 2.6) / (1 + 0.15 * (phase - 1))
			local m = { n = s.tour, style = style, piege = style ~= "vrai", phase = phase, debut = maintenant() }
			s.m = m
			envoyer(s, { type = "volt_attente", tour = m.n, total = VV.signaux, phase = phase, score = s.score, erreurs = s.erreurs, erreursMax = VV.erreursMax })
			task.delay(attente, function()
				if s.m ~= m or m.fini or s.fini then return end
				m.signal = maintenant()
				m.fenetre = VV.fenetre[s.diff] * VV.phase[phase]
				envoyer(s, { type = "volt_signal", tour = m.n, style = style })
				task.delay(m.fenetre + 0.15, function()
					if s.m ~= m or m.fini or s.fini then return end
					m.fini = true
					if m.piege then
						s.score += 20
						envoyer(s, { type = "resultat", ok = true, points = 20, message = "PIÈGE ÉVITÉ", score = s.score, erreurs = s.erreurs })
					else
						s.erreurs += 1
						envoyer(s, { type = "resultat", ok = false, points = 0, message = "TROP LENT", score = s.score, erreurs = s.erreurs })
					end
					s.suite()
				end)
			end)
		end
		s.suite = function()
			task.delay(0.9, function()
				if s.fini then return end
				if s.erreurs >= D.VOLTAGE.erreursMax then terminer(s, false) return end
				if s.tour >= D.VOLTAGE.signaux then terminer(s, true) return end
				tour()
			end)
		end
		tour()
	end,
	action = function(s, data)
		local m = s.m
		if not m or m.fini or type(data) ~= "table" or data.tour ~= m.n then return end
		local VV = D.VOLTAGE
		local ping = math.clamp(s.player:GetNetworkPing(), 0, 0.3)
		local recu = maintenant()
		m.fini = true
		if not m.signal then
			s.erreurs += 1
			envoyer(s, { type = "resultat", ok = false, points = 0, message = "TROP TÔT", score = s.score, erreurs = s.erreurs })
		elseif m.piege then
			s.erreurs += 1
			envoyer(s, { type = "resultat", ok = false, points = 0, message = "PIÈGE !", score = s.score, erreurs = s.erreurs })
		else
			local reaction = math.max(0, recu - m.signal - 2 * ping)
			if reaction < VV.reactionMin then
				s.erreurs += 1
				envoyer(s, { type = "resultat", ok = false, points = 0, message = "ANTICIPÉ", score = s.score, erreurs = s.erreurs })
			else
				local pts = math.clamp(100 - math.floor((reaction - 0.18) * 150), 30, 100)
				s.score += pts
				envoyer(s, { type = "resultat", ok = true, points = pts, message = ("%d ms"):format(math.floor(reaction * 1000)), score = s.score, erreurs = s.erreurs })
			end
		end
		s.suite()
	end,
}

-- NEON BEAT : jeu de rythme (4 colonnes). La partition est generee et jugee par le serveur.
JEUX.beat = {
	titre = "Neon Beat",
	demarrer = function(s)
		local B = D.BEAT
		local n, bpm = B.notes[s.diff], B.bpm[s.diff]
		local temps = 60 / bpm
		local t0 = maintenant() + 3.0
		s.notes = {}
		local t, prec = t0, 0
		while #s.notes < n do
			local lane
			repeat lane = s.rnd:NextInteger(1, 4) until lane ~= prec or s.rnd:NextNumber() < 0.15
			prec = lane
			s.notes[#s.notes + 1] = { t = t, lane = lane }
			if #s.notes < n and s.rnd:NextNumber() < B.accords[s.diff] then
				local l2 = (lane % 4) + 1
				s.notes[#s.notes + 1] = { t = t, lane = l2 }
			end
			t += (s.rnd:NextNumber() < B.demiTemps[s.diff]) and temps / 2 or temps
		end
		s.scoreMax = 0
		for i = 1, #s.notes do s.scoreMax += math.floor(100 * (1 + math.min(i - 1, 50) / 50)) end
		s.combo, s.energie, s.juges, s.parfaits = 0, 100, 0, 0
		local liste = {}
		for i, nt in ipairs(s.notes) do liste[i] = { t = nt.t, lane = nt.lane } end
		envoyer(s, { type = "beat_debut", notes = liste, approche = B.approche[s.diff], bpm = bpm, t0 = t0, fin = t + 1 })
		-- balayage des notes manquees
		task.spawn(function()
			while not s.fini do
				local now = maintenant()
				for i, nt in ipairs(s.notes) do
					if not nt.jugee and now > nt.t + B.fenetre.ok + 0.05 then
						nt.jugee = true; s.juges += 1
						s.combo = 0; s.energie = math.max(0, s.energie - B.energie.rate)
						envoyer(s, { type = "beat_juge", index = i, jugement = "RATÉ", points = 0, score = s.score, combo = 0, energie = s.energie })
					end
				end
				if s.energie <= 0 then terminer(s, false) return end
				if s.juges >= #s.notes then terminer(s, (s.parfaits + 0) >= 0 and s.energie > 0) return end
				task.wait(0.05)
			end
		end)
	end,
	action = function(s, data)
		if type(data) ~= "table" then return end
		local lane = tonumber(data.lane)
		if not lane or lane < 1 or lane > 4 then return end
		local B = D.BEAT
		local ping = math.clamp(s.player:GetNetworkPing(), 0, 0.3)
		local t = maintenant() - ping
		local meilleur, ecart = nil, 1e9
		for i, nt in ipairs(s.notes) do
			if not nt.jugee and nt.lane == lane then
				local d = math.abs(t - nt.t)
				if d < ecart then meilleur, ecart = i, d end
				if nt.t > t + 0.5 then break end
			end
		end
		if not meilleur or ecart > B.fenetre.ok then
			-- appui dans le vide : casse le combo seulement
			s.combo = 0
			envoyer(s, { type = "beat_vide", lane = lane, combo = 0 })
			return
		end
		local nt = s.notes[meilleur]
		nt.jugee = true; s.juges += 1
		local base, j = 30, "OK"
		if ecart <= B.fenetre.parfait then base, j = 100, "PARFAIT"; s.parfaits += 1 elseif ecart <= B.fenetre.bien then base, j = 60, "BIEN" end
		s.combo += 1
		local pts = math.floor(base * (1 + math.min(s.combo - 1, 50) / 50))
		s.score += pts
		s.energie = math.min(100, s.energie + B.energie.gain)
		envoyer(s, { type = "beat_juge", index = meilleur, jugement = j, points = pts, score = s.score, combo = s.combo, energie = s.energie })
	end,
}

-- NEON DRIFT : course a 3 voies. Le serveur genere le parcours et verifie la voie du joueur a chaque obstacle.
JEUX.drift = {
	titre = "Neon Drift",
	demarrer = function(s)
		local R = D.DRIFT
		local t = maintenant() + 3.0
		local inter = R.intervalle[s.diff]
		s.obs, s.scoreMax = {}, 0
		for i = 1, R.obstacles[s.diff] do
			local libres = { 1, 2, 3 }
			local bloque = {}
			local nb = (s.rnd:NextNumber() < R.double[s.diff]) and 2 or 1
			for k = 1, nb do local jj = s.rnd:NextInteger(1, #libres); bloque[#bloque + 1] = table.remove(libres, jj) end
			local boost = (s.rnd:NextNumber() < R.boost) and libres[s.rnd:NextInteger(1, #libres)] or 0
			s.obs[i] = { t = t, bloque = bloque, boost = boost }
			s.scoreMax += math.floor(20 * (1 + i / 40)) + ((boost > 0) and 50 or 0)
			t += inter
			inter = math.max(R.intervalleMin[s.diff], inter * R.acceleration)
		end
		s.voies = { { t = -1e9, voie = 2 } }
		s.crashs, s.passes = 0, 0
		local liste = {}
		for i, o in ipairs(s.obs) do liste[i] = { t = o.t, b = { table.find(o.bloque, 1) ~= nil, table.find(o.bloque, 2) ~= nil, table.find(o.bloque, 3) ~= nil }, boost = (o.boost > 0) and o.boost or nil } end
		envoyer(s, { type = "drift_debut", rangs = liste, approche = R.approche[s.diff], boucliers = R.crashsMax })
		task.spawn(function()
			local i = 1
			while not s.fini and i <= #s.obs do
				local o = s.obs[i]
				local attente = o.t + 0.12 - maintenant()
				if attente > 0 then task.wait(attente) end
				if s.fini then return end
				local v = 2
				for _, h in ipairs(s.voies) do if h.t <= o.t then v = h.voie else break end end
				if table.find(o.bloque, v) then
					s.crashs += 1
					envoyer(s, { type = "drift_choc", index = i, voie = v, boucliers = R.crashsMax - s.crashs, score = s.score })
					if s.crashs >= R.crashsMax then terminer(s, false) return end
				else
					local pts = math.floor(20 * (1 + i / 40))
					local b = (o.boost > 0 and o.boost == v)
					if b then pts += 50 end
					s.score += pts; s.passes += 1
					envoyer(s, { type = "drift_ok", index = i, points = pts, boost = b, score = s.score })
				end
				i += 1
			end
			if not s.fini then terminer(s, true) end
		end)
	end,
	action = function(s, data)
		if type(data) ~= "table" then return end
		local v = tonumber(data.voie)
		if not v or v < 1 or v > 3 or v ~= math.floor(v) then return end
		local der = s.voies[#s.voies]
		if der.voie == v or math.abs(v - der.voie) > 1 then return end
		local ping = math.clamp(s.player:GetNetworkPing(), 0, 0.25)
		s.voies[#s.voies + 1] = { t = math.max(der.t, maintenant() - ping), voie = v }
	end,
}


-- CYBER MOTO : tunnel a 5 voies. Murs (se placer dans l'ouverture), lasers au sol (sauter), lasers en hauteur (se baisser).
JEUX.moto = {
	titre = "Cyber Moto",
	demarrer = function(s)
		local R = D.MOTO
		local t = maintenant() + 3.0
		local inter = R.intervalle[s.diff]
		s.obs, s.scoreMax = {}, 0
		local prec = 3
		for i = 1, R.obstacles[s.diff] do
			local o = { t = t }
			local r = s.rnd:NextNumber()
			local laser = r < R.lasers[s.diff]
			local combo = (not laser) and s.rnd:NextNumber() < R.combos[s.diff]
			if laser then
				o.laser = (s.rnd:NextNumber() < 0.5) and "sol" or "haut"
			else
				-- mur avec une ouverture, jamais trop loin de la precedente (atteignable)
				local w = R.ouverture[s.diff]
				local g0 = math.clamp(prec + s.rnd:NextInteger(-2, 2), 1, 6 - w)
				o.ouverture = { g0, g0 + w - 1 }
				prec = g0
				if combo then o.laser = (s.rnd:NextNumber() < 0.5) and "sol" or "haut" end
			end
			s.obs[i] = o
			s.scoreMax += math.floor((25 + (o.ouverture and o.laser and 15 or 0)) * (1 + math.min(i - 1, 20) / 20))
			t += inter
			inter = math.max(R.intervalleMin[s.diff], inter * R.acceleration)
		end
		s.voies = { { t = -1e9, voie = 3 } }
		s.sauts, s.baisses = {}, {}
		s.vies, s.serieStyle = R.vies, 0
		local liste = {}
		for i, o in ipairs(s.obs) do liste[i] = { t = o.t, laser = o.laser, g = o.ouverture and o.ouverture[1] or 0, d = o.ouverture and o.ouverture[2] or 0 } end
		envoyer(s, { type = "moto_debut", obstacles = liste, approche = R.approche[s.diff], vies = R.vies })
		task.spawn(function()
			local i = 1
			while not s.fini and i <= #s.obs do
				local o = s.obs[i]
				local attente = o.t + 0.12 - maintenant()
				if attente > 0 then task.wait(attente) end
				if s.fini then return end
				local v = 3
				for _, h in ipairs(s.voies) do if h.t <= o.t then v = h.voie else break end end
				local function geste(liste) for _, g in ipairs(liste) do if g <= o.t + 0.05 and g >= o.t - R.fenetreGeste then return true end end return false end
				local raison = nil
				if o.ouverture and (v < o.ouverture[1] or v > o.ouverture[2]) then raison = "MUR" end
				if not raison and o.laser == "sol" and not geste(s.sauts) then raison = "LASER AU SOL" end
				if not raison and o.laser == "haut" and not geste(s.baisses) then raison = "LASER EN HAUTEUR" end
				if raison then
					s.vies -= 1; s.serieStyle = 0
					envoyer(s, { type = "moto_choc", index = i, raison = raison, vies = s.vies, score = s.score })
					if s.vies <= 0 then terminer(s, false) return end
				else
					s.serieStyle += 1
					local pts = math.floor((25 + (o.ouverture and o.laser and 15 or 0)) * (1 + math.min(i - 1, 20) / 20))
					s.score += pts
					envoyer(s, { type = "moto_ok", index = i, points = pts, style = s.serieStyle, score = s.score })
				end
				i += 1
			end
			if not s.fini then terminer(s, true) end
		end)
	end,
	action = function(s, data)
		if type(data) ~= "table" then return end
		local ping = math.clamp(s.player:GetNetworkPing(), 0, 0.25)
		local t = maintenant() - ping
		if data.voie then
			local v = tonumber(data.voie)
			local der = s.voies[#s.voies]
			if not v or v < 1 or v > 5 or v ~= math.floor(v) or v == der.voie or math.abs(v - der.voie) > 1 then return end
			s.voies[#s.voies + 1] = { t = math.max(der.t, t), voie = v }
		elseif data.geste == "saut" or data.geste == "baisse" then
			local l = (data.geste == "saut") and s.sauts or s.baisses
			if #l > 0 and t - l[#l] < 0.35 then return end   -- pas de geste en rafale
			l[#l + 1] = t
		end
	end,
}

-- HACK THE GRID : relier la source (gauche) a la cible (droite) en tournant des tuiles. Grille et solution cote serveur.
-- Connexions en bits : N = 1, E = 2, S = 4, O = 8. Rotation horaire : N -> E -> S -> O.
local function rotMasque(m) return bit32.band(bit32.bor(bit32.lshift(m, 1), bit32.rshift(m, 3)), 15) end
local OPP = { [1] = 4, [2] = 8, [4] = 1, [8] = 2 }
local DIRS = { { 1, -1, 0 }, { 2, 0, 1 }, { 4, 1, 0 }, { 8, 0, -1 } }   -- bit, dligne, dcolonne
local function alimentees(g)
	local n = g.n
	local vus, file = {}, {}
	local src = (g.ls - 1) * n + 1
	if bit32.band(g.m[src], 8) == 0 then return vus end
	vus[src] = true; file[1] = src
	while #file > 0 do
		local k = table.remove(file, 1)
		local r, c = math.floor((k - 1) / n) + 1, (k - 1) % n + 1
		for _, d in ipairs(DIRS) do
			if bit32.band(g.m[k], d[1]) ~= 0 then
				local r2, c2 = r + d[2], c + d[3]
				if r2 >= 1 and r2 <= n and c2 >= 1 and c2 <= n then
					local k2 = (r2 - 1) * n + c2
					if not vus[k2] and bit32.band(g.m[k2], OPP[d[1]]) ~= 0 then vus[k2] = true; file[#file + 1] = k2 end
				end
			end
		end
	end
	return vus
end
local function genererGrille(rnd, n, nbVirus)
	-- chemin aleatoire : plus court chemin sur des poids aleatoires
	local poids = {}
	for k = 1, n * n do poids[k] = rnd:NextNumber(1, 10) end
	local ls, lt = rnd:NextInteger(1, n), rnd:NextInteger(1, n)
	local src, dst = (ls - 1) * n + 1, (lt - 1) * n + n
	local dist, prec, faits = {}, {}, {}
	for k = 1, n * n do dist[k] = math.huge end
	dist[src] = 0
	for _ = 1, n * n do
		local u, best = nil, math.huge
		for k = 1, n * n do if not faits[k] and dist[k] < best then u, best = k, dist[k] end end
		if not u then break end
		faits[u] = true
		local r, c = math.floor((u - 1) / n) + 1, (u - 1) % n + 1
		for _, d in ipairs(DIRS) do
			local r2, c2 = r + d[2], c + d[3]
			if r2 >= 1 and r2 <= n and c2 >= 1 and c2 <= n then
				local v = (r2 - 1) * n + c2
				if dist[u] + poids[v] < dist[v] then dist[v] = dist[u] + poids[v]; prec[v] = u end
			end
		end
	end
	local chemin, k = {}, dst
	while k do table.insert(chemin, 1, k); k = prec[k] end
	local sol, surChemin = {}, {}
	for i, cell in ipairs(chemin) do
		surChemin[cell] = true
		local m = 0
		local voisins = { chemin[i - 1], chemin[i + 1] }
		if i == 1 then m = bit32.bor(m, 8) end
		if i == #chemin then m = bit32.bor(m, 2) end
		local r, c = math.floor((cell - 1) / n) + 1, (cell - 1) % n + 1
		for _, v in pairs(voisins) do
			if v then
				local r2, c2 = math.floor((v - 1) / n) + 1, (v - 1) % n + 1
				for _, d in ipairs(DIRS) do if r + d[2] == r2 and c + d[3] == c2 then m = bit32.bor(m, d[1]) end end
			end
		end
		sol[cell] = m
	end
	local TYPES = { 3, 5, 7, 1, 3, 5 }   -- angles, droites, T, bouts
	local g = { n = n, ls = ls, lt = lt, m = {}, virus = {} }
	for cell = 1, n * n do
		local m = sol[cell] or TYPES[rnd:NextInteger(1, #TYPES)]
		for _ = 1, rnd:NextInteger(0, 3) do m = rotMasque(m) end
		g.m[cell] = m
	end
	local candidats = {}
	for cell = 1, n * n do if not surChemin[cell] then candidats[#candidats + 1] = cell end end
	for _ = 1, math.min(nbVirus, #candidats) do local i = rnd:NextInteger(1, #candidats); g.virus[table.remove(candidats, i)] = true end
	-- deja resolue par hasard ? on retourne la source
	local a = alimentees(g)
	if a[dst] and bit32.band(g.m[dst], 2) ~= 0 then g.m[src] = rotMasque(g.m[src]) end
	g.dst = dst
	return g
end
JEUX.hack = {
	titre = "Hack the Grid",
	demarrer = function(s)
		local H = D.HACK
		s.scoreMax = H.grilles * (H.temps[s.diff] * 10 + 100)
		s.grille, s.rotations = 0, 0
		local function suivante()
			if s.fini then return end
			s.grille += 1
			local g = genererGrille(s.rnd, H.taille[s.diff], H.virus[s.diff])
			g.fin = maintenant() + H.temps[s.diff]
			g.rotations = 0
			s.g = g
			local virus = {}
			for k in pairs(g.virus) do virus[#virus + 1] = k end
			local a = alimentees(g)
			local al = {} for k in pairs(a) do al[#al + 1] = k end
			envoyer(s, { type = "hack_grille", numero = s.grille, total = H.grilles, n = g.n, masques = g.m, source = g.ls, cible = g.lt, virus = virus, fin = g.fin, alimentees = al, score = s.score })
			local id = g
			task.delay(H.temps[s.diff] + 0.2, function()
				if s.g == id and not id.reussie and not s.fini then
					envoyer(s, { type = "hack_echec", numero = s.grille })
					terminer(s, false)
				end
			end)
		end
		s.suivante = suivante
		suivante()
	end,
	action = function(s, data)
		local g = s.g
		if not g or g.reussie or type(data) ~= "table" then return end
		local k = tonumber(data.tuile)
		if not k or k < 1 or k > g.n * g.n or k ~= math.floor(k) then return end
		if maintenant() > g.fin then return end
		g.m[k] = rotMasque(g.m[k]); g.rotations += 1
		local a = alimentees(g)
		-- virus alimente : penalite de temps (une fois par virus et par connexion)
		local alerte = false
		g.alerte = g.alerte or {}
		for v in pairs(g.virus) do
			if a[v] and not g.alerte[v] then g.alerte[v] = true; g.fin -= D.HACK.penaliteVirus; alerte = true elseif not a[v] then g.alerte[v] = nil end
		end
		local al = {} for c in pairs(a) do al[#al + 1] = c end
		local gagne = a[g.dst] and bit32.band(g.m[g.dst], 2) ~= 0
		envoyer(s, { type = "hack_maj", tuile = k, masque = g.m[k], alimentees = al, alerte = alerte, fin = g.fin })
		if gagne then
			g.reussie = true
			local reste = math.max(0, g.fin - maintenant())
			local bonus = math.max(0, 100 - math.max(0, g.rotations - g.n * 2) * 5)
			local pts = math.floor(reste * 10 + bonus)
			s.score += pts
			envoyer(s, { type = "hack_reussi", numero = s.grille, points = pts, score = s.score })
			if s.grille >= D.HACK.grilles then task.delay(1.2, function() if not s.fini then terminer(s, true) end end)
			else task.delay(1.5, function() s.suivante() end) end
		end
	end,
}

-- NEON HOCKEY : hockey sur coussin d'air. Physique sur le serveur (30 Hz), poussoirs limites en vitesse.
-- Table : x de -1 a 1, y de -1.6 (camp du joueur 1) a 1.6 (camp du joueur 2). Buts : |x| < 0.36.
local attenteHockey = nil
local function lancerMatch(m)
	local H = D.HOCKEY
	m.palet = { x = 0, y = 0, vx = 0, vy = 0 }
	m.p = { { x = 0, y = -1.25, cx = 0, cy = -1.25, vx = 0, vy = 0 }, { x = 0, y = 1.25, cx = 0, cy = 1.25, vx = 0, vy = 0 } }
	m.scores = { 0, 0 }
	m.debut = maintenant()
	local function engagement(versCamp)
		m.palet = { x = 0, y = 0, vx = (math.random() - 0.5) * 0.6, vy = (versCamp == 1) and -0.9 or 0.9 }
		m.pause = maintenant() + 1.2
	end
	engagement(math.random(1, 2))
	local function diffuser(extra)
		local etat = { type = "hockey_etat", bx = m.palet.x, by = m.palet.y, a1 = m.p[1].x, b1 = m.p[1].y, a2 = m.p[2].x, b2 = m.p[2].y, s1 = m.scores[1], s2 = m.scores[2] }
		if extra then for k, v in pairs(extra) do etat[k] = v end end
		for i = 1, 2 do local s = m.s[i]; if s and not s.fini then envoyer(s, etat) end end
	end
	local function finir(gagnant)
		m.fini = true
		for i = 1, 2 do
			local s = m.s[i]
			if s and not s.fini then s.score = m.scores[i]; terminer(s, gagnant == i) end
		end
	end
	task.spawn(function()
		local dt, compteur = 1 / 30, 0
		while not m.fini do
			task.wait(dt)
			for i = 1, 2 do if m.s[i] and m.s[i].fini and not m.fini then finir(3 - i) return end end
			-- ordinateur
			if m.ia then
				local q = m.p[2]
				local err = m.erreur
				local tx, ty
				if m.palet.y > 0 and m.palet.y > q.y - 0.05 then
					-- palet derriere le poussoir : on le contourne par le cote
					tx, ty = m.palet.x + ((m.palet.x > q.x) and -0.28 or 0.28), math.min(1.5, m.palet.y + 0.22)
				elseif m.palet.y > 0 then tx, ty = m.palet.x + err * math.sin(maintenant() * 3), math.max(0.15, m.palet.y + 0.12)
				else tx, ty = m.palet.x * 0.5, 1.2 end
				q.cx, q.cy = tx, ty
			end
			-- deplacement des poussoirs (vitesse limitee, chacun dans son camp)
			for i = 1, 2 do
				local q = m.p[i]
				local vmax = (i == 2 and m.ia) and m.vitesseIA or H.vitesseJoueur
				local dx, dy = q.cx - q.x, q.cy - q.y
				local d = math.sqrt(dx * dx + dy * dy)
				local pas = math.min(d, vmax * dt)
				local nx, ny = q.x, q.y
				if d > 1e-4 then nx, ny = q.x + dx / d * pas, q.y + dy / d * pas end
				nx = math.clamp(nx, -0.9, 0.9)
				if i == 1 then ny = math.clamp(ny, -1.5, -0.1) else ny = math.clamp(ny, 0.1, 1.5) end
				q.vx, q.vy = (nx - q.x) / dt, (ny - q.y) / dt
				q.x, q.y = nx, ny
			end
			-- palet
			local b = m.palet
			if maintenant() >= (m.pause or 0) then
				b.x += b.vx * dt; b.y += b.vy * dt
				b.vx *= H.frottement; b.vy *= H.frottement
				if b.x < -0.93 then b.x = -0.93; b.vx = math.abs(b.vx) elseif b.x > 0.93 then b.x = 0.93; b.vx = -math.abs(b.vx) end
				for i = 1, 2 do
					local q = m.p[i]
					local dx, dy = b.x - q.x, b.y - q.y
					local d = math.sqrt(dx * dx + dy * dy)
					if d < 0.17 and d > 1e-4 then
						local nx, ny = dx / d, dy / d
						b.x, b.y = q.x + nx * 0.17, q.y + ny * 0.17
						local rel = (b.vx - q.vx) * nx + (b.vy - q.vy) * ny
						if rel < 0 then b.vx -= 1.9 * rel * nx; b.vy -= 1.9 * rel * ny end
						b.vx += q.vx * 0.35; b.vy += q.vy * 0.35
					end
				end
				local v = math.sqrt(b.vx * b.vx + b.vy * b.vy)
				if v > H.vitessePaletMax then b.vx, b.vy = b.vx / v * H.vitessePaletMax, b.vy / v * H.vitessePaletMax end
				-- buts et bords
				if math.abs(b.y) > 1.53 then
					if math.abs(b.x) < 0.36 then
						local marqueur = (b.y > 0) and 1 or 2
						m.scores[marqueur] += 1
						diffuser({ but = marqueur })
						if m.scores[marqueur] >= H.buts then finir(marqueur) return end
						engagement(3 - marqueur)
					else
						b.y = (b.y > 0) and 1.53 or -1.53; b.vy = -b.vy
					end
				end
			end
			if maintenant() - m.debut > H.dureeMax then
				finir((m.scores[1] > m.scores[2]) and 1 or ((m.scores[2] > m.scores[1]) and 2 or 0)) return
			end
			-- palet immobile trop longtemps : remise en jeu
			if math.abs(b.vx) + math.abs(b.vy) < 0.08 and maintenant() >= (m.pause or 0) then
				m.immobile = (m.immobile or 0) + dt
				if m.immobile > 3 then m.immobile = 0; engagement((b.y < 0) and 1 or 2) end
			else m.immobile = 0 end
			compteur += 1
			if compteur % 2 == 0 then diffuser() end
		end
	end)
end
JEUX.hockey = {
	titre = "Neon Hockey",
	demarrer = function(s)
		local H = D.HOCKEY
		s.scoreMax = H.buts
		if s.diff == 5 then
			-- duel : on rejoint un joueur en attente, sinon on attend
			if attenteHockey and attenteHockey.s[1] ~= s and not attenteHockey.s[1].fini and attenteHockey.s[1].player.Parent then
				local m = attenteHockey; attenteHockey = nil
				m.s[2] = s; s.match = m; s.camp = 2
				for i = 1, 2 do envoyer(m.s[i], { type = "hockey_debut", camp = i, adversaire = m.s[3 - i].player.DisplayName, buts = H.buts }) end
				lancerMatch(m)
			else
				local m = { s = { s }, ia = false }
				s.match = m; s.camp = 1
				attenteHockey = m
				envoyer(s, { type = "hockey_attente", delai = H.attenteDuel })
				task.delay(H.attenteDuel, function()
					if attenteHockey == m and not s.fini then attenteHockey = nil; envoyer(s, { type = "hockey_personne" }); terminer(s, false, true) end
				end)
			end
			return
		end
		local m = { s = { s }, ia = true, vitesseIA = H.vitesseIA[s.diff], erreur = H.erreurIA[s.diff] }
		s.match = m; s.camp = 1
		envoyer(s, { type = "hockey_debut", camp = 1, adversaire = "L'ordinateur", buts = H.buts })
		lancerMatch(m)
	end,
	action = function(s, data)
		local m = s.match
		if not m or not m.p or type(data) ~= "table" then return end
		local x, y = tonumber(data.x), tonumber(data.y)
		if not x or not y or x ~= x or y ~= y then return end
		x, y = math.clamp(x, -1, 1), math.clamp(y, -1.6, 0)
		local q = m.p[s.camp]
		if s.camp == 2 then x, y = -x, -y end   -- le joueur 2 voit la table retournee
		q.cx, q.cy = x, y
	end,
}

-- CREDIT RUSH : des objets apparaissent sur un plateau 6 x 4, chacun demande son geste (clic, appui long,
-- glisser dans le sens de la fleche, double-clic) ; ne pas toucher les faux jetons. 45 s, combo jusqu'a x4.
-- Le serveur genere le programme, envoie chaque objet juste avant son apparition et verifie chaque geste.
local CreditRush = require(script:WaitForChild("CreditRush"))
JEUX.rush = {
	titre = "Credit Rush",
	demarrer = function(s)
		local C = D.RUSH
		local debut = maintenant() + C.compteARebours
		local Cgen = C
		if vieTest ~= 1 then
			Cgen = table.clone(C); Cgen.vie, Cgen.vieMin = {}, {}
			for i = 1, 4 do Cgen.vie[i] = C.vie[i] * vieTest; Cgen.vieMin[i] = C.vieMin[i] * vieTest end
		end
		local objets, fin = CreditRush.generer(Cgen, s.diff, s.rnd, debut)
		local parfait = CreditRush.scoreParfait(C, objets)
		local R = { objets = objets, parId = {}, debut = debut, fin = fin, serie = 0, envoye = 0, parfait = parfait }
		for _, o in ipairs(objets) do R.parId[o.id] = o end
		s.R = R
		s.scoreMax = math.max(1, math.floor(parfait * C.reference))
		R.objectif = math.floor(parfait * C.objectif[s.diff])
		envoyer(s, { type = "rush_debut", debut = debut, fin = fin, objectif = R.objectif, scoreMax = s.scoreMax, cols = C.cols, rangs = C.rangs, maintien = C.maintien, doubleClic = C.doubleClic })
		task.spawn(function()
			while not s.fini do
				local t = maintenant()
				-- objets envoyes 0,7 s avant leur apparition (le client les affiche a l'heure du serveur)
				local lot = {}
				while R.envoye < #objets and objets[R.envoye + 1].t0 <= t + 0.7 do
					R.envoye += 1
					local o = objets[R.envoye]
					lot[#lot + 1] = { id = o.id, type = o.type, case = o.case, t0 = o.t0, t1 = o.t1, dir = o.dir }
				end
				if #lot > 0 then envoyer(s, { type = "rush_objets", liste = lot }) end
				-- objets non attrapes : le combo est casse (les faux jetons, eux, disparaissent sans rien faire)
				local restants = false
				for i = 1, R.envoye do
					local o = objets[i]
					if not o.res then
						if t > o.t1 + 0.25 then
							o.res = "expire"
							if o.type ~= "piege" then R.serie = 0; envoyer(s, { type = "rush_rate", id = o.id, score = s.score }) end
						else restants = true end
					end
				end
				if t > fin + 0.3 and not restants and R.envoye >= #objets then
					terminer(s, s.score >= R.objectif)
					break
				end
				task.wait(0.1)
			end
		end)
	end,
	action = function(s, data)
		local R, C = s.R, D.RUSH
		if not R or type(data) ~= "table" or type(data.id) ~= "number" or type(data.g) ~= "string" then return end
		local o = R.parId[data.id]
		if not o or o.res then return end
		local ping = math.clamp(s.player:GetNetworkPing(), 0, 0.3)
		local t = maintenant() - ping
		-- objet pas encore (ou plus) a l'ecran, ou geste plus rapide qu'un reflexe humain : ignore
		if t < o.t0 + 0.05 or t > o.t1 + 0.2 then return end
		local g = data.g
		local function reussir()
			o.res = "ok"
			R.serie += 1
			local m = CreditRush.mult(C, R.serie)
			local pts = C.points[o.type] * m
			s.score += pts
			envoyer(s, { type = "rush_res", id = o.id, ok = true, points = pts, mult = m, serie = R.serie, score = s.score })
		end
		local function rater(msg)
			o.res = "rate"
			R.serie = 0
			envoyer(s, { type = "rush_res", id = o.id, ok = false, message = msg, mult = 1, serie = 0, score = s.score })
		end
		if o.type == "piege" then
			if g == "relache" then return end
			o.res = "piege"
			R.serie = 0
			s.score = math.max(0, s.score + C.points.piege)
			envoyer(s, { type = "rush_res", id = o.id, ok = false, piege = true, points = C.points.piege, message = "FAUX JETON !", mult = 1, serie = 0, score = s.score })
		elseif o.type == "piece" then
			if g == "clic" then reussir() elseif g == "glisse" then rater("CLIQUE !") end
		elseif o.type == "liasse" then
			if g == "glisse" then
				if data.dir == o.dir then reussir() else rater("MAUVAIS SENS") end
			end
		elseif o.type == "lingot" then
			if g == "appui" then o.appui = maintenant()
			elseif g == "relache" then o.appui = nil
			elseif g == "maintien" then
				-- la duree est mesuree par le serveur entre l'appui et la fin du maintien
				if o.appui and maintenant() - o.appui >= C.maintien - 0.12 then reussir() end
			elseif g == "glisse" then rater("RESTE APPUYÉ !") end
		elseif o.type == "diamant" then
			if g == "clic" then
				if o.tap and t - o.tap <= C.doubleClic + 0.1 then reussir() else o.tap = t end
			elseif g == "glisse" then rater("DOUBLE-CLIC !") end
		end
	end,
}

-- ===================== BASE COMMUNE =====================
local function bornePres(player, jeu)
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return false end
	for _, b in ipairs(CS:GetTagged("BorneDefi")) do
		if b:GetAttribute("Jeu") == jeu and (b.Position - hrp.Position).Magnitude < 14 then return true end
	end
	return false
end

RF_Commencer.OnServerInvoke = function(player, jeu, diff)
	if type(jeu) ~= "string" or not JEUX[jeu] then return { ok = false, erreur = "jeu" } end
	diff = tonumber(diff)
	if not diff or not (D.DIFFICULTES[diff] or (jeu == "hockey" and diff == 5)) then return { ok = false, erreur = "difficulte" } end
	if sessions[player] then return { ok = false, erreur = "deja" } end
	if not Profils.Donnees(player) then return { ok = false, erreur = "profil" } end
	if not bornePres(player, jeu) then return { ok = false, erreur = "loin" } end
	local s = { player = player, jeu = jeu, diff = diff, score = 0, scoreMax = 1, rnd = Random.new(), debut = os.clock(), id = game:GetService("HttpService"):GenerateGUID(false) }
	sessions[player] = s
	geler(player, true)
	task.defer(JEUX[jeu].demarrer, s)
	return { ok = true, jeu = jeu, diff = diff }
end

local derniere = {}
RE_Action.OnServerEvent:Connect(function(player, data)
	local s = sessions[player]
	if not s then return end
	if s.jeu == "rush" then
		-- Credit Rush : plusieurs objets peuvent etre touches presque en meme temps -> 25 gestes par seconde au plus
		local b = s.seau
		local t = os.clock()
		if not b or t - b.t0 >= 1 then b = { t0 = t, n = 0 }; s.seau = b end
		b.n += 1
		if b.n > 25 then return end
	else
		if os.clock() - (derniere[player] or 0) < ((s.jeu == "hockey") and 0.025 or 0.05) then return end
		derniere[player] = os.clock()
	end
	JEUX[s.jeu].action(s, data)
end)
RE_Quitter.OnServerEvent:Connect(function(player)
	local s = sessions[player]
	if s then terminer(s, false, true) end
end)

-- postes de jeu sur les bornes dediees
local function poste(body)
	local jeu = body:GetAttribute("Jeu")
	if not jeu or not JEUX[jeu] or body:FindFirstChild("PosteDefi") then return end
	local att = Instance.new("Attachment"); att.Name = "PosteDefi"; att.Position = Vector3.new(0, 2.9, -1.5); att.Parent = body
	local pp = Instance.new("ProximityPrompt")
	pp.ActionText = "Jouer"; pp.ObjectText = JEUX[jeu].titre; pp.KeyboardKeyCode = Enum.KeyCode.E; pp.HoldDuration = 0
	pp.MaxActivationDistance = 7; pp.RequiresLineOfSight = false; pp.Parent = att
	pp.Triggered:Connect(function(player)
		if sessions[player] then return end
		RE_Ouvrir:FireClient(player, jeu)
	end)
end
for _, b in ipairs(CS:GetTagged("BorneDefi")) do poste(b) end
CS:GetInstanceAddedSignal("BorneDefi"):Connect(poste)

local function nettoyer(player)
	local s = sessions[player]
	if s then s.fini = true; sessions[player] = nil end
	derniere[player] = nil
end
Players.PlayerRemoving:Connect(nettoyer)
Players.PlayerAdded:Connect(function(p) p.CharacterAdded:Connect(function() local s = sessions[p]; if s then terminer(s, false, true) end end) end)
-- passerelle de TEST (Studio uniquement)
if game:GetService("RunService"):IsStudio() then
	local bf = game.ServerStorage:FindFirstChild("TestDefis") or Instance.new("BindableFunction")
	bf.Name = "TestDefis"; bf.Parent = game.ServerStorage
	bf.OnInvoke = function(cmd, a)
		if cmd == "gainsSimules" then gainsSimules = (a == true); return true end
		if cmd == "vieTest" then vieTest = tonumber(a) or 1; return true end
		if cmd == "session" then
			local s = sessions[a]
			if not s then return nil end
			local r = { jeu = s.jeu, score = s.score, scoreMax = s.scoreMax, diff = s.diff }
			if s.R then r.objectif = s.R.objectif; r.nb = #s.R.objets; r.serie = s.R.serie; r.envoye = s.R.envoye end
			return r
		end
	end
end
print(("[Defis] %d borne(s) de nouveaux jeux"):format(#CS:GetTagged("BorneDefi")))
