-- ClientZones : barrieres de zones (ouvertes localement si la zone est debloquee), panneau d'approche,
-- annonce de deblocage, message de refus, fenetres ZONES (carte) et INDEX (jeux, zones, collections).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local CFG = require(RS:WaitForChild("CasinoConfig"))
local remotes = RS:WaitForChild("ZonesRemotes")
local RE_Debloquee, RE_Refus, RF_Etat = remotes:WaitForChild("Debloquee"), remotes:WaitForChild("Refus"), remotes:WaitForChild("Etat")

local NOIR, NOIR2, OR, GRIS, BLANC, VERT = Color3.fromRGB(14, 13, 18), Color3.fromRGB(30, 28, 36), Color3.fromRGB(226, 186, 92), Color3.fromRGB(140, 140, 150), Color3.fromRGB(240, 236, 228), Color3.fromRGB(90, 200, 120)
local PAR_ID = {}
for _, z in ipairs(CFG.ZONES) do PAR_ID[z.id] = z end
local function make(cl, p, parent) local o = Instance.new(cl); for k, v in pairs(p) do o[k] = v end; o.Parent = parent; return o end
local function coins(o, r) make("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function texte(parent, t, p, maxi)
	local l = make("TextLabel", { BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextScaled = true, Text = t, TextColor3 = BLANC }, parent)
	for k, v in pairs(p or {}) do l[k] = v end
	make("UITextSizeConstraint", { MaxTextSize = maxi or 20 }, l)
	return l
end
local son = make("Sound", { SoundId = "rbxasset://sounds/electronicpingshort.wav", Volume = 0.6 }, playerGui)

local function debloquees()
	local t = {}
	for id in tostring(player:GetAttribute("CasinoZones") or ""):gmatch("[^,]+") do t[id] = true end
	return t
end

-- ===== barrieres =====
local function majBarriere(v, anime)
	local id = v:GetAttribute("Zone")
	local ouvert = debloquees()[id] == true
	v.CanCollide = not ouvert
	local cible = ouvert and 1 or 0.45
	if anime and ouvert then
		TweenService:Create(v, TweenInfo.new(1.2, Enum.EasingStyle.Quad), { Transparency = 1 }):Play()
	else v.Transparency = cible end
	local fr = v.Parent and v.Parent:FindFirstChild("FrontonZone")
	if fr then
		for _, g in ipairs(fr:GetChildren()) do
			local l = g:FindFirstChildOfClass("TextLabel")
			local z = PAR_ID[id]
			if l and z then l.Text = ouvert and string.upper(z.nom) or ("🔒 %s  ·  NIVEAU %d"):format(string.upper(z.nom), z.niveau or 0) end
		end
	end
end
local function toutes(anime) for _, v in ipairs(CS:GetTagged("BarriereZone")) do majBarriere(v, anime) end end
CS:GetInstanceAddedSignal("BarriereZone"):Connect(function(v) majBarriere(v, false) end)
player:GetAttributeChangedSignal("CasinoZones"):Connect(function() toutes(true) end)
toutes(false)

-- ===== panneau d'approche =====
local panGui = make("ScreenGui", { Name = "ZonesPanneau", ResetOnSpawn = false, DisplayOrder = 30 }, playerGui)
local pan = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24), Size = UDim2.fromOffset(460, 168), BackgroundColor3 = NOIR, Visible = false }, panGui)
coins(pan, 14); make("UIStroke", { Color = OR, Thickness = 2 }, pan)
local pTitre = texte(pan, "", { Size = UDim2.new(1, -24, 0, 30), Position = UDim2.fromOffset(12, 8), Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Left }, 26)
local pDesc = texte(pan, "", { Size = UDim2.new(1, -24, 0, 34), Position = UDim2.fromOffset(12, 40), Font = Enum.Font.GothamMedium, TextColor3 = GRIS, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true }, 15)
local pCond = texte(pan, "", { Size = UDim2.new(1, -24, 0, 22), Position = UDim2.fromOffset(12, 78), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = OR }, 18)
local pFond = make("Frame", { Size = UDim2.new(1, -24, 0, 14), Position = UDim2.fromOffset(12, 104), BackgroundColor3 = Color3.fromRGB(50, 46, 58) }, pan)
coins(pFond, 7)
local pRem = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = OR }, pFond)
coins(pRem, 7)
local pJeux = texte(pan, "", { Size = UDim2.new(1, -24, 0, 34), Position = UDim2.fromOffset(12, 124), Font = Enum.Font.GothamMedium, TextColor3 = BLANC, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true }, 14)
local function montrerPanneau(z)
	local n = player:GetAttribute("CasinoNiveau") or 1
	pTitre.Text = "🔒 " .. z.nom; pTitre.TextColor3 = z.couleur or OR
	pDesc.Text = z.description or ""
	if z.prestige then pCond.Text = ("Condition : Prestige %d"):format(z.prestige); pRem.Size = UDim2.fromScale(0, 1)
	else
		pCond.Text = ("Niveau %d requis  ·  tu es niveau %d%s"):format(z.niveau or 0, n, z.vipPayant and "  (ou statut VIP)" or "")
		pRem.Size = UDim2.fromScale(math.clamp((n - 1) / math.max((z.niveau or 1) - 1, 1), 0, 1), 1)
	end
	pJeux.Text = "Jeux : " .. table.concat(z.jeux or {}, ", ") .. "\nAvantages : " .. (z.avantages or "")
	pan.Visible = true
