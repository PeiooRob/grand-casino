-- ClientCompagnons : affichage des compagnons. Le serveur decide de tout (possession, equipe, tirages, eclosion).
--  * suivi : 1 a 3 compagnons equipes flottent autour du joueur (visibles par tous)
--  * fenetre PETS : statistiques, 3 emplacements, oeufs, collection (filtres, favoris, recherche, tri), fiche detaillee
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local CFG = require(RS:WaitForChild("CasinoConfig"))
local K = CFG.COMPAGNONS
local MODELES = RS:WaitForChild("CompagnonsModeles")
local remotes = RS:WaitForChild("CompagnonsRemotes")
local RF_Etat, RF_Eclore, RF_Equipe = remotes:WaitForChild("Etat"), remotes:WaitForChild("Eclore"), remotes:WaitForChild("Equipe")
local RE_NouvelOeuf, RE_Emplacement = remotes:WaitForChild("NouvelOeuf"), remotes:WaitForChild("Emplacement")
local RE_Evolution, RE_GainXP = remotes:WaitForChild("Evolution"), remotes:WaitForChild("GainXP")
local RE_Collection = remotes:WaitForChild("Collection")
local NOIR, OR, BLANC, GRIS = Color3.fromRGB(16, 14, 20), Color3.fromRGB(226, 186, 92), Color3.fromRGB(240, 236, 228), Color3.fromRGB(150, 146, 160)
local CARTE, CARTE2 = Color3.fromRGB(28, 24, 36), Color3.fromRGB(40, 34, 52)
local VERT = Color3.fromRGB(110, 230, 150)
local INFO, ORDRE = {}, {}
for i, c in ipairs(K.liste) do INFO[c.id] = c; ORDRE[c.id] = i end
for i, c in ipairs(K.exclusifs) do INFO[c.id] = c; ORDRE[c.id] = 100 + i end
local RANG = { Commun = 1, Rare = 2, ["Épique"] = 3, ["Légendaire"] = 4, Mythique = 5, Exclusif = 6 }
local function maj(t) return (t:upper():gsub("é", "É"):gsub("è", "È"):gsub("ê", "Ê"):gsub("œ", "Œ")) end
local function couleurRarete(r) return K.RARETES[r] or BLANC end
local function fmt(n) n = math.floor(n or 0); local s = tostring(n):reverse():gsub("(%d%d%d)", "%1 "):reverse(); return (s:gsub("^ ", "")) end
local function duree(s) s = math.max(0, math.floor(s)); if s >= 3600 then return ("%d h %02d"):format(s // 3600, (s % 3600) // 60) end return ("%d:%02d"):format(s // 60, s % 60) end
local function make(classe, props, parent) local x = Instance.new(classe); for k, v in pairs(props) do x[k] = v end; x.Parent = parent; return x end
local function coins(x, r) make("UICorner", { CornerRadius = UDim.new(0, r or 10) }, x) end
local function texte(parent, t, props, taille)
	local l = make("TextLabel", { BackgroundTransparency = 1, Text = t, TextColor3 = BLANC, Font = Enum.Font.GothamBold, TextScaled = true }, parent)
	for k, v in pairs(props or {}) do l[k] = v end
	make("UITextSizeConstraint", { MaxTextSize = taille or 18 }, l)
	return l
end
local function bouton(parent, t, props, taille, action)
	local b = make("TextButton", { Text = t, Font = Enum.Font.GothamBlack, TextScaled = true, AutoButtonColor = true, BackgroundColor3 = OR, TextColor3 = NOIR }, parent)
	for k, v in pairs(props or {}) do b[k] = v end
	coins(b, 8); make("UITextSizeConstraint", { MaxTextSize = taille or 16 }, b)
	if action then b.MouseButton1Click:Connect(action) end
	return b
end
local function son(vitesse) local s = Instance.new("Sound"); s.SoundId = "rbxasset://sounds/electronicpingshort.wav"; s.Volume = 0.5; s.PlaybackSpeed = vitesse or 1; s.Parent = playerGui; s:Play(); game:GetService("Debris"):AddItem(s, 2) end

-- ===================== SUIVI DES COMPAGNONS =====================
-- positions selon le nombre de compagnons equipes (repere du joueur : x a droite, y en haut, z en arriere)
local FORMATIONS = {
	[1] = { Vector3.new(-3.1, 2.1, 0.3) },
	[2] = { Vector3.new(-3.1, 2.1, 0.3), Vector3.new(3.1, 2.1, 0.3) },
	[3] = { Vector3.new(-3.1, 1.9, 0.6), Vector3.new(3.1, 1.9, 0.6), Vector3.new(0, 4.1, 2.6) },
}
local DISTANCE_MAX, DISTANCE_EFFETS = 150, 60
local suivis = {}
local fetes, dernierCompteur = {}, {}   -- [player] = { [slot] = { cle, modele, cf, effets } }
local function construire(cle)
	local id = cle:gsub("[~%*]", "")
	local brillant = cle:find("*", 1, true) ~= nil
	local evo = cle:find("~", 1, true) ~= nil
	local src = (evo and MODELES:FindFirstChild(id .. "_evo")) or MODELES:FindFirstChild(id)
	if not src then return nil end
	local m = src:Clone()
	m:ScaleTo(m:GetScale() * 0.8)
	for _, p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Anchored = true; p.CastShadow = false end end
	local info = INFO[id]
	local col = couleurRarete(info and info.rarete)
	make("Part", { Name = "Aura", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.08, 2.1, 2.1), Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.Neon, Color = col, Transparency = 0.65 }, m)
	local effets = {}
	if evo then
		-- forme evoluee : aura plus large, lueur et particules propres
		local au = m:FindFirstChild("Aura"); if au then au.Size = Vector3.new(0.08, 2.7, 2.7); au.Transparency = 0.5 end
		effets[#effets + 1] = make("PointLight", { Color = col, Range = 7, Brightness = 0.7 }, m.PrimaryPart)
		local pe = make("ParticleEmitter", { Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = brillant and 3 or 6, Lifetime = NumberRange.new(0.8, 1.4), Speed = NumberRange.new(0.3, 1), SpreadAngle = Vector2.new(180, 180), Size = NumberSequence.new(0.3, 0), LightEmission = 1, Color = ColorSequence.new(col, Color3.new(1, 1, 1)) }, m.PrimaryPart)
		effets[#effets + 1] = pe
	end
	if brillant or (info and (info.rarete == "Légendaire" or info.rarete == "Mythique" or info.rarete == "Exclusif")) then
		if not evo then effets[#effets + 1] = make("PointLight", { Color = col, Range = 6, Brightness = 0.5 }, m.PrimaryPart) end
		local e = make("ParticleEmitter", { Texture = "rbxasset://textures/particles/sparkles_main.dds", Rate = brillant and 8 or ((info.rarete == "Légendaire") and 2 or 5), Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(0.5, 1.5), Size = NumberSequence.new(0.25, 0), LightEmission = 1 }, m.PrimaryPart)
		e.Color = brillant and ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 80, 80)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(80, 255, 160)), ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 120, 255)) }) or ColorSequence.new(col)
		effets[#effets + 1] = e
	end
	m:SetAttribute("Brillant", brillant)
	m.Parent = workspace
	return m, effets
end
local function nettoyerSlot(t, slot) local s = t[slot]; if s and s.modele then s.modele:Destroy() end; t[slot] = nil end
local function nettoyer(p) local t = suivis[p]; if t then for slot in pairs(t) do nettoyerSlot(t, slot) end end; suivis[p] = nil end
local cacheCles = {}
local function cles(p)
	local v = p:GetAttribute("Compagnons")
	local c = cacheCles[p]
	if c and c.v == v then return c.l end
	local l = {}
	if type(v) == "string" then for x in v:gmatch("[^,]+") do l[#l + 1] = x end end
	cacheCles[p] = { v = v, l = l }
	return l
end
Players.PlayerRemoving:Connect(function(p) cacheCles[p] = nil end)
-- deplacement groupe : toutes les pieces des compagnons en un seul appel par image
local lotParts, lotCF = {}, {}
local cadence = 0
RunService.RenderStepped:Connect(function(dt)
	local cam = workspace.CurrentCamera
	local t0 = os.clock()
	cadence += 1
	table.clear(lotParts); table.clear(lotCF)
	local nb = 0
	for _, p in ipairs(Players:GetPlayers()) do
		local liste = cles(p)
		local char = p.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local loin = not hrp or (p ~= player and cam and (hrp.Position - cam.CFrame.Position).Magnitude > DISTANCE_MAX)
		if #liste == 0 or loin then
			if suivis[p] then nettoyer(p) end
		else
			local t = suivis[p] or {}
			suivis[p] = t
			for slot = #liste + 1, 3 do if t[slot] then nettoyerSlot(t, slot) end end
			local forme = FORMATIONS[math.min(#liste, 3)]
			local distCam = cam and (hrp.Position - cam.CFrame.Position).Magnitude or 0
			local procheEffets = distCam <= DISTANCE_EFFETS
			local saute = p ~= player and distCam > 50 and ((cadence + p.UserId) % 3 ~= 0)
			local dtEff = (p ~= player and distCam > 50) and dt * 3 or dt
			local compteur = p:GetAttribute("CelebrationCompagnons") or 0
			if dernierCompteur[p] == nil then dernierCompteur[p] = compteur elseif compteur > dernierCompteur[p] then dernierCompteur[p] = compteur; fetes[p] = t0 + 1.4 end
			local fete = fetes[p] and (fetes[p] - t0) or 0
			for slot, cle in ipairs(liste) do
				if slot > 3 then break end
				local s = t[slot]
				local saut = (fete > 0) and math.abs(math.sin((1.4 - fete) * math.pi * 3 + slot)) * 1.1 or 0
				local decalage = forme[slot] + Vector3.new(0, math.sin(t0 * 2.2 + p.UserId % 7 + slot * 1.7) * 0.2 + saut, 0)
				local cible = hrp.CFrame * CFrame.new(decalage)
				if not s or s.cle ~= cle then
					nettoyerSlot(t, slot)
					local m, effets = construire(cle)
					if m then s = { cle = cle, modele = m, cf = cible, effets = effets }; t[slot] = s end
				end
				if s and s.modele and not saute then
					local pos
					-- teleportation, ascenseur ou respawn : on replace directement
					if (s.cf.Position - cible.Position).Magnitude > 25 then pos = cible.Position
					else pos = s.cf.Position:Lerp(cible.Position, math.clamp(dtEff * 6, 0, 1)) end
					local regard = hrp.CFrame.LookVector
					s.cf = CFrame.lookAt(pos, pos + Vector3.new(regard.X, 0, regard.Z))
					local cfm = (fete > 0) and (s.cf * CFrame.Angles(0, (1.4 - fete) * math.pi * 2 / 1.4, 0)) or s.cf
					if not s.parts then
						s.parts, s.offs = {}, {}
						local piv = s.modele:GetPivot()
						for _, x in ipairs(s.modele:GetDescendants()) do if x:IsA("BasePart") and x.Name ~= "Aura" then s.parts[#s.parts + 1] = x; s.offs[#s.offs + 1] = piv:ToObjectSpace(x.CFrame) end end
						s.aura = s.modele:FindFirstChild("Aura")
						s.brillant = s.modele:GetAttribute("Brillant") == true
					end
					for j, x in ipairs(s.parts) do nb += 1; lotParts[nb] = x; lotCF[nb] = cfm * s.offs[j] end
					if s.aura then
						nb += 1; lotParts[nb] = s.aura; lotCF[nb] = CFrame.new(pos - Vector3.new(0, 1.05, 0)) * CFrame.Angles(0, t0, math.rad(90))
						if s.brillant then s.aura.Color = Color3.fromHSV((t0 * 0.25) % 1, 0.8, 1) end
					end
					if s.effetsActifs ~= procheEffets then
						s.effetsActifs = procheEffets
						for _, e in ipairs(s.effets) do e.Enabled = procheEffets end
					end
				end
			end
		end
	end
	if nb > 0 then workspace:BulkMoveTo(lotParts, lotCF, Enum.BulkMoveMode.FireCFrameChanged) end
end)
Players.PlayerRemoving:Connect(nettoyer)

-- ===================== APERCU 3D =====================
-- teinte des oeufs dans les apercus : desactivee (les oeufs v2 ont deja leurs vraies couleurs)
-- anciennes valeurs : bronze 214,140,90 / argent 205,220,240 / or 255,214,70 / platine 215,190,255 / diamant 175,228,255
local TEINTES_OEUFS = {}
local function apercu(parent, id, silhouette, brillant)
	local vp = make("ViewportFrame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Ambient = Color3.fromRGB(205, 205, 205), LightColor = Color3.new(1, 1, 1) }, parent)
	local src = id and MODELES:FindFirstChild(id)
	if id and TEINTES_OEUFS[id] and not silhouette then vp.ImageColor3 = TEINTES_OEUFS[id] end
	if not src then return vp end
	local m = src:Clone()
	if silhouette then for _, x in ipairs(m:GetDescendants()) do if x:IsA("BasePart") then x.Color = Color3.fromRGB(20, 18, 26); x.Material = Enum.Material.SmoothPlastic; if x:IsA("MeshPart") then x.TextureID = "" end end; if x:IsA("SurfaceGui") or x:IsA("SurfaceAppearance") or x:IsA("Decal") then x:Destroy() end end end
	m.Parent = vp
	local cam = make("Camera", { FieldOfView = 40 }, vp); vp.CurrentCamera = cam
	local a = math.rad(200)
	-- les oeufs (1,6 stud) sont cadres de plus pres que les compagnons pour bien voir leurs details
	local estOeuf = string.sub(id, 1, 5) == "oeuf_"
	local dist, haut = (estOeuf and 3.3 or 6.5), (estOeuf and 0.55 or 1.2)
	task.spawn(function()
		while vp.Parent do
			a += 0.02
			cam.CFrame = CFrame.lookAt(Vector3.new(math.sin(a) * dist, haut, math.cos(a) * dist), Vector3.new(0, 0, 0))
			if brillant then vp.ImageColor3 = Color3.fromHSV((os.clock() * 0.25) % 1, 0.35, 1) end
			task.wait(1 / 30)
		end
	end)
	return vp
end

-- ===================== FENETRE PETS =====================
local gui = make("ScreenGui", { Name = "CompagnonsGui", DisplayOrder = 40, ResetOnSpawn = false, Enabled = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, playerGui)
make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45 }, gui)
local cadre = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(1200, 820), BackgroundColor3 = NOIR }, gui)
-- la fenetre garde sa taille de conception et se reduit proportionnellement sur les petits ecrans (portable, tablette, telephone)
local echelleCadre = make("UIScale", {}, cadre)
local hauteurConception = 820   -- 644 en disposition compacte (petits ecrans)
local function adapterEcran()
	local v = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1200, 820)
	echelleCadre.Scale = math.min(1, v.X * 0.95 / 1200, v.Y * 0.92 / hauteurConception)
end
adapterEcran()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(adapterEcran)
 coins(cadre, 18); make("UIStroke", { Color = OR, Thickness = 3 }, cadre)
make("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(26, 20, 36), Color3.fromRGB(12, 10, 16)), Rotation = 90 }, cadre)
texte(cadre, "COMPAGNONS", { Position = UDim2.new(0, 20, 0, 10), Size = UDim2.new(0.4, 0, 0, 38), Font = Enum.Font.GothamBlack, TextColor3 = OR, TextXAlignment = Enum.TextXAlignment.Left }, 34)
local stats = texte(cadre, "", { Position = UDim2.new(0, 20, 0, 48), Size = UDim2.new(1, -100, 0, 20), Font = Enum.Font.GothamMedium, TextColor3 = GRIS, TextXAlignment = Enum.TextXAlignment.Left }, 16)
bouton(cadre, "X", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 12), Size = UDim2.fromOffset(48, 42), BackgroundColor3 = Color3.fromRGB(170, 40, 50), TextColor3 = BLANC }, 26, function() gui.Enabled = false end)
-- emplacements + oeufs (bande du haut)
local haut = make("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 16, 0, 74), Size = UDim2.new(1, -32, 0, 168) }, cadre); coins(haut, 14)
texte(haut, "ÉQUIPE", { Size = UDim2.new(0.36, 0, 0, 18), Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Left }, 15)
local zoneSlots = make("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 0, 0, 22), Size = UDim2.new(0.36, -8, 1, -22) }, haut)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) }, zoneSlots)
local titreOeufs = texte(haut, "MES ŒUFS", { Position = UDim2.new(0.36, 8, 0, 0), Size = UDim2.new(0.64, -8, 0, 18), Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Left }, 15)
local rangeeOeufs = make("ScrollingFrame", { Position = UDim2.new(0.36, 8, 0, 22), Size = UDim2.new(0.64, -8, 1, -22), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 5, ScrollBarImageColor3 = OR, AutomaticCanvasSize = Enum.AutomaticSize.X, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.X }, haut)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, rangeeOeufs)
-- barre de filtres
local barre = make("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 16, 0, 250), Size = UDim2.new(0.7, -24, 0, 30) }, cadre)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 5), VerticalAlignment = Enum.VerticalAlignment.Center }, barre)
local recherche = make("TextBox", { PlaceholderText = "Rechercher…", Text = "", ClearTextOnFocus = false, Font = Enum.Font.GothamMedium, TextScaled = true, TextColor3 = BLANC, PlaceholderColor3 = GRIS, BackgroundColor3 = CARTE2, Position = UDim2.new(0.7, -4, 0, 250), Size = UDim2.new(0.3, -12, 0, 30) }, cadre)
coins(recherche, 8); make("UITextSizeConstraint", { MaxTextSize = 15 }, recherche); make("UIPadding", { PaddingLeft = UDim.new(0, 8) }, recherche)
-- grille + fiche
local grille = make("ScrollingFrame", { Position = UDim2.new(0, 16, 0, 288), Size = UDim2.new(0.7, -24, 1, -300), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, ScrollBarImageColor3 = OR, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new() }, cadre)
local grilleLayout = make("UIGridLayout", { CellSize = UDim2.fromOffset(128, 160), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }, grille)
local fiche = make("Frame", { Position = UDim2.new(0.7, -4, 0, 288), Size = UDim2.new(0.3, -12, 1, -300), BackgroundColor3 = CARTE }, cadre)
coins(fiche, 14); local ficheTrait = make("UIStroke", { Color = OR, Thickness = 2 }, fiche)
-- fenetre de remplacement et fenetre des taux
local voile = make("Frame", { Visible = false, Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35, ZIndex = 30 }, cadre)
coins(voile, 18)
local boite = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(520, 330), BackgroundColor3 = CARTE, ZIndex = 31 }, voile)
coins(boite, 14); make("UIStroke", { Color = OR, Thickness = 2 }, boite)

local etat, filtre, favorisSeul, tri, selection = nil, "Tous", false, "Rareté", nil
local rafraichir, remplirFiche
local function messageFiche(t, col) local m = fiche:FindFirstChild("Message"); if m then m.Text = t; m.TextColor3 = col or OR end end
local function action(nom, id, valeur)
	local ok, r = pcall(function() return RF_Equipe:InvokeServer(nom, id, valeur) end)
	if not ok or not r then return nil end
	return r
end
local function ouvrirBoite(contenu)
	for _, x in ipairs(boite:GetChildren()) do if not x:IsA("UICorner") and not x:IsA("UIStroke") then x:Destroy() end end
	contenu(boite)
	voile.Visible = true
end
local function choisirRemplacement(id)
	ouvrirBoite(function(b)
		texte(b, "Tous tes emplacements sont occupés", { Position = UDim2.fromOffset(16, 14), Size = UDim2.new(1, -32, 0, 28), Font = Enum.Font.GothamBlack, TextColor3 = OR, ZIndex = 32 }, 22)
		texte(b, ("Quel compagnon remplacer par %s ?"):format(INFO[id].nom), { Position = UDim2.fromOffset(16, 46), Size = UDim2.new(1, -32, 0, 22), Font = Enum.Font.GothamMedium, TextColor3 = BLANC, ZIndex = 32 }, 17)
		local n = #etat.equipes
		for i, e in ipairs(etat.equipes) do
			local w = (1 / n)
			local f = make("TextButton", { Text = "", AutoButtonColor = true, BackgroundColor3 = CARTE2, Position = UDim2.new(w * (i - 1), 16 - (i - 1) * 8 / n, 0, 80), Size = UDim2.new(w, -16, 0, 170), ZIndex = 32 }, b)
			coins(f, 10); make("UIStroke", { Color = couleurRarete(INFO[e.id].rarete), Thickness = 2 }, f)
			local z = make("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(6, 4), Size = UDim2.new(1, -12, 0, 110), ZIndex = 32 }, f)
			local vp = apercu(z, e.id, false, e.brillant); vp.ZIndex = 33
			texte(f, ("Emplacement %d\n%s"):format(i, INFO[e.id].nom), { Position = UDim2.new(0, 4, 0, 116), Size = UDim2.new(1, -8, 0, 44), ZIndex = 33 }, 15)
			f.MouseButton1Click:Connect(function()
				local r = action("remplacer", id, i)
				voile.Visible = false
				if r and r.ok then son(1.3); rafraichir() else messageFiche("Remplacement impossible.", Color3.fromRGB(255, 110, 110)) end
			end)
		end
		bouton(b, "ANNULER", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14), Size = UDim2.new(0.4, 0, 0, 38), BackgroundColor3 = CARTE2, TextColor3 = OR, ZIndex = 32 }, 18, function() voile.Visible = false end)
	end)
