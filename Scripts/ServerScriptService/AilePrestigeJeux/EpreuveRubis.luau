-- EpreuveRubis (serveur) : epreuve finale du Salon Rubis. Utilise par le noyau AilePrestigeJeux.
--  * enchaine les VRAIS modules de regles des trois jeux (Ruby Pulse, Ruby Prism, Crimson Code) : aucune copie
--    de leurs scripts. Chaque phase est une sous-session de ces modules, avec des reglages propres a l'epreuve.
--  * 3 vies partagees, chronometre general (arrete pendant les transitions), le serveur decide de tout
--  * acces : les 15 etoiles du salon ; premiere reussite : titre, aura, credits et XP (une seule fois)
local RS = game:GetService("ReplicatedStorage")
local AP = RS:WaitForChild("AilePrestige")
local C = require(AP:WaitForChild("EpreuveRubisConfig"))
local CPulse = require(AP:WaitForChild("RubyPulseConfig"))
local CPrism = require(AP:WaitForChild("RubyPrismConfig"))
local Donnees = require(script.Parent:WaitForChild("DonneesAile"))
local Pulse = require(script.Parent:WaitForChild("RubyPulse"))
local Prism = require(script.Parent:WaitForChild("RubyPrism"))
local Code = require(script.Parent:WaitForChild("CrimsonCode"))

local M = { ID = C.ID, CONFIG = C, SALON = C.SALON, ATTRIBUT = C.ATTRIBUT_BORNE, NB_ETOILES = 0 }
local MODULES = { Pulse, Prism, Code }
local function maintenant() return workspace:GetServerTimeNow() end
local DUREE_MAX = 40 * 60

local function envoyer(s, data) if s.envoyer then s.envoyer(data) end end

-- ================= ACCES =================
function M.Acces(d)
	local e = Donnees.EtatRubis(d)
	if e.total >= C.ETOILES_REQUISES then return true end
	return false, "etoiles", e.total
end

-- ================= REGLAGES DES PHASES =================
local function copie(t)
	local o = {}
	for k, v in pairs(t) do o[k] = (type(v) == "table") and copie(v) or v end
	return o
end

local function reglagesPulse()
	local D = copie(CPulse.DIFFICULTES[C.PULSE.base])
	D.id, D.nom = "epreuve", "ÉPREUVE"
	D.duree = C.PULSE.duree
	D.leurre = C.PULSE.leurre
	D.motifs.noire = { C.PULSE.noire[1], C.PULSE.noire[2] }
	return D
end
local function reglagesPrism(restantes)
	local D = copie(CPrism.DIFFICULTES[C.PRISM.diff])
	D.serie = restantes
	D.limite = 1e6          -- pas de limite de serie : l'epreuve controle le temps de chaque enigme
	return D
end
local function reglagesCode(vies)
	local D = copie(C.CODE)
	D.vies = vies
	return D
end

-- ================= SOUS-SESSIONS =================
local function nouvelleSous(s, k, Dforce, diff)
	local sub = { player = s.player, jeu = MODULES[k], borne = s.borne, diff = diff, rnd = s.rnd, debut = os.clock(), id = s.id,
		envoyer = s.envoyer, Dforce = Dforce, epreuve = true }
	local info = MODULES[k].Demarrer(sub)
	info.sid = s.id
	s.sub = sub
	return info
end

