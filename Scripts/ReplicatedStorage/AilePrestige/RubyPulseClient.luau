-- RubyPulseClient : ecran de jeu de Ruby Pulse (cristal a quatre facettes, impulsions, effets).
-- Affichage et prediction seulement : le serveur reste seul juge du score, du combo et des etoiles.
-- Le meme moteur sert au tutoriel interactif (mode local, sans aucune recompense).
local RunService = game:GetService("RunService")
local AP = script.Parent
local K = require(AP:WaitForChild("InterfaceLuxe"))
local C = require(AP:WaitForChild("RubyPulseConfig"))

local RP = {}
RP.__index = RP

local CX, CY = 960, 585
local RH, RS = 172, 430
local CR = 236
local DIRS = { Vector2.new(0, -1), Vector2.new(1, 0), Vector2.new(0, 1), Vector2.new(-1, 0) }
local JCOUL = { parfait = Color3.fromRGB(255, 226, 150), bien = Color3.fromRGB(255, 150, 185), juste = Color3.fromRGB(255, 170, 90),
	rate = Color3.fromRGB(170, 150, 160), noire = Color3.fromRGB(255, 60, 90), relache = Color3.fromRGB(170, 150, 160), queue = Color3.fromRGB(255, 226, 150), evitee = Color3.fromRGB(220, 200, 170) }
local JTEXTE = { parfait = "PARFAIT", bien = "BIEN", juste = "JUSTE", rate = "RATÉ", noire = "NOIRE !", relache = "RELÂCHÉ !", queue = "MAINTENU !" }
local HAUTEURS = { 1.335, 1.5, 1.0, 1.122 }
local SONS = {
	tap = "rbxasset://sounds/electronicpingshort.wav",
	battement = "rbxassetid://9120316958",
	noire = "rbxassetid://9119592127",
	souffle = "rbxassetid://9120718279",
	combo = "rbxassetid://9114619050",
}
RP.SONS = SONS

local function v2(x, y) return UDim2.fromOffset(x, y) end
local function maintenant() return workspace:GetServerTimeNow() end

-- =================== CONSTRUCTION ===================
function RP.new(racine, appareil)
	local self = setmetatable({}, RP)
	self.racine = racine
	self.appareil = appareil or "clavier"
	self.notes, self.parId, self.visibles = {}, {}, {}
	self.pool, self.poolEclats = {}, {}
	self.tenus = {}
	self.c = { parfait = 0, bien = 0, juste = 0, rate = 0 }
	self.score, self.combo, self.comboMax, self.prec = 0, 0, 0, 100
	self.dernierPalier = 0
	self:construire()
	return self
end

