-- ProgressionDifficultes : progression obligatoire des difficultes de l'Aile Prestige (D-58, cree le 14/12/2026).
-- Module PARTAGE et SANS ETAT, lu par le moteur commun (AilePrestigeJeux, serveur : autorite) et par le client commun
-- (ClientAilePrestigeJeux : cadenas, condition, animation). Aucune donnee n'est ecrite ici.
--
-- PARTICIPATION : un jeu y participe en declarant dans sa config CONFIG.PROGRESSION = { condition = ..., ... }.
-- Sans cette entree, toutes ses difficultes restent libres, exactement comme avant (aucun autre jeu n'y participe
-- au 14/12/2026 : la generalisation sera decidee jeu par jeu avec le proprietaire).
--
-- REGLE (Azure Network) : la difficulte 1 est toujours ouverte ; une victoire VALIDEE par le serveur a la difficulte i
-- ouvre la difficulte i + 1, definitivement (champ persistant Ouvertes du profil de jeu, cle = id de difficulte).
-- Les etoiles et la maitrise n'interviennent pas. Defaite, abandon, chronometre expire : rien n'est ouvert.
--
-- CONSERVATION DES ACQUIS (profils anterieurs a D-58, sans champ Ouvertes) : une difficulte deja jouee avec un record
-- reste ouverte, ainsi que toutes les precedentes ; si le jeu declare recordVictoire = true (ses records n'existent que
-- pour des victoires), un record a la difficulte i ouvre aussi la difficulte i + 1.
--
-- Conditions prevues (extensibles) : "victoire" = res.termine et res.valide.
local P = {}

function P.Active(cfg)
	return type(cfg) == "table" and type(cfg.PROGRESSION) == "table" and type(cfg.DIFFICULTES) == "table"
end

-- liste { [i] = true/false } des difficultes ouvertes. ouvertes = champ Ouvertes du profil de jeu (cle = id) ;
-- records = champ Records (cle = id). Sans progression : tout est ouvert.
function P.Liste(cfg, ouvertes, records)
	local l = {}
	local n = (type(cfg) == "table" and type(cfg.DIFFICULTES) == "table") and #cfg.DIFFICULTES or 0
	if not P.Active(cfg) then
		for i = 1, n do l[i] = true end
		return l
	end
	ouvertes = type(ouvertes) == "table" and ouvertes or {}
	records = type(records) == "table" and records or {}
	local haut = 1
	for i, D in ipairs(cfg.DIFFICULTES) do
		if ouvertes[D.id] == true then haut = math.max(haut, i) end
		if records[D.id] ~= nil then
			haut = math.max(haut, cfg.PROGRESSION.recordVictoire and math.min(i + 1, n) or i)
		end
	end
	for i = 1, n do l[i] = (i == 1) or (ouvertes[cfg.DIFFICULTES[i].id] == true) or (i <= haut) end
	return l
end

function P.EstOuverte(cfg, ouvertes, records, i)
	return P.Liste(cfg, ouvertes, records)[i] == true
end

-- une partie terminee remplit-elle la condition de deblocage ? (appele par le serveur seulement)
function P.Remplie(cfg, res, abandon)
	if not P.Active(cfg) or abandon or type(res) ~= "table" then return false end
	local cond = cfg.PROGRESSION.condition or "victoire"
	if cond == "victoire" then return res.termine == true and res.valide == true end
	return false
end

-- difficulte ouverte par une victoire a la difficulte i (nil si c'est la derniere)
function P.Suivante(cfg, i)
	if not P.Active(cfg) then return nil end
	local D = cfg.DIFFICULTES[(tonumber(i) or 0) + 1]
	return D and (tonumber(i) + 1) or nil, D
end

-- texte de la condition affiche sur une carte verrouillee
function P.Condition(cfg, i)
	local prec = P.Active(cfg) and cfg.DIFFICULTES[i - 1]
	if not prec then return "" end
	return "Remporte une partie en " .. prec.nom .. " pour débloquer"
end

return P
