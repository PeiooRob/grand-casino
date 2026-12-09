-- Evenements : week-end XP, heure neon, defi communautaire (tous serveurs), tournoi de la semaine.
-- Aucune mise : tout est gratuit, les recompenses sont fixes et annoncees. Le serveur decide de tout.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local DSS = game:GetService("DataStoreService")
local UserService = game:GetService("UserService")
local RunService = game:GetService("RunService")
local CFG = require(RS:WaitForChild("CasinoConfig"))
local Profils = require(script.Parent:WaitForChild("Profils"))
local Portefeuille = require(script.Parent:WaitForChild("Portefeuille"))
local E = CFG.EVENEMENTS

local M = {}
local remotes = RS:FindFirstChild("EvenementsRemotes") or Instance.new("Folder"); remotes.Name = "EvenementsRemotes"; remotes.Parent = RS
local function remote(c, n) local r = remotes:FindFirstChild(n) or Instance.new(c); r.Name = n; r.Parent = remotes; return r end
local RF_Etat = remote("RemoteFunction", "Etat")
local RF_Reclamer = remote("RemoteFunction", "Reclamer")
local RE_Maj = remote("RemoteEvent", "Maj")

local storeCommu = DSS:GetDataStore("EvenementCommunaute_v1")
local function storeTournoi(semaine) return DSS:GetOrderedDataStore("Tournoi_" .. semaine .. "_v1") end

-- ===== bonus actifs =====
function M.MultXp() return CFG.EstWeekend() and E.WEEKEND_XP or 1 end
function M.MultCreditsNeon()
	local h = CFG.HeureParis()
	return (h >= E.HEURE_NEON.debut and h < E.HEURE_NEON.fin) and E.HEURE_NEON.mult or 1
end

-- ===== suivi par joueur =====
local function donnees(player)
	local d = Profils.Donnees(player)
	if not d then return nil end
	d.Evenements = type(d.Evenements) == "table" and d.Evenements or {}
	local ev = d.Evenements
	local sem = CFG.SemaineParis()
	if ev.semaine ~= sem then
		-- nouvelle semaine : on garde de quoi reclamer le tournoi de la semaine precedente
		ev.semainePrec = ev.semaine; ev.meilleurPrec = ev.meilleur; ev.tournoiPrecReclame = false
		ev.semaine = sem; ev.parties = 0; ev.communauteReclame = false; ev.meilleur = 0
	end
	return d, ev
end

-- ===== compteur communautaire (cumule par serveur, ecrit toutes les 60 s) =====
local enAttente, totalCommu, semaineTotal = 0, 0, nil
local function viderCommu()
	local sem = CFG.SemaineParis()
	if semaineTotal ~= sem then semaineTotal = sem; totalCommu = 0 end
	local lot = enAttente
	enAttente = 0
	local ok, v = pcall(function()
		return storeCommu:UpdateAsync("Semaine_" .. sem, function(ancien) return (tonumber(ancien) or 0) + lot end)
	end)
	if ok then totalCommu = tonumber(v) or totalCommu else enAttente += lot end
end

-- ===== tournoi : meilleur score de la semaine sur le jeu du tournoi =====
local scoresAEcrire = {}
local function viderTournoi()
	local sem = CFG.SemaineParis()
	for uid, sc in pairs(scoresAEcrire) do
		scoresAEcrire[uid] = nil
		pcall(function()
			storeTournoi(sem):UpdateAsync(tostring(uid), function(ancien) return math.max(tonumber(ancien) or 0, sc) end)
		end)
	end
