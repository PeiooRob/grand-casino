-- HallS03bis_Bascule : retour en arriere / remise en place de la SECTION 03 BIS (finitions du hall, 15/12/2026, D-70).
-- Base : version 460 (section 03 validee). Ce module ne s'execute que si on l'appelle.
-- ORDRE : retirer la section 03 bis AVANT la section 03 (HallS03_Bascule), puis l'essai S01.
-- Usage (barre de commande de Studio, en Edit) :
--   local B = require(game.ServerStorage.HallS03bis_Bascule)
--   B.etat()      -> "section03bis" ou "origine"
--   B.retirer()   -> remet les proprietes d'origine, range les ajouts et remet en place les objets retires
--   B.appliquer() -> remet la section 03 bis en place (valeurs memorisees au moment du retrait)
-- Ce qui est concerne :
--   * objets EXISTANTS modifies : attribut S03b_Orig (JSON des proprietes d'origine) ; copie avant modification
--     dans ServerStorage.HallS03bis_Originaux (attribut CheminOrigine) ;
--   * objets AJOUTES : tous dans Workspace.GrandCasino.HallS03bis (un sous-dossier par lot) ;
--   * objets EXISTANTS retires du decor (jamais supprimes) : ServerStorage.HallS03bis_Retires, attribut S03b_ParentOrigine ;
--   * variantes de matiere : MaterialService.HallS03bis (utilisees seulement par la section 03 bis).
-- La section 03 (HallS03_Bascule) et l'essai S01 (HallEssai_S01_Bascule) restent independants.
local HttpService = game:GetService("HttpService")
local ServerStorage = game:GetService("ServerStorage")

local B = {}
local NOM = "HallS03bis"
local ATTR_ORIG, ATTR_VAL = "S03b_Orig", "S03b_Val"

local function enc(v: any): any
	local t = typeof(v)
	if t == "Color3" then return { "C3", v.R, v.G, v.B } end
	if t == "EnumItem" then return { "En", tostring(v.EnumType), v.Name } end
	if t == "Vector3" then return { "V3", v.X, v.Y, v.Z } end
	if t == "CFrame" then return { "CF", v:GetComponents() } end
	if t == "NumberRange" then return { "NR", v.Min, v.Max } end
	if t == "NumberSequence" then
		local k = {}
		for _, p in v.Keypoints do table.insert(k, { p.Time, p.Value, p.Envelope }) end
		return { "NS", k }
	end
	if t == "ColorSequence" then
		local k = {}
		for _, p in v.Keypoints do table.insert(k, { p.Time, p.Value.R, p.Value.G, p.Value.B }) end
		return { "CS", k }
	end
	return v
end
local function dec(v: any): any
	if type(v) ~= "table" then return v end
	local t = v[1]
	if t == "C3" then return Color3.new(v[2], v[3], v[4]) end
	if t == "En" then return (Enum :: any)[v[2]][v[3]] end
	if t == "V3" then return Vector3.new(v[2], v[3], v[4]) end
	if t == "CF" then return CFrame.new(table.unpack(v, 2)) end
	if t == "NR" then return NumberRange.new(v[2], v[3]) end
	if t == "NS" then
		local k = {}
		for _, p in v[2] do table.insert(k, NumberSequenceKeypoint.new(p[1], p[2], p[3])) end
		return NumberSequence.new(k)
	end
	if t == "CS" then
		local k = {}
		for _, p in v[2] do table.insert(k, ColorSequenceKeypoint.new(p[1], Color3.new(p[2], p[3], p[4]))) end
		return ColorSequence.new(k)
	end
	return v
end
B._enc, B._dec = enc, dec

local function dossierSS(nom: string): Folder
	local f = ServerStorage:FindFirstChild(nom)
	if not f then
		f = Instance.new("Folder")
		f.Name = nom
		f.Parent = ServerStorage
	end
	return f :: Folder
end

local function chemin(inst: Instance): string
	return inst:GetFullName()
end
local function resoudre(ch: string): Instance?
	local cur: Instance? = game
	for nom in string.gmatch(ch, "[^%.]+") do
		if not cur then return nil end
		if cur == game then
			cur = game:GetService(nom)
		else
			cur = cur:FindFirstChild(nom)
		end
	end
	return cur
end

-- Modifier un objet EXISTANT en memorisant ses proprietes d'origine (une seule fois par propriete)
-- sansCopie = true pour les series de pieces identiques (l'attribut S03b_Orig suffit a les restaurer ;
-- une copie de reference par type est gardee par l'appelant)
function B.modifier(inst: Instance, props: { [string]: any }, sansCopie: boolean?)
	local orig = {}
	local s = inst:GetAttribute(ATTR_ORIG)
	if s then orig = HttpService:JSONDecode(s) end
	if not s and not sansCopie then
		local copie = inst:Clone()
		if copie then
			copie:SetAttribute("CheminOrigine", chemin(inst))
			copie.Parent = dossierSS(NOM .. "_Originaux")
		end
	end
	local ii: any = inst
	for prop, v in props do
		if orig[prop] == nil then orig[prop] = enc(ii[prop]) end
		ii[prop] = v
	end
	inst:SetAttribute(ATTR_ORIG, HttpService:JSONEncode(orig))
end

-- Retirer un objet EXISTANT du decor (range dans ServerStorage, jamais supprime)
function B.retirerObjet(inst: Instance, motif: string?)
	inst:SetAttribute("S03b_ParentOrigine", chemin(inst.Parent :: Instance))
	inst:SetAttribute("S03b_Motif", motif or "")
	inst.Parent = dossierSS(NOM .. "_Retires")
end

-- Ajouter un objet A L'INTERIEUR d'un objet existant (ex. motif de porte) : marque S03b_AjoutDans
function B.ajouterDans(parent: Instance, inst: Instance)
	inst:SetAttribute("S03b_AjoutDans", chemin(parent))
	inst.Parent = parent
end

local function ajoutsInternes()
	local liste = {}
	for _, d in workspace:GetDescendants() do
		if d:GetAttribute("S03b_AjoutDans") then table.insert(liste, d) end
	end
	return liste
end

local function modifies()
	local liste = {}
	for _, d in workspace:GetDescendants() do
		if d:GetAttribute(ATTR_ORIG) then table.insert(liste, d) end
	end
	for _, d in game:GetService("Lighting"):GetDescendants() do
		if d:GetAttribute(ATTR_ORIG) then table.insert(liste, d) end
	end
	return liste
end

function B.etat()
	return workspace.GrandCasino:FindFirstChild(NOM) and "section03bis" or "origine"
end

function B.retirer()
	local dossier = workspace.GrandCasino:FindFirstChild(NOM)
	if not dossier then return false, "deja a l'origine" end
	local n, r = 0, 0
	for _, d in modifies() do
		local orig = HttpService:JSONDecode(d:GetAttribute(ATTR_ORIG))
		local val = {}
		local dd: any = d
		for prop, v in orig do
			val[prop] = enc(dd[prop])
			dd[prop] = dec(v)
		end
		d:SetAttribute(ATTR_VAL, HttpService:JSONEncode(val))
		n += 1
	end
	local ret = ServerStorage:FindFirstChild(NOM .. "_Retires")
	if ret then
		for _, o in ret:GetChildren() do
			local p = resoudre(o:GetAttribute("S03b_ParentOrigine") or "")
			if p then o.Parent = p; o:SetAttribute("S03b_RemisEnPlace", true); r += 1 end
		end
	end
	local ai = 0
	for _, a in ajoutsInternes() do
		a.Parent = dossierSS(NOM .. "_AjoutsInternes")
		ai += 1
	end
	dossier.Parent = ServerStorage
	return true, ("%d objets remis a l'origine, %d objets retires remis en place, %d ajouts internes ranges, dossier HallS03bis range dans ServerStorage"):format(n, r, ai)
end

function B.appliquer()
	local dossier = ServerStorage:FindFirstChild(NOM)
	if workspace.GrandCasino:FindFirstChild(NOM) then return false, "section 03 bis deja en place" end
	if not dossier then return false, "dossier HallS03bis introuvable" end
	local n, r = 0, 0
	for _, d in modifies() do
		local s = d:GetAttribute(ATTR_VAL)
		if s then
			local dd: any = d
			for prop, v in HttpService:JSONDecode(s) do dd[prop] = dec(v) end
			n += 1
		end
	end
	for _, d in workspace:GetDescendants() do
		if d:GetAttribute("S03b_RemisEnPlace") then
			d:SetAttribute("S03b_RemisEnPlace", nil)
			d.Parent = dossierSS(NOM .. "_Retires")
			r += 1
		end
	end
	local ai = 0
	local aif = ServerStorage:FindFirstChild(NOM .. "_AjoutsInternes")
	if aif then
		for _, a in aif:GetChildren() do
			local p = resoudre(a:GetAttribute("S03b_AjoutDans") or "")
			if p then a.Parent = p; ai += 1 end
		end
	end
	dossier.Parent = workspace.GrandCasino
	return true, ("%d objets remis dans l'etat de la section 03 bis, %d objets de nouveau retires, %d ajouts internes remis"):format(n, r, ai)
end

return B
