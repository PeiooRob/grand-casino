-- Titres : choix du titre affiche au-dessus de la tete (titres gagnes en jouant + titres payants vendus en pass de jeu).
-- Titres payants : la possession n'est JAMAIS sauvegardee. Elle est verifiee aupres de Roblox a chaque connexion et apres
-- chaque achat (recommandation Roblox : compatible avec les essais gratuits et les remboursements).
-- Les titres gagnes restent dans le profil (d.Titres). Le titre choisi est d.TitreActif ("__aucun" = pas de titre).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local MPS = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local SSS = game:GetService("ServerScriptService")
local CFG = require(RS:WaitForChild("CasinoConfig"))
local Profils = require(SSS:WaitForChild("Profils"))
local Effets = require(SSS:WaitForChild("EffetsTemporaires"))
local T = CFG.TITRES

local dossier = RS:FindFirstChild("TitresRemotes") or Instance.new("Folder"); dossier.Name = "TitresRemotes"; dossier.Parent = RS
local RF = dossier:FindFirstChild("Titres") or Instance.new("RemoteFunction"); RF.Name = "Titres"; RF.Parent = dossier

local PAR_PASS, PAR_NOM = {}, {}
for _, t in ipairs(T.payants) do PAR_NOM[t.nom] = t; if t.pass then PAR_PASS[t.pass] = t end end
local possedes = {}   -- [player] = { [id] = true } : session uniquement
local simules = {}    -- [player] = { [id] = true } : point de test, Studio uniquement

local function possede(player, t)
	if simules[player] and simules[player][t.id] then return true end
	if not t.pass then return false end
	local ok, a = pcall(function() return MPS:UserOwnsGamePassAsync(player.UserId, t.pass) end)
	return ok and a == true
end
local function rafraichir(player)
	possedes[player] = {}
	local l = {}
	for _, t in ipairs(T.payants) do
		if possede(player, t) then possedes[player][t.id] = true; l[#l + 1] = t.id end
	end
	player:SetAttribute("TitresPayes", #l > 0 and table.concat(l, ",") or nil)
	pcall(Effets.Publier, player)
end

local function profilPret(player)
	for _ = 1, 60 do
		if not player.Parent then return nil end
		local d = Profils.Donnees(player)
		if d then return d end
		task.wait(0.5)
	end
end
local function arrivee(player) task.spawn(function() if profilPret(player) then rafraichir(player) end end) end
Players.PlayerAdded:Connect(arrivee)
for _, p in ipairs(Players:GetPlayers()) do arrivee(p) end
Players.PlayerRemoving:Connect(function(p) possedes[p] = nil; simules[p] = nil end)
local dernier = {}
Players.PlayerRemoving:Connect(function(p) dernier[p] = nil end)

-- achat (ou debut d'essai gratuit) : nouvelle verification, puis le titre achete est equipe
MPS.PromptGamePassPurchaseFinished:Connect(function(player, passId, reussi)
	local t = PAR_PASS[passId]
	if not reussi or not t then return end
	task.wait(1)
	rafraichir(player)
	local d = Profils.Donnees(player)
	if d and possedes[player] and possedes[player][t.id] then
		d.TitreActif = t.nom
		Profils.Marquer(player)
		pcall(Effets.Publier, player)
	end
end)

local function listeGagnes(d)
	local l, connus = {}, {}
	local titres = type(d.Titres) == "table" and d.Titres or {}
	for _, g in ipairs(T.gagnes) do l[#l + 1] = { nom = g.nom, comment = g.comment, possede = titres[g.nom] == true }; connus[g.nom] = true end
	local P = CFG.PRESTIGE
	for p = 1, P.MAX do
		local nom = "Prestige " .. ((P.CHIFFRES and P.CHIFFRES[p]) or tostring(p))
		l[#l + 1] = { nom = nom, comment = ("Faire le Rebirth n° %d"):format(p), possede = titres[nom] == true, prestige = true }
		connus[nom] = true
	end
	for k, v in pairs(titres) do
		local nom = type(k) == "string" and k or v
		if type(nom) == "string" and not connus[nom] and not PAR_NOM[nom] then l[#l + 1] = { nom = nom, comment = "Titre spécial", possede = true } end
	end
	return l
end

RF.OnServerInvoke = function(player, action, valeur)
	-- anti-spam par action (la lecture "etat" juste apres un equipement reste possible)
	dernier[player] = dernier[player] or {}
	local cle = tostring(action)
	if os.clock() - (dernier[player][cle] or 0) < 0.25 then return { ok = false, code = "trop_vite" } end
	dernier[player][cle] = os.clock()
	local d = Profils.Donnees(player)
	if not d then return nil end
	if action == "etat" then
		local pay = {}
		for _, t in ipairs(T.payants) do
			pay[#pay + 1] = { id = t.id, nom = t.nom, prix = t.prix, style = t.style, pass = t.pass, enVente = t.pass ~= nil, possede = possedes[player] and possedes[player][t.id] == true }
		end
		return { ok = true, gagnes = listeGagnes(d), payants = pay, styles = T.styles, choix = d.TitreActif, affiche = player:GetAttribute("CasinoTitreSpecial") }
	elseif action == "equiper" then
		if type(valeur) ~= "string" or #valeur > 60 then return { ok = false } end
		if valeur == "" then
			d.TitreActif = "__aucun"
		else
			local titres = type(d.Titres) == "table" and d.Titres or {}
			local t = PAR_NOM[valeur]
			local autorise = (t and possedes[player] and possedes[player][t.id]) or (not t and titres[valeur] == true)
			if not autorise then return { ok = false, code = "non_possede" } end
			d.TitreActif = valeur
		end
		Profils.Marquer(player)
		pcall(Effets.Publier, player)
		return { ok = true, affiche = player:GetAttribute("CasinoTitreSpecial") }
	elseif action == "verifier" then
		-- apres une fenetre d'achat cote client : nouvelle verification aupres de Roblox
		rafraichir(player)
		return { ok = true }
	end
	return { ok = false }
end

-- point de test (Studio uniquement) : simuler la possession d'un titre payant sans pass reel
if RunService:IsStudio() then
	local test = game.ServerStorage:FindFirstChild("TestTitres") or Instance.new("BindableFunction")
	test.Name = "TestTitres"; test.Parent = game.ServerStorage
	test.OnInvoke = function(player, action, id)
		if action == "simuler" then simules[player] = simules[player] or {}; simules[player][id] = true; rafraichir(player)
		elseif action == "retirer" then simules[player] = nil; rafraichir(player)
		elseif action == "choix" then local d = Profils.Donnees(player); if d then d.TitreActif = id; Profils.Marquer(player); pcall(Effets.Publier, player) end end
		return { payes = player:GetAttribute("TitresPayes"), affiche = player:GetAttribute("CasinoTitreSpecial"), style = player:GetAttribute("CasinoTitreStyle") }
	end
end
