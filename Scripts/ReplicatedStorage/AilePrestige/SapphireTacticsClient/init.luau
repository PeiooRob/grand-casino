-- SapphireTacticsClient : client de Sapphire Tactics (Salon Saphir, Aile Prestige). Champ de bataille 3D construit
-- LOCALEMENT au-dessus du Salon Saphir, interface, commandes (souris, tactile, manette, clavier), file d'animations,
-- tutoriel interactif local (aucune recompense). Le serveur reste SEUL juge : le client n'envoie que des intentions et
-- utilise les memes regles (SapphireTacticsRegles) uniquement pour previsualiser deplacements, cibles et degats.
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local CAS = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local GuiService = game:GetService("GuiService")
local AP = script.Parent
local K = require(AP:WaitForChild("InterfaceLuxe"))
local C = require(AP:WaitForChild("SapphireTacticsConfig"))
local R = require(AP:WaitForChild("SapphireTacticsRegles"))
local Wm = require(script:WaitForChild("Monde"))
local Fg = require(script:WaitForChild("Figurines"))

local ST = {}
ST.__index = ST
ST.MODE3D = true
ST.TUTORIEL_PROPRE = true
local SONS = {
	souffle = "rbxassetid://9120718279", selection = "rbxasset://sounds/clickfast.wav", pas = "rbxasset://sounds/clickfast.wav",
	epee = "rbxasset://sounds/swordslash.wav", lance = "rbxasset://sounds/swordlunge.wav", magie = "rbxassetid://9116223893",
	bouclier = "rbxassetid://9114618924", saut = "rbxasset://sounds/swoosh.wav", choc = "rbxasset://sounds/collide.wav",
	mort = "rbxasset://sounds/swoosh.wav", victoire = "rbxassetid://9114302017", fanfare = "rbxassetid://9114619050",
	erreur = "rbxassetid://9119592127", tour = "rbxasset://sounds/electronicpingshort.wav", energie = "rbxassetid://9116223893",
}
ST.SONS = SONS
local ORIGINE = Vector3.new(-213, 760, 206)
local V = Vector3.new
local D = { K = K, C = C, R = R, Wm = Wm, Fg = Fg, SONS = SONS }
require(script:WaitForChild("Interface"))(ST, D)
require(script:WaitForChild("Animations"))(ST, D)
local function v2(x, y) return UDim2.fromOffset(x, y) end

-- ===================== creation / ecran =====================
function ST.new(racine, appareil)
	if ST._actif and not ST._actif.detruit then pcall(ST._actif.Detruire, ST._actif) end
	local self = setmetatable({}, ST)
	self.racine = racine
	self.appareil = appareil or "clavier"
	self.connexions = {}
	self.file = {}
	self.figs = {}
	self.vue = 1
	self.mode = "normal"
	self.phaseClient = "attente"
	self.origine = ORIGINE
	self.curseur = { 4, 2 }
	self:preparerEcran()
	self.scene = K.new("Frame", { Name = "SceneTactics", BackgroundTransparency = 1, Size = v2(1920, 1080) }, racine)
	self:construireHud()
	self.connexion = RunService.RenderStepped:Connect(function(dt) self:boucle(dt) end)
	self:brancherEntrees()
	return self
end

-- l'ecran 3D : fond opaque des menus et autres interfaces masques, flou coupe, souris libre, camera scriptee
function ST:preparerEcran()
	local gui = self.racine:FindFirstAncestorOfClass("ScreenGui")
	self.gui = gui
	self.masques, self.guisCoupes, self.effetsCoupes = {}, {}, {}
	for _, ch in ipairs(gui:GetChildren()) do
		if ch ~= self.racine and ch:IsA("GuiObject") and ch.Visible then ch.Visible = false; table.insert(self.masques, ch) end
	end
	local pg = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	for _, g in ipairs(pg:GetChildren()) do
		if g:IsA("ScreenGui") and g ~= gui and g.Name ~= "AilePrestigeAvis" then
			if g.Name == "CasinoHud" then
				-- (09/12/2026) ClientHud reactive le HUD du casino en boucle : on masque son contenu au lieu de couper le ScreenGui
				-- (sinon il clignote au-dessus du plateau 3D)
				local r = g:FindFirstChild("Racine")
				if r and r.Visible then r.Visible = false; table.insert(self.masques, r) end
			elseif g.Enabled then g.Enabled = false; table.insert(self.guisCoupes, g) end
		end
	end
	for _, e in ipairs(Lighting:GetChildren()) do
		if e:IsA("DepthOfFieldEffect") and e.Enabled then e.Enabled = false; table.insert(self.effetsCoupes, e) end
	end
	self.modal = K.new("TextButton", { Name = "SourisLibre", Text = "", BackgroundTransparency = 1, Size = v2(0, 0), Modal = true }, self.racine)
	local cam = workspace.CurrentCamera
	self.camAvant = { type = cam.CameraType, cf = cam.CFrame, fov = cam.FieldOfView }
	ST._actif = self
	cam.CameraType = Enum.CameraType.Scriptable
end

function ST:cacherQuitter()
	-- le bouton QUITTER du client commun est remplace par PAUSE (abandon avec confirmation)
	for _, o in ipairs(self.scene:GetChildren()) do
		if o:IsA("TextButton") and o:FindFirstChild("Libelle") and o.Libelle.Text == "QUITTER" then o.Visible = false end
	end
end