end
local function montrerTaux(type_)
	local o = K.oeufs[type_]
	ouvrirBoite(function(b)
		texte(b, "Taux · " .. o.nom, { Position = UDim2.fromOffset(16, 12), Size = UDim2.new(1, -32, 0, 28), Font = Enum.Font.GothamBlack, TextColor3 = OR, ZIndex = 32 }, 22)
		local l = make("ScrollingFrame", { Position = UDim2.fromOffset(16, 46), Size = UDim2.new(1, -32, 1, -104), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ZIndex = 32 }, b)
		make("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, l)
		local ordre = 0
		for _, r in ipairs({ "Commun", "Rare", "Épique", "Légendaire", "Mythique" }) do
			local pct = o.taux[r]
			if pct then
				local membres = {}
				for _, c in ipairs(K.liste) do if c.rarete == r then membres[#membres + 1] = c end end
				ordre += 1
				texte(l, ("%s · %s %%"):format(maj(r), tostring(pct)), { Size = UDim2.new(1, 0, 0, 22), TextColor3 = couleurRarete(r), Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = ordre, ZIndex = 33 }, 17)
				for _, c in ipairs(membres) do
					ordre += 1
					texte(l, ("     %s : %.2f %%"):format(c.nom, pct / #membres), { Size = UDim2.new(1, 0, 0, 18), Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = ordre, ZIndex = 33 }, 15)
				end
			end
		end
		bouton(b, "FERMER", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.new(0.4, 0, 0, 36), BackgroundColor3 = CARTE2, TextColor3 = OR, ZIndex = 32 }, 18, function() voile.Visible = false end)
	end)
end

-- ===================== ECLOSION =====================
local annonce = make("ScreenGui", { Name = "CompagnonAnnonce", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 60 }, playerGui)
local function eclosion(index, type_)
	local ok, r = pcall(function() return RF_Eclore:InvokeServer(index) end)
	if not ok or not r or not r.ok then return end
	gui.Enabled = false
	local col = couleurRarete(r.rarete)
	local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(420, 400), BackgroundColor3 = NOIR }, annonce); coins(f, 18)
	local trait = make("UIStroke", { Color = OR, Thickness = 4 }, f)
	local titre = texte(f, "ÉCLOSION…", { Position = UDim2.fromOffset(10, 12), Size = UDim2.new(1, -20, 0, 34), Font = Enum.Font.GothamBlack, TextColor3 = OR }, 30)
	local z = make("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(60, 52), Size = UDim2.new(1, -120, 0, 220) }, f)
	local vp = apercu(z, "oeuf_" .. type_, false, false)
	for k = 1, 16 do z.Rotation = ((k % 2 == 0) and 1 or -1) * (3 + k * 0.8); son(0.8 + k * 0.03); task.wait(0.11) end
	z.Rotation = 0
	local eclair = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 5 }, f); coins(eclair, 18)
	TweenService:Create(eclair, TweenInfo.new(0.6), { BackgroundTransparency = 1 }):Play()
	vp:Destroy()
	apercu(z, r.id, false, r.brillant)
	trait.Color = col
	titre.Text = r.brillant and "VERSION BRILLANTE !" or (r.nouveau and "NOUVEAU COMPAGNON !" or "DOUBLON")
	titre.TextColor3 = r.brillant and Color3.fromRGB(120, 255, 220) or OR
	texte(f, r.nom, { Position = UDim2.fromOffset(10, 278), Size = UDim2.new(1, -20, 0, 34), Font = Enum.Font.GothamBlack }, 30)
	texte(f, maj(r.rarete), { Position = UDim2.fromOffset(10, 314), Size = UDim2.new(1, -20, 0, 26), TextColor3 = col }, 22)
	local info = r.nouveau and "Ajouté à ta collection" or ((r.copies - 1 >= K.brillantDoublons) and "Version brillante débloquée" or ("Doublon %d / %d vers la version brillante"):format(r.copies - 1, K.brillantDoublons))
	texte(f, info, { Position = UDim2.fromOffset(10, 346), Size = UDim2.new(1, -20, 0, 22), TextColor3 = GRIS, Font = Enum.Font.GothamMedium }, 18)
	son(1.4)
	task.wait(3.5)
	f:Destroy()
	gui.Enabled = true
	rafraichir()
