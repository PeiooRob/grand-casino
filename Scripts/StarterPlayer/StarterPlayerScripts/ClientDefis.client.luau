-- ClientDefis : interface des nouveaux jeux du Neon District (choix de difficulte, jeu, ecran de fin).
-- Affichage uniquement : le serveur calcule tout (position du curseur, points, recompense).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local CFG = require(RS:WaitForChild("CasinoConfig"))
local D = CFG.DEFIS
local remotes = RS:WaitForChild("DefisRemotes")
local RE_Ouvrir, RF_Commencer, RE_Action, RE_Etat, RE_Quitter = remotes:WaitForChild("Ouvrir"), remotes:WaitForChild("Commencer"), remotes:WaitForChild("Action"), remotes:WaitForChild("Etat"), remotes:WaitForChild("Quitter")

local NOIR, NOIR2, BLANC, GRIS = Color3.fromRGB(10, 8, 16), Color3.fromRGB(26, 22, 36), Color3.fromRGB(240, 236, 250), Color3.fromRGB(150, 146, 170)
local MAG, CYA, OR = Color3.fromRGB(230, 60, 200), Color3.fromRGB(60, 210, 240), Color3.fromRGB(240, 200, 100)
local TITRES = { reactor = { nom = "REACTOR", couleur = Color3.fromRGB(255, 90, 40), regle = "Arrête le curseur dans la zone parfaite. 10 manches de plus en plus rapides, 3 erreurs maximum." } }
TITRES.heist = { nom = "MEMORY HEIST", couleur = Color3.fromRGB(170, 90, 255), regle = "Mémorise le code du coffre et rejoue-le dans l'ordre. Le code s'allonge à chaque réussite. 8 manches, 3 erreurs." }
TITRES.voltage = { nom = "HIGH VOLTAGE", couleur = Color3.fromRGB(60, 200, 255), regle = "Frappe UNIQUEMENT sur l'éclair vert GO. Ignore les pièges rouges, orange et les faux verts. 15 signaux, 3 erreurs." }
TITRES.beat = { nom = "NEON BEAT", couleur = Color3.fromRGB(255, 70, 200), regle = "Appuie au rythme quand les flèches touchent les cibles : D F J K (ou touche les colonnes). Combos ×2, ne vide pas ta jauge d'énergie !" }
TITRES.drift = { nom = "NEON DRIFT", couleur = Color3.fromRGB(255, 120, 60), regle = "Change de voie pour éviter les barrières (← → ou Q/D, ou touche la moitié de l'écran). Ramasse les boosts cyan. 3 boucliers : termine la course !" }
TITRES.moto = { nom = "CYBER MOTO", couleur = Color3.fromRGB(120, 230, 255), regle = "Tunnel à 5 voies : place-toi dans l'ouverture des murs (A/Q, D ou flèches), SAUTE les lasers rouges au sol (Espace, Z, ↑) et BAISSE-TOI sous les lasers orange (S, ↓). 3 vies." }
TITRES.hack = { nom = "HACK THE GRID", couleur = Color3.fromRGB(60, 255, 140), regle = "Clique sur les tuiles pour les faire tourner et relie la SOURCE (à gauche) à la CIBLE (à droite) avant la fin du chrono. 3 grilles. N'alimente pas les virus rouges !" }
TITRES.rush = { nom = "CREDIT RUSH", couleur = Color3.fromRGB(255, 200, 60), regle = "Attrape les objets avant qu'ils disparaissent : pièce = un clic · lingot = reste appuyé · liasse = glisse dans le sens de la flèche (ou flèches du clavier) · diamant = double-clic. Ne touche JAMAIS les faux jetons rouges ! Enchaîne pour le combo ×4. 45 secondes." }
TITRES.hockey = { nom = "NEON HOCKEY", couleur = Color3.fromRGB(80, 200, 255), regle = "Déplace ton poussoir à la souris (ou au doigt) et marque dans le but adverse. Premier à 5 buts. Choisis la force de l'ordinateur, ou DUEL pour affronter un autre joueur." }
local function make(cl, p, parent) local o = Instance.new(cl); for k, v in pairs(p) do o[k] = v end; o.Parent = parent; return o end
local function coins(o, r) make("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function texte(parent, t, p, maxi)
	local l = make("TextLabel", { BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextScaled = true, Text = t, TextColor3 = BLANC }, parent)
	for k, v in pairs(p or {}) do l[k] = v end
	make("UITextSizeConstraint", { MaxTextSize = maxi or 22 }, l)
	return l
end
local function fmt(n) n = math.floor(tonumber(n) or 0); return (tostring(n):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")) end
local function son(id, vol, vitesse) local s = make("Sound", { SoundId = id, Volume = vol or 0.5, PlaybackSpeed = vitesse or 1 }, playerGui); s:Play(); game:GetService("Debris"):AddItem(s, 3) end

local gui = make("ScreenGui", { Name = "DefisGui", ResetOnSpawn = false, Enabled = false, DisplayOrder = 60, IgnoreGuiInset = true }, playerGui)
local fond = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.25 }, gui)
local panneau = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.62, 0.7), BackgroundColor3 = NOIR }, gui)
make("UISizeConstraint", { MaxSize = Vector2.new(860, 560), MinSize = Vector2.new(320, 300) }, panneau)
coins(panneau, 18)
local contour = make("UIStroke", { Color = MAG, Thickness = 3 }, panneau)
local titre = texte(panneau, "", { Font = Enum.Font.GothamBlack, Size = UDim2.new(1, -140, 0, 46), Position = UDim2.fromOffset(24, 14), TextXAlignment = Enum.TextXAlignment.Left }, 42)
local quitter = make("TextButton", { Text = "X", Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = BLANC, BackgroundColor3 = Color3.fromRGB(170, 40, 50), Size = UDim2.fromOffset(48, 42), Position = UDim2.new(1, -66, 0, 14) }, panneau)
coins(quitter, 10)
local zone = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -48, 1, -84), Position = UDim2.fromOffset(24, 72) }, panneau)
local function vider() for _, o in ipairs(zone:GetChildren()) do o:Destroy() end end

local jeuCourant, enJeu, etat = nil, false, nil
local conn = nil
local function fermer()
	if enJeu then RE_Quitter:FireServer() end
	enJeu = false
	if conn then conn:Disconnect(); conn = nil end
	gui.Enabled = false
end
quitter.MouseButton1Click:Connect(fermer)

-- ===== choix de la difficulte =====
local function menu(jeu)
	jeuCourant = jeu
	local T = TITRES[jeu]
	titre.Text = T.nom; titre.TextColor3 = T.couleur; contour.Color = T.couleur
	vider()
	texte(zone, T.regle, { Size = UDim2.new(1, 0, 0, 44), Font = Enum.Font.GothamMedium, TextColor3 = GRIS, TextWrapped = true }, 18)
	local serie = player:GetAttribute("CasinoSerie") or 0
	texte(zone, ("Bonus de série actuel : ×%.1f  (plus la difficulté est haute, plus ça rapporte — rater ne coûte rien)"):format(CFG.MultSerie(serie)), { Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 50), TextColor3 = OR, Font = Enum.Font.GothamMedium }, 16)
	for i, d in ipairs(D.DIFFICULTES) do
		local b = make("TextButton", { Text = "", AutoButtonColor = true, BackgroundColor3 = NOIR2, Size = UDim2.new(0.25, -10, 0, 150), Position = UDim2.new((i - 1) * 0.25, 5, 0, 92) }, zone)
		coins(b, 12); make("UIStroke", { Color = d.couleur, Thickness = 2 }, b)
		texte(b, d.nom, { Size = UDim2.new(1, -12, 0, 34), Position = UDim2.fromOffset(6, 14), TextColor3 = d.couleur, Font = Enum.Font.GothamBlack }, 24)
		texte(b, ("×%.1f"):format(d.mult), { Size = UDim2.new(1, -12, 0, 40), Position = UDim2.fromOffset(6, 56), TextColor3 = BLANC, Font = Enum.Font.GothamBlack }, 34)
		texte(b, ("jusqu'à %s Crédits"):format(fmt(D.BASE_CREDITS * d.mult)), { Size = UDim2.new(1, -12, 0, 22), Position = UDim2.fromOffset(6, 108), TextColor3 = GRIS, Font = Enum.Font.GothamMedium }, 15)
		b.MouseButton1Click:Connect(function()
			local ok, r = pcall(function() return RF_Commencer:InvokeServer(jeu, i) end)
			if ok and r and r.ok then enJeu = true; son("rbxasset://sounds/electronicpingshort.wav", 0.4) else
				texte(zone, (r and r.erreur == "loin") and "Rapproche-toi de la borne." or "Impossible de lancer la partie.", { Size = UDim2.new(1, 0, 0, 24), Position = UDim2.fromOffset(0, 260), TextColor3 = Color3.fromRGB(240, 90, 90) }, 18)
			end
		end)
	end
	if jeu == "hockey" then
		local bd = make("TextButton", { Text = "⚔ DUEL CONTRE UN JOUEUR", Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = NOIR, BackgroundColor3 = Color3.fromRGB(80, 200, 255), Size = UDim2.new(0.6, 0, 0, 40), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 252) }, zone)
		coins(bd, 10); make("UITextSizeConstraint", { MaxTextSize = 20 }, bd)
		bd.MouseButton1Click:Connect(function()
			local ok, r = pcall(function() return RF_Commencer:InvokeServer(jeu, 5) end)
			if ok and r and r.ok then enJeu = true end
		end)
	end
	texte(zone, "Appuie sur ESPACE, clique ou touche l'écran pour jouer.", { Size = UDim2.new(1, 0, 0, 22), Position = UDim2.new(0, 0, 1, -26), TextColor3 = GRIS, Font = Enum.Font.GothamMedium }, 15)
	gui.Enabled = true
end
RE_Ouvrir.OnClientEvent:Connect(menu)

-- ===== REACTOR =====
local R = {}
local function construireReactor()
	vider()
	R.info = texte(zone, "", { Size = UDim2.new(1, 0, 0, 28), TextColor3 = BLANC, Font = Enum.Font.GothamBold }, 22)
	R.jauge = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.new(1, -20, 0, 64), BackgroundColor3 = NOIR2 }, zone)
	coins(R.jauge, 12); make("UIStroke", { Color = Color3.fromRGB(80, 70, 110), Thickness = 2 }, R.jauge)
	R.zone = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(0.1, 1), BackgroundColor3 = Color3.fromRGB(60, 210, 120), BackgroundTransparency = 0.25 }, R.jauge)
	coins(R.zone, 8)
	R.coeur = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = Color3.fromRGB(200, 255, 210) }, R.zone)
	R.curseur = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(0, 8, 1, 22), BackgroundColor3 = Color3.fromRGB(255, 90, 40) }, R.jauge)
	coins(R.curseur, 4)
	R.msg = texte(zone, "", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.58, 0), Size = UDim2.new(1, 0, 0, 56), Font = Enum.Font.GothamBlack, TextColor3 = OR }, 48)
	R.bas = texte(zone, "", { Position = UDim2.new(0, 0, 1, -30), Size = UDim2.new(1, 0, 0, 26), TextColor3 = GRIS, Font = Enum.Font.GothamMedium }, 18)
	R.bouton = make("TextButton", { Text = "STOP !", Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = NOIR, BackgroundColor3 = Color3.fromRGB(255, 90, 40), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -40), Size = UDim2.new(0.4, 0, 0, 56) }, zone)
	coins(R.bouton, 14); make("UITextSizeConstraint", { MaxTextSize = 32 }, R.bouton)
	R.bouton.MouseButton1Click:Connect(function() if etat and etat.manche then RE_Action:FireServer({ manche = etat.manche }) end end)
