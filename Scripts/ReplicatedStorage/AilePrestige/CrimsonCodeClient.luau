-- CrimsonCodeClient : autel 3D de Crimson Code (plaques de pierre gravees de runes), interface, commandes, tutoriel.
-- Affichage et prediction seulement : le serveur reste seul juge des runes touchees, des delais, des vies et du score.
-- L'autel est construit localement (visible par ce joueur uniquement), loin au-dessus du Salon Rubis.
-- 15/12/2026 (D-67, K-37) : « Passer » le tutoriel rend la main sans attente.
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local CAS = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local AP = script.Parent
local K = require(AP:WaitForChild("InterfaceLuxe"))
local C = require(AP:WaitForChild("CrimsonCodeConfig"))
local L = require(AP:WaitForChild("CrimsonCodeLogique"))
local MOD = AP:WaitForChild("ModelesPrism")

local CC = {}
CC.__index = CC
CC.MODE3D = true
CC.TUTORIEL_PROPRE = true

local SONS = {
	souffle = "rbxassetid://9120718279",
	cristal = "rbxassetid://9116223893",
	verre = "rbxassetid://9114618924",
	victoire = "rbxassetid://9114302017",
	fanfare = "rbxassetid://9114619050",
	erreur = "rbxassetid://9119592127",
	melange = "rbxasset://sounds/swoosh.wav",
	clic = "rbxasset://sounds/clickfast.wav",
}
CC.SONS = SONS

local ORIGINE = Vector3.new(-213, 780, 138)
local PAS = 4.6
local PLAQUE = 3.95
local MARBRE = "PrestigeMarbreNoir2"
local OR = Color3.fromRGB(214, 170, 92)
local OR_CLAIR = Color3.fromRGB(255, 222, 150)
local ROUGE = Color3.fromRGB(255, 40, 70)

local ETATS = {
	repos = { trait = Color3.fromRGB(214, 168, 96), halo = nil, bord = nil, lum = 0, eclat = 1.1 },
	survol = { trait = Color3.fromRGB(255, 226, 165), halo = Color3.fromRGB(255, 200, 110), haloT = 0.82, bord = OR_CLAIR, bordT = 0.55, lum = 0, eclat = 1.3 },
	rouge = { trait = Color3.fromRGB(255, 96, 118), halo = Color3.fromRGB(255, 16, 56), haloT = 0.42, bord = ROUGE, bordT = 0, lum = 3, lumCol = ROUGE, eclat = 1.8 },
	dore = { trait = Color3.fromRGB(255, 240, 190), halo = Color3.fromRGB(255, 186, 60), haloT = 0.42, bord = Color3.fromRGB(255, 200, 90), bordT = 0, lum = 2.4, lumCol = Color3.fromRGB(255, 190, 90), eclat = 1.8 },
	bon = { trait = Color3.fromRGB(255, 246, 220), halo = Color3.fromRGB(255, 120, 90), haloT = 0.5, bord = OR_CLAIR, bordT = 0, lum = 2, lumCol = Color3.fromRGB(255, 200, 150), eclat = 1.7 },
	erreur = { trait = Color3.fromRGB(255, 60, 70), halo = Color3.fromRGB(120, 0, 20), haloT = 0.35, bord = Color3.fromRGB(150, 0, 30), bordT = 0, lum = 2, lumCol = Color3.fromRGB(255, 0, 30), eclat = 1.6 },
	solution = { trait = Color3.fromRGB(255, 150, 160), halo = Color3.fromRGB(255, 30, 70), haloT = 0.5, bord = Color3.fromRGB(255, 90, 120), bordT = 0.2, lum = 1.6, lumCol = ROUGE, eclat = 1.6 },
	eteint = { trait = Color3.fromRGB(110, 86, 60), halo = nil, bord = nil, lum = 0, eclat = 0.8 },
}

local function v2(x, y) return UDim2.fromOffset(x, y) end
local function maintenant() return workspace:GetServerTimeNow() end

-- ================= OUTILS 3D =================
local function piece(parent, props)
	local p = Instance.new("Part")
	p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if props.Shape then p.Shape = props.Shape end
	for k, v in pairs(props) do if k ~= "Shape" then p[k] = v end end
	p.Parent = parent
	return p
end
local function marbre(parent, cf, taille, col, refl)
	return piece(parent, { CFrame = cf, Size = taille, Material = Enum.Material.Marble, MaterialVariant = MARBRE, Color = col or Color3.fromRGB(40, 36, 46), Reflectance = refl or 0.06 })
end
local function dore(parent, cf, taille, col)
	return piece(parent, { CFrame = cf, Size = taille, Material = Enum.Material.Metal, Color = col or OR, Reflectance = 0.1 })
end
local function cylindre(parent, centre, h, d, props)
	props.CFrame = CFrame.new(centre) * CFrame.Angles(0, 0, math.pi / 2)
	props.Size = Vector3.new(h, d, d)
	props.Shape = Enum.PartType.Cylinder
	return piece(parent, props)
end
local function maillage(nom, parent, hauteur)
	local m = MOD[nom]:Clone()
	m.Size = m.Size * (hauteur / m.Size.Y)
	m.Anchored = true; m.CanCollide = false; m.CanQuery = false; m.CanTouch = false; m.CastShadow = false
	m.Parent = parent
	return m
end
local function etincelles(parent, couleurs)
	local pe = Instance.new("ParticleEmitter")
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	pe.Color = couleurs or ColorSequence.new(Color3.fromRGB(255, 220, 150), Color3.fromRGB(255, 60, 90))
	pe.LightEmission = 1; pe.Rate = 0
	pe.Lifetime = NumberRange.new(0.5, 1.1); pe.Speed = NumberRange.new(3, 8); pe.SpreadAngle = Vector2.new(70, 70)
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) }); pe.Drag = 4
	pe.EmissionDirection = Enum.NormalId.Top
	pe.Parent = parent
	return pe
end

-- ================= CONSTRUCTION =================
function CC.new(racine, appareil)
	local self = setmetatable({}, CC)
	self.racine = racine
	self.appareil = appareil or "clavier"
	self.connexions = {}
	self.plaques = {}
	self.parCase = {}
	self.seq = 0
	self.pos = 1
	self.phase = "attente"
	self.curseur = 1
	self.score, self.vies, self.viesMax, self.precision = 0, 3, 3, 0
	self:preparerEcran()
	self:construireHud()
	self:construireSalle()
	return self
end

function CC:preparerEcran()
	local gui = self.racine:FindFirstAncestorOfClass("ScreenGui")
	self.gui = gui
	self.masques, self.guisCoupes, self.effetsCoupes = {}, {}, {}
	for _, ch in ipairs(gui:GetChildren()) do
		if ch ~= self.racine and ch:IsA("GuiObject") and ch.Visible and ch.Name ~= "SourisLibre" then ch.Visible = false; table.insert(self.masques, ch) end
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
	CC._actif = self
	cam.CameraType = Enum.CameraType.Scriptable
end

