-- ClientAilePrestigeJeux : ecrans des mini-jeux SOLO de l'Aile Prestige (menu, tutoriel, partie, resultats)
-- + affichage local des panneaux du salon (etoiles, records, meilleurs scores).
-- Le client ne decide de rien : il affiche, envoie les appuis et montre ce que le serveur repond.
-- (15/12/2026, D-66) options par jeu, sans effet sur les jeux qui ne les declarent pas : TUTO_JOUER_DIRECT (fin du
-- tutoriel -> vraie partie), BOUTON_REGLES (bouton RÈGLES du menu, touche H), TUTO_INACTIF (mode "tutoriel" du serveur).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local CAS = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local AP = RS:WaitForChild("AilePrestige")
local K = require(AP:WaitForChild("InterfaceLuxe"))
local remotes = AP:WaitForChild("Remotes")
local RF = remotes:WaitForChild("Commande")
local RE_Etat = remotes:WaitForChild("Etat")
local RE_Entree = remotes:WaitForChild("Entree")

local JEUX = {
	RubyPulse = { config = require(AP:WaitForChild("RubyPulseConfig")), moteur = require(AP:WaitForChild("RubyPulseClient")), pulse = true },
	RubyPrism = { config = require(AP:WaitForChild("RubyPrismConfig")), moteur = require(AP:WaitForChild("RubyPrismClient")) },
	CrimsonCode = { config = require(AP:WaitForChild("CrimsonCodeConfig")), moteur = require(AP:WaitForChild("CrimsonCodeClient")) },
	EpreuveRubis = { config = require(AP:WaitForChild("EpreuveRubisConfig")), moteur = require(AP:WaitForChild("EpreuveRubisClient")) },
}
-- jeux des autres salons : declares dans le registre des salons (statut "actif", config + client presents).
-- Un nouveau jeu s'ajoute donc sans modifier ce script ; les jeux du Rubis ci-dessus restent declares a l'identique.
do
	local okR, Registre = pcall(function() return require(AP:WaitForChild("Salons", 10):WaitForChild("Registre", 10)) end)
	if okR and type(Registre) == "table" then
		for _, sid in ipairs(Registre.Ordre()) do
			local S = Registre.Salon(sid)
			local liste = table.clone(S.jeux or {})
			if S.epreuve then liste[#liste + 1] = S.epreuve end
			for _, j in ipairs(liste) do
				-- (14/12/2026, etape 7, J2-2 B) exception de TEST limitee a Azure Network : dans Studio seulement, et seulement si
				-- Workspace.AzureNetworkTest vaut true. En production, ou sans l'attribut, rien ne change. Aucun autre jeu concerne.
				local testAzure = j.id == "AzureNetwork" and RunService:IsStudio() and workspace:GetAttribute("AzureNetworkTest") == true
				if (j.statut == "actif" or testAzure) and not JEUX[j.id] and j.config and j.client and AP:FindFirstChild(j.config) and AP:FindFirstChild(j.client) then
					local okC, cfgJ = pcall(require, AP[j.config])
					local okM, mot = pcall(require, AP[j.client])
					if okC and okM then JEUX[j.id] = { config = cfgJ, moteur = mot, pulse = j.pulse == true }
					else warn("[AilePrestige] jeu " .. j.id .. " illisible cote client") end
				end
			end
		end
	end
end

local function v2(x, y) return UDim2.fromOffset(x, y) end

-- ================= ECRAN PRINCIPAL =================
local gui = K.new("ScreenGui", { Name = "AilePrestigeJeux", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 200, Enabled = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, player:WaitForChild("PlayerGui"))
-- souris toujours libre tant que l'ecran des jeux de l'Aile est ouvert (menu, partie, resultats) :
-- la vue a la premiere personne bloque sinon le curseur au centre des que le jeu se termine
K.new("TextButton", { Name = "SourisLibre", Text = "", BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 0), Modal = true, Selectable = false }, gui)
-- la camera a la premiere personne reverrouille le curseur a chaque image : on le relache juste apres elle
RunService:BindToRenderStep("APSourisLibre", Enum.RenderPriority.Camera.Value + 1, function()
	if gui.Enabled then
		UIS.MouseBehavior = Enum.MouseBehavior.Default
		UIS.MouseIconEnabled = true
	end
end)
local fond = K.cadre(gui, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(14, 2, 7), ZIndex = 1, Active = true })
K.degrade(fond, Color3.fromRGB(48, 6, 20), Color3.fromRGB(8, 1, 4), 90)
local vignette = K.cadre(gui, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0, ZIndex = 2 })
local gv = K.degrade(vignette, Color3.new(0, 0, 0), Color3.new(0, 0, 0), 0)
gv.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.25, 1), NumberSequenceKeypoint.new(0.75, 1), NumberSequenceKeypoint.new(1, 0.35) })
-- poussiere doree qui flotte
local poussiere = K.cadre(gui, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 3 })
local grains = {}
for i = 1, 36 do
	local g = K.losange(poussiere, math.random(3, 7), UDim2.fromScale(math.random(), math.random()), (i % 3 == 0) and K.C.rubisClair or K.C.or_, { BackgroundTransparency = 0.5 + math.random() * 0.4 })
	grains[i] = { o = g, x = math.random(), y = math.random(), v = 0.01 + math.random() * 0.025, a = math.random() * 6 }
end
local racine = K.cadre(gui, { Name = "Racine", BackgroundTransparency = 1, Size = v2(1920, 1080), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 5 })
local echelle = K.new("UIScale", { Scale = 1 }, racine)
-- petits ecrans (telephones) : les plus petits textes sont agrandis pour rester lisibles
local compact = false
local function agrandir(o)
	if not compact or o:GetAttribute("APTaille") then return end
	if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.TextSize <= 22 then
		o:SetAttribute("APTaille", o.TextSize)
		o.TextSize = math.floor(o.TextSize * 1.28 + 0.5)
	end
end
racine.DescendantAdded:Connect(function(o) task.defer(agrandir, o) end)
local function ajuster()
	local vp = gui.AbsoluteSize
	if vp.X < 10 then return end
	echelle.Scale = math.min(vp.X / 1920, vp.Y / 1080)
	local c = echelle.Scale < 0.55
	if c ~= compact then
		compact = c
		for _, o in ipairs(racine:GetDescendants()) do
			if compact then agrandir(o)
			elseif o:GetAttribute("APTaille") then o.TextSize = o:GetAttribute("APTaille"); o:SetAttribute("APTaille", nil) end
		end
	end
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajuster)