end
local function positionReactor(m, t)
	local u = ((t - m.t0) * m.vitesse * 2 + m.phase * 2) % 2
	local p = (u <= 1) and u or (2 - u)
	return (m.sens == -1) and (1 - p) or p
end
UIS.InputBegan:Connect(function(io, gp)
	if not enJeu or jeuCourant ~= "reactor" then return end
	if io.KeyCode == Enum.KeyCode.Space or (io.UserInputType == Enum.UserInputType.Touch and not gp) then
		if etat and etat.manche then RE_Action:FireServer({ manche = etat.manche }) end
	end
end)
local function coeursTexte(e, m) local t = "" for i = 1, m do t = t .. ((i <= m - e) and "♥ " or "♡ ") end return t end

local function ecranFin(r)
	enJeu = false
	if conn then conn:Disconnect(); conn = nil end
	vider()
	local T = TITRES[jeuCourant]
	texte(zone, r.abandon and "PARTIE ABANDONNÉE" or (r.victoire and "BRAVO !" or "PARTIE TERMINÉE"), { Size = UDim2.new(1, 0, 0, 50), Font = Enum.Font.GothamBlack, TextColor3 = r.victoire and Color3.fromRGB(90, 220, 130) or T.couleur }, 44)
	texte(zone, ("Score : %s / %s   ·   %s"):format(fmt(r.score), fmt(r.scoreMax), r.difficulte), { Size = UDim2.new(1, 0, 0, 30), Position = UDim2.fromOffset(0, 60), TextColor3 = BLANC }, 24)
	texte(zone, r.nouveauRecord and ("NOUVEAU RECORD : %s !"):format(fmt(r.record)) or ("Record : %s"):format(fmt(r.record)), { Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 96), TextColor3 = r.nouveauRecord and OR or GRIS }, 20)
	texte(zone, ("+%s Crédits   ·   +%s XP"):format(fmt(r.credits), fmt(r.xp)), { Size = UDim2.new(1, 0, 0, 40), Position = UDim2.fromOffset(0, 136), TextColor3 = OR, Font = Enum.Font.GothamBlack }, 34)
	texte(zone, r.victoire and ("Série : %d victoire(s) d'affilée%s"):format(r.serie, r.multSerie > 1 and ("  ·  bonus ×%.1f appliqué"):format(r.multSerie) or "") or (r.abandon and "Partie abandonnée : pas de récompense, ta série est conservée." or "Série remise à zéro — retente ta chance !"), { Size = UDim2.new(1, 0, 0, 24), Position = UDim2.fromOffset(0, 184), TextColor3 = GRIS, Font = Enum.Font.GothamMedium }, 18)
	local rejouer = make("TextButton", { Text = "REJOUER", Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = NOIR, BackgroundColor3 = T.couleur, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.new(0.36, 0, 0, 52) }, zone)
	coins(rejouer, 12); make("UITextSizeConstraint", { MaxTextSize = 28 }, rejouer)
	rejouer.MouseButton1Click:Connect(function() menu(jeuCourant) end)
	son("rbxasset://sounds/electronicpingshort.wav", 0.5, r.victoire and 1.2 or 0.8)
end

RE_Etat.OnClientEvent:Connect(function(data)
	if data.jeu and TITRES[data.jeu] then jeuCourant = data.jeu end
	if not jeuCourant then return end
	if data.type == "fin" then ecranFin(data) return end
	if jeuCourant == "reactor" then
		if data.type == "manche" then
			if not R.jauge or not R.jauge.Parent then construireReactor() end
			etat = data
			R.zone.Size = UDim2.fromScale(data.demi * 2, 1)
			R.zone.Position = UDim2.fromScale(data.centre, 0)
			R.msg.Text = "PRÊT ?"; R.msg.TextColor3 = GRIS
			R.info.Text = ("Manche %d / %d    ·    Score %s"):format(data.manche, data.total, fmt(data.score))
			R.bas.Text = coeursTexte(data.erreurs, data.erreursMax)
			if conn then conn:Disconnect() end
			conn = RunService.RenderStepped:Connect(function()
				local t = workspace:GetServerTimeNow()
				if t >= data.t0 and R.msg.Text == "PRÊT ?" then R.msg.Text = "" end
				R.curseur.Position = UDim2.fromScale(t < data.t0 and positionReactor(data, data.t0) or positionReactor(data, t), 0.5)
			end)
		elseif data.type == "resultat" then
			if conn then conn:Disconnect(); conn = nil end
			if data.position then R.curseur.Position = UDim2.fromScale(data.position, 0.5) end
			R.msg.Text = data.ok and (data.message .. "  +" .. data.points) or data.message
			R.msg.TextColor3 = data.ok and Color3.fromRGB(90, 230, 140) or Color3.fromRGB(240, 80, 80)
			R.info.Text = ("Manche %d / %d    ·    Score %s"):format(etat.manche, etat.total, fmt(data.score))
			R.bas.Text = coeursTexte(data.erreurs, etat.erreursMax)
			son("rbxasset://sounds/electronicpingshort.wav", 0.35, data.ok and (1 + data.points / 200) or 0.6)
			etat = { manche = nil, total = etat.total, erreursMax = etat.erreursMax }
		end
	end
end)

-- ===== MEMORY HEIST =====
local SYMBOLES = { "💎", "⭐", "🔑", "👑", "🔔", "🍀", "❤️", "🎲", "🌙" }
local TEINTES = { Color3.fromRGB(70, 200, 240), Color3.fromRGB(240, 200, 70), Color3.fromRGB(230, 140, 60), Color3.fromRGB(240, 210, 110), Color3.fromRGB(200, 170, 90), Color3.fromRGB(90, 210, 110), Color3.fromRGB(240, 80, 110), Color3.fromRGB(230, 230, 240), Color3.fromRGB(220, 170, 60) }
local H = { cases = {} }
local heistEtat = nil
local function caseCouleur(i, mode)
	local b = H.cases[i]
	if not b then return end
	if mode == "allume" then b.BackgroundColor3 = TEINTES[i]:Lerp(Color3.new(1, 1, 1), 0.25)
	elseif mode == "leurre" then b.BackgroundColor3 = Color3.fromRGB(230, 40, 50)
	elseif mode == "bon" then b.BackgroundColor3 = Color3.fromRGB(70, 210, 120)
	elseif mode == "faux" then b.BackgroundColor3 = Color3.fromRGB(230, 40, 50)
	else b.BackgroundColor3 = NOIR2 end
end
local function construireHeist()
	vider()
	H.cases = {}
	H.info = texte(zone, "", { Size = UDim2.new(1, 0, 0, 28), TextColor3 = BLANC, Font = Enum.Font.GothamBold }, 22)
	H.msg = texte(zone, "", { Size = UDim2.new(1, 0, 0, 34), Position = UDim2.fromOffset(0, 32), Font = Enum.Font.GothamBlack, TextColor3 = OR }, 30)
	local grille = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 74), Size = UDim2.new(0, 0, 1, -112), BackgroundTransparency = 1 }, zone)
	make("UIAspectRatioConstraint", { AspectRatio = 1 }, grille)
	grille.Size = UDim2.new(1, 0, 1, -112)
	make("UIGridLayout", { CellSize = UDim2.new(1 / 3, -8, 1 / 3, -8), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }, grille)
	for i = 1, 9 do
		local b = make("TextButton", { Text = SYMBOLES[i], Font = Enum.Font.GothamBlack, TextScaled = true, BackgroundColor3 = NOIR2, TextColor3 = BLANC, LayoutOrder = i, AutoButtonColor = false }, grille)
		coins(b, 12); make("UIStroke", { Color = TEINTES[i], Thickness = 2 }, b)
		make("UITextSizeConstraint", { MaxTextSize = 48 }, b)
		H.cases[i] = b
		b.MouseButton1Click:Connect(function()
			if heistEtat and heistEtat.saisieOuverte then RE_Action:FireServer({ manche = heistEtat.manche, cell = i }) end
		end)
	end
	H.bas = texte(zone, "", { Position = UDim2.new(0, 0, 1, -30), Size = UDim2.new(1, 0, 0, 26), TextColor3 = GRIS, Font = Enum.Font.GothamMedium }, 18)
