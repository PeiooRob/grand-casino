-- ClientTitres : fenetre MES TITRES (titres gagnes + titres payants) et reflet anime des titres payants.
-- Affichage uniquement : le choix et la possession sont verifies par le serveur (script Titres).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local MPS = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local RF = RS:WaitForChild("TitresRemotes"):WaitForChild("Titres")

local NOIR, OR, BLANC, GRIS = Color3.fromRGB(16, 14, 20), Color3.fromRGB(226, 186, 92), Color3.fromRGB(245, 240, 230), Color3.fromRGB(150, 144, 160)
local CARTE, VERT = Color3.fromRGB(30, 26, 40), Color3.fromRGB(120, 255, 170)
local function make(c, p, parent) local x = Instance.new(c); for k, v in pairs(p) do x[k] = v end; x.Parent = parent; return x end
local function coins(x, r) make("UICorner", { CornerRadius = UDim.new(0, r or 10) }, x) end
local function texte(parent, t, p, taille)
	local l = make("TextLabel", { BackgroundTransparency = 1, Text = t, Font = Enum.Font.GothamBold, TextColor3 = BLANC, TextSize = taille or 16, TextWrapped = true }, parent)
	for k, v in pairs(p or {}) do l[k] = v end
	return l
end
local function bouton(parent, t, couleur, coulTexte, p, action)
	local b = make("TextButton", { Text = t, Font = Enum.Font.GothamBlack, TextSize = 15, TextColor3 = coulTexte or NOIR, BackgroundColor3 = couleur, AutoButtonColor = true }, parent); coins(b, 8)
	for k, v in pairs(p or {}) do b[k] = v end
	if action then b.Activated:Connect(action) end
	return b
end
local function styliser(label, st)
	-- texte du titre payant : degrade de sa couleur, contour, reflet anime pour les styles "anime"
	make("UIStroke", { Color = st.contour, Thickness = 2 }, label)
	local g = make("UIGradient", {}, label)
	if st.anime then
		g.Rotation = 20
		g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, st.bas), ColorSequenceKeypoint.new(0.42, st.haut), ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(0.58, st.haut), ColorSequenceKeypoint.new(1, st.bas) })
		label:SetAttribute("Anime", true)
	else
		g.Rotation = 90; g.Color = ColorSequence.new(st.haut, st.bas)
	end
	label.TextColor3 = Color3.new(1, 1, 1)
end

-- ===================== FENETRE =====================
local gui = make("ScreenGui", { Name = "TitresGui", ResetOnSpawn = false, Enabled = false, IgnoreGuiInset = true, DisplayOrder = 30, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, playerGui)
make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45 }, gui)
local cadre = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(1060, 660), BackgroundColor3 = NOIR }, gui)
coins(cadre, 18); make("UIStroke", { Color = OR, Thickness = 3 }, cadre)
make("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(26, 20, 36), Color3.fromRGB(12, 10, 16)), Rotation = 90 }, cadre)
local echelle = make("UIScale", {}, cadre)
local function adapter()
	local v = workspace.CurrentCamera.ViewportSize
	echelle.Scale = math.min(1, v.X * 0.95 / 1060, v.Y * 0.92 / 660)
end
adapter(); workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(adapter)
texte(cadre, "MES TITRES", { Position = UDim2.fromOffset(22, 12), Size = UDim2.fromOffset(400, 40), Font = Enum.Font.GothamBlack, TextColor3 = OR, TextXAlignment = Enum.TextXAlignment.Left }, 34)
local affiche = texte(cadre, "", { Position = UDim2.fromOffset(22, 52), Size = UDim2.fromOffset(640, 22), Font = Enum.Font.GothamMedium, TextColor3 = GRIS, TextXAlignment = Enum.TextXAlignment.Left }, 16)
bouton(cadre, "X", Color3.fromRGB(170, 40, 50), BLANC, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 12), Size = UDim2.fromOffset(48, 42), TextSize = 26 }, function() gui.Enabled = false end)
local etat
local rafraichir
local function equiper(nom)
	local ok, r = pcall(function() return RF:InvokeServer("equiper", nom) end)
	if ok and r and r.ok then rafraichir() end
