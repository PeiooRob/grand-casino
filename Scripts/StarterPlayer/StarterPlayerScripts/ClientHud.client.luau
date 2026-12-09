-- ClientHud : HUD permanent style "Simulator" (noir et or).
--  * barre de Credits (piece) + niveau / titre / XP : un clic ouvre le Profil
--  * bouton SHOP et boutons carres : seuls ceux dont la fonction existe sont affiches (BOUTONS[...].actif)
-- Affichage uniquement : toutes les actions passent par le menu et le serveur.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local CFG = require(RS:WaitForChild("CasinoConfig"))

local ICONES = {
	CREDITS = "rbxassetid://89662831669760", SHOP = "rbxassetid://107638852386373", REBIRTH = "rbxassetid://18367579959",
	INDEX = "rbxassetid://127110909372919", QUESTS = "rbxassetid://134283956599617", REWARDS = "rbxassetid://114440493073627",
	LEADERBOARD = "rbxassetid://114221933505948", VIP = "rbxassetid://11835491319", ZONES = "rbxassetid://9661173947",
}
-- ordre d'affichage ; actif = la fonction existe deja (les autres apparaitront a leur etape)
local BOUTONS = {
	{ nom = "REBIRTH", actif = true, evenement = "OuvrirRebirth" }, { nom = "INDEX", actif = true, evenement = "OuvrirIndex" },
	{ nom = "QUESTS", actif = true, evenement = "OuvrirMissions" }, { nom = "REWARDS", actif = true, onglet = "Quotidien" },
	{ nom = "LEADERBOARD", actif = true, evenement = "OuvrirClassements" }, { nom = "VIP", actif = false }, { nom = "ZONES", actif = true, evenement = "OuvrirZones" },
	{ nom = "PETS", actif = true, evenement = "OuvrirCompagnons" },
	{ nom = "TITRES", actif = true, evenement = "OuvrirTitres" },
}
local NOIR, OR, OR_SOMBRE = Color3.fromRGB(16, 14, 20), Color3.fromRGB(226, 186, 92), Color3.fromRGB(110, 76, 24)

local gui = Instance.new("ScreenGui"); gui.Name = "CasinoHud"; gui.ResetOnSpawn = false; gui.DisplayOrder = 25; gui.Parent = playerGui
local racine = Instance.new("Frame"); racine.Name = "Racine"; racine.BackgroundTransparency = 1; racine.Size = UDim2.fromOffset(420, 520); racine.Position = UDim2.fromOffset(12, 6); racine.Parent = gui
local echelle = Instance.new("UIScale"); echelle.Parent = racine
local function ajuster()
	local v = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
	echelle.Scale = math.clamp(math.min(v.X / 1280, v.Y / 720), 0.55, 1)
end
ajuster()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(ajuster)

local clic = Instance.new("Sound"); clic.SoundId = "rbxasset://sounds/electronicpingshort.wav"; clic.Volume = 0.25; clic.PlaybackSpeed = 1.6; clic.Parent = gui

local function coins(o, r) local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r); c.Parent = o end
local function contour(o, c, e) local s = Instance.new("UIStroke"); s.Color = c; s.Thickness = e; s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = o end
local function texte(parent, t, size, pos, col)
	local l = Instance.new("TextLabel"); l.BackgroundTransparency = 1; l.Size = size; l.Position = pos; l.Font = Enum.Font.GothamBlack; l.TextScaled = true; l.Text = t; l.TextColor3 = col or Color3.new(1, 1, 1)
	local st = Instance.new("UIStroke"); st.Thickness = 2; st.Color = Color3.new(0, 0, 0); st.Parent = l
	l.Parent = parent
	return l
end
local function ouvrir(onglet)
	local evt = playerGui:FindFirstChild("OuvrirMenuCasino")
	if evt then evt:Fire(onglet) end
end
local function animer(b)
	local sc = Instance.new("UIScale"); sc.Parent = b
	b.MouseEnter:Connect(function() TweenService:Create(sc, TweenInfo.new(0.12), { Scale = 1.06 }):Play() end)
	b.MouseLeave:Connect(function() TweenService:Create(sc, TweenInfo.new(0.12), { Scale = 1 }):Play() end)
	b.MouseButton1Down:Connect(function() TweenService:Create(sc, TweenInfo.new(0.06), { Scale = 0.92 }):Play() end)
	b.MouseButton1Up:Connect(function() TweenService:Create(sc, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.06 }):Play() end)
