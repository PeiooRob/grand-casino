-- ClientSalonRubis : animations decoratives et ambiance sonore du Salon Rubis (Aile Prestige).
-- Purement visuel et local : ne touche a aucune donnee, aucun jeu, aucune sauvegarde.
-- S'active seulement quand la camera est proche du salon (economie PC / mobile).
-- Compatible StreamingEnabled : les pieces sont recherchees regulierement tant qu'on est proche.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local camera = workspace.CurrentCamera

local CENTRE = Vector3.new(-213, 8, 138)
local X0, X1, Z0, Z1 = -256, -170, 118, 158
local DIST_ACTIVE = 75
local CENTRE_CRISTAL_DEFAUT = Vector3.new(-213, 7.1, 121.6)

local ROUGE_BAS, ROUGE_HAUT = Color3.fromRGB(110, 6, 26), Color3.fromRGB(255, 50, 80)
local RUNE_BASE, RUNE_ACTIVE = Color3.fromRGB(120, 4, 24), Color3.fromRGB(255, 70, 100)

local centreCristal = CENTRE_CRISTAL_DEFAUT
local cristal = {}      -- [part] = rel
local eclats = {}       -- [part] = {a, h, rot}
local battements = {}   -- [part] = true
local spectres = {}     -- [part] = transparence d'origine
local runes = {}        -- [part] = numero
local sons = {}         -- [sound] = volume d'origine
local lumiereCristal, voile, halo, haloBase

local function salon()
	local gc = workspace:FindFirstChild("GrandCasino")
	local ap = gc and gc:FindFirstChild("AilePrestige")
	local sal = ap and ap:FindFirstChild("Salons")
	return sal and sal:FindFirstChild("Rubis")
end

local function scanner()
	local R = salon()
	if not R then return end
	local sa = R:FindFirstChild("Sanctuaire")
	local cg = sa and sa:FindFirstChild("CristalGeant")
	if cg then
		centreCristal = cg:GetAttribute("Centre") or centreCristal
		local orbite = cg:FindFirstChild("EclatsOrbite")
		for _, p in ipairs(cg:GetDescendants()) do
			if p:IsA("BasePart") and p.Name ~= "Faisceau" then
				if orbite and p:IsDescendantOf(orbite) then
					if not eclats[p] then
						local m = p:FindFirstAncestorOfClass("Model")
						eclats[p] = {a = m and m:GetAttribute("Angle") or 0, h = m and m:GetAttribute("Hauteur") or 0, rot = p.CFrame - p.CFrame.Position}
					end
				elseif not cristal[p] then
					cristal[p] = CFrame.new(centreCristal):ToObjectSpace(p.CFrame)
				end
			end
		end
		local coeur = cg:FindFirstChild("CoeurCristal")
		lumiereCristal = coeur and coeur:FindFirstChildWhichIsA("PointLight")
	end
	local re = sa and sa:FindFirstChild("RideauEnergie")
	voile = re and re:FindFirstChild("Voile")
	local st = R:FindFirstChild("Stations")
	if st then
		for _, d in ipairs(st:GetDescendants()) do
			if d:IsA("BasePart") then
				if d.Name == "Battement" then battements[d] = true
				elseif (d.Name == "Spectre" or d.Name == "FaisceauEntrant") and not spectres[d] then spectres[d] = d.Transparency
				elseif d.Name:match("^Rune_%d") then runes[d] = tonumber(d.Name:match("%d+")) end
			end
		end
	end
	local vi = R:FindFirstChild("Vitrines")
	local va = vi and vi:FindFirstChild("Vitrine_AuraDeRubis")
	local h = va and va:FindFirstChild("HaloAura")
	if h and h ~= halo then halo = h; haloBase = h.CFrame end
	local amb = R:FindFirstChild("Ambiance")
	if amb then
		for _, d in ipairs(amb:GetDescendants()) do
			if d:IsA("Sound") and not sons[d] then sons[d] = d.Volume; d.Volume = 0 end
		end
	end
end

local function nettoyer(tab)
	for k in pairs(tab) do if not k.Parent then tab[k] = nil end end
end

local function dansSalon(pos, marge)
	return pos.X > X0 - marge and pos.X < X1 + marge and pos.Z > Z0 - marge and pos.Z < Z1 + marge and pos.Y < 26 and pos.Y > -2
end

local t, prochainScan = 0, 0
RunService.Heartbeat:Connect(function(dt)
	local camPos = camera.CFrame.Position
	local char = Players.LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local pos = root and root.Position or camPos
	local proche = (camPos - CENTRE).Magnitude < DIST_ACTIVE or (pos - CENTRE).Magnitude < DIST_ACTIVE
	if proche and os.clock() > prochainScan then
		prochainScan = os.clock() + 3
		for _, tab in ipairs({cristal, eclats, battements, spectres, runes, sons}) do nettoyer(tab) end
		scanner()
	end
	-- ambiance sonore : seulement dans le salon
	local present = dansSalon(pos, 1) and 1 or 0
	for s, v in pairs(sons) do
		if s.Parent then
			local cible = v * present * (Players.LocalPlayer:GetAttribute("APEnJeu") and 0.25 or 1)
			s.Volume = s.Volume + (cible - s.Volume) * math.min(1, dt * 1.5)
			if cible > 0 and not s.IsPlaying then s:Play() end
			if cible == 0 and s.Volume < 0.005 and s.IsPlaying then s:Stop() end
		end
	end
	if not proche then return end
	t += dt
	-- cristal geant, eclats orbitaux et voile d'energie : animes par ClientSanctuaireRubis (progression propre au joueur)
	-- Ruby Pulse : battement de coeur (double pulsation toutes les 1,2 s)
	local ph = (t % 1.2) / 1.2
	local k = math.max(math.exp(-((ph - 0.08) / 0.05) ^ 2), 0.7 * math.exp(-((ph - 0.28) / 0.05) ^ 2))
	local c = ROUGE_BAS:Lerp(ROUGE_HAUT, k)
	for p in pairs(battements) do p.Color = c end
	-- Ruby Prism : scintillement leger du spectre
	local j = 0
	for p, tr in pairs(spectres) do
		j += 1
		p.Transparency = math.clamp(tr + 0.25 * (0.5 + 0.5 * math.sin(t * 3 + j * 1.7)), 0, 0.6)
	end
	-- Crimson Code : une rune s'allume a tour de role
	local idx = math.floor(t / 0.45) % 9 + 1
	for p, n in pairs(runes) do p.Color = (n == idx) and RUNE_ACTIVE or RUNE_BASE end
	-- halo de l'Aura de Rubis
	if halo and halo.Parent and haloBase then
		halo.CFrame = haloBase * CFrame.new(0, math.sin(t * 1.6) * 0.12, 0) * CFrame.Angles(0, (t * 0.8) % (2 * math.pi), 0)
	end
end)
