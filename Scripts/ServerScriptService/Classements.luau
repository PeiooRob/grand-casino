-- Classements : Top 100 mondiaux (OrderedDataStore) pour la richesse, le niveau, la meilleure serie,
-- le temps de jeu et le meilleur score de chaque jeu.
--  * ecriture : au plus toutes les 2 min par joueur et par classement, seulement si la valeur a change
--  * lecture : chaque serveur relit tous les classements toutes les 5 min et garde le resultat en cache
--  * noms : recuperes en lot (UserService) et mis en cache
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local DSS = game:GetService("DataStoreService")
local UserService = game:GetService("UserService")
local RunService = game:GetService("RunService")
local CFG = require(RS:WaitForChild("CasinoConfig"))
local Profils = require(script.Parent:WaitForChild("Profils"))
local CC = CFG.CLASSEMENTS

local M = {}
local remotes = RS:FindFirstChild("ClassementsRemotes") or Instance.new("Folder")
remotes.Name = "ClassementsRemotes"; remotes.Parent = RS
local RF_Lire = remotes:FindFirstChild("Lire") or Instance.new("RemoteFunction"); RF_Lire.Name = "Lire"; RF_Lire.Parent = remotes
local RE_Maj = remotes:FindFirstChild("Maj") or Instance.new("RemoteEvent"); RE_Maj.Name = "Maj"; RE_Maj.Parent = remotes