function CC:construireSalle()
	local w = Instance.new("Folder")
	w.Name = "CrimsonCodeAutel"
	w.Parent = workspace
	self.monde = w
	local o = ORIGINE
	marbre(w, CFrame.new(o + Vector3.new(0, -2.4, 0)), Vector3.new(360, 1, 360), Color3.fromRGB(20, 15, 22), 0.04)
	for k, d in ipairs({ 70, 69.2, 56, 55.4, 30, 29.5 }) do
		local orK = (k % 2 == 1)
		cylindre(w, o + Vector3.new(0, -1.88 + k * 0.004, 0), 0.04, d, { Material = orK and Enum.Material.Metal or Enum.Material.Marble, MaterialVariant = orK and "" or MARBRE,
			Color = orK and Color3.fromRGB(120, 92, 50) or Color3.fromRGB(20, 15, 22) })
	end
	for i = 0, 23 do
		local a = i * math.pi / 12
		local p = o + Vector3.new(math.cos(a) * 31, -1.85, math.sin(a) * 31)
		piece(w, { CFrame = CFrame.new(p) * CFrame.Angles(0, -a + math.pi / 4, 0), Size = Vector3.new(1.1, 0.05, 1.1), Material = Enum.Material.Neon, Color = (i % 2 == 0) and Color3.fromRGB(150, 10, 40) or Color3.fromRGB(150, 110, 50), Transparency = 0.25 })
	end
	self.piliers = {}
	for _, p in ipairs({ { -42, -8 }, { 42, -8 }, { -44, 14 }, { 44, 14 } }) do
		local base = o + Vector3.new(p[1], -1.9, p[2])
		cylindre(w, base + Vector3.new(0, 0.6, 0), 1.2, 4.2, { Material = Enum.Material.Marble, MaterialVariant = MARBRE, Color = Color3.fromRGB(30, 26, 34) })
		cylindre(w, base + Vector3.new(0, 1.25, 0), 0.18, 4.4, { Material = Enum.Material.Metal, Color = OR })
		local cr = maillage("CristalRubisPointe", w, 7.5)
		cr.CFrame = CFrame.new(base + Vector3.new(0, 5, 0)) * CFrame.Angles(0, math.rad(p[1] * 7), 0)
		cr.Material = Enum.Material.Neon; cr.Color = Color3.fromRGB(150, 8, 40); cr.Transparency = 0.15
		table.insert(self.piliers, cr)
	end
	local l1 = piece(w, { CFrame = CFrame.new(o + Vector3.new(0, 24, 10)), Size = Vector3.new(1, 1, 1), Transparency = 1 })
	local pl = Instance.new("PointLight"); pl.Range = 60; pl.Brightness = 0.75; pl.Color = Color3.fromRGB(255, 214, 170); pl.Shadows = false; pl.Parent = l1
	local l2 = piece(w, { CFrame = CFrame.new(o + Vector3.new(0, 9, -28)), Size = Vector3.new(1, 1, 1), Transparency = 1 })
	local pl2 = Instance.new("PointLight"); pl2.Range = 50; pl2.Brightness = 0.8; pl2.Color = Color3.fromRGB(255, 40, 80); pl2.Shadows = false; pl2.Parent = l2
	local brume = piece(w, { CFrame = CFrame.new(o + Vector3.new(0, 4, 0)), Size = Vector3.new(60, 2, 60), Transparency = 1 })
	local pe = Instance.new("ParticleEmitter")
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	pe.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 210, 140)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 50, 90)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 210, 140)) })
	pe.LightEmission = 1; pe.Rate = 7; pe.Lifetime = NumberRange.new(4, 7); pe.Speed = NumberRange.new(0.2, 0.6)
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.18), NumberSequenceKeypoint.new(1, 0) })
	pe.SpreadAngle = Vector2.new(180, 180); pe.Transparency = NumberSequence.new(0.3); pe.Parent = brume
	self.brume = pe
end

function CC:posCase(c, h)
	local t = self.taille
	local ligne, col = (c - 1) // t, (c - 1) % t
	return Vector3.new(ORIGINE.X + (col - (t - 1) / 2) * PAS, ORIGINE.Y + (h or 0), ORIGINE.Z + (ligne - (t - 1) / 2) * PAS)
end

function CC:construireAutel(taille, nbManches, viesMax)
	if self.autel then self.autel:Destroy() end
	self.taille = taille
	local f = Instance.new("Folder"); f.Name = "Autel"; f.Parent = self.monde
	self.autel = f
	local o = ORIGINE
	local W = taille * PAS
	local avant = 3.2
	marbre(f, CFrame.new(o + Vector3.new(0, -0.95, avant / 2 - 0.6)), Vector3.new(W + 4.6, 1.8, W + 5.8 + avant), Color3.fromRGB(26, 22, 30), 0.06)
	marbre(f, CFrame.new(o + Vector3.new(0, -1.75, avant / 2 - 0.6)), Vector3.new(W + 6.2, 0.5, W + 7.4 + avant), Color3.fromRGB(16, 12, 18))
	local zA, zB = -(W / 2 + 2.9), W / 2 + 2.3 + avant - 0.6
	local function cadre(marge, ep, h)
		local x = W / 2 + marge
		dore(f, CFrame.new(o + Vector3.new(0, h, zA - marge + 2.3)), Vector3.new(2 * x + 0.4, ep, 0.4))
		dore(f, CFrame.new(o + Vector3.new(0, h, zB + marge - 2.3)), Vector3.new(2 * x + 0.4, ep, 0.4))
		local lz = (zB + marge - 2.3) - (zA - marge + 2.3)
		local cz = ((zB + marge - 2.3) + (zA - marge + 2.3)) / 2
		dore(f, CFrame.new(o + Vector3.new(-x, h, cz)), Vector3.new(0.4, ep, lz + 0.4))
		dore(f, CFrame.new(o + Vector3.new(x, h, cz)), Vector3.new(0.4, ep, lz + 0.4))
	end
	cadre(0.6, 0.3, 0.08)
	cadre(1.9, 0.46, 0.08)
	for _, sx in ipairs({ -1, 1 }) do
		for _, z in ipairs({ zA + 1.05, zB - 1.05 }) do
			local p = o + Vector3.new(sx * (W / 2 + 1.25), 0.3, z)
			piece(f, { CFrame = CFrame.new(p) * CFrame.Angles(0, math.pi / 4, 0), Size = Vector3.new(1.6, 0.34, 1.6), Material = Enum.Material.Metal, Color = OR })
			piece(f, { CFrame = CFrame.new(p + Vector3.new(0, 0.26, 0)) * CFrame.Angles(0, math.pi / 4, 0), Size = Vector3.new(0.75, 0.3, 0.75), Material = Enum.Material.Glass, Color = Color3.fromRGB(200, 14, 50), Reflectance = 0.3 })
		end
	end
	for k = 0, taille do
		local c = -W / 2 + k * PAS
		dore(f, CFrame.new(o + Vector3.new(c, 0.02, 0)), Vector3.new(0.08, 0.05, W), Color3.fromRGB(170, 130, 70))
		dore(f, CFrame.new(o + Vector3.new(0, 0.02, c)), Vector3.new(W, 0.05, 0.08), Color3.fromRGB(170, 130, 70))
	end
	self.gemmesManches = {}
	for k = 1, nbManches do
		local x = (k - (nbManches + 1) / 2) * 1.5
		local p = o + Vector3.new(x, 0.1, zA + 1.05)
		cylindre(f, p, 0.16, 1.05, { Material = Enum.Material.Metal, Color = OR })
		local g = piece(f, { CFrame = CFrame.new(p + Vector3.new(0, 0.3, 0)) * CFrame.Angles(0, math.pi / 4, 0), Size = Vector3.new(0.6, 0.4, 0.6), Material = Enum.Material.Glass, Color = Color3.fromRGB(60, 40, 30), Transparency = 0.3 })
		self.gemmesManches[k] = g
	end
	self.gemmesVies = {}
	for k = 1, viesMax do
		local x = (k - (viesMax + 1) / 2) * 2.6
		local p = o + Vector3.new(x, 0.08, zB - 1.4)
		cylindre(f, p, 0.24, 1.7, { Material = Enum.Material.Metal, Color = OR })
		local g = maillage("CristalRubisPointe", f, 1.5)
		g.CFrame = CFrame.new(p + Vector3.new(0, 0.85, 0))
		g.Material = Enum.Material.Neon; g.Color = Color3.fromRGB(220, 16, 56)
		local pe = etincelles(g, ColorSequence.new(Color3.fromRGB(255, 60, 90), Color3.fromRGB(80, 0, 10)))
		self.gemmesVies[k] = { g = g, pe = pe }
	end
	self.curseurParts = {}
	for k = 1, 4 do self.curseurParts[k] = piece(f, { Size = Vector3.new(1, 0.1, 0.16), Material = Enum.Material.Neon, Color = OR_CLAIR, Transparency = 1 }) end
	self.zA, self.zB = zA, zB
end

