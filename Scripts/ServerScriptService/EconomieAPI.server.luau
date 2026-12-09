-- EconomieAPI : passerelle SECURISEE entre l'interface et le systeme economique.
-- Le client ne peut que DEMANDER ; chaque decision (solde, doublon, disponibilite, jour) est prise ici.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SSS = script.Parent
local CFG = require(RS:WaitForChild("CasinoConfig"))
local Profils = require(SSS:WaitForChild("Profils"))
local Portefeuille = require(SSS:WaitForChild("Portefeuille"))
local Progression = require(SSS:WaitForChild("Progression"))
local Quotidien = require(SSS:WaitForChild("Quotidien"))
local Boutique = require(SSS:WaitForChild("Boutique"))
local Cosmetiques = require(SSS:WaitForChild("Cosmetiques"))

local remotes = RS:WaitForChild("EconomieRemotes")
local API = Instance.new("RemoteFunction")
API.Name = "API"
API.Parent = remotes

local debit = {}
local function autorise(player)
	local t = os.clock()
	local r = debit[player]
	if not r or t - r.t > 1 then r = { t = t, n = 0 }; debit[player] = r end
	r.n += 1
	return r.n <= 8
end
Players.PlayerRemoving:Connect(function(p) debit[p] = nil end)

local function etat(player)
	local d = Profils.Donnees(player)
	if not d then return { ok = false, erreur = "profil_non_charge" } end
	local _, dans, besoin = Progression.NiveauPourXp(d.Xp)
	local nb = 0
	for _ in pairs(d.Inventaire) do nb += 1 end
	return {
		ok = true, credits = d.Credits, xp = d.Xp, niveau = d.Niveau, xpDansNiveau = dans, xpBesoin = besoin, vip = d.Rang or d.Vip, rang = d.Rang, vipPayant = d.Vip,
		creeLe = d.CreeLe, nbObjets = nb, sansSauvegarde = player:GetAttribute("CasinoSansSauvegarde") == true,
		quotidien = Quotidien.Statut(player), boutique = Boutique.Liste(player), equipe = Profils.Copie(d.Equipe),
	}
end

API.OnServerInvoke = function(player, action, arg)
	if type(action) ~= "string" then return { ok = false, erreur = "requete_invalide" } end
	if not autorise(player) then return { ok = false, erreur = "trop_rapide" } end
	if action == "etat" then
		return etat(player)
	elseif action == "historique" then
		return { ok = true, historique = Portefeuille.Historique(player, 60) }
	elseif action == "reclamer" then
		local ok, res = Quotidien.Reclamer(player)
		if ok then return { ok = true, jour = res.jour, montant = res.montant, texte = res.texte } end
		return { ok = false, erreur = res }
	elseif action == "acheter" or action == "equiper" or action == "retirer" then
		if type(arg) ~= "string" or #arg > 40 then return { ok = false, erreur = "requete_invalide" } end
		local f = (action == "acheter") and Boutique.Acheter or (action == "equiper" and Boutique.Equiper or Boutique.Retirer)
		local ok, res = f(player, arg)
		if ok then
			Cosmetiques.Appliquer(player)
			return { ok = true, solde = (action == "acheter") and res or nil }
		end
		return { ok = false, erreur = res }
	end
	return { ok = false, erreur = "action_inconnue" }
end

-- cosmetiques : appliques au chargement du profil et a chaque apparition du personnage
local function appliquerQuandPret(player)
	task.spawn(function()
		for _ = 1, 50 do
			if Profils.EstCharge(player) and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then break end
			task.wait(0.2)
		end
		Cosmetiques.Appliquer(player)
	end)
end
local function suivre(player)
	player.CharacterAdded:Connect(function() appliquerQuandPret(player) end)
	appliquerQuandPret(player)
end
Players.PlayerAdded:Connect(suivre)
for _, p in ipairs(Players:GetPlayers()) do suivre(p) end
Profils.AuChargement(function(p) appliquerQuandPret(p) end)
print("[EconomieAPI] pret")
