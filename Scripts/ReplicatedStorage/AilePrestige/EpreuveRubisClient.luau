-- EpreuveRubisClient : interface de l'epreuve finale du Salon Rubis (le Coeur de Rubis).
-- Enveloppe les VRAIS moteurs d'affichage des trois jeux (Ruby Pulse, Ruby Prism, Crimson Code) : chaque phase
-- cree le moteur du jeu concerne, et cette interface ajoute par-dessus les vies, le chronometre general,
-- l'indicateur des phases, les transitions cinematiques et les ecrans de victoire et de defaite.
-- Affichage seulement : le serveur decide de tout (vies, temps, reussite, recompenses).
-- 15/12/2026 (D-67, K-38) : abandon possible pendant l'introduction et les transitions, avec confirmation.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CAS = game:GetService("ContextActionService") -- K-38 (D-67)
local GuiService = game:GetService("GuiService") -- K-38 (D-67)
local AP = script.Parent
local K = require(AP:WaitForChild("InterfaceLuxe"))
local C = require(AP:WaitForChild("EpreuveRubisConfig"))
local CLIENTS = {
	require(AP:WaitForChild("RubyPulseClient")),
	require(AP:WaitForChild("RubyPrismClient")),
	require(AP:WaitForChild("CrimsonCodeClient")),
}

local ER = {}
ER.__index = ER
ER.TUTORIEL_PROPRE = true

local SONS = {
	souffle = "rbxassetid://9120718279",
	cristal = "rbxassetid://9116223893",
	verre = "rbxassetid://9114618924",
	victoire = "rbxassetid://9114302017",
	fanfare = "rbxassetid://9114619050",
	erreur = "rbxassetid://9119592127",
	tic = "rbxasset://sounds/clickfast.wav",
	vent = "rbxasset://sounds/swoosh.wav",
}
ER.SONS = SONS

local ROUGE = Color3.fromRGB(220, 16, 56)
local ROUGE_CLAIR = Color3.fromRGB(255, 84, 122)
local OR = Color3.fromRGB(230, 186, 104)
local OR_CLAIR = Color3.fromRGB(255, 230, 170)
local ARGENT = Color3.fromRGB(225, 228, 236)

local function v2(x, y) return UDim2.fromOffset(x, y) end
local function maintenant() return workspace:GetServerTimeNow() end
local function z(o, n) o.ZIndex = n; for _, d in ipairs(o:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = n + 1 end end return o end

-- ================= BLASON (rubis, ailes d'or et d'argent) =================
local function blason(parent, centre, echelle, zi)
	local b = K.cadre(parent, { Name = "Blason", BackgroundTransparency = 1, Size = v2(10, 10), Position = centre, AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = zi })
	local ech = K.new("UIScale", { Scale = echelle }, b)
	local function plume(x, y, l, w, rot, col, col2, zz)
		local p = K.cadre(b, { AnchorPoint = Vector2.new(0.5, 1), Position = v2(5 + x, 5 + y), Size = v2(w, l), Rotation = rot, BackgroundColor3 = col, ZIndex = zz })
		K.coins(p, UDim.new(0.5, 0))
		K.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(col, col2) }, p)
		return p
	end
	for s = -1, 1, 2 do
		for i = 0, 4 do
			local a = s * (28 + i * 15)
			plume(s * (70 + i * 10), 30 - i * 6, 150 - i * 14, 30, a, ARGENT, Color3.fromRGB(130, 134, 150), zi)
			plume(s * (60 + i * 9), 20 - i * 6, 170 - i * 16, 26, a - s * 6, OR_CLAIR, Color3.fromRGB(176, 120, 40), zi + 1)
		end
	end
	local pointe = K.cadre(b, { AnchorPoint = Vector2.new(0.5, 0.5), Position = v2(5, 140), Size = v2(70, 70), Rotation = 45, BackgroundColor3 = OR, ZIndex = zi + 2 })
	K.new("UIGradient", { Rotation = 45, Color = ColorSequence.new(OR_CLAIR, Color3.fromRGB(150, 100, 30)) }, pointe)
	local cour = K.cadre(b, { AnchorPoint = Vector2.new(0.5, 0.5), Position = v2(5, -128), Size = v2(46, 46), Rotation = 45, BackgroundColor3 = OR, ZIndex = zi + 2 })
	K.new("UIGradient", { Rotation = 45, Color = ColorSequence.new(OR_CLAIR, Color3.fromRGB(150, 100, 30)) }, cour)
	local cadre = K.cadre(b, { AnchorPoint = Vector2.new(0.5, 0.5), Position = v2(5, 5), Size = v2(200, 250), BackgroundColor3 = OR, ZIndex = zi + 3 })
	K.coins(cadre, UDim.new(0.5, 0))
	K.new("UIGradient", { Rotation = 60, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, OR_CLAIR), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(176, 120, 40)), ColorSequenceKeypoint.new(1, OR_CLAIR) }) }, cadre)
	local rubis = K.cadre(b, { AnchorPoint = Vector2.new(0.5, 0.5), Position = v2(5, 5), Size = v2(168, 216), BackgroundColor3 = ROUGE, ZIndex = zi + 4 })
	K.coins(rubis, UDim.new(0.5, 0))
	K.new("UIGradient", { Rotation = 115, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 120, 140)), ColorSequenceKeypoint.new(0.45, Color3.fromRGB(190, 10, 44)), ColorSequenceKeypoint.new(1, Color3.fromRGB(60, 2, 14)) }) }, rubis)
	local reflet = K.cadre(b, { AnchorPoint = Vector2.new(0.5, 0.5), Position = v2(-28, -50), Size = v2(46, 80), Rotation = 25, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.72, ZIndex = zi + 5 })
	K.coins(reflet, UDim.new(0.5, 0))
	local coeur = K.cadre(b, { AnchorPoint = Vector2.new(0.5, 0.5), Position = v2(5, 8), Size = v2(64, 64), Rotation = 45, BackgroundTransparency = 1, ZIndex = zi + 5 })
	K.trait(coeur, OR_CLAIR, 3, 0.15)
	return b, ech, rubis
