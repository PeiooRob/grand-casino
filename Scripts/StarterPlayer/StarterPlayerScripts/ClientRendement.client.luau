-- ClientRendement : affichage du rendement des gains repetables (Economie V2, 01/12/2026). AFFICHAGE UNIQUEMENT :
-- tous les calculs sont faits par le serveur (Recompenses). Petite pastille sous la barre de Credits, visible seulement
-- quand des gains repetables ont ete recus dans les 60 dernieres minutes ; un clic ouvre le detail. Apres une recompense
-- reduite (ou bonifiee), une ligne discrete s'affiche sous le "+N Credits" : gain normal, gain verse et taux.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

local remotes = RS:WaitForChild("EconomieRemotes", 30)
local RE = remotes and remotes:WaitForChild("Rendement", 30)
local RF = remotes and remotes:WaitForChild("RendementEtat", 30)
if not RE or not RF then return end
local hud = pg:WaitForChild("CasinoHud", 30)
local racine = hud and hud:WaitForChild("Racine", 15)
if not racine then return end

local NOIR, OR = Color3.fromRGB(16, 14, 20), Color3.fromRGB(226, 186, 92)
local BLANC, GRIS = Color3.fromRGB(240, 236, 228), Color3.fromRGB(170, 164, 156)
local function couleur(t)
	if t >= 1 then return Color3.fromRGB(90, 220, 130) end
	if t >= 0.5 then return Color3.fromRGB(240, 200, 80) end
	if t > 0 then return Color3.fromRGB(245, 140, 60) end
	return Color3.fromRGB(235, 80, 80)
end
local function make(classe, props, parent)
	local o = Instance.new(classe)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function fmt(n)
	local s = tostring(math.floor(n or 0))
	local r = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (r:gsub("^ ", ""))
end
local function duree(s)
	s = math.max(0, math.ceil(s))
	if s <= 0 then return "maintenant" end
	if s < 60 then return s .. " s" end
	return ("%d min %02d s"):format(s // 60, s % 60)
end

-- ===== pastille (sous la barre de Credits, a droite du bouton SHOP) =====
local pastille = make("TextButton", { Name = "Rendement", Text = "", AutoButtonColor = false, BackgroundColor3 = NOIR, BackgroundTransparency = 0.1,
	Position = UDim2.fromOffset(205, 134), Size = UDim2.fromOffset(205, 30), Visible = false, ZIndex = 5 }, racine)
make("UICorner", { CornerRadius = UDim.new(0, 15) }, pastille)
local contour = make("UIStroke", { Color = OR, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, pastille)
local point = make("Frame", { Size = UDim2.fromOffset(12, 12), Position = UDim2.new(0, 12, 0.5, -6), BackgroundColor3 = couleur(1), ZIndex = 6 }, pastille)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, point)
local titre = make("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -40, 1, 0), Font = Enum.Font.GothamBold,
	TextSize = 15, TextColor3 = BLANC, TextXAlignment = Enum.TextXAlignment.Left, Text = "Rendement 100 %", ZIndex = 6 }, pastille)

-- ===== detail (clic sur la pastille) =====
local panneau = make("Frame", { Name = "RendementDetail", BackgroundColor3 = NOIR, BackgroundTransparency = 0.05, Position = UDim2.fromOffset(205, 170),
	Size = UDim2.fromOffset(300, 156), Visible = false, ZIndex = 5 }, racine)
make("UICorner", { CornerRadius = UDim.new(0, 10) }, panneau)
make("UIStroke", { Color = OR, Thickness = 2 }, panneau)
make("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 8) }, panneau)
local lignes = {}
local NOMS = { "Gains normaux (60 min)", "Gains versés", "Taux actuel", "Meilleur taux dans" }
for i, nom in ipairs(NOMS) do
	make("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, (i - 1) * 26), Size = UDim2.new(0.6, 0, 0, 24), Font = Enum.Font.Gotham,
		TextSize = 14, TextColor3 = GRIS, TextXAlignment = Enum.TextXAlignment.Left, Text = nom, ZIndex = 6 }, panneau)
	lignes[i] = make("TextLabel", { BackgroundTransparency = 1, Position = UDim2.new(0.55, 0, 0, (i - 1) * 26), Size = UDim2.new(0.45, 0, 0, 24), Font = Enum.Font.GothamBold,
		TextSize = 14, TextColor3 = BLANC, TextXAlignment = Enum.TextXAlignment.Right, Text = "", ZIndex = 6 }, panneau)