-- statistiques de la phase en cours (bilan d'une defaite survenue en pleine phase)
local function statsEnCours(s)
	local sub = s.sub
	if s.phase == 2 then s.stats.enigmes = s.prismResolues or 0 end
	if not sub then return end
	if s.phase == 1 and sub.c then
		s.stats.fautesPulse = sub.c.rate + sub.c.noire + sub.c.queueCassee
	elseif s.phase == 3 then
		local ok, r = pcall(Code.Resultat, sub)
		if ok and type(r) == "table" and r.manches then s.stats.manches = r.manches end
	end
end

local function perdreVie(s, now, cause)
	s.vies -= 1
	table.insert(s.viesPerdues, { phase = s.phase, cause = cause })
	envoyer(s, { type = "epreuve", evt = "vie", vies = s.vies, phase = s.phase, cause = cause })
	if s.vies <= 0 then
		s.vies = 0
		s.etape = "final"
		s.victoire = false
		s.tFin = now + C.FINALE_DEFAITE
		s.chrono += math.max(0, now - (s.tPhase or now))
		statsEnCours(s)
		envoyer(s, { type = "epreuve", evt = "defaite", phase = s.phase, cause = cause, temps = s.chrono, stats = s.stats, vies = 0, pertes = s.viesPerdues })
		return true
	end
	return false
end

local function demarrerPhase(s, k, now)
	s.phase = k
	s.etape = "jeu"
	s.tPhase = now
	local info
	if k == 1 then
		info = nouvelleSous(s, 1, reglagesPulse(), C.PULSE.base)
		s.fautesVues = 0
	elseif k == 2 then
		s.prismResolues = 0
		info = nouvelleSous(s, 2, reglagesPrism(C.PRISM.enigmes), C.PRISM.diff)
	else
		info = nouvelleSous(s, 3, reglagesCode(s.vies), 3)
	end
	envoyer(s, { type = "epreuve", evt = "phase", phase = k, info = info, vies = s.vies, chrono = s.chrono, tPhase = now })
end

local function finirPhase(s, k, now)
	local sub = s.sub
	local r = MODULES[k].Resultat(sub)
	if r.valide == false then s.suspect = true end
	s.chrono += math.max(0, (s.tFinJeu or now) - s.tPhase)
	s.tFinJeu = nil
	if k == 1 then s.stats.fautesPulse = (sub.c.rate + sub.c.noire + sub.c.queueCassee); s.stats.precisionPulse = r.precision
	elseif k == 2 then s.stats.enigmes = s.prismResolues
	else s.stats.manches = r.manches end
	s.phasesReussies = k
	s.sub = nil
	if k == 3 then
		s.etape = "final"
		s.victoire = true
		s.tFin = now + C.FINALE_VICTOIRE
		envoyer(s, { type = "epreuve", evt = "victoire", temps = s.chrono, vies = s.vies, stats = s.stats })
	else
		s.etape = "transition"
		s.tSuite = now + C.TRANSITION
		envoyer(s, { type = "epreuve", evt = "transition", phase = k, suivante = k + 1, chrono = s.chrono, vies = s.vies, stats = s.stats, tSuite = s.tSuite })
	end
end

-- ================= SESSION =================
function M.Demarrer(s)
	s.D = C.DIFFICULTES[1]
	s.vies = C.VIES
	s.chrono = 0
	s.phase = 0
	s.phasesReussies = 0
	s.viesPerdues = {}
	s.stats = { fautesPulse = 0, enigmes = 0, manches = 0 }
	s.anomalies = 0
	local now = maintenant()
	s.debutSession = now
	s.etape = "intro"
	s.tSuite = now + C.INTRO
	return { type = "epreuve", evt = "intro", tSuite = s.tSuite, vies = s.vies, diff = 1, phases = C.PHASES }
end

function M.Entree(s, data, ping)
	if s.etape ~= "jeu" or not s.sub then
		if type(data) == "table" then s.anomalies += 1 end
		return
	end
	local k = s.phase
	MODULES[k].Entree(s.sub, data, ping)
	if k == 3 and s.sub and s.sub.vies < s.vies then
		-- manche perdue dans Crimson Code : la vie perdue est une vie de l'epreuve
		local now = maintenant()
		while s.sub and s.sub.vies < s.vies do
			if perdreVie(s, now, "Manche de runes perdue") then s.sub = nil break end
		end
	end
end

function M.Maj(s, now)
	if now - s.debutSession > DUREE_MAX then s.victoire = false return true end
	if s.etape == "intro" or s.etape == "transition" then
		if now >= s.tSuite then demarrerPhase(s, s.phase + 1, now) end
		return false
	end
	if s.etape == "final" then return now >= s.tFin end
	local k, sub = s.phase, s.sub
	if not sub then return false end
	local fini = MODULES[k].Maj(sub, now)
	if k == 1 then
		local fautes = sub.c.rate + sub.c.noire + sub.c.queueCassee
		while fautes >= (s.fautesVues + C.PULSE.fautesParVie) do
			s.fautesVues += C.PULSE.fautesParVie
			if perdreVie(s, now, C.PULSE.fautesParVie .. " fautes de rythme") then s.sub = nil return false end
		end
		if fini then finirPhase(s, 1, now) end
	elseif k == 2 then
		local resolues = 0
		for _, en in ipairs(sub.enigmes or {}) do if en.resolue then resolues += 1 end end
		if sub.phase == "jeu" and sub.tEnigme and now - sub.tEnigme > C.PRISM.limiteEnigme then
			-- enigme trop longue : une vie, puis une nouvelle enigme pour celles qui restent
			s.prismResolues += resolues
			if perdreVie(s, now, "Temps écoulé sur une énigme") then s.sub = nil return false end
			local info = nouvelleSous(s, 2, reglagesPrism(C.PRISM.enigmes - s.prismResolues), C.PRISM.diff)
			envoyer(s, { type = "epreuve", evt = "relance", phase = 2, info = info, vies = s.vies })
			return false
		end
		if fini then
			s.prismResolues += resolues
			if sub.horsTemps or s.prismResolues < C.PRISM.enigmes then
				-- securite : une serie Prism terminee sans etre resolue est rejouee
				if perdreVie(s, now, "Énigme non résolue") then s.sub = nil return false end
				local info = nouvelleSous(s, 2, reglagesPrism(C.PRISM.enigmes - s.prismResolues), C.PRISM.diff)
				envoyer(s, { type = "epreuve", evt = "relance", phase = 2, info = info, vies = s.vies })
				return false
			end
			finirPhase(s, 2, now)
		end
	else
		while sub.vies < s.vies do
			if perdreVie(s, now, "Manche de runes perdue") then s.sub = nil return false end
		end
		if sub.phase == "final" and not s.tFinJeu then s.tFinJeu = now end
		if fini then
			if sub.termine then finirPhase(s, 3, now)
			else perdreVie(s, now, "Plus aucune vie") s.sub = nil end
		end
	end
	return false
end

function M.Resultat(s)
	local suspect = s.suspect == true or (s.anomalies or 0) > 60
	local res = {
		score = 0, victoire = s.victoire == true, termine = s.victoire == true, temps = s.chrono or 0, vies = s.vies or 0,
		phase = math.max(1, s.phase or 1), phasesReussies = s.phasesReussies or 0, diff = 1,
		fautesPulse = s.stats and s.stats.fautesPulse or 0, enigmes = s.stats and s.stats.enigmes or 0, manches = s.stats and s.stats.manches or 0,
		valide = not suspect, motifInvalide = suspect and "Réponses anormalement rapides : épreuve non validée." or nil,
		precision = 0, comboMax = 0, anomalies = s.anomalies or 0,
	}
	if res.victoire then res.note = (res.vies >= 3) and "S+" or ((res.vies == 2) and "S" or "A") else res.note = "—" end
	return res
end

function M.Etoiles() return {} end

-- record : meilleur temps (et vies restantes a ce moment-la)
function M.Record(r, res)
	if not res.victoire then return r, false end
	local nouveau = r and table.clone(r) or {}
	local ameliore = false
	if not nouveau.temps or res.temps < nouveau.temps then
		nouveau.temps = math.floor(res.temps * 10 + 0.5) / 10
		nouveau.vies = res.vies
		nouveau.score = C.ValeurClassement(nouveau.temps)
		nouveau.note = res.note
		nouveau.t = os.time()
		ameliore = r ~= nil and r.temps ~= nil
	end
	return nouveau, ameliore
end

function M.ValeurClassement(res) return res.victoire and C.ValeurClassement(res.temps) or 0 end

-- apres la partie (appele par le noyau, partie valide) : victoires, maitrise et recompenses uniques
function M.ApresPartie(ctx)
	local res, j = ctx.res, ctx.j
	if not res.victoire then return end
	j.Victoires = (tonumber(j.Victoires) or 0) + 1
	if not j.Maitre then
		j.Maitre = true
		j.CeremonieVue = false
		ctx.retour.premiere = true
	end
	if not j.Recompense then
		j.Recompense = true          -- drapeau pose AVANT le versement : jamais deux fois
		local R = C.RECOMPENSE
		local cr = ctx.payer(R.credits, R.xp, C.TITRE .. " - " .. R.titre)
		ctx.titre(R.titre)
		ctx.objet(R.objet)
		table.insert(ctx.retour.recompenses, { texte = "Titre « " .. R.titre .. " »   ·   Aura de Rubis   ·   +" .. CPulse.Milliers(cr or R.credits) .. " crédits   ·   +" .. CPulse.Milliers(R.xp) .. " XP", credits = cr, xp = R.xp })
	end
end

return M