function RP:construire()
	local scene = K.cadre(self.racine, { Name = "RubyPulse", BackgroundTransparency = 1, Size = v2(1920, 1080), ZIndex = 1 })
	self.scene = scene
	-- rayons Art deco tournants
	local rayons = K.cadre(scene, { Name = "Rayons", BackgroundTransparency = 1, Size = v2(10, 10), Position = v2(CX, CY), AnchorPoint = Vector2.new(0.5, 0.5) })
	for i = 0, 23 do
		local r = K.cadre(rayons, { Size = v2((i % 2 == 0) and 5 or 2, 1500), AnchorPoint = Vector2.new(0.5, 0.5), Position = v2(5, 5), Rotation = i * 7.5,
			BackgroundColor3 = K.C.or_, BackgroundTransparency = (i % 2 == 0) and 0.9 or 0.94 })
		K.degrade(r, K.C.or_, K.C.or_, 90).Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.35, 0.2), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(0.65, 0.2), NumberSequenceKeypoint.new(1, 1) })
	end
	self.rayons = rayons
	-- halos du coeur
	self.halos = {}
	for i, t in ipairs({ { 760, 0.93 }, { 560, 0.89 }, { 400, 0.84 } }) do
		local h = K.cercle(scene, t[1], v2(CX, CY), K.C.rubis, { BackgroundTransparency = t[2] })
		self.halos[i] = { o = h, t = t[2], taille = t[1] }
	end
	-- couloirs des quatre facettes
	self.cibles, self.indices = {}, {}
	for f, d in ipairs(DIRS) do
		local L = RS - RH
		local mid = Vector2.new(CX, CY) + d * (RH + L / 2)
		local ligne = K.cadre(scene, { Size = (d.X == 0) and v2(3, L) or v2(L, 3), AnchorPoint = Vector2.new(0.5, 0.5), Position = v2(mid.X, mid.Y), BackgroundColor3 = K.C.or_, BackgroundTransparency = 0.35 })
		local rot = (f == 1) and 90 or ((f == 2) and 180 or ((f == 3) and 270 or 0))
		local g = K.degrade(ligne, K.C.or_, K.C.or_, rot)
		g.Transparency = NumberSequence.new(1, 0.1)
		for k, rr in ipairs({ 230, 290, 350, 410 }) do
			local p = Vector2.new(CX, CY) + d * rr
			local lz = K.losange(scene, 14 - k, v2(p.X, p.Y), K.C.or_, { BackgroundTransparency = 1 })
			K.trait(lz, K.C.or_, 1.5, 0.25 + k * 0.12)
		end
		local pc = Vector2.new(CX, CY) + d * RH
		local cible = K.cercle(scene, 66, v2(pc.X, pc.Y), K.C.rubisSombre, { BackgroundTransparency = 0.35, ZIndex = 3 })
		local tr = K.trait(cible, K.C.or_, 3, 0)
		K.or_(tr, 45)
		local inner = K.cercle(cible, 46, UDim2.fromScale(0.5, 0.5), K.C.rubis, { BackgroundTransparency = 1, ZIndex = 3 })
		K.trait(inner, K.C.orClair, 1, 0.5)
		local ind = K.texte(cible, "", 24, { Size = UDim2.fromScale(1, 1), TextColor3 = K.C.orClair, TextTransparency = 0.35, ZIndex = 4 })
		self.cibles[f] = { o = cible, trait = tr, pos = pc }
		self.indices[f] = ind
	end
	-- cristal
	local cr = K.cadre(scene, { Name = "Cristal", BackgroundTransparency = 1, Size = v2(CR, CR), AnchorPoint = Vector2.new(0.5, 0.5), Position = v2(CX, CY), ZIndex = 5 })
	self.cristal = cr
	self.echelleCristal = K.new("UIScale", { Scale = 1 }, cr)
	local etoile = K.losange(cr, CR * 1.0, UDim2.fromScale(0.5, 0.5), K.C.rubisSombre, { ZIndex = 5 })
	K.new("UIGradient", { Rotation = 45, Color = ColorSequence.new(Color3.fromRGB(120, 80, 30), Color3.fromRGB(40, 10, 10)) }, etoile)
	local te = K.trait(etoile, K.C.or_, 3, 0); K.or_(te, 0)
	self.facettes = {}
	local h = CR / 2
	local cote = h * math.sqrt(2)
	local defs = {
		{ clip = { 0, 0, CR, h }, centre = { h, 0 }, rot = 45 },
		{ clip = { h, 0, h, CR }, centre = { h, h }, rot = 135 },
		{ clip = { 0, h, CR, h }, centre = { h, h }, rot = 225 },
		{ clip = { 0, 0, h, CR }, centre = { 0, h }, rot = -45 },
	}
	for f, df in ipairs(defs) do
		local clip = K.cadre(cr, { BackgroundTransparency = 1, ClipsDescendants = true, Position = v2(df.clip[1], df.clip[2]), Size = v2(df.clip[3], df.clip[4]), ZIndex = 6 })
		local fac = K.losange(clip, cote, v2(df.centre[1], df.centre[2]), K.C.rubis, { ZIndex = 6 })
		K.new("UIGradient", { Rotation = df.rot, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 96, 130)), ColorSequenceKeypoint.new(0.55, Color3.fromRGB(190, 14, 50)), ColorSequenceKeypoint.new(1, Color3.fromRGB(70, 2, 20)) }) }, fac)
		K.trait(fac, K.C.or_, 2, 0.1)
		local flash = K.losange(clip, cote, v2(df.centre[1], df.centre[2]), Color3.new(1, 1, 1), { BackgroundTransparency = 1, ZIndex = 7 })
		self.facettes[f] = { o = fac, flash = flash }
	end
	local cadre = K.cadre(cr, { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 8 })
	local tc = K.trait(cadre, K.C.or_, 3, 0); K.or_(tc, 45)
	-- reflet qui balaie le cristal
	local clipR = K.cadre(cr, { BackgroundTransparency = 1, ClipsDescendants = true, Size = UDim2.fromScale(1, 1), ZIndex = 8 })
	self.reflet = K.cadre(clipR, { Size = v2(40, CR * 2), AnchorPoint = Vector2.new(0.5, 0.5), Position = v2(-80, h), Rotation = 30, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.82, ZIndex = 8 })
	K.degrade(self.reflet, Color3.new(1, 1, 1), Color3.new(1, 1, 1), 0).Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) })
	local table_ = K.losange(cr, 104, UDim2.fromScale(0.5, 0.5), K.C.rubis, { ZIndex = 9 })
	K.new("UIGradient", { Rotation = 0, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 120, 150)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(200, 20, 60)), ColorSequenceKeypoint.new(1, Color3.fromRGB(110, 4, 30)) }) }, table_)
	K.trait(table_, K.C.or_, 2, 0.05)
	self.tableCristal = table_
	local gemme = K.losange(cr, 40, UDim2.fromScale(0.5, 0.5), K.C.orClair, { ZIndex = 10 })
	K.new("UIGradient", { Rotation = 0, Color = ColorSequence.new(Color3.fromRGB(255, 250, 235), Color3.fromRGB(230, 170, 80)) }, gemme)
	K.trait(gemme, Color3.fromRGB(120, 70, 20), 2, 0.2)
	self.gemme = gemme
	-- calques
	self.calqueImpulsions = K.cadre(scene, { Name = "Impulsions", BackgroundTransparency = 1, Size = v2(1920, 1080), ZIndex = 10 })
	self.calqueEffets = K.cadre(scene, { Name = "Effets", BackgroundTransparency = 1, Size = v2(1920, 1080), ZIndex = 20 })
	self:construireHud()
end

