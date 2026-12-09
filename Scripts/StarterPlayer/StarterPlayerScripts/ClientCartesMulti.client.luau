-- ClientCartesMulti : panneau des tables de cartes A PLUSIEURS (3e etage).
-- Salle d'attente (places, PRET, ordinateur, depart), partie et resultat. Le panneau reste sur le cote
-- pour qu'on voie la table et les autres joueurs. Le client n'envoie que des intentions.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local PPS = game:GetService("ProximityPromptService")
local CAS = game:GetService("ContextActionService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotes = RS:WaitForChild("CartesMultiRemotes")
local Etat = remotes:WaitForChild("Etat")
local Action = remotes:WaitForChild("Action")

local GOLD = Color3.fromRGB(212, 175, 55)
local BLACK = Color3.fromRGB(14, 14, 18)
local WHITE = Color3.fromRGB(242, 238, 228)
local GRAY = Color3.fromRGB(170, 168, 160)
local DIM = Color3.fromRGB(110, 120, 112)
local GREEN = Color3.fromRGB(70, 190, 110)
local RED = Color3.fromRGB(190, 50, 60)
local LIGNE = Color3.fromRGB(16, 50, 36)

local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end
local function round(o, px) make("UICorner", { CornerRadius = UDim.new(0, px or 8) }, o) end
local function stroke(o, c, th) return make("UIStroke", { Color = c or GOLD, Thickness = th or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o) end
local function texte(parent, txt, props)
	local l = make("TextLabel", { Text = txt, Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = WHITE, BackgroundTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true }, parent)
	for k, v in pairs(props or {}) do l[k] = v end
	return l
end
local dernierClic = 0
local function bouton(parent, txt, props, cb)
	local b = make("TextButton", { Text = txt, Font = Enum.Font.GothamBlack, TextSize = 17, TextColor3 = BLACK, BackgroundColor3 = GOLD, AutoButtonColor = true }, parent)
	for k, v in pairs(props or {}) do b[k] = v end
	round(b, 8)
	if cb then b.Activated:Connect(function() if os.clock() - dernierClic < 0.2 then return end dernierClic = os.clock(); cb() end) end
	return b
end

-- ===================== Fenetre laterale =====================
local gui = make("ScreenGui", { Name = "CartesMultiGui", ResetOnSpawn = false, IgnoreGuiInset = true, Enabled = false, DisplayOrder = 55, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, playerGui)
local panneau = make("Frame", { Name = "Panneau", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -18, 0.5, 0), Size = UDim2.fromOffset(370, 560), BackgroundColor3 = Color3.new(1, 1, 1) }, gui)
round(panneau, 14); stroke(panneau, GOLD, 3)
make("UIGradient", { Color = ColorSequence.new(Color3.fromRGB(20, 74, 52), Color3.fromRGB(8, 34, 25)), Rotation = 90 }, panneau)
local echelle = make("UIScale", {}, panneau)
local function majEchelle()
	local cam = Workspace.CurrentCamera
	local v = cam and cam.ViewportSize or Vector2.new(1280, 720)
	echelle.Scale = math.clamp(math.min((v.Y - 30) / 580, (v.X * 0.5) / 390), 0.55, 1.15)
end
majEchelle()
Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(majEchelle)
if Workspace.CurrentCamera then Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(majEchelle) end

local corps = make("Frame", { Name = "Corps", BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 12), Size = UDim2.new(1, -32, 1, -24) }, panneau)
-- bandeau du bas : la main du joueur (jeux ou on tient des cartes)
local bas = make("Frame", { Name = "Main", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 18, 1, -14), Size = UDim2.new(1, -440, 0, 150), BackgroundColor3 = Color3.fromRGB(8, 30, 22), BackgroundTransparency = 0.25, Visible = false }, gui)
round(bas, 14); stroke(bas, GOLD, 2)
local mainF = make("Frame", { Name = "Cartes", BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 30), Size = UDim2.new(1, -24, 1, -36) }, bas)
local actionsBas = make("Frame", { Name = "Actions", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 3), Size = UDim2.fromOffset(300, 24) }, bas)
local mainTitre = make("TextLabel", { Name = "Titre", BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 4), Size = UDim2.new(1, -28, 0, 22), Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = Color3.fromRGB(226, 200, 150), TextXAlignment = Enum.TextXAlignment.Left, Text = "" }, bas)
local function majBas()
	local largeurPanneau = 370 * echelle.Scale + 18
	bas.Size = UDim2.new(1, -(largeurPanneau + 54), 0, 150)
end
echelle:GetPropertyChangedSignal("Scale"):Connect(majBas)
majBas()
local function vider() for _, c in ipairs(corps:GetChildren()) do c:Destroy() end end
-- majuscules avec accents (string.upper ne touche pas aux lettres accentuees)
local function maj(s) return (string.upper(s):gsub("é", "É"):gsub("è", "È"):gsub("ê", "Ê"):gsub("à", "À")) end

-- messages courts (visibles meme quand le panneau est ferme)
local infoGui = make("ScreenGui", { Name = "CartesMultiInfo", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 70 }, playerGui)
local toastL = texte(infoGui, "", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 90), Size = UDim2.fromOffset(470, 50), BackgroundColor3 = BLACK, BackgroundTransparency = 0.1,
	TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = Color3.fromRGB(255, 220, 150), Visible = false, TextSize = 17 })
round(toastL, 10); stroke(toastL, GOLD, 2)
local toastId = 0
local function toast(txt, duree)
	toastId += 1
	local mon = toastId
	toastL.Text = txt; toastL.Visible = true
	task.delay(duree or 3.5, function() if toastId == mon then toastL.Visible = false end end)