end
make("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 106), Size = UDim2.new(1, 0, 0, 36), Font = Enum.Font.Gotham, TextSize = 11,
	TextWrapped = true, TextColor3 = GRIS, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6,
	Text = "Jeux, cartes, défis et jardin. Missions, calendrier, coffres, tournois et Aile Prestige ne sont pas concernés." }, panneau)
pastille.MouseButton1Click:Connect(function() panneau.Visible = not panneau.Visible end)

-- ===== ligne d'information apres une recompense =====
local gui = make("ScreenGui", { Name = "RendementInfo", ResetOnSpawn = false, DisplayOrder = 51 }, pg)
local function informer(e)
	local txt
	if (e.recu or 0) <= 0 then
		txt = ("Plafond de sécurité atteint : %s Crédits normaux, rien de versé"):format(fmt(e.normal))
	else
		txt = ("Gain normal %s  ·  versé %s  ·  %d %%"):format(fmt(e.normal), fmt(e.recu), math.floor(e.recu / math.max(1, e.normal) * 100 + 0.5))
	end
	if (e.bonus or 1) > 1 then txt = ("Heure néon +%d %%  ·  "):format(math.floor((e.bonus - 1) * 100 + 0.5)) .. txt end
	local f = make("TextLabel", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.38, 40), Size = UDim2.fromOffset(440, 26),
		BackgroundColor3 = NOIR, BackgroundTransparency = 0.15, Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = couleur(e.taux or 0), Text = txt }, gui)
	make("UICorner", { CornerRadius = UDim.new(0, 8) }, f)
	task.delay(3, function()
		TweenService:Create(f, TweenInfo.new(0.6), { BackgroundTransparency = 1, TextTransparency = 1 }):Play()
		task.delay(0.7, function() f:Destroy() end)
	end)
end

-- ===== etat =====
local etat, recuA, derniereDemande = nil, 0, -100
local function demander()
	if os.clock() - derniereDemande < 5 then return end
	derniereDemande = os.clock()
	task.spawn(function()
		local ok, e = pcall(function() return RF:InvokeServer() end)
		if ok and type(e) == "table" then etat = e; recuA = os.clock() end
	end)
end
local function maj()
	if not etat or (etat.brut or 0) <= 0 then pastille.Visible = false; panneau.Visible = false; return end
	local ecoule = os.clock() - recuA
	local attente = math.max(0, (etat.attente or 0) - ecoule)
	local vide = math.max(0, (etat.vide or 0) - ecoule)
	if vide <= 0 or (etat.taux < 1 and attente <= 0) then demander() end
	pastille.Visible = true
	local c = couleur(etat.taux)
	point.BackgroundColor3 = c
	contour.Color = (etat.taux >= 1) and OR or c
	titre.Text = (etat.taux <= 0) and "Plafond horaire atteint" or ("Rendement %d %%"):format(math.floor(etat.taux * 100 + 0.5))
	lignes[1].Text = fmt(etat.brut)
	lignes[2].Text = fmt(etat.verse) .. " / " .. fmt(etat.plafond)
	lignes[3].Text = (etat.taux <= 0) and "0 % (plafond)" or (math.floor(etat.taux * 100 + 0.5) .. " %")
	lignes[3].TextColor3 = c
	lignes[4].Text = (etat.taux >= 1) and "—" or duree(attente)
end
RE.OnClientEvent:Connect(function(e)
	if type(e) ~= "table" then return end
	etat = e; recuA = os.clock()
	maj()
	if (e.recu or 0) < (e.normal or 0) or (e.bonus or 1) > 1 then informer(e) end
end)
demander()
while true do
	task.wait(1)
	maj()
end
