-- RubyPrismClient : plateau 3D de Ruby Prism (rayons, miroirs, prismes, filtres, cristaux), interface, commandes, tutoriel.
-- Affichage et prediction seulement : le serveur reste seul juge des mouvements, du temps et de la reussite.
-- Le plateau est construit localement (visible par ce joueur uniquement), loin au-dessus du Salon Rubis.
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local CAS = game:GetService("ContextActionService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local AP = script.Parent
local K = require(AP:WaitForChild("InterfaceLuxe"))
local C = require(AP:WaitForChild("RubyPrismConfig"))
local L = require(AP:WaitForChild("RubyPrismLogique"))
local MOD = AP:WaitForChild("ModelesPrism")

local RP = {}
RP.__index = RP
RP.MODE3D = true
RP.TUTORIEL_PROPRE = true

local SONS = {
	souffle = "rbxassetid://9120718279",
	rotation = "rbxasset://sounds/clickfast.wav",
	verre = "rbxassetid://9114618924",
	cristal = "rbxassetid://9116223893",
	victoire = "rbxassetid://9114302017",
	fanfare = "rbxassetid://9114619050",
	erreur = "rbxassetid://9119592127",
	annuler = "rbxasset://sounds/swoosh.wav",
}
RP.SONS = SONS

local ORIGINE = Vector3.new(-213, 720, 138)
local S = 4.2          -- taille d'une case (studs)
local HB = 1.75        -- hauteur des rayons au-dessus du plateau
local MARBRE = "PrestigeMarbreNoir2"
local OR = Color3.fromRGB(214, 170, 92)
local OR_CLAIR = Color3.fromRGB(255, 222, 150)
local NOIR = Color3.fromRGB(16, 12, 18)

local function v2(x, y) return UDim2.fromOffset(x, y) end
local function maintenant() return workspace:GetServerTimeNow() end
local function teinte(c) return (C.COULEURS[c] or C.COULEURS[7]).couleur end
local function noirci(col, k) return col:Lerp(Color3.new(0, 0, 0), k) end

-- ================= OUTILS 3D =================
local function piece(parent, props)
	local p = Instance.new(props.Classe or "Part")
	p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if props.Shape then p.Shape = props.Shape end
	for k, v in pairs(props) do if k ~= "Classe" and k ~= "Shape" then p[k] = v end end
	p.Parent = parent
	return p
end
local function marbre(parent, cf, taille, col, refl)
	return piece(parent, { CFrame = cf, Size = taille, Material = Enum.Material.Marble, MaterialVariant = MARBRE, Color = col or Color3.fromRGB(46, 42, 52), Reflectance = refl or 0.06 })
end
local function dore(parent, cf, taille, col)
	return piece(parent, { CFrame = cf, Size = taille, Material = Enum.Material.Metal, Color = col or OR, Reflectance = 0.1 })
end
local function neon(parent, cf, taille, col, tr)
	return piece(parent, { CFrame = cf, Size = taille, Material = Enum.Material.Neon, Color = col, Transparency = tr or 0 })
end
-- cylindre vertical (axe Y)
local function cylindre(parent, centre, h, d, props)
	props.CFrame = CFrame.new(centre) * CFrame.Angles(0, 0, math.pi / 2)
	props.Size = Vector3.new(h, d, d)
	props.Shape = Enum.PartType.Cylinder
	return piece(parent, props)
end
local function boule(parent, centre, d, props)
	props.CFrame = CFrame.new(centre); props.Size = Vector3.new(d, d, d); props.Shape = Enum.PartType.Ball
	return piece(parent, props)
end
local function maillage(nom, parent, hauteur)
	local m = MOD[nom]:Clone()
	m.Size = m.Size * (hauteur / m.Size.Y)
	m.Anchored = true; m.CanCollide = false; m.CanQuery = false; m.CanTouch = false; m.CastShadow = false
	m.Parent = parent
	return m
end

-- ================= CONSTRUCTION =================
function RP.new(racine, appareil)
	local self = setmetatable({}, RP)
	self.racine = racine
	self.appareil = appareil or "clavier"
	self.connexions = {}
	self.seq = 0
	self.coups = 0
	self.numero = 0
	self.photons = {}
	self.poolRayons, self.poolEclats, self.poolPhotons = {}, {}, {}
	self.curseur = { 0, 0 }
	self.phase = "attente"
	self:preparerEcran()
	self:construireHud()
	self:construireSalle()
	return self
end

-- l'ecran 3D : on masque le fond opaque des menus, les autres interfaces, le flou de profondeur ; on libere la souris
function RP:preparerEcran()
	local gui = self.racine:FindFirstAncestorOfClass("ScreenGui")
	self.gui = gui
	self.masques, self.guisCoupes, self.effetsCoupes = {}, {}, {}
	for _, ch in ipairs(gui:GetChildren()) do
		if ch ~= self.racine and ch:IsA("GuiObject") and ch.Visible then ch.Visible = false; table.insert(self.masques, ch) end
	end
	local pg = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	for _, g in ipairs(pg:GetChildren()) do
		if g:IsA("ScreenGui") and g ~= gui and g.Name ~= "AilePrestigeAvis" then
			if g.Enabled then g.Enabled = false; table.insert(self.guisCoupes, g) end
			for _, ch in ipairs(g:GetChildren()) do
				if ch:IsA("GuiObject") and ch.Visible then ch.Visible = false; table.insert(self.masques, ch) end
			end
		end
	end
	for _, e in ipairs(Lighting:GetChildren()) do
		if e:IsA("DepthOfFieldEffect") and e.Enabled then e.Enabled = false; table.insert(self.effetsCoupes, e) end
	end
	self.modal = K.new("TextButton", { Name = "SourisLibre", Text = "", BackgroundTransparency = 1, Size = v2(0, 0), Modal = true }, self.racine)
	local cam = workspace.CurrentCamera
	self.camAvant = { type = cam.CameraType, cf = cam.CFrame, fov = cam.FieldOfView }
	RP._actif = self
	cam.CameraType = Enum.CameraType.Scriptable
end

function RP:construireSalle()
	local w = Instance.new("Folder")
	w.Name = "RubyPrismPlateau"
	w.Parent = workspace
	self.monde = w
	local o = ORIGINE
	-- sol de la salle (marbre noir) et grand medaillon dore incruste
	marbre(w, CFrame.new(o + Vector3.new(0, -2.4, 0)), Vector3.new(360, 1, 360), Color3.fromRGB(22, 17, 24), 0.04)
	for k, d in ipairs({ 76, 75.2, 62, 61.4 }) do
		local orK = (k % 2 == 1)
		cylindre(w, o + Vector3.new(0, -1.88 + k * 0.004, 0), 0.04, d, { Material = orK and Enum.Material.Metal or Enum.Material.Marble, MaterialVariant = orK and "" or MARBRE,
			Color = orK and Color3.fromRGB(120, 92, 50) or Color3.fromRGB(22, 17, 24) })
	end
	for i = 0, 15 do
		local a = i * math.pi / 8
		local p = o + Vector3.new(math.cos(a) * 33, -1.86, math.sin(a) * 33)
		piece(w, { CFrame = CFrame.new(p) * CFrame.Angles(0, -a + math.pi / 4, 0), Size = Vector3.new(1.3, 0.05, 1.3), Material = Enum.Material.Neon, Color = Color3.fromRGB(150, 10, 40), Transparency = 0.2 })
	end
	-- lumieres d'ambiance
	local l1 = piece(w, { CFrame = CFrame.new(o + Vector3.new(0, 26, 8)), Size = Vector3.new(1, 1, 1), Transparency = 1 })
	local pl = Instance.new("PointLight"); pl.Range = 60; pl.Brightness = 1.1; pl.Color = Color3.fromRGB(255, 214, 170); pl.Shadows = false; pl.Parent = l1
	local l2 = piece(w, { CFrame = CFrame.new(o + Vector3.new(0, 10, -30)), Size = Vector3.new(1, 1, 1), Transparency = 1 })
	local pl2 = Instance.new("PointLight"); pl2.Range = 50; pl2.Brightness = 0.7; pl2.Color = Color3.fromRGB(255, 60, 100); pl2.Shadows = false; pl2.Parent = l2
	-- poussiere doree en suspension
	local brume = piece(w, { CFrame = CFrame.new(o + Vector3.new(0, 4, 0)), Size = Vector3.new(60, 2, 60), Transparency = 1 })
	local pe = Instance.new("ParticleEmitter")
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	pe.Color = ColorSequence.new(Color3.fromRGB(255, 210, 140), Color3.fromRGB(255, 120, 150))
	pe.LightEmission = 1; pe.Rate = 6; pe.Lifetime = NumberRange.new(4, 7); pe.Speed = NumberRange.new(0.2, 0.6)
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.18), NumberSequenceKeypoint.new(1, 0) })
	pe.SpreadAngle = Vector2.new(180, 180); pe.Transparency = NumberSequence.new(0.3); pe.Parent = brume
	self.brume = pe
end

-- position monde d'une case (gx, gy) a la hauteur h
function RP:pos(gx, gy, h)
	local n = self.n
	return Vector3.new(ORIGINE.X + (gx - (n - 1) / 2) * S, ORIGINE.Y + (h or 0), ORIGINE.Z + (gy - (n - 1) / 2) * S)
end

