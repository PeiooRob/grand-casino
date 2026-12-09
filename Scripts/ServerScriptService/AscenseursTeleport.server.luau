-- AscenseursTeleport : ascenseurs fiables. Bouton d'appel -> panneau des etages -> fondu -> arrivee devant les portes.
-- Aucune cabine en mouvement (plus de joueurs coinces). Le serveur verifie la proximite et l'acces a la zone.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local CFG = require(RS:WaitForChild("CasinoConfig"))
local Zones = require(script.Parent:WaitForChild("Zones"))
local folder = workspace:WaitForChild("GrandCasino"):WaitForChild("Ascenseurs")
local H, MAX = 20, 4

local remotes = RS:FindFirstChild("AscenseurRemotes") or Instance.new("Folder"); remotes.Name = "AscenseurRemotes"; remotes.Parent = RS
local RE_Ouvrir = remotes:FindFirstChild("Ouvrir") or Instance.new("RemoteEvent"); RE_Ouvrir.Name = "Ouvrir"; RE_Ouvrir.Parent = remotes
local RE_Fondu = remotes:FindFirstChild("Fondu") or Instance.new("RemoteEvent"); RE_Fondu.Name = "Fondu"; RE_Fondu.Parent = remotes
local RF_Aller = remotes:FindFirstChild("Aller") or Instance.new("RemoteFunction"); RF_Aller.Name = "Aller"; RF_Aller.Parent = remotes

local NOMS = { [0] = "Hall" }
for _, z in ipairs(CFG.ZONES) do if z.etage and z.etage > 0 and not NOMS[z.etage] then NOMS[z.etage] = z.nom end end

local function portes(model, niveau, ouvrir)
	local d = model:FindFirstChild("Portes" .. niveau)
	local g, dd = d and d:FindFirstChild("VantailG"), d and d:FindFirstChild("VantailD")
	if not g or not dd then return end
	local gz, dz = g:GetAttribute("ZFerme"), dd:GetAttribute("ZFerme")
	if not gz or not dz then return end
	local off = ouvrir and 2.8 or 0
	local info = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
	TweenService:Create(g, info, { Position = Vector3.new(g.Position.X, g.Position.Y, gz - off * ((gz < dz) and 1 or -1)) }):Play()
	TweenService:Create(dd, info, { Position = Vector3.new(dd.Position.X, dd.Position.Y, dz + off * ((gz < dz) and 1 or -1)) }):Play()
end
local function palier(model, niveau)
	local sx, cz = model:GetAttribute("SensX"), model:GetAttribute("CentreZ")
	local d = model:FindFirstChild("Portes" .. niveau)
	local vx = d and d:FindFirstChild("VantailG") and d.VantailG.Position.X
	if not (sx and cz and vx) then return nil end
	local p = Vector3.new(vx + sx * 5, niveau * H + 4.8, cz)
	return CFrame.lookAt(p, p + Vector3.new(sx, 0, 0))
end
local function boutonProche(player, model)
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return nil end
	for _, b in ipairs(model:GetChildren()) do
		if b:IsA("BasePart") and b.Name:match("^BoutonAppel") and (b.Position - hrp.Position).Magnitude < 16 then return b:GetAttribute("Niveau") end
	end
	return nil
end
local function liste(player)
	local l = {}
	for n = 0, MAX do l[#l + 1] = { niveau = n, nom = NOMS[n] or ("Étage " .. n), ok = Zones.PeutAllerEtage(player, n) } end
	return l
end

local occupe = {}
RF_Aller.OnServerInvoke = function(player, nomAsc, niveau)
	niveau = tonumber(niveau)
	local model = type(nomAsc) == "string" and folder:FindFirstChild(nomAsc)
	if not model or not niveau or niveau ~= math.floor(niveau) or niveau < 0 or niveau > MAX then return { ok = false } end
	if occupe[player] then return { ok = false } end
	local depart = boutonProche(player, model)
	if depart == nil then return { ok = false, erreur = "loin" } end
	if not Zones.PeutAllerEtage(player, niveau) then Zones.Refus(player, niveau) return { ok = false, erreur = "zone" } end
	local cible = palier(model, niveau)
	if not cible then return { ok = false } end
	occupe[player] = true
	task.spawn(function()
		portes(model, depart, true)
		RE_Fondu:FireClient(player, NOMS[niveau] or ("Étage " .. niveau))
		task.wait(0.7)
		local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if hrp then hrp.AssemblyLinearVelocity = Vector3.zero; hrp.CFrame = cible end
		portes(model, depart, false)
		portes(model, niveau, true)
		task.wait(2.5)
		portes(model, niveau, false)
		occupe[player] = nil
	end)
	return { ok = true }
end

for _, model in ipairs(folder:GetChildren()) do
	if model:IsA("Model") then
		for _, b in ipairs(model:GetChildren()) do
			if b:IsA("BasePart") and b.Name:match("^BoutonAppel") then
				local pp = b:FindFirstChildOfClass("ProximityPrompt")
				if pp then
					pp.Enabled = true
					pp.Triggered:Connect(function(player) RE_Ouvrir:FireClient(player, model.Name, b:GetAttribute("Niveau"), liste(player)) end)
				end
			end
		end
	end
end
Players.PlayerRemoving:Connect(function(p) occupe[p] = nil end)