-- ================= PLAQUES ET RUNES =================
local function dessinerRune(cadre, id)
	cadre:ClearAllChildren()
	local traits, halos = {}, {}
	local EP, EPH = 14, 36
	for _, t in ipairs(L.Traits(id)) do
		if t[1] == "l" then
			local x1, y1, x2, y2 = t[2], t[3], t[4], t[5]
			local dx, dy = x2 - x1, y2 - y1
			local len = math.sqrt(dx * dx + dy * dy)
			local ang = math.deg(math.atan2(dy, dx))
			local mx, my = (x1 + x2) / 2, (y1 + y2) / 2
			local function barre(ep, col, tr, dec, z)
				local b = Instance.new("Frame")
				b.AnchorPoint = Vector2.new(0.5, 0.5)
				b.Position = UDim2.new(mx, dec, my, dec)
				b.Size = UDim2.new(len, ep, 0, ep)
				b.Rotation = ang
				b.BackgroundColor3 = col
				b.BackgroundTransparency = tr
				b.BorderSizePixel = 0
				b.ZIndex = z
				local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(0.5, 0); cr.Parent = b
				b.Parent = cadre
				return b
			end
			barre(EP, Color3.fromRGB(6, 3, 6), 0.25, 4, 1)
			halos[#halos + 1] = barre(EPH, Color3.new(1, 0, 0), 1, 0, 2)
			traits[#traits + 1] = barre(EP, Color3.new(1, 1, 1), 0, 0, 3)
		else
			local cx, cy = t[2], t[3]
			local plein = t[1] == "p"
			local r = plein and 0.055 or t[4]
			local function rond(ep, col, tr, dec, z)
				local b = Instance.new("Frame")
				b.AnchorPoint = Vector2.new(0.5, 0.5)
				b.Position = UDim2.new(cx, dec, cy, dec)
				b.Size = UDim2.fromScale(2 * r, 2 * r)
				b.BorderSizePixel = 0
				b.ZIndex = z
				local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(0.5, 0); cr.Parent = b
				if plein then
					b.Size = UDim2.new(2 * r, ep - EP, 2 * r, ep - EP)
					b.BackgroundColor3 = col; b.BackgroundTransparency = tr
				else
					b.BackgroundTransparency = 1
					local s = Instance.new("UIStroke"); s.Thickness = ep; s.Color = col; s.Transparency = tr; s.Parent = b
				end
				b.Parent = cadre
				return plein and b or b:FindFirstChildOfClass("UIStroke")
			end
			rond(EP, Color3.fromRGB(6, 3, 6), 0.25, 4, 1)
			halos[#halos + 1] = rond(EPH, Color3.new(1, 0, 0), 1, 0, 2)
			traits[#traits + 1] = rond(EP, Color3.new(1, 1, 1), 0, 0, 3)
		end
	end
	return traits, halos
end

local function colorer(liste, col, tr)
	for _, o in ipairs(liste) do
		if o:IsA("UIStroke") then o.Color = col; if tr then o.Transparency = tr end
		else o.BackgroundColor3 = col; if tr then o.BackgroundTransparency = tr end end
	end
end

function CC:creerPlaque(id, c)
	local f = Instance.new("Folder"); f.Name = "Plaque"; f.Parent = self.autel
	local pl = { rune = id, case = c, parts = {}, dossier = f }
	local function ajouter(p, rel) table.insert(pl.parts, { p = p, rel = rel }); return p end
	local socle = ajouter(piece(f, { Size = Vector3.new(PLAQUE, 0.55, PLAQUE), Material = Enum.Material.Slate, Color = Color3.fromRGB(40, 35, 44), CanQuery = true }), CFrame.new(0, 0.28, 0))
	local dessus = ajouter(piece(f, { Size = Vector3.new(PLAQUE - 0.42, 0.08, PLAQUE - 0.42), Material = Enum.Material.Marble, MaterialVariant = MARBRE, Color = Color3.fromRGB(22, 18, 26), Reflectance = 0.08, CanQuery = true }), CFrame.new(0, 0.58, 0))
	local h = PLAQUE / 2 - 0.07
	pl.bord = {}
	for k, d in ipairs({ { 0, -h, 0 }, { 0, h, 0 }, { -h, 0, 90 }, { h, 0, 90 } }) do
		ajouter(piece(f, { Size = Vector3.new(PLAQUE, 0.16, 0.16), Material = Enum.Material.Metal, Color = OR, Reflectance = 0.12 }), CFrame.new(d[1], 0.62, d[2]) * CFrame.Angles(0, math.rad(d[3]), 0))
		pl.bord[k] = ajouter(piece(f, { Size = Vector3.new(PLAQUE - 0.5, 0.05, 0.09), Material = Enum.Material.Neon, Color = ROUGE, Transparency = 1 }), CFrame.new(d[1] * 0.9, 0.64, d[2] * 0.9) * CFrame.Angles(0, math.rad(d[3]), 0))
	end
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			ajouter(piece(f, { Shape = Enum.PartType.Ball, Size = Vector3.new(0.3, 0.3, 0.3), Material = Enum.Material.Metal, Color = OR_CLAIR }), CFrame.new(sx * h, 0.68, sz * h))
		end
	end
	local lum = Instance.new("PointLight"); lum.Range = 8; lum.Brightness = 0; lum.Shadows = false; lum.Parent = socle
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Top
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 70
	sg.LightInfluence = 0
	sg.Brightness = 1.1
	sg.ResetOnSpawn = false
	sg.Parent = dessus
	local cadre = Instance.new("Frame")
	cadre.AnchorPoint = Vector2.new(0.5, 0.5); cadre.Position = UDim2.fromScale(0.5, 0.5); cadre.Size = UDim2.fromScale(0.8, 0.8)
	cadre.BackgroundTransparency = 1
	cadre.Parent = sg
	pl.sg, pl.cadre, pl.socle, pl.dessus, pl.lum = sg, cadre, socle, dessus, lum
	pl.traits, pl.halos = dessinerRune(cadre, id)
	pl.pe = etincelles(dessus)
	pl.base = self:posCase(c)
	pl.racine = CFrame.new(pl.base)
	self:poserPlaque(pl)
	self:etatPlaque(pl, "repos")
	return pl
end

function CC:poserPlaque(pl)
	for _, e in ipairs(pl.parts) do e.p.CFrame = pl.racine * e.rel end
end

function CC:etatPlaque(pl, nom)
	local E = ETATS[nom] or ETATS.repos
	pl.etat = nom
	colorer(pl.traits, E.trait)
	if E.halo then colorer(pl.halos, E.halo, E.haloT) else colorer(pl.halos, Color3.new(0, 0, 0), 1) end
	for _, b in ipairs(pl.bord) do
		if E.bord then b.Color = E.bord; b.Transparency = E.bordT or 0 else b.Transparency = 1 end
	end
	pl.sg.Brightness = E.eclat
	pl.lum.Brightness = E.lum
	if E.lumCol then pl.lum.Color = E.lumCol end
end

function CC:changerRune(pl, id)
	pl.rune = id
	pl.traits, pl.halos = dessinerRune(pl.cadre, id)
	self:etatPlaque(pl, pl.etat or "repos")
end

-- ================= HUD =================
function CC:construireHud()
	local sc = K.cadre(self.racine, { Name = "CrimsonCode", BackgroundTransparency = 1, Size = v2(1920, 1080), ZIndex = 1 })
	self.scene = sc
	for _, cote in ipairs({ { 0, 0 }, { 1, 180 } }) do
		local vg = K.cadre(sc, { Position = UDim2.fromScale(cote[1] == 0 and 0 or 0.5, 0), Size = UDim2.fromScale(0.5, 1), BackgroundColor3 = Color3.fromRGB(8, 1, 4), BackgroundTransparency = 0, ZIndex = 2 })
		local g = K.degrade(vg, Color3.fromRGB(8, 1, 4), Color3.fromRGB(8, 1, 4), cote[2])
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.05), NumberSequenceKeypoint.new(0.45, 0.55), NumberSequenceKeypoint.new(1, 1) })
	end
	local titre = K.texte(sc, C.TITRE, 52, { Position = v2(960, 46), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(800, 60), ZIndex = 30, TextColor3 = Color3.new(1, 1, 1) })
	K.or_(titre, 90); K.contour(titre, Color3.fromRGB(60, 10, 20), 2)
	self.badge = K.texte(sc, "", 22, { Position = v2(960, 90), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(900, 30), ZIndex = 30, TextColor3 = K.C.rose, FontFace = K.POLICE_FINE })
	local function lbl(par, txt, taille, y, col, props)
		local p = { Position = v2(0, y), Size = v2(390, taille + 8), ZIndex = 32, TextColor3 = col or K.C.blanc }
		for k, v in pairs(props or {}) do p[k] = v end
		return K.texte(par, txt, taille, p)
	end
	local g = K.panneau(sc, v2(110, 300), v2(390, 560), { ZIndex = 30 })
	self.panneauStats = g
	K.or_(lbl(g, "MANCHE", 24, 26, K.C.or_))
	self.txtManche = lbl(g, "1 / 5", 56, 56, K.C.blanc, { FontFace = K.POLICE_CHIFFRES })
	self.pisteManches = K.cadre(g, { BackgroundTransparency = 1, Position = v2(35, 130), Size = v2(320, 16), ZIndex = 32 })
	K.cadre(g, { Position = v2(40, 166), Size = v2(310, 2), BackgroundColor3 = K.C.or_, BackgroundTransparency = 0.5, ZIndex = 32 })
	K.or_(lbl(g, "PRÉCISION", 22, 182, K.C.or_))
	self.txtPrecision = lbl(g, "—", 46, 210, K.C.blanc, { FontFace = K.POLICE_CHIFFRES })
	K.cadre(g, { Position = v2(40, 276), Size = v2(310, 2), BackgroundColor3 = K.C.or_, BackgroundTransparency = 0.5, ZIndex = 32 })
	K.or_(lbl(g, "SCORE", 22, 292, K.C.or_))
	self.txtScore = lbl(g, "0", 46, 320, K.C.blanc, { FontFace = K.POLICE_CHIFFRES })
	self.echelleScore = K.new("UIScale", { Scale = 1 }, self.txtScore)
	K.cadre(g, { Position = v2(40, 386), Size = v2(310, 2), BackgroundColor3 = K.C.or_, BackgroundTransparency = 0.5, ZIndex = 32 })
	K.or_(lbl(g, "VIES", 22, 402, K.C.or_))
	self.rangeeVies = K.cadre(g, { BackgroundTransparency = 1, Position = v2(0, 440), Size = v2(390, 60), ZIndex = 32 })
	self.txtSerie = lbl(g, "", 19, 510, K.C.rose, { FontFace = K.POLICE_FINE })
	local d = K.panneau(sc, v2(1420, 300), v2(390, 560), { ZIndex = 30 })
	self.panneauDroit = d
	K.or_(lbl(d, "RÈGLE ACTIVE", 24, 26, K.C.or_))
	self.listeRegles = K.cadre(d, { BackgroundTransparency = 1, Position = v2(26, 64), Size = v2(340, 270), ZIndex = 32 })
	K.cadre(d, { Position = v2(40, 344), Size = v2(310, 2), BackgroundColor3 = K.C.or_, BackgroundTransparency = 0.5, ZIndex = 32 })
	K.or_(lbl(d, "COMMANDES", 22, 358, K.C.or_))
	self.txtCommandes = lbl(d, "", 18, 392, K.C.blanc, { FontFace = K.POLICE_FINE, TextWrapped = true, Size = v2(330, 90), Position = v2(30, 392), TextYAlignment = Enum.TextYAlignment.Top, TextXAlignment = Enum.TextXAlignment.Left })
	local leg = K.cadre(d, { BackgroundTransparency = 1, Position = v2(30, 488), Size = v2(330, 60), ZIndex = 32 })
	K.texte(leg, "◆", 20, { Position = v2(0, 0), Size = v2(26, 26), TextColor3 = ROUGE, ZIndex = 33 })
	K.texte(leg, "Rouge : à retenir", 17, { Position = v2(30, 0), Size = v2(300, 26), TextXAlignment = Enum.TextXAlignment.Left, FontFace = K.POLICE_FINE, ZIndex = 33 })
	K.texte(leg, "◆", 20, { Position = v2(0, 28), Size = v2(26, 26), TextColor3 = Color3.fromRGB(255, 200, 90), ZIndex = 33 })
	K.texte(leg, "Or : leurre, à ignorer", 17, { Position = v2(30, 28), Size = v2(300, 26), TextXAlignment = Enum.TextXAlignment.Left, FontFace = K.POLICE_FINE, ZIndex = 33 })
	self.txtPhase = K.texte(sc, "", 34, { Position = v2(960, 140), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(1000, 44), ZIndex = 31, TextColor3 = Color3.new(1, 1, 1) })
	self.contourPhase = K.contour(self.txtPhase, Color3.fromRGB(40, 4, 14), 2)
	self.echellePhase = K.new("UIScale", { Scale = 1 }, self.txtPhase)
	self.perles = K.cadre(sc, { BackgroundTransparency = 1, Position = v2(960, 184), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(720, 30), ZIndex = 31 })
	local fondChrono = K.cadre(sc, { Position = v2(960, 212), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(560, 8), BackgroundColor3 = Color3.fromRGB(40, 8, 18), BackgroundTransparency = 0.2, ZIndex = 31, Visible = false })
	K.coins(fondChrono, 4)
	self.fondChrono = fondChrono
	self.barreChrono = K.cadre(fondChrono, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = K.C.or_, ZIndex = 32 })
	K.coins(self.barreChrono, 4)
	self.txtGain = K.texte(sc, "", 30, { Position = v2(960, 250), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(400, 36), ZIndex = 33, TextColor3 = K.C.orClair, TextTransparency = 1, FontFace = K.POLICE_CHIFFRES })
	self.txtAide = K.texte(sc, "", 22, { Position = v2(960, 1044), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(1400, 30), ZIndex = 30, TextColor3 = K.C.rose, FontFace = K.POLICE_FINE })
	K.contour(self.txtAide, Color3.fromRGB(20, 2, 8), 2)
	local carte = K.new("CanvasGroup", { AnchorPoint = Vector2.new(0.5, 0.5), Position = v2(960, 560), Size = v2(860, 420), BackgroundTransparency = 1, GroupTransparency = 1, ZIndex = 40, Visible = false }, sc)
	self.carte = carte
	local fond = K.cadre(carte, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(18, 3, 9), BackgroundTransparency = 0.08, ZIndex = 40 })
	K.coins(fond, 18)
	K.degrade(fond, Color3.fromRGB(58, 8, 24), Color3.fromRGB(14, 2, 7), 90)
	K.trait(fond, K.C.or_, 3, 0)
	self.carteManche = K.texte(carte, "", 24, { Position = v2(430, 46), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(800, 30), ZIndex = 41, TextColor3 = K.C.rose, FontFace = K.POLICE_FINE })
	self.carteTitre = K.texte(carte, "", 44, { Position = v2(430, 96), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(820, 54), ZIndex = 41, TextColor3 = Color3.new(1, 1, 1) })
	K.or_(self.carteTitre)
	K.cadre(carte, { Position = v2(230, 134), Size = v2(400, 2), BackgroundColor3 = K.C.or_, BackgroundTransparency = 0.3, ZIndex = 41 })
	self.carteLignes = K.cadre(carte, { BackgroundTransparency = 1, Position = v2(50, 150), Size = v2(760, 250), ZIndex = 41 })
	self.txtBanniere = K.texte(sc, "", 86, { Position = v2(960, 212), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(1600, 104), ZIndex = 45, TextTransparency = 1 })
	K.or_(self.txtBanniere, 90)
	self.contourBanniere = K.contour(self.txtBanniere, Color3.fromRGB(70, 6, 24), 3, 1)
	self.echelleBanniere = K.new("UIScale", { Scale = 1 }, self.txtBanniere)
	self.txtSousBanniere = K.texte(sc, "", 28, { Position = v2(960, 276), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(1400, 36), ZIndex = 45, TextTransparency = 1, TextColor3 = K.C.orClair })
	self.flash = K.cadre(sc, { Size = v2(1920, 1080), BackgroundColor3 = Color3.fromRGB(255, 236, 200), BackgroundTransparency = 1, ZIndex = 50 })
	self.voile = K.cadre(sc, { Size = v2(1920, 1080), BackgroundColor3 = Color3.fromRGB(6, 1, 3), BackgroundTransparency = 0, ZIndex = 49 })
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
	clavier = "Clic : toucher une rune\nFlèches ou ZQSD + Espace\nRetour arrière : quitter",
	manette = "Croix : curseur  ·  A : toucher\nSelect : quitter",
	tactile = "Touche les plaques pour répondre.",
}
function CC:majAppareil(app)
	self.appareil = app
	if self.txtCommandes then self.txtCommandes.Text = COMMANDES[app] or COMMANDES.clavier end
	self:majCurseur()
