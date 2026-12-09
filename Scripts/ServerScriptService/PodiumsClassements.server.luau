-- PodiumsClassements : met a jour les 4 podiums du hall (panneau Top 10 + statues des 3 premiers)
-- a chaque relecture des classements (toutes les 5 min). Decor uniquement.
local Players = game:GetService("Players")
local Classements = require(script.Parent:WaitForChild("Classements"))
local dossier = workspace:WaitForChild("GrandCasino"):WaitForChild("RezDeChausseeNeon"):WaitForChild("PodiumsClassements")

local function fmt(n) n = math.floor(tonumber(n) or 0); return (tostring(n):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")) end
local function valeurTexte(id, v)
	if id == "temps" then return ("%.1f h"):format((v or 0) / 3600) end
	if id == "richesse" then return fmt(v) .. " Crédits" end
	if id == "niveau" then return fmt(v) .. " XP" end
	if id == "serie" then return fmt(v) .. ((v or 0) > 1 and " victoires" or " victoire") end
	return fmt(v)
end

local statues = {}   -- statues[podium][rang] = { uid, modele }
local function poserStatue(podium, rang, entree)
	statues[podium] = statues[podium] or {}
	local s = statues[podium][rang]
	local uid = entree and entree.id or nil
	if s and s.uid == uid then return end
	if s and s.modele then s.modele:Destroy() end
	statues[podium][rang] = { uid = uid }
	local plaque = podium:FindFirstChild("Plaque" .. rang)
	local lab = plaque and plaque:FindFirstChildOfClass("SurfaceGui") and plaque:FindFirstChildOfClass("SurfaceGui"):FindFirstChildOfClass("TextLabel")
	if lab then lab.Text = entree and (rang .. "\n" .. entree.nom) or tostring(rang) end
	local place = podium:FindFirstChild("Emplacement" .. rang)
	if not uid or not place then return end
	local ok, modele = pcall(function() return Players:CreateHumanoidModelFromUserId(uid) end)
	if not ok or not modele then return end
	modele.Name = "Statue" .. rang
	for _, d in ipairs(modele:GetDescendants()) do
		if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.CanTouch = false
		elseif d:IsA("Script") or d:IsA("LocalScript") then d:Destroy() end
	end
	local hum = modele:FindFirstChildOfClass("Humanoid")
	if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
	local hrp = modele:FindFirstChild("HumanoidRootPart")
	local hauteur = hum and (hum.HipHeight + (hrp and hrp.Size.Y / 2 or 1)) or 3
	modele.PrimaryPart = hrp
	modele:PivotTo(place.CFrame * CFrame.new(0, hauteur - 0.1, 0))
	modele.Parent = podium
	statues[podium][rang].modele = modele
end

local function maj(cache)
	for _, podium in ipairs(dossier:GetChildren()) do
		local id = podium:GetAttribute("Classement")
		local l = id and cache[id] or {}
		local fond = podium:FindFirstChild("Panneau") and podium.Panneau:FindFirstChild("Top10") and podium.Panneau.Top10:FindFirstChildOfClass("Frame")
		if fond then
			for i = 1, 10 do
				local ligne = fond:FindFirstChild("Ligne" .. i)
				if ligne then
					local e = l[i]
					ligne.Text = e and ("%d.  %s   —   %s"):format(i, e.nom, valeurTexte(id, e.valeur)) or (i .. ".  —")
				end
			end
		end
		for rang = 1, 3 do task.spawn(poserStatue, podium, rang, l[rang]) end
	end
end
Classements.MiseAJour.Event:Connect(maj)
