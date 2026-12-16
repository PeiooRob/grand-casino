-- ClientAscenseursCabines (J2 D-77, J3) : partie client des ascenseurs collectifs (option C).
-- J3 : tableau mural propre a chaque joueur (boutons en laiton en relief, etats, conditions de deblocage,
-- annulation, compte a rebours, occupation sur 9 places), panneau compact a l'ecran (souris, toucher, manette),
-- portes animees, indicateurs lumineux (cabine et palier), carillon, moteur discret, confirmation sonore,
-- vibration tres legere (desactivable, coupee si la reduction des mouvements est active),
-- eclairage anticipe du transit (K-54) et une seule invite selon la position (K-53).
-- J4 : etage choisi lisible (chiffre sombre sur champagne clair), textes agrandis pour le telephone, rappel de la
-- destination au toucher, interfaces du casino rangees pendant le panneau (rendues a l'identique), souris liberee
-- en premiere personne, formulations francaises ("retour au hall"), boutons muraux plus faciles a toucher (K-58).
-- Le serveur decide de tout ; ce script affiche et transmet seulement les choix (RE_Choisir).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local SoundService = game:GetService("SoundService")
local ContentProvider = game:GetService("ContentProvider")
local PPS = game:GetService("ProximityPromptService")

local joueur = Players.LocalPlayer
local CFG = require(RS:WaitForChild("AscenseursConfig"))
local CasinoConfig = require(RS:WaitForChild("CasinoConfig"))
local remotes = RS:WaitForChild("AscenseurRemotes")
local RE_Retour = remotes:WaitForChild("Retour")
local RE_Trajet = remotes:WaitForChild("Trajet")
local RE_Choisir = remotes:WaitForChild("Choisir")
local RE_Tableau = remotes:WaitForChild("Tableau")
local GC = workspace:WaitForChild("GrandCasino")
local ASC = GC:WaitForChild("Ascenseurs")
local CAB = GC:WaitForChild("AscenseursCabines")
local JUM = CAB:WaitForChild("Jumelles")
local TRA = CAB:WaitForChild("Transit")
local IND = CAB:WaitForChild("IndicateursPaliers")
local PG = joueur:WaitForChild("PlayerGui")
local NMAX = CFG.NIVEAU_MAX

-- ===== style (Art deco du Grand Casino) =====
local NOIR, NOIR2, NOIR3 = Color3.fromRGB(12, 11, 15), Color3.fromRGB(24, 22, 28), Color3.fromRGB(36, 33, 40)
local LAITON, OR, CHAMPAGNE = Color3.fromRGB(184, 148, 82), Color3.fromRGB(226, 186, 92), Color3.fromRGB(242, 222, 176)
local BLANC, GRIS, GRIS2 = Color3.fromRGB(240, 236, 228), Color3.fromRGB(128, 122, 132), Color3.fromRGB(70, 66, 74)
local AMBRE, ROUGE = Color3.fromRGB(255, 190, 104), Color3.fromRGB(200, 60, 70)
local CHAMPAGNE_CLAIR, ENCRE = Color3.fromRGB(250, 238, 208), Color3.fromRGB(26, 18, 8) -- J4 : etage choisi (contraste > 12:1)
local DECO = Font.new("rbxasset://fonts/families/JosefinSans.json", Enum.FontWeight.Bold)
local TEXTE = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium)
local TEXTE_G = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold)

local function make(classe, props, parent)
	local o = Instance.new(classe)
	for k, v in pairs(props) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end
local function maintenant() return workspace:GetServerTimeNow() end

-- ===== etages : noms, conditions de deblocage, acces du joueur =====
local NOMS, CONDITIONS, ZONE_ETAGE = { [0] = "Hall" }, {}, {}
for _, z in ipairs(CasinoConfig.ZONES) do
	if z.etage and not ZONE_ETAGE[z.etage] then ZONE_ETAGE[z.etage] = z.id end
	if z.etage and z.etage > 0 and not NOMS[z.etage] then
		NOMS[z.etage] = z.nom
		if z.niveau then
			CONDITIONS[z.etage] = ("Niveau %d requis"):format(z.niveau)
		elseif z.prestige then
			CONDITIONS[z.etage] = ("Prestige %d requis"):format(z.prestige)
		end
	end
end
local function nomEtage(n) return NOMS[n] or ("Étage " .. n) end
local function condition(n) return CONDITIONS[n] or "Accès réservé" end
-- J4 : formulations francaises ("au hall", "à l'Arcade", "vers le Diamond Club")
local function lieu(n, prep)
	local base = (n == 0) and "hall" or nomEtage(n)
	local voyelle = string.match(base, "^[AEIOUYaeiouy]") ~= nil
	if prep == "à" then return voyelle and ("à l'" .. base) or ("au " .. base) end
	local art = voyelle and ("l'" .. base) or ("le " .. base)
	return prep and (prep .. " " .. art) or art
end

-- acces publies par le serveur (AscAcces) ; avant la premiere publication : zones deja debloquees
local function acces()
	local a = joueur:GetAttribute("AscAcces")
	local s = {}
	if type(a) == "string" then
		for x in string.gmatch(a, "%d+") do s[tonumber(x)] = true end
		return s
	end
	local total = joueur:GetAttribute("CasinoAccesTotal") == true
	local zones = "," .. tostring(joueur:GetAttribute("CasinoZones") or "") .. ","
	for n = 0, NMAX do
		local id = ZONE_ETAGE[n]
		s[n] = total or id == nil or string.find(zones, "," .. id .. ",", 1, true) ~= nil
	end
	return s
end

local function cabineModele(cle) return cle and JUM:FindFirstChild("Cabine_" .. cle) or nil end
local function transitModele(nom)
	local asc, i = string.match(nom or "", "^(%a+)_(%d+)$")
	return asc and TRA:FindFirstChild(("Transit_%s_%s"):format(asc, i)) or nil
end

-- ===== preferences de session (aucune donnee sauvegardee) =====
local function mouvementsReduits()
	local ok, v = pcall(function() return GuiService.ReducedMotionEnabled end)
	return ok and v == true
end
local vibrationVoulue = true -- le joueur peut la couper dans le panneau
local function vibrationActive() return vibrationVoulue and not mouvementsReduits() end

-- ===== sons (Sound classique, comme le reste du casino ; joues seulement chez ce joueur) =====
local groupe = SoundService:FindFirstChild("AscenseursSons") or make("SoundGroup", { Name = "AscenseursSons", Volume = 1 }, SoundService)
local function creerSon(def, parent)
	return make("Sound", {
		SoundId = def.id, Volume = def.volume, SoundGroup = groupe, PlaybackSpeed = def.vitesse or 1,
		RollOffMode = Enum.RollOffMode.InverseTapered, RollOffMinDistance = 5, RollOffMaxDistance = def.distance or 40,
	}, parent)
end
local function jouer(def, parent)
	if not (parent and parent.Parent) then return end
	local s = creerSon(def, parent)
	if def.debut then s.TimePosition = def.debut end
	s:Play()
	task.delay(def.duree or 4, function()
		if s.Parent then s:Destroy() end
	end)
end
task.spawn(function()
	local l = {}
	for _, def in pairs(CFG.SONS) do table.insert(l, creerSon(def, nil)) end
	pcall(function() ContentProvider:PreloadAsync(l) end)
	for _, s in ipairs(l) do s:Destroy() end
end)

