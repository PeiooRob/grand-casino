-- AnalyseEconomie : donnees de l'economie pour le PROPRIETAIRE du jeu uniquement (outil interne).
-- Le serveur verifie l'identite a chaque demande : un autre joueur ne recoit rien.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Journal = require(script.Parent:WaitForChild("JournalEconomie"))
local Profils = require(script.Parent:WaitForChild("Profils"))

local ADMINS = {}   -- identifiants Roblox supplementaires autorises (ex. { 12345678 })
local function autorise(p)
	if RunService:IsStudio() then return true end
	if game.CreatorType == Enum.CreatorType.User and p.UserId == game.CreatorId then return true end
	return table.find(ADMINS, p.UserId) ~= nil
end

local remotes = RS:WaitForChild("EconomieRemotes")
local rf = Instance.new("RemoteFunction"); rf.Name = "Analyse"; rf.Parent = remotes
local derniere = {}
rf.OnServerInvoke = function(p)
	if not autorise(p) then return nil end
	if os.clock() - (derniere[p] or 0) < 3 then return { erreur = "Patientez quelques secondes." } end
	derniere[p] = os.clock()
	local sess = Journal.Session()
	local enLigne, total = {}, 0
	for _, pl in ipairs(Players:GetPlayers()) do
		local d = Profils.Donnees(pl)
		if d then enLigne[#enLigne + 1] = { nom = pl.Name, credits = d.Credits, niveau = d.Niveau }; total += d.Credits end
	end
	table.sort(enLigne, function(a, b) return a.credits > b.credits end)
	return { session = { debut = sess.debut, cree = sess.cree, depense = sess.depense, sources = sess.sources }, jours = Journal.Jours(7), enLigne = enLigne, totalDetenu = total }
end
Players.PlayerAdded:Connect(function(p) if autorise(p) then p:SetAttribute("CasinoAdmin", true) end end)
for _, p in ipairs(Players:GetPlayers()) do if autorise(p) then p:SetAttribute("CasinoAdmin", true) end end
Players.PlayerRemoving:Connect(function(p) derniere[p] = nil end)
