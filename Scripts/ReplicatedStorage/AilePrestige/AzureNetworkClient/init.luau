-- AzureNetworkClient : client d'Azure Network (Salon Saphir, Aile Prestige).
-- Etape 7a (14/12/2026) : base du module (contrat du client commun), monde 3D local, camera adaptee a l'ecran,
-- commandes PC / tactile / manette, fermeture propre.
-- Etapes 7c et 7d (14/12/2026, D-56) : interface (module Interface), selection et conduit fantome avec son cout,
-- prediction locale corrigee par le serveur, explication immediate des actions impossibles, diagnostic, transition
-- d'entree (duree decidee par le serveur, "passer" une seule fois), phases Hyper, etats des elements (azur / ambre / rouge,
-- toujours avec un symbole), phares qui s'ouvrent, vague lumineuse et activation des cristaux a la victoire.
-- Le serveur reste SEUL juge : le client n'envoie que des intentions { action, id, j, de, seq } ; tout ce qui est affiche
-- vient de l'etat public du serveur (plus les intentions en attente, retirees des que le serveur a repondu).
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local AP = script.Parent
local K = require(AP:WaitForChild("InterfaceLuxe"))
local L = require(AP:WaitForChild("AzureNetworkLogique"))
local CFG = require(AP:WaitForChild("AzureNetworkConfig"))
local Wm = require(script:WaitForChild("Monde"))
local Fx = require(script:WaitForChild("Flux"))
local UI = require(script:WaitForChild("Interface"))
local Ai = require(script:WaitForChild("Aides"))
-- Etape 7 bis (14/12/2026, maquettes 7 bis validees) : ergonomie et comprehension, sans rien changer aux regles,
-- a la generation, a l'equilibrage, aux recompenses ni a la progression (le serveur n'est pas touche).
--   * Selection (K-30) : les positions des entrees (InputObject.Position) sont dans le repere de l'ecran SOUS la barre
--     Roblox ; elles sont maintenant traitees avec ScreenPointToRay / WorldToScreenPoint (meme repere, barre prise en compte
--     par le moteur, sans decalage fixe) au lieu de ViewportPointToRay. La tour entiere (socle -> cristal -> badge) est
--     selectionnable, avec une petite tolerance ; a egalite, la tour la plus proche de la camera.
--   * Survol (contour azur), selection (contour or, son par type), destinations compatibles (contour azur qui respire).
--   * Badges par role (module Aides), fiches au survol, apercu avec capacite, cout reel et consequences, glissement
--     souris et doigt (confirmation conservee au toucher), etat du reseau cliquable, bilan d'energie, vue energie,
--     legende, assistance progressive (CFG.AIDES) et reglage du joueur (session), phrase guidee (premiere partie Normal).
-- Etape 8 (14/12/2026, maquettes 8 validees, D-64) : tutoriel interactif (module Tutoriel : six etapes, serveur simule
-- LOCAL, sans aucun echange avec le serveur de jeu, donc sans recompense possible), regles completes (touche H) et
-- presentations courtes des mecaniques avancees a leur decouverte (module Regles). Serveur, client commun et profils
-- inchanges : la fin du tutoriel passe par la commande "tuto" existante du client commun (option A).
-- Finalisation de l'etape 8 (15/12/2026, K-32 / B-59) : choix en 3D des conduits poses (AN:conduitVise), pour qu'un
-- conduit d'une seule case se selectionne sans prendre une tour voisine. Regles, serveur et client commun inchanges.
-- Finalisation (suite, 15/12/2026, D-66) : AN.AfficherRegles (bouton RÈGLES du menu commun), fin du tutoriel avec suite
-- "jouer" (vraie partie Normal lancee par le client commun), retrait du signal "profil" toutes les 45 s (mode "tutoriel"
-- du serveur a la place).
local Tu = require(script:WaitForChild("Tutoriel"))
local Re = require(script:WaitForChild("Regles"))

local AN = {}
AN.__index = AN
AN.ETAPE = "8"
AN.introVues = {}          -- (8) mecaniques deja presentees dans cette session de jeu (sans sauvegarde)
AN.reglageAides = "auto"   -- "auto" (par defaut), "toujours", "reduites" : memorise pour la session de jeu, sans effet sur le score
AN.guideFait = false       -- phrase guidee : premiere partie Normal de la session
AN.TOLERANCE = 14          -- pixels autour de la silhouette d'une tour (au toucher : 22)
AN.SEUIL_GLISSER = 16      -- pixels avant qu'un appui devienne un glissement
AN.MODE3D = true
AN.TUTORIEL_PROPRE = true -- tutoriel interactif propre au jeu (etape 8, module Tutoriel)
AN.SONS = {
	souffle = "rbxassetid://9120718279", selection = "rbxasset://sounds/clickfast.wav", erreur = "rbxassetid://9119592127",
	pose = "rbxasset://sounds/electronicpingshort.wav", victoire = "rbxassetid://9114619050",
}
AN.ZOOM_MIN = 0.72        -- zoom limite : on ne s'approche jamais a moins de 72 % de la distance de lecture
AN.MARGE_HAUT = 0.11      -- valeurs par defaut ; l'interface donne les marges reelles (Interface:Disposer)
AN.MARGE_BAS = 0.13
AN.toujoursPasser = false -- "ne plus afficher l'introduction" (memorise pour la session de jeu, sans sauvegarde)
local V = Vector3.new
local T = UI.T
local NOMS_TYPES = { G = "GÉNÉRATEUR", P = "PHARE", R = "RELAIS", U = "NŒUD INSTABLE", X = "ÉCHANGEUR", F = "FAILLE" }

local function heure() return workspace:GetServerTimeNow() end
local function mmss(t)
	t = math.max(0, math.floor(t + 0.5))
	return string.format("%02d:%02d", t // 60, t % 60)
end
local function pluriel(n, mot) return n .. " " .. mot .. ((n > 1) and "s" or "") end

-- (8) premiere ouverture : le client commun lance le tutoriel de lui-meme quand le profil ne l'a pas encore vu.
-- Ce module ecoute (en lecture seule) le meme message "ouvrir" pour proposer alors l'accueil (Commencer / Jouer directement).
do
	local rem = AP:FindFirstChild("Remotes")
	local re = rem and rem:FindFirstChild("Etat")
	if re and RunService:IsClient() then
		re.OnClientEvent:Connect(function(d)
			if type(d) == "table" and d.type == "ouvrir" and d.jeu == CFG.ID then
				AN.ouverture = { t = os.clock(), tuto = type(d.profil) == "table" and d.profil.tuto == true }
			end
		end)
	end
end

-- ================= carte publique (serveur) -> carte de AzureNetworkLogique =================
function AN.CarteDepuisPublique(pub)
	local carte = { n = pub.n, cases = {}, pertes = pub.pertes, budget = pub.budget, code = pub.code }
	for _, c in ipairs(pub.cases or {}) do
		local i, t, v = c[1], c[2], c[3]
		if t == "G" then carte.cases[i] = { t = "G", p = v }
		elseif t == "P" then carte.cases[i] = { t = "P", d = v }
		elseif t == "R" then carte.cases[i] = { t = "R", k = v }
		elseif t == "U" then carte.cases[i] = { t = "U", max = v, k = c[4] or 4 }
		elseif t == "X" or t == "F" then carte.cases[i] = { t = t } end
	end
	return carte
end

-- ================= creation / ecran =================
function AN.new(racine, appareil)
	if AN._actif and not AN._actif.detruit then pcall(AN._actif.Detruire, AN._actif) end
	local self = setmetatable({}, AN)
	self.racine = racine
	self.appareil = appareil or "clavier"
	self.connexions = {}
	self.conduits = {}
	self.attente = {}
	self.zoom, self.zoomVoulu = 1, 1
	self.focus = V(0, 0, 0)
	self.seq = 0
	self.dernierEnvoi = 0
	self.poses = 0
	self.kBadge = 1
	self.derniereAction = os.clock()
	self.badges = {}
	self:preparerEcran()
	self.scene = K.new("Frame", { Name = "SceneAzure", BackgroundTransparency = 1, Size = UDim2.fromOffset(1920, 1080) }, racine)
	self.ui = UI.new(self.scene, self.appareil, function(nom) if not self.detruit then self:surBouton(nom) end end)
	self.marges = self.ui:Disposer(true)
	if self.gui then
		table.insert(self.connexions, self.gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			task.defer(function()
				if self.detruit then return end
				self.marges = self:disposer()
				self.cadre = nil
				self:majInterface()
			end)
		end))
	end
	self.connexion = RunService.RenderStepped:Connect(function(dt) self:boucle(dt) end)
	self:brancherEntrees()
	return self
end

-- (8) disposition de l'interface, puis des calques de l'etape 8 (tutoriel, regles, presentations) qui en dependent
function AN:disposer(force)
	local avant = self.ui.ecran
	local m = self.ui:Disposer(force)
	if self.ui.ecran ~= avant or force then
		if self.tuto then m = self.tuto:Disposer(m, true) end
		Re.Disposer(self)
	elseif self.tuto and self.tuto.marges then
		m = self.tuto.marges
	end
	return m
end

-- meme methode que Sapphire Tactics (B-01, B-11) : autres interfaces masquees, HUD du casino masque par son contenu,
-- flou coupe, souris libre, camera scriptee ; tout est rendu a la fermeture
function AN:preparerEcran()
	local gui = self.racine:FindFirstAncestorOfClass("ScreenGui")
	self.gui = gui
	self.masques, self.guisCoupes, self.effetsCoupes = {}, {}, {}
	for _, ch in ipairs(gui:GetChildren()) do
		if ch ~= self.racine and ch:IsA("GuiObject") and ch.Visible then ch.Visible = false; table.insert(self.masques, ch) end
	end
	self:masquerAutresInterfaces()
	for _, e in ipairs(Lighting:GetChildren()) do
		if e:IsA("DepthOfFieldEffect") and e.Enabled then e.Enabled = false; table.insert(self.effetsCoupes, e) end
	end
	self.modal = K.new("TextButton", { Name = "SourisLibre", Text = "", BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 0), Modal = true }, self.racine)
	local cam = workspace.CurrentCamera
	self.camAvant = { type = cam.CameraType, fov = cam.FieldOfView }
	AN._actif = self
	cam.CameraType = Enum.CameraType.Scriptable
end

function AN:masquerAutresInterfaces()
	local pg = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	for _, g in ipairs(pg and pg:GetChildren() or {}) do
		if g:IsA("ScreenGui") and g ~= self.gui and g.Name ~= "AilePrestigeAvis" and g.Name ~= "Freecam" then
			if g.Name == "CasinoHud" then
				local r = g:FindFirstChild("Racine")
				if r and r.Visible then r.Visible = false; if not table.find(self.masques, r) then table.insert(self.masques, r) end end
			elseif g.Enabled then
				g.Enabled = false
				if not table.find(self.guisCoupes, g) then table.insert(self.guisCoupes, g) end
			end
		end
	end
end

-- un seul bouton QUITTER : celui de l'interface Azure (avec confirmation). Celui du client commun est masque ici,
-- comme Sapphire Tactics (cacherQuitter), sans modifier le client commun.
function AN:cacherQuitter()
	for _, o in ipairs(self.scene:GetChildren()) do
		if o:IsA("TextButton") and o:FindFirstChild("Libelle") and (o.Libelle.Text == "QUITTER" or (self.tuto and o.Libelle.Text == "PASSER")) then o.Visible = false end
	end
end

function AN:majAppareil(a)
	if a == self.appareil then return end
	self.appareil = a
	self.ui.appareil = a -- (8) equivaut a Interface:MajAppareil, puis les calques de l'etape 8 sont refaits
	self.marges = self:disposer(true)
	self.cadre = nil
	self:majInterface()
end

-- ================= partie (serveur) =================
function AN:Demarrer(info, envoyer)
	self.envoyer = envoyer
	self.diff = info.diff
	self.hyper = info.diff == 4
	self.limite = info.limite
	self.intervalleMin = info.intervalleMin or 0.06
	self.code = info.code
	self.quota = info.quota
	self.depart = info.depart or heure()
	local D = CFG.DIFFICULTES[info.diff]
	self.ui:Difficulte((D and D.nom or "") .. (self.hyper and "  ·  3 PHASES" or ""))
	-- (7 bis) legende ouverte d'emblee si l'assistance le prevoit (PC ; sur telephone : pastille « ? ») ; phrase guidee
	self.legendeOuverte = self:aides().legende == "ouverte" and self.ui.mode == "barres"
	if self.diff == 1 and not AN.guideFait then self.guide = true end
	self:recevoirEtat(info.etat)
	self:reconstruire()
	self:cacherQuitter()
	task.delay(0.2, function() if not self.detruit then self:cacherQuitter() end end)
	-- transition d'entree : sa duree vient du serveur (depart officiel) ; le joueur peut la passer une fois
	local reste = self.depart - heure()
	if reste > 0.05 then
		if AN.toujoursPasser then
			self.transition = { t0 = os.clock(), duree = 0.01, rapide = true }
			self:passer()
		else
			local sous = ({ "Normal  ·  rétablissez le réseau", "Avancé  ·  relais et échangeurs", "Expert  ·  le temps compte",
				"Hyper  ·  3 phases  ·  " .. mmss(self.limite or 720) })[info.diff] or ""
			self.transition = { t0 = os.clock(), duree = reste }
			self.ui:Transition(true, "A Z U R E   N E T W O R K", sous, AN.toujoursPasser)
			K.son(AN.SONS.souffle, 0.25, 0.9)
		end
	end
	self:majInterface()
end

-- (7 bis) aides visuelles actives : par difficulte en mode automatique (CFG.AIDES), toutes, ou reduites.
-- Les conseils contextuels (rappel, phrase guidee) restent reserves au mode Normal dans tous les cas.
function AN:aides()
	local A = CFG.AIDES or {}
	local niv = A.NIVEAUX or {}
	local base
	if AN.reglageAides == "toujours" then base = niv[1]
	elseif AN.reglageAides == "reduites" then base = A.REDUITES
	else base = niv[self.diff or 1] end
	base = base or niv[1] or {}
	if self.tuto then base = niv[1] or base end -- (8) tutoriel : aides du mode Normal, quel que soit le reglage
	local r = table.clone(base)
	r.conseils = (base.conseils and (self.diff or 1) == 1) or false
	if self.tuto then
		r.conseils = false -- la carte du tutoriel guide ; ni rappel differe, ni phrase guidee
		r.legende = "repliee"
		if not self.tuto:EtatVisible() then r.etat = "aucun" end
	end
	return r
end

-- passer la transition : une seule intention, le serveur avance le depart (jamais ne le recule)
function AN:passer()
	if self.passerEnvoye or not self.transition then return end
	self.passerEnvoye = true
	self.passerEnAttente = true
	self.seq += 1
	self.dernierEnvoi = os.clock()
	if self.envoyer then self.envoyer({ action = "passer", seq = self.seq }) end
	self.transition.rapide = true
	self.transition.t0 = os.clock()
	self.transition.duree = 0.35
end

function AN:finTransition()
	if not self.transition then return end
	self.transition = nil
	self.ui:Transition(false)
	self:majInterface()
end

-- la partie a-t-elle officiellement commence (et le client peut-il agir) ?
function AN:pret()
	return not self.fini and not self.passerEnAttente and heure() >= (self.depart or 0) and not self.transition
		and not (self.tuto and self.tuto.bloque) -- (8) accueil, pause, transition ou etape reussie du tutoriel
end

function AN:recevoirEtat(etat)
	self.etatServeur = etat
	self.recuServeur = heure()
	if etat.restant then self.restantRecu = etat.restant end
end

function AN:SurMessage(d)
	if self.detruit or type(d) ~= "table" or d.type ~= "azure" then return end
	if d.depart then self.depart = d.depart end
	if d.action == "passer" then
		self.passerEnAttente = false
		if self.transition then self.transition.duree = math.min(self.transition.duree, 0.35) end
	end
	-- les intentions auxquelles le serveur a repondu ne sont plus predites
	if d.seq then
		for k = #self.attente, 1, -1 do if self.attente[k].seq <= d.seq then table.remove(self.attente, k) end end
	end
	if d.action == "activer" then self.verifEnCours = false end
	if d.etat then self:recevoirEtat(d.etat) end
	if d.transition then self:surPhase(d.transition) end
	self:reconstruire()
	if d.ok == false then self:expliquerRefus(d) end
	if d.ok and d.action and d.action ~= "passer" and d.action ~= "activer" then self.dernierOk = os.clock() end
	if d.code == "victoire" then self:victoire() end
end

-- ================= etat affiche : serveur + intentions en attente =================
local function appliquer(g, r, it)
	if it.action == "poser" then return L.Poser(g, r, it.id, it.j or 1, it.de)
	elseif it.action == "jauge" then return L.Jauge(g, r, it.id, it.j)
	elseif it.action == "inverser" then return L.Inverser(g, r, it.id)
	elseif it.action == "retirer" then return L.Retirer(g, r, it.id) end
	return false
end