end

-- ===== barre de Credits + niveau (clic = Profil) =====
local zone = Instance.new("TextButton"); zone.Text = ""; zone.BackgroundTransparency = 1; zone.Size = UDim2.fromOffset(410, 118); zone.Parent = racine
local barre = Instance.new("Frame"); barre.Position = UDim2.fromOffset(72, 16); barre.Size = UDim2.fromOffset(330, 58); barre.BackgroundColor3 = NOIR; barre.Parent = zone
coins(barre, 12); contour(barre, OR, 3)
local g1 = Instance.new("UIGradient"); g1.Color = ColorSequence.new(Color3.fromRGB(46, 40, 54), Color3.fromRGB(14, 12, 18)); g1.Rotation = 90; g1.Parent = barre
local montant = texte(barre, "0", UDim2.new(1, -78, 0.7, 0), UDim2.fromOffset(64, 9), Color3.fromRGB(255, 244, 214))
local piece = Instance.new("ImageLabel"); piece.BackgroundTransparency = 1; piece.Image = ICONES.CREDITS; piece.Size = UDim2.fromOffset(92, 92); piece.Position = UDim2.fromOffset(16, 0); piece.Parent = zone
local niv = Instance.new("Frame"); niv.Position = UDim2.fromOffset(88, 80); niv.Size = UDim2.fromOffset(314, 26); niv.BackgroundColor3 = NOIR; niv.ClipsDescendants = true; niv.Parent = zone
coins(niv, 8); contour(niv, OR_SOMBRE, 2)
local remplissage = Instance.new("Frame"); remplissage.Size = UDim2.fromScale(0, 1); remplissage.BackgroundColor3 = Color3.fromRGB(80, 170, 230); remplissage.Parent = niv; coins(remplissage, 8)
local nivTexte = texte(niv, "", UDim2.new(1, -16, 0.8, 0), UDim2.fromOffset(8, 3), Color3.fromRGB(240, 236, 228))
zone.MouseButton1Click:Connect(function() clic:Play(); ouvrir("Profil") end)

local COULEURS = {}
for _, r in ipairs(CFG.RANGS or {}) do COULEURS[r.Nom] = r.Couleur end
local function fmt(n) n = math.floor(tonumber(n) or 0); local s = tostring(n):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", ""); return s end
local affiche = nil
local function majCredits()
	local c = player:GetAttribute("CasinoCredits") or 0
	if affiche and c ~= affiche then
		local depart = affiche
		local v = Instance.new("NumberValue"); v.Value = depart
		v.Changed:Connect(function(x) montant.Text = fmt(x) end)
		TweenService:Create(v, TweenInfo.new(0.5), { Value = c }):Play()
		task.delay(0.6, function() v:Destroy(); montant.Text = fmt(c) end)
		local s = Instance.new("UIScale"); s.Parent = piece
		TweenService:Create(s, TweenInfo.new(0.12), { Scale = 1.15 }):Play()
		task.delay(0.14, function() TweenService:Create(s, TweenInfo.new(0.25), { Scale = 1 }):Play(); task.delay(0.3, function() s:Destroy() end) end)
	else
		montant.Text = fmt(c)
	end
	affiche = c
end
local function majNiveau()
	local n = player:GetAttribute("CasinoNiveau") or 1
	local rang = player:GetAttribute("CasinoRang") or "Rookie"
	local xp = player:GetAttribute("CasinoXP") or 0
	-- progression dans le niveau (meme calcul que le serveur)
	local reste, k = xp, 1
	while k < CFG.NIVEAU_MAX and reste >= CFG.XpPourPasser(k) do reste -= CFG.XpPourPasser(k); k += 1 end
	local besoin = (k < CFG.NIVEAU_MAX) and CFG.XpPourPasser(k) or 0
	local ratio = besoin > 0 and math.clamp(reste / besoin, 0, 1) or 1
	TweenService:Create(remplissage, TweenInfo.new(0.4), { Size = UDim2.fromScale(ratio, 1) }):Play()
	remplissage.BackgroundColor3 = COULEURS[rang] or Color3.fromRGB(80, 170, 230)
	nivTexte.Text = ("Niv. %d  ·  %s   (%d %%)"):format(n, rang, math.floor(ratio * 100))
