-- ModeTestStudio : mode test PERSONNEL du proprietaire, reserve a Roblox Studio (cree le 14/12/2026, avant l'etape 8).
-- ACTIVER : cocher la propriete Enabled de ce script, puis Play. DESACTIVER : decocher Enabled (le script ne s'execute plus).
-- Ce que fait le mode test, au lancement de Play :
--  1. le magasin des profils est remplace, pour cette session Studio seulement, par un magasin EN MEMOIRE
--     (Profils._utiliserStore, prevu pour les tests) : le vrai profil n'est ni lu ni ecrit, pas meme son verrou ;
--  2. le joueur recoit un profil de test (niveau 60, prestige 2, acces au Salon Saphir), jamais sauvegarde ;
--  3. l'Aile Prestige passe aussi en profil de test isole (TestAilePrestige "profilTest") : etoiles, records et
--     recompenses vont dans un profil temporaire ; aucun Credit ni XP reel ;
--  4. classements : attribut CasinoSansSauvegarde (Classements et records de l'Aile ne s'ecrivent pas) ; le journal
--     d'economie et le tournoi de la semaine ignorent la session (fonctions neutralisees en memoire, pour cette session) ;
--  5. Azure Network est charge en mode test (attribut AzureNetworkTest pose PENDANT Play seulement : il disparait a l'arret) ;
--  6. le joueur est place devant la borne AzureNetwork_1 du Salon Saphir ; un bandeau rappelle le mode test.
--  7. (14/12/2026, D-58) progression des difficultes : par defaut, le profil de test commence comme un NOUVEAU joueur
--     (zero etoile, seul NORMAL ouvert). Pour tester directement toutes les difficultes : ajouter a ce script l'attribut
--     booleen ToutesDifficultes = true (Properties > Attributes), puis Play. Retirer l'attribut pour revenir au defaut.
--  8. la vitrine publique des compagnons n'est jamais ecrite pour ce profil (garde dans Compagnons, K-27).
-- Refus : si l'isolation ne peut pas etre prouvee (profil charge hors du magasin en memoire, profil de test de l'Aile
-- refuse), le joueur est renvoye avec un message, avant toute partie. Hors de Studio, le script ne fait RIEN.
-- Aucun script commun n'est modifie.
local RunService = game:GetService("RunService")
if not RunService:IsStudio() then return end   -- jamais en production

local Players = game:GetService("Players")
local SSS = game:GetService("ServerScriptService")
local SS = game:GetService("ServerStorage")

workspace:SetAttribute("AzureNetworkTest", true)   -- attribut d'execution : n'existe que pendant Play

local Profils = require(SSS:WaitForChild("Profils"))

-- ===== 1. magasin des profils EN MEMOIRE (avant tout chargement de joueur) =====
local MARQUE = "ModeTestStudio"
local memoire, appels = {}, {}
local function copie(t)
	if type(t) ~= "table" then return t end
	local o = {}
	for k, v in pairs(t) do o[k] = copie(v) end
	return o
end
local function profilDeTest()
	local d = Profils.ParDefaut()
	d[MARQUE] = true
	d.Niveau = 60; d.Prestige = 2; d.Credits = 50000; d.Xp = 0
	d.AilePrestige = { V = 1, Acces = { Saphir = 1 } }
	return d
end
local Faux = {}
function Faux:UpdateAsync(cle, fn)
	appels[#appels + 1] = cle
	if memoire[cle] == nil and string.sub(cle, 1, 2) == "J_" then memoire[cle] = { Donnees = profilDeTest() } end
	local nouveau = fn(copie(memoire[cle]))
	if nouveau ~= nil then memoire[cle] = copie(nouveau) end
	return nouveau
end
function Faux:GetAsync(cle) appels[#appels + 1] = cle; return copie(memoire[cle]) end
function Faux:SetAsync(cle, v) appels[#appels + 1] = cle; memoire[cle] = copie(v) end
Profils._utiliserStore(Faux)

-- ===== 4. journal d'economie et tournoi : rien n'est compte pendant la session de test =====
task.spawn(function()
	local okJ, Journal = pcall(require, SSS:WaitForChild("JournalEconomie", 10))
	if okJ and type(Journal) == "table" then Journal.Noter = function() end end
	local okE, Ev = pcall(require, SSS:WaitForChild("Evenements", 10))
	if okE and type(Ev) == "table" and type(Ev.FinPartie) == "function" then Ev.FinPartie = function() end end
end)

-- ===== bandeau =====
local function bandeau(player, texte, couleur)
	local pg = player:WaitForChild("PlayerGui", 10)
	if not pg then return end
	local sg = pg:FindFirstChild("ModeTestStudio") or Instance.new("ScreenGui")
	sg.Name = "ModeTestStudio"; sg.ResetOnSpawn = false; sg.DisplayOrder = 1000; sg.IgnoreGuiInset = true
	local l = sg:FindFirstChild("Texte") or Instance.new("TextLabel")
	-- dans la barre du haut de Roblox, juste a droite des boutons du systeme (zone libre, hors des panneaux du jeu)
	l.Name = "Texte"; l.AnchorPoint = Vector2.new(0, 0); l.Position = UDim2.new(0, 218, 0, 18)
	l.Size = UDim2.fromOffset(214, 22); l.BackgroundColor3 = Color3.fromRGB(12, 20, 40); l.BackgroundTransparency = 0.25
	l.TextColor3 = couleur or Color3.fromRGB(242, 208, 128); l.Font = Enum.Font.GothamMedium; l.TextSize = 13
	l.Text = texte; l.Parent = sg
	if not l:FindFirstChildOfClass("UICorner") then Instance.new("UICorner", l).CornerRadius = UDim.new(0, 6) end
	sg.Parent = pg
end

local function refuser(player, motif)
	warn("[ModeTestStudio] REFUS : " .. motif)
	player:Kick("Mode test Studio refusé : " .. motif .. ". Rien n'a été modifié. Désactivez ModeTestStudio ou relancez Play.")
end

-- ===== 6. placement devant la borne =====
local function placer(player)
	local ok, borne = pcall(function()
		return workspace.GrandCasino.AilePrestige.Salons.Saphir.Stations:FindFirstChild("AzureNetwork_1")
	end)
	local spot = ok and borne and borne:GetAttribute("SpotJoueur")
	if typeof(spot) ~= "Vector3" then warn("[ModeTestStudio] borne AzureNetwork_1 introuvable : placement ignoré") return end
	local char = player.Character or player.CharacterAdded:Wait()
	local hrp = char:WaitForChild("HumanoidRootPart", 10)
	if not hrp then return end
	local cible = borne:GetPivot().Position
	local pos = spot + Vector3.new(0, 3, 0)
	char:PivotTo(CFrame.lookAt(pos, Vector3.new(cible.X, pos.Y, cible.Z)))
end

-- ===== 2, 3, 5 : verification de l'isolation, profil de test de l'Aile, placement =====
local actifs = {}
local function preparer(player)
	-- le profil doit avoir ete charge DEPUIS le magasin en memoire (preuve : marque presente)
	local t0 = os.clock()
	while player.Parent and not Profils.EstCharge(player) and os.clock() - t0 < 20 do task.wait(0.1) end
	if not player.Parent then return end
	local d = Profils.Donnees(player)
	if not (d and d[MARQUE] == true and table.find(appels, "J_" .. player.UserId)) then
		return refuser(player, "le profil n'a pas été chargé depuis le magasin de test (isolation non garantie)")
	end
	player:SetAttribute("CasinoSansSauvegarde", true)
	player:SetAttribute("ModeTestStudio", true)
	-- profil de test isole de l'Aile Prestige (nouveau joueur ; toutes les difficultes seulement avec l'attribut)
	local toutes = script:GetAttribute("ToutesDifficultes") == true
	local bf = SS:WaitForChild("TestAilePrestige", 20)
	local okT, estTest = false, false
	if bf then
		okT = pcall(function() bf:Invoke("profilTest", player, { niveau = 60, prestige = 2, acces = { Saphir = 1 }, toutesDifficultes = toutes }) end)
		estTest = okT and bf:Invoke("estTest", player) == true
	end
	if not estTest then return refuser(player, "le profil de test de l'Aile Prestige n'a pas pu être activé") end
	actifs[player] = true
	-- Azure Network charge en mode test ?
	local an = SS:WaitForChild("TestAzureNetwork", 10)
	local okA, etat = false, nil
	if an then okA, etat = pcall(function() return an:Invoke("etat") end) end
	local azureOk = okA and type(etat) == "table" and etat.enService == true
	bandeau(player, azureOk and (toutes and "MODE TEST  ·  toutes difficultés" or "MODE TEST  ·  profil isolé")
		or "MODE TEST  ·  Azure non chargé",
		(not azureOk) and Color3.fromRGB(255, 150, 120) or nil)
	if not azureOk then warn("[ModeTestStudio] Azure Network n'est pas en service (attribut pose trop tard ?) : relancer Play") end
	print(("[ModeTestStudio] actif pour %s : profil en mémoire, Aile en profil de test, Azure Network %s")
		:format(player.Name, azureOk and "en service" or "NON chargé"))
	placer(player)
end
Players.PlayerAdded:Connect(function(p) task.spawn(preparer, p) end)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(preparer, p) end
Players.PlayerRemoving:Connect(function(p) actifs[p] = nil end)

-- passerelle de lecture (tests) : etat du mode test
local bfm = SS:FindFirstChild("ModeTestStudioEtat") or Instance.new("BindableFunction")
bfm.Name = "ModeTestStudioEtat"; bfm.Parent = SS
-- (D-58) essai de RECONNEXION avec des donnees isolees : le profil de test de l'Aile est ecrit au format des DataStores
-- (JSON) dans le magasin EN MEMOIRE, oublie comme au depart du joueur, puis relu par le chemin de chargement des profils
-- (Profils._chargerBrut / _donneesDepuis) et repris. Aucun vrai magasin n'est touche.
local HttpService = game:GetService("HttpService")
local function reconnexion(player)
	local bf = SS:FindFirstChild("TestAilePrestige")
	local avant = bf and bf:Invoke("donneesTest", player)
	if type(avant) ~= "table" then return { ok = false, motif = "aucun profil de test de l'Aile" } end
	local cle = "RECO_" .. player.UserId
	local okE = Profils._ecrireBrut(cle, HttpService:JSONDecode(HttpService:JSONEncode(avant)), true, Faux)
	bf:Invoke("profilTest", player, false)
	local statut, rec = Profils._chargerBrut(cle, 1, 0, Faux)
	if statut ~= "ok" then return { ok = false, motif = "relecture : " .. tostring(statut) } end
	local d = Profils._donneesDepuis(rec)
	bf:Invoke("profilTest", player, { donnees = d })
	return { ok = okE and bf:Invoke("estTest", player) == true, cle = cle }
end

bfm.OnInvoke = function(cmd, player, a)
	if cmd == "reconnexion" then return reconnexion(player) end
	-- (tests de la vitrine des compagnons) pose ou retire la marque du profil EN MEMOIRE ; jamais d'effet sur un vrai profil
	if cmd == "marque" then
		local d = Profils.Donnees(player)
		if not (d and table.find(appels, "J_" .. player.UserId)) then return false end
		d[MARQUE] = (a == true) or nil
		return d[MARQUE] == true
	end
	local cles = {}
	for k in pairs(memoire) do cles[#cles + 1] = k end
	local profils = {}
	for _, p in ipairs(Players:GetPlayers()) do
		local d = Profils.Donnees(p)
		profils[p.Name] = d and { marque = d[MARQUE] == true, credits = d.Credits, niveau = d.Niveau, prestige = d.Prestige } or false
	end
	return { appels = table.clone(appels), cles = cles, profils = profils,
		actifs = (function() local n = 0 for _ in pairs(actifs) do n += 1 end return n end)() }
end
