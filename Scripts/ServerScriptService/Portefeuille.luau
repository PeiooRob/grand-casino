-- Portefeuille : SEUL point d'entree pour modifier les Crédits (serveur uniquement).
-- Chaque operation est validee, enregistree dans l'historique et poussee au client pour l'affichage.
local RS = game:GetService("ReplicatedStorage")
local CFG = require(RS:WaitForChild("CasinoConfig"))
local Profils = require(script.Parent:WaitForChild("Profils"))

local M = {}
local Journal = require(script.Parent:WaitForChild("JournalEconomie"))


local remotes = RS:FindFirstChild("EconomieRemotes")
if not remotes then
	remotes = Instance.new("Folder"); remotes.Name = "EconomieRemotes"; remotes.Parent = RS
end
local Maj = remotes:FindFirstChild("Maj")
if not Maj then
	Maj = Instance.new("RemoteEvent"); Maj.Name = "Maj"; Maj.Parent = remotes
end

-- pousse l'etat actuel vers le client (affichage seulement : le client ne peut rien modifier)
function M.Rafraichir(player)
	local d = Profils.Donnees(player)
	if not d or not player.Parent then return end
	player:SetAttribute("CasinoCredits", d.Credits)
	player:SetAttribute("CasinoXP", d.Xp)
	player:SetAttribute("CasinoNiveau", d.Niveau)
	player:SetAttribute("CasinoVip", d.Vip)
	player:SetAttribute("CasinoRang", d.Rang or "Rookie")
	Maj:FireClient(player, { credits = d.Credits, xp = d.Xp, niveau = d.Niveau, vip = d.Rang or d.Vip })
end
local function entier(n)
	n = tonumber(n)
	if not n or n ~= n or n == math.huge or n == -math.huge then return nil end
	return math.floor(n)
end
local HORS_FORTUNE = (CFG.ECONOMIE and CFG.ECONOMIE.SECURITE and CFG.ECONOMIE.SECURITE.TYPES_HORS_FORTUNE) or { Test = true }

-- Economie V2 : solde toujours entier, positif et borne (ne corrige QUE des valeurs invalides, avec trace)
local function assainir(player, d)
	local c = tonumber(d.Credits)
	local corrige
	if not c or c ~= c or c == math.huge or c == -math.huge then corrige = 0
	elseif c < 0 then corrige = 0
	elseif c > CFG.LIMITES.SOLDE_MAX then corrige = CFG.LIMITES.SOLDE_MAX
	elseif c ~= math.floor(c) then corrige = math.floor(c) end
	if corrige ~= nil then
		warn(("[Portefeuille] solde invalide corrige pour %s : %s -> %d"):format(player.Name, tostring(d.Credits), corrige))
		pcall(Journal.Noter, "Correction", 0, 0, "solde invalide")
		d.Credits = corrige
		Profils.Marquer(player)
	end
	if type(d.TotalDepense) ~= "number" or d.TotalDepense ~= d.TotalDepense or d.TotalDepense < 0 then d.TotalDepense = 0 end
end
M._assainir = assainir
Profils.AuChargement(function(player, d) if d then assainir(player, d) end; M.Rafraichir(player) end)

local function noter(d, type_, gagne, depense, detail)
	local h = d.Historique
	table.insert(h, { t = os.time(), type = tostring(type_), gagne = gagne, depense = depense, solde = d.Credits, detail = tostring(detail or "") })
	while #h > CFG.HISTORIQUE_MAX do table.remove(h, 1) end
end

function M.Solde(player)
	local d = Profils.Donnees(player)
	return d and d.Credits or 0
end

-- Ajoute des credits. Retourne le montant reellement ajoute (0 si refuse).
function M.Gagner(player, montant, type_, detail)
	local d = Profils.Donnees(player)
	if not d then return 0 end
	montant = entier(montant)
	if not montant or montant <= 0 then return 0 end
	montant = math.min(montant, CFG.LIMITES.GAIN_MAX_PAR_OPERATION, math.max(0, CFG.LIMITES.SOLDE_MAX - d.Credits))
	if montant <= 0 then return 0 end
	d.Credits += montant
	-- fortune cumulee = Credits reellement gagnes : jamais pour un test, un remboursement, une restauration ou une operation admin
	if not HORS_FORTUNE[tostring(type_)] then d.FortuneCumulee = math.max(tonumber(d.FortuneCumulee) or 0, 0) + montant end
	pcall(Journal.Noter, type_, montant, 0, detail)
	noter(d, type_, montant, 0, detail)
	Profils.Marquer(player)
	M.Rafraichir(player)
	return montant
end

-- Depense des credits. Retourne true, nouveauSolde | false, "montant_invalide" / "solde_insuffisant"
function M.Depenser(player, montant, type_, detail)
	local d = Profils.Donnees(player)
	if not d then return false, "profil_non_charge" end
	montant = entier(montant)
	if not montant or montant <= 0 or montant > CFG.LIMITES.SOLDE_MAX then return false, "montant_invalide" end
	if d.Credits < montant then return false, "solde_insuffisant" end
	d.Credits -= montant
	d.TotalDepense = (tonumber(d.TotalDepense) or 0) + montant   -- Economie V2 : total des credits depenses
	pcall(Journal.Noter, type_, 0, montant, detail)
	noter(d, type_, 0, montant, detail)
	Profils.Marquer(player)
	M.Rafraichir(player)
	return true, d.Credits
end

-- Historique : les n dernieres transactions, la plus recente d'abord (copie)
function M.Historique(player, n)
	local d = Profils.Donnees(player)
	local out = {}
	if not d then return out end
	local h = d.Historique
	for i = #h, math.max(1, #h - (n or 50) + 1), -1 do table.insert(out, Profils.Copie(h[i])) end
	return out
end

return M
