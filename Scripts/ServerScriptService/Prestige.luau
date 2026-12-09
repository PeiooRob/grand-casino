-- Prestige : renaissance (rebirth). Remet le niveau a 1 et garde 25 % des Credits, en echange d'un prestige permanent :
-- +10 % d'XP par prestige (max +30 %), titre "Prestige I, II...", aura, acces au Grand Palace, classement Prestige.
-- Les zones deja debloquees et les objets restent acquis.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CFG = require(RS:WaitForChild("CasinoConfig"))
local Profils = require(script.Parent:WaitForChild("Profils"))
local Portefeuille = require(script.Parent:WaitForChild("Portefeuille"))
local Progression = require(script.Parent:WaitForChild("Progression"))
local P = CFG.PRESTIGE

local M = {}
local remotes = RS:FindFirstChild("PrestigeRemotes") or Instance.new("Folder")
remotes.Name = "PrestigeRemotes"; remotes.Parent = RS
local function remote(c, n) local r = remotes:FindFirstChild(n) or Instance.new(c); r.Name = n; r.Parent = remotes; return r end
local RF_Info = remote("RemoteFunction", "Info")
local RF_Renaitre = remote("RemoteFunction", "Renaitre")
local RE_Fete = remote("RemoteEvent", "Fete")

local function publier(player, d)
	player:SetAttribute("CasinoPrestige", d.Prestige or 0)
end

function M.Info(player)
	local d = Profils.Donnees(player)
	if not d then return nil end
	local p = d.Prestige or 0
	local pal = CFG.PalierPrestige(p)
	return {
		prestige = p, max = P.MAX, niveau = d.Niveau or 1, credits = d.Credits or 0,
		requisNiveau = pal.niveau, requisCredits = pal.credits,
		possible = p < P.MAX and (d.Niveau or 1) >= pal.niveau and (d.Credits or 0) >= pal.credits,
		bonusActuel = CFG.BonusXpPrestige(p), bonusSuivant = CFG.BonusXpPrestige(p + 1),
		garde = P.GARDE_CREDITS, prochainTitre = "Prestige " .. (P.CHIFFRES[p + 1] or tostring(p + 1)),
	}
end

local enCours = {}
function M.Renaitre(player)
	if enCours[player] then return { ok = false, erreur = "en_cours" } end
	local d = Profils.Donnees(player)
	if not d then return { ok = false, erreur = "profil" } end
	local info = M.Info(player)
	if not info.possible then return { ok = false, erreur = "conditions" } end
	enCours[player] = true
	local garde = math.floor(d.Credits * P.GARDE_CREDITS)
	local retire = d.Credits - garde
	local ok = true
	if retire > 0 then ok = Portefeuille.Depenser(player, retire, "Prestige", "Renaissance " .. info.prochainTitre) end
	if not ok then enCours[player] = nil; return { ok = false, erreur = "credits" } end
	d.Prestige = (d.Prestige or 0) + 1
	d.Xp = 0
	d.Niveau = 1
	d.Rang = Progression.RangPourNiveau(1)
	d.Titres = type(d.Titres) == "table" and d.Titres or {}
	d.Titres[info.prochainTitre] = true
	d.TitreActif = info.prochainTitre
	Profils.Marquer(player)
	Portefeuille.Rafraichir(player)
	publier(player, d)
	pcall(function() require(script.Parent:WaitForChild("Zones")).Verifier(player, false) end)
	pcall(function() require(script.Parent:WaitForChild("EffetsTemporaires")).Publier(player) end)
	RE_Fete:FireAllClients(player, d.Prestige)
	enCours[player] = nil
	return { ok = true, prestige = d.Prestige, garde = garde }
end

local derniere = {}
RF_Info.OnServerInvoke = function(player)
	if os.clock() - (derniere[player] or 0) < 0.2 then return nil end
	derniere[player] = os.clock()
	return M.Info(player)
end
RF_Renaitre.OnServerInvoke = function(player, confirmation)
	if confirmation ~= "JE_CONFIRME" then return { ok = false, erreur = "confirmation" } end
	return M.Renaitre(player)
end
Profils.AuChargement(function(player, d) publier(player, d) end)
Players.PlayerRemoving:Connect(function(p) derniere[p] = nil; enCours[p] = nil end)

-- passerelle de test (Studio uniquement)
if RunService:IsStudio() then
	local ss = game:GetService("ServerStorage")
	local b = ss:FindFirstChild("TestPrestige") or Instance.new("BindableFunction")
	b.Name = "TestPrestige"; b.Parent = ss
	b.OnInvoke = function(action, player, a)
		local d = Profils.Donnees(player)
		if action == "photo" then return { Credits = d.Credits, Xp = d.Xp, Niveau = d.Niveau, Rang = d.Rang, Prestige = d.Prestige, Titres = table.clone(d.Titres or {}), TitreActif = d.TitreActif } end
		if action == "restaurer" then for k, v in pairs(a) do d[k] = v end; Profils.Marquer(player); Portefeuille.Rafraichir(player); publier(player, d); return true end
		if action == "forcer" then d.Xp = a.xp; d.Niveau = Progression.NiveauPourXp(a.xp); d.Credits = a.credits; Portefeuille.Rafraichir(player); return M.Info(player) end
		if action == "renaitre" then return M.Renaitre(player) end
	end
end

return M