function ST:construireMonde(sc)
	if self.monde then Wm.Detruire(self.monde) end
	self.monde = Wm.Construire(workspace, ORIGINE, sc, C)
	-- cadre de survol et anneau de selection
	local function barre(n) local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.CastShadow = false; p.Material = Enum.Material.Neon; p.Color = Color3.fromRGB(255, 226, 150); p.Size = V(1, 0.12, 1); p.Name = n; p.Parent = self.monde.dossier; return p end
	self.cadre = { barre("CadreN"), barre("CadreS"), barre("CadreE"), barre("CadreO") }
	local anneau = barre("Selection")
	anneau.Shape = Enum.PartType.Cylinder; anneau.Size = V(0.1, 4.6, 4.6); anneau.Transparency = 0.25
	self.anneau = anneau
	for id, f in pairs(self.figs) do if f.modele then f.modele:Destroy() end end
	self.figs = {}
	for _, id in ipairs(self.st.ordre) do
		local u = self.st.unites[id]
		local m = Fg.Creer(u.type, u.camp, u.chef)
		m:PivotTo(self:cfCase(u, u.x, u.y))
		m.Parent = self.monde.dossier
		local f = { modele = m, camp = u.camp, angle = self:orientation(u) }
		self.figs[id] = f
		f.etiquette = self:creerEtiquette(id, m)
		self:majEtiquette(id)
		if not u.vivant then m.Parent = nil; f.mort = true end
	end
end

-- ===================== partie (serveur) =====================
function ST:Demarrer(info, envoyer)
	self.envoyer = envoyer
	self.diff = info.diff
	self.scenario = C.PAR_ID[info.scenario]
	self.st = R.DepuisInstantane(info.etat)
	self:construireMonde(self.scenario)
	self:cacherQuitter()
	self.phaseClient = "intro"
	self:journal("Bataille : " .. self.scenario.nom, self.COUL.OR)
	self:majHud()
	self:afficherIntro(info.diff)
end

function ST:commencerPartie()
	if self.phaseClient ~= "intro" then return end
	self.phaseClient = "attente"
	self:cacherIntro()
	if self.envoyer then self.envoyer({ k = "pret" }) end
	K.son(SONS.selection, 0.3, 1)
end

function ST:SurMessage(d)
	if self.detruit or type(d) ~= "table" or d.type ~= "tactics" then return end
	table.insert(self.file, d)
	if not self.traitement then
		self.traitement = true
		task.spawn(function()
			while #self.file > 0 and not self.detruit do
				local x = table.remove(self.file, 1)
				local ok, err = pcall(self.traiterMessage, self, x)
				if not ok then warn("[SapphireTactics] client : " .. tostring(err)) end
			end
			self.traitement = false
			self.occupe = false
			if not self.detruit then self:majSurbrillances(); self:majHud() end
		end)
	end
end

local NOMS_ERREURS = { pas_ton_tour = "Ce n'est pas ton tour.", deja_bouge = "Cette unité s'est déjà déplacée ce tour-ci.", deja_agi = "Cette unité a déjà agi ce tour-ci.",
	hors_portee = "Hors de portée.", cible = "Cible impossible.", recharge = "Capacité en recharge.", unite = "Unité invalide.", camp = "Ce n'est pas ton unité." }

function ST:traiterMessage(d)
	local t = d.t
	if t == "debut" then
		self:appliquerEtat(d.etat)
		self.phaseClient = "joueur"
		self.tTourDebut = os.clock()
		self:banniereTour("À TOI DE JOUER", self.COUL.VERT)
		self:journal("La bataille commence : tu joues en premier.", self.COUL.CLAIR)
		self:selectionAuto()
	elseif t == "action" then
		self.occupe = true
		if d.camp == "J" then self.attenteServeur = nil end
		self:jouerEffets(d.effets or {}, d.camp)
		self:appliquerEtat(d.etat)
		if d.camp == "J" then self:apresActionJoueur() end
	elseif t == "tour" then
		self.occupe = true
		self:jouerEffets(d.effets or {}, nil)
		self:appliquerEtat(d.etat)
		if d.etat.camp == "J" and not d.etat.fini then
			self.phaseClient = "joueur"
			self.tTourDebut = os.clock()
			self:selectionAuto()
		elseif not d.etat.fini then
			self.phaseClient = "ia"
			self.sel = nil; self.attente = nil; self:prevision(nil)
		end
	elseif t == "refus" then
		self.attenteServeur = nil
		K.son(SONS.erreur, 0.3, 1.2)
		self:toast(NOMS_ERREURS[d.code] or "Action impossible.", self.COUL.ROUGE)
		if d.etat then self:appliquerEtat(d.etat) end
	elseif t == "info" then
		self:toast(d.texte or "", self.COUL.CLAIR, 2.6)
		self:journal(d.texte or "", self.COUL.GRIS)
	elseif t == "fin" then
		self:appliquerEtat(d.etat)
		self.phaseClient = "fin"
		self.sel = nil; self.attente = nil; self:prevision(nil)
		self:fermerFenetre()
		self:majSurbrillances(); self:majHud()
		self:ecranFin(d.gagnant, d.raison)
		self:animFin(d.gagnant)
	elseif t == "resync" then
		self:appliquerEtat(d.etat)
	end
end

local function nomUnite(st, id)
	local u = st and st.unites[id]
	if not u then return "?" end
	return (u.camp == "J" and "ton " or "le ") .. C.UNITES[u.type].nom .. (u.camp == "J" and "" or " ennemi")
end