end
UIS.InputBegan:Connect(function(io, gp)
	if gp or jeuCourant ~= "heist" or not (heistEtat and heistEtat.saisieOuverte) then return end
	local k = io.KeyCode.Value - Enum.KeyCode.One.Value + 1
	if k >= 1 and k <= 9 then RE_Action:FireServer({ manche = heistEtat.manche, cell = k }) end
	local kp = io.KeyCode.Value - Enum.KeyCode.KeypadOne.Value + 1
	if kp >= 1 and kp <= 9 then RE_Action:FireServer({ manche = heistEtat.manche, cell = kp }) end
end)
RE_Etat.OnClientEvent:Connect(function(data)
	if jeuCourant ~= "heist" or data.type == "fin" then return end
	if data.type == "heist_montre" then
		if not H.info or not H.info.Parent then construireHeist() end
		heistEtat = { manche = data.manche, total = data.total, erreursMax = data.erreursMax, saisieOuverte = false, longueur = data.longueur, pos = 0 }
		H.info.Text = ("Manche %d / %d    ·    Code de %d    ·    Score %s"):format(data.manche, data.total, data.longueur, fmt(data.score))
		H.bas.Text = coeursTexte(data.erreurs, data.erreursMax)
		H.msg.Text = "MÉMORISE LE CODE…"; H.msg.TextColor3 = GRIS
		for i = 1, 9 do caseCouleur(i); H.cases[i].Text = SYMBOLES[i] end
		local id = heistEtat
		task.spawn(function()
			for k, e in ipairs(data.affichage) do
				local t = data.t0 + (k - 1) * data.intervalle
				while workspace:GetServerTimeNow() < t do task.wait() end
				if heistEtat ~= id then return end
				caseCouleur(e.cell, e.leurre and "leurre" or "allume")
				son("rbxasset://sounds/electronicpingshort.wav", 0.25, e.leurre and 0.5 or (0.8 + e.cell * 0.08))
				task.wait(data.intervalle * 0.6)
				caseCouleur(e.cell)
			end
			while workspace:GetServerTimeNow() < data.saisie do task.wait() end
			if heistEtat ~= id then return end
			if data.cache then for i = 1, 9 do if H.cases[i] then H.cases[i].Text = "" end end end
			heistEtat.saisieOuverte = true
			H.msg.Text = "À TOI ! (0 / " .. data.longueur .. ")"; H.msg.TextColor3 = OR
		end)
	elseif data.type == "heist_clic" then
		if not (H.msg and H.msg.Parent) then return end
		caseCouleur(data.cell, data.ok and "bon" or "faux")
		task.delay(0.25, function() caseCouleur(data.cell) end)
		if data.ok and heistEtat then H.msg.Text = ("À TOI ! (%d / %d)"):format(data.pos, data.longueur) end
		son("rbxasset://sounds/electronicpingshort.wav", 0.3, data.ok and 1.3 or 0.5)
	elseif data.type == "resultat" then
		if heistEtat then heistEtat.saisieOuverte = false end
		if not (H.msg and H.msg.Parent) then return end
		for i = 1, 9 do if H.cases[i] then H.cases[i].Text = SYMBOLES[i] end end
		H.msg.Text = data.ok and (data.message .. "  +" .. data.points) or data.message
		H.msg.TextColor3 = data.ok and Color3.fromRGB(90, 230, 140) or Color3.fromRGB(240, 80, 80)
		H.bas.Text = coeursTexte(data.erreurs, heistEtat and heistEtat.erreursMax or 3)
		if data.bonne then
			local t = {} for _, x in ipairs(data.bonne) do t[#t + 1] = SYMBOLES[x] end
			H.msg.Text = data.message .. " — le code était : " .. table.concat(t, " ")
		end
	end
end)

-- ===== HIGH VOLTAGE =====
local HV = {}
local voltEtat = nil
local STYLES = {
	vrai = { texte = "⚡\nGO", fond = Color3.fromRGB(40, 200, 90), coul = Color3.fromRGB(230, 255, 235) },
	rouge = { texte = "⚡\nGO", fond = Color3.fromRGB(210, 40, 50), coul = Color3.fromRGB(255, 220, 220) },
	orange = { texte = "⚡\nGO", fond = Color3.fromRGB(235, 130, 40), coul = Color3.fromRGB(255, 240, 220) },
	stopvert = { texte = "✋\nSTOP", fond = Color3.fromRGB(40, 200, 90), coul = Color3.fromRGB(230, 255, 235) },
	fauxsymbole = { texte = "💥\nGO", fond = Color3.fromRGB(40, 200, 90), coul = Color3.fromRGB(230, 255, 235) },
}
local function construireVoltage()
	vider()
	HV.info = texte(zone, "", { Size = UDim2.new(1, 0, 0, 28), TextColor3 = BLANC, Font = Enum.Font.GothamBold }, 22)
	HV.msg = texte(zone, "", { Size = UDim2.new(1, 0, 0, 34), Position = UDim2.fromOffset(0, 32), Font = Enum.Font.GothamBlack, TextColor3 = OR }, 30)
	HV.signal = make("TextLabel", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 72), Size = UDim2.new(1, 0, 1, -186), BackgroundColor3 = NOIR2, Text = "", Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = BLANC }, zone)
	make("UIAspectRatioConstraint", { AspectRatio = 1 }, HV.signal); make("UICorner", { CornerRadius = UDim.new(0.5, 0) }, HV.signal); make("UIStroke", { Color = Color3.fromRGB(60, 200, 255), Thickness = 4 }, HV.signal)
	make("UITextSizeConstraint", { MaxTextSize = 56 }, HV.signal)
	make("UIPadding", { PaddingTop = UDim.new(0.18, 0), PaddingBottom = UDim.new(0.18, 0) }, HV.signal)
	HV.bouton = make("TextButton", { Text = "⚡ FRAPPE", Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = NOIR, BackgroundColor3 = Color3.fromRGB(60, 200, 255), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -40), Size = UDim2.new(0.4, 0, 0, 56) }, zone)
	coins(HV.bouton, 14); make("UITextSizeConstraint", { MaxTextSize = 30 }, HV.bouton)
	HV.bouton.MouseButton1Click:Connect(function() if voltEtat and voltEtat.tour then RE_Action:FireServer({ tour = voltEtat.tour }) end end)
	HV.bas = texte(zone, "", { Position = UDim2.new(0, 0, 1, -30), Size = UDim2.new(1, 0, 0, 26), TextColor3 = GRIS, Font = Enum.Font.GothamMedium }, 18)