end

-- ================= CONSTRUCTION =================
function ER.new(racine, appareil)
	local self = setmetatable({}, ER)
	self.racine = racine
	self.appareil = appareil or "clavier"
	self.vies, self.chrono, self.phase, self.etape = C.VIES, 0, 0, "intro"
	self.particules = {}
	self:construire()
	self.connexion = RunService.RenderStepped:Connect(function(dt) self:boucle(dt) end)
	return self
end

function ER:construire()
	local sc = K.cadre(self.racine, { Name = "EpreuveRubis", BackgroundTransparency = 1, Size = v2(1920, 1080), ZIndex = 50 })
	self.scene = sc
	local bande = K.cadre(sc, { Name = "Bande", Position = v2(0, 958), Size = v2(1920, 122), BackgroundColor3 = Color3.fromRGB(10, 2, 6), ZIndex = 52 })
	local gb = K.degrade(bande, Color3.fromRGB(10, 2, 6), Color3.fromRGB(10, 2, 6), 90)
	gb.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.35, 0.25), NumberSequenceKeypoint.new(1, 0.05) })
	K.cadre(bande, { Position = v2(240, 30), Size = v2(1440, 2), BackgroundColor3 = OR, BackgroundTransparency = 0.4, ZIndex = 53 })
	self.bande = bande
	K.texte(bande, "VIES", 20, { Position = v2(90, 34), Size = v2(200, 24), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = OR, ZIndex = 54 })
	self.gemmes = {}
	for i = 1, C.VIES do
		local g = K.losange(bande, 38, v2(112 + (i - 1) * 58, 90), ROUGE)
		g.ZIndex = 55
		local t = K.trait(g, OR_CLAIR, 2.5, 0)
		local ech = K.new("UIScale", { Scale = 1 }, g)
		self.gemmes[i] = { o = g, trait = t, ech = ech }
	end
	K.texte(bande, "ÉPREUVE DU CŒUR DE RUBIS", 18, { Position = v2(960, 44), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(700, 24), TextColor3 = K.C.rose, FontFace = K.POLICE_FINE, ZIndex = 54 })
	local fondBarre = K.cadre(bande, { Position = v2(660, 78), AnchorPoint = Vector2.new(0, 0.5), Size = v2(600, 6), BackgroundColor3 = Color3.fromRGB(50, 10, 22), ZIndex = 54 })
	self.barre = K.cadre(fondBarre, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = OR, ZIndex = 55 })
	self.medailles = {}
	for k = 1, 3 do
		local x = 660 + (k - 1) * 300
		local m = K.losange(bande, 32, v2(x, 78), Color3.fromRGB(40, 8, 18))
		m.ZIndex = 56
		local t = K.trait(m, OR, 2, 0.3)
		local num = K.texte(bande, tostring(k), 16, { Position = v2(x, 78), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(40, 24), TextColor3 = OR_CLAIR, ZIndex = 57, FontFace = K.POLICE_CHIFFRES })
		local nom = K.texte(bande, C.PHASES[k].nom, 14, { Position = v2(x, 113), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(240, 18), TextColor3 = K.C.gris, ZIndex = 57 })
		self.medailles[k] = { o = m, trait = t, num = num, nom = nom, ech = K.new("UIScale", { Scale = 1 }, m) }
	end
	K.texte(bande, "CHRONOMÈTRE", 20, { Position = v2(1830, 44), AnchorPoint = Vector2.new(1, 0.5), Size = v2(300, 24), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = OR, ZIndex = 54 })
	self.txtChrono = K.texte(bande, "0:00,0", 40, { Position = v2(1830, 88), AnchorPoint = Vector2.new(1, 0.5), Size = v2(300, 46), TextXAlignment = Enum.TextXAlignment.Right, FontFace = K.POLICE_CHIFFRES, TextColor3 = Color3.new(1, 1, 1), ZIndex = 55 })
	self.alerte = K.texte(sc, "", 40, { Position = v2(960, 300), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(1400, 50), TextColor3 = ROUGE_CLAIR, TextTransparency = 1, ZIndex = 66 })
	self.contourAlerte = K.contour(self.alerte, Color3.fromRGB(40, 0, 10), 3, 1)
	self.sousAlerte = K.texte(sc, "", 24, { Position = v2(960, 346), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(1400, 30), TextColor3 = K.C.blanc, TextTransparency = 1, ZIndex = 66, FontFace = K.POLICE_FINE })
	self.flashRouge = K.cadre(sc, { Size = v2(1920, 1080), BackgroundColor3 = Color3.fromRGB(120, 0, 20), BackgroundTransparency = 1, ZIndex = 64 })
	local cine = K.new("CanvasGroup", { Name = "Cinematique", Size = v2(1920, 1080), BackgroundTransparency = 1, GroupTransparency = 0, ZIndex = 80 }, sc)
	self.cine = cine
	local fond = K.cadre(cine, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(6, 1, 3), ZIndex = 80 })
	self.fondCine = fond
	for i, t in ipairs({ { 1300, 0.86 }, { 900, 0.8 }, { 560, 0.72 } }) do
		local h = K.cadre(cine, { AnchorPoint = Vector2.new(0.5, 0.5), Position = v2(960, 470), Size = v2(t[1], t[1]), BackgroundColor3 = Color3.fromRGB(170, 10, 40), BackgroundTransparency = t[2], ZIndex = 81 })
		K.coins(h, UDim.new(0.5, 0))
	end
	local rayons = K.cadre(cine, { BackgroundTransparency = 1, Size = v2(10, 10), Position = v2(960, 470), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 81 })
	for i = 0, 17 do
		local r = K.cadre(rayons, { Size = v2((i % 2 == 0) and 6 or 3, 1700), AnchorPoint = Vector2.new(0.5, 0.5), Position = v2(5, 5), Rotation = i * 10, BackgroundColor3 = OR, BackgroundTransparency = (i % 2 == 0) and 0.88 or 0.93, ZIndex = 81 })
		K.degrade(r, OR, OR, 90).Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 0.3), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(0.6, 0.3), NumberSequenceKeypoint.new(1, 1) })
	end
	self.rayons = rayons
	self.contenu = K.cadre(cine, { Name = "Contenu", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 82 })
	self.calqueParticules = K.cadre(cine, { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 95 })
	self:majVies(true)
	self:majPhases()