-- notification courte (refus d'acces, borne occupee...) : visible meme hors des ecrans de jeu
local toastGui = K.new("ScreenGui", { Name = "AilePrestigeAvis", ResetOnSpawn = false, DisplayOrder = 190 }, player.PlayerGui)
local toast = K.panneau(toastGui, UDim2.new(0.5, -330, 0, 90), v2(660, 96), { Visible = false })
local toastTxt = K.texte(toast, "", 24, { Size = UDim2.new(1, -40, 1, 0), Position = v2(20, 0), TextWrapped = true, TextColor3 = K.C.orClair })
local function avis(txt)
	toastTxt.Text = txt
	toast.Visible = true
	toast.Position = UDim2.new(0.5, -330, 0, 60)
	K.tween(toast, 0.25, { Position = UDim2.new(0.5, -330, 0, 90) })
	local id = os.clock(); toast:SetAttribute("Id", id)
	task.delay(3.5, function() if toast:GetAttribute("Id") == id then toast.Visible = false end end)
end

-- ================= ETAT =================
local etat = "ferme"        -- ferme | menu | tuto | jeu | resultats
local jeuId, cfg, profil = nil, nil, nil
local diffChoisie = 1
-- (14/12/2026, D-58) progression des difficultes : le serveur n'envoie profil.ouvertes ({ [i] = bool }) que pour les jeux
-- qui la declarent (Azure Network) ; sans ce champ, toutes les difficultes restent libres, comme avant.
-- Le client ne decide de rien : il grise et explique ; le serveur refuse toute difficulte verrouillee.
local attenteDeblocage = nil   -- difficulte ouverte par la derniere partie : animee a la prochaine ouverture du menu
local function ouverte(i) return not (profil and type(profil.ouvertes) == "table") or profil.ouvertes[i] == true end
local function conditionDeblocage(i)
	local prec = cfg and cfg.DIFFICULTES[i - 1]
	return prec and ("Remporte une partie en " .. prec.nom .. " pour débloquer") or ""
end
local function plusHauteOuverte()
	local h = 1
	for i = 1, #cfg.DIFFICULTES do if ouverte(i) then h = i end end
	return h
end
local moteur = nil
local appareil = "clavier"
local ecranMenu, ecranResultats, ecranTuto, ecranAttente

local function detecterAppareil()
	local t = UIS:GetLastInputType()
	if t == Enum.UserInputType.Touch then return "tactile" end
	if t.Name:find("Gamepad") then return "manette" end
	if UIS.TouchEnabled and not UIS.KeyboardEnabled then return "tactile" end
	return "clavier"
end
UIS.LastInputTypeChanged:Connect(function()
	local a = detecterAppareil()
	if a ~= appareil then
		appareil = a
		if moteur then moteur:majAppareil(a) end
		if ecranMenu and ecranMenu.aide then ecranMenu.aide() end
	end
end)

local function bloquerPersonnage(b)
	-- le personnage ne bouge pas pendant les ecrans de jeu (le serveur le fige aussi pendant les parties)
	if b then
		local KC = Enum.KeyCode
		CAS:BindActionAtPriority("APBloque", function() return Enum.ContextActionResult.Sink end, false, 2999,
			KC.W, KC.A, KC.S, KC.D, KC.Z, KC.Q, KC.Up, KC.Down, KC.Left, KC.Right, KC.Space, KC.Thumbstick1, KC.ButtonA)
	else
		CAS:UnbindAction("APBloque")
	end
	player:SetAttribute("APEnJeu", b or nil)
end

-- ================= ENTREES =================
local K_ = Enum.KeyCode
local FACETTES = {
	[K_.Up] = 1, [K_.W] = 1, [K_.Z] = 1, [K_.I] = 1, [K_.DPadUp] = 1, [K_.ButtonY] = 1,
	[K_.Right] = 2, [K_.D] = 2, [K_.L] = 2, [K_.DPadRight] = 2, [K_.ButtonB] = 2,
	[K_.Down] = 3, [K_.S] = 3, [K_.K] = 3, [K_.DPadDown] = 3, [K_.ButtonA] = 3,
	[K_.Left] = 4, [K_.A] = 4, [K_.Q] = 4, [K_.J] = 4, [K_.DPadLeft] = 4, [K_.ButtonX] = 4,
}
local touchesJeu = {}
for k in pairs(FACETTES) do touchesJeu[#touchesJeu + 1] = k end
local actionsMenu = {}

local quitterPartie
local function actionFacette(_, st, input)
	if not moteur then return Enum.ContextActionResult.Sink end
	local f = FACETTES[input.KeyCode]
	if f then
		if st == Enum.UserInputState.Begin then moteur:Appui(f)
		elseif st == Enum.UserInputState.End or st == Enum.UserInputState.Cancel then moteur:Relache(f) end
	end
	return Enum.ContextActionResult.Sink
end
local function activerTouchesJeu(b)
	if b then
		CAS:BindActionAtPriority("APFacettes", actionFacette, false, 3000, table.unpack(touchesJeu))
		CAS:BindActionAtPriority("APQuitterPartie", function(_, st) if st == Enum.UserInputState.Begin and quitterPartie then quitterPartie() end return Enum.ContextActionResult.Sink end, false, 3000, K_.ButtonSelect, K_.Backspace)
	else
		CAS:UnbindAction("APFacettes")
		CAS:UnbindAction("APQuitterPartie")
	end
end

-- tactile / souris : zones geantes autour du cristal (haut, droite, bas, gauche)
local zone = K.new("TextButton", { Name = "ZoneTactile", Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, ZIndex = 4, Selectable = false, AutoButtonColor = false }, gui)
local appuisZone = {}
local compteurZone = {}
local function facetteEcran(pos)
	local c = racine.AbsolutePosition + Vector2.new(960, 585) * echelle.Scale
	local d = Vector2.new(pos.X, pos.Y) - c
	if math.abs(d.X) > math.abs(d.Y) then return (d.X > 0) and 2 or 4 end
	return (d.Y > 0) and 3 or 1
end
zone.InputBegan:Connect(function(input)
	if not moteur then return end
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		local f = facetteEcran(input.Position)
		appuisZone[input] = f
		compteurZone[f] = (compteurZone[f] or 0) + 1
		moteur:Appui(f)
	end
end)
UIS.InputEnded:Connect(function(input)
	local f = appuisZone[input]
	if f then
		appuisZone[input] = nil
		if moteur then moteur:Relache(f) end
	end
end)

-- ================= MENU =================
local function viderEcran(e) if e and e.cadre then e.cadre:Destroy() end end

local function ornement(parent, y, largeur)
	K.cadre(parent, { Position = v2(960 - largeur / 2, y), Size = v2(largeur, 2), BackgroundColor3 = K.C.or_, BackgroundTransparency = 0.2 })
	local l = K.losange(parent, 16, v2(960, y + 1), K.C.or_)
	K.trait(l, K.C.rubis, 2, 0)
end

local construireMenu, afficherResultats, lancerTutoriel, commencerPartie, fermerTout
-- (15/12/2026, D-66) panneau des regles ouvert depuis le menu (option CONFIG.BOUTON_REGLES, fourni par le client du jeu)
local ecranRegles, ouvrirReglesMenu, fermerReglesMenu

-- ================= PROGRESSION DES DIFFICULTES (D-58) =================
-- cadenas dore dessine (aucune image) dans un CanvasGroup (fondu d'ensemble) : anse, corps, serrure
local SOMBRE_SERRURE = Color3.fromRGB(40, 8, 18)
local function cadenas(parent, pos, z, taille)
	local c = K.new("CanvasGroup", { Name = "Cadenas", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = pos, Size = v2(64, 84), ZIndex = z }, parent)
	local anse = K.cadre(c, { Name = "Anse", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = v2(32, 16), Size = v2(30, 38), ZIndex = 1 })
	K.coins(anse, 15)
	K.or_(K.trait(anse, K.C.or_, 5, 0), 0)
	local corps = K.cadre(c, { Name = "Corps", Position = v2(8, 40), Size = v2(48, 38), BackgroundColor3 = K.C.or_, ZIndex = 2 })
	K.coins(corps, 8); K.or_(corps, 90)
	K.trait(corps, Color3.fromRGB(255, 240, 200), 1.5, 0.3)
	K.cercle(corps, 11, v2(24, 15), SOMBRE_SERRURE, { ZIndex = 3 })
	K.cadre(corps, { AnchorPoint = Vector2.new(0.5, 0), Position = v2(24, 17), Size = v2(4, 12), BackgroundColor3 = SOMBRE_SERRURE, ZIndex = 3 })
	local ech = K.new("UIScale", { Scale = taille or 1 }, c)
	return { o = c, anse = anse, corps = corps, echelle = ech, taille = taille or 1 }
end

-- ouverture du cadenas : pulsation, l'anse se souleve et pivote, puis le cadenas s'efface dans un halo dore
local function ouvrirCadenas(cd, parent, centre, z)
	local halo = K.cercle(parent, 40, centre, K.C.orClair, { BackgroundTransparency = 0.35, ZIndex = z - 1 })
	K.tween(halo, 0.9, { Size = v2(190, 190), BackgroundTransparency = 1 }, Enum.EasingStyle.Quart)
	game:GetService("Debris"):AddItem(halo, 1.2)
	K.tween(cd.echelle, 0.22, { Scale = cd.taille * 1.22 }, Enum.EasingStyle.Back)
	K.son(nil, 0.35, 1.9)
	task.delay(0.24, function()
		K.tween(cd.anse, 0.28, { Position = v2(40, 2), Rotation = 28 }, Enum.EasingStyle.Back)
		K.son("rbxassetid://9114619050", 0.32, 1.15)
	end)
	task.delay(0.62, function()
		K.tween(cd.o, 0.45, { GroupTransparency = 1 })
		K.tween(cd.echelle, 0.45, { Scale = cd.taille * 1.5 })
		-- eclats dores
		for k = 1, 10 do
			local a = (k / 10) * math.pi * 2
			local g = K.losange(parent, 9, centre, (k % 3 == 0) and K.C.orClair or K.C.or_, { ZIndex = z + 2 })
			local d = 70 + (k % 3) * 22
			K.tween(g, 0.7, { Position = centre + v2(math.cos(a) * d, math.sin(a) * d), BackgroundTransparency = 1, Size = v2(3, 3) }, Enum.EasingStyle.Quart)
			game:GetService("Debris"):AddItem(g, 0.8)
		end
	end)
end

-- carte verrouillee : voile sombre, cadenas, condition de deblocage (les textes de la carte sont caches, pas detruits)
local function poserVerrou(carte, i, nom, caches)
	local v = { caches = caches, nom = nom }
	for _, t in ipairs(caches) do t.TextTransparency = 1 end
	nom.TextColor3 = K.C.gris
	v.voile = K.cadre(carte, { Name = "Voile", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(6, 2, 4), BackgroundTransparency = 0.4, ZIndex = 3 })
	K.coins(v.voile, 14)
	v.etiquette = K.texte(carte, "VERROUILLÉ", 20, { Position = v2(400, 16), Size = v2(250, 28), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = K.C.or_, ZIndex = 4 })
	v.condition = K.texte(carte, conditionDeblocage(i), 19, { Position = v2(36, 66), Size = v2(470, 48), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, TextColor3 = K.C.orClair, FontFace = K.POLICE_FINE, ZIndex = 4 })
	v.cadenas = cadenas(carte, v2(722, 59), 5, 0.82)
	return v
end

-- clic ou validation sur une carte verrouillee : le cadenas tremble, la condition s'affiche
local function refuserVerrou(i)
	K.son(nil, 0.25, 0.7)
	avis(conditionDeblocage(i))
	local c = ecranMenu and ecranMenu.cartes[i]
	local cd = c and c.verrou and c.verrou.cadenas
	if cd then
		task.spawn(function()
			for _, r in ipairs({ -14, 12, -8, 5, 0 }) do K.tween(cd.o, 0.06, { Rotation = r }); task.wait(0.06) end
		end)
	end
end

local function majSelectionMenu()
	if not ecranMenu then return end
	for i, c in ipairs(ecranMenu.cartes) do
		local sel = i == diffChoisie
		K.tween(c.trait, 0.15, { Thickness = sel and 4 or 1.5, Transparency = sel and 0 or 0.45 })
		K.tween(c.echelle, 0.15, { Scale = sel and 1.03 or 1 })
		c.lueur.Visible = sel
	end
end

-- (D-58) deblocage sur le menu : le cadenas s'ouvre, le voile se leve, un eclat dore balaie la carte, puis elle est choisie
local function animerDeblocage(i)
	local c = ecranMenu and ecranMenu.cartes[i]
	local v = c and c.verrou
	if not v then return end
	local carte = c.o
	local D = cfg.DIFFICULTES[i]
	v.etiquette.Text = "DÉBLOQUÉ"
	K.tween(v.etiquette, 0.3, { TextColor3 = K.C.orClair })
	ouvrirCadenas(v.cadenas, carte, v2(722, 59), 6)
	task.delay(0.7, function()
		if not carte.Parent then return end
		K.tween(v.voile, 0.6, { BackgroundTransparency = 1 })
		K.tween(v.condition, 0.4, { TextTransparency = 1 })
		K.tween(v.nom, 0.6, { TextColor3 = D.couleur })
		for _, t in ipairs(v.caches) do K.tween(t, 0.6, { TextTransparency = 0 }) end
		-- eclat dore qui balaie la carte
		local eclat = K.cadre(carte, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = K.C.orClair, BackgroundTransparency = 0, ZIndex = 7 })
		K.coins(eclat, 14)
		local g = K.new("UIGradient", { Rotation = 20, Offset = Vector2.new(-1, 0),
			Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.42, 1), NumberSequenceKeypoint.new(0.5, 0.25),
				NumberSequenceKeypoint.new(0.58, 1), NumberSequenceKeypoint.new(1, 1) }) }, eclat)
		K.tween(g, 0.8, { Offset = Vector2.new(1, 0) }, Enum.EasingStyle.Sine)
		game:GetService("Debris"):AddItem(eclat, 0.9)
		K.tween(c.trait, 0.25, { Thickness = 5, Transparency = 0 })
		K.tween(c.echelle, 0.25, { Scale = 1.06 }, Enum.EasingStyle.Back)
		K.son("rbxassetid://9041792228", 0.3, 1.1)
	end)
	task.delay(1.6, function()
		if not carte.Parent then return end
		K.tween(v.etiquette, 0.5, { TextTransparency = 1 })
		carte.Selectable = true
		diffChoisie = i
		majSelectionMenu()
		task.delay(0.6, function()
			for _, o in ipairs({ v.voile, v.etiquette, v.condition, v.cadenas.o }) do if o.Parent then o:Destroy() end end
			c.verrou = nil
		end)
	end)
end

