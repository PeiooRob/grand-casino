-- AzureNetworkClient.Tutoriel : tutoriel interactif d'Azure Network (etape 8, 14/12/2026 ; maquettes 8 validees, D-64).
-- Six etapes courtes (1 a 3 minutes, sans chronometre ni pression), validations automatiques, main fantome, erreurs
-- volontaires expliquees, bouton Indice (rappel d'une regle, jamais la solution) et celebration finale.
-- ISOLEMENT : le tutoriel ne parle JAMAIS au serveur de jeu. Ses actions sont jouees par un petit "serveur simule" local
-- (memes regles partagees : AzureNetworkLogique) qui repond au client par AN:SurMessage. Aucune partie n'est ouverte :
-- aucun Credit, aucune XP, aucune etoile, aucun record, aucun classement, aucun deverrouillage n'est possible.
-- Seule la fin du tutoriel est signalee, par le client commun (commande "tuto", champ Tuto existant, option A de D-64).
-- Le tutoriel ne bloque jamais : chaque passage d'etape porte un jeton (les rappels anciens sont ignores), un garde-fou
-- termine toute transition au bout de 1,5 s, et "Passer l'etape" / "Recommencer l'etape" restent toujours disponibles.
-- (15/12/2026, D-66) ecran final : Jouer en Normal (principal) / Revoir le tutoriel / Retour au menu ; « Jouer directement »
-- et « Jouer en Normal » demandent au client commun une vraie partie (rappel(passe, "jouer")) ; « Toutes les regles »
-- ajoute a la pause (K-35). Le tutoriel lui-meme ne parle toujours pas au serveur de jeu.
local TweenService = game:GetService("TweenService")
local AP = script.Parent.Parent
local K = require(AP:WaitForChild("InterfaceLuxe"))
local L = require(AP:WaitForChild("AzureNetworkLogique"))
local I = require(script.Parent:WaitForChild("Interface"))
local Ai = require(script.Parent:WaitForChild("Aides"))
local Wm = require(script.Parent:WaitForChild("Monde"))
local Fx = require(script.Parent:WaitForChild("Flux"))

local Tu = {}
Tu.__index = Tu
local T = I.T
local RGB = Color3.fromRGB
local V = Vector3.new
local function v2(x, y) return UDim2.fromOffset(x, y) end
local MONT = "rbxasset://fonts/families/Montserrat.json"
local P_N = Font.new(MONT, Enum.FontWeight.Medium)
local P_G = Font.new(MONT, Enum.FontWeight.SemiBold)
local P_B = Font.new(MONT, Enum.FontWeight.Bold)

-- ================= cartes (verifiees avec les regles reelles, 14/12/2026) =================
-- e2 : 1 solution (C2 -> A2 simple) ; e3 : 1 solution (C2 -> A2 double) ; conduit de 2 cases (un conduit d'1 case se cliquait mal entre les tours) ;
-- m4 : 2 solutions de cout 9 (le relais E2 est facultatif) ; m4 + budget 12 : les memes 2 solutions ;
-- c (derniere enigme, tutoriel seulement) : 2 solutions de cout minimal 13, budget 18 (marge de 38 %).
local VIDE = ". . . . ."
Tu.CARTES = {
	e2 = { VIDE, "P1 . G6 . .", VIDE, VIDE, VIDE },
	e3 = { VIDE, "P2 . G6 . .", VIDE, VIDE, VIDE },
	m4 = { VIDE, ". P2 G6 . R3", VIDE, ". P1 R4 . P1", ". # . . ." },
	c = { VIDE, ". P2 G6 . R3", VIDE, ". P1 R4 . P2", ". # . . ." },
}
local NB = 6

-- touches affichees par le tutoriel (Echap et Tab sont reserves par Roblox ; Start aussi a la manette)
local CHIPS = {
	clavier = { continuer = "Entrée", recommencer = "R", passer = "P", quitter = "Q", indice = "H", regles = "H", direct = "Retour",
		commencer = "Entrée", jouer = "Entrée", revoir = "R", reprendre = "Entrée", menu = "Retour" },
	manette = { continuer = "A", recommencer = "Y", passer = "X", quitter = "LB", indice = "Select", regles = "X", direct = "B",
		commencer = "A", jouer = "A", revoir = "Y", reprendre = "A", menu = "B" },
}

local function nomCase(i) return L.Nom(5, i) end

-- ================= etapes =================
-- sous-objectifs : texte (consigne), objectif (ligne cochee), ok(t) (validation automatique), main(t) (main fantome)
-- vivant = l'objectif est reevalue a chaque instant (sinon : acquis une fois atteint)
local ETAPES = {
	{ -- 1
		titre = "Les trois rôles", carte = "m4", selectionSeule = true, boutons = { recentrer = true },
		sous = {
			{ texte = "Le <b>générateur</b> produit l'énergie : c'est la source du réseau.",
				objectif = function(t) return t:verbe() .. " le générateur C2" end, ok = function(t) return t.an.sel == 8 end, main = function() return { tour = 8 } end },
			{ texte = "Le <b>relais</b> transporte l'énergie : tout ce qu'il reçoit doit repartir.",
				objectif = function(t) return t:verbe() .. " le relais C4" end, ok = function(t) return t.an.sel == 18 end, main = function() return { tour = 18 } end },
			{ texte = "Le <b>phare</b> reçoit l'énergie : il doit recevoir exactement sa demande.",
				objectif = function(t) return t:verbe() .. " le phare B2" end, ok = function(t) return t.an.sel == 7 end, main = function() return { tour = 7 } end },
		},
		reussite = function() return "Source, transport, destination. La fiche décrit toujours l'élément choisi : son rôle et ses chiffres." end,
	},
	{ -- 2
		titre = "Poser un conduit", carte = "e2", boutons = { annuler = true, recentrer = true },
		sous = {
			{ texte = function(t)
					if t.an.appareil == "tactile" then return "Un conduit relie deux éléments alignés. Touchez C2, puis A2 : l'aperçu montre le conduit et son coût. Touchez « Poser »." end
					if t.an.appareil == "manette" then return "Un conduit relie deux éléments alignés. Choisissez C2 (A), puis A2 avec les flèches et A." end
					return "Un conduit relie deux éléments alignés. Cliquez sur C2, puis sur A2, ou glissez de l'un à l'autre."
				end,
				objectif = function() return "Alimenter le phare A2" end, ok = function(t) return t:valide() end,
				main = function(t)
					local a = t.an
					if a.apercu then local p = t:boutonFiche("poser"); if p then return { gui = p } end end
					if a.sel == 8 then return { tour = 6 } end
					return { glisse = { 8, 6 } }
				end },
		},
		reussite = function() return "Le phare A2 reçoit 1 : exactement sa demande. Le générateur garde 5 en réserve : <b>un générateur peut conserver de l'énergie inutilisée</b>." end,
	},
	{ -- 3
		titre = "Simple ou double", carte = "e3", depart = { { "C2", "A2", 1 } }, boutons = { annuler = true, recentrer = true },
		sous = {
			{ texte = "Ce phare demande maintenant 2, mais un conduit <b>simple</b> ne porte que 1.",
				objectif = function(t) return t:verbe() .. " le conduit C2 → A2" end,
				ok = function(t) local id = t:lien("C2", "A2"); return t.an.selLien == id or (t.r[id] and t.r[id].j == 2) end,
				main = function(t) return { lien = t:lien("C2", "A2") } end },
			{ texte = function(t)
					local ch = t:chipAN("jauge")
					return "Passez-le en <b>double</b>" .. (ch and (" (touche " .. ch .. ")") or " dans la fiche") .. " : il portera 2."
				end,
				objectif = function() return "Passer le conduit en double" end, ok = function(t) return t:valide() end,
				main = function(t)
					local b = t:boutonFiche("jauge2")
					if b then return { gui = b } end
					return { lien = t:lien("C2", "A2") }
				end },
		},
		reussite = function() return "<b>Le coût d'un conduit dépend de sa longueur et de sa capacité</b> : 2 cases × 2 = 4. Le compteur de matériel l'indique en haut de l'écran." end,
	},
	{ -- 4
		titre = "Relais : tout redistribuer", carte = "m4", depart = { { "C2", "B2", 2 } }, etat = true,
		boutons = { annuler = true, recentrer = true, diagnostic = true },
		sous = {
			{ texte = "Alimentez aussi B4 et E4. Le relais C4 peut répartir l'énergie : <b>toute énergie reçue par un relais doit être redistribuée</b>.",
				objectif = function() return "Alimenter les 3 phares" end, ok = function(t) return t:valide() end,
				main = function(t) if t.an.poses == 0 and not t.an.sel and not t.an.apercu then return { glisse = { 8, 18 } } end return nil end },
		},
		reussite = function(t)
			local parE2 = false
			for id in pairs(t.r) do local lk = t.g.liens[id]; if lk.a == 10 or lk.b == 10 then parE2 = true end end
			if parE2 then return "Vous êtes passé par le relais E2 : c'était possible, mais pas obligatoire. <b>Tous les relais ne sont pas obligatoires.</b>" end
			return "Le relais E2 n'a pas servi : <b>tous les relais ne sont pas obligatoires</b>. C4 renvoie exactement ce qu'il reçoit."
		end,
	},
	{ -- 5
		titre = "Diagnostiquer et corriger", carte = "m4", budget = 12, etat = true,
		depart = { { "C2", "B2", 2 }, { "C2", "C4", 2 }, { "C4", "B4", 1 }, { "C4", "E4", 2 } },
		boutons = { annuler = true, recentrer = true, diagnostic = true },
		sous = {
			{ texte = function(t)
					local ch = t:chipAN("diagnostic")
					return "Ce réseau ne fonctionne pas. Ouvrez le <b>diagnostic</b>" .. (ch and (" (touche " .. ch .. ")") or "") .. " : il dit ce qui ne va pas."
				end,
				objectif = function() return "Ouvrir le diagnostic" end,
				ok = function(t) return t.an.ui:DiagnosticOuvert() end,
				main = function(t) local b = t.an.ui.z.boutons and t.an.ui.z.boutons.diagnostic; return b and { gui = b.bouton } or nil end },
			{ texte = function(t)
					local ch = t:chipAN("retirer")
					return "Le phare E4 reçoit 2 pour une demande de 1. " .. t:verbe() .. " le conduit C4 → E4, puis <b>retirez-le</b>" .. (ch and (" (touche " .. ch .. ")") or "") .. "."
				end,
				objectif = function() return "Retirer le conduit C4 → E4" end,
				ok = function(t) local id = t:lien("C4", "E4"); return not t.r[id] or t.r[id].j == 1 end,
				main = function(t)
					local id = t:lien("C4", "E4")
					if t.an.selLien == id then local b = t:boutonFiche("retirer"); if b then return { gui = b } end end
					return { lien = id }
				end },
			{ texte = "<b>Retirer un conduit permet de récupérer le matériel correspondant.</b> Reliez à nouveau E4, avec la bonne capacité.",
				objectif = function() return "Alimenter les 3 phares (matériel ≤ 12)" end, ok = function(t) return t:valide() end },
		},
		reussite = function() return "Le diagnostic montre ce qui empêche l'activation, jamais la solution. <b>Retirer un conduit permet de récupérer le matériel correspondant.</b>" end,
	},
	{ -- 6
		titre = "Votre premier réseau", carte = "c", budget = 18, etat = true, indice = true,
		boutons = { annuler = true, recentrer = true, diagnostic = true, activer = true },
		sous = {
			{ texte = "Alimentez les trois phares avec <b>18 de matériel au plus</b>. Plusieurs solutions existent : prenez votre temps.",
				objectif = function() return "Alimenter les 3 phares" end, ok = function(t) return t:valide() end, vivant = true },
			{ texte = function(t)
					local ch = t:chipAN("activer")
					return "Le réseau semble prêt : <b>activez-le</b>" .. (ch and (" (touche " .. ch .. ")") or "") .. "."
				end,
				objectif = function() return "Activer le réseau" end, ok = function(t) return t.an.fini == true end,
				main = function(t) local b = t.an.ui.z.boutons and t.an.ui.z.boutons.activer; return b and { gui = b.bouton } or nil end },
		},
	},
}
Tu.ETAPES = ETAPES

-- rappels d'une regle (bouton Indice, etape 6) : faits, jamais la solution
local INDICES = {
	"Chaque phare doit recevoir exactement sa demande : B2 demande 2, B4 demande 1, E4 demande 2.",
	"Le générateur produit 6 et les phares demandent 5 en tout : il peut garder 1 en réserve.",
	"Toute énergie reçue par un relais doit être redistribuée : ni plus, ni moins.",
	"Tous les relais ne sont pas obligatoires.",
	"Le coût d'un conduit = longueur × capacité : un conduit court coûte moins.",
	"Retirer un conduit permet de récupérer le matériel correspondant.",
}

-- ================= creation =================
function Tu.new(an, e, rappel)
	local self = setmetatable({}, Tu)
	self.an = an
	self.e = e or {}
	self.rappel = rappel
	self.jeton = 0
	self.phaseId = 100
	self.mode = "attente"
	self.bloque = true
	self.r = {}
	self.hist = {}
	self.faits = {}
	return self
end

function Tu:verbe()
	local a = self.an.appareil
	return (a == "tactile") and "Touchez" or ((a == "manette") and "Choisissez" or "Cliquez sur")
end
function Tu:chipAN(nom) local ui = self.an.ui; return ui and ui.appareil ~= "tactile" and ui:chip(nom) or nil end
function Tu:chip(nom) local t = CHIPS[self.an.appareil]; return t and t[nom] or nil end
function Tu:lien(a, b) return self.g and L.Lien(self.g, a, b) end
function Tu:valide() local E = self.an.eval; return E and E.valide and #(self.an.attente or {}) == 0 end
function Tu:boutonFiche(nom)
	local fi = self.an.ui.z and self.an.ui.z.fiche
	local b = fi and fi.Visible and fi:FindFirstChild(nom, true)
	return (b and b:IsA("GuiButton") and b.Visible) and b or nil
end

-- ================= serveur simule (local, sans reseau) =================
local function publique(carte)
	local cases = {}
	for i = 1, carte.n * carte.n do
		local c = carte.cases[i]
		if c then
			if c.t == "G" then table.insert(cases, { i, "G", c.p })
			elseif c.t == "P" then table.insert(cases, { i, "P", c.d })
			elseif c.t == "R" then table.insert(cases, { i, "R", c.k })
			elseif c.t == "U" then table.insert(cases, { i, "U", c.max, c.k })
			else table.insert(cases, { i, c.t }) end
		end
	end
	return { n = carte.n, cases = cases, pertes = carte.pertes, budget = carte.budget, code = "TUTORIEL" }
end

function Tu:etat()
	return { phase = self.phaseId, phases = 1, carte = self.pub, reseau = L.Encoder(self.g, self.r) }
end

function Tu:Serveur(d)
	local an = self.an
	if self.termine or an.detruit or type(d) ~= "table" or not self.g then return end
	local g, r = self.g, self.r
	local rep = { type = "azure", seq = d.seq, action = d.action }
	local avant = L.Copier(r)
	local ok, code = false, nil
	if d.action == "poser" then ok, code = L.Poser(g, r, d.id, d.j, d.de)
	elseif d.action == "jauge" then ok, code = L.Jauge(g, r, d.id, d.j)
	elseif d.action == "inverser" then ok, code = L.Inverser(g, r, d.id)
	elseif d.action == "retirer" then ok, code = L.Retirer(g, r, d.id)
	elseif d.action == "annuler" then
		local h = table.remove(self.hist)
		if h then self.r = h; ok = true else code = "rien_a_annuler" end
	elseif d.action == "activer" then
		local E = L.Evaluer(g, r)
		if E.valide and ETAPES[self.etape or 1].boutons.activer and self.mode == "etape" then ok = true; rep.code = "victoire"
		elseif not E.valide then code = "invalide"; rep.problemes = E.problemes
		else code = "terminee" end
	else
		code = "terminee"
	end
	if ok and (d.action == "poser" or d.action == "jauge" or d.action == "inverser" or d.action == "retirer") then
		table.insert(self.hist, avant)
		if #self.hist > 60 then table.remove(self.hist, 1) end
	end
	rep.ok = ok
	if not ok then rep.code = code end
	rep.etat = self:etat()
	local j = self.jeton
	task.defer(function()
		if j == self.jeton and not an.detruit and not self.termine then an:SurMessage(rep) end
	end)
end

-- ================= deroulement =================
function Tu:Demarrer(premier)
	local an = self.an
	if an.detruit then return end
	self.premier = premier and true or false
	self:installer(1)
	self.mode = self.premier and "accueil" or "etape"
	self.bloque = self.premier
	an.marges = an:disposer(true) -- carte, main, accueil et marges de la camera (Tu:Disposer)
	self:majCarte(true)
end

-- place l'etape k : carte, reseau de depart, boutons utiles ; jamais d'attente du reseau
function Tu:installer(k)
	local an = self.an
	local def = ETAPES[k]
	self.etape = k
	self.faits = {}
	self.reussi = false
	self.indice = 0
	self.info = nil
	self.coutDepart = nil
	self.selectionSeule = def.selectionSeule or false
	self.cleCarte = nil
	self.phaseId += 1
	local carte = L.DepuisTexte(Tu.CARTES[def.carte], false, def.budget)
	self.pub = publique(carte)
	self.g = L.Preparer(carte)
	self.r = {}
	for _, c in ipairs(def.depart or {}) do
		local id = L.Lien(self.g, c[1], c[2])
		if id then L.Poser(self.g, self.r, id, c[3], L.DepuisNom(5, c[1])) end
	end
	self.hist = {}
	an.fini = false
	an.verifEnCours = false
	an.attente = {}
	an.poses = 0
	an.glisse, an.survol, an.localisation = nil, nil, nil
	an.sel, an.selLien = nil, nil
	an:effacerApercu()
	if an.vue then an.vue = false; an:appliquerVue(false) end
	an:fermerDiagnostic()
	an.cleEtat, an.cleLegende = nil, nil
	an.etatMaxL, an.etatAuto, an.etatForce, an.etatReplie = nil, nil, nil, nil
	an:recevoirEtat(self:etat())
	an:reconstruire()
	-- les marges de la camera changent quand le diagnostic devient disponible (etapes 4 a 6)
	local avecDiag = (def.boutons and def.boutons.diagnostic) and true or false
	if avecDiag ~= (self.avecDiag or false) and an.ui and an.ui.ecran then
		self.avecDiag = avecDiag
		self.ecranConnu = nil
		an.marges = an:disposer(true)
	end
	self.avecDiag = avecDiag
	an:recentrer()
	an.curseur = (k == 1) and 8 or an.curseur
	self.coutDepart = an.eval and an.eval.cout
	self:appliquerBoutons()
end

-- passage d'une etape a une autre (ou redemarrage) : fondu court, puis installation ; un jeton ignore les rappels anciens
function Tu:aller(k)
	local an = self.an
	if self.termine or an.detruit then return end
	self.jeton += 1
	local j = self.jeton
	self:fermerPause()
	self:fermerFinale()
	self.mode = "transition"
	self.bloque = true
	self.garde = os.clock() + 1.5
	self.cible = k
	self:fondu(0.4, 0.16)
	task.delay(0.18, function()
		if j ~= self.jeton or an.detruit or self.termine then return end
		self:finAller(k)
	end)
end
function Tu:finAller(k)
	local an = self.an
	self.garde = nil
	local ok, err = pcall(self.installer, self, k)
	if not ok then warn("[AzureNetwork] tutoriel : etape " .. tostring(k) .. " : " .. tostring(err)) end
	self.mode = "etape"
	self.bloque = false
	self:fondu(1, 0.35)
	self:majCarte(true)
	K.son(an.SONS.souffle, 0.16, 1.25)
end

function Tu:recommencerEtape() self:aller(self.etape or 1) end
function Tu:passerEtape()
	if (self.etape or 1) < NB then self:aller((self.etape or 1) + 1) else self:finale(false) end
end

-- fin du tutoriel : rappel unique, differe (le client commun detruit alors ce moteur)
-- (15/12/2026, D-66) suite = "jouer" : le client commun lance une vraie partie (CONFIG.TUTO_JOUER_DIRECT) ; sinon menu
function Tu:terminer(passe, suite)
	if self.termine then return end
	self.termine = true
	self.bloque = true
	local an = self.an
	task.defer(function()
		if an.detruit then return end
		local r = self.rappel
		self.rappel = nil
		if r then r(passe, suite) end
	end)
end

-- etape reussie : petite vague sur les conduits, son, explication ; le plateau attend "Continuer"
function Tu:reussir()
	local an = self.an
	self.reussi = true
	self.bloque = true
	an.survol = nil -- (fiche de survol perimee apres la reussite)
	an:deselectionner()
	an:fermerDiagnostic()
	local k = 0
	for _, c in pairs(an.conduits or {}) do k += 1; pcall(Fx.Eclat, c.conduit, 0.08 * k) end
	K.son(an.SONS.pose, 0.22, 1.35)
	task.delay(0.12, function() if not an.detruit then K.son(an.SONS.pose, 0.18, 1.7) end end)
	self:majCarte(true)
	if self.carte then I.Pop(self.carte, 1.04) end
end

-- appele par AN:victoire (etape 6 activee) : la vague du jeu a deja demarre
function Tu:Victoire()
	local j = self.jeton
	self.bloque = true
	self.faits[2] = true
	self:majCarte(true)
	task.delay(0.55, function()
		if j ~= self.jeton or self.an.detruit or self.termine then return end
		self:finale(true)
	end)
end

-- ================= boucle (toutes les 0,1 s) =================
function Tu:Maj()
	local an = self.an
	if self.termine or an.detruit then return end
	if self.e and self.e.passer then self:terminer(true) return end
	-- garde-fou : une transition ne dure jamais plus de 1,5 s
	if self.mode == "transition" and self.garde and os.clock() > self.garde then
		self.jeton += 1
		self:finAller(self.cible or self.etape or 1)
		return
	end
	if self.mode ~= "etape" or self.reussi or not self.etape then self:majCarte(); return end
	local def = ETAPES[self.etape]
	local E = an.eval
	for k, s in ipairs(def.sous) do
		if s.vivant then
			self.faits[k] = s.ok(self) and true or false
		elseif not self.faits[k] then
			local tous = true
			for kk = 1, k - 1 do if not self.faits[kk] then tous = false end end
			if tous and s.ok(self) then
				self.faits[k] = true
				if self.etape == 5 and k == 2 and E then
					local id = self:lien("C4", "E4")
					if not self.r[id] then self.info = "Matériel " .. tostring(self.coutDepart or 11) .. " → " .. E.cout .. " : retirer un conduit rend le matériel correspondant." end
				end
				K.son(an.SONS.selection, 0.18, 1.6)
			end
		end
	end
	local tous = true
	for k = 1, #def.sous do if not self.faits[k] then tous = false end end
	if tous and self.etape < NB then self:reussir() return end
	self:majCarte()
end

-- remarque sur une erreur volontaire (faits et regle, jamais la solution)
function Tu:remarque()
	local E = self.an.eval
	if not E or (self.etape or 1) < 2 or self.reussi then return nil end
	-- etape 5 : tant que le diagnostic n'a pas ete lu, la consigne suffit (pas de doublon)
	if self.etape == 5 and not self.faits[2] then return nil end
	local par = {}
	for _, p in ipairs(E.problemes) do par[p.code] = par[p.code] or p end
	local p = par.surregime
	if p then return "Le générateur " .. nomCase(p.i) .. " engage " .. p.v .. " pour " .. p.d .. " produits : il ne peut pas donner plus que sa production.", T.alerte end
	p = par.phare_trop
	if p then return "Le phare " .. nomCase(p.i) .. " reçoit " .. p.v .. " pour une demande de " .. p.d .. " : chaque phare doit recevoir exactement sa demande.", T.alerte end
	p = par.fuite
	if p then return "Le relais " .. nomCase(p.i) .. " reçoit " .. p.v .. " mais n'en envoie que " .. p.d .. " : toute énergie reçue par un relais doit être redistribuée.", T.ambre end
	p = par.deficit
	if p then return "Le relais " .. nomCase(p.i) .. " doit envoyer " .. p.d .. " mais ne reçoit que " .. p.v .. " : un relais ne crée pas d'énergie.", T.ambre end
	p = par.budget
	if p then return "Matériel dépassé (" .. p.v .. " / " .. p.d .. ") : retirer un conduit rend le matériel correspondant.", T.alerte end
	if par.croisement then return "Deux conduits se croisent : hors d'un échangeur, c'est impossible.", T.alerte end
	if par.boucle then return "Le réseau forme une boucle : l'énergie ne doit pas tourner en rond.", T.alerte end
	return nil
end

-- ================= mise en page (apres chaque Interface:Disposer) =================
local LARG = 352
function Tu:Disposer(m, force)
	local an = self.an
	local ui = an.ui
	if not ui or not ui.ecran or self.termine then return m end
	if ui.ecran == self.ecranConnu and not force then return self.marges or m end
	self.ecranConnu = ui.ecran
	local u = ui.u
	self.larg = (ui.mode == "barres") and u(LARG) or u(240)
	-- fiche en bas a gauche, sous la carte du tutoriel (la legende y est masquee) : la droite reste au diagnostic
	if ui.mode == "barres" and ui.z.fiche then
		ui.z.fiche.AnchorPoint = Vector2.new(0, 1)
		ui.z.fiche.Position = v2(ui.pad, ui.H - u(24) - u(86) - u(14))
	end
	-- QUITTER -> QUITTER LE TUTORIEL (ouvre la pause)
	if ui.z.quitter then
		for _, x in ipairs(ui.z.quitter:GetChildren()) do if x:IsA("TextLabel") then x.Text = "QUITTER LE TUTORIEL" end end
	end
	for _, p in pairs(ui.z.pastilles or {}) do p.Visible = false end
	self:appliquerBoutons()
	self.carte = nil
	self.cleCarte = nil
	self:majCarte(true)
	self:construireMain()
	if self.pause then self:ouvrirPause() end
	if self.mode == "accueil" then self:ouvrirAccueil() end
	if self.mode == "final" then self:finale(self.victoireFinale, true) end
	-- marges de la camera : la grille reste entre la carte du tutoriel (gauche) et la fiche (droite)
	local m2 = table.clone(m or {})
	if ui.mode == "barres" then
		m2.gauche = math.max(m2.gauche or 0, (ui.pad + math.max(self.larg, u(370)) + u(14)) / ui.W) -- carte (352) et fiche (370) a gauche
		-- etapes avec diagnostic : le panneau (420 de large) ne doit pas couvrir la derniere colonne
		local def = self.etape and ETAPES[self.etape]
		if def and def.boutons and def.boutons.diagnostic then m2.droite = math.max(m2.droite or 0, (u(26) + u(420) + u(14)) / ui.W); m2.fovMax = 80 end
	end
	self.marges = m2
	an.cadre = nil
	return m2
end

function Tu:appliquerBoutons()
	local ui = self.an.ui
	if not ui or not ui.z or not ui.z.boutons then return end
	local vis = (ETAPES[self.etape or 1] or {}).boutons or {}
	-- fin du tutoriel : aucune commande de plateau sous le bandeau (Activer, Annuler...)
	local fin = self.mode == "final"
	if fin then vis = {} end
	if ui.z.dock then ui.z.dock.Visible = not fin end
	for cle, b in pairs(ui.z.boutons) do b.bouton.Visible = vis[cle] == true end
	if ui.z.dock and ui.mode == "barres" then
		for _, x in ipairs(ui.z.dock:GetChildren()) do
			if x.ClassName == "Frame" then x.Visible = vis.activer == true end
		end
	end
end

-- ================= briques d'interface (meme direction artistique que l'interface Azure) =================
local function texte(parent, txt, taille, couleur, police, props)
	local t = K.new("TextLabel", { BackgroundTransparency = 1, Text = txt or "", TextSize = math.floor(taille + 0.5), FontFace = police or P_N,
		TextColor3 = couleur or T.texte, RichText = true, Size = v2(10, taille + 6) }, parent)
	t:SetAttribute("APTaille", t.TextSize)
	for k, v in pairs(props or {}) do t[k] = v end
	return t
end
local function verre(parent, props, rayon, opaque)
	local f = K.new("Frame", { BackgroundColor3 = T.nuit, BackgroundTransparency = opaque and 0.08 or 0.22, BorderSizePixel = 0, Active = true }, parent)
	K.new("UICorner", { CornerRadius = UDim.new(0, rayon or 16) }, f)
	K.new("UIStroke", { Color = T.filet, Transparency = 0.45, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f)
	K.new("UIGradient", { Rotation = 90, Color = ColorSequence.new(RGB(22, 36, 78), RGB(6, 10, 26)) }, f)
	for k, v in pairs(props or {}) do f[k] = v end
	return f
end
local function liste(parent, sens, ecart, alignH, alignV)
	return K.new("UIListLayout", { FillDirection = sens or Enum.FillDirection.Vertical, Padding = UDim.new(0, ecart or 0),
		SortOrder = Enum.SortOrder.LayoutOrder, HorizontalAlignment = alignH or Enum.HorizontalAlignment.Left,
		VerticalAlignment = alignV or Enum.VerticalAlignment.Top }, parent)
end
local function marge(parent, g, d, h, b)
	return K.new("UIPadding", { PaddingLeft = UDim.new(0, g), PaddingRight = UDim.new(0, d or g), PaddingTop = UDim.new(0, h or 0), PaddingBottom = UDim.new(0, b or h or 0) }, parent)
end
Tu.Texte, Tu.Verre, Tu.Liste, Tu.Marge = texte, verre, liste, marge

-- bouton du tutoriel : libelle, icone facultative, touche affichee (sauf au toucher)
function Tu:bouton(parent, nom, libelle, props, style, chipNom, icone)
	local ui = self.an.ui
	local u = ui.u
	local p = props or {}
	local b = ui:bouton(parent, nom, { LayoutOrder = p.LayoutOrder or 1, Size = p.Size or v2(0, p.hauteur or ui:ut(44)), AutomaticSize = p.Size and Enum.AutomaticSize.None or Enum.AutomaticSize.X }, style)
	if p.ZIndex then b.ZIndex = p.ZIndex end
	marge(b, u(style == "or" and 20 or 14))
	liste(b, Enum.FillDirection.Horizontal, u(8), p.Size and Enum.HorizontalAlignment.Center or nil, Enum.VerticalAlignment.Center)
	local coul = (style == "or") and T.sombreOr or ((style == "rouge") and T.alerte or T.texte)
	if style == "rouge" then local s = b:FindFirstChildOfClass("UIStroke"); if s then s.Color = T.alerte end end
	if icone then
		if string.sub(icone, 1, 3) == "7b:" then Ai.Picto(b, string.sub(icone, 4), coul, { Size = v2(u(17), u(17)), LayoutOrder = 0 })
		else I.Icone(b, icone, u(17), (style == "or") and T.sombreOr or T.azurp, { LayoutOrder = 0 }) end
	end
	local ts = p.taille or ((self.an.ui.mode == "barres") and 15 or 14)
	texte(b, libelle, u(ts), coul, (style == "or") and P_B or P_G, { Size = v2(0, u(ts + 4)), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, ZIndex = b.ZIndex })
	local ch = chipNom and self.an.appareil ~= "tactile" and self:chip(chipNom)
	if ch then
		local c = K.new("Frame", { BackgroundTransparency = 1, LayoutOrder = 3, Size = v2(0, u(20)), AutomaticSize = Enum.AutomaticSize.X, ZIndex = b.ZIndex }, b)
		K.new("UICorner", { CornerRadius = UDim.new(0, u(5)) }, c)
		K.new("UIStroke", { Color = (style == "or") and T.sombreOr or T.azurp, Transparency = 0.55, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, c)
		marge(c, u(5))
		texte(c, ch, u(11), (style == "or") and T.sombreOr or T.doux, P_G, { Size = v2(0, u(20)), AutomaticSize = Enum.AutomaticSize.X, ZIndex = b.ZIndex })
	end
	return b
end

-- ================= carte du tutoriel (gauche ; telephone : colonne de gauche, repliee quand la fiche s'ouvre) =================
function Tu:majCarte(force)
	local an = self.an
	local ui = an.ui
	if not ui or not ui.ecran or self.termine then return end
	local visible = self.mode == "etape" or self.mode == "transition"
	local def = ETAPES[self.etape or 1]
	local courant
	for k = 1, #def.sous do if not self.faits[k] then courant = k; break end end
	local replie = ui.mode ~= "barres" and ui.cache.fiche ~= nil and not self.reussi
	local rq, rqCoul = self:remarque()
	if self.etape == NB and self.indice > 0 then rq, rqCoul = "Indice : " .. INDICES[(self.indice - 1) % #INDICES + 1], T.azurp end
	local cle = table.concat({ tostring(visible), self.etape or 0, tostring(courant), tostring(self.reussi), tostring(replie), rq or "", self.info or "",
		an.appareil, ui.mode, tostring(self.faits[1]), tostring(self.faits[2]), tostring(self.faits[3]) }, "|")
	if not force and cle == self.cleCarte and self.carte and self.carte.Parent then return end
	self.cleCarte = cle
	if self.carte then self.carte:Destroy(); self.carte = nil end
	if not visible then return end
	local u = ui.u
	local barres = ui.mode == "barres"
	local larg = self.larg or u(LARG)
	local interieur = larg - u(36)
	local y
	if barres then y = ui.hautGauche + u(64)
	else
		local col = ui.z.colonneG
		y = (col and col.Position.Y.Offset or u(80)) + u(52) + u(10)
	end
	local c = verre(ui.ecran, { Name = "TutorielCarte", Position = v2(ui.pad, y), Size = v2(larg, 0), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 3 }, u(18), true)
	marge(c, u(18), u(18), u(14), u(16))
	liste(c, Enum.FillDirection.Vertical, u(barres and 9 or 7))
	self.carte = c
	local ts = barres and 15 or 14
	-- en-tete : etape et progression
	local tete = K.new("Frame", { BackgroundTransparency = 1, Size = v2(interieur, u(18)), LayoutOrder = 1 }, c)
	-- carte etroite (telephone) : en-tete court et pastilles plus petites, sans chevauchement
	texte(tete, (barres and "TUTORIEL  ·  ÉTAPE " or "ÉTAPE ") .. self.etape .. " / " .. NB, u(12), T.orp, P_B, { Size = UDim2.new(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Left })
	local pl = barres and 14 or 9
	local pips = K.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = v2(u(NB * (pl + 4)), u(5)) }, tete)
	liste(pips, Enum.FillDirection.Horizontal, u(4), Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
	for k = 1, NB do
		local pf = K.new("Frame", { LayoutOrder = k, BorderSizePixel = 0, Size = v2(u(pl), u(5)),
			BackgroundColor3 = (k < self.etape or (k == self.etape and self.reussi)) and T.azur or ((k == self.etape) and T.orp or RGB(60, 80, 120)) }, pips)
		K.new("UICorner", { CornerRadius = UDim.new(1, 0) }, pf)
	end
	texte(c, def.titre, u(barres and 22 or 18), T.texte, P_G, { Size = v2(interieur, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2 })
	local function ligne(ordre, txt, coul, picto, taille, police)
		local row = K.new("Frame", { BackgroundTransparency = 1, Size = v2(interieur, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = ordre }, c)
		local dec = 0
		if picto and string.sub(picto, 1, 2) == "i:" then I.Icone(row, string.sub(picto, 3), u(taille + 2), coul, { Position = v2(0, u(1)) }); dec = u(taille + 10)
		elseif picto then Ai.Picto(row, picto, coul, { Size = v2(u(taille + 2), u(taille + 2)), Position = v2(0, u(1)) }); dec = u(taille + 10) end
		texte(row, txt, u(taille), coul or T.texte, police or P_N, { Position = v2(dec, 0), Size = v2(interieur - dec, 0), AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left })
		return row
	end
	local s = courant and def.sous[courant]
	if self.reussi then
		ligne(100, "ÉTAPE RÉUSSIE", T.ok, "ok", ts, P_B)
		local txt = def.reussite and def.reussite(self) or ""
		ligne(101, txt, T.texte, nil, ts)
		local r = K.new("Frame", { BackgroundTransparency = 1, Size = v2(interieur, ui:ut(46)), LayoutOrder = 102 }, c)
		liste(r, Enum.FillDirection.Horizontal, u(8), nil, Enum.VerticalAlignment.Center)
		self:bouton(r, "tuto_continuer", (self.etape < NB) and "Continuer" or "Terminer", { LayoutOrder = 1 }, "or", "continuer", "passer")
		return
	end
	if s and not replie then
		local corps = type(s.texte) == "function" and s.texte(self) or s.texte
		ligne(3, corps, T.doux, nil, ts)
	end
	-- objectifs (coches)
	for k, so in ipairs(def.sous) do
		if not replie or k == courant then
			local fait = self.faits[k]
			local coul = fait and T.ok or ((k == courant) and T.texte or RGB(120, 136, 170))
			ligne(40 + k, so.objectif(self), coul, fait and "ok" or ((k == courant) and "fleche" or "rond_contour"), ts, (k == courant) and P_G or P_N)
		end
	end
	if replie then return end
	if self.info then ligne(60, self.info, T.azurp, "i:materiel", ts - 1) end
	if rq then ligne(70, rq, rqCoul or T.ambre, (rqCoul == T.azurp) and "aide" or "manque", ts - 1) end
	-- actions de l'etape
	local r = K.new("Frame", { BackgroundTransparency = 1, Size = v2(interieur, 0), LayoutOrder = 90 }, c)
	K.new("UIGridLayout", { CellSize = v2(barres and math.floor((interieur - u(8)) / 2) or interieur, ui:ut(40)), CellPadding = v2(u(8), u(8)),
		SortOrder = Enum.SortOrder.LayoutOrder }, r)
	local tb = 13
	self:bouton(r, "tuto_recommencer", barres and "Recommencer" or "Recommencer l'étape", { LayoutOrder = 1, Size = v2(10, 10), taille = tb }, nil, "recommencer", "recommencer")
	self:bouton(r, "tuto_passer", barres and "Passer l'étape" or "Passer l'étape", { LayoutOrder = 2, Size = v2(10, 10), taille = tb }, nil, "passer", "passer")
	if def.indice then
		self:bouton(r, "tuto_indice", "Indice", { LayoutOrder = 3, Size = v2(10, 10), taille = tb }, nil, "indice", "7b:aide")
	end
	-- hauteur de la grille
	local n = def.indice and 3 or 2
	local lignes = barres and math.ceil(n / 2) or n
	r.Size = v2(interieur, lignes * ui:ut(40) + (lignes - 1) * u(8))
end

-- ================= main fantome =================
function Tu:construireMain()
	local ui = self.an.ui
	if self.main then self.main:Destroy(); self.main = nil end
	if not ui.ecran then return end
	local u = ui.u
	local h = K.new("Frame", { Name = "TutorielMain", BackgroundTransparency = 1, Size = v2(u(64), u(64)), AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, ZIndex = 6, Active = false }, ui.ecran)
	local anneau = K.new("Frame", { Name = "Anneau", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = v2(u(34), u(34)), ZIndex = 6 }, h)
	K.new("UICorner", { CornerRadius = UDim.new(1, 0) }, anneau)
	self.anneauTrait = K.new("UIStroke", { Color = T.orp, Thickness = u(3), Transparency = 0.2 }, anneau)
	self.anneau = anneau
	local doigt = Ai.Picto(h, "doigt", RGB(246, 232, 200), { Size = v2(u(52), u(52)), AnchorPoint = Vector2.new(0.3, 0.05), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 7 })
	self.doigt = doigt
	self.main = h
end

local function versEcran(an, p3)
	local ui = an.ui
	local cam = workspace.CurrentCamera
	-- AbsolutePosition est toujours compte sous la barre Roblox (meme avec IgnoreGuiInset) : WorldToScreenPoint
	-- donne les memes coordonnees (constate le 14/12/2026 : WorldToViewportPoint placait la main 58 px trop bas)
	local p = cam:WorldToScreenPoint(p3)
	if p.Z <= 0 then return nil end
	local e = ui.ecran
	local k = ui:ecranEchelle()
	return Vector2.new((p.X - e.AbsolutePosition.X) / k, (p.Y - e.AbsolutePosition.Y) / k)
end

-- chaque image : la main suit sa cible (tour, conduit, bouton) ; glissement anime de A vers B
function Tu:Image()
	local an = self.an
	local h = self.main
	if not h or not h.Parent then return end
	local cible
	if self.mode == "etape" and not self.reussi and not self.bloque and not an.confirmation and an.monde then
		local def = ETAPES[self.etape or 1]
		for k = 1, #def.sous do
			if not self.faits[k] then local s = def.sous[k]; cible = s.main and s.main(self); break end
		end
	end
	if not cible then h.Visible = false; return end
	local hauteur = function(i) local e = an.carte.cases[i]; return (e and Ai.HAUT[e.t] or 4) * 0.55 end
	local pos
	local t = os.clock()
	local appui = 0
	if cible.tour then
		pos = versEcran(an, Wm.Point(an.monde, cible.tour) + V(0, hauteur(cible.tour), 0))
		appui = 0.5 + 0.5 * math.sin(t * 5)
	elseif cible.glisse then
		local a = versEcran(an, Wm.Point(an.monde, cible.glisse[1]) + V(0, hauteur(cible.glisse[1]), 0))
		local b = versEcran(an, Wm.Point(an.monde, cible.glisse[2]) + V(0, hauteur(cible.glisse[2]), 0))
		if a and b then
			local c = (t % 2.4) / 2.4
			local e = math.clamp((c - 0.2) / 0.55, 0, 1)
			e = e * e * (3 - 2 * e)
			pos = a:Lerp(b, e)
			appui = (c < 0.2 or c > 0.85) and 0 or 1
		end
	elseif cible.lien and an.g and an.g.liens[cible.lien] then
		local lk = an.g.liens[cible.lien]
		pos = versEcran(an, (Wm.Point(an.monde, lk.a) + Wm.Point(an.monde, lk.b)) / 2 + V(0, 0.6, 0))
		appui = 0.5 + 0.5 * math.sin(t * 5)
	elseif cible.gui and cible.gui.Parent and cible.gui.Visible then
		local e = an.ui.ecran
		local k = an.ui:ecranEchelle()
		local g = cible.gui
		pos = (g.AbsolutePosition + g.AbsoluteSize / 2 - e.AbsolutePosition) / k
		appui = 0.5 + 0.5 * math.sin(t * 5)
	end
	if not pos then h.Visible = false; return end
	h.Visible = true
	h.Position = v2(pos.X, pos.Y)
	local u = an.ui.u
	if self.doigt then self.doigt.Position = UDim2.new(0.5, 0, 0.5, u(4 + 6 * (1 - appui))) end
	if self.anneau then
		local s = u(24 + 22 * appui)
		self.anneau.Size = v2(s, s)
		self.anneauTrait.Transparency = 0.15 + 0.6 * appui
	end
end

-- ================= voile de transition (sous l'interface, au-dessus de la scene 3D) =================
function Tu:fondu(cible, duree)
	local an = self.an
	if not an.scene then return end
	if not self.voile or not self.voile.Parent then
		self.voile = K.new("Frame", { Name = "TutorielVoile", BackgroundColor3 = RGB(3, 6, 16), BackgroundTransparency = 1, BorderSizePixel = 0,
			Position = UDim2.fromScale(-1, -1), Size = UDim2.fromScale(3, 3), ZIndex = 19, Active = false }, an.scene)
	end
	TweenService:Create(self.voile, TweenInfo.new(duree or 0.2, Enum.EasingStyle.Quad), { BackgroundTransparency = cible }):Play()
end

-- ================= panneaux : accueil, pause, final =================
local function voileModal(self, nom)
	local ui = self.an.ui
	local v = K.new("Frame", { Name = nom, BackgroundColor3 = RGB(3, 6, 16), BackgroundTransparency = 0.5, BorderSizePixel = 0, Size = v2(ui.W, ui.H), ZIndex = 7, Active = true }, ui.ecran)
	return v
end

function Tu:ouvrirAccueil()
	local an = self.an
	local ui = an.ui
	self.mode = "accueil"
	self.bloque = true
	if self.accueil then self.accueil:Destroy() end
	if not ui.ecran then return end
	local u = ui.u
	local v = voileModal(self, "TutorielAccueil")
	self.accueil = v
	local larg = math.min(u(620), ui.W - 2 * ui.pad)
	local c = verre(v, { AnchorPoint = Vector2.new(0.5, 0.5), Position = v2(ui.W / 2, ui.H / 2), Size = v2(larg, 0), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 8 }, u(22), true)
	marge(c, u(32), u(32), u(26), u(26))
	liste(c, Enum.FillDirection.Vertical, u(12), Enum.HorizontalAlignment.Center)
	local li = larg - u(64)
	texte(c, "A Z U R E   N E T W O R K", u(14), T.orp, P_G, { Size = v2(li, u(18)), LayoutOrder = 1, ZIndex = 9 })
	texte(c, "Bienvenue à l'Observatoire des Flux", u(26), T.texte, P_G, { Size = v2(li, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 2, ZIndex = 9 })
	texte(c, "Rétablissez le réseau d'énergie : chaque phare doit recevoir exactement l'énergie qu'il demande.", u(16), T.doux, P_N,
		{ Size = v2(li, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 3, ZIndex = 9 })
	texte(c, "Un tutoriel interactif vous montre l'essentiel en 1 à 3 minutes, sans chronomètre. Il reste accessible depuis le menu.", u(15), T.doux, P_N,
		{ Size = v2(li, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 4, ZIndex = 9 })
	local r = K.new("Frame", { BackgroundTransparency = 1, Size = v2(li, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 5 }, c)
	liste(r, ui.mode == "barres" and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical, u(12), Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	self:bouton(r, "tuto_direct", "Jouer directement", { LayoutOrder = 1, ZIndex = 9 }, nil, "direct", "passer")
	self:bouton(r, "tuto_commencer", "Commencer le tutoriel", { LayoutOrder = 2, ZIndex = 9 }, "or", "commencer", "activer")
	self:bouton(c, "regles", "Toutes les règles", { LayoutOrder = 6, ZIndex = 9, taille = 13 }, nil, "regles", "7b:aide")
	I.Pop(c, 1.04)
end

function Tu:fermerAccueil()
	if self.accueil then self.accueil:Destroy(); self.accueil = nil end
end

function Tu:ouvrirPause()
	local an = self.an
	local ui = an.ui
	if self.mode ~= "etape" or self.termine then return end
	self.pause = true
	self.bloque = true
	if self.pauseCadre then self.pauseCadre:Destroy() end
	if not ui.ecran then return end
	local u = ui.u
	local v = voileModal(self, "TutorielPause")
	self.pauseCadre = v
	local larg = math.min(u(460), ui.W - 2 * ui.pad)
	local c = verre(v, { AnchorPoint = Vector2.new(0.5, 0.5), Position = v2(ui.W / 2, ui.H / 2), Size = v2(larg, 0), AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 8 }, u(20), true)
	marge(c, u(28), u(28), u(22), u(24))
	liste(c, Enum.FillDirection.Vertical, u(10), Enum.HorizontalAlignment.Center)
	local li = larg - u(56)
	texte(c, "TUTORIEL EN PAUSE", u(22), T.orp, P_G, { Size = v2(li, u(28)), LayoutOrder = 1, ZIndex = 9 })
	texte(c, "Étape " .. (self.etape or 1) .. " / " .. NB .. "  ·  rien n'est perdu", u(14), T.doux, P_N, { Size = v2(li, u(20)), LayoutOrder = 2, ZIndex = 9 })
	local function b(ordre, nom, lib, style, ch, ic)
		self:bouton(c, nom, lib, { LayoutOrder = ordre, Size = v2(li, ui:ut(46)), ZIndex = 9 }, style, ch, ic)
	end
	b(3, "tuto_reprendre", "Continuer", "or", "reprendre", "passer")
	b(4, "tuto_recommencer", "Recommencer l'étape", nil, "recommencer", "recommencer")
	b(5, "tuto_passer", (self.etape or 1) < NB and "Passer l'étape" or "Terminer le tutoriel", nil, "passer", "passer")
	-- (15/12/2026, D-66, K-35) dans la pause, H ouvre les regles : l'indice garde son bouton, sans touche affichee
	if ETAPES[self.etape or 1].indice then b(6, "tuto_indice", "Indice", nil, nil, "7b:aide") end
	b(7, "regles", "Toutes les règles", nil, (an.appareil == "clavier") and "regles" or nil, "7b:aide")
	b(8, "tuto_quitter", "Quitter le tutoriel", "rouge", "quitter", "quitter")
	I.Pop(c, 1.04)
end

function Tu:fermerPause()
	self.pause = false
	if self.pauseCadre then self.pauseCadre:Destroy(); self.pauseCadre = nil end
	if self.mode == "etape" and not self.reussi then self.bloque = false end
end

-- celebration finale : vague (AN:victoire), bandeau qui s'ouvre avec un reflet, eclats dores, retour sonore
function Tu:finale(victoire, reconstruction)
	local an = self.an
	local ui = an.ui
	if self.termine or not ui.ecran then return end
	self:fermerPause()
	self:fermerAccueil()
	self.mode = "final"
	self.bloque = true
	self.victoireFinale = victoire
	self:appliquerBoutons()
	if self.carte then self.carte:Destroy(); self.carte = nil end
	if self.main then self.main.Visible = false end
	self:fermerFinale()
	local u, W, H = ui.u, ui.W, ui.H
	local barres = ui.mode == "barres"
	local fond = K.new("Frame", { Name = "TutorielFinal", BackgroundTransparency = 1, Size = v2(W, H), ZIndex = 7, Active = true }, ui.ecran)
	self.finalCadre = fond
	local hb = barres and u(300) or math.min(u(330), H - 2 * ui.pad)
	local b = K.new("Frame", { Name = "Bandeau", BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = v2(W / 2, H * 0.46), Size = v2(W, hb),
		BackgroundColor3 = T.nuit, BackgroundTransparency = 0.12, ZIndex = 7, ClipsDescendants = true }, fond)
	K.new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0),
		NumberSequenceKeypoint.new(0.8, 0), NumberSequenceKeypoint.new(1, 1) }) }, b)
	for _, yy in ipairs({ 0, 1 }) do
		K.new("Frame", { BorderSizePixel = 0, BackgroundColor3 = T.filet, BackgroundTransparency = 0.25, Position = UDim2.new(0, 0, yy, -yy), Size = UDim2.new(1, 0, 0, 1), ZIndex = 8 }, b)
	end
	-- reflet qui traverse le bandeau
	local reflet = K.new("Frame", { BorderSizePixel = 0, BackgroundColor3 = RGB(255, 240, 205), BackgroundTransparency = 0.82, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(-0.2, 0, 0.5, 0), Size = UDim2.new(0, u(220), 1.6, 0), Rotation = 18, ZIndex = 8 }, b)
	K.new("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.2), NumberSequenceKeypoint.new(1, 1) }) }, reflet)
	local bloc = K.new("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 9 }, b)
	liste(bloc, Enum.FillDirection.Vertical, u(barres and 10 or 7), Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	local li = math.min(W - 2 * ui.pad, u(900))
	local titre = texte(bloc, victoire and "RÉSEAU RÉTABLI" or "TUTORIEL TERMINÉ", u(barres and 46 or 36), T.orp, P_G, { Size = v2(li, u(barres and 54 or 42)), LayoutOrder = 1, ZIndex = 10 })
	texte(bloc, victoire and "Tutoriel terminé : vous connaissez l'essentiel d'Azure Network." or "Vous pourrez revoir le tutoriel à tout moment depuis le menu.",
		u(barres and 18 or 16), T.texte, P_N, { Size = v2(li, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 2, ZIndex = 10 })
	texte(bloc, "Échangeurs, pertes d'énergie, nœuds instables et avaries vous seront présentés à leur découverte.", u(barres and 15 or 13), T.doux, P_N,
		{ Size = v2(li, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 3, ZIndex = 10 })
	-- (15/12/2026, D-66) trois choix : JOUER EN NORMAL (principal, dore, plus grand, au centre), REVOIR LE TUTORIEL, RETOUR AU MENU.
	-- ~~Toutes les regles / Revoir le tutoriel / Jouer~~ (les regles restent dans le menu : bouton RÈGLES)
	local hP = ui:ut(barres and 58 or 52)
	local r = K.new("Frame", { BackgroundTransparency = 1, Size = v2(li, hP + u(4)), LayoutOrder = 4, ZIndex = 10 }, bloc)
	liste(r, Enum.FillDirection.Horizontal, u(barres and 16 or 10), Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	self:bouton(r, "tuto_revoir", "Revoir le tutoriel", { LayoutOrder = 1, ZIndex = 10 }, nil, "revoir", "recommencer")
	self:bouton(r, "tuto_jouer", "Jouer en Normal", { LayoutOrder = 2, ZIndex = 10, hauteur = hP, taille = barres and 19 or 16 }, "or", "jouer", "activer")
	self:bouton(r, "tuto_menu", "Retour au menu", { LayoutOrder = 3, ZIndex = 10 }, nil, "menu", "quitter")
	if reconstruction then return end
	-- apparition : le bandeau s'ouvre a partir d'une ligne, le titre grandit, le reflet passe, puis les eclats
	b.Size = v2(W, 2)
	TweenService:Create(b, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = v2(W, hb) }):Play()
	local sc = K.new("UIScale", { Scale = 0.82 }, titre)
	titre.TextTransparency = 1
	task.delay(0.15, function()
		if not titre.Parent then return end
		TweenService:Create(sc, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
		TweenService:Create(titre, TweenInfo.new(0.35), { TextTransparency = 0 }):Play()
	end)
	TweenService:Create(reflet, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0.35), { Position = UDim2.new(1.2, 0, 0.5, 0) }):Play()
	-- retour sonore : accord clair en trois notes (sons deja utilises par le jeu)
	K.son(an.SONS.pose, 0.3, 1.2)
	task.delay(0.14, function() if not an.detruit then K.son(an.SONS.pose, 0.28, 1.5) end end)
	task.delay(0.3, function() if not an.detruit then K.son(an.SONS.pose, 0.3, 1.8) end end)
	-- eclats dores (decoratifs)
	local rng = Random.new(8)
	for vague = 0, 2 do
		task.delay(0.35 + vague * 0.45, function()
			if not fond.Parent then return end
			for _ = 1, 9 do
				local s = u(rng:NextInteger(6, 12))
				local x = rng:NextNumber(0.18, 0.82) * W
				local y0 = H * 0.46 + rng:NextNumber(-0.35, 0.35) * hb
				local e = K.new("Frame", { BorderSizePixel = 0, BackgroundColor3 = (rng:NextNumber() < 0.7) and RGB(246, 220, 160) or RGB(190, 230, 255),
					AnchorPoint = Vector2.new(0.5, 0.5), Position = v2(x, y0), Size = v2(s, s), Rotation = 45, ZIndex = 11 }, fond)
				TweenService:Create(e, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
					{ Position = v2(x + rng:NextNumber(-40, 40), y0 - u(rng:NextInteger(50, 110))), BackgroundTransparency = 1, Rotation = 45 + rng:NextInteger(-90, 90) }):Play()
				task.delay(1.2, function() if e.Parent then e:Destroy() end end)
			end
		end)
	end
end

function Tu:fermerFinale()
	if self.finalCadre then self.finalCadre:Destroy(); self.finalCadre = nil end
end

-- ================= boutons et commandes =================
function Tu:indiceSuivant()
	self.indice += 1
	K.son(self.an.SONS.selection, 0.2, 1.1)
	self:majCarte(true)
end

-- renvoie true si le bouton est traite par le tutoriel
function Tu:SurBouton(n)
	if self.termine then return true end
	-- (D-66) « Jouer directement » et « Jouer en Normal » : vraie partie (suite "jouer") ; « Retour au menu » : menu
	if n == "tuto_direct" then self:fermerAccueil(); self:terminer(true, "jouer") return true end
	if n == "tuto_commencer" then
		self:fermerAccueil()
		self.mode = "etape"
		self.bloque = false
		self:majCarte(true)
		K.son(self.an.SONS.souffle, 0.2, 1.2)
		return true
	end
	if n == "tuto_jouer" then self:terminer(false, "jouer") return true end
	if n == "tuto_menu" then self:terminer(false) return true end
	-- (D-66, K-35) "Toutes les regles" depuis la pause : la pause se ferme, le client Azure ouvre le panneau des regles
	if n == "regles" and self.pause then self:fermerPause() return false end
	if n == "tuto_revoir" then self:fermerFinale(); self:aller(1) return true end
	if n == "tuto_reprendre" then self:fermerPause() return true end
	if n == "tuto_quitter" then self:fermerPause(); self:terminer(true) return true end
	if n == "tuto_recommencer" or n == "recommencer" then
		if self.mode == "etape" or self.pause then self:recommencerEtape() end
		return true
	end
	if n == "tuto_passer" then if self.mode == "etape" or self.pause then self:passerEtape() end return true end
	if n == "tuto_continuer" then if self.reussi then self:passerEtape() end return true end
	if n == "tuto_indice" then if self.pause then self:fermerPause() end; self:indiceSuivant() return true end
	if n == "quitter" then
		if self.mode == "etape" then if self.pause then self:fermerPause() else self:ouvrirPause() end
		elseif self.mode == "accueil" then self:fermerAccueil(); self:terminer(true)
		elseif self.mode == "final" then self:terminer(false) end
		return true
	end
	if self.mode ~= "etape" or self.pause then
		-- panneaux ouverts : seules les regles restent accessibles (bouton "regles", traite par le client Azure)
		return n ~= "regles" and n ~= "reglesFermer"
	end
	if n == "activer" and not ETAPES[self.etape or 1].boutons.activer then return true end
	if n == "vue" or n == "legende" then return true end
	return false
end

-- touches et manette ; renvoie true si la commande est traitee (ou ignoree) par le tutoriel
function Tu:Commande(c)
	if self.termine then return true end
	local an = self.an
	if self.mode == "transition" then return c ~= "Recentrer" end
	if self.mode == "accueil" then
		if c == "Activer" or c == "Choisir" then self:SurBouton("tuto_commencer")
		elseif c == "Deselectionner" or c == "Quitter" then self:SurBouton("tuto_direct")
		elseif c == "Aide" or c == "Jauge" then an:surBouton("regles") end
		return true
	end
	if self.mode == "final" then
		-- (D-66) Entree / A : Jouer en Normal ; R / Y : revoir ; Retour arriere / B : retour au menu
		-- ~~Aide / Jauge : regles~~ (le panneau des regles passerait sous le bandeau final ; bouton RÈGLES du menu)
		if c == "Activer" or c == "Choisir" then self:SurBouton("tuto_jouer")
		elseif c == "Recommencer" or c == "Inverser" then self:SurBouton("tuto_revoir")
		elseif c == "Quitter" or c == "Deselectionner" then self:SurBouton("tuto_menu") end
		return true
	end
	if self.pause then
		if c == "Activer" or c == "Choisir" or c == "Deselectionner" then self:fermerPause()
		elseif c == "Recommencer" or c == "Inverser" then self:recommencerEtape()
		elseif c == "PasserEtape" or c == "Jauge" then self:passerEtape()
		-- (D-66, K-35) H dans la pause : toutes les regles (la pause se ferme) ; l'indice garde son bouton
		elseif c == "Aide" then self:fermerPause(); an:surBouton("regles")
		elseif c == "Diagnostic" then if ETAPES[self.etape].indice then self:fermerPause(); self:indiceSuivant() end
		elseif c == "Quitter" or c == "Annuler" then self:fermerPause(); self:terminer(true) end
		return true
	end
	-- etape en cours
	if c == "Quitter" then self:ouvrirPause() return true end
	if c == "PasserEtape" then self:passerEtape() return true end
	if c == "Recommencer" then self:recommencerEtape() return true end
	if c == "Aide" then
		-- (D-66) regles ouvertes (depuis la pause) : H les referme, comme l'indique leur bouton « Fermer H »
		if an.regles and an.regles.ouvert then an:surBouton("regles")
		elseif ETAPES[self.etape].indice and not self.reussi then self:indiceSuivant() else an:surBouton("regles") end
		return true
	end
	if self.reussi then
		if c == "Activer" or c == "Choisir" then self:SurBouton("tuto_continuer") end
		return c ~= "Recentrer" and c ~= "ZoomPlus" and c ~= "ZoomMoins"
	end
	local vis = ETAPES[self.etape].boutons
	if c == "Activer" and not vis.activer then return true end
	if c == "Diagnostic" and not vis.diagnostic then return true end
	if c == "Annuler" and not vis.annuler then return true end
	if c == "Legende" or c == "VueEnergie" then return true end
	return false
end

-- aides du client pendant le tutoriel : etat du reseau a partir de l'etape 4 ; pas de legende, pas de conseil differe
function Tu:EtatVisible() return ETAPES[self.etape or 1].etat == true end

function Tu:Detruire()
	self.termine = true
	self.jeton += 1
	if self.voile then self.voile:Destroy(); self.voile = nil end
end

-- ================= passerelle de test (Studio) =================
function Tu:Test(cmd, a)
	if cmd == "etat" or cmd == nil then
		local def = ETAPES[self.etape or 1]
		local faits = {}
		for k = 1, #def.sous do faits[k] = self.faits[k] and true or false end
		local carte = self.carte and self.carte.Parent and self.carte
		local function rect(o) if not o or not o.Visible then return nil end return { o.AbsolutePosition.X, o.AbsolutePosition.Y, o.AbsoluteSize.X, o.AbsoluteSize.Y } end
		local boutons = {}
		for cle, b in pairs(self.an.ui.z.boutons or {}) do if b.bouton.Visible then table.insert(boutons, cle) end end
		table.sort(boutons)
		return { etape = self.etape, mode = self.mode, faits = faits, reussi = self.reussi, bloque = self.bloque, pause = self.pause, termine = self.termine,
			premier = self.premier, indice = self.indice, info = self.info, remarque = (self:remarque()), carte = rect(carte), main = self.main and self.main.Visible or false,
			accueil = self.accueil ~= nil, final = self.finalCadre ~= nil, boutons = boutons, reseau = #L.Encoder(self.g, self.r), cout = L.Cout(self.g, self.r),
			budget = self.g and self.g.carte.budget, jeton = self.jeton, hist = #self.hist, rappelFait = self.rappel == nil }
	end
	if cmd == "bouton" then return self:SurBouton(a) end
	if cmd == "commande" then return self:Commande(a) end
	if cmd == "aller" then self:aller(a) return true end
	if cmd == "resoudre" then
		-- resout l'etape courante avec les regles reelles (tests seulement) : pose le reseau donne { {a, b, j}, ... }
		for _, c in ipairs(a or {}) do
			local id = L.Lien(self.g, c[1], c[2])
			if id then self.r[id] = nil; L.Poser(self.g, self.r, id, c[3], L.DepuisNom(5, c[1])) end
		end
		self.an:SurMessage({ type = "azure", ok = true, action = "test", etat = self:etat() })
		return L.Evaluer(self.g, self.r).valide
	end
	return nil
end

return Tu