end

function CC:majVies()
	for _, ch in ipairs(self.rangeeVies:GetChildren()) do ch:Destroy() end
	local n = self.viesMax or 3
	for k = 1, n do
		local x = 195 + (k - (n + 1) / 2) * 62
		local g = K.losange(self.rangeeVies, 38, v2(x, 26), (k <= self.vies) and K.C.rubis or Color3.fromRGB(40, 12, 20))
		g.ZIndex = 33
		K.trait(g, K.C.or_, 2, (k <= self.vies) and 0 or 0.6)
	end
	for k, gv in ipairs(self.gemmesVies or {}) do
		local vivante = k <= self.vies
		if not vivante and gv.g.Transparency < 0.5 then
			gv.pe:Emit(40)
			gv.g.Material = Enum.Material.Glass; gv.g.Color = Color3.fromRGB(40, 10, 16); gv.g.Transparency = 0.6
		end
	end
end

function CC:majPisteManches()
	for _, ch in ipairs(self.pisteManches:GetChildren()) do ch:Destroy() end
	local n = self.total or 1
	local w = math.min(40, (320 - (n - 1) * 6) / n)
	local x0 = (320 - (n * w + (n - 1) * 6)) / 2
	for k = 1, n do
		local etat = self.bilans and self.bilans[k]
		local col = (etat == "ok") and K.C.or_ or ((etat == "rate") and Color3.fromRGB(120, 10, 30) or ((k == self.numero) and K.C.rubisClair or Color3.fromRGB(50, 14, 24)))
		local s = K.cadre(self.pisteManches, { Position = v2(x0 + (k - 1) * (w + 6), 0), Size = v2(w, 14), BackgroundColor3 = col, ZIndex = 33 })
		K.coins(s, 4)
	end
	for k, g in ipairs(self.gemmesManches or {}) do
		local etat = self.bilans and self.bilans[k]
		if etat == "ok" then g.Material = Enum.Material.Neon; g.Color = Color3.fromRGB(255, 200, 100); g.Transparency = 0
		elseif etat == "rate" then g.Material = Enum.Material.Glass; g.Color = Color3.fromRGB(90, 6, 24); g.Transparency = 0.2
		elseif k == self.numero then g.Material = Enum.Material.Neon; g.Color = Color3.fromRGB(200, 20, 60); g.Transparency = 0.3 end
	end
end

