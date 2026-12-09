-- ClientCartes : interface des jeux de cartes (Huit americain, Rami). Noir, vert tapis et or.
-- Le client affiche ce que le serveur envoie et n'envoie que des intentions : le serveur valide tout.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local PPS = game:GetService("ProximityPromptService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local remotes = RS:WaitForChild("CartesRemotes")
local Update = remotes:WaitForChild("CartesUpdate")
local Action = remotes:WaitForChild("CartesAction")

local GOLD = Color3.fromRGB(212, 175, 55)
local BLACK = Color3.fromRGB(14, 14, 18)
local TAPIS = Color3.fromRGB(10, 36, 26)
local DARK = Color3.fromRGB(26, 52, 40)
local WHITE = Color3.fromRGB(242, 238, 228)
local GRAY = Color3.fromRGB(170, 168, 160)
local GREEN = Color3.fromRGB(60, 180, 100)
local RED = Color3.fromRGB(190, 50, 60)
local IVOIRE = Color3.fromRGB(246, 243, 233)
local ROUGE = Color3.fromRGB(198, 32, 44)
local NOIR = Color3.fromRGB(22, 22, 28)
local SYM = { "♠", "♥", "♦", "♣" }
local RANGS = { "A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "V", "D", "R" }
local function rang(c) return (c - 1) % 13 + 1 end
local function couleur(c) return (c - 1) // 13 + 1 end
local function rouge(c) local s = couleur(c); return s == 2 or s == 3 end

local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end
local function round(o, r) make("UICorner", { CornerRadius = UDim.new(r or 0.12, 0) }, o) end
local function stroke(o, color, th) return make("UIStroke", { Color = color or GOLD, Thickness = th or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o) end
local function label(parent, text, props)
	local l = make("TextLabel", { Text = text, Font = Enum.Font.GothamBold, TextScaled = true, TextColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0 }, parent)
	for k, v in pairs(props or {}) do l[k] = v end
	return l
end
local function button(parent, text, props, cb)
	local b = make("TextButton", { Text = text, Font = Enum.Font.GothamBold, TextScaled = true, TextColor3 = BLACK, BackgroundColor3 = GOLD, AutoButtonColor = true, BorderSizePixel = 0 }, parent)
	for k, v in pairs(props or {}) do b[k] = v end
	round(b)
	if cb then b.Activated:Connect(cb) end
	return b
end
local function vider(f) for _, c in ipairs(f:GetChildren()) do c:Destroy() end end

-- ===== Fenetre =====
local gui = make("ScreenGui", { Name = "CartesGui", ResetOnSpawn = false, IgnoreGuiInset = true, Enabled = false, DisplayOrder = 55, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, player:WaitForChild("PlayerGui"))
make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35, BorderSizePixel = 0, Active = true }, gui)
local win = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.92, 0.92), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, gui)
make("UIAspectRatioConstraint", { AspectRatio = 1.6 }, win)
make("UISizeConstraint", { MaxSize = Vector2.new(1150, 720) }, win)
round(win, 0.03); stroke(win, GOLD, 3)
make("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(20, 78, 54), Color3.fromRGB(8, 38, 28)), Rotation = 90 }, win)
local titreL = label(win, "", { Size = UDim2.fromScale(0.74, 0.08), Position = UDim2.fromScale(0.13, 0.012), Font = Enum.Font.Fondamento, TextColor3 = GOLD })
local regleL = label(win, "", { Size = UDim2.fromScale(0.94, 0.07), Position = UDim2.fromScale(0.03, 0.092), Font = Enum.Font.Gotham, TextColor3 = GRAY })
local actif = false
button(win, "X", { Size = UDim2.fromScale(0.06, 0.075), Position = UDim2.fromScale(0.925, 0.012), BackgroundColor3 = RED, TextColor3 = WHITE }, function()
	if actif then Action:FireServer("quit") else gui.Enabled = false; PPS.Enabled = true end
end)
local content = make("Frame", { Size = UDim2.fromScale(0.94, 0.8), Position = UDim2.fromScale(0.03, 0.17), BackgroundTransparency = 1 }, win)
local toastL = label(win, "", { Size = UDim2.fromScale(0.6, 0.045), Position = UDim2.fromScale(0.2, 0.952), TextColor3 = Color3.fromRGB(255, 214, 140), Font = Enum.Font.GothamBold, Visible = false, ZIndex = 60 })
local toastId = 0
local function toast(txt)
	toastId += 1
	local mon = toastId
	toastL.Text = txt; toastL.Visible = true
	task.delay(2.2, function() if toastId == mon then toastL.Visible = false end end)
end
local MESSAGES = {
	pas_ton_tour = "Ce n'est pas votre tour.",
	coup_possible = "Vous avez une carte jouable : pas de pioche.",
	trop_de_points = "Vos cartes isolées valent plus de 10 points.",
	couleur_requise = "Choisissez une couleur pour le 8.",
	carte_inconnue = "Cette carte n'est plus dans votre main.",
	trop_rapide = "Doucement !",
}

-- ===== Elements du plateau =====
local function hauteurCarte(parent, taille)
	local frac = (typeof(taille) == "UDim2") and taille.Y.Scale or 1
	local h = math.floor(parent.AbsoluteSize.Y * frac)
	if h < 24 then h = 24 end
	return h
end
local function creerCarte(parent, id, opts)
	opts = opts or {}
	local h = hauteurCarte(parent, opts.taille)
	local b = make("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = opts.fond or IVOIRE, BorderSizePixel = 0, Size = UDim2.fromOffset(math.floor(h * 0.7), h), LayoutOrder = opts.ordre or 0 }, parent)
	round(b, 0.09)
	stroke(b, opts.contour or Color3.fromRGB(70, 70, 76), opts.epaisseur or 1.5)
	local col = rouge(id) and ROUGE or NOIR
	label(b, RANGS[rang(id)], { Size = UDim2.fromScale(0.6, 0.28), Position = UDim2.fromScale(0.07, 0.03), TextColor3 = col, TextXAlignment = Enum.TextXAlignment.Left })
	label(b, SYM[couleur(id)], { Size = UDim2.fromScale(0.3, 0.22), Position = UDim2.fromScale(0.66, 0.04), TextColor3 = col })
	label(b, SYM[couleur(id)], { Size = UDim2.fromScale(0.78, 0.46), Position = UDim2.fromScale(0.11, 0.42), TextColor3 = col })
	return b
end
local function creerDos(parent, taille, ordre, texte)
	local h = hauteurCarte(parent, taille)
	local b = make("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.fromRGB(110, 14, 34), BorderSizePixel = 0, Size = UDim2.fromOffset(math.floor(h * 0.7), h), LayoutOrder = ordre or 0 }, parent)
	round(b, 0.09); stroke(b, GOLD, 2)
	local in2 = make("Frame", { Size = UDim2.fromScale(0.78, 0.84), Position = UDim2.fromScale(0.11, 0.08), BackgroundTransparency = 1 }, b)
	stroke(in2, Color3.fromRGB(160, 130, 40), 1.5); round(in2, 0.08)
	label(b, texte or "GC", { Size = UDim2.fromScale(0.6, 0.3), Position = UDim2.fromScale(0.2, 0.35), TextColor3 = GOLD, Font = Enum.Font.Fondamento })
	return b
end

local cur, jeuCourant, board = nil, nil, nil
local poseMode, dernierClic = false, 0
local choixCouleurFrame = nil

local function clicOK() if os.clock() - dernierClic < 0.15 then return false end dernierClic = os.clock(); return true end

local function ouvrirChoixCouleur(id)
	if choixCouleurFrame then choixCouleurFrame:Destroy() end
	local f = make("Frame", { Size = UDim2.fromScale(0.5, 0.42), Position = UDim2.fromScale(0.25, 0.28), BackgroundColor3 = Color3.fromRGB(8, 26, 18), BorderSizePixel = 0, ZIndex = 40 }, win)
	round(f, 0.06); stroke(f, GOLD, 3)
	choixCouleurFrame = f
	label(f, "Choisissez la nouvelle couleur", { Size = UDim2.fromScale(0.9, 0.2), Position = UDim2.fromScale(0.05, 0.05), TextColor3 = GOLD, Font = Enum.Font.Fondamento, ZIndex = 41 })
	for s = 1, 4 do
		local b = button(f, SYM[s], { Size = UDim2.fromScale(0.2, 0.46), Position = UDim2.fromScale(0.06 + (s - 1) * 0.225, 0.34), BackgroundColor3 = IVOIRE, TextColor3 = (s == 2 or s == 3) and ROUGE or NOIR, ZIndex = 41 }, function()
			if not clicOK() then return end
			f:Destroy(); choixCouleurFrame = nil
			Action:FireServer("jouer", id, s)
		end)
	end
	button(f, "Annuler", { Size = UDim2.fromScale(0.3, 0.14), Position = UDim2.fromScale(0.35, 0.83), BackgroundColor3 = Color3.fromRGB(60, 60, 66), TextColor3 = WHITE, ZIndex = 41 }, function() f:Destroy(); choixCouleurFrame = nil end)
end

-- ===== Construction du plateau (une fois par jeu) =====
local function construirePlateau(jeu)
	vider(content)
	if choixCouleurFrame then choixCouleurFrame:Destroy(); choixCouleurFrame = nil end
	local b = {}
	b.oppLabel = label(content, "Ordinateur", { Size = UDim2.fromScale(0.3, 0.075), Position = UDim2.fromScale(0, 0), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = GOLD })
	b.oppRow = make("Frame", { Size = UDim2.fromScale(0.64, 0.18), Position = UDim2.fromScale(0, 0.075), BackgroundTransparency = 1 }, content)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0.006, 0), SortOrder = Enum.SortOrder.LayoutOrder }, b.oppRow)
	-- journal
	local jf = make("Frame", { Size = UDim2.fromScale(0.34, 0.56), Position = UDim2.fromScale(0.66, 0), BackgroundColor3 = Color3.fromRGB(8, 26, 18), BorderSizePixel = 0 }, content)
	round(jf, 0.04); stroke(jf, Color3.fromRGB(120, 98, 30), 2)
	label(jf, "Journal", { Size = UDim2.fromScale(0.9, 0.13), Position = UDim2.fromScale(0.05, 0.02), TextColor3 = GOLD, Font = Enum.Font.Fondamento })
	b.journal = make("TextLabel", { Size = UDim2.fromScale(0.92, 0.82), Position = UDim2.fromScale(0.04, 0.16), BackgroundTransparency = 1, Text = "", Font = Enum.Font.Gotham, TextScaled = true, TextWrapped = true, TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, jf)
	make("UITextSizeConstraint", { MaxTextSize = 22, MinTextSize = 8 }, b.journal)
	-- pioche (dos) + defausse (face)
	b.pileZone = make("Frame", { Size = UDim2.fromScale(0.16, 0.275), Position = UDim2.fromScale(0.04, 0.325), BackgroundTransparency = 1 }, content)
	b.discZone = make("Frame", { Size = UDim2.fromScale(0.16, 0.275), Position = UDim2.fromScale(0.25, 0.325), BackgroundTransparency = 1 }, content)
	b.pileLabel = label(content, "Pioche", { Size = UDim2.fromScale(0.16, 0.05), Position = UDim2.fromScale(0.04, 0.27), TextColor3 = GRAY, Font = Enum.Font.Gotham })
	b.discLabel = label(content, "Défausse", { Size = UDim2.fromScale(0.16, 0.05), Position = UDim2.fromScale(0.25, 0.27), TextColor3 = GRAY, Font = Enum.Font.Gotham })
	-- informations
	b.info = label(content, "", { Size = UDim2.fromScale(0.23, 0.2), Position = UDim2.fromScale(0.42, 0.28), TextWrapped = true, TextColor3 = WHITE, Font = Enum.Font.GothamBold })
	make("UITextSizeConstraint", { MaxTextSize = 26, MinTextSize = 8 }, b.info)
	b.extra = label(content, "", { Size = UDim2.fromScale(0.23, 0.09), Position = UDim2.fromScale(0.42, 0.48), TextWrapped = true, TextColor3 = GOLD })
	make("UITextSizeConstraint", { MaxTextSize = 24, MinTextSize = 8 }, b.extra)
	b.bouton = button(content, "", { Size = UDim2.fromScale(0.23, 0.08), Position = UDim2.fromScale(0.42, 0.545), Visible = false })
	-- main du joueur
	b.mainLabel = label(content, "Votre main", { Size = UDim2.fromScale(0.3, 0.05), Position = UDim2.fromScale(0, 0.615), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = GOLD, Font = Enum.Font.Gotham })
	b.main = make("ScrollingFrame", { Size = UDim2.fromScale(1, 0.34), Position = UDim2.fromScale(0, 0.66), BackgroundColor3 = Color3.fromRGB(8, 26, 18), BorderSizePixel = 0, ScrollBarThickness = 6, ScrollBarImageColor3 = GOLD, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X }, content)
	round(b.main, 0.05)
	make("UIPadding", { PaddingLeft = UDim.new(0.01, 0), PaddingRight = UDim.new(0.01, 0), PaddingTop = UDim.new(0.04, 0), PaddingBottom = UDim.new(0.08, 0) }, b.main)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }, b.main)
	-- ecran de fin
	b.fin = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(6, 20, 14), BackgroundTransparency = 0, Visible = false, ZIndex = 30, BorderSizePixel = 0 }, content)
	round(b.fin, 0.04); stroke(b.fin, GOLD, 3)
	b.finTitre = label(b.fin, "", { Size = UDim2.fromScale(0.9, 0.16), Position = UDim2.fromScale(0.05, 0.03), Font = Enum.Font.Fondamento, ZIndex = 31 })
	b.finDetail = label(b.fin, "", { Size = UDim2.fromScale(0.9, 0.34), Position = UDim2.fromScale(0.05, 0.2), Font = Enum.Font.Gotham, TextWrapped = true, ZIndex = 31, TextColor3 = WHITE })
	make("UITextSizeConstraint", { MaxTextSize = 28, MinTextSize = 8 }, b.finDetail)
	b.finMain = make("ScrollingFrame", { Size = UDim2.fromScale(0.9, 0.24), Position = UDim2.fromScale(0.05, 0.54), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X, ZIndex = 31 }, b.fin)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }, b.finMain)
	button(b.fin, "Rejouer", { Size = UDim2.fromScale(0.3, 0.13), Position = UDim2.fromScale(0.18, 0.84), ZIndex = 32 }, function() if clicOK() then Action:FireServer("rejouer") end end)
	button(b.fin, "Fermer", { Size = UDim2.fromScale(0.3, 0.13), Position = UDim2.fromScale(0.52, 0.84), BackgroundColor3 = Color3.fromRGB(70, 70, 76), TextColor3 = WHITE, ZIndex = 32 }, function() if clicOK() then Action:FireServer("quit") end end)
	return b
