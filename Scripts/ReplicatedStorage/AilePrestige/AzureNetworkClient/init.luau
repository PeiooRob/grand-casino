-- AzureNetworkClient : client d'Azure Network (Salon Saphir, Aile Prestige).
-- Etape 7a (14/12/2026) : base du module (contrat du client commun, comme SapphireTacticsClient), monde 3D local,
-- camera adaptee a l'ecran (zoom limite, recentrage), commandes PC / tactile / manette, fermeture propre.
-- L'interface (HUD, fiche, diagnostic), le conduit fantome, la prediction et les animations viennent a l'etape 7c.
-- Le serveur reste SEUL juge : le client n'envoie que des intentions { action, id, j, de, seq }.
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local GuiService = game:GetService("GuiService")
local AP = script.Parent
local K = require(AP:WaitForChild("InterfaceLuxe"))
local L = require(AP:WaitForChild("AzureNetworkLogique"))
local Wm = require(script:WaitForChild("Monde"))
local Fx = require(script:WaitForChild("Flux"))

local AN = {}
AN.__index = AN
AN.ETAPE = "7a"
AN.MODE3D = true
AN.TUTORIEL_PROPRE = true -- le tutoriel interactif viendra a l'etape 8 (en attendant : passe sans rien afficher)
AN.SONS = {
	souffle = "rbxassetid://9120718279", selection = "rbxasset://sounds/clickfast.wav", erreur = "rbxassetid://9119592127",
}
-- camera
AN.ZOOM_MIN = 0.72        -- zoom limite : on ne s'approche jamais a moins de 72 % de la distance de lecture
AN.MARGE_HAUT = 0.11      -- part de l'ecran reservee au bandeau du haut (HUD discret)
AN.MARGE_BAS = 0.13       -- part reservee aux boutons du bas
local V = Vector3.new
local function v2(x, y) return UDim2.fromOffset(x, y) end

-- ================= carte publique (serveur) -> carte de AzureNetworkLogique =================
-- format public : cases = { { i, t, valeur, k }, ... } (Generateur.Publique)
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
	self.zoom, self.zoomVoulu = 1, 1
	self.focus = V(0, 0, 0)
	self.seq = 0
	self.dernierEnvoi = 0
	self.curseur = nil
	self:preparerEcran()
	self.scene = K.new("Frame", { Name = "SceneAzure", BackgroundTransparency = 1, Size = v2(1920, 1080) }, racine)
	-- repere provisoire (etape 7a) : l'interface definitive est construite a l'etape 7c
	self.etiquette = K.texte(self.scene, "AZURE NETWORK", 22, { Position = v2(40, 28), Size = v2(900, 40), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(232, 212, 166) })
	self.connexion = RunService.RenderStepped:Connect(function(dt) self:boucle(dt) end)
	self:brancherEntrees()
	return self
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
	self.modal = K.new("TextButton", { Name = "SourisLibre", Text = "", BackgroundTransparency = 1, Size = v2(0, 0), Modal = true }, self.racine)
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

-- ================= partie (serveur) =================
function AN:Demarrer(info, envoyer)
	self.envoyer = envoyer
	self.diff = info.diff
	self.limite = info.limite
	self.intervalleMin = info.intervalleMin or 0.1
	self.code = info.code
	self:appliquerEtat(info.etat)
end

function AN:SurMessage(d)
	if self.detruit or type(d) ~= "table" or d.type ~= "azure" then return end
	if d.ok == false then
		self.dernierRefus = { code = d.code, action = d.action, problemes = d.problemes, phaseEchec = d.phaseEchec, t = os.clock() }
		K.son(AN.SONS.erreur, 0.25, 1.2)
	end
	if d.etat then self:appliquerEtat(d.etat) end
end