function CC:majHud()
	self.txtManche.Text = (self.numero or 0) .. " / " .. (self.total or 0)
	local tot = (self.bons or 0) + (self.erreurs or 0)
	self.txtPrecision.Text = tot > 0 and C.Pourcent(self.precision) or "—"
	self.txtScore.Text = C.Milliers(self.score or 0)
	self.txtSerie.Text = ((self.serie or 0) >= 3) and ("Série : " .. self.serie .. " runes") or ""
end

function CC:majRegles(regles)
	for _, ch in ipairs(self.listeRegles:GetChildren()) do ch:Destroy() end
	if not regles then return end
	local y = 0
	for _, l in ipairs(L.Explications(regles)) do
		K.texte(self.listeRegles, l[1], 20, { Position = v2(0, y), Size = v2(340, 24), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = (l[1] == "LEURRES DORÉS") and Color3.fromRGB(255, 205, 110) or K.C.rubisClair, ZIndex = 33 })
		-- place fixe pour 3 lignes : aucune regle ne chevauche la suivante, meme en texte agrandi (mobile)
		K.texte(self.listeRegles, l[2], 16, { Position = v2(0, y + 25), Size = v2(340, 60), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, FontFace = K.POLICE_FINE, ZIndex = 33 })
		y += 90
	end
end

function CC:majPerles()
	for _, ch in ipairs(self.perles:GetChildren()) do ch:Destroy() end
	local n = self.nb or 0
	if n == 0 or self.phaseClient ~= "reponse" and self.phaseClient ~= "bilan" then return end
	local pas = math.min(44, 700 / n)
	for k = 1, n do
		local fait = k < self.pos
		local x = 360 + (k - (n + 1) / 2) * pas
		local g = K.losange(self.perles, 22, v2(x, 15), fait and K.C.or_ or Color3.fromRGB(46, 12, 22))
		g.ZIndex = 32
		K.trait(g, K.C.or_, 1.5, fait and 0 or 0.4)
	end
end