end
bouton(cadre, "AUCUN TITRE", Color3.fromRGB(60, 52, 80), BLANC, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -72, 0, 12), Size = UDim2.fromOffset(150, 42) }, function() equiper("") end)

-- colonne gauche : titres gagnes
texte(cadre, "TITRES GAGNÉS EN JOUANT", { Position = UDim2.fromOffset(22, 88), Size = UDim2.fromOffset(470, 22), Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Left }, 17)
local listeG = make("ScrollingFrame", { Position = UDim2.fromOffset(18, 116), Size = UDim2.fromOffset(480, 500), BackgroundTransparency = 1, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 8, ScrollBarImageColor3 = OR }, cadre)
make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, listeG)
-- colonne droite : titres payants
texte(cadre, "TITRES DE PRESTIGE  ·  BOUTIQUE", { Position = UDim2.fromOffset(520, 88), Size = UDim2.fromOffset(520, 22), Font = Enum.Font.GothamBlack, TextColor3 = OR, TextXAlignment = Enum.TextXAlignment.Left }, 17)
local grilleP = make("Frame", { Position = UDim2.fromOffset(516, 116), Size = UDim2.fromOffset(528, 470), BackgroundTransparency = 1 }, cadre)
make("UIGridLayout", { CellSize = UDim2.fromOffset(256, 148), CellPadding = UDim2.fromOffset(12, 10), SortOrder = Enum.SortOrder.LayoutOrder }, grilleP)
texte(cadre, "Titres purement cosmétiques · achat unique et définitif · aucun avantage de jeu", { Position = UDim2.fromOffset(520, 616), Size = UDim2.fromOffset(520, 30), Font = Enum.Font.GothamMedium, TextColor3 = GRIS }, 13)

local function vider(z) for _, x in ipairs(z:GetChildren()) do if x:IsA("GuiObject") then x:Destroy() end end end
rafraichir = function()
	local ok, e = pcall(function() return RF:InvokeServer("etat") end)
	if ok and e and e.code == "trop_vite" then task.wait(0.3); ok, e = pcall(function() return RF:InvokeServer("etat") end) end
	if not ok or not e or not e.ok then affiche.Text = "Chargement impossible, réessaie." return end
	etat = e
	affiche.Text = "Titre affiché : " .. (e.affiche or "aucun")
	vider(listeG); vider(grilleP)
	for i, g in ipairs(e.gagnes) do
		-- les titres de Prestige non obtenus sont regroupes en une seule ligne
		if not (g.prestige and not g.possede and g.nom ~= "Prestige I") then
			local f = make("Frame", { BackgroundColor3 = CARTE, Size = UDim2.new(1, -12, 0, 54), LayoutOrder = (g.possede and 0 or 1000) + i }, listeG); coins(f, 10)
			local actif = e.affiche == g.nom
			if actif then make("UIStroke", { Color = VERT, Thickness = 2 }, f) end
			local nomG = g.prestige and not g.possede and "Prestige I à X" or g.nom
			texte(f, (g.possede and "" or "🔒 ") .. nomG, { Position = UDim2.fromOffset(12, 5), Size = UDim2.new(1, -150, 0, 24), Font = Enum.Font.GothamBlack, TextColor3 = g.possede and BLANC or GRIS, TextXAlignment = Enum.TextXAlignment.Left, TextScaled = true }, 18)
			texte(f, g.prestige and not g.possede and "Un titre à chaque Rebirth (bouton REBIRTH)" or g.comment, { Position = UDim2.fromOffset(12, 29), Size = UDim2.new(1, -150, 0, 20), Font = Enum.Font.GothamMedium, TextColor3 = GRIS, TextXAlignment = Enum.TextXAlignment.Left }, 13)
			if g.possede then
				if actif then texte(f, "ÉQUIPÉ", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(120, 36), Font = Enum.Font.GothamBlack, TextColor3 = VERT }, 16)
				else bouton(f, "ÉQUIPER", OR, NOIR, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(120, 36) }, function() equiper(g.nom) end) end
			end
		end
	end
	for i, t in ipairs(e.payants) do
		local st = e.styles[t.style]
		local f = make("Frame", { BackgroundColor3 = CARTE, LayoutOrder = i }, grilleP); coins(f, 12)
		local actif = e.affiche == t.nom
		make("UIStroke", { Color = actif and VERT or OR, Thickness = actif and 3 or 1.5, Transparency = actif and 0 or 0.4 }, f)
		local l = texte(f, (st.prefixe or "") .. t.nom, { Position = UDim2.fromOffset(10, 12), Size = UDim2.new(1, -20, 0, 40), Font = Enum.Font.GothamBlack, TextScaled = true }, 26)
		styliser(l, st)
		texte(f, t.possede and "Possédé" or (t.prix .. " Robux"), { Position = UDim2.fromOffset(10, 58), Size = UDim2.new(1, -20, 0, 22), Font = Enum.Font.GothamBold, TextColor3 = t.possede and VERT or OR }, 17)
		local p = { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.new(1, -24, 0, 38) }
		if t.possede then
			if actif then texte(f, "ÉQUIPÉ", { AnchorPoint = p.AnchorPoint, Position = p.Position, Size = p.Size, Font = Enum.Font.GothamBlack, TextColor3 = VERT }, 17)
			else bouton(f, "ÉQUIPER", OR, NOIR, p, function() equiper(t.nom) end) end
		elseif t.enVente then
			bouton(f, "ACHETER", Color3.fromRGB(70, 190, 110), NOIR, p, function() pcall(function() MPS:PromptGamePassPurchase(player, t.pass) end) end)
		else
			bouton(f, "BIENTÔT", Color3.fromRGB(60, 56, 72), GRIS, p, nil).AutoButtonColor = false
		end
	end
