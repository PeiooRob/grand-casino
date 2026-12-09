-- VaultAcces : passage secret vers The Vault (livre de la bibliotheque du hall), retour par l'ascenseur secret,
-- et coffre secret quotidien. Le serveur verifie la zone (niveau 25) avant de faire passer le joueur.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local CFG = require(RS:WaitForChild("CasinoConfig"))
local Profils = require(script.Parent:WaitForChild("Profils"))
local Zones = require(script.Parent:WaitForChild("Zones"))
local Recompenses = require(script.Parent:WaitForChild("Recompenses"))

local remotes = RS:FindFirstChild("VaultRemotes") or Instance.new("Folder"); remotes.Name = "VaultRemotes"; remotes.Parent = RS
local RE_Passage = remotes:FindFirstChild("Passage") or Instance.new("RemoteEvent"); RE_Passage.Name = "Passage"; RE_Passage.Parent = remotes
local RE_Message = remotes:FindFirstChild("Message") or Instance.new("RemoteEvent"); RE_Message.Name = "Message"; RE_Message.Parent = remotes

local ARRIVEE = CFrame.lookAt(Vector3.new(0, -56.5, -22), Vector3.new(0, -56.5, 0))
local RETOUR = CFrame.lookAt(Vector3.new(-110, 3.5, -63), Vector3.new(-100, 3.5, -63))
local occupe = {}

local function prompt(part, action, objet, distance, duree)
	local att = Instance.new("Attachment"); att.Parent = part
	local pp = Instance.new("ProximityPrompt"); pp.ActionText = action; pp.ObjectText = objet; pp.KeyboardKeyCode = Enum.KeyCode.E
	pp.MaxActivationDistance = distance; pp.HoldDuration = duree or 0; pp.RequiresLineOfSight = false; pp.Parent = att
	return pp
end
local function deplacer(player, cf)
	if occupe[player] then return end
	occupe[player] = true
	RE_Passage:FireClient(player)          -- fondu au noir cote joueur
	task.wait(0.6)
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if hrp then hrp.CFrame = cf end
	task.wait(0.4)
	occupe[player] = nil
end

-- entree : le livre secret
local livre = workspace:WaitForChild("GrandCasino"):WaitForChild("RezDeChausseeNeon"):WaitForChild("BibliothequeSecrete"):WaitForChild("LivreSecret")
prompt(livre, "Tirer le livre", "???", 6, 1).Triggered:Connect(function(player)
	if Zones.APlace(player, "vault") then
		deplacer(player, ARRIVEE)
	else
		local z = Zones.ParId.vault
		RE_Message:FireClient(player, ("Un mécanisme résiste... Il faut être niveau %d."):format(z and z.niveau or 25))
	end
end)

-- sortie : la borne de l'ascenseur secret
local tv = workspace:WaitForChild("TheVault")
prompt(tv:WaitForChild("AscenseurSecret"):WaitForChild("BorneRemonter"), "Remonter", "Ascenseur secret", 8).Triggered:Connect(function(player) deplacer(player, RETOUR) end)

-- coffre secret : une fois par jour (minuit heure francaise)
prompt(tv:WaitForChild("CoffreSecret"):WaitForChild("Coffre"), "Ouvrir le coffre", "Coffre secret", 7, 1.5).Triggered:Connect(function(player)
	local d = Profils.Donnees(player)
	if not d or not Zones.APlace(player, "vault") then return end
	-- Economie V2 : recompense quotidienne HORS rendement (EconomieConfig.COFFRES.vault), marquee ouverte seulement
	-- apres un versement reussi (Recompenses.OuvrirCoffre)
	local ok, donne, xp = Recompenses.OuvrirCoffre(player, "vault")
	if ok then
		RE_Message:FireClient(player, ("Coffre secret ouvert : +%d Crédits, +%d XP !"):format(donne or 0, xp or 0))
	elseif donne == "deja" then
		RE_Message:FireClient(player, "Le coffre est vide pour aujourd'hui. Reviens demain !")
	else
		RE_Message:FireClient(player, "Le coffre est coincé : rien n'a été perdu, réessaie dans un instant.")
	end
end)
Players.PlayerRemoving:Connect(function(p) occupe[p] = nil end)
