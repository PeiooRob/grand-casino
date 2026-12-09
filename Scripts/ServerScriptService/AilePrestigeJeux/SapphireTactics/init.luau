-- SapphireTactics (serveur) : regles du mini-jeu Sapphire Tactics pour le noyau commun AilePrestigeJeux.
--  * le serveur est SEUL juge : tours, deplacements, attaques, degats, capacites, recharges, obstacles, victoire, score,
--    etoiles et recompenses (versees par le noyau, une seule fois par etoile, hors rendement : Economie V2)
--  * le client n'envoie que des intentions { k = "pret" | "deplacer" | "attaquer" | "capacite" | "fin", u, x, y, n }
--  * l'IA (enfant SapphireTacticsIA) calcule son tour dans une tache separee, avec un budget de temps, puis joue ses
--    actions une par une (le client les anime)
--  * situations bloquees : fin de tour automatique si aucune unite ne peut agir ; tour du joueur limite (150 s) ;
--    3 fins d'office d'affilee = defaite ; duree maximale = egalite ; deux tours complets sans action = egalite
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local AP = RS:WaitForChild("AilePrestige")
local C = require(AP:WaitForChild("SapphireTacticsConfig"))
local R = require(AP:WaitForChild("SapphireTacticsRegles"))
local IA = require(script:WaitForChild("SapphireTacticsIA"))(R, C)