end
local cacheTop, cacheTopSemaine, nomsCache = {}, {}, {}
local function lireTop(sem, n)
	local ok, page = pcall(function() return storeTournoi(sem):GetSortedAsync(false, n or 10) end)
	if not ok or not page then return nil end
	local l = page:GetCurrentPage()
	local ids = {}
	for _, e in ipairs(l) do local uid = tonumber(e.key); if uid and not nomsCache[uid] then ids[#ids + 1] = uid end end
	if #ids > 0 then
		local ok2, infos = pcall(function() return UserService:GetUserInfosByUserIdsAsync(ids) end)
		if ok2 and infos then for _, inf in ipairs(infos) do nomsCache[inf.Id] = inf.DisplayName or inf.Username end end
	end
	local r = {}
	for i, e in ipairs(l) do local uid = tonumber(e.key); r[i] = { id = uid, nom = nomsCache[uid] or ("Joueur " .. e.key), score = e.value } end
	return r
end

-- appele par les statistiques a chaque fin de partie
function M.FinPartie(player, jeu, score)
	local d, ev = donnees(player)
	if not d then return end
	ev.parties = (ev.parties or 0) + 1
	enAttente += 1
	if jeu == CFG.JeuTournoi(ev.semaine) and tonumber(score) and score > (ev.meilleur or 0) then
		ev.meilleur = math.floor(score)
		scoresAEcrire[player.UserId] = ev.meilleur
	end
	Profils.Marquer(player)
end

-- ===== etat et reclamations =====
local function etat(player)
	local d, ev = donnees(player)
	if not d then return nil end
	local sem = ev.semaine
	local C = E.COMMUNAUTE
	return {
		weekend = CFG.EstWeekend(), multXp = M.MultXp(), finWeekend = CFG.FinWeekend(),
		heureNeon = M.MultCreditsNeon() > 1, heureNeonDebut = E.HEURE_NEON.debut, heureNeonFin = E.HEURE_NEON.fin, multNeon = E.HEURE_NEON.mult,
		finSemaine = CFG.FinSemaine(),
		communaute = { total = math.max(totalCommu, 0), but = C.but, mesParties = ev.parties or 0, min = C.minParties, credits = C.credits, titre = C.titre,
			reclamable = totalCommu >= C.but and (ev.parties or 0) >= C.minParties and not ev.communauteReclame, reclame = ev.communauteReclame == true },
		tournoi = { jeu = CFG.JeuTournoi(sem), nomJeu = CFG.ARCADE.noms[CFG.JeuTournoi(sem)] or "?", top = cacheTop, monMeilleur = ev.meilleur or 0,
			prix = E.TOURNOI.prix, prixTop10 = E.TOURNOI.prixTop10, participation = E.TOURNOI.participation, titre = E.TOURNOI.titre,
			precedentReclamable = ev.semainePrec ~= nil and (ev.meilleurPrec or 0) > 0 and not ev.tournoiPrecReclame },
	}
end
M.Etat = etat

local occupe = {}
local function reclamer(player, quoi)
	if occupe[player] then return { ok = false } end
	local d, ev = donnees(player)
	if not d then return { ok = false } end
	occupe[player] = true
	local res = { ok = false }
	if quoi == "communaute" then
		local C = E.COMMUNAUTE
		if totalCommu >= C.but and (ev.parties or 0) >= C.minParties and not ev.communauteReclame then
			ev.communauteReclame = true
			d.Titres = type(d.Titres) == "table" and d.Titres or {}; d.Titres[C.titre] = true
			Portefeuille.Gagner(player, C.credits, "Evenement", "Défi communautaire")
			res = { ok = true, credits = C.credits, titre = C.titre }
		end
	elseif quoi == "tournoi" then
		if ev.semainePrec and (ev.meilleurPrec or 0) > 0 and not ev.tournoiPrecReclame then
			ev.tournoiPrecReclame = true
			local top = lireTop(ev.semainePrec, 10) or {}
			local rang = nil
			for i, e in ipairs(top) do if e.id == player.UserId then rang = i break end end
			local T = E.TOURNOI
			local credits = (rang and (T.prix[rang] or T.prixTop10)) or T.participation
			if rang == 1 then d.Titres = type(d.Titres) == "table" and d.Titres or {}; d.Titres[T.titre] = true end
			if rang == 1 then pcall(function() local sig = game.ServerStorage:FindFirstChild("CompagnonsGagnerXP"); if sig then sig:Fire(player, { tournoi = true, id = "tournoi:" .. tostring(ev.semainePrec) .. ":" .. player.UserId }) end end) end
			Portefeuille.Gagner(player, credits, "Evenement", "Tournoi de la semaine" .. (rang and (" (" .. rang .. "e)") or ""))
			res = { ok = true, credits = credits, rang = rang }
		end
	end
	if res.ok then Profils.Marquer(player); pcall(function() require(script.Parent:WaitForChild("EffetsTemporaires")).Publier(player) end) end
	occupe[player] = nil
	return res
end

local derniere = {}
RF_Etat.OnServerInvoke = function(player)
	if os.clock() - (derniere[player] or 0) < 0.3 then return nil end
	derniere[player] = os.clock()
	return etat(player)
end
RF_Reclamer.OnServerInvoke = function(player, quoi) if type(quoi) ~= "string" then return { ok = false } end return reclamer(player, quoi) end

-- boucles
task.spawn(function()
	task.wait(4)
	while true do
		pcall(viderCommu)
		pcall(viderTournoi)
		local top = lireTop(CFG.SemaineParis(), 10)
		if top then cacheTop = top end
		for _, p in ipairs(Players:GetPlayers()) do
			local e = etat(p)
			if e then p:SetAttribute("CasinoEvenement", e.weekend and ("Week-end XP ×" .. E.WEEKEND_XP) or (e.heureNeon and "Heure néon : +25 % de Crédits" or "")) end
		end
		RE_Maj:FireAllClients()
		task.wait(60)
	end
end)
game:BindToClose(function() pcall(viderCommu); pcall(viderTournoi) end)
Players.PlayerRemoving:Connect(function(p) derniere[p] = nil; occupe[p] = nil end)

-- passerelle de test (Studio uniquement)
if RunService:IsStudio() then
	local ss = game:GetService("ServerStorage")
	local b = ss:FindFirstChild("TestEvenements") or Instance.new("BindableFunction"); b.Name = "TestEvenements"; b.Parent = ss
	b.OnInvoke = function(action, player, a)
		if action == "etat" then return etat(player) end
		if action == "vider" then viderCommu(); viderTournoi(); cacheTop = lireTop(CFG.SemaineParis(), 10) or cacheTop; return totalCommu end
		if action == "fin" then M.FinPartie(player, a.jeu, a.score) return true end
		if action == "reclamer" then return reclamer(player, a) end
		if action == "photo" then local d = Profils.Donnees(player); return d.Evenements and table.clone(d.Evenements) end
		if action == "restaurer" then local d = Profils.Donnees(player); d.Evenements = a; return true end
	end
end
return M
