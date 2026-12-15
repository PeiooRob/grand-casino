-- AilePrestigeJeux : noyau COMMUN des mini-jeux SOLO de l'Aile Prestige (tous les salons).
-- Architecture (voir ServerStorage.DOC_ArchitectureAilePrestige) :
--  * registre des salons : ReplicatedStorage.AilePrestige.Salons (un module de configuration par salon : acces, jeux,
--    epreuve, maitrise, attributs, monde, theme) ; un nouveau salon ne demande aucune modification de ce noyau
--  * un mini-jeu = un module de regles enfant de ce script (ID, SALON, ATTRIBUT, NB_ETOILES, CONFIG, Demarrer, Entree,
--    Maj, Resultat, Etoiles [, Record, ValeurClassement, Acces, ApresPartie]) + sa config et son client partages
--  * bornes : modeles des dossiers Salons.<Salon>.Stations (et Sanctuaire) dont l'attribut Jeu (ou JeuPrevu, pour les
--    bornes preparees avant leur jeu) correspond a l'ATTRIBUT d'un module charge
--  * progression des difficultes (D-58, 14/12/2026) : un jeu dont la config declare PROGRESSION ouvre ses difficultes
--    une a une (module partage AilePrestige.ProgressionDifficultes) ; refus "verrou_difficulte" au depart ; sans
--    PROGRESSION, rien ne change (seul Azure Network la declare)
--  * acces : conditions du registre + acces acquis definitivement (DonneesAile.AccesOk) a chaque ouverture et a chaque depart
--  * une borne = un joueur ; un joueur = une partie. Rien n'est partage entre joueurs (Aile Prestige = solo)
--  * le serveur genere, juge et compte tout ; le client n'envoie que ses appuis
--  * mode "tutoriel" du menu (15/12/2026, D-66) : un jeu dont la config declare TUTO_INACTIF et TUTO_MAX garde son menu
--    ouvert pendant son tutoriel (commandes "tutoDebut" et "tutoActivite") ; le serveur reste maitre des delais :
--    fermeture apres TUTO_INACTIF s sans activite ou TUTO_MAX s au total (compte depuis le PREMIER tutoDebut du menu,
--    jamais remis a zero) ; distance inchangee. Sans ces reglages, la limite MENU_INACTIF (150 s) reste la seule.
--    Les parties (sessions) ne lisent jamais l'horloge du menu : leurs limites sont inchangees.
--  * etoiles et records sauvegardes dans le profil (champ AilePrestige) ; recompenses versees UNE fois par etoile
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local DSS = game:GetService("DataStoreService")
local SSS = script.Parent
local Profils = require(SSS:WaitForChild("Profils"))
local Portefeuille = require(SSS:WaitForChild("Portefeuille"))
local Progression = require(SSS:WaitForChild("Progression"))
local Donnees = require(script:WaitForChild("DonneesAile"))
local Registre = Donnees.Registre

local AP = RS:WaitForChild("AilePrestige")
-- (14/12/2026, D-58) progression obligatoire des difficultes : seulement pour les jeux qui declarent CONFIG.PROGRESSION
local Progression_D = require(AP:WaitForChild("ProgressionDifficultes"))
local remotes = AP:WaitForChild("Remotes")
local RF_Commande = remotes:WaitForChild("Commande")
local RE_Etat = remotes:WaitForChild("Etat")
local RE_Entree = remotes:WaitForChild("Entree")

local DISTANCE_MAX = 11        -- distance maximale entre le joueur et le poste de la borne
local MENU_INACTIF = 150       -- un menu ouvert sans partie se ferme au bout de 2 min 30
-- (D-66) bornes de securite du mode tutoriel, quels que soient les reglages d'un jeu
local TUTO_INACTIF_PLAFOND, TUTO_MAX_PLAFOND = 600, 3600
local function limitesTuto(mod)
	local c = mod and mod.CONFIG
	local ina, tot = c and tonumber(c.TUTO_INACTIF), c and tonumber(c.TUTO_MAX)
	if not ina or not tot then return nil end
	ina = math.clamp(ina, MENU_INACTIF, TUTO_INACTIF_PLAFOND)
	return ina, math.clamp(tot, ina, TUTO_MAX_PLAFOND)
end

local JEUX, parAttribut = {}, {}
for _, m in ipairs(script:GetChildren()) do
	if m:IsA("ModuleScript") and m.Name ~= "DonneesAile" then
		local ok, mod = pcall(require, m)
		if ok and type(mod) == "table" and mod.ID then JEUX[mod.ID] = mod; parAttribut[mod.ATTRIBUT] = mod
		else warn("[AilePrestige] module de jeu illisible : " .. m.Name, mod) end
	end
end
for id, mod in pairs(JEUX) do
	local info = Registre.InfoJeu(id)
	if not info then warn("[AilePrestige] jeu absent du registre des salons : " .. id)
	elseif info.salon ~= mod.SALON then warn("[AilePrestige] salon incoherent pour " .. id .. " : " .. tostring(mod.SALON) .. " / " .. info.salon) end