end
UIS.InputBegan:Connect(function(io, gp)
	if jeuCourant ~= "voltage" or not (voltEtat and voltEtat.tour) then return end
	if io.KeyCode == Enum.KeyCode.Space or (io.UserInputType == Enum.UserInputType.Touch and not gp) then RE_Action:FireServer({ tour = voltEtat.tour }) end
end)
RE_Etat.OnClientEvent:Connect(function(data)
	if jeuCourant ~= "voltage" or data.type == "fin" then return end
	if data.type == "volt_attente" then
		if not (HV.info and HV.info.Parent) then construireVoltage() end
		voltEtat = { tour = data.tour, erreursMax = data.erreursMax }
		HV.info.Text = ("Signal %d / %d    ·    Phase %d    ·    Score %s"):format(data.tour, data.total, data.phase, fmt(data.score))
		HV.bas.Text = coeursTexte(data.erreurs, data.erreursMax)
		HV.msg.Text = "ATTENDS LE SIGNAL…"; HV.msg.TextColor3 = GRIS
		HV.signal.BackgroundColor3 = NOIR2; HV.signal.Text = ""
	elseif data.type == "volt_signal" then
		if not (HV.signal and HV.signal.Parent) then return end
		local st = STYLES[data.style] or STYLES.vrai
		HV.signal.BackgroundColor3 = st.fond; HV.signal.Text = st.texte; HV.signal.TextColor3 = st.coul
		HV.msg.Text = ""
		local sc = Instance.new("UIScale"); sc.Scale = 0.7; sc.Parent = HV.signal
		TweenService:Create(sc, TweenInfo.new(0.12, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		task.delay(0.15, function() sc:Destroy() end)
		son("rbxasset://sounds/electronicpingshort.wav", 0.35, data.style == "vrai" and 1.4 or 0.9)
	elseif data.type == "resultat" then
		if not (HV.msg and HV.msg.Parent) then return end
		if voltEtat then voltEtat.tour = nil end
		HV.msg.Text = data.ok and (data.message .. "  +" .. data.points) or data.message
		HV.msg.TextColor3 = data.ok and Color3.fromRGB(90, 230, 140) or Color3.fromRGB(240, 80, 80)
		HV.bas.Text = coeursTexte(data.erreurs, voltEtat and voltEtat.erreursMax or 3)
		HV.signal.BackgroundColor3 = NOIR2; HV.signal.Text = ""
	end
end)

-- ===== NEON BEAT =====
local NB = {}
local beat = nil
local COLS = { Color3.fromRGB(255, 70, 200), Color3.fromRGB(60, 220, 255), Color3.fromRGB(150, 90, 255), Color3.fromRGB(255, 200, 70) }
local FLECHES = { "◀", "▼", "▲", "▶" }
local TOUCHES = { [Enum.KeyCode.D] = 1, [Enum.KeyCode.F] = 2, [Enum.KeyCode.J] = 3, [Enum.KeyCode.K] = 4, [Enum.KeyCode.Left] = 1, [Enum.KeyCode.Down] = 2, [Enum.KeyCode.Up] = 3, [Enum.KeyCode.Right] = 4 }
local function flash(lane, col)
	local r = NB.cibles and NB.cibles[lane]
	if not r then return end
	r.BackgroundColor3 = col or COLS[lane]; r.BackgroundTransparency = 0.1
	task.delay(0.08, function() if r.Parent then r.BackgroundTransparency = 0.7 end end)
end
local function frapper(lane)
	if not beat or not beat.actif then return end
	flash(lane)
	RE_Action:FireServer({ lane = lane })
end
local function construireBeat(data)
	vider()
	NB = {}
	NB.info = texte(zone, "", { Size = UDim2.new(1, 0, 0, 26), TextColor3 = BLANC, Font = Enum.Font.GothamBold }, 20)
	local jauge = make("Frame", { Size = UDim2.new(1, 0, 0, 10), Position = UDim2.fromOffset(0, 30), BackgroundColor3 = Color3.fromRGB(40, 30, 50) }, zone); coins(jauge, 5)
	NB.energie = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(90, 230, 140) }, jauge); coins(NB.energie, 5)
	NB.piste = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 48), Size = UDim2.new(0.62, 0, 1, -56), BackgroundColor3 = Color3.fromRGB(10, 8, 20), ClipsDescendants = true }, zone)
	coins(NB.piste, 10)
	NB.cibles, NB.notes = {}, {}
	for i = 1, 4 do
		local col = make("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.new(0.25, -4, 1, 0), Position = UDim2.new((i - 1) * 0.25, 2, 0, 0), BackgroundColor3 = COLS[i], BackgroundTransparency = 0.93 }, NB.piste)
		col.MouseButton1Down:Connect(function() frapper(i) end)
		local cible = make("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.86, 0), Size = UDim2.new(0.8, 0, 0, 44), BackgroundColor3 = COLS[i], BackgroundTransparency = 0.7, Text = FLECHES[i], Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = Color3.new(1, 1, 1) }, col)
		coins(cible, 10); make("UIStroke", { Color = COLS[i], Thickness = 2 }, cible)
		NB.cibles[i] = cible
	end
	NB.juge = texte(zone, "", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.42, 0), Size = UDim2.new(0.6, 0, 0, 44), Font = Enum.Font.GothamBlack, TextColor3 = OR, ZIndex = 5 }, 40)
	NB.combo = texte(zone, "", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.52, 0), Size = UDim2.new(0.6, 0, 0, 28), Font = Enum.Font.GothamBold, TextColor3 = BLANC, ZIndex = 5 }, 24)
	for i, nt in ipairs(data.notes) do
		local f = make("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0.8 * 0.25, -4, 0, 38), BackgroundColor3 = COLS[nt.lane], Text = FLECHES[nt.lane], Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = Color3.new(1, 1, 1), Visible = false, ZIndex = 3 }, NB.piste)
		coins(f, 8)
		NB.notes[i] = { f = f, t = nt.t, lane = nt.lane }
	end
end
UIS.InputBegan:Connect(function(io, gp)
	if gp or jeuCourant ~= "beat" then return end
	local l = TOUCHES[io.KeyCode]
	if l then frapper(l) end
end)
RE_Etat.OnClientEvent:Connect(function(data)
	if jeuCourant ~= "beat" then return end
	if data.type == "fin" then
		if beat then beat.actif = false end
		if conn then conn:Disconnect(); conn = nil end
		return
	end
	if data.type == "beat_debut" then
		construireBeat(data)
		beat = { actif = true, approche = data.approche, t0 = data.t0, temps = 60 / data.bpm, dernierTemps = -1, fin = data.fin }
		NB.info.Text = "PRÊT ?"
		if conn then conn:Disconnect() end
		conn = RunService.RenderStepped:Connect(function()
			if not (NB.info and NB.info.Parent) then if conn then conn:Disconnect(); conn = nil end return end
			local now = workspace:GetServerTimeNow()
			if now >= data.t0 - 0.05 and NB.info.Text == "PRÊT ?" then NB.info.Text = "" end
			-- rythme : un coup sur chaque temps
			local k = math.floor((now - data.t0) / beat.temps)
			if k >= 0 and k ~= beat.dernierTemps and now < data.fin then
				beat.dernierTemps = k
				son("rbxasset://sounds/electronicpingshort.wav", (k % 4 == 0) and 0.35 or 0.18, (k % 4 == 0) and 0.55 or 0.8)
			end
			for _, n in ipairs(NB.notes) do
				if n.f.Parent then
					local d = (n.t - now) / beat.approche
					if d < 1.05 and d > -0.25 and not n.fait then
						n.f.Visible = true
						n.f.Position = UDim2.new((n.lane - 0.5) * 0.25, 0, 0.86 - d * 0.86, 0)
					else n.f.Visible = false end
				end
			end
		end)
	elseif data.type == "beat_juge" then
		if not (NB.juge and NB.juge.Parent) then return end
		local n = NB.notes and NB.notes[data.index]
		if n then n.fait = true; n.f.Visible = false end
		local couleurs = { PARFAIT = Color3.fromRGB(120, 255, 230), BIEN = Color3.fromRGB(120, 200, 255), OK = Color3.fromRGB(220, 200, 255), ["RATÉ"] = Color3.fromRGB(255, 80, 100) }
		NB.juge.Text = data.jugement; NB.juge.TextColor3 = couleurs[data.jugement] or OR
		NB.combo.Text = (data.combo > 1) and ("COMBO " .. data.combo) or ""
		NB.info.Text = "Score " .. fmt(data.score)
		NB.energie.Size = UDim2.fromScale(data.energie / 100, 1)
		NB.energie.BackgroundColor3 = (data.energie > 40) and Color3.fromRGB(90, 230, 140) or Color3.fromRGB(240, 90, 90)
		if data.jugement ~= "RATÉ" then son("rbxasset://sounds/electronicpingshort.wav", 0.25, 1.2 + (n and n.lane or 1) * 0.15) end
	elseif data.type == "beat_vide" then
		if NB.combo and NB.combo.Parent then NB.combo.Text = "" end
	end
end)

-- ===== NEON DRIFT =====
local DR = {}
local drift = nil
local function xVoie(voie, d)
	-- d = 0 en bas (voiture), 1 en haut (horizon) : les voies se resserrent vers l'horizon
	local ecart = 0.29 - 0.2 * d
	return 0.5 + (voie - 2) * ecart
end
local function changer(dir)
	if not drift or not drift.actif then return end
	local v = math.clamp(drift.voie + dir, 1, 3)
	if v == drift.voie then return end
	drift.voie = v
	RE_Action:FireServer({ voie = v })
	TweenService:Create(DR.voiture, TweenInfo.new(0.12, Enum.EasingStyle.Quad), { Position = UDim2.new(xVoie(v, 0), 0, 0.88, 0), Rotation = dir * 8 }):Play()
	task.delay(0.13, function() if DR.voiture and DR.voiture.Parent then TweenService:Create(DR.voiture, TweenInfo.new(0.1), { Rotation = 0 }):Play() end end)
end
local function construireDrift(data)
	vider()
	DR = {}
	DR.info = texte(zone, "", { Size = UDim2.new(1, 0, 0, 26), TextColor3 = BLANC, Font = Enum.Font.GothamBold }, 20)
	DR.route = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 32), Size = UDim2.new(0.9, 0, 1, -40), BackgroundColor3 = Color3.fromRGB(14, 10, 28), ClipsDescendants = true }, zone)
	coins(DR.route, 10)
	local ciel = make("Frame", { Size = UDim2.new(1, 0, 0.12, 0), BackgroundColor3 = Color3.fromRGB(60, 20, 90), BorderSizePixel = 0 }, DR.route)
	make("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255, 80, 160), Color3.fromRGB(40, 20, 80)), Rotation = 90 }, ciel)
	-- bords de route et tirets
	DR.tirets = {}
	for k = 1, 10 do
		for _, l in ipairs({ 1.5, 2.5 }) do
			local t = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(120, 220, 255), BorderSizePixel = 0, Size = UDim2.fromOffset(4, 18) }, DR.route)
			DR.tirets[#DR.tirets + 1] = { f = t, k = k, l = l }
		end
	end
	for _, l in ipairs({ 0.5, 3.5 }) do
		for k = 0, 20 do
			local d = k / 20
			make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(xVoie(l, d), 0, 0.88 - d * 0.76, 0), Size = UDim2.fromOffset(5, 10), BackgroundColor3 = Color3.fromRGB(255, 70, 200), BorderSizePixel = 0 }, DR.route)
		end
	end
	DR.voiture = make("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(xVoie(2, 0), 0, 0.88, 0), Size = UDim2.new(0.12, 0, 0.1, 0), BackgroundColor3 = Color3.fromRGB(40, 220, 255), Text = "▲", Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = Color3.fromRGB(10, 10, 30), ZIndex = 4 }, DR.route)
	coins(DR.voiture, 8); make("UIStroke", { Color = Color3.fromRGB(255, 255, 255), Thickness = 2 }, DR.voiture)
	DR.msg = texte(zone, "", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.36, 0), Size = UDim2.new(0.7, 0, 0, 44), Font = Enum.Font.GothamBlack, TextColor3 = OR, ZIndex = 6 }, 40)
	DR.flash = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(255, 40, 60), BackgroundTransparency = 1, ZIndex = 7 }, DR.route)
	-- commandes tactiles
	for _, cote in ipairs({ { -1, 0 }, { 1, 0.5 } }) do
		local bt = make("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(0.5, 1), Position = UDim2.fromScale(cote[2], 0), ZIndex = 8 }, DR.route)
		bt.MouseButton1Down:Connect(function() changer(cote[1]) end)
	end
	DR.rangs = {}
	for i, r in ipairs(data.rangs) do
		local objets = {}
		for l = 1, 3 do
			if r.b[l] then
				local o = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(255, 50, 90), Visible = false, ZIndex = 3 }, DR.route)
				coins(o, 4); make("UIStroke", { Color = Color3.fromRGB(255, 200, 220), Thickness = 2 }, o)
				objets[#objets + 1] = { f = o, l = l, taille = 0.2 }
			elseif r.boost == l then
				local o = make("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Text = "◆", Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = Color3.fromRGB(60, 240, 255), Visible = false, ZIndex = 3 }, DR.route)
				objets[#objets + 1] = { f = o, l = l, taille = 0.1 }
			end
		end
		DR.rangs[i] = { t = r.t, objets = objets }
	end
end
UIS.InputBegan:Connect(function(io, gp)
	if gp or jeuCourant ~= "drift" then return end
	local k = io.KeyCode
	if k == Enum.KeyCode.Left or k == Enum.KeyCode.A or k == Enum.KeyCode.Q then changer(-1)
	elseif k == Enum.KeyCode.Right or k == Enum.KeyCode.D then changer(1) end
end)
local function boucliers(n) local t = "" for k = 1, 3 do t = t .. ((k <= (n or 0)) and "♥ " or "♡ ") end return t end
RE_Etat.OnClientEvent:Connect(function(data)
	if jeuCourant ~= "drift" then return end
	if data.type == "fin" then
		if drift then drift.actif = false end
		if conn then conn:Disconnect(); conn = nil end
		return
	end
	if data.type == "drift_debut" then
		construireDrift(data)
		drift = { actif = true, voie = 2, approche = data.approche, t0 = data.rangs[1] and data.rangs[1].t or 0, boucliers = data.boucliers }
		DR.info.Text = boucliers(data.boucliers) .. "    Score 0"
		DR.msg.Text = "3"
		if conn then conn:Disconnect() end
		conn = RunService.RenderStepped:Connect(function()
			if not (DR.route and DR.route.Parent) then if conn then conn:Disconnect(); conn = nil end return end
			local now = workspace:GetServerTimeNow()
			local reste = drift.t0 - drift.approche - now
			if reste > 0 then DR.msg.Text = tostring(math.ceil(reste))
			elseif DR.msg.Text == "1" or DR.msg.Text == "2" or DR.msg.Text == "3" then
				DR.msg.Text = "GO !"
				task.delay(0.6, function() if DR.msg and DR.msg.Parent and DR.msg.Text == "GO !" then DR.msg.Text = "" end end)
			end
			-- tirets qui defilent (plus vite au fil de la course)
			local vitesse = 2.2 + math.max(0, now - drift.t0) * 0.04
			local phase = (now * vitesse) % 1
			for _, td in ipairs(DR.tirets) do
				local d = ((td.k - 1) / 10 + (1 - phase) / 10) % 1
				td.f.Position = UDim2.new(xVoie(td.l, d), 0, 0.88 - d * 0.76, 0)
				td.f.Size = UDim2.fromOffset(math.max(2, 5 * (1 - d)), math.max(4, 22 * (1 - d)))
			end
			-- barrieres et boosts : grossissent en approchant
			for _, r in ipairs(DR.rangs) do
				local d = (r.t - now) / drift.approche
				for _, o in ipairs(r.objets) do
					if d <= 1 and d >= -0.15 and not r.passe then
						o.f.Visible = true
						local dd = math.max(d, 0)
						local sc = 1 - 0.75 * dd
						o.f.Position = UDim2.new(xVoie(o.l, dd), 0, 0.88 - dd * 0.76, 0)
						o.f.Size = UDim2.new(o.taille * 1.1 * sc, 0, 0.06 * sc, 0)
					else
						o.f.Visible = false
					end
				end
			end
		end)
	elseif data.type == "drift_ok" then
		local r = DR.rangs and DR.rangs[data.index]
		if r then r.passe = true end
		if not (DR.info and DR.info.Parent) then return end
		DR.info.Text = boucliers(drift and drift.boucliers or 0) .. "    Score " .. fmt(data.score)
		if data.boost then
			DR.msg.Text = "BOOST +" .. data.points; DR.msg.TextColor3 = Color3.fromRGB(60, 240, 255)
			task.delay(0.5, function() if DR.msg and DR.msg.Parent and DR.msg.Text:find("BOOST") then DR.msg.Text = ""; DR.msg.TextColor3 = OR end end)
			son("rbxasset://sounds/electronicpingshort.wav", 0.3, 1.6)
		end
	elseif data.type == "drift_choc" then
		local r = DR.rangs and DR.rangs[data.index]
		if r then r.passe = true end
		if drift then drift.boucliers = data.boucliers end
		if not (DR.info and DR.info.Parent) then return end
		DR.info.Text = boucliers(data.boucliers) .. "    Score " .. fmt(data.score)
		DR.msg.Text = "CHOC !"; DR.msg.TextColor3 = Color3.fromRGB(255, 80, 100)
		DR.flash.BackgroundTransparency = 0.45
		TweenService:Create(DR.flash, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
		task.delay(0.45, function() if DR.msg and DR.msg.Parent and DR.msg.Text == "CHOC !" then DR.msg.Text = ""; DR.msg.TextColor3 = OR end end)
		son("rbxasset://sounds/electronicpingshort.wav", 0.45, 0.4)
	end
end)

-- ===== CYBER MOTO =====
local MO = {}
local moto = nil
local CYAN_M, VIOLET_M = Color3.fromRGB(80, 230, 255), Color3.fromRGB(170, 90, 255)
local function xM(voie, d) local ecart = 0.17 - 0.12 * d; return 0.5 + (voie - 3) * ecart end
local function yM(d) return 0.86 - d * 0.72 end
local function gesteMoto(nom)
	if not moto or not moto.actif then return end
	local now = os.clock()
	if now - (moto.dernierGeste or 0) < 0.35 then return end
	moto.dernierGeste = now
	RE_Action:FireServer({ geste = nom })
	if MO.moto and MO.moto.Parent then
		if nom == "saut" then
			TweenService:Create(MO.moto, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.new(xM(moto.voie, 0), 0, yM(0) - 0.12, 0) }):Play()
			task.delay(0.28, function() if MO.moto.Parent then TweenService:Create(MO.moto, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = UDim2.new(xM(moto.voie, 0), 0, yM(0), 0) }):Play() end end)
		else
			MO.moto.Size = UDim2.new(0.1, 0, 0.05, 0)
			task.delay(0.5, function() if MO.moto.Parent then MO.moto.Size = UDim2.new(0.1, 0, 0.1, 0) end end)
		end
	end
end
local function voieMoto(dir)
	if not moto or not moto.actif then return end
	local v = math.clamp(moto.voie + dir, 1, 5)
	if v == moto.voie then return end
	moto.voie = v
	RE_Action:FireServer({ voie = v })
	if MO.moto and MO.moto.Parent then TweenService:Create(MO.moto, TweenInfo.new(0.1), { Position = UDim2.new(xM(v, 0), 0, MO.moto.Position.Y.Scale, 0) }):Play() end
end
local function construireMoto(data)
	vider()
	MO = { obs = {}, anneaux = {} }
	MO.info = texte(zone, "", { Size = UDim2.new(1, 0, 0, 26), TextColor3 = BLANC, Font = Enum.Font.GothamBold }, 20)
	MO.tunnel = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 32), Size = UDim2.new(0.9, 0, 1, -40), BackgroundColor3 = Color3.fromRGB(8, 6, 22), ClipsDescendants = true }, zone)
	coins(MO.tunnel, 10)
	for k = 1, 8 do
		local r = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, Position = UDim2.fromScale(0.5, 0.5) }, MO.tunnel)
		make("UIStroke", { Color = (k % 2 == 0) and CYAN_M or VIOLET_M, Thickness = 2, Transparency = 0.3 }, r)
		MO.anneaux[k] = r
	end
	for l = 0.5, 5.5, 1 do
		for k = 0, 16 do local d = k / 16; make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(xM(l, d), 0, yM(d), 0), Size = UDim2.fromOffset(3, 7), BackgroundColor3 = (l == 0.5 or l == 5.5) and VIOLET_M or Color3.fromRGB(60, 80, 140), BorderSizePixel = 0 }, MO.tunnel) end
	end
	MO.moto = make("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(xM(3, 0), 0, yM(0), 0), Size = UDim2.new(0.1, 0, 0.1, 0), BackgroundColor3 = CYAN_M, Text = "🏍", TextScaled = true, Font = Enum.Font.GothamBlack, ZIndex = 5 }, MO.tunnel)
	coins(MO.moto, 8); make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }, MO.moto)
	MO.msg = texte(zone, "", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.34, 0), Size = UDim2.new(0.7, 0, 0, 44), Font = Enum.Font.GothamBlack, TextColor3 = OR, ZIndex = 7 }, 38)
	MO.flash = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(255, 40, 60), BackgroundTransparency = 1, ZIndex = 8 }, MO.tunnel)
	-- commandes tactiles : gauche / droite sur la route, boutons saut et baisse
	for _, cote in ipairs({ { -1, 0 }, { 1, 0.5 } }) do
		local bt = make("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(0.5, 0.8), Position = UDim2.fromScale(cote[2], 0), ZIndex = 9 }, MO.tunnel)
		bt.MouseButton1Down:Connect(function() voieMoto(cote[1]) end)
	end
	for k, g in ipairs({ { "saut", "▲ SAUTER" }, { "baisse", "▼ BAISSE" } }) do
		local bt = make("TextButton", { Text = g[2], Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = NOIR, BackgroundColor3 = (k == 1) and Color3.fromRGB(255, 90, 90) or Color3.fromRGB(255, 170, 60), AnchorPoint = Vector2.new(k == 1 and 0 or 1, 1), Position = UDim2.new(k == 1 and 0.02 or 0.98, 0, 0.98, 0), Size = UDim2.new(0.22, 0, 0.1, 0), ZIndex = 9 }, MO.tunnel)
		coins(bt, 8); make("UITextSizeConstraint", { MaxTextSize = 20 }, bt)
		bt.MouseButton1Down:Connect(function() gesteMoto(g[1]) end)
	end
	for i, o in ipairs(data.obstacles) do
		local objets = {}
		if o.g > 0 then
			for v = 1, 5 do
				if v < o.g or v > o.d then
					local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), BackgroundColor3 = VIOLET_M, Visible = false, ZIndex = 3 }, MO.tunnel)
					coins(f, 3); make("UIStroke", { Color = Color3.fromRGB(230, 200, 255), Thickness = 2 }, f)
					objets[#objets + 1] = { f = f, v = v, mur = true }
				end
			end
		end
		if o.laser then
			local col = (o.laser == "sol") and Color3.fromRGB(255, 60, 80) or Color3.fromRGB(255, 160, 40)
			local f = make("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = col, Text = (o.laser == "sol") and "▲" or "▼", TextScaled = true, Font = Enum.Font.GothamBlack, TextColor3 = Color3.new(1, 1, 1), Visible = false, ZIndex = 4 }, MO.tunnel)
			objets[#objets + 1] = { f = f, laser = o.laser }
		end
		MO.obs[i] = { t = o.t, objets = objets }
	end
end
local function viesTexte(n) local t = "" for k = 1, 3 do t = t .. ((k <= (n or 0)) and "♥ " or "♡ ") end return t end
UIS.InputBegan:Connect(function(io, gp)
	if gp or jeuCourant ~= "moto" then return end
	local k = io.KeyCode
	if k == Enum.KeyCode.Left or k == Enum.KeyCode.A or k == Enum.KeyCode.Q then voieMoto(-1)
	elseif k == Enum.KeyCode.Right or k == Enum.KeyCode.D then voieMoto(1)
	elseif k == Enum.KeyCode.Space or k == Enum.KeyCode.Z or k == Enum.KeyCode.W or k == Enum.KeyCode.Up then gesteMoto("saut")
	elseif k == Enum.KeyCode.S or k == Enum.KeyCode.Down then gesteMoto("baisse") end
end)
RE_Etat.OnClientEvent:Connect(function(data)
	if jeuCourant ~= "moto" then return end
	if data.type == "fin" then
		if moto then moto.actif = false end
		if conn then conn:Disconnect(); conn = nil end
		return
	end
	if data.type == "moto_debut" then
		construireMoto(data)
		moto = { actif = true, voie = 3, approche = data.approche, t0 = data.obstacles[1] and data.obstacles[1].t or 0, vies = data.vies }
		MO.info.Text = viesTexte(data.vies) .. "    Score 0"
		if conn then conn:Disconnect() end
		conn = RunService.RenderStepped:Connect(function()
			if not (MO.tunnel and MO.tunnel.Parent) then if conn then conn:Disconnect(); conn = nil end return end
			local now = workspace:GetServerTimeNow()
			local reste = moto.t0 - moto.approche - now
			if reste > 0 then MO.msg.Text = tostring(math.ceil(reste)) elseif MO.msg.Text == "1" or MO.msg.Text == "2" or MO.msg.Text == "3" then MO.msg.Text = "GO !"; task.delay(0.6, function() if MO.msg and MO.msg.Parent and MO.msg.Text == "GO !" then MO.msg.Text = "" end end) end
			local vitesse = 1.6 + math.max(0, now - moto.t0) * 0.035
			for k, r in ipairs(MO.anneaux) do
				local d = ((k - 1) / 8 + (1 - (now * vitesse) % 1) / 8) % 1
				local taille = 1 - 0.85 * d
				r.Size = UDim2.fromScale(taille, taille * 0.9)
				r.Position = UDim2.fromScale(0.5, 0.86 - d * 0.72 - taille * 0.3)
			end
			for _, o in ipairs(MO.obs) do
				local d = (o.t - now) / moto.approche
				for _, e in ipairs(o.objets) do
					if d <= 1 and d >= -0.12 and not o.passe then
						local dd = math.max(d, 0)
						local sc = 1 - 0.75 * dd
						e.f.Visible = true
						if e.mur then
							e.f.Position = UDim2.new(xM(e.v, dd), 0, yM(dd), 0)
							e.f.Size = UDim2.new(0.16 * sc, 0, 0.2 * sc, 0)
						else
							e.f.Size = UDim2.new(0.8 * sc, 0, 0.025 * sc + 0.01, 0)
							e.f.Position = UDim2.new(0.5, 0, yM(dd) - ((e.laser == "haut") and 0.14 * sc or 0), 0)
						end
					else e.f.Visible = false end
				end
			end
		end)
	elseif data.type == "moto_ok" then
		local o = MO.obs and MO.obs[data.index]
		if o then o.passe = true end
		if not (MO.info and MO.info.Parent) then return end
		MO.info.Text = viesTexte(moto and moto.vies or 0) .. "    Score " .. fmt(data.score) .. ((data.style >= 5) and ("    STYLE x" .. data.style) or "")
	elseif data.type == "moto_choc" then
		local o = MO.obs and MO.obs[data.index]
		if o then o.passe = true end
		if moto then moto.vies = data.vies end
		if not (MO.info and MO.info.Parent) then return end
		MO.info.Text = viesTexte(data.vies) .. "    Score " .. fmt(data.score)
		MO.msg.Text = data.raison .. " !"; MO.msg.TextColor3 = Color3.fromRGB(255, 80, 100)
		MO.flash.BackgroundTransparency = 0.45
		TweenService:Create(MO.flash, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
		task.delay(0.6, function() if MO.msg and MO.msg.Parent and MO.msg.Text:find("!") then MO.msg.Text = ""; MO.msg.TextColor3 = OR end end)
		son("rbxasset://sounds/electronicpingshort.wav", 0.45, 0.4)
	end
end)

-- ===== HACK THE GRID =====
local HK = {}
local hack = nil
local VERT_H, CYAN_H = Color3.fromRGB(60, 255, 140), Color3.fromRGB(80, 230, 255)
local function dessinerTuile(k)
	local t = HK.tuiles and HK.tuiles[k]
	if not t then return end
	local m = HK.masques[k]
	local alim = HK.alim[k]
	local col = alim and CYAN_H or Color3.fromRGB(70, 90, 80)
	for bit, bras in pairs(t.bras) do
		bras.Visible = bit32.band(m, bit) ~= 0
		bras.BackgroundColor3 = col
	end
	t.centre.BackgroundColor3 = col
	t.b.BackgroundColor3 = HK.virus[k] and Color3.fromRGB(90, 20, 30) or (alim and Color3.fromRGB(16, 50, 46) or Color3.fromRGB(14, 22, 20))
end
local function construireHack(data)
	vider()
	HK = { tuiles = {}, masques = {}, alim = {}, virus = {} }
	for i, m in ipairs(data.masques) do HK.masques[i] = m end
	for _, v in ipairs(data.virus) do HK.virus[v] = true end
	for _, a in ipairs(data.alimentees) do HK.alim[a] = true end
	HK.info = texte(zone, "", { Size = UDim2.new(1, 0, 0, 24), TextColor3 = BLANC, Font = Enum.Font.GothamBold }, 20)
	local barre = make("Frame", { Size = UDim2.new(1, 0, 0, 8), Position = UDim2.fromOffset(0, 28), BackgroundColor3 = Color3.fromRGB(30, 40, 36) }, zone); coins(barre, 4)
	HK.chrono = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = VERT_H }, barre); coins(HK.chrono, 4)
	HK.msg = texte(zone, "", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.42, 0), Size = UDim2.new(0.8, 0, 0, 44), Font = Enum.Font.GothamBlack, TextColor3 = VERT_H, ZIndex = 10 }, 38)
	local n = data.n
	local cadre = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 42), Size = UDim2.new(1, -120, 1, -48), BackgroundTransparency = 1 }, zone)
	local grille = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(6, 12, 10) }, cadre)
	make("UIAspectRatioConstraint", { AspectRatio = 1 }, grille)
	coins(grille, 8); make("UIStroke", { Color = VERT_H, Thickness = 2 }, grille)
	local pas = 1 / n
	for r = 1, n do
		for col = 1, n do
			local k = (r - 1) * n + col
			local b = make("TextButton", { Text = "", AutoButtonColor = false, Position = UDim2.fromScale((col - 1) * pas, (r - 1) * pas), Size = UDim2.new(pas, -3, pas, -3), BackgroundColor3 = Color3.fromRGB(14, 22, 20) }, grille)
			coins(b, 4)
			local centre = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.22, 0.22), BorderSizePixel = 0 }, b)
			local bras = {
				[1] = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromScale(0.16, 0.5), BorderSizePixel = 0 }, b),
				[2] = make("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromScale(0.5, 0.16), BorderSizePixel = 0 }, b),
				[4] = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromScale(0.16, 0.5), BorderSizePixel = 0 }, b),
				[8] = make("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromScale(0.5, 0.16), BorderSizePixel = 0 }, b),
			}
			if HK.virus[k] then make("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(0.5, 0.5), Position = UDim2.fromScale(0.5, 0), Text = "☣", TextScaled = true, TextColor3 = Color3.fromRGB(255, 80, 90), ZIndex = 3 }, b) end
			HK.tuiles[k] = { b = b, centre = centre, bras = bras }
			b.MouseButton1Click:Connect(function()
				if hack and hack.actif then RE_Action:FireServer({ tuile = k }); son("rbxasset://sounds/clickfast.wav", 0.3, 1.2) end
			end)
			dessinerTuile(k)
		end
	end
	-- source et cible
	make("TextLabel", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0, -4, (data.source - 0.5) * pas, 0), Size = UDim2.new(0, 56, pas, 0), BackgroundTransparency = 1, Text = "⚡▶", TextScaled = true, TextColor3 = CYAN_H, Font = Enum.Font.GothamBlack }, grille)
	make("TextLabel", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(1, 4, (data.cible - 0.5) * pas, 0), Size = UDim2.new(0, 56, pas, 0), BackgroundTransparency = 1, Text = "▶◎", TextScaled = true, TextColor3 = VERT_H, Font = Enum.Font.GothamBlack }, grille)