local M = { ID = C.ID, CONFIG = C, SALON = C.SALON, ATTRIBUT = C.ATTRIBUT_BORNE, NB_ETOILES = #C.ETOILES }
M.R, M.IA = R, IA

local INTRO_MAX = 60          -- s : presentation du scenario (la partie demarre seule ensuite)
local CELEBRATION = 4.2       -- s : animation de victoire / defaite avant l'ecran de resultats
local INTERVALLE_MIN = 0.06   -- s : deux intentions ne peuvent pas etre plus rapprochees (anti-script)
local ANOMALIES_MAX = 120     -- au-dela : partie non validee (aucune etoile, aucun record)
M.vitesseIA = 1               -- tests Studio : accelere l'animation des actions de l'IA

local function maintenant() return os.clock() end
local sessionsActives = {}

-- ===================== scenario : jamais l'un des deux derniers joues par ce joueur =====================
local derniers = {}
Players.PlayerRemoving:Connect(function(p) derniers[p.UserId] = nil; sessionsActives[p] = nil end)
local function choisirScenario(s)
	local uid = s.player.UserId
	local d = derniers[uid] or {}
	local l = {}
	for _, sc in ipairs(C.SCENARIOS) do if sc.id ~= d[1] and sc.id ~= d[2] then l[#l + 1] = sc.id end end
	local id = l[s.rnd:NextInteger(1, #l)]
	derniers[uid] = { id, d[1] }
	return id
end

local function envoyer(s, t, data)
	data = data or {}
	data.type = "tactics"; data.t = t
	s.seqMsg += 1; data.m = s.seqMsg
	s.envoyer(data)
end

local terminerPartie, debutTourJoueur, finTourJoueur

terminerPartie = function(s)
	if s.phase == "fin" then return end
	s.phase = "fin"
	s.tFin = maintenant()
	envoyer(s, "fin", { gagnant = s.st.gagnant, raison = s.st.raison, etat = R.Instantane(s.st) })
end

local function jouerIA(s)
	local st = s.st
	local p = C.DIFFICULTES[s.diff].ia
	local actions, info = IA.Jouer(R.Copie(st), p, { rnd = s.rnd, budget = C.BUDGET_IA, pause = function() task.wait() end })
	s.calculsIA = (s.calculsIA or 0) + (info and info.duree or 0)
	if s.fini or s.phase ~= "ia" then return end
	local agi = false
	for _, a in ipairs(actions) do
		if s.fini or s.phase ~= "ia" then return end
		local ok, eff = R.Appliquer(st, a)
		if ok then
			agi = true
			envoyer(s, "action", { camp = "I", action = a, effets = eff, etat = R.Instantane(st) })
			task.wait(C.ACTION_IA * ((a.k == "deplacer") and 0.85 or 1.05) * M.vitesseIA)
		end
		if st.fini then break end
	end
	if s.fini or s.phase ~= "ia" then return end
	if st.fini then terminerPartie(s) return end
	s.blocage = (not agi and s.sansActionJ) and ((s.blocage or 0) + 1) or 0
	s.sansActionJ = false
	local eff = R.FinDeTour(st)
	envoyer(s, "tour", { effets = eff, etat = R.Instantane(st) })
	if st.fini then terminerPartie(s) return end
	if s.blocage >= 2 then
		R.Finir(st, "egal", "Aucun camp ne peut plus agir")
		terminerPartie(s)
		return
	end
	debutTourJoueur(s)
end

debutTourJoueur = function(s)
	s.phase = "joueur"
	s.tTour = maintenant()
	s.actionsTour = 0
	if not R.PeutAgir(s.st, "J") then
		s.sansActionJ = true
		envoyer(s, "info", { texte = "Aucune unité ne peut agir : fin de tour automatique." })
		task.delay(1.4 * M.vitesseIA, function()
			if s.phase == "joueur" and not s.fini then finTourJoueur(s, "bloque") end
		end)
	end
end

finTourJoueur = function(s, raison)
	if s.phase ~= "joueur" then return end
	if (s.actionsTour or 0) == 0 and raison ~= "bloque" then
		s.sansActionJ = not R.PeutAgir(s.st, "J")
	end
	local eff = R.FinDeTour(s.st)
	envoyer(s, "tour", { effets = eff, etat = R.Instantane(s.st), raison = raison })
	if s.st.fini then terminerPartie(s) return end
	s.phase = "ia"
	task.spawn(function()
		local ok, err = pcall(jouerIA, s)
		if not ok then
			warn("[SapphireTactics] IA : " .. tostring(err))
			if not s.fini and s.phase ~= "fin" then
				R.Finir(s.st, "egal", "Partie interrompue (erreur interne)")
				s.erreurInterne = true
				terminerPartie(s)
			end
		end
	end)
end

-- ===================== interface du noyau =====================
function M.Demarrer(s)
	local ancienne = sessionsActives[s.player]
	if ancienne and not ancienne.fini then ancienne.phase = "fin" end   -- securite : une seule partie par joueur
	local id = M._scenarioForce or choisirScenario(s)
	s.st = R.Nouvelle(id)
	s.phase = "intro"
	s.seqMsg = 0
	s.anomalies = 0
	s.inactifs = 0
	s.tIntro = maintenant()
	s.debutPartie = maintenant()
	s.nbActions, s.nbCapacites = 0, 0
	sessionsActives[s.player] = s
	return { scenario = id, etat = R.Instantane(s.st), diff = s.diff, tourMax = C.TOUR_JOUEUR_MAX }
end

local function commencer(s)
	if s.phase ~= "intro" then return end
	envoyer(s, "debut", { etat = R.Instantane(s.st) })
	debutTourJoueur(s)
end

function M.Entree(s, data, ping)
	if type(data) ~= "table" or s.fini or s.phase == "fin" then return end
	local t = maintenant()
	if s.dernierAppui and t - s.dernierAppui < INTERVALLE_MIN then s.anomalies += 1; return end
	s.dernierAppui = t
	local k = data.k
	if k == "pret" then commencer(s) return end
	if s.phase ~= "joueur" then
		envoyer(s, "refus", { code = "pas_ton_tour", n = data.n })
		return
	end
	if k == "fin" then
		s.inactifs = 0
		finTourJoueur(s, "joueur")
		return
	end
	if k ~= "deplacer" and k ~= "attaquer" and k ~= "capacite" then s.anomalies += 1; return end
	if type(data.u) ~= "string" or #data.u > 12 or data.u:sub(1, 1) ~= "J" then
		s.anomalies += 1
		envoyer(s, "refus", { code = "unite", n = data.n })
		return
	end
	local a = { k = k, u = data.u, x = data.x, y = data.y }
	local ok, eff = R.Appliquer(s.st, a)
	if not ok then
		s.anomalies += 1
		envoyer(s, "refus", { code = eff, n = data.n, etat = R.Instantane(s.st) })
		return
	end
	s.inactifs = 0
	s.actionsTour = (s.actionsTour or 0) + 1
	s.nbActions += 1
	if k == "capacite" then s.nbCapacites += 1 end
	envoyer(s, "action", { camp = "J", action = a, effets = eff, etat = R.Instantane(s.st), n = data.n })
	if s.st.fini then terminerPartie(s) end
end

function M.Maj(s, now)
	local t = maintenant()
	if s.phase == "intro" and t - s.tIntro > INTRO_MAX then commencer(s) end
	if s.phase == "joueur" and t - (s.tTour or t) > C.TOUR_JOUEUR_MAX then
		s.inactifs += 1
		if s.inactifs >= C.INACTIF_MAX then
			R.Finir(s.st, "I", "Partie arrêtée : trop de tours sans jouer")
			s.inactif = true
			terminerPartie(s)
		else
			envoyer(s, "info", { texte = "Temps écoulé : fin de tour automatique." })
			finTourJoueur(s, "temps")
		end
	end
	if s.phase ~= "fin" and t - s.debutPartie > C.DUREE_MAX then
		R.Finir(s.st, "egal", "Durée maximale de partie atteinte")
		terminerPartie(s)
	end
	if s.phase == "fin" and t - s.tFin > CELEBRATION * M.vitesseIA then
		sessionsActives[s.player] = nil
		return true
	end
	return false
end

-- ===================== resultat, score, etoiles, records =====================
function M.Score(res)
	local S = C.SCORE
	if res.victoire then
		return S.base[res.diff] + S.survivant * res.survivants + math.floor(S.pv * res.pvPourcent + 0.5)
			+ S.tourGagne * math.max(0, res.ref - res.tours)
	end
	return S.eliminee * (res.eliminees or 0)
end

function M.Resultat(s)
	local st = s.st
	local sc = C.PAR_ID[st.scenario]
	local pv, pvMax = 0, 0
	for _, id in ipairs(st.ordre) do
		local u = st.unites[id]
		if u.camp == "J" then pvMax += u.pvMax; if u.vivant then pv += u.pv end end
	end
	local nJ, nI = #R.Vivantes(st, "J"), #R.Vivantes(st, "I")
	local victoire = st.fini and st.gagnant == "J"
	local suspect = (s.anomalies or 0) > ANOMALIES_MAX
	local res = {
		scenario = st.scenario, scenarioNom = sc.nom, env = sc.env, objectif = sc.objectif, diff = s.diff,
		victoire = victoire, egalite = st.fini and st.gagnant == "egal", defaite = st.fini and st.gagnant == "I",
		termine = victoire, fini = st.fini == true, tours = st.tour, ref = sc.ref,
		survivants = nJ, pertes = 4 - nJ, eliminees = 4 - nI, pvPourcent = pvMax > 0 and pv / pvMax or 0,
		points = st.points.J, pointsIA = st.points.I, raison = st.raison, actions = s.nbActions or 0, capacites = s.nbCapacites or 0,
		valide = not suspect and not s.erreurInterne,
		motifInvalide = suspect and "Trop d'actions impossibles envoyées : partie non validée." or (s.erreurInterne and "Partie interrompue par une erreur interne." or nil),
		precision = 0, comboMax = 0,
	}
	res.dansRef = victoire and res.tours <= res.ref
	res.score = M.Score(res)
	res.note = C.Note(res)
	res.energieEpreuve = M.BilanPourEpreuve(res).energie
	res.calculsIA = math.floor((s.calculsIA or 0) * 100 + 0.5) / 100
	res.anomalies = s.anomalies or 0
	if RunService:IsStudio() then M._dernier = res end
	return res
end

function M.Etoiles(res, diff)
	local v = res.victoire == true
	return {
		v and diff >= 1,
		v and diff >= 2,
		v and diff >= 3,
		v and diff >= 3 and res.pertes == 0,
		v and diff >= 4 and res.tours <= res.ref,
	}
end

-- record d'une difficulte : meilleur score, victoires, victoires sans perte, meilleurs tours (global et par scenario)
function M.Record(r, res)
	if not res.fini then return r, false end
	local n = r and table.clone(r) or {}
	n.parties = (n.parties or 0) + 1
	local ameliore = false
	if res.victoire then
		n.victoires = (n.victoires or 0) + 1
		if res.pertes == 0 then n.sansPerte = (n.sansPerte or 0) + 1 end
		if not n.meilleursTours or res.tours < n.meilleursTours then n.meilleursTours = res.tours end
		local k = "t_" .. res.scenario
		if not n[k] or res.tours < n[k] then n[k] = res.tours end
		n.survivantsMax = math.max(n.survivantsMax or 0, res.survivants)
	end
	if res.score > (n.score or 0) then
		n.score = res.score; n.note = res.note; n.t = os.time()
		ameliore = r ~= nil and r.score ~= nil
	end
	return n, ameliore
end
function M.ValeurClassement(res) return res.victoire and res.score or 0 end

-- statistiques globales du joueur (toutes difficultes) : AilePrestige.Saphir.SapphireTactics.Records.global
function M.ApresPartie(ctx)
	local res, j = ctx.res, ctx.j
	if not res.fini then return end
	local g = type(j.Records.global) == "table" and j.Records.global or {}
	j.Records.global = g
	g.parties = (g.parties or 0) + 1
	if res.victoire then
		g.victoires = (g.victoires or 0) + 1
		g.serie = (g.serie or 0) + 1
		g.serieMax = math.max(g.serieMax or 0, g.serie)
		g.diffMax = math.max(g.diffMax or 0, res.diff)
		if res.pertes == 0 then g.sansPerte = (g.sansPerte or 0) + 1 end
		local k = "t_" .. res.scenario
		if not g[k] or res.tours < g[k] then g[k] = res.tours end
	else
		g.serie = 0
		if res.egalite then g.egalites = (g.egalites or 0) + 1 else g.defaites = (g.defaites or 0) + 1 end
	end
	g.survivants = (g.survivants or 0) + res.survivants
	ctx.retour.statsGlobales = table.clone(g)
end

-- ===================== preparation de l'epreuve finale (Coeur de Saphir) : NON programmee =====================
-- Le futur moteur de l'epreuve appellera ces fonctions COTE SERVEUR (aucune donnee venue du client) :
-- l'energie disponible dans Azure Network depend des unites survivantes de la phase Sapphire Tactics.
function M.BilanPourEpreuve(res)
	local T = C.EPREUVE or { energieBase = 0, energieParSurvivant = 25 }
	local n = (res and res.victoire) and (res.survivants or 0) or 0
	return { survivants = n, pv = res and res.pvPourcent or 0, energie = T.energieBase + n * T.energieParSurvivant }
end

-- ===================== passerelle de test (Studio uniquement) =====================
if RunService:IsStudio() then
	local bf = game.ServerStorage:FindFirstChild("TestSapphireTactics") or Instance.new("BindableFunction")
	bf.Name = "TestSapphireTactics"; bf.Parent = game.ServerStorage
	bf.OnInvoke = function(cmd, player, a, b)
		local s = player and sessionsActives[player]
		if s and s.fini then s = nil end
		if cmd == "scenario" then M._scenarioForce = a; return true end
		if cmd == "vitesse" then M.vitesseIA = tonumber(a) or 1; return M.vitesseIA end
		if cmd == "etat" then return s and { phase = s.phase, st = R.Instantane(s.st), anomalies = s.anomalies, inactifs = s.inactifs } end
		if cmd == "entree" then if s then M.Entree(s, a, 0) end return s and { phase = s.phase, st = R.Instantane(s.st), anomalies = s.anomalies } end
		if cmd == "jouerPourMoi" then
			-- l'IA choisit les actions du joueur (difficulte a), puis elles passent par M.Entree comme de vraies intentions
			if not s or s.phase ~= "joueur" then return false end
			local acts = IA.Jouer(R.Copie(s.st), C.DIFFICULTES[a or 3].ia, { rnd = Random.new(7), budget = 1.5 })
			for _, x in ipairs(acts) do
				task.wait(0.07)
				M.Entree(s, { k = x.k, u = x.u, x = x.x, y = x.y }, 0)
				if s.phase ~= "joueur" then break end
			end
			task.wait(0.07)
			if s.phase == "joueur" then M.Entree(s, { k = "fin" }, 0) end
			return #acts
		end
		if cmd == "modifier" then
			if not s then return false end
			for id, v in pairs(a or {}) do local u = s.st.unites[id]; if u then for k2, v2 in pairs(v) do u[k2] = v2 end end end
			if b then for k2, v2 in pairs(b) do s.st[k2] = v2 end end
			envoyer(s, "resync", { etat = R.Instantane(s.st) })
			return R.Instantane(s.st)
		end
		if cmd == "vieillirTour" then if s then s.tTour = maintenant() - (tonumber(a) or 0) end return true end
		if cmd == "vieillirPartie" then if s then s.debutPartie = maintenant() - (tonumber(a) or 0) end return true end
		if cmd == "sessionActive" then return s ~= nil end
		if cmd == "dernier" then return M._dernier end
		if cmd == "entreeBrute" then if s then M.Entree(s, a, 0); s.dernierAppui = nil end return s and { phase = s.phase, anomalies = s.anomalies } end
	end
end

return M
