-- AccesAilePrestige : acces aux salons de l'Aile Prestige (Rubis, Saphir, et les suivants), cote SERVEUR.
--  * conditions et volumes : registre des salons (ReplicatedStorage.AilePrestige.Salons) via DonneesAile
--    (Rubis : niveau 15 OU prestige 1 ; Saphir : (niveau 25 OU prestige 1) ET titre Maitre Rubis)
--  * un acces debloque est DEFINITIF (d.AilePrestige.Acces[salon] = date) : un Prestige qui ramene au niveau 1 ne le retire pas
--  * les joueurs qui avaient deja joue au Salon Rubis gardent leur acces (acces acquis avant la programmation des portes)
--  * attribut joueur "AileAcces" (ex. "Rubis,Saphir") : lu par ClientAccesAile pour ouvrir / fermer les portes chez ce joueur
--  * controle de position (anti-triche) : un joueur sans acces trouve dans un salon est renvoye dans la galerie
--  * proprietaire du jeu : acces de visite (meme regle que le module Zones), sans modifier son profil
--  * Studio : les acces calcules pour un VRAI profil ne sont pas ecrits dans ce profil (memoire de session uniquement) ;
--    passerelle ServerStorage.TestAccesAile pour simuler un profil d'acces isole (jamais sauvegarde)
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SSS = script.Parent
local Profils = require(SSS:WaitForChild("Profils"))
local Donnees = require(SSS:WaitForChild("AilePrestigeJeux"):WaitForChild("DonneesAile"))

local remotes = RS:WaitForChild("AilePrestige"):WaitForChild("Remotes")
local RE = remotes:FindFirstChild("AccesAile") or Instance.new("RemoteEvent")
RE.Name = "AccesAile"; RE.Parent = remotes

local STUDIO = RunService:IsStudio()
local persister = not STUDIO          -- Studio : ne pas ecrire les acces dans les vrais profils
local bypassProprio = true            -- Studio : peut etre coupe pour tester les refus avec le compte proprietaire

-- volumes des salons et point de retour dans la galerie : champ "monde" de chaque salon du registre
local SALLES = {}
for _, id in ipairs(Donnees.ORDRE_SALONS) do
	local S = Donnees.Registre.Salon(id)
	local w = S.monde
	if w and w.volume and w.retour then
		local v = w.volume
		SALLES[#SALLES + 1] = { id = id, x0 = v.x0, x1 = v.x1, z0 = v.z0, z1 = v.z1, y0 = v.y0 or -2, y1 = v.y1 or 24,
			retour = CFrame.lookAt(w.retour, w.retour + (w.regard or Vector3.new(0, 0, 1))) }
	end
end

local sessionAcquis = {}   -- [player] = { Rubis = date, ... } (Studio, vrais profils)
local simules = {}         -- [player] = profil d'acces simule (Studio)
local publie = {}          -- [player] = chaine publiee
local dernierAvis = {}     -- [player] = os.clock()

local function estProprio(player)
	return game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId
end

local function donnees(player)
	return simules[player] or Profils.Donnees(player)
end

-- calcule (et enregistre si besoin) les acces du joueur ; renvoie { Rubis = bool, ... }
local function calculer(player, avecAvis)
	local d = donnees(player)
	if not d then return nil end
	local acquis
	if simules[player] then
		acquis = simules[player].AilePrestige.Acces
	elseif not persister then
		sessionAcquis[player] = sessionAcquis[player] or {}
		acquis = sessionAcquis[player]
	end
	local nouveaux = Donnees.Debloquer(d, acquis)
	if #nouveaux > 0 and not acquis then Profils.Marquer(player) end
	local res = {}
	for _, salon in ipairs(Donnees.ORDRE_SALONS) do
		res[salon] = Donnees.AccesOk(d, salon) or (acquis ~= nil and acquis[salon] ~= nil)
	end
	local proprio = bypassProprio and estProprio(player) and not simules[player]
	local liste = {}
	for _, salon in ipairs(Donnees.ORDRE_SALONS) do
		if res[salon] or proprio then liste[#liste + 1] = salon end
	end
	local chaine = table.concat(liste, ",")
	if publie[player] ~= chaine then
		publie[player] = chaine
		player:SetAttribute("AileAcces", chaine)
		player:SetAttribute("AileAccesVisite", proprio and not (res.Rubis and res.Saphir) or nil)
	end
	if avecAvis then
		for _, salon in ipairs(nouveaux) do RE:FireClient(player, { type = "debloque", salon = salon, nom = Donnees.SALONS[salon].nom }) end
	end
	res.proprio = proprio
	return res
end

local function texteConditions(salon) return Donnees.TexteConditions(salon) end

local function sallePour(pos)
	for _, s in ipairs(SALLES) do
		if pos.Y > s.y0 and pos.Y < s.y1 and pos.X > s.x0 and pos.X < s.x1 and pos.Z > s.z0 and pos.Z < s.z1 then return s end
	end
	return nil
end

-- verifications : au chargement, a chaque changement de niveau, et toutes les 5 s (prestige, titre)
Profils.AuChargement(function(player)
	calculer(player, false)
	player:GetAttributeChangedSignal("CasinoNiveau"):Connect(function() calculer(player, true) end)
end)

task.spawn(function()
	local t = 0
	while true do
		task.wait(0.5)
		t += 0.5
		for _, p in ipairs(Players:GetPlayers()) do
			local hrp = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			local s = hrp and sallePour(hrp.Position)
			if s or t >= 5 then
				local acc = calculer(p, true)
				if s and acc and not acc[s.id] and not acc.proprio then
					hrp.AssemblyLinearVelocity = Vector3.zero
					p.Character:PivotTo(s.retour)
					if os.clock() - (dernierAvis[p] or 0) > 2 then
						dernierAvis[p] = os.clock()
						RE:FireClient(p, { type = "refus", salon = s.id, texte = "Accès réservé – " .. texteConditions(s.id) })
					end
				end
			end
		end
		if t >= 5 then t = 0 end
	end
end)

Players.PlayerRemoving:Connect(function(p)
	sessionAcquis[p] = nil; simules[p] = nil; publie[p] = nil; dernierAvis[p] = nil
end)

-- ================= PASSERELLE DE TEST (Studio uniquement) =================
if STUDIO then
	local bf = game.ServerStorage:FindFirstChild("TestAccesAile") or Instance.new("BindableFunction")
	bf.Name = "TestAccesAile"; bf.Parent = game.ServerStorage
	bf.OnInvoke = function(cmd, player, a)
		if cmd == "simuler" then
			-- a = { niveau = 25, prestige = 0, maitre = true, acces = { Rubis = 1 } } : profil d'acces isole, jamais sauvegarde
			if a then
				simules[player] = { Niveau = a.niveau or 1, Prestige = a.prestige or 0, Titres = a.maitre and { ["Maître Rubis"] = true } or {}, AilePrestige = { V = 1, Acces = table.clone(a.acces or {}) } }
			else
				simules[player] = nil
			end
			publie[player] = nil
			return calculer(player, true)
		end
		if cmd == "proprio" then bypassProprio = a ~= false; publie[player] = nil; return calculer(player, false) end
		if cmd == "etat" then
			return { acces = calculer(player, false), attribut = player:GetAttribute("AileAcces"), simule = simules[player] ~= nil, session = sessionAcquis[player], persister = persister }
		end
		if cmd == "conditions" then return texteConditions(a) end
	end
end
