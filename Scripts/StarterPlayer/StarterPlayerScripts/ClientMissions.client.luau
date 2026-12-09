-- ClientMissions : fenetre QUESTS (Quotidiennes / Hebdomadaires / Succes), notifications et encart "objectif en cours".
-- Affichage uniquement : la progression et les recompenses sont gerees par le serveur (module Missions).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local CFG = require(RS:WaitForChild("CasinoConfig"))
local remotes = RS:WaitForChild("MissionsRemotes")
local RF_Etat, RF_Reclamer, RE_Maj = remotes:WaitForChild("Etat"), remotes:WaitForChild("Reclamer"), remotes:WaitForChild("Maj")

local NOIR, NOIR2, OR, GRIS, BLANC, VERT = Color3.fromRGB(14, 13, 18), Color3.fromRGB(30, 28, 36), Color3.fromRGB(226, 186, 92), Color3.fromRGB(140, 140, 150), Color3.fromRGB(240, 236, 228), Color3.fromRGB(90, 200, 120)
local function make(c, p, parent) local o = Instance.new(c); for k, v in pairs(p) do o[k] = v end; o.Parent = parent; return o end
local function coins(o, r) make("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function contour(o, c, e) make("UIStroke", { Color = c, Thickness = e, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o) end
local function texte(parent, t, p)
	local l = make("TextLabel", { BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextScaled = true, Text = t, TextColor3 = BLANC }, parent)
	local maxi = p and p.Max
	if p then p.Max = nil end
	for k, v in pairs(p or {}) do l[k] = v end
	make("UITextSizeConstraint", { MaxTextSize = maxi or 22 }, l)
	return l
end
local function borner(o, m) make("UITextSizeConstraint", { MaxTextSize = m }, o) end
local function fmt(n) n = math.floor(tonumber(n) or 0); return (tostring(n):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")) end
local function duree(s) s = math.max(0, math.floor(s)); return ("%02d:%02d:%02d"):format(s // 3600, (s % 3600) // 60, s % 60) end
local function progTexte(x) if x.actif then return ("%d / %d min"):format(math.floor(x.prog / 60), math.floor(x.but / 60)) end return ("%s / %s"):format(fmt(x.prog), fmt(x.but)) end

local son = make("Sound", { SoundId = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.5 }, playerGui)

-- ===== fenetre =====
local gui = make("ScreenGui", { Name = "MissionsGui", ResetOnSpawn = false, Enabled = false, DisplayOrder = 40 }, playerGui)
local fen = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(0.56, 0.74), BackgroundColor3 = NOIR }, gui)
make("UISizeConstraint", { MaxSize = Vector2.new(760, 560), MinSize = Vector2.new(320, 300) }, fen)
coins(fen, 16); contour(fen, OR, 3)
texte(fen, "MISSIONS", { Max = 40, Font = Enum.Font.GothamBlack, TextColor3 = OR, Size = UDim2.new(1, -120, 0, 40), Position = UDim2.fromOffset(20, 10), TextXAlignment = Enum.TextXAlignment.Left })
local fermer = make("TextButton", { Text = "X", Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = BLANC, BackgroundColor3 = Color3.fromRGB(170, 40, 50), Size = UDim2.fromOffset(46, 40), Position = UDim2.new(1, -60, 0, 12) }, fen)
coins(fermer, 10)
fermer.MouseButton1Click:Connect(function() gui.Enabled = false end)
local onglets = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -40, 0, 38), Position = UDim2.fromOffset(20, 60) }, fen)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10) }, onglets)
local corps = make("ScrollingFrame", { BackgroundTransparency = 1, Size = UDim2.new(1, -40, 1, -120), Position = UDim2.fromOffset(20, 108), ScrollBarThickness = 6, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), BorderSizePixel = 0 }, fen)
make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, corps)

local etat, courant = nil, "Quotidiennes"
local boutonsOnglet = {}
local rendre

