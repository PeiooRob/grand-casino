-- CrimsonCode (serveur) : regles du mini-jeu Crimson Code. Utilise par le noyau AilePrestigeJeux.
--  * chaque manche est generee ICI au moment ou elle commence (les manches suivantes n'existent pas encore)
--  * le client recoit ce que le joueur VOIT (plateau, runes allumees, melange) mais jamais la reponse attendue
--  * le client n'envoie que la case touchee ; le serveur juge chaque rune, les delais, les vies et le score
local RS = game:GetService("ReplicatedStorage")
local AP = RS:WaitForChild("AilePrestige")
local C = require(AP:WaitForChild("CrimsonCodeConfig"))
local L = require(AP:WaitForChild("CrimsonCodeLogique"))

local M = { ID = C.ID, CONFIG = C, SALON = C.SALON, ATTRIBUT = C.ATTRIBUT_BORNE, NB_ETOILES = #C.ETOILES }
local function maintenant() return workspace:GetServerTimeNow() end

local INTERVALLE_MIN = 0.1
local TOLERANCE = 0.15
local AVANCE_MAX = 0.6           -- horloges client / serveur legerement decalees : un appui un peu en avance ouvre la reponse
local DUREE_MAX = 30 * 60
local VITESSE_HUMAINE = 0.13
local ANOMALIES_MAX = 30

local function envoyer(s, data) if s.envoyer then s.envoyer(data) end end

local function precision(s)
	local t = s.bons + s.erreurs
	return t > 0 and s.bons / t or 0
end

local function etat(s)
	return { vies = s.vies, score = s.score, bons = s.bons, erreurs = s.erreurs, precision = precision(s), serie = s.serie, numero = s.numero }
end

local function nouvelleManche(s, now)
	local D = s.D
	s.numero += 1
	local spec = D.manches[s.numero]
	local m = L.GenererManche(D.taille, spec, s.rnd)
	local nouvelles = {}
	for _, cle in ipairs({ "inverse", "miroir", "ignorer", "melange" }) do
		if m.regles[cle] and not s.reglesVues[cle] then s.reglesVues[cle] = true; nouvelles[#nouvelles + 1] = cle end
	end
	if s.numero == 1 then nouvelles[#nouvelles + 1] = "base" end
	local annonce = (#nouvelles > 0) and C.ANNONCE_NOUVELLE or C.ANNONCE
	local allume, intervalle = C.Rythme(D, s.numero)
	m.tMontre = now + annonce
	local finMontre = m.tMontre + #m.montre * intervalle
	m.tMel = finMontre + 0.3
	m.dureeMel = m.perm and ((m.regles.melange == "leger") and C.MELANGE_LEGER or C.MELANGE) or 0
	m.tReponse = m.tMel + m.dureeMel + (m.perm and 0.2 or 0)
	m.limite = C.Limite(D, spec, #m.attendu)
	m.tLimite = m.tReponse + m.limite
	s.m = m
	s.pos = 1
	s.erreursManche = 0
	s.phase = "manche"
	local info = L.Publique(m)
	info.type = "manche"
	info.numero = s.numero
	info.total = #D.manches
	info.titre = L.Titre(m.regles)
	info.nouvelles = nouvelles
	info.tAnnonce = now
	info.tMontre = m.tMontre
	info.allume = allume
	info.intervalle = intervalle
	info.tMel = m.tMel
	info.dureeMel = m.dureeMel
	info.tReponse = m.tReponse
	info.limite = m.limite
	info.nb = #m.attendu
	for k, v in pairs(etat(s)) do info[k] = v end
	return info
end

local function solutionCases(m)
	local caseDe = {}
	for c, id in ipairs(m.apres) do caseDe[id] = c end
	local l = {}
	for i, id in ipairs(m.attendu) do l[i] = caseDe[id] end
	return l
end

local function finirManche(s, now, reussie, motif)
	local m = s.m
	local nb = #m.attendu
	local duree = math.max(0, now - m.tReponse)
	s.tempsReponse += math.min(duree, m.limite)
	local bilan = { reussie = reussie, erreurs = s.erreursManche, nb = nb, temps = duree }
	table.insert(s.manches, bilan)
	s.phase = "bilan"
	local msg = { type = "cc", fin = reussie and "ok" or motif, numero = s.numero }
	if reussie then
		local parfaite = s.erreursManche == 0
		local gain = C.BonusManche(s.D, parfaite, (m.tLimite - now) / m.limite)
		s.score += gain
		msg.parfaite = parfaite
		msg.bonus = gain
		s.tSuite = now + C.BILAN_REUSSI
		if nb >= 4 and duree < nb * VITESSE_HUMAINE then s.suspect = true end
	else
		s.vies -= 1
		s.serie = 0
		msg.solution = solutionCases(m)
		s.tSuite = now + C.BILAN_RATE + 0.45 * nb + 0.6
	end
	for k, v in pairs(etat(s)) do msg[k] = v end
	envoyer(s, msg)
end

function M.Demarrer(s)
	local D = s.Dforce or C.DIFFICULTES[s.diff]     -- reglages imposes par l'epreuve finale, sinon la difficulte choisie
	s.D = D
	s.vies, s.numero, s.score, s.bons, s.erreurs, s.serie, s.serieMax = D.vies, 0, 0, 0, 0, 0, 0
	s.manches, s.reglesVues = {}, {}
	s.anomalies, s.dernierAppui, s.tempsReponse = 0, 0, 0
	local now = maintenant()
	s.debutSession = now
	local info = nouvelleManche(s, now)
	info.diff = s.diff
	info.viesMax = D.vies
	info.erreursManche = D.erreursManche
	return info
end

function M.Entree(s, data)
	if type(data) ~= "table" or data.k ~= "t" then return end
	local now = maintenant()
	local m = s.m
	if not m then return end
	local c = data.c
	if type(c) ~= "number" or c ~= math.floor(c) or c < 1 or c > #m.apres then s.anomalies += 1 return end
	local function refuser()
		-- l'appui n'est pas compte : on renvoie l'etat exact pour que l'ecran du joueur se recale
		envoyer(s, { type = "cc", rejete = true, pos = s.pos, erreursManche = s.erreursManche, numero = s.numero, seq = type(data.seq) == "number" and data.seq or nil })
	end
	if s.phase == "manche" and now >= m.tReponse - AVANCE_MAX then s.phase = "reponse" end
	if s.phase ~= "reponse" then
		-- appui pendant l'observation ou le melange : ignore (et compte s'il arrive bien trop tot)
		if s.phase == "manche" then
			if now < m.tReponse - 1 then s.anomalies += 1 end
			refuser()
		end
		return
	end
	if now - s.dernierAppui < INTERVALLE_MIN then s.anomalies += 1; refuser() return end
	s.dernierAppui = now
	local attendu = m.attendu[s.pos]
	local ok = m.apres[c] == attendu
	local msg = { type = "cc", ok = ok, c = c, numero = s.numero, seq = type(data.seq) == "number" and data.seq or nil }
	if ok then
		local gain = C.PointsRune(s.D, s.serie)
		s.score += gain
		s.bons += 1
		s.serie += 1
		s.serieMax = math.max(s.serieMax, s.serie)
		s.pos += 1
		msg.gain = gain
	else
		s.erreurs += 1
		s.erreursManche += 1
		s.serie = 0
	end
	msg.pos = s.pos
	msg.nb = #m.attendu
	msg.erreursManche = s.erreursManche
	for k, v in pairs(etat(s)) do msg[k] = v end
	envoyer(s, msg)
	if ok and s.pos > #m.attendu then
		finirManche(s, now, true)
	elseif not ok and s.erreursManche >= s.D.erreursManche then
		finirManche(s, now, false, "erreurs")
	end
end

function M.Maj(s, now)
	if now - s.debutSession > DUREE_MAX then s.termine = false return true end
	local m = s.m
	if s.phase == "manche" and now >= m.tReponse - TOLERANCE then
		s.phase = "reponse"
	elseif s.phase == "reponse" and now > m.tLimite then
		finirManche(s, now, false, "temps")
	elseif s.phase == "bilan" and now >= s.tSuite then
		if s.vies <= 0 or s.numero >= #s.D.manches then
			s.phase = "final"
			s.termine = s.vies > 0
			local parfaite = s.termine and s.erreurs == 0
			s.tFin = now + (parfaite and C.FINALE_PARFAITE or C.FINALE)
			local msg = { type = "cc", final = true, termine = s.termine, parfaite = parfaite }
			for k, v in pairs(etat(s)) do msg[k] = v end
			envoyer(s, msg)
		else
			envoyer(s, nouvelleManche(s, now))
		end
	elseif s.phase == "final" and now >= s.tFin then
		return true
	end
	return false
end

function M.Resultat(s)
	local D = s.D or C.DIFFICULTES[s.diff]
	local reussies, parfaites = 0, 0
	for _, b in ipairs(s.manches or {}) do
		if b.reussie then
			reussies += 1
			if b.erreurs == 0 then parfaites += 1 end
		end
	end
	local termine = s.termine == true
	local score = s.score or 0
	local partieParfaite = termine and (s.erreurs or 0) == 0
	if partieParfaite then score = math.floor(score * 1.25) end
	local suspect = s.suspect == true or (s.anomalies or 0) > ANOMALIES_MAX
	local res = {
		score = score, termine = termine, manches = reussies, nbManches = #D.manches, parfaites = parfaites,
		bons = s.bons or 0, erreurs = s.erreurs or 0, precision = precision(s), comboMax = s.serieMax or 0,
		vies = math.max(0, s.vies or 0), viesMax = D.vies, temps = s.tempsReponse or 0, diff = s.diff,
		partieParfaite = partieParfaite, anomalies = s.anomalies or 0,
		valide = not suspect, motifInvalide = suspect and "Réponses anormalement rapides : partie non validée." or nil,
	}
	res.note = C.Note(res)
	return res
end

function M.Etoiles(res, diff)
	return C.EtoilesRemplies(res, diff)
end

function M.Record(r, res)
	if (res.manches or 0) == 0 then return r, false end
	local nouveau = r and table.clone(r) or {}
	local ameliore = false
	if not r or res.score > (r.score or 0) then
		nouveau.score = res.score; nouveau.note = res.note; nouveau.t = os.time()
		ameliore = r ~= nil
	end
	if res.termine and (not nouveau.precision or res.precision > nouveau.precision) then nouveau.precision = math.floor(res.precision * 1000 + 0.5) / 1000 end
	if not nouveau.manches or res.manches > nouveau.manches then nouveau.manches = res.manches end
	if res.partieParfaite then nouveau.parfaite = true end
	return nouveau, ameliore
end

return M
