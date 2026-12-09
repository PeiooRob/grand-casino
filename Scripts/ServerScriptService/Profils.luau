-- Profils : chargement et sauvegarde SECURISES des donnees des joueurs (DataStore).
--  * verrou de session : un joueur ne peut pas etre charge sur deux serveurs a la fois (anti-duplication)
--  * si le chargement echoue, on NE cree PAS de profil par defaut sur le serveur en ligne (le joueur est
--    renvoye) : on n'ecrase donc jamais des donnees existantes avec des valeurs par defaut
--  * les champs manquants (nouvelles fonctionnalites) sont ajoutes sans toucher aux valeurs existantes
--  * Economie V2 : les 1 000 Credits de depart font partie du profil PAR DEFAUT, cree une seule fois (aucune donnee
--    existante) ; compteurs TotalDepense / CompteursDepuis ajoutes ; profils de TEST isoles (Studio uniquement)
local Players = game:GetService("Players")
local DSS = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local CFG = require(RS:WaitForChild("CasinoConfig"))

local M = {}
local NOM_STORE = "CasinoProfils_v1"
local DUREE_VERROU = 600          -- un verrou de plus de 10 min est considere comme abandonne (serveur plante)
local INTERVALLE_SAUVEGARDE = 60

local store = nil
local function getStore()
	if not store then store = DSS:GetDataStore(NOM_STORE) end
	return store
end
function M._utiliserStore(s) store = s end   -- reserve aux tests

local profils = {}        -- [player] = { Donnees, Cle, SansSauvegarde, Rev, RevSauvee }
local auChargement = {}

local function copie(t)
	if type(t) ~= "table" then return t end
	local o = {}
	for k, v in pairs(t) do o[k] = copie(v) end
	return o
end
M.Copie = copie

local function parDefaut()
	return {
		Version = 1, CreeLe = os.time(),
		Credits = CFG.CREDITS_DEPART, Xp = 0, Niveau = 1, Prestige = 0, Vip = "Aucun", Rang = "Rookie",
		Inventaire = {}, Equipe = {}, Titres = {}, TitreActif = "",
		Quotidien = { Serie = 0, DernierJour = 0 },
		Missions = { Terminees = {} }, Saison = {}, Historique = {}, Stats = {},
		-- Economie V2 : credits depenses (compteur demarre a CompteursDepuis ; 0 pour les profils existants, non reconstitue)
		TotalDepense = 0, CompteursDepuis = os.time(),
	}
end
M.ParDefaut = parDefaut

-- ajoute les champs absents SANS modifier ceux qui existent
local function completer(donnees)
	local def = parDefaut()
	for k, v in pairs(def) do
		if donnees[k] == nil then
			donnees[k] = v
		elseif type(v) == "table" and type(donnees[k]) == "table" then
			for k2, v2 in pairs(v) do
				if donnees[k][k2] == nil then donnees[k][k2] = v2 end
			end
		end
	end
	return donnees
end
M.Completer = completer

-- Lecture + prise du verrou. Retourne "ok", enregistrement | "verrou" | "erreur", message
function M._chargerBrut(cle, essaisMax, attente, st)
	essaisMax = essaisMax or 6
	attente = attente or 4
	for essai = 1, essaisMax do
		local ok, res = pcall(function()
			return (st or getStore()):UpdateAsync(cle, function(ancien)
				local now = os.time()
				if type(ancien) == "table" and ancien.Verrou and ancien.Verrou.JobId ~= game.JobId and now - ancien.Verrou.T < DUREE_VERROU then
					return nil   -- verrouille par un autre serveur : on n'ecrit rien
				end
				local rec = (type(ancien) == "table") and ancien or {}
				rec.Verrou = { JobId = game.JobId, T = now }
				return rec
			end)
		end)
		if not ok then return "erreur", tostring(res) end
		if res ~= nil then return "ok", res end
		if essai < essaisMax then task.wait(attente) end
	end
	return "verrou", nil
end

-- Ecriture. Ne remplace JAMAIS les donnees si le verrou appartient a un autre serveur.
function M._ecrireBrut(cle, snapshot, liberer, st)
	local ok, res = pcall(function()
		return (st or getStore()):UpdateAsync(cle, function(ancien)
			if type(ancien) == "table" and ancien.Verrou and ancien.Verrou.JobId ~= game.JobId then return nil end
			return { Donnees = snapshot, Verrou = (not liberer) and { JobId = game.JobId, T = os.time() } or nil }
		end)
	end)
	return ok and res ~= nil, ok and "verrou_perdu" or tostring(res)
end

-- donnees d'un enregistrement lu : profil PAR DEFAUT (1 000 Credits) seulement s'il n'existe aucune donnee
function M._donneesDepuis(rec)
	local donnees = type(rec) == "table" and rec.Donnees or nil
	local nouveau = type(donnees) ~= "table"
	if nouveau then donnees = parDefaut() end
	return completer(donnees), nouveau
end

function M.Obtenir(player) return profils[player] end
function M.Donnees(player) local p = profils[player]; return p and p.Donnees end
function M.EstCharge(player) return profils[player] ~= nil end