end
MPS.PromptGamePassPurchaseFinished:Connect(function(p, _, reussi)
	if p ~= player or not reussi then return end
	task.wait(1.5)
	pcall(function() RF:InvokeServer("verifier") end)
	task.wait(0.3)
	if gui.Enabled then rafraichir() end
end)

-- ouverture (bouton TITRES du HUD) : signal range dans SignauxHud pour survivre aux reapparitions
local abri = playerGui:WaitForChild("SignauxHud", 10)
local ev = (abri and abri:FindFirstChild("OuvrirTitres")) or Instance.new("BindableEvent")
ev.Name = "OuvrirTitres"; ev.Parent = abri or playerGui
ev.Event:Connect(function()
	gui.Enabled = not gui.Enabled
	if gui.Enabled then rafraichir() end
end)

-- ===================== REFLET ANIME =====================
-- titres payants "anime" (fenetre + au-dessus des tetes a moins de 70 studs), environ 30 images par seconde
local acc = 0
RunService.RenderStepped:Connect(function(dt)
	acc += dt
	if acc < 1 / 30 then return end
	acc = 0
	local off = Vector2.new(((os.clock() * 0.45) % 2.4) - 1.2, 0)
	local cam = workspace.CurrentCamera
	for _, p in ipairs(Players:GetPlayers()) do
		local tete = p.Character and p.Character:FindFirstChild("Head")
		local b = tete and tete:FindFirstChild("BadgeRang")
		local tp = b and b:FindFirstChild("TitrePaye")
		if tp and tp.Visible and tp:GetAttribute("Anime") and (tete.Position - cam.CFrame.Position).Magnitude < 75 then
			local g = tp:FindFirstChildOfClass("UIGradient"); if g then g.Offset = off end
		end
	end
	if gui.Enabled then
		for _, l in ipairs(grilleP:GetDescendants()) do
			if l:IsA("TextLabel") and l:GetAttribute("Anime") then local g = l:FindFirstChildOfClass("UIGradient"); if g then g.Offset = off end end
		end
	end
end)
