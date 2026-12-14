--!optimize 2
-- AzureNetwork (serveur) : module de jeu d'Azure Network pour le noyau commun AilePrestigeJeux. Etape 4 du plan (10/12/2026).
--  * API du noyau : Demarrer, Entree, Maj, Resultat, Etoiles, Record, ValeurClassement, ApresPartie
--  * le noyau gere : bornes, menus, sessions (une par joueur), abandon, deconnexion, distance, paiement UNIQUE des etoiles
--    (drapeau Paye pose avant le versement), records dans le profil, classement mondial (OrderedDataStore)
--  * les cartes sont generees ICI, a l'avance et en tache de fond (reserve), puis jugees par Partie : le client n'envoie que
--    des intentions, jamais un resultat ; le minimum, le plan et la solution ne partent jamais avant la cloture definitive
--  * JEU INVISIBLE tant que AzureNetworkConfig.STATUT ~= "actif" : il ne se branche a aucune borne et ne genere rien
--    (seule exception : Studio, si l'attribut AzureNetworkTest de Workspace vaut true au lancement du test)
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local AP = RS:WaitForChild("AilePrestige")
local C = require(AP:WaitForChild("AzureNetworkConfig"))
local L = require(AP:WaitForChild("AzureNetworkLogique"))
local Solveur = require(script:WaitForChild("Solveur"))
local Gen = require(script:WaitForChild("Generateur"))
local A = require(script:WaitForChild("Avaries"))
local P = require(script:WaitForChild("Partie"))

local REG = C.REGLAGES
local function maintenant() return workspace:GetServerTimeNow() end
-- (14/12/2026, etape 7c, D-55/D-56) transition d'entree : duree decidee par le SERVEUR (2,5 s au plus). Le chrono part au
-- DEPART OFFICIEL (fin de la transition). Le client peut seulement l'ECOURTER (intention "passer", une seule fois par partie,
-- avant le depart) ; il ne peut ni la prolonger, ni reinitialiser le chrono, ni agir avant le depart.
local TRANSITION_ENTREE = REG.TRANSITION_ENTREE or 2.5