end
RE_Etat.OnClientEvent:Connect(function(data)
	if jeuCourant ~= "hack" then return end
	if data.type == "fin" then
		if hack then hack.actif = false end
		if conn then conn:Disconnect(); conn = nil end
		return
	end
	if data.type == "hack_grille" then
		construireHack(data)
		hack = { actif = true, fin = data.fin, total = data.total, numero = data.numero, duree = data.fin - workspace:GetServerTimeNow() }
		HK.info.Text = ("Grille %d / %d    ·    Score %s"):format(data.numero, data.total, fmt(data.score))
		HK.msg.Text = ""
		if conn then conn:Disconnect() end
		conn = RunService.RenderStepped:Connect(function()
			if not (HK.chrono and HK.chrono.Parent) then if conn then conn:Disconnect(); conn = nil end return end
			local reste = math.max(0, hack.fin - workspace:GetServerTimeNow())
			HK.chrono.Size = UDim2.fromScale(math.clamp(reste / hack.duree, 0, 1), 1)
			HK.chrono.BackgroundColor3 = (reste > 10) and VERT_H or Color3.fromRGB(255, 80, 90)
		end)
	elseif data.type == "hack_maj" then
		if not (HK.tuiles and HK.tuiles[data.tuile]) then return end
		HK.masques[data.tuile] = data.masque
		HK.alim = {}
		for _, a in ipairs(data.alimentees) do HK.alim[a] = true end
		for k in pairs(HK.tuiles) do dessinerTuile(k) end
		if hack then hack.fin = data.fin end
		if data.alerte and HK.msg.Parent then
			HK.msg.Text = "☣ VIRUS DÉTECTÉ : -6 s"; HK.msg.TextColor3 = Color3.fromRGB(255, 80, 90)
			son("rbxasset://sounds/electronicpingshort.wav", 0.45, 0.45)
			task.delay(1, function() if HK.msg and HK.msg.Parent and HK.msg.Text:find("VIRUS") then HK.msg.Text = "" end end)
		end
	elseif data.type == "hack_reussi" then
		if hack then hack.actif = false end
		if HK.msg and HK.msg.Parent then
			HK.msg.Text = ("ACCÈS AUTORISÉ  +%d"):format(data.points); HK.msg.TextColor3 = VERT_H
			HK.info.Text = ("Grille %d / %d    ·    Score %s"):format(data.numero, hack and hack.total or 3, fmt(data.score))
		end
		son("rbxasset://sounds/electronicpingshort.wav", 0.4, 1.5)
	elseif data.type == "hack_echec" then
		if HK.msg and HK.msg.Parent then HK.msg.Text = "TEMPS ÉCOULÉ"; HK.msg.TextColor3 = Color3.fromRGB(255, 80, 90) end
	end
end)