function M.Marquer(player)
	local p = profils[player]
	if p then p.Rev += 1 end
end

-- fn(player, donnees) est appelee quand le profil est pret (et tout de suite pour les profils deja charges)
function M.AuChargement(fn)
	table.insert(auChargement, fn)
	for pl, p in pairs(profils) do task.spawn(fn, pl, p.Donnees) end
end

function M.Charger(player)
	if profils[player] then return profils[player] end
	local cle = "J_" .. player.UserId
	local statut, rec = M._chargerBrut(cle)
	if not player.Parent then
		if statut == "ok" then M._ecrireBrut(cle, rec.Donnees, true) end
		return nil
	end
	local profil
	if statut == "ok" then
		local donnees, nouveau = M._donneesDepuis(rec)
		profil = { Donnees = donnees, Cle = cle, SansSauvegarde = false, Rev = nouveau and 1 or 0, RevSauvee = 0 }
	elseif RunService:IsStudio() then
		warn(("[Profils] Chargement impossible (%s : %s). Profil TEMPORAIRE : rien ne sera sauvegarde. Activez 'Enable Studio Access to API Services' dans les parametres du jeu pour tester la sauvegarde."):format(statut, tostring(rec)))
		profil = { Donnees = parDefaut(), Cle = cle, SansSauvegarde = true, Rev = 0, RevSauvee = 0 }
		player:SetAttribute("CasinoSansSauvegarde", true)
	else
		warn(("[Profils] Chargement impossible pour %d (%s : %s) : joueur renvoye pour proteger ses donnees."):format(player.UserId, statut, tostring(rec)))
		player:Kick("Vos données n'ont pas pu être chargées. Pour protéger votre progression, réessayez dans quelques instants.")
		return nil
	end
	profils[player] = profil
	for _, fn in ipairs(auChargement) do task.spawn(fn, player, profil.Donnees) end
	return profil
end

function M.Sauvegarder(player, liberer)
	local p = profils[player]
	if not p or p.SansSauvegarde then return false end
	if p.Rev == p.RevSauvee and not liberer then return true end
	local rev = p.Rev
	local ok, err = M._ecrireBrut(p.Cle, copie(p.Donnees), liberer)
	if ok then
		p.RevSauvee = rev
		return true
	end
	warn(("[Profils] Sauvegarde echouee pour %s : %s"):format(player.Name, tostring(err)))
	return false
end

-- ===== Profils de TEST isoles (Studio uniquement) =====
-- Le vrai profil est mis de cote (ni modifie, ni sauvegarde pendant le test) ; le profil de test n'est jamais sauvegarde
-- ni ecrit dans les classements (attribut CasinoSansSauvegarde) ; M._finTest remet le vrai profil en place.
local isoles = {}
function M._isolerTest(player, donnees)
	if not RunService:IsStudio() then return false, "studio_uniquement" end
	local p = profils[player]
	if not p then return false, "profil_absent" end
	if not isoles[player] then isoles[player] = { profil = p, attr = player:GetAttribute("CasinoSansSauvegarde") } end
	local d = completer(type(donnees) == "table" and copie(donnees) or parDefaut())
	profils[player] = { Donnees = d, Cle = "TEST_" .. player.UserId, SansSauvegarde = true, Rev = 0, RevSauvee = 0, Test = true }
	player:SetAttribute("CasinoSansSauvegarde", true)
	player:SetAttribute("CasinoProfilTest", true)
	return true, d
end
function M._finTest(player)
	local s = isoles[player]
	if not s then return false end
	profils[player] = s.profil
	isoles[player] = nil
	player:SetAttribute("CasinoSansSauvegarde", s.attr)
	player:SetAttribute("CasinoProfilTest", nil)
	return true
end
function M._estTest(player) return isoles[player] ~= nil end

local function quitter(player)
	if isoles[player] then M._finTest(player) end   -- le vrai profil est toujours celui qui est sauvegarde
	local p = profils[player]
	if not p then return end
	for essai = 1, 3 do
		if M.Sauvegarder(player, true) or p.SansSauvegarde then break end
		task.wait(2)
	end
	profils[player] = nil
end

function M.Demarrer()
	if M._demarre then return end
	M._demarre = true
	Players.PlayerAdded:Connect(function(pl) task.spawn(M.Charger, pl) end)
	for _, pl in ipairs(Players:GetPlayers()) do task.spawn(M.Charger, pl) end
	Players.PlayerRemoving:Connect(function(pl) task.spawn(quitter, pl) end)
	task.spawn(function()
		while true do
			task.wait(INTERVALLE_SAUVEGARDE)
			for pl in pairs(profils) do task.spawn(M.Sauvegarder, pl, false) end
		end
	end)
	game:BindToClose(function()
		local restants = 0
		for pl in pairs(profils) do
			restants += 1
			task.spawn(function() quitter(pl); restants -= 1 end)
		end
		local t0 = os.clock()
		while restants > 0 and os.clock() - t0 < 25 do task.wait(0.2) end
	end)
end

return M