local function ligne(x, genre, ordre)
	local f = make("Frame", { Size = UDim2.new(1, -10, 0, 70), BackgroundColor3 = NOIR2, LayoutOrder = ordre }, corps)
	coins(f, 10)
	local fini = x.prog >= x.but
	if fini and not x.rec then contour(f, OR, 2) end
	texte(f, x.texte, { Size = UDim2.new(0.6, 0, 0, 24), Position = UDim2.fromOffset(14, 8), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = x.rec and GRIS or BLANC })
	local fond = make("Frame", { Size = UDim2.new(0.6, 0, 0, 14), Position = UDim2.fromOffset(14, 42), BackgroundColor3 = Color3.fromRGB(50, 46, 58) }, f)
	coins(fond, 7)
	local rem = make("Frame", { Size = UDim2.fromScale(math.clamp(x.prog / math.max(x.but, 1), 0, 1), 1), BackgroundColor3 = fini and VERT or OR }, fond)
	coins(rem, 7)
	texte(fond, progTexte(x), { Size = UDim2.fromScale(1, 1.4), Position = UDim2.fromScale(0, -0.2), TextColor3 = BLANC, TextStrokeTransparency = 0.3, ZIndex = 3 })
	local rec = {}
	if (x.credits or 0) > 0 then rec[#rec + 1] = fmt(x.credits) .. " Crédits" end
	if (x.xp or 0) > 0 then rec[#rec + 1] = fmt(x.xp) .. " XP" end
	texte(f, table.concat(rec, "  ·  "), { Size = UDim2.new(0.22, 0, 0, 20), Position = UDim2.new(0.62, 6, 0, 10), TextColor3 = OR, Font = Enum.Font.GothamMedium })
	local b = make("TextButton", { Size = UDim2.new(0.22, 0, 0, 30), Position = UDim2.new(0.62, 6, 0, 34), Font = Enum.Font.GothamBlack, TextScaled = true, AutoButtonColor = true }, f)
	coins(b, 8); borner(b, 18)
	if x.rec then b.Text = "Réclamé"; b.BackgroundColor3 = Color3.fromRGB(60, 58, 66); b.TextColor3 = GRIS; b.Active = false
	elseif fini then b.Text = "Réclamer"; b.BackgroundColor3 = OR; b.TextColor3 = NOIR
	else b.Text = "En cours"; b.BackgroundColor3 = Color3.fromRGB(44, 42, 50); b.TextColor3 = GRIS; b.Active = false end
	b.MouseButton1Click:Connect(function()
		if not fini or x.rec then return end
		b.Text = "..."
		local ok, r = pcall(function() return RF_Reclamer:InvokeServer(genre, x.id) end)
		if ok and r and r.ok then son:Play() end
	end)
end

local function carteCoffre(c, ordre)
	local f = make("Frame", { Size = UDim2.new(1, -10, 0, 64), BackgroundColor3 = Color3.fromRGB(46, 36, 14), LayoutOrder = ordre }, corps)
	coins(f, 10); contour(f, OR, c.pret and not c.rec and 3 or 1)
	texte(f, "Coffre du jour", { Size = UDim2.new(0.4, 0, 0, 24), Position = UDim2.fromOffset(14, 8), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = OR, Font = Enum.Font.GothamBlack })
	texte(f, ("Contenu : %s Crédits · %s XP  —  terminez les 3 missions du jour"):format(fmt(c.credits), fmt(c.xp)), { Size = UDim2.new(0.6, 0, 0, 18), Position = UDim2.fromOffset(14, 38), TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamMedium, TextColor3 = BLANC })
	local b = make("TextButton", { Size = UDim2.new(0.22, 0, 0, 34), Position = UDim2.new(0.62, 6, 0.5, -17), Font = Enum.Font.GothamBlack, TextScaled = true }, f)
	coins(b, 8); borner(b, 18)
	if c.rec then b.Text = "Ouvert"; b.BackgroundColor3 = Color3.fromRGB(60, 58, 66); b.TextColor3 = GRIS
	elseif c.pret then b.Text = "Ouvrir"; b.BackgroundColor3 = OR; b.TextColor3 = NOIR
	else b.Text = "Verrouillé"; b.BackgroundColor3 = Color3.fromRGB(44, 42, 50); b.TextColor3 = GRIS end
	b.MouseButton1Click:Connect(function()
		if not c.pret or c.rec then return end
		b.Text = "..."
		local ok, r = pcall(function() return RF_Reclamer:InvokeServer("coffre") end)
		if ok and r and r.ok then son:Play() end
	end)
end

local compteur
rendre = function()
	for _, o in ipairs(corps:GetChildren()) do if not o:IsA("UIListLayout") then o:Destroy() end end
	for nom, b in pairs(boutonsOnglet) do b.BackgroundColor3 = (nom == courant) and OR or NOIR2; b.TextColor3 = (nom == courant) and NOIR or BLANC end
	if not etat then texte(corps, "Chargement...", { Size = UDim2.new(1, 0, 0, 30) }) return end
	if courant == "Quotidiennes" then
		compteur = texte(corps, "", { Size = UDim2.new(1, -10, 0, 22), TextColor3 = GRIS, Font = Enum.Font.GothamMedium, LayoutOrder = 0 })
		carteCoffre(etat.coffre, 1)
		for i, x in ipairs(etat.quotidiennes) do ligne(x, "quotidienne", 1 + i) end
	elseif courant == "Hebdomadaires" then
		compteur = nil
		texte(corps, "Nouvelles missions chaque lundi à minuit (heure française).", { Size = UDim2.new(1, -10, 0, 22), TextColor3 = GRIS, Font = Enum.Font.GothamMedium, LayoutOrder = 0 })
		for i, x in ipairs(etat.hebdomadaires) do ligne(x, "hebdomadaire", i) end
	else
		compteur = nil
		local l = {}
		for _, x in ipairs(etat.succes) do l[#l + 1] = x end
		-- a reclamer d'abord, puis en cours, puis deja reclames
		table.sort(l, function(a, b)
			local function rang(x) if x.prog >= x.but and not x.rec then return 0 elseif not x.rec then return 1 else return 2 end end
			if rang(a) ~= rang(b) then return rang(a) < rang(b) end
			return a.texte < b.texte
		end)
		for i, x in ipairs(l) do ligne(x, "succes", i) end
	end
end
for _, nom in ipairs({ "Quotidiennes", "Hebdomadaires", "Succès" }) do
	local b = make("TextButton", { Text = nom, Font = Enum.Font.GothamBold, TextScaled = true, Size = UDim2.new(0.31, 0, 1, 0), BackgroundColor3 = NOIR2, TextColor3 = BLANC }, onglets)
	coins(b, 8); borner(b, 20)
	boutonsOnglet[nom] = b
	b.MouseButton1Click:Connect(function() courant = nom; rendre() end)
end

local function charger()
	local ok, r = pcall(function() return RF_Etat:InvokeServer() end)
	if ok and r then etat = r end
	rendre()
end
local function ouvrir()
	local arc = playerGui:FindFirstChild("ArcadeGui")
	if arc and arc.Enabled then return end
	if gui.Enabled then gui.Enabled = false return end
	gui.Enabled = true
	charger()
end
local ev = make("BindableEvent", { Name = "OuvrirMissions" }, playerGui)
ev.Event:Connect(ouvrir)
UIS.InputBegan:Connect(function(io, gp) if not gp and io.KeyCode == Enum.KeyCode.Q and io.UserInputState == Enum.UserInputState.Begin and UIS:IsKeyDown(Enum.KeyCode.LeftShift) then ouvrir() end end)

-- ===== notification =====
local notifGui = make("ScreenGui", { Name = "MissionsNotif", ResetOnSpawn = false, DisplayOrder = 45 }, playerGui)
local function notifier(t)
	local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, -70), Size = UDim2.fromOffset(420, 52), BackgroundColor3 = NOIR }, notifGui)
	coins(f, 12); contour(f, OR, 2)
	texte(f, t, { Size = UDim2.new(1, -24, 0.7, 0), Position = UDim2.fromScale(0.03, 0.15), TextColor3 = OR })
	son:Play()
	TweenService:Create(f, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Position = UDim2.new(0.5, 0, 0, 70) }):Play()
	task.delay(3, function()
		TweenService:Create(f, TweenInfo.new(0.35), { Position = UDim2.new(0.5, 0, 0, -70) }):Play()
		task.delay(0.4, function() f:Destroy() end)
	end)
