-- HallEssai_S01_Bascule : retour en arriere / remise en place du PREMIER ESSAI VISUEL DU HALL (15/12/2026).
-- Base : version 448 (sauvegardee juste avant l'essai). Ce module ne s'execute que si on l'appelle.
-- Usage (barre de commande de Studio, en Edit) :
--   local B = require(game.ServerStorage.HallEssai_S01_Bascule)
--   B.etat()      -> "essai" ou "origine"
--   B.retirer()   -> remet les proprietes d'origine et range le dossier de l'essai dans ServerStorage
--   B.appliquer() -> remet l'essai en place (valeurs de l'essai memorisees au moment du retrait)
-- Ce qui est concerne :
--   * objets EXISTANTS modifies : ils portent l'attribut EssaiS01_Orig (JSON des proprietes d'origine) ;
--     une copie de chacun, avant modification, est rangee dans ServerStorage.HallEssai_S01_Originaux ;
--   * objets AJOUTES : tous dans Workspace.GrandCasino.HallEssai_S01 (Plafond, Fontaine, Balcon) ;
--   * variante de matiere isolee : MaterialService.HallEssai_S01.HallMarbreSombreEssai (utilisee seulement par l'essai).
-- Retour definitif : B.retirer(), puis (sur decision du proprietaire) supprimer les attributs EssaiS01_* et ranger les dossiers.
local HttpService = game:GetService("HttpService")
local ServerStorage = game:GetService("ServerStorage")

local B = {}
local NOM = "HallEssai_S01"

local function enc(v)
	local t = typeof(v)
	if t == "Color3" then return { "Color3", v.R, v.G, v.B } end
	if t == "EnumItem" then return { "Enum", tostring(v.EnumType), v.Name } end
	return v
end
local function dec(v)
	if type(v) == "table" then
		if v[1] == "Color3" then return Color3.new(v[2], v[3], v[4]) end
		if v[1] == "Enum" then return (Enum :: any)[v[2]][v[3]] end
	end
	return v
end

local function modifies()
	local liste = {}
	for _, d in workspace.GrandCasino:GetDescendants() do
		if d:GetAttribute("EssaiS01_Orig") then table.insert(liste, d) end
	end
	return liste
end

function B.etat()
	return workspace.GrandCasino:FindFirstChild(NOM) and "essai" or "origine"
end

function B.retirer()
	local dossier = workspace.GrandCasino:FindFirstChild(NOM)
	if not dossier then return false, "deja a l'origine" end
	local n = 0
	for _, d in modifies() do
		local orig = HttpService:JSONDecode(d:GetAttribute("EssaiS01_Orig"))
		local essai = {}
		local dd: any = d
		for prop, v in orig do
			essai[prop] = enc(dd[prop])
			dd[prop] = dec(v)
		end
		d:SetAttribute("EssaiS01_Essai", HttpService:JSONEncode(essai))
		n += 1
	end
	dossier.Parent = ServerStorage
	return true, n .. " objets remis a l'origine, dossier de l'essai range dans ServerStorage"
end

function B.appliquer()
	local dossier = ServerStorage:FindFirstChild(NOM)
	if workspace.GrandCasino:FindFirstChild(NOM) then return false, "essai deja en place" end
	if not dossier then return false, "dossier de l'essai introuvable" end
	local n = 0
	for _, d in modifies() do
		local s = d:GetAttribute("EssaiS01_Essai")
		if s then
			local dd: any = d
			for prop, v in HttpService:JSONDecode(s) do dd[prop] = dec(v) end
			n += 1
		end
	end
	dossier.Parent = workspace.GrandCasino
	return true, n .. " objets remis dans l'etat de l'essai"
end

return B