-- ===== bandeau des messages (J2, conserve) =====
local ALERTES = { refus = true, retour = true, portes = true, complet = true, secours = true, inactif = true, differe = true, saturation = true }
local SILENCIEUX = { choix = true, annule = true } -- le tableau les montre deja
local guiMsg = make("ScreenGui", { Name = "AscenseurMessages", ResetOnSpawn = false, DisplayOrder = 46 }, PG)
local cadre = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 140), Size = UDim2.new(0.9, 0, 0, 44),
	BackgroundColor3 = NOIR, BackgroundTransparency = 0.08, Visible = false,
}, guiMsg)
make("UICorner", { CornerRadius = UDim.new(0, 12) }, cadre)
local trait = make("UIStroke", { Color = OR, Thickness = 2 }, cadre)
make("UISizeConstraint", { MaxSize = Vector2.new(460, 44) }, cadre)
local texte = make("TextLabel", {
	BackgroundTransparency = 1, Size = UDim2.new(1, -24, 1, -12), Position = UDim2.fromOffset(12, 6),
	FontFace = TEXTE_G, TextScaled = true, TextColor3 = BLANC, Text = "",
}, cadre)
local jeton, dernierAffiche = 0, 0
local function afficher(t, alerte, duree)
	jeton += 1
	dernierAffiche = os.clock()
	local j = jeton
	texte.Text = t
	trait.Color = alerte and ROUGE or OR
	cadre.Visible = true
	task.delay(duree or 3, function()
		if j == jeton then cadre.Visible = false end
	end)
end
local function effacerMessage() -- J3 : a la mort, aucun message de cabine ne reste a l'ecran
	jeton += 1
	cadre.Visible = false
end

-- ===== etat local =====
local trajet = nil -- { asc, transit, depart, dest, t0, duree, modele, n }
local cabineIci = nil -- modele de la cabine ou se trouve le joueur (position locale, pour les invites)
local panneauOuvert = false
local rafraichir -- declaree plus bas
local majRappel -- J4, declaree plus bas

-- ===== portes animees (acceleration et deceleration), synchronisees sur PortesT (temps serveur) =====
local portes = {} -- [modele] = { m, g, d, gz, dz, s, off, depuis, vers, t0, anime, gDeco, dDeco }
-- J3 : panneaux decoratifs poses sur les vantaux (section 03 bis, CadreVantail) : ils glissent avec leur vantail
-- (deplacement local, purement visuel ; le decor n'est pas modifie dans la place)
local decosVantail = {}
task.spawn(function()
	local h = GC:WaitForChild("HallS03bis", 60) -- diffusion progressive : le dossier peut arriver apres le demarrage du script
	if not h then return end
	local function noter(p) if p:IsA("BasePart") and p.Name == "CadreVantail" then decosVantail[p] = true end end
	h.DescendantAdded:Connect(noter)
	h.DescendantRemoving:Connect(function(p) decosVantail[p] = nil end)
	for _, p in ipairs(h:GetDescendants()) do noter(p) end
end)
local function decoDe(v, zf)
	for p in pairs(decosVantail) do
		local q = p.Position
		if math.abs(q.X - v.Position.X) < 0.05 and math.abs(q.Y - v.Position.Y) < 0.05 and math.abs(q.Z - zf) < 0.05 then return p end
	end
	return nil
end
local function placerPortes(e)
	local zg, zd = e.gz - e.off * e.s, e.dz + e.off * e.s
	e.g.Position = Vector3.new(e.g.Position.X, e.g.Position.Y, zg)
	e.d.Position = Vector3.new(e.d.Position.X, e.d.Position.Y, zd)
	if e.gDeco and e.gDeco.Parent then e.gDeco.Position = Vector3.new(e.gDeco.Position.X, e.gDeco.Position.Y, zg) end
	if e.dDeco and e.dDeco.Parent then e.dDeco.Position = Vector3.new(e.dDeco.Position.X, e.dDeco.Position.Y, zd) end
	-- J3 : dans la poche, les vantaux ouverts restaient visibles a travers les cotes vitres du puits :
	-- ils s'estompent localement en fin de course (collisions et decor de la place inchanges)
	local t = math.clamp((e.off - 1.2) / 1.0, 0, 1)
	for _, v in ipairs({ e.g, e.d, e.gDeco, e.dDeco }) do
		if v and v.Parent then v.LocalTransparencyModifier = t end
	end
end
local function mouvementPortes(e)
	e.depuis = e.off
	e.vers = e.m:GetAttribute("PortesOuvertes") and 2.8 or 0
	e.t0 = e.m:GetAttribute("PortesT") or maintenant()
	if maintenant() - e.t0 > CFG.PORTES_ANIM + 0.5 then e.t0 = maintenant() end -- horodatage d'un mouvement precedent
	e.anime = true
end
local function attacherPortes(m)
	local e = portes[m]
	if e and e.g.Parent and e.d.Parent then
		local avant = (e.gDeco and e.gDeco.Parent and 1 or 0) + (e.dDeco and e.dDeco.Parent and 1 or 0)
		if not (e.gDeco and e.gDeco.Parent) then e.gDeco = decoDe(e.g, e.gz) end
		if not (e.dDeco and e.dDeco.Parent) then e.dDeco = decoDe(e.d, e.dz) end
		if (e.gDeco and 1 or 0) + (e.dDeco and 1 or 0) ~= avant then placerPortes(e) end
		return
	end
	local am = ASC:FindFirstChild("Ascenseur_" .. tostring(m:GetAttribute("Ascenseur")))
	local p = am and am:FindFirstChild("Portes" .. tostring(m:GetAttribute("Niveau")))
	local g, d = p and p:FindFirstChild("VantailG"), p and p:FindFirstChild("VantailD")
	if not (g and d) then return end
	local gz, dz = g:GetAttribute("ZFerme"), d:GetAttribute("ZFerme")
	if not (gz and dz) then return end
	local s = (gz < dz) and 1 or -1
	e = { m = m, g = g, d = d, gz = gz, dz = dz, s = s, off = math.clamp((gz - g.Position.Z) * s, 0, 2.8), gDeco = decoDe(g, gz), dDeco = decoDe(d, dz) }
	portes[m] = e
	mouvementPortes(e)
end

-- ===== indicateurs lumineux (aucun neon : texte ambre sur verre noir) =====
-- J3 : surfaces directement dans PlayerGui (ResetOnSpawn = false) ; un dossier y serait detruit a chaque reapparition
local guiMonde = PG
local function surface(nom, part, face, ppS)
	return make("SurfaceGui", {
		Name = "AscSurf_" .. nom, Adornee = part, Face = face, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = ppS,
		LightInfluence = 0.2, Brightness = 1, ResetOnSpawn = false, MaxDistance = 80, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, guiMonde)
end
local function indicateur(nom, part, face)
	local sg = surface(nom, part, face, 120)
	local fond = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, sg)
	local chiffre = make("TextLabel", {
		Name = "Chiffre", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.34, 0.9),
		BackgroundTransparency = 1, FontFace = DECO, TextScaled = true, TextColor3 = AMBRE, Text = "",
	}, fond)
	local fleche = make("TextLabel", {
		Name = "Fleche", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.2, 0.5), Size = UDim2.fromScale(0.16, 0.7),
		BackgroundTransparency = 1, FontFace = TEXTE_G, TextScaled = true, TextColor3 = AMBRE, Text = "", TextTransparency = 0.1,
	}, fond)
	local fleche2 = fleche:Clone()
	fleche2.Name = "Fleche2"
	fleche2.Position = UDim2.fromScale(0.8, 0.5)
	fleche2.Parent = fond
	return { sg = sg, chiffre = chiffre, fleche = fleche, fleche2 = fleche2 }