-- etat public du serveur -> monde 3D (reconstruit au changement de phase) et conduits (redessines)
function AN:appliquerEtat(etat)
	self.etat = etat
	if etat.restant then self.restantRecu, self.tRestant = etat.restant, os.clock() end
	if not self.monde or self.phase ~= etat.phase then
		self.phase = etat.phase
		self.carte = AN.CarteDepuisPublique(etat.carte)
		self.g = L.Preparer(self.carte)
		if self.monde then Wm.Detruire(self.monde) end
		self.conduits = {}
		self.monde = Wm.Construire(workspace, Wm.ORIGINE, self.carte, { nom = "AzureNetworkMonde" })
		self.curseur = self.curseur or self:premierNoeud()
	end
	self.reseau = L.Decoder(self.g, etat.reseau)
	self.eval = L.Evaluer(self.g, self.reseau)
	for _, c in pairs(self.conduits) do Fx.Effacer(c) end
	self.conduits = {}
	for id, s in pairs(self.reseau) do
		local lien = self.g.liens[id]
		self.conduits[id] = Fx.Conduit(self.monde, Wm, lien.a, lien.b, s.j, s.de)
	end
	if self.selLien and not self.reseau[self.selLien] then self.selLien = nil end
	self:majRepere()
end

function AN:majRepere()
	if not self.etiquette then return end
	local ph = self.eval and self.eval.phares or { allumes = 0, total = 0 }
	self.etiquette.Text = ("AZURE NETWORK   ·   phares %d / %d   ·   interface : étape 7c"):format(ph.allumes, ph.total)
end

function AN:premierNoeud()
	for i = 1, self.carte.n * self.carte.n do if self.carte.cases[i] then return i end end
	return 1
end

-- ================= intentions =================
function AN:envoyerIntention(action, champs)
	if not self.envoyer or self.detruit then return false end
	local maintenant = os.clock()
	if maintenant - self.dernierEnvoi < self.intervalleMin then return false end
	self.dernierEnvoi = maintenant
	self.seq += 1
	local data = { action = action, seq = self.seq }
	for k, v in pairs(champs or {}) do data[k] = v end
	self.envoyer(data)
	return true
end

