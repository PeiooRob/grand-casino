-- AzureNetworkClient.Regles : regles completes et presentations des mecaniques avancees (etape 8, 14/12/2026, D-64).
-- Affichage seulement : aucune regle, aucun calcul, aucune donnee du serveur ni du profil n'est touchee.
--   * Panneau "Toutes les regles" : touche H, ligne de la legende, cartes du tutoriel. Facultatif, non bloquant :
--     la partie continue derriere (le chronometre aussi en Expert et Hyper).
--   * Presentation courte a la decouverte (echangeurs, pertes d'energie, noeuds instables, avaries), une fois par session
--     de jeu (memoire de session AN.introVues, sans sauvegarde) :
--       Normal / Avance : petite carte non bloquante (Compris / Toutes les regles), qui s'efface des la premiere selection ;
--       Expert / Hyper  : simple bandeau discret qui disparait seul (le temps compte : rien n'arrete le joueur).
--   * (15/12/2026, D-66) R.Autonome : le meme panneau, hors partie, pour le bouton RÈGLES du menu commun.
local TweenService = game:GetService("TweenService")
local AP = script.Parent.Parent
local K = require(AP:WaitForChild("InterfaceLuxe"))
local CFG = require(AP:WaitForChild("AzureNetworkConfig"))
local I = require(script.Parent:WaitForChild("Interface"))
local Ai = require(script.Parent:WaitForChild("Aides"))

local R = {}
local T = I.T
local RGB = Color3.fromRGB
local function v2(x, y) return UDim2.fromOffset(x, y) end
local MONT = "rbxasset://fonts/families/Montserrat.json"
local P_N = Font.new(MONT, Enum.FontWeight.Medium)
local P_G = Font.new(MONT, Enum.FontWeight.SemiBold)
local P_B = Font.new(MONT, Enum.FontWeight.Bold)

local function texte(parent, txt, taille, couleur, police, props)
	local t = K.new("TextLabel", { BackgroundTransparency = 1, Text = txt or "", TextSize = math.floor(taille + 0.5), FontFace = police or P_N,
		TextColor3 = couleur or T.texte, RichText = true, Size = v2(10, taille + 6) }, parent)
	t:SetAttribute("APTaille", t.TextSize)
	for k, v in pairs(props or {}) do t[k] = v end
	return t
end
local function verre(parent, props, rayon)
	local f = K.new("Frame", { BackgroundColor3 = T.nuit, BackgroundTransparency = 0.06, BorderSizePixel = 0, Active = true }, parent)
	K.new("UICorner", { CornerRadius = UDim.new(0, rayon or 16) }, f)
	K.new("UIStroke", { Color = T.filet, Transparency = 0.45, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f)
	K.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(RGB(22, 36, 78), RGB(6, 10, 26)) }, f)
	for k, v in pairs(props or {}) do f[k] = v end
	return f
end
local function liste(parent, sens, ecart, alignH, alignV)
	return K.new("UIListLayout", { FillDirection = sens or Enum.FillDirection.Vertical, Padding = UDim.new(0, ecart or 0),
		SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = alignH or Enum.HorizontalAlignment.Left,
		VerticalAlignment = alignV or Enum.VerticalAlignment.Top }, parent)
end
local function marge(parent, g, d, h, b)
	return K.new("UIPadding", { PaddingLeft = UDim.new(0, g), PaddingRight = UDim.new(0, d or g), PaddingTop = UDim.new(0, h or 0), PaddingBottom = UDim.new(0, b or h or 0) }, parent)
end

-- ================= texte des regles (conforme a AzureNetworkLogique et a AzureNetworkConfig) =================
local RG = CFG.REGLAGES or {}
local function mmss(t) t = math.floor(t or 0) return string.format("%d min", t // 60) end
R.SECTIONS = {
	{ "OBJECTIF", {
		{ nil, "Rétablir le réseau : <b>chaque phare doit recevoir exactement sa demande</b>, ni moins, ni plus." },
		{ nil, "Quand le réseau est prêt, activez-le : le serveur vérifie le réseau." } } },
	{ "LES ÉLÉMENTS", {
		{ "G", "<b>Générateur</b> : produit l'énergie. <b>Il peut conserver de l'énergie inutilisée.</b>" },
		{ "R", "<b>Relais</b> : transporte. <b>Toute énergie reçue doit être redistribuée.</b> Tous les relais ne sont pas obligatoires." },
		{ "P", "<b>Phare</b> : reçoit exactement sa demande." },
		{ "U", "<b>Nœud instable</b> : transporte comme un relais, sans dépasser son débit maximum." },
		{ "X", "<b>Échangeur</b> : deux conduits s'y croisent, l'un dessus, l'autre dessous." },
		{ "F", "<b>Faille</b> : infranchissable." } } },
	{ "LES CONDUITS", {
		{ nil, "Un conduit relie deux éléments alignés (même rangée ou même colonne) ; il s'arrête au premier élément rencontré." },
		{ nil, "<b>Simple</b> : porte 1. <b>Double</b> : porte 2." },
		{ nil, "<b>Coût = longueur × capacité</b> (en cases). Sur certaines cartes, le matériel est limité." },
		{ nil, "<b>Retirer un conduit permet de récupérer le matériel correspondant.</b> « Annuler » revient en arrière." },
		{ nil, "Deux conduits ne se croisent jamais, sauf sur un échangeur." },
		{ nil, "Le sens est imposé au départ d'un générateur et à l'arrivée d'un phare ; entre deux relais, il peut être inversé." },
		{ nil, "Un conduit par côté : 4 au plus par élément ; certains relais en acceptent moins (losanges du badge)." } } },
	{ "CIRCULATION", {
		{ nil, "L'énergie part des générateurs. Quand elle manque, un élément sert ses conduits dans l'ordre nord, est, sud, ouest." },
		{ nil, "Le réseau ne doit pas former de boucle." } } },
	{ "MÉCANIQUES AVANCÉES", {
		{ "X", "<b>Échangeurs</b> (dès Avancé) : seul endroit où deux conduits peuvent se croiser." },
		{ nil, "<b>Pertes d'énergie</b> (Expert et Hyper) : un conduit de 4 cases ou plus perd 1 en route." },
		{ "U", "<b>Nœuds instables</b> (Expert et Hyper) : jamais plus que leur débit maximum." },
		{ nil, "<b>Avaries</b> (Hyper) : trois phases ; avant chaque phase, une avarie est annoncée (faille, demande accrue, générateur affaibli ou nouveau phare). "
			.. tostring(RG.QUOTA or 3) .. " modifications par phase, " .. mmss(RG.LIMITE_HYPER or 720) .. " en tout." } } },
	{ "AIDES ET DIFFICULTÉS", {
		{ nil, "Le diagnostic dit ce qui empêche l'activation, jamais la solution. Légende, vue énergie et réglage des aides n'ont aucun effet sur le score." },
		{ nil, "Normal et Avancé : sans chronomètre. Expert : le temps compte dans le score. Hyper : temps limité." } } },
}

-- presentations courtes des mecaniques (a la decouverte)
R.INTROS = {
	X = { "ÉCHANGEURS", "Deux conduits peuvent s'y croiser : l'un passe dessus, l'autre dessous. Ailleurs, les conduits ne se croisent jamais." },
	pertes = { "PERTES D'ÉNERGIE", "Un conduit de 4 cases ou plus perd 1 en route : l'arrivée vaut sa capacité moins 1." },
	U = { "NŒUDS INSTABLES", "Ils transportent comme un relais, sans jamais dépasser leur débit maximum (indiqué sur le badge)." },
	avaries = { "AVARIES", "Une avarie par phase, annoncée à l'avance en haut à gauche. " .. tostring(RG.QUOTA or 3) .. " modifications par phase." },
}
R.ORDRE_INTROS = { "X", "pertes", "U", "avaries" }

-- petite forme de role (meme dessin que la legende)
local function formeRole(parent, t, taille)
	local f = K.new("Frame", { BackgroundTransparency = 1, Size = v2(taille, taille) }, parent)
	local fo = Ai.FORMES and Ai.FORMES[t]
	if fo then
		Ai.Picto(f, fo.plein, Ai.C.nuit, { ZIndex = 1 })
		Ai.Picto(f, fo.contour or "rond_contour", fo.coul, { ZIndex = 2 })
		Ai.Picto(f, fo.picto, fo.pictoCoul, { Size = UDim2.fromScale(0.56, 0.56), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 3 })
	else
		Ai.Picto(f, (t == "X") and "echangeur" or "faille", T.doux)
	end
	return f
end

local function chip(an, nom)
	local ui = an.ui
	if not ui or ui.appareil ~= "clavier" then return nil end
	return ({ regles = "H" })[nom]
end

-- ================= panneau des regles =================
function R.Ouvert(an) return an.regles ~= nil and an.regles.ouvert == true end

function R.Construire(an)
	local st = an.regles
	if not st then return end
	if st.cadre then st.cadre:Destroy(); st.cadre = nil end
	local ui = an.ui
	if not st.ouvert or not ui or not ui.ecran then return end
	local u, W, H = ui.u, ui.W, ui.H
	local barres = ui.mode == "barres"
	local larg = barres and math.min(u(470), W * 0.42) or math.min(u(440), W * 0.52)
	local haut = barres and u(112) or ui.pad
	local bas = barres and (H - u(24) - u(86) - u(14)) or (H - ui.pad)
	local f = verre(ui.ecran, { Name = "ReglesPanneau", AnchorPoint = Vector2.new(1, 0), Position = v2(W - (barres and u(26) or ui.pad), haut),
		Size = v2(larg, bas - haut), ZIndex = 6 }, u(20))
	st.cadre = f
	local tete = K.new("Frame", { BackgroundTransparency = 1, Position = v2(u(20), u(14)), Size = v2(larg - u(40), ui:ut(44)) }, f)
	texte(tete, "RÈGLES D'AZURE NETWORK", u(17), T.orp, P_B, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = v2(larg - u(120), u(24)),
		TextXAlignment = Enum.TextXAlignment.Left })
	local fermer = ui:bouton(tete, "reglesFermer", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = v2(0, ui:ut(44)), AutomaticSize = Enum.AutomaticSize.X })
	marge(fermer, u(12))
	liste(fermer, Enum.FillDirection.Horizontal, u(6), nil, Enum.VerticalAlignment.Center)
	I.Icone(fermer, "retirer", u(15), T.doux)
	local ch = chip(an, "regles")
	texte(fermer, "Fermer" .. (ch and ("  " .. ch) or ""), u(13), T.doux, P_G, { Size = v2(0, u(18)), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2 })
	local sc = K.new("ScrollingFrame", { Name = "Defilement", BackgroundTransparency = 1, BorderSizePixel = 0, Position = v2(0, u(14) + ui:ut(44) + u(6)),
		Size = UDim2.new(1, 0, 1, -(u(14) + ui:ut(44) + u(14))), CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = u(5), ScrollBarImageColor3 = T.filet, Active = true }, f)
	marge(sc, u(20), u(22), u(2), u(14))
	liste(sc, Enum.FillDirection.Vertical, u(7))
	local li = larg - u(48)
	local ts = u(barres and 14 or 14)
	local ordre = 0
	for _, s in ipairs(R.SECTIONS) do
		ordre += 1
		texte(sc, s[1], u(13), T.orp, P_B, { Size = v2(li, u(26)), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Bottom, LayoutOrder = ordre })
		for _, l in ipairs(s[2]) do
			ordre += 1
			local row = K.new("Frame", { BackgroundTransparency = 1, Size = v2(li, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = ordre }, sc)
			local dec = u(22)
			if l[1] then formeRole(row, l[1], u(20)).Position = v2(0, u(1)); dec = u(30)
			else
				local p = K.new("Frame", { BorderSizePixel = 0, BackgroundColor3 = T.azur, Position = v2(u(6), u(8)), Size = v2(u(6), u(6)), Rotation = 45 }, row)
				local _ = p
			end
			texte(row, l[2], ts, T.texte, P_N, { Position = v2(dec, 0), Size = v2(li - dec, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left })
		end
	end
	I.Pop(f, 1.03)
end

function R.Basculer(an)
	an.regles = an.regles or {}
	an.regles.ouvert = not an.regles.ouvert
	K.son(an.SONS.selection, 0.18, an.regles.ouvert and 1.1 or 0.9)
	R.Construire(an)
end
function R.Fermer(an)
	if not R.Ouvert(an) then return end
	an.regles.ouvert = false
	R.Construire(an)
end

-- ================= panneau autonome (menu commun, 15/12/2026, D-66) =================
-- Bouton RÈGLES du menu commun (option CONFIG.BOUTON_REGLES) : memes textes que le panneau de partie, sans moteur.
-- parent = racine 1920 x 1080 du client commun (mise a l'echelle par son UIScale). Affichage seulement.
-- Sur petit ecran (echelle < 0,55 : telephone), textes et panneau agrandis.
function R.Autonome(parent, appareil, fermer)
	local k = (parent.AbsoluteSize.Y > 0) and (parent.AbsoluteSize.Y / 1080) or 1
	local grand = k < 0.55
	local W, H = grand and 1640 or 1180, grand and 1010 or 900
	local ts, tt, tsec = grand and 31 or 22, grand and 40 or 32, grand and 27 or 19
	local voile = K.new("TextButton", { Name = "ReglesMenu", Text = "", AutoButtonColor = false, BackgroundColor3 = RGB(2, 4, 12), BackgroundTransparency = 0.3,
		BorderSizePixel = 0, Size = v2(1920, 1080), ZIndex = 50, Selectable = false }, parent)
	local f = verre(voile, { Name = "Panneau", AnchorPoint = Vector2.new(0.5, 0.5), Position = v2(960, 540), Size = v2(W, H) }, 24)
	f.BackgroundTransparency = 0.03
	local tete = K.new("Frame", { BackgroundTransparency = 1, Position = v2(40, 22), Size = v2(W - 80, grand and 70 or 60) }, f)
	texte(tete, "RÈGLES D'AZURE NETWORK", tt, T.orp, P_B, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = v2(W - 420, tt + 6),
		TextXAlignment = Enum.TextXAlignment.Left })
	local libFermer = (appareil == "manette") and "Fermer   B" or ((appareil == "tactile") and "Fermer" or "Fermer   Retour arrière")
	local bf = K.new("TextButton", { Name = "Fermer", Text = "", AutoButtonColor = true, BackgroundColor3 = T.nuit, BackgroundTransparency = 0.1, BorderSizePixel = 0,
		AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = v2(0, grand and 70 or 56), AutomaticSize = Enum.AutomaticSize.X }, tete)
	K.new("UICorner", { CornerRadius = UDim.new(0, 14) }, bf)
	K.new("UIStroke", { Color = T.filet, Transparency = 0.3, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, bf)
	marge(bf, 22)
	liste(bf, Enum.FillDirection.Horizontal, 10, nil, Enum.VerticalAlignment.Center)
	I.Icone(bf, "retirer", grand and 26 or 20, T.doux)
	texte(bf, libFermer, grand and 26 or 20, T.texte, P_G, { Size = v2(0, (grand and 26 or 20) + 6), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2 })
	local hautTete = 22 + (grand and 70 or 60) + 10
	K.new("Frame", { BorderSizePixel = 0, BackgroundColor3 = T.filet, BackgroundTransparency = 0.5, Position = v2(40, hautTete), Size = v2(W - 80, 1) }, f)
	local sc = K.new("ScrollingFrame", { Name = "Defilement", BackgroundTransparency = 1, BorderSizePixel = 0, Position = v2(0, hautTete + 8),
		Size = UDim2.new(1, 0, 1, -(hautTete + 8 + 24)), CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = grand and 12 or 8, ScrollBarImageColor3 = T.filet, Active = true, Selectable = false }, f)
	marge(sc, 40, 48, 4, 20)
	liste(sc, Enum.FillDirection.Vertical, grand and 12 or 9)
	local li = W - 88
	local ordre = 0
	for _, s in ipairs(R.SECTIONS) do
		ordre += 1
		texte(sc, s[1], tsec, T.orp, P_B, { Size = v2(li, tsec + 20), TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Bottom, LayoutOrder = ordre })
		for _, l in ipairs(s[2]) do
			ordre += 1
			local row = K.new("Frame", { BackgroundTransparency = 1, Size = v2(li, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = ordre }, sc)
			local dec = math.floor(ts * 1.4)
			if l[1] then formeRole(row, l[1], math.floor(ts * 1.15)).Position = v2(0, 0); dec = math.floor(ts * 1.6)
			else K.new("Frame", { BorderSizePixel = 0, BackgroundColor3 = T.azur, Position = v2(math.floor(ts * 0.3), math.floor(ts * 0.42)), Size = v2(math.floor(ts * 0.3), math.floor(ts * 0.3)), Rotation = 45 }, row) end
			texte(row, l[2], ts, T.texte, P_N, { Position = v2(dec, 0), Size = v2(li - dec, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left })
		end
	end
	I.Pop(f, 1.03)
	local h = { cadre = voile, bouton = bf, defilement = sc }
	local ferme = false
	local function demander() if not ferme and fermer then fermer() end end
	voile.MouseButton1Click:Connect(demander) -- appui hors du panneau
	bf.MouseButton1Click:Connect(demander)
	function h.Fermer()
		if ferme then return end
		ferme = true
		if voile.Parent then voile:Destroy() end
	end
	function h.Defiler(sens)
		local maxY = math.max(0, sc.AbsoluteCanvasSize.Y - sc.AbsoluteWindowSize.Y)
		local pas = sc.AbsoluteWindowSize.Y * 0.4
		sc.CanvasPosition = Vector2.new(0, math.clamp(sc.CanvasPosition.Y + sens * pas, 0, maxY))
	end
	return h
end

-- ================= presentations a la decouverte =================
-- mecaniques presentes sur la carte qui n'ont pas encore ete presentees dans cette session de jeu
function R.Nouvelles(an)
	local types, res = {}, {}
	for _, e in pairs(an.carte and an.carte.cases or {}) do types[e.t] = true end
	local present = { X = types.X, U = types.U, pertes = an.carte and an.carte.pertes, avaries = an.hyper }
	local vues = an.introVues or {}
	for _, m in ipairs(R.ORDRE_INTROS) do if present[m] and not vues[m] then table.insert(res, m) end end
	return res
end

function R.Intro(an)
	local mecas = R.Nouvelles(an)
	if #mecas == 0 then return end
	for _, m in ipairs(mecas) do an.introVues[m] = true end
	an.intro = { mecas = mecas, discret = (an.diff or 1) >= 3, t0 = os.clock() }
	R.ConstruireIntro(an)
end

-- (8 finalisation, 15/12/2026, B-60) Hyper : la carte "Prochaine avarie" occupe la place du bandeau discret
-- (sous le titre, a gauche). Le bandeau se pose alors juste SOUS cette carte (hauteur reelle, connue apres mise en page).
local function hautBandeau(an)
	local ui = an.ui
	local y = ui.hautGauche + ui.u(64)
	local c = ui.z and ui.z.avarie
	if c and c.Visible and c.Parent and ui.ecran and ui.ecran.AbsoluteSize.Y > 0 then
		local k = ui.ecran.AbsoluteSize.Y / ui.H -- pixels reels par unite de l'interface
		if c.AbsoluteSize.Y > 0 then y = math.max(y, c.Position.Y.Offset + c.AbsoluteSize.Y / k + ui.u(10)) end
	end
	return y
end
-- (15/12/2026, B-61) telephone (mode "colonnes") : le bandeau se pose dans la colonne de gauche, sous les compteurs
-- et sous la carte "Prochaine avarie" (avant : au centre, sur la colonne de compteurs et la premiere rangee de badges)
local function hautColonne(an)
	local ui = an.ui
	local col = ui.z and ui.z.colonneG
	local y = col and (col.Position.Y.Offset + col.Size.Y.Offset + ui.u(8)) or (ui.pad + ui.u(64))
	local c = ui.z and ui.z.avarie
	if c and c.Visible and c.Parent and ui.ecran and ui.ecran.AbsoluteSize.Y > 0 and c.AbsoluteSize.Y > 0 then
		local k = ui.ecran.AbsoluteSize.Y / ui.H
		y = math.max(y, c.Position.Y.Offset + c.AbsoluteSize.Y / k + ui.u(10))
	end
	return y
end

function R.ConstruireIntro(an)
	local st = an.intro
	if not st then return end
	if st.cadre then st.cadre:Destroy(); st.cadre = nil end
	local ui = an.ui
	if st.ferme or not ui or not ui.ecran then return end
	local u, W = ui.u, ui.W
	local barres = ui.mode == "barres"
	if st.discret then
		-- Expert / Hyper : bandeau discret en haut, qui ne capte aucun appui et disparait seul
		local noms = {}
		-- string.lower ignore les lettres accentuees et les ligatures : É et Œ convertis a part (B-61 : « nŒuds »)
		for _, m in ipairs(st.mecas) do table.insert(noms, (string.gsub((string.gsub(string.lower(R.INTROS[m][1]), "É", "é")), "Œ", "œ"))) end
		local ch = chip(an, "regles")
		local txt = "Nouveau : " .. table.concat(noms, ", ") .. (ch and ("   ·   " .. ch .. " : toutes les règles") or "   ·   légende : toutes les règles")
		local f
		if barres then
			-- PC, tablette : sous le titre, a gauche (au-dessus de la grille, les badges de la premiere rangee restent lisibles)
			local larg = u(352)
			f = verre(ui.ecran, { Name = "IntroMecanique", Position = v2(ui.pad, hautBandeau(an)), Size = v2(larg, 0), AutomaticSize = Enum.AutomaticSize.Y,
				Active = false, ZIndex = 4 }, u(18))
			f.BackgroundTransparency = 0.18
			marge(f, u(16), u(16), u(10), u(10))
			liste(f, Enum.FillDirection.Horizontal, u(10), nil, Enum.VerticalAlignment.Center)
			Ai.Picto(f, "aide", T.orp, { Size = v2(u(18), u(18)) })
			texte(f, txt, u(14), T.texte, P_G, { Size = v2(larg - u(32) - u(28), 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2 })
		else
			-- ~~au centre, en haut (W / 2, pad + 64), largeur libre~~ (B-61) colonne de gauche, texte replie a sa largeur
			local col = ui.z and ui.z.colonneG
			local larg = col and col.Size.X.Offset or u(240)
			f = verre(ui.ecran, { Name = "IntroMecanique", Position = v2(ui.pad, hautColonne(an)), Size = v2(larg, 0), AutomaticSize = Enum.AutomaticSize.Y,
				Active = false, ZIndex = 4 }, u(16))
			f.BackgroundTransparency = 0.18
			marge(f, u(12), u(12), u(8), u(8))
			liste(f, Enum.FillDirection.Horizontal, u(8), nil, Enum.VerticalAlignment.Center)
			Ai.Picto(f, "aide", T.orp, { Size = v2(u(16), u(16)) })
			texte(f, txt, u(13), T.texte, P_G, { Size = v2(larg - u(24) - u(24), 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2 })
		end
		st.cadre = f
		return
	end
	-- Normal / Avance : petite carte a gauche (n'arrete rien ; s'efface a la premiere selection)
	local larg = barres and u(352) or u(240)
	local y = barres and (ui.hautGauche + u(64)) or ((ui.z.colonneG and ui.z.colonneG.Position.Y.Offset or u(80)) + u(52) + u(10)) -- Normal / Avance : une rangee de compteurs
	local f = verre(ui.ecran, { Name = "IntroMecanique", Position = v2(ui.pad, y), Size = v2(larg, 0), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 3 }, u(18))
	marge(f, u(18), u(18), u(14), u(16))
	liste(f, Enum.FillDirection.Vertical, u(8))
	local li = larg - u(36)
	texte(f, "NOUVEAU", u(12), T.orp, P_B, { Size = v2(li, u(16)), TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 1 })
	local ordre = 1
	for _, m in ipairs(st.mecas) do
		ordre += 1
		local d = R.INTROS[m]
		texte(f, "<b>" .. d[1] .. "</b>", u(15), T.texte, P_G, { Size = v2(li, u(20)), TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = ordre })
		ordre += 1
		texte(f, d[2], u(14), T.doux, P_N, { Size = v2(li, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = ordre })
	end
	local r = K.new("Frame", { BackgroundTransparency = 1, Size = v2(li, ui:ut(40)), LayoutOrder = 50 }, f)
	liste(r, Enum.FillDirection.Horizontal, u(8), nil, Enum.VerticalAlignment.Center)
	for k, b in ipairs({ { "introCompris", "Compris" }, { "introRegles", "Toutes les règles" } }) do
		local bt = ui:bouton(r, b[1], { LayoutOrder = k, Size = v2(0, ui:ut(40)), AutomaticSize = Enum.AutomaticSize.X })
		marge(bt, u(12))
		local ch = (k == 2) and chip(an, "regles")
		texte(bt, b[2] .. (ch and ("  " .. ch) or ""), u(13), T.texte, P_G, { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X })
	end
	st.cadre = f
	I.Pop(f, 1.04)
end

function R.FermerIntro(an)
	local st = an.intro
	if not st or st.ferme then return end
	st.ferme = true
	local c = st.cadre
	st.cadre = nil
	if c and c.Parent then
		TweenService:Create(c, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
		for _, x in ipairs(c:GetDescendants()) do
			if x:IsA("TextLabel") then TweenService:Create(x, TweenInfo.new(0.25), { TextTransparency = 1 }):Play()
			elseif x:IsA("ImageLabel") then TweenService:Create(x, TweenInfo.new(0.25), { ImageTransparency = 1 }):Play()
			elseif x:IsA("UIStroke") then TweenService:Create(x, TweenInfo.new(0.25), { Transparency = 1 }):Play() end
		end
		task.delay(0.3, function() if c.Parent then c:Destroy() end end)
	end
end

-- toutes les 0,1 s : la carte s'efface a la premiere selection ; le bandeau discret apres 8 s
function R.Maj(an)
	local st = an.intro
	if not st or st.ferme then return end
	if st.discret then
		if os.clock() - st.t0 > 8 then R.FermerIntro(an) return end
		-- (B-60) suit la carte d'avarie (apparition ou changement de taille apres la construction du bandeau)
		local f = st.cadre
		if f and f.Parent and an.ui then
			local y = (an.ui.mode == "barres") and hautBandeau(an) or hautColonne(an) -- (B-61) les deux modes
			if math.abs(f.Position.Y.Offset - y) > 0.5 then f.Position = v2(f.Position.X.Offset, y) end
		end
	elseif an.sel or an.selLien or (an.poses or 0) > 0 or an.fini then
		R.FermerIntro(an)
	end
end

-- apres une reconstruction de l'interface (changement d'ecran ou d'appareil)
function R.Disposer(an)
	if an.regles and an.regles.ouvert then R.Construire(an) end
	if an.intro and not an.intro.ferme then R.ConstruireIntro(an) end
end

return R
