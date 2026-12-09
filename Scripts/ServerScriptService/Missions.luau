-- Missions : quotidiennes (3, renouvelees a minuit heure francaise), hebdomadaires (3, chaque lundi),
-- succes permanents, et coffre du jour (contenu fixe) quand les 3 quotidiennes sont terminees.
-- Tout est decide ici, cote serveur : le client ne fait qu'afficher et demander a reclamer.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CFG = require(RS:WaitForChild("CasinoConfig"))
local Profils = require(script.Parent:WaitForChild("Profils"))
local Portefeuille = require(script.Parent:WaitForChild("Portefeuille"))
local Progression = require(script.Parent:WaitForChild("Progression"))
local MC = CFG.MISSIONS

local M = {}
local remotes = RS:FindFirstChild("MissionsRemotes") or Instance.new("Folder")
remotes.Name = "MissionsRemotes"; remotes.Parent = RS
local function remote(classe, nom) local r = remotes:FindFirstChild(nom) or Instance.new(classe); r.Name = nom; r.Parent = remotes; return r end
local RF_Etat = remote("RemoteFunction", "Etat")
local RF_Reclamer = remote("RemoteFunction", "Reclamer")
local RE_Maj = remote("RemoteEvent", "Maj")

-- definitions indexees par id
local DEF = {}
for _, liste in ipairs({ MC.QUOTIDIENNES_SIMPLES, MC.QUOTIDIENNES_DIFFICILES, MC.HEBDOMADAIRES, MC.SUCCES_PALIERS }) do
	for _, d in ipairs(liste) do DEF[d.id] = d end