function RP:construireHud()
	local scene = self.scene
	local titre = K.texte(scene, C.TITRE, 52, { Position = v2(960, 46), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(800, 60), ZIndex = 30, TextColor3 = Color3.new(1, 1, 1) })
	K.or_(titre, 90); K.contour(titre, Color3.fromRGB(60, 10, 20), 2)
	self.badge = K.texte(scene, "", 22, { Position = v2(960, 92), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(600, 30), ZIndex = 30, TextColor3 = K.C.rose, FontFace = K.POLICE_FINE })
	local barre = K.cadre(scene, { Position = v2(560, 120), Size = v2(800, 10), BackgroundColor3 = Color3.fromRGB(50, 8, 22), ZIndex = 30 })
	K.coins(barre, 5); K.trait(barre, K.C.or_, 1, 0.5)
	self.barre = K.cadre(barre, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = K.C.or_, ZIndex = 31 })
	K.coins(self.barre, 5); K.or_(self.barre, 0)
	self.barreGemme = K.losange(barre, 18, UDim2.fromScale(0, 0.5), K.C.orClair, { ZIndex = 32 })
	K.trait(self.barreGemme, K.C.rubis, 2, 0)
	-- panneau gauche : precision
	local g = K.panneau(scene, v2(110, 300), v2(390, 540), { ZIndex = 30 })
	local function lbl(par, txt, taille, y, col, props)
		local t = K.texte(par, txt, taille, { Position = v2(0, y), Size = v2(390, taille + 10), TextColor3 = col or K.C.blanc, ZIndex = 32 })
		for k, v in pairs(props or {}) do t[k] = v end
		return t
	end
	local lp = lbl(g, "PRÉCISION", 26, 30, K.C.or_); K.or_(lp)
	self.txtPrec = lbl(g, "100,00 %", 62, 72, K.C.blanc, { FontFace = K.POLICE_CHIFFRES })
	K.contour(self.txtPrec, Color3.fromRGB(90, 10, 30), 2)
	K.cadre(g, { Position = v2(40, 160), Size = v2(310, 2), BackgroundColor3 = K.C.or_, BackgroundTransparency = 0.5, ZIndex = 32 })
	self.compteurs = {}
	for i, j in ipairs({ "parfait", "bien", "juste", "rate" }) do
		local y = 190 + (i - 1) * 62
		K.losange(g, 18, v2(62, y + 18), JCOUL[j], { ZIndex = 32 })
		K.texte(g, JTEXTE[j], 26, { Position = v2(88, y), Size = v2(200, 36), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = JCOUL[j], ZIndex = 32 })
		self.compteurs[j] = K.texte(g, "0", 30, { Position = v2(240, y), Size = v2(110, 36), TextXAlignment = Enum.TextXAlignment.Right, FontFace = K.POLICE_CHIFFRES, ZIndex = 32 })
	end
	K.cadre(g, { Position = v2(40, 448), Size = v2(310, 2), BackgroundColor3 = K.C.or_, BackgroundTransparency = 0.5, ZIndex = 32 })
	self.txtComboMax = lbl(g, "MEILLEUR COMBO  0", 22, 470, K.C.rose, { FontFace = K.POLICE_FINE })
	-- panneau droit : score, combo, multiplicateur
	local d = K.panneau(scene, v2(1420, 300), v2(390, 540), { ZIndex = 30 })
	local ls = lbl(d, "SCORE", 26, 30, K.C.or_); K.or_(ls)
	self.txtScore = lbl(d, "0", 56, 74, K.C.blanc, { FontFace = K.POLICE_CHIFFRES })
	K.contour(self.txtScore, Color3.fromRGB(90, 10, 30), 2)
	K.cadre(d, { Position = v2(40, 160), Size = v2(310, 2), BackgroundColor3 = K.C.or_, BackgroundTransparency = 0.5, ZIndex = 32 })
	local lc = lbl(d, "COMBO", 26, 180, K.C.or_); K.or_(lc)
	self.txtCombo = lbl(d, "0", 76, 216, K.C.blanc, { FontFace = K.POLICE_CHIFFRES })
	self.echelleCombo = K.new("UIScale", { Scale = 1 }, self.txtCombo)
	local anneau = K.cercle(d, 128, v2(195, 400), K.C.rubisSombre, { BackgroundTransparency = 0.2, ZIndex = 32 })
	local ta = K.trait(anneau, K.C.or_, 4, 0); K.or_(ta, 45)
	self.anneauMult = anneau
	self.txtMult = K.texte(anneau, "×1", 50, { Size = UDim2.fromScale(1, 1), FontFace = K.POLICE_CHIFFRES, ZIndex = 33 })
	K.or_(self.txtMult, 90)
	self.echelleMult = K.new("UIScale", { Scale = 1 }, anneau)
	local bp = K.cadre(d, { Position = v2(95, 482), Size = v2(200, 8), BackgroundColor3 = Color3.fromRGB(50, 8, 22), ZIndex = 32 })
	K.coins(bp, 4)
	self.barreMult = K.cadre(bp, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = K.C.rubisClair, ZIndex = 33 })
	K.coins(self.barreMult, 4)
	self.txtProchain = lbl(d, "", 16, 494, K.C.rose, { FontFace = K.POLICE_FINE })
	-- jugement, compte a rebours, banniere de combo, aide
	self.txtJuge = K.texte(scene, "", 50, { Position = v2(CX, CY - 4), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(320, 64), ZIndex = 40 })
	self.contourJuge = K.contour(self.txtJuge, Color3.fromRGB(40, 4, 14), 3)
	self.echelleJuge = K.new("UIScale", { Scale = 1 }, self.txtJuge)
	self.txtEcart = K.texte(scene, "", 19, { Position = v2(CX, CY + 40), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(260, 24), ZIndex = 40, TextColor3 = K.C.rose, FontFace = K.POLICE_FINE })
	K.contour(self.txtEcart, Color3.fromRGB(40, 4, 14), 2)
	self.txtDecompte = K.texte(scene, "", 210, { Position = v2(CX, CY), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(900, 240), ZIndex = 45, FontFace = K.POLICE_CHIFFRES })
	K.or_(self.txtDecompte, 90); self.contourDecompte = K.contour(self.txtDecompte, Color3.fromRGB(60, 6, 20), 4)
	self.echelleDecompte = K.new("UIScale", { Scale = 1 }, self.txtDecompte)
	local ban = K.cadre(scene, { Position = v2(CX, CY), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(1920, 150), BackgroundColor3 = Color3.fromRGB(20, 2, 8), BackgroundTransparency = 1, ZIndex = 44 })
	local gb = K.degrade(ban, K.C.rubisSombre, K.C.rubisSombre, 0)
	gb.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.1), NumberSequenceKeypoint.new(1, 1) })
	self.banniere = ban
	self.txtBanniere = K.texte(ban, "", 84, { Size = UDim2.fromScale(1, 1), ZIndex = 45, TextTransparency = 1 })
	K.or_(self.txtBanniere, 90)
	self.contourBanniere = K.contour(self.txtBanniere, Color3.fromRGB(70, 6, 24), 3, 1)
	self.txtAide = K.texte(scene, "", 22, { Position = v2(960, 1040), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(1400, 30), ZIndex = 30, TextColor3 = K.C.rose, FontFace = K.POLICE_FINE })
	self.vignette = K.cadre(scene, { Size = v2(1920, 1080), BackgroundColor3 = Color3.fromRGB(255, 20, 60), BackgroundTransparency = 1, ZIndex = 50 })
	self:majAppareil(self.appareil)