end
task.spawn(function()
	while true do
		task.wait(0.3)
		local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local proche = nil
		if hrp then
			local ouv = debloquees()
			for _, v in ipairs(CS:GetTagged("BarriereZone")) do
				local id = v:GetAttribute("Zone")
				if not ouv[id] and (v.Position - hrp.Position).Magnitude < 18 then proche = PAR_ID[id] break end
			end
		end
		if proche then montrerPanneau(proche) else pan.Visible = false end
	end
end)

-- ===== annonce de deblocage =====
local annGui = make("ScreenGui", { Name = "ZonesAnnonce", ResetOnSpawn = false, DisplayOrder = 56 }, playerGui)
RE_Debloquee.OnClientEvent:Connect(function(id)
	local z = PAR_ID[id]
	if not z then return end
	local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.42), Size = UDim2.fromOffset(520, 130), BackgroundColor3 = NOIR }, annGui)
	coins(f, 16); make("UIStroke", { Color = z.couleur or OR, Thickness = 4 }, f)
	texte(f, "NOUVELLE ZONE DÉBLOQUÉE", { Size = UDim2.new(1, -20, 0, 30), Position = UDim2.fromOffset(10, 12), TextColor3 = BLANC, Font = Enum.Font.GothamBlack }, 26)
	texte(f, z.nom, { Size = UDim2.new(1, -20, 0, 50), Position = UDim2.fromOffset(10, 46), TextColor3 = z.couleur or OR, Font = Enum.Font.GothamBlack }, 46)
	texte(f, z.description or "", { Size = UDim2.new(1, -20, 0, 20), Position = UDim2.fromOffset(10, 100), TextColor3 = GRIS, Font = Enum.Font.GothamMedium }, 15)
	local sc = make("UIScale", { Scale = 0.3 }, f)
	TweenService:Create(sc, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	son:Play()
	task.delay(4, function()
		TweenService:Create(sc, TweenInfo.new(0.3), { Scale = 0 }):Play()
		task.delay(0.35, function() f:Destroy() end)
	end)
end)

