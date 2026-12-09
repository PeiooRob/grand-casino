-- ClientSanctuaireRubis : sanctuaire du Coeur de Rubis vu par CE joueur (affichage local uniquement).
--  * evolution progressive selon SES etoiles (0 a 15) : incrustations, obelisques, cristal geant, voile
--  * voile d'energie : infranchissable pour ce joueur tant que le sanctuaire n'est pas eveille pour lui
--  * animation d'eveil (une seule fois, confirmee au serveur) et ceremonie de premiere victoire (une seule fois)
-- Les valeurs viennent des attributs poses par le serveur (RubisEtoiles, RubisEveil, RubisMaitre...).
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local CENTRE_SALON = Vector3.new(-213, 8, 138)
local DIST_ACTIVE = 80
local CENTRE_DEFAUT = Vector3.new(-213, 7.1, 121.6)
local ROUGE_ETEINT, ROUGE_VIF = Color3.fromRGB(70, 4, 16), Color3.fromRGB(255, 40, 80)
local OR = Color3.fromRGB(255, 205, 120)

local S = { cristal = {}, eclats = {}, incrust = {}, filets = {}, grappes = {}, leds = {} }
local centre = CENTRE_DEFAUT
local lumiere, coeur, aura, voile, voileCouleur, prompt
local anim = { leve = 0, vitesse = 0, eclat = 0, voile = 0 }
local enAnimation = false

local function salon()
	local gc = workspace:FindFirstChild("GrandCasino")
	local ap = gc and gc:FindFirstChild("AilePrestige")
	local sal = ap and ap:FindFirstChild("Salons")
	return sal and sal:FindFirstChild("Rubis")
end

local function scanner()
	local R = salon()
	local sa = R and R:FindFirstChild("Sanctuaire")
	if not sa then return end
	local cg = sa:FindFirstChild("CristalGeant")
	if cg then
		centre = cg:GetAttribute("Centre") or centre
		local orbite = cg:FindFirstChild("EclatsOrbite")
		for _, p in ipairs(cg:GetDescendants()) do
			if p:IsA("BasePart") and p.Name ~= "Faisceau" then
				if orbite and p:IsDescendantOf(orbite) then
					if not S.eclats[p] then
						local m = p:FindFirstAncestorOfClass("Model")
						S.eclats[p] = { a = m and m:GetAttribute("Angle") or 0, h = m and m:GetAttribute("Hauteur") or 0, rot = p.CFrame - p.CFrame.Position }
					end
				elseif not S.cristal[p] then
					S.cristal[p] = CFrame.new(centre):ToObjectSpace(p.CFrame)
				end
			end
		end
		coeur = cg:FindFirstChild("CoeurCristal")
		aura = cg:FindFirstChild("AuraCristal")
		lumiere = coeur and coeur:FindFirstChildWhichIsA("PointLight")
	end
	local sc = sa:FindFirstChild("SocleCristal")
	if sc then for _, p in ipairs(sc:GetChildren()) do if p.Name == "Incrustation" and not table.find(S.incrust, p) then table.insert(S.incrust, p) end end end
	local ob = sa:FindFirstChild("Obelisques")
	if ob then
		for _, d in ipairs(ob:GetDescendants()) do
			if d:IsA("BasePart") and d.Name:find("^FiletRubis") and not table.find(S.filets, d) then table.insert(S.filets, d) end
			if d:IsA("BasePart") and d:FindFirstAncestor("Grappe") and not S.grappes[d] then S.grappes[d] = { tr = d.Transparency, col = d.Color, mat = d.Material } end
		end
	end
	local es = sa:FindFirstChild("Estrade")
	if es then for _, p in ipairs(es:GetChildren()) do if p.Name:find("^LedGradin") and not table.find(S.leds, p) then table.insert(S.leds, p) end end end
	local re = sa:FindFirstChild("RideauEnergie")
	voile = re and re:FindFirstChild("Voile")
	if voile and not voileCouleur then voileCouleur = voile.Color end
	local be = sa:FindFirstChild("BorneEpreuve")
	prompt = be and be:FindFirstChildWhichIsA("ProximityPrompt", true)
end