construireMenu = function()
	if ecranRegles then pcall(ecranRegles.Fermer); ecranRegles = nil end -- (D-66)
	viderEcran(ecranMenu)
	local e = { cartes = {} }
	ecranMenu = e
	local f = K.cadre(racine, { BackgroundTransparency = 1, Size = v2(1920, 1080), ZIndex = 1 })
	e.cadre = f
	local titre = K.texte(f, cfg.TITRE, 104, { Position = v2(960, 120), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(1200, 120), TextColor3 = Color3.new(1, 1, 1) })
	K.or_(titre, 90); K.contour(titre, Color3.fromRGB(70, 8, 24), 3)
	K.texte(f, cfg.SOUS_TITRE, 26, { Position = v2(960, 192), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(1200, 34), TextColor3 = K.C.rose, FontFace = K.POLICE_FINE })
	ornement(f, 226, 700)
	-- cartes de difficulte
	K.texte(f, cfg.LIBELLE_CARTES or "DIFFICULTÉ", 26, { Position = v2(150, 262), Size = v2(400, 32), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = K.C.or_ })
	-- (D-58) difficulte choisie verrouillee (autre jeu, profil change) : la plus haute difficulte ouverte
	if not ouverte(diffChoisie) then diffChoisie = plusHauteOuverte() end
	local aAnimer = nil
	for i, D in ipairs(cfg.DIFFICULTES) do
		local y = 302 + (i - 1) * 132
		local verrouillee = not ouverte(i)
		local animer = (attenteDeblocage == i) and not verrouillee
		local carte = K.new("TextButton", { Text = "", AutoButtonColor = false, Position = v2(150, y), Size = v2(790, 118), BackgroundColor3 = K.C.panneau, BorderSizePixel = 0, Selectable = not verrouillee }, f)
		K.coins(carte, 14)
		K.degrade(carte, Color3.fromRGB(64, 10, 28), Color3.fromRGB(22, 4, 11), 0)
		local tr = K.trait(carte, K.C.or_, 1.5, 0.45)
		local ech = K.new("UIScale", { Scale = 1 }, carte)
		local lueur = K.cadre(carte, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = K.C.or_, BackgroundTransparency = 0.9, Visible = false })
		K.coins(lueur, 14)
		local bande = K.cadre(carte, { Position = v2(0, 0), Size = v2(12, 118), BackgroundColor3 = D.couleur })
		K.coins(bande, 6)
		local nom = K.texte(carte, D.nom, 44, { Position = v2(36, 14), Size = v2(400, 50), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = D.couleur })
		K.contour(nom, Color3.fromRGB(40, 4, 14), 2)
		local l2 = K.texte(carte, D.texte, 21, { Position = v2(36, 64), Size = v2(440, 26), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = K.C.blanc, FontFace = K.POLICE_FINE })
		local l3 = K.texte(carte, cfg.InfoCarte and cfg.InfoCarte(D) or (D.bpm .. " BPM   ·   " .. D.duree .. " s"), 18, { Position = v2(36, 90), Size = v2(440, 22), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = K.C.gris, FontFace = K.POLICE_FINE })
		local r = profil and profil.records and profil.records[D.id]
		local l4 = K.texte(carte, "RECORD", 18, { Position = v2(500, 18), Size = v2(260, 22), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = K.C.or_ })
		local l5 = K.texte(carte, r and (cfg.TexteRecord and cfg.TexteRecord(r) or K.milliers(r.score or 0)) or "—", 38, { Position = v2(500, 40), Size = v2(260, 44), TextXAlignment = Enum.TextXAlignment.Right, FontFace = K.POLICE_CHIFFRES })
		local l6 = K.texte(carte, r and (cfg.TexteRecord and select(2, cfg.TexteRecord(r)) or (K.pourcent(r.precision) .. "   ·   " .. (r.note or ""))) or "Aucune partie", 19, { Position = v2(500, 84), Size = v2(260, 24), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = K.C.rose, FontFace = K.POLICE_FINE })
		local v = (verrouillee or animer) and poserVerrou(carte, i, nom, { l2, l3, l4, l5, l6 }) or nil
		carte.MouseButton1Click:Connect(function()
			if not ouverte(i) then refuserVerrou(i) return end
			diffChoisie = i; majSelectionMenu(); K.son(nil, 0.25, 1.4)
		end)
		carte.SelectionGained:Connect(function() if ouverte(i) then diffChoisie = i; majSelectionMenu() end end)
		e.cartes[i] = { o = carte, trait = tr, echelle = ech, lueur = lueur, verrou = v }
		if animer then aAnimer = i end
	end
	if aAnimer then
		attenteDeblocage = nil
		task.delay(0.55, animerDeblocage, aAnimer)
	end
	-- epreuve finale : bilan personnel du joueur sous la carte (meilleur temps, vies, victoires, maitrise)
	if cfg.BilanMenu then
		local pb = K.panneau(f, v2(150, 452), v2(790, 362))
		local tb = K.texte(pb, "TON PARCOURS", 26, { Position = v2(34, 22), Size = v2(500, 34), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.new(1, 1, 1) })
		K.or_(tb)
		for i, l in ipairs(cfg.BilanMenu(player, profil)) do
			local ligne = K.cadre(pb, { Position = v2(24, 76 + (i - 1) * 66), Size = v2(742, 56), BackgroundColor3 = Color3.fromRGB(28, 5, 12), BackgroundTransparency = 0.2 })
			K.coins(ligne, 10)
			K.trait(ligne, K.C.or_, 1, l[3] and 0.3 or 0.7)
			K.texte(ligne, l[1], 20, { Position = v2(22, 0), Size = v2(420, 56), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = K.C.orClair })
			K.texte(ligne, l[2], 26, { Position = v2(720, 0), AnchorPoint = Vector2.new(1, 0), Size = v2(320, 56), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = l[3] and K.C.orClair or K.C.blanc, FontFace = K.POLICE_CHIFFRES })
		end
	end
	-- etoiles
	local nb = 0
	for _, v in ipairs(profil and profil.etoiles or {}) do if v then nb += 1 end end
	local pe = K.panneau(f, v2(1000, 262), v2(770, 552))
	local te = K.texte(pe, cfg.MENU and "L'ÉPREUVE" or "ÉTOILES PERMANENTES", 28, { Position = v2(34, 22), Size = v2(500, 34), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.new(1, 1, 1) })
	K.or_(te)
	K.texte(pe, cfg.MENU and "" or (nb .. " / " .. #cfg.ETOILES), 32, { Position = v2(500, 20), Size = v2(236, 38), TextXAlignment = Enum.TextXAlignment.Right, FontFace = K.POLICE_CHIFFRES, TextColor3 = K.C.orClair })
	for i, E in ipairs(cfg.ETOILES) do
		local y = 78 + (i - 1) * 92
		local obtenue = profil and profil.etoiles and profil.etoiles[i]
		local ligne = K.cadre(pe, { Position = v2(24, y), Size = v2(722, 80), BackgroundColor3 = obtenue and Color3.fromRGB(70, 40, 14) or Color3.fromRGB(28, 5, 12), BackgroundTransparency = 0.2 })
		K.coins(ligne, 10)
		K.trait(ligne, K.C.or_, 1, obtenue and 0.2 or 0.7)
		local et = K.texte(ligne, obtenue and "★" or "☆", 54, { Position = v2(10, 6), Size = v2(70, 66), TextColor3 = obtenue and K.C.orClair or K.C.gris })
		if obtenue then K.or_(et) end
		K.texte(ligne, E.texte, 24, { Position = v2(88, 10), Size = v2(620, 30), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = obtenue and K.C.orClair or K.C.blanc })
		K.texte(ligne, obtenue and "Obtenue  ✓" or ("+" .. K.milliers(E.credits) .. " crédits   ·   +" .. E.xp .. " XP   (une seule fois)"), 19, { Position = v2(88, 44), Size = v2(620, 24), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = obtenue and K.C.or_ or K.C.rose, FontFace = K.POLICE_FINE })
	end
	-- epreuve finale : regles et recompenses a la place des etoiles
	for i, l in ipairs(cfg.MENU or {}) do
		local y = 78 + (i - 1) * 92
		local ligne = K.cadre(pe, { Position = v2(24, y), Size = v2(722, 80), BackgroundColor3 = Color3.fromRGB(28, 5, 12), BackgroundTransparency = 0.2 })
		K.coins(ligne, 10)
		K.trait(ligne, K.C.or_, 1, 0.6)
		K.texte(ligne, "◆", 30, { Position = v2(10, 14), Size = v2(60, 50), TextColor3 = K.C.rubisClair })
		K.texte(ligne, l[1], 24, { Position = v2(78, 10), Size = v2(630, 30), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = K.C.orClair })
		local tl = K.texte(ligne, l[2], 19, { Position = v2(78, 44), Size = v2(640, 24), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = K.C.blanc, FontFace = K.POLICE_FINE })
		tl.TextScaled = true
		K.new("UITextSizeConstraint", { MaxTextSize = 19 }, tl)
	end
	-- boutons
	-- (D-66) option BOUTON_REGLES (Azure Network seulement) : RÈGLES a cote de TUTORIEL ; sans l'option, disposition d'origine
	local avecRegles = cfg.BOUTON_REGLES == true and JEUX[jeuId].moteur.AfficherRegles ~= nil
	local bJouer = K.bouton(f, "JOUER", v2(770, 870), v2(380, 92), "or")
	local bTuto = avecRegles and K.bouton(f, "TUTORIEL", v2(460, 882), v2(280, 72), "sombre") or K.bouton(f, "TUTORIEL", v2(400, 882), v2(320, 72), "sombre")
	local bQuit = avecRegles and K.bouton(f, "QUITTER", v2(1180, 882), v2(280, 72), "sombre") or K.bouton(f, "QUITTER", v2(1200, 882), v2(320, 72), "sombre")
	if avecRegles then
		local bRegles = K.bouton(f, "RÈGLES", v2(180, 882), v2(260, 72), "sombre")
		bRegles.MouseButton1Click:Connect(function() ouvrirReglesMenu() end)
		e.bRegles = bRegles
	end
	bJouer.MouseButton1Click:Connect(function() commencerPartie(diffChoisie) end)
	bTuto.MouseButton1Click:Connect(function() lancerTutoriel(false) end)
	bQuit.MouseButton1Click:Connect(function() fermerTout(true) end)
	e.bJouer = bJouer
	local aide = K.texte(f, "", 21, { Position = v2(960, 1012), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(1600, 28), TextColor3 = K.C.gris, FontFace = K.POLICE_FINE })
	e.aide = function()
		if appareil == "manette" then aide.Text = "Croix : choisir la difficulté   ·   A : jouer   ·   Y : tutoriel   ·   " .. (avecRegles and "X : règles   ·   " or "") .. "B : quitter"
		elseif appareil == "tactile" then aide.Text = "Touche une difficulté puis JOUER"
		else aide.Text = "↑ ↓ : difficulté   ·   Entrée : jouer   ·   T : tutoriel   ·   " .. (avecRegles and "H : règles   ·   " or "") .. "Retour arrière : quitter" end
	end
	e.aide()
	majSelectionMenu()
	if appareil == "manette" then GuiService.SelectedObject = bJouer end
	f.Position = v2(0, 30)
	K.tween(f, 0.3, { Position = v2(0, 0) })
end

local function bindMenu(mode)
	CAS:UnbindAction("APMenu")
	CAS:UnbindAction("APMenuRegles")
	if not mode then return end
	CAS:BindActionAtPriority("APMenu", function(_, st, input)
		if st ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Sink end
		local k = input.KeyCode
		if mode == "menu" then
			-- (D-58) les fleches sautent les difficultes verrouillees (sans progression : comportement identique a avant)
			if k == K_.Up or k == K_.W or k == K_.Z or k == K_.DPadUp then
				local i = diffChoisie - 1
				while i >= 1 and not ouverte(i) do i -= 1 end
				if i >= 1 then diffChoisie = i end
				majSelectionMenu(); K.son(nil, 0.2, 1.3)
			elseif k == K_.Down or k == K_.S or k == K_.DPadDown then
				local i = diffChoisie + 1
				while i <= #cfg.DIFFICULTES and not ouverte(i) do i += 1 end
				if i <= #cfg.DIFFICULTES then diffChoisie = i end
				majSelectionMenu(); K.son(nil, 0.2, 1.3)
			elseif k == K_.Return or k == K_.Space or k == K_.ButtonA or k == K_.KeypadEnter then commencerPartie(diffChoisie)
			elseif k == K_.T or k == K_.ButtonY then lancerTutoriel(false)
			elseif k == K_.ButtonX and ecranMenu and ecranMenu.bRegles then ouvrirReglesMenu() -- (D-66) ; H : action APMenuRegles
			elseif k == K_.Backspace or k == K_.ButtonB then fermerTout(true) end
		elseif mode == "regles" then
			-- (D-66) panneau des regles du menu : fleches = defilement ; Retour arriere, B, H, X, Entree, A = fermer
			if k == K_.Up or k == K_.W or k == K_.Z or k == K_.DPadUp then if ecranRegles and ecranRegles.Defiler then ecranRegles.Defiler(-1) end
			elseif k == K_.Down or k == K_.S or k == K_.DPadDown then if ecranRegles and ecranRegles.Defiler then ecranRegles.Defiler(1) end
			else fermerReglesMenu() end
		elseif mode == "resultats" then
			if k == K_.Return or k == K_.Space or k == K_.ButtonA or k == K_.KeypadEnter then commencerPartie(diffChoisie)
			elseif k == K_.M or k == K_.ButtonX then etat = "menu"; viderEcran(ecranResultats); construireMenu(); bindMenu("menu")
			elseif k == K_.Backspace or k == K_.ButtonB then fermerTout(true) end
		end
		return Enum.ContextActionResult.Sink
	end, false, 3000, K_.Up, K_.Down, K_.W, K_.S, K_.Z, K_.DPadUp, K_.DPadDown, K_.Return, K_.Space, K_.KeypadEnter, K_.ButtonA, K_.T, K_.ButtonY, K_.Backspace, K_.ButtonB, K_.M, K_.ButtonX)
	-- (D-66) touche H seulement pour un jeu qui declare BOUTON_REGLES (les autres menus ne la captent pas, comme avant)
	if cfg and cfg.BOUTON_REGLES == true and (mode == "menu" or mode == "regles") then
		CAS:BindActionAtPriority("APMenuRegles", function(_, st)
			if st ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Sink end
			if mode == "regles" then fermerReglesMenu()
			elseif ecranMenu and ecranMenu.bRegles then ouvrirReglesMenu() end
			return Enum.ContextActionResult.Sink
		end, false, 3000, K_.H)
	end
end

-- (D-66) panneau des regles depuis le menu : affichage seulement, fourni par le client du jeu (moteur.AfficherRegles)
ouvrirReglesMenu = function()
	if ecranRegles or etat ~= "menu" or not ecranMenu then return end
	local mot = JEUX[jeuId] and JEUX[jeuId].moteur
	if not (cfg.BOUTON_REGLES == true and mot and mot.AfficherRegles) then return end
	local ok, h = pcall(mot.AfficherRegles, racine, appareil, function() fermerReglesMenu() end)
	if not ok or not h then if not ok then warn("[AilePrestige] regles : " .. tostring(h)) end return end
	ecranRegles = h
	K.son(nil, 0.22, 1.2)
	bindMenu("regles")
	if appareil == "manette" and h.bouton then GuiService.SelectedObject = h.bouton end
end
fermerReglesMenu = function()
	if not ecranRegles then return end
	local h = ecranRegles
	ecranRegles = nil
	pcall(h.Fermer)
	if etat == "menu" and ecranMenu then
		bindMenu("menu")
		if appareil == "manette" then GuiService.SelectedObject = ecranMenu.bRegles or ecranMenu.bJouer end
	end
end

-- ================= PARTIE =================
local sessionId = nil
local function arreterMoteur()
	if moteur then moteur:Detruire(); moteur = nil end
	zone.Visible = false
	activerTouchesJeu(false)
	for i in pairs(appuisZone) do appuisZone[i] = nil end
end

quitterPartie = function()
	if etat == "jeu" then
		task.spawn(function() pcall(function() RF:InvokeServer("quitter") end) end)
	elseif etat == "tuto" and ecranTuto then ecranTuto.passer = true end
end

local enDemarrage = false
commencerPartie = function(diff)
	if enDemarrage or (etat ~= "menu" and etat ~= "resultats") then return end
	-- (D-58) difficulte verrouillee : explication locale (le serveur la refuserait de toute facon : "verrou_difficulte")
	if not ouverte(diff) then refuserVerrou(diff) return end
	enDemarrage = true
	bindMenu(nil)
	local ok, r = pcall(function() return RF:InvokeServer("commencer", diff) end)
	enDemarrage = false
	if not ok or not r or not r.ok then
		local msg = { loin = "Rapproche-toi de la borne.", acces = "Accès réservé.", borne = "La borne n'est plus disponible.", deja = "Une partie est déjà en cours.",
			verrou_difficulte = "Cette difficulté est encore verrouillée." }
		avis(msg[r and r.erreur] or "Impossible de lancer la partie.")
		bindMenu(etat)
		return
	end
	viderEcran(ecranMenu); ecranMenu = nil
	viderEcran(ecranResultats); ecranResultats = nil
	etat = "jeu"
	diffChoisie = diff
	sessionId = r.info.sid
	moteur = JEUX[jeuId].moteur.new(racine, appareil)
	local bq = K.bouton(moteur.scene, "QUITTER", v2(1720, 30), v2(170, 52), "sombre")
	bq.ZIndex = 60
	bq.MouseButton1Click:Connect(quitterPartie)
	moteur.surQuitter = quitterPartie
	-- epreuve finale : la phase Ruby Pulse demande les zones tactiles et les touches des facettes
	moteur.activerPulse = function(on) zone.Visible = on; activerTouchesJeu(on) end
	moteur:Demarrer(r.info, function(data) RE_Entree:FireServer(data) end)
	if JEUX[jeuId].pulse then
		zone.Visible = true
		activerTouchesJeu(true)
	end
	GuiService.SelectedObject = nil
end

-- ================= NOTE DU BILAN (K-29, 14/12/2026) =================
-- Couleur et animation de la lettre selon le rang. Option par jeu, desactivee par defaut :
--   CONFIG.NOTES_COULEURS = true  -> styles ci-dessous ; = { S = {...}, ... } -> remplace les styles des lettres donnees.
-- Sans l'option, la lettre garde le rendu dore d'origine (autres jeux inchanges).
local function degrade(a, b, c, d2)
	return ColorSequence.new({ ColorSequenceKeypoint.new(0, a), ColorSequenceKeypoint.new(0.45, b), ColorSequenceKeypoint.new(0.55, c), ColorSequenceKeypoint.new(1, d2) })
end
local rgb = Color3.fromRGB
local STYLES_NOTE = {
	S = { degrade = degrade(rgb(255, 250, 222), rgb(255, 212, 104), rgb(212, 146, 40), rgb(255, 238, 172)), contour = rgb(78, 38, 4), filet = rgb(255, 214, 120),
		reflet = 0, periode = 2.4, pulsation = true, eclats = true, halo = rgb(255, 204, 96) },
	A = { degrade = degrade(rgb(218, 236, 255), rgb(98, 166, 255), rgb(34, 88, 206), rgb(164, 208, 255)), contour = rgb(8, 22, 64), filet = rgb(112, 172, 255),
		reflet = 0.4, periode = 4.5 },
	B = { degrade = degrade(rgb(255, 255, 255), rgb(214, 218, 228), rgb(140, 146, 160), rgb(234, 238, 246)), contour = rgb(34, 36, 46), filet = rgb(204, 208, 220) },
	C = { degrade = degrade(rgb(255, 210, 168), rgb(208, 134, 72), rgb(136, 74, 34), rgb(232, 166, 106)), contour = rgb(52, 22, 6), filet = rgb(198, 126, 70) },
	["-"] = { couleur = rgb(150, 150, 156), contour = rgb(28, 28, 32), filet = rgb(112, 112, 120), fixe = true },
}
local animNotesActives = 0 -- animations de lettre en cours (lu par la passerelle de test)
local dernierBilan = nil     -- dernier bilan affiche (passerelle de test : apercu des autres lettres)

local function styleDeNote(lettre)
	local opt = cfg and cfg.NOTES_COULEURS
	if not opt then return nil end
	if type(opt) == "table" and opt[lettre] then return opt[lettre] end
	return STYLES_NOTE[lettre] or STYLES_NOTE["-"]
end

local function decorerNote(e, f, gem, tg, note, st)
	local centre = note.Position
	local ancien = tg:FindFirstChildOfClass("UIGradient"); if ancien then ancien:Destroy() end
	tg.Color = st.filet
	if st.couleur then
		note.TextColor3 = st.couleur
	else
		note.TextColor3 = Color3.new(1, 1, 1)
		K.new("UIGradient", { Rotation = 90, Color = st.degrade }, note)
	end
	K.contour(note, st.contour, 3)
	gem.ZIndex = 2; note.ZIndex = 3
	if st.fixe then return end -- tiret : ni apparition ni animation
	local en = K.new("UIScale", { Scale = 0.2 }, note)
	K.tween(en, st.pulsation and 0.7 or 0.6, { Scale = 1 }, Enum.EasingStyle.Back)
	if not st.reflet then return end
	-- reflet : copie blanche de la lettre, visible seulement dans une bande qui balaie
	local reflet = K.texte(note, note.Text, 150, { Size = UDim2.fromScale(1, 1), FontFace = note.FontFace, TextColor3 = Color3.new(1, 1, 1), ZIndex = 4 })
	local bande = K.new("UIGradient", { Rotation = 20, Offset = Vector2.new(-1.2, 0), Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 1), NumberSequenceKeypoint.new(0.5, st.reflet),
		NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1) }) }, reflet)
	local halo, rayons, rayons2
	if st.halo then
		-- halo rond et etoile a huit branches (deux carres croises) qui tourne lentement derriere le losange
		halo = K.cercle(f, 330, centre, st.halo, { BackgroundTransparency = 1, ZIndex = 1 })
		rayons = K.losange(f, 350, centre, st.halo, { BackgroundTransparency = 1, ZIndex = 1 })
		rayons2 = K.losange(f, 350, centre, st.halo, { BackgroundTransparency = 1, ZIndex = 1, Rotation = 0 })
		K.tween(halo, 0.6, { BackgroundTransparency = 0.8 })
		K.tween(rayons, 0.6, { BackgroundTransparency = 0.86 })
		K.tween(rayons2, 0.6, { BackgroundTransparency = 0.86 })
	end
	local function eclat(rayon, duree)
		local a = math.random() * math.pi * 2
		local r = rayon or (130 + math.random() * 60)
		local p0 = centre + v2(math.cos(a) * r, math.sin(a) * r)
		local g = K.losange(f, 9 + math.random(0, 7), p0, (math.random() < 0.4) and K.C.orClair or st.halo, { ZIndex = 3 })
		K.tween(g, duree or 0.9, { Position = p0 + v2(math.cos(a) * 46, math.sin(a) * 46 - 18), BackgroundTransparency = 1, Size = v2(2, 2) }, Enum.EasingStyle.Quart)
		game:GetService("Debris"):AddItem(g, (duree or 0.9) + 0.1)
	end
	if st.eclats then
		task.delay(0.32, function()
			if not f.Parent or ecranResultats ~= e then return end
			for _ = 1, 16 do eclat(70 + math.random() * 50, 0.8) end
			K.son("rbxassetid://9114619050", 0.4, 1.25)
		end)
	end
	animNotesActives += 1
	local t0 = os.clock()
	local prochainEclat = 1.0
	local cx
	cx = RunService.RenderStepped:Connect(function()
		-- fin du bilan (menu, rejouer, quitter, fermeture) : l'animation s'arrete d'elle-meme
		if not f.Parent or ecranResultats ~= e or not note.Parent then
			cx:Disconnect()
			animNotesActives -= 1
			return
		end
		local t = os.clock() - t0
		local u = (t - 0.6) % st.periode
		bande.Offset = Vector2.new((t < 0.6 or u > 0.9) and -1.2 or (-1.2 + 2.4 * u / 0.9), 0)
		if st.pulsation and t > 0.8 then
			local s = math.sin((t - 0.8) * math.pi * 2 / 1.6)
			en.Scale = 1 + 0.035 * s
			halo.Size = v2(330 + 26 * s, 330 + 26 * s)
			halo.BackgroundTransparency = 0.8 - 0.06 * s
			rayons.Rotation = 45 + (t - 0.8) * 14
			rayons2.Rotation = (t - 0.8) * 14
		end
		if st.eclats and t >= prochainEclat then
			prochainEclat = t + 0.22
			eclat()
		end
	end)