end

-- ===================== CONTENU DE LA FENETRE =====================
local minuteurs = {}
local function carteOeuf(o, index)
	local def = K.oeufs[o.type]
	local f = make("Frame", { BackgroundColor3 = CARTE, Size = UDim2.fromOffset(132, 140), LayoutOrder = index }, rangeeOeufs); coins(f, 12)
	make("UIStroke", { Color = def.couleur, Thickness = 2 }, f)
	local z = make("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(26, 2), Size = UDim2.fromOffset(80, 66) }, f)
	apercu(z, "oeuf_" .. o.type, false, false)
	texte(f, def.nom, { Position = UDim2.fromOffset(4, 68), Size = UDim2.new(1, -8, 0, 16), Font = Enum.Font.GothamBlack }, 13)
	local b = bouton(f, "", { Position = UDim2.fromOffset(6, 90), Size = UDim2.new(1, -46, 0, 30) }, 13)
	bouton(f, "%", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 90), Size = UDim2.fromOffset(32, 30), BackgroundColor3 = CARTE2, TextColor3 = BLANC }, 16, function() montrerTaux(o.type) end)
	texte(f, "taux", { Position = UDim2.new(1, -40, 0, 122), Size = UDim2.fromOffset(36, 13), TextColor3 = GRIS, Font = Enum.Font.GothamMedium }, 11)
	local fin = os.clock() + o.reste
	local function maj_()
		local reste = fin - os.clock()
		if reste <= 0 then b.Text = "FAIRE ÉCLORE"; b.BackgroundColor3 = OR; b.TextColor3 = NOIR
		else b.Text = "⏳ " .. duree(reste); b.BackgroundColor3 = CARTE2; b.TextColor3 = GRIS end
	end
	maj_()
	minuteurs[#minuteurs + 1] = maj_
	b.MouseButton1Click:Connect(function() if fin - os.clock() <= 0 then eclosion(index, o.type) end end)
end
local function carteSlot(i)
	local niv = etat.niveauxEmplacements[i]
	local e = etat.equipes[i]
	local ouvert = i <= etat.emplacements
	local f = make("TextButton", { Text = "", AutoButtonColor = ouvert, BackgroundColor3 = ouvert and CARTE or Color3.fromRGB(20, 18, 24), Size = UDim2.new(1 / 3, -6, 1, 0) }, zoneSlots)
	coins(f, 12); make("UIStroke", { Color = e and couleurRarete(INFO[e.id].rarete) or (ouvert and OR or Color3.fromRGB(70, 64, 80)), Thickness = e and 2 or 1, Transparency = ouvert and 0 or 0.4 }, f)
	if e then
		local z = make("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(4, 2), Size = UDim2.new(1, -8, 1, -42) }, f)
		apercu(z, e.evo and (e.id .. "_evo") or e.id, false, e.brillant)
		texte(f, (e.evo and INFO[e.id].nomEvo or INFO[e.id].nom) .. (e.brillant and " ♦" or ""), { Position = UDim2.new(0, 4, 1, -38), Size = UDim2.new(1, -8, 0, 18) }, 13)
		texte(f, "Emplacement " .. i, { Position = UDim2.new(0, 4, 1, -20), Size = UDim2.new(1, -8, 0, 14), TextColor3 = GRIS, Font = Enum.Font.GothamMedium }, 11)
		f.MouseButton1Click:Connect(function() selection = e.id; remplirFiche() end)
	elseif ouvert then
		texte(f, "+\nLibre", { Size = UDim2.fromScale(1, 1), TextColor3 = GRIS }, 18)
	else
		texte(f, "🔒\nNiveau " .. niv, { Size = UDim2.fromScale(1, 1), TextColor3 = Color3.fromRGB(110, 104, 120) }, 16)
	end
end
local function equipeIndex(id) for i, e in ipairs(etat.equipes) do if e.id == id then return i, e end end end
local function toutes() local l = {} for _, c in ipairs(etat.liste) do l[#l + 1] = c end for _, c in ipairs(etat.exclusifs) do l[#l + 1] = c end return l end
local function trouver(id) for _, c in ipairs(toutes()) do if c.id == id then return c end end end
remplirFiche = function()
	for _, x in ipairs(fiche:GetChildren()) do if not x:IsA("UICorner") and not x:IsA("UIStroke") then x:Destroy() end end
	local c = selection and trouver(selection)
	if not c then texte(fiche, "Sélectionne un compagnon pour voir sa fiche.", { Position = UDim2.fromOffset(14, 14), Size = UDim2.new(1, -28, 0, 60), TextColor3 = GRIS, Font = Enum.Font.GothamMedium, TextWrapped = true }, 16) return end
	local col = couleurRarete(c.rarete)
	ficheTrait.Color = col
	local possede = c.copies > 0
	local exclusif = c.rarete == "Exclusif"
	local slot, e = equipeIndex(c.id)
	local z = make("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0.36, 0) }, fiche)
	apercu(z, (c.evolue and (not slot or (e and e.evo))) and (c.id .. "_evo") or c.id, not possede and not exclusif, e and e.brillant)
	if possede and not exclusif and not c.evolue and c.nomEvo then
		local voirEvo = false
		local bt = make("TextButton", { Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(122, 22), BackgroundColor3 = Color3.fromRGB(110, 90, 200), BackgroundTransparency = 0.15, Text = "👁 VOIR L'ÉVOLUTION", Font = Enum.Font.GothamBold, TextSize = 10, TextColor3 = BLANC, ZIndex = 5 }, z); coins(bt, 8)
		local nomEvo = texte(z, "", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 0), Size = UDim2.new(1, 0, 0, 22), TextColor3 = Color3.fromRGB(120, 255, 200), ZIndex = 5 }, 15)
		bt.Activated:Connect(function()
			voirEvo = not voirEvo
			for _, x in ipairs(z:GetChildren()) do if x:IsA("ViewportFrame") then x:Destroy() end end
			apercu(z, voirEvo and (c.id .. "_evo") or c.id, false, e and e.brillant)
			bt.Text = voirEvo and "↩ FORME ACTUELLE" or "👁 VOIR L'ÉVOLUTION"
			nomEvo.Text = voirEvo and (c.nomEvo .. " · à 2 000 XP") or ""
		end)
	end
	local y = 0.38
	local function ligne(t, h, props, taille) local l = texte(fiche, t, props, taille); l.Position = UDim2.new(0, 10, y, 0); l.Size = UDim2.new(1, -20, h, 0); y += h; return l end
	ligne((possede or exclusif) and c.nom or "???", 0.06, { Font = Enum.Font.GothamBlack }, 20)
	ligne(maj(c.rarete) .. (c.brillant and "  ·  ♦ BRILLANT" or ""), 0.045, { TextColor3 = c.brillant and Color3.fromRGB(120, 255, 220) or col }, 15)
	if possede and not exclusif then
		local d = math.min(c.copies - 1, K.brillantDoublons)
		ligne(c.brillant and ("Exemplaires : %d  ·  brillant débloqué"):format(c.copies) or ("Exemplaires : %d  ·  doublons %d/%d vers le brillant"):format(c.copies, d, K.brillantDoublons), 0.045, { TextColor3 = GRIS, Font = Enum.Font.GothamMedium }, 13)
	elseif not possede and not exclusif then
		ligne(("À obtenir dans un œuf ou à la boutique (%s Crédits, niveau %s)"):format(fmt(c.prixCredits or 0), tostring(c.niveauBoutique or "-")), 0.07, { TextColor3 = GRIS, Font = Enum.Font.GothamMedium, TextWrapped = true }, 13)
	else
		ligne(c.enVente and (c.prix .. " Robux") or ("Exclusif Robux · bientôt (" .. c.prix .. " R$)"), 0.045, { TextColor3 = Color3.fromRGB(90, 230, 200), Font = Enum.Font.GothamMedium }, 13)
	end
	if possede and not exclusif then
		local seuil = etat.xpEvolution or 2000
		if c.evolue then
			ligne("ÉVOLUTION FINALE DÉBLOQUÉE · " .. (c.nomEvo or ""), 0.04, { TextColor3 = Color3.fromRGB(120, 255, 200) }, 12)
		else
			ligne(("XP ÉVOLUTION : %s / %s"):format(fmt(c.xp), fmt(seuil)), 0.035, { TextColor3 = OR }, 12)
			local fond = make("Frame", { Position = UDim2.new(0, 10, y, 0), Size = UDim2.new(1, -20, 0.018, 0), BackgroundColor3 = Color3.fromRGB(50, 44, 62) }, fiche); coins(fond, 4)
			local barre = make("Frame", { Size = UDim2.fromScale(math.clamp(c.xp / seuil, 0, 1), 1), BackgroundColor3 = OR }, fond); coins(barre, 4)
			y += 0.025
		end
	else
		ligne(c.nomEvo and ("Évolution finale : " .. c.nomEvo) or "", 0.04, { TextColor3 = GRIS, Font = Enum.Font.GothamMedium }, 12)
	end
	ligne(slot and ("Équipé · emplacement " .. slot) or "", 0.04, { TextColor3 = VERT }, 13)
	local yb = 0.66
	local function b(t, fond, txt, action_)
		local x = bouton(fiche, t, { Position = UDim2.new(0, 10, yb, 0), Size = UDim2.new(1, -20, 0.075, 0), BackgroundColor3 = fond, TextColor3 = txt }, 16, action_)
		yb += 0.085
		return x
	end
	if possede then
		if slot and c.evolue then
			b(e.evo and "FORME DE BASE" or "⬆ FORME ÉVOLUÉE", Color3.fromRGB(110, 90, 200), BLANC, function() local r2 = action("forme", c.id, not e.evo); if r2 and r2.ok then rafraichir() end end)
		end
		if slot then
			b("DÉSÉQUIPER", CARTE2, BLANC, function() local r = action("retirer", c.id); if r and r.ok then rafraichir() end end)
			if c.brillant then
				b(e.brillant and "VERSION NORMALE" or "♦ VERSION BRILLANTE", Color3.fromRGB(70, 200, 180), NOIR, function() local r = action("brillant", c.id, not e.brillant); if r and r.ok then rafraichir() end end)
			end
		else
			b("ÉQUIPER", OR, NOIR, function()
				local r = action("equiper", c.id, false)
				if r and r.ok then son(1.2); rafraichir()
				elseif r and r.code == "plein" then choisirRemplacement(c.id)
				else messageFiche("Impossible d'équiper ce compagnon.", Color3.fromRGB(255, 110, 110)) end
			end)
		end
	end
	b((etat.favoris[c.id] and "★ RETIRER DES FAVORIS" or "☆ AJOUTER AUX FAVORIS"), CARTE2, OR, function() local r = action("favori", c.id); if r and r.ok then rafraichir() end end)
	local m = texte(fiche, "", { Name = "Message", Position = UDim2.new(0, 10, 0.95, 0), Size = UDim2.new(1, -20, 0.04, 0), Font = Enum.Font.GothamMedium }, 13); m.Name = "Message"
end
local function carteGrille(c, ordre)
	local col = couleurRarete(c.rarete)
	local possede = c.copies > 0
	local exclusif = c.rarete == "Exclusif"
	local slot = equipeIndex(c.id)
	local f = make("TextButton", { Text = "", AutoButtonColor = true, BackgroundColor3 = (selection == c.id) and CARTE2 or CARTE, LayoutOrder = ordre }, grille)
	coins(f, 12); make("UIStroke", { Color = col, Thickness = (selection == c.id) and 3 or 1.5, Transparency = possede and 0 or 0.55 }, f)
	local z = make("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(6, 4), Size = UDim2.new(1, -12, 0, 96) }, f)
	apercu(z, c.id, not possede and not exclusif, false)
	texte(f, (possede or exclusif) and c.nom or "???", { Position = UDim2.fromOffset(4, 102), Size = UDim2.new(1, -8, 0, 18), Font = Enum.Font.GothamBlack }, 13)
	texte(f, maj(c.rarete), { Position = UDim2.fromOffset(4, 120), Size = UDim2.new(1, -8, 0, 14), TextColor3 = col }, 11)
	local bas = slot and ("ÉQUIPÉ " .. slot) or (possede and (c.copies > 1 and ("x" .. c.copies) or "") or "")
	texte(f, bas, { Position = UDim2.fromOffset(4, 136), Size = UDim2.new(1, -8, 0, 16), TextColor3 = slot and VERT or GRIS }, 12)
	if etat.favoris[c.id] then texte(f, "★", { Position = UDim2.fromOffset(4, 2), Size = UDim2.fromOffset(20, 20), TextColor3 = OR }, 18) end
	if c.copies > 0 and not c.evolue and c.rarete ~= "Exclusif" and (c.xp or 0) > 0 then
		local fb = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -2), Size = UDim2.new(0.8, 0, 0, 4), BackgroundColor3 = Color3.fromRGB(50, 44, 62) }, f); coins(fb, 3)
		local bb = make("Frame", { Size = UDim2.fromScale(math.clamp(c.xp / (etat.xpEvolution or 2000), 0, 1), 1), BackgroundColor3 = OR }, fb); coins(bb, 3)
	end
	if c.evolue then texte(f, "⬆", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, 2), Size = UDim2.fromOffset(20, 20), TextColor3 = Color3.fromRGB(120, 255, 200) }, 18) end
	if c.brillant then texte(f, "♦", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -4, 0, 2), Size = UDim2.fromOffset(20, 20), TextColor3 = Color3.fromRGB(120, 255, 220) }, 18) end
	f.MouseButton1Click:Connect(function() selection = c.id; rafraichir(true) end)
