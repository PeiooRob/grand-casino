-- CartesMulti : tables de cartes A PLUSIEURS du 3e etage (salle des cartes du Diamond Club).
-- Etape 5a : chaises, salle d'attente, PRET, compte a rebours, ordinateur pour completer la table,
-- moteur de tours (30 s par tour, coup automatique si le temps est ecoule, remplacement par l'ordinateur
-- si un joueur part ou ne joue plus). Les regles de chaque jeu sont des modules dans le dossier "Jeux"
-- (huit americain, rami, belote : etapes 5b a 5d).
-- AUCUNE MISE. Le serveur valide tout ; le client n'envoie que des intentions.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")

local SALLE = workspace:WaitForChild("GrandCasino"):WaitForChild("Niveau3_SalleCartes")
local DOSSIER_JEUX = script:FindFirstChild("Jeux") or Instance.new("Folder")
DOSSIER_JEUX.Name = "Jeux"; DOSSIER_JEUX.Parent = script

local JEUX = {
	belote = { nom = "Belote", min = 4, max = 4, completerAuto = true,
		regle = "4 joueurs en 2 équipes (face à face). Prenez l'atout, remportez les plis, soyez la première équipe à 501 points." },
	rami = { nom = "Rami", min = 2, max = 6,
		regle = "Formez des suites et des brelans. Piochez, défaussez, et posez quand vos cartes isolées valent 10 points ou moins." },
	huit_americain = { nom = "Huit américain", min = 2, max = 10,
		regle = "Même couleur ou même valeur. Le 8 change la couleur, le 2 fait piocher, le Valet fait passer. Videz votre main !" },
}
local JEU_PAR_PLACES = { [4] = "belote", [6] = "rami", [8] = "huit_americain", [10] = "huit_americain" }
local R = {
	tour = 30,              -- secondes par tour
	departTousPrets = 5,    -- compte a rebours quand tous les joueurs assis sont prets
	departAttente = 20,     -- compte a rebours quand il reste des joueurs pas prets ou des places a completer
	absencesMax = 2,        -- tours manques d'affilee avant d'etre remplace par l'ordinateur
	pauseOrdiMin = 1.1, pauseOrdiMax = 1.8,
	distance = 12,          -- distance max pour s'asseoir
	finPause = 8,           -- secondes d'affichage du resultat avant de revenir a la salle d'attente
	journal = 6,
}

local remotes = RS:FindFirstChild("CartesMultiRemotes") or Instance.new("Folder")
remotes.Name = "CartesMultiRemotes"; remotes.Parent = RS
local function remote(nom)
	local r = remotes:FindFirstChild(nom) or Instance.new("RemoteEvent")
	r.Name = nom; r.Parent = remotes
	return r
end
local Etat, Action = remote("Etat"), remote("Action")

local tables, parId, assis, taux, dernierLever = {}, {}, {}, {}, {}
local modulesTest = {}   -- Studio : module de jeu impose a une table pour les tests
local gainsSimules = false -- Studio : calcule les gains sans les donner (pour tester sans toucher au profil)
local derniersGains = {}   -- Studio : derniers gains calcules (pour les tests)
local CFG = require(RS:WaitForChild("CasinoConfig"))
local vitesseTest = nil  -- Studio : accelere les delais

local function d(x) return (vitesseTest and x * vitesseTest) or x end

-- ===================== Module de regles d'une table =====================
local function moduleDe(t)
	if modulesTest[t.id] then return modulesTest[t.id] end
	local m = DOSSIER_JEUX:FindFirstChild(t.jeu)
	if m and m:IsA("ModuleScript") then
		local ok, r = pcall(require, m)
		if ok then return r end
		warn("[CartesMulti] module " .. t.jeu .. " : " .. tostring(r))
	end
	return nil
end

-- ===================== Panneau au-dessus de la table =====================
local OR = Color3.fromRGB(226, 186, 92)
local function creerPanneau(t)
	local ancre = Instance.new("Part")
	ancre.Name = "PanneauTable"; ancre.Anchored = true; ancre.CanCollide = false; ancre.CanQuery = false; ancre.CanTouch = false
	ancre.Transparency = 1; ancre.Size = Vector3.new(0.2, 0.2, 0.2)
	ancre.CFrame = CFrame.new(t.centre.X, t.centre.Y + 3.7, t.centre.Z)
	ancre:SetAttribute("Table", t.id)
	game:GetService("CollectionService"):AddTag(ancre, "PanneauCartes")
	ancre.Parent = t.dossier
	local bb = Instance.new("BillboardGui")
	-- taille en studs : le panneau rapetisse avec la distance (les tables du fond ne se chevauchent pas)
	bb.Name = "Panneau"; bb.Size = UDim2.fromScale(6.2, 1.75); bb.MaxDistance = 60; bb.LightInfluence = 0; bb.Parent = ancre
	local f = Instance.new("Frame"); f.Size = UDim2.fromScale(1, 1); f.BackgroundColor3 = Color3.fromRGB(14, 13, 18); f.BackgroundTransparency = 0.15; f.Parent = bb
	local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0.15, 0); c.Parent = f
	local s = Instance.new("UIStroke"); s.Color = OR; s.Thickness = 2; s.Parent = f
	local titre = Instance.new("TextLabel"); titre.Name = "Titre"; titre.BackgroundTransparency = 1; titre.Position = UDim2.fromScale(0.04, 0.05); titre.Size = UDim2.fromScale(0.92, 0.48)
	titre.Font = Enum.Font.Fondamento; titre.TextScaled = true; titre.TextColor3 = OR; titre.Text = (string.upper(t.titre or JEUX[t.jeu].nom):gsub("é", "É")); titre.Parent = f
	local statut = Instance.new("TextLabel"); statut.Name = "Statut"; statut.BackgroundTransparency = 1; statut.Position = UDim2.fromScale(0.04, 0.56); statut.Size = UDim2.fromScale(0.92, 0.34)
	statut.Font = Enum.Font.GothamBold; statut.TextScaled = true; statut.TextColor3 = Color3.fromRGB(235, 230, 220); statut.Text = ""; statut.Parent = f
	t.panneau = { titre = titre, statut = statut, cadre = s }
