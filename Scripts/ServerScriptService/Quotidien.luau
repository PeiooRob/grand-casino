-- Quotidien : calendrier de 7 jours, UNE reclamation par jour (minuit heure francaise).
-- NON punitif : manquer un jour ne fait rien perdre, on reprend au jour suivant du cycle.
-- Recompenses variees (CFG.CALENDRIER_V2) : Credits, XP, emote, effets de 24 h, titre.
local RS = game:GetService("ReplicatedStorage")
local CFG = require(RS:WaitForChild("CasinoConfig"))
local Profils = require(script.Parent:WaitForChild("Profils"))
local Portefeuille = require(script.Parent:WaitForChild("Portefeuille"))
local Progression = require(script.Parent:WaitForChild("Progression"))

local M = {}
M._decalage = 0        -- uniquement pour les tests : permet de simuler des jours qui passent
M._horloge = function() return os.time() + M._decalage end
function M._decalerJours(n) M._decalage = n * 86400 end

local function jour() return CFG.JourParis(M._horloge()) end

local function position(q, j)
	-- nombre de jours deja reclames dans le cycle en cours (0 a 7)
	local s = tonumber(q.Serie) or 0
	if s >= 7 and q.DernierJour ~= j then s = 0 end   -- cycle termine : on recommence
	return s
end

function M.Statut(player)
	local d = Profils.Donnees(player)
	if not d then return nil end
	local q = d.Quotidien
	local j = jour()
	local deja = (q.DernierJour == j)
	local reclames = position(q, j)
	return {
		peutReclamer = not deja,
		reclames = reclames,
		indexAReclamer = deja and ((reclames % 7) + 1) or (reclames + 1),
		calendrier = CFG.CALENDRIER_V2,
		secondes = CFG.SecondesAvantMinuitParis(M._horloge()),
	}
end

local function ensemble(d, champ) d[champ] = type(d[champ]) == "table" and d[champ] or {}; return d[champ] end

-- Retourne true, { jour, montant, texte } | false, code
function M.Reclamer(player)
	local d = Profils.Donnees(player)
	if not d then return false, "profil_non_charge" end
	local q = d.Quotidien
	local j = jour()
	if q.DernierJour == j then return false, "deja_reclame" end
	local idx = position(q, j) + 1
	local r = CFG.CALENDRIER_V2[idx]
	-- on marque la reclamation AVANT de donner : aucun double appel ne peut passer
	q.DernierJour = j
	q.Serie = idx
	local credits, texte = 0, nil
	if r.type == "credits" then
		credits = r.valeur; texte = ("+%d Crédits"):format(r.valeur)
	elseif r.type == "xp" then
		Progression.AjouterXp(player, r.valeur, "quotidien"); texte = ("+%d XP"):format(r.valeur)
	elseif r.type == "emote" then
		local e = ensemble(d, "Emotes")
		if e[r.valeur] then credits = r.remplacement; texte = ("Emote déjà possédée : +%d Crédits"):format(r.remplacement)
		else e[r.valeur] = true; texte = "Nouvelle emote : Applaudir (touche B)" end
	elseif r.type == "trainee" or r.type == "badge" then
		local t = ensemble(d, "Temporaires")
		local cle = r.type == "trainee" and "traineeOr" or "badgeOr"
		t[cle] = math.max(os.time(), tonumber(t[cle]) or 0) + r.valeur
		texte = r.type == "trainee" and "Traînée dorée pendant 24 h !" or "Badge doré pendant 24 h !"
	elseif r.type == "titre" then
		local ti = ensemble(d, "Titres")
		local possede = false
		for k, v in pairs(ti) do if v == r.valeur or k == r.valeur then possede = true end end
		credits = r.credits or 0
		if possede then credits += r.remplacement or 0; texte = ("Titre déjà obtenu : +%d Crédits"):format(credits)
		else ti[r.valeur] = true; texte = ("Titre exclusif « %s » + %d Crédits !"):format(r.valeur, r.credits or 0) end
	end
	local donne = 0
	if credits > 0 then donne = Portefeuille.Gagner(player, credits, "Quotidien", ("Récompense du jour %d"):format(idx)) end
	Profils.Marquer(player)
	Portefeuille.Rafraichir(player)
	pcall(function() require(script.Parent:WaitForChild("EffetsTemporaires")).Publier(player) end)
	return true, { jour = idx, montant = donne, texte = texte }
end

-- passerelle de test (Studio uniquement)
if game:GetService("RunService"):IsStudio() then
	local ss = game:GetService("ServerStorage")
	local b = ss:FindFirstChild("TestQuotidien") or Instance.new("BindableFunction")
	b.Name = "TestQuotidien"; b.Parent = ss
	b.OnInvoke = function(action, player, n)
		if action == "statut" then return M.Statut(player) end
		if action == "reclamer" then local ok, r = M.Reclamer(player); return { ok = ok, r = r } end
		if action == "decaler" then M._decalerJours(n) return true end
		if action == "remiseAZero" then local d = Profils.Donnees(player); d.Quotidien.Serie = 0; d.Quotidien.DernierJour = -1; return true end
	end
end

return M
