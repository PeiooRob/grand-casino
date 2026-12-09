-- Statistiques : resultats et activite des joueurs, sauvegardes dans le profil (champ Stats).
--  * FinPartie(joueur, jeu, victoire, score, defi) : appele par les jeux a la fin de chaque partie
--  * temps de jeu ACTIF : compte seulement si le joueur bouge ou joue (pas l'AFK)
-- Sert de base aux missions, classements, series de victoires et records (etapes suivantes).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Profils = require(script.Parent:WaitForChild("Profils"))
local Progression = require(script.Parent:WaitForChild("Progression"))
local CFG = require(game:GetService("ReplicatedStorage"):WaitForChild("CasinoConfig"))

local M = {}
local PAS_ACTIVITE = 15          -- secondes entre deux mesures d'activite
local SEUIL_MOUVEMENT = 1.5      -- studs parcourus pour etre considere actif

local function stats(d)
	d.Stats = d.Stats or {}
	local s = d.Stats
	s.Jeux = s.Jeux or {}
	s.Parties = s.Parties or 0
	s.Victoires = s.Victoires or 0
	s.Serie = s.Serie or 0
	s.SerieMax = s.SerieMax or 0
	s.TempsActif = s.TempsActif or 0
	return s
end

local function publier(player, s)
	if not player.Parent then return end
	player:SetAttribute("CasinoSerie", s.Serie)
	player:SetAttribute("CasinoTempsActif", s.TempsActif)
end

function M.FinPartie(player, jeu, victoire, score, defi)
	local d = Profils.Donnees(player)
	if not d or type(jeu) ~= "string" then return end
	local s = stats(d)
	local j = s.Jeux[jeu] or { p = 0, v = 0, rec = 0, serie = 0, serieMax = 0, defis = 0 }
	s.Jeux[jeu] = j
	local ancienRecord = j.rec or 0
	j.p += 1; s.Parties += 1
	if victoire then
		j.v += 1; s.Victoires += 1
		local jour = os.date("!%Y%m%d")
		if j.jourVictoire ~= jour then
			j.jourVictoire = jour
			local bonus = CFG.XP_BONUS and CFG.XP_BONUS.PREMIERE_VICTOIRE_JOUR or 0
			if bonus > 0 then task.defer(Progression.AjouterXp, player, bonus, "premiere_victoire") end
		end
		j.serie += 1; s.Serie += 1
		if defi then j.defis = (j.defis or 0) + 1 end
	else
		j.serie = 0; s.Serie = 0
	end
	j.serieMax = math.max(j.serieMax, j.serie)
	s.SerieMax = math.max(s.SerieMax, s.Serie)
	score = tonumber(score)
	if score and score == score and score > j.rec then j.rec = math.floor(score) end
	Profils.Marquer(player)
	publier(player, s)
	local record = score and score == score and ancienRecord > 0 and score > ancienRecord
	pcall(function() require(script.Parent:WaitForChild("Missions")).Evenement(player, "partie", { jeu = jeu, victoire = victoire, defi = defi, record = record, serie = s.Serie }) end)
	pcall(function() require(script.Parent:WaitForChild("Evenements")).FinPartie(player, jeu, score) end)
end

function M.Lire(player)
	local d = Profils.Donnees(player)
	return d and Profils.Copie(stats(d)) or nil
end

Profils.AuChargement(function(player, d) publier(player, stats(d)) end)

-- temps de jeu actif
local dernierePos = {}
local horaire = {}
local amis = {}
task.spawn(function()
	while true do
		task.wait(PAS_ACTIVITE)
		for _, player in ipairs(Players:GetPlayers()) do
			local d = Profils.Donnees(player)
			local ch = player.Character
			local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			if d and hrp and hum then
				local avant = dernierePos[player]
				local bouge = avant and (hrp.Position - avant).Magnitude > SEUIL_MOUVEMENT
				local enJeu = hum.Sit or hum.WalkSpeed == 0      -- assis a une table ou fige dans une borne
				if bouge or enJeu then
					local s = stats(d)
					s.TempsActif += PAS_ACTIVITE
					Profils.Marquer(player)
					publier(player, s)
					-- XP du temps actif : +15 XP toutes les 5 min, plafonnee par heure
					local B = CFG.XP_BONUS
					if B then
						local h = horaire[player]
						if not h or os.clock() - h.debut > 3600 then h = { debut = os.clock(), xp = 0, cumul = 0 }; horaire[player] = h end
						h.cumul += PAS_ACTIVITE
						if h.cumul >= B.PAS_TEMPS_ACTIF and h.xp + B.TEMPS_ACTIF <= B.PLAFOND_TEMPS_ACTIF_HEURE then
							h.cumul -= B.PAS_TEMPS_ACTIF
							h.xp += B.TEMPS_ACTIF
							Progression.AjouterXp(player, B.TEMPS_ACTIF, "temps_actif")
						end
					end
				end
				-- missions : temps actif, zones visitees, ami present
				pcall(function()
					local Missions = require(script.Parent:WaitForChild("Missions"))
					if bouge or enJeu then
						Missions.Evenement(player, "actif", { secondes = PAS_ACTIVITE })
						local z = CFG.ZonePour and CFG.ZonePour(hrp.Position)
						if z then Missions.Evenement(player, "zone", { zone = z }) end
						for _, autre in ipairs(Players:GetPlayers()) do
							if autre ~= player then
								amis[player] = amis[player] or {}
								local v = amis[player][autre.UserId]
								if v == nil then
									local ok, r = pcall(function() return player:IsFriendsWith(autre.UserId) end)
									v = ok and r or false
									amis[player][autre.UserId] = v
								end
								if v then Missions.Evenement(player, "ami", {}) break end
							end
						end
					end
				end)
				dernierePos[player] = hrp.Position
			end
		end
	end
end)
Players.PlayerRemoving:Connect(function(p) dernierePos[p] = nil; horaire[p] = nil; amis[p] = nil end)

-- passerelle de test (Studio uniquement)
if RunService:IsStudio() then
	local ss = game:GetService("ServerStorage")
	local b = ss:FindFirstChild("TestStatistiques") or Instance.new("BindableFunction")
	b.Name = "TestStatistiques"; b.Parent = ss
	b.OnInvoke = function(action, ...)
		if action == "fin" then M.FinPartie(...) return M.Lire((...)) end
		if action == "lire" then return M.Lire((...)) end
		if action == "xp" then local p, n = ...; Progression.AjouterXp(p, n, "test"); return M.Lire(p) end
	end
end

return M