end

-- ===== Rendu =====
local function dessinerDos(row, n)
	vider(row)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0.006, 0), SortOrder = Enum.SortOrder.LayoutOrder }, row)
	for i = 1, math.min(n, 12) do creerDos(row, UDim2.fromScale(0, 0.92), i, "") end
	if n > 12 then label(row, "+" .. (n - 12), { Size = UDim2.fromScale(0.07, 0.5), LayoutOrder = 99, TextColor3 = GOLD }) end
end

local function afficherFin(m)
	local r = m.resultat
	board.fin.Visible = true
	vider(board.finMain)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }, board.finMain)
	local lignes = {}
	if r.nul then
		board.finTitre.Text = "Manche nulle"; board.finTitre.TextColor3 = GRAY
		lignes[#lignes + 1] = "Il n'y a plus de cartes à piocher."
	elseif r.gagnant == "joueur" then
		board.finTitre.Text = r.defi and "DÉFI RÉUSSI ×2 !" or "Victoire !"; board.finTitre.TextColor3 = GOLD
	else
		board.finTitre.Text = "Défaite"; board.finTitre.TextColor3 = Color3.fromRGB(230, 120, 120)
	end
	if m.jeu == "huit_americain" then
		if r.gagnant == "joueur" then lignes[#lignes + 1] = ("Il restait %d carte%s à l'ordinateur."):format(r.cartesIA or 0, (r.cartesIA or 0) > 1 and "s" or "")
		elseif not r.nul then lignes[#lignes + 1] = "L'ordinateur a vidé sa main en premier." end
	else
		if not r.nul then
			lignes[#lignes + 1] = ("Vos cartes isolées : %s points · Ordinateur : %s points."):format(tostring(r.pointsJoueur), tostring(r.pointsIA))
			if r.gin then lignes[#lignes + 1] = "GIN : toutes les cartes combinées !" end
			if r.sousCoupe then lignes[#lignes + 1] = "Sous-coupe : l'adversaire avait moins de points." end
		end
		-- cartes de l'ordinateur
		local ordre = 0
		for _, g in ipairs(r.groupesIA or {}) do for _, c in ipairs(g) do ordre += 1; creerCarte(board.finMain, c, { ordre = ordre, contour = GOLD, epaisseur = 2 }) end end
		for _, c in ipairs(r.resteIA or {}) do ordre += 1; creerCarte(board.finMain, c, { ordre = ordre, fond = Color3.fromRGB(205, 200, 190) }) end
	end
	if r.gagnant == "joueur" then
		lignes[#lignes + 1] = ("+%d Crédits  ·  +%d XP"):format(r.credits or 0, r.xp or 0)
		if r.plafond then lignes[#lignes + 1] = "(gains réduits par le rendement horaire)" end
	else
		lignes[#lignes + 1] = "Aucune mise : vous ne perdez rien."
	end
	board.finDetail.Text = table.concat(lignes, "\n")
end

local function rendre(m)
	cur = m
	titreL.Text = m.titre .. (m.defi and "  ·  Défi ×2" or "")
	regleL.Text = (m.jeu == "rami") and "Aucune mise · Combinez suites et brelans, puis posez avec 10 points isolés ou moins." or "Aucune mise · Même couleur ou même rang. 8 = joker, 2 = pioche, Valet = rejouez."
	if jeuCourant ~= m.jeu or not board or not board.main.Parent then board = construirePlateau(m.jeu); jeuCourant = m.jeu end
	if board.main.AbsoluteSize.Y < 10 then game:GetService("RunService").RenderStepped:Wait() end
	board.fin.Visible = false
	local monTour = (m.tour == "joueur") and not m.fini
	if m.phase ~= "defausser" or not monTour then poseMode = false end

	board.oppLabel.Text = ("Ordinateur · %d cartes"):format(m.nbIA)
	dessinerDos(board.oppRow, m.nbIA)
	board.journal.Text = table.concat(m.journal, "\n")

	-- pioche
	vider(board.pileZone)
	local peutPioche
	if m.jeu == "huit_americain" then peutPioche = monTour and m.peutPiocher else peutPioche = monTour and m.phase == "piocher" end
	local dos = creerDos(board.pileZone, UDim2.fromScale(0, 1), 1, tostring(m.pioche))
	if peutPioche then stroke(dos, Color3.fromRGB(255, 240, 150), 4) end
	dos.Activated:Connect(function()
		if not clicOK() then return end
		if not cur or cur.tour ~= "joueur" then toast("Ce n'est pas votre tour."); return end
		if cur.jeu == "huit_americain" then
			if cur.peutPiocher then Action:FireServer("piocher") else toast("Vous avez une carte jouable : pas de pioche.") end
		else
			if cur.phase == "piocher" then Action:FireServer("piocher") else toast("Défaussez une carte pour finir votre tour.") end
		end
	end)
	-- defausse
	vider(board.discZone)
	if m.haut then
		local peutRamasser = (m.jeu == "rami") and monTour and m.phase == "piocher"
		local d = creerCarte(board.discZone, m.haut, { taille = UDim2.fromScale(0, 1), contour = peutRamasser and Color3.fromRGB(255, 240, 150) or Color3.fromRGB(70, 70, 76), epaisseur = peutRamasser and 4 or 1.5 })
		d.Activated:Connect(function()
			if not clicOK() then return end
			if cur and cur.jeu == "rami" then
				if cur.tour == "joueur" and cur.phase == "piocher" then Action:FireServer("ramasser") else toast("Vous ne pouvez pas ramasser maintenant.") end
			end
		end)
	end
	board.discLabel.Text = (m.jeu == "rami") and "Défausse (ramasser)" or "Dernière carte"

	-- informations
	board.bouton.Visible = false
	board.extra.Text = ""
	if m.fini then board.info.Text = ""
	elseif m.tour == "ia" then board.info.Text = "L'ordinateur réfléchit…"
	elseif m.jeu == "huit_americain" then
		if m.aPiocher > 0 then board.info.Text = ("Un 2 ! Jouez un 2 ou piochez %d cartes."):format(m.aPiocher)
		elseif m.peutPiocher then board.info.Text = "Aucune carte jouable : piochez."
		else board.info.Text = "À vous de jouer." end
		if m.imposee then board.extra.Text = "Couleur demandée : " .. SYM[m.imposee]; board.extra.TextColor3 = (m.imposee == 2 or m.imposee == 3) and Color3.fromRGB(255, 120, 120) or WHITE end
	else
		if m.phase == "piocher" then board.info.Text = "Piochez dans la pioche ou ramassez la défausse."
		elseif poseMode then board.info.Text = "Cliquez la carte à défausser pour poser."
		else board.info.Text = "Défaussez une carte (ou posez)." end
		board.extra.Text = ("Cartes isolées : %d pt%s"):format(m.points, m.points > 1 and "s" or "")
		board.extra.TextColor3 = (m.points <= 10) and Color3.fromRGB(120, 230, 150) or GOLD
		if monTour and m.phase == "defausser" and m.apres then
			local possible = false
			for _, e in ipairs(m.apres) do if e[2] <= 10 then possible = true end end
			if possible then
				board.bouton.Visible = true
				board.bouton.Text = poseMode and "Annuler la pose" or "Poser (finir la manche)"
				board.bouton.BackgroundColor3 = poseMode and Color3.fromRGB(190, 90, 70) or Color3.fromRGB(70, 190, 110)
			end
		end
	end

	-- main
	vider(board.main)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center }, board.main)
	local legaux = {}
	for _, c in ipairs(m.legaux or {}) do legaux[c] = true end
	local apres = {}
	for _, e in ipairs(m.apres or {}) do apres[e[1]] = e[2] end
	local groupeDe, finGroupe = {}, {}
	if m.jeu == "rami" then
		for gi, g in ipairs(m.groupes or {}) do for k, c in ipairs(g) do groupeDe[c] = gi; if k == #g then finGroupe[c] = true end end end
	end
	-- taille des cartes : on essaie de tout faire tenir (11 cartes au Rami), avec un minimum lisible
	local hMax = board.main.AbsoluteSize.Y * 0.84
	local hFit = (board.main.AbsoluteSize.X * 0.96 / math.max(#m.main, 1) - 8) / 0.7
	local hCarte = math.max(hMax * 0.62, math.min(hMax, hFit))
	local fracCarte = hCarte / math.max(board.main.AbsoluteSize.Y, 1)
	for i, id in ipairs(m.main) do
		local opts = { ordre = i * 2, taille = UDim2.fromScale(0, fracCarte) }
		if m.jeu == "huit_americain" then
			if monTour and legaux[id] then opts.contour = GOLD; opts.epaisseur = 4 elseif monTour then opts.fond = Color3.fromRGB(190, 186, 176) end
		else
			if groupeDe[id] then opts.contour = Color3.fromRGB(70, 190, 110); opts.epaisseur = 3 end
			if monTour and m.phase == "defausser" then
				if id == m.ramassee then opts.fond = Color3.fromRGB(190, 186, 176)
				elseif poseMode then
					if apres[id] and apres[id] <= 10 then opts.contour = GOLD; opts.epaisseur = 4 else opts.fond = Color3.fromRGB(190, 186, 176) end
				end
			end
		end
		local carte = creerCarte(board.main, id, opts)
		carte.Activated:Connect(function()
			if not clicOK() then return end
			if not cur or cur.fini then return end
			if cur.jeu == "huit_americain" then
				if cur.tour ~= "joueur" then toast("Ce n'est pas votre tour."); return end
				local ok = false
				for _, c in ipairs(cur.legaux) do if c == id then ok = true end end
				if not ok then toast("Cette carte ne peut pas être jouée."); return end
				if rang(id) == 8 then ouvrirChoixCouleur(id) else Action:FireServer("jouer", id) end
			else
				if cur.tour ~= "joueur" then toast("Ce n'est pas votre tour."); return end
				if cur.phase ~= "defausser" then toast("Piochez d'abord une carte."); return end
				if id == cur.ramassee then toast("Vous ne pouvez pas rejeter la carte que vous venez de ramasser."); return end
				Action:FireServer(poseMode and "poser" or "defausser", id)
			end
		end)
		if finGroupe[id] and i < #m.main then
			make("Frame", { Size = UDim2.fromScale(0, 0.7), BackgroundColor3 = GOLD, BorderSizePixel = 0, LayoutOrder = i * 2 + 1 }, board.main).Size = UDim2.new(0, 3, 0.7, 0)
		end
	end
	board.mainLabel.Text = (m.jeu == "rami") and "Votre main (cadre vert = combinaison)" or "Votre main"
	if m.fini and m.resultat then afficherFin(m) end
end

-- ===== Ecran du choix du mode =====
local function ecranMode(m)
	vider(content); board = nil; jeuCourant = nil; cur = nil; poseMode = false
	if choixCouleurFrame then choixCouleurFrame:Destroy(); choixCouleurFrame = nil end
	titreL.Text = m.titre; regleL.Text = m.regleJeu
	label(content, "Choisissez votre mode", { Size = UDim2.fromScale(0.9, 0.1), Position = UDim2.fromScale(0.05, 0.01), TextColor3 = GOLD, Font = Enum.Font.Fondamento })
	local function carteMode(x, fond, trait)
		local f = make("Frame", { Size = UDim2.fromScale(0.45, 0.66), Position = UDim2.fromScale(x, 0.15), BackgroundColor3 = fond, BorderSizePixel = 0 }, content)
		round(f, 0.05); stroke(f, trait, 3)
		return f
	end
	local function choisir(defi)
		vider(content)
		label(content, "Distribution des cartes…", { Size = UDim2.fromScale(0.6, 0.12), Position = UDim2.fromScale(0.2, 0.4), TextColor3 = GRAY })
		Action:FireServer("mode", defi)
	end
	local n = carteMode(0.03, DARK, GOLD)
	label(n, "Partie normale", { Size = UDim2.fromScale(0.9, 0.16), Position = UDim2.fromScale(0.05, 0.05), TextColor3 = GOLD, Font = Enum.Font.Fondamento })
	label(n, "Jouez à votre rythme contre l'ordinateur. Victoire : de 100 à " .. m.recompenseMax .. " Crédits selon votre performance.", { Size = UDim2.fromScale(0.9, 0.4), Position = UDim2.fromScale(0.05, 0.24), Font = Enum.Font.Gotham, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
	button(n, "Jouer", { Size = UDim2.fromScale(0.8, 0.18), Position = UDim2.fromScale(0.1, 0.76) }, function() choisir(false) end)
	local f = carteMode(0.52, Color3.fromRGB(52, 38, 10), Color3.fromRGB(255, 220, 120))
	label(f, ("%s  ×%d"):format(m.defi.titre, m.mult), { Size = UDim2.fromScale(0.9, 0.16), Position = UDim2.fromScale(0.05, 0.05), TextColor3 = Color3.fromRGB(255, 220, 120), Font = Enum.Font.Fondamento })
	label(f, m.defi.description .. "\nObjectif : " .. m.defi.objectif .. ".\nObjectif atteint : récompense doublée.", { Size = UDim2.fromScale(0.9, 0.4), Position = UDim2.fromScale(0.05, 0.24), Font = Enum.Font.Gotham, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top })
	button(f, "Relever le défi", { Size = UDim2.fromScale(0.8, 0.18), Position = UDim2.fromScale(0.1, 0.76), BackgroundColor3 = Color3.fromRGB(255, 220, 120) }, function() choisir(true) end)
	label(content, m.regle, { Size = UDim2.fromScale(0.94, 0.1), Position = UDim2.fromScale(0.03, 0.85), Font = Enum.Font.Gotham, TextColor3 = GRAY, TextWrapped = true })
end

-- ===== Liaison avec le serveur =====
local function ouvrirGui()
	if not actif then actif = true; gui.Enabled = true; PPS.Enabled = false end
end
local function fermerGui()
	actif = false; gui.Enabled = false; PPS.Enabled = true
	vider(content); board = nil; jeuCourant = nil; cur = nil; poseMode = false
	if choixCouleurFrame then choixCouleurFrame:Destroy(); choixCouleurFrame = nil end
end
Update.OnClientEvent:Connect(function(m)
	if type(m) ~= "table" then return end
	if m.t == "mode" then ouvrirGui(); ecranMode(m)
	elseif m.t == "etat" then ouvrirGui(); rendre(m)
	elseif m.t == "erreur" then
		local code = m.code
		if code == "carte_interdite" then toast(jeuCourant == "rami" and "Vous ne pouvez pas rejeter la carte que vous venez de ramasser." or "Cette carte ne peut pas être jouée.")
		else toast(MESSAGES[code] or "Action impossible.") end
	elseif m.t == "ferme" then fermerGui() end
end)

-- bouton "Poser" du Rami (branche une seule fois ici : il est recree avec le plateau, on le relie a chaque rendu)
local liaisonPose
task.spawn(function()
	while true do
		task.wait(0.1)
		if board and board.bouton and liaisonPose ~= board.bouton then
			liaisonPose = board.bouton
			board.bouton.Activated:Connect(function()
				if not clicOK() or not cur then return end
				if cur.jeu == "rami" and cur.tour == "joueur" and cur.phase == "defausser" then
					poseMode = not poseMode
					rendre(cur)
				end
			end)
		end
	end
end)
