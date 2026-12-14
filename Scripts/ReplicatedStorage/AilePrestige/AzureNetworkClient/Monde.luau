-- AzureNetworkClient.Monde : Observatoire d'Azure Network et sa table holographique (etape 6, 13/12/2026).
-- Construit LOCALEMENT (visible par ce joueur seulement) et detruit a la fin de la partie, comme Sapphire Tactics.
-- Direction artistique : marbre bleu nuit et noir, filets d'or, cristaux de saphir tailles, verre holographique,
-- faisceaux azur. Rouge et ambre reserves aux alertes (etape 7). Pas de vraie lumiere sauf le lustre (LumiereCasino).
-- Formes : gabarits CSG du dossier Modeles (Octogone, CadreOcto, Anneau, Gemme), clones et redimensionnes.
-- API : W.Construire(parent, origine, carte, options) -> monde ; W.Detruire(monde) ; W.Cadrage(monde) ; W.Stats(monde)
--   carte : format AzureNetworkLogique { n, cases = { [index] = { t = "G"|"P"|"R"|"U"|"X"|"F", ... } } }
--   options : { nom, allumes = { [index] = true }, observatoire = true|false }
local CollectionService = game:GetService("CollectionService")
local W = {}
W.S = 6                                          -- ecart entre deux points d'ancrage (studs)
W.ORIGINE = Vector3.new(-213, 760, -150)         -- monde de jeu (Sapphire Tactics : -213, 760, 206)
W.HAUT_SOCLE = 0.86                              -- dessus d'un socle, au-dessus du plateau
W.TEXTURES = {
	-- textures originales (Assets/VFX/Azure Network, televersees le 13/12/2026)
	chevrons = "rbxassetid://121813987615531",   -- chevron vers Attachment1 (destination) + fil central
	halo = "rbxassetid://95434974995737",
	trame = "rbxassetid://125921191023003",
	lueur = "rbxassetid://133761024596465",
	-- finition du 14/12/2026
	constellations = "rbxassetid://86433885286173",
	artDeco = "rbxassetid://103253582042821",
}
local S = W.S
local V = Vector3.new
local CF = CFrame.new
local ANG = CFrame.Angles
local RAD = math.rad
local MODELES = script.Parent:WaitForChild("Modeles")

-- Palette (theme Saphir)
local C = {
	-- or : finition du 14/12/2026 (avant : 226,186,98 et 160,120,52, trop jaune) -> or champagne, or pale, bronze
	or_ = Color3.fromRGB(200, 166, 108),
	orPale = Color3.fromRGB(222, 196, 144),      -- filets polis (MAT.orLisse)
	orSombre = Color3.fromRGB(116, 86, 50),      -- bronze patine : bases et pieds
	argent = Color3.fromRGB(178, 188, 208),      -- platine froid : liseré des failles
	fissure = Color3.fromRGB(198, 184, 255),     -- lilas pale : fissures des failles (ni azur, ni rouge, ni ambre)
	abime = Color3.fromRGB(3, 3, 6),
	teinte = Color3.fromRGB(236, 238, 246),      -- teinte neutre
	teinteNoir = Color3.fromRGB(120, 122, 136),  -- assombrit la variante de marbre noir
	teinteChamp = Color3.fromRGB(64, 68, 84),    -- champ de jeu : noir profond, pour faire ressortir les faisceaux
	teinteMur = Color3.fromRGB(70, 86, 136),     -- murs et plafond : marbre noir teinte bleu nuit
	teinteNuit = Color3.fromRGB(40, 54, 104),    -- assombrit la variante de marbre bleu nuit (generee tres saturee)
	noir = Color3.fromRGB(26, 26, 32),
	nuit = Color3.fromRGB(16, 24, 50),
	saphir = Color3.fromRGB(38, 102, 232),
	saphirSombre = Color3.fromRGB(16, 38, 104),
	azur = Color3.fromRGB(86, 182, 255),
	azurPale = Color3.fromRGB(170, 222, 255),
	verreHolo = Color3.fromRGB(120, 190, 255),
	metalNuit = Color3.fromRGB(28, 36, 64),
	eteint = Color3.fromRGB(58, 72, 104),
	obsidienne = Color3.fromRGB(34, 34, 42),
	badge = Color3.fromRGB(12, 20, 44),
	texteOr = Color3.fromRGB(244, 210, 128),
}
W.COULEURS = C
-- { materiau, variante }
local MAT = {
	noir = { Enum.Material.Marble, "PrestigeMarbreNoir2" },
	nuit = { Enum.Material.Marble, "AzureMarbreNuit" },
	-- { materiau, variante, reflet } : la variante AzureOrGuilloche generee rendait un aspect de bois : non utilisee
	or_ = { Enum.Material.Metal, "", 0.12 },      -- or champagne satine
	orLisse = { Enum.Material.Metal, "", 0.16 }, -- or poli : teinte orPale et reflet plus fort
	bronze = { Enum.Material.Metal, "", 0.06 },
	verre = { Enum.Material.Glass, "" },
	neon = { Enum.Material.Neon, "" },
	metal = { Enum.Material.Metal, "" },
	basalte = { Enum.Material.Basalt, "" },
	lisse = { Enum.Material.SmoothPlastic, "" },
}