end
local function remplirGrille()
	for _, x in ipairs(grille:GetChildren()) do if x:IsA("GuiObject") then x:Destroy() end end
	local q = recherche.Text:lower()
	local l = {}
	for _, c in ipairs(toutes()) do
		local ok = (filtre == "Tous" or c.rarete == filtre) and (not favorisSeul or etat.favoris[c.id])
		if ok and q ~= "" then ok = (c.copies > 0 or c.rarete == "Exclusif") and c.nom:lower():find(q, 1, true) ~= nil end
		if ok then l[#l + 1] = c end
	end
	table.sort(l, function(a, b)
		if tri == "Possédés" and (a.copies > 0) ~= (b.copies > 0) then return a.copies > 0 end
		if tri == "Favoris" and (etat.favoris[a.id] == true) ~= (etat.favoris[b.id] == true) then return etat.favoris[a.id] == true end
		if tri == "Progression" and (a.copies ~= b.copies) then return a.copies > b.copies end
		if RANG[a.rarete] ~= RANG[b.rarete] then return RANG[a.rarete] < RANG[b.rarete] end
		return ORDRE[a.id] < ORDRE[b.id]
	end)
	for i, c in ipairs(l) do carteGrille(c, i) end
	if #l == 0 then texte(grille, "Aucun compagnon ne correspond.", { Size = UDim2.fromOffset(260, 40), TextColor3 = GRIS, Font = Enum.Font.GothamMedium }, 15) end
end
local boutonsFiltre = {}
local function majFiltres() for nom, b in pairs(boutonsFiltre) do local actif = (nom == filtre) or (nom == "★" and favorisSeul); b.BackgroundColor3 = actif and OR or CARTE2; b.TextColor3 = actif and NOIR or BLANC end end
for _, nom in ipairs({ "Tous", "Commun", "Rare", "Épique", "Légendaire", "Mythique", "Exclusif", "★" }) do
	local largeur = (nom == "★") and 34 or ((nom == "Tous" or nom == "Rare") and 52 or 86)
	boutonsFiltre[nom] = bouton(barre, nom, { Size = UDim2.fromOffset(largeur, 28), BackgroundColor3 = CARTE2, TextColor3 = BLANC }, 13, function()
		if nom == "★" then favorisSeul = not favorisSeul else filtre = nom end
		majFiltres(); remplirGrille()
	end)
end
local boutonTri
boutonTri = bouton(barre, "Tri : Rareté", { Size = UDim2.fromOffset(130, 28), BackgroundColor3 = CARTE2, TextColor3 = OR }, 13, function()
	local suite = { ["Rareté"] = "Possédés", ["Possédés"] = "Favoris", ["Favoris"] = "Progression", ["Progression"] = "Rareté" }
	tri = suite[tri]; boutonTri.Text = "Tri : " .. tri; remplirGrille()
end)
recherche:GetPropertyChangedSignal("Text"):Connect(function() if etat then remplirGrille() end end)
majFiltres()

rafraichir = function(sansRecharge)
	if not sansRecharge or not etat then
		local ok, e = pcall(function() return RF_Etat:InvokeServer() end)
		if not ok or not e then stats.Text = "Chargement impossible, réessaie." return end
		etat = e
	end
	local poss, br, total, evol = 0, 0, #etat.liste, 0
	for _, c in ipairs(etat.liste) do if c.copies > 0 then poss += 1 end; if c.brillant then br += 1 end; if c.evolue then evol += 1 end end
	local excl = 0 for _, c in ipairs(etat.exclusifs) do if c.copies > 0 then excl += 1 end end
	stats.Text = ("Collection %d/%d  ·  évolués %d/%d  ·  brillants %d  ·  équipés %d/%d  ·  fortune %s Crédits%s"):format(poss, total, evol, total, br, #etat.equipes, etat.emplacements, fmt(etat.fortune), excl > 0 and ("  ·  exclusifs " .. excl) or "")
	for _, x in ipairs(zoneSlots:GetChildren()) do if x:IsA("GuiObject") then x:Destroy() end end
	for i = 1, 3 do carteSlot(i) end
	minuteurs = {}
	for _, x in ipairs(rangeeOeufs:GetChildren()) do if x:IsA("GuiObject") then x:Destroy() end end
	titreOeufs.Text = ("MES ŒUFS  %d/%d%s"):format(#etat.oeufs, etat.maxOeufs or 10, (#(etat.file or {}) > 0) and ("  ·  %d en attente"):format(#etat.file) or "")
	if #etat.oeufs == 0 then
		local p = etat.prochain
		texte(rangeeOeufs, p and ("Prochain œuf gratuit (%s) à %s de fortune cumulée."):format(K.oeufs[p.oeuf].nom, fmt(p.fortune)) or "Tous les œufs de fortune obtenus !", { Size = UDim2.fromOffset(420, 40), TextColor3 = GRIS, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left }, 15)
	end
	for i, o in ipairs(etat.oeufs) do carteOeuf(o, i) end
	remplirGrille()
	remplirFiche()
end
task.spawn(function() while true do task.wait(1); if gui.Enabled then for _, f in ipairs(minuteurs) do pcall(f) end end end end)
-- signal d'ouverture utilise par le bouton PETS du HUD. Roblox vide le PlayerGui a chaque reapparition du personnage :
-- on le recree automatiquement (sinon le bouton PETS ne repondrait plus apres un respawn).
local function ouvrirFenetre() gui.Enabled = true; voile.Visible = false; rafraichir() end
local ouvrirEv
local function assurerSignal()
	if ouvrirEv and ouvrirEv.Parent then return end
	local abri = playerGui:FindFirstChild("SignauxHud")
	ouvrirEv = (abri and abri:FindFirstChild("OuvrirCompagnons")) or playerGui:FindFirstChild("OuvrirCompagnons") or make("BindableEvent", { Name = "OuvrirCompagnons" }, playerGui)
	ouvrirEv.Event:Connect(ouvrirFenetre)
end
assurerSignal()

-- ===================== ANNONCES =====================
local function bandeau(titre, sousTitre, couleur, apercuId)
	local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 290), Size = UDim2.fromOffset(460, 96), BackgroundColor3 = NOIR }, annonce); coins(f, 14)
	make("UIStroke", { Color = couleur, Thickness = 3 }, f)
	if apercuId then local z = make("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 6), Size = UDim2.fromOffset(84, 84) }, f); apercu(z, apercuId, false, false) end
	local x0 = apercuId and 100 or 16
	texte(f, titre, { Position = UDim2.fromOffset(x0, 10), Size = UDim2.new(1, -x0 - 10, 0, 30), Font = Enum.Font.GothamBlack, TextColor3 = OR, TextXAlignment = Enum.TextXAlignment.Left }, 26)
	texte(f, sousTitre, { Position = UDim2.fromOffset(x0, 46), Size = UDim2.new(1, -x0 - 10, 0, 34), Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left }, 17)
	son(1.2)
	task.delay(4.5, function() if f.Parent then f:Destroy() end end)
end
RE_NouvelOeuf.OnClientEvent:Connect(function(o)
	local def = K.oeufs[o.type]
	bandeau("NOUVEL ŒUF !", o.enAttente and (def.nom .. " · en attente : incubateur plein") or (("%s · éclosion dans %s · ouvre PETS"):format(def.nom, duree(o.duree))), def.couleur, "oeuf_" .. o.type)
end)
RE_Emplacement.OnClientEvent:Connect(function(d)
	bandeau("NOUVEL EMPLACEMENT !", ("Tu peux maintenant équiper %d compagnons en même temps (PETS)."):format(d.emplacements), OR, nil)
end)

-- ===================== PASTILLE "OEUFS PRETS" =====================
local function boutonPets()
	for _, g in ipairs(playerGui:GetChildren()) do
		if g:IsA("ScreenGui") and g ~= gui then
			for _, l in ipairs(g:GetDescendants()) do if l:IsA("TextLabel") and l.Text == "PETS" and l.Parent:IsA("GuiButton") then return l.Parent end end
		end
	end
end
local pastille
local function majPastille()
	local nb = player:GetAttribute("OeufsPrets") or 0
	if not pastille or not pastille.Parent then
		local b = boutonPets()
		if not b then return end
		pastille = make("TextLabel", { Name = "PastilleOeufs", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -6, 0, 6), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = Color3.fromRGB(220, 50, 60), TextColor3 = BLANC, Font = Enum.Font.GothamBlack, TextScaled = true, ZIndex = 10 }, b)
		coins(pastille, 13); make("UIStroke", { Color = BLANC, Thickness = 2 }, pastille)
	end
	pastille.Visible = nb > 0
	pastille.Text = tostring(nb)