end

-- ================= RESULTATS =================
afficherResultats = function(d)
	etat = "resultats"
	arreterMoteur()
	viderEcran(ecranResultats)
	local e = {}
	ecranResultats = e
	local res = d.res
	profil = d.profil or profil
	local f = K.cadre(racine, { BackgroundTransparency = 1, Size = v2(1920, 1080) })
	e.cadre = f
	local D = cfg.DIFFICULTES[res.diff] or cfg.DIFFICULTES[1]
	local titre = K.texte(f, res.abandon and "PARTIE ABANDONNÉE" or "RÉSULTATS", 88, { Position = v2(960, 100), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(1400, 100), TextColor3 = Color3.new(1, 1, 1) })
	K.or_(titre); K.contour(titre, Color3.fromRGB(70, 8, 24), 3)
	K.texte(f, cfg.TITRE .. "   ·   " .. D.nom, 28, { Position = v2(960, 166), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(1200, 34), TextColor3 = D.couleur })
	ornement(f, 198, 640)
	-- note
	dernierBilan = d
	local gem = K.losange(f, 250, v2(470, 440), K.C.rubisSombre)
	local tg = K.trait(gem, K.C.or_, 5, 0); K.or_(tg, 45)
	K.new("UIGradient", { Rotation = 45, Color = ColorSequence.new(Color3.fromRGB(150, 16, 50), Color3.fromRGB(40, 2, 14)) }, gem)
	local note = K.texte(f, res.note or "-", 150, { Position = v2(470, 440), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(300, 170), FontFace = K.POLICE_CHIFFRES, TextColor3 = Color3.new(1, 1, 1) })
	-- (K-29) style par lettre seulement pour un jeu qui declare NOTES_COULEURS ; sinon rendu dore d'origine, inchange
	local styleNote = styleDeNote(res.note or "-")
	if styleNote then
		decorerNote(e, f, gem, tg, note, styleNote)
	else
		K.or_(note); K.contour(note, Color3.fromRGB(60, 6, 20), 3)
		local en = K.new("UIScale", { Scale = 0.2 }, note)
		K.tween(en, 0.6, { Scale = 1 }, Enum.EasingStyle.Back)
	end
	if not res.valide then
		K.texte(f, (res.motifInvalide or "Partie non validée : régularité de frappe anormale.") .. "\nAucun record ni étoile.", 22, { Position = v2(470, 640), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(560, 60), TextWrapped = true, TextColor3 = K.C.rouge })
	elseif res.abandon then
		K.texte(f, "Aucun record ni étoile pour une partie abandonnée.", 22, { Position = v2(470, 640), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(560, 60), TextWrapped = true, TextColor3 = K.C.rose })
	elseif d.nouveauRecord or (d.ancienRecord == 0 and res.score > 0) then
		local b = K.cadre(f, { Position = v2(470, 640), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(380, 58), BackgroundColor3 = K.C.or_ })
		K.coins(b, 29); K.or_(b)
		K.texte(b, d.nouveauRecord and "NOUVEAU RECORD !" or "PREMIER RECORD !", 28, { Size = UDim2.fromScale(1, 1), TextColor3 = Color3.fromRGB(60, 8, 22) })
		local sb = K.new("UIScale", { Scale = 0 }, b)
		task.delay(0.9, function() K.tween(sb, 0.4, { Scale = 1 }, Enum.EasingStyle.Back); K.son("rbxassetid://9041792228", 0.35, 1) end)
	end
	-- chiffres
	local p = K.panneau(f, v2(800, 250), v2(940, 440))
	local function ligne(y, nom, val, grand, col)
		K.texte(p, nom, grand and 26 or 22, { Position = v2(40, y), Size = v2(400, 40), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = col or K.C.or_ })
		return K.texte(p, val, grand and 54 or 30, { Position = v2(400, y - (grand and 10 or 0)), Size = v2(500, grand and 60 or 40), TextXAlignment = Enum.TextXAlignment.Right, FontFace = K.POLICE_CHIFFRES })
	end
	local txtScore
	if cfg.LignePrincipale then
		local nomP, valP = cfg.LignePrincipale(res)
		ligne(36, nomP, valP, true)
	else
		txtScore = ligne(36, "SCORE", "0", true)
	end
	if cfg.LignesResultats then
		for k, l in ipairs(cfg.LignesResultats(res)) do ligne(110 + (k - 1) * 46, l[1], l[2]) end
	else
		ligne(110, "PRÉCISION", K.pourcent(res.precision))
		ligne(156, "COMBO MAXIMUM", tostring(res.comboMax))
		ligne(202, "PARFAIT  ·  BIEN  ·  JUSTE  ·  RATÉ", res.parfait .. "  ·  " .. res.bien .. "  ·  " .. res.juste .. "  ·  " .. res.rate)
		ligne(248, "MAINTIENS RÉUSSIS", res.queue .. " / " .. (res.queue + res.queueCassee))
		ligne(294, "IMPULSIONS NOIRES ÉVITÉES", res.noireEvitee .. " / " .. (res.noireEvitee + res.noire))
	end
	local rec = profil and profil.records and profil.records[D.id]
	ligne(358, "RECORD PERSONNEL (" .. D.nom .. ")", rec and (cfg.TexteRecord and cfg.TexteRecord(rec) or K.milliers(rec.score or 0)) or "—", false, K.C.rose)
	if txtScore then task.spawn(function()
		local t0 = os.clock()
		while os.clock() - t0 < 1.2 and txtScore.Parent do
			local a = (os.clock() - t0) / 1.2
			txtScore.Text = K.milliers(res.score * (1 - (1 - a) ^ 3))
			RunService.RenderStepped:Wait()
		end
		txtScore.Text = K.milliers(res.score)
	end) end
	-- etoiles
	local nouvelles = {}
	for _, i in ipairs(d.nouvelles or {}) do nouvelles[i] = true end
	K.texte(f, (#cfg.ETOILES > 0) and "ÉTOILES PERMANENTES" or "", 24, { Position = v2(960, 728), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(800, 30), TextColor3 = K.C.or_ })
	for i = 1, #cfg.ETOILES do
		local obtenue = profil and profil.etoiles and profil.etoiles[i]
		local x = 960 + (i - 3) * 120
		local et = K.texte(f, obtenue and "★" or "☆", 92, { Position = v2(x, 790), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(110, 110), TextColor3 = obtenue and Color3.new(1, 1, 1) or K.C.gris })
		if obtenue then K.or_(et) end
		if nouvelles[i] then
			local s = K.new("UIScale", { Scale = 0 }, et)
			task.delay(1.2 + 0.35 * (i - 1), function()
				K.tween(s, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
				K.son(nil, 0.5, 1.2 + i * 0.12)
				K.son("rbxassetid://9114619050", 0.35, 1)
			end)
		end
	end
	local lignesR = {}
	for _, r in ipairs(d.recompenses or {}) do
		lignesR[#lignesR + 1] = r.texte or ("★ " .. r.etoile .. " : +" .. K.milliers(r.credits) .. " crédits · +" .. r.xp .. " XP")
	end
	if #lignesR > 0 then
		K.texte(f, table.concat(lignesR, "      "), 22, { Position = v2(960, 862), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(1700, 30), TextColor3 = K.C.orClair })
	end
	-- (D-58) nouvelle difficulte debloquee par cette victoire : courte ceremonie, puis rappel discret sous le titre ;
	-- la carte s'ouvrira avec son animation au prochain passage par le menu
	local iDeb = tonumber(d.debloquee)
	local DDeb = iDeb and cfg.DIFFICULTES[iDeb]
	if DDeb then
		attenteDeblocage = iDeb
		local nbNouvelles = #(d.nouvelles or {})
		local depart = 1.5 + 0.35 * nbNouvelles
		local voile = K.cadre(f, { Size = v2(1920, 1080), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, ZIndex = 40 })
		local rayon = K.losange(f, 520, v2(960, 520), K.C.or_, { BackgroundTransparency = 1, ZIndex = 41 })
		K.or_(rayon, 45)
		local pc = K.panneau(f, v2(960, 520), v2(780, 300), { AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 42, Visible = false, BackgroundTransparency = 0 })
		for _, o in ipairs(pc:GetDescendants()) do if o:IsA("GuiObject") then o.ZIndex = 42 end end
		local spc = K.new("UIScale", { Scale = 0.6 }, pc)
		local t1 = K.texte(pc, "NOUVELLE DIFFICULTÉ", 28, { Position = v2(390, 120), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(700, 34), TextColor3 = Color3.new(1, 1, 1), ZIndex = 43 })
		K.or_(t1)
		local t2 = K.texte(pc, DDeb.nom, 78, { Position = v2(390, 184), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(700, 86), TextColor3 = DDeb.couleur, ZIndex = 43 })
		K.contour(t2, Color3.fromRGB(10, 4, 20), 2.5)
		K.texte(pc, "débloquée pour toujours", 22, { Position = v2(390, 252), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(700, 28), TextColor3 = K.C.rose, FontFace = K.POLICE_FINE, ZIndex = 43 })
		local cd = cadenas(pc, v2(390, 52), 44, 0.9)
		task.delay(depart, function()
			if not f.Parent then return end
			pc.Visible = true
			K.tween(voile, 0.35, { BackgroundTransparency = 0.45 })
			K.tween(spc, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
			K.tween(rayon, 0.5, { BackgroundTransparency = 0.82 })
			K.tween(rayon, 3.2, { Rotation = 135 }, Enum.EasingStyle.Linear)
			task.delay(0.45, function() if f.Parent then ouvrirCadenas(cd, pc, v2(390, 52), 45) end end)
		end)
		task.delay(depart + 3.0, function()
			if not f.Parent then return end
			K.tween(voile, 0.4, { BackgroundTransparency = 1 })
			K.tween(rayon, 0.4, { BackgroundTransparency = 1 })
			K.tween(spc, 0.35, { Scale = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
			task.delay(0.36, function()
				if not f.Parent then return end
				pc:Destroy(); voile:Destroy(); rayon:Destroy()
				-- rappel permanent sur le bilan
				local pil = K.cadre(f, { Position = v2(470, 226), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(540, 40), BackgroundColor3 = Color3.fromRGB(30, 6, 16) })
				K.coins(pil, 20)
				K.or_(K.trait(pil, K.C.or_, 2, 0), 0)
				local tp = K.texte(pil, "◆  DIFFICULTÉ " .. DDeb.nom .. " DÉBLOQUÉE  ◆", 20, { Size = UDim2.fromScale(1, 1), TextColor3 = Color3.new(1, 1, 1) })
				K.or_(tp)
				local sp = K.new("UIScale", { Scale = 0.6 }, pil)
				K.tween(sp, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
			end)
		end)
	end
	local bRe = K.bouton(f, "REJOUER", v2(770, 918), v2(380, 86), "or")
	local bMenu = K.bouton(f, "MENU", v2(420, 926), v2(300, 70), "sombre")
	local bQuit = K.bouton(f, "QUITTER", v2(1200, 926), v2(300, 70), "sombre")
	bRe.MouseButton1Click:Connect(function() commencerPartie(diffChoisie) end)
	bMenu.MouseButton1Click:Connect(function() etat = "menu"; viderEcran(ecranResultats); construireMenu(); bindMenu("menu") end)
	bQuit.MouseButton1Click:Connect(function() fermerTout(true) end)
	K.texte(f, (appareil == "manette") and "A : rejouer   ·   X : menu   ·   B : quitter" or ((appareil == "tactile") and "" or "Entrée : rejouer   ·   M : menu   ·   Retour arrière : quitter"), 20, { Position = v2(960, 1040), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(1400, 26), TextColor3 = K.C.gris, FontFace = K.POLICE_FINE })
	if appareil == "manette" then GuiService.SelectedObject = bRe end
	bindMenu("resultats")
	f.Position = v2(0, 30)
	K.tween(f, 0.35, { Position = v2(0, 0) })
end

-- ================= TUTORIEL =================
-- (D-66) activite reelle pendant un tutoriel en mode "tutoriel" du serveur : touche, clic, toucher ou molette
-- (jamais un simple mouvement de souris), signalee au plus toutes les 20 s. Le serveur ne repousse que la limite
-- d'inactivite : la duree totale ne change pas.
local derniereActiviteTuto = 0
local function activiteTuto()
	if etat ~= "tuto" or not cfg or not cfg.TUTO_INACTIF then return end
	local t = os.clock()
	if t - derniereActiviteTuto < 20 then return end
	derniereActiviteTuto = t
	task.spawn(function() pcall(function() RF:InvokeServer("tutoActivite") end) end)
end
UIS.InputBegan:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.MouseMovement then activiteTuto() end
end)
UIS.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseWheel or input.UserInputType == Enum.UserInputType.Touch then activiteTuto() end
end)

local ETAPES = {
	{ titre = "LES IMPULSIONS", texte = "Les impulsions glissent vers le cristal. Appuie sur la bonne facette quand elles touchent l'anneau doré.",
		liste = { { t = 0, f = 1 }, { t = 1.3, f = 2 }, { t = 2.6, f = 3 }, { t = 3.9, f = 4 } }, ok = function(m) return m.tutoReussites >= 3 end },
	{ titre = "IMPULSIONS DOUBLES", texte = "Reliées par un fil d'or : appuie sur les deux facettes en même temps.",
		liste = { { t = 0, f = 1, g = 1 }, { t = 0, f = 3, g = 1 }, { t = 1.6, f = 2, g = 2 }, { t = 1.6, f = 4, g = 2 } }, ok = function(m) return m.tutoReussites >= 2 end },
	{ titre = "IMPULSIONS À MAINTENIR", texte = "Garde la facette enfoncée jusqu'au bout de la traînée lumineuse, puis relâche.",
		liste = { { t = 0, f = 2, k = "m", d = 1.4 }, { t = 2.4, f = 4, k = "m", d = 1.4 } }, ok = function(m) return m.tutoQueues >= 1 end },
	{ titre = "IMPULSIONS NOIRES", texte = "Les impulsions noires sont des pièges : ne les touche surtout pas !",
		liste = { { t = 0, f = 1, k = "n" }, { t = 1.2, f = 3 }, { t = 2.2, f = 2, k = "n" }, { t = 2.2, f = 4, g = 9 }, { t = 3.4, f = 4, k = "n" } }, ok = function(m) return m.tutoNoires == 0 end },
	{ titre = "COMBOS ET MULTIPLICATEURS", texte = "Enchaîne les réussites : à 10, 25, 50 et 100 de combo, tes points sont multipliés jusqu'à ×5. Parfait, Bien ou Juste selon ta précision.",
		liste = { { t = 0, f = 1 }, { t = 0.6, f = 2 }, { t = 1.2, f = 3 }, { t = 1.8, f = 4 }, { t = 2.4, f = 1 }, { t = 3.0, f = 3 } }, ok = function() return true end },
}

lancerTutoriel = function(premier)
	if etat ~= "menu" then return end
	etat = "tuto"
	bindMenu(nil)
	viderEcran(ecranMenu); ecranMenu = nil
	if JEUX[jeuId].moteur.TUTORIEL_PROPRE then
		-- tutoriel propre au jeu (ex. Ruby Prism : petites enigmes guidees, sans enjeu)
		local e = { passer = false }
		ecranTuto = e
		moteur = JEUX[jeuId].moteur.new(racine, appareil)
		moteur.surQuitter = function() e.passer = true end
		local bPasser = K.bouton(moteur.scene, "PASSER", v2(1700, 30), v2(190, 52), "sombre")
		bPasser.ZIndex = 60
		bPasser.MouseButton1Click:Connect(function() e.passer = true end)
		-- (D-66) mode "tutoriel" du menu cote serveur (jeux qui declarent TUTO_INACTIF) : le serveur garde la borne
		-- pendant le tutoriel, avec ses propres delais ; l'activite reelle du joueur est signalee (au plus toutes les 20 s)
		if cfg.TUTO_INACTIF then
			derniereActiviteTuto = os.clock()
			task.spawn(function() pcall(function() RF:InvokeServer("tutoDebut") end) end)
		end
		-- rappel(passe, suite) : suite = "jouer" -> vraie partie de la difficulte CONFIG.TUTO_JOUER_DIRECT (option, D-66),
		-- lancee par la demande habituelle (le serveur refait tous ses controles) ; sinon retour au menu, comme avant
		moteur:LancerTutoriel(e, function(passe, suite)
			pcall(function() RF:InvokeServer("tuto") end)
			if profil then profil.tuto = true end
			arreterMoteur()
			ecranTuto = nil
			if etat == "tuto" then
				etat = "menu"
				construireMenu()
				bindMenu("menu")
				local direct = suite == "jouer" and tonumber(cfg.TUTO_JOUER_DIRECT)
				if direct and cfg.DIFFICULTES[direct] then commencerPartie(direct)
				elseif not passe then avis("Tutoriel terminé : à toi de jouer !") end
			end
		end)
		return
	end
	local e = { passer = false }
	ecranTuto = e
	moteur = JEUX[jeuId].moteur.new(racine, appareil)
	for _, o in ipairs(moteur.scene:GetChildren()) do
		if o:IsA("GuiObject") and o.Position == v2(110, 300) then o.Visible = false end
	end
	local cadre = K.panneau(moteur.scene, v2(110, 300), v2(390, 540), { ZIndex = 55 })
	e.cadre = cadre
	for _, d in ipairs(cadre:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = 55 end end
	local tEtape = K.texte(cadre, "", 19, { Position = v2(28, 28), Size = v2(334, 48), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, TextColor3 = K.C.rose, ZIndex = 56, FontFace = K.POLICE_FINE })
	local tTitre = K.texte(cadre, "", 30, { Position = v2(28, 86), Size = v2(334, 80), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, TextColor3 = Color3.new(1, 1, 1), ZIndex = 56 })
	K.or_(tTitre)
	K.cadre(cadre, { Position = v2(28, 176), Size = v2(334, 2), BackgroundColor3 = K.C.or_, BackgroundTransparency = 0.5, ZIndex = 56 })
	local tTexte = K.texte(cadre, "", 23, { Position = v2(28, 196), Size = v2(334, 320), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, ZIndex = 56, FontFace = K.POLICE_FINE })
	local bPasser = K.bouton(moteur.scene, "PASSER", v2(1700, 30), v2(190, 52), "sombre")
	bPasser.ZIndex = 60
	bPasser.MouseButton1Click:Connect(function() e.passer = true end)
	moteur.info = { t0 = workspace:GetServerTimeNow(), bpm = 80, approche = 2, fen = { 0.07, 0.12, 0.18 }, finPrevue = workspace:GetServerTimeNow() + 1e6, diff = 1 }
	moteur.badge.Text = "TUTORIEL   ·   sans enjeu"
	moteur.actif = true
	moteur.local_ = true
	moteur.connexion = RunService.RenderStepped:Connect(function(dt) moteur:maj(dt) end)
	zone.Visible = true
	activerTouchesJeu(true)
	local moteurTuto = moteur
	task.spawn(function()
		for i, et in ipairs(ETAPES) do
			if e.passer then break end
			for essai = 1, 3 do
				if e.passer then break end
				tEtape.Text = "TUTORIEL  ·  ÉTAPE " .. i .. " / " .. #ETAPES .. ((essai > 1) and "\non recommence !" or "")
				tTitre.Text = et.titre
				tTexte.Text = et.texte
				task.wait(1.4)
				-- ecran ferme ou remplace pendant l'attente (joueur eloigne, autre borne) : tutoriel interrompu sans erreur
				if moteur ~= moteurTuto then return end
				local fin = moteur:SequenceLocale(et.liste, 2.0)
				while workspace:GetServerTimeNow() < fin + 0.3 and not e.passer do task.wait(0.1) end
				if moteur ~= moteurTuto then return end
				if et.ok(moteur) then
					moteur:afficherJuge("parfait")
					moteur.txtJuge.Text = "BRAVO !"
					K.son(nil, 0.4, 1.5)
					task.wait(0.9)
					break
				end
			end
		end
		pcall(function() RF:InvokeServer("tuto") end)
		if profil then profil.tuto = true end
		arreterMoteur()
		ecranTuto = nil
		if etat == "tuto" then
			etat = "menu"
			construireMenu()
			bindMenu("menu")
			if not e.passer then avis("Tutoriel terminé : à toi de jouer !") end
		end
	end)
end

-- ================= OUVERTURE / FERMETURE =================
fermerTout = function(demander)
	if etat == "ferme" then return end
	local etaitJeu = etat == "jeu"
	etat = "ferme"
	arreterMoteur()
	if ecranRegles then pcall(ecranRegles.Fermer); ecranRegles = nil end -- (D-66)
	bindMenu(nil)
	viderEcran(ecranMenu); ecranMenu = nil
	viderEcran(ecranResultats); ecranResultats = nil
	if ecranTuto then ecranTuto.passer = true end
	gui.Enabled = false
	zone.Visible = false
	bloquerPersonnage(false)
	GuiService.SelectedObject = nil
	if demander then task.spawn(function() pcall(function() RF:InvokeServer("fermer") end) end) end
end

local function ouvrir(d)
	if not JEUX[d.jeu] then return end
	-- (01/12/2026) une ouverture recue alors qu'un ecran est deja actif le ferme d'abord : jamais deux moteurs en parallele
	if etat ~= "ferme" then fermerTout(false) end
	jeuId = d.jeu
	cfg = JEUX[jeuId].config
	profil = d.profil
	appareil = detecterAppareil()
	gui.Enabled = true
	ajuster()
	bloquerPersonnage(true)
	etat = "menu"
	K.son(JEUX[jeuId].moteur.SONS.souffle, 0.3, 1)
	if profil and not profil.tuto then
		lancerTutoriel(true)
	else
		construireMenu()
		bindMenu("menu")
	end
end

RE_Etat.OnClientEvent:Connect(function(d)
	if type(d) ~= "table" then return end
	local t = d.type
	if t == "ouvrir" then ouvrir(d)
	elseif t == "fermer" then if etat ~= "ferme" then
			local c = cfg
			fermerTout(false)
			if d.raison == "loin" then avis("Tu t'es éloigné de la borne.")
			-- (D-66) fermetures du mode tutoriel (delais du serveur)
			elseif d.raison == "tuto_inactif" then avis("Tutoriel fermé après " .. math.floor((tonumber(c and c.TUTO_INACTIF) or 300) / 60) .. " minutes sans activité. La borne est libérée.")
			elseif d.raison == "tuto_duree" then avis("Tutoriel fermé : durée maximale de " .. math.floor((tonumber(c and c.TUTO_MAX) or 1800) / 60) .. " minutes atteinte.") end
		end
	elseif t == "refus" then
		if d.raison == "acces" then avis(d.texte or ("Accès réservé au " .. (d.salon or "salon") .. " : niveau " .. d.niveau .. " ou un Prestige requis."))
		elseif d.raison == "occupee" then avis("Cette borne est occupée. Essaie l'autre borne du salon.")
		elseif d.raison == "etoiles" then avis("Le Cœur de Rubis sommeille : " .. tostring(d.etoiles or 0) .. " / 15 étoiles. Obtiens les 15 étoiles du salon pour l'éveiller.") end
	elseif t == "fin" then
		if etat == "jeu" then afficherResultats(d) end
	elseif t == "j" then if moteur and etat == "jeu" and d.sid == sessionId then moteur:SurJuge(d) end
	elseif t == "vide" then if moteur and etat == "jeu" and d.sid == sessionId then moteur:SurVide(d) end
	elseif t == "notes" then if moteur and etat == "jeu" and d.sid == sessionId then moteur:AjouterNotes(d.liste) end
	elseif t == "prism" or t == "enigme" or t == "cc" or t == "manche" or t == "epreuve" or t == "tactics" or t == "azure" then if moteur and moteur.SurMessage and etat == "jeu" and d.sid == sessionId then task.spawn(moteur.SurMessage, moteur, d) end
	elseif t == "salon" then
		_G.APDonneesSalon = d.jeux
		if majPanneaux then majPanneaux() end
	elseif t == "classement" then
		_G.APClassement = d.top
		if majPanneaux then majPanneaux() end
	end
end)

player.CharacterAdded:Connect(function() if etat ~= "ferme" then fermerTout(false) end end)
if RunService:IsStudio() then
	-- passerelle de TEST (Studio uniquement) : permet de piloter les ecrans depuis les outils de test
	local bf = Instance.new("BindableFunction")
	bf.Name = "APTest"
	bf.Parent = script
	bf.OnInvoke = function(cmd, a)
		-- epreuve finale : les commandes de jeu visent le jeu de la phase en cours
		local enveloppe = moteur
		local moteur = (moteur and moteur.sous) or moteur
		if cmd == "epEtat" then
			if not enveloppe or not enveloppe.etatEpreuve then return nil end
			return enveloppe:etatEpreuve()
		end
		if cmd == "etat" then return etat end
		if cmd == "reglesMenu" then return ecranRegles ~= nil end -- (D-66)
		if cmd == "echelle" then
			if a then echelle.Scale = a; local c = a < 0.55; if c ~= compact then compact = c; for _, o in ipairs(racine:GetDescendants()) do if compact then agrandir(o) elseif o:GetAttribute("APTaille") then o.TextSize = o:GetAttribute("APTaille"); o:SetAttribute("APTaille", nil) end end end
			else ajuster() end
			return echelle.Scale
		end
		if cmd == "zone" then return compteurZone end
		if cmd == "facetteEcran" then return facetteEcran(a) end
		if cmd == "centre" then return racine.AbsolutePosition + Vector2.new(960, 585) * echelle.Scale end
		if cmd == "notes" then
			local l = {}
			if moteur then for _, n in ipairs(moteur.notes) do l[#l + 1] = { id = n.id, t = n.t, f = n.f, k = n.k, fin = n.fin } end end
			return l
		end
		if cmd == "appui" then if moteur then moteur:Appui(a) end return true end
		if cmd == "relache" then if moteur then moteur:Relache(a) end return true end
		if cmd == "passer" then if ecranTuto then ecranTuto.passer = true end return true end
		if cmd == "jouer" then task.spawn(commencerPartie, a) return true end
		if cmd == "menu" then if etat == "resultats" then etat = "menu"; viderEcran(ecranResultats); construireMenu(); bindMenu("menu") end return true end
		if cmd == "difficulte" then diffChoisie = a; majSelectionMenu() return true end
		-- (D-58) lecture de la progression affichee ; "jouerBrut" envoie la demande au serveur SANS le controle du client
		if cmd == "progression" then
			local cartes = {}
			for i, c in ipairs(ecranMenu and ecranMenu.cartes or {}) do cartes[i] = { verrou = c.verrou ~= nil, selectionnable = c.o.Selectable } end
			return { ouvertes = profil and profil.ouvertes, cartes = cartes, attente = attenteDeblocage, choisie = diffChoisie, etat = etat }
		end
		if cmd == "jouerBrut" then return RF:InvokeServer("commencer", a) end
		-- (K-29) animations de lettre en cours ; apercu du dernier bilan avec une autre lettre (affichage local seulement, rien n'est envoye)
		if cmd == "noteAnim" then return animNotesActives end
		if cmd == "bilanNote" then
			if not dernierBilan or etat ~= "resultats" then return false end
			local d = table.clone(dernierBilan)
			d.res = table.clone(dernierBilan.res); d.res.note = a
			d.debloquee = nil; d.nouvelles = {}; d.recompenses = {}
			afficherResultats(d)
			return true
		end
		if cmd == "fermer" then fermerTout(true) return true end
		if cmd == "tuto" then task.spawn(lancerTutoriel, false) return true end
		if cmd == "hud" then return moteur and { score = moteur.score, combo = moteur.combo, prec = moteur.prec, c = moteur.c } end
		-- Ruby Prism
		if cmd == "prismEtat" then
			if not (moteur and moteur.p and moteur.p.elements) then return nil end
			local els = {}
			for i, e in ipairs(moteur.p.elements) do els[i] = { t = e.t, x = e.x, y = e.y, d = e.d, c = e.c, o = e.o, m = e.m } end
			local etat = {}
			for i = 1, #moteur.p.elements do etat[i] = moteur.etat[i] or -1 end
			return { n = moteur.n, elements = els, etat = etat, coups = moteur.coups, par = moteur.par, resolu = moteur.trace and moteur.trace.resolu, ok = moteur.trace and moteur.trace.cristauxOk,
				total = moteur.trace and moteur.trace.cristaux, numero = moteur.numero, celebre = moteur.celebre, phase = moteur.phase, curseur = moteur.curseur }
		end
		if cmd == "prismTourner" then if moteur and moteur.tourner then moteur:tourner(a) end return true end
		if cmd == "prismCase" then if moteur and moteur.actionCase then moteur:actionCase(a[1], a[2]) end return true end
		if cmd == "prismAnnuler" then if moteur and moteur.annuler then moteur:annuler() end return true end
		if cmd == "prismRecommencer" then if moteur and moteur.recommencer then moteur:recommencer() end return true end
		-- Crimson Code
		if cmd == "ccEtat" then
			if not (moteur and moteur.manche) then return nil end
			return { phase = moteur.phaseClient, pos = moteur.pos, nb = moteur.nb, numero = moteur.numero, total = moteur.total, vies = moteur.vies, score = moteur.score,
				precision = moteur.precision, verrou = moteur.verrou, apres = moteur.apresLocal, attendu = moteur.attenduLocal, taille = moteur.taille, erreurs = moteur.erreurs }
		end
		if cmd == "ccToucher" then if moteur and moteur.toucher then moteur:toucher(a) end return true end
		if cmd == "ccCaseEcran" then if moteur and moteur.caseSous then return moteur:caseSous(a) end return nil end
		if cmd == "prismEcran" then if moteur and moteur.caseEcran then return { moteur:caseEcran(a) } end return nil end
	end
end

-- poussiere doree
RunService.RenderStepped:Connect(function(dt)
	if not gui.Enabled then return end
	for _, g in ipairs(grains) do
		g.y -= g.v * dt
		g.a += dt
		if g.y < -0.02 then g.y = 1.02; g.x = math.random() end
		g.o.Position = UDim2.fromScale(g.x + math.sin(g.a) * 0.01, g.y)
	end
end)

-- ================= PANNEAUX DU SALON (affichage pour ce joueur seulement) =================
function majPanneaux()
	local gc = workspace:FindFirstChild("GrandCasino")
	local rubis = gc and gc:FindFirstChild("AilePrestige") and gc.AilePrestige:FindFirstChild("Salons") and gc.AilePrestige.Salons:FindFirstChild("Rubis")
	if not rubis then return end
	local jeux = _G.APDonneesSalon or {}
	local rp = jeux.RubyPulse
	local function etoiles(p) local s = "" for i = 1, 5 do s ..= (p and p.etoiles and p.etoiles[i]) and "★" or "☆"; if i < 5 then s ..= " " end end return s end
	local function nb(p) local n = 0 for i = 1, 5 do if p and p.etoiles and p.etoiles[i] then n += 1 end end return n end
	-- panneau de progression
	local pan = rubis:FindFirstChild("Sanctuaire") and rubis.Sanctuaire:FindFirstChild("PanneauProgression")
	local sg = pan and pan:FindFirstChild("Panneau") and pan.Panneau:FindFirstChild("Progression")
	if sg then
		if sg:FindFirstChild("EtoilesPulse") then sg.EtoilesPulse.Text = etoiles(rp) end
		local total = 0
		for _, p in pairs(jeux) do total += nb(p) end
		if sg:FindFirstChild("Total") then sg.Total.Text = total .. " / 15 ★" end
	end
	-- tableau "tes records"
	local tr = rubis:FindFirstChild("Records") and rubis.Records:FindFirstChild("TesRecords")
	local aff = tr and tr:FindFirstChild("Tableau") and tr.Tableau:FindFirstChild("Affichage")
	if aff and rp then
		local best = 0
		for _, r in pairs(rp.records or {}) do best = math.max(best, r.score or 0) end
		if aff:FindFirstChild("Record_1") then aff.Record_1.Text = best > 0 and K.milliers(best) or "—" end
		if aff:FindFirstChild("Etoiles_1") then aff.Etoiles_1.Text = etoiles(rp):gsub(" ", "") end
	end
	-- meilleurs du salon (Ruby Pulse pour l'instant)
	local ms = rubis:FindFirstChild("Records") and rubis.Records:FindFirstChild("MeilleursDuSalon")
	local aff2 = ms and ms:FindFirstChild("Tableau") and ms.Tableau:FindFirstChild("Affichage")
	-- les meilleurs scores alternent entre les jeux du salon
	local cles = { "RubyPulse", "RubyPrism", "CrimsonCode", "EpreuveRubis" }
	local cle = cles[math.floor(os.time() / 8) % 4 + 1]

	local top = _G.APClassement and (_G.APClassement[cle] or _G.APClassement.RubyPulse)
	if not (_G.APClassement and _G.APClassement[cle]) then cle = "RubyPulse" end
	if aff2 and top then
		for _, l in ipairs(aff2:GetChildren()) do
			if l:IsA("TextLabel") and (l.Name == "TitreJeu" or l.Text:find("RUBY PULSE   ·")) then
				l.Name = "TitreJeu"
				l.Text = (({ RubyPrism = "RUBY PRISM", CrimsonCode = "CRIMSON CODE", EpreuveRubis = "CŒUR DE RUBIS" })[cle] or "RUBY PULSE") .. ((cle == "EpreuveRubis") and "  —  MEILLEURS TEMPS" or "  —  MEILLEURS SCORES")
			end
		end
		for i = 1, 5 do
			local e = top[i]
			if aff2:FindFirstChild("Nom_" .. i) then aff2["Nom_" .. i].Text = e and e.nom or "—" end
			if aff2:FindFirstChild("Score_" .. i) then
				local cE = JEUX.EpreuveRubis.config
				aff2["Score_" .. i].Text = e and ((cle == "EpreuveRubis") and cE.Temps(cE.TempsClassement(e.score)) or K.milliers(e.score)) or "—"
			end
		end
	end
	-- Ruby Prism : progression, records, vitrine, ecrans des bornes
	local rpr = jeux.RubyPrism
	if sg and sg:FindFirstChild("EtoilesPrism") then sg.EtoilesPrism.Text = etoiles(rpr) end
	if aff and rpr then
		local best = 0
		for _, r in pairs(rpr.records or {}) do best = math.max(best, r.score or 0) end
		if aff:FindFirstChild("Record_2") then aff.Record_2.Text = best > 0 and K.milliers(best) or "—" end
		if aff:FindFirstChild("Etoiles_2") then aff.Etoiles_2.Text = (etoiles(rpr):gsub(" ", "")) end
	end
	local vp = rubis:FindFirstChild("Vitrines") and rubis.Vitrines:FindFirstChild("Vitrine_TropheeRubyPrism")
	local plp = vp and vp:FindFirstChild("Plaque") and vp.Plaque:FindFirstChildWhichIsA("SurfaceGui")
	if plp and rpr then
		local labels = {}
		for _, l in ipairs(plp:GetChildren()) do if l:IsA("TextLabel") then labels[#labels + 1] = l end end
		if labels[2] then
			local obtenu = nb(rpr) >= 5
			labels[2].Text = obtenu and "OBTENU  ✓" or ("5 ★ RUBY PRISM  ·  " .. nb(rpr) .. " / 5")
			labels[2].TextColor3 = obtenu and Color3.fromRGB(255, 214, 140) or Color3.fromRGB(255, 160, 175)
		end
	end
	local stP = rubis:FindFirstChild("Stations")
	if stP and rpr then
		for _, m in ipairs(stP:GetChildren()) do
			if m:GetAttribute("Jeu") == "RUBY_PRISM" then
				local ec = m:FindFirstChild("Ecran")
				local s = ec and ec:FindFirstChild("EcranAccueil")
				if s then
					local labels = {}
					for _, l in ipairs(s:GetChildren()) do if l:IsA("TextLabel") then labels[#labels + 1] = l end end
					if labels[2] then labels[2].Text = etoiles(rpr) end
				end
				local pl = m:FindFirstChild("Plaque")
				local s2 = pl and pl:FindFirstChildWhichIsA("SurfaceGui")
				if s2 then
					local labels = {}
					for _, l in ipairs(s2:GetChildren()) do if l:IsA("TextLabel") then labels[#labels + 1] = l end end
					if labels[2] then labels[2].Text = etoiles(rpr) end
				end
			end
		end
	end
	-- Crimson Code : progression, records, vitrine, ecrans des bornes
	local rcc = jeux.CrimsonCode
	if sg and sg:FindFirstChild("EtoilesCode") then sg.EtoilesCode.Text = etoiles(rcc) end
	if aff and rcc then
		local best = 0
		for _, r in pairs(rcc.records or {}) do best = math.max(best, r.score or 0) end
		if aff:FindFirstChild("Record_3") then aff.Record_3.Text = best > 0 and K.milliers(best) or "—" end
		if aff:FindFirstChild("Etoiles_3") then aff.Etoiles_3.Text = (etoiles(rcc):gsub(" ", "")) end
	end
	local vcc = rubis:FindFirstChild("Vitrines") and rubis.Vitrines:FindFirstChild("Vitrine_TropheeCrimsonCode")
	local plcc = vcc and vcc:FindFirstChild("Plaque") and vcc.Plaque:FindFirstChildWhichIsA("SurfaceGui")
	if plcc and rcc then
		local labels = {}
		for _, l in ipairs(plcc:GetChildren()) do if l:IsA("TextLabel") then labels[#labels + 1] = l end end
		if labels[2] then
			local obtenu = nb(rcc) >= 5
			labels[2].Text = obtenu and "OBTENU  ✓" or ("5 ★ CRIMSON CODE  ·  " .. nb(rcc) .. " / 5")
			labels[2].TextColor3 = obtenu and Color3.fromRGB(255, 214, 140) or Color3.fromRGB(255, 160, 175)
		end
	end
	if stP and rcc then
		for _, m in ipairs(stP:GetChildren()) do
			if m:GetAttribute("Jeu") == "CRIMSON_CODE" then
				local ec = m:FindFirstChild("Ecran")
				local s = ec and ec:FindFirstChild("EcranAccueil")
				if s then
					local labels = {}
					for _, l in ipairs(s:GetChildren()) do if l:IsA("TextLabel") then labels[#labels + 1] = l end end
					if labels[2] then labels[2].Text = etoiles(rcc) end
				end
			end
		end
	end
	-- Salon Rubis : progression generale, objectifs, sanctuaire et epreuve finale (attributs propres a ce joueur)
	if sg then
		local det = {}
		for n in tostring(player:GetAttribute("RubisDetail") or "0,0,0"):gmatch("%d+") do det[#det + 1] = tonumber(n) end
		local total = player:GetAttribute("RubisEtoiles") or 0
		if sg:FindFirstChild("Total") then sg.Total.Text = total .. " / 15 ★" end
		local cfgs = { JEUX.RubyPulse.config, JEUX.RubyPrism.config, JEUX.CrimsonCode.config }
		local cles3 = { "RubyPulse", "RubyPrism", "CrimsonCode" }
		for i, nom in ipairs({ "ObjectifPulse", "ObjectifPrism", "ObjectifCode" }) do
			local l = sg:FindFirstChild(nom)
			if l then
				local p = jeux[cles3[i]]
				local prochaine
				for k, E in ipairs(cfgs[i].ETOILES) do if not (p and p.etoiles and p.etoiles[k]) then prochaine = E.texte break end end
				l.Text = prochaine and ("Prochaine étoile :\n" .. prochaine) or "5 étoiles  ✓"
				l.TextColor3 = prochaine and Color3.fromRGB(255, 175, 190) or Color3.fromRGB(255, 214, 140)
			end
		end
		local eveil = player:GetAttribute("RubisEveil") == true
		local maitre = player:GetAttribute("RubisMaitre") == true
		if sg:FindFirstChild("EtatSanctuaire") then
			local reste = math.max(0, 15 - total)
			sg.EtatSanctuaire.Text = eveil and "LE CŒUR DE RUBIS EST ÉVEILLÉ" or ("SANCTUAIRE SCELLÉ   ·   encore " .. reste .. " étoile" .. (reste > 1 and "s" or ""))
			sg.EtatSanctuaire.TextColor3 = eveil and Color3.fromRGB(255, 214, 140) or Color3.fromRGB(255, 120, 140)
		end
		if sg:FindFirstChild("EtatEpreuve") then
			local mt = player:GetAttribute("RubisMeilleurTemps")
			local cE = JEUX.EpreuveRubis.config
			if maitre then
				local v = player:GetAttribute("RubisVictoires") or 1
				sg.EtatEpreuve.Text = "Épreuve finale : RÉUSSIE  ✓   ·   " .. v .. " victoire" .. (v > 1 and "s" or "") .. (mt and ("   ·   record " .. cE.Temps(mt)) or "")
			elseif eveil then sg.EtatEpreuve.Text = "Épreuve finale : accessible   ·   franchis le voile du sanctuaire"
			else sg.EtatEpreuve.Text = "Épreuve finale : verrouillée   ·   15 étoiles requises" end
		end
	end
	if aff then
		local mt = player:GetAttribute("RubisMeilleurTemps")
		if aff:FindFirstChild("Record_4") then aff.Record_4.Text = mt and JEUX.EpreuveRubis.config.Temps(mt) or "—" end
		if aff:FindFirstChild("Etoiles_4") then aff.Etoiles_4.Text = (player:GetAttribute("RubisMaitre") and "MAÎTRE ✓") or "—" end
	end
	-- vitrine du trophee Ruby Pulse : etat propre a ce joueur
	local vt = rubis:FindFirstChild("Vitrines") and rubis.Vitrines:FindFirstChild("Vitrine_TropheeRubyPulse")
	local plq = vt and vt:FindFirstChild("Plaque") and vt.Plaque:FindFirstChildWhichIsA("SurfaceGui")
	if plq and rp then
		local labels = {}
		for _, l in ipairs(plq:GetChildren()) do if l:IsA("TextLabel") then labels[#labels + 1] = l end end
		if labels[2] then
			local obtenu = nb(rp) >= 5
			labels[2].Text = obtenu and "OBTENU  ✓" or ("5 ★ RUBY PULSE  ·  " .. nb(rp) .. " / 5")
			labels[2].TextColor3 = obtenu and Color3.fromRGB(255, 214, 140) or Color3.fromRGB(255, 160, 175)
		end
	end
	-- etoiles sur les ecrans des bornes Ruby Pulse
	local st = rubis:FindFirstChild("Stations")
	if st and rp then
		for _, m in ipairs(st:GetChildren()) do
			if m:GetAttribute("Jeu") == "RUBY_PULSE" then
				local ec = m:FindFirstChild("Ecran")
				local s = ec and ec:FindFirstChild("EcranAccueil")
				if s then
					local labels = {}
					for _, l in ipairs(s:GetChildren()) do if l:IsA("TextLabel") then labels[#labels + 1] = l end end
					if labels[2] then labels[2].Text = etoiles(rp) end
				end
			end
		end
	end
end
-- progression du salon : mise a jour immediate quand le serveur change les attributs du joueur
player.AttributeChanged:Connect(function(nom)
	if nom:sub(1, 5) == "Rubis" and _G.APDonneesSalon then pcall(majPanneaux) end
end)
-- les panneaux peuvent arriver plus tard (chargement progressif de la carte)
task.spawn(function()
	task.wait(4)
	pcall(function() RF:InvokeServer("salon") end)
	while true do
		task.wait(6)
		if _G.APDonneesSalon then pcall(majPanneaux) end
	end
end)