function ST:jouerEffets(effets, camp)
	local st = self.st
	for _, e in ipairs(effets) do
		if self.detruit then return end
		local t = e.t
		if t == "deplacement" then
			self:animDeplacement(e.id, e.chemin)
			local u = st.unites[e.id]; if u then local f = e.chemin[#e.chemin]; u.x, u.y = f[1], f[2] end
		elseif t == "attaque" then
			self:animAttaque(e.id, e.cible)
		elseif t == "degats" then
			local c = st.unites[e.id]
			if c then c.pv = e.pv; c.bouclier = math.max(0, (c.bouclier or 0) - (e.absorbe or 0)); if e.mort then c.vivant = false end end
			self:majEtiquette(e.id)
			self:animDegats(e.id, e.degats, e.absorbe, e.mort)
			self:journal(("%s : −%d%s%s"):format(nomUnite(st, e.id):gsub("^%l", string.upper), e.degats, (e.absorbe or 0) > 0 and (" (bouclier " .. e.absorbe .. ")") or "", e.mort and "  ✖ hors de combat" or ""),
				(c and c.camp == "J") and self.COUL.ROUGE or self.COUL.OR_CLAIR)
		elseif t == "capacite" then
			local u = st.unites[e.id]
			if u then self:journal((nomUnite(st, e.id):gsub("^%l", string.upper)) .. " utilise " .. C.UNITES[u.type].capacite.nom, self.COUL.OR) end
			self:animCapacite(e, effets)
		elseif t == "bouclier" then
			local u = st.unites[e.id]; if u then u.bouclier = e.valeur end
			self:animBouclier(e.id, e.valeur); self:majEtiquette(e.id)
		elseif t == "bouclierFin" then
			local u = st.unites[e.id]; if u then u.bouclier = 0 end
			self:animBouclier(e.id, 0); self:majEtiquette(e.id)
		elseif t == "recul" then
			local u = st.unites[e.id]; if u then u.x, u.y = e.vers[1], e.vers[2] end
			self:animRecul(e.id, e.de, e.vers)
		elseif t == "choc" then
			self:animChoc(e.id)
		elseif t == "saut" then
			local u = st.unites[e.id]; if u then u.x, u.y = e.vers[1], e.vers[2] end
			self:animSaut(e.id, e.de, e.vers)
		elseif t == "debutTour" then
			if e.camp == "J" then self:banniereTour("TOUR " .. e.tour .. "  ·  À TOI", self.COUL.VERT) else self:banniereTour("TOUR ENNEMI", self.COUL.ROUGE) end
			self:journal(e.camp == "J" and ("— Tour " .. e.tour .. " —") or "— Tour de l'ennemi —", self.COUL.GRIS)
			task.wait(0.6)
		elseif t == "energie" then
			self:animEnergie(e.id, e.soin)
		elseif t == "points" then
			self:toast((e.camp == "J" and "Tes zones : +" or "Zones ennemies : +") .. e.gain .. " point(s)", e.camp == "J" and self.COUL.VERT or self.COUL.ROUGE)
			self:journal((e.camp == "J" and "Zones : +" or "Zones ennemies : +") .. e.gain .. " (total " .. e.total .. ")", e.camp == "J" and self.COUL.VERT or self.COUL.ROUGE)
			task.wait(0.4)
		elseif t == "sceau" then
			local i = (st.objectifPoints or 3) - e.restant
			local s = self.monde.sceaux[i]
			if s then self:etincelles(s.Position, Color3.fromRGB(255, 214, 110), 40, 10); s.Transparency = 0.85 end
			K.son(SONS.choc, 0.5, 0.6)
			self:toast("Un sceau de l'autel s'est brisé ! (" .. math.max(0, e.restant) .. " restant(s))", self.COUL.ROUGE, 2.6)
			task.wait(0.5)
		elseif t == "captureEnCours" then
			self:toast(e.camp == "J" and "Ton unité tient le cristal ennemi : garde-la en vie jusqu'à ton prochain tour !" or "L'ennemi est sur ton cristal : chasse-le !", e.camp == "J" and self.COUL.VERT or self.COUL.ROUGE, 3)
		end
	end
end

function ST:appliquerEtat(snap)
	if not snap then return end
	if not self.tuto then self.st = R.DepuisInstantane(snap) end
	local st = self.st
	for id, f in pairs(self.figs) do
		local u = st.unites[id]
		if u then
			if u.vivant then
				if f.mort then f.mort = false; f.modele.Parent = self.monde.dossier end
				f.modele:PivotTo(self:cfCase(u, u.x, u.y))
				if (u.bouclier or 0) > 0 and not f.bulle then self:animBouclier(id, u.bouclier) elseif (u.bouclier or 0) == 0 and f.bulle then self:animBouclier(id, 0) end
				if f.bulle then f.bulle.Position = f.modele:GetPivot().Position + V(0, 2.2, 0) end
			elseif not f.mort then
				f.mort = true; f.modele.Parent = nil
				if f.bulle then f.bulle:Destroy(); f.bulle = nil end
			end
			self:majEtiquette(id)
		end
	end
	-- zones : drapeau aux couleurs de l'occupant
	if st.zones and self.monde.zones then
		for i, z in ipairs(st.zones) do
			local o = R.UniteEn(st, z.x, z.y)
			local mz = self.monde.zones[i]
			if mz then
				local c = o and (o.camp == "J" and Color3.fromRGB(60, 130, 255) or Color3.fromRGB(200, 40, 80)) or Color3.fromRGB(240, 236, 220)
				mz.drapeau.Color = c
				mz.disque.Color = o and c or Color3.fromRGB(255, 236, 170)
			end
		end
	end
	-- sceaux de l'autel
	if st.objectif == "defense" then
		for i, s in ipairs(self.monde.sceaux) do s.Transparency = (i <= st.points.I) and 0.88 or 0 end
	end
	self:majHud()
	self:majSurbrillances()
end

-- ===================== selection et actions du joueur =====================
function ST:monTour() return (self.phaseClient == "joueur" or (self.phaseClient == "tuto" and not self.tutoFini)) and not self.occupe and not self.attenteServeur end

function ST:selectionner(id)
	if not self:monTour() then return end
	local u = self.st.unites[id]
	if not u or not u.vivant or u.camp ~= "J" then return end
	if self.sel == id then self.sel = nil else self.sel = id end
	self.mode = "normal"; self.attente = nil; self.info = nil
	self:prevision(nil)
	K.son(SONS.selection, 0.3, 1.3)
	self:majSurbrillances(); self:majHud()
	if self.tuto then self:verifierTuto() end
end

-- apres une action : on garde l'unite si elle peut encore faire quelque chose, sinon on passe a la suivante
function ST:selectionAuto()
	local st = self.st
	local u = self.sel and st.unites[self.sel]
	if u and u.vivant and (not u.bouge or not u.agi) then return end
	self.sel = nil
	for _, id in ipairs(st.ordre) do
		local x = st.unites[id]
		if x.vivant and x.camp == "J" and (not x.bouge or not x.agi) then
			if (not x.agi and (#R.Cibles(st, id) > 0 or ((x.rech or 0) == 0 and #R.CiblesCapacite(st, id) > 0))) or not x.bouge then self.sel = id; break end
		end
	end
	self.mode = "normal"
end
function ST:apresActionJoueur()
	self.attente = nil
	self:prevision(nil)
	self:selectionAuto()
	if self.tuto then self:verifierTuto() end
end

function ST:changerMode(m)
	if not self:monTour() or not self.sel then return end
	local u = self.st.unites[self.sel]
	if m == "capacite" then
		if u.agi then self:toast("Cette unité a déjà agi ce tour-ci.", self.COUL.ROUGE); return end
		if (u.rech or 0) > 0 then self:toast("Capacité en recharge : encore " .. u.rech .. " tour(s).", self.COUL.ROUGE); return end
		if #R.CiblesCapacite(self.st, self.sel) == 0 then self:toast("Aucune cible pour la capacité ici.", self.COUL.ROUGE); return end
		self.mode = (self.mode == "capacite") and "normal" or "capacite"
	else
		self.mode = "normal"
	end
	self.attente = nil; self:prevision(nil)
	K.son(SONS.selection, 0.25, 1)
	self:majSurbrillances(); self:majHud()
end

function ST:annuler()
	if self.attente then self.attente = nil; self:prevision(nil)
	elseif self.mode == "capacite" then self.mode = "normal"
	else self.sel = nil end
	self:majSurbrillances(); self:majHud()
end

local function texteDegats(st, u, c, base, ax, ay)
	local d, ab, brut, det = R.Degats(st, u, c, base, ax, ay)
	local reste = math.max(0, c.pv - d)
	return ("%d dégâts%s  →  %s"):format(d, #det > 0 and (" (" .. table.concat(det, ", ") .. ")") or "", reste == 0 and "HORS DE COMBAT" or ("reste " .. reste .. " PV")), d
end

function ST:previsionAttente()
	local a = self.attente
	if not a then self:prevision(nil) return end
	local st = self.st
	local u = st.unites[a.u]
	local suffixe = (self.appareil == "tactile") and "   ·   touche à nouveau pour confirmer" or "   ·   clique à nouveau ou CONFIRMER"
	if a.k == "attaquer" then
		local c = R.UniteEn(st, a.x, a.y)
		local t = texteDegats(st, u, c, C.UNITES[u.type].atq)
		self:prevision("⚔  " .. C.UNITES[u.type].nom .. " → " .. C.UNITES[c.type].nom .. " ennemi : " .. t .. suffixe)
	else
		local cap = C.UNITES[u.type].capacite
		local l = {}
		for _, c in ipairs(R.CiblesCapacite(st, u.id)) do
			if c.x == a.x and c.y == a.y then
				for _, e in ipairs(c.effets) do
					local x = st.unites[e.id]
					if e.bouclier then l[#l + 1] = C.UNITES[x.type].nom .. " +" .. e.bouclier .. " bouclier"
					else l[#l + 1] = C.UNITES[x.type].nom .. " −" .. e.degats .. (e.mortel and " (HORS DE COMBAT)" or "") end
				end
				if c.recul then l[#l + 1] = "recul d'une case" end
				if c.choc then l[#l + 1] = "choc contre l'obstacle" end
				if c.saut then l[#l + 1] = "saut vers cette case" end
			end
		end
		self:prevision("✦  " .. cap.nom .. " : " .. (#l > 0 and table.concat(l, ", ") or "aucun effet") .. suffixe)
	end
	self:majHud()
end

function ST:confirmerAttente()
	if not self.attente or not self:monTour() then return end
	local a = self.attente
	self.attente = nil
	self:prevision(nil)
	self:envoyerAction(a)
end

function ST:actionCase(x, y)
	if not self:monTour() or not self.st then return end
	local st = self.st
	local u = R.UniteEn(st, x, y)
	local sel = self.sel and st.unites[self.sel]
	if sel and not sel.vivant then sel = nil; self.sel = nil end
	-- capacite
	if self.mode == "capacite" and sel then
		for _, c in ipairs(R.CiblesCapacite(st, sel.id)) do
			if c.x == x and c.y == y then
				local a = { k = "capacite", u = sel.id, x = x, y = y }
				if self.attente and self.attente.k == a.k and self.attente.x == x and self.attente.y == y then self:confirmerAttente()
				else self.attente = a; K.son(SONS.selection, 0.25, 1.6); self:previsionAttente(); self:majSurbrillances() end
				return
			end
		end
		self.mode = "normal"; self.attente = nil; self:prevision(nil)
	end
	-- ennemi : attaque (avec confirmation) ou simple consultation
	if u and u.camp ~= "J" then
		if sel and not sel.agi and R.Portee(st, sel, sel.x, sel.y, u.x, u.y) then
			local a = { k = "attaquer", u = sel.id, x = x, y = y }
			if self.attente and self.attente.k == a.k and self.attente.x == x and self.attente.y == y then self:confirmerAttente()
			else self.attente = a; K.son(SONS.selection, 0.25, 1.6); self:previsionAttente(); self:majSurbrillances() end
		else
			self.info = u.id; self.attente = nil; self:prevision(nil)
			if sel and not sel.agi then self:toast("Hors de portée de ton " .. C.UNITES[sel.type].nom .. ".", self.COUL.GRIS, 1.6) end
			self:majHud(); self:majSurbrillances()
		end
		return
	end
	-- unite alliee : selection
	if u and u.camp == "J" then self:selectionner(u.id) return end
	-- case libre : deplacement de l'unite selectionnee
	if sel and not sel.bouge then
		local dist = R.Deplacements(st, sel.id)
		if dist[R.Cle(x, y)] and not (x == sel.x and y == sel.y) then
			self.attente = nil; self:prevision(nil)
			self:envoyerAction({ k = "deplacer", u = sel.id, x = x, y = y })
			return
		end
	end
	self.attente = nil; self:prevision(nil)
	if sel then self.sel = nil; self:majSurbrillances(); self:majHud() end
end

function ST:envoyerAction(a)
	if self.tuto then
		local ok, eff = R.Appliquer(self.st, a)
		if ok then self:SurMessage({ type = "tactics", t = "action", camp = "J", effets = eff, etat = R.Instantane(self.st) })
		else K.son(SONS.erreur, 0.3, 1.2); self:toast(NOMS_ERREURS[eff] or "Action impossible.", self.COUL.ROUGE) end
		return
	end
	self.n = (self.n or 0) + 1
	self.attenteServeur = os.clock()
	if self.envoyer then self.envoyer({ k = a.k, u = a.u, x = a.x, y = a.y, n = self.n }) end
end

function ST:demanderFinTour()
	if not self:monTour() then return end
	local function fin()
		if not self:monTour() then return end
		self.sel = nil; self.attente = nil; self.mode = "normal"; self:prevision(nil)
		if self.tuto then self:finTourTuto() return end
		self.phaseClient = "attente"
		if self.envoyer then self.envoyer({ k = "fin" }) end
		self:majSurbrillances(); self:majHud()
	end
	if R.PeutAgir(self.st, "J") then
		self:confirmer("Des unités peuvent encore se déplacer ou agir.\nTerminer le tour quand même ?", fin)
	else
		fin()
	end
end

-- ===================== surbrillances =====================
local BLEU = Color3.fromRGB(80, 160, 255)
local ROUGE_V = Color3.fromRGB(255, 60, 90)
local OR_V = Color3.fromRGB(255, 210, 110)
local VIOLET = Color3.fromRGB(190, 120, 255)
function ST:majSurbrillances()
	local M = self.monde
	if not M or not self.st then return end
	Wm.EffacerVoiles(M)
	local st = self.st
	local u = self.sel and st.unites[self.sel]
	if self.tutoCible then Wm.Voile(M, self.tutoCible[1], self.tutoCible[2], OR_V, 0.25 + 0.2 * math.sin(os.clock() * 4)) end
	if u and u.vivant then
		self.anneau.Transparency = 0.2
		self.anneau.CFrame = CFrame.new(self:posCase(u.x, u.y) + V(0, 0.16, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	else
		self.anneau.Transparency = 1
	end
	if not u or not u.vivant or not self:monTour() then return end
	if self.mode == "normal" then
		if not u.bouge then
			for k in pairs((R.Deplacements(st, u.id))) do
				local x, y = k % 16, k // 16
				if not (x == u.x and y == u.y) then Wm.Voile(M, x, y, BLEU, 0.5) end
			end
		end
		if not u.agi then for _, c in ipairs(R.Cibles(st, u.id)) do Wm.Voile(M, c.x, c.y, ROUGE_V, 0.3) end end
	else
		for _, c in ipairs(R.CiblesCapacite(st, u.id)) do Wm.Voile(M, c.x, c.y, VIOLET, 0.45) end
	end
	if self.attente then
		Wm.Voile(M, self.attente.x, self.attente.y, OR_V, 0.1)
		if self.attente.k == "capacite" and u.type == "mage" then
			for _, o in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
				local x, y = self.attente.x + o[1], self.attente.y + o[2]
				if x >= 1 and x <= 7 and y >= 1 and y <= 7 then Wm.Voile(M, x, y, OR_V, 0.4) end
			end
		end
	end
	Wm.Voile(M, u.x, u.y, OR_V, 0.35)
end

-- ===================== survol, curseur, camera =====================
function ST:caseEcran(pos)
	local cam = workspace.CurrentCamera
	local ray = cam:ScreenPointToRay(pos.X, pos.Y)
	local planY = ORIGINE.Y + 0.3
	if math.abs(ray.Direction.Y) < 1e-4 then return nil end
	local t = (planY - ray.Origin.Y) / ray.Direction.Y
	if t < 0 then return nil end
	local pt = ray.Origin + ray.Direction * t
	local S = Wm.S
	local gx = math.floor((pt.X - ORIGINE.X) / S + 4.5)
	local gy = math.floor(4.5 - (pt.Z - ORIGINE.Z) / S)
	if gx < 1 or gy < 1 or gx > 7 or gy > 7 then return nil end
	return gx, gy
end

function ST:majSurvol(x, y)
	self.survol = x and { x, y } or nil
	local h = self.hud
	if not self.cadre then return end
	if not x then
		for _, b in ipairs(self.cadre) do b.Transparency = 1 end
		h.infoCase.Text = ""
		return
	end
	local p = self:posCase(x, y) + V(0, 0.12, 0)
	local S = Wm.S
	local e = S / 2 - 0.1
	self.cadre[1].Size = V(S, 0.12, 0.18); self.cadre[1].Position = p + V(0, 0, -e)
	self.cadre[2].Size = V(S, 0.12, 0.18); self.cadre[2].Position = p + V(0, 0, e)
	self.cadre[3].Size = V(0.18, 0.12, S); self.cadre[3].Position = p + V(e, 0, 0)
	self.cadre[4].Size = V(0.18, 0.12, S); self.cadre[4].Position = p + V(-e, 0, 0)
	for _, b in ipairs(self.cadre) do b.Transparency = 0.1 end
	local st = self.st
	local code = R.Code(st, x, y)
	local T = C.TERRAINS[code] or C.TERRAINS["."]
	local l = { T.nom .. " : " .. T.texte }
	if st.cristaux then
		if st.cristaux.I.x == x and st.cristaux.I.y == y then l[#l + 1] = "CRISTAL ENNEMI (à capturer)" end
		if st.cristaux.J.x == x and st.cristaux.J.y == y then l[#l + 1] = "TON CRISTAL (à protéger)" end
	end
	for _, z in ipairs(st.zones or {}) do if z.x == x and z.y == y then l[#l + 1] = "ZONE STRATÉGIQUE" end end
	for _, z in ipairs(st.defense or {}) do if z.x == x and z.y == y then l[#l + 1] = "AUTEL" end end
	local u = R.UniteEn(st, x, y)
	if u then
		l[#l + 1] = C.UNITES[u.type].nom .. (u.camp == "J" and "" or " ennemi") .. " " .. u.pv .. "/" .. u.pvMax .. " PV"
		local sel = self.sel and st.unites[self.sel]
		if sel and u.camp ~= "J" and not sel.agi and R.Portee(st, sel, sel.x, sel.y, x, y) and not self.attente then
			l[#l + 1] = "Prévision : " .. (texteDegats(st, sel, u, C.UNITES[sel.type].atq))
		end
		if u.camp ~= "J" and not self.sel then self.info = u.id; self:majCarte() end
	end
	h.infoCase.Text = table.concat(l, "   ·   ")
end

function ST:majCamera(dt)
	if self.detruit then return end
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	local vp = cam.ViewportSize
	if vp.X < 10 then return end
	local fov = 40
	local echelle = math.min(vp.X / 1920, vp.Y / 1080)
	local largeur, profondeur = 7 * Wm.S + 8, 7 * Wm.S + 6
	local tanV = math.tan(math.rad(fov / 2))
	local distV = (profondeur / 2) / (tanV * (700 * echelle) / vp.Y)
	local distH = (largeur / 2) / (tanV * vp.X / vp.Y * (1080 * echelle) / vp.X)
	local dist = math.max(distV, distH) * 0.98
	local incl = math.rad(self.vue == 2 and 6 or 38)
	local cible = ORIGINE + V(0, 0, self.vue == 2 and 3.2 or 4.2)
	local t = os.clock()
	local balance = V(math.sin(t * 0.3) * 0.2, 0, math.cos(t * 0.23) * 0.15)
	local pos = cible + V(0, math.cos(incl) * dist, math.sin(incl) * dist) + balance
	if self.secousse and os.clock() < self.secousse then pos += V((math.random() - 0.5) * 0.5, (math.random() - 0.5) * 0.4, 0) end
	local voulu = CFrame.lookAt(pos, cible)
	self.camCF = self.camCF and self.camCF:Lerp(voulu, math.clamp((dt or 0.016) * 6, 0, 1)) or voulu
	cam.CFrame = self.camCF
	cam.FieldOfView = fov
end

function ST:boucle(dt)
	if self.detruit then return end
	self:majCamera(dt)
	if self.monde then Wm.Animer(self.monde, os.clock()) end
	if self.tutoCible and self.monde then Wm.Voile(self.monde, self.tutoCible[1], self.tutoCible[2], OR_V, 0.2 + 0.25 * (1 + math.sin(os.clock() * 5)) / 2) end
	-- chrono du tour
	local h = self.hud
	if self.phaseClient == "joueur" and self.tTourDebut and not self.tuto then
		local r = math.max(0, C.TOUR_JOUEUR_MAX - (os.clock() - self.tTourDebut))
		h.chrono.Text = ("⏱ %d:%02d"):format(r // 60, math.floor(r % 60))
		h.chrono.TextColor3 = r < 20 and self.COUL.ROUGE or self.COUL.GRIS
	else
		h.chrono.Text = ""
	end
	if self.attenteServeur and os.clock() - self.attenteServeur > 4 then self.attenteServeur = nil end
	-- les autres interfaces du casino restent masquees pendant la partie (certaines se reactivent seules)
	self.tGuis = (self.tGuis or 0) + (dt or 0)
	if self.tGuis > 0.25 then
		self.tGuis = 0
		local pg = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
		for _, g in ipairs(pg and pg:GetChildren() or {}) do
			if g:IsA("ScreenGui") and g.Name == "CasinoHud" then
				local r = g:FindFirstChild("Racine")
				if r and r.Visible then r.Visible = false; if not table.find(self.masques, r) then table.insert(self.masques, r) end end
			elseif g:IsA("ScreenGui") and g.Enabled and g ~= self.gui and g.Name ~= "AilePrestigeAvis" and g.Name ~= "Freecam" then
				g.Enabled = false
				if not table.find(self.guisCoupes, g) then table.insert(self.guisCoupes, g) end
			end
		end
	end
	if self.anneau and self.anneau.Transparency < 1 then
		self.anneau.CFrame = self.anneau.CFrame * CFrame.Angles((dt or 0) * 1.2, 0, 0)
	end
end

-- ===================== entrees : souris, tactile, clavier, manette =====================
function ST:brancherEntrees()
	local KC = Enum.KeyCode
	local dirs = {
		[KC.Up] = { 0, 1 }, [KC.W] = { 0, 1 }, [KC.Z] = { 0, 1 }, [KC.DPadUp] = { 0, 1 },
		[KC.Down] = { 0, -1 }, [KC.S] = { 0, -1 }, [KC.DPadDown] = { 0, -1 },
		[KC.Left] = { -1, 0 }, [KC.A] = { -1, 0 }, [KC.Q] = { -1, 0 }, [KC.DPadLeft] = { -1, 0 },
		[KC.Right] = { 1, 0 }, [KC.D] = { 1, 0 }, [KC.DPadRight] = { 1, 0 },
	}
	local unites = { [KC.One] = 1, [KC.Two] = 2, [KC.Three] = 3, [KC.Four] = 4 }
	local touches = {}
	for k in pairs(dirs) do touches[#touches + 1] = k end
	for k in pairs(unites) do touches[#touches + 1] = k end
	for _, k in ipairs({ KC.Space, KC.Return, KC.KeypadEnter, KC.E, KC.ButtonA, KC.ButtonB, KC.ButtonX, KC.ButtonY, KC.C, KC.Escape, KC.Backspace,
		KC.ButtonL1, KC.ButtonR1, KC.ButtonStart, KC.Tab }) do touches[#touches + 1] = k end
	local function unitesJ()
		local l = {}
		for _, t in ipairs(C.ORDRE_UNITES) do local u = self.st and self.st.unites["J" .. t]; if u and u.vivant then l[#l + 1] = u.id end end
		return l
	end
	CAS:BindActionAtPriority("APTactics", function(_, st, io)
		if st ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Sink end
		if self.fenetre then
			if io.KeyCode == KC.Escape or io.KeyCode == KC.ButtonB or io.KeyCode == KC.Backspace then self:fermerFenetre() return Enum.ContextActionResult.Sink end
			return Enum.ContextActionResult.Pass
		end
		local k = io.KeyCode
		if self.phaseClient == "intro" and (k == KC.Return or k == KC.Space or k == KC.ButtonA) then self:commencerPartie() return Enum.ContextActionResult.Sink end
		if dirs[k] then
			self.curseur = { math.clamp(self.curseur[1] + dirs[k][1], 1, 7), math.clamp(self.curseur[2] + dirs[k][2], 1, 7) }
			self:majSurvol(self.curseur[1], self.curseur[2])
			K.son(nil, 0.06, 1.8)
		elseif unites[k] then
			local l = unitesJ()
			local id = l[unites[k]]
			if id then self:selectionner(id) end
		elseif k == KC.E or k == KC.Return or k == KC.KeypadEnter or k == KC.ButtonA then
			self:actionCase(self.curseur[1], self.curseur[2])
		elseif k == KC.C or k == KC.ButtonX then self:changerMode("capacite")
		elseif k == KC.Space or k == KC.ButtonY then self:demanderFinTour()
		elseif k == KC.Escape or k == KC.Backspace or k == KC.ButtonB then self:annuler()
		elseif k == KC.ButtonStart or k == KC.Tab then if not self.tuto then self:ouvrirPause() end
		elseif k == KC.ButtonL1 or k == KC.ButtonR1 then
			local l = unitesJ()
			if #l > 0 then
				local i = table.find(l, self.sel or "") or 0
				i = ((i - 1 + (k == KC.ButtonR1 and 1 or -1)) % #l) + 1
				self:selectionner(l[i])
				local u = self.st.unites[l[i]]
				if u then self.curseur = { u.x, u.y }; self:majSurvol(u.x, u.y) end
			end
		end
		return Enum.ContextActionResult.Sink
	end, false, 3001, table.unpack(touches))
	local dernierStick = 0
	table.insert(self.connexions, UIS.InputChanged:Connect(function(io)
		if io.UserInputType == Enum.UserInputType.MouseMovement then
			local x, y = self:caseEcran(io.Position)
			if x then self.curseur = { x, y } end
			if not self.survol or not x or self.survol[1] ~= x or self.survol[2] ~= y then self:majSurvol(x, y) end
		elseif io.KeyCode == Enum.KeyCode.Thumbstick1 then
			local p = io.Position
			if p.Magnitude > 0.6 and os.clock() - dernierStick > 0.18 then
				dernierStick = os.clock()
				local dx, dy = 0, 0
				if math.abs(p.X) > math.abs(p.Y) then dx = p.X > 0 and 1 or -1 else dy = p.Y > 0 and 1 or -1 end
				self.curseur = { math.clamp(self.curseur[1] + dx, 1, 7), math.clamp(self.curseur[2] + dy, 1, 7) }
				self:majSurvol(self.curseur[1], self.curseur[2])
			end
		end
	end))
	table.insert(self.connexions, UIS.InputBegan:Connect(function(io, gp)
		if gp or self.fenetre then return end
		if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
			local x, y = self:caseEcran(io.Position)
			if x then
				self.curseur = { x, y }
				self:majSurvol(x, y)
				self:actionCase(x, y)
			end
		end
	end))
end

-- ===================== tutoriel interactif (local, sans enjeu) =====================
local ETAPES = {
	{ titre = "SÉLECTION", texte = "Clique sur ton GARDIEN (bouclier, au bord du plateau) pour le sélectionner.", cible = { 5, 1 },
		ok = function(s) return s.sel == "Jgardien" end },
	{ titre = "DÉPLACEMENT", texte = "Les cases bleues montrent où il peut aller. Avance-le sur la case dorée.", cible = { 5, 2 },
		ok = function(s) local u = s.st.unites.Jgardien; return u.x == 5 and u.y == 2 end },
	{ titre = "ATTAQUE", texte = "Sélectionne ton LANCIER (il frappe en ligne jusqu'à 2 cases). Clique le mannequin en rouge : la prévision des dégâts s'affiche. Clique à nouveau (ou CONFIRMER).", cible = { 3, 5 },
		ok = function(s) return s.st.unites.Jlancier.agi end },
	{ titre = "CAPACITÉ", texte = "Sélectionne ton MAGE, appuie sur CAPACITÉ puis vise la case dorée : la croix de saphir touche les deux mannequins. Confirme.", cible = { 4, 5 },
		ok = function(s) return (s.st.unites.Jmage.rech or 0) > 0 end },
	{ titre = "TERRAIN", texte = "Chaque terrain compte. Amène ton ÉCLAIREUR sur la case énergétique (anneau bleu) : au début de ton tour, elle recharge sa capacité et le soigne.", cible = { 5, 4 },
		ok = function(s) local u = s.st.unites.Jeclaireur; return u.x == 5 and u.y == 4 end },
	{ titre = "FIN DU TOUR", texte = "Quand tes unités ont agi, appuie sur FIN DU TOUR. (Ici, les mannequins ne ripostent pas.)", cible = nil,
		ok = function(s) return s.st.tour >= 2 end },
	{ titre = "OBJECTIF", texte = "Objectif du scénario : capturer le cristal rouge. L'Éclaireur le prend dès qu'il s'y arrête : traverse le mannequin et fonce sur la case dorée !", cible = { 5, 7 },
		ok = function(s) return s.st.fini and s.st.gagnant == "J" end },
	{ titre = "VICTOIRE", texte = "Bravo ! Selon le scénario : élimination, cristal, défense d'autel, Commandant ou zones. Gagne en Normal, Avancé, Expert et Hyper pour les 5 étoiles.", cible = nil,
		ok = function() return false end },
}

function ST:verifierTuto()
	if not self.tuto or self.tutoFini then return end
	while self.etape and ETAPES[self.etape] and ETAPES[self.etape].ok(self) do
		self.etape += 1
		K.son(SONS.magie, 0.3, 1.2 + self.etape * 0.05)
	end
	self:majTuto()
end
function ST:majTuto()
	local e = ETAPES[self.etape]
	if not e then return end
	self.tutoCible = e.cible
	self.tutoTitre.Text = ("ÉTAPE %d / %d  ·  %s"):format(self.etape, #ETAPES, e.titre)
	self.tutoTexte.Text = e.texte
	if self.etape == #ETAPES then
		self.tutoFini = true
		self.tutoCible = nil
		self.phaseClient = "fin"
		self:ecranFin("J", "Tutoriel terminé : à toi de jouer !")
		self:animFin("J")
		task.delay(4.5, function() if not self.detruit and self.tutoRappel then local cb = self.tutoRappel; self.tutoRappel = nil; cb(false) end end)
	end
	self:majSurbrillances()
end

function ST:finTourTuto()
	local eff = R.FinDeTour(self.st)          -- joueur -> mannequins
	local eff2 = R.FinDeTour(self.st)         -- les mannequins ne font rien -> joueur
	for _, x in ipairs(eff2) do eff[#eff + 1] = x end
	self:SurMessage({ type = "tactics", t = "tour", effets = eff, etat = R.Instantane(self.st) })
	task.delay(0.1, function()
		while self.traitement and not self.detruit do task.wait(0.1) end
		if not self.detruit then self.phaseClient = "tuto"; self:verifierTuto(); self:majHud() end
	end)
end

function ST:LancerTutoriel(e, rappel)
	self.tuto = true
	self.tutoRappel = rappel
	self.scenario = C.TUTORIEL
	self.diff = 1
	self.st = R.Nouvelle("tutoriel")
	self:construireMonde(C.TUTORIEL)
	self.hud.bPause.Visible = false
	local p = self.panneau(self.scene, v2(560, 210), v2(800, 140))
	self.tutoTitre = K.texte(p, "", 24, { Position = v2(20, 12), Size = v2(760, 30), TextColor3 = self.COUL.OR })
	self.tutoTitre.TextScaled = false; self.tutoTitre.TextSize = 24
	self.tutoTexte = K.texte(p, "", 21, { Position = v2(24, 46), Size = v2(752, 86), TextColor3 = self.COUL.BLANC, TextWrapped = true, FontFace = K.POLICE_FINE })
	self.tutoTexte.TextScaled = false; self.tutoTexte.TextSize = 21
	self.phaseClient = "tuto"
	self.etape = 1
	self:journal("Tutoriel : sans enjeu, aucune récompense.", self.COUL.OR)
	self:majHud()
	self:majTuto()
	K.son(SONS.souffle, 0.3, 1)
	task.spawn(function()
		while not self.detruit and self.tutoRappel do
			if e.passer then
				local cb = self.tutoRappel; self.tutoRappel = nil
				cb(true)
				return
			end
			task.wait(0.2)
		end
	end)
end

-- ===================== fin =====================
function ST:Arreter() self.phaseClient = "fin" end

function ST:Detruire()
	if self.detruit then return end
	self.detruit = true
	CAS:UnbindAction("APTactics")
	if self.connexion then self.connexion:Disconnect() end
	for _, c in ipairs(self.connexions) do c:Disconnect() end
	if self.monde then Wm.Detruire(self.monde) end
	if self.scene then self.scene:Destroy() end
	if self.modal then self.modal:Destroy() end
	for _, o in ipairs(self.masques or {}) do if o.Parent then o.Visible = true end end
	for _, g in ipairs(self.guisCoupes or {}) do if g.Parent then g.Enabled = true end end
	for _, e in ipairs(self.effetsCoupes or {}) do if e.Parent then e.Enabled = true end end
	local cam = workspace.CurrentCamera
	cam.FieldOfView = self.camAvant and self.camAvant.fov or 70
	cam.CameraType = Enum.CameraType.Custom
	GuiService.SelectedObject = nil
	if ST._actif == self then ST._actif = nil end
	-- filet de securite : si un rappel tardif remet la camera en mode scriptable, on la rend au joueur
	for _, delai in ipairs({ 0.3, 1.5 }) do
		task.delay(delai, function()
			if ST._actif == nil and cam.CameraType == Enum.CameraType.Scriptable then cam.CameraType = Enum.CameraType.Custom end
		end)
	end
end

-- passerelle de test (Studio uniquement) : pilote l'interface comme un joueur
if RunService:IsStudio() then
	ST._test = function(cmd, a, b)
		local s = ST._actif
		if cmd == "actif" then return s ~= nil end
		if not s then return nil end
		if cmd == "etat" then return { phase = s.phaseClient, sel = s.sel, mode = s.mode, attente = s.attente, occupe = s.occupe, file = #s.file, etape = s.etape, st = s.st and R.Instantane(s.st), voiles = (function() local n = 0 for _, v in pairs(s.monde and s.monde.voiles or {}) do if v.Transparency < 1 then n += 1 end end return n end)() } end
		if cmd == "case" then s:actionCase(a, b) return true end
		if cmd == "selection" then s:selectionner(a) return true end
		if cmd == "mode" then s:changerMode(a) return true end
		if cmd == "confirmer" then s:confirmerAttente() return true end
		if cmd == "fin" then s:demanderFinTour() return true end
		if cmd == "oui" then if s.fenetre and s.ouiAttente then local f = s.ouiAttente; s.ouiAttente = nil; s:fermerFenetre(); f() end return true end
		if cmd == "fenetre" then return s.fenetre ~= nil end
		if cmd == "textes" then return { objectif = s.hud.objectif.Text, progression = s.hud.progression.Text, tour = s.hud.tour.Text, camp = s.hud.camp.Text, prevision = s.hud.prevision.Visible and s.hud.previsionTxt.Text or nil, info = s.hud.infoCase.Text, carte = s.hud.carteNom.Text, tuto = s.tutoTitre and s.tutoTitre.Text } end
		if cmd == "commencer" then s:commencerPartie() return true end
		if cmd == "vue" then s.vue = a return true end
		if cmd == "pause" then s:ouvrirPause() return true end
		if cmd == "fermer" then s:fermerFenetre() return true end
		if cmd == "camera" then local c = workspace.CurrentCamera return { type = c.CameraType.Name, fov = c.FieldOfView } end
	end
	local bf = Instance.new("BindableFunction")
	bf.Name = "STTest"
	bf.OnInvoke = function(...) return ST._test(...) end
	bf.Parent = game:GetService("ReplicatedStorage")
end

return ST