end
player:GetAttributeChangedSignal("OeufsPrets"):Connect(majPastille)
-- surveillance legere : signal PETS et pastille recrees apres un respawn
task.spawn(function()
	while true do
		pcall(assurerSignal)
		if not pastille or not pastille.Parent then pastille = nil; pcall(majPastille) end
		task.wait(1)
	end
end)

-- ===================== XP ET EVOLUTION =====================
RE_GainXP.OnClientEvent:Connect(function(d)
	if d.recharge then return end   -- partie dans le delai : rien a afficher
	if not d.compagnons or #d.compagnons == 0 then return end
	local lignes = {}
	for _, g in ipairs(d.compagnons) do
		local info = INFO[g.id]
		lignes[#lignes + 1] = ("%s %s"):format(info and info.nom or g.id, (g.total >= d.seuil) and "· évolué" or ("%s/%s"):format(fmt(g.total), fmt(d.seuil)))
	end
	local f = make("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16), Size = UDim2.fromOffset(330, 42 + #lignes * 20), BackgroundColor3 = NOIR, BackgroundTransparency = 0.1 }, annonce); coins(f, 12)
	make("UIStroke", { Color = OR, Thickness = 2 }, f)
	texte(f, ("COMPAGNONS  +%d XP%s"):format(d.gain, d.tournoi and "  · tournoi" or (d.record and "  · record !" or "")), { Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -24, 0, 26), Font = Enum.Font.GothamBlack, TextColor3 = OR, TextXAlignment = Enum.TextXAlignment.Left }, 20)
	for i, l in ipairs(lignes) do texte(f, l, { Position = UDim2.fromOffset(12, 32 + (i - 1) * 20), Size = UDim2.new(1, -24, 0, 18), Font = Enum.Font.GothamMedium, TextColor3 = BLANC, TextXAlignment = Enum.TextXAlignment.Left }, 15) end
	task.delay(4, function() if f.Parent then f:Destroy() end end)
end)
RE_Evolution.OnClientEvent:Connect(function(d)
	local col = couleurRarete(d.rarete)
	local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(460, 440), BackgroundColor3 = NOIR }, annonce); coins(f, 20)
	do local v = workspace.CurrentCamera.ViewportSize; make("UIScale", { Scale = math.min(1, v.X * 0.9 / 460, v.Y * 0.88 / 440) }, f) end
	local trait = make("UIStroke", { Color = col, Thickness = 4 }, f)
	local titre = texte(f, "ÉVOLUTION !", { Position = UDim2.fromOffset(10, 12), Size = UDim2.new(1, -20, 0, 38), Font = Enum.Font.GothamBlack, TextColor3 = OR }, 34)
	local sous = texte(f, d.nom .. " évolue…", { Position = UDim2.fromOffset(10, 52), Size = UDim2.new(1, -20, 0, 24), Font = Enum.Font.GothamMedium }, 18)
	local z = make("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(70, 84), Size = UDim2.new(1, -140, 0, 250) }, f)
	local vp = apercu(z, d.id, false, false)
	local lueur = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.2, 0.2), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, ZIndex = 4 }, z); coins(lueur, 200)
	-- la lumiere grandit pendant que le compagnon tremble
	for k = 1, 20 do
		z.Rotation = ((k % 2 == 0) and 1 or -1) * (1 + k * 0.35)
		lueur.BackgroundTransparency = 1 - k / 22
		lueur.Size = UDim2.fromScale(0.2 + k * 0.04, 0.2 + k * 0.04)
		son(0.7 + k * 0.04)
		task.wait(0.1)
	end
	z.Rotation = 0
	local eclair = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 6 }, f); coins(eclair, 20)
	vp:Destroy(); lueur:Destroy()
	apercu(z, d.id .. "_evo", false, false)
	TweenService:Create(eclair, TweenInfo.new(0.8), { BackgroundTransparency = 1 }):Play()
	trait.Color = OR
	titre.Text = string.upper(d.nomEvo or d.nom):gsub("é", "É"):gsub("è", "È")
	sous.Text = "Évolution finale débloquée !"
	sous.TextColor3 = Color3.fromRGB(120, 255, 200)
	texte(f, "Ta forme évoluée est équipée. Tu peux revenir à la forme de base dans PETS.", { Position = UDim2.fromOffset(16, 344), Size = UDim2.new(1, -32, 0, 40), Font = Enum.Font.GothamMedium, TextColor3 = GRIS, TextWrapped = true }, 15)
	son(1.5)
	task.wait(5)
	if f.Parent then f:Destroy() end
