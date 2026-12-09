-- ClientSalonSaphir : animations decoratives et ambiance sonore du Salon Saphir (Aile Prestige).
-- Purement visuel et local : ne touche a aucune donnee, aucun jeu, aucune sauvegarde.
-- Actif seulement quand le joueur ou la camera est proche du salon ; chaque pavillon ne s'anime
-- que s'il est assez proche (economie PC / mobile). Mises a jour groupees (BulkMoveTo), 30 images/s max.
-- Compatible StreamingEnabled : les pieces sont recherchees regulierement tant qu'on est proche.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local camera = workspace.CurrentCamera

local CENTRE = Vector3.new(-213, 8, 206)
local X0, X1, Z0, Z1 = -256, -170, 182, 230
local DIST_ACTIVE = 80
local DIST_PAVILLON = 55
local PAS = 1 / 30
local TAU = 2 * math.pi

-- groupes animes : { centre = Vector3, parts = { [part] = rel }, f = function(t) -> CFrame relatif }
local groupes = {}
local pulses = {}  -- [part] = { base Color3, phase }
local sons = {}    -- [sound] = volume d'origine
local rayons = {}  -- [part] = transparence d'origine

local function salon()
	local gc = workspace:FindFirstChild("GrandCasino")
	local ap = gc and gc:FindFirstChild("AilePrestige")
	local sal = ap and ap:FindFirstChild("Salons")
	return sal and sal:FindFirstChild("Saphir")
end

-- enregistre (ou complete) un groupe de pieces tournant autour d'un centre
local function groupe(cle, inst, centre, fonction)
	if not inst then return end
	local g = groupes[cle]
	if not g then
		g = { centre = centre, parts = {}, f = fonction, ancre = CFrame.new(centre) }
		groupes[cle] = g
	end
	for _, p in ipairs(inst:IsA("BasePart") and { inst } or inst:GetDescendants()) do
		if p:IsA("BasePart") and not g.parts[p] then
			g.parts[p] = g.ancre:ToObjectSpace(p.CFrame)
		end
	end
end

