-- SapphireTacticsClient.Figurines : figurines militaires miniatures de Sapphire Tactics (construites localement).
-- Deux armees reconnaissables SANS les couleurs : Saphir (socle ROND, cimiers a plumet) contre Obsidienne
-- (socle CARRE pose en losange, casques a cornes). Chaque unite a sa silhouette, son arme et ses details.
local F = {}

local PAL = {
	J = { armure = Color3.fromRGB(226, 232, 244), sombre = Color3.fromRGB(150, 162, 186), tabard = Color3.fromRGB(36, 96, 230),
		tabard2 = Color3.fromRGB(18, 52, 150), or_ = Color3.fromRGB(222, 182, 92), socle = Color3.fromRGB(236, 236, 242),
		lueur = Color3.fromRGB(110, 180, 255), peau = Color3.fromRGB(236, 206, 178), plumet = Color3.fromRGB(70, 140, 255) },
	I = { armure = Color3.fromRGB(46, 42, 54), sombre = Color3.fromRGB(24, 22, 30), tabard = Color3.fromRGB(150, 28, 64),
		tabard2 = Color3.fromRGB(86, 14, 40), or_ = Color3.fromRGB(160, 116, 64), socle = Color3.fromRGB(34, 30, 40),
		lueur = Color3.fromRGB(255, 70, 110), peau = Color3.fromRGB(200, 170, 150), plumet = Color3.fromRGB(120, 20, 50) },
}
F.PAL = PAL

local function part(m, cf, taille, couleur, mat, forme)
	local p = Instance.new("Part")
	p.Anchored = true; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false; p.CastShadow = true
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if forme then p.Shape = forme end
	p.Size = taille; p.CFrame = cf; p.Color = couleur; p.Material = mat or Enum.Material.SmoothPlastic
	p.Parent = m
	return p
end
local function cyl(m, centre, h, d, couleur, mat, rot)
	return part(m, CFrame.new(centre) * (rot or CFrame.identity) * CFrame.Angles(0, 0, math.pi / 2), Vector3.new(h, d, d), couleur, mat, Enum.PartType.Cylinder)
end
F.part = part
local function boule(m, centre, d, couleur, mat)
	return part(m, CFrame.new(centre), Vector3.new(d, d, d), couleur, mat, Enum.PartType.Ball)
end
local function coin(m, cf, taille, couleur, mat)
	local p = part(m, cf, taille, couleur, mat)
	local w = Instance.new("WedgePart")
	w.Anchored = true; w.CanCollide = false; w.CanTouch = false; w.CanQuery = false; w.CastShadow = true
	w.Size = taille; w.CFrame = cf; w.Color = couleur; w.Material = mat or Enum.Material.SmoothPlastic
	w.Parent = m
	p:Destroy()
	return w
end
local V = Vector3.new
local MET = Enum.Material.Metal
local NEON = Enum.Material.Neon
local TISSU = Enum.Material.Fabric
local MARBRE = Enum.Material.Marble

-- socle : rond (Saphir) ou carre en losange (Obsidienne) ; la tete regarde vers -Z
local function socle(m, camp, P)
	local base
	if camp == "J" then
		base = cyl(m, V(0, 0.28, 0), 0.46, 3.5, P.socle, MARBRE)
		cyl(m, V(0, 0.1, 0), 0.2, 3.72, P.or_, MET)
		cyl(m, V(0, 0.53, 0), 0.06, 3.0, P.tabard, Enum.Material.SmoothPlastic)
		cyl(m, V(0, 0.565, 0), 0.04, 2.6, P.socle, MARBRE)
		for i = 0, 3 do
			local a = i * math.pi / 2
			part(m, CFrame.new(math.cos(a) * 1.62, 0.36, math.sin(a) * 1.62) * CFrame.Angles(0, -a, 0), V(0.34, 0.22, 0.34), P.or_, MET)
		end
	else
		base = part(m, CFrame.new(0, 0.28, 0) * CFrame.Angles(0, math.rad(45), 0), V(2.9, 0.46, 2.9), P.socle, MARBRE)
		part(m, CFrame.new(0, 0.1, 0) * CFrame.Angles(0, math.rad(45), 0), V(3.12, 0.2, 3.12), P.or_, MET)
		part(m, CFrame.new(0, 0.53, 0) * CFrame.Angles(0, math.rad(45), 0), V(2.4, 0.06, 2.4), P.tabard2, Enum.Material.SmoothPlastic)
		for i = 0, 3 do
			local a = i * math.pi / 2
			coin(m, CFrame.new(math.cos(a) * 2.0, 0.42, math.sin(a) * 2.0) * CFrame.Angles(0, -a + math.pi / 2, 0), V(0.3, 0.5, 0.5), P.or_, MET)
		end
	end
	base.Name = "Socle"
	return base