function AN:reconstruire()
	local etat = self.etatServeur
	if not etat or self.detruit then return end
	if not self.monde or self.phase ~= etat.phase then
		self.phase = etat.phase
		self.carte = AN.CarteDepuisPublique(etat.carte)
		self.g = L.Preparer(self.carte)
		self:construireMonde()
	end
	local r = L.Decoder(self.g, etat.reseau)
	-- une intention sans reponse depuis plus de 2 s est abandonnee (le serveur ne l'a pas retenue)
	for k = #self.attente, 1, -1 do if os.clock() - self.attente[k].t > 2 then table.remove(self.attente, k) end end
	for _, it in ipairs(self.attente) do appliquer(self.g, r, it) end
	self.reseau = r
	self.eval = L.Evaluer(self.g, r)
	self:dessinerConduits()
	self:majElements()
	if self.selLien and not r[self.selLien] then self.selLien = nil end
	self:majInterface()
end

function AN:construireMonde()
	if self.monde then Wm.Detruire(self.monde) end
	self.conduits = {}
	self.allumes = {}
	self.extrasPhare = {}
	self:effacerApercu()
	self.sel, self.selLien = nil, nil
	self.monde = Wm.Construire(workspace, Wm.ORIGINE, self.carte, { nom = "AzureNetworkMonde" })
	self.curseur = self:premierNoeud()
	self:creerReperes()
	self:creerBadgesRoles()
	self:majBadges(true)
	if self.vue then self:appliquerVue(true) end
end

-- (7 bis) badges par role (remplacent les pastilles chiffrees de l'etape 6, masquees et conservees dans le monde local)
function AN:creerBadgesRoles()
	local m = self.monde
	for _, x in ipairs(m.habillage:GetChildren()) do
		if x:IsA("BillboardGui") and x.Name == "Badge" then x.Enabled = false end
	end
	self.badges = {}
	for i, e in pairs(self.carte.cases) do
		if L.NOEUD[e.t] then self.badges[i] = Ai.CreerBadge(Wm, m, m.habillage, i, e) end
	end
	-- contours 3D : survol (azur), selection (or), destinations compatibles (azur qui respire), localisation (diagnostic)
	local function contour(nom, coul, remplissage)
		local h = Instance.new("Highlight")
		h.Name = nom; h.Enabled = false; h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.OutlineColor = coul; h.OutlineTransparency = 0.05
		h.FillColor = coul; h.FillTransparency = remplissage or 1
		h.Parent = m.modele
		return h
	end
	self.contours = { survol = contour("Survol", Color3.fromRGB(150, 214, 255), 0.88), sel = contour("Selection", Color3.fromRGB(240, 212, 150), 0.8),
		loc = contour("Localisation", T.ambre, 0.7), cibles = {} }
	for k = 1, 4 do self.contours.cibles[k] = contour("Destination" .. k, T.azur, 1) end
end

function AN:premierNoeud()
	for i = 1, self.carte.n * self.carte.n do local e = self.carte.cases[i]; if e and L.NOEUD[e.t] then return i end end
	return 1
end

-- conduits : seuls ceux qui ont change sont recrees ; la couleur suit l'evaluation (azur, ambre, rouge)
function AN:dessinerConduits()
	for id, c in pairs(self.conduits) do
		local s = self.reseau[id]
		if not s or s.j ~= c.j or s.de ~= c.de then Fx.Effacer(c.conduit); self.conduits[id] = nil end
	end
	for id, s in pairs(self.reseau) do
		if not self.conduits[id] then
			local lien = self.g.liens[id]
			local cd = Fx.Conduit(self.monde, Wm, lien.a, lien.b, s.j, s.de)
			self.conduits[id] = { conduit = cd, j = s.j, de = s.de }
			self:echelleBillboard(cd.chiffre)
		end
		local x = self.eval.liens[id]
		local etat = x and (x.boucle and "boucle" or x.etat) or "vide"
		Fx.Teinter(self.conduits[id].conduit, etat, x and x.recu)
	end
end

-- ================= reperes 3D : selection, curseur, cibles, etats des elements =================
local function disque(parent, nom, d, couleur, transp)
	local p = Instance.new("Part")
	p.Name = nom; p.Shape = Enum.PartType.Cylinder; p.Anchored = true; p.CanCollide = false; p.CanTouch = false; p.CanQuery = false
	p.CastShadow = false; p.Material = Enum.Material.Neon; p.Color = couleur; p.Transparency = 1
	p.Size = V(0.05, d, d)
	p:SetAttribute("Transp", transp)
	p.Parent = parent
	return p
end

function AN:creerReperes()
	local m = self.monde
	local dos = Instance.new("Folder"); dos.Name = "Reperes"; dos.Parent = m.modele
	self.reperes = { dossier = dos, sel = disque(dos, "Selection", 5.5, T.orp, 0.55), curseur = disque(dos, "Curseur", 5.9, Color3.fromRGB(200, 220, 255), 0.72),
		avarie = disque(dos, "Avarie", 6.1, T.ambre, 0.45), cibles = {}, etats = {}, diag = {} }
	for k = 1, 4 do self.reperes.cibles[k] = disque(dos, "Cible" .. k, 5.5, T.azur, 0.55) end
	self.reperes.loc = disque(dos, "Localisation", 6.3, T.ambre, 0.35)
	-- symbole d'etat a cote de la pastille de chaque element (couleur + forme)
	-- (7 bis) remplace par l'etiquette d'etat des badges par role : plus cree (boucle conservee, desactivee)
	local hauteurs = { G = 6.56, P = 4.96, R = 4.56, U = 4.46 }
	for i, e in pairs(false and self.carte.cases or {}) do
		if L.NOEUD[e.t] then
			local b = Instance.new("BillboardGui")
			b.Name = "Etat"; b.LightInfluence = 0; b.AlwaysOnTop = false; b.MaxDistance = 250; b.Enabled = false
			b.Size = UDim2.fromOffset(96, 28)
			b:SetAttribute("TailleBase", Vector2.new(96, 28))
			b.Adornee = Wm.Attache(m, Wm.Point(m, i) + V(0, hauteurs[e.t], 0))
			local img = UI.Icone(b, "ok", 24, T.azur, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromScale(0.27, 0.92) })
			img.Name = "Symbole"
			local fond = Instance.new("Frame")
			fond.Name = "Fond"; fond.BackgroundColor3 = T.nuit; fond.BackgroundTransparency = 0.15; fond.AnchorPoint = Vector2.new(1, 0.5)
			fond.Position = UDim2.new(1, 1, 0.5, 0); fond.Size = UDim2.fromScale(0.3, 1.05); fond.ZIndex = 0
			Instance.new("UICorner", fond).CornerRadius = UDim.new(1, 0)
			fond.Parent = b
			img.ZIndex = 2
			b.Parent = m.habillage
			self.reperes.etats[i] = b
		end
	end
end

local function placerDisque(p, pos, visible)
	if not visible then p.Transparency = 1; return end
	p.CFrame = CFrame.new(pos + V(0, 0.07, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	p.Transparency = p:GetAttribute("Transp")
end

-- symbole et teinte de chaque element d'apres l'evaluation ; phares ouverts quand ils sont alimentes
function AN:majElements()
	local R, E = self.reperes, self.eval
	if not R or not E then return end
	-- (7 bis) badges par role : informations dynamiques ; pendant une selection (aide « destinations »), les elements
	-- qui ne peuvent pas etre relies a l'element choisi sont attenues
	local compatibles = self:destinationsCompatibles()
	local attenuer = self.sel ~= nil and self:aides().destinations and not self.fini
	for i, bd in pairs(self.badges or {}) do
		local e = self.carte.cases[i]
		Ai.MajBadge(bd, e, E.noeuds[i], attenuer and i ~= self.sel and not compatibles[i])
	end
	for i, e in pairs(self.carte.cases) do
		if e.t == "P" then
			local N = E.noeuds[i]
			local allume = N and N.etat == "ok" or false
			if (self.allumes[i] or false) ~= allume then self:reconstruirePhare(i, allume) end
		end
	end
	for i, b in pairs(R.etats) do
		local N = E.noeuds[i]
		local e = self.carte.cases[i]
		local nom, coul = nil, nil
		if N then
			if N.etat == "trop" then nom, coul = "attention", T.alerte
			elseif N.etat == "manque" and (e.t == "P" or N.entree > 0 or N.demande > 0) then nom, coul = "manque", T.ambre
			elseif e.t == "P" and N.etat == "ok" then nom, coul = "ok", T.azur end
		end
		b.Enabled = nom ~= nil
		if nom then
			local s = b:FindFirstChild("Symbole")
			local k = UI.ICONES[nom]
			s.ImageRectOffset = Vector2.new((k % 8) * 96, (k // 8) * 96)
			s.ImageColor3 = coul
			local f = b:FindFirstChild("Fond")
			if f then f.BackgroundColor3 = T.nuit end
		end
		if e.t == "P" then
			local allume = N and N.etat == "ok" or false
			if (self.allumes[i] or false) ~= allume then self:reconstruirePhare(i, allume) end
		end
	end
	self:majReperes()
end

-- un phare alimente ouvre ses petales (meme modele que l'etape 6) : seul cet element est reconstruit
function AN:reconstruirePhare(i, allume)
	local m = self.monde
	local ancien = m.elements[i]
	if not ancien then return end
	for _, x in ipairs(self.extrasPhare[i] or {}) do if x.Adornee then x.Adornee:Destroy() end; x:Destroy() end
	if self.allumes[i] == nil then
		-- premier passage : les pastilles et halos d'origine de ce phare sont reperes par leur position
		local c = Wm.Point(m, i)
		for _, x in ipairs(m.habillage:GetChildren()) do
			if x:IsA("BillboardGui") and (x.Name == "Badge" or x.Name == "Halo") and x.Adornee and x.Adornee:IsA("Attachment") then
				local p = x.Adornee.WorldPosition
				if math.abs(p.X - c.X) < 0.1 and math.abs(p.Z - c.Z) < 0.1 then x.Adornee:Destroy(); x:Destroy() end
			end
		end
	end
	local avant = {}
	for _, x in ipairs(m.habillage:GetChildren()) do avant[x] = true end
	local nouveau = Instance.new("Model")
	nouveau.Name = ancien.Name
	Wm.ELEMENTS.P(m, nouveau, Wm.Point(m, i), self.carte.cases[i], allume)
	nouveau.Parent = ancien.Parent
	ancien:Destroy()
	m.elements[i] = nouveau
	local extras = {}
	for _, x in ipairs(m.habillage:GetChildren()) do
		if not avant[x] then
			table.insert(extras, x); self:echelleBillboard(x)
			if x:IsA("BillboardGui") and x.Name == "Badge" then x.Enabled = false end -- (7 bis) remplace par le badge du role
		end
	end
	if self.contours then -- (7 bis) les contours suivent le nouveau modele du phare
		for _, h in ipairs({ self.contours.survol, self.contours.sel, self.contours.loc, table.unpack(self.contours.cibles) }) do
			if h.Adornee == ancien then h.Adornee = nouveau end
		end
	end
	self.extrasPhare[i] = extras
	self.allumes[i] = allume
	if self.vue then -- (7 bis) vue energie active : le nouveau modele du phare s'estompe aussi
		for _, p in ipairs(nouveau:GetDescendants()) do if p:IsA("BasePart") then p.LocalTransparencyModifier = 0.55 end end
	end
	if allume and not self.fini then
		for _, p in ipairs(nouveau:GetDescendants()) do
			if p:IsA("BasePart") and p.Material == Enum.Material.Neon then
				local c0 = p.Color
				p.Color = Color3.new(1, 1, 1)
				TweenService:Create(p, TweenInfo.new(0.6), { Color = c0 }):Play()
			end
		end
	end
end

function AN:majReperes()
	local R = self.reperes
	if not R then return end
	local m = self.monde
	placerDisque(R.sel, self.sel and Wm.Point(m, self.sel), self.sel ~= nil)
	local voirCurseur = (self.appareil == "manette" or self.curseurClavier) and self.curseur and not self.fini
	placerDisque(R.curseur, self.curseur and Wm.Point(m, self.curseur), voirCurseur and self.curseur ~= self.sel)
	-- cibles possibles depuis l'element choisi (liens existants dans la carte, pas encore poses)
	local k = 0
	if self.sel then
		-- (7 bis) seulement les destinations ou un conduit peut vraiment etre pose maintenant
		for i in pairs(self:destinationsCompatibles()) do
			k += 1
			if R.cibles[k] then placerDisque(R.cibles[k], Wm.Point(m, i), true) end
		end
	end
	for j = k + 1, #R.cibles do placerDisque(R.cibles[j], nil, false) end
	local av = self.surbrillanceAvarie
	placerDisque(R.avarie, av and Wm.Point(m, av.case), av ~= nil and os.clock() < av.fin)
	-- (7 bis) contours 3D : survol, selection, destinations compatibles, localisation demandee par le diagnostic
	local C3 = self.contours
	if C3 then
		local function poser(h, i, actif)
			local el = actif and i and m.elements[i] or nil
			h.Adornee = el
			h.Enabled = el ~= nil
		end
		local survol = (not self.fini) and self.survol or nil
		poser(C3.sel, self.sel, self.sel ~= nil and not self.fini)
		poser(C3.survol, survol, survol ~= nil and survol ~= self.sel)
		local kk = 0
		if self.sel and not self.fini and self:aides().destinations then
			for i in pairs(self:destinationsCompatibles()) do
				kk += 1
				if C3.cibles[kk] then poser(C3.cibles[kk], i, i ~= survol) end
			end
		end
		for j = kk + 1, #C3.cibles do poser(C3.cibles[j], nil, false) end
		-- disques azur au sol : seulement si l'aide « destinations » est active
		if not self:aides().destinations then for j = 1, #R.cibles do placerDisque(R.cibles[j], nil, false) end end
		local loc = self.localisation
		local actif = loc ~= nil and os.clock() < loc.fin
		poser(C3.loc, loc and loc.i, actif)
		if actif then C3.loc.OutlineColor = loc.couleur; C3.loc.FillColor = loc.couleur; R.loc.Color = loc.couleur end
		placerDisque(R.loc, loc and Wm.Point(m, loc.i), actif)
	end
end

-- (7 bis) destinations compatibles depuis l'element choisi : liens de la carte, pas encore poses, et posables maintenant
-- (le meme controle que le serveur : AzureNetworkLogique.Verifier). Renvoie { [index] = idLien }.
function AN:destinationsCompatibles()
	local res = {}
	if not self.sel or not self.g or not self.reseau then return res end
	for d = 1, 4 do
		local id = self.g.parNoeud[self.sel] and self.g.parNoeud[self.sel][d]
		if id and not self.reseau[id] then
			local lien = self.g.liens[id]
			local de = lien.fixe or self.sel
			if L.Verifier(self.g, self.reseau, id, 1, de) then res[L.Vers(lien, self.sel)] = id end
		end
	end
	return res
end

-- E6-2 : pastilles adaptees a l'ecran (leur taille suit l'ecart des noeuds a l'ecran ; jamais de chevauchement)
function AN:echelleBillboard(b)
	if not b or not b:IsA("BillboardGui") then return end
	if b.Size.X.Scale ~= 0 then return end -- halos (en studs) : inchanges
	local base = b:GetAttribute("TailleBase")
	if not base then base = Vector2.new(b.Size.X.Offset, b.Size.Y.Offset); b:SetAttribute("TailleBase", base) end
	b.Size = UDim2.fromOffset(math.floor(base.X * self.kBadge + 0.5), math.floor(base.Y * self.kBadge + 0.5))
	for _, t in ipairs(b:GetDescendants()) do
		if t:IsA("TextLabel") then
			local ts = t:GetAttribute("TailleBase") or t.TextSize
			t:SetAttribute("TailleBase", ts)
			t.TextSize = math.max(9, math.floor(ts * self.kBadge + 0.5))
		end
	end
end

function AN:majBadges(tous)
	if not self.monde then return end
	local cam = workspace.CurrentCamera
	local vp = cam.ViewportSize
	local k = 1
	if self.cadre and vp.Y > 10 then
		local prof = (self.cadre.cible - self.cadre.pos).Magnitude
		local pix = Wm.S / prof * (vp.Y / 2) / math.tan(math.rad(self.cadre.fov / 2))
		k = math.clamp(pix / 74, 0.62, 1.15)
	end
	if not tous and math.abs(k - self.kBadge) < 0.02 then return end
	self.kBadge = k
	for _, b in ipairs(self.monde.habillage:GetChildren()) do self:echelleBillboard(b) end
end

-- ================= intentions =================
function AN:envoyerIntention(action, champs, predire)
	if not self.envoyer or self.detruit then return false end
	if not self:pret() then
		if self.passerEnAttente or self.transition then self.ui:Toast("La partie démarre…", "info", 1.2) end
		return false
	end
	local maintenant = os.clock()
	if maintenant - self.dernierEnvoi < self.intervalleMin * 1.5 then return false end
	self.dernierEnvoi = maintenant
	self.derniereAction = maintenant
	self.rappelTexte = nil
	self.seq += 1
	local data = { action = action, seq = self.seq }
	for k, v in pairs(champs or {}) do data[k] = v end
	self.envoyer(data)
	if predire then
		local it = table.clone(data)
		it.t = maintenant
		table.insert(self.attente, it)
		self:reconstruire()
	end
	return true
end

-- ================= explications =================
local function nom(self, i) return L.Nom(self.carte.n, i) end
function AN:verbe() return (self.appareil == "tactile") and "Touchez" or ((self.appareil == "manette") and "Choisissez (A)" or "Cliquez sur") end

function AN:texteRefus(code, x, lienId)
	local g = self.g
	if code == "croisement" then
		local autre = x and g.liens[x]
		return "Passage impossible : ce conduit croiserait " .. (autre and ("le conduit " .. nom(self, autre.a) .. "–" .. nom(self, autre.b)) or "un autre conduit")
			.. ". Les conduits ne se croisent que sur un échangeur."
	elseif code == "ports" then
		local e = x and self.carte.cases[x]
		return (x and nom(self, x) or "Cet élément") .. " n'a plus de port libre (" .. L.Ports(e) .. " conduits au plus)."
	elseif code == "budget" then
		return "Matériel insuffisant : il en faudrait " .. tostring(x) .. " pour " .. tostring(self.carte.budget) .. " disponibles."
	elseif code == "sens" or code == "fixe" then
		return "Sens imposé : un conduit part toujours d'un générateur et arrive toujours à un phare."
	elseif code == "quota" then
		return "Limite atteinte : " .. tostring(self.etatServeur.quota or self.quota) .. " modifications au plus dans cette phase. Annulez-en une pour en faire une autre."
	elseif code == "existe" then return "Ce conduit existe déjà."
	elseif code == "rien_a_annuler" then return "Rien à annuler."
	elseif code == "verification_en_cours" then return "Vérification en cours, un instant…"
	elseif code == "depart" then return "La partie n'a pas encore commencé."
	elseif code == "non_confirme" then return "Vérification non concluante. Réessayez dans un instant."
	elseif code == "jauge" then return "Jauge impossible : un conduit est simple ou double."
	elseif code == "lien_inconnu" then return "Ces deux éléments ne peuvent pas être reliés."
	elseif code == "terminee" then return nil
	elseif code == "identique" or code == "absent" then return nil
	end
	return "Action impossible (" .. tostring(code) .. ")."
end

function AN:expliquerRefus(d)
	if d.action == "passer" then return end
	K.son(AN.SONS.erreur, 0.22, 1.2)
	if d.code == "invalide" then
		self:ouvrirDiagnostic(d.problemes)
		self.ui:Toast("Activation refusée : " .. pluriel(#(d.problemes or {}), "problème") .. ". Le diagnostic les indique.", "ambre")
	elseif d.code == "non_viable" then
		self.ui:Toast("Ce réseau fonctionne, mais la phase " .. tostring(d.phaseEchec or "suivante")
			.. " ne pourrait plus être rétablie avec les modifications autorisées. Organisez-le autrement.", "ambre", 5)
	else
		local t = self:texteRefus(d.code)
		if t then self.ui:Toast(t, "erreur") end
	end
end

-- pourquoi deux elements ne peuvent pas etre relies (sans jamais rien dire de la solution)
function AN:pourquoiPasDeLien(a, b)
	local n = self.carte.n
	local ax, ay = L.XY(n, a)
	local bx, by = L.XY(n, b)
	local ea, eb = self.carte.cases[a], self.carte.cases[b]
	if ax ~= bx and ay ~= by then return nom(self, a) .. " et " .. nom(self, b) .. " ne sont pas alignés : un conduit suit une rangée ou une colonne." end
	if ea.t == "G" and eb.t == "G" then return "Deux générateurs ne se relient pas entre eux." end
	if ea.t == "P" and eb.t == "P" then return "Deux phares ne se relient pas entre eux." end
	return "Un élément se trouve entre " .. nom(self, a) .. " et " .. nom(self, b) .. " : un conduit s'arrête au premier élément rencontré."
end

-- ================= selection, apercu, pose =================
function AN:selectionner(i)
	if not self.carte or not i or self.fini then return end
	if not self:pret() then return end
	local e = self.carte.cases[i]
	if not e then self:deselectionner(); return end
	if not L.NOEUD[e.t] then
		self.ui:Toast(e.t == "X" and "Un échangeur ne se sélectionne pas : les conduits le traversent (l'un passe dessus, l'autre dessous)."
			or "Une faille est infranchissable : aucun conduit ne la traverse.", "info")
		return
	end
	self.curseur = i
	if self.sel and self.sel ~= i and not (self.tuto and self.tuto.selectionSeule) then -- (8) etape 1 : choisir seulement
		local id = L.Lien(self.g, self.sel, i)
		if not id then
			self.ui:Toast(self:pourquoiPasDeLien(self.sel, i), "erreur")
			K.son(AN.SONS.erreur, 0.2, 1.25)
			return
		end
		if self.reseau[id] then self.sel = nil; self:choisirLien(id); return end
		-- au toucher : un premier appui montre l'apercu (cout, effet), un second pose
		if self.appareil == "tactile" and not (self.apercu and self.apercu.id == id) then self:montrerApercu(id, self.sel); return end
		self:poser(id, self.sel)
		return
	end
	if self.sel == i then self:deselectionner(); return end
	self.sel = i
	self.selLien = nil
	self:effacerApercu()
	self.derniereAction = os.clock()
	self:retourSelection(i)
	self:majElements() -- attenuation immediate des elements non compatibles
	self:majInterface()
end

-- (7 bis) retour immediat a la selection : son discret propre au role, petit rebond du badge
local HAUTEUR_SON = { G = 1.12, R = 1.3, U = 1.3, P = 1.48 }
function AN:retourSelection(i)
	local e = self.carte.cases[i]
	K.son(AN.SONS.selection, 0.22, (e and HAUTEUR_SON[e.t]) or 1.3)
	local bd = self.badges and self.badges[i]
	if bd and bd.pop then
		bd.pop.Scale = 1.22
		TweenService:Create(bd.pop, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end
end

-- ================= (7 bis) glissement d'une tour a une destination (souris et doigt) =================
-- Souris : relacher sur une destination compatible pose le conduit (comme le second clic).
-- Doigt : relacher ouvre la carte de pose (confirmation obligatoire). Relacher ailleurs, ou un pincement : rien n'est construit.
function AN:suivreGlisse(pos)
	local gl = self.glisse
	if not gl or self.detruit then return end
	if not gl.actif then
		if (pos - gl.pos).Magnitude < AN.SEUIL_GLISSER or self.pincement then return end
		if not self:pret() or self.confirmation then self.glisse = nil; return end
		gl.actif = true
		if self.sel ~= gl.source then
			self.selLien = nil
			self:effacerApercu()
			self.sel = gl.source
			self.curseur = gl.source
			self:retourSelection(gl.source)
		end
		self:majElements()
		self:majInterface()
	end
	local i = self:elementSous(pos, true)
	local cible = (i and i ~= gl.source and self:destinationsCompatibles()[i]) and i or nil
	if cible ~= gl.cible then
		gl.cible = cible
		if cible then self:montrerApercu(L.Lien(self.g, gl.source, cible), gl.source) else self:effacerApercu(); self:majInterface() end
		self.survol = cible
		self:majReperes()
	end
end

function AN:finGlisse(pos)
	local gl = self.glisse
	self.glisse = nil
	if not gl or self.detruit then return end
	local i = self:elementSous(pos, true)
	local id = i and i ~= gl.source and self:destinationsCompatibles()[i]
	if not id then
		self:effacerApercu()
		self.survol = nil
		local e = i and i ~= gl.source and self.carte.cases[i]
		if e and L.NOEUD[e.t] then
			local lid = L.Lien(self.g, gl.source, i)
			local t
			if not lid then t = self:pourquoiPasDeLien(gl.source, i)
			elseif self.reseau[lid] then t = self:texteRefus("existe")
			else
				local _, code, x = L.Verifier(self.g, self.reseau, lid, 1, self.g.liens[lid].fixe or gl.source)
				t = self:texteRefus(code, x, lid)
			end
			if t then self.ui:Toast(t .. " Rien n'a été posé.", "info") end
		end
		self:majInterface()
		return
	end
	self.derniereAction = os.clock()
	self.curseur = i
	if self.appareil == "tactile" then
		self:montrerApercu(id, gl.source) -- confirmation : Poser ou Annuler sur la carte de pose
	else
		self:poser(id, gl.source)
	end
end

function AN:annulerGlisse()
	if self.glisse and self.glisse.actif then self:effacerApercu(); self.survol = nil; self:majInterface() end
	self.glisse = nil
end

function AN:choisirLien(id)
	self:effacerApercu()
	self.selLien = (self.selLien == id) and nil or id
	if self.selLien then K.son(AN.SONS.selection, 0.22, 1.15) end
	self:majInterface()
end

function AN:deselectionner()
	self.sel, self.selLien = nil, nil
	self:effacerApercu()
	self.jaugeApercu = 1
	self:majElements()
	self:majInterface()
end

function AN:effacerApercu()
	if self.apercu then
		if self.apercu.fantome then Fx.Effacer(self.apercu.fantome) end
		self.apercu = nil
	end
end

-- conduit fantome : montre le trace, son cout et son effet AVANT la pose (calcul local avec les regles partagees)
function AN:montrerApercu(id, depuis)
	local j = self.jaugeApercu or 1
	if self.apercu and self.apercu.id == id and self.apercu.j == j then return end
	self:effacerApercu()
	local lien = self.g.liens[id]
	local de = lien.fixe or depuis
	local copie = L.Copier(self.reseau)
	local ok, code, x = L.Poser(self.g, copie, id, j, de)
	self.apercu = { id = id, j = j, de = de, ok = ok, code = code, x = x, depuis = depuis,
		fantome = Fx.Fantome(self.monde, Wm, lien.a, lien.b, j, de, ok and Color3.fromRGB(196, 230, 255) or T.alerte),
		apres = ok and L.Evaluer(self.g, copie) or nil }
	self:majInterface()
end

function AN:poser(id, depuis)
	local lien = self.g.liens[id]
	local j = self.jaugeApercu or 1
	local de = lien.fixe or depuis
	local copie = L.Copier(self.reseau)
	local ok, code, x = L.Poser(self.g, copie, id, j, de)
	if not ok then
		local t = self:texteRefus(code, x, id)
		if t then self.ui:Toast(t, "erreur") end
		K.son(AN.SONS.erreur, 0.2, 1.25)
		return
	end
	if self:envoyerIntention("poser", { id = id, j = j, de = de }, true) then
		self.poses += 1
		self.derniereAction = os.clock()
		self.rappelTexte = nil
		K.son(AN.SONS.pose, 0.18, 1.1)
		self.sel = nil
		self:effacerApercu()
		self.jaugeApercu = 1
		self:majElements()
		self:majInterface()
	end
end

function AN:actionLien(action, jauge)
	local id = self.selLien
	if not id or not self.reseau[id] then return end
	if action == "jauge" then
		local j = jauge or ((self.reseau[id].j == 2) and 1 or 2)
		if j == self.reseau[id].j then return end
		local copie = L.Copier(self.reseau)
		local ok, code, x = L.Jauge(self.g, copie, id, j)
		if not ok then local t = self:texteRefus(code, x, id); if t then self.ui:Toast(t, "erreur") end; return end
		self:envoyerIntention("jauge", { id = id, j = j }, true)
	elseif action == "inverser" then
		if self.g.liens[id].fixe then self.ui:Toast(self:texteRefus("fixe"), "erreur"); return end
		self:envoyerIntention("inverser", { id = id }, true)
	elseif action == "retirer" then
		if self:envoyerIntention("retirer", { id = id }, true) then self.selLien = nil end
	end
	self:majInterface()
end

function AN:activer()
	if not self:pret() or self.verifEnCours then return end
	local E = self.eval
	if E and not E.valide then
		-- explication immediate, sans envoyer : le diagnostic dit ce qui ne va pas, jamais comment le resoudre
		self:ouvrirDiagnostic()
		self.ui:Toast("Pas encore : " .. pluriel(#E.problemes, "problème") .. " à corriger. Le diagnostic les indique.", "ambre")
		K.son(AN.SONS.erreur, 0.2, 1.1)
		return
	end
	if self:envoyerIntention("activer") then
		self.verifEnCours = true
		self:majInterface()
	end
end

-- ================= diagnostic =================
function AN:texteProbleme(p)
	local n = p.i and nom(self, p.i)
	if p.code == "phare_manque" then return "Phare " .. n .. " sans assez d'énergie", "Reçoit " .. p.v .. ", demande " .. p.d .. ".", T.ambre, p.i, "manque"
	elseif p.code == "phare_trop" then return "Phare " .. n .. " surchargé", "Reçoit " .. p.v .. ", demande exactement " .. p.d .. ".", T.alerte, p.i, "attention"
	elseif p.code == "surregime" then return "Générateur " .. n .. " en surrégime", "Ses conduits demandent " .. p.v .. " pour " .. p.d .. " produits.", T.alerte, p.i, "attention"
	elseif p.code == "deficit" then return "Relais " .. n .. " à court d'énergie", "Reçoit " .. p.v .. " mais doit en redistribuer " .. p.d .. ".", T.ambre, p.i, "manque"
	elseif p.code == "fuite" then return "Énergie bloquée en " .. n, "Reçoit " .. p.v .. " mais n'en envoie que " .. p.d .. " : " .. (p.v - p.d) .. " reste à envoyer.", T.ambre, p.i, "manque"
	elseif p.code == "surchauffe" then return "Nœud instable " .. n .. " en surchauffe", "Reçoit " .. p.v .. " pour un débit maximum de " .. p.d .. ".", T.alerte, p.i, "attention"
	elseif p.code == "ports" then return "Trop de conduits sur " .. n, p.v .. " conduits pour " .. p.d .. " ports.", T.alerte, p.i, "attention"
	elseif p.code == "croisement" then
		local a = self.g.liens[p.lien]
		return "Deux conduits se croisent", "Hors d'un échangeur, deux conduits ne peuvent pas se croiser.", T.alerte, a and a.a, "attention"
	elseif p.code == "boucle" then
		-- (7 bis) un element de la boucle, pour pouvoir la localiser
		local i
		for _, x in pairs(self.eval and self.eval.liens or {}) do if x.boucle then i = x.de; break end end
		return "Le réseau forme une boucle", "L'énergie ne doit pas tourner en rond : coupez la boucle.", T.alerte, i, "attention"
	elseif p.code == "budget" then return "Matériel dépassé", p.v .. " utilisés pour " .. p.d .. " disponibles.", T.alerte, nil, "attention"
	end
	return "Problème", tostring(p.code), T.alerte, p.i, "attention"
end

function AN:ouvrirDiagnostic(problemesServeur)
	local E = self.eval
	local P = problemesServeur or (E and E.problemes) or {}
	local liste = {}
	self.diagCibles = {}
	for k, p in ipairs(P) do
		if k > 8 then break end
		local titre, detail, coul, i = self:texteProbleme(p)
		table.insert(liste, { numero = k, titre = titre, detail = detail, couleur = coul, cle = i and ("voir" .. k) or nil })
		self.diagCibles[k] = i
	end
	local resume
	if #P == 0 then
		resume = "Aucun problème détecté : le réseau semble prêt."
			.. (self.hyper and (self.phase or 1) < 3 and " Le serveur vérifiera aussi que les phases suivantes restent réparables." or "")
		table.insert(liste, { titre = "Prêt à activer", detail = "Chaque phare reçoit exactement sa demande.", couleur = T.ok, icone = "ok" })
	else
		resume = pluriel(#P, "problème") .. (#P > 1 and " empêchent" or " empêche") .. " l'activation."
	end
	if self.carte.budget and E then
		local ok = E.cout <= self.carte.budget
		table.insert(liste, { titre = ok and "Matériel dans le budget" or "Matériel dépassé", detail = E.cout .. " utilisés sur " .. self.carte.budget .. ".",
			couleur = ok and T.ok or T.alerte, icone = ok and "ok" or "attention" })
	end
	table.insert(liste, { titre = "Règle", detail = "Chaque phare doit recevoir exactement sa demande : ni moins, ni plus.", couleur = T.azurp, icone = "info" })
	self.ui:Diagnostic({ resume = resume, liste = liste })
	self:marquesDiagnostic()
end

function AN:fermerDiagnostic()
	self.ui:Diagnostic(nil)
	self.diagCibles = nil
	self:marquesDiagnostic()
end

-- numeros des problemes poses sur le plateau
function AN:marquesDiagnostic()
	local R = self.reperes
	if not R then return end
	for _, b in ipairs(R.diag) do if b.Adornee then b.Adornee:Destroy() end; b:Destroy() end
	R.diag = {}
	for k, i in pairs(self.diagCibles or {}) do
		if i then
			local b = Instance.new("BillboardGui")
			b.Name = "Marque"; b.LightInfluence = 0; b.AlwaysOnTop = false; b.MaxDistance = 250
			b.Size = UDim2.fromOffset(30, 30)
			local hauteurs = { G = 6.56, P = 4.96, R = 4.56, U = 4.46 }
			local e = self.carte.cases[i]
			b.Adornee = Wm.Attache(self.monde, Wm.Point(self.monde, i) + V(-1.9, (e and hauteurs[e.t]) or 4.5, 0))
			local f = Instance.new("TextLabel")
			f.Size = UDim2.fromScale(1, 1); f.BackgroundColor3 = T.nuit; f.BackgroundTransparency = 0.1
			f.Font = Enum.Font.GothamBold; f.TextSize = 15; f.Text = tostring(k)
			local p = self.eval and self.eval.noeuds[i]
			local coul = (p and p.etat == "manque") and T.ambre or T.alerte
			f.TextColor3 = coul
			Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
			local st = Instance.new("UIStroke", f); st.Color = coul; st.Thickness = 2
			f.Parent = b
			b.Parent = self.monde.habillage
			self:echelleBillboard(b)
			table.insert(R.diag, b)
		end
	end
end

-- ================= interface (tout vient de l'etat affiche) =================
local TEXTES_AVARIE = {
	faille = function(a) return "Faille en " .. a.coord .. " : la case deviendra infranchissable." end,
	demande = function(a) return "Demande accrue en " .. a.coord .. " : " .. tostring(a.avant) .. " → " .. tostring(a.valeur) .. "." end,
	affaibli = function(a) return "Générateur affaibli en " .. a.coord .. " : production " .. tostring(a.avant) .. " → " .. tostring(a.valeur) .. "." end,
	nouveau = function(a) return "Nouveau phare en " .. a.coord .. " : demande " .. tostring(a.valeur) .. "." end,
}
AN.TEXTES_AVARIE = TEXTES_AVARIE

function AN:majInterface()
	local ui, E, etat = self.ui, self.eval, self.etatServeur
	if not ui or not E or not etat or self.detruit then return end
	ui:MajStats({
		phares = { E.phares.allumes, E.phares.total },
		materiel = { E.cout, self.carte.budget },
		phase = (etat.phases or 1) > 1 and { etat.phase, etat.phases } or nil,
		modifs = etat.quota and { etat.modifications or 0, etat.quota } or nil,
		chrono = (self.diff or 1) >= 3,
	})
	ui:EtatActiver(self.verifEnCours and "attente" or ((E.valide and self:pret()) and "pret" or "normal"))
	-- prochaine avarie (Hyper) : annoncee des le debut par le serveur (bulletin public)
	local prochaine
	for _, a in ipairs(etat.bulletin or {}) do if a.phase == (etat.phase or 1) + 1 then prochaine = a end end
	if prochaine then
		local f = TEXTES_AVARIE[prochaine.type]
		ui:ProchaineAvarie("PROCHAINE AVARIE  ·  PHASE " .. prochaine.phase, f and f(prochaine) or (prochaine.nom or ""))
	else
		ui:ProchaineAvarie(nil)
	end
	-- astuce contextuelle (nouveaux joueurs) ; disparait quand le joueur a compris
	local aides = self:aides()
	local astuce
	if self.fini or self.tuto then astuce = nil -- (8) dans le tutoriel, la carte du tutoriel tient ce role
	elseif self.guide and aides.conseils and self.poses < 3 and not E.valide then
		-- (7 bis) phrase guidee de la premiere partie Normal (en attendant le tutoriel de l'etape 8)
		if self.poses == 0 and not self.sel then astuce = "Les générateurs (hexagone or, éclair) produisent l'énergie. " .. self:verbe() .. " l'un d'eux."
		elseif self.sel and self.poses == 0 then astuce = "Les tours cerclées d'azur peuvent être reliées : " .. string.lower(self:verbe()) .. " l'une d'elles, ou glissez jusqu'à elle."
		else astuce = "Chaque phare (rond azur) doit recevoir exactement sa demande. L'état du réseau indique ce qui manque." end
	elseif self.rappelTexte and aides.conseils then astuce = self.rappelTexte
	elseif self.sel then astuce = self:verbe() .. " un élément cerclé pour le relier à " .. nom(self, self.sel) .. "."
	elseif self.poses == 0 and not self.selLien then astuce = self:verbe() .. " un générateur, puis un élément aligné, pour poser un conduit."
	elseif E.valide then astuce = "Le réseau semble prêt : activez-le."
	elseif etat.quota and (etat.modifications or 0) == 0 and self.poses < 6 then
		astuce = "Phase " .. etat.phase .. " : au plus " .. etat.quota .. " modifications par rapport au début de la phase."
	end
	if self.guide and (self.poses >= 3 or E.valide) then self.guide = false; AN.guideFait = true end
	ui:Astuce(astuce)
	ui:Fiche(self:definitionFiche())
	if ui:DiagnosticOuvert() and not self.diagServeur then self:ouvrirDiagnostic() end
	self:majAides(aides)
	self:majReperes()
end

-- (7 bis) etat du reseau, bilan d'energie, legende et vue energie (reconstruits seulement s'ils changent)
function AN:majAides(aides)
	local ui, E = self.ui, self.eval
	aides = aides or self:aides()
	local bilan = Ai.Bilan(self.carte, self.g, E)
	self.bilan = bilan
	local defEtat
	if aides.etat ~= "aucun" and not self.fini then
		local lignes = Ai.LignesEtat(self.carte, self.g, E, aides.etat, function(i) return nom(self, i) end)
		local replie = self.etatReplie or (self.etatAuto == "replie" and not self.etatForce)
		defEtat = { lignes = lignes, compte = #E.problemes, replie = replie or nil, bilan = aides.bilan and Ai.TexteBilan(bilan) or nil,
			maxL = (not self.etatForce) and self.etatMaxL or nil }
	elseif ui.mode ~= "barres" and not self.fini then
		defEtat = { lignes = {}, compte = #E.problemes }
	end
	local cle = defEtat and (tostring(defEtat.compte) .. tostring(defEtat.replie) .. tostring(defEtat.maxL) .. (defEtat.bilan or "") .. (function()
		local t = {} for _, l in ipairs(defEtat.lignes) do t[#t + 1] = l[1] end return table.concat(t, "|") end)()) or "-"
	if cle ~= self.cleEtat then self.cleEtat = cle; ui:EtatReseau(defEtat) end
	local types = {}
	for _, e in pairs(self.carte.cases) do types[e.t] = true end
	local defLeg = (not self.fini and not self.tuto) and { ouverte = self.legendeOuverte, types = types, reglage = AN.reglageAides, pertes = self.carte.pertes } or nil
	local cleL = defLeg and (tostring(defLeg.ouverte) .. defLeg.reglage .. tostring(defLeg.pertes) .. table.concat((function()
		local t = {} for k in pairs(types) do t[#t + 1] = k end table.sort(t) return t end)())) or "-"
	if cleL ~= self.cleLegende then self.cleLegende = cleL; ui:Legende(defLeg) end
	local vue = self.vue and not self.fini and (aides.bilan and Ai.TexteBilan(bilan, true) or "conduits et nombres seuls") or nil
	if vue ~= self.cleVue then self.cleVue = vue; ui:VueEnergie(vue and ("VUE ÉNERGIE   ·   " .. vue) or nil) end
end

-- (7 bis) le panneau d'etat ne doit jamais couvrir une tour (grandes cartes, tablette, vue rapprochee) :
-- mesure reelle a l'ecran ; s'il couvre une tour, il perd une ligne, puis se replie (le diagnostic complet reste disponible).
-- Un joueur qui le rouvre lui-meme le garde ouvert (self.etatForce).
function AN:etatCouvreTour(cadre)
	local et = cadre or (self.ui and self.ui.z and self.ui.z.etat)
	if not et or not et.Visible or not self.carte or not self.monde then return false end
	local cam = workspace.CurrentCamera
	local p0, t = et.AbsolutePosition, et.AbsoluteSize
	local dy = (self.gui and self.gui.IgnoreGuiInset) and 0 or GuiService:GetGuiInset().Y
	for i, e in pairs(self.carte.cases) do
		if L.NOEUD[e.t] then
			for _, h in ipairs({ 0.3, Ai.HAUT[e.t] or 4, Ai.BADGE[e.t] or 4.5 }) do
				local p, vis = cam:WorldToViewportPoint(Wm.Point(self.monde, i) + V(0, h, 0))
				local x, y = p.X, p.Y - dy
				if vis and x >= p0.X - 10 and x <= p0.X + t.X + 10 and y >= p0.Y - 10 and y <= p0.Y + t.Y + 10 then return true end
			end
		end
	end
	return false
end

function AN:ajusterEtat()
	local ui = self.ui
	if not ui or ui.mode ~= "barres" then return end
	-- retour a la vue d'ensemble : on retente l'affichage complet une fois
	local zm = math.floor(self.zoomVoulu * 100 + 0.5)
	if zm ~= self.zoomEtat then
		self.zoomEtat = zm
		local refaire = false
		if not self.etatForce and (self.etatMaxL or self.etatAuto) then self.etatMaxL = nil; self.etatAuto = nil; refaire = true end
		if ui.legendeAuto then ui.legendeAuto = false; self.cleLegende = nil; refaire = true end
		if refaire then self:majAides(); return end
	end
	-- legende ouverte qui couvrirait une tour : repliee (le joueur peut la rouvrir : self.legendeForce)
	local lg = ui.z and ui.z.legende
	if self.legendeOuverte and not self.legendeForce and not ui.legendeAuto and lg and lg.Visible and self:etatCouvreTour(lg) then
		ui.legendeAuto = true
		self.cleLegende = nil
		self:majAides()
		return
	end
	if self.etatForce or self.etatReplie then return end
	if self.etatAuto == "replie" or not self:etatCouvreTour() then return end
	local def = ui.cache.etat
	local n = def and def.lignes and #def.lignes or 0
	local actuel = math.min(self.etatMaxL or 6, n)
	if actuel > 0 then self.etatMaxL = actuel - 1 else self.etatAuto = "replie" end
	self:majAides()
end

-- (7 bis) localiser une tour citee par le diagnostic ou l'etat du reseau : contour et disque colores 3 s, vue rapprochee
function AN:localiser(i)
	if not i or not self.carte or not self.carte.cases[i] then return end
	local N = self.eval and self.eval.noeuds[i]
	local etat = N and Ai.EtatNoeud(self.carte.cases[i], N)
	self.localisation = { i = i, fin = os.clock() + 3, couleur = (etat and Ai.COUL_ETAT[etat]) or T.azur }
	self.curseur = i
	self.zoomVoulu = 0.82
	K.son(AN.SONS.selection, 0.2, 1.0)
	if self.sel ~= i then self.sel = nil; self.selLien = nil; self:effacerApercu(); self:selectionner(i) end
	self:majReperes()
end

-- (7 bis) vue energie : le decor s'efface (transparence locale), les tours s'estompent, il reste les nombres et les flux
function AN:appliquerVue(actif)
	local m = self.monde
	if not m then return end
	local decor = m.modele:FindFirstChild("Decor")
	local plateau = m.modele:FindFirstChild("Plateau")
	for _, d in ipairs({ decor, plateau }) do
		if d then
			local t = (d == decor) and 0.82 or 0.55
			for _, p in ipairs(d:GetDescendants()) do
				if p:IsA("BasePart") then p.LocalTransparencyModifier = actif and t or 0 end
			end
		end
	end
	for _, x in ipairs(m.habillage:GetChildren()) do
		if x:IsA("BillboardGui") and (x.Name == "Halo") then x.Enabled = not actif end
	end
	local cam = workspace.CurrentCamera
	if actif and not self.correction then
		local cc = Instance.new("ColorCorrectionEffect")
		cc.Name = "AzureVueEnergie"; cc.Brightness = -0.08; cc.Contrast = 0.12; cc.Saturation = -0.35; cc.TintColor = Color3.fromRGB(210, 228, 255)
		cc.Parent = cam
		self.correction = cc
	elseif not actif and self.correction then
		self.correction:Destroy(); self.correction = nil
	end
end

function AN:basculerVue()
	self.vue = not self.vue
	self:appliquerVue(self.vue)
	K.son(AN.SONS.selection, 0.18, self.vue and 0.9 or 0.8)
	self:majAides()
end

function AN:definitionFiche()
	local E = self.eval
	if self.apercu then
		local a = self.apercu
		local lien = self.g.liens[a.id]
		local cout = lien.L * a.j
		local lignes = {}
		local budget = self.carte.budget
		local aides = self:aides()
		-- (7 bis) capacite et cout reel, toujours affiches ; consequences selon l'assistance (faits, jamais la solution)
		table.insert(lignes, { "Simple porte 1, double porte 2. Ici : " .. lien.L .. " case" .. (lien.L > 1 and "s" or "") .. " × " .. a.j
			.. " = coût " .. cout .. ".", T.texte, (a.j == 2) and "double" or "simple" })
		local depasse = budget and (E.cout + cout > budget)
		table.insert(lignes, { "Matériel : " .. E.cout .. " → " .. (E.cout + cout) .. (budget and (" / " .. budget) or ""), depasse and T.alerte or T.doux, "materiel", petit = true })
		if lien.perte > 0 then table.insert(lignes, { "Conduit de " .. lien.L .. " cases : perd 1 en route (arrive " .. math.max(0, a.j - 1) .. ").", T.ambre, "info", petit = true }) end
		if not a.ok then
			table.insert(lignes, { self:texteRefus(a.code, a.x, a.id) or "Impossible.", T.alerte, "non" })
		elseif aides.consequences == "completes" then
			local b = L.Vers(lien, a.de)
			local Na0, Na = E.noeuds[a.de], a.apres.noeuds[a.de]
			local Nb = a.apres.noeuds[b]
			local ea, eb = self.carte.cases[a.de], self.carte.cases[b]
			table.insert(lignes, { "APRÈS LA POSE", T.orp, nil, petit = true })
			if ea.t == "G" then
				local d0, d1 = ea.p - Na0.demande, ea.p - Na.demande
				table.insert(lignes, { "Générateur " .. nom(self, a.de) .. " : " .. math.max(d0, 0) .. " → " .. math.max(d1, 0) .. " disponible" .. (d1 > 1 and "s" or ""),
					(d1 < 0) and T.alerte or T.texte, (d1 < 0) and "7b:surplus" or "7b:eclair" })
				if d1 < 0 then table.insert(lignes, { "Surrégime : ses conduits demanderaient " .. Na.demande .. " pour " .. ea.p .. ".", T.alerte, "7b:surplus", petit = true }) end
			else
				table.insert(lignes, { nom(self, a.de) .. " enverrait " .. Na.demande .. " pour " .. Na.entree .. " reçu" .. (Na.entree > 1 and "s" or ""),
					(Na.demande > Na.entree) and T.ambre or T.texte, (Na.demande > Na.entree) and "7b:manque" or "7b:relais" })
			end
			if Nb then
				local etat = Ai.EtatNoeud(eb, Nb)
				if eb.t == "P" then
					local txt = "Phare " .. nom(self, b) .. " recevrait " .. Nb.entree .. " / " .. eb.d
						.. ((Nb.etat == "ok") and " : satisfait" or ((Nb.etat == "trop") and (" : " .. (Nb.entree - eb.d) .. " de trop") or ""))
					table.insert(lignes, { txt, Ai.COUL_ETAT[etat] or T.ambre, "7b:" .. (Ai.SYMB_ETAT[etat] or "manque") })
				else
					local txt = nom(self, b) .. " recevrait " .. Nb.entree .. ((Nb.entree > Nb.demande) and (", " .. (Nb.entree - Nb.demande) .. " à redistribuer") or "")
					if eb.t == "U" and Nb.surchauffe then txt = nom(self, b) .. " recevrait " .. Nb.entree .. " pour un maximum de " .. eb.max end
					table.insert(lignes, { txt, (eb.t == "U" and Nb.surchauffe) and T.alerte or T.texte, (eb.t == "U" and Nb.surchauffe) and "7b:surplus" or "7b:relais" })
				end
			end
		end
		local segments = { { "apercuJ1", "Simple · coût " .. lien.L, "simple", a.j == 1, nil, "jauge" }, { "apercuJ2", "Double · coût " .. (lien.L * 2), "double", a.j == 2 } }
		local boutons = { { "deselectionner", "Annuler", nil, nil, nil } }
		if a.ok then table.insert(boutons, 1, { "poser", "Poser", "ok", "or", nil, "poser" }) end
		return { titre = "NOUVEAU CONDUIT", coin = nom(self, a.de) .. " → " .. nom(self, L.Vers(lien, a.de)), lignes = lignes, segments = segments, boutons = boutons }
	end
	if self.selLien and self.reseau[self.selLien] then
		local id, s = self.selLien, self.reseau[self.selLien]
		local lien = self.g.liens[id]
		local x = E.liens[id]
		local lignes = {}
		if x then
			local coul = (x.etat == "plein") and T.ok or T.ambre
			table.insert(lignes, { "Transporte " .. x.arrivee .. " sur " .. s.j .. (x.perdu > 0 and ("  (" .. x.perdu .. " perdue en route)") or ""), coul,
				(x.etat == "plein") and "ok" or "manque" })
		end
		table.insert(lignes, { "Longueur " .. lien.L .. "  ·  coût " .. (lien.L * s.j), T.doux, "materiel", petit = true })
		-- seules les actions autorisees sont proposees
		local segments = {}
		for jj = 1, 2 do
			local copie = L.Copier(self.reseau)
			local ok = (jj == s.j) or L.Jauge(self.g, copie, id, jj)
			if ok then table.insert(segments, { "jauge" .. jj, (jj == 1 and "Simple" or "Double") .. " · " .. (lien.L * jj), jj == 1 and "simple" or "double", s.j == jj, nil, "jauge" }) end
		end
		if #segments < 2 then
			local copie = L.Copier(self.reseau)
			local _, code, xx = L.Jauge(self.g, copie, id, (s.j == 1) and 2 or 1)
			local t = self:texteRefus(code, xx, id)
			if t then table.insert(lignes, { "Double impossible : " .. t, T.doux, "info", petit = true }) end
		end
		local boutons = {}
		if not lien.fixe then table.insert(boutons, { "inverser", "Inverser", "inverser", nil, nil, "inverser" })
		else table.insert(lignes, { "Sens imposé (générateur ou phare).", T.doux, "info", petit = true }) end
		table.insert(boutons, { "retirer", "Retirer", "retirer", nil, "rouge", "retirer" })
		return { titre = "CONDUIT", coin = nom(self, s.de) .. " → " .. nom(self, L.Vers(lien, s.de)), lignes = lignes, segments = segments, boutons = boutons }
	end
	-- (7 bis) fiche d'un element choisi, ou survole (souris, curseur de la manette) : role, chiffres utiles, coordonnees
	local i = self.sel or ((not self.fini) and self.survol)
	if i and self.carte.cases[i] and E.noeuds[i] then
		local e, N = self.carte.cases[i], E.noeuds[i]
		local aides = self:aides()
		local etat = Ai.EtatNoeud(e, N)
		local lignes = { { Ai.ROLES[e.t] or "", T.azurp, "7b:" .. Ai.FORMES[e.t].picto, petit = true } }
		if e.t == "P" then
			table.insert(lignes, { "Demande " .. e.d .. "  ·  reçoit " .. N.entree, T.texte, "phare" })
			if N.etat == "ok" then table.insert(lignes, { "Alimenté exactement.", T.ok, "7b:ok" })
			elseif N.etat == "manque" then table.insert(lignes, { "Manque " .. (e.d - N.entree) .. ".", T.ambre, "7b:manque" })
			else table.insert(lignes, { "Surchargé : " .. (N.entree - e.d) .. " de trop.", T.alerte, "7b:surplus" }) end
		elseif e.t == "G" then
			local dispo = e.p - N.demande
			table.insert(lignes, { "Production " .. e.p .. "  ·  engagée " .. N.demande .. "  ·  disponible " .. math.max(dispo, 0), T.texte, "7b:eclair" })
			if N.etat == "trop" then table.insert(lignes, { "Ses conduits demandent " .. N.demande .. " : trop pour " .. e.p .. ".", T.alerte, "7b:surplus" }) end
		else
			table.insert(lignes, { "Ports : " .. N.ports .. " utilisé" .. (N.ports > 1 and "s" or "") .. " sur " .. L.Ports(e) .. " (un conduit par port)", T.texte, "7b:relais" })
			table.insert(lignes, { "Reçoit " .. N.entree .. "  ·  envoie " .. N.sortie, T.texte, "7b:fleche" })
			if e.t == "U" then table.insert(lignes, { "Débit maximum : " .. e.max .. ".", N.surchauffe and T.alerte or T.doux, N.surchauffe and "7b:surplus" or "info", petit = not N.surchauffe }) end
			if (N.fuite or 0) > 0 and not N.surchauffe then table.insert(lignes, { N.fuite .. " à envoyer : cette énergie reste bloquée ici.", T.ambre, "7b:manque" })
			elseif N.etat == "manque" and N.demande > 0 then table.insert(lignes, { "Doit envoyer " .. N.demande .. " : il manque " .. (N.demande - N.entree) .. ".", T.ambre, "7b:manque" }) end
		end
		local cause = aides.cause and etat and etat ~= "ok" and Ai.Cause(e, N)
		if cause then table.insert(lignes, { cause, T.doux, "info", petit = true }) end
		if self.sel == i and not (self.tuto and self.tuto.selectionSeule) then
			table.insert(lignes, { self:verbe() .. " une tour cerclée d'azur, ou glissez jusqu'à elle, pour la relier.", T.doux, "7b:doigt", petit = true })
		end
		local x, y = L.XY(self.carte.n, i)
		table.insert(lignes, 2, { "Colonne " .. string.char(64 + x) .. ", rangée " .. y, T.doux, nil, petit = true })
		return { titre = (NOMS_TYPES[e.t] or "") .. "  " .. nom(self, i), lignes = lignes }
	end
	return nil
end

-- ================= boutons de l'interface =================
function AN:surBouton(n)
	if n == "confirmerOui" or n == "confirmerNon" then
		local c = self.confirmation
		self.confirmation = nil
		self.ui:FermerConfirmation()
		if n == "confirmerOui" and c then
			if c == "quitter" then if self.surQuitter then self.surQuitter() end
			elseif c == "recommencer" then self:envoyerIntention("recommencer") end
		end
		return
	end
	if self.confirmation then return end
	-- (8) tutoriel d'abord (pause, etapes, accueil, final), puis regles et presentations (disponibles partout)
	if self.tuto and self.tuto:SurBouton(n) then return end
	if n == "regles" then Re.Basculer(self); return end
	if n == "reglesFermer" then Re.Fermer(self); return end
	if n == "introCompris" then Re.FermerIntro(self); return end
	if n == "introRegles" then Re.FermerIntro(self); if not Re.Ouvert(self) then Re.Basculer(self) end; return end
	if n == "passer" then self:passer(); return end
	if n == "toujoursPasser" then AN.toujoursPasser = true; self:passer(); return end
	if n == "quitter" then self:demanderConfirmation("quitter"); return end
	if self.fini then return end
	if n == "annuler" then self:envoyerIntention("annuler")
	elseif n == "recommencer" then self:demanderConfirmation("recommencer")
	elseif n == "activer" then self:activer()
	elseif n == "recentrer" then self:recentrer()
	elseif n == "diagnostic" then if self.ui:DiagnosticOuvert() then self:fermerDiagnostic() else self:ouvrirDiagnostic() end
	elseif n == "fermerDiagnostic" then self:fermerDiagnostic()
	elseif n == "poser" then if self.apercu then self:poser(self.apercu.id, self.apercu.depuis) end
	elseif n == "deselectionner" then self:deselectionner()
	elseif n == "apercuJ1" or n == "apercuJ2" then
		self.jaugeApercu = (n == "apercuJ2") and 2 or 1
		if self.apercu then self:montrerApercu(self.apercu.id, self.apercu.depuis) end
	elseif n == "jauge1" or n == "jauge2" then self:actionLien("jauge", (n == "jauge2") and 2 or 1)
	elseif n == "inverser" then self:actionLien("inverser")
	elseif n == "retirer" then self:actionLien("retirer")
	elseif string.sub(n, 1, 4) == "voir" then
		local i = self.diagCibles and self.diagCibles[tonumber(string.sub(n, 5))]
		if i then self:localiser(i) end -- (7 bis) localise la tour concernee
	elseif string.sub(n, 1, 3) == "loc" then self:localiser(tonumber(string.sub(n, 4)))
	elseif n == "legende" then if self.legendeOuverte and self.ui.legendeAuto then
			self.ui.legendeAuto = false; self.legendeForce = true -- repliee automatiquement : le joueur la rouvre
		else
			-- ouverte expres par le joueur : jamais repliee automatiquement ensuite (il la referme quand il veut)
			self.legendeOuverte = not self.legendeOuverte; self.legendeForce = self.legendeOuverte
		end
		self.cleLegende = nil
		self:majAides()
	elseif n == "etatReplier" then
		local def = self.ui.cache.etat
		if def and def.replie then self.etatReplie = false; self.etatForce = (self.etatAuto ~= nil or self.etatMaxL ~= nil) -- le joueur le veut ouvert
		elseif self.etatForce or not self.etatMaxL then self.etatReplie = true; self.etatForce = false
		else self.etatForce = true end -- lignes reduites automatiquement : un appui les affiche toutes
		self:majAides()
	elseif n == "vue" then self:basculerVue()
	elseif string.sub(n, 1, 6) == "aides_" then
		AN.reglageAides = string.sub(n, 7)
		K.son(AN.SONS.selection, 0.2, 1.2)
		self:majElements()
		self:majInterface()
	end
end

function AN:demanderConfirmation(quoi)
	if quoi == "quitter" then
		self.ui:Confirmer("Abandonner la partie ?", "Aucune étoile ni record ne sera accordé pour une partie abandonnée.", "Abandonner", "Continuer")
	else
		self.ui:Confirmer("Recommencer " .. (self.hyper and "la phase" or "le réseau") .. " ?",
			"Le réseau revient à son état de départ. « Annuler » permet encore de revenir en arrière.", "Recommencer", "Continuer")
	end
	self.confirmation = quoi
end

-- ================= phases Hyper et victoire =================
function AN:surPhase(tr)
	local etat = self.etatServeur
	local a
	for _, b in ipairs(etat.bulletin or {}) do if b.phase == tr.phase then a = b end end
	local f = a and TEXTES_AVARIE[a.type]
	local lignes = {}
	if tr.coupes and #tr.coupes > 0 then table.insert(lignes, { pluriel(#tr.coupes, "conduit") .. " coupé" .. (#tr.coupes > 1 and "s" or "") .. " par l'avarie.", T.ambre }) end
	table.insert(lignes, { "Adaptez le réseau : " .. tostring(etat.quota or self.quota or 3) .. " modifications autorisées." })
	self.ui:Banniere("PHASE " .. tr.phase .. " / " .. (etat.phases or 3), f and f(a) or "Avarie", lignes, 2.8)
	K.son(AN.SONS.souffle, 0.3, 1.1)
	if a then self.surbrillanceAvarie = { case = a.case, fin = os.clock() + 7 } end
	-- coherence : la carte de la nouvelle phase doit porter exactement la valeur annoncee
	self.coherence = self.coherence or {}
	if a then
		local carte = AN.CarteDepuisPublique(etat.carte)
		local e = carte.cases[a.case]
		local ok = (a.type == "faille" and e and e.t == "F") or (a.type == "affaibli" and e and e.t == "G" and e.p == a.valeur)
			or ((a.type == "demande" or a.type == "nouveau") and e and e.t == "P" and e.d == a.valeur)
		table.insert(self.coherence, { phase = tr.phase, type = a.type, case = a.coord, ok = ok and true or false })
		if not ok then warn("[AzureNetwork] avarie annoncee differente de la carte (phase " .. tr.phase .. ")") end
	end
	self.zoomVoulu = 1
	self.focus = V(0, 0, 0)
end

-- vague lumineuse qui parcourt le reseau depuis les generateurs, puis les cristaux s'activent
function AN:victoire()
	if self.fini then return end
	self.fini = true
	self:fermerDiagnostic()
	if self.vue then self.vue = false; self:appliquerVue(false) end -- (7 bis) la vague de victoire se voit en entier
	self.glisse, self.survol, self.localisation = nil, nil, nil
	self.sel, self.selLien = nil, nil
	self:effacerApercu()
	local E = self.eval
	local prof = {}
	for i, e in pairs(self.carte.cases) do if e.t == "G" then prof[i] = 0 end end
	for _ = 1, 20 do
		local change = false
		for _, x in pairs(E.liens) do
			if prof[x.de] and (prof[x.vers] == nil or prof[x.vers] > prof[x.de] + 1) then prof[x.vers] = prof[x.de] + 1; change = true end
		end
		if not change then break end
	end
	local pas = 0.2
	for id, c in pairs(self.conduits) do
		local x = E.liens[id]
		Fx.Eclat(c.conduit, ((x and prof[x.de]) or 0) * pas)
	end
	for i, m in pairs(self.monde.elements) do
		local d = (prof[i] or 0) * pas + 0.15
		task.delay(d, function()
			if not m.Parent then return end
			for _, p in ipairs(m:GetDescendants()) do
				if p:IsA("BasePart") and p.Material == Enum.Material.Neon then
					local c0 = p.Color
					p.Color = Color3.fromRGB(235, 248, 255)
					TweenService:Create(p, TweenInfo.new(1.2, Enum.EasingStyle.Quad), { Color = c0:Lerp(Color3.fromRGB(200, 236, 255), 0.4) }):Play()
				end
			end
		end)
	end
	K.son(AN.SONS.victoire, 0.4, 1)
	self:recentrer() -- vue complete (la derniere rangee reste visible au-dessus de la barre)
	local chrono = self.ui.cache.chrono
	if self.tuto then self.tuto:Victoire(); self:majInterface(); return end -- (8) celebration propre au tutoriel
	task.delay(0.45, function()
		if self.detruit then return end
		local l = E.phares.allumes .. " / " .. E.phares.total .. " phares alimentés   ·   matériel " .. E.cout
			.. ((self.diff or 1) >= 3 and chrono and ("   ·   " .. chrono.texte) or "")
		self.ui:Banniere("RÉSEAU RÉTABLI", self.hyper and "Les trois phases sont rétablies." or "Toute la demande est servie.", { { l } })
	end)
	self:majInterface()
end

-- ================= pointage (souris, toucher) : plan du plateau, sans lancer de rayon =================
-- (7 bis, K-30) pos = position d'une entree (InputObject.Position, repere de l'ecran SOUS la barre Roblox) :
-- ScreenPointToRay utilise ce repere (ViewportPointToRay attendait le repere de la fenetre entiere : decalage de la
-- hauteur de la barre, 58 pixels dans Studio).
function AN:pointPlateau(pos)
	local cam = workspace.CurrentCamera
	local rayon = cam:ScreenPointToRay(pos.X, pos.Y)
	local y0 = Wm.ORIGINE.Y + 0.5
	if math.abs(rayon.Direction.Y) < 1e-4 then return nil end
	local t = (y0 - rayon.Origin.Y) / rayon.Direction.Y
	if t < 0 then return nil end
	return rayon.Origin + rayon.Direction * t
end

function AN:caseSous(pos)
	local p = self.carte and self:pointPlateau(pos)
	if not p then return nil end
	local n, S = self.carte.n, Wm.S
	local x = math.floor((p.X - Wm.ORIGINE.X) / S + (n + 1) / 2 + 0.5)
	local y = math.floor((p.Z - Wm.ORIGINE.Z) / S + (n + 1) / 2 + 0.5)
	if x < 1 or x > n or y < 1 or y > n then return nil, p end
	local i = L.Index(n, x, y)
	if (Wm.Point(self.monde, i) - V(p.X, Wm.ORIGINE.Y, p.Z)).Magnitude > S * 0.42 then return nil, p end
	return i, p
end

function AN:conduitSous(p)
	if not p then return nil end
	local meilleur, dMin = nil, 1.1
	for id in pairs(self.reseau or {}) do
		local lien = self.g.liens[id]
		local a, b = Wm.Point(self.monde, lien.a), Wm.Point(self.monde, lien.b)
		local ab = V(b.X - a.X, 0, b.Z - a.Z)
		local t = math.clamp(((p.X - a.X) * ab.X + (p.Z - a.Z) * ab.Z) / ab:Dot(ab), 0, 1)
		local q = a + ab * t
		local d = (V(p.X, 0, p.Z) - V(q.X, 0, q.Z)).Magnitude
		if d < dMin then meilleur, dMin = id, d end
	end
	return meilleur
end

-- (8 finalisation, 15/12/2026, K-32 / B-59) conduits courts : choix en 3D, d'apres le trace REELLEMENT dessine.
-- Les silhouettes des tours (Aides.NoeudSous) sont des disques vus de face : elles debordent sur l'espace entre deux
-- tours voisines et couvraient entierement un conduit d'une case. Ici, le rayon du pointeur est compare au segment
-- visible du conduit (memes mesures que Flux.Conduit : retrait au bord des socles, hauteur, largeur des brins).
-- Le conduit n'est retenu que s'il est vraiment visible a cet endroit : ni cache par le volume d'une tour placee
-- devant lui, ni sous la pastille d'une tour. Aucune regle du jeu ne change : seul le choix de l'element vise change.
AN.TOL_CONDUIT = 7            -- pixels au-dela du bord dessine d'un conduit (souris) ; au toucher : 12
AN.TOL_CONDUIT_TACTILE = 12

-- rayon (en studs) du volume d'une tour a la hauteur y au-dessus de son point d'ancrage (profil des echantillons, sans le badge)
local function rayonTour(t, y)
	local h = Ai.HAUT[t]
	if not h or y < 0 or y > h then return nil end
	local pts = Ai.Echantillons(t)
	if y <= pts[1][1] then return pts[1][2] end
	for k = 1, 4 do
		local a, b = pts[k], pts[k + 1]
		if y <= b[1] then return a[2] + (b[2] - a[2]) * (y - a[1]) / math.max(b[1] - a[1], 1e-3) end
	end
	return pts[5][2]
end

-- le rayon (origine O, direction unitaire D) traverse-t-il une tour avant d'atteindre la distance tMax ?
function AN:rayonMasque(O, D, tMax)
	if D.Y > -1e-4 then return false end
	for i, e in pairs(self.carte.cases) do
		local h = L.NOEUD[e.t] and Ai.HAUT[e.t]
		if h then
			local base = Wm.Point(self.monde, i)
			local t1 = math.max((base.Y + h - O.Y) / D.Y, 0)
			local t0 = math.min((base.Y - O.Y) / D.Y, tMax - 0.05)
			if t0 > t1 then
				for k = 0, 10 do
					local q = O + D * (t1 + (t0 - t1) * k / 10)
					local r = rayonTour(e.t, q.Y - base.Y)
					if r and (Vector2.new(q.X - base.X, q.Z - base.Z)).Magnitude <= r then return true end
				end
			end
		end
	end
	return false
end

-- le pointeur est-il sur la pastille (badge) d'une tour ? (rectangle reellement affiche : forme + valeur, + etat si visible)
function AN:surBadge(cam, pos)
	for _, bd in pairs(self.badges or {}) do
		local b = bd.b
		if b and b.Enabled and b.Adornee and b.Parent then
			local p = cam:WorldToScreenPoint(b.Adornee.WorldPosition)
			if p.Z > 0 then
				local w, h = b.Size.X.Offset, b.Size.Y.Offset
				local bas = (bd.tag and bd.tag.Visible) and 0.5 or 0.12
				if pos.X >= p.X - w * 0.5 and pos.X <= p.X + w * 0.47 and pos.Y >= p.Y - h * 0.5 and pos.Y <= p.Y + h * bas then return true end
			end
		end
	end
	return false
end

-- conduit pose vise par le pointeur : renvoie id, ecart (pixels hors du trace dessine ; <= 0 = sur le trace)
function AN:conduitVise(pos)
	if not self.reseau or not next(self.reseau) or not self.monde or not self.g then return nil end
	local cam = workspace.CurrentCamera
	local rayon = cam:ScreenPointToRay(pos.X, pos.Y)
	local O, D = rayon.Origin, rayon.Direction.Unit
	local regard = cam.CFrame.LookVector
	local focale = (cam.ViewportSize.Y / 2) / math.tan(math.rad(cam.FieldOfView / 2))
	local tol = (self.appareil == "tactile") and AN.TOL_CONDUIT_TACTILE or AN.TOL_CONDUIT
	local candidats = {}
	for id, s in pairs(self.reseau) do
		local lien = self.g.liens[id]
		if lien then
			local pa, pb = Wm.Point(self.monde, lien.a), Wm.Point(self.monde, lien.b)
			local dir = (pb - pa).Unit
			local h = (math.abs(dir.X) > 0.5) and Fx.H_HORIZONTAL or Fx.H_VERTICAL
			local A0 = pa + dir * Fx.RETRAIT + V(0, h, 0)
			local B0 = pb - dir * Fx.RETRAIT + V(0, h, 0)
			local L0 = (B0 - A0).Magnitude
			local w = (B0 - A0) / L0
			local r = O - A0
			local b, d, e = D:Dot(w), D:Dot(r), w:Dot(r)
			local den = 1 - b * b
			if den > 1e-6 then
				local t = (b * e - d) / den
				local u = e + b * t
				-- point le plus proche a l'interieur du trace (pas au-dela des extremites : celles-ci touchent les socles)
				if t > 0 and u >= 0 and u <= L0 then
					local prof = t * D:Dot(regard)
					if prof > 0.1 then
						local px = ((O + D * t) - (A0 + w * u)).Magnitude * focale / prof
						local demi = ((s.j == 2) and 0.6 or 0.32) * focale / prof
						local ecart = px - demi
						if ecart <= tol then table.insert(candidats, { id, ecart, t }) end
					end
				end
				-- chiffre du conduit (au milieu, 0,7 stud plus haut) : il fait partie du conduit
				local m = cam:WorldToScreenPoint((A0 + B0) / 2 + V(0, 0.7, 0))
				if m.Z > 0 and math.abs(pos.X - m.X) <= 12 + tol * 0.5 and math.abs(pos.Y - m.Y) <= 11 + tol * 0.5 then
					table.insert(candidats, { id, 0, (((A0 + B0) / 2 + V(0, 0.7, 0)) - O):Dot(D) })
				end
			end
		end
	end
	if #candidats == 0 then return nil end
	if self:surBadge(cam, pos) then return nil end
	table.sort(candidats, function(x, y) return x[2] < y[2] end)
	for _, c in ipairs(candidats) do
		if not self:rayonMasque(O, D, c[3]) then return c[1], c[2] end
	end
	return nil
end

-- (7 bis) element vise : d'abord la silhouette ENTIERE des tours (socle, corps, cristal, badge), puis la case au sol
-- (echangeurs, failles). Meme fonction pour le survol, le clic, le toucher et le glissement.
-- (8 finalisation, K-32) 3e valeur : id d'un conduit pose, quand il est vise la ou une tour l'aurait emporte a tort :
-- pointeur sur le trace visible du conduit (ou dans sa marge, si le pointeur n'est pas dans la silhouette de la tour).
-- sansConduit = true pendant un glissement (on y cherche une tour de destination).
function AN:elementSous(pos, sansConduit)
	if not self.carte or not self.monde or not pos then return nil end
	local tol = (self.appareil == "tactile") and 22 or AN.TOLERANCE
	local i, coeur = Ai.NoeudSous(workspace.CurrentCamera, self.monde, self.carte, Wm, pos, tol)
	if i then
		if not sansConduit then
			local id, ecart = self:conduitVise(pos)
			if id and (not coeur or ecart <= 0) then return nil, self:pointPlateau(pos), id end
		end
		return i, self:pointPlateau(pos)
	end
	return self:caseSous(pos)
end

function AN:appuiEcran(pos)
	if not self.monde or self.confirmation then return end
	if not self:pret() then if self.transition then self:passer() end; return end
	self.derniereAction = os.clock()
	self.rappelTexte = nil
	local i, p, idVise = self:elementSous(pos)
	if self.journal then table.insert(self.journal, { math.floor(pos.X + 0.5), math.floor(pos.Y + 0.5), i or 0 }) end -- tests Studio
	if i and self.carte.cases[i] then self:selectionner(i); self.curseur = i; return end
	local id = idVise or self:conduitSous(p)
	if id then self.sel = nil; self:choisirLien(id); return end
	self:deselectionner() -- appui dans le vide : deselection simple
end

-- apercu au survol (souris) ou sous le curseur (manette, fleches) ; (7 bis) survol memorise pour le contour et la fiche
function AN:majSurvol()
	if self.fini or not self:pret() or not self.carte then
		if self.survol then self.survol = nil; self:majReperes() end
		return
	end
	local i
	if self.glisse and self.glisse.actif then i = self.glisse.cible
	elseif self.appareil == "clavier" and not self.curseurClavier and self.souris then i = self:elementSous(self.souris)
	elseif self.appareil ~= "tactile" then i = self.curseur end
	local e = i and self.carte.cases[i]
	local survol = (e and L.NOEUD[e.t]) and i or nil
	if survol ~= self.survol then
		self.survol = survol
		self:majReperes()
		if not self.sel and not self.selLien then self.ui:Fiche(self:definitionFiche()) end
	end
	if not self.sel or (self.tuto and self.tuto.selectionSeule) then return end
	local id = i and i ~= self.sel and L.Lien(self.g, self.sel, i)
	if id and not self.reseau[id] then self:montrerApercu(id, self.sel)
	elseif self.apercu and self.appareil ~= "tactile" then self:effacerApercu(); self:majInterface() end
end

-- ================= camera : cadrage adapte a l'ecran, zoom limite, recentrage, transition =================
function AN:recentrer()
	self.zoomVoulu = 1
	self.focus = V(0, 0, 0)
end

function AN:zoomer(delta)
	self.zoomVoulu = math.clamp(self.zoomVoulu - delta, AN.ZOOM_MIN, 1)
end

-- Cadrage pour un ecran donne : la camera garde la vue de lecture validee (Monde.Cadrage, sous le plafond de
-- l'Observatoire) ; plus petit champ de vision (50 a 64 degres) qui fait tenir la grille et les pastilles dans la zone
-- laissee libre par l'interface (marges), puis recentrage vertical et horizontal.
function AN.CalculerCadrage(monde, vp, marges)
	marges = marges or { haut = AN.MARGE_HAUT, bas = AN.MARGE_BAS, gauche = 0.03, droite = 0.03 }
	local base, fov = Wm.Cadrage(monde)
	local O, n = monde.origine, monde.n
	local cible = O + V(0, -1, 1.2)
	local pos0 = base.Position
	local plafond = O.Y - 13.8 + 64 - 4
	local pts = {}
	-- grille, pastilles hautes, bord avant des socles, lettres A..G (0,62 case sous la rangee n) et chiffres (0,62 case a gauche)
	for _, c in ipairs({ { 1, 1, 6.2 }, { n, 1, 6.2 }, { 1, 1, 0 }, { n, 1, 0 }, { 1, n, 0 }, { n, n, 0 }, { 1, n, 4 }, { n, n, 4 },
		{ 1, n + 0.82, 0 }, { n, n + 0.82, 0 }, { 0.3, 1, 0 }, { 0.3, n, 0 } }) do
		table.insert(pts, O + V((c[1] - (n + 1) / 2) * Wm.S, c[3], (c[2] - (n + 1) / 2) * Wm.S))
	end
	local aspect = vp.X / vp.Y
	local fovMax = (vp.Y < 400) and 76 or 64 -- tres petits ecrans : un peu plus large plutot qu'un repere sous un panneau
	if marges.fovMax then fovMax = math.max(fovMax, marges.fovMax) end -- (8) tutoriel : carte a gauche et diagnostic a droite
	local haut, bas = marges.haut + 0.015, 1 - marges.bas - 0.015
	local gauche, droite = marges.gauche + 0.01, 1 - marges.droite - 0.01
	local centreV, centreH = (haut + bas) / 2, (gauche + droite) / 2
	local decV, decH = 0, 0
	local function boite(f)
		local tanV = math.tan(math.rad(f / 2))
		local cf = CFrame.lookAt(pos0, cible)
		cf = cf + cf.UpVector * decV + cf.RightVector * decH
		local y0, y1, x0, x1, prof = 1, 0, 1, 0, 0
		for _, p in ipairs(pts) do
			local lp = cf:PointToObjectSpace(p)
			local sy = 0.5 - (lp.Y / -lp.Z) / tanV * 0.5
			local sx = 0.5 + (lp.X / -lp.Z) / (tanV * aspect) * 0.5
			y0, y1, x0, x1 = math.min(y0, sy), math.max(y1, sy), math.min(x0, sx), math.max(x1, sx)
			prof += -lp.Z / #pts
		end
		return y0, y1, x0, x1, prof, tanV
	end
	for _ = 1, 40 do
		local y0, y1, x0, x1, prof, tanV = boite(fov)
		decV -= ((y0 + y1) / 2 - centreV) * 2 * tanV * prof
		decV = math.min(decV, plafond - pos0.Y)
		decH += ((x0 + x1) / 2 - centreH) * 2 * tanV * aspect * prof
		y0, y1, x0, x1 = boite(fov)
		if (y1 - y0) <= (bas - haut) and (x1 - x0) <= (droite - gauche) then break end
		-- au champ maximal : on continue seulement a recentrer (sans s'arreter avant d'etre centre)
		if fov < fovMax then fov = math.min(fovMax, fov + 1) end
	end
	local cf = CFrame.lookAt(pos0, cible)
	local d = cf.UpVector * decV + cf.RightVector * decH
	return { pos = pos0 + d, cible = cible + d, fov = fov }
end

function AN:majCamera(dt)
	if self.detruit or not self.monde then return end
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	local vp = cam.ViewportSize
	if vp.X < 10 then return end
	local m = self.marges or {}
	local cle = math.floor(vp.X) .. "x" .. math.floor(vp.Y) .. "@" .. self.monde.n .. ":" .. tostring(m.haut) .. tostring(m.gauche) .. tostring(m.droite) .. tostring(m.bas)
	if not self.cadre or self.cadre.cle ~= cle then
		self.cadre = AN.CalculerCadrage(self.monde, vp, self.marges)
		self.cadre.cle = cle
		self:majBadges()
	end
	local fov = self.cadre.fov
	local O = self.monde.origine
	self.zoom += (self.zoomVoulu - self.zoom) * (1 - math.exp(-8 * (dt or 0.016)))
	local focusVoulu = V(0, 0, 0)
	local i = self.sel or self.curseur
	if self.zoomVoulu < 0.999 and i then
		local p = Wm.Point(self.monde, i) - O
		focusVoulu = V(p.X, 0, p.Z) * ((1 - self.zoom) / (1 - AN.ZOOM_MIN)) * 0.7
	end
	self.focus = self.focus:Lerp(focusVoulu, 1 - math.exp(-6 * (dt or 0.016)))
	local cible = self.cadre.cible + self.focus
	local pos = cible + (self.cadre.pos - self.cadre.cible) * self.zoom
	local voulu = CFrame.lookAt(pos, cible)
	local tr = self.transition
	if tr then
		-- transition d'entree : arc descendant autour de la table, de l'Observatoire vers la vue de jeu
		local a = math.clamp((os.clock() - tr.t0) / math.max(tr.duree, 0.01), 0, 1)
		local e = 1 - (1 - a) ^ 3
		local depuis = cible + CFrame.Angles(0, math.rad(-38), 0):VectorToWorldSpace((pos - cible) * 1.55) + V(0, 9, 0)
		voulu = CFrame.lookAt(depuis:Lerp(pos, e), cible)
		self.camCF = voulu
		if a >= 1 and heure() >= (self.depart or 0) and not self.passerEnAttente then self:finTransition() end
	end
	self.camCF = self.camCF and self.camCF:Lerp(voulu, math.clamp((dt or 0.016) * 7, 0, 1)) or voulu
	cam.CFrame = self.camCF
	cam.FieldOfView = fov
end

function AN:majChrono()
	if not self.etatServeur or (self.diff or 1) < 3 then return end
	local now = heure()
	if self.hyper then
		local restant
		if now < (self.depart or 0) or self.transition then restant = self.limite or 720
		else
			local base = self.restantRecu or self.limite or 720
			restant = base - math.max(0, now - math.max(self.depart or 0, self.recuServeur or now))
		end
		if self.fini then restant = self.restantFige or restant else self.restantFige = restant end
		restant = math.max(0, restant)
		local alerte = restant < 120
		self.ui:MajChrono(mmss(restant), alerte, alerte and "temps restant · faible" or "temps restant")
		-- avertissement discret : un son doux a 60 s et a 30 s, une pulsation chaque seconde sous 30 s
		local s = math.floor(restant)
		if not self.fini and s ~= self.derniereSeconde then
			self.derniereSeconde = s
			if s == 60 or s == 30 then K.son(AN.SONS.pose, 0.12, 0.7); self.signaux = (self.signaux or "") .. s .. " " end
			if s < 30 then self.ui:PulsChrono(); self.pulsations = (self.pulsations or 0) + 1 end
		end
	else
		local ecoule = math.max(0, now - (self.depart or now))
		if self.fini then ecoule = self.ecouleFige or ecoule else self.ecouleFige = ecoule end
		self.ui:MajChrono(mmss(ecoule), false, "temps écoulé")
	end
end

function AN:boucle(dt)
	if self.detruit then return end
	self:majCamera(dt)
	self.tLent = (self.tLent or 0) + (dt or 0)
	if self.tLent > 0.1 then
		self.tLent = 0
		self:majChrono()
		self:majSurvol()
		if self.attente[1] and os.clock() - self.attente[1].t > 2 then self:reconstruire() end
		if self.surbrillanceAvarie and os.clock() > self.surbrillanceAvarie.fin then self.surbrillanceAvarie = nil; self:majReperes() end
		if self.localisation and os.clock() > self.localisation.fin then self.localisation = nil; self:majReperes() end
		self.tEtat = (self.tEtat or 0) + 1
		if self.tEtat >= 3 then self.tEtat = 0; self:ajusterEtat() end
		-- (7 bis) rappel doux (conseils : Normal seulement) apres un moment sans action : un fait, jamais la solution
		local delai = (CFG.AIDES and CFG.AIDES.RAPPEL) or 60
		if not self.rappelTexte and self.eval and not self.eval.valide and not self.fini and self:pret() and not self.sel
			and os.clock() - (self.derniereAction or 0) > delai and self:aides().conseils then
			local l = Ai.LignesEtat(self.carte, self.g, self.eval, "phrases", function(i) return nom(self, i) end)[1]
			if l then self.rappelTexte = "Point à regarder : " .. l[1] .. "."; self:majInterface() end
		end
		-- (8) tutoriel ; presentations des mecaniques avancees (une fois la partie commencee, jamais dans le tutoriel)
		if self.tuto then self.tuto:Maj()
		else
			if not self.introFaite and self.etatServeur and self:pret() then self.introFaite = true; Re.Intro(self) end
			Re.Maj(self)
		end
		if self.detruit then return end
	end
	if self.tuto then self.tuto:Image() end
	-- (7 bis) destinations compatibles : contour qui respire (calcul leger, a chaque image)
	local C3 = self.contours
	if C3 and self.sel then
		local a = 0.2 + 0.3 * (0.5 + 0.5 * math.sin(os.clock() * 4.2))
		for _, h in ipairs(C3.cibles) do if h.Enabled then h.OutlineTransparency = a end end
	end
	self.tGuis = (self.tGuis or 0) + (dt or 0)
	if self.tGuis > 0.25 then self.tGuis = 0; self:masquerAutresInterfaces() end
end

-- ================= commandes =================
-- Touches et manette : Input Action System (contexte cree a l'ouverture, detruit a la fermeture).
-- Pointage (souris, toucher), molette et pincement : UserInputService, en respectant gameProcessed.
-- Echap et Tab sont reserves par Roblox : diagnostic sur F (D-56), confirmation annulee par Retour arriere / B.
local KC = Enum.KeyCode
local TOUCHES = {
	Annuler = { { KC.Z, KC.LeftControl }, { KC.ButtonL1 } },
	Activer = { { KC.Return }, { KC.KeypadEnter }, { KC.ButtonR1 } },
	Recommencer = { { KC.R } },
	Jauge = { { KC.D }, { KC.ButtonX } },
	Inverser = { { KC.I }, { KC.ButtonY } },
	Retirer = { { KC.Delete }, { KC.ButtonR3 } },
	Recentrer = { { KC.C }, { KC.ButtonL3 } },
	Diagnostic = { { KC.F }, { KC.ButtonSelect } },
	Deselectionner = { { KC.Backspace }, { KC.ButtonB } },
	Choisir = { { KC.ButtonA }, { KC.Space } },
	Quitter = { { KC.Q } },
	ZoomPlus = { { KC.ButtonR2 }, { KC.Equals }, { KC.KeypadPlus } },
	ZoomMoins = { { KC.ButtonL2 }, { KC.Minus }, { KC.KeypadMinus } },
	CurseurHaut = { { KC.DPadUp }, { KC.Up } },
	CurseurBas = { { KC.DPadDown }, { KC.Down } },
	CurseurGauche = { { KC.DPadLeft }, { KC.Left } },
	CurseurDroite = { { KC.DPadRight }, { KC.Right } },
	-- (7 bis) touches libres (ni Tab, ni clic droit, ni LB, RB, Y) : legende et vue energie
	Legende = { { KC.L } },
	VueEnergie = { { KC.V } },
	-- (8) touches libres : regles completes (dans l'etape 6 du tutoriel : indice) et "passer l'etape" du tutoriel
	Aide = { { KC.H } },
	PasserEtape = { { KC.P } },
}
AN.TOUCHES = TOUCHES

function AN:deplacerCurseur(dx, dy)
	if not self.carte then return end
	self.curseurClavier = true
	local n = self.carte.n
	-- (7 bis) curseur aimante : un element est choisi -> la fleche va droit a la destination compatible dans ce sens
	if self.sel then
		local d = (dy < 0 and 1) or (dx > 0 and 2) or (dy > 0 and 3) or 4
		local id = self.g.parNoeud[self.sel] and self.g.parNoeud[self.sel][d]
		local cible = id and self:destinationsCompatibles()[L.Vers(self.g.liens[id], self.sel)] and L.Vers(self.g.liens[id], self.sel)
		if cible and cible ~= self.curseur then self.curseur = cible; self:majReperes(); return end
	end
	local x, y = L.XY(n, self.curseur or self:premierNoeud())
	for _ = 1, n do
		x, y = x + dx, y + dy
		if x < 1 or x > n or y < 1 or y > n then return end
		local i = L.Index(n, x, y)
		local e = self.carte.cases[i]
		if e and L.NOEUD[e.t] then self.curseur = i; self:majReperes(); return end
	end
end

-- reponse commune a chaque commande (confirmation et transition d'abord)
function AN:commande(nomCmd)
	if self.detruit then return end
	-- (8) regles ouvertes : Retour arriere / B les referme ; puis le tutoriel ; H ouvre ou ferme les regles
	if nomCmd == "Deselectionner" and Re.Ouvert(self) and not self.confirmation then Re.Fermer(self); return end
	if self.tuto and not self.confirmation then
		if self.tuto:Commande(nomCmd) then return end
	end
	if nomCmd == "Aide" then if not self.confirmation then self:surBouton("regles") end; return end
	if nomCmd == "PasserEtape" then return end
	if self.confirmation then
		if nomCmd == "Activer" or nomCmd == "Choisir" then self:surBouton("confirmerOui")
		elseif nomCmd == "Deselectionner" then self:surBouton("confirmerNon") end
		return
	end
	if self.transition then
		if nomCmd == "Activer" or nomCmd == "Choisir" then self:passer() end
		if nomCmd == "Quitter" then self:surBouton("quitter") end
		return
	end
	if nomCmd == "Quitter" then self:surBouton("quitter"); return end
	if self.fini then return end
	if nomCmd == "Legende" then self:surBouton("legende"); return end
	if nomCmd == "VueEnergie" then self:surBouton("vue"); return end
	if nomCmd == "Annuler" then self:envoyerIntention("annuler")
	elseif nomCmd == "Activer" then self:activer()
	elseif nomCmd == "Recommencer" then self:surBouton("recommencer")
	elseif nomCmd == "Jauge" then
		if self.apercu then self.jaugeApercu = (self.jaugeApercu == 2) and 1 or 2; self:montrerApercu(self.apercu.id, self.apercu.depuis)
		else self:actionLien("jauge") end
	elseif nomCmd == "Inverser" then
		if self.selLien then self:actionLien("inverser")
		elseif self.appareil == "manette" then self:surBouton("recommencer") end
	elseif nomCmd == "Retirer" then self:actionLien("retirer")
	elseif nomCmd == "Recentrer" then self:recentrer()
	elseif nomCmd == "Diagnostic" then self:surBouton("diagnostic")
	elseif nomCmd == "Deselectionner" then
		if self.ui:DiagnosticOuvert() then self:fermerDiagnostic()
		elseif self.sel or self.selLien or self.apercu then self:deselectionner()
		elseif self.appareil == "manette" then self:surBouton("quitter") end
	elseif nomCmd == "Choisir" then
		if self.curseur then
			if self.apercu and self.appareil ~= "tactile" and L.Vers(self.g.liens[self.apercu.id], self.apercu.de) == self.curseur then self:poser(self.apercu.id, self.apercu.depuis)
			else self:selectionner(self.curseur) end
		end
	elseif nomCmd == "ZoomPlus" then self:zoomer(0.14)
	elseif nomCmd == "ZoomMoins" then self:zoomer(-0.14)
	elseif nomCmd == "CurseurHaut" then self:deplacerCurseur(0, -1)
	elseif nomCmd == "CurseurBas" then self:deplacerCurseur(0, 1)
	elseif nomCmd == "CurseurGauche" then self:deplacerCurseur(-1, 0)
	elseif nomCmd == "CurseurDroite" then self:deplacerCurseur(1, 0) end
end

function AN:brancherEntrees()
	local ctx = Instance.new("InputContext")
	ctx.Name = "AzureNetworkCommandes"
	ctx.Priority = 2500
	ctx.Sink = false
	self.actions = {}
	self.actionRecue = {}
	for nomA, liste in pairs(TOUCHES) do
		local a = Instance.new("InputAction")
		a.Name = nomA
		a.Type = Enum.InputActionType.Bool
		for k, t in ipairs(liste) do
			local b = Instance.new("InputBinding")
			b.Name = "Touche" .. k
			b.KeyCode = t[1]
			if t[2] then b.PrimaryModifier = t[2] end
			b.Parent = a
		end
		a.Parent = ctx
		self.actions[nomA] = a
		table.insert(self.connexions, a.Pressed:Connect(function()
			-- une saisie de texte (chat) ne declenche rien
			if UIS:GetFocusedTextBox() then return end
			self.actionRecue[nomA] = os.clock()
			self:commande(nomA)
		end))
	end
	ctx.Parent = Players.LocalPlayer:WaitForChild("PlayerScripts")
	self.contexte = ctx
	-- (8, B-39) le client commun fige le personnage pendant tout l'ecran de jeu (ContextActionService "APBloque",
	-- priorite 2999 : W A S D Z Q, fleches, Espace, joystick gauche, A). Ces touches sont alors "traitees" et n'atteignent
	-- jamais les actions ci-dessus : D (jauge), Ctrl+Z (annuler), Q (quitter), Espace et A (choisir), fleches (curseur).
	-- Repli : ces seules touches, marquees traitees, declenchent ici la meme commande (jamais pendant une saisie de texte).
	-- Quand elles ne sont pas bloquees, l'action ci-dessus les recoit et ce repli ne fait rien (gp = false) : pas de doublon.
	local BLOQUEES = { [KC.W] = true, [KC.A] = true, [KC.S] = true, [KC.D] = true, [KC.Z] = true, [KC.Q] = true, [KC.Up] = true, [KC.Down] = true,
		[KC.Left] = true, [KC.Right] = true, [KC.Space] = true, [KC.ButtonA] = true }
	local parTouche = {}
	for nomA, liste in pairs(TOUCHES) do
		for _, t in ipairs(liste) do
			if BLOQUEES[t[1]] then parTouche[t[1]] = parTouche[t[1]] or {}; table.insert(parTouche[t[1]], { nomA, t[2] }) end
		end
	end
	self.toucheRepli = 0
	table.insert(self.connexions, UIS.InputBegan:Connect(function(io, gp)
		if not gp or self.detruit or UIS:GetFocusedTextBox() then return end
		local l = parTouche[io.KeyCode]
		if not l then return end
		-- manette : A sur un bouton d'interface selectionne reste au bouton
		if io.KeyCode == KC.ButtonA and game:GetService("GuiService").SelectedObject then return end
		local t0 = os.clock()
		for _, b in ipairs(l) do
			local mod = b[2]
			local ok = (mod == nil) or UIS:IsKeyDown(mod) or (mod == KC.LeftControl and UIS:IsKeyDown(KC.RightControl))
			if ok then
				-- l'action peut aussi l'avoir recue (touche non bloquee) : on attend 50 ms pour ne jamais doubler
				task.delay(0.05, function()
					if self.detruit or (self.actionRecue[b[1]] or 0) >= t0 - 0.05 then return end
					self.toucheRepli += 1
					self:commande(b[1])
				end)
				return
			end
		end
	end))
	table.insert(self.connexions, UIS.InputBegan:Connect(function(io, gp)
		if gp or self.detruit then return end
		if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
			local pos = Vector2.new(io.Position.X, io.Position.Y)
			self.appui = { pos = pos, t = os.clock(), entree = io }
			-- (7 bis) un appui sur une tour peut devenir un glissement vers une destination
			if self:pret() and not self.confirmation and not self.fini and not (self.tuto and self.tuto.selectionSeule) then
				local i = self:elementSous(pos)
				local e = i and self.carte.cases[i]
				if e and L.NOEUD[e.t] then self.glisse = { source = i, pos = pos, actif = false, entree = io } end
			end
		elseif io.UserInputType == Enum.UserInputType.MouseButton2 then
			if not self.confirmation then self:annulerGlisse(); self:deselectionner() end
		end
	end))
	table.insert(self.connexions, UIS.InputEnded:Connect(function(io)
		if self.detruit or not self.appui then return end
		if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
			local a = self.appui
			self.appui = nil
			local fin = Vector2.new(io.Position.X, io.Position.Y)
			if self.glisse and self.glisse.actif then self:finGlisse(fin); return end
			self.glisse = nil
			if not self.pincement and (fin - a.pos).Magnitude < 14 and os.clock() - a.t < 0.6 then
				self.curseurClavier = false
				self:appuiEcran(a.pos)
			end
		end
	end))
	table.insert(self.connexions, UIS.InputChanged:Connect(function(io, gp)
		if self.detruit then return end
		if io.UserInputType == Enum.UserInputType.MouseMovement or io.UserInputType == Enum.UserInputType.Touch then
			local pos = Vector2.new(io.Position.X, io.Position.Y)
			if io.UserInputType == Enum.UserInputType.MouseMovement then self.souris = pos; self.curseurClavier = false end
			if self.glisse and (io.UserInputType == Enum.UserInputType.MouseMovement or io == self.glisse.entree) then self:suivreGlisse(pos) end
			if io.UserInputType == Enum.UserInputType.MouseMovement then return end
		end
		if gp then return end
		if io.UserInputType == Enum.UserInputType.MouseWheel then self:zoomer(io.Position.Z * 0.07) end
	end))
	table.insert(self.connexions, UIS.TouchPinch:Connect(function(_, echelle, _, etat, gp)
		if gp or self.detruit then return end
		if etat == Enum.UserInputState.Begin then self.pincement = true; self.zoomPincement = self.zoomVoulu; self:annulerGlisse()
		elseif etat == Enum.UserInputState.Change and self.zoomPincement then
			self.zoomVoulu = math.clamp(self.zoomPincement / math.max(0.2, echelle), AN.ZOOM_MIN, 1)
		else self.pincement = false; self.zoomPincement = nil end
	end))
end

-- ================= tutoriel (etape 8) =================
-- Contrat du client commun (TUTORIEL_PROPRE) : e.passer = true pour arreter ; rappel(passe) une seule fois a la fin.
-- Le tutoriel joue LOCALEMENT (module Tutoriel, serveur simule) : aucune intention n'est envoyee au serveur de jeu.
-- Si l'ecran est ferme pendant le tutoriel (joueur eloigne), le moteur est detruit et le rappel n'est jamais appele.
function AN:LancerTutoriel(e, rappel)
	if self.detruit then return end
	self.tuto = Tu.new(self, e, rappel)
	self.diff = 1
	self.intervalleMin = 0.05
	self.depart = heure() - 1
	self.envoyer = function(d) if self.tuto and not self.detruit then self.tuto:Serveur(d) end end
	self.ui:Difficulte("TUTORIEL  ·  sans enjeu")
	self:cacherQuitter()
	task.defer(function()
		if self.detruit then return end
		local o = AN.ouverture
		AN.ouverture = nil
		local premier = o ~= nil and (os.clock() - o.t) < 3 and not o.tuto
		self:cacherQuitter()
		self.tuto:Demarrer(premier)
		self:majInterface()
	end)
	task.delay(0.25, function() if not self.detruit then self:cacherQuitter() end end)
	-- ~~(8, B-54) signal "profil" toutes les 45 s pour tenir le menu ouvert~~ retire le 15/12/2026 (D-66) : le serveur
	-- garde la borne en mode "tutoriel" (CONFIG.TUTO_INACTIF / TUTO_MAX), avec ses propres delais (client commun).
end

-- (15/12/2026, D-66) panneau "Toutes les regles" hors partie, pour le bouton RÈGLES du menu commun (CONFIG.BOUTON_REGLES).
-- Affichage seulement ; renvoie { cadre, bouton, Fermer, Defiler }.
function AN.AfficherRegles(parent, appareil, fermer)
	return Re.Autonome(parent, appareil, fermer)
end

-- ================= fin =================
function AN:Arreter() self.fini = true end

function AN:Detruire()
	if self.detruit then return end
	self.detruit = true
	if self.tuto then pcall(self.tuto.Detruire, self.tuto) end -- (8) jetons invalides : aucun rappel tardif
	self.regles, self.intro = nil, nil
	if self.connexion then self.connexion:Disconnect() end
	for _, c in ipairs(self.connexions) do c:Disconnect() end
	if self.contexte then self.contexte:Destroy() end
	self:effacerApercu()
	-- (7 bis) vue energie (correction de couleur sur la camera) et glissement en cours ; badges et contours partent avec le monde
	if self.correction then self.correction:Destroy(); self.correction = nil end
	self.glisse, self.vue = nil, nil
	for _, c in pairs(self.conduits or {}) do pcall(Fx.Effacer, c.conduit) end
	if self.monde then Wm.Detruire(self.monde) end
	if self.ui then self.ui:Detruire() end
	if self.scene then self.scene:Destroy() end
	if self.modal then self.modal:Destroy() end
	for _, o in ipairs(self.masques or {}) do if o.Parent then o.Visible = true end end
	for _, g in ipairs(self.guisCoupes or {}) do if g.Parent then g.Enabled = true end end
	for _, e in ipairs(self.effetsCoupes or {}) do if e.Parent then e.Enabled = true end end
	local cam = workspace.CurrentCamera
	cam.FieldOfView = self.camAvant and self.camAvant.fov or 70
	cam.CameraType = Enum.CameraType.Custom
	GuiService.SelectedObject = nil
	if AN._actif == self then AN._actif = nil end
	for _, delai in ipairs({ 0.3, 1.5 }) do
		task.delay(delai, function()
			if AN._actif == nil and cam.CameraType == Enum.CameraType.Scriptable then cam.CameraType = Enum.CameraType.Custom end
		end)
	end
end

-- ================= passerelle de test (Studio uniquement) =================
if RunService:IsStudio() then
	local function rect(o)
		if not o or not o:IsA("GuiObject") or not o.Visible then return nil end
		return { o.AbsolutePosition.X, o.AbsolutePosition.Y, o.AbsolutePosition.X + o.AbsoluteSize.X, o.AbsolutePosition.Y + o.AbsoluteSize.Y }
	end
	AN._test = function(cmd, a, b)
		local s = AN._actif
		if cmd == "actif" then return s ~= nil end
		if cmd == "camera" then local c = workspace.CurrentCamera return { type = c.CameraType.Name, fov = c.FieldOfView, pos = tostring(c.CFrame.Position) } end
		if not s then return nil end
		if cmd == "etat" then
			local n = 0 for _ in pairs(s.reseau or {}) do n += 1 end
			local ui = s.ui
			local st = {}
			for k, v in pairs(ui.z.stats or {}) do if (v.fond or v.cadre).Visible then st[k] = v.valeur.Text .. " | " .. v.libelle.Text end end
			return { phase = s.phase, sel = s.sel, selLien = s.selLien, curseur = s.curseur, zoom = s.zoomVoulu, conduits = n, seq = s.seq,
				phares = s.eval and s.eval.phares, valide = s.eval and s.eval.valide, cout = s.eval and s.eval.cout, attente = #s.attente,
				contexte = s.contexte and s.contexte.Parent ~= nil, monde = s.monde and s.monde.modele.Parent ~= nil, n = s.carte and s.carte.n,
				pret = s:pret(), transition = s.transition ~= nil, passerEnvoye = s.passerEnvoye, depart = s.depart, heure = heure(),
				mode = ui.mode, f = ui.f, marges = s.marges, stats = st, activer = ui.cache.activer, fiche = ui.cache.fiche and ui.cache.fiche.titre,
				astuce = ui.cache.astuce, diag = ui:DiagnosticOuvert(), apercu = s.apercu and { s.apercu.id, s.apercu.ok, s.apercu.code } or nil,
				fini = s.fini, coherence = s.coherence, kBadge = s.kBadge, fov = s.cadre and s.cadre.fov, confirmation = s.confirmation,
				toast = ui.z.toast and ui.z.toast.Visible and ui.z.toastTexte.Text or nil, chrono = ui.cache.chrono and ui.cache.chrono.texte,
				signaux = s.signaux, pulsations = s.pulsations, diff = s.diff,
				reseau = (function() local l = {} for k, v in pairs(s.reseau or {}) do l[#l + 1] = tostring(k) .. "=" .. tostring(type(v) == "table" and ((v.j or "?") .. "/" .. (v.de or "?")) or v) end table.sort(l) return table.concat(l, ",") end)(),
				avarie = ui.cache.avarie and ui.cache.avarie.texte, allumes = (function() local c = 0 for _, v in pairs(s.allumes or {}) do if v then c += 1 end end return c end)() }
		end
		if cmd == "chevauchements" then
			-- chaque element (socle et pastille) est-il a l'ecran et hors des panneaux de l'interface ?
			local cam = workspace.CurrentCamera
			local panneaux = {}
			for _, nomP in ipairs({ "Compteurs", "Actions", "Marque", "ProchaineAvarie", "Astuce", "EtatReseau", "Legende", "Fiche", "VueEnergie", "Pastille_vue", "Pastille_legende", "Diagnostic",
				"TutorielCarte", "ReglesPanneau", "IntroMecanique" }) do
				local r = rect(s.ui.ecran and s.ui.ecran:FindFirstChild(nomP))
				if r then panneaux[nomP] = r end
			end
			if s.ui.z.quitter then panneaux.Quitter = rect(s.ui.z.quitter) end
			local inset = game:GetService("GuiService"):GetGuiInset()
			local res = { horsEcran = {}, sousPanneau = {}, vp = { cam.ViewportSize.X, cam.ViewportSize.Y }, panneaux = panneaux }
			local hauteurs = { G = 6.56, P = 4.96, R = 4.56, U = 4.46 }
			for i, e in pairs(s.carte.cases) do
				if L.NOEUD[e.t] then
					for _, h in ipairs({ 0.5, hauteurs[e.t] }) do
						local p, vis = cam:WorldToViewportPoint(Wm.Point(s.monde, i) + V(0, h, 0))
						local x, y = p.X, p.Y - (s.gui and s.gui.IgnoreGuiInset and 0 or inset.Y)
						if not vis or p.X < 0 or p.X > cam.ViewportSize.X or p.Y < 0 or p.Y > cam.ViewportSize.Y then table.insert(res.horsEcran, nom(s, i) .. "@" .. h) end
						for np, r in pairs(panneaux) do
							if x >= r[1] and x <= r[3] and y >= r[2] and y <= r[4] then table.insert(res.sousPanneau, nom(s, i) .. "@" .. h .. ">" .. np) end
						end
					end
				end
			end
			return res
		end
		if cmd == "simulerEcran" then
			-- a = Vector2 (taille d'ecran en points, ex. 844 x 390), b = appareil : l'interface REELLE est construite pour cet ecran
			-- dans un calque invisible, le cadrage REEL de la camera est calcule, puis on mesure chevauchements et zones tactiles.
			local cg = Instance.new("CanvasGroup")
			cg.Name = "SimulationEcran"; cg.GroupTransparency = 1; cg.BackgroundTransparency = 1; cg.Size = UDim2.fromOffset(1920, 1080)
			cg.Parent = s.racine
			local ui2 = UI.new(cg, b or "tactile", function() end)
			ui2.gui = { AbsoluteSize = a }
			local marges = ui2:Disposer(true)
			ui2:MajStats({ phares = { 0, 7 }, materiel = { 0, 40 }, phase = { 1, 3 }, modifs = { 0, 3 }, chrono = true })
			ui2:MajChrono("12:00", false, "temps restant")
			ui2:ProchaineAvarie("PROCHAINE AVARIE  ·  PHASE 2", "Générateur affaibli en G5 : production 4 → 3.")
			ui2:Astuce("Touchez un générateur, puis un élément aligné, pour poser un conduit.")
			-- (7 bis) etat du reseau (6 lignes + bilan) et legende ouverte (PC) : les cas les plus encombrants
			local lignesT = {}
			for k = 1, 7 do lignesT[k] = { "Phare B" .. k .. " : 0 / 2, manque 2", T.ambre, "manque", k } end
			ui2:EtatReseau({ lignes = lignesT, compte = 7, bilan = "Énergie : livrée 3 / 9  ·  manque 6  ·  surplus 1  ·  perdue en route 1  ·  bloquée 1  ·  produite 7" })
			ui2:Legende({ ouverte = (b ~= "tactile"), types = { G = true, R = true, U = true, P = true, X = true, F = true }, reglage = "auto", pertes = true })
			task.wait(0.1)
			-- panneaux temporaires (fiche, diagnostic, confirmation) : seulement pour mesurer leurs boutons
			local function mesurerTemporaires()
				ui2:Fiche({ titre = "CONDUIT", coin = "A1 → A3", lignes = { { "Transporte 2 sur 2", T.ok, "ok" } },
					segments = { { "jauge1", "Simple · 2", "simple", true, nil, "jauge" }, { "jauge2", "Double · 4", "double", false } },
					boutons = { { "inverser", "Inverser", "inverser", nil, nil, "inverser" }, { "retirer", "Retirer", "retirer", nil, "rouge", "retirer" } } })
				ui2:Diagnostic({ resume = "1 problème empêche l'activation.", liste = { { numero = 1, titre = "Phare B1 sans assez d'énergie", detail = "Reçoit 0, demande 2.", couleur = T.ambre, cle = "voir1" } } })
				ui2:Confirmer("Abandonner la partie ?", "Aucune étoile ni record.", "Abandonner", "Continuer")
				task.wait(0.15)
				local mini = 1e9
				for _, o in ipairs(ui2.ecran:GetDescendants()) do
					if o:IsA("TextButton") and o.Visible and o.AbsoluteSize.X > 1 then
						local t = o.AbsoluteSize / (ui2.ecran.AbsoluteSize.Y / ui2.H) * math.min(a.X / 1920, a.Y / 1080)
						mini = math.min(mini, t.X, t.Y)
					end
				end
				ui2:Fiche(nil); ui2:Diagnostic(nil); ui2:FermerConfirmation()
				return math.floor(mini)
			end
			local minTemporaires = mesurerTemporaires()
			task.wait(0.05)
			local e = ui2.ecran
			local kReel = e.AbsoluteSize.Y / ui2.H         -- pixels reels par unite
			local sTel = math.min(a.X / 1920, a.Y / 1080)  -- points du telephone par unite
			local function rectTel(o)
				if not o:IsA("GuiObject") or not o.Visible or o.AbsoluteSize.X < 1 then return nil end
				local p = (o.AbsolutePosition - e.AbsolutePosition) / kReel * sTel
				local t = o.AbsoluteSize / kReel * sTel
				return { p.X, p.Y, p.X + t.X, p.Y + t.Y }
			end
			local panneaux = {}
			for _, n in ipairs({ "Compteurs", "Actions", "Marque", "ProchaineAvarie", "Astuce", "EtatReseau", "Legende", "Pastille_vue", "Pastille_legende" }) do
				local o = e:FindFirstChild(n)
				local r = o and rectTel(o)
				if r then panneaux[n] = r end
			end
			if ui2.z.quitter then panneaux.Quitter = rectTel(ui2.z.quitter) end
			local minBouton, nb = 1e9, 0
			for _, o in ipairs(e:GetDescendants()) do
				if o:IsA("TextButton") and o.Visible then
					local r = rectTel(o)
					if r then nb += 1; minBouton = math.min(minBouton, r[3] - r[1], r[4] - r[2]) end
				end
			end
			-- projection des elements avec le cadrage reel calcule pour cet ecran
			local cad = AN.CalculerCadrage(s.monde, a, marges)
			local cf = CFrame.lookAt(cad.pos, cad.cible)
			local tanV = math.tan(math.rad(cad.fov / 2))
			local aspect = a.X / a.Y
			local function proj(p)
				local lp = cf:PointToObjectSpace(p)
				return (0.5 + (lp.X / -lp.Z) / (tanV * aspect) * 0.5) * a.X, (0.5 - (lp.Y / -lp.Z) / tanV * 0.5) * a.Y
			end
			local res = { mode = ui2.mode, f = ui2.f, fov = cad.fov, marges = marges, panneaux = panneaux, boutons = nb, minBouton = math.floor(minBouton), minBoutonPanneaux = minTemporaires,
				horsEcran = {}, sousPanneau = {} }
			local hauteurs = { G = 6.56, P = 4.96, R = 4.56, U = 4.46 }
			local n = s.carte.n
			local pts = {}
			for i, e2 in pairs(s.carte.cases) do
				if L.NOEUD[e2.t] then
					for _, h in ipairs({ 0.5, hauteurs[e2.t] }) do table.insert(pts, { nom(s, i) .. "@" .. h, Wm.Point(s.monde, i) + V(0, h, 0) }) end
				end
			end
			for k = 1, n do -- lettres et chiffres des coordonnees
				local t = (k - (n + 1) / 2) * Wm.S
				table.insert(pts, { "lettre" .. k, s.monde.origine + V(t, 0.4, (n - 1) * Wm.S / 2 + Wm.S * 0.62) })
				table.insert(pts, { "chiffre" .. k, s.monde.origine + V(-(n - 1) * Wm.S / 2 - Wm.S * 0.62, 0.4, t) })
			end
			for _, q in ipairs(pts) do
				local x, y = proj(q[2])
				if x < 0 or x > a.X or y < 0 or y > a.Y then table.insert(res.horsEcran, q[1]) end
				for np, r in pairs(panneaux) do
					if x >= r[1] - 4 and x <= r[3] + 4 and y >= r[2] - 4 and y <= r[4] + 4 then table.insert(res.sousPanneau, q[1] .. ">" .. np) end
				end
			end
			-- ecart a l'ecran entre deux noeuds voisins (lisibilite et cible tactile) au centre de la grille
			local c = L.Index(n, (n + 1) // 2, (n + 1) // 2)
			local x1, y1 = proj(Wm.Point(s.monde, c))
			local x2 = proj(Wm.Point(s.monde, c + 1))
			res.ecartNoeuds = math.floor(math.abs(x2 - x1))
			ui2:Detruire()
			cg:Destroy()
			return res
		end
		if cmd == "toucher" then s:appuiEcran(Vector2.new(a, b)) return true end
		if cmd == "ecran" then
			local p = workspace.CurrentCamera:WorldToViewportPoint(Wm.Point(s.monde, a) + V(0, 0.5, 0))
			return { p.X, p.Y, p.Z > 0 }
		end
		if cmd == "selection" then s:selectionner(a) return true end
		if cmd == "deselection" then s:deselectionner() return true end
		if cmd == "lien" then s:choisirLien(a) return true end
		if cmd == "action" then s:actionLien(a, b) return true end
		if cmd == "intention" then return s:envoyerIntention(a, b) end
		if cmd == "brut" then -- intention envoyee telle quelle, sans controle ni prediction (tests du serveur)
			s.seq += 1
			local d = table.clone(a or {})
			d.seq = s.seq
			s.envoyer(d)
			return s.seq
		end
		if cmd == "predire" then return s:envoyerIntention(a, b, true) end
		if cmd == "bouton" then s:surBouton(a) return true end
		if cmd == "commande" then s:commande(a) return true end
		if cmd == "zoom" then s:zoomer(a) return s.zoomVoulu end
		if cmd == "recentrer" then s:recentrer() return true end
		if cmd == "curseur" then s:deplacerCurseur(a, b) return s.curseur end
		if cmd == "appareil" then s:majAppareil(a) return s.ui.mode end
		if cmd == "liens" then
			local t = {}
			for d = 1, 4 do local id = s.g.parNoeud[a] and s.g.parNoeud[a][d]; if id then table.insert(t, { id, L.Vers(s.g.liens[id], a), s.g.liens[id].fixe ~= nil, s.reseau[id] ~= nil }) end end
			return t
		end
		if cmd == "carte" then
			local t = {}
			for i, e in pairs(s.carte.cases) do t[nom(s, i)] = e.t .. (e.p or e.d or e.max or e.k or "") end
			return { n = s.carte.n, cases = t, budget = s.carte.budget, liens = #s.g.liens }
		end
		if cmd == "stats3d" then return Wm.Stats(s.monde) end
		-- (7 bis) mesures : projection (repere des entrees), element vise, contours, badges, aides, bilan
		if cmd == "projection" then
			local p = workspace.CurrentCamera:WorldToScreenPoint(Wm.Point(s.monde, a) + V(0, b or 0.5, 0))
			return { p.X, p.Y, p.Z }
		end
		if cmd == "inset" then local g = GuiService:GetGuiInset() return { g.X, g.Y, workspace.CurrentCamera.ViewportSize.X, workspace.CurrentCamera.ViewportSize.Y } end
		if cmd == "elementSous" then return (s:elementSous(Vector2.new(a, b))) end
		-- (K-32) element vise detaille : { tour, conduit } (tour = index, conduit = id), sans rien selectionner
		if cmd == "vise" then local i, _, id = s:elementSous(Vector2.new(a, b)) return { i or 0, id or 0 } end
		if cmd == "survolInfo" then
			local C3 = s.contours
			local function nomA(h) return h and h.Enabled and h.Adornee and h.Adornee.Name or nil end
			local cib = {}
			for _, h in ipairs(C3 and C3.cibles or {}) do if h.Enabled then cib[#cib + 1] = nomA(h) end end
			return { survol = s.survol, sel = s.sel, contourSel = C3 and nomA(C3.sel), contourSurvol = C3 and nomA(C3.survol), cibles = cib,
				loc = C3 and nomA(C3.loc), apercu = s.apercu and s.apercu.id, glisse = s.glisse and { s.glisse.source, s.glisse.actif, s.glisse.cible } or nil,
				fiche = s.ui.cache.fiche and s.ui.cache.fiche.titre, souris = s.souris and { s.souris.X, s.souris.Y } or nil }
		end
		if cmd == "badges" then
			local t = {}
			for i, bd in pairs(s.badges or {}) do
				t[nom(s, i)] = { valeur = bd.valeur.Text, tag = bd.tag.Visible and bd.tagTexte.Text or nil, attenue = bd.racine.GroupTransparency > 0.1,
					trait = bd.trait.Color:ToHex(), enabled = bd.b.Enabled, taille = { bd.b.Size.X.Offset, bd.b.Size.Y.Offset } }
			end
			local anciens = 0
			for _, x in ipairs(s.monde.habillage:GetChildren()) do if x:IsA("BillboardGui") and x.Name == "Badge" and x.Enabled then anciens += 1 end end
			return { badges = t, anciensVisibles = anciens }
		end
		if cmd == "aides" then return { reglage = AN.reglageAides, niveau = s:aides(), legende = s.legendeOuverte, guide = s.guide, guideFait = AN.guideFait,
			rappel = s.rappelTexte, vue = s.vue, correction = s.correction ~= nil, etatUI = s.ui.cache.etat and #(s.ui.cache.etat.lignes or {}) or nil,
			legendeUI = s.ui.cache.legende ~= nil, bilan = s.bilan, texteBilan = s.bilan and Ai.TexteBilan(s.bilan),
			etatMaxL = s.etatMaxL, etatAuto = s.etatAuto, etatForce = s.etatForce, etatCouvre = s:etatCouvreTour(),
			legendeAuto = s.ui.legendeAuto, legendeForce = s.legendeForce, legendeCouvre = s.ui.z.legende and s:etatCouvreTour(s.ui.z.legende) } end
		if cmd == "journal" then -- appuis reels recus (position de l'entree, element vise)
			if a == "debut" then s.journal = {} return true end
			local j = s.journal
			s.journal = nil
			return j
		end
		if cmd == "reglageAides" then s:surBouton("aides_" .. a) return s:aides() end
		-- (8) tutoriel, regles et presentations
		if cmd == "tuto" then return s.tuto and s.tuto:Test(a, b) end
		if cmd == "toucheRepli" then return s.toucheRepli end
		if cmd == "gabarit" then
			-- (8, tests) interface REELLE (tutoriel compris) disposee pour un ecran a = Vector2 (ex. 844 x 390), en haut a gauche ;
			-- la camera garde l'ecran reel. nil = retour a l'ecran reel.
			s.guiReel = s.guiReel or s.ui.gui
			s.ui.gui = a and { AbsoluteSize = a } or s.guiReel
			s.marges = s:disposer(true)
			s.cadre = nil
			return s.ui.mode
		end
		if cmd == "regles" then return { ouvert = Re.Ouvert(s), intro = s.intro and { mecas = s.intro.mecas, discret = s.intro.discret, ferme = s.intro.ferme == true } or nil,
			vues = (function() local t = {} for k in pairs(AN.introVues) do t[#t + 1] = k end table.sort(t) return t end)() } end
		if cmd == "rappelMaintenant" then s.derniereAction = os.clock() - 1000 return true end
		if cmd == "verifBilan" then
			-- a reseaux aleatoires (poses valides selon les regles partagees) : la conservation tient-elle toujours ?
			local rng = Random.new(a or 7)
			local essais, incoherents, boucles = 0, 0, 0
			for _ = 1, (b or 400) do
				local r = {}
				for _ = 1, rng:NextInteger(1, 8) do
					local id = rng:NextInteger(1, #s.g.liens)
					local lien = s.g.liens[id]
					L.Poser(s.g, r, id, rng:NextInteger(1, 2), lien.fixe or ((rng:NextNumber() < 0.5) and lien.a or lien.b))
				end
				local E2 = L.Evaluer(s.g, r)
				local bl = Ai.Bilan(s.carte, s.g, E2)
				essais += 1
				if bl.boucle then boucles += 1 elseif not bl.coherent then incoherents += 1 end
			end
			return { essais = essais, incoherents = incoherents, boucles = boucles }
		end
	end
	local rs = game:GetService("ReplicatedStorage")
	local ancien = rs:FindFirstChild("ANTest")
	if ancien then ancien:Destroy() end
	local bf = Instance.new("BindableFunction")
	bf.Name = "ANTest"
	bf.OnInvoke = function(...) return AN._test(...) end
	bf.Parent = rs
end

return AN
