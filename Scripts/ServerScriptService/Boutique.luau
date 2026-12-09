-- Boutique : achats valides par le serveur (solde, doublons, disponibilite), inventaire et equipement.
local RS = game:GetService("ReplicatedStorage")
local CFG = require(RS:WaitForChild("CasinoConfig"))
local Profils = require(script.Parent:WaitForChild("Profils"))
local Portefeuille = require(script.Parent:WaitForChild("Portefeuille"))

local M = {}
local parId = {}
for _, a in ipairs(CFG.BOUTIQUE) do parId[a.Id] = a end

function M.Article(id) return type(id) == "string" and parId[id] or nil end

function M.Liste(player)
	local d = Profils.Donnees(player)
	local out = {}
	for _, a in ipairs(CFG.BOUTIQUE) do
		table.insert(out, {
			Id = a.Id, Nom = a.Nom, Prix = a.Prix, Categorie = a.Categorie, Description = a.Description, Disponible = a.Disponible, Exclusif = a.Exclusif,
			Possede = d ~= nil and d.Inventaire[a.Id] ~= nil, Equipe = d ~= nil and d.Equipe[a.Id] == true,
		})
	end
	return out
end

-- true, nouveauSolde | false, code
function M.Acheter(player, id)
	local d = Profils.Donnees(player)
	if not d then return false, "profil_non_charge" end
	local a = M.Article(id)
	if not a then return false, "article_inconnu" end
	if not a.Disponible then return false, "indisponible" end
	if d.Inventaire[a.Id] ~= nil then return false, "deja_possede" end
	local ok, res = Portefeuille.Depenser(player, a.Prix, "Boutique", a.Nom)   -- verifie le solde cote serveur
	if not ok then return false, res end
	d.Inventaire[a.Id] = os.time()
	-- les vetements et accessoires s'equipent automatiquement a l'achat
	M.Equiper(player, a.Id)
	Profils.Marquer(player)
	return true, res
end

function M.Equiper(player, id)
	local d = Profils.Donnees(player)
	if not d then return false, "profil_non_charge" end
	local a = M.Article(id)
	if not a then return false, "article_inconnu" end
	if d.Inventaire[a.Id] == nil then return false, "non_possede" end
	if a.Categorie == "Espace" then return false, "non_equipable" end
	if a.Categorie == "Vetement" then   -- un seul vetement a la fois
		for autre, _ in pairs(d.Equipe) do
			local x = parId[autre]
			if x and x.Categorie == "Vetement" then d.Equipe[autre] = nil end
		end
	end
	d.Equipe[a.Id] = true
	Profils.Marquer(player)
	return true
end

function M.Retirer(player, id)
	local d = Profils.Donnees(player)
	if not d then return false, "profil_non_charge" end
	if not M.Article(id) then return false, "article_inconnu" end
	d.Equipe[id] = nil
	Profils.Marquer(player)
	return true
end

return M