end
local ERREURS = {
	pas_ton_tour = "Ce n'est pas ton tour.",
	action_inconnue = "Action impossible.",
	coup_possible = "Tu as une carte jouable : pas de pioche.",
	carte_inconnue = "Cette carte n'est plus dans ta main.",
	carte_interdite = "Cette carte ne se joue pas ici.",
	couleur_requise = "Choisis une couleur pour le 8.",
	deja_pioche = "Tu as déjà pioché : défausse une carte.",
	pioche_d_abord = "Pioche d'abord (pioche ou carte de la défausse).",
	carte_ramassee = "Tu ne peux pas rejeter la carte que tu viens de ramasser.",
	trop_de_points = "Tes cartes isolées valent plus de 10 points : impossible de poser.",
	defausse_vide = "La défausse est vide.",
	couleur_interdite = "Au 2e tour, choisis une autre couleur que la carte retournée.",
}
local FERMETURES = {
	pas_pret = "Tu n'étais pas prêt au départ : tu as quitté la table.",
	absent = "Tu ne jouais plus : l'ordinateur a pris ta place.",
}

-- ===================== Assis : pas de saut, pas d'autres invites =====================
local assisLocal = false
local function bloquer(oui)
	if oui == assisLocal then return end
	assisLocal = oui
	if oui then
		CAS:BindActionAtPriority("CartesMultiSaut", function() return Enum.ContextActionResult.Sink end, false, Enum.ContextActionPriority.High.Value + 10, Enum.PlayerActions.CharacterJump, Enum.KeyCode.Space, Enum.KeyCode.ButtonA)
		PPS.Enabled = false
	else
		CAS:UnbindAction("CartesMultiSaut")
		PPS.Enabled = true
	end
end

-- ===================== Ecrans =====================
local quitterConfirme = 0
local function boutonQuitter(y, enPartie)
	local b
	b = bouton(corps, "QUITTER LA TABLE", { Position = UDim2.new(0, 0, 0, y), Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = RED, TextColor3 = WHITE }, function()
		if enPartie and os.clock() - quitterConfirme > 3 then
			quitterConfirme = os.clock()
			b.Text = "CONFIRMER : l'ordinateur te remplace"
			b.TextSize = 14
			return
		end
		Action:FireServer("quitter")
	end)
	return b
end

