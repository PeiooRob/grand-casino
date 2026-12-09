-- ClientEconomie : solde permanent + menu du joueur (Profil, Quotidien, Boutique, Historique, Progression).
-- Le client ne fait que DEMANDER au serveur ; toutes les decisions sont prises cote serveur.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotes = RS:WaitForChild("EconomieRemotes")
local API = remotes:WaitForChild("API")
local Maj = remotes:WaitForChild("Maj")
local CFG = require(RS:WaitForChild("CasinoConfig"))

local GOLD = Color3.fromRGB(212, 175, 55)
local BLACK = Color3.fromRGB(14, 14, 18)
local DARK = Color3.fromRGB(30, 30, 38)
local WHITE = Color3.fromRGB(242, 238, 228)
local GRAY = Color3.fromRGB(150, 148, 142)
local GREEN = Color3.fromRGB(50, 170, 90)
local RED = Color3.fromRGB(190, 50, 60)

local ERREURS = {
	deja_reclame = "Déjà réclamé aujourd'hui. Revenez demain !",
	solde_insuffisant = "Solde insuffisant.",
	deja_possede = "Vous possédez déjà cet objet.",
	indisponible = "Cet objet n'est pas encore disponible.",
	non_possede = "Vous ne possédez pas cet objet.",
	trop_rapide = "Trop de demandes, patientez un instant.",
	reseau = "Connexion impossible, réessayez.",
	profil_non_charge = "Vos données se chargent, patientez un instant.",
}

local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end
local function round(o, r)
	local old = o:FindFirstChildOfClass("UICorner")
	if old then old:Destroy() end
	make("UICorner", { CornerRadius = UDim.new(r or 0.12, 0) }, o)
end
local function stroke(o, color, th) make("UIStroke", { Color = color or GOLD, Thickness = th or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o) end
local function label(parent, text, props)
	local l = make("TextLabel", { Text = text, Font = Enum.Font.GothamBold, TextScaled = true, TextColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0 }, parent)
	for k, v in pairs(props or {}) do l[k] = v end
	return l
end
local function button(parent, text, props, cb)
	local b = make("TextButton", { Text = text, Font = Enum.Font.GothamBold, TextScaled = true, TextColor3 = BLACK, BackgroundColor3 = GOLD, AutoButtonColor = true, BorderSizePixel = 0 }, parent)
	for k, v in pairs(props or {}) do b[k] = v end
	round(b)
	if cb then b.Activated:Connect(cb) end
	return b
end
local function fmt(n)
	local s = tostring(math.floor(tonumber(n) or 0))
	local r = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (r:gsub("^ ", ""))
end
local function appel(action, arg)
	local ok, res = pcall(function() return API:InvokeServer(action, arg) end)
	if ok and type(res) == "table" then return res end
	return { ok = false, erreur = "reseau" }
end

local etat = nil
local fetchedAt = 0

-- ===== Affichage permanent : solde, niveau, XP =====
local hudGui = make("ScreenGui", { Name = "EconomieHud", ResetOnSpawn = false, DisplayOrder = 30 }, playerGui)
local hud = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.new(0.92, 0, 0, 66), BackgroundColor3 = BLACK, BackgroundTransparency = 0.1, BorderSizePixel = 0 }, hudGui)
make("UISizeConstraint", { MaxSize = Vector2.new(350, 66) }, hud)
round(hud, 0.18); stroke(hud, GOLD, 2)
local credL = label(hud, "—", { Size = UDim2.fromScale(0.6, 0.46), Position = UDim2.fromScale(0.04, 0.04), TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Left })
local nivL = label(hud, "Chargement…", { Size = UDim2.fromScale(0.6, 0.3), Position = UDim2.fromScale(0.04, 0.5), Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left })
local barBg = make("Frame", { Size = UDim2.new(0.92, 0, 0, 5), Position = UDim2.new(0.04, 0, 1, -10), BackgroundColor3 = DARK, BorderSizePixel = 0 }, hud)
round(barBg, 0.5)
local bar = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = GOLD, BorderSizePixel = 0 }, barBg)
round(bar, 0.5)
local toast = label(hudGui, "", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 80), Size = UDim2.new(0.8, 0, 0, 30), Visible = false, TextColor3 = GOLD, TextStrokeTransparency = 0.4 })
make("UISizeConstraint", { MaxSize = Vector2.new(420, 30) }, toast)
local function annoncer(texte, couleur)
	toast.Text = texte; toast.TextColor3 = couleur or GOLD; toast.Visible = true
	local id = os.clock()
	toast:SetAttribute("id", id)
	task.delay(3.5, function() if toast:GetAttribute("id") == id then toast.Visible = false end end)