local function scanner()
	local S = salon()
	if not S then return end
	-- Sanctuaire
	local sa = S:FindFirstChild("Sanctuaire")
	if sa then
		local c = Vector3.new(-213, 10.2, 219.5)
		groupe("coeur", sa:FindFirstChild("CoeurDeSaphir"), c, function(t) return CFrame.new(0, math.sin(t * 0.9) * 0.35, 0) * CFrame.Angles(0, (t * 0.25) % TAU, 0) end)
		groupe("noyau", sa:FindFirstChild("NoyauLumineux"), c, function(t) return CFrame.new(0, math.sin(t * 0.9) * 0.35, 0) * CFrame.Angles(0, (t * 0.25) % TAU, 0) end)
		local h = sa:FindFirstChild("HaloEnergie")
		if h then
			for _, m in ipairs(h:GetChildren()) do
				-- l'anneau horizontal (Halo_3) tourne dans son propre plan : inutile de l'animer
				if m.Name ~= "Halo_3" then
					local v = m:GetAttribute("Vitesse") or 0.3
					groupe("halo" .. m.Name, m, c, function(t) return CFrame.Angles(0, (t * v) % TAU, 0) end)
				end
			end
		end
		local e = sa:FindFirstChild("EclatsOrbite")
		if e then
			for _, m in ipairs(e:GetChildren()) do
				local a0, h0 = m:GetAttribute("Angle") or 0, m:GetAttribute("Hauteur") or 0
				local pos0 = Vector3.new(c.X + math.cos(a0) * 3.5, c.Y + h0, c.Z + math.sin(a0) * 3.5)
				groupe("eclat" .. m.Name, m, pos0, function(t)
					local a = a0 + t * 0.45
					local cible = Vector3.new(c.X + math.cos(a) * 3.5, c.Y + h0 + math.sin(t * 1.3 + a0) * 0.3, c.Z + math.sin(a) * 3.5)
					return CFrame.new(cible - pos0) * CFrame.Angles(0, (t * 1.2) % TAU, 0)
				end)
			end
		end
		for _, o in ipairs(sa:GetChildren()) do
			local cr = o.Name:match("^Obelisque_") and o:FindFirstChild("CristalFlottant")
			if cr then
				local pc = cr:GetPivot().Position
				local ph = #o.Name + pc.X
				groupe("obel" .. o.Name, cr, pc, function(t) return CFrame.new(0, math.sin(t * 1.1 + ph) * 0.25, 0) * CFrame.Angles(0, (t * 0.6) % TAU, 0) end)
			end
		end
		for _, n in ipairs({ "RayonCeleste", "RayonCelesteCoeur" }) do
			local p = sa:FindFirstChild(n)
			if p and not rayons[p] then rayons[p] = p.Transparency end
		end
	end
	local pv = S:FindFirstChild("Pavillons")
	-- Azure Network : anneaux d'energie, cristal flottant, flux lumineux
	local nw = pv and pv:FindFirstChild("Network")
	if nw then
		local nd = nw:FindFirstChild("NoeudDesFlux")
		local an = nd and nd:FindFirstChild("AnneauxEnergie")
		local c = Vector3.new(-182, 5, 194)
		if an then
			for _, m in ipairs(an:GetChildren()) do
				local v = m:GetAttribute("Vitesse") or 1
				groupe("nw" .. m.Name, m, c, function(t) return CFrame.Angles(0, (t * v) % TAU, 0) end)
			end
		end
		local cr = nd and nd:FindFirstChild("CristalFlottant")
		if cr then
			local pc = cr:GetPivot().Position
			groupe("nwcristal", cr, pc, function(t) return CFrame.new(0, math.sin(t * 1.4) * 0.3, 0) * CFrame.Angles(0, (t * 0.8) % TAU, 0) end)
		end
		for _, d in ipairs(nw:GetDescendants()) do
			if d:IsA("BasePart") and (d.Name == "Flux" or d.Name == "Noyau" or d.Name == "CoeurEnergie" or d.Name == "Lueur") and not pulses[d] then
				pulses[d] = { d.Color, (d.Position.X + d.Position.Z) * 0.35 }
			end
		end
	end
	-- Sapphire Tactics : hologramme
	local tc = pv and pv:FindFirstChild("Tactics")
	local tb = tc and tc:FindFirstChild("TableStrategique")
	local holo = tb and tb:FindFirstChild("Hologramme")
	if holo then
		local c = Vector3.new(-244, 5.5, 194)
		for _, p in ipairs(holo:GetChildren()) do
			if p.Name == "CristalHolo" then groupe("holo3", p, c, function(t) return CFrame.new(0, math.sin(t * 2) * 0.12, 0) * CFrame.Angles(0, (t * 1.5) % TAU, 0) end)
			end
		end
		local u = tb:FindFirstChild("UnitesHolo")
		if u then
			for _, d in ipairs(u:GetChildren()) do
				if d:IsA("BasePart") and d.Name == "Unite" and not pulses[d] then pulses[d] = { d.Color, d.Position.X * 3 + d.Position.Z } end
			end
		end
	end
	-- Sapphire Control : gyroscope (anneaux imbriques) et sphere
	local ct = pv and pv:FindFirstChild("Control")
	local gy = ct and ct:FindFirstChild("GyroscopeRoyal")
	if gy then
		local c = Vector3.new(-243, 7.5, 219.5)
		local function r1(t) return CFrame.Angles(0, 0, (t * 0.35) % TAU) end
		local function r2(t) return r1(t) * CFrame.Angles((t * 0.55) % TAU, 0, 0) end
		local function r3(t) return r2(t) * CFrame.Angles(0, 0, (t * 0.8) % TAU) end
		groupe("gy1", gy:FindFirstChild("AnneauExterieur"), c, r1)
		groupe("gy2", gy:FindFirstChild("AnneauMedian"), c, r2)
		groupe("gy3", gy:FindFirstChild("AnneauInterieur"), c, r3)
		groupe("gysphere", gy:FindFirstChild("SphereEnergie"), c, function(t) return CFrame.new(0, math.sin(t * 1.2) * 0.25, 0) * CFrame.Angles(0, (t * 0.4) % TAU, 0) end)
	end
	-- Aura de Saphir (vitrine)
	local vi = S:FindFirstChild("Vitrines")
	local va = vi and vi:FindFirstChild("Vitrine_AuraDeSaphir")
	local apc = va and va:FindFirstChild("ApercuAura")
	if apc then
		local c = Vector3.new(-182, 3.4, 217)
		for _, m in ipairs(apc:GetChildren()) do
			if m.Name == "EclatAura" or m.Name == "HaloSol" then
				groupe("aura", m, c, function(t) return CFrame.new(0, math.sin(t * 1.5) * 0.1, 0) * CFrame.Angles(0, (t * 0.9) % TAU, 0) end)
			end
		end
	end
	-- ambiance sonore
	local amb = S:FindFirstChild("Ambiance")
	if amb then
		for _, d in ipairs(amb:GetDescendants()) do
			if d:IsA("Sound") and not sons[d] then sons[d] = d.Volume; d.Volume = 0 end
		end
	end
