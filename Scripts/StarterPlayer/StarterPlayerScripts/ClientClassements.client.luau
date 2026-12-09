-- ClientClassements : fenetre LEADERBOARD (Top 100 par categorie, or/argent/bronze, ta place).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotes = RS:WaitForChild("ClassementsRemotes")
local RF_Lire, RE_Maj = remotes:WaitForChild("Lire"), remotes:WaitForChild("Maj")

local NOIR, NOIR2, OR, GRIS, BLANC = Color3.fromRGB(14, 13, 18), Color3.fromRGB(30, 28, 36), Color3.fromRGB(226, 186, 92), Color3.fromRGB(140, 140, 150), Color3.fromRGB(240, 236, 228)
local PODIUM = { Color3.fromRGB(240, 200, 90), Color3.fromRGB(200, 204, 214), Color3.fromRGB(205, 130, 70) }
local function make(cl, p, parent) local o = Instance.new(cl); for k, v in pairs(p) do o[k] = v end; o.Parent = parent; return o end
local function coins(o, r) make("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
local function texte(parent, t, p, maxi)
	local l = make("TextLabel", { BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextScaled = true, Text = t, TextColor3 = BLANC }, parent)
	for k, v in pairs(p or {}) do l[k] = v end
	make("UITextSizeConstraint", { MaxTextSize = maxi or 22 }, l)
	return l
end
local function fmt(n) n = math.floor(tonumber(n) or 0); return (tostring(n):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")) end
local function valeurTexte(cat, v)
	if cat.id == "temps" then return ("%.1f h"):format((v or 0) / 3600) end
	return fmt(v) .. " " .. (cat.unite or "")
end

local gui = make("ScreenGui", { Name = "ClassementsGui", ResetOnSpawn = false, Enabled = false, DisplayOrder = 40 }, playerGui)
local fen = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(0.6, 0.78), BackgroundColor3 = NOIR }, gui)
make("UISizeConstraint", { MaxSize = Vector2.new(820, 600), MinSize = Vector2.new(320, 300) }, fen)
coins(fen, 16); make("UIStroke", { Color = OR, Thickness = 3 }, fen)
texte(fen, "CLASSEMENTS", { Font = Enum.Font.GothamBlack, TextColor3 = OR, Size = UDim2.new(1, -120, 0, 40), Position = UDim2.fromOffset(20, 10), TextXAlignment = Enum.TextXAlignment.Left }, 40)
local fermer = make("TextButton", { Text = "X", Font = Enum.Font.GothamBlack, TextScaled = true, TextColor3 = BLANC, BackgroundColor3 = Color3.fromRGB(170, 40, 50), Size = UDim2.fromOffset(46, 40), Position = UDim2.new(1, -60, 0, 12) }, fen)
coins(fermer, 10)
fermer.MouseButton1Click:Connect(function() gui.Enabled = false end)
-- categories a gauche, liste a droite
local cats = make("ScrollingFrame", { BackgroundTransparency = 1, Size = UDim2.new(0.3, -20, 1, -80), Position = UDim2.fromOffset(20, 64), ScrollBarThickness = 4, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), BorderSizePixel = 0 }, fen)
make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, cats)
local entete = texte(fen, "", { Size = UDim2.new(0.7, -40, 0, 26), Position = UDim2.new(0.3, 10, 0, 64), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = OR, Font = Enum.Font.GothamBlack }, 24)
local moi = texte(fen, "", { Size = UDim2.new(0.7, -40, 0, 20), Position = UDim2.new(0.3, 10, 0, 92), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = GRIS, Font = Enum.Font.GothamMedium }, 18)
local liste = make("ScrollingFrame", { BackgroundTransparency = 1, Size = UDim2.new(0.7, -40, 1, -140), Position = UDim2.new(0.3, 10, 0, 120), ScrollBarThickness = 6, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), BorderSizePixel = 0 }, fen)
make("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, liste)

local categories, courante, boutons = nil, nil, {}
local function afficher(cat)
	courante = cat
	for id, b in pairs(boutons) do b.BackgroundColor3 = (id == cat.id) and OR or NOIR2; b.TextColor3 = (id == cat.id) and NOIR or BLANC end
	for _, o in ipairs(liste:GetChildren()) do if not o:IsA("UIListLayout") then o:Destroy() end end
	entete.Text = cat.nom
	moi.Text = "Chargement..."
	local ok, r = pcall(function() return RF_Lire:InvokeServer(cat.id) end)
	if ok and not r then task.wait(0.35); ok, r = pcall(function() return RF_Lire:InvokeServer(cat.id) end) end
	if not ok or not r then moi.Text = "Classement indisponible pour l'instant."; return end
	moi.Text = r.maPlace and ("Ta place : n° %d  ·  %s"):format(r.maPlace, valeurTexte(cat, r.maValeur)) or ("Ton score : %s  (hors Top 100 ou pas encore mis à jour)"):format(valeurTexte(cat, r.maValeur))
	if #r.entrees == 0 then texte(liste, "Personne pour l'instant : sois le premier !", { Size = UDim2.new(1, 0, 0, 30), TextColor3 = GRIS }) end
	for i, e in ipairs(r.entrees) do
		local podium = PODIUM[i]
		local f = make("Frame", { Size = UDim2.new(1, -8, 0, podium and 40 or 32), BackgroundColor3 = podium and NOIR2 or Color3.fromRGB(22, 20, 28), LayoutOrder = i }, liste)
		coins(f, 8)
		if podium then make("UIStroke", { Color = podium, Thickness = 2 }, f) end
		if e.id == player.UserId then f.BackgroundColor3 = Color3.fromRGB(56, 46, 18) end
		texte(f, (i == 1 and "👑 " or "") .. tostring(i), { Size = UDim2.new(0.14, 0, 0.7, 0), Position = UDim2.fromScale(0.02, 0.15), TextColor3 = podium or GRIS, Font = Enum.Font.GothamBlack }, 20)
		texte(f, e.nom, { Size = UDim2.new(0.5, 0, 0.62, 0), Position = UDim2.fromScale(0.17, 0.19), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = podium or BLANC }, 20)
		texte(f, valeurTexte(cat, e.valeur), { Size = UDim2.new(0.3, 0, 0.62, 0), Position = UDim2.fromScale(0.68, 0.19), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = podium or OR, Font = Enum.Font.GothamMedium }, 18)
	end
end
local function construire()
	local ok, r = pcall(function() return RF_Lire:InvokeServer(nil) end)
	if not ok or not r then return false end
	categories = r.liste
	local separateur = false
	for i, cat in ipairs(categories) do
		-- separateur juste avant le premier classement de jeu (les classements generaux restent en grand au-dessus)
		if cat.jeu and not separateur then separateur = true; texte(cats, "— Champions des jeux —", { Size = UDim2.new(1, -6, 0, 24), TextColor3 = OR, Font = Enum.Font.GothamMedium, LayoutOrder = i * 2 - 1 }, 16) end
		local general = not cat.jeu
		local b = make("TextButton", { Text = cat.nom, Font = Enum.Font.GothamBold, TextScaled = true, Size = UDim2.new(1, -6, 0, general and 38 or 30), BackgroundColor3 = NOIR2, TextColor3 = BLANC, LayoutOrder = i * 2 }, cats)
		coins(b, 8); make("UITextSizeConstraint", { MaxTextSize = general and 18 or 15 }, b)
		boutons[cat.id] = b
		b.MouseButton1Click:Connect(function() afficher(cat) end)
	end
	return true
end
local function ouvrir()
	local arc = playerGui:FindFirstChild("ArcadeGui")
	if arc and arc.Enabled then return end
	if gui.Enabled then gui.Enabled = false return end
	gui.Enabled = true
	if not categories then if not construire() then return end end
	afficher(courante or categories[1])
end
make("BindableEvent", { Name = "OuvrirClassements" }, playerGui).Event:Connect(ouvrir)
RE_Maj.OnClientEvent:Connect(function() if gui.Enabled and courante then afficher(courante) end end)