end
for _, pb in ipairs(Registre.Verifier()) do warn("[AilePrestige] registre des salons : " .. pb) end

local economieSimulee = false   -- Studio (tests) : true = recompenses calculees mais pas versees ; "registre" = versement simule et note
local registreTest = {}
local ecrireClassement = not RunService:IsStudio()
local function maintenant() return workspace:GetServerTimeNow() end

-- profils de TEST isoles (Studio uniquement) : un joueur passe en profil de test joue sur un profil temporaire
-- en memoire ; son vrai profil (etoiles, records, credits, XP, statistiques) n'est ni lu ni modifie par les jeux de l'Aile
local profilsTest = {}
local function donneesDe(player) return profilsTest[player] or Profils.Donnees(player) end

-- ================= BORNES =================
local bornes = {}      -- [model] = { jeu, salon, spot, occupant, prompt }
local menus = {}       -- [player] = { borne, jeu, t }
local sessions = {}    -- [player] = session

local function ecranBorne(model, texte)
	local ec = model:FindFirstChild("Ecran")
	local sg = ec and ec:FindFirstChild("EcranAccueil")
	if not sg then return end
	local labels = {}
	for _, l in ipairs(sg:GetChildren()) do if l:IsA("TextLabel") then labels[#labels + 1] = l end end
	if labels[3] then labels[3].Text = texte end
end

local function liberer(model)
	local b = bornes[model]
	if not b then return end
	b.occupant = nil
	if b.prompt then b.prompt.Enabled = true end
	ecranBorne(model, "SOLO  ·  DISPONIBLE")
end

local function profilJeu(player, mod)
	local d = donneesDe(player)
	if not d then return nil end
	return Donnees.Jeu(d, mod.SALON, mod.ID, mod.NB_ETOILES), d
end

local function resume(player, mod)
	local j, d = profilJeu(player, mod)
	if not j then return nil end
	local r = Donnees.Resume(j)
	r.etoilesSalon = Donnees.EtoilesSalon(d, mod.SALON)
	-- (D-58) difficultes ouvertes { [i] = bool } : absent pour les jeux sans progression (menu inchange)
	if Progression_D.Active(mod.CONFIG) then r.ouvertes = Progression_D.Liste(mod.CONFIG, j.Ouvertes, j.Records) end
	return r
end

-- versements hors etoiles (epreuve finale) : memes regles que les etoiles (profil de test, economie simulee de Studio)
local function payer(player, d, credits, xp, motif)
	if profilsTest[player] then
		d.Credits += credits; d.Xp += xp
		table.insert(registreTest, { credits = credits, xp = xp, test = true, motif = motif })
		return credits
	elseif economieSimulee == "registre" then
		table.insert(registreTest, { credits = credits, xp = xp, motif = motif })
		return credits
	elseif not economieSimulee then
		local cr = Portefeuille.Gagner(player, credits, "AilePrestige", motif)
		Progression.AjouterXp(player, xp, "aile_prestige")
		return cr
	end
	return credits
end
local function recompenseReelle(player) return profilsTest[player] ~= nil or not economieSimulee end
local function donnerTitre(player, d, nom)
	if not recompenseReelle(player) then return end
	d.Titres = type(d.Titres) == "table" and d.Titres or {}
	d.Titres[nom] = true
	d.TitreActif = nom
	if not profilsTest[player] then pcall(function() require(SSS:WaitForChild("EffetsTemporaires")).Publier(player) end) end
end
local function donnerObjet(player, d, id)
	if not recompenseReelle(player) then return end
	d.Inventaire = type(d.Inventaire) == "table" and d.Inventaire or {}
	d.Equipe = type(d.Equipe) == "table" and d.Equipe or {}
	if d.Inventaire[id] == nil then d.Inventaire[id] = os.time() end
	d.Equipe[id] = true
	if not profilsTest[player] then pcall(function() require(SSS:WaitForChild("Cosmetiques")).Appliquer(player) end) end
end

-- progression d'un salon a epreuve (etoiles, sanctuaire, epreuve) : attributs du joueur lus par SON client uniquement
-- prefixe = champ "attributs" du salon dans le registre (Rubis -> RubisEtoiles, RubisDetail ... : noms d'origine conserves)
-- seuls les salons dont l'epreuve est "actif" sont publies (aucune donnee creee pour un salon encore en preparation)
local function publierProgression(player, salon)
	local d = donneesDe(player)
	if not d or not player.Parent then return end
	local S = Registre.Salon(salon)
	if not (S and S.epreuve and S.epreuve.statut == "actif" and S.attributs) then return end
	local e = Donnees.EtatSalon(d, salon)
	local ep = e.epreuve
	local m = Registre.Maitrise(salon)
	local requis = m and m.etoilesRequises or Registre.EtoilesTotales(salon)
	if e.total >= requis and not ep.Eveil then
		ep.Eveil = true
		ep.EveilVu = false
		if not profilsTest[player] then Profils.Marquer(player) end
	end
	local P = S.attributs
	player:SetAttribute(P .. "Etoiles", e.total)
	player:SetAttribute(P .. "Detail", table.concat(e.detail, ","))
	player:SetAttribute(P .. "Eveil", ep.Eveil == true)
	player:SetAttribute(P .. "EveilAJouer", ep.Eveil == true and ep.EveilVu ~= true)
	player:SetAttribute(P .. "Maitre", ep.Maitre == true)
	player:SetAttribute(P .. "CeremonieAJouer", ep.Maitre == true and ep.CeremonieVue == false)
	player:SetAttribute(P .. "Victoires", tonumber(ep.Victoires) or 0)
	local rec = ep.Records and ep.Records.epreuve
	player:SetAttribute(P .. "MeilleurTemps", rec and rec.temps or nil)
	player:SetAttribute(P .. "MeilleuresVies", rec and rec.vies or nil)
end
local function publierSalons(player)
	for _, id in ipairs(Registre.Ordre()) do publierProgression(player, id) end
end

local function publierSalon(player)
	-- pour les panneaux du salon (affichage local du joueur) : etoiles et records de chaque jeu
	local d = donneesDe(player)
	if not d or not player.Parent then return end
	local donnees = {}
	for id, mod in pairs(JEUX) do donnees[id] = resume(player, mod) end
	RE_Etat:FireClient(player, { type = "salon", jeux = donnees })
	publierSalons(player)
end

local function fermerMenu(player, raison)
	local m = menus[player]
	if not m then return end
	menus[player] = nil
	if bornes[m.borne] and bornes[m.borne].occupant == player then liberer(m.borne) end
	if player.Parent then RE_Etat:FireClient(player, { type = "fermer", raison = raison }) end
end

local function distanceBorne(player, model)
	local b = bornes[model]
	local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not b or not hrp then return math.huge end
	return (Vector3.new(hrp.Position.X, b.spot.Y, hrp.Position.Z) - b.spot).Magnitude
end

local function ouvrir(player, model)
	local b = bornes[model]
	if not b or sessions[player] then return end
	local d = donneesDe(player)
	if not d then return end
	if not Donnees.AccesOk(d, b.salon) then
		local S = Donnees.SALONS[b.salon]
		RE_Etat:FireClient(player, { type = "refus", raison = "acces", niveau = S.niveau, salon = S.nom, texte = "Accès réservé – " .. Donnees.TexteConditions(b.salon) })
		return
	end
	if b.jeu.Acces then
		local ok, raison, n = b.jeu.Acces(d)
		if not ok then RE_Etat:FireClient(player, { type = "refus", raison = raison or "verrou", etoiles = n, salon = b.salon }) return end
	end
	if not b.partagee and b.occupant and b.occupant ~= player then
		RE_Etat:FireClient(player, { type = "refus", raison = "occupee" })
		return
	end
	if menus[player] and menus[player].borne ~= model then fermerMenu(player, "autre") end
	if not b.partagee then
		b.occupant = player
		b.prompt.Enabled = false
		ecranBorne(model, "EN JEU  ·  " .. string.upper(player.DisplayName))
	end
	menus[player] = { borne = model, jeu = b.jeu, t = os.clock() }
	RE_Etat:FireClient(player, { type = "ouvrir", jeu = b.jeu.ID, borne = model.Name, profil = resume(player, b.jeu) })
end

local function enregistrerBorne(model, salon)
	local mod = parAttribut[model:GetAttribute("Jeu")] or parAttribut[model:GetAttribute("JeuPrevu")]
	if not mod or bornes[model] then return end
	if mod.SALON ~= salon then warn("[AilePrestige] borne " .. model:GetFullName() .. " : jeu " .. mod.ID .. " d'un autre salon") end
	local spot = model:GetAttribute("SpotJoueur")
	if typeof(spot) ~= "Vector3" then return end
	local socle = model:FindFirstChild("Socle") or model:FindFirstChildWhichIsA("BasePart")
	local att = Instance.new("Attachment")
	att.Name = "PosteAilePrestige"
	att.Parent = socle
	att.WorldPosition = spot + Vector3.new(0, 2.6, 0)
	local pp = Instance.new("ProximityPrompt")
	pp.ActionText = "Jouer"
	pp.ObjectText = mod.CONFIG.TITRE
	pp.KeyboardKeyCode = Enum.KeyCode.E
	pp.HoldDuration = 0
	pp.MaxActivationDistance = 8
	pp.RequiresLineOfSight = false
	pp.Parent = att
	-- borne "partagee" (sanctuaire) : chaque joueur y joue SEUL dans son propre ecran, plusieurs joueurs peuvent l'utiliser
	bornes[model] = { jeu = mod, salon = salon, spot = spot, prompt = pp, partagee = model:GetAttribute("Partagee") == true }
	if model:GetAttribute("TextePrompt") then pp.ActionText = model:GetAttribute("TextePrompt") end
	pp.Triggered:Connect(function(player) ouvrir(player, model) end)
	liberer(model)
end

local function chercherBornes()
	local gc = workspace:WaitForChild("GrandCasino", 30)
	local ap = gc and gc:WaitForChild("AilePrestige", 30)
	local sal = ap and ap:WaitForChild("Salons", 30)
	if not sal then warn("[AilePrestige] dossier Salons introuvable") return end
	for _, salon in ipairs(sal:GetChildren()) do
		local st = salon:FindFirstChild("Stations")
		if st then for _, m in ipairs(st:GetChildren()) do if m:IsA("Model") then enregistrerBorne(m, salon.Name) end end end
		-- borne du sanctuaire (epreuve finale)
		local sa = salon:FindFirstChild("Sanctuaire")
		if sa then for _, m in ipairs(sa:GetChildren()) do if m:IsA("Model") and (m:GetAttribute("Jeu") or m:GetAttribute("JeuPrevu")) then enregistrerBorne(m, salon.Name) end end end
	end
	local n = 0 for _ in pairs(bornes) do n += 1 end
	print(("[AilePrestige] %d borne(s) de jeu actives"):format(n))
end

-- ================= CLASSEMENT DU SALON =================
local function classementStore(mod) return DSS:GetOrderedDataStore("AilePrestige_" .. mod.ID .. "_v1") end
local topCache = {}
local function ecrireRecord(player, mod, score)
	if not ecrireClassement or player:GetAttribute("CasinoSansSauvegarde") or profilsTest[player] then return end
	task.spawn(function()
		pcall(function()
			classementStore(mod):UpdateAsync(tostring(player.UserId), function(ancien) return math.max(tonumber(ancien) or 0, math.floor(score)) end)
		end)
	end)
end
local function lireClassements()
	for id, mod in pairs(JEUX) do
		local ok, page = pcall(function() return classementStore(mod):GetSortedAsync(false, 5) end)
		if ok and page then
			local l = page:GetCurrentPage()
			local ids = {}
			for _, e in ipairs(l) do ids[#ids + 1] = tonumber(e.key) end
			local noms = {}
			if #ids > 0 then
				local ok2, infos = pcall(function() return game:GetService("UserService"):GetUserInfosByUserIdsAsync(ids) end)
				if ok2 and infos then for _, inf in ipairs(infos) do noms[inf.Id] = inf.DisplayName or inf.Username end end
			end
			local r = {}
			for i, e in ipairs(l) do local uid = tonumber(e.key); r[i] = { nom = noms[uid] or ("Joueur " .. e.key), score = e.value } end
			topCache[id] = r
		end
	end
	RE_Etat:FireAllClients({ type = "classement", top = topCache })
end

-- ================= SESSIONS =================
local function geler(player, gel)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	if gel then
		if player:GetAttribute("APWalkSpeed") == nil then
			player:SetAttribute("APWalkSpeed", hum.WalkSpeed); player:SetAttribute("APJumpPower", hum.JumpPower); player:SetAttribute("APJumpHeight", hum.JumpHeight)
		end
		hum.WalkSpeed = 0; hum.JumpPower = 0; hum.JumpHeight = 0
	else
		local ws = player:GetAttribute("APWalkSpeed")
		if ws ~= nil then
			hum.WalkSpeed = ws; hum.JumpPower = player:GetAttribute("APJumpPower") or 50; hum.JumpHeight = player:GetAttribute("APJumpHeight") or 7.2
			player:SetAttribute("APWalkSpeed", nil); player:SetAttribute("APJumpPower", nil); player:SetAttribute("APJumpHeight", nil)
		end
	end
end

local function terminer(s, abandon)
	if s.fini then return end
	s.fini = true
	sessions[s.player] = nil
	local player, mod = s.player, s.jeu
	geler(player, false)
	local res = mod.Resultat(s)
	res.abandon = abandon == true
	local retour = { type = "fin", res = res, nouvelles = {}, recompenses = {}, nouveauRecord = false }
	local j, d = profilJeu(player, mod)
	if j and not abandon then
		j.Parties += 1
		if res.valide then
			-- (D-58) difficultes ouvertes AVANT cette partie (le record ecrit plus bas ne doit pas masquer le deblocage)
			local ouvertesAvant = Progression_D.Active(mod.CONFIG) and Progression_D.Liste(mod.CONFIG, j.Ouvertes, j.Records) or nil
			-- etoiles permanentes
			local remplies = mod.Etoiles(res, s.diff)
			for i = 1, mod.NB_ETOILES do
				if remplies[i] and not j.Etoiles[i] then
					j.Etoiles[i] = true
					table.insert(retour.nouvelles, i)
				end
			end
			-- recompenses : une seule fois par etoile (le drapeau Paye est pose AVANT le versement)
			for i = 1, mod.NB_ETOILES do
				if j.Etoiles[i] and not j.Paye[i] then
					local E = mod.CONFIG.ETOILES[i]
					local cr, xp = E.credits, E.xp
					if profilsTest[player] then
						-- profil de test : versement dans le profil temporaire uniquement
						j.Paye[i] = true
						d.Credits += E.credits; d.Xp += E.xp
						table.insert(registreTest, { etoile = i, credits = E.credits, xp = E.xp, test = true, jeu = mod.ID })
					elseif economieSimulee == "registre" then
						-- test Studio : meme logique (drapeau Paye) mais versement note dans un registre au lieu du portefeuille
						j.Paye[i] = true
						table.insert(registreTest, { etoile = i, credits = E.credits, xp = E.xp })
					elseif not economieSimulee then
						j.Paye[i] = true
						cr = Portefeuille.Gagner(player, E.credits, "AilePrestige", mod.CONFIG.TITRE .. " - étoile " .. i)
						Progression.AjouterXp(player, E.xp, "aile_prestige")
					end
					table.insert(retour.recompenses, { etoile = i, credits = cr, xp = xp })
				end
			end
			-- record de la difficulte
			local cle = mod.CONFIG.DIFFICULTES[s.diff].id
			local r = j.Records[cle]
			retour.ancienRecord = r and r.score or 0
			if mod.Record then
				-- record propre au jeu (ex. Ruby Prism : meilleur score, meilleur temps, moins de mouvements)
				local nouveau, ameliore = mod.Record(r, res)
				j.Records[cle] = nouveau
				retour.nouveauRecord = ameliore == true
				local valeur = mod.ValeurClassement and mod.ValeurClassement(res) or res.score
				if nouveau and (ameliore or not r) and (valeur or 0) > 0 then ecrireRecord(player, mod, valeur) end
			elseif not r or res.score > (r.score or 0) then
				j.Records[cle] = { score = res.score, precision = res.precision, combo = res.comboMax, note = res.note, t = os.time() }
				retour.nouveauRecord = r ~= nil and res.score > 0
				if res.score > 0 then ecrireRecord(player, mod, res.score) end
			elseif r and res.precision > (r.precision or 0) then
				r.precision = res.precision
			end
			-- (D-58) deblocage PERMANENT de la difficulte suivante : victoire validee par le serveur uniquement
			-- (jamais apres une defaite, un abandon ou un chronometre expire ; independant des etoiles et de la maitrise)
			if ouvertesAvant and Progression_D.Remplie(mod.CONFIG, res, abandon) then
				local iSuiv, DSuiv = Progression_D.Suivante(mod.CONFIG, s.diff)
				if iSuiv and DSuiv then
					if type(j.Ouvertes) ~= "table" then j.Ouvertes = {} end
					j.Ouvertes[DSuiv.id] = true
					if not ouvertesAvant[iSuiv] then retour.debloquee = iSuiv end
				end
			end
			-- regles propres au jeu apres une partie valide (ex. epreuve finale : victoires, recompenses uniques)
			if mod.ApresPartie then
				local ok, err = pcall(mod.ApresPartie, { player = player, j = j, d = d, res = res, retour = retour,
					payer = function(cr, xp, motif) return payer(player, d, cr, xp, motif) end,
					titre = function(nom) donnerTitre(player, d, nom) end,
					objet = function(id) donnerObjet(player, d, id) end })
				if not ok then warn("[AilePrestige] apres partie : " .. tostring(err)) end
			end
		end
		if not profilsTest[player] then Profils.Marquer(player) end
		if not economieSimulee and not profilsTest[player] then
			pcall(function() require(SSS:WaitForChild("Statistiques")).FinPartie(player, mod.CONFIG.JEU_STATS, res.termine and res.valide, res.score, false) end)
			pcall(function()
				local sig = game.ServerStorage:FindFirstChild("CompagnonsGagnerXP")
				if sig then sig:Fire(player, { id = s.id, jeu = mod.CONFIG.JEU_STATS, victoire = res.termine, record = retour.nouveauRecord, duree = os.clock() - s.debut }) end
			end)
		end
	end
	retour.profil = resume(player, mod)
	if player.Parent then RE_Etat:FireClient(player, retour) end
	if menus[player] then menus[player].t = os.clock() end
	publierSalon(player)
	s.resultat = retour
end

local function commencer(player, diff)
	local m = menus[player]
	if not m then return { ok = false, erreur = "menu" } end
	if sessions[player] then return { ok = false, erreur = "deja" } end
	local mod = m.jeu
	diff = tonumber(diff)
	if not diff or diff ~= math.floor(diff) or not mod.CONFIG.DIFFICULTES[diff] then return { ok = false, erreur = "difficulte" } end
	local d = donneesDe(player)
	if not d then return { ok = false, erreur = "profil" } end
	local b = bornes[m.borne]
	if not b or (not b.partagee and b.occupant ~= player) then return { ok = false, erreur = "borne" } end
	if not Donnees.AccesOk(d, b.salon) then return { ok = false, erreur = "acces" } end
	if mod.Acces and not mod.Acces(d) then return { ok = false, erreur = "etoiles" } end
	-- (D-58) difficulte verrouillee : refus cote serveur (menu, bouton Rejouer, demande directe : meme controle)
	if Progression_D.Active(mod.CONFIG) then
		local j = Donnees.Jeu(d, mod.SALON, mod.ID, mod.NB_ETOILES)
		if not Progression_D.EstOuverte(mod.CONFIG, j.Ouvertes, j.Records, diff) then return { ok = false, erreur = "verrou_difficulte" } end
	end
	if distanceBorne(player, m.borne) > DISTANCE_MAX then return { ok = false, erreur = "loin" } end
	local s = { player = player, jeu = mod, borne = m.borne, diff = diff, rnd = Random.new(), debut = os.clock(), id = HttpService:GenerateGUID(false) }
	s.envoyer = function(data) if player.Parent then data.sid = s.id; RE_Etat:FireClient(player, data) end end
	local info = mod.Demarrer(s)
	info.sid = s.id
	sessions[player] = s
	geler(player, true)
	m.t = os.clock()
	m.mode = nil -- (D-66) une vraie partie remet le menu en mode normal
	return { ok = true, info = info }
end

-- limite de debit des commandes : 15 appels par fenetre de 2 s ; "salon" au plus toutes les 3 s
local debitCommandes, dernierSalon = {}, {}
Players.PlayerRemoving:Connect(function(pl) debitCommandes[pl] = nil; dernierSalon[pl] = nil end)
RF_Commande.OnServerInvoke = function(player, cmd, arg)
	if type(cmd) ~= "string" then return { ok = false } end
	local t = os.clock()
	local dc = debitCommandes[player]
	if not dc or t - dc.t0 >= 2 then dc = { t0 = t, n = 0 }; debitCommandes[player] = dc end
	dc.n += 1
	if dc.n > 15 then return { ok = false, erreur = "rythme" } end
	if cmd == "salon" then
		if t - (dernierSalon[player] or -10) < 3 then return { ok = true, top = topCache } end
		dernierSalon[player] = t
	end
	local m = menus[player]
	if cmd == "commencer" then return commencer(player, arg)
	elseif cmd == "quitter" then
		local s = sessions[player]
		if s then terminer(s, true) end
		return { ok = true }
	elseif cmd == "fermer" then
		local s = sessions[player]
		if s then terminer(s, true) end
		fermerMenu(player, "joueur")
		return { ok = true }
	elseif cmd == "tuto" then
		if not m then return { ok = false } end
		local j = profilJeu(player, m.jeu)
		if j and not j.Tuto then j.Tuto = true; Profils.Marquer(player) end
		if m then m.t = os.clock(); m.mode = nil end -- (D-66) fin du tutoriel : retour au mode normal (150 s)
		return { ok = true }
	elseif cmd == "tutoDebut" then
		-- (D-66) mode tutoriel : seulement pour un jeu qui le declare, hors partie. La duree totale part du PREMIER
		-- tutoDebut de ce menu et n'est jamais remise a zero (demandes repetees sans effet sur elle).
		if not m then return { ok = false, erreur = "menu" } end
		if sessions[player] then return { ok = false, erreur = "partie" } end
		local ina, tot = limitesTuto(m.jeu)
		if not ina then return { ok = false, erreur = "non_prevu" } end
		if m.tutoDepuis and t - m.tutoDepuis >= tot then return { ok = false, erreur = "duree" } end
		m.tutoDepuis = m.tutoDepuis or t
		m.mode = "tuto"
		m.t = t
		return { ok = true, restant = tot - (t - m.tutoDepuis), inactif = ina }
	elseif cmd == "tutoActivite" then
		-- (D-66) activite reelle pendant le tutoriel : repousse la limite d'inactivite, jamais la duree totale
		if not m or m.mode ~= "tuto" then return { ok = false } end
		m.t = t
		return { ok = true }
	elseif cmd == "profil" then
		if not m then return { ok = false } end
		m.t = os.clock()
		return { ok = true, profil = resume(player, m.jeu) }
	elseif cmd == "eveilVu" or cmd == "ceremonieVue" then
		-- le client confirme avoir joue l'animation d'eveil / la ceremonie : elles ne se rejoueront plus
		local d = donneesDe(player)
		if not d then return { ok = false } end
		local salon = (type(arg) == "string" and Registre.Salon(arg) and Registre.Salon(arg).epreuve and Registre.Salon(arg).epreuve.statut == "actif") and arg or "Rubis"
		local ep = Donnees.EtatSalon(d, salon).epreuve
		if cmd == "eveilVu" and ep.Eveil then ep.EveilVu = true end
		if cmd == "ceremonieVue" and ep.Maitre then ep.CeremonieVue = true end
		if not profilsTest[player] then Profils.Marquer(player) end
		publierProgression(player, salon)
		return { ok = true }
	elseif cmd == "salon" then
		task.spawn(publierSalon, player)
		return { ok = true, top = topCache }
	end
	return { ok = false }
end

-- entrees du joueur : 40 evenements par seconde au plus
local seaux = {}
RE_Entree.OnServerEvent:Connect(function(player, data)
	local s = sessions[player]
	if not s or s.fini then return end
	local t = os.clock()
	local b = seaux[player]
	if not b or t - b.t0 >= 1 then b = { t0 = t, n = 0 }; seaux[player] = b end
	b.n += 1
	if b.n > 40 then return end
	local ping = math.clamp(player:GetNetworkPing(), 0, 0.5)
	s.jeu.Entree(s, data, ping)
end)

-- boucle : 20 Hz
local acc = 0
RunService.Heartbeat:Connect(function(dt)
	acc += dt
	if acc < 0.05 then return end
	acc = 0
	local now = maintenant()
	for player, s in pairs(sessions) do
		if not s.fini then
			local ok, fin = pcall(s.jeu.Maj, s, now)
			if not ok then warn("[AilePrestige] erreur de jeu : " .. tostring(fin)); terminer(s, true)
			elseif fin then terminer(s, false)
			else
				local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
				if not hum or hum.Health <= 0 or distanceBorne(player, s.borne) > DISTANCE_MAX + 4 then terminer(s, true) end
			end
		end
	end
	local horloge = os.clock()
	for player, m in pairs(menus) do
		if not sessions[player] then
			local ina, tot = nil, nil
			if m.mode == "tuto" then ina, tot = limitesTuto(m.jeu) end
			if distanceBorne(player, m.borne) > DISTANCE_MAX + 4 then fermerMenu(player, "loin")
			elseif ina and horloge - (m.tutoDepuis or m.t) > tot then fermerMenu(player, "tuto_duree")       -- (D-66) 30 min au total
			elseif ina and horloge - m.t > ina then fermerMenu(player, "tuto_inactif")                       -- (D-66) 5 min sans activite
			elseif not ina and horloge - m.t > MENU_INACTIF then fermerMenu(player, "loin") end               -- menu normal : inchange
		end
	end
end)

local function nettoyer(player)
	local s = sessions[player]
	if s then s.fini = true; sessions[player] = nil end
	local m = menus[player]
	menus[player] = nil
	if m and bornes[m.borne] and bornes[m.borne].occupant == player then liberer(m.borne) end
	seaux[player] = nil
	profilsTest[player] = nil
end
Players.PlayerRemoving:Connect(nettoyer)
Players.PlayerAdded:Connect(function(p)
	p.CharacterAdded:Connect(function()
		local s = sessions[p]
		if s then terminer(s, true) end
		if menus[p] then fermerMenu(p, "reapparition") end
	end)
end)
Profils.AuChargement(function(player) task.wait(2); publierSalon(player) end)

task.spawn(chercherBornes)
task.spawn(function()
	task.wait(8)
	while true do
		pcall(lireClassements)
		task.wait(300)
	end
end)

-- ================= PASSERELLE DE TEST (Studio uniquement) =================
if RunService:IsStudio() then
	local bf = game.ServerStorage:FindFirstChild("TestAilePrestige") or Instance.new("BindableFunction")
	bf.Name = "TestAilePrestige"; bf.Parent = game.ServerStorage
	bf.OnInvoke = function(cmd, player, a)
		if cmd == "economieSimulee" then economieSimulee = (player == true) or ((player == "registre") and "registre") or false; return economieSimulee end
		if cmd == "registre" then return registreTest end
		if cmd == "session" then return sessions[player] end
		if cmd == "menu" then return menus[player] end
		-- (D-66) tests des delais du mode tutoriel sans attendre : vieillit l'horloge du menu de a.activite et a.debut secondes
		if cmd == "vieillirMenu" then
			local m = menus[player]
			if not m then return nil end
			if type(a) == "table" then
				m.t -= tonumber(a.activite) or 0
				if m.tutoDepuis then m.tutoDepuis -= tonumber(a.debut) or 0 end
			end
			return { mode = m.mode, inactif = os.clock() - m.t, total = m.tutoDepuis and (os.clock() - m.tutoDepuis) or nil }
		end
		if cmd == "bornes" then local r = {} for m, b in pairs(bornes) do r[#r + 1] = { nom = m.Name, occupant = b.occupant and b.occupant.Name, jeu = b.jeu.ID } end return r end
		if cmd == "ouvrir" then local st = nil for m in pairs(bornes) do if m.Name == a then st = m end end if st then ouvrir(player, st) end return st ~= nil end
		if cmd == "commencer" then return commencer(player, a) end
		if cmd == "forcerFin" then local s = sessions[player] if s then s.termine = true; terminer(s, false) end return s and s.resultat end
		if cmd == "terminer" then local s = sessions[player] if s then terminer(s, a == true) end return s and s.resultat end
		if cmd == "photo" then
			local d = Profils.Donnees(player)
			return d and Profils.Copie({ AilePrestige = d.AilePrestige, Credits = d.Credits, Xp = d.Xp, Niveau = d.Niveau, Rang = d.Rang, Historique = d.Historique, FortuneCumulee = d.FortuneCumulee, Stats = d.Stats, Missions = d.Missions })
		end
		if cmd == "restaurer" then
			local d = Profils.Donnees(player)
			local p = Profils.Copie(a)
			for _, k in ipairs({ "AilePrestige", "Credits", "Xp", "Niveau", "Rang", "Historique", "FortuneCumulee", "Stats", "Missions" }) do d[k] = p[k] end
			Profils.Marquer(player); Portefeuille.Rafraichir(player)
			return true
		end
		if cmd == "occupant" then for m, b in pairs(bornes) do if m.Name == a then b.occupant = player end end return true end
		if cmd == "liberer" then for m in pairs(bornes) do if m.Name == a then liberer(m) end end return true end
		if cmd == "donnees" then local d = Profils.Donnees(player); return d and d.AilePrestige end
		if cmd == "classementEcriture" then ecrireClassement = (player == true); return true end
		if cmd == "profilTest" then
			-- a = { niveau = 20, prestige = 0 } : active un profil temporaire isole ; a = false : retour au vrai profil
			if sessions[player] then terminer(sessions[player], true) end
			if menus[player] then fermerMenu(player, "test") end
			if a then
				profilsTest[player] = { Niveau = a.niveau or 20, Prestige = a.prestige or 0, Credits = 0, Xp = 0, AilePrestige = { V = 1 }, Titres = {}, TitreActif = "", Inventaire = {}, Equipe = {} }
				if a.etoiles then
					-- etoiles de depart du profil de test : { Pulse, Prism, Code }
					for i, id in ipairs(Donnees.JEUX_RUBIS) do
						local j = Donnees.Jeu(profilsTest[player], "Rubis", id, 5)
						for k = 1, 5 do j.Etoiles[k] = k <= (a.etoiles[i] or 0); j.Paye[k] = j.Etoiles[k] end
					end
				end
				-- a.etoilesSalons = { Saphir = { 5, 5, 4 } } ; a.titres = { "Maître Rubis" } ; a.acces = { Saphir = 1 }
				if type(a.etoilesSalons) == "table" then
					for salon, liste in pairs(a.etoilesSalons) do
						for i, id in ipairs(Registre.JeuxDuSalon(salon)) do
							local j = Donnees.Jeu(profilsTest[player], salon, id, 5)
							for k = 1, 5 do j.Etoiles[k] = k <= (liste[i] or 0); j.Paye[k] = j.Etoiles[k] end
						end
					end
				end
				if type(a.titres) == "table" then for _, t in ipairs(a.titres) do profilsTest[player].Titres[t] = true end end
				if type(a.acces) == "table" then profilsTest[player].AilePrestige.Acces = table.clone(a.acces) end
				-- (D-58) a.toutesDifficultes = true : toutes les difficultes ouvertes dans les jeux a progression
				if a.toutesDifficultes == true then
					for _, mod in pairs(JEUX) do
						if Progression_D.Active(mod.CONFIG) then
							local j = Donnees.Jeu(profilsTest[player], mod.SALON, mod.ID, mod.NB_ETOILES)
							j.Ouvertes = {}
							for _, D in ipairs(mod.CONFIG.DIFFICULTES) do j.Ouvertes[D.id] = true end
						end
					end
				end
				-- (D-58) a.donnees = profil de test complet a reprendre (essai de reconnexion avec des donnees isolees)
				if type(a.donnees) == "table" then profilsTest[player] = Profils.Copie(a.donnees) end
			else profilsTest[player] = nil end
			task.spawn(publierSalon, player)
			return profilsTest[player] ~= nil
		end
		if cmd == "donneesTest" then local d = profilsTest[player]; return d and Profils.Copie(d) end
		if cmd == "registreVider" then table.clear(registreTest) return true end
		if cmd == "estTest" then return profilsTest[player] ~= nil end
		if cmd == "acces" then local d = donneesDe(player); return d and { Rubis = Donnees.AccesOk(d, "Rubis"), Saphir = Donnees.AccesOk(d, "Saphir") } end
		if cmd == "jeux" then local l = {} for id, mod in pairs(JEUX) do l[#l + 1] = id .. "@" .. tostring(mod.SALON) end table.sort(l) return l end
		if cmd == "etoileTest" then
			local d = profilsTest[player]
			if d then local j = Donnees.Jeu(d, a.salon or "Rubis", a.jeu, 5); j.Etoiles[a.k] = true; j.Paye[a.k] = true; publierSalon(player) end
			return d ~= nil
		end
		if cmd == "publierRubis" then publierSalon(player) return true end
		-- test de l'inventaire reel (aura, titre) : photo, attribution, restauration exacte
		if cmd == "inventairePhoto" then
			local d = Profils.Donnees(player)
			return d and Profils.Copie({ Inventaire = d.Inventaire, Equipe = d.Equipe, Titres = d.Titres, TitreActif = d.TitreActif })
		end
		if cmd == "inventaireRestaurer" then
			local d = Profils.Donnees(player)
			local p = Profils.Copie(a)
			d.Inventaire = p.Inventaire or {}; d.Equipe = p.Equipe or {}; d.Titres = p.Titres or {}; d.TitreActif = p.TitreActif
			Profils.Marquer(player)
			pcall(function() require(SSS:WaitForChild("Cosmetiques")).Appliquer(player) end)
			pcall(function() require(SSS:WaitForChild("EffetsTemporaires")).Publier(player) end)
			return true
		end
		if cmd == "recompensesReellesTest" then
			local d = Profils.Donnees(player)
			if d and not profilsTest[player] then donnerTitre(player, d, a.titre); donnerObjet(player, d, a.objet) end
			return d ~= nil
		end
	end
end
