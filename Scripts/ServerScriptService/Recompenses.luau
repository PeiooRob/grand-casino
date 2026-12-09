-- Recompenses : facade UNIQUE des recompenses de jeu (Economie V2, 01/12/2026). Serveur uniquement.
--  * Donner(player, credits, xp, raison, options) : raison "arcade:<jeu>[:defi]" = gain REPETABLE
--      maximum de categorie (x2 en Defi) -> bonus eventuel (heure neon, <= EconomieConfig.BONUS_MAX)
--      -> rendement decroissant par tranches marginales sur 60 min glissantes -> plafond de securite (9 000, provisoire)
--      -> Portefeuille.Gagner (plafond 10 000 par operation, historique, journal). L'XP suit le meme taux.
--    toute autre raison = recompense DISTINCTE (hors rendement) : DonnerDistinct.
--  * Fenetre enregistree dans le PROFIL (d.Rendement = { v, e = { { m = minute, b = brut, p = verse } } }) :
--    reconnexion et changement de serveur ne la remettent pas a zero (verrou de session de Profils).
--  * OuvrirCoffre(player, id) : coffres quotidiens des zones, marques ouverts SEULEMENT apres un versement reussi.
--  * EtatRendement(player) : etat pour l'interface (RemoteFunction EconomieRemotes.RendementEtat, RemoteEvent Rendement).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CFG = require(RS:WaitForChild("CasinoConfig"))
local E = CFG.ECONOMIE
local R = E.RENDEMENT
local Portefeuille = require(script.Parent:WaitForChild("Portefeuille"))
local Progression = require(script.Parent:WaitForChild("Progression"))
local Profils = require(script.Parent:WaitForChild("Profils"))

local M = {}
M.CREDITS_DEPART = CFG.CREDITS_DEPART

local remotes = RS:WaitForChild("EconomieRemotes")
local RE_Rendement = remotes:FindFirstChild("Rendement") or Instance.new("RemoteEvent")
RE_Rendement.Name = "Rendement"; RE_Rendement.Parent = remotes
local RF_Etat = remotes:FindFirstChild("RendementEtat") or Instance.new("RemoteFunction")
RF_Etat.Name = "RendementEtat"; RF_Etat.Parent = remotes

-- horloge : temps universel du serveur (identique d'un serveur a l'autre) ; decalage reserve aux tests Studio
local decalage = 0
local function maintenant() return os.time() + decalage end
function M._decalerHorloge(s) if RunService:IsStudio() then decalage = math.floor(tonumber(s) or 0) end return decalage end

local function entierPositif(n)
	n = tonumber(n)
	if not n or n ~= n or n == math.huge or n == -math.huge or n <= 0 then return 0 end
	return math.floor(n)
end

-- ===== fenetre glissante =====
local function expiration(x) return (x.m + 1) * R.PRECISION + R.FENETRE end   -- au plus 1 min de plus (securite)