end

local function majHud()
	if not etat then return end
	credL.Text = fmt(etat.credits) .. " Crédits"
	nivL.Text = ("Niv. %d  ·  %s"):format(etat.niveau, etat.vip)
	local ratio = (etat.xpBesoin and etat.xpBesoin > 0) and math.clamp(etat.xpDansNiveau / etat.xpBesoin, 0, 1) or 1
	TweenService:Create(bar, TweenInfo.new(0.4), { Size = UDim2.fromScale(ratio, 1) }):Play()
end

-- ===== Fenetre du menu =====
local gui = make("ScreenGui", { Name = "EconomieGui", ResetOnSpawn = false, IgnoreGuiInset = true, Enabled = false, DisplayOrder = 40 }, playerGui)
make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.4, BorderSizePixel = 0, Active = true }, gui)
local win = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.84, 0.88), BackgroundColor3 = BLACK, BorderSizePixel = 0 }, gui)
make("UIAspectRatioConstraint", { AspectRatio = 1.5 }, win)
make("UISizeConstraint", { MaxSize = Vector2.new(1040, 700) }, win)
round(win, 0.03); stroke(win, GOLD, 3)
label(win, "GRAND CASINO  ·  Mon compte", { Size = UDim2.fromScale(0.7, 0.075), Position = UDim2.fromScale(0.15, 0.015), Font = Enum.Font.Fondamento, TextColor3 = GOLD })
button(win, "X", { Size = UDim2.fromScale(0.07, 0.075), Position = UDim2.fromScale(0.915, 0.012), BackgroundColor3 = RED, TextColor3 = WHITE }, function() gui.Enabled = false end)
local content = make("Frame", { Size = UDim2.fromScale(0.94, 0.77), Position = UDim2.fromScale(0.03, 0.2), BackgroundTransparency = 1 }, win)

local ONGLETS = { "Profil", "Quotidien", "Boutique", "Compagnons", "Historique", "Progression" }
local courant = "Profil"
local rendu = {}
local tabBtns = {}
local tick = nil   -- connexion du compte a rebours

local function carte(parent, titre, valeur, pos, taille, couleurValeur)
	local c = make("Frame", { Position = pos, Size = taille, BackgroundColor3 = DARK, BorderSizePixel = 0 }, parent)
	round(c, 0.12)
	label(c, titre, { Size = UDim2.fromScale(0.9, 0.3), Position = UDim2.fromScale(0.05, 0.08), Font = Enum.Font.Gotham, TextColor3 = GRAY })
	label(c, valeur, { Size = UDim2.fromScale(0.9, 0.5), Position = UDim2.fromScale(0.05, 0.42), TextColor3 = couleurValeur or WHITE })
	return c
end

local function afficher(nom)
	courant = nom
	if tick then tick:Disconnect(); tick = nil end
	for n, b in pairs(tabBtns) do
		b.BackgroundColor3 = (n == nom) and GOLD or DARK
		b.TextColor3 = (n == nom) and BLACK or GOLD
	end
	for _, c in ipairs(content:GetChildren()) do c:Destroy() end
	if etat and rendu[nom] then rendu[nom](content) end
end

local function rafraichir(nom)
	local e = appel("etat")
	if e.ok then etat = e; fetchedAt = os.clock(); majHud() end
	afficher(nom or courant)
end