function AN:selectionner(i)
	if not self.carte or not i then return end
	if self.sel and self.sel ~= i then
		-- deuxieme noeud : conduit entre les deux (le fantome et son cout arrivent a l'etape 7c)
		local id = L.Lien(self.g, self.sel, i)
		if id then
			if self.reseau[id] then self.selLien = id
			else self:envoyerIntention("poser", { id = id, j = 1, de = self.sel }) end
			self.sel = nil
			return
		end
	end
	self.sel = (self.sel == i) and nil or i
	self.selLien = nil
	if self.sel then K.son(AN.SONS.selection, 0.25, 1.3) end
end

function AN:deselectionner()
	self.sel, self.selLien = nil, nil
end

function AN:actionLien(action)
	local id = self.selLien
	if not id or not self.reseau[id] then return end
	if action == "jauge" then self:envoyerIntention("jauge", { id = id, j = (self.reseau[id].j == 2) and 1 or 2 })
	else self:envoyerIntention(action, { id = id }) end
end

-- ================= pointage (souris, toucher) : plan du plateau, sans lancer de rayon =================
function AN:pointPlateau(pos)
	local cam = workspace.CurrentCamera
	local rayon = cam:ViewportPointToRay(pos.X, pos.Y)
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

-- conduit pose le plus proche du point (pour le choisir d'un toucher)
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

function AN:appuiEcran(pos)
	if not self.monde then return end
	local i, p = self:caseSous(pos)
	if i and self.carte.cases[i] then self:selectionner(i); self.curseur = i; return end
	local id = self:conduitSous(p)
	if id then self.sel = nil; self.selLien = (self.selLien == id) and nil or id; return end
	self:deselectionner() -- appui dans le vide : deselection simple
end

-- ================= camera : cadrage adapte a l'ecran, zoom limite, recentrage =================
function AN:recentrer()
	self.zoomVoulu = 1
	self.focus = V(0, 0, 0)
end

function AN:zoomer(delta)
	self.zoomVoulu = math.clamp(self.zoomVoulu - delta, AN.ZOOM_MIN, 1)
end

-- Cadrage pour un ecran donne (mis en cache) : la camera garde la vue de lecture validee (position et direction de
-- Monde.Cadrage, sous le plafond de l'Observatoire) ; on cherche le plus petit champ de vision (50 a 64 degres) qui fait
-- tenir toute la grille et les badges des elements entre le bandeau et les boutons, puis on recentre verticalement.
function AN.CalculerCadrage(monde, vp)
	local base, fov = Wm.Cadrage(monde)
	local O, n = monde.origine, monde.n
	local cible = O + V(0, -1, 1.2)
	local pos0 = base.Position
	local plafond = O.Y - 13.8 + 64 - 4
	local pts = {}
	for _, c in ipairs({ { 1, 1, 6.2 }, { n, 1, 6.2 }, { 1, 1, 0 }, { n, 1, 0 }, { 1, n, 0 }, { n, n, 0 }, { 1, n, 4 }, { n, n, 4 } }) do
		table.insert(pts, O + V((c[1] - (n + 1) / 2) * Wm.S, c[3], (c[2] - (n + 1) / 2) * Wm.S))
	end
	local aspect = vp.X / vp.Y
	local haut, bas = AN.MARGE_HAUT + 0.015, 1 - AN.MARGE_BAS - 0.015
	local centreVoulu = (haut + bas) / 2
	local decalage = 0
	local function boite(f)
		local tanV = math.tan(math.rad(f / 2))
		local cf = CFrame.lookAt(pos0, cible)
		cf = cf + cf.UpVector * decalage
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
	for _ = 1, 30 do
		local y0, y1, x0, x1, prof, tanV = boite(fov)
		-- recentrage vertical (deplacement de la camera le long de son axe haut, sans rotation)
		decalage -= ((y0 + y1) / 2 - centreVoulu) * 2 * tanV * prof
		decalage = math.min(decalage, plafond - pos0.Y)
		y0, y1, x0, x1 = boite(fov)
		if (y1 - y0) <= (bas - haut) and x0 >= 0.04 and x1 <= 0.96 then break end
		if fov >= 64 then break end
		fov = math.min(64, fov + 1)
	end
	local cf = CFrame.lookAt(pos0, cible)
	return { pos = pos0 + cf.UpVector * decalage, cible = cible + cf.UpVector * decalage, fov = fov }
end

function AN:majCamera(dt)
	if self.detruit or not self.monde then return end
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Scriptable
	local vp = cam.ViewportSize
	if vp.X < 10 then return end
	local cle = math.floor(vp.X) .. "x" .. math.floor(vp.Y) .. "@" .. self.monde.n
	if not self.cadre or self.cadre.cle ~= cle then
		self.cadre = AN.CalculerCadrage(self.monde, vp)
		self.cadre.cle = cle
	end
	local fov = self.cadre.fov
	local O = self.monde.origine
	self.zoom += (self.zoomVoulu - self.zoom) * (1 - math.exp(-8 * (dt or 0.016)))
	-- en zoom, la vue glisse vers l'element choisi (sans jamais sortir du plateau)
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
	self.camCF = self.camCF and self.camCF:Lerp(voulu, math.clamp((dt or 0.016) * 7, 0, 1)) or voulu
	cam.CFrame = self.camCF
	cam.FieldOfView = fov
end

function AN:boucle(dt)
	if self.detruit then return end
	self:majCamera(dt)
	-- les autres interfaces du casino restent masquees (certaines se reactivent seules) : verification toutes les 0,25 s
	self.tGuis = (self.tGuis or 0) + (dt or 0)
	if self.tGuis > 0.25 then self.tGuis = 0; self:masquerAutresInterfaces() end
end

-- ================= commandes =================
-- Touches et manette : Input Action System (contexte cree a l'ouverture, detruit a la fermeture).
-- Pointage (souris, toucher), molette et pincement : UserInputService (entrees brutes), en respectant gameProcessed.
local KC = Enum.KeyCode
local TOUCHES = {
	Annuler = { { KC.Z, KC.LeftControl }, { KC.ButtonL1 } },
	Activer = { { KC.Return }, { KC.KeypadEnter }, { KC.ButtonR1 } },
	Recommencer = { { KC.R } },
	Jauge = { { KC.D }, { KC.ButtonX } },
	Inverser = { { KC.I }, { KC.ButtonY } },
	Retirer = { { KC.Delete }, { KC.ButtonR3 } },
	Recentrer = { { KC.C }, { KC.ButtonL3 } },
	Deselectionner = { { KC.Backspace }, { KC.ButtonB } },
	Choisir = { { KC.ButtonA } },
	Quitter = { { KC.Q } },
	ZoomPlus = { { KC.ButtonR2 }, { KC.Equals }, { KC.KeypadPlus } },
	ZoomMoins = { { KC.ButtonL2 }, { KC.Minus }, { KC.KeypadMinus } },
	CurseurHaut = { { KC.DPadUp }, { KC.Up } },
	CurseurBas = { { KC.DPadDown }, { KC.Down } },
	CurseurGauche = { { KC.DPadLeft }, { KC.Left } },
	CurseurDroite = { { KC.DPadRight }, { KC.Right } },
}
AN.TOUCHES = TOUCHES

function AN:deplacerCurseur(dx, dy)
	if not self.carte then return end
	local n = self.carte.n
	local x, y = L.XY(n, self.curseur or self:premierNoeud())
	-- saute au prochain element dans la direction (les points vides sont ignores)
	for _ = 1, n do
		x, y = x + dx, y + dy
		if x < 1 or x > n or y < 1 or y > n then return end
		local i = L.Index(n, x, y)
		if self.carte.cases[i] then self.curseur = i; return end
	end
end

function AN:brancherEntrees()
	local ctx = Instance.new("InputContext")
	ctx.Name = "AzureNetworkCommandes"
	ctx.Priority = 2500
	ctx.Sink = false
	self.actions = {}
	for nom, liste in pairs(TOUCHES) do
		local a = Instance.new("InputAction")
		a.Name = nom
		a.Type = Enum.InputActionType.Bool
		for k, t in ipairs(liste) do
			local b = Instance.new("InputBinding")
			b.Name = "Touche" .. k
			b.KeyCode = t[1]
			if t[2] then b.PrimaryModifier = t[2] end
			b.Parent = a
		end
		a.Parent = ctx
		self.actions[nom] = a
	end
	local function sur(nom, f) table.insert(self.connexions, self.actions[nom].Pressed:Connect(function() if not self.detruit then f() end end)) end
	sur("Annuler", function() self:envoyerIntention("annuler") end)
	sur("Activer", function() self:envoyerIntention("activer") end)
	sur("Recommencer", function()
		-- confirmation provisoire (7a) : deux appuis en moins de 2 s ; l'appui maintenu arrive avec l'interface (7c)
		if self.tRecommencer and os.clock() - self.tRecommencer < 2 then self.tRecommencer = nil; self:envoyerIntention("recommencer")
		else self.tRecommencer = os.clock() end
	end)
	sur("Jauge", function() self:actionLien("jauge") end)
	sur("Inverser", function() self:actionLien("inverser") end)
	sur("Retirer", function() self:actionLien("retirer") end)
	sur("Recentrer", function() self:recentrer() end)
	sur("Deselectionner", function() self:deselectionner() end)
	sur("Choisir", function() if self.curseur then self:selectionner(self.curseur) end end)
	sur("Quitter", function() if self.surQuitter then self.surQuitter() end end)
	sur("ZoomPlus", function() self:zoomer(0.14) end)
	sur("ZoomMoins", function() self:zoomer(-0.14) end)
	sur("CurseurHaut", function() self:deplacerCurseur(0, -1) end)
	sur("CurseurBas", function() self:deplacerCurseur(0, 1) end)
	sur("CurseurGauche", function() self:deplacerCurseur(-1, 0) end)
	sur("CurseurDroite", function() self:deplacerCurseur(1, 0) end)
	ctx.Parent = Players.LocalPlayer:WaitForChild("PlayerScripts")
	self.contexte = ctx
	-- pointage
	table.insert(self.connexions, UIS.InputBegan:Connect(function(io, gp)
		if gp or self.detruit then return end
		if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
			self.appui = { pos = Vector2.new(io.Position.X, io.Position.Y), t = os.clock() }
		elseif io.UserInputType == Enum.UserInputType.MouseButton2 then
			self:deselectionner()
		end
	end))
	table.insert(self.connexions, UIS.InputEnded:Connect(function(io, gp)
		if self.detruit or not self.appui then return end
		if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
			local a = self.appui
			self.appui = nil
			-- un appui court et immobile vaut un choix (un glissement ou un pincement n'en est pas un)
			if not self.pincement and (Vector2.new(io.Position.X, io.Position.Y) - a.pos).Magnitude < 14 and os.clock() - a.t < 0.6 then
				self:appuiEcran(a.pos)
			end
		end
	end))
	table.insert(self.connexions, UIS.InputChanged:Connect(function(io, gp)
		if gp or self.detruit then return end
		if io.UserInputType == Enum.UserInputType.MouseWheel then self:zoomer(io.Position.Z * 0.07) end
	end))
	table.insert(self.connexions, UIS.TouchPinch:Connect(function(_, echelle, _, etat, gp)
		if gp or self.detruit then return end
		if etat == Enum.UserInputState.Begin then self.pincement = true; self.zoomPincement = self.zoomVoulu
		elseif etat == Enum.UserInputState.Change and self.zoomPincement then
			self.zoomVoulu = math.clamp(self.zoomPincement / math.max(0.2, echelle), AN.ZOOM_MIN, 1)
		else self.pincement = false; self.zoomPincement = nil end
	end))
end

-- ================= tutoriel (etape 8) =================
function AN:LancerTutoriel(e, rappel)
	-- etape 8 : tutoriel interactif obligatoire ; d'ici la, il est passe sans rien afficher
	task.defer(function() if rappel then rappel(true) end end)
end

-- ================= fin =================
function AN:Arreter() self.fini = true end

function AN:Detruire()
	if self.detruit then return end
	self.detruit = true
	if self.connexion then self.connexion:Disconnect() end
	for _, c in ipairs(self.connexions) do c:Disconnect() end
	if self.contexte then self.contexte:Destroy() end
	for _, c in pairs(self.conduits or {}) do pcall(Fx.Effacer, c) end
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
	if AN._actif == self then AN._actif = nil end
	-- filet de securite (comme Sapphire Tactics) : un rappel tardif ne doit pas laisser la camera scriptee
	for _, delai in ipairs({ 0.3, 1.5 }) do
		task.delay(delai, function()
			if AN._actif == nil and cam.CameraType == Enum.CameraType.Scriptable then cam.CameraType = Enum.CameraType.Custom end
		end)
	end
end

-- ================= passerelle de test (Studio uniquement) =================
if RunService:IsStudio() then
	AN._test = function(cmd, a, b)
		local s = AN._actif
		if cmd == "actif" then return s ~= nil end
		if cmd == "camera" then local c = workspace.CurrentCamera return { type = c.CameraType.Name, fov = c.FieldOfView, pos = tostring(c.CFrame.Position) } end
		if not s then return nil end
		if cmd == "etat" then
			local n = 0 for _ in pairs(s.reseau or {}) do n += 1 end
			return { phase = s.phase, sel = s.sel, selLien = s.selLien, curseur = s.curseur, zoom = s.zoomVoulu, conduits = n, seq = s.seq,
				phares = s.eval and s.eval.phares, refus = s.dernierRefus and s.dernierRefus.code, contexte = s.contexte and s.contexte.Parent ~= nil,
				monde = s.monde and s.monde.modele.Parent ~= nil, n = s.carte and s.carte.n }
		end
		if cmd == "toucher" then s:appuiEcran(Vector2.new(a, b)) return true end
		if cmd == "ecran" then -- position a l'ecran du noeud i (pour simuler un toucher)
			local p = workspace.CurrentCamera:WorldToViewportPoint(Wm.Point(s.monde, a) + V(0, 0.5, 0))
			return { p.X, p.Y, p.Z > 0 }
		end
		if cmd == "selection" then s:selectionner(a) return true end
		if cmd == "deselection" then s:deselectionner() return true end
		if cmd == "lien" then s.selLien = a return true end
		if cmd == "action" then s:actionLien(a) return true end
		if cmd == "intention" then return s:envoyerIntention(a, b) end
		if cmd == "zoom" then s:zoomer(a) return s.zoomVoulu end
		if cmd == "recentrer" then s:recentrer() return true end
		if cmd == "curseur" then s:deplacerCurseur(a, b) return s.curseur end
		if cmd == "liens" then -- liens possibles depuis le noeud a (id, autre extremite)
			local t = {}
			for d = 1, 4 do local id = s.g.parNoeud[a] and s.g.parNoeud[a][d]; if id then table.insert(t, { id, L.Vers(s.g.liens[id], a) }) end end
			return t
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