function RP:construirePlateau()
	if self.plateau then self.plateau:Destroy() end
	local pf = Instance.new("Folder")
	pf.Name = "Plateau"
	pf.Parent = self.monde
	self.plateau = pf
	local n = self.n
	local W = n * S
	local o = ORIGINE
	local avant = 3.6       -- rebord avant (socles de la serie)
	-- socle de marbre noir et cadre dore a double filet
	marbre(pf, CFrame.new(o + Vector3.new(0, -0.95, avant / 2)), Vector3.new(W + 4.4, 1.8, W + 4.4 + avant), Color3.fromRGB(26, 22, 30), 0.05)
	marbre(pf, CFrame.new(o + Vector3.new(0, -1.75, avant / 2)), Vector3.new(W + 6, 0.5, W + 6 + avant), Color3.fromRGB(18, 14, 20))
	local function barre(cx, cz, lx, lz, h, ep, col)
		dore(pf, CFrame.new(o + Vector3.new(cx, h, cz)), Vector3.new(lx, ep, lz), col)
	end
	local r1, r2 = W / 2 + 0.55, W / 2 + 1.75
	for _, r in ipairs({ r1, r2 }) do
		local ep = (r == r1) and 0.32 or 0.5
		barre(0, -r, 2 * r + 0.5, 0.42, 0.1, ep)
		barre(0, r + avant, 2 * r + 0.5, 0.42, 0.1, ep)
		barre(-r, avant / 2, 0.42, 2 * r + avant + 0.5, 0.1, ep)
		barre(r, avant / 2, 0.42, 2 * r + avant + 0.5, 0.1, ep)
	end
	barre(0, W / 2 + 0.55, W + 1.5, 0.3, 0.05, 0.2)
	-- rosaces d'angle avec gemme
	for _, cx in ipairs({ -1, 1 }) do
		for _, cz in ipairs({ -1, 1 }) do
			local p = o + Vector3.new(cx * (W / 2 + 1.15), 0.32, (cz < 0) and -(W / 2 + 1.15) or (W / 2 + 1.15 + avant))
			piece(pf, { CFrame = CFrame.new(p) * CFrame.Angles(0, math.pi / 4, 0), Size = Vector3.new(1.7, 0.36, 1.7), Material = Enum.Material.Metal, Color = OR })
			piece(pf, { CFrame = CFrame.new(p + Vector3.new(0, 0.28, 0)) * CFrame.Angles(0, math.pi / 4, 0), Size = Vector3.new(0.8, 0.3, 0.8), Material = Enum.Material.Glass, Color = Color3.fromRGB(200, 14, 50), Reflectance = 0.3 })
		end
	end
	-- cimier : eventail Art deco et grand rubis au milieu du bord du haut
	local cim = o + Vector3.new(0, 0.3, -(W / 2 + 1.75))
	for i = 0, 8 do
		local a = math.rad(180 * i / 8)
		local dir = Vector3.new(math.cos(a), 0, -math.sin(a))
		local p1, p2 = cim + dir * 1.2, cim + dir * ((i % 2 == 0) and 3.4 or 2.6)
		piece(pf, { CFrame = CFrame.lookAt((p1 + p2) / 2, p2), Size = Vector3.new(0.18, 0.16, (p2 - p1).Magnitude), Material = Enum.Material.Metal, Color = OR })
	end
	piece(pf, { CFrame = CFrame.new(cim + Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, math.pi / 4, 0), Size = Vector3.new(2.1, 0.5, 2.1), Material = Enum.Material.Metal, Color = OR })
	local gemmeCimier = maillage("CristalRubisPointe", pf, 2.2)
	gemmeCimier.CFrame = CFrame.new(cim + Vector3.new(0, 0.9, 0)) * CFrame.Angles(math.pi / 2, 0, 0)
	gemmeCimier.Material = Enum.Material.Neon; gemmeCimier.Color = Color3.fromRGB(210, 10, 50)
	-- dalles de marbre noir poli, joints dores et clous aux intersections
	for gx = 0, n - 1 do
		for gy = 0, n - 1 do
			local damier = (gx + gy) % 2 == 0
			marbre(pf, CFrame.new(self:pos(gx, gy, -0.05)), Vector3.new(S - 0.16, 0.2, S - 0.16), damier and Color3.fromRGB(44, 40, 50) or Color3.fromRGB(34, 30, 40), 0.1)
		end
	end
	for k = 0, n do
		local c = -W / 2 + k * S
		dore(pf, CFrame.new(o + Vector3.new(c, 0.02, 0)), Vector3.new(0.09, 0.06, W), OR)
		dore(pf, CFrame.new(o + Vector3.new(0, 0.02, c)), Vector3.new(W, 0.06, 0.09), OR)
	end
	for kx = 0, n do
		for kz = 0, n do
			piece(pf, { CFrame = CFrame.new(o + Vector3.new(-W / 2 + kx * S, 0.06, -W / 2 + kz * S)) * CFrame.Angles(0, math.pi / 4, 0), Size = Vector3.new(0.34, 0.08, 0.34), Material = Enum.Material.Metal, Color = OR_CLAIR })
		end
	end
	-- socles de la serie (Hyper : 3 enigmes ; sinon 1) sur le rebord avant
	self.socles = {}
	local nbS = self.serie or 1
	for k = 1, nbS do
		local x = (k - (nbS + 1) / 2) * 3.4
		local p = o + Vector3.new(x, 0.05, W / 2 + 1.75 + avant / 2)
		cylindre(pf, p, 0.3, 2.2, { Material = Enum.Material.Metal, Color = OR })
		cylindre(pf, p + Vector3.new(0, 0.12, 0), 0.12, 1.5, { Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(8, 5, 8) })
		local g = maillage("CristalRubisPointe", pf, 1.6)
		g.CFrame = CFrame.new(p + Vector3.new(0, 0.95, 0))
		g.Material = Enum.Material.Glass; g.Color = Color3.fromRGB(60, 10, 20); g.Transparency = 0.6
		self.socles[k] = g
	end
	-- curseur (case survolee ou choisie a la manette)
	local cur = Instance.new("Folder"); cur.Name = "Curseur"; cur.Parent = pf
	self.curseurParts = {}
	for k = 1, 4 do
		self.curseurParts[k] = piece(cur, { Size = Vector3.new(1, 0.12, 0.16), Material = Enum.Material.Neon, Color = OR_CLAIR, Transparency = 1 })
	end
	self.dossierRayons = Instance.new("Folder"); self.dossierRayons.Name = "Rayons"; self.dossierRayons.Parent = pf
	self.poolRayons, self.poolEclats, self.poolPhotons = {}, {}, {}
	self:construireElements()
end

-- ================= ELEMENTS =================
local function ajouterPivot(v, partie, centre)
	v.pivot = v.pivot or {}
	table.insert(v.pivot, { p = partie, rel = CFrame.new(centre):ToObjectSpace(partie.CFrame) })
end