end)

-- ===================== ALBUM DE COLLECTION =====================
-- 18 compagnons officiels : forme de base et forme evoluee (silhouettes tant qu'elles ne sont pas debloquees),
-- recompenses de collection (titres, trophee des 18, aura doree). Apercus fixes (pas d'animation) pour la legerete.
local function apercuFixe(parent, id, silhouette)
	local vp = make("ViewportFrame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Ambient = Color3.fromRGB(205, 205, 205), LightColor = Color3.new(1, 1, 1) }, parent)
	local src = id and MODELES:FindFirstChild(id)
	if not src then return vp end
	local m = src:Clone()
	if silhouette then for _, x in ipairs(m:GetDescendants()) do if x:IsA("BasePart") then x.Color = Color3.fromRGB(20, 18, 26); x.Material = Enum.Material.SmoothPlastic; if x:IsA("MeshPart") then x.TextureID = "" end end; if x:IsA("SurfaceGui") or x:IsA("SurfaceAppearance") or x:IsA("Decal") then x:Destroy() end end end
	m.Parent = vp
	local cam = make("Camera", { FieldOfView = 40 }, vp); vp.CurrentCamera = cam
	local a = math.rad(200)
	cam.CFrame = CFrame.lookAt(Vector3.new(math.sin(a) * 6.5, 1.2, math.cos(a) * 6.5), Vector3.new(0, 0, 0))
	return vp
end
local album = make("Frame", { Visible = false, Position = UDim2.new(0, 0, 0, 70), Size = UDim2.new(1, 0, 1, -70), BackgroundColor3 = Color3.fromRGB(16, 13, 22), ZIndex = 20 }, cadre); coins(album, 18)
local albumResume = texte(album, "", { Position = UDim2.new(0, 20, 0, 4), Size = UDim2.new(1, -40, 0, 22), Font = Enum.Font.GothamBold, TextColor3 = OR, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 21 }, 17)
local rangeeRecomp = make("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 16, 0, 32), Size = UDim2.new(1, -32, 0, 96), ZIndex = 21 }, album)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10) }, rangeeRecomp)
local grilleAlbum = make("ScrollingFrame", { BackgroundTransparency = 1, Position = UDim2.new(0, 16, 0, 138), Size = UDim2.new(1, -32, 1, -150), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 8, ScrollBarImageColor3 = OR, ZIndex = 21 }, album)
make("UIGridLayout", { CellSize = UDim2.fromOffset(178, 172), CellPadding = UDim2.fromOffset(10, 10) }, grilleAlbum)
local function viderZone(z) for _, x in ipairs(z:GetChildren()) do if not x:IsA("UIGridLayout") and not x:IsA("UIListLayout") then x:Destroy() end end end
local function remplirAlbum()
	if not etat then local ok, e = pcall(function() return RF_Etat:InvokeServer() end); if ok and e then etat = e end end
	if not etat then albumResume.Text = "Chargement impossible, réessaie." return end
	viderZone(rangeeRecomp); viderZone(grilleAlbum)
	local nPoss, nEvo, nBr = 0, 0, 0
	for _, c in ipairs(etat.liste) do if c.copies > 0 then nPoss += 1 end; if c.evolue then nEvo += 1 end; if c.brillant then nBr += 1 end end
	albumResume.Text = ("ALBUM DE COLLECTION  ·  %d/18 compagnons  ·  %d/18 évolués  ·  %d brillants%s"):format(nPoss, nEvo, nBr, etat.trophee18 and "  ·  🏆 Trophée des 18" or "")
	for i, rc in ipairs(etat.collection or {}) do
		local obtenu = etat.titres and etat.titres[rc.titre]
		local val, cible = rc.compagnons and nPoss or nEvo, rc.compagnons or rc.evolues
		local f = make("Frame", { BackgroundColor3 = obtenu and Color3.fromRGB(40, 34, 18) or Color3.fromRGB(30, 26, 40), Size = UDim2.new(0.25, -8, 1, 0), LayoutOrder = i, ZIndex = 22 }, rangeeRecomp); coins(f, 12)
		make("UIStroke", { Color = obtenu and OR or Color3.fromRGB(80, 70, 100), Thickness = 2 }, f)
		texte(f, (obtenu and "✓ " or "🔒 ") .. rc.titre, { Position = UDim2.fromOffset(8, 6), Size = UDim2.new(1, -16, 0, 22), Font = Enum.Font.GothamBlack, TextColor3 = obtenu and OR or BLANC, TextScaled = true, ZIndex = 23 }, 16)
		local cond = rc.compagnons and ("%d compagnons différents"):format(rc.compagnons) or ("%d compagnons évolués"):format(rc.evolues)
		if rc.trophee then cond = cond .. " · 🏆 trophée + aura dorée" end
		texte(f, cond, { Position = UDim2.fromOffset(8, 30), Size = UDim2.new(1, -16, 0, 30), Font = Enum.Font.GothamMedium, TextColor3 = GRIS, TextWrapped = true, ZIndex = 23 }, 12)
		local fond = make("Frame", { Position = UDim2.new(0, 8, 1, -22), Size = UDim2.new(1, -70, 0, 10), BackgroundColor3 = Color3.fromRGB(50, 44, 62), ZIndex = 23 }, f); coins(fond, 5)
		local b = make("Frame", { Size = UDim2.fromScale(math.clamp(val / cible, 0, 1), 1), BackgroundColor3 = obtenu and OR or Color3.fromRGB(120, 255, 200), ZIndex = 24 }, fond); coins(b, 5)
		texte(f, ("%d/%d"):format(math.min(val, cible), cible), { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -8, 1, -16), Size = UDim2.fromOffset(56, 20), Font = Enum.Font.GothamBold, TextColor3 = BLANC, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 23 }, 14)
	end
	for i, c in ipairs(etat.liste) do
		local poss = c.copies > 0
		local f = make("Frame", { BackgroundColor3 = CARTE, LayoutOrder = i, ZIndex = 22 }, grilleAlbum); coins(f, 12)
		make("UIStroke", { Color = poss and couleurRarete(c.rarete) or Color3.fromRGB(60, 54, 72), Thickness = 2 }, f)
		for k, forme in ipairs({ "base", "evo" }) do
			local z = make("Frame", { BackgroundColor3 = Color3.fromRGB(22, 19, 30), Position = UDim2.new((k - 1) * 0.5, k == 1 and 6 or 3, 0, 6), Size = UDim2.new(0.5, -9, 0, 104), ZIndex = 23 }, f); coins(z, 8)
			local debloque = (forme == "base" and poss) or (forme == "evo" and c.evolue)
			local vp = apercuFixe(z, forme == "evo" and (c.id .. "_evo") or c.id, not debloque)
			vp.ZIndex = 24
			if c.brillant and debloque then vp.ImageColor3 = Color3.fromRGB(255, 225, 245) end
			texte(z, forme == "base" and "BASE" or "ÉVOLUTION", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -2), Size = UDim2.new(1, 0, 0, 14), Font = Enum.Font.GothamBold, TextColor3 = debloque and BLANC or GRIS, ZIndex = 25 }, 10)
		end
		local nom = poss and (c.evolue and c.nomEvo or c.nom) or "???"
		texte(f, nom, { Position = UDim2.new(0, 6, 0, 114), Size = UDim2.new(1, -12, 0, 20), Font = Enum.Font.GothamBlack, TextScaled = true, ZIndex = 23 }, 15)
		local etiquette = c.rarete .. (c.brillant and "  ·  ♦ brillant" or "") .. (c.evolue and "  ·  ⬆ évolué" or (poss and ("  ·  %d/%d XP"):format(c.xp or 0, etat.xpEvolution or 2000) or ""))
		texte(f, etiquette, { Position = UDim2.new(0, 6, 0, 136), Size = UDim2.new(1, -12, 0, 30), Font = Enum.Font.GothamMedium, TextColor3 = poss and couleurRarete(c.rarete) or GRIS, TextWrapped = true, ZIndex = 23 }, 11)
	end
end
local boutonAlbum
boutonAlbum = bouton(cadre, "📖 ALBUM", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -72, 0, 12), Size = UDim2.fromOffset(140, 42), BackgroundColor3 = Color3.fromRGB(110, 90, 200), TextColor3 = BLANC }, 20, function()
	album.Visible = not album.Visible
	if boutonAlbum then boutonAlbum.Text = album.Visible and "◀ RETOUR" or "📖 ALBUM" end
	if album.Visible then remplirAlbum() end