-- (14/12/2026) mode test Studio : attribut AzureNetworkTest, OU script ServerScriptService.ModeTestStudio actif
-- (lu au chargement, sans dependre de l'ordre de demarrage des scripts). Hors de Studio : jamais.
local scriptModeTest = game:GetService("ServerScriptService"):FindFirstChild("ModeTestStudio")
local MODE_TEST = RunService:IsStudio() and (workspace:GetAttribute("AzureNetworkTest") == true
	or (scriptModeTest ~= nil and scriptModeTest:IsA("Script") and scriptModeTest.Enabled))
local EN_SERVICE = (C.STATUT == "actif") or MODE_TEST
local M = {
	ID = C.ID, CONFIG = C, SALON = C.SALON, NB_ETOILES = #C.ETOILES,
	-- jeu en preparation : attribut volontairement different de celui des bornes (JeuPrevu = AZURE_NETWORK) -> aucune borne
	ATTRIBUT = EN_SERVICE and C.ATTRIBUT_BORNE or (C.ATTRIBUT_BORNE .. "_EN_PREPARATION"),
	EN_SERVICE = EN_SERVICE, MODE_TEST = MODE_TEST,
}

-- ================= CALCULS EN TACHE DE FOND =================
-- Le solveur ne cede la main que dans les taches autorisees (generation, verification de secours) : jamais au milieu
-- d'une autre action d'un joueur. Une session est bloquee pendant sa propre verification (Partie : verification_en_cours).
local filsAutorises = setmetatable({}, { __mode = "k" })
local dernierCede = os.clock()
Solveur.Ceder = function()
	if filsAutorises[coroutine.running()] and os.clock() - dernierCede > REG.TRANCHE_CALCUL then
		task.wait()
		dernierCede = os.clock()
	end
end

-- ================= RESERVE DE CARTES =================
local reserve = {}
for i = 1, #C.DIFFICULTES do reserve[i] = {} end
local vuesGlobales, ordreVues = {}, {}
local rndServeur = Random.new()
local graineForcee = {}      -- tests Studio : [userId] = { diff, graine }
local stats = { generees = 0, echecs = 0, secoursUtilises = 0, prisesReserve = 0, prisesDirectes = 0 }
local function signature(def) return L.Signature(def.phases[1].carte) end
local function noterVue(sig)
	if vuesGlobales[sig] then return end
	vuesGlobales[sig] = true
	ordreVues[#ordreVues + 1] = sig
	if #ordreVues > 600 then vuesGlobales[table.remove(ordreVues, 1)] = nil end
end
-- definition de partie pour la difficulte i (graine tiree par le serveur, ou imposee en test)
local function generer(i, graine)
	local id = C.DIFFICULTES[i].id
	for _ = 1, (graine and 1 or 6) do
		local g = graine or rndServeur:NextInteger(1, 2147483646)
		local def = A.Definition(id, g)
		if def and (graine or not vuesGlobales[signature(def)]) then
			noterVue(signature(def))
			stats.generees += 1
			return def
		end
		stats.echecs += 1
	end
	return nil
end
if EN_SERVICE and RunService:IsServer() and RunService:IsRunning() then
	task.spawn(function()
		filsAutorises[coroutine.running()] = true
		task.wait(5)
		while true do
			for i = 1, #C.DIFFICULTES do
				if #reserve[i] < REG.TAILLE_RESERVE then
					local ok, def = pcall(generer, i)
					if ok and def then table.insert(reserve[i], def)
					elseif not ok then warn("[AzureNetwork] generation : " .. tostring(def)) end
					task.wait(0.2)
				end
			end
			task.wait(1)
		end
	end)
end

-- pas deux fois la meme carte pour un joueur (memoire de la session serveur, comme Ruby Prism)
local vuesJoueur = {}
local function prendre(i, player)
	local uid = player.UserId
	vuesJoueur[uid] = vuesJoueur[uid] or {}
	local v = vuesJoueur[uid]
	local force = graineForcee[uid]
	graineForcee[uid] = nil
	local def
	if force and force.diff == i then
		def = generer(i, force.graine)
	else
		for k, cand in ipairs(reserve[i]) do
			if not v[signature(cand)] then def = table.remove(reserve[i], k); stats.prisesReserve += 1; break end
		end
		if not def then
			-- reserve vide : generation immediate (sans ceder la main, pour que la session reste coherente)
			for _ = 1, 3 do
				def = generer(i)
				if def and not v[signature(def)] then break end
			end
			stats.prisesDirectes += 1
		end
	end
	if def then v[signature(def)] = true end
	return def
end
Players.PlayerRemoving:Connect(function(pl) vuesJoueur[pl.UserId] = nil; graineForcee[pl.UserId] = nil end)

-- ================= SESSION =================
local sessionsParJoueur = setmetatable({}, { __mode = "k" })   -- pour la passerelle de test
local ACTIONS = { poser = true, jauge = true, inverser = true, retirer = true, annuler = true, recommencer = true, activer = true }
local function nombre(v) return (type(v) == "number" and v == v and math.abs(v) < 1e6) and v or nil end

function M.Demarrer(s)
	local def = prendre(s.diff, s.player)
	if not def then error("generation impossible") end
	local now = maintenant()
	local depart = now + TRANSITION_ENTREE
	s.partie = P.Nouvelle(def, depart, maintenant)   -- t0 = depart officiel (le chrono ne compte pas la transition)
	s.depart = depart
	s.passerUtilise = false
	s.debutSession = now                              -- la duree maximale de session part toujours de l'ouverture
	s.actions, s.anomalies, s.dernierAction = 0, 0, -1
	sessionsParJoueur[s.player] = s
	return {
		type = "azure", diff = s.diff, code = def.code, etat = M.EtatPublic(s, now),
		quota = def.quota, limite = s.partie.limite, intervalleMin = REG.INTERVALLE_MIN,
		depart = depart, transition = TRANSITION_ENTREE,
	}
end

-- etat public + reste du chrono borne a la limite tant que le depart officiel n'est pas atteint
function M.EtatPublic(s, now)
	local e = P.EtatPublic(s.partie, now)
	if e.restant and s.partie.limite then e.restant = math.min(e.restant, s.partie.limite) end
	return e
end

-- Intention du client : seuls des champs simples sont lus (action, id, j, de, seq) ; tout le reste est ignore.
function M.Entree(s, data, ping)
	local p = s.partie
	if s.fini or not p or s.celebration or p.fin then return end
	if type(data) ~= "table" or type(data.action) ~= "string" or not (ACTIONS[data.action] or data.action == "passer") then
		s.anomalies += 1
		return
	end
	local now = maintenant()
	if now - s.dernierAction < REG.INTERVALLE_MIN then s.anomalies += 1; return end
	s.dernierAction = now
	local seq0 = nombre(data.seq)
	if data.action == "passer" then
		-- une seule fois par partie, et seulement AVANT le depart : le depart est avance a maintenant (jamais recule)
		local ok = (not s.passerUtilise) and now < s.depart
		s.passerUtilise = true
		if ok then s.depart = now; p.t0 = now end
		if s.envoyer then s.envoyer({ type = "azure", seq = seq0, ok = ok, code = ok and "depart_avance" or "passer_refuse", action = "passer",
			depart = s.depart, etat = M.EtatPublic(s, now) }) end
		return
	end
	if now < s.depart then
		-- aucune action avant le depart officiel : refus sans anomalie (le client annule sa prediction)
		if s.envoyer then s.envoyer({ type = "azure", seq = seq0, ok = false, code = "depart", action = data.action, depart = s.depart,
			etat = M.EtatPublic(s, now) }) end
		return
	end
	local it = { action = data.action, id = nombre(data.id), j = nombre(data.j), de = nombre(data.de) }
	local seq = nombre(data.seq)
	local co = coroutine.running()
	if it.action == "activer" then filsAutorises[co] = true end
	local nj = #p.journal
	local ok, code, info = P.Action(p, it, now)
	filsAutorises[co] = nil
	if ok then s.actions += 1 end
	if #p.journal > nj then stats.secoursUtilises += 1 end
	local rep = { type = "azure", seq = seq, ok = ok, code = code, action = it.action, etat = M.EtatPublic(s, maintenant()), depart = s.depart }
	if code == "phase" then
		rep.transition = { phase = info.phase, avarie = info.avarie, coupes = info.coupes }
	elseif code == "non_viable" then
		rep.phaseEchec = info
	elseif code == "invalide" and type(info) == "table" then
		rep.problemes = {}
		for k = 1, math.min(#info, 20) do rep.problemes[k] = info[k] end
	elseif code == "quota" then
		rep.modifications = info
	elseif code == "victoire" then
		s.celebration = maintenant()
	end
	if s.envoyer then s.envoyer(rep) end
end

function M.Maj(s, now)
	local p = s.partie
	if not p then return true end
	if p.verification then return false end
	if s.celebration then return now - s.celebration >= REG.CELEBRATION end
	if P.Maj(p, now) then return true end
	if now - s.debutSession > REG.DUREE_MAX then
		P.Abandonner(p, now)
		p.fin.raison = "duree_max"
		return true
	end
	return false
end

-- Resultat : calcule par Partie. Les tables renvoyees sont simples (envoyees au client par le noyau).
local resVersPartie = setmetatable({}, { __mode = "k" })
function M.Resultat(s)
	local p = s.partie
	if not p then return { score = 0, termine = false, valide = false, precision = 0, comboMax = 0 } end
	if not p.fin then P.Abandonner(p, maintenant()) end   -- quitter, distance, reapparition : partie close sans succes
	sessionsParJoueur[s.player] = nil
	local R = P.Resultat(p)
	local suspect = false
	if R.reussi and R.temps < REG.TEMPS_HUMAIN_PAR_ACTION * s.actions + 1 then suspect = true end
	if s.anomalies > REG.ANOMALIES_MAX then suspect = true end
	local res = {
		score = R.score, termine = R.reussi, reussi = R.reussi, raison = R.raison, diff = s.diff, code = R.code,
		temps = R.temps, ecartTotal = R.ecartTotal, phases = R.phases, etoilesObtenues = R.etoiles, detail = R.detail,
		valide = not suspect, motifInvalide = suspect and "Résolution anormalement rapide ou trop d'intentions invalides : partie non validée." or nil,
		precision = 0, comboMax = 0, actions = s.actions, anomalies = s.anomalies,
		-- lettre du losange (K-22, bareme valide le 14/12/2026) : seulement pour un reseau reussi ; "-" sinon (client)
		note = R.reussi and C.Note(R.ecartTotal) or nil,
	}
	resVersPartie[res] = p
	return res
end

function M.Etoiles(res, diff)
	local e = {}
	if res.termine and res.valide then
		for _, k in ipairs(res.etoilesObtenues or {}) do e[k] = true end
	end
	return e
end

-- record par difficulte : meilleur score ; a part, meilleur temps, plus petit ecart, nombre de reussites
function M.Record(r, res)
	if not res.reussi then return r, false end
	local nouveau = r and table.clone(r) or {}
	local ameliore = false
	if not r or res.score > (r.score or 0) then
		nouveau.score = res.score; nouveau.t = os.time()
		ameliore = r ~= nil
	end
	if not nouveau.temps or res.temps < nouveau.temps then nouveau.temps = math.floor(res.temps * 10 + 0.5) / 10 end
	if not nouveau.ecart or res.ecartTotal < nouveau.ecart then nouveau.ecart = res.ecartTotal end
	nouveau.reussites = (nouveau.reussites or 0) + 1
	return nouveau, ameliore
end

function M.ValeurClassement(res) return res.score end

-- Apres une partie validee, une fois etoiles, recompenses et record enregistres par le noyau : CLOTURE DEFINITIVE,
-- puis seulement le reseau optimal (plan Hyper ou solution) est ajoute au bilan envoye au client (D-46).
function M.ApresPartie(ctx)
	local p = resVersPartie[ctx.res]
	if not p then return end
	P.Cloturer(p)
	local cartes = {}
	for k, ph in ipairs(p.def.phases) do cartes[k] = Gen.Publique(ph.carte) end
	ctx.retour.solution = { reseaux = P.Solution(p), cartes = cartes }
end

-- ================= PASSERELLE DE TEST (Studio uniquement) =================
if RunService:IsStudio() and RunService:IsServer() and RunService:IsRunning() then
	local bf = game.ServerStorage:FindFirstChild("TestAzureNetwork") or Instance.new("BindableFunction")
	bf.Name = "TestAzureNetwork"
	bf.Parent = game.ServerStorage
	local function outils()
		local dev = game.ServerStorage:FindFirstChild("AzureNetworkDev")
		return dev and dev:FindFirstChild("TestsHyper") and require(dev.TestsHyper)
	end
	bf.OnInvoke = function(cmd, player, a)
		local s = player and sessionsParJoueur[player]
		local p = s and s.partie
		if cmd == "etat" then
			local n = {}
			for i = 1, #reserve do n[i] = #reserve[i] end
			return { enService = EN_SERVICE, modeTest = MODE_TEST, attribut = M.ATTRIBUT, reserve = n, stats = table.clone(stats) }
		elseif cmd == "graine" then graineForcee[player.UserId] = { diff = a.diff, graine = a.graine }; return true
		elseif cmd == "partie" then
			if not p then return nil end
			local mins = {}
			for k, ph in ipairs(p.def.phases) do mins[k] = ph.minimum end
			return { phase = p.phase, modifications = P.Modifications(p), refus = p.refus, nonConfirmes = p.nonConfirmes,
				journal = table.clone(p.journal), fin = p.fin and table.clone(p.fin), code = p.def.code, minimums = mins,
				actions = s.actions, anomalies = s.anomalies, t0 = p.t0, depart = s.depart, passerUtilise = s.passerUtilise,
				maintenant = maintenant(), limite = p.limite, cout = L.Cout(p.def.phases[p.phase].g, p.reseau) }
		elseif cmd == "intentionsPlan" then
			local T = outils()
			if not (T and p and p.def.phases[p.phase]) then return nil end
			local ph = p.def.phases[p.phase]
			local cible = (p.def.plan and p.def.plan[p.phase]) or ph.solution
			return T.Intentions(ph.g, p.reseau, cible)
		elseif cmd == "intentionsPiege" then
			-- un reseau de phase 1 valide mais condamne (Hyper), s'il en existe un
			local T = outils()
			if not (T and p and p.phase == 1 and p.def.plan) then return nil end
			local ph = p.def.phases[1]
			local E = Solveur.Enumerer(ph.g, { plafond = ph.budget, capEnum = 500, collecter = 60 })
			for _, sol in ipairs(E.solutions) do
				local ok, phEchec, certain = A.Viable(p.def, 1, sol.r)
				if certain and not ok then return { intentions = T.Intentions(ph.g, p.reseau, sol.r), phase = phEchec } end
			end
			return nil
		elseif cmd == "intentionsSousOptimal" then
			local T = outils()
			if not (T and p) then return nil end
			local ph = p.def.phases[p.phase]
			local E = Solveur.Enumerer(ph.g, { plafond = ph.budget, capEnum = 500, collecter = 500 })
			for _, sol in ipairs(E.solutions) do
				if sol.cout > ph.minimum and (p.phase == #p.def.phases or A.Viable(p.def, p.phase, sol.r)) then
					return { intentions = T.Intentions(ph.g, p.reseau, sol.r), ecart = sol.cout - ph.minimum }
				end
			end
			return nil
		elseif cmd == "vieillir" then
			-- simule le temps passe (s) : sert aux tests du chrono et du controle de duree humaine
			if p then p.t0 -= a; s.debutSession -= a; s.depart -= a end
			return p ~= nil
		elseif cmd == "limitesVerification" then
			-- tests du secours : a = { principal = {limiteNoeuds, capViable}, secours = {...} } ; nil = valeurs de la configuration
			local V = C.VERIFICATION
			local pr = (a and a.principal) or V.principal
			A.PARAMS.limiteNoeuds, A.PARAMS.capViable = pr.limiteNoeuds, pr.capViable
			A.PARAMS.secours = (a and a.secours) or V.secours
			return true
		elseif cmd == "reserve" then
			local n = {}
			for i = 1, #reserve do n[i] = #reserve[i] end
			return n
		end
		return nil
	end
end

return M
