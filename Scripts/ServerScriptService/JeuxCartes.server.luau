-- JeuxCartes : jeux de cartes du Salon des cartes (niveau 2) : Huit americain et Rami contre l'ordinateur.
-- AUCUNE MISE, aucun jeton : on joue pour le plaisir, la recompense depend du resultat (comme l'arcade).
-- Mode Defi : l'ordinateur joue mieux ; victoire = recompense x2 ; defaite = rien perdu.
-- Tout est valide cote serveur : le client n'envoie que des intentions (carte choisie, pioche...).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Regles = require(script.Parent:WaitForChild("CartesRegles"))
local Recompenses = require(script.Parent:WaitForChild("Recompenses"))
local CFG = require(RS:WaitForChild("CasinoConfig"))
local Huit, Rami = Regles.Huit, Regles.Rami
local nom, symbole = Regles.nom, Regles.nomCouleur

local remotes = Instance.new("Folder"); remotes.Name = "CartesRemotes"; remotes.Parent = RS
local Update = Instance.new("RemoteEvent"); Update.Name = "CartesUpdate"; Update.Parent = remotes
local Action = Instance.new("RemoteEvent"); Action.Name = "CartesAction"; Action.Parent = remotes

local TITRES = { huit_americain = "Huit américain", rami = "Rami" }
local REGLES_COURTES = {
	huit_americain = "Jouez une carte de la même couleur ou du même rang. Le 8 change la couleur, le 2 fait piocher, le Valet fait rejouer. Videz votre main !",
	rami = "Formez des suites et des brelans. Piochez, puis défaussez une carte. Posez quand vos cartes isolées valent 10 points ou moins.",
}
local sessions, occupe, derniereFin, taux, prompts = {}, {}, {}, {}, {}
local pauseTest = nil   -- Studio uniquement : accelere l'ordinateur pour les tests

-- ===== Outils =====
local function copie(t) local r = {}; for i, v in ipairs(t) do r[i] = v end; return r end
local function trier(t)
	table.sort(t, function(a, b)
		local ca, cb = Regles.couleur(a), Regles.couleur(b)
		if ca ~= cb then return ca < cb end
		return Regles.rang(a) < Regles.rang(b)
	end)
	return t
end
local function indexDe(main, id) for i, c in ipairs(main) do if c == id then return i end end return nil end
local function entier(v, a, b) return type(v) == "number" and v == v and v % 1 == 0 and v >= a and v <= b end

local function setFrozen(player, frozen)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	if frozen then
		if player:GetAttribute("CartesWS") == nil then
			player:SetAttribute("CartesWS", hum.WalkSpeed); player:SetAttribute("CartesJP", hum.JumpPower); player:SetAttribute("CartesJH", hum.JumpHeight)
		end
		hum.WalkSpeed = 0; hum.JumpPower = 0; hum.JumpHeight = 0
	else
		local ws = player:GetAttribute("CartesWS")
		if ws ~= nil then
			hum.WalkSpeed = ws; hum.JumpPower = player:GetAttribute("CartesJP") or 50; hum.JumpHeight = player:GetAttribute("CartesJH") or 7.2
			player:SetAttribute("CartesWS", nil); player:SetAttribute("CartesJP", nil); player:SetAttribute("CartesJH", nil)
		end
	end
end

local function envoyer(s, data)
	if sessions[s.joueur] == s and not s.ferme then Update:FireClient(s.joueur, data) end
end
local function noter(s, txt)
	table.insert(s.journal, txt)
	while #s.journal > 5 do table.remove(s.journal, 1) end
end

-- ===== Vues envoyees au client =====
local function vueHuit(s)
	local e = s.etat
	local legaux = {}
	if e.tour == "joueur" and not e.fini then
		for _, i in ipairs(Huit.coupsLegaux(e, "joueur")) do legaux[#legaux + 1] = e.mains.joueur[i] end
	end
	return {
		t = "etat", jeu = "huit_americain", defi = s.defi, titre = TITRES.huit_americain,
		tour = e.tour, main = trier(copie(e.mains.joueur)), legaux = legaux, nbIA = #e.mains.ia,
		haut = Huit.haut(e), imposee = e.imposee, aPiocher = e.aPiocher, pioche = #e.pioche,
		peutPiocher = (e.tour == "joueur" and not e.fini and (e.aPiocher > 0 or #legaux == 0)),
		journal = copie(s.journal), fini = s.termine, resultat = s.resultat,
	}
end
local function vueRami(s)
	local e = s.etat
	local ana = Rami.analyse(e.mains.joueur)
	local ordre = {}
	for _, g in ipairs(ana.groupes) do for _, c in ipairs(g) do ordre[#ordre + 1] = c end end
	local reste = trier(copie(ana.reste))
	for _, c in ipairs(reste) do ordre[#ordre + 1] = c end
	local apres = nil
	if e.tour == "joueur" and e.phase == "defausser" and not e.fini then
		apres = {}
		for i, c in ipairs(e.mains.joueur) do
			if c ~= e.ramassee then apres[#apres + 1] = { c, Rami.pointsApres(e, "joueur", i) } end
		end
	end
	return {
		t = "etat", jeu = "rami", defi = s.defi, titre = TITRES.rami,
		tour = e.tour, phase = e.phase, main = ordre, groupes = ana.groupes, reste = reste, points = ana.valeurReste,
		nbIA = #e.mains.ia, haut = Rami.haut(e), pioche = #e.pioche, ramassee = e.ramassee, apres = apres,
		journal = copie(s.journal), fini = s.termine, resultat = s.resultat,
	}
end
local function envoyerEtat(s)
	if not s.etat then return end
	envoyer(s, (s.jeu == "rami") and vueRami(s) or vueHuit(s))
end
local function envoyerMode(s)
	local d = CFG.ARCADE.DEFI
	envoyer(s, {
		t = "mode", jeu = s.jeu, titre = TITRES[s.jeu], regleJeu = REGLES_COURTES[s.jeu],
		defi = d.jeux[s.jeu], mult = d.multiplicateur, regle = d.regle,
		recompenseMax = CFG.ARCADE.categories.cartes.max,
	})
end

-- ===== Fin de partie et recompense =====
local function recompense(s)
	local e = s.etat
	local ratio
	if s.jeu == "huit_americain" then ratio = math.clamp(0.3 + 0.1 * #e.mains.ia, 0, 1)
	else ratio = math.clamp(0.3 + ((e.resultat and e.resultat.points) or 0) / 45, 0, 1) end
	local credits = CFG.RecompenseArcade(s.jeu, ratio)
	if s.defi then credits = credits * CFG.ARCADE.DEFI.multiplicateur end
	local xp = math.floor(credits * CFG.ARCADE.XP_PAR_CREDIT)
	local raison = "arcade:" .. s.jeu .. (s.defi and ":defi" or "")
	local donne, xpDonne = Recompenses.Donner(s.joueur, credits, xp, raison)
	return donne, xpDonne, credits, ratio
end

local function terminer(s)
	if s.termine then return end
	s.termine = true
	pcall(function() require(script.Parent:WaitForChild("Statistiques")).FinPartie(s.joueur, s.jeu, s.etat and s.etat.gagnant == "joueur", nil, s.defi) end)
	local e = s.etat
	local res = { gagnant = e.gagnant, defi = s.defi, credits = 0, xp = 0, plafond = false }
	if e.gagnant == "joueur" then
		local donne, xp, voulu = recompense(s)
		res.credits, res.xp = donne, xp
		res.plafond = donne < voulu
	end
	if s.jeu == "huit_americain" then
		res.cartesIA = #e.mains.ia
	else
		local r = e.resultat or {}
		res.nul = r.nul; res.gin = r.gin; res.sousCoupe = r.sousCoupe; res.points = r.points
		res.pointsJoueur = (r.poseur == "joueur") and r.pointsPoseur or r.pointsAdversaire
		res.pointsIA = (r.poseur == "ia") and r.pointsPoseur or r.pointsAdversaire
		res.poseur = r.poseur
		local anaIA = Rami.analyse(e.mains.ia)
		res.groupesIA = anaIA.groupes; res.resteIA = anaIA.reste
	end
	s.resultat = res
	envoyerEtat(s)
end

local function fermer(s)
	if s.ferme then return end
	s.ferme = true
	if sessions[s.joueur] == s then sessions[s.joueur] = nil end
	if occupe[s.siege] == s.joueur then occupe[s.siege] = nil end
	local pp = prompts[s.siege]
	if pp then pp.Enabled = true end
	derniereFin[s.joueur] = os.clock()
	if s.joueur.Parent then
		setFrozen(s.joueur, false)
		Update:FireClient(s.joueur, { t = "ferme" })
	end
end

-- ===== Tour de l'ordinateur (avec des pauses pour qu'on voie ce qu'il fait) =====
local function jouerIA(s)
	if s.iaEnCours then return end
	s.iaEnCours = true
	task.spawn(function()
		while not s.ferme and s.etat and not s.etat.fini and s.etat.tour == "ia" do
			task.wait(pauseTest or (0.9 + math.random() * 0.5))
			if s.ferme or sessions[s.joueur] ~= s then break end
			local e = s.etat
			if s.jeu == "huit_americain" then
				local r = Huit.etapeIA(e)
				if r.type == "piocher" then
					if r.code == "penalite" then noter(s, ("L'ordinateur pioche %d carte%s."):format(r.extra or 0, (r.extra or 0) > 1 and "s" or ""))
					elseif r.code == "pioche" then noter(s, "L'ordinateur pioche une carte.")
					else noter(s, "L'ordinateur passe son tour.") end
				else
					local t = "L'ordinateur joue " .. nom(r.carte)
					if r.choix then t = t .. " et choisit " .. symbole(r.choix) end
					if r.code == "rejoue" then t = t .. " (vous passez, il rejoue)" end
					noter(s, t .. ".")
				end
			else
				for _, ev in ipairs(Rami.tourIA(e)) do
					if ev.type == "pioche" then noter(s, "L'ordinateur pioche.")
					elseif ev.type == "ramasse" then noter(s, "L'ordinateur ramasse " .. nom(ev.carte) .. ".")
					elseif ev.type == "defausse" then noter(s, "L'ordinateur défausse " .. nom(ev.carte) .. ".")
					elseif ev.type == "pose" then noter(s, "L'ordinateur pose : la manche est terminée.")
					end
				end
			end
			if e.fini then terminer(s) else envoyerEtat(s) end
		end
		s.iaEnCours = false
	end)
end

local function apresAction(s)
	local e = s.etat
	if e.fini then terminer(s); return end
	envoyerEtat(s)
	if e.tour == "ia" then jouerIA(s) end
end

-- ===== Actions du joueur =====
local function traiter(player, a)
	local s = sessions[player]
	if not s or s.ferme then return false, "aucune_session" end
	local t = os.clock()
	local r = taux[player]
	if not r or t - r.t0 > 1 then r = { t0 = t, n = 0 }; taux[player] = r end
	r.n += 1
	if r.n > 14 then return false, "trop_rapide" end
	if type(a) ~= "table" then return false, "format" end
	local tp = a.type
	if tp == "quit" then fermer(s); return true end
	if tp == "mode" then
		if s.phase ~= "mode" then return false, "deja_commence" end
		s.defi = (a.defi == true)
		s.etat = (s.jeu == "rami") and Rami.nouveau(Random.new(), s.defi) or Huit.nouveau(Random.new(), s.defi)
		s.phase = "jeu"; s.termine = false; s.resultat = nil; s.journal = {}
		noter(s, "La partie commence. À vous de jouer !")
		envoyerEtat(s)
		return true
	end
	if tp == "rejouer" then
		if s.phase ~= "jeu" or not s.termine then return false, "partie_en_cours" end
		s.phase = "mode"; s.etat = nil; s.resultat = nil; s.termine = false
		envoyerMode(s)
		return true
	end
	if s.phase ~= "jeu" or s.termine or not s.etat then return false, "pas_en_jeu" end
	local e = s.etat
	if e.tour ~= "joueur" then return false, "pas_ton_tour" end
	local ok, code, extra
	if s.jeu == "huit_americain" then
		if tp == "jouer" then
			if not entier(a.carte, 1, 52) then return false, "format" end
			local idx = indexDe(e.mains.joueur, a.carte)
			if not idx then return false, "carte_inconnue" end
			local choix = a.couleur
			if choix ~= nil and not entier(choix, 1, 4) then return false, "format" end
			ok, code = Huit.jouer(e, "joueur", idx, choix)
			if ok then
				local txt = "Vous jouez " .. nom(a.carte)
				if Regles.rang(a.carte) == 8 and choix then txt = txt .. " et choisissez " .. symbole(choix) end
				if code == "rejoue" then txt = txt .. " (l'ordinateur passe son tour, vous rejouez)" end
				noter(s, txt .. ".")
			end
		elseif tp == "piocher" then
			ok, code, extra = Huit.piocher(e, "joueur")
			if ok then
				if code == "penalite" then noter(s, ("Vous piochez %d carte%s."):format(extra or 0, (extra or 0) > 1 and "s" or ""))
				elseif code == "pioche" then noter(s, "Vous piochez " .. nom(extra) .. ".")
				else noter(s, "Plus de cartes : vous passez.") end
			end
		else return false, "action_inconnue" end
	else
		if tp == "piocher" then
			ok, code, extra = Rami.piocher(e, "joueur")
			if ok then noter(s, (code == "nul") and "Plus de cartes à piocher." or ("Vous piochez " .. nom(extra) .. ".")) end
		elseif tp == "ramasser" then
			ok, code, extra = Rami.ramasser(e, "joueur")
			if ok then noter(s, "Vous ramassez " .. nom(extra) .. ".") end
		elseif tp == "defausser" or tp == "poser" then
			if not entier(a.carte, 1, 52) then return false, "format" end
			local idx = indexDe(e.mains.joueur, a.carte)
			if not idx then return false, "carte_inconnue" end
			if tp == "defausser" then
				ok, code = Rami.defausser(e, "joueur", idx)
				if ok then noter(s, "Vous défaussez " .. nom(a.carte) .. ".") end
			else
				ok, code = Rami.poser(e, "joueur", idx)
				if ok then noter(s, "Vous posez : la manche est terminée.") end
			end
		else return false, "action_inconnue" end
	end
	if not ok then return false, code end
	apresAction(s)
	return true
end
Action.OnServerEvent:Connect(function(player, a, b, c)
	-- le client envoie ("type", valeur1, valeur2) : on le range dans une table validee
	local d = { type = a }
	if a == "mode" then d.defi = (b == true)
	elseif a == "jouer" then d.carte = b; d.couleur = c
	elseif a == "defausser" or a == "poser" then d.carte = b end
	if type(a) ~= "string" then return end
	local ok, code = traiter(player, d)
	if not ok and code ~= "aucune_session" and code ~= "trop_rapide" then
		local s = sessions[player]
		if s and not s.ferme then Update:FireClient(player, { t = "erreur", code = code }) end
	end
end)

-- ===== Ouverture depuis une chaise =====
local function ouvrir(player, siege, sansDistance)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then return false, "joueur" end
	if sessions[player] then return false, "deja_en_jeu" end
	if occupe[siege] then return false, "occupe" end
	if os.clock() - (derniereFin[player] or -10) < 1.5 then return false, "trop_tot" end
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not hum or hum.Health <= 0 or not hrp then return false, "personnage" end
	if not sansDistance and (hrp.Position - siege.Position).Magnitude > 14 then return false, "trop_loin" end
	local jeu = siege:GetAttribute("Jeu")
	if not TITRES[jeu] then return false, "jeu_inconnu" end
	local s = { joueur = player, siege = siege, jeu = jeu, journal = {}, phase = "mode", termine = false, ferme = false, defi = false }
	sessions[player] = s; occupe[siege] = player
	local pp = prompts[siege]
	if pp then pp.Enabled = false end
	setFrozen(player, true)
	envoyerMode(s)
	return true, s
end

local function brancher(siege)
	local pp = siege:FindFirstChildOfClass("ProximityPrompt")
	if not pp or prompts[siege] then return end
	prompts[siege] = pp
	pp.Triggered:Connect(function(player) ouvrir(player, siege) end)
end
for _, siege in ipairs(CS:GetTagged("CartesSiege")) do brancher(siege) end
CS:GetInstanceAddedSignal("CartesSiege"):Connect(brancher)

Players.PlayerAdded:Connect(function(p)
	p.CharacterRemoving:Connect(function() local s = sessions[p]; if s then fermer(s) end end)
end)
for _, p in ipairs(Players:GetPlayers()) do
	p.CharacterRemoving:Connect(function() local s = sessions[p]; if s then fermer(s) end end)
end
Players.PlayerRemoving:Connect(function(p)
	local s = sessions[p]
	if s then fermer(s) end
	taux[p] = nil; derniereFin[p] = nil
end)

-- passerelle de TEST (Studio uniquement)
if RunService:IsStudio() then
	local bf = Instance.new("BindableFunction")
	bf.Name = "TestCartes"
	bf.OnInvoke = function(cmd, player, a, b)
		if cmd == "ouvrir" then
			local meilleur, d = nil, 1e9
			local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			for siege in pairs(prompts) do
				if siege:GetAttribute("Jeu") == a and not occupe[siege] then
					local dist = hrp and (hrp.Position - siege.Position).Magnitude or 0
					if dist < d then d = dist; meilleur = siege end
				end
			end
			if not meilleur then return false, "aucun_siege" end
			return ouvrir(player, meilleur, true)
		elseif cmd == "action" then
			return traiter(player, a)
		elseif cmd == "etat" then
			local s = sessions[player]
			return s and s.etat, s
		elseif cmd == "monter" then
			-- Studio : impose une situation precise (defausse, mains, tour, couleur imposee, 2 en attente)
			local s = sessions[player]
			if not s or not s.etat then return false end
			local e = s.etat
			e.defausse = a.defausse; e.mains.joueur = a.joueur; e.mains.ia = a.ia
			e.tour = a.tour or "joueur"; e.imposee = a.imposee; e.aPiocher = a.aPiocher or 0
			if a.phase then e.phase = a.phase end
			e.ramassee = a.ramassee
			e.fini = false
			local pris = {}
			for _, t in ipairs({ e.defausse, e.mains.joueur, e.mains.ia }) do for _, c in ipairs(t) do pris[c] = true end end
			e.pioche = {}
			for c = 1, 52 do if not pris[c] then table.insert(e.pioche, c) end end
			envoyerEtat(s)
			if e.tour == "ia" then jouerIA(s) end
			return true
		elseif cmd == "rafraichir" then
			local s = sessions[player]
			if s then envoyerEtat(s) end
			return true
		elseif cmd == "vitesse" then
			pauseTest = a
			return true
		elseif cmd == "attendreIA" then
			local s = sessions[player]
			local t0 = os.clock()
			while s and not s.ferme and s.etat and not s.etat.fini and s.etat.tour == "ia" and os.clock() - t0 < (a or 20) do task.wait(0.1) end
			return s and s.etat and s.etat.tour
		end
	end
	bf.Parent = game:GetService("ServerStorage")
end
print("[Cartes] salon des cartes pret : " .. #CS:GetTagged("CartesSiege") .. " chaises")