end
-- succes "premiere victoire" pour chaque jeu
local SUCCES = {}
for _, d in ipairs(MC.SUCCES_PALIERS) do SUCCES[#SUCCES + 1] = d end
local jeuxTries = {}
for jeu in pairs(CFG.ARCADE.jeux) do jeuxTries[#jeuxTries + 1] = jeu end
table.sort(jeuxTries)
for _, jeu in ipairs(jeuxTries) do
	local d = { id = "premiere_" .. jeu, texte = "Gagner une partie : " .. (CFG.ARCADE.noms[jeu] or jeu), type = "premiereVictoire", jeu = jeu, but = 1, credits = MC.SUCCES_PREMIERE_VICTOIRE.credits, xp = MC.SUCCES_PREMIERE_VICTOIRE.xp }
	DEF[d.id] = d; SUCCES[#SUCCES + 1] = d
end
local JEUX_CARTES = { rami = true, huit_americain = true, belote = true }

local function tirer(liste, n, rnd)
	local idx = {}
	for i = 1, #liste do idx[i] = i end
	for i = #idx, 2, -1 do local j = rnd:NextInteger(1, i); idx[i], idx[j] = idx[j], idx[i] end
	local r = {}
	for i = 1, math.min(n, #idx) do r[#r + 1] = { id = liste[idx[i]].id, prog = 0 } end
	return r
end

-- etat des missions du joueur, renouvele si le jour ou la semaine a change
local function etat(player, d)
	d.Missions = type(d.Missions) == "table" and d.Missions or {}
	local ms = d.Missions
	local jour, semaine = CFG.JourParis(), CFG.SemaineParis()
	if ms.jour ~= jour then
		local rnd = Random.new(player.UserId * 31 + jour)
		ms.jour = jour
		ms.q = tirer(MC.QUOTIDIENNES_SIMPLES, MC.NB_SIMPLES, rnd)
		for _, x in ipairs(tirer(MC.QUOTIDIENNES_DIFFICILES, MC.NB_DIFFICILES, rnd)) do table.insert(ms.q, x) end
		ms.coffre = false
		ms.zones = {}
	end
	if ms.semaine ~= semaine then
		local rnd = Random.new(player.UserId * 17 + semaine)
		ms.semaine = semaine
		ms.h = tirer(MC.HEBDOMADAIRES, MC.NB_HEBDOMADAIRES, rnd)
	end
	ms.succes = type(ms.succes) == "table" and ms.succes or {}
	return ms
end

local function valeurSucces(d, def)
	local s = d.Stats or {}
	if def.type == "niveau" then return d.Niveau or 1 end
	if def.type == "totalParties" then return s.Parties or 0 end
	if def.type == "totalVictoires" then return s.Victoires or 0 end
	if def.type == "totalActif" then return s.TempsActif or 0 end
	if def.type == "premiereVictoire" then return (s.Jeux and s.Jeux[def.jeu] and s.Jeux[def.jeu].v or 0) > 0 and 1 or 0 end
	return 0
end

-- nombre de recompenses en attente (pastille sur le bouton QUESTS)
local function aReclamer(d, ms)
	local n = 0
	for _, liste in ipairs({ ms.q or {}, ms.h or {} }) do
		for _, x in ipairs(liste) do local def = DEF[x.id]; if def and x.prog >= def.but and not x.rec then n += 1 end end
	end
	local toutes = true
	for _, x in ipairs(ms.q or {}) do local def = DEF[x.id]; if not def or x.prog < def.but then toutes = false end end
	if toutes and not ms.coffre then n += 1 end
	for _, def in ipairs(SUCCES) do
		if valeurSucces(d, def) >= def.but and not ms.succes[def.id] then n += 1 end
	end
	return n
end

local function vue(player)
	local d = Profils.Donnees(player)
	if not d then return nil end
	local ms = etat(player, d)
	local function liste(src)
		local r = {}
		for _, x in ipairs(src or {}) do
			local def = DEF[x.id]
			if def then r[#r + 1] = { id = x.id, texte = def.texte, prog = math.min(x.prog, def.but), but = def.but, credits = def.credits, xp = def.xp, rec = x.rec == true, actif = def.type == "actif" } end
		end
		return r
	end
	local toutes = true
	for _, x in ipairs(ms.q or {}) do local def = DEF[x.id]; if not def or x.prog < def.but then toutes = false end end
	local succes = {}
	for _, def in ipairs(SUCCES) do
		local v = valeurSucces(d, def)
		succes[#succes + 1] = { id = def.id, texte = def.texte, prog = math.min(v, def.but), but = def.but, credits = def.credits, xp = def.xp, rec = ms.succes[def.id] == true, actif = def.type == "totalActif" }
	end
	return {
		quotidiennes = liste(ms.q), hebdomadaires = liste(ms.h), succes = succes,
		coffre = { credits = MC.COFFRE_JOUR.credits, xp = MC.COFFRE_JOUR.xp, pret = toutes, rec = ms.coffre == true },
		finJour = os.time() + CFG.SecondesAvantMinuitParis(),
		aReclamer = aReclamer(d, ms),
	}
end

local function publier(player, notif)
	local v = vue(player)
	if not v then return end
	player:SetAttribute("CasinoMissionsAReclamer", v.aReclamer)
	RE_Maj:FireClient(player, v, notif)
end

-- progression : appelee par les jeux et le suivi d'activite
local function avancer(player, d, ms, liste, typ, valeur, mode)
	local terminees = {}
	for _, x in ipairs(liste or {}) do
		local def = DEF[x.id]
		if def and def.type == typ and x.prog < def.but then
			if mode == "max" then x.prog = math.max(x.prog, valeur) else x.prog += valeur end
			if x.prog >= def.but then terminees[#terminees + 1] = def.texte end
		end
	end
	return terminees
end

function M.Evenement(player, typ, info)
	local d = Profils.Donnees(player)
	if not d then return end
	info = info or {}
	local ms = etat(player, d)
	local avant = aReclamer(d, ms)
	local fini = {}
	local function maj(t, v, mode)
		for _, l in ipairs({ ms.q, ms.h }) do for _, txt in ipairs(avancer(player, d, ms, l, t, v, mode)) do fini[#fini + 1] = txt end end
	end
	if typ == "partie" then
		maj("parties", 1)
		if info.victoire then maj("victoires", 1) end
		if info.victoire and info.defi then maj("defi", 1) end
		if info.victoire and JEUX_CARTES[info.jeu] then maj("victoireCartes", 1) end
		if info.record then maj("record", 1) end
		maj("serie", info.serie or 0, "max")
	elseif typ == "actif" then
		maj("actif", info.secondes or 0)
	elseif typ == "zone" and info.zone then
		ms.zones = ms.zones or {}
		if not ms.zones[info.zone] then
			ms.zones[info.zone] = true
			local n = 0 for _ in pairs(ms.zones) do n += 1 end
			maj("zones", n, "max")
		end
	elseif typ == "ami" then
		maj("ami", 1, "max")
	elseif typ == "recompense" and info.raison == "arcade:labyrinthe" then
		maj("labyrinthe", 1)
	end
	Profils.Marquer(player)
	local apres = aReclamer(d, ms)
	if #fini > 0 or apres ~= avant then
		publier(player, #fini > 0 and ("Mission terminée : " .. fini[1]) or (apres > avant and "Un succès est à réclamer !" or nil))
	end
end

-- reclamation (validee ici)
local dernier = {}
local function reclamer(player, genre, id)
	if os.clock() - (dernier[player] or 0) < 0.4 then return { ok = false, erreur = "trop_vite" } end
	dernier[player] = os.clock()
	local d = Profils.Donnees(player)
	if not d or type(genre) ~= "string" then return { ok = false, erreur = "profil" } end
	local ms = etat(player, d)
	local credits, xp, nom = 0, 0, nil
	if genre == "quotidienne" or genre == "hebdomadaire" then
		if type(id) ~= "string" then return { ok = false } end
		local liste = genre == "quotidienne" and ms.q or ms.h
		for _, x in ipairs(liste or {}) do
			if x.id == id then
				local def = DEF[id]
				if not def or x.prog < def.but then return { ok = false, erreur = "pas_finie" } end
				if x.rec then return { ok = false, erreur = "deja" } end
				x.rec = true; credits, xp, nom = def.credits, def.xp, def.texte
			end
		end
	elseif genre == "coffre" then
		for _, x in ipairs(ms.q or {}) do local def = DEF[x.id]; if not def or x.prog < def.but then return { ok = false, erreur = "pas_fini" } end end
		if ms.coffre then return { ok = false, erreur = "deja" } end
		ms.coffre = true; credits, xp, nom = MC.COFFRE_JOUR.credits, MC.COFFRE_JOUR.xp, "Coffre du jour"
	elseif genre == "succes" then
		local def = DEF[id]
		if not def or (def.type ~= "premiereVictoire" and def.type ~= "niveau" and not tostring(def.type):find("^total")) then return { ok = false } end
		if valeurSucces(d, def) < def.but then return { ok = false, erreur = "pas_fini" } end
		if ms.succes[id] then return { ok = false, erreur = "deja" } end
		ms.succes[id] = true; credits, xp, nom = def.credits, def.xp, def.texte
	end
	if not nom then return { ok = false, erreur = "inconnue" } end
	Profils.Marquer(player)
	if credits > 0 then Portefeuille.Gagner(player, credits, "Mission", nom) end
	if xp > 0 then Progression.AjouterXp(player, xp, "mission") end
	publier(player)
	return { ok = true, credits = credits, xp = xp }
end

RF_Reclamer.OnServerInvoke = reclamer

local derniereVue = {}
RF_Etat.OnServerInvoke = function(player)
	if os.clock() - (derniereVue[player] or 0) < 0.3 then return nil end
	derniereVue[player] = os.clock()
	return vue(player)
end

Profils.AuChargement(function(player) task.defer(publier, player) end)
Players.PlayerRemoving:Connect(function(p) dernier[p] = nil; derniereVue[p] = nil end)

-- passerelle de test (Studio uniquement)
if RunService:IsStudio() then
	local ss = game:GetService("ServerStorage")
	local b = ss:FindFirstChild("TestMissions") or Instance.new("BindableFunction")
	b.Name = "TestMissions"; b.Parent = ss
	b.OnInvoke = function(action, player, ...)
		if action == "evenement" then M.Evenement(player, ...) return vue(player) end
		if action == "vue" then return vue(player) end
		if action == "reclamer" then return reclamer(player, ...) end
	end
end

return M
