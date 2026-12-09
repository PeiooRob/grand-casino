-- Progression : experience, niveaux (1 a 100) et statut VIP. Serveur uniquement.
local RS = game:GetService("ReplicatedStorage")
local CFG = require(RS:WaitForChild("CasinoConfig"))
local Profils = require(script.Parent:WaitForChild("Profils"))
local Portefeuille = require(script.Parent:WaitForChild("Portefeuille"))

local M = {}

-- niveau, xp dans le niveau, xp necessaire pour le niveau suivant (0 au niveau max)
function M.NiveauPourXp(xp)
	local n, reste = 1, math.max(0, xp)
	while n < CFG.NIVEAU_MAX do
		local besoin = CFG.XpPourPasser(n)
		if reste >= besoin then reste -= besoin; n += 1 else break end
	end
	return n, reste, (n < CFG.NIVEAU_MAX) and CFG.XpPourPasser(n) or 0
end

function M.RangPourNiveau(niveau)
	local r = CFG.RANGS[1]
	for _, v in ipairs(CFG.RANGS) do
		if niveau >= v.Niveau then r = v end
	end
	return r.Nom, r
end
M.VipPourNiveau = M.RangPourNiveau   -- compatibilite avec l'ancien nom

-- annonce de montee de niveau (affichage seulement)
local remotes = RS:WaitForChild("EconomieRemotes")
local Niveau = remotes:FindFirstChild("NiveauAtteint") or Instance.new("RemoteEvent")
Niveau.Name = "NiveauAtteint"; Niveau.Parent = remotes

-- au chargement : rang calcule et ancien statut VIP par niveau retire (le champ Vip sert au futur VIP payant)
local ANCIENS = { Visiteur = true, Silver = true, Gold = true, Diamond = true, Legend = true }
Profils.AuChargement(function(player, d)
	d.Rang = M.RangPourNiveau(d.Niveau or 1)
	if ANCIENS[d.Vip] then d.Vip = "Aucun" end
	Portefeuille.Rafraichir(player)
end)

-- Ajoute de l'XP. Retourne le nombre de niveaux gagnes.
function M.AjouterXp(player, xp, source)
	local d = Profils.Donnees(player)
	if not d then return 0 end
	xp = math.floor(tonumber(xp) or 0)
	if xp <= 0 or xp > 100000 then return 0 end
	if CFG.BonusXpPrestige and source ~= "test" then xp = math.floor(xp * (1 + CFG.BonusXpPrestige(d.Prestige)) + 0.5) end
	if source ~= "test" and (tonumber(d.BoostLounge) or 0) > os.time() then xp = math.floor(xp * 1.25 + 0.5) end   -- boost du majordome (VIP Lounge)
	if source ~= "test" and CFG.EstWeekend and CFG.EstWeekend() then xp = math.floor(xp * (CFG.EVENEMENTS and CFG.EVENEMENTS.WEEKEND_XP or 1) + 0.5) end
	local avant = d.Niveau
	d.Xp += xp
	local n = M.NiveauPourXp(d.Xp)
	d.Niveau = n
	local ancienRang = d.Rang
	d.Rang = M.RangPourNiveau(n)
	Profils.Marquer(player)
	Portefeuille.Rafraichir(player)
	if n > avant and player.Parent then
		Niveau:FireClient(player, { niveau = n, rang = d.Rang, nouveauRang = d.Rang ~= ancienRang })
	end
	return n - avant
end

return M