local function etoiles() return player:GetAttribute("RubisEtoiles") or 0 end
local function eveille() return player:GetAttribute("RubisEveil") == true and player:GetAttribute("RubisEveilAJouer") ~= true end
local function interfaceOuverte()
	local g = player.PlayerGui:FindFirstChild("AilePrestigeJeux")
	return g and g.Enabled
end
local function dansSalon()
	local c = player.Character
	local r = c and c:FindFirstChild("HumanoidRootPart")
	if not r then return false end
	local p = r.Position
	return p.X > -258 and p.X < -168 and p.Z > 116 and p.Z < 160 and p.Y < 26 and p.Y > -2
end

-- ================= TEXTE A L'ECRAN =================
local gui = Instance.new("ScreenGui")
gui.Name = "SanctuaireRubis"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true; gui.DisplayOrder = 180
gui.Parent = player:WaitForChild("PlayerGui")
local function grandTexte(txt, y, taille, couleur, duree, delai)
	task.delay(delai or 0, function()
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency = 1; t.AnchorPoint = Vector2.new(0.5, 0.5); t.Position = UDim2.fromScale(0.5, y); t.Size = UDim2.fromScale(0.9, 0.1)
		t.Text = txt; t.TextScaled = true; t.TextColor3 = couleur or OR; t.TextTransparency = 1
		t.FontFace = Font.new("rbxasset://fonts/families/JosefinSans.json", Enum.FontWeight.Bold)
		local c = Instance.new("UIStroke"); c.Color = Color3.fromRGB(60, 6, 20); c.Thickness = 3; c.Transparency = 1; c.Parent = t
		local lim = Instance.new("UITextSizeConstraint"); lim.MaxTextSize = taille; lim.Parent = t
		local g = Instance.new("UIGradient"); g.Rotation = 90; g.Color = ColorSequence.new(Color3.fromRGB(255, 245, 210), couleur or OR); g.Parent = t
		local e = Instance.new("UIScale"); e.Scale = 0.6; e.Parent = t
		t.Parent = gui
		TweenService:Create(t, TweenInfo.new(0.8), { TextTransparency = 0 }):Play()
		TweenService:Create(c, TweenInfo.new(0.8), { Transparency = 0 }):Play()
		TweenService:Create(e, TweenInfo.new(1.1, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		task.delay(duree or 4, function()
			TweenService:Create(t, TweenInfo.new(1), { TextTransparency = 1 }):Play()
			TweenService:Create(c, TweenInfo.new(1), { Transparency = 1 }):Play()
			task.delay(1.1, function() t:Destroy() end)
		end)
	end)
end
local function voileEcran(couleur, tr, duree)
	local f = Instance.new("Frame")
	f.Size = UDim2.fromScale(1, 1); f.BackgroundColor3 = couleur; f.BackgroundTransparency = tr; f.BorderSizePixel = 0; f.Parent = gui
	TweenService:Create(f, TweenInfo.new(duree or 1.2), { BackgroundTransparency = 1 }):Play()
	task.delay((duree or 1.2) + 0.1, function() f:Destroy() end)
end
local function son(id, vol, vit, delai)
	task.delay(delai or 0, function()
		local s = Instance.new("Sound"); s.SoundId = id; s.Volume = vol or 0.5; s.PlaybackSpeed = vit or 1; s.Parent = gui
		s:Play(); s.Ended:Connect(function() s:Destroy() end)
		task.delay(12, function() if s.Parent then s:Destroy() end end)
	end)
end

local function emetteur(parent, couleurs, rate, vitesse, taille)
	local pe = Instance.new("ParticleEmitter")
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	pe.Color = couleurs or ColorSequence.new(Color3.fromRGB(255, 60, 90), OR)
	pe.LightEmission = 1; pe.Rate = rate or 0
	pe.Lifetime = NumberRange.new(1, 2.2); pe.Speed = NumberRange.new(vitesse or 4, (vitesse or 4) * 2)
	pe.SpreadAngle = Vector2.new(180, 180); pe.Drag = 1.5
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, taille or 0.5), NumberSequenceKeypoint.new(1, 0) })
	pe.Parent = parent
	return pe
end
local function pieceLocale(cf, taille, couleur, forme)
	local p = Instance.new("Part")
	p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
	p.Material = Enum.Material.Neon; p.Color = couleur; p.Size = taille; p.CFrame = cf
	if forme then p.Shape = forme end
	p.Parent = workspace
	return p