end)
gui:GetPropertyChangedSignal("Enabled"):Connect(function() if not gui.Enabled then album.Visible = false; if boutonAlbum then boutonAlbum.Text = "📖 ALBUM" end end end)
RE_Collection.OnClientEvent:Connect(function(d)
	if d.trophee then
		bandeau("🏆 TROPHÉE DES 18 !", ("Tu possèdes les 18 compagnons. Titre « %s » et aura dorée débloqués !"):format(d.titre), OR, nil)
	else
		bandeau("NOUVEAU TITRE !", ("« %s » débloqué. Choisis-le dans tes titres."):format(d.titre), OR, nil)
	end
	son(1.4)
end)

-- ===================== DISPOSITION COMPACTE (telephones, petits ecrans) =====================
-- Sous 640 px de haut : la bande Equipe / Oeufs se replie derriere un bouton, la grille et la fiche prennent sa place.
local DECALAGE = 176
local originaux = {}
for _, x in ipairs(cadre:GetChildren()) do
	if x:IsA("GuiObject") and x ~= haut and x.Position.Y.Scale == 0 and x.Position.Y.Offset >= 240 then originaux[x] = { p = x.Position, t = x.Size } end
end
stats.Size = UDim2.new(1, -400, 0, 20); stats.TextScaled = true
make("UITextSizeConstraint", { MaxTextSize = 16 }, stats)
local compact = false
local boutonEquipe
boutonEquipe = bouton(cadre, "ÉQUIPE / ŒUFS", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -222, 0, 12), Size = UDim2.fromOffset(170, 42), BackgroundColor3 = Color3.fromRGB(60, 52, 80), TextColor3 = BLANC, Visible = false }, 16, function()
	haut.Visible = not haut.Visible
	if boutonEquipe then boutonEquipe.Text = haut.Visible and "▲ FERMER" or "ÉQUIPE / ŒUFS" end
