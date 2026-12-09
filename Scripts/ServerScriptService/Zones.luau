-- Zones : salles a debloquer selon le niveau (et plus tard le prestige ou le VIP).
--  * les zones debloquees sont sauvegardees (d.Zones) et publiees dans l'attribut CasinoZones
--  * les barrieres des escaliers bloquent seulement les joueurs qui n'ont pas la zone (collision geree chez le joueur)
--  * les ascenseurs refusent les etages verrouilles ; un controle de position renvoie au hall un joueur entre sans droit
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CFG = require(RS:WaitForChild("CasinoConfig"))
local Profils = require(script.Parent:WaitForChild("Profils"))

local M = {}
local remotes = RS:FindFirstChild("ZonesRemotes") or Instance.new("Folder")
remotes.Name = "ZonesRemotes"; remotes.Parent = RS
local function remote(c, n) local r = remotes:FindFirstChild(n) or Instance.new(c); r.Name = n; r.Parent = remotes; return r end
local RE_Debloquee = remote("RemoteEvent", "Debloquee")
local RE_Refus = remote("RemoteEvent", "Refus")
local RF_Etat = remote("RemoteFunction", "Etat")

local PAR_ID, PAR_ETAGE = {}, {}
for _, z in ipairs(CFG.ZONES) do PAR_ID[z.id] = z; if z.etage then PAR_ETAGE[z.etage] = z end end
M.ParId = PAR_ID

local function remplit(d, z)
	if z.existe == false then return false end
	if z.prestige and (d.Prestige or 0) < z.prestige then return false end
	if z.niveau and (d.Niveau or 1) >= z.niveau then return true end
	if z.vipPayant and d.Vip and d.Vip ~= "Aucun" and d.Vip ~= "" then return true end
	if z.prestige and (d.Prestige or 0) >= z.prestige then return true end
	return false
end

local function ensemble(d) d.Zones = type(d.Zones) == "table" and d.Zones or {}; return d.Zones end

-- acces total du proprietaire du jeu (visite de toutes les zones) : son profil n'est pas modifie
local function estProprio(player)
	return game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId
end
M.EstProprio = estProprio
local function publier(player, d)
	local l = {}
	if estProprio(player) then
		for _, zz in ipairs(CFG.ZONES) do if zz.existe ~= false then l[#l + 1] = zz.id end end
		player:SetAttribute("CasinoAccesTotal", true)
	else
		for id in pairs(ensemble(d)) do l[#l + 1] = id end
	end
	table.sort(l)
	player:SetAttribute("CasinoZones", table.concat(l, ","))
end

-- verifie les conditions et debloque les nouvelles zones
function M.Verifier(player, silencieux)
	local d = Profils.Donnees(player)
	if not d then return end
	local zs = ensemble(d)
	local nouvelles = {}
	for _, z in ipairs(CFG.ZONES) do
		if not zs[z.id] and remplit(d, z) then zs[z.id] = true; nouvelles[#nouvelles + 1] = z.id end
	end
	if #nouvelles > 0 then
		Profils.Marquer(player)
		publier(player, d)
		if not silencieux then for _, id in ipairs(nouvelles) do RE_Debloquee:FireClient(player, id) end end
	end
	return nouvelles
end

function M.APlace(player, id)
	if estProprio(player) then return true end
	local d = Profils.Donnees(player)
	return d ~= nil and ensemble(d)[id] == true
end

function M.PeutAllerEtage(player, etage)
	local z = PAR_ETAGE[etage]
	if not z then return true end
	return M.APlace(player, z.id)
end
function M.Refus(player, etage)
	local z = PAR_ETAGE[etage]
	if z then RE_Refus:FireClient(player, z.id) end
end

-- zone ou se trouve une position (etages du casino)
local function etagePour(pos)
	if math.abs(pos.X) < 121 and math.abs(pos.Z) < 101 and pos.Y > -2 and pos.Y < 102 then
		if pos.Y < 18 then return 0 elseif pos.Y < 38 then return 1 elseif pos.Y < 58 then return 2 elseif pos.Y < 78 then return 3 else return 4 end
	end
	return nil
end
M.EtagePour = etagePour

-- dans une cabine d'ascenseur ? (le trajet traverse des etages)
local cabines = {}
local function dansCabine(pos)
	for _, c in ipairs(cabines) do
		local cf, size = c:GetBoundingBox()
		local p = cf:PointToObjectSpace(pos)
		if math.abs(p.X) <= size.X / 2 + 1 and math.abs(p.Y) <= size.Y / 2 + 3 and math.abs(p.Z) <= size.Z / 2 + 1 then return true end
	end
	return false
end
task.spawn(function()
	local asc = workspace:WaitForChild("GrandCasino"):WaitForChild("Ascenseurs")
	for _, m in ipairs(asc:GetChildren()) do
		local cab = m:FindFirstChild("Cabine")
		if cab then cabines[#cabines + 1] = cab end
	end
end)

-- controle de position (anti-triche) + zones visitees (INDEX)
local RETOUR = CFrame.new(0, 4, -40)
task.spawn(function()
	while true do
		task.wait(1.5)
		for _, p in ipairs(Players:GetPlayers()) do
			local d = Profils.Donnees(p)
			local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if d and hrp then
				local z = (CFG.DansNeon and CFG.DansNeon(hrp.Position) and PAR_ID.neon) or (CFG.DansVault and CFG.DansVault(hrp.Position) and PAR_ID.vault) or (CFG.DansPalace and CFG.DansPalace(hrp.Position) and PAR_ID.palace) or nil
				if not z then local e = etagePour(hrp.Position); z = e and PAR_ETAGE[e] end
				if z then
					if estProprio(p) then
						-- acces total du proprietaire : ni renvoi, ni visite comptee
					elseif not ensemble(d)[z.id] and not dansCabine(hrp.Position) then
						hrp.CFrame = RETOUR
						RE_Refus:FireClient(p, z.id)
					else
						d.ZonesVisitees = type(d.ZonesVisitees) == "table" and d.ZonesVisitees or {}
						if not d.ZonesVisitees[z.id] then d.ZonesVisitees[z.id] = true; Profils.Marquer(p) end
					end
				end
			end
		end
	end
end)

-- etat pour les fenetres ZONES et INDEX
local derniere = {}
RF_Etat.OnServerInvoke = function(player)
	if os.clock() - (derniere[player] or 0) < 0.3 then return nil end
	derniere[player] = os.clock()
	local d = Profils.Donnees(player)
	if not d then return nil end
	local s = d.Stats or {}
	local jeux = {}
	for jeu, nom in pairs(CFG.ARCADE.noms) do
		local j = s.Jeux and s.Jeux[jeu]
		if CFG.ARCADE.jeux[jeu] then jeux[#jeux + 1] = { id = jeu, nom = nom, parties = j and j.p or 0, victoires = j and j.v or 0, record = j and j.rec or 0 } end
	end
	table.sort(jeux, function(a, b) return a.nom < b.nom end)
	local inv = {}
	for k, v in pairs(type(d.Inventaire) == "table" and d.Inventaire or {}) do inv[#inv + 1] = type(k) == "string" and k or tostring(v) end
	local titres, emotes = {}, {}
	for k, v in pairs(type(d.Titres) == "table" and d.Titres or {}) do titres[#titres + 1] = type(k) == "string" and k or tostring(v) end
	for k in pairs(type(d.Emotes) == "table" and d.Emotes or {}) do emotes[#emotes + 1] = k end
	return {
		zones = ensemble(d), visitees = d.ZonesVisitees or {}, niveau = d.Niveau or 1, prestige = d.Prestige or 0,
		jeux = jeux, inventaire = inv, titres = titres, emotes = emotes,
	}
end

Profils.AuChargement(function(player, d)
	M.Verifier(player, true)   -- au chargement : sans animation
	publier(player, d)
	player:GetAttributeChangedSignal("CasinoNiveau"):Connect(function() M.Verifier(player, false) end)
end)
Players.PlayerRemoving:Connect(function(p) derniere[p] = nil end)

-- passerelle de test (Studio uniquement)
if RunService:IsStudio() then
	local ss = game:GetService("ServerStorage")
	local b = ss:FindFirstChild("TestZones") or Instance.new("BindableFunction")
	b.Name = "TestZones"; b.Parent = ss
	b.OnInvoke = function(action, player, arg)
		local d = Profils.Donnees(player)
		if action == "verrouiller" then ensemble(d)[arg] = nil; publier(player, d); return true end
		if action == "niveau" then d.Niveau = arg; return M.Verifier(player, false) end
		if action == "etat" then return ensemble(d) end
	end
end

return M