for i, nom in ipairs(ONGLETS) do
	tabBtns[nom] = button(win, nom, { Size = UDim2.fromScale(0.94 / #ONGLETS - 0.012, 0.075), Position = UDim2.fromScale(0.03 + (i - 1) * (0.94 / #ONGLETS), 0.105), BackgroundColor3 = DARK, TextColor3 = GOLD }, function() rafraichir(nom) end)
	make("UITextSizeConstraint", { MaxTextSize = 24 }, tabBtns[nom])
end

-- ----- Profil -----
rendu.Profil = function(root)
	local e = etat
	local img = make("ImageLabel", { Size = UDim2.fromScale(0.2, 0.2), Position = UDim2.fromScale(0.0, 0.02), BackgroundColor3 = DARK, BorderSizePixel = 0 }, root)
	make("UIAspectRatioConstraint", { AspectRatio = 1 }, img)
	round(img, 0.1); stroke(img, GOLD, 2)
	task.spawn(function()
		local ok, url = pcall(Players.GetUserThumbnailAsync, Players, player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
		if ok and img.Parent then img.Image = url end
	end)
	label(root, player.DisplayName, { Size = UDim2.fromScale(0.6, 0.12), Position = UDim2.fromScale(0.24, 0.01), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = GOLD })
	label(root, ("Niveau %d  ·  Titre %s"):format(e.niveau, e.vip), { Size = UDim2.fromScale(0.6, 0.09), Position = UDim2.fromScale(0.24, 0.14), TextXAlignment = Enum.TextXAlignment.Left })
	local bg = make("Frame", { Size = UDim2.fromScale(0.6, 0.05), Position = UDim2.fromScale(0.24, 0.26), BackgroundColor3 = DARK, BorderSizePixel = 0 }, root)
	round(bg, 0.5)
	local ratio = (e.xpBesoin > 0) and math.clamp(e.xpDansNiveau / e.xpBesoin, 0, 1) or 1
	local f = make("Frame", { Size = UDim2.fromScale(ratio, 1), BackgroundColor3 = GOLD, BorderSizePixel = 0 }, bg)
	round(f, 0.5)
	label(root, e.xpBesoin > 0 and ("%s / %s XP pour le niveau suivant"):format(fmt(e.xpDansNiveau), fmt(e.xpBesoin)) or "Niveau maximum atteint", { Size = UDim2.fromScale(0.6, 0.07), Position = UDim2.fromScale(0.24, 0.33), Font = Enum.Font.Gotham, TextColor3 = GRAY, TextXAlignment = Enum.TextXAlignment.Left })
	local prochain = "Titre maximum"
	for _, v in ipairs(CFG.RANGS) do if v.Niveau > e.niveau then prochain = ("%s (niveau %d)"):format(v.Nom, v.Niveau); break end end
	local w, h = UDim2.fromScale(0.31, 0.26), 0
	carte(root, "Solde", fmt(e.credits) .. " Crédits", UDim2.fromScale(0.0, 0.46), w, GOLD)
	carte(root, "Expérience totale", fmt(e.xp) .. " XP", UDim2.fromScale(0.345, 0.46), w)
	carte(root, "Prochain titre", prochain, UDim2.fromScale(0.69, 0.46), w)
	carte(root, "Objets possédés", tostring(e.nbObjets), UDim2.fromScale(0.0, 0.75), w)
	carte(root, "Membre depuis", os.date("%d/%m/%Y", e.creeLe), UDim2.fromScale(0.345, 0.75), w)
	carte(root, "Sauvegarde", e.sansSauvegarde and "Temporaire (test)" or "Active", UDim2.fromScale(0.69, 0.75), w, e.sansSauvegarde and RED or GREEN)
end

-- ----- Recompenses quotidiennes -----
rendu.Quotidien = function(root)
	local q = etat.quotidien
	label(root, "Récompenses quotidiennes", { Size = UDim2.fromScale(0.96, 0.1), Position = UDim2.fromScale(0.02, 0), TextColor3 = GOLD })
	label(root, "Une récompense par jour. Manquer un jour ne fait rien perdre : vous reprenez où vous en étiez.", { Size = UDim2.fromScale(0.96, 0.07), Position = UDim2.fromScale(0.02, 0.1), Font = Enum.Font.Gotham, TextColor3 = GRAY })
	for i = 1, 7 do
		local reclame = i <= q.reclames
		local aujourdhui = q.peutReclamer and i == q.indexAReclamer
		local c = make("Frame", { Position = UDim2.fromScale(0.015 + (i - 1) * 0.1395, 0.22), Size = UDim2.fromScale(0.127, 0.4), BackgroundColor3 = aujourdhui and GOLD or (reclame and Color3.fromRGB(24, 70, 44) or DARK), BorderSizePixel = 0 }, root)
		round(c, 0.1)
		if aujourdhui then stroke(c, WHITE, 3) end
		local sombre = aujourdhui and BLACK or WHITE
		label(c, ("Jour %d"):format(i), { Size = UDim2.fromScale(0.9, 0.2), Position = UDim2.fromScale(0.05, 0.06), TextColor3 = sombre, Font = Enum.Font.Gotham })
		label(c, tostring(q.calendrier[i].grand), { Size = UDim2.fromScale(0.9, 0.3), Position = UDim2.fromScale(0.05, 0.3), TextColor3 = aujourdhui and BLACK or GOLD })
		label(c, tostring(q.calendrier[i].petit), { Size = UDim2.fromScale(0.9, 0.14), Position = UDim2.fromScale(0.05, 0.6), TextColor3 = sombre, Font = Enum.Font.Gotham })
		if reclame then label(c, "Réclamé", { Size = UDim2.fromScale(0.9, 0.14), Position = UDim2.fromScale(0.05, 0.8), TextColor3 = GREEN }) end
	end
	local btn
	btn = button(root, q.peutReclamer and "Réclamer ma récompense" or "Déjà réclamé aujourd'hui", { Size = UDim2.fromScale(0.5, 0.15), Position = UDim2.fromScale(0.25, 0.68), BackgroundColor3 = q.peutReclamer and GOLD or DARK, TextColor3 = q.peutReclamer and BLACK or GRAY, AutoButtonColor = q.peutReclamer }, function()
		if not q.peutReclamer then return end
		q.peutReclamer = false   -- evite un double clic pendant l'appel
		local r = appel("reclamer")
		if r.ok then annoncer(r.texte or ("Jour %d réclamé"):format(r.jour)) else annoncer(ERREURS[r.erreur] or "Action impossible.", RED) end
		rafraichir("Quotidien")
	end)
	local cpt = label(root, "", { Size = UDim2.fromScale(0.7, 0.08), Position = UDim2.fromScale(0.15, 0.86), Font = Enum.Font.Gotham, TextColor3 = GRAY })
	tick = RunService.Heartbeat:Connect(function()
		local reste = math.max(0, math.floor(q.secondes - (os.clock() - fetchedAt)))
		cpt.Text = ("Prochaine récompense dans %02d:%02d:%02d"):format(reste // 3600, (reste % 3600) // 60, reste % 60)
		if reste <= 0 and tick then tick:Disconnect(); tick = nil; task.defer(rafraichir, "Quotidien") end
	end)
end

-- ----- Boutique -----
rendu["Compagnons"] = function(root)
	local CFGc = require(RS:WaitForChild("CasinoConfig"))
	local K = CFGc.COMPAGNONS
	local remC = RS:WaitForChild("CompagnonsRemotes")
	local okE, ec = pcall(function() return remC.Etat:InvokeServer() end)
	if not okE or not ec then label(root, "Chargement impossible, réessaie.", { Size = UDim2.fromScale(1, 0.1), TextColor3 = GRAY }) return end
	label(root, "Compagnons", { Size = UDim2.fromScale(0.4, 0.09), Position = UDim2.fromScale(0, 0), TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Left })
	label(root, "Solde : " .. fmt(ec.credits) .. " Crédits", { Size = UDim2.fromScale(0.6, 0.09), Position = UDim2.fromScale(0.4, 0), TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Right })
	local info = label(root, "Choisis ton compagnon : achat garanti, sans hasard. Les œufs gratuits se gagnent avec ta fortune (PETS).", { Size = UDim2.fromScale(1, 0.06), Position = UDim2.fromScale(0, 0.09), Font = Enum.Font.Gotham, TextColor3 = GRAY, TextXAlignment = Enum.TextXAlignment.Left })
	local liste = make("ScrollingFrame", { Size = UDim2.fromScale(1, 0.84), Position = UDim2.fromScale(0, 0.16), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new() }, root)
	make("UIGridLayout", { CellSize = UDim2.new(0.245, -6, 0, 250), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }, liste)
	local modeles = RS:FindFirstChild("CompagnonsModeles")
	-- fenetre de confirmation
	local conf = make("Frame", { Visible = false, Size = UDim2.fromScale(0.62, 0.42), Position = UDim2.fromScale(0.19, 0.3), BackgroundColor3 = BLACK, BorderSizePixel = 0, ZIndex = 20 }, root)
	round(conf, 0.06); stroke(conf, GOLD, 3)
	local confTexte = label(conf, "", { Size = UDim2.fromScale(0.9, 0.45), Position = UDim2.fromScale(0.05, 0.08), TextColor3 = WHITE, TextWrapped = true, ZIndex = 21 })
	local actionConf
	local bOui = button(conf, "CONFIRMER", { Size = UDim2.fromScale(0.42, 0.24), Position = UDim2.fromScale(0.05, 0.66), BackgroundColor3 = GOLD, TextColor3 = BLACK, ZIndex = 21 }, function() conf.Visible = false; if actionConf then actionConf() end end)
	local bNon = button(conf, "ANNULER", { Size = UDim2.fromScale(0.42, 0.24), Position = UDim2.fromScale(0.53, 0.66), BackgroundColor3 = DARK, TextColor3 = GOLD, ZIndex = 21 }, function() conf.Visible = false end)
	for _, x in ipairs({ bOui, bNon }) do make("UITextSizeConstraint", { MaxTextSize = 22 }, x) end
	for n, c in ipairs(ec.liste) do
		local col = K.RARETES[c.rarete] or WHITE
		local possede = c.copies > 0
		local carte = make("Frame", { BackgroundColor3 = DARK, BorderSizePixel = 0, LayoutOrder = n }, liste)
		round(carte, 0.07)
		local trait = make("UIStroke", { Color = col, Thickness = 2, Transparency = possede and 0.5 or 0 }, carte)
		make("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(34, 28, 44), Color3.fromRGB(16, 14, 20)), Rotation = 90 }, carte)
		-- apercu 3D qui tourne doucement
		local vp = make("ViewportFrame", { BackgroundTransparency = 1, Size = UDim2.new(1, -16, 0, 104), Position = UDim2.fromOffset(8, 6), Ambient = Color3.fromRGB(205, 205, 205), LightColor = Color3.new(1, 1, 1) }, carte)
		local src = modeles and modeles:FindFirstChild(c.id)
		if src then
			local m = src:Clone(); m.Parent = vp
			local cam = Instance.new("Camera"); cam.FieldOfView = 40; cam.Parent = vp; vp.CurrentCamera = cam
			local ang = math.rad(200 + n * 13)
			task.spawn(function()
				while vp.Parent do
					ang += 0.015
					cam.CFrame = CFrame.lookAt(Vector3.new(math.sin(ang) * 6.5, 1.2, math.cos(ang) * 6.5), Vector3.new(0, 0, 0))
					task.wait(1 / 30)
				end
			end)
		end
		label(carte, c.nom, { Size = UDim2.new(1, -12, 0, 22), Position = UDim2.fromOffset(6, 112), TextColor3 = WHITE })
		label(carte, string.upper(c.rarete):gsub("é", "É"), { Size = UDim2.new(1, -12, 0, 16), Position = UDim2.fromOffset(6, 134), TextColor3 = col })
		label(carte, fmt(c.prixCredits or 0) .. " Crédits  ·  niveau " .. tostring(c.niveauBoutique or "-"), { Size = UDim2.new(1, -12, 0, 18), Position = UDim2.fromOffset(6, 152), Font = Enum.Font.Gotham, TextColor3 = GOLD })
		label(carte, "Évolution finale : " .. (c.nomEvo or "?"), { Size = UDim2.new(1, -12, 0, 15), Position = UDim2.fromOffset(6, 172), Font = Enum.Font.Gotham, TextColor3 = GRAY })
		local texte, fond, actif
		if possede then texte, fond, actif = "DÉJÀ POSSÉDÉ", Color3.fromRGB(40, 70, 52), false
		elseif (ec.niveau or 1) < (c.niveauBoutique or 1) then texte, fond, actif = "NIVEAU INSUFFISANT (" .. c.niveauBoutique .. ")", Color3.fromRGB(46, 40, 54), false
		elseif (ec.credits or 0) < (c.prixCredits or 0) then texte, fond, actif = "PAS ASSEZ DE CRÉDITS", Color3.fromRGB(46, 40, 54), false
		else texte, fond, actif = "ACHETER", GOLD, true end
		local b = button(carte, texte, { Size = UDim2.new(1, -16, 0, 40), Position = UDim2.new(0, 8, 1, -48), BackgroundColor3 = fond, TextColor3 = actif and BLACK or (possede and Color3.fromRGB(150, 230, 170) or GRAY) }, function()
			if not actif then return end
			confTexte.Text = ("Acheter %s (%s) pour %s Crédits ?\nAchat garanti, ajouté tout de suite dans PETS."):format(c.nom, c.rarete, fmt(c.prixCredits))
			actionConf = function()
				local okA, r = pcall(function() return remC.AcheterCompagnon:InvokeServer(c.id) end)
				local messages = { possede = "Tu possèdes déjà ce compagnon.", niveau = "Niveau insuffisant.", credits = "Pas assez de Crédits.", patiente = "Patiente un instant.", profil = "Profil non chargé.", inconnu = "Compagnon inconnu.", erreur = "Achat impossible." }
				if okA and r and r.ok then
					info.Text = ("%s est à toi ! Retrouve-le dans PETS."):format(r.nom); info.TextColor3 = GOLD
					task.delay(0.6, function() rafraichir("Compagnons") end)
				else
					info.Text = (okA and r and messages[r.code]) or "Achat impossible."; info.TextColor3 = Color3.fromRGB(255, 110, 110)
				end
			end
			conf.Visible = true
		end)
		make("UITextSizeConstraint", { MaxTextSize = 18 }, b)
	end
end

-- position de defilement de la boutique, gardee quand la liste est reconstruite apres Acheter / Equiper / Retirer
local defilementBoutique = nil
rendu.Boutique = function(root)
	label(root, "Boutique", { Size = UDim2.fromScale(0.4, 0.09), Position = UDim2.fromScale(0.0, 0), TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Left })
	label(root, "Solde : " .. fmt(etat.credits) .. " Crédits", { Size = UDim2.fromScale(0.5, 0.09), Position = UDim2.fromScale(0.5, 0), TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Right })
	local liste = make("ScrollingFrame", { Size = UDim2.fromScale(1, 0.88), Position = UDim2.fromScale(0, 0.11), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new() }, root)
	make("UIGridLayout", { CellSize = UDim2.new(0.325, -4, 0, 168), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }, liste)
	if defilementBoutique then
		local pos = defilementBoutique
		defilementBoutique = nil
		task.spawn(function()
			game:GetService("RunService").RenderStepped:Wait()   -- la taille du canevas est calculee apres une image
			if liste.Parent then liste.CanvasPosition = pos end
		end)
	end
	for n, a in ipairs(etat.boutique) do
		local c = make("Frame", { BackgroundColor3 = DARK, BorderSizePixel = 0, LayoutOrder = n }, liste)
		round(c, 0.08)
		if a.Equipe then stroke(c, GOLD, 2) end
		label(c, a.Nom, { Size = UDim2.fromScale(0.9, 0.17), Position = UDim2.fromScale(0.05, 0.04), TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Left })
		label(c, a.Description or "", { Size = UDim2.fromScale(0.9, 0.27), Position = UDim2.fromScale(0.05, 0.22), Font = Enum.Font.Gotham, TextColor3 = GRAY, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top })
		local peut = etat.credits >= a.Prix
		label(c, a.Possede and (a.Equipe and "Équipé" or "Possédé") or (a.Exclusif and "Récompense exclusive" or (fmt(a.Prix) .. " Crédits")), { Size = UDim2.fromScale(0.9, 0.15), Position = UDim2.fromScale(0.05, 0.52), TextColor3 = a.Possede and GREEN or (peut and WHITE or RED), TextXAlignment = Enum.TextXAlignment.Left })
		local texte, couleur, action = "Acheter", GOLD, "acheter"
		if not a.Disponible and not (a.Exclusif and a.Possede) then texte, couleur, action = a.Exclusif and "Exclusif" or "Bientôt", DARK, nil
		elseif a.Possede and a.Equipe then texte, couleur, action = "Retirer", DARK, "retirer"
		elseif a.Possede then texte, couleur, action = "Équiper", GOLD, "equiper"
		elseif not peut then couleur = Color3.fromRGB(90, 80, 40) end
		button(c, texte, { Size = UDim2.fromScale(0.9, 0.24), Position = UDim2.fromScale(0.05, 0.71), BackgroundColor3 = couleur, TextColor3 = (couleur == DARK) and GOLD or BLACK, AutoButtonColor = action ~= nil }, function()
			if not action then return end
			local r = appel(action, a.Id)
			if r.ok then
				if action == "acheter" then annoncer(("Achat : %s"):format(a.Nom)) end
			else annoncer(ERREURS[r.erreur] or "Action impossible.", RED) end
			defilementBoutique = liste.CanvasPosition
			rafraichir("Boutique")
		end)
	end
end

-- ----- Historique -----
rendu.Historique = function(root)
	local r = appel("historique")
	label(root, "Historique des transactions", { Size = UDim2.fromScale(0.96, 0.09), Position = UDim2.fromScale(0.02, 0), TextColor3 = GOLD })
	local cols = { { "Date", 0.0, 0.2 }, { "Type", 0.2, 0.14 }, { "Détail", 0.34, 0.24 }, { "Gagné", 0.58, 0.14 }, { "Dépensé", 0.72, 0.14 }, { "Solde", 0.86, 0.14 } }
	local entete = make("Frame", { Size = UDim2.fromScale(1, 0.08), Position = UDim2.fromScale(0, 0.1), BackgroundColor3 = DARK, BorderSizePixel = 0 }, root)
	round(entete, 0.2)
	for _, c in ipairs(cols) do label(entete, c[1], { Size = UDim2.fromScale(c[3], 1), Position = UDim2.fromScale(c[2], 0), TextColor3 = GOLD, Font = Enum.Font.GothamBold }) end
	local liste = make("ScrollingFrame", { Size = UDim2.fromScale(1, 0.8), Position = UDim2.fromScale(0, 0.19), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new() }, root)
	make("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, liste)
	if not r.ok or #r.historique == 0 then
		label(root, "Aucune transaction pour le moment.", { Size = UDim2.fromScale(0.8, 0.1), Position = UDim2.fromScale(0.1, 0.4), TextColor3 = GRAY, Font = Enum.Font.Gotham })
		return
	end
	for i, e in ipairs(r.historique) do
		local ligne = make("Frame", { Size = UDim2.new(1, -8, 0, 34), BackgroundColor3 = (i % 2 == 0) and Color3.fromRGB(22, 22, 28) or DARK, BorderSizePixel = 0, LayoutOrder = i }, liste)
		round(ligne, 0.15)
		local vals = { os.date("%d/%m %H:%M", e.t), e.type, e.detail, e.gagne > 0 and ("+" .. fmt(e.gagne)) or "", e.depense > 0 and ("-" .. fmt(e.depense)) or "", fmt(e.solde) }
		for k, c in ipairs(cols) do
			local couleur = WHITE
			if k == 4 then couleur = GREEN elseif k == 5 then couleur = RED elseif k == 6 then couleur = GOLD end
			label(ligne, vals[k], { Size = UDim2.new(c[3], -6, 0.7, 0), Position = UDim2.new(c[2], 4, 0.15, 0), TextColor3 = couleur, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left })
		end
	end
end

-- ----- Progression et titres de niveau -----
rendu.Progression = function(root)
	local e = etat
	label(root, ("Niveau %d / %d"):format(e.niveau, CFG.NIVEAU_MAX), { Size = UDim2.fromScale(0.5, 0.1), Position = UDim2.fromScale(0.02, 0), TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Left })
	local bg = make("Frame", { Size = UDim2.fromScale(0.96, 0.05), Position = UDim2.fromScale(0.02, 0.11), BackgroundColor3 = DARK, BorderSizePixel = 0 }, root)
	round(bg, 0.5)
	local ratio = (e.xpBesoin > 0) and math.clamp(e.xpDansNiveau / e.xpBesoin, 0, 1) or 1
	round(make("Frame", { Size = UDim2.fromScale(ratio, 1), BackgroundColor3 = GOLD, BorderSizePixel = 0 }, bg), 0.5)
	label(root, e.xpBesoin > 0 and ("%s / %s XP"):format(fmt(e.xpDansNiveau), fmt(e.xpBesoin)) or "Niveau maximum", { Size = UDim2.fromScale(0.5, 0.07), Position = UDim2.fromScale(0.02, 0.17), Font = Enum.Font.Gotham, TextColor3 = GRAY, TextXAlignment = Enum.TextXAlignment.Left })
	for i, v in ipairs(CFG.RANGS) do
		local atteint = e.niveau >= v.Niveau
		local actuel = (e.vip == v.Nom)
		local ligne = make("Frame", { Position = UDim2.fromScale(0.02, 0.25 + (i - 1) * 0.07), Size = UDim2.fromScale(0.96, 0.062), BackgroundColor3 = actuel and Color3.fromRGB(70, 56, 14) or DARK, BorderSizePixel = 0 }, root)
		round(ligne, 0.15)
		if actuel then stroke(ligne, GOLD, 2) end
		label(ligne, v.Nom, { Size = UDim2.fromScale(0.3, 0.7), Position = UDim2.fromScale(0.03, 0.15), TextColor3 = atteint and GOLD or GRAY, TextXAlignment = Enum.TextXAlignment.Left })
		label(ligne, ("Niveau %d requis"):format(v.Niveau), { Size = UDim2.fromScale(0.35, 0.6), Position = UDim2.fromScale(0.35, 0.2), Font = Enum.Font.Gotham, TextColor3 = WHITE })
		label(ligne, actuel and "Titre actuel" or (atteint and "Débloqué" or "Verrouillé"), { Size = UDim2.fromScale(0.25, 0.6), Position = UDim2.fromScale(0.72, 0.2), TextColor3 = actuel and GOLD or (atteint and GREEN or GRAY), TextXAlignment = Enum.TextXAlignment.Right })
	end
	label(root, "Gagnez de l'XP en jouant (arcade, cartes, jardin), en restant actif et grâce aux défis. Les missions arrivent bientôt.", { Size = UDim2.fromScale(0.96, 0.1), Position = UDim2.fromScale(0.02, 0.87), Font = Enum.Font.Gotham, TextColor3 = GRAY })
end

-- ===== Ouverture / fermeture =====
local function arcadeOuvert()
	local a = playerGui:FindFirstChild("ArcadeGui")
	return a and a.Enabled
end
local function ouvrir()
	if arcadeOuvert() then return end
	gui.Enabled = true
	rafraichir("Profil")
end
local function basculer()
	if gui.Enabled then gui.Enabled = false else ouvrir() end
end
button(hud, "MENU", { Size = UDim2.fromScale(0.28, 0.56), Position = UDim2.fromScale(0.68, 0.1) }, basculer)
-- Nouveau HUD (ClientHud) : il ouvre un onglet precis du menu ; l'ancien bandeau est masque.
local ouvrirEvt = Instance.new("BindableEvent"); ouvrirEvt.Name = "OuvrirMenuCasino"; ouvrirEvt.Parent = playerGui
ouvrirEvt.Event:Connect(function(onglet)
	if arcadeOuvert() then return end
	if gui.Enabled and courant == onglet then gui.Enabled = false return end
	gui.Enabled = true
	rafraichir(onglet or "Profil")
end)
hudGui.Enabled = false

UIS.InputBegan:Connect(function(input, traite)
	if traite then return end
	if input.KeyCode == Enum.KeyCode.M then basculer()
	elseif input.KeyCode == Enum.KeyCode.G then
		-- animation speciale (achetee en boutique)
		if etat and etat.equipe and etat.equipe.animation_speciale then
			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			if hum then pcall(function() hum:PlayEmote("dance3") end) end
		end
	end
end)

-- ===== Mises a jour envoyees par le serveur =====
Maj.OnClientEvent:Connect(function(d)
	if type(d) ~= "table" or not etat then return end
	local avant = etat.credits
	etat.credits, etat.xp, etat.niveau, etat.vip = d.credits, d.xp, d.niveau, d.vip
	local e2 = appel("etat")   -- XP dans le niveau, etc.
	if e2.ok then etat = e2; fetchedAt = os.clock() end
	majHud()
	if avant and d.credits > avant then annoncer(("+%s Crédits"):format(fmt(d.credits - avant))) end
	if gui.Enabled and (courant == "Profil" or courant == "Progression") then afficher(courant) end
end)

-- chargement initial (le profil peut mettre quelques secondes a arriver)
task.spawn(function()
	for _ = 1, 40 do
		local e = appel("etat")
		if e.ok then etat = e; fetchedAt = os.clock(); majHud(); return end
		task.wait(1)
	end
	nivL.Text = "Données indisponibles"
end)