end

local function corps(m, P, large, robe)
	if robe then
		cyl(m, V(0, 0.95, 0), 0.8, 1.7, P.tabard, TISSU)
		cyl(m, V(0, 1.6, 0), 0.6, 1.35, P.tabard, TISSU)
		cyl(m, V(0, 1.02, 0), 0.08, 1.74, P.or_, MET)
	else
		part(m, CFrame.new(-0.33, 1.1, 0), V(0.48, 1.1, 0.55), P.sombre, MET)
		part(m, CFrame.new(0.33, 1.1, 0), V(0.48, 1.1, 0.55), P.sombre, MET)
		part(m, CFrame.new(-0.33, 0.68, -0.06), V(0.52, 0.28, 0.7), P.armure, MET)
		part(m, CFrame.new(0.33, 0.68, -0.06), V(0.52, 0.28, 0.7), P.armure, MET)
	end
	local w = large and 1.62 or 1.28
	part(m, CFrame.new(0, 2.25, 0), V(w, 1.25, 0.82), P.armure, MET)
	part(m, CFrame.new(0, 2.1, -0.43), V(w * 0.72, 1.3, 0.08), P.tabard, TISSU)
	part(m, CFrame.new(0, 2.5, -0.48), V(w * 0.3, 0.3, 0.05), P.or_, MET)
	part(m, CFrame.new(0, 1.66, 0), V(w + 0.06, 0.2, 0.88), P.or_, MET)
	local ep = large and 0.92 or 0.74
	boule(m, V(-(w / 2 + 0.12), 2.78, 0), ep, P.armure, MET)
	boule(m, V(w / 2 + 0.12, 2.78, 0), ep, P.armure, MET)
	part(m, CFrame.new(-(w / 2 + 0.2), 2.2, 0), V(0.36, 1.0, 0.42), P.armure, MET)
	part(m, CFrame.new(w / 2 + 0.2, 2.2, 0), V(0.36, 1.0, 0.42), P.armure, MET)
	return w
end

local function casque(m, camp, P, style)
	if style == "heaume" then
		cyl(m, V(0, 3.3, 0), 0.85, 0.92, P.armure, MET)
		part(m, CFrame.new(0, 3.36, -0.45), V(0.6, 0.08, 0.04), Color3.new(0.05, 0.05, 0.08), Enum.Material.SmoothPlastic)
		boule(m, V(0, 3.72, 0), 0.9, P.armure, MET).Size = V(0.92, 0.5, 0.92)
	elseif style == "capuche" then
		boule(m, V(0, 3.28, 0), 0.82, P.peau, Enum.Material.SmoothPlastic)
		boule(m, V(0, 3.38, 0.08), 1.0, P.tabard2, TISSU).Size = V(1.0, 1.05, 0.95)
		coin(m, CFrame.new(0, 3.85, 0.22) * CFrame.Angles(math.rad(-20), 0, 0), V(0.6, 0.6, 0.7), P.tabard2, TISSU)
	else
		boule(m, V(0, 3.28, 0), 0.8, P.peau, Enum.Material.SmoothPlastic)
		boule(m, V(0, 3.42, 0.02), 0.9, P.armure, MET).Size = V(0.92, 0.62, 0.92)
		part(m, CFrame.new(0, 3.2, -0.42), V(0.12, 0.5, 0.06), P.armure, MET)
	end
	if style ~= "capuche" then
		if camp == "J" then
			-- cimier a plumet
			part(m, CFrame.new(0, 3.95, 0.05), V(0.14, 0.3, 0.7), P.or_, MET)
			boule(m, V(0, 4.15, 0.25), 0.6, P.plumet, TISSU).Size = V(0.32, 0.55, 1.0)
		else
			-- cornes
			coin(m, CFrame.new(-0.5, 3.75, 0) * CFrame.Angles(0, math.rad(90), math.rad(25)), V(0.16, 0.7, 0.32), P.or_, MET)
			coin(m, CFrame.new(0.5, 3.75, 0) * CFrame.Angles(0, math.rad(-90), math.rad(-25)), V(0.16, 0.7, 0.32), P.or_, MET)
		end
	end
