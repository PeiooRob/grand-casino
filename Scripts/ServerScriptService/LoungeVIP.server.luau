-- LoungeVIP : avantages exclusifs du VIP Lounge (niveau 50).
-- Coffre dore quotidien (+600 Credits, +200 XP, EconomieConfig.COFFRES, hors rendement) et Alfred le majordome (boost XP +25 % pendant 30 min, une fois par jour,
-- titre "Habitué du Lounge" a la premiere visite). Le serveur verifie l'acces a la zone.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local CFG = require(RS:WaitForChild("CasinoConfig"))
local Profils = require(script.Parent:WaitForChild("Profils"))
local Zones = require(script.Parent:WaitForChild("Zones"))
local Recompenses = require(script.Parent:WaitForChild("Recompenses"))
local RE_Message = RS:WaitForChild("VaultRemotes"):WaitForChild("Message")
local LX = workspace:WaitForChild("GrandCasino"):WaitForChild("Niveau4_Luxe")
local BOOST_DUREE, BOOST_TAUX = 30 * 60, 25
local TITRE = "Habitué du Lounge"

local function prompt(part, action, objet)
	local att = Instance.new("Attachment"); att.Position = Vector3.new(0, 1, 0); att.Parent = part
	local pp = Instance.new("ProximityPrompt"); pp.ActionText = action; pp.ObjectText = objet; pp.KeyboardKeyCode = Enum.KeyCode.E
	pp.MaxActivationDistance = 9; pp.HoldDuration = 0.4; pp.RequiresLineOfSight = false; pp.Parent = att
	return pp
end
local function donnees(player)
	local d = Profils.Donnees(player)
	if not d or not Zones.APlace(player, "vip") then return nil end
	d.Lounge = type(d.Lounge) == "table" and d.Lounge or {}
	return d
end
local function majAttribut(player, d)
	local fin = tonumber(d and d.BoostLounge) or 0
	player:SetAttribute("BoostLoungeFin", fin > os.time() and fin or nil)
end

local function ouvrirCoffre(player)
	local d = donnees(player)
	if not d then return end
	-- Economie V2 : recompense quotidienne HORS rendement (EconomieConfig.COFFRES.lounge), marquee ouverte seulement
	-- apres un versement reussi (Recompenses.OuvrirCoffre)
	local ok, donne, xp = Recompenses.OuvrirCoffre(player, "lounge")
	if ok then
		RE_Message:FireClient(player, ("Coffre doré ouvert : +%d Crédits, +%d XP !"):format(donne or 0, xp or 0))
	elseif donne == "deja" then
		RE_Message:FireClient(player, "Le coffre doré est vide pour aujourd'hui. Reviens demain !")
	else
		RE_Message:FireClient(player, "Le coffre est coincé : rien n'a été perdu, réessaie dans un instant.")
	end
end
prompt(LX:WaitForChild("CoffreDore"):WaitForChild("Coffre"), "Ouvrir le coffre doré", "VIP Lounge").Triggered:Connect(ouvrirCoffre)

local alfred = LX:WaitForChild("Alfred")
local function parlerAlfred(player)
	local d = donnees(player)
	if not d then return end
	local premier = false
	d.Titres = type(d.Titres) == "table" and d.Titres or {}
	if not d.Titres[TITRE] then d.Titres[TITRE] = true; premier = true end
	local jour = CFG.JourParis()
	local msg
	if d.Lounge.boost == jour then
		msg = "Alfred : « Votre boost du jour a déjà été servi, Monsieur. Revenez demain. »"
	else
		d.Lounge.boost = jour
		d.BoostLounge = os.time() + BOOST_DUREE
		msg = ("Alfred : « Bienvenue au VIP Lounge. Voici votre boost : +%d %% d'XP pendant 30 minutes. »"):format(BOOST_TAUX)
	end
	if premier then msg = msg .. "  Nouveau titre : " .. TITRE .. " !" end
	Profils.Marquer(player)
	majAttribut(player, d)
	RE_Message:FireClient(player, msg)
end
prompt(alfred:WaitForChild("HumanoidRootPart"), "Parler", "Alfred · Majordome").Triggered:Connect(parlerAlfred)

-- point de test, uniquement dans Studio
if game:GetService("RunService"):IsStudio() then
	local bf = game.ServerStorage:FindFirstChild("TestLounge") or Instance.new("BindableFunction"); bf.Name = "TestLounge"; bf.Parent = game.ServerStorage
	bf.OnInvoke = function(action)
		local p = Players:GetPlayers()[1]
		if not p then return "aucun joueur" end
		if action == "coffre" then ouvrirCoffre(p) elseif action == "alfred" then parlerAlfred(p) end
		local d = Profils.Donnees(p)
		return d and { credits = d.Credits, xp = d.Xp, boost = d.BoostLounge, titre = d.Titres and d.Titres["Habitué du Lounge"] } or "profil absent"
	end
end

Players.PlayerAdded:Connect(function(p)
	task.wait(5)
	local d = Profils.Donnees(p)
	if d then majAttribut(p, d) end
end)
