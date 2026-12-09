-- DonneesAile : sauvegarde de l'Aile Prestige dans le profil existant (champ AilePrestige, ajoute sans toucher au reste).
--   AilePrestige = { V = 1, Acces = { Rubis = date, ... },
--                    <Salon> = { <Jeu> = { Etoiles = {..}, Paye = {..}, Records = {..}, Parties = n, Tuto = bool },
--                                <Epreuve> = { Eveil, EveilVu, Maitre, CeremonieVue, Recompense, Victoires, Records } } }
-- Etoiles : etoiles permanentes obtenues. Paye : recompense deja versee (une seule fois par etoile, meme si Etoiles etait perdu).
-- Les salons, leurs jeux et leurs conditions viennent du registre ReplicatedStorage.AilePrestige.Salons (un module par salon).
-- Compatibilite : le format des sauvegardes est INCHANGE (V = 1) ; JEUX_RUBIS, EtatRubis et MaitreRubis sont conserves.
local Registre = require(game:GetService("ReplicatedStorage"):WaitForChild("AilePrestige"):WaitForChild("Salons"):WaitForChild("Registre"))

local M = {}
M.Registre = Registre
M.VERSION = Registre.VERSION_DONNEES

-- conditions d'acces des salons, construites depuis le registre (meme forme qu'avant : nom, niveau, prestige)
M.SALONS = {}
M.ORDRE_SALONS = Registre.Ordre()
for _, id in ipairs(M.ORDRE_SALONS) do
	local S = Registre.Salon(id)
	local a = S.acces or {}
	M.SALONS[id] = { nom = S.nom, niveau = a.niveau, prestige = a.prestige, maitrise = a.maitrise, maitreRubis = a.maitrise == "Rubis" or nil }
end

function M.Racine(d)
	if type(d.AilePrestige) ~= "table" then d.AilePrestige = { V = 1 } end
	return d.AilePrestige
end