end

-- ================= ELEMENTS =================
function ER:majVies(silence)
	for i, g in ipairs(self.gemmes) do
		local vivante = i <= self.vies
		g.o.BackgroundColor3 = vivante and ROUGE or Color3.fromRGB(34, 8, 14)
		g.trait.Transparency = vivante and 0 or 0.65
	end
end

function ER:majPhases()
	for k, m in ipairs(self.medailles) do
		local fait = k < self.phase or (k == self.phase and self.etape ~= "jeu" and self.phaseReussie == k)
		local actif = k == self.phase and self.etape == "jeu"
		m.o.BackgroundColor3 = fait and OR or (actif and ROUGE or Color3.fromRGB(40, 8, 18))
		m.trait.Transparency = (fait or actif) and 0 or 0.4
		m.num.Text = fait and "✓" or tostring(k)
		m.num.TextColor3 = fait and Color3.fromRGB(60, 10, 20) or OR_CLAIR
		m.nom.TextColor3 = actif and OR_CLAIR or (fait and OR or K.C.gris)
	end
end

function ER:alerter(titre, sous, couleur)
	self.alerte.Text = titre
	self.alerte.TextColor3 = couleur or ROUGE_CLAIR
	self.sousAlerte.Text = sous or ""
	self.alerte.TextTransparency = 0; self.contourAlerte.Transparency = 0; self.sousAlerte.TextTransparency = 0
	local id = os.clock()
	self.idAlerte = id
	task.delay(2.2, function()
		if self.idAlerte == id and self.alerte.Parent then
			K.tween(self.alerte, 0.4, { TextTransparency = 1 }); K.tween(self.contourAlerte, 0.4, { Transparency = 1 }); K.tween(self.sousAlerte, 0.4, { TextTransparency = 1 })
		end
	end)
end

function ER:emettre(n, x, y, force)
	for _ = 1, n do
		local col = (math.random() < 0.5) and ROUGE_CLAIR or OR_CLAIR
		local t = math.random(6, 16)
		local px = x or math.random(0, 1920)
		local py = y or 1100
		local p = K.cadre(self.calqueParticules, { AnchorPoint = Vector2.new(0.5, 0.5), Position = v2(px, py), Size = v2(t, t), Rotation = 45, BackgroundColor3 = col, BackgroundTransparency = 0.1, ZIndex = 96 })
		local a = math.random() * math.pi * 2
		local v = force and math.random(200, 620) or math.random(40, 120)
		table.insert(self.particules, { o = p, x = px, y = py, vx = force and math.cos(a) * v or math.random(-30, 30), vy = force and math.sin(a) * v or -v, vie = math.random(18, 34) / 10, age = 0 })
	end
end

function ER:viderContenu()
	for _, ch in ipairs(self.contenu:GetChildren()) do ch:Destroy() end
end

function ER:montrerCine(duree)
	self.cine.Visible = true
	K.tween(self.cine, duree or 0.5, { GroupTransparency = 0 })
	K.son(SONS.vent, 0.35, 0.7)
end
function ER:cacherCine(duree)
	K.tween(self.cine, duree or 0.6, { GroupTransparency = 1 })
	local id = os.clock()
	self.idCine = id
	task.delay((duree or 0.6) + 0.05, function() if self.idCine == id and self.cine.Parent and self.cine.GroupTransparency > 0.99 then self.cine.Visible = false end end)
end

local function texte(parent, t, taille, y, col, props)
	local p = { Position = v2(960, y), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(1600, taille + 12), TextColor3 = col or Color3.new(1, 1, 1), ZIndex = 85 }
	for k, v in pairs(props or {}) do p[k] = v end
	return K.texte(parent, t, taille, p)
end