-- ===== refus (ascenseur ou passage interdit) =====
RE_Refus.OnClientEvent:Connect(function(id)
	local z = PAR_ID[id]
	if not z then return end
	local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 80), Size = UDim2.fromOffset(460, 50), BackgroundColor3 = NOIR }, annGui)
	coins(f, 12); make("UIStroke", { Color = Color3.fromRGB(200, 60, 70), Thickness = 2 }, f)
	texte(f, ("🔒 %s : niveau %d requis"):format(z.nom, z.niveau or 0), { Size = UDim2.new(1, -20, 0.7, 0), Position = UDim2.fromScale(0.02, 0.15), TextColor3 = BLANC }, 20)
	task.delay(3, function() f:Destroy() end)
end)

-- ===== fenetres ZONES et INDEX =====
local fenGui = make("ScreenGui", { Name = "ZonesFenetres", ResetOnSpawn = false, Enabled = false, DisplayOrder = 40 }, playerGui)
local fen = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(0.62, 0.8), BackgroundColor3 = NOIR }, fenGui)
make("UISizeConstraint", { MaxSize = Vector2.new(860, 620), MinSize = Vector2.new(320, 300) }, fen)
coins(fen, 16); make("UIStroke", { Color = OR, Thickness = 3 }, fen)
local fTitre = texte(fen, "", { Font = Enum.Font.GothamBlack, TextColor3 = OR, Size = UDim2.new(1, -120, 0, 40), Position = UDim2.fromOffset(20, 10), TextXAlignment = Enum.TextXAlignment.Left }, 40)
local fermer = make("TextButton", { Text = "X", Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = BLANC, BackgroundColor3 = Color3.fromRGB(170, 40, 50), Size = UDim2.fromOffset(46, 40), Position = UDim2.new(1, -60, 0, 12) }, fen)
coins(fermer, 10)
fermer.MouseButton1Click:Connect(function() fenGui.Enabled = false end)
local onglets = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -40, 0, 34), Position = UDim2.fromOffset(20, 58) }, fen)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) }, onglets)
local corps = make("ScrollingFrame", { BackgroundTransparency = 1, Size = UDim2.new(1, -40, 1, -110), Position = UDim2.fromOffset(20, 100), ScrollBarThickness = 6, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), BorderSizePixel = 0 }, fen)
local grille = make("UIGridLayout", { CellSize = UDim2.new(0.5, -6, 0, 104), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }, corps)

local mode, onglet, etat = "ZONES", nil, nil
local function vider() for _, o in ipairs(corps:GetChildren()) do if not o:IsA("UIGridLayout") then o:Destroy() end end end
local function carte(ordre, titre, sous, ligne3, couleur, actif)
	local f = make("Frame", { BackgroundColor3 = actif and NOIR2 or Color3.fromRGB(22, 20, 26), LayoutOrder = ordre }, corps)
	coins(f, 10); make("UIStroke", { Color = actif and couleur or Color3.fromRGB(70, 66, 78), Thickness = 2 }, f)
	texte(f, titre, { Size = UDim2.new(1, -16, 0, 26), Position = UDim2.fromOffset(8, 8), TextColor3 = actif and couleur or GRIS, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Left }, 20)
	texte(f, sous, { Size = UDim2.new(1, -16, 0, 20), Position = UDim2.fromOffset(8, 38), TextColor3 = actif and BLANC or GRIS, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left }, 15)
	texte(f, ligne3 or "", { Size = UDim2.new(1, -16, 0, 34), Position = UDim2.fromOffset(8, 62), TextColor3 = GRIS, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true }, 13)
	return f