end

-- ===== encart "objectif en cours" (en haut, au centre) =====
-- place a droite de la barre de niveau, dans le HUD (meme echelle sur petit ecran)
local hudRacine = playerGui:WaitForChild("CasinoHud", 20)
hudRacine = hudRacine and hudRacine:WaitForChild("Racine", 5)
local objGui = hudRacine and hudRacine.Parent or make("ScreenGui", { Name = "ObjectifGui", ResetOnSpawn = false, DisplayOrder = 22 }, playerGui)
local obj = make("TextButton", { Name = "Objectif", Text = "", AutoButtonColor = false, Position = UDim2.fromOffset(418, 16), Size = UDim2.fromOffset(330, 50), BackgroundColor3 = NOIR, BackgroundTransparency = 0.15 }, hudRacine or objGui)
coins(obj, 10); contour(obj, Color3.fromRGB(110, 76, 24), 2)
local objT = texte(obj, "", { Max = 16, Size = UDim2.new(1, -20, 0, 22), Position = UDim2.fromOffset(10, 4), TextColor3 = OR, Font = Enum.Font.GothamBlack })
local objFond = make("Frame", { Size = UDim2.new(1, -20, 0, 10), Position = UDim2.fromOffset(10, 32), BackgroundColor3 = Color3.fromRGB(50, 46, 58) }, obj)
coins(objFond, 5)
local objRem = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = OR }, objFond)
coins(objRem, 5)
obj.MouseButton1Click:Connect(ouvrir)
local function majObjectif()
	if not etat then return end
	local meilleur, ratio = nil, -1
	for _, x in ipairs(etat.quotidiennes) do
		if not x.rec then
			local r = x.prog / math.max(x.but, 1)
			if r >= 1 then meilleur, ratio = x, 2 break end
			if r > ratio then meilleur, ratio = x, r end
		end
	end
	if meilleur and ratio >= 2 then
		objT.Text = "Mission terminée : réclame ta récompense !"; objRem.Size = UDim2.fromScale(1, 1)
	elseif meilleur then
		objT.Text = ("Objectif : %s  (%s)"):format(meilleur.texte, progTexte(meilleur)); objRem.Size = UDim2.fromScale(math.clamp(ratio, 0, 1), 1)
	elseif etat.coffre.pret and not etat.coffre.rec then
		objT.Text = "Le coffre du jour est prêt !"; objRem.Size = UDim2.fromScale(1, 1)
	else
		-- tout est fait : prochain titre
		local n = player:GetAttribute("CasinoNiveau") or 1
		local prochain
		for _, r in ipairs(CFG.RANGS or {}) do if r.Niveau > n then prochain = r break end end
		objT.Text = prochain and ("Prochain titre : %s au niveau %d"):format(prochain.Nom, prochain.Niveau) or "Toutes les missions du jour sont faites !"
		objRem.Size = UDim2.fromScale(prochain and math.clamp((n - 1) / math.max(prochain.Niveau - 1, 1), 0, 1) or 1, 1)
	end
end

RE_Maj.OnClientEvent:Connect(function(v, notif)
	if v then etat = v end
	if notif then notifier(notif) end
	majObjectif()
	if gui.Enabled then rendre() end
end)
player:GetAttributeChangedSignal("CasinoNiveau"):Connect(majObjectif)

-- compte a rebours et masquage pendant une partie
task.spawn(function()
	task.wait(2)
	if not etat then charger() end
	majObjectif()
	while true do
		task.wait(1)
		if compteur and compteur.Parent and etat then compteur.Text = "Nouvelles missions dans " .. duree(etat.finJour - os.time()) end
		if etat and etat.finJour - os.time() <= 0 then task.wait(2); etat = nil; charger(); majObjectif() end
		local enPartie = false
		for _, nom in ipairs({ "ArcadeGui", "CartesGui", "CartesMultiGui" }) do local g = playerGui:FindFirstChild(nom); if g and g.Enabled then enPartie = true end end
		if not hudRacine then objGui.Enabled = not enPartie end
	end
end)