end
local function poserIndicateur(ind, chiffre, sens, lueur)
	ind.chiffre.Text = chiffre
	local f = (sens == 1 and "▲") or (sens == -1 and "▼") or ""
	ind.fleche.Text, ind.fleche2.Text = f, f
	local t = lueur and 0 or 0.25
	ind.chiffre.TextTransparency = t
end

local interieurs, paliers = {}, {} -- [modele] = indicateur
local function sensDestinations(m)
	local niv = m:GetAttribute("Niveau")
	local haut, bas = false, false
	for x in string.gmatch(tostring(m:GetAttribute("Destinations") or ""), "%d+") do
		local d = tonumber(x)
		if d > niv then haut = true elseif d < niv then bas = true end
	end
	if haut and not bas then return 1 elseif bas and not haut then return -1 end
	return 0
end

-- ===== tableau mural (SurfaceGui du joueur, pose sur la cabine ou le transit ou il se trouve) =====
local FX_BOUTONS = 0.2
local function ligneY(n) return 0.24 + 0.112 * ((NMAX - n) + 0.5) end
local mur = surface("TableauMural", nil, Enum.NormalId.Front, 160)
mur.MaxDistance = CFG.TABLEAU_DISTANCE
mur.LightInfluence = 0.35
mur.Brightness = 0.8 -- J3 : pas de halo sur les textes (rendu verifie en capture)
mur.Enabled = false
local murFond = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = NOIR, BorderSizePixel = 0 }, mur)
make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(30, 27, 34), Color3.fromRGB(10, 9, 12)) }, murFond)
-- filets Art deco
make("Frame", { Position = UDim2.fromScale(0.06, 0.215), Size = UDim2.new(0.88, 0, 0, 2), BackgroundColor3 = LAITON, BorderSizePixel = 0 }, murFond)
make("Frame", { Position = UDim2.fromScale(0.06, 0.815), Size = UDim2.new(0.88, 0, 0, 2), BackgroundColor3 = LAITON, BorderSizePixel = 0 }, murFond)
local murChiffre = make("TextLabel", {
	Position = UDim2.fromScale(0.08, 0.015), Size = UDim2.fromScale(0.36, 0.13), BackgroundTransparency = 1,
	FontFace = DECO, TextScaled = true, TextColor3 = AMBRE, Text = "0", TextXAlignment = Enum.TextXAlignment.Left,
}, murFond)
local murFleche = make("TextLabel", {
	Position = UDim2.fromScale(0.42, 0.03), Size = UDim2.fromScale(0.16, 0.09), BackgroundTransparency = 1,
	FontFace = TEXTE_G, TextScaled = true, TextColor3 = AMBRE, Text = "",
}, murFond)
local murDepart = make("TextLabel", {
	Position = UDim2.fromScale(0.58, 0.025), Size = UDim2.fromScale(0.36, 0.11), BackgroundTransparency = 1,
	FontFace = DECO, TextScaled = true, TextColor3 = CHAMPAGNE, Text = "", TextXAlignment = Enum.TextXAlignment.Right,
}, murFond)
local murEtat = make("TextLabel", {
	Position = UDim2.fromScale(0.08, 0.15), Size = UDim2.fromScale(0.86, 0.055), BackgroundTransparency = 1,
	FontFace = TEXTE, TextScaled = true, TextColor3 = GRIS, Text = "", TextXAlignment = Enum.TextXAlignment.Left,
}, murFond)
local murLignes = {}
for n = 0, NMAX do
	local y = ligneY(n)
	local nom = make("TextLabel", {
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0.36, y - 0.018), Size = UDim2.fromScale(0.6, 0.05),
		BackgroundTransparency = 1, FontFace = TEXTE_G, TextScaled = true, TextColor3 = BLANC, Text = nomEtage(n),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, murFond)
	local etat = make("TextLabel", {
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0.36, y + 0.026), Size = UDim2.fromScale(0.6, 0.036),
		BackgroundTransparency = 1, FontFace = TEXTE, TextScaled = true, TextColor3 = GRIS, Text = "",
		TextXAlignment = Enum.TextXAlignment.Left,
	}, murFond)
	murLignes[n] = { nom = nom, etat = etat }
end
make("TextLabel", {
	AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0.36, 0.91), Size = UDim2.fromScale(0.3, 0.04),
	BackgroundTransparency = 1, FontFace = TEXTE, TextScaled = true, TextColor3 = GRIS, Text = "Annuler", TextXAlignment = Enum.TextXAlignment.Left,
}, murFond)
-- occupation : 9 places en 3 x 3 (comme dans la cabine)
local murPlaces = {}
for k = 1, 9 do
	local c, l = (k - 1) % 3, (k - 1) // 3
	murPlaces[k] = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.74 + c * 0.075, 0.865 + l * 0.04), Size = UDim2.fromScale(0.045, 0.023),
		BackgroundColor3 = GRIS2, BorderSizePixel = 0,
	}, murFond)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, murPlaces[k])
end

-- boutons en relief : une surface par bouton (disque du cylindre, face Right), cliquable a la souris et au toucher
local boutonsMur = {} -- [n | "annuler"] = { sg, b, chiffre, halo }
local function boutonMur(cle, txt)
	local sg = surface("TableauBouton_" .. tostring(cle), nil, Enum.NormalId.Right, 400)
	sg.MaxDistance = CFG.TABLEAU_DISTANCE
	sg.LightInfluence = 0.3
	sg.Brightness = 0.9
	sg.Enabled = false
	local b = make("TextButton", {
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.8, 0.8),
		BackgroundColor3 = NOIR2, AutoButtonColor = false, Text = "",
	}, sg)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, b)
	local halo = make("UIStroke", { Color = LAITON, Thickness = 3, Transparency = 0.2 }, b)
	local chiffre = make("TextLabel", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, FontFace = DECO, TextScaled = true, TextColor3 = OR, Text = txt,
	}, b)
	make("UIPadding", { PaddingTop = UDim.new(0.18, 0), PaddingBottom = UDim.new(0.12, 0), PaddingLeft = UDim.new(0.2, 0), PaddingRight = UDim.new(0.2, 0) }, chiffre)
	return { sg = sg, b = b, chiffre = chiffre, halo = halo }
end
for n = 0, NMAX do boutonsMur[n] = boutonMur(n, tostring(n)) end
boutonsMur.annuler = boutonMur("annuler", "X") -- "×" absent de la police Art deco

local function adornerMur(m)
	local e = m and m:FindFirstChild("EcranTableau")
	mur.Adornee = e
	mur.Enabled = e ~= nil
	for k, bm in pairs(boutonsMur) do
		local p = m and m:FindFirstChild(k == "annuler" and "BoutonAnnuler" or ("BoutonEtage" .. k))
		bm.sg.Adornee = p
		bm.sg.Enabled = p ~= nil
	end
end