local function ecranSalle(v)
	vider()
	texte(corps, maj(v.nomJeu), { Size = UDim2.new(1, 0, 0, 40), Font = Enum.Font.Fondamento, TextSize = 36, TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Center })
	texte(corps, ("Table %d  ·  %d places  ·  sans mise"):format(v.table, v.max), { Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 0, 18), TextColor3 = GRAY, TextSize = 14, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Center })
	texte(corps, v.regle, { Position = UDim2.fromOffset(0, 64), Size = UDim2.new(1, 0, 0, 52), TextColor3 = GRAY, TextSize = 13, Font = Enum.Font.Gotham, TextYAlignment = Enum.TextYAlignment.Top })
	-- places
	local y = 120
	local h = (v.max > 8) and 24 or 28
	local ordisRestants = v.ordis
	for i = 1, v.max do
		local p = v.places[i]
		local l = make("Frame", { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, h - 3), BackgroundColor3 = LIGNE, BackgroundTransparency = (p and p.moi) and 0 or 0.35 }, corps)
		round(l, 6)
		if p and p.moi then stroke(l, GOLD, 1.5) end
		local nom, droite, couleurD = "Place libre", "", DIM
		if p then
			nom = p.nom .. (p.moi and "  (toi)" or "")
			droite = p.pret and "PRÊT ✔" or "pas prêt"; couleurD = p.pret and GREEN or GRAY
		elseif ordisRestants > 0 then
			ordisRestants -= 1
			nom = "🤖 Ordinateur (au départ)"; droite = ""
		end
		texte(l, i .. ".  " .. nom, { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -110, 1, 0), TextSize = 14, TextColor3 = p and WHITE or DIM, TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = false })
		texte(l, droite, { Position = UDim2.new(1, -100, 0, 0), Size = UDim2.new(0, 92, 1, 0), TextSize = 14, TextColor3 = couleurD, TextXAlignment = Enum.TextXAlignment.Right })
		y += h
	end
	y += 6
	-- ordinateur
	if not v.completerAuto then
		texte(corps, "Ordinateurs :", { Position = UDim2.fromOffset(0, y), Size = UDim2.new(0, 140, 0, 30), TextSize = 15 })
		bouton(corps, "−", { Position = UDim2.new(1, -130, 0, y), Size = UDim2.fromOffset(36, 30), TextSize = 20 }, function() Action:FireServer("ordi", -1) end)
		texte(corps, tostring(v.ordisDemandes), { Position = UDim2.new(1, -90, 0, y), Size = UDim2.fromOffset(50, 30), TextSize = 18, TextXAlignment = Enum.TextXAlignment.Center })
		bouton(corps, "+", { Position = UDim2.new(1, -36, 0, y), Size = UDim2.fromOffset(36, 30), TextSize = 20 }, function() Action:FireServer("ordi", 1) end)
		y += 36
	end
	-- statut
	local statut, coul
	if v.phase == "depart" then
		statut, coul = ("DÉPART DANS %d s"):format(v.depart or 0), GREEN
	elseif v.completerAuto then
		statut, coul = "Appuie sur PRÊT : l'ordinateur complétera les places libres au départ.", GRAY
	else
		statut, coul = ("Il faut au moins %d joueurs. Attends d'autres joueurs ou ajoute l'ordinateur."):format(v.min), GRAY
	end
	texte(corps, statut, { Name = "Statut", Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 40), TextSize = (v.phase == "depart") and 22 or 14, TextColor3 = coul, Font = (v.phase == "depart") and Enum.Font.GothamBlack or Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Center })
	y += 44
	-- salon prive : l'hote invite ; les amis Roblox de l'hote peuvent toujours s'asseoir
	if v.prive then
		texte(corps, ("Salon privé · hôte : %s · ses amis Roblox et les invités peuvent s'asseoir"):format(v.hote or "?"), { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 30), TextSize = 12, TextColor3 = GOLD, Font = Enum.Font.GothamMedium })
		y += 32
		if v.moiHote then
			local liste = v.invitables or {}
			texte(corps, (#liste > 0) and "Inviter un joueur du serveur :" or "Aucun autre joueur à inviter pour l'instant.", { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 18), TextSize = 13, TextColor3 = WHITE })
			y += 20
			for i, p in ipairs(liste) do
				if i > 3 then break end
				local l = make("Frame", { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = LIGNE, BackgroundTransparency = 0.35 }, corps)
				round(l, 6)
				texte(l, p.nom, { Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -110, 1, 0), TextSize = 13, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd })
				if p.invite then
					texte(l, "invité ✔", { Position = UDim2.new(1, -100, 0, 0), Size = UDim2.new(0, 92, 1, 0), TextSize = 13, TextColor3 = GREEN, TextXAlignment = Enum.TextXAlignment.Right })
				else
					local id = p.id
					bouton(l, "INVITER", { Position = UDim2.new(1, -94, 0, 2), Size = UDim2.fromOffset(90, 20), TextSize = 12 }, function() Action:FireServer("inviter", id) end)
				end
				y += 26
			end
		end
	end
	-- moi
	local moiPret = false
	for _, p in pairs(v.places) do if p and p.moi then moiPret = p.pret end end
	texte(corps, "Si tu n'es pas prêt au départ, tu quittes la table.", { Position = UDim2.new(0, 0, 1, -112), Size = UDim2.new(1, 0, 0, 18), TextSize = 12, TextColor3 = DIM, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Center })
	bouton(corps, moiPret and "ANNULER PRÊT" or "PRÊT", { Position = UDim2.new(0, 0, 1, -90), Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = moiPret and Color3.fromRGB(70, 70, 76) or GREEN, TextColor3 = moiPret and WHITE or BLACK, TextSize = 20 }, function()
		Action:FireServer("pret", not moiPret)
	end)
	boutonQuitter(0, false).Position = UDim2.new(0, 0, 1, -38)
end

-- rendus propres a chaque jeu (etapes 5b a 5d) ; sinon affichage generique
local RENDUS = {}

-- ===================== Cartes a jouer =====================
local IVOIRE = Color3.fromRGB(246, 243, 233)
local ROUGE_C = Color3.fromRGB(198, 32, 44)
local NOIR_C = Color3.fromRGB(22, 22, 28)
local RANGS = { "A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "V", "D", "R" }
local SYM = { "♠", "♥", "♦", "♣" }
local function rangC(c) return ((c - 1) % 52) % 13 + 1 end
local function coulC(c) return ((c - 1) % 52) // 13 + 1 end
local function rougeS(s) return s == 2 or s == 3 end
local function carte(parent, id, w, h, props)
	local b = make("TextButton", { Text = "", AutoButtonColor = false, BackgroundColor3 = IVOIRE, Size = UDim2.fromOffset(w, h) }, parent)
	round(b, math.floor(w * 0.12))
	local st = stroke(b, Color3.fromRGB(70, 70, 76), 1.5)
	local col = rougeS(coulC(id)) and ROUGE_C or NOIR_C
	texte(b, RANGS[rangC(id)], { Position = UDim2.fromScale(0.08, 0.03), Size = UDim2.fromScale(0.62, 0.27), TextScaled = true, TextColor3 = col, Font = Enum.Font.GothamBlack })
	texte(b, SYM[coulC(id)], { Position = UDim2.fromScale(0.62, 0.05), Size = UDim2.fromScale(0.32, 0.22), TextScaled = true, TextColor3 = col, TextXAlignment = Enum.TextXAlignment.Center })
	texte(b, SYM[coulC(id)], { Position = UDim2.fromScale(0.12, 0.36), Size = UDim2.fromScale(0.76, 0.56), TextScaled = true, TextColor3 = col, TextXAlignment = Enum.TextXAlignment.Center })
	for k, x in pairs(props or {}) do b[k] = x end
	return b, st
end
local function dos(parent, w, h, props)
	local b = make("TextButton", { Text = "", AutoButtonColor = true, BackgroundColor3 = Color3.fromRGB(110, 14, 34), Size = UDim2.fromOffset(w, h) }, parent)
	round(b, math.floor(w * 0.12)); stroke(b, GOLD, 2)
	local in2 = make("Frame", { Size = UDim2.fromScale(0.78, 0.84), Position = UDim2.fromScale(0.11, 0.08), BackgroundTransparency = 1 }, b)
	stroke(in2, Color3.fromRGB(160, 130, 40), 1.5); round(in2, 6)
	texte(b, "GC", { Size = UDim2.fromScale(0.6, 0.3), Position = UDim2.fromScale(0.2, 0.35), TextScaled = true, TextColor3 = GOLD, Font = Enum.Font.Fondamento, TextXAlignment = Enum.TextXAlignment.Center })
	for k, x in pairs(props or {}) do b[k] = x end
	return b
end

-- choix de couleur pour un 8 (au-dessus de la main)
local choixFrame = nil
local function fermerChoix() if choixFrame then choixFrame:Destroy(); choixFrame = nil end end
local function choisirCouleur(id)
	fermerChoix()
	local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -10), Size = UDim2.fromOffset(340, 112), BackgroundColor3 = Color3.fromRGB(8, 30, 22), ZIndex = 20 }, bas)
	round(f, 12); stroke(f, GOLD, 2)
	choixFrame = f
	texte(f, "Choisis la nouvelle couleur", { Position = UDim2.fromOffset(0, 6), Size = UDim2.new(1, 0, 0, 22), TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = GOLD, ZIndex = 21 })
	for s = 1, 4 do
		bouton(f, SYM[s], { Position = UDim2.fromOffset(16 + (s - 1) * 79, 36), Size = UDim2.fromOffset(70, 64), BackgroundColor3 = IVOIRE, TextColor3 = rougeS(s) and ROUGE_C or NOIR_C, TextSize = 36, ZIndex = 21 }, function()
			fermerChoix()
			Action:FireServer("jeu", { type = "jouer", carte = id, couleur = s })
		end)
	end
end