function RP:construireElements()
	self.vis = {}
	local pf = self.plateau
	for i, e in ipairs(self.p.elements) do
		local v = { e = e }
		self.vis[i] = v
		local c = self:pos(e.x, e.y, 0.06)
		local f = Instance.new("Folder"); f.Name = e.t .. "_" .. i; f.Parent = pf
		v.dossier = f
		if e.t == "source" then
			local col = teinte(e.c)
			cylindre(f, c + Vector3.new(0, 0.18, 0), 0.36, 3.0, { Material = Enum.Material.Metal, Color = OR })
			marbre(f, CFrame.new(c + Vector3.new(0, 0.85, 0)), Vector3.new(2.4, 1.0, 2.4), Color3.fromRGB(30, 26, 34), 0.12)
			cylindre(f, c + Vector3.new(0, 1.38, 0), 0.08, 2.6, { Material = Enum.Material.Metal, Color = OR })
			local dir = Vector3.new(L.DX[e.d], 0, L.DY[e.d])
			local cr = maillage("CristalRubisPointe", f, 2.4)
			cr.CFrame = CFrame.lookAt(c + Vector3.new(0, HB, 0), c + Vector3.new(0, HB, 0) + dir) * CFrame.Angles(-math.pi / 2, 0, 0)
			cr.Material = Enum.Material.Neon; cr.Color = col
			for _, k in ipairs({ -0.55, 0.35 }) do
				local pc = c + Vector3.new(0, HB, 0) + dir * k
				piece(f, { CFrame = CFrame.lookAt(pc, pc + dir) * CFrame.Angles(0, math.pi / 2, 0), Size = Vector3.new(0.16, 1.2, 1.2), Shape = Enum.PartType.Cylinder, Material = Enum.Material.Metal, Color = OR })
			end
			local pl = Instance.new("PointLight"); pl.Range = 11; pl.Brightness = 1.4; pl.Color = col; pl.Shadows = false; pl.Parent = cr
			v.cristal = cr
			-- chevrons lumineux au sol : indiquent la direction d'emission de la source
			for k = 0, 1 do
				local pc = c + dir * (1.2 + k * 0.42) + Vector3.new(0, 0.1, 0)
				piece(f, { CFrame = CFrame.lookAt(pc, pc + dir), Size = Vector3.new(0.95 - k * 0.32, 0.05, 0.22), Material = Enum.Material.Neon, Color = col, Transparency = 0.1 + k * 0.25 })
			end
		elseif e.t == "miroir" or e.t == "prisme" then
			-- socle : anneau dore lumineux si l'element peut pivoter, socle noir rive d'or s'il est fixe
			if e.m then
				cylindre(f, c + Vector3.new(0, 0.12, 0), 0.24, 2.4, { Material = Enum.Material.Metal, Color = OR })
				v.anneau = cylindre(f, c + Vector3.new(0, 0.26, 0), 0.05, 2.7, { Material = Enum.Material.Neon, Color = OR_CLAIR, Transparency = 0.55 })
			else
				cylindre(f, c + Vector3.new(0, 0.14, 0), 0.28, 2.4, { Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(14, 10, 14), Reflectance = 0.2 })
				for k = 0, 3 do
					local a = k * math.pi / 2 + math.pi / 4
					boule(f, c + Vector3.new(math.cos(a) * 0.95, 0.32, math.sin(a) * 0.95), 0.32, { Material = Enum.Material.Metal, Color = OR })
				end
			end
			local centre = c + Vector3.new(0, 0, 0)
			local function pp(cf, taille, props)
				props.CFrame = CFrame.new(centre) * cf
				props.Size = taille
				local p = piece(f, props)
				ajouterPivot(v, p, centre)
				return p
			end
			local L2 = S * 0.84
			if e.t == "miroir" then
				pp(CFrame.new(0, 1.5, 0), Vector3.new(L2 - 0.3, 2.3, 0.14), { Material = Enum.Material.Glass, Color = Color3.fromRGB(215, 225, 238), Reflectance = 0.75, Transparency = 0.05 })
				pp(CFrame.new(0, 1.5, 0), Vector3.new(L2 - 0.3, 2.3, 0.06), { Material = Enum.Material.Metal, Color = Color3.fromRGB(160, 168, 180), Reflectance = 0.5 })
				pp(CFrame.new(0, 2.72, 0), Vector3.new(L2, 0.18, 0.3), { Material = Enum.Material.Metal, Color = e.m and OR or Color3.fromRGB(150, 116, 60) })
				pp(CFrame.new(0, 0.3, 0), Vector3.new(L2, 0.18, 0.3), { Material = Enum.Material.Metal, Color = e.m and OR or Color3.fromRGB(150, 116, 60) })
				for _, sx in ipairs({ -1, 1 }) do
					pp(CFrame.new(sx * L2 / 2, 1.5, 0), Vector3.new(0.2, 2.6, 0.32), { Material = Enum.Material.Metal, Color = e.m and OR or Color3.fromRGB(150, 116, 60) })
					pp(CFrame.new(sx * L2 / 2, 2.95, 0), Vector3.new(0.34, 0.34, 0.34), { Shape = Enum.PartType.Ball, Material = Enum.Material.Metal, Color = OR_CLAIR })
				end
			else
				pp(CFrame.new(0, 1.45, 0), Vector3.new(2.3, 2.3, 2.3), { Material = Enum.Material.Glass, Color = Color3.fromRGB(235, 225, 250), Transparency = 0.5, Reflectance = 0.25 })
				v.lame = pp(CFrame.new(0, 1.45, 0), Vector3.new(3.1, 2.1, 0.08), { Material = Enum.Material.Neon, Color = Color3.fromRGB(255, 235, 255), Transparency = 0.5 })
				for _, y in ipairs({ 0.27, 2.63 }) do
					for k = 0, 3 do
						local a = k * math.pi / 2
						pp(CFrame.Angles(0, a, 0) * CFrame.new(0, y, 1.18), Vector3.new(2.5, 0.14, 0.14), { Material = Enum.Material.Metal, Color = e.m and OR or Color3.fromRGB(150, 116, 60) })
					end
				end
				pp(CFrame.new(0, 2.85, 0), Vector3.new(0.5, 0.5, 0.5), { Shape = Enum.PartType.Ball, Material = Enum.Material.Glass, Color = Color3.fromRGB(200, 14, 50), Reflectance = 0.3 })
			end
			v.centre = centre
			local o = e.m and (self.etat[i] or 0) or e.o
			v.angle = (o == 0) and math.rad(45) or math.rad(-45)
			self:poserPivot(v)
		elseif e.t == "filtre" then
			local col = teinte(e.c)
			cylindre(f, c + Vector3.new(0, 0.15, 0), 0.3, 2.5, { Material = Enum.Material.Metal, Color = OR })
			cylindre(f, c + Vector3.new(0, 1.55, 0), 2.4, 2.0, { Material = Enum.Material.Glass, Color = col, Transparency = 0.45, Reflectance = 0.2 })
			v.coeur = cylindre(f, c + Vector3.new(0, 1.55, 0), 2.2, 0.55, { Material = Enum.Material.Neon, Color = col, Transparency = 0.35 })
			for _, y in ipairs({ 0.38, 2.75 }) do cylindre(f, c + Vector3.new(0, y, 0), 0.16, 2.2, { Material = Enum.Material.Metal, Color = OR }) end
			for k = 0, 3 do
				local a = k * math.pi / 2 + math.pi / 4
				piece(f, { CFrame = CFrame.new(c + Vector3.new(math.cos(a) * 1.02, 1.55, math.sin(a) * 1.02)), Size = Vector3.new(0.14, 2.4, 0.14), Material = Enum.Material.Metal, Color = OR })
			end
		elseif e.t == "cristal" then
			local col = teinte(e.c)
			cylindre(f, c + Vector3.new(0, 0.18, 0), 0.36, 2.6, { Material = Enum.Material.Metal, Color = OR })
			cylindre(f, c + Vector3.new(0, 0.58, 0), 0.5, 2.0, { Material = Enum.Material.Marble, MaterialVariant = MARBRE, Color = Color3.fromRGB(30, 26, 34) })
			v.anneau = cylindre(f, c + Vector3.new(0, 0.86, 0), 0.08, 2.15, { Material = Enum.Material.Neon, Color = col, Transparency = 0.15 })
			-- petites pierres : les couleurs qui composent la teinte demandee
			local bits = {}
			for _, b in ipairs({ 1, 2, 4 }) do if bit32.band(e.c, b) ~= 0 then bits[#bits + 1] = b end end
			if #bits > 1 then
				for k, b in ipairs(bits) do
					local a = math.rad(90 + (k - (#bits + 1) / 2) * 34)
					boule(f, c + Vector3.new(math.cos(a) * 1.2, 0.5, math.sin(a) * 1.2), 0.36, { Material = Enum.Material.Neon, Color = teinte(b) })
				end
			end
			for k = 0, 3 do
				local a = k * math.pi / 2
				piece(f, { CFrame = CFrame.new(c + Vector3.new(math.cos(a) * 0.72, 1.1, math.sin(a) * 0.72)) * CFrame.Angles(0, -a, math.rad(18)), Size = Vector3.new(0.16, 0.8, 0.16), Material = Enum.Material.Metal, Color = OR })
			end
			local cr = maillage("CristalRubisPointe", f, 3.4)
			v.base = c + Vector3.new(0, 2.45, 0)
			cr.CFrame = CFrame.new(v.base)
			v.cristal = cr
			local pl = Instance.new("PointLight"); pl.Range = 10; pl.Brightness = 2; pl.Color = col; pl.Shadows = false; pl.Enabled = false; pl.Parent = cr
			v.lumiere = pl
			local pe = Instance.new("ParticleEmitter")
			pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
			pe.Color = ColorSequence.new(col, Color3.new(1, 1, 1)); pe.LightEmission = 1; pe.Rate = 0
			pe.Lifetime = NumberRange.new(0.6, 1.4); pe.Speed = NumberRange.new(2, 6); pe.SpreadAngle = Vector2.new(180, 180)
			pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 0) }); pe.Drag = 3
			pe.Parent = cr
			v.particules = pe
			v.allume = false
			self:majCristal(v, 0)
		elseif e.t == "obsidienne" then
			local m = maillage("ObsidienneBloc", f, 2.4)
			local r = Random.new(e.x * 31 + e.y * 17)
			m.CFrame = CFrame.new(c + Vector3.new(0, 1.15, 0)) * CFrame.Angles(0, r:NextNumber(0, math.pi * 2), 0)
			m.Reflectance = 0.3
			cylindre(f, c + Vector3.new(0, 0.06, 0), 0.08, 3.0, { Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(10, 6, 12) })
			-- liseré violet sombre : distingue nettement l'obstacle des cristaux
			cylindre(f, c + Vector3.new(0, 0.1, 0), 0.04, 3.2, { Material = Enum.Material.Neon, Color = Color3.fromRGB(90, 66, 118), Transparency = 0.35 })
		elseif e.t == "sceau" then
			cylindre(f, c + Vector3.new(0, 0.3, 0), 0.6, 2.4, { Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(10, 6, 10), Reflectance = 0.25 })
			v.anneau = cylindre(f, c + Vector3.new(0, 0.62, 0), 0.06, 2.55, { Material = Enum.Material.Neon, Color = Color3.fromRGB(110, 0, 24), Transparency = 0.2 })
			for k = 0, 5 do
				local a = k * math.pi / 3
				piece(f, { CFrame = CFrame.new(c + Vector3.new(math.cos(a) * 1.05, 0.64, math.sin(a) * 1.05)) * CFrame.Angles(0, -a, 0), Size = Vector3.new(0.12, 0.05, 0.45), Material = Enum.Material.Neon, Color = Color3.fromRGB(160, 0, 30) })
			end
			local g = maillage("GrappeRubis", f, 2.0)
			g.CFrame = CFrame.new(c + Vector3.new(0, 1.6, 0))
			g.Material = Enum.Material.SmoothPlastic; g.Color = Color3.fromRGB(14, 10, 16); g.Reflectance = 0.35
			v.cristal = g
		end
	end
end

function RP:poserPivot(v)
	if not v.pivot then return end
	local cf = CFrame.new(v.centre) * CFrame.Angles(0, v.angle, 0)
	for _, pr in ipairs(v.pivot) do pr.p.CFrame = cf * pr.rel end
end

-- rotation animee d'un quart de tour (le miroir et le prisme sont symetriques : +90 degres = autre diagonale)
function RP:animerPivot(i)
	local v = self.vis[i]
	if not v or not v.pivot then return end
	local depart = v.angle
	local cible = (v.cibleAngle or v.angle) + math.rad(90)
	v.cibleAngle = cible
	v.anim = { t0 = os.clock(), duree = 0.24, a = depart, b = cible }
	if v.anneau then
		v.anneau.Transparency = 0
		K.tween(v.anneau, 0.4, { Transparency = 0.55 })
	end
end

function RP:majCristal(v, recu)
	local e = v.e
	local ok = recu == e.c
	local cr = v.cristal
	if ok then
		cr.Material = Enum.Material.Neon; cr.Color = teinte(e.c); cr.Transparency = 0.02; cr.Reflectance = 0
		v.lumiere.Enabled = true
		v.particules.Rate = 7
		v.anneau.Transparency = 0
	elseif recu ~= 0 then
		-- couleur recue incorrecte : le cristal luit faiblement de la mauvaise couleur
		cr.Material = Enum.Material.Neon; cr.Color = teinte(recu); cr.Transparency = 0.55; cr.Reflectance = 0
		v.lumiere.Enabled = false
		v.particules.Rate = 0
		v.anneau.Transparency = 0.15
	else
		cr.Material = Enum.Material.Neon; cr.Color = noirci(teinte(e.c), 0.6); cr.Transparency = 0.22; cr.Reflectance = 0
		v.lumiere.Enabled = false
		v.particules.Rate = 0
		v.anneau.Transparency = 0.35
	end
	v.faux = recu ~= 0 and not ok
	if ok and not v.allume then
		v.allume = true
		v.particules:Emit(28)
		v.eclat = os.clock()
	elseif not ok then
		v.allume = false
	end
	return ok
end

-- ================= RAYONS =================
function RP:rayon(k)
	local r = self.poolRayons[k]
	if not r then
		r = {
			coeur = piece(self.dossierRayons, { Material = Enum.Material.Neon, Size = Vector3.new(0.2, 0.2, 1) }),
			halo = piece(self.dossierRayons, { Material = Enum.Material.Neon, Size = Vector3.new(0.7, 0.7, 1), Transparency = 0.8 }),
		}
		self.poolRayons[k] = r
	end
	return r
end

function RP:eclatRayon(k)
	local b = self.poolEclats[k]
	if not b then
		b = piece(self.dossierRayons, { Shape = Enum.PartType.Ball, Material = Enum.Material.Neon, Size = Vector3.new(0.8, 0.8, 0.8), Transparency = 0.3 })
		self.poolEclats[k] = b
	end
	return b
end

function RP:majRayons(t)
	local nb, nbE = 0, 0
	self.photons = {}
	for _, sg in ipairs(t.segments) do
		local p1 = self:pos(sg[1], sg[2], HB)
		local p2 = self:pos(sg[3], sg[4], HB)
		local long = (p2 - p1).Magnitude
		if long > 0.05 then
			nb += 1
			local r = self:rayon(nb)
			local col = teinte(sg[5])
			local cf = CFrame.lookAt((p1 + p2) / 2, p2)
			r.coeur.CFrame = cf; r.coeur.Size = Vector3.new(0.2, 0.2, long); r.coeur.Color = col:Lerp(Color3.new(1, 1, 1), 0.35); r.coeur.Transparency = 0
			r.halo.CFrame = cf; r.halo.Size = Vector3.new(0.75, 0.75, long); r.halo.Color = col; r.halo.Transparency = 0.78
			r.col = col
			table.insert(self.photons, { p1 = p1, dir = (p2 - p1).Unit, long = long, col = col, n = math.max(1, math.floor(long / 3.4)) })
			local fin = sg[6]
			if fin == "miroir" or fin == "prisme" or fin == "filtre" or fin == "cristal" or fin == "sceau" then
				nbE += 1
				local b = self:eclatRayon(nbE)
				b.CFrame = CFrame.new(p2); b.Color = col:Lerp(Color3.new(1, 1, 1), 0.4)
				b.Transparency = 0.25
			end
		end
	end
	for k = nb + 1, #self.poolRayons do
		local r = self.poolRayons[k]
		r.coeur.Transparency = 1; r.halo.Transparency = 1
	end
	for k = nbE + 1, #self.poolEclats do self.poolEclats[k].Transparency = 1 end
	self.nbRayons, self.nbEclats = nb, nbE
end

-- retrace les rayons avec l'etat actuel et met a jour cristaux, sceaux, compteurs
function RP:retracer(silencieux)
	local etat = {}
	for i, o in pairs(self.etat) do etat[i] = o end
	local t = L.Tracer(self.p, etat, false)
	self.trace = t
	self:majRayons(t)
	local nouveaux = 0
	for i, v in ipairs(self.vis) do
		local e = v.e
		if e.t == "cristal" then
			local avant = v.allume
			local ok = self:majCristal(v, t.recu[i] or 0)
			if ok and not avant then nouveaux += 1 end
		elseif e.t == "sceau" then
			local touche = (t.recu[i] or 0) ~= 0
			if touche ~= v.touche then
				v.touche = touche
				v.cristal.Material = touche and Enum.Material.Neon or Enum.Material.SmoothPlastic
				v.cristal.Color = touche and Color3.fromRGB(255, 30, 60) or Color3.fromRGB(14, 10, 16)
				v.anneau.Color = touche and Color3.fromRGB(255, 40, 70) or Color3.fromRGB(110, 0, 24)
				if touche and not silencieux then K.son(SONS.erreur, 0.35, 1); self:avisPlateau("SCEAU NOIR TOUCHÉ : il doit rester dans l'ombre", Color3.fromRGB(255, 80, 100)) end
			end
		end
	end
	if nouveaux > 0 and not silencieux then
		self.chaine = (self.chaine or 0) + nouveaux
		K.son(SONS.cristal, 0.45, 0.9 + 0.12 * t.cristauxOk)
		K.son(SONS.verre, 0.25, 1.2 + 0.1 * t.cristauxOk)
	end
	self:majHud()
	if t.resolu and not self.celebre and (self.local_ or self.phase == "jeu") then self:celebrer() end
	return t
end

-- ================= HUD =================
function RP:construireHud()
	local sc = K.cadre(self.racine, { Name = "RubyPrism", BackgroundTransparency = 1, Size = v2(1920, 1080), ZIndex = 1 })
	self.scene = sc
	-- vignettage sur les bords (le plateau 3D reste au centre)
	for _, cote in ipairs({ { 0, 0 }, { 1, 180 } }) do
		local vg = K.cadre(sc, { Position = UDim2.fromScale(cote[1] == 0 and 0 or 0.5, 0), Size = UDim2.fromScale(0.5, 1), BackgroundColor3 = Color3.fromRGB(8, 1, 4), BackgroundTransparency = 0, ZIndex = 2 })
		local g = K.degrade(vg, Color3.fromRGB(8, 1, 4), Color3.fromRGB(8, 1, 4), cote[2])
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(0.45, 0.55), NumberSequenceKeypoint.new(1, 1) })
	end
	local titre = K.texte(sc, C.TITRE, 52, { Position = v2(960, 46), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(800, 60), ZIndex = 30, TextColor3 = Color3.new(1, 1, 1) })
	K.or_(titre, 90); K.contour(titre, Color3.fromRGB(60, 10, 20), 2)
	self.badge = K.texte(sc, "", 22, { Position = v2(960, 92), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(900, 30), ZIndex = 30, TextColor3 = K.C.rose, FontFace = K.POLICE_FINE })
	-- panneau gauche : temps, mouvements, cristaux
	local g = K.panneau(sc, v2(110, 300), v2(390, 560), { ZIndex = 30 })
	self.panneauStats = g
	local function lbl(par, txt, taille, y, col, props)
		local t = K.texte(par, txt, taille, { Position = v2(0, y), Size = v2(390, taille + 10), TextColor3 = col or K.C.blanc, ZIndex = 32 })
		for k, v in pairs(props or {}) do t[k] = v end
		return t
	end
	K.or_(lbl(g, "TEMPS", 24, 26, K.C.or_))
	self.txtTemps = lbl(g, "0:00", 60, 58, K.C.blanc, { FontFace = K.POLICE_CHIFFRES })
	K.contour(self.txtTemps, Color3.fromRGB(90, 10, 30), 2)
	self.txtLimite = lbl(g, "", 19, 128, K.C.rose, { FontFace = K.POLICE_FINE })
	K.cadre(g, { Position = v2(40, 160), Size = v2(310, 2), BackgroundColor3 = K.C.or_, BackgroundTransparency = 0.5, ZIndex = 32 })
	K.or_(lbl(g, "MOUVEMENTS", 24, 178, K.C.or_))
	self.txtCoups = lbl(g, "0", 66, 210, K.C.blanc, { FontFace = K.POLICE_CHIFFRES })
	self.echelleCoups = K.new("UIScale", { Scale = 1 }, self.txtCoups)
	self.txtPar = lbl(g, "", 20, 288, K.C.rose, { FontFace = K.POLICE_FINE })
	K.cadre(g, { Position = v2(40, 324), Size = v2(310, 2), BackgroundColor3 = K.C.or_, BackgroundTransparency = 0.5, ZIndex = 32 })
	K.or_(lbl(g, "CRISTAUX ALIMENTÉS", 22, 342, K.C.or_))
	self.txtCristaux = lbl(g, "0 / 0", 44, 374, K.C.blanc, { FontFace = K.POLICE_CHIFFRES })
	self.rangeeGemmes = K.cadre(g, { BackgroundTransparency = 1, Position = v2(0, 440), Size = v2(390, 60), ZIndex = 32 })
	self.txtEtat = lbl(g, "", 18, 506, K.C.rose, { FontFace = K.POLICE_FINE, TextWrapped = true, Size = v2(390, 40) })
	-- panneau droit : commandes, legende, actions
	local d = K.panneau(sc, v2(1420, 300), v2(390, 560), { ZIndex = 30 })
	self.panneauDroit = d
	K.or_(lbl(d, "COMMANDES", 24, 26, K.C.or_))
	self.txtCommandes = lbl(d, "", 19, 60, K.C.blanc, { FontFace = K.POLICE_FINE, TextWrapped = true, Size = v2(330, 120), Position = v2(30, 60), TextYAlignment = Enum.TextYAlignment.Top, TextXAlignment = Enum.TextXAlignment.Left })
	K.cadre(d, { Position = v2(40, 190), Size = v2(310, 2), BackgroundColor3 = K.C.or_, BackgroundTransparency = 0.5, ZIndex = 32 })
	K.or_(lbl(d, "LÉGENDE", 22, 204, K.C.or_))
	local leg = {
		{ "◆", "Cristal : à alimenter de SA couleur", K.C.rubisClair },
		{ "/", "Miroir doré : pivote · rivé : fixe", OR_CLAIR },
		{ "◈", "Prisme : traverse ET reflète", Color3.fromRGB(240, 220, 255) },
		{ "●", "Filtre : ne garde que sa couleur", Color3.fromRGB(120, 200, 255) },
		{ "▲", "Obsidienne : absorbe tout", Color3.fromRGB(150, 140, 160) },
		{ "✖", "Sceau noir : jamais éclairé", Color3.fromRGB(255, 70, 90) },
	}
	for k, l in ipairs(leg) do
		local y = 236 + (k - 1) * 30
		K.texte(d, l[1], 20, { Position = v2(30, y), Size = v2(30, 28), TextColor3 = l[3], ZIndex = 32 })
		K.texte(d, l[2], 17, { Position = v2(66, y), Size = v2(300, 28), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = K.C.blanc, FontFace = K.POLICE_FINE, ZIndex = 32 })
	end
	local bA = K.bouton(d, "↶  ANNULER", v2(30, 432), v2(330, 54), "sombre")
	local bR = K.bouton(d, "⟲  RECOMMENCER", v2(30, 494), v2(330, 54), "sombre")
	bA.ZIndex = 33; bR.ZIndex = 33
	for _, b in ipairs({ bA, bR }) do for _, x in ipairs(b:GetDescendants()) do if x:IsA("GuiObject") then x.ZIndex = 34 end end end
	bA.MouseButton1Click:Connect(function() self:annuler() end)
	bR.MouseButton1Click:Connect(function() self:recommencer() end)
	self.bAnnuler, self.bRecommencer = bA, bR
	-- aide du bas, banniere de reussite, avis, voile de transition
	self.txtAide = K.texte(sc, "", 22, { Position = v2(960, 1044), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(1400, 30), ZIndex = 30, TextColor3 = K.C.rose, FontFace = K.POLICE_FINE })
	K.contour(self.txtAide, Color3.fromRGB(20, 2, 8), 2)
	self.txtAvis = K.texte(sc, "", 26, { Position = v2(960, 160), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(1200, 36), ZIndex = 45, TextTransparency = 1 })
	self.contourAvis = K.contour(self.txtAvis, Color3.fromRGB(30, 2, 10), 2, 1)
	local ban = K.cadre(sc, { Position = v2(960, 210), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(1920, 190), BackgroundColor3 = Color3.fromRGB(20, 2, 8), BackgroundTransparency = 1, ZIndex = 44 })
	local gb = K.degrade(ban, K.C.rubisSombre, K.C.rubisSombre, 0)
	gb.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.15), NumberSequenceKeypoint.new(1, 1) })
	self.banniere = ban
	self.txtBanniere = K.texte(ban, "", 92, { Position = v2(960, 70), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(1600, 110), ZIndex = 45, TextTransparency = 1 })
	K.or_(self.txtBanniere, 90)
	self.contourBanniere = K.contour(self.txtBanniere, Color3.fromRGB(70, 6, 24), 3, 1)
	self.txtSousBanniere = K.texte(ban, "", 28, { Position = v2(960, 150), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(1600, 36), ZIndex = 45, TextTransparency = 1, TextColor3 = K.C.orClair })
	self.echelleBanniere = K.new("UIScale", { Scale = 1 }, self.txtBanniere)
	self.flash = K.cadre(sc, { Size = v2(1920, 1080), BackgroundColor3 = Color3.fromRGB(255, 236, 200), BackgroundTransparency = 1, ZIndex = 50 })
	self.voile = K.cadre(sc, { Size = v2(1920, 1080), BackgroundColor3 = Color3.fromRGB(6, 1, 3), BackgroundTransparency = 0, ZIndex = 49 })
	-- panneau du tutoriel (remplace le panneau de gauche)
	local tp = K.panneau(sc, v2(110, 300), v2(390, 560), { ZIndex = 35, Visible = false })
	for _, x in ipairs(tp:GetDescendants()) do if x:IsA("GuiObject") then x.ZIndex = 35 end end
	self.panneauTuto = tp
	self.tutoEtape = K.texte(tp, "", 19, { Position = v2(28, 26), Size = v2(334, 26), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = K.C.rose, ZIndex = 36, FontFace = K.POLICE_FINE })
	self.tutoTitre = K.texte(tp, "", 30, { Position = v2(28, 56), Size = v2(334, 80), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, TextColor3 = Color3.new(1, 1, 1), ZIndex = 36 })
	K.or_(self.tutoTitre)
	K.cadre(tp, { Position = v2(28, 146), Size = v2(334, 2), BackgroundColor3 = K.C.or_, BackgroundTransparency = 0.5, ZIndex = 36 })
	self.tutoTexte = K.texte(tp, "", 22, { Position = v2(28, 164), Size = v2(334, 370), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, ZIndex = 36, FontFace = K.POLICE_FINE })
	self:majAppareil(self.appareil)