-- ===== panneau compact a l'ecran (ouvert par l'invite ; souris, toucher, manette) =====
local ecran = make("ScreenGui", {
	Name = "AscenseurTableau", ResetOnSpawn = false, DisplayOrder = 47, Enabled = false,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, PG)
local carte = make("Frame", {
	Name = "Carte", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -16), Size = UDim2.fromOffset(384, 240),
	BackgroundColor3 = NOIR, BorderSizePixel = 0,
}, ecran)
make("UICorner", { CornerRadius = UDim.new(0, 14) }, carte)
make("UIStroke", { Color = LAITON, Thickness = 2 }, carte)
make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(30, 27, 34), Color3.fromRGB(12, 11, 15)) }, carte)
local echelle = make("UIScale", { Scale = 1 }, carte)
local titre = make("TextLabel", {
	Position = UDim2.fromOffset(16, 10), Size = UDim2.fromOffset(196, 22), BackgroundTransparency = 1, FontFace = DECO, TextSize = 18,
	TextColor3 = OR, Text = "ASCENSEUR", TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
}, carte)
local compte = make("TextLabel", {
	Position = UDim2.fromOffset(16, 33), Size = UDim2.fromOffset(196, 19), BackgroundTransparency = 1, FontFace = TEXTE_G, TextSize = 15,
	TextColor3 = CHAMPAGNE, Text = "", TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
}, carte)
local function petitBouton(props)
	local b = make("TextButton", props, carte)
	b.BackgroundColor3 = NOIR3
	b.AutoButtonColor = true
	b.FontFace = TEXTE_G
	b.TextColor3 = BLANC
	make("UICorner", { CornerRadius = UDim.new(0, 10) }, b)
	make("UIStroke", { Color = LAITON, Thickness = 1, Transparency = 0.3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
	return b
end
local fermer = petitBouton({ Name = "Fermer", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 8), Size = UDim2.fromOffset(48, 48), Text = "X", TextSize = 20 }) -- "✕" absent de la police
fermer.Modal = true -- J4 : vue a la premiere personne : la souris est liberee tant que le panneau est ouvert
local vib = petitBouton({ Name = "Vibration", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -64, 0, 8), Size = UDim2.fromOffset(104, 48), Text = "", TextSize = 13 })
local rangee = make("Frame", { Position = UDim2.fromOffset(12, 58), Size = UDim2.new(1, -24, 0, 100), BackgroundTransparency = 1 }, carte)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, rangee)
local boutonsEcran = {}
for n = 0, NMAX do
	local b = make("TextButton", {
		Name = "Etage" .. n, LayoutOrder = n, Size = UDim2.fromOffset(64, 100), BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
		Selectable = true,
	}, rangee)
	local disque = make("Frame", {
		AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 2), Size = UDim2.fromOffset(56, 56), BackgroundColor3 = NOIR2,
	}, b)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, disque)
	local relief = make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(70, 64, 72), Color3.fromRGB(14, 13, 18)) }, disque)
	local anneau = make("UIStroke", { Color = LAITON, Thickness = 3 }, disque)
	local chiffre = make("TextLabel", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, FontFace = DECO, TextSize = 28, TextColor3 = OR, Text = tostring(n),
	}, disque)
	make("UIPadding", { PaddingTop = UDim.new(0, 5) }, chiffre)
	local nom = make("TextLabel", {
		Position = UDim2.fromOffset(-6, 62), Size = UDim2.new(1, 12, 0, 36), BackgroundTransparency = 1, FontFace = TEXTE_G, TextScaled = true,
		TextWrapped = true, TextColor3 = BLANC, Text = nomEtage(n), TextYAlignment = Enum.TextYAlignment.Top,
	}, b)
	make("UITextSizeConstraint", { MaxTextSize = 13, MinTextSize = 10 }, nom) -- J4 : 13 px, un peu moins pour les noms longs
	boutonsEcran[n] = { b = b, disque = disque, relief = relief, anneau = anneau, chiffre = chiffre, nom = nom }
end
local info = make("TextLabel", {
	Position = UDim2.fromOffset(84, 172), Size = UDim2.new(1, -212, 0, 42), BackgroundTransparency = 1, FontFace = TEXTE, TextSize = 14,
	TextWrapped = true, TextColor3 = CHAMPAGNE, Text = "", TextXAlignment = Enum.TextXAlignment.Left,
}, carte)
local placesEcran = {}
for k = 1, 9 do
	local c, l = (k - 1) % 3, (k - 1) // 3
	placesEcran[k] = make("Frame", { Position = UDim2.fromOffset(18 + c * 16, 174 + l * 14), Size = UDim2.fromOffset(11, 11), BackgroundColor3 = GRIS2, BorderSizePixel = 0 }, carte)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, placesEcran[k])
end
local occTexte = make("TextLabel", {
	Position = UDim2.fromOffset(14, 216), Size = UDim2.fromOffset(96, 18), BackgroundTransparency = 1, FontFace = TEXTE_G, TextSize = 14,
	TextColor3 = CHAMPAGNE, Text = "", TextXAlignment = Enum.TextXAlignment.Left,
}, carte)
local annuler = petitBouton({ Name = "Annuler", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 174), Size = UDim2.fromOffset(110, 48), Text = "Annuler", TextSize = 16 })

-- ===== J4 : rappel de la destination au toucher (panneau ferme ou trajet) ; le toucher rouvre le panneau =====
local rappelGui = make("ScreenGui", {
	Name = "AscenseurRappel", ResetOnSpawn = false, DisplayOrder = 46, Enabled = false,
	ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
}, PG)
local rappel = make("TextButton", {
	Name = "Rappel", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -18), Size = UDim2.new(0.62, 0, 0, 46),
	BackgroundColor3 = NOIR, BackgroundTransparency = 0.06, AutoButtonColor = false, Text = "",
}, rappelGui)
make("UICorner", { CornerRadius = UDim.new(0, 12) }, rappel)
make("UIStroke", { Color = OR, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, rappel)
make("UISizeConstraint", { MaxSize = Vector2.new(380, 46) }, rappel)
local rappelPastille = make("TextLabel", {
	AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 7, 0.5, 0), Size = UDim2.fromOffset(34, 34),
	BackgroundColor3 = CHAMPAGNE_CLAIR, FontFace = DECO, TextSize = 22, TextColor3 = ENCRE, Text = "",
}, rappel)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, rappelPastille)
make("UIStroke", { Color = OR, Thickness = 2 }, rappelPastille)
make("UIPadding", { PaddingTop = UDim.new(0, 3) }, rappelPastille)
local rappelTexte = make("TextLabel", {
	Position = UDim2.fromOffset(50, 4), Size = UDim2.new(1, -58, 1, -8), BackgroundTransparency = 1, FontFace = TEXTE_G,
	TextScaled = true, TextWrapped = true, TextColor3 = BLANC, Text = "", TextXAlignment = Enum.TextXAlignment.Left,
}, rappel)
make("UITextSizeConstraint", { MaxTextSize = 16, MinTextSize = 11 }, rappelTexte)