-- liste des joueurs + minuteur (commun aux jeux)
local minuteurL = nil
local function enteteJoueurs(v, y)
	texte(corps, maj(v.nomJeu), { Size = UDim2.new(1, 0, 0, 36), Font = Enum.Font.Fondamento, TextSize = 32, TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Center })
	y = 40
	local h = (#v.joueurs > 6) and 21 or 25
	for k, j in ipairs(v.joueurs) do
		local actif = (v.tour == k)
		local l = make("Frame", { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, h - 2), BackgroundColor3 = actif and Color3.fromRGB(60, 90, 40) or LIGNE, BackgroundTransparency = actif and 0 or 0.35 }, corps)
		round(l, 6)
		if j.moi then stroke(l, GOLD, 1.5) end
		local nom = (actif and "▶ " or "   ") .. (j.ordi and "🤖 " or "") .. j.nom .. (j.moi and "  (toi)" or "")
		texte(l, nom, { Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -140, 1, 0), TextSize = (h < 24) and 13 or 14, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd })
		texte(l, j.info and tostring(j.info) or "", { Position = UDim2.new(1, -136, 0, 0), Size = UDim2.new(0, 128, 1, 0), TextSize = 12, TextColor3 = GRAY, TextXAlignment = Enum.TextXAlignment.Right, TextWrapped = false })
		y += h
	end
	y += 4
	minuteurL = texte(corps, "", { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 24), Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Center })
	return y + 28
end
local function majMinuteur(v)
	if not minuteurL or not minuteurL.Parent then return end
	if v.tour == v.moi then
		minuteurL.Text = ("À TOI DE JOUER  ·  %d s"):format(v.finTour or 0); minuteurL.TextColor3 = ((v.finTour or 99) <= 8) and Color3.fromRGB(255, 120, 90) or GREEN; minuteurL.TextSize = 19
	elseif v.tour then
		minuteurL.Text = "Tour de " .. v.joueurs[v.tour].nom .. (v.finTour and ("  ·  %d s"):format(v.finTour) or ""); minuteurL.TextColor3 = WHITE; minuteurL.TextSize = 15
	else minuteurL.Text = "" end