end

local GLYPHES = {
	clavier = { "↑", "→", "↓", "←" },
	manette = { "Y", "B", "A", "X" },
	tactile = { "", "", "", "" },
}
function RP:majAppareil(app)
	self.appareil = app
	for f = 1, 4 do self.indices[f].Text = GLYPHES[app] and GLYPHES[app][f] or "" end
	if app == "manette" then self.txtAide.Text = "Croix directionnelle ou Y · B · A · X   —   Select : quitter"
	elseif app == "tactile" then self.txtAide.Text = "Touche l'écran du côté de la facette (haut, droite, bas, gauche) — plusieurs doigts pour les doubles"
	else self.txtAide.Text = "Flèches, Z Q S D ou W A S D   —   garde la touche enfoncée pour les impulsions à maintenir" end
end

-- =================== IMPULSIONS ===================
function RP:objetImpulsion(n)
	local o = table.remove(self.pool)
	if not o then
		local f = K.cadre(self.calqueImpulsions, { BackgroundTransparency = 1, Size = v2(1, 1), ZIndex = 11 })
		local traine = K.cadre(f, { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = K.C.rubis, BackgroundTransparency = 0.3, ZIndex = 11, Visible = false })
		K.coins(traine, 13)
		K.degrade(traine, Color3.fromRGB(255, 90, 130), Color3.fromRGB(150, 10, 40), 0)
		local trT = K.trait(traine, K.C.or_, 2, 0.2)
		local halo = K.cercle(f, 84, v2(0, 0), K.C.rubis, { BackgroundTransparency = 0.78, ZIndex = 12 })
		local orbe = K.cercle(f, 50, v2(0, 0), K.C.rubis, { ZIndex = 13 })
		local gr = K.new("UIGradient", { Rotation = 45, Color = ColorSequence.new(Color3.fromRGB(255, 120, 150), Color3.fromRGB(170, 8, 44)) }, orbe)
		local tro = K.trait(orbe, K.C.orClair, 3, 0)
		local coeur = K.cercle(orbe, 16, UDim2.fromScale(0.5, 0.5), Color3.new(1, 1, 1), { BackgroundTransparency = 0.15, ZIndex = 14 })
		local croix = K.texte(orbe, "✕", 30, { Size = UDim2.fromScale(1, 1), TextColor3 = Color3.fromRGB(255, 60, 90), ZIndex = 14, Visible = false })
		local lien = K.cadre(self.calqueImpulsions, { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = K.C.or_, BackgroundTransparency = 0.25, ZIndex = 10, Visible = false })
		o = { f = f, traine = traine, trT = trT, halo = halo, orbe = orbe, gr = gr, tro = tro, coeur = coeur, croix = croix, lien = lien }
	end
	local noire = n.k == "n"
	o.orbe.BackgroundColor3 = noire and Color3.fromRGB(14, 6, 10) or K.C.rubis
	o.gr.Enabled = not noire
	o.tro.Color = noire and Color3.fromRGB(255, 50, 80) or K.C.orClair
	o.tro.Thickness = n.g and 4 or 3
	o.coeur.Visible = not noire
	o.croix.Visible = noire
	o.halo.BackgroundColor3 = noire and Color3.fromRGB(80, 0, 20) or K.C.rubis
	o.halo.BackgroundTransparency = noire and 0.6 or 0.78
	o.traine.Visible = n.k == "m"
	o.traine.BackgroundTransparency = 0.3
	o.trT.Color = K.C.or_
	o.lien.Visible = false
	o.orbe.Size = v2(50, 50)
	o.f.Visible = true
	o.f.Parent = self.calqueImpulsions
	return o
end

function RP:rendre(n)
	if n.obj then
		n.obj.f.Visible = false
		n.obj.lien.Visible = false
		table.insert(self.pool, n.obj)
		n.obj = nil
	end
	self.visibles[n] = nil
end