-- ===== NEON HOCKEY =====
local HO = {}
local hockey = nil
local function construireHockey()
	vider()
	HO = {}
	HO.info = texte(zone, "", { Size = UDim2.new(1, 0, 0, 30), TextColor3 = BLANC, Font = Enum.Font.GothamBlack }, 24)
	HO.msg = texte(zone, "", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.42, 0), Size = UDim2.new(0.7, 0, 0, 44), Font = Enum.Font.GothamBlack, TextColor3 = OR, ZIndex = 10 }, 40)
	local cadre = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 36), Size = UDim2.new(1, 0, 1, -40), BackgroundTransparency = 1 }, zone)
	HO.table = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(10, 24, 50), Active = true }, cadre)
	make("UIAspectRatioConstraint", { AspectRatio = 2 / 3.2 }, HO.table)
	coins(HO.table, 14); make("UIStroke", { Color = Color3.fromRGB(80, 200, 255), Thickness = 3 }, HO.table)
	make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = Color3.fromRGB(255, 70, 200), BorderSizePixel = 0 }, HO.table)
	local rond = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.36, 0.225), BackgroundTransparency = 1 }, HO.table)
	coins(rond, 200); make("UIStroke", { Color = Color3.fromRGB(255, 70, 200), Thickness = 2 }, rond)
	for _, y in ipairs({ 0, 1 }) do make("Frame", { AnchorPoint = Vector2.new(0.5, y), Position = UDim2.fromScale(0.5, y), Size = UDim2.new(0.36, 0, 0, 6), BackgroundColor3 = Color3.fromRGB(255, 220, 90), BorderSizePixel = 0 }, HO.table) end
	local function disque(col, taille, z) local d = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromScale(taille, taille * 2 / 3.2), BackgroundColor3 = col, ZIndex = z }, HO.table); coins(d, 200); make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }, d); return d end
	HO.moi = disque(Color3.fromRGB(80, 220, 255), 0.1, 4)
	HO.lui = disque(Color3.fromRGB(255, 70, 200), 0.1, 4)
	HO.palet = disque(Color3.fromRGB(255, 230, 120), 0.07, 5)
end
-- coordonnees serveur -> ecran (le camp du joueur est toujours en bas)
local function versEcran(x, y)
	if hockey and hockey.camp == 2 then x, y = -x, -y end
	return UDim2.fromScale((x + 1) / 2, (1.6 - y) / 3.2)
