-- Compagnons : compagnons de richesse (cosmetiques).
--  * Oeufs GRATUITS : chaque palier de fortune cumulee donne un oeuf ; il eclot en temps reel, le serveur tire le compagnon
--    selon les taux affiches. Incubateur de 10 places ; au-dela, file d'attente sauvegardee (aucun oeuf perdu).
--  * Boutique : achat DIRECT et garanti d'un compagnon choisi, en Credits, une seule fois, sans doublon.
--  * Doublons (uniquement par les oeufs) : 3 doublons = version brillante.
-- Tout est decide par le serveur.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local DSS = game:GetService("DataStoreService")
local CFG = require(RS:WaitForChild("CasinoConfig"))
local Profils = require(script.Parent:WaitForChild("Profils"))
local Portefeuille = require(script.Parent:WaitForChild("Portefeuille"))
local K = CFG.COMPAGNONS

local remotes = RS:FindFirstChild("CompagnonsRemotes") or Instance.new("Folder"); remotes.Name = "CompagnonsRemotes"; remotes.Parent = RS
local function remote(classe, nom) local r = remotes:FindFirstChild(nom) or Instance.new(classe); r.Name = nom; r.Parent = remotes; return r end
local RF_Etat, RE_Equiper, RE_Nouveau = remote("RemoteFunction", "Etat"), remote("RemoteEvent", "Equiper"), remote("RemoteEvent", "Nouveau")
local RF_Eclore, RE_NouvelOeuf = remote("RemoteFunction", "Eclore"), remote("RemoteEvent", "NouvelOeuf")
local RF_AcheterCompagnon = remote("RemoteFunction", "AcheterCompagnon")
local RF_Equipe, RE_Emplacement = remote("RemoteFunction", "Equipe"), remote("RemoteEvent", "Emplacement")
local RE_Evolution, RE_GainXP = remote("RemoteEvent", "Evolution"), remote("RemoteEvent", "GainXP")
local NIVEAUX_EMPLACEMENTS = { 1, 25, 50 }
local function emplacementsPour(niveau) local n = 0 for _, v in ipairs(NIVEAUX_EMPLACEMENTS) do if (niveau or 1) >= v then n += 1 end end return math.max(1, n) end

local PAR_ID, PAR_RARETE = {}, {}
for _, c in ipairs(K.liste) do PAR_ID[c.id] = c; PAR_RARETE[c.rarete] = PAR_RARETE[c.rarete] or {}; table.insert(PAR_RARETE[c.rarete], c) end
for _, c in ipairs(K.exclusifs) do PAR_ID[c.id] = c end
local ORDRE_RARETE = { Commun = 1, Rare = 2, ["Épique"] = 3, ["Légendaire"] = 4, Mythique = 5, Exclusif = 6 }
local rnd = Random.new()
local vitrine = DSS:GetDataStore("CompagnonVitrine_v1")
local derniereVitrine = {}