function RP:AjouterNotes(liste)
	for _, n in ipairs(liste) do
		if not self.parId[n.id] then
			self.parId[n.id] = n
			table.insert(self.notes, n)
		end
	end
	-- partenaires des doubles (meme groupe, meme instant)
	local parGroupe = {}
	for _, n in ipairs(liste) do
		if n.g then
			local cle = n.g .. ":" .. string.format("%.3f", n.t)
			if parGroupe[cle] then n.partenaire = parGroupe[cle]; parGroupe[cle].partenaire = n else parGroupe[cle] = n end
		end
	end
end

-- =================== EFFETS ===================
function RP:eclats(pos, couleur, nb, force)
	for i = 1, nb do
		local e = table.remove(self.poolEclats)
		if not e then e = K.losange(self.calqueEffets, 12, v2(0, 0), couleur, { ZIndex = 21 }) end
		e.BackgroundColor3 = couleur
		e.BackgroundTransparency = 0
		e.Size = v2(math.random(8, 15), math.random(8, 15))
		e.Position = v2(pos.X, pos.Y)
		e.Visible = true
		local a = math.random() * math.pi * 2
		local dist = (force or 90) * (0.5 + math.random() * 0.8)
		local cible = pos + Vector2.new(math.cos(a), math.sin(a)) * dist
		local tw = K.tween(e, 0.45 + math.random() * 0.25, { Position = v2(cible.X, cible.Y), BackgroundTransparency = 1, Rotation = 45 + math.random(-90, 90) })
		tw.Completed:Once(function() e.Visible = false; table.insert(self.poolEclats, e) end)
	end
end

function RP:onde(pos, couleur, taille)
	local o = K.cercle(self.calqueEffets, 60, v2(pos.X, pos.Y), couleur, { BackgroundTransparency = 1, ZIndex = 22 })
	local t = K.trait(o, couleur, 4, 0)
	K.tween(o, 0.4, { Size = v2(taille or 160, taille or 160) })
	local tw = K.tween(t, 0.4, { Transparency = 1, Thickness = 1 })
	tw.Completed:Once(function() o:Destroy() end)
end

function RP:flashFacette(f, couleur, intensite)
	local fl = self.facettes[f].flash
	fl.BackgroundColor3 = couleur or Color3.new(1, 1, 1)
	fl.BackgroundTransparency = 1 - (intensite or 0.6)
	K.tween(fl, 0.28, { BackgroundTransparency = 1 })
end

function RP:afficherJuge(j, ecart)
	local t = self.txtJuge
	t.Text = JTEXTE[j] or ""
	t.TextColor3 = JCOUL[j] or K.C.blanc
	t.TextTransparency = 0
	self.echelleJuge.Scale = 1.35
	K.tween(self.echelleJuge, 0.18, { Scale = 1 }, Enum.EasingStyle.Back)
	self.jugeJusqua = os.clock() + 0.55
	if ecart and (j == "bien" or j == "juste") then
		self.txtEcart.Text = (ecart < 0) and "TROP TÔT" or "TROP TARD"
		self.txtEcart.TextTransparency = 0
	else self.txtEcart.TextTransparency = 1 end
end

function RP:son(cle, volume, vitesse) return K.son(SONS[cle] or cle, volume, vitesse) end