end)
local function disposition()
	local v = workspace.CurrentCamera.ViewportSize
	local c = v.Y < 640
	if c ~= compact then
		compact = c
		for x, o in pairs(originaux) do
			if x.Parent then
				x.Position = c and (o.p - UDim2.fromOffset(0, DECALAGE)) or o.p
				x.Size = (c and o.t.Y.Scale > 0) and (o.t + UDim2.fromOffset(0, DECALAGE)) or o.t
			end
		end
	end
	hauteurConception = compact and 644 or 820
	cadre.Size = UDim2.fromOffset(1200, hauteurConception)
	-- en compact, la bande s'affiche par-dessus la grille, sur un fond opaque
	haut.Visible = not compact
	haut.ZIndex = compact and 15 or 1
	haut.BackgroundTransparency = compact and 0 or 1
	haut.BackgroundColor3 = Color3.fromRGB(22, 18, 30)
	if boutonEquipe then boutonEquipe.Visible = compact; boutonEquipe.Text = "ÉQUIPE / ŒUFS" end
	adapterEcran()
end
disposition()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(disposition)
gui:GetPropertyChangedSignal("Enabled"):Connect(function() if compact then haut.Visible = false; if boutonEquipe then boutonEquipe.Text = "ÉQUIPE / ŒUFS" end end end)