end
local rendre
local function boutonsOnglets(liste)
	for _, o in ipairs(onglets:GetChildren()) do if o:IsA("TextButton") then o:Destroy() end end
	for _, nom in ipairs(liste) do
		local b = make("TextButton", { Text = nom, Font = Enum.Font.GothamBold, TextScaled = true, Size = UDim2.new(1 / #liste, -8, 1, 0), BackgroundColor3 = (nom == onglet) and OR or NOIR2, TextColor3 = (nom == onglet) and NOIR or BLANC }, onglets)
		coins(b, 8); make("UITextSizeConstraint", { MaxTextSize = 18 }, b)
		b.MouseButton1Click:Connect(function() onglet = nom; rendre() end)
	end
end
rendre = function()
	vider()
	local n = player:GetAttribute("CasinoNiveau") or 1
	local ouv = debloquees()
	if mode == "ZONES" then
		fTitre.Text = "ZONES DU CASINO"
		boutonsOnglets({})
		local nb = 0
		for i, z in ipairs(CFG.ZONES) do
			local lieu = z.etage and ({ "Rez-de-chaussée", "1er étage", "2e étage", "3e étage", "4e étage" })[z.etage + 1] or "Nouvelle salle"
			local statut
			if ouv[z.id] then statut = "✔ Débloquée  ·  " .. lieu; nb += 1
			elseif z.existe == false then statut = "Bientôt  ·  " .. (z.prestige and ("Prestige " .. z.prestige) or ("Niveau " .. (z.niveau or 0)))
			else statut = ("🔒 Niveau %d  ·  tu es niveau %d"):format(z.niveau or 0, n) end
			carte(i, z.nom, statut, (z.description or "") .. "  Jeux : " .. table.concat(z.jeux or {}, ", "), z.couleur or OR, ouv[z.id] == true)
		end
		fTitre.Text = ("ZONES DU CASINO  (%d / %d)"):format(nb, #CFG.ZONES)
	else
		fTitre.Text = "INDEX"
		onglet = onglet or "Jeux"
		boutonsOnglets({ "Jeux", "Zones visitées", "Collection" })
		if not etat then texte(corps, "Chargement...", {}) return end
		if onglet == "Jeux" then
			local dec = 0
			for i, j in ipairs(etat.jeux) do
				local vu = j.parties > 0
				if vu then dec += 1 end
				carte(i, vu and j.nom or "???", vu and ("%d parties  ·  %d victoires"):format(j.parties, j.victoires) or "Pas encore découvert", vu and ("Record : %d"):format(j.record) or "Joue à ce jeu pour le découvrir.", OR, vu)
			end
			fTitre.Text = ("INDEX  ·  %d / %d jeux découverts"):format(dec, #etat.jeux)
		elseif onglet == "Zones visitées" then
			local i = 0
			for _, z in ipairs(CFG.ZONES) do
				if z.existe ~= false then
					i += 1
					local vu = etat.visitees[z.id] == true
					carte(i, vu and z.nom or "???", vu and "Visitée" or "Pas encore visitée", z.description, z.couleur or OR, vu)
				end
			end
		else
			local i = 0
			local function ajoute(nom, type_) i += 1; carte(i, nom, type_, "", OR, true) end
			for _, x in ipairs(etat.inventaire) do ajoute(x, "Objet de la boutique") end
			for _, x in ipairs(etat.titres) do ajoute("« " .. x .. " »", "Titre") end
			for _, x in ipairs(etat.emotes) do ajoute(x, "Emote") end
			if i == 0 then carte(1, "Collection vide", "Boutique, calendrier et missions", "Tes objets, titres et emotes apparaîtront ici.", OR, false) end
		end
	end
end
local function ouvrir(m)
	local arc = playerGui:FindFirstChild("ArcadeGui")
	if arc and arc.Enabled then return end
	if fenGui.Enabled and mode == m then fenGui.Enabled = false return end
	mode = m; fenGui.Enabled = true
	etat = nil
	rendre()
	task.spawn(function()
		local ok, r = pcall(function() return RF_Etat:InvokeServer() end)
		if ok and r then etat = r; if fenGui.Enabled then rendre() end end
	end)
end
make("BindableEvent", { Name = "OuvrirZones" }, playerGui).Event:Connect(function() ouvrir("ZONES") end)
make("BindableEvent", { Name = "OuvrirIndex" }, playerGui).Event:Connect(function() ouvrir("INDEX") end)
