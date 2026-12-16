--!nocheck
-- Ordonnanceur (ascenseurs option C, J2 D-77, J3) : logique PURE des cabines, des trajets et des cabines de transit.
-- J3 : previsions() (transit que prendra chaque depart annonce, pour l'eclairage anticipe K-54) ;
--      avatar non joueur dans le passage : reouvertures limitees puis action repousserPNJ (K-55).
-- Aucun appel a Roblox : le temps (now), les acces (peutAller) et les occupants (observer) sont fournis par
-- l'adaptateur AscenseursCabines. L'ordonnanceur renvoie des actions que l'adaptateur execute.
-- Il est teste seul dans Studio, en temps simule (essais unitaires et forte affluence).
--
-- Etats d'une cabine : repos (portes fermees, verrou solide) -> ouverture -> ouverte -> fermeture -> (depart) -> ...
-- Un trajet : vol (dans le transit) -> attente (cabine d'arrivee) -> placement (actions envoyees) -> fini.
local O = {}
O.__index = O

local function copie(t)
	local r = {}
	for k, v in pairs(t) do r[k] = v end
	return r
end

function O.cle(asc, niveau)
	return asc .. "_" .. niveau
end

function O.nouveau(cfg, peutAller)
	local self = setmetatable({}, O)
	self.cfg = cfg
	self.peutAller = peutAller -- function(id, etage) -> boolean
	self.cabines = {} -- [cle] = cabine
	self.joueurs = {} -- [id] = { cabine, entree, choix, derniere, changements, averti, antiBlocage, trajet }
	self.trajets = {} -- [n] = trajet
	self.nTrajet = 0
	self.transits = {} -- [asc] = { [index] = { libre, depuis } }
	self.actions = {}
	self.stats = { departs = 0, saturations = 0, paliers = 0, secours = 0, reouvertures = 0, repousses = 0, retours = 0, transitsMax = {}, crees = 0, retires = 0 }
	return self
end

function O:_act(a)
	table.insert(self.actions, a)
end

function O:prendreActions()
	local a = self.actions
	self.actions = {}
	return a
end

function O:_joueur(id)
	local j = self.joueurs[id]
	if not j then
		j = { changements = 0 }
		self.joueurs[id] = j
	end
	return j
end

-- ===== construction =====
function O:ajouterCabine(asc, niveau)
	local c = {
		cle = O.cle(asc, niveau), asc = asc, niveau = niveau, etat = "repos", t = 0,
		occupants = {}, nOcc = 0, seuil = false, seuilIds = {}, arrivants = 0,
		departA = nil, reouv = 0, appel = false, reserves = {}, ouvertMin = 0, ouverteDepuis = 0,
		versDepart = false, saturee = false, reouvPNJ = 0,
	}
	self.cabines[c.cle] = c
	self.transits[asc] = self.transits[asc] or {}
	return c
end

function O:ajouterTransit(asc, index, now)
	self.transits[asc] = self.transits[asc] or {}
	self.transits[asc][index] = { libre = true, depuis = now or 0 }
end

-- ===== cabines de transit (reserve dynamique) =====
function O:_compteTransits(asc)
	local total, libres = 0, 0
	for _, t in pairs(self.transits[asc]) do
		total += 1
		if t.libre then libres += 1 end
	end
	return total, libres
end

function O:_prendreTransit(asc, now)
	local pool = self.transits[asc]
	local meilleur
	for i, t in pairs(pool) do
		if t.libre and (not meilleur or i < meilleur) then meilleur = i end
	end
	if not meilleur then
		local total = self:_compteTransits(asc)
		if total >= self.cfg.TRANSIT_MAX then return nil end
		local i = 1
		while pool[i] do i += 1 end
		pool[i] = { libre = true, depuis = now }
		self.stats.crees += 1
		self:_act({ type = "creerTransit", asc = asc, index = i })
		meilleur = i
	end
	pool[meilleur].libre = false
	local total, libres = self:_compteTransits(asc)
	local occ = total - libres
	if occ > (self.stats.transitsMax[asc] or 0) then self.stats.transitsMax[asc] = occ end
	return meilleur
end

function O:_libererTransit(asc, index, now)
	local t = self.transits[asc] and self.transits[asc][index]
	if t and not t.libre then
		t.libre = true
		t.depuis = now
	end
end

function O:_libererReserves(c, now)
	for _, tr in pairs(c.reserves) do self:_libererTransit(c.asc, tr, now) end
	c.reserves = {}
end

-- ===== portes =====
function O:_ouvrir(c, now)
	c.etat = "ouverture"
	c.t = now
	c.versDepart = false
	c.saturee = false
	c.appel = false
	self:_act({ type = "portes", cle = c.cle, ouvrir = true })
end

function O:_fermer(c, now, versDepart)
	c.etat = "fermeture"
	c.t = now
	c.versDepart = versDepart
	self:_act({ type = "portes", cle = c.cle, ouvrir = false })
end

-- ===== occupants (fournis par l'adaptateur a chaque pas) =====
function O:_choisisseurs(c)
	local l = {}
	for id in pairs(c.occupants) do
		local j = self.joueurs[id]
		if j and j.choix then table.insert(l, id) end
	end
	table.sort(l)
	return l
end

function O:_verifierAnnonce(c, now)
	if #self:_choisisseurs(c) == 0 then
		c.departA = nil
		if c.etat == "fermeture" and c.versDepart then
			-- plus personne ne part : la fermeture est annulee, les portes se rouvrent
			self:_libererReserves(c, now)
			self:_ouvrir(c, now)
		end
	end
end

function O:_quitterCabine(id, now)
	local j = self.joueurs[id]
	if not j or not j.cabine then return end
	local c = self.cabines[j.cabine]
	j.cabine = nil
	j.choix = nil
	j.averti = false
	if c then
		c.occupants[id] = nil
		self:_verifierAnnonce(c, now)
	end
end

-- ids : joueurs dont la racine est DANS la cabine ; seuilIds : joueurs dans le seuil ;
-- seuilOccupe : vrai si un avatar (joueur ou non) touche le passage des portes.
function O:observer(cle, ids, seuilIds, seuilOccupe, now)
	local c = self.cabines[cle]
	if not c then return end
	local present = {}
	for _, id in ipairs(ids) do present[id] = true end
	for id in pairs(c.occupants) do
		if not present[id] then
			c.occupants[id] = nil
			self:_quitterCabine(id, now)
		end
	end
	for id in pairs(present) do
		if not c.occupants[id] then
			local j = self:_joueur(id)
			if j.cabine and j.cabine ~= cle then self:_quitterCabine(id, now) end
			c.occupants[id] = true
			j.cabine = cle
			j.entree = now
			j.averti = false
			j.changements = 0
		end
	end
	local n = 0
	for _ in pairs(c.occupants) do n += 1 end
	c.nOcc = n
	c.seuilIds = seuilIds or {}
	c.seuil = seuilOccupe or #c.seuilIds > 0
end

-- ===== demandes des joueurs =====
function O:appel(asc, niveau, now)
	local c = self.cabines[O.cle(asc, niveau)]
	if not c then return false end
	if c.etat == "repos" then
		self:_ouvrir(c, now)
	elseif c.etat == "ouverte" then
		c.ouverteDepuis = now
	else
		c.appel = true
	end
	return true
end

function O:choisir(id, etage, now)
	local cfg = self.cfg
	local j = self.joueurs[id]
	if not j or not j.cabine then return false, "hors_cabine" end
	if now - (j.derniere or -1e9) < cfg.DEMANDE_MIN then return false, "trop_rapide" end
	j.derniere = now
	if type(etage) ~= "number" or etage ~= etage or etage ~= math.floor(etage) or etage < 0 or etage > cfg.NIVEAU_MAX then
		return false, "invalide"
	end
	local c = self.cabines[j.cabine]
	if etage == c.niveau then return false, "meme_etage" end
	if j.choix == etage then return true, "deja" end
	if (j.changements or 0) >= cfg.CHANGEMENTS_MAX then return false, "limite" end
	if not self.peutAller(id, etage) then return false, "refus" end -- 1er controle des acces
	if not j.choix then
		local n = 0
		for oid in pairs(c.occupants) do
			local o = self.joueurs[oid]
			if oid ~= id and o and o.choix then n += 1 end
		end
		if n >= cfg.CAPACITE then return false, "complet" end
	end
	j.changements = (j.changements or 0) + 1
	j.choix = etage
	if not c.departA then
		-- l'annonce n'est jamais relancee par les choix suivants
		c.departA = now + cfg.ANNONCE
		self:_act({ type = "annonce", cle = c.cle, departA = c.departA })
	end
	return true, "ok"
end

function O:annuler(id, now)
	local j = self.joueurs[id]
	if not j or not j.cabine then return false, "hors_cabine" end
	if not j.choix then return false, "rien" end
	if now - (j.derniere or -1e9) < self.cfg.DEMANDE_MIN then return false, "trop_rapide" end
	j.derniere = now
	j.choix = nil
	self:_verifierAnnonce(self.cabines[j.cabine], now)
	return true, "ok"
end

-- mort, reinitialisation, deconnexion : rien ne reste reserve
function O:retirerJoueur(id, now)
	local j = self.joueurs[id]
	if j and j.cabine then self:_quitterCabine(id, now) end
	for _, c in pairs(self.cabines) do
		if c.occupants[id] then
			c.occupants[id] = nil
			c.nOcc = math.max(0, c.nOcc - 1)
		end
	end
	for _, tj in pairs(self.trajets) do
		for i = #tj.ids, 1, -1 do
			if tj.ids[i] == id then table.remove(tj.ids, i) end
		end
		if #tj.ids == 0 and (tj.etat == "vol" or tj.etat == "attente") then self:_finTrajet(tj, now) end
	end
	self.joueurs[id] = nil
end

-- ===== depart =====
-- destinations choisies dans une cabine, sans doublon, par ordre croissant (ordre stable des reservations)
function O:_destinations(c)
	local l = {}
	for _, id in ipairs(self:_choisisseurs(c)) do
		local d = self.joueurs[id].choix
		if not table.find(l, d) then table.insert(l, d) end
	end
	table.sort(l)
	return l
end

function O:_reserverPour(c, choisisseurs, now)
	local dests = self:_destinations(c)
	local total, libres = self:_compteTransits(c.asc)
	if libres + (self.cfg.TRANSIT_MAX - total) < #dests then return false end
	c.reserves = {}
	for _, d in ipairs(dests) do c.reserves[d] = self:_prendreTransit(c.asc, now) end
	return true
end

-- previsions (K-54) : transit que prendrait chaque destination annoncee, sans rien reserver.
-- Les cabines deja reservees donnent leurs reserves ; les autres sont servies dans l'ordre de leur depart.
-- Resultat : [cle] = { [destination] = index }. Une prevision peut changer (choix, annulation, autre cabine).
function O:previsions()
	local res = {}
	for asc, pool in pairs(self.transits) do
		local pris, cabs = {}, {}
		for _, c in pairs(self.cabines) do
			if c.asc == asc then
				if next(c.reserves) then
					res[c.cle] = copie(c.reserves)
				elseif c.departA and #self:_choisisseurs(c) > 0 then
					table.insert(cabs, c)
				end
			end
		end
		table.sort(cabs, function(a, b)
			if a.departA ~= b.departA then return a.departA < b.departA end
			return a.cle < b.cle
		end)
		for _, c in ipairs(cabs) do
			local r = {}
			for _, d in ipairs(self:_destinations(c)) do
				local m
				for i, t in pairs(pool) do
					if t.libre and not pris[i] and (not m or i < m) then m = i end
				end
				if not m then
					m = 1
					while pool[m] or pris[m] do m += 1 end
				end
				pris[m] = true
				r[d] = m
			end
			res[c.cle] = r
		end
	end
	return res
end

function O:_depart(c, now)
	local cfg = self.cfg
	local groupes, restes = {}, false
	for id in pairs(c.occupants) do
		local j = self.joueurs[id]
		if j and j.choix then
			if self.peutAller(id, j.choix) then -- 2e controle des acces
				groupes[j.choix] = groupes[j.choix] or {}
				table.insert(groupes[j.choix], id)
			else
				self:_act({ type = "refus", id = id, etage = j.choix, cle = c.cle })
				j.choix = nil
				restes = true
			end
		else
			restes = true
		end
	end
	local dests = {}
	for d in pairs(groupes) do table.insert(dests, d) end
	table.sort(dests)
	for _, d in ipairs(dests) do
		local ids = groupes[d]
		table.sort(ids)
		local tr = c.reserves[d]
		c.reserves[d] = nil
		if not tr then tr = self:_prendreTransit(c.asc, now) end
		if tr then
			self.nTrajet += 1
			local duree = cfg.TRAJET_BASE + cfg.TRAJET_ETAGE * math.abs(d - c.niveau)
			local tj = {
				id = self.nTrajet, asc = c.asc, depart = c.niveau, dest = d, ids = ids, transit = tr,
				tDepart = now, tArrivee = now + duree, etat = "vol", enCours = 0,
				echeance = now + duree + cfg.ATTENTE_ARRIVEE_MAX + cfg.MARGE_SECOURS,
			}
			self.trajets[tj.id] = tj
			for _, id in ipairs(ids) do
				local j = self.joueurs[id]
				j.choix = nil
				j.trajet = tj.id
				j.cabine = nil
				c.occupants[id] = nil
			end
			self.stats.departs += 1
			self:_act({ type = "embarquer", trajet = tj.id, cle = c.cle, asc = c.asc, transit = tr, ids = copie(ids), depart = c.niveau, dest = d, tDepart = now, duree = duree })
		else
			-- saturation au dernier moment : ces joueurs gardent leur choix et partiront au voyage suivant
			restes = true
			self.stats.saturations += 1
			self:_act({ type = "differe", cle = c.cle, ids = copie(ids) })
		end
	end
	self:_libererReserves(c, now)
	local n = 0
	for _ in pairs(c.occupants) do n += 1 end
	c.nOcc = n
	c.departA = nil
	c.reouv = 0
	c.reouvPNJ = 0
	if #self:_choisisseurs(c) > 0 then c.departA = now + cfg.PORTES_ANIM + cfg.DELAI_REFERMETURE end
	if restes or c.appel or c.nOcc > 0 then
		self:_ouvrir(c, now)
	else
		c.etat = "repos"
		c.t = now
	end
end

-- ===== arrivee =====
function O:_finTrajet(tj, now)
	if tj.etat == "fini" then return end
	if tj.etat == "vol" or tj.etat == "attente" then
		-- J3 : trajet interrompu avant l'arrivee (passagers morts, partis ou secourus) : l'annonce du palier est retiree
		self:_act({ type = "annulerArrivee", trajet = tj.id, asc = tj.asc, niveau = tj.dest })
	end
	tj.etat = "fini"
	-- places attendues jamais confirmees (erreur, chien de garde) : rendues a la cabine
	if tj.attendus then
		for cle, k in pairs(tj.attendus) do
			local c = self.cabines[cle]
			if c and k > 0 then c.arrivants = math.max(0, c.arrivants - k) end
		end
		tj.attendus = nil
	end
	self:_libererTransit(tj.asc, tj.transit, now)
	self.trajets[tj.id] = nil
end

-- l'adaptateur confirme chaque action de placement executee (arriver, palier, retour)
function O:confirmer(trajetId, cle, n)
	local tj = self.trajets[trajetId]
	if not tj then return end
	if cle and n and tj.attendus and (tj.attendus[cle] or 0) > 0 then
		local k = math.min(n, tj.attendus[cle])
		tj.attendus[cle] -= k
		local c = self.cabines[cle]
		if c then c.arrivants = math.max(0, c.arrivants - k) end
	end
	tj.enCours = math.max(0, tj.enCours - 1)
	if tj.etat == "placement" and tj.enCours == 0 then self:_finTrajet(tj, self._now or 0) end
end

function O:_disponible(c)
	-- une cabine ouverte accueille les arrivees, meme pendant l'annonce : son depart attend leur sortie (ouvertMin)
	return c.etat == "repos" or c.etat == "ouverture" or c.etat == "ouverte"
end

function O:_tickTrajets(now)
	local cfg = self.cfg
	local liste = {}
	for _, tj in pairs(self.trajets) do table.insert(liste, tj) end
	table.sort(liste, function(a, b) return a.id < b.id end)
	for _, tj in ipairs(liste) do
		if tj.etat == "vol" and now >= tj.tArrivee then
			tj.etat = "attente"
			tj.tAttente = now
		end
		if tj.etat == "attente" then
			-- 3e controle des acces, a l'arrivee
			local ok, refuses = {}, {}
			for _, id in ipairs(tj.ids) do
				if self.peutAller(id, tj.dest) then table.insert(ok, id) else table.insert(refuses, id) end
			end
			if #refuses > 0 then
				tj.enCours += 1
				self.stats.retours += #refuses
				for _, id in ipairs(refuses) do
					local j = self.joueurs[id]
					if j then j.trajet = nil end
				end
				self:_act({ type = "retour", trajet = tj.id, ids = refuses, asc = tj.asc, niveau = tj.depart, etage = tj.dest })
				tj.ids = ok
			end
			local c = self.cabines[O.cle(tj.asc, tj.dest)]
			local places = cfg.CAPACITE - c.nOcc - c.arrivants
			local dispo = self:_disponible(c)
			if #tj.ids == 0 then
				tj.etat = "placement"
			elseif dispo and places >= #tj.ids then
				self:_arriver(tj, c, tj.ids, now)
				tj.etat = "placement"
			elseif now - tj.tAttente >= cfg.ATTENTE_ARRIVEE_MAX then
				-- 4 s au plus : les places libres d'abord, les autres sur le palier (jamais de chevauchement)
				local dans, dehors = {}, {}
				for i, id in ipairs(tj.ids) do
					if dispo and i <= places then table.insert(dans, id) else table.insert(dehors, id) end
				end
				if #dans > 0 then self:_arriver(tj, c, dans, now) end
				if #dehors > 0 then
					tj.enCours += 1
					self.stats.paliers += #dehors
					for _, id in ipairs(dehors) do
						local j = self.joueurs[id]
						if j then j.trajet = nil end
					end
					self:_act({ type = "palier", trajet = tj.id, ids = dehors, asc = tj.asc, niveau = tj.dest })
				end
				tj.etat = "placement"
			end
			if tj.etat == "placement" and tj.enCours == 0 then self:_finTrajet(tj, now) end
		end
		if tj.etat ~= "fini" and now > tj.echeance then
			-- chien de garde : placement non confirme a temps
			self.stats.secours += 1
			self:_act({ type = "secours", trajet = tj.id, ids = copie(tj.ids), asc = tj.asc, niveau = tj.dest, depart = tj.depart })
			for _, id in ipairs(tj.ids) do
				local j = self.joueurs[id]
				if j then j.trajet = nil end
			end
			self:_finTrajet(tj, now)
		end
	end
end

function O:_arriver(tj, c, ids, now)
	tj.enCours += 1
	c.arrivants += #ids
	tj.attendus = tj.attendus or {}
	tj.attendus[c.cle] = (tj.attendus[c.cle] or 0) + #ids
	c.ouvertMin = now + self.cfg.PORTES_ANIM + self.cfg.OUVERT_ARRIVEE
	for _, id in ipairs(ids) do
		local j = self.joueurs[id]
		if j then j.trajet = nil end
	end
	self:_act({ type = "arriver", trajet = tj.id, cle = c.cle, ids = copie(ids), asc = tj.asc, niveau = tj.dest, transit = tj.transit })
	if c.etat == "repos" then self:_ouvrir(c, now) end
end

-- ===== pas de temps =====
function O:_tickCabine(c, now)
	local cfg = self.cfg
	local A = cfg.PORTES_ANIM
	if c.etat == "repos" then
		-- personne n'est jamais enferme : quelqu'un dedans ou dans le seuil, ou un appel -> on ouvre
		if c.nOcc > 0 or c.seuil or c.appel then self:_ouvrir(c, now) end
	elseif c.etat == "ouverture" then
		if now - c.t >= A then
			c.etat = "ouverte"
			c.t = now
			c.ouverteDepuis = now
		end
	elseif c.etat == "ouverte" then
		local ch = self:_choisisseurs(c)
		if #ch > 0 then
			if not c.departA then c.departA = now + cfg.ANNONCE end
			if now >= math.max(c.departA, c.ouvertMin) and c.arrivants == 0 then
				if self:_reserverPour(c, ch, now) then
					c.saturee = false
					self:_fermer(c, now, true)
				elseif not c.saturee then
					c.saturee = true
					self.stats.saturations += 1
					self:_act({ type = "saturation", cle = c.cle, ids = ch })
				end
			end
		else
			c.departA = nil
			if c.nOcc == 0 and not c.seuil and c.arrivants == 0 and now - c.ouverteDepuis >= cfg.OUVERT_VIDE and now >= c.ouvertMin then
				self:_fermer(c, now, false)
			end
		end
	elseif c.etat == "fermeture" then
		if c.seuil then
			if #c.seuilIds == 0 then
				-- avatar non joueur (PNJ) dans le passage : jamais de fermeture sur lui ; apres 2 reouvertures,
				-- l'adaptateur le replace hors du passage (ou l'ignore s'il est fixe) et la fermeture reprend (K-55)
				c.reouvPNJ += 1
				if c.reouvPNJ > cfg.REOUVERTURES_MAX then
					c.reouvPNJ = 0
					self.stats.pnj = (self.stats.pnj or 0) + 1
					self:_act({ type = "repousserPNJ", cle = c.cle })
					c.t = now - A -- le passage est reverifie au pas suivant
					return
				end
			end
			local bloqueurs = {}
			for _, id in ipairs(c.seuilIds) do
				local j = self.joueurs[id]
				if not (j and j.antiBlocage and now < j.antiBlocage) then table.insert(bloqueurs, id) end
			end
			if #c.seuilIds == 0 or (#bloqueurs > 0 and c.reouv < cfg.REOUVERTURES_MAX) then
				-- jamais de fermeture sur un avatar : reouverture
				if #c.seuilIds > 0 then c.reouv += 1 end
				self.stats.reouvertures += 1
				local versDepart = c.versDepart
				self:_libererReserves(c, now)
				self:_ouvrir(c, now)
				if versDepart then c.departA = now + A + cfg.DELAI_REFERMETURE end
				return
			end
			-- au-dela de 2 reouvertures : replacement doux hors du passage, puis la fermeture reprend
			self.stats.repousses += #c.seuilIds
			self:_act({ type = "repousser", cle = c.cle, ids = copie(c.seuilIds) })
			for _, id in ipairs(c.seuilIds) do
				local j = self:_joueur(id)
				j.antiBlocage = now + cfg.ANTI_BLOCAGE
			end
			c.t = now - A -- le passage est reverifie au pas suivant
			return
		end
		if now - c.t >= A then
			self:_act({ type = "verrou", cle = c.cle })
			if c.versDepart then
				self:_depart(c, now)
			else
				c.etat = "repos"
				c.t = now
				c.reouv = 0
				c.reouvPNJ = 0
			end
		end
	end
end

function O:_tickInactifs(now)
	local cfg = self.cfg
	for id, j in pairs(self.joueurs) do
		if j.cabine and j.entree then
			local d = now - j.entree
			local c = self.cabines[j.cabine]
			if d >= cfg.INACTIF_MAX then
				if not (c.etat == "fermeture" and c.versDepart and j.choix) then
					self:_act({ type = "sortir", id = id, cle = j.cabine })
					j.entree = now
					j.averti = false
					j.choix = nil
					self:_verifierAnnonce(c, now)
				end
			elseif d >= cfg.INACTIF_AVERT and not j.averti then
				j.averti = true
				self:_act({ type = "message", id = id, code = "inactif" })
			end
		end
	end
end

function O:_tickTransits(now)
	local cfg = self.cfg
	for asc, pool in pairs(self.transits) do
		for i, t in pairs(pool) do
			if i > cfg.TRANSIT_INITIAUX and t.libre and now - t.depuis >= cfg.TRANSIT_GARDE then
				pool[i] = nil
				self.stats.retires += 1
				self:_act({ type = "retirerTransit", asc = asc, index = i })
			end
		end
	end
end

function O:tick(now)
	self._now = now
	local cles = {}
	for cle in pairs(self.cabines) do table.insert(cles, cle) end
	table.sort(cles)
	for _, cle in ipairs(cles) do self:_tickCabine(self.cabines[cle], now) end
	self:_tickTrajets(now)
	self:_tickInactifs(now)
	self:_tickTransits(now)
	return self:prendreActions()
end

-- ===== bilan (essais et surveillance) =====
function O:bilan()
	local b = { trajets = 0, transitsOccupes = 0, transitsTotal = 0, reserves = 0, enCabine = 0, choix = 0, arrivants = 0, etats = {} }
	for _ in pairs(self.trajets) do b.trajets += 1 end
	for _, pool in pairs(self.transits) do
		for _, t in pairs(pool) do
			b.transitsTotal += 1
			if not t.libre then b.transitsOccupes += 1 end
		end
	end
	for _, c in pairs(self.cabines) do
		for _ in pairs(c.reserves) do b.reserves += 1 end
		b.arrivants += c.arrivants
		b.etats[c.cle] = c.etat
	end
	for _, j in pairs(self.joueurs) do
		if j.cabine then b.enCabine += 1 end
		if j.choix then b.choix += 1 end
	end
	return b
end

return O