local function apparaitre(o, delai)
	local ech = K.new("UIScale", { Scale = 0.6 }, o)
	if o:IsA("TextLabel") then o.TextTransparency = 1 end
	task.delay(delai or 0, function()
		if not o.Parent then return end
		K.tween(ech, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
		if o:IsA("TextLabel") then K.tween(o, 0.4, { TextTransparency = 0 }) end
	end)
end

function ER:cartePhase(parent, k, x, y, etat, delai)
	local P = C.PHASES[k]
	local c = K.panneau(parent, v2(x - 270, y), v2(540, 250), { ZIndex = 86 })
	z(c, 86)
	K.texte(c, "PHASE " .. k, 18, { Position = v2(30, 20), Size = v2(300, 24), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = K.C.rose, ZIndex = 88, FontFace = K.POLICE_FINE })
	local n = K.texte(c, P.nom, 34, { Position = v2(30, 44), Size = v2(480, 40), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 88 })
	K.or_(n)
	-- en haut a droite : le talent de la phase, ou son etat (ecrans de bilan), jamais par-dessus le nom du jeu
	if not etat then K.texte(c, P.talent, 18, { Position = v2(510, 24), AnchorPoint = Vector2.new(1, 0), Size = v2(200, 22), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = OR, ZIndex = 88 }) end
	K.texte(c, P.regle, 18, { Position = v2(30, 96), Size = v2(480, 66), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, ZIndex = 88, FontFace = K.POLICE_FINE })
	K.texte(c, "♦  " .. P.vie, 16, { Position = v2(30, 170), Size = v2(480, 66), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, ZIndex = 88, TextColor3 = ROUGE_CLAIR, FontFace = K.POLICE_FINE })
	if etat then
		K.texte(c, etat, 20, { Position = v2(510, 20), AnchorPoint = Vector2.new(1, 0), Size = v2(240, 26), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = (etat == "MAÎTRISÉE") and OR_CLAIR or ROUGE_CLAIR, ZIndex = 88 })
	end
	c.Position = v2(x - 270, y + 40)
	local cible = v2(x - 270, y)
	task.delay(delai or 0, function() if c.Parent then K.tween(c, 0.5, { Position = cible }, Enum.EasingStyle.Quint) end end)
	return c
end

function ER:compteARebours(tCible, y)
	local t = texte(self.contenu, "", 90, y or 900, OR_CLAIR, { FontFace = K.POLICE_CHIFFRES })
	K.or_(t)
	task.spawn(function()
		local dernier
		while t.Parent and not self.detruit do
			local reste = tCible - maintenant()
			if reste <= 0 then break end
			local n = math.ceil(reste)
			if n <= 3 and n ~= dernier then
				dernier = n
				t.Text = tostring(n)
				local e = K.new("UIScale", { Scale = 1.6 }, t)
				K.tween(e, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
				task.delay(0.4, function() if e.Parent then e:Destroy() end end)
				K.son(SONS.tic, 0.5, 1 + (3 - n) * 0.15)
			end
			task.wait(0.05)
		end
		if t.Parent then t.Text = "" end
	end)
end

-- ================= ECRANS =================
function ER:ecranIntro(info)
	self:viderContenu()
	self.cine.Visible = true
	self.cine.GroupTransparency = 1
	self:montrerCine(0.6)
	local _, ech = blason(self.contenu, v2(960, 300), 0.1, 83)
	K.tween(ech, 0.9, { Scale = 0.62 }, Enum.EasingStyle.Back)
	local t1 = texte(self.contenu, "LE CŒUR DE RUBIS", 84, 520, Color3.new(1, 1, 1))
	K.or_(t1, 90); K.contour(t1, Color3.fromRGB(70, 6, 24), 3)
	apparaitre(t1, 0.7)
	local t2 = texte(self.contenu, "ÉPREUVE FINALE   ·   3 PHASES   ·   3 VIES PARTAGÉES   ·   UN CHRONOMÈTRE", 24, 580, K.C.rose, { FontFace = K.POLICE_FINE })
	apparaitre(t2, 1.1)
	for k = 1, 3 do self:cartePhase(self.contenu, k, 960 + (k - 2) * 580, 630, nil, 2 + 0.35 * k) end
	task.delay(0.2, function() K.son(SONS.souffle, 0.5, 0.8) end)
	task.delay(0.9, function() if not self.detruit then K.son(SONS.cristal, 0.5, 0.7); self:emettre(30, 960, 330, true) end end)
	self:compteARebours(info.tSuite, 910)
end

function ER:ecranTransition(d)
	self:viderContenu()
	self.cine.Visible = true
	self.cine.GroupTransparency = 1
	self:montrerCine(0.5)
	local P = C.PHASES[d.phase]
	local _, ech = blason(self.contenu, v2(960, 210), 0.1, 83)
	K.tween(ech, 0.7, { Scale = 0.4 }, Enum.EasingStyle.Back)
	local t1 = texte(self.contenu, "PHASE " .. d.phase .. "  ·  " .. P.nom .. "  MAÎTRISÉE", 54, 380, Color3.new(1, 1, 1))
	K.or_(t1, 90); K.contour(t1, Color3.fromRGB(70, 6, 24), 2)
	apparaitre(t1, 0.3)
	local st = d.stats or {}
	local detail
	if d.phase == 1 then
		local f = st.fautesPulse or 0
		detail = f .. " faute" .. (f > 1 and "s" or "") .. " de rythme   ·   précision " .. (string.format("%.1f", st.precisionPulse or 0):gsub("%.", ",")) .. " %"
	else
		local e = st.enigmes or 0
		detail = e .. " énigme" .. (e > 1 and "s" or "") .. " résolue" .. (e > 1 and "s" or "")
	end
	local t2 = texte(self.contenu, detail .. "   ·   chronomètre " .. C.Temps(d.chrono or 0) .. "   ·   " .. (d.vies or 0) .. " vie" .. ((d.vies or 0) > 1 and "s" or ""), 24, 438, K.C.rose, { FontFace = K.POLICE_FINE })
	apparaitre(t2, 0.6)
	local t3 = texte(self.contenu, "PROCHAINE ÉPREUVE", 22, 530, OR)
	apparaitre(t3, 1.3)
	self:cartePhase(self.contenu, d.suivante, 960, 570, nil, 1.5)
	self:compteARebours(d.tSuite, 900)
	K.son(SONS.victoire, 0.4, 1.05)
	self:emettre(36, 960, 220, true)
end

function ER:ecranVictoire(d)
	self:viderContenu()
	self.cine.Visible = true
	self.cine.GroupTransparency = 1
	self:montrerCine(0.8)
	local premiere = Players.LocalPlayer:GetAttribute("RubisMaitre") ~= true
	local _, ech, rubis = blason(self.contenu, v2(960, 330), 0.1, 83)
	K.tween(ech, 1.2, { Scale = 1 }, Enum.EasingStyle.Back)
	self.rubisVictoire = rubis
	local bandeau = K.cadre(self.contenu, { AnchorPoint = Vector2.new(0.5, 0.5), Position = v2(960, 640), Size = v2(760, 92), BackgroundColor3 = Color3.fromRGB(8, 2, 4), BackgroundTransparency = 0.1, ZIndex = 84 })
	K.trait(bandeau, OR, 2, 0.2)
	local tv = texte(self.contenu, "VICTOIRE", 76, 640, Color3.new(1, 1, 1))
	K.or_(tv, 90); K.contour(tv, Color3.fromRGB(70, 6, 24), 3)
	apparaitre(tv, 1.0)
	local t2 = texte(self.contenu, "LE CŒUR DE RUBIS EST MAÎTRISÉ", 30, 716, K.C.rose)
	apparaitre(t2, 1.5)
	local t3 = texte(self.contenu, "TEMPS  " .. C.Temps(d.temps) .. "      ·      VIES  " .. d.vies .. " / " .. C.VIES, 40, 790, OR_CLAIR, { FontFace = K.POLICE_CHIFFRES })
	apparaitre(t3, 2.0)
	local st = d.stats or {}
	local t4 = texte(self.contenu, "Pulse : " .. (st.fautesPulse or 0) .. " fautes   ·   Prism : " .. (st.enigmes or 0) .. " énigmes   ·   Code : " .. (st.manches or 0) .. " manches", 22, 846, K.C.blanc, { FontFace = K.POLICE_FINE })
	apparaitre(t4, 2.4)
	if premiere then
		local t5 = texte(self.contenu, "Le titre « Maître Rubis » et l'Aura de Rubis t'attendent au sanctuaire", 24, 900, ROUGE_CLAIR)
		apparaitre(t5, 3.0)
	end
	K.son(SONS.fanfare, 0.6, 1)
	task.delay(0.9, function() if not self.detruit then K.son(SONS.victoire, 0.5, 0.9); self:emettre(80, 960, 330, true) end end)
	task.delay(2.2, function() if not self.detruit then self:emettre(60, 960, 330, true) end end)
	self.pluie = os.clock() + 9
end

function ER:ecranDefaite(d)
	self:viderContenu()
	self.cine.Visible = true
	self.cine.GroupTransparency = 1
	self:montrerCine(0.8)
	local t1 = texte(self.contenu, "L'ÉPREUVE S'ACHÈVE", 70, 200, Color3.fromRGB(255, 120, 140))
	K.contour(t1, Color3.fromRGB(40, 0, 10), 3)
	apparaitre(t1, 0.3)
	local t2 = texte(self.contenu, "Plus aucune vie   ·   dernière faute : " .. tostring(d.cause or "—"), 26, 268, K.C.rose, { FontFace = K.POLICE_FINE })
	apparaitre(t2, 0.7)
	for k = 1, 3 do
		local etat = (k < d.phase) and "MAÎTRISÉE" or ((k == d.phase) and "ÉCHOUÉE" or "NON ATTEINTE")
		self:cartePhase(self.contenu, k, 960 + (k - 2) * 580, 330, etat, 0.9 + 0.3 * k)
	end
	local lignes = {}
	for i, p in ipairs(d.pertes or {}) do lignes[#lignes + 1] = "Vie " .. i .. " : phase " .. p.phase .. " — " .. p.cause end
	local t3 = texte(self.contenu, table.concat(lignes, "      "), 20, 640, K.C.blanc, { FontFace = K.POLICE_FINE })
	apparaitre(t3, 2.2)
	local st = d.stats or {}
	local t4 = texte(self.contenu, "Chronomètre " .. C.Temps(d.temps or 0) .. "   ·   Pulse " .. (st.fautesPulse or 0) .. " fautes   ·   Prism " .. (st.enigmes or 0) .. " énigmes   ·   Code " .. (st.manches or 0) .. " manches", 24, 700, OR_CLAIR, { FontFace = K.POLICE_FINE })
	apparaitre(t4, 2.5)
	local t5 = texte(self.contenu, "L'épreuve recommence entièrement depuis la phase 1.", 26, 780, Color3.new(1, 1, 1))
	apparaitre(t5, 3)
	K.son(SONS.erreur, 0.5, 0.55)
end

-- ================= ABANDON PENDANT LES CINEMATIQUES (K-38, 15/12/2026, D-67) =================
-- Avant : pendant l'introduction et les transitions entre phases, aucune touche ne permettait de quitter
-- (Retour arriere n'est lie qu'une fois une phase lancee). Desormais, Retour arriere / Select / B ouvrent une
-- confirmation ; « Abandonner » envoie la demande habituelle (surQuitter -> commande serveur "quitter") : le serveur
-- clot la session comme un abandon en cours de phase (aucune phase validee, aucune etoile ni recompense).
-- Affichage et commandes seulement : rien n'est decide ici. Le compte a rebours du serveur continue pendant la question ;
-- si la phase demarre, la question se ferme (Retour arriere quitte alors comme avant, pendant la phase).
local ACTION_CINE = "APEpreuveCine"
-- ouvrir : Retour arriere, Select, B ; fermer : les memes ; confirmer : Entree (clavier) ou le bouton selectionne a la
-- manette (A sur ABANDONNER ; CONTINUER est selectionne par defaut). A n'est jamais un raccourci d'abandon : il ne
-- peut pas valider deux choses a la fois. Une touche qui vient de fermer la question ne la rouvre pas (0,3 s).
local TOUCHES_OUVRIR = { [Enum.KeyCode.Backspace] = true, [Enum.KeyCode.ButtonSelect] = true, [Enum.KeyCode.ButtonB] = true }
local TOUCHES_FERMER = { [Enum.KeyCode.Backspace] = true, [Enum.KeyCode.ButtonSelect] = true, [Enum.KeyCode.ButtonB] = true }

function ER:fermerConfirmationCine()
	local f = self.confirmCine
	self.confirmCine = nil
	if f then self.fermeA = os.clock() end
	if self.cxnConfirm then self.cxnConfirm:Disconnect(); self.cxnConfirm = nil end
	if f and f.Parent then f:Destroy() end
	if GuiService.SelectedObject and not GuiService.SelectedObject:IsDescendantOf(game) then GuiService.SelectedObject = nil end
end

function ER:abandonCine(actif)
	CAS:UnbindAction(ACTION_CINE)
	if not actif then self:fermerConfirmationCine() return end
	if self.detruit or self.abandonDemande then return end
	CAS:BindActionAtPriority(ACTION_CINE, function(_, st, io)
		if st ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Sink end
		if self.detruit or not (self.etape == "intro" or self.etape == "transition") then return Enum.ContextActionResult.Pass end
		local k = io.KeyCode
		if self.confirmCine then
			if TOUCHES_FERMER[k] then self:fermerConfirmationCine()
			elseif k == Enum.KeyCode.Return or k == Enum.KeyCode.KeypadEnter then self:confirmerAbandonCine() end
		elseif TOUCHES_OUVRIR[k] then
			if os.clock() - (self.fermeA or 0) > 0.3 then self:ouvrirConfirmationCine() end
		else
			return Enum.ContextActionResult.Pass -- Entree / B sans question ouverte : comportement d'avant
		end
		return Enum.ContextActionResult.Sink
	end, false, 3002, Enum.KeyCode.Backspace, Enum.KeyCode.ButtonSelect, Enum.KeyCode.ButtonB, Enum.KeyCode.Return, Enum.KeyCode.KeypadEnter)
end

function ER:confirmerAbandonCine()
	if self.abandonDemande or self.detruit then return end
	self.abandonDemande = true
	self:fermerConfirmationCine()
	CAS:UnbindAction(ACTION_CINE)
	if self.surQuitter then self.surQuitter() end
end

function ER:ouvrirConfirmationCine()
	if self.confirmCine or self.detruit or self.abandonDemande then return end
	local voile = K.cadre(self.scene, { Name = "ConfirmationAbandon", Size = v2(1920, 1080), BackgroundColor3 = Color3.fromRGB(4, 0, 2), BackgroundTransparency = 0.35, ZIndex = 120, Active = true })
	self.confirmCine = voile
	local p = K.panneau(voile, v2(560, 330), v2(800, 400), { ZIndex = 121 })
	local t1 = K.texte(p, "ABANDONNER L'ÉPREUVE ?", 40, { Position = v2(400, 66), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(720, 48), TextColor3 = Color3.new(1, 1, 1), ZIndex = 123 })
	K.or_(t1, 90)
	K.texte(p, "L'épreuve s'arrête et n'est pas validée : aucun record, aucune étoile ni récompense.\nTu pourras la recommencer depuis la phase 1.", 22,
		{ Position = v2(400, 150), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(700, 80), TextWrapped = true, ZIndex = 123, FontFace = K.POLICE_FINE })
	K.texte(p, "Le compte à rebours continue pendant cette question.", 18,
		{ Position = v2(400, 214), AnchorPoint = Vector2.new(0.5, 0.5), Size = v2(700, 24), TextColor3 = K.C.rose, ZIndex = 123, FontFace = K.POLICE_FINE })
	local manette = self.appareil == "manette"
	local bOui, lOui = K.bouton(p, manette and "ABANDONNER" or "ABANDONNER  ·  Entrée", v2(60, 280), v2(330, 72), "sombre")
	local bNon, lNon = K.bouton(p, manette and "CONTINUER  ·  B" or "CONTINUER  ·  Retour", v2(410, 280), v2(330, 72), "or")
	self.ouvertA = os.clock()
	lOui.TextSize, lNon.TextSize = 22, 22
	for _, o in ipairs({ p, bOui, bNon }) do z(o, o == p and 121 or 124) end
	bOui.MouseButton1Click:Connect(function() self:confirmerAbandonCine() end)
	bNon.MouseButton1Click:Connect(function() self:fermerConfirmationCine() end)
	if manette or GuiService.SelectedObject then GuiService.SelectedObject = bNon end
	-- B avec un bouton selectionne : la navigation de l'interface le recoit avant les actions ; on l'ecoute donc aussi ici
	self.cxnConfirm = game:GetService("UserInputService").InputBegan:Connect(function(io)
		if io.KeyCode == Enum.KeyCode.ButtonB and self.confirmCine == voile and os.clock() - (self.ouvertA or 0) > 0.3 then self:fermerConfirmationCine() end
	end)
	K.son(nil, 0.25, 1.1)
end

-- ================= PHASES =================
function ER:detruireSous()
	if self.sous then
		local s = self.sous
		self.sous = nil
		pcall(function() s:Detruire() end)
	end
	if self.activerPulse then self.activerPulse(false) end
end

function ER:lancerSous(k, info)
	self:detruireSous()
	local eng = CLIENTS[k].new(self.racine, self.appareil)
	eng.surQuitter = self.surQuitter
	self.sous = eng
	eng:Demarrer(info, self.envoyer)
	-- l'aide du jeu remonte au-dessus du bandeau de l'epreuve (vies, phases, chronometre)
	if eng.txtAide then eng.txtAide.Position = v2(960, 934) end
	self:badge()
	if k == 1 and self.activerPulse then self.activerPulse(true) end
end

function ER:badge()
	local eng = self.sous
	if not (eng and eng.badge and C.PHASES[self.phase]) then return end
	local suite = C.PHASES[self.phase].nom
	if self.phase == 2 then suite = "ÉNIGME " .. math.min(C.PRISM.enigmes, (self.prismOk or 0) + 1) .. " / " .. C.PRISM.enigmes end
	eng.badge.Text = "ÉPREUVE FINALE   ·   PHASE " .. self.phase .. " / 3   ·   " .. suite
end

function ER:evt(d)
	if d.evt == "phase" then
		self:abandonCine(false) -- K-38 : la phase commence, la question eventuelle se ferme
		self.phase, self.etape = d.phase, "jeu"
		self.vies = d.vies or self.vies
		self.chronoBase, self.tPhase = d.chrono or 0, d.tPhase
		self.prismVus, self.codeNum, self.codeTotal = {}, 0, 1
		if d.phase == 2 then self.prismOk = 0 end
		if d.phase == 1 then self.pulseInfo = d.info end
		self:lancerSous(d.phase, d.info)
		self:majVies(); self:majPhases()
		self:cacherCine(0.7)
		K.son(SONS.cristal, 0.4, 0.9 + 0.1 * d.phase)
	elseif d.evt == "vie" then
		self.vies = d.vies
		local g = self.gemmes[d.vies + 1]
		if g then
			g.o.BackgroundColor3 = Color3.new(1, 1, 1)
			g.ech.Scale = 1.6
			K.tween(g.ech, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
			task.delay(0.25, function() if not self.detruit then self:majVies() end end)
		end
		self.flashRouge.BackgroundTransparency = 0.45
		K.tween(self.flashRouge, 0.8, { BackgroundTransparency = 1 })
		K.son(SONS.erreur, 0.6, 0.5)
		if d.vies > 0 then self:alerter("UNE VIE PERDUE", tostring(d.cause or "") .. "   ·   " .. d.vies .. " vie" .. (d.vies > 1 and "s" or "") .. " restante" .. (d.vies > 1 and "s" or "")) end
	elseif d.evt == "relance" then
		self.prismVus = {}
		self:lancerSous(2, d.info)
		self:alerter("NOUVELLE ÉNIGME", "le temps était écoulé : une autre énigme t'attend", OR_CLAIR)
	elseif d.evt == "transition" then
		self.etape = "transition"
		self.phaseReussie = d.phase
		self.chronoBase, self.tPhase = d.chrono, nil
		self.vies = d.vies or self.vies
		self:detruireSous()
		self:majPhases(); self:majVies()
		self:ecranTransition(d)
		self:abandonCine(true) -- K-38
	elseif d.evt == "victoire" then
		self:abandonCine(false) -- K-38
		self.etape = "final"
		self.phaseReussie = 3
		self.phase = 4
		self.chronoBase, self.tPhase = d.temps, nil
		self:detruireSous()
		self:majPhases()
		self:ecranVictoire(d)
	elseif d.evt == "defaite" then
		self:abandonCine(false) -- K-38
		self.etape = "final"
		self.chronoBase, self.tPhase = d.temps, nil
		self.vies = 0
		self:majVies()
		task.delay(1.2, function()
			if self.detruit then return end
			self:detruireSous()
			self:ecranDefaite(d)
		end)
	end
end

-- ================= INTERFACE AVEC L'ECRAN COMMUN =================
-- boutons ajoutes par l'ecran commun (QUITTER, PASSER) : toujours au-dessus des ecrans cinematiques
function ER:boutonsDevant()
	for _, ch in ipairs(self.scene:GetChildren()) do
		if ch ~= self.bande and ch ~= self.cine and ch ~= self.alerte and ch ~= self.sousAlerte and ch ~= self.flashRouge then z(ch, 99) end
	end
end

function ER:Demarrer(info, envoyer)
	self:boutonsDevant()
	self.envoyer = envoyer
	self.vies = info.vies or C.VIES
	self:majVies()
	self:ecranIntro(info)
	self:abandonCine(true) -- K-38 : abandon possible pendant l'introduction (avec confirmation)
end

function ER:SurMessage(d)
	if self.detruit then return end
	if d.type == "epreuve" then self:evt(d) return end
	local eng = self.sous
	if not eng or not eng.SurMessage then return end
	if d.type == "prism" and d.resolu and d.numero and not self.prismVus[d.numero] then self.prismVus[d.numero] = true; self.prismOk = (self.prismOk or 0) + 1 end
	if d.type == "manche" then self.codeNum, self.codeTotal = d.numero or 1, d.total or 1 end
	eng:SurMessage(d)
	if d.type == "manche" or d.type == "enigme" then task.defer(function() self:badge() end) end
end
function ER:AjouterNotes(l) if self.phase == 1 and self.sous and self.sous.AjouterNotes then self.sous:AjouterNotes(l) end end
function ER:SurJuge(d) if self.phase == 1 and self.sous and self.sous.SurJuge then self.sous:SurJuge(d) end end
function ER:SurVide(d) if self.phase == 1 and self.sous and self.sous.SurVide then self.sous:SurVide(d) end end
function ER:Appui(f) if self.phase == 1 and self.sous and self.sous.Appui then self.sous:Appui(f) end end
function ER:Relache(f) if self.phase == 1 and self.sous and self.sous.Relache then self.sous:Relache(f) end end
function ER:Arreter() end

-- appele par le noyau client quand le joueur change d'appareil : transmis au jeu de la phase en cours
function ER:majAppareil(a)
	self.appareil = a
	if self.sous and self.sous.majAppareil then pcall(function() self.sous:majAppareil(a) end) end
end

function ER:chronoActuel()
	local c = self.chronoBase or 0
	if self.tPhase and self.etape == "jeu" then c += math.max(0, maintenant() - self.tPhase) end
	return c
end

function ER:etatEpreuve()
	return { phase = self.phase, etape = self.etape, vies = self.vies, chrono = self:chronoActuel(), sous = self.sous ~= nil, cine = self.cine.Visible and self.cine.GroupTransparency < 0.5 }
end

function ER:boucle(dt)
	if self.detruit then return end
	self.txtChrono.Text = C.Temps(self:chronoActuel())
	local intra = 0
	if self.etape == "jeu" then
		if self.phase == 1 and self.pulseInfo then
			local i = self.pulseInfo
			intra = math.clamp((maintenant() - i.t0) / math.max(1, i.finPrevue - i.t0), 0, 1)
		elseif self.phase == 2 then intra = (self.prismOk or 0) / C.PRISM.enigmes
		elseif self.phase == 3 then intra = math.max(0, (self.codeNum or 1) - 1) / math.max(1, self.codeTotal or 1) end
	end
	-- Ruby Prism dans l'epreuve : la limite affichee est celle de l'enigme en cours (2 min 30), pas une serie
	if self.phase == 2 and self.etape == "jeu" and self.sous and self.sous.txtLimite then
		local eng = self.sous
		eng.finSerie = nil
		if eng.t0 and not eng.celebre then
			local reste = math.max(0, C.PRISM.limiteEnigme - (maintenant() - eng.t0))
			eng.txtLimite.Text = "Énigme " .. math.min(C.PRISM.enigmes, (self.prismOk or 0) + 1) .. " / " .. C.PRISM.enigmes .. "  ·  " .. string.format("%d:%02d", math.floor(reste / 60), math.floor(reste % 60)) .. " restantes"
			eng.txtLimite.TextColor3 = (reste < 30) and K.C.rouge or K.C.rose
		end
	end
	local base = (self.etape == "jeu") and (self.phase - 1) or math.min(3, (self.phaseReussie or 0))
	self.barre.Size = UDim2.fromScale(math.clamp((base + ((self.etape == "jeu") and intra or 0)) / 3, 0, 1), 1)
	for k, m in ipairs(self.medailles) do m.ech.Scale = (k == self.phase and self.etape == "jeu") and (1 + 0.08 * math.sin(os.clock() * 5)) or 1 end
	if self.cine.Visible then
		self.rayons.Rotation = (os.clock() * 6) % 360
		if math.random() < 0.35 then self:emettre(1) end
		if self.pluie and os.clock() < self.pluie and math.random() < 0.6 then self:emettre(2, math.random(200, 1720), -20) end
		if self.rubisVictoire and self.rubisVictoire.Parent then
			self.rubisVictoire.BackgroundTransparency = 0.1 * (0.5 + 0.5 * math.sin(os.clock() * 4))
		end
	end
	local garde = {}
	for _, p in ipairs(self.particules) do
		p.age += dt
		if p.age < p.vie and p.o.Parent then
			p.vy += (p.vy < 0 and 30 or 260) * dt
			p.x += p.vx * dt; p.y += p.vy * dt
			p.vx *= (1 - 0.8 * dt)
			p.o.Position = v2(p.x, p.y)
			p.o.BackgroundTransparency = math.clamp(p.age / p.vie, 0.1, 1)
			garde[#garde + 1] = p
		elseif p.o.Parent then p.o:Destroy() end
	end
	self.particules = garde
end

function ER:Detruire()
	if self.detruit then return end
	self.detruit = true
	CAS:UnbindAction(ACTION_CINE) -- K-38
	if self.cxnConfirm then self.cxnConfirm:Disconnect(); self.cxnConfirm = nil end
	self.confirmCine = nil
	self:detruireSous()
	if self.connexion then self.connexion:Disconnect() end
	if self.scene then self.scene:Destroy() end
	local cam = workspace.CurrentCamera
	if cam.CameraType == Enum.CameraType.Scriptable then cam.CameraType = Enum.CameraType.Custom end
end

-- ================= BRIEFING (bouton TUTORIEL et premiere visite) =================
function ER:LancerTutoriel(ctrl, fin)
	self.bande.Visible = false
	task.defer(function() if not self.detruit then self:boutonsDevant() end end)
	task.spawn(function()
		local pages = {
			function()
				local _, ech = blason(self.contenu, v2(960, 300), 0.1, 83)
				K.tween(ech, 0.8, { Scale = 0.62 }, Enum.EasingStyle.Back)
				local t1 = texte(self.contenu, "LE CŒUR DE RUBIS", 80, 520, Color3.new(1, 1, 1)); K.or_(t1, 90); apparaitre(t1, 0.4)
				local t2 = texte(self.contenu, "L'épreuve des maîtres : tout ce que le salon t'a appris, sans pause et sans filet.", 26, 590, K.C.rose, { FontFace = K.POLICE_FINE }); apparaitre(t2, 0.8)
				local t3 = texte(self.contenu, "Réflexes, logique, puis mémoire : trois phases qui s'enchaînent automatiquement.", 26, 640, K.C.blanc, { FontFace = K.POLICE_FINE }); apparaitre(t3, 1.2)
			end,
			function()
				local t1 = texte(self.contenu, "LES TROIS PHASES", 54, 200, Color3.new(1, 1, 1)); K.or_(t1, 90); apparaitre(t1, 0.1)
				for k = 1, 3 do self:cartePhase(self.contenu, k, 960 + (k - 2) * 580, 330, nil, 0.3 + 0.3 * k) end
			end,
			function()
				local t1 = texte(self.contenu, "VIES, ÉCHEC ET RÉCOMPENSES", 54, 200, Color3.new(1, 1, 1)); K.or_(t1, 90); apparaitre(t1, 0.1)
				local y = 300
				for i, l in ipairs(C.MENU) do
					local a = texte(self.contenu, l[1], 28, y, ROUGE_CLAIR); apparaitre(a, 0.2 + 0.2 * i)
					local b = texte(self.contenu, l[2], 24, y + 36, K.C.blanc, { FontFace = K.POLICE_FINE }); apparaitre(b, 0.3 + 0.2 * i)
					y += 100
				end
			end,
		}
		for i, page in ipairs(pages) do
			if ctrl.passer or self.detruit then break end
			self:viderContenu()
			page()
			texte(self.contenu, "BRIEFING  ·  " .. i .. " / " .. #pages, 20, 1030, K.C.gris, { FontFace = K.POLICE_FINE })
			local t0 = os.clock()
			while os.clock() - t0 < 6.5 and not ctrl.passer and not self.detruit do task.wait(0.1) end
		end
		if not self.detruit then fin(ctrl.passer) end
	end)
end

return ER