end
for _, a in ipairs({ "CasinoCredits" }) do player:GetAttributeChangedSignal(a):Connect(majCredits) end
for _, a in ipairs({ "CasinoNiveau", "CasinoRang", "CasinoXP" }) do player:GetAttributeChangedSignal(a):Connect(majNiveau) end
majCredits(); majNiveau()

-- ===== boutons =====
local RACCOURCIS = {}   -- touches 1 a 9 : boutons dans l'ordre d'affichage
local function bouton(nom, x, y, w, h, principal, action)
	local b = Instance.new("TextButton"); b.Name = "Bouton" .. nom; b.Text = ""; b.AutoButtonColor = false; b.Position = UDim2.fromOffset(x, y); b.Size = UDim2.fromOffset(w, h); b.BackgroundColor3 = principal and OR or NOIR; b.Parent = racine
	coins(b, 14); contour(b, principal and OR_SOMBRE or OR, 3)
	local grd = Instance.new("UIGradient"); grd.Rotation = 90
	grd.Color = principal and ColorSequence.new(Color3.fromRGB(255, 220, 120), Color3.fromRGB(196, 140, 40)) or ColorSequence.new(Color3.fromRGB(58, 52, 66), Color3.fromRGB(22, 20, 28)); grd.Parent = b
	local ombre = Instance.new("Frame"); ombre.Name = "Ombre"; ombre.ZIndex = 0; ombre.BackgroundColor3 = Color3.new(0, 0, 0); ombre.BackgroundTransparency = 0.55; ombre.Position = UDim2.fromOffset(x + 3, y + 4); ombre.Size = UDim2.fromOffset(w, h); ombre.Parent = racine; coins(ombre, 14)
	local t = principal and 62 or 48
	local ic = Instance.new("ImageLabel"); ic.BackgroundTransparency = 1; ic.Image = ICONES[nom] or ""; ic.Size = UDim2.fromOffset(t, t); ic.Position = UDim2.new(0.5, -t / 2, 0, principal and -11 or 3); ic.Parent = b
	if not ICONES[nom] then ic.Image = ""; local em = Instance.new("TextLabel"); em.BackgroundTransparency = 1; em.Text = (nom == "TITRES") and "👑" or "🐾"; em.TextScaled = true; em.Size = ic.Size; em.Position = ic.Position; em.Parent = b end
	texte(b, nom, UDim2.new(1, -8, 0, principal and 21 or 14), UDim2.new(0, 4, 1, principal and -24 or -18), principal and Color3.new(1, 1, 1) or Color3.fromRGB(255, 236, 190))
	animer(b)
	b.MouseButton1Click:Connect(function() clic:Play(); action() end)
	RACCOURCIS[#RACCOURCIS + 1] = { b = b, action = action, nom = nom }
	return b
end
local X0, Y0 = 28, 128
bouton("SHOP", X0, Y0, 157, 74, true, function() ouvrir("Boutique") end)
local i = 0
for _, def in ipairs(BOUTONS) do
	if def.actif then
		local col, lig = i % 2, math.floor(i / 2)
		local b = bouton(def.nom, X0 + col * 82, Y0 + 85 + lig * 82, 75, 75, false, function()
			if def.evenement then local abri = playerGui:FindFirstChild("SignauxHud"); local e = (abri and abri:FindFirstChild(def.evenement)) or playerGui:FindFirstChild(def.evenement); if e then e:Fire() end else ouvrir(def.onglet) end
		end)
		if def.nom == "QUESTS" then
			-- pastille : nombre de recompenses a reclamer
			local p = Instance.new("TextLabel"); p.Name = "Pastille"; p.Size = UDim2.fromOffset(26, 26); p.Position = UDim2.new(1, -16, 0, -10); p.BackgroundColor3 = Color3.fromRGB(220, 50, 60)
			p.Font = Enum.Font.GothamBlack; p.TextScaled = true; p.TextColor3 = Color3.new(1, 1, 1); p.ZIndex = 5; p.Parent = b
			coins(p, 13)
			local function maj() local n = player:GetAttribute("CasinoMissionsAReclamer") or 0; p.Visible = n > 0; p.Text = tostring(n) end
			maj(); player:GetAttributeChangedSignal("CasinoMissionsAReclamer"):Connect(maj)
		end
		i += 1
	end
end

-- ===== raccourcis clavier (ordinateur) =====
-- 1 a 9 ouvrent les menus dans l'ordre des boutons. Coupes pendant la saisie de texte (chat) et quand un jeu est ouvert
-- (Memory Heist utilise lui-meme les touches 1 a 9).
local UIS = game:GetService("UserInputService")
local clavier = UIS.KeyboardEnabled
local JEUX = { "ArcadeGui", "CartesGui", "DefisGui", "CartesMultiGui" }
local function jeuOuvert()
	for _, n in ipairs(JEUX) do local g = playerGui:FindFirstChild(n); if g and g:IsA("ScreenGui") and g.Enabled then return true end end
	return false
end
if clavier then
	for i, rc in ipairs(RACCOURCIS) do
		if i > 9 then break end
		local p = Instance.new("TextLabel"); p.Name = "Touche"; p.Size = UDim2.fromOffset(20, 20); p.Position = UDim2.fromOffset(4, 4)
		p.BackgroundColor3 = Color3.fromRGB(16, 14, 20); p.BackgroundTransparency = 0.15; p.Font = Enum.Font.GothamBlack; p.TextScaled = true
		p.TextColor3 = Color3.fromRGB(255, 236, 190); p.Text = tostring(i); p.ZIndex = 6; p.Parent = rc.b
		coins(p, 6); contour(p, OR, 1)
	end
	-- rappel permanent et discret sous les boutons
	local dernier = RACCOURCIS[math.min(#RACCOURCIS, 9)]
	local bas = 0
	for _, rc in ipairs(RACCOURCIS) do bas = math.max(bas, rc.b.Position.Y.Offset + rc.b.Size.Y.Offset) end
	local rappel = Instance.new("TextLabel"); rappel.Name = "RappelTouches"; rappel.Position = UDim2.fromOffset(X0, bas + 10); rappel.Size = UDim2.fromOffset(157, 22)
	rappel.BackgroundColor3 = Color3.fromRGB(16, 14, 20); rappel.BackgroundTransparency = 0.3; rappel.Font = Enum.Font.GothamBold; rappel.TextScaled = true
	rappel.TextColor3 = Color3.fromRGB(226, 200, 150); rappel.Text = "1-9 : menus  ·  Alt : souris"; rappel.Parent = racine
	coins(rappel, 6)
	local pad = Instance.new("UIPadding"); pad.PaddingTop = UDim.new(0, 3); pad.PaddingBottom = UDim.new(0, 3); pad.PaddingLeft = UDim.new(0, 6); pad.PaddingRight = UDim.new(0, 6); pad.Parent = rappel
end
local TOUCHES = {}
for i, k in ipairs({ Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five, Enum.KeyCode.Six, Enum.KeyCode.Seven, Enum.KeyCode.Eight, Enum.KeyCode.Nine }) do TOUCHES[k] = i end
for i, k in ipairs({ Enum.KeyCode.KeypadOne, Enum.KeyCode.KeypadTwo, Enum.KeyCode.KeypadThree, Enum.KeyCode.KeypadFour, Enum.KeyCode.KeypadFive, Enum.KeyCode.KeypadSix, Enum.KeyCode.KeypadSeven, Enum.KeyCode.KeypadEight, Enum.KeyCode.KeypadNine }) do TOUCHES[k] = i end
UIS.InputBegan:Connect(function(io, gp)
	if gp or UIS:GetFocusedTextBox() then return end
	local i = TOUCHES[io.KeyCode]
	if not i or jeuOuvert() then return end
	local rc = RACCOURCIS[i]
	if rc then clic:Play(); rc.action() end
end)

-- le HUD s'efface pendant une partie (arcade, cartes) pour ne pas gener
local function partieOuverte()
	for _, nom in ipairs({ "ArcadeGui", "CartesGui", "CartesMultiGui" }) do
		local g = playerGui:FindFirstChild(nom)
		if g and g.Enabled then return true end
	end
	return false
end
task.spawn(function()
	while true do
		task.wait(0.3)
		gui.Enabled = not partieOuverte()
	end
end)