-- liste des classements
local LISTE = {}
for _, c in ipairs(CC.CATEGORIES) do LISTE[#LISTE + 1] = { id = c.id, nom = c.nom, unite = c.unite, podium = c.podium } end
local jeux = {}
for jeu in pairs(CFG.ARCADE.jeux) do jeux[#jeux + 1] = jeu end
table.sort(jeux)
for _, jeu in ipairs(jeux) do LISTE[#LISTE + 1] = { id = "jeu_" .. jeu, nom = CFG.ARCADE.noms[jeu] or jeu, unite = "points", jeu = jeu } end
M.Liste = LISTE

local function valeur(d, id)
	local s = d.Stats or {}
	if id == "richesse" then return d.Credits or 0 end
	if id == "fortune" then return tonumber(d.FortuneCumulee) or 0 end   -- Economie V2 : credits reellement gagnes
	if id == "niveau" then return d.Xp or 0 end
	if id == "serie" then return s.SerieMax or 0 end
	if id == "temps" then return s.TempsActif or 0 end
	if id == "prestige" then return d.Prestige or 0 end
	if id == "collection" then
		-- 10 par compagnon possede, +5 s'il a evolue, +5 s'il est brillant (18 compagnons officiels, max 360)
		local C = type(d.Compagnons) == "table" and d.Compagnons or {}
		local S = CFG.SCORE_COLLECTION
		local pos, evo, bri = C.possedes or {}, C.evolues or {}, C.brillants or {}
		local total = 0
		for _, comp in ipairs(CFG.COMPAGNONS.liste) do
			local n = pos[comp.id]
			if (n == true) or (tonumber(n) or 0) > 0 then
				total += S.compagnon
				if evo[comp.id] then total += S.evolue end
				if bri[comp.id] then total += S.brillant end
			end
		end
		return total
	end
	local jeu = id:match("^jeu_(.+)$")
	if jeu then return (s.Jeux and s.Jeux[jeu] and s.Jeux[jeu].rec) or 0 end
	return 0
end

local stores = {}
local function store(id)
	stores[id] = stores[id] or DSS:GetOrderedDataStore("Classement_" .. id .. "_v1")
	return stores[id]
end

-- ===== ecriture =====
local ecrit = {}   -- ecrit[player][id] = { valeur, t }
local function ecrire(player, force)
	local d = Profils.Donnees(player)
	if not d or player:GetAttribute("CasinoSansSauvegarde") then return end
	ecrit[player] = ecrit[player] or {}
	for _, c in ipairs(LISTE) do
		local v = math.floor(valeur(d, c.id))
		local e = ecrit[player][c.id]
		if v > 0 and (not e or (e.valeur ~= v and (force or os.clock() - e.t >= CC.ECRITURE_SECONDES))) then
			local ok = pcall(function() store(c.id):SetAsync(tostring(player.UserId), v) end)
			if ok then ecrit[player][c.id] = { valeur = v, t = os.clock() } end
			task.wait(0.1)
		end
	end
end

-- ===== lecture =====
local cache = {}      -- cache[id] = { { id, nom, valeur }, ... }
local noms = {}
local function nomsPour(ids)
	local manquants = {}
	for _, id in ipairs(ids) do if not noms[id] then manquants[#manquants + 1] = id end end
	for i = 1, #manquants, 200 do
		local lot = {}
		for k = i, math.min(i + 199, #manquants) do lot[#lot + 1] = manquants[k] end
		local ok, infos = pcall(function() return UserService:GetUserInfosByUserIdsAsync(lot) end)
		if ok and infos then for _, inf in ipairs(infos) do noms[inf.Id] = inf.DisplayName or inf.Username end end
	end
end
local function lireTout()
	for _, c in ipairs(LISTE) do
		local ok, page = pcall(function() return store(c.id):GetSortedAsync(false, CC.TAILLE) end)
		if ok and page then
			local l = page:GetCurrentPage()
			local ids = {}
			for _, e in ipairs(l) do ids[#ids + 1] = tonumber(e.key) end
			nomsPour(ids)
			local r = {}
			for i, e in ipairs(l) do local uid = tonumber(e.key); r[i] = { id = uid, nom = noms[uid] or ("Joueur " .. e.key), valeur = e.value } end
			cache[c.id] = r
		end
		task.wait(0.3)
	end
	-- couronnes : meilleure place (1 a 3) d'un joueur present dans les classements generaux
	for _, p in ipairs(Players:GetPlayers()) do
		local meilleur = nil
		for _, c in ipairs(CC.CATEGORIES) do
			for rang, e in ipairs(cache[c.id] or {}) do
				if rang > 3 then break end
				if e.id == p.UserId and (not meilleur or rang < meilleur) then meilleur = rang end
			end
		end
		p:SetAttribute("CasinoCouronne", meilleur)
	end
	M.MiseAJour:Fire(cache)
	RE_Maj:FireAllClients()
end
M.MiseAJour = Instance.new("BindableEvent")
function M.Cache(id) return cache[id] end

-- ===== acces des joueurs =====
local derniere = {}
local prochaine = os.time()
RF_Lire.OnServerInvoke = function(player, id)
	if os.clock() - (derniere[player] or 0) < 0.15 then return nil end
	derniere[player] = os.clock()
	if id == nil then return { liste = LISTE } end
	if type(id) ~= "string" then return nil end
	local l = cache[id] or {}
	local maPlace = nil
	for i, e in ipairs(l) do if e.id == player.UserId then maPlace = i break end end
	local d = Profils.Donnees(player)
	return { id = id, entrees = l, maPlace = maPlace, maValeur = d and valeur(d, id) or 0, prochaineLecture = prochaine }
end

-- boucles
task.spawn(function()
	task.wait(5)
	while true do
		for _, p in ipairs(Players:GetPlayers()) do pcall(ecrire, p) end
		pcall(lireTout)
		prochaine = os.time() + CC.LECTURE_SECONDES
		task.wait(CC.LECTURE_SECONDES)
	end
end)
task.spawn(function()
	while true do
		task.wait(CC.ECRITURE_SECONDES)
		for _, p in ipairs(Players:GetPlayers()) do pcall(ecrire, p) end
	end
end)
Players.PlayerRemoving:Connect(function(p) pcall(ecrire, p, true); ecrit[p] = nil; derniere[p] = nil end)
game:BindToClose(function() for _, p in ipairs(Players:GetPlayers()) do pcall(ecrire, p, true) end end)

-- passerelle de test (Studio uniquement)
if RunService:IsStudio() then
	local ss = game:GetService("ServerStorage")
	local b = ss:FindFirstChild("TestClassements") or Instance.new("BindableFunction")
	b.Name = "TestClassements"; b.Parent = ss
	b.OnInvoke = function(action, player)
		if action == "ecrire" then ecrire(player, true) return true end
		if action == "lire" then lireTout() return cache end
	end
end

return M
