-- RubyPrism (serveur) : regles du mini-jeu Ruby Prism. Utilise par le noyau AilePrestigeJeux.
--  * les enigmes sont generees ICI (Generateur + solveur : jamais d'enigme impossible) et gardees en reserve
--  * le client n'envoie que des intentions (tourner l'element i, annuler, recommencer) ; le serveur applique,
--    retrace les rayons, compte les mouvements et le temps, et decide seul de la reussite
--  * aucune solution n'est envoyee au client
local RS = game:GetService("ReplicatedStorage")
local AP = RS:WaitForChild("AilePrestige")
local C = require(AP:WaitForChild("RubyPrismConfig"))
local L = require(AP:WaitForChild("RubyPrismLogique"))
local G = require(script:WaitForChild("Generateur"))

local M = { ID = C.ID, CONFIG = C, SALON = C.SALON, ATTRIBUT = C.ATTRIBUT_BORNE, NB_ETOILES = #C.ETOILES }
local function maintenant() return workspace:GetServerTimeNow() end

local INTERVALLE_MIN = 0.09      -- deux rotations ne peuvent pas etre plus rapprochees (anti-script)
local DUREE_MAX = 30 * 60        -- une session ne peut pas durer indefiniment
local CELEBRATION = 3.4          -- duree de l'animation finale avant l'ecran suivant
local REVELATION = 1.3           -- apparition du plateau avant le debut du chrono

-- ================= RESERVE D'ENIGMES =================
local TAILLE_RESERVE = 3
local reserve = { {}, {}, {}, {} }
local vuesGlobales, ordreVues = {}, {}
local rndServeur = Random.new()
local function noterVue(sig)
	if vuesGlobales[sig] then return end
	vuesGlobales[sig] = true
	ordreVues[#ordreVues + 1] = sig
	if #ordreVues > 600 then vuesGlobales[table.remove(ordreVues, 1)] = nil end
end
local function generer(diff)
	local p = G.Generer(C.DIFFICULTES[diff], Random.new(rndServeur:NextInteger(1, 2 ^ 30)), 120, vuesGlobales)
	if p then noterVue(G.Signature(p)) end
	return p
end
M.Generer = generer
task.spawn(function()
	task.wait(3)
	while true do
		for diff = 1, #C.DIFFICULTES do
			if #reserve[diff] < TAILLE_RESERVE then
				local ok, p = pcall(generer, diff)
				if ok and p then table.insert(reserve[diff], p) end
				task.wait(0.1)
			end
		end
		task.wait(1)
	end
end)

local vuesJoueur = {}   -- [userId] = { [signature] = true } (pas deux fois la meme enigme pour un joueur)
local function prendre(diff, player)
	local uid = player and player.UserId or 0
	vuesJoueur[uid] = vuesJoueur[uid] or {}
	local v = vuesJoueur[uid]
	local p
	for k, cand in ipairs(reserve[diff]) do
		if not v[G.Signature(cand)] then p = table.remove(reserve[diff], k) break end
	end
	if not p then
		for essai = 1, 4 do p = generer(diff); if p and not v[G.Signature(p)] then break end end
	end
	if p then v[G.Signature(p)] = true end
	return p
end
game:GetService("Players").PlayerRemoving:Connect(function(pl) vuesJoueur[pl.UserId] = nil end)

-- ================= SESSION =================
local function envoyer(s, data) if s.envoyer then s.envoyer(data) end end

local function etatTableau(s)
	local t = {}
	for i, e in ipairs(s.p.elements) do t[i] = e.m and s.etat[i] or -1 end
	return t
end

local function commencerEnigme(s, p, now)
	s.p = p
	s.etat = {}
	for i, e in ipairs(p.elements) do if e.m then s.etat[i] = p.depart[i] end end
	s.historique = {}
	s.coupsEnigme = 0
	s.numero += 1
	p.num = s.numero
	s.tEnigme = now + REVELATION
	s.phase = "jeu"
	s.dernierCoup = 0
	local r = L.Tracer(p, s.etat, false)
	return { enigme = L.Publique(p), etat = etatTableau(s), t0 = s.tEnigme, numero = s.numero, serie = s.D.serie or 1,
		finSerie = s.finSerie, ok = r.cristauxOk, total = r.cristaux }
end

local function preparerSuivante(s)
	if s.D.serie and s.numero < s.D.serie and not s.suivante and not s.enPreparation then
		s.enPreparation = true
		task.spawn(function()
			local p = prendre(s.diff, s.player)
			s.suivante = p
			s.enPreparation = false
		end)
	end
end

function M.Demarrer(s)
	local D = s.Dforce or C.DIFFICULTES[s.diff]     -- reglages imposes par l'epreuve finale, sinon la difficulte choisie
	s.D = D
	s.numero, s.coups, s.annulations, s.recommencements, s.anomalies = 0, 0, 0, 0, 0
	s.enigmes = {}
	local p = prendre(s.diff, s.player)
	if not p then error("generation impossible") end
	local now = maintenant()
	s.debutSession = now
	s.finSerie = D.serie and (now + REVELATION + D.limite) or nil
	local info = commencerEnigme(s, p, now)
	preparerSuivante(s)
	info.diff = s.diff
	info.limite = D.limite
	return info
end

local function resoudreSiFini(s, now)
	local r = L.Tracer(s.p, s.etat, false)
	if r.resolu and s.phase == "jeu" then
		s.phase = "celebration"
		s.tResolu = now
		local temps = math.max(0, now - s.tEnigme)
		table.insert(s.enigmes, { coups = s.coupsEnigme, par = s.p.par, temps = temps, resolue = true })
	end
	return r
end

function M.Entree(s, data, ping)
	if type(data) ~= "table" or s.phase ~= "jeu" then return end
	local now = maintenant()
	if now < s.tEnigme - 0.2 then return end
	local k = data.k
	local p = s.p
	local change = false
	if k == "r" then
		local i = data.i
		if type(i) ~= "number" or i ~= math.floor(i) or i < 1 or i > #p.elements then return end
		local e = p.elements[i]
		if not e.m then s.anomalies += 1 return end
		if now - s.dernierCoup < INTERVALLE_MIN then s.anomalies += 1
		else
			s.dernierCoup = now
			s.etat[i] = 1 - s.etat[i]
			s.coups += 1; s.coupsEnigme += 1
			table.insert(s.historique, i)
			change = true
		end
	elseif k == "u" then
		local i = table.remove(s.historique)
		if i then s.etat[i] = 1 - s.etat[i]; s.annulations += 1; change = true end
	elseif k == "z" then
		for idx, e in ipairs(p.elements) do if e.m then s.etat[idx] = p.depart[idx] end end
		s.historique = {}
		s.recommencements += 1
		change = true
	else
		return
	end
	local r = resoudreSiFini(s, now)
	envoyer(s, { type = "prism", etat = etatTableau(s), coups = s.coupsEnigme, total = s.coups, ok = r.cristauxOk, nb = r.cristaux,
		resolu = r.resolu, seq = type(data.seq) == "number" and data.seq or nil, numero = s.numero, change = change })
end

function M.Maj(s, now)
	if now - s.debutSession > DUREE_MAX then s.termine = false return true end
	if s.finSerie and now > s.finSerie and s.phase == "jeu" then
		s.horsTemps = true
		s.termine = false
		return true
	end
	if s.phase == "celebration" and now > s.tResolu + CELEBRATION then
		if s.D.serie and s.numero < s.D.serie then
			if s.suivante then
				local p = s.suivante
				s.suivante = nil
				local info = commencerEnigme(s, p, now)
				info.type = "enigme"
				envoyer(s, info)
				preparerSuivante(s)
			end
			return false
		end
		s.termine = true
		return true
	end
	return false
end

function M.Resultat(s)
	local D = s.D or C.DIFFICULTES[s.diff]
	local resolues, temps, coups, par, score = 0, 0, 0, 0, 0
	local parAtteint, suspect = false, false
	for _, en in ipairs(s.enigmes or {}) do
		if en.resolue then
			resolues += 1
			temps += en.temps; coups += en.coups; par += en.par
			score += C.ScoreEnigme(D, en.coups, en.par, en.temps)
			if en.coups <= en.par then parAtteint = true end
			-- un humain doit au moins lire le plateau : resolution impossible en moins de ~0,3 s par mouvement
			if en.temps < 0.3 * en.par + 0.5 then suspect = true end
		end
	end
	if s.phase == "jeu" and s.tEnigme then
		local enCours = math.max(0, maintenant() - s.tEnigme)
		temps += enCours
		coups += s.coupsEnigme or 0
	end
	local nb = D.serie or 1
	local termine = resolues >= nb
	local dansLeTemps = D.serie ~= nil and termine and not s.horsTemps and temps <= D.limite + 0.5
	if dansLeTemps then score = math.floor(score * 1.25) end
	if (s.anomalies or 0) > 40 then suspect = true end
	local premiere = s.enigmes and s.enigmes[1]
	return {
		score = score, termine = termine, resolues = resolues, nbEnigmes = nb, temps = temps, coups = coups, par = par,
		parAtteint = parAtteint, dansLeTemps = dansLeTemps, serie = D.serie ~= nil, horsTemps = s.horsTemps == true,
		annulations = s.annulations or 0, recommencements = s.recommencements or 0, diff = s.diff,
		note = C.Note(coups, par, temps / math.max(1, resolues), D, resolues > 0 and (termine or not D.serie)),
		valide = not suspect, motifInvalide = suspect and "Résolution anormalement rapide : partie non validée." or nil,
		precision = 0, comboMax = 0, anomalies = s.anomalies or 0,
	}
end

function M.Etoiles(res, diff)
	return C.EtoilesRemplies(res, diff)
end

-- meilleur score de la difficulte, avec le meilleur temps et le moins de mouvements gardes a part
function M.Record(r, res)
	if (res.resolues or 0) == 0 then return r, false end
	local nouveau = r and table.clone(r) or {}
	local ameliore = false
	if not r or res.score > (r.score or 0) then
		nouveau.score = res.score; nouveau.note = res.note; nouveau.t = os.time()
		ameliore = r ~= nil
	end
	if res.termine then
		if not nouveau.temps or res.temps < nouveau.temps then nouveau.temps = math.floor(res.temps * 10 + 0.5) / 10 end
		if not nouveau.coups or res.coups < nouveau.coups then nouveau.coups = res.coups end
	end
	nouveau.resolues = (nouveau.resolues or 0) + res.resolues
	return nouveau, ameliore
end

-- outils de test (Studio)
M._reserve = reserve
M._prendre = prendre
M._G = G

return M