end

local COMMANDES = {
	clavier = "Clic : faire pivoter\nFlèches ou ZQSD + Espace\nU : annuler\nR : recommencer",
	manette = "Croix : curseur  ·  A : pivoter\nX : annuler  ·  Y : recommencer\nSelect : quitter",
	tactile = "Touche un élément doré pour le faire pivoter d'un quart de tour.",
}
function RP:majAppareil(app)
	self.appareil = app
	if self.txtCommandes then self.txtCommandes.Text = COMMANDES[app] or COMMANDES.clavier end
	if self.txtAide then
		self.txtAide.Text = (app == "tactile") and "Touche les éléments dorés pour orienter les rayons vers les cristaux"
			or ((app == "manette") and "Croix : curseur  ·  A : pivoter  ·  X : annuler  ·  Y : recommencer" or "Clique sur les miroirs et prismes dorés pour guider la lumière jusqu'aux cristaux")
	end
	self:majCurseur()
end

function RP:avisPlateau(texte, col)
	self.txtAvis.Text = texte
	self.txtAvis.TextColor3 = col or K.C.orClair
	self.txtAvis.TextTransparency = 0
	self.contourAvis.Transparency = 0
	local id = os.clock()
	self.idAvis = id
	task.delay(2.2, function()
		if self.idAvis == id and self.txtAvis.Parent then
			K.tween(self.txtAvis, 0.4, { TextTransparency = 1 })
			K.tween(self.contourAvis, 0.4, { Transparency = 1 })
		end
	end)