-- ================= Briques =================
local function piece(parent, gabarit, cf, taille, couleur, m, props)
	local p
	if gabarit == "Part" or gabarit == "Cyl" then
		p = Instance.new("Part")
		p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
		if gabarit == "Cyl" then p.Shape = Enum.PartType.Cylinder end
	elseif gabarit == "Coin" then
		p = Instance.new("WedgePart")
	else
		p = MODELES[gabarit]:Clone()
	end
	p.Anchored = true; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false
	p.CastShadow = taille.Magnitude > 4
	p.Size = taille; p.CFrame = cf; p.Color = couleur
	m = m or MAT.lisse
	-- nuances de l'or : les filets polis prennent l'or pale
	if m == MAT.orLisse and couleur == C.or_ then p.Color = C.orPale end
	p.Material = m[1]
	if m[2] ~= "" then p.MaterialVariant = m[2] end
	if m[3] then p.Reflectance = m[3] end
	for k, v in pairs(props or {}) do p[k] = v end
	p.Parent = parent
	return p
end
local function octo(parent, centre, largeur, h, couleur, m, props, rot)
	return piece(parent, "Octogone", CF(centre) * ANG(0, rot or 0, 0), V(largeur, h, largeur), couleur, m, props)
end
local function cadre(parent, centre, largeur, h, couleur, m, props)
	return piece(parent, "CadreOcto", CF(centre), V(largeur, h, largeur), couleur, m, props)
end
local function cadreFin(parent, centre, largeur, h, couleur, m, props) -- bord de 1,5 %
	return piece(parent, "CadreFin", CF(centre), V(largeur, h, largeur), couleur, m, props)
end
local function cylY(parent, centre, h, d, couleur, m, props)
	return piece(parent, "Cyl", CF(centre) * ANG(0, 0, math.pi / 2), V(h, d, d), couleur, m, props)
end
local function anneau(parent, cf, d, ep, couleur, m, props) -- cf : axe X de l'anneau = axe de rotation
	return piece(parent, "Anneau", cf, V(ep, d, d), couleur, m, props)
end
local function anneauH(parent, centre, d, ep, couleur, m, props) -- anneau a plat
	return anneau(parent, CF(centre) * ANG(0, 0, math.pi / 2), d, ep, couleur, m, props)
end
local function gemme(parent, cf, l, h, couleur, m, props)
	return piece(parent, "Gemme", cf, V(l, h, l), couleur, m, props)
end
-- Cristal de saphir (finition du 14/12/2026) : trois couches.
--   1. enveloppe translucide a reflets (pas de Glass : il masque le neon interieur) ;
--   2. jumeau sombre tourne de 22,5 degres : double le nombre de facettes visibles et donne la profondeur ;
--   3. coeur neon : la lumiere interieure.
local function cristal(parent, cf, l, h, couleurVerre, couleurCoeur, coeurTransp)
	gemme(parent, cf, l, h, couleurVerre, MAT.lisse, { Transparency = 0.4, Reflectance = 0.32, CastShadow = false })
	gemme(parent, cf * ANG(0, RAD(22.5), 0), l * 0.9, h * 0.93, C.saphirSombre, MAT.lisse, { Transparency = 0.5, Reflectance = 0.1, CastShadow = false })
	if couleurCoeur then
		gemme(parent, cf, l * 0.46, h * 0.5, couleurCoeur, MAT.neon, { Transparency = math.max(0, (coeurTransp or 0.25) - 0.15), CastShadow = false })
	end
end

-- ================= Habillage 2D (billboards) =================
local function attache(monde, pos)
	local a = Instance.new("Attachment")
	a.Position = pos - monde.ancre.Position -- l'ancre n'a pas de rotation
	a.Parent = monde.ancre
	return a
end
W.Attache = attache
local function halo(monde, pos, taille, couleur, transp)
	local b = Instance.new("BillboardGui")
	b.Name = "Halo"
	b.Size = UDim2.new(taille, 0, taille, 0)
	b.LightInfluence = 0; b.Brightness = 1; b.AlwaysOnTop = false; b.MaxDistance = 250
	b.Adornee = attache(monde, pos)
	local i = Instance.new("ImageLabel")
	i.Size = UDim2.fromScale(1, 1); i.BackgroundTransparency = 1
	i.Image = W.TEXTURES.halo; i.ImageColor3 = couleur or C.azur; i.ImageTransparency = transp or 0.45
	i.Parent = b
	b.Parent = monde.habillage
	return b
