-- AscenseursCabines (J2 D-77, J3) : ascenseurs collectifs, option C (cabines jumelles + cabines de transit).
-- Le serveur decide de tout : passagers, acces (au choix, au depart et a l'arrivee), positions, portes.
-- J3 : les portes sont animees chez chaque client (le serveur publie PortesOuvertes et PortesT, pose la position
-- finale et rend le rideau solide a la fin de la fermeture) ; l'etat utile au tableau mural est publie en attributs
-- (joueur : AscCabine, AscChoix, AscAcces, AscTransit ; cabine : Occupants, Depart, Destinations, ArriveeA, ArriveeSens).
-- La logique (etats, trajets, reserve de transits) est dans le module pur Ordonnanceur (teste seul).
-- Un seul systeme a la fois : si l'ancien AscenseursTeleport est actif, ce script ne demarre pas ;
-- si ce script echoue au demarrage, il reactive l'ancien systeme.
-- J4 : formulations francaises des messages d'acces ("retour au hall", "Accès à l'Arcade réservé").
-- K-59 (16/12/2026) : un seul bandeau de refus. L'ascenseur n'appelle plus Zones.Refus (bandeau 🔒 de ClientZones) ;
-- son propre message reprend le niveau requis. Zones, ClientZones et les regles d'acces sont inchanges.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local SSS = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")

local ancien = SSS:FindFirstChild("AscenseursTeleport")
if ancien and ancien.Enabled then
	warn("[AscenseursCabines] AscenseursTeleport est actif : le nouveau systeme ne demarre pas (un seul systeme a la fois).")
	SSS:SetAttribute("AscenseursSysteme", "teleport")
	return
end

local connexions = {}
local actif = false
local function relier(signal, f)
	local c = signal:Connect(f)
	table.insert(connexions, c)
	return c
end

local function demarrer()
	local CFG = require(RS:WaitForChild("AscenseursConfig"))
	local CasinoConfig = require(RS:WaitForChild("CasinoConfig"))
	local Zones = require(SSS:WaitForChild("Zones"))
	local Ordonnanceur = require(script:WaitForChild("Ordonnanceur"))

	local GC = workspace:WaitForChild("GrandCasino")
	local ASC = GC:WaitForChild("Ascenseurs")
	local CAB = GC:WaitForChild("AscenseursCabines")
	local JUM = CAB:WaitForChild("Jumelles")
	local TRA = CAB:WaitForChild("Transit")
	local RID = CAB:WaitForChild("Rideaux")
	local MODELES = SS:WaitForChild("AscenseursCabines_Modeles")
	local GABARIT_TRANSIT = MODELES:WaitForChild("CabineTransitGC")

	local H = CFG.HAUTEUR
	local NOMS = { [0] = "Hall" }
	for _, z in ipairs(CasinoConfig.ZONES) do
		if z.etage and z.etage > 0 and not NOMS[z.etage] then NOMS[z.etage] = z.nom end
	end
	local function nomEtage(n) return NOMS[n] or ("Étage " .. n) end
	-- J4 : formulations francaises ("retour au hall", "accès à l'Arcade", "accès au Diamond Club")
	local function lieu(n, prep)
		local base = (n == 0) and "hall" or nomEtage(n)
		local voyelle = string.match(base, "^[AEIOUYaeiouy]") ~= nil
		if prep == "à" then return voyelle and ("à l'" .. base) or ("au " .. base) end
		local art = voyelle and ("l'" .. base) or ("le " .. base)
		return prep and (prep .. " " .. art) or art
	end
	-- K-59 : meme information que l'ancien bandeau 🔒 (niveau de la zone de l'etage), lue sans modifier Zones
	local function exigence(etage)
		for _, z in pairs(Zones.ParId) do
			if z.etage == etage and z.niveau then return (" (niveau %d requis)"):format(z.niveau) end
		end
		return ""
	end

	-- ===== echanges =====
	local remotes = RS:FindFirstChild("AscenseurRemotes") or Instance.new("Folder")
	remotes.Name = "AscenseurRemotes"
	remotes.Parent = RS
	local function remote(classe, nom)
		local r = remotes:FindFirstChild(nom) or Instance.new(classe)
		r.Name = nom
		r.Parent = remotes
		return r
	end
	local RE_Ouvrir = remote("RemoteEvent", "Ouvrir")
	local RE_Fondu = remote("RemoteEvent", "Fondu")
	local RF_Aller = remote("RemoteFunction", "Aller")
	local RE_Choisir = remote("RemoteEvent", "Choisir")
	local RE_Retour = remote("RemoteEvent", "Retour")
	local RE_Trajet = remote("RemoteEvent", "Trajet")
	local RE_Tableau = remote("RemoteEvent", "Tableau") -- J3 : ouvre le tableau des etages du joueur (K-53)

	-- ===== acces (Zones inchange ; refus d'essai possible dans Studio seulement) =====
	local refusEssai = {} -- [userId] = { [etage] = true }
	local fantomes = {} -- Studio seulement : [cle] = { ids negatifs } (passagers simules, essai K-55)
	local function peutAller(id, etage)
		if id < 0 then return true end -- passager simule (Studio)
		local p = Players:GetPlayerByUserId(id)
		if not p then return false end
		if refusEssai[id] and refusEssai[id][etage] then return false end
		return Zones.PeutAllerEtage(p, etage)
	end
	local O = Ordonnanceur.nouveau(CFG, peutAller)

	-- ===== cabines, portes et verrous =====
	local SENS = { Est = 1, Ouest = -1 }
	local cabines = {} -- [cle] = { modele, asc, niveau, pivot, portes, rideau, bouton, ascModele }
	for _, m in ipairs(JUM:GetChildren()) do
		local asc, niveau = m:GetAttribute("Ascenseur"), m:GetAttribute("Niveau")
		local am = ASC:FindFirstChild("Ascenseur_" .. tostring(asc))
		local portes = am and am:FindFirstChild("Portes" .. tostring(niveau))
		local rideau = RID:FindFirstChild("Rideau_" .. tostring(asc) .. "_" .. tostring(niveau))
		assert(am and portes and rideau and SENS[asc], "cabine incomplete : " .. m.Name)
		local cle = Ordonnanceur.cle(asc, niveau)
		cabines[cle] = {
			cle = cle, modele = m, asc = asc, niveau = niveau, pivot = m:GetPivot(), ascModele = am,
			g = portes:FindFirstChild("VantailG"), d = portes:FindFirstChild("VantailD"), rideau = rideau,
			bouton = am:FindFirstChild("BoutonAppel" .. tostring(niveau)), tableau = m:FindFirstChild("TableauEtages"),
		}
		O:ajouterCabine(asc, niveau)
	end
	local function cabineDe(asc, niveau) return cabines[Ordonnanceur.cle(asc, niveau)] end

	-- J3 : chaque client anime les vantaux (acceleration et deceleration) a partir de PortesT (temps serveur) ;
	-- le serveur pose seulement la position finale, a la fin du mouvement (meme duree PORTES_ANIM).
	-- Le rideau (protection physique) n'est solide qu'une fois les portes fermees (action verrou).
	local jetonPortes = {}
	local function portes(cab, ouvrir)
		cab.rideau.CanCollide = false -- les vantaux n'ont pas de collision : rien ne pousse ni n'ecrase un avatar
		cab.modele:SetAttribute("PortesT", workspace:GetServerTimeNow())
		cab.modele:SetAttribute("PortesOuvertes", ouvrir)
		local g, d = cab.g, cab.d
		if not (g and d) then return end
		local gz, dz = g:GetAttribute("ZFerme"), d:GetAttribute("ZFerme")
		if not (gz and dz) then return end
		local jeton = (jetonPortes[cab.cle] or 0) + 1
		jetonPortes[cab.cle] = jeton
		task.delay(CFG.PORTES_ANIM, function()
			if jetonPortes[cab.cle] ~= jeton then return end -- mouvement interrompu par un autre
			local off = ouvrir and 2.8 or 0
			local s = (gz < dz) and 1 or -1
			g.Position = Vector3.new(g.Position.X, g.Position.Y, gz - off * s)
			d.Position = Vector3.new(d.Position.X, d.Position.Y, dz + off * s)
		end)
	end

	-- ===== reperes =====
	-- repere d'une cabine : +X vers la porte, dessus du plancher a y = 0 ; plan des portes en x = 4
	local INT_X0, INT_X1, INT_Z = -3.5, 3.6, 3.45
	local SEUIL_X1, SEUIL_Z = 6.2, 3.2
	local PASSAGER_X = 3.1 -- J3 : un passager dont la racine est en deca ne bloque jamais les portes
	local BALAYAGE_CF, BALAYAGE_T = CFrame.new(4, 3.8, 0), Vector3.new(1.2, 7.4, 6.0)
	local PLACES = {}
	for _, x in ipairs({ -2.2, 0, 2.2 }) do
		for _, z in ipairs({ -2.2, 0, 2.2 }) do table.insert(PLACES, Vector3.new(x, 0, z)) end
	end
	local PALIER = {} -- emplacements devant les portes (repere cabine) : 1re couronne puis 2e
	for _, x in ipairs({ 7.5, 10, 12.5 }) do
		for _, z in ipairs({ -3.75, -1.25, 1.25, 3.75 }) do table.insert(PALIER, Vector3.new(x, 0, z)) end
	end
	for _, x in ipairs({ 15, 17.5 }) do
		for _, z in ipairs({ -6.25, -3.75, -1.25, 1.25, 3.75, 6.25 }) do table.insert(PALIER, Vector3.new(x, 0, z)) end
	end
	local HALL = Vector3.new(0, 0, -40)

	local function racineDe(p)
		local ch = p.Character
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		local h = ch and ch:FindFirstChildOfClass("Humanoid")
		if hrp and h and h.Health > 0 then return hrp, h, ch end
		return nil
	end
	local function hauteurRacine(h, hrp)
		if h.RigType == Enum.HumanoidRigType.R6 then return 3 end
		return h.HipHeight + hrp.Size.Y / 2
	end
	local function persoDe(part)
		local m = part:FindFirstAncestorWhichIsA("Model")
		while m and not m:FindFirstChildOfClass("Humanoid") do m = m:FindFirstAncestorWhichIsA("Model") end
		return m
	end

	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	-- aucun personnage ni piece solide dans le volume d'un avatar pose sur ce sol
	local function libre(solCF, ignorer)
		params.FilterDescendantsInstances = { ignorer }
		for _, p in ipairs(workspace:GetPartBoundsInBox(solCF * CFrame.new(0, 2.9, 0), Vector3.new(2.2, 4.8, 2.2), params)) do
			if p.CanCollide or persoDe(p) then return false end
		end
		return true
	end
	local rayon = RaycastParams.new()
	rayon.FilterType = Enum.RaycastFilterType.Exclude
	local function solSous(pos, yAttendu)
		local liste = { CAB }
		for _, q in ipairs(Players:GetPlayers()) do if q.Character then table.insert(liste, q.Character) end end
		rayon.FilterDescendantsInstances = liste
		local r = workspace:Raycast(pos + Vector3.new(0, 4, 0), Vector3.new(0, -9, 0), rayon)
		if r and r.Instance.CanCollide and r.Normal.Y > 0.7 and math.abs(r.Position.Y - yAttendu) < 2.5 then return r.Position.Y end
		return nil
	end
	local function placer(p, solCF)
		local hrp, h, ch = racineDe(p)
		if not hrp then return false end
		local cf = solCF * CFrame.new(0, hauteurRacine(h, hrp) + 0.05, 0)
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		ch:PivotTo(cf)
		return true
	end

	-- palier devant les portes (couronnes), puis le reste de l'etage, puis le hall, puis la reapparition
	local function surPalier(p, asc, niveau)
		local cab = cabineDe(asc, niveau)
		if not cab then return false end
		local _, _, ch = racineDe(p)
		if not ch then return false end
		local vers = cab.pivot.RightVector
		for _, l in ipairs(PALIER) do
			local w = cab.pivot * CFrame.new(l)
			local y = solSous(w.Position, niveau * H)
			if y then
				local pos = Vector3.new(w.X, y, w.Z)
				local cf = CFrame.lookAt(pos, pos + vers)
				if libre(cf, ch) then return placer(p, cf) end
			end
		end
		for r = 20, 30, 2.5 do
			for a = 0, 330, 30 do
				local w = cab.pivot * CFrame.new(4 + r * math.cos(math.rad(a)), 0, r * math.sin(math.rad(a)))
				local y = solSous(w.Position, niveau * H)
				if y and Zones.EtagePour(Vector3.new(w.X, y + 3, w.Z)) == niveau then
					local cf = CFrame.new(w.X, y, w.Z)
					if libre(cf, ch) then return placer(p, cf) end
				end
			end
		end
		return false
	end
	local function auHall(p)
		local _, _, ch = racineDe(p)
		if not ch then return false end
		for r = 0, 24, 3 do
			for a = 0, (r == 0) and 0 or 330, 30 do
				local w = HALL + Vector3.new(r * math.cos(math.rad(a)), 0, r * math.sin(math.rad(a)))
				local y = solSous(w, 0)
				if y then
					local cf = CFrame.new(w.X, y, w.Z)
					if libre(cf, ch) then return placer(p, cf) end
				end
			end
		end
		return false
	end
	local function secours(p, asc, niveau, message)
		if not racineDe(p) then return "absent" end
		if asc and niveau and Zones.PeutAllerEtage(p, niveau) and surPalier(p, asc, niveau) then
			RE_Retour:FireClient(p, { code = "secours", texte = message or "Ascenseur : vous êtes sur le palier." })
			return "palier"
		end
		if auHall(p) then
			RE_Retour:FireClient(p, { code = "secours", texte = "Ascenseur indisponible : retour au hall." })
			return "hall"
		end
		pcall(function() p:LoadCharacter() end) -- dernier recours, aucune attente infinie
		return "reapparition"
	end

	-- place un joueur dans une cabine (meme position relative si libre, sinon une des 9 places)
	local function dansCabine(p, cab, relatif)
		local hrp, h, ch = racineDe(p)
		if not hrp then return false end
		local essais = {}
		if relatif then table.insert(essais, Vector3.new(math.clamp(relatif.X, -2.4, 2.4), 0, math.clamp(relatif.Z, -2.4, 2.4))) end
		for _, l in ipairs(PLACES) do table.insert(essais, l) end
		for _, l in ipairs(essais) do
			local cf = cab.pivot * CFrame.new(l)
			if libre(cf, ch) then return placer(p, cf) end
		end
		return false
	end

	-- ===== cabines de transit =====
	local transits = { Est = {}, Ouest = {} }
	local function pivotTransit(asc, i)
		local ligne, col = (i - 1) % 6, (i - 1) // 6
		if asc == "Est" then return CFrame.new(41 + 14 * col, -250, -25 + 14 * ligne) end
		return CFrame.new(-41 - 14 * col, -250, -25 + 14 * ligne) * CFrame.Angles(0, math.pi, 0)
	end
	for _, m in ipairs(TRA:GetChildren()) do
		local asc, i = m:GetAttribute("Ascenseur"), m:GetAttribute("Index")
		if transits[asc] and i then
			transits[asc][i] = m
			O:ajouterTransit(asc, i, 0)
		end
	end
	local function creerTransit(asc, i)
		if transits[asc][i] then return end
		local m = GABARIT_TRANSIT:Clone()
		m.Name = ("Transit_%s_%d"):format(asc, i)
		m:SetAttribute("Ascenseur", asc)
		m:SetAttribute("Index", i)
		m:SetAttribute("Libre", true)
		m:SetAttribute("Supplementaire", true)
		m.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
		m:PivotTo(pivotTransit(asc, i))
		m.Parent = TRA
		transits[asc][i] = m
	end
	local function retirerTransit(asc, i)
		local m = transits[asc][i]
		if m and m:GetAttribute("Supplementaire") then m:Destroy() end -- clone cree en jeu, jamais une piece du decor
		transits[asc][i] = nil
	end

	-- ===== joueurs =====
	local function joueurDe(id) return Players:GetPlayerByUserId(id) end
	local function message(p, code, texte)
		if p then RE_Retour:FireClient(p, { code = code, texte = texte }) end
	end
	local enTrajet = {} -- [userId] = { trajet, transit, asc, depart }

	-- ===== execution des actions de l'ordonnanceur =====
	local executer = {}
	function executer.portes(a)
		local cab = cabines[a.cle]
		portes(cab, a.ouvrir)
	end
	function executer.verrou(a)
		local cab = cabines[a.cle]
		cab.rideau.CanCollide = true
	end
	function executer.annonce(a)
		-- l'attribut Depart est tenu a jour par publier() (reouvertures, annulations)
	end
	function executer.saturation(a)
		for _, id in ipairs(a.ids) do message(joueurDe(id), "saturation", "Départ imminent…") end
		CAB:SetAttribute("Saturations", (CAB:GetAttribute("Saturations") or 0) + 1)
	end
	function executer.differe(a)
		for _, id in ipairs(a.ids) do message(joueurDe(id), "differe", "Départ au prochain voyage.") end
		CAB:SetAttribute("Saturations", (CAB:GetAttribute("Saturations") or 0) + 1)
	end
	function executer.refus(a)
		local p = joueurDe(a.id)
		if p then
			message(p, "refus", ("Accès %s réservé%s : vous restez ici."):format(lieu(a.etage, "à"), exigence(a.etage)))
		end
	end
	function executer.message(a)
		if a.code == "inactif" then message(joueurDe(a.id), "inactif", "Choisissez un étage ou sortez de la cabine.") end
	end
	function executer.sortir(a)
		local p = joueurDe(a.id)
		local cab = cabines[a.cle]
		if p and cab and surPalier(p, cab.asc, cab.niveau) then
			message(p, "sortie", "Cabine libérée : vous êtes sur le palier.")
		elseif p then
			secours(p, nil, nil)
		end
	end
	function executer.repousser(a)
		local cab = cabines[a.cle]
		for _, id in ipairs(a.ids) do
			local p = joueurDe(id)
			local hrp = p and racineDe(p)
			if hrp then
				local l = cab.pivot:PointToObjectSpace(hrp.Position)
				local ok = false
				if l.X < 4 then
					ok = dansCabine(p, cab, Vector3.new(2.2, 0, l.Z)) -- deja presque dedans : un pas vers l'interieur
				else
					ok = surPalier(p, cab.asc, cab.niveau) -- sinon : sur le palier, a 3 studs au moins
					message(p, "portes", "Merci de ne pas bloquer les portes.")
				end
				if not ok then secours(p, cab.asc, cab.niveau) end
			end
		end
	end
	-- K-55 : avatar non joueur dans le passage apres 2 reouvertures : replace sur le palier s'il est mobile,
	-- ignore pendant ANTI_BLOCAGE s'il est fixe (ancre) ; jamais de fermeture sur un avatar qui bouge encore
	local pnjIgnores = {} -- [modele] = instant (os.clock) jusqu'auquel il ne bloque plus les portes
	local paramsBalayage = OverlapParams.new()
	paramsBalayage.FilterType = Enum.RaycastFilterType.Exclude
	paramsBalayage.FilterDescendantsInstances = { CAB, ASC }
	local function pnjDans(cab)
		local l = {}
		for _, part in ipairs(workspace:GetPartBoundsInBox(cab.pivot * BALAYAGE_CF, BALAYAGE_T, paramsBalayage)) do
			local m = persoDe(part)
			if m and not Players:GetPlayerFromCharacter(m) and not table.find(l, m) then table.insert(l, m) end
		end
		return l
	end
	function executer.repousserPNJ(a)
		local cab = cabines[a.cle]
		local now = os.clock()
		for _, m in ipairs(pnjDans(cab)) do
			local racine = m.PrimaryPart or m:FindFirstChild("HumanoidRootPart")
			local place = false
			if racine and not racine.Anchored then
				for _, l in ipairs(PALIER) do
					local w = cab.pivot * CFrame.new(l)
					local y = solSous(w.Position, cab.niveau * H)
					if y then
						local pos = Vector3.new(w.X, y, w.Z)
						local cf = CFrame.lookAt(pos, pos + cab.pivot.RightVector)
						if libre(cf, m) then
							local h = m:FindFirstChildOfClass("Humanoid")
							racine.AssemblyLinearVelocity = Vector3.zero
							m:PivotTo(cf * CFrame.new(0, (h and hauteurRacine(h, racine) or 3) + 0.05, 0))
							place = true
							break
						end
					end
				end
			end
			if not place then pnjIgnores[m] = now + CFG.ANTI_BLOCAGE end
			CAB:SetAttribute(place and "PNJReplaces" or "PNJIgnores", (CAB:GetAttribute(place and "PNJReplaces" or "PNJIgnores") or 0) + 1)
		end
	end
	local arriveeDe = {} -- [modele de cabine] = trajet dont l'arrivee est annoncee au palier (J3)
	function executer.annulerArrivee(a) -- J3 : trajet interrompu : ni fleche ni carillon pour une cabine qui n'arrivera pas
		local destCab = cabineDe(a.asc, a.niveau)
		if destCab and arriveeDe[destCab.modele] == a.trajet then
			arriveeDe[destCab.modele] = nil
			destCab.modele:SetAttribute("ArriveeA", nil)
			destCab.modele:SetAttribute("ArriveeSens", nil)
		end
	end
	function executer.embarquer(a)
		local cab = cabines[a.cle]
		local destCab = cabineDe(a.asc, a.dest)
		local tm = transits[a.asc][a.transit]
		if tm then tm:SetAttribute("Libre", false) end
		local tPivot = tm and tm:GetPivot() or pivotTransit(a.asc, a.transit)
		local tServeur = workspace:GetServerTimeNow()
		if destCab then
			-- indicateurs et carillon d'arrivee (clients)
			destCab.modele:SetAttribute("ArriveeA", tServeur + a.duree)
			destCab.modele:SetAttribute("ArriveeSens", a.dest > a.depart and 1 or -1)
			arriveeDe[destCab.modele] = a.trajet
		end
		for _, id in ipairs(a.ids) do
			local p = joueurDe(id)
			local hrp, _, ch = racineDe(p or {})
			if p and hrp then
				local rel = cab.pivot:ToObjectSpace(hrp.CFrame)
				hrp.AssemblyLinearVelocity = Vector3.zero
				ch:PivotTo(tPivot * rel)
				enTrajet[id] = { trajet = a.trajet, asc = a.asc, depart = a.depart, dest = a.dest, transit = a.transit }
				RE_Trajet:FireClient(p, { etape = "depart", tDepart = tServeur, duree = a.duree, dest = a.dest, depart = a.depart, asc = a.asc, transit = a.transit })
				task.spawn(function() pcall(function() p:RequestStreamAroundAsync(destCab.pivot.Position, 3) end) end)
				-- K-52 : plus de fondu portant le nom de la destination ; le nom n'est affiche qu'a l'arrivee reelle
			else
				O:retirerJoueur(id, os.clock())
			end
		end
	end
	local function libererTransitModele(asc, i)
		local tm = transits[asc] and transits[asc][i]
		if tm then tm:SetAttribute("Libre", true) end
	end
	function executer.arriver(a)
		local cab = cabines[a.cle]
		local tm = transits[a.asc][a.transit]
		local tPivot = tm and tm:GetPivot() or pivotTransit(a.asc, a.transit)
		for _, id in ipairs(a.ids) do
			local p = joueurDe(id)
			enTrajet[id] = nil
			local hrp = p and racineDe(p)
			if hrp then
				local rel = tPivot:PointToObjectSpace(hrp.Position)
				if dansCabine(p, cab, rel) then
					RE_Trajet:FireClient(p, { etape = "arrivee", niveau = a.niveau, nom = nomEtage(a.niveau) })
				elseif surPalier(p, a.asc, a.niveau) then
					message(p, "palier", "Cabine complète : arrivée sur le palier.")
					RE_Trajet:FireClient(p, { etape = "arrivee", niveau = a.niveau, nom = nomEtage(a.niveau) })
				else
					secours(p, a.asc, a.niveau)
					RE_Trajet:FireClient(p, { etape = "fin" })
				end
			end
		end
		libererTransitModele(a.asc, a.transit)
		O:confirmer(a.trajet, a.cle, #a.ids)
	end
	function executer.palier(a)
		for _, id in ipairs(a.ids) do
			local p = joueurDe(id)
			enTrajet[id] = nil
			if p and racineDe(p) then
				if surPalier(p, a.asc, a.niveau) then
					message(p, "palier", "Cabine complète : arrivée sur le palier.")
					RE_Trajet:FireClient(p, { etape = "arrivee", niveau = a.niveau, nom = nomEtage(a.niveau) })
				else
					secours(p, a.asc, a.niveau)
					RE_Trajet:FireClient(p, { etape = "fin" })
				end
			end
		end
		libererTransitModele(a.asc, a.transit)
		O:confirmer(a.trajet)
	end
	function executer.retour(a)
		-- refus a l'arrivee (acces change pendant le trajet) : retour au palier de depart
		for _, id in ipairs(a.ids) do
			local p = joueurDe(id)
			enTrajet[id] = nil
			if p and racineDe(p) then
				local cab = cabineDe(a.asc, a.niveau)
				if not (cab and dansCabine(p, cab, nil)) then secours(p, a.asc, a.niveau) end
				message(p, "retour", ("Accès %s retiré pendant le trajet : retour %s."):format(lieu(a.etage, "à"), lieu(a.niveau, "à")))
				RE_Trajet:FireClient(p, { etape = "fin", retour = true, niveau = a.niveau, nom = nomEtage(a.niveau) })
			end
		end
		O:confirmer(a.trajet)
	end
	function executer.secours(a)
		for _, id in ipairs(a.ids) do
			local p = joueurDe(id)
			enTrajet[id] = nil
			if p then
				secours(p, a.asc, a.niveau)
				RE_Trajet:FireClient(p, { etape = "fin" })
			end
		end
		CAB:SetAttribute("Secours", (CAB:GetAttribute("Secours") or 0) + 1)
	end
	function executer.creerTransit(a) creerTransit(a.asc, a.index) end
	function executer.retirerTransit(a) retirerTransit(a.asc, a.index) end

	local function traiter(actions)
		for _, a in ipairs(actions) do
			local f = executer[a.type]
			if f then
				local ok, err = pcall(f, a)
				if not ok then
					warn("[AscenseursCabines] action " .. a.type .. " : " .. tostring(err))
					CAB:SetAttribute("Erreurs", (CAB:GetAttribute("Erreurs") or 0) + 1)
				end
			end
		end
	end

	-- ===== observation des cabines (positions des racines : aucun volume interroge sauf portes en fermeture) =====
	local function observer(now)
		local dedans, seuils = {}, {}
		for cle in pairs(cabines) do
			dedans[cle] = table.clone(fantomes[cle] or {})
			seuils[cle] = {}
		end
		for _, p in ipairs(Players:GetPlayers()) do
			local hrp = racineDe(p)
			if hrp and not enTrajet[p.UserId] then
				local pos = hrp.Position
				local asc = (pos.X > 30 and "Est") or (pos.X < -30 and "Ouest") or nil
				if asc and pos.Y > -3 and pos.Y < 102 then
					local niveau = math.clamp(math.floor((pos.Y + 2) / H), 0, CFG.NIVEAU_MAX)
					local cab = cabineDe(asc, niveau)
					if cab then
						local l = cab.pivot:PointToObjectSpace(pos)
						if l.Y > -1 and l.Y < 9.5 then
							if l.X >= INT_X0 and l.X <= INT_X1 and math.abs(l.Z) <= INT_Z then
								table.insert(dedans[cab.cle], p.UserId)
							elseif l.X > INT_X1 and l.X <= SEUIL_X1 and math.abs(l.Z) <= SEUIL_Z then
								table.insert(seuils[cab.cle], p.UserId)
							end
						end
					end
				end
			end
		end
		for cle, cab in pairs(cabines) do
			local occupe = #seuils[cle] > 0
			local etat = O.cabines[cle].etat
			if not occupe and etat == "fermeture" then
				-- passage des portes : tout avatar (joueur ou non) qui le touche
				for _, part in ipairs(workspace:GetPartBoundsInBox(cab.pivot * BALAYAGE_CF, BALAYAGE_T, paramsBalayage)) do
					local m = persoDe(part)
					if m and pnjIgnores[m] then
						if pnjIgnores[m] > now and m.Parent then m = nil else pnjIgnores[m] = nil end
					end
					local q = m and Players:GetPlayerFromCharacter(m)
					if q and table.find(dedans[cle], q.UserId) then
						-- J3 (K-55) : passager bien dans la cabine (devant le tableau, un bras dans le passage) :
						-- il ne bloque pas les portes ; trop pres du plan des portes, il est traite comme un seuil
						-- (un pas vers l'interieur), sinon la fermeture bouclait sans fin
						local hrp = racineDe(q)
						if hrp and cab.pivot:PointToObjectSpace(hrp.Position).X > PASSAGER_X then
							occupe = true
							if not table.find(seuils[cle], q.UserId) then table.insert(seuils[cle], q.UserId) end
						end
					elseif m then
						occupe = true
						if q and not table.find(seuils[cle], q.UserId) then table.insert(seuils[cle], q.UserId) end
					end
				end
			end
			O:observer(cle, dedans[cle], seuils[cle], occupe, now)
		end
	end

	-- ===== filet de securite (2 Hz) =====
	local horsTrajet = {} -- [userId] = premier instant vu dans la zone des transits sans trajet
	local function dansZoneTransit(pos)
		local ax = math.abs(pos.X)
		return ax > 25 and ax < 125 and pos.Z > -45 and pos.Z < 70 and pos.Y > -285 and pos.Y < -215
	end
	local function filet(now)
		for _, p in ipairs(Players:GetPlayers()) do
			local hrp = racineDe(p)
			if hrp then
				local pos, id = hrp.Position, p.UserId
				if dansZoneTransit(pos) and not enTrajet[id] then
					horsTrajet[id] = horsTrajet[id] or now
					if now - horsTrajet[id] > 1 then
						horsTrajet[id] = nil
						secours(p, nil, nil)
						CAB:SetAttribute("Recuperations", (CAB:GetAttribute("Recuperations") or 0) + 1)
					end
				else
					horsTrajet[id] = nil
				end
				-- dans un puits, hors cabine et hors seuil : replace sur le palier autorise le plus proche
				local ax = math.abs(pos.X)
				if ax > 36.4 and ax < 45.1 and pos.Z > -29.6 and pos.Z < -20.4 and pos.Y > -2 and pos.Y < 102 and not enTrajet[id] then
					local asc = pos.X > 0 and "Est" or "Ouest"
					local niveau = math.clamp(math.floor((pos.Y + 2) / H), 0, CFG.NIVEAU_MAX)
					local cab = cabineDe(asc, niveau)
					local l = cab.pivot:PointToObjectSpace(pos)
					local dans = l.X >= INT_X0 - 0.3 and l.X <= SEUIL_X1 and math.abs(l.Z) <= INT_Z + 0.3 and l.Y > -1 and l.Y < 9.5
					if not dans then
						secours(p, asc, niveau, "Ascenseur : vous êtes sur le palier.")
						CAB:SetAttribute("Recuperations", (CAB:GetAttribute("Recuperations") or 0) + 1)
					end
				end
			end
		end
	end

	-- ===== demandes =====
	local derniereDemande = {}
	local function trop(p)
		local t = os.clock()
		if t - (derniereDemande[p] or 0) < CFG.DEMANDE_MIN then return true end
		derniereDemande[p] = t
		return false
	end
	local function liste(p)
		local l = {}
		for n = 0, CFG.NIVEAU_MAX do l[#l + 1] = { niveau = n, nom = nomEtage(n), ok = Zones.PeutAllerEtage(p, n) } end
		return l
	end
	local TEXTES = {
		complet = "Cabine complète : prenez le voyage suivant.",
		hors_cabine = "Entrez dans la cabine pour choisir un étage.",
		limite = "Trop de changements : patientez jusqu'au départ.",
		meme_etage = "Vous êtes déjà à cet étage.",
	}
	local function choix(p, etage)
		local ok, code = O:choisir(p.UserId, etage, os.clock())
		if ok then
			message(p, "choix", ("Destination : %s."):format(nomEtage(etage)))
		elseif code == "refus" then
			message(p, "refus", ("Accès %s réservé%s."):format(lieu(etage, "à"), exigence(etage)))
		elseif TEXTES[code] then
			message(p, code, TEXTES[code])
		end
		return ok, code
	end
	local function cabineDuJoueur(p)
		local j = O.joueurs[p.UserId]
		return j and j.cabine and cabines[j.cabine]
	end

	-- ancien menu (ClientAscenseurs) : conserve pour le choix en J2
	RF_Aller.OnServerInvoke = function(p, nomAsc, niveau)
		niveau = tonumber(niveau)
		if type(nomAsc) ~= "string" or not niveau then return { ok = false } end
		local cab = cabineDuJoueur(p)
		if not cab or cab.ascModele.Name ~= nomAsc then
			message(p, "hors_cabine", TEXTES.hors_cabine)
			return { ok = false, erreur = "hors_cabine" }
		end
		local ok, code = choix(p, niveau)
		return { ok = ok, erreur = code }
	end
	relier(RE_Choisir.OnServerEvent, function(p, action, etage)
		if trop(p) then return end
		if action == "choisir" and type(etage) == "number" then
			choix(p, etage)
		elseif action == "annuler" then
			local ok = O:annuler(p.UserId, os.clock())
			if ok then message(p, "annule", "Destination annulée.") end
		end
	end)
	-- J3 (K-53) : le tableau des etages du joueur (ClientAscenseursCabines) remplace l'ancien menu dans les cabines.
	-- L'ancien menu (RE_Ouvrir, RF_Aller) reste branche pour le retour en arriere.
	local function ouvrirMenu(p, cab)
		RE_Tableau:FireClient(p, cab.cle)
	end
	for _, cab in pairs(cabines) do
		local pp = cab.bouton and cab.bouton:FindFirstChildOfClass("ProximityPrompt")
		if pp then
			pp.Enabled = true
			pp.ActionText = "Appeler l'ascenseur"
			relier(pp.Triggered, function(p)
				if trop(p) then return end
				local dans = cabineDuJoueur(p)
				if dans then ouvrirMenu(p, dans) return end -- depuis la cabine (secours si l'invite du client n'est pas a jour)
				local hrp = racineDe(p)
				if hrp and (hrp.Position - cab.bouton.Position).Magnitude < 16 then O:appel(cab.asc, cab.niveau, os.clock()) end
			end)
		end
		if cab.tableau then
			local tp = cab.tableau:FindFirstChild("ChoisirEtage") or Instance.new("ProximityPrompt")
			tp.Name = "ChoisirEtage"
			tp.ActionText = "Choisir l'étage"
			tp.ObjectText = "Ascenseur"
			tp.MaxActivationDistance = 7
			tp.RequiresLineOfSight = false
			tp.HoldDuration = 0
			tp.Parent = cab.tableau
			relier(tp.Triggered, function(p)
				if trop(p) then return end
				local dans = cabineDuJoueur(p)
				if dans == cab then ouvrirMenu(p, cab) else message(p, "hors_cabine", TEXTES.hors_cabine) end
			end)
		end
		cab.rideau.CanCollide = true -- etat initial : portes fermees
		cab.modele:SetAttribute("PortesOuvertes", false)
	end

	local function oublier(p)
		enTrajet[p.UserId] = nil
		horsTrajet[p.UserId] = nil
		O:retirerJoueur(p.UserId, os.clock())
	end
	relier(Players.PlayerRemoving, function(p)
		derniereDemande[p] = nil
		oublier(p)
	end)
	local function suivre(p)
		relier(p.CharacterRemoving, function() oublier(p) end)
		-- la mort libere aussitot (sans attendre la reapparition) : trajet clos, transit et places rendus
		local function perso(ch)
			local h = ch:WaitForChild("Humanoid", 10)
			if h then h.Died:Connect(function() if actif then oublier(p) end end) end -- detruite avec le personnage
		end
		if p.Character then task.spawn(perso, p.Character) end
		relier(p.CharacterAdded, perso)
	end
	for _, p in ipairs(Players:GetPlayers()) do suivre(p) end
	relier(Players.PlayerAdded, suivre)

	-- attribut Libre des modeles de transit aligne sur l'ordonnanceur (y compris apres une mort ou une deconnexion)
	local function synchroTransits()
		for asc, l in pairs(O.transits) do
			for i, t in pairs(l) do
				local m = transits[asc] and transits[asc][i]
				if m and m:GetAttribute("Libre") ~= t.libre then m:SetAttribute("Libre", t.libre) end
			end
		end
	end

	-- ===== publication de l'etat pour les clients (J3) : attributs modifies seulement quand ils changent =====
	local cache = {}
	local function poser(inst, nom, valeur)
		local c = cache[inst]
		if not c then
			c = {}
			cache[inst] = c
		end
		if c[nom] ~= valeur then
			c[nom] = valeur
			inst:SetAttribute(nom, valeur)
		end
	end
	local departCache = {} -- [cle] = { departA (os.clock), temps serveur publie }
	local function publier(avecAcces)
		local prev = O:previsions()
		for cle, cab in pairs(cabines) do
			local c = O.cabines[cle]
			local nCh = 0
			for id in pairs(c.occupants) do
				local j = O.joueurs[id]
				if j and j.choix then nCh += 1 end
			end
			poser(cab.modele, "Occupants", c.nOcc)
			poser(cab.modele, "Choisisseurs", nCh)
			-- depart effectif : fin de la fermeture des portes (annonce, ou ouverture minimale apres une arrivee)
			local dA = c.departA and math.max(c.departA, c.ouvertMin or 0) or nil
			if c.etat == "fermeture" and c.versDepart then dA = c.t end
			local dc = departCache[cle]
			if dA == nil then
				departCache[cle] = nil
				poser(cab.modele, "Depart", nil)
			elseif not dc or dc[1] ~= dA then
				local ts = workspace:GetServerTimeNow() + (dA - os.clock()) + CFG.PORTES_ANIM
				departCache[cle] = { dA, ts }
				poser(cab.modele, "Depart", ts)
			end
			poser(cab.modele, "Destinations", table.concat(O:_destinations(c), ","))
		end
		for _, p in ipairs(Players:GetPlayers()) do
			local id = p.UserId
			local j = O.joueurs[id]
			local et = enTrajet[id]
			poser(p, "AscCabine", j and j.cabine or nil)
			poser(p, "AscChoix", j and j.cabine and j.choix or nil)
			local tr = nil
			if et then
				tr = et.asc .. "_" .. et.transit
			elseif j and j.cabine and j.choix then
				local pr = prev[j.cabine]
				local i = pr and pr[j.choix]
				if i then tr = cabines[j.cabine].asc .. "_" .. i end
			end
			poser(p, "AscTransit", tr)
			if avecAcces then
				local l = {}
				for n = 0, CFG.NIVEAU_MAX do
					if peutAller(id, n) then table.insert(l, tostring(n)) end
				end
				poser(p, "AscAcces", table.concat(l, ","))
			end
		end
	end
	relier(Players.PlayerRemoving, function(p) cache[p] = nil end)

	-- ===== boucle (10 Hz) et filet (2 Hz) =====
	local acc, accFilet, cout, n = 0, 0, 0, 0
	relier(RunService.Heartbeat, function(dt)
		acc += dt
		accFilet += dt
		if acc < CFG.PERIODE then return end
		acc = 0
		local t0 = os.clock()
		local now = t0
		local ok, err = pcall(function()
			observer(now)
			traiter(O:tick(now))
			local filetPas = accFilet >= CFG.FILET_PERIODE
			if filetPas then
				accFilet = 0
				filet(now)
				synchroTransits()
			end
			publier(filetPas)
		end)
		if not ok then
			warn("[AscenseursCabines] pas : " .. tostring(err))
			CAB:SetAttribute("Erreurs", (CAB:GetAttribute("Erreurs") or 0) + 1)
		end
		cout += os.clock() - t0
		n += 1
		if n >= 50 then
			script:SetAttribute("CoutMoyenMs", math.floor(cout / n * 1e5) / 100)
			cout, n = 0, 0
		end
	end)

	-- ===== passerelle d'essai (Studio uniquement) =====
	if RunService:IsStudio() then
		local b = SS:FindFirstChild("TestAscenseurs") or Instance.new("BindableFunction")
		b.Name = "TestAscenseurs"
		b.Parent = SS
		b.OnInvoke = function(action, a1, a2, a3)
			if action == "bilan" then
				local bl = O:bilan()
				bl.stats = O.stats
				return bl
			elseif action == "refuser" then -- a1 = userId, a2 = etage, a3 = vrai/faux
				refusEssai[a1] = refusEssai[a1] or {}
				refusEssai[a1][a2] = a3 or nil
				return true
			elseif action == "choisir" then
				local p = joueurDe(a1)
				return p and { choix(p, a2) }
			elseif action == "annuler" then
				return { O:annuler(a1, os.clock()) }
			elseif action == "appel" then
				return O:appel(a1, a2, os.clock())
			elseif action == "cabine" then
				local c = O.cabines[a1]
				return c and { etat = c.etat, nOcc = c.nOcc, departA = c.departA, reouv = c.reouv, arrivants = c.arrivants, seuil = c.seuil }
			elseif action == "joueur" then
				local j = O.joueurs[a1]
				return j and { cabine = j.cabine, choix = j.choix, trajet = j.trajet, antiBlocage = j.antiBlocage, entree = j.entree } or {}
			elseif action == "decaler" then -- vieillit l'entree en cabine (essai de l'inactivite)
				local j = O.joueurs[a1]
				if j and j.entree then j.entree -= a2 end
				return true
			elseif action == "fantome" then -- a1 = cle, a2 = id negatif, a3 = etage (nil : retire le passager simule)
				fantomes[a1] = fantomes[a1] or {}
				local l = fantomes[a1]
				local k = table.find(l, a2)
				if a3 == nil then
					if k then table.remove(l, k) end
					O:retirerJoueur(a2, os.clock())
					return true
				end
				if not k then table.insert(l, a2) end
				task.wait(0.25) -- le passager est observe dans la cabine avant de choisir
				return { O:choisir(a2, a3, os.clock()) }
			elseif action == "previsions" then
				return O:previsions()
			elseif action == "fantomesVider" then
				for cle, l in pairs(fantomes) do
					for _, id in ipairs(l) do O:retirerJoueur(id, os.clock()) end
					fantomes[cle] = nil
				end
				return true
			end
		end
	end

	SSS:SetAttribute("AscenseursSysteme", "cabines")
	actif = true
end

local function arreter(raison)
	for _, c in ipairs(connexions) do c:Disconnect() end
	connexions = {}
	actif = false
	SSS:SetAttribute("AscenseursSysteme", raison)
end

local ok, err = pcall(demarrer)
if not ok then
	warn("[AscenseursCabines] echec au demarrage : " .. tostring(err) .. " -> retour a l'ancien systeme")
	arreter("teleport-secours")
	if ancien then ancien.Enabled = true end
	return
end

-- si l'ancien systeme est reactive pendant la partie, celui-ci s'arrete (jamais deux systemes)
if ancien then
	ancien:GetPropertyChangedSignal("Enabled"):Connect(function()
		if ancien.Enabled and actif then
			warn("[AscenseursCabines] AscenseursTeleport reactive : arret du systeme des cabines.")
			arreter("teleport")
		end
	end)
end