end

local function nettoyer()
	for cle, g in pairs(groupes) do
		local vide = true
		for p in pairs(g.parts) do
			if not p.Parent then g.parts[p] = nil else vide = false end
		end
		if vide then groupes[cle] = nil end
	end
	for _, tab in ipairs({ pulses, sons, rayons }) do
		for k in pairs(tab) do if not k.Parent then tab[k] = nil end end
	end
end

local function dansSalon(pos, marge)
	return pos.X > X0 - marge and pos.X < X1 + marge and pos.Z > Z0 - marge and pos.Z < Z1 + marge and pos.Y < 26 and pos.Y > -2
end

local BLANC = Color3.fromRGB(235, 248, 255)
local t, acc, prochainScan = 0, 0, 0
local listeP, listeCF = {}, {}
RunService.Heartbeat:Connect(function(dt)
	local camPos = camera.CFrame.Position
	local char = Players.LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local pos = root and root.Position or camPos
	local proche = (camPos - CENTRE).Magnitude < DIST_ACTIVE or (pos - CENTRE).Magnitude < DIST_ACTIVE
	if proche and os.clock() > prochainScan then
		prochainScan = os.clock() + 3
		nettoyer()
		scanner()
	end
	-- ambiance sonore : seulement dans le salon (attenuee pendant une partie)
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
	acc += dt
	if acc < PAS then return end
	acc = 0
	table.clear(listeP); table.clear(listeCF)
	local n = 0
	for _, g in pairs(groupes) do
		if (g.centre - pos).Magnitude < DIST_PAVILLON or (g.centre - camPos).Magnitude < DIST_PAVILLON then
			local racine = g.ancre * g.f(t)
			for p, rel in pairs(g.parts) do
				n += 1
				listeP[n] = p
				listeCF[n] = racine * rel
			end
		end
	end
	if n > 0 then workspace:BulkMoveTo(listeP, listeCF, Enum.BulkMoveMode.FireCFrameChanged) end
	-- pulsations lumineuses (flux, noyaux, unites holographiques)
	for p, d in pairs(pulses) do
		local k = 0.5 + 0.5 * math.sin(t * 2.2 + d[2])
		p.Color = d[1]:Lerp(BLANC, k * 0.45)
	end
	-- rayon celeste : respiration lente
	for p, tr in pairs(rayons) do
		p.Transparency = math.clamp(tr + 0.03 * math.sin(t * 0.8), 0, 1)
	end
end)