end
W.Halo = halo
local function chiffre(monde, pos, texte)
	local b = Instance.new("BillboardGui")
	b.Name = "Chiffre"
	b.Size = UDim2.fromOffset(22, 20)
	b.LightInfluence = 0; b.AlwaysOnTop = false; b.MaxDistance = 250
	b.Adornee = attache(monde, pos)
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1
	t.Font = Enum.Font.GothamBold; t.TextSize = 15; t.TextColor3 = C.azurPale
	t.TextStrokeTransparency = 0.25; t.TextStrokeColor3 = Color3.fromRGB(6, 14, 34); t.Text = texte
	t.Parent = b
	b.Parent = monde.habillage
	return b
end
W.Chiffre = chiffre
local function badge(monde, pos, texte, contour)
	local b = Instance.new("BillboardGui")
	b.Name = "Badge"
	b.Size = UDim2.fromOffset(math.max(30, 13 * #texte + 14), 26)
	b.LightInfluence = 0; b.AlwaysOnTop = false; b.MaxDistance = 250
	b.Adornee = attache(monde, pos)
	local f = Instance.new("Frame")
	f.Size = UDim2.fromScale(1, 1); f.BackgroundColor3 = C.badge; f.BackgroundTransparency = 0.08
	local coin = Instance.new("UICorner"); coin.CornerRadius = UDim.new(0.5, 0); coin.Parent = f
	local trait = Instance.new("UIStroke"); trait.Color = contour or C.or_; trait.Thickness = 1.6; trait.Parent = f
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1
	t.Font = Enum.Font.GothamBold; t.TextSize = 17; t.TextColor3 = C.texteOr; t.Text = texte
	t.Parent = f
	f.Parent = b
	b.Parent = monde.habillage
	return b
end
W.Badge = badge
local function etiquette(monde, pos, texte)
	local b = Instance.new("BillboardGui")
	b.Name = "Coordonnee"
	b.Size = UDim2.fromOffset(26, 22)
	b.LightInfluence = 0; b.AlwaysOnTop = false; b.MaxDistance = 250
	b.Adornee = attache(monde, pos)
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1
	t.Font = Enum.Font.GothamBold; t.TextSize = 16; t.TextColor3 = Color3.fromRGB(214, 180, 104)
	t.TextStrokeTransparency = 0.4; t.TextStrokeColor3 = Color3.new(0, 0, 0); t.Text = texte
	t.Parent = b
	b.Parent = monde.habillage
end

-- ================= Socle commun des noeuds =================
local function socle(dossier, c)
	octo(dossier, c + V(0, 0.22, 0), 4.6, 0.44, C.teinteNoir, MAT.noir)
	cadre(dossier, c + V(0, 0.47, 0), 4.78, 0.14, C.or_, MAT.or_)
	octo(dossier, c + V(0, 0.6, 0), 4.1, 0.26, C.teinteNuit, MAT.nuit)
	octo(dossier, c + V(0, 0.77, 0), 3.3, 0.1, C.or_, MAT.or_)
	anneauH(dossier, c + V(0, 0.84, 0), 2.7, 0.05, C.azur, MAT.neon, { Transparency = 0.4 })
end
-- Petites marques en arc vers la camera (demande d'un phare, ports d'un relais)
local function marques(dossier, c, nombre, fn)
	for k = 1, nombre do
		local a = RAD(90 + (k - (nombre + 1) / 2) * 30)
		fn(c + V(1.72 * math.cos(a), 0, 1.72 * math.sin(a)), a)
	end
end

-- ================= Elements =================
local E = {}
function E.G(monde, d, c, e) -- Generateur d'azur : pilier-turbine
	socle(d, c)
	local y = W.HAUT_SOCLE
	cylY(d, c + V(0, y + 0.15, 0), 0.3, 2.5, C.orSombre, MAT.bronze)
	-- manchon translucide (pas de Glass : il masque le neon place derriere)
	octo(d, c + V(0, y + 1.9, 0), 1.55, 3.2, C.saphir, MAT.lisse, { Transparency = 0.62, CastShadow = false })
	cylY(d, c + V(0, y + 1.9, 0), 2.9, 0.72, C.azur, MAT.neon, { Transparency = 0 })
	for k = 0, 3 do
		local a = RAD(45 + 90 * k)
		piece(d, "Part", CF(c + V(0.95 * math.cos(a), y + 1.9, 0.95 * math.sin(a))) * ANG(0, -a, 0), V(0.7, 3.3, 0.14), C.or_, MAT.or_)
	end
	octo(d, c + V(0, y + 3.62, 0), 1.95, 0.3, C.or_, MAT.or_)
	octo(d, c + V(0, y + 3.84, 0), 1.45, 0.16, C.teinteNoir, MAT.noir)
	cristal(d, CF(c + V(0, y + 4.55, 0)), 0.95, 1.4, C.saphir, C.azurPale, 0.2)
	halo(monde, c + V(0, y + 2.0, 0), 5.5, C.azur, 0.5)
	badge(monde, c + V(0, y + 5.7, 0), tostring(e.p or "?"), C.or_)
end
function E.P(monde, d, c, e, allume) -- Phare : lanterne a petales qui s'ouvre une fois alimentee
	socle(d, c)
	local y = W.HAUT_SOCLE
	cylY(d, c + V(0, y + 0.12, 0), 0.24, 1.9, C.orSombre, MAT.bronze)
	octo(d, c + V(0, y + 0.64, 0), 0.8, 0.8, C.teinteNoir, MAT.noir)
	cylY(d, c + V(0, y + 1.1, 0), 0.16, 1.35, C.or_, MAT.or_)
	octo(d, c + V(0, y + 1.95, 0), 1.25, 1.6, C.verreHolo, MAT.lisse, { Transparency = 0.66, CastShadow = false })
	if allume then
		gemme(d, CF(c + V(0, y + 1.85, 0)), 0.66, 1.15, C.azurPale, MAT.neon, { Transparency = 0 })
	else
		gemme(d, CF(c + V(0, y + 1.85, 0)), 0.66, 1.15, C.eteint, MAT.lisse)
	end
	octo(d, c + V(0, y + 2.86, 0), 1.45, 0.22, C.or_, MAT.or_)
	gemme(d, CF(c + V(0, y + 3.22, 0)), 0.36, 0.6, C.or_, MAT.orLisse)
	-- 4 petales (2 coins chacun) : fermes contre la lanterne, ou ouverts a 38 degres
	local inclinaison = allume and RAD(-38) or RAD(-4)
	local h, w = 1.55, 0.95
	for k = 0, 3 do
		local a = RAD(45 + 90 * k)
		local charniere = CF(c + V(0.8 * math.cos(a), y + 1.15, 0.8 * math.sin(a))) * ANG(0, -a, 0) * ANG(0, 0, inclinaison)
		piece(d, "Coin", charniere * CF(0, h / 2, w / 4) * ANG(0, math.pi, 0), V(0.1, h, w / 2), C.or_, MAT.or_)
		piece(d, "Coin", charniere * CF(0, h / 2, -w / 4), V(0.1, h, w / 2), C.or_, MAT.or_)
	end
	marques(d, c + V(0, y + 0.02, 0), e.d or 1, function(pos)
		octo(d, pos, 0.42, 0.08, allume and C.azur or C.eteint, allume and MAT.neon or MAT.lisse, allume and { Transparency = 0.1 } or nil)
	end)
	if allume then halo(monde, c + V(0, y + 2.0, 0), 4.2, C.azurPale, 0.45) end
	badge(monde, c + V(0, y + 4.1, 0), tostring(e.d or "?"), C.azur)
end
function E.R(monde, d, c, e) -- Relais de cristal : gemme flottante tenue par trois griffes
	socle(d, c)
	local y = W.HAUT_SOCLE
	cylY(d, c + V(0, y + 0.15, 0), 0.3, 1.9, C.metalNuit, MAT.metal)
	anneauH(d, c + V(0, y + 0.31, 0), 1.95, 0.08, C.or_, MAT.orLisse)
	for k = 0, 2 do
		local a = RAD(90 + 120 * k)
		piece(d, "Part", CF(c + V(0.55 * math.cos(a), y + 1.0, 0.55 * math.sin(a))) * ANG(0, -a, 0) * ANG(0, 0, RAD(17)), V(0.14, 1.5, 0.14), C.or_, MAT.orLisse)
	end
	cristal(d, CF(c + V(0, y + 2.15, 0)), 1.3, 1.9, C.saphir, C.azurPale, 0.22)
	marques(d, c + V(0, y + 0.08, 0), e.k or 2, function(pos)
		gemme(d, CF(pos), 0.3, 0.42, C.or_, MAT.orLisse)
	end)
	halo(monde, c + V(0, y + 2.2, 0), 3.4, C.azur, 0.55)
	badge(monde, c + V(0, y + 3.7, 0), tostring(e.k or "?"), C.or_)
end
function E.U(monde, d, c, e) -- Noeud instable : cristal dans un gyroscope d'or
	socle(d, c)
	local y = W.HAUT_SOCLE
	cylY(d, c + V(0, y + 0.15, 0), 0.3, 1.7, C.metalNuit, MAT.metal)
	piece(d, "Part", CF(c + V(0, y + 0.7, 0)), V(0.22, 0.9, 0.22), C.or_, MAT.orLisse)
	local centre = c + V(0, y + 1.95, 0)
	cristal(d, CF(centre), 0.95, 1.45, Color3.fromRGB(70, 140, 255), C.azurPale, 0.3)
	anneau(d, CF(centre) * ANG(0, RAD(25), 0), 2.3, 0.1, C.or_, MAT.orLisse)
	anneau(d, CF(centre) * ANG(0, RAD(-65), 0) * ANG(0, 0, RAD(30)), 2.1, 0.1, C.or_, MAT.orLisse)
	anneau(d, CF(centre) * ANG(0, 0, math.pi / 2), 2.5, 0.1, C.orSombre, MAT.orLisse)
	halo(monde, centre, 3.2, C.azur, 0.6)
	badge(monde, c + V(0, y + 3.6, 0), "max " .. tostring(e.max or "?"), C.or_)
end
function E.X(monde, d, c) -- Echangeur : canal bas nord-sud, pont de verre est-ouest
	octo(d, c + V(0, 0.15, 0), 3.8, 0.3, C.teinteNoir, MAT.noir, nil, RAD(22.5))
	cadre(d, c + V(0, 0.32, 0), 3.9, 0.08, C.or_, MAT.or_)
	for _, x in ipairs({ -0.45, 0.45 }) do
		piece(d, "Part", CF(c + V(x, 0.42, 0)), V(0.12, 0.12, 3.4), C.or_, MAT.orLisse)
	end
	for _, x in ipairs({ -1.45, 1.45 }) do
		octo(d, c + V(x, 0.7, 0), 0.55, 0.8, C.teinteNuit, MAT.nuit)
	end
	piece(d, "Part", CF(c + V(0, 1.16, 0)), V(3.5, 0.12, 0.95), C.verreHolo, MAT.verre, { Transparency = 0.5 })
	for _, z in ipairs({ -0.48, 0.48 }) do
		piece(d, "Part", CF(c + V(0, 1.22, z)), V(3.5, 0.1, 0.08), C.or_, MAT.orLisse)
	end
end
function E.F(monde, d, c) -- Faille : abime noir cerne de platine, fissures lilas pales, eclats d'obsidienne
	-- finition du 14/12/2026 : contraste discret (platine froid + lilas pale), distinct de l'azur du reseau
	-- et du rouge/ambre reserves aux alertes. Aucune vraie lumiere.
	octo(d, c + V(0, 0.17, 0), 4.2, 0.34, C.teinteNoir, MAT.noir, nil, RAD(22.5))
	cadre(d, c + V(0, 0.36, 0), 4.3, 0.08, C.argent, MAT.metal, { Reflectance = 0.3 })
	octo(d, c + V(0, 0.345, 0), 3.5, 0.02, C.abime, MAT.lisse, nil, RAD(22.5))
	for _, f in ipairs({ { 35, 3.4 }, { 100, 2.4 }, { 160, 2.0 }, { 250, 2.6 } }) do
		piece(d, "Part", CF(c + V(0, 0.37, 0)) * ANG(0, RAD(f[1]), 0) * CF(f[2] / 4, 0, 0), V(f[2], 0.02, 0.07), C.fissure, MAT.neon, { Transparency = 0.45, CastShadow = false })
	end
	local eclats = { { 0.4, 0.2, 2.6, 0.9, 12, 30 }, { -0.9, 0.6, 1.8, 0.75, -20, 110 }, { 0.9, -0.9, 1.5, 0.6, 24, 200 }, { -0.5, -1.0, 2.1, 0.7, -14, 280 }, { 1.2, 0.9, 1.1, 0.5, 30, 340 } }
	for _, k in ipairs(eclats) do
		gemme(d, CF(c + V(k[1], 0.45, k[2])) * ANG(0, RAD(k[6]), RAD(k[5])) * ANG(math.pi, 0, 0), k[4], k[3], C.obsidienne, MAT.lisse, { Reflectance = 0.22 })
	end
end
W.ELEMENTS = E

local function pointVide(d, c)
	cylY(d, c + V(0, 0.05, 0), 0.08, 0.7, C.or_, MAT.orLisse)
	cylY(d, c + V(0, 0.08, 0), 0.08, 0.26, C.azur, MAT.neon, { Transparency = 0.35 })
end

-- ================= Table et Observatoire =================
local function table_(monde, d, n)
	local O = monde.origine
	local ext = (n - 1) * S
	local champ = ext + S * 1.3
	octo(d, O + V(0, -0.6, 0), champ + 10, 1.2, C.teinteNuit, MAT.nuit)
	cadreFin(d, O + V(0, 0.08, 0), champ + 11, 0.5, C.or_, MAT.or_)
	cadreFin(d, O + V(0, 0.05, 0), champ + 8.6, 0.16, C.or_, MAT.orLisse)
	octo(d, O + V(0, 0.005, 0), champ + 1, 0.04, C.teinteChamp, MAT.noir)
	cadreFin(d, O + V(0, 0.04, 0), champ + 1.6, 0.1, C.or_, MAT.or_)
	for k = 1, n do
		local t = (k - (n + 1) / 2) * S
		piece(d, "Part", CF(O + V(t, 0.04, 0)), V(0.09, 0.03, ext), C.orSombre, MAT.orLisse)
		piece(d, "Part", CF(O + V(0, 0.04, t)), V(ext, 0.03, 0.09), C.orSombre, MAT.orLisse)
	end
	local verre = octo(d, O + V(0, 0.11, 0), champ + 0.6, 0.06, C.verreHolo, MAT.lisse, { Transparency = 0.9, CastShadow = false })
	local trame = Instance.new("Texture")
	trame.Face = Enum.NormalId.Top; trame.Texture = W.TEXTURES.trame
	trame.StudsPerTileU = 6; trame.StudsPerTileV = 6; trame.Transparency = 0.62; trame.Color3 = Color3.fromRGB(140, 210, 255)
	trame.Parent = verre
	-- coordonnees A..G (bord proche de la camera) et 1..7 (bord ouest)
	for k = 1, n do
		local t = (k - (n + 1) / 2) * S
		etiquette(monde, O + V(t, 0.4, ext / 2 + S * 0.62), string.char(64 + k))
		etiquette(monde, O + V(-ext / 2 - S * 0.95, 0.4, t), tostring(k))   -- (14/12/2026, K-26) plus loin du bord ouest : sur iPad, les pastilles voisines ("max 2"...) cachaient "1" et "3"
	end
	-- 8 sommets : griffe d'or et saphir
	local rv = (champ + 10) / 2 / math.cos(RAD(22.5)) - 1.6
	for k = 0, 7 do
		local a = RAD(22.5 + 45 * k)
		local p = O + V(rv * math.cos(a), 0, rv * math.sin(a))
		cylY(d, p + V(0, 0.42, 0), 0.3, 1.2, C.or_, MAT.or_)
		cristal(d, CF(p + V(0, 1.05, 0)) * ANG(0, a, 0), 0.75, 1.05, C.saphir, nil)
	end
	-- corps, liseré lumineux sous le rebord, pied et socle
	octo(d, O + V(0, -2.7, 0), champ + 8, 3, C.teinteNoir, MAT.noir)
	cadreFin(d, O + V(0, -1.33, 0), champ + 8.25, 0.14, C.azur, MAT.neon, { Transparency = 0.45 })
	cadreFin(d, O + V(0, -4.15, 0), champ + 8.3, 0.3, C.or_, MAT.or_)
	octo(d, O + V(0, -8.6, 0), champ - 16, 8.6, C.teinteNoir, MAT.noir, nil, RAD(22.5))
	cadreFin(d, O + V(0, -5.0, 0), champ - 15.4, 0.4, C.or_, MAT.or_)
	cadreFin(d, O + V(0, -11.9, 0), champ - 15.4, 0.4, C.or_, MAT.or_)
	local rp = (champ - 16) / 2 / math.cos(RAD(22.5))
	for k = 0, 7 do
		local a = RAD(45 * k)
		piece(d, "Part", CF(O + V(rp * math.cos(a), -8.45, rp * math.sin(a))) * ANG(0, -a, 0), V(0.35, 6.3, 0.35), C.or_, MAT.orLisse)
	end
	octo(d, O + V(0, -13.0, 0), champ + 2, 1.6, C.teinteNuit, MAT.nuit)
	cadreFin(d, O + V(0, -12.15, 0), champ + 2.5, 0.3, C.or_, MAT.or_)
end

local function observatoire(monde, d)
	local O = monde.origine
	local F = O.Y - 13.8
	local function at(x, y, z) return V(O.X + x, F + y, O.Z + z) end
	octo(d, at(0, -0.5, 0), 152, 1, C.teinteNoir, MAT.noir)
	octo(d, at(0, 0.02, 0), 68, 0.04, C.teinteNuit, MAT.nuit, nil, RAD(22.5))
	cadreFin(d, at(0, 0.05, 0), 70, 0.06, C.or_, MAT.or_, nil)
	cadreFin(d, at(0, 0.05, 0), 100, 0.06, C.or_, MAT.orLisse)
	piece(d, "AnneauFin", CF(at(0, 0.06, 0)) * ANG(0, 0, math.pi / 2), V(0.05, 84, 84), C.azur, MAT.neon, { Transparency = 0.74 })
	for k = 0, 7 do
		local a = RAD(45 * k)
		-- mur
		local m = at(72 * math.cos(a), 32, 72 * math.sin(a))
		local face = CFrame.lookAt(m, V(O.X, m.Y, O.Z))
		local mur = piece(d, "Part", face, V(60, 64, 2), C.teinteMur, MAT.noir)
		-- finition du 14/12/2026 : panneau Art deco grave (filets d'or) et constellations discretes,
		-- decalees d'un mur a l'autre pour casser la repetition
		local deco = Instance.new("Texture")
		deco.Face = Enum.NormalId.Front; deco.Texture = W.TEXTURES.artDeco
		deco.StudsPerTileU = 60; deco.StudsPerTileV = 64; deco.Color3 = C.or_; deco.Transparency = 0.3
		deco.Parent = mur
		local ciel = Instance.new("Texture")
		ciel.Face = Enum.NormalId.Front; ciel.Texture = W.TEXTURES.constellations
		ciel.StudsPerTileU = 44; ciel.StudsPerTileV = 44; ciel.OffsetStudsU = 13 * k; ciel.OffsetStudsV = 7 * k
		ciel.Color3 = C.azurPale; ciel.Transparency = 0.5
		ciel.Parent = mur
		piece(d, "Part", face * CF(0, -20, -1.15), V(58, 0.7, 0.3), C.or_, MAT.or_)
		piece(d, "Part", face * CF(0, 22, -1.15), V(58, 0.7, 0.3), C.or_, MAT.or_)
		-- deux colonnes cannelees en relief (marbre noir et filet d'or poli)
		for _, x in ipairs({ -24, 24 }) do
			piece(d, "Part", face * CF(x, 1, -1.35), V(2.6, 41, 0.7), C.teinteNoir, MAT.noir)
			piece(d, "Part", face * CF(x, 1, -1.75), V(0.22, 41, 0.12), C.or_, MAT.orLisse)
		end
		anneau(d, face * CF(0, 2, -1.2) * ANG(0, math.pi / 2, 0), 15, 0.3, C.or_, MAT.or_)
		anneau(d, face * CF(0, 2, -1.15) * ANG(0, math.pi / 2, 0), 11, 0.2, C.azur, MAT.neon, { Transparency = 0.55 })
		cristal(d, face * CF(0, 2, -1.6) * ANG(math.pi / 2, 0, 0), 2.4, 3.4, C.saphir, C.azurPale, 0.4)
		-- pilastre
		local b = RAD(45 * k + 22.5)
		local pp = at(74.5 * math.cos(b), 32, 74.5 * math.sin(b))
		octo(d, pp, 4.6, 64, C.teinteNoir, MAT.noir, nil, -b)
		octo(d, pp + V(0, -31, 0), 5.6, 1.2, C.orSombre, MAT.bronze, nil, -b)
		octo(d, pp + V(0, 31, 0), 5.6, 1.2, C.or_, MAT.or_, nil, -b)
		local vers = (V(O.X, pp.Y, O.Z) - pp).Unit
		piece(d, "Part", CF(pp + vers * 2.35), V(0.35, 54, 0.35), C.azur, MAT.neon, { Transparency = 0.35 })
		-- obelisque autour de la table
		local ob = at(42 * math.cos(b), 0, 42 * math.sin(b))
		octo(d, ob + V(0, 6, 0), 2.6, 12, C.teinteNoir, MAT.noir, nil, -b)
		octo(d, ob + V(0, 12.25, 0), 3.1, 0.5, C.or_, MAT.or_, nil, -b)
		cristal(d, CF(ob + V(0, 13.7, 0)), 1.5, 2.3, C.saphir, C.azurPale, 0.35)
		halo(monde, ob + V(0, 13.7, 0), 4, C.azur, 0.6)
	end
	-- plafond et lustre de cristal (seule vraie lumiere)
	local plafond = octo(d, at(0, 64.5, 0), 152, 1, C.teinteMur, MAT.noir)
	local voute = Instance.new("Texture")
	voute.Face = Enum.NormalId.Bottom; voute.Texture = W.TEXTURES.constellations
	voute.StudsPerTileU = 56; voute.StudsPerTileV = 56; voute.Color3 = C.azurPale; voute.Transparency = 0.45
	voute.Parent = plafond
	cadreFin(d, at(0, 63.9, 0), 60, 0.3, C.or_, MAT.or_)
	-- cristaux suspendus (finition du 14/12/2026) : hors du champ de la camera, entre la table et les obelisques
	for k = 0, 7 do
		local a = RAD(45 * k)
		local hauteur = (k % 2 == 0) and 20 or 27
		local p = O + V(34 * math.cos(a), hauteur, 34 * math.sin(a))
		local haut = V(p.X, F + 64, p.Z)
		piece(d, "Part", CF((p + haut) / 2 + V(0, 1, 0)), V(0.1, (haut - p).Magnitude - 2, 0.1), C.or_, MAT.orLisse)
		cristal(d, CF(p) * ANG(0, a, 0), 1.3, 2.4, C.saphir, C.azurPale, 0.3)
	end
	local L = O + V(0, 26, 0) -- rondiste du lustre : pendeloque, pointe vers le bas
	cristal(d, CF(L), 6, 8.5, C.saphir, nil)
	local coeur = gemme(d, CF(L), 2.8, 4, C.azurPale, MAT.neon, { Transparency = 0.15 })
	anneauH(d, L, 6.6, 0.4, C.or_, MAT.or_)
	for k = 0, 3 do
		local a = RAD(45 + 90 * k)
		local bas = L + V(3.1 * math.cos(a), 0, 3.1 * math.sin(a))
		local haut = V(bas.X, F + 64, bas.Z)
		piece(d, "Part", CF((bas + haut) / 2), V(0.18, (haut - bas).Magnitude, 0.18), C.or_, MAT.orLisse)
	end
	local lumiere = Instance.new("PointLight")
	lumiere.Color = Color3.fromRGB(176, 212, 255); lumiere.Brightness = 1.1; lumiere.Range = 52; lumiere.Shadows = false
	lumiere.Parent = coeur
	CollectionService:AddTag(lumiere, "LumiereCasino")
	CollectionService:AddTag(coeur, "LumiereCasino")
end

-- ================= API =================
function W.Point(monde, i)
	local n = monde.n
	local x, y = (i - 1) % n + 1, (i - 1) // n + 1
	return monde.origine + V((x - (n + 1) / 2) * S, 0, (y - (n + 1) / 2) * S)
end

function W.Construire(parent, origine, carte, options)
	options = options or {}
	local modele = Instance.new("Model")
	modele.Name = options.nom or "AzureNetworkMonde"
	local monde = { modele = modele, origine = origine or W.ORIGINE, n = carte.n, carte = carte, elements = {} }
	local ancre = Instance.new("Part")
	ancre.Name = "Ancre"; ancre.Anchored = true; ancre.CanCollide = false; ancre.CanTouch = false; ancre.CanQuery = false
	ancre.Transparency = 1; ancre.Size = V(1, 1, 1); ancre.CFrame = CF(monde.origine)
	ancre.Parent = modele
	monde.ancre = ancre
	local habillage = Instance.new("Folder"); habillage.Name = "Habillage"; habillage.Parent = modele
	monde.habillage = habillage
	local decor = Instance.new("Folder"); decor.Name = "Decor"; decor.Parent = modele
	if options.observatoire ~= false then observatoire(monde, decor) end
	table_(monde, decor, carte.n)
	local plateau = Instance.new("Folder"); plateau.Name = "Plateau"; plateau.Parent = modele
	for i = 1, carte.n * carte.n do
		local c = W.Point(monde, i)
		local e = carte.cases[i]
		if e and E[e.t] then
			local m = Instance.new("Model")
			m.Name = e.t .. "_" .. string.char(64 + (i - 1) % carte.n + 1) .. ((i - 1) // carte.n + 1)
			E[e.t](monde, m, c, e, options.allumes and options.allumes[i])
			m.Parent = plateau
			monde.elements[i] = m
		else
			pointVide(plateau, c)
		end
	end
	local flux = Instance.new("Folder"); flux.Name = "Flux"; flux.Parent = modele
	monde.flux = flux
	modele.WorldPivot = CF(monde.origine)
	modele.Parent = parent
	return monde
end

function W.Detruire(monde)
	if monde and monde.modele then monde.modele:Destroy() end
end

-- Vue du joueur : 3/4 plongeante depuis le sud (rangee 7 au premier plan, A a gauche)
-- Finition du 14/12/2026 : plus proche et plus plongeante (avant : ext*0.98+3, ext*0.86+5, cible z 1.5, FOV 52 ;
-- environ 48 degres de plongee). Maintenant environ 58 degres.
function W.Cadrage(monde)
	local ext = (monde.n - 1) * S
	local O = monde.origine
	local pos = O + V(0, ext * 0.98 + 3, ext * 0.6 + 4)
	local cible = O + V(0, -1, 1.2)
	return CFrame.lookAt(pos, cible), 50
end

function W.Stats(monde)
	local s = { pieces = 0, faisceaux = 0, lumieres = 0, billboards = 0, particules = 0 }
	for _, d in ipairs(monde.modele:GetDescendants()) do
		if d:IsA("BasePart") then s.pieces += 1
		elseif d:IsA("Beam") then s.faisceaux += 1
		elseif d:IsA("Light") then s.lumieres += 1
		elseif d:IsA("BillboardGui") then s.billboards += 1
		elseif d:IsA("ParticleEmitter") then s.particules += 1 end
	end
	return s
end

return W