function RP:banniereCombo(texte)
	self.txtBanniere.Text = texte
	self.txtBanniere.TextTransparency = 0
	self.contourBanniere.Transparency = 0
	self.banniere.BackgroundTransparency = 0.25
	local ech = self.txtBanniere:FindFirstChildOfClass("UIScale") or K.new("UIScale", {}, self.txtBanniere)
	ech.Scale = 0.6
	K.tween(ech, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	task.delay(1.1, function()
		K.tween(self.txtBanniere, 0.4, { TextTransparency = 1 })
		K.tween(self.contourBanniere, 0.4, { Transparency = 1 })
		K.tween(self.banniere, 0.4, { BackgroundTransparency = 1 })
	end)
	for k = 1, 4 do self:eclats(Vector2.new(CX + (k - 2.5) * 260, CY), K.C.orClair, 10, 160) end
	self:son("combo", 0.45, 1)
end

-- =================== ETAT (serveur ou tutoriel) ===================
function RP:majHud()
	self.txtScore.Text = K.milliers(self.score)
	self.txtCombo.Text = tostring(self.combo)
	self.txtPrec.Text = K.pourcent(self.prec)
	self.txtComboMax.Text = "MEILLEUR COMBO  " .. self.comboMax
	for j, t in pairs(self.compteurs) do t.Text = tostring(self.c[j] or 0) end
	local frac, prochain = C.Palier(self.combo)
	self.barreMult.Size = UDim2.fromScale(math.clamp(frac, 0, 1), 1)
	self.txtProchain.Text = prochain and ("prochain : ×" .. prochain) or "multiplicateur maximum"
	local m = C.MultPourCombo(self.combo)
	if self.txtMult.Text ~= "×" .. m then
		self.txtMult.Text = "×" .. m
		self.echelleMult.Scale = 1.3
		K.tween(self.echelleMult, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
	end
end

function RP:SurJuge(d)
	local n = self.parId[d.id]
	local ancienCombo = self.combo
	if d.score then self.score = d.score end
	if d.combo then self.combo = d.combo; self.comboMax = math.max(self.comboMax, d.combo) end
	if d.prec then self.prec = d.prec end
	local j = d.j
	if j == "parfait" or j == "bien" or j == "juste" then
		self.c[j] += 1
		if n and not n.predit then self:effetReussite(n, j, d.ecart) end
	elseif j == "rate" then
		self.c.rate += 1
		if n and n.k == "m" then n.casse = true end
		self:afficherJuge("rate")
		if n then n.manque = true end
		self:son("tap", 0.3, 0.45)
	elseif j == "noire" then
		self.c.rate += 0
		if n and not n.predit then self:effetNoire(n) end
	elseif j == "relache" then
		if n then n.casse = true; n.tenu = false end
		self:afficherJuge("relache")
		self:son("tap", 0.3, 0.5)
	elseif j == "queue" then
		if n then
			n.tenu = false; n.queueOk = true
			local p = self.cibles[n.f].pos
			self:eclats(p, K.C.orClair, 12, 110); self:onde(p, K.C.orClair, 190)
			self:flashFacette(n.f, K.C.orClair, 0.7)
			self:rendre(n)
		end
		self:son("tap", 0.3, HAUTEURS[n and n.f or 1] * 1.5)
	elseif j == "evitee" then
		if n then
			local p = self.cibles[n.f].pos
			self:onde(p, Color3.fromRGB(120, 120, 120), 110)
			self:rendre(n)
		end
	end
	if self.combo == 0 and ancienCombo >= 10 then self.dernierPalier = 0 end
	local m = C.MultPourCombo(self.combo)
	if m > self.dernierPalier and m > 1 then
		self.dernierPalier = m
		self:banniereCombo("COMBO " .. self.combo .. "  ·  ×" .. m)
	elseif self.combo > 0 and self.combo % 50 == 0 and self.combo >= 150 then
		self:banniereCombo("COMBO " .. self.combo)
	end
	if self.combo > ancienCombo then
		self.echelleCombo.Scale = 1.25
		K.tween(self.echelleCombo, 0.15, { Scale = 1 })
	end
	self:majHud()
end

function RP:SurVide(d)
	if d.combo then self.combo = d.combo end
	self.dernierPalier = 0
	self:majHud()
end

function RP:effetReussite(n, j, ecart)
	local p = self.cibles[n.f].pos
	self:afficherJuge(j, ecart)
	local col = JCOUL[j]
	self:eclats(p, col, (j == "parfait") and 14 or 8, (j == "parfait") and 120 or 80)
	self:onde(p, col, (j == "parfait") and 200 or 150)
	self:flashFacette(n.f, (j == "parfait") and K.C.orClair or Color3.new(1, 1, 1), (j == "parfait") and 0.75 or 0.5)
	self:son("tap", (j == "parfait") and 0.42 or 0.32, HAUTEURS[n.f])
	if j == "parfait" then self:son("tap", 0.12, HAUTEURS[n.f] * 2) end
	self.cibles[n.f].trait.Thickness = 7
	K.tween(self.cibles[n.f].trait, 0.25, { Thickness = 3 })
	if n.k == "m" then n.tenu = true else self:rendre(n) end
end

function RP:effetNoire(n)
	local p = self.cibles[n.f].pos
	self:afficherJuge("noire")
	self:eclats(p, Color3.fromRGB(40, 10, 16), 14, 120)
	self:onde(p, Color3.fromRGB(255, 40, 70), 220)
	self:son("noire", 0.35, 1)
	self:son("tap", 0.3, 0.35)
	self.vignette.BackgroundTransparency = 0.7
	K.tween(self.vignette, 0.45, { BackgroundTransparency = 1 })
	self.secousse = os.clock() + 0.3
	self:rendre(n)
end

-- =================== ENTREES ===================
function RP:chercher(f, t, fen)
	local reel, eR, noire, eN = nil, 1e9, nil, 1e9
	for _, n in ipairs(self.notes) do
		if n.f == f and not n.predit and not n.manque and not n.fini then
			local e = math.abs(t - n.t)
			if e <= fen[3] then
				if n.k == "n" then if e < eN then noire, eN = n, e end
				elseif e < eR then reel, eR = n, e end
			end
		end
	end
	return reel, eR, noire, eN
end

function RP:Appui(f)
	if not self.actif or self.tenus[f] then return end
	self.tenus[f] = true
	local t = maintenant()
	self:flashFacette(f, Color3.new(1, 1, 1), 0.25)
	if self.envoyer then self.envoyer({ k = "p", f = f, t = t }) end
	local fen = self.info.fen
	local reel, eR, noire, eN = self:chercher(f, t, fen)
	if reel and (not noire or eR <= eN) then
		local j = C.Juger(t - reel.t, fen)
		reel.predit = j
		self:effetReussite(reel, j, t - reel.t)
		if self.local_ then self:jugeLocal(reel, j, t - reel.t) end
	elseif noire then
		noire.predit = "noire"
		self:effetNoire(noire)
		if self.local_ then self:jugeLocalNoire(noire) end
	else
		if self.local_ and self.combo > 0 then self.combo = 0; self.dernierPalier = 0; self:majHud() end
	end
end

function RP:Relache(f)
	if not self.tenus[f] then return end
	self.tenus[f] = false
	local t = maintenant()
	if self.envoyer then self.envoyer({ k = "r", f = f, t = t }) end
	for _, n in ipairs(self.notes) do
		if n.f == f and n.k == "m" and n.tenu and not n.queueOk then
			if t < n.fin - C.TOLERANCE_RELACHE then
				n.tenu = false; n.casse = true
				if self.local_ then self:SurJuge({ id = n.id, j = "relache", combo = 0, score = self.score, prec = self.prec }) end
			elseif self.local_ then self:queueLocale(n) end
		end
	end
end

-- =================== BOUCLE D'AFFICHAGE ===================
function RP:maj(dt)
	local now = maintenant()
	local info = self.info
	local ap = info.approche
	-- rythme cardiaque du cristal
	local phase = ((now - info.t0) * info.bpm / 60) % 1
	if now < info.t0 then phase = 0.99 end
	local pulse = math.exp(-phase * 7)
	self.echelleCristal.Scale = 1 + 0.045 * pulse
	for i, h in ipairs(self.halos) do h.o.BackgroundTransparency = h.t - 0.06 * pulse * (4 - i) / 3 end
	local battement = math.floor((now - info.t0) * info.bpm / 60)
	if self.actif and now >= info.t0 and now <= info.finPrevue and battement ~= self.dernierBattement then
		self.dernierBattement = battement
		if battement % 2 == 0 then self:son("battement", 0.22, 1) end
	end
	self.rayons.Rotation = (os.clock() * 4) % 360
	local tr = (os.clock() % 3.2) / 3.2
	self.reflet.Position = v2(-80 + tr * 3 * CR, CR / 2)
	-- progression
	local prog = math.clamp((now - info.t0) / (info.finPrevue - info.t0), 0, 1)
	self.barre.Size = UDim2.fromScale(prog, 1)
	self.barreGemme.Position = UDim2.fromScale(prog, 0.5)
	-- compte a rebours
	local reste = info.t0 - now
	if reste > 0 and reste <= C.COMPTE_A_REBOURS then
		local n = math.ceil(reste)
		if self.dernierDecompte ~= n then
			self.dernierDecompte = n
			self.txtDecompte.Text = tostring(n)
			self.txtDecompte.TextTransparency = 0
			self.echelleDecompte.Scale = 1.6
			K.tween(self.echelleDecompte, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
			self:son("tap", 0.5, 0.8)
			self:onde(Vector2.new(CX, CY), K.C.or_, 420)
		end
		self.txtDecompte.TextTransparency = 1 - math.clamp((reste % 1) * 1.4, 0, 1)
	elseif reste <= 0 and self.dernierDecompte ~= 0 and self.dernierDecompte ~= nil then
		self.dernierDecompte = 0
		self.txtDecompte.Text = "PULSE !"
		self.txtDecompte.TextTransparency = 0
		self.echelleDecompte.Scale = 0.6
		K.tween(self.echelleDecompte, 0.3, { Scale = 0.72 }, Enum.EasingStyle.Back)
		self:son("tap", 0.55, 1.6)
		self:son("souffle", 0.3, 1.2)
		self:onde(Vector2.new(CX, CY), K.C.orClair, 700)
		self:eclats(Vector2.new(CX, CY), K.C.orClair, 24, 260)
		task.delay(0.35, function() K.tween(self.txtDecompte, 0.25, { TextTransparency = 1 }) end)
	end
	-- aide des commandes : visible pendant le compte a rebours, puis effacee
	if not self.local_ and not self.aideCachee and now > info.t0 + 3 then
		self.aideCachee = true
		K.tween(self.txtAide, 0.6, { TextTransparency = 1 })
	end
	-- jugement qui s'efface
	if self.jugeJusqua and os.clock() > self.jugeJusqua then
		self.jugeJusqua = nil
		K.tween(self.txtJuge, 0.25, { TextTransparency = 1 })
		K.tween(self.txtEcart, 0.25, { TextTransparency = 1 })
	end
	-- contours alignes sur le texte
	self.contourJuge.Transparency = self.txtJuge.TextTransparency
	self.contourDecompte.Transparency = self.txtDecompte.TextTransparency
	-- secousse
	if self.secousse and os.clock() < self.secousse then
		self.scene.Position = v2(math.random(-8, 8), math.random(-6, 6))
	elseif self.secousse then self.secousse = nil; self.scene.Position = v2(0, 0) end
	-- impulsions
	local L = RS - RH
	local garder = {}
	for _, n in ipairs(self.notes) do
		local fin = n.fin or n.t
		local termine = (n.predit and n.k ~= "m") or n.queueOk or (now > fin + 0.6) or (n.k == "n" and n.fini)
		if n.k == "m" and n.casse and now > n.t + 0.4 then termine = true end
		if n.predit == "noire" then termine = true end
		if termine then
			if n.obj then self:rendre(n) end
		else
			garder[#garder + 1] = n
			local x = (n.t - now) / ap
			if x <= 1.08 then
				if not n.obj then n.obj = self:objetImpulsion(n); self.visibles[n] = true end
				local o = n.obj
				local d = DIRS[n.f]
				local dist = RH + x * L
				if n.tenu then dist = RH end
				local fondu = 0
				if not n.tenu and x < 0 then dist = RH + x * L * 0.6; fondu = math.clamp(-x * 4, 0, 1) end
				local p = Vector2.new(CX, CY) + d * dist
				o.f.Position = v2(p.X, p.Y)
				local apparition = math.clamp((1.08 - x) * 6, 0, 1)
				o.orbe.BackgroundTransparency = math.max(1 - apparition, fondu)
				o.tro.Transparency = math.max(1 - apparition, fondu)
				if n.manque then o.orbe.BackgroundTransparency = 0.6; o.tro.Color = Color3.fromRGB(120, 110, 115) end
				if n.k == "m" then
					local xf = (n.fin - now) / ap
					local dq = math.max(RH, RH + math.min(xf, 1.08) * L)
					local dh = n.tenu and RH or dist
					local long = math.max(0, dq - dh)
					local milieu = Vector2.new(CX, CY) + d * ((dq + dh) / 2)
					o.traine.Position = v2(milieu.X - p.X, milieu.Y - p.Y)
					o.traine.Size = (d.X == 0) and v2(26, long + 26) or v2(long + 26, 26)
					if n.casse then o.traine.BackgroundTransparency = 0.75; o.trT.Color = Color3.fromRGB(120, 110, 115)
					elseif n.tenu then o.traine.BackgroundTransparency = 0.05 + 0.1 * math.sin(os.clock() * 30) end
				end
				-- fil d'or des doubles : seulement entre facettes voisines (un fil entre facettes opposees traverserait le cristal)
				if x <= 0.75 and n.partenaire and n.partenaire.obj and (n.f - n.partenaire.f) % 2 ~= 0 and not n.predit and not n.partenaire.predit and n.id < n.partenaire.id then
					local q = n.partenaire.obj.f.Position
					local a, b = p, Vector2.new(q.X.Offset, q.Y.Offset)
					local m = (a + b) / 2
					o.lien.Visible = true
					o.lien.Position = v2(m.X, m.Y)
					o.lien.Size = v2((b - a).Magnitude, 3)
					o.lien.Rotation = math.deg(math.atan2(b.Y - a.Y, b.X - a.X))
					o.lien.BackgroundTransparency = 0.25 + 0.75 * (1 - apparition)
				else o.lien.Visible = false end
			end
		end
	end
	self.notes = garder
	if self.local_ then self:majLocale(now) end
end

function RP:Demarrer(info, envoyer)
	self.info = info
	self.envoyer = envoyer
	self.actif = true
	self.badge.Text = (C.DIFFICULTES[info.diff] and C.DIFFICULTES[info.diff].nom or "") .. "   ·   " .. info.bpm .. " BPM"
	self:majHud()
	self.connexion = RunService.RenderStepped:Connect(function(dt) self:maj(dt) end)
end

function RP:Arreter()
	self.actif = false
	for f = 1, 4 do self.tenus[f] = false end
	if self.connexion then self.connexion:Disconnect(); self.connexion = nil end
end

function RP:Detruire()
	self:Arreter()
	self.scene:Destroy()
end

-- =================== MODE LOCAL (tutoriel) ===================
function RP:jugeLocal(n, j, ecart)
	self.c[j] += 0
	self.combo += 1
	self.comboMax = math.max(self.comboMax, self.combo)
	self.score += C.POINTS[j] * C.MultPourCombo(self.combo)
	self.tutoReussites = (self.tutoReussites or 0) + 1
	self.c[j] += 1
	self:majHud()
	n.jugeLocal = true
end
function RP:jugeLocalNoire(n)
	n.jugeLocal = true
	self.combo = 0; self.dernierPalier = 0
	self.tutoNoires = (self.tutoNoires or 0) + 1
	self:majHud()
end
function RP:queueLocale(n)
	if n.queueOk then return end
	n.tenu = false
	self.combo += 1
	self.tutoQueues = (self.tutoQueues or 0) + 1
	self:SurJuge({ id = n.id, j = "queue", combo = self.combo, score = self.score + C.POINTS.queue * C.MultPourCombo(self.combo), prec = self.prec })
end
function RP:majLocale(now)
	for _, n in ipairs(self.notesLocales or {}) do
		if not n.jugeLocal and not n.fini then
			if n.k == "n" then
				if now > n.t + 0.2 then n.fini = true; self:SurJuge({ id = n.id, j = "evitee" }) ; self.tutoEvitees = (self.tutoEvitees or 0) + 1 end
			elseif now > n.t + self.info.fen[3] + 0.05 and not n.predit then
				n.fini = true
				self.combo = 0
				self:SurJuge({ id = n.id, j = "rate", combo = 0, score = self.score, prec = self.prec })
				self.tutoRates = (self.tutoRates or 0) + 1
			end
		elseif n.k == "m" and n.tenu and not n.queueOk and now > n.fin + 0.05 then
			self:queueLocale(n)
		end
	end
end

-- lance une petite sequence locale ; renvoie quand toutes les impulsions sont passees
function RP:SequenceLocale(liste, approche)
	local t0 = maintenant() + 0.6
	self.local_ = true
	self.info = { t0 = t0 - 0.6, bpm = 80, approche = approche or 2.0, fen = { 0.07, 0.12, 0.18 }, finPrevue = t0 + 60, diff = 1 }
	self.tutoReussites, self.tutoRates, self.tutoNoires, self.tutoEvitees, self.tutoQueues = 0, 0, 0, 0, 0
	self.notesLocales = {}
	local id = (self.dernierIdLocal or 100000)
	local notes = {}
	for _, e in ipairs(liste) do
		id += 1
		local n = { id = id, t = t0 + e.t, f = e.f, k = e.k or "s", g = e.g }
		if e.k == "m" then n.fin = n.t + e.d end
		notes[#notes + 1] = n
		self.notesLocales[#self.notesLocales + 1] = n
	end
	self.dernierIdLocal = id
	self:AjouterNotes(notes)
	local fin = t0
	for _, n in ipairs(notes) do fin = math.max(fin, (n.fin or n.t) + 0.5) end
	return fin
end

return RP