end
local function journal(v, y)
	local maxY = 536 - 50
	local lignes = v.journal or {}
	local place = math.max(1, math.floor((maxY - y) / 30))
	local debut = math.max(1, #lignes - place + 1)
	for i = debut, #lignes do
		texte(corps, lignes[i], { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 30), TextSize = 13, TextColor3 = (i == #lignes) and WHITE or GRAY, Font = Enum.Font.GothamMedium, TextYAlignment = Enum.TextYAlignment.Top })
		y += 30
	end
end

-- ===================== RAMI =====================
local selectionRami, dernierVRami = nil, nil
RENDUS.rami = function(v)
	dernierVRami = v
	vider()
	local vue = v.vue
	local monTour = (v.tour == v.moi)
	local piocherPhase = monTour and vue.phase == "piocher"
	local defausserPhase = monTour and vue.phase == "defausser"
	local y = enteteJoueurs(v)
	majMinuteur(v)
	local zone = make("Frame", { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 104), BackgroundColor3 = Color3.fromRGB(6, 26, 18), BackgroundTransparency = 0.3 }, corps)
	round(zone, 10)
	if vue.haut then
		local d, st = carte(zone, vue.haut, 64, 92, { Position = UDim2.fromOffset(8, 6) })
		if piocherPhase then
			st.Color = GREEN; st.Thickness = 3
			local l = texte(d, "RAMASSER", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.new(1, -4, 0, 16), TextSize = 10, TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Center, BackgroundColor3 = Color3.fromRGB(40, 120, 70), BackgroundTransparency = 0 })
			round(l, 4)
			d.Activated:Connect(function()
				if os.clock() - dernierClic < 0.25 then return end
				dernierClic = os.clock(); Action:FireServer("jeu", { type = "ramasser" })
			end)
		end
	end
	local peutPoser = false
	if vue.apres then for _, p in pairs(vue.apres) do if p <= 10 then peutPoser = true end end end
	local consigne
	if piocherPhase then consigne = "1. Pioche, ou ramasse la carte de la défausse"
	elseif defausserPhase then consigne = "2. Choisis une carte à défausser" .. (peutPoser and " : tu peux POSER !" or "")
	else consigne = "Attends ton tour" end
	texte(zone, consigne, { Position = UDim2.fromOffset(80, 8), Size = UDim2.new(1, -164, 0, 48), TextSize = 14, TextColor3 = peutPoser and GREEN or WHITE })
	texte(zone, ("Tes points isolés : %d"):format(vue.points or 0), { Position = UDim2.fromOffset(80, 56), Size = UDim2.new(1, -164, 0, 20), TextSize = 14, TextColor3 = ((vue.points or 99) <= 10) and GREEN or GOLD })
	texte(zone, ("Pioche : %d"):format(vue.pioche), { Position = UDim2.fromOffset(80, 78), Size = UDim2.new(1, -164, 0, 18), TextSize = 12, TextColor3 = GRAY })
	local pioche = dos(zone, 64, 92, { Position = UDim2.new(1, -72, 0, 6) })
	if piocherPhase then
		stroke(pioche, GREEN, 3)
		local l = texte(pioche, "PIOCHER", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.new(1, -4, 0, 16), TextSize = 11, TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Center, BackgroundColor3 = Color3.fromRGB(40, 120, 70), BackgroundTransparency = 0 })
		round(l, 4)
		pioche.Activated:Connect(function()
			if os.clock() - dernierClic < 0.25 then return end
			dernierClic = os.clock(); Action:FireServer("jeu", { type = "piocher" })
		end)
	else pioche.AutoButtonColor = false end
	y += 112
	journal(v, y)
	boutonQuitter(0, true).Position = UDim2.new(0, 0, 1, -38)
	-- la main : combinaisons d'abord (soulignees d'or), puis les cartes isolees
	bas.Visible = true
	for _, c in ipairs(mainF:GetChildren()) do c:Destroy() end
	for _, c in ipairs(actionsBas:GetChildren()) do c:Destroy() end
	local ordre = {}
	for gi, g in ipairs(vue.groupes or {}) do for _, id in ipairs(g) do ordre[#ordre + 1] = { id = id, g = gi } end end
	for _, id in ipairs(vue.reste or {}) do ordre[#ordre + 1] = { id = id } end
	local present = false
	for _, o in ipairs(ordre) do if o.id == selectionRami then present = true end end
	if not present or not defausserPhase then selectionRami = nil end
	local w, h = 66, 96
	local largeur = math.max(300, mainF.AbsoluteSize.X)
	local nbGroupes = #(vue.groupes or {})
	local ecart = 14
	local pas = math.min(w + 6, (largeur - w - ecart * nbGroupes) / math.max(1, #ordre - 1))
	local x, gPrec = 0, nil
	local debutGroupe = {}
	for i, o in ipairs(ordre) do
		if i > 1 and o.g ~= gPrec then x += ecart end
		gPrec = o.g
		if o.g and not debutGroupe[o.g] then debutGroupe[o.g] = { x0 = x } end
		if o.g then debutGroupe[o.g].x1 = x + w end
		local choisi = (o.id == selectionRami)
		local ramassee = (o.id == vue.ramassee)
		local b, st = carte(mainF, o.id, w, h, { Position = UDim2.fromOffset(math.floor(x), (choisi) and 0 or 10), ZIndex = i })
		for _, d in ipairs(b:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = i end end
		if o.g then st.Color = GOLD; st.Thickness = 2 end
		if defausserPhase then
			local ap = vue.apres and vue.apres[tostring(o.id)]
			if ramassee then
				b.BackgroundColor3 = Color3.fromRGB(165, 162, 155)
			else
				if ap and ap <= 10 then st.Color = GREEN; st.Thickness = 3 end
				if choisi then st.Color = Color3.fromRGB(255, 255, 255); st.Thickness = 4 end
				b.Activated:Connect(function()
					selectionRami = (selectionRami == o.id) and nil or o.id
					if dernierVRami then RENDUS.rami(dernierVRami) end
				end)
			end
		end
		x += pas
	end
	for _, gb in pairs(debutGroupe) do
		make("Frame", { Position = UDim2.fromOffset(gb.x0, h + 12), Size = UDim2.fromOffset(gb.x1 - gb.x0, 3), BackgroundColor3 = GOLD, BorderSizePixel = 0 }, mainF)
	end
	local nb = #ordre
	if defausserPhase then
		mainTitre.Text = selectionRami and "Carte choisie : défausse-la ou pose" or ("Ta main (%d) · clique la carte à défausser"):format(nb)
	else
		mainTitre.Text = ("Ta main (%d) · combinaisons soulignées en or"):format(nb)
	end
	if selectionRami then
		local ap = vue.apres and vue.apres[tostring(selectionRami)] or 99
		local id = selectionRami
		bouton(actionsBas, "DÉFAUSSER", { Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(140, 24), TextSize = 13 }, function()
			selectionRami = nil
			Action:FireServer("jeu", { type = "defausser", carte = id })
		end)
		local ok = ap <= 10
		bouton(actionsBas, ok and ("POSER (%d pts)"):format(ap) or "POSER (> 10 pts)", { Position = UDim2.fromOffset(150, 0), Size = UDim2.fromOffset(150, 24), TextSize = 13, BackgroundColor3 = ok and GREEN or Color3.fromRGB(70, 70, 76), TextColor3 = ok and BLACK or GRAY, AutoButtonColor = ok }, function()
			if not ok then toast(ERREURS.trop_de_points, 2.5) return end
			selectionRami = nil
			Action:FireServer("jeu", { type = "poser", carte = id })
		end)
	end
end

-- ===================== BELOTE =====================
local NOM_COUL = { "pique", "cœur", "carreau", "trèfle" }
local ISSUES = { fait = "contrat réussi", chute = "le preneur chute", litige = "litige", capot = "capot !" }
RENDUS.belote = function(v)
	vider()
	for _, c in ipairs(actionsBas:GetChildren()) do c:Destroy() end
	local vue = v.vue
	local monTour = vue.monTour
	local function nomPos(pos)
		local j = ((v.moi - 1 + (pos - 1)) % 4) + 1
		return v.joueurs[j] and v.joueurs[j].nom or "?"
	end
	local y = enteteJoueurs(v)
	majMinuteur(v)
	-- scores
	local sc = make("Frame", { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = Color3.fromRGB(6, 26, 18), BackgroundTransparency = 0.3 }, corps)
	round(sc, 8)
	texte(sc, ("NOUS %d   ·   EUX %d"):format(vue.scores.nous, vue.scores.eux), { Position = UDim2.fromOffset(10, 2), Size = UDim2.new(1, -90, 0, 22), TextSize = 17, Font = Enum.Font.GothamBlack, TextColor3 = GOLD })
	texte(sc, "en " .. vue.cible, { Position = UDim2.new(1, -80, 0, 2), Size = UDim2.fromOffset(70, 22), TextSize = 13, TextColor3 = GRAY, TextXAlignment = Enum.TextXAlignment.Right })
	local ligne2
	if vue.atout then
		ligne2 = ("Atout %s · pris par %s · plis : nous %d, eux %d"):format(SYM[vue.atout], vue.preneur == 1 and "toi" or nomPos(vue.preneur), vue.plis.nous, vue.plis.eux)
	elseif vue.derniereDonne then
		local d = vue.derniereDonne
		ligne2 = ("Donne précédente : nous +%d, eux +%d (%s)"):format(d.nous, d.eux, ISSUES[d.issue] or d.issue)
	else
		ligne2 = ("Donne %d · donneur : %s"):format(vue.donne or 1, vue.donneur == 1 and "toi" or nomPos(vue.donneur))
	end
	texte(sc, ligne2, { Position = UDim2.fromOffset(10, 24), Size = UDim2.new(1, -20, 0, 18), TextSize = 12, TextColor3 = WHITE, Font = Enum.Font.GothamMedium, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd })
	y += 50
	local zone = make("Frame", { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 150), BackgroundColor3 = Color3.fromRGB(6, 26, 18), BackgroundTransparency = 0.3 }, corps)
	round(zone, 10)
	if vue.phase == "enchere1" or vue.phase == "enchere2" then
		if vue.retournee then carte(zone, vue.retournee, 64, 92, { Position = UDim2.fromOffset(10, 10), Active = false }) end
		local sr = vue.retournee and (((vue.retournee - 1) // 13) + 1) or 1
		local q = (vue.phase == "enchere1") and ("1er tour : prendre à %s %s ?"):format(NOM_COUL[sr], SYM[sr]) or "2e tour : choisis une autre couleur, ou passe"
		texte(zone, q, { Position = UDim2.fromOffset(84, 10), Size = UDim2.new(1, -94, 0, 40), TextSize = 14 })
		local ench = {}
		for pos = 2, 4 do local x = vue.encheres and vue.encheres[tostring(pos)]; if x then ench[#ench + 1] = nomPos(pos) .. " : " .. x end end
		texte(zone, table.concat(ench, "\n"), { Position = UDim2.fromOffset(84, 52), Size = UDim2.new(1, -94, 0, 50), TextSize = 12, TextColor3 = GRAY, Font = Enum.Font.GothamMedium })
		if monTour then
			if vue.phase == "enchere1" then
				bouton(zone, "PRENDRE " .. SYM[sr], { Position = UDim2.fromOffset(10, 108), Size = UDim2.new(0.5, -15, 0, 34), BackgroundColor3 = GREEN, TextSize = 16 }, function() Action:FireServer("jeu", { type = "prendre" }) end)
				bouton(zone, "PASSER", { Position = UDim2.new(0.5, 5, 0, 108), Size = UDim2.new(0.5, -15, 0, 34), BackgroundColor3 = Color3.fromRGB(70, 70, 76), TextColor3 = WHITE, TextSize = 16 }, function() Action:FireServer("jeu", { type = "passer" }) end)
			else
				local x = 10
				for s = 1, 4 do
					if s ~= sr then
						bouton(zone, SYM[s], { Position = UDim2.fromOffset(x, 108), Size = UDim2.fromOffset(52, 34), BackgroundColor3 = IVOIRE, TextColor3 = rougeS(s) and ROUGE_C or NOIR_C, TextSize = 24 }, function() Action:FireServer("jeu", { type = "prendre", couleur = s }) end)
						x += 58
					end
				end
				bouton(zone, "PASSER", { Position = UDim2.fromOffset(x + 4, 108), Size = UDim2.new(1, -(x + 14), 0, 34), BackgroundColor3 = Color3.fromRGB(70, 70, 76), TextColor3 = WHITE, TextSize = 15 }, function() Action:FireServer("jeu", { type = "passer" }) end)
			end
		end
	else
		-- le pli en cours, place autour de la table : toi en bas, ton partenaire en haut
		local POS = { [1] = UDim2.new(0.5, -22, 1, -68), [2] = UDim2.new(0, 12, 0.5, -31), [3] = UDim2.new(0.5, -22, 0, 6), [4] = UDim2.new(1, -56, 0.5, -31) }
		local pli = vue.pli or {}
		local affiche = pli
		local ancien = false
		if #pli == 0 and vue.dernierPli then affiche = vue.dernierPli.cartes; ancien = true end
		for _, p in ipairs(affiche) do
			local b, st = carte(zone, p.c, 44, 62, { Position = POS[p.pos], Active = false })
			if ancien then b.BackgroundColor3 = Color3.fromRGB(200, 196, 186); if vue.dernierPli.gagnant == p.pos then st.Color = GOLD; st.Thickness = 3 end end
		end
		local msg = ancien and ("Pli remporté par " .. (vue.dernierPli.gagnant == 1 and "toi" or nomPos(vue.dernierPli.gagnant))) or ""
		texte(zone, msg, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(150, 36), TextSize = 12, TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Center })
		texte(zone, "partenaire", { Position = UDim2.new(0.5, 26, 0, 6), Size = UDim2.fromOffset(80, 14), TextSize = 10, TextColor3 = GRAY })
	end
	y += 158
	journal(v, y)
	boutonQuitter(0, true).Position = UDim2.new(0, 0, 1, -38)
	-- la main
	bas.Visible = true
	for _, c in ipairs(mainF:GetChildren()) do c:Destroy() end
	local main = vue.main or {}
	local jouables = {}
	for _, id in ipairs(vue.legaux or {}) do jouables[id] = true end
	local enJeu = vue.phase == "jeu"
	if enJeu and monTour then mainTitre.Text = "À toi : clique une carte en surbrillance" .. (vue.atout and (" · atout " .. SYM[vue.atout]) or "")
	else mainTitre.Text = ("Ta main (%d)"):format(#main) .. (vue.atout and (" · atout " .. SYM[vue.atout] .. " (à gauche)") or "") end
	local w, h = 68, 98
	local largeur = math.max(300, mainF.AbsoluteSize.X)
	local pas = (#main > 1) and math.min(w + 8, (largeur - w) / (#main - 1)) or 0
	for i, id in ipairs(main) do
		local ok = enJeu and monTour and jouables[id]
		local estAtout = vue.atout and (((id - 1) // 13) + 1) == vue.atout
		local b, st = carte(mainF, id, w, h, { Position = UDim2.fromOffset(math.floor((i - 1) * pas), ok and 0 or 12), ZIndex = i })
		for _, d in ipairs(b:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = i end end
		if estAtout then texte(b, "★", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -3, 1, -2), Size = UDim2.fromOffset(16, 16), TextSize = 14, TextColor3 = GOLD, ZIndex = i, TextXAlignment = Enum.TextXAlignment.Center }) end
		if ok then
			st.Color = GOLD; st.Thickness = 3
			b.Activated:Connect(function()
				if os.clock() - dernierClic < 0.25 then return end
				dernierClic = os.clock()
				Action:FireServer("jeu", { type = "jouer", carte = id })
			end)
		elseif enJeu and monTour then
			b.BackgroundColor3 = Color3.fromRGB(165, 162, 155)
		end
	end
end

-- ===================== HUIT AMERICAIN =====================
RENDUS.huit_americain = function(v)
	vider()
	local vue = v.vue
	local monTour = (v.tour == v.moi)
	if not monTour then fermerChoix() end
	local y = enteteJoueurs(v)
	majMinuteur(v)
	-- defausse et pioche
	local zone = make("Frame", { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 104), BackgroundColor3 = Color3.fromRGB(6, 26, 18), BackgroundTransparency = 0.3 }, corps)
	round(zone, 10)
	carte(zone, vue.haut, 64, 92, { Position = UDim2.fromOffset(8, 6), Active = false })
	local info = {}
	if vue.imposee then info[#info + 1] = "Couleur demandée : " .. SYM[vue.imposee] end
	if vue.aPiocher > 0 then info[#info + 1] = ("+%d à piocher (ou pose un 2)"):format(vue.aPiocher) end
	if #info == 0 then info[1] = "Même couleur ou même valeur" end
	texte(zone, table.concat(info, "\n"), { Position = UDim2.fromOffset(80, 8), Size = UDim2.new(1, -164, 0, 60), TextSize = 14, TextColor3 = (vue.aPiocher > 0) and Color3.fromRGB(255, 140, 110) or WHITE })
	texte(zone, ("Pioche : %d"):format(vue.pioche), { Position = UDim2.fromOffset(80, 72), Size = UDim2.new(1, -164, 0, 22), TextSize = 13, TextColor3 = GRAY })
	local pioche = dos(zone, 64, 92, { Position = UDim2.new(1, -72, 0, 6) })
	if vue.peutPiocher then
		stroke(pioche, GREEN, 3)
		local l = texte(pioche, (vue.aPiocher > 0) and ("+" .. vue.aPiocher) or "PIOCHER", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.new(1, 0, 0, 18), TextSize = 12, TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Center, BackgroundColor3 = Color3.fromRGB(40, 120, 70), BackgroundTransparency = 0 })
		round(l, 4)
		pioche.Activated:Connect(function()
			if os.clock() - dernierClic < 0.25 then return end
			dernierClic = os.clock()
			Action:FireServer("jeu", { type = "piocher" })
		end)
	else
		pioche.AutoButtonColor = false
	end
	y += 112
	journal(v, y)
	boutonQuitter(0, true).Position = UDim2.new(0, 0, 1, -38)
	-- la main
	bas.Visible = true
	for _, c in ipairs(mainF:GetChildren()) do c:Destroy() end
	local main = vue.main or {}
	local jouables = {}
	for _, id in ipairs(vue.legaux or {}) do jouables[id] = true end
	local nbJ = #(vue.legaux or {})
	mainTitre.Text = monTour and ((nbJ > 0) and ("Ta main (%d) · clique une carte en surbrillance"):format(#main) or ("Ta main (%d) · aucune carte jouable : pioche"):format(#main)) or ("Ta main (%d)"):format(#main)
	local w, h = 68, 98
	local largeur = math.max(200, mainF.AbsoluteSize.X)
	local pas = (#main > 1) and math.min(w + 8, (largeur - w) / (#main - 1)) or 0
	for i, id in ipairs(main) do
		local ok = monTour and jouables[id]
		local b, st = carte(mainF, id, w, h, { Position = UDim2.fromOffset(math.floor((i - 1) * pas), ok and 0 or 12), ZIndex = i })
		for _, d in ipairs(b:GetDescendants()) do if d:IsA("GuiObject") then d.ZIndex = i end end
		if ok then
			st.Color = GOLD; st.Thickness = 3
			b.Activated:Connect(function()
				if os.clock() - dernierClic < 0.25 then return end
				dernierClic = os.clock()
				if rangC(id) == 8 then choisirCouleur(id) else Action:FireServer("jeu", { type = "jouer", carte = id }) end
			end)
		elseif monTour then
			b.BackgroundColor3 = Color3.fromRGB(165, 162, 155)
		end
	end
end

local function ecranPartieGenerique(v)
	vider()
	texte(corps, maj(v.nomJeu), { Size = UDim2.new(1, 0, 0, 40), Font = Enum.Font.Fondamento, TextSize = 34, TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Center })
	local y = 46
	for k, j in ipairs(v.joueurs) do
		local actif = (v.tour == k)
		local l = make("Frame", { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 25), BackgroundColor3 = actif and Color3.fromRGB(60, 90, 40) or LIGNE, BackgroundTransparency = actif and 0 or 0.35 }, corps)
		round(l, 6)
		if j.moi then stroke(l, GOLD, 1.5) end
		local nom = (actif and "▶ " or "   ") .. (j.ordi and "🤖 " or "") .. j.nom .. (j.moi and "  (toi)" or "")
		texte(l, nom, { Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -100, 1, 0), TextSize = 14, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd })
		texte(l, j.info and tostring(j.info) or "", { Position = UDim2.new(1, -96, 0, 0), Size = UDim2.new(0, 88, 1, 0), TextSize = 13, TextColor3 = GRAY, TextXAlignment = Enum.TextXAlignment.Right })
		y += 27
	end
	y += 6
	local tourTxt
	if v.tour == v.moi then tourTxt = ("À TOI DE JOUER  ·  %d s"):format(v.finTour or 0)
	elseif v.tour then tourTxt = "Tour de " .. v.joueurs[v.tour].nom .. (v.finTour and ("  ·  %d s"):format(v.finTour) or "")
	else tourTxt = "" end
	texte(corps, tourTxt, { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 26), TextSize = (v.tour == v.moi) and 19 or 15, TextColor3 = (v.tour == v.moi) and GREEN or WHITE, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Center })
	y += 32
	local vue = v.vue or {}
	for _, b in ipairs(vue.boutons or {}) do
		bouton(corps, b.texte, { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 40) }, function() Action:FireServer("jeu", { type = b.id }) end)
		y += 46
	end
	-- journal
	local jy = y + 4
	for i, l in ipairs(v.journal or {}) do
		texte(corps, l, { Position = UDim2.fromOffset(0, jy), Size = UDim2.new(1, 0, 0, 30), TextSize = 13, TextColor3 = (i == #v.journal) and WHITE or GRAY, Font = Enum.Font.GothamMedium, TextYAlignment = Enum.TextYAlignment.Top })
		jy += 30
	end
	boutonQuitter(0, true).Position = UDim2.new(0, 0, 1, -38)
end

local retourId = 0
local function ecranResultat(v)
	vider()
	texte(corps, "FIN DE PARTIE", { Size = UDim2.new(1, 0, 0, 40), Font = Enum.Font.Fondamento, TextSize = 34, TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Center })
	texte(corps, v.nomJeu, { Position = UDim2.fromOffset(0, 40), Size = UDim2.new(1, 0, 0, 20), TextSize = 15, TextColor3 = GRAY, TextXAlignment = Enum.TextXAlignment.Center })
	local y = 72
	local MEDAILLES = { "🥇", "🥈", "🥉" }
	for _, l in ipairs(v.classement or {}) do
		local moi = (l.k == v.moi)
		local f = make("Frame", { Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = LIGNE, BackgroundTransparency = moi and 0 or 0.35 }, corps)
		round(f, 6)
		if moi then stroke(f, GOLD, 1.5) end
		texte(f, (MEDAILLES[l.rang] or (l.rang .. "e")) .. "  " .. (l.ordi and "🤖 " or "") .. l.nom .. (moi and "  (toi)" or ""), { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -130, 1, 0), TextSize = 16, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd })
		if l.info then texte(f, tostring(l.info), { Position = UDim2.new(1, -124, 0, 0), Size = UDim2.new(0, 116, 1, 0), TextSize = 13, TextColor3 = GRAY, TextXAlignment = Enum.TextXAlignment.Right }) end
		y += 34
	end
	if v.detail then texte(corps, tostring(v.detail), { Position = UDim2.fromOffset(0, y + 6), Size = UDim2.new(1, 0, 0, 44), TextSize = 14, TextColor3 = GRAY, Font = Enum.Font.GothamMedium }); y += 50 end
	local g = v.gains
	if g then
		local txt = (g.credits > 0) and (("+%d Crédits  ·  +%d XP"):format(g.credits, g.xp)) or "Pas de Crédits pour cette partie"
		texte(corps, txt, { Position = UDim2.fromOffset(0, y + 8), Size = UDim2.new(1, 0, 0, 28), TextSize = 22, Font = Enum.Font.GothamBlack, TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Center })
		local notes = {}
		if g.seul then notes[#notes + 1] = "moitié des gains : aucun autre vrai joueur à la table" end
		if g.sansParticipation then notes[#notes + 1] = "aucun coup joué : pas de récompense"
		elseif g.plafond and not g.simule then notes[#notes + 1] = "gains réduits par le rendement horaire" end
		if g.simule then notes[#notes + 1] = "(test Studio : gains calculés mais non versés)" end
		if #notes > 0 then texte(corps, table.concat(notes, "\n"), { Position = UDim2.fromOffset(0, y + 38), Size = UDim2.new(1, 0, 0, 36), TextSize = 12, TextColor3 = GRAY, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Center }) end
	end
	local attente = texte(corps, "", { Position = UDim2.new(0, 0, 1, -70), Size = UDim2.new(1, 0, 0, 22), TextSize = 14, TextColor3 = GRAY, TextXAlignment = Enum.TextXAlignment.Center })
	retourId += 1
	local mon, fin = retourId, os.clock() + (v.retour or 8)
	task.spawn(function()
		while retourId == mon and attente.Parent do
			attente.Text = ("Retour à la table dans %d s"):format(math.max(0, math.ceil(fin - os.clock())))
			task.wait(0.25)
		end
	end)
	boutonQuitter(0, false).Position = UDim2.new(0, 0, 1, -38)
end

-- le panneau au-dessus de SA table est cache pendant qu'on y est assis (il genait la vue de la table)
local panneauCache = nil
local function cacherPanneau(idTable)
	if panneauCache and panneauCache.Parent then panneauCache.Enabled = true end
	panneauCache = nil
	if not idTable then return end
	for _, ancre in ipairs(game:GetService("CollectionService"):GetTagged("PanneauCartes")) do
		if ancre:GetAttribute("Table") == idTable then
			local bb = ancre:FindFirstChild("Panneau")
			if bb then bb.Enabled = false; panneauCache = bb end
		end
	end
end

-- ===================== Messages du serveur =====================
local ecran = nil
local derniereSig = nil
Etat.OnClientEvent:Connect(function(v)
	if type(v) ~= "table" then return end
	if v.t ~= "partie" then derniereSig = nil; bas.Visible = false; fermerChoix(); for _, c in ipairs(actionsBas:GetChildren()) do c:Destroy() end end
	if v.t == "salle" then
		retourId += 1
		gui.Enabled = true; bloquer(true); ecran = "salle"
		if not panneauCache then cacherPanneau(v.table) end
		ecranSalle(v)
	elseif v.t == "partie" then
		retourId += 1
		gui.Enabled = true; bloquer(true)
		if ecran ~= "partie" then quitterConfirme = 0 end
		ecran = "partie"
		local rendu = RENDUS[v.jeu]
		-- si seul le minuteur a change, on ne reconstruit pas l'ecran
		local fin = v.finTour; v.finTour = nil
		local sig = HttpService:JSONEncode(v)
		v.finTour = fin
		if sig == derniereSig and minuteurL and minuteurL.Parent then majMinuteur(v)
		else
			derniereSig = sig
			if rendu and v.vue and not v.vue.boutons then rendu(v) else bas.Visible = false; ecranPartieGenerique(v) end
		end
	elseif v.t == "resultat" then
		gui.Enabled = true; ecran = "resultat"
		ecranResultat(v)
	elseif v.t == "ferme" then
		retourId += 1
		gui.Enabled = false; bloquer(false); ecran = nil
		cacherPanneau(nil)
		vider()
		if FERMETURES[v.raison] then toast(FERMETURES[v.raison], 5) end
	elseif v.t == "info" then
		toast(v.texte or "", 5)
	elseif v.t == "erreur" then
		toast(ERREURS[v.code] or "Action impossible.", 2.5)
	end
end)

-- securite : si le personnage reapparait, on debloque tout
player.CharacterAdded:Connect(function()
	if gui.Enabled then gui.Enabled = false; vider() end
	cacherPanneau(nil)
	bloquer(false)
end)