end

local CONSTRUCTEURS = {}
CONSTRUCTEURS.gardien = function(m, camp, P)
	local w = corps(m, P, true)
	casque(m, camp, P, "heaume")
	-- grand bouclier royal
	local b = part(m, CFrame.new(-(w / 2 + 0.45), 2.0, -0.55) * CFrame.Angles(0, math.rad(12), 0), V(0.24, 2.3, 1.55), P.armure, MET)
	part(m, b.CFrame * CFrame.new(-0.13, 0, 0), V(0.04, 2.0, 1.25), P.tabard, Enum.Material.SmoothPlastic)
	part(m, b.CFrame * CFrame.new(-0.16, 0.2, 0) * CFrame.Angles(math.rad(45), 0, 0), V(0.04, 0.55, 0.55), P.or_, MET)
	part(m, b.CFrame * CFrame.new(-0.15, 1.12, 0), V(0.06, 0.12, 1.55), P.or_, MET)
	part(m, b.CFrame * CFrame.new(-0.15, -1.12, 0), V(0.06, 0.12, 1.55), P.or_, MET)
	-- epee
	part(m, CFrame.new(w / 2 + 0.3, 2.75, -0.3), V(0.14, 1.9, 0.06), Color3.fromRGB(220, 226, 236), MET)
	part(m, CFrame.new(w / 2 + 0.3, 1.82, -0.3), V(0.6, 0.1, 0.14), P.or_, MET)
	boule(m, V(w / 2 + 0.3, 1.55, -0.3), 0.2, P.or_, MET)
	-- cape
	part(m, CFrame.new(0, 1.85, 0.5) * CFrame.Angles(math.rad(6), 0, 0), V(1.5, 2.0, 0.08), P.tabard2, TISSU)