function CC:phaseTexte(txt, col)
	if self.txtPhase.Text ~= txt then
		self.txtPhase.Text = txt
		self.txtPhase.TextColor3 = col or Color3.new(1, 1, 1)
		self.echellePhase.Scale = 1.15
		K.tween(self.echellePhase, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
	end
end

function CC:banniere(titre, sous, couleurContour, duree)
	self.txtBanniere.Text = titre
	self.txtSousBanniere.Text = sous or ""
	self.contourBanniere.Color = couleurContour or Color3.fromRGB(70, 6, 24)
	self.txtBanniere.TextTransparency = 0
	self.contourBanniere.Transparency = 0
	self.txtSousBanniere.TextTransparency = 0
	self.echelleBanniere.Scale = 0.4
	K.tween(self.echelleBanniere, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
	local id = os.clock()
	self.idBanniere = id
	task.delay(duree or 1.6, function()
		if self.idBanniere == id and self.txtBanniere.Parent then
			K.tween(self.txtBanniere, 0.35, { TextTransparency = 1 })
			K.tween(self.contourBanniere, 0.35, { Transparency = 1 })
			K.tween(self.txtSousBanniere, 0.35, { TextTransparency = 1 })
		end
	end)
end

function CC:eclair(col, tr)
	self.flash.BackgroundColor3 = col or Color3.fromRGB(255, 236, 200)
	self.flash.BackgroundTransparency = tr or 0.55
	K.tween(self.flash, 0.45, { BackgroundTransparency = 1 })
end

function CC:afficherGain(txt)
	self.txtGain.Text = txt
	self.txtGain.TextTransparency = 0
	self.txtGain.Position = v2(960, 250)
	K.tween(self.txtGain, 0.7, { TextTransparency = 1, Position = v2(960, 226) })
end

function CC:montrerCarte(info, duree)
	local carte = self.carte
	for _, ch in ipairs(self.carteLignes:GetChildren()) do ch:Destroy() end
	self.carteManche.Text = self.local_ and (self.titreTuto or "TUTORIEL") or ("MANCHE " .. info.numero .. " / " .. info.total .. "   ·   " .. info.nb .. " rune" .. (info.nb > 1 and "s" or "") .. " à retrouver")
	self.carteTitre.Text = L.Titre(info.regles)
	local nouvelles = {}
	for _, k in ipairs(info.nouvelles or {}) do nouvelles[k] = true end
	local cles = { ["LEURRES DORÉS"] = "ignorer", ["ORDRE INVERSE"] = "inverse", ["MIROIR"] = "miroir", ["MÉLANGE"] = "melange", ["MÉLANGE LÉGER"] = "melange" }
	local y = 0
	for _, l in ipairs(L.Explications(info.regles)) do
		local neuf = nouvelles[cles[l[1]] or ""]
		K.texte(self.carteLignes, l[1] .. (neuf and "   ·   NOUVEAU" or ""), 24, { Position = v2(0, y), Size = v2(760, 30), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 42,
			TextColor3 = (l[1] == "LEURRES DORÉS") and Color3.fromRGB(255, 205, 110) or K.C.rubisClair })
		K.texte(self.carteLignes, l[2], 22, { Position = v2(0, y + 30), Size = v2(760, 30), TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, FontFace = K.POLICE_FINE, ZIndex = 42 })
		y += 64
	end
	carte.Visible = true
	carte.GroupTransparency = 1
	carte.Size = v2(860, math.max(260, 170 + y))
	K.tween(carte, 0.3, { GroupTransparency = 0 })
	local id = os.clock()
	self.idCarte = id
	task.delay(math.max(0.6, duree - 0.35), function()
		if self.idCarte == id and carte.Parent then
			K.tween(carte, 0.3, { GroupTransparency = 1 })
			task.delay(0.32, function() if self.idCarte == id and carte.Parent then carte.Visible = false end end)
		end
	end)
end

-- ================= CAMERA =================
function CC:majCamera()
	if self.detruit then return end
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	local vp = cam.ViewportSize
	if vp.X < 10 then return end
	local W = (self.taille or 3) * PAS + 4.5
	local profondeur = W + 3.4
	local fov = 36
	local echelle = math.min(vp.X / 1920, vp.Y / 1080)
	local largeurUtile = 880 * echelle
	local hauteurUtile = 760 * echelle
	local tanV = math.tan(math.rad(fov / 2))
	local distV = (profondeur / 2) / (tanV * hauteurUtile / vp.Y)
	local tanH = tanV * vp.X / vp.Y
	local distH = (W / 2) / (tanH * largeurUtile / vp.X)
	local dist = math.max(distV, distH) * 1.06
	local incl = math.rad(28)
	local cible = ORIGINE + Vector3.new(0, 0.5, 0.9)
	local t = os.clock()
	local balance = Vector3.new(math.sin(t * 0.33) * 0.22, 0, math.cos(t * 0.25) * 0.18)
	local punch = self.punch and math.max(0, self.punch - os.clock()) or 0
	cam.FieldOfView = fov - punch * 4
	local posCam = cible + Vector3.new(0, math.cos(incl) * dist, math.sin(incl) * dist) + balance
	local secousse = Vector3.zero
	if self.secousse and os.clock() < self.secousse then secousse = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 0.3 end
	cam.CFrame = CFrame.lookAt(posCam + secousse, cible + secousse)
end

-- ================= ENTREES =================
function CC:caseSous(pos)
	local cam = workspace.CurrentCamera
	local ray = cam:ScreenPointToRay(pos.X, pos.Y)
	local liste = {}
	for _, pl in ipairs(self.plaques) do liste[#liste + 1] = pl.socle; liste[#liste + 1] = pl.dessus end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = liste
	local r = workspace:Raycast(ray.Origin, ray.Direction * 600, params)
	if not r then return nil end
	for _, pl in ipairs(self.plaques) do
		if r.Instance == pl.socle or r.Instance == pl.dessus then return pl.case end
	end
	return nil
end

function CC:majCurseur()
	if not self.curseurParts or not self.taille then return end
	local c = self:posCase(self.curseur, 0.76)
	local h = PLAQUE / 2 + 0.22
	for k, d in ipairs({ { 0, -h, 0 }, { 0, h, 0 }, { -h, 0, 90 }, { h, 0, 90 } }) do
		local p = self.curseurParts[k]
		p.CFrame = CFrame.new(c + Vector3.new(d[1], 0, d[2])) * CFrame.Angles(0, math.rad(d[3]), 0)
		p.Size = Vector3.new(PLAQUE + 0.3, 0.1, 0.16)
		p.Transparency = self.curseurVisible and 0.1 or 1
	end
end

function CC:survoler(c)
	if self.survol == c then return end
	local avant = self.survol and self.parCase[self.survol]
	if avant and avant.etat == "survol" then self:etatPlaque(avant, "repos") end
	self.survol = c
	local pl = c and self.parCase[c]
	if pl and pl.etat == "repos" and self.phaseClient == "reponse" then self:etatPlaque(pl, "survol") end
end

function CC:brancherEntrees()
	local KC = Enum.KeyCode
	local dirs = {
		[KC.Up] = { 0, -1 }, [KC.W] = { 0, -1 }, [KC.Z] = { 0, -1 }, [KC.DPadUp] = { 0, -1 },
		[KC.Down] = { 0, 1 }, [KC.S] = { 0, 1 }, [KC.DPadDown] = { 0, 1 },
		[KC.Left] = { -1, 0 }, [KC.A] = { -1, 0 }, [KC.Q] = { -1, 0 }, [KC.DPadLeft] = { -1, 0 },
		[KC.Right] = { 1, 0 }, [KC.D] = { 1, 0 }, [KC.DPadRight] = { 1, 0 },
	}
	local function deplacer(dx, dy)
		local t = self.taille
		if not t then return end
		local l, c = (self.curseur - 1) // t, (self.curseur - 1) % t
		l = math.clamp(l + dy, 0, t - 1); c = math.clamp(c + dx, 0, t - 1)
		self.curseur = l * t + c + 1
		self.curseurVisible = true
		self:majCurseur()
		self:survoler(self.curseur)
		K.son(nil, 0.08, 1.8)
	end
	local touches = {}
	for k in pairs(dirs) do touches[#touches + 1] = k end
	for _, k in ipairs({ KC.Space, KC.Return, KC.KeypadEnter, KC.E, KC.ButtonA, KC.Backspace, KC.ButtonSelect }) do touches[#touches + 1] = k end
	CAS:BindActionAtPriority("APCrimson", function(_, st, io)
		if st ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Sink end
		local k = io.KeyCode
		if dirs[k] then deplacer(dirs[k][1], dirs[k][2])
		elseif k == KC.Space or k == KC.Return or k == KC.KeypadEnter or k == KC.E or k == KC.ButtonA then
			self.curseurVisible = true
			self:majCurseur()
			self:toucher(self.curseur)
		elseif k == KC.Backspace or k == KC.ButtonSelect then if self.surQuitter then self.surQuitter() end end
		return Enum.ContextActionResult.Sink
	end, false, 3001, table.unpack(touches))
	local dernierStick = 0
	table.insert(self.connexions, UIS.InputChanged:Connect(function(io)
		if io.UserInputType == Enum.UserInputType.MouseMovement then
			local c = self:caseSous(io.Position)
			if self.curseurVisible and self.appareil ~= "manette" then self.curseurVisible = false; self:majCurseur() end
			self:survoler(c)
		elseif io.KeyCode == Enum.KeyCode.Thumbstick1 then
			local p = io.Position
			if p.Magnitude > 0.6 and os.clock() - dernierStick > 0.2 then
				dernierStick = os.clock()
				if math.abs(p.X) > math.abs(p.Y) then deplacer(p.X > 0 and 1 or -1, 0) else deplacer(0, p.Y > 0 and -1 or 1) end
			end
		end
	end))
	table.insert(self.connexions, UIS.InputBegan:Connect(function(io, gp)
		if gp then return end
		if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
			local c = self:caseSous(io.Position)
			if c then self:toucher(c) end
		end
	end))
end

-- ================= DEROULEMENT D'UNE MANCHE =================
function CC:chargerManche(info)
	self.manche = info
	self.numero, self.total = info.numero, info.total
	self.nb = info.nb
	self.pos = 1
	self.erreursManche = 0
	self.verrou = false
	self.phaseClient = "annonce"
	self.allumee = nil
	self.melangeFait = false
	self.vies = info.vies or self.vies
	self.score = info.score or self.score
	self.precision = info.precision or self.precision
	self.bons, self.erreurs, self.serie = info.bons or self.bons, info.erreurs or self.erreurs, info.serie or self.serie
	local rouges = {}
	for _, e in ipairs(info.montre) do if not e.dore then rouges[#rouges + 1] = info.plateau[e.c] end end
	self.attenduLocal = L.Attendu(rouges, info.regles)
	local apres = {}
	for c = 1, #info.plateau do apres[info.perm and info.perm[c] or c] = info.plateau[c] end
	self.apresLocal = apres
	if not self.autel then
		self:construireAutel(info.taille, info.total, self.viesMax or 3)
		for c, id in ipairs(info.plateau) do
			local pl = self:creerPlaque(id, c)
			self.plaques[c] = pl
			self.parCase[c] = pl
			pl.anim = { type = "apparition", t0 = os.clock() + 0.04 * c, d = 0.55 }
		end
	else
		for c, id in ipairs(info.plateau) do
			local pl = self.parCase[c]
			pl.anim = { type = "retourne", t0 = os.clock() + 0.035 * c, d = 0.6, nouvelle = id }
		end
		K.son(SONS.melange, 0.25, 0.7)
	end
	for _, pl in ipairs(self.plaques) do self:etatPlaque(pl, "repos") end
	self:majRegles(info.regles)
	self:majVies()
	self:majPisteManches()
	self:majHud()
	self:majPerles()
	self.badge.Text = self.local_ and "TUTORIEL   ·   sans enjeu" or ((C.DIFFICULTES[self.diff] and C.DIFFICULTES[self.diff].nom or "") .. "   ·   MANCHE " .. info.numero .. " / " .. info.total)
	self:montrerCarte(info, info.dureeCarte or (info.tMontre - maintenant()))
	self:phaseTexte(self.local_ and "" or ("MANCHE " .. info.numero), K.C.orClair)
	self.fondChrono.Visible = false
end

local function lisser(a) return 1 - (1 - a) ^ 3 end

function CC:animerPlaques()
	local t = os.clock()
	for _, pl in ipairs(self.plaques) do
		local a1, a2 = pl.anim, pl.anim2
		if a1 or a2 then
			local pos = pl.base
			local rot = CFrame.identity
			if a1 then
				local k = math.clamp((t - a1.t0) / a1.d, 0, 1)
				if t < a1.t0 then k = 0 end
				if a1.type == "deplacer" then
					local e = lisser(k)
					pos = a1.de:Lerp(a1.a, e) + Vector3.new(0, math.sin(k * math.pi) * 1.9, 0)
					rot = CFrame.Angles(0, math.sin(k * math.pi) * 0.35 * (a1.sens or 1), math.sin(k * math.pi) * 0.12)
				elseif a1.type == "retourne" then
					local ang = lisser(k) * math.pi * 2
					pos = pl.base + Vector3.new(0, math.sin(k * math.pi) * 1.2, 0)
					rot = CFrame.Angles(ang, 0, 0)
					if k >= 0.5 and a1.nouvelle then self:changerRune(pl, a1.nouvelle); a1.nouvelle = nil end
				elseif a1.type == "apparition" then
					local e = lisser(k)
					pos = pl.base + Vector3.new(0, (1 - e) * -2.5, 0)
					rot = CFrame.Angles(0, (1 - e) * 1.2, 0)
				elseif a1.type == "vague" then
					pos = pl.base + Vector3.new(0, math.sin(k * math.pi) * 0.9, 0)
				end
				if k >= 1 then
					if a1.type == "deplacer" then pl.base = a1.a; pos = a1.a; rot = CFrame.identity end
					if a1.type == "retourne" and a1.nouvelle then self:changerRune(pl, a1.nouvelle) end
					pl.anim = nil
				end
			end
			if a2 then
				local k = math.clamp((t - a2.t0) / a2.d, 0, 1)
				if a2.type == "appui" then pos += Vector3.new(0, -0.22 * math.sin(k * math.pi), 0)
				elseif a2.type == "secousse" then pos += Vector3.new(math.sin(t * 55) * 0.2 * (1 - k), 0, 0) end
				if k >= 1 then pl.anim2 = nil end
			end
			pl.racine = CFrame.new(pos) * rot
			self:poserPlaque(pl)
		end
	end
end

function CC:lancerMelange(info)
	if self.melangeFait or not info.perm then return end
	self.melangeFait = true
	local nouveau = {}
	local d = info.dureeMel or C.MELANGE
	for c, pl in pairs(self.parCase) do
		local dest = info.perm[c]
		nouveau[dest] = pl
		if dest ~= c then
			pl.anim = { type = "deplacer", t0 = os.clock() + math.random() * 0.12, d = d - 0.15, de = pl.base, a = self:posCase(dest), sens = (dest > c) and 1 or -1 }
		end
		pl.case = dest
	end
	self.parCase = nouveau
	K.son(SONS.melange, 0.5, 0.9)
	task.delay(d * 0.5, function() if not self.detruit then K.son(SONS.melange, 0.35, 1.15) end end)
end

function CC:boucle()
	self:majCamera()
	self:animerPlaques()
	local t = os.clock()
	for i, cr in ipairs(self.piliers or {}) do cr.Transparency = 0.15 + 0.12 * math.sin(t * 1.3 + i) end
	local info = self.manche
	if not info or self.phaseClient == "bilan" or self.phaseClient == "final" then return end
	local now = maintenant()
	if now < info.tMontre then
		self.phaseClient = "annonce"
		return
	end
	local fin = info.tMontre + #info.montre * info.intervalle
	if now < fin then
		self.phaseClient = "montre"
		local i = math.floor((now - info.tMontre) / info.intervalle) + 1
		local dans = (now - info.tMontre) - (i - 1) * info.intervalle
		local e = info.montre[i]
		local actif = (e and dans < info.allume) and i or nil
		if actif ~= self.allumee then
			if self.allumee then
				local ancien = info.montre[self.allumee]
				local pl = ancien and self.parCase[ancien.c]
				if pl then self:etatPlaque(pl, "repos") end
			end
			self.allumee = actif
			if actif then
				local pl = self.parCase[e.c]
				if pl then
					self:etatPlaque(pl, e.dore and "dore" or "rouge")
					pl.anim2 = { type = "appui", t0 = os.clock(), d = 0.25 }
					pl.pe.Color = e.dore and ColorSequence.new(Color3.fromRGB(255, 230, 160), Color3.fromRGB(255, 170, 60)) or ColorSequence.new(Color3.fromRGB(255, 120, 140), Color3.fromRGB(255, 20, 60))
					pl.pe:Emit(e.dore and 8 or 14)
				end
				if e.dore then K.son(SONS.verre, 0.3, 0.75) else K.son(SONS.cristal, 0.4, 1 + 0.06 * (i - 1)) end
			end
		end
		self:phaseTexte("OBSERVE", K.C.rubisClair)
		return
	end
	if self.allumee then
		local ancien = info.montre[self.allumee]
		local pl = ancien and self.parCase[ancien.c]
		if pl then self:etatPlaque(pl, "repos") end
		self.allumee = nil
	end
	if info.perm and now < info.tReponse then
		self.phaseClient = "melange"
		if now >= info.tMel then self:lancerMelange(info) end
		self:phaseTexte("LES PLAQUES SE MÉLANGENT…", K.C.orClair)
		return
	end
	if info.perm and not self.melangeFait then self:lancerMelange(info) end
	if self.phaseClient ~= "reponse" then
		self.phaseClient = "reponse"
		self.tDebutReponse = now
		self:majPerles()
		self.fondChrono.Visible = true
		K.son(SONS.clic, 0.4, 1.2)
		if self.survol then local c = self.survol; self.survol = nil; self:survoler(c) end
	end
	local reste = math.clamp((info.tReponse + info.limite - now) / info.limite, 0, 1)
	self.barreChrono.Size = UDim2.fromScale(reste, 1)
	self.barreChrono.BackgroundColor3 = (reste < 0.25) and K.C.rouge or K.C.or_
	self:phaseTexte("À TOI !   " .. math.min(self.pos, self.nb) .. " / " .. self.nb, Color3.new(1, 1, 1))
	if self.local_ and now > info.tReponse + info.limite and not self.verrou then self:finLocale(false, "temps") end
end

function CC:toucher(c)
	if self.phaseClient ~= "reponse" or self.verrou or not self.manche then return end
	if self.local_ and self.ctrlTuto and self.ctrlTuto.passer then return end -- K-37 : tutoriel passe, plus aucune plaque
	if os.clock() - (self.dernierAppui or 0) < 0.12 then return end
	self.dernierAppui = os.clock()
	local pl = self.parCase[c]
	if not pl then return end
	local ok = self.apresLocal[c] == self.attenduLocal[self.pos]
	pl.anim2 = { type = "appui", t0 = os.clock(), d = 0.2 }
	if ok then self:reussiteRune(pl, self.pos) else self:erreurRune(pl) end
	if self.local_ then
		if ok then
			self.pos += 1
			self.bons = (self.bons or 0) + 1
			if self.pos > self.nb then self:finLocale(true) end
		else
			self.erreursManche += 1
			if self.erreursManche >= 3 then self:finLocale(false, "erreurs") end
		end
		self:majPerles()
		return
	end
	if ok then self.pos += 1 else self.erreursManche += 1 end
	self:majPerles()
	self.seq += 1
	if self.envoyer then self.envoyer({ k = "t", c = c, seq = self.seq }) end
end

function CC:reussiteRune(pl, rang)
	self:etatPlaque(pl, "bon")
	pl.pe.Color = ColorSequence.new(Color3.fromRGB(255, 240, 200), Color3.fromRGB(255, 80, 100))
	pl.pe:Emit(18)
	K.son(SONS.verre, 0.45, 1 + 0.07 * (rang - 1))
	local id = os.clock()
	pl.idEtat = id
	task.delay(0.42, function()
		if pl.idEtat == id and pl.etat == "bon" and not self.detruit then self:etatPlaque(pl, (self.survol == pl.case) and "survol" or "repos") end
	end)
end

function CC:erreurRune(pl)
	self:etatPlaque(pl, "erreur")
	pl.anim2 = { type = "secousse", t0 = os.clock(), d = 0.4 }
	K.son(SONS.erreur, 0.45, 0.85)
	self:eclair(Color3.fromRGB(160, 0, 30), 0.72)
	self.secousse = os.clock() + 0.25
	local id = os.clock()
	pl.idEtat = id
	task.delay(0.5, function()
		if pl.idEtat == id and pl.etat == "erreur" and not self.detruit then self:etatPlaque(pl, "repos") end
	end)
end

function CC:rejouerSolution(cases)
	task.spawn(function()
		task.wait(0.9)
		for i, c in ipairs(cases) do
			if self.detruit then return end
			local pl = self.parCase[c]
			if pl then
				self:etatPlaque(pl, "solution")
				pl.anim2 = { type = "appui", t0 = os.clock(), d = 0.25 }
				K.son(SONS.cristal, 0.25, 0.9 + 0.05 * i)
				task.wait(0.34)
				if not self.detruit then self:etatPlaque(pl, "repos") end
				task.wait(0.11)
			end
		end
	end)
end

function CC:bilanManche(reussie, motif, parfaite, solution)
	self.verrou = true
	self.phaseClient = "bilan"
	self.fondChrono.Visible = false
	self.bilans = self.bilans or {}
	self.bilans[self.numero] = reussie and "ok" or "rate"
	self:majPisteManches()
	if reussie then
		for k, pl in ipairs(self.plaques) do pl.anim = { type = "vague", t0 = os.clock() + 0.03 * k, d = 0.4 } end
		self:banniere(parfaite and "MANCHE PARFAITE" or "MANCHE RÉUSSIE", parfaite and "aucune erreur" or nil, nil, 1.4)
		self:phaseTexte("")
		self:eclair(Color3.fromRGB(255, 220, 160), 0.7)
		K.son(SONS.victoire, 0.4, parfaite and 1.12 or 1)
		self.punch = os.clock() + 0.25
	else
		self:banniere((motif == "temps") and "TEMPS ÉCOULÉ" or "MANCHE PERDUE", "la bonne réponse :", Color3.fromRGB(90, 0, 20), 1.2)
		self:phaseTexte("")
		K.son(SONS.erreur, 0.5, 0.6)
		self:majVies()
		if solution then self:rejouerSolution(solution) end
	end
end

function CC:finale(termine, parfaite)
	self.phaseClient = "final"
	self.fondChrono.Visible = false
	self:phaseTexte("")
	if parfaite then
		self:banniere("PARTIE PARFAITE", "aucune erreur sur tout le code", nil, 4)
		K.son(SONS.fanfare, 0.55, 1)
		self.punch = os.clock() + 0.5
		task.spawn(function()
			for tour = 1, 3 do
				for k, pl in ipairs(self.plaques) do
					if self.detruit then return end
					pl.anim = { type = "vague", t0 = os.clock(), d = 0.45 }
					self:etatPlaque(pl, (tour % 2 == 1) and "dore" or "rouge")
					pl.pe:Emit(10)
					task.wait(0.045)
				end
				task.wait(0.25)
			end
			for _, pl in ipairs(self.plaques) do if not self.detruit then self:etatPlaque(pl, "dore") end end
			self.brume.Rate = 40
		end)
		self:eclair(Color3.fromRGB(255, 230, 180), 0.35)
	elseif termine then
		self:banniere("CODE DÉCHIFFRÉ", nil, nil, 2.6)
		K.son(SONS.fanfare, 0.45, 0.95)
		for k, pl in ipairs(self.plaques) do
			pl.anim = { type = "vague", t0 = os.clock() + 0.05 * k, d = 0.5 }
			task.delay(0.05 * k, function() if not self.detruit then self:etatPlaque(pl, "dore") end end)
		end
	else
		self:banniere("PARTIE TERMINÉE", "plus aucune vie", Color3.fromRGB(90, 0, 20), 2.6)
		for _, pl in ipairs(self.plaques) do self:etatPlaque(pl, "eteint") end
	end
end

-- ================= MESSAGES DU SERVEUR =================
function CC:Demarrer(info, envoyer)
	self.envoyer = envoyer
	self.diff = info.diff
	self.viesMax = info.viesMax or 3
	self.vies = info.vies or self.viesMax
	self.bilans = {}
	K.tween(self.voile, 0.6, { BackgroundTransparency = 1 })
	self:chargerManche(info)
	self:brancherEntrees()
	self.connexion = RunService.RenderStepped:Connect(function() self:boucle() end)
end

function CC:SurMessage(d)
	if self.detruit then return end
	if d.type == "manche" then
		self:chargerManche(d)
		return
	end
	if d.type ~= "cc" then return end
	if d.vies then self.vies = d.vies end
	if d.score then
		if d.score > (self.score or 0) then self.echelleScore.Scale = 1.15; K.tween(self.echelleScore, 0.18, { Scale = 1 }) end
		self.score = d.score
	end
	if d.precision then self.precision = d.precision end
	if d.bons then self.bons = d.bons end
	if d.erreurs then self.erreurs = d.erreurs end
	if d.serie then self.serie = d.serie end
	if d.gain then self:afficherGain("+" .. C.Milliers(d.gain)) end
	if d.bonus then task.delay(0.3, function() if not self.detruit then self:afficherGain("+" .. C.Milliers(d.bonus)) end end) end
	if d.rejete and d.numero == self.numero and d.pos then
		-- appui refuse par le serveur (trop tot, trop rapide) : on revient a son etat
		self.pos = d.pos
		if d.erreursManche then self.erreursManche = d.erreursManche end
		self:majPerles()
		return
	end
	if d.ok ~= nil and d.numero == self.numero and d.pos then
		if d.seq == self.seq and d.pos ~= self.pos then self.pos = d.pos; self:majPerles() end
		if d.erreursManche then self.erreursManche = d.erreursManche end
	end
	self:majHud()
	if d.fin then self:bilanManche(d.fin == "ok", d.fin, d.parfaite, d.solution) end
	if d.final then self:finale(d.termine, d.parfaite) end
end

function CC:Arreter() self.phaseClient = "final" end

function CC:Detruire()
	if self.detruit then return end
	self.detruit = true
	CAS:UnbindAction("APCrimson")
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
	if CC._actif == self then CC._actif = nil end
	for _, delai in ipairs({ 0.3, 1.5 }) do
		task.delay(delai, function()
			if CC._actif == nil and cam.CameraType == Enum.CameraType.Scriptable then cam.CameraType = Enum.CameraType.Custom end
		end)
	end
end

-- ================= TUTORIEL INTERACTIF (local, sans enjeu) =================
CC.ETAPES_TUTO = {
	{ titre = "OBSERVER ET REPRODUIRE", texte = "Des runes vont s'allumer en ROUGE, une par une.\n\nRetiens-les, puis touche-les dans le même ordre.", spec = { n = 3 } },
	{ titre = "LE MÉLANGE", texte = "Après l'observation, les plaques changent de place.\n\nRetiens les SYMBOLES, pas leur position : retrouve-les où qu'elles soient.", spec = { n = 3, melange = true } },
	{ titre = "L'ORDRE INVERSE", texte = "Cette fois, touche les runes rouges en partant de la DERNIÈRE allumée, jusqu'à la première.", spec = { n = 3, inverse = true } },
	{ titre = "LES LEURRES DORÉS", texte = "Certaines runes s'allument en OR : ce sont des leurres.\n\nNe les touche pas : seules les runes ROUGES comptent.", spec = { n = 3, dorees = 2 } },
	{ titre = "LE MIROIR", texte = "Chaque rune a un REFLET sur le plateau : le même symbole retourné gauche-droite.\n\nEn mode miroir, touche le REFLET de chaque rune rouge, dans l'ordre.", spec = { n = 2, miroir = true }, paire = true },
	{ titre = "LES COMBINAISONS", texte = "En Expert et Hyper, les règles se combinent. La carte de la règle s'affiche avant chaque manche et reste à droite.\n\nIci : ordre inverse ET mélange.", spec = { n = 4, inverse = true, melange = true } },
}

function CC:finLocale(reussie, motif)
	if self.verrou then return end
	self.verrou = true
	self.tutoResultat = reussie
	local sol
	if not reussie then
		local caseDe = {}
		for c, id in ipairs(self.apresLocal) do caseDe[id] = c end
		sol = {}
		for i, id in ipairs(self.attenduLocal) do sol[i] = caseDe[id] end
	end
	self:bilanManche(reussie, motif, reussie and self.erreursManche == 0, sol)
end

function CC:montrerPaire(info)
	local caseDe = {}
	for c, id in ipairs(info.plateau) do caseDe[id] = c end
	for c, id in ipairs(info.plateau) do
		local j = caseDe[L.Jumelle(id)]
		local deja = false
		for _, e in ipairs(info.montre) do if e.c == c or e.c == j then deja = true end end
		if j and not deja then
			for _ = 1, 3 do
				if self.detruit or (self.ctrlTuto and self.ctrlTuto.passer) then return end -- K-37
				self:etatPlaque(self.parCase[c], "dore"); self:etatPlaque(self.parCase[j], "dore")
				task.wait(0.55)
				if self.detruit then return end
				self:etatPlaque(self.parCase[c], "repos"); self:etatPlaque(self.parCase[j], "repos")
				task.wait(0.25)
			end
			return
		end
	end
end

-- K-37 (15/12/2026, D-67) : « Passer » rend la main tout de suite. Les attentes du tutoriel s'interrompent des que
-- ctrl.passer est vrai (avant : jusqu'a 1,4 + 0,45 x nb s, environ 2,8 s), et une plaque ne peut plus etre touchee
-- apres « Passer » (pas de validation accidentelle avant le retour au menu).
function CC:LancerTutoriel(ctrl, fin)
	self.local_ = true
	self.ctrlTuto = ctrl
	local function attendre(d)
		local t = os.clock() + d
		while os.clock() < t and not ctrl.passer and not self.detruit do task.wait(0.05) end
	end
	self.viesMax, self.vies = 3, 3
	self.panneauStats.Visible = false
	self.panneauTuto.Visible = true
	self.bilans = {}
	K.tween(self.voile, 0.6, { BackgroundTransparency = 1 })
	self:brancherEntrees()
	self.connexion = RunService.RenderStepped:Connect(function() self:boucle() end)
	local rnd = Random.new()
	task.spawn(function()
		local etapes = CC.ETAPES_TUTO
		for i, et in ipairs(etapes) do
			if ctrl.passer or self.detruit then break end
			for essai = 1, 6 do
				if ctrl.passer or self.detruit then break end
				self.tutoEtape.Text = "TUTORIEL  ·  ÉTAPE " .. i .. " / " .. #etapes .. ((essai > 1) and "   ·   on recommence" or "")
				self.tutoTitre.Text = et.titre
				self.tutoTexte.Text = et.texte
				self.titreTuto = "TUTORIEL  ·  ÉTAPE " .. i .. " / " .. #etapes
				local m = L.GenererManche(3, et.spec, rnd)
				local info = L.Publique(m)
				local now = maintenant()
				local annonce = (essai == 1) and 3.4 or 2.2
				if et.paire and essai == 1 then annonce += 2.6; info.dureeCarte = 3.1 end
				info.numero, info.total, info.nb = i, #etapes, #m.attendu
				info.nouvelles = (essai == 1) and { "inverse", "miroir", "ignorer", "melange" } or {}
				info.tMontre = now + annonce
				info.allume, info.intervalle = 0.95, 1.35
				local finMontre = info.tMontre + #info.montre * info.intervalle
				info.tMel = finMontre + 0.3
				info.dureeMel = m.perm and C.MELANGE or 0
				info.tReponse = info.tMel + info.dureeMel + (m.perm and 0.2 or 0)
				info.limite = 30
				self:chargerManche(info)
				self.pisteManches.Visible = false
				if et.paire and essai == 1 then
					attendre(3.2) -- K-37 (avant : task.wait(3.2))
					if ctrl.passer or self.detruit then break end
					self:phaseTexte("EXEMPLE : UNE RUNE ET SON REFLET", Color3.fromRGB(255, 210, 120))
					self:montrerPaire(info)
				end
				self.tutoResultat = nil
				while self.tutoResultat == nil and not ctrl.passer and not self.detruit do task.wait(0.1) end
				if ctrl.passer or self.detruit then break end -- K-37 : retour immediat
				if self.tutoResultat then
					attendre(1.4) -- K-37 (avant : task.wait(1.4))
					break
				else
					attendre(1.4 + 0.45 * info.nb) -- K-37 (avant : task.wait(1.4 + 0.45 * info.nb))
				end
			end
		end
		if not self.detruit then fin(ctrl.passer) end
	end)
end

return CC