end
UIS.InputChanged:Connect(function(io)
	if jeuCourant ~= "hockey" or not hockey or not hockey.actif or not (HO.table and HO.table.Parent) then return end
	if io.UserInputType ~= Enum.UserInputType.MouseMovement and io.UserInputType ~= Enum.UserInputType.Touch then return end
	local p, t = HO.table.AbsolutePosition, HO.table.AbsoluteSize
	local pos = io.Position
	local rx, ry = (pos.X - p.X) / t.X, (pos.Y - p.Y) / t.Y
	local x, y = rx * 2 - 1, 1.6 - ry * 3.2
	local now = os.clock()
	if now - (hockey.dernierEnvoi or 0) > 0.045 then
		hockey.dernierEnvoi = now
		RE_Action:FireServer({ x = x, y = math.min(y, 0) })
	end
end)
RE_Etat.OnClientEvent:Connect(function(data)
	if jeuCourant ~= "hockey" then return end
	if data.type == "fin" then if hockey then hockey.actif = false end return end
	if data.type == "hockey_attente" then
		vider()
		texte(zone, "EN ATTENTE D'UN ADVERSAIRE…", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.3, 0), Size = UDim2.new(0.9, 0, 0, 40), Font = Enum.Font.GothamBlack, TextColor3 = Color3.fromRGB(80, 200, 255) }, 32)
		texte(zone, ("Un autre joueur doit choisir DUEL à cette table (encore %d s)."):format(data.delai), { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.45, 0), Size = UDim2.new(0.9, 0, 0, 26), Font = Enum.Font.GothamMedium, TextColor3 = GRIS }, 18)
	elseif data.type == "hockey_personne" then
		-- l'ecran de fin suit (abandon sans recompense)
	elseif data.type == "hockey_debut" then
		construireHockey()
		hockey = { actif = true, camp = data.camp, adversaire = data.adversaire }
		HO.info.Text = "Toi 0 – 0 " .. data.adversaire
		HO.msg.Text = "Contre " .. data.adversaire
		task.delay(1.2, function() if HO.msg and HO.msg.Parent then HO.msg.Text = "" end end)
	elseif data.type == "hockey_etat" then
		if not (HO.table and HO.table.Parent and hockey) then return end
		local monCamp = hockey.camp
		local mx, my = (monCamp == 1) and data.a1 or data.a2, (monCamp == 1) and data.b1 or data.b2
		local lx, ly = (monCamp == 1) and data.a2 or data.a1, (monCamp == 1) and data.b2 or data.b1
		HO.moi.Position = versEcran(mx, my)
		HO.lui.Position = versEcran(lx, ly)
		HO.palet.Position = versEcran(data.bx, data.by)
		local moi, lui = (monCamp == 1) and data.s1 or data.s2, (monCamp == 1) and data.s2 or data.s1
		HO.info.Text = ("Toi %d – %d %s"):format(moi, lui, hockey.adversaire or "")
		if data.but then
			local pourMoi = (data.but == monCamp)
			HO.msg.Text = pourMoi and "BUT !" or "BUT ENCAISSÉ"
			HO.msg.TextColor3 = pourMoi and Color3.fromRGB(90, 230, 140) or Color3.fromRGB(255, 80, 100)
			son("rbxasset://sounds/electronicpingshort.wav", 0.45, pourMoi and 1.4 or 0.5)
			task.delay(1, function() if HO.msg and HO.msg.Parent then HO.msg.Text = "" end end)
		end
	end
end)

-- ===== CREDIT RUSH =====
-- Les objets arrivent du serveur juste avant leur apparition ; chaque geste est envoye au serveur qui decide.
local Debris = game:GetService("Debris")
local CRU = {}
local rush = nil
local appui = nil
local OR_RUSH = Color3.fromRGB(255, 200, 60)
local COUL_OBJ = { piece = Color3.fromRGB(255, 205, 70), liasse = Color3.fromRGB(90, 210, 120), lingot = Color3.fromRGB(255, 160, 40), diamant = Color3.fromRGB(110, 220, 255), piege = Color3.fromRGB(230, 40, 60) }
local FLECHE = { haut = "⬆", bas = "⬇", gauche = "⬅", droite = "➡" }
local POINTS_RUSH = { piece = 1, liasse = 1.2, lingot = 1.4, diamant = 1.6 }

local function centreCase(case)
	local c, r = (case - 1) % rush.cols, (case - 1) // rush.cols
	return UDim2.fromScale((c + 0.5) / rush.cols, (r + 0.5) / rush.rangs)
end
local function flotter(pos, txt, col, taille)
	if not (CRU.plateau and CRU.plateau.Parent) then return end
	local l = texte(CRU.plateau, txt, { AnchorPoint = Vector2.new(0.5, 0.5), Position = pos, Size = UDim2.fromOffset(170, 40), TextColor3 = col, Font = Enum.Font.GothamBlack, ZIndex = 30, TextStrokeTransparency = 0.4 }, taille or 30)
	TweenService:Create(l, TweenInfo.new(0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = pos - UDim2.fromOffset(0, 60), TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	Debris:AddItem(l, 0.8)
end
local BASE_ZONE = zone.Position
local function secouer()
	local base = BASE_ZONE
	task.spawn(function()
		for k = 1, 6 do
			zone.Position = base + UDim2.fromOffset(((k % 2 == 0) and 1 or -1) * (8 - k), 0)
			task.wait(0.03)
		end
		zone.Position = base
	end)
end
local function majScore(score)
	if not (CRU.score and CRU.score.Parent) then return end
	rush.score = score
	CRU.score.Text = "Score " .. fmt(score)
	local f = math.clamp(score / math.max(1, rush.objectif), 0, 1)
	TweenService:Create(CRU.rempli, TweenInfo.new(0.15), { Size = UDim2.fromScale(f, 1) }):Play()
	CRU.rempli.BackgroundColor3 = (f >= 1) and Color3.fromRGB(90, 230, 140) or OR_RUSH
	CRU.objTxt.Text = (f >= 1) and "OBJECTIF ATTEINT ! Continue pour la récompense" or ("Objectif : %s points"):format(fmt(rush.objectif))
	CRU.objTxt.TextColor3 = (f >= 1) and Color3.fromRGB(90, 230, 140) or GRIS
end
local function majCombo(mult, serie)
	if not (CRU.combo and CRU.combo.Parent) then return end
	CRU.combo.Text = ("COMBO ×%d"):format(mult) .. ((serie and serie > 0) and ("  (%d)"):format(serie) or "")
	CRU.combo.TextColor3 = ({ CYA, Color3.fromRGB(90, 230, 140), OR_RUSH, MAG })[math.clamp(mult, 1, 4)]
end

local function construireRush(data)
	vider()
	CRU = {}
	CRU.score = texte(zone, "Score 0", { Size = UDim2.new(0.34, 0, 0, 30), TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamBlack, TextColor3 = OR_RUSH }, 26)
	CRU.temps = texte(zone, "", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0.25, 0, 0, 30), Font = Enum.Font.GothamBlack }, 28)
	CRU.combo = texte(zone, "COMBO ×1", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0.34, 0, 0, 30), TextXAlignment = Enum.TextXAlignment.Right, Font = Enum.Font.GothamBlack, TextColor3 = CYA }, 26)
	local barre = make("Frame", { Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 0, 10), BackgroundColor3 = NOIR2 }, zone)
	coins(barre, 5)
	CRU.rempli = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = OR_RUSH }, barre)
	coins(CRU.rempli, 5)
	CRU.objTxt = texte(zone, "", { Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, 0, 0, 18), TextColor3 = GRIS, Font = Enum.Font.GothamMedium }, 14)
	CRU.plateau = make("Frame", { Position = UDim2.fromOffset(0, 68), Size = UDim2.new(1, 0, 1, -68), BackgroundColor3 = Color3.fromRGB(16, 12, 26) }, zone)
	coins(CRU.plateau, 12)
	CRU.cadre = make("UIStroke", { Color = OR_RUSH, Thickness = 2, Transparency = 0.4 }, CRU.plateau)
	for case = 1, data.cols * data.rangs do
		local c, r = (case - 1) % data.cols, (case - 1) // data.cols
		local f = make("Frame", { Position = UDim2.new(c / data.cols, 5, r / data.rangs, 5), Size = UDim2.new(1 / data.cols, -10, 1 / data.rangs, -10), BackgroundColor3 = Color3.fromRGB(26, 20, 40), BackgroundTransparency = 0.2 }, CRU.plateau)
		coins(f, 10)
	end
	CRU.msg = texte(CRU.plateau, "", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0.8, 0, 0, 90), Font = Enum.Font.GothamBlack, TextColor3 = OR_RUSH, ZIndex = 40, TextStrokeTransparency = 0.3 }, 80)
	majScore(0); majCombo(1, 0)
end

local function retirer(w, mode)
	if w.fini then return end
	w.fini = true
	local b = w.b
	b.Name = "Retire"
	if mode == "ok" then
		w.st.Color = Color3.new(1, 1, 1)
		TweenService:Create(w.sc, TweenInfo.new(0.2), { Scale = 1.25 }):Play()
	else
		b.BackgroundColor3 = Color3.fromRGB(60, 20, 30)
		TweenService:Create(w.sc, TweenInfo.new(0.25), { Scale = 0.6 }):Play()
	end
	for _, d in ipairs(b:GetDescendants()) do
		if d:IsA("TextLabel") then TweenService:Create(d, TweenInfo.new(0.22), { TextTransparency = 1 }):Play()
		elseif d:IsA("Frame") then TweenService:Create(d, TweenInfo.new(0.22), { BackgroundTransparency = 1 }):Play() end
	end
	TweenService:Create(b, TweenInfo.new(0.22), { BackgroundTransparency = 1 }):Play()
	TweenService:Create(w.st, TweenInfo.new(0.22), { Transparency = 1 }):Play()
	Debris:AddItem(b, 0.3)
	task.delay(0.3, function() if rush and rush.actifs[w.o.id] == w then rush.actifs[w.o.id] = nil end end)
end