end

local function onde(pos, couleur, rayonMax, duree)
	local p = pieceLocale(CFrame.new(pos), Vector3.new(1, 1, 1), couleur, Enum.PartType.Ball)
	p.Transparency = 0.2
	TweenService:Create(p, TweenInfo.new(duree or 1.6, Enum.EasingStyle.Quad), { Size = Vector3.new(rayonMax, rayonMax, rayonMax) * 2, Transparency = 1 }):Play()
	task.delay((duree or 1.6) + 0.1, function() p:Destroy() end)
end

-- ================= PLAN CINEMATIQUE =================
local function plan(posCam, cible, duree)
	camera.CameraType = Enum.CameraType.Scriptable
	local depart = camera.CFrame
	local arrivee = CFrame.lookAt(posCam, cible)
	local t0 = os.clock()
	while os.clock() - t0 < duree do
		local a = (os.clock() - t0) / duree
		a = 1 - (1 - a) ^ 3
		camera.CFrame = depart:Lerp(arrivee, a)
		RunService.RenderStepped:Wait()
	end
	camera.CFrame = arrivee
	return arrivee
end
local function rendreCamera() camera.CameraType = Enum.CameraType.Custom end

-- pendant une cinematique : le HUD du casino s'efface, puis revient tel qu'il etait
local EXCLUS = { SanctuaireRubis = true, ProximityPrompts = true, Freecam = true, AscenseurFondu = true }
local masques = {}
local function masquerHud(on)
	-- on masque le CONTENU des interfaces (certaines, comme le HUD, se reactivent d'elles-memes)
	if on then
		for _, g in ipairs(player.PlayerGui:GetChildren()) do
			if g:IsA("ScreenGui") and g.Enabled and not EXCLUS[g.Name] then
				for _, o in ipairs(g:GetChildren()) do
					if o:IsA("GuiObject") and o.Visible then o.Visible = false; table.insert(masques, o) end
				end
			end
		end
	else
		for _, o in ipairs(masques) do if o.Parent then o.Visible = true end end
		table.clear(masques)
	end
end

-- ================= EVEIL (15 etoiles, une seule fois) =================
local function jouerEveil()
	enAnimation = true
	masquerHud(true)
	local ok = pcall(function()
		-- plans de camera choisis hors du lustre du salon (trajets verifies)
		task.spawn(function()
			plan(centre + Vector3.new(-8, 3.5, 17), centre + Vector3.new(0, 0.8, 0), 2.2)
			plan(centre + Vector3.new(-4, 2.6, 11.5), centre + Vector3.new(0, 2.2, 0), 5.5)
		end)
		son("rbxassetid://9120718279", 0.6, 0.7)
		for i, p in ipairs(S.incrust) do
			task.delay(0.6 + i * 0.28, function() if p.Parent then p.Color = ROUGE_VIF; p.Transparency = 0 end son("rbxassetid://9116223893", 0.35, 0.8 + i * 0.07) end)
		end
		task.delay(3, function()
			for _, f in ipairs(S.filets) do f.Color = OR end
			for g in pairs(S.grappes) do g.Material = Enum.Material.Neon; g.Color = ROUGE_VIF end
			son("rbxassetid://9114618924", 0.5, 0.7)
		end)
		local pe
		if coeur then pe = emetteur(coeur, nil, 0, 6, 0.6) end
		local t0 = os.clock()
		while os.clock() - t0 < 6 do
			local a = (os.clock() - t0) / 6
			anim.leve = 1.8 * (1 - (1 - a) ^ 2)
			anim.vitesse = 3 * a
			anim.eclat = a
			if pe then pe.Rate = 60 * a end
			RunService.RenderStepped:Wait()
		end
		son("rbxassetid://9114302017", 0.6, 0.8)
		onde(centre, ROUGE_VIF, 26, 1.8)
		onde(centre, OR, 18, 1.4)
		if pe then pe:Emit(160) end
		voileEcran(Color3.fromRGB(255, 220, 200), 0.25, 1.6)
		local d0 = os.clock()
		while os.clock() - d0 < 2 do anim.voile = (os.clock() - d0) / 2; RunService.RenderStepped:Wait() end
		anim.voile = 1
		son("rbxassetid://9114619050", 0.6, 1)
		grandTexte("Le Cœur de Rubis s'éveille", 0.2, 76, OR, 4.5)
		grandTexte("L'épreuve finale t'attend au-delà du voile", 0.3, 34, Color3.fromRGB(255, 150, 170), 4, 0.8)
		task.wait(4.6)
		if pe then pe.Rate = 8 end
	end)
	rendreCamera()
	masquerHud(false)
	anim.vitesse = 0
	anim.eclat = 0
	enAnimation = false
	pcall(function() RS.AilePrestige.Remotes.Commande:InvokeServer("eveilVu") end)
	anim.voile = 0   -- le voile suit ensuite l'etat du serveur (eveille = dissipe)
	return ok
end

-- ================= CEREMONIE (premiere victoire, une seule fois) =================
local function jouerCeremonie()
	enAnimation = true
	masquerHud(true)
	pcall(function()
		-- plan large : le cristal ET le joueur, hors du lustre
		local cible = centre + Vector3.new(0, 0.5, 4)
		task.spawn(plan, centre + Vector3.new(9, 3, 19), cible, 2)
		son("rbxassetid://9120718279", 0.6, 0.6)
		local t0 = os.clock()
		while os.clock() - t0 < 2.4 do
			local a = (os.clock() - t0) / 2.4
			anim.vitesse = 4 * a; anim.eclat = a; anim.leve = 1.2 + 0.8 * a
			RunService.RenderStepped:Wait()
		end
		son("rbxassetid://9114302017", 0.7, 0.9)
		for k = 0, 2 do task.delay(k * 0.35, function() onde(centre, (k % 2 == 0) and ROUGE_VIF or OR, 30 + k * 6, 2) end) end
		voileEcran(Color3.fromRGB(255, 230, 210), 0.2, 1.5)
		for i, p in ipairs(S.incrust) do task.delay(i * 0.08, function() if p.Parent then p.Color = OR end end) end
		for g in pairs(S.grappes) do g.Material = Enum.Material.Neon; g.Color = OR end
		task.delay(1.2, function() for g in pairs(S.grappes) do if g.Parent then g.Color = ROUGE_VIF end end end)
		local c = player.Character
		local r = c and c:FindFirstChild("HumanoidRootPart")
		if r then
			local att = Instance.new("Attachment"); att.Parent = r
			local spirale = emetteur(att, ColorSequence.new(Color3.fromRGB(255, 60, 90), OR), 50, 2, 0.45)
			spirale.Acceleration = Vector3.new(0, 4, 0)
			task.delay(9, function() att:Destroy() end)
		end
		task.wait(0.6)
		-- la camera reste en plan cinematique pendant les textes, puis revient au joueur a la fin
		task.spawn(plan, centre + Vector3.new(6, 2, 14), centre + Vector3.new(0, 1, 4), 7)
		son("rbxassetid://9114619050", 0.7, 1)
		grandTexte("FÉLICITATIONS", 0.18, 90, OR, 6)
		grandTexte("VOUS ÊTES DÉSORMAIS MAÎTRE RUBIS", 0.29, 52, Color3.fromRGB(255, 120, 150), 5.5, 0.9)
		grandTexte("Titre « Maître Rubis »   ·   Aura de Rubis (inventaire)", 0.37, 28, Color3.fromRGB(255, 230, 190), 5, 1.6)
		task.wait(6.5)
		anim.vitesse = 0; anim.eclat = 0
	end)
	rendreCamera()
	masquerHud(false)
	enAnimation = false
	pcall(function() RS.AilePrestige.Remotes.Commande:InvokeServer("ceremonieVue") end)
end

-- ================= BOUCLE =================
local t, prochainScan = 0, 0
RunService.Heartbeat:Connect(function(dt)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local pos = root and root.Position or camera.CFrame.Position
	if (pos - CENTRE_SALON).Magnitude > DIST_ACTIVE and (camera.CFrame.Position - CENTRE_SALON).Magnitude > DIST_ACTIVE then return end
	if os.clock() > prochainScan then
		prochainScan = os.clock() + 3
		for p in pairs(S.cristal) do if not p.Parent then S.cristal[p] = nil end end
		for p in pairs(S.eclats) do if not p.Parent then S.eclats[p] = nil end end
		scanner()
		if not enAnimation and dansSalon() and not interfaceOuverte() then
			if player:GetAttribute("RubisEveilAJouer") == true then task.spawn(jouerEveil)
			elseif player:GetAttribute("RubisCeremonieAJouer") == true then task.spawn(jouerCeremonie) end
		end
	end
	t += dt
	local n = math.clamp(etoiles() / 15, 0, 1)
	local ouvert = eveille()
	local leve = ouvert and 1.2 or 0
	if enAnimation then leve = math.max(leve, anim.leve) end
	local bob = math.sin(t * 2 * math.pi / 4) * (0.28 + 0.15 * n)
	local vitesse = 0.35 + 0.55 * n + (ouvert and 0.3 or 0) + anim.vitesse
	S.angle = ((S.angle or 0) + vitesse * dt) % (2 * math.pi)
	local cfC = CFrame.new(centre + Vector3.new(0, bob + leve, 0)) * CFrame.Angles(0, S.angle, 0)
	for p, rel in pairs(S.cristal) do p.CFrame = cfC * rel end
	local eclat = math.max(ouvert and 1 or n, anim.eclat)
	if coeur and coeur.Parent then coeur.Transparency = 0.82 - 0.5 * eclat end
	if aura and aura.Parent then aura.Transparency = 0.93 - 0.2 * eclat end
	if lumiere and lumiere.Parent then lumiere.Brightness = (0.5 + 2.2 * eclat) * (0.8 + 0.2 * math.sin(t * 2 * math.pi / 2.6)) end
	local i = 0
	local vis = ouvert and 6 or math.floor(n * 6 + 0.001)
	for p, e in pairs(S.eclats) do
		i += 1
		local a = e.a + (t * (0.6 + 0.8 * eclat)) % (2 * math.pi)
		local r = 2.9 + (enAnimation and anim.eclat * 1.2 or 0)
		local q = centre + Vector3.new(math.cos(a) * r, e.h + bob + leve + math.sin(t * 1.3 + i) * 0.25, math.sin(a) * r)
		p.CFrame = CFrame.new(q) * CFrame.Angles(0, (t * 1.4 + i) % (2 * math.pi), 0) * e.rot
		p.Transparency = (i <= vis or enAnimation) and 0.1 or 0.85
	end
	if not enAnimation then
		local allumees = ouvert and #S.incrust or math.floor(n * #S.incrust + 0.001)
		for k, p in ipairs(S.incrust) do
			local on = k <= allumees
			p.Color = on and ROUGE_VIF:Lerp(OR, 0.25 * (0.5 + 0.5 * math.sin(t * 2 + k))) or ROUGE_ETEINT
		end
		for _, f in ipairs(S.filets) do f.Color = ROUGE_ETEINT:Lerp(ROUGE_VIF, ouvert and 1 or n) end
		for g, o in pairs(S.grappes) do
			if ouvert then g.Material = Enum.Material.Neon; g.Color = ROUGE_VIF:Lerp(Color3.fromRGB(150, 0, 30), 0.5 + 0.5 * math.sin(t * 1.5))
			else g.Material = o.mat; g.Color = o.col end
		end
	end
	for _, l in ipairs(S.leds) do l.Color = ROUGE_ETEINT:Lerp(ROUGE_VIF, math.clamp(n * 1.2, 0.2, 1)) end
	if voile and voile.Parent then
		local dissipe = ouvert or anim.voile >= 1
		if dissipe then
			voile.Transparency = 1
			voile.CanCollide = false
		else
			local base = 0.25 + 0.2 * math.sin(t * 2 * math.pi / 3)
			voile.Transparency = base + (1 - base) * anim.voile
			voile.Color = (voileCouleur or ROUGE_VIF):Lerp(Color3.fromRGB(255, 240, 220), anim.voile)
			-- infranchissable seulement depuis l'exterieur (jamais enfermer un joueur)
			voile.CanCollide = root ~= nil and root.Position.Z > voile.Position.Z + 0.5 and anim.voile == 0
		end
	end
	if prompt and prompt.Parent then
		local ev = player:GetAttribute("RubisEveil") == true
		prompt.ObjectText = "LE CŒUR DE RUBIS"
		prompt.ActionText = ev and "Affronter l'épreuve" or ("Scellé  ·  " .. etoiles() .. " / 15 ★")
	end
end)