-- migrations futures du champ AilePrestige (V = 1 aujourd'hui : rien a faire, aucune ecriture)
function M.Migrer(d)
	local r = type(d) == "table" and d.AilePrestige
	if type(r) ~= "table" then return false end
	-- exemple pour une V2 : if (tonumber(r.V) or 1) < 2 then ... ; r.V = 2 ; return true end
	return false
end

function M.Jeu(d, salon, jeuId, nbEtoiles)
	local r = M.Racine(d)
	if type(r[salon]) ~= "table" then r[salon] = {} end
	local j = r[salon][jeuId]
	if type(j) ~= "table" then j = {}; r[salon][jeuId] = j end
	if type(j.Etoiles) ~= "table" then j.Etoiles = {} end
	if type(j.Paye) ~= "table" then j.Paye = {} end
	for i = 1, nbEtoiles do
		if j.Etoiles[i] ~= true then j.Etoiles[i] = false end
		if j.Paye[i] ~= true then j.Paye[i] = false end
	end
	if type(j.Records) ~= "table" then j.Records = {} end
	j.Parties = tonumber(j.Parties) or 0
	j.Tuto = j.Tuto == true
	return j
end

function M.Resume(j)
	local rec = {}
	for k, v in pairs(j.Records) do
		if type(v) == "table" then
			local r = { score = v.score or 0, precision = v.precision or 0, combo = v.combo or 0, note = v.note }
			for k2, v2 in pairs(v) do if type(v2) == "number" or type(v2) == "string" then r[k2] = v2 end end
			rec[k] = r
		end
	end
	return { etoiles = table.clone(j.Etoiles), records = rec, parties = j.Parties, tuto = j.Tuto }
end

function M.EtoilesSalon(d, salon)
	local r = M.Racine(d)
	local total = 0
	if type(r[salon]) == "table" then
		for _, j in pairs(r[salon]) do
			if type(j) == "table" and type(j.Etoiles) == "table" then
				for _, e in ipairs(j.Etoiles) do if e == true then total += 1 end end
			end
		end
	end
	return total
end

-- progression d'un salon : etoiles de ses jeux (detail par jeu, total) et donnees de son epreuve finale
function M.EtatSalon(d, salon)
	local S = Registre.Salon(salon)
	local n = S and S.etoilesParJeu or 5
	local detail, total = {}, 0
	for i, id in ipairs(Registre.JeuxDuSalon(salon)) do
		local j = M.Jeu(d, salon, id, n)
		local k = 0
		for e = 1, n do if j.Etoiles[e] == true then k += 1 end end
		detail[i] = k
		total += k
	end
	local ep = S and S.epreuve and M.Jeu(d, salon, S.epreuve.id, 0) or nil
	return { detail = detail, total = total, epreuve = ep }
end

-- Salon Rubis (compatibilite : noms et formes d'origine)
M.JEUX_RUBIS = Registre.JeuxDuSalon("Rubis")
function M.EtatRubis(d) return M.EtatSalon(d, "Rubis") end

-- maitrise d'un salon : titre de l'epreuve recu OU epreuve reussie (lecture seule)
function M.Maitrise(d, salon)
	if type(d) ~= "table" then return false end
	local m = Registre.Maitrise(salon)
	local titre = m and m.titre
	if titre and type(d.Titres) == "table" then
		if d.Titres[titre] == true then return true end
		for _, v in pairs(d.Titres) do if v == titre then return true end end
	end
	local S = Registre.Salon(salon)
	local r = d.AilePrestige
	local rs = type(r) == "table" and r[salon]
	local ep = type(rs) == "table" and S and S.epreuve and rs[S.epreuve.id]
	return type(ep) == "table" and ep.Maitre == true
end
function M.MaitreRubis(d) return M.Maitrise(d, "Rubis") end

-- conditions du moment (sans tenir compte des acces deja acquis)
function M.ConditionsOk(d, salon)
	local S = M.SALONS[salon]
	if not S or not d then return false end
	local ok = (tonumber(d.Niveau) or 1) >= S.niveau or (tonumber(d.Prestige) or 0) >= S.prestige
	if ok and S.maitrise then ok = M.Maitrise(d, S.maitrise) end
	return ok
end

-- acces deja acquis (lecture seule, aucune creation de table)
function M.AccesAcquis(d)
	local r = type(d) == "table" and d.AilePrestige
	return type(r) == "table" and type(r.Acces) == "table" and r.Acces or nil
end

-- acces : un acces acquis reste definitif (retour au niveau 1 apres un Prestige, etc.)
function M.AccesOk(d, salon)
	if not M.SALONS[salon] or not d then return false end
	local a = M.AccesAcquis(d)
	if a and a[salon] then return true end
	return M.ConditionsOk(d, salon)
end

function M.TexteConditions(salon) return Registre.TexteConditions(salon) end

-- deja joue dans un salon (acces acquis avant la programmation des portes) - lecture seule
local function aJoue(d, salon)
	local r = type(d) == "table" and d.AilePrestige
	local rs = type(r) == "table" and r[salon]
	if type(rs) ~= "table" then return false end
	for _, j in pairs(rs) do
		if type(j) == "table" then
			if (tonumber(j.Parties) or 0) > 0 or j.Tuto == true or j.Maitre == true then return true end
			if type(j.Etoiles) == "table" then for _, e in pairs(j.Etoiles) do if e == true then return true end end end
		end
	end
	return false
end

-- enregistre les nouveaux acces dans « acquis » (par defaut d.AilePrestige.Acces) ; renvoie la liste des salons debloques
function M.Debloquer(d, acquis)
	if type(d) ~= "table" then return {} end
	if not acquis then
		local r = M.Racine(d)
		if type(r.Acces) ~= "table" then r.Acces = {} end
		acquis = r.Acces
	end
	local deja = M.AccesAcquis(d) or {}
	local nouveaux = {}
	for _, salon in ipairs(M.ORDRE_SALONS) do
		if not acquis[salon] and not deja[salon] then
			local S = Registre.Salon(salon)
			if M.ConditionsOk(d, salon) or (S and S.heritage and aJoue(d, salon)) then
				acquis[salon] = os.time()
				nouveaux[#nouveaux + 1] = salon
			end
		end
	end
	return nouveaux
end

return M