-- ===== J4 : interfaces secondaires du casino rangees pendant le panneau, puis rendues a l'identique =====
-- Les interfaces affichees sont sorties de PlayerGui sans qu'aucune de leurs proprietes ne change, et reviennent a la
-- fermeture du panneau, quelle qu'en soit la cause (bouton, sortie de la cabine, depart, mort, reapparition).
-- Restent visibles : ce panneau, les messages et le rappel de l'ascenseur, les invites, les commandes tactiles,
-- la souris de la premiere personne et le bandeau du mode test.
local GARDER = {
	AscenseurTableau = true, AscenseurMessages = true, AscenseurRappel = true, AscenseurFondu = true,
	ProximityPrompts = true, TouchGui = true, Freecam = true, PremierePersonneGui = true, ModeTestStudio = true,
	SignauxHud = true, BubbleChat = true, Chat = true,
}
local abri = make("Folder", { Name = "AscenseurInterfacesRangees" }, nil)
local rangees = {} -- [ScreenGui] = true
local ecoutes = {} -- fenetres fermees : si l'une s'ouvre (touches 1 a 9...), le panneau lui cede la place
local fermerPanneau -- definie plus bas
local function contientScript(g)
	for _, d in ipairs(g:GetDescendants()) do
		if d:IsA("BaseScript") then return true end
	end
	return false
end
local function rangerInterfaces()
	for _, g in ipairs(PG:GetChildren()) do
		if g:IsA("ScreenGui") and not GARDER[g.Name] then
			if g.Enabled and not g.ResetOnSpawn and not contientScript(g) then
				rangees[g] = true
				g.Parent = abri
			elseif not g.Enabled then
				table.insert(ecoutes, g:GetPropertyChangedSignal("Enabled"):Connect(function()
					if g.Enabled and fermerPanneau then fermerPanneau() end
				end))
			end
		end
	end
end
local function rendreInterfaces()
	for _, c in ipairs(ecoutes) do c:Disconnect() end
	table.clear(ecoutes)
	for g in pairs(rangees) do
		if g.Parent == abri then g.Parent = PG end
	end
	table.clear(rangees)
end

local function ajusterEchelle()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local v = cam.ViewportSize
	echelle.Scale = math.clamp(math.min((v.X - 24) / 384, (v.Y - 40) / 240 * 0.72), 0.66, 1) -- J4 : telephone en paysage (360 px) : 0,96
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(ajusterEchelle)
task.spawn(function()
	while not workspace.CurrentCamera do task.wait() end
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(ajusterEchelle)
	ajusterEchelle()
end)

local survole = nil -- etage survole ou selectionne (manette) : son detail s'affiche
local ouvertA = 0
local function ouvrirPanneau()
	if trajet then return end
	ouvertA = os.clock()
	if not panneauOuvert then rangerInterfaces() end -- J4
	panneauOuvert = true
	rappelGui.Enabled = false
	ecran.Enabled = true
	ajusterEchelle()
	rafraichir()
	if UIS.PreferredInput == Enum.PreferredInput.Gamepad then
		local choix = joueur:GetAttribute("AscChoix")
		local cible = choix and boutonsEcran[choix]
		if not cible then
			local a = acces()
			local ici = cabineIci and cabineIci:GetAttribute("Niveau")
			for n = 0, NMAX do
				if a[n] and n ~= ici then cible = boutonsEcran[n]; break end
			end
		end
		GuiService.SelectedObject = (cible and cible.b) or annuler
	end