end

-- ===================== Outils =====================
local function humains(t)
	local l = {}
	for i = 1, t.max do local o = t.places[i]; if o and o.joueur then l[#l + 1] = { place = i, o = o } end end
	return l
end
local function nbPrets(t) local n = 0; for _, h in ipairs(humains(t)) do if h.o.pret then n += 1 end end; return n end
local function ordisPrevus(t)
	local libres = t.max - #humains(t)
	if JEUX[t.jeu].completerAuto then return libres end
	return math.clamp(t.ordis, 0, libres)
end
local function participant(t, player)
	if not t.partie then return nil end
	for k, p in ipairs(t.partie.joueurs) do if p.joueur == player then return k, p end end
	return nil
end
local function nomCourt(p) return p.DisplayName ~= "" and p.DisplayName or p.Name end

-- ===================== Cartes visibles sur la table (pour tout le monde) =====================
local SYM3D = { "♠", "♥", "♦", "♣" }
local RANG3D = { "A", "2", "3", "4", "5", "6", "7", "8", "9", "10", "V", "D", "R" }
local function plaque(nom, taille, cf, couleur, parent)
	local p = Instance.new("Part")
	p.Name = nom; p.Size = taille; p.CFrame = cf; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false
	p.Material = Enum.Material.SmoothPlastic; p.Color = couleur; p.CastShadow = false; p.Parent = parent
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Top; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 80; sg.LightInfluence = 0.3; sg.Parent = p
	local l = Instance.new("TextLabel"); l.Name = "Texte"; l.BackgroundTransparency = 1; l.Size = UDim2.fromScale(1, 1); l.Font = Enum.Font.GothamBlack; l.TextScaled = true; l.Text = ""; l.Parent = sg
	return p, l
end
local function effacer3D(t)
	if t.objets3D then t.objets3D:Destroy(); t.objets3D = nil end
end
local function maj3D(t)
	local pa = t.partie
	local m = pa and pa.module
	if not pa or not m or not m.dessus then effacer3D(t); return end
	local tapis = t.tapis
	local hautY = tapis and (tapis.Position.Y + tapis.Size.Y / 2) or (t.centre.Y + 0.05)
	local rot = tapis and tapis.CFrame.Rotation or CFrame.new()
	if not t.objets3D or t.objets3D:GetAttribute("Partie") ~= pa.id then
		effacer3D(t)
		local f = Instance.new("Folder"); f.Name = "CartesSurTable"; f:SetAttribute("Partie", pa.id); f.Parent = t.dossier
		t.objets3D = f
		local _, l = plaque("Dessus", Vector3.new(0.9, 0.03, 1.26), CFrame.new(t.centre.X, hautY + 0.03, t.centre.Z) * rot * CFrame.new(1.35, 0, 0) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(246, 243, 233), f)
		t.texte3D = { dessus = l, piles = {} }
		for k, p in ipairs(pa.joueurs) do
			local s = t.sieges[p.place] and t.sieges[p.place].seat
			if s then
				local pos = t.centre:Lerp(Vector3.new(s.Position.X, t.centre.Y, s.Position.Z), 0.5)
				local cf = CFrame.lookAt(Vector3.new(pos.X, hautY + 0.03, pos.Z), Vector3.new(s.Position.X, hautY + 0.03, s.Position.Z))
				local pile, lp = plaque("Pile" .. k, Vector3.new(0.7, 0.06, 1.0), cf, Color3.fromRGB(110, 14, 34), f)
				lp.TextColor3 = Color3.fromRGB(226, 186, 92)
				t.texte3D.piles[k] = { part = pile, texte = lp }
			end
		end
	end
	local ok, c = pcall(m.dessus, pa.etat)
	local l = t.texte3D.dessus
	if ok and c then
		local b = (c - 1) % 52
		local coul = b // 13 + 1
		l.Text = RANG3D[b % 13 + 1] .. SYM3D[coul]
		l.TextColor3 = (coul == 2 or coul == 3) and Color3.fromRGB(198, 32, 44) or Color3.fromRGB(22, 22, 28)
		l.Parent.Parent.Transparency = 0
	else l.Text = ""; l.Parent.Parent.Transparency = 1 end
	local okN, nb = pcall(function() return m.nbCartes and m.nbCartes(pa.etat) end)
	for k, pile in pairs(t.texte3D.piles) do
		local n = okN and nb and nb[k] or 0
		pile.texte.Text = (n > 0) and tostring(n) or ""
		pile.part.Transparency = (n > 0) and 0 or 1
	end
end

local function majPanneau(t)
	pcall(maj3D, t)
	local pn = t.panneau
	if not pn then return end
	local nh = #humains(t)
	if t.phase == "jeu" then
		pn.statut.Text = "Partie en cours · " .. #t.partie.joueurs .. " joueurs"; pn.cadre.Color = Color3.fromRGB(110, 220, 235)
	elseif t.phase == "fin" then
		pn.statut.Text = "Fin de partie"; pn.cadre.Color = OR
	elseif t.phase == "depart" then
		pn.statut.Text = ("Départ dans %d s · %d/%d"):format(math.max(0, math.ceil(t.finDepart - os.clock())), nh, t.max); pn.cadre.Color = Color3.fromRGB(90, 210, 120)
	elseif t.prive and t.hote then
		pn.statut.Text = ("Hôte : %s · %d/%d"):format(nomCourt(t.hote), nh, t.max); pn.cadre.Color = OR
	else
		pn.statut.Text = (nh == 0) and (t.prive and "Libre · entre amis" or ("Table libre · " .. t.max .. " places")) or ("En attente · %d/%d"):format(nh, t.max); pn.cadre.Color = OR
	end
end

local function majInvites(t)
	-- une place se prend seulement quand la table n'est pas en partie et que la chaise est libre
	for i, s in ipairs(t.sieges) do
		local libre = (t.places[i] == nil) and (t.phase == "attente" or t.phase == "depart")
		s.prompt.Enabled = libre
	end
end

-- ===================== Envois au client =====================
local function vueSalle(t, moi)
	local places = {}
	for i = 1, t.max do
		local o = t.places[i]
		places[i] = o and o.joueur and { nom = nomCourt(o.joueur), pret = o.pret, moi = (o.joueur == moi) } or false
	end
	local j = JEUX[t.jeu]
	-- salon prive : l'hote voit les joueurs du serveur qu'il peut inviter
	local invitables = nil
	if t.prive and t.hote == moi then
		invitables = {}
		for _, p in ipairs(Players:GetPlayers()) do
			local a = assis[p]
			if p ~= moi and not (a and a.table == t) and #invitables < 8 then
				invitables[#invitables + 1] = { id = p.UserId, nom = nomCourt(p), invite = t.invites[p.UserId] == true }
			end
		end
	end
	return {
		t = "salle", table = t.id, jeu = t.jeu, nomJeu = t.titre or j.nom, regle = j.regle, min = j.min, max = t.max,
		prive = t.prive == true, hote = t.hote and nomCourt(t.hote) or nil, moiHote = (t.prive and t.hote == moi) or false, invitables = invitables,
		phase = t.phase, depart = (t.phase == "depart") and math.max(0, math.ceil(t.finDepart - os.clock())) or nil,
		ordis = ordisPrevus(t), ordisDemandes = t.ordis, completerAuto = j.completerAuto == true,
		places = places, pretsTous = (nbPrets(t) == #humains(t)),
	}
end
local function envoyerSalle(t)
	for _, h in ipairs(humains(t)) do Etat:FireClient(h.o.joueur, vueSalle(t, h.o.joueur)) end
	majPanneau(t)
end

-- la vue d'un joueur ne change que si la partie a change (version) : on la garde en cache entre deux envois
local function vueJeu(pa, k)
	if pa.cacheVersion ~= pa.version then pa.cacheVersion = pa.version; pa.cacheVues = {} end
	local v = pa.cacheVues[k]
	if v == nil then v = pa.module.vue(pa.etat, k); pa.cacheVues[k] = v end
	return v
end
local function vuePartie(t, k)
	local pa = t.partie
	local m = pa.module
	local tourDe = m.tour(pa.etat)
	local joueurs = {}
	local pub = m.vuePublique and m.vuePublique(pa.etat) or {}
	for i, p in ipairs(pa.joueurs) do
		joueurs[i] = { nom = p.nom, ordi = p.ordi == true, remplace = p.remplace == true, moi = (i == k), info = pub[i] }
	end
	return {
		t = "partie", table = t.id, jeu = t.jeu, nomJeu = JEUX[t.jeu].nom, moi = k, joueurs = joueurs, tour = tourDe,
		finTour = (tourDe and not pa.joueurs[tourDe].ordi) and math.max(0, math.ceil(R.tour - (os.clock() - pa.debutTour))) or nil,
		vue = vueJeu(pa, k), journal = table.clone(pa.journal),
	}
end
local function envoyerPartie(t)
	if not t.partie then return end
	for k, p in ipairs(t.partie.joueurs) do
		if p.joueur and not p.ordi and p.joueur.Parent then Etat:FireClient(p.joueur, vuePartie(t, k)) end
	end
	majPanneau(t)
end
local function noter(t, txt)
	t.partie.version = (t.partie.version or 0) + 1
	local j = t.partie.journal
	j[#j + 1] = txt
	while #j > R.journal do table.remove(j, 1) end
end

-- textes renvoyes par un module : "texte" (prefixe du nom du joueur k), { k = j, t = "..." } (prefixe du joueur j)
-- ou { t = "..." } (sans nom)
local function noterTextes(t, k, txt)
	local pa = t.partie
	local function un(l)
		if type(l) == "string" then noter(t, pa.joueurs[k].nom .. " " .. l)
		elseif type(l) == "table" and type(l.t) == "string" then
			local j = l.k and pa.joueurs[l.k]
			noter(t, (j and (j.nom .. " ") or "") .. l.t)
		end
	end
	if type(txt) == "table" and txt.t == nil then for _, l in ipairs(txt) do un(l) end elseif txt then un(txt) end
end

-- ===================== Gestes du personnage =====================
local function humanoide(player)
	local c = player.Character
	return c and c:FindFirstChildOfClass("Humanoid"), c and c:FindFirstChild("HumanoidRootPart")
end
local function lever(player, raison)
	local a = assis[player]
	if not a then return end
	assis[player] = nil
	dernierLever[player] = os.clock()
	local t, i = a.table, a.place
	if t.places[i] and t.places[i].joueur == player then t.places[i] = nil end
	player:SetAttribute("CartesMultiTable", nil)
	-- salon prive : l'hote qui part passe la main au premier joueur encore assis
	if t.prive and t.hote == player then
		local hs = humains(t)
		t.hote = hs[1] and hs[1].o.joueur or nil
		if not t.hote then t.invites = {} end
	end
	-- en pleine partie : l'ordinateur prend sa place pour que la partie continue
	local k, p = participant(t, player)
	if p then
		p.ordi = true; p.remplace = true; p.joueur = nil
		local ancien = p.nom
		p.nom = "Ordinateur"
		if t.phase == "jeu" then noter(t, ancien .. " a quitté la table : l'ordinateur prend sa place.") end
	end
	-- remettre le personnage debout
	local hum = humanoide(player)
	local s = t.sieges[i] and t.sieges[i].seat
	if s then local w = s:FindFirstChild("SeatWeld"); if w then w:Destroy() end end
	if hum and hum.SeatPart == s then hum.Sit = false end
	if player.Parent then Etat:FireClient(player, { t = "ferme", raison = raison }) end
	-- plus aucun vrai joueur dans la partie : on l'arrete
	if t.partie then
		local reste = false
		for _, q in ipairs(t.partie.joueurs) do if q.joueur and not q.ordi then reste = true end end
		if not reste then t.partie = nil; t.phase = "attente"; t.ordis = 0 end
	end
	if #humains(t) == 0 and t.phase ~= "jeu" and t.phase ~= "fin" then t.phase = "attente"; t.ordis = 0 end
	majInvites(t)
	if t.phase == "jeu" then envoyerPartie(t) else envoyerSalle(t) end
end

local function asseoir(player, t, i, sansDistance)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then return false, "joueur" end
	if assis[player] then return false, "deja_assis" end
	if t.phase ~= "attente" and t.phase ~= "depart" then return false, "partie_en_cours" end
	if t.places[i] then return false, "occupe" end
	if os.clock() - (dernierLever[player] or -10) < 1.5 then return false, "trop_tot" end
	if player:GetAttribute("CartesWS") ~= nil then return false, "autre_jeu" end
	local hum, hrp = humanoide(player)
	if not hum or hum.Health <= 0 or not hrp then return false, "personnage" end
	if hum.SeatPart then return false, "deja_assis" end
	local seat = t.sieges[i].seat
	if not sansDistance and (hrp.Position - seat.Position).Magnitude > R.distance then return false, "trop_loin" end
	-- salon prive : reserve aux amis Roblox de l'hote et aux joueurs qu'il a invites
	if t.prive and t.hote and t.hote.Parent and assis[t.hote] and player ~= t.hote and not t.invites[player.UserId] then
		local ami = false
		pcall(function() ami = player:IsFriendsWith(t.hote.UserId) end)
		if not ami then
			Etat:FireClient(player, { t = "info", texte = ("Salon privé de %s : il faut être son ami Roblox ou avoir été invité."):format(nomCourt(t.hote)) })
			return false, "prive"
		end
	end
	if t.prive and not (t.hote and t.hote.Parent and assis[t.hote] and assis[t.hote].table == t) then t.hote = player end
	t.places[i] = { joueur = player, pret = false }
	assis[player] = { table = t, place = i }
	player:SetAttribute("CartesMultiTable", t.id)
	seat:Sit(hum)
	majInvites(t)
	envoyerSalle(t)
	return true
end

-- ===================== Recompenses =====================
-- Credits selon le classement (plafond des cartes), XP, statistiques, missions et XP des compagnons.
-- Recompense complete seulement avec au moins 2 vrais joueurs au depart (sinon moitie).
-- Economie V2 (EconomieConfig.PARTIES) : aucune recompense sans participation reelle (au moins 3 coups joues soi-meme,
-- hors coups automatiques) ni pour une partie de moins de 30 s ; gains soumis au rendement decroissant (Recompenses).
local function recompenser(t, pa, rangOf, nbRangs)
	local gains = {}
	local duree = os.clock() - (pa.debut or os.clock())
	local seul = (pa.humainsDepart or 1) < 2
	for k, p in ipairs(pa.joueurs) do
		if p.joueur and not p.ordi and p.joueur.Parent then
			local rang = rangOf[k] or nbRangs
			local ratio = (nbRangs <= 1) and 1 or (0.25 + 0.75 * (nbRangs - rang) / (nbRangs - 1))
			local credits = CFG.RecompenseArcade(t.jeu, ratio)
			local PP = CFG.ECONOMIE.PARTIES
			if seul then credits = math.floor(credits * PP.CARTES_MULTI_SEUL) end
			if duree < d(PP.CARTES_MULTI_DUREE_MIN) then credits = 0 end   -- partie trop courte : rien
			local participation = (p.coups or 0) >= PP.CARTES_MULTI_COUPS_MIN
			if not participation then credits = 0 end                      -- aucun coup joue soi-meme : rien
			local xp = math.floor(credits * CFG.ARCADE.XP_PAR_CREDIT)
			local g = { credits = 0, xp = 0, voulu = credits, seul = seul, simule = gainsSimules, rang = rang, sansParticipation = not participation }
			if gainsSimules then
				g.credits, g.xp = credits, xp
			else
				local pl = p.joueur
				pcall(function()
					local Recompenses = require(script.Parent:WaitForChild("Recompenses"))
					g.credits, g.xp = Recompenses.Donner(pl, credits, xp, "arcade:" .. t.jeu)
				end)
				pcall(function() require(script.Parent:WaitForChild("Statistiques")).FinPartie(pl, t.jeu, rang == 1, nil, false) end)
				pcall(function()
					local sig = SS:FindFirstChild("CompagnonsGagnerXP")
					if sig and duree >= d(30) then sig:Fire(pl, { id = "cartes:" .. pa.id .. ":" .. pl.UserId, jeu = t.jeu, victoire = rang == 1, record = false, duree = duree }) end
				end)
			end
			g.plafond = (g.credits or 0) < credits
			gains[k] = g
			derniersGains[p.joueur.UserId] = g
		end
	end
	return gains
end

-- ===================== Partie =====================
local function finir(t)
	local pa = t.partie
	if not pa or pa.finie then return end
	pa.finie = true
	t.phase = "fin"
	local ok, classement = pcall(pa.module.classement, pa.etat)
	if not ok then classement = {} end
	local lignes = {}
	local okI, infos = pcall(function() return pa.module.infoFin and pa.module.infoFin(pa.etat) end)
	local okR, rangs = pcall(function() return pa.module.rangs and pa.module.rangs(pa.etat) end)
	for rang, k in ipairs(classement) do
		local p = pa.joueurs[k]
		if p then lignes[#lignes + 1] = { rang = (okR and rangs and rangs[k]) or rang, nom = p.nom, ordi = p.ordi == true, k = k, info = okI and infos and infos[k] or nil } end
	end
	local rangOf, nbRangs = {}, 1
	for _, l in ipairs(lignes) do rangOf[l.k] = l.rang; nbRangs = math.max(nbRangs, l.rang) end
	local okG, gains = pcall(recompenser, t, pa, rangOf, nbRangs)
	if not okG then warn("[CartesMulti] recompenses : " .. tostring(gains)); gains = {} end
	for k, p in ipairs(pa.joueurs) do
		if p.joueur and not p.ordi and p.joueur.Parent then
			Etat:FireClient(p.joueur, { t = "resultat", table = t.id, nomJeu = t.titre or JEUX[t.jeu].nom, moi = k, classement = lignes, retour = R.finPause, detail = pa.module.resultat and pa.module.resultat(pa.etat, k) or nil, gains = gains[k] })
		end
	end
	majPanneau(t)
	local idPartie = pa.id
	task.delay(d(R.finPause), function()
		if t.partie and t.partie.id == idPartie then
			t.partie = nil; t.phase = "attente"; t.ordis = 0
			for _, h in ipairs(humains(t)) do h.o.pret = false end
			majInvites(t); envoyerSalle(t)
		end
	end)
end

local function lancer(t)
	-- les joueurs pas prets quittent la table au depart
	for _, h in ipairs(humains(t)) do
		if not h.o.pret then lever(h.o.joueur, "pas_pret") end
	end
	local hs = humains(t)
	local j = JEUX[t.jeu]
	if #hs == 0 then t.phase = "attente"; majInvites(t); envoyerSalle(t); return end
	local module = moduleDe(t)
	if not module then
		t.phase = "attente"
		for _, h in ipairs(hs) do h.o.pret = false; Etat:FireClient(h.o.joueur, { t = "info", texte = j.nom .. " à plusieurs arrive très bientôt : les règles sont en cours d'installation." }) end
		majInvites(t); envoyerSalle(t)
		return
	end
	-- participants dans l'ordre des chaises (sens des aiguilles d'une montre) ; l'ordinateur prend les places libres
	local nbOrdis = ordisPrevus(t)
	local joueurs, nOrdi = {}, 0
	for i = 1, t.max do
		local o = t.places[i]
		if o and o.joueur then
			joueurs[#joueurs + 1] = { place = i, joueur = o.joueur, nom = nomCourt(o.joueur), absences = 0 }
		elseif nOrdi < nbOrdis then
			nOrdi += 1
			joueurs[#joueurs + 1] = { place = i, ordi = true, nom = "Ordinateur " .. nOrdi, absences = 0 }
		end
	end
	if #joueurs < j.min then
		t.phase = "attente"; majInvites(t); envoyerSalle(t); return
	end
	local ok, etat = pcall(module.nouveau, #joueurs, Random.new(), { jeu = t.jeu })
	if not ok then warn("[CartesMulti] nouvelle partie : " .. tostring(etat)); t.phase = "attente"; envoyerSalle(t); return end
	t.partie = { id = HttpService:GenerateGUID(false), module = module, etat = etat, joueurs = joueurs, journal = {}, debutTour = os.clock(), dernierTour = nil, ordiA = nil, humainsDepart = #hs, debut = os.clock() }
	t.phase = "jeu"
	noter(t, "La partie commence !")
	majInvites(t)
	envoyerPartie(t)
end

-- coup de l'ordinateur (ou coup automatique quand le temps est ecoule)
local function coupOrdi(t, k, automatique)
	local pa = t.partie
	local f = automatique and (pa.module.auto or pa.module.ia) or pa.module.ia
	local ok, txt = pcall(f, pa.etat, k)
	if not ok then warn("[CartesMulti] coup ordinateur : " .. tostring(txt)); return end
	noterTextes(t, k, txt)
end

local function avancer(t)
	local pa = t.partie
	if not pa or pa.finie then return end
	local m = pa.module
	if m.fini(pa.etat) then finir(t); return end
	local k = m.tour(pa.etat)
	if not k then return end
	if k ~= pa.dernierTour then pa.dernierTour = k; pa.debutTour = os.clock(); pa.ordiA = nil; envoyerPartie(t) end
	local p = pa.joueurs[k]
	if p.ordi then
		if not pa.ordiA then pa.ordiA = os.clock() + d(R.pauseOrdiMin + math.random() * (R.pauseOrdiMax - R.pauseOrdiMin)) end
		if os.clock() >= pa.ordiA then
			pa.ordiA = nil
			coupOrdi(t, k, false)
			pa.debutTour = os.clock(); pa.dernierTour = nil
			if m.fini(pa.etat) then finir(t) else envoyerPartie(t) end
		end
	elseif os.clock() - pa.debutTour >= d(R.tour) then
		-- temps ecoule : coup automatique, et remplacement apres plusieurs absences
		p.absences += 1
		noter(t, p.nom .. " n'a pas joué à temps.")
		coupOrdi(t, k, true)
		pa.debutTour = os.clock(); pa.dernierTour = nil
		if p.absences >= R.absencesMax and p.joueur then
			local pl = p.joueur
			lever(pl, "absent")
		end
		if t.partie and m.fini(pa.etat) then finir(t) elseif t.partie then envoyerPartie(t) end
	end
end

-- ===================== Salle d'attente : depart =====================
local function peutPartir(t)
	local j = JEUX[t.jeu]
	local prets = nbPrets(t)
	if prets < 1 then return false end
	return prets + ordisPrevus(t) >= j.min
end
local function majDepart(t)
	if t.phase == "attente" then
		if peutPartir(t) then
			t.phase = "depart"
			local tous = nbPrets(t) == #humains(t) and (#humains(t) + ordisPrevus(t) >= JEUX[t.jeu].min) and (JEUX[t.jeu].completerAuto ~= true or #humains(t) == t.max)
			t.finDepart = os.clock() + d(tous and R.departTousPrets or R.departAttente)
			t.dernierEnvoi = nil
		end
	elseif t.phase == "depart" then
		if not peutPartir(t) then t.phase = "attente"; envoyerSalle(t); return end
		-- tout le monde vient de se declarer pret : on raccourcit
		local tous = nbPrets(t) == #humains(t) and (JEUX[t.jeu].completerAuto ~= true or #humains(t) == t.max)
		if tous then t.finDepart = math.min(t.finDepart, os.clock() + d(R.departTousPrets)) end
		if os.clock() >= t.finDepart then lancer(t); return end
		local s = math.ceil(t.finDepart - os.clock())
		if s ~= t.dernierEnvoi then t.dernierEnvoi = s; envoyerSalle(t) end
	end
end

-- ===================== Actions du joueur =====================
Action.OnServerEvent:Connect(function(player, typ, a)
	if type(typ) ~= "string" then return end
	local tt = os.clock()
	local r = taux[player]
	if not r or tt - r.t0 > 1 then r = { t0 = tt, n = 0 }; taux[player] = r end
	r.n += 1
	if r.n > 12 then return end
	local as = assis[player]
	if not as then return end
	local t = as.table
	if typ == "quitter" then lever(player, "quitte"); return end
	if typ == "pret" then
		if t.phase ~= "attente" and t.phase ~= "depart" then return end
		local o = t.places[as.place]
		if o then o.pret = (a == true) end
		majDepart(t); envoyerSalle(t)
		return
	end
	if typ == "ordi" then
		if t.phase ~= "attente" and t.phase ~= "depart" then return end
		if JEUX[t.jeu].completerAuto then return end
		if a ~= 1 and a ~= -1 then return end
		t.ordis = math.clamp(t.ordis + a, 0, t.max - #humains(t))
		majDepart(t); envoyerSalle(t)
		return
	end
	if typ == "inviter" then
		-- salon prive : seul l'hote invite ; un meme joueur au plus toutes les 20 s
		if not t.prive or t.hote ~= player or type(a) ~= "number" then return end
		local cible = Players:GetPlayerByUserId(a)
		if not cible or cible == player then return end
		t.dernieresInvit = t.dernieresInvit or {}
		if os.clock() - (t.dernieresInvit[a] or -100) < 20 then return end
		t.dernieresInvit[a] = os.clock()
		t.invites[a] = true
		Etat:FireClient(cible, { t = "info", texte = ("%s t'invite à une belote dans un salon privé (3e étage, Salons privés)."):format(nomCourt(player)) })
		envoyerSalle(t)
		return
	end
	if typ == "jeu" then
		local pa = t.partie
		if t.phase ~= "jeu" or not pa or pa.finie then return end
		local k, p = participant(t, player)
		if not k or p.ordi then return end
		if type(a) ~= "table" then return end
		local ok, code, txt = pa.module.action(pa.etat, k, a)
		if not ok then Etat:FireClient(player, { t = "erreur", code = code }); return end
		p.absences = 0
		p.coups = (p.coups or 0) + 1   -- Economie V2 : participation reelle (coups joues soi-meme)
		pa.debutTour = os.clock()
		noterTextes(t, k, txt)
		if pa.module.fini(pa.etat) then finir(t) else envoyerPartie(t) end
		return
	end
end)

-- ===================== Construction des tables =====================
local function construire(dossier, num, jeu, tapis, nomAssise, opts)
	opts = opts or {}
	do
		local centre = tapis and tapis.Position or dossier:GetPivot().Position
		local assises = {}
		for _, p in ipairs(dossier:GetChildren()) do if p:IsA("BasePart") and p.Name == nomAssise then assises[#assises + 1] = p end end
		local function angle(p) return math.atan2(p.Position.Z - centre.Z, p.Position.X - centre.X) end
		table.sort(assises, function(a, b) return angle(a) < angle(b) end)
		local t = { id = num, jeu = jeu, dossier = dossier, centre = centre, tapis = tapis, sieges = {}, places = {}, phase = "attente", ordis = 0, max = math.min(#assises, JEUX[jeu].max),
			prive = opts.prive, titre = opts.titre, invites = {} }
		for i, a in ipairs(assises) do
			if i > t.max then break end
			local seat = Instance.new("Seat")
			seat.Name = "SiegeCartes"; seat.Size = Vector3.new(1.8, 0.2, 1.8); seat.Transparency = 1
			seat.Anchored = true; seat.CanCollide = false; seat.CanTouch = false; seat.CanQuery = false
			local pos = Vector3.new(a.Position.X, a.Position.Y + a.Size.Y / 2 - 0.1, a.Position.Z)
			-- la chaise regarde le centre de la table
			seat.CFrame = CFrame.lookAt(pos, Vector3.new(centre.X, pos.Y, centre.Z))
			seat:SetAttribute("Table", num); seat:SetAttribute("Place", i)
			seat.Parent = dossier
			local pp = Instance.new("ProximityPrompt")
			pp.Name = "PromptCartes"; pp.ActionText = "S'asseoir"; pp.ObjectText = opts.prive and ("Salon privé · " .. JEUX[jeu].nom) or (JEUX[jeu].nom .. " · table " .. num)
			pp.KeyboardKeyCode = Enum.KeyCode.E; pp.HoldDuration = 0; pp.MaxActivationDistance = 7; pp.RequiresLineOfSight = false
			pp.Parent = seat
			local ti = i
			pp.Triggered:Connect(function(plr) asseoir(plr, t, ti) end)
			-- se lever physiquement (saut, chute...) = quitter la table
			seat:GetPropertyChangedSignal("Occupant"):Connect(function()
				if seat.Occupant then return end
				local o = t.places[ti]
				if o and o.joueur and assis[o.joueur] and assis[o.joueur].place == ti then
					local pl = o.joueur
					task.delay(0.3, function()
						if seat.Occupant == nil and assis[pl] and assis[pl].table == t and assis[pl].place == ti then lever(pl, "debout") end
					end)
				end
			end)
			t.sieges[i] = { seat = seat, prompt = pp }
		end
		creerPanneau(t)
		tables[#tables + 1] = t; parId[num] = t
		majInvites(t); majPanneau(t)
	end
end
for _, dossier in ipairs(SALLE:GetChildren()) do
	local num, places = dossier.Name:match("^Table(%d+)_(%d+)places$")
	num, places = tonumber(num), tonumber(places)
	local jeu = places and JEU_PAR_PLACES[places]
	if num and jeu then construire(dossier, num, jeu, dossier:FindFirstChild("Tapis"), "Assise") end
end
-- salons prives du 3e etage : belote entre amis (tables 101 a 104)
local SALONS = workspace.GrandCasino:FindFirstChild("Niveau3_Poker")
if SALONS then
	for i, nomS in ipairs({ "SalonPrive_I", "SalonPrive_II", "SalonPrive_III", "SalonPrive_IV" }) do
		local s = SALONS:FindFirstChild(nomS)
		if s and s:FindFirstChild("TablePrivee") then
			construire(s, 100 + i, "belote", s.TablePrivee, "ChaiseAssise", { prive = true, titre = "Belote · salon privé" })
		end
	end
end
table.sort(tables, function(a, b) return a.id < b.id end)

-- boucle des tables (attente, depart, tours)
task.spawn(function()
	while true do
		task.wait(0.25)
		for _, t in ipairs(tables) do
			local ok, err = pcall(function()
				if t.phase == "attente" or t.phase == "depart" then majDepart(t)
				elseif t.phase == "jeu" then
					avancer(t)
					-- minuteur visible : une mise a jour par seconde
					local pa = t.partie
					if pa then
						local s = math.floor(os.clock() - pa.debutTour)
						if s ~= pa.derniereSeconde then pa.derniereSeconde = s; envoyerPartie(t) end
					end
				end
			end)
			if not ok then warn("[CartesMulti] table " .. t.id .. " : " .. tostring(err)) end
		end
	end
end)

-- departs du serveur
local function brancherJoueur(p)
	p.CharacterRemoving:Connect(function() if assis[p] then lever(p, "personnage") end end)
	p.CharacterAdded:Connect(function(c)
		local hum = c:WaitForChild("Humanoid", 10)
		if hum then hum.Died:Connect(function() if assis[p] then lever(p, "personnage") end end) end
	end)
end
Players.PlayerAdded:Connect(brancherJoueur)
for _, p in ipairs(Players:GetPlayers()) do brancherJoueur(p) end
Players.PlayerRemoving:Connect(function(p)
	if assis[p] then lever(p, "depart") end
	taux[p] = nil; dernierLever[p] = nil
end)

-- passerelle de TEST (Studio uniquement)
if RunService:IsStudio() then
	local bf = SS:FindFirstChild("TestCartesMulti") or Instance.new("BindableFunction")
	bf.Name = "TestCartesMulti"; bf.Parent = SS
	bf.OnInvoke = function(cmd, a, b, c)
		if cmd == "tables" then
			local l = {}
			for _, t in ipairs(tables) do l[#l + 1] = { id = t.id, jeu = t.jeu, max = t.max, phase = t.phase, humains = #humains(t) } end
			return l
		elseif cmd == "siege" then
			local t = parId[a]; return t and t.sieges[b] and t.sieges[b].seat
		elseif cmd == "asseoir" then
			return asseoir(a, parId[b], c, true)
		elseif cmd == "moduleTest" then
			modulesTest[a] = b and require(b) or nil; return true
		elseif cmd == "vitesse" then
			vitesseTest = a; return true
		elseif cmd == "gainsSimules" then
			gainsSimules = a == true; return true
		elseif cmd == "derniersGains" then
			return derniersGains[a]
		elseif cmd == "hote" then
			local t = parId[a]; return t and t.hote and t.hote.Name, t and t.invites
		elseif cmd == "etat" then
			local t = parId[a]
			if not t then return nil end
			local r = { phase = t.phase, ordis = t.ordis, humains = #humains(t), prets = nbPrets(t), prompts = {} }
			for i, s in ipairs(t.sieges) do r.prompts[i] = s.prompt.Enabled end
			if t.partie then
				r.joueurs = {}
				for k, p in ipairs(t.partie.joueurs) do r.joueurs[k] = { nom = p.nom, ordi = p.ordi == true, remplace = p.remplace == true, place = p.place, absences = p.absences } end
				r.journal = table.clone(t.partie.journal)
				r.tour = t.partie.module.tour(t.partie.etat)
			end
			return r
		elseif cmd == "assis" then
			local x = assis[a]; return x and { table = x.table.id, place = x.place }
		elseif cmd == "main" then
			-- Studio : impose une situation (main d'un joueur, carte du dessus, tour)
			local t = parId[a]
			if not t or not t.partie then return false end
			local e = t.partie.etat
			if c.main then e.mains[b] = c.main end
			if c.dessus then table.insert(e.defausse, c.dessus) end
			if c.tour then e.tourDe = c.tour end
			e.imposee = nil; e.aPiocher = c.aPiocher or 0
			t.partie.dernierTour = nil
			t.partie.version = (t.partie.version or 0) + 1
			envoyerPartie(t)
			return true
		end
	end
end

print(("[CartesMulti] salle des cartes du 3e etage prete : %d tables"):format(#tables))