local function fenetre(d, now)
	local f = d.Rendement
	if type(f) ~= "table" or type(f.e) ~= "table" then
		f = { v = 1, e = {} }
		d.Rendement = f
	end
	if not f.migre then
		-- reprise unique de l'ancien plafond horaire (pas de remise a zero lors de l'installation de la V2)
		f.migre = true
		local h = d.PlafondArcade
		local debut, total = type(h) == "table" and tonumber(h.debut), type(h) == "table" and tonumber(h.total)
		if debut and total and total > 0 and now - debut < R.FENETRE then
			table.insert(f.e, 1, { m = math.floor(debut / R.PRECISION), b = math.floor(total), p = math.floor(total) })
		end
	end
	-- nettoyage : entrees valides encore dans la fenetre (une entree "dans le futur" est ramenee a maintenant)
	local garde, mNow = {}, math.floor(now / R.PRECISION)
	for _, x in ipairs(f.e) do
		if type(x) == "table" then
			local m, b, p = tonumber(x.m), tonumber(x.b), tonumber(x.p)
			if m and b and p and b == b and p == p and b >= 0 and p >= 0 then
				x.m, x.b, x.p = math.min(math.floor(m), mNow), math.floor(b), math.floor(p)
				if expiration(x) > now then garde[#garde + 1] = x end
			end
		end
	end
	while #garde > R.ENTREES_MAX do table.remove(garde, 1) end
	f.e = garde
	return f
end

local function sommes(f)
	local B, V = 0, 0
	for _, x in ipairs(f.e) do B += x.b; V += x.p end
	return B, V
end

local function ajouter(f, now, b, p)
	local m = math.floor(now / R.PRECISION)
	local dernier = f.e[#f.e]
	if dernier and dernier.m == m then
		dernier.b += b; dernier.p += p
		return dernier
	end
	local x = { m = m, b = b, p = p }
	table.insert(f.e, x)
	return x
end

local function etatDepuis(f, now)
	local B, V = sommes(f)
	local plafond = R.PLAFOND_SECURITE
	local taux = (V >= plafond) and 0 or E.TauxMarginal(B)
	-- temps avant un meilleur taux : premiere expiration qui fait remonter le taux
	local attente = 0
	if taux < 1 and #f.e > 0 then
		local tri = table.clone(f.e)
		table.sort(tri, function(a, b) return a.m < b.m end)
		local b, v = B, V
		for _, x in ipairs(tri) do
			b -= x.b; v -= x.p
			local t2 = (v >= plafond) and 0 or E.TauxMarginal(b)
			if t2 > taux then attente = math.max(0, expiration(x) - now); break end
		end
	end
	-- temps avant une fenetre entierement vide (taux 100 % et plafond complet)
	local vide = 0
	for _, x in ipairs(f.e) do vide = math.max(vide, expiration(x) - now) end
	return {
		brut = B, verse = V, plafond = plafond, restant = math.max(0, plafond - V), taux = taux,
		attente = attente, vide = math.max(0, vide), provisoire = true,
		tranches = R.TRANCHES, fenetre = R.FENETRE,
	}
end

function M.EtatRendement(player)
	local d = Profils.Donnees(player)
	if not d then return nil end
	local now = maintenant()
	if type(d.Rendement) ~= "table" then
		-- lecture seule : aucun champ n'est cree dans le profil tant qu'aucun gain repetable n'a ete verse
		local tmp = { Rendement = { v = 1, e = {} }, PlafondArcade = type(d.PlafondArcade) == "table" and table.clone(d.PlafondArcade) or nil }
		return etatDepuis(fenetre(tmp, now), now)
	end
	return etatDepuis(fenetre(d, now), now)
end

-- ===== recompense distincte (missions, coffres, evenements...) : hors rendement, toujours serveur =====
function M.DonnerDistinct(player, credits, xp, type_, detail)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then return 0, 0 end
	credits = entierPositif(credits)
	xp = math.min(entierPositif(xp), E.SECURITE.XP_MAX_PAR_APPEL)
	local donne = 0
	if credits > 0 then donne = Portefeuille.Gagner(player, credits, type_ or "Recompense", detail) end
	local xpDonne = 0
	if xp > 0 and (credits == 0 or donne > 0) then
		Progression.AjouterXp(player, xp, tostring(detail or type_))
		xpDonne = xp
	end
	return donne, xpDonne
end

-- ===== recompense de jeu (repetable si raison "arcade:...") =====
function M.Donner(player, credits, xp, raison, options)
	if typeof(player) ~= "Instance" or not player:IsA("Player") then return 0, 0, 0 end
	credits = entierPositif(credits)
	xp = math.min(entierPositif(xp), E.SECURITE.XP_MAX_PAR_APPEL)
	raison = tostring(raison)
	local jeu, suite = raison:match("^arcade:([^:]+):?(.*)$")
	if not jeu then
		local donne, xpDonne = M.DonnerDistinct(player, credits, xp, "Recompense", raison)
		return donne, xpDonne, credits
	end
	local d = Profils.Donnees(player)
	if not d or credits <= 0 then return 0, 0, 0 end
	local defi = (suite == "defi")
	local nomJeu = CFG.ARCADE.noms[jeu] or jeu
	-- 1. maximum de categorie (x2 en Defi)
	local cat = CFG.ARCADE.categories[CFG.ARCADE.jeux[jeu] or "arcade"] or CFG.ARCADE.categories.arcade
	local normal = math.min(credits, cat.max * (defi and E.DEFI_MULTIPLICATEUR or 1))
	-- 2. bonus d'evenement (heure neon), borne
	local bonus = math.clamp(tonumber(type(options) == "table" and options.bonus) or 1, 1, E.BONUS_MAX)
	local brut = math.floor(normal * bonus + 0.5)
	-- 3. rendement decroissant + plafond de securite, reserve dans la fenetre AVANT le versement
	local now = maintenant()
	local f = fenetre(d, now)
	local B, V = sommes(f)
	local verse = brut
	if R.ACTIF then verse = E.CalculerVersement(B, V, brut) end
	local entree = ajouter(f, now, brut, verse)
	local donne = 0
	if verse > 0 then
		local taux = math.floor(verse / brut * 100 + 0.5)
		local detail = nomJeu .. (defi and " (Défi)" or "") .. (verse < brut and (" · rendement %d %%"):format(taux) or "")
		donne = Portefeuille.Gagner(player, verse, "Arcade", detail)
		if donne < verse then entree.p = math.max(0, entree.p - (verse - donne)) end   -- solde maximum atteint, etc.
	end
	Profils.Marquer(player)
	if donne > 0 then pcall(function() require(script.Parent:WaitForChild("Missions")).Evenement(player, "recompense", { raison = raison }) end) end
	-- 4. XP : meme taux que les Credits
	local xpDonne = 0
	if xp > 0 and donne > 0 then
		if defi then xp = math.floor(xp * (CFG.XP_BONUS and CFG.XP_BONUS.DEFI_MULTIPLICATEUR or 1)) end
		if R.XP_PROPORTIONNELLE then xp = math.floor(xp * donne / brut + 0.5) end
		if xp > 0 then Progression.AjouterXp(player, xp, raison); xpDonne = xp end
	end
	-- 5. information du joueur (affichage uniquement)
	if player.Parent then
		local etat = etatDepuis(f, now)
		etat.normal = brut; etat.recu = donne; etat.bonus = bonus; etat.source = nomJeu
		RE_Rendement:FireClient(player, etat)
	end
	return donne, xpDonne, brut
end

function M.Solde(player)
	return Portefeuille.Solde(player)
end

-- ===== coffres quotidiens des zones (hors rendement) =====
local coffreEnCours = {}
-- retourne ok, credits, xp | false, code ("profil", "deja", "en_cours", "versement", "inconnu")
function M.OuvrirCoffre(player, id)
	local C = E.COFFRES[id]
	if not C then return false, "inconnu" end
	local d = Profils.Donnees(player)
	if not d then return false, "profil" end
	local cle = (id == "vault") and "Vault" or "Lounge"
	d[cle] = type(d[cle]) == "table" and d[cle] or {}
	local champ = (id == "vault") and "jour" or "coffre"
	local jour = CFG.JourParis()
	if d[cle][champ] == jour then return false, "deja" end
	if coffreEnCours[player] then return false, "en_cours" end
	coffreEnCours[player] = true
	local ok, donne, xp = pcall(M.DonnerDistinct, player, C.credits, C.xp, "Coffre", C.nom)
	coffreEnCours[player] = nil
	if not ok or (donne or 0) <= 0 then
		-- versement echoue : le coffre N'EST PAS marque ouvert (le joueur pourra reessayer)
		return false, "versement"
	end
	d[cle][champ] = jour
	Profils.Marquer(player)
	return true, donne, xp
end

-- ===== interface =====
local derniereDemande = {}
RF_Etat.OnServerInvoke = function(player)
	local t = os.clock()
	if t - (derniereDemande[player] or 0) < E.SECURITE.ETAT_RENDEMENT_INTERVALLE then return nil end
	derniereDemande[player] = t
	return M.EtatRendement(player)
end
Players.PlayerRemoving:Connect(function(p) derniereDemande[p] = nil; coffreEnCours[p] = nil end)

return M