end
fermerPanneau = function()
	panneauOuvert = false
	ecran.Enabled = false
	rendreInterfaces() -- J4 : etat exact d'avant l'ouverture (sans effet si rien n'est range)
	survole = nil
	local sel = GuiService.SelectedObject
	if sel and sel:IsDescendantOf(ecran) then GuiService.SelectedObject = nil end
end

-- ===== envoi des choix (le serveur verifie tout) =====
local dernierEnvoi = 0
local function choisir(n)
	if trajet or os.clock() - dernierEnvoi < CFG.DEMANDE_MIN then return end
	local ici = cabineIci and cabineIci:GetAttribute("Niveau")
	if n == ici then return end
	if not acces()[n] then
		survole = n
		rafraichir()
		return -- etage verrouille : sa condition s'affiche, aucune demande envoyee
	end
	dernierEnvoi = os.clock()
	RE_Choisir:FireServer("choisir", n)
end
local function annulerChoix()
	if trajet or os.clock() - dernierEnvoi < CFG.DEMANDE_MIN then return end
	if joueur:GetAttribute("AscChoix") == nil then return end
	dernierEnvoi = os.clock()
	RE_Choisir:FireServer("annuler")
end
for n = 0, NMAX do
	boutonsEcran[n].b.Activated:Connect(function() choisir(n) end)
	boutonsEcran[n].b.MouseEnter:Connect(function() survole = n; rafraichir() end)
	boutonsEcran[n].b.MouseLeave:Connect(function() if survole == n then survole = nil; rafraichir() end end)
	boutonsEcran[n].b.SelectionGained:Connect(function() survole = n; rafraichir() end)
	boutonsMur[n].b.Activated:Connect(function() choisir(n) end)
end
annuler.Activated:Connect(annulerChoix)
boutonsMur.annuler.b.Activated:Connect(annulerChoix)
fermer.Activated:Connect(fermerPanneau)
rappel.Activated:Connect(function() -- J4 : le rappel rouvre le panneau (toucher)
	if not trajet and cabineIci then ouvrirPanneau() end
end)
vib.Activated:Connect(function()
	vibrationVoulue = not vibrationVoulue
	rafraichir()
end)
-- secours pour les boutons en relief : souris verrouillee au centre (premiere personne) ou toucher.
-- Calcul direct sur le disque de chaque bouton de sa propre cabine : pas besoin de CanQuery sur le decor.
local function boutonVise(rayon, tolerance) -- J4 (K-58) : au toucher, tolerance 0,3 stud (le plus proche gagne)
	local m = cabineIci
	if not m then return nil end
	local meilleur, dMin = nil, tolerance or 0.19
	for k in pairs(boutonsMur) do
		local p = m:FindFirstChild(k == "annuler" and "BoutonAnnuler" or ("BoutonEtage" .. k))
		if p then
			local nrm = p.CFrame.RightVector
			local den = rayon.Direction:Dot(nrm)
			if math.abs(den) > 1e-4 then
				local t = (p.Position - rayon.Origin):Dot(nrm) / den
				if t > 0 and t < CFG.TABLEAU_DISTANCE then
					local d = (rayon.Origin + rayon.Direction * t - p.Position).Magnitude
					if d < dMin then meilleur, dMin = k, d end
				end
			end
		end
	end
	return meilleur
end
UIS.InputBegan:Connect(function(io, traite)
	if traite or trajet then return end
	local t = io.UserInputType
	if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return end
	local cam = workspace.CurrentCamera
	if not cam then return end
	local rayon
	if t == Enum.UserInputType.MouseButton1 and UIS.MouseBehavior == Enum.MouseBehavior.LockCenter then
		rayon = cam:ViewportPointToRay(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
	else
		rayon = cam:ScreenPointToRay(io.Position.X, io.Position.Y)
	end
	local k = boutonVise(rayon, t == Enum.UserInputType.Touch and 0.3 or nil)
	if k == "annuler" then annulerChoix() elseif k ~= nil then choisir(k) end
end)
-- manette : B retire la selection -> le panneau se ferme
GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
	if panneauOuvert and GuiService.SelectedObject == nil and UIS.PreferredInput == Enum.PreferredInput.Gamepad then fermerPanneau() end
end)

-- ===== rafraichissement de l'affichage (tableau mural, panneau, indicateurs) =====
local function compteARebours(m)
	local dep = m and m:GetAttribute("Depart")
	if not dep then return nil end
	return dep - maintenant()
end
local function etatEtage(n, ici, choix, a)
	if trajet then
		-- K-52 : si l'acces a la destination est retire en vol, la cabine revient au depart : c'est lui qui est "en route"
		local cible = a[trajet.dest] and trajet.dest or trajet.depart
		if n == cible then return "route" end
		return a[n] and "libre" or "verrou"
	end
	if n == ici then return "ici" end
	if n == choix then return "choisi" end
	return a[n] and "libre" or "verrou"
end
local STATUT = {
	ici = function() return "Vous êtes ici" end,
	choisi = function() return "Votre destination" end,
	libre = function() return "Accessible" end,
	route = function() return "En route" end,
	verrou = function(n) return "🔒 " .. condition(n) end,
}
local function peindreBoutonMur(bm, etat)
	local b, h, c = bm.b, bm.halo, bm.chiffre
	if etat == "choisi" or etat == "route" then -- J4 : chiffre sombre sur champagne clair
		b.BackgroundColor3 = CHAMPAGNE_CLAIR; h.Color = OR; h.Transparency = 0; c.TextColor3 = ENCRE
	elseif etat == "ici" then
		b.BackgroundColor3 = NOIR3; h.Color = CHAMPAGNE; h.Transparency = 0.1; c.TextColor3 = BLANC
	elseif etat == "libre" then
		b.BackgroundColor3 = NOIR2; h.Color = LAITON; h.Transparency = 0.2; c.TextColor3 = OR
	else
		b.BackgroundColor3 = NOIR; h.Color = GRIS2; h.Transparency = 0.3; c.TextColor3 = GRIS
	end
end
local function peindreBoutonEcran(be, etat)
	-- J4 : le fond du disque est remis dans chaque etat (il restait brun apres une annulation)
	be.disque.BackgroundColor3 = (etat == "choisi" or etat == "route") and Color3.new(1, 1, 1) or NOIR2
	if etat == "choisi" or etat == "route" then -- J4 : chiffre sombre sur champagne clair (contraste > 12:1)
		be.relief.Color = ColorSequence.new(Color3.fromRGB(255, 248, 228), Color3.fromRGB(240, 222, 178))
		be.anneau.Color = OR; be.chiffre.TextColor3 = ENCRE; be.nom.TextColor3 = CHAMPAGNE
	elseif etat == "ici" then
		be.relief.Color = ColorSequence.new(Color3.fromRGB(80, 74, 82), Color3.fromRGB(30, 28, 34))
		be.anneau.Color = CHAMPAGNE; be.chiffre.TextColor3 = BLANC; be.nom.TextColor3 = CHAMPAGNE
	elseif etat == "libre" then
		be.relief.Color = ColorSequence.new(Color3.fromRGB(70, 64, 72), Color3.fromRGB(14, 13, 18))
		be.anneau.Color = LAITON; be.chiffre.TextColor3 = OR; be.nom.TextColor3 = BLANC
	else
		be.relief.Color = ColorSequence.new(Color3.fromRGB(40, 38, 44), Color3.fromRGB(14, 13, 18))
		be.anneau.Color = GRIS2; be.chiffre.TextColor3 = GRIS; be.nom.TextColor3 = GRIS
	end
	be.chiffre.Text = (etat == "verrou") and "🔒" or tostring(be.b.LayoutOrder)
	be.chiffre.TextSize = (etat == "verrou") and 20 or 28
end

-- etage affiche pendant le trajet : progression reguliere de l'etage de depart a l'etage d'arrivee
local function etageEnRoute()
	if not trajet then return nil end
	local a = math.clamp((maintenant() - trajet.t0) / trajet.duree, 0, 1)
	local e = trajet.depart + (trajet.dest - trajet.depart) * TweenService:GetValue(a, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	return math.clamp(math.round(e), 0, NMAX)
end

-- J4 : rappel au toucher (le tableau mural est trop petit sur un telephone)
function majRappel()
	local n, t = nil, nil
	if trajet then
		local dest = acces()[trajet.dest] and trajet.dest or trajet.depart -- K-52 : jamais l'etage refuse
		n = dest
		t = (dest == trajet.dest) and ("En route " .. lieu(dest, "vers")) or ("Retour " .. lieu(dest, "à"))
	elseif cabineIci and not panneauOuvert then
		local choix = joueur:GetAttribute("AscChoix")
		if choix then
			local reste = compteARebours(cabineIci)
			n = choix
			t = "Destination : " .. nomEtage(choix)
			if reste then t ..= (reste > 0.2) and (" · départ dans %d s"):format(math.ceil(reste)) or " · départ…" end
		end
	end
	local voulu = n ~= nil and not panneauOuvert and UIS.PreferredInput == Enum.PreferredInput.Touch
	if voulu then
		rappelPastille.Text = tostring(n)
		rappelTexte.Text = t
	end
	if rappelGui.Enabled ~= voulu then rappelGui.Enabled = voulu end
end

function rafraichir()
	local a = acces()
	local choix = joueur:GetAttribute("AscChoix")
	local m = trajet and trajet.modele or cabineIci
	local ici = cabineIci and cabineIci:GetAttribute("Niveau")
	local occ = (cabineIci and cabineIci:GetAttribute("Occupants")) or 0
	local reste = (not trajet) and compteARebours(cabineIci) or nil
	-- tableau mural
	if m then
		local sens = 0
		-- en-tete (J3) : etage actuel a gauche, fleche, numero de destination a droite ; le compte a rebours est ecrit dessous
		if trajet and not a[trajet.dest] then -- K-52 : acces retire pendant le trajet : jamais l'etage refuse
			murChiffre.Text = tostring(trajet.depart)
			murDepart.Text = ""
			murEtat.Text = "Retour " .. lieu(trajet.depart, "à")
		elseif trajet then
			sens = trajet.dest > trajet.depart and 1 or -1
			murChiffre.Text = tostring(etageEnRoute())
			murDepart.Text = tostring(trajet.dest)
			murEtat.Text = "Vers " .. lieu(trajet.dest)
		else
			sens = choix and ((choix > (ici or 0)) and 1 or -1) or 0
			murChiffre.Text = tostring(ici or "")
			murDepart.Text = choix and tostring(choix) or ""
			if reste and choix then
				murEtat.Text = reste > 0.2 and ("Départ dans %d s"):format(math.ceil(reste)) or "Départ"
			else
				murEtat.Text = choix and ("Destination : " .. nomEtage(choix)) or "Choisissez votre étage"
			end
		end
		murFleche.Text = (sens == 1 and "▲") or (sens == -1 and "▼") or ""
		for n = 0, NMAX do
			local e = etatEtage(n, ici, choix, a)
			local l = murLignes[n]
			l.etat.Text = STATUT[e](n)
			l.nom.TextColor3 = (e == "verrou") and GRIS or ((e == "choisi" or e == "route") and CHAMPAGNE or BLANC)
			l.etat.TextColor3 = (e == "choisi" or e == "route") and AMBRE or GRIS
			peindreBoutonMur(boutonsMur[n], e)
		end
		peindreBoutonMur(boutonsMur.annuler, (choix and not trajet) and "libre" or "verrou")
		boutonsMur.annuler.chiffre.Text = "X"
		for k = 1, 9 do murPlaces[k].BackgroundColor3 = (k <= (trajet and 0 or occ)) and OR or GRIS2 end
	end
	-- panneau a l'ecran
	if panneauOuvert then
		local asc = cabineIci and cabineIci:GetAttribute("Ascenseur")
		titre.Text = asc and ("ASCENSEUR %s"):format(string.upper(asc)) or "ASCENSEUR" -- J3 : titre court (le bouton Vibration le recouvrait)
		if reste and choix then
			compte.Text = reste > 0.2 and ("Départ dans %d s"):format(math.ceil(reste)) or "Départ…"
		else
			compte.Text = choix and ("Destination : " .. nomEtage(choix)) or (ici and ("Vous êtes " .. lieu(ici, "à")) or "Choisissez votre étage")
		end
		for n = 0, NMAX do peindreBoutonEcran(boutonsEcran[n], etatEtage(n, ici, choix, a)) end
		local s = survole
		if s ~= nil then
			local e = etatEtage(s, ici, choix, a)
			info.Text = ("%d · %s — %s"):format(s, nomEtage(s), STATUT[e](s))
			info.TextColor3 = (e == "verrou") and Color3.fromRGB(214, 170, 160) or CHAMPAGNE
			info.FontFace = TEXTE
		elseif choix then -- J4 : la destination reste ecrite en clair
			info.Text = ("Destination : %d · %s"):format(choix, nomEtage(choix))
			info.TextColor3 = OR
			info.FontFace = TEXTE_G
		else
			info.Text = "Choisissez un étage pour partir."
			info.TextColor3 = CHAMPAGNE
			info.FontFace = TEXTE
		end
		annuler.Visible = choix ~= nil
		annuler.Selectable = choix ~= nil
		vib.Text = mouvementsReduits() and "Vibration : réduite" or (vibrationVoulue and "Vibration : oui" or "Vibration : non")
		for k = 1, 9 do placesEcran[k].BackgroundColor3 = (k <= occ) and OR or GRIS2 end
		occTexte.Text = ("%d/9 places"):format(occ)
	end
	majRappel()
end

-- ===== trajet : moteur discret, vibration legere, progression des etages =====
local moteur = nil
local function arreterMoteur()
	local s = moteur
	moteur = nil
	if s then
		TweenService:Create(s, TweenInfo.new(0.35), { Volume = 0 }):Play()
		task.delay(0.4, function() s:Destroy() end)
	end
end
local VIB = "AscenseurVibration"
local function arreterVibration() RunService:UnbindFromRenderStep(VIB) end
local function demarrerVibration()
	arreterVibration()
	if not vibrationActive() then return end
	local A, rampe = CFG.VIBRATION.amplitude, CFG.VIBRATION.duree
	RunService:BindToRenderStep(VIB, Enum.RenderPriority.Camera.Value + 1, function()
		local t = trajet
		local cam = workspace.CurrentCamera
		if not (t and cam) or not vibrationActive() then return arreterVibration() end
		local ecoule = maintenant() - t.t0
		local reste = t.t0 + t.duree - maintenant()
		local env = math.clamp(math.min(ecoule / rampe, reste / rampe), 0, 1)
		local y = A * env * (math.sin(ecoule * 31) * 0.6 + math.sin(ecoule * 17.3) * 0.4)
		cam.CFrame = cam.CFrame * CFrame.new(0, y, 0)
	end)
end
local function finTrajet()
	if trajet and trajet.ind then trajet.ind.sg:Destroy() end
	trajet = nil
	arreterMoteur()
	arreterVibration()
	rafraichir()
end

-- ===== boucle d'observation (positions locales, invites, surfaces, indicateurs) =====
local function dansCabine(m, pos)
	local l = m:GetPivot():PointToObjectSpace(pos)
	return l.X >= -3.5 and l.X <= 3.6 and math.abs(l.Z) <= 3.45 and l.Y > -1 and l.Y < 9.5
end
local function majInvites()
	local ch = joueur.Character
	local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
	local ici = nil
	if hrp and not trajet then
		for _, m in ipairs(JUM:GetChildren()) do
			if dansCabine(m, hrp.Position) then ici = m; break end
		end
	end
	if ici ~= cabineIci then
		cabineIci = ici
		if not ici and panneauOuvert then fermerPanneau() end
	end
	for _, m in ipairs(JUM:GetChildren()) do
		local am = ASC:FindFirstChild("Ascenseur_" .. tostring(m:GetAttribute("Ascenseur")))
		local b = am and am:FindFirstChild("BoutonAppel" .. tostring(m:GetAttribute("Niveau")))
		local pp = b and b:FindFirstChildOfClass("ProximityPrompt")
		local voulu = (ici == nil) -- K-53 : depuis le palier, appeler ; dans la cabine, choisir son etage
		if pp and pp.Enabled ~= voulu then pp.Enabled = voulu end
		local t = m:FindFirstChild("TableauEtages")
		local tp = t and t:FindFirstChild("ChoisirEtage")
		local v2 = (ici == m) and not panneauOuvert -- J4 : l'invite s'efface sous le panneau (pas de double appui au toucher)
		if tp and tp.Enabled ~= v2 then tp.Enabled = v2 end
		attacherPortes(m)
	end
	adornerMur(trajet and trajet.modele or cabineIci)
end

-- K-54 : la lumiere du transit prevu (puis reel) passe en priorite des l'annonce
local lumierePrio = nil
local function majLumiere()
	local m = transitModele(joueur:GetAttribute("AscTransit"))
	local pl = m and m:FindFirstChild("PanneauLumineux")
	local l = pl and pl:FindFirstChildWhichIsA("PointLight")
	if l ~= lumierePrio then
		if lumierePrio then lumierePrio:SetAttribute("Prioritaire", nil) end
		lumierePrio = l
		if l then
			l:SetAttribute("Prioritaire", true)
			l.Enabled = true
		end
	end
end
joueur:GetAttributeChangedSignal("AscTransit"):Connect(majLumiere)
TRA.ChildAdded:Connect(function() task.defer(majLumiere) end)

-- indicateurs : cabines (interieur) et paliers
local function majIndicateurs()
	local t = maintenant()
	for _, m in ipairs(JUM:GetChildren()) do
		local niv = m:GetAttribute("Niveau")
		local ii = interieurs[m]
		if not ii then
			local p = m:FindFirstChild("IndicateurInterieur")
			if p then
				ii = indicateur("Interieur_" .. m.Name, p, Enum.NormalId.Left)
				interieurs[m] = ii
			end
		end
		if ii then poserIndicateur(ii, tostring(niv), m:GetAttribute("Depart") and sensDestinations(m) or 0, m:GetAttribute("Depart") ~= nil) end
		-- palier : une paire d'indicateurs, de part et d'autre de l'eventail du linteau (J3)
		local ip = paliers[m]
		if not ip then
			local base = ("Indicateur_%s_%d"):format(tostring(m:GetAttribute("Ascenseur")), niv)
			local l = {}
			for _, suffixe in ipairs({ "", "_B" }) do
				local pp = IND:FindFirstChild(base .. suffixe)
				if pp then table.insert(l, indicateur("Palier_" .. m.Name .. suffixe, pp, Enum.NormalId.Right)) end
			end
			if #l > 0 then
				ip = l
				paliers[m] = l
			end
		end
		if ip then
			local arr = m:GetAttribute("ArriveeA")
			local proche = arr and t > arr - CFG.ARRIVEE_FLECHE.avant and t < arr + CFG.ARRIVEE_FLECHE.apres
			for _, i in ipairs(ip) do poserIndicateur(i, tostring(niv), proche and m:GetAttribute("ArriveeSens") or 0, proche) end
		end
	end
	-- transit du trajet : progression des etages
	if trajet and trajet.modele then
		local p = trajet.modele:FindFirstChild("IndicateurInterieur")
		if p then
			trajet.ind = trajet.ind or indicateur("Interieur_Transit", p, Enum.NormalId.Left)
			trajet.ind.sg.Adornee = p
			if acces()[trajet.dest] then
				poserIndicateur(trajet.ind, tostring(etageEnRoute()), trajet.dest > trajet.depart and 1 or -1, true)
			else -- K-52 : acces retire pendant le trajet -> jamais l'etage refuse ; etage de depart (retour), sans fleche
				poserIndicateur(trajet.ind, tostring(trajet.depart), 0, true)
			end
		end
	end
end

-- carillon d'arrivee : joue au palier de la cabine d'arrivee, a l'instant annonce (si le joueur est assez pres)
local surveillees = {}
local function surveillerArrivee(m)
	if surveillees[m] or not m:IsA("Model") then return end
	surveillees[m] = true
	m:GetAttributeChangedSignal("ArriveeA"):Connect(function()
		local arr = m:GetAttribute("ArriveeA")
		if not arr then return end
		task.delay(math.max(0, arr - maintenant()), function()
			if m:GetAttribute("ArriveeA") ~= arr then return end
			local p = IND:FindFirstChild(("Indicateur_%s_%d"):format(tostring(m:GetAttribute("Ascenseur")), m:GetAttribute("Niveau")))
			local cam = workspace.CurrentCamera
			if p and cam and (cam.CFrame.Position - p.Position).Magnitude < CFG.SONS.carillon.distance then jouer(CFG.SONS.carillon, p) end
		end)
	end)
	-- le serveur ecrit PortesT puis PortesOuvertes : on suit les deux, sinon le sens lu peut etre l'ancien
	for _, a in ipairs({ "PortesT", "PortesOuvertes" }) do
		m:GetAttributeChangedSignal(a):Connect(function()
			local e = portes[m]
			if e then mouvementPortes(e) end
		end)
	end
	for _, a in ipairs({ "Depart", "Occupants" }) do
		m:GetAttributeChangedSignal(a):Connect(function()
			if m == cabineIci then rafraichir() end
		end)
	end
end
for _, m in ipairs(JUM:GetChildren()) do surveillerArrivee(m) end
-- J3 : les cabines (modeles Persistent) peuvent arriver apres le demarrage de ce script : on les surveille aussi
JUM.ChildAdded:Connect(surveillerArrivee)
JUM.ChildRemoved:Connect(function(m) surveillees[m] = nil end)

for _, a in ipairs({ "AscChoix", "AscAcces", "AscCabine", "CasinoZones" }) do
	joueur:GetAttributeChangedSignal(a):Connect(function() rafraichir() end)
end

-- ===== evenements du serveur =====
RE_Retour.OnClientEvent:Connect(function(m)
	if type(m) ~= "table" or type(m.texte) ~= "string" then return end
	if m.code == "choix" then
		local p = cabineIci and cabineIci:FindFirstChild("TableauEtages")
		jouer(CFG.SONS.choix, p)
	end
	if SILENCIEUX[m.code] then return end
	afficher(m.texte, ALERTES[m.code])
end)

RE_Tableau.OnClientEvent:Connect(function(cle)
	-- secours du serveur (K-53) : ignore s'il suit de pres l'ouverture locale par l'invite
	if type(cle) == "string" and not panneauOuvert and os.clock() - ouvertA > 1 then ouvrirPanneau() end
end)
PPS.PromptTriggered:Connect(function(prompt)
	if prompt.Name == "ChoisirEtage" and cabineIci and prompt:IsDescendantOf(cabineIci) then ouvrirPanneau() end
end)

RE_Trajet.OnClientEvent:Connect(function(m)
	if type(m) ~= "table" then return end
	if m.etape == "depart" then
		local g = PG:FindFirstChild("AscenseurGui") -- ancien menu (retour en arriere) : referme s'il etait ouvert
		if g then g.Enabled = false end
		fermerPanneau()
		local modele = transitModele(tostring(m.asc) .. "_" .. tostring(m.transit))
		trajet = {
			asc = m.asc, transit = m.transit, depart = m.depart, dest = m.dest, t0 = m.tDepart or maintenant(),
			duree = m.duree or 3, modele = modele,
		}
		cabineIci = nil
		local plafond = modele and modele:FindFirstChild("PanneauLumineux")
		if plafond then
			arreterMoteur()
			moteur = creerSon(CFG.SONS.moteur, plafond)
			moteur.Looped = true
			moteur.Volume = 0
			moteur:Play()
			TweenService:Create(moteur, TweenInfo.new(0.4), { Volume = CFG.SONS.moteur.volume }):Play()
		end
		demarrerVibration()
		local t = trajet
		task.delay(t.duree + 15, function() -- jamais de trajet affiche indefiniment
			if trajet == t then finTrajet() end
		end)
		majInvites()
		rafraichir()
	elseif m.etape == "arrivee" then
		finTrajet()
		-- K-52 : seul l'etage reellement atteint est annonce (sans masquer un message du serveur juste avant)
		local niv = tonumber(m.niveau) or 0 -- J4 : "Niveau" designe le niveau du joueur ; ici, c'est l'etage
		if type(m.nom) == "string" and os.clock() - dernierAffiche > 0.5 then afficher(niv == 0 and ("Rez-de-chaussée · " .. m.nom) or ("Étage %d · %s"):format(niv, m.nom), false, 2.5) end
	elseif m.etape == "fin" then
		finTrajet()
	end
end)

-- mort, reapparition : rien ne reste (panneau, son, vibration, surfaces)
local function suivrePerso(ch)
	finTrajet()
	fermerPanneau()
	effacerMessage()
	local h = ch:WaitForChild("Humanoid", 10)
	if h then
		h.Died:Connect(function()
			finTrajet()
			fermerPanneau()
			effacerMessage()
		end)
	end
end
if joueur.Character then task.spawn(suivrePerso, joueur.Character) end
joueur.CharacterAdded:Connect(suivrePerso)

-- ===== boucles =====
RunService.RenderStepped:Connect(function()
	local t = maintenant()
	for _, e in pairs(portes) do
		if e.anime and e.g.Parent and e.d.Parent then
			local a = math.clamp((t - e.t0) / CFG.PORTES_ANIM, 0, 1)
			e.off = e.depuis + (e.vers - e.depuis) * TweenService:GetValue(a, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			placerPortes(e)
			if a >= 1 then e.anime = false end
		end
	end
end)
local acc = 0
RunService.Heartbeat:Connect(function(dt)
	acc += dt
	if acc < 0.15 then return end
	acc = 0
	majInvites()
	majLumiere()
	majIndicateurs()
	majRappel()
	if panneauOuvert or cabineIci or trajet then rafraichir() end
end)