local function creerObjet(o)
	local c, r = (o.case - 1) % rush.cols, (o.case - 1) // rush.cols
	local b = make("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(34, 26, 50), Position = UDim2.new(c / rush.cols, 5, r / rush.rangs, 5), Size = UDim2.new(1 / rush.cols, -10, 1 / rush.rangs, -10), ZIndex = 5 }, CRU.plateau)
	coins(b, 10)
	local st = make("UIStroke", { Color = COUL_OBJ[o.type], Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
	local sc = make("UIScale", { Scale = 0.2 }, b)
	TweenService:Create(sc, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	local w = { b = b, st = st, sc = sc, o = o }
	b.Name = "Objet_" .. o.type .. (o.dir and ("_" .. o.dir) or "")
	local function rond(taille, couleur)
		local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.fromScale(taille, taille), BackgroundColor3 = couleur, ZIndex = 6 }, b)
		make("UIAspectRatioConstraint", { AspectRatio = 1, DominantAxis = Enum.DominantAxis.Height }, f)
		coins(f, 200)
		return f
	end
	if o.type == "piece" then
		local f = rond(0.62, Color3.fromRGB(255, 205, 70))
		make("UIStroke", { Color = Color3.fromRGB(180, 120, 20), Thickness = 3 }, f)
		make("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255, 240, 160), Color3.fromRGB(230, 160, 30)), Rotation = 45 }, f)
		texte(f, "CR", { Size = UDim2.fromScale(0.7, 0.5), Position = UDim2.fromScale(0.15, 0.25), Font = Enum.Font.GothamBlack, TextColor3 = Color3.fromRGB(140, 80, 10), ZIndex = 7 }, 30)
		texte(b, "CLIC", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.new(0.9, 0, 0, 14), TextColor3 = GRIS, ZIndex = 7 }, 12)
	elseif o.type == "piege" then
		local f = rond(0.62, Color3.fromRGB(200, 30, 50))
		make("UIStroke", { Color = Color3.fromRGB(255, 120, 130), Thickness = 3 }, f)
		texte(f, "✖", { Size = UDim2.fromScale(0.7, 0.7), Position = UDim2.fromScale(0.15, 0.15), Font = Enum.Font.GothamBlack, TextColor3 = Color3.new(1, 1, 1), ZIndex = 7 }, 40)
		texte(b, "NE TOUCHE PAS", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.new(0.9, 0, 0, 14), TextColor3 = Color3.fromRGB(255, 120, 130), ZIndex = 7 }, 12)
	elseif o.type == "liasse" then
		texte(b, "💵", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.3), Size = UDim2.fromScale(0.7, 0.4), ZIndex = 6 }, 44)
		texte(b, FLECHE[o.dir] or "?", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.66), Size = UDim2.fromScale(0.7, 0.36), Font = Enum.Font.GothamBlack, TextColor3 = Color3.fromRGB(120, 255, 150), ZIndex = 7 }, 40)
		texte(b, "GLISSE", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.new(0.9, 0, 0, 14), TextColor3 = GRIS, ZIndex = 7 }, 12)
	elseif o.type == "lingot" then
		local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.4), Size = UDim2.fromScale(0.7, 0.32), BackgroundColor3 = Color3.fromRGB(255, 190, 60), ZIndex = 6 }, b)
		coins(f, 6)
		make("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(255, 245, 170), Color3.fromRGB(210, 140, 20)), Rotation = 90 }, f)
		make("UIStroke", { Color = Color3.fromRGB(160, 100, 10), Thickness = 2 }, f)
		texte(f, "OR", { Size = UDim2.fromScale(1, 0.8), Position = UDim2.fromScale(0, 0.1), Font = Enum.Font.GothamBlack, TextColor3 = Color3.fromRGB(130, 80, 10), ZIndex = 7 }, 24)
		local fond = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -26), Size = UDim2.new(0.75, 0, 0, 8), BackgroundColor3 = Color3.fromRGB(60, 50, 70), ZIndex = 6 }, b)
		coins(fond, 4)
		w.jauge = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.fromRGB(255, 200, 60), ZIndex = 7 }, fond)
		coins(w.jauge, 4)
		texte(b, "RESTE APPUYÉ", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.new(0.9, 0, 0, 14), TextColor3 = GRIS, ZIndex = 7 }, 12)
	elseif o.type == "diamant" then
		texte(b, "💎", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromScale(0.7, 0.55), ZIndex = 6 }, 56)
		texte(b, "DOUBLE-CLIC", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.new(0.9, 0, 0, 14), TextColor3 = Color3.fromRGB(150, 230, 255), ZIndex = 7 }, 12)
	end
	-- duree de vie restante
	local fondVie = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 5), Size = UDim2.new(0.8, 0, 0, 4), BackgroundColor3 = Color3.fromRGB(50, 44, 64), ZIndex = 6 }, b)
	w.vie = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = COUL_OBJ[o.type], ZIndex = 7 }, fondVie)
	-- gestes
	b.InputBegan:Connect(function(io)
		if io.UserInputType ~= Enum.UserInputType.MouseButton1 and io.UserInputType ~= Enum.UserInputType.Touch then return end
		if appui or w.fini then return end
		local a = { id = o.id, pos = Vector2.new(io.Position.X, io.Position.Y), type = o.type, w = w }
		appui = a
		if o.type == "lingot" then
			RE_Action:FireServer({ id = o.id, g = "appui" })
			if w.jauge then a.tw = TweenService:Create(w.jauge, TweenInfo.new(rush.maintien, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(1, 1) }); a.tw:Play() end
			task.delay(rush.maintien, function()
				if appui == a and not a.glisse then a.fini = true; RE_Action:FireServer({ id = o.id, g = "maintien" }) end
			end)
		end
	end)
	return w
end

UIS.InputChanged:Connect(function(io)
	-- un lingot qu'on fait glisser n'est plus "maintenu"
	if jeuCourant ~= "rush" or not appui or appui.type ~= "lingot" then return end
	if io.UserInputType ~= Enum.UserInputType.MouseMovement and io.UserInputType ~= Enum.UserInputType.Touch then return end
	if (Vector2.new(io.Position.X, io.Position.Y) - appui.pos).Magnitude >= 28 then appui.glisse = true end
end)
UIS.InputEnded:Connect(function(io)
	if jeuCourant ~= "rush" or not appui then return end
	if io.UserInputType ~= Enum.UserInputType.MouseButton1 and io.UserInputType ~= Enum.UserInputType.Touch then return end
	local a = appui
	appui = nil
	local d = Vector2.new(io.Position.X, io.Position.Y) - a.pos
	if d.Magnitude >= 28 then
		local dir = (math.abs(d.X) > math.abs(d.Y)) and ((d.X > 0) and "droite" or "gauche") or ((d.Y > 0) and "bas" or "haut")
		RE_Action:FireServer({ id = a.id, g = "glisse", dir = dir })
	elseif a.type == "lingot" then
		if not a.fini then
			RE_Action:FireServer({ id = a.id, g = "relache" })
			if a.tw then a.tw:Cancel() end
			if a.w.jauge and a.w.jauge.Parent then a.w.jauge.Size = UDim2.fromScale(0, 1) end
			if a.w.b and a.w.b.Parent then flotter(centreCase(a.w.o.case), "MAINTIENS !", Color3.fromRGB(255, 200, 60), 22) end
		end
	else
		RE_Action:FireServer({ id = a.id, g = "clic" })
	end
end)
-- fleches du clavier : la plus ancienne liasse a l'ecran
local TOUCHES_RUSH = { [Enum.KeyCode.Up] = "haut", [Enum.KeyCode.Down] = "bas", [Enum.KeyCode.Left] = "gauche", [Enum.KeyCode.Right] = "droite" }
UIS.InputBegan:Connect(function(io, gp)
	if jeuCourant ~= "rush" or not rush or not enJeu then return end
	local dir = TOUCHES_RUSH[io.KeyCode]
	if not dir then return end
	local cible = nil
	for _, w in pairs(rush.actifs) do
		if not w.fini and w.o.type == "liasse" and (not cible or w.o.t0 < cible.o.t0) then cible = w end
	end
	if cible then RE_Action:FireServer({ id = cible.o.id, g = "glisse", dir = dir }) end
end)

RE_Etat.OnClientEvent:Connect(function(data)
	if jeuCourant ~= "rush" then return end
	if data.type == "fin" then rush = nil; appui = nil return end
	if data.type == "rush_debut" then
		rush = { debut = data.debut, fin = data.fin, objectif = data.objectif, cols = data.cols, rangs = data.rangs, maintien = data.maintien, attente = {}, actifs = {}, score = 0, go = false, dernierTic = nil }
		construireRush(data)
		appui = nil
		if conn then conn:Disconnect() end
		conn = RunService.RenderStepped:Connect(function()
			if not rush or not (CRU.plateau and CRU.plateau.Parent) then return end
			local now = workspace:GetServerTimeNow()
			if now < rush.debut then
				local n = math.ceil(rush.debut - now)
				if CRU.msg.Text ~= tostring(n) then CRU.msg.Text = tostring(n); son("rbxasset://sounds/electronicpingshort.wav", 0.35, 0.8) end
			elseif not rush.go then
				rush.go = true
				CRU.msg.Text = "GO !"
				son("rbxasset://sounds/electronicpingshort.wav", 0.45, 1.5)
				task.delay(0.6, function() if CRU.msg and CRU.msg.Parent and CRU.msg.Text == "GO !" then CRU.msg.Text = "" end end)
			end
			local reste = math.max(0, math.ceil(rush.fin - math.max(now, rush.debut)))
			CRU.temps.Text = reste .. " s"
			CRU.temps.TextColor3 = (reste <= 5) and Color3.fromRGB(255, 90, 90) or BLANC
			if reste <= 5 and reste > 0 and rush.dernierTic ~= reste and now >= rush.debut then rush.dernierTic = reste; son("rbxasset://sounds/electronicpingshort.wav", 0.3, 0.6) end
			for i = #rush.attente, 1, -1 do
				local o = rush.attente[i]
				if now >= o.t0 then table.remove(rush.attente, i); rush.actifs[o.id] = creerObjet(o) end
			end
			for _, w in pairs(rush.actifs) do
				if not w.fini then
					local f = 1 - (now - w.o.t0) / (w.o.t1 - w.o.t0)
					w.vie.Size = UDim2.fromScale(math.clamp(f, 0, 1), 1)
					if f < 0.3 then w.vie.BackgroundColor3 = Color3.fromRGB(255, 80, 80) end
					if now > w.o.t1 + 0.15 then retirer(w, "expire") end
				end
			end
		end)
	elseif data.type == "rush_objets" and rush then
		for _, o in ipairs(data.liste) do table.insert(rush.attente, o) end
	elseif data.type == "rush_res" and rush then
		local w = rush.actifs[data.id]
		majScore(data.score)
		majCombo(data.mult or 1, data.serie or 0)
		local pos = w and centreCase(w.o.case) or UDim2.fromScale(0.5, 0.5)
		if data.ok then
			flotter(pos, "+" .. data.points .. ((data.mult or 1) > 1 and (" ×" .. data.mult) or ""), (data.mult or 1) >= 3 and MAG or OR_RUSH)
			son("rbxasset://sounds/electronicpingshort.wav", 0.35, (w and POINTS_RUSH[w.o.type] or 1) + 0.1 * (data.mult or 1))
			if w then retirer(w, "ok") end
			if (data.serie or 0) > 0 and data.serie % 5 == 0 then
				CRU.msg.Text = ("COMBO ×%d !"):format(data.mult); CRU.msg.TextColor3 = MAG
				task.delay(0.6, function() if CRU.msg and CRU.msg.Parent and CRU.msg.Text:find("COMBO") then CRU.msg.Text = ""; CRU.msg.TextColor3 = OR_RUSH end end)
			end
		else
			if data.piege then
				flotter(pos, tostring(data.points), Color3.fromRGB(255, 70, 80), 36)
				secouer()
				CRU.cadre.Color = Color3.fromRGB(255, 60, 70); CRU.cadre.Transparency = 0
				task.delay(0.35, function() if CRU.cadre and CRU.cadre.Parent then CRU.cadre.Color = OR_RUSH; CRU.cadre.Transparency = 0.4 end end)
				son("rbxasset://sounds/electronicpingshort.wav", 0.5, 0.35)
			else
				flotter(pos, data.message or "RATÉ", Color3.fromRGB(255, 120, 120), 22)
				son("rbxasset://sounds/electronicpingshort.wav", 0.3, 0.5)
			end
			if w then retirer(w, "rate") end
		end
	elseif data.type == "rush_rate" and rush then
		local w = rush.actifs[data.id]
		majCombo(1, 0)
		if w then flotter(centreCase(w.o.case), "TROP TARD", GRIS, 18); retirer(w, "expire") end
	end
end)
