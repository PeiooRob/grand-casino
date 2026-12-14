-- AzureNetworkClient.Interface : interface 2D d'Azure Network (etape 7c, 14/12/2026 ; maquettes 7b validees, D-56).
-- Direction artistique : GRAND CASINO / theme Saphir (verre bleu nuit, filets champagne, azur). Plateau toujours au centre.
-- Deux dispositions, choisies d'apres l'ecran :
--   "barres"   (PC, tablette) : bandeau de compteurs en haut, boutons en bas ;
--   "colonnes" (telephone en paysage, ecran large ou bas) : compteurs a gauche, boutons a droite, la grille garde
--              toute la hauteur (aucune barre ne masque la derniere rangee).
-- Les tailles suivent un facteur f (au moins ~0,8 point physique par unite) : zones tactiles de 44 points au moins.
-- I:Disposer() renvoie les marges a laisser libres pour la camera (fractions de l'ecran).
-- Ce module n'envoie rien au serveur : il appelle rappel(nom, valeur) et le client decide.
-- Etape 7 bis (14/12/2026, maquettes 7 bis validees) : legende des roles (repliable, reglage des aides), etat du reseau en
-- direct (lignes cliquables qui localisent la tour), bilan d'energie, vue energie, pastilles Etat / Legende sur telephone.
-- Les panneaux ne couvrent jamais une tour (verifie a l'ecran) ; seules leurs lignes et boutons captent les appuis.
-- Etape 8 (14/12/2026, D-64) : ligne « Toutes les regles » (touche H) en bas de la legende ; rien d'autre ne change ici
-- (le tutoriel et les regles construisent leurs propres calques, modules Tutoriel et Regles).
local TweenService = game:GetService("TweenService")
local AP = script.Parent.Parent
local K = require(AP:WaitForChild("InterfaceLuxe"))
local Ai = require(script.Parent:WaitForChild("Aides"))

local I = {}
I.__index = I
I.PLANCHE = "rbxassetid://118715633970357" -- planche d'icones originale (Assets/UI/Azure Network/icones)
local ORDRE = { "phare", "materiel", "chrono", "sablier", "phase", "modif", "avarie", "annuler",
	"recommencer", "activer", "quitter", "recentrer", "diagnostic", "inverser", "simple", "double",
	"retirer", "ok", "non", "attention", "info", "zoom", "manque", "passer" }
local ICONES = {}
for k, n in ipairs(ORDRE) do ICONES[n] = k - 1 end
I.ICONES = ICONES

local RGB = Color3.fromRGB
local T = {
	nuit = RGB(7, 13, 32), nuit2 = RGB(12, 22, 52), filet = RGB(200, 166, 108), or_ = RGB(200, 166, 108), orp = RGB(226, 202, 150),
	azur = RGB(86, 182, 255), azurp = RGB(176, 224, 255), texte = RGB(236, 240, 248), doux = RGB(186, 200, 228),
	alerte = RGB(255, 122, 102), ambre = RGB(242, 182, 75), ok = RGB(143, 227, 201), sombreOr = RGB(26, 20, 8),
}
I.T = T
local MONT = "rbxasset://fonts/families/Montserrat.json"
local P_N = Font.new(MONT, Enum.FontWeight.Medium)
local P_G = Font.new(MONT, Enum.FontWeight.SemiBold)
local P_B = Font.new(MONT, Enum.FontWeight.Bold)
local function v2(x, y) return UDim2.fromOffset(x, y) end

-- tailles de base (multipliees par f)
local TAILLES = {
	barres = { pad = 28, capH = 70, val = 28, lab = 14, ico = 24, dockH = 86, btnH = 60, btnTxt = 17, kbd = 12, actH = 64, actTxt = 19,
		fichW = 370, fichTxt = 16, fichTitre = 14, toast = 17, astuce = 16, quit = 15, marque = 18, marqueSub = 14, cartW = 380,
		etatW = 330, etatTxt = 14, legW = 330, legTxt = 13, vueH = 46 },
	colonnes = { pad = 14, statW = 116, statH = 52, val = 21, lab = 13, ico = 20, btnW = 168, btnH = 56, btnTxt = 15, kbd = 11, actH = 64,
		actTxt = 16, fichW = 240, fichTxt = 14, fichTitre = 13, toast = 15, astuce = 13, quit = 14, marque = 13, marqueSub = 12, cartW = 240,
		etatW = 260, etatTxt = 13, legW = 300, legTxt = 13, vueH = 50 },
}

-- ================= briques =================
local function texte(parent, txt, taille, couleur, police, props)
	local t = K.new("TextLabel", { BackgroundTransparency = 1, Text = txt or "", TextSize = math.floor(taille + 0.5), FontFace = police or P_N,
		TextColor3 = couleur or T.texte, RichText = true, Size = v2(10, taille + 6) }, parent)
	t:SetAttribute("APTaille", t.TextSize) -- le client commun ne doit pas re-agrandir ces textes (tailles deja adaptees)
	for k, v in pairs(props or {}) do t[k] = v end
	return t
end
local function icone(parent, nom, taille, couleur, props)
	if string.sub(nom, 1, 3) == "7b:" then -- pictogrammes de l'etape 7 bis (planche Aides)
		local i = Ai.Picto(parent, string.sub(nom, 4), couleur or T.azurp, { Size = v2(taille, taille) })
		for kk, v in pairs(props or {}) do i[kk] = v end
		return i
	end
	local k = ICONES[nom] or 20
	local i = K.new("ImageLabel", { BackgroundTransparency = 1, Image = I.PLANCHE, ImageRectSize = Vector2.new(96, 96),
		ImageRectOffset = Vector2.new((k % 8) * 96, (k // 8) * 96), ImageColor3 = couleur or T.azurp, Size = v2(taille, taille),
		ScaleType = Enum.ScaleType.Fit }, parent)
	for kk, v in pairs(props or {}) do i[kk] = v end
	return i
end
I.Icone = icone
local function verre(parent, props, rayon, opaque)
	local f = K.new("Frame", { BackgroundColor3 = T.nuit, BackgroundTransparency = opaque and 0.12 or 0.28, BorderSizePixel = 0, Active = true }, parent)
	K.new("UICorner", { CornerRadius = UDim.new(0, rayon or 16) }, f)
	K.new("UIStroke", { Color = T.filet, Transparency = 0.5, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f)
	K.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(RGB(22, 36, 78), RGB(6, 10, 26)) }, f)
	for k, v in pairs(props or {}) do f[k] = v end
	return f
end
local function liste(parent, sens, ecart, alignH, alignV)
	return K.new("UIListLayout", { FillDirection = sens or Enum.FillDirection.Horizontal, Padding = UDim.new(0, ecart or 0),
		SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = alignH or Enum.HorizontalAlignment.Left,
		VerticalAlignment = alignV or Enum.VerticalAlignment.Center }, parent)
end
local function marge(parent, g, d, h, b)
	return K.new("UIPadding", { PaddingLeft = UDim.new(0, g), PaddingRight = UDim.new(0, d or g), PaddingTop = UDim.new(0, h or 0), PaddingBottom = UDim.new(0, b or h or 0) }, parent)
end
local function pop(o, force)
	local sc = o:FindFirstChild("Pop") or K.new("UIScale", { Name = "Pop" }, o)
	sc.Scale = force or 1.18
	TweenService:Create(sc, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end
I.Pop = pop

-- hauteur d'une zone a toucher : au moins 56 unites au toucher (environ 45 points), inchangee au clavier et a la manette
function I:ut(n) return self.u((self.appareil == "tactile") and math.max(n, 56) or n) end

-- bouton generique (verre ou or) ; rappel au clic ; survol doux
function I:bouton(parent, nom, props, style)
	local b = K.new("TextButton", { Name = nom, Text = "", AutoButtonColor = false, BorderSizePixel = 0, Selectable = false,
		BackgroundColor3 = (style == "or") and RGB(222, 196, 144) or T.nuit2, BackgroundTransparency = (style == "or") and 0 or 0.25 }, parent)
	K.new("UICorner", { CornerRadius = UDim.new(1, 0) }, b)
	local tr = K.new("UIStroke", { Color = (style == "or") and RGB(255, 236, 190) or T.filet, Transparency = (style == "or") and 0.3 or 0.55,
		Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
	if style == "or" then
		K.new("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, RGB(240, 218, 168)),
			ColorSequenceKeypoint.new(0.55, RGB(200, 166, 108)), ColorSequenceKeypoint.new(1, RGB(168, 134, 72)) }) }, b)
	end
	local sc = K.new("UIScale", { Scale = 1 }, b)
	b.MouseEnter:Connect(function() TweenService:Create(sc, TweenInfo.new(0.12), { Scale = 1.04 }):Play(); if style ~= "or" then tr.Transparency = 0.2 end end)
	b.MouseLeave:Connect(function() TweenService:Create(sc, TweenInfo.new(0.12), { Scale = 1 }):Play(); if style ~= "or" then tr.Transparency = 0.55 end end)
	b.MouseButton1Down:Connect(function() TweenService:Create(sc, TweenInfo.new(0.06), { Scale = 0.95 }):Play() end)
	b.MouseButton1Up:Connect(function() TweenService:Create(sc, TweenInfo.new(0.1), { Scale = 1 }):Play() end)
	b.Activated:Connect(function() if not self.detruit then self.rappel(nom) end end)
	for k, v in pairs(props or {}) do b[k] = v end
	return b
end

-- ================= creation =================
function I.new(scene, appareil, rappel)
	local self = setmetatable({}, I)
	self.scene = scene
	self.appareil = appareil or "clavier"
	self.rappel = rappel or function() end
	self.cache = { stats = {}, fiche = nil, astuce = nil, avarie = nil, activer = "normal", diag = nil, diagOuvert = false }
	self.valeurs = {}
	self.gui = scene:FindFirstAncestorOfClass("ScreenGui")
	return self
end

-- touches affichees selon l'appareil
local CHIPS = {
	clavier = { annuler = "Ctrl+Z", recommencer = "R", activer = "Entrée", recentrer = "C", diagnostic = "F", quitter = "Q",
		jauge = "D", inverser = "I", retirer = "Suppr", poser = "clic", passer = "Espace", legende = "L", vue = "V", regles = "H" },
	manette = { annuler = "LB", recommencer = "Y", activer = "RB", recentrer = "L3", diagnostic = "Select", quitter = "B",
		jauge = "X", inverser = "Y", retirer = "R3", poser = "A", passer = "A" },
}
function I:chip(nom)
	local t = CHIPS[self.appareil]
	return t and t[nom] or nil
end

function I:MajAppareil(a)
	if a == self.appareil then return end
	self.appareil = a
	self:Disposer(true)
end

-- (re)construit l'interface pour l'ecran courant ; renvoie les marges de la camera
function I:Disposer(force)
	local vp = self.gui and self.gui.AbsoluteSize or Vector2.new(1920, 1080)
	if vp.X < 10 then return self.marges end
	local s = math.min(vp.X / 1920, vp.Y / 1080)
	local W, H = vp.X / s, vp.Y / s
	local f = math.clamp(math.floor(0.8 / s * 20 + 0.5) / 20, 1, 2.4)
	local mode = ((vp.X / vp.Y >= 1.85) or vp.Y < 480) and "colonnes" or "barres"
	local cle = mode .. f .. "|" .. math.floor(W) .. "x" .. math.floor(H)
	if not force and cle == self.cle and self.ecran then return self.marges end
	self.cle, self.mode, self.f, self.W, self.H, self.s = cle, mode, f, W, H, s
	if self.ecran then self.ecran:Destroy() end
	self.z = {}
	self:construire()
	self:restaurer()
	return self.marges
end

function I:construire()
	local f, W, H, mode = self.f, self.W, self.H, self.mode
	local S = TAILLES[mode]
	local function u(n) return math.floor(n * f + 0.5) end
	self.u = u
	local e = K.new("Frame", { Name = "InterfaceAzure", BackgroundTransparency = 1, Size = v2(W, H), Position = v2((1920 - W) / 2, (1080 - H) / 2), ZIndex = 20 }, self.scene)
	self.ecran = e
	local z = self.z
	local pad = u(S.pad)
	self.pad = pad
	-- (14/12/2026) l'ecran commun ignore la barre du haut de Roblox (IgnoreGuiInset) : la colonne de gauche (marque,
	-- compteurs, carte d'avarie) descend sous cette barre pour ne pas passer sous les boutons du systeme.
	local GS = game:GetService("GuiService")
	local barre = (self.gui and self.gui.IgnoreGuiInset) and (GS.TopbarInset.Height / (self.s or 1)) or 0
	local haut = pad + math.floor(barre + 0.5)
	self.hautGauche = haut

	-- marque (le code de carte n'est plus affiche ici : il apparait dans le bilan)
	local mq = K.new("Frame", { Name = "Marque", BackgroundTransparency = 1, Position = v2(pad, haut), Size = v2(u(300), u(S.marque + S.marqueSub + 14)) }, e)
	liste(mq, Enum.FillDirection.Vertical, u(4), nil, Enum.VerticalAlignment.Top)
	texte(mq, "A Z U R E   N E T W O R K", u(S.marque), T.orp, P_G, { Size = v2(u(300), u(S.marque + 4)), TextXAlignment = Enum.TextXAlignment.Left })
	z.diff = texte(mq, "", u(S.marqueSub), T.doux, P_N, { Size = v2(u(300), u(S.marqueSub + 4)), TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2 })

	-- compteurs
	z.stats = {}
	local function stat(parent, cle, nomIcone, ordre, largeur, hauteur)
		local st = K.new("Frame", { Name = "Stat_" .. cle, BackgroundTransparency = 1, LayoutOrder = ordre,
			Size = v2(largeur or 0, hauteur or u(48)), AutomaticSize = largeur and Enum.AutomaticSize.None or Enum.AutomaticSize.X }, parent)
		marge(st, u(mode == "barres" and 20 or 10))
		liste(st, Enum.FillDirection.Horizontal, u(10))
		local ic = icone(st, nomIcone, u(S.ico), T.azurp)
		local col = K.new("Frame", { BackgroundTransparency = 1, LayoutOrder = 2, Size = v2(0, u(S.val + S.lab + 10)), AutomaticSize = Enum.AutomaticSize.X }, st)
		liste(col, Enum.FillDirection.Vertical, u(2), nil, Enum.VerticalAlignment.Center)
		local v = texte(col, "", u(S.val), T.texte, P_B, { Size = v2(0, u(S.val + 2)), AutomaticSize = Enum.AutomaticSize.X, TextXAlignment = Enum.TextXAlignment.Left })
		local l = texte(col, "", u(S.lab), T.doux, P_N, { Size = v2(0, u(S.lab + 3)), AutomaticSize = Enum.AutomaticSize.X, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2 })
		local pips
		if cle == "phase" then
			pips = K.new("Frame", { BackgroundTransparency = 1, LayoutOrder = 3, Size = v2(u(80), u(5)) }, col)
			liste(pips, Enum.FillDirection.Horizontal, u(5))
		end
		z.stats[cle] = { cadre = st, icone = ic, valeur = v, libelle = l, pips = pips }
		return st
	end
	if mode == "barres" then
		local cap = verre(e, { Name = "Compteurs", AnchorPoint = Vector2.new(0.5, 0), Position = v2(W / 2, u(22)), Size = v2(0, u(S.capH)),
			AutomaticSize = Enum.AutomaticSize.X }, u(S.capH / 2))
		marge(cap, u(10))
		liste(cap, Enum.FillDirection.Horizontal, 0, nil, Enum.VerticalAlignment.Center)
		local ordre = 0
		for _, c in ipairs({ { "phares", "phare" }, { "materiel", "materiel" }, { "phase", "phase" }, { "modifs", "modif" }, { "chrono", "chrono" } }) do
			ordre += 2
			if ordre > 2 then
				K.new("Frame", { Name = "Sep_" .. c[1], LayoutOrder = ordre - 1, BackgroundColor3 = T.filet, BackgroundTransparency = 0.55, BorderSizePixel = 0, Size = v2(1, u(40)) }, cap)
			end
			stat(cap, c[1], c[2], ordre)
		end
		z.capsule = cap
		z.quitter = self:bouton(e, "quitter", { AnchorPoint = Vector2.new(1, 0), Position = v2(W - pad, u(30)), Size = v2(0, self:ut(50)), AutomaticSize = Enum.AutomaticSize.X })
		marge(z.quitter, u(20))
		liste(z.quitter, Enum.FillDirection.Horizontal, u(10))
		icone(z.quitter, "quitter", u(18), T.doux)
		texte(z.quitter, "QUITTER", u(S.quit), T.doux, P_G, { Size = v2(0, u(20)), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2 })
	else
		local col = K.new("Frame", { Name = "Compteurs", BackgroundTransparency = 1, Position = v2(pad, haut + u(S.marque + S.marqueSub + 22)),
			Size = v2(u(S.statW * 2 + 8), u(S.statH * 3 + 16)) }, e)
		K.new("UIGridLayout", { CellSize = v2(u(S.statW), u(S.statH)), CellPadding = v2(u(8), u(8)), SortOrder = Enum.SortOrder.LayoutOrder }, col)
		local ordre = 0
		for _, c in ipairs({ { "phares", "phare" }, { "materiel", "materiel" }, { "chrono", "chrono" }, { "phase", "phase" }, { "modifs", "modif" } }) do
			ordre += 1
			local fond = verre(col, { Name = "Pastille_" .. c[1], LayoutOrder = ordre }, u(14))
			stat(fond, c[1], c[2], 1, u(S.statW), u(S.statH))
			z.stats[c[1]].fond = fond
		end
		z.colonneG = col
		z.quitter = self:bouton(e, "quitter", { AnchorPoint = Vector2.new(1, 0), Position = v2(W - pad, pad), Size = v2(u(56), u(56)) })
		icone(z.quitter, "quitter", u(22), T.doux, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
	end

	-- carte de la prochaine avarie (Hyper)
	z.avarie = verre(e, { Name = "ProchaineAvarie", Visible = false, Size = v2(u(S.cartW), 0), AutomaticSize = Enum.AutomaticSize.Y,
		Position = (mode == "barres") and v2(pad, haut + u(S.marque + S.marqueSub + 30)) or v2(pad, haut + u(S.marque + S.marqueSub + 22) + u(S.statH * 3 + 24)) }, u(14))
	marge(z.avarie, u(14), u(14), u(10), u(12))
	liste(z.avarie, Enum.FillDirection.Vertical, u(5), nil, Enum.VerticalAlignment.Top)
	local h4 = K.new("Frame", { BackgroundTransparency = 1, Size = v2(u(S.cartW - 28), u(S.lab + 4)) }, z.avarie)
	liste(h4, Enum.FillDirection.Horizontal, u(7))
	icone(h4, "avarie", u(S.lab + 2), T.ambre)
	z.avarieTitre = texte(h4, "", u(S.lab - 1), T.ambre, P_B, { Size = v2(u(S.cartW - 60), u(S.lab + 4)), TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2 })
	z.avarieTexte = texte(z.avarie, "", u(S.fichTxt - 1), T.texte, P_N, { Size = v2(u(S.cartW - 28), 0), AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2 })

	-- boutons d'action
	z.boutons = {}
	local function bAction(parent, cle, nomIcone, libelle, ordre, largeur, hauteur, style)
		local b = self:bouton(parent, cle, { LayoutOrder = ordre, Size = v2(largeur or 0, hauteur), AutomaticSize = largeur and Enum.AutomaticSize.None or Enum.AutomaticSize.X }, style)
		marge(b, u(style == "or" and 28 or 18))
		local l = liste(b, Enum.FillDirection.Horizontal, u(9), largeur and Enum.HorizontalAlignment.Center or nil)
		local coul = (style == "or") and T.sombreOr or T.azurp
		icone(b, nomIcone, u(style == "or" and 22 or 20), coul)
		local t
		if libelle then
			t = texte(b, libelle, u(style == "or" and S.actTxt or S.btnTxt), (style == "or") and T.sombreOr or T.texte, (style == "or") and P_B or P_G,
				{ Size = v2(0, u(22)), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2 })
		end
		local ch = self:chip(cle)
		if ch and self.appareil ~= "tactile" then
			local c = K.new("Frame", { BackgroundTransparency = 1, LayoutOrder = 3, Size = v2(0, u(S.kbd + 8)), AutomaticSize = Enum.AutomaticSize.X }, b)
			K.new("UICorner", { CornerRadius = UDim.new(0, u(6)) }, c)
			K.new("UIStroke", { Color = (style == "or") and T.sombreOr or T.azurp, Transparency = 0.55, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, c)
			marge(c, u(6))
			texte(c, ch, u(S.kbd), (style == "or") and T.sombreOr or T.doux, P_G, { Size = v2(0, u(S.kbd + 8)), AutomaticSize = Enum.AutomaticSize.X })
		end
		z.boutons[cle] = { bouton = b, texte = t, liste = l }
		return b
	end
	if mode == "barres" then
		local dock = verre(e, { Name = "Actions", AnchorPoint = Vector2.new(0.5, 1), Position = v2(W / 2, H - u(24)), Size = v2(0, u(S.dockH)),
			AutomaticSize = Enum.AutomaticSize.X }, u(S.dockH / 2))
		marge(dock, u(12))
		liste(dock, Enum.FillDirection.Horizontal, u(6), nil, Enum.VerticalAlignment.Center)
		bAction(dock, "annuler", "annuler", "Annuler", 1, nil, u(S.btnH))
		bAction(dock, "recommencer", "recommencer", "Recommencer", 2, nil, u(S.btnH))
		K.new("Frame", { LayoutOrder = 3, BackgroundColor3 = T.filet, BackgroundTransparency = 0.55, BorderSizePixel = 0, Size = v2(1, u(40)) }, dock)
		bAction(dock, "activer", "activer", "ACTIVER LE RÉSEAU", 4, nil, u(S.actH), "or")
		K.new("Frame", { LayoutOrder = 5, BackgroundColor3 = T.filet, BackgroundTransparency = 0.55, BorderSizePixel = 0, Size = v2(1, u(40)) }, dock)
		bAction(dock, "recentrer", "recentrer", "Recentrer", 6, nil, u(S.btnH))
		bAction(dock, "diagnostic", "diagnostic", "Diagnostic", 7, nil, u(S.btnH))
		bAction(dock, "vue", "7b:oeil", "Vue énergie", 8, nil, u(S.btnH))   -- (7 bis) vue energie facultative
		z.dock = dock
	else
		local col = K.new("Frame", { Name = "Actions", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = v2(W - pad, H / 2 + u(28)),
			Size = v2(u(S.btnW), u(S.btnH * 4 + S.actH + 40)) }, e)
		liste(col, Enum.FillDirection.Vertical, u(8), Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
		bAction(col, "annuler", "annuler", "Annuler", 1, u(S.btnW), u(S.btnH))
		bAction(col, "recommencer", "recommencer", "Recommencer", 2, u(S.btnW), u(S.btnH))
		bAction(col, "activer", "activer", "ACTIVER", 3, u(S.btnW), u(S.actH), "or")
		bAction(col, "recentrer", "recentrer", "Recentrer", 4, u(S.btnW), u(S.btnH))
		bAction(col, "diagnostic", "diagnostic", "Diagnostic", 5, u(S.btnW), u(S.btnH))
		z.dock = col
		-- (7 bis) telephone : pastilles Legende et Vue energie a gauche de QUITTER (memes 56 unites, au moins 44 points)
		z.pastilles = {}
		for k, def in ipairs({ { "vue", "7b:oeil" }, { "legende", "7b:aide" } }) do
			local p = self:bouton(e, def[1], { Name = "Pastille_" .. def[1], AnchorPoint = Vector2.new(1, 0),
				Position = v2(W - pad - k * (u(56) + u(8)), pad), Size = v2(u(56), u(56)) })
			icone(p, def[2], u(24), T.azurp, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
			z.pastilles[def[1]] = p
		end
	end
	-- halo du bouton Activer (reseau qui semble pret)
	local act = z.boutons.activer.bouton
	z.halo = K.new("UIStroke", { Name = "Halo", Color = RGB(255, 232, 170), Thickness = 0, Transparency = 0.2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, act)

	-- astuce
	z.astuce = verre(e, { Name = "Astuce", Visible = false, Size = v2(0, u(S.astuce + 20)), AutomaticSize = Enum.AutomaticSize.X }, u(20))
	if mode == "barres" then z.astuce.AnchorPoint = Vector2.new(0.5, 1); z.astuce.Position = v2(W / 2, H - u(24) - u(S.dockH) - u(14))
	else z.astuce.AnchorPoint = Vector2.new(0, 1); z.astuce.Position = v2(pad, H - pad); z.astuce.AutomaticSize = Enum.AutomaticSize.Y; z.astuce.Size = v2(u(S.statW * 2 + 8), 0) end
	marge(z.astuce, u(16), u(16), u(6), u(6))
	liste(z.astuce, Enum.FillDirection.Horizontal, u(10))
	icone(z.astuce, "info", u(S.astuce + 2), T.azurp)
	z.astuceTexte = texte(z.astuce, "", u(S.astuce), T.doux, P_N, mode == "barres" and { Size = v2(0, u(S.astuce + 6)), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2 }
		or { Size = v2(u(S.statW * 2 - 30), 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2 })

	-- fiche (selection, conduit, apercu)
	z.fiche = verre(e, { Name = "Fiche", Visible = false, Size = v2(u(S.fichW), 0), AutomaticSize = Enum.AutomaticSize.Y }, u(18), true)
	if mode == "barres" then z.fiche.AnchorPoint = Vector2.new(0, 0.5); z.fiche.Position = v2(pad, H * 0.47)
	else z.fiche.AnchorPoint = Vector2.new(0, 1); z.fiche.Position = v2(pad, H - pad) end
	marge(z.fiche, u(18), u(18), u(14), u(16))
	liste(z.fiche, Enum.FillDirection.Vertical, u(8), nil, Enum.VerticalAlignment.Top)

	-- message (toast)
	-- barres : a la place de l'astuce (zone deja laissee libre par la camera), pour ne jamais masquer la premiere rangee
	z.toast = verre(e, { Name = "Message", Visible = false, AnchorPoint = (mode == "barres") and Vector2.new(0.5, 1) or Vector2.new(0.5, 0),
		Size = v2(0, 0), AutomaticSize = Enum.AutomaticSize.XY, ZIndex = 3,
		Position = (mode == "barres") and v2(W / 2, H - u(24) - u(S.dockH) - u(14)) or v2(W / 2, pad) }, u(16), true)
	marge(z.toast, u(20), u(20), u(11), u(11))
	liste(z.toast, Enum.FillDirection.Horizontal, u(12))
	z.toastIcone = icone(z.toast, "non", u(22), T.alerte)
	z.toastTexte = texte(z.toast, "", u(S.toast), T.texte, P_N, { Size = v2(0, 0), AutomaticSize = Enum.AutomaticSize.XY, LayoutOrder = 2, TextWrapped = false })
	z.toastTrait = z.toast:FindFirstChildOfClass("UIStroke")

	-- tiroir de diagnostic
	local largT = (mode == "barres") and u(420) or u(S.btnW * 2)
	z.diag = verre(e, { Name = "Diagnostic", Visible = false, AnchorPoint = Vector2.new(1, 0), Position = (mode == "barres") and v2(W - u(26), u(112)) or v2(W - pad, pad),
		Size = v2(largT, 0), AutomaticSize = Enum.AutomaticSize.Y }, u(20), true)
	marge(z.diag, u(20), u(20), u(18), u(18))
	liste(z.diag, Enum.FillDirection.Vertical, u(6), nil, Enum.VerticalAlignment.Top)

	-- (7 bis) etat du reseau en direct (PC et tablette : en haut a droite ; telephone : compte sur le bouton Diagnostic)
	if mode == "barres" then
		z.etat = verre(e, { Name = "EtatReseau", Visible = false, AnchorPoint = Vector2.new(1, 0), Position = v2(W - pad, u(30) + self:ut(50) + u(12)),
			Size = v2(u(S.etatW), 0), AutomaticSize = Enum.AutomaticSize.Y, Active = false }, u(16))
		marge(z.etat, u(14), u(14), u(10), u(12))
		liste(z.etat, Enum.FillDirection.Vertical, u(2), nil, Enum.VerticalAlignment.Top)
	end
	-- (7 bis) legende des roles : en haut a gauche (sous la carte d'avarie en Hyper) ; sur telephone, panneau ouvert a la demande
	z.legende = verre(e, { Name = "Legende", Visible = false, Size = v2(u(S.legW), 0), AutomaticSize = Enum.AutomaticSize.Y, Active = false, ZIndex = 4 }, u(16), mode ~= "barres")
	marge(z.legende, u(14), u(14), u(8), u(10))
	liste(z.legende, Enum.FillDirection.Vertical, u(3), nil, Enum.VerticalAlignment.Top)
	-- (7 bis) bandeau de la vue energie (bilan global)
	z.vue = verre(e, { Name = "VueEnergie", Visible = false, AnchorPoint = Vector2.new(0.5, 0), Size = v2(0, u(S.vueH)), AutomaticSize = Enum.AutomaticSize.X,
		Position = (mode == "barres") and v2(W / 2, u(22) + u(S.capH) + u(10)) or v2(W / 2, pad), Active = false }, u(S.vueH / 2), true)
	marge(z.vue, u(18), u(18), 0, 0)
	liste(z.vue, Enum.FillDirection.Horizontal, u(10))
	icone(z.vue, "7b:oeil", u(20), T.azurp)
	z.vueTexte = texte(z.vue, "", u(S.astuce), T.texte, P_G, { Size = v2(0, u(S.astuce + 6)), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2 })

	-- calques plein ecran : banniere, confirmation, transition d'entree
	z.voile = K.new("Frame", { Name = "Voile", BackgroundColor3 = RGB(3, 6, 16), BackgroundTransparency = 1, BorderSizePixel = 0, Size = v2(W, H), Visible = false, ZIndex = 5 }, e)

	-- marges laissees a la camera (fractions de l'ecran)
	if mode == "barres" then
		self.marges = { haut = (u(22) + u(S.capH) + u(8)) / H, bas = (u(24) + u(S.dockH) + u(14) + u(S.astuce + 20) + u(8)) / H, gauche = 0.03, droite = 0.03 }
	else
		self.marges = { haut = 0.035, bas = 0.035, gauche = (pad + u(S.statW * 2 + 8) + u(10)) / W, droite = (pad + u(S.btnW) + u(12)) / W }
	end
end

-- reapplique l'etat affiche apres une reconstruction (changement d'ecran ou d'appareil)
function I:restaurer()
	local c = self.cache
	if c.diffTexte then self.z.diff.Text = c.diffTexte end
	self.valeurs = {}
	if c.statsDef then self:MajStats(c.statsDef, true) end
	if c.chrono then self:MajChrono(c.chrono.texte, c.chrono.alerte, c.chrono.libelle) end
	self:EtatActiver(c.activer, true)
	if c.astuce then self:Astuce(c.astuce) end
	if c.avarie then self:ProchaineAvarie(c.avarie.titre, c.avarie.texte) end
	if c.fiche then self:Fiche(c.fiche) end
	if c.diagOuvert and c.diag then self:Diagnostic(c.diag, true) end
	if c.legende then self:Legende(c.legende) end
	if c.etat then self:EtatReseau(c.etat) end
	if c.vue then self:VueEnergie(c.vue) end
	if c.transition then self:Transition(true, c.transition[1], c.transition[2], c.transition[3]) end
end

function I:Difficulte(texteDiff)
	self.cache.diffTexte = texteDiff
	if self.z.diff then self.z.diff.Text = texteDiff end
end

-- ================= compteurs =================
-- (14/12/2026) libelles courts dans les pastilles de la colonne de gauche (mode colonnes : telephones en paysage) :
-- les libelles longs y etaient coupes (« phares aliment… »)
local COURTS = { ["phares alimentés"] = "phares", ["modifications restantes"] = "modifications", ["temps restant · faible"] = "temps restant" }
local function court(self, t)
	if self.mode ~= "colonnes" or not t then return t end
	if COURTS[t] then return COURTS[t] end
	if string.find(t, "^matériel") then return "matériel" end
	return t
end
-- def = { phares = {a, t}, materiel = {u, budget}, phase = {k, n} ou nil, modifs = {m, q} ou nil, chrono = bool }
function I:MajStats(def, sansAnim)
	self.cache.statsDef = def
	local z = self.z.stats
	local function poser(cle, visible, valeur, petit, libelle, couleur, nombre)
		local st = z[cle]
		if not st then return end
		local cadre = st.fond or st.cadre
		cadre.Visible = visible
		local sep = self.z.capsule and self.z.capsule:FindFirstChild("Sep_" .. cle)
		if sep then sep.Visible = visible end
		if not visible then return end
		local avant = self.valeurs[cle]
		st.valeur.Text = valeur .. (petit and (' <font size="' .. math.floor(st.valeur.TextSize * 0.62) .. '" color="#B8C6E0"> / ' .. petit .. "</font>") or "")
		st.libelle.Text = court(self, libelle)
		st.valeur.TextColor3 = couleur or T.texte
		if nombre ~= nil and avant ~= nil and avant ~= nombre and not sansAnim then pop(st.valeur) end
		self.valeurs[cle] = nombre
	end
	local ph = def.phares or { 0, 0 }
	poser("phares", true, tostring(ph[1]), tostring(ph[2]), "phares alimentés", (ph[1] == ph[2] and ph[2] > 0) and T.ok or T.texte, ph[1])
	local m = def.materiel or { 0 }
	local lib = m[2] and ("matériel utilisé · reste " .. math.max(0, m[2] - m[1])) or "matériel utilisé"
	poser("materiel", true, tostring(m[1]), m[2] and tostring(m[2]) or nil, lib, (m[2] and m[1] > m[2]) and T.alerte or T.texte, m[1])
	poser("phase", def.phase ~= nil, def.phase and tostring(def.phase[1]) or "", def.phase and tostring(def.phase[2]) or nil, "phase", nil, def.phase and def.phase[1])
	if def.phase and z.phase.pips then
		for _, x in ipairs(z.phase.pips:GetChildren()) do if x:IsA("Frame") then x:Destroy() end end
		for k = 1, def.phase[2] do
			local pf = K.new("Frame", { LayoutOrder = k, BorderSizePixel = 0, Size = v2(self.u(22), self.u(5)),
				BackgroundColor3 = (k < def.phase[1]) and T.azur or ((k == def.phase[1]) and T.orp or RGB(60, 80, 120)) }, z.phase.pips)
			K.new("UICorner", { CornerRadius = UDim.new(1, 0) }, pf)
		end
	end
	if def.modifs then
		local reste = math.max(0, def.modifs[2] - def.modifs[1])
		poser("modifs", true, tostring(reste), tostring(def.modifs[2]), "modifications restantes", (reste == 0) and T.ambre or T.texte, reste)
	else
		poser("modifs", false)
	end
	poser("chrono", def.chrono == true, "", nil, "", nil, nil)
	if def.chrono and self.cache.chrono then self:MajChrono(self.cache.chrono.texte, self.cache.chrono.alerte, self.cache.chrono.libelle) end
end

function I:MajChrono(txt, alerte, libelle)
	self.cache.chrono = { texte = txt, alerte = alerte, libelle = libelle }
	local st = self.z.stats.chrono
	if not st then return end
	st.valeur.Text = txt
	st.valeur.TextColor3 = alerte and T.ambre or T.texte
	st.libelle.Text = court(self, libelle) or ""
	st.libelle.TextColor3 = alerte and T.ambre or T.doux
	local k = ICONES[alerte and "sablier" or "chrono"]
	st.icone.ImageRectOffset = Vector2.new((k % 8) * 96, (k // 8) * 96)
	st.icone.ImageColor3 = alerte and T.ambre or T.azurp
end
function I:PulsChrono()
	local st = self.z.stats.chrono
	if st then pop(st.valeur, 1.1) end
end

-- "pret" (le reseau semble pret : bouton plus lumineux), "normal", "attente" (verification en cours), "bloque"
function I:EtatActiver(etat, force)
	if self.cache.activer == etat and not force then return end
	self.cache.activer = etat
	local b = self.z.boutons and self.z.boutons.activer
	if not b then return end
	local bt = b.bouton
	if self.pulsation then self.pulsation:Cancel(); self.pulsation = nil end
	local grad = bt:FindFirstChildOfClass("UIGradient")
	if etat == "pret" then
		bt.BackgroundTransparency = 0
		if grad then grad.Enabled = true end
		self.z.halo.Thickness = self.u(3)
		self.z.halo.Transparency = 0.15
		self.pulsation = TweenService:Create(self.z.halo, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.75 })
		self.pulsation:Play()
		if not force then pop(bt, 1.08) end
	else
		self.z.halo.Thickness = 0
		bt.BackgroundTransparency = (etat == "normal") and 0.15 or 0.45
	end
	if b.texte then
		local court = self.mode == "colonnes"
		b.texte.Text = (etat == "attente") and "VÉRIFICATION…" or (court and "ACTIVER" or "ACTIVER LE RÉSEAU")
	end
end

-- ================= astuce, avarie =================
function I:Astuce(txt)
	self.cache.astuce = txt
	local a = self.z.astuce
	if not a then return end
	local toastEnBas = self.mode == "barres" and self.z.toast and self.z.toast.Visible
	a.Visible = txt ~= nil and txt ~= "" and not self.enTransition and not toastEnBas
	if a.Visible then self.z.astuceTexte.Text = txt end
end

function I:ProchaineAvarie(titre, txt)
	self.cache.avarie = titre and { titre = titre, texte = txt } or nil
	local c = self.z.avarie
	local avant = c.Visible
	c.Visible = titre ~= nil and not self.enTransition
	if titre then self.z.avarieTitre.Text = titre; self.z.avarieTexte.Text = txt or "" end
	-- (7 bis) la legende se place sous la carte d'avarie (taille connue a l'image suivante)
	local cle = tostring(c.Visible) .. (titre or "") .. (txt or "")
	if avant ~= c.Visible or cle ~= self.cleAvarie then
		self.cleAvarie = cle
		task.defer(function() if not self.detruit and self.cache.legende and self.z.legende then self:Legende(self.cache.legende) end end)
	end
end

-- ================= (7 bis) legende, etat du reseau, vue energie =================
local function vider(o)
	for _, x in ipairs(o:GetChildren()) do
		if not (x:IsA("UIListLayout") or x:IsA("UIPadding") or x:IsA("UICorner") or x:IsA("UIStroke") or x:IsA("UIGradient")) then x:Destroy() end
	end
end
-- bouton discret d'une ligne (fond transparent ; le contour s'allume au survol)
function I:ligneBouton(parent, nom, ordre, hauteur, largeur)
	local b = self:bouton(parent, nom, { LayoutOrder = ordre, Size = v2(largeur, hauteur), BackgroundTransparency = 1 })
	local tr = b:FindFirstChildOfClass("UIStroke")
	if tr then tr.Transparency = 1; b.MouseLeave:Connect(function() tr.Transparency = 1 end) end
	return b
end

local TEXTES_LEGENDE = {
	G = "<b>Générateur</b> · produit l'énergie. Chiffre : encore disponible / production",
	R = "<b>Relais</b> · transporte : tout ce qu'il reçoit repart. Losanges : ports utilisés",
	U = "<b>Nœud instable</b> · transporte, sans dépasser son maximum",
	P = "<b>Phare</b> · reçoit exactement sa demande. Anneau : reçu / demande",
	X = "<b>Échangeur</b> · deux conduits s'y croisent",
	F = "<b>Faille</b> · infranchissable",
}
-- petite forme de role (meme dessin que les badges du plateau)
local function formeRole(parent, t, taille, ordre)
	local f = K.new("Frame", { BackgroundTransparency = 1, Size = v2(taille, taille), LayoutOrder = ordre or 0 }, parent)
	local fo = Ai.FORMES[t]
	if fo then
		Ai.Picto(f, fo.plein, Ai.C.nuit, { ZIndex = 1 })
		Ai.Picto(f, fo.contour or "rond_contour", fo.coul, { ZIndex = 2 })
		Ai.Picto(f, fo.picto, fo.pictoCoul, { Size = UDim2.fromScale(0.56, 0.56), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 3 })
	else
		Ai.Picto(f, (t == "X") and "echangeur" or "faille", T.doux)
	end
	return f
end

-- def = { ouverte, types = { G = true, ... }, reglage = "auto"|"toujours"|"reduites", pertes } ; nil = masquee
function I:Legende(def)
	self.cache.legende = def
	local z = self.z
	local lg = z.legende
	if not lg then return end
	vider(lg)
	-- PC : si une fiche ouverte la chevaucherait, elle passe en bas a droite et y reste (self.legendeDroite, mesure
	-- apres mise en page) ; elle n'est jamais repliee a la place du joueur : la legende reste toujours consultable
	-- (legendeAuto : repliee par le client parce qu'elle couvrirait une tour ; un appui sur l'en-tete la rouvre)
	local ouverte = def and def.ouverte and not (self.mode == "barres" and self.legendeAuto)
	lg.Visible = def ~= nil and not self.enTransition and (self.mode == "barres" or def.ouverte)
		and not (self.mode == "barres" and self.legendeDroite and self.cache.diagOuvert)
	if not lg.Visible then return end
	local u, S = self.u, TAILLES[self.mode]
	local larg = u(S.legW - 28)
	local ts = u(S.legTxt)
	if self.mode == "barres" then
		-- en bas a gauche, au-dessus de la hauteur du bandeau d'actions (zone deja laissee libre par la camera)
		lg.AnchorPoint = Vector2.new(self.legendeDroite and 1 or 0, 1)
		lg.Position = v2(self.legendeDroite and (self.W - self.pad) or self.pad, self.H - u(24) - u(S.dockH) - u(14))
	else
		lg.AnchorPoint = Vector2.new(0, 0)
		lg.Position = v2(self.pad, self.pad)
	end
	-- en-tete : replier / deplier
	local tete = self:ligneBouton(lg, "legende", 1, self:ut(30), larg)
	icone(tete, "7b:aide", u(16), T.orp, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, u(2), 0.5, 0) })
	texte(tete, "LÉGENDE", u(S.legTxt), T.orp, P_B, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, u(26), 0.5, 0), Size = v2(u(120), ts + 4), TextXAlignment = Enum.TextXAlignment.Left })
	local ch = self:chip("legende")
	texte(tete, (ouverte and "masquer" or "afficher") .. (ch and ("  " .. ch) or ""), u(S.legTxt - 2), T.doux, P_N,
		{ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -u(4), 0.5, 0), Size = v2(u(120), ts + 4), TextXAlignment = Enum.TextXAlignment.Right })
	if not ouverte then lg.Size = v2(u(190), 0); tete.Size = v2(u(162), self:ut(30)); return end
	lg.Size = v2(u(S.legW), 0)
	if self.mode == "barres" and not self.legendeDroite then
		task.defer(function()
			local fi = self.z.fiche
			if self.detruit or self.legendeDroite or not lg.Visible or not fi or not fi.Visible then return end
			local a0, a1 = fi.AbsolutePosition, fi.AbsolutePosition + fi.AbsoluteSize
			local b0, b1 = lg.AbsolutePosition, lg.AbsolutePosition + lg.AbsoluteSize
			if a0.X < b1.X and b0.X < a1.X and a0.Y < b1.Y and b0.Y < a1.Y then self.legendeDroite = true; self:Legende(self.cache.legende) end
		end)
	end
	local ordre = 1
	for _, t in ipairs({ "G", "R", "U", "P", "X", "F" }) do
		if def.types and def.types[t] then
			ordre += 1
			local row = K.new("Frame", { BackgroundTransparency = 1, Size = v2(larg, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = ordre }, lg)
			formeRole(row, t, u(22)).Position = v2(0, u(1))
			texte(row, TEXTES_LEGENDE[t], ts, T.texte, P_N, { Position = v2(u(30), 0), Size = v2(larg - u(30), 0), AutomaticSize = Enum.AutomaticSize.Y,
				TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left })
		end
	end
	ordre += 1
	K.new("Frame", { BackgroundColor3 = T.filet, BackgroundTransparency = 0.7, BorderSizePixel = 0, Size = v2(larg, 1), LayoutOrder = ordre }, lg)
	ordre += 1
	local rc = K.new("Frame", { BackgroundTransparency = 1, Size = v2(larg, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = ordre }, lg)
	icone(rc, "double", u(20), T.azurp, { Position = v2(u(1), u(1)) })
	texte(rc, "<b>Conduit simple</b> porte 1, <b>double</b> porte 2. Coût = cases × capacité."
		.. (def.pertes and " Dès 4 cases, il perd 1 en route." or ""), ts, T.texte, P_N,
		{ Position = v2(u(30), 0), Size = v2(larg - u(30), 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left })
	ordre += 1
	local rk = K.new("Frame", { BackgroundTransparency = 1, Size = v2(larg, ts + u(8)), LayoutOrder = ordre }, lg)
	liste(rk, Enum.FillDirection.Horizontal, u(6))
	for k, c in ipairs({ { "ok", Ai.C.ok, "satisfait" }, { "manque", Ai.C.ambre, "manque" }, { "surplus", Ai.C.alerte, "trop" } }) do
		icone(rk, "7b:" .. c[1], u(15), c[2], { LayoutOrder = k * 2 - 1 })
		texte(rk, c[3] .. "   ", ts, c[2], P_G, { Size = v2(0, ts + 4), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = k * 2 })
	end
	-- reglage des aides (sans effet sur le score, les etoiles, les recompenses ni la progression)
	ordre += 1
	local ra = K.new("Frame", { BackgroundTransparency = 1, Size = v2(larg, self:ut(32) + u(2)), LayoutOrder = ordre }, lg)
	liste(ra, Enum.FillDirection.Horizontal, u(5))
	texte(ra, "AIDES", u(S.legTxt - 2), T.orp, P_B, { Size = v2(u(44), ts + 4), TextXAlignment = Enum.TextXAlignment.Left })
	for k, r in ipairs({ { "auto", "Auto" }, { "toujours", "Toujours" }, { "reduites", "Réduites" } }) do
		local actif = (def.reglage or "auto") == r[1]
		local b = self:bouton(ra, "aides_" .. r[1], { LayoutOrder = k, Size = v2(0, self:ut(32)), AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = actif and 0 or 0.35, BackgroundColor3 = actif and RGB(30, 74, 140) or T.nuit2 })
		marge(b, u(9))
		texte(b, r[2], u(S.legTxt - 1), actif and T.texte or T.doux, P_G, { Size = v2(0, self:ut(32)), AutomaticSize = Enum.AutomaticSize.X })
	end
	-- (8) regles completes (panneau du module Regles, facultatif et non bloquant)
	ordre += 1
	local rr = self:ligneBouton(lg, "regles", ordre, self:ut(30), larg)
	icone(rr, "7b:aide", u(15), T.azurp, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, u(2), 0.5, 0) })
	local chR = self:chip("regles")
	texte(rr, "Toutes les règles" .. (chR and ("   " .. chR) or ""), u(S.legTxt), T.azurp, P_G, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, u(26), 0.5, 0),
		Size = v2(larg - u(30), ts + 4), TextXAlignment = Enum.TextXAlignment.Left })
end
-- pixels reels par unite de l'interface
function I:ecranEchelle()
	return (self.ecran and self.ecran.AbsoluteSize.Y > 1) and (self.ecran.AbsoluteSize.Y / self.H) or (self.s or 1)
end

-- def = { lignes = { { texte, couleur, picto, i } }, bilan = texte ou nil, compte = n, replie = bool, maxL = n } ; nil = masque
function I:EtatReseau(def)
	self.cache.etat = def
	local z = self.z
	if self.mode ~= "barres" then
		-- telephone : le nombre de points s'affiche sur le bouton Diagnostic (le diagnostic complet donne le detail)
		local b = z.boutons and z.boutons.diagnostic
		if b and b.texte then b.texte.Text = (def and (def.compte or 0) > 0) and ("Diagnostic · " .. def.compte) or "Diagnostic" end
		return
	end
	local et = z.etat
	if not et then return end
	vider(et)
	et.Visible = def ~= nil and not self.enTransition and not self.cache.diagOuvert
	if not et.Visible then return end
	local u, S = self.u, TAILLES[self.mode]
	local larg = u(S.etatW - 28)
	local ts = u(S.etatTxt)
	local tete = self:ligneBouton(et, "etatReplier", 1, self:ut(28), larg)
	texte(tete, "ÉTAT DU RÉSEAU" .. ((def.compte or 0) > 0 and ("  ·  " .. def.compte .. " point" .. (def.compte > 1 and "s" or "")) or ""), ts - u(1), T.orp, P_B,
		{ AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, u(4), 0.5, 0), Size = v2(larg - u(70), ts + 4), TextXAlignment = Enum.TextXAlignment.Left })
	texte(tete, def.replie and "afficher" or "masquer", ts - u(2), T.doux, P_N,
		{ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -u(4), 0.5, 0), Size = v2(u(70), ts + 4), TextXAlignment = Enum.TextXAlignment.Right })
	if def.replie then return end
	local maxL = def.maxL or 6 -- (7 bis) reduit par le client si le panneau couvrirait une tour
	for k, l in ipairs(def.lignes or {}) do
		if k > maxL then
			texte(et, "… et " .. (#def.lignes - maxL) .. " autre(s) : voir le diagnostic", ts - u(1), T.doux, P_N,
				{ Size = v2(larg, ts + u(6)), LayoutOrder = 2 + k, TextXAlignment = Enum.TextXAlignment.Left })
			break
		end
		local row = l[4] and self:ligneBouton(et, "loc" .. l[4], 1 + k, self:ut(26), larg)
			or K.new("Frame", { BackgroundTransparency = 1, Size = v2(larg, self:ut(26)), LayoutOrder = 1 + k }, et)
		icone(row, "7b:" .. (l[3] or "ok"), u(15), l[2], { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, u(4), 0.5, 0) })
		texte(row, l[1], ts, l[2], P_N, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, u(26), 0.5, 0), Size = v2(larg - u(30), ts + 4),
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })
	end
	if def.bilan then
		K.new("Frame", { BackgroundColor3 = T.filet, BackgroundTransparency = 0.72, BorderSizePixel = 0, Size = v2(larg, 1), LayoutOrder = 50 }, et)
		texte(et, def.bilan, ts - u(1), T.doux, P_N, { Size = v2(larg, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 51 })
	end
end

function I:VueEnergie(txt)
	self.cache.vue = txt
	local z = self.z
	if not z.vue then return end
	z.vue.Visible = txt ~= nil and not self.enTransition
	if txt then z.vueTexte.Text = txt end
	local p = z.pastilles and z.pastilles.vue
	if p then p.BackgroundColor3 = txt and RGB(30, 74, 140) or T.nuit2 end
	local b = z.boutons and z.boutons.vue
	if b then b.bouton.BackgroundColor3 = txt and RGB(30, 74, 140) or T.nuit2 end
end

-- ================= fiche =================
-- def = { titre, coin, lignes = { { texte, couleur, icone } }, segments = { { cle, texte, icone, actif } }, boutons = { { cle, texte, icone, style } } }
function I:Fiche(def)
	self.cache.fiche = def
	local fi = self.z.fiche
	for _, x in ipairs(fi:GetChildren()) do if not (x:IsA("UIListLayout") or x:IsA("UIPadding") or x:IsA("UICorner") or x:IsA("UIStroke") or x:IsA("UIGradient")) then x:Destroy() end end
	fi.Visible = def ~= nil
	-- (7 bis) PC : la legende passe a droite si la fiche ouverte la chevaucherait (mesure apres mise en page)
	if self.mode == "barres" and self.cache.legende then
		if def then
			local id = (self.idFiche or 0) + 1
			self.idFiche = id
			task.defer(function()
				if self.detruit or self.idFiche ~= id or not fi.Visible or not self.z.legende or self.legendeDroite then return end
				local lg = self.z.legende
				if not lg.Visible then return end
				local a0, a1 = fi.AbsolutePosition, fi.AbsolutePosition + fi.AbsoluteSize
				local b0, b1 = lg.AbsolutePosition, lg.AbsolutePosition + lg.AbsoluteSize
				if a0.X < b1.X and b0.X < a1.X and a0.Y < b1.Y and b0.Y < a1.Y then self.legendeDroite = true; self:Legende(self.cache.legende) end
			end)
		end
	end
	if not def then return end
	local u, S = self.u, TAILLES[self.mode]
	local largeur = u(S.fichW - 36)
	local h3 = K.new("Frame", { BackgroundTransparency = 1, Size = v2(largeur, u(S.fichTitre + 6)), LayoutOrder = 1 }, fi)
	texte(h3, def.titre or "", u(S.fichTitre), T.orp, P_B, { Size = UDim2.new(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Left })
	if def.coin then texte(h3, def.coin, u(S.fichTitre), T.doux, P_G, { Size = UDim2.new(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Right }) end
	local ordre = 1
	for _, l in ipairs(def.lignes or {}) do
		ordre += 1
		local row = K.new("Frame", { BackgroundTransparency = 1, Size = v2(largeur, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = ordre }, fi)
		local decal = 0
		if l[3] then icone(row, l[3], u(S.fichTxt + 2), l[2] or T.azurp, { Position = v2(0, u(1)) }); decal = u(S.fichTxt + 10) end
		texte(row, l[1], u(l.petit and S.fichTxt - 2 or S.fichTxt), l[2] or T.texte, P_N, { Position = v2(decal, 0), Size = v2(largeur - decal, 0),
			AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left })
	end
	local function rangee(items, seg)
		ordre += 1
		local r = K.new("Frame", { BackgroundTransparency = 1, Size = v2(largeur, self:ut(44) + u(2)), LayoutOrder = ordre }, fi)
		liste(r, Enum.FillDirection.Horizontal, u(8))
		for k, it in ipairs(items) do
			local estOr = it[4] == "or"
			local props = { LayoutOrder = k, Size = v2(0, self:ut(44)), AutomaticSize = Enum.AutomaticSize.X }
			if not estOr then -- le bouton or garde son propre fond (sinon son texte sombre devient illisible)
				props.BackgroundTransparency = (seg and it[4]) and 0 or 0.35
				props.BackgroundColor3 = (seg and it[4]) and RGB(30, 74, 140) or T.nuit2
			end
			local b = self:bouton(r, it[1], props, estOr and "or" or nil)
			if it[5] == "rouge" then b:FindFirstChildOfClass("UIStroke").Color = T.alerte end
			marge(b, u(12))
			liste(b, Enum.FillDirection.Horizontal, u(7))
			local coul = (it[5] == "rouge") and T.alerte or ((it[4] == "or") and T.sombreOr or T.azurp)
			if it[3] then icone(b, it[3], u(17), coul) end
			if it[2] and it[2] ~= "" then
				texte(b, it[2], u(S.fichTxt - 2), (it[5] == "rouge") and T.alerte or ((it[4] == "or") and T.sombreOr or T.texte), P_G,
					{ Size = v2(0, u(20)), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2 })
			end
			local ch = it[6] and self:chip(it[6])
			if ch and self.appareil ~= "tactile" then
				texte(b, ch, u(S.kbd), T.doux, P_G, { Size = v2(0, u(18)), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 3 })
			end
		end
	end
	if def.segments then rangee(def.segments, true) end
	if def.boutons then rangee(def.boutons, false) end
end

-- ================= messages =================
local GENRES = { erreur = { "non", T.alerte }, info = { "info", T.azurp }, ok = { "ok", T.ok }, ambre = { "attention", T.ambre } }
function I:Toast(txt, genre, duree)
	local z = self.z
	if not z.toast then return end
	local g = GENRES[genre or "erreur"] or GENRES.erreur
	local k = ICONES[g[1]]
	z.toastIcone.ImageRectOffset = Vector2.new((k % 8) * 96, (k // 8) * 96)
	z.toastIcone.ImageColor3 = g[2]
	if z.toastTrait then z.toastTrait.Color = g[2]; z.toastTrait.Transparency = 0.35 end
	z.toastTexte.Text = txt
	-- largeur limitee : retour a la ligne au-dela
	local maxL = self.u(self.mode == "barres" and 980 or 760)
	z.toastTexte.AutomaticSize = Enum.AutomaticSize.XY
	z.toastTexte.TextWrapped = false
	task.defer(function()
		if z.toastTexte.Parent and z.toastTexte.AbsoluteSize.X / math.max(self.s, 0.01) > maxL then
			z.toastTexte.AutomaticSize = Enum.AutomaticSize.Y
			z.toastTexte.Size = v2(maxL, 0)
			z.toastTexte.TextWrapped = true
		end
	end)
	z.toast.Visible = true
	if self.mode == "barres" and z.astuce then z.astuce.Visible = false end
	pop(z.toast, 1.06)
	local id = (self.idToast or 0) + 1
	self.idToast = id
	task.delay(duree or 3.2, function()
		if self.idToast == id and z.toast.Parent then z.toast.Visible = false; self:Astuce(self.cache.astuce) end
	end)
end

-- ================= diagnostic =================
-- liste = { { numero, titre, detail, couleur, cle (pour "Voir") } } ; resume = texte d'en-tete
function I:Diagnostic(def, force)
	self.cache.diag = def
	self.cache.diagOuvert = def ~= nil
	local d = self.z.diag
	for _, x in ipairs(d:GetChildren()) do if not (x:IsA("UIListLayout") or x:IsA("UIPadding") or x:IsA("UICorner") or x:IsA("UIStroke") or x:IsA("UIGradient")) then x:Destroy() end end
	d.Visible = def ~= nil
	-- (7 bis) le diagnostic complet remplace l'etat du reseau (meme coin de l'ecran) tant qu'il est ouvert
	if self.z.etat then self.z.etat.Visible = (def == nil) and self.cache.etat ~= nil and not self.enTransition end
	if def == nil and self.cache.etat and self.mode == "barres" then self:EtatReseau(self.cache.etat) end
	-- (7 bis) legende passee a droite : masquee sous le diagnostic ouvert (meme cote), reaffichee a sa fermeture
	if self.legendeDroite and self.cache.legende and self.mode == "barres" then self:Legende(self.cache.legende) end
	if not def then return end
	local u, S = self.u, TAILLES[self.mode]
	local larg = d.Size.X.Offset - u(40)
	local tete = K.new("Frame", { BackgroundTransparency = 1, Size = v2(larg, u(24)), LayoutOrder = 1 }, d)
	texte(tete, "DIAGNOSTIC DU RÉSEAU", u(S.fichTitre + 1), T.orp, P_B, { Size = UDim2.new(1, -u(50), 1, 0), TextXAlignment = Enum.TextXAlignment.Left })
	local fermer = self:bouton(tete, "fermerDiagnostic", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = v2(self:ut(44), self:ut(44)) })
	icone(fermer, "retirer", u(16), T.doux, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
	texte(d, def.resume or "", u(S.fichTxt - 1), T.doux, P_N, { Size = v2(larg, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2 })
	for k, it in ipairs(def.liste or {}) do
		local row = K.new("Frame", { BackgroundTransparency = 1, Size = v2(larg, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2 + k }, d)
		K.new("Frame", { BackgroundColor3 = T.filet, BackgroundTransparency = 0.75, BorderSizePixel = 0, Size = v2(larg, 1) }, row)
		local pastille = K.new("Frame", { BackgroundTransparency = 1, Position = v2(0, u(12)), Size = v2(u(26), u(26)) }, row)
		K.new("UICorner", { CornerRadius = UDim.new(1, 0) }, pastille)
		K.new("UIStroke", { Color = it.couleur or T.azurp, Thickness = 1.2 }, pastille)
		if it.icone then icone(pastille, it.icone, u(14), it.couleur, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
		else texte(pastille, tostring(it.numero or k), u(13), it.couleur or T.texte, P_B, { Size = UDim2.fromScale(1, 1) }) end
		local voirL = it.cle and u(64) or 0
		texte(row, it.titre or "", u(S.fichTxt), it.couleur or T.texte, P_G, { Position = v2(u(38), u(10)), Size = v2(larg - u(38) - voirL, u(S.fichTxt + 6)),
			TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd })
		texte(row, it.detail or "", u(S.fichTxt - 2), T.doux, P_N, { Position = v2(u(38), u(14 + S.fichTxt)), Size = v2(larg - u(38) - voirL, 0),
			AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left })
		K.new("Frame", { BackgroundTransparency = 1, Size = v2(1, u(12)), Position = v2(0, u(14 + S.fichTxt) + u(S.fichTxt * 2.6)) }, row)
		if it.cle then
			local v = self:bouton(row, it.cle, { AnchorPoint = Vector2.new(1, 0), Position = v2(larg, u(10)), Size = v2(u(58), self:ut(36)) })
			texte(v, "Voir", u(S.kbd + 1), T.azurp, P_G, { Size = UDim2.fromScale(1, 1) })
		end
	end
end
function I:DiagnosticOuvert() return self.cache.diagOuvert end

-- ================= banniere (reussite, phase, temps) =================
function I:Banniere(titre, sous, lignes, duree, couleur)
	local u, W, H = self.u, self.W, self.H
	if self.banniere then self.banniere:Destroy() end
	local b = K.new("Frame", { Name = "Banniere", BorderSizePixel = 0, AnchorPoint = Vector2.new(0, 0.5), Position = v2(0, H * 0.42), Size = v2(W, u(200)),
		BackgroundColor3 = T.nuit, BackgroundTransparency = 0.18, ZIndex = 6 }, self.ecran)
	K.new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0),
		NumberSequenceKeypoint.new(0.75, 0), NumberSequenceKeypoint.new(1, 1) }) }, b)
	for _, y in ipairs({ 0, 1 }) do
		K.new("Frame", { BorderSizePixel = 0, BackgroundColor3 = T.filet, BackgroundTransparency = 0.4, Position = UDim2.new(0, 0, y, -y), Size = UDim2.new(1, 0, 0, 1), ZIndex = 6 }, b)
	end
	liste(b, Enum.FillDirection.Vertical, u(10), Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	local t = texte(b, titre, u(46), couleur or T.orp, P_G, { Size = v2(W, u(54)), ZIndex = 7 })
	if sous then texte(b, sous, u(18), T.texte, P_N, { Size = v2(W, u(24)), LayoutOrder = 2, ZIndex = 7 }) end
	for k, l in ipairs(lignes or {}) do
		texte(b, l[1], u(17), l[2] or T.doux, P_N, { Size = v2(W, u(22)), LayoutOrder = 2 + k, ZIndex = 7 })
	end
	self.banniere = b
	local sc = K.new("UIScale", { Scale = 0.92 }, t)
	TweenService:Create(sc, TweenInfo.new(0.5, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	b.BackgroundTransparency = 1
	TweenService:Create(b, TweenInfo.new(0.35), { BackgroundTransparency = 0.18 }):Play()
	if duree then
		task.delay(duree, function()
			if self.banniere == b and b.Parent then
				TweenService:Create(b, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
				for _, x in ipairs(b:GetDescendants()) do if x:IsA("TextLabel") then TweenService:Create(x, TweenInfo.new(0.4), { TextTransparency = 1 }):Play() end end
				task.delay(0.45, function() if b.Parent then b:Destroy() end; if self.banniere == b then self.banniere = nil end end)
			end
		end)
	end
	return b
end

-- ================= confirmation =================
function I:Confirmer(titre, detail, libelleOk, libelleNon)
	local u, W, H = self.u, self.W, self.H
	self:FermerConfirmation()
	local v = self.z.voile
	v.Visible = true
	v.BackgroundTransparency = 0.45
	local c = verre(self.ecran, { Name = "Confirmation", AnchorPoint = Vector2.new(0.5, 0.5), Position = v2(W / 2, H / 2), Size = v2(u(560), 0),
		AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 8 }, u(20), true)
	marge(c, u(28), u(28), u(24), u(24))
	liste(c, Enum.FillDirection.Vertical, u(14), Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Top)
	texte(c, titre, u(24), T.orp, P_G, { Size = v2(u(500), u(30)), ZIndex = 9 })
	texte(c, detail or "", u(16), T.doux, P_N, { Size = v2(u(500), 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 2, ZIndex = 9 })
	local r = K.new("Frame", { BackgroundTransparency = 1, Size = v2(u(500), u(56)), LayoutOrder = 3 }, c)
	liste(r, Enum.FillDirection.Horizontal, u(14), Enum.HorizontalAlignment.Center)
	local non = self:bouton(r, "confirmerNon", { Size = v2(u(220), self:ut(52)), LayoutOrder = 1 })
	texte(non, libelleNon or "Continuer", u(17), T.texte, P_G, { Size = UDim2.fromScale(1, 1) })
	local chN = (self.appareil == "manette") and "B" or ((self.appareil == "clavier") and "Retour" or nil)
	if chN then texte(non, chN, u(11), T.doux, P_G, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -u(14), 0.5, 0), Size = v2(u(40), u(16)), TextXAlignment = Enum.TextXAlignment.Right }) end
	local oui = self:bouton(r, "confirmerOui", { Size = v2(u(220), self:ut(52)), LayoutOrder = 2 }, "or")
	texte(oui, libelleOk or "Confirmer", u(17), T.sombreOr, P_B, { Size = UDim2.fromScale(1, 1) })
	local chO = (self.appareil == "manette") and "A" or ((self.appareil == "clavier") and "Entrée" or nil)
	if chO then texte(oui, chO, u(11), T.sombreOr, P_G, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -u(14), 0.5, 0), Size = v2(u(48), u(16)), TextXAlignment = Enum.TextXAlignment.Right }) end
	self.confirmation = c
	pop(c, 1.05)
end
function I:FermerConfirmation()
	if self.confirmation then self.confirmation:Destroy(); self.confirmation = nil end
	if self.z.voile and not self.transition then self.z.voile.Visible = false end
end

-- ================= transition d'entree =================
function I:Transition(visible, titre, sous, toujoursPasser)
	local u, W, H = self.u, self.W, self.H
	if self.transition then self.transition:Destroy(); self.transition = nil end
	self.enTransition = visible
	self.cache.transition = visible and { titre, sous, toujoursPasser } or nil
	for _, n in ipairs({ "Compteurs", "Actions", "ProchaineAvarie", "Astuce", "EtatReseau", "Legende", "VueEnergie", "Pastille_vue", "Pastille_legende" }) do
		local o = self.ecran:FindFirstChild(n)
		if o then o.Visible = not visible end
	end
	if not visible then
		if self.z.astuce then self.z.astuce.Visible = self.cache.astuce ~= nil and self.cache.astuce ~= "" end
		if self.z.avarie then self.z.avarie.Visible = self.cache.avarie ~= nil end
		self:Legende(self.cache.legende)
		self:EtatReseau(self.cache.etat)
		self:VueEnergie(self.cache.vue)
		return
	end
	local t = K.new("Frame", { Name = "Transition", BackgroundTransparency = 1, Size = v2(W, H), ZIndex = 10 }, self.ecran)
	local bloc = K.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = v2(W / 2, H * 0.4), Size = v2(W, u(140)) }, t)
	liste(bloc, Enum.FillDirection.Vertical, u(10), Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	local ti = texte(bloc, titre, u(52), T.orp, P_G, { Size = v2(W, u(60)), TextTransparency = 1, ZIndex = 11 })
	local so = texte(bloc, sous or "", u(19), T.texte, P_N, { Size = v2(W, u(26)), LayoutOrder = 2, TextTransparency = 1, ZIndex = 11 })
	TweenService:Create(ti, TweenInfo.new(0.6), { TextTransparency = 0 }):Play()
	TweenService:Create(so, TweenInfo.new(0.8), { TextTransparency = 0.1 }):Play()
	-- passer (une fois) et "toujours passer" (memorise pour la session)
	local r = K.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = v2(W / 2, H - u(40)), Size = v2(W, u(56)) }, t)
	liste(r, Enum.FillDirection.Horizontal, u(14), Enum.HorizontalAlignment.Center)
	local p = self:bouton(r, "passer", { Size = v2(0, self:ut(52)), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2 })
	marge(p, u(22))
	liste(p, Enum.FillDirection.Horizontal, u(8))
	texte(p, "Passer", u(17), T.texte, P_G, { Size = v2(0, u(22)), AutomaticSize = Enum.AutomaticSize.X })
	icone(p, "passer", u(18), T.azurp, { LayoutOrder = 2 })
	local ch = self:chip("passer")
	if ch and self.appareil ~= "tactile" then texte(p, ch, u(11), T.doux, P_G, { Size = v2(0, u(16)), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 3 }) end
	local tp = self:bouton(r, "toujoursPasser", { Size = v2(0, self:ut(52)), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1 })
	marge(tp, u(18))
	liste(tp, Enum.FillDirection.Horizontal, u(8))
	icone(tp, toujoursPasser and "ok" or "simple", u(16), T.doux)
	texte(tp, "Ne plus afficher l'introduction", u(14), T.doux, P_N, { Size = v2(0, u(20)), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2 })
	self.transition = t
end

function I:Detruire()
	self.detruit = true
	if self.pulsation then self.pulsation:Cancel() end
	if self.ecran then self.ecran:Destroy() end
end

return I