end

function RP:majHud()
	local t = self.trace
	if not t then return end
	self.txtCristaux.Text = t.cristauxOk .. " / " .. t.cristaux
	self.txtCoups.Text = tostring(self.coups)
	self.txtPar.Text = self.par and ("Référence : " .. self.par .. " mouvement" .. (self.par > 1 and "s" or "")) or ""
	-- pierres des cristaux (couleur demandee, pleine si alimentee)
	local liste = {}
	for i, v in ipairs(self.vis) do if v.e.t == "cristal" then liste[#liste + 1] = v end end
	if #self.rangeeGemmes:GetChildren() ~= #liste then
		self.rangeeGemmes:ClearAllChildren()
		for k, v in ipairs(liste) do
			local x = 195 + (k - (#liste + 1) / 2) * 56
			local gm = K.losange(self.rangeeGemmes, 34, v2(x, 30), teinte(v.e.c), { ZIndex = 33, Name = "G" .. k })
			K.trait(gm, K.C.or_, 2, 0)
		end
	end
	local faux = 0
	for k, v in ipairs(liste) do
		local gm = self.rangeeGemmes:FindFirstChild("G" .. k)
		if gm then gm.BackgroundTransparency = v.allume and 0 or 0.75 end
		if v.faux then faux += 1 end
	end
	if t.sceauTouche then self.txtEtat.Text = "Un sceau noir reçoit de la lumière !"
	elseif faux > 0 then self.txtEtat.Text = faux .. " cristal" .. (faux > 1 and "aux reçoivent" or " reçoit") .. " une mauvaise couleur"
	else self.txtEtat.Text = "" end
end

-- ================= CAMERA =================
function RP:majCamera()
	if self.detruit then return end
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	local vp = cam.ViewportSize
	if vp.X < 10 then return end
	local W = (self.n or 5) * S + 5
	local profondeur = W + 3.6
	local fov = 36
	local echelle = math.min(vp.X / 1920, vp.Y / 1080)
	local largeurUtile = 880 * echelle
	local hauteurUtile = 800 * echelle
	local tanV = math.tan(math.rad(fov / 2))
	local distV = (profondeur / 2) / (tanV * hauteurUtile / vp.Y)
	local tanH = tanV * vp.X / vp.Y
	local distH = (W / 2) / (tanH * largeurUtile / vp.X)
	local dist = math.max(distV, distH) * 1.08
	local incl = math.rad(30)
	local cible = ORIGINE + Vector3.new(0, 0.6, 1.6)
	local t = os.clock()
	local balance = Vector3.new(math.sin(t * 0.35) * 0.25, 0, math.cos(t * 0.27) * 0.2)
	local punch = self.punch and math.max(0, self.punch - os.clock()) or 0
	cam.FieldOfView = fov - punch * 4
	local posCam = cible + Vector3.new(0, math.cos(incl) * dist, math.sin(incl) * dist) + balance
	local secousse = Vector3.zero
	if self.secousse and os.clock() < self.secousse then secousse = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 0.35 end
	cam.CFrame = CFrame.lookAt(posCam + secousse, cible + secousse)
end

-- ================= ENTREES =================
function RP:caseEcran(pos)
	local cam = workspace.CurrentCamera
	local ray = cam:ScreenPointToRay(pos.X, pos.Y)
	local planY = ORIGINE.Y + 1.0
	if math.abs(ray.Direction.Y) < 1e-4 then return nil end
	local t = (planY - ray.Origin.Y) / ray.Direction.Y
	if t < 0 then return nil end
	local pt = ray.Origin + ray.Direction * t
	local gx = math.floor((pt.X - ORIGINE.X) / S + self.n / 2)
	local gy = math.floor((pt.Z - ORIGINE.Z) / S + self.n / 2)
	if gx < 0 or gy < 0 or gx >= self.n or gy >= self.n then return nil end
	return gx, gy
end

function RP:majCurseur()
	if not self.curseurParts or not self.n then return end
	local visible = self.curseurVisible
	local gx, gy = self.curseur[1], self.curseur[2]
	local c = self:pos(gx, gy, 0.14)
	local i = self.p and self.p.parCase[L.Cle(self.p, gx, gy)]
	local e = i and self.p.elements[i]
	local col = OR_CLAIR
	if e and (e.t == "miroir" or e.t == "prisme") and not e.m then col = Color3.fromRGB(255, 90, 110) end
	local h = S / 2 - 0.15
	local defs = { { 0, -h, 0 }, { 0, h, 0 }, { -h, 0, 90 }, { h, 0, 90 } }
	for k, d in ipairs(defs) do
		local p = self.curseurParts[k]
		p.CFrame = CFrame.new(c + Vector3.new(d[1], 0, d[2])) * CFrame.Angles(0, math.rad(d[3]), 0)
		p.Size = Vector3.new(S - 0.2, 0.1, 0.16)
		p.Color = col
		p.Transparency = visible and 0.1 or 1
	end
end

function RP:actionCase(gx, gy)
	if not self.p then return end
	self.curseur = { gx, gy }
	self:majCurseur()
	local i = self.p.parCase[L.Cle(self.p, gx, gy)]
	if not i then return end
	local e = self.p.elements[i]
	if e.t == "miroir" or e.t == "prisme" then
		if e.m then self:tourner(i)
		else
			K.son(SONS.erreur, 0.2, 1.4)
			self:avisPlateau("Élément rivé d'or : il ne peut pas pivoter", Color3.fromRGB(255, 150, 160))
		end
	end
end

function RP:peutJouer()
	if self.celebre or not self.p then return false end
	if self.local_ then return true end
	return self.phase == "jeu" and maintenant() >= (self.t0 or 0) - 0.1
end

function RP:envoyerAction(data)
	self.seq += 1
	data.seq = self.seq
	if self.envoyer and not self.local_ then self.envoyer(data) end
end

function RP:tourner(i)
	if not self:peutJouer() then return end
	self.etat[i] = 1 - self.etat[i]
	table.insert(self.historique, i)
	self:animerPivot(i)
	K.son(SONS.rotation, 0.55, 0.85 + math.random() * 0.15)
	if self.p.elements[i].t == "prisme" then K.son(SONS.verre, 0.18, 1.5) end
	self.coups += 1
	self.echelleCoups.Scale = 1.2
	K.tween(self.echelleCoups, 0.15, { Scale = 1 })
	self:envoyerAction({ k = "r", i = i })
	self:retracer()
end

function RP:annuler()
	if not self:peutJouer() then return end
	local i = table.remove(self.historique)
	if not i then return end
	self.etat[i] = 1 - self.etat[i]
	self:animerPivot(i)
	K.son(SONS.annuler, 0.3, 1.3)
	self:envoyerAction({ k = "u" })
	self:retracer()
end

function RP:recommencer()
	if not self:peutJouer() then return end
	local change = false
	for i, o in pairs(self.etat) do
		if o ~= self.depart[i] then self.etat[i] = self.depart[i]; self:animerPivot(i); change = true end
	end
	self.historique = {}
	K.son(SONS.annuler, 0.35, 0.8)
	self:envoyerAction({ k = "z" })
	self:retracer()
	if change then self:avisPlateau("Énigme remise à zéro (le compteur de mouvements continue)", K.C.orClair) end
end

function RP:brancherEntrees()
	local KC = Enum.KeyCode
	local dirs = {
		[KC.Up] = { 0, -1 }, [KC.W] = { 0, -1 }, [KC.Z] = { 0, -1 }, [KC.DPadUp] = { 0, -1 },
		[KC.Down] = { 0, 1 }, [KC.S] = { 0, 1 }, [KC.DPadDown] = { 0, 1 },
		[KC.Left] = { -1, 0 }, [KC.A] = { -1, 0 }, [KC.Q] = { -1, 0 }, [KC.DPadLeft] = { -1, 0 },
		[KC.Right] = { 1, 0 }, [KC.D] = { 1, 0 }, [KC.DPadRight] = { 1, 0 },
	}
	local touches = {}
	for k in pairs(dirs) do touches[#touches + 1] = k end
	for _, k in ipairs({ KC.Space, KC.Return, KC.KeypadEnter, KC.E, KC.ButtonA, KC.U, KC.ButtonX, KC.R, KC.ButtonY, KC.Backspace, KC.ButtonSelect }) do touches[#touches + 1] = k end
	CAS:BindActionAtPriority("APPrism", function(_, st, io)
		if st ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Sink end
		local k = io.KeyCode
		if dirs[k] and self.n then
			self.curseurVisible = true
			self.curseur = { math.clamp(self.curseur[1] + dirs[k][1], 0, self.n - 1), math.clamp(self.curseur[2] + dirs[k][2], 0, self.n - 1) }
			self:majCurseur()
			K.son(nil, 0.08, 1.8)
		elseif k == KC.Space or k == KC.Return or k == KC.KeypadEnter or k == KC.E or k == KC.ButtonA then
			self.curseurVisible = true
			self:actionCase(self.curseur[1], self.curseur[2])
		elseif k == KC.U or k == KC.ButtonX then self:annuler()
		elseif k == KC.R or k == KC.ButtonY then self:recommencer()
		elseif k == KC.Backspace or k == KC.ButtonSelect then if self.surQuitter then self.surQuitter() end end
		return Enum.ContextActionResult.Sink
	end, false, 3001, table.unpack(touches))
	-- stick gauche : curseur avec repetition
	local dernierStick = 0
	table.insert(self.connexions, UIS.InputChanged:Connect(function(io, gp)
		if io.UserInputType == Enum.UserInputType.MouseMovement then
			if not self.n then return end
			local gx, gy = self:caseEcran(io.Position)
			if gx then
				self.curseurVisible = true
				if gx ~= self.curseur[1] or gy ~= self.curseur[2] then self.curseur = { gx, gy } end
				self:majCurseur()
			elseif self.curseurVisible and self.appareil == "clavier" then
				self.curseurVisible = false; self:majCurseur()
			end
		elseif io.KeyCode == Enum.KeyCode.Thumbstick1 and self.n then
			local p = io.Position
			if p.Magnitude > 0.6 and os.clock() - dernierStick > 0.18 then
				dernierStick = os.clock()
				local dx, dy = 0, 0
				if math.abs(p.X) > math.abs(p.Y) then dx = p.X > 0 and 1 or -1 else dy = p.Y > 0 and -1 or 1 end
				self.curseurVisible = true
				self.curseur = { math.clamp(self.curseur[1] + dx, 0, self.n - 1), math.clamp(self.curseur[2] + dy, 0, self.n - 1) }
				self:majCurseur()
			end
		end
	end))
	table.insert(self.connexions, UIS.InputBegan:Connect(function(io, gp)
		if gp then return end
		if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
			if not self.n then return end
			local gx, gy = self:caseEcran(io.Position)
			if gx then
				self.curseurVisible = io.UserInputType == Enum.UserInputType.MouseButton1
				self:actionCase(gx, gy)
			end
		end
	end))
end

-- ================= ANIMATION =================
function RP:boucle(dt)
	self:majCamera()
	local now = maintenant()
	local t = os.clock()
	-- pivots en rotation
	if self.vis then
		for _, v in ipairs(self.vis) do
			if v.anim then
				local a = math.clamp((t - v.anim.t0) / v.anim.duree, 0, 1)
				local k = 1 - (1 - a) ^ 3
				if a < 1 then k = k + math.sin(a * math.pi) * 0.08 end
				v.angle = v.anim.a + (v.anim.b - v.anim.a) * k
				if a >= 1 then v.angle = v.anim.b; v.anim = nil end
				self:poserPivot(v)
			end
			if v.e.t == "cristal" and v.cristal then
				local haut = v.allume and (0.25 + math.sin(t * 2.2 + v.e.x) * 0.12) or 0
				local tour = (t * (v.allume and 0.9 or 0.25) + v.e.x * 0.7) % (math.pi * 2)
				local ech = 1
				if v.eclat and t - v.eclat < 0.5 then ech = 1 + math.sin((t - v.eclat) / 0.5 * math.pi) * 0.18 end
				v.cristal.CFrame = CFrame.new(v.base + Vector3.new(0, haut, 0)) * CFrame.Angles(0, tour, 0)
				if v.faux then v.anneau.Transparency = 0.15 + 0.6 * (0.5 + 0.5 * math.sin(t * 9)) end
				if v.lumiere.Enabled then v.lumiere.Brightness = 1.6 + 0.6 * math.sin(t * 3 + v.e.y) end
			elseif v.e.t == "source" and v.cristal then
				v.cristal.Transparency = 0.05 + 0.1 * math.sin(t * 4 + v.e.x)
			elseif v.e.t == "sceau" and v.touche then
				v.anneau.Transparency = 0.5 + 0.5 * math.sin(t * 14)
			end
		end
	end
	-- rayons : scintillement et photons qui voyagent le long du trajet
	for k = 1, self.nbRayons or 0 do
		local r = self.poolRayons[k]
		r.halo.Transparency = 0.74 + 0.06 * math.sin(t * 7 + k)
	end
	for k = 1, self.nbEclats or 0 do
		local b = self.poolEclats[k]
		local s = 0.75 + 0.22 * math.sin(t * 10 + k)
		b.Size = Vector3.new(s, s, s)
	end
	local np = 0
	for _, ph in ipairs(self.photons) do
		for j = 1, ph.n do
			np += 1
			local b = self.poolPhotons[np]
			if not b then
				b = piece(self.dossierRayons, { Shape = Enum.PartType.Ball, Material = Enum.Material.Neon, Size = Vector3.new(0.42, 0.42, 0.42) })
				self.poolPhotons[np] = b
			end
			local d = (t * 13 + (j - 1) * ph.long / ph.n) % ph.long
			b.CFrame = CFrame.new(ph.p1 + ph.dir * d)
			b.Color = ph.col:Lerp(Color3.new(1, 1, 1), 0.6)
			b.Transparency = 0.1
		end
	end
	for k = np + 1, #self.poolPhotons do self.poolPhotons[k].Transparency = 1 end
	-- chronometre
	if self.p and self.txtTemps then
		if not self.local_ and self.t0 then
			local fin = self.tFin or now
			self.txtTemps.Text = C.Temps(math.max(0, fin - self.t0))
			if self.finSerie then
				local reste = self.finSerie - now
				self.txtLimite.Text = "Série Hyper : " .. C.Temps(math.max(0, reste)) .. " restantes"
				self.txtLimite.TextColor3 = (reste < 60) and K.C.rouge or K.C.rose
			end
		elseif self.local_ then
			self.txtTemps.Text = C.Temps(os.clock() - (self.tLocal or os.clock()))
		end
	end
	if self.aideJusqua and os.clock() > self.aideJusqua then
		self.aideJusqua = nil
		K.tween(self.txtAide, 0.8, { TextTransparency = 1 })
	end
end

-- ================= CELEBRATION =================
function RP:celebrer()
	self.celebre = true
	self.tFin = maintenant()
	self.curseurVisible = false
	self:majCurseur()
	-- cristaux : salve d'etincelles et pulsation
	for _, v in ipairs(self.vis) do
		if v.e.t == "cristal" then
			v.particules:Emit(45)
			v.eclat = os.clock()
			v.lumiere.Brightness = 4
		end
	end
	-- rayons qui blanchissent un instant
	for k = 1, self.nbRayons or 0 do
		local r = self.poolRayons[k]
		r.halo.Color = Color3.new(1, 0.95, 0.85)
		task.delay(0.6, function() if r.col and r.halo.Parent then K.tween(r.halo, 0.6, { Color = r.col }) end end)
	end
	-- onde doree qui balaie le plateau
	local W = self.n * S
	local onde = piece(self.plateau, { CFrame = CFrame.new(ORIGINE + Vector3.new(0, 0.35, 0)) * CFrame.Angles(0, 0, math.pi / 2), Size = Vector3.new(0.12, 2, 2), Shape = Enum.PartType.Cylinder, Material = Enum.Material.Neon, Color = OR_CLAIR, Transparency = 0.15 })
	K.tween(onde, 1.3, { Size = Vector3.new(0.12, W * 1.9, W * 1.9), Transparency = 1 })
	task.delay(1.4, function() onde:Destroy() end)
	local gerbe = piece(self.plateau, { CFrame = CFrame.new(ORIGINE + Vector3.new(0, 2, 0)), Size = Vector3.new(W, 1, W), Transparency = 1 })
	local pe = Instance.new("ParticleEmitter")
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	pe.Color = ColorSequence.new(OR_CLAIR, Color3.fromRGB(255, 80, 120)); pe.LightEmission = 1; pe.Rate = 0
	pe.Lifetime = NumberRange.new(1, 2.2); pe.Speed = NumberRange.new(6, 16); pe.SpreadAngle = Vector2.new(60, 60); pe.Acceleration = Vector3.new(0, -9, 0)
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 0) }); pe.EmissionDirection = Enum.NormalId.Top
	pe.Parent = gerbe
	pe:Emit(120)
	task.delay(3, function() gerbe:Destroy() end)
	-- socle de la serie : le cristal prend sa couleur
	local sc = self.socles and self.socles[math.min(#self.socles, math.max(1, self.numero or 1))]
	if sc then sc.Material = Enum.Material.Neon; sc.Color = Color3.fromRGB(230, 20, 60); sc.Transparency = 0 end
	self.punch = os.clock() + 0.5
	self.secousse = os.clock() + 0.25
	-- ecran
	self.flash.BackgroundTransparency = 0.55
	K.tween(self.flash, 0.7, { BackgroundTransparency = 1 })
	local parfait = self.par and self.coups <= self.par
	self.txtBanniere.Text = self.local_ and "BRAVO !" or "PRISME ACCOMPLI"
	self.txtSousBanniere.Text = self.local_ and "" or (self.coups .. " mouvement" .. (self.coups > 1 and "s" or "") .. "   ·   référence " .. (self.par or "?") ..
		"   ·   " .. C.Temps((self.tFin or maintenant()) - (self.t0 or maintenant())) .. (parfait and "   ·   ★ MOUVEMENTS PARFAITS ★" or ""))
	self.banniere.BackgroundTransparency = 0.2
	self.txtBanniere.TextTransparency = 0; self.contourBanniere.Transparency = 0; self.txtSousBanniere.TextTransparency = 0
	self.echelleBanniere.Scale = 0.5
	K.tween(self.echelleBanniere, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
	K.son(SONS.victoire, 0.5, 1)
	K.son(SONS.fanfare, 0.4, 1)
	for k = 0, 3 do task.delay(0.12 * k, function() K.son(SONS.cristal, 0.3, 1 + k * 0.25) end) end
	task.delay(2.6, function()
		if not self.txtBanniere.Parent then return end
		K.tween(self.txtBanniere, 0.5, { TextTransparency = 1 })
		K.tween(self.contourBanniere, 0.5, { Transparency = 1 })
		K.tween(self.txtSousBanniere, 0.5, { TextTransparency = 1 })
		K.tween(self.banniere, 0.5, { BackgroundTransparency = 1 })
	end)
end

-- ================= CHARGEMENT D'UNE ENIGME =================
function RP:charger(pub, etat)
	local p = { n = pub.n, elements = {} }
	for i, e in ipairs(pub.elements) do p.elements[i] = { t = e.t, x = e.x, y = e.y, d = e.d, c = e.c, o = e.o, m = e.m } end
	L.Preparer(p)
	self.p = p
	self.n = p.n
	self.par = pub.par
	self.etat = {}
	for i, e in ipairs(p.elements) do
		if e.m then
			local o = etat and etat[i]
			self.etat[i] = (type(o) == "number" and o >= 0) and o or 0
		end
	end
	self.depart = table.clone(self.etat)
	self.historique = {}
	self.celebre = false
	self.tFin = nil
	self.chaine = 0
	self:construirePlateau()
	-- curseur sur le premier element mobile
	local premier = p.mobiles[1] and p.elements[p.mobiles[1]]
	self.curseur = premier and { premier.x, premier.y } or { 0, 0 }
	self.curseurVisible = self.appareil == "manette"
	self:majCurseur()
	self:retracer(true)
	self.voile.BackgroundTransparency = 0
	K.tween(self.voile, 0.6, { BackgroundTransparency = 1 })
	K.son(SONS.souffle, 0.3, 1.1)
end

-- ================= PARTIE (serveur) =================
function RP:Demarrer(info, envoyer)
	self.envoyer = envoyer
	self.local_ = false
	self.serie = info.serie or 1
	self.finSerie = info.finSerie
	self.diff = info.diff or 1
	self.t0 = info.t0
	self.numero = info.numero or 1
	self.coups = 0
	self.phase = "jeu"
	local D = C.DIFFICULTES[self.diff]
	self.badge.Text = (D and D.nom or "") .. "   ·   ÉNIGME " .. self.numero .. " / " .. self.serie
	self:charger(info.enigme, info.etat)
	self.aideJusqua = os.clock() + 7
	self:brancherEntrees()
	self.connexion = RunService.RenderStepped:Connect(function(dt) self:boucle(dt) end)
end

function RP:SurMessage(d)
	if d.type == "prism" then
		if d.numero ~= self.numero then return end
		self.coups = d.coups or self.coups
		if d.seq == self.seq then
			-- etat officiel du serveur : on corrige une prediction refusee (rotation trop rapide, etc.)
			local corrige = false
			for i, o in ipairs(d.etat or {}) do
				if o >= 0 and self.etat[i] ~= nil and self.etat[i] ~= o then self.etat[i] = o; self:animerPivot(i); corrige = true end
			end
			if corrige then self:retracer(true) end
		end
		self:majHud()
		if d.resolu and not self.celebre then self:celebrer() end
	elseif d.type == "enigme" then
		self.numero = d.numero
		self.t0 = d.t0
		self.finSerie = d.finSerie or self.finSerie
		self.coups = 0
		self.phase = "jeu"
		local D = C.DIFFICULTES[self.diff]
		self.badge.Text = (D and D.nom or "") .. "   ·   ÉNIGME " .. self.numero .. " / " .. self.serie
		local socles = {}
		for k, s in ipairs(self.socles or {}) do socles[k] = s.Material == Enum.Material.Neon end
		self.voile.BackgroundTransparency = 1
		K.tween(self.voile, 0.35, { BackgroundTransparency = 0 })
		task.wait(0.38)
		if self.detruit then return end
		self:charger(d.enigme, d.etat)
		for k, allume in ipairs(socles) do
			if allume and self.socles[k] then self.socles[k].Material = Enum.Material.Neon; self.socles[k].Color = Color3.fromRGB(230, 20, 60); self.socles[k].Transparency = 0 end
		end
		self:avisPlateau("ÉNIGME " .. self.numero .. " / " .. self.serie, K.C.orClair)
	end
end

function RP:Arreter()
	self.phase = "fin"
end

function RP:Detruire()
	if self.detruit then return end
	self.detruit = true
	CAS:UnbindAction("APPrism")
	if self.connexion then self.connexion:Disconnect() end
	for _, c in ipairs(self.connexions) do c:Disconnect() end
	if self.monde then self.monde:Destroy() end
	if self.scene then self.scene:Destroy() end
	if self.modal then self.modal:Destroy() end
	for _, o in ipairs(self.masques or {}) do if o.Parent then o.Visible = true end end
	for _, g in ipairs(self.guisCoupes or {}) do if g.Parent then g.Enabled = true end end
	for _, e in ipairs(self.effetsCoupes or {}) do if e.Parent then e.Enabled = true end end
	local cam = workspace.CurrentCamera
	cam.FieldOfView = self.camAvant and self.camAvant.fov or 70
	cam.CameraType = Enum.CameraType.Custom
	if RP._actif == self then RP._actif = nil end
	-- filet de securite : si un rappel tardif remet la camera en mode scriptable, on la rend au joueur
	for _, delai in ipairs({ 0.3, 1.5 }) do
		task.delay(delai, function()
			if RP._actif == nil and cam.CameraType == Enum.CameraType.Scriptable then cam.CameraType = Enum.CameraType.Custom end
		end)
	end
end

-- ================= TUTORIEL INTERACTIF =================
local function el(t, x, y, props)
	local e = { t = t, x = x, y = y }
	for k, v in pairs(props or {}) do e[k] = v end
	return e
end
RP.ETAPES_TUTO = {
	{ titre = "LES RAYONS ET LES MIROIRS", texte = "La lumière part de la source. Touche le miroir doré : il pivote d'un quart de tour.\n\nGuide le rayon jusqu'au cristal rubis pour l'alimenter.",
		p = { n = 5, elements = { el("source", 0, 2, { d = 1, c = 1 }), el("miroir", 2, 2, { m = true }), el("cristal", 2, 0, { c = 1 }), el("obsidienne", 4, 4) } }, depart = { [2] = 1 } },
	{ titre = "ÉLÉMENTS FIXES ET OBSIDIENNE", texte = "Les miroirs rivés d'or sont fixes. L'obsidienne absorbe la lumière.\n\nOriente le miroir doré pour contourner l'obstacle.",
		p = { n = 5, elements = { el("source", 0, 1, { d = 1, c = 1 }), el("miroir", 3, 1, { o = 1 }), el("miroir", 3, 3, { m = true }), el("cristal", 1, 3, { c = 1 }), el("obsidienne", 3, 4), el("obsidienne", 4, 3) } }, depart = { [3] = 1 } },
	{ titre = "LES PRISMES", texte = "Un prisme laisse passer la lumière ET la reflète.\n\nUn seul rayon peut ainsi alimenter deux cristaux.",
		p = { n = 5, elements = { el("source", 2, 4, { d = 0, c = 1 }), el("prisme", 2, 2, { m = true }), el("cristal", 2, 0, { c = 1 }), el("cristal", 0, 2, { c = 1 }), el("obsidienne", 4, 2) } }, depart = { [2] = 0 } },
	{ titre = "FILTRES ET COULEURS", texte = "La lumière blanche contient toutes les couleurs. Un filtre ne laisse passer que la sienne.\n\nChaque cristal doit recevoir exactement SA couleur.",
		p = { n = 5, elements = { el("source", 2, 4, { d = 0, c = 7 }), el("miroir", 2, 2, { m = true }), el("filtre", 1, 2, { c = 1 }), el("cristal", 0, 2, { c = 1 }), el("filtre", 3, 2, { c = 4 }), el("obsidienne", 4, 2) } }, depart = { [2] = 0 } },
	{ titre = "MÉLANGER LES COULEURS", texte = "Les couleurs s'additionnent : rubis + saphir = améthyste.\n\nLes petites pierres au pied d'un cristal indiquent les couleurs à réunir.",
		p = { n = 5, elements = { el("source", 0, 1, { d = 1, c = 1 }), el("source", 4, 3, { d = 3, c = 4 }), el("miroir", 2, 3, { m = true }), el("cristal", 2, 1, { c = 5 }), el("obsidienne", 2, 4) } }, depart = { [3] = 0 } },
	{ titre = "LES SCEAUX NOIRS", texte = "En Hyper, des sceaux noirs ne doivent JAMAIS recevoir de lumière.\n\nAnnuler et Recommencer sont toujours disponibles ; chaque rotation compte comme un mouvement.",
		p = { n = 5, elements = { el("source", 0, 2, { d = 1, c = 1 }), el("miroir", 2, 2, { m = true }), el("cristal", 2, 0, { c = 1 }), el("sceau", 2, 4) } }, depart = { [2] = 1 } },
}

-- ctrl.passer : mis a vrai par le bouton PASSER ou la touche Retour ; fin(passe) appele a la fin
function RP:LancerTutoriel(ctrl, fin)
	self.local_ = true
	self.serie = 1
	self.phase = "jeu"
	self.panneauStats.Visible = false
	self.panneauTuto.Visible = true
	self.badge.Text = "TUTORIEL   ·   sans enjeu"
	self.aideJusqua = os.clock() + 9
	self:brancherEntrees()
	self.connexion = RunService.RenderStepped:Connect(function(dt) self:boucle(dt) end)
	task.spawn(function()
		for i, et in ipairs(RP.ETAPES_TUTO) do
			if ctrl.passer or self.detruit then break end
			self.tutoEtape.Text = "TUTORIEL  ·  ÉTAPE " .. i .. " / " .. #RP.ETAPES_TUTO
			self.tutoTitre.Text = et.titre
			self.tutoTexte.Text = et.texte
			local etat = {}
			for k, e in ipairs(et.p.elements) do if e.m then etat[k] = et.depart[k] or 0 end end
			for k, e in ipairs(et.p.elements) do if e.m == nil and (e.t == "miroir" or e.t == "prisme") then e.o = e.o or 0 end end
			self.coups = 0
			self.tLocal = os.clock()
			self.par = nil
			self:charger(et.p, etat)
			while not self.celebre and not ctrl.passer and not self.detruit do task.wait(0.1) end
			if self.celebre then task.wait(2.2) end
		end
		if not self.detruit then fin(ctrl.passer) end
	end)
end

return RP