end
CONSTRUCTEURS.lancier = function(m, camp, P)
	local w = corps(m, P, false)
	casque(m, camp, P, "casque")
	-- lance inclinee vers l'avant
	local hampe = cyl(m, V(w / 2 + 0.35, 2.6, -0.4), 4.6, 0.14, Color3.fromRGB(120, 86, 52), Enum.Material.Wood, CFrame.Angles(math.rad(-14), 0, 0))
	hampe.CFrame = CFrame.new(w / 2 + 0.35, 2.6, -0.4) * CFrame.Angles(math.rad(-14), 0, 0) * CFrame.Angles(0, 0, math.pi / 2)
	local pointe = part(m, CFrame.new(w / 2 + 0.35, 4.85, -0.97) * CFrame.Angles(math.rad(-14), 0, 0) * CFrame.Angles(0, math.rad(45), 0), V(0.32, 0.7, 0.32), Color3.fromRGB(230, 236, 246), MET)
	pointe.Name = "Pointe"
	part(m, CFrame.new(w / 2 + 0.35, 4.42, -0.86) * CFrame.Angles(math.rad(-14), 0, 0), V(0.4, 0.1, 0.1), P.or_, MET)
	boule(m, V(w / 2 + 0.35, 4.3, -0.82), 0.3, P.tabard, TISSU).Size = V(0.1, 0.5, 0.5)
	-- rondache
	part(m, CFrame.new(-(w / 2 + 0.42), 2.15, -0.25), V(0.16, 1.15, 1.15), P.armure, MET, Enum.PartType.Cylinder)
	part(m, CFrame.new(-(w / 2 + 0.52), 2.15, -0.25), V(0.06, 0.8, 0.8), P.tabard, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	boule(m, V(-(w / 2 + 0.56), 2.15, -0.25), 0.25, P.or_, MET)
end
CONSTRUCTEURS.mage = function(m, camp, P)
	local w = corps(m, P, false, true)
	casque(m, camp, P, "capuche")
	part(m, CFrame.new(0, 2.0, -0.44), V(0.2, 1.5, 0.05), P.or_, MET)
	-- baton et cristal
	cyl(m, V(w / 2 + 0.4, 2.3, -0.3), 3.6, 0.14, Color3.fromRGB(70, 52, 40), Enum.Material.Wood)
	local cr = part(m, CFrame.new(w / 2 + 0.4, 4.35, -0.3) * CFrame.Angles(math.rad(45), math.rad(45), 0), V(0.5, 0.5, 0.5), P.lueur, NEON)
	cr.Name = "Cristal"
	for i = 0, 2 do
		local a = i * 2 * math.pi / 3
		part(m, CFrame.new(w / 2 + 0.4 + math.cos(a) * 0.3, 4.05, -0.3 + math.sin(a) * 0.3) * CFrame.Angles(0, -a, math.rad(20)), V(0.08, 0.5, 0.08), P.or_, MET)
	end
	-- anneau runique flottant
	local an = cyl(m, V(0, 0.75, 0), 0.05, 2.5, P.lueur, NEON)
	an.Transparency = 0.45; an.Name = "Runes"
end
CONSTRUCTEURS.eclaireur = function(m, camp, P)
	local w = corps(m, P, false)
	casque(m, camp, P, "capuche")
	-- cape flottante et echarpe
	part(m, CFrame.new(0, 2.0, 0.55) * CFrame.Angles(math.rad(14), 0, 0), V(1.4, 2.3, 0.08), P.tabard2, TISSU).Name = "Cape"
	part(m, CFrame.new(0, 2.85, -0.2), V(1.0, 0.22, 0.9), P.tabard, TISSU)
	-- deux dagues
	for s = -1, 1, 2 do
		part(m, CFrame.new(s * (w / 2 + 0.32), 1.55, -0.45) * CFrame.Angles(math.rad(-35), 0, 0), V(0.1, 0.9, 0.05), Color3.fromRGB(220, 226, 236), MET)
		part(m, CFrame.new(s * (w / 2 + 0.32), 1.75, -0.3), V(0.3, 0.08, 0.1), P.or_, MET)
	end
	-- carquois de dagues dans le dos
	cyl(m, V(0.35, 2.45, 0.5), 0.9, 0.3, P.sombre, Enum.Material.Leather, CFrame.Angles(math.rad(20), 0, 0))
end

local function couronne(m, P)
	cyl(m, V(0, 4.25, 0), 0.22, 0.95, Color3.fromRGB(255, 214, 110), MET)
	for i = 0, 4 do
		local a = i * 2 * math.pi / 5
		coin(m, CFrame.new(math.cos(a) * 0.42, 4.5, math.sin(a) * 0.42) * CFrame.Angles(0, -a, 0), V(0.14, 0.32, 0.18), Color3.fromRGB(255, 214, 110), MET)
	end
	boule(m, V(0, 4.3, -0.48), 0.18, Color3.fromRGB(255, 60, 90), NEON)
end

-- cree la figurine (modele dont la base est a l'origine) ; m.PrimaryPart = socle
function F.Creer(typeU, camp, chef)
	local P = PAL[camp]
	local m = Instance.new("Model")
	m.Name = camp .. "_" .. typeU
	local base = socle(m, camp, P)
	CONSTRUCTEURS[typeU](m, camp, P)
	if chef then couronne(m, P) end
	-- pivot du modele : centre du socle, au sol, tourne vers -Z (le socle cylindrique est lui-meme pivote)
	m.WorldPivot = CFrame.new()
	-- point d'ancrage des effets
	local att = Instance.new("Attachment"); att.Name = "Effets"; att.Position = V(0, 2.2, 0); att.Parent = base
	return m
end

-- vers le sol : figurine renversee (defaite d'une unite)
function F.Couleur(m, c, k)
	for _, p in ipairs(m:GetDescendants()) do
		if p:IsA("BasePart") and p.Material ~= NEON then p.Color = p.Color:Lerp(c, k) end
	end
end

return F