local function donnees(player)
	local d = Profils.Donnees(player)
	if not d then return nil end
	d.Compagnons = type(d.Compagnons) == "table" and d.Compagnons or {}
	local C = d.Compagnons
	C.possedes = type(C.possedes) == "table" and C.possedes or {}
	for id, v in pairs(C.possedes) do if v == true then C.possedes[id] = 1 end end   -- ancien format
	C.brillants = type(C.brillants) == "table" and C.brillants or {}
	C.oeufs = type(C.oeufs) == "table" and C.oeufs or {}
	C.file = type(C.file) == "table" and C.file or {}          -- oeufs gratuits en attente (incubateur plein)
	C.achetes = type(C.achetes) == "table" and C.achetes or {}  -- compagnons achetes a la boutique
	C.favoris = type(C.favoris) == "table" and C.favoris or {}
	C.xp = type(C.xp) == "table" and C.xp or {}
	C.evolues = type(C.evolues) == "table" and C.evolues or {}
	if type(C.equipes) ~= "table" then
		-- migration : l'ancien compagnon equipe devient l'emplacement 1 (l'ancien champ est conserve)
		C.equipes = {}
		if C.equipe then C.equipes[1] = { id = C.equipe, brillant = C.equipeBrillant == true } end
	end
	if type(C.paliers) ~= "table" then
		C.paliers = {}
		local n = 0 for _ in pairs(C.possedes) do n += 1 end
		for i = 1, math.min(n, #K.paliers) do C.paliers[i] = true end
	end
	if d.FortuneCumulee == nil then d.FortuneCumulee = tonumber(d.Credits) or 0 end
	return d
end
local function valeurVitrine(C)
	local meilleur, score = nil, -1
	for id, n in pairs(C.possedes) do
		local c = PAR_ID[id]
		if c and n and n > 0 then
			local sc = (ORDRE_RARETE[c.rarete] or 0) * 100 + (C.brillants[id] and 50 or 0) + ((C.evolues and C.evolues[id]) and 30 or 0) + (table.find(K.liste, c) or 0)
			if sc > score then meilleur, score = id, sc end
		end
	end
	return meilleur, meilleur and C.brillants[meilleur] or false, (meilleur and C.evolues and C.evolues[meilleur]) == true
end
local function sauverVitrine(player, C)
	-- (14/12/2026, K-27) jamais d'ecriture de la vitrine publique pour un profil de test ou non sauvegarde
	-- (mode test Studio, profil isole, profil temporaire) : la vitrine ne montre que de vrais profils
	if player:GetAttribute("CasinoSansSauvegarde") or player:GetAttribute("CasinoProfilTest") or player:GetAttribute("ModeTestStudio") then return end
	local dv = Profils.Donnees(player)
	if dv and dv.ModeTestStudio == true then return end
	local id, br, ev = valeurVitrine(C)
	if not id then return end
	local cle = id .. (ev and "~" or "") .. (br and "*" or "")
	if derniereVitrine[player] == cle then return end
	derniereVitrine[player] = cle
	task.spawn(function() pcall(function() vitrine:SetAsync(tostring(player.UserId), { id = id, brillant = br, evo = ev, nom = player.DisplayName }) end) end)
end
-- (14/12/2026) passerelle de TEST de la vitrine, Studio uniquement : le magasin de la vitrine peut etre remplace, pour la
-- session de test, par un magasin EN MEMOIRE (aucune ecriture reelle), puis la sauvegarde de la vitrine peut etre appelee.
if game:GetService("RunService"):IsStudio() then
	local SSt = game:GetService("ServerStorage")
	local bfv = SSt:FindFirstChild("TestVitrineCompagnons") or Instance.new("BindableFunction")
	bfv.Name = "TestVitrineCompagnons"; bfv.Parent = SSt
	local appelsMemoire = nil
	bfv.OnInvoke = function(cmd, player, a)
		if cmd == "magasinMemoire" then
			-- a partir d'ici et jusqu'a l'arret de Play, la vitrine n'ecrit plus que dans cette table en memoire
			appelsMemoire = {}
			vitrine = { SetAsync = function(_, cle, valeur) table.insert(appelsMemoire, { cle = cle, valeur = valeur }) end }
			return true
		end
		if cmd == "appels" then return appelsMemoire and table.clone(appelsMemoire) or nil end
		if cmd == "sauver" then derniereVitrine[player] = nil; sauverVitrine(player, a); return true end
		return nil
	end
end
-- ===== Recompenses de collection (titres, trophee des 18, aura doree) =====
local RE_Collection = remote("RemoteEvent", "Collection")
-- L'aura est portee par une piece invisible soudee au personnage mais rangee HORS du personnage :
-- en vue a la premiere personne, Roblox masque au joueur ce qui est dans son propre personnage.
local dossierAuras = workspace:FindFirstChild("AurasCollection") or Instance.new("Folder")
dossierAuras.Name = "AurasCollection"; dossierAuras.Parent = workspace
local function poserAura(player)
	local nom = "Aura_" .. player.UserId
	local deja = dossierAuras:FindFirstChild(nom)
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if player:GetAttribute("AuraCollection") ~= true or not hrp then if deja then deja:Destroy() end return end
	if deja then
		local w = deja:FindFirstChildOfClass("WeldConstraint")
		if w and w.Part1 == hrp then return end
		deja:Destroy()
	end
	local p = Instance.new("Part"); p.Name = nom; p.Size = Vector3.new(0.4, 0.4, 0.4); p.Transparency = 1
	p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Massless = true; p.CastShadow = false
	p.CFrame = hrp.CFrame * CFrame.new(0, -2.4, 0)
	local w = Instance.new("WeldConstraint"); w.Part0 = p; w.Part1 = hrp; w.Parent = p
	local pe = Instance.new("ParticleEmitter")
	pe.Texture = "rbxasset://textures/particles/sparkles_main.dds"; pe.Rate = 16
	pe.Lifetime = NumberRange.new(1.4, 2.2); pe.Speed = NumberRange.new(2, 4); pe.SpreadAngle = Vector2.new(55, 55)
	pe.EmissionDirection = Enum.NormalId.Top; pe.Size = NumberSequence.new(0.55, 0); pe.LightEmission = 1; pe.Brightness = 2.5
	pe.Color = ColorSequence.new(Color3.fromRGB(255, 214, 110), Color3.fromRGB(255, 245, 200))
	pe.Parent = p
	local lum = Instance.new("PointLight"); lum.Color = Color3.fromRGB(255, 205, 100); lum.Range = 10; lum.Brightness = 1; lum.Parent = p
	p.Parent = dossierAuras
end
Players.PlayerRemoving:Connect(function(pl) local x = dossierAuras:FindFirstChild("Aura_" .. pl.UserId); if x then x:Destroy() end end)
local function verifierCollection(player, d)
	local C = d.Compagnons
	local nPoss, nEvo = 0, 0
	for _, c in ipairs(K.liste) do
		if (C.possedes[c.id] or 0) > 0 then nPoss += 1 end
		if C.evolues and C.evolues[c.id] then nEvo += 1 end
	end
	d.Titres = type(d.Titres) == "table" and d.Titres or {}
	local aura = false
	for _, rec in ipairs(K.collection or {}) do
		local atteint = (rec.compagnons and nPoss >= rec.compagnons) or (rec.evolues and nEvo >= rec.evolues)
		if atteint then
			if rec.aura then aura = true end
			if not d.Titres[rec.titre] then
				d.Titres[rec.titre] = true
				if rec.trophee then C.trophee18 = true end
				Profils.Marquer(player)
				RE_Collection:FireClient(player, { titre = rec.titre, trophee = rec.trophee == true, aura = rec.aura == true })
			end
		end
	end
	if (player:GetAttribute("AuraCollection") == true) ~= aura then
		player:SetAttribute("AuraCollection", aura or nil)
		task.defer(poserAura, player)
	end
end
Players.PlayerAdded:Connect(function(p) p.CharacterAdded:Connect(function() task.wait(1); poserAura(p) end) end)
for _, p in ipairs(Players:GetPlayers()) do p.CharacterAdded:Connect(function() task.wait(1); poserAura(p) end) end

local function appliquer(player, d)
	local C = d.Compagnons
	local max = emplacementsPour(tonumber(d.Niveau) or 1)
	-- nettoyage : compagnons non possedes, doublons d'emplacement, emplacements en trop (deequipes, jamais supprimes)
	local propre, vus = {}, {}
	for _, e in ipairs(C.equipes) do
		if type(e) == "table" and e.id and (C.possedes[e.id] or 0) > 0 and not vus[e.id] and #propre < max then
			vus[e.id] = true
			propre[#propre + 1] = { id = e.id, brillant = e.brillant == true and C.brillants[e.id] == true, evo = e.evo == true and C.evolues[e.id] == true }
		end
	end
	C.equipes = propre
	C.equipe = propre[1] and propre[1].id or nil            -- ancien champ garde a jour (compatibilite, vitrine)
	C.equipeBrillant = propre[1] and propre[1].brillant or false
	local cles = {}
	for _, e in ipairs(propre) do cles[#cles + 1] = e.id .. (e.evo and "~" or "") .. (e.brillant and "*" or "") end
	player:SetAttribute("Compagnons", #cles > 0 and table.concat(cles, ",") or nil)
	player:SetAttribute("Compagnon", cles[1])
	player:SetAttribute("EmplacementsCompagnons", max)
	verifierCollection(player, d)
end
local function ajouterEquipe(C, id)
	if #C.equipes == 0 then C.equipes[1] = { id = id, brillant = false } end
end
-- fait entrer les oeufs en attente dans l'incubateur tant qu'il reste de la place ; le minuteur demarre a l'entree
local function remplirIncubateur(C)
	local change = false
	while #C.oeufs < K.maxOeufs and #C.file > 0 do
		local o = table.remove(C.file, 1)
		local def = K.oeufs[o.type]
		if def then table.insert(C.oeufs, { type = o.type, fin = os.time() + def.duree }); change = true end
	end
	return change
end
local function compterPrets(player, C)
	local n, t = 0, os.time()
	for _, o in ipairs(C.oeufs) do if t >= o.fin then n += 1 end end
	if player:GetAttribute("OeufsPrets") ~= n then player:SetAttribute("OeufsPrets", n) end
end
local function verifier(player, annoncer)
	local d = donnees(player)
	if not d then return end
	local C = d.Compagnons
	local change = false
	if (tonumber(d.Niveau) or 1) >= K.niveau then
		for i, p in ipairs(K.paliers) do
			if not C.paliers[i] and (tonumber(d.FortuneCumulee) or 0) >= p.fortune then
				C.paliers[i] = true
				local o = K.oeufs[p.oeuf]
				local enAttente = #C.oeufs >= K.maxOeufs
				if enAttente then table.insert(C.file, { type = p.oeuf }) else table.insert(C.oeufs, { type = p.oeuf, fin = os.time() + o.duree }) end
				change = true
				if annoncer then RE_NouvelOeuf:FireClient(player, { type = p.oeuf, nom = o.nom, duree = o.duree, enAttente = enAttente }) end
			end
		end
	end
	if remplirIncubateur(C) then change = true end
	local max = emplacementsPour(tonumber(d.Niveau) or 1)
	if max > (tonumber(C.emplacementsAnnonces) or 1) then
		C.emplacementsAnnonces = max; change = true
		if annoncer then RE_Emplacement:FireClient(player, { emplacements = max }) end
	elseif max < (tonumber(C.emplacementsAnnonces) or 1) then C.emplacementsAnnonces = max end
	if #C.equipes > max then appliquer(player, d); change = true end
	if change then Profils.Marquer(player) end
	compterPrets(player, C)
end
local function tirer(type_)
	local taux = K.oeufs[type_].taux
	local total = 0
	for _, v in pairs(taux) do total += v end
	local x = rnd:NextNumber() * total
	local rarete
	for r, v in pairs(taux) do x -= v; if x <= 0 then rarete = r break end end
	rarete = rarete or next(taux)
	local l = PAR_RARETE[rarete]
	return l[rnd:NextInteger(1, #l)]
end

RF_Etat.OnServerInvoke = function(player)
	local d = donnees(player)
	if not d then return nil end
	local C = d.Compagnons
	local maintenant = os.time()
	local function ligne(c)
		local b = K.boutique[c.rarete]
		return { id = c.id, nom = c.nom, rarete = c.rarete, prix = c.prix, enVente = c.produit ~= nil, copies = C.possedes[c.id] or 0, brillant = C.brillants[c.id] == true,
			prixCredits = b and b.prix, niveauBoutique = b and b.niveau, achete = C.achetes[c.id] == true, xp = math.floor(tonumber(C.xp[c.id]) or 0), evolue = C.evolues[c.id] == true, nomEvo = c.nomEvo }
	end
	local l, x, oe, fi = {}, {}, {}, {}
	for _, c in ipairs(K.liste) do l[#l + 1] = ligne(c) end
	for _, c in ipairs(K.exclusifs) do x[#x + 1] = ligne(c) end
	for i, o in ipairs(C.oeufs) do oe[i] = { type = o.type, reste = math.max(0, o.fin - maintenant) } end
	for i, o in ipairs(C.file) do fi[i] = { type = o.type } end
	local prochain
	for i, p in ipairs(K.paliers) do if not C.paliers[i] then prochain = p break end end
	return { niveau = d.Niveau, niveauRequis = K.niveau, fortune = math.floor(tonumber(d.FortuneCumulee) or 0), credits = math.floor(tonumber(d.Credits) or 0),
		equipe = C.equipe, equipeBrillant = C.equipeBrillant == true, equipes = C.equipes, emplacements = emplacementsPour(tonumber(d.Niveau) or 1), niveauxEmplacements = NIVEAUX_EMPLACEMENTS, favoris = C.favoris, liste = l, exclusifs = x, oeufs = oe, file = fi, maxOeufs = K.maxOeufs, prochain = prochain, doublonsBrillant = K.brillantDoublons, xpEvolution = K.xp.evolution, collection = K.collection, trophee18 = C.trophee18 == true, titres = (function() local t = {} for _, rc in ipairs(K.collection or {}) do t[rc.titre] = type(d.Titres) == "table" and d.Titres[rc.titre] == true end return t end)() }
end
local dernier = {}
RF_Eclore.OnServerInvoke = function(player, index)
	if os.clock() - (dernier[player] or 0) < 0.5 then return nil end
	dernier[player] = os.clock()
	local d = donnees(player)
	if not d then return nil end
	local C = d.Compagnons
	index = tonumber(index)
	local o = index and C.oeufs[index]
	if not o or os.time() < o.fin then return { ok = false } end
	table.remove(C.oeufs, index)
	local c = tirer(o.type)
	local avant = C.possedes[c.id] or 0
	C.possedes[c.id] = avant + 1
	local nouveauBrillant = false
	if not C.brillants[c.id] and C.possedes[c.id] >= 1 + K.brillantDoublons then C.brillants[c.id] = true; nouveauBrillant = true end
	ajouterEquipe(C, c.id)
	remplirIncubateur(C)
	Profils.Marquer(player)
	appliquer(player, d)
	sauverVitrine(player, C)
	compterPrets(player, C)
	return { ok = true, id = c.id, nom = c.nom, rarete = c.rarete, oeuf = o.type, copies = C.possedes[c.id], nouveau = avant == 0, brillant = nouveauBrillant }
end
-- achat direct d'un compagnon (Credits) : une seule fois, garanti, sans doublon
local achatEnCours = {}
RF_AcheterCompagnon.OnServerInvoke = function(player, id)
	if type(id) ~= "string" then return { ok = false, code = "inconnu" } end
	local c = PAR_ID[id]
	if not c or c.rarete == "Exclusif" then return { ok = false, code = "inconnu" } end
	local B = K.boutique[c.rarete]
	if not B then return { ok = false, code = "inconnu" } end
	if achatEnCours[player] then return { ok = false, code = "patiente" } end
	achatEnCours[player] = true
	local ok, res = pcall(function()
		local d = donnees(player)
		if not d then return { ok = false, code = "profil" } end
		local C = d.Compagnons
		if (C.possedes[id] or 0) > 0 then return { ok = false, code = "possede" } end
		if (tonumber(d.Niveau) or 1) < B.niveau then return { ok = false, code = "niveau", niveau = B.niveau } end
		if (tonumber(d.Credits) or 0) < B.prix then return { ok = false, code = "credits" } end
		local payeOk = Portefeuille.Depenser(player, B.prix, "Compagnon", c.nom)
		if not payeOk then return { ok = false, code = "credits" } end
		C.possedes[id] = 1
		C.achetes[id] = true
		ajouterEquipe(C, id)
		Profils.Marquer(player)
		appliquer(player, d)
		sauverVitrine(player, C)
		return { ok = true, id = id, nom = c.nom, rarete = c.rarete, prix = B.prix }
	end)
	achatEnCours[player] = nil
	if not ok then return { ok = false, code = "erreur" } end
	return res
end
-- gestion de l'equipe : equiper, remplacer, retirer, version brillante, favori
RF_Equipe.OnServerInvoke = function(player, action, id, valeur)
	if os.clock() - (dernier[player] or 0) < 0.25 then return { ok = false, code = "patiente" } end
	dernier[player] = os.clock()
	local d = donnees(player)
	if not d then return { ok = false, code = "profil" } end
	local C = d.Compagnons
	local max = emplacementsPour(tonumber(d.Niveau) or 1)
	if type(id) ~= "string" or not PAR_ID[id] then return { ok = false, code = "inconnu" } end
	local place
	for i, e in ipairs(C.equipes) do if e.id == id then place = i end end
	if action == "favori" then
		C.favoris[id] = (not C.favoris[id]) or nil
		Profils.Marquer(player)
		return { ok = true }
	end
	if (C.possedes[id] or 0) <= 0 then return { ok = false, code = "non_possede" } end
	if action == "equiper" then
		if place then return { ok = false, code = "deja_equipe" } end
		local brillant = valeur == true and C.brillants[id] == true
		if #C.equipes < max then table.insert(C.equipes, { id = id, brillant = brillant })
		else return { ok = false, code = "plein", emplacements = max } end
	elseif action == "remplacer" then
		local slot = tonumber(valeur)
		if not slot or slot < 1 or slot > #C.equipes or slot ~= math.floor(slot) then return { ok = false, code = "emplacement" } end
		if place then return { ok = false, code = "deja_equipe" } end
		C.equipes[slot] = { id = id, brillant = false }
	elseif action == "retirer" then
		if not place then return { ok = false, code = "non_equipe" } end
		table.remove(C.equipes, place)
	elseif action == "forme" then
		if not place then return { ok = false, code = "non_equipe" } end
		if valeur == true and not C.evolues[id] then return { ok = false, code = "pas_evolue" } end
		C.equipes[place].evo = valeur == true
	elseif action == "brillant" then
		if not place then return { ok = false, code = "non_equipe" } end
		if valeur == true and not C.brillants[id] then return { ok = false, code = "pas_brillant" } end
		C.equipes[place].brillant = valeur == true
	else
		return { ok = false, code = "action" }
	end
	Profils.Marquer(player)
	appliquer(player, d)
	return { ok = true, equipes = C.equipes }
end
-- ancien canal (compatibilite) : equipe dans l'emplacement 1
RE_Equiper.OnServerEvent:Connect(function(player, id, brillant)
	local d = donnees(player)
	if not d or type(id) ~= "string" or not PAR_ID[id] or (d.Compagnons.possedes[id] or 0) <= 0 then return end
	local C = d.Compagnons
	for i = #C.equipes, 1, -1 do if C.equipes[i].id == id then table.remove(C.equipes, i) end end
	table.insert(C.equipes, 1, { id = id, brillant = brillant == true and C.brillants[id] == true })
	Profils.Marquer(player)
	appliquer(player, d)
end)

-- ===== XP des compagnons equipes =====
-- Appele par la fin de partie des 8 mini-jeux (JeuxDefis) et par le tournoi (Evenements), jamais par le client.
-- Partie valide : pas d'abandon, duree >= dureeMin, identifiant de partie jamais vu, au plus une partie recompensee par delai.
local partiesVues = {}
local dernierGain = {}
local signalXP = game.ServerStorage:FindFirstChild("CompagnonsGagnerXP") or Instance.new("BindableEvent")
signalXP.Name = "CompagnonsGagnerXP"; signalXP.Parent = game.ServerStorage
local function donnerXP(player, info)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or type(info) ~= "table" then return end
	local X = K.xp
	local cle = tostring(info.id or "")
	if cle == "" or partiesVues[cle] then return end
	local d = donnees(player)
	if not d then return end
	local C = d.Compagnons
	local gain
	if info.tournoi then
		gain = X.tournoi
	else
		if info.abandon or (tonumber(info.duree) or 0) < X.dureeMin then return end
		-- delai enregistre dans le profil : un changement de serveur ne le remet pas a zero
		local ecoule = os.time() - (tonumber(C.dernierXP) or 0)
		if ecoule < X.delai then
			RE_GainXP:FireClient(player, { recharge = X.delai - ecoule })
			return
		end
		gain = X.partie + (info.victoire and X.victoire or 0) + (info.record and X.record or 0)
		C.dernierXP = os.time()
	end
	partiesVues[cle] = true
	if #C.equipes == 0 then return end
	local gains = {}
	for _, e in ipairs(C.equipes) do
		local cc = PAR_ID[e.id]
		if cc and cc.rarete ~= "Exclusif" then
			local avant = tonumber(C.xp[e.id]) or 0
			C.xp[e.id] = avant + gain
			gains[#gains + 1] = { id = e.id, total = C.xp[e.id] }
			if not C.evolues[e.id] and C.xp[e.id] >= X.evolution then
				C.evolues[e.id] = true
				e.evo = true
				RE_Evolution:FireClient(player, { id = e.id, nom = cc.nom, nomEvo = cc.nomEvo, rarete = cc.rarete })
			end
		end
	end
	Profils.Marquer(player)
	appliquer(player, d)
	if info.victoire or info.tournoi then player:SetAttribute("CelebrationCompagnons", (player:GetAttribute("CelebrationCompagnons") or 0) + 1) end
	RE_GainXP:FireClient(player, { gain = gain, compagnons = gains, seuil = X.evolution, victoire = info.victoire == true, record = info.record == true, tournoi = info.tournoi == true })
end
signalXP.Event:Connect(function(player, info) pcall(donnerXP, player, info) end)
Players.PlayerRemoving:Connect(function(p) dernierGain[p] = nil end)

Players.PlayerAdded:Connect(function(p)
	for _ = 1, 30 do if Profils.Donnees(p) then break end task.wait(1) end
	local d = donnees(p)
	if d then verifier(p, false); appliquer(p, d); sauverVitrine(p, d.Compagnons) end
end)
Players.PlayerRemoving:Connect(function(p) dernier[p] = nil; derniereVitrine[p] = nil; achatEnCours[p] = nil end)
task.spawn(function()
	while true do
		task.wait(5)
		for _, p in ipairs(Players:GetPlayers()) do pcall(verifier, p, true) end
	end
end)

-- point de test, uniquement dans Studio (inactif dans le jeu publie)
if game:GetService("RunService"):IsStudio() then
	local bf = game.ServerStorage:FindFirstChild("TestCompagnons") or Instance.new("BindableFunction"); bf.Name = "TestCompagnons"; bf.Parent = game.ServerStorage
	bf.OnInvoke = function(action, valeur)
		local p = Players:GetPlayers()[1]
		local d = p and donnees(p)
		if not d then return "profil absent" end
		local C = d.Compagnons
		if action == "fortune" then d.FortuneCumulee = valeur; verifier(p, true) end
		if action == "niveau" then d.Niveau = valeur; verifier(p, true); appliquer(p, d) end
		if action == "credits" then return d.Credits end
		if action == "titres" then local t = {} for k in pairs(type(d.Titres) == "table" and d.Titres or {}) do t[#t + 1] = k end return { titres = t, trophee = C.trophee18 == true, aura = p:GetAttribute("AuraCollection") } end
		if action == "retirerTitres" then if type(d.Titres) == "table" then for _, rc in ipairs(K.collection) do d.Titres[rc.titre] = nil end end; C.trophee18 = nil; p:SetAttribute("AuraCollection", nil); poserAura(p); Profils.Marquer(p) return true end
		if action == "xp" then C.xp[valeur.id] = valeur.xp; Profils.Marquer(p); return C.xp[valeur.id] end
		if action == "partie" then donnerXP(p, valeur); return { xp = table.clone(C.xp), evolues = table.clone(C.evolues) } end
		if action == "delai" then dernierGain[p] = nil; C.dernierXP = nil end
		if action == "mur" then derniereVitrine[p] = nil; sauverVitrine(p, C) end
		if action == "finir_oeufs" then for _, o in ipairs(C.oeufs) do o.fin = os.time() - 1 end; compterPrets(p, C) end
		if action == "tirages" then local t = {} for _ = 1, valeur.n do local c = tirer(valeur.type); t[c.rarete] = (t[c.rarete] or 0) + 1 end return t end
		if action == "rembourser" then Portefeuille.Gagner(p, valeur, "Test", "remboursement test"); return d.Credits end
		if action == "sauvegarde" then return { C = table.clone(C), possedes = table.clone(C.possedes), brillants = table.clone(C.brillants), paliers = table.clone(C.paliers), oeufs = table.clone(C.oeufs), file = table.clone(C.file), achetes = table.clone(C.achetes), equipes = table.clone(C.equipes), favoris = table.clone(C.favoris), xp = table.clone(C.xp), evolues = table.clone(C.evolues), equipe = C.equipe, equipeBrillant = C.equipeBrillant, fortune = d.FortuneCumulee, niveau = d.Niveau, credits = d.Credits } end
		if action == "restaurer" then d.Compagnons = valeur.C; d.FortuneCumulee = valeur.fortune; if valeur.niveau then d.Niveau = valeur.niveau end; appliquer(p, d); Profils.Marquer(p) end
		local n, br = 0, 0 for _, v in pairs(C.possedes) do if v > 0 then n += 1 end end
		for _ in pairs(C.brillants) do br += 1 end
		return { fortune = d.FortuneCumulee, oeufs = #C.oeufs, file = #C.file, possedes = n, brillants = br, equipe = C.equipe, niveau = d.Niveau, credits = d.Credits }
	end
end
